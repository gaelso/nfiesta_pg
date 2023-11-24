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

-- Function: @extschema@.fn_etl_update_area_domain_category_label(integer, character varying, varchar)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_update_area_domain_category_label(integer, character varying, varchar) CASCADE;

create or replace function @extschema@.fn_etl_update_area_domain_category_label
(
	_area_domain_category	integer,
	_national_language		character varying(2),
	_label					varchar
)
returns text
as
$$
declare
		_res	text;
begin
		if _area_domain_category is null
		then
			raise exception 'Error 01: fn_etl_update_area_domain_category_label: Input argument _area_domain_category must not be NULL!';
		end if;
	
		if _national_language is null
		then
			raise exception 'Error 02: fn_etl_update_area_domain_category_label: Input argument _national_language must not be NULL!';
		end if;
	
		if _label is null
		then
			raise exception 'Error 03: fn_etl_update_area_domain_category_label: Input argument _label must not be NULL!';
		end if;
		-----------------------------------------
		if	(
			select count(cadc.*) is distinct from 1
			from @extschema@.c_area_domain_category as cadc
			where cadc.id = _area_domain_category
			)
		then
			raise exception 'Error 04: fn_etl_update_area_domain_category_label: Input argument _area_domain_category (ID) = % is not present in c_area_domain_category table!',_area_domain_category;
		end if;
		-----------------------------------------
		if _national_language = 'en'::varchar
		then
			update @extschema@.c_area_domain_category set label_en = _label where id = _area_domain_category;
		else
			update @extschema@.c_area_domain_category set label = _label where id = _area_domain_category;
		end if;
		-----------------------------------------
		_res := concat('The label of area domain category [c_area_domain_category.id = ',_area_domain_category,'] for language element = "',_national_language,'" was changed.');
		-----------------------------------------
		return _res;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_update_area_domain_category_label(integer, character varying, varchar) is
'The tunction updates an area domain category label in c_area_domain_category table for given area domain category.';

grant execute on function @extschema@.fn_etl_update_area_domain_category_label(integer, character varying, varchar) to public;