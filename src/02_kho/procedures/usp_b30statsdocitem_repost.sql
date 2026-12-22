CREATE OR REPLACE PROCEDURE dbo.usp_b30statsdocitem_repost(IN p_startdate date DEFAULT NULL::date,IN p_enddate date DEFAULT NULL::date
,IN p_fiscalyear character varying DEFAULT ''::character varying,IN p_langid integer DEFAULT 0,IN p_nuserid integer DEFAULT '-1'::integer
,IN p_branchcode character varying DEFAULT 'A01'::character varying,IN p_commandkey character varying DEFAULT 'StatsRePost'::character varying)
LANGUAGE plpgsql AS $procedure$
    DECLARE
        _BranchColName TEXT;
        _PerforReport TEXT;
        _ciTmp TEXT := 'StatsDocItem_RePostStarting';
        _ciSave TEXT;
        _ErrorMessage TEXT;
        _spId INT;
        _RunningStatus SMALLINT := 0;
        _FromValidDate DATE;
        _ToValidDate DATE;
        _FactoryLockDate DATE;
        _IsGroup BOOLEAN;
        _ci TEXT;
        _ci1 TEXT := 'StatsDocItem_RePost';
        _StatsDocIdListXML TEXT;
        _Error_Message TEXT;
        _Error_State TEXT;
        _Error_Context TEXT;
    BEGIN
        -- Tự động lấy thông tin theo AppName khi thực hiện trong chương trình
        p_nUserId := dbo.ufn_sys_GetValueFromAppName('UserId',p_nUserId::VARCHAR)::INT;

        _BranchColName := 'A01_' || current_database();
        _PerforReport := dbo.ufn_sys_MessageText('PerforReport',p_LangId);
        _spId := pg_backend_pid();

        _ciSave := COALESCE(current_setting('my.context_info',TRUE),'0');

        PERFORM set_config('my.context_info',_ciTmp,FALSE);

        DROP TABLE
        IF EXISTS Tmp_StatsDocItem_RePost_CheckRunning;
        CREATE TEMP TABLE Tmp_StatsDocItem_RePost_CheckRunning(Id INT);

        SELECT dbo.ufn_B30AccDoc_RePost_CheckRunning(p_BranchCode := p_BranchCode,p_TempTableCheck := 'Tmp_StatsDocItem_RePost_CheckRunning') INTO _RunningStatus;

        IF _RunningStatus = 1 THEN
            PERFORM set_config('my.context_info',_ciSave,FALSE);
            RAISE EXCEPTION
            '%'
               ,_PerforReport;
            RETURN;
        END IF;

        IF EXISTS (SELECT 1 FROM dbo.B00RePostStatus WHERE BranchCode = p_BranchCode AND Session_Id <> _spId) THEN
            IF EXISTS (SELECT 1 FROM pg_stat_activity WHERE datname = current_database() AND pid <> _spId AND pid IN (SELECT Session_Id FROM dbo.B00RePostStatus WHERE BranchCode = p_BranchCode AND Session_Id <> _spId) AND state <> 'idle') THEN
                DROP TABLE
                IF EXISTS Tmp_AccDoc_RePost_CheckRunning;
                PERFORM set_config('my.context_info',_ciSave,FALSE);
                RAISE EXCEPTION
                '%'
               ,_PerforReport;
                RETURN;
            END IF;
        END IF;

        DROP TABLE
        IF EXISTS Tmp_StatsDocItem_RePost_CheckRunning;

        PERFORM set_config('my.context_info',_ciSave,FALSE);

        -- Kiểm tra khóa dữ liệu
        SELECT FirstDayOfYear
               ,LastDayOfYear
               ,FactoryLockDate INTO _FromValidDate
               ,_ToValidDate
               ,_FactoryLockDate
        FROM dbo.vB00FiscalYear
        WHERE BranchCode = p_BranchCode AND Name = p_FiscalYear;

        -- IF _FactoryLockDate >= _FromValidDate AND _FactoryLockDate < _ToValidDate 
        -- THEN
        --     _FromValidDate := _FactoryLockDate;
        -- END IF;

        -- Kiểm tra có chứng từ nằm ngoài khoảng thời gian hạch toán không
        IF (p_StartDate < _FromValidDate OR p_StartDate > _ToValidDate) OR (p_EndDate < _FromValidDate OR p_EndDate > _ToValidDate) THEN
            _ErrorMessage := dbo.ufn_sys_MessageText('DATEERROR',p_LangId);
            RAISE EXCEPTION
            '%'
              ,_ErrorMessage;
            RETURN;
        END IF;

        -- Kiểm tra nếu là Dvcs tổng hợp thì stop
        SELECT IsGroup INTO _IsGroup
        FROM dbo.B00Branch
        WHERE BranchCode = p_BranchCode;
        IF _IsGroup THEN
            _ErrorMessage := dbo.ufn_sys_MessageText('DvcsTongHop',p_LangId);
            RAISE EXCEPTION
            '%'
              ,_ErrorMessage;
            RETURN;
        END IF;

        -- Lấy danh sách chứng từ cần xử lý
        DROP TABLE
        IF EXISTS Tmp_StatsDocItem_MultiRowPost;
        CREATE TEMP TABLE Tmp_StatsDocItem_MultiRowPost AS
        SELECT StatsDocId
               ,DocStatus
        FROM dbo.B30StatsDocItem
        WHERE DocDate BETWEEN p_StartDate AND p_EndDate AND BranchCode = p_BranchCode AND IsActive = TRUE;

        _ci := COALESCE(current_setting('my.context_info',TRUE),'0');
        PERFORM set_config('my.context_info','x55555',FALSE);
        -- 0x55555 hex string

    BEGIN
    
        DELETE FROM dbo.B30StatsStockLedger
        WHERE DocDate BETWEEN p_StartDate AND p_EndDate AND (BranchCode = p_BranchCode OR BranchCode = '');

        DELETE FROM dbo.B30StatsStockLedgerPhys
        WHERE DocDate BETWEEN p_StartDate AND p_EndDate AND (BranchCode = p_BranchCode OR BranchCode = '');

        PERFORM set_config('my.context_info',_ci1,FALSE);

        WITH cte AS (SELECT StatsDocId,DocStatus FROM Tmp_StatsDocItem_MultiRowPost)
        SELECT json_build_object('Ct',json_agg(row_to_json(cte))) AS RESULT INTO _StatsDocIdListXML
        FROM cte;

        CALL dbo.usp_B30StatsDocItem_Post(p_BranchCode := p_BranchCode,p_ispostwhensavenewdoc := 1::SMALLINT,p_StatsDocIdListXML := _StatsDocIdListXML
             ,p_FiscalYear := p_FiscalYear,p_nUserId := p_nUserId,p_LangId := p_LangId);

    EXCEPTION
        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS _Error_Message = MESSAGE_TEXT
             ,_Error_State = RETURNED_SQLSTATE
             ,_Error_Context = PG_EXCEPTION_CONTEXT;

            RAISE EXCEPTION
            'Error: %, State: %, Context: %'
             ,_Error_Message
             ,_Error_State
             ,_Error_Context;
        END;

        RAISE NOTICE 'Successful';

        PERFORM set_config('my.context_info',_ci,FALSE);

        DROP TABLE
        IF EXISTS Tmp_StatsDocItem_RePost_CheckRunning;
        DROP TABLE
        IF EXISTS Tmp_StatsDocItem_MultiRowPost;
    END;
$procedure$;

CALL usp_b30statsdocitem_repost(p_startdate := '2026-01-01',p_enddate := '2026-12-31',p_fiscalyear := '2026',p_langid := 1
         ,p_nuserid := 1,p_branchcode := 'A01');

-- SELECT FirstDayOfYear
--        ,LastDayOfYear
--        ,FactoryLockDate

-- FROM dbo.vB00FiscalYear
-- WHERE BranchCode = 'A01' AND Name = '2026';
