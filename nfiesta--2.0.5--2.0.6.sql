/*
 	small improvements
*/

ALTER TABLE @extschema@.f_a_cell DROP COLUMN cell_inside;
ALTER TABLE @extschema@.f_a_cell DROP COLUMN cell_intersects;

-- lookup of estimate type according to number of phases
CREATE TABLE @extschema@.c_phase_estimate_type (
    id integer NOT NULL,
    label character varying(120) NOT NULL,
    description text NOT NULL
);

COMMENT ON TABLE @extschema@.c_phase_estimate_type IS 'Table of estimate types (total, ratio).';
COMMENT ON COLUMN @extschema@.c_phase_estimate_type.id IS 'Identifier of estimate types.';
COMMENT ON COLUMN @extschema@.c_phase_estimate_type.label IS 'Label of estimate types.';
COMMENT ON COLUMN @extschema@.c_phase_estimate_type.description IS 'Description of estimate types.';

INSERT INTO @extschema@.c_phase_estimate_type (id, label, description) VALUES
(1, '1p', 'One phase estimate.'),
(2, '2p-reg', 'Regression estimate with wall2wall auxiliaries.'),
(3, '2p', 'Two phase estimate.');


ALTER TABLE @extschema@.t_total_estimate_conf ADD COLUMN target_variable integer;
ALTER TABLE @extschema@.t_total_estimate_conf ADD COLUMN phase_estimate_type integer;

ALTER TABLE @extschema@.c_phase_estimate_type
	ADD CONSTRAINT pkey__c_phase_estimate_type__id PRIMARY KEY (id);

ALTER TABLE @extschema@.t_total_estimate_conf
	ADD CONSTRAINT fkey__t_total_estimate_conf__t_variable
	FOREIGN KEY (target_variable) REFERENCES @extschema@.t_variable(id);

ALTER TABLE @extschema@.t_total_estimate_conf
	ADD CONSTRAINT fkey__t_total_estimate_conf__c_phase_estimate_type
	FOREIGN KEY (phase_estimate_type) REFERENCES @extschema@.c_phase_estimate_type(id);

COMMENT ON COLUMN @extschema@.t_total_estimate_conf.target_variable IS 'Target variable of estimate.';
COMMENT ON COLUMN @extschema@.t_total_estimate_conf.phase_estimate_type IS 'Type of estimate considering the character of methodological principals of estimate phases combination.';

UPDATE @extschema@.t_total_estimate_conf SET target_variable = t1.variable
FROM
	@extschema@.t_total_estimate_data AS t1
WHERE
	t_total_estimate_conf.id = t1.total_estimate_conf AND
	t1.phase = 2;

