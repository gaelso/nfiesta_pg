--------------------------------------------------------------------------------;
--	fn_api_get_list_of_estimation_cell_collections
--------------------------------------------------------------------------------;

SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cell_collections();

SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cell_collections(true, false);

SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cell_collections(true, true);

--------------------------------------------------------------------------------;
--	fn_api_get_default_estimation_cell_collections
--------------------------------------------------------------------------------;

SELECT * FROM nfiesta.fn_api_get_default_estimation_cell_collections();

--------------------------------------------------------------------------------;
--	fn_api_get_list_of_estimation_cells
--------------------------------------------------------------------------------;

SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cells();

SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cells(NULL, true);

SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cells(NULL, false);

SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cells(array[4]);

SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cells(array[4], true);

SELECT * FROM nfiesta.fn_api_get_list_of_estimation_cells(array[4], false);