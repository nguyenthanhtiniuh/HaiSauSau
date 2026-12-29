-- ============================================================================
-- HaiSauSau - Hệ thống Audit & Versioning DDL (PostgreSQL 17)
-- File: 03_event_triggers.sql
-- Mục đích:
--   - Tạo 2 hàm trigger SECURITY DEFINER:
--       1. sys_audit.ufn_trg_ddl_command_end() -> bắt CREATE, ALTER, CREATE OR REPLACE, RENAME, COMMENT
--       2. sys_audit.ufn_trg_sql_drop()        -> bắt DROP (kể cả DROP CASCADE)
--   - Tạo 2 Event Trigger ở mức database:
--       1. trg_sys_audit_ddl_end
--       2. trg_sys_audit_ddl_drop
-- Lưu ý:
--   - Bắt buộc chạy bằng tài khoản superuser (postgres) vì PostgreSQL yêu cầu
--     quyền superuser để CREATE EVENT TRIGGER.
--   - Hỗ trợ cơ chế fail-open: nếu xảy ra ngoại lệ trong trigger, mặc định chỉ
--     ghi vào sys_audit.ddl_audit_error_log + RAISE WARNING, không làm lỗi DDL của ERP.
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- 1. Trigger Function cho ddl_command_end
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION sys_audit.ufn_trg_ddl_command_end()
RETURNS event_trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = sys_audit, pg_catalog, dbo
AS $$
DECLARE
    v_cfg            sys_audit.ddl_audit_config%ROWTYPE;
    v_cmd            RECORD;
    v_id             RECORD;
    v_obj_type       TEXT;
    v_schema         NAME;
    v_obj_name       TEXT;
    v_obj_identity   TEXT;
    v_seen_oids      OID[] := ARRAY[]::OID[];
    v_reg            sys_audit.ddl_object_registry%ROWTYPE;
    v_cap            RECORD;
    v_action         VARCHAR(32);
    v_next_ver       INTEGER;
    v_reg_id         BIGINT;
    v_raw_sql        TEXT;
    v_batch_code     VARCHAR(64);
    v_batch_id       BIGINT;
    v_task_code      VARCHAR(128);
    v_change_note    TEXT;
    v_err_detail     TEXT;
    v_err_context    TEXT;
BEGIN
    SELECT * INTO v_cfg FROM sys_audit.ddl_audit_config WHERE config_id = 1;
    IF NOT FOUND OR NOT v_cfg.is_enabled THEN
        RETURN;
    END IF;

    v_raw_sql     := current_query();
    v_batch_code  := NULLIF(btrim(current_setting('app.batch_code', TRUE)), '');
    v_task_code   := NULLIF(btrim(current_setting('app.task_code', TRUE)), '');
    v_change_note := NULLIF(btrim(current_setting('app.change_note', TRUE)), '');

    IF v_batch_code IS NOT NULL THEN
        SELECT b.batch_id INTO v_batch_id
        FROM sys_audit.ddl_deployment_batch b
        WHERE b.batch_code = v_batch_code;
    END IF;

    FOR v_cmd IN
        SELECT * FROM pg_event_trigger_ddl_commands()
    LOOP
        IF v_cmd.in_extension THEN
            CONTINUE;
        END IF;

        v_obj_type := lower(v_cmd.object_type);

        -- Bỏ qua index ngầm tạo bởi CREATE/ALTER TABLE (đã nằm trong snapshot của bảng)
        IF v_obj_type = 'index'
           AND v_cmd.command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'ALTER TABLE', 'SELECT INTO') THEN
            CONTINUE;
        END IF;

        -- Chuẩn hóa COMMENT ON COLUMN về đối tượng bảng cha để ghi lịch sử đầy đủ
        IF v_obj_type = 'table column' AND v_cmd.classid = 'pg_catalog.pg_class'::regclass THEN
            v_obj_type := 'table';
            SELECT * INTO v_id FROM pg_identify_object('pg_catalog.pg_class'::regclass, v_cmd.objid, 0);
        ELSE
            SELECT * INTO v_id FROM pg_identify_object(v_cmd.classid, v_cmd.objid, v_cmd.objsubid);
        END IF;

        v_schema       := COALESCE(v_id.schema::NAME, v_cmd.schema_name::NAME);
        v_obj_type     := COALESCE(lower(v_id.type), v_obj_type);
        v_obj_name     := COALESCE(v_id.name, v_cmd.object_identity);
        v_obj_identity := COALESCE(v_id.identity, v_cmd.object_identity);

        IF NOT sys_audit.ufn_should_track_object(v_schema, v_obj_type, v_obj_name) THEN
            CONTINUE;
        END IF;

        -- Chống lặp nhiều dòng cho cùng 1 OID trong 1 câu ALTER TABLE nhiều nhánh
        IF v_cmd.objid IS NOT NULL AND v_cmd.objid = ANY (v_seen_oids) THEN
            CONTINUE;
        END IF;
        IF v_cmd.objid IS NOT NULL THEN
            v_seen_oids := array_append(v_seen_oids, v_cmd.objid);
        END IF;

        -- Chụp snapshot hiện tại sau khi DDL chạy xong
        SELECT * INTO v_cap
        FROM sys_audit.ufn_capture_object_state(v_obj_type, v_cmd.objid);

        IF v_cap.content_hash IS NULL THEN
            CONTINUE;
        END IF;

        -- Tìm đối tượng trong registry: ưu tiên theo OID (để bắt RENAME/SET SCHEMA), sau đó theo identity
        v_reg := NULL;
        IF v_cmd.objid IS NOT NULL THEN
            SELECT * INTO v_reg
            FROM sys_audit.ddl_object_registry r
            WHERE r.object_oid = v_cmd.objid
              AND r.status = 'ACTIVE'
            LIMIT 1
            FOR UPDATE;
        END IF;

        IF v_reg.registry_id IS NULL THEN
            SELECT * INTO v_reg
            FROM sys_audit.ddl_object_registry r
            WHERE r.schema_name = v_schema
              AND r.object_type = v_obj_type
              AND r.object_identity = v_obj_identity
            LIMIT 1
            FOR UPDATE;
        END IF;

        -- Khử trùng lặp nếu code/cấu trúc và identity không đổi
        IF v_cfg.dedup_unchanged
           AND v_reg.registry_id IS NOT NULL
           AND v_reg.status = 'ACTIVE'
           AND v_reg.current_hash = v_cap.content_hash
           AND v_reg.schema_name = v_schema
           AND v_reg.object_identity = v_obj_identity THEN
            -- Vẫn cập nhật OID nếu có thay đổi ngầm
            IF v_reg.object_oid IS DISTINCT FROM v_cmd.objid THEN
                UPDATE sys_audit.ddl_object_registry
                SET object_oid = v_cmd.objid
                WHERE registry_id = v_reg.registry_id;
            END IF;
            CONTINUE;
        END IF;

        -- Xác định loại hành động
        IF v_reg.registry_id IS NULL OR v_reg.status = 'DROPPED' THEN
            v_action := 'CREATE';
        ELSIF v_cmd.command_tag LIKE 'CREATE%' THEN
            v_action := 'CREATE OR REPLACE';
        ELSIF v_cmd.command_tag LIKE 'ALTER%' AND v_raw_sql ~* '\mRENAME\M' THEN
            v_action := 'RENAME';
        ELSE
            v_action := 'ALTER';
        END IF;

        IF v_reg.registry_id IS NULL THEN
            v_next_ver := 1;
            INSERT INTO sys_audit.ddl_object_registry (
                schema_name, object_type, object_identity, object_name, object_oid,
                current_version, status, current_hash, current_definition, current_snapshot_json,
                last_modified_by, last_action, last_batch_id
            )
            VALUES (
                v_schema, v_obj_type, v_obj_identity, v_obj_name, v_cmd.objid,
                v_next_ver, 'ACTIVE', v_cap.content_hash, v_cap.definition_text, v_cap.snapshot_json,
                session_user, v_action, v_batch_id
            )
            RETURNING registry_id INTO v_reg_id;
        ELSE
            v_reg_id   := v_reg.registry_id;
            v_next_ver := v_reg.current_version + 1;

            -- Nếu đổi tên/chuyển schema trùng identity với 1 bản ghi DROPPED cũ, đổi nhãn bản ghi DROPPED cũ để giữ lịch sử
            IF v_reg.schema_name IS DISTINCT FROM v_schema
               OR v_reg.object_identity IS DISTINCT FROM v_obj_identity THEN
                UPDATE sys_audit.ddl_object_registry
                SET object_identity = object_identity || ' [archived#' || registry_id || ']'
                WHERE schema_name = v_schema
                  AND object_type = v_obj_type
                  AND object_identity = v_obj_identity
                  AND status = 'DROPPED'
                  AND registry_id <> v_reg_id;
            END IF;

            UPDATE sys_audit.ddl_object_registry
            SET schema_name           = v_schema,
                object_identity       = v_obj_identity,
                object_name           = v_obj_name,
                object_oid            = v_cmd.objid,
                current_version       = v_next_ver,
                status                = 'ACTIVE',
                current_hash          = v_cap.content_hash,
                current_definition    = v_cap.definition_text,
                current_snapshot_json = v_cap.snapshot_json,
                last_modified_at      = clock_timestamp(),
                last_modified_by      = session_user,
                last_action           = v_action,
                last_batch_id         = COALESCE(v_batch_id, last_batch_id)
            WHERE registry_id = v_reg_id;
        END IF;

        INSERT INTO sys_audit.ddl_version_log (
            registry_id, version_no, schema_name, object_type, object_identity, object_name, object_oid,
            action_type, command_tag,
            definition_before, definition_after,
            snapshot_before_json, snapshot_after_json,
            hash_before, hash_after,
            raw_sql, session_user_name, current_user_name,
            client_addr, client_port, application_name, backend_pid, txid,
            batch_id, batch_code, task_code, change_note
        )
        VALUES (
            v_reg_id, v_next_ver, v_schema, v_obj_type, v_obj_identity, v_obj_name, v_cmd.objid,
            v_action, v_cmd.command_tag,
            CASE WHEN v_reg.status = 'ACTIVE' THEN v_reg.current_definition ELSE NULL END,
            v_cap.definition_text,
            CASE WHEN v_reg.status = 'ACTIVE' THEN v_reg.current_snapshot_json ELSE NULL END,
            v_cap.snapshot_json,
            CASE WHEN v_reg.status = 'ACTIVE' THEN v_reg.current_hash ELSE NULL END,
            v_cap.content_hash,
            v_raw_sql, session_user, current_user,
            inet_client_addr(), inet_client_port(), current_setting('application_name', TRUE),
            pg_backend_pid(), txid_current(),
            v_batch_id, v_batch_code, v_task_code, v_change_note
        );
    END LOOP;

EXCEPTION WHEN OTHERS THEN
    IF COALESCE(v_cfg.fail_open, TRUE) THEN
        GET STACKED DIAGNOSTICS
            v_err_detail  = PG_EXCEPTION_DETAIL,
            v_err_context = PG_EXCEPTION_CONTEXT;
        BEGIN
            INSERT INTO sys_audit.ddl_audit_error_log (
                event_name, command_tag, error_state, error_message,
                error_detail, error_context, raw_sql
            )
            VALUES (
                tg_event, tg_tag, SQLSTATE, SQLERRM,
                v_err_detail, v_err_context, current_query()
            );
        EXCEPTION WHEN OTHERS THEN
            NULL;
        END;
        RAISE WARNING '[sys_audit] Bỏ qua lỗi ghi audit (fail-open): % (%)', SQLERRM, SQLSTATE;
    ELSE
        RAISE;
    END IF;
END;
$$;

-- ----------------------------------------------------------------------------
-- 2. Trigger Function cho sql_drop
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION sys_audit.ufn_trg_sql_drop()
RETURNS event_trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = sys_audit, pg_catalog, dbo
AS $$
DECLARE
    v_cfg         sys_audit.ddl_audit_config%ROWTYPE;
    v_drop        RECORD;
    v_reg         sys_audit.ddl_object_registry%ROWTYPE;
    v_reg_id      BIGINT;
    v_next_ver    INTEGER;
    v_raw_sql     TEXT;
    v_batch_code  VARCHAR(64);
    v_batch_id    BIGINT;
    v_task_code   VARCHAR(128);
    v_change_note TEXT;
    v_err_detail  TEXT;
    v_err_context TEXT;
BEGIN
    SELECT * INTO v_cfg FROM sys_audit.ddl_audit_config WHERE config_id = 1;
    IF NOT FOUND OR NOT v_cfg.is_enabled THEN
        RETURN;
    END IF;

    v_raw_sql     := current_query();
    v_batch_code  := NULLIF(btrim(current_setting('app.batch_code', TRUE)), '');
    v_task_code   := NULLIF(btrim(current_setting('app.task_code', TRUE)), '');
    v_change_note := NULLIF(btrim(current_setting('app.change_note', TRUE)), '');

    IF v_batch_code IS NOT NULL THEN
        SELECT b.batch_id INTO v_batch_id
        FROM sys_audit.ddl_deployment_batch b
        WHERE b.batch_code = v_batch_code;
    END IF;

    FOR v_drop IN
        SELECT *
        FROM pg_event_trigger_dropped_objects() d
        WHERE NOT d.is_temporary
    LOOP
        IF NOT sys_audit.ufn_should_track_object(v_drop.schema_name::NAME, v_drop.object_type, v_drop.object_name) THEN
            CONTINUE;
        END IF;

        -- Bỏ qua index bị drop dây chuyền khi bảng mẹ đã được ghi nhận DROP
        IF lower(v_drop.object_type) = 'index' AND NOT v_drop.original THEN
            CONTINUE;
        END IF;

        v_reg := NULL;
        IF v_drop.objid IS NOT NULL THEN
            SELECT * INTO v_reg
            FROM sys_audit.ddl_object_registry r
            WHERE r.object_oid = v_drop.objid
              AND r.status = 'ACTIVE'
            LIMIT 1
            FOR UPDATE;
        END IF;

        IF v_reg.registry_id IS NULL THEN
            SELECT * INTO v_reg
            FROM sys_audit.ddl_object_registry r
            WHERE r.schema_name = v_drop.schema_name::NAME
              AND r.object_type = lower(v_drop.object_type)
              AND r.object_identity = v_drop.object_identity
            LIMIT 1
            FOR UPDATE;
        END IF;

        IF v_reg.registry_id IS NULL THEN
            v_next_ver := 1;
            INSERT INTO sys_audit.ddl_object_registry (
                schema_name, object_type, object_identity, object_name, object_oid,
                current_version, status, current_hash, current_definition, current_snapshot_json,
                last_modified_by, last_action, last_batch_id
            )
            VALUES (
                v_drop.schema_name::NAME, lower(v_drop.object_type), v_drop.object_identity, v_drop.object_name, NULL,
                v_next_ver, 'DROPPED', NULL, NULL, NULL,
                session_user, 'DROP', v_batch_id
            )
            RETURNING registry_id INTO v_reg_id;
        ELSE
            v_reg_id   := v_reg.registry_id;
            v_next_ver := v_reg.current_version + 1;

            UPDATE sys_audit.ddl_object_registry
            SET object_oid            = NULL,
                current_version       = v_next_ver,
                status                = 'DROPPED',
                current_hash          = NULL,
                current_definition    = NULL,
                current_snapshot_json = NULL,
                last_modified_at      = clock_timestamp(),
                last_modified_by      = session_user,
                last_action           = 'DROP',
                last_batch_id         = COALESCE(v_batch_id, last_batch_id)
            WHERE registry_id = v_reg_id;
        END IF;

        INSERT INTO sys_audit.ddl_version_log (
            registry_id, version_no, schema_name, object_type, object_identity, object_name, object_oid,
            action_type, command_tag,
            definition_before, definition_after,
            snapshot_before_json, snapshot_after_json,
            hash_before, hash_after,
            raw_sql, session_user_name, current_user_name,
            client_addr, client_port, application_name, backend_pid, txid,
            batch_id, batch_code, task_code, change_note
        )
        VALUES (
            v_reg_id, v_next_ver, v_drop.schema_name::NAME, lower(v_drop.object_type),
            v_drop.object_identity, v_drop.object_name, v_drop.objid,
            'DROP', tg_tag,
            v_reg.current_definition, NULL,
            v_reg.current_snapshot_json, NULL,
            v_reg.current_hash, NULL,
            v_raw_sql, session_user, current_user,
            inet_client_addr(), inet_client_port(), current_setting('application_name', TRUE),
            pg_backend_pid(), txid_current(),
            v_batch_id, v_batch_code, v_task_code, v_change_note
        );
    END LOOP;

EXCEPTION WHEN OTHERS THEN
    IF COALESCE(v_cfg.fail_open, TRUE) THEN
        GET STACKED DIAGNOSTICS
            v_err_detail  = PG_EXCEPTION_DETAIL,
            v_err_context = PG_EXCEPTION_CONTEXT;
        BEGIN
            INSERT INTO sys_audit.ddl_audit_error_log (
                event_name, command_tag, error_state, error_message,
                error_detail, error_context, raw_sql
            )
            VALUES (
                tg_event, tg_tag, SQLSTATE, SQLERRM,
                v_err_detail, v_err_context, current_query()
            );
        EXCEPTION WHEN OTHERS THEN
            NULL;
        END;
        RAISE WARNING '[sys_audit] Bỏ qua lỗi ghi DROP audit (fail-open): % (%)', SQLERRM, SQLSTATE;
    ELSE
        RAISE;
    END IF;
END;
$$;

-- ----------------------------------------------------------------------------
-- 3. Đăng ký Event Triggers trên Database
-- ----------------------------------------------------------------------------
DROP EVENT TRIGGER IF EXISTS trg_sys_audit_ddl_end;
CREATE EVENT TRIGGER trg_sys_audit_ddl_end
    ON ddl_command_end
    WHEN TAG IN (
        'CREATE TABLE',
        'CREATE TABLE AS',
        'ALTER TABLE',
        'CREATE VIEW',
        'ALTER VIEW',
        'CREATE MATERIALIZED VIEW',
        'ALTER MATERIALIZED VIEW',
        'CREATE FUNCTION',
        'ALTER FUNCTION',
        'CREATE PROCEDURE',
        'ALTER PROCEDURE',
        'CREATE TRIGGER',
        'ALTER TRIGGER',
        'CREATE INDEX',
        'ALTER INDEX',
        'COMMENT'
    )
    EXECUTE FUNCTION sys_audit.ufn_trg_ddl_command_end();

DROP EVENT TRIGGER IF EXISTS trg_sys_audit_ddl_drop;
CREATE EVENT TRIGGER trg_sys_audit_ddl_drop
    ON sql_drop
    EXECUTE FUNCTION sys_audit.ufn_trg_sql_drop();

COMMIT;
