refresh materialized view nfiesta_test.v_ldsity_conf;
select *, (nfiesta_test.fn_1p_ratio_var(tec_id, tec_d_id)).* 
	from (select * from nfiesta_test.v_conf_overview where estimate_type_str = '2p_ratio_no_sigma' 
		and param_area <= 43
		/*and conf_id in (533,534)*/
	) as confs;
