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

DROP FUNCTION @extschema@.fn_inverse(double precision[]);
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

-- Function: @extschema@.fn_inverse(double precision[])

-- DROP FUNCTION @extschema@.fn_inverse(double precision[]);

CREATE OR REPLACE FUNCTION @extschema@.fn_inverse(inmat double precision[][])
  RETURNS double precision[][] AS
$BODY$
	from numpy import linalg
	import sys
	#from tabulate import tabulate

	if linalg.cond(inmat) < 1/sys.float_info.epsilon:
	    i = linalg.inv(inmat)
	else:
	    m=inmat #tabulate(inmat, tablefmt="fancy_grid")
	    d=linalg.det(inmat)
	    plpy.info(f'''not able to compute inversion of matrix: \n{m}\ndeterminant: {d}\nlinalg.cond:{linalg.cond(inmat):.3e}, 1/sys.float_info.epsilon:{1/sys.float_info.epsilon:.3e}''')
	    return None

	return list(i.tolist())
$BODY$
  LANGUAGE plpython3u VOLATILE STRICT
  COST 100;

COMMENT ON FUNCTION @extschema@.fn_inverse(double precision[][]) IS 'Function for computing inverse of matrix using python3.';
--------------TEST
/*
select @extschema@.fn_inverse ('{{222477.383519094,7489538.83305858},{7489538.83305858,537848864.980823}}');
-- "{{8.46126431190308e-006,-1.17823001528562e-007},{-1.17823001528562e-007,3.49994221042523e-009}}"
*/
