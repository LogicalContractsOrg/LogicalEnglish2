# Migration ledger: rr_wet_op_de_zorgtoeslag

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_op_de_zorgtoeslag.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 66 |
| approximated | 0 |
| residue | 0 |
| **total** | 66 |

Fidelity: **32 of 32** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_op_de_zorgtoeslag#aanslag_of_navorderingsaanslag_vastgesteld | input | encoded | input -> a fact the scenario states | the rule aanslag of navorderingsaanslag vastgesteld holds |  |
| rr:wet_op_de_zorgtoeslag#algemene_wet_inkomensafhankelijke_regelingen_toetsingsinkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the algemene wet inkomensafhankelijke regelingen toetsingsinkomen in eurocent is *a number* |  |
| rr:wet_op_de_zorgtoeslag#belastbaar_loon | input | encoded | input -> a fact the scenario states | the belastbaar loon is *a number* |  |
| rr:wet_op_de_zorgtoeslag#beleggingen | input | encoded | input -> a fact the scenario states | the beleggingen is *a number* |  |
| rr:wet_op_de_zorgtoeslag#eigen_woning | input | encoded | input -> a fact the scenario states | the eigen woning is *a number* |  |
| rr:wet_op_de_zorgtoeslag#heeft_gehele_berekeningsjaar_dezelfde_partner | input | encoded | input -> a fact the scenario states | the rule heeft gehele berekeningsjaar dezelfde partner holds |  |
| rr:wet_op_de_zorgtoeslag#heeft_toeslagpartner | input | encoded | input -> a fact the scenario states | the rule heeft toeslagpartner holds |  |
| rr:wet_op_de_zorgtoeslag#inkomensgegeven_in_eurocent | input | encoded | input -> a fact the scenario states | the inkomensgegeven in eurocent is *a number* |  |
| rr:wet_op_de_zorgtoeslag#is_verzekerd | input | encoded | input -> a fact the scenario states | the case is verzekerd |  |
| rr:wet_op_de_zorgtoeslag#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the loon uit dienstbetrekking is *a number* |  |
| rr:wet_op_de_zorgtoeslag#niet_in_nederland_belastbaar_inkomen | input | encoded | input -> a fact the scenario states | the niet in nederland belastbaar inkomen is *a number* |  |
| rr:wet_op_de_zorgtoeslag#onroerend_goed | input | encoded | input -> a fact the scenario states | the onroerend goed is *a number* |  |
| rr:wet_op_de_zorgtoeslag#partner_bsn | input | encoded | input -> a fact the scenario states | the partner bsn is *a text* |  |
| rr:wet_op_de_zorgtoeslag#partnerschap_type | input | encoded | input -> a fact the scenario states | the partnerschap type is *a text* |  |
| rr:wet_op_de_zorgtoeslag#polis_status | input | encoded | input -> a fact the scenario states | the polis status is *a text* |  |
| rr:wet_op_de_zorgtoeslag#regeling_standaardpremie_standaardpremie_in_eurocent | input | encoded | input -> a fact the scenario states | the regeling standaardpremie standaardpremie in eurocent is *a number* |  |
| rr:wet_op_de_zorgtoeslag#reguliere_voordelen | input | encoded | input -> a fact the scenario states | the reguliere voordelen is *a number* |  |
| rr:wet_op_de_zorgtoeslag#rendementsgrondslag_in_eurocent | input | encoded | input -> a fact the scenario states | the rendementsgrondslag in eurocent is *a number* |  |
| rr:wet_op_de_zorgtoeslag#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the resultaat overige werkzaamheden is *a number* |  |
| rr:wet_op_de_zorgtoeslag#schulden | input | encoded | input -> a fact the scenario states | the schulden is *a number* |  |
| rr:wet_op_de_zorgtoeslag#spaargeld | input | encoded | input -> a fact the scenario states | the spaargeld is *a number* |  |
| rr:wet_op_de_zorgtoeslag#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the uitkeringen en pensioenen is *a number* |  |
| rr:wet_op_de_zorgtoeslag#verdragsinschrijving | input | encoded | input -> a fact the scenario states | the rule verdragsinschrijving holds |  |
| rr:wet_op_de_zorgtoeslag#vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the vervreemdingsvoordelen is *a number* |  |
| rr:wet_op_de_zorgtoeslag#verzamelinkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the verzamelinkomen in eurocent is *a number* |  |
| rr:wet_op_de_zorgtoeslag#voorschot | input | encoded | input -> a fact the scenario states | the voorschot is *a number* |  |
| rr:wet_op_de_zorgtoeslag#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the winst uit onderneming is *a number* |  |
| rr:wet_op_de_zorgtoeslag#drempelinkomen_aanvrager_met_toeslagpartner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the drempelinkomen aanvrager met toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#wet_op_de_zorgtoeslag_drempelinkomen_alleenstaande | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the wet op de zorgtoeslag drempelinkomen alleenstaande is *a number* |  |
| rr:wet_op_de_zorgtoeslag#percentage_drempelinkomen_alleenstaande | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the percentage drempelinkomen alleenstaande is *a number* |  |
| rr:wet_op_de_zorgtoeslag#percentage_drempelinkomen_partner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the percentage drempelinkomen partner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#percentage_toetsingsinkomen | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the percentage toetsingsinkomen is *a number* |  |
| rr:wet_op_de_zorgtoeslag#vermogensgrens_gezamenlijk | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the vermogensgrens gezamenlijk is *a number* |  |
| rr:wet_op_de_zorgtoeslag#vermogensgrens_verzekerde | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the vermogensgrens verzekerde is *a number* |  |
| rr:wet_op_de_zorgtoeslag#in_aanmerking_genomen_toetsingsinkomen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the in aanmerking genomen toetsingsinkomen in eurocent is *a number* |  |
| rr:wet_op_de_zorgtoeslag#hoogte_zorgtoeslag_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the hoogte zorgtoeslag in eurocent is *a number* |  |
| rr:wet_op_de_zorgtoeslag#heeft_recht_op_zorgtoeslag | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | the rule heeft recht op zorgtoeslag holds |  |
| rr:wet_op_de_zorgtoeslag#vermogen_onder_grens | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | the rule vermogen onder grens holds |  |
| rr:wet_op_de_zorgtoeslag#wet_op_de_zorgtoeslag_standaardpremie_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the wet op de zorgtoeslag standaardpremie in eurocent is *a number* |  |
| rr:wet_op_de_zorgtoeslag#wet_op_de_zorgtoeslag_bevoegd_gezag | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the wet op de zorgtoeslag bevoegd gezag is *a number* |  |
| rr:wet_op_de_zorgtoeslag#wet_op_de_zorgtoeslag_wet_naam | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the wet op de zorgtoeslag wet naam is *a number* |  |
| rr:wet_op_de_zorgtoeslag#vervreemdingsvoordelen_for_bsn_toeslagpartner | input | encoded | input -> a fact the scenario states | the vervreemdingsvoordelen for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#reguliere_voordelen_for_bsn_toeslagpartner | input | encoded | input -> a fact the scenario states | the reguliere voordelen for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#winst_uit_onderneming_for_bsn_toeslagpartner | input | encoded | input -> a fact the scenario states | the winst uit onderneming for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#uitkeringen_en_pensioenen_for_bsn_toeslagpartner | input | encoded | input -> a fact the scenario states | the uitkeringen en pensioenen for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#resultaat_overige_werkzaamheden_for_bsn_toeslagpartner | input | encoded | input -> a fact the scenario states | the resultaat overige werkzaamheden for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#loon_uit_dienstbetrekking_for_bsn_toeslagpartner | input | encoded | input -> a fact the scenario states | the loon uit dienstbetrekking for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#eigen_woning_for_bsn_toeslagpartner | input | encoded | input -> a fact the scenario states | the eigen woning for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#belastbaar_loon_for_bsn_toeslagpartner | input | encoded | input -> a fact the scenario states | the belastbaar loon for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#aanslag_of_navorderingsaanslag_vastgesteld_for_bsn_toeslagpartner | input | encoded | input -> a fact the scenario states | the rule aanslag of navorderingsaanslag vastgesteld for bsn toeslagpartner holds |  |
| rr:wet_op_de_zorgtoeslag#niet_in_nederland_belastbaar_inkomen_for_bsn_toeslagpartner | input | encoded | input -> a fact the scenario states | the niet in nederland belastbaar inkomen for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#algemene_wet_inkomensafhankelijke_regelingen_toetsingsinkomen_in_eurocent_for_bsn_toeslagpartner | derived | encoded | derived value -> a rule, the formula's names as conditions | the algemene wet inkomensafhankelijke regelingen toetsingsinkomen in eurocent for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#inkomensgegeven_in_eurocent_for_bsn_toeslagpartner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the inkomensgegeven in eurocent for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#inkomensgegeven_in_eurocent_for_bsn_toeslagpartner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the inkomensgegeven in eurocent for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#wet_inkomstenbelasting_2001_box1_inkomen_in_eurocent_for_bsn_toeslagpartner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the wet inkomstenbelasting 2001 box1 inkomen in eurocent for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#wet_inkomstenbelasting_2001_box1_inkomen_in_eurocent_for_bsn_toeslagpartner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the wet inkomstenbelasting 2001 box1 inkomen in eurocent for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#wet_inkomstenbelasting_2001_box2_inkomen_in_eurocent_for_bsn_toeslagpartner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the wet inkomstenbelasting 2001 box2 inkomen in eurocent for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#wet_inkomstenbelasting_2001_box2_inkomen_in_eurocent_for_bsn_toeslagpartner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the wet inkomstenbelasting 2001 box2 inkomen in eurocent for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#verzamelinkomen_in_eurocent_for_bsn_toeslagpartner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the verzamelinkomen in eurocent for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#verzamelinkomen_in_eurocent_for_bsn_toeslagpartner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the verzamelinkomen in eurocent for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#spaargeld_for_bsn_toeslagpartner | input | encoded | input -> a fact the scenario states | the spaargeld for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#schulden_for_bsn_toeslagpartner | input | encoded | input -> a fact the scenario states | the schulden for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#onroerend_goed_for_bsn_toeslagpartner | input | encoded | input -> a fact the scenario states | the onroerend goed for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#beleggingen_for_bsn_toeslagpartner | input | encoded | input -> a fact the scenario states | the beleggingen for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#rendementsgrondslag_in_eurocent_for_bsn_toeslagpartner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the rendementsgrondslag in eurocent for bsn toeslagpartner is *a number* |  |
| rr:wet_op_de_zorgtoeslag#rendementsgrondslag_in_eurocent_for_bsn_toeslagpartner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the rendementsgrondslag in eurocent for bsn toeslagpartner is *a number* |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Meerderjarige_met_actieve_polis_heeft_recht_op_zorgtoeslag | q_heeft_recht_op_zorgtoeslag | pass |  |
| Meerderjarige_met_actieve_polis_heeft_recht_op_zorgtoeslag | q_hoogte_zorgtoeslag_in_eurocent | pass |  |
| Laag_inkomen_alleenstaande_heeft_recht_op_zorgtoeslag | q_heeft_recht_op_zorgtoeslag | pass |  |
| Laag_inkomen_alleenstaande_heeft_recht_op_zorgtoeslag | q_hoogte_zorgtoeslag_in_eurocent | pass |  |
| Student_met_studiefinanciering_heeft_recht_op_zorgtoeslag | q_heeft_recht_op_zorgtoeslag | pass |  |
| Student_met_studiefinanciering_heeft_recht_op_zorgtoeslag | q_hoogte_zorgtoeslag_in_eurocent | pass |  |
| Partner_met_gecombineerd_inkomen_boven_de_inkomensgrens_heeft_geen_recht_op_zorgtoeslag | q_heeft_recht_op_zorgtoeslag | pass |  |
| Partner_met_gecombineerd_inkomen_boven_de_inkomensgrens_heeft_geen_recht_op_zorgtoeslag | q_hoogte_zorgtoeslag_in_eurocent | pass |  |
| Partner_met_gecombineerd_inkomen_boven_de_inkomensgrens_heeft_geen_recht_op_zorgtoeslag | q_in_aanmerking_genomen_toetsingsinkomen_in_eurocent | pass |  |
| Partner_zonder_vermogen_met_gezamenlijk_inkomen_heeft_recht_op_zorgtoeslag | q_heeft_recht_op_zorgtoeslag | pass |  |
| Partner_zonder_vermogen_met_gezamenlijk_inkomen_heeft_recht_op_zorgtoeslag | q_hoogte_zorgtoeslag_in_eurocent | pass |  |
| Partner_zonder_vermogen_met_gezamenlijk_inkomen_heeft_recht_op_zorgtoeslag | q_in_aanmerking_genomen_toetsingsinkomen_in_eurocent | pass |  |
| Vermogen_van_de_partner_brengt_het_paar_boven_de_gezamenlijke_vermogensgrens | q_heeft_recht_op_zorgtoeslag | pass |  |
| Partner_niet_het_hele_jaar__alleen_het_eigen_vermogen_telt | q_heeft_recht_op_zorgtoeslag | pass |  |
| Partner_niet_het_hele_jaar__alleen_het_eigen_vermogen_telt | q_hoogte_zorgtoeslag_in_eurocent | pass |  |
| Eigen_vermogen_boven_de_grens_sluit_uit__ook_met_een_partner | q_heeft_recht_op_zorgtoeslag | pass |  |
| Alleenstaande_met_vermogen_boven_de_grens_heeft_geen_recht_op_zorgtoeslag | q_heeft_recht_op_zorgtoeslag | pass |  |
| Alleenstaande_met_box3_vermogen_heeft_recht_op_zorgtoeslag | q_heeft_recht_op_zorgtoeslag | pass |  |
| Alleenstaande_met_box3_vermogen_heeft_recht_op_zorgtoeslag | q_hoogte_zorgtoeslag_in_eurocent | pass |  |
| Verdragsinschrijving_geeft_verzekeringsdekking_bij_inactieve_polis | q_heeft_recht_op_zorgtoeslag | pass |  |
| Verdragsinschrijving_geeft_verzekeringsdekking_bij_inactieve_polis | q_hoogte_zorgtoeslag_in_eurocent | pass |  |
| Standaardpremie_2025_uit_regeling_standaardpremie | q_regeling_standaardpremie_standaardpremie_in_eurocent | pass |  |
| Forensische_zorg_heeft_geen_invloed_op_zorgtoeslag | q_heeft_recht_op_zorgtoeslag | pass |  |
| Forensische_zorg_heeft_geen_invloed_op_zorgtoeslag | q_hoogte_zorgtoeslag_in_eurocent | pass |  |
| Inkomen_boven_het_drempelinkomen_bouwt_de_zorgtoeslag_af | q_heeft_recht_op_zorgtoeslag | pass |  |
| Inkomen_boven_het_drempelinkomen_bouwt_de_zorgtoeslag_af | q_hoogte_zorgtoeslag_in_eurocent | pass |  |
| Boven_de_inkomensgrens_bestaat_geen_recht_op_zorgtoeslag | q_heeft_recht_op_zorgtoeslag | pass |  |
| Boven_de_inkomensgrens_bestaat_geen_recht_op_zorgtoeslag | q_hoogte_zorgtoeslag_in_eurocent | pass |  |
| Zonder_aanslag_inkomstenbelasting_telt_het_belastbare_loon_als_toetsingsinkomen | q_heeft_recht_op_zorgtoeslag | pass |  |
| Zonder_aanslag_inkomstenbelasting_telt_het_belastbare_loon_als_toetsingsinkomen | q_hoogte_zorgtoeslag_in_eurocent | pass |  |
| Niet_in_Nederland_belastbaar_inkomen_telt_mee_in_het_toetsingsinkomen | q_heeft_recht_op_zorgtoeslag | pass |  |
| Niet_in_Nederland_belastbaar_inkomen_telt_mee_in_het_toetsingsinkomen | q_hoogte_zorgtoeslag_in_eurocent | pass |  |


## Coverage of the law's feature files

The law's feature files state 40 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 32 (32 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 32 |
| another version of the law (its calculation date) | 7 |
| not taken: @wip (RegelRecht's own runner leaves it out) | 1 |
