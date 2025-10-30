create or replace PACKAGE BODY slt_saas_util_pkg AS

	-- G_FILEID        VARCHAR2(4000);
	G_SERVICE_URL   VARCHAR2(255) 	:= '/xmlpserver/services/ExternalReportWSSService?WSDL';

	--
	FUNCTION decode_base64_blob(p_clob CLOB)
	RETURN BLOB
	IS
	  l_blob    BLOB;
	  l_raw     RAW(32767);
	  l_amt     NUMBER 				:= 7700;
	  l_offset  NUMBER 				:= 1;
	  l_temp    VARCHAR2(32767);
	BEGIN
	  BEGIN
		DBMS_LOB.createtemporary (l_blob, FALSE, DBMS_LOB.CALL);
		LOOP
		  DBMS_LOB.READ(p_clob, l_amt, l_offset, l_temp);
		  l_offset := l_offset + l_amt;
		  l_raw    := UTL_ENCODE.base64_decode(UTL_RAW.cast_to_raw(l_temp));
		  DBMS_LOB.append (l_blob, TO_BLOB(l_raw));
		END LOOP;
	  EXCEPTION
		WHEN NO_DATA_FOUND THEN
		  NULL;
	  END;
	  RETURN l_blob;
	END decode_base64_blob;

	--
	FUNCTION get_runRequest_envelope(	p_path 		IN VARCHAR2
									,	p_paraName 	IN VARCHAR2 DEFAULT NULL
									,	p_paraValue IN VARCHAR2 DEFAULT NULL
									,	p_chunk 	IN NUMBER 	DEFAULT -1) 
	RETURN CLOB
	IS
		l_envelope 	CLOB;
	BEGIN
		l_envelope := '<soap:Envelope xmlns:soap="http://www.w3.org/2003/05/soap-envelope" xmlns:pub="http://xmlns.oracle.com/oxp/service/PublicReportService">
		   <soap:Header/>
		   <soap:Body>
			  <pub:runReport>
				 <pub:reportRequest>
					<pub:attributeFormat>csv</pub:attributeFormat>
					<pub:parameterNameValues>
					   <!--Zero or more repetitions:-->
					   <pub:item>
						  <pub:name>'||p_paraName||'</pub:name>
						  <pub:values>
							 <!--Zero or more repetitions:-->
							 <pub:item>'||p_paraValue||'</pub:item>
						  </pub:values>
					   </pub:item>
					</pub:parameterNameValues>
					<pub:reportAbsolutePath>'||p_path||'</pub:reportAbsolutePath>
					<pub:sizeOfDataChunkDownload>'||p_chunk||'</pub:sizeOfDataChunkDownload>
				 </pub:reportRequest>
				 <pub:appParams></pub:appParams>
			  </pub:runReport>
		   </soap:Body>
		</soap:Envelope>';
	   RETURN l_envelope;
	END get_runRequest_envelope;
	

	FUNCTION get_envelope(	p_query1 IN VARCHAR2 DEFAULT NULL
						,   p_query2 IN VARCHAR2 DEFAULT NULL
						,   p_query3 IN VARCHAR2 DEFAULT NULL) 
	RETURN CLOB
	IS
		l_envelope 	CLOB;
		l_query1 	VARCHAR2(32767);
		l_query2 	VARCHAR2(32767);
		l_query3 	VARCHAR2(32767);
	BEGIN
		IF p_query1 IS NOT NULL THEN 
			l_query1 := utl_raw.cast_to_varchar2(utl_encode.base64_encode(utl_raw.cast_to_raw(p_query1)));
		END IF;
		IF p_query2 IS NOT NULL THEN 
			l_query2 := utl_raw.cast_to_varchar2(utl_encode.base64_encode(utl_raw.cast_to_raw(p_query2)));
		END IF;
		IF p_query3 IS NOT NULL THEN 
			l_query3 := utl_raw.cast_to_varchar2(utl_encode.base64_encode(utl_raw.cast_to_raw(p_query3)));
		END IF;	

		l_envelope := '<soap:Envelope xmlns:soap="http://www.w3.org/2003/05/soap-envelope" xmlns:pub="http://xmlns.oracle.com/oxp/service/PublicReportService">
						   <soap:Header/>
						   <soap:Body>
						      <pub:runReport>
						         <pub:reportRequest>
						            <pub:attributeFormat>csv</pub:attributeFormat>
						            <pub:parameterNameValues>
						               <!--Zero or more repetitions:-->
						               <pub:item>
						                  <pub:name>query</pub:name>
						                  <pub:values>
						                     <!--Zero or more repetitions:-->
						                     <pub:item>'||l_query1||'</pub:item>
						                  </pub:values>
						               </pub:item>
									   <pub:item>
						                  <pub:name>query2</pub:name>
						                  <pub:values>
						                     <!--Zero or more repetitions:-->
						                     <pub:item>'||l_query2||'</pub:item>
						                  </pub:values>
						               </pub:item>
									   <pub:item>
						                  <pub:name>query3</pub:name>
						                  <pub:values>
						                     <!--Zero or more repetitions:-->
						                     <pub:item>'||l_query2||'</pub:item>
						                  </pub:values>
						               </pub:item>
						            </pub:parameterNameValues>
						            <pub:reportAbsolutePath>/Custom/SASI/SLT_REPORT.xdo</pub:reportAbsolutePath>
						            <pub:sizeOfDataChunkDownload>-1</pub:sizeOfDataChunkDownload>
						         </pub:reportRequest>
						      </pub:runReport>
						   </soap:Body>
						</soap:Envelope>';
	   RETURN l_envelope;
	END get_envelope;

    --
	-- For chunk data download
	-- FUNCTION get_downloadReportChunk_envelope(	p_fileid 		IN VARCHAR2
	-- 										,	p_beginIndex 	IN NUMBER DEFAULT 0
	-- 										,	p_chunk 		IN NUMBER DEFAULT 40
	-- 										,	p_offset		OUT	NUMBER)
	-- RETURN CLOB
	-- IS
	-- 	l_envelope 	CLOB;
	-- BEGIN
	-- 	l_envelope := '<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:v2="http://xmlns.oracle.com/oxp/service/v2">
	-- 	   <soapenv:Header/>
	-- 	   <soapenv:Body>
	-- 		  <v2:downloadReportDataChunk>
	-- 			 <v2:fileID>'||p_fileid||'</v2:fileID>
	-- 			 <v2:beginIdx>'||p_beginIndex||'</v2:beginIdx>
	-- 			 <v2:size>'||p_chunk||'</v2:size>
	-- 		  </v2:downloadReportDataChunk>
	-- 	   </soapenv:Body>
	-- 	</soapenv:Envelope>';
	--    RETURN l_envelope;
	-- END get_downloadReportChunk_envelope;

	--
	FUNCTION make_request_call(	p_user_name 	IN VARCHAR2
							,	p_url			IN VARCHAR2
							,	v_envelope 		IN CLOB
                            ,   p_password in varchar2)
	RETURN CLOB 
	AS
		l_xml           XMLTYPE;
		l_clob          CLOB;
		l_url 			VARCHAR2(4000);
		l_pass			VARCHAR2(255);

	BEGIN
		l_url := p_url||G_SERVICE_URL;
		-- SELECT slt_toolkit_pkg.decrypt_pass(saas_user_pword) INTO l_pass FROM slt_customers WHERE saas_user_name = p_user_name FETCH NEXT 1 ROW ONLY; --CHANGE IT LATER
		apex_web_service.g_request_headers.delete();
		l_xml := apex_web_service.make_request(	p_url                   	=> l_url
											,  	p_action                	=> l_url
											,  	p_version               	=> '1.2'
											,  	p_envelope              	=> v_envelope
											,  	p_transfer_timeout      	=>1800
											,	p_username					=> p_user_name
											--,	p_password					=> l_pass
                                            ,p_password                     => p_password
											 );
											 
		
		IF apex_web_service.g_status_code = 200 THEN	
			l_clob 		:= apex_web_service.parse_xml_clob(	p_xml   => l_xml
														,	p_xpath => '//ns2:runReportReturn/ns2:reportBytes/text()'
														,	p_ns    => 'xmlns:ns2="http://xmlns.oracle.com/oxp/service/PublicReportService"' );
                                                        
      
            -- For chunk data download
			-- g_fileid 	:= apex_web_service.parse_xml_clob(	p_xml   => l_xml
			-- 											,	p_xpath => '//ns2:runReportReturn/ns2:reportFileID/text()'
			-- 											,	p_ns    => 'xmlns:ns2="http://xmlns.oracle.com/oxp/service/PublicReportService"' );
			RETURN l_clob;
            -- insert into gnr_temp values('l_clob '||l_clob);
		ELSE 
			RETURN NULL;
		END IF;
		EXCEPTION WHEN no_data_found THEN
			RAISE_APPLICATION_ERROR(-20001,'Unauthorized user');
	END make_request_call;
   
   --
   PROCEDURE make_request_call(	p_user_name 	IN VARCHAR2
							,	p_url			IN VARCHAR2
							, 	v_envelope 		IN CLOB
                            ,   p_password      IN VARCHAR2)
   IS
		l_url 			VARCHAR2(4000);
		l_pass			VARCHAR2(255);
		l_username		VARCHAR2(255);
	BEGIN	
		l_url := p_url||G_SERVICE_URL;
		SELECT slt_toolkit_pkg.decrypt_pass(saas_user_pword) INTO l_pass FROM slt_customers WHERE saas_user_name = p_user_name;
		apex_web_service.g_request_headers.delete();
		APEX_WEB_SERVICE.MAKE_REQUEST (
					p_url                   	=> l_url
				, 	p_action                	=> l_url
				, 	p_version               	=> '1.2'
				,	p_collection_name   		=> 'SOAP_RES'
				,	p_envelope          		=> v_envelope
				,	p_username					=> l_username
				,	p_password					=> l_pass
				,	p_transfer_timeout  		=> 1800);
    EXCEPTION WHEN no_data_found THEN
			RAISE_APPLICATION_ERROR(-20001,'Unauthorized user');
   END make_request_call;

FUNCTION get_envelope_priv (p_param1 IN VARCHAR2
                          , p_param2 IN VARCHAR2)  RETURN CLOB
IS
     l_envelope clob;
  begin            
        l_envelope := '<soap:Envelope xmlns:soap="http://www.w3.org/2003/05/soap-envelope" xmlns:pub="http://xmlns.oracle.com/oxp/service/PublicReportService">
						   <soap:Header/>
						   <soap:Body>
						      <pub:runReport>
						         <pub:reportRequest>
						            <pub:attributeFormat>csv</pub:attributeFormat>
						            <pub:parameterNameValues>
						               <!--Zero or more repetitions:-->
						               <pub:item>
						                  <pub:name>P_username</pub:name>
						                  <pub:values>
						                     <!--Zero or more repetitions:-->
						                     <pub:item>'||p_param1||'</pub:item>
						                  </pub:values>
						               </pub:item>
									   <pub:item>
						                  <pub:name>P_role_name</pub:name>
						                  <pub:values>
						                     <!--Zero or more repetitions:-->
						                     <pub:item>'||p_param2||'</pub:item>
						                  </pub:values>
						               </pub:item>
						            </pub:parameterNameValues>
						            <pub:reportAbsolutePath>/Custom/SASI/XXUSER_PRIVILIGES_REPORT.xdo</pub:reportAbsolutePath>
						            <pub:sizeOfDataChunkDownload>-1</pub:sizeOfDataChunkDownload>
						         </pub:reportRequest>
						      </pub:runReport>
						   </soap:Body>
						</soap:Envelope>';
    return  l_envelope;
    end get_envelope_priv;
END slt_saas_util_pkg;
/