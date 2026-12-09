# Migration ledger: rr_handelsregisterwet_jaarrekening

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/handelsregisterwet/jaarrekening.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 11 |
| approximated | 0 |
| residue | 0 |
| **total** | 11 |

Fidelity: **2 of 2** source test expectation(s) reproduced (100%).

**1 further expectation(s) are pending** (RegelRecht's engine gives no answer here (absent or unknown) and the twin gives one: a difference not yet fixed): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:handelsregisterwet/jaarrekening#afm_toezending_gedaan | input | encoded | input -> a fact the scenario states | rs_afm_toezending_gedaan |  |
| rr:handelsregisterwet/jaarrekening#laatste_boekjaar_einde | input | encoded | input -> a fact the scenario states | rs_laatste_boekjaar_einde |  |
| rr:handelsregisterwet/jaarrekening#ontheffing_verleend | input | encoded | input -> a fact the scenario states | rs_ontheffing_verleend |  |
| rr:handelsregisterwet/jaarrekening#rechtsvorm | input | encoded | input -> a fact the scenario states | rs_rechtsvorm |  |
| rr:handelsregisterwet/jaarrekening#deponerings_termijn_maanden | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_deponerings_termijn_maanden |  |
| rr:handelsregisterwet/jaarrekening#handelsregisterwet_jaarrekening_rapportage_methode | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_handelsregisterwet_jaarrekening_rapportage_methode |  |
| rr:handelsregisterwet/jaarrekening#handelsregisterwet_jaarrekening_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_handelsregisterwet_jaarrekening_voldoet_aan_voorwaarden |  |
| rr:handelsregisterwet/jaarrekening#heeft_deponeringsplicht | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_heeft_deponeringsplicht |  |
| rr:handelsregisterwet/jaarrekening#handelsregisterwet_jaarrekening_rapportage_methode | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_handelsregisterwet_jaarrekening_rapportage_methode |  |
| rr:handelsregisterwet/jaarrekening#handelsregisterwet_jaarrekening_volgende_deadline | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_handelsregisterwet_jaarrekening_volgende_deadline |  |
| rr:handelsregisterwet/jaarrekening#reden_vrijstelling | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_reden_vrijstelling |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Eenmanszaak_heeft_geen_deponeringsplicht | q_handelsregisterwet_jaarrekening_voldoet_aan_voorwaarden | pass |  |
| Eenmanszaak_heeft_geen_deponeringsplicht | q_heeft_deponeringsplicht | pass |  |


## Coverage of the law's feature files

The law's feature files state 5 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 2 (2 pass, 0 fail) and keeps 1 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 2 |
| not taken: a step the reader does not take | 2 |
| taken: is absent or is unknown (an expectation of no answer, when the twin computes the output) | 1 |
