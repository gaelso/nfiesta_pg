--
-- Copyright 2017, 2021 ÚHÚL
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

/*addition of intersection between stratas and estimation_cell cache*/

CREATE TABLE @extschema@.t_stratum_in_estimation_cell (
	id 			serial NOT NULL,
	stratum			integer NOT NULL,
	estimation_cell		integer NOT NULL,
	geom			geometry(MultiPolygon),
	area_m2			double precision
);

ALTER TABLE @extschema@.t_stratum_in_estimation_cell
ADD CONSTRAINT fkey__t_stratum_in_estimation_cell__t_stratum
FOREIGN KEY (stratum) REFERENCES @extschema@.t_stratum;

ALTER TABLE @extschema@.t_stratum_in_estimation_cell
ADD CONSTRAINT fkey__t_stratum_in_estimation_cell__c_estimation_cell
FOREIGN KEY (estimation_cell) REFERENCES @extschema@.c_estimation_cell;

ALTER TABLE @extschema@.t_stratum_in_estimation_cell
ADD CONSTRAINT ukey__t_stratum_in_estimation_cell__stratum__estimation_cell
UNIQUE (stratum, estimation_cell);

COMMENT ON TABLE @extschema@.t_stratum_in_estimation_cell IS 'Table for storage of intersections between stratum and estimation_cell.';
COMMENT ON COLUMN @extschema@.t_stratum_in_estimation_cell.id IS 'Identificator, primary key.';
COMMENT ON COLUMN @extschema@.t_stratum_in_estimation_cell.stratum IS 'Identificator of the stratum, foreign key to t_stratum.';
COMMENT ON COLUMN @extschema@.t_stratum_in_estimation_cell.estimation_cell IS 'Identificator of the estimation cell, foreign key to c_estimation_cell.';
COMMENT ON COLUMN @extschema@.t_stratum_in_estimation_cell.geom IS 'Intersection geometry, shared portion of area between stratum and cell.';
COMMENT ON COLUMN @extschema@.t_stratum_in_estimation_cell.area_m2 IS 'Intersection area in square meters.';

COMMENT ON CONSTRAINT fkey__t_stratum_in_estimation_cell__t_stratum ON @extschema@.t_stratum_in_estimation_cell IS 'Foreign key to table t_stratum.';
COMMENT ON CONSTRAINT fkey__t_stratum_in_estimation_cell__c_estimation_cell ON @extschema@.t_stratum_in_estimation_cell IS 'Foreign key to table c_estimation_cell.';
COMMENT ON CONSTRAINT ukey__t_stratum_in_estimation_cell__stratum__estimation_cell ON @extschema@.t_stratum_in_estimation_cell IS 'Unique key on combination of stratum and estimation_cell.';

-- fill the table with dynamic data
INSERT INTO nfiesta_test.t_stratum_in_estimation_cell (stratum, estimation_cell, geom, area_m2)
SELECT
	stratum, estimation_cell, ST_Multi(geom), ST_Area(geom)
FROM
	(SELECT
		t1.id AS stratum, t2.estimation_cell, ST_Intersection(t1.geom, t2.geom) AS geom
	FROM
		@extschema@.t_stratum AS t1
	INNER JOIN
		(SELECT estimation_cell, ST_Multi(ST_Union(geom)) AS geom 
		FROM @extschema@.f_a_cell
		GROUP BY estimation_cell) AS t2
	ON
		t1.geom && t2.geom AND
		ST_Intersects(t1.geom, t2.geom) AND
		NOT ST_Touches(t1.geom, t2.geom)
	) AS t1
;
-- <function name="fn_get_panels_in_estimation_cell" schema="extschema" src="functions/extschema/configuration/fn_get_panels_in_estimation_cell.sql">
--
-- Copyright 2017, 2021 ÚHÚL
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
RETURNS TABLE (
stratum 			integer,
stratum_label 			varchar(20),
panel 				integer,
panel_label			varchar(20),
reference_year_set 		integer,
reference_year_set_label 	varchar(20),
reference_date_begin 		date,
reference_date_end 		date,
reference_year_set_fit 		boolean,
total 				integer,
is_max				boolean
)
AS
$function$
DECLARE
_change_variable 	boolean;
_cell_area_m2		double precision;
_cell_geom		geometry(MultiPolygon, 5221);
_stratas		integer[];
_inter_area_m2		double precision[];
_sum_stratas_m2		double precision;
_result_test		boolean;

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

-- cell data
WITH w_cell AS (
	-- cell geometry can be divided into smaller blocks, thats why ST_Collect
	SELECT estimation_cell, sum(st_area(geom)) AS area_m2, ST_Multi(ST_Union(geom)) AS geom
	FROM @extschema@.f_a_cell
	WHERE estimation_cell = $1
	GROUP BY estimation_cell
)
SELECT	area_m2, geom
FROM w_cell
INTO _cell_area_m2, _cell_geom;

-- stratas in cell
WITH w_stratas AS (
	SELECT stratum, area_m2
	FROM @extschema@.t_stratum_in_estimation_cell
	WHERE estimation_cell = $1
)
SELECT	array_agg(stratum), sum(area_m2)
FROM w_stratas
INTO _stratas, _inter_area_m2, _sum_stratas_m2;

IF _sum_stratas_m2 IS NULL
THEN
	RAISE EXCEPTION 'Estimation cell is not covered by any stratum (estimation_cell = %).', _estimation_cell;
END IF;

-- test on cell coverage
-- two decimal places considered when comparing the final product of division with 1
_result_test := (SELECT CASE WHEN round(_sum_stratas_m2::numeric/_cell_area_m2::numeric, 2) = 1 THEN true ELSE false END);

IF _result_test = false
THEN
	RAISE WARNING 'The intersection of stratas and cell (% ha) is less then area of whole estimation cell (% ha).', 
			round(_sum_stratas_m2::numeric/10000.0,1), round(_cell_area_m2::numeric/10000.0,1);
END IF;

-- return the list of panels for given target variable
-- if the reference time period is met then it is stated in column reference_year_set_fit
RETURN QUERY
WITH w_data AS (
	SELECT
		t1.id AS stratum,
		t1.stratum AS stratum_label, 
		t2.panel, 
		t2.panel_label,
		t2.reference_year_set,
		t2.reference_year_set_label,
		t2.reference_date_begin,
		t2.reference_date_end,
		t2.reference_year_set_fit,
		t2.total
	FROM
		(SELECT t1.id, t1.stratum FROM @extschema@.t_stratum AS t1 WHERE array[id] <@ _stratas) AS t1
	-- could be inner join, every stratum has to have at least one panel
	-- but in case of not available target variable, stratum would disappear from the list
	LEFT JOIN
		(SELECT
			t2.stratum,
			t2.id AS panel,
			t2.panel AS panel_label,
			t2.plot_count AS total,
			t4.id AS reference_year_set,
			t4.reference_year_set AS reference_year_set_label,
			t4.reference_date_begin,
			t4.reference_date_end,
			-- test if reference_year_set fits the parameteres given
			CASE
			WHEN 	t4.reference_date_begin >= $2 AND
				t4.reference_date_end <= $3 
			THEN true
			ELSE false
			END AS reference_year_set_fit
		FROM
			@extschema@.t_panel AS t2
		-- inner join, assuming every panel has SOME reference_year_set mapping
		INNER JOIN
			@extschema@.cm_refyearset2panel_mapping AS t3
		ON
			t2.id = t3.panel
		-- again inner join, I am curious, what other reference year sets are possible in case the required dates does not fit (but target variable available)
		INNER JOIN
			@extschema@.t_reference_year_set AS t4
		ON
			t3.reference_year_set = t4.id
		-- inner join, target variable must fit
		INNER JOIN
			@extschema@.t_available_datasets AS t5
		ON
			t2.id = t5.panel AND
			t4.id = t5.reference_year_set AND
			t5.variable = $4 ) AS t2
	ON
		t1.id = t2.stratum

), w_max AS (
	SELECT 
		t1.stratum, t1.stratum_label, t1.panel, t1.panel_label, 
		t1.reference_year_set, t1.reference_year_set_label, t1.reference_date_begin, t1.reference_date_end, t1.reference_year_set_fit, t1.total,
		-- maximum number of plots for a group of panels with the same reference_year_set 
		-- and within belonging to the required reference period
		max(t1.total) OVER(PARTITION BY t1.stratum, t1.panel, t1.reference_year_set, t1.reference_year_set_fit) AS max_total
	FROM w_data AS t1
)
SELECT
	t1.stratum, t1.stratum_label, t1.panel, t1.panel_label, 
	t1.reference_year_set, t1.reference_year_set_label, t1.reference_date_begin, t1.reference_date_end, t1.reference_year_set_fit, t1.total,
	CASE WHEN t1.total = t1.max_total THEN true ELSE false END AS is_max
FROM
	w_max AS t1;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

--COMMENT ON FUNCTION @extschema@.fn_get_panels_in_estimation_cell() IS '.';

-- </function>
