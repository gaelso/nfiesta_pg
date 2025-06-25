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

-- <function name="fn_api_get_wmodels_and_paramtypes" schema="extschema" src="functions/extschema/configuration/fn_api_get_wmodels_and_paramtypes.sql">
-- Copyright 2017 -- 2028 ÚHÚL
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

-- DROP FUNCTION nfiesta.fn_api_get_wmodels_and_paramtypes(INT [])
CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_wmodels_and_paramtypes(
	_estimation_cells INT[]
)
RETURNS TABLE(
	model_id INT, 
	model_label VARCHAR(200),
	model_label_en VARCHAR(200), 
	model_description TEXT,
	model_description_en TEXT,
	pram_area_type_id INT, 
	param_area_type_label VARCHAR(200), 
	param_area_type_label_en VARCHAR(200),
	param_area_type_description TEXT, 
	param_area_type_description_en TEXT,
	param_area_id INT,
    n_cells BIGINT,
    cells INT[]
)
AS
$function$
BEGIN 

IF _estimation_cells IS NULL THEN
	RAISE EXCEPTION 'Error 01: fn_api_get_wmodels_and_paramtypes: Function argument _estmation_cells INT[] must not be NULL!';
END IF;

-- checking __estmation_cells array if does not contain NULL
IF (SELECT array_position(_estimation_cells, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'Error 02: fn_api_get_wmodels_and_paramtypes: Function argument _estmation_cells INT[] must not be an array containing NULL!';
END IF;

RETURN QUERY EXECUTE '
WITH w1 AS (
	SELECT 
		t1.id AS model_id, 
		t1.label AS model_label,
		t1.label_en AS model_label_en, 
		t1.description AS model_description,
		t1.description_en AS model_description_en,
		t6.id AS pram_area_type_id, 
		t6.label AS param_area_type_label, 
		t6.label_en AS param_area_type_label_en,
		t6.description AS param_area_type_description, 
		t6.description_en AS param_area_type_description_en,		
		t4.estimation_cell  cell_in_param_area, 
		t4.estimation_cell desired_cell,
		t3.estimation_cell input_cell,
		t5.gid AS param_area_id,
		count(t3.variable) OVER (PARTITION BY t1.id, t4.estimation_cell, t4.param_area) AS variables_found, 
		count(t2.variable) OVER (PARTITION BY t1.id, t4.estimation_cell, t4.param_area) AS variables_model
	FROM nfiesta.t_model AS t1 
	INNER JOIN 
		nfiesta.t_model_variables AS t2 
		ON t1.id = t2.model 
	LEFT JOIN -- all model variables kept but check if all have totals 
		nfiesta.t_aux_total AS t3 ON t3.variable = t2.variable AND ARRAY[t3.estimation_cell] <@ _estimation_cells 
	RIGHT JOIN -- get all param areas 
		nfiesta.cm_cell2param_area_mapping AS t4 ON t3.estimation_cell = t4.estimation_cell 
	INNER JOIN 
		nfiesta.f_a_param_area AS t5 ON t5.gid = t4.param_area
	INNER JOIN 
		nfiesta.c_param_area_type AS t6 ON t6.id = t5.param_area_type 
	INNER JOIN 
		nfiesta.c_estimation_cell AS t7 ON t4.estimation_cell = t7.id 
),
w AS (
SELECT 
	model_id, 
	model_label,
	model_label_en, 
	model_description,
	model_description_en,
	pram_area_type_id, 
	param_area_type_label, 
	param_area_type_label_en,
	param_area_type_description, 
	param_area_type_description_en,		
	input_cell,
	param_area_id,
	count(cell_in_param_area) / variables_model::float AS n_cells_in_param_area, 
	count(desired_cell) / variables_model::float AS n_desired_cells
FROM w1 WHERE variables_found != 0 AND variables_found = variables_model 
GROUP BY 
	model_id, 
	model_label,
	model_label_en, 
	model_description,
	model_description_en,
	pram_area_type_id, 
	param_area_type_label, 
	param_area_type_label_en,
	param_area_type_description, 
	param_area_type_description_en,
	input_cell,
	param_area_id,
	variables_model,
	variables_found
)
SELECT 
	model_id, 
	model_label,
	model_label_en, 
	model_description,
	model_description_en,
	pram_area_type_id, 
	param_area_type_label, 
	param_area_type_label_en,
	param_area_type_description, 
	param_area_type_description_en,
	param_area_id,
	count(n_desired_cells) AS n_cells,
	array_agg(input_cell) AS cells
FROM w 
WHERE model_id IS NOT NULL AND pram_area_type_id IS NOT NULL AND w.n_cells_in_param_area = w.n_desired_cells 
GROUP BY 
	model_id, 
	model_label,
	model_label_en, 
	model_description,
	model_description_en,
	pram_area_type_id, 
	param_area_type_label, 
	param_area_type_label_en,
	param_area_type_description, 
	param_area_type_description_en,
	param_area_id;' USING _estimation_cells;
	
END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_api_get_wmodels_and_paramtypes(integer[]) IS 
'For set of input estimation cells, the function returns paremeterisation regions accroding to '
'the working model and parametrisation region type together with the list of cells that must '
'fill the whole parametrisation region. For some input cells there might be no estimation option '
'because there is no parameterisaton region that is fully covered by the input cells.';

/*
-- testing false inputs

-- passing NULL for _estmation_cells
SELECT * FROM nfiesta.fn_api_get_wmodels_and_paramtypes(NULL);

-- passing an _estimation_cells containing NULL
SELECT * FROM nfiesta.fn_api_get_wmodels_and_paramtypes(ARRAY[1, 2, NULL]);

-- testing valid inputs
  -- combination of non-exISting and exISting group, records of the exISting returned
SELECT * FROM nfiesta.fn_api_get_wmodels_and_paramtypes(ARRAY[1,2,3]);
*/

-- </function>







