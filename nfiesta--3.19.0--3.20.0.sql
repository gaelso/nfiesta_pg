-- Copyright 2017, 2025 ÚHÚL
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

DROP FUNCTION IF EXISTS nfiesta.fn_get_sub_populations4target_variable(integer, integer);
DROP FUNCTION IF EXISTS nfiesta.fn_get_num_denom_variables(integer[], integer[]);
DROP FUNCTION IF EXISTS nfiesta.fn_get_attribute_categories4target_variable(integer, integer, integer, integer, integer, integer);


-- <function name="fn_get_sub_populations4target_variable" schema="nfiesta" src="functions/extschema/configuration/fn_get_sub_populations4target_variable.sql">
--
-- Copyright 2017, 2025 ÚHÚL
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

-- Function: nfiesta.fn_get_sub_populations4target_variable(integer, integer, boolean)
--DROP FUNCTION nfiesta.fn_get_sub_populations4target_variable(integer, integer, boolean);
CREATE OR REPLACE FUNCTION nfiesta.fn_get_sub_populations4target_variable(
		_target_variable integer, 
		_numerator_sub_population integer DEFAULT NULL::int,
		_sub_population_subset boolean default TRUE)
RETURNS TABLE (
	id integer,
	label varchar,
	description text, 
	label_en varchar,
	description_en text
)
AS
$function$
BEGIN

IF _target_variable IS NULL THEN
	RAISE WARNING 'Target variable is NULL.';
	RETURN QUERY SELECT NULL::int, NULL::varchar, NULL::text, NULL::varchar, NULL::text;
END IF;

IF _target_variable IS NOT NULL 
THEN
	IF NOT EXISTS (SELECT * FROM nfiesta.c_target_variable AS t1 WHERE t1.id = _target_variable)
	THEN
		RAISE EXCEPTION 'Specified target_variable (%) does not exist in table c_target_variable!', _target_variable;
	END IF;
END IF;

IF _numerator_sub_population IS NOT NULL AND _numerator_sub_population != 0
THEN
	IF NOT EXISTS (SELECT * FROM nfiesta.c_sub_population AS t1 WHERE t1.id = _numerator_sub_population)
	THEN RAISE EXCEPTION 'Given sub population (%) does not exist in table c_sub_population!', _numerator_sub_population;
	END IF;
END IF;

IF _sub_population_subset IS FALSE
THEN
	_numerator_sub_population = NULL;
END IF;

RETURN QUERY EXECUTE
	'WITH RECURSIVE w_variables (target_variable, variable_superior, variable) AS (
			SELECT
				t1.target_variable,
				variable_superior,
				variable
			FROM nfiesta.t_variable AS t1
			LEFT JOIN nfiesta.t_variable_hierarchy AS t2
			ON t1.id = t2.variable
			LEFT JOIN nfiesta.c_sub_population_category AS t3
			ON t1.sub_population_category = t3.id
			WHERE 	t1.target_variable = $1 AND 		-- first used as a nominator and second as denominator
				-- this condition is applied when the target variable is selected as a denominator
				-- and the user defined an sub_population for nominator
				-- the principle is to find a common sorting for both variables (nom and denom)
				CASE 	WHEN $2 IS NOT NULL AND $2 != 0 THEN t3.sub_population = $2 
					WHEN $2 = 0 THEN t1.sub_population_category IS NULL 
				ELSE true 
				END
			UNION ALL
			SELECT
				t1.target_variable,
				t2.variable_superior,
				t2.variable
			FROM w_variables AS t1
			LEFT JOIN nfiesta.t_variable_hierarchy AS t2
			ON t1.variable_superior = t2.variable
			WHERE t2.variable IS NOT NULL
		)
		, w_attr_types AS (
			SELECT
				t1.target_variable,
				t1.variable_superior, t1.variable, 
				t3.sub_population AS sub_population_sup, t5.sub_population, 
				t3.id AS id_cat_sup, t3.label AS category_sup,
				t5.id AS id_cat, t5.label AS category
			FROM w_variables AS t1
			LEFT JOIN
				nfiesta.t_variable AS t2
			ON 
				t1.variable_superior = t2.id
			LEFT JOIN
				nfiesta.c_sub_population_category AS t3
			ON t2.sub_population_category = t3.id
			LEFT JOIN
				nfiesta.t_variable AS t4
			ON 
				t1.variable = t4.id
			LEFT JOIN
				nfiesta.c_sub_population_category AS t5
			ON t4.sub_population_category = t5.id
		),
		w_union AS (
			SELECT	target_variable, variable_superior AS variable,  sub_population_sup AS sub_population
			FROM	w_attr_types
			UNION ALL
			SELECT	target_variable, variable,  sub_population
			FROM	w_attr_types
		)
		,w_distinct AS (
			SELECT DISTINCT target_variable, sub_population
			FROM w_union
		)
		,w_final AS (
			SELECT 
				coalesce(t2.id, t3.id) AS id,
				coalesce(t2.label, t3.label) AS label,
				coalesce(t2.description, t3.description) AS description,
				coalesce(t2.label_en, t3.label_en) AS label_en,
				coalesce(t2.description_en, t3.description_en) AS description_en
			FROM w_distinct AS t1
			LEFT JOIN nfiesta.c_sub_population AS t2
			ON t1.sub_population = t2.id
			LEFT JOIN
				(SELECT
					0 AS id,
					''bez rozlišení'' AS label, 
					''Bez rozlišení.'' AS description,
					''altogether'' AS label_en,
					''Altogether.'' AS description_en
				) AS t3
			ON coalesce(t1.sub_population,0) = t3.id
		)
		SELECT id, label, description, label_en, description_en 
		FROM w_final
		ORDER BY id
		'
		USING _target_variable, _numerator_sub_population;
END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_get_sub_populations4target_variable(integer,integer,boolean) IS 
'Function returns table with sub populations constrained by the availability for a given target variable and optionally '
'by a given sub population of numerator if the target variable comes in the meaning of the denominator. '
'If the parameter _sub_population_subset is FALSE, then the full list of sub populations is returned as if it was called with _sub_population NULL.';

/*
-- testing false inputs
-- non-existing target variable
SELECT * FROM nfiesta.fn_get_sub_populations4target_variable(500);

-- non-existing sub population
SELECT * FROM nfiesta.fn_get_sub_populations4target_variable(1,500);

-- testing valid inputs
-- passing NULL for target variable
SELECT * FROM nfiesta.fn_get_sub_populations4target_variable(NULL);

-- target variable 1
SELECT * FROM nfiesta.fn_get_sub_populations4target_variable(1);

-- target variable 1, numerator sub population 1
SELECT * FROM nfiesta.fn_get_sub_populations4target_variable(1,1);

-- target variable 1, numerator sub population 1, _sub_population_subset FALSE
SELECT * FROM nfiesta.fn_get_sub_populations4target_variable(1,1,FALSE);
*/

-- </function>

-- <function name="fn_get_num_denom_variables" schema="nfiesta" src="functions/extschema/configuration/fn_get_num_denom_variables.sql">
--
-- Copyright 2017, 2025 ÚHÚL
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

-- Function: nfiesta.fn_get_num_denom_variables(integer[], integer[], boolean)
--DROP FUNCTION nfiesta.fn_get_num_denom_variables(integer[], integer[], boolean);
CREATE OR REPLACE FUNCTION nfiesta.fn_get_num_denom_variables(
		_num_var integer[], _denom_var integer[] DEFAULT NULL::int[], _sub_population_subset boolean DEFAULT TRUE)
RETURNS TABLE (
variable_numerator 	integer,
variable_denominator 	integer
)
AS
$function$
DECLARE
	_category_matching 	text;

BEGIN
	IF _num_var IS NULL
	THEN
		RAISE EXCEPTION 'Given array of numerator variables is NULL!';
	END IF;

	IF (SELECT count(*) FROM nfiesta.t_variable WHERE array[id] <@ _num_var) != array_length(_num_var,1)
	THEN
		RAISE EXCEPTION 'Not all of numerator variables are present in table t_variable.';
	END IF;

	IF (SELECT count(*) FROM nfiesta.t_variable WHERE array[id] <@ _denom_var) != array_length(_denom_var,1)
	THEN
		RAISE EXCEPTION 'Not all of denominator variables are present in table t_variable.';
	END IF;

	IF _sub_population_subset IS TRUE
	THEN

		IF array_length(_num_var,1) < array_length(_denom_var,1)
		THEN
			RAISE EXCEPTION 'Given array of denominator variables must be shorter (or equal) then given array of numerator variables.';
		END IF;

		_category_matching := ', w_final_exact_match AS (
		-- this is the exact pair, where categories from numerator
		-- are the same as categories from denominator (both ad and sp)
			SELECT 	t1.variable_num, t2.variable_denom, 
				--t1.adc_label, t2.adc_label, 
				--t1.spc_label, t2.spc_label
				t1.area_domain_category, t2.area_domain_category,
				t1.sub_population_category, t2.sub_population_category,
				array_length(t1.area_domain_category,1) AS num_ad_dim,
				array_length(t2.area_domain_category,1) AS denom_ad_dim,
				array_length(t1.sub_population_category,1) AS num_sp_dim,
				array_length(t2.sub_population_category,1) AS denom_sp_dim
			FROM
				w_numerator AS t1
			INNER JOIN
				w_denominator AS t2
			ON
				coalesce(t1.area_domain_category,array[0]) = 
				coalesce(t2.area_domain_category,array[0]) AND
				coalesce(t1.sub_population_category,array[0]) = 
				coalesce(t2.sub_population_category,array[0])
		), w_final_rest_match AS (
		-- the rest, where the categories from denominator are the subset of the
		-- categories from numerator - valid for both ad and sp
			SELECT 	t1.variable_num, t2.variable_denom, 
				--t1.adc_label, t2.adc_label, 
				--t1.spc_label, t2.spc_label
				t1.area_domain_category, t2.area_domain_category,
				t1.sub_population_category, t2.sub_population_category,
				array_length(t1.area_domain_category,1) AS num_ad_dim,
				array_length(t2.area_domain_category,1) AS denom_ad_dim,
				array_length(t1.sub_population_category,1) AS num_sp_dim,
				array_length(t2.sub_population_category,1) AS denom_sp_dim
			FROM
				w_numerator AS t1
			INNER JOIN
				w_denominator AS t2
			ON
				(coalesce(t1.sub_population_category,array[0]) = coalesce(t2.sub_population_category,array[0]) AND 
				(t1.area_domain_category @> t2.area_domain_category OR
				(t1.area_domain_category IS NOT NULL AND t2.area_domain_category IS NULL))
				) OR
				(coalesce(t1.area_domain_category,array[0]) = coalesce(t2.area_domain_category,array[0]) AND 
				(t1.sub_population_category @> t2.sub_population_category OR
				(t1.sub_population_category IS NOT NULL AND t2.sub_population_category IS NULL))
				)
			WHERE t1.variable_num NOT IN (SELECT variable_num FROM w_final_exact_match)
		), w_final AS (
			SELECT 	*, 
				(coalesce(num_ad_dim,0) - coalesce(denom_ad_dim,0)) AS ad_diff,
				(coalesce(num_sp_dim,0) - coalesce(denom_sp_dim,0)) AS sp_diff
			FROM w_final_exact_match
			UNION ALL
			SELECT 	*,
				(coalesce(num_ad_dim,0) - coalesce(denom_ad_dim,0)) AS ad_diff,
				(coalesce(num_sp_dim,0) - coalesce(denom_sp_dim,0)) AS sp_diff
			FROM w_final_rest_match
		), w_topfinal AS (
			SELECT	*, 
				min(ad_diff) OVER (PARTITION BY variable_num) AS min_ad_diff,
				min(sp_diff) OVER (PARTITION BY variable_num) AS min_sp_diff
			FROM w_final
		)
		SELECT variable_num, variable_denom FROM w_topfinal 
		WHERE 
			(ad_diff = min_ad_diff OR ad_diff IS NULL) AND
			(sp_diff = min_sp_diff OR sp_diff IS NULL)
		ORDER BY variable_num';
	
	ELSE
		_category_matching := ', w_final_rest_match AS (
		-- for ad the categories from denominator are the subset of the categories from numerator
		-- for sp there is join between nominator and denominator categories, that have something in common, 
		-- and cross join between the rest
			SELECT 	t1.variable_num, t2.variable_denom, 
				--t1.adc_label, t2.adc_label, 
				--t1.spc_label, t2.spc_label
				t1.area_domain_category, t2.area_domain_category,
				t1.sub_population_category, t2.sub_population_category,
				t1.sub_population, t2.sub_population,
				array_length(t1.area_domain_category,1) AS num_ad_dim,
				array_length(t2.area_domain_category,1) AS denom_ad_dim,
				array_length(t1.sub_population_category,1) AS num_sp_dim,
				array_length(t2.sub_population_category,1) AS denom_sp_dim
			FROM
				w_numerator AS t1
			INNER JOIN
				w_denominator AS t2
			ON
				(coalesce(t1.sub_population_category,array[0]) = coalesce(t2.sub_population_category,array[0]) AND 
				(t1.area_domain_category @> t2.area_domain_category OR
				(t1.area_domain_category IS NOT NULL AND t2.area_domain_category IS NULL))
				) OR
				(coalesce(t1.area_domain_category,array[0]) = coalesce(t2.area_domain_category,array[0]) AND 

				CASE WHEN coalesce(t1.sub_population,array[0]) && coalesce(t2.sub_population,array[0])
				THEN
					(coalesce(t1.sub_population_category,array[0]) && coalesce(t2.sub_population_category,array[0]))
				ELSE
					(coalesce(t1.sub_population_category,array[0]) != coalesce(t2.sub_population_category,array[0]))
				END
				)
			)
			SELECT variable_num, variable_denom 
			FROM w_final_rest_match
			ORDER BY variable_num';
	
	END IF;

	IF _denom_var IS NULL
	THEN
		RETURN QUERY EXECUTE
		'SELECT t1.variable_num, NULL::integer AS variable_denom
		FROM unnest($1) AS t1(variable_num)'
		USING _num_var;
	ELSE
		RETURN QUERY EXECUTE
		'
		WITH w_numerator AS (
			SELECT 
				t1.id AS variable_num, 
				--t3.id AS adc, 
				--t3.label AS adc_label, 
				array_agg(DISTINCT coalesce(t5.atomic_category,t3.id) 
					ORDER BY coalesce(t5.atomic_category,t3.id)) FILTER
					(WHERE coalesce(t5.atomic_category,t3.id) IS NOT NULL) AS area_domain_category, 
				array_agg(DISTINCT coalesce(t9.atomic_category,t7.id) 
					ORDER BY coalesce(t9.atomic_category, t7.id)) FILTER
					(WHERE coalesce(t9.atomic_category,t7.id) IS NOT NULL) AS sub_population_category,
				array_agg(DISTINCT coalesce(t10.sub_population,t7.sub_population) 
					ORDER BY coalesce(t10.sub_population, t7.sub_population)) FILTER
					(WHERE coalesce(t10.sub_population,t7.sub_population) IS NOT NULL) AS sub_population
			FROM	nfiesta.t_variable AS t1
			INNER JOIN
				unnest($1) AS t2(var_num)
			ON t1.id = t2.var_num
			LEFT JOIN nfiesta.c_area_domain_category AS t3
			ON t1.area_domain_category = t3.id
			LEFT JOIN nfiesta.c_area_domain AS t4
			ON t3.area_domain = t4.id
			LEFT JOIN nfiesta.cm_area_domain_category AS t5
			ON t3.id = t5.area_domain_category
			LEFT JOIN nfiesta.c_area_domain_category AS t6
			ON t5.atomic_category = t6.id
			LEFT JOIN nfiesta.c_sub_population_category AS t7
			ON t1.sub_population_category = t7.id
			LEFT JOIN nfiesta.c_sub_population AS t8
			ON t7.sub_population = t8.id
			LEFT JOIN nfiesta.cm_sub_population_category AS t9
			ON t7.id = t9.sub_population_category
			LEFT JOIN nfiesta.c_sub_population_category AS t10
			ON t9.atomic_category = t10.id
			GROUP BY t1.id
		)
		--denominator
		, w_denominator AS (
			SELECT 
				t1.id AS variable_denom, 
				array_agg(DISTINCT coalesce(t5.atomic_category,t3.id) 
					ORDER BY coalesce(t5.atomic_category,t3.id)) FILTER
					(WHERE coalesce(t5.atomic_category,t3.id) IS NOT NULL) AS area_domain_category, 
				array_agg(DISTINCT coalesce(t9.atomic_category,t7.id) 
					ORDER BY coalesce(t9.atomic_category, t7.id)) FILTER
					(WHERE coalesce(t9.atomic_category,t7.id) IS NOT NULL) AS sub_population_category,
				array_agg(DISTINCT coalesce(t10.sub_population,t7.sub_population) 
					ORDER BY coalesce(t10.sub_population, t7.sub_population)) FILTER
					(WHERE coalesce(t10.sub_population,t7.sub_population) IS NOT NULL) AS sub_population
			FROM	nfiesta.t_variable AS t1
			INNER JOIN
				unnest($2) AS t2(var_denom)
			ON t1.id = t2.var_denom
			LEFT JOIN nfiesta.c_area_domain_category AS t3
			ON t1.area_domain_category = t3.id
			LEFT JOIN nfiesta.c_area_domain AS t4
			ON t3.area_domain = t4.id
			LEFT JOIN nfiesta.cm_area_domain_category AS t5
			ON t3.id = t5.area_domain_category
			LEFT JOIN nfiesta.c_area_domain_category AS t6
			ON t5.atomic_category = t6.id
			LEFT JOIN nfiesta.c_sub_population_category AS t7
			ON t1.sub_population_category = t7.id
			LEFT JOIN nfiesta.c_sub_population AS t8
			ON t7.sub_population = t8.id
			LEFT JOIN nfiesta.cm_sub_population_category AS t9
			ON t7.id = t9.sub_population_category
			LEFT JOIN nfiesta.c_sub_population_category AS t10
			ON t9.atomic_category = t10.id
			GROUP BY t1.id
		)'|| _category_matching 
		USING _num_var, _denom_var;
	END IF;
END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_get_num_denom_variables(integer[],integer[], boolean) IS 
'Function returns table with assigned denominator variables to numerator variables.';

/*
-- testing false inputs
-- non-existing numerator target variable
SELECT * FROM nfiesta.fn_get_num_denom_variables(ARRAY[1000]);

-- non-existing denominator target variable
SELECT * FROM nfiesta.fn_get_num_denom_variables(ARRAY[1],ARRAY[1000]);

-- testing valid inputs
-- passing NULL for numerator target variable
SELECT * FROM nfiesta.fn_get_num_denom_variables(ARRAY[NULL]);

-- numerator target variable 1
SELECT * FROM nfiesta.fn_get_num_denom_variables(ARRAY[1]);

-- numerator target variable 1, denominator target variable 1
SELECT * FROM nfiesta.fn_get_num_denom_variables(ARRAY[1],ARRAY[1]);

-- numerator target variable 1, denominator target variable 1, _sub_population_subset FALSE
SELECT * FROM nfiesta.fn_get_num_denom_variables(ARRAY[1],ARRAY[1],FALSE);
*/

-- </function>

-- <function name="fn_get_attribute_categories4target_variable" schema="nfiesta" src="functions/extschema/configuration/fn_get_attribute_categories4target_variable.sql">
--
-- Copyright 2017, 2025 ÚHÚL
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

-- Function: nfiesta.fn_get_attribute_categories4target_variable(integer, integer, integer, integer, integer, integer, boolean)
--DROP FUNCTION nfiesta.fn_get_attribute_categories4target_variable(integer, integer, integer, integer, integer, integer, boolean);
CREATE OR REPLACE FUNCTION nfiesta.fn_get_attribute_categories4target_variable(
	_numerator_target_variable integer,
	_numerator_area_domain integer DEFAULT NULL::int,
	_numerator_sub_population integer DEFAULT NULL::int,
	_denominator_target_variable integer DEFAULT NULL::int,
	_denominator_area_domain integer DEFAULT NULL::int,
	_denominator_sub_population integer DEFAULT NULL::int,
	_sub_population_subset boolean DEFAULT TRUE)
RETURNS TABLE (
	nominator_variable integer,
	denominator_variable integer, 
	label varchar,
	description text,
	label_en varchar, 
	description_en text
)
AS
$function$
BEGIN
IF _numerator_target_variable IS NULL THEN
	RAISE EXCEPTION 'Target variable for numerator is NULL!';
END IF;

IF NOT EXISTS (SELECT id FROM nfiesta.c_target_variable WHERE id = _numerator_target_variable)
THEN
	RAISE EXCEPTION 'Specified numerator target variable (%) does not exist in table c_target_variable!', _numerator_target_variable;
END IF;

IF _numerator_area_domain IS NOT NULL AND _numerator_area_domain != 0
THEN
	IF NOT EXISTS (SELECT * FROM nfiesta.c_area_domain WHERE id = _numerator_area_domain)
	THEN RAISE EXCEPTION 'Given numerator area domain (%) does not exist in table c_area_domain!', _numerator_area_domain;
	END IF;
END IF;

IF _numerator_sub_population IS NOT NULL AND _numerator_sub_population != 0
THEN
	IF NOT EXISTS (SELECT * FROM nfiesta.c_sub_population WHERE id = _numerator_sub_population)
	THEN RAISE EXCEPTION 'Given numerator sub population (%) does not exist in table c_sub_population!', _numerator_sub_population;
	END IF;
END IF;

IF _denominator_target_variable IS NOT NULL
THEN
	IF NOT EXISTS (SELECT * FROM nfiesta.c_target_variable WHERE id = _denominator_target_variable)
	THEN RAISE EXCEPTION 'Given denominator target variable (%) does not exist in table c_target_variable!', _denominator_targer_variable;
	END IF;
END IF;

IF _denominator_area_domain IS NOT NULL AND _denominator_area_domain != 0
THEN
	IF NOT EXISTS (SELECT * FROM nfiesta.c_area_domain WHERE id = _denominator_area_domain)
	THEN RAISE EXCEPTION 'Given denominator area domain (%) does not exist in table c_area_domain!', _denominator_area_domain;
	END IF;
END IF;

IF _denominator_sub_population IS NOT NULL AND _denominator_sub_population != 0
THEN
	IF NOT EXISTS (SELECT * FROM nfiesta.c_sub_population WHERE id = _denominator_sub_population)
	THEN RAISE EXCEPTION 'Given denominator sub population (%) does not exist in table c_sub_population!', _denominator_sub_population;
	END IF;
END IF;

RETURN QUERY
	WITH w_ad_num AS(
		SELECT t1.variable, t1.category AS adc, t1.label AS adc_label, t1.description AS adc_description, t1.label_en AS adc_label_en, t1.description_en AS adc_description_en
		FROM nfiesta.fn_get_area_sub_population_categories(_numerator_target_variable,100,_numerator_area_domain) AS t1
	), w_sp_num AS (
		SELECT t1.variable, t1.category AS spc, t1.label AS spc_label, t1.description AS spc_description, t1.label_en AS spc_label_en, t1.description_en AS spc_description_en
		FROM nfiesta.fn_get_area_sub_population_categories(_numerator_target_variable,200,_numerator_sub_population) AS t1
	), w_numerator_variables AS (
		SELECT 	t1.variable AS id,
			t1.adc, adc_label, adc_description, adc_label_en, adc_description_en, 
			t2.spc, spc_label, spc_description, spc_label_en, spc_description_en
		FROM w_ad_num AS t1
		INNER JOIN w_sp_num AS t2
		ON t1.variable = t2.variable
	), w_numerator_variables_agg AS (
		SELECT array_agg(id ORDER BY id) AS num_variables
		FROM w_numerator_variables
	), w_ad_denom AS(
		SELECT t1.variable, t1.category AS adc, t1.label AS adc_label, t1.description AS adc_description, t1.label_en AS adc_label_en, t1.description_en AS adc_description_en
		FROM nfiesta.fn_get_area_sub_population_categories(_denominator_target_variable,100,_denominator_area_domain) AS t1
	), w_sp_denom AS (
		SELECT t1.variable, t1.category AS spc, t1.label AS spc_label, t1.description AS spc_description, t1.label_en AS spc_label_en, t1.description_en AS spc_description_en
		FROM nfiesta.fn_get_area_sub_population_categories(_denominator_target_variable,200,_denominator_sub_population) AS t1
	), w_denominator_variables AS (
		SELECT	t1.variable AS id, 
			t1.adc, adc_label, adc_description, adc_label_en, adc_description_en, 
			t2.spc, spc_label, spc_description, spc_label_en, spc_description_en
		FROM w_ad_denom AS t1
		INNER JOIN w_sp_denom AS t2
		ON t1.variable = t2.variable
	), w_denominator_variables_agg AS (
		SELECT array_agg(id ORDER BY id) AS denom_variables
		FROM w_denominator_variables
	),
	w_num_denom AS (
		SELECT t3.variable_numerator, t3.variable_denominator
		FROM 	w_numerator_variables_agg AS t1,
			w_denominator_variables_agg AS t2,
			nfiesta.fn_get_num_denom_variables(t1.num_variables, t2.denom_variables, _sub_population_subset) AS t3
	), w_final AS (
		SELECT 
			t1.variable_numerator,
			t1.variable_denominator,
			coalesce(nullif(concat_ws(' - ', t2.adc_label, t2.spc_label),''),'bez rozlišení')::varchar AS label_num, 
			CASE WHEN t1.variable_denominator IS NOT NULL THEN
				coalesce(nullif(concat_ws(' - ', t3.adc_label, t3.spc_label),''),'bez rozlišení')::varchar 
			ELSE NULL::varchar
			END AS label_denom,
			coalesce(nullif(concat_ws(' - ', t2.adc_description, t2.spc_description),''),'Bez rozlišení.')::text AS description_num, 
			CASE WHEN t1.variable_denominator IS NOT NULL THEN
				coalesce(nullif(concat_ws(' - ', t3.adc_description, t3.spc_description),''),'Bez rozlišení.')::text
			ELSE NULL::text
			END AS description_denom,
			coalesce(nullif(concat_ws(' - ', t2.adc_label_en, t2.spc_label_en),''),'altogether')::varchar AS label_en_num, 
			CASE WHEN t1.variable_denominator IS NOT NULL THEN
				coalesce(nullif(concat_ws(' - ', t3.adc_label_en, t3.spc_label_en),''),'altogether')::varchar 
			ELSE NULL::varchar
			END AS label_en_denom,
			coalesce(nullif(concat_ws(' - ', t2.adc_description_en, t2.spc_description_en),''),'Altogether.')::text AS description_en_num, 
			CASE WHEN t1.variable_denominator IS NOT NULL THEN
				coalesce(nullif(concat_ws(' - ', t3.adc_description_en, t3.spc_description_en),''),'Altogether.')::text
			ELSE NULL::text
			END AS description_en_denom
		FROM
			w_num_denom AS t1
		INNER JOIN 
			w_numerator_variables AS t2
		ON t1.variable_numerator = t2.id
		LEFT JOIN
			w_denominator_variables AS t3
		ON t1.variable_denominator = t3.id
	) 
	SELECT
		variable_numerator,
		variable_denominator,
		concat_ws(' / ', label_num, label_denom)::varchar AS label, 
		concat_ws(' / ', description_num, description_denom)::text AS description, 
		concat_ws(' / ', label_en_num, label_en_denom)::varchar AS label_en, 
		concat_ws(' / ', description_en_num, description_en_denom)::text AS description_en 
	FROM w_final
	ORDER BY variable_numerator, variable_denominator;

/*		nfiesta.t_variable AS t2
	ON t1.variable_numerator = t2.id
	LEFT JOIN nfiesta.c_area_domain_category AS t3
	ON t2.area_domain_category = t3.id
	LEFT JOIN nfiesta.c_sub_population_category AS t4
	ON t2.sub_population_category = t4.id
	INNER JOIN nfiesta.t_variable AS t5
	ON t1.variable_denominator = t5.id;	
	LEFT JOIN nfiesta.c_area_domain_category AS t6
	ON t5.area_domain_category = t6.id
	LEFT JOIN nfiesta.c_sub_population_category AS t7
	ON t5.sub_population_category = t7.id;
*/

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_get_attribute_categories4target_variable(integer,integer,integer,integer,integer,integer, boolean) IS 
'Function returns table with attribute categories (area domain and sub population categories) for given target variable and area domain/sub population. '
'It also solves the right combination of numerator and denominator categories.';

/*
-- testing false inputs
-- non-existing numerator target variable
SELECT * FROM nfiesta.fn_get_attribute_categories4target_variable(1000);

-- non-existing denominator sub population
SELECT * FROM nfiesta.fn_get_attribute_categories4target_variable(1,NULL,NULL,1,NULL,500,NULL);

-- testing valid inputs
-- passing NULL for numerator target variable
SELECT * FROM nfiesta.fn_get_attribute_categories4target_variable(NULL);

-- target variable 1
SELECT * FROM nfiesta.fn_get_attribute_categories4target_variable(1);

-- target variable 1 for numerator and denominator 
SELECT * FROM nfiesta.fn_get_attribute_categories4target_variable(1,NULL,NULL,1,NULL,NULL);

-- target variable 1 for numerator and denominator, _sub_population_subset FALSE
SELECT * FROM nfiesta.fn_get_attribute_categories4target_variable(1,NULL,NULL,1,NULL,NULL,FALSE);
*/

-- </function>