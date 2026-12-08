# Migration ledger: rr_werkloosheidswet

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/werkloosheidswet.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-08
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 57 |
| approximated | 0 |
| residue | 1 |
| **total** | 58 |

Fidelity: **5 of 5** source test expectation(s) reproduced (100%).

**6 further expectation(s) are pending** (waits for residue r1): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:werkloosheidswet#eu_inschrijving_type | input | encoded | input -> a fact the scenario states | rs_eu_inschrijving_type |  |
| rr:werkloosheidswet#geboortedatum | input | encoded | input -> a fact the scenario states | rs_geboortedatum |  |
| rr:werkloosheidswet#inrichting_type | input | encoded | input -> a fact the scenario states | rs_inrichting_type |  |
| rr:werkloosheidswet#land_verblijf | input | encoded | input -> a fact the scenario states | rs_land_verblijf |  |
| rr:werkloosheidswet#nationaliteit | input | encoded | input -> a fact the scenario states | rs_nationaliteit |  |
| rr:werkloosheidswet#pensioengegevens_pensioenleeftijd | input | encoded | input -> a fact the scenario states | rs_pensioengegevens_pensioenleeftijd |  |
| rr:werkloosheidswet#status | input | encoded | input -> a fact the scenario states | rs_status |  |
| rr:werkloosheidswet#vergunning_gegevens_einddatum | input | encoded | input -> a fact the scenario states | rs_vergunning_gegevens_einddatum |  |
| rr:werkloosheidswet#vergunning_gegevens_ingangsdatum | input | encoded | input -> a fact the scenario states | rs_vergunning_gegevens_ingangsdatum |  |
| rr:werkloosheidswet#vergunning_gegevens_status | input | encoded | input -> a fact the scenario states | rs_vergunning_gegevens_status |  |
| rr:werkloosheidswet#vergunning_gegevens_type | input | encoded | input -> a fact the scenario states | rs_vergunning_gegevens_type |  |
| rr:werkloosheidswet#werkgegevens_arbeidsverleden_jaren | input | encoded | input -> a fact the scenario states | rs_werkgegevens_arbeidsverleden_jaren |  |
| rr:werkloosheidswet#werkgegevens_gemiddeld_uren_per_week | input | encoded | input -> a fact the scenario states | rs_werkgegevens_gemiddeld_uren_per_week |  |
| rr:werkloosheidswet#werkgegevens_gewerkte_weken_36 | input | encoded | input -> a fact the scenario states | rs_werkgegevens_gewerkte_weken_36 |  |
| rr:werkloosheidswet#werkgegevens_huidige_uren_per_week | input | encoded | input -> a fact the scenario states | rs_werkgegevens_huidige_uren_per_week |  |
| rr:werkloosheidswet#werkgegevens_jaarloon | input | encoded | input -> a fact the scenario states | rs_werkgegevens_jaarloon |  |
| rr:werkloosheidswet#wia_uitkering_status_status | input | encoded | input -> a fact the scenario states | rs_wia_uitkering_status_status |  |
| rr:werkloosheidswet#zw_uitkering_heeft_ziektewet_uitkering | input | encoded | input -> a fact the scenario states | rs_zw_uitkering_heeft_ziektewet_uitkering |  |
| rr:werkloosheidswet#maximum_dagloon | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_maximum_dagloon |  |
| rr:werkloosheidswet#maximum_duur_maanden | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_maximum_duur_maanden |  |
| rr:werkloosheidswet#minimum_duur_maanden | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_minimum_duur_maanden |  |
| rr:werkloosheidswet#minimum_gewerkte_weken | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_minimum_gewerkte_weken |  |
| rr:werkloosheidswet#minimum_leeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_minimum_leeftijd |  |
| rr:werkloosheidswet#minimum_urenvermindering | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_minimum_urenvermindering |  |
| rr:werkloosheidswet#percentage_eerste_2_maanden | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_percentage_eerste_2_maanden |  |
| rr:werkloosheidswet#werkdagen_per_jaar | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_werkdagen_per_jaar |  |
| rr:werkloosheidswet#werkdagen_per_maand | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_werkdagen_per_maand |  |
| rr:werkloosheidswet#pensioenleeftijd_2013 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2013 |  |
| rr:werkloosheidswet#pensioenleeftijd_2014 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2014 |  |
| rr:werkloosheidswet#pensioenleeftijd_2015 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2015 |  |
| rr:werkloosheidswet#pensioenleeftijd_2016 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2016 |  |
| rr:werkloosheidswet#pensioenleeftijd_2017 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2017 |  |
| rr:werkloosheidswet#pensioenleeftijd_2018 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2018 |  |
| rr:werkloosheidswet#pensioenleeftijd_2019 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2019 |  |
| rr:werkloosheidswet#pensioenleeftijd_2020 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2020 |  |
| rr:werkloosheidswet#pensioenleeftijd_2021 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2021 |  |
| rr:werkloosheidswet#pensioenleeftijd_2022 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2022 |  |
| rr:werkloosheidswet#pensioenleeftijd_2023 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2023 |  |
| rr:werkloosheidswet#pensioenleeftijd_2024 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_2024 |  |
| rr:werkloosheidswet#pensioenleeftijd_voor_2013 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd_voor_2013 |  |
| rr:werkloosheidswet#voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_voldoet_aan_voorwaarden |  |
| rr:werkloosheidswet#heeft_recht_op_ww | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_heeft_recht_op_ww |  |
| rr:werkloosheidswet#ww_dagloon | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_ww_dagloon |  |
| rr:werkloosheidswet#ww_uitkering_per_maand | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_ww_uitkering_per_maand |  |
| rr:werkloosheidswet#ww_duur_maanden | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_ww_duur_maanden |  |
| rr:werkloosheidswet#leeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_leeftijd |  |
| rr:werkloosheidswet#heeft_nederlandse_nationaliteit | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_heeft_nederlandse_nationaliteit |  |
| rr:werkloosheidswet#woont_in_nederland | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_woont_in_nederland |  |
| rr:werkloosheidswet#pensioenleeftijd | derived | residue | residue block r1 with the rule's YAML | rs_pensioenleeftijd |  |
| rr:werkloosheidswet#verblijfsvergunning_type | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verblijfsvergunning_type |  |
| rr:werkloosheidswet#gemiddeld_uren_per_week | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_gemiddeld_uren_per_week |  |
| rr:werkloosheidswet#huidige_uren_per_week | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_huidige_uren_per_week |  |
| rr:werkloosheidswet#gewerkte_weken_36 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_gewerkte_weken_36 |  |
| rr:werkloosheidswet#arbeidsverleden_jaren | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_arbeidsverleden_jaren |  |
| rr:werkloosheidswet#jaarloon | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_jaarloon |  |
| rr:werkloosheidswet#heeft_ziektewet_uitkering | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_heeft_ziektewet_uitkering |  |
| rr:werkloosheidswet#heeft_wia_uitkering | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_heeft_wia_uitkering |  |
| rr:werkloosheidswet#is_gedetineerd | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_is_gedetineerd |  |

## Residue

- **rr:werkloosheidswet#pensioenleeftijd** (derived) — residue block r1 with the rule's YAML; in the program: rs_pensioenleeftijd. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Werknemer_met_voldoende_arbeidsverleden_krijgt_WW | q_ww_duur_maanden | pass |  |
| Werknemer_met_voldoende_arbeidsverleden_krijgt_WW | q_ww_uitkering_per_maand | pass |  |
| Maximale_WW_uitkering_bij_hoog_inkomen | q_ww_duur_maanden | pass |  |
| Maximale_WW_uitkering_bij_hoog_inkomen | q_ww_uitkering_per_maand | pass |  |
| Deeltijd_werkloosheid__minimaal_5_uur_minder_ | q_ww_duur_maanden | pass |  |

