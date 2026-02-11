--
-- Copyright 2017, 2026 ÚHÚL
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

-- Upgrade script from version 4.0.0 to 4.1.0

-- remove unnecessary functions, 
-- removal of param areas is not implemented as a use-case to date
DROP FUNCTION nfiesta.fn_delete_param_area(INT);
-- creation of param areas is done within function fn_api_create_param_area_type(int)
DROP FUNCTION nfiesta.fn_create_param_area(INT, INT[]);