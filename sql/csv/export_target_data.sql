







\COPY (
	select 	c_country.id as country,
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

	inner join nfiesta_test.c_target_variable ON c_target_variable.id = t_target_data.target_variable 
	left join nfiesta_test.c_sub_population_category ON c_sub_population_category.id = t_target_data.sub_population_category 
	left join nfiesta_test.c_sub_population ON c_sub_population_category.sub_population = c_sub_population.id 
	left join nfiesta_test.c_area_domain_category ON c_area_domain_category.id = t_target_data.area_domain_category 
	left join nfiesta_test.c_area_domain ON c_area_domain_category.domain = c_area_domain.id 
	inner join nfiesta_test.t_reference_year_set ON t_reference_year_set.id = t_target_data.reference_year_set 
	order by c_country.id, t_cluster.cluster, f_p_plot.plot

) TO '/home/ivo/git/nfiesta_pg/sql/csv/plot_target_data_id.csv' DELIMITER ',' CSV HEADER;
