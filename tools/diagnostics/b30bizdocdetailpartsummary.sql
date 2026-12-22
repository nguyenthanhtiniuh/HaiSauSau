/*
bizdocid_do varchar(16),
bizdocid_rc varchar(16),
bizdocid_po varchar(16),
itemserialno varchar(48),

*/


SELECT bizdocid_rc, statsdocid_si, * FROM dbo.b30statsstockledger g WHERE g.statsdocid = 'A010000295SN';
SELECT bizdocid_rc, statsdocid_si,* FROM dbo.vB30StatsDocInventoryPart_Post g WHERE g.statsdocid = 'A010000295SN';