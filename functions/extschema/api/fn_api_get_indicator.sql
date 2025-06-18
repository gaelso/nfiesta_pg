--------------------------------------------------------------------------------;
--	fn_api_get_indicator
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_indicator(int);

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_indicator(_topic_id int default null)
	RETURNS TABLE(
		id int,
		label_cs text,
		label_en text,
		description_cs text,
		description_en text,
		metadata json)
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
			
		SELECT
			a.id										AS id,
			a.metadata#>>'{cs,indicator,label}'			AS label_cs,
			a.metadata#>>'{en,indicator,label}'			AS label_en,
			a.metadata#>>'{cs,indicator,description}'	AS description_cs,
			a.metadata#>>'{en,indicator,description}'	AS description_en,
			a.metadata									AS metadata
		FROM 
			nfiesta.c_target_variable					AS a
		WHERE 
			(_topic_id IS NULL) OR 
			(a.id IN (SELECT b.target_variable_id FROM cte_target_variable_for_topic AS b));
	$function$
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER;

	COMMENT ON FUNCTION nfiesta.fn_api_get_indicator(int)
	IS 'Function returns a list of target variables for selected topic.';
	
/*
	-- Všechny cílové proměnné:
		SELECT * FROM nfiesta.fn_api_get_indicator();
		
	-- Cílové proměnné pro zvolený tématický okruh:
		SELECT * FROM nfiesta.fn_api_get_indicator(1);
*/