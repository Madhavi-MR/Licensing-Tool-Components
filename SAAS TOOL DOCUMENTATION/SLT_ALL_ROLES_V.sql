  CREATE OR REPLACE FORCE EDITIONABLE VIEW "SLT_ALL_ROLES_V" ("ROLEID", "ROLECODE", "ROLENAME") AS 
  (	SELECT DISTINCT 
			roleid
		,	rolecode
		,	rolename 
    FROM 	slt_customer_services
);