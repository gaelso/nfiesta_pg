insert into nfiesta_test.t_result
	(estimate_conf, point, var, calc_started, extension_version, calc_duration, sampling_units, min_ssize, act_ssize, is_latest)
select
	estimate_conf, point, var, calc_started, extension_version, calc_duration, sampling_units, min_ssize, act_ssize, is_latest
from nfiesta_test.t_result
order by estimate_conf, is_latest, calc_started
limit 5;

update nfiesta_test.t_result set is_latest = false
where t_result.id in (
	select t_result.id from nfiesta_test.t_result
	inner join nfiesta_test.t_estimate_conf ON t_estimate_conf.id = t_result.estimate_conf
	inner join nfiesta_test.t_total_estimate_conf ON t_total_estimate_conf.id = t_estimate_conf.total_estimate_conf
	where t_total_estimate_conf.estimation_cell = 27
);

insert into nfiesta_test.t_result
	(estimate_conf, point, var, calc_started, extension_version, calc_duration, sampling_units, min_ssize, act_ssize, is_latest)
select
	estimate_conf, point, var, calc_started, extension_version, calc_duration, sampling_units, min_ssize, act_ssize, true as is_latest
from nfiesta_test.t_result
where t_result.id in (
	select t_result.id from nfiesta_test.t_result
	inner join nfiesta_test.t_estimate_conf ON t_estimate_conf.id = t_result.estimate_conf
	inner join nfiesta_test.t_total_estimate_conf ON t_total_estimate_conf.id = t_estimate_conf.total_estimate_conf
	where t_total_estimate_conf.estimation_cell = 27
);

update nfiesta_test.t_result set point = point + 16.16
where t_result.id in (
	select t_result.id from nfiesta_test.t_result
	inner join nfiesta_test.t_estimate_conf ON t_estimate_conf.id = t_result.estimate_conf
	inner join nfiesta_test.t_total_estimate_conf ON t_total_estimate_conf.id = t_estimate_conf.total_estimate_conf
	where t_total_estimate_conf.estimation_cell = 27
)
and not is_latest;

select
	estimate_conf, point, var, sampling_units, min_ssize, act_ssize, is_latest
from nfiesta_test.t_result
where t_result.id in (
	select t_result.id from nfiesta_test.t_result
	inner join nfiesta_test.t_estimate_conf ON t_estimate_conf.id = t_result.estimate_conf
	inner join nfiesta_test.t_total_estimate_conf ON t_total_estimate_conf.id = t_estimate_conf.total_estimate_conf
	where t_total_estimate_conf.estimation_cell = 27
)
order by estimate_conf, is_latest, calc_started;
