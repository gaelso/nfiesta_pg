-----------------------------------------
-- all 0 in one row
-----------------------------------------
WITH w AS (
	SELECT	array[
			array[2,0,3],
			array[3,2,4],
			array[0,0,0]
		] AS mat
)
SELECT testing_analytical_schema.fn_inverse(mat) FROM w;

-----------------------------------------
-- all 0 in one column
-----------------------------------------
WITH w AS (
	SELECT	array[
			array[0,2,3],
			array[0,2,4],
			array[0,6,5]
		] AS mat
)
SELECT testing_analytical_schema.fn_inverse(mat) FROM w;

-----------------------------------------
-- 1 row is a linear combination of 2 others
-----------------------------------------
WITH w AS (
	SELECT	array[
			array[1,2,3],
			array[2,2,1],
			array[3,4,4]
		] AS mat
)
SELECT testing_analytical_schema.fn_inverse(mat) FROM w;

-----------------------------------------
-- 1 column is a linear combination of 2 others
-----------------------------------------
WITH w AS (
	SELECT	array[
			array[2,2,0],
			array[4,2,2],
			array[1,6,-5]
		] AS mat
)
SELECT testing_analytical_schema.fn_inverse(mat) FROM w;

-----------------------------------------
-- OK
-----------------------------------------
WITH w AS (
	SELECT	array[
			array[2,2,1],
			array[4,-2,3],
			array[0,6,3]
		] AS mat
)
SELECT testing_analytical_schema.fn_inverse(mat) FROM w;
