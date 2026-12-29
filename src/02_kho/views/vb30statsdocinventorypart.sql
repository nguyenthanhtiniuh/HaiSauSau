-- Uncomment the DROP to remove columns or change their names, order or types. DROP removes the GRANTs on the view.
-- DROP VIEW IF EXISTS dbo.vb30statsdocinventorypart;

CREATE OR REPLACE VIEW dbo.vb30statsdocinventorypart AS
 SELECT a.id,
    a.parentid,
    a.isgroup,
    a.branchcode,
    a.statsdocid,
    a.builtinorder,
    a.doccode,
    a.docdate,
    a.docgroup,
    ct.docno,
    a.rowid_part,
    a.parentrowid,
    detail.itemid,
    detail.builtinorder AS builtinorder_detail,
    item.code AS itemcode,
    a.partitemid,
    partitem.code AS partitemcode,
    partitem.name AS partitemname,
    a.description,
    a.unit,
    a.quantity9,
    a.convertrate9,
    a.quantity,
    a.originalunitcost,
    a.unitcost,
    a.itemserialno,
    a.warehouseid,
    wh.code AS warehousecode,
    wh.name AS warehousename,
    a.receiptwarehouseid,
    rw.code AS receiptwarehousecode,
    rw.name AS receiptwarehousename,
    a.locationid,
    d.code AS locationcode,
    d.name AS locationname,
    a.receiptlocationid,
    rd.code AS receiptlocationcode,
    rd.name AS receiptlocationname,
    i.isitemwithserialno,
    i.isitemwithlocation,
    a.mobileappserialno,
    a.mobileappprocessingtype,
    a.isactive,
    a.createdby,
    a.createdat,
    a.modifiedby,
    a.modifiedat,
    -- po
    detail.bizdocid_po,
    -- so
    detail.bizdocid_so
   FROM b30statsdocinventorypart a
     JOIN b30statsdocinventory detail ON a.parentid::text = detail.id::text
     LEFT JOIN b30statsdoc ct ON a.statsdocid::text = ct.statsdocid::text
     LEFT JOIN b20item item ON detail.itemid = item.id
     LEFT JOIN b20item partitem ON a.partitemid = partitem.id
     LEFT JOIN b20iteminfo i ON detail.itemid = i.itemid
     LEFT JOIN b20location d ON a.locationid = d.id
     LEFT JOIN b20location rd ON rd.id = a.receiptlocationid
     LEFT JOIN b20warehouse wh ON a.warehouseid = wh.id
     LEFT JOIN b20warehouse rw ON rw.id = a.receiptwarehouseid;