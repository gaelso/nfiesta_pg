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
-----------------------------------------
-- all 0 in one row -> determinant = 0 -> not invertable
-----------------------------------------
WITH w AS (
	SELECT	array[
			array[2,0,3],
			array[3,2,4],
			array[0,0,0]
		] AS mat
)
, w_res AS (
	SELECT nfiesta.fn_inverse(mat) as mi FROM w
)
SELECT round(t.val::numeric, 10) as val, t.i 
	FROM unnest((SELECT mi FROM w_res)) WITH ORDINALITY AS t(val, i) 
	ORDER BY t.i;
-----------------------------------------
-- all 0 in one column -> determinant = 0 -> not invertable
-----------------------------------------
WITH w AS (
	SELECT	array[
			array[0,2,3],
			array[0,2,4],
			array[0,6,5]
		] AS mat
)
, w_res AS (
	SELECT nfiesta.fn_inverse(mat) as mi FROM w
)
SELECT round(t.val::numeric, 10) as val, t.i 
	FROM unnest((SELECT mi FROM w_res)) WITH ORDINALITY AS t(val, i) 
	ORDER BY t.i;
-----------------------------------------
-- 1 row is a linear combination of 2 others
-----------------------------------------
WITH w AS (
	SELECT	array[
			array[1,2,3],
			array[2,2,1],
			array[3,4,4]
		] AS mat
)
, w_res AS (
	SELECT nfiesta.fn_inverse(mat) as mi FROM w
)
SELECT round(t.val::numeric, 10) as val, t.i 
	FROM unnest((SELECT mi FROM w_res)) WITH ORDINALITY AS t(val, i) 
	ORDER BY t.i;
-----------------------------------------
--  last column result of linear combination of first two columns (z = ax + by where a = 1, b = −1)
-----------------------------------------

WITH w AS (
	SELECT	array[
			array[2,2,0],
			array[4,2,2],
			array[1,6,-5]
		] AS mat
)
, w_res AS (
	SELECT nfiesta.fn_inverse(mat) as mi FROM w
)
SELECT round(t.val::numeric, 10) as val, t.i 
	FROM unnest((SELECT mi FROM w_res)) WITH ORDINALITY AS t(val, i) 
	ORDER BY t.i;
-----------------------------------------
-- OK
-----------------------------------------
WITH w AS (
	SELECT	array[
			array[2,2,1],
			array[4,-2,3],
			array[0,6,3]
		] AS mat
)
, w_res AS (
	SELECT nfiesta.fn_inverse(mat) as mi FROM w
)
SELECT round(t.val::numeric, 10) as val, t.i 
	FROM unnest((SELECT mi FROM w_res)) WITH ORDINALITY AS t(val, i) 
	ORDER BY t.i;
-----------------------------------------
-- OK (https://docs.scipy.org/doc/scipy/reference/tutorial/linalg.html#finding-the-inverse)
-----------------------------------------
WITH w AS (
	SELECT	array[
			array[1,3,5],
			array[2,5,1],
			array[2,3,8]
		] AS mat
)
, w_res AS (
	SELECT nfiesta.fn_inverse(mat) as mi FROM w
)
SELECT round(t.val::numeric, 10) as val, t.i 
	FROM unnest((SELECT mi FROM w_res)) WITH ORDINALITY AS t(val, i) 
	ORDER BY t.i;

-----------------------------------------
-- bigger matrix
-----------------------------------------
-- random number generator changed in PG 15 see https://www.postgresql.org/docs/release/15.0/, https://gitlab.com/nfiesta/nfiesta_pg/-/issues/172#note_1935392248
--select setseed(1);
with w_r as (
        select row_number() over() as i,
        --random() as r
        --from generate_series(1,100)
	r::double precision from (values(0.4999104186659835),(0.770017612227381),(0.7111753978720401),(0.47773722382948947),(0.4348996698704539),(0.31851542705898694),(0.3745776862215706),(0.5290778552363484),(0.39696090303700515),(0.8836384228449994),(0.4060772195260256),(0.2312518157992649),(0.010247106452005994),(0.6146019109976812),(0.011118188673052032),(0.12208471011700439),(0.3350635557532584),(0.4067834436137936),(0.7481927245572422),(0.10930774666327281),(0.4982012310252415),(0.6325837666938305),(0.6388818319052092),(0.8067949420478406),(0.45788483562565574),(0.3522480510378365),(0.8695599370161062),(0.9336903333695936),(0.1460018996686827),(0.8453086881255452),(0.29094004564866793),(0.6387558737866321),(0.9493079239907658),(0.07389885943115715),(0.1325167868268693),(0.22908053139924434),(0.4872474972313583),(0.48742293454690255),(0.5423278080335621),(0.08348816354353161),(0.9569318618739757),(0.2682133386946113),(0.44240164961496475),(0.7636363101266674),(0.37633357721203),(0.1422366661908434),(0.4765189237286478),(0.45010545319922457),(0.9361877907293135),(0.5081423156987093),(0.5048349183336711),(0.730058838055708),(0.3313412468166419),(0.2206075981483373),(0.670472202043797),(0.5537519562813848),(0.4859035955840554),(0.5767819315380258),(0.7929929836432166),(0.41885856582170433),(0.006694877272117594),(0.15255220093944288),(0.014929443198994363),(0.7969519798400562),(0.1299373119162439),(0.2013494394228168),(0.7881375624954501),(0.7013566073503164),(0.8913227819746297),(0.5234264887918876),(0.5001227034629636),(0.5289106868625844),(0.9145387200932404),(0.5272150404734681),(0.13576487687720373),(0.762027132063718),(0.13371856755046707),(0.7039012491427918),(0.19177487236454738),(0.3670007183687254),(0.1373876136994383),(0.8172497671834016),(0.7200907471654716),(0.2981067935247772),(0.7322149254076251),(0.7465893793791629),(0.49825415767996617),(0.1461146068265542),(0.001796290581260962),(0.41350723681606283),(0.30118922704753004),(0.8389675324098498),(0.19694569385624305),(0.4520658093327832),(0.4869696363990812),(0.29925822502979926),(0.4983528779375703),(0.9562649095016162),(0.2819539694591242),(0.928569404200811)
	) as t(r)
)
,w_m  as (
        select
                a.i as r,
                b.i as c,
                a.r*b.r as val
        from w_r as a, w_r as b
)
, w_ra as (
        select r, array_agg(val order by c) as ra
        from w_m
        group by r
)
, w as (
	select array_agg(ra order by r) as mat 
	from w_ra
)
, w_res AS (
	SELECT nfiesta.fn_inverse(mat) as mi FROM w
)
SELECT round(sum(t.val)::numeric, 10) as val, count(t.i) 
	FROM unnest((SELECT mi FROM w_res)) WITH ORDINALITY AS t(val, i) 
;
