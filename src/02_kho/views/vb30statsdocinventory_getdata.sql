-- Uncomment the DROP to remove columns or change their names, order or types. DROP removes the GRANTs on the view.
DROP VIEW
IF EXISTS dbo.vb30statsdocinventory_getdata;

CREATE OR REPLACE VIEW dbo.vb30statsdocinventory_getdata AS
SELECT /*PARENT*/ ct.id
       ,ct.fiscalyear
       ,ct.statsdocid
       ,ct.branchcode
       ,ct.doccode
       ,ct.docstatus
       ,ct.docno
       ,ct.docdate
       ,ct.currencycode
       ,ct.description
       ,ct.customerid
       ,ct.employeeid
       ,ct.deptid
       ,ct.warehouseid
       ,ct.receiptwarehouseid
       ,ct.isactive /*DETAIL*/
       ,ct0.id AS id_detail
       ,ct0.rowid
       ,ct0.builtinorder
       ,ct0.description AS description0
       ,ct0.itemid
       ,ct0.itemserialno
       ,ct0.locationid
       ,ct0.unit
       ,ct0.ispromotionitem
       ,ct0.quantity
       ,ct0.quantity9
       ,ct0.convertrate9
       ,ct0.purchaseunitprice
       ,ct0.timediscount
       ,ct0.invoiceunitprice
       ,ct0.originalunitcost_std
       ,ct0.discountrate
       ,ct0.originalunitcost_aftdisc
       ,ct0.originalunitcost_case
       ,ct0.originalunitcost_qty
       ,ct0.originalunitcost_vou
       ,ct0.originalunitcost
       ,ct0.unitcost
       ,ct0.originalunitcost_qt
       ,ct0.originalamount
       ,ct0.amount
       ,ct0.originalamount9
       ,ct0.amount9
       ,ct0.originalamount3
       ,ct0.amount3
       ,ct0.taxcode

       ,/*PO infor*/ ct0.atchdocdate
       ,ct0.atchdocno
       ,ct0.atchdocformno
       ,ct0.receiptdate_eo
       ,ct0.discountrate_eo
       ,ct0.speakerbomid
       ,CASE WHEN ct0.speakerbomtype::text = '1'::text THEN
    'Ghi nợ'::character varying WHEN ct0.speakerbomtype::text = '2'::text THEN
        'Trả nợ'::character varying
    ELSE
        NULL::character varying
    END AS speakerbomtype
       ,ct0.speakerbomcode
       ,ct0.bizdocid_po
       ,ct0.rowid_po
       ,po.docno AS docno_po /*RC*/
       ,ct0.bizdocid_rc
       ,rc.docno AS docno_rc /*DO*/
       ,ct0.bizdocid_do
       ,d0.docno AS docno_do /*SN*/
       ,ct0.statsdocid_sn
       ,sn.docno AS docno_sn /*RR*/
       ,ct0.bizdocid_rr
       ,rr.docno AS docno_rr /*SO infor*/
       ,ct0.bizdocid_so
       ,ct0.rowid_so
       ,so.docno AS docno_so /*BH*/
       ,ct0.bizdocid_bh
       ,bh.docno AS docno_bh /*SI*/
       ,ct0.statsdocid_si
       ,si.docno AS docno_si /*NR*/
       ,ct0.bizdocid_nr
       ,nr.docno AS docno_nr /*RS*/
       ,ct0.statsdocid_rs
       ,rs.docno AS docno_rs
       ,d0.vehicleid
       ,vhc.code AS vehiclecode
       ,ct.posted
    FROM b30statsdocinventory ct0
    JOIN b30statsdocitem ct ON ct0.statsdocid::text = ct.statsdocid::text
    LEFT JOIN b30bizdocso so ON ct0.bizdocid_so::text = so.bizdocid::text
    LEFT JOIN b30bizdoc bh ON ct0.bizdocid_bh::text = bh.bizdocid::text
    LEFT JOIN b30statsdocitem si ON ct0.statsdocid_si::text = si.statsdocid::text
    LEFT JOIN b30bizdoc nr ON ct0.bizdocid_nr::text = nr.bizdocid::text
    LEFT JOIN b30statsdocitem rs ON ct0.statsdocid_rs::text = rs.statsdocid::text
    LEFT JOIN b30bizdocpo po ON ct0.bizdocid_po::text = po.bizdocid::text
    LEFT JOIN b30bizdoc rc ON ct0.bizdocid_rc::text = rc.bizdocid::text
    LEFT JOIN b30bizdoc d0 ON ct0.bizdocid_do::text = d0.bizdocid::text
    LEFT JOIN b20vehicle vhc ON d0.vehicleid = vhc.id
    LEFT JOIN b30statsdocitem sn ON ct0.statsdocid_sn::text = sn.statsdocid::text
    LEFT JOIN b30bizdoc rr ON ct0.bizdocid_rr::text = rr.bizdocid::text
    WHERE (ct.docstatus = 4 AND ct.isactive = TRUE AND ct0.isactive = TRUE);
