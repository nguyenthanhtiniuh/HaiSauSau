-- ============================================================================
-- Trigger đồng bộ dữ liệu chi tiết và sổ thẻ kho khi thay đổi B30StatsDocItem.isactive
-- Cách bypass trong phiên làm việc (khi cần migration/repost hàng loạt):
--     SET LOCAL app.skip_statsdoc_isactive_trigger = 'true';
-- ============================================================================

CREATE OR REPLACE FUNCTION dbo.ufn_trg_b30statsdocitem_sync_isactive()
RETURNS trigger
LANGUAGE plpgsql
AS $function$
DECLARE
    _ErrMsg TEXT;
    _Group RECORD;
BEGIN
    IF LOWER(COALESCE(current_setting('app.skip_statsdoc_isactive_trigger', TRUE), '')) IN ('1', 'true', 'on') THEN
        RETURN NULL;
    END IF;

    DROP TABLE IF EXISTS Tmp_Trg_IsActive_Changed;
    CREATE TEMP TABLE Tmp_Trg_IsActive_Changed AS
    SELECT n.id
          ,n.statsdocid
          ,n.branchcode
          ,n.docdate
          ,n.doccode
          ,n.docstatus
          ,COALESCE(NULLIF(n.fiscalyear, ''), EXTRACT(YEAR FROM n.docdate)::TEXT) AS fiscalyear
          ,COALESCE(n.isactive, FALSE) AS new_isactive
          ,COALESCE(d.postsl, 0) AS postsl
    FROM new_rows n
         INNER JOIN old_rows o ON o.id = n.id
         LEFT JOIN dbo.b00docstatus d ON d.docstatuskey = n.docstatus
    WHERE o.isactive IS DISTINCT FROM n.isactive;

    IF NOT EXISTS (SELECT 1 FROM Tmp_Trg_IsActive_Changed) THEN
        DROP TABLE IF EXISTS Tmp_Trg_IsActive_Changed;
        RETURN NULL;
    END IF;

    -- ========================================================================
    -- 1. Nhánh tắt (isactive = FALSE): đồng bộ chi tiết = FALSE và xóa sổ thẻ kho
    --    (không kiểm tra khóa kỳ vB00FiscalYear để cho phép dọn/hủy phiếu trực tiếp)
    -- ========================================================================
    IF EXISTS (SELECT 1 FROM Tmp_Trg_IsActive_Changed WHERE new_isactive = FALSE) THEN
        UPDATE dbo.b30statsdocinventory inv
        SET isactive = FALSE
        WHERE inv.statsdocid IN (
            SELECT statsdocid FROM Tmp_Trg_IsActive_Changed WHERE new_isactive = FALSE
        )
          AND inv.isactive IS DISTINCT FROM FALSE;

        UPDATE dbo.b30statsdocinventorypart part
        SET isactive = FALSE
        WHERE part.statsdocid IN (
            SELECT statsdocid FROM Tmp_Trg_IsActive_Changed WHERE new_isactive = FALSE
        )
          AND part.isactive IS DISTINCT FROM FALSE;

        DELETE FROM dbo.b30statsstockledger sl
        WHERE sl.statsdocid IN (
            SELECT statsdocid FROM Tmp_Trg_IsActive_Changed WHERE new_isactive = FALSE
        );

        DELETE FROM dbo.b30statsstockledgerphys slp
        WHERE slp.statsdocid IN (
            SELECT statsdocid FROM Tmp_Trg_IsActive_Changed WHERE new_isactive = FALSE
        );
    END IF;

    -- ========================================================================
    -- 2. Nhánh bật lại (isactive = TRUE):
    --    - Chỉ bật chi tiết = TRUE khi toàn bộ chi tiết của phiếu đang không TRUE
    --      (tránh hồi sinh nhầm dòng chi tiết đã xóa mềm riêng lẻ trước đó)
    --    - Nếu PostSL <> 1: xóa sổ thẻ kho cho sạch
    --    - Nếu PostSL = 1: kiểm tra khóa kỳ vB00FiscalYear rồi post batch
    -- ========================================================================
    IF EXISTS (SELECT 1 FROM Tmp_Trg_IsActive_Changed WHERE new_isactive = TRUE) THEN
        UPDATE dbo.b30statsdocinventory inv
        SET isactive = TRUE
        WHERE inv.statsdocid IN (
            SELECT statsdocid FROM Tmp_Trg_IsActive_Changed WHERE new_isactive = TRUE
        )
          AND NOT EXISTS (
              SELECT 1
              FROM dbo.b30statsdocinventory inv2
              WHERE inv2.statsdocid = inv.statsdocid
                AND inv2.isactive IS TRUE
          );

        UPDATE dbo.b30statsdocinventorypart part
        SET isactive = TRUE
        WHERE part.statsdocid IN (
            SELECT statsdocid FROM Tmp_Trg_IsActive_Changed WHERE new_isactive = TRUE
        )
          AND NOT EXISTS (
              SELECT 1
              FROM dbo.b30statsdocinventorypart part2
              WHERE part2.statsdocid = part.statsdocid
                AND part2.isactive IS TRUE
          );

        IF EXISTS (SELECT 1 FROM Tmp_Trg_IsActive_Changed WHERE new_isactive = TRUE AND postsl <> 1) THEN
            DELETE FROM dbo.b30statsstockledger sl
            WHERE sl.statsdocid IN (
                SELECT statsdocid FROM Tmp_Trg_IsActive_Changed WHERE new_isactive = TRUE AND postsl <> 1
            );

            DELETE FROM dbo.b30statsstockledgerphys slp
            WHERE slp.statsdocid IN (
                SELECT statsdocid FROM Tmp_Trg_IsActive_Changed WHERE new_isactive = TRUE AND postsl <> 1
            );
        END IF;

        IF EXISTS (SELECT 1 FROM Tmp_Trg_IsActive_Changed WHERE new_isactive = TRUE AND postsl = 1) THEN
            IF EXISTS (
                SELECT 1
                FROM Tmp_Trg_IsActive_Changed c
                     LEFT JOIN dbo.vB00FiscalYear fy
                            ON fy.BranchCode = c.branchcode
                           AND fy.Name = c.fiscalyear
                WHERE c.new_isactive = TRUE
                  AND c.postsl = 1
                  AND c.docdate IS NOT NULL
                  AND fy.FirstDayOfYear IS NOT NULL
                  AND fy.LastDayOfYear IS NOT NULL
                  AND c.docdate NOT BETWEEN fy.FirstDayOfYear AND fy.LastDayOfYear
            ) THEN
                _ErrMsg := dbo.ufn_sys_MessageText('DATEERROR', 0);
                DROP TABLE IF EXISTS Tmp_Trg_IsActive_Changed;
                RAISE EXCEPTION '%', _ErrMsg;
            END IF;

            FOR _Group IN
                SELECT c.branchcode
                      ,c.fiscalyear
                      ,json_build_object(
                           'Ct',
                           json_agg(
                               json_build_object(
                                   'StatsDocId', c.statsdocid,
                                   'DocStatus', c.docstatus
                               )
                           )
                       )::TEXT AS statsdocid_list_xml
                FROM Tmp_Trg_IsActive_Changed c
                WHERE c.new_isactive = TRUE
                  AND c.postsl = 1
                GROUP BY c.branchcode, c.fiscalyear
            LOOP
                CALL dbo.usp_b30statsdocitem_post(
                    p_BranchCode := _Group.branchcode,
                    p_IsPostWhenSaveNewDoc := 0::SMALLINT,
                    p_StatsDocIdListXML := _Group.statsdocid_list_xml,
                    p_FiscalYear := _Group.fiscalyear,
                    p_SendNotify := 0::SMALLINT
                );
            END LOOP;
        END IF;
    END IF;

    DROP TABLE IF EXISTS Tmp_Trg_IsActive_Changed;
    RETURN NULL;
END;
$function$;

DROP TRIGGER IF EXISTS trg_b30statsdocitem_sync_isactive ON dbo.b30statsdocitem;
CREATE TRIGGER trg_b30statsdocitem_sync_isactive
    AFTER UPDATE OF isactive ON dbo.b30statsdocitem
    REFERENCING OLD TABLE AS old_rows NEW TABLE AS new_rows
    FOR EACH STATEMENT
    EXECUTE FUNCTION dbo.ufn_trg_b30statsdocitem_sync_isactive();
