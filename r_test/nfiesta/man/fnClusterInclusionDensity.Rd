\name{fnClusterInclusionDensity}
\alias{fnClusterInclusionDensity}
\title{Cluster level inclusion densities}
\description{}
\usage{fnClusterInclusionDensity(data)}
\arguments{
	\item{data}{Input data (list of data.frames obtained for estimate identifier by function fnSelectData)}
}
\details{}
\value{
Function returns cluster level inclusion densities as data.frame with columns:
	\item{cluster_cid}{Composite cluster identifier (cluster identifier + panel identifier)}
	\item{stratum_id}{Stratum identifier}
	\item{nf}{Number of clusters inside stratum}
	\item{wf}{Sum of cluster relative weights inside stratum}
	\item{chi}{Cluster level relative weight}
	\item{lambda}{Total area of the sampling frame (that means area of the stratum + area of its buffer)}
	\item{fx}{Cluster level probability density}
	\item{pix}{Cluster level inclusion density}
	\item{w}{Cluster level sampling weight}
}
\references{Adolt,R., Fejfar,J., Lanz,A. 2019. nFIESTA (new Forest Inventory ESTimation and Analysis) Estimation methods}
\author{\packageAuthor{nfiesta}}
\note{}
\seealso{}
\examples{
	head (fnClusterInclusionDensity(data = fnSelectData(data = NFiestaData, estimate = 1)), n = 20);
}