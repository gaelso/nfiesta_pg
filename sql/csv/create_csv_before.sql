-- script for the export of csvs from the database (some kind of reverse ingeneering)
-- this will export a "first ETL" before firing fst_data_generations
-- after "the second ETL" it is not possible to export "previous state" without
-- specifying some timestamp to which the data should be exported

-- temporary views are alive for the current session (not transaction)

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
		coalesce(t_auxiliary_data.value,0) AS value,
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


