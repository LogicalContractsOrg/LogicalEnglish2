# Migration ledger: us_statutes_7_2017_a

Source: Axiom RuleSpec — sources/us/statutes/7/2014/e/2/B.yaml, sources/us/statutes/7/2014/e/2.yaml, sources/us/statutes/7/2014/e/6/A.yaml, sources/us/policies/usda/snap/fy-2026-cola/maximum-allotments.yaml, sources/us/statutes/7/2017/a.yaml
Translator: LE2 migration/rulespec
Date: 2026-12-31
Source licence: CC-BY-4.0 (rulespec-us, Axiom Foundation)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 39 |
| approximated | 0 |
| residue | 0 |
| **total** | 39 |

Fidelity: **17 of 17** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| us:statutes/7/2014/e/2/B#snap_earned_income_deduction_rate | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | the snap earned income deduction rate is *a rate* |  |
| us:statutes/7/2014/e/2#snap_earned_income_subject_to_deduction | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the snap earned income subject to deduction of *a household* is *an amount* |  |
| us:statutes/7/2014/e/2#snap_earned_income_deduction | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the snap earned income deduction of *a household* is *an amount* |  |
| us:statutes/7/2014/e/6/A#snap_net_income_pre_shelter | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the snap net income pre shelter of *a household* is *an amount* |  |
| us:statutes/7/2014/e/6/A#snap_net_income | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the snap net income of *a household* is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/maximum-allotments#snap_maximum_allotment_table | parameter | encoded | indexed parameter -> one fact per row, 1 version(s) guarded by the calculation date | the snap maximum allotment table for *a household size* is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/maximum-allotments#snap_maximum_allotment_additional_member | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | the snap maximum allotment additional member is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/maximum-allotments#snap_maximum_allotment | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the snap maximum allotment of *a household* is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/maximum-allotments#snap_one_person_thrifty_food_plan_cost | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the snap one person thrifty food plan cost of *a household* is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/maximum-allotments#snap_maximum_allotment_alaska_urban_table | parameter | encoded | indexed parameter -> one fact per row, 1 version(s) guarded by the calculation date | the snap maximum allotment alaska urban table for *a household size* is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/maximum-allotments#snap_maximum_allotment_alaska_urban_additional_member | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | the snap maximum allotment alaska urban additional member is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/maximum-allotments#snap_maximum_allotment_alaska_rural_1_table | parameter | encoded | indexed parameter -> one fact per row, 1 version(s) guarded by the calculation date | the snap maximum allotment alaska rural 1 table for *a household size* is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/maximum-allotments#snap_maximum_allotment_alaska_rural_1_additional_member | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | the snap maximum allotment alaska rural 1 additional member is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/maximum-allotments#snap_maximum_allotment_alaska_rural_2_table | parameter | encoded | indexed parameter -> one fact per row, 1 version(s) guarded by the calculation date | the snap maximum allotment alaska rural 2 table for *a household size* is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/maximum-allotments#snap_maximum_allotment_alaska_rural_2_additional_member | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | the snap maximum allotment alaska rural 2 additional member is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/maximum-allotments#snap_maximum_allotment_guam_table | parameter | encoded | indexed parameter -> one fact per row, 1 version(s) guarded by the calculation date | the snap maximum allotment guam table for *a household size* is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/maximum-allotments#snap_maximum_allotment_guam_additional_member | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | the snap maximum allotment guam additional member is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/maximum-allotments#snap_maximum_allotment_hawaii_table | parameter | encoded | indexed parameter -> one fact per row, 1 version(s) guarded by the calculation date | the snap maximum allotment hawaii table for *a household size* is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/maximum-allotments#snap_maximum_allotment_hawaii_additional_member | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | the snap maximum allotment hawaii additional member is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/maximum-allotments#snap_maximum_allotment_virgin_islands_table | parameter | encoded | indexed parameter -> one fact per row, 1 version(s) guarded by the calculation date | the snap maximum allotment virgin islands table for *a household size* is *an amount* |  |
| us:policies/usda/snap/fy-2026-cola/maximum-allotments#snap_maximum_allotment_virgin_islands_additional_member | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | the snap maximum allotment virgin islands additional member is *an amount* |  |
| us:statutes/7/2017/a#snap_household_food_contribution_rate | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | the snap household food contribution rate is *a rate* |  |
| us:statutes/7/2017/a#snap_minimum_allotment_rate | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | the snap minimum allotment rate is *a rate* |  |
| us:statutes/7/2017/a#snap_minimum_allotment_household_size_limit | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | the snap minimum allotment household size limit is *a number* |  |
| us:statutes/7/2017/a#snap_net_income_for_allotment | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the snap net income for allotment of *a household* is *an amount* |  |
| us:statutes/7/2017/a#snap_household_food_contribution | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the snap household food contribution of *a household* is *an amount* |  |
| us:statutes/7/2017/a#snap_allotment_before_minimum | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the snap allotment before minimum of *a household* is *an amount* |  |
| us:statutes/7/2017/a#snap_minimum_monthly_allotment | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the snap minimum monthly allotment of *a household* is *an amount* |  |
| us:statutes/7/2017/a#snap_regular_month_allotment | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the snap regular month allotment of *a household* is *an amount* |  |
| input snap_countable_earned_income | input | encoded | a name no rule defines -> a fact the scenario states | the snap countable earned income of *a household* is *an amount* |  |
| input work_supplementation_earned_income | input | encoded | a name no rule defines -> a fact the scenario states | the work supplementation earned income of *a household* is *an amount* |  |
| input snap_monthly_household_income | input | encoded | a name no rule defines -> a fact the scenario states | the snap monthly household income of *a household* is *an amount* |  |
| input snap_standard_deduction | input | encoded | a name no rule defines -> a fact the scenario states | the snap standard deduction of *a household* is *an amount* |  |
| input dependent_care_deduction | input | encoded | a name no rule defines -> a fact the scenario states | the dependent care deduction of *a household* is *an amount* |  |
| input child_support_deduction | input | encoded | a name no rule defines -> a fact the scenario states | the child support deduction of *a household* is *an amount* |  |
| input medical_deduction | input | encoded | a name no rule defines -> a fact the scenario states | the medical deduction of *a household* is *an amount* |  |
| input snap_excess_shelter_deduction | input | encoded | a name no rule defines -> a fact the scenario states | the snap excess shelter deduction of *a household* is *an amount* |  |
| input household_size | input | encoded | a name no rule defines -> a fact the scenario states | the household size of *a household* is *a number* |  |
| input snap_eligible | input | encoded | a name no rule defines -> a fact the scenario states | *a household* is snap eligible |  |

## Wording to review

2 sentence(s) have a place without a good name: it is called *a value* because the source's own name repeats a word of the sentence, or it still repeats one. The meaning is not affected; a better wording is a person's to give.

- `the snap household food contribution of *a household* is *an amount*`
- `the snap monthly household income of *a household* is *an amount*`

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| one_person_eligible_household_receives_thrifty_food_plan_less_thirty_percent_income | q_snap_allotment_before_minimum | pass |  |
| one_person_eligible_household_receives_thrifty_food_plan_less_thirty_percent_income | q_snap_household_food_contribution | pass |  |
| one_person_eligible_household_receives_thrifty_food_plan_less_thirty_percent_income | q_snap_household_food_contribution_rate | pass |  |
| one_person_eligible_household_receives_thrifty_food_plan_less_thirty_percent_income | q_snap_minimum_allotment_household_size_limit | pass |  |
| one_person_eligible_household_receives_thrifty_food_plan_less_thirty_percent_income | q_snap_minimum_allotment_rate | pass |  |
| one_person_eligible_household_receives_thrifty_food_plan_less_thirty_percent_income | q_snap_minimum_monthly_allotment | pass |  |
| one_person_eligible_household_receives_thrifty_food_plan_less_thirty_percent_income | q_snap_net_income_for_allotment | pass |  |
| one_person_eligible_household_receives_thrifty_food_plan_less_thirty_percent_income | q_snap_regular_month_allotment | pass |  |
| two_person_eligible_household_receives_minimum_allotment_when_income_reduction_exceeds_plan_cost | q_snap_allotment_before_minimum | pass |  |
| two_person_eligible_household_receives_minimum_allotment_when_income_reduction_exceeds_plan_cost | q_snap_household_food_contribution | pass |  |
| two_person_eligible_household_receives_minimum_allotment_when_income_reduction_exceeds_plan_cost | q_snap_minimum_monthly_allotment | pass |  |
| two_person_eligible_household_receives_minimum_allotment_when_income_reduction_exceeds_plan_cost | q_snap_net_income_for_allotment | pass |  |
| two_person_eligible_household_receives_minimum_allotment_when_income_reduction_exceeds_plan_cost | q_snap_regular_month_allotment | pass |  |
| three_person_household_has_no_minimum_allotment_under_proviso | q_snap_allotment_before_minimum | pass |  |
| three_person_household_has_no_minimum_allotment_under_proviso | q_snap_minimum_monthly_allotment | pass |  |
| three_person_household_has_no_minimum_allotment_under_proviso | q_snap_regular_month_allotment | pass |  |
| household_not_certified_eligible_receives_no_regular_month_allotment | q_snap_regular_month_allotment | pass |  |

