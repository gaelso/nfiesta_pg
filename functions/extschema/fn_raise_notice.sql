DROP FUNCTION IF EXISTS analytical.fn_raise_notice(text);
create or replace function analytical.fn_raise_notice(message text) returns boolean as $$
begin
    raise notice '%	%', clock_timestamp(), message;
    return true;
end;
$$ language plpgsql;
--select analytical.fn_raise_notice('start of ETL')