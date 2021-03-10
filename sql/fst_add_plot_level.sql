select plot, reference_year_set,
	variable, round(ldsity::numeric, 10) as ldsity,
	variables_def, variables_found, round(ldsity_sum::numeric, 10) as ldsity_sum,
	round(diff::numeric, 10) as diff
from nfiesta_test.v_add_plot_target_attr
where diff > 0.01 or diff is null
order by plot, reference_year_set, variable;

update nfiesta_test.t_target_data SET value = 1.13
where plot = 8994 and reference_year_set= 3 and variable=1;

select plot, reference_year_set,
	variable, round(ldsity::numeric, 10) as ldsity,
	variables_def, variables_found, round(ldsity_sum::numeric, 10) as ldsity_sum,
	round(diff::numeric, 10) as diff
from nfiesta_test.v_add_plot_target_attr
where diff > 0.01 or diff is null
order by plot, reference_year_set, variable;

insert into nfiesta_test.c_area_domain values (2, 'land owner', 'just for test');
insert into nfiesta_test.c_area_domain_category values (3, 2, 'LČR', 'just for test');
insert into nfiesta_test.c_area_domain_category values (4, 2, 'NON-LČR', 'just for test');
insert into nfiesta_test.t_variable values (7,1,NULL,3,NULL),(8,1,NULL,4,NULL);
insert into nfiesta_test.t_variable_hierarchy values (3,7,1),(4,8,1);

/*
with w_exist as(
	select panel, reference_year_set, variable, count(*)
	from nfiesta_test.t_target_data
	inner join nfiesta_test.f_p_plot ON f_p_plot.gid = t_target_data.plot
	inner join nfiesta_test.t_cluster ON t_cluster.id = f_p_plot.cluster
	inner join nfiesta_test.cm_cluster2panel_mapping ON cm_cluster2panel_mapping.cluster = t_cluster.id
	group by panel, reference_year_set, variable
)
select cm_refyearset2panel_mapping.*, variable, count
from nfiesta_test.cm_refyearset2panel_mapping
full join w_exist on (cm_refyearset2panel_mapping.panel = w_exist.panel
	and cm_refyearset2panel_mapping.reference_year_set = w_exist.reference_year_set)
 order by panel, reference_year_set, variable;
*/

with w_new as (
	select
		gid, cm_refyearset2panel_mapping.reference_year_set, t_variable.variable
	from nfiesta_test.f_p_plot
	inner join nfiesta_test.t_cluster ON t_cluster.id = f_p_plot.cluster
	inner join nfiesta_test.cm_cluster2panel_mapping ON cm_cluster2panel_mapping.cluster = t_cluster.id
	inner join nfiesta_test.t_panel ON t_panel.id = cm_cluster2panel_mapping.panel
	inner join nfiesta_test.cm_refyearset2panel_mapping ON cm_refyearset2panel_mapping.panel = t_panel.id
	, (values (7), (8)) AS t_variable (variable)
	where t_panel.id = 3 and cm_refyearset2panel_mapping.reference_year_set = 3
)
insert into nfiesta_test.t_target_data (plot, reference_year_set, variable, value)
select w_new.*, coalesce(value, 0) / 2 as value
from w_new
left join nfiesta_test.t_target_data on (t_target_data.plot = w_new.gid and
	t_target_data.reference_year_set = w_new.reference_year_set and
	t_target_data.variable = 1)
;
delete from nfiesta_test.t_target_data where value = 0;
insert into nfiesta_test.t_available_datasets (panel, reference_year_set, variable) values
(3, 3, 7),
(3, 3, 8);

update nfiesta_test.t_target_data set value = 0.8 where plot = 9120 and reference_year_set =3 and variable=7;
update nfiesta_test.t_target_data set value = 0.19 where plot = 9120 and reference_year_set =3 and variable=8;

--set node sum to 0
/*delete from nfiesta_test.t_target_data where plot = 17 and reference_year_set= 2 and variable=1;
insert into nfiesta_test.t_target_data (plot, value, reference_year_set, variable)
values
(17,-1,2,7),
(17,0.99,2,8);*/

select plot, reference_year_set,
	variable, round(ldsity::numeric, 10) as ldsity,
	variables_def, variables_found, round(ldsity_sum::numeric, 10) as ldsity_sum,
	round(diff::numeric, 10) as diff
from nfiesta_test.v_add_plot_target_attr
where diff > 0.01 or diff is null
order by plot, reference_year_set, variable;

------------------------------------------

select plot,
	variable, round(ldsity::numeric, 10) as ldsity,
	variables_def, variables_found, round(ldsity_sum::numeric, 10) as ldsity_sum,
	round(diff::numeric, 10) as diff
from nfiesta_test.v_add_plot_aux_attr
where diff > 0.01 or diff is null
order by plot, variable;

insert into nfiesta_test.c_auxiliary_variable values (2, 'f-a-z', 'forest altitude zone');
insert into nfiesta_test.c_auxiliary_variable_category values (3, 2, 'forest-low', 'forest in lowlands');
insert into nfiesta_test.c_auxiliary_variable_category values (4, 2, 'forest-hi', 'forest in mountains');
insert into nfiesta_test.c_auxiliary_variable_category values (5, 2, 'forest-all', 'without distinction');

insert into nfiesta_test.t_variable values (9,NULL,NULL,NULL,3), (10,NULL,NULL,NULL,4), (11,NULL,NULL,NULL,5);

/*
select t_variable.id as t_variable__id
from nfiesta_test.t_variable
inner join nfiesta_test.c_auxiliary_variable_category ON c_auxiliary_variable_category.id = t_variable.auxiliary_variable_category
where c_auxiliary_variable_category.label = 'forest'
+------------------+
| t_variable__id   |
|------------------|
| 5                |
+------------------+
*/

insert into nfiesta_test.t_variable_hierarchy values (5, 9, 5),(6, 10, 5); -- compare against category from different variable
insert into nfiesta_test.t_variable_hierarchy values (7, 9, 11),(8, 10, 11); -- compare against explicit category "without distinction"

/*
with w_exist as(
	select panel, variable, count(*)
	from nfiesta_test.t_auxiliary_data
	inner join nfiesta_test.f_p_plot on f_p_plot.gid = t_auxiliary_data.plot
	inner join nfiesta_test.t_cluster on t_cluster.id = f_p_plot.cluster
	inner join nfiesta_test.cm_cluster2panel_mapping on cm_cluster2panel_mapping.cluster = t_cluster.id
	group by panel, variable
)
select * from w_exist order by panel, variable;
*/

with w_new as (
	select
		gid, t_variable.variable
	from nfiesta_test.f_p_plot
	inner join nfiesta_test.t_cluster ON t_cluster.id = f_p_plot.cluster
	inner join nfiesta_test.cm_cluster2panel_mapping ON cm_cluster2panel_mapping.cluster = t_cluster.id
	inner join nfiesta_test.t_panel ON t_panel.id = cm_cluster2panel_mapping.panel
	, (values (9), (10), (11)) AS t_variable (variable)
	where t_panel.id = 4
)
insert into nfiesta_test.t_auxiliary_data (plot, variable, value)
select w_new.*,
	case when w_new.variable = 11 then coalesce(t_auxiliary_data.value, 0)
	else coalesce(t_auxiliary_data.value, 0) / 2 end as value
from w_new
left join nfiesta_test.t_auxiliary_data on (t_auxiliary_data.plot = w_new.gid and
	t_auxiliary_data.variable = 5)
;
delete from nfiesta_test.t_auxiliary_data where value = 0;
insert into nfiesta_test.t_available_datasets (panel, reference_year_set, variable) values
(3, NULL, 9),
(3, NULL, 10),
(3, NULL, 11);

update nfiesta_test.t_auxiliary_data set value = 0.7 where plot = 8994 and variable=9;
update nfiesta_test.t_auxiliary_data set value = 0.31 where plot = 8994 and variable=10;
update nfiesta_test.t_auxiliary_data set value = 1.1 where plot = 8994 and variable=11;

select plot,
	variable, round(ldsity::numeric, 10) as ldsity,
	variables_def, variables_found, round(ldsity_sum::numeric, 10) as ldsity_sum,
	round(diff::numeric, 10) as diff
from nfiesta_test.v_add_plot_aux_attr
where diff > 0.01 or diff is null
order by plot, variable;
