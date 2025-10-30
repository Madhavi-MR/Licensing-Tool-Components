  CREATE OR REPLACE FORCE EDITIONABLE VIEW "SLT_ROLE_WISE_COST_V" ("ROLEID", "ROLENAME", "POD_URL", "SERVICE_USING", "year_1", "year_3", "year_5") AS 
  SELECT 	roleid
    	, 	rolename
        ,   pod_url
    	, 	count(part_number) service_using
    	, 	sum(year_1)    "1 Year"	
    	, 	sum(year_3)    "3 Year"
    	, 	sum(year_5)    "5 Year"
    FROM(	SELECT 	DISTINCT a.roleid
    			, 	a.rolename
                ,   a.pod_url
    			, 	b.year_1
    			, 	b.year_3
    			, 	b.year_5
    			, 	b.part_number
    		FROM 	slt_customer_services a
    			, 	(SELECT DISTINCT sy.year_1 - (sy.year_1*(sd.discount/100)) year_1
    					, 	sy.year_3 - (sy.year_3*(sd.discount/100)) year_3
    					, 	sy.year_5 - (sy.year_5*(sd.discount/100)) year_5
    					, 	sy.part_number 
    				FROM slt_sku_yearwise_cost_v sy, slt_discount sd
                    WHERE sy.part_number = sd.part_number) b 
    		WHERE a.saas_part_number = b.part_number
    		) 
    GROUP BY roleid, rolename,pod_url;