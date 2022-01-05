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

create or replace view @extschema@.v_add_aux_total_geo as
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
		sum(aux_total) as node_sum,
		hierarchy.node,
		hierarchy.edges as edges_def
	from w_auxtotal_cell_var
	inner join @extschema@.v_estimation_cell_hierarchy	as hierarchy on (hierarchy.node = w_auxtotal_cell_var.estimation_cell)
	group by estimation_cell, variable, node, edges
	order by estimation_cell, variable, node, edges
)
, w_edge_sum as (
	select
		w_node_sum.variable,
		w_node_sum.node,
		w_node_sum.node_sum,
		w_node_sum.edges_def,
		array_agg(w_auxtotal_cell_var.estimation_cell order by w_auxtotal_cell_var.estimation_cell) as edges_found,
		sum(w_auxtotal_cell_var.aux_total) as edges_sum
	from w_node_sum
	left join w_auxtotal_cell_var on (
		w_auxtotal_cell_var.variable = w_node_sum.variable
		and w_auxtotal_cell_var.estimation_cell = any(w_node_sum.edges_def))
	group by w_node_sum.variable, w_node_sum.node, w_node_sum.node_sum, w_node_sum.edges_def
)
, w_diff as (
	select
		variable,
		node		as estimation_cell,
		node_sum	as aux_total,
		edges_sum	as aux_total_sum,
		edges_def	as estimation_cells_def,
		edges_found	as estimation_cells_found,
		case
			when node_sum != 0.0 and edges_sum = 0.0 then 100.0
			when node_sum = 0.0 and edges_sum = 0.0 then 0
			else abs(1 - (node_sum / edges_sum )) * 100.0
		end as diff
	from w_edge_sum
)
select * from w_diff order by diff desc
;

comment on view @extschema@.v_add_aux_total_geo is
	'View showing auxiliary total geographic additivity (aggregated class estimate should be equal to sum of sub-classes estimates). Hierarchy between aggregated classes and its sub-classes is defined in v_estimation_cell_hierarchy.';

comment on column @extschema@.v_add_aux_total_geo.variable			is 'Auxiliary total attribute -- variable. FKEY to t_variable.id.';
comment on column @extschema@.v_add_aux_total_geo.estimation_cell 		is 'Auxiliary total estimation cell. FKEY to c_estimation_cell.id.';
comment on column @extschema@.v_add_aux_total_geo.aux_total			is 'Aggregated class auxiliary total.';
comment on column @extschema@.v_add_aux_total_geo.aux_total_sum			is 'Sum of sub-classes auxiliary total. (belonging to aggregated class).';
comment on column @extschema@.v_add_aux_total_geo.estimation_cells_def		is 'Estimation cells defined in hierarchy (v_estimation_cell_hierarchy). Array of FKEYs to c_estimation_cell.id.';
comment on column @extschema@.v_add_aux_total_geo.estimation_cells_found	is 'Estimation cells found in data (t_result). Array of FKEYs to c_estimation_cell.id.';
comment on column @extschema@.v_add_aux_total_geo.diff				is 'Relative difference between aggregated class auxiliary total and sum of sub-classes auxiliary totals.';

GRANT SELECT ON TABLE @extschema@.v_add_aux_total_geo TO PUBLIC;
