select estimation_cell,
	node, round(node_sum::numeric, 10) as node_sum,
	edges_def, edges_found, round(edges_sum::numeric, 10) as edges_sum,
	round(diff::numeric, 10) as diff
from nfiesta_test.v_add_aux_total_attr
where diff > 0.01 or diff is null
order by estimation_cell, node;

insert into nfiesta_test.t_aux_total (estimation_cell, aux_total, variable)
values
(1, 100000.2, 9),
(1, 150000.1, 10),
(1, 150000.5, 11);

select estimation_cell,
	node, round(node_sum::numeric, 10) as node_sum,
	edges_def, edges_found, round(edges_sum::numeric, 10) as edges_sum,
	round(diff::numeric, 10) as diff
from nfiesta_test.v_add_aux_total_attr
where diff > 0.01 or diff is null
order by estimation_cell, node;

------------------------------------------

select estimation_cell, variable,
	node, round(node_sum::numeric, 10) as node_sum,
	edges_def, edges_found, round(edges_sum::numeric, 10) as edges_sum,
	round(diff::numeric, 10) as diff
from nfiesta_test.v_add_aux_total_geo
where diff > 0.01 or diff is null
order by estimation_cell, variable, node;
