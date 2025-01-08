-- Copyright 2017, 2024 ÚHÚL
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



----------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------
-- new API functions or changed API functions [separate usecase AD or SP to atomically and non-atomically]
----------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------
-- <function name="fn_etl_check_area_domains4etl_json" schema="extschema" src="functions/extschema/etl/fn_etl_check_area_domains4etl_json.sql">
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
		_array_id										integer[];
		_check_etl_id									integer;
		_res_id_transfer								integer[];
		_res_id_manually_type_equal						integer[];
		_res_id_manually_type_equal_not					integer[];
		_res_id_manually_type_equal_not_final			integer[];	
		_res_id_pair									integer[];
		_area_domain_i									integer[];
		_label_en_type_i								varchar;
		_area_domain_etl_id								integer[];
		_area_domain_check								boolean[];
		_array_category_label_en_source					text[];
		_count_categories_target						integer;
		_res_loop_iii									integer;
		_do_action_in_loop								integer;
		_id_comulation									integer[];
		_etl_id_i_target_array							integer[];
		_area_domain_ii									integer[];
		_label_en_type_ii								varchar;	
		_area_domain_etl_id_ii							integer[];
		_area_domain_check_ii							boolean[];
		_count_category_label_en_source_type_equal_not	integer;
		_check_count_categories_type_equal_not			integer;
		_res_id_manually								integer[];
		_check_manually_pair							integer;
		_check_manually_transfer						integer;
		_check_pair_transfer							integer;
		_res											json;

		_array_id_only_for_mapping						integer[];
begin
		if _area_domains is null
		then
			raise exception 'Error 01: fn_etl_check_area_domains4etl_json: Input argument _area_domains must not be NULL!';
		end if;
		-----------------------------------------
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
						(res->>'etl_id')::integer as etl_id
				from
						w2
				)
		select array_agg(w3.id order by w3.id) as id from w3 where w3.etl_id = 0 -- AD had not been ETLed
		into _array_id;
		-----------------------------------------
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
						(res->>'etl_id')::integer as etl_id
				from
						w2
				)
		select array_agg(w3.id order by w3.id) as id from w3 where w3.etl_id > 0 -- AD had been ETLed
		into _array_id_only_for_mapping;
		----------------------------------------------------------------------------------
		----------------------------------------------------------------------------------
		if _array_id is not null
		then
			select count(t.*) from
			(
			select cad.id from @extschema@.c_area_domain as cad except -- EXCEPT input ETL ids with ids in c_area_domain table
			select unnest(_etl_id)
			) as t
			into _check_etl_id;
		
			if _check_etl_id = 0 -- if IDs in input argument _etl_id removed all IDs from c_area_domain table => then auto transfer
			then
				with
				w1 as	(select unnest(_array_id) as id, true as auto_transfer, false as auto_pair, false as auto_mapping)
				,w2 as	(select unnest(_array_id_only_for_mapping) as id, false as auto_transfer, false as auto_pair, true as auto_mapping)
				,w3 as	(
						select w1.id, w1.auto_transfer, w1.auto_pair, w1.auto_mapping from w1 union all
						select w2.id, w2.auto_transfer, w2.auto_pair, w2.auto_mapping from w2
						)
				select json_agg(json_build_object('id',w3.id,'auto_transfer',w3.auto_transfer,'auto_pair',w3.auto_pair,'auto_mapping',w3.auto_mapping)) from w3
				into _res;
			else
				_res_id_transfer := array[0];
				_res_id_manually_type_equal := array[0];
				_res_id_manually_type_equal_not := array[0];
				_res_id_pair := array[0];

				for i in 1..array_length(_array_id,1) -- The first cycle over TYPEs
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
					-----------------------------------------------------
					-- check on level type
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
							array_agg(w1.etl_id order by w1.etl_id) as ad_etl_id, -- ID from c_area_domain table
							array_agg(w1.check_label_en order by w1.etl_id) as ad_check
					from
							w1
					into
							_area_domain_etl_id,
							_area_domain_check;
					-----------------------------------------------------					
					if _area_domain_etl_id is null  -- => auto transfer
					then
						_res_id_transfer := _res_id_transfer || _array_id[i];
					else
						if array_length(_area_domain_etl_id,1) = 1 and _area_domain_check[1] = true -- maybe to pair if all categories will be paired
						then
							-- area domain source label and area domain target label is equal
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
						
							select count(cadc.*) from @extschema@.c_area_domain_category as cadc
							where cadc.area_domain = _area_domain_etl_id[1]
							into _count_categories_target;
						
							if array_length(_array_category_label_en_source,1) is distinct from _count_categories_target
							then
								-- info: Source and target labels of area domain type are equal, but count of their categories are not equal!
								-- => manually pair
								_res_loop_iii := 0; -- <= loop over categories is not needed !!!
							else
								_do_action_in_loop := 1;
								_id_comulation := array[0];

								for iii in 1..array_length(_array_category_label_en_source,1)
								loop						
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
										-- founded 1 element in array => ok => auto pair
										-- founded 2 or more elements in array => error
										-- founded 0 => null => ko => manualy pair
									
										if _etl_id_i_target_array is null
										then
											_do_action_in_loop := 0; -- stop action in loop
											_res_loop_iii := 0;
										else
											if array_length(_etl_id_i_target_array,1) is distinct from 1
											then
												raise exception 'Error 02: fn_etl_check_area_domains4etl_json: For sub population type exists two or more equal categories!';
											else
												_id_comulation := _id_comulation || _etl_id_i_target_array[1];
												_res_loop_iii := 1;
											end if;
										end if;
									end if;						
								end loop;
							end if;							

							if _res_loop_iii = 0
							then
								_res_id_manually_type_equal := _res_id_manually_type_equal || _array_id[i]; -- must stay here
							else
								_res_id_pair := _res_id_pair || _array_id[i];
								--_etl_id := _etl_id || _area_domain_etl_id[1];		
							end if;	
						
							_etl_id := _etl_id || _area_domain_etl_id[1]; -- IDs input + IDs label types are equal
						else
							-- sub population type source label and sub population target label is NOT equal => manually pairing
							_res_id_manually_type_equal_not := _res_id_manually_type_equal_not || _array_id[i]; -- can move to auto transfer
						end if;
					end if;
					-----------------------------------------------------
				end loop;

				if _res_id_manually_type_equal_not is distinct from array[0] -- exists one or more types for manualy pairing that can move to auto transfer
				then
					_res_id_manually_type_equal_not_final := _res_id_manually_type_equal_not; -- here _final is original array

					for ii in 1..array_length(_res_id_manually_type_equal_not,1) -- the second cycle
					loop
						if _res_id_manually_type_equal_not[ii] is distinct from 0
						then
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
									w4 where w4.id = _res_id_manually_type_equal_not[ii]
							into
									_area_domain_ii,
									_label_en_type_ii;
							-----------------------------------------------------
							with
							w1 as	(
									select * from @extschema@.fn_etl_check_area_domains4etl
										(
										_res_id_manually_type_equal_not[ii],
										_area_domain_ii,
										_label_en_type_ii,
										'en'::varchar,
										_etl_id -- this array is supplemented by (IDs input + IDs label types are equal)
										)
									)
							select
									array_agg(w1.etl_id order by w1.etl_id) as ad_etl_id, -- ID from c_area_domain table
									array_agg(w1.check_label_en order by w1.etl_id) as ad_check
							from
									w1
							into
									_area_domain_etl_id_ii,
									_area_domain_check_ii;
							-----------------------------------------------------
							if _area_domain_etl_id_ii is null  -- => auto transfer
							then
								_res_id_transfer := _res_id_transfer || _res_id_manually_type_equal_not[ii]; -- this manually ID is moved to auto transfer
								_res_id_manually_type_equal_not_final := array_remove(_res_id_manually_type_equal_not_final,_res_id_manually_type_equal_not[ii]); -- this manually ID is removed from manually pairing equal type not
							else
								-- exist one or more different types => then do check count of categories:
								-- 1. => if exists type with equal count of categories => stay in manually pairing
								-- 2. => if NOT exists any type with equal count of categories => ID can move to transfer
							
								-- => check count of source categories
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
												w3 where w3.id = _res_id_manually_type_equal_not[ii]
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
								select count(w6.category_label_en) from w6
								into _count_category_label_en_source_type_equal_not;						
							
								with
								w1 as	(
										select * from @extschema@.fn_etl_check_area_domains4etl
											(
											_res_id_manually_type_equal_not[ii],
											_area_domain_ii,
											_label_en_type_ii,
											'en'::varchar,
											_etl_id -- this array is supplemented by (IDs input + IDs label types are equal)
											)
										)
								,w2 as	(
										select * from @extschema@.c_area_domain_category as cadc
										where cadc.area_domain in (select w1.etl_id from w1)
										)
								,w3 as	(
										select w2.area_domain, count(w2.*) as pocet from w2
										group by w2.area_domain
										)
								select count(w3.*) from w3 where w3.pocet = _count_category_label_en_source_type_equal_not
								into _check_count_categories_type_equal_not;
							
								if _check_count_categories_type_equal_not = 0
								then
									-- ID can move to auto transfer
									_res_id_transfer := _res_id_transfer || _res_id_manually_type_equal_not[ii]; -- this manually ID is moved to auto transfer
									_res_id_manually_type_equal_not_final := array_remove(_res_id_manually_type_equal_not_final,_res_id_manually_type_equal_not[ii]); -- this manually ID is removed from manually pairing equal type not							
								else
									-- ID stay in manually pairing
									_res_id_manually_type_equal_not_final := _res_id_manually_type_equal_not_final;
								end if;
					
							end if;																
						end if;
					end loop;
				end if;
			
				_res_id_manually := _res_id_manually_type_equal || _res_id_manually_type_equal_not_final;

				
				-- check MANUALLY and PAIR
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
					raise exception 'Error 03: fn_etl_check_area_domains4etl_json: There must not exist situation auto pair and manually pair for the sub population type at the same time!';
				end if;

				-- check MANUALLY and TRANFER
				with
				w1 as	(select unnest(_res_id_manually) as id_manually)
				,w2 as	(select unnest(_res_id_transfer) as id_transfer)	
				,w3 as	(select w1.* from w1 where w1.id_manually is distinct from 0)
				,w4 as	(select w2.* from w2 where w2.id_transfer is distinct from 0)
				,w5 as	(select count(w3.*) as res from w3 where w3.id_manually in (select w4.id_transfer from w4))
				,w6 as	(select count(w4.*) as res from w4 where w4.id_transfer in (select w3.id_manually from w3))
				select sum(t.res) from (select w5.res from w5 union all	select w6.res from w6) as t
				into _check_manually_transfer;

				if _check_manually_transfer is distinct from 0
				then
					raise exception 'Error 04: fn_etl_check_area_domains4etl_json: There must not exist situation auto transfer and manually pair for the sub population type at the same time!';
				end if;	

				-- check PAIR and TRANFER
				with
				w1 as	(select unnest(_res_id_pair) as id_pair)
				,w2 as	(select unnest(_res_id_transfer) as id_transfer)	
				,w3 as	(select w1.* from w1 where w1.id_pair is distinct from 0)
				,w4 as	(select w2.* from w2 where w2.id_transfer is distinct from 0)
				,w5 as	(select count(w3.*) as res from w3 where w3.id_pair in (select w4.id_transfer from w4))
				,w6 as	(select count(w4.*) as res from w4 where w4.id_transfer in (select w3.id_pair from w3))
				select sum(t.res) from (select w5.res from w5 union all	select w6.res from w6) as t
				into _check_pair_transfer;

				if _check_pair_transfer is distinct from 0
				then
					raise exception 'Error 05: fn_etl_check_area_domains4etl_json: There must not exist situation auto transfer and auto pair for the sub population type at the same time!';
				end if;					

				with
				w1 as	(select unnest(_array_id) as id)
				,w2 as	(select unnest(_res_id_pair) as id_pair)
				,w3 as	(select unnest(_res_id_transfer) as id_transfer)
				,w4 as	(select w2.* from w2 where w2.id_pair is distinct from 0)
				,w5 as	(select w3.* from w3 where w3.id_transfer is distinct from 0)
				,w6 as	(
						select
								w1.id,
								case when w5.id_transfer is null then false else true end as auto_transfer,
								case when w4.id_pair is null then false else true end as auto_pair,
								false as auto_mapping
						from
								w1
								left join w5 on w1.id = w5.id_transfer
								left join w4 on w1.id = w4.id_pair
						order
								by w1.id
						)
				,w7 as	(
						select unnest(_array_id_only_for_mapping) as id, false as auto_transfer, false as auto_pair, true as auto_mapping
						)
				,w8 as	(
						select w6.id, w6.auto_transfer, w6.auto_pair, w6.auto_mapping from w6 union all
						select w7.id, w7.auto_transfer, w7.auto_pair, w7.auto_mapping from w7
						)
				select json_agg(json_build_object('id',w8.id,'auto_transfer',w8.auto_transfer,'auto_pair',w8.auto_pair,'auto_mapping',w8.auto_mapping)) from w8
				into _res;

			end if;
		else
			with
			w1 as	(
					select unnest(_array_id_only_for_mapping) as id, false as auto_transfer, false as auto_pair, true as auto_mapping
					)
			select json_agg(json_build_object('id',w1.id,'auto_transfer',w1.auto_transfer,'auto_pair',w1.auto_pair,'auto_mapping',w1.auto_mapping)) from w1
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
-- </function>
----------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------










-- <function name="fn_etl_get_area_domains4required_range" schema="extschema" src="functions/extschema/etl/fn_etl_get_area_domains4required_range.sql">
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

-- Function: @extschema@.fn_etl_get_area_domains4required_range(json)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_get_area_domains4required_range(json) CASCADE;

create or replace function @extschema@.fn_etl_get_area_domains4required_range
(
	_input_data json
)
returns table
(
	id				integer,
	label			varchar,
	description		text,
	label_en		varchar,
	description_en	text,
	atomic			boolean
)
as
$$
declare
        _country                                    varchar;
        _target_variable                            integer;
        _etl_ids                                    integer[];
        _country_id                                 integer;
        _count_comb_panels_and_reference_year_sets  integer;
        _refyearset2panel_mapping                   integer[];
begin
        if _input_data is null
        then
            raise exception 'Error 01: fn_etl_get_area_domains4required_range: Input argument _input_data must not be null!';
        end if;

        with
        w1 as	(
                select _input_data as res
                )
        ,w2 as	(
                select
                        (w1.res->>'country')::varchar as country,
                        (w1.res->>'target_variable')::integer as target_variable,
                        (w1.res->>'etl_ids')::text as etl_ids
                from
                        w1
                )
        select
                w2.country,
                w2.target_variable,
                (string_to_array(replace(replace(w2.etl_ids,'[',''),']',''),','))::integer[] as etl_ids
        from
                w2
        into
                _country,
                _target_variable,
                _etl_ids;

		select cc.id from sdesign.c_country as cc where cc.label = _country
		into _country_id;

        if _country_id is null
        then
            raise exception 'Error 02: fn_etl_get_area_domains4required_range: Input JSON element "country" = % is not present in sdesign.c_country table!',_country;
        end if;

		if	(select count(ctv.id) is distinct from 1 from @extschema@.c_target_variable as ctv where ctv.id = _target_variable)
		then
			raise exception 'Error 03: fn_etl_get_area_domains4required_range: Input JSON element "target_variable = %" is not present in table c_target_variable!',_target_variable;
		end if;

		with
		w1 as	(
				select json_array_elements(_input_data->'refyearset2panel_mapping') as s
				)
		,w2 as	(
				select
						(s->>'panel')::varchar				as panel,
						(s->>'reference_year_set')::varchar as reference_year_set
				from w1
				)
		,w3 as	(
				select distinct w2.panel, w2.reference_year_set from w2
				)
		select count(*) from w3
		into _count_comb_panels_and_reference_year_sets;

		if _count_comb_panels_and_reference_year_sets = 0
		then
			raise exception 'Error 04: fn_etl_get_area_domains4required_range: Internal element refyearset2panel_mapping in input JSON not contains any combination of panel and reference year set!';
		end if;

		with
		w1 as	(
				select json_array_elements(_input_data->'refyearset2panel_mapping') as s
				)
		,w2 as	(
				select
						(s->>'panel')::varchar				as panel,
						(s->>'reference_year_set')::varchar	as reference_year_set
				from w1
				)
		,w3 as	(-- combinations rys2panel mapping from source DB
				select distinct w2.panel, w2.reference_year_set from w2
				)
		,w4 as	(-- combinations rys2panel mapping from target DB for country from source DB
				select
					t1.id as panel_id,
					t1.panel,
					t3.id as reference_year_set_id,
					t3.reference_year_set,
					t2.id as refyearset2panel_mapping
				from
					(
					select tp.id, tp.panel from sdesign.t_panel as tp where tp.stratum in
					(select ts.id from sdesign.t_stratum as ts where ts.strata_set in
					(select tss.id from sdesign.t_strata_set as tss where tss.country = 
					(select cc.id from sdesign.c_country as cc where cc.label = _country)))
					) as t1
				inner join sdesign.cm_refyearset2panel_mapping as t2 on t1.id = t2.panel
				inner join sdesign.t_reference_year_set as t3 on t2.reference_year_set = t3.id
				)
		,w5 as	(
				select w4.refyearset2panel_mapping from w3 inner join w4
				on w3.panel = w4.panel and w3.reference_year_set = w4.reference_year_set
				)
		select array_agg(w5.refyearset2panel_mapping order by w5.refyearset2panel_mapping)
		from w5
		into _refyearset2panel_mapping;

		if _refyearset2panel_mapping is null
		then
			raise exception 'Error 05: fn_etl_get_area_domains4required_range: Internal argument _refyearset2panel_mapping must not by NULL!';
		end if;	

		if _count_comb_panels_and_reference_year_sets != array_length(_refyearset2panel_mapping,1)
		then
			raise exception 'Error 06: fn_etl_get_area_domains4required_range: Some input combination of panel and reference year set in input JSON is not present in sampling design!';
		end if;

        return query
		with
		w1 as	(
				select
						a.id,
						a.panel as panel__tdb,
						a.reference_year_set as reference_year_set__tdb,
						a.variable as variable__tdb
				from
							(select * from @extschema@.t_available_datasets) as a
				inner join	(		
							select crm.* from sdesign.cm_refyearset2panel_mapping as crm
							where crm.id in (select unnest(_refyearset2panel_mapping))
							) as b
									on a.panel = b.panel and a.reference_year_set = b.reference_year_set
				)
		,w2 as	(
				select distinct variable__tdb from w1 where variable__tdb in
					(select tv.id from @extschema@.t_variable as tv where tv.target_variable = _target_variable)
				)
		,w3 as	(
				select
						t1.panel__tdb,
						t1.reference_year_set__tdb,
						t1.variable__tdb,
						tv.target_variable,
						tv.sub_population_category,
						tv.area_domain_category,
						coalesce(t2.label,'null'::varchar) as spc_label,
						coalesce(t2.label_en,'null'::varchar) as spc_label_en,
						coalesce(t3.label,'null'::varchar) as adc_label,
						coalesce(t3.label_en,'null'::varchar) as adc_label_en,
						coalesce(t4.label,'null'::varchar) as spt_label,
						coalesce(t4.label_en,'null'::varchar) as spt_label_en,
						coalesce(t5.label,'null'::varchar) as adt_label,						
						coalesce(t5.label_en,'null'::varchar) as adt_label_en,					
						t2.id as spc_id,
						t3.id as adc_id,
						t4.id as spt_id,
						t5.id as adt_id						
				from
						(select w1.* from w1 where w1.variable__tdb in (select w2.variable__tdb from w2)) as t1				
					inner join @extschema@.t_variable as tv on t1.variable__tdb = tv.id
					left join @extschema@.c_sub_population_category as t2 on tv.sub_population_category = t2.id
					left join @extschema@.c_area_domain_category as t3 on tv.area_domain_category = t3.id
					left join @extschema@.c_sub_population as t4 on t2.sub_population = t4.id
					left join @extschema@.c_area_domain as t5 on t3.area_domain = t5.id
				)
		,w4 as	(
				select distinct panel__tdb, reference_year_set__tdb, spt_label, spc_label, adt_label, adc_label, spt_label_en, spc_label_en, adt_label_en, adc_label_en, spc_id, adc_id, spt_id, adt_id from w3
				)
		,w5 as	(-- list of attribute variables for target variable [target DB]
				select
						row_number() over() as new_id,
						panel__tdb,
						reference_year_set__tdb,
						spt_label,
						spc_label,
						adt_label,
						adc_label,
						spt_label_en,
						spc_label_en,
						adt_label_en,
						adc_label_en,
						case when spt_id is null then 0 else spt_id end as spt_id,
						case when spc_id is null then 0 else spc_id end as spc_id,
						case when adt_id is null then 0 else adt_id end as adt_id,
						case when adc_id is null then 0 else adc_id end as adc_id
				from
						w4
				)
		,w6 as	( -- adding label of panel and reference year set
				select
						w5.*,
						tp.panel as panel__tdb__label,
						trys.reference_year_set as reference_year_set__tdb__label
				from
						w5
						inner join sdesign.t_panel as tp on w5.panel__tdb = tp.id
						inner join sdesign.t_reference_year_set as trys on w5.reference_year_set__tdb = trys.id
				)
        ---------
		,w7 as	(
				select distinct w6.adt_id, w6.adt_label, w6.adt_label_en from w6
				where w6.adt_id != 0
				)
		,w8 as	(
				select
						w7.*,
						cad.description,
						cad.description_en,
						cad.atomic
				from
						w7
						inner join @extschema@.c_area_domain as cad on w7.adt_id = cad.id
				)
		---------
		,w9 as	(
				select
						w8.adt_id as id,
						w8.adt_label as label,
						w8.description,
						w8.adt_label_en as label_en,
						w8.description_en,
						w8.atomic
				from
						w8
				)
		,w10 as	(select * from w9 where w9.atomic = true)
		,w11 as (select * from w9 where w9.atomic = false)
		,w12 as	(
				select
						w11.id as id_type,
						w11.label_en as label_type,
						t1.id as id_category,
						t1.label_en as label_category
				from
						w11
						inner join	(
									select cadc.* from @extschema@.c_area_domain_category as cadc
									where cadc.area_domain in (select w11.id from w11)
									) as t1
						on
							w11.id = t1.area_domain
				)
		,w13 as (
				select
						w12.*,
						t1.atomic_category,
						t2.area_domain as id_type_atomic
				from
						w12
						inner join	(
									select cmadc.* from @extschema@.cm_area_domain_category as cmadc
									where cmadc.area_domain_category in (select w12.id_category from w12)
									) as t1
						on
							w12.id_category = t1.area_domain_category
							
						inner join @extschema@.c_area_domain_category as t2 on t1.atomic_category = t2.id
				)
		,w14 as	(
				select cad.* from @extschema@.c_area_domain as cad
				where cad.id in (select w13.id_type_atomic from w13)
				and cad.id not in (select w10.id from w10)
				)
        ,w15 as (
		        select w10.id, w10.label, w10.description, w10.label_en, w10.description_en, w10.atomic from w10 union all
		        select w14.id, w14.label, w14.description, w14.label_en, w14.description_en, w14.atomic from w14 union all
		        select w11.id, w11.label, w11.description, w11.label_en, w11.description_en, w11.atomic from w11
                )
		select
				w15.id,
				w15.label,
				w15.description,
				w15.label_en,
				w15.description_en,
				w15.atomic
		from
				w15 where w15.id not in (select unnest(_etl_ids)); -- except ETL IDs !!!
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_get_area_domains4required_range(json) is
'The function gets the required range of area domains for ETL for given input combinations of refyearset to panel mapping and for given input target variable which are in input data type JSON.';

grant execute on function @extschema@.fn_etl_get_area_domains4required_range(json) to public;
-- </function>



-- <function name="fn_etl_get_sub_populations4required_range" schema="extschema" src="functions/extschema/etl/fn_etl_get_sub_populations4required_range.sql">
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

-- Function: @extschema@.fn_etl_get_sub_populations4required_range(json)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_get_sub_populations4required_range(json) CASCADE;

create or replace function @extschema@.fn_etl_get_sub_populations4required_range
(
	_input_data json
)
returns table
(
	id				integer,
	label			varchar,
	description		text,
	label_en		varchar,
	description_en	text,
	atomic			boolean
)
as
$$
declare
        _country                                    varchar;
        _target_variable                            integer;
        _etl_ids                                    integer[];
        _country_id                                 integer;
        _count_comb_panels_and_reference_year_sets  integer;
        _refyearset2panel_mapping                   integer[];
begin
        if _input_data is null
        then
            raise exception 'Error 01: fn_etl_get_sub_populations4required_range: Input argument _input_data must not be null!';
        end if;

        with
        w1 as	(
                select _input_data as res
                )
        ,w2 as	(
                select
                        (w1.res->>'country')::varchar as country,
                        (w1.res->>'target_variable')::integer as target_variable,
                        (w1.res->>'etl_ids')::text as etl_ids
                from
                        w1
                )
        select
                w2.country,
                w2.target_variable,
                (string_to_array(replace(replace(w2.etl_ids,'[',''),']',''),','))::integer[] as etl_ids
        from
                w2
        into
                _country,
                _target_variable,
                _etl_ids;

		select cc.id from sdesign.c_country as cc where cc.label = _country
		into _country_id;

        if _country_id is null
        then
            raise exception 'Error 02: fn_etl_get_sub_populations4required_range: Input JSON element "country" = % is not present in sdesign.c_country table!',_country;
        end if;

		if	(select count(ctv.id) is distinct from 1 from @extschema@.c_target_variable as ctv where ctv.id = _target_variable)
		then
			raise exception 'Error 03: fn_etl_get_sub_populations4required_range: Input JSON element "target_variable = %" is not present in table c_target_variable!',_target_variable;
		end if;

		with
		w1 as	(
				select json_array_elements(_input_data->'refyearset2panel_mapping') as s
				)
		,w2 as	(
				select
						(s->>'panel')::varchar				as panel,
						(s->>'reference_year_set')::varchar as reference_year_set
				from w1
				)
		,w3 as	(
				select distinct w2.panel, w2.reference_year_set from w2
				)
		select count(*) from w3
		into _count_comb_panels_and_reference_year_sets;

		if _count_comb_panels_and_reference_year_sets = 0
		then
			raise exception 'Error 04: fn_etl_get_sub_populations4required_range: Internal element refyearset2panel_mapping in input JSON not contains any combination of panel and reference year set!';
		end if;

		with
		w1 as	(
				select json_array_elements(_input_data->'refyearset2panel_mapping') as s
				)
		,w2 as	(
				select
						(s->>'panel')::varchar				as panel,
						(s->>'reference_year_set')::varchar	as reference_year_set
				from w1
				)
		,w3 as	(-- combinations rys2panel mapping from source DB
				select distinct w2.panel, w2.reference_year_set from w2
				)
		,w4 as	(-- combinations rys2panel mapping from target DB for country from source DB
				select
					t1.id as panel_id,
					t1.panel,
					t3.id as reference_year_set_id,
					t3.reference_year_set,
					t2.id as refyearset2panel_mapping
				from
					(
					select tp.id, tp.panel from sdesign.t_panel as tp where tp.stratum in
					(select ts.id from sdesign.t_stratum as ts where ts.strata_set in
					(select tss.id from sdesign.t_strata_set as tss where tss.country = 
					(select cc.id from sdesign.c_country as cc where cc.label = _country)))
					) as t1
				inner join sdesign.cm_refyearset2panel_mapping as t2 on t1.id = t2.panel
				inner join sdesign.t_reference_year_set as t3 on t2.reference_year_set = t3.id
				)
		,w5 as	(
				select w4.refyearset2panel_mapping from w3 inner join w4
				on w3.panel = w4.panel and w3.reference_year_set = w4.reference_year_set
				)
		select array_agg(w5.refyearset2panel_mapping order by w5.refyearset2panel_mapping)
		from w5
		into _refyearset2panel_mapping;

		if _refyearset2panel_mapping is null
		then
			raise exception 'Error 05: fn_etl_get_sub_populations4required_range: Internal argument _refyearset2panel_mapping must not by NULL!';
		end if;	

		if _count_comb_panels_and_reference_year_sets != array_length(_refyearset2panel_mapping,1)
		then
			raise exception 'Error 06: fn_etl_get_sub_populations4required_range: Some input combination of panel and reference year set in input JSON is not present in sampling design!';
		end if;

        return query
		with
		w1 as	(
				select
						a.id,
						a.panel as panel__tdb,
						a.reference_year_set as reference_year_set__tdb,
						a.variable as variable__tdb
				from
							(select * from @extschema@.t_available_datasets) as a
				inner join	(		
							select crm.* from sdesign.cm_refyearset2panel_mapping as crm
							where crm.id in (select unnest(_refyearset2panel_mapping))
							) as b
									on a.panel = b.panel and a.reference_year_set = b.reference_year_set
				)
		,w2 as	(
				select distinct variable__tdb from w1 where variable__tdb in
					(select tv.id from @extschema@.t_variable as tv where tv.target_variable = _target_variable)
				)
		,w3 as	(
				select
						t1.panel__tdb,
						t1.reference_year_set__tdb,
						t1.variable__tdb,
						tv.target_variable,
						tv.sub_population_category,
						tv.area_domain_category,
						coalesce(t2.label,'null'::varchar) as spc_label,
						coalesce(t2.label_en,'null'::varchar) as spc_label_en,
						coalesce(t3.label,'null'::varchar) as adc_label,
						coalesce(t3.label_en,'null'::varchar) as adc_label_en,
						coalesce(t4.label,'null'::varchar) as spt_label,
						coalesce(t4.label_en,'null'::varchar) as spt_label_en,
						coalesce(t5.label,'null'::varchar) as adt_label,						
						coalesce(t5.label_en,'null'::varchar) as adt_label_en,					
						t2.id as spc_id,
						t3.id as adc_id,
						t4.id as spt_id,
						t5.id as adt_id						
				from
						(select w1.* from w1 where w1.variable__tdb in (select w2.variable__tdb from w2)) as t1				
					inner join @extschema@.t_variable as tv on t1.variable__tdb = tv.id
					left join @extschema@.c_sub_population_category as t2 on tv.sub_population_category = t2.id
					left join @extschema@.c_area_domain_category as t3 on tv.area_domain_category = t3.id
					left join @extschema@.c_sub_population as t4 on t2.sub_population = t4.id
					left join @extschema@.c_area_domain as t5 on t3.area_domain = t5.id
				)
		,w4 as	(
				select distinct panel__tdb, reference_year_set__tdb, spt_label, spc_label, adt_label, adc_label, spt_label_en, spc_label_en, adt_label_en, adc_label_en, spc_id, adc_id, spt_id, adt_id from w3
				)
		,w5 as	(-- list of attribute variables for target variable [target DB]
				select
						row_number() over() as new_id,
						panel__tdb,
						reference_year_set__tdb,
						spt_label,
						spc_label,
						adt_label,
						adc_label,
						spt_label_en,
						spc_label_en,
						adt_label_en,
						adc_label_en,
						case when spt_id is null then 0 else spt_id end as spt_id,
						case when spc_id is null then 0 else spc_id end as spc_id,
						case when adt_id is null then 0 else adt_id end as adt_id,
						case when adc_id is null then 0 else adc_id end as adc_id
				from
						w4
				)
		,w6 as	( -- adding label of panel and reference year set
				select
						w5.*,
						tp.panel as panel__tdb__label,
						trys.reference_year_set as reference_year_set__tdb__label
				from
						w5
						inner join sdesign.t_panel as tp on w5.panel__tdb = tp.id
						inner join sdesign.t_reference_year_set as trys on w5.reference_year_set__tdb = trys.id
				)
        ---------
		,w7 as	(
				select distinct w6.spt_id, w6.spt_label, w6.spt_label_en from w6
				where w6.spt_id != 0
				)
		,w8 as	(
				select
						w7.*,
						csp.description,
						csp.description_en,
						csp.atomic
				from
						w7
						inner join @extschema@.c_sub_population as csp on w7.spt_id = csp.id
				)
		---------
		,w9 as	(
				select
						w8.spt_id as id,
						w8.spt_label as label,
						w8.description,
						w8.spt_label_en as label_en,
						w8.description_en,
						w8.atomic
				from
						w8
				)
		,w10 as	(select * from w9 where w9.atomic = true)
		,w11 as (select * from w9 where w9.atomic = false)
		,w12 as	(
				select
						w11.id as id_type,
						w11.label_en as label_type,
						t1.id as id_category,
						t1.label_en as label_category
				from
						w11
						inner join	(
									select cspc.* from @extschema@.c_sub_population_category as cspc
									where cspc.sub_population in (select w11.id from w11)
									) as t1
						on
							w11.id = t1.sub_population
				)
		,w13 as (
				select
						w12.*,
						t1.atomic_category,
						t2.sub_population as id_type_atomic
				from
						w12
						inner join	(
									select cmspc.* from @extschema@.cm_sub_population_category as cmspc
									where cmspc.sub_population_category in (select w12.id_category from w12)
									) as t1
						on
							w12.id_category = t1.sub_population_category
							
						inner join @extschema@.c_sub_population_category as t2 on t1.atomic_category = t2.id
				)
		,w14 as	(
				select csp.* from @extschema@.c_sub_population as csp
				where csp.id in (select w13.id_type_atomic from w13)
				and csp.id not in (select w10.id from w10)
				)
		,w15 as	(
				select w10.id, w10.label, w10.description, w10.label_en, w10.description_en, w10.atomic from w10 union all
				select w14.id, w14.label, w14.description, w14.label_en, w14.description_en, w14.atomic from w14 union all
				select w11.id, w11.label, w11.description, w11.label_en, w11.description_en, w11.atomic from w11
				)
		select
				w15.id,
				w15.label,
				w15.description,
				w15.label_en,
				w15.description_en,
				w15.atomic
		from
				w15 where w15.id not in (select unnest(_etl_ids)); -- except ETL IDs !!!
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_get_sub_populations4required_range(json) is
'The function gets the required range of sub populations for ETL for given input combinations of refyearset to panel mapping and for given input target variable which are in input data type JSON.';

grant execute on function @extschema@.fn_etl_get_sub_populations4required_range(json) to public;
-- </function>



-- <function name="fn_etl_get_ad_categories4required_range" schema="extschema" src="functions/extschema/etl/fn_etl_get_ad_categories4required_range.sql">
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

-- Function: @extschema@.fn_etl_get_ad_categories4required_range(integer)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_get_ad_categories4required_range(integer) CASCADE;

create or replace function @extschema@.fn_etl_get_ad_categories4required_range
(
    _area_domain integer
)
returns table
(
	id				integer,
	label			varchar,
	description		text,
	label_en		varchar,
	description_en	text
)
as
$$
declare
begin
        if _area_domain is null
        then
            raise exception 'Error 01: fn_etl_get_ad_categories4required_range: Input argument _area_domain must not be null!';
        end if;

        return query
		select
				cadc.id,
				cadc.label,
				cadc.description,
				cadc.label_en,
				cadc.description_en
		from
				@extschema@.c_area_domain_category as cadc
        where
                cadc.area_domain = _area_domain order by cadc.id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_get_ad_categories4required_range(integer) is
'The function gets area domain categories for given input area domain.';

grant execute on function @extschema@.fn_etl_get_ad_categories4required_range(integer) to public;
-- </function>



-- <function name="fn_etl_get_sp_categories4required_range" schema="extschema" src="functions/extschema/etl/fn_etl_get_sp_categories4required_range.sql">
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

-- Function: @extschema@.fn_etl_get_sp_categories4required_range(integer)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_get_sp_categories4required_range(integer) CASCADE;

create or replace function @extschema@.fn_etl_get_sp_categories4required_range
(
    _sub_population integer
)
returns table
(
	id				integer,
	label			varchar,
	description		text,
	label_en		varchar,
	description_en	text
)
as
$$
declare
begin
        if _sub_population is null
        then
            raise exception 'Error 01: fn_etl_get_sp_categories4required_range: Input argument _sub_population must not be null!';
        end if;

        return query
		select
				cspc.id,
				cspc.label,
				cspc.description,
				cspc.label_en,
				cspc.description_en
		from
				@extschema@.c_sub_population_category as cspc
        where
                cspc.sub_population = _sub_population order by cspc.id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_get_sp_categories4required_range(integer) is
'The function gets sub population categories for given input sub population.';

grant execute on function @extschema@.fn_etl_get_sp_categories4required_range(integer) to public;
-- </function>