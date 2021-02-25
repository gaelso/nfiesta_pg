WITH w AS (
	SELECT
		plot,
		t1.variable,
		t1.reference_year_set,
		/*t3.target_variable,
		t4.sub_population,
		t3.sub_population_category,
		t5.area_domain,
		t3.area_domain_category,
		*/
		value,
		is_latest,
		row_number() OVER (PARTITION BY t1.plot, t1.variable, t1.reference_year_set ORDER BY t1.is_latest) AS row_id
	FROM
		nfiesta_test.t_target_data AS t1
/*	INNER JOIN
		nfiesta_test.t_variable AS t3
	ON
		t1.variable = t3.id
	LEFT JOIN
		nfiesta_test.c_sub_population_category AS t4
	ON 
		t3.sub_population_category = t4.id
	LEFT JOIN
		nfiesta_test.c_area_domain_category AS t5
	ON
		t3.area_domain_category = t5.id
*/
)
SELECT
	t7.country, t7.strata_set, t6.stratum, t5.panel, t3.cluster, t2.plot, 
	t10.target_variable, t9.reference_year_set, t11.sub_population, t11.id AS sub_population_category, t12.area_domain, t12.id AS area_domain_category, 
	coalesce(t1.value,0) AS value, NULL::text AS comment
INTO public.ldsity_export
FROM
	nfiesta_test.f_p_plot AS t2
	--t1.plot = t2.gid AND
	--t1.row_id = 1
INNER JOIN
	nfiesta_test.t_cluster AS t3
ON
	t2.cluster = t3.id
INNER JOIN
	nfiesta_test.cm_cluster2panel_mapping AS t4
ON
	t3.id = t4.cluster
INNER JOIN
	nfiesta_test.t_panel AS t5
ON
	t4.panel = t5.id
INNER JOIN
	nfiesta_test.t_stratum AS t6
ON
	t5.stratum = t6.id
INNER JOIN
	nfiesta_test.t_strata_set AS t7
ON
	t6.strata_set = t7.id
INNER JOIN
	nfiesta_test.t_available_datasets AS t8
ON
	t5.id = t8.panel
INNER JOIN
	nfiesta_test.t_reference_year_set AS t9
ON
	t8.reference_year_set = t9.id
LEFT JOIN
	w AS t1
ON
	t1.plot = t2.gid AND
	t1.row_id = 1 AND
	t8.variable = t1.variable AND
	t9.id = t1.reference_year_set
INNER JOIN
	nfiesta_test.t_variable AS t10
ON
	t8.variable = t10.id
LEFT JOIN
	nfiesta_test.c_sub_population_category AS t11
ON 
	t10.sub_population_category = t11.id
LEFT JOIN
	nfiesta_test.c_area_domain_category AS t12
ON
	t10.area_domain_category = t12.id

ORDER BY --strata_set, stratum, panel, 
cluster, plot, target_variable, reference_year_set, sub_population_category, area_domain_category;


