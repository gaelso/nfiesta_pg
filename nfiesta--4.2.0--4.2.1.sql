--
-- Copyright 2017, 2026 NLI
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
--	Extenze nfiesta - change skript 4.2.1
--------------------------------------------------------------------------------;

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- <function function_name="fn_api_get_list_of_estimation_periods" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_list_of_estimation_periods.sql">
--
-- Copyright 2017, 2026 NLI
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
--	fn_api_get_list_of_estimation_periods
--------------------------------------------------------------------------------;

	-- ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_list_of_estimation_periods(int[]);

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_list_of_estimation_periods();

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_list_of_estimation_periods(int[]);

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_list_of_estimation_periods(_estimation_period_ids int[] default null)
	RETURNS TABLE
	(
		id 						int4,
		estimate_date_begin		date,
		estimate_date_end		date,
		label_cs 				varchar(200),
		label_en 				varchar(200),
		description_cs 			text,
		description_en 			text,
		default_in_olap			bool
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$
		SELECT
			a.id							AS id,
			a.estimate_date_begin			AS estimate_date_begin,
			a.estimate_date_end				AS estimate_date_end,
			a.label							AS label_cs,
			a.label_en						AS label_en,
			a.description					AS description_cs,
			a.description_en				AS description_en,
			a.default_in_olap				AS default_in_olap
		FROM
			nfiesta.c_estimation_period		AS a
		WHERE
			(_estimation_period_ids IS NULL) OR (a.id = ANY(_estimation_period_ids))
		ORDER BY
			a.id;
	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_get_list_of_estimation_periods(int[]) IS
	'The function returns id, estimate_date_begin, estimate_date_end, label_cs, label_en, description_cs, description_en, default_in_olap '
	'from nfiesta.c_estimation_period of all estimation periods when _estimation_period_ids is null or selected estimation periods defined '
	'in parameter _estimation_period_ids.';

	/*

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_periods();

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_periods(array[1]);

	SELECT * FROM nfiesta.fn_api_get_list_of_estimation_periods(array[1,7]);

	*/
-- </function>
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- <function function_name="fn_api_get_list_of_phase_estimate_types" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_list_of_phase_estimate_types.sql">
--
-- Copyright 2017, 2026 NLI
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
--	fn_api_get_list_of_phase_estimate_types
--------------------------------------------------------------------------------;

	-- ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_list_of_phase_estimate_types();

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_list_of_phase_estimate_types();

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_list_of_phase_estimate_types()
	RETURNS TABLE
	(
		id 							int4,
		label_cs 					varchar(120),
		label_en 					varchar(120),
		description_cs 				text,
		description_en 				text
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$
		SELECT
			id													AS id,

			CASE
				WHEN (id = 1)  THEN 'FDATA-only-1p'
				WHEN (id = 2)  THEN 'GREG-map-1p'
				WHEN (id = 3)  THEN 'GREG-2p'
				WHEN (id = 4)  THEN 'GREG-map-2p'
				ELSE  label
			END 												AS label_cs,

			label 												AS label_en,

			CASE
				-- A family of single-phase estimators using true (field) data only.
				WHEN (id = 1)  THEN 'Skupina jednofázových odhadů využívající pouze skutečná (terénní) data.'

				-- A family of single-phase GREGs (Generalised Regression Estimators) estimators using true (field) data and auxiliary data extracted from wall-to-wall maps.
				WHEN (id = 2)  THEN 'Skupina jednofázových odhadů GREG (Generalised Regression Estimators) využívající skutečná (terénní) data a pomocná data extrahovaná z map pokrývajících celé území.'

				-- A family of two-phase GREGs (Generalised Regression Estimators) using true (field) data and larger samples of auxiliary data.
				WHEN (id = 3)  THEN 'Skupina dvoufázových GREG (Generalised Regression Estimators) využívající skutečná (terénní) data a větší vzorky pomocných dat.'

				-- A family of two-phase GREGs (generalised regression estimators) using true (field) data auxiliary data sourced from a larger 1st-phase sample as well from a wall-to-wall map(s).
				WHEN (id = 4)  THEN 'Skupina dvoufázových GREG (Generalised Regression Estimators) využívající skutečná (terénní) data a pomocná data získaná z většího vzorku 1. fáze a také z mapy pokrývající celou plochu.'

				ELSE  description
			END 												AS description_cs,

			description 										AS description_en

		FROM
			nfiesta.c_phase_estimate_type;
		$function$;

		COMMENT ON FUNCTION nfiesta.fn_api_get_list_of_phase_estimate_types() IS
		'The function returns id, label_cs, label_en, description_cs, description_en '
		'from nfiesta.c_phase_estimate_type of all estimate phase types.';

	/*

	SELECT * FROM nfiesta.fn_api_get_list_of_phase_estimate_types();

	*/
-- </function>
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- <function function_name="fn_api_get_olap_estimate_additivity" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_olap_estimate_additivity.sql">
--
-- Copyright 2017, 2026 NLI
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
--	fn_api_get_olap_estimate_additivity
--------------------------------------------------------------------------------;

--	ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_olap_estimate_additivity(int4[], bool, float8, float8);

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_olap_estimate_additivity(int4[], bool, float8, float8);

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_olap_estimate_additivity
	(
		_estimate_conf_ids									int4[],
		_is_total											bool		DEFAULT true,
		_attr_additivity_limit								float8		DEFAULT 1E-08::float8,		-- NULL switch off attribute additivy check
		_geo_additivity_limit								float8		DEFAULT 1E-08::float8		-- NULL switch off geographical additivy check
	)
	RETURNS TABLE
	(
		estimate_conf_id									int4,
		attr_diffs_downwards								double precision[],
		attr_diffs_upwards									double precision[],
		geo_diffs_downwards									double precision[],
		geo_diffs_upwards									double precision[],
		is_attr_additive									bool,
		is_geo_additive										bool,
		is_additive											bool,
		additivity_id										int4,
		additivity_label_cs									varchar(50),
		additivity_label_en									varchar(50),
		additivity_description_cs							text,
		additivity_description_en							text
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

		WITH c_estimate_additivity_status AS
		(
			SELECT
				100													::int4			AS id,
				'odhad je aditivní'									::varchar(50)	AS label_cs,
				'estimate is additive'								::varchar(50)	AS label_en,
				'odhad je aditivní'									::text			AS description_cs,
				'estimate is additive'								::text			AS description_en
			UNION ALL SELECT
				200													::int4			AS id,
				'porušena atributová aditivita'						::varchar(50)	AS label_cs,
				'attribute additivity violated'						::varchar(50)	AS label_en,
				'porušena atributová aditivita'						::text			AS description_cs,
				'attribute additivity violated'						::text			AS description_en
			UNION ALL SELECT
				300													::int4			AS id,
				'porušena geografická aditivita'					::varchar(50)	AS label_cs,
				'geographical additivity violated'					::varchar(50)	AS label_en,
				'porušena geografická aditivita'					::text			AS description_cs,
				'geographical additivity violated'					::text			AS description_en
			UNION ALL SELECT
				400													::int4			AS id,
				'porušena atributová a geografická aditivita'		::varchar(50)	AS label_cs,
				'attribute and geographical additivity violated'	::varchar(50)	AS label_en,
				'porušena atributová a geografická aditivita'		::text			AS description_cs,
				'attribute and geographical additivity violated'	::text			AS description_en
		)
		-- SELECT * FROM c_estimate_additivity_status;

		-- Seznam konfigurací ke kontrole additivity
		,w_conf AS
		(
			SELECT DISTINCT
				estimate_conf_id			AS estimate_conf_id
			FROM
    			unnest(_estimate_conf_ids::int4[])	AS a(estimate_conf_id)
    		WHERE
    			(_estimate_conf_ids::int4[] IS NOT NULL) AND
    			estimate_conf_id IS NOT NULL
    		ORDER BY
    			estimate_conf_id
    	)
    	-- SELECT * FROM w_conf;

		-- Atributová aditivita (volání uložené procedury)
		,w_fn_add_res_total_attr AS
		(
			SELECT
				a.estimate_conf     	::int4   	AS estimate_conf_id,
				a.estimate_confs_found	::int4[]	AS estimate_confs_found,
				a.diff					::float8 	AS diff
    			-- a.estimation_cell	::int4   	AS estimation_cell_id,
    			-- a.variable          	::int4   	AS variable_id,
    			-- a.aux_conf      		::int4   	AS aux_conf_id,
    			-- a.force_synthetic   	::bool   	AS force_synthetic,
    			-- a.point_est         	::float8 	AS point_estimate,
    			-- a.point_est_sum     	::float8 	AS point_estimate_sum,
    			-- a.variables_def 		::int4[] 	AS variables_def,
    			-- a.variables_found	::int4[]   	AS variables_found
			FROM
    			nfiesta.fn_add_res_total_attr(
    				(SELECT array_agg(DISTINCT estimate_conf_id ORDER BY estimate_conf_id) FROM w_conf)::int4[],
    				_attr_additivity_limit, false) AS a
    		WHERE
    			-- NULL hodnota vypíná kontrolu atributové additivity
    			(_attr_additivity_limit IS NOT NULL)
    	)
		-- SELECT * FROM w_fn_add_res_total_attr;

    	-- Geografická aditivita (volání uložené procedury)
		,w_fn_add_res_total_geo AS
		(
			SELECT
				a.estimate_conf 				::int4		AS estimate_conf_id,
				a.estimate_confs_found 			::int4[]	AS estimate_confs_found,
				a.diff 							::float8	AS diff
				-- a.estimation_cell 			::int4		AS estimation_cell_id,
				-- a.variable 					::int4		AS variable_id,
				-- a.aux_conf 					::int4		AS aux_conf_id,
				-- a.force_synthetic			::bool		AS force_synthetic,
				-- a.point_est 					::float8	AS point_est,
				-- a.point_est_sum 				::float8	AS point_est_sum,
				-- a.estimation_cells_def 		::int4[]	AS variables_def,
				-- a.estimation_cells_found 	::int4[]	AS variables_found
			FROM
				nfiesta.fn_add_res_total_geo(
					(SELECT array_agg(DISTINCT estimate_conf_id ORDER BY estimate_conf_id) FROM w_conf)::int4[],
					_geo_additivity_limit, false) AS a
			WHERE
    			-- NULL hodnota vypíná kontrolu atributové additivity
    			(_geo_additivity_limit IS NOT NULL)

    			-- geografická aditivita se kontroluje pouze pro úhrny, pro podíly se vypíná
    			AND coalesce(_is_total, true)
    	)
    	-- SELECT * FROM w_fn_add_res_total_geo;

    	-- Atributová aditivita
    	,w_attribute_additivity AS
    	(
    		SELECT
    			a.estimate_conf_id														AS estimate_conf_id,
    			b.attr_diffs_downwards													AS attr_diffs_downwards,
    			c.attr_diffs_upwards													AS attr_diffs_upwards,
    			((b.attr_diffs_downwards IS NULL) AND (c.attr_diffs_upwards IS NULL))	AS is_attr_additive
    		FROM
    			w_conf																	AS a

    		LEFT JOIN
    		(
    			SELECT
					d.estimate_conf_id		AS estimate_conf_id,
					array_agg(d.diff)		AS attr_diffs_downwards
    			FROM
    				w_fn_add_res_total_attr AS d
    			GROUP BY
    				d.estimate_conf_id
    		) AS b
    		ON
    			(a.estimate_conf_id = b.estimate_conf_id)

    		LEFT JOIN
    		(
    			SELECT
    				f.estimate_conf_id							AS estimate_conf_id,
    				array_agg(DISTINCT e.diff ORDER BY e.diff)  AS attr_diffs_upwards
				FROM
					w_fn_add_res_total_attr 					AS e
				CROSS JOIN LATERAL
					unnest(e.estimate_confs_found) 				AS f(estimate_conf_id)
				GROUP BY
					f.estimate_conf_id
			) AS c
			ON
				(a.estimate_conf_id = c.estimate_conf_id)
		)
		-- SELECT * FROM w_attribute_additivity;

		-- Geografická aditivita
    	,w_geographical_additivity AS
    	(
    		SELECT
    			a.estimate_conf_id														AS estimate_conf_id,
    			b.geo_diffs_downwards													AS geo_diffs_downwards,
    			c.geo_diffs_upwards														AS geo_diffs_upwards,
    			((b.geo_diffs_downwards IS NULL) AND (c.geo_diffs_upwards IS NULL))		AS is_geo_additive
    		FROM
    			w_conf																	AS a

    		LEFT JOIN
    		(
    			SELECT
					d.estimate_conf_id		AS estimate_conf_id,
					array_agg(d.diff)		AS geo_diffs_downwards
    			FROM
    				w_fn_add_res_total_geo AS d
    			GROUP BY
    				d.estimate_conf_id
    		) AS b
    		ON
    			(a.estimate_conf_id = b.estimate_conf_id)

    		LEFT JOIN
    		(
    			SELECT
    				f.estimate_conf_id							AS estimate_conf_id,
    				array_agg(DISTINCT e.diff ORDER BY e.diff)  AS geo_diffs_upwards
				FROM
					w_fn_add_res_total_geo 						AS e
				CROSS JOIN LATERAL
					unnest(e.estimate_confs_found) 				AS f(estimate_conf_id)
				GROUP BY
					f.estimate_conf_id
			) AS c
			ON
				(a.estimate_conf_id = c.estimate_conf_id)
		)
		-- SELECT * FROM w_geographical_additivity;

		,w_additivity_join AS
		(
			SELECT
				a.estimate_conf_id													AS estimate_conf_id,
				b.attr_diffs_downwards												AS attr_diffs_downwards,
				b.attr_diffs_upwards												AS attr_diffs_upwards,
				c.geo_diffs_downwards												AS geo_diffs_downwards,
				c.geo_diffs_upwards													AS geo_diffs_upwards,

				CASE
					WHEN
						-- vypnutá kontrola atributové additivity
						(_attr_additivity_limit IS NULL) OR
						-- nevypočtený odhad
						(r.id IS NULL)
					THEN NULL::bool
					ELSE b.is_attr_additive
				END																	AS is_attr_additive,

				CASE
					WHEN
						-- vypnutá kontrola geografické additivity
						(_geo_additivity_limit IS NULL) OR
						-- nevypočtený odhad
						(r.id IS NULL) OR
						-- odhad podílu
						(NOT coalesce(_is_total, true))
					THEN NULL::bool
					ELSE c.is_geo_additive
				END																	AS is_geo_additive

			FROM
	    		w_conf																AS a

	    	INNER JOIN
	    		w_attribute_additivity												AS b
	    	ON
	    		(a.estimate_conf_id = b.estimate_conf_id)

	    	INNER JOIN
	    		w_geographical_additivity											AS c
	    	ON
	    		(a.estimate_conf_id = c.estimate_conf_id)

	    	LEFT JOIN
	    		nfiesta.t_result													AS r
	    	ON
	    		(a.estimate_conf_id = r.estimate_conf) AND (r.is_latest)
		)
		-- SELECT * FROM w_additivity_join;

		,w_additivity AS
		(
			SELECT
				a.estimate_conf_id													AS estimate_conf_id,
				a.attr_diffs_downwards												AS attr_diffs_downwards,
				a.attr_diffs_upwards												AS attr_diffs_upwards,
				a.geo_diffs_downwards												AS geo_diffs_downwards,
				a.geo_diffs_upwards													AS geo_diffs_upwards,
				a.is_attr_additive													AS is_attr_additive,
				a.is_geo_additive													AS is_geo_additive,
				CASE
					WHEN ((a.is_attr_additive is null) AND (a.is_geo_additive is null)) THEN null
					WHEN ((a.is_attr_additive is null) AND (a.is_geo_additive = true)) 	THEN true
					WHEN ((a.is_attr_additive is null) AND (a.is_geo_additive = false)) THEN false

					WHEN ((a.is_attr_additive = true)  AND (a.is_geo_additive is null)) THEN true
					WHEN ((a.is_attr_additive = true)  AND (a.is_geo_additive = true)) 	THEN true
					WHEN ((a.is_attr_additive = true)  AND (a.is_geo_additive = false)) THEN false

					WHEN ((a.is_attr_additive = false) AND (a.is_geo_additive is null)) THEN false
					WHEN ((a.is_attr_additive = false) AND (a.is_geo_additive = true)) 	THEN false
					WHEN ((a.is_attr_additive = false) AND (a.is_geo_additive = false)) THEN false

					ELSE null
				END																	AS is_additive,

				CASE
					WHEN ((a.is_attr_additive is null) AND (a.is_geo_additive is null)) THEN null
					WHEN ((a.is_attr_additive is null) AND (a.is_geo_additive = true)) 	THEN 100
					WHEN ((a.is_attr_additive is null) AND (a.is_geo_additive = false)) THEN 300

					WHEN ((a.is_attr_additive = true)  AND (a.is_geo_additive is null)) THEN 100
					WHEN ((a.is_attr_additive = true)  AND (a.is_geo_additive = true)) 	THEN 100
					WHEN ((a.is_attr_additive = true)  AND (a.is_geo_additive = false)) THEN 300

					WHEN ((a.is_attr_additive = false) AND (a.is_geo_additive is null)) THEN 200
					WHEN ((a.is_attr_additive = false) AND (a.is_geo_additive = true)) 	THEN 200
					WHEN ((a.is_attr_additive = false) AND (a.is_geo_additive = false)) THEN 400

					ELSE null
				END																	AS additivity_id

			FROM
				w_additivity_join 																AS a
		)
		-- SELECT * FROM w_additivity;

		SELECT
			a.estimate_conf_id													AS estimate_conf_id,
			a.attr_diffs_downwards												AS attr_diffs_downwards,
			a.attr_diffs_upwards												AS attr_diffs_upwards,
			a.geo_diffs_downwards												AS geo_diffs_downwards,
			a.geo_diffs_upwards													AS geo_diffs_upwards,
			a.is_attr_additive													AS is_attr_additive,
			a.is_geo_additive													AS is_geo_additive,
			a.is_additive														AS is_additive,
			a.additivity_id														AS additivity_id,
			c.label_cs															AS additivity_label_cs,
			c.label_en															AS additivity_label_en,
			c.description_cs													AS additivity_description_cs,
			c.description_en													AS additivity_description_en
		FROM
			w_additivity														AS a
		LEFT JOIN
			c_estimate_additivity_status										AS c
		ON
			(c.id = a.additivity_id);

    	$function$;

		COMMENT ON FUNCTION nfiesta.fn_api_get_olap_estimate_additivity(int4[], bool, float8, float8) IS
		'The function prepares a table with the results of attribute and geographic additivity checks for display in the nfiesta_gui application.';

    /*

     -- NULL parametry

     SELECT * FROM nfiesta.fn_api_get_olap_estimate_additivity(null::int4[], true, 1E-08, 1E-08);

     SELECT * FROM nfiesta.fn_api_get_olap_estimate_additivity(array[null]::int4[], true, 1E-08, 1E-08);

     SELECT * FROM nfiesta.fn_api_get_olap_estimate_additivity(array[201594, 201617]::int4[], true, 1E-08, 1E-08);

     SELECT * FROM nfiesta.fn_api_get_olap_estimate_additivity(array[201594, null, 201594, 201617, null]::int4[], true, 1E-08, 1E-08);

     SELECT * FROM nfiesta.fn_api_get_olap_estimate_additivity(array[201594, 201617]::int4[], null, 1E-08, 1E-08);


    -- ÚHRNY

    -- Kontrola additivity
    SELECT * FROM nfiesta.fn_api_get_olap_estimate_additivity(
    	(SELECT array_agg(id) FROM nfiesta.t_estimate_conf),
    	true, 1E-08, 1E-08);

    -- Vypnutá kontrola atributové additivity

    SELECT * FROM nfiesta.fn_api_get_olap_estimate_additivity(
    	(SELECT array_agg(id) FROM nfiesta.t_estimate_conf),
    	true, null, 1E-08);

    -- Vypnutá kontrola geografické additivity

    SELECT * FROM nfiesta.fn_api_get_olap_estimate_additivity(
    	(SELECT array_agg(id) FROM nfiesta.t_estimate_conf),
    	true, 0.000000001, null);

    -- Vypnuté kontroly additivity
    SELECT * FROM nfiesta.fn_api_get_olap_estimate_additivity(
    	(SELECT array_agg(id) FROM nfiesta.t_estimate_conf),
    	true, null, null);

    -- PODÍLY

    -- Kontrola additivity
    SELECT * FROM nfiesta.fn_api_get_olap_estimate_additivity(
    	(SELECT array_agg(id) FROM nfiesta.t_estimate_conf),
    	false, 1E-08, 1E-08);

    -- Vypnutá kontrola atributové additivity

    SELECT * FROM nfiesta.fn_api_get_olap_estimate_additivity(
    	(SELECT array_agg(id) FROM nfiesta.t_estimate_conf),
    	false, null, 1E-08);

    -- Vypnutá kontrola geografické additivity

    SELECT * FROM nfiesta.fn_api_get_olap_estimate_additivity(
    	(SELECT array_agg(id) FROM nfiesta.t_estimate_conf),
    	false, 0.000000001, null);

    -- Vypnuté kontroly additivity
    SELECT * FROM nfiesta.fn_api_get_olap_estimate_additivity(
    	(SELECT array_agg(id) FROM nfiesta.t_estimate_conf),
    	false, null, null);

    */
-- </function>
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- <function function_name="fn_api_get_olap_estimate" function_schema="extschema" src="functions/extschema/gui_api/fn_api_get_olap_estimate.sql">
--
-- Copyright 2017, 2026 NLI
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
--	fn_api_get_olap_estimate
--------------------------------------------------------------------------------;

	-- ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_olap_estimate(int4,int4,int4,int4,int4,int4,int4[],int4[],int4[],int4[],bool,bool,float8,float8,float8);

	-- ALTER EXTENSION nfiesta DROP FUNCTION nfiesta.fn_api_get_olap_estimate(int4,int4,int4,int4,int4,int4,int4[],int4[],int4[],int4[],bool,bool,bool,float8,float8,float8);

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_olap_estimate(int4,int4,int4,int4,int4,int4,int4[],int4[],int4[],int4[],bool,bool,float8,float8,float8);

	DROP FUNCTION IF EXISTS nfiesta.fn_api_get_olap_estimate(int4,int4,int4,int4,int4,int4,int4[],int4[],int4[],int4[],bool,bool,bool,float8,float8,float8);

	CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_olap_estimate
	(
		_numerator_target_variable_id 						int4,
		_denominator_target_variable_id 					int4 		DEFAULT NULL::int4,			-- default 'estimate of total'
		_numerator_area_domain_id 							int4		DEFAULT NULL::int4,			-- default 'altogether' area domain
		_denominator_area_domain_id 						int4 		DEFAULT NULL::int4,			-- default 'altogether' area domain
		_numerator_sub_population_id 						int4 		DEFAULT NULL::int4,			-- default 'altogether' subpopulation
		_denominator_sub_population_id 						int4 		DEFAULT NULL::int4,			-- default 'altogether' subpopulation
		_numerator_phase_estimate_type_id					int4[] 		DEFAULT NULL::int4[],		-- default 'single-phase estimate'
		_denominator_phase_estimate_type_id					int4[] 		DEFAULT NULL::int4[],		-- default 'single-phase estimate'
		_estimation_period_ids 								int4[]		DEFAULT NULL::int4[],		-- default value is specified in the database table column 'default_in_olap'
		_estimation_cell_collection_ids						int4[]		DEFAULT NULL::int4[],		-- the default collection is the one with the minimum number of estimation cells
		_sub_population_subset 								bool	 	DEFAULT TRUE::bool,			-- default true
		_estimation_cells_in_strata							bool		DEFAULT TRUE::bool,			-- default true - estimation cells only inside any stratum
		_is_latest											bool	 	DEFAULT TRUE::bool,	 		-- default the latest estimate
		_attr_additivity_limit								float8		DEFAULT 1E-08::float8,		-- NULL switch off attribute additivy check
		_geo_additivity_limit								float8		DEFAULT 1E-08::float8,		-- NULL switch off geographical additivy check
		_alpha												float8		DEFAULT 0.05				-- significance level
	)
	RETURNS TABLE
	(
		----------------------------------------------------------------------------------------------------
		id													int8,
		----------------------------------------------------------------------------------------------------
		estimation_period_id								int4,
		estimation_cell_id									int4,
		numerator_variable_id								int4,
		denominator_variable_id								int4,
		numerator_phase_estimate_type_id					int4,
		denominator_phase_estimate_type_id					int4,
		----------------------------------------------------------------------------------------------------
		estimation_period_label_cs							varchar(200),
		estimation_period_label_en							varchar(200),
		estimation_period_description_cs					text,
		estimation_period_description_en					text,
		estimate_date_begin									date,
		estimate_date_end									date,
		----------------------------------------------------------------------------------------------------
		estimation_cell_label_cs							varchar(20),
		estimation_cell_label_en							varchar(20),
		estimation_cell_description_cs						text,
		estimation_cell_description_en						text,
		estimation_cell_collection_id						int4,
		estimation_cell_collection_label_cs					varchar(120),
		estimation_cell_collection_label_en					varchar(120),
		estimation_cell_collection_description_cs			text,
		estimation_cell_collection_description_en			text,
		strata												int4[],
		----------------------------------------------------------------------------------------------------
		attribute_category_label_cs							varchar,
		attribute_category_label_en							varchar,
		attribute_category_description_cs					text,
		attribute_category_description_en					text,
		----------------------------------------------------------------------------------------------------
		numerator_phase_estimate_type_label_cs				varchar(120),
		numerator_phase_estimate_type_label_en				varchar(120),
		numerator_phase_estimate_type_description_cs		text,
		numerator_phase_estimate_type_description_en		text,
		----------------------------------------------------------------------------------------------------
		denominator_phase_estimate_type_label_cs			varchar(120),
		denominator_phase_estimate_type_label_en			varchar(120),
		denominator_phase_estimate_type_description_cs		text,
		denominator_phase_estimate_type_description_en		text,
		----------------------------------------------------------------------------------------------------
		numerator_total_estimate_conf_id					int4,
		numerator_total_estimate_conf_name					varchar(250),
		numerator_force_synthetic							bool,
		numerator_panel_refyearset_group_id					int4,
		numerator_panel_refyearset_group_label_cs			varchar(200),
		numerator_panel_refyearset_group_label_en			varchar(200),
		numerator_panel_refyearset_group_description_cs		text,
		numerator_panel_refyearset_group_description_en		text,
		numerator_aux_conf_id								int4,
		numerator_sigma										bool,
		numerator_model_id									int4,
		numerator_model_label_cs							varchar(200),
		numerator_model_label_en							varchar(200),
		numerator_model_description_cs						text,
		numerator_model_description_en						text,
		numerator_param_area_id								int4,
		numerator_param_area_label_cs						varchar(200),
		numerator_param_area_label_en						varchar(200),
		numerator_param_area_description_cs					text,
		numerator_param_area_description_en					text,
		numerator_param_area_type_id						int4,
		numerator_param_area_type_label_cs					varchar(200),
		numerator_param_area_type_label_en					varchar(200),
		numerator_param_area_type_description_cs			text,
		numerator_param_area_type_description_en			text,
		numerator_estimate_conf_id							int4,
		numerator_estimate_type_id							int4,
		numerator_estimate_conf_executor					name,
		----------------------------------------------------------------------------------------------------
		denominator_total_estimate_conf_id					int4,
		denominator_total_estimate_conf_name				varchar(250),
		denominator_force_synthetic							bool,
		denominator_panel_refyearset_group_id				int4,
		denominator_panel_refyearset_group_label_cs			varchar(200),
		denominator_panel_refyearset_group_label_en			varchar(200),
		denominator_panel_refyearset_group_description_cs	text,
		denominator_panel_refyearset_group_description_en	text,
		denominator_aux_conf_id								int4,
		denominator_sigma									bool,
		denominator_model_id								int4,
		denominator_model_label_cs							varchar(200),
		denominator_model_label_en							varchar(200),
		denominator_model_description_cs					text,
		denominator_model_description_en					text,
		denominator_param_area_id							int4,
		denominator_param_area_label_cs						varchar(200),
		denominator_param_area_label_en						varchar(200),
		denominator_param_area_description_cs				text,
		denominator_param_area_description_en				text,
		denominator_param_area_type_id						int4,
		denominator_param_area_type_label_cs				varchar(200),
		denominator_param_area_type_label_en				varchar(200),
		denominator_param_area_type_description_cs			text,
		denominator_param_area_type_description_en			text,
		denominator_estimate_conf_id						int4,
		denominator_estimate_type_id						int4,
		denominator_estimate_conf_executor					name,
		----------------------------------------------------------------------------------------------------
		estimate_conf_id									int4,
		estimate_type_id									int4,
		estimate_conf_executor								name,
		----------------------------------------------------------------------------------------------------
		result_id											int4,
		point_estimate										float8,
		var_estimate										float8,
		std_estimate										float8,
		student_t_quantile									float8,
		confidence_interval									float8,
		lower_bound											float8,
		upper_bound											float8,
		calc_started										timestamptz,
		calc_duration										interval(6),
		extension_version									text,
		sampling_units										json,
		min_ssize											float8,
		act_ssize											int8,
		is_latest											bool,
		calc_executor										name,
		----------------------------------------------------------------------------------------------------
		number_of_historical								int8,
		----------------------------------------------------------------------------------------------------
		estimate_conf_status_id								int4,
		estimate_conf_status_label_cs						varchar(50),
		estimate_conf_status_label_en						varchar(50),
		estimate_conf_status_description_cs					text,
		estimate_conf_status_description_en					text,
		is_configured										bool,
		is_calculated										bool,
		----------------------------------------------------------------------------------------------------
		additivity_id										int4,
		additivity_label_cs									varchar(50),
		additivity_label_en									varchar(50),
		additivity_description_cs							text,
		additivity_description_en							text,
		is_attr_additive									bool,
		is_geo_additive										bool,
		is_additive											bool,
		attr_diffs_downwards								float8[],
		attr_diffs_upwards									float8[],
		geo_diffs_downwards									float8[],
		geo_diffs_upwards									float8[]
		----------------------------------------------------------------------------------------------------
	)
	LANGUAGE sql
	IMMUTABLE
	SECURITY INVOKER
	AS
	$function$

		-- Dimenze výpočetní období
		WITH w_estimation_period AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.id  									AS estimation_period_id,
				----------------------------------------------------------------------------------------------------
				a.label_cs								AS estimation_period_label_cs,
				a.label_en								AS estimation_period_label_en,
				a.description_cs						AS estimation_period_description_cs,
				a.description_en						AS estimation_period_description_en,
				a.estimate_date_begin					AS estimate_date_begin,
				a.estimate_date_end						AS estimate_date_end
				-- a.default_in_olap					AS default_in_olap
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.fn_api_get_list_of_estimation_periods() 				AS a
			WHERE
				-- Pokud není určeno jinak (NULL), načítají se výpočetní období označené v tabulce jako defaultní
				((_estimation_period_ids IS NULL) AND (a.default_in_olap))
			OR
				(a.id = ANY(_estimation_period_ids))
		)
		-- SELECT * FROM w_estimation_period;

		-- Dimenze výpočetní buňka
		,w_estimation_cell AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.id 											AS estimation_cell_id,
				----------------------------------------------------------------------------------------------------
				a.label_cs 										AS estimation_cell_label_cs,
				a.label_en 										AS estimation_cell_label_en,
				a.description_cs 								AS estimation_cell_description_cs,
				a.description_en 								AS estimation_cell_description_en,
				----------------------------------------------------------------------------------------------------
				a.estimation_cell_collection_id 				AS estimation_cell_collection_id,
				a.estimation_cell_collection_label_cs			AS estimation_cell_collection_label_cs,
				a.estimation_cell_collection_label_en			AS estimation_cell_collection_label_en,
				a.estimation_cell_collection_description_cs		AS estimation_cell_collection_description_cs,
				a.estimation_cell_collection_description_en		AS estimation_cell_collection_description_en,
				a.strata										AS strata
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.fn_api_get_list_of_estimation_cells(_estimation_cell_collection_ids, _estimation_cells_in_strata) AS a
		)
		-- SELECT * FROM w_estimation_cell;

		-- Dimenze atributová kategorie
		,w_attribute_category AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.nominator_variable 	AS numerator_variable_id,
				a.denominator_variable 	AS denominator_variable_id,
				----------------------------------------------------------------------------------------------------
				a.label 				AS attribute_category_label_cs,
				a.label_en 				AS attribute_category_label_en,
				a.description			AS attribute_category_description_cs,
				a.description_en		AS attribute_category_description_en
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.fn_get_attribute_categories4target_variable(
					_numerator_target_variable_id, _numerator_area_domain_id, _numerator_sub_population_id,
					_denominator_target_variable_id, _denominator_area_domain_id, _denominator_sub_population_id,
					_sub_population_subset) AS a
		)
		-- SELECT * FROM w_attribute_category;

		-- Dimenze typ odhadu fáze - čitatele
		,w_numerator_phase_estimate_type AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.id					AS numerator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.label_cs				AS numerator_phase_estimate_type_label_cs,
				a.label_en				AS numerator_phase_estimate_type_label_en,
				a.description_cs		AS numerator_phase_estimate_type_description_cs,
				a.description_en		AS numerator_phase_estimate_type_description_en
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.fn_api_get_list_of_phase_estimate_types() AS a
			WHERE
				-- Pokud není určeno jinak (NULL), je vybrán jednofázový odhad
				((_numerator_phase_estimate_type_id IS NULL) AND (a.id = ANY(array[1])))
			OR
				(a.id = ANY(_numerator_phase_estimate_type_id))
		)
		-- SELECT * FROM w_numerator_phase_estimate_type;

		-- Dimenze typ odhadu fáze - jmenovatele
		,w_denominator_phase_estimate_type AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.id					AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.label_cs				AS denominator_phase_estimate_type_label_cs,
				a.label_en				AS denominator_phase_estimate_type_label_en,
				a.description_cs		AS denominator_phase_estimate_type_description_cs,
				a.description_en		AS denominator_phase_estimate_type_description_en
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.fn_api_get_list_of_phase_estimate_types() AS a
			WHERE
				-- Pokud není určeno jinak (NULL), je vybrán jednofázový odhad
				(((_denominator_phase_estimate_type_id IS NULL) AND (a.id = ANY(array[1])))
				OR
				(a.id = ANY(_denominator_phase_estimate_type_id)))
			AND
				(_denominator_target_variable_id IS NOT NULL) --> estimate is ratio

			UNION ALL
			SELECT
				----------------------------------------------------------------------------------------------------
				NULL::int			AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				NULL::varchar		AS denominator_phase_estimate_type_label_cs,
				NULL::varchar		AS denominator_phase_estimate_type_label_en,
				NULL::text			AS denominator_phase_estimate_type_description_cs,
				NULL::text			AS denominator_phase_estimate_type_description_en
				----------------------------------------------------------------------------------------------------
			WHERE
				(_denominator_target_variable_id IS NULL) --> estimate is total
		)
		-- SELECT * FROM w_denominator_phase_estimate_type;

		-- Dimenze
		,w_dimension AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.estimation_period_id								AS estimation_period_id,
				b.estimation_cell_id								AS estimation_cell_id,
				c.numerator_variable_id								AS numerator_variable_id,
				c.denominator_variable_id							AS denominator_variable_id,
				d.numerator_phase_estimate_type_id					AS numerator_phase_estimate_type_id,
				e.denominator_phase_estimate_type_id				AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.estimation_period_label_cs						AS estimation_period_label_cs,
				a.estimation_period_label_en						AS estimation_period_label_en,
				a.estimation_period_description_cs					AS estimation_period_description_cs,
				a.estimation_period_description_en					AS estimation_period_description_en,
				a.estimate_date_begin								AS estimate_date_begin,
				a.estimate_date_end									AS estimate_date_end,
				----------------------------------------------------------------------------------------------------
				b.estimation_cell_label_cs							AS estimation_cell_label_cs,
				b.estimation_cell_label_en							AS estimation_cell_label_en,
				b.estimation_cell_description_cs					AS estimation_cell_description_cs,
				b.estimation_cell_description_en					AS estimation_cell_description_en,
				b.estimation_cell_collection_id						AS estimation_cell_collection_id,
				b.estimation_cell_collection_label_cs				AS estimation_cell_collection_label_cs,
				b.estimation_cell_collection_label_en				AS estimation_cell_collection_label_en,
				b.estimation_cell_collection_description_cs			AS estimation_cell_collection_description_cs,
				b.estimation_cell_collection_description_en			AS estimation_cell_collection_description_en,
				b.strata											AS strata,
				----------------------------------------------------------------------------------------------------
				c.attribute_category_label_cs						AS attribute_category_label_cs,
				c.attribute_category_label_en						AS attribute_category_label_en,
				c.attribute_category_description_cs					AS attribute_category_description_cs,
				c.attribute_category_description_en					AS attribute_category_description_en,
				----------------------------------------------------------------------------------------------------
				d.numerator_phase_estimate_type_label_cs			AS numerator_phase_estimate_type_label_cs,
				d.numerator_phase_estimate_type_label_en			AS numerator_phase_estimate_type_label_en,
				d.numerator_phase_estimate_type_description_cs		AS numerator_phase_estimate_type_description_cs,
				d.numerator_phase_estimate_type_description_en		AS numerator_phase_estimate_type_description_en,
				----------------------------------------------------------------------------------------------------
				e.denominator_phase_estimate_type_label_cs			AS denominator_phase_estimate_type_label_cs,
				e.denominator_phase_estimate_type_label_en			AS denominator_phase_estimate_type_label_en,
				e.denominator_phase_estimate_type_description_cs	AS denominator_phase_estimate_type_description_cs,
				e.denominator_phase_estimate_type_description_en	AS denominator_phase_estimate_type_description_en
				----------------------------------------------------------------------------------------------------
			FROM
				w_estimation_period 								AS a,
				w_estimation_cell									AS b,
				w_attribute_category								AS c,
				w_numerator_phase_estimate_type						AS d,
				w_denominator_phase_estimate_type					AS e
		)
		-- SELECT * FROM w_dimension;

		-- Stav odhadu
		,c_estimate_conf_status AS
		(
			SELECT
				100													::int4			AS id,
				'není provedena konfigurace odhadu'					::varchar(50)	AS label_cs,
				'missing estimate configuration'					::varchar(50)	AS label_en,
				'není provedena konfigurace odhadu'					::text			AS description_cs,
				'missing estimate configuration'					::text			AS description_en,
				false												::bool			AS is_configured,
				false												::bool			AS is_calculated
			UNION ALL SELECT
				200													::int4			AS id,
				'není vypočten odhad'								::varchar(50)	AS label_cs,
				'missing estimate calculation'						::varchar(50)	AS label_en,
				'není vypočten odhad'								::text			AS description_cs,
				'missing estimate calculation'						::text			AS description_en,
				true												::bool			AS is_configured,
				false												::bool			AS is_calculated
			UNION ALL SELECT
				300													::int4			AS id,
				'odhad byl vypočten'								::varchar(50)	AS label_cs,
				'estimate was calculated'							::varchar(50)	AS label_en,
				'odhad byl vypočten'								::text			AS description_cs,
				'estimate was calculated'							::text			AS description_en,
				true												::bool			AS is_configured,
				true												::bool			AS is_calculated
		)
		-- SELECT * FROM c_estimate_conf_status;

		-- Konfigurace pomocné proměnné
		,w_aux_conf AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.id							AS aux_conf_id,
				-- a.description				AS aux_conf_description,
				a.sigma							AS sigma,
				-- a.panel_refyearset_group 	AS aux_conf_panel_refyearset_group_id,
				----------------------------------------------------------------------------------------------------
				a.model							AS model_id,
				b.label 						AS model_label_cs,
				b.label_en 						AS model_label_en,
				b.description 					AS model_description_cs,
				b.description_en 				AS model_description_en,
				----------------------------------------------------------------------------------------------------
				a.param_area					AS param_area_id,
				c.cell 							AS cell_id,  								-- gid from f_a_cell
				c.estimation_cell				AS estimation_cell_id,						-- id from c_estimation_cell
				c.label							AS param_area_label_cs,
				c.label_en 						AS param_area_label_en,
				c.description 					AS param_area_description_cs,
				c.description_en 				AS param_area_description_en,
				-- c.geom						AS param_area_geometry,
				----------------------------------------------------------------------------------------------------
				c.param_area_type 				AS param_area_type_id,
				d.label							AS param_area_type_label_cs,
				d.label_en 						AS param_area_type_label_en,
				d.description 					AS param_area_type_description_cs,
				d.description_en 				AS param_area_type_description_en
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.t_aux_conf 			AS a

			LEFT JOIN
				nfiesta.t_model 			AS b
			ON
				(a.model =  b.id)

			LEFT JOIN
				nfiesta.f_a_param_area		AS c
			ON
				(a.param_area = c.gid)

			LEFT JOIN
				nfiesta.c_param_area_type	AS d
			ON
				(c.param_area_type = d.id)

		)
		-- SELECT * FROM w_aux_conf

		-- Konfigurace úhrnu čitatele
		,w_numerator_total_estimate_conf AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.estimation_period 					AS numerator_estimation_period_id,
				a.estimation_cell 						AS numerator_estimation_cell_id,
				a.variable 								AS numerator_variable_id,
				a.phase_estimate_type   				AS numerator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.id									AS numerator_total_estimate_conf_id,
				a.total_estimate_conf					AS numerator_total_estimate_conf_name,
				a.force_synthetic						AS numerator_force_synthetic,
				-- a.panel_refyearset_groups_by_strata 	AS numerator_panel_refyearset_groups_by_strata,
				----------------------------------------------------------------------------------------------------
				a.panel_refyearset_group 				AS numerator_panel_refyearset_group_id,
				b.label									AS numerator_panel_refyearset_group_label_cs,
				b.label_en								AS numerator_panel_refyearset_group_label_en,
				b.description 							AS numerator_panel_refyearset_group_description_cs,
				b.description_en 						AS numerator_panel_refyearset_group_description_en,
				----------------------------------------------------------------------------------------------------
				a.aux_conf								AS numerator_aux_conf_id,
				-- c.aux_conf_description				AS numerator_aux_conf_description,
				c.sigma									AS numerator_sigma,
				-- c.aux_conf_panel_refyearset_group_id	AS numerator_aux_conf_panel_refyearset_group_id,
				----------------------------------------------------------------------------------------------------
				c.model_id								AS numerator_model_id,
				c.model_label_cs					    AS numerator_model_label_cs,
				c.model_label_en						AS numerator_model_label_en,
				c.model_description_cs 					AS numerator_model_description_cs,
				c.model_description_en 					AS numerator_model_description_en,
				----------------------------------------------------------------------------------------------------
				c.param_area_id							AS numerator_param_area_id,
				-- c.param_cell_id 						AS numerator_param_cell_id,  			-- gid from f_a_cell
				-- c.param_estimation_cell_id			AS numerator_param_estimation_cell_id,	-- id from c_estimation_cell
				c.param_area_label_cs					AS numerator_param_area_label_cs,
				c.param_area_label_en 					AS numerator_param_area_label_en,
				c.param_area_description_cs 			AS numerator_param_area_description_cs,
				c.param_area_description_en 			AS numerator_param_area_description_en,
				-- c.param_area_geometry				AS numerator_param_area_geometry,
				----------------------------------------------------------------------------------------------------
				c.param_area_type_id 					AS numerator_param_area_type_id,
				c.param_area_type_label_cs 				AS numerator_param_area_type_label_cs,
				c.param_area_type_label_en 				AS numerator_param_area_type_label_en,
				c.param_area_type_description_cs 		AS numerator_param_area_type_description_cs,
				c.param_area_type_description_en 		AS numerator_param_area_type_description_en
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.t_total_estimate_conf 			AS a

			LEFT JOIN
				nfiesta.c_panel_refyearset_group 		AS b
			ON
				(a.panel_refyearset_group = b.id)

			LEFT JOIN
				w_aux_conf								AS c
			ON
				(a.aux_conf = c.aux_conf_id)

			WHERE
				a.estimation_period IN (SELECT DISTINCT estimation_period_id FROM w_dimension) AND
				a.estimation_cell IN (SELECT DISTINCT estimation_cell_id FROM w_dimension) AND
				a.variable IN (SELECT DISTINCT numerator_variable_id FROM w_dimension) AND
				a.phase_estimate_type IN (SELECT DISTINCT numerator_phase_estimate_type_id FROM w_dimension)
		)
		-- SELECT * FROM w_numerator_total_estimate_conf;

		-- Konfigurace úhrnu jmenovatele
		,w_denominator_total_estimate_conf AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.estimation_period 					AS denominator_estimation_period_id,
				a.estimation_cell 						AS denominator_estimation_cell_id,
				a.variable 								AS denominator_variable_id,
				a.phase_estimate_type   				AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.id									AS denominator_total_estimate_conf_id,
				a.total_estimate_conf					AS denominator_total_estimate_conf_name,
				a.force_synthetic						AS denominator_force_synthetic,
				-- a.panel_refyearset_groups_by_strata 	AS denominator_panel_refyearset_groups_by_strata,
				----------------------------------------------------------------------------------------------------
				a.panel_refyearset_group 				AS denominator_panel_refyearset_group_id,
				b.label									AS denominator_panel_refyearset_group_label_cs,
				b.label_en								AS denominator_panel_refyearset_group_label_en,
				b.description 							AS denominator_panel_refyearset_group_description_cs,
				b.description_en 						AS denominator_panel_refyearset_group_description_en,
				----------------------------------------------------------------------------------------------------
				a.aux_conf								AS denominator_aux_conf_id,
				-- c.aux_conf_description				AS denominator_aux_conf_description,
				c.sigma									AS denominator_sigma,
				-- c.aux_conf_panel_refyearset_group_id	AS denominator_aux_conf_panel_refyearset_group_id,
				----------------------------------------------------------------------------------------------------
				c.model_id								AS denominator_model_id,
				c.model_label_cs 						AS denominator_model_label_cs,
				c.model_label_en 						AS denominator_model_label_en,
				c.model_description_cs 					AS denominator_model_description_cs,
				c.model_description_en 					AS denominator_model_description_en,
				----------------------------------------------------------------------------------------------------
				c.param_area_id							AS denominator_param_area_id,
				-- c.param_cell_id 						AS denominator_param_cell_id,  			-- gid from f_a_cell
				-- c.param_estimation_cell_id			AS denominator_param_estimation_cell_id,	-- id from c_estimation_cell
				c.param_area_label_cs					AS denominator_param_area_label_cs,
				c.param_area_label_en 					AS denominator_param_area_label_en,
				c.param_area_description_cs				AS denominator_param_area_description_cs,
				c.param_area_description_en 			AS denominator_param_area_description_en,
				-- c.param_area_geometry				AS denominator_param_area_geometry,
				----------------------------------------------------------------------------------------------------
				c.param_area_type_id 					AS denominator_param_area_type_id,
				c.param_area_type_label_cs				AS denominator_param_area_type_label_cs,
				c.param_area_type_label_en				AS denominator_param_area_type_label_en,
				c.param_area_type_description_cs 		AS denominator_param_area_type_description_cs,
				c.param_area_type_description_en 		AS denominator_param_area_type_description_en
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.t_total_estimate_conf 			AS a

			LEFT JOIN
				nfiesta.c_panel_refyearset_group 		AS b
			ON
				(a.panel_refyearset_group = b.id)

			LEFT JOIN
				w_aux_conf								AS c
			ON
				(a.aux_conf = c.aux_conf_id)

			WHERE
				a.estimation_period IN (SELECT DISTINCT estimation_period_id FROM w_dimension) AND
				a.estimation_cell IN (SELECT DISTINCT estimation_cell_id FROM w_dimension) AND
				a.variable IN (SELECT DISTINCT denominator_variable_id FROM w_dimension) AND
				a.phase_estimate_type IN (SELECT DISTINCT denominator_phase_estimate_type_id FROM w_dimension)
		)
		-- SELECT * FROM w_denominator_total_estimate_conf;

		-- Konfigurace odhadu čitatele
		,w_numerator_estimate_conf AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				b.numerator_estimation_period_id 						AS numerator_estimation_period_id,
				b.numerator_estimation_cell_id 							AS numerator_estimation_cell_id,
				b.numerator_variable_id 								AS numerator_variable_id,
				b.numerator_phase_estimate_type_id   					AS numerator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.total_estimate_conf 									AS numerator_total_estimate_conf_id,
				b.numerator_total_estimate_conf_name					AS numerator_total_estimate_conf_name,
				b.numerator_force_synthetic								AS numerator_force_synthetic,
				-- b.numerator_panel_refyearset_groups_by_strata 		AS numerator_panel_refyearset_groups_by_strata,
				b.numerator_panel_refyearset_group_id 					AS numerator_panel_refyearset_group_id,
				b.numerator_panel_refyearset_group_label_cs				AS numerator_panel_refyearset_group_label_cs,
				b.numerator_panel_refyearset_group_label_en				AS numerator_panel_refyearset_group_label_en,
				b.numerator_panel_refyearset_group_description_cs 		AS numerator_panel_refyearset_group_description_cs,
				b.numerator_panel_refyearset_group_description_en 		AS numerator_panel_refyearset_group_description_en,
				b.numerator_aux_conf_id									AS numerator_aux_conf_id,
				-- b.numerator_aux_conf_description						AS numerator_aux_conf_description,
				b.numerator_sigma										AS numerator_sigma,
				-- b.numerator_aux_conf_panel_refyearset_group_id 		AS numerator_aux_conf_panel_refyearset_group_id,
				b.numerator_model_id									AS numerator_model_id,
				b.numerator_model_label_cs 								AS numerator_model_label_cs,
				b.numerator_model_label_en 								AS numerator_model_label_en,
				b.numerator_model_description_cs 						AS numerator_model_description_cs,
				b.numerator_model_description_en 						AS numerator_model_description_en,
				b.numerator_param_area_id								AS numerator_param_area_id,
				-- b.numerator_param_cell_id 							AS numerator_param_cell_id,  			-- gid from f_a_cell
				-- b.param_area_code									AS numerator_param_estimation_cell_id,	-- id from c_estimation_cell
				b.numerator_param_area_label_cs							AS numerator_param_area_label_cs,
				b.numerator_param_area_label_en 						AS numerator_param_area_label_en,
				b.numerator_param_area_description_cs 					AS numerator_param_area_description_cs,
				b.numerator_param_area_description_en 					AS numerator_param_area_description_en,
				-- b.numerator_param_area_geometry						AS numerator_param_area_geometry,
				b.numerator_param_area_type_id 							AS numerator_param_area_type_id,
				b.numerator_param_area_type_label_cs 					AS numerator_param_area_type_label_cs,
				b.numerator_param_area_type_label_en 					AS numerator_param_area_type_label_en,
				b.numerator_param_area_type_description_cs 				AS numerator_param_area_type_description_cs,
				b.numerator_param_area_type_description_en 				AS numerator_param_area_type_description_en,
				----------------------------------------------------------------------------------------------------
				a.id													AS numerator_estimate_conf_id,
				a.estimate_type											AS numerator_estimate_type_id,
				a.executor 												AS numerator_estimate_conf_executor
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.t_estimate_conf 								AS a

			INNER JOIN
				w_numerator_total_estimate_conf 						AS b
			ON
				(a.total_estimate_conf = b.numerator_total_estimate_conf_id)

			WHERE
				(a.estimate_type = 1)
		)
		-- SELECT * FROM w_numerator_estimate_conf;

		-- Konfigurace odhadu jmenovatele
		,w_denominator_estimate_conf AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				b.denominator_estimation_period_id 						AS denominator_estimation_period_id,
				b.denominator_estimation_cell_id 						AS denominator_estimation_cell_id,
				b.denominator_variable_id 								AS denominator_variable_id,
				b.denominator_phase_estimate_type_id   					AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.total_estimate_conf									AS denominator_total_estimate_conf_id,
				b.denominator_total_estimate_conf_name					AS denominator_total_estimate_conf_name,
				b.denominator_force_synthetic							AS denominator_force_synthetic,
				-- b.denominator_panel_refyearset_groups_by_strata 		AS denominator_panel_refyearset_groups_by_strata,
				b.denominator_panel_refyearset_group_id 				AS denominator_panel_refyearset_group_id,
				b.denominator_panel_refyearset_group_label_cs			AS denominator_panel_refyearset_group_label_cs,
				b.denominator_panel_refyearset_group_label_en			AS denominator_panel_refyearset_group_label_en,
				b.denominator_panel_refyearset_group_description_cs 	AS denominator_panel_refyearset_group_description_cs,
				b.denominator_panel_refyearset_group_description_en 	AS denominator_panel_refyearset_group_description_en,
				b.denominator_aux_conf_id								AS denominator_aux_conf_id,
				-- b.denominator_aux_conf_description					AS denominator_aux_conf_description,
				b.denominator_sigma										AS denominator_sigma,
				-- b.denominator_aux_conf_panel_refyearset_group_id 	AS denominator_aux_conf_panel_refyearset_group_id,
				b.denominator_model_id									AS denominator_model_id,
				b.denominator_model_label_cs 							AS denominator_model_label_cs,
				b.denominator_model_label_en 							AS denominator_model_label_en,
				b.denominator_model_description_cs 						AS denominator_model_description_cs,
				b.denominator_model_description_en 						AS denominator_model_description_en,
				b.denominator_param_area_id								AS denominator_param_area_id,
				-- b.denominator_param_cell_id 							AS denominator_param_cell_id,  				-- gid from f_a_cell
				-- b.denominator_param_estimation_cell_id				AS denominator_param_estimation_cell_id,	-- id from c_estimation_cell
				b.denominator_param_area_label_cs						AS denominator_param_area_label_cs,
				b.denominator_param_area_label_en 						AS denominator_param_area_label_en,
				b.denominator_param_area_description_cs 				AS denominator_param_area_description_cs,
				b.denominator_param_area_description_en 				AS denominator_param_area_description_en,
				-- b.denominator_param_area_geometry					AS denominator_param_area_geometry,
				b.denominator_param_area_type_id 						AS denominator_param_area_type_id,
				b.denominator_param_area_type_label_cs 					AS denominator_param_area_type_label_cs,
				b.denominator_param_area_type_label_en 					AS denominator_param_area_type_label_en,
				b.denominator_param_area_type_description_cs 			AS denominator_param_area_type_description_cs,
				b.denominator_param_area_type_description_en 			AS denominator_param_area_type_description_en,
				----------------------------------------------------------------------------------------------------
				a.id													AS denominator_estimate_conf_id,
				a.estimate_type											AS denominator_estimate_type_id,
				a.executor 												AS denominator_estimate_conf_executor
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.t_estimate_conf 								AS a

			INNER JOIN
				w_denominator_total_estimate_conf 						AS b
			ON
				(a.total_estimate_conf = b.denominator_total_estimate_conf_id)

			WHERE
				(a.estimate_type = 1)
		)
		-- SELECT * FROM w_denominator_estimate_conf;

		-- Konfigurace odhadu
		,w_configuration AS
		(
			-- Konfigurace odhadu podílu
			SELECT
				----------------------------------------------------------------------------------------------------
				b.numerator_estimation_period_id 						AS numerator_estimation_period_id,
				c.denominator_estimation_period_id 						AS denominator_estimation_period_id,
				b.numerator_estimation_cell_id 							AS numerator_estimation_cell_id,
				c.denominator_estimation_cell_id 						AS denominator_estimation_cell_id,
				b.numerator_variable_id 								AS numerator_variable_id,
				c.denominator_variable_id 								AS denominator_variable_id,
				b.numerator_phase_estimate_type_id   					AS numerator_phase_estimate_type_id,
				c.denominator_phase_estimate_type_id   					AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.total_estimate_conf									AS numerator_total_estimate_conf_id,
				b.numerator_total_estimate_conf_name					AS numerator_total_estimate_conf_name,
				b.numerator_force_synthetic								AS numerator_force_synthetic,
				-- b.numerator_panel_refyearset_groups_by_strata 		AS numerator_panel_refyearset_groups_by_strata,
				b.numerator_panel_refyearset_group_id 					AS numerator_panel_refyearset_group_id,
				b.numerator_panel_refyearset_group_label_cs				AS numerator_panel_refyearset_group_label_cs,
				b.numerator_panel_refyearset_group_label_en				AS numerator_panel_refyearset_group_label_en,
				b.numerator_panel_refyearset_group_description_cs 		AS numerator_panel_refyearset_group_description_cs,
				b.numerator_panel_refyearset_group_description_en 		AS numerator_panel_refyearset_group_description_en,
				b.numerator_aux_conf_id									AS numerator_aux_conf_id,
				-- b.numerator_aux_conf_description						AS numerator_aux_conf_description,
				b.numerator_sigma										AS numerator_sigma,
				-- b.numerator_aux_conf_panel_refyearset_group_id 		AS numerator_aux_conf_panel_refyearset_group_id,
				b.numerator_model_id									AS numerator_model_id,
				b.numerator_model_label_cs 								AS numerator_model_label_cs,
				b.numerator_model_label_en 								AS numerator_model_label_en,
				b.numerator_model_description_cs 						AS numerator_model_description_cs,
				b.numerator_model_description_en 						AS numerator_model_description_en,
				b.numerator_param_area_id								AS numerator_param_area_id,
				-- b.numerator_param_cell_id 							AS numerator_param_cell_id,  			-- gid from f_a_cell
				-- b.param_area_code									AS numerator_param_estimation_cell_id,	-- id from c_estimation_cell
				b.numerator_param_area_label_cs							AS numerator_param_area_label_cs,
				b.numerator_param_area_label_en 						AS numerator_param_area_label_en,
				b.numerator_param_area_description_cs 					AS numerator_param_area_description_cs,
				b.numerator_param_area_description_en 					AS numerator_param_area_description_en,
				-- b.numerator_param_area_geometry						AS numerator_param_area_geometry,
				b.numerator_param_area_type_id 							AS numerator_param_area_type_id,
				b.numerator_param_area_type_label_cs 					AS numerator_param_area_type_label_cs,
				b.numerator_param_area_type_label_en 					AS numerator_param_area_type_label_en,
				b.numerator_param_area_type_description_cs 				AS numerator_param_area_type_description_cs,
				b.numerator_param_area_type_description_en 				AS numerator_param_area_type_description_en,
				b.numerator_estimate_conf_id							AS numerator_estimate_conf_id,
				b.numerator_estimate_type_id							AS numerator_estimate_type_id,
				b.numerator_estimate_conf_executor 						AS numerator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.denominator											AS denominator_total_estimate_conf_id,
				c.denominator_total_estimate_conf_name					AS denominator_total_estimate_conf_name,
				c.denominator_force_synthetic							AS denominator_force_synthetic,
				-- c.denominator_panel_refyearset_groups_by_strata 		AS denominator_panel_refyearset_groups_by_strata,
				c.denominator_panel_refyearset_group_id 				AS denominator_panel_refyearset_group_id,
				c.denominator_panel_refyearset_group_label_cs			AS denominator_panel_refyearset_group_label_cs,
				c.denominator_panel_refyearset_group_label_en			AS denominator_panel_refyearset_group_label_en,
				c.denominator_panel_refyearset_group_description_cs 	AS denominator_panel_refyearset_group_description_cs,
				c.denominator_panel_refyearset_group_description_en 	AS denominator_panel_refyearset_group_description_en,
				c.denominator_aux_conf_id								AS denominator_aux_conf_id,
				-- c.denominator_aux_conf_description					AS denominator_aux_conf_description,
				c.denominator_sigma										AS denominator_sigma,
				-- c.denominator_aux_conf_panel_refyearset_group_id 	AS denominator_aux_conf_panel_refyearset_group_id,
				c.denominator_model_id									AS denominator_model_id,
				c.denominator_model_label_cs 							AS denominator_model_label_cs,
				c.denominator_model_label_en 							AS denominator_model_label_en,
				c.denominator_model_description_cs 						AS denominator_model_description_cs,
				c.denominator_model_description_en 						AS denominator_model_description_en,
				c.denominator_param_area_id								AS denominator_param_area_id,
				-- b.denominator_param_cell_id 							AS denominator_param_cell_id,  				-- gid from f_a_cell
				-- b.denominator_param_estimation_cell_id				AS denominator_param_estimation_cell_id,	-- id from c_estimation_cell
				c.denominator_param_area_label_cs						AS denominator_param_area_label_cs,
				c.denominator_param_area_label_en 						AS denominator_param_area_label_en,
				c.denominator_param_area_description_cs 				AS denominator_param_area_description_cs,
				c.denominator_param_area_description_en 				AS denominator_param_area_description_en,
				-- b.denominator_param_area_geometry					AS denominator_param_area_geometry,
				c.denominator_param_area_type_id 						AS denominator_param_area_type_id,
				c.denominator_param_area_type_label_cs 					AS denominator_param_area_type_label_cs,
				c.denominator_param_area_type_label_en 					AS denominator_param_area_type_label_en,
				c.denominator_param_area_type_description_cs 			AS denominator_param_area_type_description_cs,
				c.denominator_param_area_type_description_en 			AS denominator_param_area_type_description_en,
				c.denominator_estimate_conf_id							AS denominator_estimate_conf_id,
				c.denominator_estimate_type_id							AS denominator_estimate_type_id,
				c.denominator_estimate_conf_executor 					AS denominator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.id													AS estimate_conf_id,
				a.estimate_type 										AS estimate_type_id,
				a.executor 												AS estimate_conf_executor
				----------------------------------------------------------------------------------------------------
			FROM
				nfiesta.t_estimate_conf 								AS a

			INNER JOIN
				w_numerator_estimate_conf 								AS b
			ON
				(a.total_estimate_conf = b.numerator_total_estimate_conf_id)

			INNER JOIN
				w_denominator_estimate_conf 							AS c
			ON
				(a.denominator = c.denominator_total_estimate_conf_id)

			WHERE
				(a.estimate_type = 2)
			AND
				(_denominator_target_variable_id IS NOT NULL) --> estimate is ratio

			-- Konfigurace odhadu úhrnu
			UNION ALL
			SELECT
				----------------------------------------------------------------------------------------------------
				a.numerator_estimation_period_id 						AS numerator_estimation_period_id,
				NULL::int4												AS denominator_estimation_period_id,
				a.numerator_estimation_cell_id 							AS numerator_estimation_cell_id,
				NULL::int4												AS denominator_estimation_cell_id,
				a.numerator_variable_id 								AS numerator_variable_id,
				NULL::int4 												AS denominator_variable_id,
				a.numerator_phase_estimate_type_id   					AS numerator_phase_estimate_type_id,
				NULL::int4  											AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.numerator_total_estimate_conf_id						AS numerator_total_estimate_conf_id,
				a.numerator_total_estimate_conf_name					AS numerator_total_estimate_conf_name,
				a.numerator_force_synthetic								AS numerator_force_synthetic,
				-- a.numerator_panel_refyearset_groups_by_strata 		AS numerator_panel_refyearset_groups_by_strata,
				a.numerator_panel_refyearset_group_id 					AS numerator_panel_refyearset_group_id,
				a.numerator_panel_refyearset_group_label_cs				AS numerator_panel_refyearset_group_label_cs,
				a.numerator_panel_refyearset_group_label_en				AS numerator_panel_refyearset_group_label_en,
				a.numerator_panel_refyearset_group_description_cs 		AS numerator_panel_refyearset_group_description_cs,
				a.numerator_panel_refyearset_group_description_en 		AS numerator_panel_refyearset_group_description_en,
				a.numerator_aux_conf_id									AS numerator_aux_conf_id,
				-- a.numerator_aux_conf_description						AS numerator_aux_conf_description,
				a.numerator_sigma										AS numerator_sigma,
				-- a.numerator_aux_conf_panel_refyearset_group_id 		AS numerator_aux_conf_panel_refyearset_group_id,
				a.numerator_model_id									AS numerator_model_id,
				a.numerator_model_label_cs 								AS numerator_model_label_cs,
				a.numerator_model_label_en 								AS numerator_model_label_en,
				a.numerator_model_description_cs 						AS numerator_model_description_cs,
				a.numerator_model_description_en 						AS numerator_model_description_en,
				a.numerator_param_area_id								AS numerator_param_area_id,
				-- a.numerator_param_cell_id 							AS numerator_param_cell_id,  			-- gid from f_a_cell
				-- a.param_area_code									AS numerator_param_estimation_cell_id,	-- id from c_estimation_cell
				a.numerator_param_area_label_cs							AS numerator_param_area_label_cs,
				a.numerator_param_area_label_en 						AS numerator_param_area_label_en,
				a.numerator_param_area_description_cs 					AS numerator_param_area_description_cs,
				a.numerator_param_area_description_en 					AS numerator_param_area_description_en,
				-- a.numerator_param_area_geometry						AS numerator_param_area_geometry,
				a.numerator_param_area_type_id 							AS numerator_param_area_type_id,
				a.numerator_param_area_type_label_cs 					AS numerator_param_area_type_label_cs,
				a.numerator_param_area_type_label_en 					AS numerator_param_area_type_label_en,
				a.numerator_param_area_type_description_cs 				AS numerator_param_area_type_description_cs,
				a.numerator_param_area_type_description_en 				AS numerator_param_area_type_description_en,
				a.numerator_estimate_conf_id							AS numerator_estimate_conf_id,
				a.numerator_estimate_type_id							AS numerator_estimate_type_id,
				a.numerator_estimate_conf_executor 						AS numerator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				NULL::int4												AS denominator_total_estimate_conf_id,
				NULL::varchar(250)										AS denominator_total_estimate_conf_name,
				NULL::bool												AS denominator_force_synthetic,
				-- NULL::_int4 											AS denominator_panel_refyearset_groups_by_strata,
				NULL::int4 												AS denominator_panel_refyearset_group_id,
				NULL::varchar(200)										AS denominator_panel_refyearset_group_label_cs,
				NULL::varchar(200)										AS denominator_panel_refyearset_group_label_en,
				NULL::text 												AS denominator_panel_refyearset_group_description_cs,
				NULL::text 												AS denominator_panel_refyearset_group_description_en,
				NULL::int4												AS denominator_aux_conf_id,
				-- NULL::text											AS denominator_aux_conf_description,
				NULL::bool												AS denominator_sigma,
				-- NULL::int4											AS denominator_aux_conf_panel_refyearset_group_id,
				NULL::int4												AS denominator_model_id,
				NULL::varchar(200)										AS denominator_model_label_cs,
				NULL::varchar(200)										AS denominator_model_label_en,
				NULL::text 												AS denominator_model_description_cs,
				NULL::text												AS denominator_model_description_en,
				NULL::int4												AS denominator_param_area_id,
				-- NULL::int4											AS denominator_param_cell_id,  				-- gid from f_a_cell
				-- NULL::varchar(100)									AS denominator_param_estimation_cell_id,	-- id from c_estimation_cell
				NULL::varchar(200)										AS denominator_param_area_label_cs,
				NULL::varchar(200)										AS denominator_param_area_label_en,
				NULL::text 												AS denominator_param_area_description_cs,
				NULL::text 												AS denominator_param_area_description_en,
				-- NULL::geometry(MULTIPOLYGON)							AS denominator_param_area_geometry,
				NULL::int4 												AS denominator_param_area_type_id,
				NULL::varchar(200) 										AS denominator_param_area_type_label_cs,
				NULL::varchar(200)										AS denominator_param_area_type_label_en,
				NULL::text 												AS denominator_param_area_type_description_cs,
				NULL::text 												AS denominator_param_area_type_description_en,
				NULL::int4												AS denominator_estimate_conf_id,
				NULL::int4												AS denominator_estimate_type_id,
				NULL::name												AS denominator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.numerator_estimate_conf_id							AS estimate_conf_id,
				a.numerator_estimate_type_id 							AS estimate_type_id,
				a.numerator_estimate_conf_executor 						AS estimate_conf_executor
				----------------------------------------------------------------------------------------------------
			FROM
				w_numerator_estimate_conf								AS a
			WHERE
				(_denominator_target_variable_id IS NULL) --> estimate is total
		)
		-- SELECT * FROM w_configuration;

		-- Všechny výsledky odhadu
		,w_all_result AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.numerator_estimation_period_id 						AS numerator_estimation_period_id,
				a.denominator_estimation_period_id 						AS denominator_estimation_period_id,
				a.numerator_estimation_cell_id 							AS numerator_estimation_cell_id,
				a.denominator_estimation_cell_id 						AS denominator_estimation_cell_id,
				a.numerator_variable_id 								AS numerator_variable_id,
				a.denominator_variable_id 								AS denominator_variable_id,
				a.numerator_phase_estimate_type_id   					AS numerator_phase_estimate_type_id,
				a.denominator_phase_estimate_type_id   					AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.numerator_total_estimate_conf_id						AS numerator_total_estimate_conf_id,
				a.numerator_total_estimate_conf_name					AS numerator_total_estimate_conf_name,
				a.numerator_force_synthetic								AS numerator_force_synthetic,
				-- a.numerator_panel_refyearset_groups_by_strata 		AS numerator_panel_refyearset_groups_by_strata,
				a.numerator_panel_refyearset_group_id 					AS numerator_panel_refyearset_group_id,
				a.numerator_panel_refyearset_group_label_cs				AS numerator_panel_refyearset_group_label_cs,
				a.numerator_panel_refyearset_group_label_en				AS numerator_panel_refyearset_group_label_en,
				a.numerator_panel_refyearset_group_description_cs 		AS numerator_panel_refyearset_group_description_cs,
				a.numerator_panel_refyearset_group_description_en 		AS numerator_panel_refyearset_group_description_en,
				a.numerator_aux_conf_id									AS numerator_aux_conf_id,
				-- a.numerator_aux_conf_description						AS numerator_aux_conf_description,
				a.numerator_sigma										AS numerator_sigma,
				-- a.numerator_aux_conf_panel_refyearset_group_id 		AS numerator_aux_conf_panel_refyearset_group_id,
				a.numerator_model_id									AS numerator_model_id,
				a.numerator_model_label_cs 								AS numerator_model_label_cs,
				a.numerator_model_label_en 								AS numerator_model_label_en,
				a.numerator_model_description_cs 						AS numerator_model_description_cs,
				a.numerator_model_description_en 						AS numerator_model_description_en,
				a.numerator_param_area_id								AS numerator_param_area_id,
				-- a.numerator_param_cell_id 							AS numerator_param_cell_id,  			-- gid from f_a_cell
				-- a.param_area_code									AS numerator_param_estimation_cell_id,	-- id from c_estimation_cell
				a.numerator_param_area_label_cs							AS numerator_param_area_label_cs,
				a.numerator_param_area_label_en 						AS numerator_param_area_label_en,
				a.numerator_param_area_description_cs 					AS numerator_param_area_description_cs,
				a.numerator_param_area_description_en 					AS numerator_param_area_description_en,
				-- a.numerator_param_area_geometry						AS numerator_param_area_geometry,
				a.numerator_param_area_type_id 							AS numerator_param_area_type_id,
				a.numerator_param_area_type_label_cs 					AS numerator_param_area_type_label_cs,
				a.numerator_param_area_type_label_en 					AS numerator_param_area_type_label_en,
				a.numerator_param_area_type_description_cs 				AS numerator_param_area_type_description_cs,
				a.numerator_param_area_type_description_en 				AS numerator_param_area_type_description_en,
				a.numerator_estimate_conf_id							AS numerator_estimate_conf_id,
				a.numerator_estimate_type_id							AS numerator_estimate_type_id,
				a.numerator_estimate_conf_executor 						AS numerator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.denominator_total_estimate_conf_id					AS denominator_total_estimate_conf_id,
				a.denominator_total_estimate_conf_name					AS denominator_total_estimate_conf_name,
				a.denominator_force_synthetic							AS denominator_force_synthetic,
				-- a.denominator_panel_refyearset_groups_by_strata 		AS denominator_panel_refyearset_groups_by_strata,
				a.denominator_panel_refyearset_group_id 				AS denominator_panel_refyearset_group_id,
				a.denominator_panel_refyearset_group_label_cs			AS denominator_panel_refyearset_group_label_cs,
				a.denominator_panel_refyearset_group_label_en			AS denominator_panel_refyearset_group_label_en,
				a.denominator_panel_refyearset_group_description_cs 	AS denominator_panel_refyearset_group_description_cs,
				a.denominator_panel_refyearset_group_description_en 	AS denominator_panel_refyearset_group_description_en,
				a.denominator_aux_conf_id								AS denominator_aux_conf_id,
				-- a.denominator_aux_conf_description					AS denominator_aux_conf_description,
				a.denominator_sigma										AS denominator_sigma,
				-- a.denominator_aux_conf_panel_refyearset_group_id 	AS denominator_aux_conf_panel_refyearset_group_id,
				a.denominator_model_id									AS denominator_model_id,
				a.denominator_model_label_cs 							AS denominator_model_label_cs,
				a.denominator_model_label_en 							AS denominator_model_label_en,
				a.denominator_model_description_cs 						AS denominator_model_description_cs,
				a.denominator_model_description_en 						AS denominator_model_description_en,
				a.denominator_param_area_id								AS denominator_param_area_id,
				-- a.denominator_param_cell_id 							AS denominator_param_cell_id,  				-- gid from f_a_cell
				-- a.denominator_param_estimation_cell_id				AS denominator_param_estimation_cell_id,	-- id from c_estimation_cell
				a.denominator_param_area_label_cs						AS denominator_param_area_label_cs,
				a.denominator_param_area_label_en 						AS denominator_param_area_label_en,
				a.denominator_param_area_description_cs 				AS denominator_param_area_description_cs,
				a.denominator_param_area_description_en 				AS denominator_param_area_description_en,
				-- a.denominator_param_area_geometry					AS denominator_param_area_geometry,
				a.denominator_param_area_type_id 						AS denominator_param_area_type_id,
				a.denominator_param_area_type_label_cs 					AS denominator_param_area_type_label_cs,
				a.denominator_param_area_type_label_en 					AS denominator_param_area_type_label_en,
				a.denominator_param_area_type_description_cs 			AS denominator_param_area_type_description_cs,
				a.denominator_param_area_type_description_en 			AS denominator_param_area_type_description_en,
				a.denominator_estimate_conf_id							AS denominator_estimate_conf_id,
				a.denominator_estimate_type_id							AS denominator_estimate_type_id,
				a.denominator_estimate_conf_executor 					AS denominator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.estimate_conf_id										AS estimate_conf_id,
				a.estimate_type_id 										AS estimate_type_id,
				a.estimate_conf_executor 								AS estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				b.id																						AS result_id,
				b.point																						AS point_estimate,
				b.var																						AS var_estimate,

				CASE
				WHEN (b.var < 0) THEN null::double precision
				ELSE sqrt(b.var)
				END																							AS std_estimate,

				nfiesta.fn_student_t_quantile((1.0-(0.5*_alpha)),b.act_ssize)								AS student_t_quantile,

				CASE WHEN (b.var < 0)
				THEN null::double precision
				ELSE sqrt(b.var)*nfiesta.fn_student_t_quantile((1.0-(0.5*_alpha)),b.act_ssize)
				END																							AS confidence_interval,

				CASE WHEN (b.var < 0)
				THEN null::double precision
				ELSE b.point-sqrt(b.var)*nfiesta.fn_student_t_quantile((1.0-(0.5*_alpha)),b.act_ssize)
				END																							AS lower_bound,

				CASE WHEN (b.var < 0)
				THEN null::double precision
				ELSE b.point+sqrt(b.var)*nfiesta.fn_student_t_quantile((1.0-(0.5*_alpha)),b.act_ssize)
				END																							AS upper_bound,

				b.calc_started																				AS calc_started,
				b.calc_duration																				AS calc_duration,
				b.extension_version																			AS extension_version,
				b.sampling_units																			AS sampling_units,
				b.min_ssize																					AS min_ssize,
				b.act_ssize																					AS act_ssize,
				b.is_latest																					AS is_latest,
				b.executor																					AS calc_executor,
				----------------------------------------------------------------------------------------------------
				count(b.id) FILTER (WHERE b.is_latest = false) OVER (PARTITION BY b.estimate_conf)			AS number_of_historical
			FROM
				w_configuration										AS a
			LEFT JOIN
				nfiesta.t_result									AS b
			ON
				(a.estimate_conf_id = b.estimate_conf)
		)
		-- SELECT * FROM w_all_result;

		-- Výsledky odhadu
		,w_result AS
		(
			SELECT
				----------------------------------------------------------------------------------------------------
				a.numerator_estimation_period_id 						AS numerator_estimation_period_id,
				a.denominator_estimation_period_id 						AS denominator_estimation_period_id,
				a.numerator_estimation_cell_id 							AS numerator_estimation_cell_id,
				a.denominator_estimation_cell_id 						AS denominator_estimation_cell_id,
				a.numerator_variable_id 								AS numerator_variable_id,
				a.denominator_variable_id 								AS denominator_variable_id,
				a.numerator_phase_estimate_type_id   					AS numerator_phase_estimate_type_id,
				a.denominator_phase_estimate_type_id   					AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.numerator_total_estimate_conf_id						AS numerator_total_estimate_conf_id,
				a.numerator_total_estimate_conf_name					AS numerator_total_estimate_conf_name,
				a.numerator_force_synthetic								AS numerator_force_synthetic,
				-- a.numerator_panel_refyearset_groups_by_strata 		AS numerator_panel_refyearset_groups_by_strata,
				a.numerator_panel_refyearset_group_id 					AS numerator_panel_refyearset_group_id,
				a.numerator_panel_refyearset_group_label_cs				AS numerator_panel_refyearset_group_label_cs,
				a.numerator_panel_refyearset_group_label_en				AS numerator_panel_refyearset_group_label_en,
				a.numerator_panel_refyearset_group_description_cs 		AS numerator_panel_refyearset_group_description_cs,
				a.numerator_panel_refyearset_group_description_en 		AS numerator_panel_refyearset_group_description_en,
				a.numerator_aux_conf_id									AS numerator_aux_conf_id,
				-- a.numerator_aux_conf_description						AS numerator_aux_conf_description,
				a.numerator_sigma										AS numerator_sigma,
				-- a.numerator_aux_conf_panel_refyearset_group_id 		AS numerator_aux_conf_panel_refyearset_group_id,
				a.numerator_model_id									AS numerator_model_id,
				a.numerator_model_label_cs 								AS numerator_model_label_cs,
				a.numerator_model_label_en 								AS numerator_model_label_en,
				a.numerator_model_description_cs 						AS numerator_model_description_cs,
				a.numerator_model_description_en 						AS numerator_model_description_en,
				a.numerator_param_area_id								AS numerator_param_area_id,
				-- a.numerator_param_cell_id 							AS numerator_param_cell_id,  			-- gid from f_a_cell
				-- a.param_area_code									AS numerator_param_estimation_cell_id,	-- id from c_estimation_cell
				a.numerator_param_area_label_cs							AS numerator_param_area_label_cs,
				a.numerator_param_area_label_en 						AS numerator_param_area_label_en,
				a.numerator_param_area_description_cs 					AS numerator_param_area_description_cs,
				a.numerator_param_area_description_en 					AS numerator_param_area_description_en,
				-- a.numerator_param_area_geometry						AS numerator_param_area_geometry,
				a.numerator_param_area_type_id 							AS numerator_param_area_type_id,
				a.numerator_param_area_type_label_cs 					AS numerator_param_area_type_label_cs,
				a.numerator_param_area_type_label_en 					AS numerator_param_area_type_label_en,
				a.numerator_param_area_type_description_cs 				AS numerator_param_area_type_description_cs,
				a.numerator_param_area_type_description_en 				AS numerator_param_area_type_description_en,
				a.numerator_estimate_conf_id							AS numerator_estimate_conf_id,
				a.numerator_estimate_type_id							AS numerator_estimate_type_id,
				a.numerator_estimate_conf_executor 						AS numerator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.denominator_total_estimate_conf_id					AS denominator_total_estimate_conf_id,
				a.denominator_total_estimate_conf_name					AS denominator_total_estimate_conf_name,
				a.denominator_force_synthetic							AS denominator_force_synthetic,
				-- a.denominator_panel_refyearset_groups_by_strata 		AS denominator_panel_refyearset_groups_by_strata,
				a.denominator_panel_refyearset_group_id 				AS denominator_panel_refyearset_group_id,
				a.denominator_panel_refyearset_group_label_cs			AS denominator_panel_refyearset_group_label_cs,
				a.denominator_panel_refyearset_group_label_en			AS denominator_panel_refyearset_group_label_en,
				a.denominator_panel_refyearset_group_description_cs 	AS denominator_panel_refyearset_group_description_cs,
				a.denominator_panel_refyearset_group_description_en 	AS denominator_panel_refyearset_group_description_en,
				a.denominator_aux_conf_id								AS denominator_aux_conf_id,
				-- a.denominator_aux_conf_description					AS denominator_aux_conf_description,
				a.denominator_sigma										AS denominator_sigma,
				-- a.denominator_aux_conf_panel_refyearset_group_id 	AS denominator_aux_conf_panel_refyearset_group_id,
				a.denominator_model_id									AS denominator_model_id,
				a.denominator_model_label_cs 							AS denominator_model_label_cs,
				a.denominator_model_label_en 							AS denominator_model_label_en,
				a.denominator_model_description_cs 						AS denominator_model_description_cs,
				a.denominator_model_description_en 						AS denominator_model_description_en,
				a.denominator_param_area_id								AS denominator_param_area_id,
				-- a.denominator_param_cell_id 							AS denominator_param_cell_id,  				-- gid from f_a_cell
				-- a.denominator_param_estimation_cell_id				AS denominator_param_estimation_cell_id,	-- id from c_estimation_cell
				a.denominator_param_area_label_cs						AS denominator_param_area_label_cs,
				a.denominator_param_area_label_en 						AS denominator_param_area_label_en,
				a.denominator_param_area_description_cs 				AS denominator_param_area_description_cs,
				a.denominator_param_area_description_en 				AS denominator_param_area_description_en,
				-- a.denominator_param_area_geometry					AS denominator_param_area_geometry,
				a.denominator_param_area_type_id 						AS denominator_param_area_type_id,
				a.denominator_param_area_type_label_cs 					AS denominator_param_area_type_label_cs,
				a.denominator_param_area_type_label_en 					AS denominator_param_area_type_label_en,
				a.denominator_param_area_type_description_cs 			AS denominator_param_area_type_description_cs,
				a.denominator_param_area_type_description_en 			AS denominator_param_area_type_description_en,
				a.denominator_estimate_conf_id							AS denominator_estimate_conf_id,
				a.denominator_estimate_type_id							AS denominator_estimate_type_id,
				a.denominator_estimate_conf_executor 					AS denominator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.estimate_conf_id										AS estimate_conf_id,
				a.estimate_type_id 										AS estimate_type_id,
				a.estimate_conf_executor 								AS estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				a.result_id												AS result_id,
				a.point_estimate										AS point_estimate,
				a.var_estimate											AS var_estimate,
				a.std_estimate											AS std_estimate,
				a.student_t_quantile									AS student_t_quantile,
				a.confidence_interval									AS confidence_interval,
				a.lower_bound											AS lower_bound,
				a.upper_bound											AS upper_bound,
				a.calc_started											AS calc_started,
				a.calc_duration											AS calc_duration,
				a.extension_version										AS extension_version,
				a.sampling_units										AS sampling_units,
				a.min_ssize												AS min_ssize,
				a.act_ssize												AS act_ssize,
				a.is_latest												AS is_latest,
				a.calc_executor											AS calc_executor,
				a.number_of_historical									AS number_of_historical
			FROM
				w_all_result											AS a
			WHERE
				(a.is_latest IS NULL) OR								--> only configured, not calculated estimates
				(_is_latest IS NULL) OR 								--> The null value indicates all estimates, including historical ones.
			    (a.is_latest = _is_latest)
		)
		-- SELECT * FROM w_result;

		,w_additivity AS
		(
			SELECT a.*
			FROM
				nfiesta.fn_api_get_olap_estimate_additivity(
					(SELECT array_agg(DISTINCT estimate_conf_id ORDER BY estimate_conf_id) FROM w_result)::int4[],
					(SELECT denominator_phase_estimate_type_id IS NULL FROM w_result LIMIT 1),
					_attr_additivity_limit,
					_geo_additivity_limit)								AS a
		)

		-- Výsledek uložené procedury
		,w_olap AS
		(
			SELECT
				row_number() over()										AS id,
				----------------------------------------------------------------------------------------------------
				a.estimation_period_id									AS estimation_period_id,
				a.estimation_cell_id									AS estimation_cell_id,
				a.numerator_variable_id									AS numerator_variable_id,
				a.denominator_variable_id								AS denominator_variable_id,
				a.numerator_phase_estimate_type_id						AS numerator_phase_estimate_type_id,
				a.denominator_phase_estimate_type_id					AS denominator_phase_estimate_type_id,
				----------------------------------------------------------------------------------------------------
				a.estimation_period_label_cs							AS estimation_period_label_cs,
				a.estimation_period_label_en							AS estimation_period_label_en,
				a.estimation_period_description_cs						AS estimation_period_description_cs,
				a.estimation_period_description_en						AS estimation_period_description_en,
				a.estimate_date_begin									AS estimate_date_begin,
				a.estimate_date_end										AS estimate_date_end,
				----------------------------------------------------------------------------------------------------
				a.estimation_cell_label_cs								AS estimation_cell_label_cs,
				a.estimation_cell_label_en								AS estimation_cell_label_en,
				a.estimation_cell_description_cs						AS estimation_cell_description_cs,
				a.estimation_cell_description_en						AS estimation_cell_description_en,
				a.estimation_cell_collection_id							AS estimation_cell_collection_id,
				a.estimation_cell_collection_label_cs					AS estimation_cell_collection_label_cs,
				a.estimation_cell_collection_label_en					AS estimation_cell_collection_label_en,
				a.estimation_cell_collection_description_cs				AS estimation_cell_collection_description_cs,
				a.estimation_cell_collection_description_en				AS estimation_cell_collection_description_en,
				a.strata												AS strata,
				----------------------------------------------------------------------------------------------------
				a.attribute_category_label_cs							AS attribute_category_label_cs,
				a.attribute_category_label_en							AS attribute_category_label_en,
				a.attribute_category_description_cs						AS attribute_category_description_cs,
				a.attribute_category_description_en						AS attribute_category_description_en,
				----------------------------------------------------------------------------------------------------
				a.numerator_phase_estimate_type_label_cs				AS numerator_phase_estimate_type_label_cs,
				a.numerator_phase_estimate_type_label_en				AS numerator_phase_estimate_type_label_en,
				a.numerator_phase_estimate_type_description_cs			AS numerator_phase_estimate_type_description_cs,
				a.numerator_phase_estimate_type_description_en			AS numerator_phase_estimate_type_description_en,
				----------------------------------------------------------------------------------------------------
				a.denominator_phase_estimate_type_label_cs				AS denominator_phase_estimate_type_label_cs,
				a.denominator_phase_estimate_type_label_en				AS denominator_phase_estimate_type_label_en,
				a.denominator_phase_estimate_type_description_cs		AS denominator_phase_estimate_type_description_cs,
				a.denominator_phase_estimate_type_description_en		AS denominator_phase_estimate_type_description_en,
				----------------------------------------------------------------------------------------------------
				b.numerator_total_estimate_conf_id						AS numerator_total_estimate_conf_id,
				b.numerator_total_estimate_conf_name					AS numerator_total_estimate_conf_name,
				b.numerator_force_synthetic								AS numerator_force_synthetic,
				-- b.numerator_panel_refyearset_groups_by_strata 		AS numerator_panel_refyearset_groups_by_strata,
				b.numerator_panel_refyearset_group_id 					AS numerator_panel_refyearset_group_id,
				b.numerator_panel_refyearset_group_label_cs				AS numerator_panel_refyearset_group_label_cs,
				b.numerator_panel_refyearset_group_label_en				AS numerator_panel_refyearset_group_label_en,
				b.numerator_panel_refyearset_group_description_cs 		AS numerator_panel_refyearset_group_description_cs,
				b.numerator_panel_refyearset_group_description_en 		AS numerator_panel_refyearset_group_description_en,
				b.numerator_aux_conf_id									AS numerator_aux_conf_id,
				-- b.numerator_aux_conf_description						AS numerator_aux_conf_description,
				b.numerator_sigma										AS numerator_sigma,
				-- b.numerator_aux_conf_panel_refyearset_group_id 		AS numerator_aux_conf_panel_refyearset_group_id,
				b.numerator_model_id									AS numerator_model_id,
				b.numerator_model_label_cs 								AS numerator_model_label_cs,
				b.numerator_model_label_en 								AS numerator_model_label_en,
				b.numerator_model_description_cs 						AS numerator_model_description_cs,
				b.numerator_model_description_en 						AS numerator_model_description_en,
				b.numerator_param_area_id								AS numerator_param_area_id,
				-- b.numerator_param_cell_id 							AS numerator_param_cell_id,  			-- gid from f_a_cell
				-- b.param_area_code									AS numerator_param_estimation_cell_id,	-- id from c_estimation_cell
				b.numerator_param_area_label_cs							AS numerator_param_area_label_cs,
				b.numerator_param_area_label_en 						AS numerator_param_area_label_en,
				b.numerator_param_area_description_cs 					AS numerator_param_area_description_cs,
				b.numerator_param_area_description_en 					AS numerator_param_area_description_en,
				-- b.numerator_param_area_geometry						AS numerator_param_area_geometry,
				b.numerator_param_area_type_id 							AS numerator_param_area_type_id,
				b.numerator_param_area_type_label_cs 					AS numerator_param_area_type_label_cs,
				b.numerator_param_area_type_label_en 					AS numerator_param_area_type_label_en,
				b.numerator_param_area_type_description_cs 				AS numerator_param_area_type_description_cs,
				b.numerator_param_area_type_description_en 				AS numerator_param_area_type_description_en,
				b.numerator_estimate_conf_id							AS numerator_estimate_conf_id,
				b.numerator_estimate_type_id							AS numerator_estimate_type_id,
				b.numerator_estimate_conf_executor 						AS numerator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				b.denominator_total_estimate_conf_id					AS denominator_total_estimate_conf_id,
				b.denominator_total_estimate_conf_name					AS denominator_total_estimate_conf_name,
				b.denominator_force_synthetic							AS denominator_force_synthetic,
				-- b.denominator_panel_refyearset_groups_by_strata 		AS denominator_panel_refyearset_groups_by_strata,
				b.denominator_panel_refyearset_group_id 				AS denominator_panel_refyearset_group_id,
				b.denominator_panel_refyearset_group_label_cs			AS denominator_panel_refyearset_group_label_cs,
				b.denominator_panel_refyearset_group_label_en			AS denominator_panel_refyearset_group_label_en,
				b.denominator_panel_refyearset_group_description_cs 	AS denominator_panel_refyearset_group_description_cs,
				b.denominator_panel_refyearset_group_description_en 	AS denominator_panel_refyearset_group_description_en,
				b.denominator_aux_conf_id								AS denominator_aux_conf_id,
				-- b.denominator_aux_conf_description					AS denominator_aux_conf_description,
				b.denominator_sigma										AS denominator_sigma,
				-- b.denominator_aux_conf_panel_refyearset_group_id 	AS denominator_aux_conf_panel_refyearset_group_id,
				b.denominator_model_id									AS denominator_model_id,
				b.denominator_model_label_cs 							AS denominator_model_label_cs,
				b.denominator_model_label_en 							AS denominator_model_label_en,
				b.denominator_model_description_cs 						AS denominator_model_description_cs,
				b.denominator_model_description_en 						AS denominator_model_description_en,
				b.denominator_param_area_id								AS denominator_param_area_id,
				-- b.denominator_param_cell_id 							AS denominator_param_cell_id,  				-- gid from f_a_cell
				-- b.denominator_param_estimation_cell_id				AS denominator_param_estimation_cell_id,	-- id from c_estimation_cell
				b.denominator_param_area_label_cs						AS denominator_param_area_label_cs,
				b.denominator_param_area_label_en 						AS denominator_param_area_label_en,
				b.denominator_param_area_description_cs 				AS denominator_param_area_description_cs,
				b.denominator_param_area_description_en 				AS denominator_param_area_description_en,
				-- b.denominator_param_area_geometry					AS denominator_param_area_geometry,
				b.denominator_param_area_type_id 						AS denominator_param_area_type_id,
				b.denominator_param_area_type_label_cs 					AS denominator_param_area_type_label_cs,
				b.denominator_param_area_type_label_en 					AS denominator_param_area_type_label_en,
				b.denominator_param_area_type_description_cs 			AS denominator_param_area_type_description_cs,
				b.denominator_param_area_type_description_en 			AS denominator_param_area_type_description_en,
				b.denominator_estimate_conf_id							AS denominator_estimate_conf_id,
				b.denominator_estimate_type_id							AS denominator_estimate_type_id,
				b.denominator_estimate_conf_executor 					AS denominator_estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				b.estimate_conf_id										AS estimate_conf_id,
				b.estimate_type_id 										AS estimate_type_id,
				b.estimate_conf_executor 								AS estimate_conf_executor,
				----------------------------------------------------------------------------------------------------
				b.result_id												AS result_id,
				b.point_estimate										AS point_estimate,
				b.var_estimate											AS var_estimate,
				b.std_estimate											AS std_estimate,
				b.student_t_quantile									AS student_t_quantile,
				b.confidence_interval									AS confidence_interval,
				b.lower_bound											AS lower_bound,
				b.upper_bound											AS upper_bound,
				b.calc_started											AS calc_started,
				b.calc_duration											AS calc_duration,
				b.extension_version										AS extension_version,
				b.sampling_units										AS sampling_units,
				b.min_ssize												AS min_ssize,
				b.act_ssize												AS act_ssize,
				b.is_latest												AS is_latest,
				b.calc_executor											AS calc_executor,
				----------------------------------------------------------------------------------------------------
				b.number_of_historical									AS number_of_historical,
				----------------------------------------------------------------------------------------------------
				c.id													AS estimate_conf_status_id,
				c.label_cs												AS estimate_conf_status_label_cs,
				c.label_en												AS estimate_conf_status_label_en,
				c.description_cs										AS estimate_conf_status_description_cs,
				c.description_en										AS estimate_conf_status_description_en,
				(b.estimate_conf_id IS NOT NULL)						AS is_configured,
				(b.result_id IS NOT NULL)								AS is_calculated,
				----------------------------------------------------------------------------------------------------
				d.additivity_id											AS additivity_id,
				d.additivity_label_cs									AS additivity_label_cs,
				d.additivity_label_en									AS additivity_label_en,
				d.additivity_description_cs								AS additivity_description_cs,
				d.additivity_description_en								AS additivity_description_en,
				d.is_attr_additive										AS is_attr_additive,
				d.is_geo_additive										AS is_geo_additive,
				d.is_additive											AS is_additive,
    			d.attr_diffs_downwards									AS attr_diffs_downwards,
    			d.attr_diffs_upwards									AS attr_diffs_upwards,
    			d.geo_diffs_downwards									AS geo_diffs_downwards,
    			d.geo_diffs_upwards										AS geo_diffs_upwards
    			----------------------------------------------------------------------------------------------------

			FROM
				w_dimension												AS a

			LEFT JOIN
				w_result 												AS b
			ON
				(a.estimation_period_id = b.numerator_estimation_period_id)
			AND
				(a.estimation_cell_id = b.numerator_estimation_cell_id)
			AND
				(a.numerator_variable_id = b.numerator_variable_id)
			AND
				(((a.denominator_variable_id IS NULL) AND (b.denominator_variable_id IS NULL))
				OR (a.denominator_variable_id = b.denominator_variable_id))
			AND
				(a.numerator_phase_estimate_type_id = b.numerator_phase_estimate_type_id)
			AND
				(((a.denominator_phase_estimate_type_id IS NULL) AND (b.denominator_phase_estimate_type_id IS NULL))
				OR (a.denominator_phase_estimate_type_id = b.denominator_phase_estimate_type_id))

			LEFT JOIN
				c_estimate_conf_status									AS c
			ON
				(c.is_configured = (b.estimate_conf_id IS NOT NULL))
			AND
				(c.is_calculated = (b.result_id IS NOT NULL))

			LEFT JOIN
				w_additivity											AS d
			ON
				(b.estimate_conf_id = d.estimate_conf_id)

			ORDER BY
				a.numerator_phase_estimate_type_id,
				a.denominator_phase_estimate_type_id,
				a.estimation_period_id,
				a.numerator_variable_id,
				a.denominator_variable_id,
				a.estimation_cell_id,
				b.estimate_conf_id,
				b.result_id
		)

		SELECT * FROM w_olap;
		$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_get_olap_estimate(int4,int4,int4,int4,int4,int4,int4[],int4[],int4[],int4[],bool,bool,bool,float8,float8,float8)
	IS 'The function returns a list of estimates of the total or ratio for the selected target variable. '
	'The estimates are classified into the dimensions of estimation period, estimation cell, attribute category and estimation phase.';

/*
		----------------------------------------------------------------------------------------------------
		-- Odhad úhrnu: '1 - plocha lesa'
		----------------------------------------------------------------------------------------------------

		SELECT
		    -- fn_api_get_olap_estimate.id                                                ::bigint                   AS id,
		    -- fn_api_get_olap_estimate.estimation_period_id                              ::integer                  AS estimation_period_id,
		    -- fn_api_get_olap_estimate.estimation_cell_id                                ::integer                  AS estimation_cell_id,
		    -- fn_api_get_olap_estimate.numerator_variable_id                             ::integer                  AS numerator_variable_id,
		    -- fn_api_get_olap_estimate.denominator_variable_id                           ::integer                  AS denominator_variable_id,
		    -- fn_api_get_olap_estimate.numerator_phase_estimate_type_id                  ::integer                  AS numerator_phase_estimate_type_id,
		    -- fn_api_get_olap_estimate.denominator_phase_estimate_type_id                ::integer                  AS denominator_phase_estimate_type_id,
		    fn_api_get_olap_estimate.estimation_period_label_cs                        ::varchar                  AS estimation_period_label_cs,
		    -- fn_api_get_olap_estimate.estimation_period_label_en                        ::varchar                  AS estimation_period_label_en,
		    -- fn_api_get_olap_estimate.estimation_period_description_cs                  ::text                     AS estimation_period_description_cs,
		    -- fn_api_get_olap_estimate.estimation_period_description_en                  ::varchar                  AS estimation_period_description_en,
		    -- fn_api_get_olap_estimate.estimate_date_begin                               ::date                     AS estimate_date_begin,
		    -- fn_api_get_olap_estimate.estimate_date_end                                 ::date                     AS estimate_date_end,
		    -- fn_api_get_olap_estimate.estimation_cell_label_cs                          ::varchar                  AS estimation_cell_label_cs,
		    -- fn_api_get_olap_estimate.estimation_cell_label_en                          ::varchar                  AS estimation_cell_label_en,
		    fn_api_get_olap_estimate.estimation_cell_description_cs                    ::text                     AS estimation_cell_description_cs,
		    -- fn_api_get_olap_estimate.estimation_cell_description_en                    ::varchar                  AS estimation_cell_description_en,
		    -- fn_api_get_olap_estimate.estimation_cell_collection_id                     ::integer                  AS estimation_cell_collection_id,
		    fn_api_get_olap_estimate.estimation_cell_collection_label_cs               ::varchar                  AS estimation_cell_collection_label_cs,
		    -- fn_api_get_olap_estimate.estimation_cell_collection_label_en               ::varchar                  AS estimation_cell_collection_label_en,
		    -- fn_api_get_olap_estimate.estimation_cell_collection_description_cs         ::text                     AS estimation_cell_collection_description_cs,
		    -- fn_api_get_olap_estimate.estimation_cell_collection_description_en         ::varchar                  AS estimation_cell_collection_description_en,
		    -- array_to_string(fn_api_get_olap_estimate.strata, ';', 'NULL')              ::text                     AS strata,
		    fn_api_get_olap_estimate.attribute_category_label_cs                       ::varchar                  AS attribute_category_label_cs,
		    -- fn_api_get_olap_estimate.attribute_category_label_en                       ::varchar                  AS attribute_category_label_en,
		    -- fn_api_get_olap_estimate.attribute_category_description_cs                 ::text                     AS attribute_category_description_cs,
		    -- fn_api_get_olap_estimate.attribute_category_description_en                 ::varchar                  AS attribute_category_description_en,
		    fn_api_get_olap_estimate.numerator_phase_estimate_type_label_cs            ::varchar                  AS numerator_phase_estimate_type_label_cs,
		    -- fn_api_get_olap_estimate.numerator_phase_estimate_type_label_en            ::varchar                  AS numerator_phase_estimate_type_label_en,
		    -- fn_api_get_olap_estimate.numerator_phase_estimate_type_description_cs      ::text                     AS numerator_phase_estimate_type_description_cs,
		    -- fn_api_get_olap_estimate.numerator_phase_estimate_type_description_en      ::varchar                  AS numerator_phase_estimate_type_description_en,
		    fn_api_get_olap_estimate.denominator_phase_estimate_type_label_cs          ::varchar                  AS denominator_phase_estimate_type_label_cs,
		    -- fn_api_get_olap_estimate.denominator_phase_estimate_type_label_en          ::varchar                  AS denominator_phase_estimate_type_label_en,
		    -- fn_api_get_olap_estimate.denominator_phase_estimate_type_description_cs    ::text                     AS denominator_phase_estimate_type_description_cs,
		    -- fn_api_get_olap_estimate.denominator_phase_estimate_type_description_en    ::varchar                  AS denominator_phase_estimate_type_description_en,
		    -- fn_api_get_olap_estimate.numerator_total_estimate_conf_id                  ::integer                  AS numerator_total_estimate_conf_id,
		    -- fn_api_get_olap_estimate.numerator_total_estimate_conf_name                ::varchar                  AS numerator_total_estimate_conf_name,
		    fn_api_get_olap_estimate.numerator_force_synthetic                         ::boolean                  AS numerator_force_synthetic,
		    -- fn_api_get_olap_estimate.numerator_panel_refyearset_group_id               ::integer                  AS numerator_panel_refyearset_group_id,
		    fn_api_get_olap_estimate.numerator_panel_refyearset_group_label_cs         ::varchar                  AS numerator_panel_refyearset_group_label_cs,
		    -- fn_api_get_olap_estimate.numerator_panel_refyearset_group_label_en         ::varchar                  AS numerator_panel_refyearset_group_label_en,
		    -- fn_api_get_olap_estimate.numerator_panel_refyearset_group_description_cs   ::text                     AS numerator_panel_refyearset_group_description_cs,
		    -- fn_api_get_olap_estimate.numerator_panel_refyearset_group_description_en   ::varchar                  AS numerator_panel_refyearset_group_description_en,
		    -- fn_api_get_olap_estimate.numerator_aux_conf_id                             ::integer                  AS numerator_aux_conf_id,
		    fn_api_get_olap_estimate.numerator_sigma                                   ::boolean                  AS numerator_sigma,
		    -- fn_api_get_olap_estimate.numerator_model_id                                ::integer                  AS numerator_model_id,
		    fn_api_get_olap_estimate.numerator_model_label_cs                          ::varchar                  AS numerator_model_label_cs,
		    -- fn_api_get_olap_estimate.numerator_model_label_en                          ::varchar                  AS numerator_model_label_en,
		    -- fn_api_get_olap_estimate.numerator_model_description_cs                    ::text                     AS numerator_model_description_cs,
		    -- fn_api_get_olap_estimate.numerator_model_description_en                    ::varchar                  AS numerator_model_description_en,
		    -- fn_api_get_olap_estimate.numerator_param_area_id                           ::integer                  AS numerator_param_area_id,
		    fn_api_get_olap_estimate.numerator_param_area_label_cs                     ::varchar                  AS numerator_param_area_label_cs,
		    -- fn_api_get_olap_estimate.numerator_param_area_label_en                     ::varchar                  AS numerator_param_area_label_en,
		    -- fn_api_get_olap_estimate.numerator_param_area_description_cs               ::text                     AS numerator_param_area_description_cs,
		    -- fn_api_get_olap_estimate.numerator_param_area_description_en               ::varchar                  AS numerator_param_area_description_en,
		    -- fn_api_get_olap_estimate.numerator_param_area_type_id                      ::integer                  AS numerator_param_area_type_id,
		    fn_api_get_olap_estimate.numerator_param_area_type_label_cs                ::varchar                  AS numerator_param_area_type_label_cs,
		    -- fn_api_get_olap_estimate.numerator_param_area_type_label_en                ::varchar                  AS numerator_param_area_type_label_en,
		    -- fn_api_get_olap_estimate.numerator_param_area_type_description_cs          ::text                     AS numerator_param_area_type_description_cs,
		    -- fn_api_get_olap_estimate.numerator_param_area_type_description_en          ::varchar                  AS numerator_param_area_type_description_en,
		    -- fn_api_get_olap_estimate.numerator_estimate_conf_id                        ::integer                  AS numerator_estimate_conf_id,
		    -- fn_api_get_olap_estimate.numerator_estimate_type_id                        ::integer                  AS numerator_estimate_type_id,
		    -- fn_api_get_olap_estimate.numerator_estimate_conf_executor                  ::varchar                  AS numerator_estimate_conf_executor,
		    -- fn_api_get_olap_estimate.denominator_total_estimate_conf_id                ::integer                  AS denominator_total_estimate_conf_id,
		    -- fn_api_get_olap_estimate.denominator_total_estimate_conf_name              ::varchar                  AS denominator_total_estimate_conf_name,
		    -- fn_api_get_olap_estimate.denominator_force_synthetic                       ::boolean                  AS denominator_force_synthetic,
		    -- fn_api_get_olap_estimate.denominator_panel_refyearset_group_id             ::integer                  AS denominator_panel_refyearset_group_id,
		    -- fn_api_get_olap_estimate.denominator_panel_refyearset_group_label_cs       ::varchar                  AS denominator_panel_refyearset_group_label_cs,
		    -- fn_api_get_olap_estimate.denominator_panel_refyearset_group_label_en       ::varchar                  AS denominator_panel_refyearset_group_label_en,
		    -- fn_api_get_olap_estimate.denominator_panel_refyearset_group_description_cs ::text                     AS denominator_panel_refyearset_group_description_cs,
		    -- fn_api_get_olap_estimate.denominator_panel_refyearset_group_description_en ::varchar                  AS denominator_panel_refyearset_group_description_en,
		    -- fn_api_get_olap_estimate.denominator_aux_conf_id                           ::integer                  AS denominator_aux_conf_id,
		    -- fn_api_get_olap_estimate.denominator_sigma                                 ::boolean                  AS denominator_sigma,
		    -- fn_api_get_olap_estimate.denominator_model_id                              ::integer                  AS denominator_model_id,
		    -- fn_api_get_olap_estimate.denominator_model_label_cs                        ::varchar                  AS denominator_model_label_cs,
		    -- fn_api_get_olap_estimate.denominator_model_label_en                        ::varchar                  AS denominator_model_label_en,
		    -- fn_api_get_olap_estimate.denominator_model_description_cs                  ::text                     AS denominator_model_description_cs,
		    -- fn_api_get_olap_estimate.denominator_model_description_en                  ::varchar                  AS denominator_model_description_en,
		    -- fn_api_get_olap_estimate.denominator_param_area_id                         ::integer                  AS denominator_param_area_id,
		    -- fn_api_get_olap_estimate.denominator_param_area_label_cs                   ::varchar                  AS denominator_param_area_label_cs,
		    -- fn_api_get_olap_estimate.denominator_param_area_label_en                   ::varchar                  AS denominator_param_area_label_en,
		    -- fn_api_get_olap_estimate.denominator_param_area_description_cs             ::text                     AS denominator_param_area_description_cs,
		    -- fn_api_get_olap_estimate.denominator_param_area_description_en             ::varchar                  AS denominator_param_area_description_en,
		    -- fn_api_get_olap_estimate.denominator_param_area_type_id                    ::integer                  AS denominator_param_area_type_id,
		    -- fn_api_get_olap_estimate.denominator_param_area_type_label_cs              ::varchar                  AS denominator_param_area_type_label_cs,
		    -- fn_api_get_olap_estimate.denominator_param_area_type_label_en              ::varchar                  AS denominator_param_area_type_label_en,
		    -- fn_api_get_olap_estimate.denominator_param_area_type_description_cs        ::text                     AS denominator_param_area_type_description_cs,
		    -- fn_api_get_olap_estimate.denominator_param_area_type_description_en        ::varchar                  AS denominator_param_area_type_description_en,
		    -- fn_api_get_olap_estimate.denominator_estimate_conf_id                      ::integer                  AS denominator_estimate_conf_id,
		    -- fn_api_get_olap_estimate.denominator_estimate_type_id                      ::integer                  AS denominator_estimate_type_id,
		    -- fn_api_get_olap_estimate.denominator_estimate_conf_executor                ::varchar                  AS denominator_estimate_conf_executor,
		    fn_api_get_olap_estimate.estimate_conf_id                                  ::integer                  AS estimate_conf_id,
		    -- fn_api_get_olap_estimate.estimate_type_id                                  ::integer                  AS estimate_type_id,
		    -- fn_api_get_olap_estimate.estimate_conf_executor                            ::varchar                  AS estimate_conf_executor,
		    -- fn_api_get_olap_estimate.result_id                                         ::integer                  AS result_id,
		    fn_api_get_olap_estimate.point_estimate                                    ::double precision         AS point_estimate,
		    -- fn_api_get_olap_estimate.var_estimate                                      ::double precision         AS var_estimate,
		    fn_api_get_olap_estimate.std_estimate                                      ::double precision         AS std_estimate,
		    -- fn_api_get_olap_estimate.student_t_quantile                                ::double precision         AS student_t_quantile,
		    fn_api_get_olap_estimate.confidence_interval                               ::double precision         AS confidence_interval,
		    -- fn_api_get_olap_estimate.lower_bound                                       ::double precision         AS lower_bound,
		    -- fn_api_get_olap_estimate.upper_bound                                       ::double precision         AS upper_bound,
		    fn_api_get_olap_estimate.calc_started                                      ::timestamp with time zone AS calc_started,
		    fn_api_get_olap_estimate.calc_duration                                     ::interval                 AS calc_duration,
		    -- fn_api_get_olap_estimate.extension_version                                 ::text                     AS extension_version,
		    -- fn_api_get_olap_estimate.sampling_units                                    ::text                     AS sampling_units,
		    fn_api_get_olap_estimate.min_ssize                                         ::double precision         AS min_ssize,
		    fn_api_get_olap_estimate.act_ssize                                         ::bigint                   AS act_ssize,
		    fn_api_get_olap_estimate.is_latest                                         ::boolean                  AS is_latest,
		    -- fn_api_get_olap_estimate.calc_executor                                     ::varchar                  AS calc_executor,
		    -- fn_api_get_olap_estimate.number_of_historical                              ::int8                     AS number_of_historical,
		    -- fn_api_get_olap_estimate.estimate_conf_status_id                           ::integer                  AS estimate_conf_status_id,
		    fn_api_get_olap_estimate.estimate_conf_status_label_cs                     ::varchar                  AS estimate_conf_status_label_cs,
		    -- fn_api_get_olap_estimate.estimate_conf_status_label_en                     ::varchar                  AS estimate_conf_status_label_en,
		    -- fn_api_get_olap_estimate.estimate_conf_status_description_cs               ::text                     AS estimate_conf_status_description_cs,
		    -- fn_api_get_olap_estimate.estimate_conf_status_description_en               ::varchar                  AS estimate_conf_status_description_en,
		    -- fn_api_get_olap_estimate.is_configured                                     ::boolean                  AS is_configured,
		    -- fn_api_get_olap_estimate.is_calculated                                     ::boolean                  AS is_calculated,
		    -- fn_api_get_olap_estimate.additivity_id                                     ::integer                  AS additivity_id,
		    fn_api_get_olap_estimate.additivity_label_cs                               ::varchar                  AS additivity_label_cs,
		    -- fn_api_get_olap_estimate.additivity_label_en                               ::varchar                  AS additivity_label_en,
		    -- fn_api_get_olap_estimate.additivity_description_cs                         ::text                     AS additivity_description_cs,
		    -- fn_api_get_olap_estimate.additivity_description_en                         ::varchar                  AS additivity_description_en,
		    fn_api_get_olap_estimate.is_attr_additive                                  ::boolean                  AS is_attr_additive,
		    fn_api_get_olap_estimate.is_geo_additive                                   ::boolean                  AS is_geo_additive,
		    fn_api_get_olap_estimate.is_additive                                       ::boolean                  AS is_additive,
		    array_to_string(fn_api_get_olap_estimate.attr_diffs_downwards, ';', 'NULL')::text                     AS attr_diffs_downwards,
		    array_to_string(fn_api_get_olap_estimate.attr_diffs_upwards, ';', 'NULL')  ::text                     AS attr_diffs_upwards,
		    array_to_string(fn_api_get_olap_estimate.geo_diffs_downwards, ';', 'NULL') ::text                     AS geo_diffs_downwards,
		    array_to_string(fn_api_get_olap_estimate.geo_diffs_upwards, ';', 'NULL')   ::text                     AS geo_diffs_upwards
		FROM
	    	nfiesta.fn_api_get_olap_estimate(1, null, 1, null, 0,null, null::int4[], null::int4[], null::int4[], array[6]::int4[], true, true, true, 1E-08, 1E-08, 0.05) AS fn_api_get_olap_estimate
		WHERE
			fn_api_get_olap_estimate.estimate_conf_status_id IN (200,300);
*/

/*
		----------------------------------------------------------------------------------------------------
		-- Odhad podílu: '2 - zásoba dříví'
		----------------------------------------------------------------------------------------------------
		SELECT
		    -- fn_api_get_olap_estimate.id                                                ::bigint                   AS id,
		    -- fn_api_get_olap_estimate.estimation_period_id                              ::integer                  AS estimation_period_id,
		    -- fn_api_get_olap_estimate.estimation_cell_id                                ::integer                  AS estimation_cell_id,
		    -- fn_api_get_olap_estimate.numerator_variable_id                             ::integer                  AS numerator_variable_id,
		    -- fn_api_get_olap_estimate.denominator_variable_id                           ::integer                  AS denominator_variable_id,
		    -- fn_api_get_olap_estimate.numerator_phase_estimate_type_id                  ::integer                  AS numerator_phase_estimate_type_id,
		    -- fn_api_get_olap_estimate.denominator_phase_estimate_type_id                ::integer                  AS denominator_phase_estimate_type_id,
		    fn_api_get_olap_estimate.estimation_period_label_cs                        ::varchar                  AS estimation_period_label_cs,
		    -- fn_api_get_olap_estimate.estimation_period_label_en                        ::varchar                  AS estimation_period_label_en,
		    -- fn_api_get_olap_estimate.estimation_period_description_cs                  ::text                     AS estimation_period_description_cs,
		    -- fn_api_get_olap_estimate.estimation_period_description_en                  ::varchar                  AS estimation_period_description_en,
		    -- fn_api_get_olap_estimate.estimate_date_begin                               ::date                     AS estimate_date_begin,
		    -- fn_api_get_olap_estimate.estimate_date_end                                 ::date                     AS estimate_date_end,
		    -- fn_api_get_olap_estimate.estimation_cell_label_cs                          ::varchar                  AS estimation_cell_label_cs,
		    -- fn_api_get_olap_estimate.estimation_cell_label_en                          ::varchar                  AS estimation_cell_label_en,
		    fn_api_get_olap_estimate.estimation_cell_description_cs                    ::text                     AS estimation_cell_description_cs,
		    -- fn_api_get_olap_estimate.estimation_cell_description_en                    ::varchar                  AS estimation_cell_description_en,
		    -- fn_api_get_olap_estimate.estimation_cell_collection_id                     ::integer                  AS estimation_cell_collection_id,
		    fn_api_get_olap_estimate.estimation_cell_collection_label_cs               ::varchar                  AS estimation_cell_collection_label_cs,
		    -- fn_api_get_olap_estimate.estimation_cell_collection_label_en               ::varchar                  AS estimation_cell_collection_label_en,
		    -- fn_api_get_olap_estimate.estimation_cell_collection_description_cs         ::text                     AS estimation_cell_collection_description_cs,
		    -- fn_api_get_olap_estimate.estimation_cell_collection_description_en         ::varchar                  AS estimation_cell_collection_description_en,
		    -- array_to_string(fn_api_get_olap_estimate.strata, ';', 'NULL')              ::text                     AS strata,
		    fn_api_get_olap_estimate.attribute_category_label_cs                       ::varchar                  AS attribute_category_label_cs,
		    -- fn_api_get_olap_estimate.attribute_category_label_en                       ::varchar                  AS attribute_category_label_en,
		    -- fn_api_get_olap_estimate.attribute_category_description_cs                 ::text                     AS attribute_category_description_cs,
		    -- fn_api_get_olap_estimate.attribute_category_description_en                 ::varchar                  AS attribute_category_description_en,
		    fn_api_get_olap_estimate.numerator_phase_estimate_type_label_cs            ::varchar                  AS numerator_phase_estimate_type_label_cs,
		    -- fn_api_get_olap_estimate.numerator_phase_estimate_type_label_en            ::varchar                  AS numerator_phase_estimate_type_label_en,
		    -- fn_api_get_olap_estimate.numerator_phase_estimate_type_description_cs      ::text                     AS numerator_phase_estimate_type_description_cs,
		    -- fn_api_get_olap_estimate.numerator_phase_estimate_type_description_en      ::varchar                  AS numerator_phase_estimate_type_description_en,
		    fn_api_get_olap_estimate.denominator_phase_estimate_type_label_cs          ::varchar                  AS denominator_phase_estimate_type_label_cs,
		    -- fn_api_get_olap_estimate.denominator_phase_estimate_type_label_en          ::varchar                  AS denominator_phase_estimate_type_label_en,
		    -- fn_api_get_olap_estimate.denominator_phase_estimate_type_description_cs    ::text                     AS denominator_phase_estimate_type_description_cs,
		    -- fn_api_get_olap_estimate.denominator_phase_estimate_type_description_en    ::varchar                  AS denominator_phase_estimate_type_description_en,
		    -- fn_api_get_olap_estimate.numerator_total_estimate_conf_id                  ::integer                  AS numerator_total_estimate_conf_id,
		    -- fn_api_get_olap_estimate.numerator_total_estimate_conf_name                ::varchar                  AS numerator_total_estimate_conf_name,
		    fn_api_get_olap_estimate.numerator_force_synthetic                         ::boolean                  AS numerator_force_synthetic,
		    -- fn_api_get_olap_estimate.numerator_panel_refyearset_group_id               ::integer                  AS numerator_panel_refyearset_group_id,
		    fn_api_get_olap_estimate.numerator_panel_refyearset_group_label_cs         ::varchar                  AS numerator_panel_refyearset_group_label_cs,
		    -- fn_api_get_olap_estimate.numerator_panel_refyearset_group_label_en         ::varchar                  AS numerator_panel_refyearset_group_label_en,
		    -- fn_api_get_olap_estimate.numerator_panel_refyearset_group_description_cs   ::text                     AS numerator_panel_refyearset_group_description_cs,
		    -- fn_api_get_olap_estimate.numerator_panel_refyearset_group_description_en   ::varchar                  AS numerator_panel_refyearset_group_description_en,
		    -- fn_api_get_olap_estimate.numerator_aux_conf_id                             ::integer                  AS numerator_aux_conf_id,
		    fn_api_get_olap_estimate.numerator_sigma                                   ::boolean                  AS numerator_sigma,
		    -- fn_api_get_olap_estimate.numerator_model_id                                ::integer                  AS numerator_model_id,
		    fn_api_get_olap_estimate.numerator_model_label_cs                          ::varchar                  AS numerator_model_label_cs,
		    -- fn_api_get_olap_estimate.numerator_model_label_en                          ::varchar                  AS numerator_model_label_en,
		    -- fn_api_get_olap_estimate.numerator_model_description_cs                    ::text                     AS numerator_model_description_cs,
		    -- fn_api_get_olap_estimate.numerator_model_description_en                    ::varchar                  AS numerator_model_description_en,
		    -- fn_api_get_olap_estimate.numerator_param_area_id                           ::integer                  AS numerator_param_area_id,
		    fn_api_get_olap_estimate.numerator_param_area_label_cs                     ::varchar                  AS numerator_param_area_label_cs,
		    -- fn_api_get_olap_estimate.numerator_param_area_label_en                     ::varchar                  AS numerator_param_area_label_en,
		    -- fn_api_get_olap_estimate.numerator_param_area_description_cs               ::text                     AS numerator_param_area_description_cs,
		    -- fn_api_get_olap_estimate.numerator_param_area_description_en               ::varchar                  AS numerator_param_area_description_en,
		    -- fn_api_get_olap_estimate.numerator_param_area_type_id                      ::integer                  AS numerator_param_area_type_id,
		    fn_api_get_olap_estimate.numerator_param_area_type_label_cs                ::varchar                  AS numerator_param_area_type_label_cs,
		    -- fn_api_get_olap_estimate.numerator_param_area_type_label_en                ::varchar                  AS numerator_param_area_type_label_en,
		    -- fn_api_get_olap_estimate.numerator_param_area_type_description_cs          ::text                     AS numerator_param_area_type_description_cs,
		    -- fn_api_get_olap_estimate.numerator_param_area_type_description_en          ::varchar                  AS numerator_param_area_type_description_en,
		    -- fn_api_get_olap_estimate.numerator_estimate_conf_id                        ::integer                  AS numerator_estimate_conf_id,
		    -- fn_api_get_olap_estimate.numerator_estimate_type_id                        ::integer                  AS numerator_estimate_type_id,
		    -- fn_api_get_olap_estimate.numerator_estimate_conf_executor                  ::varchar                  AS numerator_estimate_conf_executor,
		    -- fn_api_get_olap_estimate.denominator_total_estimate_conf_id                ::integer                  AS denominator_total_estimate_conf_id,
		    -- fn_api_get_olap_estimate.denominator_total_estimate_conf_name              ::varchar                  AS denominator_total_estimate_conf_name,
		    fn_api_get_olap_estimate.denominator_force_synthetic                       ::boolean                  AS denominator_force_synthetic,
		    -- fn_api_get_olap_estimate.denominator_panel_refyearset_group_id             ::integer                  AS denominator_panel_refyearset_group_id,
		    fn_api_get_olap_estimate.denominator_panel_refyearset_group_label_cs       ::varchar                  AS denominator_panel_refyearset_group_label_cs,
		    -- fn_api_get_olap_estimate.denominator_panel_refyearset_group_label_en       ::varchar                  AS denominator_panel_refyearset_group_label_en,
		    -- fn_api_get_olap_estimate.denominator_panel_refyearset_group_description_cs ::text                     AS denominator_panel_refyearset_group_description_cs,
		    -- fn_api_get_olap_estimate.denominator_panel_refyearset_group_description_en ::varchar                  AS denominator_panel_refyearset_group_description_en,
		    -- fn_api_get_olap_estimate.denominator_aux_conf_id                           ::integer                  AS denominator_aux_conf_id,
		    fn_api_get_olap_estimate.denominator_sigma                                 ::boolean                  AS denominator_sigma,
		    -- fn_api_get_olap_estimate.denominator_model_id                              ::integer                  AS denominator_model_id,
		    fn_api_get_olap_estimate.denominator_model_label_cs                        ::varchar                  AS denominator_model_label_cs,
		    -- fn_api_get_olap_estimate.denominator_model_label_en                        ::varchar                  AS denominator_model_label_en,
		    -- fn_api_get_olap_estimate.denominator_model_description_cs                  ::text                     AS denominator_model_description_cs,
		    -- fn_api_get_olap_estimate.denominator_model_description_en                  ::varchar                  AS denominator_model_description_en,
		    -- fn_api_get_olap_estimate.denominator_param_area_id                         ::integer                  AS denominator_param_area_id,
		    fn_api_get_olap_estimate.denominator_param_area_label_cs                   ::varchar                  AS denominator_param_area_label_cs,
		    -- fn_api_get_olap_estimate.denominator_param_area_label_en                   ::varchar                  AS denominator_param_area_label_en,
		    -- fn_api_get_olap_estimate.denominator_param_area_description_cs             ::text                     AS denominator_param_area_description_cs,
		    -- fn_api_get_olap_estimate.denominator_param_area_description_en             ::varchar                  AS denominator_param_area_description_en,
		    -- fn_api_get_olap_estimate.denominator_param_area_type_id                    ::integer                  AS denominator_param_area_type_id,
		    fn_api_get_olap_estimate.denominator_param_area_type_label_cs              ::varchar                  AS denominator_param_area_type_label_cs,
		    -- fn_api_get_olap_estimate.denominator_param_area_type_label_en              ::varchar                  AS denominator_param_area_type_label_en,
		    -- fn_api_get_olap_estimate.denominator_param_area_type_description_cs        ::text                     AS denominator_param_area_type_description_cs,
		    -- fn_api_get_olap_estimate.denominator_param_area_type_description_en        ::varchar                  AS denominator_param_area_type_description_en,
		    -- fn_api_get_olap_estimate.denominator_estimate_conf_id                      ::integer                  AS denominator_estimate_conf_id,
		    -- fn_api_get_olap_estimate.denominator_estimate_type_id                      ::integer                  AS denominator_estimate_type_id,
		    -- fn_api_get_olap_estimate.denominator_estimate_conf_executor                ::varchar                  AS denominator_estimate_conf_executor,
		    fn_api_get_olap_estimate.estimate_conf_id                                  ::integer                  AS estimate_conf_id,
		    -- fn_api_get_olap_estimate.estimate_type_id                                  ::integer                  AS estimate_type_id,
		    -- fn_api_get_olap_estimate.estimate_conf_executor                            ::varchar                  AS estimate_conf_executor,
		    -- fn_api_get_olap_estimate.result_id                                         ::integer                  AS result_id,
		    fn_api_get_olap_estimate.point_estimate                                    ::double precision         AS point_estimate,
		    -- fn_api_get_olap_estimate.var_estimate                                      ::double precision         AS var_estimate,
		    fn_api_get_olap_estimate.std_estimate                                      ::double precision         AS std_estimate,
		    -- fn_api_get_olap_estimate.student_t_quantile                                ::double precision         AS student_t_quantile,
		    fn_api_get_olap_estimate.confidence_interval                               ::double precision         AS confidence_interval,
		    -- fn_api_get_olap_estimate.lower_bound                                       ::double precision         AS lower_bound,
		    -- fn_api_get_olap_estimate.upper_bound                                       ::double precision         AS upper_bound,
		    fn_api_get_olap_estimate.calc_started                                      ::timestamp with time zone AS calc_started,
		    fn_api_get_olap_estimate.calc_duration                                     ::interval                 AS calc_duration,
		    -- fn_api_get_olap_estimate.extension_version                                 ::text                     AS extension_version,
		    -- fn_api_get_olap_estimate.sampling_units                                    ::text                     AS sampling_units,
		    fn_api_get_olap_estimate.min_ssize                                         ::double precision         AS min_ssize,
		    fn_api_get_olap_estimate.act_ssize                                         ::bigint                   AS act_ssize,
		    fn_api_get_olap_estimate.is_latest                                         ::boolean                  AS is_latest,
		    -- fn_api_get_olap_estimate.calc_executor                                     ::varchar                  AS calc_executor,
		    -- fn_api_get_olap_estimate.number_of_historical                              ::int8                     AS number_of_historical,
		    -- fn_api_get_olap_estimate.estimate_conf_status_id                           ::integer                  AS estimate_conf_status_id,
		    fn_api_get_olap_estimate.estimate_conf_status_label_cs                     ::varchar                  AS estimate_conf_status_label_cs,
		    -- fn_api_get_olap_estimate.estimate_conf_status_label_en                     ::varchar                  AS estimate_conf_status_label_en,
		    -- fn_api_get_olap_estimate.estimate_conf_status_description_cs               ::text                     AS estimate_conf_status_description_cs,
		    -- fn_api_get_olap_estimate.estimate_conf_status_description_en               ::varchar                  AS estimate_conf_status_description_en,
		    -- fn_api_get_olap_estimate.is_configured                                     ::boolean                  AS is_configured,
		    -- fn_api_get_olap_estimate.is_calculated                                     ::boolean                  AS is_calculated,
		    -- fn_api_get_olap_estimate.additivity_id                                     ::integer                  AS additivity_id,
		    fn_api_get_olap_estimate.additivity_label_cs                               ::varchar                  AS additivity_label_cs,
		    -- fn_api_get_olap_estimate.additivity_label_en                               ::varchar                  AS additivity_label_en,
		    -- fn_api_get_olap_estimate.additivity_description_cs                         ::text                     AS additivity_description_cs,
		    -- fn_api_get_olap_estimate.additivity_description_en                         ::varchar                  AS additivity_description_en,
		    fn_api_get_olap_estimate.is_attr_additive                                  ::boolean                  AS is_attr_additive,
		    fn_api_get_olap_estimate.is_geo_additive                                   ::boolean                  AS is_geo_additive,
		    fn_api_get_olap_estimate.is_additive                                       ::boolean                  AS is_additive,
		    array_to_string(fn_api_get_olap_estimate.attr_diffs_downwards, ';', 'NULL')::text                     AS attr_diffs_downwards,
		    array_to_string(fn_api_get_olap_estimate.attr_diffs_upwards, ';', 'NULL')  ::text                     AS attr_diffs_upwards,
		    array_to_string(fn_api_get_olap_estimate.geo_diffs_downwards, ';', 'NULL') ::text                     AS geo_diffs_downwards,
		    array_to_string(fn_api_get_olap_estimate.geo_diffs_upwards, ';', 'NULL')   ::text                     AS geo_diffs_upwards
	FROM
	    nfiesta.fn_api_get_olap_estimate(2, 3, 0, 0, 1,0, array[1]::int4[], array[1]::int4[], null::int4[], array[6]::int4[], true, true, true, 1E-08, 1E-08, 0.05) AS fn_api_get_olap_estimate
	WHERE
			fn_api_get_olap_estimate.estimate_conf_status_id IN (200,300);
*/
-- </function>
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------