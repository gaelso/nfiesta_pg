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