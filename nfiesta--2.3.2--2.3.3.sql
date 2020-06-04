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


ALTER TABLE @extschema@.c_auxiliary_variable_category ADD COLUMN aux_category_1 integer;
ALTER TABLE @extschema@.c_auxiliary_variable_category ADD COLUMN aux_category_2 integer;
ALTER TABLE @extschema@.c_auxiliary_variable_category ADD COLUMN operation varchar(1);
ALTER TABLE @extschema@.c_auxiliary_variable_category ADD COLUMN aggregate integer[];


COMMENT ON COLUMN @extschema@.c_auxiliary_variable_category.aux_category_1 IS 'Identificator of auxiliary_variable_category if the current record is a result of combination of two previously created categories.';
COMMENT ON COLUMN @extschema@.c_auxiliary_variable_category.aux_category_2 IS 'Identificator of the second auxiliary_variable_category from the combination.';
COMMENT ON COLUMN @extschema@.c_auxiliary_variable_category.operation IS 'The mathematical operation between two auxiliary_variable_categories (+,-,x,/).';
COMMENT ON COLUMN @extschema@.c_auxiliary_variable_category.aggregate IS 'Array of auxiliary_variable_categories from which the currect auxiliary_variable_category resulted from as an aggregate of those categories.';

ALTER TABLE @extschema@.c_auxiliary_variable_category ADD CONSTRAINT fkey__c_auxiliary_variable_category__aux_category_1
FOREIGN KEY (aux_category_1) REFERENCES @extschema@.c_auxiliary_variable_category(id)
ON UPDATE CASCADE ON DELETE NO ACTION;

ALTER TABLE @extschema@.c_auxiliary_variable_category ADD CONSTRAINT fkey__c_auxiliary_variable_category__aux_category_2
FOREIGN KEY (aux_category_2) REFERENCES @extschema@.c_auxiliary_variable_category(id)
ON UPDATE CASCADE ON DELETE NO ACTION;

COMMENT ON CONSTRAINT fkey__c_auxiliary_variable_category__aux_category_1 ON @extschema@.c_auxiliary_variable_category  IS 'Foreign key to table itself.';
COMMENT ON CONSTRAINT fkey__c_auxiliary_variable_category__aux_category_2 ON @extschema@.c_auxiliary_variable_category  IS 'Foreign key to table itself.';

ALTER TABLE @extschema@.c_auxiliary_variable_category ADD CONSTRAINT check__c_auxiliary_variable_category__aux_category__operation
CHECK (CASE WHEN aux_category_1 IS NULL THEN aux_category_2 IS NULL AND operation IS NULL WHEN aux_category_1 IS NOT NULL THEN aux_category_2 IS NOT NULL AND operation IS NOT NULL ELSE true END);

ALTER TABLE @extschema@.c_auxiliary_variable_category ADD CONSTRAINT check__c_auxiliary_variable_category__operation
CHECK (operation IN ('+','-','x','/'));

ALTER TABLE @extschema@.c_auxiliary_variable_category ADD CONSTRAINT check__c_auxiliary_variable_category__aggregate
CHECK (CASE WHEN operation IS NOT NULL THEN aggregate IS NULL WHEN aggregate IS NOT NULL THEN operation IS NULL ELSE true END);

COMMENT ON CONSTRAINT check__c_auxiliary_variable_category__aux_category__operation ON @extschema@.c_auxiliary_variable_category  IS 'Check constraint where both aux_category foreign references and column operation are null or not null.';
COMMENT ON CONSTRAINT check__c_auxiliary_variable_category__operation ON @extschema@.c_auxiliary_variable_category  IS 'Check constraint where operation can be only one of four basic mathematical operations.';
COMMENT ON CONSTRAINT check__c_auxiliary_variable_category__aggregate ON @extschema@.c_auxiliary_variable_category  IS 'Check constraint where aggregate must be NULL where operation is NOT NULL and vice versa.';


DROP INDEX uidx__t_total_estimate_conf__all_columns;

CREATE UNIQUE INDEX uidx__t_total_estimate_conf__all_columns ON @extschema@.t_total_estimate_conf
USING btree (estimation_cell, estimate_date_begin, estimate_date_end, target_variable, phase_estimate_type, coalesce(aux_conf,0));

-- <function name="fn_2p_est_configuration" schema="analytical" src="functions/extschema/configuration/fn_2p_est_configuration.sql">
-- </function>

