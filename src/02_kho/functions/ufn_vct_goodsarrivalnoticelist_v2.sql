CREATE OR REPLACE FUNCTION dbo.ufn_vct_goodsarrivalnoticelist_v2(p_docdate1 date DEFAULT '2021-01-01'::date,p_docdate2 date DEFAULT '2022-12-31'::date
,p_customerid character varying DEFAULT ''::character varying,p_employeeid character varying DEFAULT ''::character varying
,p_itemid character varying DEFAULT ''::character varying,p_currencycode character varying DEFAULT NULL::character varying
,p_nuserid integer DEFAULT 0,p_branchcode character varying DEFAULT 'A01'::character varying,p_reporttype integer DEFAULT 1)
RETURNS SETOF refcursor
LANGUAGE plpgsql AS $function$
    DECLARE
        _Key1 TEXT := '(1 = 1)';
        _ref1 refcursor := 'ref1';
        _codetype VARCHAR(24) := '';
        _nametype VARCHAR(256) := '';
        _quantitytype NUMERIC(16,5) := 0;
    BEGIN
        p_nuserid := dbo.ufn_sys_getvaluefromappname('UserId',p_nuserid::VARCHAR);

        IF COALESCE(p_itemid,'') <> '' THEN
            _Key1 := dbo.ufn_sys_GenKey(p_Code => p_itemid,p_ColGen => 'ItemId',p_ColName => 'Id',p_TableName => 'B20Item'
    ,p_AndOrKey => 'AND',p_Key => _Key1);
        END IF;

        IF COALESCE(p_customerid,'') <> '' THEN
            _Key1 := dbo.ufn_sys_GenKey(p_Code => p_customerid,p_ColGen => 'CustomerId',p_ColName => 'Id',p_TableName => 'B20Customer'
    ,p_AndOrKey => 'AND',p_Key => _Key1);
        END IF;

        IF COALESCE(p_employeeid,'') <> '' THEN
            _Key1 := dbo.ufn_sys_GenKey(p_Code => p_employeeid,p_ColGen => 'EmployeeId',p_ColName => 'Id',p_TableName => 'B20Employee'
    ,p_AndOrKey => 'AND',p_Key => _Key1);
        END IF;

        IF COALESCE(p_currencycode,'') <> '' THEN
            _Key1 := dbo.ufn_sys_GenKey(p_Code => p_currencycode,p_ColGen => 'CurrencyCode',p_ColName => 'Code',p_TableName => 'B20Currency'
    ,p_AndOrKey => 'AND',p_Key => _Key1);
        END IF;

        --1.Lấy dữ liệu DO
        DROP TABLE
        IF EXISTS Tmp_V_CtTmp_DO;
        CREATE TEMP TABLE Tmp_V_CtTmp_DO AS
        SELECT /*Thông tin chi tiết Thông báo hàng về-DO*/ id
               ,bizdocid
               ,rowid AS rowid_part
               ,rowid AS rowid
               ,parentrowid
               ,builtinorder
               ,builtinorder_detail
               ,description
               ,itemid
               ,_codetype AS itemcode
               ,_nametype AS itemname


               ,itemid AS partitemid
               ,_codetype AS partitemcode
               ,_nametype AS partitemname
               ,itemserialno
               ,unit
               ,quantity9
               ,convertrate9
               ,quantity
               ,_quantitytype AS TotalQuantityRC
               ,_quantitytype AS QuantityRCDifference
               ,_quantitytype AS TotalQuantityDO
               ,_quantitytype AS QuantityDODifference
               /*Số lượng Phiếu nhập kho*/
               ,_quantitytype AS Quantity_SN
               ,_quantitytype AS Quantity_Remain /*Thông tin Giá lấy Chi tiết đơn đặt hàng mua*/
               ,purchaseunitprice
               ,timediscount
               ,invoiceunitprice
               ,amount9
               ,taxcode
               ,0::numeric(8,4) AS TaxRate
               ,amount3
               ,amount
               ,receiptdate_eo
               ,discountrate_eo
               ,closeddate
               ,ispromotionitem
               ,speakerbomtype
               ,speakerbomid
               ,speakerbomcode
               ,remark
               ,bizdocid_rc
               ,/*Thông tin đầu phiếu DO*/ branchcode
               ,doccode
               ,docstatus
               ,docno
               ,docdate
               ,currencycode
               ,customerid
               ,_codetype AS customercode
               ,_nametype AS customername
               ,employeeid
               ,_codetype AS employeecode
               ,_nametype AS employeename
               ,deptid
               ,_codetype AS deptcode
               ,_nametype AS deptname
               ,transtype
               ,isactive
        FROM dbo.vb30bizdocdetail_getdatado
        LIMIT 0;

        CALL usp_sys_append(p_tablesource := 'vb30bizdocdetailpartsummary_getdata',p_tabledestination := 'Tmp_V_CtTmp_DO'
              ,p_where_tablesource := _Key1);

        -- 2. Lấy dữ liệu thẻ kho nhập hàng SN
        DROP TABLE
        IF EXISTS Tmp_StockLedger;
        CREATE TEMP TABLE Tmp_StockLedger(branchcode bpchar(3),doccode varchar(4),docgroup bpchar(1),docdate date,rowid varchar(16)
              ,itemid integer
              ,quantity9 numeric(16,5)
              ,quantity numeric(16,5)
              ,isactive boolean,bizdocid_do varchar(16),ispromotionitem int2,purchaseunitprice numeric(18
              ,5),timediscount numeric(18,5),invoiceunitprice numeric(18,5),speakerbomtype varchar(24),speakerbomid int4
              ,itemserialno varchar(48));

        CALL dbo.usp_b30statsstockledger_getdata(p_docdate1 := p_docdate1,p_docdate2 := p_docdate2,p_key := '
                sc.DocCode = ''SN''
                AND sc.DocGroup = ''1''
                AND sc.IsActive = TRUE
                AND COALESCE(sc.BizDocId_DO, '''') <> ''''
                AND EXISTS (
                    SELECT 1
                    FROM Tmp_V_CtTmp_DO po
                    WHERE po.BizDocId = sc.BizDocId_DO
                    AND po.ItemId = sc.ItemId
                    AND po.itemserialno = sc.itemserialno
                    AND po.BranchCode = sc.BranchCode
                    AND po.IsActive = TRUE
                )
            ',p_cttmp := 'Tmp_StockLedger',p_branchcode := p_branchcode,p_nuserid := p_nuserid);

        PERFORM dbo.ufn_update_catalog_info('Tmp_StockLedger'::REGCLASS,'[
                {
                    "source_table": "dbo.b30statsdocinventory",
                    "target_key": "rowid",
                    "source_key": "rowid",
                    "column_map": {
                        "ispromotionitem": "ispromotionitem",
                        "purchaseunitprice": "purchaseunitprice",
                        "timediscount": "timediscount",
                        "invoiceunitprice": "invoiceunitprice",
                        "speakerbomtype": "speakerbomtype",
                        "speakerbomid": "speakerbomid"
                    }
                }
            ]'::JSONB,p_PrintExec := 0::int2);

        -- 3. Tổng hợp và cập nhật số lượng nhập kho
        WITH StockSummary AS (SELECT sc.BizDocId_DO,sc.ItemId,SUM(sc.Quantity9) AS Quantity9
        ,sc.itemserialno FROM Tmp_StockLedger sc 
        INNER JOIN Tmp_V_CtTmp_DO do1 
        ON do1.BizDocId = sc.BizDocId_DO 
            AND do1.ItemId = sc.ItemId 
            AND do1.itemserialno = sc.itemserialno 
            AND do1.BranchCode = sc.BranchCode 
            AND do1.IsActive = TRUE 
                AND do1.IsPromotionItem IS NOT DISTINCT FROM sc.IsPromotionItem 
                AND do1.PurchaseUnitPrice IS NOT DISTINCT FROM sc.PurchaseUnitPrice 
                AND do1.TimeDiscount IS NOT DISTINCT FROM sc.TimeDiscount 
                AND do1.InvoiceUnitPrice IS NOT DISTINCT FROM sc.InvoiceUnitPrice 
                AND do1.SpeakerBomType IS NOT DISTINCT FROM sc.SpeakerBomType 
                AND do1.SpeakerBomId IS NOT DISTINCT FROM sc.SpeakerBomId 
                    GROUP BY sc.BizDocId_DO,sc.ItemId,sc.itemserialno)

             ,StockData AS (SELECT do1.BizDocId,do1.RowId,do1.ItemId,do1.itemserialno,
             COALESCE(st.Quantity9,0) AS Quantity9
              FROM Tmp_V_CtTmp_DO do1 
              LEFT JOIN StockSummary st ON st.BizDocId_DO = do1.BizDocId AND st.ItemId = do1.ItemId AND st.itemserialno = do1.itemserialno)

        UPDATE Tmp_V_CtTmp_DO do1
        SET Quantity_SN = COALESCE(st.Quantity9,0)
            ,Quantity_Remain = COALESCE(do1.Quantity9,0) - COALESCE(st.Quantity9,0)
        FROM StockData st
        WHERE do1.BizDocId = st.BizDocId AND do1.RowId = st.RowId AND do1.itemserialno = st.itemserialno AND do1.ItemId = st.ItemId;

        -- 8.Cập nhật thông tin Item, Customer , Employee
        PERFORM dbo.ufn_update_catalog_info('Tmp_V_CtTmp_DO'::REGCLASS,'[{"source_table":"dbo.b20item","target_key":"itemid","source_key":"id","column_map":{"itemcode":"code","itemname":"name"}},{"source_table":"dbo.b20customer","target_key":"customerid","source_key":"id","column_map":{"customercode":"code","customername":"name"}},{"source_table":"dbo.b20employee","target_key":"employeeid","source_key":"id","column_map":{"employeecode":"code","employeename":"name"}},{"source_table":"dbo.b20dept","target_key":"deptid","source_key":"id","column_map":{"deptcode":"code","deptname":"name"}},{"source_table":"dbo.b20tax","target_key":"taxcode","source_key":"code","column_map":{"taxrate":"rate"}}] '::JSONB,p_PrintExec := 0::int2);

        -- 9.Trả kết quả
        OPEN _ref1 FOR
        SELECT *
        FROM Tmp_V_CtTmp_DO ORDER BY builtinorder_detail,itemcode,itemserialno ASC;

        RETURN NEXT _ref1;
    END;
$function$;

SELECT *
FROM dbo.ufn_Vct_GoodsArrivalNoticeList_V2(p_docdate2 := '2026-12-21',p_customerid := '34641',p_nuserid := '1011',p_branchcode := 'A01'
     ,p_reporttype := '2')
