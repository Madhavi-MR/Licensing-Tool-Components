  CREATE OR REPLACE FORCE EDITIONABLE VIEW "SLT_DAILY_USERCOST_V" ("USERLOGIN", "POD_URL", "PRICE") AS 
  SELECT  scs.userlogin
    ,   srwc.pod_url
	,   SUM(srwc."year_1") price
FROM    slt_customer_services scs
	,   slt_role_wise_cost_v srwc 
WHERE   srwc.roleid = scs.roleid
GROUP BY scs.userlogin,srwc.pod_url;