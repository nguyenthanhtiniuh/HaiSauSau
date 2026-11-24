-- Uncomment the DROP to remove columns or change their names, order or types. DROP removes the GRANTs on the view.
-- DROP VIEW IF EXISTS dbo.vb30bizdocdetail_explore;

CREATE OR REPLACE VIEW dbo.vb30bizdocdetail_explore_other AS
SELECT a.id
       ,0::boolean AS isgroup
       ,'-1'::integer AS parentid
       ,a.bizdocid
       ,a.builtinorder
       ,a.itemid
       ,a.unit
       ,a.spec
       ,ct.doccode
       ,ct.docdate
       ,ct.docno
       ,a.requestdate
       ,a.rowid
       ,a.customerid
       ,a.parentrowid
       ,cus.name AS customername
       ,a.description
       ,a.costcentreid
       ,a.quantity
       ,a.quantity9
       ,a.convertrate9
       ,a.equivalentquantity
       ,a.transferedquantity
       ,a.unitcost
       ,a.originalunitcost
       ,a.originalamount
       ,a.amount
       ,a.originalamount3
       ,a.amount3
       ,a.originalamount9
       ,a.amount9
       ,item.code AS itemcode
       ,CASE WHEN COALESCE(a.description,''::character varying)::text <> ''::text THEN
    a.description
ELSE
    item.name
END AS itemname
       ,item.name AS name_item
       ,item.unit AS unit_item
       ,info.spec AS spec_item
       ,item.itemtype AS originalitemtype
       ,item.itemtype
       ,item.itemgroupid
       ,a.estimatedtimedelivery
       ,a.taxcode
       ,tax.rate AS taxrate
       ,tax.type AS taxtype
       ,tax.priceincludetax
       ,a.estimatedcompletiondesign
       ,a.estimatedconfirmdesign
       ,a.estimatedquotationdate
       ,a.remark
       ,a.isgiftitem
       ,a.warehouseid
       ,a.rowid_price
       ,a.originalunitcost AS unitprice_price
       ,a.statsdocid_wo
       ,a.mfgleadtime
       ,a.stt_hd
       ,a.stt_nm
       ,a.discountamount
       ,a.originaldiscountamount
       ,a.productid
       ,a.factoryid
       ,a.machineid
       ,a.purchaseemployeeid
       ,a.requiredquantity
       ,a.note
       ,a.isactive
       ,a.createdby
       ,a.createdat
       ,a.modifiedby
       ,a.modifiedat
       ,a."timestamp"
       ,a.atchdocno
       ,a.atchdocdate
       ,a.atchdocformno
       ,a.standardprice
       ,a.latestunitprice
       ,a.currentquantity
       ,a.priority
       ,a.statsdocid_pp
       ,a.crmtransid
       ,info.itempurchasepricetypeid
       ,a.bizdocid_pr
       ,a.quotetype
       ,a.coeff
       ,a.paidamount
       ,a.settlementamount
       ,a.bizdocid_ar
       ,a.rowid_atchpurchase
       ,a.bizdocid_lc
       ,a.ispromotionitem
       ,a.purchaseunitprice
       ,a.timediscount
       ,a.invoiceunitprice
       ,a.closeddate
       ,a.receiptdate_eo
       ,a.discountrate_eo
       ,a.isspeakerbom
       ,a.speakerbomtype
       ,a.speakerbomid
       ,a.speakerbomcode
       ,CASE a.speakerbomtype WHEN '1'::text THEN
    'Ghi nợ'::bpchar WHEN '2'::text THEN
        'Trả nợ'::bpchar
    ELSE
        ''::bpchar
    END AS speakerbomtypename
       ,a.unitcost_std
       ,a.originalunitcost_std
       ,a.discountrate
       ,a.unitcost_aftdisc
       ,a.originalunitcost_aftdisc
       ,a.unitcost_case
       ,a.originalunitcost_case
       ,a.unitcost_qty
       ,a.originalunitcost_qty
       ,a.unitcost_vou
       ,a.originalunitcost_vou
       ,a.unitcost_qt
       ,a.originalunitcost_qt
       ,wh.code AS warehousecode
       ,wh.allowissuewhennotenough
       ,wh.isitemwithlocation AS isitemwithlocation_wh
       ,COALESCE((info.isitemwithlocation * wh.isitemwithlocation)::integer,0) AS isitemwithlocation
       ,a.quantity AS remainphysquantity
       ,a.quantity9 AS remainphysquantity9
       ,info.weight
       ,info.isitemwithserialno
       ,info.isitemwithlocation AS isitemwithlocation_item
       ,info.isitemwithlot
       ,info.isitemwithcolor
       ,info.isitemwithsize
       ,info.isitemwithquality
       ,info._physicalinventory + COALESCE((info.isitemwithlocation * wh.isitemwithlocation)::integer,0) AS _physicalinventory
       ,a.bizdocid_so
       ,so.docno AS docno_so
       ,a.bizdocid_po
       ,po.docno AS docno_po
       ,a.bizdocid_rc
       ,rc.docno AS docno_rc
       ,a.bizdocid_do
       ,d0.docno AS docno_do
       ,a.statsdocid_sn
       ,sn.docno AS docno_sn
       ,a.bizdocid_rr
       ,rr.docno AS docno_rr
       ,ct.branchcode
    FROM b30bizdocdetail a
    LEFT JOIN b30bizdoc ct ON a.bizdocid::text = ct.bizdocid::text
    LEFT JOIN b20item item ON a.itemid = item.id
    LEFT JOIN b20tax tax ON a.taxcode::text = tax.code::text
    LEFT JOIN b20iteminfo info ON info.itemid = a.itemid
    LEFT JOIN b20warehouse wh ON a.warehouseid = wh.id
    LEFT JOIN b20customer cus ON cus.id = a.customerid
    LEFT JOIN b30bizdoc bh ON a.bizdocid_bh::text = bh.bizdocid::text
    LEFT JOIN b30bizdoc rc ON a.bizdocid_rc::text = rc.bizdocid::text
    LEFT JOIN b30bizdoc d0 ON a.bizdocid_do::text = d0.bizdocid::text
    LEFT JOIN b30bizdoc rr ON a.bizdocid_rr::text = rr.bizdocid::text
    LEFT JOIN b30bizdocso so ON a.bizdocid_so::text = so.bizdocid::text
    LEFT JOIN b30bizdocpo po ON a.bizdocid_po::text = po.bizdocid::text
    LEFT JOIN b30statsdocitem sn ON a.statsdocid_sn::text = sn.statsdocid::text;
