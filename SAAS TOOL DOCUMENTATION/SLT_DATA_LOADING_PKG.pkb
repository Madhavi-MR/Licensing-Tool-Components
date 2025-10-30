create or replace PACKAGE BODY "SLT_DATA_LOADING_PKG" AS
	PROCEDURE SAVE_SAAS_REPORTS(p_report_name 	IN VARCHAR2
							,	p_report_path 	IN VARCHAR2
							,	p_paraname		IN VARCHAR2 DEFAULT NULL
							,	p_paravalue		IN VARCHAR2 DEFAULT NULL)
	IS
		l_res 					CLOB;
		l_blob 					BLOB;
		l_runReport_envelope 	CLOB;
        l_user_name             VARCHAR2(255);
        l_url                   VARCHAR2(4000);
		l_err_code 				VARCHAR2(255);
		l_err_msg  				VARCHAR2(4000);
		l_status_code			NUMBER;
		check_creds				EXCEPTION;
        l_combined_blob blob;
         l_url_blob blob;
       --  l_in_url varchar2(250);
	BEGIN
		-- SELECT pod_url, saas_user_name into l_url, l_user_name FROM slt_customers WHERE primary_url = 'Y' FETCH NEXT 1 ROWS ONLY;
      
        for i in (select URL,USERNAME,slt_toolkit_pkg.decrypt_pass(PASSWORD) as pass from slt_environment_urls ) --where id = 2;
        loop
		l_runReport_envelope 	:= SLT_SAAS_UTIL_PKG.get_runRequest_envelope(p_report_path, p_paraname, p_paravalue);
		l_res 					:= SLT_SAAS_UTIL_PKG.make_request_call(i.USERNAME,i.URL,l_runReport_envelope,i.pass);
		l_url := i.url;
		-- IF l_res IS NULL THEN
		-- 	RAISE check_creds;
		-- END IF;
        BEGIN
		l_blob 					:= SLT_SAAS_UTIL_PKG.decode_base64_blob(l_res);
		DECLARE
			l_blob_found VARCHAR(1);
			l_id         NUMBER;
		BEGIN
			SELECT 	'Y', id 
			INTO 	l_blob_found, l_id 
			FROM 	slt_saas_reports 
			WHERE 	report_name = p_report_name;
			
			IF l_blob_found = 'Y' THEN
				UPDATE 	slt_saas_reports 
				SET 	report_blob = l_blob 
				WHERE 	id 			= l_id;
			END IF;
		--insert into gnr_temp values('id: '||l_id ||'url'|| i.url);
		EXCEPTION WHEN no_data_found THEN
			INSERT INTO slt_saas_reports(	report_name
										,	report_blob)
			VALUES(	p_report_name
				,	l_blob);
		WHEN OTHERS THEN
			log_action( p_action	=> 'SCHEDULE'
					,	p_catagory	=> 'USERS REPORT SAVE'
					,	p_action_by	=> 'slt_data_loading_pkg.save_saas_report'
					,	p_desc		=> 'User date loading failed. Showing old data.'
					,	p_log_level => 'ERROR');
		END;
	load_users_report(p_report_name,l_url);
   
    -- EXCEPTION WHEN check_creds THEN
	-- 	l_err_code := -20001;
	-- 	l_err_msg  := 'Failed to fetch report, please re-check the credentials';
	-- 	LOG_ERROR(
	-- 		p_process_name    => 'SAVE_SAAS_REPORTS'
	-- 		,p_error_code     => l_err_code
	-- 		,p_error_msg      => SUBSTR(l_err_msg,1,500)
	-- 		,p_description    => l_err_msg
	-- 		,p_error_timstamp => SYSTIMESTAMP 
	-- 	);
	EXCEPTION WHEN OTHERS THEN
		l_err_code := SQLCODE;
		l_err_msg  := SQLERRM;
		LOG_ERROR(
			p_process_name    => 'SAVE_SAAS_REPORTS'
			,p_error_code     => l_err_code
			,p_error_msg      => SUBSTR(l_err_msg,1,500)
			,p_description    => l_err_msg
			,p_error_timstamp => SYSTIMESTAMP 
		);
    END;
         END LOOP;
	END SAVE_SAAS_REPORTS;
	
	---
	PROCEDURE load_data_access(p_url IN VARCHAR2)
	IS
		l_blob BLOB;
		
	BEGIN
		SELECT 	REPORT_BLOB 
		INTO 	l_blob 
		FROM 	slt_saas_reports 
		WHERE 	report_name = 'DATA ACCESS';
	
		SELECT 	line_number
			,	col001 	
			,	col002 
			,	col003 
			,	col004 
			,	col005 
		BULK COLLECT 
		INTO 	line_number_i
			,	col001_i 
			,	col002_i 
			,	col003_i 
			,	col004_i 
			,	col005_i 
		FROM TABLE(APEX_DATA_PARSER.parse (	p_content     				   => create_cached_blob(l_blob)
										,	p_skip_rows                    => 1
										,	p_store_profile_to_collection  => 'DATA_ACCESS'
										,	p_file_name                    =>'report.csv'));
	
	    EXECUTE IMMEDIATE 'delete from slt_data_access where pod_url = :p_url' using p_url;
       -- insert into gnr_temp values('p_url '||p_url);
		FORALL idx IN 1 .. line_number_i.COUNT
		
			INSERT INTO SLT_DATA_ACCESS(SECURITY_CONTEXT_VALUE
								,	JOB_ROLE_NAME
								,	USER_NAME
								,	IS_DATA_ACCESS_ACTIVE
								,	SECURITY_CONTEXT
                                ,   POD_URL
			) VALUES(col001_i(idx) 
				,	col002_i(idx) 
				,	col003_i(idx) 
				,	col004_i(idx) 
				,	col005_i(idx)
                ,   p_url);
	END;

	---
	PROCEDURE LOAD_USERS_REPORT(p_report_name IN VARCHAR2, p_url IN VARCHAR2)
    IS
		l_blob BLOB;
	BEGIN
        IF p_report_name = 'USERS REPORT' THEN
			SELECT 	REPORT_BLOB 
			INTO 	l_blob 
			FROM 	SLT_SAAS_REPORTS 
			WHERE 	REPORT_NAME = p_report_name;
		
			SELECT 	line_number
				,	col001 	
				,	col002 
				,	col003 
				,	col004 
				,	col005 
				,	col006 
				,	col007 
				,	col008 
				,	col009 
				,	col010 
				,	col011 
				,	col012 
				,	col013 
				,	col014 
				,	col015
			BULK COLLECT 
			INTO 	line_number_i
				,	col001_i 
				,	col002_i 
				,	col003_i 
				,	col004_i 
				,	col005_i 
				,	col006_i 
				,	col007_i 
				,	col008_i 
				,	col009_i 
				,	col010_i 
				,	col011_i 
				,	col012_i 
				,	col013_i 
				,	col014_i 
				,	col015_i
			FROM TABLE(APEX_DATA_PARSER.parse (	p_content     				   => create_cached_blob(l_blob)
											,	p_skip_rows                    => 1
											,	p_store_profile_to_collection  => p_report_name
											,	p_file_name                    =>'report.csv'));
		
       EXECUTE IMMEDIATE 'delete from slt_customer_services where pod_url = :p_url' USING p_url;
        -- EXECUTE IMMEDIATE 'truncate table slt_customer_services';
        --insert into gnr_temp values('url '||p_url);
		FORALL idx IN 1 .. line_number_i.COUNT
	
			INSERT INTO SLT_CUSTOMER_SERVICES(	--ID
												ROLEID
											,	ROLENAME
											,	SAAS_CLOUD_SERVICE
											,	USERLOGIN
											,	USER_LAST_UPDATE_DATE
											,	PRIVILEGE
											,	PRIVILEGE_NAME
											,	PRIVILEGE_DESC
											,	PRIV_LAST_UPDATE_DATE
											,	ROLECODE
											,	ROLE_LAST_UPDATE_DATE
											,	IS_SEEDED
                                            ,   POD_URL
			) VALUES(	--line_number_i(idx)
						col008_i(idx)                      --ROLEID
					,	col009_i(idx)                      --ROLENAME
					,	col001_i(idx)                      --SAAS_CLOUD_SERVICE
					,	col002_i(idx)                      --USERLOGIN
					,	TO_UTC_TIMESTAMP_TZ(col003_i(idx)) --USER_LAST_UPDATE_DATE
					,	col004_i(idx)                      --PRIVILEGE
					,	col005_i(idx)                      --PRIVILEGE_NAME
					,	col006_i(idx)                      --PRIVILEGE_DESC
					,	TO_UTC_TIMESTAMP_TZ(col007_i(idx)) --PRIV_LAST_UPDATE_DATE
					,	col010_i(idx)                      --ROLECODE
					,	TO_UTC_TIMESTAMP_TZ(col011_i(idx)) --ROLE_LAST_UPDATE_DATE
					,	col012_i(idx)
                    ,   p_url);                    --IS_SEEDED
        -- TESTING PURPOSE
        	 --insert into gnr_temp values('privilege:'|| col004_i(idx));
        EXECUTE IMMEDIATE 'DELETE FROM slt_customer_services WHERE saas_part_number IS NULL';

        ELSIF p_report_name = 'USERS LOG' THEN
			SELECT 	report_blob 
			INTO 	l_blob 
			FROM 	SLT_SAAS_REPORTS 
			WHERE 	report_name = p_report_name;
			
		    SELECT 	line_number	
				,	col001 
				,	col002
			BULK COLLECT 
			INTO 	line_number_i
			 	,	col001_i
			 	,	col002_i
			FROM table(APEX_DATA_PARSER.PARSE (	p_content                      	=>l_blob
											,	p_skip_rows                   	=> 1
											,	p_store_profile_to_collection  	=> p_report_name
											,	p_file_name                    	=>'report.csv'));
			
			EXECUTE IMMEDIATE 'delete from slt_userlogs where pod_url = :p_url' using p_url;
			FORALL idx IN 1..line_number_i.COUNT
				    MERGE INTO SLT_USERLOGS u
                    USING DUAL
                    ON (u.USERNAME = COL001_i(idx) and u.POD_URL = p_url) -- match by username and url
                    WHEN MATCHED THEN
                        UPDATE SET u.LAST_LOGIN_DATE = TO_UTC_TIMESTAMP_TZ(COL002_i(idx)) -- update if exists
                    WHEN NOT MATCHED THEN
                        INSERT (USERNAME, LAST_LOGIN_DATE,POD_URL) 
                        VALUES (COL001_i(idx), TO_UTC_TIMESTAMP_TZ(COL002_i(idx))
                                ,p_url); 
            -- FORALL idx IN 1..line_number_i.COUNT
			-- 	INSERT INTO SLT_USERLOGS(	USERNAME
			-- 							,	LAST_LOGIN_DATE
            --                             ,   POD_URL                                            
			-- 	) VALUES(	COL001_i(idx)                                                
			-- 			,	TO_UTC_TIMESTAMP_TZ(COL002_i(idx))
            --             ,   p_url
			-- 	);
		ELSIF p_report_name = 'USERS LOCATION' THEN
			SELECT 	report_blob 
			INTO 	l_blob 
			FROM 	slt_saas_reports 
			WHERE 	report_name = p_report_name;
			
		    SELECT 	line_number
				,	col001 	
				,	col002
				,	col003
				,	col004
				,	col005
				,	col006
				,	col007
				,	col008
				,	col009
				,	col010
				,	col011
				BULK COLLECT 
				INTO 	line_number_i	
				 	,	col001_i 
				 	,	col002_i 
				 	,	col003_i 
				 	,	col004_i 
				 	,	col005_i 
				 	,	col006_i 
				 	,	col007_i 
					, 	col008_i 
				 	,	col009_i 
				 	,	col010_i 
				 	,	col011_i 
			FROM table(APEX_DATA_PARSER.PARSE (	p_content                      	=>l_blob
											,	p_skip_rows                   	=> 1
											--,	p_max_rows                     	=>'1000'
											,	p_store_profile_to_collection  	=> p_report_name
											,	p_file_name                    	=>'report.csv'));

				--     dbms_output.put_line(col001_i(idx) ||','||col002_i(idx)||','||col003_i(idx)||','||col004_i(idx)||','||col005_i(idx)||','||col006_i(idx)||','||col007_i(idx)||','||col008_i(idx)||','||col009_i(idx)||','||col010_i(idx)||','||col011_i(idx));
			
			EXECUTE IMMEDIATE 'delete from slt_user_location_details where pod_url = :p_url' using p_url;
         --   insert into gnr_temp values('url '||p_url);
            commit;
			FORALL idx in 1..line_number_i.COUNT
				INSERT INTO SLT_USER_LOCATION_DETAILS(	USER_ID
													,	USER_LOGIN
													,	USERNAME
													,	FIRST_NAME
													,	LAST_NAME
													,	ACTIVE_FLAG
													,	LOCATION_CODE
													,	LOCATION_NAME
													,	TOWN
													,	COUNTRY
													,	DEPARTMENT
                                                   ,  POD_URL
					) VALUES(	col001_i(idx)   --USER_ID
							,	col002_i(idx)   --USER_LOGIN
							,	col003_i(idx)   --USERNAME
							,	col004_i(idx)   --FIRST_NAME
							,	col005_i(idx)   --LAST_NAME
							,	col006_i(idx)   --ACTIVE_FLAG
							,	col007_i(idx)   --LOCATION_CODE
							,	col008_i(idx)   --LOCATION_NAME
							,	col009_i(idx)   --TOWN
							,	col010_i(idx)   --COUNTRY
							,	col011_i(idx)
                           ,   p_url); --DEPARTMENT
		ELSIF p_report_name = 'USERS TERMINATED' THEN
			SELECT 	report_blob 
			INTO 	l_blob 
			FROM 	slt_saas_reports 
			WHERE 	report_name = p_report_name;
		    SELECT 	line_number 
				,	col001 	
				,	col002
				,	col003
				,	col004
				,	col005
				,	col006
				,	col007
				,	col008
				,	col009
				,	col010
				,	col011
				BULK COLLECT 
				INTO 	line_number_i
				 	,	col001_i 
				 	,	col002_i 
				 	,	col003_i 
				 	,	col004_i 
				 	,	col005_i 
				 	,	col006_i 
				 	,	col007_i 
				 	,	col008_i 
				 	,	col009_i 
				 	,	col010_i 
				 	,	col011_i 
			FROM table(APEX_DATA_PARSER.PARSE (	p_content                      	=>l_blob
											,	p_skip_rows                   	=> 1
											,	p_store_profile_to_collection  	=> p_report_name
											,	p_file_name                    	=>'report.csv'));

    		    -- dbms_output.put_line(col001_i(idx) ||','||col002_i(idx)||','||col003_i(idx)||','||col004_i(idx)||','||col005_i(idx)||','||col006_i(idx)||','||col007_i(idx)||','||col008_i(idx)||','||col009_i(idx)||','||col010_i(idx)||','||col011_i(idx));
			
			EXECUTE IMMEDIATE 'delete from SLT_TERMINATED_USERS where pod_url = :p_url' using p_url;
           -- insert into gnr_temp values(p_url);
			FORALL idx IN 1 .. line_number_i.COUNT
				INSERT INTO SLT_TERMINATED_USERS(	USERLOGIN 				
												,	FIRSTNAME 				
												,	LASTNAME 				
												,	ACTUAL_TERMINATION_DATE 	
												,	CREATION_DATE 			
												,	ACTIVE_FLAG 				
												,	ROLEID
                                                ,   ROLECODE					
												,	ROLENAME					
												,   PRIVILEGE
                                                ,   PRIVILEGE_NAME
                                                ,   POD_URL) 
                VALUES( col001_i(idx)                		--USERLOGIN                  
					,	col002_i(idx)                		--FIRST_NAME                 
					,	col003_i(idx)                		--LAST_NAME                  
					,	col004_i(idx)                		--ACTUAL_TERMINATION_DATE    
					,	TO_UTC_TIMESTAMP_TZ(col005_i(idx))  --CREATION_DATE              
					,	col006_i(idx)                		--ACTIVE_FLAG                
					,	col007_i(idx)                		--ROLEID                     
					,	col008_i(idx)                		--ROLECODE                     
					,	col009_i(idx)                		--ROLENAME                   
					,	col010_i(idx)                 		--PRIVILEGE 
					,	col011_i(idx)
                    ,   p_url);              		--PRIVILEGE_NAME      
		
					
		ELSIF p_report_name = 'USERS INACTIVE' THEN
			SELECT 	REPORT_BLOB 
			INTO 	l_blob 
			FROM 	SLT_SAAS_REPORTS 
			WHERE 	REPORT_NAME = p_report_name;
		
			SELECT 	line_number
				,	col001 	
				,	col002 
			BULK COLLECT 
			INTO 	line_number_i
				,	col001_i 
				,	col002_i  
			FROM TABLE(APEX_DATA_PARSER.parse (	p_content     					=>l_blob
											,	p_skip_rows                   	=> 1
											,	p_store_profile_to_collection  	=> p_report_name
											,	p_file_name                    	=>'report.csv'));
		
        EXECUTE IMMEDIATE 'delete from  slt_inactive_users where pod_url = :p_url' using p_url;
		FORALL idx IN 1 .. line_number_i.COUNT
			INSERT INTO slt_inactive_users( USERLOGIN
										,	LAST_LOGIN_DATE
                                        ,   POD_URL
			) VALUES(   col001_i(idx)
		            ,	col002_i(idx)
                    ,   p_url);
        -- ELSIF p_report_name = 'USER PRIVILEGES' THEN
        --  SELECT 	REPORT_BLOB 
		-- 	INTO 	l_blob 
		-- 	FROM 	SLT_SAAS_REPORTS 
		-- 	WHERE 	REPORT_NAME = p_report_name;
        --     SELECT 	line_number 
		-- 		,	col001 	
		-- 		,	col002
		-- 		,	col003
		-- 		,	col004
		-- 		,	col005
		-- 		,	col006
		-- 		,	col007
		-- 		,	col008
		-- 		,	col009
		-- 		,	col010
		-- 		,	col011
        --         ,   col012
        --         ,	col013
		-- 		,	col014
		-- 		BULK COLLECT 
		-- 		INTO 	line_number_i
		-- 		 	,	col001_i 
		-- 		 	,	col002_i 
		-- 		 	,	col003_i 
		-- 		 	,	col004_i 
		-- 		 	,	col005_i 
		-- 		 	,	col006_i 
		-- 		 	,	col007_i 
		-- 		 	,	col008_i 
		-- 		 	,	col009_i 
		-- 		 	,	col010_i 
		-- 		 	,	col011_i
        --             ,	col012_i 
		-- 		 	,	col013_i 
		-- 		 	,	col014_i 
		-- 	FROM table(APEX_DATA_PARSER.PARSE (	p_content                      	=>l_blob
		-- 									,	p_skip_rows                   	=> 1
		-- 									,	p_store_profile_to_collection  	=> p_report_name
		-- 									,	p_file_name                    	=>'report.csv'));
        --     EXECUTE IMMEDIATE 'TRUNCATE TABLE xxslt_user_privileges';
        --     FORALL idx IN 1 .. line_number_i.COUNT
		-- 		INSERT INTO xxslt_user_privileges  (USERNAME,
        --                                             LAST_LOGIN_DATE,
        --                                             MENU_CLICK_TIMESTAMP,
        --                                             PRIVILEGE_NAME,
        --                                             PRIVILEGE_DESCRIPTION,
        --                                             ROOT_MENU_ID,
        --                                             LABEL,
        --                                             GRANT_DESCRIPTION,
        --                                             J2EE_APP_NAME,
        --                                             ROLE_NAME_SPACE,
        --                                             MENU_NAME,
        --                                             GRANT_NAME,
        --                                             ROLE_DESCRIPTION,
        --                                             TOP_ROLE_CODE,
        --                                             ROLE_COMMON_NAME) 
        --             VALUES( col001_i(idx)                 
        --                    ,	col002_i(idx)       
        --                    ,	col003_i(idx)                
        --                  --  ,	col004_i(idx) 
        --                    --,	TO_UTC_TIMESTAMP_TZ(col005_i(idx))              
        --                    ,	col006_i(idx)                             
        --                    ,	col007_i(idx)                                  
        --                    ,	col008_i(idx)                                    
        --                    ,	col009_i(idx)                		                  
        --                    ,	col010_i(idx)                 		
        --                    ,    col011_i(idx)
        --                     ,	col012_i(idx)                		                  
        --                    ,	col013_i(idx)                 		
        --                    ,    col014_i(idx)); 

		ELSIF p_report_name = 'DATA ACCESS' THEN
			load_data_access(p_url);
        ELSE
			RAISE wrong_report_name;
		END IF;
	EXCEPTION WHEN wrong_report_name THEN
		l_err_code := SQLCODE;
		l_err_msg  := SQLERRM;
		LOG_ERROR(
			p_process_name   => 'LOAD_USERS_REPORT',
			p_error_code     => l_err_code,
			p_error_msg      => SUBSTR(l_err_msg,1,500),
			p_description    => 'Wrong name of report.',
			p_error_timstamp => SYSTIMESTAMP
		);	
	WHEN OTHERS THEN
		l_err_code := SQLCODE;
		l_err_msg  := SQLERRM;
		LOG_ERROR(
			p_process_name   => 'LOAD_USERS_REPORT',
			p_error_code     => l_err_code,
			p_error_msg      => SUBSTR(l_err_msg,1,500),
			p_description    => l_err_msg,
			p_error_timstamp => SYSTIMESTAMP
		);	
	
	END;
procedure pull_privilege 
is
l_envelope clob;
l_res clob;
l_blob blob;
begin
l_envelope := SLT_SAAS_UTIL_PKG.get_envelope_priv('DEMOFAADMIN','Application Developer');
for i in ( select URL,USERNAME,slt_toolkit_pkg.decrypt_pass(PASSWORD) as pass from slt_environment_urls where id = 2 )
loop
l_res := SLT_SAAS_UTIL_PKG.make_request_call(i.USERNAME,i.URL,l_envelope,i.pass);
end loop;
l_blob := SLT_SAAS_UTIL_PKG.decode_base64_blob(l_res);
 SELECT 	line_number 
				,	col001 	
				,	col002
				,	col003
				,	col004
				,	col005
				,	col006
				,	col007
				,	col008
				,	col009
				,	col010
				,	col011
                ,   col012
                ,	col013
				,	col014
                ,   col015
                ,   col016
                ,   col017
				BULK COLLECT 
				INTO 	line_number_i
				 	,	col001_i 
				 	,	col002_i 
				 	,	col003_i 
				 	,	col004_i 
				 	,	col005_i 
				 	,	col006_i 
				 	,	col007_i 
				 	,	col008_i 
				 	,	col009_i 
				 	,	col010_i 
				 	,	col011_i
                    ,	col012_i 
				 	,	col013_i 
				 	,	col014_i
                    ,   col015_i
                    ,   col016_i
                    ,   col017_i
			FROM table(APEX_DATA_PARSER.PARSE (	p_content                      	=>l_blob
											,	p_skip_rows                   	=> 1
											,	p_store_profile_to_collection  	=> 'privilege'
											,	p_file_name                    	=>'report.csv'));
            EXECUTE IMMEDIATE 'TRUNCATE TABLE xxslt_user_privileges';
            FORALL idx IN 1 .. line_number_i.COUNT
				INSERT INTO xxslt_user_privileges  (USERNAME,
                                                    LAST_LOGIN_DATE,
                                                    MENU_CLICK_TIMESTAMP,
                                                    PRIVILEGE_NAME,
                                                    PRIVILEGE_DESCRIPTION,
                                                    ROLE_DESCRIPTION,
                                                    ROLE_NAME,
                                                    PRIVILEGE_CODE,
                                                    TOP_ROLE_CODE,
                                                    ROOT_MENU_ID,
                                                    LABEL
                                                    )
                    VALUES(   
                           	    col003_i(idx)                
                           ,	col004_i(idx) 
                           ,	TO_UTC_TIMESTAMP_TZ(col005_i(idx))              
                           ,	col006_i(idx)                             
                           ,	col007_i(idx)                                  
                           ,	col008_i(idx)                                    
                           ,	col009_i(idx)                		                  
                           ,	col010_i(idx)                 		
                           ,    col011_i(idx)
                           ,	col012_i(idx)                		                  
                           ,	col013_i(idx)
                           ); 

    end pull_privilege	;
END "SLT_DATA_LOADING_PKG";
/