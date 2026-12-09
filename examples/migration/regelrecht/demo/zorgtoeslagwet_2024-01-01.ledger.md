# Migration ledger: rr_zorgtoeslagwet

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/zorgtoeslagwet.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 74 |
| approximated | 1 |
| residue | 1 |
| **total** | 76 |

Fidelity: **2 of 2** source test expectation(s) reproduced (100%).

**7 further expectation(s) are pending** (it reads residue (zorgtoeslagwet_voldoet_aan_voorwaarden), which the translation does not write; waits for residue r1): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:zorgtoeslagwet#adres | input | encoded | input -> a fact the scenario states | rs_adres |  |
| rr:zorgtoeslagwet#adres_huisnummer | input | encoded | input -> a fact the scenario states | rs_adres_huisnummer |  |
| rr:zorgtoeslagwet#adres_postcode | input | encoded | input -> a fact the scenario states | rs_adres_postcode |  |
| rr:zorgtoeslagwet#adres_straat | input | encoded | input -> a fact the scenario states | rs_adres_straat |  |
| rr:zorgtoeslagwet#adres_type | input | encoded | input -> a fact the scenario states | rs_adres_type |  |
| rr:zorgtoeslagwet#adres_woonplaats | input | encoded | input -> a fact the scenario states | rs_adres_woonplaats |  |
| rr:zorgtoeslagwet#algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd | input | encoded | input -> a fact the scenario states | rs_algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd |  |
| rr:zorgtoeslagwet#beleggingen | input | encoded | input -> a fact the scenario states | rs_beleggingen |  |
| rr:zorgtoeslagwet#bsn | input | encoded | input -> a fact the scenario states | rs_bsn |  |
| rr:zorgtoeslagwet#buitenlands_inkomen | input | encoded | input -> a fact the scenario states | rs_buitenlands_inkomen |  |
| rr:zorgtoeslagwet#eigen_woning | input | encoded | input -> a fact the scenario states | rs_eigen_woning |  |
| rr:zorgtoeslagwet#geboortedatum | input | encoded | input -> a fact the scenario states | rs_geboortedatum |  |
| rr:zorgtoeslagwet#gezamenlijk_vermogen_in_eurocent | input | encoded | input -> a fact the scenario states | rs_gezamenlijk_vermogen_in_eurocent |  |
| rr:zorgtoeslagwet#heeft_kinderen_onder_12 | input | encoded | input -> a fact the scenario states | rs_heeft_kinderen_onder_12 |  |
| rr:zorgtoeslagwet#heeft_verdragsverzekering | input | encoded | input -> a fact the scenario states | rs_heeft_verdragsverzekering |  |
| rr:zorgtoeslagwet#heeft_verzekering | input | encoded | input -> a fact the scenario states | rs_heeft_verzekering |  |
| rr:zorgtoeslagwet#inrichting_type | input | encoded | input -> a fact the scenario states | rs_inrichting_type |  |
| rr:zorgtoeslagwet#is_forensisch | input | encoded | input -> a fact the scenario states | rs_is_forensisch |  |
| rr:zorgtoeslagwet#is_gedetineerd | input | encoded | input -> a fact the scenario states | rs_is_gedetineerd |  |
| rr:zorgtoeslagwet#is_in_kinderen_gegevens | input | encoded | input -> a fact the scenario states | rs_is_in_kinderen_gegevens |  |
| rr:zorgtoeslagwet#is_in_medebewoners | input | encoded | input -> a fact the scenario states | rs_is_in_medebewoners |  |
| rr:zorgtoeslagwet#juridische_titel | input | encoded | input -> a fact the scenario states | rs_juridische_titel |  |
| rr:zorgtoeslagwet#kinderen_gegevens_geboortedatum | input | encoded | input -> a fact the scenario states | rs_kinderen_gegevens_geboortedatum |  |
| rr:zorgtoeslagwet#land_van_verblijf | input | encoded | input -> a fact the scenario states | rs_land_van_verblijf |  |
| rr:zorgtoeslagwet#land_verblijf | input | encoded | input -> a fact the scenario states | rs_land_verblijf |  |
| rr:zorgtoeslagwet#levensverwachting_65 | input | encoded | input -> a fact the scenario states | rs_levensverwachting_65 |  |
| rr:zorgtoeslagwet#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | rs_loon_uit_dienstbetrekking |  |
| rr:zorgtoeslagwet#nationaliteit | input | encoded | input -> a fact the scenario states | rs_nationaliteit |  |
| rr:zorgtoeslagwet#onroerend_goed | input | encoded | input -> a fact the scenario states | rs_onroerend_goed |  |
| rr:zorgtoeslagwet#partner_beleggingen | input | encoded | input -> a fact the scenario states | rs_partner_beleggingen |  |
| rr:zorgtoeslagwet#partner_bsn | input | encoded | input -> a fact the scenario states | rs_partner_bsn |  |
| rr:zorgtoeslagwet#partner_buitenlands_inkomen | input | encoded | input -> a fact the scenario states | rs_partner_buitenlands_inkomen |  |
| rr:zorgtoeslagwet#partner_eigen_woning | input | encoded | input -> a fact the scenario states | rs_partner_eigen_woning |  |
| rr:zorgtoeslagwet#partner_geboortedatum | input | encoded | input -> a fact the scenario states | rs_partner_geboortedatum |  |
| rr:zorgtoeslagwet#partner_loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | rs_partner_loon_uit_dienstbetrekking |  |
| rr:zorgtoeslagwet#partner_onroerend_goed | input | encoded | input -> a fact the scenario states | rs_partner_onroerend_goed |  |
| rr:zorgtoeslagwet#partner_reguliere_voordelen | input | encoded | input -> a fact the scenario states | rs_partner_reguliere_voordelen |  |
| rr:zorgtoeslagwet#partner_resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | rs_partner_resultaat_overige_werkzaamheden |  |
| rr:zorgtoeslagwet#partner_schulden | input | encoded | input -> a fact the scenario states | rs_partner_schulden |  |
| rr:zorgtoeslagwet#partner_spaargeld | input | encoded | input -> a fact the scenario states | rs_partner_spaargeld |  |
| rr:zorgtoeslagwet#partner_uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | rs_partner_uitkeringen_en_pensioenen |  |
| rr:zorgtoeslagwet#partner_vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | rs_partner_vervreemdingsvoordelen |  |
| rr:zorgtoeslagwet#partner_winst_uit_onderneming | input | encoded | input -> a fact the scenario states | rs_partner_winst_uit_onderneming |  |
| rr:zorgtoeslagwet#partnerschap_type | input | encoded | input -> a fact the scenario states | rs_partnerschap_type |  |
| rr:zorgtoeslagwet#persoonsgebonden_aftrek | input | encoded | input -> a fact the scenario states | rs_persoonsgebonden_aftrek |  |
| rr:zorgtoeslagwet#polis_status | input | encoded | input -> a fact the scenario states | rs_polis_status |  |
| rr:zorgtoeslagwet#registratie | input | encoded | input -> a fact the scenario states | rs_registratie |  |
| rr:zorgtoeslagwet#reguliere_voordelen | input | encoded | input -> a fact the scenario states | rs_reguliere_voordelen |  |
| rr:zorgtoeslagwet#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | rs_resultaat_overige_werkzaamheden |  |
| rr:zorgtoeslagwet#schulden | input | encoded | input -> a fact the scenario states | rs_schulden |  |
| rr:zorgtoeslagwet#spaargeld | input | encoded | input -> a fact the scenario states | rs_spaargeld |  |
| rr:zorgtoeslagwet#status | input | encoded | input -> a fact the scenario states | rs_status |  |
| rr:zorgtoeslagwet#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | rs_uitkeringen_en_pensioenen |  |
| rr:zorgtoeslagwet#vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | rs_vervreemdingsvoordelen |  |
| rr:zorgtoeslagwet#verwachting_65 | input | encoded | input -> a fact the scenario states | rs_verwachting_65 |  |
| rr:zorgtoeslagwet#wet_brp_heeft_partner | input | encoded | input -> a fact the scenario states | rs_wet_brp_heeft_partner |  |
| rr:zorgtoeslagwet#wet_brp_leeftijd | input | encoded | input -> a fact the scenario states | rs_wet_brp_leeftijd |  |
| rr:zorgtoeslagwet#wet_inkomstenbelasting_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | rs_wet_inkomstenbelasting_inkomen_in_eurocent |  |
| rr:zorgtoeslagwet#wet_inkomstenbelasting_partner_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | rs_wet_inkomstenbelasting_partner_inkomen_in_eurocent |  |
| rr:zorgtoeslagwet#wet_inkomstenbelasting_vermogen_in_eurocent | input | encoded | input -> a fact the scenario states | rs_wet_inkomstenbelasting_vermogen_in_eurocent |  |
| rr:zorgtoeslagwet#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | rs_winst_uit_onderneming |  |
| rr:zorgtoeslagwet#zorgtoeslagwet_regelingen_regeling_vaststelling_standaardpremie_en_bestuursrechtelijke_premies_standaardpremie_in_eurocent | input | encoded | input -> a fact the scenario states | rs_zorgtoeslagwet_regelingen_regeling_vaststelling_standaardpremie_en_bestuursrechtelijke_premies_standaardpremie_in_eurocent |  |
| rr:zorgtoeslagwet#zorgtype | input | encoded | input -> a fact the scenario states | rs_zorgtype |  |
| rr:zorgtoeslagwet#afbouwpercentage_boven_drempel | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_afbouwpercentage_boven_drempel |  |
| rr:zorgtoeslagwet#afbouwpercentage_minimum | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_afbouwpercentage_minimum |  |
| rr:zorgtoeslagwet#zorgtoeslagwet_drempelinkomen_alleenstaande | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_zorgtoeslagwet_drempelinkomen_alleenstaande |  |
| rr:zorgtoeslagwet#drempelinkomen_toeslagpartner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_drempelinkomen_toeslagpartner |  |
| rr:zorgtoeslagwet#zorgtoeslagwet_minimum_leeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_zorgtoeslagwet_minimum_leeftijd |  |
| rr:zorgtoeslagwet#percentage_drempelinkomen_alleenstaand | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_percentage_drempelinkomen_alleenstaand |  |
| rr:zorgtoeslagwet#percentage_drempelinkomen_met_partner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_percentage_drempelinkomen_met_partner |  |
| rr:zorgtoeslagwet#zorgtoeslagwet_vermogensgrens_alleenstaande | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_zorgtoeslagwet_vermogensgrens_alleenstaande |  |
| rr:zorgtoeslagwet#vermogensgrens_toeslagpartner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_vermogensgrens_toeslagpartner |  |
| rr:zorgtoeslagwet#zorgtoeslagwet_voldoet_aan_voorwaarden | derived | residue | residue block r1 with the rule's YAML | rs_zorgtoeslagwet_voldoet_aan_voorwaarden |  |
| rr:zorgtoeslagwet#is_verzekerde_zorgtoeslag | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_is_verzekerde_zorgtoeslag |  |
| rr:zorgtoeslagwet#hoogte_toeslag_in_eurocent | derived | approximated | derived value -> a rule, the formula's names as conditions | rs_hoogte_toeslag_in_eurocent | it reads residue (zorgtoeslagwet_voldoet_aan_voorwaarden), which the translation does not write |
| rr:zorgtoeslagwet#referentiedatum | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_referentiedatum |  |

## Residue

- **rr:zorgtoeslagwet#zorgtoeslagwet_voldoet_aan_voorwaarden** (derived) — residue block r1 with the rule's YAML; in the program: rs_zorgtoeslagwet_voldoet_aan_voorwaarden. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Alleenstaande_met_laag_inkomen_heeft_recht_op_zorgtoeslag | q_is_verzekerde_zorgtoeslag | pass |  |
| Persoon_met_studiefinanciering_heeft_recht_op_zorgtoeslag | q_is_verzekerde_zorgtoeslag | pass |  |


## Coverage of the law's feature files

The law's feature files state 22 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 2 (2 pass, 0 fail) and keeps 7 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 7 |
| another version of the law (its calculation date) | 13 |
| taken: is absent or is unknown (an expectation of no answer, when the twin computes the output) | 2 |
