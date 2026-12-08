# Migration ledger: rr_handelsregisterwet

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/handelsregisterwet.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-08
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 0 |
| approximated | 0 |
| residue | 2 |
| **total** | 2 |

Fidelity: 0 source test(s) translated to scenarios; not run.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:handelsregisterwet#is_actieve_ondernemer | derived | residue | residue block r1 with the rule's YAML | rs_is_actieve_ondernemer |  |
| rr:handelsregisterwet#kvk_nummers_actieve_inschrijvingen | derived | residue | residue block r2 with the rule's YAML | rs_kvk_nummers_actieve_inschrijvingen |  |

## Residue

- **rr:handelsregisterwet#is_actieve_ondernemer** (derived) — residue block r1 with the rule's YAML; in the program: rs_is_actieve_ondernemer. 
- **rr:handelsregisterwet#kvk_nummers_actieve_inschrijvingen** (derived) — residue block r2 with the rule's YAML; in the program: rs_kvk_nummers_actieve_inschrijvingen. 

