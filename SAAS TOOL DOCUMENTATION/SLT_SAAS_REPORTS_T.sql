create or replace TRIGGER "SLT_SAAS_REPORTS_T" 
before
insert or update or delete on "SLT_SAAS_REPORTS"
for each row
begin
    if inserting then
        :new.ID            := SLT_SAAS_REPORTS_SEQ.nextval;
        :new.CREATED_DATE  := SYSTIMESTAMP;
    elsif updating then
        :new.MODIFIED_DATE := SYSTIMESTAMP;
    end if;
end;
/