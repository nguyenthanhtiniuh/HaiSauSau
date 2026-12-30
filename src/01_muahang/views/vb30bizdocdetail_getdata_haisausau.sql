DROP VIEW
IF EXISTS vb30bizdocdetail_getdata_haisausau;

CREATE OR REPLACE VIEW dbo.vb30bizdocdetail_getdata_haisausau AS
SELECT ct.id
       ,ct.branchcode
       ,t.parentid
       ,t.isgroup
       ,t.bizdocid
       ,t.builtinorder
       ,ct.docdate
       ,ct.doccode
       ,t.requestdate
       ,t.rowid
       ,t.parentrowid
       ,t.itemid
       ,t.description
       ,t.unit
       ,t.spec
       ,t.estimatedtimedelivery
       ,t.quantity
       ,t.convertrate9
       ,t.quantity9
       ,t.originalunitcost
       ,t.unitcost
       ,t.originalamount9
       ,t.amount9
       ,t.originalamount
       ,t.amount
       ,t.taxcode
       ,t.originalamount3
       ,t.amount3
       ,t.rowid_price
       ,t.equivalentquantity
       ,t.transferedquantity
       ,t.estimatedcompletiondesign
       ,t.estimatedconfirmdesign
       ,t.estimatedquotationdate
       ,t.remark
       ,t.convertrate1
       ,t.convertrate2
       ,t.discountamount
       ,t.originaldiscountamount
       ,t.isgiftitem
       ,t.warehouseid
       ,t.bizdocid_so
       ,t.bizdocid_po
       ,t.statsdocid_wo
       ,t.stt_hd
       ,t.stt_nm
       ,t.rowid_qr
       ,t.mfgleadtime
       ,t.standardprice
       ,t.latestunitprice
       ,t.currentquantity
       ,t.priority
       ,t.customerid
       ,t.statsdocid_pp
       ,t.designeremployeeid
       ,t.purchaseemployeeid
       ,t.orderemployeeid
       ,t.employeeid
       ,t.factoryid
       ,t.productid
       ,t.machineid
       ,t.requiredquantity
       ,t.note
       ,t.crmtransid
       ,t.quotetype
       ,t.coeff

       ,t.jobid
       ,t.costcentreid
       ,t.bizdocid_pr
       ,t.paidamount
       ,t.settlementamount
       ,t.bizdocid_ar
       ,t.rowid_atchpurchase
       ,t.bizdocid_lc
       ,t.payerid
       ,t.rowid_sum
       ,t.parentrowid_qr
       ,t.quantitymin
       ,t.isselected
       ,t.closeddate
       ,t.ispromotionitem
       ,t.purchaseunitprice
       ,t.timediscount
       ,t.invoiceunitprice
       ,t.receiptdate_eo
       ,t.discountrate_eo
       ,t.isspeakerbom
       ,t.speakerbomtype
       ,t.speakerbomid
       ,t.speakerbomcode
       ,t.atchdocno
       ,t.atchdocdate
       ,t.atchdocformno
       ,t.bizdocid_rr
       ,t.bizdocid_do
       ,t.statsdocid_sn
       ,t.unitcost_std
       ,t.originalunitcost_std
       ,t.discountrate
       ,t.unitcost_aftdisc
       ,t.originalunitcost_aftdisc
       ,t.unitcost_case
       ,t.originalunitcost_case
       ,t.unitcost_qty
       ,t.originalunitcost_qty
       ,t.unitcost_vou
       ,t.originalunitcost_vou
       ,t.unitcost_qt
       ,t.originalunitcost_qt
       ,t.bizdocid_bh
       ,t.bizdocid_rc
       ,t.rowid_po
       ,t.rowid_so
       ,t.statsdocid_rs
       ,t.quantityactual
       ,t.discountrate_wr
       ,t.statsdocid_si
       ,t.itemserialno
       ,t.locationid
       ,t.warrantylocation
       ,t.bizdocid_nr
       ,t.receiptwarehouseid
       ,t.receiptlocationid
       ,t.scannedissuequantity
       ,t.scannedreceiptquantity
       ,t.bizdocid_to
       ,t.status
       ,t.rowid_hd
       ,i.code AS itemcode
       ,i.name AS itemname
       ,c.code AS customercode
       ,c.name AS customername
       ,e.code AS employeecode
       ,e.name AS employeename
       ,ct.isactive
FROM dbo.b30bizdocdetail t
LEFT JOIN b30bizdoc ct ON t.bizdocid::text = ct.bizdocid::text
LEFT JOIN dbo.b20item i ON i.id = t.itemid
LEFT JOIN dbo.b20customer c ON c.id = t.customerid
LEFT JOIN dbo.b20employee e ON e.id = t.employeeid
UNION ALL
SELECT ct.id
       ,ct.branchcode
       ,a.parentid
       ,a.isgroup
       ,a.bizdocid
       ,a.builtinorder
       ,ct.docdate
       ,ct.doccode
       ,NULL AS requestdate
       ,a.rowid_part AS rowid
       ,a.parentrowid
       ,a.partitemid AS itemid
       ,a.description
       ,a.unit
       ,NULL AS spec
       ,NULL AS estimatedtimedelivery
       ,a.quantity
       ,a.convertrate9
       ,a.quantity9
       ,a.originalunitcost
       ,a.unitcost
       ,NULL AS originalamount9
       ,NULL AS amount9
       ,NULL AS originalamount
       ,NULL AS amount
       ,NULL AS taxcode
       ,NULL AS originalamount3
       ,NULL AS amount3
       ,NULL AS rowid_price
       ,NULL AS equivalentquantity
       ,NULL AS transferedquantity
       ,NULL AS estimatedcompletiondesign
       ,NULL AS estimatedconfirmdesign
       ,NULL AS estimatedquotationdate
       ,NULL AS remark
       ,NULL AS convertrate1
       ,NULL AS convertrate2
       ,NULL AS discountamount
       ,NULL AS originaldiscountamount
       ,NULL AS isgiftitem
       ,a.warehouseid
       ,detail.bizdocid_so
       ,detail.bizdocid_po
       ,NULL AS statsdocid_wo
       ,NULL AS stt_hd
       ,NULL AS stt_nm
       ,NULL AS rowid_qr
       ,NULL AS mfgleadtime
       ,NULL AS standardprice
       ,NULL AS latestunitprice
       ,NULL AS currentquantity
       ,NULL AS priority
       ,NULL AS customerid
       ,NULL AS statsdocid_pp
       ,NULL AS designeremployeeid
       ,NULL AS purchaseemployeeid
       ,NULL AS orderemployeeid
       ,NULL AS employeeid
       ,NULL AS factoryid
       ,NULL AS productid
       ,NULL AS machineid
       ,NULL AS requiredquantity
       ,NULL AS note
       ,NULL AS crmtransid
       ,NULL AS quotetype
       ,NULL AS coeff

       ,NULL AS jobid
       ,NULL AS costcentreid
       ,NULL AS bizdocid_pr
       ,NULL AS paidamount
       ,NULL AS settlementamount
       ,NULL AS bizdocid_ar
       ,NULL AS rowid_atchpurchase
       ,NULL AS bizdocid_lc
       ,NULL AS payerid
       ,NULL AS rowid_sum
       ,NULL AS parentrowid_qr
       ,NULL AS quantitymin
       ,NULL AS isselected
       ,NULL AS closeddate
       ,NULL AS ispromotionitem
       ,NULL AS purchaseunitprice
       ,NULL AS timediscount
       ,NULL AS invoiceunitprice
       ,NULL AS receiptdate_eo
       ,NULL AS discountrate_eo
       ,NULL AS isspeakerbom
       ,NULL AS speakerbomtype
       ,NULL AS speakerbomid
       ,NULL AS speakerbomcode
       ,NULL AS atchdocno
       ,NULL AS atchdocdate
       ,NULL AS atchdocformno
       ,detail.bizdocid_rr
       ,detail.bizdocid_do
       ,detail.statsdocid_sn
       ,NULL AS unitcost_std
       ,NULL AS originalunitcost_std
       ,NULL AS discountrate
       ,NULL AS unitcost_aftdisc
       ,NULL AS originalunitcost_aftdisc
       ,NULL AS unitcost_case
       ,NULL AS originalunitcost_case
       ,NULL AS unitcost_qty
       ,NULL AS originalunitcost_qty
       ,NULL AS unitcost_vou
       ,NULL AS originalunitcost_vou
       ,NULL AS unitcost_qt
       ,NULL AS originalunitcost_qt
       ,detail.bizdocid_bh
       ,detail.bizdocid_rc
       ,detail.rowid_po
       ,detail.rowid_so
       ,detail.statsdocid_rs
       ,NULL AS quantityactual
       ,NULL AS discountrate_wr
       ,NULL AS statsdocid_si
       ,a.itemserialno
       ,a.locationid
       ,NULL AS warrantylocation
       ,detail.bizdocid_nr
       ,a.receiptwarehouseid
       ,a.receiptlocationid
       ,NULL AS scannedissuequantity
       ,NULL AS scannedreceiptquantity
       ,detail.bizdocid_to
       ,NULL AS status
       ,NULL AS rowid_hd
       ,i.code AS itemcode
       ,i.name AS itemname
       ,NULL AS customercode
       ,NULL AS customername
       ,NULL AS employeecode
       ,NULL AS employeename
       ,ct.isactive
FROM dbo.b30bizdocdetailpart a
JOIN b30bizdocdetail detail ON a.parentid::text = detail.id::text AND a.bizdocid = detail.bizdocid
LEFT JOIN b30bizdoc ct ON a.bizdocid::text = ct.bizdocid::text
LEFT JOIN dbo.b20item i ON i.id = a.partitemid;

SELECT *
FROM vb30bizdocdetail_getdata_haisausau
