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
-- 1. add column estimation_cell_collection to t_stratum_in_estimation_cell
ALTER TABLE nfiesta.t_stratum_in_estimation_cell
    ADD COLUMN estimation_cell_collection integer;

ALTER TABLE nfiesta.t_stratum_in_estimation_cell
    ADD CONSTRAINT fkey_t_stratum_in_estimation_cell_estimation_cell_collection
    FOREIGN KEY (estimation_cell_collection)
    REFERENCES nfiesta.c_estimation_cell_collection (id)
    ON UPDATE CASCADE ON DELETE NO ACTION;

CREATE INDEX idx_t_stratum_in_estimation_cell_estimation_cell_collection
    ON nfiesta.t_stratum_in_estimation_cell (estimation_cell_collection);

UPDATE nfiesta.t_stratum_in_estimation_cell
SET estimation_cell_collection = t1.estimation_cell_collection
FROM nfiesta.c_estimation_cell AS t1
WHERE t_stratum_in_estimation_cell.estimation_cell = t1.id;

-- 2. adjust param area columns

drop view if exists nfiesta.v_conf_overview;
ALTER TABLE nfiesta.f_a_param_area RENAME COLUMN param_area_id TO cell;
ALTER TABLE nfiesta.f_a_param_area RENAME COLUMN param_area_code TO estimation_cell;

ALTER TABLE nfiesta.f_a_param_area ALTER COLUMN estimation_cell TYPE integer USING estimation_cell::integer;

ALTER TABLE nfiesta.f_a_param_area ADD CONSTRAINT fkey_f_a_param_area_cell
    FOREIGN KEY (cell)
    REFERENCES nfiesta.f_a_cell (gid)
    ON UPDATE CASCADE ON DELETE NO ACTION;

ALTER TABLE nfiesta.f_a_param_area ADD CONSTRAINT fkey_f_a_param_area_estimation_cell
    FOREIGN KEY (estimation_cell)
    REFERENCES nfiesta.c_estimation_cell (id)
    ON UPDATE CASCADE ON DELETE NO ACTION;

CREATE INDEX idx_f_a_param_area_cell
    ON nfiesta.f_a_param_area (cell);

CREATE INDEX idx_f_a_param_area_estimation_cell
    ON nfiesta.f_a_param_area (estimation_cell);   


-- <function name="fn_api_create_param_area_type" schema="extschema" src="functions/extschema/gui_api/fn_api_create_param_area_type.sql">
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
--	fn_api_create_param_area_type
--------------------------------------------------------------------------------;

	--DROP FUNCTION IF EXISTS nfiesta.fn_api_create_param_area_type(int);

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
		--------------------------------------------------------------------------------;
		-- estimation cell collection id is null
		IF (_estimation_cell_collection_id IS NULL)
		THEN
			RAISE EXCEPTION
			'The identification number of the estimation cell collection must not be null.';
		END IF;

		--------------------------------------------------------------------------------;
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
		--------------------------------------------------------------------------------;
		-- too many estimation cell collections
		IF (SELECT count(a.id) <> 1
			FROM nfiesta.c_estimation_cell_collection AS a
			WHERE (a.id = _estimation_cell_collection_id))
		THEN
			RAISE EXCEPTION
			'More than one estimation cell collection found for id = %.',
			_estimation_cell_collection_id;
		END IF;

		--------------------------------------------------------------------------------;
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

		--------------------------------------------------------------------------------;
		-- 2) Copy estimation cell segments into parametization area for new parametrization area type
		WITH w_param_area AS
		(
			SELECT
				b.gid						AS cell,
				a.id						AS estimation_cell,
				_param_area_type_id				AS param_area_type,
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
			(cell, estimation_cell, param_area_type, geom, label, label_en, description, description_en)
		SELECT
			cell, estimation_cell, param_area_type, geom, label, label_en, description, description_en
		FROM w_param_area
		ORDER BY param_area_type, estimation_cell, cell;

		--------------------------------------------------------------------------------;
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
				(a.estimation_cell = b.estimation_cell)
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


		--------------------------------------------------------------------------------;
		-- inferior estimation cells
		WITH RECURSIVE w_inferior_estimation_cells AS
		(
                        SELECT
                                t1.id AS estimation_cell,
                                t2.gid AS param_area
                        FROM
                                nfiesta.c_estimation_cell AS t1
                        INNER JOIN
                                nfiesta.f_a_param_area AS t2
                        ON t1.id = t2.estimation_cell
                        WHERE
                                (t1.estimation_cell_collection = _estimation_cell_collection_id)
                        UNION ALL
                        SELECT
                                t2.cell AS estimation_cell,
                                t1.param_area
                        FROM
                                w_inferior_estimation_cells AS t1
                        INNER JOIN
                                nfiesta.t_estimation_cell_hierarchy AS t2
                        ON t1.estimation_cell = t2.cell_superior
		)
		-- SELECT DISTINCT estimation_cell_collection_id FROM w_inferior_estimation_cells ORDER BY estimation_cell_collection_id;

		INSERT INTO
			nfiesta.cm_cell2param_area_mapping
			(estimation_cell, param_area)
		SELECT
			estimation_cell, param_area
		FROM
			w_inferior_estimation_cells
		ORDER BY param_area, estimation_cell;

		--------------------------------------------------------------------------------;
		RETURN _param_area_type_id;
	END;
	$function$;

	COMMENT ON FUNCTION nfiesta.fn_api_create_param_area_type(int)
	IS 'Function creates new parametrization area type for estimation cell collection.';

	/*
	--------------------------------------------------------------------------------;

	SELECT nfiesta.fn_api_create_param_area_type(null);

	SELECT nfiesta.fn_api_create_param_area_type(0);

	--------------------------------------------------------------------------------;

	SELECT nfiesta.fn_api_create_param_area_type(5);		--> takes 1.5 minutes

	--------------------------------------------------------------------------------;

	-- c_param_area_type (1 row)

	SELECT * FROM nfiesta.c_param_area_type;

	DELETE FROM nfiesta.c_param_area_type;


	-- f_a_param_area (177 rows)

	SELECT count(*) FROM nfiesta.f_a_param_area;

	SELECT * FROM nfiesta.f_a_param_area;

	DELETE FROM nfiesta.f_a_param_area;


	-- cm_plot2param_area_mapping (2 128 280 rows)

	SELECT count(*) FROM nfiesta.cm_plot2param_area_mapping;

	SELECT * FROM nfiesta.cm_plot2param_area_mapping LIMIT 1000;

	DELETE FROM nfiesta.cm_plot2param_area_mapping;


	-- cm_cell2param_area_mapping (177 rows)

	SELECT count(*) FROM nfiesta.cm_cell2param_area_mapping;

	SELECT * FROM nfiesta.cm_cell2param_area_mapping;

	DELETE FROM nfiesta.cm_cell2param_area_mapping;

	--------------------------------------------------------------------------------;
	*/

-- </function>

-- <view name="v_conf_overview" schema="extschema" src="views/extschema/v_conf_overview.sql">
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

-- drop view if exists nfiesta.v_conf_overview;
create or replace view nfiesta.v_conf_overview as (
with w_confs AS MATERIALIZED (
	select
		t_estimate_conf.id as estimate_conf,
		t_total_estimate_conf.id as total_estimate_conf,
		t_total_estimate_conf.panel_refyearset_group,
		t_aux_conf.id as aux_conf,
		t_aux_conf.panel_refyearset_group AS aux_conf_prg,
		t_total_estimate_conf_denom.id as total_estimate_conf__denom,
		t_aux_conf_denom.id as aux_conf__denom,
		case 	when 
				t_total_estimate_conf.id is not null and 
				t_aux_conf.id is null and 
				t_total_estimate_conf_denom.id is null and 
				t_aux_conf_denom.id is null 
			then '1p_total'
			when 
				t_total_estimate_conf.id is not null and 
				t_aux_conf.id is null and 
				t_total_estimate_conf_denom.id is not null and 
				t_aux_conf_denom.id is null 
			then '1p1p_ratio'
			when 
				t_total_estimate_conf.id is not null and 
				t_aux_conf.id is not null and 
				t_total_estimate_conf_denom.id is null and 
				t_aux_conf_denom.id is null 
			then '2p_total'
			when 
				t_total_estimate_conf.id is not null and 
				t_aux_conf.id is not null and 
				t_total_estimate_conf_denom.id is not null and 
				t_aux_conf_denom.id is null 
			then '2p1p_ratio'
			when 
				t_total_estimate_conf.id is not null and 
				t_aux_conf.id is null and 
				t_total_estimate_conf_denom.id is not null and 
				t_aux_conf_denom.id is not null 
			then '1p2p_ratio'
			when 
				t_total_estimate_conf.id is not null and 
				t_aux_conf.id is not null and 
				t_total_estimate_conf_denom.id is not null and 
				t_aux_conf_denom.id is not null 
			then '2p2p_ratio'
			else 'unknown'
		end as estimate_type_str,
		coalesce(t_aux_conf.sigma, t_aux_conf_denom.sigma) as sigma,
		coalesce(t_total_estimate_conf.force_synthetic, t_total_estimate_conf_denom.force_synthetic) as force_synthetic,
------------------------additional info begin-----------------------------------
		coalesce(t_aux_conf.param_area, t_aux_conf_denom.param_area) as param_area, 
		coalesce(f_a_param_area.label_en, f_a_param_area_denom.label_en) as param_area_label_en,
		coalesce(t_aux_conf.model, t_aux_conf_denom.model) as model, 
		coalesce(t_model.description, t_model_denom.description) as model_description,
		t_total_estimate_conf.estimation_cell, c_estimation_cell.label as estimation_cell_label, c_estimation_cell.estimation_cell_collection, --f_a_cell.geom,
		t_variable.id as variable, t_variable.target_variable,
		(((c_target_variable.metadata->'en')->'indicator')->>'label'::varchar) as target_variable_label,
		t_variable.sub_population_category, c_sub_population_category.label as sub_population_category_label,
		t_variable.area_domain_category, c_area_domain_category.label as area_domain_category_label,
		c_estimation_period.estimate_date_begin, c_estimation_period.estimate_date_end
------------------------additional info end-------------------------------------
	from nfiesta.t_estimate_conf
        inner join nfiesta.t_total_estimate_conf ON t_total_estimate_conf.id = t_estimate_conf.total_estimate_conf
	inner join nfiesta.c_estimation_period ON c_estimation_period.id = t_total_estimate_conf.estimation_period
	left join nfiesta.t_aux_conf ON t_aux_conf.id = t_total_estimate_conf.aux_conf
        left join nfiesta.t_total_estimate_conf as t_total_estimate_conf_denom ON t_total_estimate_conf_denom.id = t_estimate_conf.denominator
	left join nfiesta.t_aux_conf as t_aux_conf_denom ON t_aux_conf_denom.id = t_total_estimate_conf_denom.aux_conf
------------------------additional info begin-----------------------------------
	left join nfiesta.f_a_param_area on (t_aux_conf.param_area = f_a_param_area.gid)
	left join nfiesta.t_model on (t_aux_conf.model = t_model.id)
	left join nfiesta.f_a_param_area as f_a_param_area_denom on (t_aux_conf_denom.param_area = f_a_param_area_denom.gid)
	left join nfiesta.t_model as t_model_denom on (t_aux_conf_denom.model = t_model_denom.id)
	inner join nfiesta.c_estimation_cell on (t_total_estimate_conf.estimation_cell = c_estimation_cell.id)
	inner join nfiesta.t_variable on (t_total_estimate_conf.variable = t_variable.id)
	inner join nfiesta.c_target_variable on (t_variable.target_variable = c_target_variable.id)
	left join nfiesta.c_sub_population_category on (t_variable.sub_population_category = c_sub_population_category.id)
	left join nfiesta.c_area_domain_category on (t_variable.area_domain_category = c_area_domain_category.id)
------------------------additional info end-------------------------------------
	order by t_estimate_conf.id
)
, w_confs_2nd_panels AS MATERIALIZED (
	select w_confs.*,
		array_agg(t_panel_refyearset_group.panel order by t_panel_refyearset_group.panel) as panels,
		array_agg(t_panel_refyearset_group.reference_year_set order by t_panel_refyearset_group.panel) as ref_year_sets
	from w_confs
	inner join nfiesta.t_panel_refyearset_group on (t_panel_refyearset_group.panel_refyearset_group = w_confs.panel_refyearset_group)
	group by w_confs.estimate_conf, w_confs.total_estimate_conf, w_confs.panel_refyearset_group, 
			w_confs.aux_conf, w_confs.aux_conf_prg, w_confs.total_estimate_conf__denom, w_confs.aux_conf__denom,
			w_confs.estimate_type_str, w_confs.sigma, w_confs.force_synthetic,
			w_confs.param_area, w_confs.param_area_label_en,
			w_confs.model, w_confs.model_description,
			w_confs.estimation_cell, w_confs.estimation_cell_label, w_confs.estimation_cell_collection,
			w_confs.variable, w_confs.target_variable, w_confs.target_variable_label,
			w_confs.sub_population_category, w_confs.sub_population_category_label, w_confs.area_domain_category, w_confs.area_domain_category_label,
			w_confs.estimate_date_begin, w_confs.estimate_date_end
)
	select w_confs_2nd_panels.*,
		array_agg(t_panel_refyearset_group.panel order by t_panel_refyearset_group.panel) as aux_conf_panels
	from w_confs_2nd_panels
	left join nfiesta.t_panel_refyearset_group on (t_panel_refyearset_group.panel_refyearset_group = w_confs_2nd_panels.aux_conf_prg)
	group by w_confs_2nd_panels.estimate_conf, w_confs_2nd_panels.total_estimate_conf, w_confs_2nd_panels.panel_refyearset_group, 
			w_confs_2nd_panels.aux_conf, w_confs_2nd_panels.aux_conf_prg, w_confs_2nd_panels.total_estimate_conf__denom, w_confs_2nd_panels.aux_conf__denom,
			w_confs_2nd_panels.estimate_type_str, w_confs_2nd_panels.sigma, w_confs_2nd_panels.force_synthetic,
			w_confs_2nd_panels.param_area, w_confs_2nd_panels.param_area_label_en,
			w_confs_2nd_panels.model, w_confs_2nd_panels.model_description,
			w_confs_2nd_panels.estimation_cell, w_confs_2nd_panels.estimation_cell_label, w_confs_2nd_panels.estimation_cell_collection, w_confs_2nd_panels.variable, w_confs_2nd_panels.target_variable, w_confs_2nd_panels.target_variable_label,
			w_confs_2nd_panels.sub_population_category, w_confs_2nd_panels.sub_population_category_label, w_confs_2nd_panels.area_domain_category, w_confs_2nd_panels.area_domain_category_label,
			w_confs_2nd_panels.estimate_date_begin, w_confs_2nd_panels.estimate_date_end,
			w_confs_2nd_panels.panels, w_confs_2nd_panels.ref_year_sets

);
--select * from nfiesta.v_conf_overview;

GRANT SELECT ON TABLE nfiesta.v_conf_overview TO PUBLIC;

-- </view>
