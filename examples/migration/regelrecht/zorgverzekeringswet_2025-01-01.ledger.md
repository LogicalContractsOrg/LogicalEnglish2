# Migration ledger: rr_zorgverzekeringswet

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/zorgverzekeringswet.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 4 |
| approximated | 0 |
| residue | 0 |
| **total** | 4 |

Fidelity: 0 source test(s) translated to scenarios; not run.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:zorgverzekeringswet#polis_status | input | encoded | input -> a fact the scenario states | the polis status is *a text* |  |
| rr:zorgverzekeringswet#verdragsinschrijving | input | encoded | input -> a fact the scenario states | the rule verdragsinschrijving holds |  |
| rr:zorgverzekeringswet#is_verzekerd | derived | encoded | derived judgment -> a rule concluding a sentence | the case is verzekerd |  |
| rr:zorgverzekeringswet#zorgverzekeringswet_wet_naam | derived | encoded | derived value -> a rule, the formula's names as conditions | the zorgverzekeringswet wet naam is *a text* |  |


## Coverage of the law's feature files

The law's feature files state 0 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
