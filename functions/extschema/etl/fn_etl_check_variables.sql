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

-- Function: @extschema@.fn_etl_check_variables(json)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_check_variables(json) CASCADE;

create or replace function @extschema@.fn_etl_check_variables
(
	_variables	json
)
returns json
as
$$
declare
		_country									varchar;
		_target_variable							integer;
		_count_comb_panels_and_reference_year_sets	integer;
		_refyearset2panel_mapping					integer[];
		_res										json;
begin
		if _variables is null
		then
			raise exception 'Error 01: fn_etl_check_variables: Input argument _variables must not by NULL!';
		end if;

		_country := (_variables->>'country')::varchar;
		_target_variable := (_variables->>'target_variable')::integer;

		-- check country --
		if _country is null
		then
			raise exception 'Error 02: fn_etl_check_variables: Internal argument _country must not by NULL!';
		end if;

		if	(select count(id) is distinct from 1 from sdesign.c_country where label = _country)
		then
			raise exception 'Error 03: fn_etl_check_variables: Input JSON element "country = %" is not present in table sdesign.c_country!',_country;
		end if;

		------------
		-- raise notice '_country: %',_country;
		------------

		-- check target_variable
		if _target_variable is null
		then
			raise exception 'Error 04: fn_etl_check_variables: Internal argument _target_variable must not by NULL!';
		end if;

		if	(select count(id) is distinct from 1 from @extschema@.c_target_variable where id = _target_variable)
		then
			raise exception 'Error 05: fn_etl_check_variables: Input JSON element "target_variable = %" is not present in table c_target_variable!',_target_variable;
		end if;

		------------
		-- raise notice '_target_variable: %',_target_variable;
		------------			

		-- check 1
		with
		w1 as	(
				select json_array_elements(_variables->'panels_and_reference_year_sets') as s
				)
		,w2 as	(
				select
						(s->>'panel')::varchar				as panel,
						(s->>'reference_year_set')::varchar as reference_year_set
				from w1
				)
		select count(*) from w2
		into _count_comb_panels_and_reference_year_sets;

		if _count_comb_panels_and_reference_year_sets is null
		then
			raise exception 'Error 06: fn_etl_check_variables: Internal argument _count_comb_panels_and_reference_year_sets must not by NULL!';
		end if;

		------------
		-- raise notice '_count_comb_panels_and_reference_year_sets: %',_count_comb_panels_and_reference_year_sets;
		------------	

		-- check 2
		with
		w1 as	(
				select json_array_elements(_variables->'panels_and_reference_year_sets') as s
				)
		,w2 as	(
				select
						(s->>'panel')::varchar				as panel,
						(s->>'reference_year_set')::varchar	as reference_year_set
				from w1
				)
		,w3 as	(
				select
					t1.id as panel_id,
					t1.panel,
					t3.id as reference_year_set_id,
					t3.reference_year_set,
					t2.id as refyearset2panel_mapping
				from
					(
					select id, panel from sdesign.t_panel where stratum in
					(select id from sdesign.t_stratum where strata_set in
					(select id from sdesign.t_strata_set where country = 
					(select id from sdesign.c_country where label = _country)))
					) as t1
				inner join sdesign.cm_refyearset2panel_mapping as t2 on t1.id = t2.panel
				inner join sdesign.t_reference_year_set as t3 on t2.reference_year_set = t3.id
				)
		,w4 as	(
				select w3.refyearset2panel_mapping from w2 inner join w3
				on w2.panel = w3.panel and w2.reference_year_set = w3.reference_year_set
				)
		select array_agg(w4.refyearset2panel_mapping order by w4.refyearset2panel_mapping)
		from w4
		into _refyearset2panel_mapping;

		------------
		-- raise notice '_refyearset2panel_mapping: %',_refyearset2panel_mapping;
		------------			

		if _refyearset2panel_mapping is null
		then
			raise exception 'Error 07: fn_etl_check_variables: Internal argument _refyearset2panel_mapping must not by NULL!';
		end if;	

		if _count_comb_panels_and_reference_year_sets != array_length(_refyearset2panel_mapping,1)
		then
			raise exception 'Error 08: fn_etl_check_variables: Some input combination of panel and reference year set is not present in sampling design!';
		end if;			

		with
		w1 as	(
				select
						a.*
				from
							(select * from @extschema@.t_available_datasets) as a
				inner join	(		
							select * from sdesign.cm_refyearset2panel_mapping
							where id in (select unnest(_refyearset2panel_mapping))
							) as b
									on a.panel = b.panel and a.reference_year_set = b.reference_year_set
				)
		,w2 as	(
				select distinct variable from w1 where variable in
					(select id from @extschema@.t_variable where target_variable = _target_variable)
				order by variable
				)
		,w3 as	(
				select
					t1.target_variable,
					t1.sub_population_category,
					t1.area_domain_category,
					coalesce(t2.label_en,'null'::varchar) as spc_label,
					coalesce(t3.label_en,'null'::varchar) as adc_label,
					coalesce(t4.label_en,'null'::varchar) as spt_label,
					coalesce(t5.label_en,'null'::varchar) as adt_label
		 		from
					(select * from @extschema@.t_variable where id in (select variable from w2)) as t1
					left join @extschema@.c_sub_population_category as t2 on t1.sub_population_category = t2.id
					left join @extschema@.c_area_domain_category as t3 on t1.area_domain_category = t3.id
					left join @extschema@.c_sub_population as t4 on t2.sub_population = t4.id
					left join @extschema@.c_area_domain as t5 on t3.area_domain = t5.id
				order by t1.id 
				)
		,w4 as	(
				select distinct spt_label, spc_label, adt_label, adc_label from w3
				)
		,w5 as	(
				select
						spt_label,
						spc_label,
						adt_label,
						adc_label,
						string_to_array(spt_label,';') as spt_label_array,
						string_to_array(spc_label,';') as spc_label_array,
						string_to_array(adt_label,';') as adt_label_array,
						string_to_array(adc_label,';') as adc_label_array
				from w4
				)
		,w6 as	(
				select json_array_elements(_variables->'variables') as s
				)
		,w7 as	(
				select
						string_to_array((s->>'sub_population')::varchar,';')	as vsp,
						string_to_array((s->>'sub_population_category')::varchar,';')	as vspc,
						string_to_array((s->>'area_domain')::varchar,';')	as vad,
						string_to_array((s->>'area_domain_category')::varchar,';')	as vadc
				from w6
				)
		,w8 as	(
				select
						w5.*,
						w7.*,
						case when (w7.vsp is null or w7.vspc is null or w7.vad is null or w7.vadc is null) then true
						else false
						end as is_missing
				from
						w5 left join w7
				on
					(
					@extschema@.fn_etl_array_compare(w5.spt_label_array,w7.vsp)  and
					@extschema@.fn_etl_array_compare(w5.spc_label_array,w7.vspc) and
					@extschema@.fn_etl_array_compare(w5.adt_label_array,w7.vad)  and
					@extschema@.fn_etl_array_compare(w5.adc_label_array,w7.vadc)
					)
				)
		select
				json_agg(json_build_object(
					'sub_population', w8.spt_label,
					'sub_population_category', w8.spc_label,
					'area_domain', w8.adt_label,
					'area_domain_category',	w8.adc_label))
		from
				w8 where is_missing = true
		into
				_res;
	
		return _res;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_check_variables(json) is
'Function checks that input variables are contained in target database.';

grant execute on function @extschema@.fn_etl_check_variables(json) to public;	