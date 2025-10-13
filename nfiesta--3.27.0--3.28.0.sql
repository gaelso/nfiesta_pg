--------------------------------------------------------------------------------;
--	Extenze nfiesta - change skript 3.28.0
--------------------------------------------------------------------------------;

-- <function function_name="fn_api_create_model" function_schema="extschema" src="functions/extschema/gui_api/fn_api_create_model.sql">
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
		_model_label_cs			varchar(200)	DEFAULT NULL,
		_model_label_en			varchar(200)	DEFAULT NULL,
		_model_description_cs	text			DEFAULT NULL,
		_model_description_en 	text			DEFAULT NULL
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
			nfiesta.t_model (label, label_en, description, description_en)
		VALUES
			(_model_label_cs, _model_label_en, _model_description_cs, _model_description_en)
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

	-- auxiliary variable ids is null
	SELECT nfiesta.fn_api_create_model(null::int[]);

	-- auxiliary variable ids is empty
	SELECT nfiesta.fn_api_create_model(array[]::int[]);

	-- auxiliary variables do not exist
	SELECT nfiesta.fn_api_create_model(array[0,1,2,3,4,5,6,7]::int[]);

	SELECT nfiesta.fn_api_create_model(array[1,2]::int[],
		'poststratifikace FTY', 'poststratification by FTY',
		'Poststratifikace mapou Forest Type (Copernicus 2018).',
		'Poststratification by Forest Type (Copernicus 2018).');


	SELECT * FROM nfiesta.t_model;

	SELECT * FROM nfiesta.t_model_variables;

	DELETE FROM nfiesta.t_model_variables WHERE (model = 7);

	DELETE FROM nfiesta.t_model WHERE (id = 7);

	*/
-- </function>

-- <function function_name="fn_api_create_param_area_type" function_schema="extschema" src="functions/extschema/gui_api/fn_api_create_param_area_type.sql">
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
--	fn_api_create_param_area_type
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS nfiesta.fn_api_create_param_area_type(int);

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_create_param_area_type
	(
		_estimation_cell_collection_id	int
	)
	RETURNS int
	LANGUAGE plpgsql
	VOLATILE
	SECURITY INVOKER
	AS
	$function$
	DECLARE
		_param_area_type_id int := null;
	BEGIN
		--------------------------------------------------------------------------------;
		-- estimation cell collection id is null
		IF (_estimation_cell_collection_id IS NULL)
		THEN
			RAISE EXCEPTION
			'The identification number of the estimation cell collection must not be null.';
		END IF;

		--------------------------------------------------------------------------------;
		-- estimation cell collection does not exist
		IF (SELECT NOT EXISTS
		   (SELECT a.id
			 FROM nfiesta.c_estimation_cell_collection AS a
			 WHERE (a.id = _estimation_cell_collection_id)))
		THEN
			RAISE EXCEPTION
			'The estimation cell collection (id = %) does not exist.',
			_estimation_cell_collection_id;
		END IF;
		--------------------------------------------------------------------------------;
		-- too many estimation cell collections
		IF (SELECT count(a.id) <> 1
			FROM nfiesta.c_estimation_cell_collection AS a
			WHERE (a.id = _estimation_cell_collection_id))
		THEN
			RAISE EXCEPTION
			'More than one estimation cell collection found for id = %.',
			_estimation_cell_collection_id;
		END IF;

		--------------------------------------------------------------------------------;
		-- 1) Create new parametrization area type for estimation cell collection
		INSERT INTO
			nfiesta.c_param_area_type
			(label, label_en, description, description_en)
		SELECT
			a.label, a.label_en, a.description, a.description_en
		FROM
			nfiesta.c_estimation_cell_collection AS a
		WHERE
			(a.id = _estimation_cell_collection_id)
		RETURNING id
		INTO _param_area_type_id;

		--------------------------------------------------------------------------------;
		-- 2) Copy estimation cell segments into parametization area for new parametrization area type
		WITH w_param_area AS
		(
			SELECT
				b.gid						AS param_area_id,
				a.id						AS param_area_code,
				_param_area_type_id			AS param_area_type,
				b.geom						AS geom,
				a.label						AS label,
				a.label_en					AS label_en,
				a.description				AS description,
				a.description_en			AS description_en
			FROM
				nfiesta.c_estimation_cell 	AS a
			INNER JOIN
				nfiesta.f_a_cell 			AS b
			ON
				((a.id = b.estimation_cell) AND
				(a.estimation_cell_collection = _estimation_cell_collection_id))
		)
		INSERT INTO
			nfiesta.f_a_param_area
			(param_area_id, param_area_code, param_area_type, geom, label, label_en, description, description_en)
		SELECT
			param_area_id, param_area_code, param_area_type, geom, label, label_en, description, description_en
		FROM w_param_area
		ORDER BY param_area_type, param_area_code, param_area_id;

		--------------------------------------------------------------------------------;
		-- 3) Copy mapping plots to parametrization areas
		WITH w_plot2param_area_mapping AS
		(
			SELECT DISTINCT
				b.plot									AS plot,
				a.gid 									AS param_area
			FROM
				nfiesta.f_a_param_area 					AS a
			INNER JOIN
				nfiesta.cm_plot2cell_mapping 			AS b
			ON
				(a.param_area_code::int = b.estimation_cell)
			INNER JOIN
				nfiesta.c_estimation_cell 				AS c
			ON
				((b.estimation_cell = c.id) AND
				(c.estimation_cell_collection = _estimation_cell_collection_id))
			-- only mappings that do not already exist in cm_plot2param_area_mapping
			LEFT JOIN
				nfiesta.cm_plot2param_area_mapping 		AS d
			ON
				((d.plot = b.plot) AND (d.param_area = a.gid))
			WHERE
				((d.plot IS NULL) AND (d.param_area IS NULL))
		)
		INSERT INTO
			nfiesta.cm_plot2param_area_mapping
			(plot, param_area)
		SELECT
			plot, param_area
		FROM
			w_plot2param_area_mapping
		ORDER BY param_area, plot;


		--------------------------------------------------------------------------------;
		-- superior estimation cells
		/*
		WITH RECURSIVE w_superior_estimation_cells AS
		(
			SELECT
				a.id									AS estimation_cell_id,
				a.estimation_cell_collection 			AS estimation_cell_collection_id
			FROM
				nfiesta.c_estimation_cell 				AS a
			WHERE
				(a.estimation_cell_collection = _estimation_cell_collection_id)

			UNION ALL

			SELECT
				c.id									AS estimation_cell_id,
				c.estimation_cell_collection 			AS estimation_cell_collection_id
			FROM
				nfiesta.t_estimation_cell_hierarchy 	AS a
			INNER JOIN
				w_superior_estimation_cells				AS b
			ON
				(a.cell = b.estimation_cell_id)
			INNER JOIN
				nfiesta.c_estimation_cell 				AS c
			ON
				(a.cell_superior = c.id)
		)
		-- SELECT DISTINCT estimation_cell_collection_id FROM w_superior_estimation_cells ORDER BY estimation_cell_collection_id;

		--------------------------------------------------------------------------------;
		--  1	1km-INSPIRE
		--  2	NUTS-1km						--> 2
		--------------------------------------------------------------------------------;
		--  3	NUTS0-1km						--> 2,3
		--  4	NUTS1-1km						--> 2,3,4
		--  5	NUTS2-1km						--> 2,3,4,5
		--  6	NUTS3-1km						--> 2,3,4,5,6
		--------------------------------------------------------------------------------;
		--  7	100km-INSPIRE					--> 2,7
		--  8	50km-INSPIRE					--> 2,7,8
		--  9	25km-INSPIRE					--> 2,7,8,9
		--------------------------------------------------------------------------------;
		-- 10	BIOGEOREGION-1km				--> 2,10
		-- 11	BIOGEOREGION-1km-NUTS0			--> 2,10,11
		--------------------------------------------------------------------------------;
		*/

		--------------------------------------------------------------------------------;
		-- inferior estimation cells
		WITH RECURSIVE w_inferior_estimation_cells AS
		(
			SELECT
				a.id									AS estimation_cell_id,
				a.estimation_cell_collection 			AS estimation_cell_collection_id
			FROM
				nfiesta.c_estimation_cell 				AS a
			WHERE
				(a.estimation_cell_collection = _estimation_cell_collection_id)

			UNION ALL

			SELECT
				c.id									AS estimation_cell_id,
				c.estimation_cell_collection 			AS estimation_cell_collection_id
			FROM
				nfiesta.t_estimation_cell_hierarchy 	AS a
			INNER JOIN
				w_inferior_estimation_cells				AS b
			ON
				(a.cell_superior = b.estimation_cell_id)
			INNER JOIN
				nfiesta.c_estimation_cell 				AS c
			ON
				(a.cell = c.id)
		)
		-- SELECT DISTINCT estimation_cell_collection_id FROM w_inferior_estimation_cells ORDER BY estimation_cell_collection_id;

		--------------------------------------------------------------------------------;
		--  1	1km-INSPIRE						--> 1
		--  2	NUTS-1km						--> 1, 2,3,4,5,6, 7,8,9, 10,11
		--------------------------------------------------------------------------------;
		--  3	NUTS0-1km						--> 1, 3,4,5,6
		--  4	NUTS1-1km						--> 1, 4,5,6
		--  5	NUTS2-1km						--> 1, 5,6
		--  6	NUTS3-1km						--> 1, 6
		--------------------------------------------------------------------------------;
		--  7	100km-INSPIRE					--> 1, 7,8,9
		--  8	50km-INSPIRE					--> 1, 8,9
		--  9	25km-INSPIRE					--> 1, 9
		--------------------------------------------------------------------------------;
		-- 10	BIOGEOREGION-1km				--> 1, 10,11
		-- 11	BIOGEOREGION-1km-NUTS0			--> 1, 11
		--------------------------------------------------------------------------------;

		--------------------------------------------------------------------------------;
		-- 4) Copy mapping of estimation cells to parametrization areas (with all inferior estimation cells)
		,w_cell2param_area_mapping AS
		(
			SELECT DISTINCT
				a.estimation_cell_id					AS estimation_cell,
				b.gid 									AS param_area
			FROM
				w_inferior_estimation_cells				AS a
			INNER JOIN
				nfiesta.f_a_param_area 					AS b
			ON
				(a.estimation_cell_id = b.param_area_code::int)
			-- only mappings that do not already exist in cm_cell2param_area_mapping
			LEFT JOIN
				nfiesta.cm_cell2param_area_mapping 		AS c
			ON
				((c.estimation_cell = a.estimation_cell_id) AND (c.param_area = b.gid))
			WHERE
				((c.estimation_cell IS NULL) AND (c.param_area IS NULL))
		)

		INSERT INTO
			nfiesta.cm_cell2param_area_mapping
			(estimation_cell, param_area)
		SELECT
			estimation_cell, param_area
		FROM
			w_cell2param_area_mapping
		ORDER BY param_area, estimation_cell;

		--------------------------------------------------------------------------------;
		RETURN _param_area_type_id;
	END;
	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_create_param_area_type(int)
	IS 'Function creates new parametrization area type for estimation cell collection.';

	/*
	--------------------------------------------------------------------------------;

	SELECT nfiesta.fn_api_create_param_area_type(null);

	SELECT nfiesta.fn_api_create_param_area_type(0);

	--------------------------------------------------------------------------------;

	SELECT nfiesta.fn_api_create_param_area_type(5);		--> takes 1.5 minutes

	--------------------------------------------------------------------------------;

	-- c_param_area_type (1 row)

	SELECT * FROM nfiesta.c_param_area_type;

	DELETE FROM nfiesta.c_param_area_type;


	-- f_a_param_area (177 rows)

	SELECT count(*) FROM nfiesta.f_a_param_area;

	SELECT * FROM nfiesta.f_a_param_area;

	DELETE FROM nfiesta.f_a_param_area;


	-- cm_plot2param_area_mapping (2 128 280 rows)

	SELECT count(*) FROM nfiesta.cm_plot2param_area_mapping;

	SELECT * FROM nfiesta.cm_plot2param_area_mapping LIMIT 1000;

	DELETE FROM nfiesta.cm_plot2param_area_mapping;


	-- cm_cell2param_area_mapping (177 rows)

	SELECT count(*) FROM nfiesta.cm_cell2param_area_mapping;

	SELECT * FROM nfiesta.cm_cell2param_area_mapping;

	DELETE FROM nfiesta.cm_cell2param_area_mapping;

	--------------------------------------------------------------------------------;
	*/
-- </function>