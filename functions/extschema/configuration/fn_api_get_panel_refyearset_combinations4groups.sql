-- Copyright 2017, 2024 ÚHÚL
--
-- Licensed under the EUPL, Version 1.2 or – as soon they will be approved by the European Commission - subsequent versions of the EUPL (the "Licence");
-- You may not use this work except in compliance with the Licence.
-- You may obtain a copy of the Licence at:
--
-- https://joinup.ec.europa.eu/software/page/eupl
--
-- Unless required by applicable law or agreed to in writing, software distributed under the Licence is distributed on an "AS IS" basis,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the Licence for the specific language governing permissions and limitations under the Licence.
--

-- Function: @extschema@.fn_api_get_panel_refyearset_combinations4groups(integer[])
--DROP FUNCTION @extschema@.fn_api_get_panel_refyearset_combinations4groups(integer[]);

CREATE OR REPLACE FUNCTION @extschema@.fn_api_get_panel_refyearset_combinations4groups(_panel_refyearset_groups INT[])
RETURNS TABLE (panel INT, reference_year_set INT, label_panel VARCHAR(120), label_refyear_set VARCHAR(120), cluster_count INT, plot_count INT)
AS
$function$
BEGIN

IF _panel_refyearset_groups IS NULL THEN
	RAISE EXCEPTION 'Error 01: fn_api_get_panel_refyearset_combinations4groups: Function argument _panel_refyearset_groups INT[] must not be NULL!';
END IF;

-- checking _panel_refyearset_groups array if does not contain NULL
IF (SELECT array_position(_panel_refyearset_groups, NULL) IS NOT NULL) THEN
	RAISE EXCEPTION 'Error 02: fn_api_get_panel_refyearset_combinations4groups: Function argument _panel_refyearset_groups INT[] must not be an array containing NULL!';
END IF;

RETURN QUERY EXECUTE '
WITH w AS (
	SELECT DISTINCT panel,reference_year_set
	FROM @extschema@.t_panel_refyearset_group
	WHERE ARRAY[panel_refyearset_group] <@ $1
)
SELECT 
	t1.id AS panel,
	case 
		when w.reference_year_set is null then null
		else w.reference_year_set
	end AS reference_year_set,
	t1.label AS label_panel,
	case
		when w.reference_year_set is null then null
		else (select label from sdesign.t_reference_year_set where id = w.reference_year_set)
	end AS label_refyear_set,
	t1.cluster_count,
	t1.plot_count
FROM sdesign.t_panel AS t1
JOIN w ON t1.id = w.panel;' USING _panel_refyearset_groups;

END;
$function$
LANGUAGE plpgsql
PARALLEL SAFE;

COMMENT ON FUNCTION @extschema@.fn_api_get_panel_refyearset_combinations4groups(integer[]) IS 
'The function returns table of panels, reference-year sets, panels labels, reference-year sets labels, '
'cluster counts on panels and plot counts on panels belonging to any group of panels and reference year '
'set combinations passed as an argument. Only distinct pairs of panel and reference-year sets are returned.';
/*
-- testing false inputs

-- passing NULL for _panel_refyearset_groups
SELECT * FROM @extschema@.fn_api_get_panel_refyearset_combinations4groups(NULL);

-- passing an _panel_refyearset_groups containing NULL
SELECT * FROM @extschema@.fn_api_get_panel_refyearset_combinations4groups(ARRAY[23, 10, NULL]);

-- testing valid inputs

-- group 23
SELECT * FROM @extschema@.fn_api_get_panel_refyearset_combinations4groups(ARRAY[23]);

-- group 10 (no reference year sets)
SELECT * FROM @extschema@.fn_api_get_panel_refyearset_combinations4groups(ARRAY[10]);

-- group 20
SELECT * FROM @extschema@.fn_api_get_panel_refyearset_combinations4groups(ARRAY[20]);

-- groups 20 and 23, note combination 1 (panel) and 2 (refyearset) included only once in the function output
SELECT * FROM @extschema@.fn_api_get_panel_refyearset_combinations4groups(ARRAY[20,23]);

-- non-existing group, no records
SELECT * FROM @extschema@.fn_api_get_panel_refyearset_combinations4groups(ARRAY[-20]);

 -- combination of non-existing and existing group, records of the existing returned
SELECT * FROM @extschema@.fn_api_get_panel_refyearset_combinations4groups(ARRAY[-20, 23]);
*/