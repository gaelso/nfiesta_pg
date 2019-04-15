select *, (nfiesta_test.fn_1p_total_var(tec_id)).* 
	from (select * from nfiesta_test.v_conf_overview where estimate_type_str = '1p_total' 
	/*and conf_id in (1,2,3,4)*/
	/*and conf_id in (249,250,251,252)*/
	/*and conf_id in (117, 118, 119, 120)*/
	) as confs;
