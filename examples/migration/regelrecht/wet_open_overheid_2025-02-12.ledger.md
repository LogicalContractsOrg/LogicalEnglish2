# Migration ledger: rr_wet_open_overheid

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_open_overheid.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 40 |
| approximated | 0 |
| residue | 2 |
| **total** | 42 |

Fidelity: **16 of 16** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_open_overheid#bedrijfsgegevens_ernstig_geschaad | input | encoded | input -> a fact the scenario states | rs_bedrijfsgegevens_ernstig_geschaad |  |
| rr:wet_open_overheid#belang_openbaarheid_weegt_zwaarder | input | encoded | input -> a fact the scenario states | rs_belang_openbaarheid_weegt_zwaarder |  |
| rr:wet_open_overheid#betreft_emissies | input | encoded | input -> a fact the scenario states | rs_betreft_emissies |  |
| rr:wet_open_overheid#betrokkene_heeft_toestemming | input | encoded | input -> a fact the scenario states | rs_betrokkene_heeft_toestemming |  |
| rr:wet_open_overheid#bevat_bijzondere_persoonsgegevens | input | encoded | input -> a fact the scenario states | rs_bevat_bijzondere_persoonsgegevens |  |
| rr:wet_open_overheid#bevat_identificatienummers | input | encoded | input -> a fact the scenario states | rs_bevat_identificatienummers |  |
| rr:wet_open_overheid#bevat_vertrouwelijke_bedrijfsgegevens | input | encoded | input -> a fact the scenario states | rs_bevat_vertrouwelijke_bedrijfsgegevens |  |
| rr:wet_open_overheid#heeft_derde_belanghebbende | input | encoded | input -> a fact the scenario states | rs_heeft_derde_belanghebbende |  |
| rr:wet_open_overheid#informatie_datum | input | encoded | input -> a fact the scenario states | rs_informatie_datum |  |
| rr:wet_open_overheid#is_milieu_informatie | input | encoded | input -> a fact the scenario states | rs_is_milieu_informatie |  |
| rr:wet_open_overheid#is_verdaagd | input | encoded | input -> a fact the scenario states | rs_is_verdaagd |  |
| rr:wet_open_overheid#milieu_belang_openbaarheid_weegt_op | input | encoded | input -> a fact the scenario states | rs_milieu_belang_openbaarheid_weegt_op |  |
| rr:wet_open_overheid#onevenredige_benadeling_ander_belang | input | encoded | input -> a fact the scenario states | rs_onevenredige_benadeling_ander_belang |  |
| rr:wet_open_overheid#opschorting_dagen | input | encoded | input -> a fact the scenario states | rs_opschorting_dagen |  |
| rr:wet_open_overheid#peildatum | input | encoded | input -> a fact the scenario states | rs_peildatum |  |
| rr:wet_open_overheid#persoonsgegevens_kennelijk_openbaar_gemaakt | input | encoded | input -> a fact the scenario states | rs_persoonsgegevens_kennelijk_openbaar_gemaakt |  |
| rr:wet_open_overheid#raakt_beveiliging_personen | input | encoded | input -> a fact the scenario states | rs_raakt_beveiliging_personen |  |
| rr:wet_open_overheid#raakt_concurrentiegevoelige_gegevens | input | encoded | input -> a fact the scenario states | rs_raakt_concurrentiegevoelige_gegevens |  |
| rr:wet_open_overheid#raakt_economische_belangen | input | encoded | input -> a fact the scenario states | rs_raakt_economische_belangen |  |
| rr:wet_open_overheid#raakt_eenheid_kroon | input | encoded | input -> a fact the scenario states | rs_raakt_eenheid_kroon |  |
| rr:wet_open_overheid#raakt_goed_functioneren_staat | input | encoded | input -> a fact the scenario states | rs_raakt_goed_functioneren_staat |  |
| rr:wet_open_overheid#raakt_inspectie_toezicht | input | encoded | input -> a fact the scenario states | rs_raakt_inspectie_toezicht |  |
| rr:wet_open_overheid#raakt_internationale_betrekkingen | input | encoded | input -> a fact the scenario states | rs_raakt_internationale_betrekkingen |  |
| rr:wet_open_overheid#raakt_milieubescherming | input | encoded | input -> a fact the scenario states | rs_raakt_milieubescherming |  |
| rr:wet_open_overheid#raakt_opsporing_vervolging | input | encoded | input -> a fact the scenario states | rs_raakt_opsporing_vervolging |  |
| rr:wet_open_overheid#raakt_persoonlijke_levenssfeer | input | encoded | input -> a fact the scenario states | rs_raakt_persoonlijke_levenssfeer |  |
| rr:wet_open_overheid#raakt_veiligheid_staat | input | encoded | input -> a fact the scenario states | rs_raakt_veiligheid_staat |  |
| rr:wet_open_overheid#verstrekking_geen_inbreuk_levenssfeer | input | encoded | input -> a fact the scenario states | rs_verstrekking_geen_inbreuk_levenssfeer |  |
| rr:wet_open_overheid#verzoek_ontvangst_datum | input | encoded | input -> a fact the scenario states | rs_verzoek_ontvangst_datum |  |
| rr:wet_open_overheid#wet_open_overheid_wet_naam | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_wet_open_overheid_wet_naam |  |
| rr:wet_open_overheid#wet_open_overheid_bevoegd_gezag | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_wet_open_overheid_bevoegd_gezag |  |
| rr:wet_open_overheid#beslistermijn_weken | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_beslistermijn_weken |  |
| rr:wet_open_overheid#wet_open_overheid_uiterste_beslisdatum | derived | residue | residue block r1 with the rule's YAML | rs_wet_open_overheid_uiterste_beslisdatum |  |
| rr:wet_open_overheid#uiterste_openbaarmaking_datum | derived | residue | residue block r2 with the rule's YAML | rs_uiterste_openbaarmaking_datum |  |
| rr:wet_open_overheid#heeft_absolute_weigeringsgrond | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_heeft_absolute_weigeringsgrond |  |
| rr:wet_open_overheid#heeft_relatieve_weigeringsgrond | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_heeft_relatieve_weigeringsgrond |  |
| rr:wet_open_overheid#heeft_lid5_weigeringsgrond | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_heeft_lid5_weigeringsgrond |  |
| rr:wet_open_overheid#openbaarmaking_toegestaan | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_openbaarmaking_toegestaan |  |
| rr:wet_open_overheid#informatie_leeftijd_jaren | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_informatie_leeftijd_jaren |  |
| rr:wet_open_overheid#verzwaarde_motiveringsplicht | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_verzwaarde_motiveringsplicht |  |
| rr:wet_open_overheid#dwangsom_van_toepassing | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_dwangsom_van_toepassing |  |
| rr:wet_open_overheid#not_heeft_lid5_weigeringsgrond | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_not_heeft_lid5_weigeringsgrond |  |

## Residue

- **rr:wet_open_overheid#wet_open_overheid_uiterste_beslisdatum** (derived) — residue block r1 with the rule's YAML; in the program: rs_wet_open_overheid_uiterste_beslisdatum. 
- **rr:wet_open_overheid#uiterste_openbaarmaking_datum** (derived) — residue block r2 with the rule's YAML; in the program: rs_uiterste_openbaarmaking_datum. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Lid_5_blocks_disclosure_for_non_environmental_info_with_disproportionate_harm | q_heeft_lid5_weigeringsgrond | pass |  |
| Lid_5_blocks_disclosure_for_non_environmental_info_with_disproportionate_harm | q_openbaarmaking_toegestaan | pass |  |
| Lid_5_does_not_apply_to_environmental_information | q_heeft_lid5_weigeringsgrond | pass |  |
| Lid_5_does_not_apply_to_environmental_information | q_openbaarmaking_toegestaan | pass |  |
| Lid_6_blocks_milieu_informatie_with_confidential_business_data_seriously_harmed | q_heeft_absolute_weigeringsgrond | pass |  |
| Lid_6_blocks_milieu_informatie_with_confidential_business_data_seriously_harmed | q_openbaarmaking_toegestaan | pass |  |
| Lid_6_allows_milieu_informatie_when_public_interest_outweighs_business_harm | q_heeft_absolute_weigeringsgrond | pass |  |
| Lid_6_allows_milieu_informatie_when_public_interest_outweighs_business_harm | q_openbaarmaking_toegestaan | pass |  |
| Milieu_informatie_with_business_data_not_seriously_harmed_is_disclosed | q_heeft_absolute_weigeringsgrond | pass |  |
| Milieu_informatie_with_business_data_not_seriously_harmed_is_disclosed | q_openbaarmaking_toegestaan | pass |  |
| Lid_7___emissies_override_all_refusal_grounds | q_heeft_absolute_weigeringsgrond | pass |  |
| Lid_7___emissies_override_all_refusal_grounds | q_heeft_relatieve_weigeringsgrond | pass |  |
| Lid_7___emissies_override_all_refusal_grounds | q_openbaarmaking_toegestaan | pass |  |
| Art_5_3___exactly_5_years_old_does_NOT_trigger_enhanced_motivation | q_informatie_leeftijd_jaren | pass |  |
| Art_5_3___exactly_5_years_old_does_NOT_trigger_enhanced_motivation | q_verzwaarde_motiveringsplicht | pass |  |
| Art_5_3___over_5_years_old_triggers_enhanced_motivation | q_verzwaarde_motiveringsplicht | pass |  |


## Coverage of the law's feature files

The law's feature files state 16 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 16 (16 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 16 |
