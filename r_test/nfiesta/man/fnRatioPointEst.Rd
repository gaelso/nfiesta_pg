\name{fnRatioPointEst}
\alias{fnRatioPointEst}
\title{Ratio estimator (point estimate)}
\description{}
\usage{fnRatioPointEst(data, estimate, verbose = FALSE, inList = FALSE)}
\arguments{
	\item{data}{Input data (list of data.frames obtained by function fnLoadData)}
	\item{estimate}{Estimate identifier}
	\item{verbose}{Boolean - TRUE|FALSE - function prints (does not print) its results on R console and returns NULL}
	\item{inList}{Boolean - TRUE - function returns (does not return) all partial results in list object for testing nfiesta system ,FALSE (default) - function returns only main result (ratio estimator) in data.frame object}
}
\details{}
\value{
When inList argument is FALSE then function returns data.frame with columns:
	\item{cell_id}{Estimation cell identifier}
	\item{cell_name}{Estimation cell name}
	\item{numerator}{Estimate of total in numerator}
	\item{denominator}{Estimate of total in denominator}
	\item{ratio}{Estimate of ratio}
When inList argument is TRUE then function returns list with items:
	\item{theta1}{Numerator - total estimator (list)}
	\item{theta2}{Denominator - total estimator (list)}
	\item{idsity}{Data.frame with cluster level inclusion densities}
	\item{residual}{Data.frame with cluster level values of residual variable z(x)}
	\item{sum_var_a}{First part of the sum in variance estimation  [Equation number 30], value is not initialized in this function, NA value}
	\item{sum_var_b}{Second part of the sum in variance estimation [Equation number 30], value is not initialized in this function, NA value}
	\item{estimate_id}{Estimate identifier}
	\item{time_start}{Time when estimate computation starts}
	\item{time_end}{Time when estimate computation ends}
	\item{est_time}{Length of time for estimate computation}
	\item{ratio}{Ratio estimator (point estimate)}
	\item{var}{Ratio estimator (variance), value is not initialized in this function, NA value}
}
\references{Adolt,R., Fejfar,J., Lanz,A. 2019. nFIESTA (new Forest Inventory ESTimation and Analysis) Estimation methods}
\author{\packageAuthor{nfiesta}}
\note{}
\seealso{}
\examples{
	fnRatioPointEst(data = NFiestaData, estimate =  305, verbose = TRUE);
}