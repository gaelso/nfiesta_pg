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