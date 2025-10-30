create or replace TRIGGER SLT_CUSTOMERS_T
BEFORE
INSERT OR UPDATE OR DELETE ON slt_customers
FOR EACH ROW
BEGIN
    IF inserting AND :NEW.id IS NULL THEN
        :NEW.id := slt_customers_seq.NEXTVAL;
        :NEW.creation_date := systimestamp;
        :NEW.primary_url := 'N';
	ELSIF updating then
        :NEW.last_update_date := systimestamp;
    END IF;
END;
/