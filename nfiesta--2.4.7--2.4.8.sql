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

---------------------------------------------------------------------------------------------------

CREATE TABLE @extschema@.t_cell_hierarchy
(
	id		serial NOT NULL,
	cell		integer NOT NULL,
	cell_sup	integer,
	CONSTRAINT pkey__t_cell_hierarchy PRIMARY KEY (id),
	CONSTRAINT fkey__t_cell_hierarchy__f_a_cell FOREIGN KEY (cell) REFERENCES @extschema@.f_a_cell (gid),
	CONSTRAINT fkey__t_cell_hierarchy__f_a_cell_sup FOREIGN KEY (cell_sup) REFERENCES @extschema@.f_a_cell (gid)
);

COMMENT ON TABLE  @extschema@.t_cell_hierarchy IS 'Maping table for table f_a_cell. Storing hierarchy of cells.';
COMMENT ON COLUMN @extschema@.t_cell_hierarchy.cell IS 'Foreign key to gid of f_a_cell.';
COMMENT ON COLUMN @extschema@.t_cell_hierarchy.cell_sup IS 'Foreign key to gid of f_a_cell which is superior in hierarchy.';

SELECT pg_catalog.pg_extension_config_dump('@extschema@.t_cell_hierarchy', '');
SELECT pg_catalog.pg_extension_config_dump('@extschema@.t_cell_hierarchy_id_seq', '');

---------------------------------------------------------------------------------------------------

CREATE VIEW @extschema@.v_cell_hierarchy AS
SELECT cell_sup as node, array_agg(cell) AS edges
FROM @extschema@.t_cell_hierarchy
GROUP BY cell_sup
ORDER BY cell_sup;

---------------------------------------------------------------------------------------------------

CREATE TABLE @extschema@.t_variable_hierarchy
(
	id		serial NOT NULL,
	var		integer NOT NULL,
	var_sup		integer,
	CONSTRAINT pkey__t_variable_hierarchy PRIMARY KEY (id),
	CONSTRAINT fkey__t_variable_hierarchy__variable FOREIGN KEY (var) REFERENCES @extschema@.t_variable (id),
	CONSTRAINT fkey__t_variable_hierarchy__variable_sup FOREIGN KEY (var_sup) REFERENCES @extschema@.t_variable (id)
);

COMMENT ON TABLE  @extschema@.t_variable_hierarchy IS 'Maping table for table f_a_cell. Storing hierarchy of cells.';
COMMENT ON COLUMN @extschema@.t_variable_hierarchy.var IS 'Foreign key to gid of f_a_cell.';
COMMENT ON COLUMN @extschema@.t_variable_hierarchy.var_sup IS 'Foreign key to gid of f_a_cell which is superior in hierarchy.';

SELECT pg_catalog.pg_extension_config_dump('@extschema@.t_variable_hierarchy', '');
SELECT pg_catalog.pg_extension_config_dump('@extschema@.t_variable_hierarchy_id_seq', '');

---------------------------------------------------------------------------------------------------

CREATE VIEW @extschema@.v_variable_hierarchy AS
SELECT var_sup as node, array_agg(var) AS edges
FROM @extschema@.t_variable_hierarchy
GROUP BY var_sup
ORDER BY var_sup;
