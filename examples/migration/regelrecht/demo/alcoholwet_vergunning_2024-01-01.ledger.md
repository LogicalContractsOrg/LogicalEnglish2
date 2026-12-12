# Migration ledger: rr_alcoholwet_vergunning

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/alcoholwet/vergunning.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-12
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
| rr:alcoholwet/vergunning#heeft_bemoeienis_bedrijfsvoering | input | encoded | input -> a fact the scenario states | the heeft bemoeienis bedrijfsvoering is *a text* |  |
| rr:alcoholwet/vergunning#is_ingeschreven_svh_register | input | encoded | input -> a fact the scenario states | the is ingeschreven svh register is *a text* |  |
| rr:alcoholwet/vergunning#is_onder_curatele | input | encoded | input -> a fact the scenario states | the is onder curatele is *a text* |  |
| rr:alcoholwet/vergunning#is_van_slecht_levensgedrag | input | encoded | input -> a fact the scenario states | the is van slecht levensgedrag is *a text* |  |
| rr:alcoholwet/vergunning#leeftijd_leidinggevende | input | encoded | input -> a fact the scenario states | the leeftijd leidinggevende is *a number* |  |
| rr:alcoholwet/vergunning#schriftelijke_verklaring_bevestigd | input | encoded | input -> a fact the scenario states | the schriftelijke verklaring bevestigd is *a text* |  |
| rr:alcoholwet/vergunning#type_bedrijf | input | encoded | input -> a fact the scenario states | the type bedrijf is *a text* |  |
| rr:alcoholwet/vergunning#vloeroppervlakte | input | encoded | input -> a fact the scenario states | the vloeroppervlakte is *a number* |  |
| rr:alcoholwet/vergunning#minimale_leeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions | the minimale leeftijd is *a number* |  |
| rr:alcoholwet/vergunning#minimale_vloeroppervlakte_horeca | derived | encoded | derived value -> a rule, the formula's names as conditions | the minimale vloeroppervlakte horeca is *a number* |  |
| rr:alcoholwet/vergunning#minimale_vloeroppervlakte_slijterij | derived | encoded | derived value -> a rule, the formula's names as conditions | the minimale vloeroppervlakte slijterij is *a number* |  |
| rr:alcoholwet/vergunning#type_horecabedrijf | derived | encoded | derived value -> a rule, the formula's names as conditions | the type horecabedrijf is *a text* |  |
| rr:alcoholwet/vergunning#type_slijtersbedrijf | derived | encoded | derived value -> a rule, the formula's names as conditions | the type slijtersbedrijf is *a text* |  |
| rr:alcoholwet/vergunning#alcoholwet_vergunning_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence | the rule alcoholwet vergunning voldoet aan voorwaarden holds |  |
| rr:alcoholwet/vergunning#voldoet_aan_leeftijdseis | derived | encoded | derived judgment -> a rule concluding a sentence | the rule voldoet aan leeftijdseis holds |  |
| rr:alcoholwet/vergunning#voldoet_aan_curatele_eis | derived | encoded | derived judgment -> a rule concluding a sentence | the rule voldoet aan curatele eis holds |  |
| rr:alcoholwet/vergunning#voldoet_aan_levensgedrag_eis | derived | encoded | derived judgment -> a rule concluding a sentence | the rule voldoet aan levensgedrag eis holds |  |
| rr:alcoholwet/vergunning#voldoet_aan_svh_eis | derived | encoded | derived judgment -> a rule concluding a sentence | the rule voldoet aan svh eis holds |  |
| rr:alcoholwet/vergunning#voldoet_aan_inrichtingseis | derived | encoded | derived judgment -> a rule concluding a sentence | the rule voldoet aan inrichtingseis holds |  |
| rr:alcoholwet/vergunning#voldoet_aan_artikel_8 | derived | encoded | derived judgment -> a rule concluding a sentence | the rule voldoet aan artikel 8 holds |  |
| rr:alcoholwet/vergunning#voldoet_aan_nationale_eisen | derived | encoded | derived judgment -> a rule concluding a sentence | the rule voldoet aan nationale eisen holds |  |
| rr:alcoholwet/vergunning#weigeringsgrond_nationaal | derived | encoded | derived value -> a rule, the formula's names as conditions | the weigeringsgrond nationaal is *a text* |  |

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
