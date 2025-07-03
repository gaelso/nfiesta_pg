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

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_json_ratio_unit(int);

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_json_ratio_unit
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
				nfiesta.fn_api_get_json_unit(null, null, null, array[_target_variable_id])	AS a,
				nfiesta.fn_api_get_json_unit() 												AS b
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
				nfiesta.fn_api_get_json_unit(null, null, null, array[_target_variable_id]) AS a
			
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

	COMMENT ON FUNCTION nfiesta.fn_api_get_json_ratio_unit(int)
	IS 'Function returns a list of ratio units from json metadata file for selected target variable.';
	
	/*
	
	-- Podílové jednotky pro cílovou proměnnou zásoba dříví:
	
		SELECT * FROM nfiesta.fn_api_get_json_ratio_unit(2);
		
	-- Čitatel:
		
		SELECT * FROM nfiesta.fn_api_get_json_unit(null, null, null, array[2]);
	
	-- Jmenovatel:
		
		SELECT * FROM nfiesta.fn_api_get_json_unit(null, null, null, array[1]);
			
	*/