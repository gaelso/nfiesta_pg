/*
	unique index and configuration function 
 */

CREATE UNIQUE INDEX  ukey__t_variable__all_columns ON TABLE nfiesta.t_variable (target_variable, area_domain_category, sub_population_category, auxiliary_variable_category);

-- <function name="fn_1p_est_configuration" schema="extschema" src="functions/extschema/fn_1p_est_configuration.sql">
-- </function>

-- <function name="fn_2p_est_configuration" schema="extschema" src="functions/extschema/fn_2p_est_configuration.sql">
-- </function>


