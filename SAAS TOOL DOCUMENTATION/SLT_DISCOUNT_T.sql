create or replace trigger "SLT_DISCOUNT_T"
before
insert or update or delete on "SLT_DISCOUNT"
for each row
begin
    if updating THEN
        :new.last_update_date := systimestamp;
    end if;
end;
/