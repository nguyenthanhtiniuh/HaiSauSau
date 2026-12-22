-- Uncomment the DROP to remove columns or change their names, order or types. DROP removes the GRANTs on the view.
-- DROP VIEW IF EXISTS dbo.vb30bizdocdetailpartsummary_getdata;

DROP VIEW dbo.vb30bizdocdetailpartsummary_getdata;
-- Thông tin lấy từ chi tiết Thông báo hàng về
-- Thông tin lấy từ chi tiết Phiếu bán hàng
CREATE OR REPLACE VIEW dbo.vb30bizdocdetailpartsummary_getdata AS
 SELECT
    -- Thông tin lưới Tổng hợp serail
    t.id,
    t.parentid,
    t.isgroup,
    t.bizdocid,
    t.builtinorder,
    t.parentrowid,
    t.rowid_part,
    t.description,
    t.unit,
    t.quantity,
    t.convertrate9,
    t.quantity9,
    t.rowid_sourcedoc,
    -- Mã bộ, Mã tv
    t.itemserialno,
    t.itemid,
    item.itemtype,
    item.code AS itemcode,
    item.name AS itemname,
    -- Mã part
    t.builtinorder_detail,
    t.partitemid,
    t.warehouseid,
    t.locationid,
    ipart.code AS partitemcode,
    -- Thông tin đầu phiếu
    ipart.name AS partitemname,
    biz.doccode,
    biz.docno,
    biz.docdate,
    biz.docstatus,
    biz.customerid,
    biz.employeeid,
    biz.deptid,
    biz.branchcode,
    biz.currencycode,
    -- po
    biz.isactive,
    detail.bizdocid_po,
    detail.rowid_po,
    detail.purchaseunitprice,
    detail.timediscount,
    detail.invoiceunitprice,
    detail.bizdocid_rc,
    -- so
    detail.bizdocid_do,
    detail.bizdocid_so,
    detail.bizdocid_bh,
    detail.statsdocid_si
   FROM b30bizdocdetailpartsummary t
     JOIN b30bizdoc biz ON t.bizdocid::text = biz.bizdocid::text
     LEFT JOIN LATERAL ( SELECT detail_1.customerid,
            detail_1.bizdocid_po,
            detail_1.rowid_po,
            detail_1.purchaseunitprice,
            detail_1.timediscount,
            detail_1.invoiceunitprice,
            detail_1.bizdocid_rc,
            detail_1.bizdocid_do,
            detail_1.bizdocid_so,
            detail_1.bizdocid_bh,
            detail_1.statsdocid_si
           FROM b30bizdocdetail detail_1
          WHERE detail_1.itemid = t.itemid AND detail_1.builtinorder = t.builtinorder_detail AND detail_1.bizdocid::text = t.bizdocid::text
         LIMIT 1) detail ON true
     LEFT JOIN b20item item ON item.id = t.itemid
     LEFT JOIN b20item ipart ON ipart.id = t.partitemid
  WHERE biz.isactive = true;