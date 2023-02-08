--
-- Copyright 2021, 2022 ÚHÚL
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
CREATE OR REPLACE FUNCTION @extschema@.fn_update_last_change() RETURNS TRIGGER AS $src$
    DECLARE
    BEGIN
        IF (TG_OP = 'DELETE' or TG_OP = 'UPDATE' or TG_OP = 'INSERT') THEN
		IF (TG_TABLE_NAME = 't_target_data' or TG_TABLE_NAME = 't_auxiliary_data') THEN
			with w_data as (
				select 
					available_datasets, max(value_inserted) as max_val_ins
				from trans_table
				group by available_datasets
			)
			update @extschema@.t_available_datasets 
			set last_change = w_data.max_val_ins
			from w_data
			where t_available_datasets.id = w_data.available_datasets
			;
		ELSE
			RAISE EXCEPTION 'fn_update_last_change -- % -- table name not known: %', TG_OP, TG_TABLE_NAME;
		END IF;
	ELSE
		RAISE EXCEPTION 'fn_update_last_change -- trigger operation not known: %', TG_OP;
	END IF;
        RETURN NULL; -- result is ignored since this is an AFTER trigger
    END;
$src$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION @extschema@.fn_check_t_target_data() RETURNS TRIGGER AS $src$
    DECLARE
		_vars int[];
		_vars_add_set int[];
		_plots int[];
		_refyearsets int[];
		_errp json;
    BEGIN
        IF (TG_OP = 'DELETE' or TG_OP = 'UPDATE' or TG_OP = 'INSERT') THEN
			IF (TG_TABLE_NAME = 't_target_data') THEN
				with w_vars_add_set as (
						select array_prepend(node, edges) as vs
					from trans_table
					inner join @extschema@.t_available_datasets on (trans_table.available_datasets = t_available_datasets.id)
					inner join @extschema@.v_variable_hierarchy_plot
						on ((t_available_datasets.variable 		= v_variable_hierarchy_plot.node
							or t_available_datasets.variable 	= any (v_variable_hierarchy_plot.edges))
						and t_available_datasets.panel 			= v_variable_hierarchy_plot.panel
						and t_available_datasets.reference_year_set 	= v_variable_hierarchy_plot.reference_year_set
						)
				)
				, w_vars_add_set_un as (
						select unnest(vs) as v from w_vars_add_set
				)
				
				select 
					array_agg(distinct v)						into _vars_add_set	
				from w_vars_add_set_un;

				select 
					array_agg(distinct t_available_datasets.variable)		into _vars		
				from trans_table
				inner join @extschema@.t_available_datasets on (trans_table.available_datasets = t_available_datasets.id);
				
				select 
					array_agg(distinct plot) 					into _plots		
				from trans_table;
				
				select 
					array_agg(distinct t_available_datasets.reference_year_set) 	into _refyearsets	
				from trans_table
				inner join @extschema@.t_available_datasets on (trans_table.available_datasets = t_available_datasets.id);

			ELSIF (TG_TABLE_NAME = 't_available_datasets') THEN
				with w_vars_add_set as (
						select array_prepend(node, edges) as vs
					from trans_table
					inner join @extschema@.v_variable_hierarchy_plot
						on ((trans_table.variable = v_variable_hierarchy_plot.node
							or trans_table.variable 		= any (v_variable_hierarchy_plot.edges))
						and trans_table.panel 				= v_variable_hierarchy_plot.panel
						and trans_table.reference_year_set 		= v_variable_hierarchy_plot.reference_year_set
						)
				)
				, w_vars_add_set_un as (
						select unnest(vs) as v from w_vars_add_set
				)
				select array_agg(distinct v)			into _vars_add_set		from w_vars_add_set_un;
				select array_agg(distinct variable)		into _vars			from trans_table;
				select array_agg(distinct f_p_plot.gid)		into _plots			from trans_table
					inner join sdesign.t_panel on (trans_table.panel = t_panel.id)
					inner join sdesign.cm_cluster2panel_mapping on (t_panel.id = cm_cluster2panel_mapping.panel)
					inner join sdesign.t_cluster on (cm_cluster2panel_mapping.cluster = t_cluster.id)
					inner join sdesign.f_p_plot on (t_cluster.id = f_p_plot.cluster)
					inner join sdesign.cm_plot2cluster_config_mapping on (f_p_plot.gid = cm_plot2cluster_config_mapping.plot)
					inner join sdesign.t_cluster_configuration on (t_cluster_configuration.id = cm_plot2cluster_config_mapping.cluster_configuration)
					where t_panel.cluster_configuration = t_cluster_configuration.id
					;
				select array_agg(distinct reference_year_set) 	into _refyearsets 		from trans_table;
			ELSE
				RAISE EXCEPTION 'fn_check_t_target_data -- % -- table name not known: %', TG_OP, TG_TABLE_NAME;
			END IF;


			if _vars_add_set is not null then
				--raise notice '%		fn_check_t_target_data -- % -- % -- CHECK START -- select target_data.fn_add_plot_target_attr(%, %, %, %, %);', clock_timestamp()::timestamp with time zone at time zone 'Europe/Prague', TG_TABLE_NAME, TG_OP, _vars_add_set, _plots, _refyearsets, 1e-6, true;
				
				with w_err as (
					select @extschema@.fn_add_plot_target_attr(_vars_add_set, _plots, _refyearsets, 1e-6, true) as fn_err
				)
				, w_err_t as (
					select (fn_err).* from w_err
				)
				, w_err_json as (
					select 
						json_build_object(
							'plot'				, plot,
							'reference_year_set'		, reference_year_set,
							'variable'			, variable,
							'ldsity'			, ldsity,
							'ldsity_sum'			, ldsity_sum,
							'variables_def'			, variables_def,
							'variables_found'		, variables_found,
							'diff'				, diff
						) as errj
					from w_err_t
				)
				select json_agg(errj) into _errp from w_err_json;
				--raise notice '%		fn_check_t_target_data -- % -- % -- CHECK STOP', clock_timestamp()::timestamp with time zone at time zone 'Europe/Prague', TG_TABLE_NAME, TG_OP;

				IF
					(json_array_length(_errp) > 0)
					THEN RAISE EXCEPTION 'fn_check_t_target_data -- % -- % -- plot level local densities are not additive:
						checked variables: %, variables in additivity set: %, checked plots: %,
						found err plots: 
						%', TG_TABLE_NAME, TG_OP, _vars, _vars_add_set, _plots, jsonb_pretty(_errp::jsonb);
				END IF;
			else
				RAISE WARNING 'fn_check_t_target_data -- % -- % -- additivity check was skiped:
						* 0 rows edited (last line displays no plots)
						* corresponding variable hierarchy not found (last line displays no variables in additivity set)
						checked variables: %, variables in additivity set: %, checked plots: %,'
						, TG_TABLE_NAME, TG_OP, _vars, _vars_add_set, _plots;
			end if;
	ELSE
		RAISE EXCEPTION 'fn_check_t_target_data -- trigger operation not known: %', TG_OP;
	END IF;
        RETURN NULL; -- result is ignored since this is an AFTER trigger
    END;
$src$ LANGUAGE plpgsql;

---------------------------------------------

DROP TRIGGER trg__target_data__ins ON @extschema@.t_target_data;
CREATE TRIGGER trg__target_data__ins
    AFTER INSERT ON @extschema@.t_target_data
    REFERENCING NEW TABLE AS trans_table
    FOR EACH STATEMENT EXECUTE FUNCTION @extschema@.fn_update_last_change();

DROP TRIGGER trg__target_data__upd ON @extschema@.t_target_data;
CREATE TRIGGER trg__target_data__upd
    AFTER UPDATE ON @extschema@.t_target_data
    REFERENCING NEW TABLE AS trans_table
    FOR EACH STATEMENT EXECUTE FUNCTION @extschema@.fn_update_last_change();

DROP TRIGGER trg__target_data__del ON @extschema@.t_target_data;
CREATE TRIGGER trg__target_data__del
    AFTER DELETE ON @extschema@.t_target_data
    REFERENCING OLD TABLE AS trans_table
    FOR EACH STATEMENT EXECUTE FUNCTION @extschema@.fn_update_last_change();

---------------------------------------------
/* 
DROP TRIGGER trg__auxiliary_data__ins ON @extschema@.t_auxiliary_data;
CREATE TRIGGER trg__auxiliary_data__ins
    AFTER INSERT ON @extschema@.t_auxiliary_data
    REFERENCING NEW TABLE AS trans_table
    FOR EACH STATEMENT EXECUTE FUNCTION @extschema@.fn_update_last_change();

DROP TRIGGER trg__auxiliary_data__upd ON @extschema@.t_auxiliary_data;
CREATE TRIGGER trg__auxiliary_data__upd
    AFTER UPDATE ON @extschema@.t_auxiliary_data
    REFERENCING NEW TABLE AS trans_table
    FOR EACH STATEMENT EXECUTE FUNCTION @extschema@.fn_update_last_change();

DROP TRIGGER trg__auxiliary_data__del ON @extschema@.t_auxiliary_data;
CREATE TRIGGER trg__auxiliary_data__del
    AFTER DELETE ON @extschema@.t_auxiliary_data
    REFERENCING OLD TABLE AS trans_table
    FOR EACH STATEMENT EXECUTE FUNCTION @extschema@.fn_update_last_change();
*/
---------------------------------------------

DROP TRIGGER trg__available_datasets__ins ON @extschema@.t_available_datasets;
CREATE TRIGGER trg__available_datasets__ins
    AFTER INSERT ON @extschema@.t_available_datasets
    REFERENCING NEW TABLE AS trans_table
    FOR EACH STATEMENT EXECUTE FUNCTION @extschema@.fn_check_t_target_data();

DROP TRIGGER trg__available_datasets__upd ON @extschema@.t_available_datasets;
CREATE TRIGGER trg__available_datasets__upd
    AFTER UPDATE ON @extschema@.t_available_datasets
    REFERENCING NEW TABLE AS trans_table
    FOR EACH STATEMENT EXECUTE FUNCTION @extschema@.fn_check_t_target_data();

DROP TRIGGER trg__available_datasets__del ON @extschema@.t_available_datasets;
CREATE TRIGGER trg__available_datasets__del
    AFTER DELETE ON @extschema@.t_available_datasets
    REFERENCING OLD TABLE AS trans_table
    FOR EACH STATEMENT EXECUTE FUNCTION @extschema@.fn_check_t_target_data();
