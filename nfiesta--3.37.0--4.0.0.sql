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

-- Upgrade script from version 3.37.0 to 4.0.0

-- Adding g-Beta matrix and panel reference year set group for phase 1 to the auxiliary configuration table
ALTER TABLE nfiesta.t_aux_conf
ADD COLUMN panel_refyearset_group_phase1 INT NULL;
COMMENT ON COLUMN nfiesta.t_aux_conf.panel_refyearset_group_phase1 IS 'Group of panel and reference year set combinations definng 1st phase sample of two-phase estimators.';

ALTER TABLE nfiesta.t_aux_conf
DROP CONSTRAINT ukey__t_aux_conf;

CREATE UNIQUE INDEX ukey__t_aux_conf ON nfiesta.t_aux_conf (model, param_area, sigma, panel_refyearset_group, COALESCE(panel_refyearset_group_phase1, 0));

ALTER TABLE nfiesta.t_aux_conf
ADD CONSTRAINT fkey__t_aux_conf_panel_refyearset__group_phase1 FOREIGN KEY (panel_refyearset_group_phase1) REFERENCES nfiesta.t_panel_refyearset_group (id);

ALTER TABLE nfiesta.t_aux_conf 
ADD column gbeta JSONB NULL; 
COMMENT ON COLUMN nfiesta.t_aux_conf.gbeta IS 'The g-Beta matrix for GREG estimators in JSON format.';

-- Updates and insert in c_phase_estimate_type table
UPDATE nfiesta.c_phase_estimate_type
SET label = 'FDATA-only-1p'
WHERE id = 1;

UPDATE nfiesta.c_phase_estimate_type
SET label = 'GREG-map-1p'
WHERE id = 2;

UPDATE nfiesta.c_phase_estimate_type
SET label = 'GREG-2p'
WHERE id = 3;

INSERT INTO nfiesta.c_phase_estimate_type (id, label, description) VALUES
(4, 'GREG-map-2p', 'A family of two-phase GREGs (generalised regression estimators) using true (field) data auxiliary data sourced from a larger 1st-phase sample as well from a wall-to-wall map(s).');

-- adding type of estimator into the phase estimate type table
ALTER TABLE nfiesta.t_model
ADD COLUMN phase_estimate_type INT;

UPDATE nfiesta.t_model
SET phase_estimate_type = 2;

ALTER TABLE nfiesta.t_model
ADD CONSTRAINT fkey__t_model_phase_estimate_type FOREIGN KEY (phase_estimate_type) REFERENCES nfiesta.c_phase_estimate_type (id);

ALTER TABLE nfiesta.t_model
ALTER COLUMN phase_estimate_type SET NOT NULL;

DROP FUNCTION nfiesta.fn_api_get_wmodels_sigma_paramtypes(INT [], INT []);

-- Drop old version of fn_api_get_wmodels_and_paramtypes with single parameter
DROP FUNCTION IF EXISTS nfiesta.fn_api_get_wmodels_and_paramtypes(INT []);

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

-- </function>

DROP FUNCTION nfiesta.fn_api_save_aux_config(INT, INT[], BOOL, INT[], TEXT);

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
        _panel_refyearset_group INT[],
		_panel_refyearset_group_phase1 INT[] DEFAULT NULL,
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

IF _panel_refyearset_group IS NULL OR array_length(_panel_refyearset_group, 1) IS NULL THEN
	RAISE EXCEPTION 'Error 04: fn_api_save_aux_config: Function argument _panel_refyearset_group must not be NULL or empty!';
END IF;

IF array_length(_param_area, 1) != array_length(_panel_refyearset_group, 1) THEN
	RAISE EXCEPTION 'Error 05: fn_api_save_aux_config: Arrays _param_area and _panel_refyearset_group must have the same length!';
END IF;

IF _panel_refyearset_group_phase1 IS NOT NULL AND array_length(_panel_refyearset_group_phase1, 1) != array_length(_panel_refyearset_group, 1) THEN
	RAISE EXCEPTION 'Error 06: fn_api_save_aux_config: Arrays _panel_refyearset_group and _panel_refyearset_group_phase1 must have the same length!';
END IF;

IF _panel_refyearset_group_phase1 IS NOT NULL AND array_position(_panel_refyearset_group_phase1, NULL) IS NOT NULL THEN
	RAISE EXCEPTION 'Error 07: fn_api_save_aux_config: Array _panel_refyearset_group_phase1 must not contain NULL elements!';
END IF;

-- Insert records using UNNEST with ORDINALITY
_sql := '
WITH input_data AS (
	SELECT 
		pa.param_area,
		pg.panel_group,
		pgp1.panel_group_phase1,
		pa.ord
	FROM 
		UNNEST($1) WITH ORDINALITY AS pa(param_area, ord)
		JOIN UNNEST($2) WITH ORDINALITY AS pg(panel_group, ord) USING (ord)
		LEFT JOIN UNNEST($6) WITH ORDINALITY AS pgp1(panel_group_phase1, ord) USING (ord)
), w_insert AS (
INSERT INTO nfiesta.t_aux_conf (param_area, model, description, sigma, panel_refyearset_group, panel_refyearset_group_phase1, gbeta)
SELECT param_area, $3, $4, $5, panel_group, panel_group_phase1, NULL
FROM input_data
ORDER BY ord
ON CONFLICT (model, param_area, sigma, panel_refyearset_group, COALESCE(panel_refyearset_group_phase1, 0))
DO UPDATE SET model = EXCLUDED.model
RETURNING id
)
SELECT array_agg(id ORDER BY id) FROM w_insert;';

EXECUTE _sql USING _param_area, _panel_refyearset_group, _model, _aux_description, _sigma, _panel_refyearset_group_phase1 INTO aux_config;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_api_save_aux_config(INT, INT[], BOOLEAN, INT[], INT[], TEXT) IS
'The function saves new records in the t_aux_conf table and returns their ids in '
'the order corresponding to input arrays. It processes paired elements from _param_area, '
'_panel_refyearset_group, and _panel_refyearset_group_phase1 (only GREG-2p) arrays. ' 
'If an identical record already exists in the table, the function suppresses the insertion'
'and only returns its id. The function calls can be paralelised by using ordered subsets of '
'the three input arrays.';

-- </function>

-- <function name="fn_api_create_model" schema="extschema" src="functions/extschema/gui_api/fn_api_create_model.sql">
--
-- Copyright 2017, 2025 NLI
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

--------------------------------------------------------------------------------;
--	fn_api_create_model
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS nfiesta.fn_api_create_model(int, varchar(200), varchar(200), text, text);
	DROP FUNCTION IF EXISTS nfiesta.fn_api_create_model(int[], varchar(200), varchar(200), text, text);

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_create_model
	(
		_auxiliary_variable_ids	int[],
		_model_label_cs			varchar(200),
		_model_label_en			varchar(200),
		_model_description_cs	text,
		_model_description_en 	text
	)
	RETURNS int
	LANGUAGE plpgsql
	VOLATILE
	SECURITY INVOKER
	AS
	$function$
	DECLARE
		_model_id int := null;
		_missing_auxiliary_variable_ids int[] := null;
	BEGIN
		--------------------------------------------------------------------------------;
		-- auxiliary variable ids is null
		IF (_auxiliary_variable_ids IS NULL)
		THEN
			RAISE EXCEPTION
			'The array of identification numbers of the auxiliary variable must not be null.';
		END IF;

		--------------------------------------------------------------------------------;
		-- auxiliary variable ids is empty
		IF (array_length(_auxiliary_variable_ids, 1) IS NULL)
		THEN
			RAISE EXCEPTION
			'The array of identification numbers of the auxiliary variable must not be empty.';
		END IF;

		--------------------------------------------------------------------------------;
		-- labels or descriptins are NULL
		IF _model_label_cs IS NULL THEN
			RAISE EXCEPTION 'Function argument _model_label_cs VARCHAR(200) must not be NULL!';
		END IF;

		IF _model_label_en IS NULL THEN
			RAISE EXCEPTION 'Function argument _model_label_en VARCHAR(200) must not be NULL!';
		END IF;

		IF _model_description_cs IS NULL THEN
			RAISE EXCEPTION 'Function argument _model_description_cs TEXT must not be NULL!';
		END IF;

		IF _model_description_en IS NULL THEN
			RAISE EXCEPTION 'Function argument _model_description_en TEXT must not be NULL!';
		END IF;

		--------------------------------------------------------------------------------;
		-- missing auxiliary variables
		SELECT
			array_agg(a.auxiliary_variable_id)
		FROM
			unnest(_auxiliary_variable_ids) AS a(auxiliary_variable_id)
		LEFT JOIN
			nfiesta.c_auxiliary_variable AS b
		ON
			(a.auxiliary_variable_id = b.id)
		WHERE
			(b.id IS NULL)
		INTO
			_missing_auxiliary_variable_ids;

		-- auxiliary variables do not exist
		IF ((_missing_auxiliary_variable_ids IS NOT NULL) AND
			(array_length(_missing_auxiliary_variable_ids, 1) > 0))
		THEN
			RAISE EXCEPTION
			'The auxiliary variables (id = %) do not exist.',
			_missing_auxiliary_variable_ids;
		END IF;

		--------------------------------------------------------------------------------;
		-- missing model variables
		SELECT
			array_agg(a.auxiliary_variable_id)
		FROM
			unnest(_auxiliary_variable_ids) AS a(auxiliary_variable_id)
		LEFT JOIN
		(
				SELECT DISTINCT
					d.auxiliary_variable AS auxiliary_variable_id
				FROM
					nfiesta.t_variable AS c
			 	INNER JOIN
					nfiesta.c_auxiliary_variable_category AS d
			 	ON
					(c.auxiliary_variable_category = d.id)
			    WHERE
					(d.auxiliary_variable = ANY(_auxiliary_variable_ids))
		) AS b
		ON
			(a.auxiliary_variable_id = b.auxiliary_variable_id)
		WHERE
			(b.auxiliary_variable_id IS NULL)
		INTO
			_missing_auxiliary_variable_ids;

		-- model variables for auxiliary variables do not exist
		IF ((_missing_auxiliary_variable_ids IS NOT NULL) AND
			 (array_length(_missing_auxiliary_variable_ids, 1) > 0))
		THEN
			RAISE EXCEPTION
			'The model variables for auxiliary variables (id = %) do not exist.',
			_missing_auxiliary_variable_ids;
		END IF;

		--------------------------------------------------------------------------------;
		-- insert record for new model
	    INSERT INTO
			nfiesta.t_model (label, label_en, description, description_en, phase_estimate_type)
		VALUES
			(_model_label_cs, _model_label_en, _model_description_cs, _model_description_en, 2)
		RETURNING id INTO _model_id;

		--------------------------------------------------------------------------------;
		-- insert records for model variables
		INSERT INTO
			nfiesta.t_model_variables (variable, model)
		SELECT
			a.id, _model_id
		FROM
			nfiesta.t_variable AS a
		INNER JOIN
			nfiesta.c_auxiliary_variable_category AS b
		ON
			(a.auxiliary_variable_category = b.id)
		WHERE
			(b.auxiliary_variable = ANY(_auxiliary_variable_ids))
		ORDER BY a.id;

		--------------------------------------------------------------------------------;
		RETURN _model_id;
	END;
	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_create_model(int[], varchar(200), varchar(200), text, text)
	IS 'Function creates new model for array of auxiliary variables.';

	/*

	-- auxiliary variable ids is NULL
	SELECT nfiesta.fn_api_create_model(NULL::int[],NULL,NULL,NULL,NULL);

	-- auxiliary variable ids is empty
	SELECT nfiesta.fn_api_create_model(array[]::int[],NULL,NULL,NULL,NULL);

	-- auxiliary variables do not exist
	SELECT nfiesta.fn_api_create_model(array[0,1,2,3,4,5,6,7]::int[],'some_label_cs','some_label_en','some_description_cs','some_description_en');

	-- labels and decriptions are NULL
	SELECT nfiesta.fn_api_create_model(array[1]::int[],NULL,NULL,NULL,NULL);

	SELECT nfiesta.fn_api_create_model(array[1]::int[],
		'poststratifikace FTY', 'poststratification by FTY',
		'Poststratifikace mapou Forest Type (Copernicus 2018).',
		'Poststratification by Forest Type (Copernicus 2018).');


	SELECT * FROM nfiesta.t_model;

	SELECT * FROM nfiesta.t_model_variables;

	DELETE FROM nfiesta.t_model_variables WHERE (model = 7);

	DELETE FROM nfiesta.t_model WHERE (id = 7);

	*/
-- </function>

-- <function name="fn_api_get_data_options4two_phase_config" schema="extschema" src="functions/extschema/configuration/fn_api_get_data_options4two_phase_config.sql">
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

-- Function: nfiesta.nfiesta.fn_api_get_data_options4two_phase_config(INT[], INT[], INT, DOUBLE PRECISION)
-- DROP FUNCTION nfiesta.fn_api_get_data_options4two_phase_config(INT[], INT[], DATE, DATE, DOUBLE PRECISION);

CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_data_options4two_phase_config(
	_estimation_cells INT[], 
	_variables INT[], 
	_estimation_period INT, 
	_panels2p INT[],
	_refyearsets2p INT[],
	_cell_coverage_tolerance DOUBLE PRECISION DEFAULT 1E-3)
RETURNS TABLE (
	estimation_cells INT[], 
	country_id INT,
	country_label VARCHAR(200),
	country_label_en VARCHAR(200),
	country_description TEXT,
	country_description_en TEXT,
	strata_set_id INT,
	strata_set_label VARCHAR(200),
	strata_set_label_en VARCHAR(200),
	strata_set_description TEXT,
	strata_set_description_en TEXT,
	stratum_id INT,
	stratum_label VARCHAR(200),
	stratum_label_en VARCHAR(200),
	stratum_description TEXT,
	stratum_description_en TEXT,
	panel_id INT,
	panel_label	VARCHAR(200),
	panel_label_en	VARCHAR(200),
	panel_description TEXT,
	panel_description_en TEXT,
	reference_year_set_id INT,
	reference_year_set_label VARCHAR(200),
	reference_year_set_label_en VARCHAR(200),
	reference_year_set_description TEXT,
	reference_year_set_description_en TEXT,
	reference_date_begin DATE,
	reference_date_end DATE,
	refyearset_fully_within_estimation_period BOOLEAN,
	share_of_refyearset_intersected_by_estimation_period FLOAT,
	share_of_estimation_period_intersected_by_refyearset FLOAT,
	ssize INT,
	max_ssize_within_estimation_period_and_refyearset BOOLEAN,
	lavel INT,
	hierarchical_2p BOOLEAN,
	longitudinal_2p BOOLEAN
)
AS
$function$
DECLARE
_unsampled_cells_labels TEXT;
_partially_sampled_cells_labels TEXT;
_cells_with_no_data INT[];
_cells_with_no_data_labels TEXT;
_return_query TEXT;

BEGIN
-- checking input arguments for NULL
IF _estimation_cells IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_data_options4two_phase_config: Function argument _estimation_cells INT[] must not be NULL!';
END IF;

IF _estimation_period IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_data_options4two_phase_config: Function argument _estimation_period INT must not be NULL!';
END IF;

-- checking if _estimation_period exists in c_estimation_period table
IF NOT EXISTS (SELECT 1 FROM nfiesta.c_estimation_period WHERE id = _estimation_period) THEN
	RAISE EXCEPTION 'fn_api_get_data_options4two_phase_config: Estimation period (id = %) does not exist in c_estimation_period table!', _estimation_period;
END IF;

IF _variables IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_data_options4two_phase_config: Function argument _variables INT[] must not be NULL!';
END IF;

-- checking if _estimation_cells array does not contain NULL
IF (SELECT array_position(_estimation_cells, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_get_data_options4two_phase_config: Function argument _estimation_cells INT[] must not be an array containing NULL!';
END IF;

-- checking if _variables array does not contain NULL
IF (SELECT array_position(_variables, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_get_data_options4two_phase_config: Function argument _variables INT[] must not be an array containing NULL!';
END IF;

-- checking input arguments for _panels2p
IF _panels2p IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_data_options4two_phase_config: Function argument _panels2p INT[] must not be NULL!';
END IF;

-- checking if _panels2p array does not contain NULL
IF (SELECT array_position(_panels2p, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_get_data_options4two_phase_config: Function argument _panels2p INT[] must not be an array containing NULL!';
END IF;

-- checking input arguments for _refyearsets2p
IF _refyearsets2p IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_data_options4two_phase_config: Function argument _refyearsets2p INT[] must not be NULL!';
END IF;

-- checking if _refyearsets2p array does not contain NULL
IF (SELECT array_position(_refyearsets2p, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_get_data_options4two_phase_config: Function argument _refyearsets2p INT[] must not be an array containing NULL!';
END IF;

-- checking if _panels2p and _refyearsets2p have the same length
IF COALESCE(array_length(_panels2p, 1), 0) != COALESCE(array_length(_refyearsets2p, 1), 0) THEN
	RAISE EXCEPTION 'fn_api_get_data_options4two_phase_config: Function arguments _panels2p and _refyearsets2p must have the same length!';
END IF;

IF _cell_coverage_tolerance >= 1 OR _cell_coverage_tolerance <= 0  THEN
	RAISE EXCEPTION 'fn_api_get_data_options4two_phase_config: Function argument _cell_coverage_tolerance (%) DOUBLE PRECISION must be within the range (0;1)!', _cell_coverage_tolerance;
END IF;

-- check if the estimation cell is intersected by any strata 
WITH w AS (
	SELECT unnest(_estimation_cells) AS unsampled_cells 
	EXCEPT 
	SELECT estimation_cell AS unsampled_cells FROM nfiesta.t_stratum_in_estimation_cell
)
SELECT 
	string_agg(COALESCE(c.label_en, w.unsampled_cells::TEXT), ', ' ORDER BY w.unsampled_cells) AS unsampled_cells_labels
FROM w
LEFT JOIN nfiesta.c_estimation_cell c ON c.id = w.unsampled_cells
INTO _unsampled_cells_labels;

IF _unsampled_cells_labels IS NOT NULL THEN
	RAISE EXCEPTION 'fn_api_get_data_options4two_phase_config: Estimation cell(s) (%) is(are) not intersected by any sampling stratum.', _unsampled_cells_labels;
END IF;

-- checking if estimation cells are fully covered by sampling strata
-- cells' total areas		
-- cell geometry can be divided into smaller blocks, thats why sum() 
WITH w_cell_area AS MATERIALIZED (
	SELECT 
		estimation_cell,
		sum(st_area(geom)) AS cell_area 
	FROM 
		nfiesta.f_a_cell 
	WHERE estimation_cell = ANY($1)
	GROUP BY estimation_cell
), 
-- test if the whole estimation cell is covered by strata
-- the logic must folow stratasets because two stratasets may ne positioned one on top of the other within the same country, so the sum of the strata area must
-- exclude overlaps strata of different stratasets within the same country   
w_strataset_areas_by_cell AS MATERIALIZED ( 
	SELECT 
		t1.estimation_cell,
		t3.country AS country_id,
		t2.strata_set AS strata_set_id,
		sum(t1.area_m2) AS strataset_area_in_cell
	FROM 
		nfiesta.t_stratum_in_estimation_cell AS t1 
	INNER JOIN 
		sdesign.t_stratum AS t2
	ON t1.estimation_cell = ANY($1) AND t1.stratum = t2.id
	INNER JOIN
		sdesign.t_strata_set AS t3
	ON t2.strata_set = t3.id
	GROUP BY t1.estimation_cell, t3.country, t2.strata_set 
), w_max_strataset_area_by_cell AS MATERIALIZED ( -- here we filter the records according to the maximum area covered by one single strataset within a country
	SELECT 
		t1.estimation_cell,
		t1.country_id,
		max(t1.strataset_area_in_cell) AS max_strataset_area_in_cell
	FROM 
		 w_strataset_areas_by_cell  AS t1
	GROUP BY t1.estimation_cell, t1.country_id
), w_cell_area_sampled AS MATERIALIZED (
SELECT
	t1.estimation_cell, 
	sum(max_strataset_area_in_cell) AS cell_area_sampled
FROM	
	w_max_strataset_area_by_cell AS t1
GROUP BY t1.estimation_cell
)
SELECT 
	string_agg(COALESCE(c.label_en, t1.estimation_cell::TEXT), ', ' ORDER BY t1.estimation_cell) AS partially_sampled_cells_labels
FROM 
	w_cell_area AS t1
	INNER JOIN
	w_cell_area_sampled AS t2
	ON t1.estimation_cell = t2.estimation_cell
	LEFT JOIN nfiesta.c_estimation_cell c ON c.id = t1.estimation_cell
WHERE t1.cell_area > t2.cell_area_sampled AND abs(t1.cell_area - t2.cell_area_sampled)::numeric / t1.cell_area::numeric > $6 INTO _partially_sampled_cells_labels;

IF _partially_sampled_cells_labels IS NOT NULL THEN
	RAISE WARNING 'fn_api_get_data_options4two_phase_config: The estimation cell(s) (%) is(are) not fully covered by sampling strata.', _partially_sampled_cells_labels;
END IF;

-- check if data of all variables is available for all input cells
WITH w_strata_in_cell AS MATERIALIZED (
SELECT DISTINCT -- some cells may have more than one intersection geometry with some strata
	t1.estimation_cell,
	t4.id AS country,
	t3.id AS strata_set,
	t2.id AS stratum
	FROM
	nfiesta.t_stratum_in_estimation_cell AS t1
INNER JOIN
	sdesign.t_stratum AS t2
	ON t1.estimation_cell = ANY($1) AND t1.stratum = t2.id 
INNER JOIN
	sdesign.t_strata_set AS t3
ON t2.strata_set = t3.id 
INNER JOIN
	sdesign.c_country AS t4
ON t3.country = t4.id
), w_panels_containing_data AS MATERIALIZED (
SELECT DISTINCT 
	t1.estimation_cell
FROM
	w_strata_in_cell AS t1
INNER JOIN 
	sdesign.t_panel AS t2
ON t1.stratum = t2.stratum
INNER JOIN 
	nfiesta.t_available_datasets AS t3
ON t3.variable = ANY($2) AND t3.panel = t2.id
GROUP BY t1.country, t1.strata_set, t1.stratum, t2.id, t3.reference_year_set, t1.estimation_cell
HAVING array_agg(t3.variable ORDER BY t3.variable) <@ $2 AND array_agg(t3.variable ORDER BY t3.variable) @> $2  
-- we only accept panels and reference yearsets with data available for all _variables 
), w_cells_with_no_data AS MATERIALIZED (
SELECT unnest($1) AS estimation_cell
EXCEPT 
SELECT  estimation_cell FROM w_panels_containing_data
)
SELECT 
	array_agg(w.estimation_cell ORDER BY w.estimation_cell),
	string_agg(COALESCE(c.label_en, w.estimation_cell::TEXT), ', ' ORDER BY w.estimation_cell)
FROM w_cells_with_no_data w
LEFT JOIN nfiesta.c_estimation_cell c ON c.id = w.estimation_cell
INTO _cells_with_no_data, _cells_with_no_data_labels;

IF _cells_with_no_data <@ $1 AND _cells_with_no_data @> $1 THEN 
	RAISE EXCEPTION 'fn_api_get_data_options4two_phase_config: For some of the combinations of input variables and estimation cells there is no plot data at all!';
END IF;

IF _cells_with_no_data IS NOT NULL THEN 
	RAISE WARNING 'fn_api_get_data_options4two_phase_config: Data of input variables is not available for some estimation cells (%)!', _cells_with_no_data_labels;
END IF;

-- prepare and execute the main query returning data options for single phase configuration
_return_query := '
-- Rekurzivní dotaz pro získání všech rodičovských panelů
WITH RECURSIVE w_1p_panels_refyearsets AS 
(
    SELECT 
        p.panel,
        r.refyearset,
        p.pos
    FROM 
        unnest($4) WITH ORDINALITY AS p(panel, pos)
    JOIN 
        unnest($5) WITH ORDINALITY AS r(refyearset, pos) 
    ON p.pos = r.pos
    
), w_parent_panels AS (
    -- Základní případ: vybraný panel
    SELECT 
        t1.id,
        -- t1.panel,
        t1.panel_subset,
        0 AS level,
        t2.refyearset
    FROM sdesign.t_panel AS t1
    INNER JOIN  -- ORDER BY panel
    w_1p_panels_refyearsets AS t2 ON t1.id = t2.panel
    UNION ALL
    -- Rekurzivní část: najdi rodiče aktuálního panelu
    SELECT 
        p.id,
        -- p.panel,
        p.panel_subset,
        pp.level + 1 AS level,
        pp.refyearset
    FROM sdesign.t_panel p
    INNER JOIN w_parent_panels pp ON p.id = pp.panel_subset

 ), w_child_panels AS (
    -- Základní případ: vybraný panel
    SELECT 
        id,
        -- panel,
        panel_subset,
        0 AS level,
        NULL::integer AS refyearset
    FROM sdesign.t_panel AS t1
    INNER JOIN  -- ORDER BY panel
    w_1p_panels_refyearsets AS t2 ON t1.id = t2.panel
    UNION ALL
    -- Rekurzivní část: najdi děti aktuálního panelu
    SELECT 
        p.id,
        -- p.panel,
        p.panel_subset,
        cp.level - 1 AS level,
        cp.refyearset
    FROM sdesign.t_panel p          
    INNER JOIN w_child_panels cp ON p.panel_subset = cp.id
 ), w_strata_in_cell AS MATERIALIZED (
SELECT DISTINCT -- some cells may have more than one intersection geometry with some strata
	t1.estimation_cell,
	t4.id AS country,
	t3.id AS strata_set,
	t2.id AS stratum
	FROM
	nfiesta.t_stratum_in_estimation_cell AS t1
INNER JOIN
	sdesign.t_stratum AS t2
	ON t1.estimation_cell = ANY($1) AND t1.stratum = t2.id 
INNER JOIN
	sdesign.t_strata_set AS t3
ON t2.strata_set = t3.id 
INNER JOIN
	sdesign.c_country AS t4
ON t3.country = t4.id
), w_panels_containing_data AS MATERIALIZED (
SELECT 
	t1.country,
	t1.strata_set,
	t1.stratum,
	t2.id AS panel,
	t3.reference_year_set,
	t1.estimation_cell,
	array_agg(t3.variable ORDER BY t3.variable) AS variables
FROM
	w_strata_in_cell AS t1
INNER JOIN 
	sdesign.t_panel AS t2
ON t1.stratum = t2.stratum
INNER JOIN 
	nfiesta.t_available_datasets AS t3
ON t3.variable = ANY($2) AND t3.panel = t2.id
GROUP BY t1.country, t1.strata_set, t1.stratum, t2.id, t3.reference_year_set, t1.estimation_cell
HAVING array_agg(t3.variable ORDER BY t3.variable) <@ $2 AND array_agg(t3.variable ORDER BY t3.variable) @> $2 
-- we only accept panels and reference yearsets with data available for all _variables   
), w_panels_containing_data_agg AS MATERIALIZED (
SELECT 
	array_agg(country ORDER BY country, strata_set, stratum, panel, reference_year_set) AS countries,
	array_agg(strata_set ORDER BY country, strata_set, stratum, panel, reference_year_set) AS strata_sets,
	array_agg(stratum ORDER BY country, strata_set, stratum, panel, reference_year_set) AS strata,
	array_agg(panel ORDER BY country, strata_set, stratum, panel, reference_year_set) AS panels,
	array_agg(reference_year_set ORDER BY country, strata_set, stratum, panel, reference_year_set) As reference_year_sets,
	estimation_cell
FROM 
	w_panels_containing_data
GROUP BY estimation_cell
), w_agg_data_options_by_cell_combination AS MATERIALIZED ( -- get distinct combinations of countries, stratasets, strata, panels and refyearsets and aggregate cells matching each combination 
SELECT 
	countries,
	strata_sets,
	strata,
	panels,
	reference_year_sets,
	array_agg(estimation_cell) AS estimation_cells
FROM 
	w_panels_containing_data_agg
GROUP BY 
	countries, strata_sets, strata, panels, reference_year_sets
 ), w_data_options_by_cell_combination AS MATERIALIZED ( -- keep combinations of estimation cells but unnest the other fields
SELECT 
	estimation_cells,
	unnest(countries) AS country,
	unnest(strata_sets) AS strata_set,
	unnest(strata) AS stratum,
	unnest(panels) AS panel,
	unnest(reference_year_sets) AS reference_year_set
FROM w_agg_data_options_by_cell_combination
), w_estimation_period AS MATERIALIZED ( -- define estimation period as tsrange
	SELECT
		estimate_date_begin AS estimate_date_begin,
		estimate_date_end AS estimate_date_end
	FROM 
		nfiesta.c_estimation_period
	WHERE id = $3
), w_data_options_with_ranges AS MATERIALIZED ( -- attach time ranges to the data
SELECT 
		t1.*,
		coalesce(t2.reference_date_begin, t3.reference_date_begin) AS reference_date_begin,
		coalesce(t2.reference_date_end, t4.reference_date_end) AS reference_date_end,
		CASE WHEN coalesce(t2.reference_date_begin, t3.reference_date_begin) >= t5.estimate_date_begin AND coalesce(t2.reference_date_end, t4.reference_date_end) <= t5.estimate_date_end THEN TRUE
		ELSE FALSE
		END AS refyearset_fully_within_estimation_period,
		tsrange(coalesce(t2.reference_date_begin, t3.reference_date_begin), coalesce(t2.reference_date_end, t4.reference_date_end)) AS data_range,
		tsrange(t5.estimate_date_begin, t5.estimate_date_end) estimation_period_range,
		tsrange(coalesce(t2.reference_date_begin, t3.reference_date_begin), coalesce(t2.reference_date_end, t4.reference_date_end))*tsrange(t5.estimate_date_begin, t5.estimate_date_end) AS intersection_range		
FROM 
	w_data_options_by_cell_combination AS t1
INNER JOIN 
	sdesign.t_reference_year_set AS t2
ON t1.reference_year_set = t2.id
LEFT JOIN 
	sdesign.t_reference_year_set AS t3
ON t2.reference_year_set_begin = t3.id
LEFT JOIN 
	sdesign.t_reference_year_set AS t4
ON t2.reference_year_set_end = t4.id
CROSS JOIN 
	w_estimation_period AS t5
), w_panels_refyearset_available AS MATERIALIZED (
SELECT 
	t1.estimation_cells,
	t1.country AS country_id,
	t2.label::VARCHAR(200) AS country_label,
	coalesce(t2.label_en, t2.label)::VARCHAR(200) AS country_label_en,
	t2.description::TEXT AS country_description,
	coalesce(t2.description_en, t2.description)::TEXT AS country_description_en,
	t1.strata_set AS strata_set_id,
	t3.strata_set::VARCHAR(200) AS strata_set_label, 
	t3.strata_set::VARCHAR(200) AS strata_set_label_en,
	t3.label::TEXT AS strata_set_description,
	t3.label::TEXT AS strata_set_description_en,
	t1.stratum AS stratum_id,
	t4.stratum::VARCHAR(200) AS stratum_label, 
	t4.stratum::VARCHAR(200) AS stratum_label_en,
	t4.label::TEXT AS stratum_description,
	t4.label::TEXT AS stratum_description_en,
	t1.panel AS panel_id,
	t5.panel::VARCHAR(200) AS panel_label,
	t5.panel::VARCHAR(200) AS panel_label_en,
	t5.label::TEXT AS panel_description,
	t5.label::TEXT AS panel_description_en,
	t1.reference_year_set AS reference_year_set_id,
	t6.reference_year_set::VARCHAR(200) AS reference_year_set_label,
	t6.reference_year_set::VARCHAR(200) AS reference_year_set_label_en,
	t6.label::TEXT AS reference_year_set_description, 
	t6.label::TEXT AS reference_year_set_description_en,
	t1.reference_date_begin,
	t1.reference_date_end,
	t1.refyearset_fully_within_estimation_period,
	CASE WHEN isempty(intersection_range) = FALSE THEN
		round((EXTRACT(DAYS FROM (upper(intersection_range) - lower(intersection_range))) / EXTRACT(DAYS FROM (upper(data_range) - lower(data_range))))::NUMERIC,1)::FLOAT -- interval of reference period
	ELSE
		0::FLOAT
	END AS share_of_refyearset_intersected_by_estimation_period,
	CASE WHEN isempty(intersection_range) = FALSE THEN
		round((EXTRACT(DAYS FROM (upper(intersection_range) - lower(intersection_range))) / EXTRACT(DAYS FROM (upper(estimation_period_range) - lower(estimation_period_range))))::NUMERIC, 1)::FLOAT
		ELSE 0::FLOAT 
	END AS share_of_estimation_period_intersected_by_refyearset,
	t5.plot_count AS ssize,
	CASE 
		WHEN max(t5.plot_count) OVER (PARTITION BY t1.estimation_cells, t1.country, t1.strata_set, t1.stratum, t1.refyearset_fully_within_estimation_period, t1.reference_year_set) = t5.plot_count THEN TRUE 
		ELSE FALSE 
	END AS max_ssize_within_estimation_period_and_refyearset 
FROM 
	w_data_options_with_ranges AS t1
INNER JOIN 
	sdesign.c_country AS t2
ON t1.country = t2.id
INNER JOIN 
	sdesign.t_strata_set AS t3
ON t1.strata_set = t3.id
INNER JOIN 
	sdesign.t_stratum AS t4
ON t1.stratum = t4.id
INNER JOIN 
	sdesign.t_panel AS t5
ON t1.panel = t5.id
INNER JOIN 
	sdesign.t_reference_year_set AS t6
ON t1.reference_year_set = t6.id
), w_available_parent_panels AS (
    SELECT * FROM w_panels_refyearset_available 
    WHERE 
        panel_id IN (SELECT id FROM w_parent_panels)
), w_available_non_sibling_panels AS (
    SELECT * FROM w_panels_refyearset_available
    WHERE 
        panel_id NOT IN (SELECT id FROM w_child_panels)
)
-- Výběr všech rodičovských panelů, které jsou v seznamu dostupných panelů
SELECT 
    t1.*, 
    t2.level, 
    CASE WHEN t2.level >= 0  AND t2.refyearset = t1.reference_year_set_id THEN true ELSE FALSE END AS hierarchical_2p,
    CASE WHEN (t2.level IS NULL OR t2.level = 0)  AND t2.refyearset != t1.reference_year_set_id  THEN true ELSE false END AS longitudinal_2p 
FROM 
    w_available_parent_panels AS t1 INNER JOIN w_parent_panels AS t2 ON t1.panel_id = t2.id

UNION 

SELECT 
    t1.*, 
    t2.level, 
    CASE WHEN t2.level >= 0  AND t2.refyearset = t1.reference_year_set_id THEN true ELSE FALSE END AS hierarchical_2p,
    CASE WHEN (t2.level IS NULL OR t2.level = 0)  AND t2.refyearset != t1.reference_year_set_id  THEN true ELSE false END AS longitudinal_2p 
FROM 
    w_available_non_sibling_panels AS t1 LEFT JOIN w_parent_panels AS t2 ON t1.panel_id = t2.id
WHERE 
    panel_id NOT IN (SELECT panel_id FROM w_available_parent_panels)'; 

RETURN QUERY EXECUTE _return_query USING _estimation_cells, _variables, _estimation_period, _panels2p, _refyearsets2p;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_api_get_data_options4two_phase_config(INT[], INT[], INT, INT[], INT[], DOUBLE PRECISION) IS 
'This function is used for the selection of the 1st-phase sample data in two-phase estimation. It returns unique sets of '
'panel and reference-year set pairs by combinations of estimation cells. The returned panels are parents of the input panels'
'(_panels2p) or the same as the input panels. Based on this data, the user chooses panels and reference-year sets for each '
'group of cells intersecting specific combination of countries, strata sets and sampling strata. The attributes hierarchical_2p '
'and longitudinal_2p indicate whether the panel reference-year set combination can be used for hierarchical or longitudinal ' 
'two-phase estimation, respectively. These are used as filters in the GUI.';

-- </function>

DROP FUNCTION nfiesta.fn_api_save_gregmap_total_config(INT, INT, INT, BOOLEAN, INT[], INT[], INT[]);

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

COMMENT ON FUNCTION  nfiesta.fn_api_save_greg_total_config(INT, INT, INT, BOOLEAN, INT[], INT[], INT[]) IS 
'This API function saves the configuration of GREG-map total estimates for multiple estimation cells. '
'The estimation cells must share the same panel and reference year set group, i.e. intersect the '
'same set of sampling strata. The _param_area and _aux_config arrays must have the same length, '
'where each param area corresponds to the aux configuration at the same array position. The function '
'joins the param areas with the estimation cells using the cm_cell2param_area_mapping table. This way '
'the ids from t_aux_conf table are linked to estimation cells. The function returns the list of '
'ids of created or updated records in t_total_estimate_conf and t_estimate_conf tables.';
-- </function>