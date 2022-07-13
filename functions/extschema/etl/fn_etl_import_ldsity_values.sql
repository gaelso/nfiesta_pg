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
		_max_id_ttd						integer;
		_max_id_tad						integer;
		_target_variable				integer;
		_country						varchar;
		_panels							varchar[];
		_reference_year_sets			varchar[];
		_array_target_variable			integer[];
		_array_sub_population_category	integer[];
		_array_area_domain_category		integer[];
		_array_panel					varchar[];
		_array_reference_year_set		varchar[];
		_check_cmrys2pm					integer;
		_array_cmrys2pm					integer[];
		_res_ttd						text;
		_res_tad						text;
		_res							text;
begin
		if _ldsity_values is null
		then
			raise exception 'Error 01: fn_etl_import_ldsity_values: Input argument _ldsity_values must not by NULL!';
		end if;
	
		_max_id_ttd := (select coalesce(max(id),0) from @extschema@.t_target_data);
		_max_id_tad := (select coalesce(max(id),0) from @extschema@.t_available_datasets);

		-- check target variable --
		with
		w1 as	(select json_array_elements(_ldsity_values) as s)
		,w2 as	(select	(s->>'target_variable')::integer as target_variable	from w1)
		select distinct w2.target_variable from w2
		into _target_variable;

		if (select count(ctv.*) is distinct from 1 from @extschema@.c_target_variable as ctv where ctv.id = _target_variable)
		then
			raise exception 'Error 02: fn_etl_import_ldsity_values: Input JSON element "target_variable = %" is not present in table c_target_variable!',_target_variable;
		end if;

		-- check country --
		with
		w1 as	(select json_array_elements(_ldsity_values) as s)
		,w2 as	(select	(s->>'country')::varchar as country	from w1)
		select distinct w2.country from w2
		into _country;

		if (select count(cc.*) is distinct from 1 from sdesign.c_country as cc where cc.label = _country)
		then
			raise exception 'Error 03: fn_etl_import_ldsity_values: Input JSON element "country = %" is not present in table sdesign.c_country!',_country;
		end if;

		-- check panels --
		with
		w1 as	(select json_array_elements(_ldsity_values) as s)
		,w2 as	(select	(s->>'panel')::varchar as panel	from w1)
		,w3 as	(select distinct w2.panel from w2)
		select array_agg(w3.panel order by w3.panel) from w3
		into _panels;

		for i in 1..array_length(_panels,1)
		loop
			if	(
				select count(tp.*) is distinct from 1 from sdesign.t_panel as tp where tp.stratum in
				(select ts.id from sdesign.t_stratum as ts where ts.strata_set in
				(select tss.id from sdesign.t_strata_set as tss where tss.country = 
				(select cc.id from sdesign.c_country as cc where cc.label = _country)))
				and tp.panel = _panels[i]
				)
			then
				raise exception 'Error 04: fn_etl_import_ldsity_values: Some of input JSON element "panel = %" is not present in table sdesign.t_panel for input JSON element "country = %"!',_panel[i], _country;
			end if;		
		end loop;

		-- check reference year sets --
		with
		w1 as	(select json_array_elements(_ldsity_values) as s)
		,w2 as	(select	(s->>'reference_year_set')::varchar as reference_year_set from w1)
		,w3 as	(select distinct w2.reference_year_set from w2)
		select array_agg(w3.reference_year_set order by w3.reference_year_set) from w3
		into _reference_year_sets;

		for i in 1..array_length(_reference_year_sets,1)
		loop
			if	(
				select count(trys.*) is distinct from 1 from sdesign.t_reference_year_set as trys where trys.id in
				(select cmr.reference_year_set from sdesign.cm_refyearset2panel_mapping as cmr where cmr.panel in
				(select tp.id from sdesign.t_panel as tp where tp.stratum in
				(select ts.id from sdesign.t_stratum as ts where ts.strata_set in
				(select tss.id from sdesign.t_strata_set as tss where tss.country = 
				(select cc.id from sdesign.c_country as cc where cc.label = _country)))))
				and trys.reference_year_set = _reference_year_sets[i]
				)
			then
				raise exception 'Error 05: fn_etl_import_ldsity_values: Some of input JSON element "reference_year_set = %" is not present in table sdesign.t_reference_year_set for input JSON element "country = %"!',_reference_year_sets[i], _country;
			end if;		
		end loop;

		-- check combinations of target_variable, sub_population_category and area_domain_category
		with
		w1 as	(
				select json_array_elements(_ldsity_values) as s
				)
		,w2 as	(
				select
						(s->>'target_variable')::integer			as target_variable,
						(s->>'sub_population_category')::integer	as sub_population_category,
						(s->>'area_domain_category')::integer		as area_domain_category	
				from w1
				)
		,w3 as	(select distinct target_variable, sub_population_category, area_domain_category from w2)
		select
				array_agg(w3.target_variable order by w3.sub_population_category, w3.area_domain_category) as target_variable,
				array_agg(w3.sub_population_category order by w3.sub_population_category, w3.area_domain_category) as sub_population_category,
				array_agg(w3.area_domain_category order by w3.sub_population_category, w3.area_domain_category) as area_domain_category
		from
				w3
		into
				_array_target_variable,
				_array_sub_population_category,
				_array_area_domain_category;

		for i in 1..array_length(_array_sub_population_category,1)
		loop
			if	(
				with
				w1 as	(
						select
								id,
								target_variable,
								case when sub_population_category is null then 0 else sub_population_category end as sub_population_category,
								case when area_domain_category is null then 0 else area_domain_category end as area_domain_category
						from
								@extschema@.t_variable where target_variable = _array_target_variable[i]
						)
				select count(w1.*) is distinct from 1 from w1
				where w1.sub_population_category = _array_sub_population_category[i]
				and w1.area_domain_category = _array_area_domain_category[i]
				)
			then
				raise exception 'Error 06: fn_etl_import_ldsity_values: Some of input combination JSON elements "target_variable = %", "sub_population_category = %" and "area_domain_category = %" is not present in table t_variable!',_array_target_variable[i], _array_sub_population_category[i], _array_area_domain_category[i];
			end if;
		end loop;

		-- check combinations of panel and reference year set
		with
		w1 as	(
				select json_array_elements(_ldsity_values) as s
				)
		,w2 as	(
				select
						(s->>'panel')::varchar				as panel,
						(s->>'reference_year_set')::varchar	as reference_year_set
				from w1
				)
		,w3 as	(select distinct panel, reference_year_set from w2)
		select
				array_agg(w3.panel order by w3.panel, w3.reference_year_set) as panel,
				array_agg(w3.reference_year_set order by w3.panel, w3.reference_year_set) as reference_year_set
		from
				w3
		into
				_array_panel,
				_array_reference_year_set;

		for i in 1..array_length(_array_panel,1)
		loop
			select cmrys.id from sdesign.cm_refyearset2panel_mapping as cmrys
			where cmrys.panel =	(
							select tp.id from sdesign.t_panel as tp where tp.stratum in
							(select ts.id from sdesign.t_stratum as ts where ts.strata_set in
							(select tss.id from sdesign.t_strata_set as tss where tss.country = 
							(select cc.id from sdesign.c_country as cc where cc.label = _country)))
							and tp.panel = _array_panel[i]
							)
			and cmrys.reference_year_set =	(
											select trys.id from sdesign.t_reference_year_set as trys where trys.id in
											(select cmr.reference_year_set from sdesign.cm_refyearset2panel_mapping as cmr where cmr.panel in
											(select tp.id from sdesign.t_panel as tp where tp.stratum in
											(select ts.id from sdesign.t_stratum as ts where ts.strata_set in
											(select tss.id from sdesign.t_strata_set as tss where tss.country = 
											(select cc.id from sdesign.c_country as cc where cc.label = _country)))))
											and trys.reference_year_set = _array_reference_year_set[i]
											)
			into _check_cmrys2pm;

			if _check_cmrys2pm is null
			then
				raise exception 'Error 07: fn_etl_import_ldsity_values: Some of input combination JSON elements "panel = %" and "reference_year_set = %" is not present in table sdesign.cm_refyearset2panel_mapping!',_array_panel[i], _array_reference_year_set[i];
			end if;

			if i = 1
			then
				_array_cmrys2pm := array[_check_cmrys2pm];
			else
				_array_cmrys2pm := _array_cmrys2pm || array[_check_cmrys2pm];
			end if;
		end loop;

		-- RES QUERY --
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
				select
						a.id,
						b.id as id_panel,
						b.panel as panel_label,
						c.id as id_reference_year_set,
						c.reference_year_set as reference_year_set_label
				from
							(select cmr2pm.* from sdesign.cm_refyearset2panel_mapping as cmr2pm where cmr2pm.id in (select unnest(_array_cmrys2pm))) as a
				inner join	sdesign.t_panel as b on a.panel = b.id
				inner join	sdesign.t_reference_year_set as c on a.reference_year_set = c.id
				)
		,w4 as	(
				select
						id,
						target_variable,
						case when sub_population_category is null then 0 else sub_population_category end as sub_population_category,
						case when area_domain_category is null then 0 else area_domain_category end as area_domain_category
				from
						@extschema@.t_variable where target_variable = (select distinct w2.target_variable from w2)
				)	
		,w5 as	(
				select
						w2.*,
						w3.id_panel,
						w3.id_reference_year_set,
						w4.id as id_variable
				from
							w2
				inner join	w3 on (w2.panel = w3.panel_label and w2.reference_year_set = w3.reference_year_set_label)
				inner join 	w4 on (w2.sub_population_category = w4.sub_population_category and w2.area_domain_category = w4.area_domain_category)
				)
		,w6 as	(		
				select distinct target_variable, plot, value, id_reference_year_set, id_variable from w5
				)				
		,w7 as	(
				select distinct id_panel as panel, id_reference_year_set as reference_year_set, id_variable as variable from w5
				except
				select panel, reference_year_set, variable from @extschema@.t_available_datasets
				)
		,w8 as	(
				insert into @extschema@.t_available_datasets(panel,reference_year_set,variable)
				select panel, reference_year_set, variable from w7
				order by panel, reference_year_set, variable
				)
		,w_ttd as	(
					select
							ttd.id,
							ttd.plot,
							ttd.value,
							ttd.reference_year_set,
							ttd.variable,
							coalesce(w6.plot,ttd.plot) as plot_upr,
							coalesce(w6.id_reference_year_set,ttd.reference_year_set) as reference_year_set_upr,
							coalesce(w6.id_variable,ttd.variable) as variable_upr,
							case
								when ttd.value is     null and w6.value is not null then w6.value
								when ttd.value is not null and ttd.value is distinct from 0.0 and w6.value is null then 0.0
								when ttd.value is not null and ttd.value = 0.0 and w6.value is null then null::double precision
								else w6.value
							end
								as value_upr,
							case
								when ttd.value is     null and w6.value is not null then false
								when ttd.value is not null and ttd.value is distinct from 0.0 and w6.value is null then false
								when ttd.value is not null and ttd.value = 0.0 and w6.value is null then null::boolean									
								else
									case
										when ttd.value = 0.0 and w6.value = 0.0 then true
										when ttd.value = 0.0 and w6.value is distinct from 0.0
												then
													case
														when (abs(1 - (ttd.value / w6.value)) * 100.0) <= _threshold then true
														else false
													end
										when ttd.value is distinct from 0.0 and w6.value = 0.0
												then
													case
														when (abs(1 - (w6.value / ttd.value)) * 100.0) <= _threshold then true
														else false
													end
										else
											case
												when (abs(1 - (ttd.value / w6.value)) * 100.0) <= _threshold then true
												else false
											end
									end									
							end
								as value_identic				
					from
						(
						select * from @extschema@.t_target_data
						where variable in	(
											select id from @extschema@.t_variable where target_variable = (select distinct w2.target_variable from w2)
											)
						and reference_year_set in (select w3.id_reference_year_set from w3)
						and plot in (select distinct w6.plot from w6)
						and is_latest = true
						) as ttd
					full outer join w6
							on (ttd.plot = w6.plot and ttd.reference_year_set = w6.id_reference_year_set and ttd.variable = w6.id_variable)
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