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
				select
						id,
						label_en,
						string_to_array(label_en,';') as label_en_array
				from
						  @extschema@.c_sub_population
				where
						atomic = false
				)		
		,w2 as	(
				select id, label_en, unnest(label_en_array) as label_en_i from w1
				)
		,w3 as	(
				select w2.*, csp.id as atomic_id from w2
				left join (select * from  @extschema@.c_sub_population where atomic = true) as csp
				on w2.label_en_i = csp.label_en
				)
		select count(*) from w3 where atomic_id is null
		into _check_atomic_id;
		-------------------------------------------------------------
		if _check_atomic_id > 0
		then
			raise exception 'Error 01: fn_etl_import_sub_population_category_mapping: For some of non atomic type in c_sub_population table not exists their atomic type in c_sub_population table!';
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
		/*
		with
		w1 as	(
				select
						id as type_id_non_atomic,
						label_en as type_label_en_non_atomic,
						string_to_array(label_en,';') as type_label_en_array_non_atomic,
						(select array_agg(t.res) from (select generate_series(1,array_length(string_to_array(label_en,';'),1)) res) as t) as type_poradi_non_atomic
				from
						@extschema@.c_sub_population where "atomic" = false
				)
		,w2 as	(
				select
						w1.type_id_non_atomic,
						w1.type_label_en_non_atomic,
						unnest(w1.type_label_en_array_non_atomic) as type_label_en_i_non_atomic,
						unnest(w1.type_poradi_non_atomic) as type_poradi_non_atomic
				from
						w1
				)
		,w3 as	(
				select
						w2.type_id_non_atomic,
						w2.type_label_en_i_non_atomic,
						w2.type_poradi_non_atomic,
						t1.id as type_id_atomic				
				from
						w2
						inner join (select * from @extschema@.c_sub_population where "atomic" = true) as t1
						on w2.type_label_en_i_non_atomic = t1.label_en
				)
		,w4 as	(
				select
						w3.*,
						t1.id as category_id_atomic,
						t1.label_en as category_label_en_atomic
				from
						w3
						inner join	(
									select * from @extschema@.c_sub_population_category
									where sub_population in (select w3.type_id_atomic from w3)
									) as t1
						on w3.type_id_atomic = t1.sub_population
				)
		---------
		,w5 as	(
				select
						id as category_id_non_atomic,
						sub_population as category_sub_population_non_atomic,
						string_to_array(label_en,';') as category_label_en_array_non_atomic,
						(select array_agg(t.res) from (select generate_series(1,array_length(string_to_array(label_en,';'),1)) res) as t) as category_poradi_non_atomic
				from
						@extschema@.c_sub_population_category
				where
						sub_population in (select id from @extschema@.c_sub_population where "atomic" = false)
				)
		,w6 as	(		
				select * from @extschema@.c_sub_population where "atomic" = false
				)
		,w7 as (
				select
						w5.*,
						string_to_array(w6.label_en,';') as type_label_en_non_atomic
				from
						w5
						inner join w6 on w5.category_sub_population_non_atomic = w6.id
				)
		,w8 as	(
				select
						w7.category_id_non_atomic,
						w7.category_sub_population_non_atomic,
						unnest(w7.category_label_en_array_non_atomic) as category_label_en_i_non_atomic,
						unnest(w7.category_poradi_non_atomic) as category_poradi_non_atomic,
						unnest(w7.type_label_en_non_atomic) as type_label_non_atomic
				from
						w7
				)
		,w9 as	(
				select
						w8.category_id_non_atomic,
						w8.category_sub_population_non_atomic,
						w8.category_label_en_i_non_atomic,
						w8.category_poradi_non_atomic,
						w8.type_label_non_atomic,
						csp.id as type_id_atomic
				from
						w8
						inner join (select * from @extschema@.c_sub_population where "atomic" = true) as csp
						on w8.type_label_non_atomic = csp.label_en
				)
		---------
		,w10 as	(
				select w9.*, w4.* from w9 inner join w4
				on w9.category_sub_population_non_atomic = w4.type_id_non_atomic
				and w9.category_label_en_i_non_atomic = w4.category_label_en_atomic
				and w9.category_poradi_non_atomic = w4.type_poradi_non_atomic
				and w9.type_id_atomic = w4.type_id_atomic
				)
		,w11 as (
				select w10.category_id_non_atomic as sub_population_category, w10.category_id_atomic as atomic_category from w10 except
				select sub_population_category, atomic_category from @extschema@.cm_sub_population_category
				)
		insert into @extschema@.cm_sub_population_category(sub_population_category,atomic_category)
		select w11.sub_population_category, w11.atomic_category from w11
		order by w11.sub_population_category, w11.atomic_category;
		*/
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