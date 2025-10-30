create or replace PACKAGE BODY SLT_REST_UTIL_PKG as
	
	--
	FUNCTION PASS_VALIDATION(   p_saas_username	IN VARCHAR2
                           ,    p_pass          IN VARCHAR2
                           ,    p_url           IN VARCHAR2)
	RETURN NUMBER
	AS 
		l_url 			VARCHAR2(4000);
		l_opurl 		VARCHAR2(4000);
		l_res 			CLOB;
		l_status_code	NUMBER;
	BEGIN
		l_opurl := p_url||g_url_users||'?filter=userName Eq '||'"'||p_saas_username||'"';
		l_res 			:= APEX_WEB_SERVICE.MAKE_REST_REQUEST(
            				p_url 					=> l_opurl,
            				p_http_method 			=> 'GET',
                            p_username              => p_saas_username,
                            p_password              => p_pass,
            				p_transfer_timeout  	=> 300
            				);
		l_status_code 	:= APEX_WEB_SERVICE.g_status_code;
		RETURN l_status_code;
	EXCEPTION WHEN others THEN
		RAISE_APPLICATION_ERROR(-20002,'Check application url');
	END PASS_VALIDATION;

    --
	FUNCTION GET_GUID (p_user_name IN VARCHAR2
                      ,p_url IN VARCHAR2)
        RETURN VARCHAR2
    AS
    	l_opurl 		VARCHAR2(4000);
        l_res           CLOB;
        l_json          JSON_OBJECT_T;
        l_json_meta     JSON_ELEMENT_T;
        l_resources     JSON_ARRAY_T;
        l_id            VARCHAR2(4000);
		l_status_code	NUMBER;
		l_status    	VARCHAR2(4000);
    BEGIN
		--SELECT pod_url, saas_user_name INTO g_base_url, g_saas_username FROM slt_customers WHERE primary_url = 'Y' FETCH NEXT 1 ROW ONLY;
         select url,username into g_base_url,g_saas_username from SLT_ENVIRONMENT_URLS where url = p_url;
		l_opurl := g_base_url||g_url_users||'?filter=userName Eq '||'"'||p_user_name||'"';
        l_res := REST_REQUEST('GET', l_opurl, null,p_url);
		l_status_code := APEX_WEB_SERVICE.g_status_code;
		
		IF l_status_code = 200 THEN
			l_json := json_object_t.parse(l_res);
			l_json.On_error(1);
			l_resources := l_json.get_array('Resources');
            if l_resources.get_Size > 0 then
				l_json_meta := l_resources.get(0);
				l_id := TREAT (l_json_meta AS JSON_OBJECT_T).get_string('id');
                RETURN l_id;
            else 
                RETURN 'EMPTY FETCH';
            end if;
		ELSE
            l_status := 'ERROR with status_code: '||l_status_code;
            RETURN l_status;
        END IF;
    END GET_GUID;
	
	--
	FUNCTION GET_ROLEGUID (p_rolecode	IN VARCHAR2
                          ,p_url IN VARCHAR2)
        RETURN VARCHAR2
    AS
    	l_opurl 		VARCHAR2(4000);
        l_res           CLOB;
        l_json          JSON_OBJECT_T;
        l_json_meta     JSON_ELEMENT_T;
        l_resources     JSON_ARRAY_T;
        l_roleguid      VARCHAR2(4000);
		l_status_code	NUMBER;
		l_status    	VARCHAR2(4000);
    BEGIN
		--SELECT pod_url, saas_user_name INTO g_base_url, g_saas_username FROM slt_customers WHERE primary_url = 'Y' FETCH NEXT 1 ROW ONLY;
        select url,username into g_base_url,g_saas_username from SLT_ENVIRONMENT_URLS where URL = p_url;
		l_opurl := g_base_url||g_url_roles||'?filter=name Eq '||'"'||p_rolecode||'"';
        l_res := REST_REQUEST('GET', l_opurl, null,p_url);
		l_status_code := APEX_WEB_SERVICE.g_status_code;
	
		if l_status_code = 200 then
				l_json := json_object_t.parse(l_res);
				l_json.On_error(1);
				l_resources := l_json.get_array('Resources');
                if l_resources.get_Size > 0 then
    				l_json_meta := l_resources.get(0);
    				l_roleguid := TREAT (l_json_meta AS JSON_OBJECT_T).get_string('id');
                    RETURN l_roleguid;
                  --  insert into gnr_temp values(l_status_code||l_res||'l_roleguid:'||l_roleguid);

                else 
                    RETURN 'EMPTY FETCH';
                END IF;
		else
            l_status := 'ERROR with status_code: '||l_status_code;
            RETURN l_status;
        end if;
    END GET_ROLEGUID;
			
	--
    FUNCTION REST_REQUEST(	v_method 	IN VARCHAR2
						,	v_opurl 	IN VARCHAR2 
						,	v_body 		IN CLOB
                        ,   p_url       IN VARCHAR2)
    RETURN CLOB
    IS
    	l_res 	CLOB;
		l_pass	VARCHAR2(4000);
    BEGIN
		--SELECT slt_toolkit_pkg.decrypt_pass(saas_user_pword) INTO l_pass FROM slt_customers WHERE primary_url = 'Y' FETCH NEXT 1 ROW ONLY;
         select slt_toolkit_pkg.decrypt_pass(PASSWORD) into l_pass from SLT_ENVIRONMENT_URLS where url = p_url ;

    	l_res :=  APEX_WEB_SERVICE.MAKE_REST_REQUEST(	p_url 					=> v_opurl
													,	p_http_method 			=> v_method
													,	p_body        			=> v_body
													,	p_username 				=> g_saas_username
													,	p_password				=> l_pass
													,	p_transfer_timeout  	=> 300);
    	RETURN l_res;
	EXCEPTION WHEN no_data_found THEN
			RAISE_APPLICATION_ERROR(-20001,'Unauthorized user');
	WHEN others THEN
		RAISE_APPLICATION_ERROR(-20002, 'Check the url');
    END REST_REQUEST;
	
	--
	PROCEDURE REST_REQUEST(	v_method 	IN VARCHAR2
						,	v_opurl 	IN VARCHAR2
						,	v_body 		IN CLOB
                        ,   p_url       IN VARCHAR2)
    IS
    	l_res 	CLOB;
        l_pass  VARCHAR2(255);
        
    BEGIN
		--SELECT slt_toolkit_pkg.decrypt_pass(saas_user_pword) INTO l_pass FROM slt_customers WHERE primary_url = 'Y' FETCH NEXT 1 ROW ONLY;
       -- select url,username into g_base_url,g_saas_username from SLT_ENVIRONMENT_URLS where url = p_url;
        select slt_toolkit_pkg.decrypt_pass(PASSWORD) into l_pass from SLT_ENVIRONMENT_URLS where url = p_url;
    	l_res  := APEX_WEB_SERVICE.MAKE_REST_REQUEST(	p_url 					=> v_opurl
										            ,	p_http_method 			=> v_method
										            ,	p_body        			=> v_body
										            ,	p_username 				=> g_saas_username
										            ,	p_password				=> l_pass
										            ,	p_transfer_timeout  	=> 300);
	EXCEPTION WHEN no_data_found THEN
			RAISE_APPLICATION_ERROR(-20001,'Unauthorized user');
	WHEN others THEN
		RAISE_APPLICATION_ERROR(-20002, 'Check the url');
    END REST_REQUEST;
	
	--
	-- PROCEDURE INIT_GLOBAL_VALUES(	p_saas_username IN VARCHAR2
	-- 							,	p_base_url		IN VARCHAR2)
	-- IS
	-- BEGIN
	-- 	g_base_url := p_base_url;
	-- 	g_saas_username:= p_saas_username;
	-- END;
	
	--
	PROCEDURE SCHEDULE_SAAS_JOB(p_jobDefinationId IN VARCHAR2
                              , p_url  IN VARCHAR2)
	IS
		l_body	CLOB;
		opurl	VARCHAR2(4000);
		l_clob	CLOB;
	BEGIN
		--SELECT pod_url, saas_user_name INTO g_base_url, g_saas_username FROM slt_customers WHERE primary_url = 'Y' FETCH NEXT 1 ROW ONLY;
         select url,username into g_base_url,g_saas_username from SLT_ENVIRONMENT_URLS where url = p_url;
		opurl := g_base_url||'/ess/rest/scheduler/v1/requests';
		SELECT json_object( 'jobDefinationId'   VALUE p_jobDefinationId,
							'application'       VALUE 'EarHcmEss'
						)
		INTO l_body
		FROM dual;
		insert into gnr_temp(col1) values(l_body);
        APEX_WEB_SERVICE.g_request_headers.delete();
        APEX_WEB_SERVICE.g_request_headers(1).name  := 'Content-Type';
        APEX_WEB_SERVICE.g_request_headers(1).value := 'application/json';
		l_clob := rest_request('POST',opurl,l_body,p_url);
		
		if json_value(l_clob,'$.detail') IS NULL then
			log_action(	p_action	=>	'SCHEDULE'
					,	p_catagory	=>	'SAAS JOB'
					,	p_action_by	=>	'slt_rest_util_pkg.schedule_saas_job'
					,	p_desc		=>	'Schedule jobDefinationId: '||p_jobDefinationId||chr(13)||' Job ID: '||json_value(l_clob,'$.id')
					,	p_log_level =>	'INFO');
		else
			log_action(	p_action	=>	'SCHEDULE'
					,	p_catagory	=>	'SAAS JOB'
					,	p_action_by	=>	'slt_rest_util_pkg.schedule_saas_job'
					,	p_desc		=>	'Schedule jobDefinationId: '||p_jobDefinationId||chr(13)||' detail: '||REGEXP_SUBSTR(json_value(l_clob,'$.detail'),'ESS-02002[ :_A-Za-z//]+\.')
					,	p_log_level =>	'ERROR');
		end if;
        
	END SCHEDULE_SAAS_JOB;
	
	--
	PROCEDURE CREATE_USER(	p_firstName IN VARCHAR2
						,	p_lastName 	IN VARCHAR2
						,	p_user_name IN VARCHAR2
						,	p_email		IN VARCHAR2 DEFAULT NULL
						,	p_password	IN VARCHAR2 DEFAULT NULL
                        ,   p_url       IN VARCHAR2)
	IS
		l_opurl 		VARCHAR2(4000);
		l_body  		CLOB;
		l_status_code 	NUMBER;
        l_res       	CLOB;
		l_guid			VARCHAR2(4000);
	BEGIN
		-- SELECT pod_url, saas_user_name INTO g_base_url, g_saas_username FROM slt_customers WHERE primary_url = 'Y' FETCH NEXT 1 ROW ONLY;
          select url,username into g_base_url,g_saas_username from SLT_ENVIRONMENT_URLS where url = p_url;
		l_opurl := g_base_url||g_url_users;
     --   insert into gnr_temp(col1) values('url :'||l_opurl);
		SELECT json_object( 'schemas' 		VALUE   json_arrayagg('urn:scim:schemas:core:2.0:User')
						,	'name'			VALUE   json_object('familyName' VALUE p_lastName
															,	'givenName'  VALUE p_firstName)
						,	'active'		VALUE   'true'
						,	'userName'  	VALUE   p_user_name
						,	'displayName'	VALUE   p_firstname||' '||p_lastName
						,	'password'      VALUE   p_password
						,	'emails'        VALUE   json_arrayagg(json_object(  'primary'   VALUE 'true'
																			,	'value'     VALUE p_email
																			,	'type'      VALUE 'W'  )))
		INTO l_body
		FROM dual;
		--insert into gnr_temp (col1) values(l_body);
        APEX_WEB_SERVICE.g_request_headers.delete();
        APEX_WEB_SERVICE.g_request_headers(1).name  := 'Content-Type';
        APEX_WEB_SERVICE.g_request_headers(1).value := 'application/json';
		l_res := REST_REQUEST('POST', l_opurl, l_body,p_url);
		
		SELECT guid into l_guid FROM JSON_TABLE(l_res, '$[*]' COLUMNS (guid PATH '$.id'));
		l_status_code   := apex_web_service.g_status_code;
        --insert into gnr_temp(col1) values('l_res ' || l_res);
		IF l_status_code = 201 THEN
			APEX_JSON.OPEN_OBJECT;
			APEX_JSON.OPEN_OBJECT('SUCCESS');
				APEX_JSON.WRITE('GUID',l_guid);
			APEX_JSON.CLOSE_OBJECT;
			APEX_JSON.CLOSE_OBJECT;
			log_action( p_action	=>	'CREATE'
					,	p_catagory	=>  'SAAS USER'
					,	p_action_by	=>	v('APP_USER')
					,	p_desc		=> 	'SaaS application user: '||UPPER(p_user_name)||' is created.'
					,	p_log_level =>	'INFO');
		ELSE
			APEX_JSON.OPEN_OBJECT;
			APEX_JSON.OPEN_OBJECT('ERROR');
				APEX_JSON.WRITE('Response',l_res);
			APEX_JSON.CLOSE_OBJECT;
			APEX_JSON.CLOSE_OBJECT;
			log_action( p_action	=>	'CREATE'
					,	p_catagory	=>  'SAAS USER'
					,	p_action_by	=>	v('APP_USER')
					,	p_desc		=> 	JSON_VALUE(l_res,'$.ERROR.Response')
					,	p_log_level =>	'ERROR');
		END IF;
	EXCEPTION WHEN OTHERS THEN
		htp.p(sqlerrm);
		log_action( p_action	=>	'CREATE'
					,	p_catagory	=>  'SAAS USER'
					,	p_action_by	=>	v('APP_USER')
					,	p_desc		=> 	SQLCODE||':'||SQLERRM
					,	p_log_level =>	'ERROR');
	END CREATE_USER;
	
	--
	PROCEDURE UPDATE_ROLE_MEMBER(	p_userguid 	IN VARCHAR2
								,	p_roleguid 	IN VARCHAR2
								,	p_operation IN VARCHAR2
                                ,   p_url       IN VARCHAR2 ) 
	IS
		l_body    		CLOB;
		l_res     		CLOB;
		l_status_code 	NUMBER;
		l_opurl   		VARCHAR2(4000);
	BEGIN
		--SELECT pod_url, saas_user_name INTO g_base_url, g_saas_username FROM slt_customers WHERE primary_url = 'Y' FETCH NEXT 1 ROW ONLY;
         select url,username into g_base_url,g_saas_username from SLT_ENVIRONMENT_URLS where url = p_url;
		l_opurl := g_base_url||g_url_roles||'/'||p_roleguid;
		SELECT json_object(	'members' VALUE 
							(SELECT json_arrayagg(json_object(	'value'		VALUE	p_userguid
															,	'operation' VALUE   p_operation))
							FROM dual))
		INTO l_body 
		FROM dual;
		
		APEX_WEB_SERVICE.g_request_headers.delete();
        APEX_WEB_SERVICE.g_request_headers(1).name  := 'Content-Type';
        APEX_WEB_SERVICE.g_request_headers(1).value := 'application/json';
		REST_REQUEST('PATCH', l_opurl, l_body,p_url);
	END UPDATE_ROLE_MEMBER;
	
	--
	PROCEDURE UPDATE_ROLE_MEMBERS(p_body	IN CLOB
                                  ,p_url    IN VARCHAR2)
	IS
		l_opurl VARCHAR2(4000);
		l_res 	CLOB;
	BEGIN
		--SELECT pod_url, saas_user_name INTO g_base_url, g_saas_username FROM slt_customers WHERE primary_url = 'Y' FETCH NEXT 1 ROW ONLY;
        select url,username into g_base_url,g_saas_username from SLT_ENVIRONMENT_URLS where url = p_url;
		l_opurl := g_base_url||g_url_bulk;
		APEX_WEB_SERVICE.g_request_headers.delete();
        APEX_WEB_SERVICE.g_request_headers(1).name  := 'Content-Type';
        APEX_WEB_SERVICE.g_request_headers(1).value := 'application/json';
		l_res := REST_REQUEST('POST',l_opurl,p_body,p_url);
		
		APEX_JSON.OPEN_OBJECT;
			APEX_JSON.WRITE('RESPONSE',l_res);
		APEX_JSON.CLOSE_OBJECT;
      --  insert into gnr_temp(col1) values('update_role_members' ||l_res || ' openurl ' ||l_opurl);
	END;
	
	--
	FUNCTION GET_USERROLES_PAYLOAD(	p_userguid 	IN VARCHAR2 
								,	p_operation IN VARCHAR2
                                ,   p_url       IN VARCHAR2) 
		RETURN CLOB
	IS
		l_opurl			VARCHAR2(4000);
		l_res           CLOB;
		l_json_array    JSON_ARRAY_T := JSON_ARRAY_T();
		l_payload       CLOB;
		l_value         JSON_OBJECT_T;
	BEGIN
		--SELECT pod_url, saas_user_name INTO g_base_url, g_saas_username FROM slt_customers WHERE primary_url = 'Y' FETCH NEXT 1 ROW ONLY;
        select url,username into g_base_url,g_saas_username from SLT_ENVIRONMENT_URLS where url = p_url;
		l_opurl := g_base_url||g_url_users||'/'||p_userguid;
		l_res := SLT_REST_UTIL_PKG.REST_REQUEST('GET', l_opurl, null,p_url);
		 FOR role_rec IN (SELECT role_id FROM JSON_TABLE(l_res, '$.roles[*]' COLUMNS (role_id PATH '$.id')))
				LOOP
					l_value := JSON_OBJECT_T.parse('{"method": "PATCH", "path": "/Roles/'||role_rec.role_id||'", "bulkId": "BulkOpAdd", "data": {"members": [{"value": "'||p_userguid||'", "operation": "'||p_operation||'"}]}}');
					l_json_array.append(l_value);
				end loop;
				l_payload := REPLACE(('{"Operations":' || RTRIM(l_json_array.TO_STRING, ',') || '}'),'\','');
		RETURN l_payload;
	END GET_USERROLES_PAYLOAD;
end SLT_REST_UTIL_PKG;
/