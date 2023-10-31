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

-- Function: @extschema@.fn_etl_update_sub_population_description(integer, character varying, text)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_update_sub_population_description(integer, character varying, text) CASCADE;

create or replace function @extschema@.fn_etl_update_sub_population_description
(
	_sub_population		integer,
	_national_language	character varying(2),
	_description		text
)
returns text
as
$$
declare
		_res	text;
begin
		if _sub_population is null
		then
			raise exception 'Error 01: fn_etl_update_sub_population_description: Input argument _sub_population must not be NULL!';
		end if;
	
		if _national_language is null
		then
			raise exception 'Error 02: fn_etl_update_sub_population_description: Input argument _national_language must not be NULL!';
		end if;
	
		if _description is null
		then
			raise exception 'Error 03: fn_etl_update_sub_population_description: Input argument _description must not be NULL!';
		end if;
		-----------------------------------------
		if	(
			select count(csp.*) is distinct from 1
			from @extschema@.c_sub_population as csp
			where csp.id = _sub_population
			)
		then
			raise exception 'Error 04: fn_etl_update_sub_population_description: Input argument _sub_population (ID) = % is not present in c_sub_population table!',_sub_population;
		end if;
		-----------------------------------------
		if _national_language = 'en'::varchar
		then
			update @extschema@.c_sub_population set description_en = _description where id = _sub_population;
		else
			update @extschema@.c_sub_population set description = _description where id = _sub_population;
		end if;
		-----------------------------------------
		_res := concat('The description of sub population [c_sub_population.id = ',_sub_population,'] for language element = "',_national_language,'" was changed.');
		-----------------------------------------
		return _res;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_update_sub_population_description(integer, character varying, text) is
'The tunction updates a sub population description in c_sub_population table for given sub population.';

grant execute on function @extschema@.fn_etl_update_sub_population_description(integer, character varying, text) to public;