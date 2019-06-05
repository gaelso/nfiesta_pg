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

fnSelectData <-
function(data, estimate)
{
#Function parameters:
# data        <- NFiestaData;# Input data (list of data.frames obtained by function fnLoadData)
#estimate<- 20;# Estimate identifier

#rm (data, estimate);
# rm (a, id);

########################################################################################
# Return type - initialization

a       <- list();
a$Plots <- NA;
a$PlotList<- NA;
a$PlotIdentifierList <- NA;
a$ClusterList<- NA;
a$ClusterIdentifierList <- NA;
a$CellList<- NA;
a$Target <- NA;
a$TargetPlotList  <- NA;
a$Aux <- NA;
a$Cell <- NA;
a$Param <- NA;
a$Model<- NA;
a$Panel <- NA;
a$PanelPlots<- list();
a$PanelClusters   <- list();
a$Conf <- NA;
a$EstimateId<- NA;
a$VariableId   <- NA;
a$AreaDomainId <- NA;
a$SubPopulationId<- NA;
a$CellId<- NA;
a$CollectionId <- NA;
a$ParamId<- NA;
a$ModelId<- NA;

##############################################################################################
# ESTIMATES CONFIGURATION and PANELS CONFIGURATION data.frames

a$EstimateId <- estimate;

# This code selects estimate configuration for estimate identifier
a$Conf       <- data$Conf [data$Conf$est_id  == a$EstimateId,];
a$Conf <- data.frame(a$Conf, row.names = NULL);

# This code selects panels and reference year set for estimate identifier
a$Panel      <- data$Panel[data$Panel$est_id == a$EstimateId,];
a$Panel$id <- 1:nrow(a$Panel);
a$Panel <- a$Panel[,c("id", "est_id", "stratum_id", "panel_id", "ref_year_id")];
a$Panel <- data.frame(a$Panel, row.names = NULL);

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
a$CellId<- a$Conf$cell_id[1];
a$CollectionId    <- a$Conf$collection_id[1];
a$ParamId<- a$Conf$param_id[1];
a$ModelId    <- a$Conf$model_id[1];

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
a$PlotList    <- sort(unique(a$Plots[!is.na(a$Plots$plot_id),]$plot_id));
a$PlotIdentifierList<- sort(unique(paste(a$Plots[!is.na(a$Plots$plot_id)&!is.na(a$Plots$panel_id),]$plot_cid)));
a$ClusterList <- sort(unique(a$Plots[!is.na(a$Plots$cluster_id),]$cluster_id));
a$ClusterIdentifierList<- sort(unique(paste(a$Plots[!is.na(a$Plots$cluster_id)&!is.na(a$Plots$panel_id),]$cluster_cid)));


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
a$Target <- rbind(a$Target, data$Target[(data$Target$plot_id        %in% a$PanelPlots[[paste("Panel", id, sep="")]]) &
          (data$Target$ref_year_id      ==  a$Panel$ref_year_id[id])            &
          (data$Target$var_id           ==  a$VariableId )        &
    (data$Target$area_dom_cat_id  ==  a$AreaDomainId  )     &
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
