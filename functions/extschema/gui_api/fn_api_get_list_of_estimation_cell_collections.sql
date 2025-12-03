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
--	fki__t_stratum_in_estimation_cell__c_estimation_cell
--------------------------------------------------------------------------------;

	DROP INDEX IF EXISTS nfiesta.fki__t_stratum_in_estimation_cell__c_estimation_cell;
	CREATE INDEX fki__t_stratum_in_estimation_cell__c_estimation_cell
		ON nfiesta.t_stratum_in_estimation_cell
		USING btree(estimation_cell);

	COMMENT ON INDEX nfiesta.fki__t_stratum_in_estimation_cell__c_estimation_cell
	IS 'Index přes cizí klíč fkey__t_stratum_in_estimation_cell__c_estimation_cell';

--------------------------------------------------------------------------------;
--	fn_api_get_list_of_estimation_cell_collections
--------------------------------------------------------------------------------;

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

		WITH w_numbers_of_estimation_cells
		AS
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
			(
				SELECT DISTINCT
					s.estimation_cell						AS id
				FROM
					nfiesta.t_stratum_in_estimation_cell 	AS s
			) 												AS b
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

		LEFT JOIN LATERAL
		(
			SELECT true 									AS is_used_as_param_area_type
			FROM
				nfiesta.c_estimation_cell 					AS ec
			INNER JOIN
				nfiesta.f_a_param_area 						AS pa
			ON
				(pa.param_area_code::integer = ec.id)
			WHERE
				(ec.estimation_cell_collection = a.id)
			LIMIT 1
		) 													AS c
		ON true

		ORDER BY
			a.id;

	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_get_list_of_estimation_cell_collections(bool, bool) IS
	'The function returns id, label_cs, label_en, description_cs, description_en, number_of_estimation_cells, use4estimates, default_in_olap  '
	'from nfiesta.c_estimation_cell_collection of all estimation cell collections. The last returned column is_used_as_param_area_type'
	'is TRUE, when the estimation cell collection is used as parametrization area type (in table nfiesta.c_param_area_type), otherwise is returned FALSE.';

	/*

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cell_collections();									-- 0.611s
	
	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cell_collections(true, false);						-- 0.653s
	
	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cell_collections(true, true);						-- 4.130s

	*/