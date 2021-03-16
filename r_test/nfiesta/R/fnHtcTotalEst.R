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

fnHtcTotalEst <-
function(data, estimate, aux = NA, verbose = FALSE, inList = FALSE)
{
# Function parameters:
#data     <- NFiestaData;# Input data (list of data.frames obtained by function fnLoadData)
#estimate <- 249;# Estimate identifier
#aux      <- NA;# Auxiliary variable identifier, default NA value determines main variable
#verbose  <- FALSE;# Boolean - TRUE|FALSE - function prints (does not print) its results on R console and returns NULL
#inList   <- FALSE;# Boolean - TRUE - function returns (does not return) all partial results in list object for testing nfiesta system
#    - FALSE (default) - function returns only main result (single-phase estimation of the total and variance) in data.frame object

#rm(data, estimate, aux, verbose, inList);
#rm(fnVariabilitySumA, fnVariabilitySumB);
#rm(a, i, ldsity, pwsity);

########################################################################################

fnVariabilitySumA <- function(ldsity, idsity)
{
# rm (a,result);
a  <- merge(ldsity, idsity, by = "cluster_cid");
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
