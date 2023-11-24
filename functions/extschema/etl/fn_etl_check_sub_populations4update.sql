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

-- Function: @extschema@.fn_etl_check_sub_populations4update(json)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_check_sub_populations4update(json) CASCADE;

create or replace function @extschema@.fn_etl_check_sub_populations4update
(
	_metadatas json
)
returns table
(
	sub_population			integer,
	label_source			varchar,
	description_source		text,
	label_en_source			varchar,
	description_en_source	text,
	label_target			varchar,
	description_target		text,
	label_en_target			varchar,
	description_en_target	text,
	check_label				boolean,
	check_description		boolean,
	check_label_en			boolean,
	check_description_en	boolean
)
as
$$
declare
begin
		if _metadatas is null
		then
			raise exception 'Error 01: fn_etl_check_sub_populations4update: Input argument _metadatas must not be NULL!';
		end if;
		-----------------------------------------
		return query
		with
		w1 as 	(
				select _metadatas as metadatas
				)
		,w2 as	(
				select json_array_elements(w1.metadatas) as metadatas from w1
				)
		,w3 as	(
				select
						(w2.metadatas->>'sub_population')::integer as sub_population_target,
						(w2.metadatas->>'label')::varchar as label_source,
						(w2.metadatas->>'description')::text as description_source,
						(w2.metadatas->>'label_en')::varchar as label_en_source,
						(w2.metadatas->>'description_en')::text as description_en_source
				from
						w2
				)
		,w4 as	(
				select
						w3.*,
						csp.label as label_target,
						csp.description as description_target,
						csp.label_en as label_en_target,
						csp.description_en as description_en_target
				from
						w3
						inner join @extschema@.c_sub_population as csp
						on w3.sub_population_target = csp.id
				)
		,w5 as	(
				select
						w4.*,
						string_to_array(w4.label_source,';') as array_label_source,
						string_to_array(w4.description_source,';') as array_description_source,
						string_to_array(w4.label_en_source,';') as array_label_en_source,
						string_to_array(w4.description_en_source,';') as array_description_en_source,
						string_to_array(w4.label_target,';') as array_label_target,
						string_to_array(w4.description_target,';') as array_description_target,
						string_to_array(w4.label_en_target,';') as array_label_en_target,
						string_to_array(w4.description_en_target,';') as array_description_en_target
				from
						w4
				)
		,w6 as	(
				select
						w5.*,
						@extschema@.fn_etl_array_compare(w5.array_label_source,w5.array_label_target) as check_label,
						@extschema@.fn_etl_array_compare(w5.array_description_source,w5.array_description_target) as check_description,
						@extschema@.fn_etl_array_compare(w5.array_label_en_source,w5.array_label_en_target) as check_label_en,
						@extschema@.fn_etl_array_compare(w5.array_description_en_source,w5.array_description_en_target) as check_description_en
				from
						w5
				)
		select
				w6.sub_population_target as sub_population,
				w6.label_source,
				w6.description_source,
				w6.label_en_source,
				w6.description_en_source,
				w6.label_target,
				w6.description_target,
				w6.label_en_target,
				w6.description_en_target,
				w6.check_label,
				w6.check_description,
				w6.check_label_en,
				w6.check_description_en
		from
				w6
		where
				w6.check_label = false or
				w6.check_description = false or
				w6.check_label_en = false or
				w6.check_description_en = false;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_check_sub_populations4update(json) is
'The tunction returns records of sub populations with informations whether their source labels or descriptions are different from target.';

grant execute on function @extschema@.fn_etl_check_sub_populations4update(json) to public;