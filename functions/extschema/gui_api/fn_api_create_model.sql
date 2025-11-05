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