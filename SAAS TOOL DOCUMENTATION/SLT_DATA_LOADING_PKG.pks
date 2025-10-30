create or replace package "SLT_DATA_LOADING_PKG" as
     	-- /*
	-- *************************************************************
	-- ** Name         : SLT_DATA_LOADING_PKG
	-- ** Created By   : Shashikant Sai
	-- ** Details      : Package to load the data from saas to apex
	-- **
	-- *************************************************************
	-- */
    l_path_userlog 			VARCHAR2(255) := '/Custom/SASI/USERLOG_DATA.xdo';
    l_path_userreport 		VARCHAR2(255) := '/Custom/SASI/MAIN REPORT WITH SEEDED COLUMN.xdo';
    l_path_userlocation 	VARCHAR2(255) := '/Custom/SASI/USER LOCATION.xdo';
    l_path_userterminated 	VARCHAR2(255) := '/Custom/SASI/TERMINATED_USERS.xdo';
    l_path_userinactive 	VARCHAR2(255) := '/Custom/SASI/Inactive Users Report.xdo';
    l_path_dataacess 		VARCHAR2(255) := '/Custom/SASI/DataAccess_Report.xdo';
    l_path_priviliges      VARCHAR2(255)  := '/Custom/SASI/XXUSER_PRIVILIGES_REPORT.xdo';
    -- l_path_all_userroles 	VARCHAR2(255) := '/Custom/SASI/ALL_USER_ROLES.xdo';

	TYPE num_t IS TABLE OF 	NUMBER;
	TYPE vc_t IS TABLE OF 	varchar2(4000);
	wrong_report_name 		EXCEPTION;
    l_err_code 				VARCHAR2(255);
	l_err_msg  				VARCHAR2(4000);
	line_number_i 			num_t;
	col001_i 				vc_t;
	col002_i 				vc_t;
	col003_i 				vc_t;
	col004_i 				vc_t;
	col005_i 				vc_t;
	col006_i 				vc_t;
	col007_i 				vc_t;
	col008_i 				vc_t;
	col009_i 				vc_t;
	col010_i 				vc_t;
	col011_i 				vc_t;
	col012_i 				vc_t;
	col013_i 				vc_t;
	col014_i 				vc_t;
	col015_i 				vc_t;
    col016_i 				vc_t;
	col017_i 				vc_t;
    load_fail				EXCEPTION;

    PROCEDURE SAVE_SAAS_REPORTS(p_report_name   IN VARCHAR2
							, 	p_report_path   IN VARCHAR2
                            ,   p_paraname      IN VARCHAR2 DEFAULT NULL
                            ,   p_paravalue     IN VARCHAR2 DEFAULT NULL);
    PROCEDURE LOAD_USERS_REPORT(p_report_name IN VARCHAR2,p_url IN VARCHAR2);
    PROCEDURE pull_privilege ;

end "SLT_DATA_LOADING_PKG";
/