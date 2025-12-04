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

-- Function: nfiesta.nfiesta.fn_api_get_options4total_difference(INT, INT[], INT[], INT[], VARCHAR)
-- DROP FUNCTION nfiesta.fn_api_get_options4total_difference(INT, INT[], INT[], INT[], VARCHAR);
-- funkce vraci seznam moznych promennych citatele
CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_options4total_difference(
	_estimation_period INT, 
	_estimation_cells INT[],
	_subpopulation_categories INT[],
	_area_domain_categories INT[],
	_unit_of_measure VARCHAR)
RETURNS TABLE (
	target_variable_id INT,
	phase_estimate_type_id INT,
	phase_estimate_type_label VARCHAR(200),
	phase_estimate_type_label_en VARCHAR(200),
	phase_estimate_type_description TEXT,
	phase_estimate_type_description_en TEXT,
	estimation_cells INT [],
	panel_refyearset_group_id INT,
	panel_refyearset_group_label VARCHAR(200),
	panel_refyearset_group_label_en VARCHAR(200),
	panel_refyearset_group_description TEXT,
	panel_refyearset_group_description_en TEXT,
	variables INT[]
)
AS
$function$
DECLARE
_target_variables INT [];

BEGIN
	-- checking input arguments for NULL
IF _estimation_period IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_options4total_difference: Function argument _estimate_period must not be NULL!';
END IF;
	
IF _estimation_cells IS NULL THEN 
	RAISE EXCEPTION 'fn_api_get_options4total_difference: Function argument _estimation_cells INT[] must not be NULL!';
END IF;

IF _subpopulation_categories IS NULL THEN 
	RAISE EXCEPTION 'fn_api_get_options4total_difference: Function argument _subpopulation_categories INT[] must not be NULL!';
END IF;

IF _area_domain_categories IS NULL THEN 
	RAISE EXCEPTION 'fn_api_get_options4total_difference: Function argument _area_domain_categories INT[] must not be NULL!';
END IF;

IF _unit_of_measure IS NULL THEN 
	RAISE EXCEPTION 'fn_api_get_options4total_difference: Function argument _unit_of_measure INT must not be NULL!';
END IF;

-- checking if _estimation_cells array does not contain NULL
IF (SELECT array_position(_estimation_cells, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_get_options4total_difference: Function argument _estimation_cells INT[] must not be an array containing NULL!';
END IF;

SELECT
	array_agg(id)
FROM 
	nfiesta.c_target_variable 
WHERE ((metadata->'en')->'unit')->>'label' = _unit_of_measure
INTO _target_variables;

IF _target_variables IS NULL THEN 
	RAISE EXCEPTION 'fn_api_get_options4total_difference: There are no target variables with the specified unit of measure!';
END IF;

RETURN QUERY EXECUTE 
'WITH w AS (
	SELECT
		t2.estimation_cell,
		t2.phase_estimate_type,
		t3.target_variable,
		array_agg(DISTINCT t3.area_domain_category) AS adc_num,
		array_agg(DISTINCT t3.sub_population_category) AS spc_num,
		array_agg(DISTINCT t2.panel_refyearset_group) AS prg,
		array_agg(DISTINCT t3.id) AS vrb
	FROM
		nfiesta.t_estimate_conf AS t1
	INNER JOIN nfiesta.t_total_estimate_conf AS t2 ON t1.total_estimate_conf = t2.id AND t2.estimation_period = $1 AND ARRAY[t2.estimation_cell] <@ $2 AND t2.estimate_type = 1
	INNER JOIN nfiesta.t_variable AS t3 
		ON t2.variable = t3.id AND -- filtering for the subpopulation and area domain categories 
		(ARRAY[t3.sub_population_category] <@ $3 OR (t3.sub_population_category IS NULL AND (SELECT array_position($3, NULL) IS NOT NULL))) AND 
		(ARRAY[t3.area_domain_category] <@ $4 OR (t3.area_domain_category IS NULL AND (SELECT array_position($4, NULL) IS NOT NULL)))
	INNER JOIN nfiesta.c_target_variable AS t4 ON t3.target_variable = t4.id AND ARRAY[t4.id] <@  $5
	GROUP BY t2.estimation_cell, t2.phase_estimate_type, t3.target_variable 
	HAVING -- to filter cells, variables and estmate types for which the set of subpopulation and area domain categories correspond to the input sets
		array_agg(DISTINCT t3.sub_population_category ORDER BY t3.sub_population_category ASC) = (SELECT array_agg(t ORDER BY t ASC) FROM (SELECT unnest($3) AS t) AS a) AND 
		array_agg(DISTINCT t3.area_domain_category ORDER BY t3.area_domain_category ASC) = (SELECT array_agg(t ORDER BY t ASC) FROM (SELECT unnest($4) AS t) AS a)
	), w_full_cell_sets AS (-- filter cells with other 
	SELECT 
		target_variable,
		phase_estimate_type,
		array_agg(DISTINCT estimation_cell) AS estimation_cells
	FROM w 
	GROUP BY target_variable, phase_estimate_type 
	-- filtering target variables, phase estimate types to those for which configs exist for all input cells  
	HAVING array_agg(DISTINCT estimation_cell) <@$2 AND array_agg(estimation_cell) @> $2
	), w_cell_sets AS (
		SELECT
			t1.target_variable,
			t1.phase_estimate_type,
			array_agg(DISTINCT t2.estimation_cell) AS estimation_cells,
			t2.prg,
			t2.vrb
		FROM 
			w_full_cell_sets AS t1 
		INNER JOIN 
			w AS t2 
			ON t1.target_variable = t2.target_variable AND t1.phase_estimate_type = t2.phase_estimate_type
		GROUP BY t1.target_variable, t1.phase_estimate_type, t2.prg, t2.vrb  
	), w_unnest_prg AS (
	SELECT
 		target_variable, 
		phase_estimate_type AS phase_estimate_type_id,
		t2.label AS phase_estimate_type_label,
		t2.label AS phase_estimate_type_label_en,
		t2.description AS phase_estimate_type_description,
		t2.description AS phase_estimate_type_description_en, 
		estimation_cells,
		unnest(prg) AS prg,
		vrb AS variables			 
	FROM
		w_cell_sets AS t1 INNER JOIN nfiesta.c_phase_estimate_type AS t2 ON t1.phase_estimate_type = t2.id
	)
	SELECT 
		target_variable, 
		phase_estimate_type_id,
		phase_estimate_type_label,
		phase_estimate_type_label_en,
		phase_estimate_type_description,
		phase_estimate_type_description_en, 
		estimation_cells,
		prg AS panel_refyearset_group_id,
		t2.label AS panel_refyearset_group_label,
		coalesce(t2.label_en, t2.label)  AS panel_refyearset_group_label_en,
		t2.description AS panel_refyearset_group_description,
		coalesce(t2.description_en, t2.description) AS panel_refyearset_group_description_en,
		variables
	FROM 
		w_unnest_prg AS t1 
	INNER JOIN 
		nfiesta.c_panel_refyearset_group AS t2 
	ON t1.prg = t2.id'
	USING _estimation_period, _estimation_cells, _subpopulation_categories, _area_domain_categories, _target_variables ;
END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_api_get_options4total_difference(INT, INT[], INT[], INT[], VARCHAR) IS 
'This function return groups of panel and reference yearsets of existing estimate configurations for '
'target variables with the same unit of measure as the input argument _unit_of_measure. An array of '
'variables (categorisation and target variable) is also returned. The output follows sets of cells ' 
'for which the same group of panel and reference yarset combinations is used in the existing '
'configuration of estimates.';

/* tests
------------------------------------------------- testing invalid inputs ------------------------------------------------------------------------------
-- test NULL for _estimate_period
SELECT * FROM nfiesta.fn_api_get_options4total_difference (NULL, ARRAY[2], ARRAY[NULL::int], ARRAY[1,2], 'ha');

-- test for NULL within _estimation_cells
SELECT * FROM nfiesta.fn_api_get_options4total_difference(1, NULL, ARRAY[NULL::int], ARRAY[1,2], 'ha');

-- test NULL for _subpopulation_categories argument
SELECT * FROM nfiesta.fn_api_get_options4total_difference(1, ARRAY[2], NULL, ARRAY[1,2], 'ha');

-- test for NULL within _area_domain_categories
SELECT * FROM nfiesta.fn_api_get_options4total_difference(1, ARRAY[2], ARRAY[NULL::int], NULL, 'ha');

-- test NULL for _unit_of_measure
SELECT * FROM nfiesta.fn_api_get_options4total_difference(1, ARRAY[2], ARRAY[NULL::int], ARRAY[1,2], NULL);

-- test of no data situation for all estimation cells
SELECT * FROM nfiesta.fn_api_get_options4total_difference(1, ARRAY[NULL::int], ARRAY[NULL::int], ARRAY[1,2], 'ha');

------------------------------------------------ testing valid inputs ---------------------------------------------------------------------------------
-- test for ARRAY[1,2] in subpopulations does not retrieve any data 
SELECT * FROM nfiesta.fn_api_get_options4total_difference(1, ARRAY[2], ARRAY[1,2], ARRAY[NULL::int], 'ha');

-- for NULL in subpopulation some options are returned
SELECT * FROM nfiesta.fn_api_get_options4total_difference(1, ARRAY[2], ARRAY[NULL::int], ARRAY[1,2], 'ha');
*/