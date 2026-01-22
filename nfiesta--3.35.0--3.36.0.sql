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
-- 1. add column estimation_cell_collection to t_stratum_in_estimation_cell
ALTER TABLE nfiesta.t_stratum_in_estimation_cell
    ADD COLUMN estimation_cell_collection integer;

ALTER TABLE nfiesta.t_stratum_in_estimation_cell
    ADD CONSTRAINT fkey_t_stratum_in_estimation_cell_estimation_cell_collection
    FOREIGN KEY (estimation_cell_collection)
    REFERENCES nfiesta.c_estimation_cell_collection (id)
    ON UPDATE CASCADE ON DELETE NO ACTION;

CREATE INDEX idx_t_stratum_in_estimation_cell_estimation_cell_collection
    ON nfiesta.t_stratum_in_estimation_cell (estimation_cell_collection);

UPDATE nfiesta.t_stratum_in_estimation_cell
SET estimation_cell_collection = t1.estimation_cell_collection
FROM nfiesta.c_estimation_cell AS t1
WHERE t_stratum_in_estimation_cell.estimation_cell = t1.id;

-- 2. adjust param area columns

drop view if exists nfiesta.v_conf_overview;
ALTER TABLE nfiesta.f_a_param_area RENAME COLUMN param_area_id TO cell;
ALTER TABLE nfiesta.f_a_param_area RENAME COLUMN param_area_code TO estimation_cell;

ALTER TABLE nfiesta.f_a_param_area ALTER COLUMN estimation_cell TYPE integer USING estimation_cell::integer;

ALTER TABLE nfiesta.f_a_param_area ADD CONSTRAINT fkey_f_a_param_area_cell
    FOREIGN KEY (cell)
    REFERENCES nfiesta.f_a_cell (gid)
    ON UPDATE CASCADE ON DELETE NO ACTION;

ALTER TABLE nfiesta.f_a_param_area ADD CONSTRAINT fkey_f_a_param_area_estimation_cell
    FOREIGN KEY (estimation_cell)
    REFERENCES nfiesta.c_estimation_cell (id)
    ON UPDATE CASCADE ON DELETE NO ACTION;

CREATE INDEX idx_f_a_param_area_cell
    ON nfiesta.f_a_param_area (cell);

CREATE INDEX idx_f_a_param_area_estimation_cell
    ON nfiesta.f_a_param_area (estimation_cell);   


-- <function name="fn_api_create_param_area_type" schema="extschema" src="functions/extschema/gui_api/fn_api_create_param_area_type.sql">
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

<<<<<<< HEAD:nfiesta--3.33.0--3.40.0.sql
	-- ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_panel_refyearset_groups4stratum(bool, int);

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_panel_refyearset_groups4stratum(int);
=======
	--DROP FUNCTION IF EXISTS nfiesta.fn_api_create_param_area_type(int);
>>>>>>> 977cf71a3512d52a0bb25215f3e48f6579b75d9b:nfiesta--3.33.0--3.34.0.sql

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

-- </function>

-- <function name="fn_2p_est_configuration" schema="extschema" src="functions/extschema/configuration/fn_2p_est_configuration.sql">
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

<<<<<<< HEAD:nfiesta--3.33.0--3.40.0.sql
--------------------------------------------------------------------------------;
--	fn_api_get_list_of_estimation_cell_collections
--------------------------------------------------------------------------------;

	-- ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_list_of_estimation_cell_collections();

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_list_of_estimation_cell_collections();

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_list_of_estimation_cell_collections(bool, bool);

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_list_of_estimation_cell_collections
	(
		_get_num_of_ecells				bool		DEFAULT FALSE,
		_get_num_of_ecells_in_strata	bool		DEFAULT FALSE
	)
	RETURNS TABLE
	(
		id 										int4,
		label_cs 								varchar(120),
		label_en 								varchar(120),
		description_cs 							text,
		description_en 							text,
		number_of_estimation_cells				int8,
		number_of_estimation_cells_in_strata	int8,
		use4estimates							bool,
		default_in_olap							bool,
		is_used_as_param_area_type 				bool
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

		-- List of estimation cells identifiers found in any stratum
		WITH w_estimation_cells_in_strata AS
		(
			SELECT DISTINCT
				s.estimation_cell							AS id
			FROM
				nfiesta.t_stratum_in_estimation_cell 		AS s
		)
=======
-- Function: nfiesta.fn_2p_est_configuration(integer, regclass)

--DROP FUNCTION nfiesta.fn_2p_est_configuration(integer,integer,character varying,integer,integer,boolean);

CREATE OR REPLACE FUNCTION nfiesta.fn_2p_est_configuration(_estimation_cell integer, _estimation_period integer, _note varchar, _target_variable integer, _aux_conf integer, _force_synthetic boolean default False)
RETURNS integer
AS
$function$
DECLARE
_total_estimate_conf		integer;
_estimate_date_begin		date;
_estimate_date_end		date;
_stratas			integer[];
_stratas_wp			integer[];
_panels				integer[];
_refyearsets			integer[];
_panels_aux			integer[];
_param_area			integer;
_param_area_code		varchar;
_target_label			varchar;
_model				integer;
_cell				varchar;
_panel_refyearset_group		integer;
BEGIN

-- test for existing g_betas
-- otherwise the configuration cannot be done (sometimes the g_betas cannot be computed)
-- so this prevents to configure non-computable estimates

IF (SELECT count(*) FROM nfiesta.t_g_beta WHERE aux_conf = $5) = 0
THEN
	RAISE EXCEPTION 'fn_2p_est_configuration: G-betas for required aux_conf (%) are not available (cell=%, period=%). The computation of it was not run or is not able to compute (mostly the problem of matrix inversion).', _aux_conf, _estimation_cell, _estimation_period;
END IF;

SELECT estimate_date_begin, estimate_date_end
FROM nfiesta.c_estimation_period
WHERE id = _estimation_period
INTO _estimate_date_begin, _estimate_date_end;

IF _estimate_date_begin IS NULL OR _estimate_date_end IS NULL
THEN
	RAISE EXCEPTION 'fn_2p_est_configuration: At least one of the estimate period dates (%, %) is NULL!', _estimate_date_begin, _estimate_date_end;
END IF;


-- create the label of estimate
_target_label := (
		SELECT		replace(
					replace(
						concat(coalesce(((t2.metadata->'en')->'indicator')->>'label'::varchar,'x'), ',', coalesce(t3.label,'x'), ',', coalesce(t4.label,'x'), ',', coalesce(t5.label,'x')),
					'x,',''),
			       	',x','') AS label
		FROM		nfiesta.t_variable AS t1
		LEFT JOIN 	nfiesta.c_target_variable AS t2 ON t1.target_variable = t2.id
		LEFT JOIN	nfiesta.c_sub_population_category AS t3 ON t1.sub_population_category = t3.id
		LEFT JOIN	nfiesta.c_area_domain_category AS t4 ON t1.area_domain_category = t4.id
		LEFT JOIN	nfiesta.c_auxiliary_variable_category AS t5 ON t1.auxiliary_variable_category = t5.id
		WHERE
			t1.id = _target_variable
		);
>>>>>>> 977cf71a3512d52a0bb25215f3e48f6579b75d9b:nfiesta--3.33.0--3.34.0.sql

_param_area := (SELECT param_area FROM nfiesta.t_aux_conf WHERE id = $5);
_model := (SELECT model FROM nfiesta.t_aux_conf WHERE id = $5);
_param_area_code := (SELECT label FROM nfiesta.f_a_param_area WHERE gid = _param_area);
_cell := (SELECT label FROM nfiesta.c_estimation_cell WHERE id = $1);

	-- test on param_area_coverage
		SELECT
			array_agg(t1.id ORDER BY t1.id)
		FROM
			sdesign.t_stratum AS t1
		INNER JOIN
			nfiesta.f_a_param_area AS t2
		ON
			-- buffered stratum?
			-- no, if only buffer of the stratum would intersect the cell, 
			-- no consequences on estimate would be introduced, the buffer is in general used only for the edge effect compensation (the compensated area is within non-buffered stratum)
			ST_Intersects(t1.geom, t2.geom) AND NOT ST_Touches(t1.geom, t2.geom)
		WHERE
			t2.gid = _param_area
		INTO _stratas;

		IF _stratas IS NULL
		THEN
			RAISE EXCEPTION 'The specified cell is not intersected by any stratum. Choose another estimation cell.';
		END IF;

	-- existing panels configured in panel2aux_conf
		SELECT
			array_agg(t1.panel ORDER BY t1.panel)
		FROM
			nfiesta.t_panel_refyearset_group AS t1
		INNER JOIN
			nfiesta.t_aux_conf AS t2
		ON	t1.panel_refyearset_group = t2.panel_refyearset_group
		WHERE
			t2.id = _aux_conf
		INTO _panels_aux;

	-- check of panel2total_2ndph
	-- and addition of panels from param_area - is the target variable available not only in cell?

		WITH w_data AS MATERIALIZED (
			SELECT
				t1.id AS stratum, t2.id AS panel, t9.id AS reference_year_set, t2.plot_count AS total
			FROM
				sdesign.t_stratum AS t1
			INNER JOIN
				sdesign.t_panel AS t2
			ON
				t1.id = t2.stratum
			INNER JOIN
				sdesign.cm_refyearset2panel_mapping AS t8
			ON
				t2.id = t8.panel --AND
				--t8.id = t9.reference_year_set
			INNER JOIN
				sdesign.t_reference_year_set AS t9
			ON
				t8.reference_year_set = t9.id
			INNER JOIN
				nfiesta.t_available_datasets AS t6
			ON
				t2.id = t6.panel AND
				t9.id = t6.reference_year_set
			INNER JOIN
				nfiesta.t_variable AS t7
			ON
				t6.variable = t7.id
			WHERE
				array[t1.id] <@ _stratas AND
				t7.id = _target_variable AND 
				(t9.reference_date_begin >= _estimate_date_begin AND
				t9.reference_date_end <= _estimate_date_end)
			GROUP BY
				t1.id, t2.id, t9.id
		)
		SELECT
			array_agg(DISTINCT stratum ORDER BY stratum) AS stratas,
			array_agg(panel ORDER BY panel) AS panels,
			array_agg(reference_year_set ORDER BY panel) AS refyearsets
		FROM
			(SELECT
				stratum, panel, reference_year_set,
				total,
				max(total) OVER(PARTITION BY stratum, panel, reference_year_set) AS max_total
			FROM
				w_data
			) AS t1
		WHERE
			-- pick up the most dense panel with target variable
			total = max_total
		INTO _stratas_wp, _panels, _refyearsets;

		IF _panels != _panels_aux OR _panels IS NULL
		THEN
			RAISE EXCEPTION 'fn_2p_est_configuration: Not all panels coming from g_beta have available target variable! aux_conf: %, panels: %, panels_aux: %',
			_aux_conf, _panels, _panels_aux;
		END IF;

		_panel_refyearset_group := (SELECT nfiesta.fn_get_panel_refyearset_group(_panels, _refyearsets));

		IF _panel_refyearset_group IS NULL
		THEN
			_panel_refyearset_group := (SELECT nfiesta.fn_save_panel_refyearset_group(_panels, _refyearsets));
		END IF;

-- insert into table t_total_estimate_conf
INSERT INTO nfiesta.t_total_estimate_conf (estimation_cell, estimation_period, total_estimate_conf, variable, phase_estimate_type, force_synthetic, aux_conf, panel_refyearset_group)
VALUES
	($1, $2, concat('GREG-map;T=',_target_label,';C=',_cell,';PA=',_param_area_code, ';m=',_model,_note), $4, 2, $6, $5, _panel_refyearset_group)
ON CONFLICT (estimation_cell, estimation_period, variable, phase_estimate_type, coalesce(force_synthetic,false), coalesce(aux_conf,0), panel_refyearset_group)
DO NOTHING
RETURNING id
INTO _total_estimate_conf;

IF _total_estimate_conf IS NOT NULL
THEN
	-- insert into table t_estimate_conf
	INSERT INTO nfiesta.t_estimate_conf (estimate_type, total_estimate_conf, denominator)
	SELECT 1, _total_estimate_conf, NULL;

	IF	(
			SELECT
				array_agg(t_variable.id ORDER BY t_variable.id)
			FROM nfiesta.t_aux_total
			INNER JOIN nfiesta.t_variable 		ON (t_aux_total.variable = t_variable.id)
			INNER JOIN nfiesta.c_estimation_cell 	ON (t_aux_total.estimation_cell = c_estimation_cell.id)
			INNER JOIN nfiesta.t_model_variables 	ON t_model_variables.variable = t_variable.id
			INNER JOIN nfiesta.t_model 			ON t_model.id = t_model_variables.model
			INNER JOIN nfiesta.t_aux_conf 		ON t_aux_conf.model = t_model_variables.model
			WHERE 	c_estimation_cell.id = $1 AND
				t_aux_conf.id = $5 AND
				t_aux_total.is_latest

		)
		!= (
			SELECT
				array_agg(t_model_variables.variable order by variable)
			FROM nfiesta.t_aux_conf
			INNER JOIN nfiesta.t_model ON t_model.id = t_aux_conf.model
			INNER JOIN nfiesta.t_model_variables ON t_model_variables.model = t_model.id
			WHERE t_aux_conf.id = $5
		)
	THEN
		RAISE EXCEPTION 'fn_2p_est_configuration: t_aux_total not found! (total_estimate_conf: %)', _total_estimate_conf;
	END IF;
ELSE
	RAISE NOTICE 'fn_2p_est_configuration: Required configuration already exists!';
END IF;

RETURN _total_estimate_conf;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_2p_est_configuration(integer,integer,character varying,integer,integer,boolean) IS 
'The function saves configuration of GREG-map total into t_total_estimate_conf and into t_estimate_conf.';

-- </function>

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

-- Function: nfiesta.fn_api_save_gregmap_total_config(INT, INT, INT, INT, INT, BOOLEAN, INT, BOOLEAN)
-- DROP FUNCTION nfiesta.fn_api_save_gregmap_total_config(INT, INT, INT, INT, INT, BOOLEAN, INT, BOOLEAN);

CREATE OR REPLACE FUNCTION nfiesta.fn_api_save_gregmap_total_config(_estimation_period INT, _estimation_cell INT, _variable INT,  
	_panel_refyearset_group INT, _working_model INT, _sigma BOOLEAN, _param_area_type INT, _force_synthetic BOOLEAN)
RETURNS INT
AS
$function$
DECLARE 
_panels INT[];
_null_refyearsets INT[]; 
_panel_group_aux INT[];
_param_area INT[];
_param_area_code VARCHAR(100);
_aux_conf INT[];
_estimation_cell_label VARCHAR(20);
_target_label VARCHAR;
_total_estimate_conf INT;

BEGIN
-- testing input parameters if not NULL
IF _estimation_period IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: Function argument _estimation_period INT must not be NULL!';
END IF;	
	
IF _estimation_cell IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: Function argument _estimation_cell INT must not be NULL!';
END IF;

IF _variable IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: Function argument _variable INT must not be NULL!';
END IF;

IF _panel_refyearset_group IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: Function argument _panel_refyearset_group INT must not be NULL!';
END IF;

IF _working_model IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: Function argument _working_model INT must not be NULL!';
END IF;

IF _sigma IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: Function argument _sigma BOOLEAN must not be NULL!';
END IF;

IF _param_area_type IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: Function argument _param_area_type INT must not be NULL!';
END IF;

IF _force_synthetic IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: Function argument _force_synthetic BOOLEAN must not be NULL!';
END IF;

-- find out panels of the input _panel_refyearset_group
SELECT array_agg(panel) FROM nfiesta.fn_api_get_panel_refyearset_combinations4groups(ARRAY[_panel_refyearset_group]) INTO _panels; -- panels 1,2

IF _panels IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: No panels found for the chosen group of panels and '
	'reference-year set combinations (function argument _panel_refyearset_group). The configuration process cannot proceed!';
END IF;

-- this part is obsolete, we save also an identical group of panels and reference yearsets to t_aux_conf  
-- construct array of NULLs with the length corresponfing to _panels
SELECT 
	array_agg(NULL::int)::int[]
FROM 
	generate_series(1, array_length(_panels,1)) AS a(i)
INTO _null_refyearsets;

-- determine the panel group having the same set of panel but no reference-year sets, this should be found in the matching records of t_aux_conf 
SELECT array_agg(id) FROM nfiesta.fn_api_get_group4panel_refyearset_combinations(_panels, _null_refyearsets) INTO _panel_group_aux; -- panel group 6

--IF _panel_group_aux IS NULL THEN
--	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: No auxiliary group of panels matching the chosen group of panels and '
--	'reference-year set combinations (function argument _panel_refyearset_group) found! The configuration process cannot proceed!';
--END IF;

--IF array_length(_panel_group_aux,1) > 1 THEN
--	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: More than one auxiliary group of panels matching the chosen group of panels and '
--	'reference-year set combinations (function argument _panel_refyearset_group) found! The configuration process cannot proceed!';
--END IF;


-- determine parameterisation areas belonging to the input _param_area_type and containing the cell  
SELECT 
	array_agg(gid)
FROM 
	nfiesta.f_a_param_area AS t1
INNER JOIN 
	nfiesta.cm_cell2param_area_mapping AS t2
	ON t1.gid = t2.param_area
WHERE 
	t1.param_area_type = _param_area_type AND 
	t2.estimation_cell = _estimation_cell
INTO _param_area;

IF _param_area IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: No parameteristion area matching the combination of estimation cell (_estimation_cell) '
	'and paramatrisation area type (_param_area_type) found! The configuration process cannot proceed!';
END IF;

IF array_length(_param_area,1) > 1 THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: More than one parameteristion area matching the combination of estimation cell '
	'(_estimation_cell) and paramatrisation area type (_param_area_type) found! The configuration process cannot proceed!';
END IF;

SELECT 
	array_agg(id)
FROM 
	nfiesta.t_aux_conf AS t1
WHERE 
	sigma = _sigma AND	
	model = _working_model AND 
	-- either a group without refyearsets or with refyearsets is found in t_aux_total, the option witout is kept for unit test compatibility
	(panel_refyearset_group = _panel_group_aux[1] OR panel_refyearset_group = _panel_refyearset_group)  AND param_area = _param_area[1]
INTO _aux_conf;

IF _aux_conf IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: No matching auxiliary configuration found! The configuration process cannot proceed!';
END IF;

IF array_length(_aux_conf,1) > 1 THEN
	RAISE EXCEPTION 'fn_api_save_gregmap_total_config: More than one matching auxiliary configuration found! The configuration process cannot proceed!';
END IF;

-- RETURN nfiesta.fn_2p_est_configuration(_estimation_cell, _estimation_period, 'API-GUI configuration', _variable, _aux_conf[1], _force_synthetic);

_param_area_code := (SELECT label FROM nfiesta.f_a_param_area WHERE gid = _param_area[1]);
_estimation_cell_label := (SELECT label FROM nfiesta.c_estimation_cell WHERE id = _estimation_cell);

-- create the label of estimate
_target_label := (
		SELECT		replace(
					replace(
						concat(coalesce(((t2.metadata->'en')->'indicator')->>'label'::varchar,'x'), ',', coalesce(t3.label,'x'), ',', coalesce(t4.label,'x'), ',', coalesce(t5.label,'x')),
					'x,',''),
			       	',x','') AS label
		FROM		nfiesta.t_variable AS t1
		LEFT JOIN 	nfiesta.c_target_variable AS t2 ON t1.target_variable = t2.id
		LEFT JOIN	nfiesta.c_sub_population_category AS t3 ON t1.sub_population_category = t3.id
		LEFT JOIN	nfiesta.c_area_domain_category AS t4 ON t1.area_domain_category = t4.id
		LEFT JOIN	nfiesta.c_auxiliary_variable_category AS t5 ON t1.auxiliary_variable_category = t5.id
		WHERE
			t1.id = _variable
		);

-- insert into table t_total_estimate_conf
INSERT INTO nfiesta.t_total_estimate_conf (
	estimation_cell, 
	estimation_period, 
	total_estimate_conf, 
	variable, 
	phase_estimate_type, 
	force_synthetic, 
	aux_conf, 
	panel_refyearset_group)
VALUES (
	_estimation_cell,  
	_estimation_period, 
	concat('GREG-map;T=',_target_label,';C=',_estimation_cell_label,';PA=',_param_area_code, ';m=', _working_model, 'API-GUI configuration'), 
	_variable, 
	2, 
	_force_synthetic, 
	_aux_conf[1], 
	_panel_refyearset_group)
ON CONFLICT (estimation_cell, estimation_period, variable, phase_estimate_type, coalesce(force_synthetic, false), coalesce(aux_conf, 0), panel_refyearset_group)
DO NOTHING
RETURNING id
INTO _total_estimate_conf;

IF _total_estimate_conf IS NOT NULL
THEN
	-- insert into table t_estimate_conf
	INSERT INTO nfiesta.t_estimate_conf (estimate_type, total_estimate_conf, denominator)
	SELECT 1, _total_estimate_conf, NULL;
	
	-- check for existance of auxiliary total in t_aux_total
	IF	(
			SELECT
				array_agg(t_variable.id ORDER BY t_variable.id)
			FROM nfiesta.t_aux_total
			INNER JOIN nfiesta.t_variable ON (t_aux_total.variable = t_variable.id AND t_aux_total.is_latest)
			INNER JOIN nfiesta.c_estimation_cell ON (t_aux_total.estimation_cell = c_estimation_cell.id AND c_estimation_cell.id = _estimation_cell)
			INNER JOIN nfiesta.t_model_variables ON t_model_variables.variable = t_variable.id
			INNER JOIN nfiesta.t_model ON t_model.id = t_model_variables.model
			INNER JOIN nfiesta.t_aux_conf ON t_aux_conf.model = t_model_variables.model AND t_aux_conf.id = _aux_conf[1]
		)
		!= (
			SELECT
				array_agg(t_model_variables.variable ORDER BY variable)
			FROM nfiesta.t_aux_conf
			INNER JOIN nfiesta.t_model ON t_model.id = t_aux_conf.model AND t_aux_conf.id = _aux_conf[1]
			INNER JOIN nfiesta.t_model_variables ON t_model_variables.model = t_model.id
		)
	THEN
		RAISE EXCEPTION 'fn_api_save_gregmap_total_config:: The total of one or more auxiliary variables is not available! (_estimation_cell: %, model: %)',
			_estimation_cell, _model;
	END IF;
ELSE
	RAISE NOTICE 'fn_api_save_gregmap_total_config: This GREG-map configuration already exists (estimation_period: %, estimation_cell: %, variable: %, 
	panel_refyearset_group: %, working_model: %, sigma: %, param_are_type: %, force_synthetic: %)!', 
	_estimation_period, _estimation_cell, _variable, _panel_refyearset_group, _working_model, _sigma, _param_area_type, _force_synthetic;
END IF;

RETURN _total_estimate_conf;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION  nfiesta.fn_api_save_gregmap_total_config(INT, INT, INT, INT, INT, BOOLEAN, INT, BOOLEAN) IS 
'This API function saves the configuration of GREG-map total estimates.';

/* tests
-------------------------------------------------------------------------------------------------------------------------------------------------------
-- tests for function nfiesta.fn_api_save_gregmap_total_config(_estimation_period INT, _estimation_cell INT, _variable INT,  
--	_panel_refyearset_group INT, _working_model INT, _sigma BOOLEAN, _param_area_type INT, _force_synthetic BOOLEAN)
-------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------- testing invalid inputs ------------------------------------------------------------------------------
-- test NULL for _estimation_period argument
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(NULL,55,1,19,1,FALSE,3,FALSE);

-- test NULL for _estimation_cell argument
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1,NULL,1,19,1,FALSE,3,FALSE);

-- test NULL for _variable argument
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1,55,NULL,19,1,FALSE,3,FALSE);

-- test NULL for _panel_refyearset_group argument
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1,55,1,NULL,1,FALSE,3,FALSE);

-- test NULL for _working_model argument
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1,55,1,19,NULL,FALSE,3,FALSE);

-- test NULL for _sigma argument
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1,55,1,19,1,NULL,3,FALSE);

-- test NULL for _param_area_type argument
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1,55,1,19,1,FALSE,NULL,FALSE);

-- test NULL for _force_synthetic argument
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1,55,1,19,1,FALSE,3,NULL);

-- test for an invalid group of panel and reference-year set combinations - no panels  found
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1,55,1,-1,1,FALSE,3,FALSE);

-- test for a group of panel and reference-year set combinations that has no equivaent in t_aux_conf (with no reference year sets attached)
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1,55,1,33,1,FALSE,3,FALSE);

-- test for a parametrisation area not matching the estimation cell
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1,55,1,19,1,FALSE,2,FALSE);

-- test for missing aux configuration - no one has sigma TRUE
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1,55,1,19,1,TRUE,3,FALSE);

------------------------------------------------ testing valid inputs ---------------------------------------------------------------------------------
-- save a configuration with force_synthetic = FALSE  
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1,55,1,19,1,FALSE,3,FALSE);

-- save a configuration with force_synthetic = TRUE  
SELECT * FROM nfiesta.fn_api_save_gregmap_total_config(1,55,1,19,1,FALSE,3,TRUE);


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

-- <function name="fn_api_get_wmodels_sigma_paramtypes" schema="extschema" src="functions/extschema/configuration/fn_api_get_wmodels_sigma_paramtypes.sql">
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

-- Function: nfiesta.fn_api_get_wmodels_sigma_paramtypes(INT[], INT[])
-- DROP FUNCTION nfiesta.fn_api_get_wmodels_sigma_paramtypes(INT[], INT[]);

CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_wmodels_sigma_paramtypes(_panels INT[], _estimation_cells INT[])
RETURNS TABLE(
	working_model_id INT,
	working_model_label VARCHAR(200),
	working_model_label_en VARCHAR(200),
	working_model_description TEXT,
	working_model_description_en TEXT,
	sigma BOOLEAN,
	param_area_type_id INT,
	param_area_type_label VARCHAR(200),
	param_area_type_label_en VARCHAR(200),
	param_area_type_description TEXT,
	param_area_type_descriptipn_en TEXT,
	no_of_cells_covered BIGINT,
	all_cells_included BOOLEAN
)
AS
$function$
BEGIN

-- testing input parameters if not NULL
IF _panels IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_wmodels_sigma_paramtypes: Function argument _panels INT[] must not be NULL!';
END IF;

IF _estimation_cells IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_wmodels_sigma_paramtypes: Function argument _estimation_cells INT[] must not be NULL!';
END IF;

-- checking input arrays if they do not contain NULL
IF (SELECT array_position(_panels, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_get_wmodels_sigma_paramtypes:  Function argument _panels INT[] must not be an array containing NULL!';
END IF;

IF (SELECT array_position(_estimation_cells, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_get_wmodels_sigma_paramtypes:  Function argument _estimation_cells INT[] must not be an array containing NULL!';
END IF;

-- checking one cell collection within input parameter _estimation_cells 
IF (SELECT count(DISTINCT estimation_cell_collection) FROM nfiesta.c_estimation_cell WHERE ARRAY[id] <@ _estimation_cells) IS DISTINCT FROM 1 THEN 
	RAISE EXCEPTION 'fn_api_get_wmodels_sigma_paramtypes: Function argument _estimation_cells INT[] must contain cells corresponding to one and the only estimation cell collection!';
END IF;

RETURN QUERY EXECUTE ' 
WITH w_eligible_panel_groups AS MATERIALIZED (
	SELECT 
		t1.panel_refyearset_group,
		array_agg(t2.panel) AS panels_aux
	FROM 
		(SELECT DISTINCT panel_refyearset_group FROM nfiesta.t_aux_conf) AS t1
	INNER JOIN
		nfiesta.t_panel_refyearset_group AS t2
	ON t1.panel_refyearset_group = t2.panel_refyearset_group  
	GROUP BY t1.panel_refyearset_group
	HAVING array_agg(t2.panel) <@ $1 AND $1 <@ array_agg(t2.panel)
), w_eligible_models_sigma_paramtypes AS MATERIALIZED (
	SELECT 
		t1.model,
		t1.sigma,
		t4.param_area_type,
		t4.gid AS param_area_id,
		t4.label AS param_area_label,
		t4.label_en AS param_area_label_en,
		t3.estimation_cell, 
		count(*) OVER (PARTITION BY t1.model, t1.sigma, t4.param_area_type) AS no_of_cells_covered,
		count(*) OVER (PARTITION BY t1.model, t1.sigma, t4.param_area_type) = array_length($2,1) AS all_cells_covered
	FROM 
		nfiesta.t_aux_conf AS t1
	INNER JOIN
		w_eligible_panel_groups AS t2
		ON t1.panel_refyearset_group = t2.panel_refyearset_group
	INNER JOIN 
		nfiesta.cm_cell2param_area_mapping AS t3
	ON t1.param_area = t3.param_area AND ARRAY[t3.estimation_cell] <@  $2
	INNER JOIN 
		nfiesta.f_a_param_area AS t4
		ON t1.param_area = t4.gid
)
SELECT DISTINCT
		t1.model AS model_id,
		t2.label AS model_label,
		t2.label_en AS model_label_en,
		t2.description AS model_description,
		t2.description_en AS model_description_en,
		t1.sigma,
		t1.param_area_type AS param_area_type_id,
		t3.label AS param_area_type_label,
		t3.label_en AS param_area_type_label,
		t3.description AS param_area_type_description,
		t3.description_en AS param_area_type_description_en,
		t1.no_of_cells_covered,
		t1.all_cells_covered
FROM 
		w_eligible_models_sigma_paramtypes AS t1
INNER JOIN
		nfiesta.t_model AS t2
		ON t1.model = t2.id
INNER JOIN 
		nfiesta.c_param_area_type AS t3
		ON t1.param_area_type = t3.id;' USING _panels, _estimation_cells;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION  nfiesta.fn_api_get_wmodels_sigma_paramtypes(INT[], INT[]) IS 
'For the input arrays of panels and estimation cells the function returns '
'a table with alternative combinations of working model, sigma and parameterisation '
'area type, for which the regression estimates of total can be configured. Each ' 
'record in the output table corresponds to a set of existing records in the table ' 
'nfiesta.t_aux_conf.' ;

/* tests
-------------------------------------------------------------------------------------------------------------------------------------------------------
-- tests for function nfiesta.fn_api_get_wmodels_sigma_paramtypes(_panels INT[], _estimation_cells INT[])
-------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------- testing invalid inputs ------------------------------------------------------------------------------
-- test NULL for _panels argument
SELECT * FROM nfiesta.fn_api_get_wmodels_sigma_paramtypes(NULL, ARRAY[51,55,56,60,61,67,68,69,70,75,76,77,83]);

-- test NULL for _estimation_cell argument
SELECT * FROM nfiesta.fn_api_get_wmodels_sigma_paramtypes(ARRAY[1,2], NULL);

-- test for NULL as an element of _panels
SELECT * FROM nfiesta.fn_api_get_wmodels_sigma_paramtypes(ARRAY[1,NULL], ARRAY[51,55,56,60,61,67,68,69,70,75,76,77,83]);
SELECT * FROM nfiesta.fn_api_get_wmodels_sigma_paramtypes(ARRAY[NULL], ARRAY[51,55,56,60,61,67,68,69,70,75,76,77,83]);
SELECT * FROM nfiesta.fn_api_get_wmodels_sigma_paramtypes(ARRAY[NULL]::int[], ARRAY[51,55,56,60,61,67,68,69,70,75,76,77,83]);

-- test for NULL as an element of _estimation_cells
SELECT * FROM nfiesta.fn_api_get_wmodels_sigma_paramtypes(ARRAY[1,2], ARRAY[NULL,55,56,60,61,67,68,69,70,75,76,77,83]);
SELECT * FROM nfiesta.fn_api_get_wmodels_sigma_paramtypes(ARRAY[1,2], ARRAY[NULL]);
SELECT * FROM nfiesta.fn_api_get_wmodels_sigma_paramtypes(ARRAY[1,2], ARRAY[NULL]::int[]);

-- test if estimation cells belong to one estimation cell collection (adding 1 to the valid array _estimation_cells
SELECT * FROM nfiesta.fn_api_get_wmodels_sigma_paramtypes(ARRAY[1,2], ARRAY[1,55,56,60,61,67,68,69,70,75,76,77,83]);

------------------------------------------------ testing valid inputs ---------------------------------------------------------------------------------
SELECT * FROM nfiesta.fn_api_get_wmodels_sigma_paramtypes(ARRAY[1,2], ARRAY[55,56,60,61,67,68,69,70,75,76,77,83]);


-------------------------------------------------------- helping code ---------------------------------------------------------------------------------
	SELECT 
		t1.param_area,
		t2.estimation_cell_collection,
		array_agg(t1.estimation_cell) AS estimation_cells 
	FROM 
		nfiesta.cm_cell2param_area_mapping AS t1
	INNER JOIN 
		nfiesta.c_estimation_cell AS t2
	ON t1.estimation_cell = t2.id
	GROUP BY param_area, t2.estimation_cell_collection

	
	SELECT * FROM nfiesta.fn_api_get_1pgroups4regtotal(1,ARRAY[77,83], ARRAY[1,2,3]) -- 16
	SELECT * FROM nfiesta.fn_api_get_1pgroups4regtotal(1,ARRAY[11,12,13,14,15,16], ARRAY[1,2,3]) -- 18
	SELECT * FROM nfiesta.fn_api_get_1pgroups4regtotal(1,ARRAY[51,55,56,60,61,67,68,69,70,75,76,77,83], ARRAY[1,2,3]) -- 14, 16, 19
	
	SELECT * FROM nfiesta.fn_api_get_panel_refyearset_combinations4groups(ARRAY[16]) -- 1
	SELECT * FROM nfiesta.fn_api_get_panel_refyearset_combinations4groups(ARRAY[18]) -- 7
	SELECT * FROM nfiesta.fn_api_get_panel_refyearset_combinations4groups(ARRAY[14,16,19]) -- 1,2
*/

-- </function>

-- <function name="fn_api_get_list_of_estimation_cell_collections" schema="extschema" src="functions/extschema/gui_api/fn_api_get_list_of_estimation_cell_collections.sql">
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
--	fn_api_get_list_of_estimation_cell_collections
--------------------------------------------------------------------------------;

<<<<<<< HEAD:nfiesta--3.33.0--3.40.0.sql
	-- ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_olap_estimate(int4,int4,int4,int4,int4,int4,int4[],int4[],int4[],int4[],bool,bool,float8,float8,float8);

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_olap_estimate(int4,int4,int4,int4,int4,int4,int4[],int4[],int4[],int4[],bool,bool,float8,float8,float8);

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_olap_estimate(int4,int4,int4,int4,int4,int4,int4[],int4[],int4[],int4[],bool,bool,bool,float8,float8,float8);
=======
	--DROP FUNCTION IF EXISTS nfiesta.fn_api_get_list_of_estimation_cell_collections();
>>>>>>> 977cf71a3512d52a0bb25215f3e48f6579b75d9b:nfiesta--3.33.0--3.34.0.sql

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_list_of_estimation_cell_collections()
	RETURNS TABLE
	(
		id 							int4,
		label_cs 					varchar(120),
		label_en 					varchar(120),
		description_cs 				text,
		description_en 				text,
		number_of_estimation_cells	int8,
		use4estimates				bool,
		default_in_olap				bool,
		is_used_as_param_area_type 	bool
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

	/*
		SELECT
			a.id									AS id,
			a.label									AS label_cs,
			a.label_en								AS label_en,
			a.description							AS description_cs,
			a.description_en						AS description_en,
			b.number_of_estimation_cells			AS number_of_estimation_cells,
			a.use4estimates							AS use4estimates,
			a.default_in_olap						AS default_in_olap,
			EXISTS (SELECT * FROM nfiesta.f_a_param_area WHERE param_area_code IN (SELECT id::varchar(100) FROM nfiesta.c_estimation_cell WHERE estimation_cell_collection = a.id)) AS is_used_as_param_area_type
		FROM
			nfiesta.c_estimation_cell_collection	AS a
		LEFT JOIN
		(
			SELECT
				c.estimation_cell_collection		AS estimation_cell_collection_id,
				count(c.id)							AS number_of_estimation_cells
			FROM
				nfiesta.c_estimation_cell			AS c
			GROUP BY
				c.estimation_cell_collection
		) AS b
		ON
			(a.id = b.estimation_cell_collection_id)
		ORDER BY
			a.id;
	*/

		SELECT
			a.id											AS id,
			a.label											AS label_cs,
			a.label_en										AS label_en,
			a.description									AS description_cs,
			a.description_en								AS description_en,
			b.number_of_estimation_cells					AS number_of_estimation_cells,
			a.use4estimates									AS use4estimates,
			a.default_in_olap								AS default_in_olap,
			coalesce(c.is_used_as_param_area_type, false)	AS is_used_as_param_area_type
		FROM
			nfiesta.c_estimation_cell_collection			AS a

		LEFT JOIN
		(
			SELECT
				estimation_cell_collection					AS estimation_cell_collection_id,
				count(id)									AS number_of_estimation_cells
			FROM
				nfiesta.c_estimation_cell
			GROUP BY
				estimation_cell_collection
		) AS b
		ON
			(a.id = b.estimation_cell_collection_id)

		LEFT JOIN LATERAL
		(
			SELECT true 									AS is_used_as_param_area_type
			FROM
				nfiesta.c_estimation_cell 					AS ec
			INNER JOIN
				nfiesta.f_a_param_area 						AS pa
			ON
				(pa.estimation_cell = ec.id)
			WHERE
				(ec.estimation_cell_collection = a.id)
			LIMIT 1
		) 													AS c
		ON true

		ORDER BY
			a.id;

	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_get_list_of_estimation_cell_collections() IS
	'The function returns id, label_cs, label_en, description_cs, description_en, number_of_estimation_cells, use4estimates, default_in_olap  '
	'from nfiesta.c_estimation_cell_collection of all estimation cell collections. The last returned column is_used_as_param_area_type'
	'is TRUE, when the estimation cell collection is used as parametrization area type (in table nfiesta.c_param_area_type), otherwise is returned FALSE.';

	/*

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cell_collections();

	*/

-- </function>

-- <view name="v_conf_overview" schema="extschema" src="views/extschema/v_conf_overview.sql">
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

-- drop view if exists nfiesta.v_conf_overview;
create or replace view nfiesta.v_conf_overview as (
with w_confs AS MATERIALIZED (
	select
		t_estimate_conf.id as estimate_conf,
		t_total_estimate_conf.id as total_estimate_conf,
		t_total_estimate_conf.panel_refyearset_group,
		t_aux_conf.id as aux_conf,
		t_aux_conf.panel_refyearset_group AS aux_conf_prg,
		t_total_estimate_conf_denom.id as total_estimate_conf__denom,
		t_aux_conf_denom.id as aux_conf__denom,
		case 	when 
				t_total_estimate_conf.id is not null and 
				t_aux_conf.id is null and 
				t_total_estimate_conf_denom.id is null and 
				t_aux_conf_denom.id is null 
			then '1p_total'
			when 
				t_total_estimate_conf.id is not null and 
				t_aux_conf.id is null and 
				t_total_estimate_conf_denom.id is not null and 
				t_aux_conf_denom.id is null 
			then '1p1p_ratio'
			when 
				t_total_estimate_conf.id is not null and 
				t_aux_conf.id is not null and 
				t_total_estimate_conf_denom.id is null and 
				t_aux_conf_denom.id is null 
			then '2p_total'
			when 
				t_total_estimate_conf.id is not null and 
				t_aux_conf.id is not null and 
				t_total_estimate_conf_denom.id is not null and 
				t_aux_conf_denom.id is null 
			then '2p1p_ratio'
			when 
				t_total_estimate_conf.id is not null and 
				t_aux_conf.id is null and 
				t_total_estimate_conf_denom.id is not null and 
				t_aux_conf_denom.id is not null 
			then '1p2p_ratio'
			when 
				t_total_estimate_conf.id is not null and 
				t_aux_conf.id is not null and 
				t_total_estimate_conf_denom.id is not null and 
				t_aux_conf_denom.id is not null 
			then '2p2p_ratio'
			else 'unknown'
		end as estimate_type_str,
		coalesce(t_aux_conf.sigma, t_aux_conf_denom.sigma) as sigma,
		coalesce(t_total_estimate_conf.force_synthetic, t_total_estimate_conf_denom.force_synthetic) as force_synthetic,
------------------------additional info begin-----------------------------------
		coalesce(t_aux_conf.param_area, t_aux_conf_denom.param_area) as param_area, 
		coalesce(f_a_param_area.label, f_a_param_area_denom.label) as param_area_label,
		coalesce(f_a_param_area.label_en, f_a_param_area_denom.label_en) as param_area_label_en,
		coalesce(t_aux_conf.model, t_aux_conf_denom.model) as model, 
		coalesce(t_model.description, t_model_denom.description) as model_description,
		t_total_estimate_conf.estimation_cell, c_estimation_cell.label as estimation_cell_label, c_estimation_cell.estimation_cell_collection, --f_a_cell.geom,
		t_variable.id as variable, t_variable.target_variable,
		(((c_target_variable.metadata->'en')->'indicator')->>'label'::varchar) as target_variable_label,
		t_variable.sub_population_category, c_sub_population_category.label as sub_population_category_label,
		t_variable.area_domain_category, c_area_domain_category.label as area_domain_category_label,
		c_estimation_period.estimate_date_begin, c_estimation_period.estimate_date_end
------------------------additional info end-------------------------------------
	from nfiesta.t_estimate_conf
        inner join nfiesta.t_total_estimate_conf ON t_total_estimate_conf.id = t_estimate_conf.total_estimate_conf
	inner join nfiesta.c_estimation_period ON c_estimation_period.id = t_total_estimate_conf.estimation_period
	left join nfiesta.t_aux_conf ON t_aux_conf.id = t_total_estimate_conf.aux_conf
        left join nfiesta.t_total_estimate_conf as t_total_estimate_conf_denom ON t_total_estimate_conf_denom.id = t_estimate_conf.denominator
	left join nfiesta.t_aux_conf as t_aux_conf_denom ON t_aux_conf_denom.id = t_total_estimate_conf_denom.aux_conf
------------------------additional info begin-----------------------------------
	left join nfiesta.f_a_param_area on (t_aux_conf.param_area = f_a_param_area.gid)
	left join nfiesta.t_model on (t_aux_conf.model = t_model.id)
	left join nfiesta.f_a_param_area as f_a_param_area_denom on (t_aux_conf_denom.param_area = f_a_param_area_denom.gid)
	left join nfiesta.t_model as t_model_denom on (t_aux_conf_denom.model = t_model_denom.id)
	inner join nfiesta.c_estimation_cell on (t_total_estimate_conf.estimation_cell = c_estimation_cell.id)
	inner join nfiesta.t_variable on (t_total_estimate_conf.variable = t_variable.id)
	inner join nfiesta.c_target_variable on (t_variable.target_variable = c_target_variable.id)
	left join nfiesta.c_sub_population_category on (t_variable.sub_population_category = c_sub_population_category.id)
	left join nfiesta.c_area_domain_category on (t_variable.area_domain_category = c_area_domain_category.id)
------------------------additional info end-------------------------------------
	order by t_estimate_conf.id
)
, w_confs_2nd_panels AS MATERIALIZED (
	select w_confs.*,
		array_agg(t_panel_refyearset_group.panel order by t_panel_refyearset_group.panel) as panels,
		array_agg(t_panel_refyearset_group.reference_year_set order by t_panel_refyearset_group.panel) as ref_year_sets
	from w_confs
	inner join nfiesta.t_panel_refyearset_group on (t_panel_refyearset_group.panel_refyearset_group = w_confs.panel_refyearset_group)
	group by w_confs.estimate_conf, w_confs.total_estimate_conf, w_confs.panel_refyearset_group, 
			w_confs.aux_conf, w_confs.aux_conf_prg, w_confs.total_estimate_conf__denom, w_confs.aux_conf__denom,
			w_confs.estimate_type_str, w_confs.sigma, w_confs.force_synthetic,
			w_confs.param_area, w_confs.param_area_label, w_confs.param_area_label_en,
			w_confs.model, w_confs.model_description,
			w_confs.estimation_cell, w_confs.estimation_cell_label, w_confs.estimation_cell_collection,
			w_confs.variable, w_confs.target_variable, w_confs.target_variable_label,
			w_confs.sub_population_category, w_confs.sub_population_category_label, w_confs.area_domain_category, w_confs.area_domain_category_label,
			w_confs.estimate_date_begin, w_confs.estimate_date_end
)
	select w_confs_2nd_panels.*,
		array_agg(t_panel_refyearset_group.panel order by t_panel_refyearset_group.panel) as aux_conf_panels
	from w_confs_2nd_panels
	left join nfiesta.t_panel_refyearset_group on (t_panel_refyearset_group.panel_refyearset_group = w_confs_2nd_panels.aux_conf_prg)
	group by w_confs_2nd_panels.estimate_conf, w_confs_2nd_panels.total_estimate_conf, w_confs_2nd_panels.panel_refyearset_group, 
			w_confs_2nd_panels.aux_conf, w_confs_2nd_panels.aux_conf_prg, w_confs_2nd_panels.total_estimate_conf__denom, w_confs_2nd_panels.aux_conf__denom,
			w_confs_2nd_panels.estimate_type_str, w_confs_2nd_panels.sigma, w_confs_2nd_panels.force_synthetic,
			w_confs_2nd_panels.param_area, w_confs_2nd_panels.param_area_label, w_confs_2nd_panels.param_area_label_en,
			w_confs_2nd_panels.model, w_confs_2nd_panels.model_description,
			w_confs_2nd_panels.estimation_cell, w_confs_2nd_panels.estimation_cell_label, w_confs_2nd_panels.estimation_cell_collection, w_confs_2nd_panels.variable, w_confs_2nd_panels.target_variable, w_confs_2nd_panels.target_variable_label,
			w_confs_2nd_panels.sub_population_category, w_confs_2nd_panels.sub_population_category_label, w_confs_2nd_panels.area_domain_category, w_confs_2nd_panels.area_domain_category_label,
			w_confs_2nd_panels.estimate_date_begin, w_confs_2nd_panels.estimate_date_end,
			w_confs_2nd_panels.panels, w_confs_2nd_panels.ref_year_sets

);
--select * from nfiesta.v_conf_overview;

GRANT SELECT ON TABLE nfiesta.v_conf_overview TO PUBLIC;

-- </view>
