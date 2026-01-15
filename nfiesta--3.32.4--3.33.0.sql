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

-- <function function_name="fn_api_get_panel_refyearset_groups_in_configs" function_schema="extschema" src="functions/extschema/configuration/fn_api_get_panel_refyearset_groups_in_configs.sql" />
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

--DROP FUNCTION nfiesta.fn_api_get_panel_refyearset_groups_in_configs(INT, INT[], BOOLEAN);
CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_panel_refyearset_groups_in_configs(_estimation_period INT, _estimation_cells INT[], _status_variable BOOLEAN)
RETURNS TABLE (
_country_id INT,
_country_label VARCHAR(200),
_country_label_en VARCHAR(200),
_country_description TEXT,
_country_description_en TEXT,
_strata_set_id INT,
_strata_set_label VARCHAR(200),
_strata_set_label_en VARCHAR(200),
_strata_set_description TEXT,
_strata_set_description_en TEXT,
_stratum_id INT,
_stratum_label VARCHAR(200),
_stratum_label_en VARCHAR(200),
_stratum_description TEXT,
_stratum_description_en TEXT,
_panel_refyearset_group_id INT,
_panel_refyearset_group_label VARCHAR(200),
_panel_refyearset_group_label_en VARCHAR(200),
_panel_refyearset_group_description TEXT,
_panel_refyearset_group_description_en TEXT,
_panels INT[],
_refyearsets INT[],
_sts_option INT,
_group_count BIGINT,
_strata_count BIGINT)
AS
$function$
BEGIN

-- testing input arguments if not NULL
IF _estimation_period IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_panel_refyearset_groups_in_configs: Function argument _estimation_period INT must not be NULL!';
END IF;

IF _estimation_cells IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_panel_refyearset_groups_in_configs: Function argument _estimation_cells INT[] must not be NULL!';
END IF;

IF _status_variable IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_panel_refyearset_groups_in_configs: Function argument _status_variable BOOLEAN must not be NULL!';
END IF;

-- checking input arrays if they do not contain NULL
IF (SELECT array_position(_estimation_cells, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_get_panel_refyearset_groups_in_configs: Function argument _estimation_cells INT[] must not be an array containing NULL!';
END IF;

RETURN QUERY EXECUTE '
WITH w_prg_in_configs AS (
    SELECT DISTINCT
    cprg.id AS panel_refyearset_group_id,
    cprg.label AS panel_refyearset_group_label,
    cprg.label_en AS panel_refyearset_group_label_en,
    cprg.description AS panel_refyearset_group_description,
    cprg.description_en AS panel_refyearset_group_description_en,
    prg.panel,
    prg.reference_year_set 
    FROM
        nfiesta.t_total_estimate_conf tec 
    INNER JOIN 
        nfiesta.t_panel_refyearset_group prg ON tec.estimation_period = $1 AND tec.panel_refyearset_group = prg.panel_refyearset_group
    INNER JOIN 
    	nfiesta.c_panel_refyearset_group cprg ON prg.panel_refyearset_group = cprg.id
    ), w_panrefs AS ( 
    SELECT
        cc.id AS country_id,
        cc.label AS country_label,
        cc.label_en AS country_label_en,
        cc.description AS country_description,
        cc.description_en AS country_description_en,
        tss.id AS strata_set_id,
        tss.strata_set AS strata_set_label,
        tss.strata_set AS strata_set_label_en,
        tss.label::TEXT AS strata_set_description,
        tss.label::TEXT AS strata_set_description_en,
        ts.id AS stratum_id,
        ts.stratum AS stratum_label,
        ts.stratum AS stratum_label_en,
        ts.label::TEXT AS stratum_description,
        ts.label::TEXT AS stratum_description_en,
	    prg.panel_refyearset_group_id,
	    prg.panel_refyearset_group_label,
	    prg.panel_refyearset_group_label_en,
	    prg.panel_refyearset_group_description,
	    prg.panel_refyearset_group_description_en,
        array_agg(prg.panel ORDER BY prg.panel) AS panels,
        array_agg(prg.reference_year_set ORDER BY prg.panel) AS refyearsets
    FROM
        w_prg_in_configs AS prg
    INNER JOIN 
        sdesign.t_panel tp ON prg.panel = tp.id
    INNER JOIN 
        sdesign.t_reference_year_set AS trys ON trys.status_variables = $3 AND prg.reference_year_set = trys.id
    INNER JOIN 
        sdesign.t_stratum ts ON ts.id = tp.stratum
    INNER JOIN
        sdesign.t_strata_set tss ON ts.strata_set = tss.id 
    INNER JOIN 
        sdesign.c_country cc ON cc.id = tss.country 
    GROUP BY 
        cc.id, cc.label, cc.label_en, cc.description, cc.description_en, tss.id, tss.strata_set, tss."label", ts.id, ts.stratum, ts."label", prg.panel_refyearset_group_id,
	    prg.panel_refyearset_group_label, prg.panel_refyearset_group_label_en, prg.panel_refyearset_group_description, prg.panel_refyearset_group_description_en
    ), w_sts AS (
	SELECT DISTINCT country_id, strata_set_id FROM w_panrefs
	), w_csts AS (
	SELECT 
		country_id,
		count(*) AS csts
	FROM w_sts
	GROUP BY country_id
	), w_nsts AS (
	SELECT 
		*, ROW_NUMBER() OVER (PARTITION BY country_id) AS nsts
	FROM 
		w_sts
	), w_rep AS (
	SELECT 
		generate_series(1, round(nrep::numeric,0)::int) AS sts_option
	FROM 
		(SELECT EXP(sum(ln(csts))) AS nrep FROM w_csts)
	), w_rep_table AS (
	SELECT 
		w_nsts.country_id,
		w_nsts.strata_set_id,
		w_rep.sts_option
	FROM 
		w_nsts
	INNER JOIN 
		w_csts ON w_nsts.country_id = w_csts.country_id
	INNER JOIN 
		w_rep ON CASE WHEN w_rep.sts_option % w_csts.csts != 0 THEN w_rep.sts_option % w_csts.csts ELSE w_csts.csts END = w_nsts.nsts
	), w_rep_table_full AS (
	SELECT 
	w_panrefs.*,
	w_rep_table.sts_option
	FROM 
	w_panrefs
	INNER JOIN 
	w_rep_table ON w_panrefs.country_id = w_rep_table.country_id AND w_panrefs.strata_set_id = w_rep_table.strata_set_id
 	), w_st_in_sts_option AS (
 	SELECT DISTINCT country_id, strata_set_id, stratum_id, sts_option 
 	FROM w_rep_table_full
 	), w_data_full AS (
	SELECT 
		w_rep_table_full.*, 
		count(*) OVER (PARTITION BY t.sts_option, panel_refyearset_group_id) AS group_count,
		strata_count
	FROM w_rep_table_full 
	INNER JOIN (SELECT sts_option, count(*) AS strata_count FROM w_st_in_sts_option GROUP BY sts_option) AS t 
	ON w_rep_table_full.sts_option = t.sts_option
	)
	SELECT * FROM w_data_full 
	WHERE group_count = strata_count AND stratum_id IN (SELECT stratum FROM nfiesta.t_stratum_in_estimation_cell WHERE ARRAY[estimation_cell] <@ $2)
' USING _estimation_period, _estimation_cells, _status_variable;
END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_api_get_panel_refyearset_groups_in_configs(INT, INT[], BOOLEAN) IS 
'The function returns groups of panel and reference yearsets that are used in existing estimates for given estimation period, set of estimation cells and ' 
'type of variable (status or change). In case choice among more sampling strata is possible in a country, the options are disinguished by the value of sts_option.'
'column.';

/* tests
------------------------------------------------- testing invalid inputs ------------------------------------------------------------------------------
-- test NULL for _estimation_period argument
SELECT * FROM nfiesta.fn_api_get_panel_refyearset_groups_in_configs(NULL, ARRAY[100], true);

-- test NULL for _estimation_cells argument
SELECT * FROM nfiesta.fn_api_get_panel_refyearset_groups_in_configs(1, NULL, true);

-- test NULL for _status_variable argument
SELECT * FROM nfiesta.fn_api_get_panel_refyearset_groups_in_configs(1, ARRAY[100], NULL);

-- test for NULL as an element of _estimation_cells argument
SELECT * FROM nfiesta.fn_api_get_panel_refyearset_groups_in_configs(1, ARRAY[100, NULL], true);
SELECT * FROM nfiesta.fn_api_get_panel_refyearset_groups_in_configs(1, ARRAY[NULL]::int[], false);

------------------------------------------------ testing valid inputs ---------------------------------------------------------------------------------
-- valid test with status variables
SELECT * FROM nfiesta.fn_api_get_panel_refyearset_groups_in_configs(1, ARRAY[100], true);

-- valid test without status variables
SELECT * FROM nfiesta.fn_api_get_panel_refyearset_groups_in_configs(1, ARRAY[100], false);
*/
-- </function>

-- Drop fn_system_utilization function
DROP FUNCTION IF EXISTS nfiesta.fn_system_utilization();
