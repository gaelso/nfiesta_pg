with w_data as (
	select conf_id, (nfiesta_test.fn_1p_data(tec_id)).*
		from (select * from nfiesta_test.v_conf_overview where estimate_type_str = '1p_total' 
		/*and conf_id in (1,2,3,4)*/
		/*and conf_id in (249,250,251,252)*/
		) as confs
)
select	conf_id,  
        stratum, attribute, nb_sampling_units, sweight_strata_sum, lambda_d_plus as buffered_area_ha,
        sum(cluster) as cids_sum,
        sum(ldsity_d) as ldsitys_sum,
        sum(sweight) as sweights_sum,
        sum(sweight_strata_sum / (lambda_d_plus * sweight)) as pix_sum
from w_data group by conf_id, stratum, attribute, nb_sampling_units, sweight_strata_sum, buffered_area_ha order by conf_id
;
