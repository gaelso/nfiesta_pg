--
-- Copyright 2017, 2020 ÚHÚL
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

--begin;
ALTER TABLE nfiesta_test.t_target_data ADD COLUMN variable integer;

with w_data as (
	select 
		t_target_data.id as t_target_data__id, t_variable.id as t_variable__id
	from nfiesta_test.t_target_data
	inner join (select * from nfiesta_test.t_variable where t_variable.auxiliary_variable_category is null) as t_variable on (
			t_target_data.target_variable = t_variable.target_variable and
			case when (t_variable.sub_population_category is not null) then
				t_target_data.sub_population_category = t_variable.sub_population_category
			else t_target_data.sub_population_category is null end and
			case when (t_variable.area_domain_category is not null) then
				t_target_data.area_domain_category = t_variable.area_domain_category
			else t_target_data.area_domain_category is null end
                	)
)
update nfiesta_test.t_target_data set variable = w_data.t_variable__id
from w_data where t_target_data.id = t_target_data__id;

ALTER TABLE nfiesta_test.t_target_data
ADD CONSTRAINT fkey__t_target_data__t_variable FOREIGN KEY (variable) REFERENCES nfiesta_test.t_variable(id);

alter table nfiesta_test.t_target_data alter column variable set not null;

drop view nfiesta_test.v_ldsity_conf;
alter table nfiesta_test.t_target_data drop column target_variable;
alter table nfiesta_test.t_target_data drop column sub_population_category;
alter table nfiesta_test.t_target_data drop column area_domain_category;

--rollback;
