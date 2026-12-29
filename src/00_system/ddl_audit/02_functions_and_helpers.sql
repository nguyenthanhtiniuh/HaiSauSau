-- ============================================================================
-- HaiSauSau - Hệ thống Audit & Versioning DDL (PostgreSQL 17)
-- File: 02_functions_and_helpers.sql
-- Mục đích:
--   1. Các hàm chụp snapshot (JSONB cho Table; SQL DDL chuẩn cho View/Proc/Func/Trigger/Index)
--   2. Các hàm tiện ích quản lý dự án: gắn ngữ cảnh task/note, mở/đóng batch deploy,
--      xuất SQL rollback, so sánh diff giữa các phiên bản, xuất danh sách thay đổi.
--   3. Thủ tục chụp Baseline v1 toàn bộ đối tượng hiện có & bật/tắt audit khẩn cấp.
-- Lưu ý: Chạy bằng tài khoản superuser (postgres) để các hàm SECURITY DEFINER
--        có toàn quyền ghi vào sys_audit khi dev chạy DDL dưới role owner_b10_haisausau.
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- 1. Hàm tính SHA-256 hex (dùng hàm chuẩn PostgreSQL, không cần extension)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION sys_audit.ufn_sha256_text(p_input TEXT)
RETURNS CHAR(64)
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT encode(sha256(convert_to(COALESCE(p_input, ''), 'UTF8')), 'hex')::CHAR(64);
$$;

-- ----------------------------------------------------------------------------
-- 2. Hàm chụp cấu trúc Table dạng JSONB (cột, kiểu dữ liệu, default, constraint, index, trigger)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION sys_audit.ufn_get_table_snapshot_json(p_table_oid OID)
RETURNS JSONB
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = sys_audit, pg_catalog, dbo
AS $$
DECLARE
    v_table_info  JSONB;
    v_columns     JSONB;
    v_constraints JSONB;
    v_indexes     JSONB;
    v_triggers    JSONB;
BEGIN
    SELECT jsonb_build_object(
        'schema', n.nspname,
        'table_name', c.relname,
        'relkind', c.relkind::text,
        'persistence', c.relpersistence::text,
        'comment', obj_description(c.oid, 'pg_class')
    )
    INTO v_table_info
    FROM pg_catalog.pg_class c
    JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
    WHERE c.oid = p_table_oid;

    IF v_table_info IS NULL THEN
        RETURN NULL;
    END IF;

    SELECT COALESCE(
        jsonb_agg(
            jsonb_build_object(
                'attnum', a.attnum,
                'name', a.attname,
                'data_type', format_type(a.atttypid, a.atttypmod),
                'not_null', a.attnotnull,
                'default_expr', pg_get_expr(ad.adbin, ad.adrelid),
                'identity', NULLIF(a.attidentity::text, ''),
                'generated', NULLIF(a.attgenerated::text, ''),
                'comment', col_description(p_table_oid, a.attnum)
            )
            ORDER BY a.attnum
        ),
        '[]'::JSONB
    )
    INTO v_columns
    FROM pg_catalog.pg_attribute a
    LEFT JOIN pg_catalog.pg_attrdef ad
        ON ad.adrelid = a.attrelid AND ad.adnum = a.attnum
    WHERE a.attrelid = p_table_oid
      AND a.attnum > 0
      AND NOT a.attisdropped;

    SELECT COALESCE(
        jsonb_agg(
            jsonb_build_object(
                'name', con.conname,
                'type', con.contype::text,
                'definition', pg_get_constraintdef(con.oid, TRUE)
            )
            ORDER BY con.contype, con.conname
        ),
        '[]'::JSONB
    )
    INTO v_constraints
    FROM pg_catalog.pg_constraint con
    WHERE con.conrelid = p_table_oid;

    SELECT COALESCE(
        jsonb_agg(
            jsonb_build_object(
                'name', ic.relname,
                'is_primary', i.indisprimary,
                'is_unique', i.indisunique,
                'definition', pg_get_indexdef(i.indexrelid)
            )
            ORDER BY ic.relname
        ),
        '[]'::JSONB
    )
    INTO v_indexes
    FROM pg_catalog.pg_index i
    JOIN pg_catalog.pg_class ic ON ic.oid = i.indexrelid
    WHERE i.indrelid = p_table_oid;

    SELECT COALESCE(
        jsonb_agg(
            jsonb_build_object(
                'name', t.tgname,
                'enabled', t.tgenabled::text,
                'definition', pg_get_triggerdef(t.oid, TRUE)
            )
            ORDER BY t.tgname
        ),
        '[]'::JSONB
    )
    INTO v_triggers
    FROM pg_catalog.pg_trigger t
    WHERE t.tgrelid = p_table_oid
      AND NOT t.tgisinternal;

    RETURN jsonb_build_object(
        'table', v_table_info,
        'columns', v_columns,
        'constraints', v_constraints,
        'indexes', v_indexes,
        'triggers', v_triggers
    );
END;
$$;

-- ----------------------------------------------------------------------------
-- 3. Hàm render Table JSONB thành chuỗi mô tả DDL chuẩn hóa (dễ đọc & diff)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION sys_audit.ufn_render_table_snapshot_text(p_snapshot JSONB)
RETURNS TEXT
LANGUAGE plpgsql
IMMUTABLE
AS $$
DECLARE
    v_schema      TEXT;
    v_table_name  TEXT;
    v_col_lines   TEXT;
    v_con_lines   TEXT;
    v_idx_lines   TEXT;
    v_trg_lines   TEXT;
    v_result      TEXT;
BEGIN
    IF p_snapshot IS NULL THEN
        RETURN NULL;
    END IF;

    v_schema     := p_snapshot -> 'table' ->> 'schema';
    v_table_name := p_snapshot -> 'table' ->> 'table_name';

    SELECT string_agg(
        format(
            '    %I %s%s%s%s%s',
            c ->> 'name',
            c ->> 'data_type',
            CASE WHEN COALESCE(c ->> 'identity', '') = 'a' THEN ' GENERATED ALWAYS AS IDENTITY'
                 WHEN COALESCE(c ->> 'identity', '') = 'd' THEN ' GENERATED BY DEFAULT AS IDENTITY'
                 ELSE '' END,
            CASE WHEN COALESCE(c ->> 'generated', '') = 's'
                 THEN ' GENERATED ALWAYS AS (' || COALESCE(c ->> 'default_expr', '') || ') STORED'
                 WHEN NULLIF(c ->> 'default_expr', '') IS NOT NULL
                 THEN ' DEFAULT ' || (c ->> 'default_expr')
                 ELSE '' END,
            CASE WHEN (c ->> 'not_null')::BOOLEAN THEN ' NOT NULL' ELSE '' END,
            CASE WHEN NULLIF(c ->> 'comment', '') IS NOT NULL
                 THEN ' -- ' || replace(c ->> 'comment', E'\n', ' ')
                 ELSE '' END
        ),
        E',\n'
    )
    INTO v_col_lines
    FROM jsonb_array_elements(COALESCE(p_snapshot -> 'columns', '[]'::JSONB)) AS c;

    SELECT string_agg(
        format('    CONSTRAINT %I %s', con ->> 'name', con ->> 'definition'),
        E',\n'
    )
    INTO v_con_lines
    FROM jsonb_array_elements(COALESCE(p_snapshot -> 'constraints', '[]'::JSONB)) AS con;

    v_result := format(
        E'CREATE TABLE %I.%I (\n%s%s\n);',
        v_schema,
        v_table_name,
        COALESCE(v_col_lines, ''),
        CASE WHEN COALESCE(v_con_lines, '') <> '' THEN E',\n' || v_con_lines ELSE '' END
    );

    SELECT string_agg((idx ->> 'definition') || ';', E'\n')
    INTO v_idx_lines
    FROM jsonb_array_elements(COALESCE(p_snapshot -> 'indexes', '[]'::JSONB)) AS idx
    WHERE COALESCE((idx ->> 'is_primary')::BOOLEAN, FALSE) = FALSE;

    IF COALESCE(v_idx_lines, '') <> '' THEN
        v_result := v_result || E'\n\n-- Indexes\n' || v_idx_lines;
    END IF;

    SELECT string_agg((trg ->> 'definition') || ';', E'\n')
    INTO v_trg_lines
    FROM jsonb_array_elements(COALESCE(p_snapshot -> 'triggers', '[]'::JSONB)) AS trg;

    IF COALESCE(v_trg_lines, '') <> '' THEN
        v_result := v_result || E'\n\n-- Triggers\n' || v_trg_lines;
    END IF;

    RETURN v_result;
END;
$$;

-- ----------------------------------------------------------------------------
-- 4. Hàm trích xuất định nghĩa & snapshot cho mọi loại đối tượng được theo dõi
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION sys_audit.ufn_capture_object_state(
    p_object_type TEXT,
    p_objid       OID
)
RETURNS TABLE (
    definition_text TEXT,
    snapshot_json   JSONB,
    content_hash    CHAR(64)
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = sys_audit, pg_catalog, dbo
AS $$
DECLARE
    v_def      TEXT;
    v_snap     JSONB := NULL;
    v_schema   TEXT;
    v_relname  TEXT;
    v_prokind  CHAR;
    v_langname NAME;
BEGIN
    IF p_objid IS NULL THEN
        RETURN;
    END IF;

    CASE lower(p_object_type)
        WHEN 'table' THEN
            v_snap := sys_audit.ufn_get_table_snapshot_json(p_objid);
            v_def  := sys_audit.ufn_render_table_snapshot_text(v_snap);

        WHEN 'view' THEN
            SELECT n.nspname, c.relname
            INTO v_schema, v_relname
            FROM pg_catalog.pg_class c
            JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
            WHERE c.oid = p_objid;

            IF v_schema IS NOT NULL THEN
                v_def := format(
                    E'CREATE OR REPLACE VIEW %I.%I AS\n%s',
                    v_schema,
                    v_relname,
                    pg_get_viewdef(p_objid, TRUE)
                );
            END IF;

        WHEN 'materialized view' THEN
            SELECT n.nspname, c.relname
            INTO v_schema, v_relname
            FROM pg_catalog.pg_class c
            JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
            WHERE c.oid = p_objid;

            IF v_schema IS NOT NULL THEN
                v_def := format(
                    E'CREATE MATERIALIZED VIEW %I.%I AS\n%s',
                    v_schema,
                    v_relname,
                    pg_get_viewdef(p_objid, TRUE)
                );
            END IF;

        WHEN 'function', 'procedure' THEN
            SELECT p.prokind, l.lanname
            INTO v_prokind, v_langname
            FROM pg_catalog.pg_proc p
            JOIN pg_catalog.pg_language l ON l.oid = p.prolang
            WHERE p.oid = p_objid;

            -- pg_get_functiondef chỉ hỗ trợ function/procedure SQL/PLpgSQL (không hỗ trợ aggregate/C internal)
            IF v_prokind IN ('f', 'p') AND v_langname NOT IN ('c', 'internal') THEN
                v_def := pg_get_functiondef(p_objid);
            END IF;

        WHEN 'trigger' THEN
            v_def := pg_get_triggerdef(p_objid, TRUE);

        WHEN 'index' THEN
            v_def := pg_get_indexdef(p_objid);

        ELSE
            v_def := NULL;
    END CASE;

    IF v_def IS NULL AND v_snap IS NULL THEN
        RETURN;
    END IF;

    definition_text := v_def;
    snapshot_json   := v_snap;
    content_hash    := sys_audit.ufn_sha256_text(COALESCE(v_def, '') || '|' || COALESCE(v_snap::TEXT, ''));
    RETURN NEXT;
END;
$$;

-- ----------------------------------------------------------------------------
-- 5. Hàm nội bộ kiểm tra đối tượng có thuộc phạm vi theo dõi không
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION sys_audit.ufn_should_track_object(
    p_schema_name NAME,
    p_object_type TEXT,
    p_object_name TEXT
)
RETURNS BOOLEAN
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = sys_audit, pg_catalog, dbo
AS $$
DECLARE
    v_cfg     sys_audit.ddl_audit_config%ROWTYPE;
    v_pattern TEXT;
BEGIN
    SELECT * INTO v_cfg FROM sys_audit.ddl_audit_config WHERE config_id = 1;
    IF NOT FOUND OR NOT v_cfg.is_enabled THEN
        RETURN FALSE;
    END IF;

    IF p_schema_name IS NULL
       OR p_schema_name = 'sys_audit'
       OR p_schema_name LIKE 'pg_temp%'
       OR p_schema_name LIKE 'pg_toast%'
       OR p_schema_name IN ('pg_catalog', 'information_schema') THEN
        RETURN FALSE;
    END IF;

    IF NOT (p_schema_name::TEXT = ANY (v_cfg.include_schemas)) THEN
        RETURN FALSE;
    END IF;

    IF NOT (lower(p_object_type) = ANY (v_cfg.tracked_object_types)) THEN
        RETURN FALSE;
    END IF;

    IF v_cfg.exclude_object_patterns IS NOT NULL THEN
        FOREACH v_pattern IN ARRAY v_cfg.exclude_object_patterns LOOP
            IF lower(COALESCE(p_object_name, '')) LIKE lower(v_pattern) THEN
                RETURN FALSE;
            END IF;
        END LOOP;
    END IF;

    RETURN TRUE;
END;
$$;

-- ----------------------------------------------------------------------------
-- 6. Hàm gắn ngữ cảnh dự án (Task / Note / Batch) cho phiên làm việc
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION sys_audit.ufn_set_context(
    p_task_code   TEXT DEFAULT NULL,
    p_change_note TEXT DEFAULT NULL,
    p_batch_code  TEXT DEFAULT NULL,
    p_is_local    BOOLEAN DEFAULT TRUE
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_task_code IS NOT NULL THEN
        PERFORM set_config('app.task_code', p_task_code, p_is_local);
    END IF;
    IF p_change_note IS NOT NULL THEN
        PERFORM set_config('app.change_note', p_change_note, p_is_local);
    END IF;
    IF p_batch_code IS NOT NULL THEN
        PERFORM set_config('app.batch_code', p_batch_code, p_is_local);
    END IF;
END;
$$;

-- ----------------------------------------------------------------------------
-- 7. Thủ tục mở và đóng Đợt triển khai (Batch Deployment)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sys_audit.usp_start_batch(
    IN p_batch_code  VARCHAR(64),
    IN p_title       VARCHAR(255),
    IN p_environment VARCHAR(32) DEFAULT 'UAT',
    IN p_task_ref    VARCHAR(128) DEFAULT NULL,
    IN p_notes       TEXT DEFAULT NULL
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = sys_audit, pg_catalog, dbo
AS $$
BEGIN
    IF NULLIF(btrim(p_batch_code), '') IS NULL OR NULLIF(btrim(p_title), '') IS NULL THEN
        RAISE EXCEPTION 'p_batch_code và p_title không được để trống';
    END IF;

    INSERT INTO sys_audit.ddl_deployment_batch (
        batch_code, title, environment, status, task_ref, started_by, notes
    )
    VALUES (
        btrim(p_batch_code), btrim(p_title), upper(COALESCE(p_environment, 'UAT')),
        'OPEN', p_task_ref, session_user, p_notes
    )
    ON CONFLICT (batch_code) DO UPDATE
    SET title = EXCLUDED.title,
        environment = EXCLUDED.environment,
        task_ref = COALESCE(EXCLUDED.task_ref, ddl_deployment_batch.task_ref),
        notes = COALESCE(EXCLUDED.notes, ddl_deployment_batch.notes),
        status = CASE WHEN ddl_deployment_batch.status = 'CANCELLED' THEN 'OPEN' ELSE ddl_deployment_batch.status END;

    PERFORM set_config('app.batch_code', btrim(p_batch_code), FALSE);
    IF p_task_ref IS NOT NULL THEN
        PERFORM set_config('app.task_code', p_task_ref, FALSE);
    END IF;
END;
$$;

CREATE OR REPLACE PROCEDURE sys_audit.usp_end_batch(
    IN p_batch_code VARCHAR(64) DEFAULT NULL,
    IN p_status     VARCHAR(32) DEFAULT 'UAT_TESTED',
    IN p_notes      TEXT DEFAULT NULL
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = sys_audit, pg_catalog, dbo
AS $$
DECLARE
    v_batch_code VARCHAR(64);
    v_status     VARCHAR(32) := upper(COALESCE(p_status, 'UAT_TESTED'));
BEGIN
    v_batch_code := COALESCE(
        NULLIF(btrim(p_batch_code), ''),
        NULLIF(current_setting('app.batch_code', TRUE), '')
    );

    IF v_batch_code IS NULL THEN
        RAISE EXCEPTION 'Không xác định được batch_code để đóng';
    END IF;

    UPDATE sys_audit.ddl_deployment_batch
    SET status = v_status,
        closed_at = clock_timestamp(),
        closed_by = session_user,
        prod_deployed_at = CASE WHEN v_status = 'DEPLOYED_PROD' THEN clock_timestamp() ELSE prod_deployed_at END,
        prod_deployed_by = CASE WHEN v_status = 'DEPLOYED_PROD' THEN session_user ELSE prod_deployed_by END,
        notes = COALESCE(p_notes, notes)
    WHERE batch_code = v_batch_code;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Không tìm thấy batch_code: %', v_batch_code;
    END IF;

    PERFORM set_config('app.batch_code', '', FALSE);
    PERFORM set_config('app.task_code', '', FALSE);
    PERFORM set_config('app.change_note', '', FALSE);
END;
$$;

-- ----------------------------------------------------------------------------
-- 8. Thủ tục bật/tắt Audit khẩn cấp (không cần DROP EVENT TRIGGER)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sys_audit.usp_set_audit_enabled(
    IN p_enabled BOOLEAN,
    IN p_reason  TEXT DEFAULT NULL
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = sys_audit, pg_catalog, dbo
AS $$
BEGIN
    UPDATE sys_audit.ddl_audit_config
    SET is_enabled = COALESCE(p_enabled, TRUE),
        updated_at = clock_timestamp(),
        updated_by = session_user,
        notes = COALESCE(p_reason, notes)
    WHERE config_id = 1;
END;
$$;

-- ----------------------------------------------------------------------------
-- 9. Thủ tục chụp Baseline v1 toàn bộ DB hiện tại
-- ----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sys_audit.usp_capture_baseline(
    IN p_note TEXT DEFAULT 'Initial Baseline v1'
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = sys_audit, pg_catalog, dbo
AS $$
DECLARE
    v_cfg       sys_audit.ddl_audit_config%ROWTYPE;
    v_rec       RECORD;
    v_cap       RECORD;
    v_reg_id    BIGINT;
    v_count     INTEGER := 0;
BEGIN
    SELECT * INTO v_cfg FROM sys_audit.ddl_audit_config WHERE config_id = 1;

    FOR v_rec IN
        WITH candidates AS (
            -- Tables, Views, Materialized Views, Indexes
            SELECT
                'pg_class'::regclass AS classid,
                c.oid AS objid,
                0 AS objsubid
            FROM pg_catalog.pg_class c
            JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
            WHERE n.nspname = ANY (v_cfg.include_schemas)
              AND c.relkind IN ('r', 'p', 'v', 'm', 'i', 'I')
              AND NOT EXISTS (
                  SELECT 1
                  FROM pg_catalog.pg_constraint con
                  WHERE con.conindid = c.oid
                    AND con.contype IN ('p', 'u', 'x')
              )

            UNION ALL

            -- Functions & Procedures
            SELECT
                'pg_proc'::regclass AS classid,
                p.oid AS objid,
                0 AS objsubid
            FROM pg_catalog.pg_proc p
            JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
            JOIN pg_catalog.pg_language l ON l.oid = p.prolang
            WHERE n.nspname = ANY (v_cfg.include_schemas)
              AND p.prokind IN ('f', 'p')
              AND l.lanname NOT IN ('c', 'internal')

            UNION ALL

            -- Triggers
            SELECT
                'pg_trigger'::regclass AS classid,
                t.oid AS objid,
                0 AS objsubid
            FROM pg_catalog.pg_trigger t
            JOIN pg_catalog.pg_class c ON c.oid = t.tgrelid
            JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
            WHERE n.nspname = ANY (v_cfg.include_schemas)
              AND NOT t.tgisinternal
        ),
        identified AS (
            SELECT
                c.objid,
                id.type AS object_type,
                id.schema::NAME AS schema_name,
                id.name AS object_name,
                id.identity AS object_identity
            FROM candidates c
            CROSS JOIN LATERAL pg_identify_object(c.classid, c.objid, c.objsubid) AS id
        )
        SELECT *
        FROM identified i
        WHERE sys_audit.ufn_should_track_object(i.schema_name, i.object_type, i.object_name)
        ORDER BY
            CASE i.object_type
                WHEN 'table' THEN 1
                WHEN 'view' THEN 2
                WHEN 'materialized view' THEN 3
                WHEN 'function' THEN 4
                WHEN 'procedure' THEN 5
                WHEN 'index' THEN 6
                WHEN 'trigger' THEN 7
                ELSE 9
            END,
            i.schema_name,
            i.object_identity
    LOOP
        -- Bỏ qua nếu đối tượng đã có trong registry
        IF EXISTS (
            SELECT 1
            FROM sys_audit.ddl_object_registry r
            WHERE r.schema_name = v_rec.schema_name
              AND r.object_type = v_rec.object_type
              AND r.object_identity = v_rec.object_identity
        ) THEN
            CONTINUE;
        END IF;

        SELECT * INTO v_cap
        FROM sys_audit.ufn_capture_object_state(v_rec.object_type, v_rec.objid);

        IF v_cap.content_hash IS NULL THEN
            CONTINUE;
        END IF;

        INSERT INTO sys_audit.ddl_object_registry (
            schema_name, object_type, object_identity, object_name, object_oid,
            current_version, status, current_hash, current_definition, current_snapshot_json,
            last_modified_by, last_action
        )
        VALUES (
            v_rec.schema_name, v_rec.object_type, v_rec.object_identity, v_rec.object_name, v_rec.objid,
            1, 'ACTIVE', v_cap.content_hash, v_cap.definition_text, v_cap.snapshot_json,
            session_user, 'BASELINE'
        )
        RETURNING registry_id INTO v_reg_id;

        INSERT INTO sys_audit.ddl_version_log (
            registry_id, version_no, schema_name, object_type, object_identity, object_name, object_oid,
            action_type, command_tag,
            definition_before, definition_after,
            snapshot_before_json, snapshot_after_json,
            hash_before, hash_after,
            raw_sql, session_user_name, current_user_name,
            client_addr, client_port, application_name, backend_pid, txid,
            change_note
        )
        VALUES (
            v_reg_id, 1, v_rec.schema_name, v_rec.object_type, v_rec.object_identity, v_rec.object_name, v_rec.objid,
            'BASELINE', 'BASELINE SNAPSHOT',
            NULL, v_cap.definition_text,
            NULL, v_cap.snapshot_json,
            NULL, v_cap.content_hash,
            '-- Captured by sys_audit.usp_capture_baseline',
            session_user, current_user,
            inet_client_addr(), inet_client_port(), current_setting('application_name', TRUE),
            pg_backend_pid(), txid_current(),
            p_note
        );

        v_count := v_count + 1;
    END LOOP;

    RAISE NOTICE 'sys_audit.usp_capture_baseline: Đã chụp baseline cho % đối tượng mới.', v_count;
END;
$$;

-- ----------------------------------------------------------------------------
-- 10. Hàm lấy SQL của một phiên bản cụ thể & Hàm lấy SQL Rollback
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION sys_audit.ufn_get_object_version_sql(
    p_schema_name     TEXT,
    p_object_name     TEXT,
    p_version_no      INTEGER DEFAULT NULL,
    p_object_identity TEXT DEFAULT NULL
)
RETURNS TEXT
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = sys_audit, pg_catalog, dbo
AS $$
DECLARE
    v_sql TEXT;
BEGIN
    SELECT COALESCE(l.definition_after, l.definition_before)
    INTO v_sql
    FROM sys_audit.ddl_version_log l
    WHERE l.schema_name = p_schema_name::NAME
      AND (
          (p_object_identity IS NOT NULL AND l.object_identity = p_object_identity)
          OR (p_object_identity IS NULL AND l.object_name = p_object_name)
      )
      AND (p_version_no IS NULL OR l.version_no = p_version_no)
    ORDER BY l.version_no DESC
    LIMIT 1;

    RETURN v_sql;
END;
$$;

CREATE OR REPLACE FUNCTION sys_audit.ufn_get_rollback_sql(
    p_schema_name     TEXT,
    p_object_name     TEXT,
    p_target_version  INTEGER DEFAULT NULL,
    p_object_identity TEXT DEFAULT NULL
)
RETURNS TEXT
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = sys_audit, pg_catalog, dbo
AS $$
DECLARE
    v_reg        sys_audit.ddl_object_registry%ROWTYPE;
    v_target_ver INTEGER;
    v_log        sys_audit.ddl_version_log%ROWTYPE;
    v_header     TEXT;
BEGIN
    SELECT *
    INTO v_reg
    FROM sys_audit.ddl_object_registry r
    WHERE r.schema_name = p_schema_name::NAME
      AND (
          (p_object_identity IS NOT NULL AND r.object_identity = p_object_identity)
          OR (p_object_identity IS NULL AND r.object_name = p_object_name)
      )
    ORDER BY r.last_modified_at DESC
    LIMIT 1;

    IF NOT FOUND THEN
        RETURN format('-- Không tìm thấy đối tượng %s.%s trong sys_audit.ddl_object_registry', p_schema_name, p_object_name);
    END IF;

    v_target_ver := COALESCE(p_target_version, GREATEST(v_reg.current_version - 1, 1));

    SELECT *
    INTO v_log
    FROM sys_audit.ddl_version_log l
    WHERE l.registry_id = v_reg.registry_id
      AND l.version_no = v_target_ver;

    IF NOT FOUND OR v_log.definition_after IS NULL THEN
        RETURN format('-- Phiên bản v%s không có definition_after (có thể là lệnh DROP).', v_target_ver);
    END IF;

    v_header := format(
        E'-- ============================================================\n'
        '-- ROLLBACK PREVIEW: %s (%s)\n'
        '-- Phiên bản hiện tại: v%s | Khôi phục về: v%s (lúc %s bởi %s)\n'
        '-- ============================================================\n',
        v_reg.object_identity,
        v_reg.object_type,
        v_reg.current_version,
        v_log.version_no,
        to_char(v_log.changed_at AT TIME ZONE 'Asia/Ho_Chi_Minh', 'YYYY-MM-DD HH24:MI:SS'),
        v_log.session_user_name
    );

    IF v_reg.object_type = 'table' THEN
        RETURN v_header
            || E'-- CẢNH BÁO: Đối tượng là TABLE. Không nên DROP/CREATE lại nếu đang có dữ liệu.\n'
            || E'-- Hãy dùng sys_audit.ufn_diff_object_versions() để xem chênh lệch và viết lệnh ALTER TABLE tương ứng.\n\n'
            || v_log.definition_after;
    END IF;

    RETURN v_header || v_log.definition_after || ';';
END;
$$;

-- ----------------------------------------------------------------------------
-- 11. Hàm so sánh khác biệt giữa 2 phiên bản (hỗ trợ cả Code lẫn Table columns)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION sys_audit.ufn_diff_object_versions(
    p_registry_id BIGINT,
    p_version_a   INTEGER,
    p_version_b   INTEGER
)
RETURNS TABLE (
    diff_section TEXT,
    change_kind  TEXT,
    item_name    TEXT,
    detail_a     TEXT,
    detail_b     TEXT
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = sys_audit, pg_catalog, dbo
AS $$
DECLARE
    v_a sys_audit.ddl_version_log%ROWTYPE;
    v_b sys_audit.ddl_version_log%ROWTYPE;
BEGIN
    SELECT * INTO v_a FROM sys_audit.ddl_version_log WHERE registry_id = p_registry_id AND version_no = p_version_a;
    SELECT * INTO v_b FROM sys_audit.ddl_version_log WHERE registry_id = p_registry_id AND version_no = p_version_b;

    IF v_a.log_id IS NULL OR v_b.log_id IS NULL THEN
        RAISE EXCEPTION 'Không tìm thấy đủ 2 phiên bản v% và v% cho registry_id=%', p_version_a, p_version_b, p_registry_id;
    END IF;

    -- Nếu là Table có JSONB snapshot -> so sánh cấu trúc cột, constraint, index, trigger
    IF v_a.snapshot_after_json IS NOT NULL AND v_b.snapshot_after_json IS NOT NULL THEN
        RETURN QUERY
        WITH cols_a AS (
            SELECT c ->> 'name' AS col_name, c::TEXT AS col_json
            FROM jsonb_array_elements(COALESCE(v_a.snapshot_after_json -> 'columns', '[]'::JSONB)) c
        ),
        cols_b AS (
            SELECT c ->> 'name' AS col_name, c::TEXT AS col_json
            FROM jsonb_array_elements(COALESCE(v_b.snapshot_after_json -> 'columns', '[]'::JSONB)) c
        )
        SELECT
            'COLUMN'::TEXT,
            CASE
                WHEN a.col_name IS NULL THEN 'ADDED'
                WHEN b.col_name IS NULL THEN 'REMOVED'
                ELSE 'MODIFIED'
            END,
            COALESCE(b.col_name, a.col_name),
            a.col_json,
            b.col_json
        FROM cols_a a
        FULL OUTER JOIN cols_b b ON a.col_name = b.col_name
        WHERE a.col_json IS DISTINCT FROM b.col_json;

        RETURN QUERY
        WITH cons_a AS (
            SELECT c ->> 'name' AS con_name, c ->> 'definition' AS con_def
            FROM jsonb_array_elements(COALESCE(v_a.snapshot_after_json -> 'constraints', '[]'::JSONB)) c
        ),
        cons_b AS (
            SELECT c ->> 'name' AS con_name, c ->> 'definition' AS con_def
            FROM jsonb_array_elements(COALESCE(v_b.snapshot_after_json -> 'constraints', '[]'::JSONB)) c
        )
        SELECT
            'CONSTRAINT'::TEXT,
            CASE
                WHEN a.con_name IS NULL THEN 'ADDED'
                WHEN b.con_name IS NULL THEN 'REMOVED'
                ELSE 'MODIFIED'
            END,
            COALESCE(b.con_name, a.con_name),
            a.con_def,
            b.con_def
        FROM cons_a a
        FULL OUTER JOIN cons_b b ON a.con_name = b.con_name
        WHERE a.con_def IS DISTINCT FROM b.con_def;

        RETURN;
    END IF;

    -- Với View / Proc / Func / Trigger / Index: so sánh từng dòng code
    RETURN QUERY
    WITH lines_a AS (
        SELECT ord, line_txt
        FROM unnest(string_to_array(COALESCE(v_a.definition_after, ''), E'\n')) WITH ORDINALITY AS t(line_txt, ord)
    ),
    lines_b AS (
        SELECT ord, line_txt
        FROM unnest(string_to_array(COALESCE(v_b.definition_after, ''), E'\n')) WITH ORDINALITY AS t(line_txt, ord)
    )
    SELECT
        'CODE_LINE'::TEXT,
        CASE
            WHEN a.ord IS NULL THEN 'ADDED'
            WHEN b.ord IS NULL THEN 'REMOVED'
            ELSE 'CHANGED'
        END,
        'Line ' || COALESCE(b.ord, a.ord)::TEXT,
        a.line_txt,
        b.line_txt
    FROM lines_a a
    FULL OUTER JOIN lines_b b ON a.ord = b.ord
    WHERE a.line_txt IS DISTINCT FROM b.line_txt
    ORDER BY COALESCE(b.ord, a.ord);
END;
$$;

CREATE OR REPLACE FUNCTION sys_audit.ufn_diff_object_versions_by_name(
    p_schema_name     TEXT,
    p_object_name     TEXT,
    p_version_a       INTEGER DEFAULT NULL,
    p_version_b       INTEGER DEFAULT NULL,
    p_object_identity TEXT DEFAULT NULL
)
RETURNS TABLE (
    diff_section TEXT,
    change_kind  TEXT,
    item_name    TEXT,
    detail_a     TEXT,
    detail_b     TEXT
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = sys_audit, pg_catalog, dbo
AS $$
DECLARE
    v_reg sys_audit.ddl_object_registry%ROWTYPE;
    v_va  INTEGER;
    v_vb  INTEGER;
BEGIN
    SELECT *
    INTO v_reg
    FROM sys_audit.ddl_object_registry r
    WHERE r.schema_name = p_schema_name::NAME
      AND (
          (p_object_identity IS NOT NULL AND r.object_identity = p_object_identity)
          OR (p_object_identity IS NULL AND r.object_name = p_object_name)
      )
    ORDER BY r.last_modified_at DESC
    LIMIT 1;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Không tìm thấy đối tượng %.% trong sys_audit.ddl_object_registry', p_schema_name, p_object_name;
    END IF;

    v_vb := COALESCE(p_version_b, v_reg.current_version);
    v_va := COALESCE(p_version_a, GREATEST(v_vb - 1, 1));

    RETURN QUERY
    SELECT * FROM sys_audit.ufn_diff_object_versions(v_reg.registry_id, v_va, v_vb);
END;
$$;

-- ----------------------------------------------------------------------------
-- 12. Hàm xuất danh sách đối tượng thay đổi theo Batch hoặc mốc thời gian (Sync UAT -> PROD)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION sys_audit.ufn_export_batch_changes(
    p_batch_code VARCHAR(64) DEFAULT NULL,
    p_since      TIMESTAMPTZ DEFAULT NULL
)
RETURNS TABLE (
    deploy_order     INTEGER,
    schema_name      NAME,
    object_type      VARCHAR(32),
    object_identity  TEXT,
    latest_version   INTEGER,
    latest_action    VARCHAR(32),
    last_changed_at  TIMESTAMPTZ,
    last_changed_by  TEXT,
    content_hash     CHAR(64),
    script_sql       TEXT
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = sys_audit, pg_catalog, dbo
AS $$
    WITH filtered_logs AS (
        SELECT DISTINCT ON (l.registry_id)
            l.registry_id,
            l.schema_name,
            l.object_type,
            l.object_identity,
            l.version_no,
            l.action_type,
            l.changed_at,
            l.session_user_name,
            l.hash_after,
            COALESCE(
                l.definition_after,
                format('-- DROPPED OBJECT: %s (%s)', l.object_identity, l.object_type)
            ) AS script_sql
        FROM sys_audit.ddl_version_log l
        WHERE l.action_type <> 'BASELINE'
          AND (p_batch_code IS NULL OR l.batch_code = p_batch_code)
          AND (p_since IS NULL OR l.changed_at >= p_since)
        ORDER BY l.registry_id, l.version_no DESC
    )
    SELECT
        CASE f.object_type
            WHEN 'table' THEN 1
            WHEN 'view' THEN 2
            WHEN 'materialized view' THEN 3
            WHEN 'function' THEN 4
            WHEN 'procedure' THEN 5
            WHEN 'index' THEN 6
            WHEN 'trigger' THEN 7
            ELSE 9
        END AS deploy_order,
        f.schema_name,
        f.object_type,
        f.object_identity,
        f.version_no AS latest_version,
        f.action_type AS latest_action,
        f.changed_at AS last_changed_at,
        f.session_user_name AS last_changed_by,
        f.hash_after AS content_hash,
        f.script_sql
    FROM filtered_logs f
    ORDER BY deploy_order, f.schema_name, f.object_identity;
$$;

GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA sys_audit TO owner_b10_haisausau;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA sys_audit TO owner_b10_haisausau;

COMMIT;
