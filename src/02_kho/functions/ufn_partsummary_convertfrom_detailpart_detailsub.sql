CREATE OR REPLACE FUNCTION dbo.ufn_partsummary_convertfrom_detailpart_detailsub(p_idlist text DEFAULT NULL::text, p_idlist1 text DEFAULT NULL::text, p_branchcode character varying DEFAULT ''::character varying, p_docdate date DEFAULT NULL::date)
 RETURNS SETOF refcursor
 LANGUAGE plpgsql
AS $function$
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
        WITH detail_ranked AS (SELECT itemid, parentrowid, partitemid, bizdocid,
                                        ROW_NUMBER() OVER (PARTITION BY itemid,parentrowid ORDER BY builtinorder) AS rn_detail, 
                                        COUNT(*) OVER (PARTITION BY itemid, parentrowid) AS cnt_detail 
                                            FROM Tmp_IdList_BizDocDetailPart WHERE partitemid IS NOT NULL AND Quantity9 > 0),
            serial_ranked AS (SELECT itemid, parentrowid, builtinorder,bizdocid, ROW_NUMBER() OVER (PARTITION BY itemid,parentrowid ORDER BY builtinorder) AS rn_serial
                                             FROM Tmp_IdList_Ct10 WHERE partitemid IS NULL)
        UPDATE Tmp_IdList_Ct10 t
        SET partitemid = d.partitemid
        FROM serial_ranked s
        JOIN detail_ranked d ON s.itemid = d.itemid AND s.bizdocid = d.bizdocid AND d.rn_detail = ((s.rn_serial - 1) % d.cnt_detail) + 1
        WHERE t.itemid = s.itemid AND t.bizdocid = s.bizdocid AND t.builtinorder = s.builtinorder ;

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

        --SELECT * FROM Tmp_IdList_Ct11 ORDER BY builtinorder;

        SELECT * FROM Tmp_IdList_BizDocDetailPart ORDER BY builtinorder;

        RETURN NEXT _ref_1;

    END;
$function$;

;
BEGIN
    ;

   SELECT *
FROM dbo.ufn_partsummary_ConvertFrom_DetailPart_DetailSub(
    p_idlist := '{"Ct10":[{"bizdocid":null,"parentrowid":null,"rowid_part":null,"itemid":355521,"partitemid":361881,"quantity9":60.00000,"convertrate9":1.0,"quantity":60.00000,"builtinorder":0},{"bizdocid":null,"parentrowid":null,"rowid_part":null,"itemid":355521,"partitemid":361921,"quantity9":60.00000,"convertrate9":1.0,"quantity":60.00000,"builtinorder":1},{"bizdocid":null,"parentrowid":null,"rowid_part":null,"itemid":355561,"partitemid":361961,"quantity9":29.00000,"convertrate9":1.0,"quantity":29.00000,"builtinorder":0},{"bizdocid":null,"parentrowid":null,"rowid_part":null,"itemid":355561,"partitemid":362001,"quantity9":29.00000,"convertrate9":1.0,"quantity":29.00000,"builtinorder":1},{"bizdocid":null,"parentrowid":null,"rowid_part":null,"itemid":355561,"partitemid":361961,"quantity9":50.00000,"convertrate9":1.0,"quantity":50.00000,"builtinorder":0},{"bizdocid":null,"parentrowid":null,"rowid_part":null,"itemid":355561,"partitemid":362001,"quantity9":50.00000,"convertrate9":1.0,"quantity":50.00000,"builtinorder":1}]}',
    p_idlist1 := '{"Sub":[{"bizdocid":null,"rowid_sourcedoc":null,"itemid":355401,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TL0100","builtinorder":1},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":355401,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TL0101","builtinorder":2},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":355401,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TL0102","builtinorder":3},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":355401,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TL0103","builtinorder":4},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":355401,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TL0104","builtinorder":5},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":355401,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TL0105","builtinorder":6},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":355401,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TL0106","builtinorder":7},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":355401,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TL0107","builtinorder":8},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":355401,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TL0108","builtinorder":9},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":355401,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TL0109","builtinorder":10},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":361961,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBA100","builtinorder":11},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":361961,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBA101","builtinorder":12},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":361961,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBA102","builtinorder":13},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":361961,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBA103","builtinorder":14},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":361961,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBA104","builtinorder":15},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":361961,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBA105","builtinorder":16},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":361961,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBA106","builtinorder":17},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":361961,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBA107","builtinorder":18},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":361961,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBA108","builtinorder":19},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":361961,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBA109","builtinorder":20},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":362001,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBB100","builtinorder":21},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":362001,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBB101","builtinorder":22},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":362001,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBB102","builtinorder":23},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":362001,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBB103","builtinorder":24},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":362001,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBB104","builtinorder":25},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":362001,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBB105","builtinorder":26},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":362001,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBB106","builtinorder":27},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":362001,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBB107","builtinorder":28},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":362001,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBB108","builtinorder":29},{"bizdocid":null,"rowid_sourcedoc":null,"itemid":362001,"quantity9":1.0,"convertrate9":1.00000,"quantity":1.0,"itemserialno":"TBB109","builtinorder":30}]}',
    p_branchcode := 'A01')

;
    FETCH ALL IN ref1;

    COMMIT;

END;