--
-- Copyright 2017, 2025 NLI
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

--------------------------------------------------------------------------------;
--	fn_student_t_quantile
--------------------------------------------------------------------------------;

	DROP FUNCTION IF EXISTS nfiesta.fn_student_t_quantile(float8, int8);

	CREATE OR REPLACE FUNCTION nfiesta.fn_student_t_quantile(p float8, df int8)
	RETURNS float8
	LANGUAGE plpython3u
	AS
	$function$
		from scipy.stats import t

		if p is None or df is None:
			return None
		if df <= 0:
			return None
		if p <= 0.0 or p >= 1.0:
			return None

		return float(t.ppf(p, df))
	$function$;

	COMMENT ON FUNCTION nfiesta.fn_student_t_quantile(float8, int8)
	IS 'Quantile function for the Student t distribution with df degrees of freedom and probability p.';

/*
	SELECT nfiesta.fn_student_t_quantile(0.95, null);	-- null

	SELECT nfiesta.fn_student_t_quantile(0.95, 27); 	-- 1,703

	SELECT nfiesta.fn_student_t_quantile(0.99, 27); 	-- 2,473
*/