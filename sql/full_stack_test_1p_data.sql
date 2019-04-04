with w_data as (
	select conf_id, (nfiesta_test.fn_1p_data(tec_id)).*
		from (select * from nfiesta_test.v_conf_overview where estimate_type_str = '1p_total') as confs
)
select conf_id, count(*), sum(ldsity_d) as sum_ldsity_d, sum(ldsity_d_plus) as sum_ldsity_d_plus, sum(pix) as sum_pix from w_data group by conf_id order by conf_id
;
