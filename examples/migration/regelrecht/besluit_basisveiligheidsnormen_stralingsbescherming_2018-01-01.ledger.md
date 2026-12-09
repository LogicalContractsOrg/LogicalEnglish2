# Migration ledger: rr_besluit_basisveiligheidsnormen_stralingsbescherming

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/besluit_basisveiligheidsnormen_stralingsbescherming.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 8 |
| approximated | 1 |
| residue | 2 |
| **total** | 11 |

Fidelity: **0 of 0** source test expectation(s) reproduced (0%).

**10 further expectation(s) are pending** (it reads residue (dosislimiet_overschreden), which the translation does not write; waits for residue r2): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:besluit_basisveiligheidsnormen_stralingsbescherming#dosis_buiten_locatie | input | encoded | input -> a fact the scenario states | rs_dosis_buiten_locatie |  |
| rr:besluit_basisveiligheidsnormen_stralingsbescherming#verwachte_dosis_huid | input | encoded | input -> a fact the scenario states | rs_verwachte_dosis_huid |  |
| rr:besluit_basisveiligheidsnormen_stralingsbescherming#verwachte_dosis_jaar | input | encoded | input -> a fact the scenario states | rs_verwachte_dosis_jaar |  |
| rr:besluit_basisveiligheidsnormen_stralingsbescherming#dosis_limiet_bevolking_algemeen | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_dosis_limiet_bevolking_algemeen |  |
| rr:besluit_basisveiligheidsnormen_stralingsbescherming#dosis_limiet_bevolking_buiten_locatie | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_dosis_limiet_bevolking_buiten_locatie |  |
| rr:besluit_basisveiligheidsnormen_stralingsbescherming#dosis_limiet_huid | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_dosis_limiet_huid |  |
| rr:besluit_basisveiligheidsnormen_stralingsbescherming#besluit_basisveiligheidsnormen_stralingsbescherming_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_besluit_basisveiligheidsnormen_stralingsbescherming_voldoet_aan_voorwaarden |  |
| rr:besluit_basisveiligheidsnormen_stralingsbescherming#verwachte_dosis_bevolking | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verwachte_dosis_bevolking |  |
| rr:besluit_basisveiligheidsnormen_stralingsbescherming#overschreden_limieten | derived | residue | residue block r1 with the rule's YAML | rs_overschreden_limieten |  |
| rr:besluit_basisveiligheidsnormen_stralingsbescherming#dosislimiet_overschreden | derived | residue | residue block r2 with the rule's YAML | rs_dosislimiet_overschreden |  |
| rr:besluit_basisveiligheidsnormen_stralingsbescherming#vergunning_toegestaan_straling | derived | approximated | derived judgment -> a rule concluding a sentence | rs_vergunning_toegestaan_straling | it reads residue (dosislimiet_overschreden), which the translation does not write |

## Residue

- **rr:besluit_basisveiligheidsnormen_stralingsbescherming#overschreden_limieten** (derived) — residue block r1 with the rule's YAML; in the program: rs_overschreden_limieten. 
- **rr:besluit_basisveiligheidsnormen_stralingsbescherming#dosislimiet_overschreden** (derived) — residue block r2 with the rule's YAML; in the program: rs_dosislimiet_overschreden. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|


## Coverage of the law's feature files

The law's feature files state 18 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 10 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 10 |
| not taken: a step the reader does not take | 8 |
