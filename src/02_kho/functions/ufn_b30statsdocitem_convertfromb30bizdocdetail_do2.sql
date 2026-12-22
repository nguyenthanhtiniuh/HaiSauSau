CREATE OR REPLACE FUNCTION dbo.ufn_b30statsdocitem_convertfromb30bizdocdetail_do2(p_idlist text,p_branchcode character varying DEFAULT 'A01'::character varying)
RETURNS SETOF refcursor
LANGUAGE plpgsql AS $function$
    DECLARE
        _ref1 refcursor := 'ref1';
        _Key1 TEXT := '(1 = 1)';
    BEGIN
        IF dbo.ufn_sys_isjson(p_IdList) = 0 THEN
            RETURN;
        END IF;

        -- Lấy dữ liệu từ JSON tạo bảng Tmp_IdList
        DROP TABLE
        IF EXISTS Tmp_IdList;
        CREATE TEMP TABLE Tmp_IdList AS
        SELECT a.*
        FROM (SELECT * FROM jsonb_each(dbo.ufn_sys_json_lowerkey(p_IdList::jsonb)) LIMIT 1) AS j
             ,LATERAL jsonb_to_recordset(CASE WHEN jsonb_typeof(j.value) = 'array' THEN j.value ELSE NULL END) AS a(Id INT
             ,BizDocId varchar(16),RowId varchar(16),Quantity_Remain numeric(16,5),BuiltinOrder_Detail INT,itemserialno varchar(48));

        -- Khởi tạo bảng tạm chính
        DROP TABLE
        IF EXISTS Tmp_Detail_Result;
        CREATE TEMP TABLE Tmp_Detail_Result ON COMMIT DROP AS
        SELECT CAST(- 1 * v.Id AS INT) AS Id
               ,v.RowId AS RowId_DO
               ,v.ItemId
               ,i.code AS Itemcode
               ,i.Name AS ItemName
               ,i.ItemType

               ,v.ItemId AS partitemid
               ,i.code AS partItemcode
               ,i.Name AS partItemName

               ,0::int2 AS partItemType

               ,v.itemserialno
               ,v.Unit
               ,COALESCE(tm.Quantity_Remain,0) AS Quantity9
               ,v.ConvertRate9
               ,COALESCE(tm.Quantity_Remain,0) * v.ConvertRate9 AS Quantity
               ,0::numeric(18,5) AS DiscountRate_WR
               ,tm.BuiltinOrder_Detail
               ,

        -- Thông tin đầu phiếu
        v.BizDocId AS BizdocId_DO
               ,v.BizDocId
               ,v.DocCode
               ,v.DocNo
               ,v.DocDate
               ,v.CustomerId
               ,c.Name AS CustomerName
               ,v.EmployeeId
               ,e.Name AS EmployeeName
               ,v.Description
               ,

        -- Thông tin PO
        v.PurchaseUnitPrice
               ,v.TimeDiscount
               ,v.InvoiceUnitPrice
               ,v.OriginalUnitCost
               ,v.UnitCost
               ,v.OriginalAmount
               ,v.Amount
               ,v.OriginalAmount9
               ,v.Amount9
               ,v.TaxCode
               ,t.Rate AS TaxRate
               ,v.OriginalAmount3
               ,v.Amount3
               ,v.AtchDocDate
               ,v.AtchDocNo
               ,v.AtchDocFormNo
               ,v.ReceiptDate_EO
               ,v.DiscountRate_EO
               ,v.SpeakerBOMId
               ,v.SpeakerBOMType
               ,v.SpeakerBOMCode
               ,v.BizDocId_PO
               ,v.RowId_PO

        -- Thông tin RC
        ,v.BizDocId_RC
               ,v.VehicleId
               ,v.VehicleCode
        FROM dbo.vB30BizDocDetail_GetData AS v
        LEFT JOIN Tmp_IdList tm ON tm.RowId = v.RowId
        LEFT JOIN dbo.B20Customer c ON c.Id = v.CustomerId
        LEFT JOIN dbo.B20Employee e ON e.Id = v.EmployeeId
        LEFT JOIN dbo.B20Item i ON i.Id = v.ItemId
        LEFT JOIN dbo.B20Tax t ON t.Code = v.TaxCode
        LIMIT 0;

        _Key1 := '   itemserialno IN (SELECT itemserialno FROM Tmp_IdList); ';

        CALL usp_sys_append(p_tablesource := 'vb30bizdocdetailpartsummary_getdata',p_tabledestination := 'Tmp_Detail_Result'
              ,p_where_tablesource := _Key1);

        PERFORM dbo.ufn_update_catalog_info('Tmp_Detail_Result'::REGCLASS,'[
        {"source_table":"dbo.b20item","target_key":"itemid","source_key":"id","column_map":{ "itemtype":"itemtype","itemcode":"code","itemname":"name"}}
        ,{"source_table":"dbo.b20item","target_key":"partitemid","source_key":"id","column_map":{ "partitemtype":"itemtype","partitemcode":"code","partitemname":"name"}}
        
         ] '::JSONB,p_PrintExec := 0::int2);

        UPDATE Tmp_Detail_Result
        SET BizdocId_DO = BizdocId;

        UPDATE Tmp_Detail_Result t
        SET BuiltinOrder_Detail = tm.BuiltinOrder_Detail
        FROM Tmp_IdList tm
        WHERE COALESCE(t.BuiltinOrder_Detail,0) = 0 AND t.itemserialno = tm.itemserialno;

        -- Cập nhật chiết khấu hoàn thành nhập kho
        UPDATE Tmp_Detail_Result
        SET DiscountRate_WR = dbo.ufn_item_getreceiptcompletiondiscount(ItemId,p_BranchCode,DocDate,CustomerId);

        -- Cập nhật thuế
        UPDATE Tmp_Detail_Result
        SET TaxCode = NULL
            ,TaxRate = NULL
        WHERE PurchaseUnitPrice IS NULL;

        -- Phân rã theo Quantity9
        -- DROP TABLE
        -- IF EXISTS Tmp_Detail_Result_Split;
        -- CREATE TEMP TABLE Tmp_Detail_Result_Split ON COMMIT DROP AS
        -- WITH PartSummary AS (SELECT a.BizDocId AS BizDocId_DO,a.RowId AS RowId_DO,vb.PartItemId,vb.ItemSerialNo,s.LocationId
        --      ,ROW_NUMBER() OVER (PARTITION BY a.BizDocId,a.RowId ORDER BY vb.Id) AS RowNo FROM dbo.B30BizDocDetail a INNER JOIN dbo.vb30bizdocdetailpartsummary vb ON vb.BizDocId = a.BizDocId AND vb.BuiltinOrder_Detail = a.BuiltinOrder LEFT JOIN dbo.vb30bizdocdetailsub s ON s.BizDocId = a.BizDocId AND s.ItemSerialNo = vb.ItemSerialNo WHERE a.BizDocId IN (SELECT DISTINCT BizDocId_DO FROM Tmp_Detail_Result))
        --      ,DetailSplit AS (SELECT t.*,- ROW_NUMBER() OVER (ORDER BY t.Id,t.RowId_DO,gs.RowNo)::integer AS NewId,gs.RowNo FROM Tmp_Detail_Result t CROSS JOIN LATERAL generate_series(1
        --      ,GREATEST(CEIL(COALESCE(t.Quantity9,0))::integer,0)) AS gs(RowNo))
        -- SELECT d.*
        --        ,CASE WHEN d.ItemType = 3 THEN
        --     NULL
        -- ELSE
        --     ps.PartItemId
        -- END AS PartItemId
        --        ,CASE WHEN d.ItemType = 3 THEN
        --     NULL
        -- ELSE
        --     ps.ItemSerialNo
        -- END AS ItemSerialNo
        --        ,CASE WHEN d.ItemType = 3 THEN
        --     NULL
        -- ELSE
        --     ps.LocationId
        -- END AS LocationId

        -- FROM DetailSplit d
        -- LEFT JOIN PartSummary ps ON ps.BizDocId_DO = d.BizdocId_DO AND ps.RowId_DO = d.RowId_DO AND ps.RowNo = d.RowNo AND d.ItemType <> 3;

        -- -- Đổi số lượng mỗi dòng thành 1
        -- UPDATE Tmp_Detail_Result_Split
        -- SET Quantity9 = 1
        --     ,Quantity = ConvertRate9;

        -- -- Cập nhật Id mới để mỗi dòng phân rã có Id riêng
        -- UPDATE Tmp_Detail_Result_Split
        -- SET Id = NewId;

        -- -- Bỏ các cột tạm
        -- ALTER TABLE Tmp_Detail_Result_Split DROP COLUMN RowNo
        --     ,DROP COLUMN NewId;

        -- -- Thay bảng kết quả bằng bảng đã phân rã
        -- DROP TABLE Tmp_Detail_Result;

        -- ALTER TABLE Tmp_Detail_Result_Split RENAME TO Tmp_Detail_Result;

        -- Trả kết quả
        OPEN _ref1 FOR
        SELECT *
        FROM Tmp_Detail_Result
        ORDER BY ItemId
                 ,Unit
                 ,ConvertRate9;

        RETURN NEXT _ref1;
    END;
$function$;

SELECT *
FROM dbo.ufn_B30StatsDocItem_ConvertFromB30BizDocDetail_DO2(p_idlist := '{"Table":[{"Id":1426,"BizDocId":"A010000923DO","itemserialno":"TL0100","Quantity_Remain":1.00000,"BuiltinOrder_Detail":1},{"Id":1427,"BizDocId":"A010000923DO","itemserialno":"TL0101","Quantity_Remain":1.00000,"BuiltinOrder_Detail":1},{"Id":1424,"BizDocId":"A010000923DO","itemserialno":"TL0102","Quantity_Remain":1.00000,"BuiltinOrder_Detail":1},{"Id":1428,"BizDocId":"A010000923DO","itemserialno":"TL0103","Quantity_Remain":1.00000,"BuiltinOrder_Detail":1},{"Id":1425,"BizDocId":"A010000923DO","itemserialno":"TL0104","Quantity_Remain":1.00000,"BuiltinOrder_Detail":1}]}'
     ,p_branchcode := 'A01')
