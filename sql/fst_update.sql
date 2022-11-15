--
-- Copyright 2017, 2022 ÚHÚL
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

-- update column metadata => add etl_join_id into JSON
/*with
w1 as	(
		select
				id,
				((metadata->'cs')->'indikátor') as cs_indicator,
				((metadata->'cs')->'stav nebo změna') as cs_state,
                ((metadata->'cs')->'jednotka výstupu') as cs_unit,
				((metadata->'en')->'indicator') as en_indicator,
				((metadata->'en')->'state or change') as en_state,
                ((metadata->'en')->'unit of result') as en_unit
		from
				nfiesta_test.c_target_variable
		),
w2 as	(
		select
				id,
				json_build_object
					(
					'cs',json_build_object
							(
							'indikátor',cs_indicator,
							'stav nebo změna',cs_state,
							'jednotka výstupu',cs_unit,
							'etl_join_id',id
							),
					'en',json_build_object
							(
							'indicator',en_indicator,
                            'state or change',en_state,
							'unit of result',en_unit,
							'etl_join_id',id
							)
					) as metadata4update
		from w1
		)
update nfiesta_test.c_target_variable set metadata = w2.metadata4update
from w2 where w2.id = c_target_variable.id;
*/
-- check column metadata
select jsonb_pretty(metadata::jsonb) from nfiesta_test.c_target_variable order by id;
