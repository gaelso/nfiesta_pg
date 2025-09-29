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
--	fn_api_get_subpopulation_categories4target_variable
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS @extschema@.fn_api_get_subpopulation_categories4target_variable(int, int);

	CREATE OR REPLACE FUNCTION @extschema@.fn_api_get_subpopulation_categories4target_variable
	(
		_target_variable_id	int,
		_subpopulation_id 	int
	)
	RETURNS TABLE
	(
		id 						int,
		label_cs 				character varying,
		label_en 				character varying,
		description_cs 			text,
		description_en 			text
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$
		SELECT DISTINCT
			coalesce(category,0)::int						AS id,
			coalesce(label, 'bez rozlišení')::varchar     	AS label_cs,
			coalesce(label_en, 'altogether')::varchar       AS label_en,
			coalesce(description, 'Bez rozlišení.')::text   AS description_cs,
			coalesce(description_en, 'Altogether.')::text	AS description_en
		FROM
			@extschema@.fn_get_area_sub_population_categories(_target_variable_id, 200, _subpopulation_id)
		ORDER BY
			coalesce(category,0)::int;
	$function$;

	COMMENT ON FUNCTION @extschema@.fn_api_get_subpopulation_categories4target_variable(int,int)
	IS 'Function returns a list of subpopulation categories for target variable.';

/*

	-- Kategorie subpopulace (null - 'bez rozlišení') pro cílovou proměnnou (2 - 'zásoba dříví [m3 s k.]')

		SELECT * FROM nfiesta.fn_api_get_subpopulation_categories4target_variable(2, null);


	-- Kategorie subpopulace (1 - 'species (26 groups)') pro cílovou proměnnou (2 - 'zásoba dříví [m3 s k.]')

		SELECT * FROM nfiesta.fn_api_get_subpopulation_categories4target_variable(2, 1);

	*/