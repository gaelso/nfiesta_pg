--
-- Copyright 2017, 2021 ÚHÚL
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


WITH RECURSIVE w_variables (target_variable, variable_superior, variable) AS (
	SELECT
		t2.target_variable,
		variable_superior,
		variable
	FROM @extschema@.t_variable_hierarchy AS t1
	LEFT JOIN @extschema@.t_variable AS t2
	ON t1.variable = t2.id
	LEFT JOIN @extschema@.c_area_domain_category AS t3
	ON t2.area_domain_category = t3.id
	WHERE 	t2.target_variable = 4 AND
		t3.area_domain = 5
	UNION ALL
	SELECT
		t1.target_variable,
		t2.variable_superior,
		t2.variable
	FROM w_variables AS t1
	LEFT JOIN @extschema@.t_variable_hierarchy AS t2
	ON t1.variable_superior = t2.variable
	WHERE t2.variable IS NOT NULL
)
, w_attr_types AS (
	SELECT
		t1.target_variable,
	 	t1.variable_superior, t1.variable, 
		t3.area_domain AS area_domain_sup, t5.area_domain, 
		t3.id AS id_cat_sup, t3.label AS category_sup,
		t5.id AS id_cat, t5.label AS category
	FROM w_variables AS t1
	INNER JOIN
		@extschema@.t_variable AS t2
	ON 
		t1.variable_superior = t2.id
	LEFT JOIN
		@extschema@.c_area_domain_category AS t3
	ON t2.area_domain_category = t3.id
	INNER JOIN
		@extschema@.t_variable AS t4
	ON 
		t1.variable = t4.id
	LEFT JOIN
		@extschema@.c_area_domain_category AS t5
	ON t4.area_domain_category = t5.id
),
w_union AS (
	SELECT	target_variable, variable_superior AS variable,  area_domain_sup AS area_domain
	FROM	w_attr_types
	UNION ALL
	SELECT	target_variable, variable,  area_domain
	FROM	w_attr_types
)
,w_distinct AS (
	SELECT DISTINCT target_variable, area_domain
	FROM w_union
)
SELECT
	t3.id AS variable
FROM
	w_distinct AS t1
LEFT JOIN
	@extschema@.c_area_domain_category AS t2
ON 	t1.area_domain = t2.area_domain
INNER JOIN
	@extschema@.t_variable AS t3
ON t1.target_variable = t3.target_variable AND
CASE WHEN t2.id IS NOT NULL THEN t3.area_domain_category = t2.id
ELSE t3.area_domain_category IS NULL END;


comment on view @extschema@.v_get_attributes.sql is
	'View showing plot level target local density attribute additivity (aggregated class estimate should be equal to sum of sub-classes estimates) of target local densities. Hierarchy between aggregated classes and its sub-classes is defined in v_variable_hierarchy.';

comment on column @extschema@.v_get_attributes.sql.plot		is 'Plot. FKEY to f_p_plot.gid.';
comment on column @extschema@.v_get_attributes.sql.reference_year_set	is 'Reference year set. FKEY to t_reference_year_set.id.';

GRANT SELECT ON TABLE @extschema@.v_get_attributes TO PUBLIC;
