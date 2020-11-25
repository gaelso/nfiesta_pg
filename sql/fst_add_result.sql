select estimation_cell, aux_conf, force_synthetic,
	node, round(node_sum::numeric, 10) as node_sum,
	edges_def, edges_found, round(edges_sum::numeric, 10) as edges_sum,
	round(diff::numeric, 10) as diff
from nfiesta_test.v_add_res_total_attr
where diff > 0.01 or diff is null
order by estimation_cell, aux_conf, force_synthetic, node;

select estimation_cell, variable, aux_conf, force_synthetic,
	node, round(node_sum::numeric, 10) as node_sum,
	edges_def, edges_found, round(edges_sum::numeric, 10) as edges_sum,
	round(diff::numeric, 10) as diff
from nfiesta_test.v_add_res_total_geo
where diff > 0.01 or diff is null
order by estimation_cell, variable, aux_conf, force_synthetic, node;

------------------------------------------

select estimation_cell, aux_conf, force_synthetic, denominator,
	node, round(node_sum::numeric, 10) as node_sum,
	edges_def, edges_found, round(edges_sum::numeric, 10) as edges_sum,
	round(diff::numeric, 10) as diff
from nfiesta_test.v_add_res_ratio_attr
where diff > 0.01 or diff is null
order by estimation_cell, aux_conf, force_synthetic, denominator, node;
