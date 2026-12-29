CREATE OR REPLACE PROCEDURE dbo.usp_b30statsdocitem_post(IN p_statsdocid character varying DEFAULT NULL::character varying,
IN p_branchcode character varying DEFAULT NULL::character varying,
IN p_docdate date DEFAULT NULL::date,
IN p_doccode character varying DEFAULT NULL::character varying,
IN p_docstatus smallint DEFAULT NULL::smallint, 
IN p_ispostwhensavenewdoc smallint DEFAULT 1, IN p_statsdocidlistxml text DEFAULT NULL::text, IN p_nuserid integer DEFAULT 0, IN p_langid integer DEFAULT 0, IN p_fiscalyear character varying DEFAULT ''::character varying)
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

        IF NOT EXISTS (SELECT 1 FROM Tmp_Inserted ins 
            INNER JOIN dbo.B00DocStatus d ON ins.DocStatus = d.DocStatusKey AND d.PostSL = 1) THEN
            DELETE FROM dbo.B30StatsStockLedger
            WHERE StatsDocId IN (SELECT StatsDocId FROM Tmp_Inserted);

            DELETE FROM dbo.B30StatsStockLedgerPhys
            WHERE StatsDocId IN (SELECT StatsDocId FROM Tmp_Inserted);


        ELSE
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
            ELSE
                MERGE INTO dbo.B30StatsStockLedger AS sl USING (SELECT Ct.Id,Ct.BranchCode,Ct.FiscalYear,Ct.StatsDocId,Ct.RowId
                      ,Ct.DocCode,Ct.DocGroup,Ct.DocDate,Ct.DocNo,Ct.Description,Ct.FactoryId,Ct.WarehouseId,Ct.locationid
                      ,Ct.ReceiptWarehouseId,Ct.Receiptlocationid,Ct.StatsDocId_WO,Ct.ReceiptStatsDocId_WO,Ct.ItemId,Ct.Unit
                      ,ct.itemserialno,Ct.Quantity,Ct.ProductionProcessId,Ct.ProductionLineId,Ct.ShiftId,Ct.BizDocId_SO,Ct.DeptId
                      ,Ct.EmployeeId,Ct.CustomFieldId1,Ct.CustomFieldId2,Ct.CustomFieldId3,Ct.Quantity9,Ct.ConvertRate9,BizdocId_DO
                      ,rowid_po,bizdocid_po,BizDocId_RR,bizdocid_bh,statsdocid_si,customerid FROM dbo.vB30StatsStockLedger_Post Ct INNER JOIN Tmp_Inserted tb ON tb.StatsDocId = Ct.StatsDocId) AS ins ON sl.StatsDocId = ins.StatsDocId AND sl.RowId = ins.RowId AND sl.DocGroup = ins.DocGroup AND sl.BranchCode = ins.BranchCode AND sl.FiscalYear = ins.FiscalYear AND sl.DocCode = ins.DocCode WHEN MATCHED THEN
                    UPDATE SET Id = ins.Id
                               ,BranchCode = ins.BranchCode
                               ,DocDate = ins.DocDate
                               ,DocNo = ins.DocNo
                               ,Description = ins.Description
                               ,FactoryId = ins.FactoryId
                               ,WarehouseId = ins.WarehouseId
                               ,locationid = ins.locationid
                               ,ReceiptWarehouseId = ins.ReceiptWarehouseId
                               ,Receiptlocationid = ins.Receiptlocationid
                               ,StatsDocId_WO = ins.StatsDocId_WO
                               ,ReceiptStatsDocId_WO = ins.ReceiptStatsDocId_WO
                               ,ItemId = ins.ItemId
                               ,Unit = ins.Unit
                               ,itemserialno = ins.itemserialno
                               ,Quantity = ins.Quantity
                               ,ProductionProcessId = ins.ProductionProcessId
                               ,ProductionLineId = ins.ProductionLineId
                               ,ShiftId = ins.ShiftId
                               ,DeptId = ins.DeptId
                               ,EmployeeId = ins.EmployeeId
                               ,CustomFieldId1 = ins.CustomFieldId1
                               ,CustomFieldId2 = ins.CustomFieldId2
                               ,CustomFieldId3 = ins.CustomFieldId3
                               ,Quantity9 = ins.Quantity9
                               ,ConvertRate9 = ins.ConvertRate9                              
                                /*po*/
                               ,rowid_po = ins.rowid_po
                               ,bizdocid_po = ins.bizdocid_po
                               --,bizdocid_rc = ins.bizdocid_rc
                               ,bizdocid_do = ins.bizdocid_do                             
                               /*so*/
                               ,BizDocId_SO = ins.BizDocId_SO                  
                               ,BizDocId_RR = ins.BizDocId_RR
                               ,bizdocid_bh = ins.bizdocid_bh
                               ,customerid = ins.customerid
                               ,statsdocid_si = ins.statsdocid_si
                                WHEN NOT MATCHED BY SOURCE AND sl.StatsDocId IN (SELECT StatsDocId FROM Tmp_Inserted) THEN
                        DELETE WHEN NOT MATCHED BY TARGET THEN
                            INSERT (Id,BranchCode,FiscalYear,StatsDocId,RowId,DocCode,DocGroup,DocDate,DocNo,Description
                                   ,FactoryId,WarehouseId,locationid,ReceiptWarehouseId,ReceiptlocationId,StatsDocId_WO,ReceiptStatsDocId_WO
                                   ,ItemId,Unit,itemserialno,Quantity,ProductionProcessId,ProductionLineId,ShiftId,BizDocId_SO
                                   ,DeptId,EmployeeId,CustomFieldId1,CustomFieldId2,CustomFieldId3,Quantity9,ConvertRate9
                                   ,rowid_po,bizdocid_po,BizdocId_DO
                                   ,BizDocId_RR,bizdocid_bh,statsdocid_si,customerid)
                            VALUES (ins.Id,ins.BranchCode,ins.FiscalYear,ins.StatsDocId,ins.RowId,ins.DocCode,ins.DocGroup
                                   ,ins.DocDate,ins.DocNo,ins.Description,ins.FactoryId,ins.WarehouseId,ins.locationid,ins.ReceiptWarehouseId
                                   ,ins.ReceiptlocationId,ins.StatsDocId_WO,ins.ReceiptStatsDocId_WO,ins.ItemId,ins.Unit
                                   ,ins.itemserialno,ins.Quantity,ins.ProductionProcessId,ins.ProductionLineId,ins.ShiftId
                                   ,ins.BizDocId_SO,ins.DeptId,ins.EmployeeId,ins.CustomFieldId1,ins.CustomFieldId2,ins.CustomFieldId3
                                   ,ins.Quantity9,ins.ConvertRate9
                                   ,rowid_po,bizdocid_po,BizdocId_DO
                                   ,BizDocId_RR,bizdocid_bh
                                   ,statsdocid_si,customerid);
                        END IF;

                    END IF;

                    -- Post riêng từ vB30StatsDocInventoryPart_Post vào b30statsstockledger
                    IF p_IsPostWhenSaveNewDoc = 1 AND COALESCE(p_StatsDocId,'') <> '' THEN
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
                               ,p_fiscalyear                                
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
                        WHERE Ct.StatsDocId = p_StatsDocId;
                    ELSE
                        MERGE INTO dbo.B30StatsStockLedger AS sl_inv USING (SELECT Ct.Id,Ct.BranchCode,Ct.StatsDocId,Ct.RowId_Part AS RowId
                              ,Ct.DocCode,Ct.DocGroup,Ct.DocDate,ct.docno,ct.customerid,Ct.Description,Ct.WarehouseId,Ct.LocationId
                              ,Ct.ReceiptWarehouseId,Ct.ReceiptLocationId,Ct.PartItemId AS ItemId,Ct.Unit,Ct.Quantity,Ct.Quantity9
                              ,Ct.ConvertRate9,Ct.ItemSerialNo,Ct.IsActive,bizdocid_rc,bizdocid_do,bizdocid_po,rowid_po,bizdocid_so
                              ,bizdocid_bh,Ct.bizdocid_rr,statsdocid_si FROM dbo.vB30StatsDocInventoryPart_Post Ct INNER JOIN Tmp_Inserted tb ON tb.StatsDocId = Ct.StatsDocId) AS ins ON sl_inv.StatsDocId = ins.StatsDocId AND sl_inv.rowid = ins.rowid AND sl_inv.BranchCode = ins.BranchCode WHEN MATCHED THEN
                            UPDATE SET Id = ins.Id
                                       ,DocDate = ins.DocDate
                                       ,docno = ins.docno
                                       ,Description = ins.Description
                                       ,WarehouseId = ins.WarehouseId
                                       ,LocationId = ins.LocationId
                                       ,ReceiptWarehouseId = ins.ReceiptWarehouseId
                                       ,ReceiptLocationId = ins.ReceiptLocationId
                                       ,ItemId = ins.ItemId
                                       ,Unit = ins.Unit
                                       ,Quantity = ins.Quantity
                                       ,Quantity9 = ins.Quantity9
                                       ,ConvertRate9 = ins.ConvertRate9
                                       ,ItemSerialNo = ins.ItemSerialNo
                                       ,FiscalYear = p_fiscalyear
                                       
                                        /*thong tin po*/
                                       ,bizdocid_po = ins.bizdocid_po
                                       ,rowid_po = ins.rowid_po
                                       --,BizdocId_rc = ins.BizdocId_rc
                                       ,BizdocId_DO = ins.BizdocId_DO
                                       
                                        /*thong tin so*/
                                       ,BizDocId_SO = ins.BizDocId_SO
                                       ,bizdocid_bh = ins.bizdocid_bh
                                       ,BizDocId_RR = ins.BizDocId_RR
                                       ,customerid = ins.customerid
                                       ,statsdocid_si = ins.statsdocid_si WHEN NOT MATCHED BY SOURCE AND sl_inv.StatsDocId IN (SELECT StatsDocId FROM Tmp_Inserted) THEN
                                DELETE WHEN NOT MATCHED BY TARGET THEN
                                    INSERT (Id,BranchCode,StatsDocId,RowId,DocCode,DocGroup,DocDate,docno,Description,WarehouseId
                                           ,LocationId,ReceiptWarehouseId,ReceiptLocationId,ItemId,Unit,Quantity,Quantity9
                                           ,ConvertRate9,ItemSerialNo,FiscalYear
                                           
                                            /*po*/
                                            ,rowid_po,bizdocid_po
                                            --,bizdocid_rc
                                            ,BizdocId_DO
                                            /*so*/
                                            ,BizDocId_RR,bizdocid_bh,statsdocid_si,customerid
                                           )
                                    VALUES (ins.Id,ins.BranchCode,ins.StatsDocId,ins.RowId,ins.DocCode,ins.DocGroup,ins.DocDate
                                           ,ins.docno,ins.Description,ins.WarehouseId,ins.LocationId,ins.ReceiptWarehouseId
                                           ,ins.ReceiptLocationId,ins.ItemId,ins.Unit,ins.Quantity,ins.Quantity9,ins.ConvertRate9
                                           ,ins.ItemSerialNo,p_fiscalyear

                                            /*po*/
                                            ,rowid_po,bizdocid_po
                                            --,bizdocid_rc
                                            ,BizdocId_DO
                                            /*so*/
                                            ,BizDocId_RR,bizdocid_bh,statsdocid_si,customerid
                                           
                                           );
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

        -- Gửi popup cho người tạo đơn hàng bán (SO), chỉ khi tạo phiếu mới
        IF p_IsPostWhenSaveNewDoc = 1 AND COALESCE(p_StatsDocId,'') <> '' THEN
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
            WHERE x.StatsDocId IN (SELECT StatsDocId FROM Tmp_Inserted);
        END IF;

        DROP TABLE
        IF EXISTS Tmp_Inserted;

                END;
$procedure$;


CALL dbo.usp_B30StatsDocItem_Post(
p_StatsDocId := 'A010000355RS'::character varying,
p_BranchCode := 'A01'::character varying,
p_DocDate := '2026-12-22 00:00:00'::date,
p_DocCode := 'RS'::character varying,
p_DocStatus := '4'::smallint,
p_IsPostWhenSaveNewDoc := '1'::smallint,
p_nUserId := '1011'::integer,
p_LangId := '0'::integer,
p_FiscalYear := '2026'
::character varying)
