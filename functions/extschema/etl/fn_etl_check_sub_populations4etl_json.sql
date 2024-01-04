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

-- Function: @extschema@.fn_etl_check_sub_populations4etl_json(json, integer[])

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_check_sub_populations4etl_json(json, integer[]) CASCADE;

create or replace function @extschema@.fn_etl_check_sub_populations4etl_json
(
	_sub_populations	json,
	_etl_id				integer[] default null::integer[]
)
returns integer[]
as
$$
declare
		_array_id					integer[];
		_sub_population_i			integer[];
		_label_en_i					varchar;
		_count_of_sub_populations	integer;
		_res						integer[];
begin
		if _sub_populations is null
		then
			raise exception 'Error 01: fn_etl_check_sub_populations4etl_json: Input argument _sub_populations must not be NULL!';
		end if;
	
	
		with
		w1 as	(
				select _sub_populations as res
				)
		,w2 as	(
				select json_array_elements(w1.res) as res from w1
				)
		,w3 as	(
				select (res->>'id')::integer as id from	w2
				)
		select array_agg(w3.id order by w3.id) from	w3
		into _array_id;
		
		_res := array[0];
	
		for i in 1..array_length(_array_id,1)
		loop
			with
			w1 as	(
					select _sub_populations as res
					)
			,w2 as	(
					select json_array_elements(w1.res) as res from w1
					)
			,w3 as	(
					select
							(res->>'id')::integer as id,
							replace(replace((res->>'sub_population')::varchar,'[',''),']','') as sub_population,
							(res->>'label_en')::varchar as label_en
					from
							w2
					)
			,w4 as	(
					select
							w3.id,
							(string_to_array(w3.sub_population,','))::integer[] as sub_population,
							w3.label_en
					from
							w3
					)
			select
					w4.sub_population,
					w4.label_en
			from
					w4 where w4.id = _array_id[i]
			into
					_sub_population_i,
					_label_en_i;
						
			select count(*) from @extschema@.fn_etl_check_sub_populations4etl
				(
				_array_id[i],
				_sub_population_i,
				_label_en_i,
				'en'::varchar,
				_etl_id
				)
			into _count_of_sub_populations;
				
			if _count_of_sub_populations = 0 -- input sub_population not exists in target DB
			then
				_res := _res || _array_id[i];
			else
				_res := _res;
			end if;
		end loop;
	
		if _res = array[0]
		then
			_res := null::integer[];
		else	
			_res := array_remove(_res,0);
		end if;
	
		return _res;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_check_sub_populations4etl_json(json, integer[]) is
'The function returns one record of sub population if input label of sub population was paired in target DB or the function returns record(s) of sub populations that are possible to pair in target DB. Output is in JSON format.';

grant execute on function @extschema@.fn_etl_check_sub_populations4etl_json(json, integer[]) to public;