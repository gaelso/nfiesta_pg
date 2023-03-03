DROP TABLE IF EXISTS nfiesta_test.t_additivity_set_plot;

CREATE TABLE IF NOT EXISTS nfiesta_test.t_additivity_set_plot
(
    id serial NOT NULL,
    panel integer,
    reference_year_set integer,
    node integer,
    edges integer[],
	add_check_treshold double precision,
	valid_from timestamp with time zone default now(),
	CONSTRAINT pkey__t_additivity_set_plot PRIMARY KEY (id)
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS nfiesta_test.t_additivity_set_plot
    OWNER to vagrant;

REVOKE ALL ON TABLE nfiesta_test.t_additivity_set_plot FROM PUBLIC;

GRANT /*UPDATE, INSERT, DELETE,*/ SELECT ON TABLE nfiesta_test.t_additivity_set_plot TO app_nfiesta;

GRANT ALL ON TABLE nfiesta_test.t_additivity_set_plot TO vagrant;

GRANT SELECT ON TABLE nfiesta_test.t_additivity_set_plot TO PUBLIC;

COMMENT ON TABLE nfiesta_test.t_additivity_set_plot
    IS 'Maping table for table f_a_cell. Storing hierarchy of cells.';

---------------------------------------------

CREATE OR REPLACE FUNCTION nfiesta_test.tg_refresh_t_additivity_set_plot()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
	INSERT INTO nfiesta_test.t_additivity_set_plot(panel, reference_year_set, node, edges, add_check_treshold) 
	SELECT node_ads.panel,
		node_ads.reference_year_set,
		t_variable_hierarchy.variable_superior AS node,
		array_agg(t_variable_hierarchy.variable ORDER BY t_variable_hierarchy.variable) AS edges,
		10e-6 as add_check_treshold
	FROM (select * from nfiesta_test.t_variable_hierarchy where id = 1) /*trans_table*/ as t_variable_hierarchy
	JOIN nfiesta_test.t_variable node_var ON t_variable_hierarchy.variable_superior = node_var.id
	JOIN nfiesta_test.t_available_datasets node_ads ON node_var.id = node_ads.variable
	JOIN nfiesta_test.t_variable edge_var ON t_variable_hierarchy.variable = edge_var.id
	JOIN nfiesta_test.t_available_datasets edge_ads ON edge_var.id = edge_ads.variable
	LEFT JOIN nfiesta_test.c_sub_population_category edge_spc ON edge_var.sub_population_category = edge_spc.id
	LEFT JOIN nfiesta_test.c_area_domain_category edge_adc ON edge_var.area_domain_category = edge_adc.id
	LEFT JOIN nfiesta_test.c_auxiliary_variable_category edge_avc ON edge_var.auxiliary_variable_category = edge_avc.id
	WHERE 
		node_ads.panel = edge_ads.panel AND node_ads.reference_year_set = edge_ads.reference_year_set
		AND node_var.auxiliary_variable_category IS NULL AND edge_var.auxiliary_variable_category IS NULL 
	GROUP BY node_ads.panel, node_ads.reference_year_set, t_variable_hierarchy.variable_superior, edge_spc.sub_population, edge_adc.area_domain, edge_avc.auxiliary_variable
	ORDER BY node_ads.panel, node_ads.reference_year_set, t_variable_hierarchy.variable_superior, edge_spc.sub_population, edge_adc.area_domain, edge_avc.auxiliary_variable;

  RETURN NULL;
END;
$$;

--target_data.t_categorization_setup
drop trigger if exists trg__t_variable_hierarchy__refresh_t_additivity_set_plot ON nfiesta_test.t_variable_hierarchy;
CREATE TRIGGER trg__t_variable_hierarchy__refresh_t_additivity_set_plot
AFTER UPDATE ON nfiesta_test.t_variable_hierarchy
REFERENCING NEW TABLE AS trans_table
FOR EACH STATEMENT EXECUTE PROCEDURE nfiesta_test.tg_refresh_t_additivity_set_plot();

/*
delete from nfiesta_test.t_additivity_set_plot;
select * from nfiesta_test.t_additivity_set_plot;
select * from nfiesta_test.t_variable_hierarchy;
update nfiesta_test.t_variable_hierarchy set variable = 17 where id = 14;
*/
--target_data.t_categorization_setup

drop trigger if exists trg__t_variable_hierarchy__refresh_t_additivity_set_plot ON nfiesta_test.t_variable_hierarchy;
CREATE TRIGGER trg__t_variable_hierarchy__refresh_t_additivity_set_plot
AFTER INSERT OR UPDATE ON nfiesta_test.t_variable_hierarchy
REFERENCING NEW TABLE AS trans_table
FOR EACH STATEMENT EXECUTE PROCEDURE nfiesta_test.tg_refresh_t_additivity_set_plot();



drop trigger if exists trg__t_categorization_setup__refresh_v_variable_hierarchy ON target_data.t_categorization_setup;
CREATE TRIGGER trg__t_categorization_setup__refresh_v_variable_hierarchy
AFTER DELETE ON target_data.t_categorization_setup
REFERENCING OLD TABLE AS trans_table
FOR EACH STATEMENT EXECUTE PROCEDURE target_data.tg_refresh_v_variable_hierarchy();


--target_data.cm_ldsity2target2categorization_setup
drop trigger if exists trg__cm_ldsity2target2categorization_setup__refresh_v_variable_hierarchy ON target_data.cm_ldsity2target2categorization_setup;
CREATE TRIGGER trg__cm_ldsity2target2categorization_setup__refresh_v_variable_hierarchy
AFTER INSERT OR UPDATE OR DELETE
ON target_data.cm_ldsity2target2categorization_setup
FOR EACH STATEMENT EXECUTE PROCEDURE target_data.tg_refresh_v_variable_hierarchy();


 