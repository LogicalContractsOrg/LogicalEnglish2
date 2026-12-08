# Migration ledger: rr_pensioenwet

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/pensioenwet.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-08
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 18 |
| approximated | 0 |
| residue | 0 |
| **total** | 18 |

Fidelity: **14 of 14** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:pensioenwet#franchise | input | encoded | input -> a fact the scenario states | rs_franchise |  |
| rr:pensioenwet#geboortedatum | input | encoded | input -> a fact the scenario states | rs_geboortedatum |  |
| rr:pensioenwet#pensioen_leeftijd_fonds | input | encoded | input -> a fact the scenario states | rs_pensioen_leeftijd_fonds |  |
| rr:pensioenwet#pensioengevend_loon | input | encoded | input -> a fact the scenario states | rs_pensioengevend_loon |  |
| rr:pensioenwet#pensioenjaren | input | encoded | input -> a fact the scenario states | rs_pensioenjaren |  |
| rr:pensioenwet#pensioenkapitaal | input | encoded | input -> a fact the scenario states | rs_pensioenkapitaal |  |
| rr:pensioenwet#type_regeling | input | encoded | input -> a fact the scenario states | rs_type_regeling |  |
| rr:pensioenwet#maanden_per_jaar | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_maanden_per_jaar |  |
| rr:pensioenwet#omrekenfactor_kapitaal | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_omrekenfactor_kapitaal |  |
| rr:pensioenwet#opbouw_eindloon | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_opbouw_eindloon |  |
| rr:pensioenwet#opbouw_middelloon | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_opbouw_middelloon |  |
| rr:pensioenwet#voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_voldoet_aan_voorwaarden |  |
| rr:pensioenwet#is_gepensioneerd | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_is_gepensioneerd |  |
| rr:pensioenwet#pensioenkapitaal | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenkapitaal |  |
| rr:pensioenwet#pensioenleeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenleeftijd |  |
| rr:pensioenwet#pensioen_uitkering_bruto | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioen_uitkering_bruto |  |
| rr:pensioenwet#pensioen_uitkering_maandelijks | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioen_uitkering_maandelijks |  |
| rr:pensioenwet#leeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_leeftijd |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Gepensioneerde_met_beschikbare_premieregeling | q_is_gepensioneerd | pass |  |
| Gepensioneerde_met_beschikbare_premieregeling | q_pensioen_uitkering_maandelijks | pass |  |
| Gepensioneerde_met_beschikbare_premieregeling | q_voldoet_aan_voorwaarden | pass |  |
| Gepensioneerde_met_middelloonregeling | q_is_gepensioneerd | pass |  |
| Gepensioneerde_met_middelloonregeling | q_pensioen_uitkering_maandelijks | pass |  |
| Gepensioneerde_met_middelloonregeling | q_voldoet_aan_voorwaarden | pass |  |
| Gepensioneerde_met_eindloonregeling | q_is_gepensioneerd | pass |  |
| Gepensioneerde_met_eindloonregeling | q_pensioen_uitkering_maandelijks | pass |  |
| Gepensioneerde_met_eindloonregeling | q_voldoet_aan_voorwaarden | pass |  |
| Persoon_nog_niet_pensioengerechtigd | q_voldoet_aan_voorwaarden | pass |  |
| Persoon_zonder_pensioenkapitaal | q_voldoet_aan_voorwaarden | pass |  |
| Vervroegd_pensioen_bij_lagere_pensioenleeftijd | q_pensioen_uitkering_maandelijks | pass |  |
| Vervroegd_pensioen_bij_lagere_pensioenleeftijd | q_pensioenleeftijd | pass |  |
| Vervroegd_pensioen_bij_lagere_pensioenleeftijd | q_voldoet_aan_voorwaarden | pass |  |

