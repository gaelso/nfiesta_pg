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

/*
with w_nfrd as (
	select id, label, st_setsrid(geom, 5221) as geom from nfiesta_test.c_estimation_cell
	inner join nfiesta_test.f_a_cell on (f_a_cell.estimation_cell = c_estimation_cell.id)
	where estimation_cell_collection = 1 and label like 'NFRD%'
)
, 
w_nfr as (
	select id, label, st_setsrid(geom, 5221) as geom from nfiesta_test.c_estimation_cell
	inner join nfiesta_test.f_a_cell on (f_a_cell.estimation_cell = c_estimation_cell.id)
	where estimation_cell_collection = 1 and id not in (select id from w_nfrd)
)
select format('(%s, %s),', w_nfr.id, w_nfrd.id)
from w_nfrd
left join w_nfr on st_within(w_nfr.geom, w_nfrd.geom)
order by w_nfrd.id, w_nfr.id;
*/

INSERT INTO nfiesta_test.t_estimation_cell_hierarchy (cell, cell_sup)
VALUES
(1, 123),
(2, 124),
(3, 124),
(4, 124),
(7, 124),
(5, 125),
(6, 125),
(8, 125),
(9, 126),
(10, 126),
(11, 127),
(12, 127),
(13, 127),
(14, 127),
(15, 127),
(16, 127);

/*
with w_50km as (
	select id, label, st_setsrid(geom, 5221) as geom from nfiesta_test.c_estimation_cell 
	inner join nfiesta_test.f_a_cell on (f_a_cell.estimation_cell = c_estimation_cell.id)
	where estimation_cell_collection = 3
)
,
w_25km as (
	select id, label, st_setsrid(geom, 5221) as geom from nfiesta_test.c_estimation_cell 
	inner join nfiesta_test.f_a_cell on (f_a_cell.estimation_cell = c_estimation_cell.id)
	where estimation_cell_collection = 4
)
select format('(%s, %s),', w_25km.id, w_50km.id)
from w_50km
left join w_25km on st_within(w_25km.geom, st_buffer(w_50km.geom, 10))
order by w_50km.id, w_25km.id;
*/
INSERT INTO nfiesta_test.t_estimation_cell_hierarchy (cell, cell_sup)
VALUES
(44, 17),
(45, 18),
(49, 19),
(46, 20),
(47, 20),
(50, 20),
(51, 20),
(48, 21),
(52, 21),
(53, 21),
(54, 22),
(59, 22),
(55, 23),
(56, 23),
(60, 23),
(61, 23),
(57, 24),
(58, 24),
(62, 24),
(63, 24),
(64, 25),
(65, 26),
(66, 26),
(72, 26),
(73, 26),
(67, 27),
(68, 27),
(74, 27),
(75, 27),
(69, 28),
(70, 28),
(76, 28),
(77, 28),
(71, 29),
(78, 29),
(79, 30),
(80, 30),
(88, 30),
(89, 30),
(81, 31),
(82, 31),
(90, 31),
(91, 31),
(83, 32),
(84, 32),
(92, 32),
(93, 32),
(85, 33),
(86, 33),
(94, 33),
(95, 33),
(87, 34),
(96, 34),
(97, 35),
(105, 35),
(98, 36),
(99, 36),
(106, 36),
(107, 36),
(100, 37),
(101, 37),
(108, 37),
(109, 37),
(102, 38),
(103, 38),
(110, 38),
(111, 38),
(104, 39),
(112, 40),
(113, 40),
(117, 40),
(114, 41),
(115, 41),
(118, 41),
(119, 41),
(116, 42),
(120, 42),
(121, 43),
(122, 43);
