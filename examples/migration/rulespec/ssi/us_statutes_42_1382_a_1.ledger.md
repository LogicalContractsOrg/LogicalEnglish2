# Migration ledger: us_statutes_42_1382_a_1

Source: Axiom RuleSpec — sources/us/statutes/42/1382c/a/1.yaml, sources/us/statutes/42/1382/a/3.yaml, sources/us/statutes/42/1382f/a.yaml, sources/us/statutes/42/1382/a/1.yaml
Translator: LE2 migration/rulespec
Date: 2026-12-31
Source licence: CC-BY-4.0 (rulespec-us, Axiom Foundation)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 41 |
| approximated | 1 |
| residue | 0 |
| **total** | 42 |

Fidelity: **5 of 5** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| us:statutes/42/1382c/a/1#aged_age_threshold_years | parameter | encoded | parameter -> a fact, cited | the aged age threshold years is *a number* |  |
| us:statutes/42/1382c/a/1#aged_blind_or_disabled_individual | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is aged blind or disabled individual |  |
| us:statutes/42/1382/a/3#resource_limit_amount_for_paragraph_1_B_i_and_paragraph_2_B | parameter | encoded | parameter -> a fact, cited, 6 version(s) guarded by the calculation date | the resource limit amount for paragraph 1 B i and paragraph 2 B is *an amount* |  |
| us:statutes/42/1382/a/3#resource_limit_amount_for_paragraph_1_B_ii | parameter | encoded | parameter -> a fact, cited, 6 version(s) guarded by the calculation date | the resource limit amount for paragraph 1 B ii is *an amount* |  |
| us:statutes/42/1382/a/3#couple_or_living_with_spouse_resource_limit | derived | encoded | derived value -> a rule, the formula's names as conditions | the couple or living with spouse resource limit of *a person* is *an amount* |  |
| us:statutes/42/1382/a/3#individual_no_spouse_resource_limit | derived | encoded | derived value -> a rule, the formula's names as conditions | the individual no spouse resource limit of *a person* is *an amount* |  |
| us:statutes/42/1382f/a#annual_rounding_multiple | parameter | encoded | parameter -> a fact, cited | the annual rounding multiple is *an amount* |  |
| us:statutes/42/1382f/a#prior_rounding_carryover_increase | derived | encoded | derived value -> a rule, the formula's names as conditions | the prior rounding carryover increase of *a statutory dollar amount* is *an amount* |  |
| us:statutes/42/1382f/a#amount_after_paragraph_1_increase | derived | encoded | derived value -> a rule, the formula's names as conditions | the amount after paragraph 1 increase of *a statutory dollar amount* is *an amount* |  |
| us:statutes/42/1382f/a#subsection_a_applicable_increase_percentage | derived | encoded | derived value -> a rule, the formula's names as conditions | the subsection_a applicable increase percentage of *a statutory dollar amount* is *a rate* |  |
| us:statutes/42/1382f/a#amount_after_subsection_a_increase | derived | encoded | derived value -> a rule, the formula's names as conditions | the amount after subsection_a increase of *a statutory dollar amount* is *an amount* |  |
| us:statutes/42/1382f/a#prior_rounding_carryover_increase_for_section_1382_b_1_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | the prior rounding carryover increase for section 1382 b 1 amount of *a statutory dollar amount* is *an amount* |  |
| us:statutes/42/1382f/a#amount_determined_under_section_1382f_for_section_1382_b_1 | derived | encoded | derived value -> a rule, the formula's names as conditions | the amount determined under section 1382f for section 1382 b 1 of *a statutory dollar amount* is *an amount* |  |
| us:statutes/42/1382f/a#prior_rounding_carryover_increase_for_section_1382_b_2_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | the prior rounding carryover increase for section 1382 b 2 amount of *a statutory dollar amount* is *an amount* |  |
| us:statutes/42/1382f/a#amount_determined_under_section_1382f_for_section_1382_b_2 | derived | encoded | derived value -> a rule, the formula's names as conditions | the amount determined under section 1382f for section 1382 b 2 of *a statutory dollar amount* is *an amount* |  |
| us:statutes/42/1382/a/1#individual_annual_income_base_limit | parameter | encoded | parameter -> a fact, cited | the individual annual income base limit is *an amount* |  |
| us:statutes/42/1382/a/1#applicable_individual_annual_income_limit | derived | encoded | derived value -> a rule, the formula's names as conditions | the applicable individual annual income limit of *a person* is *an amount* |  |
| us:statutes/42/1382/a/1#eligible_individual | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is eligible individual |  |
| input individual_age_years | input | encoded | a name no rule defines -> a fact the scenario states | the individual age years of *a person* is *a number* |  |
| input blind_as_determined_under_paragraph_2 | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is blind as determined under paragraph 2 |  |
| input disabled_as_determined_under_paragraph_3 | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is disabled as determined under paragraph 3 |  |
| input resident_of_united_states | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is resident of united states |  |
| input citizen_of_united_states | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is citizen of united states |  |
| input alien_lawfully_admitted_for_permanent_residence | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is alien lawfully admitted for permanent residence |  |
| input alien_otherwise_permanently_residing_in_united_states_under_color_of_law | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is alien otherwise permanently residing in united states under color of law |  |
| input alien_lawfully_present_due_to_section_1182_d_5_application | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is alien lawfully present due to section 1182 d 5 application |  |
| input child_citizen_of_united_states | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is child citizen of united states |  |
| input living_with_parent_member_of_armed_forces_assigned_to_permanent_duty_ashore_outside_united_states | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is living with parent member of armed forces assigned to permanent duty ashore outside united states |  |
| input unrounded_dollar_amount_that_would_have_been_in_effect_for_month_but_for_prior_rounding | input | encoded | a name no rule defines -> a fact the scenario states | the unrounded dollar amount that would have been in effect for month but for prior rounding of *a statutory dollar amount* is *a number* |  |
| input dollar_amount_in_effect_for_month | input | encoded | a name no rule defines -> a fact the scenario states | the dollar amount in effect for month of *a statutory dollar amount* is *a number* |  |
| input subchapter_ii_increase_was_determined_on_wage_increase_percentage | input | encoded | a name no rule defines -> a fact the scenario states | the subchapter ii increase of *a statutory dollar amount* was determined on wage increase percentage |  |
| input subchapter_ii_benefit_increase_percentage_for_month | input | encoded | a name no rule defines -> a fact the scenario states | the subchapter ii benefit increase percentage for month of *a statutory dollar amount* is *a number* |  |
| input cpi_basis_subchapter_ii_increase_percentage_for_month | input | encoded | a name no rule defines -> a fact the scenario states | the cpi basis subchapter ii increase percentage for month of *a statutory dollar amount* is *a number* |  |
| input unrounded_section_1382_b_1_dollar_amount_that_would_have_been_in_effect_for_month_but_for_prior_rounding | input | encoded | a name no rule defines -> a fact the scenario states | the unrounded section 1382 b 1 dollar amount that would have been in effect for month but for prior rounding of *a statutory dollar amount* is *a number* |  |
| input section_1382_b_1_dollar_amount_in_effect_for_month | input | encoded | a name no rule defines -> a fact the scenario states | the section 1382 b 1 dollar amount in effect for month of *a statutory dollar amount* is *a number* |  |
| input unrounded_section_1382_b_2_dollar_amount_that_would_have_been_in_effect_for_month_but_for_prior_rounding | input | encoded | a name no rule defines -> a fact the scenario states | the unrounded section 1382 b 2 dollar amount that would have been in effect for month but for prior rounding of *a statutory dollar amount* is *a number* |  |
| input section_1382_b_2_dollar_amount_in_effect_for_month | input | encoded | a name no rule defines -> a fact the scenario states | the section 1382 b 2 dollar amount in effect for month of *a statutory dollar amount* is *a number* |  |
| input individual_has_eligible_spouse | input | encoded | a name no rule defines -> a fact the scenario states | the individual of *a person* has eligible spouse |  |
| input annual_income_other_than_excluded_pursuant_to_section_1382a_b | input | encoded | a name no rule defines -> a fact the scenario states | the annual income other than excluded pursuant to section 1382a b of *a person* is *an amount* |  |
| input individual_has_spouse_with_whom_living | input | encoded | a name no rule defines -> a fact the scenario states | the individual of *a person* has spouse with whom living |  |
| input resources_other_than_excluded_pursuant_to_section_1382b_a | input | encoded | a name no rule defines -> a fact the scenario states | the resources other than excluded pursuant to section 1382b_a of *a person* is *an amount* |  |
| amount_after_subsection_a_increase read by a rule of Person | entity | approximated | a value of StatutoryDollarAmount read for a Person: the engine evaluates it for the same identifier, and so does the twin | the amount after subsection_a increase of *a statutory dollar amount* is *an amount* |  |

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
| aged_citizen_no_eligible_spouse_income_and_resources_within_limits_qualifies | q_applicable_individual_annual_income_limit | pass |  |
| aged_citizen_no_eligible_spouse_income_and_resources_within_limits_qualifies | q_eligible_individual | pass |  |
| individual_with_eligible_spouse_does_not_qualify | q_eligible_individual | pass |  |
| income_above_applicable_limit_does_not_qualify | q_eligible_individual | pass |  |
| living_with_spouse_uses_couple_resource_limit | q_eligible_individual | pass |  |

