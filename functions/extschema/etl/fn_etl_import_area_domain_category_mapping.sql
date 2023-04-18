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

-- Function: @extschema@.fn_etl_import_area_domain_category_mapping(json)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_import_area_domain_category_mapping(json) CASCADE;

create or replace function @extschema@.fn_etl_import_area_domain_category_mapping
(
	_adc_mapping	json
)
returns text
as
$$
declare
		_max_id_cm_area_domain_category		integer;
		_check_atomic_id					integer;
		_res								text;
begin
		-------------------------------------------------------------
		_max_id_cm_area_domain_category := (select coalesce(max(id),0) from @extschema@.cm_area_domain_category);
		-------------------------------------------------------------
		with
		w1 as	(
				select json_array_elements(_adc_mapping) as s
				)
		,w2 as	(
				select
						(s->>'area_domain_category_non_atomic')::integer	as area_domain_category_non_atomic,
						(s->>'area_domain_category_atomic')::integer		as area_domain_category_atomic
				from w1
				)
		,w3 as	(-- NON ATOMIC TYPE for inserting non atomic category
				select distinct cadc1.area_domain from @extschema@.c_area_domain_category as cadc1
				where cadc1.id in (select w2.area_domain_category_non_atomic from w2)
				)
		,w4 as	(-- ATOMIC TYPE for inserting atomic category
				select distinct cadc2.area_domain from @extschema@.c_area_domain_category as cadc2
				where cadc2.id in (select w2.area_domain_category_atomic from w2)
				)
		,w5 as	(
				select
						cad1.id,
						cad1.label_en,
						string_to_array(cad1.label_en,';') as label_en_array
				from
						@extschema@.c_area_domain as cad1
				where
						cad1.id in (select w3.area_domain from w3)
				)		
		,w6 as	(
				select w5.id, w5.label_en, unnest(w5.label_en_array) as label_en_i from w5
				)
		,w7 as	(
				select w6.*, cad3.id as atomic_id from w6
				left join (select cad2.* from @extschema@.c_area_domain as cad2 where cad2.id in (select w4.area_domain from w4)) as cad3
				on w6.label_en_i = cad3.label_en
				)
		select count(w7.*) from w7 where w7.atomic_id is null
		into _check_atomic_id;
		-------------------------------------------------------------
		if _check_atomic_id > 0
		then
			raise exception 'Error 01: fn_etl_import_area_domain_category_mapping: For some of inserting non atomic category into cm_area_domain_category table not exists their atomic type in c_area_domain table!';
		end if;
		-------------------------------------------------------------
		-- adding data into cm_area_domain_category
		with
		w1 as	(
				select json_array_elements(_adc_mapping) as s
				)
		,w2 as	(
				select
						(s->>'area_domain_category_non_atomic')::integer	as area_domain_category,
						(s->>'area_domain_category_atomic')::integer		as atomic_category
				from w1
				)
		,w3 as (
				select w2.area_domain_category, w2.atomic_category from w2 except
				select t1.area_domain_category, t1.atomic_category from @extschema@.cm_area_domain_category as t1
				)
		insert into @extschema@.cm_area_domain_category(area_domain_category,atomic_category)
		select w3.area_domain_category, w3.atomic_category from w3
		order by w3.area_domain_category, w3.atomic_category;
		-------------------------------------------------------------
		-------------------------------------------------------------
		_res := concat('The ',(select count(*) from @extschema@.cm_area_domain_category where id > _max_id_cm_area_domain_category),' new records were inserted into cm_area_domain_category table.');
		-------------------------------------------------------------
		return _res;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_import_area_domain_category_mapping(json) is
'Function inserts a new records into table cm_area_domain_category.';

grant execute on function @extschema@.fn_etl_import_area_domain_category_mapping(json) to public;