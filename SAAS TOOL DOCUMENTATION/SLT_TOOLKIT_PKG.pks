create or replace PACKAGE BODY slt_toolkit_pkg
AS
	--
	FUNCTION encrypt_pass(p_pass IN VARCHAR2)
	RETURN RAW
	IS
		l_encrypted	RAW(4000);
	BEGIN
		l_encrypted := dbms_crypto.encrypt(	src => 	utl_raw.cast_to_raw(p_pass)
										,	typ	=>	dbms_crypto.DES_CBC_PKCS5
										,	key	=> 	g_key);
		RETURN l_encrypted;
	END encrypt_pass;
	
	--
	FUNCTION decrypt_pass(p_encr IN VARCHAR2)
	RETURN VARCHAR2
	IS
		l_decrypted	VARCHAR2(4000);
	BEGIN
		l_decrypted := utl_raw.cast_to_varchar2(dbms_crypto.decrypt(src => 	p_encr
																,	typ	=>	dbms_crypto.DES_CBC_PKCS5
																,	key	=> 	g_key));
		RETURN l_decrypted;
	END decrypt_pass;
END slt_toolkit_pkg;
/