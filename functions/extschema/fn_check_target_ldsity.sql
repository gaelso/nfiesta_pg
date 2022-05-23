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

CREATE OR REPLACE FUNCTION nfiesta_test.fn_check_t_target_data() RETURNS TRIGGER AS $src$
    DECLARE
		_vars int[];
		_plots int[];
		_errp json;
    BEGIN
		IF (TG_OP = 'DELETE') THEN
			with w_vars as (
					select array_prepend(node, edges) as vs 
				from old_table 
				inner join nfiesta_test.v_variable_hierarchy 
					on (old_table.variable = v_variable_hierarchy.node 
						or old_table.variable = any (v_variable_hierarchy.edges))
			)
			, w_vars_un as (
					select unnest(vs) as v from w_vars
			)
			select array_agg(distinct v) into _vars from w_vars_un;

			select array_agg(distinct plot) into _plots from old_table;

			with w_err as (
				select nfiesta_test.fn_add_plot_target_attr(_vars, _plots, 1e-6, true) as fn_err
			)
			, w_err_t as (
				select (fn_err).* from w_err
			)
			, w_err_json as (
				select 
					json_build_object(
						'plot'					, plot,
						'reference_year_set'	, reference_year_set,
						'variable'				, variable,
						'ldsity'				, ldsity,
						'ldsity_sum'			, ldsity_sum,
						'variables_def'			, variables_def,
						'variables_found'		, variables_found,
						'diff'					, diff
					) as errj
				from w_err_t
			)
			select json_agg(errj) into _errp from w_err_json;

			IF 
				(json_array_length(_errp) > 0) 
				THEN RAISE EXCEPTION 'fn_check_t_target_data -- delete -- plot level local densities are not additive:
					checked vars: %, checked plots: %, 
					found err plots: 
					%', _vars, _plots, jsonb_pretty(_errp::jsonb);
			END IF;
------------------------------------------------
        ELSIF (TG_OP = 'UPDATE') THEN
			with w_vars as (
					select array_prepend(node, edges) as vs 
				from new_table 
				inner join nfiesta_test.v_variable_hierarchy 
					on (new_table.variable = v_variable_hierarchy.node 
						or new_table.variable = any (v_variable_hierarchy.edges))
			)
			, w_vars_un as (
					select unnest(vs) as v from w_vars
			)
			select array_agg(distinct v) into _vars from w_vars_un;

			select array_agg(distinct plot) into _plots from new_table;

			with w_err as (
				select nfiesta_test.fn_add_plot_target_attr(_vars, _plots, 1e-6, true) as fn_err
			)
			, w_err_t as (
				select (fn_err).* from w_err
			)
			, w_err_json as (
				select 
					json_build_object(
						'plot'					, plot,
						'reference_year_set'	, reference_year_set,
						'variable'				, variable,
						'ldsity'				, ldsity,
						'ldsity_sum'			, ldsity_sum,
						'variables_def'			, variables_def,
						'variables_found'		, variables_found,
						'diff'					, diff
					) as errj
				from w_err_t
			)
			select json_agg(errj) into _errp from w_err_json;

			IF 
				(json_array_length(_errp) > 0) 
				THEN RAISE EXCEPTION 'fn_check_t_target_data -- update -- plot level local densities are not additive:
					checked vars: %, checked plots: %, 
					found err plots: 
					%', _vars, _plots, jsonb_pretty(_errp::jsonb);
			END IF;
------------------------------------------------
        ELSIF (TG_OP = 'INSERT') THEN
			with w_vars as (
					select array_prepend(node, edges) as vs 
				from new_table 
				inner join nfiesta_test.v_variable_hierarchy 
					on (new_table.variable = v_variable_hierarchy.node 
						or new_table.variable = any (v_variable_hierarchy.edges))
			)
			, w_vars_un as (
					select unnest(vs) as v from w_vars
			)
			select array_agg(distinct v) into _vars from w_vars_un;

			select array_agg(distinct plot) into _plots from new_table;

			with w_err as (
				select nfiesta_test.fn_add_plot_target_attr(_vars, _plots, 1e-6, true) as fn_err
			)
			, w_err_t as (
				select (fn_err).* from w_err
			)
			, w_err_json as (
				select 
					json_build_object(
						'plot'					, plot,
						'reference_year_set'	, reference_year_set,
						'variable'				, variable,
						'ldsity'				, ldsity,
						'ldsity_sum'			, ldsity_sum,
						'variables_def'			, variables_def,
						'variables_found'		, variables_found,
						'diff'					, diff
					) as errj
				from w_err_t
			)
			select json_agg(errj) into _errp from w_err_json;

			IF 
				(json_array_length(_errp) > 0) 
				THEN RAISE EXCEPTION 'fn_check_t_target_data -- insert -- plot level local densities are not additive:
					checked vars: %, checked plots: %, 
					found err plots: 
					%', _vars, _plots, jsonb_pretty(_errp::jsonb);
			END IF;
        END IF;
        RETURN NULL; -- result is ignored since this is an AFTER trigger
    END;
$src$ LANGUAGE plpgsql;

CREATE TRIGGER trg__target_data__ins
    AFTER INSERT ON nfiesta_test.t_target_data
    REFERENCING NEW TABLE AS new_table
    FOR EACH STATEMENT EXECUTE FUNCTION nfiesta_test.fn_check_t_target_data();

CREATE TRIGGER trg__target_data__upd
    AFTER UPDATE ON nfiesta_test.t_target_data
    REFERENCING NEW TABLE AS new_table
    FOR EACH STATEMENT EXECUTE FUNCTION nfiesta_test.fn_check_t_target_data();

CREATE TRIGGER trg__target_data__del
    AFTER DELETE ON nfiesta_test.t_target_data
    REFERENCING OLD TABLE AS old_table
    FOR EACH STATEMENT EXECUTE FUNCTION nfiesta_test.fn_check_t_target_data();

/*
select * from nfiesta_test.t_target_data where plot = 5;
select * from nfiesta_test.v_variable_hierarchy where node = 1 or 1 = any (edges);
delete from nfiesta_test.t_target_data where id = 3;

select * from nfiesta_test.t_target_data where id = 3 or id = 4;
update nfiesta_test.t_target_data SET value = 13 where id = 3 or id = 4;

insert into nfiesta_test.t_target_data (plot, value, reference_year_set, variable, value_inserted, is_latest) 
values (5, 0.5, 2, 7, now(), true), (5, 0.5, 2, 8, now(), true);
*/
