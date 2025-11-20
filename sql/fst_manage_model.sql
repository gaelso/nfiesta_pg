----------------------------
-- create new model	
----------------------------
    
-- auxiliary variable ids is NULL
SELECT nfiesta.fn_api_create_model(NULL::int[],NULL,NULL,NULL,NULL);

-- auxiliary variable ids is empty
SELECT nfiesta.fn_api_create_model(array[]::int[],NULL,NULL,NULL,NULL);

-- auxiliary variables do not exist
SELECT nfiesta.fn_api_create_model(array[0,1,2,3,4,5,6,7]::int[],'some_label_cs','some_label_en','some_description_cs','some_description_en');

-- labels and decriptions are NULL
SELECT nfiesta.fn_api_create_model(array[1]::int[],NULL,NULL,NULL,NULL);

SELECT nfiesta.fn_api_create_model(array[1]::int[],
    'poststratifikace FTY', 'poststratification by FTY',
    'Poststratifikace mapou Forest Type (Copernicus 2018).',
    'Poststratification by Forest Type (Copernicus 2018).');


---------------------------------------------------------------------
-- get auxiliary variable categories for auxiliary variable/s
---------------------------------------------------------------------

-- testing false inputs

-- passing NULL for _auxiliary_variable
SELECT * FROM nfiesta.fn_api_get_aux_variable_category4aux_variable(NULL);

-- passing an _auxiliary_variable containing NULL
SELECT * FROM nfiesta.fn_api_get_aux_variable_category4aux_variable(ARRAY[1,NULL]);


-- testing valid inputs

-- auxiliary variable 1
SELECT * FROM nfiesta.fn_api_get_aux_variable_category4aux_variable(ARRAY[1]);


---------------------------------------------------------------------------
-- get auxiliary variables and auxiliary variable categories for model
---------------------------------------------------------------------------

-- testing false inputs

-- passing NULL for _model
SELECT * FROM nfiesta.fn_api_get_auxiliary_variables4model(NULL);


-- testing valid inputs

-- model 1
SELECT * FROM nfiesta.fn_api_get_auxiliary_variables4model(1);


-------------------------------------------
-- get list of all auxiliary variables
-------------------------------------------

SELECT * FROM nfiesta.fn_api_get_list_of_aux_variables();


---------------------------------
-- get list of all models
---------------------------------

SELECT * FROM nfiesta.fn_api_get_list_of_models();

---------------------
-- update model
---------------------

-- testing false inputs

-- passing NULL for arguments
SELECT * FROM nfiesta.fn_api_update_model(NULL,NULL,NULL,NULL,NULL);
SELECT * FROM nfiesta.fn_api_update_model(1,NULL,NULL,NULL,NULL);

-- non-existing model, no records
SELECT * FROM nfiesta.fn_api_update_model(-20,'new_label','new_description','new_label_en','new_description_en');

-- testing valid inputs

-- model 2
SELECT * FROM nfiesta.fn_api_update_model(2,'new_label_1','new_description_1','new_label_en_1','new_description_en_1');


---------------------------------
-- check DB dependencies
---------------------------------
-- testing false inputs
-- passing NULL for _id
SELECT * FROM nfiesta.fn_api_before_delete_model(NULL);

-- non-existing model, no records
SELECT * FROM nfiesta.fn_api_before_delete_model(-20);

-- testing valid inputs
-- model 2
SELECT * FROM nfiesta.fn_api_before_delete_model(2);


---------------------------------
-- delete model
---------------------------------

-- testing false inputs

-- passing NULL for _id
SELECT * FROM nfiesta.fn_api_delete_model(NULL);

-- non-existing model, no records
SELECT * FROM nfiesta.fn_api_delete_model(-20);

-- testing valid inputs
SELECT * FROM nfiesta.fn_api_delete_model(2);