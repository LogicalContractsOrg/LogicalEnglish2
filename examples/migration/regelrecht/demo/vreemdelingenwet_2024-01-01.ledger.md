# Migration ledger: rr_vreemdelingenwet

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/vreemdelingenwet.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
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
| rr:vreemdelingenwet#eu_inschrijving_type | input | encoded | input -> a fact the scenario states | rs_eu_inschrijving_type |  |
| rr:vreemdelingenwet#vergunning_gegevens_einddatum | input | encoded | input -> a fact the scenario states | rs_vergunning_gegevens_einddatum |  |
| rr:vreemdelingenwet#vergunning_gegevens_ingangsdatum | input | encoded | input -> a fact the scenario states | rs_vergunning_gegevens_ingangsdatum |  |
| rr:vreemdelingenwet#vergunning_gegevens_status | input | encoded | input -> a fact the scenario states | rs_vergunning_gegevens_status |  |
| rr:vreemdelingenwet#vergunning_gegevens_type | input | encoded | input -> a fact the scenario states | rs_vergunning_gegevens_type |  |
| rr:vreemdelingenwet#verblijfsvergunning_type | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verblijfsvergunning_type |  |


## Coverage of the law's feature files

The law's feature files state 0 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
