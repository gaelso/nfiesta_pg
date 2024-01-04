--
-- Copyright 2017, 2023 ÚHÚL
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


-- <function name="fn_etl_check_area_domains4etl" schema="extschema" src="functions/extschema/etl/fn_etl_check_area_domains4etl.sql">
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

-- Function: @extschema@.fn_etl_check_area_domains4etl(integer, integer[], varchar, character varying, integer[])

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_check_area_domains4etl(integer, integer[], varchar, character varying, integer[]) CASCADE;

create or replace function @extschema@.fn_etl_check_area_domains4etl
(
	_id					integer,													-- ordering ID from source DB
	_area_domain		integer[],													-- array of area domains for set count of elements
	_label_en			varchar,													-- label of area domains for check
	_national_language	character varying(2) default 'en'::character varying(2),	-- for result ordering column	
	_etl_id				integer[] default null::integer[]							-- etl ids of area domains that had been etl-ed yet
)
returns table
(
	id				integer,
	etl_id			integer,
	label			character varying,
	description		text,
	label_en		character varying,
	description_en	text,
	atomic			boolean,
	check_label_en	boolean
)
as
$$
declare
		_check_count			integer;
		_set_ordering_column	text;
begin
		if _id is null
		then
			raise exception 'Error 01: fn_etl_check_area_domains4etl: Input argument _id must not be NULL!';
		end if; 
	
		if _area_domain is null
		then
			raise exception 'Error 02: fn_etl_check_area_domains4etl: Input argument _area_domain must not be NULL!';
		end if;
	
		if _label_en is null
		then
			raise exception 'Error 03: fn_etl_check_area_domains4etl: Input argument _label_en must not be NULL!';
		end if;

		if _national_language is null
		then
			raise exception 'Error 04: fn_etl_check_area_domains4etl: Input argument _national_language must not be NULL!';
		end if;
		---------------------------------------------------
		with
		w1 as	(
				select cad.* from @extschema@.c_area_domain as cad
				where cad.id not in (select unnest(_etl_id))
				and array_length(string_to_array(cad.label_en,';'),1) = array_length(_area_domain,1)
				)
		,w2 as	(
				select
						w1.*,
						@extschema@.fn_etl_array_compare
							(
							string_to_array(replace(lower(w1.label_en),' ',''),';'),
							string_to_array(replace(lower(_label_en),' ',''),';')					
							) as check
				from w1
				)
		select count(w2.*) from w2 where w2.check = true
		into _check_count;
		---------------------------------------------------
		if _check_count > 1
		then
			raise exception 'Error 05: fn_etl_check_area_domains4etl: For input argument _label_en exist more than one record in c_area_domain table!';
		end if;
		---------------------------------------------------
		if _national_language = 'en'
		then
			_set_ordering_column := 'w2.label_en';		
		else
			_set_ordering_column := 'w2.label';
		end if;
		---------------------------------------------------
		return query execute
		'
		with
		w1 as	(
				select cad.* from @extschema@.c_area_domain as cad
				where cad.id not in (select unnest($4))
				and array_length(string_to_array(cad.label_en,'';''),1) = array_length($2,1)
				)
		,w2 as	(
				select
						w1.*,
						@extschema@.fn_etl_array_compare
							(
							string_to_array(replace(lower(w1.label_en),'' '',''''),'';''),
							string_to_array(replace(lower($3),'' '',''''),'';'')					
							) as check
				from w1
				)
		select
				$1 as id,
				w2.id as etl_id,
				w2.label,
				w2.description,
				w2.label_en,
				w2.description_en,
				w2.atomic,
				w2.check
		from
				w2 order by '|| _set_ordering_column ||'
		'
		using _id, _area_domain, _label_en, _etl_id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_check_area_domains4etl(integer, integer[], varchar, character varying, integer[]) is
'The function returns one record of area domain if input label of area domain was paired in target DB or the function returns record(s) of area domains that are possible to pair in target DB.';

grant execute on function @extschema@.fn_etl_check_area_domains4etl(integer, integer[], varchar, character varying, integer[]) to public;
-- </function>



-- <function name="fn_etl_check_sub_populations4etl" schema="extschema" src="functions/extschema/etl/fn_etl_check_sub_populations4etl.sql">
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

-- Function: @extschema@.fn_etl_check_sub_populations4etl(integer, integer[], varchar, character varying, integer[])

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_check_sub_populations4etl(integer, integer[], varchar, character varying, integer[]) CASCADE;

create or replace function @extschema@.fn_etl_check_sub_populations4etl
(
	_id					integer,													-- ordering ID from source DB
	_sub_population		integer[],													-- array of sub populations for set count of elements
	_label_en			varchar,													-- label of sub populations for check
	_national_language	character varying(2) default 'en'::character varying(2),	-- for result ordering column	
	_etl_id				integer[] default null::integer[]							-- etl ids of sub populations that had been etl-ed yet
)
returns table
(
	id				integer,
	etl_id			integer,
	label			character varying,
	description		text,
	label_en		character varying,
	description_en	text,
	atomic			boolean,
	check_label_en	boolean
)
as
$$
declare
		_check_count			integer;
		_set_ordering_column	text;
begin
		if _id is null
		then
			raise exception 'Error 01: fn_etl_check_sub_populations4etl: Input argument _id must not be NULL!';
		end if; 
	
		if _sub_population is null
		then
			raise exception 'Error 02: fn_etl_check_sub_populations4etl: Input argument _sub_population must not be NULL!';
		end if;
	
		if _label_en is null
		then
			raise exception 'Error 03: fn_etl_check_sub_populations4etl: Input argument _label_en must not be NULL!';
		end if;

		if _national_language is null
		then
			raise exception 'Error 04: fn_etl_check_sub_populations4etl: Input argument _national_language must not be NULL!';
		end if;
		---------------------------------------------------
		with
		w1 as	(
				select csp.* from @extschema@.c_sub_population as csp
				where csp.id not in (select unnest(_etl_id))
				and array_length(string_to_array(csp.label_en,';'),1) = array_length(_sub_population,1)
				)
		,w2 as	(
				select
						w1.*,
						@extschema@.fn_etl_array_compare
							(
							string_to_array(replace(lower(w1.label_en),' ',''),';'),
							string_to_array(replace(lower(_label_en),' ',''),';')					
							) as check
				from w1
				)
		select count(w2.*) from w2 where w2.check = true
		into _check_count;
		---------------------------------------------------
		if _check_count > 1
		then
			raise exception 'Error 05: fn_etl_check_sub_populations4etl: For input argument _label_en exist more than one record in c_sub_population table!';
		end if;
		---------------------------------------------------
		if _national_language = 'en'
		then
			_set_ordering_column := 'w2.label_en';		
		else
			_set_ordering_column := 'w2.label';
		end if;
		---------------------------------------------------
		return query execute
		'
		with
		w1 as	(
				select csp.* from @extschema@.c_sub_population as csp
				where csp.id not in (select unnest($4))
				and array_length(string_to_array(csp.label_en,'';''),1) = array_length($2,1)
				)
		,w2 as	(
				select
						w1.*,
						@extschema@.fn_etl_array_compare
							(
							string_to_array(replace(lower(w1.label_en),'' '',''''),'';''),
							string_to_array(replace(lower($3),'' '',''''),'';'')					
							) as check
				from w1
				)
		select
				$1 as id,
				w2.id as etl_id,
				w2.label,
				w2.description,
				w2.label_en,
				w2.description_en,
				w2.atomic,
				w2.check
		from
				w2 order by '|| _set_ordering_column ||'
		'
		using _id, _sub_population, _label_en, _etl_id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_check_sub_populations4etl(integer, integer[], varchar, character varying, integer[]) is
'The function returns one record of sub population if input label of sub population was paired in target DB or the function returns record(s) of sub populations that are possible to pair in target DB.';

grant execute on function @extschema@.fn_etl_check_sub_populations4etl(integer, integer[], varchar, character varying, integer[]) to public;
-- </function>



-- <function name="fn_etl_check_area_domains4etl_json" schema="extschema" src="functions/extschema/etl/fn_etl_check_area_domains4etl_json.sql">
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

-- Function: @extschema@.fn_etl_check_area_domains4etl_json(json, integer[])

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_check_area_domains4etl_json(json, integer[]) CASCADE;

create or replace function @extschema@.fn_etl_check_area_domains4etl_json
(
	_area_domains		json,
	_etl_id				integer[] default null::integer[]
)
returns integer[]
as
$$
declare
		_array_id				integer[];
		_area_domain_i			integer[];
		_label_en_i				varchar;
		_count_of_area_domains	integer;
		_res					integer[];
begin
		if _area_domains is null
		then
			raise exception 'Error 01: fn_etl_check_area_domains4etl_json: Input argument _area_domains must not be NULL!';
		end if;
	
	
		with
		w1 as	(
				select _area_domains as res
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
					select _area_domains as res
					)
			,w2 as	(
					select json_array_elements(w1.res) as res from w1
					)
			,w3 as	(
					select
							(res->>'id')::integer as id,
							replace(replace((res->>'area_domain')::varchar,'[',''),']','') as area_domain,
							(res->>'label_en')::varchar as label_en
					from
							w2
					)
			,w4 as	(
					select
							w3.id,
							(string_to_array(w3.area_domain,','))::integer[] as area_domain,
							w3.label_en
					from
							w3
					)
			select
					w4.area_domain,
					w4.label_en
			from
					w4 where w4.id = _array_id[i]
			into
					_area_domain_i,
					_label_en_i;
						
			select count(*) from @extschema@.fn_etl_check_area_domains4etl
				(
				_array_id[i],
				_area_domain_i,
				_label_en_i,
				'en'::varchar,
				_etl_id
				)
			into _count_of_area_domains;
				
			if _count_of_area_domains = 0 -- input area_domain not exists in target DB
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

comment on function @extschema@.fn_etl_check_area_domains4etl_json(json, integer[]) is
'The function returns one record of area domain if input label of area domain was paired in target DB or the function returns record(s) of area domains that are possible to pair in target DB. Output is in JSON format.';

grant execute on function @extschema@.fn_etl_check_area_domains4etl_json(json, integer[]) to public;
-- </function>



-- <function name="fn_etl_check_sub_populations4etl_json" schema="extschema" src="functions/extschema/etl/fn_etl_check_sub_populations4etl_json.sql">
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
-- </function>



-- <function name="fn_etl_check_area_domain_categories4etl" schema="extschema" src="functions/extschema/etl/fn_etl_check_area_domain_categories4etl.sql">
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

-- Function: @extschema@.fn_etl_check_area_domain_categories4etl(integer, json)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_check_area_domain_categories4etl(integer, json) CASCADE;

create or replace function @extschema@.fn_etl_check_area_domain_categories4etl
(
	_area_domain			integer,
	_area_domain_category	json
)
returns table
(
	id						integer,
	area_domain_category	integer[],
	etl_id					integer,
	label					character varying,
	description				text,
	label_en				character varying,
	description_en			text,
	check_label_en			boolean
)
as
$$
declare
		_check_count_categories				integer;
		_check_count_elements				integer;
		_check_count_categories_distinct	integer;
		_check_count_label_en_distinct		integer;
begin	
		if _area_domain is null
		then
			raise exception 'Error 01: fn_etl_check_area_domain_categories4etl: Input argument _area_domain must not be NULL!';
		end if;
	
		if _area_domain_category is null
		then
			raise exception 'Error 02: fn_etl_check_area_domain_categories4etl: Input argument _area_domain_category must not be NULL!';
		end if;
		---------------------------------------------------
		select count(cadc.*) from @extschema@.c_area_domain_category as cadc
		where cadc.area_domain = _area_domain
		into _check_count_categories;
		---------------------------------------------------
		with
		w1 as	(
				select _area_domain_category as res
				)
		,w2 as	(
				select json_array_elements(w1.res) from w1
				)
		select count(w2.*) from w2
		into _check_count_elements;
		---------------------------------------------------
		if _check_count_categories is distinct from _check_count_elements
		then
			raise exception 'Error 03: fn_etl_check_area_domain_categories4etl: Count elements in input argument _area_domain_category is not equal count of categories of input area domain [ID = %] in target c_area_domain_category table!',_area_domain;
		end if;
		---------------------------------------------------
		select count(t.*) from
		(select distinct cadc.label_en from @extschema@.c_area_domain_category as cadc
		where cadc.area_domain = _area_domain) as t
		into _check_count_categories_distinct;
		---------------------------------------------------
		if _check_count_categories is distinct from _check_count_categories_distinct
		then
			raise exception 'Error 04: fn_etl_check_area_domain_categories4etl: English label of categories of input area domain [ID = %] in target c_area_domain_category table is not unique!',_area_domain;
		end if;
		---------------------------------------------------
		with
		w1 as	(
				select _area_domain_category as res
				)
		,w2 as	(
				select json_array_elements(w1.res) as res from w1
				)
		,w3 as	(
				select (res->>'label_en')::varchar as label_en from	w2
				)
		select count(t.*) from
		(select distinct w3.label_en from w3) as t
		into _check_count_label_en_distinct;
		---------------------------------------------------
		if _check_count_elements is distinct from _check_count_label_en_distinct
		then
			raise exception 'Error 05: fn_etl_check_area_domain_categories4etl: English label of categories of input argument _area_domain_category = % is not unique!',_area_domain_category;
		end if;	
		--------------------------------------------------	
		return query
		with
		w1a as	(
				select _area_domain_category as res
				)
		,w2a as	(
				select json_array_elements(w1a.res) as res from w1a
				)
		,w3a as	(
				select
						(res->>'id')::integer as id_ordering_source,
						replace(replace((res->>'area_domain_category')::varchar,'[',''),']','') as area_domain_category_source,
						(res->>'label_en')::varchar as label_en_source
				from
						w2a
				)
		,w4a as	(
				select
						w3a.id_ordering_source,
						(string_to_array(w3a.area_domain_category_source,','))::integer[] as area_domain_category_source,
						w3a.label_en_source,
						string_to_array(replace(lower(w3a.label_en_source),' ',''),';') as label_en_source4compare
				from
						w3a
				)
		---------------------
		,w1b as	(
				select
						cadc.id as etl_id,
						cadc.area_domain,
						cadc.label as label_target,
						cadc.description as description_target,
						cadc.label_en as label_en_target,
						cadc.description_en as description_en_target,
						string_to_array(replace(lower(cadc.label_en),' ',''),';') as label_en_target4compare
				from
						@extschema@.c_area_domain_category as cadc
				where
						cadc.area_domain = _area_domain
				)
		---------------------
		,w1 as 	(
				select w1b.*, w4a.* from w1b cross join w4a
				)
		,w2 as	(
				select w1.*, true as check_label_en from w1
				where @extschema@.fn_etl_array_compare(w1.label_en_source4compare,w1.label_en_target4compare)
				)
		,w3 as	(
				select
						w2.id_ordering_source,
						w2.area_domain_category_source,
						w2.etl_id,
						w2.label_target as label,
						w2.description_target as description,
						w2.label_en_target as label_en,
						w2.description_en_target as description_en,
						w2.check_label_en
				from
						w2
				)
		,w4 as	(
				select
						w4a.id_ordering_source as id,
						w4a.area_domain_category_source as area_domain_category,
						w3.etl_id,
						w3.label,
						w3.description,
						w3.label_en,
						w3.description_en,
						w3.check_label_en
				from
						w4a left join w3
				on
						w4a.id_ordering_source = w3.id_ordering_source
				and		w4a.area_domain_category_source = w3.area_domain_category_source
				)
		select w4.* from w4 order by w4.id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_check_area_domain_categories4etl(integer, json) is
'The function returns records of area domain categories for given input area domain with inforamtion if input label of area domain category was paired in target DB or not.';

grant execute on function @extschema@.fn_etl_check_area_domain_categories4etl(integer, json) to public;
-- </function>



-- <function name="fn_etl_check_sub_population_categories4etl" schema="extschema" src="functions/extschema/etl/fn_etl_check_sub_population_categories4etl.sql">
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

-- Function: @extschema@.fn_etl_check_sub_population_categories4etl(integer, json)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_check_sub_population_categories4etl(integer, json) CASCADE;

create or replace function @extschema@.fn_etl_check_sub_population_categories4etl
(
	_sub_population				integer,
	_sub_population_category	json
)
returns table
(
	id						integer,
	sub_population_category	integer[],
	etl_id					integer,
	label					character varying,
	description				text,
	label_en				character varying,
	description_en			text,
	check_label_en			boolean
)
as
$$
declare
		_check_count_categories				integer;
		_check_count_elements				integer;
		_check_count_categories_distinct	integer;
		_check_count_label_en_distinct		integer;
begin	
		if _sub_population is null
		then
			raise exception 'Error 01: fn_etl_check_sub_population_categories4etl: Input argument _sub_population must not be NULL!';
		end if;
	
		if _sub_population_category is null
		then
			raise exception 'Error 02: fn_etl_check_sub_population_categories4etl: Input argument _sub_population_category must not be NULL!';
		end if;
		---------------------------------------------------
		select count(cspc.*) from @extschema@.c_sub_population_category as cspc
		where cspc.sub_population = _sub_population
		into _check_count_categories;
		---------------------------------------------------
		with
		w1 as	(
				select _sub_population_category as res
				)
		,w2 as	(
				select json_array_elements(w1.res) from w1
				)
		select count(w2.*) from w2
		into _check_count_elements;
		---------------------------------------------------
		if _check_count_categories is distinct from _check_count_elements
		then
			raise exception 'Error 03: fn_etl_check_sub_population_categories4etl: Count elements in input argument _sub_population_category is not equal count of categories of input sub population [ID = %] in target c_sub_population_category table!',_sub_population;
		end if;
		---------------------------------------------------
		select count(t.*) from
		(select distinct cspc.label_en from @extschema@.c_sub_population_category as cspc
		where cspc.sub_population = _sub_population) as t
		into _check_count_categories_distinct;
		---------------------------------------------------
		if _check_count_categories is distinct from _check_count_categories_distinct
		then
			raise exception 'Error 04: fn_etl_check_sub_population_categories4etl: English label of categories of input sub population [ID = %] in target c_sub_population_category table is not unique!',_sub_population;
		end if;
		---------------------------------------------------
		with
		w1 as	(
				select _sub_population_category as res
				)
		,w2 as	(
				select json_array_elements(w1.res) as res from w1
				)
		,w3 as	(
				select (res->>'label_en')::varchar as label_en from	w2
				)
		select count(t.*) from
		(select distinct w3.label_en from w3) as t
		into _check_count_label_en_distinct;
		---------------------------------------------------
		if _check_count_elements is distinct from _check_count_label_en_distinct
		then
			raise exception 'Error 05: fn_etl_check_sub_population_categories4etl: English label of categories of input argument _sub_population_category = % is not unique!',_sub_population_category;
		end if;	
		--------------------------------------------------	
		return query
		with
		w1a as	(
				select _sub_population_category as res
				)
		,w2a as	(
				select json_array_elements(w1a.res) as res from w1a
				)
		,w3a as	(
				select
						(res->>'id')::integer as id_ordering_source,
						replace(replace((res->>'sub_population_category')::varchar,'[',''),']','') as sub_population_category_source,
						(res->>'label_en')::varchar as label_en_source
				from
						w2a
				)
		,w4a as	(
				select
						w3a.id_ordering_source,
						(string_to_array(w3a.sub_population_category_source,','))::integer[] as sub_population_category_source,
						w3a.label_en_source,
						string_to_array(replace(lower(w3a.label_en_source),' ',''),';') as label_en_source4compare
				from
						w3a
				)
		---------------------
		,w1b as	(
				select
						cspc.id as etl_id,
						cspc.sub_population,
						cspc.label as label_target,
						cspc.description as description_target,
						cspc.label_en as label_en_target,
						cspc.description_en as description_en_target,
						string_to_array(replace(lower(cspc.label_en),' ',''),';') as label_en_target4compare
				from
						@extschema@.c_sub_population_category as cspc
				where
						cspc.sub_population = _sub_population
				)
		---------------------
		,w1 as 	(
				select w1b.*, w4a.* from w1b cross join w4a
				)
		,w2 as	(
				select w1.*, true as check_label_en from w1
				where @extschema@.fn_etl_array_compare(w1.label_en_source4compare,w1.label_en_target4compare)
				)
		,w3 as	(
				select
						w2.id_ordering_source,
						w2.sub_population_category_source,
						w2.etl_id,
						w2.label_target as label,
						w2.description_target as description,
						w2.label_en_target as label_en,
						w2.description_en_target as description_en,
						w2.check_label_en
				from
						w2
				)
		,w4 as	(
				select
						w4a.id_ordering_source as id,
						w4a.sub_population_category_source as sub_population_category,
						w3.etl_id,
						w3.label,
						w3.description,
						w3.label_en,
						w3.description_en,
						w3.check_label_en
				from
						w4a left join w3
				on
						w4a.id_ordering_source = w3.id_ordering_source
				and		w4a.sub_population_category_source = w3.sub_population_category_source
				)
		select w4.* from w4 order by w4.id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_check_sub_population_categories4etl(integer, json) is
'The function returns records of sub population categories for given input sub population with inforamtion if input label of sub population category was paired in target DB or not.';

grant execute on function @extschema@.fn_etl_check_sub_population_categories4etl(integer, json) to public;
-- </function>



-- <function name="fn_etl_get_area_domain_categories4roller" schema="extschema" src="functions/extschema/etl/fn_etl_get_area_domain_categories4roller.sql">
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

-- Function: @extschema@.fn_etl_get_area_domain_categories4roller(integer, integer, character varying, integer[])

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_get_area_domain_categories4roller(integer, integer, character varying, integer[]) CASCADE;

create or replace function @extschema@.fn_etl_get_area_domain_categories4roller
(
	_id_ordering			integer,
	_area_domain			integer,
	_national_language		character varying(2) default 'en'::character varying(2),
	_etl_id					integer[] default null::integer[]
)
returns table
(
	id						integer,
	etl_id					integer,
	label					character varying,
	description				text,
	label_en				character varying,
	description_en			text
)
as
$$
declare
		_set_ordering_column				text;
begin	
		if _id_ordering is null
		then
			raise exception 'Error 01: fn_etl_get_area_domain_categories4roller: Input argument _id_ordering must not be NULL!';
		end if;
	
		if _area_domain is null
		then
			raise exception 'Error 02: fn_etl_get_area_domain_categories4roller: Input argument _area_domain must not be NULL!';
		end if;
	
		if _national_language is null
		then
			raise exception 'Error 03: fn_etl_get_area_domain_categories4roller: Input argument _national_language must not be NULL!';
		end if;
		---------------------------------------------------
		if _national_language = 'en'
		then
			_set_ordering_column := 'w1.label_en';
		else
			_set_ordering_column := 'w1.label';
		end if;
		---------------------------------------------------
		return query execute
		'
		with
		w1 as	(
				select cadc.* from @extschema@.c_area_domain_category cadc
				where cadc.area_domain = $1
				and cadc.id not in (select unnest($2))
				)
		select
				$3 as id,
				w1.id as etl_id,
				w1.label,
				w1.description,
				w1.label_en,
				w1.description_en
		from
				w1 order by '||_set_ordering_column ||'
		'
		using _area_domain, _etl_id, _id_ordering;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_get_area_domain_categories4roller(integer, integer, character varying, integer[]) is
'The function returns records of area domain categories for given area domain into roller.';

grant execute on function @extschema@.fn_etl_get_area_domain_categories4roller(integer, integer, character varying, integer[]) to public;
-- </function>



-- <function name="fn_etl_get_sub_population_categories4roller" schema="extschema" src="functions/extschema/etl/fn_etl_get_sub_population_categories4roller.sql">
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

-- Function: @extschema@.fn_etl_get_sub_population_categories4roller(integer, integer, character varying, integer[])

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_get_sub_population_categories4roller(integer, integer, character varying, integer[]) CASCADE;

create or replace function @extschema@.fn_etl_get_sub_population_categories4roller
(
	_id_ordering			integer,
	_sub_population			integer,
	_national_language		character varying(2) default 'en'::character varying(2),
	_etl_id					integer[] default null::integer[]
)
returns table
(
	id						integer,
	etl_id					integer,
	label					character varying,
	description				text,
	label_en				character varying,
	description_en			text
)
as
$$
declare
		_set_ordering_column				text;
begin	
		if _id_ordering is null
		then
			raise exception 'Error 01: fn_etl_get_sub_population_categories4roller: Input argument _id_ordering must not be NULL!';
		end if;
	
		if _sub_population is null
		then
			raise exception 'Error 02: fn_etl_get_sub_population_categories4roller: Input argument _sub_population must not be NULL!';
		end if;
	
		if _national_language is null
		then
			raise exception 'Error 03: fn_etl_get_sub_population_categories4roller: Input argument _national_language must not be NULL!';
		end if;
		---------------------------------------------------
		if _national_language = 'en'
		then
			_set_ordering_column := 'w1.label_en';
		else
			_set_ordering_column := 'w1.label';
		end if;
		---------------------------------------------------
		return query execute
		'
		with
		w1 as	(
				select cspc.* from @extschema@.c_sub_population_category as cspc
				where cspc.sub_population = $1
				and cspc.id not in (select unnest($2))
				)
		select
				$3 as id,
				w1.id as etl_id,
				w1.label,
				w1.description,
				w1.label_en,
				w1.description_en
		from
				w1 order by '||_set_ordering_column ||'
		'
		using _sub_population, _etl_id, _id_ordering;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_get_sub_population_categories4roller(integer, integer, character varying, integer[]) is
'The function returns records of sub population categories for given sub population into roller.';

grant execute on function @extschema@.fn_etl_get_sub_population_categories4roller(integer, integer, character varying, integer[]) to public;
-- </function>



-- <function name="fn_etl_get_topics4target_variable" schema="extschema" src="functions/extschema/etl/fn_etl_get_topics4target_variable.sql">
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

-- Function: @extschema@.fn_etl_get_topics4target_variable(integer, character varying, boolean)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_get_topics4target_variable(integer, character varying, boolean) CASCADE;

create or replace function @extschema@.fn_etl_get_topics4target_variable
(
	_target_variable	integer,
	_national_language	character varying(2) default 'en'::character varying,
	_linked				boolean default null::boolean
)
returns table
(
	id				integer,
	label			varchar,
	description		text,
	label_en		varchar,
	description_en	text,
	linked			boolean
)
as
$$
declare
		_set_ordering_column	text;
		_cond					text;
begin
		if _target_variable is null
		then
			raise exception 'Error 01: fn_etl_get_topics4target_variable: Input argument _target_variable must not be null!';
		end if;
	
		if _national_language is null
		then
			raise exception 'Error 01: fn_etl_get_topics4target_variable: Input argument _national_language must not be null!';
		end if;	
		---------------------------------------------------
		if _national_language = 'en'
		then
			_set_ordering_column := 'w3.label_en';
		else
			_set_ordering_column := 'w3.label';
		end if;
		---------------------------------------------------
		if _linked is null
		then
			_cond := 'TRUE';
		else
			if _linked = true
			then
				_cond := 'w3.linked = true';
			else
				_cond := 'w3.linked = false';
			end if;
		end if;
		---------------------------------------------------	
		return query execute
		'
		with
		w1 as	(
				select ct.id, ct.label, ct.description, ct.label_en, ct.description_en
				from @extschema@.c_topic as ct
				)
		,w2 as	(
				select distinct topic from @extschema@.cm_tvariable2topic
				where target_variable = $1
				)
		,w3 as	(
				select
						w1.id,
						w1.label,
						w1.description,
						w1.label_en,
						w1.description_en,
						case when w2.topic is null then false else true end as linked
				from
						w1 left join w2 on w1.id = w2.topic
				)
		select
				w3.* from w3
		where
				'|| _cond ||'
		order
				by '|| _set_ordering_column ||'
		'
		using _target_variable;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_get_topics4target_variable(integer, character varying, boolean) is
'The function returns all topics and information whitch topic is the given target variable linked.';

grant execute on function @extschema@.fn_etl_get_topics4target_variable(integer, character varying, boolean) to public;
-- </function>

