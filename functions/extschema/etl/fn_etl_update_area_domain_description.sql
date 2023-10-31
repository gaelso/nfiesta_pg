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

-- Function: @extschema@.fn_etl_update_area_domain_description(integer, character varying, text)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_update_area_domain_description(integer, character varying, text) CASCADE;

create or replace function @extschema@.fn_etl_update_area_domain_description
(
	_area_domain		integer,
	_national_language	character varying(2),
	_description		text
)
returns text
as
$$
declare
		_res	text;
begin
		if _area_domain is null
		then
			raise exception 'Error 01: fn_etl_update_area_domain_description: Input argument _area_domain must not be NULL!';
		end if;
	
		if _national_language is null
		then
			raise exception 'Error 02: fn_etl_update_area_domain_description: Input argument _national_language must not be NULL!';
		end if;
	
		if _description is null
		then
			raise exception 'Error 03: fn_etl_update_area_domain_description: Input argument _description must not be NULL!';
		end if;
		-----------------------------------------
		if	(
			select count(cad.*) is distinct from 1
			from @extschema@.c_area_domain as cad
			where cad.id = _area_domain
			)
		then
			raise exception 'Error 04: fn_etl_update_area_domain_description: Input argument _area_domain (ID) = % is not present in c_area_domain table!',_area_domain;
		end if;
		-----------------------------------------
		if _national_language = 'en'::varchar
		then
			update @extschema@.c_area_domain set description_en = _description where id = _area_domain;
		else
			update @extschema@.c_area_domain set description = _description where id = _area_domain;
		end if;
		-----------------------------------------
		_res := concat('The description of area domain [c_area_domain.id = ',_area_domain,'] for language element = "',_national_language,'" was changed.');
		-----------------------------------------
		return _res;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_update_area_domain_description(integer, character varying, text) is
'The tunction updates an area domain description in c_area_domain table for given area domain.';

grant execute on function @extschema@.fn_etl_update_area_domain_description(integer, character varying, text) to public;