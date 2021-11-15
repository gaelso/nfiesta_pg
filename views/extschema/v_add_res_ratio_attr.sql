--
-- Copyright 2017, 2021 ÚHÚL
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

create or replace view @extschema@.v_add_res_ratio_attr as
with w_res_cell_var as not materialized (
	select
		t_result.estimate_conf,
		t_result.point,
		t_total_estimate_conf.estimation_cell,
		t_total_estimate_conf.target_variable as t_variable__id,
		c_estimation_period.estimate_date_begin, c_estimation_period.estimate_date_end, 
		array_agg(t_panel2total_2ndph_estimate_conf.panel order by panel) as t_panel2total_2ndph_estimate_conf_panels,
		t_total_estimate_conf.aux_conf, force_synthetic, t_estimate_conf.denominator
	from @extschema@.t_result
	inner join @extschema@.t_estimate_conf ON t_estimate_conf.id = t_result.estimate_conf
	inner join @extschema@.t_total_estimate_conf ON t_total_estimate_conf.id = t_estimate_conf.total_estimate_conf
	inner join @extschema@.c_estimation_period ON c_estimation_period.id = t_total_estimate_conf.estimation_period
	inner join @extschema@.t_panel2total_2ndph_estimate_conf ON t_panel2total_2ndph_estimate_conf.total_estimate_conf = t_total_estimate_conf.id
	where t_estimate_conf.estimate_type = 2
	and t_result.is_latest
	group by 
		t_result.estimate_conf,
		t_result.point,
		t_total_estimate_conf.estimation_cell,
		t_total_estimate_conf.target_variable,
		c_estimation_period.estimate_date_begin, c_estimation_period.estimate_date_end, 
		t_total_estimate_conf.aux_conf, force_synthetic, t_estimate_conf.denominator
)
, w_node_sum as (
	select
		estimation_cell,
		w_res_cell_var.t_variable__id, aux_conf, force_synthetic, denominator,
		estimate_date_begin, estimate_date_end, t_panel2total_2ndph_estimate_conf_panels,
		estimate_conf as node_estimate_confs,
		sum(point) as node_sum,
		hierarchy.node,
		hierarchy.edges as edges_def
	from w_res_cell_var
	inner join @extschema@.v_variable_hierarchy 	as hierarchy on (hierarchy.node = w_res_cell_var.t_variable__id)
	group by estimation_cell, w_res_cell_var.t_variable__id, aux_conf, force_synthetic, estimate_date_begin, estimate_date_end, t_panel2total_2ndph_estimate_conf_panels, estimate_conf, node, edges_def, denominator
	order by estimation_cell, w_res_cell_var.t_variable__id, aux_conf, force_synthetic, estimate_date_begin, estimate_date_end, t_panel2total_2ndph_estimate_conf_panels, estimate_conf, node, edges_def, denominator
)
, w_edge_sum as (
	select
		w_node_sum.estimation_cell,
		w_node_sum.aux_conf,
		w_node_sum.force_synthetic,
		w_node_sum.node_estimate_confs, w_node_sum.denominator,
		w_node_sum.estimate_date_begin, w_node_sum.estimate_date_end, w_node_sum.t_panel2total_2ndph_estimate_conf_panels,
		w_node_sum.node,
		w_node_sum.node_sum,
		w_node_sum.edges_def,
		array_agg(w_res_cell_var.t_variable__id order by w_res_cell_var.t_variable__id) as edges_found,
		array_agg(w_res_cell_var.estimate_conf order by w_res_cell_var.estimate_conf) as edges_estimate_confs,
		sum(w_res_cell_var.point) as edges_sum
	from w_node_sum
	left join w_res_cell_var on (
		w_res_cell_var.estimation_cell = w_node_sum.estimation_cell
		and w_res_cell_var.estimate_date_begin = w_node_sum.estimate_date_begin
		and w_res_cell_var.estimate_date_end = w_node_sum.estimate_date_end
		and w_res_cell_var.t_panel2total_2ndph_estimate_conf_panels = w_node_sum.t_panel2total_2ndph_estimate_conf_panels
		and case when
			w_res_cell_var.aux_conf is null and w_node_sum.aux_conf is null then true
			else w_res_cell_var.aux_conf = w_node_sum.aux_conf end
		and case when
			w_res_cell_var.force_synthetic is null and w_node_sum.force_synthetic is null then true
			else w_res_cell_var.force_synthetic = w_node_sum.force_synthetic end
		and w_res_cell_var.t_variable__id = any(w_node_sum.edges_def)) and w_res_cell_var.denominator = w_node_sum.denominator
	group by w_node_sum.estimation_cell, 
		w_node_sum.aux_conf, w_node_sum.force_synthetic, w_node_sum.node_estimate_confs, w_node_sum.denominator,
		w_node_sum.estimate_date_begin, w_node_sum.estimate_date_end, w_node_sum.t_panel2total_2ndph_estimate_conf_panels,
		w_node_sum.node, w_node_sum.node_sum, w_node_sum.edges_def
)
, w_diff as (
	select
		estimation_cell,
		aux_conf,
		force_synthetic,
		node_estimate_confs	as estimate_conf, denominator,
		node			as variable,
		node_sum		as point_est,
		edges_sum		as point_est_sum,
		edges_def		as variables_def,
		edges_found		as variables_found,
		edges_estimate_confs	as estimate_confs_found,
		case
			when node_sum != 0.0 and edges_sum = 0.0 then 100.0
			when node_sum = 0.0 and edges_sum = 0.0 then 0
			else abs(1 - (node_sum / edges_sum )) * 100.0
		end as diff
	from w_edge_sum
)
select * from w_diff order by diff desc
;

comment on view @extschema@.v_add_res_ratio_attr is
	'View showing ratio estimates attribute additivity (aggregated class estimate should be equal to sum of sub-classes estimates). Hierarchy between aggregated classes and its sub-classes is defined in v_variable_hierarchy.';

comment on column @extschema@.v_add_res_ratio_attr.estimation_cell 	is 'Estimate estimation cell. FKEY to c_estimation_cell.id.';
comment on column @extschema@.v_add_res_ratio_attr.aux_conf 		is 'Estimate auxiliary configuration. FKEY to t_aux_conf.id.';
comment on column @extschema@.v_add_res_ratio_attr.force_synthetic 	is 'Parameter showing whether estimate is forced to be synthetic.';
comment on column @extschema@.v_add_res_ratio_attr.estimate_conf	is 'Estimate configuration id. FKEY to t_estimate_conf.id.';
comment on column @extschema@.v_add_res_ratio_attr.variable		is 'Estimate attribute -- variable. FKEY to t_variable.id.';
comment on column @extschema@.v_add_res_ratio_attr.point_est		is 'Aggregated class point estimate.';
comment on column @extschema@.v_add_res_ratio_attr.point_est_sum	is 'Sum of sub-classes point estimates (belonging to aggregated class).';
comment on column @extschema@.v_add_res_ratio_attr.variables_def	is 'Attributes -- variables defined in hierarchy (v_variable_hierarchy). Array of FKEYs to t_variable.id.';
comment on column @extschema@.v_add_res_ratio_attr.variables_found	is 'Attributes -- variables found in data (t_result). Array of FKEYs to t_variable.id.';
comment on column @extschema@.v_add_res_ratio_attr.estimate_confs_found	is 'Estimate configurations found in data (t_result). Array of FKEYs to t_estimate_donf.id.';
comment on column @extschema@.v_add_res_ratio_attr.diff			is 'Relative difference between aggregated class estimate and sum of sub-classes estimates.';
comment on column @extschema@.v_add_res_ratio_attr.denominator		is 'Estimate configuration id of denominator. FKEY to t_total_estimate_conf.id.';

GRANT SELECT ON TABLE @extschema@.v_add_res_ratio_attr TO PUBLIC;
