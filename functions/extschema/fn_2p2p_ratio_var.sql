--
-- Copyright 2017-2024 ÚHÚL, 2025 NLI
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

-- Function: nfiesta.fn_2p2p_ratio_var(integer, integer)

-- DROP FUNCTION nfiesta.fn_2p2p_ratio_var(integer, integer);

CREATE OR REPLACE FUNCTION nfiesta.fn_2p2p_ratio_var(
    IN conf_id integer,
    IN conf_id__denom integer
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
------------------------------------2p RATIO-----------------------------------
-------------------------------------------------------------------------------
	with w_conf AS MATERIALIZED (
            select nom.id as nom_conf_id, denom.id as denom_conf_id 
            from (select * from nfiesta.t_total_estimate_conf where id = ' || conf_id || ') as nom 
            , (select * from nfiesta.t_total_estimate_conf where id = ' || conf_id__denom || ') as denom 
        )
------------------------------------nominator-----------------------------------
        , w_data__nom AS MATERIALIZED (
		select
			gid, cluster, plots_per_cluster, cluster_is_in_cell, stratum, attribute,
			ldsity_d, ldsity_d_plus, delta_t__g_beta, ldsity_res_d, ldsity_res_d_plus, pix, sigma, plcount,
			sweight_ha AS sweight_ha
		from (select (nfiesta.fn_2p_data(nom_conf_id)).* from w_conf) as alldata where is_target
	)
        , w_strata_sum__nom AS MATERIALIZED (
                with w_strata as (
                        select distinct
                                t_stratum.id as t_stratum__id,
                                t_panel.id as panel_id,
                                t_panel.cluster_count as panel_cluster_count
                        from nfiesta.t_total_estimate_conf
                        inner join nfiesta.t_aux_conf ON t_aux_conf.id = t_total_estimate_conf.aux_conf
                        inner join nfiesta.t_panel_refyearset_group ON t_panel_refyearset_group.panel_refyearset_group = t_aux_conf.panel_refyearset_group
                        inner join sdesign.t_panel ON t_panel.id = t_panel_refyearset_group.panel
                        inner join sdesign.t_cluster_configuration ON t_panel.cluster_configuration = t_cluster_configuration.id
                        inner join sdesign.t_stratum ON t_stratum.id = t_panel.stratum
                        where t_total_estimate_conf.id = ' || conf_id || '
                )
                select
                        t_stratum__id,
                        count(panel_id) as nb_panels,
                        sum(panel_cluster_count) as nb_sampling_units
                from w_strata
                group by t_stratum__id
        )
	, w_I__nom AS MATERIALIZED (
	        SELECT distinct
                        1 AS r,
                        cluster AS c,
                        cluster_is_in_cell::int AS val
                FROM    w_data__nom
                order by r, c
	)
	, w_SIGMA__nom AS MATERIALIZED (
		SELECT distinct
			1 as r,
			cluster as c,
			case when sigma then (plots_per_cluster^2)::float / plcount::float 
			else 1::float end
			as val
		from	w_data__nom
		order by r, c
	)
	, w_PI__nom AS MATERIALIZED (
                SELECT distinct
                        1 as r,
                        cluster as c,
                        1.0 / pix as val
                from w_data__nom
                order by r, c
	)
	, w_SIGMA_PI__nom AS MATERIALIZED (
		SELECT
			1 as r,
			A.c as c,
			A.val * B.val as val
		from w_SIGMA__nom as A inner join w_PI__nom as B on (A.c = B.c) 
		order by r, c
	)
	, w_Y_T__nom AS MATERIALIZED (
                SELECT
                        cluster as r,
                        attribute as c,
                        ldsity_d_plus as val_d_plus,
                        ldsity_d as val_d -- used for 1p estimete
                from w_data__nom
                order by r, c
	)
	, w_total_1p__nom AS MATERIALIZED (
                with w_I_PI__nom AS MATERIALIZED (
                    select 
                        A.r, 
                        A.c AS c,
                        A.val * B.val as val
                        from 
                                   w_I__nom      AS A 
                        inner join w_PI__nom     AS B        on (A.c = B.c)
                        order by r, c
                )
                select
                        A.r,
                        B.c, 
                        sum(A.val * B.val_d) as val
                FROM 
                         w_I_PI__nom as A, w_Y_T__nom as B
                WHERE 
                        A.c = B.r
                GROUP BY
                        A.r, B.c
                order by r, c
	)
	, w_DELTA_T__G_beta__nom AS MATERIALIZED (
			select distinct
			1 AS r,
			cluster as c,
			delta_t__g_beta as val
			from w_data__nom
	)
	, w_correction_2p__nom AS MATERIALIZED (
                with w_DELTA_T__G_beta_PI__nom AS MATERIALIZED (
                    select
                        A.r,
                        A.c AS c,
                        A.val * B.val as val
                        from
                                   w_DELTA_T__G_beta__nom AS A
                        inner join w_PI__nom     AS B        on (A.c = B.c)
                        order by r, c
                )
		select
                        A.r,
                        B.c,
                        sum(A.val * B.val_d_plus) as val
                FROM
                         w_DELTA_T__G_beta_PI__nom as A, w_Y_T__nom as B
                WHERE
                        A.c = B.r
                GROUP BY
                        A.r, B.c
                order by r, c
	)
	, w_total_2p__nom AS MATERIALIZED (
            select
                A.r,
                A.c AS c,
                A.val + B.val as val
                from
                            w_total_1p__nom 		AS A
                inner join  w_correction_2p__nom    	AS B    on (A.c = B.c)
		order by r, c
	)
        ------------------------------------RESIDUALS----------------------------------
	, w_e__nom AS MATERIALIZED (
                SELECT
                        attribute as r,
                        cluster as c,
                        ldsity_res_d_plus as val_d_plus,
                        ldsity_res_d as val_d
                from w_data__nom
                order by r, c
	)
	, w_I_e__nom AS MATERIALIZED (

                select
                        B.r,
                        B.c,
                        A.val * B.val_D as val -- element-wise product
                FROM
                        w_I__nom as A, w_e__nom as B
                WHERE
                        A.c = B.c
	)
	, w_DELTA_T__G_beta__e__nom AS MATERIALIZED (
                select
                        B.r,
                        B.c,
                        A.val * B.val_D_plus as val -- element-wise product
                FROM
                        w_DELTA_T__G_beta__nom as A, w_e__nom as B
                WHERE
                        A.c = B.c
	)
	, w_PHI__nom AS MATERIALIZED (
            select
                A.r,
                A.c AS c,
                A.val + B.val as val
                from
                            w_I_e__nom        		AS A
                inner join  w_DELTA_T__G_beta__e__nom  	AS B     on (A.r = B.r and A.c = B.c)
		order by r, c
        )
        , w_data_phi__nom AS MATERIALIZED (
                select w_data__nom.*, w_PHI__nom.val as phi from w_data__nom inner join w_PHI__nom on (cluster = c and attribute = r)
        )
------------------------------------denominator-----------------------------------
        , w_data__denom AS MATERIALIZED (
		select
			gid, cluster, plots_per_cluster, cluster_is_in_cell, stratum, attribute,
			ldsity_d, ldsity_d_plus, delta_t__g_beta, ldsity_res_d, ldsity_res_d_plus, pix, sigma, plcount,
			sweight_ha AS sweight_ha
		from (select (nfiesta.fn_2p_data(denom_conf_id)).* from w_conf) as alldata where is_target
	)
        /*, w_strata_sum__denom AS MATERIALIZED (
                with w_strata as (
                        select distinct
                                t_stratum.id as t_stratum__id,
                                t_panel.id as panel_id,
                                t_panel.cluster_count as panel_cluster_count
                        from nfiesta.t_total_estimate_conf
                        inner join nfiesta.t_aux_conf ON t_aux_conf.id = t_total_estimate_conf.aux_conf
                        inner join nfiesta.t_panel_refyearset_group ON t_panel_refyearset_group.panel_refyearset_group = t_aux_conf.panel_refyearset_group
                        inner join sdesign.t_panel ON t_panel.id = t_panel_refyearset_group.panel
                        inner join sdesign.t_cluster_configuration ON t_panel.cluster_configuration = t_cluster_configuration.id
                        inner join sdesign.t_stratum ON t_stratum.id = t_panel.stratum
                        where t_total_estimate_conf.id = ' || conf_id__denom || '
                )
                select
                        t_stratum__id,
                        count(panel_id) as nb_panels,
                        sum(panel_cluster_count) as nb_sampling_units
                from w_strata
                group by t_stratum__id
        )*/
	, w_I__denom AS MATERIALIZED (
	        SELECT distinct
                        1 AS r,
                        cluster AS c,
                        cluster_is_in_cell::int AS val
                FROM    w_data__denom
                order by r, c
	)
	, w_SIGMA__denom AS MATERIALIZED (
		SELECT distinct
			1 as r,
			cluster as c,
			case when sigma then (plots_per_cluster^2)::float / plcount::float 
			else 1::float end
			as val
		from	w_data__denom
		order by r, c
	)
	, w_PI__denom AS MATERIALIZED (
                SELECT distinct
                        1 as r,
                        cluster as c,
                        1.0 / pix as val
                from w_data__denom
                order by r, c
	)
	, w_SIGMA_PI__denom AS MATERIALIZED (
		SELECT
			1 as r,
			A.c as c,
			A.val * B.val as val
		from w_SIGMA__denom as A inner join w_PI__denom as B on (A.c = B.c) 
		order by r, c
	)
	, w_Y_T__denom AS MATERIALIZED (
                SELECT
                        cluster as r,
                        attribute as c,
                        ldsity_d_plus as val_d_plus,
                        ldsity_d as val_d -- used for 1p estimete
                from w_data__denom
                order by r, c
	)
	, w_total_1p__denom AS MATERIALIZED (
                with w_I_PI__denom AS MATERIALIZED (
                    select 
                        A.r, 
                        A.c AS c,
                        A.val * B.val as val
                        from 
                                   w_I__denom      AS A 
                        inner join w_PI__denom     AS B        on (A.c = B.c)
                        order by r, c
                )
                select
                        A.r,
                        B.c, 
                        sum(A.val * B.val_d) as val
                FROM 
                         w_I_PI__denom as A, w_Y_T__denom as B
                WHERE 
                        A.c = B.r
                GROUP BY
                        A.r, B.c
                order by r, c
	)
	, w_DELTA_T__G_beta__denom AS MATERIALIZED (
			select distinct
			1 AS r,
			cluster as c,
			delta_t__g_beta as val
			from w_data__denom
	)
	, w_correction_2p__denom AS MATERIALIZED (
                with w_DELTA_T__G_beta_PI__denom AS MATERIALIZED (
                    select
                        A.r,
                        A.c AS c,
                        A.val * B.val as val
                        from
                                   w_DELTA_T__G_beta__denom AS A
                        inner join w_PI__denom     AS B        on (A.c = B.c)
                        order by r, c
                )
		select
                        A.r,
                        B.c,
                        sum(A.val * B.val_d_plus) as val
                FROM
                         w_DELTA_T__G_beta_PI__denom as A, w_Y_T__denom as B
                WHERE
                        A.c = B.r
                GROUP BY
                        A.r, B.c
                order by r, c
	)
	, w_total_2p__denom AS MATERIALIZED (
            select
                A.r,
                A.c AS c,
                A.val + B.val as val
                from
                            w_total_1p__denom 		AS A
                inner join  w_correction_2p__denom    	AS B    on (A.c = B.c)
		order by r, c
	)
        ------------------------------------RESIDUALS----------------------------------
	, w_e__denom AS MATERIALIZED (
                SELECT
                        attribute as r,
                        cluster as c,
                        ldsity_res_d_plus as val_d_plus,
                        ldsity_res_d as val_d
                from w_data__denom
                order by r, c
	)
	, w_I_e__denom AS MATERIALIZED (

                select
                        B.r,
                        B.c,
                        A.val * B.val_D as val -- element-wise product
                FROM
                        w_I__denom as A, w_e__denom as B
                WHERE
                        A.c = B.c
	)
	, w_DELTA_T__G_beta__e__denom AS MATERIALIZED (
                select
                        B.r,
                        B.c,
                        A.val * B.val_D_plus as val -- element-wise product
                FROM
                        w_DELTA_T__G_beta__denom as A, w_e__denom as B
                WHERE
                        A.c = B.c
	)
	, w_PHI__denom AS MATERIALIZED (
            select
                A.r,
                A.c AS c,
                A.val + B.val as val
                from
                            w_I_e__denom        		AS A
                inner join  w_DELTA_T__G_beta__e__denom  	AS B     on (A.r = B.r and A.c = B.c)
		order by r, c
        )
        , w_data_phi__denom AS MATERIALIZED (
                select w_data__denom.*, w_PHI__denom.val as phi from w_data__denom inner join w_PHI__denom on (cluster = c and attribute = r)
        )
-------------------------------------------------------------------------------
------------------------------------RESULTS------------------------------------
-------------------------------------------------------------------------------
------------------------------------2p var using HTC implemented in C function
, w_ratio_1p AS MATERIALIZED (
        SELECT nom.attribute as c, 
            case when denom.total = 0 then NULL::double precision else nom.total / denom.total end as val,
            denom.total as denom_total from 
        (select c as attribute, val::double precision as total from w_total_1p__nom) as nom,
        (select c as attribute, val::double precision as total from w_total_1p__denom) as denom
)
, w_ratio_2p AS MATERIALIZED (
        SELECT nom.attribute as c, 
            case when denom.total = 0 then NULL::double precision else nom.total / denom.total end as val,
            denom.total as denom_total from 
        (select c as attribute, val::double precision as total from w_total_2p__nom) as nom,
        (select c as attribute, val::double precision as total from w_total_2p__denom) as denom
)
, w_data_1pr_agg AS MATERIALIZED (
        with w_agg as (
                SELECT
                stratum, w_ratio_1p.c as attribute,
                array_agg(cluster order by cluster) as cids,
                array_agg(nom.ldsity_d - denom.ldsity_d * w_ratio_1p.val order by cluster) as z,
                array_agg(sweight_ha order by cluster) as sweights
                FROM
                (select * from w_data_phi__nom order by cluster) as nom
                inner join (select cluster, ldsity_d, phi from w_data_phi__denom) as denom using (cluster)
                inner join w_ratio_1p on (nom.attribute = w_ratio_1p.c)
                group by stratum, w_ratio_1p.c order by attribute
        )
        select
             w_agg.stratum, w_agg.attribute, w_strata_sum__nom.nb_sampling_units,   
             w_agg.cids, w_agg.z, w_agg.sweights
        from w_agg join w_strata_sum__nom on (w_agg.stratum = w_strata_sum__nom.t_stratum__id)
)
, w_data_2pr_agg AS MATERIALIZED (
        with w_agg as (
                SELECT
                stratum, w_ratio_2p.c as attribute,
                array_agg(cluster order by cluster) as cids,
                array_agg(nom.phi - denom.phi * w_ratio_2p.val order by cluster) as z,
                array_agg(sweight_ha order by cluster) as sweights
                FROM
                (select * from w_data_phi__nom order by cluster) as nom
                inner join (select cluster, ldsity_d_plus, phi from w_data_phi__denom) as denom using (cluster)
                inner join w_ratio_2p on (nom.attribute = w_ratio_2p.c)
                group by stratum, w_ratio_2p.c order by attribute
        )
        select
             w_agg.stratum, w_agg.attribute, w_strata_sum__nom.nb_sampling_units,   
             w_agg.cids, w_agg.z, w_agg.sweights
        from w_agg join w_strata_sum__nom on (w_agg.stratum = w_strata_sum__nom.t_stratum__id)
)
, w_est1pr_stratum AS MATERIALIZED (
	SELECT 
            stratum, attribute, (htc_compute_sweight_ha(coalesce(cids, ARRAY[1]), coalesce(z, ARRAY[0]), coalesce(sweights, ARRAY[1]), nb_sampling_units::int)).* 
	    from w_data_1pr_agg
)
, w_est2pr_stratum AS MATERIALIZED (
	SELECT 
            stratum, attribute, (htc_compute_sweight_ha(coalesce(cids, ARRAY[1]), coalesce(z, ARRAY[0]), coalesce(sweights, ARRAY[1]), nb_sampling_units::int)).* 
	    from w_data_2pr_agg
)
, w_est1pr AS MATERIALIZED (
	SELECT
	    attribute, sum(total) as point_residual, sum(var) AS var1p 
	    from w_est1pr_stratum group by attribute order by attribute
)
, w_est2pr AS MATERIALIZED (
	SELECT
	    attribute, sum(total) as point_residual, sum(var) AS var2p 
	    from w_est2pr_stratum group by attribute order by attribute
)
, w_1p_ratio_var AS MATERIALIZED (
	select 
            w_est1pr.attribute, 
	    w_ratio_1p.val as point1p, 
            case when denom_total = 0 then NULL::double precision else (1.0 / denom_total^2) * w_est1pr.var1p end as var1p
	    from     	w_est1pr 
	    inner join 	w_ratio_1p on (w_est1pr.attribute = w_ratio_1p.c)
)
, w_2p_ratio_var AS MATERIALIZED (
	select 
            w_est2pr.attribute, 
	    w_ratio_2p.val as point2p, 
            case when denom_total = 0 then NULL::double precision else (1.0 / denom_total^2) * w_est2pr.var2p end as var2p
	    from     	w_est2pr 
	    inner join 	w_ratio_2p on (w_est2pr.attribute = w_ratio_2p.c)
)
, w_units_json AS MATERIALIZED (
	select attribute_nom as attribute, array_to_json(array_agg(row_to_json(t))) as s_units from
	(
		with w_nom as (select
			stratum, attribute,
			count(*) as s_units_param_area,
			sum(cluster_is_in_cell::int) as s_units_cell,
			sum((ldsity_d != 0)::int) as s_units_cell_nonzero
		from w_data__nom
		group by stratum, attribute
		order by stratum, attribute)
		, w_denom as (select
			stratum, attribute,
			count(*) as s_units_param_area,
			sum(cluster_is_in_cell::int) as s_units_cell,
			sum((ldsity_d != 0)::int) as s_units_cell_nonzero
		from w_data__denom
		group by stratum, attribute
		order by stratum, attribute)
		select
			w_nom.attribute			as attribute_nom,
			w_nom.stratum			as stratum_nom,
			w_nom.s_units_param_area	as s_units_param_area_nom,
			w_nom.s_units_cell		as s_units_cell_nom,
			w_nom.s_units_cell_nonzero	as s_units_cell_nonzero_nom,
			w_denom.attribute		as attribute_denom,
			w_denom.stratum			as stratum_denom,
			w_denom.s_units_param_area	as s_units_param_area_denom,
			w_denom.s_units_cell		as s_units_cell_denom,
			w_denom.s_units_cell_nonzero	as s_units_cell_nonzero_denom
		from w_nom inner join w_denom using (stratum) --!!!depends on condition, that it will be not used with multiple attributes in nom / denom setting
	) as t group by attribute
)
, w_minssize AS MATERIALIZED (
	with w_input as materialized (
		select attribute, unnest(sweights) as sweight, unnest(z) as ldsity from w_data_2pr_agg
	), w_means_sigma as (
		select 
			attribute, 
			sum(sweight*ldsity)/sum(sweight) AS mean,
			sum(sweight*power(ldsity,2))/sum(sweight) AS mean2,
			sum(sweight*power(ldsity,3))/sum(sweight) AS mean3,
			power(sum(sweight*power(ldsity,2))/sum(sweight) - power(sum(sweight*ldsity)/sum(sweight), 2), 0.5) AS sigma
		from w_input 
		group by attribute
	)
	select 
		attribute, 
		CASE WHEN sigma != 0 
			THEN ceil(25*power((mean3 - 3*mean*power(sigma,2) - power(mean,3))/power(sigma,3),2))::DOUBLE PRECISION
			ELSE -1::DOUBLE PRECISION -- all cluster local densities are equal, no variance of local densities at all
		END AS min_ssize,
		(select sum(nb_sampling_units)::bigint from w_strata_sum__nom) as act_ssize
	from w_means_sigma 
)
select 
	w_2p_ratio_var.attribute, 
	w_1p_ratio_var.point1p, w_1p_ratio_var.var1p,
	w_2p_ratio_var.point2p, w_2p_ratio_var.var2p,
	w_minssize.min_ssize, w_minssize.act_ssize,
	w_units_json.s_units
from w_2p_ratio_var 
inner join w_1p_ratio_var using (attribute)
inner join w_units_json using (attribute)
inner join w_minssize using (attribute)
;
        ';

	--RAISE NOTICE '%', _complete_query;
	RETURN QUERY EXECUTE _complete_query;
END;
$BODY$
  LANGUAGE plpgsql STABLE
;

COMMENT ON FUNCTION nfiesta.fn_2p2p_ratio_var(integer, integer) IS 'Function computing ratio and variance using regression estimate. 
Negative min_ssize has error code meaning, see https://gitlab.com/nfiesta/nfiesta_pg/-/wikis/Estimates-Calculation#minimal-sample-size-error-codes for comment.';
