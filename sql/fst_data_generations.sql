insert into nfiesta_test.t_target_data (plot, value, reference_year_set, variable, value_inserted, is_latest)
select plot, value, reference_year_set, variable, value_inserted, is_latest
from nfiesta_test.t_target_data
order by plot, reference_year_set, variable, is_latest
limit 5;

update nfiesta_test.t_target_data set is_latest = false
where plot in (select plot from nfiesta_test.cm_plot2cell_mapping where estimation_cell = 27);

insert into nfiesta_test.t_target_data (plot, value, reference_year_set, variable, is_latest)
select plot, value, reference_year_set, variable, true as is_latest
from nfiesta_test.t_target_data
where plot in (select plot from nfiesta_test.cm_plot2cell_mapping where estimation_cell = 27);

update nfiesta_test.t_target_data set value = value + 13.13
where plot in (select plot from nfiesta_test.cm_plot2cell_mapping where estimation_cell = 27)
and not is_latest;

select
	plot, value, reference_year_set, variable, is_latest
from nfiesta_test.t_target_data
where plot in (select plot from nfiesta_test.cm_plot2cell_mapping where estimation_cell = 27)
order by plot, reference_year_set, variable, is_latest;

-----------------------------------------------------------------------

insert into nfiesta_test.t_auxiliary_data (plot, value, variable, value_inserted, is_latest)
select plot, value, variable, value_inserted, is_latest
from nfiesta_test.t_auxiliary_data
order by plot, variable, is_latest
limit 5;

update nfiesta_test.t_auxiliary_data set is_latest = false
where plot in (select plot from nfiesta_test.cm_plot2cell_mapping where estimation_cell = 27);

insert into nfiesta_test.t_auxiliary_data (plot, value, variable, is_latest)
select plot, value, variable, true as is_latest
from nfiesta_test.t_auxiliary_data
where plot in (select plot from nfiesta_test.cm_plot2cell_mapping where estimation_cell = 27);

update nfiesta_test.t_auxiliary_data set value = value + 14.14
where plot in (select plot from nfiesta_test.cm_plot2cell_mapping where estimation_cell = 27)
and not is_latest;

select
	plot, value, variable, is_latest
from nfiesta_test.t_auxiliary_data
where plot in (select plot from nfiesta_test.cm_plot2cell_mapping where estimation_cell = 27)
order by plot, variable, is_latest;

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
