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

CREATE TABLE @extschema@.t_estimation_period (
id			serial 		NOT NULL,
estimate_date_begin	date 		NOT NULL,
estimate_date_end	date 		NOT NULL,
label			varchar(200),
description		text,
CONSTRAINT pkey__t_estimate_period PRIMARY KEY (id)
);

ALTER TABLE @extschema@.t_estimation_period ADD CONSTRAINT
chck__t_estimation_period__estimate_date_begin_end CHECK
(estimate_date_begin < estimate_date_end);

-- sequence privileges

CREATE TABLE @extschema@.t_panel_refyearset_group (
id			serial		NOT NULL,
panel			integer		NOT NULL,
refyearset		integer		NOT NULL,
CONSTRAINT pkey__t_panel_refyearset_group PRIMARY KEY (id)
);

ALTER TABLE @extschema@.t_total_estimate_conf ADD COLUMN panel_refyearset_group integer;

ALTER TABLE @extschema@.t_total_estimate_conf ADD CONSTRAINT
fkey__t_total_estimate_conf__t_panel_refyearset_group FOREIGN KEY (panel_refyearset_group)

COMMENT ON COLUMN @extschema@.t_total_estimate_conf.panel_refyearset_group IS 'Group of panels and appropriate reference year sets used in the estimate of total. This group determines the dataset which enters the calculation.';


INSERT INTO @extschema@.t_estimation_period (estimate_date_begin, estimate_date_end)
SELECT DISTINCT estimate_date_begin, estimate_date_end
FROM @extschema@.t_total_estimate_conf
ORDER BY estimate_date_begin, estimate_date_end;


-- <function="fn_get_panels_in_estimation_cells" schema="extschema" src="functions/extschema/configuration/fn_get_panels_in_estimation_cells.sql">
-- </function>


