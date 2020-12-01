select estimation_cell, aux_conf, force_synthetic,
	estimate_conf, variable, round(point_est::numeric, 10) as point_est,
	round(point_est_sum::numeric, 10) as point_est_sum, variables_def, variables_found, estimate_confs_found,
	round(diff::numeric, 10) as diff
from nfiesta_test.v_add_res_total_attr
where diff > 0.01 or diff is null
order by variable, aux_conf, force_synthetic, estimation_cell;

select variable, aux_conf, force_synthetic,
	estimate_conf, estimation_cell, round(point_est::numeric, 10) as point_est,
	round(point_est_sum::numeric, 10) as point_est_sum, estimation_cells_def, estimation_cells_found, estimate_confs_found,
	round(diff::numeric, 10) as diff
from nfiesta_test.v_add_res_total_geo
where diff > 0.01 or diff is null
order by estimation_cell, aux_conf, force_synthetic, variable;

------------------------------------------

select estimation_cell, aux_conf, force_synthetic, denominator,
	estimate_conf, variable, round(point_est::numeric, 10) as point_est,
	round(point_est_sum::numeric, 10) as point_est_sum, variables_def, variables_found, estimate_confs_found,
	round(diff::numeric, 10) as diff
from nfiesta_test.v_add_res_ratio_attr
where diff > 0.01 or diff is null
order by variable, aux_conf, force_synthetic, denominator, estimation_cell;
