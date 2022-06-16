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
		_panels					varchar[];
		_reference_year_sets	varchar[];
		_country				varchar;
		_target_variable		integer;
		_res					json;
begin
		if _variables is null
		then
			raise exception 'Error 01: fn_etl_check_variables: Input argument _variables must not by NULL!';
		end if;
	
		_panels := (select array_agg(t.res) from (select json_array_elements_text((_variables->'panels')) as res) as t);
		_reference_year_sets := (select array_agg(t.res) from (select json_array_elements_text((_variables->'reference_year_sets')) as res) as t);
		_country := (_variables->>'country')::varchar;
		_target_variable := (_variables->>'target_variable')::integer;
	
		if _panels is null
		then
			raise exception 'Error 02: fn_etl_check_variables: Internal argument _panels must not by NULL!';
		end if;
	
		if _reference_year_sets is null
		then
			raise exception 'Error 03: fn_etl_check_variables: Internal argument _reference_year_sets must not by NULL!';
		end if;
	
		if _country is null
		then
			raise exception 'Error 04: fn_etl_check_variables: Internal argument _country must not by NULL!';
		end if;
	
		if _target_variable is null
		then
			raise exception 'Error 05: fn_etl_check_variables: Internal argument _target_variable must not by NULL!';
		end if;
	
		if	(select count(id) = 0 from sdesign.c_country where label = _country)
		then
			raise exception 'Error 06: fn_etl_check_variables: Input argument _country = %  (LABEL) is not present in sampling design!',_country;
		end if;	
	
		if	array_length(_panels,1)
			is distinct from
				(
				select count(id) from sdesign.t_panel where stratum in
				(select id from sdesign.t_stratum where strata_set in
				(select id from sdesign.t_strata_set where country = (select id from sdesign.c_country where label = _country)))
				and panel in (select unnest(_panels))
				)
		then
			raise exception 'Error 07: fn_etl_check_variables: Some input panel is not present in sampling design!';
		end if;
	
		if	array_length(_reference_year_sets,1)
			is distinct from
			(
			select count(id) from sdesign.t_reference_year_set where id in
			(select reference_year_set from sdesign.cm_refyearset2panel_mapping where panel in
			(select id from sdesign.t_panel where stratum in
			(select id from sdesign.t_stratum where strata_set in
			(select id from sdesign.t_strata_set where country = (select id from sdesign.c_country where label = _country)))
			and panel in (select unnest(_panels))))
			and reference_year_set in (select unnest(_reference_year_sets))
			)
		then
			raise exception 'Error 08: fn_etl_check_variables: Some input reference_year_set is not present in sampling design!';
		end if;
	
		if	(select count(id) = 0 from @extschema@.c_target_variable where id = _target_variable)
		then
			raise exception 'Error 09: fn_etl_check_variables: Input argument _target_variable = %  (ID) is not present in c_target_variable!',_target_variable;
		end if;
	
		with
		w1 as	(
				select a.*, b.* from
				@extschema@.t_target_data as a inner join
				(
				select * from sdesign.t_plot_measurement_dates where reference_year_set in
				(select id from sdesign.t_reference_year_set where id in
				(select reference_year_set from sdesign.cm_refyearset2panel_mapping where panel in
				(select id from sdesign.t_panel where stratum in
				(select id from sdesign.t_stratum where strata_set in
				(select id from sdesign.t_strata_set where country = (select id from sdesign.c_country where label = _country)))
				and panel in (select unnest(_panels))))
				and reference_year_set in (select unnest(_reference_year_sets)))
				) as b
				on a.plot = b.plot and a.reference_year_set = b.reference_year_set
				)
		,w2 as	(
				select distinct variable from w1 order by variable
				)
		,w3 as	(
				select variable from w2 where variable in (select id from @extschema@.t_variable where target_variable = _target_variable) -- 1
				)
		,w4 as	(
				select
					t1.target_variable,
					t1.sub_population_category,
					t1.area_domain_category,
					coalesce(t2.label,'null'::varchar) as spc_label,
					coalesce(t3.label,'null'::varchar) as adc_label,
					coalesce(t4.label,'null'::varchar) as spt_label,
					coalesce(t5.label,'null'::varchar) as adt_label
		 		from
					(select * from @extschema@.t_variable where id in (select variable from w3)) as t1
					left join @extschema@.c_sub_population_category as t2 on t1.sub_population_category = t2.id
					left join @extschema@.c_area_domain_category as t3 on t1.area_domain_category = t3.id
					left join @extschema@.c_sub_population as t4 on t2.sub_population = t4.id
					left join @extschema@.c_area_domain as t5 on t3.area_domain = t5.id
				order by t1.id 
				)
		,w5 as	(
				select distinct spt_label, spc_label, adt_label, adc_label from w4
				)
		,w6 as	(
				select
						spt_label,
						spc_label,
						adt_label,
						adc_label,
						string_to_array(spt_label,';') as spt_label_array,
						string_to_array(spc_label,';') as spc_label_array,
						string_to_array(adt_label,';') as adt_label_array,
						string_to_array(adc_label,';') as adc_label_array
				from w5
				)
		,w7 as	(
				select json_array_elements(_variables->'variables') as s
				)
		,w8 as	(
				select
						string_to_array((s->>'sub_population')::varchar,';')	as vsp,
						string_to_array((s->>'sub_population_category')::varchar,';')	as vspc,
						string_to_array((s->>'area_domain')::varchar,';')	as vad,
						string_to_array((s->>'area_domain_category')::varchar,';')	as vadc
				from w7
				)
		,w9 as	(
				select
						w6.*,
						w8.*,
						case when (w8.vsp is null or w8.vspc is null or w8.vad is null or w8.vadc is null) then true
						else false
						end as is_missing
				from
						w6 left join w8
				on
					(
					@extschema@.fn_etl_array_compare(w6.spt_label_array,w8.vsp)  and
					@extschema@.fn_etl_array_compare(w6.spc_label_array,w8.vspc) and
					@extschema@.fn_etl_array_compare(w6.adt_label_array,w8.vad)  and
					@extschema@.fn_etl_array_compare(w6.adc_label_array,w8.vadc)
					)
				)
		select
				json_agg(json_build_object(
					'sub_population',	w9.spt_label,
					'sub_population_category',	w9.spc_label,
					'area_domain',	w9.adt_label,
					'area_domain_category',	w9.adc_label))
		from
				w9 where is_missing = true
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