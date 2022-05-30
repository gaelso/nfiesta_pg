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


DROP VIEW @extschema@.v_conf_overview;


ALTER TABLE  @extschema@.c_target_variable DROP COLUMN state_or_change;
ALTER TABLE  @extschema@.c_target_variable DROP COLUMN etl_join_id;


-- <view name="v_conf_overview" schema="extschema" src="views/extschema/v_conf_overview.sql">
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

-- drop view if exists @extschema@.v_conf_overview;
create or replace view @extschema@.v_conf_overview as (
with w_confs AS MATERIALIZED (
	select
		t_estimate_conf.id as estimate_conf,
		t_total_estimate_conf.id as total_estimate_conf,
		t_total_estimate_conf.panel_refyearset_group,
		t_aux_conf.id as aux_conf,
		t_aux_conf.panel_refyearset_group AS aux_conf_prg,
		t_total_estimate_conf_denom.id as total_estimate_conf__denom,
		t_aux_conf_denom.id as aux_conf__denom,
		case 	when 
				t_total_estimate_conf.id is not null and 
				t_aux_conf.id is null and 
				t_total_estimate_conf_denom.id is null and 
				t_aux_conf_denom.id is null 
			then '1p_total'
			when 
				t_total_estimate_conf.id is not null and 
				t_aux_conf.id is null and 
				t_total_estimate_conf_denom.id is not null and 
				t_aux_conf_denom.id is null 
			then '1p1p_ratio'
			when 
				t_total_estimate_conf.id is not null and 
				t_aux_conf.id is not null and 
				t_total_estimate_conf_denom.id is null and 
				t_aux_conf_denom.id is null 
			then '2p_total'
			when 
				t_total_estimate_conf.id is not null and 
				t_aux_conf.id is not null and 
				t_total_estimate_conf_denom.id is not null and 
				t_aux_conf_denom.id is null 
			then '2p1p_ratio'
			when 
				t_total_estimate_conf.id is not null and 
				t_aux_conf.id is null and 
				t_total_estimate_conf_denom.id is not null and 
				t_aux_conf_denom.id is not null 
			then '1p2p_ratio'
			when 
				t_total_estimate_conf.id is not null and 
				t_aux_conf.id is not null and 
				t_total_estimate_conf_denom.id is not null and 
				t_aux_conf_denom.id is not null 
			then '2p2p_ratio'
			else 'unknown'
		end as estimate_type_str,
		coalesce(t_aux_conf.sigma, t_aux_conf_denom.sigma) as sigma,
		coalesce(t_total_estimate_conf.force_synthetic, t_total_estimate_conf_denom.force_synthetic) as force_synthetic,
------------------------additional info begin-----------------------------------
		coalesce(t_aux_conf.param_area, t_aux_conf_denom.param_area) as param_area, 
		coalesce(f_a_param_area.param_area_code, f_a_param_area_denom.param_area_code) as param_area_code,
		coalesce(t_aux_conf.model, t_aux_conf_denom.model) as model, 
		coalesce(t_model.description, t_model_denom.description) as model_description,
		t_total_estimate_conf.estimation_cell, c_estimation_cell.label as estimation_cell_label, c_estimation_cell.estimation_cell_collection, --f_a_cell.geom,
		t_variable.id as variable, t_variable.target_variable,
		(((c_target_variable.metadata->'cs')->'indicator')->>'label'::varchar) as target_variable_label,
		t_variable.sub_population_category, c_sub_population_category.label as sub_population_category_label,
		t_variable.area_domain_category, c_area_domain_category.label as area_domain_category_label,
		c_estimation_period.estimate_date_begin, c_estimation_period.estimate_date_end
------------------------additional info end-------------------------------------
	from @extschema@.t_estimate_conf
        inner join @extschema@.t_total_estimate_conf ON t_total_estimate_conf.id = t_estimate_conf.total_estimate_conf
	inner join @extschema@.c_estimation_period ON c_estimation_period.id = t_total_estimate_conf.estimation_period
	left join @extschema@.t_aux_conf ON t_aux_conf.id = t_total_estimate_conf.aux_conf
        left join @extschema@.t_total_estimate_conf as t_total_estimate_conf_denom ON t_total_estimate_conf_denom.id = t_estimate_conf.denominator
	left join @extschema@.t_aux_conf as t_aux_conf_denom ON t_aux_conf_denom.id = t_total_estimate_conf_denom.aux_conf
------------------------additional info begin-----------------------------------
	left join @extschema@.f_a_param_area on (t_aux_conf.param_area = f_a_param_area.gid)
	left join @extschema@.t_model on (t_aux_conf.model = t_model.id)
	left join @extschema@.f_a_param_area as f_a_param_area_denom on (t_aux_conf_denom.param_area = f_a_param_area_denom.gid)
	left join @extschema@.t_model as t_model_denom on (t_aux_conf_denom.model = t_model_denom.id)
	inner join @extschema@.c_estimation_cell on (t_total_estimate_conf.estimation_cell = c_estimation_cell.id)
	inner join @extschema@.t_variable on (t_total_estimate_conf.variable = t_variable.id)
	inner join @extschema@.c_target_variable on (t_variable.target_variable = c_target_variable.id)
	left join @extschema@.c_sub_population_category on (t_variable.sub_population_category = c_sub_population_category.id)
	left join @extschema@.c_area_domain_category on (t_variable.area_domain_category = c_area_domain_category.id)
------------------------additional info end-------------------------------------
	order by t_estimate_conf.id
)
, w_confs_2nd_panels AS MATERIALIZED (
	select w_confs.*,
		array_agg(t_panel_refyearset_group.panel order by t_panel_refyearset_group.panel) as panels,
		array_agg(t_panel_refyearset_group.reference_year_set order by t_panel_refyearset_group.panel) as ref_year_sets
	from w_confs
	inner join @extschema@.t_panel_refyearset_group on (t_panel_refyearset_group.panel_refyearset_group = w_confs.panel_refyearset_group)
	group by w_confs.estimate_conf, w_confs.total_estimate_conf, w_confs.panel_refyearset_group, 
			w_confs.aux_conf, w_confs.aux_conf_prg, w_confs.total_estimate_conf__denom, w_confs.aux_conf__denom,
			w_confs.estimate_type_str, w_confs.sigma, w_confs.force_synthetic,
			w_confs.param_area, w_confs.param_area_code,
			w_confs.model, w_confs.model_description,
			w_confs.estimation_cell, w_confs.estimation_cell_label, w_confs.estimation_cell_collection,
			w_confs.variable, w_confs.target_variable, w_confs.target_variable_label,
			w_confs.sub_population_category, w_confs.sub_population_category_label, w_confs.area_domain_category, w_confs.area_domain_category_label,
			w_confs.estimate_date_begin, w_confs.estimate_date_end
)
	select w_confs_2nd_panels.*,
		array_agg(t_panel_refyearset_group.panel order by t_panel_refyearset_group.panel) as aux_conf_panels
	from w_confs_2nd_panels
	left join @extschema@.t_panel_refyearset_group on (t_panel_refyearset_group.panel_refyearset_group = w_confs_2nd_panels.aux_conf_prg)
	group by w_confs_2nd_panels.estimate_conf, w_confs_2nd_panels.total_estimate_conf, w_confs_2nd_panels.panel_refyearset_group, 
			w_confs_2nd_panels.aux_conf, w_confs_2nd_panels.aux_conf_prg, w_confs_2nd_panels.total_estimate_conf__denom, w_confs_2nd_panels.aux_conf__denom,
			w_confs_2nd_panels.estimate_type_str, w_confs_2nd_panels.sigma, w_confs_2nd_panels.force_synthetic,
			w_confs_2nd_panels.param_area, w_confs_2nd_panels.param_area_code,
			w_confs_2nd_panels.model, w_confs_2nd_panels.model_description,
			w_confs_2nd_panels.estimation_cell, w_confs_2nd_panels.estimation_cell_label, w_confs_2nd_panels.estimation_cell_collection, w_confs_2nd_panels.variable, w_confs_2nd_panels.target_variable, w_confs_2nd_panels.target_variable_label,
			w_confs_2nd_panels.sub_population_category, w_confs_2nd_panels.sub_population_category_label, w_confs_2nd_panels.area_domain_category, w_confs_2nd_panels.area_domain_category_label,
			w_confs_2nd_panels.estimate_date_begin, w_confs_2nd_panels.estimate_date_end,
			w_confs_2nd_panels.panels, w_confs_2nd_panels.ref_year_sets

);
--select * from @extschema@.v_conf_overview;

GRANT SELECT ON TABLE @extschema@.v_conf_overview TO PUBLIC;
-- </view>



-- ETL FUNCTIONS --


-- <function name="fn_etl_check_target_variable" schema="extschema" src="functions/extschema/etl/fn_etl_check_target_variable.sql">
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

-- Function: @extschema@.fn_etl_check_target_variable(json)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_check_target_variable(json) CASCADE;

create or replace function @extschema@.fn_etl_check_target_variable
(
	_metadata json
)
returns integer
as
$$
declare
		_id integer;
begin
		if _metadata is null
		then
			raise exception 'Error 01: fn_etl_check_target_variable: Input argument _metadata must not by NULL!';
		end if; 
	
		select id from @extschema@.c_target_variable
		where (metadata::jsonb @> _metadata::jsonb and _metadata::jsonb @> metadata::jsonb)
		into _id;

		return _id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_check_target_variable(json) is
'Function returns record ID from table c_target_variable based on given parameter.';

grant execute on function @extschema@.fn_etl_check_target_variable(json) to public;
-- </function>



-- <function name="fn_etl_import_target_variable" schema="extschema" src="functions/extschema/etl/fn_etl_import_target_variable.sql">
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

-- Function: @extschema@.fn_etl_import_target_variable(json)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_import_target_variable(json) CASCADE;

create or replace function @extschema@.fn_etl_import_target_variable
(
	_metadata json
)
returns integer
as
$$
declare
		_id integer;
begin
	if _metadata is null
	then
		raise exception 'Error 01: fn_etl_import_target_variable: Input argument _metadata must not by NULL!';
	end if; 

	insert into @extschema@.c_target_variable(metadata)
	select _metadata
	returning id
	into _id;

	return _id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_import_target_variable(json) is
'Function inserts a record into table c_target_variable based on given parameters.';

grant execute on function @extschema@.fn_etl_import_target_variable(json) to public;

-- </function>



-- <function name="fn_etl_array_compare" schema="extschema" src="functions/extschema/etl/fn_etl_array_compare.sql">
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

-- Function: @extschema@.fn_etl_array_compare(anyarray,anyarray)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_array_compare(anyarray,anyarray) CASCADE;

create or replace function @extschema@.fn_etl_array_compare(anyarray,anyarray) 
returns boolean as $$
declare
		_res	boolean;
begin
	_res := (	
			select
				case
			  		when array_dims($1) <> array_dims($2) then 'f'
			 		when array_length($1,1) <> array_length($2,1) then 'f'
			  	else
				    not exists	(
						        select 1
						        from unnest($1) a 
						        full join unnest($2) b on (a=b) 
						        where a is null or b is null
				   				)
		  		end
		  	);
	
	return _res;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_array_compare(anyarray, anyarray) is
'Function returns true (the number of elements and the elements are identical) or false (the number of elements and the elements are not identical).';

grant execute on function @extschema@.fn_etl_array_compare(anyarray, anyarray) to public;
-- </function>



-- <function name="fn_etl_check_variables" schema="extschema" src="functions/extschema/etl/fn_etl_check_variables.sql">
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
						string_to_array((s->>'vsp')::varchar,';')	as vsp,
						string_to_array((s->>'vspc')::varchar,';')	as vspc,
						string_to_array((s->>'vad')::varchar,';')	as vad,
						string_to_array((s->>'vadc')::varchar,';')	as vadc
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
					'vsp',	w9.spt_label,
					'vspc',	w9.spc_label,
					'vad',	w9.adt_label,
					'vadc',	w9.adc_label))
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
-- </function>



-- <function name="fn_etl_check_sub_population" schema="extschema" src="functions/extschema/etl/fn_etl_check_sub_population.sql">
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

-- Function: @extschema@.fn_etl_check_sub_population(integer, varchar)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_check_sub_population(integer, varchar) CASCADE;

create or replace function @extschema@.fn_etl_check_sub_population
(
	_id		integer,
	_label	varchar
)
returns table
(
	id		integer,
	etl_id	integer
)
as
$$
declare
		_etl_id integer;
begin
		if _id is null
		then
			raise exception 'Error 01: fn_etl_check_sub_population: Input argument _id must not by NULL!';
		end if; 
	
		if _label is null
		then
			raise exception 'Error 02: fn_etl_check_sub_population: Input argument _label must not by NULL!';
		end if;
	
		select csp.id
		from @extschema@.c_sub_population as csp
		where @extschema@.fn_etl_array_compare(string_to_array(csp.label,';'),string_to_array(_label,';'))
		into _etl_id;	
	
		return query select _id, _etl_id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_check_sub_population(integer, varchar) is
'Function returns record ID from table c_sup_population based on given parameters.';

grant execute on function @extschema@.fn_etl_check_sub_population(integer, varchar) to public;
-- </function>



-- <function name="fn_etl_import_sub_population" schema="extschema" src="functions/extschema/etl/fn_etl_import_sub_population.sql">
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

-- Function: @extschema@.fn_etl_import_sub_population(integer, varchar, text, varchar, text)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_import_sub_population(integer, varchar, text, varchar, text) CASCADE;

create or replace function @extschema@.fn_etl_import_sub_population
(
	_id					integer,
	_label				varchar,
	_description		text,
	_label_en			varchar default null::varchar,
	_description_en		text default null::text
)
returns table
(
	id		integer,
	etl_id	integer
)
as
$$
declare
		_etl_id		integer;
begin
	if _id is null
	then
		raise exception 'Error 01: fn_etl_import_sub_population: Input argument _id must not by NULL!';
	end if;

	if _label is null
	then
		raise exception 'Error 02: fn_etl_import_sub_population: Input argument _label must not by NULL!';
	end if;

	if _description is null
	then
		raise exception 'Error 03: fn_etl_import_sub_population: Input argument _description must not by NULL!';
	end if; 

	insert into @extschema@.c_sub_population(label, description, label_en, description_en)
	select _label, _description, _label_en, _description_en
	returning c_sub_population.id
	into _etl_id;

	return query select _id, _etl_id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_import_sub_population(integer, varchar, text, varchar, text) is
'Function inserts a record into table c_sub_population based on given parameters.';

grant execute on function @extschema@.fn_etl_import_sub_population(integer, varchar, text, varchar, text) to public;
-- </function>



-- <function name="fn_etl_check_sub_population_category" schema="extschema" src="functions/extschema/etl/fn_etl_check_sub_population_category.sql">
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

-- Function: @extschema@.fn_etl_check_sub_population_category(integer, integer, varchar)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_check_sub_population_category(integer, integer, varchar) CASCADE;

create or replace function @extschema@.fn_etl_check_sub_population_category
(
	_id					integer,
	_sub_population		integer,
	_label				varchar
)
returns table
(
	id		integer,
	etl_id	integer
)
as
$$
declare
		_etl_id integer;
begin
		if _id is null
		then
			raise exception 'Error 01: fn_etl_check_sub_population_category: Input argument _id must not by NULL!';
		end if; 
	
		if _sub_population is null
		then
			raise exception 'Error 02: fn_etl_check_sub_population_category: Input argument _sub_population must not by NULL!';
		end if;
	
		if _label is null
		then
			raise exception 'Error 03: fn_etl_check_sub_population_category: Input argument _label must not by NULL!';
		end if;	
	
		select cspc.id
		from @extschema@.c_sub_population_category as cspc
		where sub_population = _sub_population
		and @extschema@.fn_etl_array_compare(string_to_array(cspc.label,';'),string_to_array(_label,';'))
		into _etl_id;	
	
		return query select _id, _etl_id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_check_sub_population_category(integer, integer, varchar) is
'Function returns record ID from table c_sup_population_category based on given parameters.';

grant execute on function @extschema@.fn_etl_check_sub_population_category(integer, integer, varchar) to public;
-- </function>



-- <function name="fn_etl_import_sub_population_category" schema="extschema" src="functions/extschema/etl/fn_etl_import_sub_population_category.sql">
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

-- Function: @extschema@.fn_etl_import_sub_population_category(integer, integer, varchar, text, varchar, text)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_import_sub_population_category(integer, integer, varchar, text, varchar, text) CASCADE;

create or replace function @extschema@.fn_etl_import_sub_population_category
(
	_id					integer,
	_sub_population		integer,
	_label				varchar,
	_description		text,
	_label_en			varchar default null::varchar,
	_description_en		text default null::text
)
returns table
(
	id		integer,
	etl_id	integer
)
as
$$
declare
		_etl_id		integer;
begin
	if _id is null
	then
		raise exception 'Error 01: fn_etl_import_sub_population_category: Input argument _id must not by NULL!';
	end if;

	if _sub_population is null
	then
		raise exception 'Error 02: fn_etl_import_sub_population_category: Input argument _sub_population must not by NULL!';
	end if;

	if _label is null
	then
		raise exception 'Error 03: fn_etl_import_sub_population_category: Input argument _label must not by NULL!';
	end if;

	if _description is null
	then
		raise exception 'Error 04: fn_etl_import_sub_population_category: Input argument _description must not by NULL!';
	end if; 

	insert into @extschema@.c_sub_population_category(sub_population, label, description, label_en, description_en)
	select _sub_population, _label, _description, _label_en, _description_en
	returning c_sub_population_category.id
	into _etl_id;

	return query select _id, _etl_id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_import_sub_population_category(integer, integer, varchar, text, varchar, text) is
'Function inserts a record into table c_sub_population_category based on given parameters.';

grant execute on function @extschema@.fn_etl_import_sub_population_category(integer, integer, varchar, text, varchar, text) to public;
-- </function>



-- <function name="fn_etl_check_area_domain" schema="extschema" src="functions/extschema/etl/fn_etl_check_area_domain.sql">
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

-- Function: @extschema@.fn_etl_check_area_domain(integer, varchar)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_check_area_domain(integer, varchar) CASCADE;

create or replace function @extschema@.fn_etl_check_area_domain
(
	_id		integer,
	_label	varchar
)
returns table
(
	id		integer,
	etl_id	integer
)
as
$$
declare
		_etl_id integer;
begin
		if _id is null
		then
			raise exception 'Error 01: fn_etl_check_area_domain: Input argument _id must not by NULL!';
		end if; 
	
		if _label is null
		then
			raise exception 'Error 02: fn_etl_check_area_domain: Input argument _label must not by NULL!';
		end if;
	
		select cad.id
		from @extschema@.c_area_domain as cad
		where @extschema@.fn_etl_array_compare(string_to_array(cad.label,';'),string_to_array(_label,';'))
		into _etl_id;	

		return query select _id, _etl_id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_check_area_domain(integer, varchar) is
'Function returns record ID from table c_area_domain based on given parameters.';

grant execute on function @extschema@.fn_etl_check_area_domain(integer, varchar) to public;
-- </function>



-- <function name="fn_etl_import_area_domain" schema="extschema" src="functions/extschema/etl/fn_etl_import_area_domain.sql">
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

-- Function: @extschema@.fn_etl_import_area_domain(integer, varchar, text, varchar, text)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_import_area_domain(integer, varchar, text, varchar, text) CASCADE;

create or replace function @extschema@.fn_etl_import_area_domain
(
	_id					integer,
	_label				varchar,
	_description		text,
	_label_en			varchar default null::varchar,
	_description_en		text default null::text
)
returns table
(
	id		integer,
	etl_id	integer
)
as
$$
declare
		_etl_id		integer;
begin
	if _id is null
	then
		raise exception 'Error 01: fn_etl_import_area_domain: Input argument _id must not by NULL!';
	end if;

	if _label is null
	then
		raise exception 'Error 02: fn_etl_import_area_domain: Input argument _label must not by NULL!';
	end if;

	if _description is null
	then
		raise exception 'Error 03: fn_etl_import_area_domain: Input argument _description must not by NULL!';
	end if; 

	insert into @extschema@.c_area_domain(label, description, label_en, description_en)
	select _label, _description, _label_en, _description_en
	returning c_area_domain.id
	into _etl_id;

	return query select _id, _etl_id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_import_area_domain(integer, varchar, text, varchar, text) is
'Function inserts a record into table c_area_domain based on given parameters.';

grant execute on function @extschema@.fn_etl_import_area_domain(integer, varchar, text, varchar, text) to public;
-- </function>



-- <function name="fn_etl_check_area_domain_category" schema="extschema" src="functions/extschema/etl/fn_etl_check_area_domain_category.sql">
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

-- Function: @extschema@.fn_etl_check_area_domain_category(integer, integer, varchar)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_check_area_domain_category(integer, integer, varchar) CASCADE;

create or replace function @extschema@.fn_etl_check_area_domain_category
(
	_id					integer,
	_area_domain		integer,
	_label				varchar
)
returns table
(
	id		integer,
	etl_id	integer
)
as
$$
declare
		_etl_id integer;
begin
		if _id is null
		then
			raise exception 'Error 01: fn_etl_check_area_domain_category: Input argument _id must not by NULL!';
		end if; 
	
		if _area_domain is null
		then
			raise exception 'Error 02: fn_etl_check_area_domain_category: Input argument _area_domain must not by NULL!';
		end if;
	
		if _label is null
		then
			raise exception 'Error 03: fn_etl_check_area_domain_category: Input argument _label must not by NULL!';
		end if;	
	
		select cadc.id
		from @extschema@.c_area_domain_category as cadc
		where area_domain = _area_domain
		and @extschema@.fn_etl_array_compare(string_to_array(cadc.label,';'),string_to_array(_label,';'))
		into _etl_id;	
	
		return query select _id, _etl_id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_check_area_domain_category(integer, integer, varchar) is
'Function returns record ID from table c_area_domain_category based on given parameters.';

grant execute on function @extschema@.fn_etl_check_area_domain_category(integer, integer, varchar) to public;
-- </function>



-- <function name="fn_etl_import_area_domain_category" schema="extschema" src="functions/extschema/etl/fn_etl_import_area_domain_category.sql">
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

-- Function: @extschema@.fn_etl_import_area_domain_category(integer, integer, varchar, text, varchar, text)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_import_area_domain_category(integer, integer, varchar, text, varchar, text) CASCADE;

create or replace function @extschema@.fn_etl_import_area_domain_category
(
	_id					integer,
	_area_domain		integer,
	_label				varchar,
	_description		text,
	_label_en			varchar default null::varchar,
	_description_en		text default null::text
)
returns table
(
	id		integer,
	etl_id	integer
)
as
$$
declare
		_etl_id		integer;
begin
	if _id is null
	then
		raise exception 'Error 01: fn_etl_import_area_domain_category: Input argument _id must not by NULL!';
	end if;

	if _area_domain is null
	then
		raise exception 'Error 02: fn_etl_import_area_domain_category: Input argument _area_domain must not by NULL!';
	end if;

	if _label is null
	then
		raise exception 'Error 03: fn_etl_import_area_domain_category: Input argument _label must not by NULL!';
	end if;

	if _description is null
	then
		raise exception 'Error 04: fn_etl_import_area_domain_category: Input argument _description must not by NULL!';
	end if; 

	insert into @extschema@.c_area_domain_category(area_domain, label, description, label_en, description_en)
	select _area_domain, _label, _description, _label_en, _description_en
	returning c_area_domain_category.id
	into _etl_id;

	return query select _id, _etl_id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_import_area_domain_category(integer, integer, varchar, text, varchar, text) is
'Function inserts a record into table c_area_domain_category based on given parameters.';

grant execute on function @extschema@.fn_etl_import_area_domain_category(integer, integer, varchar, text, varchar, text) to public;
-- </function>



-- <function name="fn_etl_import_variable" schema="extschema" src="functions/extschema/etl/fn_etl_import_variable.sql">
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

-- Function: @extschema@.fn_etl_import_variable(json)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_import_variable(json) CASCADE;

create or replace function @extschema@.fn_etl_import_variable
(
	_variables	json
)
returns text
as
$$
declare
		_max_id_tv		integer;
		_res			text;
begin
		if _variables is null
		then
			raise exception 'Error 01: fn_etl_import_variable: Input argument _variables must not by NULL!';
		end if;
	
		_max_id_tv := (select coalesce(max(id),0) from @extschema@.t_variable);

		with
		w1 as	(
				select json_array_elements(_variables) as s
				)
		,w2 as	(
				select
						(s->>'target_variable')::integer	as target_variable,
						(s->>'spc')::integer				as sub_population_category,
						(s->>'adc')::integer				as area_domain_category
				from w1
				)
		,w3 as	(
				select target_variable, sub_population_category, area_domain_category
				from @extschema@.t_variable where target_variable = (select distinct target_variable from w2)
				)
		,w4 as	(
				select w2.target_variable, w2.sub_population_category, w2.area_domain_category from w2 except
				select w3.target_variable, w3.sub_population_category, w3.area_domain_category from w3
				)
		insert into @extschema@.t_variable(target_variable, sub_population_category, area_domain_category)
		select
				target_variable,
				case when sub_population_category = 0 then null::integer else sub_population_category end as sub_population_category,
				case when area_domain_category = 0 then null::integer else area_domain_category end as area_domain_category
		from w4
		order by target_variable, sub_population_category, area_domain_category;

		_res := concat('The ',(select count(*) from @extschema@.t_variable where id > _max_id_tv),' new rows were inserted into t_variable.');
	
		return _res;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_import_variable(json) IS
'The function solves ETL proces for t_variable table.';

grant execute on function @extschema@.fn_etl_import_variable(json) to public;
-- </function>



-- <function name="fn_etl_import_variable_hierarchy" schema="extschema" src="functions/extschema/etl/fn_etl_import_variable_hierarchy.sql">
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

-- Function: @extschema@.fn_etl_import_variable_hierarchy(json)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_import_variable_hierarchy(json) CASCADE;

create or replace function @extschema@.fn_etl_import_variable_hierarchy
(
	_variables	json
)
returns text
as
$$
declare
		_max_id_tvh		integer;
		_res			text;
begin
		if _variables is null
		then
			raise exception 'Error 01: fn_etl_import_variable_hierarchy: Input argument _variables must not by NULL!';
		end if;
	
		_max_id_tvh := (select coalesce(max(id),0) from @extschema@.t_variable_hierarchy);
	
		with
		w1 as	(
				select json_array_elements(_variables) as s
				)
		,w2 as	(
				select
						(s->>'target_variable')::integer	as target_variable,
						(s->>'spc')::integer				as sub_population_category,
						(s->>'adc')::integer				as area_domain_category,
						(s->>'spcs')::integer				as sub_population_category_superior,
						(s->>'adcs')::integer				as area_domain_category_superior
				from w1
				)
		,w3 as	(
				select
						id,
						target_variable,
						case when sub_population_category is null then 0 else sub_population_category end as sub_population_category,
						case when area_domain_category is null then 0 else area_domain_category end as area_domain_category
				from
						@extschema@.t_variable
				where
						target_variable = (select distinct target_variable from w2)
				)
		,w4 as	(
				select
						w2.*,
						w3.id as variable,
						w3_sup.id as variable_superior
				from
						w2
						
				inner join w3			on ((w2.sub_population_category = w3.sub_population_category) and (w2.area_domain_category = w3.area_domain_category))
				inner join w3 as w3_sup	on ((w2.sub_population_category_superior = w3_sup.sub_population_category) and (w2.area_domain_category_superior = w3.area_domain_category))
				)
		,w5 as	(
				select w4.variable, w4.variable_superior from w4 except
				select tvh.variable, tvh.variable_superior from @extschema@.t_variable_hierarchy as tvh
				)
		insert into @extschema@.t_variable_hierarchy(variable,variable_superior)
		select variable, variable_superior from w5 order by variable, variable_superior;
				
		_res := concat('The ',(select count(*) from @extschema@.t_variable_hierarchy where id > _max_id_tvh),' new rows were inserted into t_variable_hierarchy.');
	
		return _res;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_import_variable_hierarchy(json) IS
'The function solves ETL proces for t_variable_hierarchy table.';

grant execute on function @extschema@.fn_etl_import_variable_hierarchy(json) to public;
-- </function>



-- <function name="fn_etl_import_ldsity_values" schema="extschema" src="functions/extschema/etl/fn_etl_import_ldsity_values.sql">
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

-- Function: @extschema@.fn_etl_import_ldsity_values(json, double precision)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_import_ldsity_values(json, double precision) CASCADE;

create or replace function @extschema@.fn_etl_import_ldsity_values
(
	_ldsity_values json,
	_threshold double precision default 0.000001
)
returns text
as
$$
declare
		_max_id_ttd		integer;
		_max_id_tad		integer;
		_res_ttd		text;
		_res_tad		text;
		_res			text;
begin
		if _ldsity_values is null
		then
			raise exception 'Error 01: fn_etl_import_ldsity_values: Input argument _ldsity_values must not by NULL!';
		end if;
	
		_max_id_ttd := (select coalesce(max(id),0) from @extschema@.t_target_data);
		_max_id_tad := (select coalesce(max(id),0) from @extschema@.t_available_datasets);

		with
		w1 as	(
				select json_array_elements(_ldsity_values) as s
				)
		,w2 as	(
				select
						(s->>'target_variable')::integer			as target_variable,
						(s->>'plot')::integer						as plot,
						(s->>'value')::float						as value,
						(s->>'panel')::varchar						as panel,
						(s->>'reference_year_set')::varchar			as reference_year_set,
						(s->>'country')::varchar					as country,
						(s->>'sub_population_category')::integer	as sub_population_category,
						(s->>'area_domain_category')::integer		as area_domain_category	
				from w1
				)
		,w3 as	(
				select * from sdesign.t_panel where stratum in
				(select id from sdesign.t_stratum where strata_set in
				(select id from sdesign.t_strata_set where country = 
				(select id from sdesign.c_country where label = (select distinct w2.country from w2))))
				and panel in (select distinct w2.panel from w2)
				)
		,w4 as	(
				select * from sdesign.t_reference_year_set where id in
				(select reference_year_set from sdesign.cm_refyearset2panel_mapping where panel in
				(select id from w3)) and reference_year_set in (select distinct w2.reference_year_set from w2)
				)
		,w5 as	(
				select
						id,
						target_variable,
						case when sub_population_category is null then 0 else sub_population_category end as sub_population_category,
						case when area_domain_category is null then 0 else area_domain_category end as area_domain_category
				from
						@extschema@.t_variable	where target_variable = (select distinct w2.target_variable from w2)
				)			
		,w6 as	(
				select
						w2.*,
						w3.id as id_panel,
						w4.id as id_reference_year_set,
						w5.id as id_variable
				from
							w2
				inner join	w3 on w2.panel = w3.panel
				inner join	w4 on w2.reference_year_set = w4.reference_year_set
				inner join 	w5 on (w2.sub_population_category = w5.sub_population_category and w2.area_domain_category = w5.area_domain_category)
				)
		,w7 as	(		
				select distinct target_variable, plot, value, id_reference_year_set, id_variable from w6
				)
		,w8 as	(
				select distinct id_panel as panel, id_reference_year_set as reference_year_set, id_variable as variable from w6
				except
				select panel, reference_year_set, variable from @extschema@.t_available_datasets
				)
		,w9 as	(
				insert into @extschema@.t_available_datasets(panel,reference_year_set,variable)
				select panel, reference_year_set, variable from w8
				order by panel, reference_year_set, variable
				)
		,w_ttd as	(
					select
							ttd.id,
							ttd.plot,
							ttd.value,
							ttd.reference_year_set,
							ttd.variable,
							coalesce(w7.plot,ttd.plot) as plot_upr,
							coalesce(w7.id_reference_year_set,ttd.reference_year_set) as reference_year_set_upr,
							coalesce(w7.id_variable,ttd.variable) as variable_upr,
							case
								when ttd.value is     null and w7.value is not null then w7.value
								when ttd.value is not null and ttd.value is distinct from 0.0 and w7.value is null then 0.0
								when ttd.value is not null and ttd.value = 0.0 and w7.value is null then null::double precision
								else w7.value
							end
								as value_upr,
							case
								when ttd.value is     null and w7.value is not null then false
								when ttd.value is not null and ttd.value is distinct from 0.0 and w7.value is null then false
								when ttd.value is not null and ttd.value = 0.0 and w7.value is null then null::boolean									
								else
									case
										when ttd.value = 0.0 and w7.value = 0.0 then true
										when ttd.value = 0.0 and w7.value is distinct from 0.0
												then
													case
														when (abs(1 - (ttd.value / w7.value)) * 100.0) <= _threshold then true
														else false
													end
										when ttd.value is distinct from 0.0 and w7.value = 0.0
												then
													case
														when (abs(1 - (w7.value / ttd.value)) * 100.0) <= _threshold then true
														else false
													end
										else
											case
												when (abs(1 - (ttd.value / w7.value)) * 100.0) <= _threshold then true
												else false
											end
									end									
							end
								as value_identic				
					from
						(
						select * from @extschema@.t_target_data where variable in
						(select id from @extschema@.t_variable where target_variable =
						(select distinct w2.target_variable from w2))
						and reference_year_set in (select w4.id from w4)
						and plot in (select distinct w7.plot from w7)
						and is_latest = true
						) as ttd
					full outer join w7
							on (ttd.plot = w7.plot and ttd.reference_year_set = w7.id_reference_year_set and ttd.variable = w7.id_variable)
					)
		,w_update as	(
						update @extschema@.t_target_data set is_latest = false where id in
						(select id from w_ttd where value_identic = false and id is not null)
						returning t_target_data.plot, t_target_data.reference_year_set, t_target_data.variable
						)
		insert into @extschema@.t_target_data(plot,value,reference_year_set,variable,value_inserted,is_latest)
		select
				w_ttd.plot_upr as plot,
				w_ttd.value_upr as value,
				w_ttd.reference_year_set_upr as reference_year_set,
				w_ttd.variable_upr as variable,
				now() as value_inserted,
				true as is_latest
		from
				w_ttd
		where
				w_ttd.value_identic = false
		order
				by w_ttd.plot_upr, w_ttd.reference_year_set_upr, w_ttd.variable_upr;
			
	_res_ttd := concat('The ',(select count(*) from @extschema@.t_target_data where id > _max_id_ttd),' new local densities were inserted for ',(select count(t.plot) from (select distinct plot from @extschema@.t_target_data where id > _max_id_ttd) as t),' plots.');
	_res_tad := concat('The ',(select count(*) from @extschema@.t_available_datasets where id > _max_id_tad),' new rows were inserted into t_available_datasets.');
			
	_res := _res_ttd || ' ' || _res_tad;

	return _res;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_import_ldsity_values(json, double precision) IS
'The function for the specified list of input arguments inserts data into the t_available_datasets table and inserts data into the t_target_data table (aggregated local density at the plot level).';

grant execute on function @extschema@.fn_etl_import_ldsity_values(json, double precision) to public;
-- </function>



-- <function name="fn_etl_get_topics" schema="extschema" src="functions/extschema/etl/fn_etl_get_topics.sql">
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

-- Function: @extschema@.fn_etl_get_topics()

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_get_topics() CASCADE;

create or replace function @extschema@.fn_etl_get_topics()
returns table
(
	id				integer,
	label			character varying(200),
	description		text,
	label_en		character varying(200),
	description_en	text
)
as
$$
begin
	return query
	select t.id, t.label, t.description, t.label_en, t.description_en
	from @extschema@.c_topic as t;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_get_topics() is
'Function returns records from c_topic table.';

grant execute on function @extschema@.fn_etl_get_topics() to public;
-- </function>



-- <function name="fn_etl_save_topic" schema="extschema" src="functions/extschema/etl/fn_etl_save_topic.sql">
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

-- Function: @extschema@.fn_etl_save_topic(varchar, text, varchar, text, integer)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_save_topic(varchar, text, varchar, text, integer) CASCADE;

create or replace function @extschema@.fn_etl_save_topic
(
	_label				varchar(200),
	_description		text,
	_label_en			varchar(200) default null::varchar,
	_description_en		text default null::text,
	_id					integer default null::integer
)
returns integer
as
$$
begin
	if _label is null or _description is null
	then
		raise exception 'Error 01: fn_etl_save_topic: Mandatory input of label or description is null (%, %).', _label, _description;
	end if; 

	if _id is null
	then
		insert into @extschema@.c_topic(label, description, label_en, description_en)
		select _label, _description, _label_en, _description_en
		returning id
		into _id;
	else
		update @extschema@.c_topic
		set
			label = _label,
			description = _description,
			label_en = _label_en,
			description_en = _description_en
		where
			@extschema@.id = _id;
	end if;

	return _id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_save_topic(varchar, text, varchar, text, integer) is
'Function inserts a record into table c_topic based on given parameters.';

grant execute on function @extschema@.fn_etl_save_topic(varchar, text, varchar, text, integer) to public;
-- </function>



-- <function name="fn_etl_get_target_varible2topic" schema="extschema" src="functions/extschema/etl/fn_etl_get_target_varible2topic.sql">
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

-- Function: @extschema@.fn_etl_get_target_varible2topic(integer)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_get_target_varible2topic(integer) CASCADE;

create or replace function @extschema@.fn_etl_get_target_varible2topic
(
	_target_variable	integer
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
begin
		if _target_variable is null
		then
			raise exception 'Error 01: fn_etl_get_target_varible2topic: Input argument _target_variable must not be null!';
		end if;
	
		return query
		select id, label, description, label_en, description_en
		from @extschema@.c_topic where id in
		(select topic from @extschema@.cm_tvariable2topic
		where target_variable = _target_variable)
		order by label;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_get_target_varible2topic(integer) is
'Function returns list of topics for input target variable.';

grant execute on function @extschema@.fn_etl_get_target_varible2topic(integer) to public;
-- </function>



-- <function name="fn_etl_save_target_varible2topic" schema="extschema" src="functions/extschema/etl/fn_etl_save_target_varible2topic.sql">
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

-- Function: @extschema@.fn_etl_save_target_varible2topic(integer, integer)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_save_target_varible2topic(integer, integer) CASCADE;

create or replace function @extschema@.fn_etl_save_target_varible2topic
(
	_target_variable	integer,
	_topic				integer
)
returns integer
as
$$
declare
		_id	integer
begin
		if _target_variable is null
		then
			raise exception 'Error 01: fn_etl_save_target_varible2topic: Input argument _target_variable must not be null!';
		end if;

		if _topic is null
		then
			raise exception 'Error 02: fn_etl_save_target_varible2topic: Input argument _topic must not be null!';
		end if;
	
		insert into @extschema@.cm_tvariable2topic(target_variable,topic)
		select _target_variable, _topic
		returning id
		into _id;
	
		return _id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_save_target_varible2topic(integer, integer) is
'Function saves new mapping between target variable and topic.';

grant execute on function @extschema@.fn_etl_save_target_varible2topic(integer, integer) to public;
-- </function>


-----------------------------------------------------------------------
-- odladeni regresnich testu po odstraneni sloupcu state_or_change
-- a etl_join_id z tabulky c_target_variable, tyto dve promenne byly
-- presunuty do sloupce metadata, jde o datovy typ JSON
-----------------------------------------------------------------------
-- <function name="fn_get_panels_in_estimation_cells" schema="extschema" src="functions/extschema/configuration/fn_get_panels_in_estimation_cells.sql">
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

-- Function: @extschema@.fn_get_panels_in_estimation_cells(integer, regclass)

--DROP FUNCTION @extschema@.fn_get_panels_in_estimation_cells(integer,date,date,character varying,integer,integer);

CREATE OR REPLACE FUNCTION @extschema@.fn_get_panels_in_estimation_cells(_estimation_cells integer[], _estimate_date_begin date, _estimate_date_end date, _target_variable integer)
RETURNS TABLE (
stratum 			integer,
stratum_label 			varchar(20),
panel 				integer,
panel_label			varchar(20),
panel_subset			integer,
reference_year_set 		integer,
reference_year_set_label 	varchar(20),
reference_date_begin 		date,
reference_date_end 		date,
reference_year_set_fit 		boolean,
portion_of_panel_inside		double precision,
portion_of_period_covered	double precision,
total 				integer,
is_max				boolean
)
AS
$function$
DECLARE
_change_variable 	boolean;
_estimation_cell	integer;
_cell_area_m2		double precision;
_stratas_all		integer[];
_stratas		integer[];
_sum_stratas_m2		double precision;
_result_test		boolean;

BEGIN
/*
_change_variable := (
		SELECT		CASE WHEN t3.id = 2 THEN true ELSE false END
		FROM 		@extschema@.t_variable AS t1
		LEFT JOIN 	@extschema@.c_target_variable AS t2 ON t1.target_variable = t2.id
		LEFT JOIN	@extschema@.c_state_or_change AS t3 ON t2.state_or_change = t3.id
		WHERE t1.id = $5
		);
*/
	
-- panels order
--IF _panels IS NOT NULL THEN _panels := (SELECT array_agg(panel ORDER BY panel) FROM unnest(_panels) AS t(panel));
--END IF;

FOREACH _estimation_cell IN ARRAY _estimation_cells
LOOP

	-- cell data
	WITH w_cell AS (
		-- cell geometry can be divided into smaller blocks, thats why sum() 
		SELECT estimation_cell, sum(st_area(geom)) AS area_m2
		FROM @extschema@.f_a_cell
		WHERE estimation_cell = _estimation_cell
		GROUP BY estimation_cell
	)
	SELECT	area_m2
	FROM w_cell
	INTO _cell_area_m2;

	-- stratas in cell
	WITH w_stratas AS (
		SELECT t1.stratum, t1.area_m2
		FROM @extschema@.t_stratum_in_estimation_cell AS t1
		WHERE estimation_cell = _estimation_cell
	)
	SELECT	array_agg(t1.stratum), sum(t1.area_m2)
	FROM w_stratas AS t1
	INTO _stratas, _sum_stratas_m2;

	IF _sum_stratas_m2 IS NULL
	THEN
		RAISE EXCEPTION 'Estimation cell is not covered by any stratum (estimation_cell = %).', _estimation_cell;
	END IF;

	-- test on cell coverage
	-- two decimal places considered when comparing the final product of division with 1
	_result_test := (SELECT CASE WHEN round(_sum_stratas_m2::numeric/_cell_area_m2::numeric, 2) = 1 THEN true ELSE false END);
	
	IF _result_test = false
	THEN
		RAISE WARNING 'The intersection of stratas and cell (% ha) is less than area of whole estimation cell (% ha).', 
				round(_sum_stratas_m2::numeric/10000.0,1), round(_cell_area_m2::numeric/10000.0,1);
	END IF;

	_stratas_all := _stratas_all || _stratas;

END LOOP;

-- return the list of panels for given target variable
-- if the reference time period is met then it is stated in column reference_year_set_fit
RETURN QUERY
WITH w_data AS (
	SELECT
		t1.id AS stratum,
		t1.stratum AS stratum_label, 
		t2.panel, 
		t2.panel_label,
		t2.panel_subset,
		t2.reference_year_set,
		t2.reference_year_set_label,
		t2.reference_date_begin,
		t2.reference_date_end,
		t2.reference_year_set_fit,
		t2.estimate_range,
		t2.reference_range,
		t2.intersection_range,

		-- find out what portion of panel is inside the estimate range
		CASE WHEN isempty(intersection_range) = false
		THEN
			EXTRACT(DAYS FROM (upper(intersection_range) - lower(intersection_range))) / -- interval of intersection
			EXTRACT(DAYS FROM (upper(reference_range) - lower(reference_range))) -- interval of reference period

		ELSE
			0 -- 0 percent of panel inside the period
		END AS portion_of_panel_inside,

		-- find out what portion of estimation period is covered by panel
		CASE WHEN isempty(intersection_range) = false
		THEN
			EXTRACT(DAYS FROM (upper(intersection_range) - lower(intersection_range))) / -- interval of intersection
			EXTRACT(DAYS FROM (upper(estimate_range) - lower(estimate_range))) -- interval of estimation period
		ELSE 0 -- 0 percent covered by panel
		END AS portion_of_period_covered,
		t2.total
	FROM
		(SELECT t1.id, t1.stratum FROM sdesign.t_stratum AS t1 WHERE array[id] <@ _stratas_all) AS t1
	-- could be inner join, every stratum has to have at least one panel
	-- but in case of not available target variable, stratum would disappear from the list
	LEFT JOIN
		(SELECT
			t2.stratum,
			t2.id AS panel,
			t2.panel AS panel_label,
			t2.plot_count AS total,
			t2.panel_subset,
			t4.id AS reference_year_set,
			t4.reference_year_set AS reference_year_set_label,
			t4.reference_date_begin,
			t4.reference_date_end,
			-- test if reference_year_set fits the parameteres given
			CASE
			WHEN 	t4.reference_date_begin >= $2 AND
				t4.reference_date_end <= $3 
			THEN true
			ELSE false
			END AS reference_year_set_fit,

			-- range of estimation period
			tsrange(_estimate_date_begin,_estimate_date_end) AS estimate_range,
			-- range of reference period
			tsrange(t4.reference_date_begin,t4.reference_date_end) AS reference_range,

			-- intersection of dates
			tsrange(t4.reference_date_begin,t4.reference_date_end) * 
			tsrange(_estimate_date_begin,_estimate_date_end) AS intersection_range

		FROM
			sdesign.t_panel AS t2
		-- inner join, assuming every panel has SOME reference_year_set mapping
		INNER JOIN
			sdesign.cm_refyearset2panel_mapping AS t3
		ON
			t2.id = t3.panel
		-- again inner join, I am curious, what other reference year sets are possible in case the required dates does not fit (but target variable available)
		INNER JOIN
			sdesign.t_reference_year_set AS t4
		ON
			t3.reference_year_set = t4.id
		-- inner join, target variable must fit
		INNER JOIN
			@extschema@.t_available_datasets AS t5
		ON
			t2.id = t5.panel AND
			t4.id = t5.reference_year_set AND
			t5.variable = $4 
		) AS t2
	ON
		t1.id = t2.stratum

), w_max AS (
	SELECT 
		t1.stratum, t1.stratum_label, t1.panel, t1.panel_label, t1.panel_subset,
		t1.reference_year_set, t1.reference_year_set_label, t1.reference_date_begin, t1.reference_date_end, t1.reference_year_set_fit, 
		t1.portion_of_panel_inside, t1.portion_of_period_covered,
		t1.total,
		-- maximum number of plots for a group of panels with the same reference_year_set 
		-- and within belonging to the required reference period
		max(t1.total) OVER(PARTITION BY t1.stratum, t1.reference_year_set, t1.reference_year_set_fit) AS max_total
	FROM w_data AS t1
)
SELECT
	t1.stratum, t1.stratum_label, t1.panel, t1.panel_label, t1.panel_subset,
	t1.reference_year_set, t1.reference_year_set_label, t1.reference_date_begin, t1.reference_date_end, t1.reference_year_set_fit, 
	t1.portion_of_panel_inside, t1.portion_of_period_covered, t1.total,
	CASE WHEN t1.total = t1.max_total THEN true ELSE false END AS is_max
FROM
	w_max AS t1;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION @extschema@.fn_get_panels_in_estimation_cells(integer[], date, date, integer) IS 'Function returns list of stratas and panels in the estimation cell. For each panel there is an indicator (reference_year_set_fit) if the panel lies within estimation period and indicator max which tells if the panel is the one with the maximum possible plots.';
-- </function>



-- <function name="fn_1p_est_configuration" schema="extschema" src="functions/extschema/configuration/fn_1p_est_configuration.sql">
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

-- Function: @extschema@.fn_1p_est_configuration(integer, integer, integer, varchar, integer)

--DROP FUNCTION @extschema@.fn_1p_est_configuration(integer, integer, integer, character varying, integer);

CREATE OR REPLACE FUNCTION @extschema@.fn_1p_est_configuration(
		_panel_refyearset_group integer, 
		_estimation_cell integer, _estimation_period integer, 
		_note varchar, _variable integer)
RETURNS integer
AS
$function$
DECLARE
_total_estimate_conf		integer;
_stratas_wp			integer[];
_target_label			varchar;
_cell				varchar;
_change_variable		boolean;
BEGIN

	_target_label := (
			SELECT		replace(
						replace(
							concat(coalesce(((t2.metadata->'cs')->'indicator')->>'label'::varchar,'x'), ',', coalesce(t3.label,'x'), ',', coalesce(t4.label,'x'), ',', coalesce(t5.label,'x')),
						'x,',''),
					',x','') AS label
			FROM		@extschema@.t_variable AS t1
			LEFT JOIN 	@extschema@.c_target_variable AS t2 ON t1.target_variable = t2.id
			LEFT JOIN	@extschema@.c_sub_population_category AS t3 ON t1.sub_population_category = t3.id
			LEFT JOIN	@extschema@.c_area_domain_category AS t4 ON t1.area_domain_category = t4.id
			LEFT JOIN	@extschema@.c_auxiliary_variable_category AS t5 ON t1.auxiliary_variable_category = t5.id
			WHERE
				t1.id = _variable
			);

	/*
	_change_variable := (
			SELECT		CASE WHEN t3.id = 2 THEN true ELSE false END
			FROM 		@extschema@.t_variable AS t1
			LEFT JOIN 	@extschema@.c_target_variable AS t2 ON t1.target_variable = t2.id
			LEFT JOIN	@extschema@.c_state_or_change AS t3 ON t2.state_or_change = t3.id
			WHERE t1.id = _variable
			);
	*/
		

	_cell := (SELECT label FROM @extschema@.c_estimation_cell WHERE id = _estimation_cell);

	-- reset sequence (usually when previous atempt to configure fails, the sequence remains shifted)
	PERFORM setval('@extschema@.t_total_estimate_conf_id_seq', (SELECT coalesce(max(id),0)+1 FROM @extschema@.t_total_estimate_conf), FALSE);

	-- insert into table t_total_estimate_conf
	INSERT INTO @extschema@.t_total_estimate_conf (estimation_cell, estimation_period, total_estimate_conf, 
							variable, phase_estimate_type, aux_conf, panel_refyearset_group)
	VALUES
		(_estimation_cell, _estimation_period, concat('1p;T=',_target_label,';Cell=',_cell,_note), _variable, 1, NULL, _panel_refyearset_group)
	RETURNING id
	INTO _total_estimate_conf;

	-- insert into table t_estimate_conf
	INSERT INTO @extschema@.t_estimate_conf (estimate_type, total_estimate_conf, denominator)
	SELECT 1, _total_estimate_conf, NULL;

	RETURN _total_estimate_conf;
END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION @extschema@.fn_1p_est_configuration(integer,integer,integer,varchar,integer) IS 'Function makes the estimate configuration present in the database - provides inserts into the all necessary tables.';
-- </function>



-- <function name="fn_2p_est_configuration" schema="extschema" src="functions/extschema/configuration/fn_2p_est_configuration.sql">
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

-- Function: @extschema@.fn_2p_est_configuration(integer, regclass)

--DROP FUNCTION @extschema@.fn_2p_est_configuration(integer,integer,character varying,integer,integer,boolean);

CREATE OR REPLACE FUNCTION @extschema@.fn_2p_est_configuration(_estimation_cell integer, _estimation_period integer, _note varchar, _target_variable integer, _aux_conf integer, _force_synthetic boolean default False)
RETURNS integer
AS
$function$
DECLARE
_total_estimate_conf		integer;
_estimate_date_begin		date;
_estimate_date_end		date;
_stratas			integer[];
_stratas_wp			integer[];
_panels				integer[];
_refyearsets			integer[];
_panels_aux			integer[];
_param_area			integer;
_param_area_code		varchar;
_target_label			varchar;
_model				integer;
_cell				varchar;
_panel_refyearset_group		integer;
BEGIN

-- test for existing g_betas
-- otherwise the configuration cannot be done (sometimes the g_betas cannot be computed)
-- so this prevents to configure non-computable estimates

IF (SELECT count(*) FROM @extschema@.t_g_beta WHERE aux_conf = $5) = 0
THEN
	RAISE EXCEPTION 'G-betas for required aux_conf (%) are not available (cell=%, period=%). The computation of it was not run or is not able to compute (mostly the problem of matrix inversion).', _aux_conf, _estimation_cell, _estimation_period;
END IF;

SELECT estimate_date_begin, estimate_date_end
FROM @extschema@.c_estimation_period
WHERE id = _estimation_period
INTO _estimate_date_begin, _estimate_date_end;

IF _estimate_date_begin IS NULL OR _estimate_date_end IS NULL
THEN
	RAISE EXCEPTION 'At leats one of the estimate period dates (%, %) is NULL!', _estimate_date_begin, _estimate_date_end;
END IF;


-- create the label of estimate
_target_label := (
		SELECT		replace(
					replace(
						concat(coalesce(((t2.metadata->'cs')->'indicator')->>'label'::varchar,'x'), ',', coalesce(t3.label,'x'), ',', coalesce(t4.label,'x'), ',', coalesce(t5.label,'x')),
					'x,',''),
			       	',x','') AS label
		FROM		@extschema@.t_variable AS t1
		LEFT JOIN 	@extschema@.c_target_variable AS t2 ON t1.target_variable = t2.id
		LEFT JOIN	@extschema@.c_sub_population_category AS t3 ON t1.sub_population_category = t3.id
		LEFT JOIN	@extschema@.c_area_domain_category AS t4 ON t1.area_domain_category = t4.id
		LEFT JOIN	@extschema@.c_auxiliary_variable_category AS t5 ON t1.auxiliary_variable_category = t5.id
		WHERE
			t1.id = _target_variable
		);

_param_area := (SELECT param_area FROM @extschema@.t_aux_conf WHERE id = $5);
_model := (SELECT model FROM @extschema@.t_aux_conf WHERE id = $5);
_param_area_code := (SELECT param_area_code FROM @extschema@.f_a_param_area WHERE gid = _param_area);
_cell := (SELECT label FROM @extschema@.c_estimation_cell WHERE id = $1);

-- reset sequence (usually when previous atempt to configure fails, the sequence remains shifted)
PERFORM setval('@extschema@.t_total_estimate_conf_id_seq', (SELECT coalesce(max(id),0)+1 FROM @extschema@.t_total_estimate_conf), FALSE);

	-- test on param_area_coverage
		SELECT
			array_agg(t1.id ORDER BY t1.id)
		FROM
			sdesign.t_stratum AS t1
		INNER JOIN
			@extschema@.f_a_param_area AS t2
		ON
			-- buffered stratum?
			-- no, if only buffer of the stratum would intersect the cell, 
			-- no consequences on estimate would be introduced, the buffer is in general used only for the edge effect compensation (the compensated area is within non-buffered stratum)
			ST_Intersects(t1.geom, t2.geom) AND NOT ST_Touches(t1.geom, t2.geom)
		WHERE
			t2.gid = _param_area
		INTO _stratas;

		IF _stratas IS NULL
		THEN
			RAISE EXCEPTION 'The specified cell is not intersected by any stratum. Choose another estimation cell.';
		END IF;

	-- existing panels configured in panel2aux_conf
		SELECT
			array_agg(t1.panel ORDER BY t1.panel)
		FROM
			@extschema@.t_panel_refyearset_group AS t1
		INNER JOIN
			@extschema@.t_aux_conf AS t2
		ON	t1.panel_refyearset_group = t2.panel_refyearset_group
		WHERE
			t2.id = _aux_conf
		INTO _panels_aux;

	-- check of panel2total_2ndph
	-- and addition of panels from param_area - is the target variable available not only in cell?

		WITH w_data AS MATERIALIZED (
			SELECT
				t1.id AS stratum, t2.id AS panel, t9.id AS reference_year_set, t2.plot_count AS total
			FROM
				sdesign.t_stratum AS t1
			INNER JOIN
				sdesign.t_panel AS t2
			ON
				t1.id = t2.stratum
			INNER JOIN
				sdesign.cm_refyearset2panel_mapping AS t8
			ON
				t2.id = t8.panel --AND
				--t8.id = t9.reference_year_set
			INNER JOIN
				sdesign.t_reference_year_set AS t9
			ON
				t8.reference_year_set = t9.id
			INNER JOIN
				@extschema@.t_available_datasets AS t6
			ON
				t2.id = t6.panel AND
				t9.id = t6.reference_year_set
			INNER JOIN
				@extschema@.t_variable AS t7
			ON
				t6.variable = t7.id
			WHERE
				array[t1.id] <@ _stratas AND
				t7.id = _target_variable AND 
				(t9.reference_date_begin >= _estimate_date_begin AND
				t9.reference_date_end <= _estimate_date_end)
			GROUP BY
				t1.id, t2.id, t9.id
		)
		SELECT
			array_agg(DISTINCT stratum ORDER BY stratum) AS stratas,
			array_agg(panel ORDER BY panel) AS panels,
			array_agg(reference_year_set ORDER BY panel) AS refyearsets
		FROM
			(SELECT
				stratum, panel, reference_year_set,
				total,
				max(total) OVER(PARTITION BY stratum, panel, reference_year_set) AS max_total
			FROM
				w_data
			) AS t1
		WHERE
			-- pick up the most dense panel with target variable
			total = max_total
		INTO _stratas_wp, _panels, _refyearsets;

		IF _panels != _panels_aux OR _panels IS NULL
		THEN
			RAISE EXCEPTION 'Not all panels coming from g_beta have available target variable! aux_conf: %, panels: %, panels_aux: %',
			_aux_conf, _panels, _panels_aux;
		END IF;

		_panel_refyearset_group := (SELECT @extschema@.fn_get_panel_refyearset_group(_panels, _refyearsets));

		IF _panel_refyearset_group IS NULL
		THEN
			_panel_refyearset_group := (SELECT @extschema@.fn_save_panel_refyearset_group(_panels, _refyearsets));
		END IF;

-- insert into table t_total_estimate_conf
INSERT INTO @extschema@.t_total_estimate_conf (estimation_cell, estimation_period, total_estimate_conf, variable, phase_estimate_type, force_synthetic, aux_conf, panel_refyearset_group)
VALUES
	($1, $2, concat('2p;T=',_target_label,';C=',_cell,';PA=',_param_area_code, ';m=',_model,_note), $4, 2, $6, $5, _panel_refyearset_group)
ON CONFLICT (estimation_cell, estimation_period, variable, phase_estimate_type, coalesce(force_synthetic,false), coalesce(aux_conf,0), panel_refyearset_group)
DO NOTHING
RETURNING id
INTO _total_estimate_conf;

IF _total_estimate_conf IS NOT NULL
THEN
	-- insert into table t_estimate_conf
	INSERT INTO @extschema@.t_estimate_conf (estimate_type, total_estimate_conf, denominator)
	SELECT 1, _total_estimate_conf, NULL;

	IF	(
			SELECT
				array_agg(t_variable.id ORDER BY t_variable.id)
			FROM @extschema@.t_aux_total
			INNER JOIN @extschema@.t_variable 		ON (t_aux_total.variable = t_variable.id)
			INNER JOIN @extschema@.c_estimation_cell 	ON (t_aux_total.estimation_cell = c_estimation_cell.id)
			INNER JOIN @extschema@.t_model_variables 	ON t_model_variables.variable = t_variable.id
			INNER JOIN @extschema@.t_model 			ON t_model.id = t_model_variables.model
			INNER JOIN @extschema@.t_aux_conf 		ON t_aux_conf.model = t_model_variables.model
			WHERE 	c_estimation_cell.id = $1 AND
				t_aux_conf.id = $5 AND
				t_aux_total.is_latest

		)
		!= (
			SELECT
				array_agg(t_model_variables.variable order by variable)
			FROM @extschema@.t_aux_conf
			INNER JOIN @extschema@.t_model ON t_model.id = t_aux_conf.model
			INNER JOIN @extschema@.t_model_variables ON t_model_variables.model = t_model.id
			WHERE t_aux_conf.id = $5
		)
	THEN
		RAISE EXCEPTION 'fn_2p_est_configuration: t_aux_total not found! (total_estimate_conf: %)', _total_estimate_conf;
	END IF;
ELSE
	RAISE NOTICE 'Required configuration already exists!';
END IF;


RETURN _total_estimate_conf;


END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

--COMMENT ON FUNCTION @extschema@.fn_2p_est_configuration() IS '.';
-- </function>
-----------------------------------------------------------------------
-----------------------------------------------------------------------

/*
v_conf_overview => (((c_target_variable.metadata->'cs')->'indicator')->>'label'::varchar) as target_variable_label
fn_get_panels_in_estimation_cells => zakomentovani ziskani promenne _change_variable
fn_1p_est_configuration => zakomentovani ziskani promenne _change_variable + ziskani labelu indicatoru z JSONu
fn_2p_est_configuration => ziskani labelu indicatoru z JSONu
fst_data => insert do nfiesta_test.c_target_variable(metadata) => JSON struktura cs a en !!!
fst_2p_data => (((c_target_variable.metadata->'cs')->'indicator')->>'label'::varchar) as target_variable_label
*/