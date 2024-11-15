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

-- Function: @extschema@.fn_api_get_panel_refyearset_group(integer)
--DROP FUNCTION @extschema@.fn_api_get_panel_refyearset_group(integer);

CREATE OR REPLACE FUNCTION @extschema@.fn_api_get_panel_refyearset_group(_id INT)
 RETURNS TABLE(id INT, IblClusterCountCaption INT, IblPlotCountCaption INT, label VARCHAR(200), description TEXT, label_en VARCHAR(200), description_en TEXT)
 LANGUAGE plpgsql
AS $function$
BEGIN

IF _id IS NULL THEN
	RAISE EXCEPTION 'Error 01: fn_api_get_panel_refyearset_group: Function argument _id INT must not be NULL!';
END IF;

RETURN QUERY EXECUTE ' 
WITH w1 AS (
	SELECT panel
	FROM @extschema@.t_panel_refyearset_group
	WHERE panel_refyearset_group = $1
)
, w2 AS (
	SELECT 
		Sum (cluster_count)::int AS iblClusterCountCaption,
		Sum (plot_count)::int AS iblPlotCountCaption
	FROM sdesign.t_panel
	WHERE id IN (SELECT panel FROM w1)
)
SELECT 
	id,
	iblClusterCountCaption,
	iblPlotCountCaption,
	label,
	description,
	label_en,
	description_en
FROM @extschema@.c_panel_refyearset_group,w2
WHERE id = $1;' USING _id;
END;
$function$
;

COMMENT ON FUNCTION @extschema@.fn_api_get_panel_refyearset_group(INT) IS 
'The function returns table with information about selected group of panels and reference-year sets. The table contains '
'id, iblClusterCountCaption (sum of cluster count), iblPlotCountCaption (sum of plot count), label, description, '
'label_en and description_en.';

/*
-- testing false inputs

-- passing NULL for _id
SELECT * FROM @extschema@.fn_api_get_panel_refyearset_group(NULL);

-- testing valid inputs

-- group 23
SELECT * FROM @extschema@.fn_api_get_panel_refyearset_group(23);

-- group 10 (no reference year sets)
SELECT * FROM @extschema@.fn_api_get_panel_refyearset_group(10);

-- group 20
SELECT * FROM @extschema@.fn_api_get_panel_refyearset_group(20);

-- non-existing group, no records
SELECT * FROM @extschema@.fn_api_get_panel_refyearset_group(-20);
*/