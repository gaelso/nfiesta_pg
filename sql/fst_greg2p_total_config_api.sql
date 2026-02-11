/*
tests of API functions for the GUI congiguration of GREG-2p total estimates
*/

-- prepare 2-phase data 
-- insert parent panel
INSERT INTO sdesign.t_panel (stratum, panel, cluster_configuration, label, cluster_count, plot_count, sweight_panel_sum)  
SELECT 
	stratum,
	'NFRD11- 1plot, s2'::varchar(20) AS panel,
    cluster_configuration,
	'NFRD11- 1 s2, parent of s2a and s2b'::varchar(120) AS label,
	sum(cluster_count) AS cluster_count,
	sum(plot_count) AS plot_count,
	sum(sweight_panel_sum)/2.0 AS sweight_panel_sum
FROM 
	sdesign.t_panel AS t1
WHERE 	
	t1.id IN (3, 4)	
GROUP BY stratum, 'NFRD11- 1plot, s2'::varchar(20), cluster_configuration, 	'NFRD11- 1 s2, parent of s2a and s2b'::varchar(120); 

-- insert keys to parent panel
UPDATE sdesign.t_panel 
SET panel_subset = 9 
WHERE  id IN (3,4);


-- insert cluster to panel mapping 
INSERT INTO sdesign.cm_cluster2panel_mapping (panel, cluster, sampling_weight_ha)
SELECT 
  9 AS panel, cluster, sampling_weight_ha/2.0  AS sampling_weight_ha 
FROM 
	sdesign.cm_cluster2panel_mapping
WHERE panel IN (3,4);

-- insert panel2refyearset mapping
INSERT INTO sdesign.cm_refyearset2panel_mapping (panel, reference_year_set)
VALUES (9, 3);

INSERT INTO sdesign.cm_refyearset2panel_mapping (panel, reference_year_set)
VALUES (9, 4);

INSERT INTO sdesign.cm_refyearset2panel_mapping (panel, reference_year_set)
VALUES (9, 5);

INSERT INTO nfiesta.t_available_datasets (panel, reference_year_set, variable, last_change, ldsity_threshold)
VALUES (9, 3, 1,'2026-02-10 09:12:44.907 +0100', 0.0000000001),  (9, 3, 2,'2026-02-10 09:12:44.907 +0100', 0.0000000001), (9, 3, 3,'2026-02-10 09:12:44.907 +0100', 0.0000000001);


-- DROP s2b 
DELETE FROM sdesign.cm_cluster2panel_mapping WHERE panel = 4;
DELETE FROM sdesign.cm_refyearset2panel_mapping WHERE panel = 4;
DELETE FROM nfiesta.t_auxiliary_data WHERE available_datasets IN (SELECT id FROM nfiesta.t_available_datasets WHERE panel = 4);
DELETE FROM nfiesta.t_target_data WHERE available_datasets IN (SELECT id FROM nfiesta.t_available_datasets WHERE panel = 4);
DELETE FROM nfiesta.t_available_datasets WHERE panel = 4;
DELETE FROM sdesign.t_panel WHERE id = 4;  

-------------------------------------------------------------------------------------------------------------------------------------------------------
-- tests for function nfiesta.fn_api_get_data_options4two_phase_config(INT[], INT[], INT, INT[], INT[], DOUBLE PRECISION)
-------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------- testing invalid inputs ------------------------------------------------------------------------------
-- test NULL for _estimation_cells argument
SELECT * FROM nfiesta.fn_api_get_data_options4two_phase_config (NULL, ARRAY[1], 1, ARRAY[3], ARRAY[3]);

-- test for NULL within _estimation_cells
SELECT * FROM nfiesta.fn_api_get_data_options4two_phase_config (ARRAY[144, NULL], ARRAY[1], 1, ARRAY[3], ARRAY[3]);

-- test NULL for _variables argument
SELECT * FROM nfiesta.fn_api_get_data_options4two_phase_config (ARRAY[144], NULL, 1, ARRAY[3], ARRAY[3]);

-- test for NULL within _variables
SELECT * FROM nfiesta.fn_api_get_data_options4two_phase_config (ARRAY[144], ARRAY[1, NULL], 1, ARRAY[3], ARRAY[3]);

-- test NULL for _estimation_period
SELECT * FROM nfiesta.fn_api_get_data_options4two_phase_config (ARRAY[144], ARRAY[1], NULL, ARRAY[3], ARRAY[3]);

-- test NULL for _panels2p argument
SELECT * FROM nfiesta.fn_api_get_data_options4two_phase_config (ARRAY[144], ARRAY[1], 1, NULL, ARRAY[3]);

-- test for NULL within _panels2p
SELECT * FROM nfiesta.fn_api_get_data_options4two_phase_config (ARRAY[144], ARRAY[1], 1, ARRAY[3, NULL], ARRAY[3]);

-- test NULL for _refyearsets2p argument
SELECT * FROM nfiesta.fn_api_get_data_options4two_phase_config (ARRAY[144], ARRAY[1], 1, ARRAY[3], NULL);

-- test for NULL within _refyearsets2p
SELECT * FROM nfiesta.fn_api_get_data_options4two_phase_config (ARRAY[144], ARRAY[1], 1, ARRAY[3], ARRAY[3, NULL]);

-- test for different length of _panels2p and _refyearsets2p
SELECT * FROM nfiesta.fn_api_get_data_options4two_phase_config (ARRAY[144], ARRAY[1], 1, ARRAY[3, 4], ARRAY[3]);

-- test for valid range of _cell_coverage_tolerance, exception because tolerance higher than 1 
SELECT * FROM nfiesta.fn_api_get_data_options4two_phase_config (ARRAY[144], ARRAY[1], 1, ARRAY[3], ARRAY[3], 1E3);

-- test for valid range of _cell_coverage_tolerance, exception because tolerance equals 1 
SELECT * FROM nfiesta.fn_api_get_data_options4two_phase_config (ARRAY[144], ARRAY[1], 1,  ARRAY[3], ARRAY[3], 1);

-- test for valid range of _cell_coverage_tolerance, exception becase tolerance equals 0 
SELECT * FROM nfiesta.fn_api_get_data_options4two_phase_config (ARRAY[144], ARRAY[1], 1,  ARRAY[3], ARRAY[3], 0);

-- test for valid range of _cell_coverage_tolerance, exception because tolerance equals -1 
SELECT * FROM nfiesta.fn_api_get_data_options4two_phase_config (ARRAY[144], ARRAY[1], 1, ARRAY[3], ARRAY[3], -1);

-- test of no data situation for all estimation cells
SELECT * FROM nfiesta.fn_api_get_data_options4two_phase_config(ARRAY[17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43], ARRAY[1,2,3, -1], 1,  ARRAY[3], ARRAY[3]);

------------------------------------------------ testing valid inputs ---------------------------------------------------------------------------------
-- test data of nfiesta, test for INSPIRE 50 km cells and forest variables (altogether, coniferous, broadleaved)
SELECT * FROM nfiesta.fn_api_get_data_options4two_phase_config(ARRAY[17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43], ARRAY[1,2,3], 1, ARRAY[3,5,7], ARRAY[3,3,3]);

-- same as above + the lower _cell_area_tolerance, leading to a longer list of cells included in the warning.
SELECT * FROM nfiesta.fn_api_get_data_options4two_phase_config(ARRAY[17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43], ARRAY[1,2,3], 1, ARRAY[3,5,7], ARRAY[3,3,3], 1E-8);