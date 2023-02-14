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
-- DATA DISCLAIMER
-- Any results produced on the basis of openly published Czech National Forest Inventory (CZNFI) sample data
-- do not reflect the true status or changes within any geographical area of the Czech Republic,
-- at, during or between any time occasion(s).
-- In particular, any such results must not be presented or interpreted as an alternative to any information published by CZNFI,
-- be it a past or future CZNFI publication.
--

-- check_TARGET_VARIABLE
select * from nfiesta_test.fn_etl_check_target_variable
(
json_build_object
	(
	'cs',json_build_object
			(
			'indikator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
			'stav nebo zmena',json_build_object('label','state','description','State.'),
			'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
			'etl_join_id',4
			),
	'en',json_build_object
			(
			'indicator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
			'stav nebo zmena',json_build_object('label','state','description','State.'),
			'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
			'etl_join_id',4
			)
	)
);


-- get_TARGET_VARIABLE
select id, jsonb_pretty(metadata::jsonb) as metadata from nfiesta_test.fn_etl_get_target_variable('cs');
select id, jsonb_pretty(metadata::jsonb) as metadata from nfiesta_test.fn_etl_get_target_variable('en');


-- import_TARGET_VARIABLE
select * from nfiesta_test.fn_etl_import_target_variable
(
json_build_object
	(
	'cs',json_build_object
			(
			'indikator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
			'stav nebo zmena',json_build_object('label','state','description','State.'),
			'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
			'etl_join_id',50
			),
	'en',json_build_object
			(
			'indicator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
			'stav nebo zmena',json_build_object('label','state','description','State.'),
			'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
			'etl_join_id',50
			)
	)
);


-- import_TARGET_VARIABLE_METADATA -- FI
select * from nfiesta_test.fn_etl_import_target_variable_metadata
(
5,
json_build_object
	(
	'fi',json_build_object
			(
			'indikator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
			'stav nebo zmena',json_build_object('label','state','description','State.'),
			'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
			'etl_join_id',50
			),
	'en',json_build_object
			(
			'indicator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
			'stav nebo zmena',json_build_object('label','state','description','State.'),
			'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
			'etl_join_id',50
			)
	)
);


-- import_TARGET_VARIABLE_METADATA -- CS
select * from nfiesta_test.fn_etl_import_target_variable_metadata
(
5,
json_build_object
	(
	'cs',json_build_object
			(
			'indikator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
			'stav nebo zmena',json_build_object('label','state','description','State.'),
			'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
			'etl_join_id',50
			),
	'en',json_build_object
			(
			'indicator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
			'stav nebo zmena',json_build_object('label','state','description','State.'),
			'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
			'etl_join_id',50
			)
	)
);


-- check_c_target_variable
select id, metadata from nfiesta_test.c_target_variable order by id;


-- check_TARGET_VARIABLE
select * from nfiesta_test.fn_etl_check_target_variable
(
json_build_object
	(
	'cs',json_build_object
			(
			'indikator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
			'stav nebo zmena',json_build_object('label','state','description','State.'),
			'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
			'etl_join_id',50
			),
	'en',json_build_object
			(
			'indicator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
			'stav nebo zmena',json_build_object('label','state','description','State.'),
			'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
			'etl_join_id',50
			)
	)
);


-- check_VARIABLES => etl process is stopped
-- CS
with
w1 as	(
		select 'NFRD11- 1plot, s2a' as panel, '2011 - 2015' as reference_year_set union all
		select 'NFRD13- 1plot, s2a' as panel, '2011 - 2015' as reference_year_set union all
		select 'NFRD14- 1plot, s2a' as panel, '2011 - 2015' as reference_year_set
		)
,w2 as	(
		select 1 as id,
		json_agg(json_build_object
					(
					'panel',  w1.panel,
					'reference_year_set',  w1.reference_year_set
					)
				) as res from w1
		)
,w3 as	(
		select
				'null'::varchar as vad, 'null'::varchar as vsp, 'null'::varchar as vadc, 'null'::varchar as vspc,
				0::integer as vad_id, 0::integer as vsp_id, 0::integer as vadc_id, 0::integer as vspc_id
			union all
		select
				'zarazeni pozemku podle SLHP' as vad, 'null'::varchar as vsp, 'les podle SLHP'::varchar as vadc, 'null'::varchar as vspc,
				0::integer as vad_id, 0::integer as vsp_id, 0::integer as vadc_id, 0::integer as vspc_id
			union all
		select
				'zarazeni pozemku podle SLHP' as vad, 'null'::varchar as vsp, 'neles podle SLHP'::varchar as vadc, 'null'::varchar as vspc,
				0::integer as vad_id, 0::integer as vsp_id, 0::integer as vadc_id, 0::integer as vspc_id
		)
,w4 as	(
		select 1 as id,
		json_agg(json_build_object
					(
					'area_domain',  w3.vad,
					'sub_population',  w3.vsp,
					'area_domain_category', w3.vadc,
					'sub_population_category', w3.vspc,
					'area_domain_etl_id', w3.vad_id,
					'sub_population_etl_id', w3.vsp_id,
					'area_domain_category_etl_id', w3.vadc_id,
					'sub_population_category_etl_id', w3.vspc_id
					)
				) as res from w3
		)
,w5 as	(
		select
				'CZ' as country,
				1 as target_variable,
				w2.res as panels_and_reference_year_sets,
				w4.res as variables
		from
				w2 inner join w4 on w2.id = w4.id
		)
,w6 as	(
		select json_build_object
			(
			'panels_and_reference_year_sets', w5.panels_and_reference_year_sets,								
			'country',w5.country,
			'target_variable',w5.target_variable,								
			'variables',w5.variables
			) as res from w5
		)
select jsonb_pretty((nfiesta_test.fn_etl_check_variables(w6.res,'cs'::varchar))::jsonb) from w6;


-- check_VARIABLES => etl process is stopped
-- EN
with
w1 as	(
		select 'NFRD11- 1plot, s2a' as panel, '2011 - 2015' as reference_year_set union all
		select 'NFRD13- 1plot, s2a' as panel, '2011 - 2015' as reference_year_set union all
		select 'NFRD14- 1plot, s2a' as panel, '2011 - 2015' as reference_year_set
		)
,w2 as	(
		select 1 as id,
		json_agg(json_build_object
					(
					'panel',  w1.panel,
					'reference_year_set',  w1.reference_year_set
					)
				) as res from w1
		)
,w3 as	(
		select
				'null'::varchar as vad, 'null'::varchar as vsp, 'null'::varchar as vadc, 'null'::varchar as vspc,
				0::integer as vad_id, 0::integer as vsp_id, 0::integer as vadc_id, 0::integer as vspc_id
			union all
		select
				'zarazeni pozemku podle SLHP' as vad, 'null'::varchar as vsp, 'les podle SLHP'::varchar as vadc, 'null'::varchar as vspc,
				0::integer as vad_id, 0::integer as vsp_id, 0::integer as vadc_id, 0::integer as vspc_id
			union all
		select
				'zarazeni pozemku podle SLHP' as vad, 'null'::varchar as vsp, 'neles podle SLHP'::varchar as vadc, 'null'::varchar as vspc,
				0::integer as vad_id, 0::integer as vsp_id, 0::integer as vadc_id, 0::integer as vspc_id
		)
,w4 as	(
		select 1 as id,
		json_agg(json_build_object
					(
					'area_domain',  w3.vad,
					'sub_population',  w3.vsp,
					'area_domain_category', w3.vadc,
					'sub_population_category', w3.vspc,
					'area_domain_etl_id', w3.vad_id,
					'sub_population_etl_id', w3.vsp_id,
					'area_domain_category_etl_id', w3.vadc_id,
					'sub_population_category_etl_id', w3.vspc_id
					)
				) as res from w3
		)
,w5 as	(
		select
				'CZ' as country,
				1 as target_variable,
				w2.res as panels_and_reference_year_sets,
				w4.res as variables
		from
				w2 inner join w4 on w2.id = w4.id
		)
,w6 as	(
		select json_build_object
			(
			'panels_and_reference_year_sets', w5.panels_and_reference_year_sets,								
			'country',w5.country,
			'target_variable',w5.target_variable,								
			'variables',w5.variables
			) as res from w5
		)
select jsonb_pretty((nfiesta_test.fn_etl_check_variables(w6.res,'en'::varchar))::jsonb) from w6;
	

-- check_VARIABLES => ETL process continues
-- CS
with
w1 as	(
		select 'NFRD11- 1plot, s2a' as panel, '2011 - 2015' as reference_year_set union all
		select 'NFRD13- 1plot, s2a' as panel, '2011 - 2015' as reference_year_set union all
		select 'NFRD14- 1plot, s2a' as panel, '2011 - 2015' as reference_year_set
		)
,w2 as	(
		select 1 as id,
		json_agg(json_build_object
					(
					'panel',  w1.panel,
					'reference_year_set',  w1.reference_year_set
					)
				) as res from w1
		)
,w3 as	(
		select
				'null'::varchar as vad, 'null'::varchar as vsp, 'null'::varchar as vadc, 'null'::varchar as vspc,
				0::integer as vad_id, 0::integer as vsp_id, 0::integer as vadc_id, 0::integer as vspc_id
			union all
		select
				'land register according to SFMPG area' as vad, 'null'::varchar as vsp, 'SFMPG forest'::varchar as vadc, 'null'::varchar as vspc,
				3::integer as vad_id, 0::integer as vsp_id, 7::integer as vadc_id, 0::integer as vspc_id
			union all
		select
				'land register according to SFMPG area' as vad, 'null'::varchar as vsp, 'SFMPG non-forest'::varchar as vadc, 'null'::varchar as vspc,
				3::integer as vad_id, 0::integer as vsp_id, 8::integer as vadc_id, 0::integer as vspc_id
			union all
		select
			'land registry' as vad, 'null'::varchar as vsp, 'forest' as vadc, 'null'::varchar as vspc,
			0::integer as vad_id, 0::integer as vsp_id, 0::integer as vadc_id, 0::integer as vspc_id
		union all
		select
			'land registry' as vad, 'null'::varchar as vsp, 'non-forest' as vadc, 'null'::varchar as vspc,
			0::integer as vad_id, 0::integer as vsp_id, 0::integer as vadc_id, 0::integer as vspc_id
		)	
,w4 as	(
		select 1 as id,
		json_agg(json_build_object
					(
					'area_domain',  w3.vad,
					'sub_population',  w3.vsp,
					'area_domain_category', w3.vadc,
					'sub_population_category', w3.vspc,
					'area_domain_etl_id', w3.vad_id,
					'sub_population_etl_id', w3.vsp_id,
					'area_domain_category_etl_id', w3.vadc_id,
					'sub_population_category_etl_id', w3.vspc_id
					)
				) as res from w3
		)
,w5 as	(
		select
				'CZ' as country,
				1 as target_variable,
				w2.res as panels_and_reference_year_sets,
				w4.res as variables
		from
				w2 inner join w4 on w2.id = w4.id
		)
,w6 as	(
		select json_build_object
			(
			'panels_and_reference_year_sets', w5.panels_and_reference_year_sets,								
			'country',w5.country,
			'target_variable',w5.target_variable,								
			'variables',w5.variables
			) as res from w5
		)
select jsonb_pretty((nfiesta_test.fn_etl_check_variables(w6.res,'cs'::varchar))::jsonb) from w6;


-- check_VARIABLES => ETL process continues
-- EN
with
w1 as	(
		select 'NFRD11- 1plot, s2a' as panel, '2011 - 2015' as reference_year_set union all
		select 'NFRD13- 1plot, s2a' as panel, '2011 - 2015' as reference_year_set union all
		select 'NFRD14- 1plot, s2a' as panel, '2011 - 2015' as reference_year_set
		)
,w2 as	(
		select 1 as id,
		json_agg(json_build_object
					(
					'panel',  w1.panel,
					'reference_year_set',  w1.reference_year_set
					)
				) as res from w1
		)
,w3 as	(
		select
				'null'::varchar as vad, 'null'::varchar as vsp, 'null'::varchar as vadc, 'null'::varchar as vspc,
				0::integer as vad_id, 0::integer as vsp_id, 0::integer as vadc_id, 0::integer as vspc_id
			union all
		select
				'land register according to SFMPG area' as vad, 'null'::varchar as vsp, 'SFMPG forest'::varchar as vadc, 'null'::varchar as vspc,
				3::integer as vad_id, 0::integer as vsp_id, 7::integer as vadc_id, 0::integer as vspc_id
			union all
		select
				'land register according to SFMPG area' as vad, 'null'::varchar as vsp, 'SFMPG non-forest'::varchar as vadc, 'null'::varchar as vspc,
				3::integer as vad_id, 0::integer as vsp_id, 8::integer as vadc_id, 0::integer as vspc_id
			union all
		select
			'land registry' as vad, 'null'::varchar as vsp, 'forest' as vadc, 'null'::varchar as vspc,
			0::integer as vad_id, 0::integer as vsp_id, 0::integer as vadc_id, 0::integer as vspc_id
		union all
		select
			'land registry' as vad, 'null'::varchar as vsp, 'non-forest' as vadc, 'null'::varchar as vspc,
			0::integer as vad_id, 0::integer as vsp_id, 0::integer as vadc_id, 0::integer as vspc_id
		)	
,w4 as	(
		select 1 as id,
		json_agg(json_build_object
					(
					'area_domain',  w3.vad,
					'sub_population',  w3.vsp,
					'area_domain_category', w3.vadc,
					'sub_population_category', w3.vspc,
					'area_domain_etl_id', w3.vad_id,
					'sub_population_etl_id', w3.vsp_id,
					'area_domain_category_etl_id', w3.vadc_id,
					'sub_population_category_etl_id', w3.vspc_id
					)
				) as res from w3
		)
,w5 as	(
		select
				'CZ' as country,
				1 as target_variable,
				w2.res as panels_and_reference_year_sets,
				w4.res as variables
		from
				w2 inner join w4 on w2.id = w4.id
		)
,w6 as	(
		select json_build_object
			(
			'panels_and_reference_year_sets', w5.panels_and_reference_year_sets,								
			'country',w5.country,
			'target_variable',w5.target_variable,								
			'variables',w5.variables
			) as res from w5
		)
select jsonb_pretty((nfiesta_test.fn_etl_check_variables(w6.res,'en'::varchar))::jsonb) from w6;


-- get_AREA_DOMAINS
select id, etl_id, label, description, label_en, description from nfiesta_test.fn_etl_get_area_domains(1);
	

-- check_AREA_DOMAIN
select id, etl_id, label, description, label_en, description_en from nfiesta_test.fn_etl_check_area_domain(10,'land registry');
select id, etl_id, label, description, label_en, description_en from nfiesta_test.fn_etl_check_area_domain(10,'land_registry');

	
-- import_AREA_DOMAIN
select * from nfiesta_test.fn_etl_import_area_domain
	(
	11,
	'land tenure (4 categories)'::varchar,
	'The land tenure (according to the Land Use Registry) aggregated into 4 categories.'::text,
	'land tenure (4 categories)'::varchar,
	'The land tenure (according to the Land Use Registry) aggregated into 4 categories.'::text
	);


-- check_c_area_domain
select id, label, description, label_en, description_en from nfiesta_test.c_area_domain order by id;


-- check_AREA_DOMAIN_CATEGORY
select id, etl_id from nfiesta_test.fn_etl_check_area_domain_category(11,1,'non-forest');
select id, etl_id from nfiesta_test.fn_etl_check_area_domain_category(11,1,'non_forest');


-- get_AREA_DOMAIN_CATEGORIES
select id, etl_id, label, description, label_en, description_en from nfiesta_test.fn_etl_get_area_domain_categories(1,1);


-- import_AREA_DOMAIN_CATEGORY => I. category
select * from nfiesta_test.fn_etl_import_area_domain_category(21,2,'state'::varchar,'State.'::text,'state'::varchar,'State.'::text);


-- import_AREA_DOMAIN_CATEGORY => II. category
select * from nfiesta_test.fn_etl_import_area_domain_category(22,2,'municipal'::varchar,'Municipal.'::text,'municipal'::varchar,'Municipal.'::text);


-- import_AREA_DOMAIN_CATEGORY => III. category
select * from nfiesta_test.fn_etl_import_area_domain_category(23,2,'private and ecclesiastical'::varchar,'Private and ecclesiastical.'::text,'private and ecclesiastical'::varchar,'Private and ecclesiastical.'::text);


-- import_AREA_DOMAIN_CATEGORY => IV. category
select * from nfiesta_test.fn_etl_import_area_domain_category(24,2,'not identified'::varchar,'Not identified.'::text,'not identified'::varchar,'Not identified.'::text);


-- check_c_area_domain_category
select id, area_domain, label, description, label_en, description_en from nfiesta_test.c_area_domain_category order by id;


-- get_SUB_POPULATIONS
select id, etl_id, label, description, label_en, description_en from nfiesta_test.fn_etl_get_sub_populations(1);


-- check_SUB_POPULATION
select id, etl_id, label, description, label_en, description_en from nfiesta_test.fn_etl_check_sub_population(20,'coniferous or deciduous');
select id, etl_id, label, description, label_en, description_en from nfiesta_test.fn_etl_check_sub_population(20,'coniferous_or_deciduous');


-- import_SUB_POPULATION
select * from nfiesta_test.fn_etl_import_sub_population
	(
	11,
	'group of 14 woody species (according to Annex to Decree 84/1996 Coll.)'::varchar,
	'The group of 14 woody species (according to Annex to Decree 84/1996 Coll.).'::text,
	'group of 14 woody species (according to Annex to Decree 84/1996 Coll.)'::varchar,
	'The group of 14 woody species (according to Annex to Decree 84/1996 Coll.).'::text
	);


-- check_c_sub_population
select id, label, description, label_en, description_en from nfiesta_test.c_sub_population order by id;


-- get_SUB_POPULATION_CATEGORIES
select id, etl_id, label, description, label_en, description_en from nfiesta_test.fn_etl_get_sub_population_categories(1,1);


-- check_SUB_POPULATION_CATEGORY
select id, etl_id, label, description, label_en, description_en from nfiesta_test.fn_etl_check_sub_population_category(11,1,'deciduous');
select id, etl_id, label, description, label_en, description_en from nfiesta_test.fn_etl_check_sub_population_category(11,1,'Deciduous');


-- import_SUB_POPULATION_CATEGORY => I. category
select * from nfiesta_test.fn_etl_import_sub_population_category(1,2,'norway spruce'::varchar,'Norway spruce.'::text,'norway spruce'::varchar,'Norway spruce.'::text);


-- import_SUB_POPULATION_CATEGORY => II. category
select * from nfiesta_test.fn_etl_import_sub_population_category(2,2,'european silver fir'::varchar,'European silver fir.'::text,'european silver fir'::varchar,'European silver fir.'::text);


-- import_SUB_POPULATION_CATEGORY => III. category
select * from nfiesta_test.fn_etl_import_sub_population_category(3,2,'scots pine'::varchar,'Scots pine.'::text,'scots pine'::varchar,'Scots pine.'::text);


-- import_SUB_POPULATION_CATEGORY => IV. category
select * from nfiesta_test.fn_etl_import_sub_population_category(4,2,'european larch'::varchar,'European larch.'::text,'european larch'::varchar,'European larch.'::text);


-- import_SUB_POPULATION_CATEGORY => V. category
select * from nfiesta_test.fn_etl_import_sub_population_category(5,2,'other coniferous'::varchar,'Other coniferous.'::text,'other coniferous'::varchar,'Other coniferous.'::text);


-- import_SUB_POPULATION_CATEGORY => VI. category
select * from nfiesta_test.fn_etl_import_sub_population_category(6,2,'european beech'::varchar,'European beech.'::text,'european beech'::varchar,'European beech.'::text);


-- import_SUB_POPULATION_CATEGORY => VII. category
select * from nfiesta_test.fn_etl_import_sub_population_category(7,2,'oak species'::varchar,'Oak species.'::text,'oak species'::varchar,'Oak species.'::text);


-- import_SUB_POPULATION_CATEGORY => VIII. category
select * from nfiesta_test.fn_etl_import_sub_population_category(8,2,'uropean hornbeam'::varchar,'European hornbeam.'::text,'european hornbeam'::varchar,'European hornbeam.'::text);


-- import_SUB_POPULATION_CATEGORY => IX. category
select * from nfiesta_test.fn_etl_import_sub_population_category(9,2,'maple species'::varchar,'Maple species.'::text,'maple species'::varchar,'Maple species.'::text);


-- import_SUB_POPULATION_CATEGORY => X. category
select * from nfiesta_test.fn_etl_import_sub_population_category(10,2,'ash species'::varchar,'Ash species.'::text,'ash species'::varchar,'Ash species.'::text);


-- import_SUB_POPULATION_CATEGORY => XI. category
select * from nfiesta_test.fn_etl_import_sub_population_category(11,2,'alder species'::varchar,'Alder species.'::text,'alder species'::varchar,'Alder species.'::text);


-- import_SUB_POPULATION_CATEGORY => XII. category
select * from nfiesta_test.fn_etl_import_sub_population_category(12,2,'birch species'::varchar,'Birch species.'::text,'birch species'::varchar,'Birch species.'::text);


-- import_SUB_POPULATION_CATEGORY => XIII. category
select * from nfiesta_test.fn_etl_import_sub_population_category(13,2,'other hardwood broad'::varchar,'Other hardwood broad.'::text,'other hardwood broad'::varchar,'Other hardwood broad.'::text);


-- import_SUB_POPULATION_CATEGORY => XIV. category
select * from nfiesta_test.fn_etl_import_sub_population_category(14,2,'other softwood broad'::varchar,'Other softwood broad.'::text,'other softwood broad'::varchar,'Other softwood broad.'::text);


-- check_c_sub_population_category
select id, sub_population, label, description, label_en, description_en from nfiesta_test.c_sub_population_category order by id;


-- get_TOPICS
select * from nfiesta_test.fn_etl_get_topics();


-- save_TOPIC
select * from nfiesta_test.fn_etl_save_topic('forest resources (FE/C1)','Forest resources (FE/C1).','forest resources (FE/C1)','Forest resources (FE/C1).');


-- get_TOPICS
select * from nfiesta_test.fn_etl_get_topics();


-- get_TARGET_VARIABLE2TOPIC
select * from nfiesta_test.fn_etl_get_target_variable2topic(1);


-- save_TARGET_VARIABLE2TOPIC
select * from nfiesta_test.fn_etl_save_target_variable2topic(1,3);


-- get_TARGET_VARIABLE2TOPIC
select * from nfiesta_test.fn_etl_get_target_variable2topic(1);


-- check_t_variable
select id, target_variable, sub_population_category, area_domain_category, auxiliary_variable_category from nfiesta_test.t_variable order by id;


-- import_VARIABLE
with
w1 as	(
		select 5 as target_variable, 0 as area_domain_category, 0 as sub_population_category	union all
		select 5 as target_variable, 0 as area_domain_category, 1 as sub_population_category	union all
		select 5 as target_variable, 0 as area_domain_category, 2 as sub_population_category
		),
w2 as	(
		select json_agg
				(json_build_object
							(
								'target_variable', w1.target_variable,
								'area_domain_category', w1.area_domain_category,
								'sub_population_category', w1.sub_population_category
							)
				) as res from w1
		)
select (nfiesta_test.fn_etl_import_variable(w2.res)) from w2;


-- check_t_variable
select id, target_variable, sub_population_category, area_domain_category, auxiliary_variable_category from nfiesta_test.t_variable order by id;


-- check_t_variable_hierarchy
select id, variable, variable_superior from nfiesta_test.t_variable_hierarchy order by id;


-- import_VARIABLE_HIERARCHY
with
w1 as	(
		select 
			5 as target_variable,
			'CZ' as country,
			'MS' as strata_set,
			'NFRD13' as stratum,
			'NFRD13- 1plot, s2a' as panel, 
			'2011 - 2015' as reference_year_set, 
			1 as sub_population_category, 
			0 as area_domain_category, 
			0 as sub_population_category_superior, 
			0 as area_domain_category_superior	
		union all
		select 
			5 as target_variable, 
			'CZ' as country,
			'MS' as strata_set,
			'NFRD13' as stratum,
			'NFRD13- 1plot, s2a' as panel, 
			'2011 - 2015' as reference_year_set, 
			2 as sub_population_category, 
			0 as area_domain_category, 
			0 as sub_population_category_superior, 
			0 as area_domain_category_superior
		),
w2 as	(
		select json_agg
				(json_build_object
							(
								'target_variable', w1.target_variable,
								'country', w1.country,
								'strata_set', w1.strata_set,
								'stratum', w1.stratum,
								'panel', w1.panel,
								'reference_year_set', w1.reference_year_set,
								'sub_population_category', w1.sub_population_category,
								'area_domain_category', w1.area_domain_category,
								'sub_population_category_superior', w1.sub_population_category_superior,
								'area_domain_category_superior', w1.area_domain_category_superior							
							)
				) as res from w1
		)
select (nfiesta_test.fn_etl_import_variable_hierarchy(w2.res)) from w2;


-- check_t_variable_hierarchy
select id, variable, variable_superior from nfiesta_test.t_variable_hierarchy order by id;


-- check_t_available_datasets
select id, panel, reference_year_set, variable from nfiesta_test.t_available_datasets order by panel, reference_year_set, variable;


-- check_t_target_data 
select id, plot, value, reference_year_set, variable, is_latest from nfiesta_test.t_target_data where plot = 8155 order by id;


-- import_LDSITY_VALUES
with
w1 as	(
		select
				5 as target_variable,
				'CZ' as country,
				'MS' as strata_set,
				'NFRD11' as stratum,
				'2011 - 2015' as reference_year_set,
				'NFRD11- 1plot, s2a' as panel,
				'100722' as cluster,
				'1p' as cluster_configuration,
				'NFI2' as inventory_campaign,
				'100722' as plot,
				0 as sub_population_category,
				0 as area_domain_category,
				2936.547670750836 as value
		union all
		select
				5 as target_variable,
				'CZ' as country,
				'MS' as strata_set,
				'NFRD11' as stratum,
				'2011 - 2015' as reference_year_set,
				'NFRD11- 1plot, s2a' as panel,
				'100722' as cluster,
				'1p' as cluster_configuration,
				'NFI2' as inventory_campaign,
				'100722' as plot,
				1 as sub_population_category,
				0 as area_domain_category,
				2936.547670750836 as value
		union all
		select
				5 as target_variable,
				'CZ' as country,
				'MS' as strata_set,
				'NFRD11' as stratum,
				'2011 - 2015' as reference_year_set,
				'NFRD11- 1plot, s2a' as panel,
				'100722' as cluster,
				'1p' as cluster_configuration,
				'NFI2' as inventory_campaign,
				'100722' as plot,
				2 as sub_population_category,
				0 as area_domain_category,
				0.0 as value
		),
w2 as	(
		select json_agg
				(json_build_object
							(
								'target_variable', w1.target_variable,
								'country', w1.country,
								'strata_set', w1.strata_set,
								'stratum', w1.stratum,
								'reference_year_set', w1.reference_year_set,
								'panel', w1.panel,
								'cluster', w1.cluster,
								'cluster_configuration', w1.cluster_configuration,
								'inventory_campaign', w1.inventory_campaign,
								'plot', w1.plot,
								'sub_population_category', w1.sub_population_category,
								'area_domain_category', w1.area_domain_category,
								'value', w1.value
							)
				) as res from w1
		)		
select (nfiesta_test.fn_etl_import_ldsity_values(w2.res)) from w2;
	
	
-- check_t_available_datasets
select id, panel, reference_year_set, variable from nfiesta_test.t_available_datasets order by panel, reference_year_set, variable;


-- check_t_target_data 
select id, plot, value, reference_year_set, variable, is_latest from nfiesta_test.t_target_data order by id;


-- check_TARGET_VARIABLE_METADATAS [EN] -- OK
with
w0 as
(
select json_agg(
json_build_object
			(
			'target_variable',2,
			'etl_id',5,
			'metadata',json_build_object
							(
							'cs',json_build_object
									(
									'indikator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
									'stav nebo zmena',json_build_object('label','state','description','State.'),
									'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
									'etl_join_id',50					
									),
							'en',json_build_object
									(
									'indicator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
									'stav nebo zmena',json_build_object('label','state','description','State.'),
									'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
									'etl_join_id',50
									)
							)
			)) as res
)
,w1 as	(select nfiesta_test.fn_etl_check_target_variable_metadatas(w0.res,'en',null::boolean) as res from w0)
select
		(w1.res).target_variable_source,
		(w1.res).target_variable_target,
		(w1.res).metadata_source,
		(w1.res).metadata_target,
		(w1.res).metadata_diff
from
		w1;


-- check_TARGET_VARIABLE_METADATAS [CS] -- OK
with
w0 as
(
select json_agg(
json_build_object
			(
			'target_variable',2,
			'etl_id',5,
			'metadata',json_build_object
							(
							'cs',json_build_object
									(
									'indikator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
									'stav nebo zmena',json_build_object('label','state','description','State.'),
									'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
									'etl_join_id',50					
									),
							'en',json_build_object
									(
									'indicator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
									'stav nebo zmena',json_build_object('label','state','description','State.'),
									'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
									'etl_join_id',50
									)
							)
			)) as res
)
,w1 as	(select nfiesta_test.fn_etl_check_target_variable_metadatas(w0.res,'cs',null::boolean) as res from w0)
select
		(w1.res).target_variable_source,
		(w1.res).target_variable_target,
		(w1.res).metadata_source,
		(w1.res).metadata_target,
		(w1.res).metadata_diff
from
		w1;


-- check_TARGET_VARIABLE_METADATAS [EN] -- KO
with
w0 as
(
select json_agg(
json_build_object
			(
			'target_variable',2,
			'etl_id',5,
			'metadata',json_build_object
							(
							'cs',json_build_object
									(
									'indikator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
									'stav nebo zmena',json_build_object('label','state','description','State.'),
									'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
									'etl_join_id',50					
									),
							'en',json_build_object
									(
									'indicator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
									'stav nebo zmena',json_build_object('label','change','description','Change.'),
									'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
									'etl_join_id',50
									)
							)
			)) as res
)
,w1 as	(select nfiesta_test.fn_etl_check_target_variable_metadatas(w0.res,'en',null::boolean) as res from w0)
select
		(w1.res).target_variable_source,
		(w1.res).target_variable_target,
		(w1.res).metadata_source,
		(w1.res).metadata_target,
		(w1.res).metadata_diff
from
		w1;


-- check_TARGET_VARIABLE_METADATAS [CS] -- KO
with
w0 as
(
select json_agg(
json_build_object
			(
			'target_variable',2,
			'etl_id',5,
			'metadata',json_build_object
							(
							'cs',json_build_object
									(
									'indikator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
									'stav nebo zmena',json_build_object('label','change','description','Change.'),
									'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
									'etl_join_id',50					
									),
							'en',json_build_object
									(
									'indicator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
									'stav nebo zmena',json_build_object('label','state','description','State.'),
									'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
									'etl_join_id',50
									)
							)
			)) as res
)
,w1 as	(select nfiesta_test.fn_etl_check_target_variable_metadatas(w0.res,'cs',null::boolean) as res from w0)
select
		(w1.res).target_variable_source,
		(w1.res).target_variable_target,
		(w1.res).metadata_source,
		(w1.res).metadata_target,
		(w1.res).metadata_diff,
		(w1.res).metadata_diff_national_language,
		(w1.res).metadata_diff_english_language
from
		w1;


-- update_TARGET_VARIABLE_METADATA [EN,FI] 
with
w0 as
(
select json_build_object
			(
			'cs',json_build_object
					(
					'indikator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
					'stav nebo zmena',json_build_object('label','state','description','State.'),
					'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
					'etl_join_id',50					
					),
			'en',json_build_object
					(
					'indicator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
					'stav nebo zmena',json_build_object('label','state','description','State.'),
					'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
					'etl_join_id',500
					),
			'fi',json_build_object
					(
					'indicator',json_build_object('label','number of merch stems','description','Number of merchantable wood stems.'),
					'stav nebo zmena',json_build_object('label','state','description','State.'),
					'jednotka vystupu',json_build_object('label','pc.','description','Piece.'),
					'etl_join_id',500
					)
			) as res
)
select nfiesta_test.fn_etl_update_target_variable_metadata(5,w0.res,true,'fi'::character varying) from w0;
