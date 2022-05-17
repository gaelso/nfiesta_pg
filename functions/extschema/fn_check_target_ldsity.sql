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
    BEGIN
        IF (TG_OP = 'DELETE') THEN
	    IF 
		(select count(*)>0 from (select (nfiesta_test.fn_add_plot_target_attr(array_agg(vars), 1e-6, false)).diff from 
			(select 
				array_agg(distinct t_variable_hierarchy.variable) || array_agg(distinct t_variable_hierarchy.variable_superior) as vars
			from old_table 
			inner join nfiesta_test.t_variable_hierarchy on (old_table.variable = t_variable_hierarchy.variable or old_table.variable = t_variable_hierarchy.variable_superior)
			) as foo) as bar
		) 
		THEN RAISE EXCEPTION 'local densities on plot XY are not additive';
            END IF;
        ELSIF (TG_OP = 'UPDATE') THEN
	    IF 
		(select count(*)>0 from (select (nfiesta_test.fn_add_plot_target_attr(array_agg(vars), 1e-6, false)).diff from 
			(select 
				array_agg(distinct t_variable_hierarchy.variable) || array_agg(distinct t_variable_hierarchy.variable_superior) as vars
			from new_table 
			inner join nfiesta_test.t_variable_hierarchy on (new_table.variable = t_variable_hierarchy.variable or new_table.variable = t_variable_hierarchy.variable_superior)
			) as foo) as bar
		) 
		THEN RAISE EXCEPTION 'local densities on plot XY are not additive';
            END IF;
        ELSIF (TG_OP = 'INSERT') THEN
    	    IF 
		(select count(*)>0 from (select (nfiesta_test.fn_add_plot_target_attr(array_agg(vars), 1e-6, false)).diff from 
			(select 
				array_agg(distinct t_variable_hierarchy.variable) || array_agg(distinct t_variable_hierarchy.variable_superior) as vars
			from new_table 
			inner join nfiesta_test.t_variable_hierarchy on (new_table.variable = t_variable_hierarchy.variable or new_table.variable = t_variable_hierarchy.variable_superior)
			) as foo) as bar
		) 
		THEN RAISE EXCEPTION 'local densities on plot XY are not additive';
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
update nfiesta_test.t_target_data SET value = 13 where id = 3 or id = 4;
delete from nfiesta_test.t_target_data where id = 3;
insert into nfiesta_test.t_target_data (plot, value, reference_year_set, variable, value_inserted, is_latest) values (5, 0.5, 2, 7, now(), true), (5, 0.5, 2, 8, now(), true);
*/
