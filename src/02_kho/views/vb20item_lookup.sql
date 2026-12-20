-- Uncomment the DROP to remove columns or change their names, order or types. DROP removes the GRANTs on the view.
-- DROP VIEW IF EXISTS dbo.vb20item_lookup;

-- 3. vb20item_lookup
CREATE OR REPLACE VIEW dbo.vb20item_lookup AS
 SELECT item.id,
    item.parentid,
    item.isgroup,
    item.branchcode,
    item.code,
    item.name,
    info.name2,
    item.unit,
    info.excisetaxid,
    info.envtaxid,
    info.envtaxrate,
    info.salestaxcode,
    item.itemtype,
    item.itemgroupid,
    itemgroup.code AS itemgroupcode,
    itemgroup.itemaccount,
    itemgroup.cogsaccount,
    itemgroup.salesaccount,
    itemgroup.salesreturnaccount,
    itemgroup.salesdiscountaccount,
    itemgroup.itemaccount1,
    itemgroup.cogsaccount1,
    itemgroup.salesaccount1,
    itemgroup.salesreturnaccount1,
    itemgroup.salesdiscountaccount1,
    itemgroup.itemaccount2,
    itemgroup.cogsaccount2,
    itemgroup.salesaccount2,
    itemgroup.salesreturnaccount2,
    itemgroup.salesdiscountaccount2,
    itemgroup.itemaccount3,
    itemgroup.cogsaccount3,
    itemgroup.salesaccount3,
    itemgroup.salesreturnaccount3,
    itemgroup.salesdiscountaccount3,
    item.itemcatgid,
    info.productid,
        CASE
            WHEN item.isgroup = true THEN 0
            WHEN item.itemtype = 3 THEN 2
            ELSE 1
        END AS itemgroup,
    info.weight,
    info.length,
    info.width,
    info.height,
    info.isitemwithserialno,
    info.isitemwithinstall,
    info.isitemwithtransport,
    info.isitemwithscale,
    info.isitemwithlocation,
    info.isitemwithlot,
    info.isitemwithcolor,
    info.isitemwithsize,
    info.isitemwithquality,
    info.shelflife,
    info.manufacturerid,
    item.shortcode,
    info.productitemid,
    info.isuniform,
    info.itempurchasepricetypeid,
    item.barcode,
    item.isactive,
    '-1'::integer * item.id AS id0,
    (item.code::text || ' - '::text) || item.name::text AS iteminfo,
    item.qcitemgroupid,
    info.productclassid1,
    info.productclassid2,
    info.productclassid3,
    info.spec,
    item.itemclasspurchaseid,
    itemclass.name AS itemclasspurchasename,
        CASE
            WHEN item.einvoicename::text = ''::text THEN item.name
            ELSE item.einvoicename
        END AS einvoicename,
        CASE
            WHEN COALESCE(item.shortname, ''::character varying)::text <> ''::text THEN item.shortname
            ELSE item.name
        END AS displayname,
    info.purchasingtaxcode,
    classify.name AS itemtypename,
    item.isitemwithserialno_wh
   FROM b20item item
     LEFT JOIN b20iteminfo info ON info.itemid = item.id
     LEFT JOIN b20itemgroup itemgroup ON item.itemgroupid = itemgroup.id
     LEFT JOIN b20class classify ON item.itemtype::character varying(24)::text = classify.code::text AND classify.parentcode::text = 'DMVT_Loai_Vt'::text
     LEFT JOIN b20itemclasspurchase itemclass ON itemclass.id = item.itemclasspurchaseid;