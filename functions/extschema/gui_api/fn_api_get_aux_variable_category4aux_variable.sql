-- Copyright 2017, 2025 NLI
--
-- Licensed under the EUPL, Version 1.2 or – as soon they will be approved by the European CommISsion - subsequent versions of the EUPL (the "Licence");
-- You may not use thIS work except in compliance with the Licence.
-- You may obtain a copy of the Licence at:
--
-- https://joinup.ec.europa.eu/software/page/eupl
--
-- Unless required by applicable law or agreed to in writing, software dIStributed under the Licence IS dIStributed on an "AS IS" basIS,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the Licence for the specific language governing permISsions and limitations under the Licence.
--

-- Function: nfiesta.fn_api_get_aux_variable_category4aux_variable(integer[])
--DROP FUNCTION nfiesta.fn_api_get_aux_variable_category4aux_variable(integer[]);

CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_aux_variable_category4aux_variable(_auxiliary_variable INT[])
RETURNS TABLE (
    id INT,
    label_cs VARCHAR(200),
    label_en VARCHAR(200),
    description_cs TEXT,
    description_en TEXT
)
AS
$function$
BEGIN

IF _auxiliary_variable IS NULL THEN
	RAISE EXCEPTION 'Error 01: fn_api_get_aux_variable_category4aux_variable: Function argument _auxiliary_variable INT[] must not be NULL!';
END IF;

-- checking _auxiliary_variable array if does not contain NULL
IF (SELECT array_position(_auxiliary_variable, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'Error 02: fn_api_get_aux_variable_category4aux_variable: Function argument _auxiliary_variable INT[] must not be an array containing NULL!';
END IF;

RETURN QUERY EXECUTE '
SELECT
	id,
	label AS label_cs,
	label_en AS label_en,
	description AS description_cs,
	description_en AS description_en
FROM
	nfiesta.c_auxiliary_variable_category
WHERE ARRAY[auxiliary_variable] <@ $1
' USING _auxiliary_variable;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_api_get_aux_variable_category4aux_variable(integer[]) IS 
'The function returns ids, labels and descriptions of auxiliary variable categories belonging to the auxiliary variable/s entered as an input argument.';

/*
-- testing false inputs

-- passing NULL for _auxiliary_variable
SELECT * FROM nfiesta.fn_api_get_aux_variable_category4aux_variable(NULL);

-- passing an _auxiliary_variable containing NULL
SELECT * FROM nfiesta.fn_api_get_aux_variable_category4aux_variable(ARRAY[1,NULL]);


-- testing valid inputs

-- auxiliary variable 1
SELECT * FROM nfiesta.fn_api_get_aux_variable_category4aux_variable(ARRAY[1]);
*/
