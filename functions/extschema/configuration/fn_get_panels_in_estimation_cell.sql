--
-- Copyright 2017, 2020 ÚHÚL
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

-- Function: @extschema@.fn_get_panels_in_estimation_cell(integer, regclass)
--DROP FUNCTION @extschema@.fn_get_panels_in_estimation_cell(integer,date,date,character varying,integer,integer);
CREATE OR REPLACE FUNCTION @extschema@.fn_get_panels_in_estimation_cell(_estimation_cell integer, _estimate_date_begin date, _estimate_date_end date, _target_variable integer)
RETURNS integer
AS
$function$
DECLARE
_total_estimate_conf		integer;
_stratas			integer[];
_stratas_wp			integer[];
_panels_used			integer[];
_refyearsets			integer[];
_target_label			varchar;
_cell				varchar;
_change_variable		boolean;
BEGIN

_change_variable := (
		SELECT		CASE WHEN t3.id = 2 THEN true ELSE false END
		FROM 		@extschema@.t_variable AS t1
		LEFT JOIN 	@extschema@.c_target_variable AS t2 ON t1.target_variable = t2.id
		LEFT JOIN	@extschema@.c_state_or_change AS t3 ON t2.state_or_change = t3.id
		WHERE t1.id = $5
		);
	
-- panels order
--IF _panels IS NOT NULL THEN _panels := (SELECT array_agg(panel ORDER BY panel) FROM unnest(_panels) AS t(panel));
--END IF;

-- test on cell coverage

	-- which stratas covers the cell (fully?)
	SELECT
		array_agg(t1.id ORDER BY t1.id)
	FROM
		@extschema@.t_stratum AS t1
	INNER JOIN
		@extschema@.f_a_cell AS t2
	ON
		-- not buffered stratum
		ST_Intersects(t1.geom, t2.geom)
	WHERE
		t2.estimation_cell = $1
	INTO _stratas;

	IF _stratas IS NULL
	THEN
		RAISE EXCEPTION 'The specified cell is not intersected by any stratum. Choose another estimation cell.';
	END IF;

WITH w_cell AS (
	-- cell geometry can be divided into smaller blocks, thats why ST_Collect
	SELECT estimation_cell, sum(st_area(geom)) AS area_m2, ST_Collect(geom) AS geom
	FROM @extschema@.f_a_cell
	WHERE estimation_cell = $1
	GROUP BY estimation_cell
),
w_stratas AS (
	SELECT t1.id, ST_Area(ST_Intersection(t1.geom, t2.geom)) AS inter_area_m2
	FROM @extschema@.t_stratum AS t1
	INNER JOIN w_cell AS t2
	-- only pure intersects, not only touches, stratum must go through cell
	ON ST_Intersects(t1.geom, t2.geom) AND NOT ST_Touches(t1.geom, t2.geom)
),
w_data AS (
	SELECT	t1.id AS stratum, 
		t2.id AS panel, 
		t9.id AS reference_year_set, 
		CASE
		WHEN 	t9.reference_date_begin >= $2 AND
			t9.reference_date_end <= $3 
		THEN true
		ELSE false
		END AS reference_year_set_fit,
		t2.plot_count AS total
	FROM
		w_stratas AS t1
	-- inner join, every stratum has to have at least one panel
	INNER JOIN
		@extschema@.t_panel AS t2
	ON
		t1.id = t2.stratum
	-- inner join, assuming every panel has SOME reference_year_set mapping
	INNER JOIN
		@extschema@.cm_refyearset2panel_mapping AS t8
	ON
		t2.id = t8.panel
	-- again inner join, I am curious, what other reference year sets are possible in case the required dates does not fit
	INNER JOIN
		@extschema@.t_reference_year_set AS t9
	ON
		t8.reference_year_set = t9.id
		-- AND t9.reference_date_begin >= $2 AND
		-- t9.reference_date_end <= $3
	INNER JOIN
		@extschema@.t_available_datasets AS t6
	ON
		t2.id = t6.panel AND
		t9.id = t6.reference_year_set
	-- inner join, at least target variable has to fit
	INNER JOIN
		@extschema@.t_variable AS t7
	ON
		t6.variable = t7.id AND
		t7.id = $7
	GROUP BY
		t1.id, t2.id, t9.id
)
SELECT 
	stratum, panel, reference_year_set, reference_year_set_fit, total,
	max(total) OVER(PARTITION BY stratum, panel, reference_year_set, reference_year_set_fit) AS max_total
FROM w_data;
SELECT
	CASE WHEN total = max_total THEN true ELSE false END AS max_fit
FROM	


	-- if it is change variable, the panels resulted in previous query are those who have the target variable available,
	-- that, they have been measured at least twice, otherwise the change target variable would not be available
	-- but there must be also reference for the beginning of the reference period of sample panel
	-- in other words, the sample panel must be measured twice WITHIN the given period

	IF _change_variable = true
	THEN
		SELECT
			array_agg(DISTINCT stratum ORDER BY stratum) AS stratas,
			array_agg(t1.panel ORDER BY t1.panel) AS panels
		FROM
			@extschema@.t_panel AS t1
		INNER JOIN
			@extschema@.cm_refyearset2panel_mapping AS t2
		ON	t1.id = t2.panel
		INNER JOIN
			@extschema@.t_reference_year_set AS t3
		ON	t2.reference_year_set = t3.id
		WHERE
			t2.panel = ANY(_panels_used) AND	-- panels measured twice
			NOT t3.id = ANY(_refyearsets) AND	-- give away reference year sets already accounted
			t3.reference_date_begin >= $2 AND	-- condition for the given period
			t3.reference_date_end <= $3
		INTO _stratas_wp, _panels_used;			-- resulted list of panels used for calculation
	END IF;

	-- simple check if panels found are the same as panels required
	IF _panels IS NOT NULL AND (_panels != _panels_used OR _panels_used IS NULL)
	THEN
		RAISE EXCEPTION 'Required panels does not meet the computation criteria (measured target variable for given estimation period)!
Only these panels from specified array can be used: (%). Or You can try to not specify panels, the function will try to find the maximum of possible panels.', _panels_used;
	END IF;

	-- estimate cannot be computed (if panels are not specified)
	-- for some reason the target variable is not available for all stratas
	-- the estimation period is not compatible with the measured period of target variable
	-- or the target variable is not available itself
	IF _stratas != _stratas_wp OR _stratas_wp IS NULL
	THEN
		RAISE EXCEPTION 'Not all stratas are covered with the specified target variable for given estimation period!';
	END IF;

-- insert into table t_panel2total_2ndph_estimate_conf
INSERT INTO @extschema@.t_panel2total_2ndph_estimate_conf (total_estimate_conf, panel, reference_year_set)
SELECT
	_total_estimate_conf, panel, reference_year_set
FROM
	unnest(_panels_used) WITH ORDINALITY AS t1(panel, id)
INNER JOIN
	unnest(_refyearsets) WITH ORDINALITY AS t2(reference_year_set,id)
ON
	t1.id = t2.id;

-- insert into table t_estimate_conf
INSERT INTO @extschema@.t_estimate_conf (estimate_type, total_estimate_conf, denominator)
SELECT 1, _total_estimate_conf, NULL;

RETURN _total_estimate_conf;


END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

--COMMENT ON FUNCTION @extschema@.fn_get_panels_in_estimation_cell() IS '.';
