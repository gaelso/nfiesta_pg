--------------------------------------------------------------------------------;
--	fn_api_get_json_unit
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_json_unit(int,text,text,int[]);

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_json_unit
	(
		_topic_id 				int default null,
		_indicator_en 			text default null,
		_state_or_change_en 	text default null,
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
			WHERE ((_topic_id IS NULL) OR (_topic_id = a.topic))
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
				nfiesta.c_target_variable						AS a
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

	$function$
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER;

	COMMENT ON FUNCTION nfiesta.fn_api_get_json_unit(int,text,text,int[])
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

	*/