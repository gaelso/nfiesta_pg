\copy (
	select country, strata_set, label, comment from nfiesta_test.t_strata_set
) TO '/builds/nfiesta/nfiesta_pg/sql/csv/strata_sets.csv' DELIMITER ',' CSV HEADER;
\copy (
	select
		t_strata_set.country,
		t_strata_set.strata_set,
		t_stratum.id as stratum,
		t_stratum.label as label,
		st_asewkt(st_transform(t_stratum.geom, 3035)) as stratum_geometry,
		t_stratum.comment
	from nfiesta_test.t_stratum
	inner join nfiesta_test.t_strata_set on t_strata_set.id = t_stratum.strata_set
) TO '/builds/nfiesta/nfiesta_pg/sql/csv/strata.csv' DELIMITER ',' CSV HEADER;
