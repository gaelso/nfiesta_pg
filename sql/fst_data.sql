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
-- DATA DISCLAIMER
-- Any results produced on the basis of openly published Czech National Forest Inventory (CZNFI) sample data
-- do not reflect the true status or changes within any geographical area of the Czech Republic,
-- at, during or between any time occasion(s).
-- In particular, any such results must not be presented or interpreted as an alternative to any information published by CZNFI,
-- be it a past or future CZNFI publication.
--

CREATE EXTENSION file_fdw with schema public;
CREATE SERVER csv_files FOREIGN DATA WRAPPER file_fdw;
CREATE SCHEMA csv;

--
-- PostgreSQL database dump
--

-- Dumped from database version 12.1 (Debian 12.1-1.pgdg100+1)
-- Dumped by pg_dump version 12.1 (Debian 12.1-1.pgdg100+1)

/*SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;*/

--
-- Data for Name: c_state_or_change; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_state_or_change  FROM stdin;
1	state	State variable.	\N	\N
2	change	Change variable - difference of two states.	\N	\N
\.

--
-- Data for Name: c_variable_type; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_variable_type  FROM stdin;
1	areal variable	Areal variable.	\N	\N
2	productive indicators	Indicators of productivity.	\N	\N
\.

--
-- Data for Name: c_target_variable; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_target_variable  FROM stdin;
1	1	forest area	\N
2	1	area of geographical domain	\N
3	1	forest biomass	\N
4	1	growing stock	\N
\.


COPY nfiesta_test.cm_tvariable2variable_type  FROM stdin;
1	1	1
2	2	1
3	3	2
4	4	2
\.

--
-- Data for Name: c_sub_population; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_sub_population  FROM stdin;
1	coniferous or deciduous	Coniferous or deciduous.	\N	\N
\.

--
-- Data for Name: c_sub_population_category; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_sub_population_category  FROM stdin;
1	1	coniferous	Coniferous.	\N	\N
2	1	deciduous	Deciduous.	\N	\N
\.

--
-- Data for Name: c_area_domain; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_area_domain  FROM stdin;
1	land registry	Land use indicated by land registry.	\N	\N
\.

--
-- Data for Name: c_area_domain_category; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_area_domain_category  FROM stdin;
1	1	forest	Forest area indicated by land registry. (CZ. PUPFL)	\N	\N
2	1	non-forest	Non-forest area indicated by land registry (CZ. non-PUPFL).	\N	\N
\.

--
-- Data for Name: c_auxiliary_variable; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_auxiliary_variable  FROM stdin;
1	OLIL 2013	Land use indicated by OLIL 2013.	\N	\N
\.

--
-- Data for Name: c_auxiliary_variable_category; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_auxiliary_variable_category  FROM stdin;
1	1	forest	Forest area indicated by OLIL 2013.	\N	\N
2	1	non-forest	Non-forest area indicated by OLIL 2013.	\N	\N
\.

--
-- Data for Name: c_country; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_country  FROM stdin;
1	CZ	Czech Republic	\N	\N
\.

--
-- Data for Name: c_estimation_cell_collection; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_estimation_cell_collection  FROM stdin;
1	NFR	Natural Forest Regions	\N	\N
2	NFRD	Natural Forest Region Districts	\N	\N
3	INSPIRE 50x50km	INSPIRE grid 50x50km	\N	\N
4	INSPIRE 25x25km	INSPIRE grid 25x25km	\N	\N
\.


--
-- Data for Name: c_estimation_cell; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_estimation_cell  FROM stdin;
1	1	NFR16	NFR16 - Českomoravská vrchovina	\N	\N
2	1	NFR27	NFR27 - Hrubý Jeseník	\N	\N
3	1	NFR28	NFR28 - Předhoří Hrubého Jeseníku	\N	\N
4	1	NFR29	NFR29 - Nízký Jeseník	\N	\N
5	1	NFR30	NFR30 - Drahanská vrchovina	\N	\N
6	1	NFR31	NFR31 - Českomoravské mezihoří	\N	\N
7	1	NFR32	NFR32 - Slezská nížina	\N	\N
8	1	NFR33	NFR33 - Předhoří Českomoravské vrchoviny	\N	\N
9	1	NFR34	NFR34 - Hornomoravský úval	\N	\N
10	1	NFR35	NFR35 - Jihomoravské úvaly	\N	\N
11	1	NFR36	NFR36 - Středomoravské Karpaty	\N	\N
12	1	NFR37	NFR37 - Kelečská pahorkatina	\N	\N
13	1	NFR38	NFR38 - Bílé Karpaty a Vizovické vrchy	\N	\N
14	1	NFR39	NFR39 - Podbeskydská pahorkatina	\N	\N
15	1	NFR40	NFR40 - Moravskoslezské Beskydy	\N	\N
16	1	NFR41	NFR41 - Hostýnské a Vsetínské vrchy a Javorníky	\N	\N
17	3	50kmE460N290	50kmE460N290	\N	\N
18	3	50kmE460N295	50kmE460N295	\N	\N
19	3	50kmE465N285	50kmE465N285	\N	\N
20	3	50kmE465N290	50kmE465N290	\N	\N
21	3	50kmE465N295	50kmE465N295	\N	\N
22	3	50kmE470N285	50kmE470N285	\N	\N
23	3	50kmE470N290	50kmE470N290	\N	\N
24	3	50kmE470N295	50kmE470N295	\N	\N
25	3	50kmE470N300	50kmE470N300	\N	\N
26	3	50kmE475N285	50kmE475N285	\N	\N
27	3	50kmE475N290	50kmE475N290	\N	\N
28	3	50kmE475N295	50kmE475N295	\N	\N
29	3	50kmE475N300	50kmE475N300	\N	\N
30	3	50kmE480N285	50kmE480N285	\N	\N
31	3	50kmE480N290	50kmE480N290	\N	\N
32	3	50kmE480N295	50kmE480N295	\N	\N
33	3	50kmE480N300	50kmE480N300	\N	\N
34	3	50kmE480N305	50kmE480N305	\N	\N
35	3	50kmE485N285	50kmE485N285	\N	\N
36	3	50kmE485N290	50kmE485N290	\N	\N
37	3	50kmE485N295	50kmE485N295	\N	\N
38	3	50kmE485N300	50kmE485N300	\N	\N
39	3	50kmE485N305	50kmE485N305	\N	\N
40	3	50kmE490N290	50kmE490N290	\N	\N
41	3	50kmE490N295	50kmE490N295	\N	\N
42	3	50kmE490N300	50kmE490N300	\N	\N
43	3	50kmE495N295	50kmE495N295	\N	\N
44	4	25kmE4625N2925	25kmE4625N2925	\N	\N
45	4	25kmE4625N2950	25kmE4625N2950	\N	\N
46	4	25kmE4650N2900	25kmE4650N2900	\N	\N
47	4	25kmE4650N2925	25kmE4650N2925	\N	\N
48	4	25kmE4650N2950	25kmE4650N2950	\N	\N
49	4	25kmE4675N2875	25kmE4675N2875	\N	\N
50	4	25kmE4675N2900	25kmE4675N2900	\N	\N
51	4	25kmE4675N2925	25kmE4675N2925	\N	\N
52	4	25kmE4675N2950	25kmE4675N2950	\N	\N
53	4	25kmE4675N2975	25kmE4675N2975	\N	\N
54	4	25kmE4700N2875	25kmE4700N2875	\N	\N
55	4	25kmE4700N2900	25kmE4700N2900	\N	\N
56	4	25kmE4700N2925	25kmE4700N2925	\N	\N
57	4	25kmE4700N2950	25kmE4700N2950	\N	\N
58	4	25kmE4700N2975	25kmE4700N2975	\N	\N
59	4	25kmE4725N2875	25kmE4725N2875	\N	\N
60	4	25kmE4725N2900	25kmE4725N2900	\N	\N
61	4	25kmE4725N2925	25kmE4725N2925	\N	\N
62	4	25kmE4725N2950	25kmE4725N2950	\N	\N
63	4	25kmE4725N2975	25kmE4725N2975	\N	\N
64	4	25kmE4725N3000	25kmE4725N3000	\N	\N
65	4	25kmE4750N2850	25kmE4750N2850	\N	\N
66	4	25kmE4750N2875	25kmE4750N2875	\N	\N
67	4	25kmE4750N2900	25kmE4750N2900	\N	\N
68	4	25kmE4750N2925	25kmE4750N2925	\N	\N
69	4	25kmE4750N2950	25kmE4750N2950	\N	\N
70	4	25kmE4750N2975	25kmE4750N2975	\N	\N
71	4	25kmE4750N3000	25kmE4750N3000	\N	\N
72	4	25kmE4775N2850	25kmE4775N2850	\N	\N
73	4	25kmE4775N2875	25kmE4775N2875	\N	\N
74	4	25kmE4775N2900	25kmE4775N2900	\N	\N
75	4	25kmE4775N2925	25kmE4775N2925	\N	\N
76	4	25kmE4775N2950	25kmE4775N2950	\N	\N
77	4	25kmE4775N2975	25kmE4775N2975	\N	\N
78	4	25kmE4775N3000	25kmE4775N3000	\N	\N
79	4	25kmE4800N2850	25kmE4800N2850	\N	\N
80	4	25kmE4800N2875	25kmE4800N2875	\N	\N
81	4	25kmE4800N2900	25kmE4800N2900	\N	\N
82	4	25kmE4800N2925	25kmE4800N2925	\N	\N
83	4	25kmE4800N2950	25kmE4800N2950	\N	\N
84	4	25kmE4800N2975	25kmE4800N2975	\N	\N
85	4	25kmE4800N3000	25kmE4800N3000	\N	\N
86	4	25kmE4800N3025	25kmE4800N3025	\N	\N
87	4	25kmE4800N3050	25kmE4800N3050	\N	\N
88	4	25kmE4825N2850	25kmE4825N2850	\N	\N
89	4	25kmE4825N2875	25kmE4825N2875	\N	\N
90	4	25kmE4825N2900	25kmE4825N2900	\N	\N
91	4	25kmE4825N2925	25kmE4825N2925	\N	\N
92	4	25kmE4825N2950	25kmE4825N2950	\N	\N
93	4	25kmE4825N2975	25kmE4825N2975	\N	\N
94	4	25kmE4825N3000	25kmE4825N3000	\N	\N
95	4	25kmE4825N3025	25kmE4825N3025	\N	\N
96	4	25kmE4825N3050	25kmE4825N3050	\N	\N
97	4	25kmE4850N2875	25kmE4850N2875	\N	\N
98	4	25kmE4850N2900	25kmE4850N2900	\N	\N
99	4	25kmE4850N2925	25kmE4850N2925	\N	\N
100	4	25kmE4850N2950	25kmE4850N2950	\N	\N
101	4	25kmE4850N2975	25kmE4850N2975	\N	\N
102	4	25kmE4850N3000	25kmE4850N3000	\N	\N
103	4	25kmE4850N3025	25kmE4850N3025	\N	\N
104	4	25kmE4850N3050	25kmE4850N3050	\N	\N
105	4	25kmE4875N2875	25kmE4875N2875	\N	\N
106	4	25kmE4875N2900	25kmE4875N2900	\N	\N
107	4	25kmE4875N2925	25kmE4875N2925	\N	\N
108	4	25kmE4875N2950	25kmE4875N2950	\N	\N
109	4	25kmE4875N2975	25kmE4875N2975	\N	\N
110	4	25kmE4875N3000	25kmE4875N3000	\N	\N
111	4	25kmE4875N3025	25kmE4875N3025	\N	\N
112	4	25kmE4900N2900	25kmE4900N2900	\N	\N
113	4	25kmE4900N2925	25kmE4900N2925	\N	\N
114	4	25kmE4900N2950	25kmE4900N2950	\N	\N
115	4	25kmE4900N2975	25kmE4900N2975	\N	\N
116	4	25kmE4900N3000	25kmE4900N3000	\N	\N
117	4	25kmE4925N2925	25kmE4925N2925	\N	\N
118	4	25kmE4925N2950	25kmE4925N2950	\N	\N
119	4	25kmE4925N2975	25kmE4925N2975	\N	\N
120	4	25kmE4925N3000	25kmE4925N3000	\N	\N
121	4	25kmE4950N2950	25kmE4950N2950	\N	\N
122	4	25kmE4950N2975	25kmE4950N2975	\N	\N
123	1	NFRD7	NFRD7 - Českomoravské vrchoviny	\N	\N
124	1	NFRD11	NFRD11 - Východosudetský	\N	\N
125	1	NFRD12	NFRD12 - Moravského podhůří	\N	\N
126	1	NFRD13	NFRD13 - Moravských úvalů	\N	\N
127	1	NFRD14	NFRD14 - Karpatský	\N	\N
\.


--
-- Data for Name: t_cluster; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

CREATE FOREIGN TABLE csv.clusters (
	country			integer				not null,
	strata_set		character varying(20)		not null,
	stratum			character varying(20)		not null,
	panel			character varying(20)		not null,
	cluster			character varying(20)		not null,
	sampling_weight		float				not null,
	comment			text
) SERVER csv_files
OPTIONS ( header 'true', format 'csv', filename '/builds/nfiesta/nfiesta_pg/sql/csv/clusters.csv' );

insert into nfiesta_test.t_cluster(cluster, comment)
select
	cluster,
	comment
from csv.clusters;

--
-- Data for Name: t_cluster_configuration; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

CREATE FOREIGN TABLE csv.cluster_configurations (
	country			integer				not null,
	cluster_configuration	character varying(20)		not null,
	label			character varying(120)		not null,
	cluster_design		boolean				not null,
	cluster_rotation	boolean				not null,
	cluster_geom		text,
	comment			text
) SERVER csv_files
OPTIONS ( header 'true', format 'csv', filename '/builds/nfiesta/nfiesta_pg/sql/csv/cluster_configurations.csv' );

insert into nfiesta_test.t_cluster_configuration(cluster_configuration, cluster_design, cluster_rotation, geom, plots_per_cluster, label, comment)
select
	cluster_configuration as cluster_configuration,
	cluster_design as cluster_design,
	cluster_rotation as cluster_rotation,
	ST_GeomFromText(cluster_geom)::geometry(MULTIPOINT) as geom,
	case when cluster_design then
		ST_NumGeometries(ST_GeomFromText(cluster_geom)::geometry(MultiPoint))
	else
		1
	end as plots_per_cluster,
	label as label,
	comment as comment
from csv.cluster_configurations;

/*COPY nfiesta_test.t_cluster_configuration  FROM stdin;
3	4p	t	f	01040000000400000001010000000000000000000000000000000000000001010000000000000000C06240000000000000000001010000000000000000C062400000000000C06240010100000000000000000000000000000000C06240	4	four point nonrotated cluster	\N
\.*/

--
-- Data for Name: t_strata_set; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

CREATE FOREIGN TABLE csv.strata_sets (
	country		integer				not null,
	strata_set	character varying(20)		not null,
	label		character varying(120)		not null,
	comment		text
) SERVER csv_files
OPTIONS ( header 'true', format 'csv', filename '/builds/nfiesta/nfiesta_pg/sql/csv/strata_sets.csv' );

insert into nfiesta_test.t_strata_set(country, strata_set, label, comment)
select * from csv.strata_sets ;

--
-- Data for Name: t_stratum; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

CREATE FOREIGN TABLE csv.strata (
	country			integer				not null,
	strata_set		character varying(20)		not null,
	stratum			character varying(20)		not null,
	label			character varying(120)		not null,
	stratum_geometry	text				not null,
	area_m2			double precision,
	buffered_area_m2	double precision,
	comment			text
) SERVER csv_files
OPTIONS ( header 'true', format 'csv', filename '/builds/nfiesta/nfiesta_pg/sql/csv/strata.csv' );

insert into nfiesta_test.t_stratum(stratum, area_m2, buffered_area_m2, comment, geom, strata_set, label)
select
	stratum,
	coalesce(area_m2, ST_Area(ST_GeomFromEWKT(stratum_geometry))) as area_m2,
	buffered_area_m2,
	comment,
	ST_GeomFromEWKT(stratum_geometry) as geom,
	(select id from nfiesta_test.t_strata_set where t_strata_set.strata_set = strata.strata_set) as strata_set,
	label
from csv.strata ;

--
-- Data for Name: t_panel; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

CREATE FOREIGN TABLE csv.plots (
	country			integer				not null,
	strata_set		character varying(20)		not null,
	stratum			character varying(20)		not null,
	panel			character varying(20)		not null,
	cluster			character varying(20)		not null,
	plot			character varying(20)		not null,
	plot_geometry		text,
	coordinates_degraded	boolean,
	comment			text
) SERVER csv_files
OPTIONS ( header 'true', format 'csv', filename '/builds/nfiesta/nfiesta_pg/sql/csv/plots.csv' );

CREATE FOREIGN TABLE csv.panels (
	country			integer				not null,
	strata_set		character varying(20)		not null,
	stratum			character varying(20)		not null,
	panel			character varying(20)		not null,
	label			character varying(120)		not null,
	cluster_configuration	character varying(20)		not null,
	comment			text
) SERVER csv_files
OPTIONS ( header 'true', format 'csv', filename '/builds/nfiesta/nfiesta_pg/sql/csv/panels.csv' );

with w_clusters_data as (
	select panel, count(*) as cluster_count, sum(sampling_weight) as sweight_panel_sum
	from csv.clusters
	group by panel order by panel
)
, w_plots_data as (
	select panel, count(*) as plot_count
	from csv.plots
	group by panel order by panel
)
insert into nfiesta_test.t_panel(stratum, panel, cluster_configuration, label, comment, cluster_count, plot_count, sweight_panel_sum)
select
	(select id from nfiesta_test.t_stratum where t_stratum.stratum = panels.stratum) as stratum,
	panels.panel,
	(select id from nfiesta_test.t_cluster_configuration where t_cluster_configuration.cluster_configuration = panels.cluster_configuration) as cluster_configuration,
	label,
	comment,
	w_clusters_data.cluster_count,
	w_plots_data.plot_count,
	w_clusters_data.sweight_panel_sum
from csv.panels, w_clusters_data, w_plots_data
where panels.panel = w_clusters_data.panel and panels.panel = w_plots_data.panel
order by panels.strata_set, panels.stratum, panels.panel;

with w_stratum as (
	SELECT
		t_stratum.id,
		t_stratum.stratum,
		t_stratum.geom,
		t_cluster_configuration.cluster_configuration,
		CASE	WHEN t_cluster_configuration.cluster_configuration in ( '2p-r', '2p', '4p' )
			THEN
					st_distance(
						ST_GeometryN(t_cluster_configuration.geom, 1),
						ST_GeometryN(t_cluster_configuration.geom, 2))::integer
		END AS cluster_distance
	FROM nfiesta_test.t_stratum
	INNER JOIN nfiesta_test.t_panel on (t_stratum.id = t_panel.stratum)
	INNER JOIN nfiesta_test.t_cluster_configuration on (t_panel.cluster_configuration = t_cluster_configuration.id)
	WHERE t_stratum.buffered_area_m2 IS NULL
)
, w_stratum_buff as (
	SELECT
		id,
		stratum,
		CASE 	WHEN cluster_configuration = '2p-r' THEN
				nfiesta_test.fn_create_buffered_geometry(geom, 100, cluster_distance)
			WHEN cluster_configuration = '2p' THEN
				nfiesta_test.fn_create_buffered_geometry(geom, 200, cluster_distance)
			WHEN cluster_configuration = '4p' THEN
				nfiesta_test.fn_create_buffered_geometry(geom, 300, cluster_distance)
			WHEN cluster_configuration = '1p' THEN
				NULL
			ELSE
				NULL --nfiesta_test.fn_create_buffered_geometry(geom, 0, NULL::integer)
		END AS buff_geom
	FROM w_stratum
)
, w_stratum_buff_area as (
	SELECT
		id,
		stratum,
		buff_geom AS geom_buffered,
		ST_Area(buff_geom) AS area_m2_buffered
	FROM
		w_stratum_buff
	WHERE
		buff_geom IS NOT NULL
)
UPDATE nfiesta_test.t_stratum
SET
	buffered_area_m2 = w_stratum_buff_area.area_m2_buffered,
	geom_buffered = w_stratum_buff_area.geom_buffered
FROM w_stratum_buff_area
WHERE w_stratum_buff_area.id = t_stratum.id
;

/*
select stratum, area_m2, buffered_area_m2 from nfiesta_test.t_stratum order by stratum;
+-----------+-------------------+--------------------+
| stratum   | area_m2           | buffered_area_m2   |
|-----------+-------------------+--------------------|
| NFRD11    | 5762510887.656536 | <null>             |
| NFRD12    | 8025410073.69441  | 8279634668.709105  |
| NFRD13    | 4851632964.947233 | <null>             |
| NFRD14    | 7273947545.745548 | <null>             |
| NFRD7     | 7822509994.809708 | 8076100362.160962  |
+-----------+-------------------+--------------------+
SELECT 5
*/
/*
update nfiesta_test.t_stratum set area_m2 = 5762510887.656536, buffered_area_m2 = NULL where stratum = 'NFRD11';
update nfiesta_test.t_stratum set area_m2 = 8025410073.69441, buffered_area_m2 = 8279634668.709105 where stratum = 'NFRD12';
update nfiesta_test.t_stratum set area_m2 = 4851632964.947233, buffered_area_m2 = NULL where stratum = 'NFRD13';
update nfiesta_test.t_stratum set area_m2 = 7273947545.745548, buffered_area_m2 = NULL where stratum = 'NFRD14';
update nfiesta_test.t_stratum set area_m2 = 7822509994.809708, buffered_area_m2 = 8076100362.160962 where stratum = 'NFRD7';
*/
--
-- Data for Name: cm_cluster2panel_mapping; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

insert into nfiesta_test.cm_cluster2panel_mapping(panel, cluster, sampling_weight)
select
	(select id from nfiesta_test.t_panel where t_panel.panel = clusters.panel) as panel,
	(select id from nfiesta_test.t_cluster where t_cluster.cluster = clusters.cluster) as cluster,
	sampling_weight
from csv.clusters;

--
-- Data for Name: f_p_plot; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

insert into nfiesta_test.f_p_plot(plot, geom, cluster, coordinates_degraded, comment)
select
	plot,
	ST_GeomFromEWKT(plot_geometry) as geom,
	(select id from nfiesta_test.t_cluster where t_cluster.cluster = plots.cluster) as cluster,
	coordinates_degraded,
	comment
from csv.plots;

--
-- Data for Name: cm_plot2cell_mapping; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

CREATE FOREIGN TABLE csv.plot_cell_associations (
	country				integer				not null,
	strata_set			character varying(20)		not null,
	stratum				character varying(20)		not null,
	panel				character varying(20)		not null,
	cluster				character varying(20)		not null,
	plot				character varying(20)		not null,
	estimation_cell_collection 	character varying(20)		not null,
	estimation_cell			character varying(20)		not null,
	comment				text
) SERVER csv_files
OPTIONS ( header 'true', format 'csv', filename '/builds/nfiesta/nfiesta_pg/sql/csv/plot_cell_associations.csv' );

CREATE UNIQUE INDEX cm_plot2cell_mapping_plot_estimation_cell_idx ON nfiesta_test.cm_plot2cell_mapping (plot, estimation_cell);
ALTER TABLE nfiesta_test.cm_plot2cell_mapping ADD CONSTRAINT cm_plot2cell_mapping__unique_estimation_cell UNIQUE USING INDEX cm_plot2cell_mapping_plot_estimation_cell_idx;

with w_dist_associations as (
	select country, cluster, plot, estimation_cell
	from csv.plot_cell_associations
	group by country, cluster, plot, estimation_cell
)
insert into nfiesta_test.cm_plot2cell_mapping(plot, estimation_cell)
select
	(select gid from nfiesta_test.f_p_plot where f_p_plot.plot = w_dist_associations.plot),
	(select id from nfiesta_test.c_estimation_cell where c_estimation_cell.label = w_dist_associations.estimation_cell)
from w_dist_associations
order by plot, estimation_cell
;

--
-- Data for Name: cm_plot2cluster_config_mapping; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

insert into nfiesta_test.cm_plot2cluster_config_mapping (cluster_configuration, plot)
select
	t_cluster_configuration.id,
	f_p_plot.gid
from csv.plots
inner join nfiesta_test.f_p_plot ON (plots.plot = f_p_plot.plot)
inner join nfiesta_test.t_panel ON plots.panel = t_panel.panel
inner join nfiesta_test.t_cluster_configuration ON t_cluster_configuration.id = t_panel.cluster_configuration
group by t_cluster_configuration.id, f_p_plot.gid
order by t_cluster_configuration.id, f_p_plot.gid
;

--
-- Data for Name: t_inventory_campaign; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

CREATE FOREIGN TABLE csv.inventory_campaigns (
	country			integer				not null,
	inventory_campaign	character varying(20)		not null,
	label			character varying(120)		not null,
	comment			text
) SERVER csv_files
OPTIONS ( header 'true', format 'csv', filename '/builds/nfiesta/nfiesta_pg/sql/csv/inventory_campaigns.csv' );

insert into nfiesta_test.t_inventory_campaign(inventory, label, comment)
select
	inventory_campaign,
	label,
	comment
from csv.inventory_campaigns;

--
-- Data for Name: t_reference_year_set; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

CREATE FOREIGN TABLE csv.reference_year_sets (
	country			integer				not null,
	inventory_campaign	character varying(20)		not null,
	reference_year_set	character varying(20)		not null,
	label			character varying(120)		not null,
	reference_date_begin	date				not null,
	reference_date_end	date				not null,
	comment			text
) SERVER csv_files
OPTIONS ( header 'true', format 'csv', filename '/builds/nfiesta/nfiesta_pg/sql/csv/reference_year_sets.csv' );

insert into nfiesta_test.t_reference_year_set(inventory_campaign, reference_year_set, reference_date_begin, reference_date_end, label, comment)
select
	(select id from nfiesta_test.t_inventory_campaign where t_inventory_campaign.inventory = reference_year_sets.inventory_campaign),
	reference_year_set,
	reference_date_begin,
	reference_date_end,
	label,
	comment
from csv.reference_year_sets;

--
-- Data for Name: t_plot_measurement_dates; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

CREATE FOREIGN TABLE csv.plot_measurement_dates (
	country			integer				not null,
	reference_year_set	character varying(20)		not null,
	cluster			character varying(20)		not null,
	plot			character varying(20)		not null,
	measurement_date	date,
	comment			text
) SERVER csv_files
OPTIONS ( header 'true', format 'csv', filename '/builds/nfiesta/nfiesta_pg/sql/csv/plot_measurement_dates.csv' );

insert into nfiesta_test.t_plot_measurement_dates(plot, reference_year_set, measurement_date)
select
	(select gid from nfiesta_test.f_p_plot where f_p_plot.plot = plot_measurement_dates.plot),
	(select id from nfiesta_test.t_reference_year_set where t_reference_year_set.reference_year_set = plot_measurement_dates.reference_year_set),
	measurement_date
from csv.plot_measurement_dates;

--
-- Data for Name: cm_refyearset2panel_mapping; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

with w_data as (
	select
		t_panel.id as t_panel__id,
		t_reference_year_set.id as t_reference_year_set__id
	from nfiesta_test.t_panel
	inner join nfiesta_test.cm_cluster2panel_mapping ON cm_cluster2panel_mapping.panel = t_panel.id
	inner join nfiesta_test.t_cluster ON t_cluster.id = cm_cluster2panel_mapping.cluster
	inner join nfiesta_test.f_p_plot ON f_p_plot.cluster = t_cluster.id
	inner join nfiesta_test.t_plot_measurement_dates ON t_plot_measurement_dates.plot = f_p_plot.gid
	inner join nfiesta_test.t_reference_year_set ON t_reference_year_set.id = t_plot_measurement_dates.reference_year_set
	group by t_panel.id, t_reference_year_set.id
	order by t_panel.id, t_reference_year_set.id
)
insert into nfiesta_test.cm_refyearset2panel_mapping (panel, reference_year_set)
select t_panel__id, t_reference_year_set__id from w_data;
;

--
-- Data for Name: t_variable; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.t_variable  FROM stdin;
1	1	\N	1	\N
2	1	\N	2	\N
3	1	\N	\N	\N
4	2	\N	\N	\N
5	\N	\N	\N	1
6	\N	\N	\N	2
\.

--
-- Data for Name: t_variable_hierarchy; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

CREATE FOREIGN TABLE csv.variable_hierarchy (
	target_variable			integer		not null,
	area_domain_category_sup	integer,
	sub_population_category_sup	integer,
	area_domain_category		integer,
	sub_population_category		integer
) SERVER csv_files
OPTIONS ( header 'true', format 'csv', filename '/builds/nfiesta/nfiesta_pg/sql/csv/variable_hierarchy.csv' );

with w_data as (
	select
		(select id from nfiesta_test.t_variable
			where t_variable.target_variable                = variable_hierarchy.target_variable and
			coalesce(t_variable.area_domain_category,0)     = coalesce(variable_hierarchy.area_domain_category,0) AND
			coalesce(t_variable.sub_population_category,0)  = coalesce(variable_hierarchy.sub_population_category,0)
		) as variable,
		(select id from nfiesta_test.t_variable
			where t_variable.target_variable                = variable_hierarchy.target_variable and
			coalesce(t_variable.area_domain_category,0)     = coalesce(variable_hierarchy.area_domain_category_sup,0) AND
			coalesce(t_variable.sub_population_category,0)  = coalesce(variable_hierarchy.sub_population_category_sup,0)
		) as variable_superior
	from csv.variable_hierarchy
)
INSERT INTO nfiesta_test.t_variable_hierarchy (variable, variable_superior)
select variable, variable_superior from w_data
where variable is not null and variable_superior is not null
;

--
-- Data for Name: t_auxiliary_data; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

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
OPTIONS ( header 'true', format 'csv', filename '/builds/nfiesta/nfiesta_pg/sql/csv/plot_auxiliary_data_before.csv' );

insert into nfiesta_test.t_auxiliary_data(plot, value, variable)
select
	(select gid from nfiesta_test.f_p_plot where f_p_plot.plot = plot_auxiliary_data.plot),
	value,
	(SELECT id
	FROM
		(SELECT * FROM nfiesta_test.t_variable WHERE target_variable IS NULL) AS t_variable
	WHERE
		plot_auxiliary_data.auxiliary_variable_category = t_variable.auxiliary_variable_category)
from csv.plot_auxiliary_data
where value != 0;

--
-- Data for Name: t_target_data; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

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
OPTIONS ( header 'true', format 'csv', filename '/builds/nfiesta/nfiesta_pg/sql/csv/plot_target_data_before.csv' );

insert into nfiesta_test.t_target_data(plot, value, reference_year_set, variable)
select
	(select gid from nfiesta_test.f_p_plot where f_p_plot.plot = plot_target_data.plot),
	value,
	(select id from nfiesta_test.t_reference_year_set where t_reference_year_set.reference_year_set = plot_target_data.reference_year_set),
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
		))
from csv.plot_target_data
where value != 0;


--
-- Data for Name: t_available_datasets; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

CREATE FOREIGN TABLE csv.available_datasets (
	country				integer				not null,
	strata_set			character varying(20)		not null,
	stratum				character varying(20)		not null,
	panel				character varying(20)		not null,
	reference_year_set		character varying(20),
	target_variable			integer,
	sub_population			integer,
	sub_population_category		integer,
	area_domain			integer,
	area_domain_category		integer,
	auxiliary_variable		integer,
	auxiliary_variable_category	integer,
	comment				text
) SERVER csv_files
OPTIONS ( header 'true', format 'csv', filename '/builds/nfiesta/nfiesta_pg/sql/csv/available_datasets.csv' );

INSERT INTO nfiesta_test.t_available_datasets(panel, reference_year_set, variable)
SELECT
	(SELECT id FROM nfiesta_test.t_panel WHERE t_panel.panel = available_datasets.panel),
	(SELECT id FROM nfiesta_test.t_reference_year_set WHERE t_reference_year_set.reference_year_set = available_datasets.reference_year_set),
	(SELECT id FROM nfiesta_test.t_variable
		WHERE (
			CASE WHEN t_variable.target_variable IS NOT NULL THEN
				available_datasets.target_variable = t_variable.target_variable
			ELSE available_datasets.target_variable IS NULL END AND
			CASE WHEN (t_variable.sub_population_category IS NOT NULL) THEN
				available_datasets.sub_population_category = t_variable.sub_population_category
			ELSE available_datasets.sub_population_category IS NULL END AND
			CASE WHEN (t_variable.area_domain_category IS NOT NULL) THEN
				available_datasets.area_domain_category = t_variable.area_domain_category
			ELSE available_datasets.area_domain_category IS NULL END AND
			CASE WHEN t_variable.auxiliary_variable_category IS NOT NULL THEN
				available_datasets.auxiliary_variable_category = t_variable.auxiliary_variable_category
			ELSE available_datasets.auxiliary_variable_category IS NULL END
			)
	)
FROM csv.available_datasets;

--
-- Name: t_available_datasets_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.t_available_datasets_id_seq', (select max(id) from nfiesta_test.t_available_datasets), true);

--
-- Name: c_area_domain_category_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.c_area_domain_category_id_seq', (select max(id) from nfiesta_test.c_area_domain_category), true);


--
-- Name: c_area_domain_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.c_area_domain_id_seq', (select max(id) from nfiesta_test.c_area_domain), true);


--
-- Name: c_auxiliary_variable_category_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.c_auxiliary_variable_category_id_seq', (select max(id) from nfiesta_test.c_auxiliary_variable_category), true);


--
-- Name: c_auxiliary_variable_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.c_auxiliary_variable_id_seq', (select max(id) from nfiesta_test.c_auxiliary_variable), true);


--
-- Name: c_country_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.c_country_id_seq', (select max(id) from nfiesta_test.c_country), true);


--
-- Name: c_estimation_cell_collection_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.c_estimation_cell_collection_id_seq', (select max(id) from nfiesta_test.c_estimation_cell_collection), true);


--
-- Name: c_estimation_cell_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.c_estimation_cell_id_seq', (select max(id) from nfiesta_test.c_estimation_cell), true);


--
-- Name: c_state_or_change_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.c_state_or_change_id_seq', (select max(id) from nfiesta_test.c_state_or_change), true);


--
-- Name: c_sub_population_category_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.c_sub_population_category_id_seq', (select max(id) from nfiesta_test.c_sub_population_category), true);


--
-- Name: c_sub_population_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.c_sub_population_id_seq', (select max(id) from nfiesta_test.c_sub_population), true);


--
-- Name: c_target_variable_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.c_target_variable_id_seq', (select max(id) from nfiesta_test.c_target_variable), true);


--
-- Name: c_variable_type_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.c_variable_type_id_seq', (select max(id) from nfiesta_test.c_variable_type), true);


--
-- Name: cm_cluster2panel_mapping_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.cm_cluster2panel_mapping_id_seq', (select max(id) from nfiesta_test.cm_cluster2panel_mapping), true);


--
-- Name: cm_plot2cell_mapping_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.cm_plot2cell_mapping_id_seq', (select max(id) from nfiesta_test.cm_plot2cell_mapping), true);


--
-- Name: cm_plot2cluster_config_mapping_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.cm_plot2cluster_config_mapping_id_seq', (select max(id) from nfiesta_test.cm_plot2cluster_config_mapping), true);


--
-- Name: cm_refyearset2panel_mapping_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.cm_refyearset2panel_mapping_id_seq', (select max(id) from nfiesta_test.cm_refyearset2panel_mapping), true);


--
-- Name: f_p_plot_gid_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.f_p_plot_gid_seq', (select max(gid) from nfiesta_test.f_p_plot), true);


--
-- Name: t_auxiliary_data_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--
SELECT pg_catalog.setval('nfiesta_test.t_auxiliary_data_id_seq', (select max(id) from nfiesta_test.t_auxiliary_data), true);


--
-- Name: t_cluster_configuration_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.t_cluster_configuration_id_seq', (select max(id) from nfiesta_test.t_cluster_configuration), true);


--
-- Name: t_cluster_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.t_cluster_id_seq', (select max(id) from nfiesta_test.t_cluster), true);


--
-- Name: t_inventory_campaign_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.t_inventory_campaign_id_seq', (select max(id) from nfiesta_test.t_inventory_campaign), true);


--
-- Name: t_panel_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.t_panel_id_seq', (select max(id) from nfiesta_test.t_panel), true);


--
-- Name: t_plot_measurement_dates_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.t_plot_measurement_dates_id_seq', (select max(id) from nfiesta_test.t_plot_measurement_dates), true);


--
-- Name: t_reference_year_set_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.t_reference_year_set_id_seq', (select max(id) from nfiesta_test.t_reference_year_set), true);


--
-- Name: t_strata_set_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.t_strata_set_id_seq', (select max(id) from nfiesta_test.t_strata_set), true);


--
-- Name: t_stratum_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.t_stratum_id_seq', (select max(id) from nfiesta_test.t_stratum), true);


--
-- Name: t_target_data_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.t_target_data_id_seq', (select max(id) from nfiesta_test.t_target_data), true);

--
-- Name: t_variable_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.t_variable_id_seq', (select max(id) from nfiesta_test.t_variable), true);

--
-- PostgreSQL database dump complete
--
