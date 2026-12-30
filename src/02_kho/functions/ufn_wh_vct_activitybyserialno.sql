CREATE OR REPLACE FUNCTION dbo.ufn_wh_vct_activitybyserialno(p_docdate1 date DEFAULT '2021-01-01'::date, p_docdate2 date DEFAULT '2022-12-31'::date, p_itemid character varying DEFAULT ''::character varying, p_itemserialno character varying DEFAULT ''::character varying, p_warehouseid character varying DEFAULT ''::character varying, p_docgroup smallint DEFAULT (0)::smallint, p_doclist character varying DEFAULT ''::character varying, p_groupbylistfield character varying DEFAULT ''::character varying, p_branchcode character varying DEFAULT 'A00'::character varying, p_nuserid integer DEFAULT 0, p_langid smallint DEFAULT (0)::smallint, pout_layout_xml text DEFAULT ''::text)
 RETURNS SETOF refcursor
 LANGUAGE plpgsql
AS $function$
    /*
-- Coder: HuyTQ
-- Manager: ChamVT
-- Bảng kê nhập xuất theo Serial
*/
    DECLARE
        _ref1 refcursor := 'ref1';
        _ref_out refcursor := 'ref_out';
        _Key TEXT := '';
        _DocList VARCHAR(128) := '';
        _codetype varchar(24) := '';
        _nametype text := '';
    BEGIN
        -- Tự động lấy thông tin theo AppName khi thực hiện trong chương trình, không theo tham số truyền vào
        p_nUserId := dbo.ufn_sys_getvaluefromappname('UserId',p_nUserId::VARCHAR);

        IF p_WarehouseId <> '' THEN
            _Key := dbo.ufn_sys_GenKey(p_Code := p_WarehouseId,p_ColGen := 'WarehouseId',p_ColName := 'Id',p_TableName := 'B20Warehouse'
                ,p_AndOrKey := 'AND',p_Key := _Key);
        ELSE
            _Key := ' AND WarehouseId IS NOT NULL';
        END IF;

        IF p_ItemId <> '' THEN
            _Key := dbo.ufn_sys_GenKey(p_Code := p_ItemId,p_ColGen := 'ItemId',p_ColName := 'Id',p_TableName := 'B20Item'
                ,p_AndOrKey := 'AND',p_Key := _Key);
        ELSE
            _Key := _Key || ' AND ItemId IS NOT NULL';
        END IF;

        IF p_itemserialno <> '' THEN
            _Key := _Key || ' AND (itemserialno LIKE ''' || REPLACE (p_itemserialno,',','%'' OR itemserialno LIKE ''') || '%'')';
        ELSE
            _Key := _Key || ' AND (itemserialno <> '''')';
        END IF;

        _DocList := REPLACE (p_DocList,',',''',''');

        IF _DocList <> '' THEN
            _Key := _Key || ' AND (DocCode IN (''' || RTRIM(_DocList) || '''))';
        END IF;

        IF p_DocGroup IN (1,2) THEN
            _Key := _Key || ' AND (DocGroup = ''' || RTRIM(p_DocGroup::TEXT) || ''')';
        END IF;

        IF _Key <> '' THEN
            _Key := SUBSTRING(_Key,6,LENGTH(_Key) - 5);
        END IF;

        -- Bảng lấy dữ liệu
        DROP TABLE
        IF EXISTS Tmp_V_CtTmp0;

        CREATE TEMP TABLE Tmp_V_CtTmp0 AS
        SELECT Id /*Thông tin đầu phiếu*/
               ,t.DocCode
               ,t.DocGroup
               ,t.DocNo
               ,t.statsdocid /*Thông tin chi tiết*/
               ,t.rowid
               ,t.WarehouseId
               ,t.WarehouseCode
               ,COALESCE(_nametype,'') AS WarehouseName
               ,t.ItemId
               ,t.ItemCode
               ,COALESCE(_nametype,'') AS ItemName
               ,t.Unit
               ,t.locationid
               ,t.locationcode
               ,COALESCE(_nametype,'') AS locationname
               ,t.itemserialno
               ,t.Quantity
               ,t.OriginalUnitCost
               ,t.OriginalAmount9
               ,t.OriginalAmount3
               ,t.DocDate
               ,t.Description /*Thông tin liên kết chi tiết tới phân hệ mua hàng*/
        --    ,t.AtchDocDate
        --    ,t.AtchDocNo
        --    ,t.AtchDocFormNo
        ,t.bizdocid_po
               ,t.docno AS docno_po

               ,t.bizdocid_do
               ,t.docno AS docno_do

               ,t.VehicleCode
               ,t.bizdocid_rc
               ,t.docno AS docno_rc

               ,t.bizdocid_so
               ,t.docno AS docno_so

               ,t.bizdocid_bh
               ,t.docno AS docno_bh /*Thông tin liên kết chi tiết tới phân hệ bán hàng hàng*/
               ,_nametype AS NewFormatStyleKey /*Thông tin dmct*/
               ,_nametype AS ten_ct
               ,_codetype AS editorcommandkey
        FROM dbo.B00CtTmp t
        LIMIT 0;

        CALL dbo.usp_sys_DefaultTable(p_table := 'Tmp_V_CtTmp0');
        CALL dbo.usp_B30StatsStockLedger_GetData(p_DocDate1 := p_DocDate1,p_DocDate2 := p_DocDate2,p_key := _Key,p_cttmp := 'Tmp_V_CtTmp0'
              ,p_BranchCode := p_BranchCode,p_nUserId := p_nUserId,p_LangId := p_LangId,p_groupbycols := ''::text,p_notsumcols := ''::text
              ,p_PrintExec := 1::int2);

        -- 4.Cập nhật thông tin Item, Customer , Employee
        PERFORM dbo.ufn_update_catalog_info('Tmp_V_CtTmp0'::REGCLASS,'
        [{"source_table":"dbo.b20item","target_key":"itemid","source_key":"id","column_map":{"itemcode":"code","itemname":"name","unit":"unit"}},
        {"source_table":"dbo.B20Warehouse","target_key":"warehouseid","source_key":"id","column_map":{"warehousecode":"code","warehousename":"name"}},
        {"source_table":"dbo.B30bizdocpo","target_key":"bizdocid_po","source_key":"bizdocid","column_map":{"docno_po":"docno"}},
        {"source_table":"dbo.B30bizdoc","target_key":"bizdocid_rc","source_key":"bizdocid","column_map":{"docno_rc":"docno"}},
        {"source_table":"dbo.B30bizdocso","target_key":"bizdocid_so","source_key":"bizdocid","column_map":{"docno_so":"docno"}},
        {"source_table":"dbo.B30bizdoc","target_key":"bizdocid_bh","source_key":"bizdocid","column_map":{"docno_bh":"docno"}},
        {"source_table":"dbo.b00dmct","target_key":"doccode","source_key":"ma_ct","column_map":{"ten_ct":"ten_ct","editorcommandkey":"editorcommandkey"}},        
        {"source_table":"dbo.B20location","target_key":"locationid","source_key":"id","column_map":{"locationcode":"code","locationname":"name"}}]'::JSONB
              ,p_PrintExec := 1::int2);



        OPEN _ref1 FOR
        SELECT *
        FROM Tmp_V_CtTmp0;

        RETURN NEXT _ref1;

        IF COALESCE(p_GroupByListField,'') <> '' THEN

            p_GroupByListField := REPLACE (p_GroupByListField,'ItemId','ItemId1');

            p_GroupByListField := REPLACE (p_GroupByListField,'WarehouseId','WarehouseId1');

            pout_LAYOUT_XML := ('
			<DefaultReport>
			<Content>
				<Groups>
					<' || REPLACE (p_GroupByListField,',',' /> <') || ' />
				</Groups>
			</Content>
			</DefaultReport>');
        END IF;

        OPEN _ref_out FOR
        SELECT pout_LAYOUT_XML;

        RETURN NEXT _ref_out;
    END;
$function$;

SELECT * FROM dbo.ufn_WH_vct_activitybyserialno(p_docdate1:='2026-12-01',p_docdate2:='2026-12-30',p_docgroup:='1',p_branchcode:='A01',p_nuserid:='1011',p_langid:='0')
