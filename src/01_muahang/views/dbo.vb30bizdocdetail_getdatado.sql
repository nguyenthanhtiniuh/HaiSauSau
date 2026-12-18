-- Uncomment the DROP to remove columns or change their names, order or types. DROP removes the GRANTs on the view.
-- DROP VIEW IF EXISTS dbo.vb30bizdocdetail_getdatado;

CREATE OR REPLACE VIEW dbo.vb30bizdocdetail_getdatado AS
 SELECT doc.id,
    doc.branchcode,
    doc.doccode,
    doc.docstatus,
    doc.docno,
    doc.currencycode,
    doc.docdate,
    doc.description,
    doc.customerid,
    doc.employeeid,
    doc.deptid,
    doc.transtype,
    doc.isactive,
    detail.bizdocid,
    max(b0.rowid::text) AS rowid,
    max(detail.builtinorder) AS builtinorder,
    max(detail.builtinorder_detail) AS builtinorder_detail,
    max(detail.parentrowid::text) AS parentrowid,
    max(detail.rowid_part::text) AS rowid_part,
    max(detail.rowid_sourcedoc::text) AS rowid_sourcedoc,
    detail.itemid,
    max(detail.partitemid) AS partitemid,
    max(detail.itemserialno::text) AS itemserialno,
    max(i.unit::text) AS unit,
    sum(detail.quantity9) AS quantity9,
    max(detail.convertrate9) AS convertrate9,
    sum(detail.quantity) AS quantity,
    max(b0.bizdocid_rc::text) AS bizdocid_rc,
    max(b0.bizdocid_po::text) AS bizdocid_po,
    max(b0.closeddate) AS closeddate,
    max(b0.ispromotionitem) AS ispromotionitem,
    b0.purchaseunitprice,
    b0.timediscount,
    b0.invoiceunitprice,
    max(b0.receiptdate_eo) AS receiptdate_eo,
    max(b0.discountrate_eo) AS discountrate_eo,
    max(b0.isspeakerbom) AS isspeakerbom,
    max(b0.speakerbomtype::text) AS speakerbomtype,
    max(b0.speakerbomid) AS speakerbomid,
    max(b0.speakerbomcode::text) AS speakerbomcode,
    sum(b0.amount9) AS amount9,
    sum(b0.originalamount) AS originalamount,
    sum(b0.amount) AS amount,
    max(b0.taxcode::text) AS taxcode,
    sum(b0.originalamount3) AS originalamount3,
    sum(b0.amount3) AS amount3,
    max(b0.remark::text) AS remark
   FROM b30bizdocdetailpartsummary detail
     JOIN b30bizdoc doc ON detail.bizdocid::text = doc.bizdocid::text
     JOIN b30bizdocdetail b0 ON detail.bizdocid::text = b0.bizdocid::text AND b0.builtinorder::text = detail.builtinorder_detail::text
     LEFT JOIN b20item i ON i.id = detail.itemid
  WHERE doc.isactive = true AND doc.doccode::text = 'DO'::text
  GROUP BY detail.bizdocid, detail.itemid, doc.id, doc.branchcode, doc.doccode, doc.docstatus, doc.docno, doc.currencycode, doc.docdate, doc.description, doc.customerid, doc.employeeid, doc.deptid, doc.transtype, doc.isactive, b0.purchaseunitprice, b0.timediscount, b0.invoiceunitprice;