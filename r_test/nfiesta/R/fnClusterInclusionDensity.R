#
# Copyright 2017, 2021 ÚHÚL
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

fnClusterInclusionDensity <-
function(data)
{
#Function parameters:
#data <- fnSelectData(data = NFiestaData, estimate = 20);# Input data (list of data.frames obtained for estimate identifier by function fnSelectData)

#rm(data);
#rm (fnGetWeights, agg, plots, result);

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
# cluster_cidComposite cluster identifier (cluster identifier + panel identifier)
# stratum_id Stratum identifier
# nf Number of clusters inside stratum
# wf Sum of cluster relative weights inside stratum
# chi Cluster level relative weight
# lambda Total area of the sampling frame (that means area of the stratum + area of its buffer)
# fx Cluster level probability density
# pix Cluster level inclusion density
# w Cluster level sampling weight
}
