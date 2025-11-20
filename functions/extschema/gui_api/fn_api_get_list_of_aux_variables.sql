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
--	fn_api_get_list_of_aux_variables
--------------------------------------------------------------------------------;

--	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_list_of_aux_variables();

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_list_of_aux_variables()
	RETURNS TABLE
	(
		id 						int4,
		label_cs 				varchar(200),
		label_en 				varchar(200),
		description_cs 			text,
		description_en 			text
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$
		SELECT
			a.id							AS id,
			a.label							AS label_cs,
			a.label_en						AS label_en,
			a.description					AS description_cs,
			a.description_en				AS description_en
		FROM
			nfiesta.c_auxiliary_variable		AS a
		ORDER BY
			a.id;
	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_get_list_of_aux_variables() IS
	'The function returns id, label_cs, label_en, description_cs, description_en from nfiesta.c_auxiliary_variable of all auxiliary variables.';

	/*

	SELECT * FROM nfiesta.fn_api_get_list_of_aux_variables();

	*/