select * from nfiesta_test.v_target_data_ac where node_sum != edges_sum;
select * from nfiesta_test.v_auxiliary_data_ac where node_sum != edges_sum;

update nfiesta_test.t_target_data SET value = 1.13
where plot = 1 and reference_year_set= 2 and area_domain_category=1;
select * from nfiesta_test.v_target_data_ac where node_sum != edges_sum;

insert into nfiesta_test.c_area_domain values (2, 'land owner', 'just for test');
insert into nfiesta_test.c_area_domain_category values (3, 2, 'LČR', 'just for test');
insert into nfiesta_test.c_area_domain_category values (4, 2, 'NON-LČR', 'just for test');
insert into nfiesta_test.t_variable values (7,1,NULL,3,NULL),(8,1,NULL,4,NULL);
insert into nfiesta_test.t_variable_hierarchy values (3,7,1),(4,8,1);

insert into nfiesta_test.t_target_data (plot, target_variable, value, area_domain_category, reference_year_set)
values
(5,1,0.8,3,2),
(5,1,0.19,4,2);

select * from nfiesta_test.v_target_data_ac where node_sum != edges_sum;

