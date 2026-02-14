-- Copyright 2017, 2024 ÚHÚL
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

/*
tests of API functions for the GUI congiguration of ratios involving GREG-map total estimates
*/

-------------------------------------------------------------------------------------------------------------------------------------------------------
-- tests for fn_api_get_greg_configs4ratio(_estimation_period INT, _estimation_cells INT[], _variables_nom INT[], _variables_denom INT[], _phase_estimate_type_num INT, _phase_estimate_type_denom INT)
-------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------- testing invalid inputs ------------------------------------------------------------------------------
-- test NULL for _estimation_period argument
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(NULL, ARRAY[100], ARRAY[1,2,3], ARRAY[3,3,3], 2, 2);

-- test NULL for _estimation_cell argument
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, NULL, ARRAY[1,2,3], ARRAY[3,3,3], 2, 2);

-- test NULL for _variables_nom argument
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[100], NULL, ARRAY[3,3,3], 2, 2);

-- test NULL for _variables_denom argument
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[100], ARRAY[1,2,3], NULL, 2, 2);

-- test for NULL as an element of _estimation_cell argument
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[100, NULL], ARRAY[1,2,3], ARRAY[3,3,3], 2, 2);
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[NULL]::int[], ARRAY[1,2,3], ARRAY[3,3,3], 2, 2);

-- test for NULL as an element of _variables_nom argument
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[100], ARRAY[1,NULL,3], ARRAY[3,3,3], 2, 2);
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[100], ARRAY[NULL]::int[], ARRAY[3,3,3], 2, 2);

-- test for NULL as an element of _variables_denom argument
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[100], ARRAY[1,2,3], ARRAY[3,3,NULL], 2, 2);
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[100], ARRAY[1,2,3]::int[], ARRAY[NULL]::int[], 2, 2);

-- test if estimation cells belong to one estimation cell collection (adding 1 to the valid array _estimation_cells, 1 
-- belongs to another collection but the same stratum
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[1,44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[1,2,3], ARRAY[3,3,3], 2, 2);

-- test if _variables_nom and _variables_denom have equal lengths
SELECT FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[100], ARRAY[1,2,3], ARRAY[3,3], 2, 2);

-- test NULL for _phase_estimate_type_num argument
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[100], ARRAY[1,2,3], ARRAY[3,3,3], NULL, 2);

-- test NULL for _phase_estimate_type_denom argument
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[100], ARRAY[1,2,3], ARRAY[3,3,3], 2, NULL);

-- test invalid value for _phase_estimate_type_num (not in 1,2,3,4)
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[100], ARRAY[1,2,3], ARRAY[3,3,3], 5, 2);

-- test invalid value for _phase_estimate_type_denom (not in 1,2,3,4)
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[100], ARRAY[1,2,3], ARRAY[3,3,3], 2, 0);

-- test both _phase_estimate_type_num and _phase_estimate_type_denom = 1 (not allowed)
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[100], ARRAY[1,2,3], ARRAY[3,3,3], 1, 1);

------------------------------------------------ testing valid inputs ---------------------------------------------------------------------------------
-- no complete config
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[55,57,69], ARRAY[1,2,3,4], ARRAY[3,3,3,3], 2, 2);

-- two complete configs, one force true, the other false, two param area types: INSPIRE 50x50 km and strata set 
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[55,57,69], ARRAY[1,2,3], ARRAY[3,3,3], 2, 2);
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[100], ARRAY[1,2,3], ARRAY[3,3,3], 2, 2);

-- test with different phase estimate types
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[100], ARRAY[1,2,3], ARRAY[3,3,3], 1, 2);
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[100], ARRAY[1,2,3], ARRAY[3,3,3], 2, 3);
SELECT * FROM nfiesta.fn_api_get_greg_configs4ratio(1, ARRAY[100], ARRAY[1,2,3], ARRAY[3,3,3], 3, 1);

-------------------------------------------------------------------------------------------------------------------------------------------------------
-- tests for function nfiesta.fn_api_save_ratio_config(_total_estimate_conf_numerator INT[], _total_estimate_conf_denominator INT[])
-------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------- testing invalid inputs ------------------------------------------------------------------------------
-- test NULL for _total_estimate_conf_numerator
SELECT * FROM nfiesta.fn_api_save_ratio_config(NULL, ARRAY[1]);

-- test NULL for _total_estimate_conf_denominator
SELECT * FROM nfiesta.fn_api_save_ratio_config(ARRAY[1], NULL);

-- test for NULL as an element of _total_estimate_conf_numerator
SELECT * FROM nfiesta.fn_api_save_ratio_config(ARRAY[1, NULL], ARRAY[1, 2]);
SELECT * FROM nfiesta.fn_api_save_ratio_config(ARRAY[NULL]::INT[], ARRAY[1]);

-- test for NULL as an element of _total_estimate_conf_denominator
SELECT * FROM nfiesta.fn_api_save_ratio_config(ARRAY[1, 2], ARRAY[1, NULL]);
SELECT * FROM nfiesta.fn_api_save_ratio_config(ARRAY[1], ARRAY[NULL]::INT[]);

-- test if _total_estimate_conf_numerator and _total_estimate_conf_denominator have equal lengths
SELECT * FROM nfiesta.fn_api_save_ratio_config(ARRAY[1, 2], ARRAY[1]);

------------------------------------------------ testing valid inputs ---------------------------------------------------------------------------------
-- save configurations of ratios and return array of config ids
SELECT * FROM nfiesta.fn_api_save_ratio_config(ARRAY[1, 1], ARRAY[2, 3]);

-- save single ratio configuration
SELECT * FROM nfiesta.fn_api_save_ratio_config(ARRAY[1], ARRAY[2]);

-- update already existing configuration and return its id
SELECT * FROM nfiesta.fn_api_save_ratio_config(ARRAY[1], ARRAY[2]);
