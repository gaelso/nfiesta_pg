--------------------------------------------------------------------------------;
--	fn_api_get_json_population
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_json_population(int,text,text,text,text,text,text,text,int[]);

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_json_population
	(
		_topic_id 				int default null,
		_indicator_en 			text default null,
		_state_or_change_en 	text default null,
		_unit_en 				text default null,
		_local_density_en 		text default null,
		_version_en 			text default null,
		_definition_variant		text default null,
		_area_domain_en			text default null,
		_target_variable_ids 	int[] default null
	)
	RETURNS TABLE
	(
		label_cs 				text,
		label_en 				text,
		description_cs 			text,
		description_en 			text,
		target_variable_ids 	int[]
	)
	AS
	$function$

		WITH cte_target_variable_for_topic AS
		(
			SELECT DISTINCT 
				a.target_variable 				AS target_variable_id
			FROM 
				nfiesta.cm_tvariable2topic		AS a
			WHERE (_topic_id IS NULL) OR (a.topic = _topic_id)
		)
		
		,cte_ldsity_cs AS
		(
			SELECT 
				a.id,
				b.ordinality,
				b.element
			FROM 
				nfiesta.c_target_variable AS a,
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
				nfiesta.c_target_variable AS a,
				json_array_elements(metadata#>'{en,local densities}') WITH ORDINALITY AS b(element, ordinality)
			WHERE 
				((_topic_id IS NULL) OR (a.id IN (SELECT target_variable_id FROM cte_target_variable_for_topic))) AND
				((_indicator_en IS NULL) OR (_indicator_en = a.metadata#>>'{en,indicator,label}')) AND
				((_state_or_change_en IS NULL) OR (_state_or_change_en = a.metadata#>>'{en,state or change,label}')) AND
				((_unit_en IS NULL) OR (_unit_en = a.metadata#>>'{en,unit,label}'))
		)
		
		,cte_population AS
		(
			SELECT 
				coalesce(cs.id, en.id) 										AS id,				
				coalesce(cs.element#>>'{population,label}','NULL')			AS label_cs,
				coalesce(en.element#>>'{population,label}','NULL')			AS label_en,
				coalesce(cs.element#>>'{population,description}','NULL')	AS description_cs,
				coalesce(en.element#>>'{population,description}','NULL')	AS description_en
			FROM 
				cte_ldsity_cs 				AS cs
			FULL JOIN 
				cte_ldsity_en 				AS en
			ON ((cs.id = en.id) AND (cs.ordinality = en.ordinality))
			WHERE
				((_local_density_en IS NULL) 	OR (_local_density_en = en.element#>>'{label}')) AND
				((_version_en IS NULL) 			OR (_version_en = en.element#>>'{version,label}')) AND
				((_definition_variant IS NULL) 	OR (_definition_variant = en.element#>>'{definition variant,label}')) AND
				((_area_domain_en IS NULL) 		OR (_area_domain_en = en.element#>>'{area domain,label}'))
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

	$function$
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER;

	COMMENT ON FUNCTION nfiesta.fn_api_get_json_population(int,text,text,text,text,text,text,text,int[])
	IS 	'Function returns a list of populations from json metadata file for selected topic, indicator, '
		'target variable type, unit, local density contribution, version, definition variant and area domain.';
	
	/*
	
	-- Všechny plošné domény:
	
		SELECT * FROM nfiesta.fn_api_get_json_population();
		
	-- Plošné domény pro zvolený tématický okruh (lesní zdroje):
	
		SELECT * FROM nfiesta.fn_api_get_json_population(1);
		
		SELECT * FROM nfiesta.fn_api_get_json_population(1,null,null,null,null,null,null,null,array[1,7]);
	
	--  Plošné domény pro zvolený tématický okruh (lesní zdroje) a indikátor (zásoba dříví):
	
		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock');
	
	--  Plošné domény pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví) a typ cílové proměnné (stavová):
	
		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock', 'state variable');
		
	--  Plošné domény pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová) 
	--  a jednotku (m3 s k.):
	
		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock', 'state variable', 'm3 o. b.');
	
	--  Plošné domény pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová),
	--  jednotku (m3 s k.) a příspěvek lokální hustoty (objem dříví):
	
		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock', 'state variable', 'm3 o. b.', 'wood volume');
		
	--  Plošné domény pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	--  jednotku (m3 s k.), příspěvek lokální hustoty (wood volume) a verzi (neuvedena):
	
		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock', 'state variable', 'm3 o. b.', 'wood volume', 'unknown');
	
	--  Plošné domény pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	--  jednotku (m3 s k.), příspěvek lokální hustoty (wood volume), verzi (neuvedena) 
	--  a definiční variantu (harmonizovaný objem, včetně vršku, bez větví):

		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock', 'state variable', 'm3 o. b.', 
			'wood volume', 'unknown', 'harmonised volume, including stem top, without branches');
		
	--  Plošné domény pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	--  jednotku (m3 s k.), příspěvek lokální hustoty (wood volume), verzi (neuvedena),
	--  definiční variantu (harmonizovaný objem, včetně vršku, bez větví) a plošnou doménu ('přístupný a schůdný les')

		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock', 'state variable', 'm3 o. b.', 
			'wood volume', 'unknown', 'harmonised volume, including stem top, without branches', 'accessible forest');
	
	*/