create or replace PACKAGE  SLT_REST_UTIL_PKG AS
	-- /*
	-- *************************************************
	-- ** Name         : SLT_REST_UTIL_PKG
	-- ** Created By   : Shashikant Sai
	-- ** Details      : Utilities package for rest request
	-- **
	-- *************************************************
	-- */
    g_url_users 	VARCHAR2(4000) := '/hcmRestApi/scim/Users';
	g_url_roles 	VARCHAR2(4000) := '/hcmRestApi/scim/Roles';
	g_url_bulk		VARCHAR2(4000) := '/hcmRestApi/scim/Bulk';
	g_saas_username VARCHAR2(255);
	g_base_url		VARCHAR2(4000);
    
	FUNCTION 	PASS_VALIDATION(p_saas_username	IN VARCHAR2
                            ,   p_pass          IN VARCHAR2
                            ,   p_url           IN VARCHAR2)                RETURN NUMBER;
    FUNCTION    GET_GUID(p_user_name IN VARCHAR2
                        ,p_url IN VARCHAR2)                           RETURN VARCHAR2;
    FUNCTION    GET_ROLEGUID(p_rolecode IN VARCHAR2
                            ,p_url IN VARCHAR2)                       RETURN VARCHAR2;
    FUNCTION    REST_REQUEST(	v_method 	IN VARCHAR2 
							,	v_opurl 	IN VARCHAR2
							,	v_body 		IN CLOB
                            ,   p_url       IN VARCHAR2)                     	RETURN CLOB;
    PROCEDURE   REST_REQUEST(	v_method 	IN VARCHAR2
				    		,	v_opurl 	IN VARCHAR2
				    		,	v_body 		IN CLOB
                            ,   p_url       IN VARCHAR2);
	-- PROCEDURE   INIT_GLOBAL_VALUES(	p_saas_username IN VARCHAR2
				   				-- ,	p_base_url		IN VARCHAR2);
    PROCEDURE   SCHEDULE_SAAS_JOB(p_jobDefinationId IN VARCHAR2
                                 ,p_url             IN VARCHAR2);
	PROCEDURE   CREATE_USER(	p_firstName IN VARCHAR2
				    		,	p_lastName 	IN VARCHAR2
					    	,	p_user_name IN VARCHAR2
                            ,   p_email     IN VARCHAR2 DEFAULT NULL
                            ,   p_password  IN VARCHAR2 DEFAULT NULL
                            ,   p_url       IN VARCHAR2);
    PROCEDURE   UPDATE_ROLE_MEMBER(	p_userguid 	IN VARCHAR2 	
								,	p_roleguid 	IN VARCHAR2
								,	p_operation IN VARCHAR2
                                ,   p_url       IN VARCHAR2
                                );
    PROCEDURE 	UPDATE_ROLE_MEMBERS(	p_body		IN CLOB
                                       ,p_url      IN VARCHAR2);
	FUNCTION    GET_USERROLES_PAYLOAD(	p_userguid 	IN VARCHAR2 
				    				,	p_operation IN VARCHAR2
                                    ,   p_url       IN VARCHAR2)            RETURN CLOB;
END SLT_REST_UTIL_PKG;
/