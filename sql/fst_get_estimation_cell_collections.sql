--------------------------------------------------------------------------------;
--	fn_api_get_panel_refyearset_groups4stratum
--------------------------------------------------------------------------------;

	-- All panel reference year set groups:

		SELECT nfiesta.fn_api_get_panel_refyearset_groups4stratum();


	-- All panel reference year set groups for selected stratum:

		SELECT nfiesta.fn_api_get_panel_refyearset_groups4stratum(null, 4);


	-- Simple panel reference year set groups for all strata:

		SELECT nfiesta.fn_api_get_panel_refyearset_groups4stratum(true, null);


	-- Simple panel reference year set groups for selected stratum:

		SELECT nfiesta.fn_api_get_panel_refyearset_groups4stratum(true, 4);


 	-- Compound panel reference year set groups for all strata:

		SELECT nfiesta.fn_api_get_panel_refyearset_groups4stratum(false, null);


	-- Compound panel reference year set groups for selected stratum:

		SELECT nfiesta.fn_api_get_panel_refyearset_groups4stratum(false, 4);

--------------------------------------------------------------------------------;
--	fn_api_get_list_of_estimation_cell_collections
--------------------------------------------------------------------------------;

	-- Seznam kolekcí bez uvedení počtu výpočetních buněk v kolekci:

		SELECT nfiesta.fn_api_get_list_of_estimation_cell_collections();


	-- Seznam kolekcí s uvedeným počtem výpočetních buněk v kolekci:

		SELECT nfiesta.fn_api_get_list_of_estimation_cell_collections(true, false);


	-- Seznam kolekcí s uvedeným počtem výpočetních buněk v kolekci uvnitř strat:

		SELECT nfiesta.fn_api_get_list_of_estimation_cell_collections(true, true);

--------------------------------------------------------------------------------;
--	fn_api_get_default_estimation_cell_collections
--------------------------------------------------------------------------------;

	-- Defaultní kolekce výpočetních buněk:

		SELECT nfiesta.fn_api_get_default_estimation_cell_collections();

--------------------------------------------------------------------------------;
--	fn_api_get_list_of_estimation_cells
--------------------------------------------------------------------------------;

	-- Všechny výpočetní buňky v defaultní kolekci:

		SELECT nfiesta.fn_api_get_list_of_estimation_cells();


	-- Výpočetní buňky pokryté straty v defaultní kolekci:

		SELECT nfiesta.fn_api_get_list_of_estimation_cells(NULL, true);


	-- Výpočetní buňky bez strat v defaultní kolekci:

		SELECT nfiesta.fn_api_get_list_of_estimation_cells(NULL, false);


	-- Všechny výpočetní buňky ve vybrané kolekci výpočetních buněk

		SELECT nfiesta.fn_api_get_list_of_estimation_cells(array[1]);


	-- Výpočetní buňky pokryté straty  ve vybrané kolekci výpočetních buněk

		SELECT nfiesta.fn_api_get_list_of_estimation_cells(array[1], true);


	-- Výpočetní buňky bez strat v kolekci výpočetních buněk NUTS1-1km:

		SELECT nfiesta.fn_api_get_list_of_estimation_cells(array[1], false);

--------------------------------------------------------------------------------;
--	fn_api_get_estimate_history
--------------------------------------------------------------------------------;

	-- 	Aktuální záznam odhadu 1:

		SELECT nfiesta.fn_api_get_estimate_history(array[1]::int4[], true);


	-- 	Historické záznamy odhadu 1:

		SELECT nfiesta.fn_api_get_estimate_history(array[1]::int4[], false);


	-- 	Všechny záznamy odhadu 1:

		SELECT nfiesta.fn_api_get_estimate_history(array[1]::int4[]);


	-- 	Aktuální záznamy odhadů 1 a 2:

		SELECT nfiesta.fn_api_get_estimate_history(array[1,2]::int4[], true);


	-- 	Historické záznamy odhadů 1 a 2:

		SELECT nfiesta.fn_api_get_estimate_history(array[1,2]::int4[], false);


	-- 	Všechny záznamy odhadů 1 a 2:

		SELECT nfiesta.fn_api_get_estimate_history(array[1,2]::int4[]);


	-- 	Žádný záznam:

		SELECT nfiesta.fn_api_get_estimate_history(null);

--------------------------------------------------------------------------------;
--	fn_api_get_olap_estimate
--------------------------------------------------------------------------------;

		----------------------------------------------------------------------------------------------------
		-- Odhad úhrnu: '1 - plocha lesa' - default
		----------------------------------------------------------------------------------------------------

		SELECT
			estimation_period_label_cs						AS "Období",
			numerator_panel_refyearset_group_label_cs		AS "Skupina panelů",
			estimate_conf_status_label_cs					AS "Stav odhadu",
			additivity_label_cs								AS "Aditivita odhadu",
			estimation_cell_collection_label_cs				AS "Geografické členění",
			estimation_cell_description_cs					AS "Oblast odhadu",
			attribute_category_label_cs						AS "Atributové člěnění",
			point_estimate									AS "Bodový odhad",
			std_estimate									AS "Směrodatná chyba",
			min_ssize										AS "Minimální velikost výběru",
			act_ssize										AS "Skutečná velikost výběru",
			confidence_interval								AS "Intervalový odhad",
			numerator_phase_estimate_type_label_cs			AS "Typ odhadu (fáze)",
			numerator_model_label_cs						AS "Model",
			numerator_param_area_description_cs				AS "Parametrizační oblast",
			numerator_param_area_type_label_cs				AS "Typ parametrizační oblasti",
			is_latest										AS "Aktuální verze odhadu",
			number_of_historical							AS "Počet odhadů v historii",
			calc_started									AS "Zahájení výpočtu"
		FROM nfiesta.fn_api_get_olap_estimate(1,null,null,null,null,null,null,null,null,null,true,true,true,null,null,0.05);

		----------------------------------------------------------------------------------------------------
		-- Odhad úhrnu: '1 - plocha lesa'
		-- geografické členění 1 (Natural Forest Regions)
		----------------------------------------------------------------------------------------------------

		SELECT
			estimation_period_label_cs						AS "Období",
			numerator_panel_refyearset_group_label_cs		AS "Skupina panelů",
			estimate_conf_status_label_cs					AS "Stav odhadu",
			additivity_label_cs								AS "Aditivita odhadu",
			estimation_cell_collection_label_cs				AS "Geografické členění",
			estimation_cell_description_cs					AS "Oblast odhadu",
			attribute_category_label_cs						AS "Atributové člěnění",
			point_estimate									AS "Bodový odhad",
			std_estimate									AS "Směrodatná chyba",
			min_ssize										AS "Minimální velikost výběru",
			act_ssize										AS "Skutečná velikost výběru",
			confidence_interval								AS "Intervalový odhad",
			numerator_phase_estimate_type_label_cs			AS "Typ odhadu (fáze)",
			numerator_model_label_cs						AS "Model",
			numerator_param_area_description_cs				AS "Parametrizační oblast",
			numerator_param_area_type_label_cs				AS "Typ parametrizační oblasti",
			is_latest										AS "Aktuální verze odhadu",
			number_of_historical							AS "Počet odhadů v historii",
			calc_started									AS "Zahájení výpočtu"
		FROM nfiesta.fn_api_get_olap_estimate(1,null,null,null,null,null,null,null,null,array[1],true,true,true,null,null,0.05);

		----------------------------------------------------------------------------------------------------
		-- Odhad úhrnu: '1 - plocha lesa'
		-- geografické členění 1 (Natural Forest Regions)
		-- atributové členění plošná doména 1 (land registry)
		----------------------------------------------------------------------------------------------------

		SELECT
			estimation_period_label_cs						AS "Období",
			numerator_panel_refyearset_group_label_cs		AS "Skupina panelů",
			estimate_conf_status_label_cs					AS "Stav odhadu",
			additivity_label_cs								AS "Aditivita odhadu",
			estimation_cell_collection_label_cs				AS "Geografické členění",
			estimation_cell_description_cs					AS "Oblast odhadu",
			attribute_category_label_cs						AS "Atributové člěnění",
			point_estimate									AS "Bodový odhad",
			std_estimate									AS "Směrodatná chyba",
			min_ssize										AS "Minimální velikost výběru",
			act_ssize										AS "Skutečná velikost výběru",
			confidence_interval								AS "Intervalový odhad",
			numerator_phase_estimate_type_label_cs			AS "Typ odhadu (fáze)",
			numerator_model_label_cs						AS "Model",
			numerator_param_area_description_cs				AS "Parametrizační oblast",
			numerator_param_area_type_label_cs				AS "Typ parametrizační oblasti",
			is_latest										AS "Aktuální verze odhadu",
			number_of_historical							AS "Počet odhadů v historii",
			calc_started									AS "Zahájení výpočtu"
		FROM nfiesta.fn_api_get_olap_estimate(1,null,1,null,null,null,null,null,null,array[1],true,true,true,null,null,0.05);

		----------------------------------------------------------------------------------------------------
		-- Odhad podílu: '4/1 - zásoba hroubí/plocha lesa'  - default
		----------------------------------------------------------------------------------------------------

		SELECT
			estimation_period_label_cs						AS "Období",
			numerator_panel_refyearset_group_label_cs		AS "Skupina panelů",
			estimate_conf_status_label_cs					AS "Stav odhadu",
			additivity_label_cs								AS "Aditivita odhadu",
			estimation_cell_collection_label_cs				AS "Geografické členění",
			estimation_cell_description_cs					AS "Oblast odhadu",
			attribute_category_label_cs						AS "Atributové člěnění",
			point_estimate									AS "Bodový odhad",
			std_estimate									AS "Směrodatná chyba",
			min_ssize										AS "Minimální velikost výběru",
			act_ssize										AS "Skutečná velikost výběru",
			confidence_interval								AS "Intervalový odhad",
			numerator_phase_estimate_type_label_cs			AS "Typ odhadu čitatele (fáze)",
			numerator_model_label_cs						AS "Model čitatele",
			numerator_param_area_description_cs				AS "Parametrizační oblast čitatele",
			numerator_param_area_type_label_cs				AS "Typ parametrizační oblasti čitatele",
			denominator_phase_estimate_type_label_cs		AS "Typ odhadu jmenovatele (fáze)",
			denominator_model_label_cs						AS "Model jmenovatele",
			denominator_param_area_description_cs			AS "Parametrizační oblast jmenovatele",
			denominator_param_area_type_label_cs			AS "Typ parametrizační oblasti jmenovatele",
			is_latest										AS "Aktuální verze odhadu",
			number_of_historical							AS "Počet odhadů v historii",
			calc_started									AS "Zahájení výpočtu"
		FROM nfiesta.fn_api_get_olap_estimate(4,1,null,null,null,null,null,null,null,null,true,true,true,null,null,0.05);

		----------------------------------------------------------------------------------------------------
		-- Odhad podílu: '4/1 - zásoba hroubí/plocha lesa'
		-- geografické členění 1 (Natural Forest Regions)
		----------------------------------------------------------------------------------------------------

		SELECT
			estimation_period_label_cs						AS "Období",
			numerator_panel_refyearset_group_label_cs		AS "Skupina panelů",
			estimate_conf_status_label_cs					AS "Stav odhadu",
			additivity_label_cs								AS "Aditivita odhadu",
			estimation_cell_collection_label_cs				AS "Geografické členění",
			estimation_cell_description_cs					AS "Oblast odhadu",
			attribute_category_label_cs						AS "Atributové člěnění",
			point_estimate									AS "Bodový odhad",
			std_estimate									AS "Směrodatná chyba",
			min_ssize										AS "Minimální velikost výběru",
			act_ssize										AS "Skutečná velikost výběru",
			confidence_interval								AS "Intervalový odhad",
			numerator_phase_estimate_type_label_cs			AS "Typ odhadu čitatele (fáze)",
			numerator_model_label_cs						AS "Model čitatele",
			numerator_param_area_description_cs				AS "Parametrizační oblast čitatele",
			numerator_param_area_type_label_cs				AS "Typ parametrizační oblasti čitatele",
			denominator_phase_estimate_type_label_cs		AS "Typ odhadu jmenovatele (fáze)",
			denominator_model_label_cs						AS "Model jmenovatele",
			denominator_param_area_description_cs			AS "Parametrizační oblast jmenovatele",
			denominator_param_area_type_label_cs			AS "Typ parametrizační oblasti jmenovatele",
			is_latest										AS "Aktuální verze odhadu",
			number_of_historical							AS "Počet odhadů v historii",
			calc_started									AS "Zahájení výpočtu"
		FROM nfiesta.fn_api_get_olap_estimate(4,1,null,null,null,null,null,null,null,array[1],true,true,true,null,null,0.05);

		----------------------------------------------------------------------------------------------------
		-- Odhad podílu: '4/1 - zásoba hroubí/plocha lesa'
		-- geografické členění 1 (Natural Forest Regions)
		-- atributové členění čitatele sub-populace 1 (coniferous or deciduous)
		----------------------------------------------------------------------------------------------------

		SELECT
			estimation_period_label_cs						AS "Období",
			numerator_panel_refyearset_group_label_cs		AS "Skupina panelů",
			estimate_conf_status_label_cs					AS "Stav odhadu",
			additivity_label_cs								AS "Aditivita odhadu",
			estimation_cell_collection_label_cs				AS "Geografické členění",
			estimation_cell_description_cs					AS "Oblast odhadu",
			attribute_category_label_cs						AS "Atributové člěnění",
			point_estimate									AS "Bodový odhad",
			std_estimate									AS "Směrodatná chyba",
			min_ssize										AS "Minimální velikost výběru",
			act_ssize										AS "Skutečná velikost výběru",
			confidence_interval								AS "Intervalový odhad",
			numerator_phase_estimate_type_label_cs			AS "Typ odhadu čitatele (fáze)",
			numerator_model_label_cs						AS "Model čitatele",
			numerator_param_area_description_cs				AS "Parametrizační oblast čitatele",
			numerator_param_area_type_label_cs				AS "Typ parametrizační oblasti čitatele",
			denominator_phase_estimate_type_label_cs		AS "Typ odhadu jmenovatele (fáze)",
			denominator_model_label_cs						AS "Model jmenovatele",
			denominator_param_area_description_cs			AS "Parametrizační oblast jmenovatele",
			denominator_param_area_type_label_cs			AS "Typ parametrizační oblasti jmenovatele",
			is_latest										AS "Aktuální verze odhadu",
			number_of_historical							AS "Počet odhadů v historii",
			calc_started									AS "Zahájení výpočtu"
		FROM nfiesta.fn_api_get_olap_estimate(4,1,null,null,1,null,null,null,null,array[1],true,true,true,null,null,0.05);