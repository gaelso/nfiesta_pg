#
# Copyright 2017, 2019 ÚHÚL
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

fnPairwiseInclusionDensity <-
function(ldsity, idsity)
{
#Function parameters:
#ldsity <- fnClusterLocalDensity(data = fnSelectData(data = NFiestaData, estimate = 3), stratum = 2);# Data.frame of cluster level local densities 
#idsity <- fnClusterInclusionDensity(data = fnSelectData(data = NFiestaData, estimate = 3));# Data.frame of cluster level inclusion densities

#rm(ldsity, idsity);
#rm(clusters, pair);

# This code merges data.frame of cluster level local densities with data.frame of cluster level inclusion densities (by composite cluster identifier)
clusters <- merge(ldsity, idsity, by = "cluster_cid", all.x = TRUE);
clusters <- clusters[c("cluster_cid", "stratum_id", "inside", "nf", "wf", "chi", "lambda", "yt", "pix")];

# Computation speed optimalization by omission clusters with zero local density
# In equation number 30 - the result of multiplication pairwise inclusion densitity pi(x,x') with zero local density ytd(x) or ytd(x') is zero. 
# Cluster pair that contains cluster with zero local density does not contribute to the sum in variance estimation. 
# Therefore there is no need to compute pairwise inclusion density pi(x,x') for cluster pairs, that contains clusters with zero local density ytd(x) or ytd(x')
clusters <- clusters[clusters$yt!= 0,];

# Creating pairs of clusters with none zero local density (cartesian product):
pair <- merge(clusters, clusters, by = NULL);
pair <- pair [c("cluster_cid.x", "cluster_cid.y", "stratum_id.x", "stratum_id.y", 
"inside.x", "inside.y", "yt.x", "yt.y",
"nf.x", "wf.x", "lambda.x", "chi.x", "chi.y", "pix.x", "pix.y")];
names(pair) <- c("clusterA", "clusterB", "stratumA", "stratumB", 
"inA", "inB", "ytA", "ytB",
 "nf", "wf", "lambda", "chiA", "chiB", "piA", "piB");

# Omission cluster pairs, where both members are the same cluster
pair <- pair[pair$clusterA != pair$clusterB,];

# This code calculates cluster level pairwise inclusion density
pair$piAB <- ifelse(pair$stratumA == pair$stratumB,

# For pairs of clusters belonging to the same stratum
# [Equation number 23]
((pair$nf - 1) * (pair$wf^2)) / (pair$chiA * pair$chiB * pair$nf * (pair$lambda^2)),

# For pairs of clusters belonging to different strata
(pair$piA * pair$piB) );

pair <- pair[c("clusterA", "clusterB", "stratumA", "stratumB", "inA", "inB", "ytA", "ytB", "piA", "piB", "piAB")];

# Contribution of the cluster pair into the sum in variance estimation
# [Equation number 30]
pair$component <-  pair$ytA * pair$ytB * ((pair$piAB - (pair$piA * pair$piB)) / (pair$piA * pair$piB * pair$piAB));

return(pair);

# Function returns cluster level pairwise inclusion densities as data.frame of cluster pairs with columns:
# clusterA - Composite cluster identifier (cluster identifier + panel identifier) of the first member in pair
# clusterB - Composite cluster identifier (cluster identifier + panel identifier) of the second member in pair
# stratumA - Stratum identifier of the first member in pair
# stratumB - Stratum identifier of the second member in pair
# inA - Boolean - first member is inside estimate cell and stratum intersection (or inside estimation cell)
# inB - Boolean - second member is inside estimate cell and stratum intersection (or inside estimation cell)
# ytA - Cluster level local density of the first member in pair
# ytB - Cluster level local density of the second member in pair
# piA - Cluster level inclusion density of the first member in pair
# piB - Cluster level inclusion density of the second member in pair
# piAB - Cluster level pairwise inclusion density of the cluster pair
# component - Contribution of the cluster pair into the sum in variance estimation
}
