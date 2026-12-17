# Migration ledger: rr_wet_open_overheid

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_open_overheid.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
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
| rr:wet_open_overheid#bedrijfsgegevens_ernstig_geschaad | input | encoded | input -> a fact the scenario states | the rule bedrijfsgegevens ernstig geschaad holds |  |
| rr:wet_open_overheid#belang_openbaarheid_weegt_zwaarder | input | encoded | input -> a fact the scenario states | the belang openbaarheid weegt zwaarder is *a text* |  |
| rr:wet_open_overheid#betreft_emissies | input | encoded | input -> a fact the scenario states | the rule betreft emissies holds |  |
| rr:wet_open_overheid#betrokkene_heeft_toestemming | input | encoded | input -> a fact the scenario states | the betrokkene heeft toestemming is *a text* |  |
| rr:wet_open_overheid#bevat_bijzondere_persoonsgegevens | input | encoded | input -> a fact the scenario states | the rule bevat bijzondere persoonsgegevens holds |  |
| rr:wet_open_overheid#bevat_identificatienummers | input | encoded | input -> a fact the scenario states | the rule bevat identificatienummers holds |  |
| rr:wet_open_overheid#bevat_vertrouwelijke_bedrijfsgegevens | input | encoded | input -> a fact the scenario states | the rule bevat vertrouwelijke bedrijfsgegevens holds |  |
| rr:wet_open_overheid#heeft_derde_belanghebbende | input | encoded | input -> a fact the scenario states | the rule heeft derde belanghebbende holds |  |
| rr:wet_open_overheid#informatie_datum | input | encoded | input -> a fact the scenario states | the informatie datum is *a date* |  |
| rr:wet_open_overheid#is_milieu_informatie | input | encoded | input -> a fact the scenario states | the is milieu informatie is *a text* |  |
| rr:wet_open_overheid#is_verdaagd | input | encoded | input -> a fact the scenario states | the case is verdaagd |  |
| rr:wet_open_overheid#milieu_belang_openbaarheid_weegt_op | input | encoded | input -> a fact the scenario states | the milieu belang openbaarheid weegt op is *a text* |  |
| rr:wet_open_overheid#onevenredige_benadeling_ander_belang | input | encoded | input -> a fact the scenario states | the rule onevenredige benadeling ander belang holds |  |
| rr:wet_open_overheid#opschorting_dagen | input | encoded | input -> a fact the scenario states | the opschorting dagen is *a number* |  |
| rr:wet_open_overheid#peildatum | input | encoded | input -> a fact the scenario states | the peildatum is *a date* |  |
| rr:wet_open_overheid#persoonsgegevens_kennelijk_openbaar_gemaakt | input | encoded | input -> a fact the scenario states | the persoonsgegevens kennelijk openbaar gemaakt is *a text* |  |
| rr:wet_open_overheid#raakt_beveiliging_personen | input | encoded | input -> a fact the scenario states | the rule raakt beveiliging personen holds |  |
| rr:wet_open_overheid#raakt_concurrentiegevoelige_gegevens | input | encoded | input -> a fact the scenario states | the rule raakt concurrentiegevoelige gegevens holds |  |
| rr:wet_open_overheid#raakt_economische_belangen | input | encoded | input -> a fact the scenario states | the rule raakt economische belangen holds |  |
| rr:wet_open_overheid#raakt_eenheid_kroon | input | encoded | input -> a fact the scenario states | the rule raakt eenheid kroon holds |  |
| rr:wet_open_overheid#raakt_goed_functioneren_staat | input | encoded | input -> a fact the scenario states | the rule raakt goed functioneren staat holds |  |
| rr:wet_open_overheid#raakt_inspectie_toezicht | input | encoded | input -> a fact the scenario states | the rule raakt inspectie toezicht holds |  |
| rr:wet_open_overheid#raakt_internationale_betrekkingen | input | encoded | input -> a fact the scenario states | the rule raakt internationale betrekkingen holds |  |
| rr:wet_open_overheid#raakt_milieubescherming | input | encoded | input -> a fact the scenario states | the rule raakt milieubescherming holds |  |
| rr:wet_open_overheid#raakt_opsporing_vervolging | input | encoded | input -> a fact the scenario states | the rule raakt opsporing vervolging holds |  |
| rr:wet_open_overheid#raakt_persoonlijke_levenssfeer | input | encoded | input -> a fact the scenario states | the rule raakt persoonlijke levenssfeer holds |  |
| rr:wet_open_overheid#raakt_veiligheid_staat | input | encoded | input -> a fact the scenario states | the rule raakt veiligheid staat holds |  |
| rr:wet_open_overheid#verstrekking_geen_inbreuk_levenssfeer | input | encoded | input -> a fact the scenario states | the verstrekking geen inbreuk levenssfeer is *a text* |  |
| rr:wet_open_overheid#verzoek_ontvangst_datum | input | encoded | input -> a fact the scenario states | the verzoek ontvangst datum is *a date* |  |
| rr:wet_open_overheid#wet_open_overheid_wet_naam | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet open overheid wet naam is *a number* |  |
| rr:wet_open_overheid#wet_open_overheid_bevoegd_gezag | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet open overheid bevoegd gezag is *a number* |  |
| rr:wet_open_overheid#beslistermijn_weken | derived | encoded | derived value -> a rule, the formula's names as conditions | the beslistermijn weken is *a number* |  |
| rr:wet_open_overheid#wet_open_overheid_uiterste_beslisdatum | derived | residue | residue block r1 with the rule's YAML | the wet open overheid uiterste beslisdatum is *a date* |  |
| rr:wet_open_overheid#uiterste_openbaarmaking_datum | derived | residue | residue block r2 with the rule's YAML | the uiterste openbaarmaking datum is *a date* |  |
| rr:wet_open_overheid#heeft_absolute_weigeringsgrond | derived | encoded | derived judgment -> a rule concluding a sentence | the rule heeft absolute weigeringsgrond holds |  |
| rr:wet_open_overheid#heeft_relatieve_weigeringsgrond | derived | encoded | derived judgment -> a rule concluding a sentence | the rule heeft relatieve weigeringsgrond holds |  |
| rr:wet_open_overheid#heeft_lid5_weigeringsgrond | derived | encoded | derived judgment -> a rule concluding a sentence | the rule heeft lid5 weigeringsgrond holds |  |
| rr:wet_open_overheid#openbaarmaking_toegestaan | derived | encoded | derived judgment -> a rule concluding a sentence | the rule openbaarmaking toegestaan holds |  |
| rr:wet_open_overheid#informatie_leeftijd_jaren | derived | encoded | derived value -> a rule, the formula's names as conditions | the informatie leeftijd jaren is *a number* |  |
| rr:wet_open_overheid#verzwaarde_motiveringsplicht | derived | encoded | derived judgment -> a rule concluding a sentence | the rule verzwaarde motiveringsplicht holds |  |
| rr:wet_open_overheid#dwangsom_van_toepassing | derived | encoded | derived judgment -> a rule concluding a sentence | the rule dwangsom van toepassing holds |  |
| rr:wet_open_overheid#not_heeft_lid5_weigeringsgrond | derived | encoded | derived judgment -> a rule concluding a sentence | the rule not heeft lid5 weigeringsgrond holds |  |

## Residue

- **rr:wet_open_overheid#wet_open_overheid_uiterste_beslisdatum** (derived) — residue block r1 with the rule's YAML; in the program: the wet open overheid uiterste beslisdatum is *a date*. 
- **rr:wet_open_overheid#uiterste_openbaarmaking_datum** (derived) — residue block r2 with the rule's YAML; in the program: the uiterste openbaarmaking datum is *a date*. 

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
