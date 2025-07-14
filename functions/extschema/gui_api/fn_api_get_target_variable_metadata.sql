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