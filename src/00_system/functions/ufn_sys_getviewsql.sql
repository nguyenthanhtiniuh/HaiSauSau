CREATE OR REPLACE FUNCTION dbo.ufn_sys_getviewsql(
    p_tablename VARCHAR(128) DEFAULT NULL::VARCHAR
)
RETURNS TEXT
LANGUAGE plpgsql
AS $function$
-- Trả về chuỗi SQL tạo view SELECT * FROM <table> với LEFT JOIN bảng danh mục B20
-- Tự động phát hiện các cột <name>id và LEFT JOIN tương ứng:
--   itemid    -> b20item  (code AS itemcode, name AS itemname)
--   customerid -> b20customer (code AS customercode, name AS customername)
--   deptid    -> b20dept  (code AS deptcode, name AS deptname)
--   employeeid -> b20employee (code AS employeecode, name AS employeename)
--   branchcode -> b20branch (code AS branchcode, name AS branchname)
-- Bảng gốc được gán alias 't' để tránh lỗi ambiguous column name
-- Dùng cho việc tạo view Explorer, Editor của Command
-- Ví dụ: SELECT dbo.ufn_sys_getviewsql('b30bizdocdetailpartsummary');
DECLARE
    _sql TEXT;
    _col_list TEXT;
    _join_clause TEXT;
    _extra_cols TEXT;
    _rec RECORD;
    _col_name VARCHAR(128);
    _prefix VARCHAR(64);
    _table_name VARCHAR(128);
    _alias VARCHAR(16);
    _col_suffix VARCHAR(16);
    _col_exists BOOLEAN;
    _main_alias VARCHAR(16);
BEGIN
    -- Kiểm tra bảng tồn tại
    IF to_regclass('dbo.' || p_tablename) IS NULL THEN
        RAISE EXCEPTION 'Bảng % không tồn tại', p_tablename;
    END IF;

    -- Alias cho bảng gốc
    _main_alias := 't';

    _join_clause := '';
    _extra_cols := '';

    -- Duyệt qua tất cả các cột có đuôi 'id' trong bảng
    FOR _rec IN
        SELECT column_name
        FROM information_schema.columns
        WHERE table_schema = 'dbo'
          AND table_name = p_tablename
          AND column_name LIKE '%id'
          AND column_name <> 'id'
          AND column_name <> 'parentid'
          AND column_name <> 'partitemid'
        ORDER BY ordinal_position
    LOOP
        _col_name := _rec.column_name;

        -- Lấy prefix: bỏ 'id' ở cuối -> item, customer, dept, employee, branch
        _prefix := LEFT(_col_name, LENGTH(_col_name) - 2);

        -- Chuyển prefix thành chữ thường
        _prefix := LOWER(_prefix);

        -- Xác định bảng danh mục B20 tương ứng
        _table_name := NULL;
        _alias := NULL;
        _col_suffix := NULL;

        CASE _prefix
            WHEN 'item' THEN
                _table_name := 'b20item';
                _alias := 'i';
                _col_suffix := 'item';
            WHEN 'customer' THEN
                _table_name := 'b20customer';
                _alias := 'c';
                _col_suffix := 'customer';
            WHEN 'dept' THEN
                _table_name := 'b20dept';
                _alias := 'd';
                _col_suffix := 'dept';
            WHEN 'employee' THEN
                _table_name := 'b20employee';
                _alias := 'e';
                _col_suffix := 'employee';
            WHEN 'branch' THEN
                _table_name := 'b20branch';
                _alias := 'b';
                _col_suffix := 'branch';
            ELSE
                CONTINUE;
        END CASE;

        -- Kiểm tra bảng danh mục có tồn tại không
        IF to_regclass('dbo.' || _table_name) IS NOT NULL THEN
            -- Kiểm tra cột <name>id có tồn tại trong bảng gốc không
            SELECT EXISTS (
                SELECT 1
                FROM information_schema.columns
                WHERE table_schema = 'dbo'
                  AND table_name = p_tablename
                  AND column_name = _col_name
            ) INTO _col_exists;

            IF _col_exists THEN
                -- Thêm JOIN clause
                IF _join_clause <> '' THEN
                    _join_clause := _join_clause || ' ';
                END IF;
                _join_clause := _join_clause || FORMAT(
                    'LEFT JOIN dbo.%s %s ON %s.id = %s.%s',
                    _table_name, _alias, _alias, _main_alias, _col_name
                );

                -- Thêm cột code và name từ bảng danh mục
                IF _extra_cols <> '' THEN
                    _extra_cols := _extra_cols || ', ';
                END IF;
                _extra_cols := _extra_cols || FORMAT(
                    '%s.code AS %scode, %s.name AS %sname',
                    _alias, _col_suffix, _alias, _col_suffix
                );
            END IF;
        END IF;
    END LOOP;

    -- Lấy danh sách cột từ information_schema
    _col_list := '';
    FOR _rec IN
        SELECT column_name,
               ordinal_position
        FROM information_schema.columns
        WHERE table_schema = 'dbo'
          AND table_name = p_tablename
        ORDER BY ordinal_position
    LOOP
        IF _col_list <> '' THEN
            _col_list := _col_list || ', ';
        END IF;
        _col_list := _col_list || FORMAT('%s.%s', _main_alias, _rec.column_name);
    END LOOP;

    -- Thêm các cột từ bảng danh mục nếu có
    IF _extra_cols <> '' THEN
        _col_list := _col_list || ', ' || _extra_cols;
    END IF;

    -- Trả về chuỗi SQL tạo view
    _sql := FORMAT(
        'CREATE OR REPLACE VIEW dbo.v%s AS SELECT %s FROM dbo.%s %s%s;',
        p_tablename, _col_list, p_tablename, _main_alias, _join_clause
    );

    RETURN _sql;
END;
$function$;


SELECT * FROM ufn_sys_getviewsql('b30bizdocdetailpartsummary')