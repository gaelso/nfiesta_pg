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

DROP FUNCTION IF EXISTS @extschema@.fn_api_get_panel_refyearset_combinations4groups(integer[]);
-- <function name="fn_api_get_panel_refyearset_combinations4groups" schema="extschema" src="functions/extschema/configuration/fn_api_get_panel_refyearset_combinations4groups.sql">
--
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
-- </function>

-- <function name="fn_api_show_panel_refyearset_groups" schema="extschema" src="functions/extschema/configuration/fn_api_show_panel_refyearset_groups.sql">
--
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

-- Function: @extschema@.fn_api_show_panel_refyearset_groups()
--DROP FUNCTION @extschema@.fn_api_show_panel_refyearset_groups();

CREATE OR REPLACE FUNCTION @extschema@.fn_api_show_panel_refyearset_groups()
 RETURNS TABLE(id INT, label VARCHAR(200), description TEXT, label_en VARCHAR(200), description_en TEXT)
 LANGUAGE plpgsql
AS $function$
BEGIN

RETURN QUERY EXECUTE ' 
SELECT 
	id,
	label,
	description,
	label_en,
	description_en
FROM @extschema@.c_panel_refyearset_group
ORDER BY id;';
END;
$function$
;

COMMENT ON FUNCTION @extschema@.fn_api_show_panel_refyearset_groups() IS 
'The function returns table with informations about groups of panels and reference-year sets from lookup table '
'c_panel_refyearset_group. The table contains id, label, description, label_en, description_en.';

/*
-- testing
SELECT * FROM @extschema@.fn_api_show_panel_refyearset_groups();
*/
-- </function>

-- <function name="fn_api_get_panel_refyearset_group" schema="extschema" src="functions/extschema/configuration/fn_api_get_panel_refyearset_group.sql">
--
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
-- </function>

-- <function name="fn_api_before_delete_panel_refyearset_group" schema="extschema" src="functions/extschema/configuration/fn_api_before_delete_panel_refyearset_group.sql">
--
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

-- Function: @extschema@.fn_api_before_delete_panel_refyearset_group(integer)
--DROP FUNCTION @extschema@.fn_api_before_delete_panel_refyearset_group(integer);

CREATE OR REPLACE FUNCTION @extschema@.fn_api_before_delete_panel_refyearset_group (
	_id INT, 
	out _t_aux_conf_exi boolean, out _t_total_estimate_conf_exi boolean
)
 RETURNS record
 LANGUAGE plpgsql
AS $function$
BEGIN

IF _id IS NULL THEN
	RAISE EXCEPTION 'Error 01: fn_api_before_delete_panel_refyearset_group: Function argument _id INT must not be NULL!';
END IF;

IF NOT EXISTS (SELECT * FROM @extschema@.c_panel_refyearset_group WHERE id = _id) THEN
	RAISE EXCEPTION 'Error 02: fn_api_before_delete_panel_refyearset_group: Panel with reference year set group id = % does not exist in table @extschema@.c_panel_refyearset_group and cannot be deleted.', $1;
END IF;

SELECT EXISTS (SELECT * FROM @extschema@.t_aux_conf WHERE panel_refyearset_group = _id) INTO _t_aux_conf_exi;
SELECT EXISTS (SELECT * FROM @extschema@.t_total_estimate_conf WHERE panel_refyearset_group = _id) INTO _t_total_estimate_conf_exi;

END;
$function$
;

COMMENT ON FUNCTION @extschema@.fn_api_before_delete_panel_refyearset_group(integer) IS 
'The function controls if there is a row in tables @extschema@.t_aux_conf and @extschema@.t_total_estimate_conf, '
'where panel_refyearset_group = _id passed as an argument. If at least one result column is TRUE, '
'the row with id = _id in table @extschema@.c_panel_refyearset_group cannot be deleted.';

/*
-- testing false inputs

-- passing NULL for _id
SELECT * FROM @extschema@.fn_api_before_delete_panel_refyearset_group(NULL);

-- non-existing group, no records
SELECT * FROM @extschema@.fn_api_before_delete_panel_refyearset_group(-20);

-- testing valid inputs
-- panel group 1
SELECT * FROM @extschema@.fn_api_before_delete_panel_refyearset_group(1);

-- panel group 26
SELECT * FROM @extschema@.fn_api_before_delete_panel_refyearset_group(26);
*/
-- </function>

-- <function name="fn_api_delete_panel_refyearset_group" schema="extschema" src="functions/extschema/configuration/fn_api_delete_panel_refyearset_group.sql">
--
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

-- Function: @extschema@.fn_api_delete_panel_refyearset_group(integer)
--DROP FUNCTION @extschema@.fn_api_delete_panel_refyearset_group(integer);

CREATE OR REPLACE FUNCTION @extschema@.fn_api_delete_panel_refyearset_group (_id INT)
 RETURNS VOID
 LANGUAGE plpgsql
AS $function$
BEGIN

IF _id IS NULL THEN
	RAISE EXCEPTION 'Error 01: fn_api_delete_panel_refyearset_group: Function argument _id INT must not be NULL!';
END IF;

IF NOT EXISTS (SELECT * FROM @extschema@.c_panel_refyearset_group WHERE id = _id) THEN
	RAISE EXCEPTION 'Error 02: fn_api_delete_panel_refyearset_group: Panel with reference year set group id = % does not exist in table @extschema@.c_panel_refyearset_group and cannot be deleted.', $1;
END IF;

IF EXISTS (SELECT * FROM @extschema@.t_aux_conf WHERE panel_refyearset_group = _id) THEN
	RAISE EXCEPTION 'Error 03: fn_api_delete_panel_refyearset_group: Panel with reference year set group id = % is referenced from table @extschema@.t_aux_conf and cannot be deleted.', $1;
END IF;

IF EXISTS (SELECT * FROM @extschema@.t_total_estimate_conf WHERE panel_refyearset_group = _id) THEN
	RAISE EXCEPTION 'Error 04: fn_api_delete_panel_refyearset_group: Panel with reference year set group id = % is referenced from table @extschema@.t_total_estimate_conf and cannot be deleted.', $1;
END IF;

DELETE FROM @extschema@.t_panel_refyearset_group WHERE id = _id;
RAISE NOTICE 'Deleting rows from @extschema@.t_panel_refyearset_group with panel_refyearset_group = %.', $1;

DELETE FROM @extschema@.c_panel_refyearset_group WHERE id = _id;
RAISE NOTICE 'Deleting row from @extschema@.c_panel_refyearset_group with id = %.', $1;

END;
$function$
;

COMMENT ON FUNCTION @extschema@.fn_api_delete_panel_refyearset_group(integer) IS 
'The function deletes row from table @extschema@.c_panel_refyearset_group and lookup table '
'@extschema@.c_panel_refyearset_group, where id = _id passed as an argument.';

/*
-- testing false inputs

-- passing NULL for _id
SELECT * FROM @extschema@.fn_api_delete_panel_refyearset_group(NULL);

-- non-existing group, no records
SELECT * FROM @extschema@.fn_api_delete_panel_refyearset_group(-20);

-- testing valid inputs
*/
-- </function>

-- <function name="fn_api_update_panel_refyearset_group" schema="extschema" src="functions/extschema/configuration/fn_api_update_panel_refyearset_group.sql">
--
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

-- Function: @extschema@.fn_api_update_panel_refyearset_group(INT, VARCHAR(200), TEXT, VARCHAR(200), TEXT)
--DROP FUNCTION @extschema@.fn_api_update_panel_refyearset_group(INT, VARCHAR(200), TEXT, VARCHAR(200), TEXT);

CREATE OR REPLACE FUNCTION @extschema@.fn_api_update_panel_refyearset_group (_id INT, _label VARCHAR(200), _description TEXT, _label_en VARCHAR(200), _description_en TEXT)
 RETURNS VOID
 LANGUAGE plpgsql
AS $function$

DECLARE
_label_exi		BOOLEAN;
_description_exi		BOOLEAN;
_label_en_exi		BOOLEAN;
_description_en_exi		BOOLEAN;

BEGIN

IF _id IS NULL THEN
	RAISE EXCEPTION 'Error 01: fn_api_update_panel_refyearset_group: Function argument _id INT must not be NULL!';
END IF;

IF _label IS NULL THEN
	RAISE EXCEPTION 'Error 02: fn_api_update_panel_refyearset_group: Function argument _label VARCHAR(200) must not be NULL!';
END IF;

IF _description IS NULL THEN
	RAISE EXCEPTION 'Error 03: fn_api_update_panel_refyearset_group: Function argument _description TEXT must not be NULL!';
END IF;

IF _label_en IS NULL THEN
	RAISE EXCEPTION 'Error 04: fn_api_update_panel_refyearset_group: Function argument _label_en VARCHAR(200) must not be NULL!';
END IF;

IF _description_en IS NULL THEN
	RAISE EXCEPTION 'Error 05: fn_api_update_panel_refyearset_group: Function argument _description_en TEXT must not be NULL!';
END IF;

IF NOT EXISTS (SELECT * FROM @extschema@.c_panel_refyearset_group WHERE id = _id) THEN
	RAISE EXCEPTION 'Error 06: fn_api_update_panel_refyearset_group: Panel with reference year set group id = % does not exist in table @extschema@.c_panel_refyearset_group and cannot be updated.', $1;
END IF;

SELECT _label_exists, _description_exists, _label_en_exists, _description_en_exists
FROM @extschema@.fn_api_do_labels_and_descriptions_of_panel_refyearset_group_exi(_label, _label_en, _description, _description_en) 
INTO _label_exi, _description_exi, _label_en_exi, _description_en_exi;

IF 
	_label_exi = TRUE 
THEN
	RAISE EXCEPTION 'Error 07: fn_api_update_panel_refyearset_group: Function argument _label VARCHAR(200) already exists in table @extschema@.c_panel_refyearset_group.';
END IF;

IF
	_description_exi = TRUE
THEN
	RAISE EXCEPTION 'Error 08: fn_api_update_panel_refyearset_group: Function argument _description TEXT already exists in table @extschema@.c_panel_refyearset_group.';
END IF;

IF
	_label_en_exi = TRUE
THEN
	RAISE EXCEPTION 'Error 09: fn_api_update_panel_refyearset_group: Function argument _label_en VARCHAR(200) already exists in table @extschema@.c_panel_refyearset_group.';
END IF;

IF
	_description_en_exi = TRUE 
THEN
	RAISE EXCEPTION 'Error 10: fn_api_update_panel_refyearset_group: Function argument _description_en TEXT already exists in table @extschema@.c_panel_refyearset_group.';
END IF;

UPDATE @extschema@.c_panel_refyearset_group 
SET 
	label = _label,
	description = _description,
	label_en = _label_en,
	description_en = _description_en
WHERE id = _id;
RAISE NOTICE 'Updating row in @extschema@.c_panel_refyearset_group with id = %.', _id;

END;
$function$
;

COMMENT ON FUNCTION @extschema@.fn_api_update_panel_refyearset_group(INT, VARCHAR(200), TEXT, VARCHAR(200), TEXT) IS 
'The function updates label, description, label_en, description_en (passed as arguments 2-5) in lookup '
'table @extschema@.c_panel_refyearset_group, where id = _id passed as an argument 1.';

/*
-- testing false inputs

-- passing NULL for arguments
SELECT * FROM @extschema@.fn_api_update_panel_refyearset_group(NULL,NULL,NULL,NULL,NULL);
SELECT * FROM @extschema@.fn_api_update_panel_refyearset_group(10,NULL,NULL,NULL,NULL);

-- existing _label and _description
SELECT * FROM @extschema@.fn_api_update_panel_refyearset_group(1,'no_of_panels: 1;{1}','no_of_panels: 1;{1}','new_label_en','new_description_en');

-- non-existing group, no records
SELECT * FROM @extschema@.fn_api_update_panel_refyearset_group(-20,'new_label','new_description','new_label_en','new_description_en');

-- testing valid inputs

-- group 25
SELECT * FROM @extschema@.fn_api_update_panel_refyearset_group(25,'new_label_35','new_description_35','new_label_en_35','new_description_en_35');

*/
-- </function>