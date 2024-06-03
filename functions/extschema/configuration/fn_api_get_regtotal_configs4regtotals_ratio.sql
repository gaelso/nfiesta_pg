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

-- Function: nfiesta.fn_api_get_regtotal_configs4regtotals_ratio(INT, ARRAY[INT], ARRAY[INT])
-- DROP FUNCTION nfiesta.fn_api_get_regtotal_configs4regtotals_ratio(INT, INT[], INT[]);

CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_regtotal_configs4regtotals_ratio(_estimation_period INT, _estimation_cells INT[], _variables_nom INT[], _variables_denom[])
RETURNS TABLE(
 	total_estiamate_conf_nominator INT,
 	total_estimate_conf_denominator INT,
	panel_refyearset_group_id INT, 
	panel_refyearset_group_label VARCHAR(200),
	panel_refyearset_group_label_en VARCHAR(200),
	panel_refyearset_group_description TEXT,
	panel_refyearset_group_description_en TEXT
	
	)
AS
$function$
BEGIN

-- testing input arguments if not NULL
IF _estimation_period IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_regtotal_configs4regtotals_ratio: Function argument _estimation_period INT must not be NULL!';
END IF;

IF _estimation_cells IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_regtotal_configs4regtotals_ratio: Function argument _estimation_cells INT[] must not be NULL!';
END IF;

IF _variables IS NULL THEN
	RAISE EXCEPTION 'fn_api_get_regtotal_configs4regtotals_ratio: Function argument _variables INT[] must not be NULL!';
END IF;

-- checking input arrays if they do not contain NULL
IF (SELECT array_position(_estimation_cells, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_get_regtotal_configs4regtotals_ratio: Function argument _estimation_cells INT[] must not be an array containing NULL!';
END IF;

IF (SELECT array_position(_variables, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_get_regtotal_configs4regtotals_ratio: Function argument _variables INT[] must not be an array containing NULL!';
END IF;

-- checking one cell collection within input argument _estimation_cells 
IF (SELECT count(DISTINCT estimation_cell_collection) FROM nfiesta.c_estimation_cell WHERE ARRAY[id] <@ _estimation_cells) IS DISTINCT FROM 1 THEN 
	RAISE EXCEPTION 'fn_api_get_regtotal_configs4regtotals_ratio: Function argument _estimation_cells INT[] must contain cells corresponding to one and the only estimation cell collection!';
END IF;

RETURN QUERY EXECUTE 

WITH w_vars AS MATERIALIZED (
	SELECT 
		vnom.vid AS variable_nominator, 
		vdenom.vid AS variable_denominator
	FROM 
		unnest(ARRAY[1,2,3]) WITH ORDINALITY vnom (vid,ord) 
	FULL JOIN 
		unnest(ARRAY[3,3,3]) WITH ORDINALITY vdenom (vid, ord) 
	ON vnom.ord = vdenom.ord
)
SELECT 
	
FROM
	nfiesta.t_total_estimate_conf AS t1
INNER JOIN
	nfiesta.t_total_estimate_conf AS t2
ON 
	t1.estimation_cell = t2.estimation_cell AND 
	t1.panel_refyearset_group = t2.panel_refyearset_group AND 
	t1.phase_estimate_type = 2 AND 
	t2.phase_estimate_type = 2 AND 
	t1.force_synthetic = t2.force_synthetic
INNER JOIN 
	w_vars AS t3
ON 
	t1.variable = t3.variable_nominator AND 
	t2.variable = t3.variable_denominator
INNER JOIN 
	nfiesta.t_aux_conf AS t4 
	ON t1.aux_conf = t4.id
INNER JOIN 
	nfiesta.t_aux_conf AS t5
	ON t2.aux_conf = t5.id
INNER JOIN 
	nfiesta.f_a_param_area AS t6
	ON t4.param_area = t6.gid
INNER JOIN 
	nfiesta.f_a_param_area AS t7
	ON t5.param_area = t7.gid
WHERE 
	ARRAY[t1.estimation_cell] <@ ARRAY[100] AND 
	t1.estimation_period = 1 AND 
	t6.gid = t7.gid -- for identical cells, assuming the same param area type, also the prama areas must match
)
	







USING _estimation_period, _estimation_cells, _variables;
END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION  nfiesta.fn_api_get_regtotal_configs4regtotals_ratio(INT, INT[], INT[]) IS 
'Function returns list of strata and panel refyearset groups with a Bollean '
'indicator saying whether 1p configurations using the group correspond to all '
'desired regression estimates, i.e. considering a subset of cells for estimation ' 
'intersecting (not just touching) the stratum and considering the desired list of '
'variables.';

/* tests
-- test NULL for _estimation_period argument
SELECT * FROM nfiesta.fn_api_get_regtotal_configs4regtotals_ratio(NULL, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[1,2,3]);

-- test NULL for _estimation_cell argument
SELECT * FROM nfiesta.fn_api_get_regtotal_configs4regtotals_ratio(1, NULL, ARRAY[1,2,3]);

-- test NULL for _variables argument
SELECT * FROM nfiesta.fn_api_get_regtotal_configs4regtotals_ratio(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], NULL);

-- test for NULL as an element of _estimation_cell argument
SELECT * FROM nfiesta.fn_api_get_regtotal_configs4regtotals_ratio(1, ARRAY[44,45,46,47,NULL,49,50,51,52,53,56,57,58,62], ARRAY[1,2,3]);
SELECT * FROM nfiesta.fn_api_get_regtotal_configs4regtotals_ratio(1, ARRAY[NULL], ARRAY[1,2,3]);
SELECT * FROM nfiesta.fn_api_get_regtotal_configs4regtotals_ratio(1, ARRAY[NULL]::int[], ARRAY[1,2,3]);

-- test for NULL as an element of _variables argument
SELECT * FROM nfiesta.fn_api_get_regtotal_configs4regtotals_ratio(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[NULL,2,NULL]);
SELECT * FROM nfiesta.fn_api_get_regtotal_configs4regtotals_ratio(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[NULL]);
SELECT * FROM nfiesta.fn_api_get_regtotal_configs4regtotals_ratio(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[NULL]::int[]);

-- test if estimation cells belong to one estimation cell collection (adding 1 to the valid array _estimation_cells, 1 
-- belongs to another collection but the same stratum
SELECT * FROM nfiesta.fn_api_get_regtotal_configs4regtotals_ratio(1, ARRAY[1,44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[1,2,3]);

-- tests on valid input
-- cells of one stratum three variables, complete group
SELECT * FROM nfiesta.fn_api_get_regtotal_configs4regtotals_ratio(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[1,2,3]);

-- cells of one stratum, one variable without configuration added to three with configuration making the group incomplete
SELECT * FROM nfiesta.fn_api_get_regtotal_configs4regtotals_ratio(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[1,2,3,-1]);

-- cells of one stratum, one variable without configuration, no group given (NULL)
SELECT * FROM nfiesta.fn_api_get_regtotal_configs4regtotals_ratio(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[-1]);
*/