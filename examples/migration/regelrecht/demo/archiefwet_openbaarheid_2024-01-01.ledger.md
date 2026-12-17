# Migration ledger: rr_archiefwet_openbaarheid

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/archiefwet/openbaarheid.yaml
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

Fidelity: **10 of 10** source test expectation(s) reproduced (100%).

**1 further expectation(s) are pending** (RegelRecht's engine gives no answer here (absent or unknown) and the twin gives one: a difference not yet fixed): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:archiefwet/openbaarheid#aanmaakdatum | input | encoded | input -> a fact the scenario states | the aanmaakdatum is *a date* |  |
| rr:archiefwet/openbaarheid#beperking_termijn_jaren | input | encoded | input -> a fact the scenario states | the beperking termijn jaren is *a number* |  |
| rr:archiefwet/openbaarheid#beperking_type | input | encoded | input -> a fact the scenario states | the beperking type is *a text* |  |
| rr:archiefwet/openbaarheid#minister_of_gs_besluit_anders | input | encoded | input -> a fact the scenario states | the minister of gs besluit anders is *a text* |  |
| rr:archiefwet/openbaarheid#ministerraad_besluit_staatsbelang | input | encoded | input -> a fact the scenario states | the ministerraad besluit staatsbelang is *a text* |  |
| rr:archiefwet/openbaarheid#overbrengdatum | input | encoded | input -> a fact the scenario states | the overbrengdatum is *a date* |  |
| rr:archiefwet/openbaarheid#beperking_onevenredige_gevolgen | derived | encoded | derived value -> a rule, the formula's names as conditions | the beperking onevenredige gevolgen is *a text* |  |
| rr:archiefwet/openbaarheid#beperking_privacy | derived | encoded | derived value -> a rule, the formula's names as conditions | the beperking privacy is *a text* |  |
| rr:archiefwet/openbaarheid#beperking_staatsbelang | derived | encoded | derived value -> a rule, the formula's names as conditions | the beperking staatsbelang is *a text* |  |
| rr:archiefwet/openbaarheid#maximale_beperking_jaren | derived | encoded | derived value -> a rule, the formula's names as conditions | the maximale beperking jaren is *a number* |  |
| rr:archiefwet/openbaarheid#is_openbaar | derived | encoded | derived judgment -> a rule concluding a sentence | the case is openbaar |  |
| rr:archiefwet/openbaarheid#beperking_reden | derived | encoded | derived value -> a rule, the formula's names as conditions | the beperking reden is *a text* |  |
| rr:archiefwet/openbaarheid#openbaar_vanaf_datum | derived | encoded | derived value -> a rule, the formula's names as conditions | the openbaar vanaf datum is *a date* |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Overgebracht_document_zonder_beperking_is_openbaar | q_is_openbaar | pass |  |
| Document_met_privacybeperking_is_niet_openbaar_binnen_de_termijn | q_beperking_reden | pass |  |
| Document_met_privacybeperking_is_niet_openbaar_binnen_de_termijn | q_is_openbaar | pass |  |
| Document_met_privacybeperking_is_niet_openbaar_binnen_de_termijn | q_openbaar_vanaf_datum | pass |  |
| Document_met_privacybeperking_wordt_openbaar_na_75_jaar | q_is_openbaar | pass |  |
| Document_met_staatsbelang_beperking_en_ministerraadsbesluit_blijft_beperkt_na_75_jaar | q_beperking_reden | pass |  |
| Document_met_staatsbelang_beperking_en_ministerraadsbesluit_blijft_beperkt_na_75_jaar | q_is_openbaar | pass |  |
| Document_met_staatsbelang_beperking_zonder_ministerraadsbesluit_wordt_openbaar_na_75_jaar | q_is_openbaar | pass |  |
| Document_met_privacybeperking_blijft_beperkt_na_75_jaar_bij_ministerbesluit | q_is_openbaar | pass |  |
| Document_met_korte_beperking_wordt_openbaar_na_termijn | q_is_openbaar | pass |  |


## Coverage of the law's feature files

The law's feature files state 35 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 10 (10 pass, 0 fail) and keeps 1 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 10 |
| not taken: a When on a law the twin does not include | 24 |
| taken: is absent or is unknown (an expectation of no answer, when the twin computes the output) | 1 |
