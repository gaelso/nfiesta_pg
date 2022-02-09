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

--"CREATE ROLE adm_nfiesta; CREATE ROLE app_nfiesta; CREATE ROLE app_nfiesta_manager;"

/*
WITH w_objects AS (
	SELECT unnest(extconfig)::regclass obj_names FROM pg_extension WHERE extname = 'nfiesta'
)
SELECT
	format('GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE %s TO app_nfiesta;' , obj_names)
FROM w_objects
WHERE obj_names::text NOT LIKE '%_seq'
UNION ALL
SELECT
	format('GRANT USAGE, SELECT, UPDATE ON SEQUENCE %s TO app_nfiesta;' , obj_names)
FROM w_objects
WHERE obj_names::text LIKE '%_seq'
;
*/
--:r !psql -d contrib_regression_data -f nfiesta--2.7.0--2.7.1.sql --no-psqlrc -qAt

GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.c_area_domain TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.c_area_domain_category TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.c_auxiliary_variable TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.c_auxiliary_variable_category TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.c_estimation_cell TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.c_estimation_cell_collection TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.c_param_area_type TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.c_state_or_change TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.c_sub_population TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.c_sub_population_category TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.c_target_variable TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.c_variable_type TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.cm_cell2param_area_mapping TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.cm_plot2cell_mapping TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.cm_plot2param_area_mapping TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.f_a_cell TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.f_a_param_area TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.t_aux_conf TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.t_aux_total TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.t_auxiliary_data TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.t_estimate_conf TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.t_g_beta TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.t_model TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.t_model_variables TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.t_panel2aux_conf TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.t_panel2total_1stph_estimate_conf TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.t_panel2total_2ndph_estimate_conf TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.t_result TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.t_target_data TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.t_total_estimate_conf TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.t_variable TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.t_variable_hierarchy TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.t_estimation_cell_hierarchy TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.t_available_datasets TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.cm_tvariable2variable_type TO app_nfiesta;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE nfiesta_test.t_stratum_in_estimation_cell TO app_nfiesta;

GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.c_area_domain_category_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.c_area_domain_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.c_auxiliary_variable_category_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.c_auxiliary_variable_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.c_estimation_cell_collection_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.c_estimation_cell_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.c_param_area_type_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.c_state_or_change_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.c_sub_population_category_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.c_sub_population_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.c_target_variable_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.c_variable_type_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.cm_cell2param_area_mapping_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.cm_plot2cell_mapping_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.cm_plot2param_area_mapping_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.f_a_cell_gid_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.f_a_param_area_gid_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.t_aux_conf_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.t_aux_total_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.t_auxiliary_data_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.t_estimate_conf_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.t_g_beta_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.t_model_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.t_model_variables_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.t_panel2aux_conf_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.t_panel2total_1stph_estimate_conf_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.t_panel2total_2ndph_estimate_conf_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.t_result_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.t_target_data_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.t_total_estimate_conf_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.t_variable_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.t_variable_hierarchy_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.t_estimation_cell_hierarchy_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.t_available_datasets_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.cm_tvariable2variable_type_id_seq TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE nfiesta_test.t_stratum_in_estimation_cell_id_seq TO app_nfiesta;
