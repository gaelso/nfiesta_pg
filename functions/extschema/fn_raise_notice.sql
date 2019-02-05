DROP FUNCTION IF EXISTS @extschema@.fn_raise_notice(text);
create or replace function @extschema@.fn_raise_notice(message text) returns boolean as $$
begin
    raise notice '%	%', clock_timestamp(), message;
    return true;
end;
$$ language plpgsql;
--select @extschema@.fn_raise_notice('start of ETL')