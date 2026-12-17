# Migration ledger: rr_algemene_kinderbijslagwet

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/algemene_kinderbijslagwet.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 6 |
| approximated | 0 |
| residue | 1 |
| **total** | 7 |

Fidelity: 0 source test(s) translated to scenarios; not run.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:algemene_kinderbijslagwet#kinderen_data | input | encoded | input -> a fact the scenario states | the kinderen data is *a text* |  |
| rr:algemene_kinderbijslagwet#kinderen_data_aantal_kinderen | input | encoded | input -> a fact the scenario states | the kinderen data aantal kinderen is *a number* |  |
| rr:algemene_kinderbijslagwet#kinderen_data_kinderen_leeftijden | input | encoded | input -> a fact the scenario states | the kinderen data kinderen leeftijden is *a text* |  |
| rr:algemene_kinderbijslagwet#kinderen_data_ontvangt_kinderbijslag | input | encoded | input -> a fact the scenario states | the kinderen data ontvangt kinderbijslag is *a text* |  |
| rr:algemene_kinderbijslagwet#ontvangt_kinderbijslag | derived | encoded | derived judgment -> a rule concluding a sentence | the rule ontvangt kinderbijslag holds |  |
| rr:algemene_kinderbijslagwet#aantal_kinderen | derived | encoded | derived value -> a rule, the formula's names as conditions | the aantal kinderen is *a number* |  |
| rr:algemene_kinderbijslagwet#kinderen_leeftijden | derived | residue | residue block r1 with the rule's YAML | the kinderen leeftijden is *a number* |  |

## Residue

- **rr:algemene_kinderbijslagwet#kinderen_leeftijden** (derived) — residue block r1 with the rule's YAML; in the program: the kinderen leeftijden is *a number*. 


## Coverage of the law's feature files

The law's feature files state 0 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
