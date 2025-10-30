create or replace PACKAGE slt_toolkit_pkg
AS 
    g_key   RAW(4000)   := utl_raw.cast_to_raw('A1B2C3D4E5F6G7');

	FUNCTION	encrypt_pass(p_pass IN VARCHAR2)	RETURN RAW;
	FUNCTION	decrypt_pass(p_encr	IN VARCHAR2)	RETURN VARCHAR2;
END slt_toolkit_pkg;
/