--
-- Copyright 2017, 2020 ÚHÚL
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

DROP INDEX uidx__t_total_estimate_conf__all_columns;

CREATE UNIQUE INDEX uidx__t_total_estimate_conf__all_columns ON @extschema@.t_total_estimate_conf
USING btree (estimation_cell, estimate_date_begin, estimate_date_end, target_variable, phase_estimate_type, coalesce(aux_conf,0));

-- <function name="fn_2p_est_configuration" schema="analytical" src="functions/extschema/configuration/fn_2p_est_configuration.sql">
-- </function>

