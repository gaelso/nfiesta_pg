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

fnRatioEst <-
function(data, estimate, verbose = FALSE, inList = FALSE)
{
# Function parameters:
#data     <- NFiestaData;# Input data (list of data.frames obtained by function fnLoadData)
#estimate <- 782;# Estimate identifier
#verbose  <- FALSE;# Boolean - TRUE|FALSE - function prints (does not print) its results on R console and returns NULL
#inList   <- FALSE;# Boolean - TRUE - function returns (does not return) all partial results in list object for testing nfiesta system
#    - FALSE (default) - function returns only main result (ratio estimator + variance) in data.frame object

#rm(data, estimate, verbose, inList);
#rm(fnVariabilitySumA, fnVariabilitySumB);
#rm(a);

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

a <- fnRatioPointEst(data = data, estimate = estimate, verbose = FALSE, inList = TRUE);

if ( !is.na(a$ratio) ) {
a$var_sum_a <- fnVariabilitySumA(
ldsity = data.frame(cluster_cid = a$residual$cluster_cid, yt = a$residual$z, inside = a$residual$inside),
idsity = a$idsity);

a$var_sum_b <- fnVariabilitySumB(
ldsity = data.frame(cluster_cid = a$residual$cluster_cid, yt = a$residual$z, inside = a$residual$inside),
pwsity = fnPairwiseInclusionDensity(
ldsity = data.frame(cluster_cid = a$residual$cluster_cid, yt = a$residual$z, inside = a$residual$inside),
idsity = a$idsity) );

a$var <- (1/(a$theta2$total^2)) * (a$var_sum_a + a$var_sum_b);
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
