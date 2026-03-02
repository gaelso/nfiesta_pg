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
--	fn_api_get_list_of_estimation_periods
--------------------------------------------------------------------------------;

	-- ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_list_of_estimation_periods(int[]);

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_list_of_estimation_periods();

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_list_of_estimation_periods(int[]);

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_list_of_estimation_periods(_estimation_period_ids int[] default null)
	RETURNS TABLE
	(
		id 						int4,
		estimate_date_begin		date,
		estimate_date_end		date,
		label_cs 				varchar(200),
		label_en 				varchar(200),
		description_cs 			text,
		description_en 			text,
		default_in_olap			bool
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$
		SELECT
			a.id							AS id,
			a.estimate_date_begin			AS estimate_date_begin,
			a.estimate_date_end				AS estimate_date_end,
			a.label							AS label_cs,
			a.label_en						AS label_en,
			a.description					AS description_cs,
			a.description_en				AS description_en,
			a.default_in_olap				AS default_in_olap
		FROM
			nfiesta.c_estimation_period		AS a
		WHERE
			(_estimation_period_ids IS NULL) OR (a.id = ANY(_estimation_period_ids))
		ORDER BY
			a.id;
	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_get_list_of_estimation_periods(int[]) IS
	'The function returns id, estimate_date_begin, estimate_date_end, label_cs, label_en, description_cs, description_en, default_in_olap '
	'from nfiesta.c_estimation_period of all estimation periods when _estimation_period_ids is null or selected estimation periods defined '
	'in parameter _estimation_period_ids.';

	/*

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_periods();

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_periods(array[1]);

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_periods(array[1,7]);

	*/