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