# Migration ledger: rr_awb_beroep

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/awb/beroep.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 17 |
| approximated | 1 |
| residue | 2 |
| **total** | 20 |

Fidelity: **1 of 1** source test expectation(s) reproduced (100%).

**2 further expectation(s) are pending** (waits for residue r1; waits for residue r2): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:awb/beroep#adres | input | encoded | input -> a fact the scenario states | rs_adres |  |
| rr:awb/beroep#jurisdictie_rechtbank | input | encoded | input -> a fact the scenario states | rs_jurisdictie_rechtbank |  |
| rr:awb/beroep#wet_beroepstermijn_weken | input | encoded | input -> a fact the scenario states | rs_wet_beroepstermijn_weken |  |
| rr:awb/beroep#wet_competent_court | input | encoded | input -> a fact the scenario states | rs_wet_competent_court |  |
| rr:awb/beroep#wet_decision_type | input | encoded | input -> a fact the scenario states | rs_wet_decision_type |  |
| rr:awb/beroep#wet_legal_character | input | encoded | input -> a fact the scenario states | rs_wet_legal_character |  |
| rr:awb/beroep#wet_name | input | encoded | input -> a fact the scenario states | rs_wet_name |  |
| rr:awb/beroep#wet_voorbereidingsprocedure | input | encoded | input -> a fact the scenario states | rs_wet_voorbereidingsprocedure |  |
| rr:awb/beroep#default_court | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_default_court |  |
| rr:awb/beroep#default_court_type | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_default_court_type |  |
| rr:awb/beroep#default_termijn_beroep_weken | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_default_termijn_beroep_weken |  |
| rr:awb/beroep#type_rechter | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_type_rechter |  |
| rr:awb/beroep#bevoegde_rechtbank | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_bevoegde_rechtbank |  |
| rr:awb/beroep#beroep_mogelijk | derived | residue | residue block r1 with the rule's YAML | rs_beroep_mogelijk |  |
| rr:awb/beroep#awb_beroep_reden_niet_mogelijk | derived | residue | residue block r2 with the rule's YAML | rs_awb_beroep_reden_niet_mogelijk |  |
| rr:awb/beroep#beroepstermijn | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_beroepstermijn |  |
| rr:awb/beroep#direct_beroep | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_direct_beroep |  |
| rr:awb/beroep#reden_direct_beroep | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_reden_direct_beroep |  |
| rr:awb/beroep#is_in_gebeurtenissen | input | encoded | input -> a fact the scenario states | rs_is_in_gebeurtenissen |  |
| article 8:1: iteratie over variabel aantal gebeurtenissen voor beroepscheck | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | FOREACH niet beschikbaar in v0.5.1 schema; het aantal zaakgebeurtenissen is dynamisch en kan niet vooraf worden uitgerold |

## Residue

- **rr:awb/beroep#beroep_mogelijk** (derived) — residue block r1 with the rule's YAML; in the program: rs_beroep_mogelijk. 
- **rr:awb/beroep#awb_beroep_reden_niet_mogelijk** (derived) — residue block r2 with the rule's YAML; in the program: rs_awb_beroep_reden_niet_mogelijk. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Beroep_mogelijk_na_afwijzende_beslissing_op_bezwaar | q_beroepstermijn | pass |  |


## Coverage of the law's feature files

The law's feature files state 6 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 1 (1 pass, 0 fail) and keeps 2 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 2 |
| not taken: a step the reader does not take | 3 |
| taken: is absent or is unknown (an expectation of no answer, when the twin computes the output) | 1 |
