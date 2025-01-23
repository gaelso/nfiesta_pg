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

-- DROP FUNCTION IF EXISTS @extschema@.fn_etl_get_non_atomic_variant_ad(integer, boolean, integer, integer[]) CASCADE;

create or replace function @extschema@.fn_etl_get_non_atomic_variant_ad
(
	_id					integer,
	_atomic				boolean,
	_etl_id				integer,
	_etl_id_atomics		integer[] -- atomically AD etl ids that constitute non-atomically AD
)
returns table
(
	id				integer,
	auto_transfer	boolean,
	auto_pair		boolean,
	auto_mapping	boolean,
	etl_id			integer
)
as
$$
declare
	_etl_id_non_atomic	integer;
begin
	if _id is null
	then
		raise exception 'Error 01: fn_etl_get_non_atomic_variant_ad: Input argument _id must not be NULL!';
	end if;

	if _atomic is null
	then
		raise exception 'Error 02: fn_etl_get_non_atomic_variant_ad: Input argument _atomic must not be NULL!';
	end if;

	if _etl_id_atomics is null
	then
		raise exception 'Error 03: fn_etl_get_non_atomic_variant_ad: Input argument _etl_id_atomics must not be NULL!';
	end if;

	if _atomic = true
	then
		raise exception 'Error 04: fn_etl_get_non_atomic_variant_ad: Input argument _atomic must be FALSE!';
	end if;

	if _etl_id is not null -- AD had already been ETLed yet but AD mapping not exists for given target variable
	then
		return query
		select
				_id as id,
				false as auto_transfer,
				false as auto_pair,
				true as auto_mapping,
				null::integer as etl_id;
	else
		-- AD had not been ETLed => check in target DB
		with
		w1 as	(
				select cmadc.area_domain_category, count(cmadc.atomic_category) as count_atomic_category
				from @extschema@.cm_area_domain_category as cmadc
				group by cmadc.area_domain_category
				)
		,w2 as	(
				select w1.* from w1 where w1.count_atomic_category = array_length(_etl_id_atomics,1) 
				)
		,w3 as	(
				select cmadc.* from @extschema@.cm_area_domain_category as cmadc
				where cmadc.area_domain_category in (select w2.area_domain_category from w2)
				)
		,w4 as	(
				select
						w3.area_domain_category,
						w3.atomic_category,
						cadc1.area_domain as adc_ad,
						cadc2.area_domain as ac_ad
				from
						w3
						inner join @extschema@.c_area_domain_category as cadc1 on w3.area_domain_category = cadc1.id
						inner join @extschema@.c_area_domain_category as cadc2 on w3.atomic_category = cadc2.id
				)
		,w5 as	(
				select distinct w4.adc_ad, w4.ac_ad from w4
				)
		,w7 as	(
				select w5.adc_ad, array_agg(w5.ac_ad) as ac_ad from w5 group by w5.adc_ad
				)
		select w7.adc_ad from w7 where @extschema@.fn_etl_array_compare(w7.ac_ad,_etl_id_atomics)
		into _etl_id_non_atomic;
			
		if _etl_id_non_atomic is null -- => non-atomically AD not exists in target DB => auto_transfer
		then
			return query
			select
					_id as id,
					true as auto_transfer,
					false as auto_pair,
					false as auto_mapping,
					null::integer as etl_id;
		else
			-- non-atomically AD exists => auto_pair
			--							=> 1. check 100% shody of categories
			--							=> 2. next step is finding etl ids for categories !!!
			return query
			select
					_id as id,
					false as auto_transfer,
					true as auto_pair,
					false as auto_mapping,
					_etl_id_non_atomic as etl_id;				
		end if;
	end if;
end;
$$
language plpgsql
volatile
cost 100
security invoker;

comment on function @extschema@.fn_etl_get_non_atomic_variant_ad(integer, boolean, integer, integer[]) is
'The function for given input non-atomic area domain gets variant for next steps in ETL process.';

grant execute on function @extschema@.fn_etl_get_non_atomic_variant_ad(integer, boolean, integer, integer[]) to public;