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
						(s->>'target_variable')::integer			as target_variable,
						(s->>'sub_population_category')::integer	as sub_population_category,
						(s->>'area_domain_category')::integer		as area_domain_category
				from w1
				)
		,w3 as	(
				select
						w2.target_variable,
						case when w2.sub_population_category = 0 then null::integer else w2.sub_population_category end as sub_population_category,
						case when w2.area_domain_category = 0 then null::integer else w2.area_domain_category end as area_domain_category,
						null::integer as auxiliary_variable_category
				from
						w2
				)
		,w4 as	(
				select
						target_variable,
						sub_population_category,
						area_domain_category ,
						null::integer as auxiliary_variable_category
				from
						@extschema@.t_variable where target_variable = (select distinct target_variable from w2)
				)
		,w5 as	(
				select w3.target_variable, w3.sub_population_category, w3.area_domain_category, w3.auxiliary_variable_category from w3 except
				select w4.target_variable, w4.sub_population_category, w4.area_domain_category, w4.auxiliary_variable_category from w4
				)
		insert into @extschema@.t_variable(target_variable, sub_population_category, area_domain_category, auxiliary_variable_category)
		select
				target_variable,
				sub_population_category,
				area_domain_category,
				auxiliary_variable_category
		from w5
		order by target_variable, sub_population_category, area_domain_category, auxiliary_variable_category;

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
						(s->>'target_variable')::integer					as target_variable,
						(s->>'sub_population_category')::integer			as sub_population_category,
						(s->>'area_domain_category')::integer				as area_domain_category,
						(s->>'sub_population_category_superior')::integer	as sub_population_category_superior,
						(s->>'area_domain_category_superior')::integer		as area_domain_category_superior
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
				inner join w3 as w3_sup	on ((w2.sub_population_category_superior = w3_sup.sub_population_category) and (w2.area_domain_category_superior = w3_sup.area_domain_category))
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



-- <function name="fn_etl_get_target_variable2topic" schema="extschema" src="functions/extschema/etl/fn_etl_get_target_variable2topic.sql">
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

-- Function: @extschema@.fn_etl_get_target_variable2topic(integer)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_get_target_variable2topic(integer) CASCADE;

create or replace function @extschema@.fn_etl_get_target_variable2topic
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
			raise exception 'Error 01: fn_etl_get_target_variable2topic: Input argument _target_variable must not be null!';
		end if;
	
		return query
		select t.id, t.label, t.description, t.label_en, t.description_en
		from @extschema@.c_topic as t where t.id in
		(select topic from @extschema@.cm_tvariable2topic
		where target_variable = _target_variable)
		order by label;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_get_target_variable2topic(integer) is
'Function returns list of topics for input target variable.';

grant execute on function @extschema@.fn_etl_get_target_variable2topic(integer) to public;
-- </function>



-- <function name="fn_etl_save_target_variable2topic" schema="extschema" src="functions/extschema/etl/fn_etl_save_target_variable2topic.sql">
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

-- Function: @extschema@.fn_etl_save_target_variable2topic(integer, integer)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_save_target_variable2topic(integer, integer) CASCADE;

create or replace function @extschema@.fn_etl_save_target_variable2topic
(
	_target_variable	integer,
	_topic				integer
)
returns integer
as
$$
declare
		_id	integer;
begin
		if _target_variable is null
		then
			raise exception 'Error 01: fn_etl_save_target_variable2topic: Input argument _target_variable must not be null!';
		end if;

		if _topic is null
		then
			raise exception 'Error 02: fn_etl_save_target_variable2topic: Input argument _topic must not be null!';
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

comment on function @extschema@.fn_etl_save_target_variable2topic(integer, integer) is
'Function saves new mapping between target variable and topic.';

grant execute on function @extschema@.fn_etl_save_target_variable2topic(integer, integer) to public;
-- </function>