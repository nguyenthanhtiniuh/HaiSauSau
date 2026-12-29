-- Uncomment the DROP to remove columns or change their names, order or types. DROP removes the GRANTs on the view.
-- DROP VIEW IF EXISTS dbo.vb30statsdocinventorypart_post;
/*
bizdocid_rc varchar(16),
bizdocid_do varchar(16),
bizdocid_po varchar(16),
itemserialno varchar(48),
purchaseunitprice numeric(18,5), 
timediscount numeric(18,5),
invoiceunitprice numeric(18,5)
*/
-- -DROP VIEW vb30statsdocinventorypart_Post;
CREATE OR REPLACE VIEW dbo.vb30statsdocinventorypart_post AS
SELECT t.id
       ,t.parentid
       ,t.isgroup
       ,t.branchcode
       ,t.statsdocid
       ,t.builtinorder
       ,t.doccode
       ,t.docdate
       ,t.docgroup
       ,bd.docno
       ,t.rowid_part
       ,t.parentrowid
       ,t.partitemid
       ,t.description
       ,t.unit
       ,t.quantity9
       ,t.convertrate9
       ,t.quantity
       ,t.originalunitcost
       ,t.unitcost
       ,t.itemserialno
       ,t.locationid
       ,t.warehouseid
       ,t.receiptlocationid
       ,t.receiptwarehouseid
       ,t.mobileappserialno
       ,t.mobileappprocessingtype
       ,t.isactive /*Thông tin phân hệ PO*/
       ,detail.bizdocid_rc
       ,detail.bizdocid_do
       ,detail.bizdocid_po
       ,detail.rowid_po
       ,detail.purchaseunitprice
       ,detail.timediscount
       ,detail.invoiceunitprice
       ,detail.customerid
       ,detail.statsdocid_si
       ,detail.BizDocId_SO
       ,detail.bizdocid_bh
       ,detail.BizDocId_RR
FROM b30statsdocinventorypart t
INNER JOIN B30StatsDocItem bd ON bd.statsdocid = t.statsdocid
INNER JOIN dbo.b00docstatus doc ON bd.docstatus = doc.docstatuskey
LEFT OUTER
JOIN LATERAL (SELECT bizdocid_rc,detail.bizdocid_do,bizdocid_po,rowid_po,purchaseunitprice,timediscount,invoiceunitprice,detail.customerid
     ,detail.statsdocid_si,BizDocId_SO,BizDocId_RR,bizdocid_bh FROM dbo.vB30StatsStockLedger_Post detail WHERE detail.id = t.parentid ORDER BY detail.id LIMIT 1) detail ON TRUE
WHERE bd.isactive = TRUE
  AND t.isactive = TRUE
  AND doc.postsl = 1;
