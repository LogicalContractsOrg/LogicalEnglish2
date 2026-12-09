# Migration ledger: rr_archiefwet_openbaarheid

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/archiefwet/openbaarheid.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 13 |
| approximated | 0 |
| residue | 0 |
| **total** | 13 |

Fidelity: **4 of 4** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:archiefwet/openbaarheid#aanmaakdatum | input | encoded | input -> a fact the scenario states | rs_aanmaakdatum |  |
| rr:archiefwet/openbaarheid#beperking_termijn_jaren | input | encoded | input -> a fact the scenario states | rs_beperking_termijn_jaren |  |
| rr:archiefwet/openbaarheid#beperking_type | input | encoded | input -> a fact the scenario states | rs_beperking_type |  |
| rr:archiefwet/openbaarheid#minister_of_gs_besluit_anders | input | encoded | input -> a fact the scenario states | rs_minister_of_gs_besluit_anders |  |
| rr:archiefwet/openbaarheid#ministerraad_besluit_staatsbelang | input | encoded | input -> a fact the scenario states | rs_ministerraad_besluit_staatsbelang |  |
| rr:archiefwet/openbaarheid#overbrengdatum | input | encoded | input -> a fact the scenario states | rs_overbrengdatum |  |
| rr:archiefwet/openbaarheid#beperking_onevenredige_gevolgen | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_beperking_onevenredige_gevolgen |  |
| rr:archiefwet/openbaarheid#beperking_privacy | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_beperking_privacy |  |
| rr:archiefwet/openbaarheid#beperking_staatsbelang | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_beperking_staatsbelang |  |
| rr:archiefwet/openbaarheid#maximale_beperking_jaren | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_maximale_beperking_jaren |  |
| rr:archiefwet/openbaarheid#is_openbaar | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_is_openbaar |  |
| rr:archiefwet/openbaarheid#beperking_reden | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_beperking_reden |  |
| rr:archiefwet/openbaarheid#openbaar_vanaf_datum | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_openbaar_vanaf_datum |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Overgebracht_document_zonder_beperking_is_openbaar | q_is_openbaar | pass |  |
| Document_met_privacybeperking_wordt_openbaar_na_75_jaar | q_is_openbaar | pass |  |
| Document_met_staatsbelang_beperking_zonder_ministerraadsbesluit_wordt_openbaar_na_75_jaar | q_is_openbaar | pass |  |
| Document_met_korte_beperking_wordt_openbaar_na_termijn | q_is_openbaar | pass |  |


## Coverage of the law's feature files

The law's feature files state 24 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 4 (4 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 4 |
| not taken: a When on another law | 9 |
| not taken: a step the reader does not take | 11 |
