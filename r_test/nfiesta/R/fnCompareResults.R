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

fnCompareResults <-
function(results, test, by = NA, omit_na = FALSE)
{
# results <- Result2pTotal;
# test    <- FullStackTest;
# rm(results, test, by);
# rm (a, total, ratio);

total <- results$Total[,c("est_id", "total", "var")];
ratio <- results$Ratio[,c("est_id", "ratio", "var")];
names(total) <- c("est_id", "point", "var");
names(ratio) <- c("est_id", "point", "var");

a <- rbind(total, ratio);
a <- merge(a, test, by = "est_id", all.x = TRUE);
names(a) <- c("est_id", "point", "var", "point_test", "var_test");

if (omit_na)
{
if (by == "point")
{
a <- a[!is.na(a$point - a$point_test),];
}
if (by == "var")
{
a <- a[!is.na(a$var - a$var_test),];
}
}

a$point_diff <- abs(ifelse(is.na(a$point), 0, a$point) - ifelse(is.na(a$point_test), 0, a$point_test));
a$var_diff   <- abs(ifelse(is.na(a$var), 0, a$var)     - ifelse(is.na(a$var_test), 0, a$var_test));

if ( is.na(by) ) {
a <- a[order(a$est_id),];
}
else {
if (by == "point") {
a <- a[!is.na(a$point_diff),];
a$point_rank <- rank(a$point_diff);
a <- a[order(-a$point_rank),];
}
else {
if (by == "var") {
a <- a[!is.na(a$var_diff),];
a$var_rank <- rank(a$var_diff);
a <- a[order(-a$var_rank),];
}
else {
a <- a[order(a$est_id),];
}
}
}
a <- a[,c("est_id", "point", "var", "point_test", "var_test", "point_diff", "var_diff")];

return (a);
}
