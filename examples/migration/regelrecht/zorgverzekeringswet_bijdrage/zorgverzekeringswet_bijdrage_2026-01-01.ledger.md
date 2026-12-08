# Migration ledger: rr_zorgverzekeringswet_bijdrage

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/zorgverzekeringswet/bijdrage.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-08
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 40 |
| approximated | 0 |
| residue | 0 |
| **total** | 40 |

Fidelity: **1 of 1** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:zorgverzekeringswet/bijdrage#eigen_woning | input | encoded | input -> a fact the scenario states | rs_eigen_woning |  |
| rr:zorgverzekeringswet/bijdrage#geboortedatum | input | encoded | input -> a fact the scenario states | rs_geboortedatum |  |
| rr:zorgverzekeringswet/bijdrage#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | rs_loon_uit_dienstbetrekking |  |
| rr:zorgverzekeringswet/bijdrage#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | rs_resultaat_overige_werkzaamheden |  |
| rr:zorgverzekeringswet/bijdrage#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | rs_uitkeringen_en_pensioenen |  |
| rr:zorgverzekeringswet/bijdrage#verwachting_65 | input | encoded | input -> a fact the scenario states | rs_verwachting_65 |  |
| rr:zorgverzekeringswet/bijdrage#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | rs_winst_uit_onderneming |  |
| rr:zorgverzekeringswet/bijdrage#maximum_bijdrage_inkomen | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_maximum_bijdrage_inkomen |  |
| rr:zorgverzekeringswet/bijdrage#percentage_hoog | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_percentage_hoog |  |
| rr:zorgverzekeringswet/bijdrage#percentage_laag | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_percentage_laag |  |
| rr:zorgverzekeringswet/bijdrage#basis_pensioenleeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_basis_pensioenleeftijd |  |
| rr:zorgverzekeringswet/bijdrage#levensverwachting_constante | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_levensverwachting_constante |  |
| rr:zorgverzekeringswet/bijdrage#pensioenleeftijd_constante | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_constante |  |
| rr:zorgverzekeringswet/bijdrage#pensioenleeftijd_voorafgaand_jaar | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_voorafgaand_jaar |  |
| rr:zorgverzekeringswet/bijdrage#verhoging_2013 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verhoging_2013 |  |
| rr:zorgverzekeringswet/bijdrage#verhoging_2014 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verhoging_2014 |  |
| rr:zorgverzekeringswet/bijdrage#verhoging_2015 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verhoging_2015 |  |
| rr:zorgverzekeringswet/bijdrage#verhoging_2016 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verhoging_2016 |  |
| rr:zorgverzekeringswet/bijdrage#verhoging_2017 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verhoging_2017 |  |
| rr:zorgverzekeringswet/bijdrage#verhoging_2018 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verhoging_2018 |  |
| rr:zorgverzekeringswet/bijdrage#verhoging_2019 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verhoging_2019 |  |
| rr:zorgverzekeringswet/bijdrage#verhoging_2020 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verhoging_2020 |  |
| rr:zorgverzekeringswet/bijdrage#verhoging_2021 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verhoging_2021 |  |
| rr:zorgverzekeringswet/bijdrage#verhoging_2022 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verhoging_2022 |  |
| rr:zorgverzekeringswet/bijdrage#verhoging_2023 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verhoging_2023 |  |
| rr:zorgverzekeringswet/bijdrage#verhoging_2024 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verhoging_2024 |  |
| rr:zorgverzekeringswet/bijdrage#verhoging_2025 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verhoging_2025 |  |
| rr:zorgverzekeringswet/bijdrage#verhoging_bij_overschrijding | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verhoging_bij_overschrijding |  |
| rr:zorgverzekeringswet/bijdrage#verhogingsdrempel | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verhogingsdrempel |  |
| rr:zorgverzekeringswet/bijdrage#verhouding_levensverwachting | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verhouding_levensverwachting |  |
| rr:zorgverzekeringswet/bijdrage#voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_voldoet_aan_voorwaarden |  |
| rr:zorgverzekeringswet/bijdrage#is_aow_gerechtigd | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_is_aow_gerechtigd |  |
| rr:zorgverzekeringswet/bijdrage#bijdrage_type | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_bijdrage_type |  |
| rr:zorgverzekeringswet/bijdrage#bijdrage_inkomen | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_bijdrage_inkomen |  |
| rr:zorgverzekeringswet/bijdrage#bijdrage_inkomen_begrensd | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_bijdrage_inkomen_begrensd |  |
| rr:zorgverzekeringswet/bijdrage#verschuldigde_bijdrage | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verschuldigde_bijdrage |  |
| rr:zorgverzekeringswet/bijdrage#leeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_leeftijd |  |
| rr:zorgverzekeringswet/bijdrage#pensioenleeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd |  |
| rr:zorgverzekeringswet/bijdrage#box1_inkomen | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_box1_inkomen |  |
| rr:zorgverzekeringswet/bijdrage#levensverwachting_65 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_levensverwachting_65 |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Persoon_zonder_inkomen_is_toch_bijdrageplichtig__art__41_onvoorwaardelijk_ | q_voldoet_aan_voorwaarden | pass |  |

