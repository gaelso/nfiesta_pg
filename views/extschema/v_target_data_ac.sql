--
-- Copyright 2017, 2020 ÚHÚL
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

create view nfiesta_test.v_target_data_ac as
with w_target_data_variable as not materialized (
	select t_target_data.*, t_variable.id as t_variable__id
	from nfiesta_test.t_target_data
	inner join (select * from nfiesta_test.t_variable where t_variable.auxiliary_variable_category is null) as t_variable on (
			t_target_data.target_variable = t_variable.target_variable and
			case when (t_variable.sub_population_category is not null) then
				t_target_data.sub_population_category = t_variable.sub_population_category
			else t_target_data.sub_population_category is null end and
			case when (t_variable.area_domain_category is not null) then
				t_target_data.area_domain_category = t_variable.area_domain_category
			else t_target_data.area_domain_category is null end
                	)
)
, w_node_sum as (
	select
		plot,
		w_target_data_variable.reference_year_set,
		w_target_data_variable.t_variable__id,
		value as node_sum
	from w_target_data_variable
	inner join nfiesta_test.v_variable_hierarchy on (v_variable_hierarchy.node = w_target_data_variable.t_variable__id)
)
, w_edge_sum as (
	select
		w_node_sum.plot,
		w_node_sum.reference_year_set,
		v_variable_hierarchy.node,
		w_node_sum.node_sum,
		v_variable_hierarchy.edges,
		(select sum(value) as edges_sum
			from w_target_data_variable
			where
				w_target_data_variable.plot = w_node_sum.plot
				and w_target_data_variable.reference_year_set = w_node_sum.reference_year_set
				and w_target_data_variable.t_variable__id = any(v_variable_hierarchy.edges)
		)
	from w_node_sum
	inner join nfiesta_test.v_variable_hierarchy on (v_variable_hierarchy.node = w_node_sum.t_variable__id)
)
select * from w_edge_sum
where node_sum != edges_sum
order by reference_year_set, plot
;
