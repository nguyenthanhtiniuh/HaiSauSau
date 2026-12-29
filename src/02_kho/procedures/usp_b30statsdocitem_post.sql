DROP PROCEDURE IF EXISTS dbo.usp_b30statsdocitem_post(character varying, character varying, date, character varying, smallint, smallint, text, integer, integer, character varying);

CREATE OR REPLACE PROCEDURE dbo.usp_b30statsdocitem_post(IN p_statsdocid character varying DEFAULT NULL::character varying,
IN p_branchcode character varying DEFAULT NULL::character varying,
IN p_docdate date DEFAULT NULL::date,
IN p_doccode character varying DEFAULT NULL::character varying,
IN p_docstatus smallint DEFAULT NULL::smallint, 
IN p_ispostwhensavenewdoc smallint DEFAULT 1, IN p_statsdocidlistxml text DEFAULT NULL::text, IN p_nuserid integer DEFAULT 0, IN p_langid integer DEFAULT 0, IN p_fiscalyear character varying DEFAULT ''::character varying,
IN p_sendnotify smallint DEFAULT 1)
 LANGUAGE plpgsql
AS $procedure$
    -- ==============================================
    -- Coder: VũLA
    -- Created date: 03/07/2024
    -- Description: Thủ tục post thẻ kho tại kho
    -- ==============================================
    DECLARE
        _ErrMsg TEXT;
        _FromValidDate DATE;
        _ToValidDate DATE;
        _Value TEXT;
        _CommandKeyRefresh VARCHAR(512);
    BEGIN
        p_nUserId := dbo.ufn_sys_getvaluefromappname('UserId',p_nUserId::VARCHAR);

        -- Không thỏa mãn không chạy post
        IF COALESCE(p_StatsDocId,'') = '' AND p_StatsDocIdListXML IS NULL THEN
            RAISE NOTICE 'Không có điều kiện để post dữ liệu';
            RETURN;
        END IF;

        IF COALESCE(p_StatsDocId,'') <> '' AND p_DocDate IS NOT NULL THEN
            IF COALESCE(p_FiscalYear,'') = '' THEN
                p_FiscalYear := EXTRACT(YEAR FROM p_DocDate)::TEXT;
            END IF;

            SELECT FirstDayOfYear
                   ,LastDayOfYear INTO _FromValidDate
                   ,_ToValidDate
            FROM dbo.vB00FiscalYear
            WHERE BranchCode = p_BranchCode AND Name = p_FiscalYear;

            IF p_DocDate NOT BETWEEN _FromValidDate AND _ToValidDate THEN
                _ErrMsg := dbo.ufn_sys_MessageText('DATEERROR',p_LangId);
                RAISE EXCEPTION
                '%'
                  ,_ErrMsg;
                RETURN;
            END IF;
        END IF;

        DROP TABLE
        IF EXISTS Tmp_Inserted;
        CREATE TEMP TABLE Tmp_Inserted(StatsDocId VARCHAR(16),DocStatus SMALLINT);

        IF COALESCE(p_StatsDocId,'') = '' AND p_StatsDocIdListXML IS NOT NULL THEN
            INSERT INTO Tmp_Inserted(StatsDocId,DocStatus)
            SELECT x.StatsDocId
                   ,x.DocStatus
            FROM (SELECT * FROM jsonb_each(dbo.ufn_sys_json_lowerkey(p_StatsDocIdListXML::jsonb)) LIMIT 1) AS j
                 ,LATERAL jsonb_to_recordset(CASE WHEN jsonb_typeof(j.value) = 'array' THEN j.value ELSE NULL END) AS x(StatsDocId VARCHAR(16)
                 ,DocStatus SMALLINT);

        ELSE
            INSERT INTO Tmp_Inserted(StatsDocId,DocStatus)
            VALUES (p_StatsDocId,p_DocStatus);
        END IF;

        DROP TABLE
        IF EXISTS Tmp_ActivePost;
        CREATE TEMP TABLE Tmp_ActivePost AS
        SELECT DISTINCT ins.StatsDocId
        FROM Tmp_Inserted ins
             INNER JOIN dbo.B30StatsDocItem hdr ON hdr.StatsDocId = ins.StatsDocId
             INNER JOIN dbo.B00DocStatus d ON COALESCE(ins.DocStatus, hdr.DocStatus) = d.DocStatusKey
        WHERE hdr.IsActive = TRUE
          AND d.PostSL = 1;

        DELETE FROM dbo.B30StatsStockLedger
        WHERE StatsDocId IN (
            SELECT ins.StatsDocId
            FROM Tmp_Inserted ins
            WHERE NOT EXISTS (SELECT 1 FROM Tmp_ActivePost ap WHERE ap.StatsDocId = ins.StatsDocId)
        );

        DELETE FROM dbo.B30StatsStockLedgerPhys
        WHERE StatsDocId IN (
            SELECT ins.StatsDocId
            FROM Tmp_Inserted ins
            WHERE NOT EXISTS (SELECT 1 FROM Tmp_ActivePost ap WHERE ap.StatsDocId = ins.StatsDocId)
        );

        IF EXISTS (SELECT 1 FROM Tmp_ActivePost) THEN
            IF p_IsPostWhenSaveNewDoc = 1 AND COALESCE(p_StatsDocId,'') <> '' THEN
                INSERT INTO dbo.B30StatsStockLedger(Id,BranchCode,FiscalYear,StatsDocId,RowId,DocCode,DocGroup,DocDate,DocNo
                            ,Description,FactoryId,WarehouseId,locationid,ReceiptWarehouseId,receiptlocationid,StatsDocId_WO
                            ,ReceiptStatsDocId_WO,ItemId,Unit,itemserialno,Quantity,ProductionProcessId,ProductionLineId
                            ,ShiftId,DeptId,EmployeeId,CustomFieldId1,CustomFieldId2,CustomFieldId3,Quantity9,ConvertRate9
                             /*po*/,bizdocid_po,rowid_po,bizdocid_rc,BizdocId_DO                       
                            /*so*/,BizDocId_RR,BizDocId_SO,bizdocid_bh,statsdocid_si,customerid)
                SELECT Ct.Id
                       ,Ct.BranchCode
                       ,Ct.FiscalYear
                       ,Ct.StatsDocId
                       ,Ct.RowId
                       ,Ct.DocCode
                       ,Ct.DocGroup
                       ,Ct.DocDate
                       ,Ct.DocNo
                       ,Ct.Description
                       ,Ct.FactoryId
                       ,Ct.WarehouseId
                       ,Ct.locationid
                       ,Ct.ReceiptWarehouseId
                       ,Ct.receiptlocationid
                       ,Ct.StatsDocId_WO
                       ,Ct.ReceiptStatsDocId_WO
                       ,Ct.ItemId
                       ,Ct.Unit
                       ,ct.itemserialno
                       ,Ct.Quantity
                       ,Ct.ProductionProcessId
                       ,Ct.ProductionLineId
                       ,Ct.ShiftId
                       ,Ct.DeptId
                       ,Ct.EmployeeId
                       ,Ct.CustomFieldId1
                       ,Ct.CustomFieldId2
                       ,Ct.CustomFieldId3
                       ,Ct.Quantity9
                       ,Ct.ConvertRate9                       
                       /*po*/
                       ,bizdocid_po
                       ,rowid_po
                       ,bizdocid_rc
                       ,BizdocId_DO
                       ,BizDocId_RR                        
                       /*so*/
                       ,Ct.BizDocId_SO
                       ,bizdocid_bh
                       ,statsdocid_si
                       ,customerid
                FROM dbo.vB30StatsStockLedger_Post Ct
                WHERE Ct.StatsDocId = p_StatsDocId;

                -- Post riêng từ vB30StatsDocInventoryPart_Post vào b30statsstockledger
                INSERT INTO dbo.B30StatsStockLedger(Id,BranchCode,StatsDocId,RowId,DocCode,DocGroup,DocDate,docno
                            ,customerid,Description,WarehouseId,LocationId,ReceiptWarehouseId,ReceiptLocationId,ItemId
                            ,Unit,Quantity,Quantity9,ConvertRate9,ItemSerialNo,IsActive,FiscalYear
                            ,bizdocid_po,rowid_po,bizdocid_do
                            ,bizdocid_so,bizdocid_bh,bizdocid_rr,statsdocid_si)
                SELECT Ct.Id
                       ,Ct.BranchCode
                       ,Ct.StatsDocId
                       ,Ct.RowId_Part AS RowId
                       ,Ct.DocCode
                       ,Ct.DocGroup
                       ,Ct.DocDate
                       ,ct.docno
                       ,ct.customerid
                       ,Ct.Description
                       ,Ct.WarehouseId
                       ,Ct.LocationId
                       ,Ct.ReceiptWarehouseId
                       ,Ct.ReceiptLocationId
                       ,Ct.PartItemId AS ItemId
                       ,Ct.Unit
                       ,Ct.Quantity
                       ,Ct.Quantity9
                       ,Ct.ConvertRate9
                       ,Ct.ItemSerialNo
                       ,Ct.IsActive
                       ,COALESCE(NULLIF(p_fiscalyear,''),hdr.FiscalYear)
                       /*po*/
                       ,bizdocid_po
                       ,rowid_po                               
                       ,bizdocid_do                               
                        /*so*/
                       ,bizdocid_so
                       ,bizdocid_bh
                       ,bizdocid_rr
                       ,statsdocid_si
                FROM dbo.vB30StatsDocInventoryPart_Post Ct
                     INNER JOIN dbo.B30StatsDocItem hdr ON hdr.StatsDocId = Ct.StatsDocId
                WHERE Ct.StatsDocId = p_StatsDocId;
            ELSE
                -- Xóa sạch sổ theo StatsDocId trước khi nạp lại từ cả 2 view để tránh MERGE chéo làm mất dòng
                DELETE FROM dbo.B30StatsStockLedger
                WHERE StatsDocId IN (SELECT StatsDocId FROM Tmp_ActivePost);

                INSERT INTO dbo.B30StatsStockLedger(Id,BranchCode,FiscalYear,StatsDocId,RowId,DocCode,DocGroup,DocDate,DocNo
                            ,Description,FactoryId,WarehouseId,locationid,ReceiptWarehouseId,receiptlocationid,StatsDocId_WO
                            ,ReceiptStatsDocId_WO,ItemId,Unit,itemserialno,Quantity,ProductionProcessId,ProductionLineId
                            ,ShiftId,DeptId,EmployeeId,CustomFieldId1,CustomFieldId2,CustomFieldId3,Quantity9,ConvertRate9
                             /*po*/,bizdocid_po,rowid_po,bizdocid_rc,BizdocId_DO
                            /*so*/,BizDocId_RR,BizDocId_SO,bizdocid_bh,statsdocid_si,customerid)
                SELECT Ct.Id
                       ,Ct.BranchCode
                       ,Ct.FiscalYear
                       ,Ct.StatsDocId
                       ,Ct.RowId
                       ,Ct.DocCode
                       ,Ct.DocGroup
                       ,Ct.DocDate
                       ,Ct.DocNo
                       ,Ct.Description
                       ,Ct.FactoryId
                       ,Ct.WarehouseId
                       ,Ct.locationid
                       ,Ct.ReceiptWarehouseId
                       ,Ct.receiptlocationid
                       ,Ct.StatsDocId_WO
                       ,Ct.ReceiptStatsDocId_WO
                       ,Ct.ItemId
                       ,Ct.Unit
                       ,Ct.itemserialno
                       ,Ct.Quantity
                       ,Ct.ProductionProcessId
                       ,Ct.ProductionLineId
                       ,Ct.ShiftId
                       ,Ct.DeptId
                       ,Ct.EmployeeId
                       ,Ct.CustomFieldId1
                       ,Ct.CustomFieldId2
                       ,Ct.CustomFieldId3
                       ,Ct.Quantity9
                       ,Ct.ConvertRate9
                       /*po*/
                       ,Ct.bizdocid_po
                       ,Ct.rowid_po
                       ,Ct.bizdocid_rc
                       ,Ct.BizdocId_DO
                       ,Ct.BizDocId_RR
                       /*so*/
                       ,Ct.BizDocId_SO
                       ,Ct.bizdocid_bh
                       ,Ct.statsdocid_si
                       ,Ct.customerid
                FROM dbo.vB30StatsStockLedger_Post Ct
                     INNER JOIN Tmp_ActivePost ap ON ap.StatsDocId = Ct.StatsDocId;

                -- Post riêng từ vB30StatsDocInventoryPart_Post vào b30statsstockledger
                INSERT INTO dbo.B30StatsStockLedger(Id,BranchCode,StatsDocId,RowId,DocCode,DocGroup,DocDate,docno
                            ,customerid,Description,WarehouseId,LocationId,ReceiptWarehouseId,ReceiptLocationId,ItemId
                            ,Unit,Quantity,Quantity9,ConvertRate9,ItemSerialNo,IsActive,FiscalYear
                            ,bizdocid_po,rowid_po,bizdocid_do
                            ,bizdocid_so,bizdocid_bh,bizdocid_rr,statsdocid_si)
                SELECT Ct.Id
                       ,Ct.BranchCode
                       ,Ct.StatsDocId
                       ,Ct.RowId_Part AS RowId
                       ,Ct.DocCode
                       ,Ct.DocGroup
                       ,Ct.DocDate
                       ,Ct.docno
                       ,Ct.customerid
                       ,Ct.Description
                       ,Ct.WarehouseId
                       ,Ct.LocationId
                       ,Ct.ReceiptWarehouseId
                       ,Ct.ReceiptLocationId
                       ,Ct.PartItemId AS ItemId
                       ,Ct.Unit
                       ,Ct.Quantity
                       ,Ct.Quantity9
                       ,Ct.ConvertRate9
                       ,Ct.ItemSerialNo
                       ,Ct.IsActive
                       ,COALESCE(NULLIF(p_fiscalyear,''),hdr.FiscalYear)
                       /*po*/
                       ,Ct.bizdocid_po
                       ,Ct.rowid_po
                       ,Ct.bizdocid_do
                       /*so*/
                       ,Ct.bizdocid_so
                       ,Ct.bizdocid_bh
                       ,Ct.bizdocid_rr
                       ,Ct.statsdocid_si
                FROM dbo.vB30StatsDocInventoryPart_Post Ct
                     INNER JOIN Tmp_ActivePost ap ON ap.StatsDocId = Ct.StatsDocId
                     INNER JOIN dbo.B30StatsDocItem hdr ON hdr.StatsDocId = Ct.StatsDocId;
            END IF;
        END IF;

        -- -- ============================================
        -- -- Xử lý thông báo sau khi lưu phiếu
        -- -- ============================================
        -- SELECT STRING_AGG(DISTINCT NULLIF(k.CommandKey, ''), ',')
        --       ,STRING_AGG(DISTINCT ct.Id::TEXT, ',')
        -- INTO _CommandKeyRefresh, _Value
        -- FROM dbo.B30StatsDocItem ct
        --      LEFT JOIN dbo.B00DmCt dmct ON dmct.Ma_Ct = ct.DocCode
        --      CROSS JOIN LATERAL (VALUES (dmct.ExplorerCommandKey)
        --                                ,(dmct.EditorCommandKey)) AS k(CommandKey)
        -- WHERE ct.StatsDocId IN (SELECT StatsDocId FROM Tmp_Inserted);

        -- IF _CommandKeyRefresh IS NOT NULL THEN
        --     CALL dbo.usp_B00NotificationQueue_InsertRefreshData(
        --         p_TargetTable := 'B30StatsDocItem',
        --         p_Value       := _Value,
        --         p_CommandKey  := _CommandKeyRefresh,
        --         p_nUserId     := p_nUserId
        --     );
        -- END IF;

        -- Gửi popup cho người tạo đơn hàng bán (SO), chỉ khi tạo phiếu mới và cho phép thông báo
        IF p_IsPostWhenSaveNewDoc = 1 AND COALESCE(p_SendNotify,1) = 1 AND COALESCE(p_StatsDocId,'') <> '' THEN
            INSERT INTO dbo.B00NotificationQueue(UserId, NotificationGroupCode, Title, Body, Data
                                                ,Platform, ActionType, NotificationColorType, TagType
                                                ,EffectiveDate, CreatedBy, SourceTableName, SourceId, SourceKey)
            SELECT so.CreatedBy
                  ,'Approval'
                  ,'[' || COALESCE(dmct.Ten_Ct, x.DocCode) || '] ' || COALESCE(x.DocNo, '') || ' đã được lưu'
                  ,'Chứng từ đã được lưu và post thẻ kho.'
                  ,jsonb_build_object('openCommandKey'
                        ,COALESCE(dmct.EditorCommandKey, '') || ' PrimaryKeyValue=' || x.Id || ';')::TEXT
                  ,7, 1, 1, 1
                  ,NOW()
                  ,p_nUserId
                  ,'B30StatsDocItem'
                  ,x.Id
                  ,x.StatsDocId
            FROM dbo.B30StatsDocItem x
                 LEFT JOIN dbo.B00DmCt dmct ON dmct.Ma_Ct = x.DocCode
                 CROSS JOIN LATERAL (SELECT DISTINCT so0.CreatedBy
                                     FROM dbo.B30StatsDocInventory inv
                                          INNER JOIN dbo.B30BizDocSO so0 ON so0.BizDocId = inv.BizDocId_SO
                                     WHERE inv.StatsDocId = x.StatsDocId
                                           AND inv.BizDocId_SO <> ''
                                           AND so0.CreatedBy > 0
                                    ) so
            WHERE x.StatsDocId IN (SELECT StatsDocId FROM Tmp_Inserted)
              AND x.IsActive = TRUE;
        END IF;

        DROP TABLE
        IF EXISTS Tmp_ActivePost;
        DROP TABLE
        IF EXISTS Tmp_Inserted;

                END;
$procedure$;


/*
CALL dbo.usp_B30StatsDocItem_Post(
p_StatsDocId := 'A010000355RS'::character varying,
p_BranchCode := 'A01'::character varying,
p_DocDate := '2026-12-22 00:00:00'::date,
p_DocCode := 'RS'::character varying,
p_DocStatus := '4'::smallint,
p_IsPostWhenSaveNewDoc := '1'::smallint,
p_nUserId := '1011'::integer,
p_LangId := '0'::integer,
p_FiscalYear := '2026'::character varying);
*/
