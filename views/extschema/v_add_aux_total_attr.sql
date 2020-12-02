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
with w_auxtotal_cell_var as not materialized (
	select
		t_aux_total.estimation_cell,
		t_aux_total.aux_total,
		t_aux_total.variable
	from @extschema@.t_aux_total
	where t_aux_total.is_latest
)
, w_node_sum as (
	select
		estimation_cell,
		variable,
		sum(aux_total) as node_sum
	from w_auxtotal_cell_var
	inner join @extschema@.v_variable_hierarchy as hierarchy on (hierarchy.node = w_auxtotal_cell_var.variable)
	group by estimation_cell, variable
	order by estimation_cell, variable
)
, w_edge_sum as (
	select
		w_node_sum.estimation_cell,
		hierarchy.node,
		w_node_sum.node_sum,
		hierarchy.edges as edges_def,
		array_agg(w_auxtotal_cell_var.variable order by w_auxtotal_cell_var.variable) as edges_found,
		sum(w_auxtotal_cell_var.aux_total) as edges_sum

	from w_node_sum
	inner join @extschema@.v_variable_hierarchy as hierarchy on (hierarchy.node = w_node_sum.variable)
	left join w_auxtotal_cell_var on (
		w_auxtotal_cell_var.estimation_cell = w_node_sum.estimation_cell
		and w_auxtotal_cell_var.variable = any(hierarchy.edges))
	group by w_node_sum.estimation_cell, hierarchy.node, w_node_sum.node_sum, hierarchy.edges
)
, w_diff as (
	select
		estimation_cell,
		node,
		node_sum,
		edges_def,
		edges_found,
		edges_sum,
		case
			when node_sum != 0.0 and edges_sum = 0.0 then 100.0
			when node_sum = 0.0 and edges_sum = 0.0 then 0
			else abs(1 - (node_sum / edges_sum )) * 100.0
		end as diff
	from w_edge_sum
)
select * from w_diff order by diff desc
;
