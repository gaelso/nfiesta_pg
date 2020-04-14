#
# Copyright 2017, 2020 AšHAšL
#
# Licensed under the EUPL, Version 1.2 or â€“ as soon they will be approved by the European Commission - subsequent versions of the EUPL (the "Licence");
# You may not use this work except in compliance with the Licence.
# You may obtain a copy of the Licence at:
#
# https://joinup.ec.europa.eu/software/page/eupl
#
# Unless required by applicable law or agreed to in writing, software distributed under the Licence is distributed on an "AS IS" basis,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the Licence for the specific language governing permissions and limitations under the Licence.
#

fnGregTotalPointEst <-
function (data, estimate, verbose = FALSE, inList = FALSE)
{
# Function parameters:
#data      <- NFiestaData;# Input data (list of data.frames obtained by function fnLoadData)
#estimate  <- 533;# Estimate identifier
#verbose   <- FALSE;# Boolean - TRUE|FALSE - function prints (does not print) its results on R console and returns NULL
#inList    <- FALSE;# Boolean - TRUE - function returns (does not return) all partial results in list object for testing nfiesta system
#    - FALSE (default) - function returns only main result (generalized regression estimator of the total) in data.frame object

#rm(data, estimate, verbose, inList);
#rm(a, aux, auxdsity, i, stratum);

########################################################################################
# Initialization of the list with partial results

a<- list();
a$data<- NA;# Data selected for estimate computation (list of data.frames obtained by function fnSelectData)
a$model<- NA;# Data.frame of known totals (model values) of auxiliary variable for estimation cell
a$ldsity<- NA;# Data.frame with cluster level local densities for estimation cell
a$idsity<- NA;# Data.frame with cluster level inclusion densities for estimation cell
a$clusters<- NA;# Merged data.frame of clusters
a$aux<- list();# List of auxiliary variables
a$strata<- NA;# Data.frame of check sums for each estimation cell and stratum intersection
a$ItD<- NA;# (1 x nD+)   Row matrix of indicator value whether a cluster belongs to estimation cell
a$Pip<- NA;# (nD+ x nD+) Diagnoal matrix of sampling weights
a$Sigma<- NA;# (nD+ x nD+) Diagnoal matrix of weights
a$YtD<- NA;# (1 x nD+)   Row matrix of cluster level local densities of main variable inside estimation cell
a$YtP<- NA;# (1 x nD+)   Row matrix of cluster level local densities of main variable inside parametrization area
a$XtD<- NA;# (p x nD+)   Matrix of cluster level local densities of auxiliary variables inside estimation cell
a$XtP<- NA;# (p x nD+)   Matrix of cluster level local densities of auxiliary variables inside parametrization area
a$ty<- NA;# (1 x 1)     Matrix of single-phase estimator of the total of the main variable
a$reg<- NA;# (1 x 1)  Matrix of regression part of the total of the main variable
a$tx<- NA;# (1 x p)  Row matrix of the known totals of the auxiliary variables
a$txm<- NA;# (1 x p)  Row matrix of single-phase estimators of the totals of the auxiliary variables
a$Delta<- NA;# (1 x p)  Row matrix of differences between known totals and single-phase estimators of the totals of the auxiliary variables
a$Regular<- NA;# (p x p)   Regular matrix for calculation inverse matrix
a$Inv<- NA;# (p x p)  Inverse matrix
a$Beta<- NA;# (1 x p)     Row matrix of regression coeficients
a$GBeta<- NA;# (p x nD+)  GBeta matrix
a$ConditionNumber <- NA;# Condition number
a$IsRegular<- NA;# Boolean - is matrix for calculation inverse matrix non-singular
a$string_delta<- NA;# Row matrix of differences between known totals and single-phase estimators of the totals of the auxiliary variables converted into text
a$string_beta<- NA;# Row matrix of regression coeficients converted into text
a$sum_ldsity_d<- NA;# Check sum of cluster level local densities of clusters inside estimation cell
a$sum_ldsity_p<- NA;# Check sum of cluster level local densities of clusters inside parametrization area
a$sum_sweights_d<- NA;# Check sum of weights of clusters inside estimation cell
a$sum_sweights_p<- NA;# Check sum of weights of clusters inside parametrization area
a$sum_pix_d<- NA;# Check sum of cluster level inclusion densities of clusters inside estimation cell
a$sum_pix_p<- NA;# Check sum of cluster level inclusion densities of clusters inside parametrization area
a$sum_et_d<- NA;# Check sum of cluster level residuals of clusters inside estimation cell
a$sum_et_p<- NA;# Check sum of cluster level residuals of clusters inside parametrization area
a$sum_gbeta<- NA;# Check sum of all elements in GBeta matrix
a$sum_var_a<- NA;# First part of the sum in variance estimation  [Equation number 30]
a$sum_var_b<- NA;# Second part of the sum in variance estimation [Equation number 30]
a$estimate_id<- NA;# Estimate identifier
a$estimate_name<- NA;# Estimate name
a$cell_id<- NA;# Estimation cell identifier
a$cell_name<- NA;# Estimation cell name
a$param_id<- NA;# Parametrization area identifier
a$param_name<- NA;# Parametrization area name
a$model_id<- NA;# Model identifier
a$model_name<- NA;# Model name
a$model_sigma     <- NA;# Boolean - when FALSE then diagnoal matrix of weights Sigma is identity matrix, when TRUE then diagonal elements of Sigma are calculated from equation number 79
a$var_id<- NA;# Main variable identifier
a$var_name<- NA;# Main variable name
a$phase_id<- NA;# Estimate phase identifier
a$phase_name<- NA;# Estimate phase name
a$synthetic<- NA;# Boolean - when TRUE then synthetic estimate is calculated
a$time_start<- NA;# Time when estimate computation starts
a$time_end<- NA;# Time when estimate computation ends
a$est_time<- NA;# Length of time for estimate computation
a$total<- NA;# Generalized regression estimator of the total
a$var<- NA;# Generalized regression estimator of the total variance

########################################################################################

a$time_start <- Sys.time();

a$data  <- fnSelectData(data = data, estimate = estimate);
a$estimate_id<- as.numeric  (a$data$Conf$est_id[1]);
a$estimate_name<- as.character(a$data$Conf$est_name[1]);
a$cell_id<- as.numeric  (a$data$Conf$cell_id[1]);
a$cell_name<- as.character(a$data$Conf$cell_name[1]);
a$param_id<- as.numeric  (a$data$Conf$param_id[1]);
a$param_name<- as.character(a$data$Conf$param_name[1]);
a$model_id<- as.numeric  (a$data$Conf$model_id[1]);
a$model_name<- as.character(a$data$Conf$model_name[1]);
a$model_sigma     <- as.logical  (a$data$Conf$sigma[1]);
a$var_id<- as.numeric  (a$data$Conf$var_id[1]);
a$var_name<- as.character(a$data$Conf$var_name[1]);
a$phase_id<- as.numeric  (a$data$Conf$phase_id[1]);
a$phase_name<- as.character(a$data$Conf$phase_name[1]);
a$synthetic<- as.logical  (a$data$Conf$synthetic[1]);
a$model<- a$data$Model[a$data$Model$model_id == a$model_id,];

if (a$phase_id != 2) { stop( paste("Phase estimate type is not regression estimate! ",
"(est_id = ", a$estimate_id, ")", sep = "")); }

########################################################################################
# data.frame of CLUSTERS
# merged data.frame of cluster level local densities with data.frame of cluster level inclusion densities
# head(a$ldsity, n=20);
# head(a$idsity, n=20);
# head(a$clusters, n=20);

a$ldsity<- fnTractLocalDensity(data = a$data);
a$idsity<- fnClusterInclusionDensity(data = a$data);
a$clusters<- merge(a$ldsity, a$idsity, by = "cluster_cid", all.x = TRUE);
a$strata<- setNames(data.frame(matrix(ncol = 11, nrow = 0)),
c("stratum_id", "nf", "wf", "sum_ldsity_d", "sum_ldsity_p", "sum_ldsity_res_d", "sum_ldsity_res_p",
"sum_s_weights_d", "sum_s_weights_p", "sum_pix_d", "sum_pix_p"));

########################################################################################
# Matrix ItD - (1 x nD+) Row matrix of indicator value whether a cluster belongs to estimation cell
# a$ItD[1, 1:15];
# ncol(a$ItD);

if (!a$synthetic) {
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
# Matrix YtD- (1 x nD+) Row matrix of cluster level local densities of main variable inside estimation cell
# Matrix YtD+ - (1 x nD+) Row matrix of cluster level local densities of main variable inside parametrization area
# a$YtD[1, 1:15];
# a$YtP[1, 1:15];
# ncol(a$YtD);
# ncol(a$YtP);

a$YtD <- matrix(data = a$clusters[a$clusters$insideP,]$ytD, nrow = 1, ncol = nrow(a$clusters[a$clusters$insideP,]));
a$YtP <- matrix(data = a$clusters[a$clusters$insideP,]$ytP, nrow = 1, ncol = nrow(a$clusters[a$clusters$insideP,]));

########################################################################################
# Matrix ty- (1 x 1) Matrix of single-phase estimator of the total of the main variable
# fnHtcTotalPointEst(data = NFiestaData, estimate = estimate)$total;

a$ty <- (a$ItD %*% a$Pip %*% t(a$YtD));

########################################################################################
# Matrix XtD -  (p x nD+) Matrix of cluster level local densities of auxiliary variables inside estimation cell
# Matrix XtD+ -  (p x nD+) Matrix of cluster level local densities of auxiliary variables inside parametrization area
# Matrix tx -  (1 x p) Row matrix of the known totals of the auxiliary variables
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
a$tx   <- rbind(a$tx,  matrix(data = a$model[a$model$var_id == aux & a$model$cell_id == a$cell_id,]$total, nrow = 1, ncol = 1));
}

a$aux[[paste("Var", aux, sep="")]]$strata <- setNames(data.frame(matrix(ncol = 9, nrow = 0)),
c("stratum_id", "nf", "wf", "sum_ldsity_d", "sum_ldsity_p",
"sum_s_weights_d", "sum_s_weights_p", "sum_pix_d", "sum_pix_p"));

# Check sums for each auxiliary variable and stratum that intersects estimation cell
for (stratum in sort(unique(auxdsity[auxdsity$insideD,]$stratum_id))) {
a$aux[[paste("Var", aux, sep="")]]$strata <- rbind(a$aux[[paste("Var", aux, sep="")]]$strata, data.frame(
stratum_id         = stratum,
nf   = fnClusterCount(data = a$data, cell = NA, stratum = stratum),
wf  = fnRelativeWeightsSum(data = a$data, cell = NA, stratum = stratum),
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
a$txm   <- t(a$ItD %*% a$Pip %*% t(a$XtD));
a$Delta <- (a$tx - a$txm);
a$string_delta <- paste(c(a$Delta), collapse = ",");

########################################################################################
# Matrix Beta- (1 x p) Row matrix of regression coeficients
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

a$sum_ldsity_d <- sum(a$clusters[a$clusters$insideP,]$ytD);
a$sum_ldsity_p <- sum(a$clusters[a$clusters$insideP,]$ytP);
a$sum_sweights_d<- sum(a$clusters[a$clusters$insideD,]$sigma);
a$sum_sweights_p<- sum(a$clusters[a$clusters$insideP,]$sigma);
a$sum_pix_d<- sum(a$clusters[a$clusters$insideD,]$pix);
a$sum_pix_p<- sum(a$clusters[a$clusters$insideP,]$pix);
a$sum_gbeta <- sum(a$GBeta);

for ( stratum in sort(unique(a$clusters[a$clusters$insideD,]$stratum_id)) ) {
a$strata <- rbind(a$strata, data.frame(
stratum_id         = stratum,
nf   = fnClusterCount(data = a$data, cell = NA, stratum = stratum),
wf  = fnRelativeWeightsSum(data = a$data, cell = NA, stratum = stratum),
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
cat(paste("estimate_id:             ", a$estimate_id,            "\n"));
cat(paste("estimate_name:           ", a$estimate_name,          "\n"));
cat(paste("cell_id:                 ", a$cell_id,                "\n"));
cat(paste("cell_name:               ", a$cell_name,              "\n"));
cat(paste("param_id:                ", a$param_id,                "\n"));
cat(paste("param_name:              ", a$param_name,              "\n"));
cat(paste("var_id:                  ", a$var_id,                      "\n"));
cat(paste("var_name:                ", a$var_name,                    "\n"));
cat(paste("------------------------------------------------------------\n"));
cat(paste("sum_ldsity_d:            ", a$sum_ldsity_d,           "\n"));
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
cat(paste("total:                   ", a$total,                  "\n"));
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
