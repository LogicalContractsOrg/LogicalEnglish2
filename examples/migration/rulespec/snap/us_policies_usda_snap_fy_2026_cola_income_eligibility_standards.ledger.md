# Migration ledger: us_policies_usda_snap_fy_2026_cola_income_eligibility_standards

Source: Axiom RuleSpec — sources/us/policies/usda/snap/fy-2026-cola/income-eligibility-standards.yaml
Translator: LE2 migration/rulespec
Date: 2026-12-12
Source licence: CC-BY-4.0 (rulespec-us, Axiom Foundation)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 10 |
| approximated | 0 |
| residue | 0 |
| **total** | 10 |

Fidelity: **9 of 9** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| us:policies/usda/snap/fy-2026-cola/income-eligibility-standards#snap_net_income_limit_100_percent_fpl_48_states_dc_table | parameter | encoded | indexed parameter -> one fact per row | the snap net income limit 100 percent fpl 48 states dc table for *a household size* is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/income-eligibility-standards#snap_net_income_limit_100_percent_fpl_48_states_dc_additional_member | parameter | encoded | parameter -> a fact, cited | the snap net income limit 100 percent fpl 48 states dc additional member is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/income-eligibility-standards#snap_net_income_limit_100_percent_fpl_48_states_dc | derived | encoded | derived value -> a rule, the formula's names as conditions | the snap net income limit 100 percent fpl 48 states dc of *a household* is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/income-eligibility-standards#snap_gross_income_limit_130_percent_fpl_48_states_dc_table | parameter | encoded | indexed parameter -> one fact per row | the snap gross income limit 130 percent fpl 48 states dc table for *a household size* is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/income-eligibility-standards#snap_gross_income_limit_130_percent_fpl_48_states_dc_additional_member | parameter | encoded | parameter -> a fact, cited | the snap gross income limit 130 percent fpl 48 states dc additional member is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/income-eligibility-standards#snap_gross_income_limit_130_percent_fpl_48_states_dc | derived | encoded | derived value -> a rule, the formula's names as conditions | the snap gross income limit 130 percent fpl 48 states dc of *a household* is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/income-eligibility-standards#snap_gross_income_limit_165_percent_fpl_48_states_dc_table | parameter | encoded | indexed parameter -> one fact per row | the snap gross income limit 165 percent fpl 48 states dc table for *a household size* is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/income-eligibility-standards#snap_gross_income_limit_165_percent_fpl_48_states_dc_additional_member | parameter | encoded | parameter -> a fact, cited | the snap gross income limit 165 percent fpl 48 states dc additional member is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/income-eligibility-standards#snap_gross_income_limit_165_percent_fpl_48_states_dc | derived | encoded | derived value -> a rule, the formula's names as conditions | the snap gross income limit 165 percent fpl 48 states dc of *a household* is *an amount* |  |
| input household_size | input | encoded | a name no rule defines -> a fact the scenario states | the household size of *a household* is *a number* |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| income_standards_for_one_person_household | q_snap_gross_income_limit_130_percent_fpl_48_states_dc | pass |  |
| income_standards_for_one_person_household | q_snap_gross_income_limit_165_percent_fpl_48_states_dc | pass |  |
| income_standards_for_one_person_household | q_snap_net_income_limit_100_percent_fpl_48_states_dc | pass |  |
| income_standards_for_eight_person_household | q_snap_gross_income_limit_130_percent_fpl_48_states_dc | pass |  |
| income_standards_for_eight_person_household | q_snap_gross_income_limit_165_percent_fpl_48_states_dc | pass |  |
| income_standards_for_eight_person_household | q_snap_net_income_limit_100_percent_fpl_48_states_dc | pass |  |
| income_standards_add_each_additional_person | q_snap_gross_income_limit_130_percent_fpl_48_states_dc | pass |  |
| income_standards_add_each_additional_person | q_snap_gross_income_limit_165_percent_fpl_48_states_dc | pass |  |
| income_standards_add_each_additional_person | q_snap_net_income_limit_100_percent_fpl_48_states_dc | pass |  |

