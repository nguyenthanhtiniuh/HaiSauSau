-- DROP PROCEDURE dbo.usp_sys_append(text, text, text, int4, int4, text);

CREATE OR REPLACE PROCEDURE dbo.usp_sys_append(IN p_tablesource text DEFAULT ''::text, IN p_tabledestination text DEFAULT ''::text, IN p_where_tablesource text DEFAULT ''::text, IN p_allownullvalue integer DEFAULT 0, IN p_insertintersectcolumn integer DEFAULT 0, IN p_columnlist text DEFAULT ''::text)
 LANGUAGE plpgsql
AS $procedure$

DECLARE
	_input_invalid BOOLEAN := dbo.ufn_sys_CheckInputSyntax(p_Where_TableSource);
	_message TEXT;
	_source_type TEXT := '';
	_dest_type TEXT := '';
	_Name TEXT;
	_Length INT;
	_Prec INT;
	_Scale INT;
	_Type TEXT;
	_DefaultValue TEXT;
	_FieldInsert TEXT := '';
	_FieldValue TEXT := '';
	_Command TEXT := '';
	_CheckColumn TEXT := '';
	_exists BOOLEAN;
    _column_info RECORD;
BEGIN
    p_TableSource := LOWER(p_TableSource);
    p_TableDestination := LOWER(p_TableDestination);
	p_ColumnList := LOWER(p_ColumnList);

	-- Kiểm tra input
	-- IF _input_invalid THEN
	-- 	SELECT dbo.ufn_sys_MessageText('InvalidInputSyntax', 1) INTO _message;
	-- 	RAISE EXCEPTION '%', _message;
	-- END IF;

	-- Nếu không truyền bảng thì bỏ qua
	IF p_TableSource IS NULL OR p_TableSource = '' OR p_TableDestination IS NULL OR p_TableDestination = '' THEN
		RETURN;
	END IF;

	-- Nếu có ColumnList thì tự động set cờ InsertIntersectColumn = 1
	IF COALESCE(p_ColumnList, '') <> '' THEN
		p_InsertIntersectColumn := 1;
	END IF;

	DROP TABLE IF EXISTS Tmp_ListColumn;
	CREATE TEMP TABLE Tmp_ListColumn (
		Name TEXT,
		Max_Length INT,
		Precision INT,
		Scale INT,
		Type TEXT
	);

    INSERT INTO Tmp_ListColumn (Name, Max_Length, Precision, Scale, Type)
    SELECT column_name, character_maximum_length, numeric_precision, numeric_scale, data_type
    FROM information_schema.columns
    WHERE table_name = p_TableDestination
        AND column_name <> 'timestamp'
        AND is_identity = 'NO'
        AND is_generated = 'NEVER';
	
	-- Nếu chỉ lấy cột giao nhau
	IF p_InsertIntersectColumn = 1 THEN
		IF COALESCE(p_ColumnList, '') <> '' THEN
			SELECT STRING_AGG(value, ',') INTO _CheckColumn
			FROM unnest(string_to_array(p_ColumnList, ',')) AS value
			WHERE value NOT IN (SELECT Name FROM Tmp_ListColumn);

			IF COALESCE(_CheckColumn, '') <> '' THEN
				RAISE EXCEPTION 'Error on usp_sys_Append: %: %',
					dbo.ufn_sys_MessageText('ColumnNotExist', 1), _CheckColumn;
			END IF;
		ELSE
			SELECT STRING_AGG(quote_ident(dest.column_name), ',') INTO p_ColumnList
			FROM information_schema.columns AS dest
				INNER JOIN information_schema.columns AS src ON dest.column_name = src.column_name
			WHERE dest.table_name = p_TableDestination
		 		AND src.table_name = p_TableSource
				AND dest.column_name <> 'timestamp'
				AND dest.is_identity = 'NO'
				AND dest.is_generated = 'NEVER';
		END IF;

		_FieldInsert := p_ColumnList;
		_FieldValue := p_ColumnList;
	ELSE
		FOR _Name, _Length, _Prec, _Scale, _Type IN
			SELECT Name, Max_Length, Precision, Scale, Type FROM Tmp_ListColumn
		LOOP
			_FieldInsert := _FieldInsert || CASE WHEN _FieldInsert <> '' THEN ',' ELSE '' END || quote_ident(_Name);

			EXECUTE FORMAT(
				'SELECT EXISTS (
					SELECT 1 FROM information_schema.columns
					WHERE table_name = %L AND column_name = %L
				)',
				p_TableSource, _Name
			) INTO _exists;

			IF _exists THEN
				_FieldValue := _FieldValue || CASE WHEN _FieldValue <> '' THEN ',' ELSE '' END || quote_ident(_Name);
			ELSE
				IF p_AllowNullValue = 0 THEN
					_DefaultValue := dbo.ufn_sys_DefaultField(_Type);
					_FieldValue := _FieldValue || CASE WHEN _FieldValue <> '' THEN ',' ELSE '' END || _DefaultValue;
				ELSE
					_FieldValue := _FieldValue || CASE WHEN _FieldValue <> '' THEN ',' ELSE '' END || 'NULL';
				END IF;
			END IF;
		END LOOP;
	END IF;

	-- Tạo câu lệnh INSERT
	IF COALESCE(_FieldInsert, '') <> '' THEN
		_Command := FORMAT(
	  'INSERT INTO %s (%s) SELECT %s FROM %s %s',
		  p_TableDestination,
		  _FieldInsert,
		  _FieldValue,
		  p_TableSource,
		  CASE WHEN COALESCE(p_Where_TableSource, '') <> '' 
		       THEN 'WHERE ' || p_Where_TableSource
		       ELSE '' END
		);

		EXECUTE _Command;
	END IF;
END;
$procedure$
;
