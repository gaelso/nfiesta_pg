-- script for the export of csvs from the database (some kind of reverse ingeneering)

-- temporary views are alive for the current session (not transaction)

CREATE OR REPLACE TEMPORARY VIEW v_strata_sets AS (
	select
		country,
		strata_set,
		label,
		comment
	from nfiesta_test.t_strata_set
	order by country, strata_set);

\COPY (SELECT * FROM v_strata_sets) TO '/builds/nfiesta/nfiesta_pg/sql/csv/strata_sets.csv' DELIMITER ',' CSV HEADER;

CREATE OR REPLACE TEMPORARY VIEW v_strata AS (
	select
		t_strata_set.country,
		t_strata_set.strata_set,
		t_stratum.stratum,
		t_stratum.label,
		--st_asewkt(st_transform(t_stratum.geom, 3035)) as stratum_geometry,
		st_asewkt(st_transform(t_stratum.geom, 5221)) as stratum_geometry,
		area_m2,
		buffered_area_m2,
		t_stratum.comment
	from nfiesta_test.t_stratum
	inner join nfiesta_test.t_strata_set on t_strata_set.id = t_stratum.strata_set
	order by country, strata_set, stratum);
 
\COPY (SELECT * FROM v_strata) TO '/builds/nfiesta/nfiesta_pg/sql/csv/strata.csv' DELIMITER ',' CSV HEADER;

CREATE OR REPLACE TEMPORARY VIEW v_cluster_configurations AS (
	select
		c_country.id as country,
		t_cluster_configuration.cluster_configuration,
		t_cluster_configuration.label,
		t_cluster_configuration.cluster_design,
		t_cluster_configuration.cluster_rotation,
		st_astext(t_cluster_configuration.geom) as cluster_geom,
		t_cluster_configuration.comment
	from nfiesta_test.t_cluster_configuration
	inner join nfiesta_test.t_panel ON t_panel.cluster_configuration = t_cluster_configuration.id
	inner join nfiesta_test.t_stratum ON t_stratum.id = t_panel.stratum
	inner join nfiesta_test.t_strata_set ON t_strata_set.id = t_stratum.strata_set
	inner join nfiesta_test.c_country ON c_country.id = t_strata_set.country
	group by
		c_country.id,
		t_cluster_configuration.cluster_configuration,
		t_cluster_configuration.label,
		t_cluster_configuration.cluster_design,
		t_cluster_configuration.cluster_rotation,
		st_astext(t_cluster_configuration.geom),
		t_cluster_configuration.comment,
		t_cluster_configuration.id
	order by country, cluster_configuration); 

\COPY (SELECT * FROM v_cluster_configurations) TO '/builds/nfiesta/nfiesta_pg/sql/csv/cluster_configurations.csv' DELIMITER ',' CSV HEADER;

CREATE OR REPLACE TEMPORARY VIEW v_panels AS (
	select
		c_country.id as country,
		t_strata_set.strata_set,
		t_stratum.stratum,
		t_panel.panel,
		t_panel.label,
		t_cluster_configuration.cluster_configuration,
		t_panel.plot_count,
		t_panel.comment
	from nfiesta_test.t_cluster_configuration
	inner join nfiesta_test.t_panel ON t_panel.cluster_configuration = t_cluster_configuration.id
	inner join nfiesta_test.t_stratum ON t_stratum.id = t_panel.stratum
	inner join nfiesta_test.t_strata_set ON t_strata_set.id = t_stratum.strata_set
	inner join nfiesta_test.c_country ON c_country.id = t_strata_set.country
	order by country, strata_set, stratum, panel, cluster_configuration); 

\COPY (SELECT * FROM v_panels) TO '/builds/nfiesta/nfiesta_pg/sql/csv/panels.csv' DELIMITER ',' CSV HEADER;

CREATE OR REPLACE TEMPORARY VIEW v_clusters AS (
	select
		c_country.id as country,
		t_strata_set.strata_set,
		t_stratum.stratum,
		t_panel.panel,
		t_cluster.cluster,
		cm_cluster2panel_mapping.sampling_weight,
		t_cluster.comment
	from nfiesta_test.t_panel
	inner join nfiesta_test.cm_cluster2panel_mapping ON cm_cluster2panel_mapping.panel = t_panel.id
	inner join nfiesta_test.t_cluster ON t_cluster.id = cm_cluster2panel_mapping.cluster
	inner join nfiesta_test.t_stratum ON t_stratum.id = t_panel.stratum
	inner join nfiesta_test.t_strata_set ON t_strata_set.id = t_stratum.strata_set
	inner join nfiesta_test.c_country ON c_country.id = t_strata_set.country
	order by country, strata_set, stratum, panel, cluster);
 
\COPY (SELECT * FROM v_clusters) TO '/builds/nfiesta/nfiesta_pg/sql/csv/clusters.csv' DELIMITER ',' CSV HEADER;

CREATE OR REPLACE TEMPORARY VIEW v_plots AS (
	select
		c_country.id as country,
		t_strata_set.strata_set,
		t_stratum.stratum,
		t_panel.panel,
		t_cluster.cluster,
		f_p_plot.plot,
		ST_AsEWKT(f_p_plot.geom) as plot_geometry,
		f_p_plot.coordinates_degraded,
		f_p_plot.comment
	from nfiesta_test.f_p_plot
	inner join nfiesta_test.t_cluster ON t_cluster.id = f_p_plot.cluster
	inner join nfiesta_test.cm_cluster2panel_mapping ON cm_cluster2panel_mapping.cluster = t_cluster.id
	inner join nfiesta_test.t_panel ON t_panel.id = cm_cluster2panel_mapping.panel
	inner join nfiesta_test.t_stratum ON t_stratum.id = t_panel.stratum
	inner join nfiesta_test.t_strata_set ON t_strata_set.id = t_stratum.strata_set
	inner join nfiesta_test.c_country ON c_country.id = t_strata_set.country
	order by country, strata_set, stratum, panel, cluster, plot); 

\COPY (SELECT * FROM v_plots) TO '/builds/nfiesta/nfiesta_pg/sql/csv/plots.csv' DELIMITER ',' CSV HEADER;

CREATE OR REPLACE TEMPORARY VIEW v_inventory_campaigns AS (
	select
		c_country.id as country,
		t_inventory_campaign.inventory as inventory_campaign,
		t_inventory_campaign.label,
		t_inventory_campaign.comment 
	from nfiesta_test.t_inventory_campaign
	inner join nfiesta_test.t_reference_year_set ON t_reference_year_set.inventory_campaign = t_inventory_campaign.id
	inner join nfiesta_test.cm_refyearset2panel_mapping ON cm_refyearset2panel_mapping.reference_year_set = t_reference_year_set.id
	inner join nfiesta_test.t_panel ON t_panel.id = cm_refyearset2panel_mapping.panel
	inner join nfiesta_test.t_stratum ON t_stratum.id = t_panel.stratum
	inner join nfiesta_test.t_strata_set ON t_strata_set.id = t_stratum.strata_set
	inner join nfiesta_test.c_country ON c_country.id = t_strata_set.country
	group by
		c_country.id,
		t_inventory_campaign.inventory,
		t_inventory_campaign.label,
		t_inventory_campaign.comment
	order by country, t_inventory_campaign.inventory); 

\COPY (SELECT * FROM v_inventory_campaigns) TO '/builds/nfiesta/nfiesta_pg/sql/csv/inventory_campaigns.csv' DELIMITER ',' CSV HEADER;

CREATE OR REPLACE TEMPORARY VIEW v_reference_year_sets AS (
	select
		c_country.id as country,
		t_inventory_campaign.inventory as inventory_campaign,
		t_reference_year_set.reference_year_set,
		t_reference_year_set.label,
		t_reference_year_set.reference_date_begin,
		t_reference_year_set.reference_date_end,
		t_reference_year_set.comment
	from nfiesta_test.t_inventory_campaign
	inner join nfiesta_test.t_reference_year_set ON t_reference_year_set.inventory_campaign = t_inventory_campaign.id
	inner join nfiesta_test.cm_refyearset2panel_mapping ON cm_refyearset2panel_mapping.reference_year_set = t_reference_year_set.id
	inner join nfiesta_test.t_panel ON t_panel.id = cm_refyearset2panel_mapping.panel
	inner join nfiesta_test.t_stratum ON t_stratum.id = t_panel.stratum
	inner join nfiesta_test.t_strata_set ON t_strata_set.id = t_stratum.strata_set
	inner join nfiesta_test.c_country ON c_country.id = t_strata_set.country
	group by
		c_country.id,
		t_inventory_campaign.inventory,
		t_reference_year_set.reference_year_set,
		t_reference_year_set.label,
		t_reference_year_set.reference_date_begin,
		t_reference_year_set.reference_date_end,
		t_reference_year_set.comment
	order by country, t_reference_year_set.reference_year_set); 

\COPY (SELECT * FROM v_reference_year_sets) TO '/builds/nfiesta/nfiesta_pg/sql/csv/reference_year_sets.csv' DELIMITER ',' CSV HEADER;

/*
with w_dates as (
	SELECT row_number() over() as n, date_trunc('day', dates):: date
	FROM generate_series ( '2007-02-01'::timestamp, '2008-04-01'::timestamp, '1 day'::interval) as dates
)
, w_random as (
	select random() as rn,
	count(*) as n
	from w_dates
)
select w_dates.date_trunc
from w_dates, w_random
where w_dates.n = ((w_random.rn * (w_random.n - 1))::int + 1)
;*/

CREATE OR REPLACE TEMPORARY VIEW v_plot_measurement_dates AS (
	select
		c_country.id as country,
		--t_panel.panel,
		--t_inventory_campaign.label as inventory_campaign__label,
		t_reference_year_set.reference_year_set,
		--t_reference_year_set.reference_date_begin, t_reference_year_set.reference_date_end,
		t_cluster.cluster,
		f_p_plot.plot,
		NULL::date as measurement_date,
		NULL::text as comment
		--count (f_p_plot.gid) as plots
	from nfiesta_test.t_reference_year_set
	inner join nfiesta_test.cm_refyearset2panel_mapping ON cm_refyearset2panel_mapping.reference_year_set = t_reference_year_set.id
	inner join nfiesta_test.t_panel ON t_panel.id = cm_refyearset2panel_mapping.panel
	inner join nfiesta_test.t_stratum ON t_stratum.id = t_panel.stratum
	inner join nfiesta_test.t_strata_set ON t_strata_set.id = t_stratum.strata_set
	inner join nfiesta_test.c_country ON c_country.id = t_strata_set.country
	inner join nfiesta_test.t_inventory_campaign ON t_inventory_campaign.id = t_reference_year_set.inventory_campaign
	inner join nfiesta_test.cm_cluster2panel_mapping ON t_panel.id = cm_cluster2panel_mapping.panel
	inner join nfiesta_test.t_cluster ON cm_cluster2panel_mapping.cluster = t_cluster.id
	inner join nfiesta_test.f_p_plot ON t_cluster.id = f_p_plot.cluster
	--group by c_country.id, t_panel.panel, t_inventory_campaign.label, t_reference_year_set.reference_year_set--, t_reference_year_set.reference_date_begin, t_reference_year_set.reference_date_end
	order by t_inventory_campaign.inventory, t_panel.panel, t_cluster.cluster, f_p_plot.plot);
 
\COPY (SELECT * FROM v_plot_measurement_dates) TO '/builds/nfiesta/nfiesta_pg/sql/csv/plot_measurement_dates.csv' DELIMITER ',' CSV HEADER;

CREATE OR REPLACE TEMPORARY VIEW v_plot_cell_associations AS (
	select
		c_country.id as country,
		t_strata_set.strata_set,
		t_stratum.stratum,
		t_panel.panel,
		t_cluster.cluster,
		f_p_plot.plot,
		c_estimation_cell_collection.label as estimation_cell_collection,
		c_estimation_cell.label as estimation_cell,
		NULL::text as comment
	from nfiesta_test.f_p_plot
	inner join nfiesta_test.t_cluster ON t_cluster.id = f_p_plot.cluster
	inner join nfiesta_test.cm_cluster2panel_mapping ON cm_cluster2panel_mapping.cluster = t_cluster.id
	inner join nfiesta_test.t_panel ON t_panel.id = cm_cluster2panel_mapping.panel
	inner join nfiesta_test.t_stratum ON t_stratum.id = t_panel.stratum
	inner join nfiesta_test.t_strata_set ON t_strata_set.id = t_stratum.strata_set
	inner join nfiesta_test.c_country ON c_country.id = t_strata_set.country
	inner join nfiesta_test.cm_plot2cell_mapping ON cm_plot2cell_mapping.plot = f_p_plot.gid
	inner join nfiesta_test.c_estimation_cell ON c_estimation_cell.id = cm_plot2cell_mapping.estimation_cell
	inner join nfiesta_test.c_estimation_cell_collection ON c_estimation_cell_collection.id = c_estimation_cell.estimation_cell_collection
	order by c_country.id, strata_set, stratum, panel, t_cluster.cluster, f_p_plot.plot, c_estimation_cell_collection.id, c_estimation_cell.id); 

\COPY (SELECT * FROM v_plot_cell_associations) TO '/builds/nfiesta/nfiesta_pg/sql/csv/plot_cell_associations.csv' DELIMITER ',' CSV HEADER;

CREATE OR REPLACE TEMPORARY VIEW v_plot_auxiliary_data_before AS (
	WITH w_indb AS (
		SELECT	plot,
			t1.variable,
			value,
			is_latest,
			row_number() OVER (PARTITION BY t1.plot, t1.variable ORDER BY t1.is_latest) AS row_id
		FROM	nfiesta_test.t_auxiliary_data AS t1
	)
	select
		c_country.id as country,
		t_strata_set.strata_set,
		t_stratum.stratum,
		t_panel.panel,
		t_cluster.cluster,
		f_p_plot.plot,
		c_auxiliary_variable.id AS auxiliary_variable,
		c_auxiliary_variable_category.id AS auxiliary_variable_category,
		t_auxiliary_data.value as value,
		NULL::text as comment
	from nfiesta_test.f_p_plot
	inner join nfiesta_test.t_cluster ON t_cluster.id = f_p_plot.cluster
	inner join nfiesta_test.cm_cluster2panel_mapping ON cm_cluster2panel_mapping.cluster = t_cluster.id
	inner join nfiesta_test.t_panel ON t_panel.id = cm_cluster2panel_mapping.panel
	inner join nfiesta_test.t_stratum ON t_stratum.id = t_panel.stratum
	inner join nfiesta_test.t_strata_set ON t_strata_set.id = t_stratum.strata_set
	inner join nfiesta_test.c_country ON c_country.id = t_strata_set.country
	INNER JOIN 	nfiesta_test.t_available_datasets 
	ON 		t_available_datasets.panel = t_panel.id
	LEFT JOIN 	w_indb AS t_auxiliary_data 
	ON 		t_auxiliary_data.plot = f_p_plot.gid AND 
			t_auxiliary_data.row_id = 1 AND 
			t_auxiliary_data.variable = t_available_datasets.variable
	INNER JOIN	nfiesta_test.t_variable ON t_available_datasets.variable = t_variable.id
	INNER JOIN nfiesta_test.c_auxiliary_variable_category ON c_auxiliary_variable_category.id = t_variable.auxiliary_variable_category
	INNER JOIN  nfiesta_test.c_auxiliary_variable ON c_auxiliary_variable.id = c_auxiliary_variable_category.auxiliary_variable
	order by c_country.id, strata_set, stratum, panel, t_cluster.cluster, f_p_plot.plot, c_auxiliary_variable.id, c_auxiliary_variable_category.id);

\COPY (SELECT * FROM v_plot_auxiliary_data_before) TO '/builds/nfiesta/nfiesta_pg/sql/csv/plot_auxiliary_data_before.csv' DELIMITER ',' CSV HEADER;

CREATE OR REPLACE TEMPORARY VIEW v_plot_auxiliary_data AS (
	WITH w_indb AS (
		SELECT	plot,
			t1.variable,
			value,
			is_latest
		FROM	nfiesta_test.t_auxiliary_data AS t1
		WHERE 	is_latest
	)
	select
		c_country.id as country,
		t_strata_set.strata_set,
		t_stratum.stratum,
		t_panel.panel,
		t_cluster.cluster,
		f_p_plot.plot,
		c_auxiliary_variable.id AS auxiliary_variable,
		c_auxiliary_variable_category.id AS auxiliary_variable_category,
		t_auxiliary_data.value as value,
		NULL::text as comment
	from nfiesta_test.f_p_plot
	inner join nfiesta_test.t_cluster ON t_cluster.id = f_p_plot.cluster
	inner join nfiesta_test.cm_cluster2panel_mapping ON cm_cluster2panel_mapping.cluster = t_cluster.id
	inner join nfiesta_test.t_panel ON t_panel.id = cm_cluster2panel_mapping.panel
	inner join nfiesta_test.t_stratum ON t_stratum.id = t_panel.stratum
	inner join nfiesta_test.t_strata_set ON t_strata_set.id = t_stratum.strata_set
	inner join nfiesta_test.c_country ON c_country.id = t_strata_set.country
	INNER JOIN 	nfiesta_test.t_available_datasets 
	ON 		t_available_datasets.panel = t_panel.id
	LEFT JOIN 	w_indb AS t_auxiliary_data 
	ON 		t_auxiliary_data.plot = f_p_plot.gid AND 
			t_auxiliary_data.variable = t_available_datasets.variable
	INNER JOIN	nfiesta_test.t_variable ON t_available_datasets.variable = t_variable.id
	INNER JOIN nfiesta_test.c_auxiliary_variable_category ON c_auxiliary_variable_category.id = t_variable.auxiliary_variable_category
	INNER JOIN  nfiesta_test.c_auxiliary_variable ON c_auxiliary_variable.id = c_auxiliary_variable_category.auxiliary_variable
	order by c_country.id, strata_set, stratum, panel, t_cluster.cluster, f_p_plot.plot, c_auxiliary_variable.id, c_auxiliary_variable_category.id);

\COPY (SELECT * FROM v_plot_auxiliary_data) TO '/builds/nfiesta/nfiesta_pg/sql/csv/plot_auxiliary_data.csv' DELIMITER ',' CSV HEADER;


CREATE OR REPLACE TEMPORARY VIEW v_plot_target_data_before AS (
	WITH w_indb AS (
		SELECT	plot,
			t1.variable,
			t1.reference_year_set,
			value,
			is_latest,
			row_number() OVER (PARTITION BY t1.plot, t1.variable, t1.reference_year_set ORDER BY t1.is_latest) AS row_id
		FROM	nfiesta_test.t_target_data AS t1
	)
	SELECT	t7.country, t7.strata_set, t6.stratum, t5.panel, t3.cluster, t2.plot, 
		t10.target_variable, t9.reference_year_set, t11.sub_population, t11.id AS sub_population_category, t12.area_domain, t12.id AS area_domain_category, 
		coalesce(t1.value,0) AS value, NULL::text AS comment
	FROM	nfiesta_test.f_p_plot AS t2
	INNER JOIN
		nfiesta_test.t_cluster AS t3
	ON	t2.cluster = t3.id
	INNER JOIN
		nfiesta_test.cm_cluster2panel_mapping AS t4
	ON	t3.id = t4.cluster
	INNER JOIN
		nfiesta_test.t_panel AS t5
	ON	t4.panel = t5.id
	INNER JOIN
		nfiesta_test.t_stratum AS t6
	ON	t5.stratum = t6.id
	INNER JOIN
		nfiesta_test.t_strata_set AS t7
	ON	t6.strata_set = t7.id
	INNER JOIN
		nfiesta_test.t_available_datasets AS t8
	ON	t5.id = t8.panel
	INNER JOIN
		nfiesta_test.t_reference_year_set AS t9
	ON	t8.reference_year_set = t9.id
	LEFT JOIN
		w_indb AS t1
	ON	t1.plot = t2.gid AND
		t1.row_id = 1 AND
		t8.variable = t1.variable AND
		t9.id = t1.reference_year_set
	INNER JOIN
		nfiesta_test.t_variable AS t10
	ON	t8.variable = t10.id
	LEFT JOIN
		nfiesta_test.c_sub_population_category AS t11
	ON 	t10.sub_population_category = t11.id
	LEFT JOIN
		nfiesta_test.c_area_domain_category AS t12
	ON	t10.area_domain_category = t12.id
	ORDER BY country, strata_set, stratum, panel, cluster, plot, target_variable, reference_year_set, sub_population_category, area_domain_category);

\COPY (SELECT * FROM  v_plot_target_data_before) TO '/builds/nfiesta/nfiesta_pg/sql/csv/plot_target_data_before.csv' DELIMITER ',' CSV HEADER;

CREATE OR REPLACE TEMPORARY VIEW v_plot_target_data AS (
	WITH w_indb AS (
		SELECT	plot,
			t1.variable,
			t1.reference_year_set,
			value,
			is_latest
		FROM	nfiesta_test.t_target_data AS t1
		WHERE 	is_latest
	)
	SELECT	t7.country, t7.strata_set, t6.stratum, t5.panel, t3.cluster, t2.plot, 
		t10.target_variable, t9.reference_year_set, t11.sub_population, t11.id AS sub_population_category, t12.area_domain, t12.id AS area_domain_category, 
		coalesce(t1.value,0) AS value, NULL::text AS comment
	FROM	nfiesta_test.f_p_plot AS t2
	INNER JOIN
		nfiesta_test.t_cluster AS t3
	ON	t2.cluster = t3.id
	INNER JOIN
		nfiesta_test.cm_cluster2panel_mapping AS t4
	ON	t3.id = t4.cluster
	INNER JOIN
		nfiesta_test.t_panel AS t5
	ON	t4.panel = t5.id
	INNER JOIN
		nfiesta_test.t_stratum AS t6
	ON	t5.stratum = t6.id
	INNER JOIN
		nfiesta_test.t_strata_set AS t7
	ON	t6.strata_set = t7.id
	INNER JOIN
		nfiesta_test.t_available_datasets AS t8
	ON	t5.id = t8.panel
	INNER JOIN
		nfiesta_test.t_reference_year_set AS t9
	ON	t8.reference_year_set = t9.id
	LEFT JOIN
		w_indb AS t1
	ON	t1.plot = t2.gid AND
		t8.variable = t1.variable AND
		t9.id = t1.reference_year_set
	INNER JOIN
		nfiesta_test.t_variable AS t10
	ON	t8.variable = t10.id
	LEFT JOIN
		nfiesta_test.c_sub_population_category AS t11
	ON 	t10.sub_population_category = t11.id
	LEFT JOIN
		nfiesta_test.c_area_domain_category AS t12
	ON	t10.area_domain_category = t12.id
	ORDER BY country, strata_set, stratum, panel, cluster, plot, target_variable, reference_year_set, sub_population_category, area_domain_category);

\COPY (SELECT * FROM  v_plot_target_data) TO '/builds/nfiesta/nfiesta_pg/sql/csv/plot_target_data.csv' DELIMITER ',' CSV HEADER;

--------------------------------------------------------------------
-- for the sake of completness two hierarchy tables based on lookups:
--------------------------------------------------------------------

CREATE OR REPLACE TEMPORARY VIEW v_variable_hierarchy AS (
SELECT
	t2.target_variable, 
	t2.area_domain_category AS area_domain_category_sup, 
	t2.sub_population_category AS sub_population_category_sup, 
	t3.area_domain_category, 
	t3.sub_population_category
FROM
	nfiesta_test.t_variable_hierarchy AS t1
INNER JOIN
	nfiesta_test.t_variable AS t2 ON t1.variable_superior = t2.id
INNER JOIN
	nfiesta_test.t_variable AS t3 ON t1.variable = t3.id
ORDER BY
	target_variable, area_domain_category_sup, sub_population_category_sup, area_domain_category, sub_population_category
);

\COPY (SELECT * FROM  v_variable_hierarchy) TO '/builds/nfiesta/nfiesta_pg/sql/csv/variable_hierarchy.csv' DELIMITER ',' CSV HEADER;

CREATE OR REPLACE TEMPORARY VIEW v_estimation_cell_hierarchy AS (
SELECT
	cell,
	cell_superior
FROM
	nfiesta_test.t_estimation_cell_hierarchy
ORDER BY
	cell, cell_superior
);

\COPY (SELECT * FROM  v_estimation_cell_hierarchy) TO '/builds/nfiesta/nfiesta_pg/sql/csv/estimation_cell_hierarchy.csv' DELIMITER ',' CSV HEADER;

