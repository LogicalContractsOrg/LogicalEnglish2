# Migration ledger: rr_algemene_wet_bestuursrecht

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/algemene_wet_bestuursrecht.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 30 |
| approximated | 0 |
| residue | 2 |
| **total** | 32 |

Fidelity: **32 of 32** source test expectation(s) reproduced (100%).

**2 further expectation(s) are pending** (waits for residue r1; waits for residue r2): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:algemene_wet_bestuursrecht#bekendmaking_datum | input | encoded | input -> a fact the scenario states | the bekendmaking datum is *a date* |  |
| rr:algemene_wet_bestuursrecht#bevoegdheid_bij_of_krachtens_wet | input | encoded | input -> a fact the scenario states | the bevoegdheid bij of krachtens wet is *a text* |  |
| rr:algemene_wet_bestuursrecht#criteria_door_overheid_bepaald | input | encoded | input -> a fact the scenario states | the criteria door overheid bepaald is *a text* |  |
| rr:algemene_wet_bestuursrecht#heeft_publiekrechtelijke_bevoegdheid | input | encoded | input -> a fact the scenario states | the heeft publiekrechtelijke bevoegdheid is *a text* |  |
| rr:algemene_wet_bestuursrecht#is_algemene_rekenkamer | input | encoded | input -> a fact the scenario states | the is algemene rekenkamer is *a text* |  |
| rr:algemene_wet_bestuursrecht#is_ambtenarenrechtelijk_besluit_eigen_personeel | input | encoded | input -> a fact the scenario states | the is ambtenarenrechtelijk besluit eigen personeel is *a text* |  |
| rr:algemene_wet_bestuursrecht#is_ctivd | input | encoded | input -> a fact the scenario states | the is ctivd is *a text* |  |
| rr:algemene_wet_bestuursrecht#is_functionaris_uitgezonderd_orgaan | input | encoded | input -> a fact the scenario states | the is functionaris uitgezonderd orgaan is *a text* |  |
| rr:algemene_wet_bestuursrecht#is_ombudsman | input | encoded | input -> a fact the scenario states | the is ombudsman is *a text* |  |
| rr:algemene_wet_bestuursrecht#is_orgaan_van_rechtspersoon | input | encoded | input -> a fact the scenario states | the is orgaan van rechtspersoon is *a text* |  |
| rr:algemene_wet_bestuursrecht#is_raad_van_state | input | encoded | input -> a fact the scenario states | the is raad van state is *a text* |  |
| rr:algemene_wet_bestuursrecht#is_rechterlijk_orgaan | input | encoded | input -> a fact the scenario states | the is rechterlijk orgaan is *a text* |  |
| rr:algemene_wet_bestuursrecht#is_tib | input | encoded | input -> a fact the scenario states | the is tib is *a text* |  |
| rr:algemene_wet_bestuursrecht#is_uitsluitend_financiele_uitkering | input | encoded | input -> a fact the scenario states | the is uitsluitend financiele uitkering is *a text* |  |
| rr:algemene_wet_bestuursrecht#is_volksvertegenwoordigend_orgaan | input | encoded | input -> a fact the scenario states | the is volksvertegenwoordigend orgaan is *a text* |  |
| rr:algemene_wet_bestuursrecht#is_voor_het_leven_benoemde_ambtenaar_rvs_of_rekenkamer | input | encoded | input -> a fact the scenario states | the is voor het leven benoemde ambtenaar rvs of rekenkamer is *a text* |  |
| rr:algemene_wet_bestuursrecht#is_wetgevende_macht | input | encoded | input -> a fact the scenario states | the is wetgevende macht is *a text* |  |
| rr:algemene_wet_bestuursrecht#overheidsfinanciering_percentage | input | encoded | input -> a fact the scenario states | the overheidsfinanciering percentage is *a number* |  |
| rr:algemene_wet_bestuursrecht#publiekrechtelijke_rechtspersoon_type | input | encoded | input -> a fact the scenario states | the publiekrechtelijke rechtspersoon type is *a text* |  |
| rr:algemene_wet_bestuursrecht#twee_derde_drempel | derived | encoded | derived value -> a rule, the formula's names as conditions | the twee derde drempel is *a number* |  |
| rr:algemene_wet_bestuursrecht#is_excluded | derived | encoded | derived judgment -> a rule concluding a sentence | the case is excluded |  |
| rr:algemene_wet_bestuursrecht#qualifies_as_bestuursorgaan | derived | encoded | derived judgment -> a rule concluding a sentence | the case qualifies as bestuursorgaan |  |
| rr:algemene_wet_bestuursrecht#is_bestuursorgaan | derived | encoded | derived judgment -> a rule concluding a sentence | the case is bestuursorgaan |  |
| rr:algemene_wet_bestuursrecht#is_a_orgaan | derived | encoded | derived judgment -> a rule concluding a sentence | the case is orgaan |  |
| rr:algemene_wet_bestuursrecht#is_b_orgaan | derived | encoded | derived judgment -> a rule concluding a sentence | the case is b orgaan |  |
| rr:algemene_wet_bestuursrecht#bestuursorgaan_type | derived | encoded | derived value -> a rule, the formula's names as conditions | the bestuursorgaan type is *a text* |  |
| rr:algemene_wet_bestuursrecht#exclusion_reason | derived | encoded | derived value -> a rule, the formula's names as conditions | the exclusion reason is *a text* |  |
| rr:algemene_wet_bestuursrecht#motivering_vereist | derived | encoded | derived judgment -> a rule concluding a sentence | the rule motivering vereist holds |  |
| rr:algemene_wet_bestuursrecht#algemene_wet_bestuursrecht_termijn_weken | derived | encoded | derived value -> a rule, the formula's names as conditions | the algemene wet bestuursrecht termijn weken is *a number* |  |
| rr:algemene_wet_bestuursrecht#termijn_startdatum | derived | residue | residue block r1 with the rule's YAML | the termijn startdatum is *a date* |  |
| rr:algemene_wet_bestuursrecht#termijn_einddatum | derived | residue | residue block r2 with the rule's YAML | the termijn einddatum is *a date* |  |
| rr:algemene_wet_bestuursrecht#not_is_excluded | derived | encoded | derived judgment -> a rule concluding a sentence | the rule not is excluded holds |  |

## Residue

- **rr:algemene_wet_bestuursrecht#termijn_startdatum** (derived) — residue block r1 with the rule's YAML; in the program: the termijn startdatum is *a date*. 
- **rr:algemene_wet_bestuursrecht#termijn_einddatum** (derived) — residue block r2 with the rule's YAML; in the program: the termijn einddatum is *a date*. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Gemeente_is_bestuursorgaan__A_orgaan_ | q_is_bestuursorgaan | pass |  |
| Provincie_is_bestuursorgaan__A_orgaan_ | q_is_bestuursorgaan | pass |  |
| Waterschap_is_bestuursorgaan__A_orgaan_ | q_is_bestuursorgaan | pass |  |
| Rijksorgaan_is_bestuursorgaan__A_orgaan_ | q_is_bestuursorgaan | pass |  |
| Openbaar_lichaam_is_bestuursorgaan__A_orgaan_ | q_is_bestuursorgaan | pass |  |
| APK_keuringsinstantie_is_bestuursorgaan__B_orgaan_ | q_is_bestuursorgaan | pass |  |
| Notaris_met_publieke_bevoegdheid_is_bestuursorgaan__B_orgaan_ | q_is_bestuursorgaan | pass |  |
| Stichting_met_wettelijke_toezichtstaak_is_bestuursorgaan__B_orgaan_ | q_is_bestuursorgaan | pass |  |
| Uitkeringsinstantie_met_70__overheidsfinanciering_is_bestuursorgaan | q_is_bestuursorgaan | pass |  |
| Uitkeringsinstantie_met_precies_66_67__financiering_is_bestuursorgaan | q_is_bestuursorgaan | pass |  |
| Uitkeringsinstantie_met_60__overheidsfinanciering_is_geen_bestuursorgaan | q_is_bestuursorgaan | pass |  |
| Uitkeringsinstantie_met_70__financiering_maar_eigen_criteria_is_geen_bestuursorgaan | q_is_bestuursorgaan | pass |  |
| Tweede_Kamer_is_geen_bestuursorgaan__volksvertegenwoordiging_ | q_is_bestuursorgaan | pass |  |
| Rechtbank_is_geen_bestuursorgaan__rechterlijk_orgaan_ | q_is_bestuursorgaan | pass |  |
| Nationale_Ombudsman_is_geen_bestuursorgaan__expliciet_uitgezonderd_ | q_is_bestuursorgaan | pass |  |
| Algemene_Rekenkamer_is_geen_bestuursorgaan__expliciet_uitgezonderd_ | q_is_bestuursorgaan | pass |  |
| Privaat_bedrijf_zonder_publieke_bevoegdheid_is_geen_bestuursorgaan | q_is_bestuursorgaan | pass |  |
| Organisatie_met_publieke_bevoegdheid_niet_bij_wet_is_geen_bestuursorgaan | q_is_bestuursorgaan | pass |  |
| ZBO_met_publieke_bevoegdheid_is_bestuursorgaan__B_orgaan_ | q_is_bestuursorgaan | pass |  |
| Havenbedrijf_Rotterdam_is_geen_bestuursorgaan__privatized_port_authority_ | q_is_bestuursorgaan | pass |  |
| Wetgevende_macht_is_geen_bestuursorgaan__lid_2_onder_a_ | q_exclusion_reason | pass |  |
| Wetgevende_macht_is_geen_bestuursorgaan__lid_2_onder_a_ | q_is_bestuursorgaan | pass |  |
| Raad_van_State_is_geen_bestuursorgaan__lid_2_onder_d_ | q_exclusion_reason | pass |  |
| Raad_van_State_is_geen_bestuursorgaan__lid_2_onder_d_ | q_is_bestuursorgaan | pass |  |
| Procureur_generaal_bij_de_Hoge_Raad_is_geen_bestuursorgaan__lid_2_onder_g_ | q_exclusion_reason | pass |  |
| Procureur_generaal_bij_de_Hoge_Raad_is_geen_bestuursorgaan__lid_2_onder_g_ | q_is_bestuursorgaan | pass |  |
| CTIVD_is_geen_bestuursorgaan__lid_2_onder_h_ | q_exclusion_reason | pass |  |
| CTIVD_is_geen_bestuursorgaan__lid_2_onder_h_ | q_is_bestuursorgaan | pass |  |
| TIB_is_geen_bestuursorgaan__lid_2_onder_i_ | q_exclusion_reason | pass |  |
| TIB_is_geen_bestuursorgaan__lid_2_onder_i_ | q_is_bestuursorgaan | pass |  |
| Uitgezonderd_orgaan_is_toch_bestuursorgaan_voor_ambtenarenrechtelijk_besluit_over_eigen_personeel__lid_3_ | q_is_bestuursorgaan | pass |  |
| Voor_het_leven_benoemde_ambtenaar_bij_de_Raad_van_State_blijft_uitgezonderd__lid_3_terug_uitzondering_ | q_is_bestuursorgaan | pass |  |


## Coverage of the law's feature files

The law's feature files state 34 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 32 (32 pass, 0 fail) and keeps 2 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 34 |
