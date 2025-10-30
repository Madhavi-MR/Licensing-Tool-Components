create or replace TRIGGER SLT_ERROR_LOG_T
BEFORE
INSERT OR DELETE OR UPDATE ON SLT_ERROR_LOG
FOR EACH ROW
BEGIN
    if inserting then
        :new.ID := SLT_ERROR_LOG_SEQ.nextval;
        :new.ERROR_TIMSTAMP := SYSTIMESTAMP;
    end if;
END;
/