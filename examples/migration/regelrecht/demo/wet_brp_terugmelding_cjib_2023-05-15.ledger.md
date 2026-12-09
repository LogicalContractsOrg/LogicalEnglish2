# Migration ledger: rr_wet_brp_terugmelding_cjib

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_brp/terugmelding/cjib.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 7 |
| approximated | 0 |
| residue | 0 |
| **total** | 7 |

Fidelity: 0 source test(s) translated to scenarios; not run.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_brp/terugmelding/cjib#aantal_onbestelbaar | input | encoded | input -> a fact the scenario states | rs_aantal_onbestelbaar |  |
| rr:wet_brp/terugmelding/cjib#onbestelbaar_retour | input | encoded | input -> a fact the scenario states | rs_onbestelbaar_retour |  |
| rr:wet_brp/terugmelding/cjib#obr_drempel_herhaald | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_obr_drempel_herhaald |  |
| rr:wet_brp/terugmelding/cjib#twijfel_obr_enkel | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_twijfel_obr_enkel |  |
| rr:wet_brp/terugmelding/cjib#twijfel_obr_herhaald | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_twijfel_obr_herhaald |  |
| rr:wet_brp/terugmelding/cjib#wet_brp_terugmelding_cjib_heeft_gerede_twijfel_adres | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_wet_brp_terugmelding_cjib_heeft_gerede_twijfel_adres |  |
| rr:wet_brp/terugmelding/cjib#wet_brp_terugmelding_cjib_twijfel_reden | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_wet_brp_terugmelding_cjib_twijfel_reden |  |


## Coverage of the law's feature files

The law's feature files state 0 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
