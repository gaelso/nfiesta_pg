CREATE OR REPLACE FUNCTION nfiesta.fn_api_get_strata4paramareas(
	_param_area_type INT,
    _cells INT[]
)
RETURNS TABLE (
	param_area_id INT,
    stratum_id INT[]
)
AS
$function$
DECLARE 
_sql TEXT;

BEGIN

IF _param_area_type IS NULL THEN
	RAISE EXCEPTION 'Error 01: fn_api_get_strata4paramareas: Function argument _param_area_type must not be NULL!';
END IF;

IF _cells IS NULL OR array_length(_cells, 1) IS NULL THEN
    RAISE EXCEPTION 'Error 02: fn_api_get_strata4paramareas: Function argument _cells must not be NULL or empty!';
END IF;

_sql := '
SELECT 
    pcm.param_area AS param_area_id,
    array_agg(DISTINCT tsiec.stratum) AS stratum_id
FROM 
    nfiesta.cm_cell2param_area_mapping AS pcm
INNER JOIN nfiesta.f_a_param_area AS pa
    ON pcm.estimation_cell = ANY($1) and pa.param_area_type = $2 AND pa.gid = pcm.param_area
INNER JOIN nfiesta.t_stratum_in_estimation_cell AS tsiec
    ON pcm.estimation_cell = tsiec.estimation_cell
GROUP BY pcm.param_area';

RETURN QUERY EXECUTE _sql USING _cells, _param_area_type;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION nfiesta.fn_api_get_strata4paramareas(INT, INT[]) IS 
'The function returns sets of strata by paramaterisation areas of given type.'
'The list of paramaterisaton areas is determined by the estimation cells given '
'in input array _cells.';

/*
-- testing invalid inputs

-- test NULL for _param_area_type argument
SELECT * FROM nfiesta.fn_api_get_strata4paramareas(NULL, ARRAY[1,2,3]);

-- test NULL for _cells argument
SELECT * FROM nfiesta.fn_api_get_strata4paramareas(1, NULL);

-- test empty array for _cells argument
SELECT * FROM nfiesta.fn_api_get_strata4paramareas(1, ARRAY[]::INT[]);

-- testing valid inputs

-- get strata for param area type 1 and cells
SELECT * FROM nfiesta.fn_api_get_strata4paramareas(1, ARRAY[55,56,60]);

-- get strata for single cell
SELECT * FROM nfiesta.fn_api_get_strata4paramareas(3, ARRAY[55]);
*/





