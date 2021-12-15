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

-- <function_name="fn_1p_total_var" function_schema="extschema" src="functions/extschema/fn_1p_total_var.sql">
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

-- Function: @extschema@.fn_1p_total_var(integer)

-- DROP FUNCTION @extschema@.fn_1p_total_var(integer);

CREATE OR REPLACE FUNCTION @extschema@.fn_1p_total_var(
    IN conf_id integer
)
  RETURNS TABLE(
	attribute integer,
	point1p double precision,
	var1p double precision,
	point2p double precision,
	var2p double precision,
	min_ssize double precision,
	act_ssize bigint,
	est_info json
) AS
$BODY$
DECLARE
	_complete_query text;
BEGIN
	--------------------------------QUERY--------------------------------
	_complete_query := '
-------------------------------------------------------------------------------
------------------------------------2p TOTAL-----------------------------------
-------------------------------------------------------------------------------

	with w_data AS MATERIALIZED (
		select * from @extschema@.fn_1p_data(' || conf_id || ') where is_target
	)
-------------------------------------------------------------------------------
------------------------------------RESULTS------------------------------------
-------------------------------------------------------------------------------

------------------------------------2p
------------------------------------USING point SQL


------------------------------------2p var using HTC implemented in C function
--DROP EXTENSION htc; CREATE EXTENSION htc;
, w_data_agg AS MATERIALIZED (
	SELECT
		stratum, attribute, nb_sampling_units, sweight_strata_sum, lambda_d_plus as buffered_area_ha,
		array_agg(cluster order by cluster) as cids,
		array_agg(ldsity_d order by cluster) as ldsitys,
		array_agg(sweight order by cluster) as sweights
	FROM
		w_data
		where ldsity_d > 0
		group by stratum, attribute, nb_sampling_units, sweight_strata_sum, buffered_area_ha 
		order by attribute
)
, w_est1p_stratum AS MATERIALIZED (
	SELECT
		stratum, attribute,
		htc_compute(cids, ldsitys, sweights, buffered_area_ha, sweight_strata_sum, nb_sampling_units) as res
	from w_data_agg
)
, w_est1p AS MATERIALIZED (
	SELECT
		conf.attribute,
		coalesce(sum((res).total), 0.0) as point1p, coalesce(sum((res).var), 0.0) AS var1p
	from w_est1p_stratum
	right join (select distinct attribute from w_data) as conf on (w_est1p_stratum.attribute = conf.attribute)
	group by conf.attribute order by conf.attribute
)
, w_units_json AS MATERIALIZED (
	select attribute, array_to_json(array_agg(row_to_json(t))) as s_units from
	(
		select
			stratum, attribute,
			count(*) as s_units_param_area,
			sum(cluster_is_in_cell::int) as s_units_cell,
			sum((ldsity_d != 0)::int) as s_units_cell_nonzero
		from w_data
		group by stratum, attribute
		order by stratum, attribute
	) as t group by attribute
)
, w_minssize AS MATERIALIZED (
	with
	w_input as materialized (
		select attribute, stratum, sweight, ldsity_d as in_vec from w_data
	), w_check as (
		select count(*) != 1 as notpossible from (select stratum, sweight from w_input group by stratum, sweight) as t
	), w_sample_mean as (
		select attribute, sum(in_vec) / count(in_vec) as sample_mean_scalar, count(in_vec) as n from w_input group by attribute
	), w_res_pow_2 as (
		select attribute, sum(power(in_vec - sample_mean_scalar, 2)) as res_2 from w_input
			inner join w_sample_mean using (attribute) group by attribute
	), w_res_pow_3 as (
		select attribute, sum(power(in_vec - sample_mean_scalar, 3)) as res_3 from w_input
			inner join w_sample_mean using (attribute) group by attribute
	), w_g_one as (
		select attribute, power(n, 0.5) * (res_3 / power(res_2, 1.5)) as g_one from w_sample_mean
			inner join w_res_pow_2 using (attribute) inner join w_res_pow_3 using (attribute) group by attribute, n, res_2, res_3
	), w_g_one_big as (
		select attribute, n, power(n * (n-1), 0.5) / (n - 2) * g_one as g_one_big from w_sample_mean
			inner join w_g_one using (attribute) group by attribute, n, g_one
	), w_min_ssize as (
		select attribute, n, 25 * power(g_one_big, 2) as min_ssize from w_g_one_big group by attribute, n, g_one_big
	)
	select
		attribute,
		case when notpossible then -3 else
			case when (res_2 = 0.0) then -1 else
				(select min_ssize from w_min_ssize)
			end
		end as min_ssize,
		(select n from w_sample_mean) as act_ssize
	from w_res_pow_2, w_check
)
select
	w_est1p.attribute,
	point1p, var1p,
	NULL::double precision as point2p, NULL::double precision as var2p,
	min_ssize, act_ssize,
	s_units
from w_est1p
inner join w_units_json using (attribute)
inner join w_minssize using (attribute)
        ';

	--RAISE NOTICE '%', _complete_query;
	RETURN QUERY EXECUTE _complete_query;
END;
$BODY$
  LANGUAGE plpgsql STABLE
;

COMMENT ON FUNCTION @extschema@.fn_1p_total_var(integer) IS 'Function computing total and variance using regression estimate. 
Negative min_ssize has error code meaning, see https://gitlab.com/nfiesta/nfiesta_pg/-/wikis/Estimates-Calculation#minimal-sample-size-error-codes for comment.';

-- </function>
