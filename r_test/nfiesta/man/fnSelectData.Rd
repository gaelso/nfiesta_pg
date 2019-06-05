\name{fnSelectData}
\alias{fnSelectData}
\title{Data selection for estimate computation}
\description{}
\usage{fnSelectData(data, estimate)}
\arguments{
	\item{data}{Input data (list of data.frames obtained by function fnLoadData)}
	\item{estimate}{Estimate identifier}
}
\details{}
\value{
Function returns list of data.frames:
	\item{Plots}{Inventory plots data.frame}
	\item{Target}{Main variable plot level local densities data.frame}
	\item{Aux}{Auxiliary variables plot level local densities data.frame}
	\item{Cell}{Inventory plots to estimation cell mapping data.frame}
	\item{Param}{Inventory plots to parametrization area mapping data.frame}
	\item{Model}{Auxiliary variables list with its known totals data.frame}
	\item{Panel}{Panels configuration data.frame}
	\item{Conf}{Estimates configuration data.frame}
}
\references{Adolt,R., Fejfar,J., Lanz,A. 2019. nFIESTA (new Forest Inventory ESTimation and Analysis) Estimation methods}
\author{\packageAuthor{nfiesta}}
\note{}
\seealso{}
\examples{
	ForestAreaData  <- fnSelectData(data = NFiestaData, estimate = 3);
	GDomainAreaData <- fnSelectData(data = NFiestaData, estimate = 4);
}