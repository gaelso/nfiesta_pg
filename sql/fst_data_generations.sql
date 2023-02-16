\set srcdir `echo $SRC_DIR`

-- test on unique constraint - should fail
insert into nfiesta_test.t_target_data (plot, value, value_inserted, is_latest, available_datasets)
select plot, value, value_inserted, is_latest, available_datasets
from nfiesta_test.t_target_data
order by plot, available_datasets, is_latest
limit 5;

/*update nfiesta_test.t_target_data set is_latest = false
where plot in (select plot from nfiesta_test.cm_plot2cell_mapping where estimation_cell = 27);

insert into nfiesta_test.t_target_data (plot, value, reference_year_set, variable, is_latest)
select plot, value, reference_year_set, variable, true as is_latest
from nfiesta_test.t_target_data
where plot in (select plot from nfiesta_test.cm_plot2cell_mapping where estimation_cell = 27);

update nfiesta_test.t_target_data set value = value + 13.13
where plot in (select plot from nfiesta_test.cm_plot2cell_mapping where estimation_cell = 27)
and not is_latest;
*/

DROP FOREIGN TABLE csv.plot_target_data;

\set afile :srcdir '/sql/csv/plot_target_data.csv'
CREATE FOREIGN TABLE csv.plot_target_data (
	country				integer				not null,
	strata_set			character varying(20)		not null,
	stratum				character varying(20)		not null,
	panel				character varying(20)		not null,
	cluster				character varying(20)		not null,
	plot				character varying(20)		not null,
	target_variable			integer				not null,
	reference_year_set		character varying(20)		not null,
	sub_population			integer				not null,
	sub_population_category		integer				not null,
	area_domain			integer				not null,
	area_domain_category		integer				not null,
	value				double precision		not null,
	comment				text
) SERVER csv_files
OPTIONS ( header 'true', format 'csv', filename :'afile' );

alter table nfiesta_test.t_target_data disable trigger trg__target_data__upd;
alter table nfiesta_test.t_target_data disable trigger trg__target_data__ins;

WITH w_existing AS (
	-- assuming all data already imported are either non-0, or 0s are included
	SELECT
		plot, value, available_datasets, is_latest, max(value) OVER(PARTITION BY plot, available_datasets) AS max_value
	FROM
		nfiesta_test.t_target_data
)
, w_data AS (
	-- newly imported csv
	select
		(select gid from sdesign.f_p_plot where f_p_plot.plot = plot_target_data.plot) AS plot,
		value,
		(select id from sdesign.t_reference_year_set where t_reference_year_set.reference_year_set = plot_target_data.reference_year_set) AS reference_year_set,
		(select id from
			(select * from nfiesta_test.t_variable where t_variable.auxiliary_variable_category is null) as t_variable
			where (
			plot_target_data.target_variable = t_variable.target_variable and
			case when (t_variable.sub_population_category is not null) then
				plot_target_data.sub_population_category = t_variable.sub_population_category
			else plot_target_data.sub_population_category is null end and
			case when (t_variable.area_domain_category is not null) then
				plot_target_data.area_domain_category = t_variable.area_domain_category
			else plot_target_data.area_domain_category is null end
			)) AS variable,
		(select id as panel from sdesign.t_panel where t_panel.panel= plot_target_data.panel)
	from csv.plot_target_data
)
, w_new AS (
	select 
	plot, 
	(
		select 
			id as available_datasets 
		from nfiesta_test.t_available_datasets 
		where 		t_available_datasets.panel = w_data.panel 
			and 	t_available_datasets.reference_year_set = w_data.reference_year_set 
			and 	t_available_datasets.variable = w_data.variable
	), 
	value
	from w_data
)
, w_compare AS(
	SELECT
		coalesce(t2.plot, t1.plot) AS plot,
		coalesce(t2.available_datasets, t1.available_datasets) AS available_datasets, 
		coalesce(t2.value,0) AS new_value,
		t1.value AS old_value
	FROM
		w_existing AS t1
	-- using this type of join, these cases should appear:
	-- 1.exists in both tables, and values are the same - not import
	-- 2.exists in both tables, and values are different - import
	-- 3.in t1 does not exist (always 0) but in t2 yes and is 0 (stays 0) - not import
	-- 4.in t1 does not exist (always 0) but in t2 yes and is non-0 - import
	-- 5.in t1 exists as 0 and in t2 not (stays 0) - not import
	-- 6.in t1 exists as non-0 and in t2 not (newly 0) - import

	-- conclusion: always import already existing, new records only if they are non-0
	FULL OUTER JOIN
		w_new AS t2
	ON
		t1.plot = t2.plot AND
		t1.available_datasets = t2.available_datasets
),
w_which_one AS (
	SELECT
		plot, new_value AS value, available_datasets
	FROM
		w_compare
	WHERE
		(old_value IS NOT NULL AND old_value != new_value) OR 	-- if already exists, and the value changed (2.), (6.)
		old_value IS NULL AND new_value != 0			-- of not exists and new is not 0 (4.)

),
w_update AS (
	UPDATE nfiesta_test.t_target_data SET is_latest = false
	FROM
		w_which_one AS t1
	WHERE
		t_target_data.plot = t1.plot AND
		t_target_data.available_datasets = t1.available_datasets 
	RETURNING t1.plot, t1.value, t1.available_datasets
)
INSERT INTO nfiesta_test.t_target_data(plot, value, available_datasets)
SELECT
	coalesce(t2.plot, t1.plot),
	coalesce(t2.value, t1.value),
	coalesce(t2.available_datasets, t1.available_datasets)
FROM
	w_which_one AS t1
-- this is a workaround for UPDATE to be fired
-- the CTE w_update itself would not be executed at all
-- maybe this should be replaced by a trigger
LEFT JOIN
	w_update AS t2
ON
	t1.plot = t2.plot AND
	t1.available_datasets = t2.available_datasets
;


alter table nfiesta_test.t_target_data enable trigger trg__target_data__upd;
alter table nfiesta_test.t_target_data enable trigger trg__target_data__ins;

select
	plot, value, available_datasets, is_latest
from nfiesta_test.t_target_data
where plot in (select plot from nfiesta_test.cm_plot2cell_mapping where estimation_cell = 27)
order by plot, available_datasets, is_latest;


-----------------------------------------------------------------------
-- test on unique constraint - should fail
insert into nfiesta_test.t_auxiliary_data (plot, value, available_datasets, value_inserted, is_latest)
select plot, value, available_datasets, value_inserted, is_latest
from nfiesta_test.t_auxiliary_data
order by plot, available_datasets, is_latest
limit 5;
/*
update nfiesta_test.t_auxiliary_data set is_latest = false
where plot in (select plot from nfiesta_test.cm_plot2cell_mapping where estimation_cell = 27);

insert into nfiesta_test.t_auxiliary_data (plot, value, variable, is_latest)
select plot, value, variable, true as is_latest
from nfiesta_test.t_auxiliary_data
where plot in (select plot from nfiesta_test.cm_plot2cell_mapping where estimation_cell = 27);

update nfiesta_test.t_auxiliary_data set value = value + 14.14
where plot in (select plot from nfiesta_test.cm_plot2cell_mapping where estimation_cell = 27)
and not is_latest;
*/
DROP FOREIGN TABLE csv.plot_auxiliary_data;

\set afile :srcdir '/sql/csv/plot_auxiliary_data.csv'
CREATE FOREIGN TABLE csv.plot_auxiliary_data (
	country				integer				not null,
	strata_set			character varying(20)		not null,
	stratum				character varying(20)		not null,
	panel				character varying(20)		not null,
	cluster				character varying(20)		not null,
	plot				character varying(20)		not null,
	auxiliary_variable		integer				not null,
	auxiliary_variable_category	integer				not null,
	value				double precision		not null,
	comment				text
) SERVER csv_files
OPTIONS ( header 'true', format 'csv', filename :'afile' );

alter table nfiesta_test.t_auxiliary_data disable trigger trg__auxiliary_data__upd;
alter table nfiesta_test.t_auxiliary_data disable trigger trg__auxiliary_data__ins;

WITH w_existing AS (
	-- assuming all data already imported are either non-0, or 0s are included
	SELECT
		plot, value, available_datasets, is_latest, max(value) OVER(PARTITION BY plot, available_datasets) AS max_value
	FROM
		nfiesta_test.t_auxiliary_data
),
w_data AS (
	-- newly imported csv
	select
		(select gid from sdesign.f_p_plot where f_p_plot.plot = plot_auxiliary_data.plot) AS plot,
		value,
		(select id from
			(select * from nfiesta_test.t_variable where t_variable.auxiliary_variable_category is not null) as t_variable
			WHERE (
				plot_auxiliary_data.auxiliary_variable_category = t_variable.auxiliary_variable_category
			)
		) AS variable,
		(select id as panel from sdesign.t_panel where t_panel.panel= plot_auxiliary_data.panel)
	from csv.plot_auxiliary_data
)
, w_new as (
	select 
	plot, 
	(
		select 
			id as available_datasets 
		from nfiesta_test.t_available_datasets 
		where 		t_available_datasets.panel = w_data.panel 
			and 	t_available_datasets.variable = w_data.variable
	), 
	value
	from w_data
)
, w_compare AS(
	SELECT
		coalesce(t2.plot, t1.plot) AS plot,
		coalesce(t2.available_datasets, t1.available_datasets) AS available_datasets, 
		coalesce(t2.value,0) AS new_value,
		t1.value AS old_value
	FROM
		w_existing AS t1
	-- using this type of join, these cases should appear:
	-- 1.exists in both tables, and values are the same - not import
	-- 2.exists in both tables, and values are different - import
	-- 3.in t1 does not exist (always 0) but in t2 yes and is 0 (stays 0) - not import
	-- 4.in t1 does not exist (always 0) but in t2 yes and is non-0 - import
	-- 5.in t1 exists as 0 and in t2 not (stays 0) - not import
	-- 6.in t1 exists as non-0 and in t2 not (newly 0) - import

	-- conclusion: always import already existing, new records only if they are non-0
	FULL OUTER JOIN
		w_new AS t2
	ON
		t1.plot = t2.plot AND
		t1.available_datasets = t2.available_datasets
),
w_which_one AS (
	SELECT
		plot, new_value AS value, available_datasets
	FROM
		w_compare
	WHERE
		(old_value IS NOT NULL AND old_value != new_value) OR 	-- if already exists, and the value changed (2.), (6.)
		old_value IS NULL AND new_value != 0			-- of not exists and new is not 0 (4.)

),
w_update AS (
	UPDATE nfiesta_test.t_auxiliary_data SET is_latest = false
	FROM
		w_which_one AS t1
	WHERE
		t_auxiliary_data.plot = t1.plot AND
		t_auxiliary_data.available_datasets = t1.available_datasets
	RETURNING t1.plot, t1.available_datasets, t1.value
)
INSERT INTO nfiesta_test.t_auxiliary_data(plot, value, available_datasets)
SELECT
	coalesce(t2.plot, t1.plot),
	coalesce(t2.value, t1.value),
	coalesce(t2.available_datasets, t1.available_datasets)
FROM
	w_which_one AS t1
-- this is a workaround for UPDATE to be fired
-- the CTE w_update itself would not be executed at all
-- maybe this should be replaced by a trigger
LEFT JOIN
	w_update AS t2
ON
	t1.plot = t2.plot AND
	t1.available_datasets = t2.available_datasets
;

alter table nfiesta_test.t_auxiliary_data enable trigger trg__auxiliary_data__upd;
alter table nfiesta_test.t_auxiliary_data enable trigger trg__auxiliary_data__ins;

select
	plot, value, available_datasets, is_latest
from nfiesta_test.t_auxiliary_data
where plot in (select plot from nfiesta_test.cm_plot2cell_mapping where estimation_cell = 27)
order by plot, available_datasets, is_latest;

-----------------------------------------------------------------------

insert into nfiesta_test.t_aux_total (estimation_cell, aux_total, variable, aux_total_inserted, is_latest)
select estimation_cell, aux_total, variable, aux_total_inserted, is_latest
from nfiesta_test.t_aux_total
order by estimation_cell, variable, is_latest
limit 5;

update nfiesta_test.t_aux_total set is_latest = false
where estimation_cell = 27;

insert into nfiesta_test.t_aux_total (estimation_cell, aux_total, variable, aux_total_inserted, is_latest)
select estimation_cell, aux_total, variable, aux_total_inserted, true as is_latest
from nfiesta_test.t_aux_total
where estimation_cell = 27;

update nfiesta_test.t_aux_total set aux_total = aux_total + 15.15
where estimation_cell = 27
and not is_latest;

select
	estimation_cell, aux_total, variable, is_latest
from nfiesta_test.t_aux_total
where estimation_cell = 27
order by estimation_cell, variable, is_latest;
