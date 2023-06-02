--
-- Copyright 2017, 2023 ÚHÚL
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

GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE	@extschema@.cm_area_domain_category TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE		@extschema@.cm_area_domain_category_id_seq TO app_nfiesta;

GRANT SELECT ON TABLE 				@extschema@.cm_area_domain_category TO PUBLIC;
GRANT SELECT ON SEQUENCE 			@extschema@.cm_area_domain_category_id_seq TO PUBLIC;

GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE	@extschema@.cm_sub_population_category TO app_nfiesta;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE		@extschema@.cm_sub_population_category_id_seq TO app_nfiesta;

GRANT SELECT ON TABLE 				@extschema@.cm_sub_population_category TO PUBLIC;
GRANT SELECT ON SEQUENCE 			@extschema@.cm_sub_population_category_id_seq TO PUBLIC;

