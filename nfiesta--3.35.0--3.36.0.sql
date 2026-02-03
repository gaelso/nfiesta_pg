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
--	Extenze nfiesta - change skript 3.36.0
--------------------------------------------------------------------------------;

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- <function function_name="fn_api_get_panel_refyearset_groups4stratum" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_panel_refyearset_groups4stratum.sql">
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
--	fn_api_get_panel_refyearset_groups4stratum
--------------------------------------------------------------------------------;

	-- ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_panel_refyearset_groups4stratum(int);

	-- ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_panel_refyearset_groups4stratum(int, bool);

	-- ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_panel_refyearset_groups4stratum(bool, int);

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_panel_refyearset_groups4stratum(int);

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_panel_refyearset_groups4stratum(int, bool);

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_panel_refyearset_groups4stratum(bool, int);

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_panel_refyearset_groups4stratum
	(
		_one_stratum			bool 	default null,
		_stratum_id 			int 	default null
	)
	RETURNS TABLE
	(
		panel_refyearset_group_id 					int,
		panel_refyearset_group_label 				varchar(200),
		panel_refyearset_group_label_en 			varchar(200),
		panel_refyearset_group_description 			text,
		panel_refyearset_group_description_en 		text,
		strata_ids									int[]
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	PARALLEL SAFE
	AS
	$function$

		WITH cte_panel_refyearset_group AS
		(
			SELECT
				a.id										AS id,
				a.label										AS label_cs,
				coalesce(a.label_en, a.label)				AS label_en,
				a.description								AS description_cs,
				coalesce(a.description_en, a.description)	AS description_en,
				c.stratum									AS stratum_id
			FROM
				nfiesta.c_panel_refyearset_group 	 		AS a
			INNER JOIN
				nfiesta.t_panel_refyearset_group 	 		AS b
			ON
				(a.id = b.panel_refyearset_group) AND
				-- if reference year set is NULL the group is used for auxiliaries
				(b.reference_year_set IS NOT NULL)
			INNER JOIN
				sdesign.t_panel								AS c
			ON
				(b.panel = c.id)
		)

		,cte_panel_refyearset_group_aggregated AS
		(
			SELECT
				a.id,
				a.label_cs,
				a.label_en,
				a.description_cs,
				a.description_en,
				array_agg(DISTINCT a.stratum_id ORDER BY a.stratum_id)	AS strata_ids
			FROM
				cte_panel_refyearset_group					AS a
			GROUP BY
				a.id,
				a.label_cs, a.label_en,
				a.description_cs, a.description_en
		)

		SELECT
			a.id,
			a.label_cs,
			a.label_en,
			a.description_cs,
			a.description_en,
			a.strata_ids
		FROM
			cte_panel_refyearset_group_aggregated 			AS a
		WHERE
		-- All panel reference year set groups
			((_one_stratum IS NULL) AND (_stratum_id IS NULL))
		OR
		-- All panel reference year set groups for selected stratum
			((_one_stratum IS NULL) AND (_stratum_id = ANY(a.strata_ids)))
		OR
		-- Simple panel reference year set groups
			((_one_stratum AND ((array_length(strata_ids,1) = 1))) AND (_stratum_id IS NULL))
		OR
		-- Simple panel reference year set groups for selected stratum
			((_one_stratum AND ((array_length(strata_ids,1) = 1))) AND (_stratum_id = ANY(a.strata_ids)))
		OR
		-- Compound panel reference year set groups
			(((NOT _one_stratum) AND ((array_length(strata_ids,1) <> 1))) AND (_stratum_id IS NULL))
		OR
		-- Compound panel reference year set groups for selected stratum
			(((NOT _one_stratum) AND ((array_length(strata_ids,1) <> 1))) AND (_stratum_id = ANY(a.strata_ids)))
		ORDER BY 
			a.id;

	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_get_panel_refyearset_groups4stratum(bool, int) IS
	'The function returns list of groups of panel and reference yearset combinations '
	'for the stratum identifier passed as input of the function.';

	/*

	-- All panel reference year set groups:

	SELECT * FROM nfiesta.fn_api_get_panel_refyearset_groups4stratum();
	
		-- 602 rows (0.014 seconds)


	-- All panel reference year set groups for selected stratum:

	SELECT * FROM nfiesta.fn_api_get_panel_refyearset_groups4stratum(null, 42);

		-- 23 rows (0.012 seconds)


	-- Simple panel reference year set groups for all strata:

	SELECT * FROM nfiesta.fn_api_get_panel_refyearset_groups4stratum(true, null);

		-- 152 rows (0.015 seconds)


	-- Simple panel reference year set groups for selected stratum:

	SELECT * FROM nfiesta.fn_api_get_panel_refyearset_groups4stratum(true, 42);

		-- 1 row (0.018 seconds)


 	-- Compound panel reference year set groups for all strata:

	SELECT * FROM nfiesta.fn_api_get_panel_refyearset_groups4stratum(false, null);

		-- 450 rows (0.024 seconds)


	-- Compound panel reference year set groups for selected stratum:

	SELECT * FROM nfiesta.fn_api_get_panel_refyearset_groups4stratum(false, 42);

		-- 22 rows (0.018 seconds)

	*/
-- </function>
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------;
--	fki__t_stratum_in_estimation_cell__c_estimation_cell
--------------------------------------------------------------------------------;

	DROP INDEX IF EXISTS nfiesta.fki__t_stratum_in_estimation_cell__c_estimation_cell;
	CREATE INDEX fki__t_stratum_in_estimation_cell__c_estimation_cell
		ON nfiesta.t_stratum_in_estimation_cell
		USING btree(estimation_cell);

	COMMENT ON INDEX nfiesta.fki__t_stratum_in_estimation_cell__c_estimation_cell
	IS 'Index přes cizí klíč fkey__t_stratum_in_estimation_cell__c_estimation_cell';

--------------------------------------------------------------------------------;
--	fki__c_estimation_cell__c_estimation_cell_collection
--------------------------------------------------------------------------------;

	DROP INDEX IF EXISTS nfiesta.fki__c_estimation_cell__c_estimation_cell_collection;
	CREATE INDEX fki__c_estimation_cell__c_estimation_cell_collection
		ON nfiesta.c_estimation_cell
		USING btree(estimation_cell_collection);

	COMMENT ON INDEX nfiesta.fki__c_estimation_cell__c_estimation_cell_collection
	IS 'Index přes cizí klíč fkey__c_estimation_cell__c_estimation_cell_collection';


---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- <function function_name="fn_api_get_list_of_estimation_cell_collections" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_list_of_estimation_cell_collections.sql">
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
--	fn_api_get_list_of_estimation_cell_collections
--------------------------------------------------------------------------------;

	-- ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_list_of_estimation_cell_collections();

	-- ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_list_of_estimation_cell_collections(bool, bool);

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_list_of_estimation_cell_collections();

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_list_of_estimation_cell_collections(bool, bool);

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_list_of_estimation_cell_collections
	(
		_get_num_of_ecells				bool		DEFAULT FALSE,
		_get_num_of_ecells_in_strata	bool		DEFAULT FALSE
	)
	RETURNS TABLE
	(
		id 										int4,
		label_cs 								varchar(120),
		label_en 								varchar(120),
		description_cs 							text,
		description_en 							text,
		number_of_estimation_cells				int8,
		number_of_estimation_cells_in_strata	int8,
		use4estimates							bool,
		default_in_olap							bool,
		is_used_as_param_area_type 				bool
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

		-- List of estimation cells identifiers found in any stratum
		WITH w_estimation_cells_in_strata AS
		(
			SELECT DISTINCT
				s.estimation_cell							AS id
			FROM
				nfiesta.t_stratum_in_estimation_cell 		AS s
		)

		-- Number of estimation cells in collection
		-- and number of estimation cells in collection found in any stratum
		,w_numbers_of_estimation_cells AS
		(
			SELECT
				a.estimation_cell_collection 				AS estimation_cell_collection_id,
				CASE WHEN _get_num_of_ecells
					THEN count(a.id)
					ELSE null
				END 										AS number_of_estimation_cells,
				CASE WHEN _get_num_of_ecells_in_strata
					THEN count(a.id)
						FILTER(WHERE b.id IS NOT NULL)
					ELSE null
				END											AS number_of_estimation_cells_in_strata
			FROM
				nfiesta.c_estimation_cell 					AS a
			LEFT JOIN
				w_estimation_cells_in_strata				AS b
			ON
				(a.id = b.id)
			GROUP BY
				a.estimation_cell_collection
		)

		SELECT
			a.id											AS id,
			a.label											AS label_cs,
			a.label_en										AS label_en,
			a.description									AS description_cs,
			a.description_en								AS description_en,
			b.number_of_estimation_cells					AS number_of_estimation_cells,
			b.number_of_estimation_cells_in_strata			AS number_of_estimation_cells_in_strata,
			a.use4estimates									AS use4estimates,
			a.default_in_olap								AS default_in_olap,
			coalesce(c.is_used_as_param_area_type, false)	AS is_used_as_param_area_type
		FROM
			nfiesta.c_estimation_cell_collection			AS a

		LEFT JOIN
			w_numbers_of_estimation_cells					AS b
		ON
			(a.id = b.estimation_cell_collection_id)

		-- If the estimation cell collection is used as a parameterization area type, then true, otherwise null.
		LEFT JOIN LATERAL
		(
			SELECT true 									AS is_used_as_param_area_type
			FROM
				nfiesta.c_estimation_cell 					AS ec
			INNER JOIN
				nfiesta.f_a_param_area 						AS pa
			ON
				(pa.estimation_cell = ec.id)
			WHERE
				(ec.estimation_cell_collection = a.id)
			LIMIT 1
		) 													AS c
		ON true

		ORDER BY
			a.id;

	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_get_list_of_estimation_cell_collections(bool, bool) IS
	'The function returns list of estimation cell collections in database as table: '
	'id (estimation cell collection identifier), '
	'label_cs (estimation cell collection label in national language), '
	'label_en (estimation cell collection label in english), '
	'description_cs (estimation cell collection description in national language), '
	'description_en (estimation cell collection description in english), '
	'number_of_estimation_cells (number of estimation cells in estimation cells collection), '
	'number_of_estimation_cells_in_strata (number of estimation cells in estimation cells collection inside any stratum), '
	'use4estimates (determines  wheather estimation cell collection can be used for estimates calculation), '
	'default_in_olap (determines  first estimation cell collection loaded when application for estimates calculation starts) '
	'is_used_as_param_area_type (determines  wheather estimation cell collection was used as parametrization area type). '
	'Input arguments: '
	'_get_num_of_ecells (determines wheather number of estimation cells in estimation cell collection will be calculated) '
	'_get_num_of_ecells_in_strata (determines wheather number of estimation cells in estimation cell collection inside any stratum will be calculated). ';


	/*

	-- Seznam kolekcí bez uvedení počtu výpočetních buněk v kolekci:

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cell_collections();									-- 0.611s (11 rows)

	-- Seznam kolekcí s uvedeným počtem výpočetních buněk v kolekci:

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cell_collections(true, false);						-- 0.653s (11 rows)

	-- Seznam kolekcí s uvedeným počtem výpočetních buněk v kolekci uvnitř strat:

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cell_collections(true, true);						-- 4.130s (11 rows)

	*/
-- </function>
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- <function function_name="fn_api_get_default_estimation_cell_collections" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_default_estimation_cell_collections.sql">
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
--	fn_api_get_default_estimation_cell_collections
--------------------------------------------------------------------------------;

	-- ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_default_estimation_cell_collections();

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_default_estimation_cell_collections();

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_default_estimation_cell_collections()
	RETURNS TABLE
	(
		id 										int4,
		label_cs 								varchar(120),
		label_en 								varchar(120),
		description_cs 							text,
		description_en 							text,
		use4estimates							bool,
		default_in_olap							bool
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

		-- Počet výpočetních buněk v kolekcích
		WITH w_estimation_cell_counts 					AS
		(
			SELECT
				a.estimation_cell_collection			AS estimation_cell_collection_id,
				COUNT(a.id) 							AS estimation_cell_count
			FROM
				nfiesta.c_estimation_cell				AS a
			GROUP BY
				a.estimation_cell_collection
		)

		-- Nejmenší počet výpočetních buněk v kolekcích
		,w_min_estimation_cell_count 					AS
		(
			SELECT
				MIN(a.estimation_cell_count)			AS min_estimation_cell_count
			FROM
				w_estimation_cell_counts				AS a
		)

		-- Defaultní kolekce výpočetních buněk určené nejmenším počtem výpočetních buněk
		,w_min_default_estimation_cell_collection AS
		(
			SELECT
				a.estimation_cell_collection_id			AS estimation_cell_collection_id
			FROM
				w_estimation_cell_counts				AS a
			INNER JOIN
				w_min_estimation_cell_count				AS b
			ON
				(a.estimation_cell_count = b.min_estimation_cell_count)
		)

		-- Defaultní kolekce výpočetních buněk určené databází
		,w_db_default_estimation_cell_collection 		AS
		(
			SELECT
				a.id									AS estimation_cell_collection_id
			FROM
				nfiesta.c_estimation_cell_collection	AS a
			WHERE
				a.default_in_olap
		)

		SELECT
			a.id 										AS id,
			a.label										AS label_cs,
			a.label_en									AS label_en,
			a.description								AS description_cs,
			a.description_en							AS description_en,
			a.use4estimates								AS use4estimates,
			a.default_in_olap							AS default_in_olap
		FROM
			nfiesta.c_estimation_cell_collection		AS a
		WHERE
		(
			-- Pokud existují defaultní kolekce výpočetních buněk určené databází, pak se použijí
			EXISTS (SELECT estimation_cell_collection_id FROM w_db_default_estimation_cell_collection) AND
			(id IN (SELECT estimation_cell_collection_id FROM w_db_default_estimation_cell_collection))
		)
		OR
		(
			-- Pokud neexistují defaultní kolekce výpočetních buněk určené databází,
			-- pak se použijí defaultní kolekce výpočetních buněk určené nejmenším počtem výpočetních buněk
			NOT EXISTS (SELECT estimation_cell_collection_id FROM w_db_default_estimation_cell_collection) AND
			(id IN (SELECT estimation_cell_collection_id FROM w_min_default_estimation_cell_collection))
		);

	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_get_default_estimation_cell_collections() IS
	'The function returns list of default estimation cell collections in database as table: '
	'id (estimation cell collection identifier), '
	'label_cs (estimation cell collection label in national language), '
	'label_en (estimation cell collection label in english), '
	'description_cs (estimation cell collection description in national language), '
	'description_en (estimation cell collection description in english), '
	'use4estimates (determines  wheather estimation cell collection can be used for estimates calculation), '
	'default_in_olap (determines  first estimation cell collection loaded when application for estimates calculation starts). '
	'As default estimations cell collections are returned estimation cells collection with value default_in_olap = true.  '
	'If no such estimation collection exists, then estimatimation cell collection with minimal number of estimation cells is returned. ';

	/*

	-- Defaultní kolekce výpočetních buněk:

	SELECT * FROM nfiesta.fn_api_get_default_estimation_cell_collections();									-- 0.006s (1 row)

	*/
-- </function>
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- <function function_name="fn_api_get_list_of_estimation_cells" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_list_of_estimation_cells.sql">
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

	-- ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_list_of_estimation_cells(int4[], bool);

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

		WITH w_estimation_cell AS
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
			(
				-- Pokud je zadaný seznam kolekcí výpočetních buněk,
				-- pak se vrátí výpočetní buňky ze zadaného seznamu
				(_estimation_cell_collection_ids IS NOT NULL) AND
				(a.estimation_cell_collection = ANY(_estimation_cell_collection_ids))
			)
			OR
			(
				-- Pokud není zadaný seznam kolekcí výpočetních buněk,
				-- pak se vrátí výpočetní buňky z defaultních kolekcí výpočetních buněk
				(_estimation_cell_collection_ids IS NULL) AND
				(a.estimation_cell_collection IN (
					SELECT b.id
					FROM nfiesta.fn_api_get_default_estimation_cell_collections() AS b))
			)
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
			(_inside_strata IS NULL)
		OR
			((NOT _inside_strata) AND ((a.strata IS NULL) OR (array_length(a.strata, 1) IS NULL)))
		OR
			((_inside_strata) AND NOT ((a.strata IS NULL) OR (array_length(a.strata, 1) IS NULL)));

	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_get_list_of_estimation_cells(int4[], bool) IS
	'The function returns list of estimation cells from selected estimation cell collections as table: '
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
	'Input argumets: '
	'_estimation_cell_collection_ids (is array of selected estimation cell collections identifiers, '
	'if is null then estimation cells comming from default estimation cell collections will be returned.) '
	'_inside_strata (null for all estimation cells, true for estimation cells covered by any stratum, false for estimation cells without strata). ';

	/*

	-- Všechny výpočetní buňky v defaultní kolekci:

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cells();								-- 0.490s (1 row)


	-- Výpočetní buňky pokryté straty v defaultní kolekci:

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cells(NULL, true);						-- 0.917s (1 row)


	-- Výpočetní buňky bez strat v defaultní kolekci:

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cells(NULL, false);						-- 0.855s (0 rows)


	-- Všechny výpočetní buňky v kolekci výpočetních buněk NUTS1-1km:

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cells(array[4]);						-- 0.010s (64 row)


	-- Výpočetní buňky pokryté straty v kolekci výpočetních buněk NUTS1-1km:

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cells(array[4], true);					-- 0.012s (62 rows)


	-- Výpočetní buňky bez strat v kolekci výpočetních buněk NUTS1-1km:

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cells(array[4], false);					-- 0.009s (2 rows)

	*/
-- </function>
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- <function function_name="fn_api_get_estimate_history" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_estimate_history.sql">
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
--	fn_api_get_estimate_history
--------------------------------------------------------------------------------;

	-- ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_estimate_history(int4[], bool, float8);

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_estimate_history(int4[], bool, float8);

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_estimate_history
	(
		_estimate_conf_ids		int4[],
		_is_latest				bool  		DEFAULT NULL,
		_alpha					float8		DEFAULT 0.05
	)
	RETURNS TABLE
	(
		id 						int4,
		estimate_conf_id		int4,
		point_estimate			float8,
		var_estimate			float8,
		std_estimate			float8,
		student_t_quantile		float8,
		confidence_interval		float8,
		lower_bound				float8,
		upper_bound				float8,
		calc_started			timestamptz,
		calc_duration			interval,
		extension_version		text,
		sampling_units			json,
		min_ssize				float8,
		act_ssize				int8,
		is_latest				bool,
		calc_executor			name
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$
		SELECT
			a.id																						AS id,
			a.estimate_conf																				AS estimate_conf_id,
			a.point																						AS point_estimate,
			a.var																						AS var_estimate,

			CASE
			WHEN (a.var < 0) THEN null::double precision
			ELSE sqrt(a.var)
			END																							AS std_estimate,

			nfiesta.fn_student_t_quantile((1.0-(0.5*_alpha)),a.act_ssize)								AS student_t_quantile,

			CASE WHEN (a.var < 0)
			THEN null::double precision
			ELSE sqrt(a.var)*nfiesta.fn_student_t_quantile((1.0-(0.5*_alpha)),a.act_ssize)
			END																							AS confidence_interval,

			CASE WHEN (a.var < 0)
			THEN null::double precision
			ELSE a.point-sqrt(a.var)*nfiesta.fn_student_t_quantile((1.0-(0.5*_alpha)),a.act_ssize)
			END																							AS lower_bound,

			CASE WHEN (a.var < 0)
			THEN null::double precision
			ELSE a.point+sqrt(a.var)*nfiesta.fn_student_t_quantile((1.0-(0.5*_alpha)),a.act_ssize)
			END																							AS upper_bound,

			a.calc_started																				AS calc_started,
			a.calc_duration																				AS calc_duration,
			a.extension_version																			AS extension_version,
			a.sampling_units																			AS sampling_units,
			a.min_ssize																					AS min_ssize,
			a.act_ssize																					AS act_ssize,
			a.is_latest																					AS is_latest,
			a.executor																					AS calc_executor
		FROM
			nfiesta.t_result																			AS a
		WHERE
			((_is_latest IS NULL) AND (a.estimate_conf = ANY(_estimate_conf_ids))) OR
			((_is_latest IS NOT NULL) AND (_is_latest = a.is_latest) AND (a.estimate_conf = ANY(_estimate_conf_ids)))
		ORDER BY
			a.estimate_conf ASC,
			a.calc_started DESC;
	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_get_estimate_history(int4[], bool, float8)
	IS 'Function returns history of estimates defined by _estimate_conf_ids.';

/*

	-- 	Aktuální záznam odhadu 451:

		SELECT * FROM nfiesta.fn_api_get_estimate_history(array[451]::int4[], true);

	-- 	Historické záznamy odhadu 451:

		SELECT * FROM nfiesta.fn_api_get_estimate_history(array[451]::int4[], false);

	-- 	Všechny záznamy odhadu 451:

		SELECT * FROM nfiesta.fn_api_get_estimate_history(array[451]::int4[]);


	-- 	Aktuální záznamy odhadů 451 a 453:

		SELECT * FROM nfiesta.fn_api_get_estimate_history(array[451,453]::int4[], true);

	-- 	Historické záznamy odhadů 451 a 453:

		SELECT * FROM nfiesta.fn_api_get_estimate_history(array[451,453]::int4[], false);

	-- 	Všechny záznamy odhadů 451 a 453:

		SELECT * FROM nfiesta.fn_api_get_estimate_history(array[451,453]::int4[]);


	-- 	Žádný záznam:

		SELECT * FROM nfiesta.fn_api_get_estimate_history(null);

*/
-- </function>
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- <function function_name="fn_api_get_olap_estimate" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_olap_estimate.sql">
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
--	fn_api_get_olap_estimate
--------------------------------------------------------------------------------;

	-- ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_olap_estimate(int4,int4,int4,int4,int4,int4,int4[],int4[],int4[],int4[],bool,bool,float8,float8,float8);

	-- ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_olap_estimate(int4,int4,int4,int4,int4,int4,int4[],int4[],int4[],int4[],bool,bool,bool,float8,float8,float8);

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_olap_estimate(int4,int4,int4,int4,int4,int4,int4[],int4[],int4[],int4[],bool,bool,float8,float8,float8);

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_olap_estimate(int4,int4,int4,int4,int4,int4,int4[],int4[],int4[],int4[],bool,bool,bool,float8,float8,float8);

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_olap_estimate
	(
		_numerator_target_variable_id 						int4,
		_denominator_target_variable_id 					int4 		DEFAULT NULL::int4,			-- default 'estimate of total'
		_numerator_area_domain_id 							int4		DEFAULT NULL::int4,			-- default 'altogether' area domain
		_denominator_area_domain_id 						int4 		DEFAULT NULL::int4,			-- default 'altogether' area domain
		_numerator_sub_population_id 						int4 		DEFAULT NULL::int4,			-- default 'altogether' subpopulation
		_denominator_sub_population_id 						int4 		DEFAULT NULL::int4,			-- default 'altogether' subpopulation
		_numerator_phase_estimate_type_id					int4[] 		DEFAULT NULL::int4[],		-- default 'single-phase estimate'
		_denominator_phase_estimate_type_id					int4[] 		DEFAULT NULL::int4[],		-- default 'single-phase estimate'
		_estimation_period_ids 								int4[]		DEFAULT NULL::int4[],		-- default value is specified in the database table column 'default_in_olap'
		_estimation_cell_collection_ids						int4[]		DEFAULT NULL::int4[],		-- the default collection is the one with the minimum number of estimation cells
		_sub_population_subset 								bool	 	DEFAULT TRUE::bool,			-- default true
		_estimation_cells_in_strata							bool		DEFAULT TRUE::bool,			-- default true - estimation cells only inside any stratum
		_is_latest											bool	 	DEFAULT TRUE::bool,	 		-- default the latest estimate
		_attr_additivity_limit								float8		DEFAULT 1E-08::float8,		-- NULL switch off attribute additivy check
		_geo_additivity_limit								float8		DEFAULT 1E-08::float8,		-- NULL switch off geographical additivy check
		_alpha												float8		DEFAULT 0.05				-- significance level
	)
	RETURNS TABLE
	(
		----------------------------------------------------------------------------------------------------
		id													int8,
		----------------------------------------------------------------------------------------------------
		estimation_period_id								int4,
		estimation_cell_id									int4,
		numerator_variable_id								int4,
		denominator_variable_id								int4,
		numerator_phase_estimate_type_id					int4,
		denominator_phase_estimate_type_id					int4,
		----------------------------------------------------------------------------------------------------
		estimation_period_label_cs							varchar(200),
		estimation_period_label_en							varchar(200),
		estimation_period_description_cs					text,
		estimation_period_description_en					text,
		estimate_date_begin									date,
		estimate_date_end									date,
		----------------------------------------------------------------------------------------------------
		estimation_cell_label_cs							varchar(20),
		estimation_cell_label_en							varchar(20),
		estimation_cell_description_cs						text,
		estimation_cell_description_en						text,
		estimation_cell_collection_id						int4,
		estimation_cell_collection_label_cs					varchar(120),
		estimation_cell_collection_label_en					varchar(120),
		estimation_cell_collection_description_cs			text,
		estimation_cell_collection_description_en			text,
		strata												int4[],
		----------------------------------------------------------------------------------------------------
		attribute_category_label_cs							varchar,
		attribute_category_label_en							varchar,
		attribute_category_description_cs					text,
		attribute_category_description_en					text,
		----------------------------------------------------------------------------------------------------
		numerator_phase_estimate_type_label_cs				varchar(120),
		numerator_phase_estimate_type_label_en				varchar(120),
		numerator_phase_estimate_type_description_cs		text,
		numerator_phase_estimate_type_description_en		text,
		----------------------------------------------------------------------------------------------------
		denominator_phase_estimate_type_label_cs			varchar(120),
		denominator_phase_estimate_type_label_en			varchar(120),
		denominator_phase_estimate_type_description_cs		text,
		denominator_phase_estimate_type_description_en		text,
		----------------------------------------------------------------------------------------------------
		numerator_total_estimate_conf_id					int4,
		numerator_total_estimate_conf_name					varchar(250),
		numerator_force_synthetic							bool,
		numerator_panel_refyearset_group_id					int4,
		numerator_panel_refyearset_group_label_cs			varchar(200),
		numerator_panel_refyearset_group_label_en			varchar(200),
		numerator_panel_refyearset_group_description_cs		text,
		numerator_panel_refyearset_group_description_en		text,
		numerator_aux_conf_id								int4,
		numerator_sigma										bool,
		numerator_model_id									int4,
		numerator_model_label_cs							varchar(200),
		numerator_model_label_en							varchar(200),
		numerator_model_description_cs						text,
		numerator_model_description_en						text,
		numerator_param_area_id								int4,
		numerator_param_area_label_cs						varchar(200),
		numerator_param_area_label_en						varchar(200),
		numerator_param_area_description_cs					text,
		numerator_param_area_description_en					text,
		numerator_param_area_type_id						int4,
		numerator_param_area_type_label_cs					varchar(200),
		numerator_param_area_type_label_en					varchar(200),
		numerator_param_area_type_description_cs			text,
		numerator_param_area_type_description_en			text,
		numerator_estimate_conf_id							int4,
		numerator_estimate_type_id							int4,
		numerator_estimate_conf_executor					name,
		----------------------------------------------------------------------------------------------------
		denominator_total_estimate_conf_id					int4,
		denominator_total_estimate_conf_name				varchar(250),
		denominator_force_synthetic							bool,
		denominator_panel_refyearset_group_id				int4,
		denominator_panel_refyearset_group_label_cs			varchar(200),
		denominator_panel_refyearset_group_label_en			varchar(200),
		denominator_panel_refyearset_group_description_cs	text,
		denominator_panel_refyearset_group_description_en	text,
		denominator_aux_conf_id								int4,
		denominator_sigma									bool,
		denominator_model_id								int4,
		denominator_model_label_cs							varchar(200),
		denominator_model_label_en							varchar(200),
		denominator_model_description_cs					text,
		denominator_model_description_en					text,
		denominator_param_area_id							int4,
		denominator_param_area_label_cs						varchar(200),
		denominator_param_area_label_en						varchar(200),
		denominator_param_area_description_cs				text,
		denominator_param_area_description_en				text,
		denominator_param_area_type_id						int4,
		denominator_param_area_type_label_cs				varchar(200),
		denominator_param_area_type_label_en				varchar(200),
		denominator_param_area_type_description_cs			text,
		denominator_param_area_type_description_en			text,
		denominator_estimate_conf_id						int4,
		denominator_estimate_type_id						int4,
		denominator_estimate_conf_executor					name,
		----------------------------------------------------------------------------------------------------
		estimate_conf_id									int4,
		estimate_type_id									int4,
		estimate_conf_executor								name,
		----------------------------------------------------------------------------------------------------
		result_id											int4,
		point_estimate										float8,
		var_estimate										float8,
		std_estimate										float8,
		student_t_quantile									float8,
		confidence_interval									float8,
		lower_bound											float8,
		upper_bound											float8,
		calc_started										timestamptz,
		calc_duration										interval(6),
		extension_version									text,
		sampling_units										json,
		min_ssize											float8,
		act_ssize											int8,
		is_latest											bool,
		calc_executor										name,
		----------------------------------------------------------------------------------------------------
		number_of_historical								int8,
		----------------------------------------------------------------------------------------------------
		estimate_conf_status_id								int4,
		estimate_conf_status_label_cs						varchar(50),
		estimate_conf_status_label_en						varchar(50),
		estimate_conf_status_description_cs					text,
		estimate_conf_status_description_en					text,
		is_configured										bool,
		is_calculated										bool,
		----------------------------------------------------------------------------------------------------
		additivity_id										int4,
		additivity_label_cs									varchar(50),
		additivity_label_en									varchar(50),
		additivity_description_cs							text,
		additivity_description_en							text,
		is_attr_additive									bool,
		is_geo_additive										bool,
		is_additive											bool,
		attr_diffs_downwards								float8[],
		attr_diffs_upwards									float8[],
		geo_diffs_downwards									float8[],
		geo_diffs_upwards									float8[]
		----------------------------------------------------------------------------------------------------
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

		-- Dimenze výpočetní období
		WITH w_estimation_period AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.id  									AS estimation_period_id,
				----------------------------------------------------------------------------------------------------
				a.label_cs								AS estimation_period_label_cs,
				a.label_en								AS estimation_period_label_en,
				a.description_cs						AS estimation_period_description_cs,
				a.description_en						AS estimation_period_description_en,
				a.estimate_date_begin					AS estimate_date_begin,
				a.estimate_date_end						AS estimate_date_end
				-- a.default_in_olap					AS default_in_olap
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.fn_api_get_list_of_estimation_periods() 				AS a
			WHERE
				-- Pokud není určeno jinak (NULL), načítají se výpočetní období označené v tabulce jako defaultní
				((_estimation_period_ids IS NULL) AND (a.default_in_olap))
			OR
				(a.id = ANY(_estimation_period_ids))
		)
		-- SELECT * FROM w_estimation_period;

		-- Dimenze výpočetní buňka
		,w_estimation_cell AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.id 											AS estimation_cell_id,
				----------------------------------------------------------------------------------------------------
				a.label_cs 										AS estimation_cell_label_cs,
				a.label_en 										AS estimation_cell_label_en,
				a.description_cs 								AS estimation_cell_description_cs,
				a.description_en 								AS estimation_cell_description_en,
				----------------------------------------------------------------------------------------------------
				a.estimation_cell_collection_id 				AS estimation_cell_collection_id,
				a.estimation_cell_collection_label_cs			AS estimation_cell_collection_label_cs,
				a.estimation_cell_collection_label_en			AS estimation_cell_collection_label_en,
				a.estimation_cell_collection_description_cs		AS estimation_cell_collection_description_cs,
				a.estimation_cell_collection_description_en		AS estimation_cell_collection_description_en,
				a.strata										AS strata
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.fn_api_get_list_of_estimation_cells(_estimation_cell_collection_ids, _estimation_cells_in_strata) AS a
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
				a.label_cs				AS numerator_phase_estimate_type_label_cs,
				a.label_en				AS numerator_phase_estimate_type_label_en,
				a.description_cs		AS numerator_phase_estimate_type_description_cs,
				a.description_en		AS numerator_phase_estimate_type_description_en
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.fn_api_get_list_of_phase_estimate_types() AS a
			WHERE
				-- Pokud není určeno jinak (NULL), je vybrán jednofázový odhad
				((_numerator_phase_estimate_type_id IS NULL) AND (a.id = ANY(array[1])))
			OR
				(a.id = ANY(_numerator_phase_estimate_type_id))
		)
		-- SELECT * FROM w_numerator_phase_estimate_type;

		-- Dimenze typ odhadu fáze - jmenovatele
		,w_denominator_phase_estimate_type AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.id					AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.label_cs				AS denominator_phase_estimate_type_label_cs,
				a.label_en				AS denominator_phase_estimate_type_label_en,
				a.description_cs		AS denominator_phase_estimate_type_description_cs,
				a.description_en		AS denominator_phase_estimate_type_description_en
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.fn_api_get_list_of_phase_estimate_types() AS a
			WHERE
				-- Pokud není určeno jinak (NULL), je vybrán jednofázový odhad
				(((_denominator_phase_estimate_type_id IS NULL) AND (a.id = ANY(array[1])))
				OR
				(a.id = ANY(_denominator_phase_estimate_type_id)))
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
				b.strata											AS strata,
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

		-- Stav odhadu
		,c_estimate_conf_status AS
		(
			SELECT
				100													::int4			AS id,
				'není provedena konfigurace odhadu'					::varchar(50)	AS label_cs,
				'missing estimate configuration'					::varchar(50)	AS label_en,
				'není provedena konfigurace odhadu'					::text			AS description_cs,
				'missing estimate configuration'					::text			AS description_en,
				false												::bool			AS is_configured,
				false												::bool			AS is_calculated
			UNION ALL SELECT
				200													::int4			AS id,
				'není vypočten odhad'								::varchar(50)	AS label_cs,
				'missing estimate calculation'						::varchar(50)	AS label_en,
				'není vypočten odhad'								::text			AS description_cs,
				'missing estimate calculation'						::text			AS description_en,
				true												::bool			AS is_configured,
				false												::bool			AS is_calculated
			UNION ALL SELECT
				300													::int4			AS id,
				'odhad byl vypočten'								::varchar(50)	AS label_cs,
				'estimate was calculated'							::varchar(50)	AS label_en,
				'odhad byl vypočten'								::text			AS description_cs,
				'estimate was calculated'							::text			AS description_en,
				true												::bool			AS is_configured,
				true												::bool			AS is_calculated
		)
		-- SELECT * FROM c_estimate_conf_status;

		-- Stav aditivity odhadu
		,c_estimate_additivity_status AS
		(
			SELECT
				100													::int4			AS id,
				'odhad je aditivní'									::varchar(50)	AS label_cs,
				'estimate is additive'								::varchar(50)	AS label_en,
				'odhad je aditivní'									::text			AS description_cs,
				'estimate is additive'								::text			AS description_en,
				true												::bool			AS is_attr_additive,
				true												::bool			AS is_geo_additive,
				true												::bool			AS is_additive
			UNION ALL SELECT
				200													::int4			AS id,
				'porušena atributová aditivita'						::varchar(50)	AS label_cs,
				'attribute additivity violated'						::varchar(50)	AS label_en,
				'porušena atributová aditivita'						::text			AS description_cs,
				'attribute additivity violated'						::text			AS description_en,
				false												::bool			AS is_attr_additive,
				true												::bool			AS is_geo_additive,
				false												::bool			AS is_additive
			UNION ALL SELECT
				300													::int4			AS id,
				'porušena geografická aditivita'					::varchar(50)	AS label_cs,
				'geographical additivity violated'					::varchar(50)	AS label_en,
				'porušena geografická aditivita'					::text			AS description_cs,
				'geographical additivity violated'					::text			AS description_en,
				true												::bool			AS is_attr_additive,
				false												::bool			AS is_geo_additive,
				false												::bool			AS is_additive
			UNION ALL SELECT
				400													::int4			AS id,
				'porušena atributová a geografická aditivita'		::varchar(50)	AS label_cs,
				'attribute and geographical additivity violated'	::varchar(50)	AS label_en,
				'porušena atributová a geografická aditivita'		::text			AS description_cs,
				'attribute and geographical additivity violated'	::text			AS description_en,
				false												::bool			AS is_attr_additive,
				false												::bool			AS is_geo_additive,
				false												::bool			AS is_additive
		)
		-- SELECT * FROM c_estimate_additivity_status;

		-- Konfigurace pomocné proměnné
		,w_aux_conf AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.id							AS aux_conf_id,
				-- a.description				AS aux_conf_description,
				a.sigma							AS sigma,
				-- a.panel_refyearset_group 	AS aux_conf_panel_refyearset_group_id,
				----------------------------------------------------------------------------------------------------
				a.model							AS model_id,
				b.label 						AS model_label_cs,
				b.label_en 						AS model_label_en,
				b.description 					AS model_description_cs,
				b.description_en 				AS model_description_en,
				----------------------------------------------------------------------------------------------------
				a.param_area					AS param_area_id,
				c.cell 							AS cell_id,  								-- gid from f_a_cell
				c.estimation_cell				AS estimation_cell_id,						-- id from c_estimation_cell
				c.label							AS param_area_label_cs,
				c.label_en 						AS param_area_label_en,
				c.description 					AS param_area_description_cs,
				c.description_en 				AS param_area_description_en,
				-- c.geom						AS param_area_geometry,
				----------------------------------------------------------------------------------------------------
				c.param_area_type 				AS param_area_type_id,
				d.label							AS param_area_type_label_cs,
				d.label_en 						AS param_area_type_label_en,
				d.description 					AS param_area_type_description_cs,
				d.description_en 				AS param_area_type_description_en
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.t_aux_conf 			AS a

			LEFT JOIN
				nfiesta.t_model 			AS b
			ON
				(a.model =  b.id)

			LEFT JOIN
				nfiesta.f_a_param_area		AS c
			ON
				(a.param_area = c.gid)

			LEFT JOIN
				nfiesta.c_param_area_type	AS d
			ON
				(c.param_area_type = d.id)

		)
		-- SELECT * FROM w_aux_conf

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
				a.force_synthetic						AS numerator_force_synthetic,
				-- a.panel_refyearset_groups_by_strata 	AS numerator_panel_refyearset_groups_by_strata,
				----------------------------------------------------------------------------------------------------
				a.panel_refyearset_group 				AS numerator_panel_refyearset_group_id,
				b.label									AS numerator_panel_refyearset_group_label_cs,
				b.label_en								AS numerator_panel_refyearset_group_label_en,
				b.description 							AS numerator_panel_refyearset_group_description_cs,
				b.description_en 						AS numerator_panel_refyearset_group_description_en,
				----------------------------------------------------------------------------------------------------
				a.aux_conf								AS numerator_aux_conf_id,
				-- c.aux_conf_description				AS numerator_aux_conf_description,
				c.sigma									AS numerator_sigma,
				-- c.aux_conf_panel_refyearset_group_id	AS numerator_aux_conf_panel_refyearset_group_id,
				----------------------------------------------------------------------------------------------------
				c.model_id								AS numerator_model_id,
				c.model_label_cs					    AS numerator_model_label_cs,
				c.model_label_en						AS numerator_model_label_en,
				c.model_description_cs 					AS numerator_model_description_cs,
				c.model_description_en 					AS numerator_model_description_en,
				----------------------------------------------------------------------------------------------------
				c.param_area_id							AS numerator_param_area_id,
				-- c.param_cell_id 						AS numerator_param_cell_id,  			-- gid from f_a_cell
				-- c.param_estimation_cell_id			AS numerator_param_estimation_cell_id,	-- id from c_estimation_cell
				c.param_area_label_cs					AS numerator_param_area_label_cs,
				c.param_area_label_en 					AS numerator_param_area_label_en,
				c.param_area_description_cs 			AS numerator_param_area_description_cs,
				c.param_area_description_en 			AS numerator_param_area_description_en,
				-- c.param_area_geometry				AS numerator_param_area_geometry,
				----------------------------------------------------------------------------------------------------
				c.param_area_type_id 					AS numerator_param_area_type_id,
				c.param_area_type_label_cs 				AS numerator_param_area_type_label_cs,
				c.param_area_type_label_en 				AS numerator_param_area_type_label_en,
				c.param_area_type_description_cs 		AS numerator_param_area_type_description_cs,
				c.param_area_type_description_en 		AS numerator_param_area_type_description_en
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.t_total_estimate_conf 			AS a

			LEFT JOIN
				nfiesta.c_panel_refyearset_group 		AS b
			ON
				(a.panel_refyearset_group = b.id)

			LEFT JOIN
				w_aux_conf								AS c
			ON
				(a.aux_conf = c.aux_conf_id)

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
				a.force_synthetic						AS denominator_force_synthetic,
				-- a.panel_refyearset_groups_by_strata 	AS denominator_panel_refyearset_groups_by_strata,
				----------------------------------------------------------------------------------------------------
				a.panel_refyearset_group 				AS denominator_panel_refyearset_group_id,
				b.label									AS denominator_panel_refyearset_group_label_cs,
				b.label_en								AS denominator_panel_refyearset_group_label_en,
				b.description 							AS denominator_panel_refyearset_group_description_cs,
				b.description_en 						AS denominator_panel_refyearset_group_description_en,
				----------------------------------------------------------------------------------------------------
				a.aux_conf								AS denominator_aux_conf_id,
				-- c.aux_conf_description				AS denominator_aux_conf_description,
				c.sigma									AS denominator_sigma,
				-- c.aux_conf_panel_refyearset_group_id	AS denominator_aux_conf_panel_refyearset_group_id,
				----------------------------------------------------------------------------------------------------
				c.model_id								AS denominator_model_id,
				c.model_label_cs 						AS denominator_model_label_cs,
				c.model_label_en 						AS denominator_model_label_en,
				c.model_description_cs 					AS denominator_model_description_cs,
				c.model_description_en 					AS denominator_model_description_en,
				----------------------------------------------------------------------------------------------------
				c.param_area_id							AS denominator_param_area_id,
				-- c.param_cell_id 						AS denominator_param_cell_id,  			-- gid from f_a_cell
				-- c.param_estimation_cell_id			AS denominator_param_estimation_cell_id,	-- id from c_estimation_cell
				c.param_area_label_cs					AS denominator_param_area_label_cs,
				c.param_area_label_en 					AS denominator_param_area_label_en,
				c.param_area_description_cs				AS denominator_param_area_description_cs,
				c.param_area_description_en 			AS denominator_param_area_description_en,
				-- c.param_area_geometry				AS denominator_param_area_geometry,
				----------------------------------------------------------------------------------------------------
				c.param_area_type_id 					AS denominator_param_area_type_id,
				c.param_area_type_label_cs				AS denominator_param_area_type_label_cs,
				c.param_area_type_label_en				AS denominator_param_area_type_label_en,
				c.param_area_type_description_cs 		AS denominator_param_area_type_description_cs,
				c.param_area_type_description_en 		AS denominator_param_area_type_description_en
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.t_total_estimate_conf 			AS a

			LEFT JOIN
				nfiesta.c_panel_refyearset_group 		AS b
			ON
				(a.panel_refyearset_group = b.id)

			LEFT JOIN
				w_aux_conf								AS c
			ON
				(a.aux_conf = c.aux_conf_id)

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
				b.numerator_estimation_period_id 						AS numerator_estimation_period_id,
				b.numerator_estimation_cell_id 							AS numerator_estimation_cell_id,
				b.numerator_variable_id 								AS numerator_variable_id,
				b.numerator_phase_estimate_type_id   					AS numerator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.total_estimate_conf 									AS numerator_total_estimate_conf_id,
				b.numerator_total_estimate_conf_name					AS numerator_total_estimate_conf_name,
				b.numerator_force_synthetic								AS numerator_force_synthetic,
				-- b.numerator_panel_refyearset_groups_by_strata 		AS numerator_panel_refyearset_groups_by_strata,
				b.numerator_panel_refyearset_group_id 					AS numerator_panel_refyearset_group_id,
				b.numerator_panel_refyearset_group_label_cs				AS numerator_panel_refyearset_group_label_cs,
				b.numerator_panel_refyearset_group_label_en				AS numerator_panel_refyearset_group_label_en,
				b.numerator_panel_refyearset_group_description_cs 		AS numerator_panel_refyearset_group_description_cs,
				b.numerator_panel_refyearset_group_description_en 		AS numerator_panel_refyearset_group_description_en,
				b.numerator_aux_conf_id									AS numerator_aux_conf_id,
				-- b.numerator_aux_conf_description						AS numerator_aux_conf_description,
				b.numerator_sigma										AS numerator_sigma,
				-- b.numerator_aux_conf_panel_refyearset_group_id 		AS numerator_aux_conf_panel_refyearset_group_id,
				b.numerator_model_id									AS numerator_model_id,
				b.numerator_model_label_cs 								AS numerator_model_label_cs,
				b.numerator_model_label_en 								AS numerator_model_label_en,
				b.numerator_model_description_cs 						AS numerator_model_description_cs,
				b.numerator_model_description_en 						AS numerator_model_description_en,
				b.numerator_param_area_id								AS numerator_param_area_id,
				-- b.numerator_param_cell_id 							AS numerator_param_cell_id,  			-- gid from f_a_cell
				-- b.param_area_code									AS numerator_param_estimation_cell_id,	-- id from c_estimation_cell
				b.numerator_param_area_label_cs							AS numerator_param_area_label_cs,
				b.numerator_param_area_label_en 						AS numerator_param_area_label_en,
				b.numerator_param_area_description_cs 					AS numerator_param_area_description_cs,
				b.numerator_param_area_description_en 					AS numerator_param_area_description_en,
				-- b.numerator_param_area_geometry						AS numerator_param_area_geometry,
				b.numerator_param_area_type_id 							AS numerator_param_area_type_id,
				b.numerator_param_area_type_label_cs 					AS numerator_param_area_type_label_cs,
				b.numerator_param_area_type_label_en 					AS numerator_param_area_type_label_en,
				b.numerator_param_area_type_description_cs 				AS numerator_param_area_type_description_cs,
				b.numerator_param_area_type_description_en 				AS numerator_param_area_type_description_en,
				----------------------------------------------------------------------------------------------------
				a.id													AS numerator_estimate_conf_id,
				a.estimate_type											AS numerator_estimate_type_id,
				a.executor 												AS numerator_estimate_conf_executor
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.t_estimate_conf 								AS a

			INNER JOIN
				w_numerator_total_estimate_conf 						AS b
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
				b.denominator_estimation_period_id 						AS denominator_estimation_period_id,
				b.denominator_estimation_cell_id 						AS denominator_estimation_cell_id,
				b.denominator_variable_id 								AS denominator_variable_id,
				b.denominator_phase_estimate_type_id   					AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.total_estimate_conf									AS denominator_total_estimate_conf_id,
				b.denominator_total_estimate_conf_name					AS denominator_total_estimate_conf_name,
				b.denominator_force_synthetic							AS denominator_force_synthetic,
				-- b.denominator_panel_refyearset_groups_by_strata 		AS denominator_panel_refyearset_groups_by_strata,
				b.denominator_panel_refyearset_group_id 				AS denominator_panel_refyearset_group_id,
				b.denominator_panel_refyearset_group_label_cs			AS denominator_panel_refyearset_group_label_cs,
				b.denominator_panel_refyearset_group_label_en			AS denominator_panel_refyearset_group_label_en,
				b.denominator_panel_refyearset_group_description_cs 	AS denominator_panel_refyearset_group_description_cs,
				b.denominator_panel_refyearset_group_description_en 	AS denominator_panel_refyearset_group_description_en,
				b.denominator_aux_conf_id								AS denominator_aux_conf_id,
				-- b.denominator_aux_conf_description					AS denominator_aux_conf_description,
				b.denominator_sigma										AS denominator_sigma,
				-- b.denominator_aux_conf_panel_refyearset_group_id 	AS denominator_aux_conf_panel_refyearset_group_id,
				b.denominator_model_id									AS denominator_model_id,
				b.denominator_model_label_cs 							AS denominator_model_label_cs,
				b.denominator_model_label_en 							AS denominator_model_label_en,
				b.denominator_model_description_cs 						AS denominator_model_description_cs,
				b.denominator_model_description_en 						AS denominator_model_description_en,
				b.denominator_param_area_id								AS denominator_param_area_id,
				-- b.denominator_param_cell_id 							AS denominator_param_cell_id,  				-- gid from f_a_cell
				-- b.denominator_param_estimation_cell_id				AS denominator_param_estimation_cell_id,	-- id from c_estimation_cell
				b.denominator_param_area_label_cs						AS denominator_param_area_label_cs,
				b.denominator_param_area_label_en 						AS denominator_param_area_label_en,
				b.denominator_param_area_description_cs 				AS denominator_param_area_description_cs,
				b.denominator_param_area_description_en 				AS denominator_param_area_description_en,
				-- b.denominator_param_area_geometry					AS denominator_param_area_geometry,
				b.denominator_param_area_type_id 						AS denominator_param_area_type_id,
				b.denominator_param_area_type_label_cs 					AS denominator_param_area_type_label_cs,
				b.denominator_param_area_type_label_en 					AS denominator_param_area_type_label_en,
				b.denominator_param_area_type_description_cs 			AS denominator_param_area_type_description_cs,
				b.denominator_param_area_type_description_en 			AS denominator_param_area_type_description_en,
				----------------------------------------------------------------------------------------------------
				a.id													AS denominator_estimate_conf_id,
				a.estimate_type											AS denominator_estimate_type_id,
				a.executor 												AS denominator_estimate_conf_executor
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.t_estimate_conf 								AS a

			INNER JOIN
				w_denominator_total_estimate_conf 						AS b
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
				b.numerator_estimation_period_id 						AS numerator_estimation_period_id,
				c.denominator_estimation_period_id 						AS denominator_estimation_period_id,
				b.numerator_estimation_cell_id 							AS numerator_estimation_cell_id,
				c.denominator_estimation_cell_id 						AS denominator_estimation_cell_id,
				b.numerator_variable_id 								AS numerator_variable_id,
				c.denominator_variable_id 								AS denominator_variable_id,
				b.numerator_phase_estimate_type_id   					AS numerator_phase_estimate_type_id,
				c.denominator_phase_estimate_type_id   					AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.total_estimate_conf									AS numerator_total_estimate_conf_id,
				b.numerator_total_estimate_conf_name					AS numerator_total_estimate_conf_name,
				b.numerator_force_synthetic								AS numerator_force_synthetic,
				-- b.numerator_panel_refyearset_groups_by_strata 		AS numerator_panel_refyearset_groups_by_strata,
				b.numerator_panel_refyearset_group_id 					AS numerator_panel_refyearset_group_id,
				b.numerator_panel_refyearset_group_label_cs				AS numerator_panel_refyearset_group_label_cs,
				b.numerator_panel_refyearset_group_label_en				AS numerator_panel_refyearset_group_label_en,
				b.numerator_panel_refyearset_group_description_cs 		AS numerator_panel_refyearset_group_description_cs,
				b.numerator_panel_refyearset_group_description_en 		AS numerator_panel_refyearset_group_description_en,
				b.numerator_aux_conf_id									AS numerator_aux_conf_id,
				-- b.numerator_aux_conf_description						AS numerator_aux_conf_description,
				b.numerator_sigma										AS numerator_sigma,
				-- b.numerator_aux_conf_panel_refyearset_group_id 		AS numerator_aux_conf_panel_refyearset_group_id,
				b.numerator_model_id									AS numerator_model_id,
				b.numerator_model_label_cs 								AS numerator_model_label_cs,
				b.numerator_model_label_en 								AS numerator_model_label_en,
				b.numerator_model_description_cs 						AS numerator_model_description_cs,
				b.numerator_model_description_en 						AS numerator_model_description_en,
				b.numerator_param_area_id								AS numerator_param_area_id,
				-- b.numerator_param_cell_id 							AS numerator_param_cell_id,  			-- gid from f_a_cell
				-- b.param_area_code									AS numerator_param_estimation_cell_id,	-- id from c_estimation_cell
				b.numerator_param_area_label_cs							AS numerator_param_area_label_cs,
				b.numerator_param_area_label_en 						AS numerator_param_area_label_en,
				b.numerator_param_area_description_cs 					AS numerator_param_area_description_cs,
				b.numerator_param_area_description_en 					AS numerator_param_area_description_en,
				-- b.numerator_param_area_geometry						AS numerator_param_area_geometry,
				b.numerator_param_area_type_id 							AS numerator_param_area_type_id,
				b.numerator_param_area_type_label_cs 					AS numerator_param_area_type_label_cs,
				b.numerator_param_area_type_label_en 					AS numerator_param_area_type_label_en,
				b.numerator_param_area_type_description_cs 				AS numerator_param_area_type_description_cs,
				b.numerator_param_area_type_description_en 				AS numerator_param_area_type_description_en,
				b.numerator_estimate_conf_id							AS numerator_estimate_conf_id,
				b.numerator_estimate_type_id							AS numerator_estimate_type_id,
				b.numerator_estimate_conf_executor 						AS numerator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.denominator											AS denominator_total_estimate_conf_id,
				c.denominator_total_estimate_conf_name					AS denominator_total_estimate_conf_name,
				c.denominator_force_synthetic							AS denominator_force_synthetic,
				-- c.denominator_panel_refyearset_groups_by_strata 		AS denominator_panel_refyearset_groups_by_strata,
				c.denominator_panel_refyearset_group_id 				AS denominator_panel_refyearset_group_id,
				c.denominator_panel_refyearset_group_label_cs			AS denominator_panel_refyearset_group_label_cs,
				c.denominator_panel_refyearset_group_label_en			AS denominator_panel_refyearset_group_label_en,
				c.denominator_panel_refyearset_group_description_cs 	AS denominator_panel_refyearset_group_description_cs,
				c.denominator_panel_refyearset_group_description_en 	AS denominator_panel_refyearset_group_description_en,
				c.denominator_aux_conf_id								AS denominator_aux_conf_id,
				-- c.denominator_aux_conf_description					AS denominator_aux_conf_description,
				c.denominator_sigma										AS denominator_sigma,
				-- c.denominator_aux_conf_panel_refyearset_group_id 	AS denominator_aux_conf_panel_refyearset_group_id,
				c.denominator_model_id									AS denominator_model_id,
				c.denominator_model_label_cs 							AS denominator_model_label_cs,
				c.denominator_model_label_en 							AS denominator_model_label_en,
				c.denominator_model_description_cs 						AS denominator_model_description_cs,
				c.denominator_model_description_en 						AS denominator_model_description_en,
				c.denominator_param_area_id								AS denominator_param_area_id,
				-- b.denominator_param_cell_id 							AS denominator_param_cell_id,  				-- gid from f_a_cell
				-- b.denominator_param_estimation_cell_id				AS denominator_param_estimation_cell_id,	-- id from c_estimation_cell
				c.denominator_param_area_label_cs						AS denominator_param_area_label_cs,
				c.denominator_param_area_label_en 						AS denominator_param_area_label_en,
				c.denominator_param_area_description_cs 				AS denominator_param_area_description_cs,
				c.denominator_param_area_description_en 				AS denominator_param_area_description_en,
				-- b.denominator_param_area_geometry					AS denominator_param_area_geometry,
				c.denominator_param_area_type_id 						AS denominator_param_area_type_id,
				c.denominator_param_area_type_label_cs 					AS denominator_param_area_type_label_cs,
				c.denominator_param_area_type_label_en 					AS denominator_param_area_type_label_en,
				c.denominator_param_area_type_description_cs 			AS denominator_param_area_type_description_cs,
				c.denominator_param_area_type_description_en 			AS denominator_param_area_type_description_en,
				c.denominator_estimate_conf_id							AS denominator_estimate_conf_id,
				c.denominator_estimate_type_id							AS denominator_estimate_type_id,
				c.denominator_estimate_conf_executor 					AS denominator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.id													AS estimate_conf_id,
				a.estimate_type 										AS estimate_type_id,
				a.executor 												AS estimate_conf_executor
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.t_estimate_conf 								AS a

			INNER JOIN
				w_numerator_estimate_conf 								AS b
			ON
				(a.total_estimate_conf = b.numerator_total_estimate_conf_id)

			INNER JOIN
				w_denominator_estimate_conf 							AS c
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
				a.numerator_estimation_period_id 						AS numerator_estimation_period_id,
				NULL::int4												AS denominator_estimation_period_id,
				a.numerator_estimation_cell_id 							AS numerator_estimation_cell_id,
				NULL::int4												AS denominator_estimation_cell_id,
				a.numerator_variable_id 								AS numerator_variable_id,
				NULL::int4 												AS denominator_variable_id,
				a.numerator_phase_estimate_type_id   					AS numerator_phase_estimate_type_id,
				NULL::int4  											AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.numerator_total_estimate_conf_id						AS numerator_total_estimate_conf_id,
				a.numerator_total_estimate_conf_name					AS numerator_total_estimate_conf_name,
				a.numerator_force_synthetic								AS numerator_force_synthetic,
				-- a.numerator_panel_refyearset_groups_by_strata 		AS numerator_panel_refyearset_groups_by_strata,
				a.numerator_panel_refyearset_group_id 					AS numerator_panel_refyearset_group_id,
				a.numerator_panel_refyearset_group_label_cs				AS numerator_panel_refyearset_group_label_cs,
				a.numerator_panel_refyearset_group_label_en				AS numerator_panel_refyearset_group_label_en,
				a.numerator_panel_refyearset_group_description_cs 		AS numerator_panel_refyearset_group_description_cs,
				a.numerator_panel_refyearset_group_description_en 		AS numerator_panel_refyearset_group_description_en,
				a.numerator_aux_conf_id									AS numerator_aux_conf_id,
				-- a.numerator_aux_conf_description						AS numerator_aux_conf_description,
				a.numerator_sigma										AS numerator_sigma,
				-- a.numerator_aux_conf_panel_refyearset_group_id 		AS numerator_aux_conf_panel_refyearset_group_id,
				a.numerator_model_id									AS numerator_model_id,
				a.numerator_model_label_cs 								AS numerator_model_label_cs,
				a.numerator_model_label_en 								AS numerator_model_label_en,
				a.numerator_model_description_cs 						AS numerator_model_description_cs,
				a.numerator_model_description_en 						AS numerator_model_description_en,
				a.numerator_param_area_id								AS numerator_param_area_id,
				-- a.numerator_param_cell_id 							AS numerator_param_cell_id,  			-- gid from f_a_cell
				-- a.param_area_code									AS numerator_param_estimation_cell_id,	-- id from c_estimation_cell
				a.numerator_param_area_label_cs							AS numerator_param_area_label_cs,
				a.numerator_param_area_label_en 						AS numerator_param_area_label_en,
				a.numerator_param_area_description_cs 					AS numerator_param_area_description_cs,
				a.numerator_param_area_description_en 					AS numerator_param_area_description_en,
				-- a.numerator_param_area_geometry						AS numerator_param_area_geometry,
				a.numerator_param_area_type_id 							AS numerator_param_area_type_id,
				a.numerator_param_area_type_label_cs 					AS numerator_param_area_type_label_cs,
				a.numerator_param_area_type_label_en 					AS numerator_param_area_type_label_en,
				a.numerator_param_area_type_description_cs 				AS numerator_param_area_type_description_cs,
				a.numerator_param_area_type_description_en 				AS numerator_param_area_type_description_en,
				a.numerator_estimate_conf_id							AS numerator_estimate_conf_id,
				a.numerator_estimate_type_id							AS numerator_estimate_type_id,
				a.numerator_estimate_conf_executor 						AS numerator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				NULL::int4												AS denominator_total_estimate_conf_id,
				NULL::varchar(250)										AS denominator_total_estimate_conf_name,
				NULL::bool												AS denominator_force_synthetic,
				-- NULL::_int4 											AS denominator_panel_refyearset_groups_by_strata,
				NULL::int4 												AS denominator_panel_refyearset_group_id,
				NULL::varchar(200)										AS denominator_panel_refyearset_group_label_cs,
				NULL::varchar(200)										AS denominator_panel_refyearset_group_label_en,
				NULL::text 												AS denominator_panel_refyearset_group_description_cs,
				NULL::text 												AS denominator_panel_refyearset_group_description_en,
				NULL::int4												AS denominator_aux_conf_id,
				-- NULL::text											AS denominator_aux_conf_description,
				NULL::bool												AS denominator_sigma,
				-- NULL::int4											AS denominator_aux_conf_panel_refyearset_group_id,
				NULL::int4												AS denominator_model_id,
				NULL::varchar(200)										AS denominator_model_label_cs,
				NULL::varchar(200)										AS denominator_model_label_en,
				NULL::text 												AS denominator_model_description_cs,
				NULL::text												AS denominator_model_description_en,
				NULL::int4												AS denominator_param_area_id,
				-- NULL::int4											AS denominator_param_cell_id,  				-- gid from f_a_cell
				-- NULL::varchar(100)									AS denominator_param_estimation_cell_id,	-- id from c_estimation_cell
				NULL::varchar(200)										AS denominator_param_area_label_cs,
				NULL::varchar(200)										AS denominator_param_area_label_en,
				NULL::text 												AS denominator_param_area_description_cs,
				NULL::text 												AS denominator_param_area_description_en,
				-- NULL::geometry(MULTIPOLYGON)							AS denominator_param_area_geometry,
				NULL::int4 												AS denominator_param_area_type_id,
				NULL::varchar(200) 										AS denominator_param_area_type_label_cs,
				NULL::varchar(200)										AS denominator_param_area_type_label_en,
				NULL::text 												AS denominator_param_area_type_description_cs,
				NULL::text 												AS denominator_param_area_type_description_en,
				NULL::int4												AS denominator_estimate_conf_id,
				NULL::int4												AS denominator_estimate_type_id,
				NULL::name												AS denominator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.numerator_estimate_conf_id							AS estimate_conf_id,
				a.numerator_estimate_type_id 							AS estimate_type_id,
				a.numerator_estimate_conf_executor 						AS estimate_conf_executor
				----------------------------------------------------------------------------------------------------
			FROM
				w_numerator_estimate_conf								AS a
			WHERE
				(_denominator_target_variable_id IS NULL) --> estimate is total
		)
		-- SELECT * FROM w_configuration;

		-- Všechny výsledky odhadu
		,w_all_result AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.numerator_estimation_period_id 						AS numerator_estimation_period_id,
				a.denominator_estimation_period_id 						AS denominator_estimation_period_id,
				a.numerator_estimation_cell_id 							AS numerator_estimation_cell_id,
				a.denominator_estimation_cell_id 						AS denominator_estimation_cell_id,
				a.numerator_variable_id 								AS numerator_variable_id,
				a.denominator_variable_id 								AS denominator_variable_id,
				a.numerator_phase_estimate_type_id   					AS numerator_phase_estimate_type_id,
				a.denominator_phase_estimate_type_id   					AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.numerator_total_estimate_conf_id						AS numerator_total_estimate_conf_id,
				a.numerator_total_estimate_conf_name					AS numerator_total_estimate_conf_name,
				a.numerator_force_synthetic								AS numerator_force_synthetic,
				-- a.numerator_panel_refyearset_groups_by_strata 		AS numerator_panel_refyearset_groups_by_strata,
				a.numerator_panel_refyearset_group_id 					AS numerator_panel_refyearset_group_id,
				a.numerator_panel_refyearset_group_label_cs				AS numerator_panel_refyearset_group_label_cs,
				a.numerator_panel_refyearset_group_label_en				AS numerator_panel_refyearset_group_label_en,
				a.numerator_panel_refyearset_group_description_cs 		AS numerator_panel_refyearset_group_description_cs,
				a.numerator_panel_refyearset_group_description_en 		AS numerator_panel_refyearset_group_description_en,
				a.numerator_aux_conf_id									AS numerator_aux_conf_id,
				-- a.numerator_aux_conf_description						AS numerator_aux_conf_description,
				a.numerator_sigma										AS numerator_sigma,
				-- a.numerator_aux_conf_panel_refyearset_group_id 		AS numerator_aux_conf_panel_refyearset_group_id,
				a.numerator_model_id									AS numerator_model_id,
				a.numerator_model_label_cs 								AS numerator_model_label_cs,
				a.numerator_model_label_en 								AS numerator_model_label_en,
				a.numerator_model_description_cs 						AS numerator_model_description_cs,
				a.numerator_model_description_en 						AS numerator_model_description_en,
				a.numerator_param_area_id								AS numerator_param_area_id,
				-- a.numerator_param_cell_id 							AS numerator_param_cell_id,  			-- gid from f_a_cell
				-- a.param_area_code									AS numerator_param_estimation_cell_id,	-- id from c_estimation_cell
				a.numerator_param_area_label_cs							AS numerator_param_area_label_cs,
				a.numerator_param_area_label_en 						AS numerator_param_area_label_en,
				a.numerator_param_area_description_cs 					AS numerator_param_area_description_cs,
				a.numerator_param_area_description_en 					AS numerator_param_area_description_en,
				-- a.numerator_param_area_geometry						AS numerator_param_area_geometry,
				a.numerator_param_area_type_id 							AS numerator_param_area_type_id,
				a.numerator_param_area_type_label_cs 					AS numerator_param_area_type_label_cs,
				a.numerator_param_area_type_label_en 					AS numerator_param_area_type_label_en,
				a.numerator_param_area_type_description_cs 				AS numerator_param_area_type_description_cs,
				a.numerator_param_area_type_description_en 				AS numerator_param_area_type_description_en,
				a.numerator_estimate_conf_id							AS numerator_estimate_conf_id,
				a.numerator_estimate_type_id							AS numerator_estimate_type_id,
				a.numerator_estimate_conf_executor 						AS numerator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.denominator_total_estimate_conf_id					AS denominator_total_estimate_conf_id,
				a.denominator_total_estimate_conf_name					AS denominator_total_estimate_conf_name,
				a.denominator_force_synthetic							AS denominator_force_synthetic,
				-- a.denominator_panel_refyearset_groups_by_strata 		AS denominator_panel_refyearset_groups_by_strata,
				a.denominator_panel_refyearset_group_id 				AS denominator_panel_refyearset_group_id,
				a.denominator_panel_refyearset_group_label_cs			AS denominator_panel_refyearset_group_label_cs,
				a.denominator_panel_refyearset_group_label_en			AS denominator_panel_refyearset_group_label_en,
				a.denominator_panel_refyearset_group_description_cs 	AS denominator_panel_refyearset_group_description_cs,
				a.denominator_panel_refyearset_group_description_en 	AS denominator_panel_refyearset_group_description_en,
				a.denominator_aux_conf_id								AS denominator_aux_conf_id,
				-- a.denominator_aux_conf_description					AS denominator_aux_conf_description,
				a.denominator_sigma										AS denominator_sigma,
				-- a.denominator_aux_conf_panel_refyearset_group_id 	AS denominator_aux_conf_panel_refyearset_group_id,
				a.denominator_model_id									AS denominator_model_id,
				a.denominator_model_label_cs 							AS denominator_model_label_cs,
				a.denominator_model_label_en 							AS denominator_model_label_en,
				a.denominator_model_description_cs 						AS denominator_model_description_cs,
				a.denominator_model_description_en 						AS denominator_model_description_en,
				a.denominator_param_area_id								AS denominator_param_area_id,
				-- a.denominator_param_cell_id 							AS denominator_param_cell_id,  				-- gid from f_a_cell
				-- a.denominator_param_estimation_cell_id				AS denominator_param_estimation_cell_id,	-- id from c_estimation_cell
				a.denominator_param_area_label_cs						AS denominator_param_area_label_cs,
				a.denominator_param_area_label_en 						AS denominator_param_area_label_en,
				a.denominator_param_area_description_cs 				AS denominator_param_area_description_cs,
				a.denominator_param_area_description_en 				AS denominator_param_area_description_en,
				-- a.denominator_param_area_geometry					AS denominator_param_area_geometry,
				a.denominator_param_area_type_id 						AS denominator_param_area_type_id,
				a.denominator_param_area_type_label_cs 					AS denominator_param_area_type_label_cs,
				a.denominator_param_area_type_label_en 					AS denominator_param_area_type_label_en,
				a.denominator_param_area_type_description_cs 			AS denominator_param_area_type_description_cs,
				a.denominator_param_area_type_description_en 			AS denominator_param_area_type_description_en,
				a.denominator_estimate_conf_id							AS denominator_estimate_conf_id,
				a.denominator_estimate_type_id							AS denominator_estimate_type_id,
				a.denominator_estimate_conf_executor 					AS denominator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.estimate_conf_id										AS estimate_conf_id,
				a.estimate_type_id 										AS estimate_type_id,
				a.estimate_conf_executor 								AS estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				b.id																						AS result_id,
				b.point																						AS point_estimate,
				b.var																						AS var_estimate,

				CASE
				WHEN (b.var < 0) THEN null::double precision
				ELSE sqrt(b.var)
				END																							AS std_estimate,

				nfiesta.fn_student_t_quantile((1.0-(0.5*_alpha)),b.act_ssize)								AS student_t_quantile,

				CASE WHEN (b.var < 0)
				THEN null::double precision
				ELSE sqrt(b.var)*nfiesta.fn_student_t_quantile((1.0-(0.5*_alpha)),b.act_ssize)
				END																							AS confidence_interval,

				CASE WHEN (b.var < 0)
				THEN null::double precision
				ELSE b.point-sqrt(b.var)*nfiesta.fn_student_t_quantile((1.0-(0.5*_alpha)),b.act_ssize)
				END																							AS lower_bound,

				CASE WHEN (b.var < 0)
				THEN null::double precision
				ELSE b.point+sqrt(b.var)*nfiesta.fn_student_t_quantile((1.0-(0.5*_alpha)),b.act_ssize)
				END																							AS upper_bound,

				b.calc_started																				AS calc_started,
				b.calc_duration																				AS calc_duration,
				b.extension_version																			AS extension_version,
				b.sampling_units																			AS sampling_units,
				b.min_ssize																					AS min_ssize,
				b.act_ssize																					AS act_ssize,
				b.is_latest																					AS is_latest,
				b.executor																					AS calc_executor,
				----------------------------------------------------------------------------------------------------
				count(b.id) FILTER (WHERE b.is_latest = false) OVER (PARTITION BY b.estimate_conf)			AS number_of_historical
			FROM
				w_configuration										AS a
			LEFT JOIN
				nfiesta.t_result									AS b
			ON
				(a.estimate_conf_id = b.estimate_conf)
		)
		-- SELECT * FROM w_all_result;

		-- Výsledky odhadu
		,w_result AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.numerator_estimation_period_id 						AS numerator_estimation_period_id,
				a.denominator_estimation_period_id 						AS denominator_estimation_period_id,
				a.numerator_estimation_cell_id 							AS numerator_estimation_cell_id,
				a.denominator_estimation_cell_id 						AS denominator_estimation_cell_id,
				a.numerator_variable_id 								AS numerator_variable_id,
				a.denominator_variable_id 								AS denominator_variable_id,
				a.numerator_phase_estimate_type_id   					AS numerator_phase_estimate_type_id,
				a.denominator_phase_estimate_type_id   					AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.numerator_total_estimate_conf_id						AS numerator_total_estimate_conf_id,
				a.numerator_total_estimate_conf_name					AS numerator_total_estimate_conf_name,
				a.numerator_force_synthetic								AS numerator_force_synthetic,
				-- a.numerator_panel_refyearset_groups_by_strata 		AS numerator_panel_refyearset_groups_by_strata,
				a.numerator_panel_refyearset_group_id 					AS numerator_panel_refyearset_group_id,
				a.numerator_panel_refyearset_group_label_cs				AS numerator_panel_refyearset_group_label_cs,
				a.numerator_panel_refyearset_group_label_en				AS numerator_panel_refyearset_group_label_en,
				a.numerator_panel_refyearset_group_description_cs 		AS numerator_panel_refyearset_group_description_cs,
				a.numerator_panel_refyearset_group_description_en 		AS numerator_panel_refyearset_group_description_en,
				a.numerator_aux_conf_id									AS numerator_aux_conf_id,
				-- a.numerator_aux_conf_description						AS numerator_aux_conf_description,
				a.numerator_sigma										AS numerator_sigma,
				-- a.numerator_aux_conf_panel_refyearset_group_id 		AS numerator_aux_conf_panel_refyearset_group_id,
				a.numerator_model_id									AS numerator_model_id,
				a.numerator_model_label_cs 								AS numerator_model_label_cs,
				a.numerator_model_label_en 								AS numerator_model_label_en,
				a.numerator_model_description_cs 						AS numerator_model_description_cs,
				a.numerator_model_description_en 						AS numerator_model_description_en,
				a.numerator_param_area_id								AS numerator_param_area_id,
				-- a.numerator_param_cell_id 							AS numerator_param_cell_id,  			-- gid from f_a_cell
				-- a.param_area_code									AS numerator_param_estimation_cell_id,	-- id from c_estimation_cell
				a.numerator_param_area_label_cs							AS numerator_param_area_label_cs,
				a.numerator_param_area_label_en 						AS numerator_param_area_label_en,
				a.numerator_param_area_description_cs 					AS numerator_param_area_description_cs,
				a.numerator_param_area_description_en 					AS numerator_param_area_description_en,
				-- a.numerator_param_area_geometry						AS numerator_param_area_geometry,
				a.numerator_param_area_type_id 							AS numerator_param_area_type_id,
				a.numerator_param_area_type_label_cs 					AS numerator_param_area_type_label_cs,
				a.numerator_param_area_type_label_en 					AS numerator_param_area_type_label_en,
				a.numerator_param_area_type_description_cs 				AS numerator_param_area_type_description_cs,
				a.numerator_param_area_type_description_en 				AS numerator_param_area_type_description_en,
				a.numerator_estimate_conf_id							AS numerator_estimate_conf_id,
				a.numerator_estimate_type_id							AS numerator_estimate_type_id,
				a.numerator_estimate_conf_executor 						AS numerator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.denominator_total_estimate_conf_id					AS denominator_total_estimate_conf_id,
				a.denominator_total_estimate_conf_name					AS denominator_total_estimate_conf_name,
				a.denominator_force_synthetic							AS denominator_force_synthetic,
				-- a.denominator_panel_refyearset_groups_by_strata 		AS denominator_panel_refyearset_groups_by_strata,
				a.denominator_panel_refyearset_group_id 				AS denominator_panel_refyearset_group_id,
				a.denominator_panel_refyearset_group_label_cs			AS denominator_panel_refyearset_group_label_cs,
				a.denominator_panel_refyearset_group_label_en			AS denominator_panel_refyearset_group_label_en,
				a.denominator_panel_refyearset_group_description_cs 	AS denominator_panel_refyearset_group_description_cs,
				a.denominator_panel_refyearset_group_description_en 	AS denominator_panel_refyearset_group_description_en,
				a.denominator_aux_conf_id								AS denominator_aux_conf_id,
				-- a.denominator_aux_conf_description					AS denominator_aux_conf_description,
				a.denominator_sigma										AS denominator_sigma,
				-- a.denominator_aux_conf_panel_refyearset_group_id 	AS denominator_aux_conf_panel_refyearset_group_id,
				a.denominator_model_id									AS denominator_model_id,
				a.denominator_model_label_cs 							AS denominator_model_label_cs,
				a.denominator_model_label_en 							AS denominator_model_label_en,
				a.denominator_model_description_cs 						AS denominator_model_description_cs,
				a.denominator_model_description_en 						AS denominator_model_description_en,
				a.denominator_param_area_id								AS denominator_param_area_id,
				-- a.denominator_param_cell_id 							AS denominator_param_cell_id,  				-- gid from f_a_cell
				-- a.denominator_param_estimation_cell_id				AS denominator_param_estimation_cell_id,	-- id from c_estimation_cell
				a.denominator_param_area_label_cs						AS denominator_param_area_label_cs,
				a.denominator_param_area_label_en 						AS denominator_param_area_label_en,
				a.denominator_param_area_description_cs 				AS denominator_param_area_description_cs,
				a.denominator_param_area_description_en 				AS denominator_param_area_description_en,
				-- a.denominator_param_area_geometry					AS denominator_param_area_geometry,
				a.denominator_param_area_type_id 						AS denominator_param_area_type_id,
				a.denominator_param_area_type_label_cs 					AS denominator_param_area_type_label_cs,
				a.denominator_param_area_type_label_en 					AS denominator_param_area_type_label_en,
				a.denominator_param_area_type_description_cs 			AS denominator_param_area_type_description_cs,
				a.denominator_param_area_type_description_en 			AS denominator_param_area_type_description_en,
				a.denominator_estimate_conf_id							AS denominator_estimate_conf_id,
				a.denominator_estimate_type_id							AS denominator_estimate_type_id,
				a.denominator_estimate_conf_executor 					AS denominator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.estimate_conf_id										AS estimate_conf_id,
				a.estimate_type_id 										AS estimate_type_id,
				a.estimate_conf_executor 								AS estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.result_id												AS result_id,
				a.point_estimate										AS point_estimate,
				a.var_estimate											AS var_estimate,
				a.std_estimate											AS std_estimate,
				a.student_t_quantile									AS student_t_quantile,
				a.confidence_interval									AS confidence_interval,
				a.lower_bound											AS lower_bound,
				a.upper_bound											AS upper_bound,
				a.calc_started											AS calc_started,
				a.calc_duration											AS calc_duration,
				a.extension_version										AS extension_version,
				a.sampling_units										AS sampling_units,
				a.min_ssize												AS min_ssize,
				a.act_ssize												AS act_ssize,
				a.is_latest												AS is_latest,
				a.calc_executor											AS calc_executor,
				a.number_of_historical									AS number_of_historical
			FROM
				w_all_result											AS a
			WHERE
				(a.is_latest IS NULL) OR								--> only configured, not calculated estimates
				(_is_latest IS NULL) OR 								--> The null value indicates all estimates, including historical ones.
			    (a.is_latest = _is_latest)
		)
		-- SELECT * FROM w_result;

		-- Atributová aditivita (volání uložené procedury)
		,w_fn_add_res_total_attr AS
		(
			SELECT
				a.estimate_conf     	::int4   	AS estimate_conf_id,
				a.estimate_confs_found	::int4[]	AS estimate_confs_found,
				a.diff					::float8 	AS diff
    			-- a.estimation_cell	::int4   	AS estimation_cell_id,
    			-- a.variable          	::int4   	AS variable_id,
    			-- a.aux_conf      		::int4   	AS aux_conf_id,
    			-- a.force_synthetic   	::bool   	AS force_synthetic,
    			-- a.point_est         	::float8 	AS point_estimate,
    			-- a.point_est_sum     	::float8 	AS point_estimate_sum,
    			-- a.variables_def 		::int4[] 	AS variables_def,
    			-- a.variables_found	::int4[]   	AS variables_found
			FROM
    			nfiesta.fn_add_res_total_attr(
    				(SELECT array_agg(DISTINCT estimate_conf_id ORDER BY estimate_conf_id) FROM w_result)::int4[],
    				_attr_additivity_limit,
    				false) AS a
    		WHERE
    			-- NULL hodnota vypíná kontrolu atributové additivity
    			(_attr_additivity_limit IS NOT NULL)
    	)
    	-- SELECT * FROM w_fn_add_res_total_attr

		-- Geografická aditivita (volání uložené procedury)
		,w_fn_add_res_total_geo AS
		(
			SELECT
				a.estimate_conf 				::int4		AS estimate_conf_id,
				a.estimate_confs_found 			::int4[]	AS estimate_confs_found,
				a.diff 							::float8	AS diff

				-- a.estimation_cell 			::int4		AS estimation_cell_id,
				-- a.variable 					::int4		AS variable_id,
				-- a.aux_conf 					::int4		AS aux_conf_id,
				-- a.force_synthetic			::bool		AS force_synthetic,
				-- a.point_est 					::float8	AS point_est,
				-- a.point_est_sum 				::float8	AS point_est_sum,
				-- a.estimation_cells_def 		::int4[]	AS variables_def,
				-- a.estimation_cells_found 	::int4[]	AS variables_found
			FROM
				nfiesta.fn_add_res_total_geo(
					(SELECT array_agg(DISTINCT estimate_conf_id ORDER BY estimate_conf_id) FROM w_result)::int4[],
					_geo_additivity_limit,
					false) AS a
			WHERE
    			-- NULL hodnota vypíná kontrolu atributové additivity
    			(_geo_additivity_limit IS NOT NULL)
			AND
				-- geografická aditivita se nekontroluje pro odhady podílů
				(_denominator_target_variable_id IS NULL)
		)
		-- SELECT * FROM w_fn_add_res_total_geo;

    	-- Atributová aditivita
    	,w_attribute_additivity AS
    	(
    		SELECT
    			a.estimate_conf_id														AS estimate_conf_id,
    			b.attr_diffs_downwards													AS attr_diffs_downwards,
    			c.attr_diffs_upwards													AS attr_diffs_upwards,
    			((b.attr_diffs_downwards IS NULL) AND (c.attr_diffs_upwards IS NULL))	AS is_attr_additive
    		FROM
    			(SELECT DISTINCT estimate_conf_id FROM w_result)						AS a

    		LEFT JOIN
    		(
    			SELECT
					d.estimate_conf_id		AS estimate_conf_id,
					array_agg(d.diff)		AS attr_diffs_downwards
    			FROM
    				w_fn_add_res_total_attr AS d
    			GROUP BY
    				d.estimate_conf_id
    		) AS b
    		ON
    			(a.estimate_conf_id = b.estimate_conf_id)

    		LEFT JOIN
    		(
    			SELECT
    				f.estimate_conf_id							AS estimate_conf_id,
    				array_agg(DISTINCT e.diff ORDER BY e.diff)  AS attr_diffs_upwards
				FROM
					w_fn_add_res_total_attr 					AS e
				CROSS JOIN LATERAL
					unnest(e.estimate_confs_found) 				AS f(estimate_conf_id)
				GROUP BY
					f.estimate_conf_id
			) AS c
			ON
				(a.estimate_conf_id = c.estimate_conf_id)
		)
		-- SELECT * FROM w_attribute_additivity;

		-- Geografická aditivita
    	,w_geographical_additivity AS
    	(
    		SELECT
    			a.estimate_conf_id														AS estimate_conf_id,
    			b.geo_diffs_downwards													AS geo_diffs_downwards,
    			c.geo_diffs_upwards														AS geo_diffs_upwards,
    			((b.geo_diffs_downwards IS NULL) AND (c.geo_diffs_upwards IS NULL))		AS is_geo_additive
    		FROM
    			(SELECT DISTINCT estimate_conf_id FROM w_result)						AS a

    		LEFT JOIN
    		(
    			SELECT
					d.estimate_conf_id		AS estimate_conf_id,
					array_agg(d.diff)		AS geo_diffs_downwards
    			FROM
    				w_fn_add_res_total_geo AS d
    			GROUP BY
    				d.estimate_conf_id
    		) AS b
    		ON
    			(a.estimate_conf_id = b.estimate_conf_id)

    		LEFT JOIN
    		(
    			SELECT
    				f.estimate_conf_id							AS estimate_conf_id,
    				array_agg(DISTINCT e.diff ORDER BY e.diff)  AS geo_diffs_upwards
				FROM
					w_fn_add_res_total_geo 						AS e
				CROSS JOIN LATERAL
					unnest(e.estimate_confs_found) 				AS f(estimate_conf_id)
				GROUP BY
					f.estimate_conf_id
			) AS c
			ON
				(a.estimate_conf_id = c.estimate_conf_id)

			WHERE
				-- Geografická aditivita se kontroluje pouze na odhadech úhrnu
				(_denominator_target_variable_id IS NULL)
		)
		-- SELECT * FROM w_geographical_additivity;

		-- Výsledek uložené procedury
		,w_olap AS
		(
			SELECT
				row_number() over()										AS id,
				----------------------------------------------------------------------------------------------------
				a.estimation_period_id									AS estimation_period_id,
				a.estimation_cell_id									AS estimation_cell_id,
				a.numerator_variable_id									AS numerator_variable_id,
				a.denominator_variable_id								AS denominator_variable_id,
				a.numerator_phase_estimate_type_id						AS numerator_phase_estimate_type_id,
				a.denominator_phase_estimate_type_id					AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.estimation_period_label_cs							AS estimation_period_label_cs,
				a.estimation_period_label_en							AS estimation_period_label_en,
				a.estimation_period_description_cs						AS estimation_period_description_cs,
				a.estimation_period_description_en						AS estimation_period_description_en,
				a.estimate_date_begin									AS estimate_date_begin,
				a.estimate_date_end										AS estimate_date_end,
				----------------------------------------------------------------------------------------------------
				a.estimation_cell_label_cs								AS estimation_cell_label_cs,
				a.estimation_cell_label_en								AS estimation_cell_label_en,
				a.estimation_cell_description_cs						AS estimation_cell_description_cs,
				a.estimation_cell_description_en						AS estimation_cell_description_en,
				a.estimation_cell_collection_id							AS estimation_cell_collection_id,
				a.estimation_cell_collection_label_cs					AS estimation_cell_collection_label_cs,
				a.estimation_cell_collection_label_en					AS estimation_cell_collection_label_en,
				a.estimation_cell_collection_description_cs				AS estimation_cell_collection_description_cs,
				a.estimation_cell_collection_description_en				AS estimation_cell_collection_description_en,
				a.strata												AS strata,
				----------------------------------------------------------------------------------------------------
				a.attribute_category_label_cs							AS attribute_category_label_cs,
				a.attribute_category_label_en							AS attribute_category_label_en,
				a.attribute_category_description_cs						AS attribute_category_description_cs,
				a.attribute_category_description_en						AS attribute_category_description_en,
				----------------------------------------------------------------------------------------------------
				a.numerator_phase_estimate_type_label_cs				AS numerator_phase_estimate_type_label_cs,
				a.numerator_phase_estimate_type_label_en				AS numerator_phase_estimate_type_label_en,
				a.numerator_phase_estimate_type_description_cs			AS numerator_phase_estimate_type_description_cs,
				a.numerator_phase_estimate_type_description_en			AS numerator_phase_estimate_type_description_en,
				----------------------------------------------------------------------------------------------------
				a.denominator_phase_estimate_type_label_cs				AS denominator_phase_estimate_type_label_cs,
				a.denominator_phase_estimate_type_label_en				AS denominator_phase_estimate_type_label_en,
				a.denominator_phase_estimate_type_description_cs		AS denominator_phase_estimate_type_description_cs,
				a.denominator_phase_estimate_type_description_en		AS denominator_phase_estimate_type_description_en,
				----------------------------------------------------------------------------------------------------
				b.numerator_total_estimate_conf_id						AS numerator_total_estimate_conf_id,
				b.numerator_total_estimate_conf_name					AS numerator_total_estimate_conf_name,
				b.numerator_force_synthetic								AS numerator_force_synthetic,
				-- b.numerator_panel_refyearset_groups_by_strata 		AS numerator_panel_refyearset_groups_by_strata,
				b.numerator_panel_refyearset_group_id 					AS numerator_panel_refyearset_group_id,
				b.numerator_panel_refyearset_group_label_cs				AS numerator_panel_refyearset_group_label_cs,
				b.numerator_panel_refyearset_group_label_en				AS numerator_panel_refyearset_group_label_en,
				b.numerator_panel_refyearset_group_description_cs 		AS numerator_panel_refyearset_group_description_cs,
				b.numerator_panel_refyearset_group_description_en 		AS numerator_panel_refyearset_group_description_en,
				b.numerator_aux_conf_id									AS numerator_aux_conf_id,
				-- b.numerator_aux_conf_description						AS numerator_aux_conf_description,
				b.numerator_sigma										AS numerator_sigma,
				-- b.numerator_aux_conf_panel_refyearset_group_id 		AS numerator_aux_conf_panel_refyearset_group_id,
				b.numerator_model_id									AS numerator_model_id,
				b.numerator_model_label_cs 								AS numerator_model_label_cs,
				b.numerator_model_label_en 								AS numerator_model_label_en,
				b.numerator_model_description_cs 						AS numerator_model_description_cs,
				b.numerator_model_description_en 						AS numerator_model_description_en,
				b.numerator_param_area_id								AS numerator_param_area_id,
				-- b.numerator_param_cell_id 							AS numerator_param_cell_id,  			-- gid from f_a_cell
				-- b.param_area_code									AS numerator_param_estimation_cell_id,	-- id from c_estimation_cell
				b.numerator_param_area_label_cs							AS numerator_param_area_label_cs,
				b.numerator_param_area_label_en 						AS numerator_param_area_label_en,
				b.numerator_param_area_description_cs 					AS numerator_param_area_description_cs,
				b.numerator_param_area_description_en 					AS numerator_param_area_description_en,
				-- b.numerator_param_area_geometry						AS numerator_param_area_geometry,
				b.numerator_param_area_type_id 							AS numerator_param_area_type_id,
				b.numerator_param_area_type_label_cs 					AS numerator_param_area_type_label_cs,
				b.numerator_param_area_type_label_en 					AS numerator_param_area_type_label_en,
				b.numerator_param_area_type_description_cs 				AS numerator_param_area_type_description_cs,
				b.numerator_param_area_type_description_en 				AS numerator_param_area_type_description_en,
				b.numerator_estimate_conf_id							AS numerator_estimate_conf_id,
				b.numerator_estimate_type_id							AS numerator_estimate_type_id,
				b.numerator_estimate_conf_executor 						AS numerator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				b.denominator_total_estimate_conf_id					AS denominator_total_estimate_conf_id,
				b.denominator_total_estimate_conf_name					AS denominator_total_estimate_conf_name,
				b.denominator_force_synthetic							AS denominator_force_synthetic,
				-- b.denominator_panel_refyearset_groups_by_strata 		AS denominator_panel_refyearset_groups_by_strata,
				b.denominator_panel_refyearset_group_id 				AS denominator_panel_refyearset_group_id,
				b.denominator_panel_refyearset_group_label_cs			AS denominator_panel_refyearset_group_label_cs,
				b.denominator_panel_refyearset_group_label_en			AS denominator_panel_refyearset_group_label_en,
				b.denominator_panel_refyearset_group_description_cs 	AS denominator_panel_refyearset_group_description_cs,
				b.denominator_panel_refyearset_group_description_en 	AS denominator_panel_refyearset_group_description_en,
				b.denominator_aux_conf_id								AS denominator_aux_conf_id,
				-- b.denominator_aux_conf_description					AS denominator_aux_conf_description,
				b.denominator_sigma										AS denominator_sigma,
				-- b.denominator_aux_conf_panel_refyearset_group_id 	AS denominator_aux_conf_panel_refyearset_group_id,
				b.denominator_model_id									AS denominator_model_id,
				b.denominator_model_label_cs 							AS denominator_model_label_cs,
				b.denominator_model_label_en 							AS denominator_model_label_en,
				b.denominator_model_description_cs 						AS denominator_model_description_cs,
				b.denominator_model_description_en 						AS denominator_model_description_en,
				b.denominator_param_area_id								AS denominator_param_area_id,
				-- b.denominator_param_cell_id 							AS denominator_param_cell_id,  				-- gid from f_a_cell
				-- b.denominator_param_estimation_cell_id				AS denominator_param_estimation_cell_id,	-- id from c_estimation_cell
				b.denominator_param_area_label_cs						AS denominator_param_area_label_cs,
				b.denominator_param_area_label_en 						AS denominator_param_area_label_en,
				b.denominator_param_area_description_cs 				AS denominator_param_area_description_cs,
				b.denominator_param_area_description_en 				AS denominator_param_area_description_en,
				-- b.denominator_param_area_geometry					AS denominator_param_area_geometry,
				b.denominator_param_area_type_id 						AS denominator_param_area_type_id,
				b.denominator_param_area_type_label_cs 					AS denominator_param_area_type_label_cs,
				b.denominator_param_area_type_label_en 					AS denominator_param_area_type_label_en,
				b.denominator_param_area_type_description_cs 			AS denominator_param_area_type_description_cs,
				b.denominator_param_area_type_description_en 			AS denominator_param_area_type_description_en,
				b.denominator_estimate_conf_id							AS denominator_estimate_conf_id,
				b.denominator_estimate_type_id							AS denominator_estimate_type_id,
				b.denominator_estimate_conf_executor 					AS denominator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				b.estimate_conf_id										AS estimate_conf_id,
				b.estimate_type_id 										AS estimate_type_id,
				b.estimate_conf_executor 								AS estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				b.result_id												AS result_id,
				b.point_estimate										AS point_estimate,
				b.var_estimate											AS var_estimate,
				b.std_estimate											AS std_estimate,
				b.student_t_quantile									AS student_t_quantile,
				b.confidence_interval									AS confidence_interval,
				b.lower_bound											AS lower_bound,
				b.upper_bound											AS upper_bound,
				b.calc_started											AS calc_started,
				b.calc_duration											AS calc_duration,
				b.extension_version										AS extension_version,
				b.sampling_units										AS sampling_units,
				b.min_ssize												AS min_ssize,
				b.act_ssize												AS act_ssize,
				b.is_latest												AS is_latest,
				b.calc_executor											AS calc_executor,
				----------------------------------------------------------------------------------------------------
				b.number_of_historical									AS number_of_historical,
				----------------------------------------------------------------------------------------------------
				c.id													AS estimate_conf_status_id,
				c.label_cs												AS estimate_conf_status_label_cs,
				c.label_en												AS estimate_conf_status_label_en,
				c.description_cs										AS estimate_conf_status_description_cs,
				c.description_en										AS estimate_conf_status_description_en,
				(b.estimate_conf_id IS NOT NULL)						AS is_configured,
				(b.result_id IS NOT NULL)								AS is_calculated,
				----------------------------------------------------------------------------------------------------
				f.id													AS additivity_id,
				f.label_cs												AS additivity_label_cs,
				f.label_en												AS additivity_label_en,
				f.description_cs										AS additivity_description_cs,
				f.description_en										AS additivity_description_en,
				f.is_attr_additive										AS is_attr_additive,
				f.is_geo_additive										AS is_geo_additive,
				f.is_additive											AS is_additive,
    			d.attr_diffs_downwards									AS attr_diffs_downwards,
    			d.attr_diffs_upwards									AS attr_diffs_upwards,
    			e.geo_diffs_downwards									AS geo_diffs_downwards,
    			e.geo_diffs_upwards										AS geo_diffs_upwards
    			----------------------------------------------------------------------------------------------------

			FROM
				w_dimension												AS a

			LEFT JOIN
				w_result 												AS b
			ON
				(a.estimation_period_id = b.numerator_estimation_period_id)
			AND
				(a.estimation_cell_id = b.numerator_estimation_cell_id)
			AND
				(a.numerator_variable_id = b.numerator_variable_id)
			AND
				(((a.denominator_variable_id IS NULL) AND (b.denominator_variable_id IS NULL))
				OR (a.denominator_variable_id = b.denominator_variable_id))
			AND
				(a.numerator_phase_estimate_type_id = b.numerator_phase_estimate_type_id)
			AND
				(((a.denominator_phase_estimate_type_id IS NULL) AND (b.denominator_phase_estimate_type_id IS NULL))
				OR (a.denominator_phase_estimate_type_id = b.denominator_phase_estimate_type_id))

			LEFT JOIN
				c_estimate_conf_status									AS c
			ON
				(c.is_configured = (b.estimate_conf_id IS NOT NULL))
			AND
				(c.is_calculated = (b.result_id IS NOT NULL))

			LEFT JOIN
				w_attribute_additivity									AS d
			ON
				(b.estimate_conf_id = d.estimate_conf_id)

			LEFT JOIN
				w_geographical_additivity								AS e
			ON
				(b.estimate_conf_id = e.estimate_conf_id)

			LEFT JOIN
				c_estimate_additivity_status							AS f
			ON
				(d.is_attr_additive IS NOT NULL) AND (d.is_attr_additive = f.is_attr_additive)
			AND
				(e.is_geo_additive IS NOT NULL) AND (e.is_geo_additive = f.is_geo_additive)

			ORDER BY
				a.numerator_phase_estimate_type_id,
				a.denominator_phase_estimate_type_id,
				a.estimation_period_id,
				a.numerator_variable_id,
				a.denominator_variable_id,
				a.estimation_cell_id,
				b.estimate_conf_id,
				b.result_id
		)

		SELECT * FROM w_olap;
		$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_get_olap_estimate(int4,int4,int4,int4,int4,int4,int4[],int4[],int4[],int4[],bool,bool,bool,float8,float8,float8)
	IS 'The function returns a list of estimates of the total or ratio for the selected target variable. '
	'The estimates are classified into the dimensions of estimation period, estimation cell, attribute category and estimation phase.';

	/*
		----------------------------------------------------------------------------------------------------
		-- Odhad úhrnu: '1 - plocha lesa' - default
		----------------------------------------------------------------------------------------------------

		SELECT
			estimation_period_label_cs						AS "Období",
			numerator_panel_refyearset_group_label_cs		AS "Skupina panelů",
			estimate_conf_status_label_cs					AS "Stav odhadu",
			additivity_label_cs								AS "Aditivita odhadu",
			estimation_cell_collection_label_cs				AS "Geografické členění",
			estimation_cell_description_cs					AS "Oblast odhadu",
			attribute_category_label_cs						AS "Atributové člěnění",
			point_estimate									AS "Bodový odhad",
			std_estimate									AS "Směrodatná chyba",
			min_ssize										AS "Minimální velikost výběru",
			act_ssize										AS "Skutečná velikost výběru",
			confidence_interval								AS "Intervalový odhad",
			numerator_phase_estimate_type_label_cs			AS "Typ odhadu (fáze)",
			numerator_model_label_cs						AS "Model",
			numerator_param_area_description_cs				AS "Parametrizační oblast",
			numerator_param_area_type_label_cs				AS "Typ parametrizační oblasti",
			is_latest										AS "Aktuální verze odhadu",
			number_of_historical							AS "Počet odhadů v historii",
			calc_started									AS "Zahájení výpočtu"
		FROM nfiesta.fn_api_get_olap_estimate(1,null,null,null,null,null,null,null,null,null,true,true,true,null,null,0.05);

		-- 1 row (1.145 sekund při vypnuté kontrole aditivity)

		----------------------------------------------------------------------------------------------------
		-- Odhad úhrnu: '1 - plocha lesa'
		-- geografické členění 4 (NUTS1-1km)
		----------------------------------------------------------------------------------------------------

		SELECT
			estimation_period_label_cs						AS "Období",
			numerator_panel_refyearset_group_label_cs		AS "Skupina panelů",
			estimate_conf_status_label_cs					AS "Stav odhadu",
			additivity_label_cs								AS "Aditivita odhadu",
			estimation_cell_collection_label_cs				AS "Geografické členění",
			estimation_cell_description_cs					AS "Oblast odhadu",
			attribute_category_label_cs						AS "Atributové člěnění",
			point_estimate									AS "Bodový odhad",
			std_estimate									AS "Směrodatná chyba",
			min_ssize										AS "Minimální velikost výběru",
			act_ssize										AS "Skutečná velikost výběru",
			confidence_interval								AS "Intervalový odhad",
			numerator_phase_estimate_type_label_cs			AS "Typ odhadu (fáze)",
			numerator_model_label_cs						AS "Model",
			numerator_param_area_description_cs				AS "Parametrizační oblast",
			numerator_param_area_type_label_cs				AS "Typ parametrizační oblasti",
			is_latest										AS "Aktuální verze odhadu",
			number_of_historical							AS "Počet odhadů v historii",
			calc_started									AS "Zahájení výpočtu"
		FROM nfiesta.fn_api_get_olap_estimate(1,null,null,null,null,null,null,null,null,array[4],true,true,true,null,null,0.05);

		-- 62 rows (0.132 sekund při vypnuté kontrole aditivity)

		----------------------------------------------------------------------------------------------------
		-- Odhad úhrnu: '1 - plocha lesa'
		-- geografické členění 2 (NUTS-1km)
		-- atributové členění plošná doména 1 (forest_type)
		----------------------------------------------------------------------------------------------------

		SELECT
			estimation_period_label_cs						AS "Období",
			numerator_panel_refyearset_group_label_cs		AS "Skupina panelů",
			estimate_conf_status_label_cs					AS "Stav odhadu",
			additivity_label_cs								AS "Aditivita odhadu",
			estimation_cell_collection_label_cs				AS "Geografické členění",
			estimation_cell_description_cs					AS "Oblast odhadu",
			attribute_category_label_cs						AS "Atributové člěnění",
			point_estimate									AS "Bodový odhad",
			std_estimate									AS "Směrodatná chyba",
			min_ssize										AS "Minimální velikost výběru",
			act_ssize										AS "Skutečná velikost výběru",
			confidence_interval								AS "Intervalový odhad",
			numerator_phase_estimate_type_label_cs			AS "Typ odhadu (fáze)",
			numerator_model_label_cs						AS "Model",
			numerator_param_area_description_cs				AS "Parametrizační oblast",
			numerator_param_area_type_label_cs				AS "Typ parametrizační oblasti",
			is_latest										AS "Aktuální verze odhadu",
			number_of_historical							AS "Počet odhadů v historii",
			calc_started									AS "Zahájení výpočtu"
		FROM nfiesta.fn_api_get_olap_estimate(1,null,1,null,null,null,null,null,null,array[2],true,true,true,null,null,0.05);

		-- 15 rows (0.129 sekund při vypnuté kontrole aditivity)

		----------------------------------------------------------------------------------------------------
		-- Odhad podílu: '2/1 - zásoba dříví/plocha lesa'  - default
		----------------------------------------------------------------------------------------------------

		SELECT
			estimation_period_label_cs						AS "Období",
			numerator_panel_refyearset_group_label_cs		AS "Skupina panelů",
			estimate_conf_status_label_cs					AS "Stav odhadu",
			additivity_label_cs								AS "Aditivita odhadu",
			estimation_cell_collection_label_cs				AS "Geografické členění",
			estimation_cell_description_cs					AS "Oblast odhadu",
			attribute_category_label_cs						AS "Atributové člěnění",
			point_estimate									AS "Bodový odhad",
			std_estimate									AS "Směrodatná chyba",
			min_ssize										AS "Minimální velikost výběru",
			act_ssize										AS "Skutečná velikost výběru",
			confidence_interval								AS "Intervalový odhad",
			numerator_phase_estimate_type_label_cs			AS "Typ odhadu čitatele (fáze)",
			numerator_model_label_cs						AS "Model čitatele",
			numerator_param_area_description_cs				AS "Parametrizační oblast čitatele",
			numerator_param_area_type_label_cs				AS "Typ parametrizační oblasti čitatele",
			denominator_phase_estimate_type_label_cs		AS "Typ odhadu jmenovatele (fáze)",
			denominator_model_label_cs						AS "Model jmenovatele",
			denominator_param_area_description_cs			AS "Parametrizační oblast jmenovatele",
			denominator_param_area_type_label_cs			AS "Typ parametrizační oblasti jmenovatele",
			is_latest										AS "Aktuální verze odhadu",
			number_of_historical							AS "Počet odhadů v historii",
			calc_started									AS "Zahájení výpočtu"
		FROM nfiesta.fn_api_get_olap_estimate(2,1,null,null,null,null,null,null,null,null,true,true,true,null,null,0.05);

		-- 1 row (1.260 sekund při vypnuté kontrole aditivity)

		----------------------------------------------------------------------------------------------------
		-- Odhad podílu: '2/1 - zásoba dříví/plocha lesa'
		-- geografické členění 4 (NUTS1-1km)
		----------------------------------------------------------------------------------------------------

		SELECT
			estimation_period_label_cs						AS "Období",
			numerator_panel_refyearset_group_label_cs		AS "Skupina panelů",
			estimate_conf_status_label_cs					AS "Stav odhadu",
			additivity_label_cs								AS "Aditivita odhadu",
			estimation_cell_collection_label_cs				AS "Geografické členění",
			estimation_cell_description_cs					AS "Oblast odhadu",
			attribute_category_label_cs						AS "Atributové člěnění",
			point_estimate									AS "Bodový odhad",
			std_estimate									AS "Směrodatná chyba",
			min_ssize										AS "Minimální velikost výběru",
			act_ssize										AS "Skutečná velikost výběru",
			confidence_interval								AS "Intervalový odhad",
			numerator_phase_estimate_type_label_cs			AS "Typ odhadu čitatele (fáze)",
			numerator_model_label_cs						AS "Model čitatele",
			numerator_param_area_description_cs				AS "Parametrizační oblast čitatele",
			numerator_param_area_type_label_cs				AS "Typ parametrizační oblasti čitatele",
			denominator_phase_estimate_type_label_cs		AS "Typ odhadu jmenovatele (fáze)",
			denominator_model_label_cs						AS "Model jmenovatele",
			denominator_param_area_description_cs			AS "Parametrizační oblast jmenovatele",
			denominator_param_area_type_label_cs			AS "Typ parametrizační oblasti jmenovatele",
			is_latest										AS "Aktuální verze odhadu",
			number_of_historical							AS "Počet odhadů v historii",
			calc_started									AS "Zahájení výpočtu"
		FROM nfiesta.fn_api_get_olap_estimate(2,1,null,null,null,null,null,null,null,array[4],true,true,true,null,null,0.05);

		-- 62 rows (0.129 sekund při vypnuté kontrole aditivity)

		----------------------------------------------------------------------------------------------------
		-- Odhad podílu: '2/1 - zásoba dříví/plocha lesa'
		-- geografické členění 2 (NUTS-1km)
		-- atributové členění čitatele sub-populace 1 (species)
		----------------------------------------------------------------------------------------------------

		SELECT
			estimation_period_label_cs						AS "Období",
			numerator_panel_refyearset_group_label_cs		AS "Skupina panelů",
			estimate_conf_status_label_cs					AS "Stav odhadu",
			additivity_label_cs								AS "Aditivita odhadu",
			estimation_cell_collection_label_cs				AS "Geografické členění",
			estimation_cell_description_cs					AS "Oblast odhadu",
			attribute_category_label_cs						AS "Atributové člěnění",
			point_estimate									AS "Bodový odhad",
			std_estimate									AS "Směrodatná chyba",
			min_ssize										AS "Minimální velikost výběru",
			act_ssize										AS "Skutečná velikost výběru",
			confidence_interval								AS "Intervalový odhad",
			numerator_phase_estimate_type_label_cs			AS "Typ odhadu čitatele (fáze)",
			numerator_model_label_cs						AS "Model čitatele",
			numerator_param_area_description_cs				AS "Parametrizační oblast čitatele",
			numerator_param_area_type_label_cs				AS "Typ parametrizační oblasti čitatele",
			denominator_phase_estimate_type_label_cs		AS "Typ odhadu jmenovatele (fáze)",
			denominator_model_label_cs						AS "Model jmenovatele",
			denominator_param_area_description_cs			AS "Parametrizační oblast jmenovatele",
			denominator_param_area_type_label_cs			AS "Typ parametrizační oblasti jmenovatele",
			is_latest										AS "Aktuální verze odhadu",
			number_of_historical							AS "Počet odhadů v historii",
			calc_started									AS "Zahájení výpočtu"
		FROM nfiesta.fn_api_get_olap_estimate(2,1,null,null,1,null,null,null,null,array[2],true,true,true,null,null,0.05);

		-- 27 rows (0.099 sekund při vypnuté kontrole aditivity)

	*/
-- </function>
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------