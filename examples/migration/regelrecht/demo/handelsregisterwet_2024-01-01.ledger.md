# Migration ledger: rr_handelsregisterwet

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/handelsregisterwet.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 11 |
| approximated | 0 |
| residue | 1 |
| **total** | 12 |

Fidelity: 0 source test(s) translated to scenarios; not run.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:handelsregisterwet#is_actieve_ondernemer | derived | encoded | derived judgment -> a rule concluding a sentence | the case is actieve ondernemer |  |
| rr:handelsregisterwet#kvk_nummers_actieve_inschrijvingen | derived | residue | residue block r1 with the rule's YAML | the kvk nummers actieve inschrijvingen is *a number* |  |
| rr:handelsregisterwet#is_in_inschrijvingen | input | encoded | input -> a fact the scenario states | *an inschrijvingen_item* is in inschrijvingen |  |
| rr:handelsregisterwet#inschrijvingen_rechtsvorm | input | encoded | input -> a fact the scenario states | the inschrijvingen rechtsvorm of *an inschrijvingen_item* is *a text* |  |
| rr:handelsregisterwet#inschrijvingen_status | input | encoded | input -> a fact the scenario states | the inschrijvingen status of *an inschrijvingen_item* is *a text* |  |
| rr:handelsregisterwet#is_in_inschrijvingen_4 | derived | encoded | derived judgment -> a rule concluding a sentence | *an inschrijvingen_item* is in inschrijvingen 4 |  |
| rr:handelsregisterwet#is_in_posities | input | encoded | input -> a fact the scenario states | *a posities_item* is in posities |  |
| rr:handelsregisterwet#posities_functie | input | encoded | input -> a fact the scenario states | the posities functie of *a posities_item* is *a text* |  |
| rr:handelsregisterwet#posities_status | input | encoded | input -> a fact the scenario states | the posities status of *a posities_item* is *a text* |  |
| rr:handelsregisterwet#is_in_posities_5 | derived | encoded | derived judgment -> a rule concluding a sentence | *a posities_item* is in posities 5 |  |
| input inschrijvingen_item | input | encoded | a name no rule defines -> a fact the scenario states | the inschrijvingen item is *a value* |  |
| input posities_item | input | encoded | a name no rule defines -> a fact the scenario states | the posities item is *a value* |  |

## Residue

- **rr:handelsregisterwet#kvk_nummers_actieve_inschrijvingen** (derived) — residue block r1 with the rule's YAML; in the program: the kvk nummers actieve inschrijvingen is *a number*. 


## Coverage of the law's feature files

The law's feature files state 0 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
