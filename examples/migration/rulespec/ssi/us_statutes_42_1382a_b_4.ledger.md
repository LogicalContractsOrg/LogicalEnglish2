# Migration ledger: us_statutes_42_1382a_b_4

Source: Axiom RuleSpec — sources/us/statutes/42/1382a/b/4.yaml
Translator: LE2 migration/rulespec
Date: 2026-12-31
Source licence: CC-BY-4.0 (rulespec-us, Axiom Foundation)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 16 |
| approximated | 0 |
| residue | 0 |
| **total** | 16 |

Fidelity: **20 of 20** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| us:statutes/42/1382a/b/4#annual_earned_income_initial_exclusion_limit | parameter | encoded | parameter -> a fact, cited | the annual earned income initial exclusion limit is *an amount* |  |
| us:statutes/42/1382a/b/4#earned_income_remainder_exclusion_rate | parameter | encoded | parameter -> a fact, cited | the earned income remainder exclusion rate is *a rate* |  |
| us:statutes/42/1382a/b/4#blind_branch_earned_income_excluded | derived | encoded | derived value -> a rule, the formula's names as conditions | the blind branch earned income excluded of *a person* is *an amount* |  |
| us:statutes/42/1382a/b/4#blind_branch_earning_expenses_excluded | derived | encoded | derived value -> a rule, the formula's names as conditions | the blind branch earning expenses excluded of *a person* is *an amount* |  |
| us:statutes/42/1382a/b/4#blind_branch_self_support_plan_other_income_excluded | derived | encoded | derived value -> a rule, the formula's names as conditions | the blind branch self support plan other income excluded of *a person* is *an amount* |  |
| us:statutes/42/1382a/b/4#disabled_branch_earned_income_excluded | derived | encoded | derived value -> a rule, the formula's names as conditions | the disabled branch earned income excluded of *a person* is *an amount* |  |
| us:statutes/42/1382a/b/4#disabled_branch_self_support_plan_other_income_excluded | derived | encoded | derived value -> a rule, the formula's names as conditions | the disabled branch self support plan other income excluded of *a person* is *an amount* |  |
| us:statutes/42/1382a/b/4#age_sixty_five_branch_earned_income_excluded | derived | encoded | derived value -> a rule, the formula's names as conditions | the age sixty five branch earned income excluded of *a person* is *an amount* |  |
| input individual_or_spouse_satisfies_blind_branch_status_condition | input | encoded | a name no rule defines -> a fact the scenario states | the individual or spouse of *a person* satisfies blind branch status condition |  |
| input earned_income_not_excluded_by_preceding_paragraphs | input | encoded | a name no rule defines -> a fact the scenario states | the earned income not excluded by preceding paragraphs of *a person* is *an amount* |  |
| input expenses_reasonably_attributable_to_earning_income | input | encoded | a name no rule defines -> a fact the scenario states | the expenses reasonably attributable to earning income of *a person* is *an amount* |  |
| input individual_has_commissioner_approved_plan_for_achieving_self_support | input | encoded | a name no rule defines -> a fact the scenario states | the individual of *a person* has commissioner approved plan for achieving self support |  |
| input other_income_amount_necessary_for_fulfillment_of_self_support_plan | input | encoded | a name no rule defines -> a fact the scenario states | the other income amount necessary for fulfillment of self support plan of *a person* is *an amount* |  |
| input individual_or_spouse_satisfies_disabled_not_blind_branch_status_condition | input | encoded | a name no rule defines -> a fact the scenario states | the individual or spouse of *a person* satisfies disabled not blind branch status condition |  |
| input disability_work_expense_amount_necessary_and_within_commissioner_limits | input | encoded | a name no rule defines -> a fact the scenario states | the disability work expense amount necessary and within commissioner limits of *a person* is *an amount* |  |
| input individual_or_spouse_has_attained_age_sixty_five_and_is_not_included_under_subparagraph_a_or_b | input | encoded | a name no rule defines -> a fact the scenario states | the individual or spouse of *a person* has attained age sixty five and is not included under subparagraph_a or b |  |

## Wording to review

1 sentence(s) have a place without a good name: it is called *a value* because the source's own name repeats a word of the sentence, or it still repeats one. The meaning is not affected; a better wording is a person's to give.

- `the earned income remainder exclusion rate is *a value*`

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| blind_branch_excludes_initial_amount_remainder_expenses_and_pass_other_income | q_age_sixty_five_branch_earned_income_excluded | pass |  |
| blind_branch_excludes_initial_amount_remainder_expenses_and_pass_other_income | q_blind_branch_earned_income_excluded | pass |  |
| blind_branch_excludes_initial_amount_remainder_expenses_and_pass_other_income | q_blind_branch_earning_expenses_excluded | pass |  |
| blind_branch_excludes_initial_amount_remainder_expenses_and_pass_other_income | q_blind_branch_self_support_plan_other_income_excluded | pass |  |
| blind_branch_excludes_initial_amount_remainder_expenses_and_pass_other_income | q_disabled_branch_earned_income_excluded | pass |  |
| blind_branch_excludes_initial_amount_remainder_expenses_and_pass_other_income | q_disabled_branch_self_support_plan_other_income_excluded | pass |  |
| disabled_branch_excludes_initial_amount_work_expenses_and_half_remaining | q_age_sixty_five_branch_earned_income_excluded | pass |  |
| disabled_branch_excludes_initial_amount_work_expenses_and_half_remaining | q_blind_branch_earned_income_excluded | pass |  |
| disabled_branch_excludes_initial_amount_work_expenses_and_half_remaining | q_blind_branch_earning_expenses_excluded | pass |  |
| disabled_branch_excludes_initial_amount_work_expenses_and_half_remaining | q_blind_branch_self_support_plan_other_income_excluded | pass |  |
| disabled_branch_excludes_initial_amount_work_expenses_and_half_remaining | q_disabled_branch_earned_income_excluded | pass |  |
| disabled_branch_excludes_initial_amount_work_expenses_and_half_remaining | q_disabled_branch_self_support_plan_other_income_excluded | pass |  |
| age_sixty_five_branch_excludes_initial_amount_and_half_remainder | q_age_sixty_five_branch_earned_income_excluded | pass |  |
| age_sixty_five_branch_excludes_initial_amount_and_half_remainder | q_blind_branch_earned_income_excluded | pass |  |
| age_sixty_five_branch_excludes_initial_amount_and_half_remainder | q_blind_branch_earning_expenses_excluded | pass |  |
| age_sixty_five_branch_excludes_initial_amount_and_half_remainder | q_blind_branch_self_support_plan_other_income_excluded | pass |  |
| age_sixty_five_branch_excludes_initial_amount_and_half_remainder | q_disabled_branch_earned_income_excluded | pass |  |
| age_sixty_five_branch_excludes_initial_amount_and_half_remainder | q_disabled_branch_self_support_plan_other_income_excluded | pass |  |
| oracle_parameter_annual_earned_income_initial_exclusion_limit | q_annual_earned_income_initial_exclusion_limit | pass |  |
| oracle_parameter_earned_income_remainder_exclusion_rate | q_earned_income_remainder_exclusion_rate | pass |  |

