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

-- Function: nfiesta.fn_api_save_gregmap_total_config(INT, INT[], INT, INT, INT, BOOLEAN)
-- DROP FUNCTION nfiesta.fn_api_save_gregmap_total_config(INT, INT[], INT, INT, INT, BOOLEAN);

CREATE OR REPLACE FUNCTION nfiesta.fn_api_save_gregmap_total_config(
	_estimation_period INT, -- estimation period ID
	_variable INT, -- variable ID
	_panel_refyearset_group INT, -- panel and reference year set group ID, will be used for field data selection
	_force_synthetic BOOLEAN, -- TRUE/FALSE value indicating whether synthetic estimation is forced or not
	_estimation_cell INT[], -- array of estimation cell IDs, the cells must share the same panel and reference year set group
	_param_area INT[], -- list of param areas 
	_aux_config INT[], -- list of aux configurations corresponding to param areas, the same ordering as in _param_area
	OUT total_estimate_conf_ids INT[], -- list of IDs of created or updated total_estimate_conf records
	OUT estimate_conf_ids INT[]) -- list of IDs of created or updated estimate_conf records
AS
$function$
DECLARE
	_return_query TEXT;
BEGIN
-- testing input parameters if not NULL
IF _estimation_period IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: Function argument _estimation_period INT must not be NULL!';
END IF;	

IF _variable IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: Function argument _variable INT must not be NULL!';
END IF;

IF _panel_refyearset_group IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: Function argument _panel_refyearset_group INT must not be NULL!';
END IF;

IF _force_synthetic IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: Function argument _force_synthetic BOOLEAN must not be NULL!';
END IF;

IF _estimation_cell IS NULL OR array_length(_estimation_cell, 1) IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: Function argument _estimation_cell INT[] must not be NULL or empty!';
END IF;

IF _param_area IS NULL OR array_length(_param_area, 1) IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: Function argument _param_area INT[] must not be NULL or empty!';
END IF;

IF _aux_config IS NULL OR array_length(_aux_config, 1) IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: Function argument _aux_config INT[] must not be NULL or empty!';
END IF;

IF array_length(_param_area, 1) != array_length(_aux_config, 1) THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: Arrays _param_area and _aux_config must have the same length!';
END IF;

_return_query :='
WITH w_insert_total_conf AS ( 
	INSERT INTO nfiesta.t_total_estimate_conf (
			estimation_period, 
			variable, 
			panel_refyearset_group,
			force_synthetic, 
			estimation_cell, 
			aux_conf, 
			phase_estimate_type, 
			total_estimate_conf
			)
	SELECT 
		$1, -- _estimation_period
		$2, -- _variable
		$3, -- _panel_refyearset_group
		$4, -- _force_synthetic
		m.estimation_cell,
		ac.aux_conf,
		2, -- phase_estimate_type = 2 (GREG-map)
		''GREG-map GUI configuration''
	FROM 
	unnest($5) WITH ORDINALITY AS pa(param_area, ord)
	INNER JOIN 
	unnest($6) WITH ORDINALITY AS ac(aux_conf, ord) USING (ord)
	CROSS JOIN 
	unnest($7) AS ec(estimation_cell)
	INNER JOIN 
	nfiesta.cm_cell2param_area_mapping AS m ON m.param_area = pa.param_area AND m.estimation_cell = ec.estimation_cell
	ON CONFLICT (estimation_cell, estimation_period, variable, phase_estimate_type, coalesce(force_synthetic, false), coalesce(aux_conf, 0), panel_refyearset_group)
	DO UPDATE SET estimation_cell = EXCLUDED.estimation_cell
	RETURNING id AS total_estimate_conf
), w_insert_estimate_conf AS (
	INSERT INTO nfiesta.t_estimate_conf (
			estimate_type, 
			total_estimate_conf, 
			denominator
			) 
	SELECT
		1, -- estimate_type = 1 (total estimate)
		total_estimate_conf,
		NULL
	FROM w_insert_total_conf
	ON CONFLICT (total_estimate_conf, COALESCE(denominator, 0))
	DO UPDATE SET estimate_type = EXCLUDED.estimate_type
	RETURNING id AS estimate_conf
)
SELECT 
	t1.total_estimate_conf_id,
	t2.estimate_conf_id
FROM 
(SELECT array_agg(total_estimate_conf) AS total_estimate_conf_id FROM w_insert_total_conf) AS t1,
(SELECT array_agg(estimate_conf) AS estimate_conf_id FROM w_insert_estimate_conf) AS t2;';

EXECUTE _return_query 
INTO total_estimate_conf_ids, estimate_conf_ids
USING 
	_estimation_period, 
	_variable, 
	_panel_refyearset_group, 
	_force_synthetic,
	_param_area,
	_aux_config,
	_estimation_cell;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION  nfiesta.fn_api_save_gregmap_total_config(INT, INT, INT, BOOLEAN, INT[], INT[], INT[]) IS 
'This API function saves the configuration of GREG-map total estimates for multiple estimation cells. '
'The estimation cells must share the same panel and reference year set group, i.e. intersect the '
'same set of sampling strata. The _param_area and _aux_config arrays must have the same length, '
'where each param area corresponds to the aux configuration at the same array position. The function '
'joins the param areas with the estimation cells using the cm_cell2param_area_mapping table. This way '
'the ids from t_aux_conf table are linked to estimation cells. The function returns the list of '
'ids of created or updated records in t_total_estimate_conf and t_estimate_conf tables.';

/* tests
-------------------------------------------------------------------------------------------------------------------------------------------------------
-- tests for function nfiesta.fn_api_save_gregmap_total_config(_estimation_period INT, _variable INT,
--	_panel_refyearset_group INT, _force_synthetic BOOLEAN, _estimation_cell INT[], _param_area INT[], _aux_config INT[])
-------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------- testing invalid inputs ------------------------------------------------------------------------------
-- test NULL for _estimation_period argument
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(NULL, 1, 19, FALSE, ARRAY[55], ARRAY[28], ARRAY[1]);

-- test NULL for _variable argument
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1, NULL, 19, FALSE, ARRAY[55], ARRAY[28], ARRAY[1]);

-- test NULL for _panel_refyearset_group argument
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1, 1, NULL, FALSE, ARRAY[55], ARRAY[28], ARRAY[1]);

-- test NULL for _force_synthetic argument
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1, 1, 19, NULL, ARRAY[55], ARRAY[28], ARRAY[1]);

-- test NULL for _estimation_cell argument
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1, 1, 19, FALSE, NULL, ARRAY[28], ARRAY[1]);

-- test empty array for _estimation_cell argument
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1, 1, 19, FALSE, ARRAY[]::INT[], ARRAY[28], ARRAY[1]);

-- test NULL for _param_area argument
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1, 1, 19, FALSE, ARRAY[55], NULL, ARRAY[1]);

-- test empty array for _param_area argument
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1, 1, 19, FALSE, ARRAY[55], ARRAY[]::INT[], ARRAY[1]);

-- test NULL for _aux_config argument
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1, 1, 19, FALSE, ARRAY[55], ARRAY[28], NULL);

-- test empty array for _aux_config argument
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1, 1, 19, FALSE, ARRAY[55], ARRAY[28], ARRAY[]::INT[]);

-- test different array lengths for _param_area and _aux_config
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1, 1, 19, FALSE, ARRAY[55], ARRAY[28,29], ARRAY[1]);

------------------------------------------------ testing valid inputs ---------------------------------------------------------------------------------
-- save a configuration with force_synthetic = FALSE, single cell  
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1, 1, 19, FALSE, ARRAY[55], ARRAY[28], ARRAY[1]);

-- save a configuration with force_synthetic = TRUE  
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1, 1, 19, TRUE, ARRAY[55], ARRAY[28], ARRAY[1]);

-- save a configuration with multiple estimation cells
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1, 1, 19, FALSE, ARRAY[55,56,60], ARRAY[28], ARRAY[1]);

-- save a configuration with multiple param areas and aux configs
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1, 1, 19, FALSE, ARRAY[55], ARRAY[28,29], ARRAY[1,2]);


-- helping code
-- aux_conf corresponding to group 19
SELECT * FROM nfiesta.fn_api_get_wmodels_sigma_paramtypes(ARRAY[1,2], ARRAY[55,56,60,61,67,68,69,70,75,76,77,83]); -- model 1, sigma FALSE, param area type 3

_estimation_cell = 55,
_panel_refyearset_group = 19
_working_model = 1
_sigma = FALSE
_param_area_type = 3
_param_area = 28
_estimation_period = 1,
_variable = 1
aux_panel_refyearset_group = 6

SELECT * FROM 
 (SELECT panel_refyearset_group, array_agg(panel ORDER BY panel) AS p, array_agg(reference_year_set) FROM nfiesta.t_panel_refyearset_group WHERE reference_year_set IS NOT NULL GROUP BY panel_refyearset_group) AS t1  
LEFT JOIN 
 (SELECT panel_refyearset_group, array_agg(panel ORDER BY panel) AS p, array_agg(reference_year_set) FROM nfiesta.t_panel_refyearset_group WHERE reference_year_set IS NULL GROUP BY panel_refyearset_group) AS t2
ON t1.p = t2.p

*/
