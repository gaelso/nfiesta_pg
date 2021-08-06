--
-- Copyright 2017, 2021 ÚHÚL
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


-- correct registration into dump
SELECT pg_catalog.pg_extension_config_dump('@extschema@.t_available_datasets', '');
SELECT pg_catalog.pg_extension_config_dump('@extschema@.t_available_datasets_id_seq', '');

SELECT pg_catalog.pg_extension_config_dump('@extschema@.t_stratum_in_estimation_cell', '');
SELECT pg_catalog.pg_extension_config_dump('@extschema@.t_stratum_in_estimation_cell_id_seq', '');



