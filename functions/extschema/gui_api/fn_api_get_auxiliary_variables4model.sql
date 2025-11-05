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

-- Function: nfiesta.fn_api_get_auxiliary_variables4model(integer)
--DROP FUNCTION nfiesta.fn_api_get_auxiliary_variables4model(integer);

CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_auxiliary_variables4model(_model INT)
RETURNS TABLE (
    auxiliary_variable INT,
    aux_variable_label_cs VARCHAR(200),
    aux_variable_label_en VARCHAR(200),
    aux_variable_description_cs TEXT,
    aux_variable_description_en TEXT,
	auxiliary_variable_category INT, 
    aux_variable_category_label_cs VARCHAR(200),
    aux_variable_category_label_en VARCHAR(200),
    aux_variable_category_description_cs TEXT,
    aux_variable_category_description_en TEXT
)
AS
$function$
BEGIN

IF _model IS NULL THEN
	RAISE EXCEPTION 'Error 01: fn_api_get_auxiliary_variables4model: Function argument _model INT must not be NULL!';
END IF;

RETURN QUERY EXECUTE '
SELECT
	d.id AS auxiliary_variable,
	d.label AS aux_variable_label_cs,
	d.label_en AS aux_variable_label_en,
	d.description AS aux_variable_description_cs,
	d.description_en AS aux_variable_description_en,
	c.id AS auxiliary_variable_category,
	c.label AS aux_variable_category_label_cs,
	c.label_en AS aux_variable_category_label_en,
	c.description AS aux_variable_category_description_cs,
	c.description_en AS aux_variable_category_description_en
FROM
	nfiesta.t_model_variables AS a
INNER JOIN
	nfiesta.t_variable AS b
ON a.variable = b.id
INNER JOIN
	nfiesta.c_auxiliary_variable_category AS c
ON b.auxiliary_variable_category = c.id
INNER JOIN
	nfiesta.c_auxiliary_variable AS d
ON c.auxiliary_variable = d.id
WHERE a.model = $1
' USING _model;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_api_get_auxiliary_variables4model(integer) IS 
'The function returns ids, labels and descriptions of auxiliary variables and auxiliary variable categories belonging '
'to the model entered as an input argument.';

/*
-- testing false inputs

-- passing NULL for _model
SELECT * FROM nfiesta.fn_api_get_auxiliary_variables4model(NULL);


-- testing valid inputs

-- model 1
SELECT * FROM nfiesta.fn_api_get_auxiliary_variables4model(1);
*/
