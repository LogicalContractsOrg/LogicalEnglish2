# Migration ledger: rr_archiefwet_overbrenging

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/archiefwet/overbrenging.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 10 |
| approximated | 0 |
| residue | 0 |
| **total** | 10 |

Fidelity: **6 of 6** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:archiefwet/overbrenging#aanmaakdatum | input | encoded | input -> a fact the scenario states | rs_aanmaakdatum |  |
| rr:archiefwet/overbrenging#machtiging_datum | input | encoded | input -> a fact the scenario states | rs_machtiging_datum |  |
| rr:archiefwet/overbrenging#opschortingsmachtiging | input | encoded | input -> a fact the scenario states | rs_opschortingsmachtiging |  |
| rr:archiefwet/overbrenging#veelvuldig_gebruik | input | encoded | input -> a fact the scenario states | rs_veelvuldig_gebruik |  |
| rr:archiefwet/overbrenging#voor_vernietiging | input | encoded | input -> a fact the scenario states | rs_voor_vernietiging |  |
| rr:archiefwet/overbrenging#maximale_termijn_machtiging_jaren | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_maximale_termijn_machtiging_jaren |  |
| rr:archiefwet/overbrenging#minimale_leeftijd_jaren | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_minimale_leeftijd_jaren |  |
| rr:archiefwet/overbrenging#uiterste_leeftijd_jaren | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_uiterste_leeftijd_jaren |  |
| rr:archiefwet/overbrenging#moet_overgebracht_worden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_moet_overgebracht_worden |  |
| rr:archiefwet/overbrenging#uiterste_overbrengdatum | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_uiterste_overbrengdatum |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Document_van_19_jaar_oud_hoeft_nog_niet_overgebracht_te_worden | q_moet_overgebracht_worden | pass |  |
| Document_voor_vernietiging_wordt_niet_overgebracht | q_moet_overgebracht_worden | pass |  |
| Overbrenging_kan_opgeschort_worden_bij_veelvuldig_gebruik_met_machtiging_binnen_de_termijn | q_moet_overgebracht_worden | pass |  |
| Overbrenging_kan_niet_opgeschort_worden_zonder_machtiging | q_moet_overgebracht_worden | pass |  |
| Overbrenging_kan_niet_opgeschort_worden_als_de_machtiging_ouder_is_dan_tien_jaar | q_moet_overgebracht_worden | pass |  |
| Overbrenging_kan_niet_opgeschort_worden_als_de_machtiging_geen_verleningsdatum_heeft | q_moet_overgebracht_worden | pass |  |


## Coverage of the law's feature files

The law's feature files state 24 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 6 (6 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 6 |
| not taken: a When on another law | 7 |
| not taken: a step the reader does not take | 11 |
