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

CREATE EXTENSION postgis;
CREATE EXTENSION plpython3u;
CREATE EXTENSION htc;
CREATE EXTENSION nfiesta_sdesign WITH VERSION "1.0.1";
CREATE SCHEMA nfiesta_test;
CREATE EXTENSION nfiesta WITH SCHEMA nfiesta_test VERSION "2.7.0";
DO $$ DECLARE _version text; BEGIN _version :=	(
												with
												w1 as	(
														select
																version,
																(split_part(version,'.',1))::integer as p1,
																(split_part(version,'.',2))::integer as p2,
																(split_part(version,'.',3))::integer as p3
														from
																pg_available_extension_versions where name = 'nfiesta_sdesign'
														)
												,w2 as	(
														select * from w1 where w1.p1 = (select max(w1.p1) from w1)
														)
												,w3 as	(
														select * from w2 where w2.p2 = (select max(w2.p2) from w2)
														)
												select w3.version from w3 where w3.p3 = (select max(w3.p3) from w3)												
												);
	EXECUTE 'ALTER EXTENSION nfiesta_sdesign UPDATE TO '|| quote_ident(_version) ||';'; END 
$$;
DO $$ DECLARE _version text; BEGIN _version :=	(
												with
												w1 as	(
														select
																version,
																(split_part(version,'.',1))::integer as p1,
																(split_part(version,'.',2))::integer as p2,
																(split_part(version,'.',3))::integer as p3
														from
																pg_available_extension_versions where name = 'nfiesta'
														)
												,w2 as	(
														select * from w1 where w1.p1 = (select max(w1.p1) from w1)
														)
												,w3 as	(
														select * from w2 where w2.p2 = (select max(w2.p2) from w2)
														)
												select w3.version from w3 where w3.p3 = (select max(w3.p3) from w3)													
												);
	EXECUTE 'ALTER EXTENSION nfiesta UPDATE TO '|| quote_ident(_version) ||';'; END 
$$;
