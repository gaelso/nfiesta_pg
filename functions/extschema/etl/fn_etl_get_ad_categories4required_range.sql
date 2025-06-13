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