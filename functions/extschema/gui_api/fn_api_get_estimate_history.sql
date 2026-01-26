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