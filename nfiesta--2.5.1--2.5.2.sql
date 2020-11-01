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

ALTER TABLE @extschema@.t_target_data ADD COLUMN is_latest boolean default true not null;

/*
with w_data as (
	select
		t_panel.id, count(distinct cm_cluster2panel_mapping.cluster)
	from @extschema@.t_panel
	inner join @extschema@.cm_cluster2panel_mapping ON cm_cluster2panel_mapping.panel = t_panel.id
	group by t_panel.id
	order by t_panel.id
)
update @extschema@.t_panel set cluster_count = w_data.count from w_data where t_panel.id = w_data.id;
alter table @extschema@.t_panel alter column cluster_count set not null;
*/

drop index @extschema@.uidx__t_target_data__all_columns;
create unique index uidx__t_target_data__all_columns
	on @extschema@.t_target_data(plot, COALESCE(reference_year_set, 0), variable) 
	where is_latest = true;
