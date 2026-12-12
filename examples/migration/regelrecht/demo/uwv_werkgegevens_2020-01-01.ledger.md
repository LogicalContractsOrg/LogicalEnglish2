# Migration ledger: rr_uwv_werkgegevens

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/uwv_werkgegevens.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-12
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
| rr:uwv_werkgegevens#werkgegevens_arbeidsverleden_jaren | input | encoded | input -> a fact the scenario states | the werkgegevens arbeidsverleden jaren is *a number* |  |
| rr:uwv_werkgegevens#werkgegevens_gemiddeld_uren_per_week | input | encoded | input -> a fact the scenario states | the werkgegevens gemiddeld uren per week is *a number* |  |
| rr:uwv_werkgegevens#werkgegevens_gewerkte_weken_36 | input | encoded | input -> a fact the scenario states | the werkgegevens gewerkte weken 36 is *a number* |  |
| rr:uwv_werkgegevens#werkgegevens_huidige_uren_per_week | input | encoded | input -> a fact the scenario states | the werkgegevens huidige uren per week is *a number* |  |
| rr:uwv_werkgegevens#werkgegevens_jaarloon | input | encoded | input -> a fact the scenario states | the werkgegevens jaarloon is *a number* |  |
| rr:uwv_werkgegevens#gemiddeld_uren_per_week | derived | encoded | derived value -> a rule, the formula's names as conditions | the gemiddeld uren per week is *a number* |  |
| rr:uwv_werkgegevens#huidige_uren_per_week | derived | encoded | derived value -> a rule, the formula's names as conditions | the huidige uren per week is *a number* |  |
| rr:uwv_werkgegevens#gewerkte_weken_36 | derived | encoded | derived value -> a rule, the formula's names as conditions | the gewerkte weken 36 is *a number* |  |
| rr:uwv_werkgegevens#arbeidsverleden_jaren | derived | encoded | derived value -> a rule, the formula's names as conditions | the arbeidsverleden jaren is *a number* |  |
| rr:uwv_werkgegevens#jaarloon | derived | encoded | derived value -> a rule, the formula's names as conditions | the jaarloon is *a number* |  |


## Coverage of the law's feature files

The law's feature files state 0 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
