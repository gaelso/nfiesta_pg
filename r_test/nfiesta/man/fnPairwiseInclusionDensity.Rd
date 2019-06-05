\name{fnPairwiseInclusionDensity}
\alias{fnPairwiseInclusionDensity}
\title{Cluster level pairwise inclusion densities}
\description{}
\usage{fnPairwiseInclusionDensity(ldsity, idsity)}
\arguments{
	\item{ldsity}{Data.frame of cluster level local densities}
	\item{idsity}{Data.frame of cluster level inclusion densities}
}
\details{}
\value{
Function returns cluster level pairwise inclusion densities as data.frame of cluster pairs with columns:
	\item{clusterA}{Composite cluster identifier (cluster identifier + panel identifier) of the first member in pair}
	\item{clusterB}{Composite cluster identifier (cluster identifier + panel identifier) of the second member in pair}
	\item{stratumA}{Stratum identifier of the first member in pair}
	\item{stratumB}{Stratum identifier of the second member in pair}
	\item{inA}{Boolean - first member is inside estimate cell and stratum intersection (or inside estimation cell)}
	\item{inB}{Boolean - second member is inside estimate cell and stratum intersection (or inside estimation cell)}
	\item{ytA}{Cluster level local density of the first member in pair}
	\item{ytB}{Cluster level local density of the second member in pair}
	\item{piA}{Cluster level inclusion density of the first member in pair}
	\item{piB}{Cluster level inclusion density of the second member in pair}
	\item{piAB}{Cluster level pairwise inclusion density of the cluster pair}
	\item{component}{Contribution of the cluster pair into the sum in variance estimation}
}
\references{Adolt,R., Fejfar,J., Lanz,A. 2019. nFIESTA (new Forest Inventory ESTimation and Analysis) Estimation methods}
\author{\packageAuthor{nfiesta}}
\note{}
\seealso{}
\examples{
	head(fnPairwiseInclusionDensity(ldsity = fnClusterLocalDensity(fnSelectData(data = NFiestaData, estimate = 1), stratum = 2), idsity = fnClusterInclusionDensity(data = fnSelectData(data = NFiestaData, estimate = 1)) ));
}