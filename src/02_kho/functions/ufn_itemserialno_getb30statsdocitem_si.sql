
 
CREATE OR REPLACE FUNCTION dbo.ufn_itemserialno_getb30statsdocitem_si(p_itemserialno character varying DEFAULT NULL::character varying
,p_branchcode character varying DEFAULT 'A01'::character varying,p_docdate date DEFAULT NULL::date,p_customerid integer DEFAULT NULL::integer)
RETURNS TABLE (statsdocid_si character varying,locationid integer,originalunitcost_std numeric,discountrate numeric,originalunitcost_aftdisc numeric
        ,originalunitcost_case numeric,originalunitcost_qty numeric,originalunitcost_vou numeric,originalunitcost numeric
        ,originalunitcost_qt numeric,originalamount9 numeric,bizdocid_bh character varying,bizdocid_so character varying
       )
LANGUAGE plpgsql AS $function$
    BEGIN
        RETURN QUERY
        WITH src AS (SELECT v.docdate,v.StatsDocId,v.LocationId,v.OriginalUnitCost_Std,v.DiscountRate,v.OriginalUnitCost_AftDisc
             ,v.OriginalUnitCost_Case,v.OriginalUnitCost_Qty,v.OriginalUnitCost_Vou,v.OriginalUnitCost,v.OriginalUnitCost_QT
             ,v.OriginalAmount9,v.BizDocId_BH,v.BizDocId_SO FROM dbo.vb30statsdocinventory v WHERE v.itemserialno = p_itemserialno AND v.doccode = 'SI' AND v.isactive = TRUE AND v.branchcode = p_branchcode AND v.docdate = p_docdate AND v.customerid = p_customerid UNION ALL SELECT p.docdate
             ,p.StatsDocId,p.LocationId,d.OriginalUnitCost_Std,d.DiscountRate,d.OriginalUnitCost_AftDisc,d.OriginalUnitCost_Case
             ,d.OriginalUnitCost_Qty,d.OriginalUnitCost_Vou,d.OriginalUnitCost,d.OriginalUnitCost_QT,d.OriginalAmount9,d.BizDocId_BH
             ,d.BizDocId_SO FROM dbo.vb30statsdocinventorypart p JOIN dbo.b30statsdocinventory d ON d.id = p.parentid WHERE p.itemserialno = p_itemserialno AND p.doccode = 'SI' AND p.isactive = TRUE AND p.branchcode = p_branchcode AND p.docdate = p_docdate AND d.customerid = p_customerid)
        SELECT src.statsdocid
               ,src.locationid
               ,src.originalunitcost_std
               ,src.discountrate
               ,src.originalunitcost_aftdisc
               ,src.originalunitcost_case
               ,src.originalunitcost_qty
               ,src.originalunitcost_vou
               ,src.originalunitcost
               ,src.originalunitcost_qt
               ,src.originalamount9
               ,src.bizdocid_bh
               ,src.bizdocid_so
        FROM src
        ORDER BY src.docdate DESC
                 ,src.statsdocid DESC
        LIMIT 1;
    END;
$function$;

SELECT *
FROM dbo.ufn_ItemSerialNo_GetB30StatsDocItem_SI(p_itemserialno := '277441',p_docdate := '2026-12-30',p_branchcode := 'A01'
     ,p_customerid := '31601')
