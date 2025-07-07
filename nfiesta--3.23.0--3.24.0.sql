-- <function function_name="fn_api_get_topic" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_topic.sql">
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
--	fn_api_get_topic
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS @extschema@.fn_api_get_topic(int[], bool, int[]);

	CREATE OR REPLACE FUNCTION @extschema@.fn_api_get_topic
	(
		_id 					int[] default null,
		_is_empty				bool  default null,
		_target_variable_ids 	int[] default null
	)
	RETURNS TABLE
	(
		id 						int,
		label_cs 				character varying(120),
		label_en 				character varying(120),
		description_cs 			text,
		description_en 			text,
		target_variable_ids		int[]
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

		WITH cte_topic AS
		(
			SELECT
				a.id								AS id,
				a.label     						AS label_cs,
				a.label_en							AS label_en,
				a.description						AS description_cs,
				a.description_en 					AS description_en,
				(
					SELECT
						array_agg(DISTINCT b.target_variable ORDER BY b.target_variable)
					FROM
						@extschema@.cm_tvariable2topic	AS b
				 	WHERE
				 		(a.id = b.topic)
				) AS target_variable_ids,
				(
					SELECT
						array_agg(DISTINCT b.target_variable ORDER BY b.target_variable)
					FROM
						@extschema@.cm_tvariable2topic	AS b
				 	WHERE
				 		(a.id = b.topic) AND
				        ((_target_variable_ids IS NULL) OR (b.target_variable = ANY(_target_variable_ids)))
				) AS selected_target_variable_ids
			FROM
				@extschema@.c_topic 					AS a
			WHERE
				(_id IS NULL) OR (a.id = ANY(_id))
		)

		SELECT
			a.id,
			a.label_cs,
			a.label_en,
			a.description_cs,
			a.description_en,
			a.target_variable_ids
		FROM
			cte_topic AS a
		WHERE
			(_is_empty IS NULL) OR
			((_is_empty) AND (a.selected_target_variable_ids IS NULL)) OR
			((NOT _is_empty) AND (a.selected_target_variable_ids IS NOT NULL))
		ORDER BY
			a.id;

	$function$;

	COMMENT ON FUNCTION @extschema@.fn_api_get_topic(int[], bool, int[])
	IS 'Function returns a list of topics.';

	/*

	-- Všechny tématické okruhy:

		SELECT * FROM nfiesta.fn_api_get_topic();


	-- Vybrané tématické okruhy:

		SELECT * FROM nfiesta.fn_api_get_topic(array[1,2,3]);


	-- Prázdné tématické okruhy:

		SELECT * FROM nfiesta.fn_api_get_topic(null, true);


	-- Tématické okruhy obsahující nějaké cílové proměnné:

		SELECT * FROM nfiesta.fn_api_get_topic(null, false);


	-- Prázdné tématické okruhy + tématické okruhy neobsahující vybrané cílové proměnné:

		SELECT * FROM nfiesta.fn_api_get_topic(null, true, array[2,7]);


	-- Tématické okruhy obsahující vybrané cílové proměnné:

		SELECT * FROM nfiesta.fn_api_get_topic(null, false, array[2,7]);

	*/
-- </function>

-- <function function_name="fn_api_get_json_indicator" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_json_indicator.sql">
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
--	fn_api_get_json_indicator
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS @extschema@.fn_api_get_json_indicator(int, int[], bool, int[], char(2));

	CREATE OR REPLACE FUNCTION @extschema@.fn_api_get_json_indicator
	(
		_topic_id 				int 	default null,
		_target_variable_ids 	int[] 	default null,
		_etl					bool 	default false,
		_etl_id 				int[] 	default null,
		_national_language 		char(2) default 'cs'
	)
	RETURNS TABLE
	(
		label_cs 				text,
		label_en 				text,
		description_cs 			text,
		description_en 			text,
		target_variable_ids 	int[]
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

		WITH cte_target_variable_for_topic AS
		(
			SELECT DISTINCT
				a.target_variable 				AS target_variable_id
			FROM
				@extschema@.cm_tvariable2topic		AS a
			WHERE ((_topic_id IS NULL) OR (_topic_id = a.topic))
		)

		,cte_source AS
		(
			SELECT
				a.id,
				a.metadata
			FROM
				@extschema@.c_target_variable AS a
			WHERE
				NOT _etl

			UNION ALL
			SELECT
				b.id,
				b.metadata
			FROM
				@extschema@.fn_etl_get_target_variable(_national_language::varchar, _etl_id) AS b
			WHERE
				_etl
		)

		,cte_indicator AS
		(
			SELECT
				a.id														AS id,
				coalesce(a.metadata#>>'{cs,indicator,label}','NULL')		AS label_cs,
				coalesce(a.metadata#>>'{en,indicator,label}','NULL')		AS label_en,
				coalesce(a.metadata#>>'{cs,indicator,description}','NULL')	AS description_cs,
				coalesce(a.metadata#>>'{en,indicator,description}','NULL')	AS description_en
			FROM
				cte_source													AS a
			WHERE
				((_topic_id IS NULL) OR (a.id IN (SELECT b.target_variable_id FROM cte_target_variable_for_topic AS b)))

		)

		SELECT
			a.label_cs,
			a.label_en,
			a.description_cs,
			a.description_en,
			array_agg(DISTINCT a.id ORDER BY a.id) AS target_variable_ids
		FROM
			cte_indicator	AS a
		GROUP BY
			a.label_cs, a.label_en, a.description_cs, a.description_en
		HAVING
			((_target_variable_ids IS NULL) OR (array_agg(a.id) && _target_variable_ids))
		ORDER BY
			a.label_cs='NULL',
			a.label_cs;

	$function$;

	COMMENT ON FUNCTION @extschema@.fn_api_get_json_indicator(int, int[], bool, int[], char(2))
	IS 'Function returns a list of idicators from json metadata file for selected topic.';

	/*

	-- Všechny indikátory:

		SELECT * FROM nfiesta.fn_api_get_json_indicator();

	-- Indikátory pro zvolený tématický okruh (lesní zdroje):

		SELECT * FROM nfiesta.fn_api_get_json_indicator(1);

	-- Indikátory pro zvolený tématický okruh (lesní zdroje) (tv-20 je v okruhu 4)
	-- a skupinu cílových proměnných:

		SELECT * FROM nfiesta.fn_api_get_json_indicator(null, array[1,2,20]);

		SELECT * FROM nfiesta.fn_api_get_json_indicator(1, array[1,2,20]);


	-- Indikátory pro zvolený tématický okruh (lesní zdroje),
	-- zdroj ETL funkce:

		SELECT * FROM nfiesta.fn_api_get_json_indicator(1, null, true);

	*/
-- </function>

-- <function function_name="fn_api_get_json_state_or_change" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_json_state_or_change.sql">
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
--	fn_api_get_json_state_or_change
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS @extschema@.fn_api_get_json_state_or_change(int, text, int[], bool, int[], char(2));

	CREATE OR REPLACE FUNCTION @extschema@.fn_api_get_json_state_or_change
	(
		_topic_id 				int 	default null,
		_indicator_en 			text 	default null,
		_target_variable_ids 	int[] 	default null,
		_etl					bool 	default false,
		_etl_id 				int[] 	default null,
		_national_language 		char(2) default 'cs'
	)
	RETURNS TABLE
	(
		label_cs 				text,
		label_en 				text,
		description_cs 			text,
		description_en 			text,
		target_variable_ids 	int[]
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

		WITH cte_target_variable_for_topic AS
		(
			SELECT DISTINCT
				a.target_variable 				AS target_variable_id
			FROM
				@extschema@.cm_tvariable2topic		AS a
			WHERE ((_topic_id IS NULL) OR (_topic_id = a.topic))
		)

		,cte_source AS
		(
			SELECT
				a.id,
				a.metadata
			FROM
				@extschema@.c_target_variable AS a
			WHERE
				NOT _etl

			UNION ALL
			SELECT
				b.id,
				b.metadata
			FROM
				@extschema@.fn_etl_get_target_variable(_national_language::varchar, _etl_id) AS b
			WHERE
				_etl
		)

		,cte_state_or_change AS
		(
			SELECT
				a.id																AS id,
				coalesce(a.metadata#>>'{cs,state or change,label}','NULL')			AS label_cs,
				coalesce(a.metadata#>>'{en,state or change,label}','NULL')			AS label_en,
				coalesce(a.metadata#>>'{cs,state or change,description}','NULL')	AS description_cs,
				coalesce(a.metadata#>>'{en,state or change,description}','NULL')	AS description_en
			FROM
				cte_source															AS a
			WHERE
				((_topic_id IS NULL) OR (a.id IN (SELECT b.target_variable_id FROM cte_target_variable_for_topic AS b))) AND
				((_indicator_en IS NULL) OR (_indicator_en = a.metadata#>>'{en,indicator,label}'))
		)

		SELECT
			a.label_cs,
			a.label_en,
			a.description_cs,
			a.description_en,
			array_agg(DISTINCT a.id ORDER BY a.id) AS target_variable_ids
		FROM
			cte_state_or_change	AS a
		GROUP BY
			a.label_cs, a.label_en, a.description_cs, a.description_en
		HAVING
			((_target_variable_ids IS NULL) OR (array_agg(a.id) && _target_variable_ids))
		ORDER BY
			a.label_cs='NULL',
			a.label_cs;

	$function$;

	COMMENT ON FUNCTION @extschema@.fn_api_get_json_state_or_change(int, text, int[], bool, int[], char(2))
	IS 'Function returns a list of target variable types from json metadata file for selected topic and indicator.';

	/*

	-- Všechny typy cílové proměnné:

		SELECT * FROM nfiesta.fn_api_get_json_state_or_change();

	-- Typy cílové proměnné pro zvolený tématický okruh (lesní zdroje):

		SELECT * FROM nfiesta.fn_api_get_json_state_or_change(1);

	-- Typy cílové proměnné pro zvolený tématický okruh (lesní zdroje) a indikátor (zásoba dříví):

		SELECT * FROM nfiesta.fn_api_get_json_state_or_change(1, 'growing stock');

		SELECT * FROM nfiesta.fn_api_get_json_state_or_change(1, null, array[1,8]);

	-- Typy cílové proměnné pro zvolený tématický okruh (lesní zdroje),
	-- zdroj ETL funkce:

		SELECT * FROM nfiesta.fn_api_get_json_state_or_change(1, null, null, true);

	*/
-- </function>

-- <function function_name="fn_api_get_json_unit" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_json_unit.sql">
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
--	fn_api_get_json_unit
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS @extschema@.fn_api_get_json_unit(int, text, text, int[], bool, int[], char(2));

	CREATE OR REPLACE FUNCTION @extschema@.fn_api_get_json_unit
	(
		_topic_id 				int 	default null,
		_indicator_en 			text 	default null,
		_state_or_change_en 	text 	default null,
		_target_variable_ids 	int[] 	default null,
		_etl					bool 	default false,
		_etl_id 				int[] 	default null,
		_national_language 		char(2) default 'cs'
	)
	RETURNS TABLE
	(
		label_cs 				text,
		label_en 				text,
		description_cs 			text,
		description_en 			text,
		target_variable_ids 	int[]
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

		WITH cte_target_variable_for_topic AS
		(
			SELECT DISTINCT
				a.target_variable 				AS target_variable_id
			FROM
				@extschema@.cm_tvariable2topic		AS a
			WHERE ((_topic_id IS NULL) OR (_topic_id = a.topic))
		)

		,cte_source AS
		(
			SELECT
				a.id,
				a.metadata
			FROM
				@extschema@.c_target_variable AS a
			WHERE
				NOT _etl

			UNION ALL
			SELECT
				b.id,
				b.metadata
			FROM
				@extschema@.fn_etl_get_target_variable(_national_language::varchar, _etl_id) AS b
			WHERE
				_etl
		)

		,cte_unit AS
		(
			SELECT
				a.id													AS id,
				coalesce(a.metadata#>>'{cs,unit,label}','NULL')			AS label_cs,
				coalesce(a.metadata#>>'{en,unit,label}','NULL')			AS label_en,
				coalesce(a.metadata#>>'{cs,unit,description}','NULL')	AS description_cs,
				coalesce(a.metadata#>>'{en,unit,description}','NULL')	AS description_en
			FROM
				cte_source												AS a
			WHERE
				((_topic_id IS NULL) OR (a.id IN (SELECT b.target_variable_id FROM cte_target_variable_for_topic AS b))) AND
				((_indicator_en IS NULL) OR (_indicator_en = a.metadata#>>'{en,indicator,label}')) AND
				((_state_or_change_en IS NULL) OR (_state_or_change_en = a.metadata#>>'{en,state or change,label}'))
		)

		SELECT
			a.label_cs,
			a.label_en,
			a.description_cs,
			a.description_en,
			array_agg(DISTINCT a.id ORDER BY a.id) AS target_variable_ids
		FROM
			cte_unit AS a
		GROUP BY
			a.label_cs, a.label_en, a.description_cs, a.description_en
		HAVING
			((_target_variable_ids IS NULL) OR (array_agg(a.id) && _target_variable_ids))
		ORDER BY
			a.label_cs='NULL',
			a.label_cs;

	$function$;

	COMMENT ON FUNCTION @extschema@.fn_api_get_json_unit(int, text, text, int[], bool, int[], char(2))
	IS 'Function returns a list of units from json metadata file for selected topic, indicator and target variable type.';

	/*

	-- Všechny jednotky:

		SELECT * FROM nfiesta.fn_api_get_json_unit();

	-- Jednotky pro zvolený tématický okruh (lesní zdroje):

		SELECT * FROM nfiesta.fn_api_get_json_unit(1);

		SELECT * FROM nfiesta.fn_api_get_json_unit(1, null, null, array[1,7]);

	-- Jednotky pro zvolený tématický okruh (lesní zdroje) a indikátor (zásoba dříví):

		SELECT * FROM nfiesta.fn_api_get_json_unit(1, 'growing stock');

	-- Jednotky pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví) a typ cílové proměnné (stavová):

		SELECT * FROM nfiesta.fn_api_get_json_unit(1, 'growing stock', 'state variable');

	-- Jednotky pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví) a typ cílové proměnné (změnová):

		SELECT * FROM nfiesta.fn_api_get_json_unit(1, 'growing stock', 'change variable');

	-- Jednotky pro zvolený tématický okruh (lesní zdroje),
	-- zdroj ETL funkce:

		SELECT * FROM nfiesta.fn_api_get_json_unit(1, null, null, null, true);

	*/
-- </function>

-- <function function_name="fn_api_get_json_ratio_unit" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_json_ratio_unit.sql">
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
--	fn_api_get_json_ratio_unit
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS @extschema@.fn_api_get_json_ratio_unit(int);

	CREATE OR REPLACE FUNCTION @extschema@.fn_api_get_json_ratio_unit
	(
		_target_variable_id int
	)
	RETURNS TABLE
	(
		label_cs 				text,
		label_en 				text,
		description_cs 			text,
		description_en 			text,
		target_variable_ids 	int[]
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

		WITH cte_units AS
		(
			SELECT
				a.label_cs 						AS numerator_label_cs,
				a.label_en 						AS numerator_label_en,
				a.description_cs 				AS numerator_description_cs,
				a.description_en				AS numerator_description_en,
				a.target_variable_ids			AS numerator_target_variable_ids,
				b.label_cs 						AS denominator_label_cs,
				b.label_en 						AS denominator_label_en,
				b.description_cs 				AS denominator_description_cs,
				b.description_en				AS denominator_description_en,
				b.target_variable_ids			AS denominator_target_variable_ids
			FROM
				@extschema@.fn_api_get_json_unit(null, null, null, array[_target_variable_id])	AS a,
				@extschema@.fn_api_get_json_unit() 												AS b
			WHERE
				_target_variable_id = ANY(a.target_variable_ids)
		)

		,cte_ratio_units AS
		(
			SELECT

				CASE WHEN(a.numerator_label_cs = a.denominator_label_cs) THEN '%'
				ELSE concat(a.numerator_label_cs, '/', a.denominator_label_cs)
				END AS label_cs,

				CASE WHEN(a.numerator_label_en = a.denominator_label_en) THEN '%'
				ELSE concat(a.numerator_label_en, '/', a.denominator_label_en)
				END AS label_en,

				CASE WHEN(a.numerator_description_cs = a.denominator_description_cs) THEN 'Procento.'
				ELSE concat(a.numerator_description_cs, '/', a.denominator_description_cs)
				END AS description_cs,

				CASE WHEN(a.numerator_description_en = a.denominator_description_en) THEN 'Percent.'
				ELSE concat(a.numerator_description_en, '/', a.denominator_description_en)
				END AS description_en,

				a.denominator_target_variable_ids AS target_variable_ids

			FROM
				cte_units AS a
		)

		,cte_union AS
		(
			-- Jednotka pro úhrn
			SELECT
				a.label_cs,
				a.label_en,
				a.description_cs,
				a.description_en,
				null AS target_variable_ids
			FROM
				@extschema@.fn_api_get_json_unit(null, null, null, array[_target_variable_id]) AS a

			-- Jednotky pro podíl
			UNION SELECT
				b.label_cs,
				b.label_en,
				b.description_cs,
				b.description_en,
				b.target_variable_ids
			FROM
				cte_ratio_units AS b
		)

		SELECT
			a.label_cs,
			a.label_en,
			a.description_cs,
			a.description_en,
			a.target_variable_ids
		FROM
			cte_union AS a
		ORDER BY
			a.label_cs = '%',
			a.label_cs;

	$function$;

	COMMENT ON FUNCTION @extschema@.fn_api_get_json_ratio_unit(int)
	IS 'Function returns a list of ratio units from json metadata file for selected target variable.';

	/*

	-- Podílové jednotky pro cílovou proměnnou zásoba dříví:

		SELECT * FROM nfiesta.fn_api_get_json_ratio_unit(2);

	-- Čitatel:

		SELECT * FROM nfiesta.fn_api_get_json_unit(null, null, null, array[2]);

	-- Jmenovatel:

		SELECT * FROM nfiesta.fn_api_get_json_unit(null, null, null, array[1]);

	*/
-- </function>

-- <function function_name="fn_api_get_json_ldsity_object_category" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_json_ldsity_object_category.sql">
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
--	fn_api_get_json_ldsity_object_category
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS @extschema@.fn_api_get_json_ldsity_object_category(int, text, text, text, int[], bool, bool, int[], char(2));

	CREATE OR REPLACE FUNCTION @extschema@.fn_api_get_json_ldsity_object_category
	(
		_topic_id 				int 	default null,
		_indicator_en 			text 	default null,
		_state_or_change_en 	text 	default null,
		_unit_en 				text 	default null,
		_target_variable_ids 	int[] 	default null,
		_aggregated				bool 	default false,
		_etl					bool 	default false,
		_etl_id 				int[] 	default null,
		_national_language 		char(2) default 'cs'
	)
	RETURNS TABLE
	(
		label_cs 				text,
		label_en 				text,
		description_cs 			text,
		description_en 			text,
		target_variable_ids 	int[]
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

		WITH cte_target_variable_for_topic AS
		(
			SELECT DISTINCT
				a.target_variable 				AS target_variable_id
			FROM
				@extschema@.cm_tvariable2topic		AS a
			WHERE ((_topic_id IS NULL) OR (_topic_id = a.topic))
		)

		,cte_source AS
		(
			SELECT
				a.id,
				a.metadata
			FROM
				@extschema@.c_target_variable AS a
			WHERE
				NOT _etl

			UNION ALL
			SELECT
				b.id,
				b.metadata
			FROM
				@extschema@.fn_etl_get_target_variable(_national_language::varchar, _etl_id) AS b
			WHERE
				_etl
		)

		,cte_ldsity_cs AS
		(
			SELECT
				a.id,
				b.ordinality,
				b.element
			FROM
				cte_source AS a,
				json_array_elements(metadata#>'{cs,local densities}') WITH ORDINALITY AS b(element, ordinality)
			WHERE
				((_topic_id IS NULL) OR (a.id IN (SELECT target_variable_id FROM cte_target_variable_for_topic))) AND
				((_indicator_en IS NULL) OR (_indicator_en = a.metadata#>>'{en,indicator,label}')) AND
				((_state_or_change_en IS NULL) OR (_state_or_change_en = a.metadata#>>'{en,state or change,label}')) AND
				((_unit_en IS NULL) OR (_unit_en = a.metadata#>>'{en,unit,label}'))
		)

		,cte_ldsity_en AS
		(
			SELECT
				a.id,
				b.ordinality,
				b.element
			FROM
				cte_source AS a,
				json_array_elements(metadata#>'{en,local densities}') WITH ORDINALITY AS b(element, ordinality)
			WHERE
				((_topic_id IS NULL) OR (a.id IN (SELECT target_variable_id FROM cte_target_variable_for_topic))) AND
				((_indicator_en IS NULL) OR (_indicator_en = a.metadata#>>'{en,indicator,label}')) AND
				((_state_or_change_en IS NULL) OR (_state_or_change_en = a.metadata#>>'{en,state or change,label}')) AND
				((_unit_en IS NULL) OR (_unit_en = a.metadata#>>'{en,unit,label}'))
		)

		,cte_ldsity_join AS
		(
			SELECT
				coalesce(cs.id, en.id) 										AS id,
				coalesce(cs.element#>>'{object type label}','NULL')			AS label_cs,
				coalesce(en.element#>>'{object type label}','NULL')			AS label_en,
				coalesce(cs.element#>>'{object type description}','NULL')	AS description_cs,
				coalesce(en.element#>>'{object type description}','NULL')	AS description_en
			FROM
				cte_ldsity_cs 					AS cs
			FULL JOIN
				cte_ldsity_en 					AS en
			ON ((cs.id = en.id) AND (cs.ordinality = en.ordinality))
			ORDER BY
				coalesce(cs.id, en.id),
				coalesce(cs.ordinality, en.ordinality)
		)

		,cte_ldsity AS
		(
			SELECT
				a.id											AS id,
				a.label_cs										AS label_cs,
				a.label_en										AS label_en,
				a.description_cs								AS description_cs,
				a.description_en 								AS description_en
			FROM
				cte_ldsity_join 								AS a
			WHERE
				NOT _aggregated

			UNION ALL
			SELECT
				b.id											AS id,
				string_agg(b.label_cs, '+')						AS label_cs,
				string_agg(b.label_en, '+')						AS label_en,
				string_agg(b.description_cs, '+')				AS description_cs,
				string_agg(b.description_en, '+')				AS description_en
			FROM
				cte_ldsity_join									AS b
			WHERE
				_aggregated
			GROUP BY
				b.id
		)

		SELECT
			a.label_cs,
			a.label_en,
			a.description_cs,
			a.description_en,
			array_agg(DISTINCT a.id ORDER BY a.id) AS target_variable_ids
		FROM
			cte_ldsity AS a
		GROUP BY
			a.label_cs, a.label_en, a.description_cs, a.description_en
		HAVING
			((_target_variable_ids IS NULL) OR (array_agg(a.id) && _target_variable_ids))
		ORDER BY
			a.label_cs='NULL',
			a.label_cs;

	$function$;

	COMMENT ON FUNCTION @extschema@.fn_api_get_json_ldsity_object_category(int, text, text, text, int[], bool, bool, int[], char(2))
	IS 'Function returns a list of local density object types from json metadata file for selected topic, indicator, target variable type and unit.';

	/*

	-- Všechny typy objektů lokální hustoty:

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_object_category();

	-- Typy objektů lokální hustoty pro zvolený tématický okruh (lesní zdroje):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_object_category(1);

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_object_category(1, null, null, null, array[1,3,7]);

	-- Agregované typy lokální hustoty pro zvolený tématický okruh (biodiverzita lesů):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_object_category(4, null, null, null, null, true);

	-- Typy objektů lokální hustoty pro zvolený tématický okruh (lesní zdroje) a indikátor (zásoba dříví):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_object_category(1, 'growing stock');

	-- Typy objektů lokální hustoty pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví) a typ cílové proměnné (stavová):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_object_category(1, 'growing stock', 'state variable');

	-- Typy objektů lokální hustoty pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	-- a jednotku (m3 s k.):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_object_category(1, 'growing stock', 'state variable', 'm3 o. b.');

	-- Typy objektů lokální hustoty pro zvolený tématický okruh (lesní zdroje),
	-- zdroj ETL funkce:

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_object_category(1, null, null, null, null, true);

	*/
-- </function>

-- <function function_name="fn_api_get_json_ldsity_object" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_json_ldsity_object.sql">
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
--	fn_api_get_json_ldsity_object
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS @extschema@.fn_api_get_json_ldsity_object(int, text, text, text, int[], bool, bool, int[], char(2));

	CREATE OR REPLACE FUNCTION @extschema@.fn_api_get_json_ldsity_object
	(
		_topic_id 				int 	default null,
		_indicator_en 			text 	default null,
		_state_or_change_en 	text 	default null,
		_unit_en 				text 	default null,
		_target_variable_ids 	int[] 	default null,
		_aggregated				bool 	default false,
		_etl					bool 	default false,
		_etl_id 				int[] 	default null,
		_national_language 		char(2) default 'cs'
	)
	RETURNS TABLE
	(
		label_cs 				text,
		label_en 				text,
		description_cs 			text,
		description_en 			text,
		target_variable_ids 	int[]
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

		WITH cte_target_variable_for_topic AS
		(
			SELECT DISTINCT
				a.target_variable 				AS target_variable_id
			FROM
				@extschema@.cm_tvariable2topic		AS a
			WHERE ((_topic_id IS NULL) OR (_topic_id = a.topic))
		)

		,cte_source AS
		(
			SELECT
				a.id,
				a.metadata
			FROM
				@extschema@.c_target_variable AS a
			WHERE
				NOT _etl

			UNION ALL
			SELECT
				b.id,
				b.metadata
			FROM
				@extschema@.fn_etl_get_target_variable(_national_language::varchar, _etl_id) AS b
			WHERE
				_etl
		)

		,cte_ldsity_cs AS
		(
			SELECT
				a.id,
				b.ordinality,
				b.element
			FROM
				cte_source AS a,
				json_array_elements(metadata#>'{cs,local densities}') WITH ORDINALITY AS b(element, ordinality)
			WHERE
				((_topic_id IS NULL) OR (a.id IN (SELECT target_variable_id FROM cte_target_variable_for_topic))) AND
				((_indicator_en IS NULL) OR (_indicator_en = a.metadata#>>'{en,indicator,label}')) AND
				((_state_or_change_en IS NULL) OR (_state_or_change_en = a.metadata#>>'{en,state or change,label}')) AND
				((_unit_en IS NULL) OR (_unit_en = a.metadata#>>'{en,unit,label}'))
		)

		,cte_ldsity_en AS
		(
			SELECT
				a.id,
				b.ordinality,
				b.element
			FROM
				cte_source AS a,
				json_array_elements(metadata#>'{en,local densities}') WITH ORDINALITY AS b(element, ordinality)
			WHERE
				((_topic_id IS NULL) OR (a.id IN (SELECT target_variable_id FROM cte_target_variable_for_topic))) AND
				((_indicator_en IS NULL) OR (_indicator_en = a.metadata#>>'{en,indicator,label}')) AND
				((_state_or_change_en IS NULL) OR (_state_or_change_en = a.metadata#>>'{en,state or change,label}')) AND
				((_unit_en IS NULL) OR (_unit_en = a.metadata#>>'{en,unit,label}'))
		)

		,cte_ldsity_join AS
		(
			SELECT
				coalesce(cs.id, en.id) 									AS id,
				coalesce(cs.element#>>'{object label}','NULL')			AS label_cs,
				coalesce(en.element#>>'{object label}','NULL')			AS label_en,
				coalesce(cs.element#>>'{object description}','NULL')	AS description_cs,
				coalesce(en.element#>>'{object description}','NULL')	AS description_en
			FROM
				cte_ldsity_cs 					AS cs
			FULL JOIN
				cte_ldsity_en 					AS en
			ON ((cs.id = en.id) AND (cs.ordinality = en.ordinality))
			ORDER BY
				coalesce(cs.id, en.id),
				coalesce(cs.ordinality, en.ordinality)
		)

		,cte_ldsity AS
		(
			SELECT
				a.id											AS id,
				a.label_cs										AS label_cs,
				a.label_en										AS label_en,
				a.description_cs								AS description_cs,
				a.description_en 								AS description_en
			FROM
				cte_ldsity_join 								AS a
			WHERE
				NOT _aggregated

			UNION ALL
			SELECT
				b.id											AS id,
				string_agg(b.label_cs, '+')						AS label_cs,
				string_agg(b.label_en, '+')						AS label_en,
				string_agg(b.description_cs, '+')				AS description_cs,
				string_agg(b.description_en, '+')				AS description_en
			FROM
				cte_ldsity_join									AS b
			WHERE
				_aggregated
			GROUP BY
				b.id
		)

		SELECT
			a.label_cs,
			a.label_en,
			a.description_cs,
			a.description_en,
			array_agg(DISTINCT a.id ORDER BY a.id) AS target_variable_ids
		FROM
			cte_ldsity AS a
		GROUP BY
			a.label_cs, a.label_en, a.description_cs, a.description_en
		HAVING
			((_target_variable_ids IS NULL) OR (array_agg(a.id) && _target_variable_ids))
		ORDER BY
			a.label_cs='NULL',
			a.label_cs;

	$function$;

	COMMENT ON FUNCTION @extschema@.fn_api_get_json_ldsity_object(int, text, text, text, int[], bool, bool, int[], char(2))
	IS 'Function returns a list of local density objects from json metadata file for selected topic, indicator, target variable type and unit.';

	/*

	-- Všechny objekty lokální hustoty:

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_object();

	-- Objekty lokální hustoty pro zvolený tématický okruh (lesní zdroje):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_object(1);

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_object(1, null, null, null, array[1,3,7]);

	-- Agregované objekty lokální hustoty pro zvolený tématický okruh (biodiverzita lesů):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_object(4, null, null, null, null, true);

	-- Objekty lokální hustoty pro zvolený tématický okruh (lesní zdroje) a indikátor (zásoba dříví):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_object(1, 'growing stock');

	-- Objekty lokální hustoty pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví) a typ cílové proměnné (stavová):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_object(1, 'growing stock', 'state variable');

	-- Objekty lokální hustoty pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	-- a jednotku (m3 s k.):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_object(1, 'growing stock', 'state variable', 'm3 o. b.');

	-- Objekty lokální hustoty pro zvolený tématický okruh (lesní zdroje),
	-- zdroj ETL funkce:

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_object(1, null, null, null, null, true);

	*/
-- </function>

-- <function function_name="fn_api_get_json_ldsity" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_json_ldsity.sql">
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
--	fn_api_get_json_ldsity
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS @extschema@.fn_api_get_json_ldsity(int, text, text, text, int[], bool, bool, int[], char(2));

	CREATE OR REPLACE FUNCTION @extschema@.fn_api_get_json_ldsity
	(
		_topic_id 				int 	default null,
		_indicator_en 			text 	default null,
		_state_or_change_en 	text 	default null,
		_unit_en 				text 	default null,
		_target_variable_ids 	int[] 	default null,
		_aggregated				bool 	default false,
		_etl					bool 	default false,
		_etl_id 				int[] 	default null,
		_national_language 		char(2) default 'cs'
	)
	RETURNS TABLE
	(
		label_cs 				text,
		label_en 				text,
		description_cs 			text,
		description_en 			text,
		target_variable_ids 	int[]
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

		WITH cte_target_variable_for_topic AS
		(
			SELECT DISTINCT
				a.target_variable 				AS target_variable_id
			FROM
				@extschema@.cm_tvariable2topic		AS a
			WHERE ((_topic_id IS NULL) OR (_topic_id = a.topic))
		)

		,cte_source AS
		(
			SELECT
				a.id,
				a.metadata
			FROM
				@extschema@.c_target_variable AS a
			WHERE
				NOT _etl

			UNION ALL
			SELECT
				b.id,
				b.metadata
			FROM
				@extschema@.fn_etl_get_target_variable(_national_language::varchar, _etl_id) AS b
			WHERE
				_etl
		)

		,cte_ldsity_cs AS
		(
			SELECT
				a.id,
				b.ordinality,
				b.element
			FROM
				cte_source AS a,
				json_array_elements(metadata#>'{cs,local densities}') WITH ORDINALITY AS b(element, ordinality)
			WHERE
				((_topic_id IS NULL) OR (a.id IN (SELECT target_variable_id FROM cte_target_variable_for_topic))) AND
				((_indicator_en IS NULL) OR (_indicator_en = a.metadata#>>'{en,indicator,label}')) AND
				((_state_or_change_en IS NULL) OR (_state_or_change_en = a.metadata#>>'{en,state or change,label}')) AND
				((_unit_en IS NULL) OR (_unit_en = a.metadata#>>'{en,unit,label}'))
		)

		,cte_ldsity_en AS
		(
			SELECT
				a.id,
				b.ordinality,
				b.element
			FROM
				cte_source AS a,
				json_array_elements(metadata#>'{en,local densities}') WITH ORDINALITY AS b(element, ordinality)
			WHERE
				((_topic_id IS NULL) OR (a.id IN (SELECT target_variable_id FROM cte_target_variable_for_topic))) AND
				((_indicator_en IS NULL) OR (_indicator_en = a.metadata#>>'{en,indicator,label}')) AND
				((_state_or_change_en IS NULL) OR (_state_or_change_en = a.metadata#>>'{en,state or change,label}')) AND
				((_unit_en IS NULL) OR (_unit_en = a.metadata#>>'{en,unit,label}'))
		)

		,cte_ldsity_join AS
		(
			SELECT
				coalesce(cs.id, en.id) 							AS id,
				coalesce(cs.element#>>'{label}','NULL')			AS label_cs,
				coalesce(en.element#>>'{label}','NULL')			AS label_en,
				coalesce(cs.element#>>'{description}','NULL')	AS description_cs,
				coalesce(en.element#>>'{description}','NULL')	AS description_en
			FROM
				cte_ldsity_cs 									AS cs
			FULL JOIN
				cte_ldsity_en 									AS en
			ON ((cs.id = en.id) AND (cs.ordinality = en.ordinality))
			ORDER BY
				coalesce(cs.id, en.id),
				coalesce(cs.ordinality, en.ordinality)
		)

		,cte_ldsity AS
		(
			SELECT
				a.id											AS id,
				a.label_cs										AS label_cs,
				a.label_en										AS label_en,
				a.description_cs								AS description_cs,
				a.description_en 								AS description_en
			FROM
				cte_ldsity_join 								AS a
			WHERE
				NOT _aggregated

			UNION ALL
			SELECT
				b.id											AS id,
				string_agg(b.label_cs, '+')						AS label_cs,
				string_agg(b.label_en, '+')						AS label_en,
				string_agg(b.description_cs, '+')				AS description_cs,
				string_agg(b.description_en, '+')				AS description_en
			FROM
				cte_ldsity_join									AS b
			WHERE
				_aggregated
			GROUP BY
				b.id
		)

		SELECT
			a.label_cs,
			a.label_en,
			a.description_cs,
			a.description_en,
			array_agg(DISTINCT a.id ORDER BY a.id) AS target_variable_ids
		FROM
			cte_ldsity AS a
		GROUP BY
			a.label_cs, a.label_en, a.description_cs, a.description_en
		HAVING
			((_target_variable_ids IS NULL) OR (array_agg(a.id) && _target_variable_ids))
		ORDER BY
			a.label_cs='NULL',
			a.label_cs;

	$function$;

	COMMENT ON FUNCTION @extschema@.fn_api_get_json_ldsity(int, text, text, text, int[], bool, bool, int[], char(2))
	IS 'Function returns a list of local density contibutions from json metadata file for selected topic, indicator, target variable type and unit.';

	/*

	-- Všechny příspěvky lokální hustoty:

		SELECT * FROM nfiesta.fn_api_get_json_ldsity();

	-- Příspěvky lokální hustoty pro zvolený tématický okruh (lesní zdroje):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity(1);

		SELECT * FROM nfiesta.fn_api_get_json_ldsity(1, null, null, null, array[1,3,7]);

	-- Agregované příspěvky lokální hustoty pro zvolený tématický okruh (biodiverzita lesů):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity(4, null, null, null, null, true);

	-- Příspěvky lokální hustoty pro zvolený tématický okruh (lesní zdroje) a indikátor (zásoba dříví):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity(1, 'growing stock');

	-- Příspěvky lokální hustoty pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví) a typ cílové proměnné (stavová):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity(1, 'growing stock', 'state variable');

	-- Příspěvky lokální hustoty pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	-- a jednotku (m3 s k.):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity(1, 'growing stock', 'state variable', 'm3 o. b.');

	-- Příspěvky lokální hustoty pro zvolený tématický okruh (lesní zdroje),
	-- zdroj ETL funkce:

		SELECT * FROM nfiesta.fn_api_get_json_ldsity(1, null, null, null, null, true);

	*/
-- </function>

-- <function function_name="fn_api_get_json_ldsity_version" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_json_ldsity_version.sql">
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
--	fn_api_get_json_ldsity_version
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS @extschema@.fn_api_get_json_ldsity_version(int, text, text, text, text, int[], bool, bool, int[], char(2));

	CREATE OR REPLACE FUNCTION @extschema@.fn_api_get_json_ldsity_version
	(
		_topic_id 				int 	default null,
		_indicator_en 			text 	default null,
		_state_or_change_en 	text 	default null,
		_unit_en 				text 	default null,
		_local_density_en 		text 	default null,
		_target_variable_ids 	int[] 	default null,
		_aggregated				bool 	default false,
		_etl					bool 	default false,
		_etl_id 				int[] 	default null,
		_national_language 		char(2) default 'cs'
	)
	RETURNS TABLE
	(
		label_cs 				text,
		label_en 				text,
		description_cs 			text,
		description_en 			text,
		target_variable_ids 	int[]
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

		WITH cte_target_variable_for_topic AS
		(
			SELECT DISTINCT
				a.target_variable 				AS target_variable_id
			FROM
				@extschema@.cm_tvariable2topic		AS a
			WHERE ((_topic_id IS NULL) OR (_topic_id = a.topic))
		)

		,cte_source AS
		(
			SELECT
				a.id,
				a.metadata
			FROM
				@extschema@.c_target_variable AS a
			WHERE
				NOT _etl

			UNION ALL
			SELECT
				b.id,
				b.metadata
			FROM
				@extschema@.fn_etl_get_target_variable(_national_language::varchar, _etl_id) AS b
			WHERE
				_etl
		)

		,cte_ldsity_cs AS
		(
			SELECT
				a.id,
				b.ordinality,
				b.element
			FROM
				cte_source AS a,
				json_array_elements(metadata#>'{cs,local densities}') WITH ORDINALITY AS b(element, ordinality)
			WHERE
				((_topic_id IS NULL) OR (a.id IN (SELECT target_variable_id FROM cte_target_variable_for_topic))) AND
				((_indicator_en IS NULL) OR (_indicator_en = a.metadata#>>'{en,indicator,label}')) AND
				((_state_or_change_en IS NULL) OR (_state_or_change_en = a.metadata#>>'{en,state or change,label}')) AND
				((_unit_en IS NULL) OR (_unit_en = a.metadata#>>'{en,unit,label}'))
		)

		,cte_ldsity_en AS
		(
			SELECT
				a.id,
				b.ordinality,
				b.element
			FROM
				cte_source AS a,
				json_array_elements(metadata#>'{en,local densities}') WITH ORDINALITY AS b(element, ordinality)
			WHERE
				((_topic_id IS NULL) OR (a.id IN (SELECT target_variable_id FROM cte_target_variable_for_topic))) AND
				((_indicator_en IS NULL) OR (_indicator_en = a.metadata#>>'{en,indicator,label}')) AND
				((_state_or_change_en IS NULL) OR (_state_or_change_en = a.metadata#>>'{en,state or change,label}')) AND
				((_unit_en IS NULL) OR (_unit_en = a.metadata#>>'{en,unit,label}'))
		)

		,cte_version_join AS
		(
			SELECT
				coalesce(cs.id, en.id) 									AS id,
				coalesce(cs.element#>>'{version,label}','NULL')			AS label_cs,
				coalesce(en.element#>>'{version,label}','NULL')			AS label_en,
				coalesce(cs.element#>>'{version,description}','NULL')	AS description_cs,
				coalesce(en.element#>>'{version,description}','NULL')	AS description_en,
				coalesce(en.element#>>'{label}')						AS ldsity_label_en
			FROM
				cte_ldsity_cs 				AS cs
			FULL JOIN
				cte_ldsity_en 				AS en
			ON ((cs.id = en.id) AND (cs.ordinality = en.ordinality))
			ORDER BY
				coalesce(cs.id, en.id),
				coalesce(cs.ordinality, en.ordinality)
		)

		,cte_version AS
		(
			SELECT
				a.id											AS id,
				a.label_cs										AS label_cs,
				a.label_en										AS label_en,
				a.description_cs								AS description_cs,
				a.description_en 								AS description_en
			FROM
				cte_version_join 								AS a
			WHERE
				NOT _aggregated
			AND
				((_local_density_en IS NULL) OR (_local_density_en = a.ldsity_label_en))

			UNION ALL
			SELECT
				b.id											AS id,
				string_agg(b.label_cs, '+')						AS label_cs,
				string_agg(b.label_en, '+')						AS label_en,
				string_agg(b.description_cs, '+')				AS description_cs,
				string_agg(b.description_en, '+')				AS description_en
			FROM
				cte_version_join								AS b
			WHERE
				_aggregated
			GROUP BY
				b.id
			HAVING
				((_local_density_en IS NULL) OR (_local_density_en = string_agg(b.ldsity_label_en, '+')))
		)

		SELECT
			a.label_cs,
			a.label_en,
			a.description_cs,
			a.description_en,
			array_agg(DISTINCT a.id ORDER BY a.id) AS target_variable_ids
		FROM
			cte_version AS a
		GROUP BY
			a.label_cs, a.label_en, a.description_cs, a.description_en
		HAVING
			((_target_variable_ids IS NULL) OR (array_agg(a.id) && _target_variable_ids))
		ORDER BY
			a.label_cs='NULL',
			a.label_cs;

	$function$;

	COMMENT ON FUNCTION @extschema@.fn_api_get_json_ldsity_version(int, text, text, text, text, int[], bool, bool, int[], char(2))
	IS 'Function returns a list of local density versions from json metadata file for selected topic, indicator, target variable type, unit and local density contribution.';

	/*

	-- Všechny verze lokální hustoty:

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_version();

	-- Verze lokální hustoty pro zvolený tématický okruh (lesní zdroje):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_version(1);

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_version(1, null, null, null, null, array[2,7]);

	-- Verze lokální hustoty pro zvolený tématický okruh (lesní zdroje) a indikátor (zásoba dříví):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_version(1, 'growing stock');

	-- Verze lokální hustoty pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví) a typ cílové proměnné (stavová):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_version(1, 'growing stock', 'state variable');

	-- Verze lokální hustoty pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	-- a jednotku (m3 s k.):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_version(1, 'growing stock', 'state variable', 'm3 o. b.');

	-- Verze lokální hustoty pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová),
	-- jednotku (m3 s k.) a příspěvek lokální hustoty (objem dříví):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_version(1, 'growing stock', 'state variable', 'm3 o. b.', 'wood volume');

	-- Verze lokální hustoty pro zvolený tématický okruh (lesní zdroje),
	-- zdroj ETL funkce:

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_version(1, null, null, null, null, null, true);

	-- Agregované verze lokální hustoty pro zvolený tématický okruh (biodiverzita lesů):

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_version(4, null, null, null, null, null, true);

		SELECT * FROM nfiesta.fn_api_get_json_ldsity_version(4, null, null, null, 'dry weight+dry weight', null, true);

	*/
-- </function>

-- <function function_name="fn_api_get_json_definition_variant" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_json_definition_variant.sql">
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
--	fn_api_get_json_definition_variant
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS @extschema@.fn_api_get_json_definition_variant(int, text, text, text, text, text, int[], bool, bool, int[], char(2));

	CREATE OR REPLACE FUNCTION @extschema@.fn_api_get_json_definition_variant
	(
		_topic_id 				int 	default null,
		_indicator_en 			text 	default null,
		_state_or_change_en 	text 	default null,
		_unit_en 				text 	default null,
		_local_density_en 		text 	default null,
		_version_en 			text 	default null,
		_target_variable_ids 	int[] 	default null,
		_aggregated				bool 	default false,
		_etl					bool 	default false,
		_etl_id 				int[] 	default null,
		_national_language 		char(2) default 'cs'
	)
	RETURNS TABLE
	(
		label_cs 				text,
		label_en 				text,
		description_cs 			text,
		description_en 			text,
		target_variable_ids 	int[]
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

		WITH cte_target_variable_for_topic AS
		(
			SELECT DISTINCT
				a.target_variable 				AS target_variable_id
			FROM
				@extschema@.cm_tvariable2topic		AS a
			WHERE (_topic_id IS NULL) OR (a.topic = _topic_id)
		)

		,cte_source AS
		(
			SELECT
				a.id,
				a.metadata
			FROM
				@extschema@.c_target_variable AS a
			WHERE
				NOT _etl

			UNION ALL
			SELECT
				b.id,
				b.metadata
			FROM
				@extschema@.fn_etl_get_target_variable(_national_language::varchar, _etl_id) AS b
			WHERE
				_etl
		)

		,cte_ldsity_cs AS
		(
			SELECT
				a.id,
				b.ordinality,
				b.element
			FROM
				cte_source AS a,
				json_array_elements(metadata#>'{cs,local densities}') WITH ORDINALITY AS b(element, ordinality)
			WHERE
				((_topic_id IS NULL) OR (a.id IN (SELECT target_variable_id FROM cte_target_variable_for_topic))) AND
				((_indicator_en IS NULL) OR (_indicator_en = a.metadata#>>'{en,indicator,label}')) AND
				((_state_or_change_en IS NULL) OR (_state_or_change_en = a.metadata#>>'{en,state or change,label}')) AND
				((_unit_en IS NULL) OR (_unit_en = a.metadata#>>'{en,unit,label}'))
		)

		,cte_ldsity_en AS
		(
			SELECT
				a.id,
				b.ordinality,
				b.element
			FROM
				cte_source AS a,
				json_array_elements(metadata#>'{en,local densities}') WITH ORDINALITY AS b(element, ordinality)
			WHERE
				((_topic_id IS NULL) OR (a.id IN (SELECT target_variable_id FROM cte_target_variable_for_topic))) AND
				((_indicator_en IS NULL) OR (_indicator_en = a.metadata#>>'{en,indicator,label}')) AND
				((_state_or_change_en IS NULL) OR (_state_or_change_en = a.metadata#>>'{en,state or change,label}')) AND
				((_unit_en IS NULL) OR (_unit_en = a.metadata#>>'{en,unit,label}'))
		)

		,cte_definition_variant_join AS
		(
			SELECT
				coalesce(cs.id, en.id) 												AS id,
				coalesce(cs.element#>>'{definition variant,label}','NULL')			AS label_cs,
				coalesce(en.element#>>'{definition variant,label}','NULL')			AS label_en,
				coalesce(cs.element#>>'{definition variant,description}','NULL')	AS description_cs,
				coalesce(en.element#>>'{definition variant,description}','NULL')	AS description_en,
				coalesce(en.element#>>'{label}','NULL')								AS ldsity_label_en,
				coalesce(en.element#>>'{version,label}','NULL')						AS ldsity_version_label_en
			FROM
				cte_ldsity_cs 				AS cs
			FULL JOIN
				cte_ldsity_en 				AS en
			ON ((cs.id = en.id) AND (cs.ordinality = en.ordinality))
			ORDER BY
				coalesce(cs.id, en.id),
				coalesce(cs.ordinality, en.ordinality)
		)

		,cte_definition_variant AS
		(
			SELECT
				a.id											AS id,
				a.label_cs										AS label_cs,
				a.label_en										AS label_en,
				a.description_cs								AS description_cs,
				a.description_en 								AS description_en
			FROM
				cte_definition_variant_join 					AS a
			WHERE
				NOT _aggregated
			AND
				((_local_density_en IS NULL) OR (_local_density_en = a.ldsity_label_en)) AND
				((_version_en IS NULL) OR (_version_en = a.ldsity_version_label_en))

			UNION ALL
			SELECT
				b.id											AS id,
				string_agg(b.label_cs, '+')						AS label_cs,
				string_agg(b.label_en, '+')						AS label_en,
				string_agg(b.description_cs, '+')				AS description_cs,
				string_agg(b.description_en, '+')				AS description_en
			FROM
				cte_definition_variant_join						AS b
			WHERE
				_aggregated
			GROUP BY
				b.id
			HAVING
				((_local_density_en IS NULL) OR (_local_density_en = string_agg(b.ldsity_label_en, '+'))) AND
				((_version_en IS NULL) OR (_version_en = string_agg(b.ldsity_version_label_en, '+')))
		)

		SELECT
			a.label_cs,
			a.label_en,
			a.description_cs,
			a.description_en,
			array_agg(DISTINCT a.id ORDER BY a.id) AS target_variable_ids
		FROM
			cte_definition_variant AS a
		GROUP BY
			a.label_cs, a.label_en, a.description_cs, a.description_en
		HAVING
			((_target_variable_ids IS NULL) OR (array_agg(a.id) && _target_variable_ids))
		ORDER BY
			a.label_cs='NULL',
			a.label_cs;

	$function$;

	COMMENT ON FUNCTION @extschema@.fn_api_get_json_definition_variant(int, text, text, text, text, text, int[], bool, bool, int[], char(2))
	IS 	'Function returns a list of definition variants from json metadata file for selected topic, indicator, '
		'target variable type, unit, local density contribution and version.';

	/*

	-- Všechny definiční varianty:

		SELECT * FROM nfiesta.fn_api_get_json_definition_variant();

	-- Definiční varianty pro zvolený tématický okruh (lesní zdroje):

		SELECT * FROM nfiesta.fn_api_get_json_definition_variant(1);

		SELECT * FROM nfiesta.fn_api_get_json_definition_variant(1,null,null,null,null,null,array[2,7]);

	--  Definiční varianty pro zvolený tématický okruh (lesní zdroje) a indikátor (zásoba dříví):

		SELECT * FROM nfiesta.fn_api_get_json_definition_variant(1, 'growing stock');

	--  Definiční varianty pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví) a typ cílové proměnné (stavová):

		SELECT * FROM nfiesta.fn_api_get_json_definition_variant(1, 'growing stock', 'state variable');

	--  Definiční varianty pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	--  a jednotku (m3 s k.):

		SELECT * FROM nfiesta.fn_api_get_json_definition_variant(1, 'growing stock', 'state variable', 'm3 o. b.');

	--  Definiční varianty pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová),
	--  jednotku (m3 s k.) a příspěvek lokální hustoty (objem dříví):

		SELECT * FROM nfiesta.fn_api_get_json_definition_variant(1, 'growing stock', 'state variable', 'm3 o. b.', 'wood volume');

	--  Definiční varianty pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	--  jednotku (m3 s k.), příspěvek lokální hustoty (wood volume) a verzi (neuvedena):

		SELECT * FROM nfiesta.fn_api_get_json_definition_variant(1, 'growing stock', 'state variable', 'm3 o. b.', 'wood volume', 'unknown');

	-- Definiční varianty pro zvolený tématický okruh (lesní zdroje),
	-- zdroj ETL funkce:

		SELECT * FROM nfiesta.fn_api_get_json_definition_variant(1, null, null, null, null, null, null, true);

	-- Agregované definiční varianty pro zvolený tématický okruh (biodiverzita lesů):

		SELECT * FROM nfiesta.fn_api_get_json_definition_variant(4,null,null,null,null,null,null,true);

		SELECT * FROM nfiesta.fn_api_get_json_definition_variant(4, null, null, null, 'dry weight+dry weight', null, null, true);

	*/
-- </function>

-- <function function_name="fn_api_get_json_area_domain" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_json_area_domain.sql">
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
--	fn_api_get_json_area_domain
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS @extschema@.fn_api_get_json_area_domain(int, text, text, text, text, text, text, int[], bool, bool, int[], char(2));

	CREATE OR REPLACE FUNCTION @extschema@.fn_api_get_json_area_domain
	(
		_topic_id 				int 	default null,
		_indicator_en 			text 	default null,
		_state_or_change_en 	text 	default null,
		_unit_en 				text 	default null,
		_local_density_en 		text 	default null,
		_version_en 			text 	default null,
		_definition_variant_en	text 	default null,
		_target_variable_ids 	int[] 	default null,
		_aggregated				bool 	default false,
		_etl					bool 	default false,
		_etl_id 				int[] 	default null,
		_national_language 		char(2) default 'cs'
	)
	RETURNS TABLE
	(
		label_cs 				text,
		label_en 				text,
		description_cs 			text,
		description_en 			text,
		target_variable_ids 	int[]
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

		WITH cte_target_variable_for_topic AS
		(
			SELECT DISTINCT
				a.target_variable 				AS target_variable_id
			FROM
				@extschema@.cm_tvariable2topic		AS a
			WHERE (_topic_id IS NULL) OR (a.topic = _topic_id)
		)

		,cte_source AS
		(
			SELECT
				a.id,
				a.metadata
			FROM
				@extschema@.c_target_variable AS a
			WHERE
				NOT _etl

			UNION ALL
			SELECT
				b.id,
				b.metadata
			FROM
				@extschema@.fn_etl_get_target_variable(_national_language::varchar, _etl_id) AS b
			WHERE
				_etl
		)

		,cte_ldsity_cs AS
		(
			SELECT
				a.id,
				b.ordinality,
				b.element
			FROM
				cte_source AS a,
				json_array_elements(metadata#>'{cs,local densities}') WITH ORDINALITY AS b(element, ordinality)
			WHERE
				((_topic_id IS NULL) OR (a.id IN (SELECT target_variable_id FROM cte_target_variable_for_topic))) AND
				((_indicator_en IS NULL) OR (_indicator_en = a.metadata#>>'{en,indicator,label}')) AND
				((_state_or_change_en IS NULL) OR (_state_or_change_en = a.metadata#>>'{en,state or change,label}')) AND
				((_unit_en IS NULL) OR (_unit_en = a.metadata#>>'{en,unit,label}'))
		)

		,cte_ldsity_en AS
		(
			SELECT
				a.id,
				b.ordinality,
				b.element
			FROM
				cte_source AS a,
				json_array_elements(metadata#>'{en,local densities}') WITH ORDINALITY AS b(element, ordinality)
			WHERE
				((_topic_id IS NULL) OR (a.id IN (SELECT target_variable_id FROM cte_target_variable_for_topic))) AND
				((_indicator_en IS NULL) OR (_indicator_en = a.metadata#>>'{en,indicator,label}')) AND
				((_state_or_change_en IS NULL) OR (_state_or_change_en = a.metadata#>>'{en,state or change,label}')) AND
				((_unit_en IS NULL) OR (_unit_en = a.metadata#>>'{en,unit,label}'))
		)

		,cte_area_domain_join AS
		(
			SELECT
				coalesce(cs.id, en.id) 										AS id,
				coalesce(cs.element#>>'{area domain,label}','NULL')			AS label_cs,
				coalesce(en.element#>>'{area domain,label}','NULL')			AS label_en,
				coalesce(cs.element#>>'{area domain,description}','NULL')	AS description_cs,
				coalesce(en.element#>>'{area domain,description}','NULL')	AS description_en,
				coalesce(en.element#>>'{label}','NULL')						AS ldsity_label_en,
				coalesce(en.element#>>'{version,label}','NULL')				AS ldsity_version_label_en,
				coalesce(en.element#>>'{definition variant,label}','NULL')	AS definition_variant_label_en
			FROM
				cte_ldsity_cs 				AS cs
			FULL JOIN
				cte_ldsity_en 				AS en
			ON ((cs.id = en.id) AND (cs.ordinality = en.ordinality))
			ORDER BY
				coalesce(cs.id, en.id),
				coalesce(cs.ordinality, en.ordinality)
		)

		,cte_area_domain AS
		(
			SELECT
				a.id											AS id,
				a.label_cs										AS label_cs,
				a.label_en										AS label_en,
				a.description_cs								AS description_cs,
				a.description_en 								AS description_en
			FROM
				cte_area_domain_join 							AS a
			WHERE
				NOT _aggregated
			AND
				((_local_density_en IS NULL) OR (_local_density_en = a.ldsity_label_en)) AND
				((_version_en IS NULL) OR (_version_en = a.ldsity_version_label_en)) AND
				((_definition_variant_en IS NULL) OR (_definition_variant_en = a.definition_variant_label_en))

			UNION ALL
			SELECT
				b.id											AS id,
				string_agg(b.label_cs, '+')						AS label_cs,
				string_agg(b.label_en, '+')						AS label_en,
				string_agg(b.description_cs, '+')				AS description_cs,
				string_agg(b.description_en, '+')				AS description_en
			FROM
				cte_area_domain_join							AS b
			WHERE
				_aggregated
			GROUP BY
				b.id
			HAVING
				((_local_density_en IS NULL) OR (_local_density_en = string_agg(b.ldsity_label_en, '+'))) AND
				((_version_en IS NULL) OR (_version_en = string_agg(b.ldsity_version_label_en, '+'))) AND
				((_definition_variant_en IS NULL) OR (_definition_variant_en = string_agg(b.definition_variant_label_en, '+')))
		)

		SELECT
			a.label_cs,
			a.label_en,
			a.description_cs,
			a.description_en,
			array_agg(DISTINCT a.id ORDER BY a.id) AS target_variable_ids
		FROM
			cte_area_domain AS a
		GROUP BY
			a.label_cs, a.label_en, a.description_cs, a.description_en
		HAVING
			((_target_variable_ids IS NULL) OR (array_agg(a.id) && _target_variable_ids))
		ORDER BY
			a.label_cs='NULL',
			a.label_cs;

	$function$;

	COMMENT ON FUNCTION @extschema@.fn_api_get_json_area_domain(int, text, text, text, text, text, text, int[], bool, bool, int[], char(2))
	IS 	'Function returns a list of area domains from json metadata file for selected topic, indicator, '
		'target variable type, unit, local density contribution, version and definition variant.';

	/*

	-- Všechny plošné domény:

		SELECT * FROM nfiesta.fn_api_get_json_area_domain();

	-- Plošné domény pro zvolený tématický okruh (lesní zdroje):

		SELECT * FROM nfiesta.fn_api_get_json_area_domain(1);

		SELECT * FROM nfiesta.fn_api_get_json_area_domain(1,null,null,null,null,null,null,array[2,8]);

	--  Plošné domény pro zvolený tématický okruh (lesní zdroje) a indikátor (zásoba dříví):

		SELECT * FROM nfiesta.fn_api_get_json_area_domain(1, 'growing stock');

	--  Plošné domény pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví) a typ cílové proměnné (stavová):

		SELECT * FROM nfiesta.fn_api_get_json_area_domain(1, 'growing stock', 'state variable');

	--  Plošné domény pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	--  a jednotku (m3 s k.):

		SELECT * FROM nfiesta.fn_api_get_json_area_domain(1, 'growing stock', 'state variable', 'm3 o. b.');

	--  Plošné domény pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová),
	--  jednotku (m3 s k.) a příspěvek lokální hustoty (objem dříví):

		SELECT * FROM nfiesta.fn_api_get_json_area_domain(1, 'growing stock', 'state variable', 'm3 o. b.', 'wood volume');

	--  Plošné domény pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	--  jednotku (m3 s k.), příspěvek lokální hustoty (wood volume) a verzi (neuvedena):

		SELECT * FROM nfiesta.fn_api_get_json_area_domain(1, 'growing stock', 'state variable', 'm3 o. b.', 'wood volume', 'unknown');

	--  Plošné domény pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	--  jednotku (m3 s k.), příspěvek lokální hustoty (wood volume), verzi (neuvedena)
	--  a definiční variantu (harmonizovaný objem, včetně vršku, bez větví):

		SELECT * FROM nfiesta.fn_api_get_json_area_domain(1, 'growing stock', 'state variable', 'm3 o. b.',
			'wood volume', 'unknown', 'harmonised volume, including stem top, without branches');

	--  Plošné domény pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	--  jednotku (m3 s k.), příspěvek lokální hustoty (wood volume), verzi (neuvedena)
	--  a definiční variantu (hroubí kmene a větví, bez pařezu, národní limity d13):

		SELECT * FROM nfiesta.fn_api_get_json_area_domain(1, 'growing stock', 'state variable', 'm3 o. b.',
			'wood volume', 'unknown', 'volume of stem and branches down to 7 cm o. b., national DBH limits');

	-- Plošné domény pro zvolený tématický okruh (lesní zdroje),
	-- zdroj ETL funkce:

		SELECT * FROM nfiesta.fn_api_get_json_area_domain(1, null, null, null, null, null, null, null, true);

	-- Agregované plošné domény pro zvolený tématický okruh (biodiverzita lesů):

		SELECT * FROM nfiesta.fn_api_get_json_area_domain(4,null,null,null,null,null,null,null,true);

		SELECT * FROM nfiesta.fn_api_get_json_area_domain(4,null,null,null,'dry weight+dry weight',null,null,null,true);

	*/
-- </function>

-- <function function_name="fn_api_get_json_population" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_json_population.sql">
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
--	fn_api_get_json_population
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS @extschema@.fn_api_get_json_population(int, text, text, text, text, text, text, text, int[], bool, bool, int[], char(2));

	CREATE OR REPLACE FUNCTION @extschema@.fn_api_get_json_population
	(
		_topic_id 				int 	default null,
		_indicator_en 			text 	default null,
		_state_or_change_en 	text 	default null,
		_unit_en 				text 	default null,
		_local_density_en 		text 	default null,
		_version_en 			text 	default null,
		_definition_variant		text 	default null,
		_area_domain_en			text 	default null,
		_target_variable_ids 	int[] 	default null,
		_aggregated				bool 	default false,
		_etl					bool 	default false,
		_etl_id 				int[] 	default null,
		_national_language 		char(2) default 'cs'
	)
	RETURNS TABLE
	(
		label_cs 				text,
		label_en 				text,
		description_cs 			text,
		description_en 			text,
		target_variable_ids 	int[]
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

		WITH cte_target_variable_for_topic AS
		(
			SELECT DISTINCT
				a.target_variable 				AS target_variable_id
			FROM
				@extschema@.cm_tvariable2topic		AS a
			WHERE (_topic_id IS NULL) OR (a.topic = _topic_id)
		)

		,cte_source AS
		(
			SELECT
				a.id,
				a.metadata
			FROM
				@extschema@.c_target_variable AS a
			WHERE
				NOT _etl

			UNION ALL
			SELECT
				b.id,
				b.metadata
			FROM
				@extschema@.fn_etl_get_target_variable(_national_language::varchar, _etl_id) AS b
			WHERE
				_etl
		)

		,cte_ldsity_cs AS
		(
			SELECT
				a.id,
				b.ordinality,
				b.element
			FROM
				cte_source AS a,
				json_array_elements(metadata#>'{cs,local densities}') WITH ORDINALITY AS b(element, ordinality)
			WHERE
				((_topic_id IS NULL) OR (a.id IN (SELECT target_variable_id FROM cte_target_variable_for_topic))) AND
				((_indicator_en IS NULL) OR (_indicator_en = a.metadata#>>'{en,indicator,label}')) AND
				((_state_or_change_en IS NULL) OR (_state_or_change_en = a.metadata#>>'{en,state or change,label}')) AND
				((_unit_en IS NULL) OR (_unit_en = a.metadata#>>'{en,unit,label}'))
		)

		,cte_ldsity_en AS
		(
			SELECT
				a.id,
				b.ordinality,
				b.element
			FROM
				cte_source AS a,
				json_array_elements(metadata#>'{en,local densities}') WITH ORDINALITY AS b(element, ordinality)
			WHERE
				((_topic_id IS NULL) OR (a.id IN (SELECT target_variable_id FROM cte_target_variable_for_topic))) AND
				((_indicator_en IS NULL) OR (_indicator_en = a.metadata#>>'{en,indicator,label}')) AND
				((_state_or_change_en IS NULL) OR (_state_or_change_en = a.metadata#>>'{en,state or change,label}')) AND
				((_unit_en IS NULL) OR (_unit_en = a.metadata#>>'{en,unit,label}'))
		)

		,cte_population_join AS
		(
			SELECT
				coalesce(cs.id, en.id) 										AS id,
				coalesce(cs.element#>>'{population,label}','NULL')			AS label_cs,
				coalesce(en.element#>>'{population,label}','NULL')			AS label_en,
				coalesce(cs.element#>>'{population,description}','NULL')	AS description_cs,
				coalesce(en.element#>>'{population,description}','NULL')	AS description_en,
				coalesce(en.element#>>'{label}','NULL')						AS ldsity_label_en,
				coalesce(en.element#>>'{version,label}','NULL')				AS ldsity_version_label_en,
				coalesce(en.element#>>'{definition variant,label}','NULL')	AS definition_variant_label_en,
				coalesce(en.element#>>'{domain,label}','NULL')				AS area_domain_label_en
			FROM
				cte_ldsity_cs 				AS cs
			FULL JOIN
				cte_ldsity_en 				AS en
			ON ((cs.id = en.id) AND (cs.ordinality = en.ordinality))
			ORDER BY
				coalesce(cs.id, en.id),
				coalesce(cs.ordinality, en.ordinality)
		)

		,cte_population AS
		(
			SELECT
				a.id											AS id,
				a.label_cs										AS label_cs,
				a.label_en										AS label_en,
				a.description_cs								AS description_cs,
				a.description_en 								AS description_en
			FROM
				cte_population_join 							AS a
			WHERE
				NOT _aggregated
			AND
				((_local_density_en IS NULL) 	OR (_local_density_en = ldsity_label_en)) AND
				((_version_en IS NULL) 			OR (_version_en = ldsity_version_label_en)) AND
				((_definition_variant IS NULL) 	OR (_definition_variant = definition_variant_label_en)) AND
				((_area_domain_en IS NULL) 		OR (_area_domain_en = area_domain_label_en))

			UNION ALL
			SELECT
				b.id											AS id,
				string_agg(b.label_cs, '+')						AS label_cs,
				string_agg(b.label_en, '+')						AS label_en,
				string_agg(b.description_cs, '+')				AS description_cs,
				string_agg(b.description_en, '+')				AS description_en
			FROM
				cte_population_join							AS b
			WHERE
				_aggregated
			GROUP BY
				b.id
			HAVING
				((_local_density_en IS NULL) OR (_local_density_en = string_agg(b.ldsity_label_en, '+'))) AND
				((_version_en IS NULL) OR (_version_en = string_agg(b.ldsity_version_label_en, '+'))) AND
				((_definition_variant IS NULL) OR (_definition_variant = string_agg(b.definition_variant_label_en, '+'))) AND
				((_area_domain_en IS NULL) OR (_area_domain_en = string_agg(b.area_domain_label_en, '+')))
		)

		SELECT
			a.label_cs,
			a.label_en,
			a.description_cs,
			a.description_en,
			array_agg(DISTINCT a.id ORDER BY a.id) AS target_variable_ids
		FROM
			cte_population AS a
		GROUP BY
			a.label_cs, a.label_en, a.description_cs, a.description_en
		HAVING
			((_target_variable_ids IS NULL) OR (array_agg(a.id) && _target_variable_ids))
		ORDER BY
			a.label_cs='NULL',
			a.label_cs;

	$function$;

	COMMENT ON FUNCTION @extschema@.fn_api_get_json_population(int, text, text, text, text, text, text, text, int[], bool, bool, int[], char(2))
	IS 	'Function returns a list of populations from json metadata file for selected topic, indicator, '
		'target variable type, unit, local density contribution, version, definition variant and area domain.';

	/*

	-- Všechny populace:

		SELECT * FROM nfiesta.fn_api_get_json_population();

	-- Populace pro zvolený tématický okruh (lesní zdroje):

		SELECT * FROM nfiesta.fn_api_get_json_population(1);

		SELECT * FROM nfiesta.fn_api_get_json_population(1,null,null,null,null,null,null,null,array[1,7]);

	--  Populace pro zvolený tématický okruh (lesní zdroje) a indikátor (zásoba dříví):

		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock');

	--  Populace pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví) a typ cílové proměnné (stavová):

		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock', 'state variable');

	--  Populace pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	--  a jednotku (m3 s k.):

		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock', 'state variable', 'm3 o. b.');

	--  Populace pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová),
	--  jednotku (m3 s k.) a příspěvek lokální hustoty (objem dříví):

		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock', 'state variable', 'm3 o. b.', 'wood volume');

	--  Populace pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	--  jednotku (m3 s k.), příspěvek lokální hustoty (wood volume) a verzi (neuvedena):

		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock', 'state variable', 'm3 o. b.', 'wood volume', 'unknown');

	--  Populace pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	--  jednotku (m3 s k.), příspěvek lokální hustoty (wood volume), verzi (neuvedena)
	--  a definiční variantu (harmonizovaný objem, včetně vršku, bez větví):

		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock', 'state variable', 'm3 o. b.',
			'wood volume', 'unknown', 'harmonised volume, including stem top, without branches');

	--  Populace pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	--  jednotku (m3 s k.), příspěvek lokální hustoty (wood volume), verzi (neuvedena),
	--  definiční variantu (harmonizovaný objem, včetně vršku, bez větví) a plošnou doménu ('přístupný a schůdný les')

		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock', 'state variable', 'm3 o. b.',
			'wood volume', 'unknown', 'harmonised volume, including stem top, without branches', 'accessible forest');

	-- Populace pro zvolený tématický okruh (lesní zdroje),
	-- zdroj ETL funkce:

		SELECT * FROM nfiesta.fn_api_get_json_population(1, null, null, null, null, null, null, null, null, true);

	-- Agregované populace pro zvolený tématický okruh (biodiverzita lesů):

		SELECT * FROM nfiesta.fn_api_get_json_population(4,null,null,null,null,null,null,null,null,true);

		SELECT * FROM nfiesta.fn_api_get_json_population(4,null,null,null,'dry weight+dry weight',null,null,null,null,true);

	*/
-- </function>

-- <function function_name="fn_api_get_target_variable_metadata" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_target_variable_metadata.sql">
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
--	fn_api_get_target_variable_metadata
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS @extschema@.fn_api_get_target_variable_metadata(int, int[], bool, bool, int[], char(2));

	CREATE OR REPLACE FUNCTION @extschema@.fn_api_get_target_variable_metadata
	(
		_topic_id 				int 	default null,
		_target_variable_ids 	int[] 	default null,
		_aggregated				bool 	default false,
		_etl					bool 	default false,
		_etl_id 				int[] 	default null,
		_national_language 		char(2) default 'cs'
	)
	RETURNS TABLE
	(
		target_variable_id					int,
		indicator_label_cs					text,
		indicator_label_en					text,
		indicator_description_cs			text,
		indicator_description_en			text,
		state_or_change_label_cs			text,
		state_or_change_label_en			text,
		state_or_change_description_cs		text,
		state_or_change_description_en		text,
		unit_label_cs						text,
		unit_label_en						text,
		unit_description_cs					text,
		unit_description_en					text,
		ldsity_object_type_label_cs			text,
		ldsity_object_type_label_en			text,
		ldsity_object_type_description_cs	text,
		ldsity_object_type_description_en	text,
		ldsity_object_label_cs				text,
		ldsity_object_label_en				text,
		ldsity_object_description_cs		text,
		ldsity_object_description_en		text,
		ldsity_label_cs						text,
		ldsity_label_en						text,
		ldsity_description_cs				text,
		ldsity_description_en				text,
		version_label_cs					text,
		version_label_en					text,
		version_description_cs				text,
		version_description_en				text,
		definition_variant_label_cs			text,
		definition_variant_label_en			text,
		definition_variant_description_cs	text,
		definition_variant_description_en	text,
		area_domain_label_cs				text,
		area_domain_label_en				text,
		area_domain_description_cs			text,
		area_domain_description_en			text,
		population_label_cs					text,
		population_label_en					text,
		population_description_cs			text,
		population_description_en			text
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$
	
		WITH cte_target_variable_for_topic AS
		(
			SELECT DISTINCT
				a.target_variable 														AS target_variable_id
			FROM
				@extschema@.cm_tvariable2topic												AS a
			WHERE 
				((_topic_id IS NULL) OR 
				(_topic_id = a.topic))
		)

		,cte_source AS
		(
			SELECT
				a.id,
				a.metadata
			FROM
				@extschema@.c_target_variable 												AS a
			WHERE
				NOT _etl

			UNION ALL
			SELECT
				b.id,
				b.metadata
			FROM
				@extschema@.fn_etl_get_target_variable(_national_language::varchar, _etl_id) AS b
			WHERE
				_etl
		)
		
		,cte_ldsity_cs AS
		(
			SELECT
				a.id,
				b.ordinality,
				b.element
			FROM
				cte_source 																AS a,
				json_array_elements(metadata#>'{cs,local densities}') WITH ORDINALITY 	AS b(element, ordinality)
			WHERE
				((_topic_id IS NULL) OR 
				(a.id IN (SELECT target_variable_id FROM cte_target_variable_for_topic)))
		)
		
		,cte_ldsity_en AS
		(
			SELECT
				a.id,
				b.ordinality,
				b.element
			FROM
				cte_source 																AS a,
				json_array_elements(metadata#>'{en,local densities}') WITH ORDINALITY 	AS b(element, ordinality)
			WHERE
				((_topic_id IS NULL) OR 
				(a.id IN (SELECT target_variable_id FROM cte_target_variable_for_topic)))
		)
		
		,cte_ldsity_join AS
		(
			SELECT
				coalesce(cs.id, en.id) 												AS id,
				coalesce(cs.element#>>'{object type label}','NULL')					AS ldsity_object_type_label_cs,
				coalesce(en.element#>>'{object type label}','NULL')					AS ldsity_object_type_label_en,
				coalesce(cs.element#>>'{object type description}','NULL')			AS ldsity_object_type_description_cs,
				coalesce(en.element#>>'{object type description}','NULL')			AS ldsity_object_type_description_en,
				coalesce(cs.element#>>'{object label}','NULL')						AS ldsity_object_label_cs,
				coalesce(en.element#>>'{object label}','NULL')						AS ldsity_object_label_en,
				coalesce(cs.element#>>'{object description}','NULL')				AS ldsity_object_description_cs,
				coalesce(en.element#>>'{object description}','NULL')				AS ldsity_object_description_en,
				coalesce(cs.element#>>'{label}','NULL')								AS ldsity_label_cs,
				coalesce(en.element#>>'{label}','NULL')								AS ldsity_label_en,
				coalesce(cs.element#>>'{description}','NULL')						AS ldsity_description_cs,
				coalesce(en.element#>>'{description}','NULL')						AS ldsity_description_en,
				coalesce(cs.element#>>'{version,label}','NULL')						AS version_label_cs,
				coalesce(en.element#>>'{version,label}','NULL')						AS version_label_en,
				coalesce(cs.element#>>'{version,description}','NULL')				AS version_description_cs,
				coalesce(en.element#>>'{version,description}','NULL')				AS version_description_en,
				coalesce(cs.element#>>'{definition variant,label}','NULL')			AS definition_variant_label_cs,
				coalesce(en.element#>>'{definition variant,label}','NULL')			AS definition_variant_label_en,
				coalesce(cs.element#>>'{definition variant,description}','NULL')	AS definition_variant_description_cs,
				coalesce(en.element#>>'{definition variant,description}','NULL')	AS definition_variant_description_en,
				coalesce(cs.element#>>'{area domain,label}','NULL')					AS area_domain_label_cs,
				coalesce(en.element#>>'{area domain,label}','NULL')					AS area_domain_label_en,
				coalesce(cs.element#>>'{area domain,description}','NULL')			AS area_domain_description_cs,
				coalesce(en.element#>>'{area domain,description}','NULL')			AS area_domain_description_en,
				coalesce(cs.element#>>'{population,label}','NULL')					AS population_label_cs,
				coalesce(en.element#>>'{population,label}','NULL')					AS population_label_en,
				coalesce(cs.element#>>'{population,description}','NULL')			AS population_description_cs,
				coalesce(en.element#>>'{population,description}','NULL')			AS population_description_en
			FROM
				cte_ldsity_cs 														AS cs
			FULL JOIN
				cte_ldsity_en 														AS en
			ON 
				((cs.id = en.id) AND (cs.ordinality = en.ordinality))
			ORDER BY
				coalesce(cs.id, en.id),
				coalesce(cs.ordinality, en.ordinality)
		)
		
		,cte_ldsity_aggregate AS
		(
			SELECT
				a.id																AS id,
				a.ldsity_object_type_label_cs										AS ldsity_object_type_label_cs,
				a.ldsity_object_type_label_en										AS ldsity_object_type_label_en,
				a.ldsity_object_type_description_cs									AS ldsity_object_type_description_cs,
				a.ldsity_object_type_description_en									AS ldsity_object_type_description_en,
				a.ldsity_object_label_cs											AS ldsity_object_label_cs,
				a.ldsity_object_label_en											AS ldsity_object_label_en,
				a.ldsity_object_description_cs										AS ldsity_object_description_cs,
				a.ldsity_object_description_en										AS ldsity_object_description_en,
				a.ldsity_label_cs													AS ldsity_label_cs,
				a.ldsity_label_en													AS ldsity_label_en,
				a.ldsity_description_cs												AS ldsity_description_cs,
				a.ldsity_description_en												AS ldsity_description_en,
				a.version_label_cs													AS version_label_cs,
				a.version_label_en													AS version_label_en,
				a.version_description_cs											AS version_description_cs,
				a.version_description_en											AS version_description_en,
				a.definition_variant_label_cs										AS definition_variant_label_cs,
				a.definition_variant_label_en										AS definition_variant_label_en,
				a.definition_variant_description_cs									AS definition_variant_description_cs,
				a.definition_variant_description_en									AS definition_variant_description_en,
				a.area_domain_label_cs												AS area_domain_label_cs,
				a.area_domain_label_en												AS area_domain_label_en,
				a.area_domain_description_cs										AS area_domain_description_cs,
				a.area_domain_description_en										AS area_domain_description_en,
				a.population_label_cs												AS population_label_cs,
				a.population_label_en												AS population_label_en,
				a.population_description_cs											AS population_description_cs,
				a.population_description_en											AS population_description_en
			FROM
				cte_ldsity_join 													AS a
			WHERE
				NOT _aggregated

			UNION ALL
			SELECT
				b.id																AS id,
				string_agg(b.ldsity_object_type_label_cs, '+')						AS ldsity_object_type_label_cs,
				string_agg(b.ldsity_object_type_label_en, '+')						AS ldsity_object_type_label_en,
				string_agg(b.ldsity_object_type_description_cs, '+')				AS ldsity_object_type_description_cs,
				string_agg(b.ldsity_object_type_description_en, '+')				AS ldsity_object_type_description_en,
				string_agg(b.ldsity_object_label_cs, '+')							AS ldsity_object_label_cs,
				string_agg(b.ldsity_object_label_en, '+')							AS ldsity_object_label_en,
				string_agg(b.ldsity_object_description_cs, '+')						AS ldsity_object_description_cs,
				string_agg(b.ldsity_object_description_en, '+')						AS ldsity_object_description_en,
				string_agg(b.ldsity_label_cs, '+')									AS ldsity_label_cs,
				string_agg(b.ldsity_label_en, '+')									AS ldsity_label_en,
				string_agg(b.ldsity_description_cs, '+')							AS ldsity_description_cs,
				string_agg(b.ldsity_description_en, '+')							AS ldsity_description_en,
				string_agg(b.version_label_cs, '+')									AS version_label_cs,
				string_agg(b.version_label_en, '+')									AS version_label_en,
				string_agg(b.version_description_cs, '+')							AS version_description_cs,
				string_agg(b.version_description_en, '+')							AS version_description_en,
				string_agg(b.definition_variant_label_cs, '+')						AS definition_variant_label_cs,
				string_agg(b.definition_variant_label_en, '+')						AS definition_variant_label_en,
				string_agg(b.definition_variant_description_cs, '+')				AS definition_variant_description_cs,
				string_agg(b.definition_variant_description_en, '+')				AS definition_variant_description_en,
				string_agg(b.area_domain_label_cs, '+')								AS area_domain_label_cs,
				string_agg(b.area_domain_label_en, '+')								AS area_domain_label_en,
				string_agg(b.area_domain_description_cs, '+')						AS area_domain_description_cs,
				string_agg(b.area_domain_description_en, '+')						AS area_domain_description_en,
				string_agg(b.population_label_cs, '+')								AS population_label_cs,
				string_agg(b.population_label_en, '+')								AS population_label_en,
				string_agg(b.population_description_cs, '+')						AS population_description_cs,
				string_agg(b.population_description_en, '+')						AS population_description_en
			FROM
				cte_ldsity_join														AS b
			WHERE
				_aggregated
			GROUP BY
				b.id
		)
		
		,cte_indicator AS
		(
			SELECT
				a.id																AS id,
				coalesce(a.metadata#>>'{cs,indicator,label}','NULL')				AS indicator_label_cs,
				coalesce(a.metadata#>>'{en,indicator,label}','NULL')				AS indicator_label_en,
				coalesce(a.metadata#>>'{cs,indicator,description}','NULL')			AS indicator_description_cs,
				coalesce(a.metadata#>>'{en,indicator,description}','NULL')			AS indicator_description_en,
				coalesce(a.metadata#>>'{cs,state or change,label}','NULL')			AS state_or_change_label_cs,
				coalesce(a.metadata#>>'{en,state or change,label}','NULL')			AS state_or_change_label_en,
				coalesce(a.metadata#>>'{cs,state or change,description}','NULL')	AS state_or_change_description_cs,
				coalesce(a.metadata#>>'{en,state or change,description}','NULL')	AS state_or_change_description_en,
				coalesce(a.metadata#>>'{cs,unit,label}','NULL')						AS unit_label_cs,
				coalesce(a.metadata#>>'{en,unit,label}','NULL')						AS unit_label_en,
				coalesce(a.metadata#>>'{cs,unit,description}','NULL')				AS unit_description_cs,
				coalesce(a.metadata#>>'{en,unit,description}','NULL')				AS unit_description_en
			FROM
				cte_source															AS a
			WHERE
				((_topic_id IS NULL) OR 
				(a.id IN (SELECT b.target_variable_id FROM cte_target_variable_for_topic AS b)))
		)
		
		SELECT 
			a.id																	AS id,
			a.indicator_label_cs													AS indicator_label_cs,
			a.indicator_label_en													AS indicator_label_en,
			a.indicator_description_cs												AS indicator_description_cs,
			a.indicator_description_en												AS indicator_description_en,
			a.state_or_change_label_cs												AS state_or_change_label_cs,
			a.state_or_change_label_en												AS state_or_change_label_en,
			a.state_or_change_description_cs										AS state_or_change_description_cs,
			a.state_or_change_description_en										AS state_or_change_description_en,
			a.unit_label_cs															AS unit_label_cs,
			a.unit_label_en															AS unit_label_en,
			a.unit_description_cs													AS unit_description_cs,
			a.unit_description_en													AS unit_description_en,
			b.ldsity_object_type_label_cs											AS ldsity_object_type_label_cs,
			b.ldsity_object_type_label_en											AS ldsity_object_type_label_en,
			b.ldsity_object_type_description_cs										AS ldsity_object_type_description_cs,
			b.ldsity_object_type_description_en										AS ldsity_object_type_description_en,
			b.ldsity_object_label_cs												AS ldsity_object_label_cs,
			b.ldsity_object_label_en												AS ldsity_object_label_en,
			b.ldsity_object_description_cs											AS ldsity_object_description_cs,
			b.ldsity_object_description_en											AS ldsity_object_description_en,
			b.ldsity_label_cs														AS ldsity_label_cs,
			b.ldsity_label_en														AS ldsity_label_en,
			b.ldsity_description_cs													AS ldsity_description_cs,
			b.ldsity_description_en													AS ldsity_description_en,
			b.version_label_cs														AS version_label_cs,
			b.version_label_en														AS version_label_en,
			b.version_description_cs												AS version_description_cs,
			b.version_description_en												AS version_description_en,
			b.definition_variant_label_cs											AS definition_variant_label_cs,
			b.definition_variant_label_en											AS definition_variant_label_en,
			b.definition_variant_description_cs										AS definition_variant_description_cs,
			b.definition_variant_description_en										AS definition_variant_description_en,
			b.area_domain_label_cs													AS area_domain_label_cs,
			b.area_domain_label_en													AS area_domain_label_en,
			b.area_domain_description_cs											AS area_domain_description_cs,
			b.area_domain_description_en											AS area_domain_description_en,
			b.population_label_cs													AS population_label_cs,
			b.population_label_en													AS population_label_en,
			b.population_description_cs												AS population_description_cs,
			b.population_description_en												AS population_description_en
		FROM
			cte_indicator															AS a
		LEFT JOIN
			cte_ldsity_aggregate													AS b
		ON
			(a.id = b.id)
		WHERE 
			(_target_variable_ids IS NULL) OR 
			(a.id = ANY(_target_variable_ids))
		ORDER BY 
			a.id;
	$function$;

	COMMENT ON FUNCTION @extschema@.fn_api_get_target_variable_metadata(int, int[], bool, bool, int[], char(2))
	IS 'Function returns metadata for selected target variables.';

	/*

	-- Metadata všech cílových proměnných:

		SELECT * FROM nfiesta.fn_api_get_target_variable_metadata();
	

	-- Metadata pro zvolený tématický okruh (lesní zdroje):

		SELECT * FROM nfiesta.fn_api_get_target_variable_metadata(1);

	-- Metadata pro zvolenou skupinu cílových proměnných:
	
		SELECT * FROM nfiesta.fn_api_get_target_variable_metadata(null, array[1,2,20]);

		SELECT * FROM nfiesta.fn_api_get_target_variable_metadata(1, array[1,2,20]);

	-- Metadata pro zvolený tématický okruh (lesní zdroje),
	-- zdroj ETL funkce:

		SELECT * FROM nfiesta.fn_api_get_target_variable_metadata(1, null, null, true);
	
	
	-- Aggregovaná metadata pro zvolenou skupinu cílových proměnných:

		SELECT * FROM nfiesta.fn_api_get_target_variable_metadata(null, array[1,2,20], true);

		SELECT * FROM nfiesta.fn_api_get_target_variable_metadata(4, array[1,2,20], true);
	
	
	-- Metadata cílové proměnné 20 (bez a s agregací):
	
		SELECT * FROM nfiesta.fn_api_get_target_variable_metadata(null, array[20], false);
	
		SELECT * FROM nfiesta.fn_api_get_target_variable_metadata(null, array[20], true);

	*/
-- </function>