--
-- Copyright 2017, 2022 ÚHÚL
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

SELECT nfiesta.fn_api_save_g_beta(NULL::int);

SELECT id, nfiesta.fn_api_save_g_beta(id)
FROM nfiesta.t_aux_conf
WHERE id NOT IN (29,43)
ORDER BY id;

SELECT id, nfiesta.fn_api_save_g_beta(id, true)
FROM nfiesta.t_aux_conf
WHERE id = 1
ORDER BY id;

SELECT id, nfiesta.fn_api_save_g_beta(id, false)
FROM nfiesta.t_aux_conf
WHERE id = 1
ORDER BY id;

select aux_conf, count(*), sum(variable) as sum_r, sum(cluster) as sum_c, round(sum(val)::numeric, 10) as sum_val
from nfiesta.t_g_beta group by aux_conf
order by aux_conf
;
