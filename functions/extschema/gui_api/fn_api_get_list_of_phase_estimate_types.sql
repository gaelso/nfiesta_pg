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
--	fn_api_get_list_of_phase_estimate_types
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_list_of_phase_estimate_types();

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_list_of_phase_estimate_types()
	RETURNS TABLE
	(
		id 							int4,
		label_cs 					varchar(120),
		label_en 					varchar(120),
		description_cs 				text,
		description_en 				text
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$
		SELECT
			id													AS id,

			CASE
				WHEN (id = 1)  THEN 'jednofázový'
				WHEN (id = 2)  THEN 'GREG-mapa'
				WHEN (id = 3)  THEN 'dvoufázový GREG'
				ELSE  label
			END 												AS label_cs,

			label 												AS label_en,

			CASE
				WHEN (id = 1)  THEN 'Skupina jednofázových odhadů využívajících pouze skutečná (terénní) data.'
				WHEN (id = 2)  THEN 'Skupina jednofázových odhadů GREG (Generalised Regression Estimators) využívajících skutečná (terénní) data a pomocná data extrahovaná z map pokrývajících celé území.'
				WHEN (id = 3)  THEN 'Skupina dvoufázových GREG (obecné regresní odhady) využívající skutečná (terénní) data a větší vzorky pomocných dat.'
				ELSE  description
			END 												AS description_cs,

			description 										AS description_en

		FROM
			nfiesta.c_phase_estimate_type;
		$function$;

		COMMENT ON FUNCTION nfiesta.fn_api_get_list_of_phase_estimate_types() IS
		'The function returns id, label_cs, label_en, description_cs, description_en, '
		'from nfiesta.c_phase_estimate_type of all estimate phase types.';

	/*

	SELECT * FROM nfiesta.fn_api_get_list_of_phase_estimate_types();

	*/