CREATE OR REPLACE FUNCTION dbo.ufn_stats_itemsummary(p_docdate1 date DEFAULT '2018-11-11'::date, p_docdate2 date DEFAULT '2021-11-11'::date, p_warehouseid character varying DEFAULT ''::character varying, p_factoryid character varying DEFAULT ''::character varying, p_warehouseownerid character varying DEFAULT ''::character varying, p_itemid character varying DEFAULT ''::character varying, p_nuserid integer DEFAULT '-1'::integer, p_langid integer DEFAULT 0, p_branchcode character varying DEFAULT 'A01'::character varying, p_currencycode0 character DEFAULT 'VND'::character(3), p_groupbylistfield character varying DEFAULT 'WarehouseId'::character varying, p_reporttype integer DEFAULT 1, pout_layout_xml text DEFAULT NULL::text)
 RETURNS SETOF refcursor
 LANGUAGE plpgsql
AS $function$
    -- ======================================================
    -- Coder: ThanhND
    -- Manager: ThangNH
    -- Description	 : Tổng hợp Nhập - Xuất - Tồn tại xưởng
    -- 3 loại báo cáo theo p_reporttype:
    --   1 (mặc định): tồn theo serial - kho - vị trí;
    --   2: tồn theo kho - vị trí (không serial);
    --   3: tồn theo kho (không serial, không vị trí)
    -- ======================================================
    DECLARE
        _ref_out refcursor := 'ref_out';
        _ref1 refcursor := 'ref1';
        _KeyCd TEXT := '';
        _Key TEXT := '';
        _LedgerGroupCols TEXT := 'ItemId,itemserialno,WarehouseId,DocGroup,FactoryId';
        _LinkCommand TEXT;
        _rec RECORD;
    BEGIN
        -- Tự động lấy thông tin theo AppName khi thực hiện trong chương trình, không theo tham số truyền vào
        p_nUserId := dbo.ufn_sys_getvaluefromappname('UserId', p_nUserId::VARCHAR);

        IF p_WarehouseId <> '' THEN
            _Key := dbo.ufn_sys_GenKey(p_Code => p_WarehouseId, p_ColGen => 'WarehouseId', p_ColName => 'Id',
                p_TableName => 'B20Warehouse', p_AndOrKey => 'AND ', p_Key => _Key);

            _KeyCd := dbo.ufn_sys_GenKey(p_Code => p_WarehouseId, p_ColGen => 'WarehouseId', p_ColName => 'Id',
                p_TableName => 'B20Warehouse', p_AndOrKey => 'AND ', p_Key => _KeyCd);
        ELSE
            _Key := _Key || ' AND WarehouseId IS NOT NULL';
        END IF;

        IF p_WarehouseOwnerId <> '' THEN
            _Key := _Key || ' AND WarehouseId IN (SELECT Id FROM dbo.B20Warehouse WHERE OwnerId IN (' || p_WarehouseOwnerId || '))';
            _KeyCd := _KeyCd || ' AND WarehouseId IN (SELECT Id FROM dbo.B20Warehouse WHERE OwnerId IN (' || p_WarehouseOwnerId || '))';
        END IF;

        IF p_ItemId <> '' THEN
            _Key := dbo.ufn_sys_GenKey(p_Code => p_ItemId, p_ColGen => 'ItemId', p_ColName => 'Id', p_TableName => 'B20Item',
                p_AndOrKey => 'AND ', p_Key => _Key);

            _KeyCd := dbo.ufn_sys_GenKey(p_Code => p_ItemId, p_ColGen => 'ItemId', p_ColName => 'Id', p_TableName => 'B20Item',
                p_AndOrKey => 'AND ', p_Key => _KeyCd);
        END IF;

        IF p_FactoryId <> '' THEN
            _Key := dbo.ufn_sys_GenKey(p_Code => p_FactoryId, p_ColGen => 'FactoryId', p_ColName => 'Id', p_TableName => 'B20Factory',
                p_AndOrKey => 'AND ', p_Key => _Key);

            _KeyCd := dbo.ufn_sys_GenKey(p_Code => p_FactoryId, p_ColGen => 'FactoryId', p_ColName => 'Id', p_TableName => 'B20Factory',
                p_AndOrKey => 'AND ', p_Key => _KeyCd);
        END IF;

        IF
        LEFT (_Key, 5) = ' AND ' THEN
            _Key := SUBSTRING(_Key, 6, LENGTH(RTRIM(_Key)) - 5);
        END IF;

        IF
        LEFT (_KeyCd, 5) = ' AND ' THEN
            _KeyCd := SUBSTRING(_KeyCd, 6, LENGTH(RTRIM(_KeyCd)) - 5);
        END IF;

        -- Lấy giá trị tồn đầu kỳ
        DROP TABLE
        IF EXISTS Tmp_OpenInventory_Data;
        CREATE TEMP TABLE Tmp_OpenInventory_Data AS
        SELECT WarehouseId,
            ItemId,itemserialno,
            FactoryId,
            Quantity AS OpenInventory,
            Amount AS OpenAmount,
            OriginalAmount AS OriginalOpenAmount,
            Quantity AS ReceiptQuantity,
            Quantity AS DeliveryQuantity,
            Amount AS ReceiptAmount,
            Amount AS DeliveryAmount,
            Amount AS OriginalReceiptAmount,
            Amount AS OriginalDeliveryAmount,
            Quantity AS CloseInventory,
            Amount AS CloseAmount,
            OriginalAmount AS OriginalCloseAmount,
            WarehouseCode,
            WarehouseName,
            ItemCode,
            ItemName,
            Unit,
            Code AS FactoryCode,
            Name AS FactoryName,
            locationid
        FROM B00CtTmp
        LIMIT 0;

        CALL dbo.usp_B30StatsOpenInventory_GetData(p_DocDate0 => p_DocDate1, p_Key => _KeyCd, p_CtTmp => 'Tmp_OpenInventory_Data',
            p_nUserId => p_nUserId, p_LangId => p_LangId, p_BranchCode => p_BranchCode, p_CurrencyCode0 => p_CurrencyCode0);

        -- Lấy giá trị phát sinh trong kỳ
        DROP TABLE        IF EXISTS Tmp_V_CtTmp0;
        CREATE TEMP TABLE Tmp_V_CtTmp0 AS
        SELECT StatsDocId,
            RowId,
            ItemId,itemserialno,
            DocGroup,
            DocDate,
            DocCode,
            DocNo,
            WarehouseId,
            Quantity,
            Unit,
            FactoryId,
            
            locationid
        FROM dbo.B00CtTmp
        LIMIT 0;

        CALL dbo.usp_sys_DefaultTable(p_Table := 'Tmp_V_CtTmp0');

        CALL dbo.usp_B30StatsStockLedger_GetData(p_DocDate1 => p_docdate1, 
        p_docdate2 => p_docdate2, p_CtTmp => 'Tmp_V_CtTmp0'::TEXT,
            p_Key => _Key,
             p_nUserId => p_nUserId, 
            p_LangId => p_LangId, 
            p_BranchCode => p_BranchCode, p_GroupByCols => _LedgerGroupCols::TEXT,
            p_printexec := 1::SMALLINT);
 
        INSERT INTO Tmp_OpenInventory_Data(WarehouseId,locationid,itemserialno, ItemId, FactoryId, ReceiptQuantity, DeliveryQuantity)
        SELECT WarehouseId,locationid,itemserialno,
            ItemId,
            FactoryId,
            CASE WHEN DocGroup = '1' THEN
            Quantity
        ELSE
            0
        END AS ReceiptQuantity,
            CASE WHEN DocGroup = '2' THEN
            Quantity
        ELSE
            0
        END AS DeliveryQuantity
        FROM Tmp_V_CtTmp0;

        IF COALESCE(p_groupbylistfield, '') = 'WarehouseId' THEN
            UPDATE Tmp_OpenInventory_Data
            SET locationid = NULL;
        END IF;

        IF COALESCE(p_reporttype, 1) = 2 THEN
            UPDATE Tmp_OpenInventory_Data
            SET itemserialno = NULL;
        ELSIF COALESCE(p_reporttype, 1) = 3 THEN
            UPDATE Tmp_OpenInventory_Data
            SET locationid = NULL,
                itemserialno = NULL;
        END IF;

        -- Tạo bảng tổng hợp
        DROP TABLE   IF EXISTS Tmp_V_SoTmp;
        CREATE TEMP TABLE Tmp_V_SoTmp(Id SERIAL, WarehouseId INT, ItemId INT, itemserialno varchar(24), locationid int,
            FactoryId INT, OpenInventory NUMERIC(16, 5), ReceiptQuantity NUMERIC(16, 5), DeliveryQuantity NUMERIC(16, 5),
            CloseInventory NUMERIC(16, 5), _FormatStyleKey VARCHAR(48), ItemCode VARCHAR(24), ItemName VARCHAR(256),
            locationCode VARCHAR(24), locationName VARCHAR(256), Unit VARCHAR(8), WarehouseCode VARCHAR(24),
            WarehouseName VARCHAR(256), FactoryCode VARCHAR(24), FactoryName VARCHAR(256), deliverydate DATE, inventoryage NUMERIC(16, 5));

        INSERT INTO Tmp_V_SoTmp(WarehouseId,locationid, ItemId,itemserialno,  OpenInventory, ReceiptQuantity, DeliveryQuantity,
            CloseInventory, ItemCode, ItemName, Unit, WarehouseCode, WarehouseName)
        SELECT WarehouseId,locationid,
               ItemId,itemserialno,
            
            SUM(OpenInventory) AS OpenInventory,
            SUM(ReceiptQuantity) AS ReceiptQuantity,
            SUM(DeliveryQuantity) AS DeliveryQuantity,
            SUM(OpenInventory + ReceiptQuantity - DeliveryQuantity) AS CloseInventory,
            MAX(ItemCode) AS ItemCode,
            MAX(ItemName) AS ItemName,
            MAX(Unit) AS Unit,
            MAX(WarehouseCode) AS WarehouseCode,
            MAX(WarehouseName) AS WarehouseName
            
        FROM Tmp_OpenInventory_Data
        WHERE (ABS(OpenInventory) + ABS(ReceiptQuantity) + ABS(DeliveryQuantity) <> 0)
        GROUP BY ItemId,WarehouseId,locationid,itemserialno;

        WITH updates AS (SELECT tb.Id, COALESCE(item.Code, '') AS NewItemCode, COALESCE(item.Name, '') AS NewItemName,
                                COALESCE(item.Unit, '') AS NewUnit, COALESCE(wh.Code, '<<No Code>>') AS NewWarehouseCode, wh.Code || ' - ' || wh.Name AS NewWarehouseName,
                                COALESCE(loca.Code, '') AS NewLocationCode, COALESCE(loca.Name, '') AS NewLocationName, 
                                CASE WHEN tb.CloseInventory < 0 THEN 'RedColor' ELSE NULL END AS NewFormatStyleKey 
                        FROM Tmp_V_SoTmp AS tb LEFT JOIN dbo.B20Item AS item ON tb.ItemId = item.Id 
                                               LEFT JOIN dbo.B20Warehouse AS wh ON tb.WarehouseId = wh.Id 
                                               LEFT JOIN dbo.b20location AS loca ON tb.locationid = loca.Id)
        UPDATE Tmp_V_SoTmp
        SET ItemCode = u.NewItemCode,
            ItemName = u.NewItemName,
            Unit = u.NewUnit,
            WarehouseCode = u.NewWarehouseCode,
            WarehouseName = u.NewWarehouseName,
            LocationCode = u.NewLocationCode,
            LocationName = u.NewLocationName,
            _FormatStyleKey = u.NewFormatStyleKey
        FROM updates u
        WHERE Tmp_V_SoTmp.Id = u.Id;

        -- Ngày nhập kho
        WITH Cte AS 
        (   SELECT a.id, b.docdate
            FROM Tmp_V_SoTmp AS a
                            LEFT JOIN LATERAL (
                                                SELECT sl.docdate
                                                FROM dbo.b30statsstockledger AS sl
                                                WHERE sl.itemid = a.itemid
                                                AND sl.itemserialno = a.itemserialno   -- bảng 266 không có cột itemnoserial
                                                AND sl.doccode = 'SN' AND sl.branchcode= p_branchcode AND sl.isactive = TRUE 
                                                AND sl.docdate <= p_docdate2 
                                                ORDER BY sl.docdate, sl.id
                                             LIMIT 1
                                             ) AS b ON TRUE
        )
        UPDATE Tmp_V_SoTmp AS a
        SET deliverydate = b.docdate
        FROM Cte AS b
        WHERE a.id = b.id;

        -- Tuổi kho theo tháng = số tháng trọn vẹn từ ngày nhập kho (deliverydate) đến ngày chứng từ hàng về (p_docdate2)
        UPDATE Tmp_V_SoTmp
        SET inventoryage = (EXTRACT(YEAR FROM age(p_docdate2, deliverydate)) * 12
                          + EXTRACT(MONTH FROM age(p_docdate2, deliverydate)))::NUMERIC(16, 5)
        WHERE deliverydate IS NOT NULL;

        -- Layout động: khai báo đủ 14 cột của layout báo cáo với Width theo layout báo cáo;
        -- bật/tắt Visible theo p_reporttype và p_groupbylistfield:
        --   p_reporttype = 1: tồn theo serial - kho - vị trí (đầy đủ cột);
        --   p_reporttype = 2: tồn theo kho - vị trí (ẩn cột serial: ItemSerialNo, DeliveryDate, InventoryAge);
        --   p_reporttype = 3: tồn theo kho (ẩn thêm LocationCode và nhóm LocationName);
        --   p_groupbylistfield = 'WarehouseId': nhóm theo kho (ẩn LocationCode).
        -- WarehouseName, LocationName luôn ẩn dạng cột vì được hiển thị qua thẻ <Groups>.
        SELECT '<DefaultReport><Content>' || CHR(13)
            || ' <Cols>' || CHR(13)
            || '		<ItemCode><Width>100</Width></ItemCode>' || CHR(13)
            || '		<ItemName><Width>250</Width></ItemName>' || CHR(13)
            || '		<Unit><Width>50</Width></Unit>' || CHR(13)
            || '		<WarehouseCode><Width>90</Width></WarehouseCode>' || CHR(13)
            || '		<WarehouseName><Visible>False</Visible><Width>250</Width></WarehouseName>' || CHR(13)
            || '		<ItemSerialNo>' || (CASE WHEN COALESCE(p_reporttype, 1) <> 1 THEN '<Visible>False</Visible>' ELSE '' END) || '<Width>120</Width></ItemSerialNo>' || CHR(13)
            || '		<LocationCode>' || (CASE WHEN COALESCE(p_groupbylistfield, '') = 'WarehouseId' OR COALESCE(p_reporttype, 1) = 3 THEN '<Visible>False</Visible>' ELSE '' END) || '<Width>90</Width></LocationCode>' || CHR(13)
            || '		<LocationName><Visible>False</Visible><Width>250</Width></LocationName>' || CHR(13)
            || '		<OpenInventory><Width>70</Width></OpenInventory>' || CHR(13)
            || '		<ReceiptQuantity><Width>70</Width></ReceiptQuantity>' || CHR(13)
            || '		<DeliveryQuantity><Width>70</Width></DeliveryQuantity>' || CHR(13)
            || '		<CloseInventory><Width>70</Width></CloseInventory>' || CHR(13)
            || '		<DeliveryDate>' || (CASE WHEN COALESCE(p_reporttype, 1) <> 1 THEN '<Visible>False</Visible>' ELSE '' END) || '<Width>100</Width></DeliveryDate>' || CHR(13)
            || '		<InventoryAge>' || (CASE WHEN COALESCE(p_reporttype, 1) <> 1 THEN '<Visible>False</Visible>' ELSE '' END) || '<Width>80</Width></InventoryAge>' || CHR(13)
            || '	</Cols>' || CHR(13)
            || '<Groups>' || CHR(13)
            || '	<WarehouseName>' || CHR(13)
            || '		<Text>' || CHR(13)
            || '			<Vietnamese>Kho hàng: {=WarehouseName}</Vietnamese>' || CHR(13)
            || '			<English>Warehouse: {=WarehouseName}</English>' || CHR(13)
            || '			<Japanese>倉庫: {=WarehouseName}</Japanese>' || CHR(13)
            || '			<Chinese>仓库: {=WarehouseName}</Chinese>' || CHR(13)
            || '			<Korean>창고: {=WarehouseName}</Korean>' || CHR(13)
            || '		</Text>' || CHR(13)
            || '	</WarehouseName>'
            || (CASE WHEN COALESCE(p_groupbylistfield, '') <> 'WarehouseId' AND COALESCE(p_reporttype, 1) <> 3
                     THEN CHR(13) || '	<LocationName>'
                          || CHR(13) || '		<Text>'
                          || CHR(13) || '			<Vietnamese>Vị trí: {=LocationName}</Vietnamese>'
                          || CHR(13) || '			<English>Location: {=LocationName}</English>'
                          || CHR(13) || '			<Japanese>倉庫: {=LocationName}</Japanese>'
                          || CHR(13) || '			<Chinese>仓库: {=LocationName}</Chinese>'
                          || CHR(13) || '			<Korean>창고: {=LocationName}</Korean>'
                          || CHR(13) || '		</Text>'
                          || CHR(13) || '	</LocationName>'
                     ELSE '' END)
            || CHR(13) || '</Groups>' || CHR(13)
            || '</Content></DefaultReport>' INTO pout_LAYOUT_XML;

        OPEN _ref_out FOR
        SELECT pout_LAYOUT_XML AS pout_LAYOUT_XML;
        RETURN NEXT _ref_out;

        _LinkCommand := 'REP_Stats_InventoryList DocDate1=''{=@_DocDate1}'';DocDate2=''{=@_DocDate2}'';'|| 'WarehouseId=''{=WarehouseId}'';ItemId=''{=ItemId}'';';
        IF COALESCE(p_groupbylistfield, '') = '' THEN
            OPEN _ref1 FOR
            SELECT s.*
            --, _LinkCommand AS _LinkCommand
            FROM Tmp_V_SoTmp AS s;
        ELSE
            open _ref1 FOR
            SELECT s.*
            --, _LinkCommand AS _LinkCommand
            FROM Tmp_V_SoTmp AS s;
        END IF;

        RETURN NEXT _ref1;
    END;
$function$;

SELECT * FROM dbo.ufn_Stats_ItemSummary(p_docdate1:='2026-12-01',p_docdate2:='2026-12-29',p_nuserid:='1011',p_langid:='0',p_branchcode:='A01',p_currencycode0:='VND',p_groupbylistfield:='WarehouseId',p_reporttype:='1')
