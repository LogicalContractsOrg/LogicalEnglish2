# Migration ledger: rr_algemene_ouderdomswet_gegevens

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/algemene_ouderdomswet_gegevens.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-08
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 15 |
| approximated | 0 |
| residue | 0 |
| **total** | 15 |

Fidelity: **3 of 3** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:algemene_ouderdomswet_gegevens#pensioengegevens_pensioenleeftijd | input | encoded | input -> a fact the scenario states | rs_pensioengegevens_pensioenleeftijd |  |
| rr:algemene_ouderdomswet_gegevens#pensioenleeftijd_2013 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2013 |  |
| rr:algemene_ouderdomswet_gegevens#pensioenleeftijd_2014 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2014 |  |
| rr:algemene_ouderdomswet_gegevens#pensioenleeftijd_2015 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2015 |  |
| rr:algemene_ouderdomswet_gegevens#pensioenleeftijd_2016 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2016 |  |
| rr:algemene_ouderdomswet_gegevens#pensioenleeftijd_2017 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2017 |  |
| rr:algemene_ouderdomswet_gegevens#pensioenleeftijd_2018 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2018 |  |
| rr:algemene_ouderdomswet_gegevens#pensioenleeftijd_2019 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2019 |  |
| rr:algemene_ouderdomswet_gegevens#pensioenleeftijd_2020 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2020 |  |
| rr:algemene_ouderdomswet_gegevens#pensioenleeftijd_2021 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2021 |  |
| rr:algemene_ouderdomswet_gegevens#pensioenleeftijd_2022 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2022 |  |
| rr:algemene_ouderdomswet_gegevens#pensioenleeftijd_2023 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2023 |  |
| rr:algemene_ouderdomswet_gegevens#pensioenleeftijd_2024 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2024 |  |
| rr:algemene_ouderdomswet_gegevens#pensioenleeftijd_voor_2013 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_voor_2013 |  |
| rr:algemene_ouderdomswet_gegevens#algemene_ouderdomswet_gegevens_pensioenleeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_algemene_ouderdomswet_gegevens_pensioenleeftijd |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Pensioengerechtigde_leeftijd_in_2020_volgt_uit_de_tabel_van_lid_1_onder_h_i | q_algemene_ouderdomswet_gegevens_pensioenleeftijd | pass |  |
| Pensioengerechtigde_leeftijd_in_2024_volgt_uit_de_tabel_van_lid_1_onder_m | q_algemene_ouderdomswet_gegevens_pensioenleeftijd | pass |  |
| Pensioengerechtigde_leeftijd_in_2025_volgt_uit_het_register__lid_1_onder_n__untranslatable_ | q_algemene_ouderdomswet_gegevens_pensioenleeftijd | pass |  |

