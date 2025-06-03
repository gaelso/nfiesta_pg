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

-- <function name="fn_api_save_g_beta" schema="nfiesta" src="functions/extschema/configuration/fn_api_save_g_beta.sql">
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


-- DROP FUNCTION nfiesta.fn_api_save_g_beta(INT, BOOL)
CREATE OR REPLACE FUNCTION nfiesta.fn_api_save_g_beta(
	_aux_conf integer,
	_replace boolean DEFAULT false
)
RETURNS void
AS
$function$
DECLARE 
_calculation boolean;

BEGIN

IF _aux_conf IS NULL THEN
	RAISE EXCEPTION 'Error 01: fn_api_save_g_beta: Function argument _aux_conf must not be NULL!';
END IF;

IF EXISTS (SELECT * FROM nfiesta.t_g_beta WHERE aux_conf = _aux_conf)
THEN
	IF _replace IS TRUE
	THEN
		_calculation := true;

		RAISE NOTICE 'G Beta for given _aux_conf(%) already exists. Values will be deleted and recalculated.', _aux_conf;

		DELETE FROM nfiesta.t_g_beta
		WHERE aux_conf = _aux_conf;
	ELSE
		_calculation := false;
		RAISE NOTICE 'G Beta for given _aux_conf(%) already exists. Values will be kept.', _aux_conf;
	END IF;
ELSE
	_calculation := true;
END IF;

IF _calculation = true
THEN
	-- insert into table t_g_beta
	INSERT INTO nfiesta.t_g_beta(aux_conf, variable, cluster, val)
	SELECT aux_conf, variable, cluster, val
	FROM (
		SELECT t1.id AS aux_conf, clock_timestamp() AS t_start, t2.variable, t2.cluster, t2.val
		FROM 
			nfiesta.t_aux_conf AS t1,
			nfiesta.fn_g_beta(t1.id) AS t2
		WHERE t1.id = _aux_conf
		) AS t1
	;
END IF;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_api_save_g_beta(INT, BOOLEAN) IS 
'The function saves a new records into the t_g_beta table and returns void. '
'It takes also another parameter for cases when the G Betas already exist in the table and user wants to recalculate it.' 
;


-- </function>
