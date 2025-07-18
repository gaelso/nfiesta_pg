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

DROP FUNCTION nfiesta.fn_1p_data(integer);
-- <function name="fn_1p_data" schema="nfiesta" src="functions/extschema/fn_1p_data.sql">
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

-- Function: nfiesta.fn_1p_data(integer)

-- DROP FUNCTION nfiesta.fn_1p_data(integer);

CREATE OR REPLACE FUNCTION nfiesta.fn_1p_data(
    IN conf_id integer
)
  RETURNS TABLE(
	gid bigint,
	cluster integer,
	attribute integer,
	stratum integer,
	plots_per_cluster integer,
	plcount bigint,
	cluster_is_in_cell boolean,
	ldsity_d double precision,
	ldsity_d_plus double precision,
	is_aux boolean,
	is_target boolean,
	geom geometry(MultiPoint),
	ldsity_res_d double precision,
	ldsity_res_d_plus double precision,
	pix double precision,
	sweight_ha double precision,
	DELTA_T__G_beta double precision
) AS
$BODY$
DECLARE
	_complete_query text;
BEGIN
	--------------------------------QUERY--------------------------------
	_complete_query := '
WITH
---------------------------------------------------------
-- Data block
---------------------------------------------------------
w_ldsity_plot AS MATERIALIZED (
	select
		f_p_plot.gid,
		t_total_estimate_conf.id as conf_id,
		t_panel.stratum,
		t_cluster.id as cluster,
		t_panel_refyearset_group.reference_year_set,
		t_panel_refyearset_group.panel,
		cm_cluster2panel_mapping.sampling_weight_ha as sampling_weight,
		t_total_estimate_conf.variable as attribute,
		plots_per_cluster,
		true AS plot_is_in_cell,
		coalesce(tdads.value, 0) as ldsity,
		f_p_plot.geom
	from nfiesta.t_total_estimate_conf
	inner join nfiesta.c_panel_refyearset_group on t_total_estimate_conf.panel_refyearset_group = c_panel_refyearset_group.id AND t_total_estimate_conf.id = ' || conf_id || '
	inner join nfiesta.t_panel_refyearset_group on t_panel_refyearset_group.panel_refyearset_group = c_panel_refyearset_group.id
	inner join sdesign.t_panel ON t_panel.id = t_panel_refyearset_group.panel
	inner join sdesign.cm_cluster2panel_mapping ON cm_cluster2panel_mapping.panel = t_panel.id
	inner join sdesign.t_cluster ON t_cluster.id = cm_cluster2panel_mapping."cluster"
	inner join sdesign.f_p_plot ON f_p_plot."cluster" = t_cluster.id
	inner join sdesign.cm_plot2cluster_config_mapping on f_p_plot.gid = cm_plot2cluster_config_mapping.plot
	inner join sdesign.t_cluster_configuration ON (t_panel.cluster_configuration = t_cluster_configuration.id
											and cm_plot2cluster_config_mapping.cluster_configuration = t_cluster_configuration.id)
	inner join sdesign.t_stratum ON t_panel.stratum = t_stratum.id
	inner join nfiesta.cm_plot2cell_mapping ON (cm_plot2cell_mapping.estimation_cell = t_total_estimate_conf.estimation_cell
											and cm_plot2cell_mapping.plot = f_p_plot.gid)
	left join (	select 
				plot, reference_year_set, variable, value, is_latest
			from nfiesta.t_target_data
			inner join nfiesta.t_available_datasets on (t_target_data.available_datasets = t_available_datasets.id)
		) as tdads on (
			f_p_plot.gid = tdads.plot and
			t_panel_refyearset_group.reference_year_set = tdads.reference_year_set and
			t_total_estimate_conf.variable = tdads.variable and
			tdads.is_latest
		)
)
, w_ldsity_cluster AS MATERIALIZED (
	SELECT
		w_ldsity_plot.conf_id,
		concat(w_ldsity_plot.conf_id, ROW_NUMBER() OVER ())::bigint as gid,
		w_ldsity_plot.cluster,
		w_ldsity_plot.attribute,
		w_ldsity_plot.stratum,
                w_ldsity_plot.panel,
		w_ldsity_plot.plots_per_cluster,
		w_ldsity_plot.sampling_weight,
		count(*) as plcount,
		sum(w_ldsity_plot.plot_is_in_cell::int) > 0 as cluster_is_in_cell,
		sum(w_ldsity_plot.ldsity * plot_is_in_cell::int) / (w_ldsity_plot.plots_per_cluster * count(DISTINCT reference_year_set)::numeric) AS ldsity_D,
		sum(w_ldsity_plot.ldsity) / (w_ldsity_plot.plots_per_cluster * count(DISTINCT reference_year_set)::numeric) AS ldsity_D_plus,
		st_collect(w_ldsity_plot.geom)::geometry(MultiPoint) as geom
	FROM       w_ldsity_plot
	GROUP BY conf_id, stratum, panel, cluster, sampling_weight, plots_per_cluster, attribute
	ORDER BY stratum, cluster, attribute
)
, w_strata_sum AS MATERIALIZED (
	with w_strata as (
		select distinct
			t_panel.stratum,
			t_panel.id as panel_id,
			t_panel.cluster_count as panel_cluster_count
		from nfiesta.t_total_estimate_conf
		inner join nfiesta.t_stratum_in_estimation_cell ON t_stratum_in_estimation_cell.estimation_cell =  t_total_estimate_conf.estimation_cell AND t_total_estimate_conf.id = ' || conf_id || '
		inner join sdesign.t_stratum ON t_stratum.id =  t_stratum_in_estimation_cell.stratum
		inner join nfiesta.t_panel_refyearset_group ON t_panel_refyearset_group.panel_refyearset_group = t_total_estimate_conf.panel_refyearset_group
		inner join sdesign.t_panel ON t_panel.id = t_panel_refyearset_group.panel AND t_panel.stratum = t_stratum_in_estimation_cell.stratum
		inner join sdesign.t_cluster_configuration ON t_cluster_configuration.id = t_panel.cluster_configuration  
	)
	select
		stratum,
		count(panel_id) as nb_panels,
		sum(panel_cluster_count) as nb_sampling_units
	from w_strata
	group by stratum
)
, w_1p_data AS MATERIALIZED (
	select
		w_ldsity_cluster.gid, w_ldsity_cluster.cluster,
		w_ldsity_cluster.attribute, w_ldsity_cluster.stratum, w_ldsity_cluster.plots_per_cluster,
		w_ldsity_cluster.plcount, w_ldsity_cluster.cluster_is_in_cell, w_ldsity_cluster.ldsity_d,
		w_ldsity_cluster.ldsity_d_plus, false::boolean as is_aux, true::boolean as is_target,
		w_ldsity_cluster.geom,
		NULL::double precision as ldsity_res_D, NULL::double precision as ldsity_res_D_plus,
		NULL::double precision as pix,  w_ldsity_cluster.sampling_weight / nb_panels  as sweight_ha, NULL::double precision as DELTA_T__G_beta
	from w_ldsity_cluster
	join w_strata_sum ON w_ldsity_cluster.stratum = w_strata_sum.stratum
)
select * from w_1p_data;
';

	--RAISE NOTICE '%', _complete_query;
	RETURN QUERY EXECUTE _complete_query;
END;
$BODY$
  LANGUAGE plpgsql STABLE
  COST 100
  ROWS 100000;

COMMENT ON FUNCTION nfiesta.fn_1p_data(integer) IS 
'For the input argument corresponding to the id of single-phase total configuration '
'the function prepares data for single-phase total estimator.';

-- </function>

DROP FUNCTION nfiesta.fn_2p_data(integer);
-- <function name="fn_2p_data" schema="nfiesta" src="functions/extschema/fn_2p_data.sql">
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

-- Function: nfiesta.fn_2p_data(integer)

-- DROP FUNCTION nfiesta.fn_2p_data(integer);

CREATE OR REPLACE FUNCTION nfiesta.fn_2p_data(
    IN conf_id integer
)
  RETURNS TABLE(
	gid bigint,
	cluster integer,
	attribute integer,
	stratum integer,
	plots_per_cluster integer,
	plcount bigint,
	cluster_is_in_cell boolean,
	ldsity_d double precision,
	ldsity_d_plus double precision,
	is_aux boolean,
	is_target boolean,
	geom geometry(MultiPoint),
	ldsity_res_d double precision,
	ldsity_res_d_plus double precision,
	pix double precision,
	sweight_ha double precision,
	DELTA_T__G_beta double precision,
	sigma boolean
) AS
$$
begin
--------------------------------QUERY--------------------------------
---------------------------------------------------------
-- Configuration block
---------------------------------------------------------
execute '
create temporary table w_configuration ON COMMIT DROP AS (
	with w_a AS NOT MATERIALIZED (
		select
			t_total_estimate_conf.estimation_cell, t_aux_conf.model, 
			t_aux_conf.sigma, t_total_estimate_conf.force_synthetic, t_aux_conf.param_area,
			array_agg(t_total_estimate_conf.id order by t_total_estimate_conf.variable) as t_total_estimate_conf__id,
			array_agg(t_total_estimate_conf.panel_refyearset_group order by t_total_estimate_conf.variable) as t_total_estimate_conf__panel_refyearset_group,
			array_agg(t_aux_conf.id order by t_total_estimate_conf.variable) as t_aux_conf__id,
			array_agg(t_total_estimate_conf.variable order by t_total_estimate_conf.variable) as target_attributes,
			t_total_estimate_conf.aux_conf
		from nfiesta.t_total_estimate_conf
		inner join nfiesta.t_aux_conf ON t_aux_conf.id = t_total_estimate_conf.aux_conf
		where t_total_estimate_conf.id = $1
		group by t_total_estimate_conf.estimation_cell, t_aux_conf.model, t_aux_conf.sigma, t_total_estimate_conf.force_synthetic,
			t_aux_conf.param_area, t_total_estimate_conf.aux_conf
	)
	select
		t_total_estimate_conf__id[1] as id,
		t_total_estimate_conf__panel_refyearset_group[1] AS panel_refyearset_group,
		t_total_estimate_conf__panel_refyearset_group,
		w_a.t_total_estimate_conf__id, w_a.t_aux_conf__id,
		w_a.param_area, w_a.estimation_cell as cell, w_a.model, w_a.sigma, w_a.force_synthetic,
		array_agg(t_model_variables.variable order by t_model_variables.variable) as aux_attributes, w_a.target_attributes
	from w_a
	inner join nfiesta.t_aux_conf ON t_aux_conf.id = w_a.aux_conf
	inner join nfiesta.t_model ON t_model.id = t_aux_conf.model
	inner join nfiesta.t_model_variables ON t_model_variables.model = t_model.id
	group by w_a.estimation_cell, w_a.model, w_a.sigma, w_a.force_synthetic, w_a.param_area, w_a.target_attributes, 
		w_a.t_total_estimate_conf__id, w_a.t_total_estimate_conf__panel_refyearset_group, w_a.t_aux_conf__id
	order by id limit 1
);' using fn_2p_data.conf_id;
analyze w_configuration;

execute '
create temporary table w_cell_selection ON COMMIT DROP AS (
	SELECT
		w_configuration.id as conf_id,
		estimation_cell as estimation_cell,
		geom
	FROM nfiesta.f_a_cell
	INNER JOIN w_configuration ON (w_configuration.cell = f_a_cell.estimation_cell)
);';
analyze w_cell_selection;

execute '
create temporary table w_plot ON COMMIT DROP as (
WITH
w_param_area_selection AS NOT MATERIALIZED (
	SELECT
		w_configuration.id as conf_id,
		gid as param_area_gid,
		geom
	FROM nfiesta.f_a_param_area
	INNER JOIN w_configuration ON (w_configuration.param_area = f_a_param_area.gid)
)
---------------------------------------------------------
-- Data block
---------------------------------------------------------
, w_plot AS NOT MATERIALIZED (
	select distinct
		f_p_plot.gid, w_configuration.id as conf_id, t_cluster.id as cluster, t_panel.stratum,
		case when w_configuration.force_synthetic = True then False else cm_plot2cell_mapping.id IS NOT NULL end AS plot_is_in_cell,
		t_panel_refyearset_group.reference_year_set as reference_year_set, t_panel_refyearset_group.panel as panel,
		f_p_plot.geom
	from w_configuration
    inner join nfiesta.t_panel_refyearset_group on w_configuration.panel_refyearset_group = t_panel_refyearset_group.panel_refyearset_group
	inner join sdesign.t_panel ON (t_panel.id = t_panel_refyearset_group.panel)
	inner join sdesign.cm_cluster2panel_mapping ON cm_cluster2panel_mapping.panel = t_panel.id
	inner join sdesign.t_cluster ON t_cluster.id = cm_cluster2panel_mapping."cluster"
	inner join sdesign.f_p_plot ON f_p_plot."cluster" = t_cluster.id
	left join nfiesta.cm_plot2cell_mapping ON (cm_plot2cell_mapping.estimation_cell = w_configuration.cell and cm_plot2cell_mapping.plot = f_p_plot.gid)
	inner join nfiesta.cm_plot2param_area_mapping ON (cm_plot2param_area_mapping.param_area = w_configuration.param_area and cm_plot2param_area_mapping.plot = f_p_plot.gid)
)
select * from w_plot
);';
analyze w_plot;

execute '
create temporary table w_ldsity_plot ON COMMIT DROP as (
	with w_plot AS NOT MATERIALIZED (select * from w_plot)
		select
			w_plot.gid,
			w_plot.conf_id,
			w_plot.stratum,
			w_plot.panel,
			w_plot.reference_year_set,
			w_plot.cluster,
			t_variable.id as attribute,
			t_cluster_configuration.plots_per_cluster,
			w_plot.plot_is_in_cell,
			coalesce(adads.value, 0) as ldsity,
			true as is_aux, false as is_target,
			w_plot.geom
		from w_plot as w_plot
		inner join sdesign.cm_plot2cluster_config_mapping on w_plot.gid = cm_plot2cluster_config_mapping.plot
		inner join sdesign.t_cluster_configuration on cm_plot2cluster_config_mapping.cluster_configuration = t_cluster_configuration.id
		inner join w_configuration on w_plot.conf_id = w_configuration.id
		inner join nfiesta.t_variable on t_variable.id = ANY (w_configuration.aux_attributes)
		left join (	select
				plot, variable, value, is_latest
			from nfiesta.t_auxiliary_data 
			inner join nfiesta.t_available_datasets on (t_auxiliary_data.available_datasets = t_available_datasets.id)
		) as adads
		on (
			w_plot.gid = adads.plot and
			t_variable.id = adads.variable and
			adads.is_latest)
	union all
		select
			w_plot.gid,
			w_plot.conf_id,
			w_plot.stratum,
			w_plot.panel,
			w_plot.reference_year_set,
			w_plot.cluster,
			t_variable.id as attribute,
			t_cluster_configuration.plots_per_cluster,
			w_plot.plot_is_in_cell,
			coalesce(tdads.value, 0) as ldsity,
			false as is_aux, true as is_target,
			w_plot.geom
		from w_plot as w_plot
		inner join sdesign.cm_plot2cluster_config_mapping on w_plot.gid = cm_plot2cluster_config_mapping.plot
		inner join sdesign.t_cluster_configuration on cm_plot2cluster_config_mapping.cluster_configuration = t_cluster_configuration.id
		inner join w_configuration on w_plot.conf_id = w_configuration.id
                inner join nfiesta.t_variable on (t_variable.id = ANY (w_configuration.target_attributes))
		left join (	select 
				plot, reference_year_set, variable, value, is_latest 
			from nfiesta.t_target_data 
			inner join nfiesta.t_available_datasets on (t_target_data.available_datasets = t_available_datasets.id)
		) as tdads
		on (
			w_plot.gid = tdads.plot and
			w_plot.reference_year_set = tdads.reference_year_set and
			t_variable.id = tdads.variable and
			tdads.is_latest)
);';
analyze w_ldsity_plot;

execute '
create temporary table w_ldsity_cluster ON COMMIT DROP as (
	SELECT
		w_ldsity_plot.conf_id,
		concat(w_ldsity_plot.conf_id, ROW_NUMBER() OVER ())::bigint as gid,
		w_ldsity_plot.cluster,
		w_ldsity_plot.attribute,
		w_ldsity_plot.stratum,
		w_ldsity_plot.panel,
		w_ldsity_plot.plots_per_cluster,
		count(*) as plcount,
		sum(w_ldsity_plot.plot_is_in_cell::int) > 0 as cluster_is_in_cell,
		sum(w_ldsity_plot.ldsity * plot_is_in_cell::int) / (w_ldsity_plot.plots_per_cluster * count(DISTINCT reference_year_set)::numeric) AS ldsity_D,
		sum(w_ldsity_plot.ldsity) / (w_ldsity_plot.plots_per_cluster * count(DISTINCT reference_year_set)::numeric) AS ldsity_D_plus,
		w_ldsity_plot.is_aux, w_ldsity_plot.is_target,
		st_collect(w_ldsity_plot.geom)::geometry(MultiPoint) as geom
	FROM       w_ldsity_plot
	GROUP BY conf_id, stratum, panel, cluster, plots_per_cluster, attribute, is_aux, is_target
	ORDER BY stratum, cluster, attribute
);';
analyze w_ldsity_cluster;

execute '
create temporary table w_clusters ON COMMIT DROP as (
	select distinct conf_id, stratum, panel, cluster, cluster_is_in_cell from w_ldsity_cluster
);';
analyze w_clusters;

execute '
create temporary table w_strata_sum ON COMMIT DROP as (
	with w_strata as (
		select distinct
			w_configuration.id as conf_id,
			t_stratum.id as f_a_sampling_stratum_gid,
			t_panel.id as panel_id,
			t_panel.cluster_count as panel_cluster_count
		from w_configuration
		inner join nfiesta.t_aux_conf on t_aux_conf.id = ANY (w_configuration.t_aux_conf__id)
		inner join nfiesta.t_panel_refyearset_group ON t_panel_refyearset_group.panel_refyearset_group = t_aux_conf.panel_refyearset_group
		inner join sdesign.t_panel ON t_panel.id = t_panel_refyearset_group.panel
		inner join sdesign.t_cluster_configuration ON t_panel.cluster_configuration = t_cluster_configuration.id
		inner join sdesign.t_stratum ON t_stratum.id = t_panel.stratum
	)
	select
		conf_id, f_a_sampling_stratum_gid,
		count(panel_id) as nb_panels,
		sum(panel_cluster_count) as nb_sampling_units
	from w_strata
	group by conf_id, f_a_sampling_stratum_gid
);';
analyze w_strata_sum;
---------------------------------------------------------
-- Matrix block
---------------------------------------------------------
execute '
create temporary table w_X ON COMMIT DROP AS (
	SELECT
		conf_id,
		attribute AS r,
		cluster AS c,
		ldsity_D as val_D,
		ldsity_D_plus as val
	FROM w_ldsity_cluster
	WHERE is_aux
);';
analyze w_X;

execute '
create temporary table w_Y ON COMMIT DROP AS (
	SELECT
		conf_id,
		attribute AS r,
		cluster AS c,
		ldsity_D as val_D,
		ldsity_D_plus as val
	FROM w_ldsity_cluster
	WHERE is_target
);';
analyze w_Y;

execute '
create temporary table w_pix ON COMMIT DROP as (
with
w_pix AS NOT MATERIALIZED (-------------------------INCLUSION DENSITY PIX
	SELECT
		w_clusters.conf_id,
		w_clusters.stratum,
		w_clusters.cluster,
		1.0 / (cm_cluster2panel_mapping.sampling_weight_ha / nb_panels) as pix,
		cm_cluster2panel_mapping.sampling_weight_ha / nb_panels as sweight_ha
	FROM w_clusters
	INNER JOIN sdesign.cm_cluster2panel_mapping ON (w_clusters.cluster = cm_cluster2panel_mapping.cluster
								and w_clusters.panel = cm_cluster2panel_mapping.panel)
	INNER JOIN w_strata_sum as w_strata_sum ON w_clusters.stratum = w_strata_sum.f_a_sampling_stratum_gid
)
select * from w_pix
);';
analyze w_pix;

execute '
create temporary table w_t_G_beta ON COMMIT DROP as (
        select
                w_configuration.id as conf_id,
                t_g_beta.variable as r, t_g_beta.cluster as c, t_g_beta.val
        from nfiesta.t_g_beta
        inner join w_configuration on (t_g_beta.aux_conf = w_configuration.t_aux_conf__id[1])
	where t_g_beta.is_latest
);';
analyze w_t_G_beta;

execute '
create temporary table w_PI ON COMMIT DROP as (
	SELECT
		conf_id,
		1 as r,
		cluster as c,
		1.0 / pix as val
	from w_pix
	order by r, c
);';
analyze w_PI;

execute '
create temporary table w_DELTA_G_beta ON COMMIT DROP as (
with w_I AS NOT MATERIALIZED (
	SELECT 
		conf_id,
		1 AS r,
		cluster AS c,
		cluster_is_in_cell::int AS val
	FROM	w_clusters
	order by r, c
)
, w_SIGMA AS NOT MATERIALIZED (
	SELECT
		conf_id,
		1 as r,
		cluster as c,
		case when w_configuration.sigma then (plots_per_cluster^2)::float / plcount::float 
		else 1::float end
		as val
	from (select conf_id, cluster, plots_per_cluster, plcount 
		from w_ldsity_cluster 
		group by conf_id, cluster, plots_per_cluster, plcount) as m
	inner join w_configuration on (m.conf_id = w_configuration.id)
	order by r, c
)
, w_SIGMA_PI AS NOT MATERIALIZED (
	SELECT
		A.conf_id,
		1 as r,
		A.c as c,
		A.val * B.val as val
	from w_SIGMA as A 
	inner join w_PI as B on (A.c = B.c and A.conf_id = B.conf_id) 
	order by r, c
)
, w_t_hat AS NOT MATERIALIZED (  -- eq. 18
	select 
		A.conf_id,
		A.r,
		1 AS c,
		sum(A.val_D * B.val * C.val) as val
	from w_X 		AS A 
	inner join w_PI     	AS B 	on (A.c = B.c and A.conf_id = B.conf_id)
	inner join w_I		AS C 	on (A.c = C.c and A.conf_id = C.conf_id)
	group by A.r, A.conf_id
	order by A.r
)
, w_t AS NOT MATERIALIZED (
	with w_aux_total as (
		select estimation_cell as cell, t_variable.id as attribute, aux_total
		from nfiesta.t_aux_total
		inner join nfiesta.t_variable on (t_aux_total.variable = t_variable.id)
		where t_aux_total.is_latest
	)
	, w_aux_ldsity as (
		select distinct conf_id, r as attribute from w_X
	)
	select
		w_cell_selection.conf_id,
		w_aux_total.attribute as r,
		1 as c,
		coalesce(w_aux_total.aux_total,
			nfiesta.fn_raise_notice(
				format(''fn_2p_data.w_t: t_aux_total not found! (conf_id:%s attribute:%s)'',
					w_cell_selection.conf_id,
					w_aux_ldsity.attribute),
				''exception''
			)::int::float
		) as val
	from
	w_aux_ldsity
	inner join w_cell_selection on (w_aux_ldsity.conf_id = w_cell_selection.conf_id)
	left join w_aux_total on (w_aux_ldsity.attribute = w_aux_total.attribute and w_cell_selection.estimation_cell = w_aux_total.cell)
)
, w_DELTA_T AS NOT MATERIALIZED (
	select
		conf_id,
		c as r, 
		r as c, 
		w_t.val - w_t_hat.val as val 
	from w_t 
	inner join w_t_hat using (r, c, conf_id)
)
, w_DELTA_G_beta AS NOT MATERIALIZED (
	select
		A.conf_id,
		A.r,
		B.c, 
		sum(A.val * B.val) as val
	FROM 	w_DELTA_T as A
	inner join w_t_G_beta as B ON (A.c = B.r and A.conf_id = B.conf_id)
	GROUP BY A.r, B.c, A.conf_id
	order by r, c
)
select * from w_DELTA_G_beta
);';
analyze w_DELTA_G_beta;

execute '
create temporary table w_X_beta ON COMMIT DROP as (
with w_Y_T AS NOT MATERIALIZED (
	SELECT
		conf_id,
		c as r,
		r as c,
		val,
		val_D -- used for 1p estimete
	from w_Y
	order by r, c
)
, w_G_PI AS NOT MATERIALIZED (
	select 
		A.conf_id,
		A.r, 
		A.c AS c,
		A.val * B.val as val
	from w_t_G_beta AS A, w_PI AS B 
	where A.c = B.c and A.conf_id = B.conf_id
	order by r, c
)
, w_beta_hat AS NOT MATERIALIZED (
	select
		A.conf_id,
		A.r,
		B.c, 
		sum(A.val * B.val) as val
	FROM w_G_PI as A, w_Y_T as B
	WHERE A.c = B.r and A.conf_id = B.conf_id
	GROUP BY A.r, B.c, A.conf_id
	order by r, c
)
, w_X_plots_T AS NOT MATERIALIZED (
	SELECT conf_id, gid AS r, cluster, attribute AS c, plots_per_cluster, ldsity AS val 
	FROM w_ldsity_plot WHERE is_aux
)
, w_X_beta AS NOT MATERIALIZED (
	select
		A.conf_id,
		A.r,
		B.c, 
		sum(A.val * B.val) as val
	FROM w_X_plots_T as A, w_beta_hat as B
	WHERE A.c = B.r and A.conf_id = B.conf_id
	GROUP BY A.r, B.c, A.conf_id
	order by r, c 
)
select * from w_X_beta
);';
analyze w_X_beta;

execute '
create temporary table w_ldsity_residuals_cluster ON COMMIT DROP as (
with w_Y_plots_T AS NOT MATERIALIZED (
	SELECT conf_id, gid AS r, cluster, attribute AS c, plots_per_cluster, ldsity AS val 
	FROM w_ldsity_plot WHERE is_target
)
, w_residuals_plot AS NOT MATERIALIZED ( -------------------------RESIDUAL LOCAL DENSITY ON TRACT LEVEL
	select
		w_Y_plots_T.conf_id,
		w_Y_plots_T.r AS plot, 
		w_Y_plots_T.c AS attribute, 
		(w_Y_plots_T.val - w_X_beta.val) AS ldsity 
	from w_Y_plots_T 
	INNER JOIN w_X_beta USING (r, c, conf_id)
)
, w_residuals_cluster AS NOT MATERIALIZED (
	with
	w_residuals_plot AS NOT MATERIALIZED (select * from w_residuals_plot),
	w_ldsity_plot AS NOT MATERIALIZED (select * from w_ldsity_plot)
	SELECT
		w_ldsity_plot.conf_id,
		w_ldsity_plot.cluster,
		w_residuals_plot.attribute,
		w_ldsity_plot.stratum,
		w_ldsity_plot.plots_per_cluster,
		count(*) as plcount,
		sum(plot_is_in_cell::int) > 0 as cluster_is_in_cell,
		sum(w_residuals_plot.ldsity * plot_is_in_cell::int)/w_ldsity_plot.plots_per_cluster AS ldsity_res_D, --eq 38
		sum(w_residuals_plot.ldsity)/w_ldsity_plot.plots_per_cluster AS ldsity_res_D_plus -- eq 39
	FROM w_ldsity_plot AS w_ldsity_plot
	INNER JOIN w_residuals_plot AS w_residuals_plot ON w_ldsity_plot.gid = w_residuals_plot.plot AND w_ldsity_plot.attribute = w_residuals_plot.attribute and w_ldsity_plot.conf_id = w_residuals_plot.conf_id
	GROUP BY stratum, w_ldsity_plot.conf_id, w_ldsity_plot.cluster, w_ldsity_plot.plots_per_cluster, w_residuals_plot.attribute
	ORDER BY stratum, w_ldsity_plot.conf_id, w_ldsity_plot.cluster, w_residuals_plot.attribute
)
, w_ldsity_residuals_cluster AS NOT MATERIALIZED (
	select 
		w_ldsity_cluster.conf_id, w_ldsity_cluster.gid, w_ldsity_cluster.cluster, 
		w_ldsity_cluster.attribute, w_ldsity_cluster.stratum, w_ldsity_cluster.plots_per_cluster, 
		w_ldsity_cluster.plcount, w_ldsity_cluster.cluster_is_in_cell, w_ldsity_cluster.ldsity_d, w_ldsity_cluster.ldsity_d_plus, 
		w_ldsity_cluster.is_aux, w_ldsity_cluster.is_target, w_ldsity_cluster.geom,
		w_residuals_cluster.ldsity_res_D, w_residuals_cluster.ldsity_res_D_plus
	from w_ldsity_cluster
	LEFT JOIN w_residuals_cluster USING (conf_id, cluster, attribute, stratum)
)
select * from w_ldsity_residuals_cluster
);';
analyze w_ldsity_residuals_cluster;

--EXPLAIN (ANALYZE, COSTS, VERBOSE, BUFFERS/*, FORMAT JSON*/)
return query execute '
with w_2p_data AS NOT MATERIALIZED (
	with w_ldsity_residuals_cluster AS NOT MATERIALIZED (select * from w_ldsity_residuals_cluster)
	select 
		w_ldsity_residuals_cluster.conf_id, w_ldsity_residuals_cluster.gid, w_ldsity_residuals_cluster.cluster, 
		w_ldsity_residuals_cluster.attribute, w_ldsity_residuals_cluster.stratum, w_ldsity_residuals_cluster.plots_per_cluster, 
		w_ldsity_residuals_cluster.plcount, w_ldsity_residuals_cluster.cluster_is_in_cell, w_ldsity_residuals_cluster.ldsity_d, 
		w_ldsity_residuals_cluster.ldsity_d_plus, 
		w_ldsity_residuals_cluster.is_aux, w_ldsity_residuals_cluster.is_target, w_ldsity_residuals_cluster.geom,
		w_ldsity_residuals_cluster.ldsity_res_D, w_ldsity_residuals_cluster.ldsity_res_D_plus,
		w_pix.pix, w_pix.sweight_ha, w_DELTA_G_beta.val as DELTA_T__G_beta
	from w_ldsity_residuals_cluster
	INNER JOIN w_pix USING (conf_id, cluster, stratum)
	INNER JOIN w_DELTA_G_beta ON (w_pix.conf_id = w_DELTA_G_beta.conf_id and cluster = w_DELTA_G_beta.c)
)
, w_2p_data_sigma AS NOT MATERIALIZED (
	select 
		w_2p_data.gid, w_2p_data.cluster, w_2p_data.attribute, w_2p_data.stratum, w_2p_data.plots_per_cluster, w_2p_data.plcount,
		w_2p_data.cluster_is_in_cell as cluster_is_in_cell, 
		w_2p_data.ldsity_d, w_2p_data.ldsity_d_plus, w_2p_data.is_aux, w_2p_data.is_target,
		w_2p_data.geom, w_2p_data.ldsity_res_d, w_2p_data.ldsity_res_d_plus, w_2p_data.pix, w_2p_data.sweight_ha as sweight_ha, w_2p_data.DELTA_T__G_beta,
		w_configuration.sigma
	from w_2p_data 
	inner join w_configuration on (w_2p_data.conf_id = w_configuration.id)
)
select * from w_2p_data_sigma;';

drop table w_configuration;
drop table w_cell_selection;
drop table w_plot;
drop table w_ldsity_plot;
drop table w_ldsity_cluster;
drop table w_clusters;
drop table w_strata_sum;
drop table w_X;
drop table w_Y;
drop table w_pix;
drop table w_t_G_beta;
drop table w_PI;
drop table w_DELTA_G_beta;
drop table w_X_beta;
drop table w_ldsity_residuals_cluster;
end;
$$
  LANGUAGE plpgsql
  COST 100
  ROWS 100000;

COMMENT ON FUNCTION nfiesta.fn_2p_data(integer) IS 'Function preparing data for regression estimate.';

-- </function>

-- <function name="fn_2p_total_var" schema="nfiesta" src="functions/extschema/fn_2p_total_var.sql">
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

-- Function: nfiesta.fn_2p_total_var(integer)

-- DROP FUNCTION nfiesta.fn_2p_total_var(integer);

CREATE OR REPLACE FUNCTION nfiesta.fn_2p_total_var(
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
		select * from nfiesta.fn_2p_data(' || conf_id || ') where is_target
	)
	, w_I AS MATERIALIZED (
	        SELECT distinct
                        1 AS r,
                        cluster AS c,
                        cluster_is_in_cell::int AS val
                FROM    w_data
                order by r, c
	)
	, w_SIGMA AS MATERIALIZED (
		SELECT distinct
			1 as r,
			cluster as c,
			case when sigma then (plots_per_cluster^2)::float / plcount::float 
			else 1::float end
			as val
		from	w_data
		order by r, c
	)
	, w_PI AS MATERIALIZED (
                SELECT distinct
                        1 as r,
                        cluster as c,
                        1.0 / pix as val
                from w_data
                order by r, c
	)
	, w_SIGMA_PI AS MATERIALIZED (
		SELECT
			1 as r,
			A.c as c,
			A.val * B.val as val
		from w_SIGMA as A inner join w_PI as B on (A.c = B.c) 
		order by r, c
	)
	, w_Y_T AS MATERIALIZED (
                SELECT
                        cluster as r,
                        attribute as c,
                        ldsity_d_plus as val_d_plus,
                        ldsity_d as val_d -- used for 1p estimete
                from w_data
                order by r, c
	)
	, w_total_1p AS MATERIALIZED (
                with w_I_PI AS MATERIALIZED (
                    select 
                        A.r, 
                        A.c AS c,
                        A.val * B.val as val
                        from 
                                   w_I      AS A 
                        inner join w_PI     AS B        on (A.c = B.c)
                        order by r, c
                )
                select
                        A.r,
                        B.c, 
                        sum(A.val * B.val_d) as val
                FROM 
                         w_I_PI as A, w_Y_T as B
                WHERE 
                        A.c = B.r
                GROUP BY
                        A.r, B.c
                order by r, c
	)
	, w_DELTA_T__G_beta AS MATERIALIZED (
			select distinct
			1 AS r,
			cluster as c,
			delta_t__g_beta as val
			from w_data
	)
	, w_correction_2p AS MATERIALIZED (
                with w_DELTA_T__G_beta_PI AS MATERIALIZED (
                    select
                        A.r,
                        A.c AS c,
                        A.val * B.val as val
                        from
                                   w_DELTA_T__G_beta AS A
                        inner join w_PI     AS B        on (A.c = B.c)
                        order by r, c
                )
		select
                        A.r,
                        B.c,
                        sum(A.val * B.val_d_plus) as val
                FROM
                         w_DELTA_T__G_beta_PI as A, w_Y_T as B
                WHERE
                        A.c = B.r
                GROUP BY
                        A.r, B.c
                order by r, c
	)
	, w_total_2p AS MATERIALIZED (
            select
                A.r,
                A.c AS c,
                A.val + B.val as val
                from
                            w_total_1p 		AS A
                inner join  w_correction_2p    	AS B    on (A.c = B.c)
		order by r, c
	)
-------------------------------------------------------------------------------
------------------------------------RESIDUALS----------------------------------
-------------------------------------------------------------------------------
	, w_e AS MATERIALIZED (
                SELECT
                        attribute as r,
                        cluster as c,
                        ldsity_res_d_plus as val_d_plus,
                        ldsity_res_d as val_d
                from w_data
                order by r, c
	)
	, w_I_e AS MATERIALIZED (

                select
                        B.r,
                        B.c,
                        A.val * B.val_D as val -- element-wise product
                FROM
                        w_I as A, w_e as B
                WHERE
                        A.c = B.c
	)
	, w_DELTA_T__G_beta__e AS MATERIALIZED (
                select
                        B.r,
                        B.c,
                        A.val * B.val_D_plus as val -- element-wise product
                FROM
                        w_DELTA_T__G_beta as A, w_e as B
                WHERE
                        A.c = B.c
	)
	, w_PHI AS MATERIALIZED (
            select
                A.r,
                A.c AS c,
                A.val + B.val as val
                from
                            w_I_e        		AS A
                inner join  w_DELTA_T__G_beta__e  	AS B     on (A.r = B.r and A.c = B.c)
		order by r, c
        )
	, w_zeroResidualsTotalTest AS MATERIALIZED (
                select
                        A.r,
                        B.c,
                        sum(A.val * B.val_d_plus) as val
                FROM
                        w_SIGMA_PI as A, (select c as r, r as c, val_d_plus from w_e) as B
                WHERE
                        A.c = B.r
                GROUP BY
                        A.r, B.c
                order by r, c
	)
-------------------------------------------------------------------------------
------------------------------------RESULTS------------------------------------
-------------------------------------------------------------------------------

------------------------------------2p
------------------------------------USING point SQL


------------------------------------2p var using HTC implemented in C function
--DROP EXTENSION htc; CREATE EXTENSION htc;
, w_data_phi AS MATERIALIZED (
	select w_data.*, w_PHI.val as phi from w_data inner join w_PHI on (cluster = c and attribute = r)
) 
, w_strata_sum AS MATERIALIZED (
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
, w_data_agg AS MATERIALIZED (
        with w_agg as (
                SELECT
                        stratum, attribute,
                        array_agg(cluster order by cluster) as cids,
                        array_agg(ldsity_d order by cluster) as ldsitys,
                        array_agg(phi order by cluster) as residuals,
                        array_agg(sweight_ha order by cluster) as sweights
                FROM
                w_data_phi
                group by stratum, attribute order by attribute
        )
        select
                w_agg.stratum, w_agg.attribute, w_strata_sum.nb_sampling_units,
                w_agg.cids, w_agg.ldsitys, w_agg.residuals, w_agg.sweights
        from w_agg join w_strata_sum on (w_agg.stratum = w_strata_sum.t_stratum__id)
)
, w_est1p_stratum AS MATERIALIZED (
        SELECT 
		stratum, attribute, (htc_compute_sweight_ha(coalesce(cids, ARRAY[1]), coalesce(ldsitys, ARRAY[0]), coalesce(sweights, ARRAY[1]), nb_sampling_units::int)).* 
        from w_data_agg
)
, w_est1p AS MATERIALIZED (
	SELECT
	    attribute, sum(total) as point1p, sum(var) AS var1p 
	from w_est1p_stratum group by attribute order by attribute
)
, w_est2p_stratum AS MATERIALIZED (
        SELECT 
		stratum, attribute, (htc_compute_sweight_ha(coalesce(cids, ARRAY[1]), coalesce(residuals, ARRAY[0]), coalesce(sweights, ARRAY[1]), nb_sampling_units::int)).*
        from w_data_agg
)
, w_est2p AS MATERIALIZED (
	SELECT
	    attribute, sum(total) as point_residual, sum(var) AS var2p
	from w_est2p_stratum group by attribute order by attribute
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
		select attribute, sweight_ha as sweight, phi as ldsity from w_data_phi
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
		(select sum(nb_sampling_units)::bigint from w_strata_sum) as act_ssize
	from w_means_sigma 
)
select 
	w_est1p.attribute, 
	w_est1p.point1p,  w_est1p.var1p,
	w_total_2p.val as point2p, w_est2p.var2p,
	w_minssize.min_ssize, w_minssize.act_ssize,
	w_units_json.s_units
from w_est1p
inner join w_est2p on (w_est1p.attribute = w_est2p.attribute)
inner join w_total_2p on (w_est2p.attribute = w_total_2p.c)
inner join w_units_json on (w_est1p.attribute = w_units_json.attribute)
inner join w_minssize on (w_est1p.attribute = w_minssize.attribute)
;
    ';

	--RAISE NOTICE '%', _complete_query;
	RETURN QUERY EXECUTE _complete_query;
END;
$BODY$
  LANGUAGE plpgsql STABLE
;

COMMENT ON FUNCTION nfiesta.fn_2p_total_var(integer) IS 'Function computing total and variance using regression estimate. 
Negative min_ssize has error code meaning, see https://gitlab.com/nfiesta/nfiesta_pg/-/wikis/Estimates-Calculation#minimal-sample-size-error-codes for comment.';

-- </function>

-- <function name="fn_2p2p_ratio_var" schema="nfiesta" src="functions/extschema/fn_2p2p_ratio_var.sql">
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

-- </function>

-- <function name="fn_1p2p_ratio_var" schema="nfiesta" src="functions/extschema/fn_1p2p_ratio_var.sql">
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

-- Function: nfiesta.fn_1p2p_ratio_var(integer, integer)

-- DROP FUNCTION nfiesta.fn_1p2p_ratio_var(integer, integer);

CREATE OR REPLACE FUNCTION nfiesta.fn_1p2p_ratio_var(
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
			gid, cluster, cluster_is_in_cell, stratum, attribute,
			ldsity_d,
			sweight_ha AS sweight_ha 
		from (select (nfiesta.fn_1p_data(nom_conf_id)).* from w_conf) as alldata where is_target
	)
	, w_strata_sum__nom AS MATERIALIZED (
		with w_strata as (
			select distinct
				t_panel.stratum as t_stratum__id,
				t_panel.id as panel_id,
				t_panel.cluster_count as panel_cluster_count
			from nfiesta.t_total_estimate_conf
			inner join nfiesta.t_stratum_in_estimation_cell ON t_stratum_in_estimation_cell.estimation_cell =  t_total_estimate_conf.estimation_cell 
															AND t_total_estimate_conf.id = ' || conf_id || '
			inner join sdesign.t_stratum ON t_stratum.id =  t_stratum_in_estimation_cell.stratum
			inner join nfiesta.t_panel_refyearset_group ON t_panel_refyearset_group.panel_refyearset_group = t_total_estimate_conf.panel_refyearset_group
			inner join sdesign.t_panel ON t_panel.id = t_panel_refyearset_group.panel AND t_panel.stratum = t_stratum_in_estimation_cell.stratum
			inner join sdesign.t_cluster_configuration ON t_cluster_configuration.id = t_panel.cluster_configuration  
		)
		select
			t_stratum__id,
			count(panel_id) as nb_panels,
			sum(panel_cluster_count) as nb_sampling_units
		from w_strata
		group by t_stratum__id
	)
	, w_data_agg__nom  AS MATERIALIZED (
		with w_agg as (
			SELECT
				stratum, attribute,
				array_agg(cluster order by cluster) as cids,
				array_agg(ldsity_d order by cluster) as ldsitys,
				array_agg(sweight_ha order by cluster) as sweights
			FROM
				w_data__nom
				where ldsity_d != 0.0
				group by stratum, attribute
				order by attribute
		)
		select
             w_agg.stratum, w_agg.attribute, w_strata_sum__nom.nb_sampling_units,   
             w_agg.cids, w_agg.ldsitys, w_agg.sweights
        from w_agg join w_strata_sum__nom on (w_agg.stratum = w_strata_sum__nom.t_stratum__id)
	)
	, w_est1p_stratum__nom  AS MATERIALIZED (
		SELECT
			stratum, attribute,
			htc_compute_sweight_ha(coalesce(cids, ARRAY[1]), coalesce(ldsitys, ARRAY[0]), coalesce(sweights, ARRAY[1]), nb_sampling_units::int) as res
		from w_data_agg__nom
	)
	, w_est1p__nom  AS MATERIALIZED (
		SELECT
			conf.attribute,
			coalesce(sum((res).total), 0.0) as point1p, coalesce(sum((res).var), 0.0) AS var1p
		from w_est1p_stratum__nom
		right join (select distinct attribute from w_data__nom) as conf on (w_est1p_stratum__nom.attribute = conf.attribute)
		group by conf.attribute order by conf.attribute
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
        (select attribute, point1p::double precision as total from w_est1p__nom) as nom,
	(select c as attribute, val::double precision as total from w_total_1p__denom) as denom
)
, w_ratio_1p2p AS MATERIALIZED (
        SELECT nom.attribute as c, 
            case when denom.total = 0 then NULL::double precision else nom.total / denom.total end as val,
            denom.total as denom_total from 
        (select attribute, point1p::double precision as total from w_est1p__nom) as nom,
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
            (select * from w_data__nom order by cluster) as nom
            inner join (select cluster, ldsity_d, phi from w_data_phi__denom) as denom using (cluster)
            inner join w_ratio_1p on (nom.attribute = w_ratio_1p.c)
		group by stratum, w_ratio_1p.c order by attribute
	)
    select
		w_agg.stratum, w_agg.attribute, w_strata_sum__nom.nb_sampling_units,   
		w_agg.cids, w_agg.z, w_agg.sweights
	from w_agg join w_strata_sum__nom on (w_agg.stratum = w_strata_sum__nom.t_stratum__id)
)
, w_data_1p2pr_agg AS MATERIALIZED (
    with w_agg as (
        SELECT
	    stratum, w_ratio_1p2p.c as attribute,
            array_agg(cluster order by cluster) as cids,
            array_agg(nom.ldsity_d - denom.phi * w_ratio_1p2p.val order by cluster) as z,
            array_agg(sweight_ha order by cluster) as sweights
        FROM
            (select * from w_data__nom order by cluster) as nom
            inner join (select cluster, ldsity_d_plus, phi from w_data_phi__denom order by cluster) as denom using (cluster)
            inner join w_ratio_1p2p on (nom.attribute = w_ratio_1p2p.c)
		group by stratum, w_ratio_1p2p.c
		order by attribute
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
, w_est1p2pr_stratum AS MATERIALIZED (
	SELECT 
            stratum, attribute, (htc_compute_sweight_ha(coalesce(cids, ARRAY[1]), coalesce(z, ARRAY[0]), coalesce(sweights, ARRAY[1]), nb_sampling_units::int)).* 
	    from w_data_1p2pr_agg
)
, w_est1pr AS MATERIALIZED (
	SELECT
	    attribute, sum(total) as point_residual, sum(var) AS var1p 
	    from w_est1pr_stratum group by attribute order by attribute
)
, w_est1p2pr AS MATERIALIZED (
	SELECT
	    attribute, sum(total) as point_residual, sum(var) AS var1p2p
	    from w_est1p2pr_stratum group by attribute order by attribute
)
, w_1p_ratio_var AS MATERIALIZED (
	select 
            w_est1pr.attribute, 
	    w_ratio_1p.val as point1p, 
            case when denom_total = 0 then NULL::double precision else (1.0 / denom_total^2) * w_est1pr.var1p end as var1p
	    from     	w_est1pr 
	    inner join 	w_ratio_1p on (w_est1pr.attribute = w_ratio_1p.c)
)
, w_1p2p_ratio_var AS MATERIALIZED (
	select 
            w_est1p2pr.attribute, 
	    w_ratio_1p2p.val as point1p2p, 
            case when denom_total = 0 then NULL::double precision else (1.0 / denom_total^2) * w_est1p2pr.var1p2p end as var1p2p
	    from     	w_est1p2pr 
	    inner join 	w_ratio_1p2p on (w_est1p2pr.attribute = w_ratio_1p2p.c)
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
		select attribute, unnest(sweights) as sweight, unnest(z) as ldsity from w_data_1p2pr_agg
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
	w_1p2p_ratio_var.attribute,
	w_1p_ratio_var.point1p, w_1p_ratio_var.var1p,
	w_1p2p_ratio_var.point1p2p, w_1p2p_ratio_var.var1p2p,
	w_minssize.min_ssize, w_minssize.act_ssize,
	w_units_json.s_units
from w_1p2p_ratio_var 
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

COMMENT ON FUNCTION nfiesta.fn_1p2p_ratio_var(integer, integer) IS 'Function computing ratio and variance using regression estimate. 
Negative min_ssize has error code meaning, see https://gitlab.com/nfiesta/nfiesta_pg/-/wikis/Estimates-Calculation#minimal-sample-size-error-codes for comment.';

-- </function>

-- <function name="fn_2p1p_ratio_var" schema="nfiesta" src="functions/extschema/fn_2p1p_ratio_var.sql">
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

-- Function: nfiesta.fn_2p1p_ratio_var(integer, integer)

-- DROP FUNCTION nfiesta.fn_2p1p_ratio_var(integer, integer);

CREATE OR REPLACE FUNCTION nfiesta.fn_2p1p_ratio_var(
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
				w_I_e__nom	AS A
			inner join  w_DELTA_T__G_beta__e__nom  	AS B     on (A.r = B.r and A.c = B.c)
		order by r, c
        )
	, w_data_phi__nom AS MATERIALIZED (
		select w_data__nom.*, w_PHI__nom.val as phi from w_data__nom inner join w_PHI__nom on (cluster = c and attribute = r)
	)
------------------------------------denominator-----------------------------------
    , w_data__denom AS MATERIALIZED (
		select
			gid, cluster, cluster_is_in_cell, stratum, attribute,
			ldsity_d,
			sweight_ha AS sweight_ha
		from (select (nfiesta.fn_1p_data(denom_conf_id)).* from w_conf) as alldata where is_target
	)
	, w_strata_sum__denom AS MATERIALIZED (
		with w_strata as (
			select distinct
				t_panel.stratum as t_stratum__id,
				t_panel.id as panel_id,
				t_panel.cluster_count as panel_cluster_count
			from nfiesta.t_total_estimate_conf
			inner join nfiesta.t_stratum_in_estimation_cell ON t_stratum_in_estimation_cell.estimation_cell =  t_total_estimate_conf.estimation_cell 
															AND t_total_estimate_conf.id = ' || conf_id__denom || '
			inner join sdesign.t_stratum ON t_stratum.id =  t_stratum_in_estimation_cell.stratum
			inner join nfiesta.t_panel_refyearset_group ON t_panel_refyearset_group.panel_refyearset_group = t_total_estimate_conf.panel_refyearset_group
			inner join sdesign.t_panel ON t_panel.id = t_panel_refyearset_group.panel AND t_panel.stratum = t_stratum_in_estimation_cell.stratum
			inner join sdesign.t_cluster_configuration ON t_cluster_configuration.id = t_panel.cluster_configuration  
		)
		select
			t_stratum__id,
			count(panel_id) as nb_panels,
			sum(panel_cluster_count) as nb_sampling_units
		from w_strata
		group by t_stratum__id
	)
	, w_data_agg__denom  AS MATERIALIZED (
		with w_agg as (
			SELECT
				stratum, attribute,
				array_agg(cluster order by cluster) as cids,
				array_agg(ldsity_d order by cluster) as ldsitys,
				array_agg(sweight_ha order by cluster) as sweights
			FROM
				w_data__denom
				where ldsity_d != 0.0
				group by stratum, attribute
				order by attribute
		)
		select
             w_agg.stratum, w_agg.attribute, w_strata_sum__denom.nb_sampling_units,   
             w_agg.cids, w_agg.ldsitys, w_agg.sweights
        from w_agg join w_strata_sum__denom on (w_agg.stratum = w_strata_sum__denom.t_stratum__id)
	)
	, w_est1p_stratum__denom  AS MATERIALIZED (
		SELECT
			stratum, attribute,
			htc_compute_sweight_ha(coalesce(cids, ARRAY[1]), coalesce(ldsitys, ARRAY[0]), coalesce(sweights, ARRAY[1]), nb_sampling_units::int) as res
		from w_data_agg__denom
	)
	, w_est1p__denom  AS MATERIALIZED (
		SELECT
			conf.attribute,
			coalesce(sum((res).total), 0.0) as point1p, coalesce(sum((res).var), 0.0) AS var1p
		from w_est1p_stratum__denom
		right join (select distinct attribute from w_data__denom) as conf on (w_est1p_stratum__denom.attribute = conf.attribute)
		group by conf.attribute order by conf.attribute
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
	(select attribute, point1p::double precision as total from w_est1p__denom) as denom
)
, w_ratio_2p1p AS MATERIALIZED (
        SELECT nom.attribute as c, 
            case when denom.total = 0 then NULL::double precision else nom.total / denom.total end as val,
            denom.total as denom_total from 
        (select c as attribute, val::double precision as total from w_total_2p__nom) as nom,
	(select attribute, point1p::double precision as total from w_est1p__denom) as denom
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
            inner join (select cluster, ldsity_d from w_data__denom) as denom using (cluster)
            inner join w_ratio_1p on (nom.attribute = w_ratio_1p.c)
		group by stratum, w_ratio_1p.c
		order by attribute
	)
	select
		w_agg.stratum, w_agg.attribute, w_strata_sum__nom.nb_sampling_units,   
		w_agg.cids, w_agg.z, w_agg.sweights
	from w_agg join w_strata_sum__nom on (w_agg.stratum = w_strata_sum__nom.t_stratum__id)	
)
, w_data_2p1pr_agg AS MATERIALIZED (
	with w_agg as (
        SELECT
		    stratum, w_ratio_2p1p.c as attribute,
            array_agg(cluster order by cluster) as cids,
            array_agg(nom.phi - denom.ldsity_d * w_ratio_2p1p.val order by cluster) as z,
            array_agg(sweight_ha order by cluster) as sweights
        FROM
            (select * from w_data_phi__nom order by cluster) as nom
            inner join (select cluster, ldsity_d from w_data__denom) as denom using (cluster)
            inner join w_ratio_2p1p on (nom.attribute = w_ratio_2p1p.c)
	group by stratum, w_ratio_2p1p.c 
	order by attribute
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
, w_est2p1pr_stratum AS MATERIALIZED (
	SELECT 
            stratum, attribute, (htc_compute_sweight_ha(coalesce(cids, ARRAY[1]), coalesce(z, ARRAY[0]), coalesce(sweights, ARRAY[1]), nb_sampling_units::int)).* 
	    from w_data_2p1pr_agg
)
, w_est1pr AS MATERIALIZED (
	SELECT
	    attribute, sum(total) as point_residual, sum(var) AS var1p 
	    from w_est1pr_stratum group by attribute order by attribute
)
, w_est2p1pr AS MATERIALIZED (
	SELECT
	    attribute, sum(total) as point_residual, sum(var) AS var2p1p
	    from w_est2p1pr_stratum group by attribute order by attribute
)
, w_1p_ratio_var AS MATERIALIZED (
	select 
            w_est1pr.attribute, 
	    w_ratio_1p.val as point1p, 
            case when denom_total = 0 then NULL::double precision else (1.0 / denom_total^2) * w_est1pr.var1p end as var1p
	    from     	w_est1pr 
	    inner join 	w_ratio_1p on (w_est1pr.attribute = w_ratio_1p.c)
)
, w_2p1p_ratio_var AS MATERIALIZED (
	select 
            w_est2p1pr.attribute, 
	    w_ratio_2p1p.val as point2p1p, 
            case when denom_total = 0 then NULL::double precision else (1.0 / denom_total^2) * w_est2p1pr.var2p1p end as var2p1p
	    from     	w_est2p1pr 
	    inner join 	w_ratio_2p1p on (w_est2p1pr.attribute = w_ratio_2p1p.c)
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
		select attribute, unnest(sweights) as sweight, unnest(z) as ldsity from w_data_2p1pr_agg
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
	w_2p1p_ratio_var.attribute, 
	w_1p_ratio_var.point1p, w_1p_ratio_var.var1p,
	w_2p1p_ratio_var.point2p1p,w_2p1p_ratio_var.var2p1p, 
	w_minssize.min_ssize, w_minssize.act_ssize,
	w_units_json.s_units
from w_2p1p_ratio_var 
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

COMMENT ON FUNCTION nfiesta.fn_2p1p_ratio_var(integer, integer) IS 'Function computing ratio and variance using regression estimate. 
Negative min_ssize has error code meaning, see https://gitlab.com/nfiesta/nfiesta_pg/-/wikis/Estimates-Calculation#minimal-sample-size-error-codes for comment.';

-- </function>