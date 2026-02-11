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


-- DROP FUNCTION nfiesta.fn_api_save_aux_config(INT, INT[], BOOL, INT[], TEXT)
CREATE OR REPLACE FUNCTION nfiesta.fn_api_save_aux_config(
		_model INT, 
        _param_area INT[],
        _sigma BOOLEAN,
        _panel_refyearset_group INT[],
		_panel_refyearset_group_phase1 INT[] DEFAULT NULL,
        _aux_description TEXT DEFAULT 'fn_api_save_aux_config',
        OUT aux_config INT[]
)
AS
$function$
DECLARE 
_sql TEXT;

BEGIN

IF _model IS NULL THEN
	RAISE EXCEPTION 'Error 01: fn_api_save_aux_config: Function argument _model must not be NULL!';
END IF;

IF _param_area IS NULL OR array_length(_param_area, 1) IS NULL THEN
	RAISE EXCEPTION 'Error 02: fn_api_save_aux_config: Function argument _param_area must not be NULL or empty!';
END IF;

IF _sigma IS NULL THEN
	RAISE EXCEPTION 'Error 03: fn_api_save_aux_config: Function argument _sigma must not be NULL!';
END IF;

IF _panel_refyearset_group IS NULL OR array_length(_panel_refyearset_group, 1) IS NULL THEN
	RAISE EXCEPTION 'Error 04: fn_api_save_aux_config: Function argument _panel_refyearset_group must not be NULL or empty!';
END IF;

IF array_length(_param_area, 1) != array_length(_panel_refyearset_group, 1) THEN
	RAISE EXCEPTION 'Error 05: fn_api_save_aux_config: Arrays _param_area and _panel_refyearset_group must have the same length!';
END IF;

IF _panel_refyearset_group_phase1 IS NOT NULL AND array_length(_panel_refyearset_group_phase1, 1) != array_length(_panel_refyearset_group, 1) THEN
	RAISE EXCEPTION 'Error 06: fn_api_save_aux_config: Arrays _panel_refyearset_group and _panel_refyearset_group_phase1 must have the same length!';
END IF;

IF _panel_refyearset_group_phase1 IS NOT NULL AND array_position(_panel_refyearset_group_phase1, NULL) IS NOT NULL THEN
	RAISE EXCEPTION 'Error 07: fn_api_save_aux_config: Array _panel_refyearset_group_phase1 must not contain NULL elements!';
END IF;

-- Insert records using UNNEST with ORDINALITY
_sql := '
WITH input_data AS (
	SELECT 
		pa.param_area,
		pg.panel_group,
		pgp1.panel_group_phase1,
		pa.ord
	FROM 
		UNNEST($1) WITH ORDINALITY AS pa(param_area, ord)
		JOIN UNNEST($2) WITH ORDINALITY AS pg(panel_group, ord) USING (ord)
		LEFT JOIN UNNEST($6) WITH ORDINALITY AS pgp1(panel_group_phase1, ord) USING (ord)
), w_insert AS (
INSERT INTO nfiesta.t_aux_conf (param_area, model, description, sigma, panel_refyearset_group, panel_refyearset_group_phase1, gbeta)
SELECT param_area, $3, $4, $5, panel_group, panel_group_phase1, NULL
FROM input_data
ORDER BY ord
ON CONFLICT (model, param_area, sigma, panel_refyearset_group, COALESCE(panel_refyearset_group_phase1, 0))
DO UPDATE SET model = EXCLUDED.model
RETURNING id
)
SELECT array_agg(id ORDER BY id) FROM w_insert;';

EXECUTE _sql USING _param_area, _panel_refyearset_group, _model, _aux_description, _sigma, _panel_refyearset_group_phase1 INTO aux_config;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_api_save_aux_config(INT, INT[], BOOLEAN, INT[], INT[], TEXT) IS
'The function saves new records in the t_aux_conf table and returns their ids in '
'the order corresponding to input arrays. It processes paired elements from _param_area, '
'_panel_refyearset_group, and _panel_refyearset_group_phase1 (only GREG-2p) arrays. ' 
'If an identical record already exists in the table, the function suppresses the insertion'
'and only returns its id. The function calls can be paralelised by using ordered subsets of '
'the three input arrays.';
