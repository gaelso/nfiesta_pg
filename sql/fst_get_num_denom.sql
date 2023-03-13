/*
	fn_get_num_denom_variables test
*/
-- test on input parameters
SELECT * FROM nfiesta_test.fn_get_num_denom_variables(array[1,10],array[3]);
SELECT * FROM nfiesta_test.fn_get_num_denom_variables(array[1,2],array[10]);
SELECT * FROM nfiesta_test.fn_get_num_denom_variables(array[1,2],array[1,2,3]);

-- ok
SELECT * FROM nfiesta_test.fn_get_num_denom_variables(array[1,2],array[3]);


