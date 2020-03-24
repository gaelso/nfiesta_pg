1) install R:

```bash
sudo apt-get update
sudo apt-get install r-base r-base-dev
```

2)	install required package(s) in R:

run R as root
```bash
sudo R
```

and in R Console type:
```R
install.packages("RPostgreSQL");
q();
```

3) install nfiesta package:

```bash
sudo R CMD INSTALL nfiesta_1.2.tar.gz
```

4) basic usage of nfiesta package:

run R as current user
```bash
R
```

and in R Console type:
```R
library(nfiesta);				# this code loads nfiesta package functions
data <- fnLoadData();				# this code connects to nfiesta_test database and loads data for estimate computation
fnEstimate(data, 143, verbose = TRUE);		# this code calculates estimate number 143 from data and prints results on screen
fnEstimate(data, 628, verbose = TRUE);		# this code calculates estimate number 628 from data and prints results on screen
```
