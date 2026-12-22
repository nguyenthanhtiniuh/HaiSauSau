-- Uncomment the DROP to remove columns or change their names, order or types. DROP removes the GRANTs on the view.
-- DROP VIEW IF EXISTS dbo.vb30statsdocitem_edit;

CREATE OR REPLACE VIEW dbo.vb30statsdocitem_edit AS
SELECT ct.id
       ,ct.branchcode
       ,ct.fiscalyear
       ,ct.statsdocid
       ,ct.docgroup
       ,ct.doccode
       ,ct.ma_nvu
       ,ct.docdate
       ,ct.docno
       ,ct.currencycode
       ,ct.exchangerate
       ,ct.exchangeratetype
       ,dmtte.exchangerateoperator
       ,dmtte.decimalround
       ,dmtte.id AS id_currency
       ,dmtte.moneydiffvalue
       ,dmtte.vatdiffvalue
       ,dmtte.moneydiffvalue AS moneydiffvalue0
       ,dmtte.vatdiffvalue AS vatdiffvalue0
       ,ct.person
       ,ct.address
       ,ct.transcode
       ,ct.customerid
       ,ct.deptid
       ,ct.factoryid
       ,ct.machineid
       ,ct.statsdocid_wo
       ,ct.workprocessid
       ,ct.employeeid
       ,ct.employeeid2
       ,ct.employeeid3
       ,ct.warehouseid
       ,ct.receiptwarehouseid
       ,ct.driver
       ,ct.vehicleid
       ,ct.shiftid
       ,ct.totalquantity
       ,ct.description
       ,ct.modifiedby AS userid
       ,dmct.transtypecode
       ,dmct.id AS id_dmct
       ,COALESCE(dmct.doccodenumbering,ct.doccode) AS doccodenumbering
       ,dmct.autonumbering
       ,dmct.usingstatsdocid_wo
       ,dmct.usingdeptid
       ,dmct.usingemployeeid
       ,dmct.usingwarehouseid
       ,dmct.usingworkprocessid
       ,dmct.usingcheckinvwhennotenough
       ,dmct.usingproductionprocessid
       ,dmct.usingbizdocid_so
       ,dmct.usingshiftid
       ,dmct.usingproductionlineid
       ,dmct.usingreceiptwarehouseid
       ,dmct.usingfactoryid
       ,dmct.usingmachineid
       ,doc.postgl
       ,doc.postsl
       ,doc.lock
       ,doc.lock AS originallockstatus
       ,doc.iscancelled
       ,ct.documentviewstyle
       ,ct.docstatus
       ,ct.posted
       ,ct.loai_ps
       ,ct.ws_id0
       ,ct.rowid_docprocess
       ,ct.docprocessid
       ,ct.receiptstatsdocid_wo
       ,ct.productionprocessid
       ,ct.productionlineid
       ,ct.itemid0
       ,ct.managerid
       ,ct.starttime
       ,ct.endtime
       ,ct.isactive
       ,ct.createdby
       ,ct.createdat
       ,ct.modifiedby
       ,ct.modifiedat
       ,ct."timestamp"
       ,ct.isdraftdata
       ,ct.approvalstatus
       ,ct.isdraftdata AS isdraftdata0
       ,ct.outsourceddriver
       ,ct.outsourcedvehicle
       ,ct.totaloriginalamount0
       ,ct.totaloriginalamount3
       ,ct.totaloriginalamount
       ,ct.totalamount0
       ,ct.totalamount3
       ,ct.totalamount
       ,ct.discountrate
       ,ct.discountamount
       ,ct.originaldiscountamount
       ,ct.mobileappcompleted
       ,ct.mobileappuser
       ,ct.transfertype
       /*po*/
       ,ct.bizdocid_rc
       ,ct.bizdocid_do
       /*so*/
       ,ct.bizdocid_so
       ,ct.bizdocid_bh
       ,ct.bizdocid_to
       ,ct.bizdocid_rr
FROM b30statsdocitem ct
LEFT JOIN b20currency dmtte ON ct.currencycode::bpchar = dmtte.code
LEFT JOIN b00docstatus doc ON ct.docstatus = doc.docstatuskey
LEFT JOIN b00dmct dmct ON ct.doccode::text = dmct.ma_ct::text;
