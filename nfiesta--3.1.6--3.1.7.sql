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


---------------------------------------------------------------------------------------------------
-- c_area_domain and c_sub_population => add column atomic boolean
---------------------------------------------------------------------------------------------------
ALTER TABLE @extschema@.c_area_domain ADD COLUMN atomic boolean;
COMMENT ON COLUMN @extschema@.c_area_domain.atomic IS 'Indenticator if given area domain is (true) or not (false) atomic category.';

ALTER TABLE @extschema@.c_sub_population ADD COLUMN atomic boolean;
COMMENT ON COLUMN @extschema@.c_sub_population.atomic IS 'Indenticator if given area domain is (true) or not (false) atomic category.';
---------------------------------------------------------------------------------------------------



DROP FUNCTION IF EXISTS @extschema@.fn_etl_import_area_domain(integer, varchar, text, varchar, text) CASCADE;
DROP FUNCTION IF EXISTS @extschema@.fn_etl_import_sub_population(integer, varchar, text, varchar, text) CASCADE;
DROP FUNCTION IF EXISTS @extschema@.fn_etl_get_area_domains(integer, integer[]) CASCADE;
DROP FUNCTION IF EXISTS @extschema@.fn_etl_get_sub_populations(integer, integer[]) CASCADE;
DROP FUNCTION IF EXISTS @extschema@.fn_etl_check_area_domain(integer, varchar) CASCADE;
DROP FUNCTION IF EXISTS @extschema@.fn_etl_check_sub_population(integer, varchar) CASCADE;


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

-- Function: @extschema@.fn_etl_import_area_domain(integer, varchar, text, varchar, text, boolean)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_import_area_domain(integer, varchar, text, varchar, text, boolean) CASCADE;

create or replace function @extschema@.fn_etl_import_area_domain
(
	_id					integer,
	_label				varchar,
	_description		text,
	_label_en			varchar,
	_description_en		text,
	_atomic				boolean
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
		raise exception 'Error 01: fn_etl_import_area_domain: Input argument _id must not be NULL!';
	end if;

	if _label is null
	then
		raise exception 'Error 02: fn_etl_import_area_domain: Input argument _label must not be NULL!';
	end if;

	if _description is null
	then
		raise exception 'Error 03: fn_etl_import_area_domain: Input argument _description must not be NULL!';
	end if; 

	if _label_en is null
	then
		raise exception 'Error 04: fn_etl_import_area_domain: Input argument _label_en must not be NULL!';
	end if;

	if _description_en is null
	then
		raise exception 'Error 05: fn_etl_import_area_domain: Input argument _description must not be NULL!';
	end if; 	

	if _atomic is null
	then
		raise exception 'Error 06: fn_etl_import_area_domain: Input argument _atomic must not be NULL!';
	end if; 		

	insert into @extschema@.c_area_domain(label, description, label_en, description_en, atomic)
	select _label, _description, _label_en, _description_en, _atomic
	returning c_area_domain.id
	into _etl_id;

	return query select _id, _etl_id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_import_area_domain(integer, varchar, text, varchar, text, boolean) is
'Function inserts a record into table c_area_domain based on given parameters.';

grant execute on function @extschema@.fn_etl_import_area_domain(integer, varchar, text, varchar, text, boolean) to public;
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

-- Function: @extschema@.fn_etl_import_sub_population(integer, varchar, text, varchar, text, boolean)

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_import_sub_population(integer, varchar, text, varchar, text, boolean) CASCADE;

create or replace function @extschema@.fn_etl_import_sub_population
(
	_id					integer,
	_label				varchar,
	_description		text,
	_label_en			varchar,
	_description_en		text,
	_atomic				boolean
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
		raise exception 'Error 01: fn_etl_import_sub_population: Input argument _id must not be NULL!';
	end if;

	if _label is null
	then
		raise exception 'Error 02: fn_etl_import_sub_population: Input argument _label must not be NULL!';
	end if;

	if _description is null
	then
		raise exception 'Error 03: fn_etl_import_sub_population: Input argument _description must not be NULL!';
	end if;

	if _label_en is null
	then
		raise exception 'Error 04: fn_etl_import_sub_population: Input argument _label_en must not be NULL!';
	end if;

	if _description_en is null
	then
		raise exception 'Error 05: fn_etl_import_sub_population: Input argument _description_en must not be NULL!';
	end if;

	if _atomic is null
	then
		raise exception 'Error 06: fn_etl_import_sub_population: Input argument _atomic must not be NULL!';
	end if;  	  

	insert into @extschema@.c_sub_population(label, description, label_en, description_en, atomic)
	select _label, _description, _label_en, _description_en, _atomic
	returning c_sub_population.id
	into _etl_id;

	return query select _id, _etl_id;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_import_sub_population(integer, varchar, text, varchar, text, boolean) is
'Function inserts a record into table c_sub_population based on given parameters.';

grant execute on function @extschema@.fn_etl_import_sub_population(integer, varchar, text, varchar, text, boolean) to public;
-- </function>



-- <function name="fn_etl_get_area_domains" schema="extschema" src="functions/extschema/etl/fn_etl_get_area_domains.sql">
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

-- Function: @extschema@.fn_etl_get_area_domains(integer, integer[])

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_get_area_domains(integer, integer[]) CASCADE;

create or replace function @extschema@.fn_etl_get_area_domains
(
	_id			integer,
	_etl_id		integer[] default null::integer[]
)
returns table
(
	id				integer,
	etl_id			integer,
	label			varchar,
	description		text,
	label_en		varchar,
	description_en	text,
	atomic			boolean
)
as
$$
declare
begin
		if _id is null
		then
			raise exception 'Error 01: fn_etl_get_area_domains: Input argument _id must not be null!';
		end if;

		if _etl_id is null
		then
			return query
			select
					_id as id,
					ad.id as etl_id,
					ad.label,
					ad.description,
					ad.label_en,
					ad.description_en,
					ad.atomic
			from
					@extschema@.c_area_domain as ad
			order
					by ad.id;
		else
			return query
			select
					_id as id,
					ad.id as etl_id,
					ad.label,
					ad.description,
					ad.label_en,
					ad.description_en,
					ad.atomic
			from
					@extschema@.c_area_domain as ad
			where
					ad.id not in (select unnest(_etl_id))
			order
					by ad.id;
		end if;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_get_area_domains(integer, integer[]) is
'Function returns all record from table c_area_domain.';

grant execute on function @extschema@.fn_etl_get_area_domains(integer, integer[]) to public;
-- </function>



-- <function name="fn_etl_get_sub_populations" schema="extschema" src="functions/extschema/etl/fn_etl_get_sub_populations.sql">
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

-- Function: @extschema@.fn_etl_get_sub_populations(integer, integer[])

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_get_sub_populations(integer, integer[]) CASCADE;

create or replace function @extschema@.fn_etl_get_sub_populations
(
	_id			integer,
	_etl_id		integer[] default null::integer[]
)
returns table
(
	id				integer,
	etl_id			integer,
	label			varchar,
	description		text,
	label_en		varchar,
	description_en	text,
	atomic			boolean
)
as
$$
declare
begin
		if _id is null
		then
			raise exception 'Error 01: fn_etl_get_sub_populations: Input argument _id must not be null!';
		end if;

		if _etl_id is null
		then
			return query
			select
					_id as id,
					sp.id as etl_id,
					sp.label,
					sp.description,
					sp.label_en,
					sp.description_en,
					sp.atomic
			from
					@extschema@.c_sub_population as sp
			order
					by sp.id;
		else
			return query
			select
					_id as id,
					sp.id as etl_id,
					sp.label,
					sp.description,
					sp.label_en,
					sp.description_en,
					sp.atomic
			from
					@extschema@.c_sub_population as sp
			where
					sp.id not in (select unnest(_etl_id))					
			order
					by sp.id;		
		end if;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_get_sub_populations(integer, integer[]) is
'Function returns all record from table c_sup_population.';

grant execute on function @extschema@.fn_etl_get_sub_populations(integer, integer[]) to public;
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
	_id			integer,
	_label_en	varchar
)
returns table
(
	id				integer,
	etl_id			integer,
	label			character varying,
	description		text,
	label_en		character varying,
	description_en	text,
	atomic			boolean
)
as
$$
declare
		_res_etl_id				integer;
		_res_label				character varying;
		_res_description		text;
		_res_label_en			character varying;
		_res_description_en		text;
		_res_atomic				boolean;
begin
		if _id is null
		then
			raise exception 'Error 01: fn_etl_check_area_domain: Input argument _id must not be NULL!';
		end if; 
	
		if _label_en is null
		then
			raise exception 'Error 02: fn_etl_check_area_domain: Input argument _label_en must not be NULL!';
		end if;
	
		select
				cad.id,
				cad.label,
				cad.description,
				cad.label_en,
				cad.description_en,
				cad.atomic
		from
				@extschema@.c_area_domain as cad
		where
				@extschema@.fn_etl_array_compare
					(
					string_to_array(replace(lower(cad.label_en),' ',''),';'),
					string_to_array(replace(lower(_label_en),' ',''),';')					
					)
		into
				_res_etl_id,
				_res_label,
				_res_description,
				_res_label_en,
				_res_description_en,
				_res_atomic;

		return query select _id, _res_etl_id, _res_label, _res_description, _res_label_en, _res_description_en, _res_atomic;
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
	_id			integer,
	_label_en	varchar
)
returns table
(
	id				integer,
	etl_id			integer,
	label			character varying,
	description		text,
	label_en		character varying,
	description_en	text,
	atomic			boolean
)
as
$$
declare
		_res_etl_id				integer;
		_res_label				character varying;
		_res_description		text;
		_res_label_en			character varying;
		_res_description_en		text;
		_res_atomic				boolean;
begin
		if _id is null
		then
			raise exception 'Error 01: fn_etl_check_sub_population: Input argument _id must not by NULL!';
		end if; 
	
		if _label_en is null
		then
			raise exception 'Error 02: fn_etl_check_sub_population: Input argument _label_en must not by NULL!';
		end if;
	
		select
				csp.id,
				csp.label,
				csp.description,
				csp.label_en,
				csp.description_en,
				csp.atomic
		from
				@extschema@.c_sub_population as csp
		where
				@extschema@.fn_etl_array_compare
					(
					string_to_array(replace(lower(csp.label_en),' ',''),';'),
					string_to_array(replace(lower(_label_en),' ',''),';')
					)
		into
				_res_etl_id,
				_res_label,
				_res_description,
				_res_label_en,
				_res_description_en,
				_res_atomic;

		return query select _id, _res_etl_id, _res_label, _res_description, _res_label_en, _res_description_en, _res_atomic;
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



---------------------------------------------------------------------------------------------------
-- cm_area_domain_category
---------------------------------------------------------------------------------------------------
--
-- Name: cm_area_domain_category; Type: TABLE; Schema: @extschema@. Owner: -
--

CREATE TABLE @extschema@.cm_area_domain_category
(
    id integer NOT NULL,
    area_domain_category integer NOT NULL,
    atomic_category integer NOT NULL
);


--
-- Name: TABLE cm_area_domain_category; Type: COMMENT; Schema: @extschema@. Owner: -
--

COMMENT ON TABLE @extschema@.cm_area_domain_category IS 'Mapping table of area domain categories.';


--
-- Name: COLUMN cm_area_domain_category.id; Type: COMMENT; Schema: @extschema@. Owner: -
--

COMMENT ON COLUMN @extschema@.cm_area_domain_category.id IS 'Identifier of mapping, primary key.';


--
-- Name: COLUMN cm_area_domain_category.area_domain_category; Type: COMMENT; Schema: @extschema@. Owner: -
--

COMMENT ON COLUMN @extschema@.cm_area_domain_category.area_domain_category IS 'Identifier of area domain category, foreign key to table c_area_domain_category.';


--
-- Name: COLUMN cm_area_domain_category.atomic_category; Type: COMMENT; Schema: @extschema@. Owner: -
--

COMMENT ON COLUMN @extschema@.cm_area_domain_category.atomic_category IS 'Identifier of atomic area domain category, foreign key to table c_area_domain_category.';


--
-- Name: cm_area_domain_category_id_seq; Type: SEQUENCE; Schema: @extschema@. Owner: -
--

CREATE SEQUENCE @extschema@.cm_area_domain_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: cm_area_domain_category_id_seq; Type: SEQUENCE OWNED BY; Schema: @extschema@. Owner: -
--

ALTER SEQUENCE @extschema@.cm_area_domain_category_id_seq OWNED BY @extschema@.cm_area_domain_category.id;


--
-- Name: cm_area_domain_category id; Type: DEFAULT; Schema: @extschema@. Owner: -
--

ALTER TABLE ONLY @extschema@.cm_area_domain_category ALTER COLUMN id SET DEFAULT nextval('@extschema@.cm_area_domain_category_id_seq'::regclass);


--
-- Name: cm_area_domain_category pkey__cm_area_domain_category; Type: CONSTRAINT; Schema: @extschema@. Owner: -
--

ALTER TABLE ONLY @extschema@.cm_area_domain_category
    ADD CONSTRAINT pkey__cm_area_domain_category PRIMARY KEY (id);


--
-- Name: CONSTRAINT pkey__cm_area_domain_category ON cm_area_domain_category; Type: COMMENT; Schema: @extschema@. Owner: -
--

COMMENT ON CONSTRAINT pkey__cm_area_domain_category ON @extschema@.cm_area_domain_category IS 'Primary key.';


--
-- Name: cm_area_domain_category fkey__cm_area_domain_category__c_area_domain_category_1; Type: FK CONSTRAINT; Schema: @extschema@. Owner: -
--

ALTER TABLE ONLY @extschema@.cm_area_domain_category
    ADD CONSTRAINT fkey__cm_area_domain_category__c_area_domain_category_1 FOREIGN KEY (area_domain_category) REFERENCES @extschema@.c_area_domain_category(id);


--
-- Name: CONSTRAINT fkey__cm_area_domain_category__c_area_domain_category_1 ON cm_area_domain_category; Type: COMMENT; Schema: @extschema@. Owner: -
--

COMMENT ON CONSTRAINT fkey__cm_area_domain_category__c_area_domain_category_1 ON @extschema@.cm_area_domain_category IS 'Foreign key to table @extschema@.c_area_domain_category.';


--
-- Name: cm_area_domain_category fkey__cm_area_domain_category__c_area_domain_category_2; Type: FK CONSTRAINT; Schema: @extschema@. Owner: -
--

ALTER TABLE ONLY @extschema@.cm_area_domain_category
    ADD CONSTRAINT fkey__cm_area_domain_category__c_area_domain_category_2 FOREIGN KEY (atomic_category) REFERENCES @extschema@.c_area_domain_category(id);


--
-- Name: CONSTRAINT fkey__cm_area_domain_category__c_area_domain_category_2 ON cm_area_domain_category; Type: COMMENT; Schema: @extschema@. Owner: -
--

COMMENT ON CONSTRAINT fkey__cm_area_domain_category__c_area_domain_category_2 ON @extschema@.cm_area_domain_category IS 'Foreign key to table @extschema@.c_area_domain_category.';


--
-- Name: cm_area_domain_category ukey__cm_area_domain_category; Type: UK CONSTRAINT; Schema: @extschema@. Owner: -
--

ALTER TABLE ONLY @extschema@.cm_area_domain_category
    ADD CONSTRAINT ukey__cm_area_domain_category UNIQUE(area_domain_category,atomic_category);


--
-- Name: CONSTRAINT ukey__cm_area_domain_category ON cm_area_domain_category; Type: COMMENT; Schema: @extschema@. Owner: -
--

COMMENT ON CONSTRAINT ukey__cm_area_domain_category ON @extschema@.cm_area_domain_category IS 'Unique key on columns area_domain_category and atomic_category.';


--
-- Name: cm_area_domain_category fki__cm_area_domain_category__area_domain_category; Type: FKI; Schema: @extschema@. Owner: -
--

CREATE INDEX fki__cm_area_domain_category__area_domain_category
  ON @extschema@.cm_area_domain_category USING btree (area_domain_category);


--
-- Name: cm_area_domain_category fki__cm_area_domain_category__area_domain_category; Type: COMMENT; Schema: @extschema@. Owner: -
--  

COMMENT ON INDEX @extschema@.fki__cm_area_domain_category__area_domain_category IS 'B-tree index on column area_domain_category.';


--
-- Name: cm_area_domain_category fki__cm_area_domain_category__atomic_category; Type: FKI; Schema: @extschema@. Owner: -
--

CREATE INDEX fki__cm_area_domain_category__atomic_category
  ON @extschema@.cm_area_domain_category USING btree (atomic_category);


--
-- Name: cm_area_domain_category fki__cm_area_domain_category__atomic_category; Type: COMMENT; Schema: @extschema@. Owner: -
--  

COMMENT ON INDEX @extschema@.fki__cm_area_domain_category__atomic_category IS 'B-tree index on column atomic_category.';
---------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------



---------------------------------------------------------------------------------------------------
-- cm_sub_population_category
---------------------------------------------------------------------------------------------------
--
-- Name: cm_sub_population_category; Type: TABLE; Schema: @extschema@. Owner: -
--

CREATE TABLE @extschema@.cm_sub_population_category
(
    id integer NOT NULL,
    sub_population_category integer NOT NULL,
    atomic_category integer NOT NULL
);


--
-- Name: TABLE cm_sub_population_category; Type: COMMENT; Schema: @extschema@. Owner: -
--

COMMENT ON TABLE @extschema@.cm_sub_population_category IS 'Mapping table of sub population categories.';


--
-- Name: COLUMN cm_sub_population_category.id; Type: COMMENT; Schema: @extschema@. Owner: -
--

COMMENT ON COLUMN @extschema@.cm_sub_population_category.id IS 'Identifier of mapping, primary key.';


--
-- Name: COLUMN cm_sub_population_category.sub_population_category; Type: COMMENT; Schema: @extschema@. Owner: -
--

COMMENT ON COLUMN @extschema@.cm_sub_population_category.sub_population_category IS 'Identifier of sub population category, foreign key to table c_sub_population_category.';


--
-- Name: COLUMN cm_sub_population_category.atomic_category; Type: COMMENT; Schema: @extschema@. Owner: -
--

COMMENT ON COLUMN @extschema@.cm_sub_population_category.atomic_category IS 'Identifier of atomic sub population category, foreign key to table c_sub_population_category.';


--
-- Name: cm_sub_population_category_id_seq; Type: SEQUENCE; Schema: @extschema@. Owner: -
--

CREATE SEQUENCE @extschema@.cm_sub_population_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: cm_sub_population_category_id_seq; Type: SEQUENCE OWNED BY; Schema: @extschema@. Owner: -
--

ALTER SEQUENCE @extschema@.cm_sub_population_category_id_seq OWNED BY @extschema@.cm_sub_population_category.id;


--
-- Name: cm_sub_population_category id; Type: DEFAULT; Schema: @extschema@. Owner: -
--

ALTER TABLE ONLY @extschema@.cm_sub_population_category ALTER COLUMN id SET DEFAULT nextval('@extschema@.cm_sub_population_category_id_seq'::regclass);


--
-- Name: cm_sub_population_category pkey__cm_sub_population_category; Type: CONSTRAINT; Schema: @extschema@. Owner: -
--

ALTER TABLE ONLY @extschema@.cm_sub_population_category
    ADD CONSTRAINT pkey__cm_sub_population_category PRIMARY KEY (id);


--
-- Name: CONSTRAINT pkey__cm_sub_population_category ON cm_sub_population_category; Type: COMMENT; Schema: @extschema@. Owner: -
--

COMMENT ON CONSTRAINT pkey__cm_sub_population_category ON @extschema@.cm_sub_population_category IS 'Primary key.';


--
-- Name: cm_sub_population_category fkey__cm_sub_population_category__c_sub_population_category_1; Type: FK CONSTRAINT; Schema: @extschema@. Owner: -
--

ALTER TABLE ONLY @extschema@.cm_sub_population_category
    ADD CONSTRAINT fkey__cm_sub_population_category__c_sub_population_category_1 FOREIGN KEY (sub_population_category) REFERENCES @extschema@.c_sub_population_category(id);


--
-- Name: CONSTRAINT fkey__cm_sub_population_category__c_sub_population_category_1 ON cm_sub_population_category; Type: COMMENT; Schema: @extschema@. Owner: -
--

COMMENT ON CONSTRAINT fkey__cm_sub_population_category__c_sub_population_category_1 ON @extschema@.cm_sub_population_category IS 'Foreign key to table @extschema@.c_sub_population_category.';


--
-- Name: cm_sub_population_category fkey__cm_sub_population_category__c_sub_population_category_2; Type: FK CONSTRAINT; Schema: @extschema@. Owner: -
--

ALTER TABLE ONLY @extschema@.cm_sub_population_category
    ADD CONSTRAINT fkey__cm_sub_population_category__c_sub_population_category_2 FOREIGN KEY (atomic_category) REFERENCES @extschema@.c_sub_population_category(id);


--
-- Name: CONSTRAINT fkey__cm_sub_population_category__c_sub_population_category_2 ON cm_sub_population_category; Type: COMMENT; Schema: @extschema@. Owner: -
--

COMMENT ON CONSTRAINT fkey__cm_sub_population_category__c_sub_population_category_2 ON @extschema@.cm_sub_population_category IS 'Foreign key to table @extschema@.c_sub_population_category.';


--
-- Name: cm_sub_population_category ukey__cm_sub_population_category; Type: UK CONSTRAINT; Schema: @extschema@. Owner: -
--

ALTER TABLE ONLY @extschema@.cm_sub_population_category
    ADD CONSTRAINT ukey__cm_sub_population_category UNIQUE(sub_population_category,atomic_category);


--
-- Name: CONSTRAINT ukey__cm_sub_population_category ON cm_sub_population_category; Type: COMMENT; Schema: @extschema@. Owner: -
--

COMMENT ON CONSTRAINT ukey__cm_sub_population_category ON @extschema@.cm_sub_population_category IS 'Unique key on columns sub_population_category and atomic_category.';


--
-- Name: cm_sub_population_category fki__cm_sub_population_category__sub_population_category; Type: FKI; Schema: @extschema@. Owner: -
--

CREATE INDEX fki__cm_sub_population_category__sub_population_category
  ON @extschema@.cm_sub_population_category USING btree (sub_population_category);


--
-- Name: cm_sub_population_category fki__cm_sub_population_category__sub_population_category; Type: COMMENT; Schema: @extschema@. Owner: -
--  

COMMENT ON INDEX @extschema@.fki__cm_sub_population_category__sub_population_category IS 'B-tree index on column sub_population_category.';


--
-- Name: cm_sub_population_category fki__cm_sub_population_category__atomic_category; Type: FKI; Schema: @extschema@. Owner: -
--

CREATE INDEX fki__cm_sub_population_category__atomic_category
  ON @extschema@.cm_sub_population_category USING btree (atomic_category);


--
-- Name: cm_sub_population_category fki__cm_sub_population_category__atomic_category; Type: COMMENT; Schema: @extschema@. Owner: -
--  

COMMENT ON INDEX @extschema@.fki__cm_sub_population_category__atomic_category IS 'B-tree index on column atomic_category.';
---------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------



-- <function name="fn_etl_import_area_domain_category_mapping" schema="extschema" src="functions/extschema/etl/fn_etl_import_area_domain_category_mapping.sql">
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

-- Function: @extschema@.fn_etl_import_area_domain_category_mapping()

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_import_area_domain_category_mapping() CASCADE;

create or replace function @extschema@.fn_etl_import_area_domain_category_mapping()
returns text
as
$$
declare
		_max_id_c_area_domain			integer;
		_max_id_c_area_domain_category	integer;
		_max_id_cm_area_domain_category	integer;
		_check_atomic_id				integer;
		_res_cad						text;
		_res_cadc						text;
		_res_cmadc						text;
		_res							text;
begin
		-------------------------------------------------------------
		_max_id_c_area_domain := (select coalesce(max(id),0) from @extschema@.c_area_domain);
		_max_id_c_area_domain_category := (select coalesce(max(id),0) from @extschema@.c_area_domain_category);
		_max_id_cm_area_domain_category := (select coalesce(max(id),0) from @extschema@.cm_area_domain_category);
		-------------------------------------------------------------
		with
		w1 as	(
				select
						id,
						label_en,
						string_to_array(label_en,';') as label_en_array
				from
						  @extschema@.c_area_domain
				where
						atomic = false
				)		
		,w2 as	(
				select id, label_en, unnest(label_en_array) as label_en_i from w1
				)
		,w3 as	(
				select w2.*, cad.id as atomic_id from w2
				left join (select * from  @extschema@.c_area_domain where atomic = true) as cad
				on w2.label_en_i = cad.label_en
				)
		select count(*) from w3 where atomic_id is null
		into _check_atomic_id;
		-------------------------------------------------------------
		if _check_atomic_id > 0
		then
			-- adding atomic area domains into c_area_domain and c_area_domain_category
			with
			w1 as	(
					select
							id,
							label_en,
							string_to_array(label,';') as label_array,
							string_to_array(description,';') as description_array,
							string_to_array(label_en,';') as label_en_array,
							string_to_array(description_en,';') as description_en_array,
							(select array_agg(t.res) from (select generate_series(1,array_length(string_to_array(label_en,';'),1)) res) as t) as poradi
					from
							@extschema@.c_area_domain
					where
							atomic = false
					)		
			,w2 as	(
					select
							id,
							label_en,
							label_array,
							description_array,
							label_en_array,
							description_en_array,
							unnest(label_en_array) as label_en_i,
							unnest(poradi) as poradi
					from w1
					)
			,w3 as	(
					select w2.*, cad.id as atomic_id from w2
					left join (select * from nfi@extschema@esta.c_area_domain where atomic = true) as cad
					on w2.label_en_i = cad.label_en
					)
			,w4 as	(
					select
							w3.id,
							w3.atomic_id,
							w3.label_en,
							w3.poradi,
							w3.label_array[w3.poradi] as type_label4insert,
							w3.description_array[w3.poradi] as type_description4insert,
							w3.label_en_array[w3.poradi] as type_label_en4insert,
							w3.description_en_array[w3.poradi] as type_description_en4insert,
							true as atomic
					from
							w3 where atomic_id is null
					)
			,w5 as	(
					select
							w4.*,
							cadc.id as category_id,
							(string_to_array(cadc.label,';'))[w4.poradi] as category_label4insert,
							(string_to_array(cadc.description,';'))[w4.poradi] as category_description4insert,
							(string_to_array(cadc.label_en,';'))[w4.poradi] as category_label_en4insert,
							(string_to_array(cadc.description_en,';'))[w4.poradi] as category_description_en4insert
					from
							w4
							inner join (select * from @extschema@.c_area_domain_category where area_domain in (select w4.id from w4)) as cadc
							on w4.id = cadc.area_domain
					)
			,w6 as	(
					insert into @extschema@.c_area_domain(label,description,label_en,description_en,atomic)
					select
							t.type_label4insert,
							t.type_description4insert,
							t.type_label_en4insert,
							t.type_description_en4insert,
							t.atomic
					from	(
							select
									distinct
									w5.id,
									w5.type_label4insert,
									w5.type_description4insert,
									w5.type_label_en4insert,
									w5.type_description_en4insert,
									w5.atomic
							from
									w5
							) as t
					order by t.id
					returnig c_area_domain.id, c_area_domain.label_en
					)
			insert into @extschema@.c_area_domain_category(area_domain,label,description,label_en,description_en)
			select
					t2.area_domain4insert,
					t2.category_label4insert,
					t2.category_description4insert,
					t2.category_label_en4insert,
					t2.category_description_en4insert
			from
					(
					select
							w6.id as area_domain4insert,
							w5.category_id,
							w5.category_label4insert,
							w5.category_description4insert,
							w5.category_label_en4insert,
							w5.category_description_en4insert
					from w5
					inner join w6 on w5.type_label_en4insert = w6.label_en
					) as t2
			order by t2.area_domain4insert, t2.category_id;
		end if;
		-------------------------------------------------------------
		-- adding data into cm_area_domain_category
		with
		w1 as	(
				select
						id as type_id_non_atomic,
						label_en as type_label_en_non_atomic,
						string_to_array(label_en,';') as type_label_en_array_non_atomic,
						(select array_agg(t.res) from (select generate_series(1,array_length(string_to_array(label_en,';'),1)) res) as t) as type_poradi_non_atomic
				from
						@extschema@.c_area_domain where "atomic" = false
				)
		,w2 as	(
				select
						w1.type_id_non_atomic,
						w1.type_label_en_non_atomic,
						unnest(w1.type_label_en_array_non_atomic) as type_label_en_i_non_atomic,
						unnest(w1.type_poradi_non_atomic) as type_poradi_non_atomic
				from
						w1
				)
		,w3 as	(
				select
						w2.type_id_non_atomic,
						w2.type_label_en_i_non_atomic,
						w2.type_poradi_non_atomic,
						t1.id as type_id_atomic				
				from
						w2
						inner join (select * from @extschema@.c_area_domain where "atomic" = true) as t1
						on w2.type_label_en_i_non_atomic = t1.label_en
				)
		,w4 as	(
				select
						w3.*,
						t1.id as category_id_atomic,
						t1.label_en as category_label_en_atomic
				from
						w3
						inner join	(
									select * from @extschema@.c_area_domain_category
									where area_domain in (select w3.type_id_atomic from w3)
									) as t1
						on w3.type_id_atomic = t1.area_domain
				)
		---------
		,w5 as	(
				select
						id as category_id_non_atomic,
						area_domain as category_area_domain_non_atomic,
						string_to_array(label_en,';') as category_label_en_array_non_atomic,
						(select array_agg(t.res) from (select generate_series(1,array_length(string_to_array(label_en,';'),1)) res) as t) as category_poradi_non_atomic
				from
						@extschema@.c_area_domain_category
				where
						area_domain in (select id from @extschema@.c_area_domain where "atomic" = false)
				)
		,w6 as	(		
				select * from @extschema@.c_area_domain where "atomic" = false
				)
		,w7 as (
				select
						w5.*,
						string_to_array(w6.label_en,';') as type_label_en_non_atomic
				from
						w5
						inner join w6 on w5.category_area_domain_non_atomic = w6.id
				)
		,w8 as	(
				select
						w7.category_id_non_atomic,
						w7.category_area_domain_non_atomic,
						unnest(w7.category_label_en_array_non_atomic) as category_label_en_i_non_atomic,
						unnest(w7.category_poradi_non_atomic) as category_poradi_non_atomic,
						unnest(w7.type_label_en_non_atomic) as type_label_non_atomic
				from
						w7
				)
		,w9 as	(
				select
						w8.category_id_non_atomic,
						w8.category_area_domain_non_atomic,
						w8.category_label_en_i_non_atomic,
						w8.category_poradi_non_atomic,
						w8.type_label_non_atomic,
						cad.id as type_id_atomic
				from
						w8
						inner join (select * from @extschema@.c_area_domain where "atomic" = true) as cad
						on w8.type_label_non_atomic = cad.label_en
				)
		---------
		,w10 as	(
				select w9.*, w4.* from w9 inner join w4
				on w9.category_area_domain_non_atomic = w4.type_id_non_atomic
				and w9.category_label_en_i_non_atomic = w4.category_label_en_atomic
				and w9.category_poradi_non_atomic = w4.type_poradi_non_atomic
				and w9.type_id_atomic = w4.type_id_atomic
				)
		,w11 as (
				select w10.category_id_non_atomic as area_domain_category, w10.category_id_atomic as atomic_category from w10 except
				select area_domain_category, atomic_category from @extschema@.cm_area_domain_category
				)
		insert into @extschema@.cm_area_domain_category(area_domain_category,atomic_category)
		select w11.area_domain_category, w11.atomic_category from w11
		order by w11.area_domain_category, w11.atomic_category;
		-------------------------------------------------------------
		_res_cad := concat('The ',(select count(*) from @extschema@.c_area_domain where id > _max_id_c_area_domain),' new records were inserted into c_area_domain table.');
		_res_cadc := concat('The ',(select count(*) from @extschema@.c_area_domain_category where id > _max_id_c_area_domain_category),' new records were inserted into c_area_domain_category table.');
		_res_cmadc := concat('The ',(select count(*) from @extschema@.cm_area_domain_category where id > _max_id_cm_area_domain_category),' new records were inserted into cm_area_domain_category table.');
		-------------------------------------------------------------
		_res := _res_cad || ' ' || _res_cadc || ' ' || _res_cmadc;

		return _res;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_import_area_domain_category_mapping() is
'Function inserts a new records into table cm_area_domain_category.';

grant execute on function @extschema@.fn_etl_import_area_domain_category_mapping() to public;
-- </function>



-- <function name="fn_etl_import_sub_population_category_mapping" schema="extschema" src="functions/extschema/etl/fn_etl_import_sub_population_category_mapping.sql">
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

-- Function: @extschema@.fn_etl_import_sub_population_category_mapping()

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_import_sub_population_category_mapping() CASCADE;

create or replace function @extschema@.fn_etl_import_sub_population_category_mapping()
returns text
as
$$
declare
		_max_id_c_sub_population			integer;
		_max_id_c_sub_population_category	integer;
		_max_id_cm_sub_population_category	integer;
		_check_atomic_id					integer;
		_res_csp							text;
		_res_cspc							text;
		_res_cmspc							text;
		_res								text;
begin
		-------------------------------------------------------------
		_max_id_c_sub_population := (select coalesce(max(id),0) from @extschema@.c_sub_population);
		_max_id_c_sub_population_category := (select coalesce(max(id),0) from @extschema@.c_sub_population_category);
		_max_id_cm_sub_population_category := (select coalesce(max(id),0) from @extschema@.cm_sub_population_category);
		-------------------------------------------------------------
		with
		w1 as	(
				select
						id,
						label_en,
						string_to_array(label_en,';') as label_en_array
				from
						  @extschema@.c_sub_population
				where
						atomic = false
				)		
		,w2 as	(
				select id, label_en, unnest(label_en_array) as label_en_i from w1
				)
		,w3 as	(
				select w2.*, csp.id as atomic_id from w2
				left join (select * from  @extschema@.c_sub_population where atomic = true) as csp
				on w2.label_en_i = csp.label_en
				)
		select count(*) from w3 where atomic_id is null
		into _check_atomic_id;
		-------------------------------------------------------------
		if _check_atomic_id > 0
		then
			-- adding atomic sub populations into c_sub_population and c_sub_population_category
			with
			w1 as	(
					select
							id,
							label_en,
							string_to_array(label,';') as label_array,
							string_to_array(description,';') as description_array,
							string_to_array(label_en,';') as label_en_array,
							string_to_array(description_en,';') as description_en_array,
							(select array_agg(t.res) from (select generate_series(1,array_length(string_to_array(label_en,';'),1)) res) as t) as poradi
					from
							@extschema@.c_sub_population
					where
							atomic = false
					)		
			,w2 as	(
					select
							id,
							label_en,
							label_array,
							description_array,
							label_en_array,
							description_en_array,
							unnest(label_en_array) as label_en_i,
							unnest(poradi) as poradi
					from w1
					)
			,w3 as	(
					select w2.*, csp.id as atomic_id from w2
					left join (select * from nfi@extschema@esta.c_sub_population where atomic = true) as csp
					on w2.label_en_i = csp.label_en
					)
			,w4 as	(
					select
							w3.id,
							w3.atomic_id,
							w3.label_en,
							w3.poradi,
							w3.label_array[w3.poradi] as type_label4insert,
							w3.description_array[w3.poradi] as type_description4insert,
							w3.label_en_array[w3.poradi] as type_label_en4insert,
							w3.description_en_array[w3.poradi] as type_description_en4insert,
							true as atomic
					from
							w3 where atomic_id is null
					)
			,w5 as	(
					select
							w4.*,
							cspc.id as category_id,
							(string_to_array(cspc.label,';'))[w4.poradi] as category_label4insert,
							(string_to_array(cspc.description,';'))[w4.poradi] as category_description4insert,
							(string_to_array(cspc.label_en,';'))[w4.poradi] as category_label_en4insert,
							(string_to_array(cspc.description_en,';'))[w4.poradi] as category_description_en4insert
					from
							w4
							inner join (select * from @extschema@.c_sub_population_category where sub_population in (select w4.id from w4)) as cspc
							on w4.id = cspc.sub_population
					)
			,w6 as	(
					insert into @extschema@.c_sub_population(label,description,label_en,description_en,atomic)
					select
							t.type_label4insert,
							t.type_description4insert,
							t.type_label_en4insert,
							t.type_description_en4insert,
							t.atomic
					from	(
							select
									distinct
									w5.id,
									w5.type_label4insert,
									w5.type_description4insert,
									w5.type_label_en4insert,
									w5.type_description_en4insert,
									w5.atomic
							from
									w5
							) as t
					order by t.id
					returnig c_sub_population.id, c_sub_population.label_en
					)
			insert into @extschema@.c_sub_population_category(sub_population,label,description,label_en,description_en)
			select
					t2.sub_population4insert,
					t2.category_label4insert,
					t2.category_description4insert,
					t2.category_label_en4insert,
					t2.category_description_en4insert
			from
					(
					select
							w6.id as sub_population4insert,
							w5.category_id,
							w5.category_label4insert,
							w5.category_description4insert,
							w5.category_label_en4insert,
							w5.category_description_en4insert
					from w5
					inner join w6 on w5.type_label_en4insert = w6.label_en
					) as t2
			order by t2.sub_population4insert, t2.category_id;
		end if;
		-------------------------------------------------------------
		-- adding data into cm_sub_population_category
		with
		w1 as	(
				select
						id as type_id_non_atomic,
						label_en as type_label_en_non_atomic,
						string_to_array(label_en,';') as type_label_en_array_non_atomic,
						(select array_agg(t.res) from (select generate_series(1,array_length(string_to_array(label_en,';'),1)) res) as t) as type_poradi_non_atomic
				from
						@extschema@.c_sub_population where "atomic" = false
				)
		,w2 as	(
				select
						w1.type_id_non_atomic,
						w1.type_label_en_non_atomic,
						unnest(w1.type_label_en_array_non_atomic) as type_label_en_i_non_atomic,
						unnest(w1.type_poradi_non_atomic) as type_poradi_non_atomic
				from
						w1
				)
		,w3 as	(
				select
						w2.type_id_non_atomic,
						w2.type_label_en_i_non_atomic,
						w2.type_poradi_non_atomic,
						t1.id as type_id_atomic				
				from
						w2
						inner join (select * from @extschema@.c_sub_population where "atomic" = true) as t1
						on w2.type_label_en_i_non_atomic = t1.label_en
				)
		,w4 as	(
				select
						w3.*,
						t1.id as category_id_atomic,
						t1.label_en as category_label_en_atomic
				from
						w3
						inner join	(
									select * from @extschema@.c_sub_population_category
									where sub_population in (select w3.type_id_atomic from w3)
									) as t1
						on w3.type_id_atomic = t1.sub_population
				)
		---------
		,w5 as	(
				select
						id as category_id_non_atomic,
						sub_population as category_sub_population_non_atomic,
						string_to_array(label_en,';') as category_label_en_array_non_atomic,
						(select array_agg(t.res) from (select generate_series(1,array_length(string_to_array(label_en,';'),1)) res) as t) as category_poradi_non_atomic
				from
						@extschema@.c_sub_population_category
				where
						sub_population in (select id from @extschema@.c_sub_population where "atomic" = false)
				)
		,w6 as	(		
				select * from @extschema@.c_sub_population where "atomic" = false
				)
		,w7 as (
				select
						w5.*,
						string_to_array(w6.label_en,';') as type_label_en_non_atomic
				from
						w5
						inner join w6 on w5.category_sub_population_non_atomic = w6.id
				)
		,w8 as	(
				select
						w7.category_id_non_atomic,
						w7.category_sub_population_non_atomic,
						unnest(w7.category_label_en_array_non_atomic) as category_label_en_i_non_atomic,
						unnest(w7.category_poradi_non_atomic) as category_poradi_non_atomic,
						unnest(w7.type_label_en_non_atomic) as type_label_non_atomic
				from
						w7
				)
		,w9 as	(
				select
						w8.category_id_non_atomic,
						w8.category_sub_population_non_atomic,
						w8.category_label_en_i_non_atomic,
						w8.category_poradi_non_atomic,
						w8.type_label_non_atomic,
						csp.id as type_id_atomic
				from
						w8
						inner join (select * from @extschema@.c_sub_population where "atomic" = true) as csp
						on w8.type_label_non_atomic = csp.label_en
				)
		---------
		,w10 as	(
				select w9.*, w4.* from w9 inner join w4
				on w9.category_sub_population_non_atomic = w4.type_id_non_atomic
				and w9.category_label_en_i_non_atomic = w4.category_label_en_atomic
				and w9.category_poradi_non_atomic = w4.type_poradi_non_atomic
				and w9.type_id_atomic = w4.type_id_atomic
				)
		,w11 as (
				select w10.category_id_non_atomic as sub_population_category, w10.category_id_atomic as atomic_category from w10 except
				select sub_population_category, atomic_category from @extschema@.cm_sub_population_category
				)
		insert into @extschema@.cm_sub_population_category(sub_population_category,atomic_category)
		select w11.sub_population_category, w11.atomic_category from w11
		order by w11.sub_population_category, w11.atomic_category;
		-------------------------------------------------------------
		_res_csp := concat('The ',(select count(*) from @extschema@.c_sub_population where id > _max_id_c_sub_population),' new records were inserted into c_sub_population table.');
		_res_cspc := concat('The ',(select count(*) from @extschema@.c_sub_population_category where id > _max_id_c_sub_population_category),' new records were inserted into c_sub_population_category table.');
		_res_cmspc := concat('The ',(select count(*) from @extschema@.cm_sub_population_category where id > _max_id_cm_sub_population_category),' new records were inserted into cm_sub_population_category table.');
		-------------------------------------------------------------
		_res := _res_csp || ' ' || _res_cspc || ' ' || _res_cmspc;

		return _res;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_import_sub_population_category_mapping() is
'Function inserts a new records into table cm_sub_population_category.';

grant execute on function @extschema@.fn_etl_import_sub_population_category_mapping() to public;
-- </function>