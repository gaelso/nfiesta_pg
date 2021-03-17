create temporary view v_plots_buffer as
with w_plot__panel__stratum as (
  select
    f_p_plot.gid as f_p_plot__gid, f_p_plot.plot as f_p_plot__plot, f_p_plot.geom as f_p_plot__geom,
    t_panel.id as t_panel__id,
    t_stratum.geom as t_stratum__geom
  from nfiesta_test.f_p_plot
  inner join nfiesta_test.t_cluster ON t_cluster.id = f_p_plot.cluster
  inner join nfiesta_test.cm_cluster2panel_mapping ON cm_cluster2panel_mapping.cluster = t_cluster.id
  inner join nfiesta_test.t_panel ON t_panel.id = cm_cluster2panel_mapping.panel
  inner join nfiesta_test.cm_plot2cluster_config_mapping ON cm_plot2cluster_config_mapping.plot = f_p_plot.gid
  inner join nfiesta_test.t_cluster_configuration ON t_cluster_configuration.id = cm_plot2cluster_config_mapping.cluster_configuration
  inner join nfiesta_test.t_stratum ON t_stratum.id = t_panel.stratum
  where t_panel.cluster_configuration = t_cluster_configuration.id
 )
select
  f_p_plot__gid, f_p_plot__plot, t_panel__id
from w_plot__panel__stratum
where not st_intersects(f_p_plot__geom, t_stratum__geom)
;

delete from nfiesta_test.t_target_data
where plot in (select f_p_plot__gid from v_plots_buffer)
;

delete from nfiesta_test.t_auxiliary_data
where plot in (select f_p_plot__gid from v_plots_buffer)
;

delete from nfiesta_test.cm_plot2cell_mapping
where plot in (select f_p_plot__gid from v_plots_buffer)
;

delete from nfiesta_test.cm_plot2param_area_mapping
where plot in (select f_p_plot__gid from v_plots_buffer)
;
