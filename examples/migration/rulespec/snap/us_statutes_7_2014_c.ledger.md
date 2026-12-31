# Migration ledger: us_statutes_7_2014_c

Source: Axiom RuleSpec — sources/us/statutes/7/2014/e/2/B.yaml, sources/us/statutes/7/2014/e/2.yaml, sources/us/statutes/7/2014/e/6/A.yaml, sources/us/statutes/7/2014/c.yaml
Translator: LE2 migration/rulespec
Date: 2026-12-31
Source licence: CC-BY-4.0 (rulespec-us, Axiom Foundation)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 23 |
| approximated | 0 |
| residue | 0 |
| **total** | 23 |

Fidelity: **4 of 4** source test expectation(s) reproduced (100%).

**13 further expectation(s) are pending** (the engine does not reproduce this case of the test file (fail)): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| us:statutes/7/2014/e/2/B#snap_earned_income_deduction_rate | parameter | encoded | parameter -> a fact, cited | the snap earned income deduction rate is *a rate* |  |
| us:statutes/7/2014/e/2#snap_earned_income_subject_to_deduction | derived | encoded | derived value -> a rule, the formula's names as conditions | the snap earned income subject to deduction of *a household* is *an amount* |  |
| us:statutes/7/2014/e/2#snap_earned_income_deduction | derived | encoded | derived value -> a rule, the formula's names as conditions | the snap earned income deduction of *a household* is *an amount* |  |
| us:statutes/7/2014/e/6/A#snap_net_income_pre_shelter | derived | encoded | derived value -> a rule, the formula's names as conditions | the snap net income pre shelter of *a household* is *an amount* |  |
| us:statutes/7/2014/e/6/A#snap_net_income | derived | encoded | derived value -> a rule, the formula's names as conditions | the snap net income of *a household* is *an amount* |  |
| us:statutes/7/2014/c#snap_gross_income_excess_rate_over_poverty_line | parameter | encoded | parameter -> a fact, cited | the snap gross income excess rate over poverty line is *a rate* |  |
| us:statutes/7/2014/c#snap_income_standard_poverty_line_with_territory_cap | derived | encoded | derived value -> a rule, the formula's names as conditions | the snap income standard poverty line with territory cap of *a household* is *an amount* |  |
| us:statutes/7/2014/c#snap_net_income_exceeds_poverty_line | derived | encoded | derived judgment -> a rule concluding a sentence | the snap net income of *a household* exceeds poverty line |  |
| us:statutes/7/2014/c#household_fails_gross_income_standard | derived | encoded | derived judgment -> a rule concluding a sentence | *a household* fails gross income standard |  |
| us:statutes/7/2014/c#household_ineligible_to_participate_due_to_income_standards | derived | encoded | derived judgment -> a rule concluding a sentence | *a household* is household ineligible to participate due to income standards |  |
| input snap_countable_earned_income | input | encoded | a name no rule defines -> a fact the scenario states | the snap countable earned income of *a household* is *an amount* |  |
| input work_supplementation_earned_income | input | encoded | a name no rule defines -> a fact the scenario states | the work supplementation earned income of *a household* is *an amount* |  |
| input snap_monthly_household_income | input | encoded | a name no rule defines -> a fact the scenario states | the snap monthly household income of *a household* is *an amount* |  |
| input snap_standard_deduction | input | encoded | a name no rule defines -> a fact the scenario states | the snap standard deduction of *a household* is *an amount* |  |
| input dependent_care_deduction | input | encoded | a name no rule defines -> a fact the scenario states | the dependent care deduction of *a household* is *an amount* |  |
| input child_support_deduction | input | encoded | a name no rule defines -> a fact the scenario states | the child support deduction of *a household* is *an amount* |  |
| input medical_deduction | input | encoded | a name no rule defines -> a fact the scenario states | the medical deduction of *a household* is *an amount* |  |
| input snap_excess_shelter_deduction | input | encoded | a name no rule defines -> a fact the scenario states | the snap excess shelter deduction of *a household* is *an amount* |  |
| input household_is_in_virgin_islands_or_guam | input | encoded | a name no rule defines -> a fact the scenario states | *a household* is in virgin islands or guam |  |
| input poverty_line_under_42_usc_9902_2_for_household_area | input | encoded | a name no rule defines -> a fact the scenario states | the poverty line under 42 usc 9902 2 for household area of *a household* is *a code* |  |
| input poverty_line_under_42_usc_9902_2_for_forty_eight_contiguous_states_and_dc | input | encoded | a name no rule defines -> a fact the scenario states | the poverty line under 42 usc 9902 2 for forty eight contiguous states and dc of *a household* is *a value* |  |
| input household_includes_elderly_or_disabled_member | input | encoded | a name no rule defines -> a fact the scenario states | *a household* includes elderly or disabled member |  |
| input snap_total_gross_income | input | encoded | a name no rule defines -> a fact the scenario states | the snap total gross income of *a household* is *an amount* |  |

## Wording to review

2 sentence(s) have a place without a good name: it is called *a value* because the source's own name repeats a word of the sentence, or it still repeats one. The meaning is not affected; a better wording is a person's to give.

- `the snap monthly household income of *a household* is *an amount*`
- `the poverty line under 42 usc 9902 2 for household area of *a household* is *a code*`

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| elderly_or_disabled_member_removes_gross_income_standard_failure | q_household_fails_gross_income_standard | pass |  |
| elderly_or_disabled_member_removes_gross_income_standard_failure | q_household_ineligible_to_participate_due_to_income_standards | pass |  |
| elderly_or_disabled_member_removes_gross_income_standard_failure | q_snap_income_standard_poverty_line_with_territory_cap | pass |  |
| elderly_or_disabled_member_removes_gross_income_standard_failure | q_snap_net_income_exceeds_poverty_line | pass |  |

