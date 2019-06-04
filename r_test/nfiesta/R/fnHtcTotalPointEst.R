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

fnHtcTotalPointEst <-
function(data, estimate, aux = NA, verbose = FALSE, inList = FALSE)
{
# Function parameters:
#data     <- NFiestaData;# Input data (list of data.frames obtained by function fnLoadData)
#estimate <- 20;# Estimate identifier
#aux      <- NA;# Auxiliary variable identifier, default NA value determines main variable
#verbose  <- FALSE;# Boolean - TRUE|FALSE - function prints (does not print) its results on R console and returns NULL
#inList   <- FALSE;# Boolean - TRUE - function returns (does not return) all partial results in list object for testing nfiesta system
#    - FALSE (default) - function returns only main result (single-phase estimation of the total) in data.frame object

#rm(data, estimate, aux, verbose, inList);
#rm(a, clusters, ldsity, stratum);

########################################################################################
# Initialization of the list with partial results

a<- list();
a$data<- NA;# Data selected for estimate computation (list of data.frames obtained by function fnSelectData)
a$ldsity<- NA;# Data.frame with cluster level local densities for estimation cell
a$ldsities<- list();# List of data.frames with cluster level local densities for each estimation cell and stratum intersection
a$idsity<- NA;# Data.frame with cluster level inclusion densities
a$clusters<- NA;# Merged data.frame of clusters
a$strata<- NA;# Data.frame of partial single-phase estimations of total and variance for each estimation cell and stratum intersection
a$initialized<- FALSE;# Boolean - is data.frame of cluster level local densities for estimation cell initialized
a$sum_ldsity_d<- NA;# Check sum of cluster level local densities of clusters inside estimation cell
a$sum_pix_d<- NA;# Check sum of cluster level inclusion densities of clusters inside estimation cell
a$sum_var_a<- NA;# First part of the sum in variance estimation  [Equation number 30]
a$sum_var_b<- NA;# Second part of the sum in variance estimation [Equation number 30]
a$estimate_id<- NA;# Estimate identifier
a$estimate_name<- NA;# Estimate name
a$cell_id<- NA;# Estimation cell identifier
a$cell_name<- NA;# Estimation cell name
a$var_id<- NA;# Main (or auxiliary) variable identifier
a$var_name<- NA;# Main (or auxiliary) variable name
a$phase_id<- NA;# Estimate phase identifier
a$phase_name<- NA;# Estimate phase name
a$time_start<- NA;# Time when estimate computation starts
a$time_end<- NA;# Time when estimate computation ends
a$est_time<- NA;# Length of time for estimate computation
a$total<- NA;# Single-phase estimation of the total
a$var<- NA;# Single-phase estimation of the total variance

########################################################################################

a$time_start <- Sys.time();

a$data  <- fnSelectData(data = data, estimate = estimate);
a$estimate_id<- as.numeric  (a$data$Conf$est_id[1]);
a$estimate_name<- as.character(a$data$Conf$est_name[1]);
a$cell_id<- as.numeric  (a$data$Conf$cell_id[1]);
a$cell_name<- as.character(a$data$Conf$cell_name[1]);
a$var_id<- ifelse(is.na(aux), as.numeric(a$data$Conf$var_id[1]), as.numeric(aux));
a$var_name<- ifelse(is.na(aux), as.character(a$data$Conf$var_name[1]), as.character(unique(a$data$Aux[a$data$Aux$var_id == aux,]$aux_name)));
a$phase_id<- as.numeric  (a$data$Conf$phase_id[1]);
a$phase_name<- as.character(a$data$Conf$phase_name[1]);
a$idsity<- fnClusterInclusionDensity(data = a$data);
a$strata<- setNames(data.frame(matrix(ncol = 10, nrow = 0)),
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
nf   = fnClusterCount(data = a$data, cell = NA, stratum = stratum),
wf  = fnRelativeWeightsSum(data = a$data, cell = NA, stratum = stratum),
sum_ldsity_d       = sum(clusters[clusters$inside,]$yt),
sum_sweights_d     = sum(clusters[clusters$inside,]$chi),
sum_pix_d          = sum(clusters[clusters$inside,]$pix),
sum_var_a       = NA,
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

a$sum_ldsity_d <- sum(a$strata$sum_ldsity_d);
a$sum_pix_d <- sum(a$strata$sum_pix_d);
a$total <- sum(a$strata$total);

a$time_end <- Sys.time();
a$est_time <- round(difftime(a$time_end, a$time_start, units="secs"), 3);

########################################################################################

if (verbose) {
cat(paste("\n"));
cat(paste("------------------------------------------------------------\n"));
cat(paste("estimate_id:             ",   a$estimate_id,            "\n"));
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
