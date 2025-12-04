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
--

-- Function: nfiesta.nfiesta.fn_api_save_total_difference_config(INT, INT[], INT[], INT[], VARCHAR)
-- DROP FUNCTION nfiesta.fn_api_save_total_difference_config(INT, INT[], INT[], INT[], VARCHAR);
-- funkce vraci seznam moznych promennych citatele
CREATE OR REPLACE FUNCTION nfiesta.fn_api_save_total_difference_config(
	_estimation_period_1st INT,
	_estimation_period_2nd INT, 
	_panel_refyearset_group_1st INT,
	_panel_refyearset_group_2nd INT
	_estimation_cell INT,
	_sub_population_category INT,
	_area_domain_category INT
RETURNS TABLE (
	estimate_conf INT
)
AS
$function$
DECLARE
_est_conf INT;
_conf_1st INT;

BEGIN
	-- checking input arguments for NULL
IF _estimation_period IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_total_difference_config: Function argument _estimate_period must not be NULL!';
END IF;
	
IF _estimation_cells IS NULL THEN 
	RAISE EXCEPTION 'fn_api_save_total_difference_config: Function argument _estimation_cells INT[] must not be NULL!';
END IF;

IF _target_variable_id IS NULL THEN 
	RAISE EXCEPTION 'fn_api_save_total_difference_config: Function argument _target_variable_id INT must not be NULL!';
END IF;

IF _panel_refyearset_group_id IS NULL THEN 
	RAISE EXCEPTION 'fn_api_save_total_difference_config: Function argument _panel_refyearset_group_id  INT must not be NULL!';
END IF;

IF _variables IS NULL THEN 
	RAISE EXCEPTION 'fn_api_save_total_difference_config: Function argument _subpopulation_categories INT[] must not be NULL!';
END IF;

-- checking if _estimation_cells array does not contain NULL
IF (SELECT array_position(_estimation_cells, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_save_total_difference_config: Function argument _estimation_cells INT[] must not be an array containing NULL!';
END IF;

IF (SELECT array_position(_variables, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_save_total_difference_config: Function argument _variables INT[] must not be an array containing NULL!';
END IF;

SELECT 
	t1.id AS estimate_conf_id
FROM
	nfiesta.t_estimate_conf AS t1
INNER JOIN 
	nfiesta.t_total_estimate_conf AS t2 ON 
	t1.estimate_type = 1 AND t1.total_estimate_conf = t2.id AND t2.estimation_period = _estimation_period_1st AND estimation_cell = _estimation_cell 
	AND phase_estimate_type = 1 AND panel_refyearset_group = _panel_refyearset_group_1st
INNER JOIN 
	nfiesta.t_variable AS t3 ON t2.variable = t3.id AND t3.sub_population_category IS NULL AND area_domain_category = 1 AND target_variable = 1
INTO _conf_1st;

If _conf_1st IS NULL
	RAISE EXCEPTION 'fn_api_save_total_difference_config: No configuration of the first estimate found!';
END IF;

SELECT 
	t1.id AS estimate_conf
FROM
	nfiesta.t_estimate_conf AS t1
INNER JOIN 
	nfiesta.t_total_estimate_conf AS t2 ON 
	t1.estimate_type = 1 AND t1.total_estimate_conf = t2.id AND t2.estimation_period = _estimation_period_2nd AND estimation_cell = _estimation_cell 
	AND phase_estimate_type = 1 AND panel_refyearset_group = _panel_refyearset_group_2nd
INNER JOIN 
	nfiesta.t_variable AS t3 ON t2.variable = t3.id AND t3.sub_population_category IS NULL AND area_domain_category = 1 AND target_variable = 1
INTO _est_conf;

If _conf_2nd IS NULL
	RAISE EXCEPTION 'fn_api_save_total_difference_config: No configuration of the second estimate found!';
END IF;

-- insert into table t_estimate_conf
INSERT INTO nfiesta.t_estimate_conf (estimate_type, total_estimate_conf, denominator, estimate_conf)
SELECT 3, _conf_1st, NULL, _est_conf;
RETURN _total_estimate_conf;


END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_api_save_total_difference_config(INT, INT[], INT[], INT[], VARCHAR) IS 
'This function return groups of panel and reference yearsets of existing estimate configurations for '
'target variables with the same unit of measure as the input argument _unit_of_measure. An array of '
'variables (categorisation and target variable) is also returned. The output follows sets of cells ' 
'for which the same group of panel and reference yarset combinations is used in the existing '
'configuration of estimates.';

/* tests
------------------------------------------------- testing invalid inputs ------------------------------------------------------------------------------
-- test NULL for _estimate_period
SELECT * FROM nfiesta.fn_api_save_total_difference_config (NULL, ARRAY[2], ARRAY[NULL::int], ARRAY[1,2], 'ha');

-- test for NULL within _estimation_cells
SELECT * FROM nfiesta.fn_api_save_total_difference_config(1, NULL, ARRAY[NULL::int], ARRAY[1,2], 'ha');

-- test NULL for _subpopulation_categories argument
SELECT * FROM nfiesta.fn_api_save_total_difference_config(1, ARRAY[2], NULL, ARRAY[1,2], 'ha');

-- test for NULL within _area_domain_categories
SELECT * FROM nfiesta.fn_api_save_total_difference_config(1, ARRAY[2], ARRAY[NULL::int], NULL, 'ha');

-- test NULL for _unit_of_measure
SELECT * FROM nfiesta.fn_api_save_total_difference_config(1, ARRAY[2], ARRAY[NULL::int], ARRAY[1,2], NULL);

-- test of no data situation for all estimation cells
SELECT * FROM nfiesta.fn_api_save_total_difference_config(1, ARRAY[NULL::int], ARRAY[NULL::int], ARRAY[1,2], 'ha');

------------------------------------------------ testing valid inputs ---------------------------------------------------------------------------------
-- test for ARRAY[1,2] in subpopulations does not retrieve any data 
SELECT * FROM nfiesta.fn_api_save_total_difference_config(1, ARRAY[2], ARRAY[1,2], ARRAY[NULL::int], 'ha');

-- for NULL in subpopulation some options are returned
SELECT * FROM nfiesta.fn_api_save_total_difference_config(1, ARRAY[2], ARRAY[NULL::int], ARRAY[1,2], 'ha');
*/