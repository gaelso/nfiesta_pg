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

--
-- Data for Name: c_state_or_change; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_state_or_change  FROM stdin;
1	state	State variable.
2	change	Change variable - difference of two states.
\.

--
-- Data for Name: c_variable_type; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_variable_type  FROM stdin;
1	areal variable	Areal variable.
2	productive indicators	Indicators of productivity.
\.

--
-- Data for Name: c_target_variable; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_target_variable  FROM stdin;
1	1	forest area	Forest area according to FAO's definition.	\N
2	1	area of gegoraphical domain	Area of geographical domain.	\N
3	1	forest biomass	Forest biomass.	\N
4	1	growing stock	Growing stock of living trees.	\N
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
1	coniferous or deciduous	Coniferous or deciduous.
\.

--
-- Data for Name: c_sub_population_category; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_sub_population_category  FROM stdin;
1	1	coniferous	Coniferous.
2	1	deciduous	Deciduous.
\.

--
-- Data for Name: c_area_domain; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_area_domain  FROM stdin;
1	land registry	Land use indicated by land registry.
\.

--
-- Data for Name: c_area_domain_category; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_area_domain_category  FROM stdin;
1	1	forest	Forest area indicated by land registry. (CZ. PUPFL)
2	1	non-forest	Non-forest area indicated by land registry (CZ. non-PUPFL).
\.

--
-- Data for Name: c_auxiliary_variable; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_auxiliary_variable  FROM stdin;
1	OLIL 2013	Land use indicated by OLIL 2013.
\.

--
-- Data for Name: c_auxiliary_variable_category; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_auxiliary_variable_category  FROM stdin;
1	1	forest	Forest area indicated by OLIL 2013.
2	1	non-forest	Non-forest area indicated by OLIL 2013.
\.

--
-- Data for Name: c_estimation_cell_collection; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_estimation_cell_collection  FROM stdin;
1	NFR	Natural Forest Regions
2	NFRD	Natural Forest Region Districts
3	INSPIRE 50x50km	INSPIRE grid 50x50km
4	INSPIRE 25x25km	INSPIRE grid 25x25km
\.


--
-- Data for Name: c_estimation_cell; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.c_estimation_cell  FROM stdin;
1	1	NFR16	NFR16 - Českomoravská vrchovina
2	1	NFR27	NFR27 - Hrubý Jeseník
3	1	NFR28	NFR28 - Předhoří Hrubého Jeseníku
4	1	NFR29	NFR29 - Nízký Jeseník
5	1	NFR30	NFR30 - Drahanská vrchovina
6	1	NFR31	NFR31 - Českomoravské mezihoří
7	1	NFR32	NFR32 - Slezská nížina
8	1	NFR33	NFR33 - Předhoří Českomoravské vrchoviny
9	1	NFR34	NFR34 - Hornomoravský úval
10	1	NFR35	NFR35 - Jihomoravské úvaly
11	1	NFR36	NFR36 - Středomoravské Karpaty
12	1	NFR37	NFR37 - Kelečská pahorkatina
13	1	NFR38	NFR38 - Bílé Karpaty a Vizovické vrchy
14	1	NFR39	NFR39 - Podbeskydská pahorkatina
15	1	NFR40	NFR40 - Moravskoslezské Beskydy
16	1	NFR41	NFR41 - Hostýnské a Vsetínské vrchy a Javorníky
17	3	50kmE460N290	50kmE460N290
18	3	50kmE460N295	50kmE460N295
19	3	50kmE465N285	50kmE465N285
20	3	50kmE465N290	50kmE465N290
21	3	50kmE465N295	50kmE465N295
22	3	50kmE470N285	50kmE470N285
23	3	50kmE470N290	50kmE470N290
24	3	50kmE470N295	50kmE470N295
25	3	50kmE470N300	50kmE470N300
26	3	50kmE475N285	50kmE475N285
27	3	50kmE475N290	50kmE475N290
28	3	50kmE475N295	50kmE475N295
29	3	50kmE475N300	50kmE475N300
30	3	50kmE480N285	50kmE480N285
31	3	50kmE480N290	50kmE480N290
32	3	50kmE480N295	50kmE480N295
33	3	50kmE480N300	50kmE480N300
34	3	50kmE480N305	50kmE480N305
35	3	50kmE485N285	50kmE485N285
36	3	50kmE485N290	50kmE485N290
37	3	50kmE485N295	50kmE485N295
38	3	50kmE485N300	50kmE485N300
39	3	50kmE485N305	50kmE485N305
40	3	50kmE490N290	50kmE490N290
41	3	50kmE490N295	50kmE490N295
42	3	50kmE490N300	50kmE490N300
43	3	50kmE495N295	50kmE495N295
44	4	25kmE4625N2925	25kmE4625N2925
45	4	25kmE4625N2950	25kmE4625N2950
46	4	25kmE4650N2900	25kmE4650N2900
47	4	25kmE4650N2925	25kmE4650N2925
48	4	25kmE4650N2950	25kmE4650N2950
49	4	25kmE4675N2875	25kmE4675N2875
50	4	25kmE4675N2900	25kmE4675N2900
51	4	25kmE4675N2925	25kmE4675N2925
52	4	25kmE4675N2950	25kmE4675N2950
53	4	25kmE4675N2975	25kmE4675N2975
54	4	25kmE4700N2875	25kmE4700N2875
55	4	25kmE4700N2900	25kmE4700N2900
56	4	25kmE4700N2925	25kmE4700N2925
57	4	25kmE4700N2950	25kmE4700N2950
58	4	25kmE4700N2975	25kmE4700N2975
59	4	25kmE4725N2875	25kmE4725N2875
60	4	25kmE4725N2900	25kmE4725N2900
61	4	25kmE4725N2925	25kmE4725N2925
62	4	25kmE4725N2950	25kmE4725N2950
63	4	25kmE4725N2975	25kmE4725N2975
64	4	25kmE4725N3000	25kmE4725N3000
65	4	25kmE4750N2850	25kmE4750N2850
66	4	25kmE4750N2875	25kmE4750N2875
67	4	25kmE4750N2900	25kmE4750N2900
68	4	25kmE4750N2925	25kmE4750N2925
69	4	25kmE4750N2950	25kmE4750N2950
70	4	25kmE4750N2975	25kmE4750N2975
71	4	25kmE4750N3000	25kmE4750N3000
72	4	25kmE4775N2850	25kmE4775N2850
73	4	25kmE4775N2875	25kmE4775N2875
74	4	25kmE4775N2900	25kmE4775N2900
75	4	25kmE4775N2925	25kmE4775N2925
76	4	25kmE4775N2950	25kmE4775N2950
77	4	25kmE4775N2975	25kmE4775N2975
78	4	25kmE4775N3000	25kmE4775N3000
79	4	25kmE4800N2850	25kmE4800N2850
80	4	25kmE4800N2875	25kmE4800N2875
81	4	25kmE4800N2900	25kmE4800N2900
82	4	25kmE4800N2925	25kmE4800N2925
83	4	25kmE4800N2950	25kmE4800N2950
84	4	25kmE4800N2975	25kmE4800N2975
85	4	25kmE4800N3000	25kmE4800N3000
86	4	25kmE4800N3025	25kmE4800N3025
87	4	25kmE4800N3050	25kmE4800N3050
88	4	25kmE4825N2850	25kmE4825N2850
89	4	25kmE4825N2875	25kmE4825N2875
90	4	25kmE4825N2900	25kmE4825N2900
91	4	25kmE4825N2925	25kmE4825N2925
92	4	25kmE4825N2950	25kmE4825N2950
93	4	25kmE4825N2975	25kmE4825N2975
94	4	25kmE4825N3000	25kmE4825N3000
95	4	25kmE4825N3025	25kmE4825N3025
96	4	25kmE4825N3050	25kmE4825N3050
97	4	25kmE4850N2875	25kmE4850N2875
98	4	25kmE4850N2900	25kmE4850N2900
99	4	25kmE4850N2925	25kmE4850N2925
100	4	25kmE4850N2950	25kmE4850N2950
101	4	25kmE4850N2975	25kmE4850N2975
102	4	25kmE4850N3000	25kmE4850N3000
103	4	25kmE4850N3025	25kmE4850N3025
104	4	25kmE4850N3050	25kmE4850N3050
105	4	25kmE4875N2875	25kmE4875N2875
106	4	25kmE4875N2900	25kmE4875N2900
107	4	25kmE4875N2925	25kmE4875N2925
108	4	25kmE4875N2950	25kmE4875N2950
109	4	25kmE4875N2975	25kmE4875N2975
110	4	25kmE4875N3000	25kmE4875N3000
111	4	25kmE4875N3025	25kmE4875N3025
112	4	25kmE4900N2900	25kmE4900N2900
113	4	25kmE4900N2925	25kmE4900N2925
114	4	25kmE4900N2950	25kmE4900N2950
115	4	25kmE4900N2975	25kmE4900N2975
116	4	25kmE4900N3000	25kmE4900N3000
117	4	25kmE4925N2925	25kmE4925N2925
118	4	25kmE4925N2950	25kmE4925N2950
119	4	25kmE4925N2975	25kmE4925N2975
120	4	25kmE4925N3000	25kmE4925N3000
121	4	25kmE4950N2950	25kmE4950N2950
122	4	25kmE4950N2975	25kmE4950N2975
123	1	NFRD7	NFRD7 - Českomoravské vrchoviny
124	1	NFRD11	NFRD11 - Východosudetský
125	1	NFRD12	NFRD12 - Moravského podhůří
126	1	NFRD13	NFRD13 - Moravských úvalů
127	1	NFRD14	NFRD14 - Karpatský
\.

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
-- Name: cm_plot2cell_mapping_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--

SELECT pg_catalog.setval('nfiesta_test.cm_plot2cell_mapping_id_seq', (select max(id) from nfiesta_test.cm_plot2cell_mapping), true);


--
-- Name: t_auxiliary_data_id_seq; Type: SEQUENCE SET; Schema: nfiesta_test; Owner: vagrant
--
SELECT pg_catalog.setval('nfiesta_test.t_auxiliary_data_id_seq', (select max(id) from nfiesta_test.t_auxiliary_data), true);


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
