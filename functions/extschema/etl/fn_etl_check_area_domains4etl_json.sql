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

-- Function: @extschema@.fn_etl_check_area_domains4etl_json(json, integer[])

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_check_area_domains4etl_json(json, integer[]) CASCADE;

create or replace function @extschema@.fn_etl_check_area_domains4etl_json
(
	_area_domains		json,
	_etl_id				integer[] default null::integer[]
)
returns json
as
$$
declare
		_array_id						integer[];
		_check_etl_id					integer;
		_res_id_transfer				integer[];
		_res_id_manually				integer[];
		_res_id_pair					integer[];
		_area_domain_i					integer[];
		_label_en_type_i				varchar;
		_area_domain_etl_id				integer[];
		_area_domain_check				boolean[];
		_array_category_label_en_source	text[];
		_count_categories_target		integer;
		_do_action_in_loop				integer;
		_id_comulation					integer[];
		_etl_id_i_target_array			integer[];
		_res_loop_iii					integer;
		_check_manually_pair			integer;
		_res							json;

		_res_etl_ids					json;
begin
		if _area_domains is null
		then
			raise exception 'Error 01: fn_etl_check_area_domains4etl_json: Input argument _area_domains must not be NULL!';
		end if;

		with
		w1 as	(
				select _area_domains as res
				)
		,w2 as	(
				select json_array_elements(w1.res) as res from w1
				)
		,w3 as	(
				select (res->>'id')::integer as id from	w2
				)
		select array_agg(w3.id order by w3.id) from	w3
		into _array_id;
	
		--raise notice '----------------------------------';
		--raise notice '_array_id: %',_array_id;

		select count(t.*) from
		(
		select cad.id from @extschema@.c_area_domain as cad except
		select unnest(_etl_id)
		) as t
		into _check_etl_id;
	
		--raise notice '_check_etl_id: %',_check_etl_id;

		if _check_etl_id = 0 -- pokud vstupni etl idecka odstrani vse z ciselniku => tak auto transfer
		then
			with
			w1 as	(select unnest(_array_id) as id, true as auto_transfer, false as auto_pair)
			select json_agg(json_build_object('id',w1.id,'auto_transfer',w1.auto_transfer,'auto_pair',w1.auto_pair)) from w1
			into _res;
		else
			_res_id_transfer := array[0];
			_res_id_manually := array[0];
			_res_id_pair := array[0];
			_res_etl_ids := json_agg(json_build_object('id',0,'etl_id_area_domain',0,'etl_id_area_domain_category',array[0]));

			for i in 1..array_length(_array_id,1) -- cycle over TYPES
			loop
				-----------------------------------------------------
				with
				w1 as	(
						select _area_domains as res
						)
				,w2 as	(
						select json_array_elements(w1.res) as res from w1
						)
				,w3 as	(
						select
								(res->>'id')::integer as id,
								replace(replace((res->>'area_domain')::varchar,'[',''),']','') as area_domain,
								(res->>'label_en_type')::varchar as label_en_type
						from
								w2
						)
				,w4 as	(
						select
								w3.id,
								(string_to_array(w3.area_domain,','))::integer[] as area_domain,
								w3.label_en_type
						from
								w3
						)
				select
						w4.area_domain,
						w4.label_en_type
				from
						w4 where w4.id = _array_id[i]
				into
						_area_domain_i,
						_label_en_type_i;
					
						--raise notice '_area_domain_i: %',_area_domain_i;
						--notice '_label_en_type_i: %',_label_en_type_i;
				-----------------------------------------------------
				with
				w1 as	(
						select * from @extschema@.fn_etl_check_area_domains4etl
							(
							_array_id[i],
							_area_domain_i,
							_label_en_type_i,
							'en'::varchar,
							_etl_id
							)
						)
				select
						array_agg(w1.etl_id order by w1.etl_id) as ad_etl_id,			-- ID from c_area_domain table
						array_agg(w1.check_label_en order by w1.etl_id) as ad_check
				from
						w1
				into
						_area_domain_etl_id,
						_area_domain_check;
					
						--raise notice '_area_domain_etl_id: %',_area_domain_etl_id;
						--raise notice '_area_domain_check: %',_area_domain_check;
				-----------------------------------------------------					
				if _area_domain_etl_id is null  -- => auto transfer, k teto situaci by dojit nemelo !!! => reseno ifem na radku 67 !!!
				then
					_res_id_transfer := _res_id_transfer || _array_id[i];
				else
					if array_length(_area_domain_etl_id,1) = 1 and _area_domain_check[1] = true
					then
						-- area domain source and area domain target lables are equal
						-- => check categories
						with
						w1 as	(
								select _area_domains as res
								)
						,w2 as	(
								select json_array_elements(w1.res) as res from w1
								)
						,w3 as	(
								select
										(res->>'id')::integer as id,
										replace(replace((res->>'area_domain')::varchar,'[',''),']','') as area_domain,
										(res->>'label_en_type')::varchar as label_en_type,
										res->'category' as category_json
								from
										w2
								)
						,w4 as	(
								select
										w3.id,
										(string_to_array(w3.area_domain,','))::integer[] as area_domain,
										w3.label_en_type,
										w3.category_json
								from
										w3 where w3.id = _array_id[i]
								)
						,w5 as	(
								select
										w4.id,
										w4.area_domain,
										w4.label_en_type,
										json_array_elements(w4.category_json) as category_json
								from
										w4
								)
						,w6 as	(
								select category_json->>'label_en_category' as category_label_en from w5
								)
						select array_agg(w6.category_label_en) from w6
						into _array_category_label_en_source;
					
						--raise notice '_array_category_label_en_source: %',_array_category_label_en_source;

						select count(cadc.*) from @extschema@.c_area_domain_category as cadc
						where cadc.area_domain = _area_domain_etl_id[1]
						into _count_categories_target;
					
						--raise notice '_count_categories_source: %',array_length(_array_category_label_en_source,1);
						--raise notice '_count_categories_target: %',_count_categories_target;

						if array_length(_array_category_label_en_source,1) is distinct from _count_categories_target
						then
							raise exception 'Error 02: fn_etl_check_area_domains4etl_json: Source and target labels of area domain type are equal, but count of their categories are not equal.!';
						end if;

						_do_action_in_loop := 1;
						_id_comulation := array[0];

						for iii in 1..array_length(_array_category_label_en_source,1)
						loop
							--raise notice '_do_action_in_loop: %',_do_action_in_loop;
							--raise notice '_id_comulation: %',_id_comulation;
						
							if _do_action_in_loop = 1
							then
								select array_agg(cadc.id) from @extschema@.c_area_domain_category as cadc
								where cadc.area_domain = _area_domain_etl_id[1]
								and cadc.id not in (select unnest(_id_comulation))
								and @extschema@.fn_etl_array_compare
									(
									string_to_array(replace(lower(cadc.label_en),' ',''),';'),
									string_to_array(replace(lower(_array_category_label_en_source[iii]),' ',''),';')					
									) = true
								into _etl_id_i_target_array;
								-- nalezeno 1 => ok
								-- nalezeno 2 a vice => error
								-- nalezeno 0 respektive null => ko => manualy pair
							
								--raise notice '_etl_id_i_target_array: %',_etl_id_i_target_array;

								if _etl_id_i_target_array is null
								then
									_do_action_in_loop := 0; -- stop action in loop
									_res_loop_iii := 0;
								else
									if array_length(_etl_id_i_target_array,1) is distinct from 1
									then
										raise exception 'Error 03: fn_etl_check_area_domains4etl_json:';
									else
										_id_comulation := _id_comulation || _etl_id_i_target_array[1];
										_res_loop_iii := 1;
									end if;
								end if;
							end if;						
						end loop;
					
						--raise notice '_res_loop_iii: %',_res_loop_iii;

						if _res_loop_iii = 0
						then
							_res_id_manually := _res_id_manually || _array_id[i];
						else
							_res_id_pair := _res_id_pair || _array_id[i];
							-------------------
							with
							w1 as	(select _res_etl_ids as res)
							,w2 as	(select json_agg(json_build_object('id',_array_id[i],'etl_id_area_domain',_area_domain_etl_id[1],'etl_id_area_domain_category',array_remove(_id_comulation,0))) as res)
							,w3 as	(
									select json_array_elements(w1.res) as res from w1 union all
									select json_array_elements(w2.res) as res from w2
									)
							select json_agg(w3.res) from w3
							into _res_etl_ids;						
							-------------------							
						end if;	
					else
						-- => manualy pair
						_res_id_manually := _res_id_manually || _array_id[i];
					end if;
				end if;
				-----------------------------------------------------
			end loop;
		
			--raise notice '_res_id_transfer: %',_res_id_transfer;
			--raise notice '_res_id_manually: %',_res_id_manually;
			--raise notice '_res_id_pair: %',_res_id_pair;
			
			with
			w1 as	(select unnest(_res_id_manually) as id_manually)
			,w2 as	(select unnest(_res_id_pair) as id_pair)	
			,w3 as	(select w1.* from w1 where w1.id_manually is distinct from 0)
			,w4 as	(select w2.* from w2 where w2.id_pair is distinct from 0)
			,w5 as	(select count(w3.*) as res from w3 where w3.id_manually in (select w4.id_pair from w4))
			,w6 as	(select count(w4.*) as res from w4 where w4.id_pair in (select w3.id_manually from w3))
			select sum(t.res) from (select w5.res from w5 union all	select w6.res from w6) as t
			into _check_manually_pair;

			if _check_manually_pair is distinct from 0
			then
				raise exception 'Error 04: fn_etl_check_area_domains4etl_json:';
			end if;

			if _res_id_transfer is distinct from array[0]
			then
				raise exception 'Error 05: fn_etl_check_area_domains4etl_json:';
			end if;		

			with
			w1 as	(select unnest(_array_id) as id)
			,w2 as	(select unnest(_res_id_pair) as id_pair)
			,w3 as	(select w2.* from w2 where w2.id_pair is distinct from 0)
			,w4 as	(select _res_etl_ids as res)
			,w5 as 	(select json_array_elements(w4.res) as res from w4)
			,w6 as	(
					select
							(w5.res->>'id')::integer as id,
							(w5.res->>'etl_id_area_domain')::integer as etl_id_area_domain,
							(w5.res->>'etl_id_area_domain_category')::text as etl_id_area_domain_category
					from w5
					)
			,w7 as	(
					select
							w1.id,
							false as auto_transfer,
							case when w3.id_pair is null then false else true end as auto_pair,
							w6.etl_id_area_domain,
							w6.etl_id_area_domain_category
					from
							w1
							left join w3 on w1.id = w3.id_pair
							left join w6 on w1.id = w6.id
					)
			,w8 as	(
					select
							w7.id,
							w7.auto_transfer,
							w7.auto_pair,
							case when w7.etl_id_area_domain is null then 0 else w7.etl_id_area_domain end as etl_id_area_domain,
							case when w7.etl_id_area_domain_category is null then '[0]' else w7.etl_id_area_domain_category end as etl_id_area_domain_category
					from
							w7
					)
			select json_agg(json_build_object('id',w8.id,'auto_transfer',w8.auto_transfer,'auto_pair',w8.auto_pair,'etl_id_area_domain',w8.etl_id_area_domain,'etl_id_area_domain_category',w8.etl_id_area_domain_category)) from w8
			into _res;

		end if;
	
		return _res;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_check_area_domains4etl_json(json, integer[]) is
'The function returns one record of area domain if input label of area domain was paired in target DB or the function returns record(s) of area domains that are possible to pair in target DB. Output is in JSON format.';

grant execute on function @extschema@.fn_etl_check_area_domains4etl_json(json, integer[]) to public;