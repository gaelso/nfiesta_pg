--
-- Copyright 2017, 2026 NLI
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

	-- ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_list_of_phase_estimate_types();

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
				WHEN (id = 1)  THEN 'FDATA-only-1p'
				WHEN (id = 2)  THEN 'GREG-map-1p'
				WHEN (id = 3)  THEN 'GREG-2p'
				WHEN (id = 4)  THEN 'GREG-map-2p'
				ELSE  label
			END 												AS label_cs,

			label 												AS label_en,

			CASE
				-- A family of single-phase estimators using true (field) data only.
				WHEN (id = 1)  THEN 'Skupina jednofázových odhadů využívající pouze skutečná (terénní) data.'

				-- A family of single-phase GREGs (Generalised Regression Estimators) estimators using true (field) data and auxiliary data extracted from wall-to-wall maps.
				WHEN (id = 2)  THEN 'Skupina jednofázových odhadů GREG (Generalised Regression Estimators) využívající skutečná (terénní) data a pomocná data extrahovaná z map pokrývajících celé území.'

				-- A family of two-phase GREGs (Generalised Regression Estimators) using true (field) data and larger samples of auxiliary data.
				WHEN (id = 3)  THEN 'Skupina dvoufázových GREG (Generalised Regression Estimators) využívající skutečná (terénní) data a větší vzorky pomocných dat.'

				-- A family of two-phase GREGs (generalised regression estimators) using true (field) data auxiliary data sourced from a larger 1st-phase sample as well from a wall-to-wall map(s).
				WHEN (id = 4)  THEN 'Skupina dvoufázových GREG (Generalised Regression Estimators) využívající skutečná (terénní) data a pomocná data získaná z většího vzorku 1. fáze a také z mapy pokrývající celou plochu.'

				ELSE  description
			END 												AS description_cs,

			description 										AS description_en

		FROM
			nfiesta.c_phase_estimate_type;
		$function$;

		COMMENT ON FUNCTION nfiesta.fn_api_get_list_of_phase_estimate_types() IS
		'The function returns id, label_cs, label_en, description_cs, description_en '
		'from nfiesta.c_phase_estimate_type of all estimate phase types.';

	/*

	SELECT * FROM nfiesta.fn_api_get_list_of_phase_estimate_types();

	*/