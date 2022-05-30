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