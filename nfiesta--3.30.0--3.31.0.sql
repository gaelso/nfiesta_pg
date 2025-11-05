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

ALTER TABLE nfiesta.t_model ALTER COLUMN label SET NOT NULL;
ALTER TABLE nfiesta.t_model ALTER COLUMN description SET NOT NULL;
ALTER TABLE nfiesta.t_model ALTER COLUMN label_en SET NOT NULL;
ALTER TABLE nfiesta.t_model ALTER COLUMN description_en SET NOT NULL;

-- <function function_name="fn_api_before_delete_model" function_schema="extschema" src="functions/extschema/gui_api/fn_api_before_delete_model.sql">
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

-- Function: nfiesta.fn_api_before_delete_model(integer)
--DROP FUNCTION nfiesta.fn_api_before_delete_model(integer);

CREATE OR REPLACE FUNCTION nfiesta.fn_api_before_delete_model (
	_id INT, 
	out _t_aux_conf_exi boolean
)
 LANGUAGE plpgsql
AS $function$
BEGIN

IF _id IS NULL THEN
	RAISE EXCEPTION 'Error 01: fn_api_before_delete_model: Function argument _id INT must not be NULL!';
END IF;

IF NOT EXISTS (SELECT * FROM nfiesta.t_model WHERE id = _id) THEN
	RAISE EXCEPTION 'Error 02: fn_api_before_delete_model: Model id = % does not exist in table nfiesta.t_model and cannot be deleted.', $1;
END IF;

SELECT EXISTS (SELECT * FROM nfiesta.t_aux_conf WHERE model = _id) INTO _t_aux_conf_exi;

END;
$function$
;

COMMENT ON FUNCTION nfiesta.fn_api_before_delete_model(integer) IS 
'The function controls if there is a row in table nfiesta.t_aux_conf, where model = _id passed as an argument. '
'If result column is TRUE, the row with id = _id in table nfiesta.t_model cannot be deleted.';

/*
-- testing false inputs
-- passing NULL for _id
SELECT * FROM nfiesta.fn_api_before_delete_model(NULL);

-- non-existing model, no records
SELECT * FROM nfiesta.fn_api_before_delete_model(-20);

-- testing valid inputs
-- model 2
SELECT * FROM nfiesta.fn_api_before_delete_model(2);
*/

-- </function>

-- <function function_name="fn_api_create_model" function_schema="extschema" src="functions/extschema/gui_api/fn_api_create_model.sql">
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
--	fn_api_create_model
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS nfiesta.fn_api_create_model(int, varchar(200), varchar(200), text, text);
	DROP FUNCTION IF EXISTS nfiesta.fn_api_create_model(int[], varchar(200), varchar(200), text, text);

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_create_model
	(
		_auxiliary_variable_ids	int[],
		_model_label_cs			varchar(200),
		_model_label_en			varchar(200),
		_model_description_cs	text,
		_model_description_en 	text
	)
	RETURNS int
	LANGUAGE plpgsql
	VOLATILE
	SECURITY INVOKER
	AS
	$function$
	DECLARE
		_model_id int := null;
		_missing_auxiliary_variable_ids int[] := null;
	BEGIN
		--------------------------------------------------------------------------------;
		-- auxiliary variable ids is null
		IF (_auxiliary_variable_ids IS NULL)
		THEN
			RAISE EXCEPTION
			'The array of identification numbers of the auxiliary variable must not be null.';
		END IF;

		--------------------------------------------------------------------------------;
		-- auxiliary variable ids is empty
		IF (array_length(_auxiliary_variable_ids, 1) IS NULL)
		THEN
			RAISE EXCEPTION
			'The array of identification numbers of the auxiliary variable must not be empty.';
		END IF;

		--------------------------------------------------------------------------------;
		-- labels or descriptins are NULL
		IF _model_label_cs IS NULL THEN
			RAISE EXCEPTION 'Function argument _model_label_cs VARCHAR(200) must not be NULL!';
		END IF;

		IF _model_label_en IS NULL THEN
			RAISE EXCEPTION 'Function argument _model_label_en VARCHAR(200) must not be NULL!';
		END IF;

		IF _model_description_cs IS NULL THEN
			RAISE EXCEPTION 'Function argument _model_description_cs TEXT must not be NULL!';
		END IF;

		IF _model_description_en IS NULL THEN
			RAISE EXCEPTION 'Function argument _model_description_en TEXT must not be NULL!';
		END IF;

		--------------------------------------------------------------------------------;
		-- missing auxiliary variables
		SELECT
			array_agg(a.auxiliary_variable_id)
		FROM
			unnest(_auxiliary_variable_ids) AS a(auxiliary_variable_id)
		LEFT JOIN
			nfiesta.c_auxiliary_variable AS b
		ON
			(a.auxiliary_variable_id = b.id)
		WHERE
			(b.id IS NULL)
		INTO
			_missing_auxiliary_variable_ids;

		-- auxiliary variables do not exist
		IF ((_missing_auxiliary_variable_ids IS NOT NULL) AND
			(array_length(_missing_auxiliary_variable_ids, 1) > 0))
		THEN
			RAISE EXCEPTION
			'The auxiliary variables (id = %) do not exist.',
			_missing_auxiliary_variable_ids;
		END IF;

		--------------------------------------------------------------------------------;
		-- missing model variables
		SELECT
			array_agg(a.auxiliary_variable_id)
		FROM
			unnest(_auxiliary_variable_ids) AS a(auxiliary_variable_id)
		LEFT JOIN
		(
				SELECT DISTINCT
					d.auxiliary_variable AS auxiliary_variable_id
				FROM
					nfiesta.t_variable AS c
			 	INNER JOIN
					nfiesta.c_auxiliary_variable_category AS d
			 	ON
					(c.auxiliary_variable_category = d.id)
			    WHERE
					(d.auxiliary_variable = ANY(_auxiliary_variable_ids))
		) AS b
		ON
			(a.auxiliary_variable_id = b.auxiliary_variable_id)
		WHERE
			(b.auxiliary_variable_id IS NULL)
		INTO
			_missing_auxiliary_variable_ids;

		-- model variables for auxiliary variables do not exist
		IF ((_missing_auxiliary_variable_ids IS NOT NULL) AND
			 (array_length(_missing_auxiliary_variable_ids, 1) > 0))
		THEN
			RAISE EXCEPTION
			'The model variables for auxiliary variables (id = %) do not exist.',
			_missing_auxiliary_variable_ids;
		END IF;

		--------------------------------------------------------------------------------;
		-- insert record for new model
	    INSERT INTO
			nfiesta.t_model (label, label_en, description, description_en)
		VALUES
			(_model_label_cs, _model_label_en, _model_description_cs, _model_description_en)
		RETURNING id INTO _model_id;

		--------------------------------------------------------------------------------;
		-- insert records for model variables
		INSERT INTO
			nfiesta.t_model_variables (variable, model)
		SELECT
			a.id, _model_id
		FROM
			nfiesta.t_variable AS a
		INNER JOIN
			nfiesta.c_auxiliary_variable_category AS b
		ON
			(a.auxiliary_variable_category = b.id)
		WHERE
			(b.auxiliary_variable = ANY(_auxiliary_variable_ids))
		ORDER BY a.id;

		--------------------------------------------------------------------------------;
		RETURN _model_id;
	END;
	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_create_model(int[], varchar(200), varchar(200), text, text)
	IS 'Function creates new model for array of auxiliary variables.';

	/*

	-- auxiliary variable ids is NULL
	SELECT nfiesta.fn_api_create_model(NULL::int[],NULL,NULL,NULL,NULL);

	-- auxiliary variable ids is empty
	SELECT nfiesta.fn_api_create_model(array[]::int[],NULL,NULL,NULL,NULL);

	-- auxiliary variables do not exist
	SELECT nfiesta.fn_api_create_model(array[0,1,2,3,4,5,6,7]::int[],'some_label_cs','some_label_en','some_description_cs','some_description_en');

	-- labels and decriptions are NULL
	SELECT nfiesta.fn_api_create_model(array[1]::int[],NULL,NULL,NULL,NULL);

	SELECT nfiesta.fn_api_create_model(array[1]::int[],
		'poststratifikace FTY', 'poststratification by FTY',
		'Poststratifikace mapou Forest Type (Copernicus 2018).',
		'Poststratification by Forest Type (Copernicus 2018).');


	SELECT * FROM nfiesta.t_model;

	SELECT * FROM nfiesta.t_model_variables;

	DELETE FROM nfiesta.t_model_variables WHERE (model = 7);

	DELETE FROM nfiesta.t_model WHERE (id = 7);

	*/
-- </function>

-- <function function_name="fn_api_delete_model" function_schema="extschema" src="functions/extschema/gui_api/fn_api_delete_model.sql">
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

-- </function>

-- <function function_name="fn_api_get_aux_variable_category4aux_variable" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_aux_variable_category4aux_variable.sql">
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

-- </function>

-- <function function_name="fn_api_get_auxiliary_variables4model" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_auxiliary_variables4model.sql">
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

-- </function>

-- <function function_name="fn_api_get_list_of_aux_variables" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_list_of_aux_variables.sql">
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
--	fn_api_get_list_of_aux_variables
--------------------------------------------------------------------------------;

--	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_list_of_aux_variables();

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_list_of_aux_variables()
	RETURNS TABLE
	(
		id 						int4,
		label_cs 				varchar(200),
		label_en 				varchar(200),
		description_cs 			text,
		description_en 			text
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$
		SELECT
			a.id							AS id,
			a.label							AS label_cs,
			a.label_en						AS label_en,
			a.description					AS description_cs,
			a.description_en				AS description_en
		FROM
			nfiesta.c_auxiliary_variable		AS a
		ORDER BY
			a.id;
	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_get_list_of_aux_variables() IS
	'The function returns id, label_cs, label_en, description_cs, description_en from nfiesta.c_auxiliary_variable of all auxiliary variables.';

	/*

	SELECT * FROM nfiesta.fn_api_get_list_of_aux_variables();

	*/
-- </function>

-- <function function_name="fn_api_get_list_of_models" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_list_of_models.sql">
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
--	fn_api_get_list_of_models
--------------------------------------------------------------------------------;

--	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_list_of_models();

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_list_of_models()
	RETURNS TABLE
	(
		id 						int4,
		label_cs 				varchar(200),
		label_en 				varchar(200),
		description_cs 			text,
		description_en 			text
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$
		SELECT
			a.id							AS id,
			a.label							AS label_cs,
			a.label_en						AS label_en,
			a.description					AS description_cs,
			a.description_en				AS description_en
		FROM
			nfiesta.t_model		AS a
		ORDER BY
			a.id;
	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_get_list_of_models() IS
	'The function returns id, label_cs, label_en, description_cs, description_en from nfiesta.t_model of all models.';

	/*

	SELECT * FROM nfiesta.fn_api_get_list_of_models();

	*/
-- </function>

-- <function function_name="fn_api_update_model" function_schema="extschema" src="functions/extschema/gui_api/fn_api_update_model.sql">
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

-- Function: nfiesta.fn_api_update_model(INT, VARCHAR(200), TEXT, VARCHAR(200), TEXT)
--DROP FUNCTION nfiesta.fn_api_update_model(INT, VARCHAR(200), TEXT, VARCHAR(200), TEXT);

CREATE OR REPLACE FUNCTION nfiesta.fn_api_update_model (_id INT, _label VARCHAR(200), _description TEXT, 
_label_en VARCHAR(200), _description_en TEXT)
 RETURNS VOID
 LANGUAGE plpgsql
AS $function$

BEGIN

IF _id IS NULL THEN
	RAISE EXCEPTION 'Error 01: fn_api_update_model: Function argument _id INT must not be NULL!';
END IF;

IF _label IS NULL THEN
	RAISE EXCEPTION 'Error 02: fn_api_update_model: Function argument _label VARCHAR(200) must not be NULL!';
END IF;

IF _description IS NULL THEN
	RAISE EXCEPTION 'Error 03: fn_api_update_model: Function argument _description TEXT must not be NULL!';
END IF;

IF _label_en IS NULL THEN
	RAISE EXCEPTION 'Error 04: fn_api_update_model: Function argument _label_en VARCHAR(200) must not be NULL!';
END IF;

IF _description_en IS NULL THEN
	RAISE EXCEPTION 'Error 05: fn_api_update_model: Function argument _description_en TEXT must not be NULL!';
END IF;

IF NOT EXISTS (SELECT * FROM nfiesta.t_model WHERE id = _id) THEN
	RAISE EXCEPTION 'Error 06: fn_api_update_model: Model with id = % does not exist in table nfiesta.t_model and cannot be updated.', $1;
END IF;

/* 
IF _id <> (SELECT id FROM nfiesta.t_model WHERE label = _label) THEN
	RAISE EXCEPTION 'Error 07: fn_api_update_model: Function argument _label VARCHAR(200) already exists in table nfiesta.t_model.';
END IF;

IF _id <> (SELECT id FROM nfiesta.t_model WHERE description = _description) THEN
	RAISE EXCEPTION 'Error 08: fn_api_update_model: Function argument _description TEXT already exists in table nfiesta.t_model.';
END IF;

IF _id <> (SELECT id FROM nfiesta.t_model WHERE label_en = _label_en) THEN
	RAISE EXCEPTION 'Error 09: fn_api_update_model: Function argument _label_en VARCHAR(200) already exists in table nfiesta.t_model.';
END IF;

IF _id <> (SELECT id FROM nfiesta.t_model WHERE description_en = _description_en) THEN
	RAISE EXCEPTION 'Error 10: fn_api_update_model: Function argument _description_en TEXT already exists in table nfiesta.t_model.';
END IF;
*/

UPDATE nfiesta.t_model 
SET 
	label = _label,
	description = _description,
	label_en = _label_en,
	description_en = _description_en
WHERE id = _id;
RAISE NOTICE 'Updating row in nfiesta.t_model with id = %.', _id;

END;
$function$
;

COMMENT ON FUNCTION nfiesta.fn_api_update_model(INT, VARCHAR(200), TEXT, VARCHAR(200), TEXT) IS 
'The function updates label, description, label_en, description_en (passed as arguments 2-5) in '
'table nfiesta.t_model, where id = _id passed as an argument 1.';

/*
-- testing false inputs

-- passing NULL for arguments
SELECT * FROM nfiesta.fn_api_update_model(NULL,NULL,NULL,NULL,NULL);
SELECT * FROM nfiesta.fn_api_update_model(1,NULL,NULL,NULL,NULL);

-- non-existing model, no records
SELECT * FROM nfiesta.fn_api_update_model(-20,'new_label','new_description','new_label_en','new_description_en');

-- testing valid inputs

-- model 2
SELECT * FROM nfiesta.fn_api_update_model(2,'new_label_1','new_description_1','new_label_en_1','new_description_en_1');
*/

-- </function>