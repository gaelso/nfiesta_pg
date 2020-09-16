select * from nfiesta_test.v_aux_total_aac where node_sum != edges_sum;

insert into nfiesta_test.t_aux_total (estimation_cell, aux_total, variable)
values
(1, 100000.2, 9),
(1, 150000.1, 10),
(1, 150000.5, 11);

select * from nfiesta_test.v_aux_total_aac where node_sum != edges_sum;

------------------------------------------

select * from nfiesta_test.v_aux_total_gac where node_sum != edges_sum;
