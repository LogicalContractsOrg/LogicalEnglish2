# Migration ledger: rr_wet_werk_en_inkomen_naar_arbeidsvermogen

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_werk_en_inkomen_naar_arbeidsvermogen.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-08
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 2 |
| approximated | 0 |
| residue | 0 |
| **total** | 2 |

Fidelity: 0 source test(s) translated to scenarios; not run.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_werk_en_inkomen_naar_arbeidsvermogen#wia_uitkering_status_status | input | encoded | input -> a fact the scenario states | rs_wia_uitkering_status_status |  |
| rr:wet_werk_en_inkomen_naar_arbeidsvermogen#heeft_wia_uitkering | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_heeft_wia_uitkering |  |

