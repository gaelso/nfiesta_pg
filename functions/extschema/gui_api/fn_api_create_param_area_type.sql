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

	--DROP FUNCTION IF EXISTS nfiesta.fn_api_create_param_area_type(int);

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
				b.gid						AS cell,
				a.id						AS estimation_cell,
				_param_area_type_id				AS param_area_type,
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
			(cell, estimation_cell, param_area_type, geom, label, label_en, description, description_en)
		SELECT
			cell, estimation_cell, param_area_type, geom, label, label_en, description, description_en
		FROM w_param_area
		ORDER BY param_area_type, estimation_cell, cell;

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
				(a.estimation_cell = b.estimation_cell)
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
		-- inferior estimation cells
		WITH RECURSIVE w_inferior_estimation_cells AS
		(
                        SELECT
                                t1.id AS estimation_cell,
                                t2.gid AS param_area
                        FROM
                                nfiesta.c_estimation_cell AS t1
                        INNER JOIN
                                nfiesta.f_a_param_area AS t2
                        ON t1.id = t2.estimation_cell
                        WHERE
                                (t1.estimation_cell_collection = _estimation_cell_collection_id)
                        UNION ALL
                        SELECT
                                t2.cell AS estimation_cell,
                                t1.param_area
                        FROM
                                w_inferior_estimation_cells AS t1
                        INNER JOIN
                                nfiesta.t_estimation_cell_hierarchy AS t2
                        ON t1.estimation_cell = t2.cell_superior
		)
		-- SELECT DISTINCT estimation_cell_collection_id FROM w_inferior_estimation_cells ORDER BY estimation_cell_collection_id;

		INSERT INTO
			nfiesta.cm_cell2param_area_mapping
			(estimation_cell, param_area)
		SELECT
			estimation_cell, param_area
		FROM
			w_inferior_estimation_cells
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
