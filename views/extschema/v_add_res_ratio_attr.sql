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

create view @extschema@.v_add_res_ratio_attr as
with w_result_variable as not materialized (
	select
		t_result.point,
		t_total_estimate_conf.estimation_cell,
		t_total_estimate_conf.target_variable as t_variable__id,
		t_total_estimate_conf.aux_conf, force_synthetic, t_estimate_conf.denominator
	from @extschema@.t_result
	inner join @extschema@.t_estimate_conf ON t_estimate_conf.id = t_result.estimate_conf
	inner join @extschema@.t_total_estimate_conf ON t_total_estimate_conf.id = t_estimate_conf.total_estimate_conf
	where t_estimate_conf.estimate_type = 2
)
, w_node_sum as (
	select
		estimation_cell,
		w_result_variable.t_variable__id, aux_conf, force_synthetic, denominator,
		sum(point) as node_sum
	from w_result_variable
	inner join @extschema@.v_variable_hierarchy on (v_variable_hierarchy.node = w_result_variable.t_variable__id)
	group by estimation_cell, w_result_variable.t_variable__id, aux_conf, force_synthetic, denominator
	order by estimation_cell, w_result_variable.t_variable__id, aux_conf, force_synthetic, denominator
)
, w_edge_sum as (
	select
		w_node_sum.estimation_cell, w_node_sum.aux_conf, w_node_sum.force_synthetic, w_node_sum.denominator,
		v_variable_hierarchy.node,
		w_node_sum.node_sum,
		v_variable_hierarchy.edges as edges_def,
		array_agg(w_result_variable.t_variable__id order by w_result_variable.t_variable__id) as edges_found,
		sum(w_result_variable.point) as edges_sum
	from w_node_sum
	inner join @extschema@.v_variable_hierarchy on (v_variable_hierarchy.node = w_node_sum.t_variable__id)
	left join w_result_variable on (
		w_result_variable.estimation_cell = w_node_sum.estimation_cell
		and case when
			w_result_variable.aux_conf is null and w_node_sum.aux_conf is null then true
			else w_result_variable.aux_conf = w_node_sum.aux_conf end
		and case when
			w_result_variable.force_synthetic is null and w_node_sum.force_synthetic is null then true
			else w_result_variable.force_synthetic = w_node_sum.force_synthetic end
		and w_result_variable.denominator = w_node_sum.denominator
		and w_result_variable.t_variable__id = any(v_variable_hierarchy.edges))
	group by w_node_sum.estimation_cell, w_node_sum.aux_conf, w_node_sum.force_synthetic, w_node_sum.denominator, v_variable_hierarchy.node, w_node_sum.node_sum, v_variable_hierarchy.edges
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
