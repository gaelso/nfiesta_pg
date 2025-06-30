--------------------------------------------------------------------------------;
--	fn_api_get_topic 
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_topic(int[], bool, int[]);
	
	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_topic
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
						nfiesta.cm_tvariable2topic	AS b 
				 	WHERE 
				 		(a.id = b.topic)
				) AS target_variable_ids,
				(
					SELECT 
						array_agg(DISTINCT b.target_variable ORDER BY b.target_variable) 
					FROM 
						nfiesta.cm_tvariable2topic	AS b 
				 	WHERE 
				 		(a.id = b.topic) AND
				        ((_target_variable_ids IS NULL) OR (b.target_variable = ANY(_target_variable_ids)))
				) AS selected_target_variable_ids
			FROM
				nfiesta.c_topic 					AS a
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

	COMMENT ON FUNCTION nfiesta.fn_api_get_topic(int[], bool, int[])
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