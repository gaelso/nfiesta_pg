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

-- Function: nfiesta.fn_api_save_panel_refyearset_group(INT[], INT[], VARCHAR(200), TEXT, VARCHAR(200), TEXT)
-- DROP FUNCTION nfiesta.fn_api_save_panel_refyearset_group(INT[], INT[], VARCHAR(200), TEXT, VARCHAR(200), TEXT);

CREATE OR REPLACE FUNCTION nfiesta.fn_api_save_panel_refyearset_group(_panels INT[], _refyearsets INT[], _label VARCHAR(200), _description TEXT, 
	_label_en VARCHAR(200), _description_en TEXT)
RETURNS INT
AS
$function$
BEGIN
-- testing input parameters if not NULL
IF _panels IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_panel_refyearset_group: Function argument _panels INT[] must not be NULL!';
END IF;

IF _refyearsets IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_panel_refyearset_group: Function argument _refyearsets INT[] must not be NULL!';
END IF;

IF _label IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_panel_refyearset_group: Function argument _label VARCHAR(200) must not be NULL!';
END IF;

IF _description IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_panel_refyearset_group: Function argument _description TEXT must not be NULL!';
END IF;


IF _label_en IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_panel_refyearset_group: Function argument _label_en VARCHAR(200) must not be NULL!';
END IF;

IF _description_en IS NULL THEN
	RAISE EXCEPTION 'fn_api_save_panel_refyearset_group: Function argument _description_en TEXT must not be NULL!';
END IF;

-- checking input arrays if they do not contain NULL
IF (SELECT array_position(_panels, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'fn_api_save_panel_refyearset_group:  Function argument _panels INT[] must not be an array containing NULL!';
END IF;

IF (SELECT array_position(_refyearsets, NULL) IS NOT NULL AND EXISTS (SELECT 1 FROM unnest(_refyearsets) AS x WHERE x IS NOT NULL)) THEN
	RAISE EXCEPTION 'fn_api_save_panel_refyearset_group:  Function argument _refyearsets INT[] must either contain only NULL or only NOT NULL values, not a mix!';
END IF;

-- check equality of lengths of _panels and _refyearsets
IF (SELECT array_length(_panels, 1) != array_length(_refyearsets, 1)) THEN
	RAISE EXCEPTION 'fn_api_save_panel_refyearset_group: Function arguments _panels INT[] and _refyearsets INT[] must be arrays of the same lengths!';
END IF;


RETURN nfiesta.fn_save_panel_refyearset_group(_panels, _refyearsets, _label, _description, _label_en, _description_en); 

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION  nfiesta.fn_api_save_panel_refyearset_group(INT[], INT[], VARCHAR(200), TEXT, VARCHAR(200), TEXT) IS 
'This is a wrapper API function. Unlike the internally called fn_save_panel_refyearset_group '
'this API has no defaults. More specifically, labels and descriptions must always be provided. '
'The function returns a unique identifier of the newly inserted group';