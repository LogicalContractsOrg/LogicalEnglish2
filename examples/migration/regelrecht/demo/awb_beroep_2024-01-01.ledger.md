# Migration ledger: rr_awb_beroep

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/awb/beroep.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 26 |
| approximated | 1 |
| residue | 0 |
| **total** | 27 |

Fidelity: **10 of 10** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:awb/beroep#adres | input | encoded | input -> a fact the scenario states | the adres is *a text* |  |
| rr:awb/beroep#jurisdictie_rechtbank | input | encoded | input -> a fact the scenario states | the jurisdictie rechtbank is *a text* |  |
| rr:awb/beroep#wet_beroepstermijn_weken | input | encoded | input -> a fact the scenario states | the wet beroepstermijn weken is *a text* |  |
| rr:awb/beroep#wet_competent_court | input | encoded | input -> a fact the scenario states | the wet competent court is *a text* |  |
| rr:awb/beroep#wet_decision_type | input | encoded | input -> a fact the scenario states | the wet decision type is *a text* |  |
| rr:awb/beroep#wet_legal_character | input | encoded | input -> a fact the scenario states | the wet legal character is *a text* |  |
| rr:awb/beroep#wet_name | input | encoded | input -> a fact the scenario states | the wet name is *a text* |  |
| rr:awb/beroep#wet_voorbereidingsprocedure | input | encoded | input -> a fact the scenario states | the wet voorbereidingsprocedure is *a text* |  |
| rr:awb/beroep#zaak_approved | input | encoded | input -> a fact the scenario states | the zaak approved is *a text* |  |
| rr:awb/beroep#zaak_status | input | encoded | input -> a fact the scenario states | the zaak status is *a text* |  |
| rr:awb/beroep#default_court | derived | encoded | derived value -> a rule, the formula's names as conditions | the default court is *a text* |  |
| rr:awb/beroep#default_court_type | derived | encoded | derived value -> a rule, the formula's names as conditions | the default court type is *a text* |  |
| rr:awb/beroep#default_termijn_beroep_weken | derived | encoded | derived value -> a rule, the formula's names as conditions | the default termijn beroep weken is *a number* |  |
| rr:awb/beroep#type_rechter | derived | encoded | derived value -> a rule, the formula's names as conditions | the type rechter is *a text* |  |
| rr:awb/beroep#bevoegde_rechtbank | derived | encoded | derived value -> a rule, the formula's names as conditions | the bevoegde rechtbank is *a text* |  |
| rr:awb/beroep#beroep_mogelijk | derived | encoded | derived judgment -> a rule concluding a sentence | the rule beroep mogelijk holds |  |
| rr:awb/beroep#awb_beroep_reden_niet_mogelijk | derived | encoded | derived value -> a rule, the formula's names as conditions | the awb beroep reden niet mogelijk is *a text* |  |
| rr:awb/beroep#beroepstermijn | derived | encoded | derived value -> a rule, the formula's names as conditions | the beroepstermijn is *a number* |  |
| rr:awb/beroep#direct_beroep | derived | encoded | derived judgment -> a rule concluding a sentence | the rule direct beroep holds |  |
| rr:awb/beroep#reden_direct_beroep | derived | encoded | derived value -> a rule, the formula's names as conditions | the reden direct beroep is *a text* |  |
| rr:awb/beroep#is_in_gebeurtenissen | input | encoded | input -> a fact the scenario states | *a gebeurtenissen_item* is in gebeurtenissen |  |
| rr:awb/beroep#gebeurtenissen_event_type | input | encoded | input -> a fact the scenario states | the gebeurtenissen event type of *a gebeurtenissen_item* is *a text* |  |
| rr:awb/beroep#is_in_gebeurtenissen_1 | derived | encoded | derived judgment -> a rule concluding a sentence | *a gebeurtenissen_item* is in gebeurtenissen 1 |  |
| rr:awb/beroep#is_in_gebeurtenissen_2 | derived | encoded | derived judgment -> a rule concluding a sentence | *a gebeurtenissen_item* is in gebeurtenissen 2 |  |
| rr:awb/beroep#is_in_gebeurtenissen_3 | derived | encoded | derived judgment -> a rule concluding a sentence | *a gebeurtenissen_item* is in gebeurtenissen 3 |  |
| input gebeurtenissen_item | input | encoded | a name no rule defines -> a fact the scenario states | the gebeurtenissen item is *a value* |  |
| article 8:1: iteratie over variabel aantal gebeurtenissen voor beroepscheck | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | FOREACH niet beschikbaar in v0.5.1 schema; het aantal zaakgebeurtenissen is dynamisch en kan niet vooraf worden uitgerold |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Beroep_mogelijk_na_afwijzende_beslissing_op_bezwaar | q_awb_beroep_reden_niet_mogelijk | pass |  |
| Beroep_mogelijk_na_afwijzende_beslissing_op_bezwaar | q_beroep_mogelijk | pass |  |
| Beroep_mogelijk_na_afwijzende_beslissing_op_bezwaar | q_beroepstermijn | pass |  |
| Geen_beroep_mogelijk_zonder_afwijzende_beslissing_op_bezwaar | q_awb_beroep_reden_niet_mogelijk | pass |  |
| Geen_beroep_mogelijk_zonder_afwijzende_beslissing_op_bezwaar | q_beroep_mogelijk | pass |  |
| Direct_beroep_bij_uitgebreide_voorbereidingsprocedure | q_beroep_mogelijk | pass |  |
| Direct_beroep_bij_uitgebreide_voorbereidingsprocedure | q_direct_beroep | pass |  |
| Direct_beroep_bij_uitgebreide_voorbereidingsprocedure | q_reden_direct_beroep | pass |  |
| Vreemdelingenzaak_loopt_via_de_rechtbank_als_categorie__niet_als_vaste_naam | q_bevoegde_rechtbank | pass |  |
| Vreemdelingenzaak_loopt_via_de_rechtbank_als_categorie__niet_als_vaste_naam | q_type_rechter | pass |  |


## Coverage of the law's feature files

The law's feature files state 10 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 10 (10 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 9 |
| taken: is absent or is unknown (an expectation of no answer, when the twin computes the output) | 1 |
