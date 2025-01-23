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

-- Function: @extschema@.fn_etl_import_sub_population_non_atomic(integer, boolean, integer[])

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_import_sub_population_non_atomic(integer, boolean, integer[]) CASCADE;

create or replace function @extschema@.fn_etl_import_sub_population_non_atomic
(
	_id					integer,
	_atomic				boolean,
	_etl_id_atomics		integer[] -- atomically AD etl ids that constitute non-atomically AD
)
returns table
(
	id		integer,
	etl_id	integer
)
as
$$
declare
	_label_i			varchar;
	_description_i		text;
	_label_en_i			varchar;
	_description_en_i	text;
	_res_label			varchar;
	_res_description	text;
	_res_label_en		varchar;
	_res_description_en	text;
	_etl_id				integer;
begin
	if _id is null
	then
		raise exception 'Error 01: fn_etl_import_sub_population_non_atomic: Input argument _id must not be NULL!';
	end if;

	if _atomic is null
	then
		raise exception 'Error 02: fn_etl_import_sub_population_non_atomic: Input argument _atomic must not be NULL!';
	end if;

	if _etl_id_atomics is null
	then
		raise exception 'Error 03: fn_etl_import_sub_population_non_atomic: Input argument _etl_id_atomics must not be NULL!';
	end if;

	if _atomic = true
	then
		raise exception 'Error 04: fn_etl_import_sub_population_non_atomic: Input argument _atomic must be FALSE!';
	end if;

	for i in 1..array_length(_etl_id_atomics,1)
	loop
		select
				csp.label,
				csp.description,
				csp.label_en,
				csp.description_en
		from
				@extschema@.c_sub_population as csp
		where
				csp.id = _etl_id_atomics[i]
		into
				_label_i,
				_description_i,
				_label_en_i,
				_description_en_i;
			
		if _label_en_i is null
		then
			raise exception 'Error 05: fn_etl_import_sub_population_non_atomic: For etl_id = % not exists atomic sub population in c_sub_population table!',_etl_id_atomics[i];
		end if;
	
		if i = 1
		then
			_res_label := _label_i;
			_res_description := _description_i;
			_res_label_en := _label_en_i;
			_res_description_en := _description_en_i;
		else
			_res_label := _res_label || ';'::varchar || _label_i;
			_res_description := _res_description || ';'::text || _description_i;
			_res_label_en := _res_label_en || ';'::varchar || _label_en_i;
			_res_description_en := _res_description_en || ';'::text || _description_en_i;
		end if;
	end loop;

	insert into @extschema@.c_sub_population(label,description,label_en,description_en,atomic)
	select _res_label, _res_description, _res_label_en, _res_description_en, false
	returning c_sub_population.id
	into _etl_id;

	return query select _id, _etl_id;
	
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_import_sub_population_non_atomic(integer, boolean, integer[]) is
'Function inserts a record into table c_sub_population based on given parameters.';

grant execute on function @extschema@.fn_etl_import_sub_population_non_atomic(integer, boolean, integer[]) to public;