\name{fnWrite2Csv}
\alias{fnWrite2Csv}
\title{Write estimate results to csv file}
\description{Function fnWrite2Csv saves results of estimates that was calculated in R into csv file.}
\usage{fnWrite2Csv(results, file)}
\arguments{
	\item{results}{Estimate result for writing to csv file (list of two data.frames Total and Ratio obtained by function fnEstimate)}
	\item{file}{Path to csv file}
}
\details{}
\value{}
\references{Adolt,R., Fejfar,J., Lanz,A. 2019. nFIESTA (new Forest Inventory ESTimation and Analysis) Estimation methods}
\author{\packageAuthor{nfiesta}}
\note{}
\seealso{}
\examples{
	fnWrite2Csv(results = fnEstimate(data = NFiestaData, estimate = c(1:4,305:307)), file = "D:/temp.csv");
}