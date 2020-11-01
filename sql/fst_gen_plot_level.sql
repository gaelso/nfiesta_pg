insert into nfiesta_test.t_target_data (plot, value, reference_year_set, variable, value_inserted, is_latest)
select plot, value, reference_year_set, variable, value_inserted, is_latest from nfiesta_test.t_target_data order by id limit 5;


