/*Added feature: Perform synthesis of air conditioner coding parts + non-set codes*/
CREATE OR REPLACE FUNCTION dbo.ufn_partsummary_ConvertFrom_DetailSub_DetailPart(p_idlist text DEFAULT NULL::text,p_idlist1 text DEFAULT NULL::text
,p_branchcode character varying DEFAULT ''::character varying,p_docdate date DEFAULT NULL::date)
RETURNS SETOF refcursor
LANGUAGE plpgsql AS $function$
    DECLARE
        _ref_1 refcursor := 'ref1';
        _DocDate DATE := COALESCE(p_DocDate,CURRENT_DATE);
    BEGIN
        IF dbo.ufn_sys_isjson(p_IdList) = 0 THEN
            RETURN;
        END IF;
        -- 	1. Lấy dữ liệu 
        -- 		a. Chi tiết thành phần:--bizdocid	rowid_sourcedoc		itemid	partitemid	quantity9	itemserialno
        DROP TABLE
        IF EXISTS Tmp_IdList_DetailSub;
        CREATE TEMP TABLE Tmp_IdList_DetailSub ON COMMIT DROP AS
        SELECT a.*
        FROM (SELECT * FROM jsonb_each(dbo.ufn_sys_json_lowerkey(p_IdList::jsonb)) LIMIT 1) AS j
             ,LATERAL jsonb_to_recordset(CASE WHEN jsonb_typeof(j.value) = 'array' THEN j.value ELSE NULL END) AS a(bizdocid varchar(16)
             ,rowid_sourcedoc varchar(16),itemid int,partitemid INt,Quantity9 NUMERIC(16,5),convertrate9 int,Quantity NUMERIC(16
             ,5));
        -- 		b. Chi tiết theo serial:bizdocid,parentrowid,rowid_part,itemid,partitemid,quantity9
        DROP TABLE
        IF EXISTS Tmp_IdList_Ct10;
        CREATE TEMP TABLE Tmp_IdList_Ct10 ON COMMIT DROP AS
        SELECT a.*
        FROM (SELECT * FROM jsonb_each(dbo.ufn_sys_json_lowerkey(p_IdList1::jsonb)) LIMIT 1) AS j
             ,LATERAL jsonb_to_recordset(CASE WHEN jsonb_typeof(j.value) = 'array' THEN j.value ELSE NULL END) AS a(bizdocid varchar(16)
             ,parentrowid varchar(16),rowid_part varchar(16),itemid int,partitemid INt,itemserialno varchar(48),Quantity9 NUMERIC(16
             ,5),convertrate9 int,Quantity NUMERIC(16,5));
        -- 	2. Append dữ liệu vào 1 bảng result   
        DROP TABLE
        IF EXISTS Tmp_IdList_Ct11;
        CREATE TEMP TABLE Tmp_IdList_Ct11 ON COMMIT DROP AS
        SELECT bizdocid
               ,parentrowid
               ,rowid_part
               ,partitemid
               ,quantity
               ,convertrate9
               ,quantity9
               ,rowid_sourcedoc
               ,itemserialno
        FROM b30bizdocdetailpartsummary
        LIMIT 0;
        -- 2.1. Append dữ liệu từ Chi tiết thành phần
        CALL dbo.usp_sys_append(p_tablesource := 'Tmp_IdList_DetailSub'::text,p_tabledestination := 'Tmp_IdList_Ct11'::text);
        -- 2.1. Append dữ liệu từ Chi tiết theo serial
        CALL dbo.usp_sys_append(p_tablesource := 'Tmp_IdList_Ct10'::text,p_tabledestination := 'Tmp_IdList_Ct11'::text);
        UPDATE Tmp_IdList_Ct11
        SET convertrate9 = COALESCE(convertrate9,1)
            ,quantity = quantity9 * COALESCE(convertrate9,1);
        -- 3. Trả dữ liệu kết quả
        OPEN _ref_1 FOR
        SELECT *
        FROM Tmp_IdList_Ct11;

        RETURN NEXT _ref_1;
    END;
$function$;
BEGIN
    ;

    SELECT *
    FROM dbo.ufn_partsummary_ConvertFrom_DetailSub_DetailPart(p_idlist := '{"Ct10":[{"bizdocid":"A010000599DO","parentrowid":"A010002957DO","rowid_part":"A015007029DO","itemid":2441,"partitemid":2521,"quantity9":2.00000},{"bizdocid":"A010000599DO","parentrowid":"A010002957DO","rowid_part":"A015007027DO","itemid":2441,"partitemid":2481,"quantity9":2.00000}]}'
         ,p_idlist1 := '{"Phys":[{"bizdocid":"A010000599DO","rowid_sourcedoc":"A010002957DO","quantity9":1.00000,"itemserialno":"CN1"},{"bizdocid":"A010000599DO","rowid_sourcedoc":"A010002957DO","quantity9":1.00000,"itemserialno":"CN2"},{"bizdocid":"A010000599DO","rowid_sourcedoc":"A010002957DO","quantity9":1.00000,"itemserialno":"CN3"},{"bizdocid":"A010000599DO","rowid_sourcedoc":"A010002957DO","quantity9":1.00000,"itemserialno":"CN4"}]}'
         ,p_branchcode := 'A01');
    FETCH ALL IN ref1;

    COMMIT;

END;
