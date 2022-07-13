--
-- Copyright 2017, 2022 ÚHÚL
--
-- Licensed under the EUPL, Version 1.2 or – as soon they will be approved by the European Commission - subsequent versions of the EUPL (the "Licence");
-- You may not use this work except in compliance with the Licence.
-- You may obtain a copy of the Licence at:
--
-- https://joinup.ec.europa.eu/software/page/eupl
--
-- Unless required by applicable law or agreed to in writing, software distributed under the Licence is distributed on an "AS IS" basis,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the Licence for the specific language governing permissions and limitations under the Licence.
--

-- Function: @extschema@.fn_etl_get_target_variable()

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_get_target_variable() CASCADE;

create or replace function @extschema@.fn_etl_get_target_variable()
returns table
(
	id			integer,
	metadata	json
)
as
$$
declare
begin
		return query	
		select ctv.id, ctv.metadata from @extschema@.c_target_variable as ctv
		order by ctv.id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_get_target_variable() is
'Function returns records from table c_target_variable.';

grant execute on function @extschema@.fn_etl_get_target_variable() to public;
