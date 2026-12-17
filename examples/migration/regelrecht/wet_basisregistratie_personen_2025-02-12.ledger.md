# Migration ledger: rr_wet_basisregistratie_personen

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_basisregistratie_personen.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 6 |
| approximated | 0 |
| residue | 0 |
| **total** | 6 |

Fidelity: 0 source test(s) translated to scenarios; not run.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_basisregistratie_personen#geboortedatum | input | encoded | input -> a fact the scenario states | the geboortedatum is *a text* |  |
| rr:wet_basisregistratie_personen#partnerschap_type | input | encoded | input -> a fact the scenario states | the partnerschap type is *a text* |  |
| rr:wet_basisregistratie_personen#peildatum | input | encoded | input -> a fact the scenario states | the peildatum is *a date* |  |
| rr:wet_basisregistratie_personen#wet_basisregistratie_personen_leeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet basisregistratie personen leeftijd is *a number* |  |
| rr:wet_basisregistratie_personen#wet_basisregistratie_personen_heeft_partner | derived | encoded | derived judgment -> a rule concluding a sentence | the rule wet basisregistratie personen heeft partner holds |  |
| rr:wet_basisregistratie_personen#wet_basisregistratie_personen_wet_naam | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet basisregistratie personen wet naam is *a text* |  |


## Coverage of the law's feature files

The law's feature files state 0 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
