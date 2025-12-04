--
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
--	fn_api_get_list_of_estimation_cells
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_list_of_estimation_cells(int4[], bool);

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_list_of_estimation_cells
	(
		_estimation_cell_collection_ids						int4[]		DEFAULT NULL::int4[],
		_inside_strata										bool 		DEFAULT NULL
	)
	RETURNS TABLE
	(
		id													int4,
		label_cs											varchar(20),
		label_en											varchar(20),
		description_cs										text,
		description_en										text,
		estimation_cell_collection_id						int4,
		estimation_cell_collection_label_cs					varchar(120),
		estimation_cell_collection_label_en					varchar(120),
		estimation_cell_collection_description_cs			text,
		estimation_cell_collection_description_en			text,
		strata												int4[]
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$
	
		-- Defaultní kolekce výpočetních buněk určená databází
		WITH w_db_default_estimation_cell_collection AS
		(
			SELECT
				a.id										AS estimation_cell_collection_id
			FROM
				nfiesta.c_estimation_cell_collection		AS a
			WHERE
				a.default_in_olap
		)
		-- SELECT * FROM w_db_default_estimation_cell_collection;
		
		-- Defaultní kolekce výpočetních buněk určená nejmenším počtem výpočetních buněk
		,w_min_default_estimation_cell_collection AS
	    (
			SELECT
				a.estimation_cell_collection				AS estimation_cell_collection_id
			FROM
				nfiesta.c_estimation_cell					AS a
			GROUP BY
				a.estimation_cell_collection
			ORDER BY
				count(a.id) ASC
			LIMIT 1
		)
		-- SELECT * FROM w_min_default_estimation_cell_collection;
		
		-- Defaultní kolekce výpočetních buněk
		-- pokud není určena databází
		-- použije se kolekce s nejmenším počtem výpočetních buněk
		,w_default_estimation_cell_collection AS
		(
			SELECT
				a.estimation_cell_collection_id					AS estimation_cell_collection_id
			FROM
				w_db_default_estimation_cell_collection			AS a
			
			UNION ALL
			(
				SELECT
					b.estimation_cell_collection_id				AS estimation_cell_collection_id
				FROM
					w_min_default_estimation_cell_collection	AS b
				WHERE
					(SELECT NOT EXISTS
					(SELECT c.estimation_cell_collection_id FROM w_db_default_estimation_cell_collection AS c))
			)
		)
		-- SELECT * FROM w_default_estimation_cell_collection;

		,w_estimation_cell AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.id 										AS id,
				----------------------------------------------------------------------------------------------------
				a.label 									AS label_cs,
				a.label_en 									AS label_en,
				a.description 								AS description_cs,
				a.description_en 							AS description_en,
				----------------------------------------------------------------------------------------------------
				a.estimation_cell_collection 				AS estimation_cell_collection_id,
				b.label_cs									AS estimation_cell_collection_label_cs,
				b.label_en									AS estimation_cell_collection_label_en,
				b.description_cs							AS estimation_cell_collection_description_cs,
				b.description_en							AS estimation_cell_collection_description_en,
				-- b.number_of_estimation_cells				AS number_of_estimation_cells,
				-- b.number_of_estimation_cells_in_strata	AS number_of_estimation_cells_in_strata,
				-- b.use4estimates							AS use4estimates,
				-- b.default_in_olap						AS default_in_olap,
				-- b.is_used_as_param_area_type				AS is_used_as_param_area_type,
				----------------------------------------------------------------------------------------------------
				(	
					SELECT 
						array_agg(c.stratum ORDER BY c.stratum)
					FROM 
						nfiesta.t_stratum_in_estimation_cell AS c 
					WHERE 
						(c.estimation_cell = a.id)
				)											AS strata
			FROM
				nfiesta.c_estimation_cell 												AS a

			INNER JOIN
				nfiesta.fn_api_get_list_of_estimation_cell_collections(false, false)	AS b
			ON
				(a.estimation_cell_collection = b.id)

			WHERE
				-- Pokud není určeno jinak (_estimation_cell_collection_ids IS NULL), 
				-- načítají se výpočetní buňky náležející do defaultní kolekce
				((_estimation_cell_collection_ids IS NULL) AND
				  (a.estimation_cell_collection IN (SELECT b.estimation_cell_collection_id FROM w_default_estimation_cell_collection AS b)))
			OR
				(a.estimation_cell_collection = ANY(_estimation_cell_collection_ids))
		)
		-- SELECT * FROM w_estimation_cell;
		
		SELECT
			----------------------------------------------------------------------------------------------------
			a.id 										AS id,
			----------------------------------------------------------------------------------------------------
			a.label_cs 									AS label_cs,
			a.label_en 									AS label_en,
			a.description_cs							AS description_cs,
			a.description_en 							AS description_en,
			----------------------------------------------------------------------------------------------------
			a.estimation_cell_collection_id 			AS estimation_cell_collection_id,
			a.estimation_cell_collection_label_cs		AS estimation_cell_collection_label_cs,
			a.estimation_cell_collection_label_en		AS estimation_cell_collection_label_en,
			a.estimation_cell_collection_description_cs	AS estimation_cell_collection_description_cs,
			a.estimation_cell_collection_description_en	AS estimation_cell_collection_description_en,
			-- a.number_of_estimation_cells				AS number_of_estimation_cells,
			-- a.number_of_estimation_cells_in_strata	AS number_of_estimation_cells_in_strata,
			-- a.use4estimates							AS use4estimates,
			-- a.default_in_olap						AS default_in_olap,
			-- a.is_used_as_param_area_type				AS is_used_as_param_area_type,
			----------------------------------------------------------------------------------------------------
			a.strata									AS strata
		FROM 
			w_estimation_cell							AS a
		WHERE
			(_inside_strata IS NULL) OR
			( (NOT _inside_strata) AND ((a.strata IS NULL) OR (array_length(a.strata, 1) IS NULL)) ) OR
			( (_inside_strata) AND NOT ((a.strata IS NULL) OR (array_length(a.strata, 1) IS NULL)) );

	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_get_list_of_estimation_cells(int4[], bool) IS
	'The function returns table: '
	'id (estimation cell identifier), '
	'label_cs (estimation cell label in national language), '
	'label_en (estimation cell label in english), '
	'description_cs (estimation cell description in national language), '
	'description_en (estimation cell description in english), '
	'estimation_cell_collection_id (estimation cell collection identifier), '
	'estimation_cell_collection_label_cs (estimation cell collection label in national language), '
	'estimation_cell_collection_label_en (estimation cell collection label in english), '
	'estimation_cell_collection_description_cs (estimation cell collection description in national language), '
	'estimation_cell_collection_description_en (estimation cell collection description in english), '
	'strata (array of stratum identifiers covering estimation cell). '
	'Table contains estimation cells from selected estimation cell collections.'
	'Input argumets: '
	'_estimation_cell_collection_ids (is array of selected estimation cell collections identifiers, '
	'if is null then estimation cells comming from default estimation cell collections specified in database will be returned. ';
	

	/*

	-- Všechny výpočetní buňky v defaultní kolekci:

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cells();								-- 0.512s (1 row)
	

	-- Výpočetní buňky pokryté straty v defaultní kolekci:

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cells(NULL, true);						-- 1.60s (1 row)
	

	-- Výpočetní buňky bez strat v defaultní kolekci:

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cells(NULL, false);						-- 1.88s (0 rows)


	-- Všechny výpočetní buňky v kolekci výpočetních buněk NUTS1-1km:

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cells(array[4]);						-- 0.010s (64 row)
	

	-- Výpočetní buňky pokryté straty v kolekci výpočetních buněk NUTS1-1km:

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cells(array[4], true);					-- 0.012s (62 rows)
	

	-- Výpočetní buňky bez strat v kolekci výpočetních buněk NUTS1-1km:

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cells(array[4], false);					-- 0.009s (2 rows)

	*/