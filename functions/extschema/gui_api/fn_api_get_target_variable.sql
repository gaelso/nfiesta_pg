--------------------------------------------------------------------------------;
--	fn_api_get_target_variable 
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_target_variable(int[]);
	
	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_target_variable
	(
		_id 								int[] default null
	)
	RETURNS TABLE
	(
		id 									int,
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
		ldsity_version_label_cs				text,
		ldsity_version_label_en				text,
		ldsity_version_description_cs		text,
		ldsity_version_description_en		text,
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
		population_description_en			text,
		metadata							json
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$
	
		WITH cte_indicator AS
		(
			SELECT
				a.label_cs			AS indicator_label_cs,
		    	a.label_en			AS indicator_label_en,
		    	a.description_cs	AS indicator_description_cs,
		    	a.description_en	AS indicator_description_en
		    FROM
				nfiesta.fn_api_get_json_indicator(null, _id) AS a
		)
		
		,cte_state_or_change AS
		(
			SELECT
				a.label_cs			AS state_or_change_label_cs,
		    	a.label_en			AS state_or_change_label_en,
		    	a.description_cs	AS state_or_change_description_cs,
		    	a.description_en	AS state_or_change_description_en
		    FROM
				nfiesta.fn_api_get_json_state_or_change(null, null, _id) AS a
		)
		
		,cte_unit AS
		(
			SELECT
				a.label_cs			AS unit_label_cs,
		    	a.label_en			AS unit_label_en,
		    	a.description_cs	AS unit_description_cs,
		    	a.description_en	AS unit_description_en
		    FROM
				nfiesta.fn_api_get_json_unit(null, null, null, _id) AS a
		)
		
		,cte_ldsity_object_type AS
		(
			SELECT
				a.label_cs			AS ldsity_object_type_label_cs,
		    	a.label_en			AS ldsity_object_type_label_en,
		    	a.description_cs	AS ldsity_object_type_description_cs,
		    	a.description_en	AS ldsity_object_type_description_en
		    FROM
				nfiesta.fn_api_get_json_ldsity_object_category(null, null, null, null, _id) AS a
		)
		
		,cte_ldsity_object AS
		(
			SELECT
				a.label_cs			AS ldsity_object_label_cs,
		    	a.label_en			AS ldsity_object_label_en,
		    	a.description_cs	AS ldsity_object_description_cs,
		    	a.description_en	AS ldsity_object_description_en
		    FROM
				nfiesta.fn_api_get_json_ldsity_object(null, null, null, null, _id) AS a
		)
			
		,cte_ldsity AS
		(
			SELECT
				a.label_cs			AS ldsity_label_cs,
		    	a.label_en			AS ldsity_label_en,
		    	a.description_cs	AS ldsity_description_cs,
		    	a.description_en	AS ldsity_description_en
		    FROM
				nfiesta.fn_api_get_json_ldsity(null, null, null, null, _id) AS a
		)
		
		,cte_ldsity_version AS
		(
			SELECT
				a.label_cs			AS ldsity_version_label_cs,
		    	a.label_en			AS ldsity_version_label_en,
		    	a.description_cs	AS ldsity_version_description_cs,
		    	a.description_en	AS ldsity_version_description_en
		    FROM
				nfiesta.fn_api_get_json_ldsity_version(null, null, null, null, null, _id) AS a
		)
		
		,cte_definition_variant AS
		(
			SELECT
				a.label_cs			AS definition_variant_label_cs,
		    	a.label_en			AS definition_variant_label_en,
		    	a.description_cs	AS definition_variant_description_cs,
		    	a.description_en	AS definition_variant_description_en
		    FROM
				nfiesta.fn_api_get_json_definition_variant(null, null, null, null, null, null, _id) AS a
		)
		
		,cte_area_domain AS
		(
			SELECT
				a.label_cs			AS area_domain_label_cs,
		    	a.label_en			AS area_domain_label_en,
		    	a.description_cs	AS area_domain_description_cs,
		    	a.description_en	AS area_domain_description_en
		    FROM
				nfiesta.fn_api_get_json_area_domain(null, null, null, null, null, null, null, _id) AS a
		)
		
		,cte_population AS
		(
			SELECT
				a.label_cs			AS population_label_cs,
		    	a.label_en			AS population_label_en,
		    	a.description_cs	AS population_description_cs,
		    	a.description_en	AS population_description_en
		    FROM
				nfiesta.fn_api_get_json_population(null, null, null, null, null, null, null, null, _id) AS a
		)
		
		SELECT
			a.id,
			b.indicator_label_cs,
			b.indicator_label_en,
			b.indicator_description_cs,
			b.indicator_description_en,
			c.state_or_change_label_cs,
			c.state_or_change_label_en,
			c.state_or_change_description_cs,
			c.state_or_change_description_en,
			d.unit_label_cs,
			d.unit_label_en,
			d.unit_description_cs,
			d.unit_description_en,
			e.ldsity_object_type_label_cs,
			e.ldsity_object_type_label_en,
			e.ldsity_object_type_description_cs,
			e.ldsity_object_type_description_en,
			f.ldsity_object_label_cs,
			f.ldsity_object_label_en,
			f.ldsity_object_description_cs,
			f.ldsity_object_description_en,
			g.ldsity_label_cs,
			g.ldsity_label_en,
			g.ldsity_description_cs,
			g.ldsity_description_en,
			h.ldsity_version_label_cs,
			h.ldsity_version_label_en,
			h.ldsity_version_description_cs,
			h.ldsity_version_description_en,
			i.definition_variant_label_cs,
			i.definition_variant_label_en,
			i.definition_variant_description_cs,
			i.definition_variant_description_en,
			j.area_domain_label_cs,
			j.area_domain_label_en,
			j.area_domain_description_cs,
			j.area_domain_description_en,
			k.population_label_cs,
			k.population_label_en,
			k.population_description_cs,
			k.population_description_en,
			a.metadata		
		FROM 
			nfiesta.c_target_variable		AS a,
			cte_indicator 					AS b,
			cte_state_or_change 			AS c,
			cte_unit						AS d,
			cte_ldsity_object_type 			AS e,
			cte_ldsity_object				AS f,
			cte_ldsity 						AS g,
			cte_ldsity_version 				AS h,
			cte_definition_variant 			AS i,
			cte_area_domain 				AS j,
			cte_population 					AS k		
		WHERE 
			(_id IS NULL) OR (a.id = ANY(_id))		
		ORDER BY 
			a.id;
		
	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_get_target_variable(int[])
	IS 'Function returns a list of target variables.';

	/*
	
	-- Všechny cílové proměnné:
	
		SELECT * FROM nfiesta.fn_api_get_target_variable();
		
		
	-- Vybrané cílové proměnné:
	
		SELECT * FROM nfiesta.fn_api_get_target_variable(array[1,2]);
		
	*/