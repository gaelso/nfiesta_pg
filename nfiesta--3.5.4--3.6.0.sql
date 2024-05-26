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

-- <function name="fn_api_find_1pgroups4regtotal" schema="extschema" src="functions/extschema/configuration/fn_api_find_1pgroups4regtotal.sql">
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

-- Function: @extschema@.fn_api_find_1pgroups4regtotal(INT, ARRAY[INT], ARRAY[INT])
--DROP FUNCTION @extschema@.fn_api_find_1pgroups4regtotal(INT, INT[], INT[]);

CREATE OR REPLACE FUNCTION @extschema@.fn_api_find_1pgroups4regtotal(_estimation_period INT, _estimation_cells INT[], _variables INT[])
RETURNS TABLE(estimation_period INT, stratum INT, panel_refyearset_group INT, complete_group BOOLEAN)
AS
$function$
DECLARE

BEGIN

-- testing input parameters if not NULL
IF _estimation_period IS NULL THEN
	RAISE EXCEPTION 'fn_api_find_1pgroups4regtotal: parameter _estimation_period INT must not be null!';
END IF;

IF _estimation_cells IS NULL THEN
	RAISE EXCEPTION 'fn_api_find_1pgroups4regtotal: parameter _estimation_cells INT[] must not be null!';
END IF;

IF _variables IS NULL THEN
	RAISE EXCEPTION 'fn_api_find_1pgroups4regtotal: parameter _variables INT[] must not be null!';
END IF;

-- checking input arrays if they do not contain NULL
IF (SELECT array_position(_estimation_cells, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_find_1pgroups4regtotal: parameter _estimation_cells INT[] must not be an array containing NULL!';
END IF;

IF (SELECT array_position(_variables, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_find_1pgroups4regtotal: parameter _variables INT[] must not be an array containing NULL!';
END IF;

-- checking one cell collection within input parameter _estimation_cells 
IF (SELECT count(DISTINCT estimation_cell_collection) FROM @extschema@.c_estimation_cell WHERE ARRAY[id] <@ _estimation_cells) IS DISTINCT FROM 1 THEN 
	RAISE EXCEPTION 'fn_api_find_1pgroups4regtotal: parameter _estimation_cells INT[] must contain cells corresponding to one and the only estimation cell collection!';
END IF;


RETURN QUERY EXECUTE '
WITH w_reg2conf AS (
	SELECT 
		$1 AS estimation_period_reg,
		t3.stratum AS stratum_reg,
		t1.estimation_cell AS estimation_cell_reg,
		t2.variable AS variable_reg
	FROM
	  (SELECT unnest($2) AS estimation_cell) AS t1 
	 CROSS JOIN
	  (SELECT unnest($3) AS variable) AS t2
	 INNER JOIN
	  @extschema@.t_stratum_in_estimation_cell AS t3
	 ON t1.estimation_cell = t3.estimation_cell
), w_conf1p AS (
SELECT 
	t1.*,
	t2.*,
	count(*) OVER (PARTITION BY t1.estimation_period_reg, t1.stratum_reg) AS no_of_desired_reg_estimates,
	count(*) FILTER (WHERE t2.panel_refyearset_group IS NOT NULL) OVER (PARTITION BY t1.estimation_period_reg, t1.stratum_reg, t2.panel_refyearset_group) AS no_configured_1pestimates_per_group
FROM 
	w_reg2conf AS t1
LEFT JOIN @extschema@.t_total_estimate_conf  AS t2
	ON 
	t1.estimation_period_reg = t2.estimation_period AND
	t1.estimation_cell_reg = t2.estimation_cell AND
	t1.variable_reg = t2.variable AND
	t2.phase_estimate_type = 1

), w_conf1p_agg AS ( 
SELECT DISTINCT
	estimation_period_reg,
	stratum_reg,
	panel_refyearset_group,
	no_of_desired_reg_estimates = no_configured_1pestimates_per_group AS complete_group
FROM 
	w_conf1p
WHERE panel_refyearset_group IS NOT NULL
-- the above could be the final query, but we need to add records for strata with NULL in panel_refyearset_group in case there are no 1p configiration 
-- for any cell and for any varibale either so the WHERE condition filter such records out
-- at the same time the WHERE is needed in order to avoid duplicate records (one with NULL group, the other NOT NULL but still incomplete) for groups with
-- partial configuration for some cells or for some variables only
)
SELECT 
-- here by left JOIN we get records for all strata at any circumstances, 
--potentially with NULL groups (no 1p configs at all for any cell and any desired variable within the given stratum)
	t1.estimation_period_reg AS estimation_period,
	t1.stratum_reg AS stratum,
	t2.panel_refyearset_group,
	t2.complete_group
FROM 
	(SELECT DISTINCT estimation_period_reg, stratum_reg FROM w_reg2conf) AS t1
LEFT JOIN
	w_conf1p_agg AS t2
ON t1.estimation_period_reg = t2.estimation_period_reg AND t1.stratum_reg = t2.stratum_reg
ORDER BY t1.estimation_period_reg, 	t1.stratum_reg, t2.panel_refyearset_group;' USING _estimation_period, _estimation_cells, _variables;
END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION  @extschema@.fn_api_find_1pgroups4regtotal(INT, INT[], INT[]) IS 
'Function returns list of strata and panel refyearset groups with a Bollean '
'indicator saying whether 1p configurations using the group correspond to all '
'desired regression estimates, i.e. considering a subset of cells for estimation ' 
'intersecting but not just touching the stratum and considering the desired list of '
'variables.';

/* tests
-- test NULL for _estimation_period argument
SELECT * FROM @extschema@.fn_api_find_1pgroups4regtotal(NULL, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[1,2,3])

-- test NULL for _estimation_cell argument
SELECT * FROM @extschema@.fn_api_find_1pgroups4regtotal(1, NULL, ARRAY[1,2,3])

-- test NULL for _variables argument
SELECT * FROM @extschema@.fn_api_find_1pgroups4regtotal(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], NULL)

-- test for NULL as an element of _estimation_cell argument
SELECT * FROM @extschema@.fn_api_find_1pgroups4regtotal(1, ARRAY[44,45,46,47,NULL,49,50,51,52,53,56,57,58,62], ARRAY[1,2,3])
SELECT * FROM @extschema@.fn_api_find_1pgroups4regtotal(1, ARRAY[NULL], ARRAY[1,2,3])
SELECT * FROM @extschema@.fn_api_find_1pgroups4regtotal(1, ARRAY[NULL]::int[], ARRAY[1,2,3])

-- test for NULL as an element of _variables argument
SELECT * FROM @extschema@.fn_api_find_1pgroups4regtotal(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[NULL,2,NULL])
SELECT * FROM @extschema@.fn_api_find_1pgroups4regtotal(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[NULL])
SELECT * FROM @extschema@.fn_api_find_1pgroups4regtotal(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[NULL]::int[])

-- test if estimation cells belong to one estimation cell collection (adding 1 to the valid array _estimation_cells, 1 
-- belongs to another collection but the same stratum
SELECT * FROM @extschema@.fn_api_find_1pgroups4regtotal(1, ARRAY[1,44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[1,2,3]);

-- tests on valid input
-- cells of one stratum three variables, complete group
SELECT * FROM @extschema@.fn_api_find_1pgroups4regtotal(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[1,2,3])

-- cells of one stratum, one variable without configuration added to three with configuration making the group incomplete
SELECT * FROM @extschema@.fn_api_find_1pgroups4regtotal(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[1,2,3,-1])

-- cells of one stratum, one variable without configuration, no group given (NULL)
SELECT * FROM @extschema@.fn_api_find_1pgroups4regtotal(1, ARRAY[44,45,46,47,48,49,50,51,52,53,56,57,58,62], ARRAY[-1])

*/

-- </function>