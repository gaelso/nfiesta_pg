ALTER TABLE @extschema@.cm_plot2cell_mapping
    ADD CONSTRAINT cm_plot2cell_mapping__plot_estimation_cell_unique UNIQUE (plot, estimation_cell);

ALTER TABLE @extschema@.cm_plot2param_area_mapping
    ADD CONSTRAINT cm_plot2param_area_mapping__plot_param_area_unique UNIQUE (plot, param_area);
