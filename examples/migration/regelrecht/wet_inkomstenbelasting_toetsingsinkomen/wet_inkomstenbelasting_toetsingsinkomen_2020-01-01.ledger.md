# Migration ledger: rr_wet_inkomstenbelasting_toetsingsinkomen

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_inkomstenbelasting/toetsingsinkomen.yaml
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

Fidelity: **11 of 11** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_inkomstenbelasting/toetsingsinkomen#beleggingen | input | encoded | input -> a fact the scenario states | rs_beleggingen |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#buitenlands_inkomen | input | encoded | input -> a fact the scenario states | rs_buitenlands_inkomen |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#eigen_woning | input | encoded | input -> a fact the scenario states | rs_eigen_woning |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | rs_loon_uit_dienstbetrekking |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#onroerend_goed | input | encoded | input -> a fact the scenario states | rs_onroerend_goed |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_beleggingen | input | encoded | input -> a fact the scenario states | rs_partner_beleggingen |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_bsn | input | encoded | input -> a fact the scenario states | rs_partner_bsn |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_buitenlands_inkomen | input | encoded | input -> a fact the scenario states | rs_partner_buitenlands_inkomen |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_eigen_woning | input | encoded | input -> a fact the scenario states | rs_partner_eigen_woning |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | rs_partner_loon_uit_dienstbetrekking |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_onroerend_goed | input | encoded | input -> a fact the scenario states | rs_partner_onroerend_goed |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_reguliere_voordelen | input | encoded | input -> a fact the scenario states | rs_partner_reguliere_voordelen |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | rs_partner_resultaat_overige_werkzaamheden |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_schulden | input | encoded | input -> a fact the scenario states | rs_partner_schulden |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_spaargeld | input | encoded | input -> a fact the scenario states | rs_partner_spaargeld |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | rs_partner_uitkeringen_en_pensioenen |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | rs_partner_vervreemdingsvoordelen |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_winst_uit_onderneming | input | encoded | input -> a fact the scenario states | rs_partner_winst_uit_onderneming |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partnerschap_type | input | encoded | input -> a fact the scenario states | rs_partnerschap_type |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#reguliere_voordelen | input | encoded | input -> a fact the scenario states | rs_reguliere_voordelen |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | rs_resultaat_overige_werkzaamheden |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#schulden | input | encoded | input -> a fact the scenario states | rs_schulden |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#spaargeld | input | encoded | input -> a fact the scenario states | rs_spaargeld |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | rs_uitkeringen_en_pensioenen |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | rs_vervreemdingsvoordelen |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | rs_winst_uit_onderneming |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#box3_forfaitair_rendement | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_box3_forfaitair_rendement |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#box3_heffingsvrije_voet_alleenstaand | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_box3_heffingsvrije_voet_alleenstaand |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#box3_heffingsvrije_voet_partners | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_box3_heffingsvrije_voet_partners |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#box3_rendement | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_box3_rendement |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#inkomen | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_inkomen |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_inkomen | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_partner_inkomen |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#box1_inkomen | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_box1_inkomen |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#box2_inkomen | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_box2_inkomen |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#box3_bezittingen | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_box3_bezittingen |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#box3_inkomen | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_box3_inkomen |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_box1_inkomen | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_partner_box1_inkomen |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_box2_inkomen | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_partner_box2_inkomen |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_box3_inkomen | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_partner_box3_inkomen |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#heeft_partner | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_heeft_partner |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Berekening_inkomstenbelasting_voor_alleenstaande_met_inkomen_uit_verschillende_boxen | q_box1_inkomen | pass |  |
| Berekening_inkomstenbelasting_voor_alleenstaande_met_inkomen_uit_verschillende_boxen | q_box2_inkomen | pass |  |
| Berekening_inkomstenbelasting_voor_alleenstaande_met_inkomen_uit_verschillende_boxen | q_box3_inkomen | pass |  |
| Berekening_inkomstenbelasting_voor_gepensioneerde_met_AOW | q_box1_inkomen | pass |  |
| Berekening_inkomstenbelasting_voor_gepensioneerde_met_AOW | q_box2_inkomen | pass |  |
| Berekening_inkomstenbelasting_voor_gepensioneerde_met_AOW | q_box3_inkomen | pass |  |
| Berekening_inkomstenbelasting_voor_werkende_ouder_met_heffingskortingen | q_box1_inkomen | pass |  |
| Berekening_inkomstenbelasting_voor_werkende_ouder_met_heffingskortingen | q_box2_inkomen | pass |  |
| Berekening_inkomstenbelasting_voor_werkende_ouder_met_heffingskortingen | q_box3_inkomen | pass |  |
| Berekening_box_3_partnerinkomen_zonder_dubbele_heffingsvrije_voet | q_box3_inkomen | pass |  |
| Berekening_box_3_partnerinkomen_zonder_dubbele_heffingsvrije_voet | q_partner_box3_inkomen | pass |  |

