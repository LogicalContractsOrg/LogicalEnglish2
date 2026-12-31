# Migration ledger: us_statutes_42_1382_e_1

Source: Axiom RuleSpec — sources/us/statutes/42/1382f/a.yaml, sources/us/statutes/42/1382/b.yaml, sources/us/statutes/42/1382/e/1.yaml
Translator: LE2 migration/rulespec
Date: 2026-12-31
Source licence: CC-BY-4.0 (rulespec-us, Axiom Foundation)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 70 |
| approximated | 2 |
| residue | 0 |
| **total** | 72 |

Fidelity: **20 of 20** source test expectation(s) reproduced (100%).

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
| us:statutes/42/1382/e/1#medical_facility_individual_annual_rate_cap | parameter | encoded | parameter -> a fact, cited | the medical facility individual annual rate cap is *an amount* |  |
| us:statutes/42/1382/e/1#medical_facility_couple_both_in_facility_annual_rate_cap | parameter | encoded | parameter -> a fact, cited | the medical facility couple both in facility annual rate cap is *an amount* |  |
| us:statutes/42/1382/e/1#publicly_operated_community_residence_resident_limit | parameter | encoded | parameter -> a fact, cited | the publicly operated community residence resident limit is *a number* |  |
| us:statutes/42/1382/e/1#emergency_shelter_eligibility_month_limit | parameter | encoded | parameter -> a fact, cited | the emergency shelter eligibility month limit is *a number* |  |
| us:statutes/42/1382/e/1#emergency_shelter_lookback_period_months | parameter | encoded | parameter -> a fact, cited | the emergency shelter lookback period months is *a number* |  |
| us:statutes/42/1382/e/1#temporary_institutionalization_month_limit | parameter | encoded | parameter -> a fact, cited | the temporary institutionalization month limit is *a number* |  |
| us:statutes/42/1382/e/1#timely_inmate_reporting_payment_amount | parameter | encoded | parameter -> a fact, cited | the timely inmate reporting payment amount is *an amount* |  |
| us:statutes/42/1382/e/1#later_inmate_reporting_payment_amount | parameter | encoded | parameter -> a fact, cited | the later inmate reporting payment amount is *an amount* |  |
| us:statutes/42/1382/e/1#timely_inmate_reporting_deadline_days | parameter | encoded | parameter -> a fact, cited | the timely inmate reporting deadline days is *a number* |  |
| us:statutes/42/1382/e/1#later_inmate_reporting_deadline_days | parameter | encoded | parameter -> a fact, cited | the later inmate reporting deadline days is *a number* |  |
| us:statutes/42/1382/e/1#duplicate_reporting_payment_reduction_rate | parameter | encoded | parameter -> a fact, cited | the duplicate reporting payment reduction rate is *a rate* |  |
| us:statutes/42/1382/e/1#qualifying_publicly_operated_community_residence | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is qualifying publicly operated community residence |  |
| us:statutes/42/1382/e/1#inmate_of_public_institution_for_subparagraph_a | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is inmate of public institution for subparagraph_a |  |
| us:statutes/42/1382/e/1#public_emergency_shelter_eligibility_exception_applies | derived | encoded | derived judgment -> a rule concluding a sentence | the public emergency shelter eligibility exception of *a person* applies |  |
| us:statutes/42/1382/e/1#retained_benefit_institutional_month_eligibility_applies | derived | encoded | derived judgment -> a rule concluding a sentence | the retained benefit institutional month eligibility of *a person* applies |  |
| us:statutes/42/1382/e/1#temporary_institutionalization_exception_applies | derived | encoded | derived judgment -> a rule concluding a sentence | the temporary institutionalization exception of *a person* applies |  |
| us:statutes/42/1382/e/1#public_institution_inmate_ineligible_for_month | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is public institution inmate ineligible for month |  |
| us:statutes/42/1382/e/1#medical_facility_annual_benefit_payable | derived | encoded | derived value -> a rule, the formula's names as conditions | the medical facility annual benefit payable of *a person* is *an amount* |  |
| us:statutes/42/1382/e/1#not_treated_as_eligible_under_section_1382h_for_subparagraph_e_preceding_month_test | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is not treated as eligible under section 1382h for subparagraph e preceding month test |  |
| us:statutes/42/1382/e/1#temporary_institutionalization_benefit_payable_at_prior_month_rate | derived | encoded | derived value -> a rule, the formula's names as conditions | the temporary institutionalization benefit payable at prior month rate of *a person* is *an amount* |  |
| us:statutes/42/1382/e/1#inmate_reporting_payment_to_institution | derived | encoded | derived value -> a rule, the formula's names as conditions | the inmate reporting payment to institution of *a person* is *an amount* |  |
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
| input residence_is_publicly_operated_community_residence | input | encoded | a name no rule defines -> a fact the scenario states | the residence of *a person* is publicly operated community residence |  |
| input residence_number_of_residents | input | encoded | a name no rule defines -> a fact the scenario states | the residence number of residents of *a person* is *a number* |  |
| input person_is_inmate_of_public_institution_throughout_month | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is inmate of public institution throughout month |  |
| input person_is_resident_of_public_emergency_shelter_for_homeless_throughout_month | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is resident of public emergency shelter for homeless throughout month |  |
| input months_eligible_by_reason_of_public_emergency_shelter_in_current_nine_month_period | input | encoded | a name no rule defines -> a fact the scenario states | the months eligible by reason of public emergency shelter in current nine month period of *a person* is *a number* |  |
| input person_is_inmate_of_public_institution_primarily_for_medical_or_psychiatric_care_throughout_month | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is inmate of public institution primarily for medical or psychiatric care throughout month |  |
| input person_is_in_medical_treatment_facility_throughout_month | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is in medical treatment facility throughout month |  |
| input person_was_eligible_under_section_1382h_a_or_b_for_preceding_month | input | encoded | a name no rule defines -> a fact the scenario states | *a person* was eligible under section 1382h_a or b for preceding month |  |
| input institution_or_facility_agreement_permits_retention_of_benefit_payable_by_reason_of_subparagraph_e | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is institution or facility agreement permits retention of benefit payable by reason of subparagraph e |  |
| input month_is_initial_or_succeeding_month_for_continuing_subparagraph_e_institution_or_facility_status | input | encoded | a name no rule defines -> a fact the scenario states | the month of *a person* is initial or succeeding month for continuing subparagraph e institution or facility status |  |
| input person_is_in_medical_treatment_facility_receiving_medicaid_or_child_private_health_insurance_payments_throughout_month | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is in medical treatment facility receiving medicaid or child private health insurance payments throughout month |  |
| input physician_certifies_stay_likely_not_to_exceed_temporary_institutionalization_month_limit | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is physician certifies stay likely not to exceed temporary institutionalization month limit |  |
| input month_number_in_continuous_institutionalization_period | input | encoded | a name no rule defines -> a fact the scenario states | the month number in continuous institutionalization period of *a person* is *a number* |  |
| input person_needs_to_maintain_home_or_living_arrangement_expenses_for_return | input | encoded | a name no rule defines -> a fact the scenario states | *a person* needs to maintain home or living arrangement expenses for return |  |
| input person_is_in_medical_treatment_facility_receiving_payments_under_subparagraph_b_throughout_month | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is in medical treatment facility receiving payments under subparagraph b throughout month |  |
| input individual_has_eligible_spouse | input | encoded | a name no rule defines -> a fact the scenario states | the individual of *a person* has eligible spouse |  |
| input spouse_is_in_medical_treatment_facility_throughout_month | input | encoded | a name no rule defines -> a fact the scenario states | the spouse of *a person* is in medical treatment facility throughout month |  |
| input combined_income_not_excluded_pursuant_to_section_1382a_b | input | encoded | a name no rule defines -> a fact the scenario states | the combined income not excluded pursuant to section 1382a b of *a person* is *an amount* |  |
| input spouse_income_not_excluded_pursuant_to_section_1382a_b | input | encoded | a name no rule defines -> a fact the scenario states | the spouse income not excluded pursuant to section 1382a b of *a person* is *an amount* |  |
| input benefit_rate_applicable_in_month_prior_to_first_full_month_in_institution_or_facility | input | encoded | a name no rule defines -> a fact the scenario states | the benefit rate applicable in month prior to first full month in institution or facility of *a person* is *a number* |  |
| input institution_has_agreement_to_report_inmates_to_commissioner | input | encoded | a name no rule defines -> a fact the scenario states | the institution of *a person* has agreement to report inmates to commissioner |  |
| input individual_received_benefit_under_this_subchapter_for_month_preceding_first_full_month_of_confinement | input | encoded | a name no rule defines -> a fact the scenario states | the individual of *a person* received benefit under this subchapter for month preceding first full month of confinement |  |
| input commissioner_determines_individual_ineligible_by_reason_of_confinement_based_on_institution_information | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is commissioner determines individual ineligible by reason of confinement based on institution information |  |
| input days_after_inmate_entry_when_information_furnished | input | encoded | a name no rule defines -> a fact the scenario states | the days after inmate entry when information furnished of *a person* is *a number* |  |
| input commissioner_also_required_to_pay_institution_under_section_402_x_3_B_for_same_individual | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is commissioner also required to pay institution under section 402 x 3 B for same individual |  |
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
| public_institution_inmate_is_ineligible_absent_exceptions | q_inmate_of_public_institution_for_subparagraph_a | pass |  |
| public_institution_inmate_is_ineligible_absent_exceptions | q_public_emergency_shelter_eligibility_exception_applies | pass |  |
| public_institution_inmate_is_ineligible_absent_exceptions | q_public_institution_inmate_ineligible_for_month | pass |  |
| public_institution_inmate_is_ineligible_absent_exceptions | q_qualifying_publicly_operated_community_residence | pass |  |
| public_institution_inmate_is_ineligible_absent_exceptions | q_retained_benefit_institutional_month_eligibility_applies | pass |  |
| public_institution_inmate_is_ineligible_absent_exceptions | q_temporary_institutionalization_exception_applies | pass |  |
| public_emergency_shelter_exception_blocks_public_institution_ineligibility | q_public_emergency_shelter_eligibility_exception_applies | pass |  |
| public_emergency_shelter_exception_blocks_public_institution_ineligibility | q_public_institution_inmate_ineligible_for_month | pass |  |
| medical_facility_couple_one_spouse_in_facility_amount | q_medical_facility_annual_benefit_payable | pass |  |
| medical_facility_couple_one_spouse_in_facility_amount | q_retained_benefit_institutional_month_eligibility_applies | pass |  |
| medical_facility_couple_one_spouse_in_facility_amount | q_temporary_institutionalization_exception_applies | pass |  |
| timely_inmate_reporting_payment_reduced_for_duplicate_agreement | q_inmate_reporting_payment_to_institution | pass |  |
| auto_zero_medical_facility_annual_benefit_payable | q_medical_facility_annual_benefit_payable | pass |  |
| auto_zero_temporary_institutionalization_benefit_payable_at_prior_month_rate | q_temporary_institutionalization_benefit_payable_at_prior_month_rate | pass |  |
| auto_zero_inmate_reporting_payment_to_institution | q_inmate_reporting_payment_to_institution | pass |  |
| auto_output_not_treated_as_eligible_under_section_1382h_for_subparagraph_e_preceding_month_test | q_not_treated_as_eligible_under_section_1382h_for_subparagraph_e_preceding_month_test | pass |  |
| auto_positive_qualifying_publicly_operated_community_residence | q_qualifying_publicly_operated_community_residence | pass |  |
| auto_positive_retained_benefit_institutional_month_eligibility_applies | q_retained_benefit_institutional_month_eligibility_applies | pass |  |
| auto_positive_temporary_institutionalization_exception_applies | q_temporary_institutionalization_exception_applies | pass |  |
| auto_positive_not_treated_as_eligible_under_section_1382h_for_subparagraph_e_preceding_month_test | q_not_treated_as_eligible_under_section_1382h_for_subparagraph_e_preceding_month_test | pass |  |

