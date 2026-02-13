--
-- Copyright 2017, 2024 ÚHÚL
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

CREATE OR REPLACE FUNCTION nfiesta.fn_api_save_ratio_config(
	_total_estimate_conf_numerator INT[], 
	_total_estimate_conf_denominator INT[],
	OUT estimate_conf_ids INT[])
AS
$function$
DECLARE
_query TEXT;

BEGIN
	
	-- testing input parameters if not NULL
	IF _total_estimate_conf_numerator IS NULL THEN
		RAISE EXCEPTION 'fn_api_save_ratio_config: Function argument _total_estimate_conf_numerator INT[] must not be NULL!';
	END IF;	
	
	IF _total_estimate_conf_denominator IS NULL THEN
		RAISE EXCEPTION 'fn_api_save_ratio_config: Function argument _total_estimate_conf_denominator INT[] must not be NULL!';
	END IF;
	
	-- checking input arrays if they do not contain NULL
	IF (SELECT array_position(_total_estimate_conf_numerator, NULL) IS NOT NULL) THEN
		RAISE EXCEPTION 'fn_api_save_ratio_config: Function argument _total_estimate_conf_numerator INT[] must not be an array containing NULL!';
	END IF;
	
	IF (SELECT array_position(_total_estimate_conf_denominator, NULL) IS NOT NULL) THEN
		RAISE EXCEPTION 'fn_api_save_ratio_config: Function argument _total_estimate_conf_denominator INT[] must not be an array containing NULL!';
	END IF;
	
	-- check equality of lengths of _total_estimate_conf_numerator and _total_estimate_conf_denominator
	IF (SELECT array_length(_total_estimate_conf_numerator, 1) != array_length(_total_estimate_conf_denominator, 1)) THEN
		RAISE EXCEPTION 'fn_api_save_ratio_config: Function arguments _total_estimate_conf_numerator INT[] and _total_estimate_conf_denominator INT[] must be arrays of the same lengths!';
	END IF;
	

	_query := '
		WITH inserted AS (
			INSERT INTO nfiesta.t_estimate_conf (estimate_type, total_estimate_conf, denominator)
			SELECT 
				2 AS estimate_type,
				tnom.id AS total_estimate_conf,
				tdenom.id AS denominator
			FROM 
				unnest($1) WITH ORDINALITY tnom (id, ord) 
			INNER JOIN 
				unnest($2) WITH ORDINALITY tdenom (id, ord) 
			ON tnom.ord = tdenom.ord
			ON CONFLICT (total_estimate_conf, coalesce(denominator,0)) 
			DO UPDATE SET estimate_type = EXCLUDED.estimate_type
			RETURNING id, total_estimate_conf
		)
		SELECT array_agg(inserted.id ORDER BY tnom.ord) 
		FROM inserted
		INNER JOIN unnest($1) WITH ORDINALITY tnom(id, ord) ON inserted.total_estimate_conf = tnom.id;
		';

	EXECUTE _query INTO estimate_conf_ids USING _total_estimate_conf_numerator, _total_estimate_conf_denominator;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_api_save_ratio_config(INT[], INT[]) IS 
'The function saves configuration of ratio estimators into the nfiesta.t_estimate_conf table. '
'It presumes existence of total configurations for the numerator as well as the denominator of ' 
'the ratio. Any type of total estimators can be combined in the numerator and the denominator. '
'The function accepts arrays of numerator and denominator configuration IDs with matching ordinality '
'(same length, corresponding elements at same positions). If such a of ratio configuration already '
'exists in the table nfiesta.t_estimate_conf, it is updated with the new estimate type (2 for ratio),'
'otherwise a new record is inserted. The function returns the IDs of the saved (updated) ratio '
'configurations.';