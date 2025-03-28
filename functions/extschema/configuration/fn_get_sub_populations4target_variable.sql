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
