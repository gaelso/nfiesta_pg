#
# Copyright 2017, 2019 ÚHÚL
#
# Licensed under the EUPL, Version 1.2 or – as soon they will be approved by the European Commission - subsequent versions of the EUPL (the "Licence");
# You may not use this work except in compliance with the Licence.
# You may obtain a copy of the Licence at:
#
# https://joinup.ec.europa.eu/software/page/eupl
#
# Unless required by applicable law or agreed to in writing, software distributed under the Licence is distributed on an "AS IS" basis,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the Licence for the specific language governing permissions and limitations under the Licence.
#

	####################################################################################################
	#	Independent implementation of estimates computation in nFIESTA system
	#	Definitions of the nFIESTA functions in R
	####################################################################################################

	rm(list = ls()[!(ls() %in% c("NFiestaData", "FullStackTest", "Result1pTotal", "Result1pRatio", "Result2pTotal", "Result2pRatio"))]);

	####################################################################################################
	# [0] 	Function fnLoadData loads data from PostgreSQL database on server local-nfiesta

	fnLoadData <- function(host = NA, port = NA, dbname = NA, schema = NA, user = NA, password = NA)
	{
		#	Function parameters:
		#	host     <- "127.0.0.1";		# IP adress of database server
		#	port     <- "5434";			# TCP port of database server
		#	dbname   <- "nfiesta_db";		# Database name
		#	schema   <- "nfiesta_test";		# Database schema name
		#	user     <- "vagrant";			# User name
		#	password <- "vagrant";			# User password

		#	rm (host, port, dbname, schema, user, password);
		# 	rm(a, drv, con, panel, conf);

		########################################################################################
		# Return type - initialization

		a	       	<- list();

		a$SqlPlots	 	<- NA;
		a$SqlTarget	 	<- NA;
		a$SqlAux	 	<- NA;
		a$SqlCell		<- NA;
		a$SqlParam	 	<- NA;
		a$SqlModel	 	<- NA;
		a$SqlPanel	 	<- NA;
		a$SqlConf	 	<- NA;

		a$Plots	 	<- NA;
		a$Target	 	<- NA;
		a$Aux	 		<- NA;
		a$Cell		<- NA;
		a$Param	 	<- NA;
		a$Model	 	<- NA;
		a$Panel	 	<- NA;
		a$Conf	 	<- NA;

		##############################################################################################
		# SQL statements

		# Inventory plots list
		a$SqlPlots <- paste(
			"WITH w_plots AS",
			"(",
				"SELECT",
					"c.id                                           AS cluster_id,",
					"p.gid                                          AS plot_id,",
					"cl.sampling_weight                             AS chi,",
					"g.plots_per_cluster                            AS k,",
					"0.0001 * s.area_m2                             AS lambda_s,",
					"0.0001 * s.buffered_area_m2                    AS lambda_f,",
					"CASE WHEN (g.plots_per_cluster IS NOT DISTINCT FROM 1)",
					"     THEN 0.0001 * s.area_m2",
					"	ELSE 0.0001 * s.buffered_area_m2 END      AS lambda,",
					"l.id                                           AS panel_id,",
					"s.id                                           AS stratum_id,",
					"u.id                                           AS strata_set_id,",
					"a.id                                           AS country_id,",
					"coalesce(y.id,0)                               AS ref_year_id,",
					"i.id                                           AS inventory_id,",
					"c.cluster                                      AS cluster_name,",
					"p.plot                                         AS plot_name,",
					"l.panel                                        AS panel_name,",
					"s.stratum                                      AS stratum_name,",
					"u.strata_set                                   AS strata_set_name,",
					"a.label                                        AS country_name,",
					"y.label                                        AS ref_year_name,",
					"i.label                                        AS inventory_name",
				"FROM %schema%.f_p_plot                               AS p",
				"LEFT JOIN %schema%.t_cluster                         AS c  ON (c.id = p.cluster)",
				"LEFT JOIN %schema%.cm_cluster2panel_mapping          AS cl ON (cl.cluster = c.id)",
				"LEFT JOIN %schema%.t_panel                           AS l  ON (l.id = cl.panel)",
				"LEFT JOIN %schema%.t_stratum                         AS s  ON (s.id = l.stratum)",
				"LEFT JOIN %schema%.t_strata_set                      AS u  ON (u.id = s.strata_set)",
				"LEFT JOIN %schema%.c_country                         AS a  ON (a.id = u.country)",
				"LEFT JOIN %schema%.cm_plot2cluster_config_mapping    AS pg ON (pg.plot = p.gid)",
				"LEFT JOIN %schema%.t_cluster_configuration           AS g  ON (g.id = pg.cluster_configuration)",
				"LEFT JOIN %schema%.cm_refyearset2panel_mapping       AS yg ON (yg.panel = l.id)",
				"LEFT JOIN %schema%.t_reference_year_set              AS y  ON (y.id = yg.reference_year_set)",
				"LEFT JOIN %schema%.t_inventory_campaign              AS i  ON (i.id = y.inventory_campaign)",
			")",
			"SELECT cluster_id, plot_id, chi, k, lambda_s, lambda_f, lambda,",
			"       panel_id, stratum_id, strata_set_id, country_id, ref_year_id, inventory_id,",
			"       cluster_name, plot_name, panel_name, stratum_name, strata_set_name,",
			"       country_name, ref_year_name, inventory_name",
			"FROM w_plots",
			"ORDER BY plot_id, panel_id;");

		# Main variable plot level local densities
		a$SqlTarget <- paste(
			"WITH w_target_data AS",
			"(",
				"SELECT",
					"t.plot                                         AS plot_id,",
					"t.value                                        AS ldsity,",
					"v.id                                           AS var_id,",
					"vt.id                                          AS var_type_id,",
					"vs.id                                          AS var_state_id,",
					"y.id                                           AS ref_year_id,",
					"i.id                                           AS inventory_id,",
					"coalesce(adc.id, 0)                            AS area_dom_cat_id,",
					"coalesce(ad.id, 0)                             AS area_dom_id,",
					"coalesce(spc.id, 0)                            AS subpop_cat_id,",
					"coalesce(sp.id, 0)                             AS subpop_id,",
					"v.label                                        AS var_name,",
					"vt.label                                       AS var_type_name,",
					"vs.label                                       AS var_state_name,",
					"y.reference_year_set                           AS ref_year_name,",
					"i.label                                        AS inventory_name,",
					"coalesce(adc.label, 'all')                     AS area_dom_cat_name,",
					"coalesce(ad.label, 'all')                      AS area_dom_name,",
					"coalesce(spc.label, 'all')                     AS subpop_cat_name,",
					"coalesce(sp.label, 'all')                      AS subpop_name",
				"FROM %schema%.t_target_data                   	      AS t",
				"LEFT JOIN %schema%.c_target_variable                 AS v   ON (v.id = t.target_variable)",
				"LEFT JOIN %schema%.c_variable_type                   AS vt  ON (vt.id = v.variable_type)",
				"LEFT JOIN %schema%.c_state_or_change                 AS vs  ON (vs.id = v.state_or_change)",
				"LEFT JOIN %schema%.t_reference_year_set              AS y   ON (y.id = t.reference_year_set)",
				"LEFT JOIN %schema%.t_inventory_campaign              AS i   ON (i.id = y.inventory_campaign)",
				"LEFT JOIN %schema%.c_area_domain_category            AS adc ON (adc.id = t.area_domain_category)",
				"LEFT JOIN %schema%.c_area_domain                     AS ad  ON (ad.id = adc.domain)",
				"LEFT JOIN %schema%.c_sub_population_category         AS spc ON (spc.id = t.sub_population_category)",
				"LEFT JOIN %schema%.c_sub_population                  AS sp  ON (sp.id = spc.sub_population)",
			")",
			"SELECT plot_id, ldsity, var_id, var_type_id, var_state_id, ref_year_id, inventory_id,",
			"       area_dom_cat_id, area_dom_id, subpop_cat_id, subpop_id,",
			"       var_name, var_type_name, var_state_name, ref_year_name, inventory_name,",
			"       area_dom_cat_name, area_dom_name, subpop_cat_name, subpop_name",
			"FROM w_target_data",
			"ORDER BY plot_id;");

		# Auxiliary variables plot level local densities
		a$SqlAux <- paste(
			"WITH w_auxiliary_data AS",
			"(",
				"SELECT",
					"x.plot                                              AS plot_id,",
					"x.value                                             AS ldsity,",
					"w.id                                                AS var_id,",
					"xc.id                                               AS aux_cat_id,",
					"xv.id                                               AS aux_id,",
					"xc.label                                            AS aux_cat_name,",
					"xv.label                                            AS aux_name",
				"FROM %schema%.t_auxiliary_data                            AS x",
				"LEFT JOIN %schema%.c_auxiliary_variable_category          AS xc   ON (xc.id = x.auxiliary_variable_category)",
				"LEFT JOIN %schema%.c_auxiliary_variable                   AS xv   ON (xv.id = xc.auxiliary_variable)",
				"LEFT JOIN %schema%.t_variable                             AS w    ON (xc.id = w.auxiliary_variable_category)",
			")",
			"SELECT plot_id, ldsity, var_id, aux_cat_id, aux_id, aux_cat_name, aux_name",
			"FROM w_auxiliary_data",
			"ORDER BY plot_id, var_id;");

		# Inventory plots to estimation cell mapping
		a$SqlCell <- paste(
			"WITH w_cell AS",
			"(",
				"SELECT DISTINCT",
					"pd.plot                                    AS plot_id,",
					"d.id                                       AS cell_id,",
					"b.id                                       AS collection_id,",
					"d.label                                    AS cell_name,",
					"b.label                                    AS collection_name",
				"FROM %schema%.cm_plot2cell_mapping               AS pd",
				"LEFT JOIN %schema%.c_estimation_cell             AS d ON (d.id = pd.estimation_cell)",
				"LEFT JOIN %schema%.c_estimation_cell_collection  AS b ON (b.id = d.estimation_cell_collection)",
			")",
			"SELECT plot_id, cell_id, collection_id, cell_name, collection_name",
			"FROM w_cell",
			"ORDER BY plot_id, cell_id;");

		# Inventory plots to parametrization area mapping
		a$SqlParam <- paste(
			"WITH w_param_area AS",
			"(",
				"SELECT DISTINCT",
					"pq.plot                                AS plot_id,",
					"q.gid                                  AS param_id,",
					"q.param_area_code                      AS param_name,",
					"qt.label                               AS param_type",
				"FROM %schema%.cm_plot2param_area_mapping     AS pq",
				"LEFT JOIN %schema%.f_a_param_area            AS q  ON (q.gid = pq.param_area)",
				"LEFT JOIN %schema%.c_param_area_type         AS qt ON (qt.id = q.param_area_type)",
			")",
			"SELECT plot_id, param_id, param_name, param_type",
			"FROM w_param_area",
			"ORDER BY plot_id, param_id;");

		# Auxiliary variables list with its known totals
		a$SqlModel <- paste(
			"WITH w_model AS",
			"(",
				"SELECT",
					"m.id                                           AS model_id,",
					"w.id                                           AS var_id,",
					"xc.id                                          AS aux_cat_id,",
					"d.id                                           AS cell_id,",
					"xt.aux_total                                   AS total,",
					"m.description                                  AS model_name,",
					"xc.label                                       AS aux_cat_name,",
					"d.label                                        AS cell_name",
				"FROM %schema%.t_model                                AS m",
				"LEFT JOIN %schema%.t_model_variables                 AS mv ON (m.id  = mv.model)",
				"LEFT JOIN %schema%.t_variable                        AS w  ON (w.id  = mv.variable)",
				"LEFT JOIN %schema%.c_auxiliary_variable_category     AS xc ON (xc.id = w.auxiliary_variable_category)",
				"LEFT JOIN %schema%.t_aux_total                       AS xt ON (xc.id = xt.auxiliary_variable_category)",
				"LEFT JOIN %schema%.c_estimation_cell                 AS d  ON (d.id  = xt.estimation_cell)",
			")",
			"SELECT model_id, var_id, aux_cat_id, cell_id, total, model_name, aux_cat_name, cell_name",
			"FROM w_model",
			"ORDER BY model_id, var_id, aux_cat_id, cell_id;");

		# Panel list from configuration
		a$SqlPanel <- paste(
			"WITH w_panels AS",
			"(",
				"SELECT",
					"ec.id                                       AS est_id,",
					"s.id                                        AS stratum_id,",
					"l.id                                        AS panel_id,",
					"pt.reference_year_set                       AS ref_year_id",
				"FROM %schema%.t_estimate_conf                     AS ec",
				"LEFT JOIN %schema%.t_total_estimate_conf          AS tc  ON (tc.id = ec.total_estimate_conf)",
				"LEFT JOIN %schema%.t_total_estimate_data          AS ed  ON (tc.id = ed.total_estimate_conf)",
				"LEFT JOIN %schema%.t_panel2total_2ndph_est_data   AS pt  ON (ed.id = pt.total_estimate_data)",
				"LEFT JOIN %schema%.t_panel                        AS l   ON (l.id = pt.panel)",
				"LEFT JOIN %schema%.t_stratum                      AS s   ON (s.id = l.stratum)",
			")",
			"SELECT est_id, stratum_id, panel_id, ref_year_id",
			"FROM w_panels",
			"WHERE (panel_id IS NOT NULL) AND (ref_year_id IS NOT NULL)",
			"ORDER BY est_id, panel_id, ref_year_id;");

		# Estimates configuration
		a$SqlConf <- paste(
			"WITH w_config AS",
			"(",
				"SELECT",
					"ec.id                                       AS est_id,",
					"tc.id						   AS total_id,",
					"et.id                                       AS type_id,",
					"pe.id                                       AS phase_id,",
					"d.id                                        AS cell_id,",
					"b.id							   AS collection_id,",
					"v.id                                        AS var_id,",
					"coalesce(w.area_domain_category, 0)         AS area_dom_cat_id,",
					"coalesce(w.sub_population_category, 0)      AS subpop_cat_id,",
					"coalesce(ax.model, 0)                       AS model_id,",
					"coalesce(ax.param_area, 0)                  AS param_id,",
					"coalesce(ec.denominator, 0)                 AS denom_id,",
					"CASE WHEN (ax.sigma IS NULL)                    THEN 0",
					"     WHEN (ax.sigma IS NOT DISTINCT FROM TRUE)  THEN 1",
					"     WHEN (ax.sigma IS NOT DISTINCT FROM FALSE) THEN 0",
					"	ELSE 0 END                             AS sigma,",
					"tc.total_estimate_conf                      AS est_name,",
					"et.label                                    AS type_name,",
					"pe.label                                    AS phase_name,",
					"d.label                                     AS cell_name,",
					"b.label                                     AS collection_name,",
					"v.label                                     AS var_name,",
					"coalesce(adc.label, 'all')                  AS area_dom_cat_name,",
					"coalesce(spc.label, 'all')                  AS subpop_cat_name,",
					"m.description                               AS model_name,",
					"q.param_area_code                           AS param_name",
				"FROM %schema%.t_estimate_conf                     AS ec",
				"LEFT JOIN %schema%.c_estimate_type                AS et  ON (et.id = ec.estimate_type)",
				"LEFT JOIN %schema%.t_total_estimate_conf          AS tc  ON (tc.id = ec.total_estimate_conf)",
				"LEFT JOIN %schema%.c_phase_estimate_type          AS pe  ON (pe.id = tc.phase_estimate_type)",
				"LEFT JOIN %schema%.t_total_estimate_data          AS ed  ON (tc.id = ed.total_estimate_conf)",
				"LEFT JOIN %schema%.t_variable                     AS w   ON (w.id  = ed.variable)",
				"LEFT JOIN %schema%.c_estimation_cell              AS d   ON (d.id  = tc.estimation_cell)",
				"LEFT JOIN %schema%.c_estimation_cell_collection   AS b   ON (b.id  = d.estimation_cell_collection)",
				"LEFT JOIN %schema%.c_target_variable              AS v   ON (v.id  = w.target_variable)",
				"LEFT JOIN %schema%.c_area_domain_category         AS adc ON (adc.id = w.area_domain_category)",
				"LEFT JOIN %schema%.c_sub_population_category      AS spc ON (spc.id = w.sub_population_category)",
				"LEFT JOIN %schema%.t_aux_conf                     AS ax  ON (ax.id = ed.aux_conf)",
				"LEFT JOIN %schema%.t_model                        AS m   ON (m.id = ax.model)",
				"LEFT JOIN %schema%.f_a_param_area                 AS q   ON (q.gid = ax.param_area)",
			")",
			"SELECT est_id, total_id, type_id, phase_id, cell_id, collection_id, var_id, area_dom_cat_id, subpop_cat_id,",
			"       model_id, param_id, denom_id, sigma,",
			"       est_name, type_name, phase_name, cell_name, collection_name, var_name, area_dom_cat_name, subpop_cat_name,",
			"       model_name, param_name",
			"FROM w_config",
			"WHERE (phase_id = 1) OR ((phase_id = 2) AND (model_id != 0) AND (param_id != 0))",
			"ORDER BY est_id;");

		##############################################################################################
		# Loading data from database

		require(RPostgreSQL);

		drv <- dbDriver("PostgreSQL");

		# This code gets connection string parameters from user (if they did not obtain in function parameters)
		host 		<- ifelse(is.na(host),     readline(prompt = "Enter database server IP: "),       host);
		port 		<- ifelse(is.na(port),     readline(prompt = "Enter database server TPC port: "), port);
		dbname 	<- ifelse(is.na(dbname),   readline(prompt = "Enter database name: "),            dbname);
		schema	<- ifelse(is.na(schema),   readline(prompt = "Enter schema name: "),              schema);
		user 		<- ifelse(is.na(user),     readline(prompt = "Enter user name: "),                user);
		password 	<- ifelse(is.na(password), readline(prompt = "Enter user password: "),            password);

		con <- dbConnect(drv=drv, dbname=dbname, host=host, port=port, user=user, password=password);

		# Schema name replacement in sql statements
		a$SqlPlots		<- gsub("%schema%", schema, a$SqlPlots);
		a$SqlTarget 	<- gsub("%schema%", schema, a$SqlTarget);
		a$SqlAux		<- gsub("%schema%", schema, a$SqlAux);
		a$SqlCell         <- gsub("%schema%", schema, a$SqlCell);
		a$SqlParam		<- gsub("%schema%", schema, a$SqlParam);
		a$SqlModel		<- gsub("%schema%", schema, a$SqlModel);
		a$SqlPanel 		<- gsub("%schema%", schema, a$SqlPanel);
		a$SqlConf		<- gsub("%schema%", schema, a$SqlConf);

		# This code loads data from database
		a$Plots     	<- dbGetQuery(con, a$SqlPlots);
		a$Target    	<- dbGetQuery(con, a$SqlTarget);
		a$Aux       	<- dbGetQuery(con, a$SqlAux);
		a$Cell            <- dbGetQuery(con, a$SqlCell);
		a$Param     	<- dbGetQuery(con, a$SqlParam);
		a$Model     	<- dbGetQuery(con, a$SqlModel);
		panel    		<- dbGetQuery(con, a$SqlPanel);
		conf     	     	<- dbGetQuery(con, a$SqlConf);

		# This code disconnects database server
		dbDisconnect(con);
		dbUnloadDriver(drv);

		# head (a$Plots,  n=20);
		# head (a$Target, n=20);
		# head (a$Aux,    n=20);
		# head (a$Model,  n=20);
		# head (a$Param,  n=20);
		# head (panel,    n=20);
		# head (conf,     n=20);

		##############################################################################################
		# Data.frame PANELS CONFIGURATION

		# This code checks data of panels configuration (not null constraints)
		if ( any(is.na(panel$est_id)) )   		{ warning("Estimate identifier in panels configuration may not be NULL!"); }
		if ( any(is.na(panel$stratum_id)) )   	{ warning("Stratum identifier in panels configuration may not be NULL!"); }
		if ( any(is.na(panel$panel_id)) )   	{ warning("Panel identifier in panels configuration may not be NULL!"); }
		if ( any(is.na(panel$ref_year_id)) )   	{ warning("Reference year set identifier in panels configuration may not be NULL!"); }

		a$Panel <- data.frame(panel, row.names = NULL);

		# head(a$Panel);

		##############################################################################################
		# Data.frame ESTIMATES CONFIGURATION

		# This code checks data of estimates configuration (not null constraints)
		if ( any(is.na(conf$est_id)) )   		{ warning("Estimate identifier in estimates configurations may not be NULL!"); }
		if ( any(is.na(conf$total_id)) ) 		{ warning("Total estimate identifier in estimates configurations may not be NULL!"); }
		if ( any(is.na(conf$type_id)) )  		{ warning("Estimate type identifier(total|ratio) in estimates configurations may not be NULL!"); }
		if ( any(is.na(conf$phase_id)) ) 		{ warning("Estimate phase identifier (1p|2p_reg|2p) in estimates confiturations may not be NULL!"); }
		if ( any(is.na(conf$cell_id)) )  		{ warning("Estimation cell identifier in estimates configurations may not be NULL!"); }
		if ( any(is.na(conf$collection_id)) )  	{ warning("Estimation cell collection identifier in estimates configurations may not be NULL!"); }
		if ( any(is.na(conf$var_id)) ) 		{ warning("Main variable identifier in estimates configurations may not be NULL!"); }
		if ( any(is.na(conf$area_dom_cat_id)) ) 	{ warning("Area domain category identifier in estimates configurations may not be NULL!"); }
		if ( any(is.na(conf$subpop_cat_id)) ) 	{ warning("Subpopulation category identifier in estimates configurations may not be NULL!"); }
		if ( any(is.na(conf$model_id)) ) 		{ warning("Model identifier in estimates configurations may not be NULL!"); }
		if ( any(is.na(conf$param_id)) ) 		{ warning("Parametrization area identifier in estimates configurations may not be NULL!"); }
		if ( any(is.na(conf$denom_id)) ) 		{ warning("Denominator identifier in estimates configurations may not be NULL!"); }
		if ( any(is.na(conf$sigma)) ) 		{ warning("Sigma value in estimates configurations may not be NULL!"); }
		if ( any(is.na(conf$est_name)) ) 		{ warning("Estimate name in estimates configurations may not be NULL!"); }
		if ( any(is.na(conf$type_name)) ) 		{ warning("Estimate type name (total|ratio) in estimates configurations may not be NULL!"); }
		if ( any(is.na(conf$phase_name)) ) 		{ warning("Estimate phase name (1p|2p_reg|2p) in estimates configurations may not be NULL!"); }
		if ( any(is.na(conf$cell_name)) ) 		{ warning("Estimation cell name in estimates configurations may not be NULL!"); }
		if ( any(is.na(conf$collection_name)) )	{ warning("Estimation cell collection name in estimates configurations may not be NULL!"); }
		if ( any(is.na(conf$var_name)) )		{ warning("Main variable name in estimates configurations may not be NULL!"); }
		if ( any(is.na(conf$area_dom_cat_name)) )	{ warning("Area domain category name in estimates configurations may not be NULL!"); }
		if ( any(is.na(conf$subpop_cat_name)) )	{ warning("Subpopulation category name in estimates configurations may not be NULL!"); }

		# This code checks unique constraint of primary key (est_id - estimate identifier) in estimates configuration data.frame (est_id):
		if ( length(conf$est_id) != length(unique(conf$est_id)) ) {
			warning("Estimate identifier have to be unique in estimates configuration data.frame!");
		}

		# This code checks unique constraint of total estimate identifier inside total estimates configurations subset
		if ( length(conf[conf$type_id == 1,]$total_id) != length(unique(conf[conf$type_id == 1,]$total_id)) ) {
			warning("Total estimate identifier in estimates configurations have to be unique inside total estimates configurations subset!");
		}

		# This code converts sigma value (0,1) into boolean (FALSE, TRUE)
		conf$sigma = ifelse(conf$sigma == 1, TRUE, FALSE);

		a$Conf <- data.frame(conf, row.names = NULL);

		# head(a$Conf);

		##############################################################################################

		return (a);

		# Function returns list of data.frames:
		# Plots  - Inventory plots data.frame
		# Target - Main variable plot level local densities data.frame
		# Aux    - Auxiliary variables plot level local densities data.frame
		# Cell   - Inventory plots to estimation cell mapping data.frame
		# Param  - Inventory plots to parametrization area mapping data.frame
		# Model  - Auxiliary variables list with its known totals data.frame
		# Panel  - Panels configuration data.frame
		# Conf   - Estimates configuration data.frame
	}

#	Examples:

#	NFiestaData   <- fnLoadData(host = "127.0.0.1", port = "5434", dbname = "contrib_regression", schema = "nfiesta_test", user = "vagrant", password = "vagrant");
#	NFiestaData   <- fnLoadData();


	####################################################################################################
	# [0] 	Function fnSelectData - Data selection for estimate computation

	fnSelectData <- function(data, estimate)
	{
		#	Function parameters:
		# 	data        <- NFiestaData;		# Input data (list of data.frames obtained by function fnLoadData)
		#	estimate	<- 20;			# Estimate identifier

		#	rm (data, estimate);
		# 	rm (a, id);

		########################################################################################
		# Return type - initialization

		a	       			<- list();
		a$Plots	 			<- NA;
			a$PlotList			<- NA;
			a$PlotIdentifierList 	<- NA;
			a$ClusterList		<- NA;
			a$ClusterIdentifierList <- NA;
			a$CellList			<- NA;
		a$Target	 			<- NA;
			a$TargetPlotList  	<- NA;
		a$Aux		 			<- NA;
		a$Cell	 			<- NA;
		a$Param	 			<- NA;
		a$Model				<- NA;
		a$Panel	 			<- NA;
			a$PanelPlots		<- list();
			a$PanelClusters   	<- list();
		a$Conf	 			<- NA;
			a$EstimateId		<- NA;
			a$VariableId   		<- NA;
			a$AreaDomainId 		<- NA;
			a$SubPopulationId		<- NA;
			a$CellId			<- NA;
			a$CollectionId 		<- NA;
			a$ParamId			<- NA;
			a$ModelId			<- NA;

		##############################################################################################
		# ESTIMATES CONFIGURATION and PANELS CONFIGURATION data.frames

		a$EstimateId <- estimate;

		# This code selects estimate configuration for estimate identifier
		a$Conf       <- data$Conf [data$Conf$est_id  == a$EstimateId,];
		a$Conf	 <- data.frame(a$Conf, row.names = NULL);

		# This code selects panels and reference year set for estimate identifier
		a$Panel      <- data$Panel[data$Panel$est_id == a$EstimateId,];
		a$Panel$id	 <- 1:nrow(a$Panel);
		a$Panel	 <- a$Panel[,c("id", "est_id", "stratum_id", "panel_id", "ref_year_id")];
		a$Panel	 <- data.frame(a$Panel, row.names = NULL);

		# This code checks unique constraint of composite identifier (panel identifier + reference year set identifier)
		if ( nrow(a$Panel) != length(unique(paste(a$Panel$panel_id, a$Panel$ref_year_id, sep = '|'))) ) {
			warning(paste("Combination of panel identifier and reference year set identifier have to be unique for given estimate identifier!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# This code checks that just one and only one estimate configuration exists for estimate identifier
		if ( nrow(a$Conf) < 1 ) {
			stop (paste("There is no estimate configuration for given estimate identifier!",
					"(est_id = ", a$EstimateId, ")", sep = ""));
		}
		if ( nrow(a$Conf) > 1 ) {
			stop (paste("There are more estimate configurations than one for given estimate identifier!",
					"(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# This code checks that one or more panels exists for estimate identifier
		if ( nrow(a$Panel) < 1 ) {
			stop (paste("There are no panels for given estimate identifier!",
				     "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		a$VariableId      <- a$Conf$var_id[1];
		a$AreaDomainId    <- a$Conf$area_dom_cat_id[1];
		a$SubPopulationId <- a$Conf$subpop_cat_id[1];
		a$CellId		<- a$Conf$cell_id[1];
		a$CollectionId    <- a$Conf$collection_id[1];
		a$ParamId		<- a$Conf$param_id[1];
		a$ModelId	    	<- a$Conf$model_id[1];

		# head(a$Conf);
		# head(a$Panel);
		# nrow(a$Conf);
		# nrow(a$Panel);

		##############################################################################################
		# INVENTORY PLOTS data.frame

		# This code checks not null constraint on panel identifier
		if ( any(is.na(data$Plots$panel_id)) ) {
			stop (paste("Panel identifier in inventory plots data.frame may not be NULL!",
				      "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# This code checks not null constraint on reference year set identifier
		if ( any(is.na(data$Plots$ref_year_id)) ) {
			stop (paste("Reference year set identifier in inventory plots data.frame may not be NULL!",
				      "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# This code selects inventory plots for each panel and reference year set in estimate configuration
		a$Plots <- data$Plots[FALSE,];
		for (id in a$Panel$id) {
			a$PanelPlots[[paste("Panel", id, sep="")]] <- sort(unique(data$Plots[
								(data$Plots$panel_id      == a$Panel[id,]$panel_id)    &
								(data$Plots$ref_year_id   == a$Panel[id,]$ref_year_id),]$plot_id));
			a$PanelClusters[[paste("Panel", id, sep="")]] <- sort(unique(data$Plots[
								(data$Plots$panel_id      == a$Panel[id,]$panel_id)    &
								(data$Plots$ref_year_id   == a$Panel[id,]$ref_year_id),]$cluster_id));
			a$Plots <- rbind( a$Plots,
						data$Plots[ (data$Plots$panel_id      == a$Panel[id,]$panel_id)     &
								(data$Plots$ref_year_id   == a$Panel[id,]$ref_year_id),] );
		}

		# Original plot and cluster indentifier is unique within one panel, but one plot or cluster can be part of more panels.
		# Estimate computation can be done from more panels than one,
		# therefore original plot and cluster identifier is no longer unique for one estimate.

		# This code adds unique cluster identifier as composition of original cluster identifier and panel identifier
		a$Plots$cluster_cid <- as.character(paste(a$Plots$cluster_id, a$Plots$panel_id, sep = "|"));

		# This code adds unique plot identifier as composition of original plot identifier and panel identifier
		a$Plots$plot_cid <- as.character(paste(a$Plots$plot_id, a$Plots$panel_id, sep = "|"));

		# This code selects inventory plots data.frame columns
		a$Plots <- a$Plots[,c("plot_id", "plot_cid", "cluster_id", "cluster_cid", "panel_id", "stratum_id",
					    "chi", "k", "lambda", "cluster_name", "plot_name")];

		# Lists of plot and cluster identifiers
		a$PlotList    		<- sort(unique(a$Plots[!is.na(a$Plots$plot_id),]$plot_id));
		a$PlotIdentifierList	<- sort(unique(paste(a$Plots[!is.na(a$Plots$plot_id)&!is.na(a$Plots$panel_id),]$plot_cid)));
		a$ClusterList 		<- sort(unique(a$Plots[!is.na(a$Plots$cluster_id),]$cluster_id));
		a$ClusterIdentifierList	<- sort(unique(paste(a$Plots[!is.na(a$Plots$cluster_id)&!is.na(a$Plots$panel_id),]$cluster_cid)));

		# This code checks data of inventory plots data.frame (not null constraints)
		if ( any(is.na(a$Plots$plot_id)) ) {
			warning(paste("Inventory plot identifier in inventory plots data.frame may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}
		if ( any(is.na(a$Plots$plot_cid)) ) {
			warning(paste("Composite inventory plot identifier in inventory plots data.frame may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}
		if ( any(is.na(a$Plots$cluster_id)) ) {
			warning(paste("Cluster identifier in inventory plots data.frame may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}
		if ( any(is.na(a$Plots$cluster_cid)) ) {
			warning(paste("Composite cluster identifier in inventory plots data.frame may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}
		if ( any(is.na(a$Plots$panel_id)) ) {
			warning(paste("Panel identifier in inventory plots data.frame may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}
		if ( any(is.na(a$Plots$stratum_id)) ) {
			warning(paste("Stratum identifier in inventory plots data.frame may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}
		if ( any(is.na(a$Plots$chi)) ) {
			warning(paste("Plot level relative weight in inventory plots data.frame may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}
		if ( any(is.na(a$Plots$k)) ) {
			warning(paste("Number of inventory plots in cluster in inventory plots data.frame may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}
		if ( any(is.na(a$Plots$lambda)) ) {
			warning(paste("Total area of the sampling frame in inventory plots data.frame may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}
		if ( any(is.na(a$Plots$cluster_name)) ) {
			warning(paste("Cluster name in inventory plots data.frame may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}
		if ( any(is.na(a$Plots$plot_name)) ) {
			warning(paste("Inventory plot name in inventory plots data.frame may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# Composite inventory plot identifier (primary key of inventory plots data.frame)
		# This code checks unique constraint of composite inventory plot identifier (inventory plot identifier + panel identifier)
		if ( nrow(a$Plots) != length(a$PlotIdentifierList) ) {
			warning(paste("Composite inventory plot identifier in inventory plots data.frame have to be unique!",
					 "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# This code checks unique constraint of total area of the sampling frame inside stratum
		if ( length(unique(a$Plots$stratum_id)) != length(unique(paste(a$Plots$stratum_id, a$Plots$lambda, sep = "|"))) ) {
			warning(paste("Total area of the sampling frame in inventory plots data.frame have to be unique inside stratum!",
					 "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# This code checks unique constraint of number of inventory plots in cluster inside stratum
		if ( length(unique(a$Plots$stratum_id)) != length(unique(paste(a$Plots$stratum_id, a$Plots$k, sep = "|"))) ) {
			warning(paste("Number of inventory plots in cluster in inventory plots data.frame have to be unique inside stratum!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		a$Plots  <- data.frame(a$Plots, row.names = NULL);

		# head(a$Plots);
		# nrow(a$Plots);

		##############################################################################################
		# MAIN VARIABLE PLOT LEVEL LOCAL DENSITIES data.frame

		# This code checks not null constraint on inventory plot identifier
		if ( any(is.na(data$Target$plot_id)) ) {
			stop (paste("Inventory plot identifier in main variable local densities data.frame may not be NULL!",
					"(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# This code checks not null constraint on reference year set identifier
		if ( any(is.na(data$Target$ref_year_id)) ) {
			stop (paste("Reference year set identifier in main variable local densities data.frame may not be NULL!",
					"(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# This code checks not null constraint on main variable identifier
		if ( any(is.na(data$Target$var_id)) ) {
			stop (paste("Main variable identifier in main variable local densities data.frame may not be NULL!",
					"(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# This code checks not null constraint on area domain category identifier
		if ( any(is.na(data$Target$area_dom_cat_id)) )  {
			stop (paste("Area domain category identifier in main variable local densities data.frame may not be NULL!",
					"(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# This code checks not null constraint on subpopulation category identifier
		if ( any(is.na(data$Target$subpop_cat_id)) ) {
			stop (paste("Subpopulation category identifier in main variable local densities data.frame may not be NULL!",
					"(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# This code selects inventory plots and its main variable plot level local densities for each panel and reference year set in estimate configuration
		a$Target <- data$Target[FALSE,];
		for (id in a$Panel$id) {
			a$Target <- rbind(a$Target, data$Target[(data$Target$plot_id     	   %in% a$PanelPlots[[paste("Panel", id, sep="")]]) &
								          (data$Target$ref_year_id      ==  a$Panel$ref_year_id[id])        		    &
								          (data$Target$var_id           ==  a$VariableId )    				    &
									    (data$Target$area_dom_cat_id  ==  a$AreaDomainId  ) 				    &
									    (data$Target$subpop_cat_id    ==  a$SubPopulationId ) ,]);
		}

		# This code selects main variable local densities data.frame columns
		a$Target <- a$Target[,c("plot_id", "ldsity")];

		# When sets of inventory plots in panels are not disjoint,
		# there is overlap between panels and one inventory plot comes from more panels,
		# then the main variable local density value for the inventory plot is not unique in data.frame.
		# This code removes duplicities of main variable local densities from data.frame.
		a$Target <- unique(a$Target);

		# This code checks data of main variable local densities data.frame (not null constraints)
		if ( any(is.na(a$Target$plot_id)) ) {
			warning(paste("Inventory plot identifier in main variable local densities data.frame may not be NULL!",
					 "(est_id = ", a$EstimateId, ")", sep = ""));
		}
		if ( any(is.na(a$Target$ldsity)) ) {
			warning(paste("Main variable plot level local density in main variable local densities data.frame may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# List of plot identifiers in main variable local densities data.frame
		a$TargetPlotList <- sort(unique(a$Target[!is.na(a$Target$plot_id),]$plot_id));

		# Inventory plot identifier (primary key of main variable local densities data.frame)
		# Checks unique constraint of inventory plot identifier
		if ( nrow(a$Target) != length(a$TargetPlotList) ) {
			warning(paste("Inventory plot identifier in main variable local densities data.frame have to be unique!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# Checks accordance between inventory plots data.frame and main variable local densities data.frame
		# Just one and only one main variable local density value have to exists for each inventory plot in inventory plots data.frame
		if ( any(a$PlotList != a$TargetPlotList) ) {
			warning(paste("Some inventory plot(s) in inventory plots data.frame have none or more than one value of main variable local density",
						  "in main variable local density data.frame!",
					      "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		a$Target <- data.frame(a$Target, row.names = NULL);

		# head(a$Target);
		# nrow(a$Target);

		##############################################################################################
		# AUXILIARY VARIABLE PLOT LEVEL LOCAL DENSITIES data.frame

		# This code checks not null constraint on inventory plot identifier
		if ( any(is.na(data$Aux$plot_id)) ) {
			stop (paste("Inventory plot identifier in auxiliary variable local densities data.frame may not be NULL!",
					"(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# This code selects inventory plots and its auxiliary variable plot level local densities for each panel and reference year set in estimate configuration
		a$Aux <- data$Aux[FALSE,];
		for (id in a$Panel$id) {
			a$Aux <- rbind(a$Aux, data$Aux[(data$Aux$plot_id %in% a$PanelPlots[[paste("Panel", id, sep="")]]),]);
		}

		# This code selects auxiliary variable local densities data.frame columns
		a$Aux <- a$Aux[,c("plot_id", "var_id", "ldsity"),];

		# When sets of inventory plots in panels are not disjoint,
		# there is overlap between panels and one inventory plot comes from more panels,
		# then the auxiliary variable local density value for the inventory plot is not unique in data.frame.
		# This code removes duplicities of auxiliary variable local densities from data.frame.
		a$Aux <- unique(a$Aux);

		# This code checks data of auxiliary variable local densities data.frame (not null constraints)
		if ( any(is.na(a$Aux$var_id)) ) {
			warning(paste("Auxiliary variable identifier in auxiliary variable locald densities data.frame may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}
		if ( any(is.na(a$Aux$plot_id)) ) {
			warning(paste("Inventory plot identifier in auxiliary variable local densities data.frame may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}
		if ( any(is.na(a$Aux$ldsity)) ) {
			warning(paste("Auxiliary variable plot level local density in auxiliary variable local densities data.frame may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# Auxiliary variable identifier + inventory plot identifier(composite primary key of auxiliary variable local densities data.frame)
		# This code checks unique constraint on composite primary key
		if ( nrow(a$Aux) != length(unique(paste(a$Aux$var_id, a$Aux$plot_id, sep = "|"))) ) {
			warning(paste("Composite identifier (auxiliary variable identifier + inventory plot identifier)",
						  "in auxiliary variable local densities data.frame have to be unique!",
					      "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# This code checks accordance between inventory plots data.frame and auxiliary variable local densities data.frame
		# Just one and only one auxiliary variable local density value have to exists for each inventory plot in inventory plots data.frame and auxiliary variable
		# id <- sort(unique(a$Aux$var_id))[1];
		for (id in sort(unique(a$Aux$var_id))) {
			if ( !all(a$PlotList %in% unique(a$Aux[a$Aux$var_id == id,]$plot_id)) ) {
				warning(paste("Some auxiliary variable(s) and inventory plot(s) in inventory plots data.frame",
							  "have none or more than one value of auxiliary variable local density!",
						      "(est_id = ", a$EstimateId, ", var_id = ", id, ")", sep = ""));
			}
		}

		a$Aux  <- data.frame(a$Aux, row.names = NULL);

		# head(a$Aux);
		# nrow(a$Aux);

		##############################################################################################
		# INVENTORY PLOTS TO ESTIMATION CELL MAPPING data.frame

		# This code checks not null constraint on cell collection identifier
		if ( any(is.na(data$Cell$collection_id)) ) {
			stop (paste("Cell collection identifier in invetory plots to estimation cell mapping data.frame may not be NULL!",
					"(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# This code selects inventory plots in one cell collection defined in estimate configuration
		a$Cell <- data$Cell[(data$Cell$collection_id == a$CollectionId),];

		# This code selects inventory plots to estimation cell mapping data.frame columns
		a$Cell <- a$Cell[,c("plot_id", "cell_id")];

		# This code removes duplicities in inventory plots to estimation cell mapping data.frame
		a$Cell <- unique(a$Cell);

		# This code checks data of inventory plots to estimation cell mapping data.frame (not null constraints)
		if ( any(is.na(a$Cell$plot_id)) ) {
			warning(paste("Inventory plot identifier in inventory plots to estimation cell mapping data.frame may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}
		if ( any(is.na(a$Cell$cell_id)) ) {
			warning(paste("Estimation cell identifier in inventory plots to estimation cell mapping data.frame may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# Inventory plot identifier + estimation cell identifier (composite primary key of inventory plots to estimation cell mapping data.frame)
		# Checks unique constraint on composite primary key
		if ( nrow(a$Cell) != length(unique(paste(a$Cell$plot_id, a$Cell$cell_id, sep = "|"))) ) {
			warning(paste("Composite identifier (inventory plot identifier + estimation cell identifier)",
						  "in inventory plots to estimation cell mapping data.frame have to be unique!",
			              "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		a$Cell <- data.frame(a$Cell, row.names = NULL);

		# This code adds estimation cell identifier into inventory plots data.frame
		a$Plots <- merge(a$Plots, a$Cell, by = "plot_id", all.x = TRUE);

		# There may be some plots having no entry in plot to cell mapping table in database.
		# The estimation cell identifier of these plots is set to zero.
		a$Plots$cell_id <- ifelse(is.na(a$Plots$cell_id), 0, a$Plots$cell_id);

		# This code adds indicator value ID into inventory plot data.frame
		# Indicator value 0 codes that inventory plot is outside estimation cell given by estimate configuration
		# Indicator value 1 codes that inventory plot is inside  estimation cell given by estimate configuration
		a$Plots$ID <- ifelse(a$Plots$cell_id == a$CellId, 1, 0);

		# This code selects inventory plot data.frame columns
		a$Plots <- a$Plots[,c("plot_id", "plot_cid", "cluster_id", "cluster_cid", "panel_id", "stratum_id", "cell_id", "ID",
					    "chi", "k", "lambda", "cluster_name", "plot_name")];

		# List of estimation cells
		a$CellList <- sort(unique(a$Plots$cell_id));
		a$CellList <- a$CellList[a$CellList != 0];

		# head(a$Cell);
		# nrow(a$Cell);
		# a$CellList;
		# head(a$Plots);
		# nrow(a$Plots);

		##############################################################################################
		# INVENTORY PLOTS TO PARAMETRIZATION AREA MAPPING data.frame

		# This code checks not null constraint on parametrization area identifier
		if ( any(is.na(data$Param$param_id)) ) {
			stop (paste("Parametrization area identifier in inventory plots to parametrization area mapping may not be NULL!",
				      "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# This code selects plots in one parametrization area defined in estimate configuration
		a$Param <- data$Param[data$Param$param_id == a$ParamId,];

		# This code selects inventory plots to parametrization area mapping mapping data.frame columns
		a$Param <- a$Param[,c("plot_id", "param_id")];

		# This code removes duplicities in inventory plots to parametrization area mapping data.frame
		a$Param <- unique(a$Param);

		# This code checks data of inventory plots to paramerization area mapping data.frame (not null constraints)
		if ( any(is.na(a$Param$plot_id)) ) {
			warning(paste("Inventory plot identifier in inventory plots to parametrization area mapping may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}
		if ( any(is.na(a$Param$param_id)) ) {
			warning(paste("Parametrization area identifier in inventory plots to parametrization area mapping may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# Inventory plot identifier + parametrization area identifier (composite primary key of inventory plots to parametrization area mapping data.frame)
		# Checks unique constraint on composite primary key
		if ( nrow(a$Param) != length(unique(paste(a$Param$plot_id, a$Param$param_id, sep = "|"))) ) {
			warning(paste("Composite identifier (inventory plot identifier + parametrization area identifier)",
						  "in inventory plots to parametrization area mapping data.frame have to be unique!",
						  "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		a$Param  <- data.frame(a$Param, row.names = NULL);

		# This code adds parametrization area identifier into inventory plots data.frame
		a$Plots <- merge(a$Plots, a$Param, by = "plot_id", all.x = TRUE);

		# There may be some plots having no entry in plot to parametrization area mapping table in database.
		# The parametrization area identifier of these plots is set to zero.
		a$Plots$param_id <- ifelse(is.na(a$Plots$param_id), 0, a$Plots$param_id);

		# This code adds indicator value IP into inventory plot data.frame
		# Indicator value 0 codes that inventory plot is outside parametrization area given by estimate configuration
		# Indicator value 1 codes that inventory plot is inside  parametrization area given by estimate configuration
		if (a$ParamId != 0) {
			a$Plots$IP <- ifelse(a$Plots$param_id == a$ParamId, 1, 0);
		}
		else {
			a$Plots$IP <- 0;
		}

		# This code selects inventory plot data.frame columns
		a$Plots <- a$Plots[,c("plot_id", "plot_cid", "cluster_id", "cluster_cid", "panel_id", "stratum_id", "param_id", "cell_id", "IP", "ID",
					    "chi", "k", "lambda", "cluster_name", "plot_name")];

		# head(a$Param);
		# nrow(a$Param);
		# head(a$Plots);
		# nrow(a$Plots);

		##############################################################################################
		# AUXILIARY VARIABLES LIST WITH ITS KNOWN TOTALS (MODEL VALUES) data.frame

		# This code checks not null constraint on model identifier
		if ( any(is.na(data$Model$model_id)) ) {
			stop (paste("Model identifier in model data.frame may not be NULL!",
				      "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# This code selects model values in estimation cells for model identifier defined in estimate configuration
		a$Model <- data$Model[(data$Model$model_id == a$ModelId),];

		# This code selects model data.frame columns
		a$Model <- a$Model[,c("model_id", "var_id", "cell_id", "total")];

		# This code checks data of model data.frame (not null constraints)
		if ( any(is.na(a$Model$model_id)) ) {
			warning(paste("Model identifier in model data.frame may not be NULL!",
					 "(est_id = ", a$EstimateId, ")", sep = ""));
		}
		if ( any(is.na(a$Model$var_id)) ) {
			warning(paste("Auxiliary variable identifier in model data.frame may not be NULL!",
				        "(est_id = ", a$EstimateId, ")", sep = ""));
		}
		if ( any(is.na(a$Model$cell_id)) ) {
			warning(paste("Estimation cell identifier in model data.frame may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}
		if ( any(is.na(a$Model$total)) ) {
			warning(paste("None model value for estimation cell in model data.frame may not be NULL!",
					  "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# Inventory model identifier + auxiliary variable identifier + estimate cell identifier (composite primary key of model data.frame)
		# Checks unique constraint on composite primary key
		if ( nrow(a$Model) != length(unique(paste(a$Model$model_id, a$Model$var_id, a$Model$cell_id, sep = "|"))) ) {
				warning(paste("Composite identifier (model identifier + auxiliary variable identifier + estimate cell identifier)",
						  "in model data.frame have to be unique!",
						  "(est_id = ", a$EstimateId, ")", sep = ""));
		}

		# This code checks accordance between model data.frame and estimation cells list from inventory plots data.frame
		# Just one and only one model value have to exists for each auxiliary variable and estimation cell in estimation cells list
		# id <- sort(unique(a$Model$var_id))[1];
		for ( id in sort(unique(a$Model$var_id)) ) {
			if ( !all(a$CellList %in% unique(a$Model[a$Model$var_id == id,]$cell_id)) ) {
					warning(paste("Some auxiliary variable(s) and estimation cell(s) in model data.frame",
								  "have none or more than one value of known total (model value).",
					"(est_id = ", a$EstimateId, ", var_id = ", id, ")", sep = ""));
			}
		}

		a$Model <- data.frame(a$Model, row.names = NULL);

		# head(a$Model);

		##############################################################################################
		return(a);

		# Function returns list of data.frames:
		# Plots  - Inventory plots data.frame
		# Target - Main variable plot level local densities data.frame
		# Aux    - Auxiliary variables plot level local densities data.frame
		# Cell   - Inventory plots to estimation cell mapping data.frame
		# Param  - Inventory plots to parametrization area mapping data.frame
		# Model  - Auxiliary variables list with its known totals data.frame
		# Panel  - Panels configuration data.frame
		# Conf   - Estimates configuration data.frame
	}

# 	Examples:

#	ForestAreaData  <- fnSelectData(data = NFiestaData, estimate = 3);
#	GDomainAreaData <- fnSelectData(data = NFiestaData, estimate = 4);


	####################################################################################################
	# [27] [yt(x)]	Cluster level local densities in intersection of the estimation cell and the stratum

	fnClusterLocalDensity <- function(data, stratum = NA, aux = NA)
	{
		#	Function parameters:
		#	data    <- fnSelectData(data = NFiestaData, estimate = 1);	# Input data (list of data.frames obtained for estimate identifier by function fnSelectData)
		#	stratum <- 2;								# Stratum identifier, default NA value determines cluster level local densities computation for whole estimation cell (without intersection with strata)
		#	aux     <- NA;								# Auxiliary variable identifier, default NA value codes main variable

		#	rm (data, stratum, aux);
		# 	rm (agg, plots, result, vals);

		# Main variable plot level local densities
		if ( is.na(aux) ) {
			vals <- data$Target; }
		# Auxiliary variable plot level local densities
		else {
			vals <- data$Aux[data$Aux$var_id == aux,];
			vals <- vals[,c("plot_id", "ldsity")];
		}

		# This codes merges inventory plot list with its plot level local densities (by plot identifier)
		plots <- data$Plots;
		plots <- merge(plots, vals, by = "plot_id", all.x = TRUE);
		if ( any(is.na(plots$ldsity)) ) { warning ("There are some plot level local densities missing for some plots!"); }

		# This code calculates cluster level local densities for estimation cell and stratum intersection
		if ( !is.na(stratum) ) {
			plots$IS <- ifelse(plots$stratum_id == stratum, 1, 0);
			# Inventory plots aggregation by composite cluster identifier
			agg <- by(plots, plots$cluster_cid,
				FUN = function(df) { return( c(
					cluster_cid = (df$cluster_cid[1]),
					# [Equation number 27]
					yt      = (sum(df$IS * df$ID * df$ldsity)/df$k[1]),
					inside  = (sum(df$IS * df$ID) > 0),
					cell_id = paste(df$cell_id, collapse = "|"),
					plot_id = paste(df$plot_id, collapse = "|")
				));});
		}
		# This code calculates cluster level local densities for whole estimation cell
		else {
			# Inventory plots aggregation by composite cluster identifier
			agg <- by( plots, plots$cluster_cid, FUN = function(df) { return( c(
				cluster_cid = (df$cluster_cid[1]),
				# [Equation number 28]
				yt      = (sum(df$ID * df$ldsity)/df$k[1]),
				inside  = (sum(df$ID) > 0),
				cell_id = paste(df$cell_id, collapse = "|"),
				plot_id = paste(df$plot_id, collapse = "|")
				));});
		}

		# This code converts list returned by aggregation function "by" into data.frame
		result <- as.data.frame(do.call(rbind, agg));
		result <- data.frame(
				cluster_cid = as.character(result$cluster_cid),
				yt          = as.numeric(as.character(result$yt)),
				inside	= as.logical(as.character(result$inside)),
				cell_id     = as.character(result$cell_id),
				plot_id	= as.character(result$plot_id));

		return(result);

		# Function returns cluster level local densities as data.frame with columns:
		# cluster_cid	Composite cluster identifier (cluster identifier + panel identifier)
		# yt			Cluster level local density
		# inside		Boolean - cluster is inside estimate cell and stratum intersection (or inside estimate cell when stratum is NA)
		#				Cluster is inside intersection (or cell), when at least one of its plots is inside intersection (or cell)
		# cell_id		List of cells hits by cluster plots (text divided by pipe character)
		# plot_id		List of cluster plots (text divided by pipe character)
	}

# 	Examples:

#	head ( fnClusterLocalDensity(data = fnSelectData(data = NFiestaData, estimate =   1), stratum = 2), n = 20);
#	head ( fnClusterLocalDensity(data = fnSelectData(data = NFiestaData, estimate =   1)),              n = 20);


	####################################################################################################
	# [67] [ytD+(x)]	Cluster level local densities for parametrization area

	fnTractLocalDensity <- function(data, aux = NA)
	{
		#	Function parameters:
		# 	data  <- fnSelectData(data = NFiestaData, estimate = 533);	# Input data (list of data.frames obtained for estimate identifier by function fnSelectData)
		# 	aux   <- NA;								# Auxiliary variable identifier, default NA value codes main variable

		#	rm(data, aux);
		#	rm(agg, plots, result, vals);

		# Main variable plot level local densities
		if ( is.na(aux) ) {
			vals <- data$Target; }
		# Auxiliary variable plot level local densities
		else {
			vals <- data$Aux[data$Aux$var_id == aux,];
			vals <- vals[,c("plot_id", "ldsity")];
		}

		# This code merges inventory plot list with its plot level local densities (by plot identifier)
		plots <- data$Plots;
		plots <- merge(plots, vals, by = "plot_id", all.x = TRUE);
		if ( any(is.na(plots$ldsity)) ) { warning ("There are some plot level local densities missing for some plots!"); }

		# Inventory plots aggregation by composite cluster identifier
		agg <- by( plots, plots$cluster_cid,
			FUN = function(df) { return( c(
				cluster_cid = (df$cluster_cid[1]),
				# [Equation number 67]
				ytP     = (sum(df$IP * df$ldsity)/df$k[1]),
				# [Equation number 28]
				ytD     = (sum(df$ID * df$ldsity)/df$k[1]),
				k       = (df$k[1]),
				m       = (sum(df$IP)),
				insideP = (sum(df$IP) > 0),
				insideD = (sum(df$ID) > 0),
				cell_id = paste(df$cell_id, collapse = "|"),
				plot_id = paste(df$plot_id, collapse = "|")
				));});

		# This code converts list returned by aggregation function "by" into data.frame
		result <- as.data.frame(do.call(rbind, agg));
		result <- data.frame(
				cluster_cid = as.character(result$cluster_cid),
				ytP         = as.numeric(as.character(result$ytP)),
				ytD         = as.numeric(as.character(result$ytD)),
				k           = as.numeric(as.character(result$k)),
				m           = as.numeric(as.character(result$m)),
				insideP     = as.logical(as.character(result$insideP)),
				insideD     = as.logical(as.character(result$insideD)),
				cell_id     = as.character(result$cell_id),
				plot_id     = as.character(result$plot_id));

		# This code adds indicator column ItP into data.frame (0 - cluster is outside parametrization area, 1- cluster is inside parametrization area)
		result$ItP <- ifelse(result$insideP, 1, 0);

		# This code adds indicator column ItD into data.frame (0 - cluster is outside estimation cell, 1- cluster is inside estimation cell)
		result$ItD <- ifelse(result$insideD, 1, 0);

		# This code selects result data.frame columns
		result <- result[,c("cluster_cid", "ytP", "ytD", "k", "m", "insideP", "insideD", "ItP", "ItD", "cell_id", "plot_id")];

		return(result);

		# Function returns cluster level local densities as data.frame with columns:
		# cluster_cid	Composite cluster identifier (cluster identifier + panel identifier)
		# ytP			Cluster level local density for parametrization area
		# ytD			Cluster level local density for estimation cell
		# k			Number of inventory plots of the cluster
		# m			Number of inventory plots of the cluster which are located inside parametrization area
		# insideP		Boolean - cluster is inside parametrization area, when at least one of its plots is inside parametrization area
		# insideD		Boolean - cluster is inside estimation cell, when at least one of its plots is inside estimation cell
		# ItP			Indicator value - (0 - cluster is outside parametrization area, 1- cluster is inside parametrization area)
		# ItD			Indicator value - (0 - cluster is outside estimation cell, 1- cluster is inside estimation cell)
		# cell_id		List of cells hits by cluster plots (text divided by pipe character)
		# plot_id		List of cluster plots (text divided by pipe character)
	}

# 	Example:

#	head ( fnTractLocalDensity(data = fnSelectData(data = NFiestaData, estimate =   533)), n = 20);


	####################################################################################################
	# [20] [nF]		Number of clusters inside estimation cell and stratum intersection (or inside stratum)

	fnClusterCount <- function(data, cell, stratum)
	{
		#	Function parameters:
		#	data <- fnSelectData(data = NFiestaData, estimate = 1);		# Input data (list of data.frames obtained for estimate identifier by function fnSelectData)
		#	cell <- 2;										# Estimation cell identifier, when NA, then function returns number of clusters inside stratum
		#	stratum <- 2;									# Stratum identifier

		#	rm(data, cell, stratum);
		#	rm(plots, s, result);

		plots <- data$Plots;

		if( !is.na(stratum) ) {
			# Subset of plots inside estimation cell and stratum intersection
			if( !is.na(cell) ) { s <- plots[plots$stratum_id == stratum & plots$cell_id == cell,]; }

			# Subset of plots inside stratum
			else { s <- plots[plots$stratum_id == stratum,]; }
		}
		else {
			stop ("Stratum identifier may not be NULL!");
		}

		result <- length(unique(s$cluster_cid));

		return (result);

		# Function returns number of clusters inside estimation cell and stratum intersection or inside stratum.
	}

#	Examples:

#	fnClusterCount (data = fnSelectData(data = NFiestaData, estimate =   1), cell =   2, stratum = 2);
#	fnClusterCount (data = fnSelectData(data = NFiestaData, estimate =   1), cell =  NA, stratum = 2);


	####################################################################################################
	# [24] [WF]		Sum of cluster relative weights inside estimation cell and stratum intersection (or inside stratum)

	fnRelativeWeightsSum <- function(data, cell, stratum)
	{
		#	Function parameters:
		#	data <- fnSelectData(data = NFiestaData, estimate = 3);	# Input data (list of data.frames obtained for estimate identifier by function fnSelectData)
		#	cell <- 2;									# Estimation cell identifier, when NA, then function returns sum of cluster relative weights inside stratum
		#	stratum <- 2;								# Stratum identifier

		#	rm(data, cell, stratum);
		#	rm(plots, result, s, w);

		plots <- data$Plots;

		if( !is.na(stratum) ) {
			# Subset of plots inside estimation cell and stratum intersection
			if( !is.na(cell) ) { s <- plots[plots$stratum_id == stratum & plots$cell_id == cell,]; }

			# Subset of plots inside stratum
			else { s <- plots[plots$stratum_id == stratum,]; }

		}
		else {
			stop ("Stratum identifier may not be NULL!");
		}

		# Inventory plots aggregation by composite cluster identifier
		# Aggregation function returns relative weight for cluster
		w <- aggregate(s$chi, by = list(s$cluster_cid), FUN = function(chi){return(chi[1]);});
		names(w) = c("cluster_cid", "chi");

		result <- sum(w$chi);

		return (result);

		# Function returns sum of cluster relative weights inside estimation cell and stratum intersection or inside stratum
	}

#	Examples:

#	fnRelativeWeightsSum (data = fnSelectData(data = NFiestaData, estimate =   1), cell =   2, stratum = 2);
#	fnRelativeWeightsSum (data = fnSelectData(data = NFiestaData, estimate =   1), cell =  NA, stratum = 2);


	####################################################################################################
	# [22] [pi(x)]	Cluster level inclusion densities

	fnClusterInclusionDensity <- function(data)
	{
		#	Function parameters:
		#	data <- fnSelectData(data = NFiestaData, estimate = 20);	# Input data (list of data.frames obtained for estimate identifier by function fnSelectData)

		#	rm(data);
		#	rm (fnGetWeights, agg, plots, result);

		fnGetWeights <- function(data)
		{
			stratumList <- unique(data$Plots$stratum_id);
			nf <- c();
			wf <- c();
			for(stratum in stratumList) {
				nf <- c(nf, fnClusterCount(data = data, cell = NA, stratum = stratum));
				wf <- c(wf, fnRelativeWeightsSum(data = data, cell = NA, stratum = stratum));
			}
			result <- data.frame(stratum_id = stratumList, nf = nf, wf = wf);
			return(result);

			# Function returns list of strata as data.frame with columns:
			# stratum_id - Stratum identifier
			# nf - Number of clusters inside stratum
			# wf - Sum of cluster relative weights inside stratum
		}

		# This code merges inventory plot list with informations about stratum (by stratum identifier)
		plots <- merge(data$Plots, fnGetWeights(data), by = "stratum_id", all.x = TRUE);

		# Inventory plots aggregation by composite cluster identifier
		agg <- by( plots, plots$cluster_cid,
				FUN = function(df) { return( c(
					cluster_cid  = df$cluster_cid[1],
					stratum_id   = df$stratum_id[1],
					nf           = df$nf[1],
					wf           = df$wf[1],
					chi          = df$chi[1],
					lambda       = df$lambda[1]
				));});

		# This code converts list returned by aggregation function "by" into data.frame
		result <- as.data.frame(do.call(rbind, agg));
		result <- data.frame(
				cluster_cid = as.character(result$cluster_cid),
				stratum_id  = as.numeric(as.character(result$stratum_id)),
				nf          = as.numeric(as.character(result$nf)),
				wf          = as.numeric(as.character(result$wf)),
				chi         = as.numeric(as.character(result$chi)),
				lambda      = as.numeric(as.character(result$lambda)));

		# Cluster level probability density
		# [Equation number 21]
		result$fx <- (result$wf / (result$chi * result$nf * result$lambda));

		# Cluster level inclusion density
		# [Equation number 22]
		result$pix <- (result$wf / (result$chi * result$lambda));

		# Cluster level sampling weight
		result$w <- (1/result$pix);

		return (result);

		# Function returns cluster level inclusion densities as data.frame with columns:
		# cluster_cid	Composite cluster identifier (cluster identifier + panel identifier)
		# stratum_id 	Stratum identifier
		# nf 			Number of clusters inside stratum
		# wf 			Sum of cluster relative weights inside stratum
		# chi 		Cluster level relative weight
		# lambda 		Total area of the sampling frame (that means area of the stratum + area of its buffer)
		# fx 			Cluster level probability density
		# pix 		Cluster level inclusion density
		# w 			Cluster level sampling weight
	}

#	Example:

#	head (fnClusterInclusionDensity(data = fnSelectData(data = NFiestaData, estimate = 1)), n = 20);


	####################################################################################################
	# [23] [pi(x, x')]	Cluster level pairwise inclusion densities

	fnPairwiseInclusionDensity <- function(ldsity, idsity)
	{
		#	Function parameters:
		#	ldsity <- fnClusterLocalDensity(data = fnSelectData(data = NFiestaData, estimate = 3), stratum = 2);		# Data.frame of cluster level local densities
		#	idsity <- fnClusterInclusionDensity(data = fnSelectData(data = NFiestaData, estimate = 3));			# Data.frame of cluster level inclusion densities

		#	rm(ldsity, idsity);
		#	rm(clusters, pair);

		# This code merges data.frame of cluster level local densities with data.frame of cluster level inclusion densities (by composite cluster identifier)
		clusters <- merge(ldsity, idsity, by = "cluster_cid", all.x = TRUE);
		clusters <- clusters[c("cluster_cid", "stratum_id", "inside", "nf", "wf", "chi", "lambda", "yt", "pix")];

		# Computation speed optimalization by omission clusters with zero local density
		# In equation number 30 - the result of multiplication pairwise inclusion densitity pi(x,x') with zero local density ytd(x) or ytd(x') is zero.
		# Cluster pair that contains cluster with zero local density does not contribute to the sum in variance estimation.
		# Therefore there is no need to compute pairwise inclusion density pi(x,x') for cluster pairs, that contains clusters with zero local density ytd(x) or ytd(x')
		clusters <- clusters[clusters$yt!= 0,];

		# Creating pairs of clusters with none zero local density (cartesian product):
		pair <- merge(clusters, clusters, by = NULL);
		pair <- pair [c(	"cluster_cid.x", "cluster_cid.y", "stratum_id.x", "stratum_id.y",
					"inside.x", "inside.y", "yt.x", "yt.y",
					"nf.x", "wf.x", "lambda.x", "chi.x", "chi.y", "pix.x", "pix.y")];
		names(pair) <- c("clusterA", "clusterB", "stratumA", "stratumB",
					"inA", "inB", "ytA", "ytB",
					 "nf", "wf", "lambda", "chiA", "chiB", "piA", "piB");

		# Omission cluster pairs, where both members are the same cluster
		pair <- pair[pair$clusterA != pair$clusterB,];

		# This code calculates cluster level pairwise inclusion density
		pair$piAB <- ifelse(pair$stratumA == pair$stratumB,

			# For pairs of clusters belonging to the same stratum
			# [Equation number 23]
			((pair$nf - 1) * (pair$wf^2)) / (pair$chiA * pair$chiB * pair$nf * (pair$lambda^2)),

			# For pairs of clusters belonging to different strata
			(pair$piA * pair$piB) );

		pair <- pair[c("clusterA", "clusterB", "stratumA", "stratumB", "inA", "inB", "ytA", "ytB", "piA", "piB", "piAB")];

		# Contribution of the cluster pair into the sum in variance estimation
		# [Equation number 30]
		pair$component <-  pair$ytA * pair$ytB * ((pair$piAB - (pair$piA * pair$piB)) / (pair$piA * pair$piB * pair$piAB));

		return(pair);

		# Function returns cluster level pairwise inclusion densities as data.frame of cluster pairs with columns:
		# clusterA - Composite cluster identifier (cluster identifier + panel identifier) of the first member in pair
		# clusterB - Composite cluster identifier (cluster identifier + panel identifier) of the second member in pair
		# stratumA - Stratum identifier of the first member in pair
		# stratumB - Stratum identifier of the second member in pair
		# inA - Boolean - first member is inside estimate cell and stratum intersection (or inside estimation cell)
		# inB - Boolean - second member is inside estimate cell and stratum intersection (or inside estimation cell)
		# ytA - Cluster level local density of the first member in pair
		# ytB - Cluster level local density of the second member in pair
		# piA - Cluster level inclusion density of the first member in pair
		# piB - Cluster level inclusion density of the second member in pair
		# piAB - Cluster level pairwise inclusion density of the cluster pair
		# component - Contribution of the cluster pair into the sum in variance estimation
	}


#	Example:

#	head(fnPairwiseInclusionDensity(ldsity = fnClusterLocalDensity(fnSelectData(data = NFiestaData, estimate = 1), stratum = 2), idsity = fnClusterInclusionDensity(data = fnSelectData(data = NFiestaData, estimate = 1)) ));


	####################################################################################################
	# [26] [ty]		Single-phase estimator of the total (point estimate)

	fnHtcTotalPointEst <- function(data, estimate, aux = NA, verbose = FALSE, inList = FALSE)
	{
		# 	Function parameters:
		#	data     <- NFiestaData;			# Input data (list of data.frames obtained by function fnLoadData)
		#	estimate <- 20;					# Estimate identifier
		#	aux      <- NA;					# Auxiliary variable identifier, default NA value determines main variable
		#	verbose  <- FALSE;				# Boolean - TRUE|FALSE - function prints (does not print) its results on R console and returns NULL
		#	inList   <- FALSE;				# Boolean - TRUE - function returns (does not return) all partial results in list object for testing nfiesta system
										#	    - FALSE (default) - function returns only main result (single-phase estimation of the total) in data.frame object

		#	rm(data, estimate, aux, verbose, inList);
		#	rm(a, clusters, ldsity, stratum);

		########################################################################################
		# Initialization of the list with partial results

		a			<- list();
		a$data		<- NA;			# Data selected for estimate computation (list of data.frames obtained by function fnSelectData)
		a$ldsity		<- NA;			# Data.frame with cluster level local densities for estimation cell
		a$ldsities		<- list();			# List of data.frames with cluster level local densities for each estimation cell and stratum intersection
		a$idsity		<- NA;			# Data.frame with cluster level inclusion densities
		a$clusters		<- NA;			# Merged data.frame of clusters
		a$strata		<- NA;			# Data.frame of partial single-phase estimations of total and variance for each estimation cell and stratum intersection
		a$initialized	<- FALSE;			# Boolean - is data.frame of cluster level local densities for estimation cell initialized
		a$sum_ldsity_d	<- NA;			# Check sum of cluster level local densities of clusters inside estimation cell
		a$sum_pix_d		<- NA;			# Check sum of cluster level inclusion densities of clusters inside estimation cell
		a$sum_var_a		<- NA;			# First part of the sum in variance estimation  [Equation number 30]
		a$sum_var_b		<- NA;			# Second part of the sum in variance estimation [Equation number 30]
		a$estimate_id	<- NA;			# Estimate identifier
		a$estimate_name	<- NA;			# Estimate name
		a$cell_id		<- NA;			# Estimation cell identifier
		a$cell_name		<- NA;			# Estimation cell name
		a$var_id		<- NA;			# Main (or auxiliary) variable identifier
		a$var_name		<- NA;			# Main (or auxiliary) variable name
		a$phase_id		<- NA;			# Estimate phase identifier
		a$phase_name	<- NA;			# Estimate phase name
		a$time_start	<- NA;			# Time when estimate computation starts
		a$time_end		<- NA;			# Time when estimate computation ends
		a$est_time		<- NA;			# Length of time for estimate computation
		a$total		<- NA;			# Single-phase estimation of the total
		a$var			<- NA;			# Single-phase estimation of the total variance

		########################################################################################

		a$time_start 	<- Sys.time();

		a$data  		<- fnSelectData(data = data, estimate = estimate);
		a$estimate_id	<- as.numeric  (a$data$Conf$est_id[1]);
		a$estimate_name	<- as.character(a$data$Conf$est_name[1]);
		a$cell_id		<- as.numeric  (a$data$Conf$cell_id[1]);
		a$cell_name		<- as.character(a$data$Conf$cell_name[1]);
		a$var_id		<- ifelse(is.na(aux), as.numeric(a$data$Conf$var_id[1]), as.numeric(aux));
		a$var_name		<- ifelse(is.na(aux), as.character(a$data$Conf$var_name[1]), as.character(unique(a$data$Aux[a$data$Aux$var_id == aux,]$aux_name)));
		a$phase_id		<- as.numeric  (a$data$Conf$phase_id[1]);
		a$phase_name	<- as.character(a$data$Conf$phase_name[1]);
		a$idsity		<- fnClusterInclusionDensity(data = a$data);
		a$strata		<- setNames(data.frame(matrix(ncol = 10, nrow = 0)),
						c("stratum_id", "nf", "wf", "sum_ldsity_d", "sum_sweights_d", "sum_pix_d",
						  "sum_var_a", "sum_var_b", "total", "var"));

		########################################################################################

		# stratum <- sort(unique(a$data$Plots[a$data$Plots$cell_id == a$cell_id,]$stratum_id))[1];
		# Loop for each stratum inside estimation cell
		for( stratum in sort(unique(a$data$Plots[a$data$Plots$cell_id == a$cell_id,]$stratum_id)) ) {
			a$ldsities[[paste("stratum", stratum, sep="")]] <- fnClusterLocalDensity(data = a$data, stratum = stratum, aux = aux);
			ldsity <- a$ldsities[[paste("stratum", stratum, sep="")]];
			clusters <- merge(ldsity, a$idsity, by = "cluster_cid", all.x = TRUE);

			# [Equation number 26]
			clusters$val <- clusters$yt/clusters$pix;

			a$strata <- rbind(a$strata, data.frame(
				stratum_id         = stratum,
				nf  			 = fnClusterCount(data = a$data, cell = NA, stratum = stratum),
				wf 			 = fnRelativeWeightsSum(data = a$data, cell = NA, stratum = stratum),
				sum_ldsity_d       = sum(clusters[clusters$inside,]$yt),
				sum_sweights_d     = sum(clusters[clusters$inside,]$chi),
				sum_pix_d          = sum(clusters[clusters$inside,]$pix),
				sum_var_a	       = NA,
				sum_var_b          = NA,
				total              = sum(clusters[clusters$inside,]$val),
				var                = NA));

			if ( !a$initialized ) {
				a$ldsity      <- ldsity;
				a$initialized <- TRUE;
			}
			else {
				a$ldsity         <- merge(a$ldsity, ldsity, by = "cluster_cid");
				a$ldsity$inside  <- a$ldsity$inside.x | a$ldsity$inside.y;
				a$ldsity$yt      <- ifelse(a$ldsity$inside.x, a$ldsity$yt.x,
							  ifelse(a$ldsity$inside.y, a$ldsity$yt.y, a$ldsity$yt.x));
				a$ldsity$cell_id <- a$ldsity$cell_id.x;
				a$ldsity$plot_id <- a$ldsity$plot_id.x;
				a$ldsity <- a$ldsity[,c("cluster_cid", "yt", "inside", "cell_id", "plot_id")];
			}
		}

		a$ldsity$ItD <- ifelse(a$ldsity$inside, 1, 0);
		a$ldsity <- a$ldsity[,c("cluster_cid", "yt", "inside", "ItD", "cell_id", "plot_id")];
		names(a$ldsity) <- c("cluster_cid", "ytD", "insideD", "ItD", "cell_id", "plot_id");

		a$clusters     <- merge(a$ldsity, a$idsity, by = "cluster_cid", all.x = TRUE);
		a$clusters$phi <- a$clusters$ytD;

		a$sum_ldsity_d 	<- sum(a$strata$sum_ldsity_d);
		a$sum_pix_d 	<- sum(a$strata$sum_pix_d);
		a$total 		<- sum(a$strata$total);

		a$time_end 	<- Sys.time();
		a$est_time <- round(difftime(a$time_end, a$time_start, units="secs"), 3);

		########################################################################################

		if (verbose) {
			cat(paste("\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste("estimate_id:             ",   a$estimate_id,  	          "\n"));
			cat(paste("estimate_name:           ",   a$estimate_name,             "\n"));
			cat(paste("cell_id:                 ",   a$cell_id,                   "\n"));
			cat(paste("cell_name:               ",   a$cell_name,                 "\n"));
			if (is.na(aux)) {
			cat(paste("var_id:                  ",   a$var_id,                    "\n"));
			cat(paste("var_name:                ",   a$var_name,                  "\n"));}
			else {
			cat(paste("aux_id:                  ",   a$var_id,                    "\n"));
			cat(paste("aux_name:                ",   a$var_name,                  "\n"));}
			cat(paste("------------------------------------------------------------\n"));
			cat(paste("sum_ldsity_d:           ",   a$sum_ldsity_d,               "\n"));
			cat(paste("sum_pix_d:              ",   a$sum_pix_d,                  "\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste("total:                  ",   a$total,                      "\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste(a$est_time, "seconds\n"));
			cat(paste("\n"));
		}
		else {
			if (inList) { return(a); }
			else {
				return(
					data.frame(
						cell_id   = a$cell_id,
						cell_name = a$cell_name,
						total     = a$total )
					);
				}
		}
	}


#	Examples:

#	Main variable:
																#		 total
#	fnHtcTotalPointEst(data = NFiestaData, estimate =   1, verbose = TRUE);				# PLO 27:    49552.7982017622  ha
#	fnHtcTotalPointEst(data = NFiestaData, estimate =   2, verbose = TRUE);				# PLO 27:     1598.47736134717 ha
#	fnHtcTotalPointEst(data = NFiestaData, estimate =   3, verbose = TRUE); 			# PLO 27:    51151.2755631094  ha
#	fnHtcTotalPointEst(data = NFiestaData, estimate =   4, verbose = TRUE);				# PLO 27:    64738.3331345603  ha
#	fnHtcTotalPointEst(data = NFiestaData, estimate = 249, verbose = TRUE);				# Cell 109:  17982.8703151556  ha
#	fnHtcTotalPointEst(data = NFiestaData, estimate = 250, verbose = TRUE);				# Cell 109:   2000.83680223921 ha
#	fnHtcTotalPointEst(data = NFiestaData, estimate = 251, verbose = TRUE);				# Cell 109:  19983.7071173949  ha
#	fnHtcTotalPointEst(data = NFiestaData, estimate = 252, verbose = TRUE);				# Cell 109:  62376.2383997578  ha
#	fnHtcTotalPointEst(data = NFiestaData, estimate =  53, verbose = TRUE);				# Cell 27:   78079.6505609394  ha

#	Auxiliary variable:
																#		 total
#	fnHtcTotalPointEst(data = NFiestaData, estimate =   1, aux = 5, verbose = TRUE);		# PLO 27:    51550.8949034462  ha
#	fnHtcTotalPointEst(data = NFiestaData, estimate =   2, aux = 5, verbose = TRUE);		# PLO 27:    51550.8949034462  ha
#	fnHtcTotalPointEst(data = NFiestaData, estimate =   3, aux = 5, verbose = TRUE); 		# PLO 27:    51550.8949034462  ha
#	fnHtcTotalPointEst(data = NFiestaData, estimate =   4, aux = 5, verbose = TRUE);		# PLO 27:    51550.8949034462  ha
#	fnHtcTotalPointEst(data = NFiestaData, estimate = 249, aux = 5, verbose = TRUE);		# Cell 109:  20381.956407454   ha
#	fnHtcTotalPointEst(data = NFiestaData, estimate = 250, aux = 5, verbose = TRUE);		# Cell 109:  20381.956407454   ha
#	fnHtcTotalPointEst(data = NFiestaData, estimate = 251, aux = 5, verbose = TRUE);		# Cell 109:  20381.956407454   ha
#	fnHtcTotalPointEst(data = NFiestaData, estimate = 252, aux = 5, verbose = TRUE);		# Cell 109:  20381.956407454   ha
#	fnHtcTotalPointEst(data = NFiestaData, estimate =  53, aux = 5, verbose = TRUE);		# Cell 27:   88317.3017017191  ha


	####################################################################################################
	# [26]+[30]  [ty]+[Vty]	Single-phase estimation of the total (point estimate + variance estimate)

	fnHtcTotalEst <- function(data, estimate, aux = NA, verbose = FALSE, inList = FALSE)
	{
		# 	Function parameters:
		#	data     <- NFiestaData;	# Input data (list of data.frames obtained by function fnLoadData)
		#	estimate <- 249;			# Estimate identifier
		#	aux      <- NA;			# Auxiliary variable identifier, default NA value determines main variable
		#	verbose  <- FALSE;		# Boolean - TRUE|FALSE - function prints (does not print) its results on R console and returns NULL
		#	inList   <- FALSE;		# Boolean - TRUE - function returns (does not return) all partial results in list object for testing nfiesta system
								#	    - FALSE (default) - function returns only main result (single-phase estimation of the total and variance) in data.frame object

		#	rm(data, estimate, aux, verbose, inList);
		#	rm(fnVariabilitySumA, fnVariabilitySumB);
		#	rm(a, i, ldsity, pwsity);

		########################################################################################

		fnVariabilitySumA <- function(ldsity, idsity)
		{
			# rm (a,result);
			a 	 <- merge(ldsity, idsity, by = "cluster_cid");
			a$val  <- (a$yt/a$pix)^2;
			result <- sum(a[a$inside,]$val);
			return(result);
			# Function returns first part of the sum in variance estimation [Equation number 30]
		}

		fnVariabilitySumB <- function(ldsity, pwsity)
		{
			# rm (b,result);
			b <- pwsity;
			b <- b[b$inB,];

			# This code calculates inner sum of the second part of variance estimation (if there is some cluster pair that enters in calculation)
			if (nrow(b) != 0) {
				b <- aggregate(b$component, by = list(b$clusterA), FUN = sum);
				names(b) = c("cluster_cid", "val");
				b <- merge (b, ldsity, by = "cluster_cid");
			}

			# This code calculates outer sum of the second part of variance estimation
			result <- sum(b[b$inside,]$val);

			return (result);
			# Function returns second part of the sum in variance estimation [Equation number 30]
		}

		########################################################################################

		a <- fnHtcTotalPointEst(data = data, estimate = estimate, aux = aux, verbose = FALSE, inList = TRUE);

		# Loop for each stratum inside estimation cell
		for( i in 1:nrow(a$strata) )
		{
			ldsity  <- a$ldsities[[paste("stratum", a$strata$stratum_id[i], sep="")]];
			pwsity  <- fnPairwiseInclusionDensity(ldsity = ldsity, idsity = a$idsity);
			a$strata$sum_var_a[i] <- fnVariabilitySumA(ldsity = ldsity, idsity = a$idsity);
			a$strata$sum_var_b[i] <- fnVariabilitySumB(ldsity = ldsity, pwsity = pwsity);
			a$strata$var[i] <- a$strata$sum_var_a[i]  + a$strata$sum_var_b[i];
		}

		a$sum_var_a <- sum(a$strata$sum_var_a);
		a$sum_var_b <- sum(a$strata$sum_var_b);
		a$var       <- sum(a$strata$var);

		a$time_end <- Sys.time();
		a$est_time <- round(difftime(a$time_end, a$time_start, units="secs"), 3);

		########################################################################################

		if (verbose) {
			cat(paste("\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste("estimate_id:             ",   a$estimate_id,  	          "\n"));
			cat(paste("estimate_name:           ",   a$estimate_name,             "\n"));
			cat(paste("cell_id:                 ",   a$cell_id,                   "\n"));
			cat(paste("cell_name:               ",   a$cell_name,                 "\n"));
			if (is.na(aux)) {
			cat(paste("var_id:                  ",   a$var_id,                    "\n"));
			cat(paste("var_name:                ",   a$var_name,                  "\n"));}
			else {
			cat(paste("aux_id:                  ",   a$var_id,                    "\n"));
			cat(paste("aux_name:                ",   a$var_name,                  "\n"));}
			cat(paste("------------------------------------------------------------\n"));
			cat(paste("sum_ldsity_d:            ",   a$sum_ldsity_d,              "\n"));
			cat(paste("sum_pix_d:               ",   a$sum_pix_d,                 "\n"));
			cat(paste("sum_var_a:               ",   a$sum_var_a,                 "\n"));
			cat(paste("sum_var_b:               ",   a$sum_var_b,                 "\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste("total:                   ",   a$total,                     "\n"));
			cat(paste("variance:                ",   a$var,                       "\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste(a$est_time, "seconds\n"));
			cat(paste("\n"));
		}
		else {
			if (inList) { return(a); }
			else {
				return(
					data.frame(
						cell_id   = a$cell_id,
						cell_name = a$cell_name,
						total     = a$total,
						var       = a$var)
				);
			}
		}
	}


#	Examples:

#	Main variable:
														#		 total	   		variance
#	fnHtcTotalEst(data = NFiestaData, estimate =   1, verbose = TRUE);		# PLO 27: 	 49552.7982017622  ha | 18111987.5819053   ha2
#	fnHtcTotalEst(data = NFiestaData, estimate =   2, verbose = TRUE);		# PLO 27:  	  1598.47736134717 ha |  637452.595398207  ha2
#	fnHtcTotalEst(data = NFiestaData, estimate =   3, verbose = TRUE);		# PLO 27: 	 51151.2755631094  ha | 18639503.9856076   ha2
#	fnHtcTotalEst(data = NFiestaData, estimate =   4, verbose = TRUE);		# PLO 27: 	 64738.3331345603  ha | 22980210.3932148   ha2
#	fnHtcTotalEst(data = NFiestaData, estimate = 249, verbose = TRUE);		# Cell 109:  17982.8703151556  ha |  6966873.68040824  ha2
#	fnHtcTotalEst(data = NFiestaData, estimate = 250, verbose = TRUE);		# Cell 109:   2000.83680223921 ha |   799829.52037523  ha2
#	fnHtcTotalEst(data = NFiestaData, estimate = 251, verbose = TRUE);		# Cell 109:  19983.7071173949  ha |  7736781.05183397  ha2
#	fnHtcTotalEst(data = NFiestaData, estimate = 252, verbose = TRUE);		# Cell 109:  62376.2383997578  ha | 23024889.4788278   ha2
#	fnHtcTotalEst(data = NFiestaData, estimate =  53, verbose = TRUE);		# Cell  27:  78079.6505609394  ha | 23471456.0810495   ha2

#	Auxiliary variable:
														#		 total	   		variance
#	fnHtcTotalEst(data = NFiestaData, estimate =   1, aux = 5, verbose = TRUE);	# PLO 27: 	 51550.8949034462  ha | 18770828.9726637   ha2
#	fnHtcTotalEst(data = NFiestaData, estimate =   2, aux = 5, verbose = TRUE);	# PLO 27:  	 51550.8949034462  ha | 18770828.9726637   ha2
#	fnHtcTotalEst(data = NFiestaData, estimate =   3, aux = 5, verbose = TRUE);	# PLO 27: 	 51550.8949034462  ha | 18770828.9726637   ha2
#	fnHtcTotalEst(data = NFiestaData, estimate =   4, aux = 5, verbose = TRUE);	# PLO 27: 	 51550.8949034462  ha | 18770828.9726637   ha2
#	fnHtcTotalEst(data = NFiestaData, estimate = 249, aux = 5, verbose = TRUE);	# Cell 109:  20381.956407454  ha  | 7874057.55392272   ha2
#	fnHtcTotalEst(data = NFiestaData, estimate = 250, aux = 5, verbose = TRUE);	# Cell 109:  20381.956407454  ha  | 7874057.55392272   ha2
#	fnHtcTotalEst(data = NFiestaData, estimate = 251, aux = 5, verbose = TRUE);	# Cell 109:  20381.956407454  ha  | 7874057.55392272   ha2
#	fnHtcTotalEst(data = NFiestaData, estimate = 252, aux = 5, verbose = TRUE);	# Cell 109:  20381.956407454  ha  | 7874057.55392272   ha2
#	fnHtcTotalEst(data = NFiestaData, estimate =  53, aux = 5, verbose = TRUE);	# Cell  27:  88317.3017017191  ha | 26870275.9996809   ha2

#	a <- fnHtcTotalEst(data = NFiestaData, estimate = 250, verbose = FALSE, inList = TRUE);
#	nrow(a$ldsity);														# 3256
#	nrow(a$idsity);														# 3256
#	nrow(a$clusters);														# 3256
#	head(a$ldsity);
#	head(a$idsity);
#	head(a$clusters);
#	names(a$ldsities);
#	a$strata;
#	rm(a);


	####################################################################################################
	# [68] [ty]		Generalized regression estimator of the total (point estimate)

	fnGregTotalPointEst <- function (data, estimate, synthetic = FALSE, verbose = FALSE, inList = FALSE)
	{
		# 	Function parameters:
		#	data      <- NFiestaData;			# Input data (list of data.frames obtained by function fnLoadData)
		#	estimate  <- 533;					# Estimate identifier
		#	synthetic <- FALSE;
		#	verbose   <- FALSE;				# Boolean - TRUE|FALSE - function prints (does not print) its results on R console and returns NULL
		#	inList    <- FALSE;				# Boolean - TRUE - function returns (does not return) all partial results in list object for testing nfiesta system
										#	    - FALSE (default) - function returns only main result (generalized regression estimator of the total) in data.frame object

		#	rm(data, estimate, synthetic, verbose, inList);
		#	rm(a, aux, auxdsity, i, stratum);

		########################################################################################
		# Initialization of the list with partial results

		a			<- list();
		a$data		<- NA;			# Data selected for estimate computation (list of data.frames obtained by function fnSelectData)
		a$model		<- NA;			# Data.frame of known totals (model values) of auxiliary variable for estimation cell
		a$ldsity		<- NA;			# Data.frame with cluster level local densities for estimation cell
		a$idsity		<- NA;			# Data.frame with cluster level inclusion densities for estimation cell
		a$clusters		<- NA;			# Merged data.frame of clusters
		a$aux			<- list();			# List of auxiliary variables
		a$strata		<- NA;			# Data.frame of check sums for each estimation cell and stratum intersection
		a$ItD			<- NA;			# (1 x nD+)   Row matrix of indicator value whether a cluster belongs to estimation cell
		a$Pip			<- NA;			# (nD+ x nD+) Diagnoal matrix of sampling weights
		a$Sigma		<- NA;			# (nD+ x nD+) Diagnoal matrix of weights
		a$YtD			<- NA;			# (1 x nD+)   Row matrix of cluster level local densities of main variable inside estimation cell
		a$YtP			<- NA;			# (1 x nD+)   Row matrix of cluster level local densities of main variable inside parametrization area
		a$XtD			<- NA;			# (p x nD+)   Matrix of cluster level local densities of auxiliary variables inside estimation cell
		a$XtP			<- NA;			# (p x nD+)   Matrix of cluster level local densities of auxiliary variables inside parametrization area
		a$ty			<- NA;			# (1 x 1)     Matrix of single-phase estimator of the total of the main variable
		a$reg			<- NA;			# (1 x 1)	  Matrix of regression part of the total of the main variable
		a$tx			<- NA;			# (1 x p)	  Row matrix of the known totals of the auxiliary variables
		a$txm			<- NA;			# (1 x p)	  Row matrix of single-phase estimators of the totals of the auxiliary variables
		a$Delta		<- NA;			# (1 x p)	  Row matrix of differences between known totals and single-phase estimators of the totals of the auxiliary variables
		a$Regular		<- NA;			# (p x p) 	  Regular matrix for calculation inverse matrix
		a$Inv			<- NA;			# (p x p)	  Inverse matrix
		a$Beta		<- NA;			# (1 x p)     Row matrix of regression coeficients
		a$GBeta		<- NA;			# (p x nD+)	  GBeta matrix
		a$ConditionNumber <- NA;			# Condition number
		a$IsRegular		<- NA;			# Boolean - is matrix for calculation inverse matrix non-singular
		a$string_delta	<- NA;			# Row matrix of differences between known totals and single-phase estimators of the totals of the auxiliary variables converted into text
		a$string_beta	<- NA;			# Row matrix of regression coeficients converted into text
		a$sum_ldsity_d	<- NA;			# Check sum of cluster level local densities of clusters inside estimation cell
		a$sum_ldsity_p	<- NA;			# Check sum of cluster level local densities of clusters inside parametrization area
		a$sum_sweights_d	<- NA;			# Check sum of weights of clusters inside estimation cell
		a$sum_sweights_p	<- NA;			# Check sum of weights of clusters inside parametrization area
		a$sum_pix_d		<- NA;			# Check sum of cluster level inclusion densities of clusters inside estimation cell
		a$sum_pix_p		<- NA;			# Check sum of cluster level inclusion densities of clusters inside parametrization area
		a$sum_et_d		<- NA;			# Check sum of cluster level residuals of clusters inside estimation cell
		a$sum_et_p		<- NA;			# Check sum of cluster level residuals of clusters inside parametrization area
		a$sum_gbeta		<- NA;			# Check sum of all elements in GBeta matrix
		a$sum_var_a		<- NA;			# First part of the sum in variance estimation  [Equation number 30]
		a$sum_var_b		<- NA;			# Second part of the sum in variance estimation [Equation number 30]
		a$estimate_id	<- NA;			# Estimate identifier
		a$estimate_name	<- NA;			# Estimate name
		a$cell_id		<- NA;			# Estimation cell identifier
		a$cell_name		<- NA;			# Estimation cell name
		a$param_id		<- NA;			# Parametrization area identifier
		a$param_name	<- NA;			# Parametrization area name
		a$model_id		<- NA;			# Model identifier
		a$model_name	<- NA;			# Model name
		a$model_sigma     <- NA;			# Boolean - when FALSE then diagnoal matrix of weights Sigma is identity matrix, when TRUE then diagonal elements of Sigma are calculated from equation number 79
		a$var_id		<- NA;			# Main variable identifier
		a$var_name		<- NA;			# Main variable name
		a$phase_id		<- NA;			# Estimate phase identifier
		a$phase_name	<- NA;			# Estimate phase name
		a$time_start	<- NA;			# Time when estimate computation starts
		a$time_end		<- NA;			# Time when estimate computation ends
		a$est_time		<- NA;			# Length of time for estimate computation
		a$total		<- NA;			# Generalized regression estimator of the total
		a$var			<- NA;			# Generalized regression estimator of the total variance

		########################################################################################

		a$time_start 	<- Sys.time();

		a$data  		<- fnSelectData(data = data, estimate = estimate);
		a$estimate_id	<- as.numeric  (a$data$Conf$est_id[1]);
		a$estimate_name	<- as.character(a$data$Conf$est_name[1]);
		a$cell_id		<- as.numeric  (a$data$Conf$cell_id[1]);
		a$cell_name		<- as.character(a$data$Conf$cell_name[1]);
		a$param_id		<- as.numeric  (a$data$Conf$param_id[1]);
		a$param_name	<- as.character(a$data$Conf$param_name[1]);
		a$model_id		<- as.numeric  (a$data$Conf$model_id[1]);
		a$model_name	<- as.character(a$data$Conf$model_name[1]);
		a$model_sigma     <- as.logical  (a$data$Conf$sigma[1]);
		a$var_id		<- as.numeric  (a$data$Conf$var_id[1]);
		a$var_name		<- as.character(a$data$Conf$var_name[1]);
		a$phase_id		<- as.numeric  (a$data$Conf$phase_id[1]);
		a$phase_name	<- as.character(a$data$Conf$phase_name[1]);
		a$model		<- a$data$Model[a$data$Model$model_id == a$model_id,];

		if (a$phase_id != 2) { stop( paste("Phase estimate type is not regression estimate! ",
							"(est_id = ", a$estimate_id, ")", sep = "")); }

		########################################################################################
		# data.frame of CLUSTERS
		# merged data.frame of cluster level local densities with data.frame of cluster level inclusion densities
		# head(a$ldsity, n=20);
		# head(a$idsity, n=20);
		# head(a$clusters, n=20);

		a$ldsity		<- fnTractLocalDensity(data = a$data);
		a$idsity		<- fnClusterInclusionDensity(data = a$data);
		a$clusters		<- merge(a$ldsity, a$idsity, by = "cluster_cid", all.x = TRUE);
		a$strata		<- setNames(data.frame(matrix(ncol = 11, nrow = 0)),
						c("stratum_id", "nf", "wf", "sum_ldsity_d", "sum_ldsity_p", "sum_ldsity_res_d", "sum_ldsity_res_p",
							"sum_s_weights_d", "sum_s_weights_p", "sum_pix_d", "sum_pix_p"));

		########################################################################################
		# Matrix ItD - (1 x nD+) Row matrix of indicator value whether a cluster belongs to estimation cell
		# a$ItD[1, 1:15];
		# ncol(a$ItD);

		if (!synthetic) {
			a$ItD <- matrix(data = a$clusters[a$clusters$insideP,]$ItD, nrow = 1, ncol = nrow(a$clusters[a$clusters$insideP,]));
		}
		else {
			a$ItD <- matrix(data = 0, nrow = 1, ncol = nrow(a$clusters[a$clusters$insideP,]));
		}

		########################################################################################
		# Matix Pi+    - (nD+ x nD+) Diagnoal matrix of sampling weights
		# Matix Sigma+ - (nD+ x nD+) Diagnoal matrix of weights
		# a$Pip[1:15,1:15];
		# a$Sigma[1:15,1:15];
		# ncol(a$Pip);
		# ncol(a$Sigma);

		# [Equation number 79]
		a$clusters$sigma <- ifelse(a$model_sigma, ((a$clusters$k^2)/a$clusters$m), 1);

		a$Pip   <- diag(a$clusters[a$clusters$insideP,]$w);
		a$Sigma <- diag(a$clusters[a$clusters$insideP,]$sigma);

		########################################################################################
		# Matrix YtD	- (1 x nD+) Row matrix of cluster level local densities of main variable inside estimation cell
		# Matrix YtD+ 	- (1 x nD+) Row matrix of cluster level local densities of main variable inside parametrization area
		# a$YtD[1, 1:15];
		# a$YtP[1, 1:15];
		# ncol(a$YtD);
		# ncol(a$YtP);

		a$YtD <- matrix(data = a$clusters[a$clusters$insideP,]$ytD, nrow = 1, ncol = nrow(a$clusters[a$clusters$insideP,]));
		a$YtP <- matrix(data = a$clusters[a$clusters$insideP,]$ytP, nrow = 1, ncol = nrow(a$clusters[a$clusters$insideP,]));

		########################################################################################
		# Matrix ty	- (1 x 1) Matrix of single-phase estimator of the total of the main variable
		# fnHtcTotalPointEst(data = NFiestaData, estimate = estimate)$total;

		a$ty <- (a$ItD %*% a$Pip %*% t(a$YtD));

		########################################################################################
		# Matrix XtD 	-  (p x nD+) Matrix of cluster level local densities of auxiliary variables inside estimation cell
		# Matrix XtD+ 	-  (p x nD+) Matrix of cluster level local densities of auxiliary variables inside parametrization area
		# Matrix tx 	-  (1 x p)	 Row matrix of the known totals of the auxiliary variables
		# a$XtD[, 1:15];
		# a$XtP[, 1:15];
		# a$tx;
		# ncol(a$XtD);
		# ncol(a$XtP);

		# aux <- unique(a$model$var_id)[1];
		i <- 0;
		for (aux in unique(a$model$var_id)) {
			i <- i + 1;
			a$aux[[paste("Var", aux, sep="")]]$auxdsity <- fnTractLocalDensity(data = a$data, aux = aux);
			a$aux[[paste("Var", aux, sep="")]]$auxdsity <- merge(a$aux[[paste("Var", aux, sep="")]]$auxdsity, a$idsity, by = "cluster_cid", all.x = TRUE);

			auxdsity <- a$aux[[paste("Var", aux, sep="")]]$auxdsity;
			if ( i==1 ) {
				a$XtD  <- matrix(data = auxdsity[auxdsity$insideP,]$ytD, nrow = 1, ncol = nrow(auxdsity[auxdsity$insideP,]));
				a$XtP  <- matrix(data = auxdsity[auxdsity$insideP,]$ytP, nrow = 1, ncol = nrow(auxdsity[auxdsity$insideP,]));
				a$tx   <- matrix(data = a$model[a$model$var_id == aux & a$model$cell_id == a$cell_id,]$total, nrow = 1, ncol = 1);
			}
			else {
				a$XtD  <- rbind(a$XtD, matrix(data = auxdsity[auxdsity$insideP,]$ytD, nrow = 1, ncol = nrow(auxdsity[auxdsity$insideP,])));
				a$XtP  <- rbind(a$XtP, matrix(data = auxdsity[auxdsity$insideP,]$ytP, nrow = 1, ncol = nrow(auxdsity[auxdsity$insideP,])));
				a$tx   <- cbind(a$tx,  matrix(data = a$model[a$model$var_id == aux & a$model$cell_id == a$cell_id,]$total, nrow = 1, ncol = 1));
			}

			a$aux[[paste("Var", aux, sep="")]]$strata <- setNames(data.frame(matrix(ncol = 9, nrow = 0)),
						c("stratum_id", "nf", "wf", "sum_ldsity_d", "sum_ldsity_p",
							"sum_s_weights_d", "sum_s_weights_p", "sum_pix_d", "sum_pix_p"));

			# Check sums for each auxiliary variable and stratum that intersects estimation cell
			for (stratum in sort(unique(auxdsity[auxdsity$insideD,]$stratum_id))) {
				a$aux[[paste("Var", aux, sep="")]]$strata <- rbind(a$aux[[paste("Var", aux, sep="")]]$strata, data.frame(
					stratum_id         = stratum,
					nf  			 = fnClusterCount(data = a$data, cell = NA, stratum = stratum),
					wf 			 = fnRelativeWeightsSum(data = a$data, cell = NA, stratum = stratum),
					sum_ldsity_d       = sum(auxdsity[auxdsity$insideD & auxdsity$stratum_id == stratum,]$ytD),
					sum_ldsity_p       = sum(auxdsity[auxdsity$insideP & auxdsity$stratum_id == stratum,]$ytP),
					sum_sweights_d     = sum(auxdsity[auxdsity$insideD & auxdsity$stratum_id == stratum,]$chi),
					sum_sweights_p     = sum(auxdsity[auxdsity$insideP & auxdsity$stratum_id == stratum,]$chi),
					sum_pix_d          = sum(auxdsity[auxdsity$insideD & auxdsity$stratum_id == stratum,]$pix),
					sum_pix_p          = sum(auxdsity[auxdsity$insideP & auxdsity$stratum_id == stratum,]$pix) ));
			}
		}

		########################################################################################
		# Matrix txm    - (1 x p) Row matrix of single-phase estimators of the totals of the auxiliary variables
		# Matrix Delta  - (1 x p) Row matrix of differences between known totals and single-phase estimators of the totals of the auxiliary variables
		# fnHtcTotalPointEst(data = NFiestaData, estimate = estimate, aux = 5)$total;
		# a$txm;
		# a$Delta;

		# [Equation number 70]
		a$txm   <- a$ItD %*% a$Pip %*% t(a$XtD);
		a$Delta <- (a$tx - a$txm);
		a$string_delta <- paste(c(a$Delta), collapse = ",");

		########################################################################################
		# Matrix Beta	- (1 x p) Row matrix of regression coeficients
		# a$Beta;
		# a$GBeta[1,1:20];

		a$Regular <- a$XtP %*% a$Sigma %*% a$Pip %*% t(a$XtP);

		a$ConditionNumber <- rcond(a$Regular);
		a$ConditionNumber <- ifelse(is.na(a$ConditionNumber), 0, a$ConditionNumber);
		a$IsRegular       <- (a$ConditionNumber > .Machine$double.eps);

		# When matrix is non-singular,
		# then this code calculates inverse matrix, matrix of regression coeficients and generalized regression estimator of the total
		if ( a$IsRegular ) {
			a$Inv <- solve(a$Regular);

			# [Vzorec 77]
			a$Beta   <- a$Inv %*% a$XtP %*% a$Sigma %*% a$Pip %*% t(a$YtP);
			a$GBeta  <- a$Inv %*% a$XtP %*% a$Sigma;

			# [Vzorec 68]
			a$reg <- t(a$Delta) %*% a$Beta;
			a$total <- ( a$ty + a$reg )[1,1];
		}
		else {
			a$Inv   <- NA;
			a$Beta  <- NA;
			a$GBeta <- NA;
			a$reg   <- NA;
			a$total <- NA;
		}
		a$string_beta <- paste(c(a$Beta), collapse = ",");

		########################################################################################
		# Check sums

		a$sum_ldsity_d 	<- sum(a$clusters[a$clusters$insideP,]$ytD);
		a$sum_ldsity_p 	<- sum(a$clusters[a$clusters$insideP,]$ytP);
		a$sum_sweights_d	<- sum(a$clusters[a$clusters$insideD,]$sigma);
		a$sum_sweights_p	<- sum(a$clusters[a$clusters$insideP,]$sigma);
		a$sum_pix_d		<- sum(a$clusters[a$clusters$insideD,]$pix);
		a$sum_pix_p		<- sum(a$clusters[a$clusters$insideP,]$pix);
		a$sum_gbeta 	<- sum(a$GBeta);

		for ( stratum in sort(unique(a$clusters[a$clusters$insideD,]$stratum_id)) ) {
			a$strata <- rbind(a$strata, data.frame(
				stratum_id         = stratum,
				nf  			 = fnClusterCount(data = a$data, cell = NA, stratum = stratum),
				wf 			 = fnRelativeWeightsSum(data = a$data, cell = NA, stratum = stratum),
				sum_ldsity_d       = sum(a$clusters[a$clusters$insideD & a$clusters$stratum_id == stratum,]$ytD),
				sum_ldsity_p       = sum(a$clusters[a$clusters$insideP & a$clusters$stratum_id == stratum,]$ytP),
				sum_ldsity_res_d   = NA,
				sum_ldsity_res_p   = NA,
				sum_sweights_d     = sum(a$clusters[a$clusters$insideD & a$clusters$stratum_id == stratum,]$chi),
				sum_sweights_p     = sum(a$clusters[a$clusters$insideP & a$clusters$stratum_id == stratum,]$chi),
				sum_pix_d          = sum(a$clusters[a$clusters$insideD & a$clusters$stratum_id == stratum,]$pix),
				sum_pix_p          = sum(a$clusters[a$clusters$insideP & a$clusters$stratum_id == stratum,]$pix) ));
		}

		########################################################################################
		# Length of time for estimate computation

		a$time_end <- Sys.time();
		a$est_time <- round(difftime(a$time_end, a$time_start, units="secs"), 3);

		########################################################################################

		if (verbose) {
			cat(paste("\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste("estimate_id:             ", a$estimate_id,  	          "\n"));
			cat(paste("estimate_name:           ", a$estimate_name,	          "\n"));
			cat(paste("cell_id:                 ", a$cell_id,      	          "\n"));
			cat(paste("cell_name:               ", a$cell_name,    	          "\n"));
			cat(paste("param_id:                ", a$param_id,      	          "\n"));
			cat(paste("param_name:              ", a$param_name,    	          "\n"));
			cat(paste("var_id:                  ", a$var_id,                      "\n"));
			cat(paste("var_name:                ", a$var_name,                    "\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste("sum_ldsity_d:            ", a$sum_ldsity_d, 	          "\n"));
			cat(paste("sum_ldsity_d_plus:       ", a$sum_ldsity_p,                "\n"));
			cat(paste("sum_sweights_d:          ", a$sum_sweights_d,              "\n"));
			cat(paste("sum_sweights_d_plus:     ", a$sum_sweights_p,              "\n"));
			cat(paste("sum_pix_d:               ", a$sum_pix_d,                   "\n"));
			cat(paste("sum_pix_d_plus:          ", a$sum_pix_p,                   "\n"));
			cat(paste("sum_gbeta:               ", a$sum_gbeta,                   "\n"));
			cat(paste("1stph_est:               ", a$ty,                          "\n"));
			cat(paste("reg_part:                ", a$reg,                         "\n"));
			cat(paste("Delta:                   ", a$string_delta,                "\n"));
			cat(paste("Beta:                    ", a$string_beta,                 "\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste("total:                   ", a$total,        	          "\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste(a$est_time, "seconds\n"));
			cat(paste("\n"));
		}
		else {
			if (inList) { return(a); }
			else {
				return(
					data.frame(
						cell_id   = a$cell_id,
						cell_name = a$cell_name,
						total     = a$total)
				);
			}
		}
	}


#	Examples:
																		#			total
#	fnGregTotalPointEst(data = NFiestaData, estimate = 533, verbose = TRUE);	      			# PLO27: 		55284.4933844272  ha
#	fnGregTotalPointEst(data = NFiestaData, estimate = 533, synthetic = TRUE, verbose = TRUE);	      # PLO27: 		55284.4933844272  ha

#	fnGregTotalPointEst(data = NFiestaData, estimate = 534, verbose = TRUE);					# PLO27: 		 1783.37075433636 ha
#	fnGregTotalPointEst(data = NFiestaData, estimate = 534, synthetic = TRUE, verbose = TRUE);		# PLO27: 		 1783.37075433636 ha

#	fnGregTotalPointEst(data = NFiestaData, estimate = 699, verbose = TRUE);					# PLO27: 		57067.8641387635  ha
#	fnGregTotalPointEst(data = NFiestaData, estimate = 699, synthetic = TRUE, verbose = TRUE);		# PLO27: 		57067.8641387636  ha

#	fnGregTotalPointEst(data = NFiestaData, estimate = 697, verbose = TRUE);					# PLO27/MS: 	54800.6625928595  ha
#	fnGregTotalPointEst(data = NFiestaData, estimate = 697, synthetic = TRUE, verbose = TRUE);		# PLO27/MS: 	50617.7518109216  ha

#	fnGregTotalPointEst(data = NFiestaData, estimate = 698, verbose = TRUE);					# PLO27/MS: 	 2024.60820297128 ha
#	fnGregTotalPointEst(data = NFiestaData, estimate = 698, synthetic = TRUE, verbose = TRUE);		# PLO27/MS: 	 4110.20246957992 ha

#	fnGregTotalPointEst(data = NFiestaData, estimate = 781, verbose = TRUE);					# PLO27/MS: 	56825.2707958308  ha
#	fnGregTotalPointEst(data = NFiestaData, estimate = 781, synthetic = TRUE, verbose = TRUE);		# PLO27/MS: 	54727.9542805015  ha

#	fnGregTotalPointEst(data = NFiestaData, estimate = 655, verbose = TRUE);					# Cell 109/MS: 	18917.2012831264  ha
#	fnGregTotalPointEst(data = NFiestaData, estimate = 655, synthetic = TRUE, verbose = TRUE);		# Cell 109/MS: 	18872.468983498   ha

#	fnGregTotalPointEst(data = NFiestaData, estimate = 656, verbose = TRUE);					# Cell 109/MS: 	 2076.70523405545 ha
#	fnGregTotalPointEst(data = NFiestaData, estimate = 656, synthetic = TRUE, verbose = TRUE);		# Cell 109/MS: 	 1532.45977641992 ha

#	fnGregTotalPointEst(data = NFiestaData, estimate = 760, verbose = TRUE);					# Cell 109/MS: 	20993.9065171818  ha
#	fnGregTotalPointEst(data = NFiestaData, estimate = 760, synthetic = TRUE, verbose = TRUE);		# Cell 109/MS: 	20404.9287599178  ha

#	fnGregTotalPointEst(data = NFiestaData, estimate = 563, verbose = TRUE);					# Cell 27: 	      81398.9789896616  ha
#	fnGregTotalPointEst(data = NFiestaData, estimate = 563, synthetic = TRUE, verbose = TRUE);		# Cell 27: 	      82294.0925153734  ha

#	fnGregTotalPointEst(data = NFiestaData, estimate = 564, verbose = TRUE);					# Cell 27: 	       7766.69636314847 ha
#	fnGregTotalPointEst(data = NFiestaData, estimate = 564, synthetic = TRUE, verbose = TRUE);		# Cell 27: 	       6784.8233658319  ha


	####################################################################################################
	# [68]+[71]  [ty]+[Vty]	Generalized regression estimator of the total (point estimate + variance estimate)

	fnGregTotalEst <- function (data, estimate, synthetic = FALSE, verbose = FALSE, inList = FALSE)
	{
		# 	Function parameters:
		#	data      <- NFiestaData;			# Input data (list of data.frames obtained by function fnLoadData)
		#	estimate  <- 563;					# Estimate identifier
		#	synthetic <- TRUE;
		#	verbose   <- FALSE;				# Boolean - TRUE|FALSE - function prints (does not print) its results on R console and returns NULL
		#	inList    <- FALSE;				# Boolean - TRUE - function returns (does not return) all partial results in list object for testing nfiesta system
										#	    - FALSE (default) - function returns only main result (single-phase estimation of the total and variance) in data.frame object

		#	rm(data, estimate, verbose, synthetic, inList);
		#	rm(fnVariabilitySumA, fnVariabilitySumB);
		#	rm(a, phiLdsity, phiPwsity);

		########################################################################################

		fnVariabilitySumA <- function(ldsity, idsity)
		{
			# rm (a,result);
			a 	 <- merge(ldsity, idsity, by = "cluster_cid");
			a$val  <- (a$yt/a$pix)^2;
			result <- sum(a[a$inside,]$val);
			return(result);
			# Function returns first part of the sum in variance estimation [Equation number 30]
		}

		fnVariabilitySumB <- function(ldsity, pwsity)
		{
			# rm (b,result);
			b <- pwsity;
			b <- b[b$inB,];

			# This code calculates inner sum of the second part of variance estimation (if there is some cluster pair that enters in calculation)
			if (nrow(b) != 0) {
				b <- aggregate(b$component, by = list(b$clusterA), FUN = sum);
				names(b) = c("cluster_cid", "val");
				b <- merge (b, ldsity, by = "cluster_cid");
			}

			# This code calculates outer sum of the second part of variance estimation
			result <- sum(b[b$inside,]$val);

			return (result);
			# Function returns second part of the sum in variance estimation [Equation number 30]
		}

		########################################################################################
		# Cluster level residuals etD for estimation cell
		# Cluster level residuals etP for parametrization area
		# Corresponding density phi

		# head(result$clusters);

		a <- fnGregTotalPointEst(data = data, estimate = estimate, synthetic = synthetic, verbose = FALSE, inList = TRUE);

		if ( a$IsRegular )
		{
			a$clusters$etP <- 0;
			a$clusters$etD <- 0;
			a$clusters$phi <- 0;

			# [Equation number 74]
			a$clusters[a$clusters$insideP,]$etD  <- a$clusters[a$clusters$insideP,]$ytD - (t(a$XtD) %*% a$Beta)[,1];

			# [Equation number 75]
			a$clusters[a$clusters$insideP,]$etP  <- a$clusters[a$clusters$insideP,]$ytP - (t(a$XtP) %*% a$Beta)[,1];

			# [Equation number 73]
			if (!synthetic) {
				a$clusters[a$clusters$insideP,]$phi  <- a$clusters[a$clusters$insideP,]$ItD * a$clusters[a$clusters$insideP,]$etD +
											((t(a$Delta) %*% a$GBeta)[1,]) *  a$clusters[a$clusters$insideP,]$etP;
			}
			else {
				a$clusters[a$clusters$insideP,]$phi  <- rep(0, length(a$clusters[a$clusters$insideP,]$ItD)) * a$clusters[a$clusters$insideP,]$etD +
											((t(a$Delta) %*% a$GBeta)[1,]) *  a$clusters[a$clusters$insideP,]$etP;
			}

		########################################################################################
		# Variance estimate

			phiLdsity <- data.frame(
						cluster_cid = a$clusters$cluster_cid,
						yt          = a$clusters$phi,
						inside      = a$clusters$insideP);

			phiPwsity <- fnPairwiseInclusionDensity(ldsity = phiLdsity, idsity = a$idsity);

			# [Equation number 71]
			a$sum_var_a  <- fnVariabilitySumA(phiLdsity, a$idsity);
			a$sum_var_b  <- fnVariabilitySumB(phiLdsity ,phiPwsity);
			a$var		 <- a$sum_var_a + a$sum_var_b;
		}
		else {

			a$clusters$etD	<- NA;
			a$clusters$etP	<- NA;
			a$clusters$phi	<- NA;

			a$sum_var_a  	<- NA;
			a$sum_var_b  	<- NA;
			a$var			<- NA;
		}

		########################################################################################
		# Check sums

			a$sum_et_d 	<- sum(a$clusters$etD);
			a$sum_et_p 	<- sum(a$clusters$etP);
			a$sum_phi	<- sum(a$clusters$phi);

			for ( stratum in sort(unique(a$clusters[a$clusters$insideD,]$stratum_id)) ) {
				a$strata[a$strata$stratum_id == stratum,]$sum_ldsity_res_d  <- sum(a$clusters[a$clusters$insideD & a$clusters$stratum_id == stratum,]$etD);
				a$strata[a$strata$stratum_id == stratum,]$sum_ldsity_res_p  <- sum(a$clusters[a$clusters$insideP & a$clusters$stratum_id == stratum,]$etP);
			}

		########################################################################################
		# Length of time for estimate computation

		a$time_end <- Sys.time();
		a$est_time <- round(difftime(a$time_end, a$time_start, units="secs"), 3);

		########################################################################################

		if (verbose) {
			cat(paste("\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste("estimate_id:             ",   a$estimate_id,  	          "\n"));
			cat(paste("estimate_name:           ",   a$estimate_name,	          "\n"));
			cat(paste("cell_id:                 ",   a$cell_id,      	          "\n"));
			cat(paste("cell_name:               ",   a$cell_name,    	          "\n"));
			cat(paste("param_id:                ",   a$param_id,      	          "\n"));
			cat(paste("param_name:              ",   a$param_name,    	          "\n"));
			cat(paste("var_id:                  ",   a$var_id,                    "\n"));
			cat(paste("var_name:                ",   a$var_name,                  "\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste("sum_ldsity_d:            ",   a$sum_ldsity_d, 	          "\n"));
			cat(paste("sum_ldsity_d_plus:       ",   a$sum_ldsity_p,              "\n"));
			cat(paste("sum_sweights_d:          ",   a$sum_sweights_d,            "\n"));
			cat(paste("sum_sweights_d_plus:     ",   a$sum_sweights_p,            "\n"));
			cat(paste("sum_pix_d:               ",   a$sum_pix_d,                 "\n"));
			cat(paste("sum_pix_d_plus:          ",   a$sum_pix_p,                 "\n"));
			cat(paste("sum_gbeta:               ",   a$sum_gbeta,                 "\n"));
			cat(paste("sum_et_d                 ",   a$sum_et_d,                  "\n"));
			cat(paste("sum_et_d_plus            ",   a$sum_et_p,                  "\n"));
			cat(paste("sum_phi                  ",   a$sum_phi,                   "\n"));
			cat(paste("sum_var_a                ",   a$sum_var_a,                 "\n"));
			cat(paste("sum_var_b                ",   a$sum_var_b,                 "\n"));
			cat(paste("1stph_est:               ",   a$ty,                        "\n"));
			cat(paste("reg_part:                ",   a$reg,                       "\n"));
			cat(paste("Delta:                   ",   a$string_delta,              "\n"));
			cat(paste("Beta:                    ",   a$string_beta,               "\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste("total:                   ",   a$total,        	          "\n"));
			cat(paste("variance:                ",   a$var,        	          "\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste(a$est_time, "seconds\n"));
			cat(paste("\n"));
		}
		else {
			if (inList) { return(a); }
			else {
				return(
					data.frame(
						cell_id   = a$cell_id,
						cell_name = a$cell_name,
						total     = a$total,
						var       = a$val)
				);
			}
		}
	}


#	Examples:
																#			total	     		     variance
#	fnGregTotalEst(data = NFiestaData, estimate = 533, verbose = TRUE);				# PLO27: 		55284.4933844272  ha | 956019.073091122  ha2
#	fnGregTotalEst(data = NFiestaData, estimate = 533, synthetic = TRUE, verbose = TRUE);				55284.4933844272  ha | 956019.073091122  ha2

#	fnGregTotalEst(data = NFiestaData, estimate = 534, verbose = TRUE);				# PLO27: 		 1783.37075433636 ha | 770983.123460582  ha2
#	fnGregTotalEst(data = NFiestaData, estimate = 534, synthetic = TRUE, verbose = TRUE);	                   1783.37075433636 ha | 770983.123460582  ha2

#	fnGregTotalEst(data = NFiestaData, estimate = 699, verbose = TRUE);				# PLO27: 		57067.8641387635  ha | 197371.679605909  ha2
#	fnGregTotalEst(data = NFiestaData, estimate = 699, synthetic = TRUE, verbose = TRUE);				57067.8641387636  ha | 197371.679605909  ha2

#	fnGregTotalEst(data = NFiestaData, estimate = 697, verbose = TRUE);				# PLO27/MS: 	54800.6625928595  ha | 910790.841460867  ha2
#	fnGregTotalEst(data = NFiestaData, estimate = 697, synthetic = TRUE, verbose = TRUE);				50617.7518109216  ha | 223592.090802713  ha2

#	fnGregTotalEst(data = NFiestaData, estimate = 698, verbose = TRUE);				# PLO27/MS: 	 2024.60820297128 ha | 663959.843241844  ha2
#	fnGregTotalEst(data = NFiestaData, estimate = 698, synthetic = TRUE, verbose = TRUE);				 4110.20246957992 ha | 140832.618661824  ha2

#	fnGregTotalEst(data = NFiestaData, estimate = 781, verbose = TRUE);				# PLO27/MS: 	56825.2707958308  ha | 194305.192070398  ha2
#	fnGregTotalEst(data = NFiestaData, estimate = 781, synthetic = TRUE, verbose = TRUE);				54727.9542805015  ha |  97886.1845067352 ha2

#	fnGregTotalEst(data = NFiestaData, estimate = 655, verbose = TRUE);				# Cell 109/MS: 	18917.2012831264  ha | 849685.088990821  ha2
#	fnGregTotalEst(data = NFiestaData, estimate = 655, synthetic = TRUE, verbose = TRUE);				18872.468983498   ha |  31081.9439917585 ha2

#	fnGregTotalEst(data = NFiestaData, estimate = 656, verbose = TRUE);				# Cell 109/MS: 	 2076.70523405545 ha | 752980.458711493  ha2
#	fnGregTotalEst(data = NFiestaData, estimate = 656, synthetic = TRUE, verbose = TRUE);				 1532.45977641992 ha |  19577.3989578275 ha2

#	fnGregTotalEst(data = NFiestaData, estimate = 760, verbose = TRUE);				# Cell 109/MS: 	20993.9065171818  ha | 469623.899859317  ha2
#	fnGregTotalEst(data = NFiestaData, estimate = 760, synthetic = TRUE, verbose = TRUE);				20404.9287599178  ha |  13607.3368851398 ha2

#	fnGregTotalEst(data = NFiestaData, estimate = 563, verbose = TRUE);				# Cell  27: 	 81398.9789896616 ha | 2448899.4739955   ha2
#	fnGregTotalEst(data = NFiestaData, estimate = 563, synthetic = TRUE, verbose = TRUE);				 82294.0925153734 ha | 2353628.68496075  ha2

#	fnGregTotalEst(data = NFiestaData, estimate = 564, verbose = TRUE);				# Cell  27: 	 7766.69636314847 ha | 1728504.5728029   ha2
#	fnGregTotalEst(data = NFiestaData, estimate = 564, synthetic = TRUE, verbose = TRUE);				 6784.8233658319  ha | 1676420.03534946  ha2


	####################################################################################################
	# [82] [R12] Ratio estimator (point estimate)

	fnRatioPointEst <- function(data, estimate, synthetic = FALSE, verbose = FALSE, inList = FALSE)
	{
		# 	Function parameters:
		#	data <- NFiestaData;				# Input data (list of data.frames obtained by function fnLoadData)
		#	estimate <- 1197;					# Estimate identifier
		#	verbose <- FALSE;					# Boolean - TRUE|FALSE - function prints (does not print) its results on R console and returns NULL
		#	inList  <- FALSE;					# Boolean - TRUE - function returns (does not return) all partial results in list object for testing nfiesta system
										#	    - FALSE (default) - function returns only main result (ratio estimator) in data.frame object

		#	rm(data, estimate, verbose, inList);
		#	rm(a, numData, denom, denomData);

		########################################################################################
		# Initialization of the list with partial results

		a			<- list();
		a$theta1		<- NA;			# Numerator - total estimator (list)
		a$theta2		<- NA;			# Denominator - total estimator (list)
		a$idsity		<- NA;			# Data.frame with cluster level inclusion densities
		a$residual		<- NA;			# Data.frame with cluster level values of residual variable z(x)
		a$sum_var_a		<- NA;			# First part of the sum in variance estimation  [Equation number 30]
		a$sum_var_b		<- NA;			# Second part of the sum in variance estimation [Equation number 30]
		a$estimate_id	<- NA;			# Estimate identifier
		a$time_start	<- NA;			# Time when estimate computation starts
		a$time_end		<- NA;			# Time when estimate computation ends
		a$est_time		<- NA;			# Length of time for estimate computation
		a$ratio		<- NA;			# Ratio estimator (point estimate)
		a$var			<- NA;			# Ratio estimator (variance)

		########################################################################################

		a$time_start	<- Sys.time();
		a$estimate_id	<- estimate;

		# Numerator data
		numData 		<- fnSelectData(data = data, estimate = a$estimate_id);
		if ( numData$Conf$type_id != 2 ) {
			stop( paste("Estimate type is not ratio estimate! ",
					"(est_id = ", a$estimate_id, ")", sep = ""));
		}

		# Denominator data
		denom			<- data$Conf[(data$Conf$total_id == numData$Conf$denom_id) & (data$Conf$type_id == 1),]$est_id;
		denomData 		<- fnSelectData(data = data, estimate = denom);
		if ( numData$Conf$cell_id != denomData$Conf$cell_id ) {
			stop( paste( "Estimation cell of total estimator in numerator have to be equal to ",
				       "estimation cell of total estimator in denominator! ",
					 "(est_id = ", a$estimate_id, ")", sep = "") );
		}

		########################################################################################
		# Ratio of single-phase estimator of the total (numerator) and single-phase estimator of the total (denominator)

		if ( (numData$Conf$phase_id == 1) & (denomData$Conf$phase_id == 1) ) {
			a$theta1 <- fnHtcTotalEst(data = data, estimate = estimate, verbose = FALSE, inList = TRUE);
			a$theta2 <- fnHtcTotalEst(data = data, estimate = denom, verbose = FALSE, inList = TRUE);

			if ( nrow(a$theta1$clusters) != nrow(a$theta2$clusters) ) {
				warning(paste("Numbers of clusters in numerator and denominator are different! ",
					"(estimate_id = ", estimate, ")", sep = ""));
			} else {
				if ( any(as.character(sort(a$theta1$clusters$cluster_cid)) !=
					   as.character(sort(a$theta2$clusters$cluster_cid))) ) {
					warning(paste("Sets of clusters in numerator and denominator are different! ",
						"(estimate_id = ", estimate, ")", sep = ""));
			}}

			if ( nrow(a$theta1$clusters[a$theta1$clusters$insideD,]) != nrow(a$theta2$clusters[a$theta2$clusters$insideD,]) ) {
				warning(paste("Numbers of clusters inside estimation cell in numerator and denominator are different! ",
						"(estimate_id = ", estimate, ")", sep = ""));
			} else {
				if ( any(as.character(sort(a$theta1$clusters[a$theta1$clusters$insideD,]$cluster_cid)) !=
					   as.character(sort(a$theta2$clusters[a$theta2$clusters$insideD,]$cluster_cid))) ) {
					warning(paste("Sets of clusters inside estimation cell in numerator and denominator are different! ",
						"(estimate_id = ", estimate, ")", sep = ""));
			}}

			a$idsity   <- a$theta1$idsity;
			a$residual <- merge(a$theta1$clusters, a$theta2$clusters, by = "cluster_cid", all = TRUE);

			# This code adds default zero values, if sets of clusters in numerator and denominator are different
			a$residual$ytD.x 		<- ifelse(is.na(a$residual$ytD.x),         0, a$residual$ytD.x);
			a$residual$ytD.y 		<- ifelse(is.na(a$residual$ytD.y),         0, a$residual$ytD.y);
			a$residual$insideD.x 	<- ifelse(is.na(a$residual$insideD.x), FALSE, a$residual$insideD.x);
			a$residual$insideD.y 	<- ifelse(is.na(a$residual$insideD.y), FALSE, a$residual$insideD.y);
			a$residual$phi.x 		<- ifelse(is.na(a$residual$phi.x),         0, a$residual$phi.x);
			a$residual$phi.y 		<- ifelse(is.na(a$residual$phi.y),         0, a$residual$phi.y);

			a$residual$insideD <- (a$residual$insideD.x & a$residual$insideD.y);
			a$residual         <- a$residual[,c("cluster_cid", "ytD.x", "ytD.y", "insideD.x", "insideD.y", "insideD", "phi.x", "phi.y")];
			names(a$residual)  <- c("cluster_cid", "ytD1", "ytD2", "insideD1", "insideD2", "insideD", "phi1", "phi2");
			a$residual$inside  <- a$residual$insideD;

		} else {

		########################################################################################
		# Ratio of generalized regression estimator of the total (numerator) and generalized regression estimator of the total (denominator)

		if  ( (numData$Conf$phase_id == 2) & (denomData$Conf$phase_id == 2) ) {
			a$theta1 <- fnGregTotalEst(data = data, estimate = estimate, synthetic = synthetic, verbose = FALSE, inList = TRUE);
			a$theta2 <- fnGregTotalEst(data = data, estimate = denom, synthetic = synthetic, verbose = FALSE, inList = TRUE);

			if ( nrow(a$theta1$clusters) != nrow(a$theta2$clusters) ) {
				warning(paste("Numbers of clusters in numerator and denominator are different! ",
					"(estimate_id = ", estimate, ")", sep = ""));
			} else {
				if ( any(as.character(sort(a$theta1$clusters$cluster_cid)) !=
					   as.character(sort(a$theta2$clusters$cluster_cid))) ) {
					warning(paste("Sets of clusters in numerator and denominator are different! ",
						"(estimate_id = ", estimate, ")", sep = ""));
			}}

			if ( nrow(a$theta1$clusters[a$theta1$clusters$insideD,]) != nrow(a$theta2$clusters[a$theta2$clusters$insideD,]) ) {
				warning(paste("Numbers of clusters inside estimation cell in numerator and denominator are different! ",
						"(estimate_id = ", estimate, ")", sep = ""));
			} else {
				if ( any(as.character(sort(a$theta1$clusters[a$theta1$clusters$insideD,]$cluster_cid)) !=
					   as.character(sort(a$theta2$clusters[a$theta2$clusters$insideD,]$cluster_cid))) ) {
					warning(paste("Sets of clusters inside estimation cell in numerator and denominator are different! ",
						"(estimate_id = ", estimate, ")", sep = ""));
			}}

			if ( nrow(a$theta1$clusters[a$theta1$clusters$insideP,]) != nrow(a$theta2$clusters[a$theta2$clusters$insideP,]) ) {
				warning(paste("Numbers of clusters inside parametrization area in numerator and denominator are different! ",
						"(estimate_id = ", estimate, ")", sep = ""));
			} else {
				if ( any(as.character(sort(a$theta1$clusters[a$theta1$clusters$insideP,]$cluster_cid)) !=
					   as.character(sort(a$theta2$clusters[a$theta2$clusters$insideP,]$cluster_cid))) ) {
					warning(paste("Sets of clusters inside parametrization area in numerator and denominator are different! ",
						"(estimate_id = ", estimate, ")", sep = ""));
			}}

			a$idsity   <- a$theta1$idsity;
			a$residual <- merge(a$theta1$clusters, a$theta2$clusters, by = "cluster_cid", all = TRUE);

			# This code adds default zero values, if sets of clusters in numerator and denominator are different
			a$residual$ytD.x 		<- ifelse(is.na(a$residual$ytD.x),         0, a$residual$ytD.x);
			a$residual$ytD.y 		<- ifelse(is.na(a$residual$ytD.y),         0, a$residual$ytD.y);
			a$residual$insideD.x 	<- ifelse(is.na(a$residual$insideD.x), FALSE, a$residual$insideD.x);
			a$residual$insideD.y 	<- ifelse(is.na(a$residual$insideD.y), FALSE, a$residual$insideD.y);
			a$residual$insideP.x 	<- ifelse(is.na(a$residual$insideP.x), FALSE, a$residual$insideP.x);
			a$residual$insideP.y 	<- ifelse(is.na(a$residual$insideP.y), FALSE, a$residual$insideP.y);
			a$residual$phi.x 		<- ifelse(is.na(a$residual$phi.x),         0, a$residual$phi.x);
			a$residual$phi.y 		<- ifelse(is.na(a$residual$phi.y),         0, a$residual$phi.y);

			a$residual$insideD <- (a$residual$insideD.x & a$residual$insideD.y);
			a$residual$insideP <- (a$residual$insideP.x & a$residual$insideP.y);
			a$residual         <- a$residual[,c("cluster_cid", "ytD.x", "ytD.y", "insideD.x", "insideD.y", "insideD", "insideP.x", "insideP.y", "insideP", "phi.x", "phi.y")];
			names(a$residual)  <- c("cluster_cid", "ytD1", "ytD2", "insideD1", "insideD2", "insideD", "insideP1", "insideP2", "insideP", "phi1", "phi2");
			a$residual$inside  <- a$residual$insideP;

		} else {

		########################################################################################
		# Ratio of single-phase estimator of the total (numerator) and generalized regression estimator of the total (denominator)

		if  ( (numData$Conf$phase_id == 1) & (denomData$Conf$phase_id == 2) ) {
			a$theta1 <- fnHtcTotalEst(data = data, estimate = estimate, verbose = FALSE, inList = TRUE);
			a$theta2 <- fnGregTotalEst(data = data, estimate = denom, synthetic = synthetic, verbose = FALSE, inList = TRUE);

			if ( !all( as.character(sort(a$theta1$clusters$cluster_cid)) %in%
				     as.character(sort(a$theta2$clusters$cluster_cid))) ) {
					warning(paste("Set of clusters in numerator (single-phase estimator) is not a subset ",
							  "of set of clusters in denominator (regression estimator)! ",
						        "(estimate_id = ", estimate, ")", sep = ""));
			}

			if ( nrow(a$theta1$clusters[a$theta1$clusters$insideD,]) != nrow(a$theta2$clusters[a$theta2$clusters$insideD,]) ) {
				warning(paste("Numbers of clusters inside estimation cell in numerator and denominator are different! ",
						"(estimate_id = ", estimate, ")", sep = ""));
			} else {
				if ( any( as.character(sort(a$theta1$clusters[a$theta1$clusters$insideD,]$cluster_cid)) !=
					    as.character(sort(a$theta2$clusters[a$theta2$clusters$insideD,]$cluster_cid)))  ) {
					warning(paste("Sets of clusters inside estimation cell in numerator and denominator are different! ",
						"(estimate_id = ", estimate, ")", sep = ""));
			}}

			a$idsity   <- a$theta2$idsity;
			a$residual <- merge(a$theta1$clusters, a$theta2$clusters, by = "cluster_cid", all = TRUE);

			# This code adds default zero values, if sets of clusters in numerator and denominator are different
			a$residual$ytD.x 		<- ifelse(is.na(a$residual$ytD.x),         0, a$residual$ytD.x);
			a$residual$ytD.y 		<- ifelse(is.na(a$residual$ytD.y),         0, a$residual$ytD.y);
			a$residual$insideD.x 	<- ifelse(is.na(a$residual$insideD.x), FALSE, a$residual$insideD.x);
			a$residual$insideD.y 	<- ifelse(is.na(a$residual$insideD.y), FALSE, a$residual$insideD.y);
			a$residual$insideP 	<- ifelse(is.na(a$residual$insideP),   FALSE, a$residual$insideP);
			a$residual$phi.x 		<- ifelse(is.na(a$residual$phi.x),         0, a$residual$phi.x);
			a$residual$phi.y 		<- ifelse(is.na(a$residual$phi.y),         0, a$residual$phi.y);

			a$residual$insideD <- (a$residual$insideD.x & a$residual$insideD.y);
			a$residual         <- a$residual[,c("cluster_cid", "ytD.x", "ytD.y", "insideD.x", "insideD.y", "insideD", "insideP", "phi.x", "phi.y")];
			names(a$residual)  <- c("cluster_cid", "ytD1", "ytD2", "insideD1", "insideD2", "insideD", "insideP", "phi1", "phi2");
			a$residual$inside  <- a$residual$insideP;

		} else {

		########################################################################################
		# Ratio of generalized regression estimator of the total (numerator) and single-phase estimator of the total (denominator)

		if  ( (numData$Conf$phase_id == 2) & (denomData$Conf$phase_id == 1) ) {
			a$theta1 <- fnGregTotalEst(data = data, estimate = estimate, synthetic = synthetic, verbose = FALSE, inList = TRUE);
			a$theta2 <- fnHtcTotalEst(data = data, estimate = denom, verbose = FALSE, inList = TRUE);

			if ( !all( as.character(sort(a$theta2$clusters$cluster_cid)) %in%
				     as.character(sort(a$theta1$clusters$cluster_cid))) ) {
					warning(paste("Set of clusters in denominator (regression estimator) is not a subset ",
							  "of set of clusters in numerator (single-phase estimator)! ",
						        "(estimate_id = ", estimate, ")", sep = ""));
			}

			if ( nrow(a$theta1$clusters[a$theta1$clusters$insideD,]) != nrow(a$theta2$clusters[a$theta2$clusters$insideD,]) ) {
				warning(paste("Numbers of clusters inside estimation cell in numerator and denominator are different! ",
						"(estimate_id = ", estimate, ")", sep = ""));
			} else {
				if ( any( as.character(sort(a$theta1$clusters[a$theta1$clusters$insideD,]$cluster_cid)) !=
					    as.character(sort(a$theta2$clusters[a$theta2$clusters$insideD,]$cluster_cid))) ) {
					warning(paste("Sets of clusters inside estimation cell in numerator and denominator are different! ",
						"(estimate_id = ", estimate, ")", sep = ""));
			}}

			a$idsity   <- a$theta1$idsity;
			a$residual <- merge(a$theta1$clusters, a$theta2$clusters, by = "cluster_cid", all = TRUE);

			# This code adds default zero values, if sets of clusters in numerator and denominator are different
			a$residual$ytD.x 		<- ifelse(is.na(a$residual$ytD.x),         0, a$residual$ytD.x);
			a$residual$ytD.y 		<- ifelse(is.na(a$residual$ytD.y),         0, a$residual$ytD.y);
			a$residual$insideD.x 	<- ifelse(is.na(a$residual$insideD.x), FALSE, a$residual$insideD.x);
			a$residual$insideD.y 	<- ifelse(is.na(a$residual$insideD.y), FALSE, a$residual$insideD.y);
			a$residual$insideP 	<- ifelse(is.na(a$residual$insideP),   FALSE, a$residual$insideP);
			a$residual$phi.x 		<- ifelse(is.na(a$residual$phi.x),         0, a$residual$phi.x);
			a$residual$phi.y 		<- ifelse(is.na(a$residual$phi.y),         0, a$residual$phi.y);

			a$residual$insideD <- (a$residual$insideD.x & a$residual$insideD.y);
			a$residual         <- a$residual[,c("cluster_cid", "ytD.x", "ytD.y", "insideD.x", "insideD.y", "insideD", "insideP", "phi.x", "phi.y")];
			names(a$residual)  <- c("cluster_cid", "ytD1", "ytD2", "insideD1", "insideD2", "insideD", "insideP", "phi1", "phi2");
			a$residual$inside  <- a$residual$insideP;

		########################################################################################
		# Not defined values of estimate phase identifier

		} else {
		if ( !(numData$Conf$phase_id %in% c(1,2)) ) {
			stop( paste ("Value of estimate phase identifier in numerator is not defined!",
				       "(estimate_id = ", estimate, ")", sep = ""));
		} else {
		if ( !(denomData$Conf$phase_id %in% c(1,2)) ) {
			stop( paste ("Value of estimate phase identifier in denominator is not defined!",
				       "(estimate_id = ", estimate, ")", sep = ""));
		}}}}}}

		########################################################################################
		# Calculation of ratio estimator and residual variable z(x)

		if ( !(is.na(a$theta1$total) | is.na(a$theta2$total)) ) {
			if (a$theta2$total != 0) {

				# [Equation number 82]
				a$ratio  <- a$theta1$total/a$theta2$total;

				# [Equations number 85, 86, 87, 88]
				a$residual$z <- a$residual$phi1 - (a$ratio * a$residual$phi2);

			}
			else {
				# Division by zero is not allowed
				a$ratio <- NA;
				a$residual$z <- NA;
			}
		}
		else {
			# NA value of total estimator in numerator or denominator is not allowed
			a$ratio <- NA;
			a$residual$z <- NA;
		}

		########################################################################################
		# Length of time for estimate computation

		a$time_end <- Sys.time();
		a$est_time <- round(difftime(a$time_end, a$time_start, units="secs"), 3);

		########################################################################################

		if (verbose) {
			cat(paste("\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste("estimate_id:             ",   a$theta1$estimate_id,        "\n"));
			cat(paste("estimate_name:           ",   a$theta1$estimate_name,      "\n"));
			cat(paste("cell_id:                 ",   a$theta1$cell_id,            "\n"));
			cat(paste("cell_name:               ",   a$theta1$cell_name,          "\n"));
			cat(paste("var_id:                  ",   a$theta1$var_id,             "\n"));
			cat(paste("var_name:                ",   a$theta1$var_name,           "\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste("denominator_id:          ",   a$theta2$estimate_id,        "\n"));
			cat(paste("denominator_name:        ",   a$theta2$estimate_name,      "\n"));
			cat(paste("denominator_var_id:      ",   a$theta2$var_id,             "\n"));
			cat(paste("denominator_var_name:    ",   a$theta2$var_name,           "\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste("numerator:               ",   a$theta1$total,              "\n"));
			cat(paste("denominator:             ",   a$theta2$total,              "\n"));
			cat(paste("ratio:                   ",   a$ratio,                     "\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste(a$est_time, "seconds\n"));
			cat(paste("\n"));
		}
		else {
			if (inList) { return(a); }
			else {
				return(
					data.frame(
						cell_id     = a$theta1$cell_id,
						cell_name   = a$theta1$cell_name,
						numerator   = a$theta1$total,
						denominator = a$theta2$total,
						ratio       = a$ratio)
				);
			}
		}
	}


#	Examples:

#	1stph/1stph														#		      	 numerator	            denominator           ratio
#	fnRatioPointEst(data = NFiestaData, estimate =  305, verbose = TRUE);				# PLO 27:	 	 49552.7982017622  ha | 64738.3331345603 ha | 0.765432098765432
#	fnRatioPointEst(data = NFiestaData, estimate =  306, verbose = TRUE);  	 			# PLO 27:	  	  1598.47736134717 ha | 64738.3331345603 ha | 0.0246913580246914
#	fnRatioPointEst(data = NFiestaData, estimate =  307, verbose = TRUE);				# PLO 27:		 51151.2755631094  ha | 64738.3331345603 ha | 0.790123456790124
#	fnRatioPointEst(data = NFiestaData, estimate =  491, verbose = TRUE);				# Cell 109:	 	 17982.8703151556  ha | 62376.2383997578 ha | 0.288296806227826
#	fnRatioPointEst(data = NFiestaData, estimate =  492, verbose = TRUE);				# Cell 109:	  	  2000.83680223921 ha | 62376.2383997578 ha | 0.0320769070654152
#	fnRatioPointEst(data = NFiestaData, estimate =  493, verbose = TRUE);				# Cell 109:	 	 19983.7071173949  ha | 62376.2383997578 ha | 0.320373713293241

#	1stph/2ndph
#	fnRatioPointEst(data = NFiestaData, estimate =  782, verbose = TRUE);				# PLO 27:		49552.7982017622   ha | 57067.8641387635 ha | 0.868313523724525
#	fnRatioPointEst(data = NFiestaData, estimate =  783, verbose = TRUE);				# PLO 27:		 1598.47736134717  ha | 57067.8641387635 ha | 0.0280101136685331
#	fnRatioPointEst(data = NFiestaData, estimate =  904, verbose = TRUE);				# Cell 109:		17982.8703151556   ha | 20993.9065171818 ha | 0.856575706881332
#	fnRatioPointEst(data = NFiestaData, estimate =  905, verbose = TRUE);				# Cell 109:		 2000.83680223921  ha | 20993.9065171818 ha | 0.0953055973933049

#	fnRatioPointEst(data = NFiestaData, estimate =  782, synthetic = TRUE, verbose = TRUE);	# PLO 27:		49552.7982017622   ha | 57067.8641387636 ha | 0.868313523724524
#	fnRatioPointEst(data = NFiestaData, estimate =  783, synthetic = TRUE, verbose = TRUE);	# PLO 27:		 1598.47736134717  ha | 57067.8641387636 ha | 0.028010113668533
#	fnRatioPointEst(data = NFiestaData, estimate =  904, synthetic = TRUE, verbose = TRUE);	# Cell 109:		17982.8703151556   ha | 20404.9287599178 ha | 0.881300323404218
#	fnRatioPointEst(data = NFiestaData, estimate =  905, synthetic = TRUE, verbose = TRUE);	# Cell 109:		 2000.83680223921  ha | 20404.9287599178 ha | 0.0980565443663557

#	2ndph/1stph
#	fnRatioPointEst(data = NFiestaData, estimate =  948, verbose = TRUE);				# PLO 27:		55284.4933844272   ha | 64738.3331345603 ha | 0.85396844045269
#	fnRatioPointEst(data = NFiestaData, estimate =  949, verbose = TRUE);				# PLO 27:		 1783.37075433636  ha | 64738.3331345603 ha | 0.0275473690468609
#	fnRatioPointEst(data = NFiestaData, estimate = 1173, verbose = TRUE);				# Cell 109:		18917.2012831264   ha | 62376.2383997578 ha | 0.303275762829581
#	fnRatioPointEst(data = NFiestaData, estimate = 1174, verbose = TRUE);				# Cell 109:		 2076.70523405545  ha | 62376.2383997578 ha |0.0332932104809885

#	fnRatioPointEst(data = NFiestaData, estimate =  948, synthetic = TRUE, verbose = TRUE);	# PLO 27:		55284.4933844272   ha | 64738.3331345603 ha | 0.853968440452691
#	fnRatioPointEst(data = NFiestaData, estimate =  949, synthetic = TRUE, verbose = TRUE);	# PLO 27:		 1783.37075433636  ha | 64738.3331345603 ha | 0.0275473690468609
#	fnRatioPointEst(data = NFiestaData, estimate = 1173, synthetic = TRUE, verbose = TRUE);	# Cell 109:		18872.468983498    ha | 62376.2383997578 ha | 0.302558625971444
#	fnRatioPointEst(data = NFiestaData, estimate = 1174, synthetic = TRUE, verbose = TRUE);	# Cell 109:		 1532.45977641992  ha | 62376.2383997578 ha | 0.0245680056337906

#	2ndph/2ndph
#	fnRatioPointEst(data = NFiestaData, estimate = 1197, verbose = TRUE);				# PLO 27:		55284.4933844272   ha | 57067.8641387635 ha | 0.96875
#	fnRatioPointEst(data = NFiestaData, estimate = 1198, verbose = TRUE);				# PLO 27:		 1783.37075433636  ha | 57067.8641387635 ha | 0.03125
#	fnRatioPointEst(data = NFiestaData, estimate = 1455, verbose = TRUE);				# Cell 109:		18917.2012831264   ha | 20993.9065171818 ha | 0.901080571528894
#	fnRatioPointEst(data = NFiestaData, estimate = 1456, verbose = TRUE);				# Cell 109:		 2076.70523405545  ha | 20993.9065171818 ha | 0.098919428471106

#	fnRatioPointEst(data = NFiestaData, estimate = 1197, synthetic = TRUE, verbose = TRUE);	# PLO 27:		55284.4933844272   ha | 57067.8641387636 ha | 0.96875
#	fnRatioPointEst(data = NFiestaData, estimate = 1198, synthetic = TRUE, verbose = TRUE);	# PLO 27:		 1783.37075433636  ha | 57067.8641387636 ha | 0.0312499999999999
#	fnRatioPointEst(data = NFiestaData, estimate = 1455, synthetic = TRUE, verbose = TRUE);	# Cell 109:		18872.468983498    ha | 20404.9287599178 ha | 0.924897567913584
#	fnRatioPointEst(data = NFiestaData, estimate = 1456, synthetic = TRUE, verbose = TRUE);	# Cell 109:		 1532.45977641992  ha | 20404.9287599178 ha | 0.0751024320864175


	####################################################################################################
	# [89] [R12],[VR12]  Ratio estimator (point estimate + variance estimate)

	fnRatioEst <- function(data, estimate, synthetic = FALSE, verbose = FALSE, inList = FALSE)
	{
		# 	Function parameters:
		#	data     <- NFiestaData;			# Input data (list of data.frames obtained by function fnLoadData)
		#	estimate <- 782;					# Estimate identifier
		#	verbose  <- FALSE;				# Boolean - TRUE|FALSE - function prints (does not print) its results on R console and returns NULL
		#	inList   <- FALSE;				# Boolean - TRUE - function returns (does not return) all partial results in list object for testing nfiesta system
										#	    - FALSE (default) - function returns only main result (ratio estimator + variance) in data.frame object

		#	rm(data, estimate, verbose, inList);
		#	rm(fnVariabilitySumA, fnVariabilitySumB);
		#	rm(a);

		########################################################################################

		fnVariabilitySumA <- function(ldsity, idsity)
		{
			# rm (a,result);
			a 	 <- merge(ldsity, idsity, by = "cluster_cid");
			a$val  <- (a$yt/a$pix)^2;
			result <- sum(a[a$inside,]$val);
			return(result);
			# Function returns first part of the sum in variance estimation [Equation number 30]
		}

		fnVariabilitySumB <- function(ldsity, pwsity)
		{
			# rm (b,result);
			b <- pwsity;
			b <- b[b$inB,];

			# This code calculates inner sum of the second part of variance estimation (if there is some cluster pair that enters in calculation)
			if (nrow(b) != 0) {
				b <- aggregate(b$component, by = list(b$clusterA), FUN = sum);
				names(b) = c("cluster_cid", "val");
				b <- merge (b, ldsity, by = "cluster_cid");
			}

			# This code calculates outer sum of the second part of variance estimation
			result <- sum(b[b$inside,]$val);

			return (result);
			# Function returns second part of the sum in variance estimation [Equation number 30]
		}

		########################################################################################

		a <- fnRatioPointEst(data = data, estimate = estimate, synthetic = synthetic, verbose = FALSE, inList = TRUE);

		if ( !is.na(a$ratio) ) {
			a$var_sum_a <- fnVariabilitySumA(
						ldsity = data.frame(cluster_cid = a$residual$cluster_cid, yt = a$residual$z, inside = a$residual$inside),
						idsity = a$idsity);

			a$var_sum_b <- fnVariabilitySumB(
						ldsity = data.frame(cluster_cid = a$residual$cluster_cid, yt = a$residual$z, inside = a$residual$inside),
						pwsity = fnPairwiseInclusionDensity(
							ldsity = data.frame(cluster_cid = a$residual$cluster_cid, yt = a$residual$z, inside = a$residual$inside),
							idsity = a$idsity) );

			a$var 		<- (1/(a$theta2$total^2)) * (a$var_sum_a + a$var_sum_b);
		}
		else {
			a$var_sum_a <- NA;
			a$var_sum_b <- NA;
			a$var <- NA;
		}

		a$time_end <- Sys.time();
		a$est_time <- round(difftime(a$time_end, a$time_start, units="secs"), 3);

		########################################################################################

		if (verbose) {
			cat(paste("\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste("estimate_id:             ",   a$theta1$estimate_id,        "\n"));
			cat(paste("estimate_name:           ",   a$theta1$estimate_name,      "\n"));
			cat(paste("cell_id:                 ",   a$theta1$cell_id,            "\n"));
			cat(paste("cell_name:               ",   a$theta1$cell_name,          "\n"));
			cat(paste("var_id:                  ",   a$theta1$var_id,             "\n"));
			cat(paste("var_name:                ",   a$theta1$var_name,           "\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste("denominator_id:          ",   a$theta2$estimate_id,        "\n"));
			cat(paste("denominator_name:        ",   a$theta2$estimate_name,      "\n"));
			cat(paste("denominator_var_id:      ",   a$theta2$var_id,             "\n"));
			cat(paste("denominator_var_name:    ",   a$theta2$var_name,           "\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste("numerator:               ",   a$theta1$total,              "\n"));
			cat(paste("denominator:             ",   a$theta2$total,              "\n"));
			cat(paste("ratio:                   ",   a$ratio,                     "\n"));
			cat(paste("variance:             ",   a$var,                       "\n"));
			cat(paste("------------------------------------------------------------\n"));
			cat(paste(a$est_time, "seconds\n"));
			cat(paste("\n"));
		}
		else {
			if (inList) { return(a); }
			else {
				return(
					data.frame(
						cell_id     = a$theta1$cell_id,
						cell_name   = a$theta1$cell_name,
						numerator   = a$theta1$total,
						denominator = a$theta2$total,
						ratio       = a$ratio,
						variance = a$var)
				);
			}
		}
	}


#	Examples:

#	1stph/1stph										#		       numerator	            denominator           ratio                variance
#	fnRatioEst(data = NFiestaData, estimate =  305, verbose = TRUE);	# PLO 27:	 	 49552.7982017622  ha | 64738.3331345603 ha | 0.765432098765432  | 0.00110907653705271
#	fnRatioEst(data = NFiestaData, estimate =  306, verbose = TRUE);  # PLO 27:	  	  1598.47736134717 ha | 64738.3331345603 ha | 0.0246913580246914 | 0.000148755596650533
#	fnRatioEst(data = NFiestaData, estimate =  307, verbose = TRUE);	# PLO 27:		 51151.2755631094  ha | 64738.3331345603 ha | 0.790123456790124  | 0.00102434233642899
#	fnRatioEst(data = NFiestaData, estimate =  491, verbose = TRUE);	# Cell 109:	 	 17982.8703151556  ha | 62376.2383997578 ha | 0.288296806227826  | 0.00131282934088376
#	fnRatioEst(data = NFiestaData, estimate =  492, verbose = TRUE);	# Cell 109:	  	  2000.83680223921 ha | 62376.2383997578 ha | 0.0320769070654152 | 0.000199236978246744
#	fnRatioEst(data = NFiestaData, estimate =  493, verbose = TRUE);	# Cell 109:	 	 19983.7071173949  ha | 62376.2383997578 ha | 0.320373713293241  | 0.00139430064397368

#	1stph/2ndph
#	fnRatioEst(data = NFiestaData, estimate =  782, verbose = TRUE);	# PLO 27:		49552.7982017622   ha | 57067.8641387635 ha | 0.868313523724525  | 0.00551569035730599
#	fnRatioEst(data = NFiestaData, estimate =  783, verbose = TRUE);	# PLO 27:		 1598.47736134717  ha | 57067.8641387635 ha | 0.0280101136685331 | 0.000195685724235044
#	fnRatioEst(data = NFiestaData, estimate =  904, verbose = TRUE);	# Cell 109:		17982.8703151556   ha | 20994.078076196  ha | 0.856568707132009  | 0.0152451547671902
#	fnRatioEst(data = NFiestaData, estimate =  905, verbose = TRUE);	# Cell 109:		 2000.83680223921  ha | 20994.078076196  ha | 0.0953048185768086 | 0.00174154840208669

#	2ndph/1stph
#	fnRatioEst(data = NFiestaData, estimate =  948, verbose = TRUE);	# PLO 27:		55284.4933844272   ha | 64738.3331345603 ha | 0.85396844045269   | 0.00422677085442732
#	fnRatioEst(data = NFiestaData, estimate =  949, verbose = TRUE);	# PLO 27:		 1783.37075433636  ha | 64738.3331345603 ha | 0.0275473690468609 | 0.000188120278957067
#	fnRatioEst(data = NFiestaData, estimate = 1173, verbose = TRUE);	# Cell 109:		18917.3728421405   ha | 62376.2383997578 ha | 0.303278513220091  | 0.000762165794196419
#	fnRatioEst(data = NFiestaData, estimate = 1174, verbose = TRUE);	# Cell 109:		 2076.70523405545  ha | 62376.2383997578 ha |0.0332932104809885  | 0.000196271785631832

#	2ndph/2ndph
#	fnRatioEst(data = NFiestaData, estimate = 1197, verbose = TRUE);	# PLO 27:		55284.4933844272   ha | 57067.8641387635 ha | 0.96875  	     | 0.000236675360399678
#	fnRatioEst(data = NFiestaData, estimate = 1198, verbose = TRUE);	# PLO 27:		 1783.37075433636  ha | 57067.8641387635 ha | 0.03125 	     | 0.000236675360399678
#	fnRatioEst(data = NFiestaData, estimate = 1455, verbose = TRUE);	# Cell 109:		18917.3728421405   ha | 20994.078076196  ha | 0.901081379876828  | 0.00163513690956547
#	fnRatioEst(data = NFiestaData, estimate = 1456, verbose = TRUE);	# Cell 109:		 2076.70523405545  ha | 20994.078076196  ha | 0.0989186201231725 | 0.00163513690956547

#	fnRatioEst(data = NFiestaData, estimate = 1197, synthetic = TRUE, verbose = TRUE);	# PLO 27:	55284.4933844272   ha | 57067.8641387636  ha | 0.96875  	      | 0.000236675360399678
#	fnRatioEst(data = NFiestaData, estimate = 1198, synthetic = TRUE, verbose = TRUE);	# PLO 27:	 1783.37075433636  ha | 57067.8641387636  ha | 0.0312499999999999 | 0.000236675360399678
#	fnRatioEst(data = NFiestaData, estimate = 1455, synthetic = TRUE, verbose = TRUE);	# Cell 109:	18872.468983498    ha | 20404.9287599178  ha | 0.924897567913584  | 4.6825276986457e-05
#	fnRatioEst(data = NFiestaData, estimate = 1456, synthetic = TRUE, verbose = TRUE);	# Cell 109:	 1532.45977641992  ha | 20404.9287599178  ha | 0.0751024320864175 | 4.6825276986457e-05


	####################################################################################################
	# General function for estimate computation

	fnEstimate <- function (data, estimate, synthetic = FALSE, verbose = FALSE)
	{
		# 	Function parameters:
		#	data <- NFiestaData;		# Input data (list of data.frames obtained by function fnLoadData)
		#	estimate <- 305;			# Estimate identifier
		#	verbose <- FALSE;			# Boolean - TRUE|FALSE - function prints (does not print) its results on R console and returns NULL

		#	rm (data, estimate, verbose);
		#	rm (result, configurations, estimateResult);

		result <- list();
		result$Total <- setNames(data.frame(matrix(ncol = 6, nrow = 0)),
				c("est_id", "est_name", "cell_id", "cell_name", "total", "var"));
		result$Ratio <- setNames(data.frame(matrix(ncol = 9, nrow = 0)),
				c("est_id", "est_name", "denom_id", "cell_id", "cell_name", "numerator", "denominator", "ratio", "var"));

		configurations <- data$Conf[data$Conf$est_id %in% estimate,];

		for (i in 1:nrow(configurations)) {

			# TOTAL ESTIMATORS
			if ( configurations$type_id[i] == 1 ) {

				# SINGLE-PHASE ESTIMATOR OF THE TOTAL
				if ( configurations$phase_id[i] == 1 ) {
					estimateResult <- fnHtcTotalEst(
									   data = data,
									   estimate = configurations$est_id[i],
									   synthetic = synthetic,
									   verbose = verbose,
									   inList = TRUE);
				}
				# GENERALIZED REGRESION ESTIMATOR OF THE TOTAL
				else if ( configurations$phase_id[i] == 2 ) {
					estimateResult <- fnGregTotalEst(
									   data = data,
									   estimate = configurations$est_id[i],
									   synthetic = synthetic,
									   verbose = verbose,
									   inList = TRUE);
				}
				else {
					stop( paste ("Value of estimate phase identifier is not defined!",
								 "(estimate_id = ", estimate, ")", sep = ""));
				}

				result$Total <- rbind(result$Total,
								data.frame(
									est_id    = estimateResult$estimate_id,
									est_name  = estimateResult$estimate_name,
									cell_id   = estimateResult$cell_id,
									cell_name = estimateResult$cell_name,
									total     = estimateResult$total,
									var       = estimateResult$var));
			}

			# RATIO ESTIMATORS
			else if (configurations$type_id[i] == 2 ) {
				estimateResult <- fnRatioEst(
									data = data,
									estimate = configurations$est_id[i],
									synthetic = synthetic,
									verbose = verbose,
									inList = TRUE);
				result$Ratio <- rbind(result$Ratio,
								data.frame(
									est_id      = estimateResult$theta1$estimate_id,
									est_name    = estimateResult$theta1$estimate_name,
									cell_id     = estimateResult$theta1$cell_id,
									cell_name   = estimateResult$theta1$cell_name,
									numerator   = estimateResult$theta1$total,
									denominator = estimateResult$theta2$total,
									ratio       = estimateResult$ratio,
									var         = estimateResult$var));
			}
			else {
					stop( paste ("Value of estimate type identifier is not defined!",
								 "(estimate_id = ", estimate, ")", sep = ""));
			}

			if (!verbose) {cat(paste("est_id:", configurations$est_id[i], "|", "est_time:", estimateResult$est_time, "seconds", "\n")); }
		}

		if (!verbose) { return(result); }
	}


#	Examples:

#	Single phase estimator of the total forest area for natural forest region 27:
#	fnEstimate(data = NFiestaData, estimate = 1, verbose = TRUE);

	#		total	        		variance
	# PLO27: 	49552.7982017622 ha | 	18111987.5819053 ha2


#	Single phase estimator of the total forest area for estimation cell 25kmE4875N2975:
#	fnEstimate(data = NFiestaData, estimate = 249, verbose = TRUE);

	#		total	        		variance
	# Cell 109: 17982.8703151556 ha | 	6966873.68040824 ha2


#	Generalized regresion estimator of the total forest area for natural forest region 27:
#	fnEstimate(data = NFiestaData, estimate = 533, verbose = TRUE);

	#		total	        		variance
	# PLO27: 	55284.4933844272 ha | 	956019.073091122 ha2


#	Generalized regresion estimator of the total forest area for estimation cell 25kmE4875N2975:
#	fnEstimate(data = NFiestaData, estimate = 655, verbose = TRUE);

	#		total	        		variance
	# Cell 109: 18917.3728421405 ha | 	849681.47109465 ha2


#	Ratio estimator (total forest area / total geographical domain area) for natural forest region 27:
#	fnEstimate(data = NFiestaData, estimate = 305, verbose = TRUE);

	#		numerator	  		denominator   		ratio       		variance
	# PLO27:	49552.7982017622 ha | 	64738.3331345603 ha | 	0.765432098765432 | 	0.00110907653705271


#	Group of estimates:
#	tmp <- fnEstimate(data = NFiestaData, estimate = c(1,2,3,4,249,250,251,252,305,306,307,491,492,493,533,534,699,563,564,655,656,760,697,698,781));


	####################################################################################################
	# Function fnWrite2Csv saves estimate results to csv file

	fnWrite2Csv <- function(results, file)
	{
		# 	Function parameters:
		# 	results <- Results1stph;			# Estimate result for writing to csv file (list of two data.frames Total and Ratio obtained by function fnEstimate)
		# 	file <- "D:/1stph_est_results.csv";		# Path to csv file
		#	rm (results, file, df1, df2, df);

		df1 <- results$Total[,c("est_id", "total", "var")];
		df2 <- results$Ratio[,c("est_id", "ratio", "var")];
		names(df1)<- names(df2) <- c("estimate_conf", "point", "var");
		df <- rbind(df1, df2);
		write.table(df, file, sep = ";", eol = "\n", na = "", dec = ".", row.names = FALSE, col.names = TRUE);
	}


#	Examples:

#	fnWrite2Csv(results = fnEstimate(data = NFiestaData, estimate =   1), file = "D:/est001.csv");
#	fnWrite2Csv(results = fnEstimate(data = NFiestaData, estimate = 305), file = "D:/est305.csv");
#	fnWrite2Csv(results = tmp, file = "D:/tmp.csv");
#	rm(tmp);


	####################################################################################################
	# Function fnReadTestResults - loads file that comes from nfiesta system
	# for comparision and validation nfiesta system results with control results calculated in R

	fnReadTestResults <- function(file)
	{
		result <- setNames(data.frame(matrix(ncol = 3, nrow = 0)), c("est_id", "point", "var"));
		lns <- readLines(con = file);
		for(i in 1:length(lns)) {
			ln <- unlist(strsplit(trimws(lns[i]), c(" ")));
			ln <- as.numeric(ln[!is.na(suppressWarnings(as.numeric(ln)))]);
			if (length(ln) == 3) {
				result <- rbind(result, data.frame(est_id = ln[1], point = ln[2], var = ln[3]));
			}
		}
		return(result);
	}

	####################################################################################################
	# Function fnCompareResults - compares and validates nfiesta system results with control results
	# calculated in R

	fnCompareResults <- function(results, test, by = NA)
	{
		# results <- Results1stph;
		# test    <- FullStackTest;
		# rm(results, test, by);
		# rm (a, total, ratio);

		total <- results$Total[,c("est_id", "total", "var")];
		ratio <- results$Ratio[,c("est_id", "ratio", "var")];
		names(total) <- c("est_id", "point", "var");
		names(ratio) <- c("est_id", "point", "var");

		a <- rbind(total, ratio);
		a <- merge(a, test, by = "est_id", all.x = TRUE);
		names(a) <- c("est_id", "point", "var", "point_test", "var_test");

		a$point_diff <- abs(ifelse(is.na(a$point), 0, a$point) - ifelse(is.na(a$point_test), 0, a$point_test));
		a$var_diff   <- abs(ifelse(is.na(a$var), 0, a$var)     - ifelse(is.na(a$var_test), 0, a$var_test));

		if ( is.na(by) ) {
			a <- a[order(a$est_id),];
		}
		else {
			if (by == "point") {
				a 			<- a[!is.na(a$point_diff),];
				a$point_rank 	<- rank(a$point_diff);
				a 			<- a[order(-a$point_rank),];
			}
			else {
				if (by == "var") {
					a 		<- a[!is.na(a$var_diff),];
					a$var_rank 	<- rank(a$var_diff);
					a 		<- a[order(-a$var_rank),];
				}
				else {
					a <- a[order(a$est_id),];
				}
			}
		}
		a <- a[,c("est_id", "point", "var", "point_test", "var_test", "point_diff", "var_diff")];

		return (a);
	}


	####################################################################################################
	# Estimate calculation for all estimate configurations in nfiesta_test database


#	This code loads data from nfiesta_test database:

#	rm (NFiestaData);
#	NFiestaData <- fnLoadData(host = "127.0.0.1", port = "5434", dbname = "contrib_regression", schema = "nfiesta_test", user = "vagrant", password = "vagrant");


#	This code calculates estimates that were configured in nfiesta_test database:

#	Result1pTotal	<- fnEstimate (data = NFiestaData, estimate =    1:304);
#	Result1pRatio	<- fnEstimate (data = NFiestaData, estimate =  305:532);
#	Result2pTotal     <- fnEstimate (data = NFiestaData, estimate =  533:781);
#	Result2pRatio     <- fnEstimate (data = NFiestaData, estimate =  781:1562);


#	This code prints first 20 results of estimate calculation on R console:

#	head(Result1pTotal$Total, n=20);
#	head(Result1pRatio$Ratio, n=20);
#	head(Result2pTotal$Total, n=20);
#	head(Result2pRatio$Ratio, n=20);


#	This code saves results of estimate calculation into csv files:

#	fnWrite2Csv(results = Result1pTotal, file = "D:/Result1pTotal.csv");
#	fnWrite2Csv(results = Result1pRatio, file = "D:/Result1pRatio.csv");
#	fnWrite2Csv(results = Result2pTotal, file = "D:/Result2pTotal.csv");
#	fnWrite2Csv(results = Result2pRatio, file = "D:/Result2pRatio.csv");


#	This code loads files with results that comes from nfiesta system for comparison and validation:

#	FullStackTest <- rbind(	fnReadTestResults(file = "D:/GITLAB/nfiesta_pg_uhul/expected/full_stack_test_1p_total.out"),
#					fnReadTestResults(file = "D:/GITLAB/nfiesta_pg_uhul/expected/full_stack_test_1p_ratio.out"),
#					fnReadTestResults(file = "D:/GITLAB/nfiesta_pg_uhul/expected/full_stack_test_2p_total.out"),
#					fnReadTestResults(file = "D:/GITLAB/nfiesta_pg_uhul/expected/full_stack_test_2p_ratio.out") );


#	This code compares results from nfiesta system with result of estimate calculation in R
#	and prints first 20 that are the most different on R console

#	head(fnCompareResults(results = Result1pTotal, test = FullStackTest, by = "point"), n = 20);	#   12 (2.910383e-09)
#	head(fnCompareResults(results = Result1pTotal, test = FullStackTest, by = "var"),   n = 20);	#   24 (6.365180e-04)

#	head(fnCompareResults(results = Result1pRatio, test = FullStackTest, by = "point"), n = 20);	#  366 (4.993027e-11)
#	head(fnCompareResults(results = Result1pRatio, test = FullStackTest, by = "var"),   n = 20);  	#  346 (3.829764e-06)

#	head(fnCompareResults(results = Result2pTotal, test = FullStackTest, by = "point"), n = 20);	#  577 (8.440111e-10)
#	head(fnCompareResults(results = Result2pTotal, test = FullStackTest, by = "var"),   n = 20);	#  679 (2.915040e-07)

#	head(fnCompareResults(results = Result2pRatio, test = FullStackTest, by = "point"), n = 20);	#  781 (3.346941e-10)
#	head(fnCompareResults(results = Result2pRatio, test = FullStackTest, by = "var"),   n = 20);    #  812 (2.392025e-03)


#	This code saves R-WorkSpace:

#	save.image("D:\\nFIESTA.RData");

