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
CREATE EXTENSION nfiesta_sdesign WITH VERSION "1.1.17";
CREATE SCHEMA nfiesta;
CREATE EXTENSION nfiesta WITH SCHEMA nfiesta VERSION "4.2.0";
DO $$ DECLARE _version text; _installed text; BEGIN
	_installed := (select extversion from pg_extension where extname = 'nfiesta_sdesign');
	_version := (select version from pg_available_extension_versions where name = 'nfiesta_sdesign' ORDER BY string_to_array(version, '.')::int[] desc limit 1);
	IF string_to_array(_installed, '.')::int[] < string_to_array(_version, '.')::int[] THEN
		EXECUTE 'ALTER EXTENSION nfiesta_sdesign UPDATE TO '|| quote_ident(_version) ||';';
	END IF; END 
$$;
DO $$ DECLARE _version text; _installed text; BEGIN
	_installed := (select extversion from pg_extension where extname = 'nfiesta');
	_version := (select version from pg_available_extension_versions where name = 'nfiesta' ORDER BY string_to_array(version, '.')::int[] desc limit 1);
	IF string_to_array(_installed, '.')::int[] < string_to_array(_version, '.')::int[] THEN
		EXECUTE 'ALTER EXTENSION nfiesta UPDATE TO '|| quote_ident(_version) ||';';
	END IF; END 
$$;