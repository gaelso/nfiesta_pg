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