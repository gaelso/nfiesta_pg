select *, (nfiesta_test.fn_1p_ratio_var(tec_id, tec_d_id)).* 
	from (select * from nfiesta_test.v_conf_overview where estimate_type_str = '1p_ratio' 
	/*and conf_id in (305,306,307)*/
	/*and conf_id in (491,492,493)*/

	) as confs;
