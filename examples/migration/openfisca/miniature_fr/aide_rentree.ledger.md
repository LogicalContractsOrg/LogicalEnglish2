# Migration ledger: of_aide_rentree

Source: openfisca-france code (an upload) — sources/of/aide_rentree.yaml
Translator: LE2 migration/openfisca
Date: 2026-12-08

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 12 |
| approximated | 0 |
| residue | 0 |
| **total** | 12 |

Fidelity: **3 of 3** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| of:aide_rentree#member_of_famille | data_relation | encoded | data relation -> a two-place sentence the scenario states | rs_member_of_famille |  |
| of:aide_rentree#is_enfant_in_famille | input | encoded | input -> a fact the scenario states | rs_is_enfant_in_famille |  |
| of:aide_rentree#is_parent_in_famille | input | encoded | input -> a fact the scenario states | rs_is_parent_in_famille |  |
| of:aide_rentree#revenu_activite | input | encoded | input of each period -> a sentence with a place for the period, which the scenario states for every period the calculation reads | rs_revenu_activite |  |
| of:aide_rentree#age | derived | encoded | derived value -> a rule, the formula's names as conditions | rs_age |  |
| of:aide_rentree#prestations_aide_rentree_plafond_ressources | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | rs_prestations_aide_rentree_plafond_ressources |  |
| of:aide_rentree#prestations_aide_rentree_montant_par_enfant | parameter | encoded | parameter -> a fact, cited, 2 version(s) guarded by the calculation date | rs_prestations_aide_rentree_montant_par_enfant |  |
| of:aide_rentree#age_below_18 | derived | encoded | derived judgment -> a rule concluding a sentence | rs_age_below_18 |  |
| of:aide_rentree#aide_rentree | derived | encoded | derived value -> a rule, the formula's names as conditions | rs_aide_rentree |  |
| of:aide_rentree#counts_for_aide_rentree_3 | derived | encoded | derived judgment -> a rule concluding a sentence | rs_counts_for_aide_rentree_3 |  |
| of:aide_rentree#member_part_of_aide_rentree | derived | encoded | derived value -> a rule, the formula's names as conditions | rs_member_part_of_aide_rentree |  |
| of:aide_rentree#member_part_of_aide_rentree_2 | derived | encoded | derived value -> a rule, the formula's names as conditions | rs_member_part_of_aide_rentree_2 |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Un_parent_seul_avec_un_enfant_en_septembre_2024 | q_aide_rentree | pass |  |
| Un_couple_avec_deux_enfants_dont_un_de_19_ans_en_septembre_2025 | q_aide_rentree | pass |  |
| Le_même_couple_au_dessus_du_plafond_en_septembre_2025 | q_aide_rentree | pass |  |

