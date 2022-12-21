--
-- Copyright 2017, 2022 ÚHÚL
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

alter table @extschema@.t_target_data disable trigger trg__target_data__upd;
alter table @extschema@.t_target_data add column available_datasets integer;

with w_data as (
	select
		t_target_data.id as target_data__id,
		t_panel.id as panel,
		t_target_data.reference_year_set,
		t_target_data.variable
	from @extschema@.t_target_data
	inner join sdesign.f_p_plot on (t_target_data.plot = f_p_plot.gid)
	inner join sdesign.t_cluster on (f_p_plot.cluster = t_cluster.id)
	inner join sdesign.cm_cluster2panel_mapping on (t_cluster.id = cm_cluster2panel_mapping.cluster)
	inner join sdesign.t_panel on (cm_cluster2panel_mapping.panel = t_panel.id)
	inner join sdesign.cm_plot2cluster_config_mapping on (f_p_plot.gid = cm_plot2cluster_config_mapping.plot)
	inner join sdesign.t_cluster_configuration on (cm_plot2cluster_config_mapping.cluster_configuration = t_cluster_configuration.id)
	where t_panel.cluster_configuration = t_cluster_configuration.id
)
, w_data_all as (
	select
		target_data__id, t_available_datasets.id as t_available_datasets__id
	from w_data
	inner join @extschema@.t_available_datasets on (	w_data.panel = t_available_datasets.panel
								and w_data.reference_year_set = t_available_datasets.reference_year_set
								and w_data.variable = t_available_datasets.variable)
)
update @extschema@.t_target_data set available_datasets = w_data_all.t_available_datasets__id
from w_data_all
where t_target_data.id = w_data_all.target_data__id
;

alter table @extschema@.t_target_data alter column available_datasets set not null;
alter table @extschema@.t_target_data add constraint fkey__t_target_data__t_available_datasets FOREIGN KEY (available_datasets) REFERENCES @extschema@.t_available_datasets (id);
alter table @extschema@.t_target_data enable trigger trg__target_data__upd;
