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

-- Function: nfiesta.fn_api_delete_model(integer)
--DROP FUNCTION nfiesta.fn_api_delete_model(integer);

CREATE OR REPLACE FUNCTION nfiesta.fn_api_delete_model (_id INT)
 RETURNS VOID
 LANGUAGE plpgsql
AS $function$
BEGIN

IF _id IS NULL THEN
	RAISE EXCEPTION 'Error 01: fn_api_delete_model: Function argument _id INT must not be NULL!';
END IF;

IF NOT EXISTS (SELECT * FROM nfiesta.t_model WHERE id = _id) THEN
	RAISE EXCEPTION 'Error 02: fn_api_delete_model: Model with id = % does not exist in table nfiesta.t_model and cannot be deleted.', $1;
END IF;

IF EXISTS (SELECT * FROM nfiesta.t_aux_conf WHERE model = _id) THEN
	RAISE EXCEPTION 'Error 03: fn_api_delete_model: Model id = % is referenced from table nfiesta.t_aux_conf and cannot be deleted.', $1;
END IF;

DELETE FROM nfiesta.t_model_variables WHERE model = _id;
RAISE NOTICE 'Deleting row from nfiesta.t_model_variables with model = %.', $1;

DELETE FROM nfiesta.t_model WHERE id = _id;
RAISE NOTICE 'Deleting row from nfiesta.t_model with id = %.', $1;

END;
$function$
;

COMMENT ON FUNCTION nfiesta.fn_api_delete_model(integer) IS 
'The function deletes row from tables nfiesta.t_model_variables and nfiesta.t_model, where model/id = _id passed as an argument.';

/*
-- testing false inputs

-- passing NULL for _id
SELECT * FROM nfiesta.fn_api_delete_model(NULL);

-- non-existing model, no records
SELECT * FROM nfiesta.fn_api_delete_model(-20);

-- testing valid inputs
SELECT * FROM nfiesta.fn_api_delete_model(2);
*/
