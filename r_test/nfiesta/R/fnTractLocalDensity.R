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

fnTractLocalDensity <-
function(data, aux = NA)
{
#Function parameters:
# data  <- fnSelectData(data = NFiestaData, estimate = 533);# Input data (list of data.frames obtained for estimate identifier by function fnSelectData)
# aux   <- NA;# Auxiliary variable identifier, default NA value codes main variable

#rm(data, aux);
#rm(agg, plots, result, vals);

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
# cluster_cidComposite cluster identifier (cluster identifier + panel identifier)
# ytPCluster level local density for parametrization area
# ytDCluster level local density for estimation cell
# kNumber of inventory plots of the cluster
# mNumber of inventory plots of the cluster which are located inside parametrization area
# insidePBoolean - cluster is inside parametrization area, when at least one of its plots is inside parametrization area
# insideDBoolean - cluster is inside estimation cell, when at least one of its plots is inside estimation cell
# ItPIndicator value - (0 - cluster is outside parametrization area, 1- cluster is inside parametrization area)
# ItDIndicator value - (0 - cluster is outside estimation cell, 1- cluster is inside estimation cell)
# cell_idList of cells hits by cluster plots (text divided by pipe character)
# plot_idList of cluster plots (text divided by pipe character)
}
