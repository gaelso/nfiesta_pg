--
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
--

/*
tests of API functions for the GUI congiguration of regression estimates
*/

-------------------------------------------------------------------------------------------------------------------------------------------------------
-- tests for function nfiesta.fn_api_get_1pgroups4regtotal(INT, INT[], INT[])
-------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------- testing invalid inputs ------------------------------------------------------------------------------
-- test NULL for _estimation_period argument
SELECT * FROM nfiesta.fn_api_get_1pgroups4regtotal(NULL, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[1,2,3]);

-- test NULL for _estimation_cell argument
SELECT * FROM nfiesta.fn_api_get_1pgroups4regtotal(1, NULL, ARRAY[1,2,3]);

-- test NULL for _variables argument
SELECT * FROM nfiesta.fn_api_get_1pgroups4regtotal(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], NULL);

-- test for NULL as an element of _estimation_cell argument
SELECT * FROM nfiesta.fn_api_get_1pgroups4regtotal(1, ARRAY[44,45,46,47,NULL,49,50,51,52,53,56,57,58,62], ARRAY[1,2,3]);
SELECT * FROM nfiesta.fn_api_get_1pgroups4regtotal(1, ARRAY[NULL], ARRAY[1,2,3]);
SELECT * FROM nfiesta.fn_api_get_1pgroups4regtotal(1, ARRAY[NULL]::int[], ARRAY[1,2,3]);

-- test for NULL as an element of _variables argument
SELECT * FROM nfiesta.fn_api_get_1pgroups4regtotal(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[NULL,2,NULL]);
SELECT * FROM nfiesta.fn_api_get_1pgroups4regtotal(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[NULL]);
SELECT * FROM nfiesta.fn_api_get_1pgroups4regtotal(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[NULL]::int[]);

-- test if estimation cells belong to one estimation cell collection (adding 1 to the valid array _estimation_cells, 1 
-- belongs to another collection but the same stratum
SELECT * FROM nfiesta.fn_api_get_1pgroups4regtotal(1, ARRAY[1,44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[1,2,3]);

------------------------------------------------ testing valid inputs ---------------------------------------------------------------------------------
-- cells of one stratum three variables, complete group
SELECT * FROM nfiesta.fn_api_get_1pgroups4regtotal(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[1,2,3]);

-- cells of one stratum, one variable without configuration added to three with configuration making the group incomplete
SELECT * FROM nfiesta.fn_api_get_1pgroups4regtotal(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[1,2,3,-1]);

-- cells of one stratum, one variable without configuration, no group given (NULL)
SELECT * FROM nfiesta.fn_api_get_1pgroups4regtotal(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[-1]);

-------------------------------------------------------------------------------------------------------------------------------------------------------
-- tests for function nfiesta.fn_api_get_group4panel_refyearset_combinations(_panels integer[], _refyearsets integer[])
-------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------- testing invalid inputs ------------------------------------------------------------------------------
-- passing NULL for _panels
SELECT * FROM nfiesta.fn_api_get_group4panel_refyearset_combinations(NULL, ARRAY[2,3,3]);

-- passing NULL for _refyearsets
SELECT * FROM nfiesta.fn_api_get_group4panel_refyearset_combinations(ARRAY[1,2,5], NULL);

-- passing _panels and _refyearsets of unequal length
SELECT * FROM nfiesta.fn_api_get_group4panel_refyearset_combinations(ARRAY[1,2,5], ARRAY[2]);

-- passing NULL within _panels
SELECT * FROM nfiesta.fn_api_get_group4panel_refyearset_combinations(ARRAY[1,NULL,5], ARRAY[2,3,3]);

-- passing NULL within _refyearsets
SELECT * FROM nfiesta.fn_api_get_group4panel_refyearset_combinations(ARRAY[1,2,5], ARRAY[2,NULL,3]);

------------------------------------------------ testing valid inputs ---------------------------------------------------------------------------------
-- existing group No 23
SELECT * FROM nfiesta.fn_api_get_group4panel_refyearset_combinations(ARRAY[1,5,7], ARRAY[2,3,3]);

-- existing group No 10
SELECT * FROM nfiesta.fn_api_get_group4panel_refyearset_combinations(ARRAY[1,2,5], ARRAY[NULL,NULL,NULL]::int[]);

-- non existing group, no records retrieved
SELECT * FROM nfiesta.fn_api_get_group4panel_refyearset_combinations(ARRAY[1,2,5], ARRAY[2,3,3]);

-------------------------------------------------------------------------------------------------------------------------------------------------------
-- tests for function nfiesta.fn_api_get_panel_refyearset_combinations4groups(_panel_refyearset_groups INT[])
-------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------- testing invalid inputs ------------------------------------------------------------------------------
-- passing NULL for _panel_refyearset_groups
SELECT * FROM nfiesta.fn_api_get_panel_refyearset_combinations4groups(NULL);

-- passing an _panel_refyearset_groups containing NULL
SELECT * FROM nfiesta.fn_api_get_panel_refyearset_combinations4groups(ARRAY[23, 10, NULL]);

------------------------------------------------ testing valid inputs ---------------------------------------------------------------------------------
-- group 23
SELECT * FROM nfiesta.fn_api_get_panel_refyearset_combinations4groups(ARRAY[23]);

-- group 10 (no reference year sets)
SELECT * FROM nfiesta.fn_api_get_panel_refyearset_combinations4groups(ARRAY[10]);

-- group 20
SELECT * FROM nfiesta.fn_api_get_panel_refyearset_combinations4groups(ARRAY[20]);

-- groups 20 and 23, note combination 1 (panel) and 2 (refyearset) included only once in the function output
SELECT * FROM nfiesta.fn_api_get_panel_refyearset_combinations4groups(ARRAY[20,23]);

-- non-existing group, no records
SELECT * FROM nfiesta.fn_api_get_panel_refyearset_combinations4groups(ARRAY[-20]);

 -- combination of non-existing and existing group, records of the existing returned
SELECT * FROM nfiesta.fn_api_get_panel_refyearset_combinations4groups(ARRAY[-20, 23]);
