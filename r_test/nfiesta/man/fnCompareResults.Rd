\name{fnCompareResults}
\alias{fnCompareResults}
\title{Validation of nfiesta system results}
\description{This function compares nfiesta system results with control results calculated in R.
Results are returned in data.frame that is sorted by difference between point estimates or variance estimates from the most different to the less different.}
\usage{fnCompareResults(results, test, by = NA)}
\arguments{
	\item{results}{Results that was calculated in R. List of two data.frames Total and Ratio that was obtained by function fnEstimate.}
	\item{test}{Results that was calculated in nfiesta system. Data.frame that was loaded from text file by function fnReadTestResults.}
	\item{by}{Name of the column for comparison. There are two names possible: "point" or "var". When by = "point" then returned data.frame is sorted by difference between point estimates, when by = "var" then returned data.frame is sorted by difference between variance estimates.}
}
\details{}
\value{
This function returns data.frame with columns:
	\item{est_id}{Estimate identifier}
	\item{point}{Point estimate calculated in R}
	\item{var}{Variance estimate calculated in R}
	\item{point_test}{Point estimate calculated in nfiesta system}
	\item{var_test}{Variance estimate calculated in nfiesta system}
	\item{point_diff}{Difference between point estimates (absolute value)}
	\item{var_diff}{Difference between variance estimates (absolute value)}
}
\references{Adolt,R., Fejfar,J., Lanz,A. 2019. nFIESTA (new Forest Inventory ESTimation and Analysis) Estimation methods}
\author{\packageAuthor{nfiesta}}
\note{}
\seealso{}
\examples{
	fnCompareResults(results = fnEstimate(data = NFiestaData, estimate = 1:4), test = fnReadTestResults(file = "D:/GITLAB/nfiesta_pg_uhul/expected/full_stack_test_1p_total.out"), by = "point");
	fnCompareResults(results = fnEstimate(data = NFiestaData, estimate = 1:4), test = fnReadTestResults(file = "D:/GITLAB/nfiesta_pg_uhul/expected/full_stack_test_1p_total.out"), by = "var");
}