\name{fnClusterCount}
\alias{fnClusterCount}
\title{Number of clusters inside estimation cell and stratum intersection (or inside stratum)}
\description{}
\usage{fnClusterCount(data, cell, stratum)}
\arguments{
	\item{data}{Input data (list of data.frames obtained for estimate identifier by function fnSelectData)}
	\item{cell}{Estimation cell identifier, when NA, then function returns number of clusters inside stratum}
	\item{stratum}{Stratum identifier}
}
\details{}
\value{Function returns number of clusters inside estimation cell and stratum intersection or inside stratum}
\references{Adolt,R., Fejfar,J., Lanz,A. 2019. nFIESTA (new Forest Inventory ESTimation and Analysis) Estimation methods}
\author{\packageAuthor{nfiesta}}
\note{}
\seealso{}
\examples{
	fnClusterCount (data = fnSelectData(data = NFiestaData, estimate =   1), cell =   2, stratum = 2);	
	fnClusterCount (data = fnSelectData(data = NFiestaData, estimate =   1), cell =  NA, stratum = 2);
}