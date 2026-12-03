CREATE OR REPLACE FUNCTION dbo.ufn_partsummary_ConvertFrom_DetailPart_DetailSub_AfterTransaction(p_idlist text DEFAULT NULL::text,
    p_idlist1 text DEFAULT NULL::text, p_branchcode character varying DEFAULT ''::character varying, p_docdate date DEFAULT NULL::date)
RETURNS SETOF refcursor
LANGUAGE plpgsql AS $function$
    DECLARE
        _ref_1 refcursor := 'ref1';
        _DocDate DATE := COALESCE(p_DocDate, CURRENT_DATE);
        _rec RECORD;
        _rec1 RECORD;
    BEGIN
        /*Added feature: Perform synthesis of air conditioner coding parts + non-set codes*/
        IF dbo.ufn_sys_isjson(p_IdList) = 0 THEN
            RETURN;
        END IF;
        --1. Lấy dữ liệu 
        --1.1.Chi tiết thành phần: 
        --bizdocid,parentrowid,rowid_part,itemid,partitemid,quantity9
        DROP TABLE
        IF EXISTS Tmp_IdList_BizDocDetailPart;
        CREATE TEMP TABLE Tmp_IdList_BizDocDetailPart ON COMMIT DROP AS
        SELECT a.*
        FROM (SELECT * FROM jsonb_each(dbo.ufn_sys_json_lowerkey(p_IdList::jsonb)) LIMIT 1) AS j,
            LATERAL jsonb_to_recordset(CASE WHEN jsonb_typeof(j.value) = 'array' THEN j.value ELSE NULL END) AS a(bizdocid varchar(16),
            parentrowid varchar(16) /*Key liên kết bảng Part với bảng Chi tiết*/, rowid_part varchar(16), itemid int,
            partitemid int, Quantity9 NUMERIC(16, 5), convertrate9 numeric(15, 5), Quantity NUMERIC(16, 5), builtinorder int);
        --1.2. Chi tiết theo serial: 
        --bizdocid,rowid_sourcedoc,itemid,partitemid,quantity9,itemserialno
        DROP TABLE
        IF EXISTS Tmp_IdList_Ct10;
        CREATE TEMP TABLE Tmp_IdList_Ct10 ON COMMIT DROP AS
        SELECT a.*
        FROM (SELECT * FROM jsonb_each(dbo.ufn_sys_json_lowerkey(p_IdList1::jsonb)) LIMIT 1) AS j,
            LATERAL jsonb_to_recordset(CASE WHEN jsonb_typeof(j.value) = 'array' THEN j.value ELSE NULL END) AS a(bizdocid varchar(16),
            parentrowid varchar(16), rowid_sourcedoc varchar(16) /*Key liên kết bảng Sub với bảng Chi tiết*/, itemid int,
            partitemid int /*Bổ sung thêm trường mã part chi tiết để tổng hợp*/, itemserialno varchar(48), Quantity9 NUMERIC(16,
            5), convertrate9 numeric(15, 5), Quantity NUMERIC(16, 5), builtinorder int);

        UPDATE Tmp_IdList_Ct10
        SET parentrowid = rowid_sourcedoc;

        --2. Append dữ liệu vào 1 bảng result   
        DROP TABLE
        IF EXISTS Tmp_IdList_Ct11;
        CREATE TEMP TABLE Tmp_IdList_Ct11 ON COMMIT DROP AS
        SELECT ps.bizdocid,
            ps.parentrowid,
            ps.rowid_part,
            ps.itemid /*Mã bộ*/,
            ps.partitemid /*Mã chi tiết*/,
            ps.quantity9,
            ps.convertrate9,
            ps.quantity,
            ps.rowid_sourcedoc,
            ps.itemserialno,
            ps.builtinorder,
            item.itemtype /*Thông tin Danh mục vật tư*/
        FROM b30bizdocdetailpartsummary ps
        LEFT JOIN dbo.b20item item ON ps.itemid = item.id
        LIMIT 0;
        --2.1. Append dữ liệu từ Chi tiết thành phần
        --CALL dbo.usp_sys_append(p_tablesource := 'Tmp_IdList_BizDocDetailPart'::text,p_tabledestination := 'Tmp_IdList_Ct11'::text);

        --2.2. Phân bổ partitemid cho các dòng serial không có partitemid
        -- Mỗi dòng serial nhận partitemid của dòng DetailPart tương ứng
        -- theo thứ tự builtinorder, phân phối đều theo vòng tròn
        WITH detail_ranked AS (SELECT itemid, parentrowid, partitemid, 
                                        ROW_NUMBER() OVER (PARTITION BY itemid,parentrowid ORDER BY builtinorder) AS rn_detail, 
                                        COUNT(*) OVER (PARTITION BY itemid, parentrowid) AS cnt_detail 
                                            FROM Tmp_IdList_BizDocDetailPart WHERE partitemid IS NOT NULL AND Quantity9 > 0),
            serial_ranked AS (SELECT itemid, parentrowid, builtinorder, ROW_NUMBER() OVER (PARTITION BY itemid,parentrowid ORDER BY builtinorder) AS rn_serial
                                             FROM Tmp_IdList_Ct10 WHERE partitemid IS NULL)
        UPDATE Tmp_IdList_Ct10 t
        SET partitemid = d.partitemid
        FROM serial_ranked s
        JOIN detail_ranked d ON s.itemid = d.itemid AND s.parentrowid = d.parentrowid AND d.rn_detail = ((s.rn_serial - 1) % d.cnt_detail) + 1
        WHERE t.itemid = s.itemid AND t.parentrowid = s.parentrowid AND t.builtinorder = s.builtinorder ;

        --2.3. Append dữ liệu từ Chi tiết theo serial
        CALL dbo.usp_sys_append(p_tablesource := 'Tmp_IdList_Ct10'::text, p_tabledestination := 'Tmp_IdList_Ct11'::text);

        UPDATE Tmp_IdList_Ct11
        SET convertrate9 = COALESCE(convertrate9, 1),
            quantity = quantity9 * COALESCE(convertrate9, 1),
            partitemid = iif(partitemid = 0, NULL, partitemid);

        --2.4. Update thông tin Danh mục vật tư
        PERFORM dbo.ufn_update_catalog_info('Tmp_IdList_Ct11'::REGCLASS,
            '[{"source_table": "dbo.b20item","target_key": "itemid","source_key": "id","column_map": {"itemtype": "itemtype" }}]'::JSONB,
            0::int2);
        --3. Trả dữ liệu kết quả
        OPEN _ref_1 FOR

        SELECT *
        FROM Tmp_IdList_Ct11
        ORDER BY builtinorder;

        RETURN NEXT _ref_1;

    END;
$function$;
BEGIN
    ;

    SELECT *
    FROM dbo.ufn_partsummary_ConvertFrom_DetailPart_DetailSub_AfterTransaction(p_idlist := '{"Ct10":[{"bizdocid":"A010000599DO","parentrowid":"A010002957DO","rowid_part":"A015007029DO","itemid":2441,"partitemid":2521,"quantity9":2.00000,"convertrate9":1.00000,"quantity":2.00000,"builtinorder":0},{"bizdocid":"A010000599DO","parentrowid":"A010002957DO","rowid_part":"A015007027DO","itemid":2441,"partitemid":2481,"quantity9":2.00000,"convertrate9":1.00000,"quantity":2.00000,"builtinorder":1}]}',
        p_idlist1 := '{"Phys":[{"bizdocid":"A010000599DO","rowid_sourcedoc":"A010002957DO","itemid":2441,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"CN1","builtinorder":1},{"bizdocid":"A010000599DO","rowid_sourcedoc":"A010002957DO","itemid":2441,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"CN2","builtinorder":2},{"bizdocid":"A010000599DO","rowid_sourcedoc":"A010002957DO","itemid":2441,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"CN3","builtinorder":3},{"bizdocid":"A010000599DO","rowid_sourcedoc":"A010002957DO","itemid":2441,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"CN4","builtinorder":4}]}',
        p_branchcode := 'A01');
    FETCH ALL IN ref1;

    COMMIT;

END;
