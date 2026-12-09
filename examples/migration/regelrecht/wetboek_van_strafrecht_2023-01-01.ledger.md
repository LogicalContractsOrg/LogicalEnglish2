# Migration ledger: rr_wetboek_van_strafrecht

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wetboek_van_strafrecht.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 1 |
| approximated | 0 |
| residue | 1 |
| **total** | 2 |

Fidelity: 0 source test(s) translated to scenarios; not run.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wetboek_van_strafrecht#heeft_stemrecht_uitsluiting | derived | residue | residue block r1 with the rule's YAML | rs_heeft_stemrecht_uitsluiting |  |
| rr:wetboek_van_strafrecht#is_in_stemrecht_uitsluitingen | input | encoded | input -> a fact the scenario states | rs_is_in_stemrecht_uitsluitingen |  |

## Residue

- **rr:wetboek_van_strafrecht#heeft_stemrecht_uitsluiting** (derived) — residue block r1 with the rule's YAML; in the program: rs_heeft_stemrecht_uitsluiting. 

