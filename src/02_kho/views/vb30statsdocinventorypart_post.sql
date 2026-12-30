-- Uncomment the DROP to remove columns or change their names, order or types. DROP removes the GRANTs on the view.
-- DROP VIEW IF EXISTS dbo.vb30statsdocinventorypart_post;

-- Recreate the dependent view, with the same definition and column order as before this change.
CREATE OR REPLACE VIEW dbo.vb30statsdocinventorypart_post AS
 SELECT bd.id,
    t.parentid,
    t.isgroup,
    bd.branchcode,
    t.statsdocid,
    t.builtinorder,
    bd.doccode,
    bd.docdate,
    bd.docgroup,
    bd.docno,
    bd.employeeid,
    t.rowid_part,
    t.parentrowid,
    t.partitemid,
    t.description,
    t.unit,
    t.quantity9,
    t.convertrate9,
    t.quantity,
    t.originalunitcost,
    t.unitcost,
    t.itemserialno,
    t.locationid,
    t.warehouseid,
    t.receiptlocationid,
    t.receiptwarehouseid,
    t.mobileappserialno,
    t.mobileappprocessingtype,
    -- Thông tin phân hệ PO
    t.isactive,
    detail.bizdocid_rc,
    detail.bizdocid_do,
    detail.bizdocid_po,
    detail.rowid_po,
    detail.purchaseunitprice,
    detail.timediscount,
    detail.invoiceunitprice,
    detail.customerid,
    detail.statsdocid_si,
    detail.bizdocid_so,
    detail.bizdocid_bh,
    detail.bizdocid_rr
   FROM b30statsdocinventorypart t
     JOIN b30statsdocitem bd ON bd.statsdocid::text = t.statsdocid::text
     JOIN b00docstatus doc ON bd.docstatus = doc.docstatuskey
     LEFT JOIN LATERAL ( SELECT bd.bizdocid_rc,
            detail_1.bizdocid_do,
            detail_1.bizdocid_po,
            detail_1.rowid_po,
            detail_1.purchaseunitprice,
            detail_1.timediscount,
            detail_1.invoiceunitprice,
            detail_1.customerid,
            detail_1.statsdocid_si,
            detail_1.bizdocid_so,
            detail_1.bizdocid_rr,
            detail_1.bizdocid_bh
           FROM b30statsdocinventory detail_1
          WHERE detail_1.id = t.parentid
          ORDER BY detail_1.id
         LIMIT 1) detail ON true
  WHERE bd.isactive = true AND t.isactive = true AND doc.postsl = 1;