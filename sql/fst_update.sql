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

ALTER EXTENSION nfiesta UPDATE TO '2.5.0';

--
-- Data for Name: t_variable_hierarchy; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

INSERT INTO nfiesta_test.t_variable_hierarchy (var, var_sup)
VALUES
(1,3),
(2,3);

--
-- Data for Name: t_estimation_cell_hierarchy; Type: TABLE DATA; Schema: nfiesta_test; Owner: vagrant
--

COPY nfiesta_test.t_estimation_cell_hierarchy  FROM stdin;
1	77	6
2	101	4
3	51	1
4	56	1
5	123	1
6	45	18
7	50	20
8	52	21
9	60	23
10	62	24
11	64	25
12	72	26
13	74	27
14	76	28
15	78	29
16	88	30
17	90	31
18	92	32
19	2	33
20	94	33
21	96	34
22	106	36
23	108	37
24	110	38
25	118	41
26	120	42
27	1	123
28	51	123
29	56	123
30	7	124
31	4	124
32	3	124
33	2	124
34	94	124
35	101	124
36	8	125
37	6	125
38	5	125
39	77	125
40	83	125
41	10	126
42	9	126
43	11	127
44	12	127
45	13	127
46	14	127
47	15	127
48	16	127
49	107	127
50	114	127
\.
