#
# Copyright 2017, 2020 ÚHÚL
#
# Licensed under the EUPL, Version 1.2 or – as soon they will be approved by the European Commission - subsequent versions of the EUPL (the "Licence");
# You may not use this work except in compliance with the Licence.
# You may obtain a copy of the Licence at:
#
# https://joinup.ec.europa.eu/software/page/eupl
#
# Unless required by applicable law or agreed to in writing, software distributed under the Licence is distributed on an "AS IS" basis,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the Licence for the specific language governing permissions and limitations under the Licence.
#

fnRelativeWeightsSum <-
function(data, cell, stratum)
{
#Function parameters:
#data <- fnSelectData(data = NFiestaData, estimate = 3);# Input data (list of data.frames obtained for estimate identifier by function fnSelectData)
#cell <- 2;# Estimation cell identifier, when NA, then function returns sum of cluster relative weights inside stratum
#stratum <- 2;# Stratum identifier

#rm(data, cell, stratum);
#rm(plots, result, s, w);

plots <- data$Plots;

if( !is.na(stratum) ) {
# Subset of plots inside estimation cell and stratum intersection
if( !is.na(cell) ) { s <- plots[plots$stratum_id == stratum & plots$cell_id == cell,]; }

# Subset of plots inside stratum
else { s <- plots[plots$stratum_id == stratum,]; }

}
else {
stop ("Stratum identifier may not be NULL!");
}

# Inventory plots aggregation by composite cluster identifier
# Aggregation function returns relative weight for cluster
w <- aggregate(s$chi, by = list(s$cluster_cid), FUN = function(chi){return(chi[1]);});
names(w) = c("cluster_cid", "chi");

result <- sum(w$chi);

return (result);

# Function returns sum of cluster relative weights inside estimation cell and stratum intersection or inside stratum
}
