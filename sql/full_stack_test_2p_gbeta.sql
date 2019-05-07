refresh materialized view nfiesta_test.v_ldsity_conf;

insert into nfiesta_test.t_g_beta(aux_conf, r, c, val)
select conf_id, r, c, val 
from (
	select conf_id, clock_timestamp() as t_start, (nfiesta_test.fn_g_beta(conf_id)).*
	from (
		select t_aux_conf.id as conf_id, t_aux_conf.description
		from nfiesta_test.t_aux_conf
		order by id
	) as confs
) as est
;

select aux_conf, count(*), sum(r) as sum_r, sum(c) as sum_c, sum(val) as sum_val 
from nfiesta_test.t_g_beta group by aux_conf
order by aux_conf
;
