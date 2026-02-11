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
	_estimation_cells INT[], -- set of estimation cells 
	_phase_estimate_type INT -- type of GREG total estimator (c_phase_estmate_type)
)
RETURNS TABLE(
	model_id INT, 
	model_label VARCHAR(200),
	model_label_en VARCHAR(200), 
	model_description TEXT,
	model_description_en TEXT,
	model_variables INT[],
	pram_area_type_id INT, 
	param_area_type_label VARCHAR(200), 
	param_area_type_label_en VARCHAR(200),
	param_area_type_description TEXT, 
	param_area_type_description_en TEXT,
	n_cells BIGINT, 
	cells INT[]
)
AS
$function$
DECLARE
_return_query TEXT; -- the return query
_input_cell_collection INT[]; -- array of estimation cell collections related to the input estimation cells

BEGIN
-- input stimation cells must be provided	
IF _estimation_cells IS NULL THEN
	RAISE EXCEPTION 'Error 01: fn_api_get_wmodels_and_paramtypes: Function argument _estmation_cells INT[] must not be NULL!';
END IF;

-- checking _estmation_cells array if does not contain NULL
IF (SELECT array_position(_estimation_cells, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'Error 02: fn_api_get_wmodels_and_paramtypes: Function argument _estmation_cells INT[] must not be an array containing NULL!';
END IF;

-- checking _phase_estimate_type must not be NULL
IF _phase_estimate_type IS NULL THEN
	RAISE EXCEPTION 'Error 03: fn_api_get_wmodels_and_paramtypes: Function argument _phase_estimate_type INT must not be NULL!';
END IF;

-- checking _phase_estimate_type must be 2, 3, or 4
IF _phase_estimate_type NOT IN (2, 3, 4) THEN
	RAISE EXCEPTION 'Error 04: fn_api_get_wmodels_and_paramtypes: Function argument _phase_estimate_type INT must be 2, 3, or 4!';
END IF;

-- array of estimation cell collections related to the input estimation cells
SELECT ARRAY(SELECT DISTINCT t1.estimation_cell_collection FROM nfiesta.c_estimation_cell AS t1 WHERE t1.id = ANY(_estimation_cells)) 
INTO _input_cell_collection;

-- test if the length of _input_cell_collection is  exactly 1 (all inpout cells belong to one collction only)
IF array_length(_input_cell_collection,1) IS DISTINCT FROM 1 THEN
	RAISE EXCEPTION 'Error 05: fn_api_get_wmodels_and_paramtypes: Input estimation cells must belong to exactly one estimation cell collection!';
END IF;

-- compose the return query

_return_query := CASE 
	WHEN _phase_estimate_type IN (2, 4) THEN ' -- including check of auxiliary totals for cells 
	WITH w_cells AS (
		SELECT unnest($1) AS input_cell
	), w_models AS (
	 SELECT * FROM nfiesta.t_model WHERE phase_estimate_type = $3
	), w_n_model_variables AS (
	SELECT
		t1.id AS model_id, 
		t1.label AS model_label,
		t1.label_en AS model_label_en, 
		t1.description AS model_description,
		t1.description_en AS model_description_en,
		count(*) AS n_model_variables,
		array_agg(t2.variable ORDER BY t2.variable) AS model_variables
	FROM w_models AS t1 
	INNER JOIN 
		nfiesta.t_model_variables AS t2 
		ON t1.id = t2.model
	INNER JOIN 
		nfiesta.t_variable AS t3 ON t2.variable = t3.id AND t3.auxiliary_variable_category IS NOT NULL -- only map auxiliaries
	GROUP BY t1.id, t1.label, t1.label_en, t1.description, t1.description_en
	), w_n_variables_with_totals AS (
	SELECT 	
		t2.id AS model_id,
		t1.input_cell,
		count(*) AS n_variables_with_totals	
 	FROM
		w_cells AS t1
	CROSS JOIN
		w_models AS t2 
	INNER JOIN	
		nfiesta.t_model_variables AS t3
		ON t2.id = t3.model
	INNER JOIN 
		nfiesta.t_variable AS t4 ON t3.variable = t4.id AND t4.auxiliary_variable_category IS NOT NULL -- only map auxiliaries
	INNER JOIN 
		nfiesta.t_aux_total AS t5 
		ON t5.variable = t3.variable AND t5.estimation_cell = t1.input_cell 
	GROUP BY t2.id, t1.input_cell
	), w_eligible_models AS ( -- totals available for all input estimation cells
	SELECT 
		t1.	model_id, 
		t1.model_label,
		t1.model_label_en, 
		t1.model_description,
		t1.model_description_en,
		t1.model_variables,
		array_agg(DISTINCT t2.input_cell) AS input_cells
	FROM w_n_model_variables AS t1
	INNER JOIN w_n_variables_with_totals AS t2 ON t2.model_id = t1.model_id	
	WHERE t1.n_model_variables = t2.n_variables_with_totals
    GROUP BY t1.model_id, t1.model_label, t1.model_label_en, t1.model_description, t1.model_description_en, t1.model_variables
	), w_param_areas AS (
	SELECT 
		t4.param_area_type,
		t1.param_area,
		array_agg(t2.input_cell) AS input_cells
	FROM 
		nfiesta.cm_cell2param_area_mapping AS t1
	LEFT JOIN 
		w_cells AS t2 ON t1.estimation_cell = t2.input_cell
	INNER JOIN 
		nfiesta.c_estimation_cell AS t3 ON t1.estimation_cell = t3.id AND t3.estimation_cell_collection = ANY($2)
	INNER JOIN nfiesta.f_a_param_area AS t4 ON t4.gid = t1.param_area
	GROUP BY t4.param_area_type, t1.param_area
	HAVING count(t2.input_cell) = count(*) -- only param areas fully covered by input cells
	), w_eligible_param_area_types AS ( -- param area types with unions of input cells fully covering param areas
	SELECT 
		t1.param_area_type AS param_area_type_id,
		t2.label AS param_area_type_label,
		t2.label_en AS param_area_type_label_en,
		t2.description AS param_area_type_description,
		t2.description_en AS param_area_type_description_en,
		array_agg(DISTINCT input_cell) AS input_cells
	FROM 
		w_param_areas AS t1 
	CROSS JOIN LATERAL unnest(t1.input_cells) AS input_cell
	INNER JOIN 
		nfiesta.c_param_area_type AS t2 ON t1.param_area_type = t2.id
	GROUP BY param_area_type, t2.label, t2.label_en, t2.description, t2.description_en
)
SELECT 
	t2.model_id,
	t2.model_label, 
	t2.model_label_en, 
	t2.model_description, 
	t2.model_description_en,
	t2.model_variables,
	t1.param_area_type_id, 
	t1.param_area_type_label, 
	t1.param_area_type_label_en,
	t1.param_area_type_description, 
	t1.param_area_type_description_en,
	count(DISTINCT input_cell_param_areas) AS n_cells,
	array_agg(DISTINCT input_cell_param_areas) AS cells
FROM w_eligible_param_area_types AS t1
CROSS JOIN LATERAL unnest(t1.input_cells) AS input_cell_param_areas
CROSS JOIN w_eligible_models AS t2
CROSS JOIN LATERAL unnest(t2.input_cells) AS input_cell_models
WHERE input_cell_param_areas = input_cell_models
GROUP BY t2.model_id, t2.model_label, t2.model_label_en, t2.model_description, t2.model_description_en, t2.model_variables,
	t1.param_area_type_id, t1.param_area_type_label, t1.param_area_type_label_en,
	t1.param_area_type_description, t1.param_area_type_description_en'
WHEN _phase_estimate_type = 3 THEN ' -- no check of auxiliary totals for cells
	WITH w_cells AS (
		SELECT unnest($1) AS input_cell
	), w_eligible_models AS ( -- all models for the type of estimator 
	SELECT 
		t1.id AS model_id, 
		t1.label AS model_label,
		t1.label_en AS model_label_en, 
		t1.description AS model_description,
		t1.description_en AS model_description_en,
		array_agg(t2.variable ORDER BY t2.variable) AS model_variables
	FROM nfiesta.t_model AS t1
	INNER JOIN nfiesta.t_model_variables AS t2 ON t1.id = t2.model
	WHERE t1.phase_estimate_type = $3
	GROUP BY t1.id, t1.label, t1.label_en, t1.description, t1.description_en
	), w_param_areas AS (
	SELECT 
		t4.param_area_type,
		t1.param_area,
		array_agg(t2.input_cell) AS input_cells
	FROM 
		nfiesta.cm_cell2param_area_mapping AS t1
	LEFT JOIN 
		w_cells AS t2 ON t1.estimation_cell = t2.input_cell
	INNER JOIN 
		nfiesta.c_estimation_cell AS t3 ON t1.estimation_cell = t3.id AND t3.estimation_cell_collection = ANY($2)
	INNER JOIN nfiesta.f_a_param_area AS t4 ON t4.gid = t1.param_area
	GROUP BY t4.param_area_type, t1.param_area
	HAVING count(t2.input_cell) = count(*) -- only param areas fully covered by input cells
	), w_eligible_param_area_types AS ( -- param area types with unions of input cells fully covering param areas
	SELECT 
		t1.param_area_type AS param_area_type_id,
		t2.label AS param_area_type_label,
		t2.label_en AS param_area_type_label_en,
		t2.description AS param_area_type_description,
		t2.description_en AS param_area_type_description_en,
		array_agg(DISTINCT input_cell) AS input_cells
	FROM 
		w_param_areas AS t1 
	CROSS JOIN LATERAL unnest(t1.input_cells) AS input_cell
	INNER JOIN 
		nfiesta.c_param_area_type AS t2 ON t1.param_area_type = t2.id
	GROUP BY param_area_type, t2.label, t2.label_en, t2.description, t2.description_en
)
SELECT 
	t2.model_id,
	t2.model_label, 
	t2.model_label_en, 
	t2.model_description, 
	t2.model_description_en,
	t2.model_variables,
	t1.param_area_type_id, 
	t1.param_area_type_label, 
	t1.param_area_type_label_en,
	t1.param_area_type_description, 
	t1.param_area_type_description_en,
	array_length(t1.input_cells,1) AS n_cells,
	t1.input_cells AS cells
FROM w_eligible_param_area_types AS t1
CROSS JOIN w_eligible_models AS t2
'
END;

-- execute the return query
RETURN QUERY EXECUTE _return_query USING _estimation_cells, _input_cell_collection, _phase_estimate_type;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_api_get_wmodels_and_paramtypes(integer[], integer) IS 
'For set of input estimation cells and phase estimate type, the function returns possible combinations of parametrisation area types '
'and working models for GREG estimation with a possibly reduced list of cells for which estimates can be configured. '
'The function also returns the array of model variables (model_variables INT[]) for each working model. '
'The reduction is due to the availability of auxiliary totals (if GREG-map models are considered) combined with the '
'requirement of full coverage of parametrisation areas by estimation cells.';
