# Migration ledger: rr_zorgtoeslagwet

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/zorgtoeslagwet.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 80 |
| approximated | 1 |
| residue | 1 |
| **total** | 82 |

Fidelity: **2 of 2** source test expectation(s) reproduced (100%).

**11 further expectation(s) are pending** (it reads residue (zorgtoeslagwet_voldoet_aan_voorwaarden), which the translation does not write; waits for residue r1): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:zorgtoeslagwet#adres | input | encoded | input -> a fact the scenario states | the adres is *a text* |  |
| rr:zorgtoeslagwet#adres_huisnummer | input | encoded | input -> a fact the scenario states | the adres huisnummer is *a text* |  |
| rr:zorgtoeslagwet#adres_postcode | input | encoded | input -> a fact the scenario states | the adres postcode is *a text* |  |
| rr:zorgtoeslagwet#adres_straat | input | encoded | input -> a fact the scenario states | the adres straat is *a text* |  |
| rr:zorgtoeslagwet#adres_type | input | encoded | input -> a fact the scenario states | the adres type is *a text* |  |
| rr:zorgtoeslagwet#adres_woonplaats | input | encoded | input -> a fact the scenario states | the adres woonplaats is *a text* |  |
| rr:zorgtoeslagwet#algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd | input | encoded | input -> a fact the scenario states | the algemene ouderdomswet leeftijdsbepaling pensioenleeftijd is *a number* |  |
| rr:zorgtoeslagwet#beleggingen | input | encoded | input -> a fact the scenario states | the beleggingen is *a number* |  |
| rr:zorgtoeslagwet#bsn | input | encoded | input -> a fact the scenario states | the bsn is *a text* |  |
| rr:zorgtoeslagwet#buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the buitenlands inkomen is *a number* |  |
| rr:zorgtoeslagwet#eigen_woning | input | encoded | input -> a fact the scenario states | the eigen woning is *a number* |  |
| rr:zorgtoeslagwet#geboortedatum | input | encoded | input -> a fact the scenario states | the geboortedatum is *a date* |  |
| rr:zorgtoeslagwet#gezamenlijk_vermogen_in_eurocent | input | encoded | input -> a fact the scenario states | the gezamenlijk vermogen in eurocent is *a number* |  |
| rr:zorgtoeslagwet#heeft_kinderen_onder_12 | input | encoded | input -> a fact the scenario states | the rule heeft kinderen onder 12 holds |  |
| rr:zorgtoeslagwet#inrichting_type | input | encoded | input -> a fact the scenario states | the inrichting type is *a text* |  |
| rr:zorgtoeslagwet#is_gedetineerd | input | encoded | input -> a fact the scenario states | the case is gedetineerd |  |
| rr:zorgtoeslagwet#is_in_kinderen_gegevens | input | encoded | input -> a fact the scenario states | *a kinderen_gegevens_item* is in kinderen gegevens |  |
| rr:zorgtoeslagwet#is_in_medebewoners | input | encoded | input -> a fact the scenario states | *a medebewoners_item* is in medebewoners |  |
| rr:zorgtoeslagwet#is_verzekerde | input | encoded | input -> a fact the scenario states | the case is verzekerde |  |
| rr:zorgtoeslagwet#kinderen_gegevens_geboortedatum | input | encoded | input -> a fact the scenario states | the kinderen gegevens geboortedatum of *a kinderen_gegevens_item* is *a date* |  |
| rr:zorgtoeslagwet#land_van_verblijf | input | encoded | input -> a fact the scenario states | the land van verblijf is *a text* |  |
| rr:zorgtoeslagwet#land_verblijf | input | encoded | input -> a fact the scenario states | the land verblijf is *a text* |  |
| rr:zorgtoeslagwet#levensverwachting_65 | input | encoded | input -> a fact the scenario states | the levensverwachting 65 is *a number* |  |
| rr:zorgtoeslagwet#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the loon uit dienstbetrekking is *a number* |  |
| rr:zorgtoeslagwet#nationaliteit | input | encoded | input -> a fact the scenario states | the nationaliteit is *a text* |  |
| rr:zorgtoeslagwet#onroerend_goed | input | encoded | input -> a fact the scenario states | the onroerend goed is *a number* |  |
| rr:zorgtoeslagwet#partner_beleggingen | input | encoded | input -> a fact the scenario states | the partner beleggingen is *a number* |  |
| rr:zorgtoeslagwet#partner_bsn | input | encoded | input -> a fact the scenario states | the partner bsn is *a text* |  |
| rr:zorgtoeslagwet#partner_buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the partner buitenlands inkomen is *a number* |  |
| rr:zorgtoeslagwet#partner_eigen_woning | input | encoded | input -> a fact the scenario states | the partner eigen woning is *a number* |  |
| rr:zorgtoeslagwet#partner_geboortedatum | input | encoded | input -> a fact the scenario states | the partner geboortedatum is *a date* |  |
| rr:zorgtoeslagwet#partner_loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the partner loon uit dienstbetrekking is *a number* |  |
| rr:zorgtoeslagwet#partner_onroerend_goed | input | encoded | input -> a fact the scenario states | the partner onroerend goed is *a number* |  |
| rr:zorgtoeslagwet#partner_reguliere_voordelen | input | encoded | input -> a fact the scenario states | the partner reguliere voordelen is *a number* |  |
| rr:zorgtoeslagwet#partner_resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the partner resultaat overige werkzaamheden is *a number* |  |
| rr:zorgtoeslagwet#partner_schulden | input | encoded | input -> a fact the scenario states | the partner schulden is *a number* |  |
| rr:zorgtoeslagwet#partner_spaargeld | input | encoded | input -> a fact the scenario states | the partner spaargeld is *a number* |  |
| rr:zorgtoeslagwet#partner_uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the partner uitkeringen en pensioenen is *a number* |  |
| rr:zorgtoeslagwet#partner_vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the partner vervreemdingsvoordelen is *a number* |  |
| rr:zorgtoeslagwet#partner_winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the partner winst uit onderneming is *a number* |  |
| rr:zorgtoeslagwet#partnerschap_type | input | encoded | input -> a fact the scenario states | the partnerschap type is *a text* |  |
| rr:zorgtoeslagwet#persoonsgebonden_aftrek | input | encoded | input -> a fact the scenario states | the persoonsgebonden aftrek is *a number* |  |
| rr:zorgtoeslagwet#polis_status | input | encoded | input -> a fact the scenario states | the polis status is *a text* |  |
| rr:zorgtoeslagwet#registratie | input | encoded | input -> a fact the scenario states | the registratie is *a text* |  |
| rr:zorgtoeslagwet#reguliere_voordelen | input | encoded | input -> a fact the scenario states | the reguliere voordelen is *a number* |  |
| rr:zorgtoeslagwet#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the resultaat overige werkzaamheden is *a number* |  |
| rr:zorgtoeslagwet#schulden | input | encoded | input -> a fact the scenario states | the schulden is *a number* |  |
| rr:zorgtoeslagwet#spaargeld | input | encoded | input -> a fact the scenario states | the spaargeld is *a number* |  |
| rr:zorgtoeslagwet#status | input | encoded | input -> a fact the scenario states | the status is *a text* |  |
| rr:zorgtoeslagwet#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the uitkeringen en pensioenen is *a number* |  |
| rr:zorgtoeslagwet#vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the vervreemdingsvoordelen is *a number* |  |
| rr:zorgtoeslagwet#verwachting_65 | input | encoded | input -> a fact the scenario states | the verwachting 65 is *a number* |  |
| rr:zorgtoeslagwet#wet_brp_heeft_partner | input | encoded | input -> a fact the scenario states | the rule wet brp heeft partner holds |  |
| rr:zorgtoeslagwet#wet_brp_leeftijd | input | encoded | input -> a fact the scenario states | the wet brp leeftijd is *a number* |  |
| rr:zorgtoeslagwet#wet_inkomstenbelasting_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting inkomen in eurocent is *a number* |  |
| rr:zorgtoeslagwet#wet_inkomstenbelasting_partner_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting partner inkomen in eurocent is *a number* |  |
| rr:zorgtoeslagwet#wet_inkomstenbelasting_vermogen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting vermogen in eurocent is *a number* |  |
| rr:zorgtoeslagwet#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the winst uit onderneming is *a number* |  |
| rr:zorgtoeslagwet#zorgtoeslagwet_regelingen_regeling_vaststelling_standaardpremie_en_bestuursrechtelijke_premies_standaardpremie_in_eurocent | input | encoded | input -> a fact the scenario states | the zorgtoeslagwet regelingen regeling vaststelling standaardpremie en bestuursrechtelijke premies standaardpremie in eurocent is *a number* |  |
| rr:zorgtoeslagwet#afbouwpercentage_boven_drempel | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the afbouwpercentage boven drempel is *a number* |  |
| rr:zorgtoeslagwet#afbouwpercentage_minimum | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the afbouwpercentage minimum is *a number* |  |
| rr:zorgtoeslagwet#zorgtoeslagwet_drempelinkomen_alleenstaande | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the zorgtoeslagwet drempelinkomen alleenstaande is *a number* |  |
| rr:zorgtoeslagwet#drempelinkomen_toeslagpartner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the drempelinkomen toeslagpartner is *a number* |  |
| rr:zorgtoeslagwet#zorgtoeslagwet_minimum_leeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the zorgtoeslagwet minimum leeftijd is *a number* |  |
| rr:zorgtoeslagwet#percentage_drempelinkomen_alleenstaand | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the percentage drempelinkomen alleenstaand is *a number* |  |
| rr:zorgtoeslagwet#percentage_drempelinkomen_met_partner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the percentage drempelinkomen met partner is *a number* |  |
| rr:zorgtoeslagwet#zorgtoeslagwet_vermogensgrens_alleenstaande | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the zorgtoeslagwet vermogensgrens alleenstaande is *a number* |  |
| rr:zorgtoeslagwet#vermogensgrens_toeslagpartner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the vermogensgrens toeslagpartner is *a number* |  |
| rr:zorgtoeslagwet#zorgtoeslagwet_voldoet_aan_voorwaarden | derived | residue | residue block r1 with the rule's YAML | the rule zorgtoeslagwet voldoet aan voorwaarden holds |  |
| rr:zorgtoeslagwet#is_verzekerde_zorgtoeslag | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | the case is verzekerde zorgtoeslag |  |
| rr:zorgtoeslagwet#hoogte_toeslag_in_eurocent | derived | approximated | derived value -> a rule, the formula's names as conditions | the hoogte toeslag in eurocent is *a number* | it reads residue (zorgtoeslagwet_voldoet_aan_voorwaarden), which the translation does not write |
| rr:zorgtoeslagwet#referentiedatum | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the referentiedatum is *a date* |  |
| rr:zorgtoeslagwet#land_verblijf_for_partner_bsn | input | encoded | input -> a fact the scenario states | the land verblijf for partner bsn is *a text* |  |
| rr:zorgtoeslagwet#status_for_partner_bsn | input | encoded | input -> a fact the scenario states | the status for partner bsn is *a text* |  |
| rr:zorgtoeslagwet#inrichting_type_for_partner_bsn | input | encoded | input -> a fact the scenario states | the inrichting type for partner bsn is *a text* |  |
| rr:zorgtoeslagwet#polis_status_for_partner_bsn | input | encoded | input -> a fact the scenario states | the polis status for partner bsn is *a text* |  |
| rr:zorgtoeslagwet#registratie_for_partner_bsn | input | encoded | input -> a fact the scenario states | the registratie for partner bsn is *a text* |  |
| rr:zorgtoeslagwet#heeft_verdragsverzekering_for_partner_bsn | derived | encoded | derived judgment -> a rule concluding a sentence | the rule heeft verdragsverzekering for partner bsn holds |  |
| rr:zorgtoeslagwet#heeft_verzekering_for_partner_bsn | derived | encoded | derived judgment -> a rule concluding a sentence | the rule heeft verzekering for partner bsn holds |  |
| rr:zorgtoeslagwet#is_gedetineerd_for_partner_bsn | derived | encoded | derived judgment -> a rule concluding a sentence | the case is gedetineerd for partner bsn |  |
| rr:zorgtoeslagwet#land_van_verblijf_for_partner_bsn | derived | encoded | derived value -> a rule, the formula's names as conditions | the land van verblijf for partner bsn is *a text* |  |
| rr:zorgtoeslagwet#is_verzekerde_for_partner_bsn | derived | encoded | derived judgment -> a rule concluding a sentence | the case is verzekerde for partner bsn |  |

## Residue

- **rr:zorgtoeslagwet#zorgtoeslagwet_voldoet_aan_voorwaarden** (derived) — residue block r1 with the rule's YAML; in the program: the rule zorgtoeslagwet voldoet aan voorwaarden holds. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Alleenstaande_met_laag_inkomen_heeft_recht_op_zorgtoeslag | q_is_verzekerde_zorgtoeslag | pass |  |
| Persoon_met_studiefinanciering_heeft_recht_op_zorgtoeslag | q_is_verzekerde_zorgtoeslag | pass |  |


## Coverage of the law's feature files

The law's feature files state 22 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 2 (2 pass, 0 fail) and keeps 11 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 11 |
| another version of the law (its calculation date) | 9 |
| taken: is absent or is unknown (an expectation of no answer, when the twin computes the output) | 2 |
