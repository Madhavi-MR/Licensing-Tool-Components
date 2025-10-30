create or replace TRIGGER SLT_DAILY_COST_T
BEFORE
INSERT OR UPDATE OR DELETE ON slt_daily_cost
FOR EACH ROW
BEGIN
    IF inserting AND :NEW.id IS NULL THEN
        :NEW.id := slt_daily_cost_seq.NEXTVAL;
        :NEW.date_recorded := systimestamp;
    END IF;
END;
/