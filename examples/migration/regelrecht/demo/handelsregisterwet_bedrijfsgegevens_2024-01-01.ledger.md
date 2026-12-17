# Migration ledger: rr_handelsregisterwet_bedrijfsgegevens

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/handelsregisterwet/bedrijfsgegevens.yaml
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

Fidelity: 0 source test(s) translated to scenarios; not run.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:handelsregisterwet/bedrijfsgegevens#organisatie_gegevens_aantal_werknemers | input | encoded | input -> a fact the scenario states | the organisatie gegevens aantal werknemers is *a number* |  |
| rr:handelsregisterwet/bedrijfsgegevens#organisatie_gegevens_datum_aanvang | input | encoded | input -> a fact the scenario states | the organisatie gegevens datum aanvang is *a date* |  |
| rr:handelsregisterwet/bedrijfsgegevens#organisatie_gegevens_rechtsvorm | input | encoded | input -> a fact the scenario states | the organisatie gegevens rechtsvorm is *a text* |  |
| rr:handelsregisterwet/bedrijfsgegevens#organisatie_gegevens_status | input | encoded | input -> a fact the scenario states | the organisatie gegevens status is *a text* |  |
| rr:handelsregisterwet/bedrijfsgegevens#organisatie_gegevens_vestigingsadres | input | encoded | input -> a fact the scenario states | the organisatie gegevens vestigingsadres is *a text* |  |
| rr:handelsregisterwet/bedrijfsgegevens#handelsregisterwet_bedrijfsgegevens_aantal_werknemers | derived | encoded | derived value -> a rule, the formula's names as conditions | the handelsregisterwet bedrijfsgegevens aantal werknemers is *a number* |  |
| rr:handelsregisterwet/bedrijfsgegevens#handelsregisterwet_bedrijfsgegevens_status | derived | encoded | derived value -> a rule, the formula's names as conditions | the handelsregisterwet bedrijfsgegevens status is *a text* |  |
| rr:handelsregisterwet/bedrijfsgegevens#rechtsvorm | derived | encoded | derived value -> a rule, the formula's names as conditions | the rechtsvorm is *a text* |  |
| rr:handelsregisterwet/bedrijfsgegevens#datum_aanvang | derived | encoded | derived value -> a rule, the formula's names as conditions | the datum aanvang is *a date* |  |
| rr:handelsregisterwet/bedrijfsgegevens#vestigingsadres | derived | encoded | derived value -> a rule, the formula's names as conditions | the vestigingsadres is *a text* |  |


## Coverage of the law's feature files

The law's feature files state 0 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
