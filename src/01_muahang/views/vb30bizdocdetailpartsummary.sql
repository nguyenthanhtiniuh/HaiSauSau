-- Uncomment the DROP to remove columns or change their names, order or types. DROP removes the GRANTs on the view.
-- DROP VIEW IF EXISTS dbo.vb30bizdocdetailpartsummary;

-- DROP VIEW dbo.vb30bizdocdetailpartsummary_view;
CREATE OR REPLACE VIEW dbo.vb30bizdocdetailpartsummary AS
 SELECT t.id,
    t.parentid,
    t.isgroup,
    t.bizdocid,
    t.builtinorder,
    t.docdate,
    t.parentrowid,
    t.rowid_part,
    t.partitemid,
    t.description,
    t.unit,
    t.quantity,
    t.convertrate9,
    t.quantity9,
    t.isactive,
    t.createdby,
    t.createdat,
    t.modifiedby,
    t.modifiedat,
    t."timestamp",
    t.rowid_sourcedoc,
    t.itemserialno,
    t.itemid,
    t.builtinorder_detail,
    item.code AS itemcode,
    item.name AS itemname,
    ipart.code AS partitemcode,
    ipart.name AS partitemname
   FROM b30bizdocdetailpartsummary t
     LEFT JOIN b20item item ON item.id = t.itemid
     LEFT JOIN b20item ipart ON ipart.id = t.partitemid;