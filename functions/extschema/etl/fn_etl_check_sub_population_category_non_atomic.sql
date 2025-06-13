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

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_check_sub_population_category_non_atomic(json) CASCADE;

create or replace function @extschema@.fn_etl_check_sub_population_category_non_atomic
(
	_categories json
)
returns json
as
$$
declare
	_check_count_of_categories_input				integer;
	_check_count_of_categories_target_db			integer;
	_check_count_of_categories_after_inner_join		integer;
	_check_count									integer;
	_res											json;
begin
	if _categories is null
	then
		raise exception 'Error 01: fn_etl_check_sub_population_category_non_atomic: Input argument _categories must not be NULL!';
	end if;

	with
	w1 as	(select json_array_elements(_categories) as res)
	,w2 as	(
			select
					(w1.res->>'id_order')::integer as id_order,
					(w1.res->>'t_etl_sub_population__id')::integer as t_etl_sub_population__id,
					(w1.res->>'t_etl_sub_population__etl_id')::integer as t_etl_sub_population__etl_id,
					(w1.res->>'sub_population_category__atomic')::integer as sub_population_category__atomic,
					(w1.res->>'id_order_categories')::integer as id_order_categories,
					(w1.res->>'t_etl_sub_population__id__atomic')::integer as t_etl_sub_population__id__atomic,
					(w1.res->>'t_etl_sub_population__etl_id__atomic')::integer as t_etl_sub_population__etl_id__atomic,
					(w1.res->>'t_etl_sub_population_category__id__atomic')::integer as t_etl_sub_population_category__id__atomic,
					(w1.res->>'t_etl_sub_population_category__etl_id__atomic')::integer as t_etl_sub_population_category__etl_id__atomic
			from
					w1
			)			
	,w3 as	(
			select
					w2.id_order,
					w2.t_etl_sub_population__id,
					w2.t_etl_sub_population__etl_id,
					array_agg(w2.sub_population_category__atomic order by w2.id_order_categories) as id_order_categories,
					array_agg(w2.id_order_categories order by w2.id_order_categories) as id_order_categories,
					array_agg(w2.t_etl_sub_population__id__atomic order by w2.id_order_categories) as t_etl_sub_population__id__atomic,
					array_agg(w2.t_etl_sub_population__etl_id__atomic order by w2.id_order_categories) as t_etl_sub_population__etl_id__atomic,
					array_agg(w2.t_etl_sub_population_category__id__atomic order by w2.id_order_categories) as t_etl_sub_population_category__id__atomic,
					array_agg(w2.t_etl_sub_population_category__etl_id__atomic order by w2.id_order_categories) as t_etl_sub_population_category__etl_id__atomic
			from
					w2 group by w2.id_order, w2.t_etl_sub_population__id, w2.t_etl_sub_population__etl_id
			)			
	---------
	,w4 as	(
			select cmspc.sub_population_category, count(cmspc.atomic_category) as count_atomic_category
			from @extschema@.cm_sub_population_category as cmspc
			group by cmspc.sub_population_category
			)
	,w5 as	(
			select w4.* from w4 where w4.count_atomic_category = (select max(w2.id_order_categories) from w2) 
			)
	,w6 as	(
			select cmspc.* from @extschema@.cm_sub_population_category as cmspc
			where cmspc.sub_population_category in (select w5.sub_population_category from w5)
			)
	,w7 as	(
			select
					w6.sub_population_category,		-- ne-atomicka kategorie
					w6.atomic_category,				-- atomicke kategorie tvorici ne-atomickou kategorii
					cspc1.sub_population as spc_sp,	-- ne-atomicky typ
					cspc2.sub_population as ac_sp		-- atomicke typy tvorici ne-atomicky typ
			from
					w6
					-- kategorie potrebuju dostat na typy
					inner join @extschema@.c_sub_population_category as cspc1 on w6.sub_population_category = cspc1.id
					inner join @extschema@.c_sub_population_category as cspc2 on w6.atomic_category = cspc2.id
			)
	,w8 as	(
			select w7.* from w7 where w7.spc_sp = (select distinct w3.t_etl_sub_population__etl_id from w3)
			)
	,w9 as	(
			select
					w8.sub_population_category,
					array_agg(w8.atomic_category order by w8.ac_sp) as atomic_category,
					array_agg(w8.spc_sp order by w8.ac_sp) as spc_sp,
					array_agg(w8.ac_sp order by w8.ac_sp) as ac_sp
			from
					w8 group by w8.sub_population_category
			)
	---------
	,w10 as	(select 1 as id4join, count(w3.*) as count_of_categories_input from w3)
	,w11 as	(select 1 as id4join, count(w9.*) as count_of_categories_target_db from w9)
	---------
	select w10.count_of_categories_input, w11.count_of_categories_target_db
	from w10 inner join w11 on w10.id4join = w11.id4join
	into
		_check_count_of_categories_input,
		_check_count_of_categories_target_db;
	
	if _check_count_of_categories_input != _check_count_of_categories_target_db
	then
		raise exception 'Error 02: fn_etl_check_sub_population_category_non_atomic: Input argument _categories not contains the equal count of non atomically categories in target DB for given non atomically type!';
	end if;

	with
	w1 as	(select json_array_elements(_categories) as res)
	,w2 as	(
			select
					(w1.res->>'id_order')::integer as id_order,
					(w1.res->>'t_etl_sub_population__id')::integer as t_etl_sub_population__id,
					(w1.res->>'t_etl_sub_population__etl_id')::integer as t_etl_sub_population__etl_id,
					(w1.res->>'sub_population_category__atomic')::integer as sub_population_category__atomic,
					(w1.res->>'id_order_categories')::integer as id_order_categories,
					(w1.res->>'t_etl_sub_population__id__atomic')::integer as t_etl_sub_population__id__atomic,
					(w1.res->>'t_etl_sub_population__etl_id__atomic')::integer as t_etl_sub_population__etl_id__atomic,
					(w1.res->>'t_etl_sub_population_category__id__atomic')::integer as t_etl_sub_population_category__id__atomic,
					(w1.res->>'t_etl_sub_population_category__etl_id__atomic')::integer as t_etl_sub_population_category__etl_id__atomic
			from
					w1
			)			
	,w3 as	(
			select
					w2.id_order,
					w2.t_etl_sub_population__id,
					w2.t_etl_sub_population__etl_id,
					array_agg(w2.sub_population_category__atomic order by w2.id_order_categories) as id_order_categories,
					array_agg(w2.id_order_categories order by w2.id_order_categories) as id_order_categories,
					array_agg(w2.t_etl_sub_population__id__atomic order by w2.id_order_categories) as t_etl_sub_population__id__atomic,
					array_agg(w2.t_etl_sub_population__etl_id__atomic order by w2.id_order_categories) as t_etl_sub_population__etl_id__atomic,
					array_agg(w2.t_etl_sub_population_category__id__atomic order by w2.id_order_categories) as t_etl_sub_population_category__id__atomic,
					array_agg(w2.t_etl_sub_population_category__etl_id__atomic order by w2.id_order_categories) as t_etl_sub_population_category__etl_id__atomic
			from
					w2 group by w2.id_order, w2.t_etl_sub_population__id, w2.t_etl_sub_population__etl_id
			)			
	---------
	,w4 as	(
			select cmspc.sub_population_category, count(cmspc.atomic_category) as count_atomic_category
			from @extschema@.cm_sub_population_category as cmspc
			group by cmspc.sub_population_category
			)
	,w5 as	(
			select w4.* from w4 where w4.count_atomic_category = (select max(w2.id_order_categories) from w2) 
			)
	,w6 as	(
			select cmspc.* from @extschema@.cm_sub_population_category as cmspc
			where cmspc.sub_population_category in (select w5.sub_population_category from w5)
			)
	,w7 as	(
			select
					w6.sub_population_category,		-- ne-atomicka kategorie
					w6.atomic_category,				-- atomicke kategorie tvorici ne-atomickou kategorii
					cspc1.sub_population as spc_sp,	-- ne-atomicky typ
					cspc2.sub_population as ac_sp		-- atomicke typy tvorici ne-atomicky typ
			from
					w6
					-- kategorie potrebuju dostat na typy
					inner join @extschema@.c_sub_population_category as cspc1 on w6.sub_population_category = cspc1.id
					inner join @extschema@.c_sub_population_category as cspc2 on w6.atomic_category = cspc2.id
			)
	,w8 as	(
			select w7.* from w7 where w7.spc_sp = (select distinct w3.t_etl_sub_population__etl_id from w3)
			)
	,w9 as	(
			select
					w8.sub_population_category,
					array_agg(w8.atomic_category order by w8.ac_sp) as atomic_category,
					array_agg(w8.spc_sp order by w8.ac_sp) as spc_sp,
					array_agg(w8.ac_sp order by w8.ac_sp) as ac_sp
			from
					w8 group by w8.sub_population_category
			)
	---------
	,w10 as	(
			select w3.* from w3 inner join w9
			on @extschema@.fn_etl_array_compare(w3.t_etl_sub_population__etl_id__atomic,w9.ac_sp)
			and @extschema@.fn_etl_array_compare(w3.t_etl_sub_population_category__etl_id__atomic,w9.atomic_category)
			)
	select count(w10.*) from w10 into _check_count_of_categories_after_inner_join;

	if _check_count_of_categories_after_inner_join != _check_count_of_categories_input
	then
		raise exception 'Error 03: fn_etl_check_sub_population_category_non_atomic: The non atomically categories in input argument _categories are not equal with non atomically categories in target DB for given non atomically type!';
	end if;

	with
	w1 as	(select json_array_elements(_categories) as res)
	,w2 as	(
			select
					(w1.res->>'id_order')::integer as id_order,
					(w1.res->>'t_etl_sub_population__id')::integer as t_etl_sub_population__id,
					(w1.res->>'t_etl_sub_population__etl_id')::integer as t_etl_sub_population__etl_id,
					(w1.res->>'sub_population_category__atomic')::integer as sub_population_category__atomic,
					(w1.res->>'id_order_categories')::integer as id_order_categories,
					(w1.res->>'t_etl_sub_population__id__atomic')::integer as t_etl_sub_population__id__atomic,
					(w1.res->>'t_etl_sub_population__etl_id__atomic')::integer as t_etl_sub_population__etl_id__atomic,
					(w1.res->>'t_etl_sub_population_category__id__atomic')::integer as t_etl_sub_population_category__id__atomic,
					(w1.res->>'t_etl_sub_population_category__etl_id__atomic')::integer as t_etl_sub_population_category__etl_id__atomic
			from
					w1
			)			
	,w3 as	(
			select
					w2.id_order,
					w2.t_etl_sub_population__id,
					w2.t_etl_sub_population__etl_id,
					array_agg(w2.sub_population_category__atomic order by w2.id_order_categories) as sub_population_category__atomic,
					array_agg(w2.id_order_categories order by w2.id_order_categories) as id_order_categories,
					array_agg(w2.t_etl_sub_population__id__atomic order by w2.id_order_categories) as t_etl_sub_population__id__atomic,
					array_agg(w2.t_etl_sub_population__etl_id__atomic order by w2.id_order_categories) as t_etl_sub_population__etl_id__atomic,
					array_agg(w2.t_etl_sub_population_category__id__atomic order by w2.id_order_categories) as t_etl_sub_population_category__id__atomic,
					array_agg(w2.t_etl_sub_population_category__etl_id__atomic order by w2.id_order_categories) as t_etl_sub_population_category__etl_id__atomic
			from
					w2 group by w2.id_order, w2.t_etl_sub_population__id, w2.t_etl_sub_population__etl_id
			)			
	---------
	,w4 as	(
			select cmspc.sub_population_category, count(cmspc.atomic_category) as count_atomic_category
			from @extschema@.cm_sub_population_category as cmspc
			group by cmspc.sub_population_category
			)
	,w5 as	(
			select w4.* from w4 where w4.count_atomic_category = (select max(w2.id_order_categories) from w2) 
			)
	,w6 as	(
			select cmspc.* from @extschema@.cm_sub_population_category as cmspc
			where cmspc.sub_population_category in (select w5.sub_population_category from w5)
			)
	,w7 as	(
			select
					w6.sub_population_category,		-- ne-atomicka kategorie
					w6.atomic_category,				-- atomicke kategorie tvorici ne-atomickou kategorii
					cspc1.sub_population as spc_sp,	-- ne-atomicky typ
					cspc2.sub_population as ac_sp		-- atomicke typy tvorici ne-atomicky typ
			from
					w6
					-- kategorie potrebuju dostat na typy
					inner join @extschema@.c_sub_population_category as cspc1 on w6.sub_population_category = cspc1.id
					inner join @extschema@.c_sub_population_category as cspc2 on w6.atomic_category = cspc2.id
			)
	,w8 as	(
			select w7.* from w7 where w7.spc_sp = (select distinct w3.t_etl_sub_population__etl_id from w3)
			)
	,w9 as	(
			select
					w8.sub_population_category,
					array_agg(w8.atomic_category order by w8.ac_sp) as atomic_category,
					array_agg(w8.spc_sp order by w8.ac_sp) as spc_sp,
					array_agg(w8.ac_sp order by w8.ac_sp) as ac_sp
			from
					w8 group by w8.sub_population_category
			)
	---------
	,w10 as	(
			select w3.*, w9.* from w3 inner join w9
			on @extschema@.fn_etl_array_compare(w3.t_etl_sub_population__etl_id__atomic,w9.ac_sp)
			and @extschema@.fn_etl_array_compare(w3.t_etl_sub_population_category__etl_id__atomic,w9.atomic_category)
			)
	,w11 as	(
			select
					w10.id_order,
					w10.t_etl_sub_population__id,
					w10.t_etl_sub_population__etl_id,
					unnest(w10.sub_population_category__atomic) as sub_population_category__atomic,
					unnest(w10.id_order_categories) as id_order_categories,
					unnest(w10.t_etl_sub_population__id__atomic) as t_etl_sub_population__id__atomic,
					unnest(w10.t_etl_sub_population__etl_id__atomic) as t_etl_sub_population__etl_id__atomic,
					unnest(w10.t_etl_sub_population_category__id__atomic) as t_etl_sub_population_category__id__atomic,
					unnest(w10.t_etl_sub_population_category__etl_id__atomic) as t_etl_sub_population_category__etl_id__atomic,
					w10.sub_population_category as etl_id
			from
					w10
			)			
	select json_agg(json_build_object
		( 
			'id_order',w11.id_order,
			't_etl_sub_population__id',w11.t_etl_sub_population__id,
			't_etl_sub_population__etl_id',w11.t_etl_sub_population__etl_id,
			'sub_population_category__atomic',w11.sub_population_category__atomic,
			'id_order_categories',w11.id_order_categories,
			't_etl_sub_population__id__atomic',w11.t_etl_sub_population__id__atomic,
			't_etl_sub_population__etl_id__atomic',w11.t_etl_sub_population__etl_id__atomic,
			't_etl_sub_population_category__id__atomic',w11.t_etl_sub_population_category__id__atomic,
			't_etl_sub_population_category__etl_id__atomic',w11.t_etl_sub_population_category__etl_id__atomic,
			'etl_id',w11.etl_id
		))
	from w11
	into _res;
			
	with
	w1 as	(select json_array_elements(_res) as res)
	,w2 as	(
			select
					(w1.res->>'etl_id')::integer as etl_id
			from
					w1
			)
	select count(w2.*) from w2 where w2.etl_id = 0 into _check_count;

	if _check_count > 0
	then
		raise exception 'Error 04: fn_etl_check_sub_population_category_non_atomic: In output argument _res the element "etl_id" contains value 0!';
	else
		return _res;
	end if;			
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_check_sub_population_category_non_atomic(json) is
'Function returns records of non atomically area domain categories for given non atomically area domain type with ETL metadatas from target DB in JSON format.';

grant execute on function @extschema@.fn_etl_check_sub_population_category_non_atomic(json) to public;