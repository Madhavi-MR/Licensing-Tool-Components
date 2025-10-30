create or replace package  slt_saas_util_pkg as
	-- /*
	-- *************************************************
	-- ** Name         : slt_saas_util_pkg
	-- ** Created By   : Shashikant Sai
	-- ** Details      : Utilities to load data from fusion
	-- **
	-- *************************************************
	-- */
    g_err_code      VARCHAR2(255);
	g_err_msg       VARCHAR2(4000);
    UNAUTHORIZED_USER   EXCEPTION;

	FUNCTION decode_base64_blob(p_clob IN CLOB) 										RETURN BLOB;                       
	FUNCTION get_runRequest_envelope( 	p_path 		IN VARCHAR2
									,	p_paraName  IN VARCHAR2 DEFAULT null
									,	p_paraValue IN VARCHAR2 DEFAULT null
									,	p_chunk     IN NUMBER 	DEFAULT -1) 			RETURN CLOB;  
	FUNCTION get_envelope(	p_query1 IN VARCHAR2 DEFAULT NULL
						,   p_query2 IN VARCHAR2 DEFAULT NULL
						,   p_query3 IN VARCHAR2 DEFAULT NULL) 							RETURN CLOB;
    -- FUNCTION get_downloadReportChunk_envelope(	p_fileid 		IN VARCHAR2
	-- 										,	p_beginIndex	IN NUMBER DEFAULT 0
	-- 										,	p_chunk         IN NUMBER DEFAULT 40
	-- 										,	p_offset		OUT NUMBER)   			RETURN CLOB;
    FUNCTION make_request_call(	p_user_name		IN VARCHAR2
							,	p_url			IN VARCHAR2
							,	v_envelope 		IN CLOB
                            ,   p_password      IN varchar2)                               	RETURN CLOB;
    
    --
    PROCEDURE make_request_call(p_user_name		IN VARCHAR2
							,	p_url			IN VARCHAR2
							,	v_envelope 		IN CLOB
                            ,   p_password      IN VARCHAR2 );

    FUNCTION get_envelope_priv (p_param1 IN VARCHAR2
                               , p_param2 IN VARCHAR2)  RETURN CLOB ;
end slt_saas_util_pkg;
/