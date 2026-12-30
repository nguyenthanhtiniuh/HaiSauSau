/*Cập nhật yêu cầu xuất trả hàng ncc
Lấy dữ liệu từ phiếu nhập kho mua hàng
*/
CREATE OR REPLACE FUNCTION dbo.ufn_stats_trackwarehousereceipts(p_docdate1 date DEFAULT '2021-01-01'::date,p_docdate2 date DEFAULT '2022-12-31'::date
    ,p_doccodelist character varying DEFAULT 'SN'::character varying,p_customerid character varying DEFAULT ''::character varying
    ,p_employeeid character varying DEFAULT ''::character varying,p_deptid character varying DEFAULT ''::character varying
    ,p_itemid character varying DEFAULT ''::character varying,p_warehouseid character varying DEFAULT ''::character varying
    ,p_nuserid integer DEFAULT 0,p_langid integer DEFAULT 0,p_branchcode character varying DEFAULT 'a01'::character varying
    ,p_currencycode0 character varying DEFAULT 'vnd'::character varying)
RETURNS SETOF refcursor
LANGUAGE plpgsql AS $function$
    DECLARE
        _key1 text := '(1 = 1)';
        _ref1 refcursor := 'ref1';
        _ref2 refcursor := 'ref2';
        _doccodelist varchar := '';
        _codetype varchar(24) := '';
        _nametype varchar(256) := '';
        _quantitytype numeric(18,2) := 0;
    BEGIN
        --báo cáo theo dõi phiếu nhập kho
        p_nuserid := dbo.ufn_sys_getvaluefromappname('userid',p_nuserid::varchar);

        IF COALESCE(p_itemid,'') <> '' THEN
            _key1 := dbo.ufn_sys_genkey(p_code => p_itemid,p_colgen => 'itemid',p_colname => 'id',p_tablename => 'b20item',p_andorkey => 'and',p_key => _key1);
        END IF;

        IF COALESCE(p_customerid,'') <> '' THEN
            _key1 := dbo.ufn_sys_genkey(p_code => p_customerid,p_colgen => 'customerid',p_colname => 'id',p_tablename => 'b20customer',p_andorkey => 'and',p_key => _key1);
        END IF;

        IF COALESCE(p_employeeid,'') <> '' THEN
            _key1 := dbo.ufn_sys_genkey(p_code => p_employeeid,p_colgen => 'employeeid',p_colname => 'id',p_tablename => 'b20employee',p_andorkey => 'and',p_key => _key1);
        END IF;
            _doccodelist := REPLACE (p_doccodelist,',',''',''');

        IF _doccodelist <> '' THEN
            _key1 := _key1 || ' and (doccode in (''' || rtrim(_doccodelist) || '''))';
        END IF;
 
        -- 1. tạo bảng tạm phiếu nhập kho (sn)
        DROP TABLE
        IF EXISTS tmp_s_cttmp_sn;
        CREATE TEMP TABLE tmp_s_cttmp_sn ON COMMIT DROP AS
        SELECT id /*--thông tin chi tiết*/
               ,statsdocid
               ,rowid
               ,tb.builtinorder
               ,tb.itemserialno
               ,itemid
               ,_codetype AS itemcode
               ,_nametype AS itemname
               ,itemid AS setitemid
               ,_codetype AS setitemcode
               ,_nametype AS setitemname
               ,tb.locationid
               ,_codetype AS locationcode
               ,_nametype AS locationname
               ,tb.warehouseid
               ,_codetype AS warehousecode
               ,_nametype AS warehousename
               ,unit
               ,quantity9
               ,_quantitytype AS quantity_rr
               ,_quantitytype AS quantity_remain
               ,convertrate9
               ,quantity /*thông tin đầu phiếu*/
               ,doccode
               ,docno
               ,docdate
               ,customerid
               ,_codetype AS customercode
               ,_nametype AS customername
               ,employeeid
               ,_codetype AS employeecode
               ,_nametype AS employeename /*--thông tin lấy từ đơn đặt hàng mua(po)*/
               ,purchaseunitprice
               ,timediscount
               ,invoiceunitprice
               ,originalunitcost
               ,unitcost
               ,originalamount
               ,amount
               ,originalamount9
               ,amount9
               ,taxcode
               ,0::numeric(8,4) AS taxrate
               ,originalamount3
               ,amount3
               ,atchdocdate
               ,atchdocno
               ,atchdocformno
               ,ispromotionitem
               ,receiptdate_eo
               ,discountrate_eo
               ,speakerbomtype
               ,_nametype AS speakerbomtypename
               ,speakerbomcode
               ,bizdocid_po
               ,tb.docno AS docno_po
               ,rowid_po
               ,bizdocid_rc
               ,tb.docno AS docno_rc
               ,bizdocid_do
               ,tb.docno AS docno_do
        FROM dbo.b00cttmp tb
        LIMIT 0;

        ----1.1 lấy dữ liệu phiếu nhập kho (sn)
        CALL dbo.usp_b30statsstockledger_getdata(p_docdate1 := p_docdate1,p_docdate2 := p_docdate2,p_key := _key1,p_cttmp := 'tmp_s_cttmp_sn'
              ,p_branchcode := p_branchcode,p_nuserid := p_nuserid,p_langid := p_langid,p_groupbycols := ''::text,p_notsumcols := ''::text
              ,p_printexec := 1::int2);

        PERFORM dbo.ufn_update_catalog_info('tmp_s_cttmp_sn'::regclass,'[{"source_table":"dbo.vB30StatsDocInventoryPart","target_key":"rowid","source_key":"rowid_part","column_map":{"setitemid":"itemid"}}]'::jsonb
              ,p_printexec := 1::int2);

        ----1.2 cập nhật tên danh mục và giá, thuế, chứng từ lấy từ vb30statsdocinventory
        WITH cte_info AS (SELECT s.statsdocid,s.rowid,s.itemserialno,i.code AS itemcode,i.name AS itemname,c.code AS customercode
             ,c.name AS customername,e.code AS employeecode,e.name AS employeename,v.taxcode,v.taxrate,v.purchaseunitprice
             ,v.timediscount,v.invoiceunitprice,v.originalunitcost,v.unitcost,v.originalamount,v.amount,v.originalamount9
             ,v.amount9,v.originalamount3,v.amount3,v.atchdocdate,v.atchdocno,v.atchdocformno,v.receiptdate_eo,v.discountrate_eo
             ,v.speakerbomtype,v.speakerbomtypename,v.speakerbomcode FROM tmp_s_cttmp_sn s LEFT JOIN dbo.vb30statsdocinventory v ON v.statsdocid = s.statsdocid AND v.rowid = s.rowid LEFT JOIN dbo.b20item i ON i.id = s.itemid LEFT JOIN dbo.b20customer c ON c.id = s.customerid LEFT JOIN dbo.b20employee e ON e.id = s.employeeid)
        UPDATE tmp_s_cttmp_sn t
        SET itemcode = p.itemcode
            ,itemname = p.itemname
            ,customercode = p.customercode
            ,customername = p.customername
            ,employeecode = p.employeecode
            ,employeename = p.employeename
            ,taxcode = p.taxcode
            ,taxrate = p.taxrate
            ,purchaseunitprice = p.purchaseunitprice
            ,timediscount = p.timediscount
            ,invoiceunitprice = p.invoiceunitprice
            ,originalunitcost = p.originalunitcost
            ,unitcost = p.unitcost
            ,originalamount = p.originalamount
            ,amount = p.amount
            ,originalamount9 = p.originalamount9
            ,amount9 = p.amount9
            ,originalamount3 = p.originalamount3
            ,amount3 = p.amount3
            ,atchdocdate = p.atchdocdate
            ,atchdocno = p.atchdocno
            ,atchdocformno = p.atchdocformno
            ,receiptdate_eo = p.receiptdate_eo
            ,discountrate_eo = p.discountrate_eo
            ,speakerbomtype = p.speakerbomtype
            ,speakerbomtypename = p.speakerbomtypename
            ,speakerbomcode = p.speakerbomcode
        FROM cte_info p
        WHERE t.statsdocid = p.statsdocid AND t.rowid = p.rowid AND t.itemserialno = p.itemserialno;

        --2. tạo bảng tạm cấu trúc chi tiết phiếu yêu cầu trả hàng (rr)
        DROP TABLE
        IF EXISTS tmp_b_cttmp_rr;
        CREATE TEMP TABLE tmp_b_cttmp_rr AS
        SELECT tb.statsdocid AS statsdocid_sn
               ,rowid
               ,itemid
               ,itemserialno
               ,quantity9
               ,bizdocid AS bizdocid_do
               ,tb.bizdocid_po
               ,tb.rowid_po
               ,tb.bizdocid
        FROM dbo.b00cttmp tb
        LIMIT 0;

        ----2.1 tạo key lấy dữ liệu chi tiết phiếu yêu cầu trả hàng
        _key1 := ' doccode = ''RR''  and exists (select 1 from tmp_s_cttmp_sn where tmp_s_cttmp_sn.statsdocid = sc.statsdocid_sn )  ';

        ----2.2 lấy dữ liệu chi tiết phiếu yêu cầu trả hàng 
        CALL dbo.usp_b30bizdocdetail_getdata(p_docdate1 := p_docdate1,p_docdate2 := p_docdate2,p_key := _key1,p_cttmp := 'tmp_b_cttmp_rr'
              ,p_nuserid := p_nuserid,p_langid := p_langid,p_branchcode := p_branchcode,p_currencycode0 := p_currencycode0
              ,p_bizdocname := 'vb30bizdocdetail_getdata_haisausau',p_printexec := 0::int2);         

        --3. cập nhật thông tin quantity_rr, quantity_remain
        WITH cte_a AS (SELECT ssn.statsdocid,ssn.rowid,brr.quantity9 AS quantity9_rr,ssn.itemserialno,ssn.itemid
        FROM tmp_s_cttmp_sn ssn LEFT JOIN (SELECT statsdocid_sn
        ,itemid,sum(quantity9) AS quantity9,itemserialno FROM tmp_b_cttmp_rr GROUP BY statsdocid_sn,itemid,itemserialno) brr
         ON  ssn.itemid = brr.itemid AND ssn.itemserialno = brr.itemserialno)
        UPDATE tmp_s_cttmp_sn
        SET quantity_rr = COALESCE(tbla.quantity9_rr,0)
        ,quantity_remain =COALESCE( COALESCE(tmp_s_cttmp_sn.quantity9,0) - COALESCE(tbla.quantity9_rr,0),0)
        FROM cte_a tbla
        WHERE tmp_s_cttmp_sn.itemid = tbla.itemid AND tmp_s_cttmp_sn.itemserialno = tbla.itemserialno;

        ----3.1 dòng nào kế thừa hết thì clear luôn
        DELETE FROM tmp_s_cttmp_sn
        WHERE COALESCE(quantity_remain,0) = 0;

        -- 4. cập nhật thông tin item, customer , employee
        PERFORM dbo.ufn_update_catalog_info('tmp_s_cttmp_sn'::regclass,'[
{"source_table":"dbo.b20item","target_key":"itemid","source_key":"id","column_map":{"itemcode":"code","itemname":"name"}},
{"source_table":"dbo.b20item","target_key":"setitemid","source_key":"id","column_map":{"setitemcode":"code","setitemname":"name"}},
{"source_table":"dbo.b20customer","target_key":"customerid","source_key":"id","column_map":{"customercode":"code","customername":"name"}},
{"source_table":"dbo.b20employee","target_key":"employeeid","source_key":"id","column_map":{"employeecode":"code","employeename":"name"}},
{"source_table":"dbo.b20location","target_key":"locationid","source_key":"id","column_map":{"locationcode":"code","locationname":"name"}},
{"source_table":"dbo.b20warehouse","target_key":"warehouseid","source_key":"id","column_map":{"warehousecode":"code","warehousename":"name"}},
{"source_table":"dbo.B30bizdocpo","target_key":"bizdocid_po","source_key":"bizdocid","column_map":{"docno_po":"docno"}},
{"source_table":"dbo.B30bizdoc","target_key":"bizdocid_rc","source_key":"bizdocid","column_map":{"docno_rc":"docno"}},
{"source_table":"dbo.B30bizdoc","target_key":"bizdocid_do","source_key":"bizdocid","column_map":{"docno_do":"docno"}},
{"source_table":"dbo.b20tax","target_key":"taxcode","source_key":"code","column_map":{"taxrate":"rate"}}]'::jsonb,p_printexec := 0::int2);

        -- 5. trả kết quả
        open _ref1 FOR
        SELECT *
        FROM tmp_s_cttmp_sn
        --WHERE itemserialno ='3012-W-T16-205C'
        ORDER BY itemserialno ASC;

        open _ref2 FOR
        SELECT *
        FROM tmp_b_cttmp_rr
       -- WHERE itemserialno ='3012-W-T16-205C'
        ORDER BY itemserialno ASC;
 

        RETURN next _ref1;
        RETURN next _ref2;
    END;
$function$;

-- SELECT *
-- FROM dbo.ufn_Stats_TrackWarehouseReceipts(p_docdate2 := '2026-12-30',p_customerid := '34641',p_nuserid := '1011',p_branchcode := 'A01');