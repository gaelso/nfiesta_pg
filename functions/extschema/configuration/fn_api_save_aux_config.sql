-- Copyright 2017 -- 2028 ÚHÚL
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


-- DROP FUNCTION nfiesta.fn_api_save_aux_config(INT, INT, BOOL, INT, TEXT)
CREATE OR REPLACE FUNCTION nfiesta.fn_api_save_aux_config(
		_model INT, 
        _param_area INT,
        _sigma BOOLEAN,
        _panel_refyearset_group INT,
        _aux_description TEXT DEFAULT 'fn_api_save_aux_config'
)
RETURNS INT
AS
$function$
DECLARE 
_aux_id INT; 

BEGIN

IF _model IS NULL THEN
	RAISE EXCEPTION 'Error 01: fn_api_save_aux_config: Function argument _model must not be NULL!';
END IF;

IF _param_area IS NULL THEN
	RAISE EXCEPTION 'Error 02: fn_api_save_aux_config: Function argument _param_area must not be NULL!';
END IF;

IF _sigma IS NULL THEN
	RAISE EXCEPTION 'Error 03: fn_api_save_aux_config: Function argument _sigma must not be NULL!';
END IF;

IF _panel_refyearset_group IS NULL THEN
	RAISE EXCEPTION 'Error 04: fn_api_save_aux_config: Function argument _panel_refyearset_group must not be NULL!';
END IF;

-- insert into table t_total_estimate_conf
INSERT INTO nfiesta.t_aux_conf (param_area, model, description, sigma, panel_refyearset_group)
VALUES (_param_area, _model, _aux_description , _sigma, _panel_refyearset_group)
ON CONFLICT (model, param_area, sigma, panel_refyearset_group)
DO NOTHING
RETURNING id
INTO _aux_id;

IF _aux_id IS NULL THEN
	SELECT id FROM nfiesta.t_aux_conf WHERE param_area = _param_area AND model = _model AND sigma = _sigma AND panel_refyearset_group = _panel_refyearset_group INTO _aux_id;    
	RAISE NOTICE 'The record of t_aux_total with param_area=%, model=%, sigma=% and panel_refyearset_group=% exists. The id of current record (%) will be returned.', 
	_param_area, _model, _sigma, _panel_refyearset_group, _aux_id;
END IF;

RETURN _aux_id;
END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_api_save_aux_config(INT, INT, BOOLEAN, INT, TEXT) IS 
'Thefunction saves a new record intothe t_aux_conf table and returns its id. '
' If an identical record already exists in the table, the function surpresses ' 
' the insertion and only returns its id.';

/*
-- testing false inputs

SELECT * FROM nfiesta.c_panel_refyearset_group

-- passing NULL for _model
SELECT * FROM nfiesta.fn_api_save_aux_config(NULL, 1, TRUE, 1);

-- passing NULL for _param_area
SELECT * FROM nfiesta.fn_api_save_aux_config(1, NULL,  TRUE, 1);

-- passing NULL for _sigma 
SELECT * FROM nfiesta.fn_api_save_aux_config(1, 1,  NULL, 1);

-- passing NULL for _panel_refyearset_group 
SELECT * FROM nfiesta.fn_api_save_aux_config(1, 1,  TRUE, NULL);


-- testing valid inputs

 -- without description, default description - function name 
SELECT * FROM nfiesta.fn_api_save_aux_config(1,1,TRUE,1);
SELECT * FROM nfiesta.t_aux_conf ORDER BY id DESC limit 1;

-- specific description 
SELECT * FROM nfiesta.fn_api_save_aux_config(1,1,FALSE,1, 'test call');
SELECT * FROM nfiesta.t_aux_conf ORDER BY id DESC limit 1;

-- repated insert show the existing record and raises notice
SELECT * FROM nfiesta.fn_api_save_aux_config(1,1,FALSE,1, 'test call');
SELECT * FROM nfiesta.t_aux_conf ORDER BY id DESC limit 1;
*/
