select estimation_cell,
	node, round(node_sum::numeric, 10) as node_sum,
	edges, round(edges_sum::numeric, 10) as edges_sum,
	round(diff::numeric, 10) as diff
from nfiesta_test.v_aux_total_aac where diff > 0.01 or diff is null;

insert into nfiesta_test.t_aux_total (estimation_cell, aux_total, variable)
values
(1, 100000.2, 9),
(1, 150000.1, 10),
(1, 150000.5, 11);

select estimation_cell,
	node, round(node_sum::numeric, 10) as node_sum,
	edges, round(edges_sum::numeric, 10) as edges_sum,
	round(diff::numeric, 10) as diff
from nfiesta_test.v_aux_total_aac where diff > 0.01 or diff is null;

------------------------------------------

select * from nfiesta_test.v_aux_total_gac where diff > 0.0 or diff is null;

select estimation_cell, variable, 
	node, round(node_sum::numeric, 10) as node_sum,
	edges, round(edges_sum::numeric, 10) as edges_sum,
	round(diff::numeric, 10) as diff
from nfiesta_test.v_aux_total_gac where diff > 0.01 or diff is null;
