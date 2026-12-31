# Migration ledger: us_statutes_7_2014_e_6_a

Source: Axiom RuleSpec — sources/us/statutes/7/2014/e/2/B.yaml, sources/us/statutes/7/2014/e/2.yaml, sources/us/statutes/7/2014/e/6/A.yaml
Translator: LE2 migration/rulespec
Date: 2026-12-31
Source licence: CC-BY-4.0 (rulespec-us, Axiom Foundation)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 13 |
| approximated | 0 |
| residue | 0 |
| **total** | 13 |

Fidelity: **4 of 4** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| us:statutes/7/2014/e/2/B#snap_earned_income_deduction_rate | parameter | encoded | parameter -> a fact, cited | the snap earned income deduction rate is *a rate* |  |
| us:statutes/7/2014/e/2#snap_earned_income_subject_to_deduction | derived | encoded | derived value -> a rule, the formula's names as conditions | the snap earned income subject to deduction of *a household* is *an amount* |  |
| us:statutes/7/2014/e/2#snap_earned_income_deduction | derived | encoded | derived value -> a rule, the formula's names as conditions | the snap earned income deduction of *a household* is *an amount* |  |
| us:statutes/7/2014/e/6/A#snap_net_income_pre_shelter | derived | encoded | derived value -> a rule, the formula's names as conditions | the snap net income pre shelter of *a household* is *an amount* |  |
| us:statutes/7/2014/e/6/A#snap_net_income | derived | encoded | derived value -> a rule, the formula's names as conditions | the snap net income of *a household* is *an amount* |  |
| input snap_countable_earned_income | input | encoded | a name no rule defines -> a fact the scenario states | the snap countable earned income of *a household* is *an amount* |  |
| input work_supplementation_earned_income | input | encoded | a name no rule defines -> a fact the scenario states | the work supplementation earned income of *a household* is *an amount* |  |
| input snap_monthly_household_income | input | encoded | a name no rule defines -> a fact the scenario states | the snap monthly household income of *a household* is *an amount* |  |
| input snap_standard_deduction | input | encoded | a name no rule defines -> a fact the scenario states | the snap standard deduction of *a household* is *an amount* |  |
| input dependent_care_deduction | input | encoded | a name no rule defines -> a fact the scenario states | the dependent care deduction of *a household* is *an amount* |  |
| input child_support_deduction | input | encoded | a name no rule defines -> a fact the scenario states | the child support deduction of *a household* is *an amount* |  |
| input medical_deduction | input | encoded | a name no rule defines -> a fact the scenario states | the medical deduction of *a household* is *an amount* |  |
| input snap_excess_shelter_deduction | input | encoded | a name no rule defines -> a fact the scenario states | the snap excess shelter deduction of *a household* is *an amount* |  |

## Wording to review

1 sentence(s) have a place without a good name: it is called *a value* because the source's own name repeats a word of the sentence, or it still repeats one. The meaning is not affected; a better wording is a person's to give.

- `the snap monthly household income of *a household* is *an amount*`

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| pre_shelter_net_income_subtracts_applicable_non_shelter_deductions | q_snap_net_income | pass |  |
| pre_shelter_net_income_subtracts_applicable_non_shelter_deductions | q_snap_net_income_pre_shelter | pass |  |
| deductions_cannot_reduce_snap_net_income_below_zero | q_snap_net_income | pass |  |
| deductions_cannot_reduce_snap_net_income_below_zero | q_snap_net_income_pre_shelter | pass |  |

