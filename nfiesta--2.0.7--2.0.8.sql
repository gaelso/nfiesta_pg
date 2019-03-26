
ALTER TABLE @extschema@.t_total_estimate_data DROP CONSTRAINT check__t_total_estimate_data__cor_phase;

ALTER TABLE @extschema@.t_total_estimate_data ADD CONSTRAINT check__t_total_estimate_data__cor_phase
	CHECK (CASE WHEN phase = 2 THEN cor_phase IS NULL ELSE cor_phase > phase END);

