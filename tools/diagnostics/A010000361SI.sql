-- SELECT *
-- FROM dbo.b30statsdocitem ct
-- WHERE ct.docno = 'SN2612-0046';

SELECT detail_1.bizdocid_rc
       ,detail_1.bizdocid_do
       ,detail_1.bizdocid_po
       ,detail_1.rowid_po
       ,detail_1.purchaseunitprice
       ,detail_1.timediscount
       ,detail_1.invoiceunitprice
       ,detail_1.customerid
       ,detail_1.statsdocid_si
       ,detail_1.bizdocid_so
       ,detail_1.bizdocid_rr
       ,detail_1.bizdocid_bh
FROM B30StatsDocInventory detail_1
WHERE detail_1.statsdocid = 'A010000361SI';

SELECT *
FROM dbo.vb30statsdocinventorypart_post sc
WHERE sc.statsdocid = 'A010000361SI';

-- COMMIT;
-- CALL usp_b30statsdocitem_repost(p_startdate := '2026-01-01',p_enddate := '2026-12-31',p_fiscalyear := '2026',p_langid := 1
--          ,p_nuserid := 1,p_branchcode := 'A01');

SELECT *
FROM dbo.b30statsstockledger sc
WHERE sc.statsdocid = 'A010000361SI';
