create or replace TRIGGER SLT_APP_USERS_T  
BEFORE  
INSERT OR UPDATE OR DELETE ON slt_app_users 
FOR EACH ROW  
BEGIN  
    IF inserting AND :NEW.id IS NULL THEN  
        :NEW.id := slt_app_users_seq.NEXTVAL;  
        :NEW.creation_date := systimestamp;  
	ELSIF updating then
        :NEW.last_update_date := systimestamp;
    END IF;  
END;
/