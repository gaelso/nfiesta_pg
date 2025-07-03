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

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_json_indicator(int, int[], bool, int[], char(2));

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_json_indicator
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
				nfiesta.cm_tvariable2topic		AS a
			WHERE ((_topic_id IS NULL) OR (_topic_id = a.topic))
		)
		
		,cte_source AS
		(
			SELECT 
				a.id, 
				a.metadata 
			FROM 
				nfiesta.c_target_variable AS a 
			WHERE 
				NOT _etl
			
			UNION ALL 
			SELECT 
				b.id, 
				b.metadata 
			FROM 
				nfiesta.fn_etl_get_target_variable(_national_language::varchar, _etl_id) AS b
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

	COMMENT ON FUNCTION nfiesta.fn_api_get_json_indicator(int, int[], bool, int[], char(2))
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