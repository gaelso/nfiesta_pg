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
