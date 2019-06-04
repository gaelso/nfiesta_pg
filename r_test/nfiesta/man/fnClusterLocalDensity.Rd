\name{fnClusterLocalDensity}
\alias{fnClusterLocalDensity}
\title{Cluster level local densities in intersection of the estimation cell and the stratum}
\description{}
\usage{fnClusterLocalDensity(data, stratum = NA, aux = NA)}
\arguments{
	\item{data}{Input data (list of data.frames obtained for estimate identifier by function fnSelectData)}
	\item{stratum}{Stratum identifier, default NA value determines cluster level local densities computation for whole estimation cell (without intersection with strata)}
	\item{aux}{Auxiliary variable identifier, default NA value codes main variable}
}
\details{}
\value{
Function returns cluster level local densities as data.frame with columns:
	\item{cluster_cid}{Composite cluster identifier (cluster identifier + panel identifier)}
	\item{yt}{Cluster level local density}
	\item{inside}{Boolean - cluster is inside estimate cell and stratum intersection (or inside estimate cell when stratum is NA). Cluster is inside intersection (or cell), when at least one of its plots is inside intersection (or cell).}
	\item{cell_id}{List of cells hits by cluster plots (text divided by pipe character)}
	\item{plot_id}{List of cluster plots (text divided by pipe character)}
}
\references{Adolt,R., Fejfar,J., Lanz,A. 2019. nFIESTA (new Forest Inventory ESTimation and Analysis) Estimation methods}
\author{\packageAuthor{nfiesta}}
\note{}
\seealso{}
\examples{
	head ( fnClusterLocalDensity(data = fnSelectData(data = NFiestaData, estimate =   1), stratum = 2), n = 20);
	head ( fnClusterLocalDensity(data = fnSelectData(data = NFiestaData, estimate =   1)),              n = 20);
}