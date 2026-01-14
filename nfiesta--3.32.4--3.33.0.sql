--
-- Copyright 2017, 2025 NLI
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
-- 1. add column estimation_cell_collection to t_stratum_in_estimation_cell
ALTER TABLE nfiesta.t_stratum_in_estimation_cell
    ADD COLUMN estimation_cell_collection integer;

ALTER TABLE nfiesta.t_stratum_in_estimation_cell
    ADD CONSTRAINT fkey_t_stratum_in_estimation_cell_estimation_cell_collection
    FOREIGN KEY (estimation_cell_collection)
    REFERENCES nfiesta.c_estimation_cell_collection (id)
    ON UPDATE CASCADE ON DELETE NO ACTION;

CREATE INDEX idx_t_stratum_in_estimation_cell_estimation_cell_collection
    ON nfiesta.t_stratum_in_estimation_cell (estimation_cell_collection);

UPDATE nfiesta.t_stratum_in_estimation_cell
SET estimation_cell_collection = t1.estimation_cell_collection
FROM nfiesta.c_estimation_cell AS t1
WHERE t_stratum_in_estimation_cell.estimation_cell = t1.id;

-- 2. adjust param area columns

drop view if exists nfiesta.v_conf_overview;
ALTER TABLE nfiesta.f_a_param_area RENAME COLUMN param_area_id TO cell;
ALTER TABLE nfiesta.f_a_param_area RENAME COLUMN param_area_code TO estimation_cell;

ALTER TABLE nfiesta.f_a_param_area ALTER COLUMN estimation_cell TYPE integer USING estimation_cell::integer;

ALTER TABLE nfiesta.f_a_param_area ADD CONSTRAINT fkey_f_a_param_area_cell
    FOREIGN KEY (cell)
    REFERENCES nfiesta.f_a_cell (gid)
    ON UPDATE CASCADE ON DELETE NO ACTION;

ALTER TABLE nfiesta.f_a_param_area ADD CONSTRAINT fkey_f_a_param_area_estimation_cell
    FOREIGN KEY (estimation_cell)
    REFERENCES nfiesta.c_estimation_cell (id)
    ON UPDATE CASCADE ON DELETE NO ACTION;

CREATE INDEX idx_f_a_param_area_cell
    ON nfiesta.f_a_param_area (cell);

CREATE INDEX idx_f_a_param_area_estimation_cell
    ON nfiesta.f_a_param_area (estimation_cell);   


-- <function name="fn_api_create_param_area_type" schema="extschema" src="functions/extschema/gui_api/fn_api_create_param_area_type.sql">
-- </function>

-- <function name="fn_2p_est_configuration" schema="extschema" src="functions/extschema/configuration/fn_2p_est_configuration.sql">
-- </function>

-- <function name="fn_api_save_gregmap_total_config" schema="extschema" src="functions/extschema/configuration/fn_api_save_gregmap_total_config.sql">
-- </function>

-- <function name="fn_api_get_wmodels_sigma_paramtypes" schema="extschema" src="functions/extschema/configuration/fn_api_get_wmodels_sigma_paramtypes.sql">
-- </function>

-- <view name="v_conf_overview" schema="extschema" src="views/extschema/v_conf_overview.sql">
-- </view>
