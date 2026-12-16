CREATE OR REPLACE FUNCTION dbo.ufn_partsummary_convertfrom_detailpart_detailsub(p_detail text DEFAULT NULL::text,p_detailpart text DEFAULT NULL::text
,p_serial text DEFAULT NULL::text,p_branchcode character varying DEFAULT ''::character varying,p_docdate date DEFAULT NULL::date)
RETURNS SETOF refcursor
LANGUAGE plpgsql AS $function$
    DECLARE
        _ref_1 refcursor := 'ref1';
        _ref_2 refcursor := 'ref2';
        _ref_3 refcursor := 'ref3';
        _ref_4 refcursor := 'ref4';
        _DocDate DATE := COALESCE(p_DocDate,CURRENT_DATE);
        _rec RECORD;
        _rec1 RECORD;
        _int int := 0;
    BEGIN
        /*Added feature: Perform synthesis of air conditioner coding parts + non-set codes*/
        IF dbo.ufn_sys_isjson(p_detail) = 0 THEN
            RETURN;
        END IF;

        -- trunght lấy danh sách mặt hàng
        DROP TABLE
        IF EXISTS Tmp_Detail;
        CREATE TEMP TABLE Tmp_Detail ON COMMIT DROP AS
        SELECT a.*
        FROM (SELECT * FROM jsonb_each(dbo.ufn_sys_json_lowerkey(p_detail::jsonb)) LIMIT 1) AS j
             ,LATERAL jsonb_to_recordset(CASE WHEN jsonb_typeof(j.value) = 'array' THEN j.value ELSE NULL END) AS a(bizdocid varchar(16)
             ,rowid varchar(16),builtinorder int,itemid int,quantity9 numeric(18,5),convertrate9 numeric(18,5),quantity numeric(18
             ,5),itemtype int,id int);

        --1. Lấy dữ liệu 
        --1.1.Chi tiết thành phần: 
        --bizdocid,parentrowid,rowid_part,itemid,partitemid,quantity9
        DROP TABLE
        IF EXISTS Tmp_IdList_DetailPart;
        CREATE TEMP TABLE Tmp_IdList_DetailPart ON COMMIT DROP AS
        SELECT a.*
        FROM (SELECT * FROM jsonb_each(dbo.ufn_sys_json_lowerkey(p_DetailPart::jsonb)) LIMIT 1) AS j
             ,LATERAL jsonb_to_recordset(CASE WHEN jsonb_typeof(j.value) = 'array' THEN j.value ELSE NULL END) AS a(bizdocid varchar(16)
             ,parentrowid varchar(16) /*Key liên kết bảng Part với bảng Chi tiết*/,rowid_part varchar(16),itemid int,partitemid int
             ,Quantity9 NUMERIC(16,5),convertrate9 numeric(15,5),Quantity NUMERIC(16,5),builtinorder int,itemtype int,_ParentIdentityKey int
             ,builtinorder_detail int);
        --1.1.1

        UPDATE Tmp_IdList_DetailPart
        SET builtinorder_detail = dt.builtinorder
        FROM Tmp_Detail dt
        WHERE Tmp_IdList_DetailPart._ParentIdentityKey = dt.id;

        --1.2. Chi tiết theo serial: 
        --bizdocid,rowid_sourcedoc,itemid,partitemid,quantity9,itemserialno
        DROP TABLE
        IF EXISTS Tmp_IdList_serial;
        CREATE TEMP TABLE Tmp_IdList_serial ON COMMIT DROP AS
        SELECT a.*
        FROM (SELECT * FROM jsonb_each(dbo.ufn_sys_json_lowerkey(p_serial::jsonb)) LIMIT 1) AS j
             ,LATERAL jsonb_to_recordset(CASE WHEN jsonb_typeof(j.value) = 'array' THEN j.value ELSE NULL END) AS a(bizdocid varchar(16)
             ,parentrowid varchar(16),rowid_sourcedoc varchar(16),itemid int,partitemid int /*Bổ sung thêm trường mã part chi tiết để tổng hợp*/
             ,itemserialno varchar(48),Quantity9 NUMERIC(16,5),convertrate9 numeric(15,5),Quantity NUMERIC(16,5),builtinorder int
             ,itemtype int,builtinorder_detail int);

        UPDATE Tmp_IdList_serial
        SET parentrowid = rowid_sourcedoc;

        --2. Append dữ liệu vào 1 bảng result   
        DROP TABLE
        IF EXISTS Tmp_IdList_Ct11;
        CREATE TEMP TABLE Tmp_IdList_Ct11 ON COMMIT DROP AS
        SELECT ps.bizdocid
               ,ps.parentrowid
               ,ps.rowid_part
               ,ps.itemid /*Mã bộ*/
               ,ps.partitemid /*Mã chi tiết*/
               ,ps.quantity9
               ,ps.convertrate9
               ,ps.quantity
               ,ps.rowid_sourcedoc
               ,ps.itemserialno
               ,ps.builtinorder
               ,item.itemtype /*Thông tin Danh mục vật tư*/
               ,_int AS builtinorder_detail
        FROM b30bizdocdetailpartsummary ps
        LEFT JOIN dbo.b20item item ON ps.itemid = item.id
        LIMIT 0;
        --2.1. Append dữ liệu từ Chi tiết thành phần
        --CALL dbo.usp_sys_append(p_tablesource := 'Tmp_IdList_BizDocDetailPart'::text,p_tabledestination := 'Tmp_IdList_Ct11'::text);

        --2.2. Phân bổ partitemid cho các dòng serial không có partitemid
        -- Mỗi dòng serial nhận partitemid của dòng DetailPart tương ứng
        -- theo thứ tự builtinorder, phân phối đều theo vòng tròn
        WITH detail_ranked AS (SELECT itemid,parentrowid,partitemid,bizdocid,builtinorder_detail,ROW_NUMBER() OVER (PARTITION BY itemid
             ,parentrowid ORDER BY builtinorder) AS rn_detail,COUNT(*) OVER (PARTITION BY itemid,parentrowid) AS cnt_detail FROM Tmp_IdList_DetailPart WHERE partitemid IS NOT NULL AND Quantity9 > 0)
             ,serial_ranked AS (SELECT itemid,parentrowid,builtinorder,bizdocid,ROW_NUMBER() OVER (PARTITION BY itemid,parentrowid ORDER BY builtinorder) AS rn_serial FROM Tmp_IdList_serial WHERE partitemid IS NULL)
        UPDATE Tmp_IdList_serial t
        SET itemid = d.itemid
            ,builtinorder_detail = d.builtinorder_detail
            ,partitemid = s.itemid --partitemid là Mã chi tiết (Cục nóng, Cục lạnh), Mã vật tư hàng hóa (Ti vi)
        FROM serial_ranked s
        LEFT JOIN detail_ranked d ON s.itemid = d.partitemid AND s.bizdocid IS NOT DISTINCT
        FROM d.bizdocid AND d.rn_detail = ((s.rn_serial - 1) % d.cnt_detail) + 1
        WHERE t.itemid = s.itemid AND t.partitemid IS NULL;

        -- 2.2. Phân bổ builtinorder từ Tmp_Detail xuống Tmp_IdList_serial theo quantity9
        -- Mỗi dòng Detail có quantity9 dòng Serial tương ứng, tất cả nhận builtinorder của dòng Detail đó

        OPEN _ref_2 FOR
        WITH detail_expanded AS (SELECT itemid,builtinorder,generate_series(1,COALESCE(quantity9,0)::int) AS seq FROM Tmp_Detail WHERE itemid IS NOT NULL AND quantity9 > 0 AND NOT EXISTS (SELECT builtinorder_detail FROM Tmp_IdList_serial WHERE Tmp_Detail.builtinorder = builtinorder_detail))

             ,detail_ranked AS (SELECT itemid,builtinorder,ROW_NUMBER() OVER (PARTITION BY itemid ORDER BY builtinorder,seq) AS rn_expanded FROM detail_expanded)
        SELECT *
        FROM detail_ranked;

        -- OPEN _ref_3 FOR
        -- SELECT itemid
        --        ,builtinorder
        --        ,generate_series(1,COALESCE(quantity9,0)::int) AS seq
        -- FROM Tmp_Detail
        -- WHERE itemid IS NOT NULL AND quantity9 > 0 AND NOT EXISTS (SELECT builtinorder_detail FROM Tmp_IdList_serial WHERE Tmp_Detail.builtinorder = builtinorder_detail);

        OPEN _ref_4 FOR
        SELECT partitemid
               ,ROW_NUMBER() OVER (PARTITION BY partitemid ORDER BY builtinorder) AS rn_serial
        FROM Tmp_IdList_serial
        WHERE COALESCE(builtinorder_detail,0) = 0;

        WITH detail_expanded AS (SELECT itemid,builtinorder,generate_series(1,COALESCE(quantity9,0)::int) AS seq FROM Tmp_Detail WHERE itemid IS NOT NULL AND quantity9 > 0 AND NOT EXISTS (SELECT builtinorder_detail FROM Tmp_IdList_serial WHERE Tmp_Detail.builtinorder = builtinorder_detail))

             ,detail_ranked AS (SELECT itemid,builtinorder,ROW_NUMBER() OVER (PARTITION BY itemid ORDER BY builtinorder,seq) AS rn_expanded FROM detail_expanded)

             ,serial_ranked AS (SELECT itemserialno, partitemid,ROW_NUMBER() OVER (PARTITION BY partitemid ORDER BY builtinorder) AS rn_serial FROM Tmp_IdList_serial WHERE COALESCE(builtinorder_detail
             ,0) = 0)

        UPDATE Tmp_IdList_serial t
        SET builtinorder_detail = d.builtinorder
        FROM serial_ranked s
        LEFT JOIN detail_ranked d ON s.partitemid = d.itemid AND d.rn_expanded = s.rn_serial
        WHERE t.itemserialno = s.itemserialno AND COALESCE(t.builtinorder_detail,0) = 0;

        --2.3. Append dữ liệu từ Chi tiết theo serial
        CALL dbo.usp_sys_append(p_tablesource := 'Tmp_IdList_serial'::text,p_tabledestination := 'Tmp_IdList_Ct11'::text);

        UPDATE Tmp_IdList_Ct11
        SET convertrate9 = COALESCE(convertrate9,1)
            ,quantity = quantity9 * COALESCE(convertrate9,1)
            ,partitemid = iif(partitemid = 0,NULL,partitemid);

        --2.4. Update thông tin Danh mục vật tư
        PERFORM dbo.ufn_update_catalog_info('Tmp_IdList_Ct11'::REGCLASS,'[{"source_table": "dbo.b20item","target_key": "itemid","source_key": "id","column_map": {"itemtype": "itemtype" }}]'::JSONB
            ,0::int2);

        --3. Trả dữ liệu kết quả
        OPEN _ref_1 FOR
        SELECT *
        FROM Tmp_IdList_Ct11
        ORDER BY builtinorder;

        --        OPEN _ref_2 FOR
        --   SELECT itemid,bizdocid,builtinorder,quantity9,ROW_NUMBER() OVER (PARTITION BY itemid,quantity9 ORDER BY builtinorder) AS rn_detail
        --          ,COUNT(*) OVER (PARTITION BY itemid) AS cnt_detail FROM Tmp_Detail WHERE itemid IS NOT NULL AND Quantity9 > 0;

        --RETURN NEXT _ref_2;
        --RETURN NEXT _ref_3;
        --RETURN NEXT _ref_4;

        RETURN NEXT _ref_1;

    END;
$function$;

SELECT *
FROM dbo.ufn_partsummary_ConvertFrom_DetailPart_DetailSub(p_detail := '{"Ct0":[{"id":478,"bizdocid":"A010000869DO","rowid":"A010004055DO","itemid":355401,"quantity9":5.00000,"convertrate9":1.00000,"quantity":5.00000,"builtinorder":1,"itemtype":2},{"id":479,"bizdocid":"A010000869DO","rowid":"A010004057DO","itemid":355401,"quantity9":5.00000,"convertrate9":1.00000,"quantity":5.00000,"builtinorder":2,"itemtype":2},{"id":480,"bizdocid":"A010000869DO","rowid":"A010004059DO","itemid":355441,"quantity9":10.00000,"convertrate9":1.00000,"quantity":10.00000,"builtinorder":3,"itemtype":2},{"id":481,"bizdocid":"A010000869DO","rowid":"A010004061DO","itemid":355481,"quantity9":10.00000,"convertrate9":1.00000,"quantity":10.00000,"builtinorder":4,"itemtype":2},{"id":482,"bizdocid":"A010000869DO","rowid":"A010004063DO","itemid":355521,"quantity9":10.00000,"convertrate9":1.00000,"quantity":10.00000,"builtinorder":5,"itemtype":3},{"id":483,"bizdocid":"A010000869DO","rowid":"A010004065DO","itemid":355561,"quantity9":5.00000,"convertrate9":1.00000,"quantity":5.00000,"builtinorder":6,"itemtype":3},{"id":484,"bizdocid":"A010000869DO","rowid":"A010004067DO","itemid":355561,"quantity9":15.00000,"convertrate9":1.00000,"quantity":15.00000,"builtinorder":7,"itemtype":3}]}'
     ,p_detailpart := '{"Ct10":[{"bizdocid":"A010000869DO","parentrowid":"A010004067DO","rowid_part":"A015007163RC","itemid":355561,"partitemid":361961,"quantity9":15.00000,"convertrate9":1.00000,"quantity":15.00000,"builtinorder":0,"itemtype":3,"_ParentIdentityKey":484},{"bizdocid":"A010000869DO","parentrowid":"A010004065DO","rowid_part":"A015007167RC","itemid":355561,"partitemid":361961,"quantity9":5.00000,"convertrate9":1.00000,"quantity":5.00000,"builtinorder":0,"itemtype":3,"_ParentIdentityKey":483},{"bizdocid":"A010000869DO","parentrowid":"A010004067DO","rowid_part":"A015007161RC","itemid":355561,"partitemid":362001,"quantity9":15.00000,"convertrate9":1.00000,"quantity":15.00000,"builtinorder":1,"itemtype":3,"_ParentIdentityKey":484},{"bizdocid":"A010000869DO","parentrowid":"A010004065DO","rowid_part":"A015007165RC","itemid":355561,"partitemid":362001,"quantity9":5.00000,"convertrate9":1.00000,"quantity":5.00000,"builtinorder":1,"itemtype":3,"_ParentIdentityKey":483},{"bizdocid":"A010000869DO","parentrowid":"A010004063DO","rowid_part":"A015007171RC","itemid":355521,"partitemid":361881,"quantity9":10.00000,"convertrate9":1.00000,"quantity":10.00000,"builtinorder":0,"itemtype":3,"_ParentIdentityKey":482},{"bizdocid":"A010000869DO","parentrowid":"A010004063DO","rowid_part":"A015007169RC","itemid":355521,"partitemid":361921,"quantity9":10.00000,"convertrate9":1.00000,"quantity":10.00000,"builtinorder":1,"itemtype":3,"_ParentIdentityKey":482}]}'
     ,p_serial := '{"Sub":[{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355401,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0100","builtinorder":1,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355401,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0101","builtinorder":2,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355401,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0102","builtinorder":3,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355401,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0103","builtinorder":4,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355401,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0104","builtinorder":5,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355401,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0105","builtinorder":6,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355401,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0106","builtinorder":7,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355401,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0107","builtinorder":8,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355401,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0108","builtinorder":9,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355401,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0109","builtinorder":10,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355441,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0200","builtinorder":11,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355441,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0201","builtinorder":12,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355441,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0202","builtinorder":13,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355441,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0203","builtinorder":14,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355441,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0204","builtinorder":15,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355441,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0205","builtinorder":16,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355441,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0206","builtinorder":17,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355441,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0207","builtinorder":18,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355441,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0208","builtinorder":19,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355441,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0209","builtinorder":20,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355481,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0300","builtinorder":21,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355481,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0301","builtinorder":22,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355481,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0302","builtinorder":23,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355481,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0303","builtinorder":24,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355481,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0304","builtinorder":25,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355481,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0305","builtinorder":26,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355481,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0306","builtinorder":27,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355481,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0307","builtinorder":28,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355481,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0308","builtinorder":29,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":355481,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TL0309","builtinorder":30,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361881,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0001","builtinorder":31,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361921,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0002","builtinorder":32,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361961,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0003","builtinorder":33,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":362001,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0004","builtinorder":34,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361881,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0005","builtinorder":35,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361921,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0006","builtinorder":36,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361961,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0007","builtinorder":37,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":362001,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0008","builtinorder":38,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361881,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0009","builtinorder":39,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361921,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0010","builtinorder":40,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361961,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0011","builtinorder":41,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":362001,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0012","builtinorder":42,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361881,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0013","builtinorder":43,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361921,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0014","builtinorder":44,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361961,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0015","builtinorder":45,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":362001,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0016","builtinorder":46,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361881,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0017","builtinorder":47,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361921,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0018","builtinorder":48,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361961,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0019","builtinorder":49,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":362001,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0020","builtinorder":50,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361881,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0021","builtinorder":51,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361921,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0022","builtinorder":52,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361961,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0023","builtinorder":53,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":362001,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0024","builtinorder":54,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361881,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0025","builtinorder":55,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361921,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0026","builtinorder":56,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361961,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0027","builtinorder":57,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":362001,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0028","builtinorder":58,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361881,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0029","builtinorder":59,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361921,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0030","builtinorder":60,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361961,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0031","builtinorder":61,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":362001,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0032","builtinorder":62,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361881,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0033","builtinorder":63,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361921,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0034","builtinorder":64,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361961,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0035","builtinorder":65,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":362001,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0036","builtinorder":66,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361881,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0037","builtinorder":67,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361921,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0038","builtinorder":68,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":361961,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0039","builtinorder":69,"itemtype":2},{"bizdocid":"A010000869DO","rowid_sourcedoc":"","itemid":362001,"quantity9":1.00000,"convertrate9":1.00000,"quantity":1.00000,"itemserialno":"TB0040","builtinorder":70,"itemtype":2}]}'
     ,p_branchcode := 'A01')
