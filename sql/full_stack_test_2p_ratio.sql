--
-- Copyright 2017, 2019 ÚHÚL
--
-- Licensed under the EUPL, Version 1.2 or – as soon they will be approved by the European Commission - subsequent versions of the EUPL (the "Licence");
-- You may not use this work except in compliance with the Licence.
-- You may obtain a copy of the Licence at:
--
-- https://joinup.ec.europa.eu/software/page/eupl
--
-- Unless required by applicable law or agreed to in writing, software distributed under the Licence is distributed on an "AS IS" basis,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the Licence for the specific language governing permissions and limitations under the Licence.
--

refresh materialized view nfiesta_test.v_ldsity_conf;

insert into nfiesta_test.t_result (estimate_conf, point, var, extension_version, calc_started)
select conf_id, point2p, var2p, version, t_start as calc_started 
from (
	select conf_id, clock_timestamp() as t_start, (nfiesta_test.fn_1p2p_ratio_var(tec_id, tec_d_id)).*
	from (select * from nfiesta_test.v_conf_overview where estimate_type_str = '1p2p_ratio_no_sigma'
		and param_area <= 48
	) as confs
) as est
, (select version from pg_available_extension_versions where name = 'nfiesta' and installed) as extension_version
;

insert into nfiesta_test.t_result (estimate_conf, point, var, extension_version, calc_started)
select conf_id, point2p, var2p, version, t_start as calc_started 
from (
	select conf_id, clock_timestamp() as t_start, (nfiesta_test.fn_2p1p_ratio_var(tec_id, tec_d_id)).*
	from (select * from nfiesta_test.v_conf_overview where estimate_type_str = '2p1p_ratio_no_sigma'
		and param_area <= 48
	) as confs
) as est
, (select version from pg_available_extension_versions where name = 'nfiesta' and installed) as extension_version
;

insert into nfiesta_test.t_result (estimate_conf, point, var, extension_version, calc_started)
select conf_id, point2p, var2p, version, t_start as calc_started 
from (
	select conf_id, clock_timestamp() as t_start, (nfiesta_test.fn_2p2p_ratio_var(tec_id, tec_d_id)).*
	from (select * from nfiesta_test.v_conf_overview where estimate_type_str = '2p2p_ratio_no_sigma'
		and param_area <= 48
	) as confs
) as est
, (select version from pg_available_extension_versions where name = 'nfiesta' and installed) as extension_version
;

select v_conf_overview.conf_id, point, var 
from nfiesta_test.t_result 
inner join nfiesta_test.v_conf_overview on (t_result.estimate_conf = v_conf_overview.conf_id) 
where estimate_type_str in ('1p2p_ratio_no_sigma', '2p1p_ratio_no_sigma', '2p2p_ratio_no_sigma')
order by v_conf_overview.conf_id;
