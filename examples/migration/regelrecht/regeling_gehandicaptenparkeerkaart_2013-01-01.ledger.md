# Migration ledger: rr_regeling_gehandicaptenparkeerkaart

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/regeling_gehandicaptenparkeerkaart.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 13 |
| approximated | 0 |
| residue | 0 |
| **total** | 13 |

Fidelity: **8 of 8** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:regeling_gehandicaptenparkeerkaart#aanvrager_eerder_gehandicaptenparkeerkaart_verstrekt | input | encoded | input -> a fact the scenario states | the rule aanvrager eerder gehandicaptenparkeerkaart verstrekt holds |  |
| rr:regeling_gehandicaptenparkeerkaart#bekend_dat_aanvrager_nog_steeds_voldoet | input | encoded | input -> a fact the scenario states | the rule bekend dat aanvrager nog steeds voldoet holds |  |
| rr:regeling_gehandicaptenparkeerkaart#continu_afhankelijk_van_hulp_bestuurder | input | encoded | input -> a fact the scenario states | the rule continu afhankelijk van hulp bestuurder holds |  |
| rr:regeling_gehandicaptenparkeerkaart#ernstige_beperkingen_andere_dan_loopbeperkingen | input | encoded | input -> a fact the scenario states | the rule ernstige beperkingen andere dan loopbeperkingen holds |  |
| rr:regeling_gehandicaptenparkeerkaart#geneeskundig_onderzoek_achterwege_gelaten | input | encoded | input -> a fact the scenario states | the rule geneeskundig onderzoek achterwege gelaten holds |  |
| rr:regeling_gehandicaptenparkeerkaart#geneeskundig_onderzoek_heeft_plaatsgehad | input | encoded | input -> a fact the scenario states | the rule geneeskundig onderzoek heeft plaatsgehad holds |  |
| rr:regeling_gehandicaptenparkeerkaart#keurende_instantie_oordeelt_dat_aanvrager_nog_steeds_voldoet | input | encoded | input -> a fact the scenario states | the rule keurende instantie oordeelt dat aanvrager nog steeds voldoet holds |  |
| rr:regeling_gehandicaptenparkeerkaart#langdurige_loopbeperking | input | encoded | input -> a fact the scenario states | the rule langdurige loopbeperking holds |  |
| rr:regeling_gehandicaptenparkeerkaart#permanent_rolstoelgebonden | input | encoded | input -> a fact the scenario states | the rule permanent rolstoelgebonden holds |  |
| rr:regeling_gehandicaptenparkeerkaart#komt_in_aanmerking_als_bestuurder | derived | encoded | derived judgment -> a rule concluding a sentence | the rule komt in aanmerking als bestuurder holds |  |
| rr:regeling_gehandicaptenparkeerkaart#komt_in_aanmerking_als_passagier | derived | encoded | derived judgment -> a rule concluding a sentence | the rule komt in aanmerking als passagier holds |  |
| rr:regeling_gehandicaptenparkeerkaart#gehandicaptenparkeerkaart_mag_worden_afgegeven | derived | encoded | derived judgment -> a rule concluding a sentence | the rule gehandicaptenparkeerkaart mag worden afgegeven holds |  |
| rr:regeling_gehandicaptenparkeerkaart#geneeskundig_onderzoek_heeft_plaatsgehad | derived | encoded | derived judgment -> a rule concluding a sentence | the rule geneeskundig onderzoek heeft plaatsgehad holds |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Een_langdurige_loopbeperking_geeft_een_kaart_als_bestuurder__niet_als_passagier | q_komt_in_aanmerking_als_bestuurder | pass |  |
| Een_langdurige_loopbeperking_geeft_een_kaart_als_bestuurder__niet_als_passagier | q_komt_in_aanmerking_als_passagier | pass |  |
| Met_continue_hulp_van_de_bestuurder_komt_de_passagier_ook_in_aanmerking | q_komt_in_aanmerking_als_bestuurder | pass |  |
| Met_continue_hulp_van_de_bestuurder_komt_de_passagier_ook_in_aanmerking | q_komt_in_aanmerking_als_passagier | pass |  |
| Ernstige_beperkingen__andere_dan_loopbeperkingen__geven_beide | q_komt_in_aanmerking_als_bestuurder | pass |  |
| Ernstige_beperkingen__andere_dan_loopbeperkingen__geven_beide | q_komt_in_aanmerking_als_passagier | pass |  |
| Zonder_een_van_de_beperkingen_komt_niemand_in_aanmerking | q_komt_in_aanmerking_als_bestuurder | pass |  |
| Zonder_een_van_de_beperkingen_komt_niemand_in_aanmerking | q_komt_in_aanmerking_als_passagier | pass |  |


## Coverage of the law's feature files

The law's feature files state 8 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 8 (8 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 8 |
