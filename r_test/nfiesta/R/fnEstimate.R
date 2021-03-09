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

fnEstimate <-
function (data, estimate, verbose = FALSE)
{
# Function parameters:
#data <- NFiestaData;# Input data (list of data.frames obtained by function fnLoadData)
#estimate <- 305;# Estimate identifier
#verbose <- FALSE;# Boolean - TRUE|FALSE - function prints (does not print) its results on R console and returns NULL

#rm (data, estimate, verbose);
#rm (result, configurations, estimateResult);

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
   verbose = verbose,
   inList = TRUE);
}
# GENERALIZED REGRESION ESTIMATOR OF THE TOTAL
else if ( configurations$phase_id[i] == 2 ) {
estimateResult <- fnGregTotalEst(
   data = data,
   estimate = configurations$est_id[i],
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

# force R to release memory:
rm(estimateResult);
tmp <- gc(verbose = FALSE);
}

if (!verbose) { return(result); }
}
