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

fnReadTestResults <-
function(file)
{
result <- setNames(data.frame(matrix(ncol = 3, nrow = 0)), c("est_id", "point", "var"));
lns <- readLines(con = file);
for(i in 1:length(lns)) {
ln <- unlist(strsplit(trimws(lns[i]), c(" ")));
ln <- as.numeric(ln[!is.na(suppressWarnings(as.numeric(ln)))]);
if (length(ln) == 3) {
result <- rbind(result, data.frame(est_id = ln[1], point = ln[2], var = ln[3]));
}
}
return(result);
}
