select * from nfiesta_test.v_target_data_ac where node_sum != edges_sum;

update nfiesta_test.t_target_data SET value = 1.13
where plot = 1 and reference_year_set= 2 and variable=1;
select * from nfiesta_test.v_target_data_ac where node_sum != edges_sum;

insert into nfiesta_test.c_area_domain values (2, 'land owner', 'just for test');
insert into nfiesta_test.c_area_domain_category values (3, 2, 'LČR', 'just for test');
insert into nfiesta_test.c_area_domain_category values (4, 2, 'NON-LČR', 'just for test');
insert into nfiesta_test.t_variable values (7,1,NULL,3,NULL),(8,1,NULL,4,NULL);
insert into nfiesta_test.t_variable_hierarchy values (3,7,1),(4,8,1);

insert into nfiesta_test.t_target_data (plot, value, reference_year_set, variable)
values
(5,0.8,2,7),
(5,0.19,2,8);

select * from nfiesta_test.v_target_data_ac where node_sum != edges_sum;

------------------------------------------

select * from nfiesta_test.v_auxiliary_data_ac where node_sum != edges_sum;

insert into nfiesta_test.c_auxiliary_variable values (2, 'altitude zone', 'just for test');
insert into nfiesta_test.c_auxiliary_variable_category values (3, 2, 'lowlands', 'just for test');
insert into nfiesta_test.c_auxiliary_variable_category values (4, 2, 'mountains', 'just for test');
insert into nfiesta_test.t_variable values (9,NULL,NULL,NULL,3), (10,NULL,NULL,NULL,4);
insert into nfiesta_test.t_variable_hierarchy values (5,9,5),(6,10,5);

insert into nfiesta_test.t_auxiliary_data (plot, auxiliary_variable_category, value)
values
(1,3,0.7),
(1,4,0.31);

select * from nfiesta_test.v_auxiliary_data_ac where node_sum != edges_sum;
