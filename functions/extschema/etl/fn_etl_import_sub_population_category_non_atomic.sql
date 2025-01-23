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

-- Function: @extschema@.fn_etl_import_sub_population_category_non_atomic(integer, integer, integer[], integer[], integer[])

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_import_sub_population_category_non_atomic() CASCADE;

create or replace function @extschema@.fn_etl_import_sub_population_category_non_atomic
(
	_id_order									    integer,
	_t_etl_sub_population__etl_id				    integer,
	_id_order_categories						    integer[],
	_t_etl_sub_population__etl_id_atomic			integer[],
	_t_etl_sub_population_category__etl_id__atomic	integer[]
)
returns table
(
	id		integer,
	etl_id	integer
)
as
$$
declare
	_array_label			varchar[];
	_array_description		text[];
	_array_label_en			varchar[];
	_array_description_en	text[];
	_etl_id					integer;
begin
	if _id_order is null
	then
		raise exception 'Error 01: fn_etl_import_sub_population_category_non_atomic: Input argument _id_order must not be NULL!';
	end if;

	if _t_etl_sub_population__etl_id is null
	then
		raise exception 'Error 02: fn_etl_import_sub_population_category_non_atomic: Input argument _t_etl_sub_population__etl_id must not be NULL!';
	end if;

	if _id_order_categories is null
	then
		raise exception 'Error 03: fn_etl_import_sub_population_category_non_atomic: Input argument _id_order_categories must not be NULL!';
	end if;

	if _t_etl_sub_population_category__etl_id__atomic is null
	then
		raise exception 'Error 04: fn_etl_import_sub_population_category_non_atomic: Input argument _t_etl_sub_population_category__etl_id__atomic must not be NULL!';
	end if;

	if array_length(_id_order_categories,1) <= 1
	then
		raise exception 'Error 05: fn_etl_import_sub_population_category_non_atomic: Input argument _id_order_categories must contains two or more elements!';
	end if;

	if array_length(_t_etl_sub_population_category__etl_id__atomic,1) <= 1
	then
		raise exception 'Error 06: fn_etl_import_sub_population_category_non_atomic: Input argument _t_etl_sub_population_category__etl_id__atomic is not non atomically category!';
	end if;

	with
	w1 as	(
			select
					cspc.id,
					cspc.label,
					cspc.description,
					cspc.label_en,
					cspc.description_en
			from
					@extschema@.c_sub_population_category as cspc
			where
					cspc.sub_population in (select unnest(_t_etl_sub_population__etl_id_atomic))
			)
	,w2 as	(
			select
					unnest(_id_order_categories) as id_order_categories,
					unnest(_t_etl_sub_population_category__etl_id__atomic) as t_etl_sub_population_category__etl_id__atomic
			)
	,w3 as	(
			select w2.*, w1.* from w2 inner join w1 on w2.t_etl_sub_population_category__etl_id__atomic = w1.id
			)
	select
			array_agg(w3.label order by w3.id_order_categories) as label,
			array_agg(w3.description order by w3.id_order_categories) as description,
			array_agg(w3.label_en order by w3.id_order_categories) as label_en,
			array_agg(w3.description_en order by w3.id_order_categories) as description_en
	from
			w3
	into
			_array_label,
			_array_description,
			_array_label_en,
			_array_description_en;
		
	if array_length(_array_label_en,1) != array_length(_t_etl_sub_population_category__etl_id__atomic,1)
	then
		raise exception 'Error 07: fn_etl_import_sub_population_category_non_atomic: For some of element in input argument _t_etl_sub_population_category__etl_id__atomic not founded record in c_sub_population_category table!';
	end if;
		
	insert into @extschema@.c_sub_population_category(sub_population,label,description,label_en,description_en)
	select
			_t_etl_sub_population__etl_id,
			(array_to_string(_array_label,';'))::varchar,
			(array_to_string(_array_description,';'))::text,
			(array_to_string(_array_label_en,';'))::varchar,
			(array_to_string(_array_description_en,';'))::text
	returning c_sub_population_category.id
	into _etl_id;

	return query select _id_order, _etl_id;
	
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_import_sub_population_category_non_atomic(integer, integer, integer[], integer[], integer[]) is
'Function inserts a record into table c_sub_population_category based on given parameters.';

grant execute on function @extschema@.fn_etl_import_sub_population_category_non_atomic(integer, integer, integer[], integer[], integer[]) to public;