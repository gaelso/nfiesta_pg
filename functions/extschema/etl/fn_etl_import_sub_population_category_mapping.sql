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

-- Function: @extschema@.fn_etl_import_sub_population_category_mapping(json)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_import_sub_population_category_mapping(json) CASCADE;

create or replace function @extschema@.fn_etl_import_sub_population_category_mapping
(
	_spc_mapping	json
)
returns text
as
$$
declare
		_max_id_cm_sub_population_category	integer;
		_check_atomic_id					integer;
		_res								text;
begin
		-------------------------------------------------------------
		_max_id_cm_sub_population_category := (select coalesce(max(id),0) from @extschema@.cm_sub_population_category);
		-------------------------------------------------------------
		with
		w1 as	(
				select json_array_elements(_spc_mapping) as s
				)
		,w2 as	(
				select
						(s->>'sub_population_category_non_atomic')::integer	as sub_population_category_non_atomic,
						(s->>'sub_population_category_atomic')::integer		as sub_population_category_atomic
				from w1
				)
		,w3 as	(-- NON ATOMIC TYPE for inserting non atomic category
				select distinct cspc1.sub_population from @extschema@.c_sub_population_category as cspc1
				where cspc1.id in (select w2.sub_population_category_non_atomic from w2)
				)
		,w4 as	(-- ATOMIC TYPE for inserting atomic category
				select distinct cspc2.sub_population from @extschema@.c_sub_population_category as cspc2
				where cspc2.id in (select w2.sub_population_category_atomic from w2)
				)
		,w5 as	(
				select
						csp1.id,
						csp1.label_en,
						string_to_array(csp1.label_en,';') as label_en_array
				from
						@extschema@.c_sub_population as csp1
				where
						csp1.id in (select w3.sub_population from w3)
				)		
		,w6 as	(
				select w5.id, w5.label_en, unnest(w5.label_en_array) as label_en_i from w5
				)
		,w7 as	(
				select w6.*, csp3.id as atomic_id from w6
				left join (select csp2.* from @extschema@.c_sub_population as csp2 where csp2.id in (select w4.sub_population from w4)) as csp3
				on w6.label_en_i = csp3.label_en
				)
		select count(w7.*) from w7 where w7.atomic_id is null
		into _check_atomic_id;
		-------------------------------------------------------------
		if _check_atomic_id > 0
		then
			raise exception 'Error 01: fn_etl_import_sub_population_category_mapping: For some of inserting non atomic category into cm_sub_population_category table not exists their atomic type in c_sub_population table!';
		end if;
		-------------------------------------------------------------
		-- adding data into cm_sub_population_category
		with
		w1 as	(
				select json_array_elements(_spc_mapping) as s
				)
		,w2 as	(
				select
						(s->>'sub_population_category_non_atomic')::integer	as sub_population_category,
						(s->>'sub_population_category_atomic')::integer		as atomic_category
				from w1
				)
		,w3 as (
				select w2.sub_population_category, w2.atomic_category from w2 except
				select t1.sub_population_category, t1.atomic_category from @extschema@.cm_sub_population_category as t1
				)
		insert into @extschema@.cm_sub_population_category(sub_population_category,atomic_category)
		select w3.sub_population_category, w3.atomic_category from w3
		order by w3.sub_population_category, w3.atomic_category;
		-------------------------------------------------------------
		-------------------------------------------------------------
		_res := concat('The ',(select count(*) from @extschema@.cm_sub_population_category where id > _max_id_cm_sub_population_category),' new records were inserted into cm_sub_population_category table.');
		-------------------------------------------------------------
		return _res;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_import_sub_population_category_mapping(json) is
'Function inserts a new records into table cm_sub_population_category.';

grant execute on function @extschema@.fn_etl_import_sub_population_category_mapping(json) to public;