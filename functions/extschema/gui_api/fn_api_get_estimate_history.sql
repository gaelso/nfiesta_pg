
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

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_estimate_history(int4[], bool);

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_estimate_history
	(
		_estimate_conf_ids		int4[],
		_is_latest				bool  	default null
	)
	RETURNS TABLE
	(
		id 						int4,
		estimate_conf			int4,
		point					float8,
		var						float8,
		calc_started			timestamptz,
		extension_version		text,
		calc_duration			interval,
		sampling_units			json,
		min_ssize				float8,
		act_ssize				int8,
		is_latest				bool,
		executor				name
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$
		SELECT
			id, estimate_conf, point, var, calc_started, extension_version,
			calc_duration, sampling_units, min_ssize, act_ssize, is_latest,
			executor
		FROM
			nfiesta.t_result
		WHERE
			((_is_latest IS NULL) AND (estimate_conf = ANY(_estimate_conf_ids))) OR
			((_is_latest IS NOT NULL) AND (_is_latest = is_latest) AND (estimate_conf = ANY(_estimate_conf_ids)))
		ORDER BY estimate_conf ASC, calc_started DESC;
	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_get_estimate_history(int4[], bool)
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