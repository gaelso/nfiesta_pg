select * from nfiesta_test.v_res_total_aac where node_sum != edges_sum;
select * from nfiesta_test.v_res_total_gac where node_sum != edges_sum;

------------------------------------------

select * from nfiesta_test.v_res_ratio_aac where node_sum != edges_sum;
