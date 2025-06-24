--------------------------------------------------------------------------------;
--	fn_api_get_topic
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_topic(bool);
	
	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_topic
	(
		_is_empty 		bool default null
	)
	RETURNS TABLE
	(
		id 				int,
		label_cs 		character varying(120),
		label_en 		character varying(120),
		description_cs 	text,
		description_en 	text,
		is_empty 		bool
	)
	AS
	$function$
	
		WITH cte_topic AS
		(
			SELECT 
				a.id							AS id,
				a.label     					AS label_cs,
				a.label_en						AS label_en,
				a.description					AS description_cs,	
				a.description_en 				AS description_en,
				NOT EXISTS (SELECT b.target_variable FROM nfiesta.cm_tvariable2topic AS b WHERE (a.id = b.topic)) AS is_empty
			FROM
				nfiesta.c_topic 				AS a
		)
		
		SELECT
			a.id, 
			a.label_cs, 
			a.label_en, 
			a.description_cs, 
			a.description_en, 
			a.is_empty
		FROM 
			cte_topic AS a
		WHERE 
			((_is_empty IS NULL) OR (a.is_empty = _is_empty))
		ORDER BY 
			a.id;
		
	$function$
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER;

	COMMENT ON FUNCTION nfiesta.fn_api_get_topic(bool)
	IS 'Function returns a list of topics.';
	
	/*
	
	-- Všechny tématické okruhy:
	
		SELECT * FROM nfiesta.fn_api_get_topic();

	-- Prázdné tématické okruhy:
	
		SELECT * FROM nfiesta.fn_api_get_topic(true);
	
	-- Tématické okruhy obsahující cílové proměnné:
	
		SELECT * FROM nfiesta.fn_api_get_topic(false);
		
	*/