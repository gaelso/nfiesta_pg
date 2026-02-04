--
-- Copyright 2017, 2026 ÚHÚL/NLI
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

-- Test 1: _param_area_type is NULL
SELECT nfiesta.fn_create_param_area(NULL, ARRAY[1, 2]); -- should fail

-- Test 2: _estimation_cells is NULL
SELECT nfiesta.fn_create_param_area(1, NULL); -- should fail

-- Test 3: _estimation_cells contains NULL value
SELECT nfiesta.fn_create_param_area(1, ARRAY[1, NULL, 3]); -- should fail

-- Test 4: _param_area_type does not exist in c_param_area_type
SELECT nfiesta.fn_create_param_area(999999, ARRAY[1, 2]); -- should fail

-- Test 5: _estimation_cells contains non-existent estimation_cell
SELECT nfiesta.fn_create_param_area(
    (SELECT id FROM nfiesta.c_param_area_type LIMIT 1),
    ARRAY[999998, 999999]
); -- should fail

-- Test 6: Empty array for _estimation_cells
SELECT nfiesta.fn_create_param_area(
    (SELECT id FROM nfiesta.c_param_area_type LIMIT 1),
    ARRAY[]::INTEGER[]
); -- should fail


-- Test suite for nfiesta.fn_create_param_area function
-- Tests for valid inputs
-- insert 5 estimation cells into new param area of type 3
SELECT nfiesta.fn_create_param_area(3, estimation_cells)
FROM
	(SELECT array_agg(id) AS estimation_cells
	FROM nfiesta.c_estimation_cell
	WHERE label in ('25kmE4625N2925', '25kmE4625N2950', '25kmE4650N2900', '25kmE4650N2925', '25kmE4650N2950')) AS t1
;

-- delete one param area created in previous test
SELECT nfiesta.fn_delete_param_area(gid)
FROM nfiesta.f_a_param_area
WHERE label = '25kmE4650N2925';

