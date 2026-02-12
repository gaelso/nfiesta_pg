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

-- Upgrade script from version 3.35.0 to 4.0.0
-- configuration of two-phase estimators  

/*
ALTER TABLE nfiesta.t_aux_conf 
ADD column gbeta JSON NULL; 
COMMENT ON COLUMN nfiesta.t_aux_conf.gbeta IS 'The g-Beta matrix for GREG estimators in JSON format.';

ALTER TABLE nfiesta.t_aux_conf
ADD COLUMN panel_refyearset_group_phase1 INT NULL;
COMMENT ON COLUMN nfiesta.t_aux_conf.panel_refyearset_group_phase1 IS 'Group of panel and reference year set combinations definng 1st phase sample of two-phase estimators.';

ALTER TABLE nfiesta.t_aux_conf
DROP CONSTRAINT ukey__t_aux_conf;

ALTER TABLE nfiesta.t_aux_conf
ADD CONSTRAINT ukey__t_aux_conf UNIQUE (model, param_area, sigma, panel_refyearset_group, panel_refyearset_group_phase1);

ALTER TABLE nfiesta.t_aux_conf
ADD CONSTRAINT fkey__t_aux_conf_panel_refyearset__group_phase1 REFERENCES nfiesta.t_panel_refyearset_group (id);

*/

DROP FUNCTION nfiesta.fn_api_get_wmodels_and_paramtypes(INT[]);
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

-- array of estimation cell collections related to the input estimation cells
SELECT ARRAY(SELECT DISTINCT t1.estimation_cell_collection FROM nfiesta.c_estimation_cell AS t1 WHERE t1.id = ANY(_estimation_cells)) 
INTO _input_cell_collection;

-- test if the length of _input_cell_collection is  exactly 1 (all inpout cells belong to one collction only)
IF array_length(_input_cell_collection,1) IS DISTINCT FROM 1 THEN
	RAISE EXCEPTION 'Error 03: fn_api_get_wmodels_and_paramtypes: Input estimation cells must belong to exactly one estimation cell collection!';
END IF;

-- compose the return query
_return_query := '
	WITH w_cells AS (
		SELECT unnest($1) AS input_cell
	), w_n_model_variables AS (
	SELECT
		t1.id AS model_id, 
		t1.label AS model_label,
		t1.label_en AS model_label_en, 
		t1.description AS model_description,
		t1.description_en AS model_description_en,
		count(*) AS n_model_variables 
	FROM nfiesta.t_model AS t1 
	INNER JOIN 
		nfiesta.t_model_variables AS t2 
		ON t1.id = t2.model
	GROUP BY t1.id, t1.label, t1.label_en, t1.description, t1.description_en
	), w_n_variables_with_totals AS (
	SELECT 	
		t2.model AS model_id,
		t1.input_cell,
		count(*) AS n_variables_with_totals	
 	FROM
		w_cells AS t1
	CROSS JOIN
		nfiesta.t_model_variables AS t2
	INNER JOIN 
		nfiesta.t_aux_total AS t3 ON t3.variable = t2.variable AND t3.estimation_cell = t1.input_cell 
	GROUP BY t2.model, t1.input_cell
	), w_eligible_models AS ( -- totals available for all input estimation cells
	SELECT 
		t1.	model_id, 
		t1.model_label,
		t1.model_label_en, 
		t1.model_description,
		t1.model_description_en,
		array_agg(DISTINCT t2.input_cell) AS input_cells
	FROM w_n_model_variables AS t1
	INNER JOIN w_n_variables_with_totals AS t2 ON t2.model_id = t1.model_id	
	WHERE t1.n_model_variables = t2.n_variables_with_totals
    GROUP BY t1.model_id, t1.model_label, t1.model_label_en, t1.model_description, t1.model_description_en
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
	t1.param_area_type_id, 
	t1.param_area_type_label, 
	t1.param_area_type_label_en,
	t1.param_area_type_description, 
	t1.param_area_type_description_en,
	t2.model_id,
	t2.model_label, 
	t2.model_label_en, 
	t2.model_description, 
	t2.model_description_en,
	count(DISTINCT input_cell_param_areas) AS n_cells,
	array_agg(DISTINCT input_cell_param_areas) AS cells
FROM w_eligible_param_area_types AS t1
CROSS JOIN LATERAL unnest(t1.input_cells) AS input_cell_param_areas
CROSS JOIN w_eligible_models AS t2
CROSS JOIN LATERAL unnest(t2.input_cells) AS input_cell_models
WHERE input_cell_param_areas = input_cell_models
GROUP BY t1.param_area_type_id, t1.param_area_type_label, t1.param_area_type_label_en,
	t1.param_area_type_description, t1.param_area_type_description_en,
	t2.model_id, t2.model_label, t2.model_label_en, t2.model_description, t2.model_description_en'; 

-- execute the return query
RETURN QUERY EXECUTE _return_query USING _estimation_cells, _input_cell_collection;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_api_get_wmodels_and_paramtypes(integer[]) IS 
'For set of input estimation cells, the function returns possible combinations of parametrisation area types '
'and working models for GREG estimation with a possibly reduced list of cells for which estimates can be configured.'
'The reduction is due to the availability of auxiliary totals combined with the requirement of full coverage of '
'parametrisation areas by estimation cells.';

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

-- </function>:
DROP FUNCTION nfiesta.fn_api_save_aux_config(INT, INT, BOOLEAN, INT, TEXT);
-- <function name="fn_api_save_aux_config" schema="extschema" src="functions/extschema/configuration/fn_api_save_aux_config.sql">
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


-- DROP FUNCTION nfiesta.fn_api_save_aux_config(INT, INT[], BOOL, INT[], TEXT)
CREATE OR REPLACE FUNCTION nfiesta.fn_api_save_aux_config(
		_model INT, 
        _param_area INT[],
        _sigma BOOLEAN,
        _panel_group INT[],
        _aux_description TEXT DEFAULT 'fn_api_save_aux_config',
        OUT aux_config INT[]
)
AS
$function$
DECLARE 
_sql TEXT;

BEGIN

IF _model IS NULL THEN
	RAISE EXCEPTION 'Error 01: fn_api_save_aux_config: Function argument _model must not be NULL!';
END IF;

IF _param_area IS NULL OR array_length(_param_area, 1) IS NULL THEN
	RAISE EXCEPTION 'Error 02: fn_api_save_aux_config: Function argument _param_area must not be NULL or empty!';
END IF;

IF _sigma IS NULL THEN
	RAISE EXCEPTION 'Error 03: fn_api_save_aux_config: Function argument _sigma must not be NULL!';
END IF;

IF _panel_group IS NULL OR array_length(_panel_group, 1) IS NULL THEN
	RAISE EXCEPTION 'Error 04: fn_api_save_aux_config: Function argument _panel_group must not be NULL or empty!';
END IF;

IF array_length(_param_area, 1) != array_length(_panel_group, 1) THEN
	RAISE EXCEPTION 'Error 05: fn_api_save_aux_config: Arrays _param_area and _panel_group must have the same length!';
END IF;

-- Insert records using UNNEST with ORDINALITY
_sql := '
WITH input_data AS (
	SELECT 
		pa.param_area,
		pg.panel_group,
		pa.ord
	FROM 
		UNNEST($1) WITH ORDINALITY AS pa(param_area, ord)
		JOIN UNNEST($2) WITH ORDINALITY AS pg(panel_group, ord) USING (ord)
), w_insert AS (
INSERT INTO nfiesta.t_aux_conf (param_area, model, description, sigma, panel_refyearset_group)
SELECT param_area, $3, $4, $5, panel_group
FROM input_data
ORDER BY ord
ON CONFLICT (model, param_area, sigma, panel_refyearset_group)
DO UPDATE SET model = EXCLUDED.model
RETURNING id
)
SELECT array_agg(id ORDER BY id) FROM w_insert;';

EXECUTE _sql USING _param_area, _panel_group, _model, _aux_description, _sigma INTO aux_config;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_api_save_aux_config(INT, INT[], BOOLEAN, INT[], TEXT) IS 
'The function saves new records in the t_aux_conf table and returns their ids in '
'the order corresponding to input arrays. It processes paired elements from '
'_param_area and _panel_group arrays. If an identical record already exists in the '
'table, the function suppresses the insertion and only returns its id.';

/*
-- testing false inputs

SELECT * FROM nfiesta.c_panel_refyearset_group

-- passing NULL for _model
SELECT * FROM nfiesta.fn_api_save_aux_config(NULL, ARRAY[1], TRUE, ARRAY[1]);

-- passing NULL for _param_area
SELECT * FROM nfiesta.fn_api_save_aux_config(1, NULL,  TRUE, ARRAY[1]);

-- passing NULL for _sigma 
SELECT * FROM nfiesta.fn_api_save_aux_config(1, ARRAY[1],  NULL, ARRAY[1]);

-- passing NULL for _panel_group 
SELECT * FROM nfiesta.fn_api_save_aux_config(1, ARRAY[1],  TRUE, NULL);

-- passing arrays of different lengths
SELECT * FROM nfiesta.fn_api_save_aux_config(1, ARRAY[1,2],  TRUE, ARRAY[1]);


-- testing valid inputs

 -- without description, default description - function name 
SELECT * FROM nfiesta.fn_api_save_aux_config(1, ARRAY[1], TRUE, ARRAY[1]);
SELECT * FROM nfiesta.t_aux_conf ORDER BY id DESC limit 1;

-- specific description 
SELECT * FROM nfiesta.fn_api_save_aux_config(1, ARRAY[1], FALSE, ARRAY[1], 'test call');
SELECT * FROM nfiesta.t_aux_conf ORDER BY id DESC limit 1;

-- repeated insert show the existing record and raises notice
SELECT * FROM nfiesta.fn_api_save_aux_config(1, ARRAY[1], FALSE, ARRAY[1], 'test call');
SELECT * FROM nfiesta.t_aux_conf ORDER BY id DESC limit 1;

-- multiple records at once
SELECT * FROM nfiesta.fn_api_save_aux_config(1, ARRAY[1,2,3], TRUE, ARRAY[1,2,3], 'multiple records');
SELECT * FROM nfiesta.t_aux_conf WHERE description = 'multiple records' ORDER BY id;
*/

-- </function>

DROP FUNCTION nfiesta.fn_create_param_area(INT, INT[], varchar);
-- <function name="fn_create_param_area" schema="extschema" src="functions/extschema/configuration/fn_create_param_area.sql">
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

-- Function: nfiesta.fn_create_param_area(integer, regclass)
--DROP FUNCTION nfiesta.fn_create_param_area(integer,integer[]);
CREATE OR REPLACE FUNCTION nfiesta.fn_create_param_area(
	_param_area_type integer, 
	_estimation_cells integer[],
	OUT param_area integer[])
AS
$function$
DECLARE
	_unknown_cells integer[];
BEGIN
	-- check NOT NULL input parameters
	IF _param_area_type IS NULL THEN
		RAISE EXCEPTION 'fn_create_param_area: Parameter _param_area_type cannot be NULL!';
	END IF;
	
	IF _estimation_cells IS NULL THEN
		RAISE EXCEPTION 'fn_create_param_area: Parameter _estimation_cells cannot be NULL!';
	END IF;
	
	IF array_length(_estimation_cells, 1) IS NULL OR array_length(_estimation_cells, 1) = 0 THEN
		RAISE EXCEPTION 'fn_create_param_area: Parameter _estimation_cells cannot be empty!';
	END IF;
	
	IF EXISTS (SELECT 1 FROM unnest(_estimation_cells) AS ec WHERE ec IS NULL) THEN
		RAISE EXCEPTION 'fn_create_param_area: Array _estimation_cells cannot contain NULL values!';
	END IF;
	
	-- check if param_area_type exists in c_param_area_type
	IF NOT EXISTS (SELECT 1 FROM nfiesta.c_param_area_type WHERE id = _param_area_type) THEN
		RAISE EXCEPTION 'fn_create_param_area: Parameter _param_area_type (%) does not exist in c_param_area_type!', _param_area_type;
	END IF;
	
	-- find out, if there are estimation cells given in parameter
	_unknown_cells := (
		SELECT array_agg(estimation_cell ORDER BY estimation_cell)
		FROM
			(SELECT unnest(_estimation_cells) AS estimation_cell
			EXCEPT
			SELECT id FROM nfiesta.c_estimation_cell) AS t1
	);

	-- if there are not -> exception
	IF _unknown_cells IS NOT NULL
	THEN
		RAISE EXCEPTION 'fn_create_param_area: Estimation cell(s) (%) do(es) not exist in lookup c_estimation_cell!', _unknown_cells;
	END IF;

	-- insert new param area records for each cell and collect gids
	WITH input_cells AS (
		SELECT ec AS estimation_cell, idx
		FROM unnest(_estimation_cells) WITH ORDINALITY AS t(ec, idx)
	),
	inserted AS (
		INSERT INTO nfiesta.f_a_param_area (
			cell, estimation_cell, param_area_type, geom, label, label_en, description, description_en)
		SELECT
			t1.gid,
			t1.estimation_cell,
			_param_area_type,
			t1.geom,
			t2.label AS label,
			t2.label AS label_en,
			t2.description AS description,
			t2.description AS description_en
		FROM
			nfiesta.f_a_cell AS t1
		INNER JOIN nfiesta.c_estimation_cell AS t2
		ON	t1.estimation_cell = ANY (_estimation_cells) AND t1.estimation_cell = t2.id
		RETURNING gid, estimation_cell
	)
	SELECT array_agg(i.gid ORDER BY ic.idx) INTO param_area 
	FROM inserted i
	INNER JOIN input_cells ic ON i.estimation_cell = ic.estimation_cell;

	-- insert mapping between cells and param_area
	INSERT INTO nfiesta.cm_cell2param_area_mapping(estimation_cell, param_area)
	SELECT ec, pa
	FROM unnest(_estimation_cells, param_area) AS t(ec, pa);

	-- insert mapping between plots and param_area
	INSERT INTO nfiesta.cm_plot2param_area_mapping(plot, param_area)
	SELECT
		plot, pa
	FROM
		nfiesta.cm_plot2cell_mapping AS pcm
	CROSS JOIN unnest(_estimation_cells, param_area) AS t(ec, pa)
	WHERE
		pcm.estimation_cell = t.ec;
END;
$function$
LANGUAGE plpgsql
PARALLEL UNSAFE;

COMMENT ON FUNCTION nfiesta.fn_create_param_area(_param_area_type integer, _estimation_cells integer[]) 
IS 'Function for creation of new parametrization areas from given estimation cells.';

-- </function>

DROP FUNCTION nfiesta.fn_api_save_gregmap_total_config(INT, INT, INT, INT, INT, BOOLEAN, INT, BOOLEAN);
-- <function name="fn_api_save_gregmap_total_config" schema="extschema" src="functions/extschema/configuration/fn_api_save_gregmap_total_config.sql">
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

-- </function>

-- <function name="fn_api_get_strata4paramareas" schema="extschema" src="functions/extschema/configuration/fn_api_get_strata4paramareas.sql">
CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_strata4paramareas(
	_param_area_type INT,
    _cells INT[]
)
RETURNS TABLE (
	param_area_id INT,
    stratum_id INT[]
)
AS
$function$
DECLARE 
_sql TEXT;

BEGIN

IF _param_area_type IS NULL THEN
	RAISE EXCEPTION 'Error 01: fn_api_get_strata4paramareas: Function argument _param_area_type must not be NULL!';
END IF;

IF _cells IS NULL OR array_length(_cells, 1) IS NULL THEN
    RAISE EXCEPTION 'Error 02: fn_api_get_strata4paramareas: Function argument _cells must not be NULL or empty!';
END IF;

_sql := '
SELECT 
    pcm.param_area AS param_area_id,
    array_agg(DISTINCT tsiec.stratum) AS stratum_id
FROM 
    nfiesta.cm_cell2param_area_mapping AS pcm
INNER JOIN nfiesta.f_a_param_area AS pa
    ON pcm.estimation_cell = ANY($1) and pa.param_area_type = $2 AND pa.gid = pcm.param_area
INNER JOIN nfiesta.t_stratum_in_estimation_cell AS tsiec
    ON pcm.estimation_cell = tsiec.estimation_cell
GROUP BY pcm.param_area';

RETURN QUERY EXECUTE _sql USING _cells, _param_area_type;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_api_get_strata4paramareas(INT, INT[]) IS 
'The function returns sets of strata by paramaterisation areas of given type.'
'The list of paramaterisaton areas is determined by the estimation cells given '
'in input array _cells.';

/*
-- testing invalid inputs

-- test NULL for _param_area_type argument
SELECT * FROM nfiesta.fn_api_get_strata4paramareas(NULL, ARRAY[1,2,3]);

-- test NULL for _cells argument
SELECT * FROM nfiesta.fn_api_get_strata4paramareas(1, NULL);

-- test empty array for _cells argument
SELECT * FROM nfiesta.fn_api_get_strata4paramareas(1, ARRAY[]::INT[]);

-- testing valid inputs

-- get strata for param area type 1 and cells
SELECT * FROM nfiesta.fn_api_get_strata4paramareas(1, ARRAY[55,56,60]);

-- get strata for single cell
SELECT * FROM nfiesta.fn_api_get_strata4paramareas(3, ARRAY[55]);
*/


-- </function>

-- <function name="fn_api_save_panel_refyearset_group" schema="extschema" src="functions/extschema/configuration/fn_api_save_panel_refyearset_group.sql">
CREATE OR REPLACE FUNCTION nfiesta.fn_api_save_panel_refyearset_group(_panels INT[], _refyearsets INT[], _label VARCHAR(200), _description TEXT, 
	_label_en VARCHAR(200), _description_en TEXT)
RETURNS INT
AS
$function$
BEGIN
-- testing input parameters if not NULL
IF _panels IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_panel_refyearset_group: Function argument _panels INT[] must not be NULL!';
END IF;

IF _refyearsets IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_panel_refyearset_group: Function argument _refyearsets INT[] must not be NULL!';
END IF;

IF _label IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_panel_refyearset_group: Function argument _label VARCHAR(200) must not be NULL!';
END IF;

IF _description IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_panel_refyearset_group: Function argument _description TEXT must not be NULL!';
END IF;


IF _label_en IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_panel_refyearset_group: Function argument _label_en VARCHAR(200) must not be NULL!';
END IF;

IF _description_en IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_panel_refyearset_group: Function argument _description_en TEXT must not be NULL!';
END IF;

-- checking input arrays if they do not contain NULL
IF (SELECT array_position(_panels, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_save_panel_refyearset_group:  Function argument _panels INT[] must not be an array containing NULL!';
END IF;

IF (SELECT array_position(_refyearsets, NULL) IS NOT NULL AND EXISTS (SELECT 1 FROM unnest(_refyearsets) AS x WHERE x IS NOT NULL)) THEN
	RAISE EXCEPTION 'fn_api_save_panel_refyearset_group:  Function argument _refyearsets INT[] must either contain only NULL or only NOT NULL values, not a mix!';
END IF;

-- check equality of lengths of _panels and _refyearsets
IF (SELECT array_length(_panels, 1) != array_length(_refyearsets, 1)) THEN
	RAISE EXCEPTION 'fn_api_save_panel_refyearset_group: Function arguments _panels INT[] and _refyearsets INT[] must be arrays of the same lengths!';
END IF;

RETURN nfiesta.fn_save_panel_refyearset_group(_panels, _refyearsets, _label, _description, _label_en, _description_en); 

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION  nfiesta.fn_api_save_panel_refyearset_group(INT[], INT[], VARCHAR(200), TEXT, VARCHAR(200), TEXT) IS 
'This is a wrapper API function. Unlike the internally called fn_save_panel_refyearset_group '
'this API has no defaults. More specifically, labels and descriptions must always be provided. '
'The function returns a unique identifier of the newly inserted group';
-- </function>