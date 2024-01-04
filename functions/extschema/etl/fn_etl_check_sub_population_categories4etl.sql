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

-- Function: @extschema@.fn_etl_check_sub_population_categories4etl(integer, json)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_check_sub_population_categories4etl(integer, json) CASCADE;

create or replace function @extschema@.fn_etl_check_sub_population_categories4etl
(
	_sub_population				integer,
	_sub_population_category	json
)
returns table
(
	id						integer,
	sub_population_category	integer[],
	etl_id					integer,
	label					character varying,
	description				text,
	label_en				character varying,
	description_en			text,
	check_label_en			boolean
)
as
$$
declare
		_check_count_categories				integer;
		_check_count_elements				integer;
		_check_count_categories_distinct	integer;
		_check_count_label_en_distinct		integer;
begin	
		if _sub_population is null
		then
			raise exception 'Error 01: fn_etl_check_sub_population_categories4etl: Input argument _sub_population must not be NULL!';
		end if;
	
		if _sub_population_category is null
		then
			raise exception 'Error 02: fn_etl_check_sub_population_categories4etl: Input argument _sub_population_category must not be NULL!';
		end if;
		---------------------------------------------------
		select count(cspc.*) from @extschema@.c_sub_population_category as cspc
		where cspc.sub_population = _sub_population
		into _check_count_categories;
		---------------------------------------------------
		with
		w1 as	(
				select _sub_population_category as res
				)
		,w2 as	(
				select json_array_elements(w1.res) from w1
				)
		select count(w2.*) from w2
		into _check_count_elements;
		---------------------------------------------------
		if _check_count_categories is distinct from _check_count_elements
		then
			raise exception 'Error 03: fn_etl_check_sub_population_categories4etl: Count elements in input argument _sub_population_category is not equal count of categories of input sub population [ID = %] in target c_sub_population_category table!',_sub_population;
		end if;
		---------------------------------------------------
		select count(t.*) from
		(select distinct cspc.label_en from @extschema@.c_sub_population_category as cspc
		where cspc.sub_population = _sub_population) as t
		into _check_count_categories_distinct;
		---------------------------------------------------
		if _check_count_categories is distinct from _check_count_categories_distinct
		then
			raise exception 'Error 04: fn_etl_check_sub_population_categories4etl: English label of categories of input sub population [ID = %] in target c_sub_population_category table is not unique!',_sub_population;
		end if;
		---------------------------------------------------
		with
		w1 as	(
				select _sub_population_category as res
				)
		,w2 as	(
				select json_array_elements(w1.res) as res from w1
				)
		,w3 as	(
				select (res->>'label_en')::varchar as label_en from	w2
				)
		select count(t.*) from
		(select distinct w3.label_en from w3) as t
		into _check_count_label_en_distinct;
		---------------------------------------------------
		if _check_count_elements is distinct from _check_count_label_en_distinct
		then
			raise exception 'Error 05: fn_etl_check_sub_population_categories4etl: English label of categories of input argument _sub_population_category = % is not unique!',_sub_population_category;
		end if;	
		--------------------------------------------------	
		return query
		with
		w1a as	(
				select _sub_population_category as res
				)
		,w2a as	(
				select json_array_elements(w1a.res) as res from w1a
				)
		,w3a as	(
				select
						(res->>'id')::integer as id_ordering_source,
						replace(replace((res->>'sub_population_category')::varchar,'[',''),']','') as sub_population_category_source,
						(res->>'label_en')::varchar as label_en_source
				from
						w2a
				)
		,w4a as	(
				select
						w3a.id_ordering_source,
						(string_to_array(w3a.sub_population_category_source,','))::integer[] as sub_population_category_source,
						w3a.label_en_source,
						string_to_array(replace(lower(w3a.label_en_source),' ',''),';') as label_en_source4compare
				from
						w3a
				)
		---------------------
		,w1b as	(
				select
						cspc.id as etl_id,
						cspc.sub_population,
						cspc.label as label_target,
						cspc.description as description_target,
						cspc.label_en as label_en_target,
						cspc.description_en as description_en_target,
						string_to_array(replace(lower(cspc.label_en),' ',''),';') as label_en_target4compare
				from
						@extschema@.c_sub_population_category as cspc
				where
						cspc.sub_population = _sub_population
				)
		---------------------
		,w1 as 	(
				select w1b.*, w4a.* from w1b cross join w4a
				)
		,w2 as	(
				select w1.*, true as check_label_en from w1
				where @extschema@.fn_etl_array_compare(w1.label_en_source4compare,w1.label_en_target4compare)
				)
		,w3 as	(
				select
						w2.id_ordering_source,
						w2.sub_population_category_source,
						w2.etl_id,
						w2.label_target as label,
						w2.description_target as description,
						w2.label_en_target as label_en,
						w2.description_en_target as description_en,
						w2.check_label_en
				from
						w2
				)
		,w4 as	(
				select
						w4a.id_ordering_source as id,
						w4a.sub_population_category_source as sub_population_category,
						w3.etl_id,
						w3.label,
						w3.description,
						w3.label_en,
						w3.description_en,
						w3.check_label_en
				from
						w4a left join w3
				on
						w4a.id_ordering_source = w3.id_ordering_source
				and		w4a.sub_population_category_source = w3.sub_population_category_source
				)
		select w4.* from w4 order by w4.id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_check_sub_population_categories4etl(integer, json) is
'The function returns records of sub population categories for given input sub population with inforamtion if input label of sub population category was paired in target DB or not.';

grant execute on function @extschema@.fn_etl_check_sub_population_categories4etl(integer, json) to public;