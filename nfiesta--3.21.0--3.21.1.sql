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

-- <function name="fn_api_save_g_beta" schema="nfiesta" src="functions/extschema/configuration/fn_api_save_g_beta.sql">
-- Copyright 2017 -- 2028 ÚHÚL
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

---------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------
alter table nfiesta.t_estimation_cell_hierarchy add constraint ukey__t_estimation_cell_hierarchy unique (cell,cell_superior);

comment on constraint ukey__t_estimation_cell_hierarchy on nfiesta.t_estimation_cell_hierarchy
is 'Unique key on column cell and cell_superior.';
---------------------------------------------------------------------------------------------------	
create or replace function nfiesta.fn_t_aux_total_check_is_latest()
 returns trigger
 language plpgsql
as $function$
begin
		if	(
			select count(*) > 1 from nfiesta.t_aux_total
			where estimation_cell = new.estimation_cell
			and variable = new.variable
			and is_latest = true
			)
		then
			raise exception 'Error 01: fn_t_aux_total_check_is_latest: Not allowed insert the value of is_latest in the table t_aux_total for records estimation_cell = % and variable = %, due to the fact that the value of is_latest = TRUE would be filled more than once!', new.estimation_cell, new.variable;
		end if;

	return new;
end;
$function$
;

comment on function nfiesta.fn_t_aux_total_check_is_latest() is 'A trigger function that checks that only one value is_latest = TRUE for the same estimation_cell and variable records.';
grant execute on function nfiesta.fn_t_aux_total_check_is_latest() to public;
---------------------------------------------------------------------------------------------------
create trigger fn_t_aux_total_check_is_latest after insert on nfiesta.t_aux_total for each row execute function nfiesta.fn_t_aux_total_check_is_latest();
---------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------