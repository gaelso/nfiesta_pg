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
		        select w11.id, w11.label, w11.description, w11.label_en, w11.description_en, w11.atomic from w11;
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