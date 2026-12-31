# Migration ledger: us_statutes_42_1382_b

Source: Axiom RuleSpec — sources/us/statutes/42/1382f/a.yaml, sources/us/statutes/42/1382/b.yaml
Translator: LE2 migration/rulespec
Date: 2026-12-31
Source licence: CC-BY-4.0 (rulespec-us, Axiom Foundation)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 24 |
| approximated | 2 |
| residue | 0 |
| **total** | 26 |

Fidelity: **6 of 6** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| us:statutes/42/1382f/a#annual_rounding_multiple | parameter | encoded | parameter -> a fact, cited | the annual rounding multiple is *an amount* |  |
| us:statutes/42/1382f/a#prior_rounding_carryover_increase | derived | encoded | derived value -> a rule, the formula's names as conditions | the prior rounding carryover increase of *a statutory dollar amount* is *an amount* |  |
| us:statutes/42/1382f/a#amount_after_paragraph_1_increase | derived | encoded | derived value -> a rule, the formula's names as conditions | the amount after paragraph 1 increase of *a statutory dollar amount* is *an amount* |  |
| us:statutes/42/1382f/a#subsection_a_applicable_increase_percentage | derived | encoded | derived value -> a rule, the formula's names as conditions | the subsection_a applicable increase percentage of *a statutory dollar amount* is *a rate* |  |
| us:statutes/42/1382f/a#amount_after_subsection_a_increase | derived | encoded | derived value -> a rule, the formula's names as conditions | the amount after subsection_a increase of *a statutory dollar amount* is *an amount* |  |
| us:statutes/42/1382f/a#prior_rounding_carryover_increase_for_section_1382_b_1_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | the prior rounding carryover increase for section 1382 b 1 amount of *a statutory dollar amount* is *an amount* |  |
| us:statutes/42/1382f/a#amount_determined_under_section_1382f_for_section_1382_b_1 | derived | encoded | derived value -> a rule, the formula's names as conditions | the amount determined under section 1382f for section 1382 b 1 of *a statutory dollar amount* is *an amount* |  |
| us:statutes/42/1382f/a#prior_rounding_carryover_increase_for_section_1382_b_2_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | the prior rounding carryover increase for section 1382 b 2 amount of *a statutory dollar amount* is *an amount* |  |
| us:statutes/42/1382f/a#amount_determined_under_section_1382f_for_section_1382_b_2 | derived | encoded | derived value -> a rule, the formula's names as conditions | the amount determined under section 1382f for section 1382 b 2 of *a statutory dollar amount* is *an amount* |  |
| us:statutes/42/1382/b#statutory_base_annual_rate_without_eligible_spouse | parameter | encoded | parameter -> a fact, cited | the statutory base annual rate without eligible spouse is *an amount* |  |
| us:statutes/42/1382/b#statutory_base_annual_rate_with_eligible_spouse | parameter | encoded | parameter -> a fact, cited | the statutory base annual rate with eligible spouse is *an amount* |  |
| us:statutes/42/1382/b#annual_benefit_without_eligible_spouse | derived | encoded | derived value -> a rule, the formula's names as conditions | the annual benefit without eligible spouse of *a person* is *an amount* |  |
| us:statutes/42/1382/b#annual_benefit_with_eligible_spouse | derived | encoded | derived value -> a rule, the formula's names as conditions | the annual benefit with eligible spouse of *a person* is *an amount* |  |
| input unrounded_dollar_amount_that_would_have_been_in_effect_for_month_but_for_prior_rounding | input | encoded | a name no rule defines -> a fact the scenario states | the unrounded dollar amount that would have been in effect for month but for prior rounding of *a statutory dollar amount* is *a number* |  |
| input dollar_amount_in_effect_for_month | input | encoded | a name no rule defines -> a fact the scenario states | the dollar amount in effect for month of *a statutory dollar amount* is *a number* |  |
| input subchapter_ii_increase_was_determined_on_wage_increase_percentage | input | encoded | a name no rule defines -> a fact the scenario states | the subchapter ii increase of *a statutory dollar amount* was determined on wage increase percentage |  |
| input subchapter_ii_benefit_increase_percentage_for_month | input | encoded | a name no rule defines -> a fact the scenario states | the subchapter ii benefit increase percentage for month of *a statutory dollar amount* is *a number* |  |
| input cpi_basis_subchapter_ii_increase_percentage_for_month | input | encoded | a name no rule defines -> a fact the scenario states | the cpi basis subchapter ii increase percentage for month of *a statutory dollar amount* is *a number* |  |
| input unrounded_section_1382_b_1_dollar_amount_that_would_have_been_in_effect_for_month_but_for_prior_rounding | input | encoded | a name no rule defines -> a fact the scenario states | the unrounded section 1382 b 1 dollar amount that would have been in effect for month but for prior rounding of *a statutory dollar amount* is *a number* |  |
| input section_1382_b_1_dollar_amount_in_effect_for_month | input | encoded | a name no rule defines -> a fact the scenario states | the section 1382 b 1 dollar amount in effect for month of *a statutory dollar amount* is *a number* |  |
| input unrounded_section_1382_b_2_dollar_amount_that_would_have_been_in_effect_for_month_but_for_prior_rounding | input | encoded | a name no rule defines -> a fact the scenario states | the unrounded section 1382 b 2 dollar amount that would have been in effect for month but for prior rounding of *a statutory dollar amount* is *a number* |  |
| input section_1382_b_2_dollar_amount_in_effect_for_month | input | encoded | a name no rule defines -> a fact the scenario states | the section 1382 b 2 dollar amount in effect for month of *a statutory dollar amount* is *a number* |  |
| input individual_income_not_excluded_pursuant_to_section_1382a_b | input | encoded | a name no rule defines -> a fact the scenario states | the individual income not excluded pursuant to section 1382a b of *a person* is *an amount* |  |
| input individual_and_spouse_income_not_excluded_pursuant_to_section_1382a_b | input | encoded | a name no rule defines -> a fact the scenario states | the individual and spouse income not excluded pursuant to section 1382a b of *a person* is *an amount* |  |
| amount_determined_under_section_1382f_for_section_1382_b_1 read by a rule of Person | entity | approximated | a value of StatutoryDollarAmount read for a Person: the engine evaluates it for the same identifier, and so does the twin | the amount determined under section 1382f for section 1382 b 1 of *a statutory dollar amount* is *an amount* |  |
| amount_determined_under_section_1382f_for_section_1382_b_2 read by a rule of Person | entity | approximated | a value of StatutoryDollarAmount read for a Person: the engine evaluates it for the same identifier, and so does the twin | the amount determined under section 1382f for section 1382 b 2 of *a statutory dollar amount* is *an amount* |  |

## Wording to review

12 sentence(s) have a place without a good name: it is called *a value* because the source's own name repeats a word of the sentence, or it still repeats one. The meaning is not affected; a better wording is a person's to give.

- `the amount after paragraph 1 increase of *a statutory dollar amount* is *an amount*`
- `the amount after subsection_a increase of *a statutory dollar amount* is *an amount*`
- `the prior rounding carryover increase for section 1382 b 1 amount of *a statutory dollar amount* is *an amount*`
- `the amount determined under section 1382f for section 1382 b 1 of *a statutory dollar amount* is *an amount*`
- `the prior rounding carryover increase for section 1382 b 2 amount of *a statutory dollar amount* is *an amount*`
- `the amount determined under section 1382f for section 1382 b 2 of *a statutory dollar amount* is *an amount*`
- `the unrounded dollar amount that would have been in effect for month but for prior rounding of *a statutory dollar amount* is *a number*`
- `the dollar amount in effect for month of *a statutory dollar amount* is *a number*`
- `the unrounded section 1382 b 1 dollar amount that would have been in effect for month but for prior rounding of *a statutory dollar amount* is *a number*`
- `the section 1382 b 1 dollar amount in effect for month of *a statutory dollar amount* is *a number*`
- `the unrounded section 1382 b 2 dollar amount that would have been in effect for month but for prior rounding of *a statutory dollar amount* is *a number*`
- `the section 1382 b 2 dollar amount in effect for month of *a statutory dollar amount* is *a number*`

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| base_rates_apply_when_section_1382f_amounts_are_lower | q_annual_benefit_with_eligible_spouse | pass |  |
| base_rates_apply_when_section_1382f_amounts_are_lower | q_annual_benefit_without_eligible_spouse | pass |  |
| section_1382f_amounts_apply_when_greater_than_statutory_base_rates | q_annual_benefit_with_eligible_spouse | pass |  |
| section_1382f_amounts_apply_when_greater_than_statutory_base_rates | q_annual_benefit_without_eligible_spouse | pass |  |
| income_reduction_cannot_make_payable_benefit_negative | q_annual_benefit_with_eligible_spouse | pass |  |
| income_reduction_cannot_make_payable_benefit_negative | q_annual_benefit_without_eligible_spouse | pass |  |

