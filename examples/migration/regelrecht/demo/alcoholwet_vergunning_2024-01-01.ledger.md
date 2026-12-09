# Migration ledger: rr_alcoholwet_vergunning

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/alcoholwet/vergunning.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 22 |
| approximated | 0 |
| residue | 0 |
| **total** | 22 |

Fidelity: **4 of 4** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:alcoholwet/vergunning#heeft_bemoeienis_bedrijfsvoering | input | encoded | input -> a fact the scenario states | rs_heeft_bemoeienis_bedrijfsvoering |  |
| rr:alcoholwet/vergunning#is_ingeschreven_svh_register | input | encoded | input -> a fact the scenario states | rs_is_ingeschreven_svh_register |  |
| rr:alcoholwet/vergunning#is_onder_curatele | input | encoded | input -> a fact the scenario states | rs_is_onder_curatele |  |
| rr:alcoholwet/vergunning#is_van_slecht_levensgedrag | input | encoded | input -> a fact the scenario states | rs_is_van_slecht_levensgedrag |  |
| rr:alcoholwet/vergunning#leeftijd_leidinggevende | input | encoded | input -> a fact the scenario states | rs_leeftijd_leidinggevende |  |
| rr:alcoholwet/vergunning#schriftelijke_verklaring_bevestigd | input | encoded | input -> a fact the scenario states | rs_schriftelijke_verklaring_bevestigd |  |
| rr:alcoholwet/vergunning#type_bedrijf | input | encoded | input -> a fact the scenario states | rs_type_bedrijf |  |
| rr:alcoholwet/vergunning#vloeroppervlakte | input | encoded | input -> a fact the scenario states | rs_vloeroppervlakte |  |
| rr:alcoholwet/vergunning#minimale_leeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_minimale_leeftijd |  |
| rr:alcoholwet/vergunning#minimale_vloeroppervlakte_horeca | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_minimale_vloeroppervlakte_horeca |  |
| rr:alcoholwet/vergunning#minimale_vloeroppervlakte_slijterij | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_minimale_vloeroppervlakte_slijterij |  |
| rr:alcoholwet/vergunning#type_horecabedrijf | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_type_horecabedrijf |  |
| rr:alcoholwet/vergunning#type_slijtersbedrijf | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_type_slijtersbedrijf |  |
| rr:alcoholwet/vergunning#alcoholwet_vergunning_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_alcoholwet_vergunning_voldoet_aan_voorwaarden |  |
| rr:alcoholwet/vergunning#voldoet_aan_leeftijdseis | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_voldoet_aan_leeftijdseis |  |
| rr:alcoholwet/vergunning#voldoet_aan_curatele_eis | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_voldoet_aan_curatele_eis |  |
| rr:alcoholwet/vergunning#voldoet_aan_levensgedrag_eis | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_voldoet_aan_levensgedrag_eis |  |
| rr:alcoholwet/vergunning#voldoet_aan_svh_eis | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_voldoet_aan_svh_eis |  |
| rr:alcoholwet/vergunning#voldoet_aan_inrichtingseis | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_voldoet_aan_inrichtingseis |  |
| rr:alcoholwet/vergunning#voldoet_aan_artikel_8 | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_voldoet_aan_artikel_8 |  |
| rr:alcoholwet/vergunning#voldoet_aan_nationale_eisen | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_voldoet_aan_nationale_eisen |  |
| rr:alcoholwet/vergunning#weigeringsgrond_nationaal | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_weigeringsgrond_nationaal |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Ingeschreven_in_het_Register_sociale_hygiëne__artikel_8_lid_3_ | q_voldoet_aan_svh_eis | pass |  |
| Niet_ingeschreven__maar_uitzondering_lid_4_van_toepassing | q_voldoet_aan_svh_eis | pass |  |
| Niet_ingeschreven_en_wel_bemoeienis_met_de_bedrijfsvoering__uitzondering_geldt_niet_ | q_voldoet_aan_svh_eis | pass |  |
| Niet_ingeschreven__geen_schriftelijke_verklaring__uitzondering_geldt_niet_ | q_voldoet_aan_svh_eis | pass |  |


## Coverage of the law's feature files

The law's feature files state 4 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 4 (4 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 4 |
