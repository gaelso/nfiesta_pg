create view @extschema@.v_conf_overview as (
	select
		t_estimate_conf.id as conf_id,
		t_total_estimate_conf.id as tec_id,
		ted_second_ph.id as ted_secph_id,
		ted_zero_ph.id as ted_zerph_id,
		t_aux_conf.id as tac_id,
		t_total_estimate_conf_denom.id as tec_d_id,
		ted_second_ph_denom.id as ted_secph_d_id,
		ted_zero_ph_denom.id as ted_zerph_d_id,
		t_aux_conf_denom.id as tac_d_id,
		case 	when 
				ted_second_ph.id is not null and 
				ted_zero_ph.id is null and 
				ted_second_ph_denom.id is null and 
				ted_zero_ph_denom.id is null 
			then '1p_total'
			when 
				ted_second_ph.id is not null and 
				ted_zero_ph.id is null and 
				ted_second_ph_denom.id is not null and 
				ted_zero_ph_denom.id is null 
			then '1p_ratio'
			when 
				ted_second_ph.id is not null and 
				ted_zero_ph.id is not null and 
				ted_second_ph_denom.id is null and 
				ted_zero_ph_denom.id is null and
				t_aux_conf.sigma = false
			then '2p_total_no_sigma'
			when 
				ted_second_ph.id is not null and 
				ted_zero_ph.id is not null and 
				ted_second_ph_denom.id is null and 
				ted_zero_ph_denom.id is null and
				t_aux_conf.sigma = true
			then '2p_total_with_sigma'
			when 
				ted_second_ph.id is not null and 
				ted_zero_ph.id is not null and 
				ted_second_ph_denom.id is not null and 
				ted_zero_ph_denom.id is not null and 
				t_aux_conf.sigma = false
			then '2p_ratio_no_sigma'
			when 
				ted_second_ph.id is not null and 
				ted_zero_ph.id is not null and 
				ted_second_ph_denom.id is not null and 
				ted_zero_ph_denom.id is not null and
				t_aux_conf.sigma = true
			then '2p_ratio_with_sigma'
			else 'unknown'
		end as estimate_type_str 
	from @extschema@.t_estimate_conf
        inner join @extschema@.t_total_estimate_conf ON t_total_estimate_conf.id = t_estimate_conf.total_estimate_conf
        inner join (select * from @extschema@.t_total_estimate_data where phase = 2) as ted_second_ph ON ted_second_ph.total_estimate_conf = t_total_estimate_conf.id
        left join (select * from @extschema@.t_total_estimate_data where phase = 0) as ted_zero_ph ON ted_zero_ph.total_estimate_conf = t_total_estimate_conf.id
	left join @extschema@.t_aux_conf ON t_aux_conf.id = ted_zero_ph.aux_conf
        left join @extschema@.t_total_estimate_conf as t_total_estimate_conf_denom ON t_total_estimate_conf_denom.id = t_estimate_conf.denominator
        left join (select * from @extschema@.t_total_estimate_data where phase = 2) as ted_second_ph_denom ON ted_second_ph_denom.total_estimate_conf = t_total_estimate_conf_denom.id
        left join (select * from @extschema@.t_total_estimate_data where phase = 0) as ted_zero_ph_denom ON ted_zero_ph_denom.total_estimate_conf = t_total_estimate_conf_denom.id
	left join @extschema@.t_aux_conf as t_aux_conf_denom ON t_aux_conf_denom.id = ted_zero_ph_denom.aux_conf
	order by t_estimate_conf.id
);
