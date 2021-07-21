--
-- Copyright 2017, 2021 ÚHÚL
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

--run with psql

-- remove hanging oids due to bug (https://www.postgresql.org/message-id/flat/15616-260dc9cb3bec7e7e%40postgresql.org)
with recursive w_removed as (
	select
		(select extconfig FROM pg_extension WHERE extname = 'nfiesta') as extconfig,
		(
			SELECT
				array_agg(extconfig_oid) as to_be_removed
			FROM
			(select unnest(extconfig) as extconfig_oid from pg_extension where extname = 'nfiesta') as extc
			left join lateral (select oid from pg_class where extconfig_oid = pg_class.oid) as cl on true
			where cl.oid is null
		) as to_be_removed
union all
	select
		array_remove(extconfig, to_be_removed[1]) as extconfig,
		array_remove(to_be_removed, to_be_removed[1]) as to_be_removed
		from w_removed
		where array_length(to_be_removed, 1) > 0
)
update pg_extension set extconfig = (select extconfig from w_removed where to_be_removed = '{}' or to_be_removed is null)
where extname = 'nfiesta';

DROP ROLE IF EXISTS app_nfiesta;
CREATE ROLE app_nfiesta;

WITH w_objects AS (
	SELECT unnest(extconfig)::regclass obj_names FROM pg_extension WHERE extname = 'nfiesta'
)
SELECT
	format('GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE %s TO app_nfiesta;' , obj_names)
FROM w_objects
WHERE obj_names::text NOT LIKE '%_seq'
UNION ALL
SELECT
	format('GRANT USAGE, SELECT, UPDATE ON SEQUENCE %s TO app_nfiesta;' , obj_names)
FROM w_objects
WHERE obj_names::text LIKE '%_seq'
;

\gexec
