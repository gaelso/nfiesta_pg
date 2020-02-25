#
# Copyright 2017, 2020 ÚHÚL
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

fnGregTotalEst <-
function (data, estimate, verbose = FALSE, inList = FALSE)
{
# Function parameters:
#data      <- NFiestaData;# Input data (list of data.frames obtained by function fnLoadData)
#estimate  <- 563;# Estimate identifier
#verbose   <- FALSE;# Boolean - TRUE|FALSE - function prints (does not print) its results on R console and returns NULL
#inList    <- FALSE;# Boolean - TRUE - function returns (does not return) all partial results in list object for testing nfiesta system
#    - FALSE (default) - function returns only main result (single-phase estimation of the total and variance) in data.frame object

#rm(data, estimate, verbose, inList);
#rm(fnVariabilitySumA, fnVariabilitySumB);
#rm(a, phiLdsity, phiPwsity);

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
# Cluster level residuals etD for estimation cell
# Cluster level residuals etP for parametrization area
# Corresponding density phi

# head(result$clusters);

a <- fnGregTotalPointEst(data = data, estimate = estimate, verbose = FALSE, inList = TRUE);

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
if (!a$synthetic) {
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
a$var <- a$sum_var_a + a$sum_var_b;
}
else {

a$clusters$etD<- NA;
a$clusters$etP<- NA;
a$clusters$phi<- NA;

a$sum_var_a  <- NA;
a$sum_var_b  <- NA;
a$var<- NA;
}

########################################################################################
# Check sums

a$sum_et_d <- sum(a$clusters$etD);
a$sum_et_p <- sum(a$clusters$etP);
a$sum_phi<- sum(a$clusters$phi);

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
cat(paste("estimate_id:             ",   a$estimate_id,            "\n"));
cat(paste("estimate_name:           ",   a$estimate_name,          "\n"));
cat(paste("cell_id:                 ",   a$cell_id,                "\n"));
cat(paste("cell_name:               ",   a$cell_name,              "\n"));
cat(paste("param_id:                ",   a$param_id,                "\n"));
cat(paste("param_name:              ",   a$param_name,              "\n"));
cat(paste("var_id:                  ",   a$var_id,                    "\n"));
cat(paste("var_name:                ",   a$var_name,                  "\n"));
cat(paste("------------------------------------------------------------\n"));
cat(paste("sum_ldsity_d:            ",   a$sum_ldsity_d,           "\n"));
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
cat(paste("total:                   ",   a$total,                  "\n"));
cat(paste("variance:                ",   a$var,                  "\n"));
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
