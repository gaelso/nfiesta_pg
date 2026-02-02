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
CREATE OR REPLACE FUNCTION nfiesta.fn_create_param_area(_param_area_type integer, _estimation_cells integer[])
RETURNS integer []
AS
$function$
DECLARE
	_param_area integer[];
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
	SELECT array_agg(i.gid ORDER BY ic.idx) INTO _param_area 
	FROM inserted i
	INNER JOIN input_cells ic ON i.estimation_cell = ic.estimation_cell;

	-- insert mapping between cells and param_area
	INSERT INTO nfiesta.cm_cell2param_area_mapping(estimation_cell, param_area)
	SELECT ec, pa
	FROM unnest(_estimation_cells, _param_area) AS t(ec, pa);

	-- insert mapping between plots and param_area
	INSERT INTO nfiesta.cm_plot2param_area_mapping(plot, param_area)
	SELECT
		plot, pa
	FROM
		nfiesta.cm_plot2cell_mapping AS pcm
	CROSS JOIN unnest(_estimation_cells, _param_area) AS t(ec, pa)
	WHERE
		pcm.estimation_cell = t.ec;

RETURN _param_area;

END;
$function$
LANGUAGE plpgsql
PARALLEL UNSAFE;

COMMENT ON FUNCTION nfiesta.fn_create_param_area(_param_area_type integer, _estimation_cells integer[]) 
IS 'Function for creation of new parametrization areas from given estimation cells.';
