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
