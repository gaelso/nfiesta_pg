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

create view @extschema@.v_add_aux_total_attr as
with w_aux_total_variable as not materialized (
	select t_aux_total.*, t_variable.id as t_variable__id
	from @extschema@.t_aux_total
	inner join @extschema@.t_variable on (t_aux_total.variable = t_variable.id)
)
, w_node_sum as (
	select
		estimation_cell,
		w_aux_total_variable.t_variable__id,
		sum(aux_total) as node_sum
	from w_aux_total_variable
	inner join @extschema@.v_variable_hierarchy on (v_variable_hierarchy.node = w_aux_total_variable.t_variable__id)
	group by estimation_cell, w_aux_total_variable.t_variable__id
)
, w_edge_sum as (
	select
		w_node_sum.estimation_cell,
		v_variable_hierarchy.node,
		w_node_sum.node_sum,
		v_variable_hierarchy.edges as edges_def,
		array_agg(w_aux_total_variable.t_variable__id order by w_aux_total_variable.t_variable__id) as edges_found,
		sum(w_aux_total_variable.aux_total) as edges_sum

	from w_node_sum
	inner join @extschema@.v_variable_hierarchy on (v_variable_hierarchy.node = w_node_sum.t_variable__id)
	left join w_aux_total_variable on (
		w_aux_total_variable.estimation_cell = w_node_sum.estimation_cell
		and w_aux_total_variable.t_variable__id = any(v_variable_hierarchy.edges))
	group by w_node_sum.estimation_cell, v_variable_hierarchy.node, w_node_sum.node_sum, v_variable_hierarchy.edges
)
, w_diff as (
	select
		*,
		case
			when node_sum != 0.0 and edges_sum = 0.0 then 100.0
			when node_sum = 0.0 and edges_sum = 0.0 then 0
			when node_sum is null and edges_sum is null then NULL
			else abs(1 - (node_sum / edges_sum )) * 100.0
		end as diff
	from w_edge_sum
)
select * from w_diff order by diff desc
;
