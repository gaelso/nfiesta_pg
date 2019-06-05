\name{fnLoadData}
\alias{fnLoadData}
\title{Load data from PostgreSQL database}
\description{}
\usage{fnLoadData(host = NA, port = NA, dbname = NA, schema = NA, user = NA, password = NA)}
\arguments{
	\item{host}{IP adress of database server}
	\item{port}{TCP port of database server}
	\item{dbname}{Database name}
	\item{schema}{Database schema name}
	\item{user}{User name}
	\item{password}{User password}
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
	NFiestaData   <- fnLoadData(host = "127.0.0.1", port = "5434", dbname = "contrib_regression", schema = "nfiesta_test", user = "vagrant", password = "vagrant");
	NFiestaData   <- fnLoadData();
}