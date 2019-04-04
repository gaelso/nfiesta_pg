select *, (nfiesta_test.fn_1p_total_var(tec_id)).* 
	from (select * from nfiesta_test.v_conf_overview where estimate_type_str = '1p_total') as confs;
