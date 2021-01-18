\copy (
	select
		country,
		strata_set,
		label,
		comment
	from nfiesta_test.t_strata_set
) TO '/builds/nfiesta/nfiesta_pg/sql/csv/strata_sets.csv' DELIMITER ',' CSV HEADER;

\copy (
	select
		t_strata_set.country,
		t_strata_set.strata_set,
		t_stratum.stratum,
		t_stratum.label,
		--st_asewkt(st_transform(t_stratum.geom, 3035)) as stratum_geometry,
		st_asewkt(st_transform(t_stratum.geom, 5221)) as stratum_geometry,
		t_stratum.comment
	from nfiesta_test.t_stratum
	inner join nfiesta_test.t_strata_set on t_strata_set.id = t_stratum.strata_set
) TO '/builds/nfiesta/nfiesta_pg/sql/csv/strata.csv' DELIMITER ',' CSV HEADER;

\copy (
	select
		f_a_cell.estimation_cell,
		st_asewkt(st_transform(f_a_cell.geom, 5221)) as estimation_cell_geometry
	from nfiesta_test.f_a_cell
) TO '/builds/nfiesta/nfiesta_pg/sql/csv/estimation_cell.csv' DELIMITER ',' CSV HEADER;

\copy (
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
	order by t_cluster_configuration.id
) TO '/builds/nfiesta/nfiesta_pg/sql/csv/cluster_configurations.csv' DELIMITER ',' CSV HEADER;

\copy (
	select
		c_country.id as country,
		t_strata_set.strata_set,
		t_stratum.stratum,
		t_panel.panel,
		t_panel.label,
		t_cluster_configuration.cluster_configuration,
		t_panel.comment
	from nfiesta_test.t_cluster_configuration
	inner join nfiesta_test.t_panel ON t_panel.cluster_configuration = t_cluster_configuration.id
	inner join nfiesta_test.t_stratum ON t_stratum.id = t_panel.stratum
	inner join nfiesta_test.t_strata_set ON t_strata_set.id = t_stratum.strata_set
	inner join nfiesta_test.c_country ON c_country.id = t_strata_set.country
) TO '/builds/nfiesta/nfiesta_pg/sql/csv/panels.csv' DELIMITER ',' CSV HEADER
;

\copy (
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
) TO '/builds/nfiesta/nfiesta_pg/sql/csv/clusters.csv' DELIMITER ',' CSV HEADER
;

\copy (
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
) TO '/builds/nfiesta/nfiesta_pg/sql/csv/plots.csv' DELIMITER ',' CSV HEADER
;

\copy (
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
	order by t_inventory_campaign.inventory
) TO '/builds/nfiesta/nfiesta_pg/sql/csv/inventory_campaigns.csv' DELIMITER ',' CSV HEADER
;

\copy (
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
	order by t_reference_year_set.reference_year_set
) TO '/builds/nfiesta/nfiesta_pg/sql/csv/reference_year_sets.csv' DELIMITER ',' CSV HEADER
;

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

\copy (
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
	order by t_inventory_campaign.label, t_panel.panel, t_cluster.cluster, f_p_plot.plot
) TO '/builds/nfiesta/nfiesta_pg/sql/csv/plot_measurement_dates.csv' DELIMITER ',' CSV HEADER
;

\copy (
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
	order by c_country.id, t_cluster.cluster, f_p_plot.plot
) TO '/builds/nfiesta/nfiesta_pg/sql/csv/plot_cell_associations.csv' DELIMITER ',' CSV HEADER
;

\copy (
	select
		c_country.id as country,
		t_strata_set.strata_set,
		t_stratum.stratum,
		t_panel.panel,
		t_cluster.cluster,
		f_p_plot.plot,
		c_auxiliary_variable.label as auxiliary_variable,
		c_auxiliary_variable_category.label as auxiliary_variable_category,
		t_auxiliary_data.value as value,
		NULL::text as comment
	from nfiesta_test.f_p_plot
	inner join nfiesta_test.t_cluster ON t_cluster.id = f_p_plot.cluster
	inner join nfiesta_test.cm_cluster2panel_mapping ON cm_cluster2panel_mapping.cluster = t_cluster.id
	inner join nfiesta_test.t_panel ON t_panel.id = cm_cluster2panel_mapping.panel
	inner join nfiesta_test.t_stratum ON t_stratum.id = t_panel.stratum
	inner join nfiesta_test.t_strata_set ON t_strata_set.id = t_stratum.strata_set
	inner join nfiesta_test.c_country ON c_country.id = t_strata_set.country
	inner join nfiesta_test.t_auxiliary_data ON t_auxiliary_data.plot = f_p_plot.gid
	inner join nfiesta_test.c_auxiliary_variable_category ON c_auxiliary_variable_category.id = t_auxiliary_data.auxiliary_variable_category
	inner join nfiesta_test.c_auxiliary_variable ON c_auxiliary_variable.id = c_auxiliary_variable_category.auxiliary_variable
	order by c_country.id, t_cluster.cluster, f_p_plot.plot, c_auxiliary_variable.label, c_auxiliary_variable_category.label
) TO '/builds/nfiesta/nfiesta_pg/sql/csv/plot_auxiliary_data.csv' DELIMITER ',' CSV HEADER
;

create temporary view v_target_data as(
	select
		c_country.id as country,
		t_strata_set.strata_set,
		t_stratum.stratum,
		t_panel.panel,
		t_cluster.cluster,
		f_p_plot.plot,
		c_target_variable.id as target_variable,
		t_reference_year_set.reference_year_set as reference_year_set,
		c_sub_population.id as sub_population,
		c_sub_population_category.id as sub_population_category,
		c_area_domain.id as area_domain,
		c_area_domain_category.id as area_domain_category,
		t_target_data.value as value,
		NULL::text as comment
	from nfiesta_test.f_p_plot
	inner join nfiesta_test.t_cluster ON t_cluster.id = f_p_plot.cluster
	inner join nfiesta_test.cm_cluster2panel_mapping ON cm_cluster2panel_mapping.cluster = t_cluster.id
	inner join nfiesta_test.t_panel ON t_panel.id = cm_cluster2panel_mapping.panel
	inner join nfiesta_test.t_stratum ON t_stratum.id = t_panel.stratum
	inner join nfiesta_test.t_strata_set ON t_strata_set.id = t_stratum.strata_set
	inner join nfiesta_test.c_country ON c_country.id = t_strata_set.country
	inner join nfiesta_test.t_target_data ON t_target_data.plot = f_p_plot.gid
	inner join nfiesta_test.t_variable ON t_target_data.variable = t_variable.id
	inner join nfiesta_test.c_target_variable ON c_target_variable.id = t_variable.target_variable
	left join nfiesta_test.c_sub_population_category ON c_sub_population_category.id = t_variable.sub_population_category
	left join nfiesta_test.c_sub_population ON c_sub_population_category.sub_population = c_sub_population.id
	left join nfiesta_test.c_area_domain_category ON c_area_domain_category.id = t_variable.area_domain_category
	left join nfiesta_test.c_area_domain ON c_area_domain_category.area_domain = c_area_domain.id
	inner join nfiesta_test.t_reference_year_set ON t_reference_year_set.id = t_target_data.reference_year_set
	order by c_country.id, t_cluster.cluster, f_p_plot.plot
);
\copy (select * from v_target_data) TO '/builds/nfiesta/nfiesta_pg/sql/csv/plot_target_data.csv' DELIMITER ',' CSV HEADER;
