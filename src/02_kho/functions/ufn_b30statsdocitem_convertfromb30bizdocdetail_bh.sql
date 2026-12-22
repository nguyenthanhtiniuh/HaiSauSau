CREATE OR REPLACE FUNCTION dbo.ufn_b30statsdocitem_convertfromb30bizdocdetail_bh(p_idlist text, p_branchcode character varying DEFAULT 'A01'::character varying)
 RETURNS SETOF refcursor
 LANGUAGE plpgsql
AS $function$
DECLARE
    _ref1 refcursor := 'ref1';
BEGIN
    IF dbo.ufn_sys_isjson(p_IdList) = 0 THEN
        RETURN;
    END IF;

    -- Lấy dữ liệu từ biến json tạo bảng Tmp_IdList
    DROP TABLE IF EXISTS Tmp_IdList;
    CREATE TEMP TABLE Tmp_IdList AS
    SELECT a.*
    FROM (
        SELECT *
        FROM jsonb_each(dbo.ufn_sys_json_lowerkey(p_IdList::jsonb))
        LIMIT 1
    ) AS j,
    LATERAL jsonb_to_recordset(
        CASE
            WHEN jsonb_typeof(j.value) = 'array' THEN j.value
            ELSE NULL
        END
    ) AS a(Id INT, BizDocId varchar(16), RowId varchar(16), Quantity_Remain numeric(16, 5));

    -- Khởi tạo bảng tạm chính
    DROP TABLE IF EXISTS Tmp_Detail_Result;
    CREATE TEMP TABLE Tmp_Detail_Result ON COMMIT DROP AS
    SELECT
        -- Thông tin chi tiết
        CAST(-1 * v.Id_Detail AS INT) AS Id,
        v.RowId AS RowId_BH,
        v.ItemId,
        v.itemserialno,
        i.Name AS ItemName,
        i.ItemType,
        v.Unit,
        COALESCE(tm.Quantity_Remain, 0) AS Quantity9,
        v.ConvertRate9,
        COALESCE(tm.Quantity_Remain, 0) * v.ConvertRate9 AS Quantity,
        -- Thông tin đầu phiếu
        v.BizDocId AS BizdocId_BH,
        v.DocCode,
        v.DocNo,
        v.DocDate,
        v.CustomerId,
        c.Name AS CustomerName,
        v.EmployeeId,
        e.Name AS EmployeeName,
        v.Description,
        -- Thông tin Đơn đặt hàng bán (SO)
        v.OriginalUnitCost_Std,
        v.DiscountRate,
        v.OriginalUnitCost_AftDisc,
        v.OriginalUnitCost_Case,
        v.OriginalUnitCost_Qty,
        v.OriginalUnitCost_Vou,
        v.OriginalUnitCost,
        v.UnitCost,
        v.OriginalUnitCost_QT,
        v.OriginalAmount,
        v.Amount,
        v.OriginalAmount9,
        v.Amount9,
        v.BizDocId_SO,
        v.RowId_SO
    FROM dbo.vB30BizDocDetail_GetData AS v
    -- => lưu ý lấy từ dữ liệu bảng Tổng hợp serial FROM dbo.vB30BizDocDetailPartSummary AS v
    LEFT JOIN Tmp_IdList tm ON tm.RowId = v.RowId
    LEFT JOIN dbo.B20Customer c ON c.Id = v.CustomerId
    LEFT JOIN dbo.B20Employee e ON e.Id = v.EmployeeId
    LEFT JOIN dbo.B20Item i ON i.Id = v.ItemId
    WHERE v.RowId IN (SELECT RowId FROM Tmp_IdList);

    -- Trả kết quả
    OPEN _ref1 FOR
    SELECT *
    FROM Tmp_Detail_Result
    ORDER BY ItemId, Unit, ConvertRate9;
    RETURN NEXT _ref1;
END;
$function$;

SELECT * FROM dbo.ufn_B30StatsDocItem_ConvertFromB30BizDocDetail_BH(p_idlist:='{"Table":[{"Id":270,"BizDocId":"A010000787BH","RowId":"A010003733BH","Quantity_Remain":1.00}]}',p_branchcode:='A01')
