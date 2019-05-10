refresh materialized view nfiesta_test.v_ldsity_conf;
with w_data as (
	select conf_id, (nfiesta_test.fn_2p_data(tec_id)).*
		from (select * from nfiesta_test.v_conf_overview where estimate_type_str = '2p_total_no_sigma' 
			and param_area <= 48
		) as confs
)
select	conf_id,  
        stratum, attribute, nb_sampling_units, sweight_strata_sum, lambda_d_plus as buffered_area_ha,
        sum(cluster) as cids_sum,
        sum(ldsity_d) as sum__ldsity_d, sum(ldsity_d_plus) as sum__ldsity_d_plus,
	round(sum(ldsity_res_d)::numeric, 5) as sum__ldsity_res_d, round(sum(ldsity_res_d_plus)::numeric, 5) as sum__ldsity_res_d_plus,
        sum(sweight) as sweights_sum,
        sum(sweight_strata_sum / (lambda_d_plus * sweight)) as pix_sum
from w_data group by conf_id, stratum, attribute, nb_sampling_units, sweight_strata_sum, buffered_area_ha order by conf_id, stratum, attribute
;
