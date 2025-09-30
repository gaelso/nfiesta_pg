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
--	fn_api_get_olap_estimate
--------------------------------------------------------------------------------;
	
	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_olap_estimate();

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_olap_estimate
	(
		_numerator_target_variable_id 					int,
		_denominator_target_variable_id 				int 		DEFAULT NULL::int,		-- default 'estimate of total'
		_numerator_phase_estimate_type_id				int 		DEFAULT [1]::int,		-- default 'single-phase estimate'
		_denominator_phase_estimate_type_id				int 		DEFAULT [1]::int,		-- default 'single-phase estimate'
		_numerator_area_domain_id 						int			DEFAULT NULL::int,		-- default 'altogether' area domain
		_denominator_area_domain_id 					int 		DEFAULT NULL::int,		-- default 'altogether' area domain
		_numerator_sub_population_id 					int, 		DEFAULT NULL::int,		-- default 'altogether' subpopulation
		_denominator_sub_population_id 					int 		DEFAULT NULL::int,		-- default 'altogether' subpopulation
		_sub_population_subset 							boolean 	DEFAULT TRUE::boolean,	-- default true
		_estimation_period_ids 							int[]		DEFAULT NULL::int,		-- default value is specified in the database table column 'default_in_olap'
		_estimation_cell_collection_ids					int[]		DEFAULT NULL::int		-- the default collection is the one with the minimum number of estimation cells
		_is_latest										boolean 	DEFAULT TRUE::boolean 	-- default the latest estimate
	)
	RETURNS TABLE
	(
		----------------------------------------------------------------------------------------------------
		id													bigint,
		----------------------------------------------------------------------------------------------------
		estimation_period_id								int,
		estimation_cell_id									int,
		numerator_variable_id								int,
		denominator_variable_id								int,
		numerator_phase_estimate_type_id					int,
		denominator_phase_estimate_type_id					int,
		----------------------------------------------------------------------------------------------------	
		estimation_period_label_cs							varchar(200),
		estimation_period_label_en							varchar(200),
		estimation_period_description_cs					text,
		estimation_period_description_en					text,
		estimate_date_begin									date,
		estimate_date_end									date,
		----------------------------------------------------------------------------------------------------
		estimation_cell_label_cs,
		estimation_cell_label_en,
		estimation_cell_description_cs,
		estimation_cell_description_en,	
		estimation_cell_collection_id,				
		estimation_cell_collection_label_cs,
		estimation_cell_collection_label_en,
		estimation_cell_collection_description_cs,
		estimation_cell_collection_description_en,
		----------------------------------------------------------------------------------------------------		
		attribute_category_label_cs,
		attribute_category_label_en,
		attribute_category_description_cs,
		attribute_category_description_en,
		----------------------------------------------------------------------------------------------------
		numerator_phase_estimate_type_label_cs,
		numerator_phase_estimate_type_label_en,
		numerator_phase_estimate_type_description_cs,
		numerator_phase_estimate_type_description_en,
		----------------------------------------------------------------------------------------------------
		denominator_phase_estimate_type_label_cs,
		denominator_phase_estimate_type_label_en,
		denominator_phase_estimate_type_description_cs,
		denominator_phase_estimate_type_description_en,
		----------------------------------------------------------------------------------------------------
		numerator_total_estimate_conf_id,
		numerator_total_estimate_conf_name,
		numerator_panel_refyearset_group_id,
		numerator_panel_refyearset_group_label_cs,
		numerator_panel_refyearset_group_label_en,
		numerator_panel_refyearset_group_description_cs,
		numerator_panel_refyearset_group_description_en,
		numerator_panel_refyearset_groups_by_strata,
		numerator_force_synthetic,
		numerator_aux_conf_id,	
		numerator_estimate_conf_id,
		numerator_estimate_type_id,
		numerator_estimate_conf_executor,
		----------------------------------------------------------------------------------------------------
		denominator_total_estimate_conf_id,
		denominator_total_estimate_conf_name,
		denominator_panel_refyearset_group_id,
		denominator_panel_refyearset_group_label_cs,
		denominator_panel_refyearset_group_label_en,
		denominator_panel_refyearset_group_description_cs,
		denominator_panel_refyearset_group_description_en,
		denominator_panel_refyearset_groups_by_strata,
		denominator_force_synthetic,
		denominator_aux_conf_id,
		denominator_estimate_conf_id,
		denominator_estimate_type_id,
		denominator_estimate_conf_executor,
		----------------------------------------------------------------------------------------------------
		estimate_conf_id,
		estimate_type_id,
		estimate_conf_executor,
		----------------------------------------------------------------------------------------------------
		result_id,
		point_estimate,
		var_estimate,
		calc_started,
		calc_duration,
		extension_version,
		sampling_units,
		min_ssize,
		act_ssize,
		is_latest,
		calc_executor,
		----------------------------------------------------------------------------------------------------
		is_configured,
		is_calculated
		----------------------------------------------------------------------------------------------------
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$		
		-- Dimenze výpočetní období
		WITH		
		w_estimation_period AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.id  									AS estimation_period_id,
				----------------------------------------------------------------------------------------------------
				a.label									AS estimation_period_label_cs,
				a.label_en								AS estimation_period_label_en,
				a.description							AS estimation_period_description_cs,
				a.description_en						AS estimation_period_description_en,
				a.estimate_date_begin					AS estimate_date_begin,
				a.estimate_date_end						AS estimate_date_end
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.c_estimation_period				AS a
			WHERE
				((_estimation_period_ids IS NULL) AND (a.default_in_olap)) -- pokud není určeno jinak, načítají se defaultní 
			OR
				(a.id = ANY(_estimation_period_ids)))
		)
		-- SELECT * FROM w_estimation_period;

		-- Dimenze výpočetní buňka
		,w_estimation_cell AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.id 									AS estimation_cell_id,
				----------------------------------------------------------------------------------------------------
				a.label 								AS estimation_cell_label_cs,
				a.label_en 								AS estimation_cell_label_en,
				a.description 							AS estimation_cell_description_cs,
				a.description_en 						AS estimation_cell_description_en,
				----------------------------------------------------------------------------------------------------
				b.id 									AS estimation_cell_collection_id,
				b.label									AS estimation_cell_collection_label_cs,
				b.label_en								AS estimation_cell_collection_label_en,
				b.description							AS estimation_cell_collection_description_cs,
				b.description_en						AS estimation_cell_collection_description_en
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.c_estimation_cell 				AS a
				
			INNER JOIN
				nfiesta.c_estimation_cell_collection	AS b
			ON
				(a.estimation_cell_collection = b.id)
				
			WHERE
				((_estimation_cell_collection_ids IS NULL) OR
				(a.estimation_cell_collection = ANY(_estimation_cell_collection_ids)))
		)
		-- SELECT * FROM w_estimation_cell;

		-- Dimenze atributová kategorie
		,w_attribute_category AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.nominator_variable 	AS numerator_variable_id,
				a.denominator_variable 	AS denominator_variable_id,
				----------------------------------------------------------------------------------------------------
				a.label 				AS attribute_category_label_cs,
				a.label_en 				AS attribute_category_label_en,
				a.description			AS attribute_category_description_cs,
				a.description_en		AS attribute_category_description_en
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.fn_get_attribute_categories4target_variable(
					_numerator_target_variable_id, _numerator_area_domain_id, _numerator_sub_population_id, 
					_denominator_target_variable_id, _denominator_area_domain_id, _denominator_sub_population_id, 
					_sub_population_subset) AS a
		)
		-- SELECT * FROM w_attribute_category;
		
		-- Dimenze typ odhadu fáze - čitatele
		,w_numerator_phase_estimate_type AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.id					AS numerator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.label					AS numerator_phase_estimate_type_label_cs,
				a.label					AS numerator_phase_estimate_type_label_en,
				a.description			AS numerator_phase_estimate_type_description_cs,
				a.description			AS numerator_phase_estimate_type_description_en
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.c_phase_estimate_type AS a
			WHERE
				((_numerator_phase_estimate_type_id IS NULL) OR (a.id = ANY(_numerator_phase_estimate_type_id)))
		)
		-- SELECT * FROM w_numerator_phase_estimate_type;
	
		-- Dimenze typ odhadu fáze - jmenovatele
		,w_denominator_phase_estimate_type AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.id					AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.label					AS denominator_phase_estimate_type_label_cs,
				a.label					AS denominator_phase_estimate_type_label_en,
				a.description			AS denominator_phase_estimate_type_description_cs,
				a.description			AS denominator_phase_estimate_type_description_en
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.c_phase_estimate_type AS a
			WHERE
				((_denominator_phase_estimate_type_id IS NULL) OR (a.id = ANY(_denominator_phase_estimate_type_id)))
			AND
				(_denominator_target_variable_id IS NOT NULL) --> estimate is ratio
				
			UNION ALL
			SELECT
				----------------------------------------------------------------------------------------------------
				NULL::int			AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				NULL::varchar		AS denominator_phase_estimate_type_label_cs,
				NULL::varchar		AS denominator_phase_estimate_type_label_en,
				NULL::text			AS denominator_phase_estimate_type_description_cs,
				NULL::text			AS denominator_phase_estimate_type_description_en
				----------------------------------------------------------------------------------------------------
			WHERE 
				(_denominator_target_variable_id IS NULL) --> estimate is total
		)
		-- SELECT * FROM w_denominator_phase_estimate_type;
	
		-- Dimenze
		,w_dimension AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.estimation_period_id								AS estimation_period_id,
				b.estimation_cell_id								AS estimation_cell_id,
				c.numerator_variable_id								AS numerator_variable_id,
				c.denominator_variable_id							AS denominator_variable_id,
				d.numerator_phase_estimate_type_id					AS numerator_phase_estimate_type_id,
				e.denominator_phase_estimate_type_id				AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------	
				a.estimation_period_label_cs						AS estimation_period_label_cs,
				a.estimation_period_label_en						AS estimation_period_label_en,
				a.estimation_period_description_cs					AS estimation_period_description_cs,
				a.estimation_period_description_en					AS estimation_period_description_en,
				a.estimate_date_begin								AS estimate_date_begin,
				a.estimate_date_end									AS estimate_date_end,
				----------------------------------------------------------------------------------------------------
				b.estimation_cell_label_cs							AS estimation_cell_label_cs,
				b.estimation_cell_label_en							AS estimation_cell_label_en,
				b.estimation_cell_description_cs					AS estimation_cell_description_cs,
				b.estimation_cell_description_en					AS estimation_cell_description_en,	
				b.estimation_cell_collection_id						AS estimation_cell_collection_id,				
				b.estimation_cell_collection_label_cs				AS estimation_cell_collection_label_cs,
				b.estimation_cell_collection_label_en				AS estimation_cell_collection_label_en,
				b.estimation_cell_collection_description_cs			AS estimation_cell_collection_description_cs,
				b.estimation_cell_collection_description_en			AS estimation_cell_collection_description_en,
				----------------------------------------------------------------------------------------------------		
				c.attribute_category_label_cs						AS attribute_category_label_cs,
				c.attribute_category_label_en						AS attribute_category_label_en,
				c.attribute_category_description_cs					AS attribute_category_description_cs,
				c.attribute_category_description_en					AS attribute_category_description_en,
				----------------------------------------------------------------------------------------------------
				d.numerator_phase_estimate_type_label_cs			AS numerator_phase_estimate_type_label_cs,
				d.numerator_phase_estimate_type_label_en			AS numerator_phase_estimate_type_label_en,
				d.numerator_phase_estimate_type_description_cs		AS numerator_phase_estimate_type_description_cs,
				d.numerator_phase_estimate_type_description_en		AS numerator_phase_estimate_type_description_en,
				----------------------------------------------------------------------------------------------------
				e.denominator_phase_estimate_type_label_cs			AS denominator_phase_estimate_type_label_cs,
				e.denominator_phase_estimate_type_label_en			AS denominator_phase_estimate_type_label_en,
				e.denominator_phase_estimate_type_description_cs	AS denominator_phase_estimate_type_description_cs,
				e.denominator_phase_estimate_type_description_en	AS denominator_phase_estimate_type_description_en
				----------------------------------------------------------------------------------------------------
			FROM
				w_estimation_period 								AS a,
				w_estimation_cell									AS b,
				w_attribute_category								AS c,
				w_numerator_phase_estimate_type						AS d,
				w_denominator_phase_estimate_type					AS e
		)
		-- SELECT * FROM w_dimension;
		
		-- Konfigurace úhrnu čitatele
		,w_numerator_total_estimate_conf AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.estimation_period 					AS numerator_estimation_period_id,
				a.estimation_cell 						AS numerator_estimation_cell_id,
				a.variable 								AS numerator_variable_id,
				a.phase_estimate_type   				AS numerator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.id									AS numerator_total_estimate_conf_id,
				a.total_estimate_conf					AS numerator_total_estimate_conf_name,
				a.panel_refyearset_group 				AS numerator_panel_refyearset_group_id,
				b.label									AS numerator_panel_refyearset_group_label_cs,
				b.label_en								AS numerator_panel_refyearset_group_label_en,
				b.description 							AS numerator_panel_refyearset_group_description_cs,
				b.description_en 						AS numerator_panel_refyearset_group_description_en,
				a.panel_refyearset_groups_by_strata		AS numerator_panel_refyearset_groups_by_strata,
				a.force_synthetic						AS numerator_force_synthetic,
				a.aux_conf								AS numerator_aux_conf_id
				----------------------------------------------------------------------------------------------------
			FROM 
				nfiesta.t_total_estimate_conf 			AS a
				
			LEFT JOIN
				nfiesta.c_panel_refyearset_group 		AS b
			ON 
				(a.panel_refyearset_group = b.id)		
				
			WHERE 
				a.estimation_period IN (SELECT DISTINCT estimation_period_id FROM w_dimension) AND
				a.estimation_cell IN (SELECT DISTINCT estimation_cell_id FROM w_dimension) AND
				a.variable IN (SELECT DISTINCT numerator_variable_id FROM w_dimension) AND
				a.phase_estimate_type IN (SELECT DISTINCT numerator_phase_estimate_type_id FROM w_dimension)
		)
		-- SELECT * FROM w_numerator_total_estimate_conf;
	
		-- Konfigurace úhrnu jmenovatele
		,w_denominator_total_estimate_conf AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.estimation_period 					AS denominator_estimation_period_id,
				a.estimation_cell 						AS denominator_estimation_cell_id,
				a.variable 								AS denominator_variable_id,
				a.phase_estimate_type   				AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.id									AS denominator_total_estimate_conf_id,
				a.total_estimate_conf					AS denominator_total_estimate_conf_name,
				a.panel_refyearset_group 				AS denominator_panel_refyearset_group_id,
				b.label									AS denominator_panel_refyearset_group_label_cs,
				b.label_en								AS denominator_panel_refyearset_group_label_en,
				b.description 							AS denominator_panel_refyearset_group_description_cs,
				b.description_en 						AS denominator_panel_refyearset_group_description_en,
				a.panel_refyearset_groups_by_strata		AS denominator_panel_refyearset_groups_by_strata,
				a.force_synthetic						AS denominator_force_synthetic,
				a.aux_conf								AS denominator_aux_conf_id
				----------------------------------------------------------------------------------------------------
			FROM 
				nfiesta.t_total_estimate_conf 			AS a
				
			LEFT JOIN
				nfiesta.c_panel_refyearset_group 		AS b
			ON 
				(a.panel_refyearset_group = b.id)	
				
			WHERE 
				a.estimation_period IN (SELECT DISTINCT estimation_period_id FROM w_dimension) AND
				a.estimation_cell IN (SELECT DISTINCT estimation_cell_id FROM w_dimension) AND
				a.variable IN (SELECT DISTINCT denominator_variable_id FROM w_dimension) AND
				a.phase_estimate_type IN (SELECT DISTINCT denominator_phase_estimate_type_id FROM w_dimension)
		)
		-- SELECT * FROM w_denominator_total_estimate_conf;
		
		-- Konfigurace odhadu čitatele
		,w_numerator_estimate_conf AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				b.numerator_estimation_period_id 					AS numerator_estimation_period_id,
				b.numerator_estimation_cell_id 						AS numerator_estimation_cell_id,
				b.numerator_variable_id 							AS numerator_variable_id,
				b.numerator_phase_estimate_type_id   				AS numerator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				b.numerator_total_estimate_conf_id					AS numerator_total_estimate_conf_id,
				b.numerator_total_estimate_conf_name				AS numerator_total_estimate_conf_name,
				b.numerator_panel_refyearset_group_id 				AS numerator_panel_refyearset_group_id,
				b.numerator_panel_refyearset_group_label_cs			AS numerator_panel_refyearset_group_label_cs,
				b.numerator_panel_refyearset_group_label_en			AS numerator_panel_refyearset_group_label_en,
				b.numerator_panel_refyearset_group_description_cs 	AS numerator_panel_refyearset_group_description_cs,
				b.numerator_panel_refyearset_group_description_en 	AS numerator_panel_refyearset_group_description_en,
				b.numerator_panel_refyearset_groups_by_strata		AS numerator_panel_refyearset_groups_by_strata,
				b.numerator_force_synthetic							AS numerator_force_synthetic,
				b.numerator_aux_conf_id								AS numerator_aux_conf_id,
				----------------------------------------------------------------------------------------------------
				a.id												AS numerator_estimate_conf_id,
				a.estimate_type										AS numerator_estimate_type_id,
				a.executor 											AS numerator_estimate_conf_executor
				----------------------------------------------------------------------------------------------------
			FROM 
				nfiesta.t_estimate_conf 							AS a
				
			INNER JOIN 
				w_numerator_total_estimate_conf 					AS b
			ON 
				(a.total_estimate_conf = b.numerator_total_estimate_conf_id)
				
			WHERE
				(a.estimate_type = 1)
		)
		-- SELECT * FROM w_numerator_estimate_conf;
			
		-- Konfigurace odhadu jmenovatele
		,w_denominator_estimate_conf AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				b.denominator_estimation_period_id 					AS denominator_estimation_period_id,
				b.denominator_estimation_cell_id 					AS denominator_estimation_cell_id,
				b.denominator_variable_id 							AS denominator_variable_id,
				b.denominator_phase_estimate_type_id   				AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				b.denominator_total_estimate_conf_id				AS denominator_total_estimate_conf_id,
				b.denominator_total_estimate_conf_name				AS denominator_total_estimate_conf_name,
				b.denominator_panel_refyearset_group_id 			AS denominator_panel_refyearset_group_id,
				b.denominator_panel_refyearset_group_label_cs		AS denominator_panel_refyearset_group_label_cs,
				b.denominator_panel_refyearset_group_label_en		AS denominator_panel_refyearset_group_label_en,
				b.denominator_panel_refyearset_group_description_cs AS denominator_panel_refyearset_group_description_cs,
				b.denominator_panel_refyearset_group_description_en AS denominator_panel_refyearset_group_description_en,
				b.denominator_panel_refyearset_groups_by_strata		AS denominator_panel_refyearset_groups_by_strata,
				b.denominator_force_synthetic						AS denominator_force_synthetic,
				b.denominator_aux_conf_id							AS denominator_aux_conf_id,
				----------------------------------------------------------------------------------------------------
				a.id												AS denominator_estimate_conf_id,
				a.estimate_type										AS denominator_estimate_type_id,
				a.executor 											AS denominator_estimate_conf_executor
				----------------------------------------------------------------------------------------------------
			FROM 
				nfiesta.t_estimate_conf 							AS a
				
			INNER JOIN 
				w_denominator_total_estimate_conf 					AS b
			ON 
				(a.total_estimate_conf = b.denominator_total_estimate_conf_id)
				
			WHERE
				(a.estimate_type = 1)
		)
		-- SELECT * FROM w_denominator_estimate_conf;
		
		-- Konfigurace odhadu
		,w_configuration AS
		(
			-- Konfigurace odhadu podílu
			SELECT 
				----------------------------------------------------------------------------------------------------
				b.numerator_estimation_period_id 					AS numerator_estimation_period_id,
				c.denominator_estimation_period_id 					AS denominator_estimation_period_id,		
				b.numerator_estimation_cell_id 						AS numerator_estimation_cell_id,
				c.denominator_estimation_cell_id 					AS denominator_estimation_cell_id,		
				b.numerator_variable_id 							AS numerator_variable_id,
				c.denominator_variable_id 							AS denominator_variable_id,	
				b.numerator_phase_estimate_type_id   				AS numerator_phase_estimate_type_id,
				c.denominator_phase_estimate_type_id   				AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				b.numerator_total_estimate_conf_id					AS numerator_total_estimate_conf_id,
				b.numerator_total_estimate_conf_name				AS numerator_total_estimate_conf_name,
				b.numerator_panel_refyearset_group_id 				AS numerator_panel_refyearset_group_id,
				b.numerator_panel_refyearset_group_label_cs			AS numerator_panel_refyearset_group_label_cs,
				b.numerator_panel_refyearset_group_label_en			AS numerator_panel_refyearset_group_label_en,
				b.numerator_panel_refyearset_group_description_cs 	AS numerator_panel_refyearset_group_description_cs,
				b.numerator_panel_refyearset_group_description_en 	AS numerator_panel_refyearset_group_description_en,
				b.numerator_panel_refyearset_groups_by_strata		AS numerator_panel_refyearset_groups_by_strata,
				b.numerator_force_synthetic							AS numerator_force_synthetic,
				b.numerator_aux_conf_id								AS numerator_aux_conf_id,	
				b.numerator_estimate_conf_id						AS numerator_estimate_conf_id,
				b.numerator_estimate_type_id						AS numerator_estimate_type_id,
				b.numerator_estimate_conf_executor 					AS numerator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				c.denominator_total_estimate_conf_id				AS denominator_total_estimate_conf_id,
				c.denominator_total_estimate_conf_name				AS denominator_total_estimate_conf_name,
				c.denominator_panel_refyearset_group_id 			AS denominator_panel_refyearset_group_id,
				c.denominator_panel_refyearset_group_label_cs		AS denominator_panel_refyearset_group_label_cs,
				c.denominator_panel_refyearset_group_label_en		AS denominator_panel_refyearset_group_label_en,
				c.denominator_panel_refyearset_group_description_cs AS denominator_panel_refyearset_group_description_cs,
				c.denominator_panel_refyearset_group_description_en AS denominator_panel_refyearset_group_description_en,
				c.denominator_panel_refyearset_groups_by_strata		AS denominator_panel_refyearset_groups_by_strata,
				c.denominator_force_synthetic						AS denominator_force_synthetic,
				c.denominator_aux_conf_id							AS denominator_aux_conf_id,
				c.denominator_estimate_conf_id						AS denominator_estimate_conf_id,
				c.denominator_estimate_type_id						AS denominator_estimate_type_id,
				c.denominator_estimate_conf_executor 				AS denominator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.id												AS estimate_conf_id,
				a.estimate_type 									AS estimate_type_id,
				a.executor 											AS estimate_conf_executor
				----------------------------------------------------------------------------------------------------
			FROM 
				nfiesta.t_estimate_conf 							AS a
				
			INNER JOIN 
				w_numerator_estimate_conf 							AS b 
			ON 
				(a.total_estimate_conf = b.numerator_total_estimate_conf_id)
			
			INNER JOIN 
				w_denominator_estimate_conf 						AS c 
			ON 
				(a.denominator = c.denominator_total_estimate_conf_id)
			
			WHERE 
				(a.estimate_type = 2)
			AND
				(_denominator_target_variable_id IS NOT NULL) --> estimate is ratio
			
			-- Konfigurace odhadu úhrnu
			UNION ALL
			SELECT
				----------------------------------------------------------------------------------------------------
				a.numerator_estimation_period_id 					AS numerator_estimation_period_id,
				NULL::int											AS denominator_estimation_period_id,		
				a.numerator_estimation_cell_id 						AS numerator_estimation_cell_id,
				NULL::int											AS denominator_estimation_cell_id,		
				a.numerator_variable_id 							AS numerator_variable_id,
				NULL::int 											AS denominator_variable_id,	
				a.numerator_phase_estimate_type_id   				AS numerator_phase_estimate_type_id,
				NULL::int   										AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.numerator_total_estimate_conf_id					AS numerator_total_estimate_conf_id,
				a.numerator_total_estimate_conf_name				AS numerator_total_estimate_conf_name,
				a.numerator_panel_refyearset_group_id 				AS numerator_panel_refyearset_group_id,
				a.numerator_panel_refyearset_group_label_cs			AS numerator_panel_refyearset_group_label_cs,
				a.numerator_panel_refyearset_group_label_en			AS numerator_panel_refyearset_group_label_en,
				a.numerator_panel_refyearset_group_description_cs 	AS numerator_panel_refyearset_group_description_cs,
				a.numerator_panel_refyearset_group_description_en 	AS numerator_panel_refyearset_group_description_en,
				a.numerator_panel_refyearset_groups_by_strata		AS numerator_panel_refyearset_groups_by_strata,
				a.numerator_force_synthetic							AS numerator_force_synthetic,
				a.numerator_aux_conf_id								AS numerator_aux_conf_id,	
				a.numerator_estimate_conf_id						AS numerator_estimate_conf_id,
				a.numerator_estimate_type_id						AS numerator_estimate_type_id,
				a.numerator_estimate_conf_executor 					AS numerator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				NULL												AS denominator_total_estimate_conf_id,
				NULL												AS denominator_total_estimate_conf_name,
				NULL												AS denominator_panel_refyearset_group_id,
				NULL												AS denominator_panel_refyearset_group_label_cs,
				NULL												AS denominator_panel_refyearset_group_label_en,
				NULL 												AS denominator_panel_refyearset_group_description_cs,
				NULL 												AS denominator_panel_refyearset_group_description_en,
				NULL												AS denominator_panel_refyearset_groups_by_strata,
				NULL												AS denominator_force_synthetic,
				NULL												AS denominator_aux_conf_id,
				NULL												AS denominator_estimate_conf_id,
				NULL												AS denominator_estimate_type_id,
				NULL												AS denominator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.numerator_estimate_conf_id						AS estimate_conf_id,
				a.numerator_estimate_type_id 						AS estimate_type_id,
				a.numerator_estimate_conf_executor 					AS estimate_conf_executor
				----------------------------------------------------------------------------------------------------
			FROM 
				w_numerator_estimate_conf							AS a
			WHERE
				(_denominator_target_variable_id IS NULL) --> estimate is total
		)
		-- SELECT * FROM w_configuration;
	
		-- Výsledky odhadu
		,w_result AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.numerator_estimation_period_id 					AS numerator_estimation_period_id,
				a.denominator_estimation_period_id 					AS denominator_estimation_period_id,		
				a.numerator_estimation_cell_id 						AS numerator_estimation_cell_id,
				a.denominator_estimation_cell_id 					AS denominator_estimation_cell_id,		
				a.numerator_variable_id 							AS numerator_variable_id,
				a.denominator_variable_id 							AS denominator_variable_id,	
				a.numerator_phase_estimate_type_id   				AS numerator_phase_estimate_type_id,
				a.denominator_phase_estimate_type_id   				AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.numerator_total_estimate_conf_id					AS numerator_total_estimate_conf_id,
				a.numerator_total_estimate_conf_name				AS numerator_total_estimate_conf_name,
				a.numerator_panel_refyearset_group_id 				AS numerator_panel_refyearset_group_id,
				a.numerator_panel_refyearset_group_label_cs			AS numerator_panel_refyearset_group_label_cs,
				a.numerator_panel_refyearset_group_label_en			AS numerator_panel_refyearset_group_label_en,
				a.numerator_panel_refyearset_group_description_cs 	AS numerator_panel_refyearset_group_description_cs,
				a.numerator_panel_refyearset_group_description_en 	AS numerator_panel_refyearset_group_description_en,
				a.numerator_panel_refyearset_groups_by_strata		AS numerator_panel_refyearset_groups_by_strata,
				a.numerator_force_synthetic							AS numerator_force_synthetic,
				a.numerator_aux_conf_id								AS numerator_aux_conf_id,	
				a.numerator_estimate_conf_id						AS numerator_estimate_conf_id,
				a.numerator_estimate_type_id						AS numerator_estimate_type_id,
				a.numerator_estimate_conf_executor 					AS numerator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.denominator_total_estimate_conf_id				AS denominator_total_estimate_conf_id,
				a.denominator_total_estimate_conf_name				AS denominator_total_estimate_conf_name,
				a.denominator_panel_refyearset_group_id 			AS denominator_panel_refyearset_group_id,
				a.denominator_panel_refyearset_group_label_cs		AS denominator_panel_refyearset_group_label_cs,
				a.denominator_panel_refyearset_group_label_en		AS denominator_panel_refyearset_group_label_en,
				a.denominator_panel_refyearset_group_description_cs AS denominator_panel_refyearset_group_description_cs,
				a.denominator_panel_refyearset_group_description_en AS denominator_panel_refyearset_group_description_en,
				a.denominator_panel_refyearset_groups_by_strata		AS denominator_panel_refyearset_groups_by_strata,
				a.denominator_force_synthetic						AS denominator_force_synthetic,
				a.denominator_aux_conf_id							AS denominator_aux_conf_id,
				a.denominator_estimate_conf_id						AS denominator_estimate_conf_id,
				a.denominator_estimate_type_id						AS denominator_estimate_type_id,
				a.denominator_estimate_conf_executor 				AS denominator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.estimate_conf_id									AS estimate_conf_id,
				a.estimate_type_id 									AS estimate_type_id,
				a.estimate_conf_executor 							AS estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				b.id												AS result_id,
				b.point												AS point_estimate,
				b.var												AS var_estimate,
				b.calc_started										AS calc_started,
				b.calc_duration										AS calc_duration,
				b.extension_version									AS extension_version,
				b.sampling_units									AS sampling_units,
				b.min_ssize											AS min_ssize,
				b.act_ssize											AS act_ssize,
				b.is_latest											AS is_latest,
				b.executor											AS calc_executor
				----------------------------------------------------------------------------------------------------
			FROM
				w_configuration										AS a
			LEFT JOIN 
				nfiesta.t_result									AS b
			ON
				(a.estimate_conf_id = b.estimate_conf)
			WHERE 
				((_is_latest IS NULL) OR 	-- The null value indicates all estimates, including historical ones.
				 (b.is_latest = _is_latest))	
		)
		-- SELECT * FROM w_result;
		
		-- Výsledek uložené procedury
		,w_olap AS
		(
			SELECT 
				row_number() over()									AS id,
				----------------------------------------------------------------------------------------------------
				a.estimation_period_id								AS estimation_period_id,
				a.estimation_cell_id								AS estimation_cell_id,
				a.numerator_variable_id								AS numerator_variable_id,
				a.denominator_variable_id							AS denominator_variable_id,
				a.numerator_phase_estimate_type_id					AS numerator_phase_estimate_type_id,
				a.denominator_phase_estimate_type_id				AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------	
				a.estimation_period_label_cs						AS estimation_period_label_cs,
				a.estimation_period_label_en						AS estimation_period_label_en,
				a.estimation_period_description_cs					AS estimation_period_description_cs,
				a.estimation_period_description_en					AS estimation_period_description_en,
				a.estimate_date_begin								AS estimate_date_begin,
				a.estimate_date_end									AS estimate_date_end,
				----------------------------------------------------------------------------------------------------
				a.estimation_cell_label_cs							AS estimation_cell_label_cs,
				a.estimation_cell_label_en							AS estimation_cell_label_en,
				a.estimation_cell_description_cs					AS estimation_cell_description_cs,
				a.estimation_cell_description_en					AS estimation_cell_description_en,	
				a.estimation_cell_collection_id						AS estimation_cell_collection_id,				
				a.estimation_cell_collection_label_cs				AS estimation_cell_collection_label_cs,
				a.estimation_cell_collection_label_en				AS estimation_cell_collection_label_en,
				a.estimation_cell_collection_description_cs			AS estimation_cell_collection_description_cs,
				a.estimation_cell_collection_description_en			AS estimation_cell_collection_description_en,
				----------------------------------------------------------------------------------------------------		
				a.attribute_category_label_cs						AS attribute_category_label_cs,
				a.attribute_category_label_en						AS attribute_category_label_en,
				a.attribute_category_description_cs					AS attribute_category_description_cs,
				a.attribute_category_description_en					AS attribute_category_description_en,
				----------------------------------------------------------------------------------------------------
				a.numerator_phase_estimate_type_label_cs			AS numerator_phase_estimate_type_label_cs,
				a.numerator_phase_estimate_type_label_en			AS numerator_phase_estimate_type_label_en,
				a.numerator_phase_estimate_type_description_cs		AS numerator_phase_estimate_type_description_cs,
				a.numerator_phase_estimate_type_description_en		AS numerator_phase_estimate_type_description_en,
				----------------------------------------------------------------------------------------------------
				a.denominator_phase_estimate_type_label_cs			AS denominator_phase_estimate_type_label_cs,
				a.denominator_phase_estimate_type_label_en			AS denominator_phase_estimate_type_label_en,
				a.denominator_phase_estimate_type_description_cs	AS denominator_phase_estimate_type_description_cs,
				a.denominator_phase_estimate_type_description_en	AS denominator_phase_estimate_type_description_en,
				----------------------------------------------------------------------------------------------------
				b.numerator_total_estimate_conf_id					AS numerator_total_estimate_conf_id,
				b.numerator_total_estimate_conf_name				AS numerator_total_estimate_conf_name,
				b.numerator_panel_refyearset_group_id 				AS numerator_panel_refyearset_group_id,
				b.numerator_panel_refyearset_group_label_cs			AS numerator_panel_refyearset_group_label_cs,
				b.numerator_panel_refyearset_group_label_en			AS numerator_panel_refyearset_group_label_en,
				b.numerator_panel_refyearset_group_description_cs 	AS numerator_panel_refyearset_group_description_cs,
				b.numerator_panel_refyearset_group_description_en 	AS numerator_panel_refyearset_group_description_en,
				b.numerator_panel_refyearset_groups_by_strata		AS numerator_panel_refyearset_groups_by_strata,
				b.numerator_force_synthetic							AS numerator_force_synthetic,
				b.numerator_aux_conf_id								AS numerator_aux_conf_id,	
				b.numerator_estimate_conf_id						AS numerator_estimate_conf_id,
				b.numerator_estimate_type_id						AS numerator_estimate_type_id,
				b.numerator_estimate_conf_executor 					AS numerator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				b.denominator_total_estimate_conf_id				AS denominator_total_estimate_conf_id,
				b.denominator_total_estimate_conf_name				AS denominator_total_estimate_conf_name,
				b.denominator_panel_refyearset_group_id 			AS denominator_panel_refyearset_group_id,
				b.denominator_panel_refyearset_group_label_cs		AS denominator_panel_refyearset_group_label_cs,
				b.denominator_panel_refyearset_group_label_en		AS denominator_panel_refyearset_group_label_en,
				b.denominator_panel_refyearset_group_description_cs AS denominator_panel_refyearset_group_description_cs,
				b.denominator_panel_refyearset_group_description_en AS denominator_panel_refyearset_group_description_en,
				b.denominator_panel_refyearset_groups_by_strata		AS denominator_panel_refyearset_groups_by_strata,
				b.denominator_force_synthetic						AS denominator_force_synthetic,
				b.denominator_aux_conf_id							AS denominator_aux_conf_id,
				b.denominator_estimate_conf_id						AS denominator_estimate_conf_id,
				b.denominator_estimate_type_id						AS denominator_estimate_type_id,
				b.denominator_estimate_conf_executor 				AS denominator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				b.estimate_conf_id									AS estimate_conf_id,
				b.estimate_type_id 									AS estimate_type_id,
				b.estimate_conf_executor 							AS estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				b.result_id											AS result_id,
				b.point_estimate									AS point_estimate,
				b.var_estimate										AS var_estimate,
				b.calc_started										AS calc_started,
				b.calc_duration										AS calc_duration,
				b.extension_version									AS extension_version,
				b.sampling_units									AS sampling_units,
				b.min_ssize											AS min_ssize,
				b.act_ssize											AS act_ssize,
				b.is_latest											AS is_latest,
				b.calc_executor										AS calc_executor,
				----------------------------------------------------------------------------------------------------
				(b.estimate_conf_id IS NOT NULL)					AS is_configured,
				(b.result_id IS NOT NULL)							AS is_calculated
				----------------------------------------------------------------------------------------------------
			FROM 
				w_dimension											AS a
				
			LEFT JOIN
				w_result 											AS b
			ON
				(a.estimation_period_id = b.numerator_estimation_period_id)	AND
				
				(a.estimation_cell_id = b.numerator_estimation_cell_id)	AND 
				
				(a.numerator_variable_id = b.numerator_variable_id) AND 
				
				(((a.denominator_variable_id IS NULL) AND (b.denominator_variable_id IS NULL)) 
				OR (a.denominator_variable_id = b.denominator_variable_id)) AND 
				
				(a.numerator_phase_estimate_type_id = b.numerator_phase_estimate_type_id) AND	
				
				(((a.denominator_phase_estimate_type_id IS NULL) AND (b.denominator_phase_estimate_type_id IS NULL))
				OR (a.denominator_phase_estimate_type_id = b.denominator_phase_estimate_type_id))
		)
	
		SELECT * FROM w_olap;		
		$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_get_olap_estimate()
	IS 'Function returns a list of estimates.';