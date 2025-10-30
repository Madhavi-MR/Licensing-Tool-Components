create or replace TRIGGER slt_terminated_users_T     
BEFORE                                        
INSERT ON slt_terminated_users   
FOR EACH ROW                                  
BEGIN                                         
    IF inserting AND :NEW.id IS NULL THEN     
        :NEW.id := slt_terminated_users_seq.NEXTVAL; 
        :NEW.last_update_date := systimestamp;  
    END IF;                                   
END;
/