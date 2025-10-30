create or replace procedure "SLT_SERVICE_ENTITLEMENTS_PRC"
as
l_envelope clob;
l_res clob;
l_blob blob;
l_xml XMLTYPE;
l_url varchar2(250);
begin
--l_envelope 	:= SLT_SAAS_UTIL_PKG.get_runRequest_envelope('/Custom/SASI/XXWLT_ROLES_PRIV_REPORT.xdo', null, null);
l_envelope 	:= SLT_SAAS_UTIL_PKG.get_runRequest_envelope('/Custom/SASI/XXUser_Roles_Details_Report.xdo', null, null);
for i in ( select URL,USERNAME,slt_toolkit_pkg.decrypt_pass(PASSWORD) as pass from slt_environment_urls where id = 2)
loop
l_res := SLT_SAAS_UTIL_PKG.make_request_call(i.USERNAME,i.URL,l_envelope,i.pass);
end loop;
l_blob := SLT_SAAS_UTIL_PKG.decode_base64_blob(l_res);
 for j in(SELECT 	line_number 
				,	col001 
				,	col002
				,	col003
				,	col004
				,	col005
                ,	col006
				,	col007
				
				
			FROM table(APEX_DATA_PARSER.PARSE (	p_content                      	=>l_blob
											,	p_skip_rows                   	=> 1
											,	p_store_profile_to_collection  	=> 'privilege'
											,	p_file_name                    	=>'report.csv')))
                                            loop
                                        
				-- INSERT INTO SLT_SERVICE_ENTITLEMENTS  (SERVICE,
                --                                     ROLE_NAME,
                --                                     MAIN_TILE,
                --                                     SUB_TILE,
                --                                     MENU_ITEM) 
                --     VALUES(   
                --            	    j.col001             
                --            ,	j.col002
                --            ,	j.col003         
                --            ,	j.col004                            
                --            ,	j.col005
                --          );
                INSERT INTO XXUSER_ROLE_TABLE (  USER1,
                                                         SERVICES,
                                                         ROLENAME,
                                                         MAINTITLE,
                                                         SUBTITLE,
                                                         MENUITEM,
                                                         LAST_ACCESS_DATE) 
                    VALUES(   
                           	    j.col001             
                           ,	j.col002
                           ,	j.col003         
                           ,	j.col004                            
                           ,	j.col005
                           ,	j.col006                            
                           ,	TO_UTC_TIMESTAMP_TZ(j.col007)
                         );
                         end loop;
                       
end "SLT_SERVICE_ENTITLEMENTS_PRC";
/