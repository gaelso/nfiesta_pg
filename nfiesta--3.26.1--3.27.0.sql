-- <function function_name="fn_api_create_model" function_schema="extschema" src="functions/extschema/gui_api/fn_api_create_model.sql">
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

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_create_model
	(
		_auxiliary_variable_id	int,
		_model_label_cs			varchar(200)	DEFAULT NULL,
		_model_label_en			varchar(200)	DEFAULT NULL,
		_model_description_cs	text			DEFAULT NULL,
		_model_description_en 	text			DEFAULT NULL
	)
	RETURNS int
	LANGUAGE plpgsql
	VOLATILE
	SECURITY INVOKER
	AS
	$function$
	DECLARE
		_model_id int := null;
	BEGIN

		-- auxiliary variable id is null
		IF (_auxiliary_variable_id IS NULL)
		THEN
			RAISE EXCEPTION
			'The identification number of the auxiliary variable must not be null.';
		END IF;

		-- auxiliary variable does not exist
		IF (SELECT NOT EXISTS
		   (SELECT a.id
			 FROM nfiesta.c_auxiliary_variable AS a
			 WHERE (a.id = _auxiliary_variable_id)))
		THEN
			RAISE EXCEPTION
			'The auxiliary variable (id = %) does not exist.',
			_auxiliary_variable_id;
		END IF;

		-- model variables do not exist
		IF (SELECT NOT EXISTS
		   (SELECT a.id
				FROM nfiesta.t_variable AS a
			 	INNER JOIN nfiesta.c_auxiliary_variable_category AS b
			 	ON (a.auxiliary_variable_category = b.id)
			    WHERE (b.auxiliary_variable = _auxiliary_variable_id)))
		THEN
			RAISE EXCEPTION
			'Model variables for auxiliary variable (id = %) do not exist.', _auxiliary_variable_id;
		END IF;

		-- insert record for new model
	    INSERT INTO nfiesta.t_model (label, label_en, description, description_en)
		VALUES (_model_label_cs, _model_label_en, _model_description_cs, _model_description_en)
		RETURNING id INTO _model_id;

		-- insert records for model variables
		INSERT INTO nfiesta.t_model_variables (variable, model)
		SELECT a.id, _model_id
		FROM nfiesta.t_variable AS a
		INNER JOIN nfiesta.c_auxiliary_variable_category AS b
		ON (a.auxiliary_variable_category = b.id)
		WHERE (b.auxiliary_variable = _auxiliary_variable_id)
		ORDER BY a.id;

		RETURN _model_id;
	END;
	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_create_model(int, varchar(200), varchar(200), text, text)
	IS 'Function creates new model for auxiliary variable.';

/*

	SELECT nfiesta.fn_api_create_model(null);

	SELECT nfiesta.fn_api_create_model(0);

	SELECT nfiesta.fn_api_create_model(2,
		'poststratifikace FTY', 'poststratification by FTY',
		'Poststratifikace mapou Forest Type (Copernicus 2018).',
		'Poststratification by Forest Type (Copernicus 2018).');

	SELECT * FROM nfiesta.t_model_variables;

	SELECT * FROM nfiesta.t_model;

	DELETE FROM nfiesta.t_model_variables WHERE (model = 5);

	DELETE FROM nfiesta.t_model WHERE (id = 5);

*/
-- </function>

-- <function function_name="fn_api_create_param_area_type" function_schema="extschema" src="functions/extschema/gui_api/fn_api_create_param_area_type.sql">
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
--	fn_api_create_param_area_type
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS nfiesta.fn_api_create_param_area_type(int);

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_create_param_area_type
	(
		_estimation_cell_collection_id	int
	)
	RETURNS int
	LANGUAGE plpgsql
	VOLATILE
	SECURITY INVOKER
	AS
	$function$
	DECLARE
		_param_area_type_id int := null;
	BEGIN

		-- estimation cell collection id is null
		IF (_estimation_cell_collection_id IS NULL)
		THEN
			RAISE EXCEPTION
			'The identification number of the estimation cell collection must not be null.';
		END IF;

		-- estimation cell collection does not exist
		IF (SELECT NOT EXISTS
		   (SELECT a.id
			 FROM nfiesta.c_estimation_cell_collection AS a
			 WHERE (a.id = _estimation_cell_collection_id)))
		THEN
			RAISE EXCEPTION
			'The estimation cell collection (id = %) does not exist.',
			_estimation_cell_collection_id;
		END IF;

		-- too many estimation cell collections
		IF (SELECT count(a.id) <> 1
			FROM nfiesta.c_estimation_cell_collection AS a
			WHERE (a.id = _estimation_cell_collection_id))
		THEN
			RAISE EXCEPTION
			'More than one estimation cell collection found for id = %.',
			_estimation_cell_collection_id;
		END IF;


		-- 1) Create new parametrization area type for estimation cell collection
		INSERT INTO
			nfiesta.c_param_area_type
			(label, label_en, description, description_en)
		SELECT
			a.label, a.label_en, a.description, a.description_en
		FROM
			nfiesta.c_estimation_cell_collection AS a
		WHERE
			(a.id = _estimation_cell_collection_id)
		RETURNING id
		INTO _param_area_type_id;


		-- 2) Copy estimation cell segments into parametization area for new parametrization area type
		WITH w_param_area AS
		(
			SELECT
				b.gid						AS param_area_id,
				a.id						AS param_area_code,
				_param_area_type_id			AS param_area_type,
				b.geom						AS geom,
				a.label						AS label,
				a.label_en					AS label_en,
				a.description				AS description,
				a.description_en			AS description_en
			FROM
				nfiesta.c_estimation_cell 	AS a
			INNER JOIN
				nfiesta.f_a_cell 			AS b
			ON
				((a.id = b.estimation_cell) AND
				(a.estimation_cell_collection = _estimation_cell_collection_id))
		)
		INSERT INTO
			nfiesta.f_a_param_area
			(param_area_id, param_area_code, param_area_type, geom, label, label_en, description, description_en)
		SELECT
			param_area_id, param_area_code, param_area_type, geom, label, label_en, description, description_en
		FROM w_param_area
		ORDER BY param_area_type, param_area_code, param_area_id;


		-- 3) Copy mapping plots to parametrization areas
		WITH w_plot2param_area_mapping AS
		(
			SELECT DISTINCT
				b.plot									AS plot,
				a.gid 									AS param_area
			FROM
				nfiesta.f_a_param_area 					AS a
			INNER JOIN
				nfiesta.cm_plot2cell_mapping 			AS b
			ON
				(a.param_area_code::int = b.estimation_cell)
			INNER JOIN
				nfiesta.c_estimation_cell 				AS c
			ON
				((b.estimation_cell = c.id) AND
				(c.estimation_cell_collection = _estimation_cell_collection_id))
			-- only mappings that do not already exist in cm_plot2param_area_mapping
			LEFT JOIN
				nfiesta.cm_plot2param_area_mapping 		AS d
			ON
				((d.plot = b.plot) AND (d.param_area = a.gid))
			WHERE
				((d.plot IS NULL) AND (d.param_area IS NULL))
		)
		INSERT INTO
			nfiesta.cm_plot2param_area_mapping
			(plot, param_area)
		SELECT
			plot, param_area
		FROM
			w_plot2param_area_mapping
		ORDER BY param_area, plot;


		-- superior estimation cells
		WITH RECURSIVE w_superior_estimation_cells AS
		(
			SELECT
				a.id									AS estimation_cell_id
			FROM
				nfiesta.c_estimation_cell 				AS a
			WHERE
				(a.estimation_cell_collection = _estimation_cell_collection_id)

			UNION ALL

			SELECT
				c.id									AS estimation_cell_id
			FROM
				nfiesta.t_estimation_cell_hierarchy 	AS a
			INNER JOIN
				w_superior_estimation_cells				AS b
			ON
				(a.cell = b.estimation_cell_id)
			INNER JOIN
				nfiesta.c_estimation_cell 				AS c
			ON
				(a.cell_superior = c.id)
		)

		-- 4) Copy mapping of estimation cells to parametrization areas (with all superior estimation cells)
		,w_cell2param_area_mapping AS
		(
			SELECT DISTINCT
				a.estimation_cell_id					AS estimation_cell,
				b.gid 									AS param_area
			FROM
				w_superior_estimation_cells				AS a
			INNER JOIN
				nfiesta.f_a_param_area 					AS b
			ON
				(a.estimation_cell_id = b.param_area_code::int)
			-- only mappings that do not already exist in cm_cell2param_area_mapping
			LEFT JOIN
				nfiesta.cm_cell2param_area_mapping 		AS c
			ON
				((c.estimation_cell = a.estimation_cell_id) AND (c.param_area = b.gid))
			WHERE
				((c.estimation_cell IS NULL) AND (c.param_area IS NULL))
		)

		INSERT INTO
			nfiesta.cm_cell2param_area_mapping
			(estimation_cell, param_area)
		SELECT
			estimation_cell, param_area
		FROM
			w_cell2param_area_mapping
		ORDER BY param_area, estimation_cell;


		RETURN _param_area_type_id;
	END;
	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_create_param_area_type(int)
	IS 'Function creates new parametrization area type for estimation cell collection.';

/*
--------------------------------------------------------------------------------;

	SELECT nfiesta.fn_api_create_param_area_type(null);

	SELECT nfiesta.fn_api_create_param_area_type(0);


	SELECT nfiesta.fn_api_create_param_area_type(8);

--------------------------------------------------------------------------------;

	-- c_param_area_type (1 row)

	SELECT * FROM nfiesta.c_param_area_type WHERE (id >= 6);

	DELETE FROM nfiesta.c_param_area_type WHERE (id >= 6);


	-- f_a_param_area (1851 rows)

	SELECT * FROM nfiesta.f_a_param_area WHERE (param_area_type >= 6);

	DELETE FROM nfiesta.f_a_param_area WHERE (param_area_type >= 6);


	-- cm_plot2param_area_mapping (2 128 280 rows)

	SELECT * FROM nfiesta.cm_plot2param_area_mapping;

	DELETE FROM nfiesta.cm_plot2param_area_mapping;


	-- cm_cell2param_area_mapping (2400 rows)

	SELECT * FROM nfiesta.cm_cell2param_area_mapping;

	DELETE FROM nfiesta.cm_cell2param_area_mapping;

--------------------------------------------------------------------------------;
*/
-- </function>

-- <function function_name="fn_api_get_json_population" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_json_population.sql">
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
--	fn_api_get_json_population
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS @extschema@.fn_api_get_json_population(int, text, text, text, text, text, text, text, int[], bool, bool, int[], char(2));

	CREATE OR REPLACE FUNCTION @extschema@.fn_api_get_json_population
	(
		_topic_id 				int 	default null,
		_indicator_en 			text 	default null,
		_state_or_change_en 	text 	default null,
		_unit_en 				text 	default null,
		_local_density_en 		text 	default null,
		_version_en 			text 	default null,
		_definition_variant		text 	default null,
		_area_domain_en			text 	default null,
		_target_variable_ids 	int[] 	default null,
		_aggregated				bool 	default false,
		_etl					bool 	default false,
		_etl_id 				int[] 	default null,
		_national_language 		char(2) default 'cs'
	)
	RETURNS TABLE
	(
		label_cs 				text,
		label_en 				text,
		description_cs 			text,
		description_en 			text,
		target_variable_ids 	int[]
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

		WITH cte_target_variable_for_topic AS
		(
			SELECT DISTINCT
				a.target_variable 				AS target_variable_id
			FROM
				@extschema@.cm_tvariable2topic		AS a
			WHERE (_topic_id IS NULL) OR (a.topic = _topic_id)
		)

		,cte_source AS
		(
			SELECT
				a.id,
				a.metadata
			FROM
				@extschema@.c_target_variable AS a
			WHERE
				NOT _etl

			UNION ALL
			SELECT
				b.id,
				b.metadata
			FROM
				@extschema@.fn_etl_get_target_variable(_national_language::varchar, _etl_id) AS b
			WHERE
				_etl
		)

		,cte_ldsity_cs AS
		(
			SELECT
				a.id,
				b.ordinality,
				b.element
			FROM
				cte_source AS a,
				json_array_elements(metadata#>'{cs,local densities}') WITH ORDINALITY AS b(element, ordinality)
			WHERE
				((_topic_id IS NULL) OR (a.id IN (SELECT target_variable_id FROM cte_target_variable_for_topic))) AND
				((_indicator_en IS NULL) OR (_indicator_en = a.metadata#>>'{en,indicator,label}')) AND
				((_state_or_change_en IS NULL) OR (_state_or_change_en = a.metadata#>>'{en,state or change,label}')) AND
				((_unit_en IS NULL) OR (_unit_en = a.metadata#>>'{en,unit,label}'))
		)

		,cte_ldsity_en AS
		(
			SELECT
				a.id,
				b.ordinality,
				b.element
			FROM
				cte_source AS a,
				json_array_elements(metadata#>'{en,local densities}') WITH ORDINALITY AS b(element, ordinality)
			WHERE
				((_topic_id IS NULL) OR (a.id IN (SELECT target_variable_id FROM cte_target_variable_for_topic))) AND
				((_indicator_en IS NULL) OR (_indicator_en = a.metadata#>>'{en,indicator,label}')) AND
				((_state_or_change_en IS NULL) OR (_state_or_change_en = a.metadata#>>'{en,state or change,label}')) AND
				((_unit_en IS NULL) OR (_unit_en = a.metadata#>>'{en,unit,label}'))
		)

		,cte_population_join AS
		(
			SELECT
				coalesce(cs.id, en.id) 										AS id,
				coalesce(cs.element#>>'{population,label}','NULL')			AS label_cs,
				coalesce(en.element#>>'{population,label}','NULL')			AS label_en,
				coalesce(cs.element#>>'{population,description}','NULL')	AS description_cs,
				coalesce(en.element#>>'{population,description}','NULL')	AS description_en,
				coalesce(en.element#>>'{label}','NULL')						AS ldsity_label_en,
				coalesce(en.element#>>'{version,label}','NULL')				AS ldsity_version_label_en,
				coalesce(en.element#>>'{definition variant,label}','NULL')	AS definition_variant_label_en,
				coalesce(en.element#>>'{area domain,label}','NULL')			AS area_domain_label_en
			FROM
				cte_ldsity_cs 				AS cs
			FULL JOIN
				cte_ldsity_en 				AS en
			ON ((cs.id = en.id) AND (cs.ordinality = en.ordinality))
			ORDER BY
				coalesce(cs.id, en.id),
				coalesce(cs.ordinality, en.ordinality)
		)

		,cte_population AS
		(
			SELECT
				a.id											AS id,
				a.label_cs										AS label_cs,
				a.label_en										AS label_en,
				a.description_cs								AS description_cs,
				a.description_en 								AS description_en
			FROM
				cte_population_join 							AS a
			WHERE
				NOT _aggregated
			AND
				((_local_density_en IS NULL) 	OR (_local_density_en = ldsity_label_en)) AND
				((_version_en IS NULL) 			OR (_version_en = ldsity_version_label_en)) AND
				((_definition_variant IS NULL) 	OR (_definition_variant = definition_variant_label_en)) AND
				((_area_domain_en IS NULL) 		OR (_area_domain_en = area_domain_label_en))

			UNION ALL
			SELECT
				b.id											AS id,
				string_agg(b.label_cs, '+')						AS label_cs,
				string_agg(b.label_en, '+')						AS label_en,
				string_agg(b.description_cs, '+')				AS description_cs,
				string_agg(b.description_en, '+')				AS description_en
			FROM
				cte_population_join							AS b
			WHERE
				_aggregated
			GROUP BY
				b.id
			HAVING
				((_local_density_en IS NULL) OR (_local_density_en = string_agg(b.ldsity_label_en, '+'))) AND
				((_version_en IS NULL) OR (_version_en = string_agg(b.ldsity_version_label_en, '+'))) AND
				((_definition_variant IS NULL) OR (_definition_variant = string_agg(b.definition_variant_label_en, '+'))) AND
				((_area_domain_en IS NULL) OR (_area_domain_en = string_agg(b.area_domain_label_en, '+')))
		)

		SELECT
			a.label_cs,
			a.label_en,
			a.description_cs,
			a.description_en,
			array_agg(DISTINCT a.id ORDER BY a.id) AS target_variable_ids
		FROM
			cte_population AS a
		GROUP BY
			a.label_cs, a.label_en, a.description_cs, a.description_en
		HAVING
			((_target_variable_ids IS NULL) OR (array_agg(a.id) && _target_variable_ids))
		ORDER BY
			a.label_cs='NULL',
			a.label_cs;

	$function$;

	COMMENT ON FUNCTION @extschema@.fn_api_get_json_population(int, text, text, text, text, text, text, text, int[], bool, bool, int[], char(2))
	IS 	'Function returns a list of populations from json metadata file for selected topic, indicator, '
		'target variable type, unit, local density contribution, version, definition variant and area domain.';

/*

	-- Všechny populace:

		SELECT * FROM nfiesta.fn_api_get_json_population();

	-- Populace pro zvolený tématický okruh (lesní zdroje):

		SELECT * FROM nfiesta.fn_api_get_json_population(1);

		SELECT * FROM nfiesta.fn_api_get_json_population(1,null,null,null,null,null,null,null,array[1,7]);

	--  Populace pro zvolený tématický okruh (lesní zdroje) a indikátor (zásoba dříví):

		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock');

	--  Populace pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví) a typ cílové proměnné (stavová):

		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock', 'state variable');

	--  Populace pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	--  a jednotku (m3 s k.):

		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock', 'state variable', 'm3 o. b.');

	--  Populace pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová),
	--  jednotku (m3 s k.) a příspěvek lokální hustoty (objem dříví):

		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock', 'state variable', 'm3 o. b.', 'wood volume');

	--  Populace pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	--  jednotku (m3 s k.), příspěvek lokální hustoty (wood volume) a verzi (neuvedena):

		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock', 'state variable', 'm3 o. b.', 'wood volume', 'unknown');

	--  Populace pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	--  jednotku (m3 s k.), příspěvek lokální hustoty (wood volume), verzi (neuvedena)
	--  a definiční variantu (harmonizovaný objem, včetně vršku, bez větví):

		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock', 'state variable', 'm3 o. b.',
			'wood volume', 'unknown', 'harmonised volume, including stem top, without branches');

	--  Populace pro zvolený tématický okruh (lesní zdroje), indikátor (zásoba dříví), typ cílové proměnné (stavová)
	--  jednotku (m3 s k.), příspěvek lokální hustoty (wood volume), verzi (neuvedena),
	--  definiční variantu (harmonizovaný objem, včetně vršku, bez větví) a plošnou doménu ('přístupný a schůdný les')

		SELECT * FROM nfiesta.fn_api_get_json_population(1, 'growing stock', 'state variable', 'm3 o. b.',
			'wood volume', 'unknown', 'harmonised volume, including stem top, without branches', 'accessible forest');

	-- Populace pro zvolený tématický okruh (lesní zdroje),
	-- zdroj ETL funkce:

		SELECT * FROM nfiesta.fn_api_get_json_population(1, null, null, null, null, null, null, null, null, true);

	-- Agregované populace pro zvolený tématický okruh (biodiverzita lesů):

		SELECT * FROM nfiesta.fn_api_get_json_population(4,null,null,null,null,null,null,null,null,true);

		SELECT * FROM nfiesta.fn_api_get_json_population(4,null,null,null,'dry weight+dry weight',null,null,null,null,true);

*/
-- </function>

-- <function function_name="fn_api_get_area_domain_categories4target_variable" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_area_domain_categories4target_variable.sql">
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
--	fn_api_get_area_domain_categories4target_variable
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS @extschema@.fn_api_get_area_domain_categories4target_variable(int, int);

	CREATE OR REPLACE FUNCTION @extschema@.fn_api_get_area_domain_categories4target_variable
	(
		_target_variable_id	int,
		_area_domain_id 	int
	)
	RETURNS TABLE
	(
		id 						int,
		label_cs 				character varying,
		label_en 				character varying,
		description_cs 			text,
		description_en 			text
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$
		SELECT DISTINCT
			coalesce(category,0)::int						AS id,
			coalesce(label, 'bez rozlišení')::varchar     	AS label_cs,
			coalesce(label_en, 'altogether')::varchar       AS label_en,
			coalesce(description, 'Bez rozlišení.')::text   AS description_cs,
			coalesce(description_en, 'Altogether.')::text	AS description_en
		FROM
			@extschema@.fn_get_area_sub_population_categories(_target_variable_id, 100, _area_domain_id)
		ORDER BY
			coalesce(category,0)::int;
	$function$;

	COMMENT ON FUNCTION @extschema@.fn_api_get_area_domain_categories4target_variable(int,int)
	IS 'Function returns a list of area domain categories for target variable.';

	/*

	-- Kategorie plošné domény (null - 'bez rozlišení') pro cílovou proměnnou (1 - 'plocha lesa [ha]')

		SELECT * FROM nfiesta.fn_api_get_area_domain_categories4target_variable(1, null);


	-- Kategorie plošné domény (1 - 'L1 forest type') pro cílovou proměnnou (1 - 'plocha lesa [ha]')

		SELECT * FROM nfiesta.fn_api_get_area_domain_categories4target_variable(1, 1);

	*/
-- </function>

-- <function function_name="fn_api_get_subpopulation_categories4target_variable" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_subpopulation_categories4target_variable.sql">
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
--	fn_api_get_subpopulation_categories4target_variable
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS @extschema@.fn_api_get_subpopulation_categories4target_variable(int, int);

	CREATE OR REPLACE FUNCTION @extschema@.fn_api_get_subpopulation_categories4target_variable
	(
		_target_variable_id	int,
		_subpopulation_id 	int
	)
	RETURNS TABLE
	(
		id 						int,
		label_cs 				character varying,
		label_en 				character varying,
		description_cs 			text,
		description_en 			text
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$
		SELECT DISTINCT
			coalesce(category,0)::int						AS id,
			coalesce(label, 'bez rozlišení')::varchar     	AS label_cs,
			coalesce(label_en, 'altogether')::varchar       AS label_en,
			coalesce(description, 'Bez rozlišení.')::text   AS description_cs,
			coalesce(description_en, 'Altogether.')::text	AS description_en
		FROM
			@extschema@.fn_get_area_sub_population_categories(_target_variable_id, 200, _subpopulation_id)
		ORDER BY
			coalesce(category,0)::int;
	$function$;

	COMMENT ON FUNCTION @extschema@.fn_api_get_subpopulation_categories4target_variable(int,int)
	IS 'Function returns a list of subpopulation categories for target variable.';

/*

	-- Kategorie subpopulace (null - 'bez rozlišení') pro cílovou proměnnou (2 - 'zásoba dříví [m3 s k.]')

		SELECT * FROM nfiesta.fn_api_get_subpopulation_categories4target_variable(2, null);


	-- Kategorie subpopulace (1 - 'species (26 groups)') pro cílovou proměnnou (2 - 'zásoba dříví [m3 s k.]')

		SELECT * FROM nfiesta.fn_api_get_subpopulation_categories4target_variable(2, 1);

	*/
-- </function>
