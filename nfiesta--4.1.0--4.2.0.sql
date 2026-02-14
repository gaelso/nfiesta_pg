--
-- Copyright 2017, 2026 ÚHÚL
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

-- Upgrade script from version 4.1.0 to 4.2.0

-- Update function fn_api_get_greg_configs4ratio with:
-- - Added validation for _phase_estimate_type_num and _phase_estimate_type_denom parameters (valid values: 1, 2, 3, 4; both cannot be 1)
-- - Query stored in TEXT variable before execution
-- - Separated panel_refyearset_group for numerator and denominator in return table
-- - Added panel_refyearset_group_1stp columns for first phase estimation (numerator and denominator)
-- - Added joins to retrieve labels and descriptions for first phase panel_refyearset_group

-- delete three function replace by the following one with extended functionality for all GREG types and combination with FDATA-only-1p
DROP FUNCTION IF EXISTS nfiesta.fn_api_get_gregmap_configs4ratio(INT, INT[], INT[], INT[]);
DROP FUNCTION IF EXISTS nfiesta.fn_api_get_gregmap2single_configs4ratio(INT, INT[], INT[], INT[]);
DROP FUNCTION IF EXISTS nfiesta.fn_api_get_single2gregmap_configs4ratio(INT, INT[], INT[], INT[]);

-- <function name="fn_api_get_greg_configs4ratio" schema="extschema" src="functions/extschema/configuration/fn_api_get_greg_configs4ratio.sql">
-- Copyright 2017, 2025 ÚHÚL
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

CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_greg_configs4ratio(
	_estimation_period INT, 
	_estimation_cells INT[], 
	_variables_num INT[], 
	_variables_denom INT[],
	_phase_estimate_type_num INT,
	_phase_estimate_type_denom INT)
RETURNS TABLE(
			estimation_cells INT[],
 			numerator_panel_refyearset_group_id INT,
			numerator_panel_refyearset_group_label VARCHAR(200),  
			numerator_panel_refyearset_group_label_en VARCHAR(200),
			numerator_panel_refyearset_group_description TEXT,
			numerator_panel_refyearset_group_description_en TEXT,
			denominator_panel_refyearset_group_id INT,
			denominator_panel_refyearset_group_label VARCHAR(200),  
			denominator_panel_refyearset_group_label_en VARCHAR(200),
			denominator_panel_refyearset_group_description TEXT,
			denominator_panel_refyearset_group_description_en TEXT,
			numerator_param_area_type_id INT,
			numerator_param_area_type_label VARCHAR(200),
			numerator_param_area_type_label_en VARCHAR(200),
			numerator_param_area_type_description TEXT,
			numerator_param_area_type_description_en TEXT,
			denominator_param_area_type_id INT,
			denominator_param_area_type_label VARCHAR(200),
			denominator_param_area_type_label_en VARCHAR(200),
			denominator_param_area_type_description TEXT,
			denominator_param_area_type_description_en TEXT,
			force_synthetic BOOLEAN,
			numerator_model_id INT, 
			numerator_model_label VARCHAR(200),
			numerator_model_label_en VARCHAR(200),
			numerator_model_description TEXT,
			numerator_model_description_en TEXT,
			numerator_model_sigma BOOLEAN,
			denominator_model_id INT, 
			denominator_model_label VARCHAR(200),
			denominator_model_label_en VARCHAR(200),
			denominator_model_description TEXT,
			denominator_model_description_en TEXT,
			denominator_model_sigma BOOLEAN,
			numerator_panel_refyearset_group_1stp_id INT,
			numerator_panel_refyearset_group_1stp_label VARCHAR(200),  
			numerator_panel_refyearset_group_1stp_label_en VARCHAR(200),
			numerator_panel_refyearset_group_1stp_description TEXT,
			numerator_panel_refyearset_group_1stp_description_en TEXT,
			denominator_panel_refyearset_group_1stp_id INT,
			denominator_panel_refyearset_group_1stp_label VARCHAR(200),  
			denominator_panel_refyearset_group_1stp_label_en VARCHAR(200),
			denominator_panel_refyearset_group_1stp_description TEXT,
			denominator_panel_refyearset_group_1stp_description_en TEXT,
			all_variables_configurable BOOLEAN,
			all_estimation_cells_configurable BOOLEAN,
			total_estimate_conf_numerator INT[],
			total_estimate_conf_denominator INT[]
	)
AS
$function$
DECLARE
	_query TEXT;
BEGIN

-- testing input arguments if not NULL
IF _estimation_period IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_greg_configs4ratio: Function argument _estimation_period INT must not be NULL!';
END IF;

IF _estimation_cells IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_greg_configs4ratio: Function argument _estimation_cells INT[] must not be NULL!';
END IF;

IF _variables_num IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_greg_configs4ratio: Function argument _variables_num INT[] must not be NULL!';
END IF;

IF _variables_denom IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_greg_configs4ratio: Function argument _variables_denom INT[] must not be NULL!';
END IF;

-- checking input arrays if they do not contain NULL
IF (SELECT array_position(_estimation_cells, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_get_greg_configs4ratio: Function argument _estimation_cells INT[] must not be an array containing NULL!';
END IF;

IF (SELECT array_position(_variables_num, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_get_greg_configs4ratio: Function argument _variables_num INT[] must not be an array containing NULL!';
END IF;

IF (SELECT array_position(_variables_denom, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_get_greg_configs4ratio: Function argument _variables_denom INT[] must not be an array containing NULL!';
END IF;

-- validating _phase_estimate_type_num parameter
IF _phase_estimate_type_num IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_greg_configs4ratio: Function argument _phase_estimate_type_num INT must not be NULL!';
END IF;

IF _phase_estimate_type_num NOT IN (1, 2, 3, 4) THEN
	RAISE EXCEPTION 'fn_api_get_greg_configs4ratio: Function argument _phase_estimate_type_num INT must be one of: 1, 2, 3, 4!';
END IF;

-- validating _phase_estimate_type_denom parameter
IF _phase_estimate_type_denom IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_greg_configs4ratio: Function argument _phase_estimate_type_denom INT must not be NULL!';
END IF;

IF _phase_estimate_type_denom NOT IN (1, 2, 3, 4) THEN
	RAISE EXCEPTION 'fn_api_get_greg_configs4ratio: Function argument _phase_estimate_type_denom INT must be one of: 1, 2, 3, 4!';
END IF;

-- checking that both parameters cannot be 1 at the same time
IF _phase_estimate_type_num = 1 AND _phase_estimate_type_denom = 1 THEN
	RAISE EXCEPTION 'fn_api_get_greg_configs4ratio: Function arguments _phase_estimate_type_num and _phase_estimate_type_denom cannot both be 1!';
END IF;

-- checking one cell collection within input argument _estimation_cells 
IF (SELECT count(DISTINCT estimation_cell_collection) FROM nfiesta.c_estimation_cell WHERE ARRAY[id] <@ _estimation_cells) IS DISTINCT FROM 1 THEN 
	RAISE EXCEPTION 'fn_api_get_greg_configs4ratio: Function argument _estimation_cells INT[] must contain cells corresponding to one and the only estimation cell collection!';
END IF;

-- checking input arrays if they do not contain NULL
IF (SELECT array_position(_estimation_cells, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_get_greg_configs4ratio: Function argument _estimation_cells INT[] must not be an array containing NULL!';
END IF; 

IF (SELECT array_position(_variables_num, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_get_greg_configs4ratio: Function argument _variables_num INT[] must not be an array containing NULL!';
END IF; 

IF (SELECT array_position(_variables_denom, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_get_greg_configs4ratio: Function argument _variables_denom INT[] must not be an array containing NULL!';
END IF; 

-- check equality of lengths of _variables_num and _variables_denom
IF (SELECT array_length(_variables_num, 1) != array_length(_variables_denom, 1)) THEN
	RAISE EXCEPTION 'fn_api_get_greg_configs4ratio: Function arguments _variables_num INT[] and _variables_denom INT[] must be arrays of the same lengths!';
END IF; 

_query := '
WITH w_vars AS MATERIALIZED ( -- combinations of variables in numerator and denominator
SELECT DISTINCT
	vnom.vid AS variable_numerator, 
	vdenom.vid AS variable_denominator
FROM 
	unnest($3) WITH ORDINALITY vnom (vid,ord) 
INNER JOIN 
	unnest($4) WITH ORDINALITY vdenom (vid, ord) 
ON vnom.ord = vdenom.ord
), w_nvars AS MATERIALIZED (
	SELECT count(*) AS nvars FROM w_vars
), w_greg_map_ratios_conf AS MATERIALIZED (
SELECT 
	t1.estimation_cell,
	t1.panel_refyearset_group,
	t1.force_synthetic,
	t1.id AS total_estimate_conf_numerator,
	t2.id AS total_estimate_conf_denominator,
	t4.sigma AS numerator_model_sigma,
	t5.sigma AS denominator_model_sigma,
	t7.id AS numerator_param_area_type,
	t7.label AS numerator_param_area_type_label,
	t7.label_en AS numerator_param_area_type_label_en,
	t7.description AS numerator_param_area_type_description,
	t7.description_en AS numerator_param_area_type_description_en,
	t8.id AS numerator_model,
	t8.label AS numerator_model_label,
	t8.label_en AS numerator_model_label_en,
	t8.description AS numerator_model_description,
	t8.description_en AS numerator_model_description_en,
	t9.id AS denominator_model,
	t9.label AS denominator_model_label,
	t9.label_en AS denominator_model_label_en,
	t9.description AS denominator_model_description,
	t9.description_en AS denominator_model_description_en,
	t10.id AS numerator_panel_refyearset_group_id,
	t10.label AS numerator_panel_refyearset_group_label,
	t10.label_en AS numerator_panel_refyearset_group_label_en,
	t10.description AS numerator_panel_refyearset_group_description,
	t10.description_en AS numerator_panel_refyearset_group_description_en,
	t14.id AS denominator_panel_refyearset_group_id,
	t14.label AS denominator_panel_refyearset_group_label,
	t14.label_en AS denominator_panel_refyearset_group_label_en,
	t14.description AS denominator_panel_refyearset_group_description,
	t14.description_en AS denominator_panel_refyearset_group_description_en,
	t12.id AS denominator_param_area_type,
	t12.label AS denominator_param_area_type_label,
	t12.label_en AS denominator_param_area_type_label_en,
	t12.description AS denominator_param_area_type_description,
	t12.description_en AS denominator_param_area_type_description_en,
	t15.id AS numerator_panel_refyearset_group_1stp_id,
	t15.label AS numerator_panel_refyearset_group_1stp_label,
	t15.label_en AS numerator_panel_refyearset_group_1stp_label_en,
	t15.description AS numerator_panel_refyearset_group_1stp_description,
	t15.description_en AS numerator_panel_refyearset_group_1stp_description_en,
	t16.id AS denominator_panel_refyearset_group_1stp_id,
	t16.label AS denominator_panel_refyearset_group_1stp_label,
	t16.label_en AS denominator_panel_refyearset_group_1stp_label_en,
	t16.description AS denominator_panel_refyearset_group_1stp_description,
	t16.description_en AS denominator_panel_refyearset_group_1stp_description_en,
	count(*) OVER (PARTITION BY 
		t1.estimation_cell,
		t1.panel_refyearset_group,
		t2.panel_refyearset_group,
		t1.force_synthetic,
		t4.sigma,
		t5.sigma,
		t7.id,
		t7.label,
		t7.label_en,
		t7.description,
		t7.description_en,
		t8.id,
		t8.label,
		t8.label_en,
		t8.description,
		t8.description_en,
		t9.id,
		t9.label,
		t9.label_en,
		t9.description,
		t9.description_en,
		t10.id,
		t10.label,
		t10.label_en,
		t10.description,
		t10.description_en,
		t14.id,
		t14.label,
		t14.label_en,
		t14.description,
		t14.description_en,
		t12.id,
		t12.label,
		t12.label_en,
		t12.description,
		t12.description_en,
		t15.id,
		t15.label,
		t15.label_en,
		t15.description,
		t15.description_en,
		t16.id,
		t16.label,
		t16.label_en,
		t16.description,
		t16.description_en
	) = t13.nvars AS all_variables_configurable
FROM
	nfiesta.t_total_estimate_conf AS t1 -- search GREG-map total configs for the numerator of the ratio
INNER JOIN
	nfiesta.t_total_estimate_conf AS t2 -- search GREG-map total configs for the denominator of the ratio
ON 
	t1.phase_estimate_type = $5 AND t2.phase_estimate_type = $6 AND -- phase estimate type for numerator and denominator must match the input parameters
	t1.estimation_period = $1 AND t2.estimation_period = $1  AND
	t1.estimation_cell = ANY($2) AND
	t2.estimation_cell = ANY($2) AND
	t1.variable = ANY($3) AND
	t2.variable = ANY($4) AND
	t1.estimation_cell = t2.estimation_cell AND 
	-- t1.panel_refyearset_group = t2.panel_refyearset_group AND -- group of panels and reference year sets must match between num and denom
	coalesce(t1.force_synthetic, false) = coalesce(t2.force_synthetic, false) -- force synthetic must also match between num and denom totals, coalesce used for FDATA-only-1p estimators
INNER JOIN 
	w_vars AS t3
ON 
	t1.variable = t3.variable_numerator AND
	t2.variable = t3.variable_denominator
LEFT JOIN 
	nfiesta.t_aux_conf AS t4 
	ON t1.aux_conf = t4.id
LEFT JOIN 
	nfiesta.t_aux_conf AS t5
	ON t2.aux_conf = t5.id -- AND t4.param_area = t5.param_area -- parametrisation areas between num and denom must match
LEFT JOIN 
	nfiesta.f_a_param_area AS t6
	ON t4.param_area = t6.gid
LEFT JOIN 
	nfiesta.c_param_area_type AS t7
	ON t6.param_area_type = t7.id
LEFT JOIN 
	nfiesta.t_model AS t8 
	ON t4.model = t8.id
LEFT JOIN 
	nfiesta.t_model AS t9
	ON t5.model = t9.id
INNER JOIN 
	nfiesta.c_panel_refyearset_group AS t10
	ON t1.panel_refyearset_group = t10.id
INNER JOIN 
	nfiesta.c_panel_refyearset_group AS t14
	ON t2.panel_refyearset_group = t14.id
LEFT JOIN 
	nfiesta.f_a_param_area AS t11
	ON t5.param_area = t11.gid
LEFT JOIN 
	nfiesta.c_param_area_type AS t12
	ON t11.param_area_type = t12.id
LEFT JOIN 
	nfiesta.c_panel_refyearset_group AS t15
	ON t4.panel_refyearset_group_phase1 = t15.id
LEFT JOIN 
	nfiesta.c_panel_refyearset_group AS t16
	ON t5.panel_refyearset_group_phase1 = t16.id
CROSS JOIN 
	w_nvars AS t13
)
SELECT 
	array_agg(DISTINCT estimation_cell),
	numerator_panel_refyearset_group_id,
	numerator_panel_refyearset_group_label,
	numerator_panel_refyearset_group_label_en,
	numerator_panel_refyearset_group_description,
	numerator_panel_refyearset_group_description_en,
	denominator_panel_refyearset_group_id,
	denominator_panel_refyearset_group_label,
	denominator_panel_refyearset_group_label_en,
	denominator_panel_refyearset_group_description,
	denominator_panel_refyearset_group_description_en,
	numerator_param_area_type,
	numerator_param_area_type_label,
	numerator_param_area_type_label_en,
	numerator_param_area_type_description,
	numerator_param_area_type_description_en,
	denominator_param_area_type,
	denominator_param_area_type_label,
	denominator_param_area_type_label_en,
	denominator_param_area_type_description,
	denominator_param_area_type_description_en,
	force_synthetic,
	numerator_model,
	numerator_model_label,
	numerator_model_label_en,
	numerator_model_description,
	numerator_model_description_en,
	numerator_model_sigma,
	denominator_model,
	denominator_model_label,
	denominator_model_label_en,
	denominator_model_description,
	denominator_model_description_en,
	denominator_model_sigma,
	numerator_panel_refyearset_group_1stp_id,
	numerator_panel_refyearset_group_1stp_label,
	numerator_panel_refyearset_group_1stp_label_en,
	numerator_panel_refyearset_group_1stp_description,
	numerator_panel_refyearset_group_1stp_description_en,
	denominator_panel_refyearset_group_1stp_id,
	denominator_panel_refyearset_group_1stp_label,
	denominator_panel_refyearset_group_1stp_label_en,
	denominator_panel_refyearset_group_1stp_description,
	denominator_panel_refyearset_group_1stp_description_en,
	all_variables_configurable,
	array_agg(DISTINCT estimation_cell) @> $2::INT[] AS all_estimation_cells_configurable,
	array_agg(total_estimate_conf_numerator ORDER BY total_estimate_conf_numerator) AS total_estimate_conf_numerator,
	array_agg(total_estimate_conf_denominator ORDER BY total_estimate_conf_numerator) AS total_estimate_conf_denominator
FROM 
	w_greg_map_ratios_conf
WHERE all_variables_configurable
GROUP BY 
	numerator_panel_refyearset_group_id,
	numerator_panel_refyearset_group_label,
	numerator_panel_refyearset_group_label_en,
	numerator_panel_refyearset_group_description,
	numerator_panel_refyearset_group_description_en,
	denominator_panel_refyearset_group_id,
	denominator_panel_refyearset_group_label,
	denominator_panel_refyearset_group_label_en,
	denominator_panel_refyearset_group_description,
	denominator_panel_refyearset_group_description_en,
	numerator_param_area_type,
	numerator_param_area_type_label,
	numerator_param_area_type_label_en,
	numerator_param_area_type_description,
	numerator_param_area_type_description_en,
	denominator_param_area_type,
	denominator_param_area_type_label,
	denominator_param_area_type_label_en,
	denominator_param_area_type_description,
	denominator_param_area_type_description_en,
	force_synthetic,
	numerator_model,
	numerator_model_label,
	numerator_model_label_en,
	numerator_model_description,
	numerator_model_description_en,
	numerator_model_sigma,
	denominator_model,
	denominator_model_label,
	denominator_model_label_en,
	denominator_model_description,
	denominator_model_description_en,
	denominator_model_sigma,
	numerator_panel_refyearset_group_1stp_id,
	numerator_panel_refyearset_group_1stp_label,
	numerator_panel_refyearset_group_1stp_label_en,
	numerator_panel_refyearset_group_1stp_description,
	numerator_panel_refyearset_group_1stp_description_en,
	denominator_panel_refyearset_group_1stp_id,
	denominator_panel_refyearset_group_1stp_label,
	denominator_panel_refyearset_group_1stp_label_en,
	denominator_panel_refyearset_group_1stp_description,
	denominator_panel_refyearset_group_1stp_description_en,
	all_variables_configurable;';

RETURN QUERY EXECUTE _query USING _estimation_period, _estimation_cells, _variables_num, _variables_denom, _phase_estimate_type_num, _phase_estimate_type_denom;
END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION  nfiesta.fn_api_get_greg_configs4ratio(INT, INT[], INT[], INT[], INT, INT) IS 
'For input estimation period, estimation cells, numerator and denominator variables and estimator types the function returns valid'
'combinations of panel-refyearset group, param. area types (separately for numerator and denominator), force_synthetic, model and '
'sigma of already configured GREG totals that can be combined in the denominator and numerator of the ratio. If the estimator type '
'is GREG-2p or GREG-map-2p then also the group of panels and reference year sets used in the first phase of estimation is returned for '
'numerator and denominator separately. The combinations are presented by sets of estimation cells for which they can be used. Only ratios '
'of GREG totals using the same value of force_synthetic (both the numerator and denominator must use the same inference, either model-based '
'or design-based) are returned. FDATA-only-1p estimators use force_synthetic=false by added coalesce function, so they can be paired with '
'GREGs that use force_synthetic=false. The param. area types, models, and panel reference yearset groups (2nd and well as 1st phase) for '
'numerator and denominator may differ. Note that the function combines the elements of the input arrays _variables_num and _variables_denom '
'(considering their order) to obtain the desired set of combinations of variables between numerator and denominator. These two input arrays '
'must have an equal length, and their elements must be ordered, so each combination of their elements on the same position corresponds to '
'one desired combination of variables in the numerator and the denominator of the ratio. The output parameter all_variables_configurable '
'is TRUE if such a ratio can be configured for all input combinations of the numerator and denominator variable within the set of estimation '
'cells. The output parameter all_estimation_cells_configurable is TRUE if the ratio can be configured for all input estimation cells. The '
'output parameters total_estimate_conf_numerator and total_estimate_conf_denominator are ordered arrays of identifiers of existing GREG or '
'FDATA-only-1p configurations (record ids of the table nfiesta.t_total_estimate_conf) for the numerator and denominator respectively.';
-- </function>

-- Update function fn_api_save_ratio_config with:
-- - Changed from single INT parameters to INT[] arrays for numerator and denominator
-- - Changed return type from single INT to OUT parameter estimate_conf_ids INT[]
-- - Added array validation (NULL checks, length equality)
-- - Query stored in TEXT variable before execution
-- - Uses ORDINALITY to match array elements by position
-- - ON CONFLICT DO UPDATE to return existing IDs
-- - Results ordered by original ordinality to maintain input-to-output correspondence

DROP FUNCTION IF EXISTS nfiesta.fn_api_save_ratio_config(INT, INT);

-- <function name="fn_api_save_ratio_config" schema="extschema" src="functions/extschema/configuration/fn_api_save_ratio_config.sql">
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

CREATE OR REPLACE FUNCTION nfiesta.fn_api_save_ratio_config(
	_total_estimate_conf_numerator INT[], 
	_total_estimate_conf_denominator INT[],
	OUT estimate_conf_ids INT[])
AS
$function$
DECLARE
_query TEXT;

BEGIN
	
	-- testing input parameters if not NULL
	IF _total_estimate_conf_numerator IS NULL THEN
		RAISE EXCEPTION 'fn_api_save_ratio_config: Function argument _total_estimate_conf_numerator INT[] must not be NULL!';
	END IF;	
	
	IF _total_estimate_conf_denominator IS NULL THEN
		RAISE EXCEPTION 'fn_api_save_ratio_config: Function argument _total_estimate_conf_denominator INT[] must not be NULL!';
	END IF;
	
	-- checking input arrays if they do not contain NULL
	IF (SELECT array_position(_total_estimate_conf_numerator, NULL) IS NOT NULL) THEN
		RAISE EXCEPTION 'fn_api_save_ratio_config: Function argument _total_estimate_conf_numerator INT[] must not be an array containing NULL!';
	END IF;
	
	IF (SELECT array_position(_total_estimate_conf_denominator, NULL) IS NOT NULL) THEN
		RAISE EXCEPTION 'fn_api_save_ratio_config: Function argument _total_estimate_conf_denominator INT[] must not be an array containing NULL!';
	END IF;
	
	-- check equality of lengths of _total_estimate_conf_numerator and _total_estimate_conf_denominator
	IF (SELECT array_length(_total_estimate_conf_numerator, 1) != array_length(_total_estimate_conf_denominator, 1)) THEN
		RAISE EXCEPTION 'fn_api_save_ratio_config: Function arguments _total_estimate_conf_numerator INT[] and _total_estimate_conf_denominator INT[] must be arrays of the same lengths!';
	END IF;
	

	_query := '
		WITH inserted AS (
			INSERT INTO nfiesta.t_estimate_conf (estimate_type, total_estimate_conf, denominator)
			SELECT 
				2 AS estimate_type,
				tnom.id AS total_estimate_conf,
				tdenom.id AS denominator
			FROM 
				unnest($1) WITH ORDINALITY tnom (id, ord) 
			INNER JOIN 
				unnest($2) WITH ORDINALITY tdenom (id, ord) 
			ON tnom.ord = tdenom.ord
			ON CONFLICT (total_estimate_conf, coalesce(denominator,0)) 
			DO UPDATE SET estimate_type = EXCLUDED.estimate_type
			RETURNING id, total_estimate_conf
		)
		SELECT array_agg(inserted.id ORDER BY tnom.ord) 
		FROM inserted
		INNER JOIN unnest($1) WITH ORDINALITY tnom(id, ord) ON inserted.total_estimate_conf = tnom.id;
		';

	EXECUTE _query INTO estimate_conf_ids USING _total_estimate_conf_numerator, _total_estimate_conf_denominator;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_api_save_ratio_config(INT[], INT[]) IS 
'The function saves configuration of ratio estimators into the nfiesta.t_estimate_conf table. '
'It presumes existence of total configurations for the numerator as well as the denominator of ' 
'the ratio. Any type of total estimators can be combined in the numerator and the denominator. '
'The function accepts arrays of numerator and denominator configuration IDs with matching ordinality '
'(same length, corresponding elements at same positions). If such a of ratio configuration already '
'exists in the table nfiesta.t_estimate_conf, it is updated with the new estimate type (2 for ratio),'
'otherwise a new record is inserted. The function returns the IDs of the saved (updated) ratio '
'configurations.';
-- </function>

-- Update function fn_api_save_greg_total_config with:
-- - Modified to aggregate both output arrays from the same CTE (w_insert_estimate_conf)
-- - Changed w_insert_estimate_conf RETURNING to include both id and total_estimate_conf
-- - Ensures paired correspondence between total_estimate_conf_ids and estimate_conf_ids arrays

-- <function name="fn_api_save_greg_total_config" schema="extschema" src="functions/extschema/configuration/fn_api_save_greg_total_config.sql">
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

-- Function: nfiesta.fn_api_save_greg_total_config(INT, INT[], INT, INT, INT, BOOLEAN)
-- DROP FUNCTION nfiesta.fn_api_save_greg_total_config(INT, INT[], INT, INT, INT, BOOLEAN);

CREATE OR REPLACE FUNCTION nfiesta.fn_api_save_greg_total_config(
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
	RAISE EXCEPTION 'fn_api_save_greg_total_config: Function argument _estimation_period INT must not be NULL!';
END IF;	

IF _variable IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_greg_total_config: Function argument _variable INT must not be NULL!';
END IF;

IF _panel_refyearset_group IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_greg_total_config: Function argument _panel_refyearset_group INT must not be NULL!';
END IF;

IF _force_synthetic IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_greg_total_config: Function argument _force_synthetic BOOLEAN must not be NULL!';
END IF;

IF _estimation_cell IS NULL OR array_length(_estimation_cell, 1) IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_greg_total_config: Function argument _estimation_cell INT[] must not be NULL or empty!';
END IF;

IF _param_area IS NULL OR array_length(_param_area, 1) IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_greg_total_config: Function argument _param_area INT[] must not be NULL or empty!';
END IF;

IF _aux_config IS NULL OR array_length(_aux_config, 1) IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_greg_total_config: Function argument _aux_config INT[] must not be NULL or empty!';
END IF;

IF array_length(_param_area, 1) != array_length(_aux_config, 1) THEN
	RAISE EXCEPTION 'fn_api_save_greg_total_config: Arrays _param_area and _aux_config must have the same length!';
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
	RETURNING id AS estimate_conf, total_estimate_conf
)
SELECT 
	array_agg(total_estimate_conf),
	array_agg(estimate_conf)
FROM w_insert_estimate_conf;';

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

COMMENT ON FUNCTION  nfiesta.fn_api_save_greg_total_config(INT, INT, INT, BOOLEAN, INT[], INT[], INT[]) IS 
'This API function saves the configuration of GREG-map total estimates for multiple estimation cells. '
'The estimation cells must share the same panel and reference year set group, i.e. intersect the '
'same set of sampling strata. The _param_area and _aux_config arrays must have the same length, '
'where each param area corresponds to the aux configuration at the same array position. The function '
'joins the param areas with the estimation cells using the cm_cell2param_area_mapping table. This way '
'the ids from t_aux_conf table are linked to estimation cells. The function returns the list of '
'ids of created or updated records in t_total_estimate_conf and t_estimate_conf tables.';
-- </function>