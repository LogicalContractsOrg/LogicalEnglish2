# Migration ledger: rr_archiefwet_overbrenging

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/archiefwet/overbrenging.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 10 |
| approximated | 0 |
| residue | 0 |
| **total** | 10 |

Fidelity: **8 of 8** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:archiefwet/overbrenging#aanmaakdatum | input | encoded | input -> a fact the scenario states | the aanmaakdatum is *a date* |  |
| rr:archiefwet/overbrenging#machtiging_datum | input | encoded | input -> a fact the scenario states | the machtiging datum is *a date* |  |
| rr:archiefwet/overbrenging#opschortingsmachtiging | input | encoded | input -> a fact the scenario states | the opschortingsmachtiging is *a text* |  |
| rr:archiefwet/overbrenging#veelvuldig_gebruik | input | encoded | input -> a fact the scenario states | the veelvuldig gebruik is *a text* |  |
| rr:archiefwet/overbrenging#voor_vernietiging | input | encoded | input -> a fact the scenario states | the voor vernietiging is *a text* |  |
| rr:archiefwet/overbrenging#maximale_termijn_machtiging_jaren | derived | encoded | derived value -> a rule, the formula's names as conditions | the maximale termijn machtiging jaren is *a number* |  |
| rr:archiefwet/overbrenging#minimale_leeftijd_jaren | derived | encoded | derived value -> a rule, the formula's names as conditions | the minimale leeftijd jaren is *a number* |  |
| rr:archiefwet/overbrenging#uiterste_leeftijd_jaren | derived | encoded | derived value -> a rule, the formula's names as conditions | the uiterste leeftijd jaren is *a number* |  |
| rr:archiefwet/overbrenging#moet_overgebracht_worden | derived | encoded | derived judgment -> a rule concluding a sentence | the rule moet overgebracht worden holds |  |
| rr:archiefwet/overbrenging#uiterste_overbrengdatum | derived | encoded | derived value -> a rule, the formula's names as conditions | the uiterste overbrengdatum is *a date* |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Document_van_21_jaar_oud_moet_overgebracht_worden | q_moet_overgebracht_worden | pass |  |
| Document_van_21_jaar_oud_moet_overgebracht_worden | q_uiterste_overbrengdatum | pass |  |
| Document_van_19_jaar_oud_hoeft_nog_niet_overgebracht_te_worden | q_moet_overgebracht_worden | pass |  |
| Document_voor_vernietiging_wordt_niet_overgebracht | q_moet_overgebracht_worden | pass |  |
| Overbrenging_kan_opgeschort_worden_bij_veelvuldig_gebruik_met_machtiging_binnen_de_termijn | q_moet_overgebracht_worden | pass |  |
| Overbrenging_kan_niet_opgeschort_worden_zonder_machtiging | q_moet_overgebracht_worden | pass |  |
| Overbrenging_kan_niet_opgeschort_worden_als_de_machtiging_ouder_is_dan_tien_jaar | q_moet_overgebracht_worden | pass |  |
| Overbrenging_kan_niet_opgeschort_worden_als_de_machtiging_geen_verleningsdatum_heeft | q_moet_overgebracht_worden | pass |  |


## Coverage of the law's feature files

The law's feature files state 35 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 8 (8 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 8 |
| not taken: a When on a law the twin does not include | 27 |
