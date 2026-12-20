-- Uncomment the DROP to remove columns or change their names, order or types. DROP removes the GRANTs on the view.
-- DROP VIEW IF EXISTS dbo.vb30bizdochdr_lookup;

CREATE OR REPLACE VIEW dbo.vb30bizdochdr_lookup AS
 SELECT DISTINCT ON (bizdoc.bizdocid) bizdoc.id,
    bizdoc.branchcode,
    bizdoc.isgroup,
    bizdoc.bizdocid,
    bizdoc.doccode,
    bizdoc.docno,
    bizdoc.docdate,
    bizdoc.currencycode,
    bizdoc.customerid,
    cus.code AS customercode,
    bizdoc.employeeid,
    empl.code AS employeecode,
    bizdoc.transcode,
    (((rtrim(bizdoc.docno::text) || ' - '::text) || bizdoc.description::text))::character varying(84) AS docinfo,
    bizdoc.effectivedate,
    bizdoc.finisheddate,
    bizdoc.handoverdate,
    bizdoc.conditionpayment,
    bizdoc.conditionwarranty,
    bizdoc.conditionother,
    bizdoc.duedate,
    bizdoc.docstatus,
    doc.postgl,
    doc.lock,
    doc.postsl,
    doc.iscancelled,
    bizdoc.isactive,
    bizdoc.parentbizdocid,
    bizdoc.closed,
    bizdoc.address,
    bizdoc.description,
    bizdoc.ordertypeid,
    bizdoc.rowid_docprocess,
    bizdoc.docprocessid,
    bizdoc.transtype,
    bizdoc.beneficiarycustomerid,
        CASE
            WHEN bizdoc.duedate >= 0 THEN bizdoc.duedate::double precision * '1 day'::interval + bizdoc.docdate
            ELSE NULL::date::timestamp without time zone
        END AS duedate_tt,
    bizdoc.driver,
    bizdoc.vehicleid,
    vhc.code AS vehiclecode,
    dt.itemserialno,
    dt.warehouseid,
    wh.code AS warehousecode,
    wh.name AS warehousename,
    dt.receiptwarehouseid,
    rw.code AS receiptwarehousecode,
    rw.name AS receiptwarehousename,
    dt.locationid,
    d.code AS locationcode,
    d.name AS locationname,
    dt.receiptlocationid,
    rd.code AS receiptlocationcode,
    rd.name AS receiptlocationname,
    dt.bizdocid_so,
    so.docno AS docno_so,
    dt.bizdocid_bh,
    bh.docno AS docno_bh,
    dt.statsdocid_si,
    si.docno AS docno_si,
    dt.bizdocid_nr,
    nr.docno AS docno_nr,
    dt.statsdocid_rs,
    rs.docno AS docno_rs,
    dt.bizdocid_po,
    po.docno AS docno_po,
    dt.bizdocid_rc,
    rc.docno AS docno_rc,
    dt.bizdocid_do,
    d0.docno AS docno_do,
    dt.statsdocid_sn,
    sn.docno AS docno_sn,
    dt.bizdocid_rr,
    rr.docno AS docno_rr,
    dt.bizdocid_to,
    t0.docno AS docno_to
   FROM b30bizdoc bizdoc
     LEFT JOIN b30bizdocdetail dt ON bizdoc.bizdocid::text = dt.bizdocid::text
     LEFT JOIN b00docstatus doc ON bizdoc.docstatus = doc.docstatuskey
     LEFT JOIN b20employee empl ON bizdoc.employeeid = empl.id
     LEFT JOIN b20customer cus ON bizdoc.customerid = cus.id
     LEFT JOIN b20location d ON dt.locationid = d.id
     LEFT JOIN b20location rd ON rd.id = dt.receiptlocationid
     LEFT JOIN b20warehouse wh ON dt.warehouseid = wh.id
     LEFT JOIN b20warehouse rw ON rw.id = dt.receiptwarehouseid
     LEFT JOIN b20vehicle vhc ON bizdoc.vehicleid = vhc.id
     LEFT JOIN b30bizdocso so ON dt.bizdocid_so::text = so.bizdocid::text
     LEFT JOIN b30bizdoc bh ON dt.bizdocid_bh::text = bh.bizdocid::text
     LEFT JOIN b30statsdocitem si ON dt.statsdocid_si::text = si.statsdocid::text
     LEFT JOIN b30bizdoc nr ON dt.bizdocid_nr::text = nr.bizdocid::text
     LEFT JOIN b30statsdocitem rs ON dt.statsdocid_rs::text = rs.statsdocid::text
     LEFT JOIN b30bizdocpo po ON dt.bizdocid_po::text = po.bizdocid::text
     LEFT JOIN b30bizdoc rc ON dt.bizdocid_rc::text = rc.bizdocid::text
     LEFT JOIN b30bizdoc d0 ON dt.bizdocid_do::text = d0.bizdocid::text
     LEFT JOIN b30statsdocitem sn ON dt.statsdocid_sn::text = sn.statsdocid::text
     LEFT JOIN b30bizdoc rr ON dt.bizdocid_rr::text = rr.bizdocid::text
     LEFT JOIN b30bizdoc t0 ON dt.bizdocid_to::text = t0.bizdocid::text;
