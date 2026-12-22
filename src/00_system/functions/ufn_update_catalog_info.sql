CREATE OR REPLACE FUNCTION dbo.ufn_update_catalog_info(p_target_table REGCLASS, p_sources JSONB, IN p_printexec smallint DEFAULT 0)
RETURNS BIGINT
LANGUAGE plpgsql AS $$
    DECLARE
        v_item JSONB;
        v_source_table REGCLASS;
        v_target_keys JSONB;
        v_source_keys JSONB;

        v_join_clause TEXT;
        v_set_clause TEXT;
        v_diff_clause TEXT;
        v_sql TEXT;

        v_row_count BIGINT;
        v_total_count BIGINT := 0;
    BEGIN
        -- Kiểm tra danh sách bảng nguồn
        IF p_sources IS NULL OR jsonb_typeof(p_sources) <> 'array' OR jsonb_array_length(p_sources) = 0 THEN
            RAISE EXCEPTION
            'p_sources must be a non-empty JSON array';
        END IF;

        -- Duyệt từng bảng danh mục nguồn
        FOR v_item IN
        SELECT value
        FROM jsonb_array_elements(p_sources) LOOP
            -- Lấy thông tin cấu hình
            v_source_table := NULLIF(v_item ->> 'source_table', '')::REGCLASS;

            -- Chuẩn hóa target_key / source_key về JSONB array (hỗ trợ cả string đơn lẻ lẫn array nhiều trường)
            v_target_keys := CASE
                WHEN jsonb_typeof(v_item -> 'target_key') = 'string' THEN jsonb_build_array(v_item -> 'target_key')
                WHEN jsonb_typeof(v_item -> 'target_key') = 'array' THEN v_item -> 'target_key'
                ELSE NULL
            END;

            v_source_keys := CASE
                WHEN jsonb_typeof(v_item -> 'source_key') = 'string' THEN jsonb_build_array(v_item -> 'source_key')
                WHEN jsonb_typeof(v_item -> 'source_key') = 'array' THEN v_item -> 'source_key'
                ELSE NULL
            END;

            -- Kiểm tra cấu hình bảng nguồn, cặp khóa join và column_map
            IF v_source_table IS NULL
                OR v_target_keys IS NULL
                OR v_source_keys IS NULL
                OR jsonb_array_length(v_target_keys) = 0
                OR jsonb_array_length(v_target_keys) <> jsonb_array_length(v_source_keys)
                OR EXISTS (
                    SELECT 1
                    FROM jsonb_array_elements(v_target_keys || v_source_keys) AS k(val)
                    WHERE jsonb_typeof(k.val) <> 'string' OR NULLIF(k.val #>> '{}', '') IS NULL
                )
                OR jsonb_typeof(v_item -> 'column_map') <> 'object'
                OR v_item -> 'column_map' = '{}'::JSONB
                OR EXISTS (
                    SELECT 1
                    FROM jsonb_each(v_item -> 'column_map') AS cm(k, v)
                    WHERE NULLIF(cm.k, '') IS NULL
                        OR jsonb_typeof(cm.v) <> 'string'
                        OR NULLIF(cm.v #>> '{}', '') IS NULL
                ) THEN
                RAISE EXCEPTION
                'Invalid source configuration: %',
                    v_item;
            END IF;

            -- Tạo điều kiện JOIN theo thứ tự từng cặp (target_key, source_key)
            SELECT string_agg(format('t.%I = s.%I', t.val, s.val), ' AND ' ORDER BY t.ord)
            INTO v_join_clause
            FROM jsonb_array_elements_text(v_target_keys) WITH ORDINALITY AS t(val, ord)
            JOIN jsonb_array_elements_text(v_source_keys) WITH ORDINALITY AS s(val, ord)
                ON t.ord = s.ord;

            -- Tạo danh sách SET và điều kiện lọc dòng có thay đổi
            SELECT string_agg(format('%I = s.%I', key, value), ', ' ORDER BY key),
                string_agg(format('t.%I IS DISTINCT FROM s.%I', key, value), ' OR ' ORDER BY key)
            INTO v_set_clause,
                v_diff_clause
            FROM jsonb_each_text(v_item -> 'column_map');

            -- Tạo câu UPDATE (dùng alias t/s để tránh ambiguous column khi trùng tên cột)
            v_sql := format(
                'UPDATE %s AS t ' || CHR(10) ||
                'SET %s ' || CHR(10) ||
                'FROM %s AS s ' || CHR(10) ||
                'WHERE (%s) AND (%s)',
                p_target_table,
                v_set_clause,
                v_source_table,
                v_join_clause,
                v_diff_clause
            );

            -- In SQL trước khi thực thi nếu bật debug
            IF p_printexec = 1 THEN
                RAISE NOTICE '%',
                    v_sql;
            END IF;

            -- Thực thi UPDATE
            EXECUTE v_sql;

            GET DIAGNOSTICS v_row_count = ROW_COUNT;

            v_total_count := v_total_count + v_row_count;
        END LOOP;

        RETURN v_total_count;
    END;
$$;
