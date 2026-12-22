CREATE OR REPLACE FUNCTION dbo.ufn_bizdoc_getitempart(p_id integer,
p_itemid integer,
p_quantity9 numeric)
RETURNS SETOF refcursor
LANGUAGE plpgsql AS $function$
    DECLARE
        _ref_detail_part refcursor := 'ref_detail_part';
    BEGIN
        OPEN _ref_detail_part FOR
        SELECT detail.Id AS ItemId
               ,part.PartItemId AS PartItemId
               ,part.PartItemName AS PartItemName
               ,part.PartItemUnit AS Unit
               ,p_id::INT4 AS _ParentIdentityKey
               ,p_quantity9 * part.Quantity AS quantity9
               --20261216 tinnt FIXED: thêm part.Quantity để tính đúng số lượng khi nhập 1 mã bộ Máy lạnh có 5 cục nóng
        FROM dbo.B20Item AS detail
        INNER JOIN dbo.vB20ItemPart AS part ON part.ItemId = detail.Id AND part.IsActive = TRUE AND part.IsGroup = FALSE
        WHERE detail.Id = p_ItemId AND detail.ItemType = 3;
        --
        RETURN NEXT _ref_detail_part;
    END;
$function$
