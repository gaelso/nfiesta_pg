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
				coalesce(en.element#>>'{area domain,label}','NULL')			AS area_domain_label_en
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