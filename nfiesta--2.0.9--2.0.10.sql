--
-- Copyright 2017, 2019 ÚHÚL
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

ALTER TABLE @extschema@.cm_plot2cell_mapping
    ADD CONSTRAINT cm_plot2cell_mapping__plot_estimation_cell_unique UNIQUE (plot, estimation_cell);

ALTER TABLE @extschema@.cm_plot2param_area_mapping
    ADD CONSTRAINT cm_plot2param_area_mapping__plot_param_area_unique UNIQUE (plot, param_area);
