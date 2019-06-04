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

	####################################################################################################
	#	Independent implementation of estimates computation in nfiesta system
	#	Regression tests of the nFIESTA functions in R
	####################################################################################################

	fnTestLoadData <- function()
	{
		# rm(result, data);
		result <- TRUE;
		data   <- fnLoadData(host = "127.0.0.1", port = "5434", dbname = "contrib_regression", schema = "nfiesta_test", user = "vagrant", password = "vagrant");

#		head(data$Plots);
#		head(data$Target);
#		head(data$Aux);
#		head(data$Model);
#		head(data$Param);
#		head(data$Panel);
#		head(data$Conf);

		result <- result & ( nrow(data$Plots)  == 27921 );
		result <- result & ( nrow(data$Target) == 64508 );
		result <- result & ( nrow(data$Aux)	   == 15187 );
		result <- result & ( nrow(data$Cell)   == 45470 );
		result <- result & ( nrow(data$Param)  == 60475 );
		result <- result & ( nrow(data$Model)  ==   127 );
		result <- result & ( nrow(data$Panel)  ==  2583 );
		result <- result & ( nrow(data$Conf)   ==  1362 );

		if (result) { print("OK"); }
		else		{ warning("fnLoadData test failed"); }

		NFiestaData   <<- data;
	}

	fnTestLoadData();
	Sys.sleep(1);
	rm (fnTestLoadData);


	####################################################################################################

	fnTestSelectData <- function(data)
	{
		# rm(result, ForestInLRAreaData, NonForestInLRAreaData, ForestAreaData, GDomainAreaData, ForestInLRAreaRegData);
		# rm(ForestInLRAreaInspireData, NonForestInLRAreaInspireData, ForestAreaInspireData, GDomainAreaInspireData, ForestInLRAreaInspireRegData);

		result <- TRUE;

		# inventory plots for total forest area estimate | estimation cell: 2 | estimation cell collection: NFR | reference year set: 2011-2015 | area domain category: forest in land register | subpopulation category: all

		ForestInLRAreaData <- fnSelectData(data = data, estimate = 1);

		result <- result & ( nrow(ForestInLRAreaData$Plots)  ==  1442 );
		result <- result & ( nrow(ForestInLRAreaData$Target) ==  1442 );
		result <- result & ( nrow(ForestInLRAreaData$Aux)    ==  1442 );
		result <- result & ( nrow(ForestInLRAreaData$Cell)   == 15096 );
		result <- result & ( nrow(ForestInLRAreaData$Param)  ==     0 );
		result <- result & ( nrow(ForestInLRAreaData$Model)  ==     0 );
		result <- result & ( nrow(ForestInLRAreaData$Panel)  ==     1 );
		result <- result & ( nrow(ForestInLRAreaData$Conf)   ==     1 );

		# inventory plots for total forest area estimate | estimation cell: 2 | estimation cell collection: NFR | reference year set: 2011-2015 | area domain category: non-forest in land register | subpopulation category: all

		NonForestInLRAreaData <- fnSelectData(data = data, estimate = 2);

		result <- result & ( nrow(NonForestInLRAreaData$Plots)  ==  1442 );
		result <- result & ( nrow(NonForestInLRAreaData$Target) ==  1442 );
		result <- result & ( nrow(NonForestInLRAreaData$Aux)    ==  1442 );
		result <- result & ( nrow(NonForestInLRAreaData$Cell)   == 15096 );
		result <- result & ( nrow(NonForestInLRAreaData$Param)  ==     0 );
		result <- result & ( nrow(NonForestInLRAreaData$Model)  ==     0 );
		result <- result & ( nrow(NonForestInLRAreaData$Panel)  ==     1 );
		result <- result & ( nrow(NonForestInLRAreaData$Conf)   ==     1 );

		# inventory plots for total forest area estimate  | estimation cell: 2 | estimation cell collection: NFR | reference year set: 2011-2015 | area domain category: all | subpopulation category: all

		ForestAreaData <- fnSelectData(data = data, estimate = 3);

		result <- result & ( nrow(ForestAreaData$Plots)  ==  1442 );
		result <- result & ( nrow(ForestAreaData$Target) ==  1442 );
		result <- result & ( nrow(ForestAreaData$Aux)    ==  1442 );
		result <- result & ( nrow(ForestAreaData$Cell)   == 15096 );
		result <- result & ( nrow(ForestAreaData$Param)  ==     0 );
		result <- result & ( nrow(ForestAreaData$Model)  ==     0 );
		result <- result & ( nrow(ForestAreaData$Panel)  ==     1 );
		result <- result & ( nrow(ForestAreaData$Conf)   ==     1 );

		# inventory plots for total geographical domain area estimate | estimation cell: 2 | estimation cell collection: NFR | reference year set: 2011-2015 | area domain category: all | subpopulation category: all

		GDomainAreaData <- fnSelectData(data = data, estimate = 4);

		result <- result & ( nrow(GDomainAreaData$Plots)  ==  1442 );
		result <- result & ( nrow(GDomainAreaData$Target) ==  1442 );
		result <- result & ( nrow(GDomainAreaData$Aux)    ==  1442 );
		result <- result & ( nrow(GDomainAreaData$Cell)   == 15096 );
		result <- result & ( nrow(GDomainAreaData$Param)  ==     0 );
		result <- result & ( nrow(GDomainAreaData$Model)  ==     0 );
		result <- result & ( nrow(GDomainAreaData$Panel)  ==     1 );
		result <- result & ( nrow(GDomainAreaData$Conf)   ==     1 );

		# inventory plots for total forest area estimate | estimation cell: 109 | estimation cell collection: INSPIRE25x25km | reference year set: 2011-2015 | area domain category: forest in land register | subpopulation category: all

		ForestInLRAreaInspireData <- fnSelectData(data = data, estimate = 249);

		result <- result & ( nrow(ForestInLRAreaInspireData$Plots)  ==  3256 );
		result <- result & ( nrow(ForestInLRAreaInspireData$Target) ==  3256 );
		result <- result & ( nrow(ForestInLRAreaInspireData$Aux)    ==  3256 );
		result <- result & ( nrow(ForestInLRAreaInspireData$Cell)   == 15187 );
		result <- result & ( nrow(ForestInLRAreaInspireData$Param)  ==     0 );
		result <- result & ( nrow(ForestInLRAreaInspireData$Model)  ==     0 );
		result <- result & ( nrow(ForestInLRAreaInspireData$Panel)  ==     2 );
		result <- result & ( nrow(ForestInLRAreaInspireData$Conf)   ==     1 );

		# inventory plots for total forest area estimate | estimation cell: 109 | estimation cell collection: INSPIRE25x25km | reference year set: 2011-2015 | area domain category: non-forest in land register | subpopulation category: all

		NonForestInLRAreaInspireData <- fnSelectData(data = data, estimate = 250);
		
		result <- result & ( nrow(NonForestInLRAreaInspireData$Plots)  ==  3256 );
		result <- result & ( nrow(NonForestInLRAreaInspireData$Target) ==  3256 );
		result <- result & ( nrow(NonForestInLRAreaInspireData$Aux)    ==  3256 );
		result <- result & ( nrow(NonForestInLRAreaInspireData$Cell)   == 15187 );
		result <- result & ( nrow(NonForestInLRAreaInspireData$Param)  ==     0 );
		result <- result & ( nrow(NonForestInLRAreaInspireData$Model)  ==     0 );
		result <- result & ( nrow(NonForestInLRAreaInspireData$Panel)  ==     2 );
		result <- result & ( nrow(NonForestInLRAreaInspireData$Conf)   ==     1 );

		# inventory plots for total forest area estimate | estimation cell: 109 | estimation cell collection: INSPIRE25x25km | reference year set: 2011-2015 | area domain category: all | subpopulation category: all

		ForestAreaInspireData <- fnSelectData(data = data, estimate = 251);

		result <- result & ( nrow(ForestAreaInspireData$Plots)  ==  3256 );
		result <- result & ( nrow(ForestAreaInspireData$Target) ==  3256 );
		result <- result & ( nrow(ForestAreaInspireData$Aux)    ==  3256 );
		result <- result & ( nrow(ForestAreaInspireData$Cell)   == 15187 );
		result <- result & ( nrow(ForestAreaInspireData$Param)  ==     0 );
		result <- result & ( nrow(ForestAreaInspireData$Model)  ==     0 );
		result <- result & ( nrow(ForestAreaInspireData$Panel)  ==     2 );
		result <- result & ( nrow(ForestAreaInspireData$Conf)   ==     1 );

		# inventory plots for total geographical domain area estimate | estimation cell: 109 | estimation cell collection: INSPIRE25x25km | reference year set: 2011-2015 | area domain category: all | subpopulation category: all

		GDomainAreaInspireData <- fnSelectData(data = data, estimate = 252);

		result <- result & ( nrow(GDomainAreaInspireData$Plots)  ==  3256 );
		result <- result & ( nrow(GDomainAreaInspireData$Target) ==  3256 );
		result <- result & ( nrow(GDomainAreaInspireData$Aux)    ==  3256 );
		result <- result & ( nrow(GDomainAreaInspireData$Cell)   == 15187 );
		result <- result & ( nrow(GDomainAreaInspireData$Param)  ==     0 );
		result <- result & ( nrow(GDomainAreaInspireData$Model)  ==     0 );
		result <- result & ( nrow(GDomainAreaInspireData$Panel)  ==     2 );
		result <- result & ( nrow(GDomainAreaInspireData$Conf)   ==     1 );

		# inventory plots for total forest area estimate | estimation cell: 2 | estimation cell collection: NFR | reference year set: 2011-2015 | area domain category: forest in land register | subpopulation category: all | model: forest from OLIL | parametrization area: PLO27

		ForestInLRAreaRegData <- fnSelectData(data = data, estimate = 533);

		result <- result & ( nrow(ForestInLRAreaRegData$Plots)  	==  1442 );
		result <- result & ( nrow(ForestInLRAreaRegData$Target) 	==  1442 );
		result <- result & ( nrow(ForestInLRAreaRegData$Aux)		==  1442 );
		result <- result & ( nrow(ForestInLRAreaRegData$Cell)		== 15096 );
		result <- result & ( nrow(ForestInLRAreaRegData$Param)  	==   336 );
		result <- result & ( nrow(ForestInLRAreaRegData$Model)  	==   127 );
		result <- result & ( nrow(ForestInLRAreaRegData$Panel)  	==     1 );
		result <- result & ( nrow(ForestInLRAreaRegData$Conf)		==     1 );

		# inventory plots for total forest area estimate | estimation cell: 109 | estimation cell collection: INSPIRE25x25km | reference year set: 2011-2015 | area domain category: forest in land register | subpopulation category: all | model: forest from OLIL | parametrization area: MS

		ForestInLRAreaInspireRegData <- fnSelectData(data = data, estimate = 655);

		result <- result & ( nrow(ForestInLRAreaInspireRegData$Plots)  	==  8606 );
		result <- result & ( nrow(ForestInLRAreaInspireRegData$Target) 	==  8606 );
		result <- result & ( nrow(ForestInLRAreaInspireRegData$Aux)		==  8606 );
		result <- result & ( nrow(ForestInLRAreaInspireRegData$Cell)	== 15187 );
		result <- result & ( nrow(ForestInLRAreaInspireRegData$Param)  	==  7165 );
		result <- result & ( nrow(ForestInLRAreaInspireRegData$Model)  	==   127 );
		result <- result & ( nrow(ForestInLRAreaInspireRegData$Panel)  	==     4 );
		result <- result & ( nrow(ForestInLRAreaInspireRegData$Conf)	==     1 );

		if (result) { print("OK"); }
		else		{ warning("fnTestSelectData test failed"); }
	}

	fnTestSelectData(NFiestaData);
	Sys.sleep(1);
	rm (fnTestSelectData);


	####################################################################################################

	fnTestClusterLocalDensity <- function(data)
	{
		# rm(result);
		result <- TRUE;

		# Main variable:

		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate =   1), stratum = 2)$yt) ==  124 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate =   2), stratum = 2)$yt) ==    4 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate =   3), stratum = 2)$yt) ==  128 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate =   4), stratum = 2)$yt) ==  162 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 249), stratum = 5)$yt) ==    0 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 250), stratum = 5)$yt) ==    2 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 251), stratum = 5)$yt) ==    2 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 252), stratum = 5)$yt) ==   26 );

		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate =   1))$yt) == 124 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate =   2))$yt) ==   4 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate =   3))$yt) == 128 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate =   4))$yt) == 162 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 249))$yt) ==  45 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 250))$yt) ==   5 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 251))$yt) ==  50 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 252))$yt) == 156 );

		# Auxiliary variable:

		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate =   1), stratum = 2, aux = 5)$yt) == 129 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate =   2), stratum = 2, aux = 5)$yt) == 129 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate =   3), stratum = 2, aux = 5)$yt) == 129 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate =   4), stratum = 2, aux = 5)$yt) == 129 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 249), stratum = 5, aux = 5)$yt) ==   1 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 250), stratum = 5, aux = 5)$yt) ==   1 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 251), stratum = 5, aux = 5)$yt) ==   1 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 252), stratum = 5, aux = 5)$yt) ==   1 );

		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate =   1), aux = 5)$yt) == 129 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate =   2), aux = 5)$yt) == 129 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate =   3), aux = 5)$yt) == 129 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate =   4), aux = 5)$yt) == 129 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 249), aux = 5)$yt) ==  51 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 250), aux = 5)$yt) ==  51 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 251), aux = 5)$yt) ==  51 );
		result <- result & ( sum(fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 252), aux = 5)$yt) ==  51 );

		result <- result & ( nrow(fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 1), stratum = 2)) == 1442 );

		if (result) { print("OK"); }
		else		{ warning("fnTestClusterLocalDensity test failed"); }
	}

	fnTestClusterLocalDensity(NFiestaData);
	Sys.sleep(1);
	rm (fnTestClusterLocalDensity);


	####################################################################################################

	fnTestTractLocalDensity <- function(data)
	{
		# rm(result);
		result <- TRUE;

		# Main variable:

		result <- result & ( sum(fnTractLocalDensity(data = fnSelectData(data = data, estimate = 533))$ytP)	==  124.0 );
		result <- result & ( sum(fnTractLocalDensity(data = fnSelectData(data = data, estimate = 534))$ytP)	==    4.0 );
		result <- result & ( sum(fnTractLocalDensity(data = fnSelectData(data = data, estimate = 699))$ytP)	==  128.0 );

		result <- result & ( sum(fnTractLocalDensity(data = fnSelectData(data = data, estimate = 697))$ytP)	== 1371.5 );
		result <- result & ( sum(fnTractLocalDensity(data = fnSelectData(data = data, estimate = 698))$ytP)	==  123.0 );
		result <- result & ( sum(fnTractLocalDensity(data = fnSelectData(data = data, estimate = 781))$ytP)	== 1494.5 );

		result <- result & ( sum(fnTractLocalDensity(data = fnSelectData(data = data, estimate = 655))$ytP)	== 1371.5 );
		result <- result & ( sum(fnTractLocalDensity(data = fnSelectData(data = data, estimate = 656))$ytP)	==  123.0 );
		result <- result & ( sum(fnTractLocalDensity(data = fnSelectData(data = data, estimate = 760))$ytP)	== 1494.5 );

		# Auxiliary variable:

		result <- result & ( sum(fnTractLocalDensity(data = fnSelectData(data = data, estimate = 533), aux = 5)$ytP) ==  129.0 );
		result <- result & ( sum(fnTractLocalDensity(data = fnSelectData(data = data, estimate = 534), aux = 5)$ytP) ==  129.0 );
		result <- result & ( sum(fnTractLocalDensity(data = fnSelectData(data = data, estimate = 699), aux = 5)$ytP) ==  129.0 );

		result <- result & ( sum(fnTractLocalDensity(data = fnSelectData(data = data, estimate = 697), aux = 5)$ytP) == 1553.5 );
		result <- result & ( sum(fnTractLocalDensity(data = fnSelectData(data = data, estimate = 698), aux = 5)$ytP) == 1553.5 );
		result <- result & ( sum(fnTractLocalDensity(data = fnSelectData(data = data, estimate = 781), aux = 5)$ytP) == 1553.5 );


		result <- result & ( sum(fnTractLocalDensity(data = fnSelectData(data = data, estimate = 655), aux = 5)$ytP) == 1553.5 );
		result <- result & ( sum(fnTractLocalDensity(data = fnSelectData(data = data, estimate = 656), aux = 5)$ytP) == 1553.5 );
		result <- result & ( sum(fnTractLocalDensity(data = fnSelectData(data = data, estimate = 760), aux = 5)$ytP) == 1553.5 );

		result <- result & ( nrow(fnTractLocalDensity(data = fnSelectData(data = data, estimate = 697))) == 6544 );
	
		if (result) { print("OK"); }
		else		{ warning("fnTestTractLocalDensity test failed"); }
	}

	fnTestTractLocalDensity(NFiestaData);
	Sys.sleep(1);
	rm (fnTestTractLocalDensity);


	####################################################################################################

	fnTestClusterCount <- function(data)
	{
		# rm(result);
		result <- TRUE;

		result <- result & ( fnClusterCount (data = fnSelectData(data = data, estimate =   1), cell =   2, stratum = 2) ==  162 );
		result <- result & ( fnClusterCount (data = fnSelectData(data = data, estimate =   1), cell =  NA, stratum = 2) == 1442 );

		result <- result & ( fnClusterCount (data = fnSelectData(data = data, estimate =   2), cell =   2, stratum = 2) ==  162 );
		result <- result & ( fnClusterCount (data = fnSelectData(data = data, estimate =   2), cell =  NA, stratum = 2) == 1442 );

		result <- result & ( fnClusterCount (data = fnSelectData(data = data, estimate =   3), cell =   2, stratum = 2) ==  162 );
		result <- result & ( fnClusterCount (data = fnSelectData(data = data, estimate =   3), cell =  NA, stratum = 2) == 1442 );

		result <- result & ( fnClusterCount (data = fnSelectData(data = data, estimate =   4), cell =   2, stratum = 2) ==  162 );
		result <- result & ( fnClusterCount (data = fnSelectData(data = data, estimate =   4), cell =  NA, stratum = 2) == 1442 );

		result <- result & ( fnClusterCount (data = fnSelectData(data = data, estimate = 249), cell = 109, stratum = 5) ==   26 );
		result <- result & ( fnClusterCount (data = fnSelectData(data = data, estimate = 249), cell =  NA, stratum = 5) == 1814 );

		result <- result & ( fnClusterCount (data = fnSelectData(data = data, estimate = 250), cell = 109, stratum = 5) ==   26 );
		result <- result & ( fnClusterCount (data = fnSelectData(data = data, estimate = 250), cell =  NA, stratum = 5) == 1814 );

		result <- result & ( fnClusterCount (data = fnSelectData(data = data, estimate = 251), cell = 109, stratum = 5) ==   26 );
		result <- result & ( fnClusterCount (data = fnSelectData(data = data, estimate = 251), cell =  NA, stratum = 5) == 1814 );

		result <- result & ( fnClusterCount (data = fnSelectData(data = data, estimate = 252), cell = 109, stratum = 5) ==   26 );
		result <- result & ( fnClusterCount (data = fnSelectData(data = data, estimate = 252), cell =  NA, stratum = 5) == 1814 );

		if (result) { print("OK"); }
		else		{ warning("fnClusterCount test failed"); }
	}

	fnTestClusterCount(NFiestaData);
	Sys.sleep(1);
	rm (fnTestClusterCount);

	####################################################################################################

	fnTestRelativeWeightsSum <- function(data)
	{
		# rm(result);
		result <- TRUE;

		result <- result & ( fnRelativeWeightsSum (data = fnSelectData(data = data, estimate =   1), cell =   2, stratum = 2) ==  162 );
		result <- result & ( fnRelativeWeightsSum (data = fnSelectData(data = data, estimate =   1), cell =  NA, stratum = 2) == 1442 );

		result <- result & ( fnRelativeWeightsSum (data = fnSelectData(data = data, estimate =   2), cell =   2, stratum = 2) ==  162 );
		result <- result & ( fnRelativeWeightsSum (data = fnSelectData(data = data, estimate =   2), cell =  NA, stratum = 2) == 1442 );

		result <- result & ( fnRelativeWeightsSum (data = fnSelectData(data = data, estimate =   3), cell =   2, stratum = 2) ==  162 );
		result <- result & ( fnRelativeWeightsSum (data = fnSelectData(data = data, estimate =   3), cell =  NA, stratum = 2) == 1442 );

		result <- result & ( fnRelativeWeightsSum (data = fnSelectData(data = data, estimate =   4), cell =   2, stratum = 2) ==  162 );
		result <- result & ( fnRelativeWeightsSum (data = fnSelectData(data = data, estimate =   4), cell =  NA, stratum = 2) == 1442 );

		result <- result & ( fnRelativeWeightsSum (data = fnSelectData(data = data, estimate = 249), cell = 109, stratum = 5) ==   26 );
		result <- result & ( fnRelativeWeightsSum (data = fnSelectData(data = data, estimate = 249), cell =  NA, stratum = 5) == 1814 );

		result <- result & ( fnRelativeWeightsSum (data = fnSelectData(data = data, estimate = 250), cell = 109, stratum = 5) ==   26 );
		result <- result & ( fnRelativeWeightsSum (data = fnSelectData(data = data, estimate = 250), cell =  NA, stratum = 5) == 1814 );

		result <- result & ( fnRelativeWeightsSum (data = fnSelectData(data = data, estimate = 251), cell = 109, stratum = 5) ==   26 );
		result <- result & ( fnRelativeWeightsSum (data = fnSelectData(data = data, estimate = 251), cell =  NA, stratum = 5) == 1814 );

		result <- result & ( fnRelativeWeightsSum (data = fnSelectData(data = data, estimate = 252), cell = 109, stratum = 5) ==   26 );
		result <- result & ( fnRelativeWeightsSum (data = fnSelectData(data = data, estimate = 252), cell =  NA, stratum = 5) == 1814 );

		if (result) { print("OK"); }
		else		{ warning("fnRelativeWeightsSum test failed"); }
	}

	fnTestRelativeWeightsSum(NFiestaData);
	Sys.sleep(1);
	rm(fnTestRelativeWeightsSum);

	####################################################################################################

	fnTestClusterInclusionDensity <- function(data)
	{
		# rm(result);
		result <- TRUE;

		result <- result & ( round(   sum(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate =   1))$pix),6)    == round(3.608434,   6) );
		result <- result & ( round(unique(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate =   1))$pix),8)    == round(0.00250238, 8) );

		result <- result & ( round(   sum(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate =   2))$pix),6)    == round(3.608434,   6) );
		result <- result & ( round(unique(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate =   2))$pix),8)    == round(0.00250238, 8) );

		result <- result & ( round(   sum(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate =   3))$pix),6)    == round(3.608434,   6) );
		result <- result & ( round(unique(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate =   3))$pix),8)    == round(0.00250238, 8) );

		result <- result & ( round(   sum(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate =   4))$pix),6)    == round(3.608434,   6) );
		result <- result & ( round(unique(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate =   4))$pix),8)    == round(0.00250238, 8) );

		result <- result & ( round(   sum(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 249))$pix),6)    == round(8.132244,   6) );
		result <- result & ( round(unique(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 249))$pix)[1],8) == round(0.00249383, 8) );
		result <- result & ( round(unique(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 249))$pix)[2],8) == round(0.00250238, 8) );

		result <- result & ( round(   sum(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 250))$pix),6)    == round(8.132244,   6) );
		result <- result & ( round(unique(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 250))$pix)[1],8) == round(0.00249383, 8) );
		result <- result & ( round(unique(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 250))$pix)[2],8) == round(0.00250238, 8) );

		result <- result & ( round(   sum(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 251))$pix),6)    == round(8.132244,   6) );
		result <- result & ( round(unique(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 251))$pix)[1],8) == round(0.00249383, 8) );
		result <- result & ( round(unique(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 251))$pix)[2],8) == round(0.00250238, 8) );

		result <- result & ( round(   sum(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 252))$pix),6)    == round(8.132244,   6) );
		result <- result & ( round(unique(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 252))$pix)[1],8) == round(0.00249383, 8) );
		result <- result & ( round(unique(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 252))$pix)[2],8) == round(0.00250238, 8) );

		result <- result & ( nrow(fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 1))) == 1442 );

		if (result) { print("OK"); }
		else		{ warning("fnClusterInclusionDensity test failed"); }
	}

	fnTestClusterInclusionDensity(NFiestaData);
	Sys.sleep(1);
	rm (fnTestClusterInclusionDensity);

	####################################################################################################

	fnTestPairwiseInclusionDensity <- function(data)
	{
		# rm(result);
		result <- TRUE;

		result <- result & ( round (
			sum(fnPairwiseInclusionDensity(ldsity = fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 1), stratum = 2),
						 		 idsity = fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 1)))$piAB), 8)			== round(0.09544046, 8) );
		result <- result & ( round (
			unique(fnPairwiseInclusionDensity(ldsity = fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 1), stratum = 2),
						                idsity = fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 1)))$piAB), 12)		== round(6.25757e-06, 12) );

		result <- result & ( round (
			sum(fnPairwiseInclusionDensity(ldsity = fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 2), stratum = 2),
						 		 idsity = fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 2)))$piAB), 11)			== round(7.509084e-05, 11) );
		result <- result & ( round (
			unique(fnPairwiseInclusionDensity(ldsity = fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 2), stratum = 2),
						                idsity = fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 2)))$piAB), 12)		== round(6.25757e-06, 12) );

		result <- result & ( round (
			sum(fnPairwiseInclusionDensity(ldsity = fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 3), stratum = 2),
						 		 idsity = fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 3)))$piAB), 7)			== round(0.1017231, 7) );
		result <- result & ( round (
			unique(fnPairwiseInclusionDensity(ldsity = fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 3), stratum = 2),
						                idsity = fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 3)))$piAB), 12)		== round(6.25757e-06, 12) );

		result <- result & ( round (
			sum(fnPairwiseInclusionDensity(ldsity = fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 4), stratum = 2),
						 		 idsity = fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 4)))$piAB), 7)			== round(0.1632099, 7) );
		result <- result & ( round (
			unique(fnPairwiseInclusionDensity(ldsity = fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 4), stratum = 2),
						                idsity = fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 4)))$piAB), 12)		== round(6.25757e-06, 12) );

		result <- result & (
			nrow(fnPairwiseInclusionDensity(ldsity = fnClusterLocalDensity(data = fnSelectData(data = data, estimate = 1), stratum = 2),
			             			  idsity = fnClusterInclusionDensity(data = fnSelectData(data = data, estimate = 1))))				== 15252 );

		if (result) { print("OK"); }
		else		{ warning("fnClusterInclusionDensity test failed"); }
	}

	fnTestPairwiseInclusionDensity(NFiestaData);
	Sys.sleep(1);
	rm (fnTestPairwiseInclusionDensity);

	####################################################################################################

	rm (NFiestaData);

