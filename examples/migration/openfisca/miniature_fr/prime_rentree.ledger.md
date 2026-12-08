# Migration ledger: of_prime_rentree

Source: openfisca-france code (an upload) — sources/of/prime_rentree.yaml
Translator: LE2 migration/openfisca
Date: 2026-12-08

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 13 |
| approximated | 0 |
| residue | 0 |
| **total** | 13 |

Fidelity: **3 of 3** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| of:prime_rentree#member_of_foyer_fiscal | data_relation | encoded | data relation -> a two-place sentence the scenario states | rs_member_of_foyer_fiscal |  |
| of:prime_rentree#is_declarant_in_foyer_fiscal | input | encoded | input -> a fact the scenario states | rs_is_declarant_in_foyer_fiscal |  |
| of:prime_rentree#is_personne_a_charge_in_foyer_fiscal | input | encoded | input -> a fact the scenario states | rs_is_personne_a_charge_in_foyer_fiscal |  |
| of:prime_rentree#revenu_activite | input | encoded | input of each period -> a sentence with a place for the period, which the scenario states for every period the calculation reads | rs_revenu_activite |  |
| of:prime_rentree#age | derived | encoded | derived value -> a rule, the formula's names as conditions | rs_age |  |
| of:prime_rentree#montant_prime_rentree | parameter | encoded | parameter -> a fact, cited, 2 version(s) guarded by the calculation date | rs_montant_prime_rentree |  |
| of:prime_rentree#plafond_prime_rentree | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | rs_plafond_prime_rentree |  |
| of:prime_rentree#age_moins_de_18 | derived | encoded | derived judgment -> a rule concluding a sentence | rs_age_moins_de_18 |  |
| of:prime_rentree#contribution_du_membre_pour_prime_rentree | derived | encoded | derived value -> a rule, the formula's names as conditions | rs_contribution_du_membre_pour_prime_rentree |  |
| of:prime_rentree#contribution_du_membre_pour_prime_rentree_2 | derived | encoded | derived value -> a rule, the formula's names as conditions | rs_contribution_du_membre_pour_prime_rentree_2 |  |
| of:prime_rentree#contribution_du_membre_pour_prime_rentree_3 | derived | encoded | derived value -> a rule, the formula's names as conditions | rs_contribution_du_membre_pour_prime_rentree_3 |  |
| of:prime_rentree#contribution_du_membre_pour_prime_rentree_4 | derived | encoded | derived value -> a rule, the formula's names as conditions | rs_contribution_du_membre_pour_prime_rentree_4 |  |
| of:prime_rentree#prime_rentree | derived | encoded | derived value -> a rule, the formula's names as conditions | rs_prime_rentree |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Un_parent_seul_avec_un_enfant_à_charge_en_septembre_2024 | q_prime_rentree | pass |  |
| Un_couple_avec_deux_enfants_à_charge_dont_un_de_19_ans_en_septembre_2025 | q_prime_rentree | pass |  |
| Le_même_couple_au_dessus_du_plafond_en_septembre_2025 | q_prime_rentree | pass |  |

