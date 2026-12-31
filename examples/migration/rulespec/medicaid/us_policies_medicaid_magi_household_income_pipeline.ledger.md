# Migration ledger: us_policies_medicaid_magi_household_income_pipeline

Source: Axiom RuleSpec — sources/us/regulations/42-cfr/435/603/e.yaml, sources/us/regulations/42-cfr/435/603/d.yaml, sources/us/regulations/42-cfr/435/603/f.yaml, sources/us/regulations/42-cfr/435/603/h.yaml, sources/us/regulations/42-cfr/435/603/i.yaml, sources/us/regulations/42-cfr/435/119.yaml, sources/us/statutes/26/36B/b.yaml, sources/us/policies/medicaid/magi_household_income_pipeline.yaml
Translator: LE2 migration/rulespec
Date: 2026-12-31
Source licence: CC-BY-4.0 (rulespec-us, Axiom Foundation)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 264 |
| approximated | 1 |
| residue | 0 |
| **total** | 265 |

Fidelity: **315 of 315** source test expectation(s) reproduced (100%).

**9 further expectation(s) are pending** (the engine does not reproduce this case of the test file (fail)): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| us:regulations/42-cfr/435/603/e#payment_excluded_from_magi_based_income | derived | encoded | derived judgment -> a rule concluding a sentence | *a payment* is payment excluded from magi based income |  |
| us:regulations/42-cfr/435/603/e#magi_based_income | derived | encoded | derived value -> a rule, the formula's names as conditions | the magi based income of *a payment* is *an amount* |  |
| us:regulations/42-cfr/435/603/d#household_member_income_excluded | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is household member income excluded |  |
| us:regulations/42-cfr/435/603/d#household_member_counted_magi_based_income | derived | encoded | derived value -> a rule, the formula's names as conditions | the household member counted magi based income of *a person* is *an amount* |  |
| us:regulations/42-cfr/435/603/d#state_option_available_cash_support_included | derived | encoded | derived value -> a rule, the formula's names as conditions | the state option available cash support included of *a person* is *an amount* |  |
| us:regulations/42-cfr/435/603/d#member_of_individuals_household | data_relation | encoded | data relation -> a two-place sentence the scenario states | *an individual* is related to *a household_member* by member of individuals household |  |
| us:regulations/42-cfr/435/603/d#fpl_five_percentage_point_disregard_rate | parameter | encoded | parameter -> a fact, cited | the fpl five percentage point disregard rate is *a rate* |  |
| us:regulations/42-cfr/435/603/d#fpl_five_percentage_point_disregard_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | the fpl five percentage point disregard amount of *a person* is *an amount* |  |
| us:regulations/42-cfr/435/603/f#state_plan_child_age_threshold | parameter | encoded | parameter -> a fact, cited | the state plan child age threshold is *a number* |  |
| us:regulations/42-cfr/435/603/f#state_plan_full_time_student_age_threshold | parameter | encoded | parameter -> a fact, cited | the state plan full time student age threshold is *a number* |  |
| us:regulations/42-cfr/435/603/f#under_state_plan_age | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is under state plan age |  |
| us:regulations/42-cfr/435/603/f#tax_dependent_exception_uses_non_filer_household_rules | derived | encoded | derived judgment -> a rule concluding a sentence | the tax dependent exception of *a person* uses non filer household rules |  |
| us:regulations/42-cfr/435/603/f#non_filer_household_rules_apply | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is non filer household rules apply |  |
| us:regulations/42-cfr/435/603/f#basic_taxpayer_household_member | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is basic taxpayer household member |  |
| us:regulations/42-cfr/435/603/f#claimed_tax_dependent_household_member | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is claimed tax dependent household member |  |
| us:regulations/42-cfr/435/603/f#non_filer_household_member | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is non filer household member |  |
| us:regulations/42-cfr/435/603/f#spouse_included_in_household | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is spouse included in household |  |
| us:regulations/42-cfr/435/603/f#medicaid_household_member | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is medicaid household member |  |
| us:regulations/42-cfr/435/603/h#current_monthly_budget_period_required_for_applicant_or_new_enrollee | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is current monthly budget period required for applicant or new enrollee |  |
| us:regulations/42-cfr/435/603/h#current_beneficiary_current_monthly_budget_period_available | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is current beneficiary current monthly budget period available |  |
| us:regulations/42-cfr/435/603/h#current_beneficiary_projected_annual_budget_period_available | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is current beneficiary projected annual budget period available |  |
| us:regulations/42-cfr/435/603/h#reasonably_predictable_future_change_budget_adjustment_available | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is reasonably predictable future change budget adjustment available |  |
| us:regulations/42-cfr/435/603/i#fpl_threshold_for_alternative_household_income_method | parameter | encoded | parameter -> a fact, cited | the fpl threshold for alternative household income method is *a rate* |  |
| us:regulations/42-cfr/435/603/i#alternative_household_income_method_required_for_medicaid_financial_eligibility | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is alternative household income method required for medicaid financial eligibility |  |
| us:regulations/42-cfr/435/119#adult_group_minimum_age | parameter | encoded | parameter -> a fact, cited | the adult group minimum age is *a number* |  |
| us:regulations/42-cfr/435/119#adult_group_maximum_age | parameter | encoded | parameter -> a fact, cited | the adult group maximum age is *a number* |  |
| us:regulations/42-cfr/435/119#adult_group_income_limit_fpl_ratio | parameter | encoded | parameter -> a fact, cited | the adult group income limit fpl ratio is *a rate* |  |
| us:regulations/42-cfr/435/119#dependent_child_default_age_threshold | parameter | encoded | parameter -> a fact, cited | the dependent child default age threshold is *a number* |  |
| us:regulations/42-cfr/435/119#dependent_child_age_threshold | derived | encoded | derived value -> a rule, the formula's names as conditions | the dependent child age threshold of *a person* is *a number* |  |
| us:regulations/42-cfr/435/119#adult_group_age_eligible | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is adult group age eligible |  |
| us:regulations/42-cfr/435/119#parent_or_caretaker_relative_blocked_by_dependent_child | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is parent or caretaker relative blocked by dependent child |  |
| us:regulations/42-cfr/435/119#adult_group_eligible | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is adult group eligible |  |
| us:statutes/26/36B/b#coverage_months | data_relation | encoded | data relation -> a two-place sentence the scenario states | *a tax unit* is related to *a coverage month* by coverage months |  |
| us:statutes/26/36B/b#required_contribution_annual_to_monthly_divisor | parameter | encoded | parameter -> a fact, cited | the required contribution annual to monthly divisor is *a number* |  |
| us:statutes/26/36B/b#required_monthly_contribution | derived | encoded | derived value -> a rule, the formula's names as conditions | the required monthly contribution of *a tax unit* is *an amount* |  |
| us:statutes/26/36B/b#premium_assistance_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | the premium assistance amount of *a tax unit* is *an amount* |  |
| us:statutes/26/36B/b#premium_assistance_credit_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | the premium assistance credit amount of *a tax unit* is *an amount* |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_household_candidate_row_for_applicant | data_relation | encoded | data relation -> a two-place sentence the scenario states | *a person* is related to *an other person* by medicaid household candidate row for applicant |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_household_member_of_applicant | derived_relation | encoded | derived relation | *a person* is related to *an other person* by medicaid household member of applicant |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_applicant_under_state_plan_age | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is medicaid applicant under state plan age |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_candidate_under_state_plan_age | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is household row candidate under state plan age |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_applicant_under_state_plan_age | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is household row applicant under state plan age |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_applicant_uses_non_filer_household_rules | derived | encoded | derived judgment -> a rule concluding a sentence | the household row applicant of *a person* uses non filer household rules |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_matches_paragraph_f_3_relationship_body | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is household row matches paragraph f 3 relationship body |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_paragraph_f_5_fallback_member | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is household row paragraph f 5 fallback member |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_internal_medicaid_household_member | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is household row internal medicaid household member |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_magi_excluded_from_this_applicant_household | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is household row magi excluded from this applicant household |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_current_month_counted_magi | derived | encoded | derived value -> a rule, the formula's names as conditions | the household row current month counted magi of *a person* is *an amount* |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_projected_annual_counted_magi | derived | encoded | derived value -> a rule, the formula's names as conditions | the household row projected annual counted magi of *a person* is *an amount* |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_inputs_valid | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is household row inputs valid |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_household_member_for_applicant | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is medicaid household member for applicant |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_is_valid_applicant_member | derived | encoded | derived judgment -> a rule concluding a sentence | the household row of *a person* is valid applicant member |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_household_relation_has_exactly_one_applicant_row | derived | encoded | derived judgment -> a rule concluding a sentence | the medicaid household relation of *a person* has exactly one applicant row |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_household_relation_rows_valid | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is medicaid household relation rows valid |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_household_relation_applicant_facts_consistent | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is medicaid household relation applicant facts consistent |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_household_relation_contract_valid | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is medicaid household relation contract valid |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_budget_status_contract_valid | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is medicaid budget status contract valid |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_current_month_budget_basis_selected | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is medicaid current month budget basis selected |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_projected_annual_budget_basis_selected | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is medicaid projected annual budget basis selected |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_budget_period_contract_valid | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is medicaid budget period contract valid |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_scalar_contract_valid | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is medicaid scalar contract valid |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_cash_support_contract_valid_for_selected_basis | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is medicaid cash support contract valid for selected basis |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_current_month_cash_support_included | derived | encoded | derived value -> a rule, the formula's names as conditions | the internal current month cash support included of *a person* is *an amount* |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_projected_annual_cash_support_included | derived | encoded | derived value -> a rule, the formula's names as conditions | the internal projected annual cash support included of *a person* is *an amount* |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_current_month_household_pre_disregard_magi | derived | encoded | derived value -> a rule, the formula's names as conditions | the internal current month household pre disregard magi of *a person* is *an amount* |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_projected_annual_household_pre_disregard_magi | derived | encoded | derived value -> a rule, the formula's names as conditions | the internal projected annual household pre disregard magi of *a person* is *an amount* |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_current_month_relation_orientation_witness | derived | encoded | derived value -> a rule, the formula's names as conditions | the internal current month relation orientation witness of *a person* is *an amount* |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_current_month_federal_poverty_level_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | the internal current month federal poverty level amount of *a person* is *an amount* |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_selected_budget_period_household_income_as_fraction_of_fpl | derived | encoded | derived value -> a rule, the formula's names as conditions | the internal selected budget period household income as fraction of fpl of *a person* is *a rate* |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_household_income_after_five_percentage_point_subtraction_as_fraction_of_fpl | derived | encoded | derived value -> a rule, the formula's names as conditions | the internal household income after five percentage point subtraction as fraction of fpl of *a person* is *a rate* |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_five_percentage_point_disregard_changes_overall_magi_eligibility | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is internal five percentage point disregard changes overall magi eligibility |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_household_eligibility_comparison_income_as_fraction_of_fpl | derived | encoded | derived value -> a rule, the formula's names as conditions | the internal household eligibility comparison income as fraction of fpl of *a person* is *a rate* |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_eligible_under_highest_applicable_magi_income_standard | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is internal eligible under highest applicable magi income standard |  |
| us:policies/medicaid/magi_household_income_pipeline#paragraph_i_alternative_household_income_method_required | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is paragraph i alternative household income method required |  |
| us:policies/medicaid/magi_household_income_pipeline#paragraph_j_magi_based_methods_do_not_apply | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is paragraph j magi based methods do not apply |  |
| us:policies/medicaid/magi_household_income_pipeline#paragraph_k_special_methodology_applies | derived | encoded | derived judgment -> a rule concluding a sentence | the paragraph k special methodology of *a person* applies |  |
| us:policies/medicaid/magi_household_income_pipeline#paragraph_c_routes_to_paragraph_d_household_income | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is paragraph c routes to paragraph d household income |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_magi_household_runtime_inputs_valid | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is medicaid magi household runtime inputs valid |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_current_month_cash_support_included | derived | encoded | derived value -> a rule, the formula's names as conditions | the medicaid current month cash support included of *a person* is *an amount* |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_projected_annual_cash_support_included | derived | encoded | derived value -> a rule, the formula's names as conditions | the medicaid projected annual cash support included of *a person* is *an amount* |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_current_month_household_pre_disregard_magi | derived | encoded | derived value -> a rule, the formula's names as conditions | the medicaid current month household pre disregard magi of *a person* is *an amount* |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_projected_annual_household_pre_disregard_magi | derived | encoded | derived value -> a rule, the formula's names as conditions | the medicaid projected annual household pre disregard magi of *a person* is *an amount* |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_current_month_federal_poverty_level_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | the medicaid current month federal poverty level amount of *a person* is *an amount* |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_projected_annual_federal_poverty_level_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | the medicaid projected annual federal poverty level amount of *a person* is *an amount* |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_current_month_five_percentage_point_disregard_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | the medicaid current month five percentage point disregard amount of *a person* is *an amount* |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_projected_annual_five_percentage_point_disregard_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | the medicaid projected annual five percentage point disregard amount of *a person* is *an amount* |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_selected_budget_period_household_income_as_fraction_of_fpl | derived | encoded | derived value -> a rule, the formula's names as conditions | the medicaid selected budget period household income as fraction of fpl of *a person* is *a rate* |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_household_income_after_five_percentage_point_subtraction_as_fraction_of_fpl | derived | encoded | derived value -> a rule, the formula's names as conditions | the medicaid household income after five percentage point subtraction as fraction of fpl of *a person* is *a rate* |  |
| us:policies/medicaid/magi_household_income_pipeline#five_percentage_point_disregard_changes_overall_magi_eligibility | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is five percentage point disregard changes overall magi eligibility |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_household_eligibility_comparison_income_as_fraction_of_fpl | derived | encoded | derived value -> a rule, the formula's names as conditions | the medicaid household eligibility comparison income as fraction of fpl of *a person* is *a rate* |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_current_month_household_eligibility_comparison_income | derived | encoded | derived value -> a rule, the formula's names as conditions | the medicaid current month household eligibility comparison income of *a person* is *an amount* |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_projected_annual_household_eligibility_comparison_income | derived | encoded | derived value -> a rule, the formula's names as conditions | the medicaid projected annual household eligibility comparison income of *a person* is *an amount* |  |
| us:policies/medicaid/magi_household_income_pipeline#eligible_under_highest_applicable_magi_income_standard | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is eligible under highest applicable magi income standard |  |
| us:policies/medicaid/magi_household_income_pipeline#adult_group_applicant_comparison_income_as_fraction_of_fpl | derived | encoded | derived value -> a rule, the formula's names as conditions | the adult group applicant comparison income as fraction of fpl of *a person* is *a rate* |  |
| us:policies/medicaid/magi_household_income_pipeline#parent_or_caretaker_applicant_income_at_or_below_state_plan_standard | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is parent or caretaker applicant income at or below state plan standard |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_section_435_119_higher_age_minimum | parameter | encoded | parameter -> a fact, cited | the medicaid section 435 119 higher age minimum is *a number* |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_section_435_119_higher_age_maximum | parameter | encoded | parameter -> a fact, cited | the medicaid section 435 119 higher age maximum is *a number* |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_section_435_119_dependent_child_age_threshold | derived | encoded | derived value -> a rule, the formula's names as conditions | the medicaid section 435 119 dependent child age threshold of *a person* is *a number* |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_applicant_lives_with_dependent_child_under_state_selected_age | derived | encoded | derived judgment -> a rule concluding a sentence | the medicaid applicant of *a person* lives with dependent child under state selected age |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_adult_group_eligible | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is medicaid adult group eligible |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_parent_or_caretaker_relative_eligible | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is medicaid parent or caretaker relative eligible |  |
| input scholarship_award_or_fellowship_grant_used_for_education_purposes | input | encoded | a name no rule defines -> a fact the scenario states | *a payment* is scholarship award or fellowship grant used for education purposes |  |
| input scholarship_award_or_fellowship_grant_used_for_living_expenses | input | encoded | a name no rule defines -> a fact the scenario states | *a payment* is scholarship award or fellowship grant used for living expenses |  |
| input distribution_from_alaska_native_corporation_or_settlement_trust | input | encoded | a name no rule defines -> a fact the scenario states | *a payment* is distribution from alaska native corporation or settlement trust |  |
| input distribution_from_trust_or_restricted_property_under_secretary_of_interior_supervision | input | encoded | a name no rule defines -> a fact the scenario states | *a payment* is distribution from trust or restricted property under secretary of interior supervision |  |
| input payment_from_rights_in_trust_or_restricted_land | input | encoded | a name no rule defines -> a fact the scenario states | *a payment* is payment from rights in trust or restricted land |  |
| input payment_from_federally_protected_off_reservation_natural_resource_rights | input | encoded | a name no rule defines -> a fact the scenario states | *a payment* is payment from federally protected off reservation natural resource rights |  |
| input distribution_from_natural_resource_real_property_interest_on_or_near_reservation | input | encoded | a name no rule defines -> a fact the scenario states | *a payment* is distribution from natural resource real property interest on or near reservation |  |
| input distribution_from_exercise_of_federally_protected_real_property_rights | input | encoded | a name no rule defines -> a fact the scenario states | *a payment* is distribution from exercise of federally protected real property rights |  |
| input payment_from_cultural_religious_traditional_or_subsistence_item_or_right | input | encoded | a name no rule defines -> a fact the scenario states | *a payment* is payment from cultural religious traditional or subsistence item or right |  |
| input student_financial_assistance_under_bureau_of_indian_affairs_education_program | input | encoded | a name no rule defines -> a fact the scenario states | *a payment* is student financial assistance under bureau of indian affairs education program |  |
| input payment_is_income_under_section_36B_d_2_B_methodologies | input | encoded | a name no rule defines -> a fact the scenario states | *a payment* is income under section 36B d 2 B methodologies |  |
| input payment_received_as_lump_sum | input | encoded | a name no rule defines -> a fact the scenario states | *a payment* received as lump sum |  |
| input lump_sum_received_in_current_month | input | encoded | a name no rule defines -> a fact the scenario states | the lump sum of *a payment* received in current month |  |
| input payment_amount | input | encoded | a name no rule defines -> a fact the scenario states | the payment amount of *a payment* is *an amount* |  |
| input included_in_household_of_natural_adopted_or_step_parent | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is included in household of natural adopted or step parent |  |
| input expected_required_to_file_return_under_6012_a_1 | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is expected required to file return under_6012_a 1 |  |
| input tax_dependent_described_in_paragraph_f_2_i | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is tax dependent described in paragraph f 2 i |  |
| input state_option_includes_actually_available_cash_support | input | encoded | a name no rule defines -> a fact the scenario states | the state option of *a person* includes actually available cash support |  |
| input cash_support_exceeds_nominal_amount | input | encoded | a name no rule defines -> a fact the scenario states | the cash support of *a person* exceeds nominal amount |  |
| input actually_available_cash_support_provided_by_claiming_taxpayer | input | encoded | a name no rule defines -> a fact the scenario states | the actually available cash support provided by claiming taxpayer of *a person* is *an amount* |  |
| input federal_poverty_level_for_applicable_family_size | input | encoded | a name no rule defines -> a fact the scenario states | the federal poverty level for applicable family size of *a person* is *a number* |  |
| input person_age | input | encoded | a name no rule defines -> a fact the scenario states | the person age of *a person* is *a number* |  |
| input state_plan_elects_full_time_student_age_21 | input | encoded | a name no rule defines -> a fact the scenario states | the state plan of *a person* elects full time student age 21 |  |
| input person_is_full_time_student | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is full time student |  |
| input tax_dependent_is_not_spouse_or_child_of_claiming_taxpayer | input | encoded | a name no rule defines -> a fact the scenario states | the tax dependent of *a person* is not spouse or child of claiming taxpayer |  |
| input expected_to_be_claimed_by_one_parent_and_living_with_both_parents_and_parents_do_not_expect_joint_return | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is expected to be claimed by one parent and living with both parents and parents do not expect joint return |  |
| input expected_to_be_claimed_by_non_custodial_parent | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is expected to be claimed by non custodial parent |  |
| input expects_to_file_federal_tax_return | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is expects_to file federal tax return |  |
| input expects_to_be_claimed_as_tax_dependent | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is expects_to be claimed as tax dependent |  |
| input individual_expects_to_file_tax_return | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is individual expects_to file tax return |  |
| input individual_expects_to_be_claimed_as_tax_dependent_by_another_taxpayer | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is individual expects_to be claimed as tax dependent by another taxpayer |  |
| input candidate_is_the_individual | input | encoded | a name no rule defines -> a fact the scenario states | the candidate of *a person* is the individual |  |
| input individual_expects_to_claim_candidate_as_tax_dependent | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is individual expects_to claim candidate as tax dependent |  |
| input taxpayer_can_reasonably_establish_candidate_as_tax_dependent | input | encoded | a name no rule defines -> a fact the scenario states | the taxpayer of *a person* can reasonably establish candidate as tax dependent |  |
| input candidate_is_in_household_of_taxpayer_claiming_individual | input | encoded | a name no rule defines -> a fact the scenario states | the candidate of *a person* is in household of taxpayer claiming individual |  |
| input candidate_lives_with_individual | input | encoded | a name no rule defines -> a fact the scenario states | the candidate of *a person* lives with individual |  |
| input candidate_is_individuals_spouse | input | encoded | a name no rule defines -> a fact the scenario states | the candidate of *a person* is individuals spouse |  |
| input candidate_is_individuals_child | input | encoded | a name no rule defines -> a fact the scenario states | the candidate of *a person* is individuals child |  |
| input candidate_under_state_plan_age | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is candidate under state plan age |  |
| input individual_under_state_plan_age | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is individual under state plan age |  |
| input candidate_is_individuals_parent | input | encoded | a name no rule defines -> a fact the scenario states | the candidate of *a person* is individuals parent |  |
| input candidate_is_individuals_sibling | input | encoded | a name no rule defines -> a fact the scenario states | the candidate of *a person* is individuals sibling |  |
| input individual_is_applicant_for_medicaid | input | encoded | a name no rule defines -> a fact the scenario states | the individual of *a person* is applicant for medicaid |  |
| input individual_not_receiving_medicaid_benefits_when_eligibility_is_determined | input | encoded | a name no rule defines -> a fact the scenario states | the individual not receiving medicaid benefits when eligibility of *a person* is determined |  |
| input individual_is_current_medicaid_beneficiary | input | encoded | a name no rule defines -> a fact the scenario states | the individual of *a person* is current medicaid beneficiary |  |
| input individual_determined_financially_eligible_using_magi_based_methods | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is individual determined financially eligible using magi based methods |  |
| input state_plan_elects_current_monthly_household_income_and_family_size_budget_period | input | encoded | a name no rule defines -> a fact the scenario states | the state plan of *a person* elects current monthly household income and family size budget period |  |
| input state_plan_elects_projected_annual_household_income_and_family_size_budget_period_for_remainder_of_current_calendar_year | input | encoded | a name no rule defines -> a fact the scenario states | the state plan of *a person* elects projected annual household income and family size budget period for remainder of current calendar year |  |
| input eligibility_determined_under_paragraph_h_1_or_h_2 | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is eligibility determined under paragraph h 1 or h 2 |  |
| input agency_adopts_reasonable_prorated_future_change_method | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is agency adopts reasonable prorated future change method |  |
| input signed_employment_contract_evidences_future_change | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is signed employment contract evidences future change |  |
| input clear_history_evidences_predictable_income_fluctuations | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is clear history evidences predictable income fluctuations |  |
| input other_clear_indicia_evidence_future_income_or_family_size_change | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is other clear indicia evidence future income or family size change |  |
| input future_income_or_family_size_change_verified_under_income_and_eligibility_verification_requirements | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is future income or family size change verified under income and eligibility verification requirements |  |
| input household_income_under_this_section_results_in_medicaid_financial_ineligibility | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is household income under this section results in medicaid financial ineligibility |  |
| input household_income_under_26_cfr_1_36b_1_e_as_fpl_ratio | input | encoded | a name no rule defines -> a fact the scenario states | the household income under 26 cfr 1 36b 1 e as fpl ratio of *a person* is *a rate* |  |
| input state_elected_435_222_higher_age_as_of_march_23_2010 | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is state elected 435 222 higher age as of march 23 2010 |  |
| input state_elected_435_222_higher_age | input | encoded | a name no rule defines -> a fact the scenario states | the state elected 435 222 higher age of *a person* is *a number* |  |
| input person_is_parent_or_caretaker_relative | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is parent or caretaker relative |  |
| input person_lives_with_dependent_child_under_age_threshold | input | encoded | a name no rule defines -> a fact the scenario states | *a person* lives with dependent child under age threshold |  |
| input dependent_child_receiving_medicaid | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is dependent child receiving medicaid |  |
| input dependent_child_receiving_chip | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is dependent child receiving chip |  |
| input dependent_child_enrolled_in_minimum_essential_coverage | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is dependent child enrolled in minimum essential coverage |  |
| input person_is_pregnant | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is pregnant |  |
| input person_entitled_to_or_enrolled_in_medicare_part_a_or_b | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is person entitled to or enrolled in medicare part_a or b |  |
| input person_eligible_and_enrolled_for_mandatory_medicaid_under_subpart_b | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is person eligible and enrolled for mandatory medicaid under subpart b |  |
| input household_income_as_fraction_of_fpl | input | encoded | a name no rule defines -> a fact the scenario states | the household income as fraction of fpl of *a person* is *a rate* |  |
| input household_income_for_taxable_year | input | encoded | a name no rule defines -> a fact the scenario states | the household income for taxable year of *a tax unit* is *a number* |  |
| input applicable_percentage_for_taxable_year | input | encoded | a name no rule defines -> a fact the scenario states | the applicable percentage for taxable year of *a tax unit* is *a number* |  |
| input monthly_premiums_for_exchange_qualified_health_plans_covering_taxpayer_spouse_or_dependents | input | encoded | a name no rule defines -> a fact the scenario states | the monthly premiums for exchange qualified health plans covering taxpayer spouse or dependents of *a tax unit* is *a value* |  |
| input adjusted_monthly_premium_for_applicable_second_lowest_cost_silver_plan | input | encoded | a name no rule defines -> a fact the scenario states | the adjusted monthly premium for applicable second lowest cost silver plan of *a tax unit* is *an amount* |  |
| input premium_assistance_amount_determined_for_coverage_month | input | encoded | a name no rule defines -> a fact the scenario states | the premium assistance amount determined for coverage month of *a coverage month* is *a number* |  |
| input medicaid_household_age_state_election_is_known | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid household age state election of *a person* is known |  |
| input medicaid_applicant_age | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid applicant age of *a person* is *a number* |  |
| input medicaid_state_plan_elects_full_time_student_age_21 | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid state plan of *a person* elects full time student age 21 |  |
| input medicaid_applicant_is_full_time_student | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid applicant of *a person* is full time student |  |
| input household_row_age_state_election_is_known | input | encoded | a name no rule defines -> a fact the scenario states | the household row age state election of *a person* is known |  |
| input household_row_candidate_age | input | encoded | a name no rule defines -> a fact the scenario states | the household row candidate age of *a person* is *a number* |  |
| input household_row_state_plan_elects_full_time_student_age_21 | input | encoded | a name no rule defines -> a fact the scenario states | the household row state plan of *a person* elects full time student age 21 |  |
| input household_row_candidate_is_full_time_student | input | encoded | a name no rule defines -> a fact the scenario states | the household row candidate of *a person* is full time student |  |
| input household_row_applicant_age | input | encoded | a name no rule defines -> a fact the scenario states | the household row applicant age of *a person* is *a number* |  |
| input household_row_applicant_is_full_time_student | input | encoded | a name no rule defines -> a fact the scenario states | the household row applicant of *a person* is full time student |  |
| input household_row_applicant_expects_to_file_federal_tax_return | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is household row applicant expects_to file federal tax return |  |
| input household_row_applicant_expects_to_be_claimed_as_tax_dependent | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is household row applicant expects_to be claimed as tax dependent |  |
| input household_row_applicant_is_described_in_paragraph_f_2_i | input | encoded | a name no rule defines -> a fact the scenario states | the household row applicant of *a person* is described in paragraph f 2 i |  |
| input household_row_applicant_is_described_in_paragraph_f_2_ii | input | encoded | a name no rule defines -> a fact the scenario states | the household row applicant of *a person* is described in paragraph f 2 ii |  |
| input household_row_applicant_is_described_in_paragraph_f_2_iii | input | encoded | a name no rule defines -> a fact the scenario states | the household row applicant of *a person* is described in paragraph f 2 iii |  |
| input household_row_candidate_is_the_applicant | input | encoded | a name no rule defines -> a fact the scenario states | the household row candidate of *a person* is the applicant |  |
| input household_row_candidate_lives_with_applicant | input | encoded | a name no rule defines -> a fact the scenario states | the household row candidate of *a person* lives with applicant |  |
| input household_row_candidate_is_applicants_spouse | input | encoded | a name no rule defines -> a fact the scenario states | the household row candidate of *a person* is applicants spouse |  |
| input household_row_candidate_is_applicants_child | input | encoded | a name no rule defines -> a fact the scenario states | the household row candidate of *a person* is applicants child |  |
| input household_row_candidate_is_applicants_parent | input | encoded | a name no rule defines -> a fact the scenario states | the household row candidate of *a person* is applicants parent |  |
| input household_row_candidate_is_applicants_sibling | input | encoded | a name no rule defines -> a fact the scenario states | the household row candidate of *a person* is applicants sibling |  |
| input household_row_applicant_expects_to_claim_candidate_as_tax_dependent | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is household row applicant expects_to claim candidate as tax dependent |  |
| input household_row_candidate_tax_dependency_substantiation_is_resolved | input | encoded | a name no rule defines -> a fact the scenario states | the household row candidate tax dependency substantiation of *a person* is resolved |  |
| input household_row_taxpayer_can_reasonably_establish_candidate_as_tax_dependent | input | encoded | a name no rule defines -> a fact the scenario states | the household row taxpayer of *a person* can reasonably establish candidate as tax dependent |  |
| input household_row_candidate_is_in_household_of_taxpayer_claiming_applicant | input | encoded | a name no rule defines -> a fact the scenario states | the household row candidate of *a person* is in household of taxpayer claiming applicant |  |
| input household_row_candidate_is_in_household_of_natural_adopted_or_step_parent | input | encoded | a name no rule defines -> a fact the scenario states | the household row candidate of *a person* is in household of natural adopted or step parent |  |
| input household_row_candidate_expected_required_to_file_return_under_6012_a_1 | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is household row candidate expected required to file return under_6012_a 1 |  |
| input household_row_candidate_is_described_in_paragraph_f_2_i | input | encoded | a name no rule defines -> a fact the scenario states | the household row candidate of *a person* is described in paragraph f 2 i |  |
| input household_row_current_month_magi_based_income | input | encoded | a name no rule defines -> a fact the scenario states | the household row current month magi based income of *a person* is *an amount* |  |
| input household_row_projected_annual_magi_based_income | input | encoded | a name no rule defines -> a fact the scenario states | the household row projected annual magi based income of *a person* is *an amount* |  |
| input household_row_magi_based_income_streams_are_complete | input | encoded | a name no rule defines -> a fact the scenario states | the household row magi based income streams of *a person* are complete |  |
| input medicaid_applicant_expects_to_file_federal_tax_return | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is medicaid applicant expects_to file federal tax return |  |
| input medicaid_applicant_expects_to_be_claimed_as_tax_dependent | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is medicaid applicant expects_to be claimed as tax dependent |  |
| input medicaid_applicant_is_described_in_paragraph_f_2_i | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid applicant of *a person* is described in paragraph f 2 i |  |
| input medicaid_applicant_is_described_in_paragraph_f_2_ii | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid applicant of *a person* is described in paragraph f 2 ii |  |
| input medicaid_applicant_is_described_in_paragraph_f_2_iii | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid applicant of *a person* is described in paragraph f 2 iii |  |
| input medicaid_household_relation_candidates_are_complete_and_unique | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid household relation candidates of *a person* are complete and unique |  |
| input medicaid_budget_status_classification_is_resolved | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid budget status classification of *a person* is resolved |  |
| input medicaid_state_plan_budget_period_election_is_known | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid state plan budget period election of *a person* is known |  |
| input applicable_family_size | input | encoded | a name no rule defines -> a fact the scenario states | the applicable family size of *a person* is *a number* |  |
| input annual_federal_poverty_level_for_applicable_family_size | input | encoded | a name no rule defines -> a fact the scenario states | the annual federal poverty level for applicable family size of *a person* is *a number* |  |
| input authoritative_fpl_lookup_family_size | input | encoded | a name no rule defines -> a fact the scenario states | the authoritative fpl lookup family size of *a person* is *a number* |  |
| input authoritative_fpl_lookup_annual_guideline_amount | input | encoded | a name no rule defines -> a fact the scenario states | the authoritative fpl lookup annual guideline amount of *a person* is *an amount* |  |
| input applicable_family_size_fpl_year_region_and_budget_correspondence_attested | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is applicable family size fpl year region and budget correspondence attested |  |
| input medicaid_paragraph_b_family_size_computation_is_complete | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid paragraph b family size computation of *a person* is complete |  |
| input medicaid_paragraph_b_family_size_state_elections_are_known | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid paragraph b family size state elections of *a person* are known |  |
| input medicaid_state_elects_count_other_pregnant_household_member_as_one | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid state of *a person* elects count other pregnant household member as one |  |
| input medicaid_state_elects_count_other_pregnant_household_member_as_two | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid state of *a person* elects count other pregnant household member as two |  |
| input medicaid_state_elects_count_other_pregnant_household_member_as_self_plus_expected_children | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid state of *a person* elects count other pregnant household member as self plus expected children |  |
| input highest_applicable_magi_standard_selection_complete_and_unadjusted | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is highest applicable magi standard selection complete and unadjusted |  |
| input highest_applicable_magi_income_standard_fpl_ratio | input | encoded | a name no rule defines -> a fact the scenario states | the highest applicable magi income standard fpl ratio of *a person* is *a rate* |  |
| input state_plan_parent_or_caretaker_income_standard_fpl_ratio | input | encoded | a name no rule defines -> a fact the scenario states | the state plan parent or caretaker income standard fpl ratio of *a person* is *a rate* |  |
| input medicaid_paragraph_h_3_state_method_election_is_known | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid paragraph h 3 state method election of *a person* is known |  |
| input medicaid_agency_elects_paragraph_h_3_future_change_method | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid agency of *a person* elects paragraph h 3 future change method |  |
| input medicaid_paragraph_h_3_future_change_facts_are_resolved | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid paragraph h 3 future change facts of *a person* are resolved |  |
| input medicaid_selected_income_and_family_size_include_elected_verified_paragraph_h_3_adjustment | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is medicaid selected income and family size include elected verified paragraph h 3 adjustment |  |
| input medicaid_section_435_119_c_2_state_election_is_known | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid section 435 119 c 2 state election of *a person* is known |  |
| input medicaid_state_elected_435_222_higher_age_as_of_march_23_2010 | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is medicaid state elected 435 222 higher age as of march 23 2010 |  |
| input medicaid_state_elected_435_222_higher_age | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid state elected 435 222 higher age of *a person* is *a number* |  |
| input medicaid_applicant_has_dependent_child_living_with_them | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid applicant of *a person* has dependent child living with them |  |
| input medicaid_youngest_dependent_child_living_with_applicant_age | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid youngest dependent child living with applicant age of *a person* is *a number* |  |
| input cash_support_provided_by_applicant_to_other_candidate | input | encoded | a name no rule defines -> a fact the scenario states | the cash support provided by applicant to other candidate of *a person* is *an amount* |  |
| input medicaid_cash_support_state_election_is_known | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid cash support state election of *a person* is known |  |
| input medicaid_state_option_includes_actually_available_cash_support | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid state option of *a person* includes actually available cash support |  |
| input medicaid_cash_support_nominal_amount_determination_is_resolved | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid cash support nominal amount determination of *a person* is resolved |  |
| input medicaid_current_month_actually_available_cash_support | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid current month actually available cash support of *a person* is *an amount* |  |
| input medicaid_projected_annual_actually_available_cash_support | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid projected annual actually available cash support of *a person* is *an amount* |  |
| input medicaid_cash_support_exceeds_nominal_amount | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid cash support of *a person* exceeds nominal amount |  |
| input medicaid_paragraph_i_alternative_income_facts_are_resolved | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid paragraph i alternative income facts of *a person* are resolved |  |
| input medicaid_household_income_under_26_cfr_1_36b_1_e_as_fpl_ratio | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid household income under 26 cfr 1 36b 1 e as fpl ratio of *a person* is *a rate* |  |
| input medicaid_eligibility_does_not_require_agency_income_determination | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid eligibility of *a person* does not require agency income determination |  |
| input age_is_condition_of_medicaid_eligibility | input | encoded | a name no rule defines -> a fact the scenario states | the age of *a person* is condition of medicaid eligibility |  |
| input medicaid_eligibility_is_being_determined_on_basis_of_blindness_or_disability | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid eligibility of *a person* is being determined on basis of blindness or disability |  |
| input medicaid_long_term_care_services_and_supports_eligibility_evaluation | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is medicaid long term care services and supports eligibility evaluation |  |
| input medicaid_medicare_cost_sharing_assistance_eligibility_evaluation | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is medicaid medicare cost sharing assistance eligibility evaluation |  |
| input medicaid_medically_needy_coverage_eligibility_evaluation | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is medicaid medically needy coverage eligibility evaluation |  |
| input medicaid_eligibility_being_determined_under_section_435_214 | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is medicaid eligibility being determined under section 435 214 |  |
| input medicaid_section_435_214_state_option_elections_are_known | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid section 435 214 state option elections of *a person* are known |  |
| input medicaid_agency_uses_section_435_214_individual_only_household_option | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid agency of *a person* uses section 435 214 individual only household option |  |
| input medicaid_agency_uses_section_435_214_count_only_individual_magi_option | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid agency of *a person* uses section 435 214 count only individual magi option |  |
| input medicaid_agency_uses_section_435_214_family_size_increase_option | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid agency of *a person* uses section 435 214 family size increase option |  |
| input medicaid_paragraph_c_exception_classification_is_resolved | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid paragraph c exception classification of *a person* is resolved |  |
| input medicaid_financial_eligibility_is_being_determined | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid financial eligibility of *a person* is being determined |  |
| input medicaid_applicant_is_pregnant | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid applicant of *a person* is pregnant |  |
| input medicaid_applicant_is_entitled_to_or_enrolled_in_medicare_part_a_or_b | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid applicant of *a person* is entitled to or enrolled in medicare part_a or b |  |
| input medicaid_applicant_is_eligible_and_enrolled_for_mandatory_medicaid | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid applicant of *a person* is eligible and enrolled for mandatory medicaid |  |
| input medicaid_applicant_is_parent_or_caretaker_relative | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid applicant of *a person* is parent or caretaker relative |  |
| input medicaid_dependent_child_receives_medicaid | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid dependent child of *a person* receives medicaid |  |
| input medicaid_dependent_child_receives_chip | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid dependent child of *a person* receives chip |  |
| input medicaid_dependent_child_has_minimum_essential_coverage | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid dependent child of *a person* has minimum essential coverage |  |
| input medicaid_applicant_is_spouse_of_parent_or_caretaker_relative_living_with_them | input | encoded | a name no rule defines -> a fact the scenario states | the medicaid applicant of *a person* is spouse of parent or caretaker relative living with them |  |
| magi_based_income read by a rule of Person | entity | approximated | a value of Payment read for a Person: the engine evaluates it for the same identifier, and so does the twin | the magi based income of *a payment* is *an amount* |  |

## Wording to review

3 sentence(s) have a place without a good name: it is called *a value* because the source's own name repeats a word of the sentence, or it still repeats one. The meaning is not affected; a better wording is a person's to give.

- `*an individual* is related to *a household_member* by member of individuals household`
- `*a tax unit* is related to *a coverage month* by coverage months`
- `the premium assistance amount determined for coverage month of *a coverage month* is *a number*`

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_adult_group_applicant_comparison_income_as_fraction_of_fpl | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_five_percentage_point_disregard_changes_overall_magi_eligibility | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_internal_current_month_cash_support_included | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_internal_current_month_federal_poverty_level_amount | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_internal_current_month_household_pre_disregard_magi | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_internal_eligible_under_highest_applicable_magi_income_standard | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_internal_five_percentage_point_disregard_changes_overall_magi_eligibility | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_internal_household_eligibility_comparison_income_as_fraction_of_fpl | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_internal_household_income_after_five_percentage_point_subtraction_as_fraction_of_fpl | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_internal_projected_annual_cash_support_included | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_internal_selected_budget_period_household_income_as_fraction_of_fpl | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_adult_group_eligible | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_applicant_lives_with_dependent_child_under_state_selected_age | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_applicant_under_state_plan_age | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_budget_period_contract_valid | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_budget_status_contract_valid | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_cash_support_contract_valid_for_selected_basis | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_current_month_budget_basis_selected | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_current_month_cash_support_included | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_current_month_federal_poverty_level_amount | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_current_month_five_percentage_point_disregard_amount | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_current_month_household_eligibility_comparison_income | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_household_eligibility_comparison_income_as_fraction_of_fpl | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_household_income_after_five_percentage_point_subtraction_as_fraction_of_fpl | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_household_relation_applicant_facts_consistent | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_household_relation_contract_valid | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_household_relation_has_exactly_one_applicant_row | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_household_relation_rows_valid | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_parent_or_caretaker_relative_eligible | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_projected_annual_budget_basis_selected | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_projected_annual_cash_support_included | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_projected_annual_federal_poverty_level_amount | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_projected_annual_five_percentage_point_disregard_amount | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_projected_annual_household_eligibility_comparison_income | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_projected_annual_household_pre_disregard_magi | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_scalar_contract_valid | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_section_435_119_dependent_child_age_threshold | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_selected_budget_period_household_income_as_fraction_of_fpl | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_paragraph_c_routes_to_paragraph_d_household_income | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_paragraph_i_alternative_household_income_method_required | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_paragraph_j_magi_based_methods_do_not_apply | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_paragraph_k_special_methodology_applies | pass |  |
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_parent_or_caretaker_applicant_income_at_or_below_state_plan_standard | pass |  |
| executable_relation_slot_reversal_surfaces_nonzero_opposite_side_value | q_internal_current_month_household_pre_disregard_magi | pass |  |
| executable_relation_slot_reversal_surfaces_nonzero_opposite_side_value | q_internal_current_month_relation_orientation_witness | pass |  |
| row_self_is_valid_included_and_counted_on_both_money_streams | q_household_row_applicant_under_state_plan_age | pass |  |
| row_self_is_valid_included_and_counted_on_both_money_streams | q_household_row_applicant_uses_non_filer_household_rules | pass |  |
| row_self_is_valid_included_and_counted_on_both_money_streams | q_household_row_candidate_under_state_plan_age | pass |  |
| row_self_is_valid_included_and_counted_on_both_money_streams | q_household_row_current_month_counted_magi | pass |  |
| row_self_is_valid_included_and_counted_on_both_money_streams | q_household_row_inputs_valid | pass |  |
| row_self_is_valid_included_and_counted_on_both_money_streams | q_household_row_internal_medicaid_household_member | pass |  |
| row_self_is_valid_included_and_counted_on_both_money_streams | q_household_row_is_valid_applicant_member | pass |  |
| row_self_is_valid_included_and_counted_on_both_money_streams | q_household_row_magi_excluded_from_this_applicant_household | pass |  |
| row_self_is_valid_included_and_counted_on_both_money_streams | q_household_row_matches_paragraph_f_3_relationship_body | pass |  |
| row_self_is_valid_included_and_counted_on_both_money_streams | q_household_row_paragraph_f_5_fallback_member | pass |  |
| row_self_is_valid_included_and_counted_on_both_money_streams | q_household_row_projected_annual_counted_magi | pass |  |
| row_self_is_valid_included_and_counted_on_both_money_streams | q_medicaid_household_member_for_applicant | pass |  |
| non_required_filer_child_income_is_excluded_from_parent_household | q_household_row_candidate_under_state_plan_age | pass |  |
| non_required_filer_child_income_is_excluded_from_parent_household | q_household_row_current_month_counted_magi | pass |  |
| non_required_filer_child_income_is_excluded_from_parent_household | q_household_row_inputs_valid | pass |  |
| non_required_filer_child_income_is_excluded_from_parent_household | q_household_row_internal_medicaid_household_member | pass |  |
| non_required_filer_child_income_is_excluded_from_parent_household | q_household_row_magi_excluded_from_this_applicant_household | pass |  |
| non_required_filer_child_income_is_excluded_from_parent_household | q_household_row_projected_annual_counted_magi | pass |  |
| non_required_filer_child_income_is_excluded_from_parent_household | q_medicaid_household_member_for_applicant | pass |  |
| paragraph_f_5_fallback_includes_unsubstantiated_required_filer_child | q_household_row_current_month_counted_magi | pass |  |
| paragraph_f_5_fallback_includes_unsubstantiated_required_filer_child | q_household_row_inputs_valid | pass |  |
| paragraph_f_5_fallback_includes_unsubstantiated_required_filer_child | q_household_row_internal_medicaid_household_member | pass |  |
| paragraph_f_5_fallback_includes_unsubstantiated_required_filer_child | q_household_row_matches_paragraph_f_3_relationship_body | pass |  |
| paragraph_f_5_fallback_includes_unsubstantiated_required_filer_child | q_household_row_paragraph_f_5_fallback_member | pass |  |
| paragraph_f_5_fallback_includes_unsubstantiated_required_filer_child | q_household_row_projected_annual_counted_magi | pass |  |
| paragraph_f_5_fallback_includes_unsubstantiated_required_filer_child | q_medicaid_household_member_for_applicant | pass |  |
| paragraph_f_5_substantiation_unresolved_fails_closed_at_row | q_household_row_inputs_valid | pass |  |
| paragraph_f_5_substantiation_unresolved_fails_closed_at_row | q_medicaid_household_member_for_applicant | pass |  |
| f_2_i_applicant_own_magi_and_elected_cash_support_are_applicant_scoped | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| f_2_i_applicant_own_magi_and_elected_cash_support_are_applicant_scoped | q_internal_current_month_cash_support_included | pass |  |
| f_2_i_applicant_own_magi_and_elected_cash_support_are_applicant_scoped | q_internal_current_month_household_pre_disregard_magi | pass |  |
| f_2_i_applicant_own_magi_and_elected_cash_support_are_applicant_scoped | q_medicaid_adult_group_eligible | pass |  |
| f_2_i_applicant_own_magi_and_elected_cash_support_are_applicant_scoped | q_medicaid_cash_support_contract_valid_for_selected_basis | pass |  |
| f_2_i_applicant_own_magi_and_elected_cash_support_are_applicant_scoped | q_medicaid_current_month_cash_support_included | pass |  |
| f_2_i_applicant_own_magi_and_elected_cash_support_are_applicant_scoped | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| f_2_i_applicant_own_magi_and_elected_cash_support_are_applicant_scoped | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| f_2_i_cash_support_state_option_known_off_excludes_support | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| f_2_i_cash_support_state_option_known_off_excludes_support | q_internal_current_month_cash_support_included | pass |  |
| f_2_i_cash_support_state_option_known_off_excludes_support | q_medicaid_cash_support_contract_valid_for_selected_basis | pass |  |
| f_2_i_cash_support_state_option_known_off_excludes_support | q_medicaid_current_month_cash_support_included | pass |  |
| f_2_i_cash_support_state_option_known_off_excludes_support | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| f_2_i_cash_support_state_option_known_off_excludes_support | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| f_2_i_cash_support_state_election_unknown_fails_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| f_2_i_cash_support_state_election_unknown_fails_closed | q_medicaid_adult_group_eligible | pass |  |
| f_2_i_cash_support_state_election_unknown_fails_closed | q_medicaid_cash_support_contract_valid_for_selected_basis | pass |  |
| f_2_i_cash_support_state_election_unknown_fails_closed | q_medicaid_current_month_cash_support_included | pass |  |
| f_2_i_cash_support_state_election_unknown_fails_closed | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| f_2_i_cash_support_state_election_unknown_fails_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| taxpayer_outgoing_support_is_not_applicant_cash_support | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| taxpayer_outgoing_support_is_not_applicant_cash_support | q_internal_current_month_cash_support_included | pass |  |
| taxpayer_outgoing_support_is_not_applicant_cash_support | q_internal_current_month_household_pre_disregard_magi | pass |  |
| taxpayer_outgoing_support_is_not_applicant_cash_support | q_medicaid_current_month_cash_support_included | pass |  |
| taxpayer_outgoing_support_is_not_applicant_cash_support | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| taxpayer_outgoing_support_is_not_applicant_cash_support | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| taxpayer_outgoing_support_is_not_applicant_cash_support | q_medicaid_parent_or_caretaker_relative_eligible | pass |  |
| taxpayer_outgoing_support_is_not_applicant_cash_support | q_parent_or_caretaker_applicant_income_at_or_below_state_plan_standard | pass |  |
| paragraph_f_5_fallback_changes_aggregate_household_income | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| paragraph_f_5_fallback_changes_aggregate_household_income | q_internal_current_month_household_pre_disregard_magi | pass |  |
| paragraph_f_5_fallback_changes_aggregate_household_income | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| paragraph_f_5_fallback_changes_aggregate_household_income | q_medicaid_household_relation_contract_valid | pass |  |
| paragraph_f_5_fallback_changes_aggregate_household_income | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| current_month_period_algebra_denies_2705_for_family_two | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| current_month_period_algebra_denies_2705_for_family_two | q_internal_current_month_household_pre_disregard_magi | pass |  |
| current_month_period_algebra_denies_2705_for_family_two | q_internal_five_percentage_point_disregard_changes_overall_magi_eligibility | pass |  |
| current_month_period_algebra_denies_2705_for_family_two | q_internal_selected_budget_period_household_income_as_fraction_of_fpl | pass |  |
| current_month_period_algebra_denies_2705_for_family_two | q_medicaid_current_month_budget_basis_selected | pass |  |
| current_month_period_algebra_denies_2705_for_family_two | q_medicaid_current_month_household_eligibility_comparison_income | pass |  |
| current_month_period_algebra_denies_2705_for_family_two | q_medicaid_projected_annual_budget_basis_selected | pass |  |
| current_month_period_algebra_denies_2705_for_family_two | q_medicaid_projected_annual_household_eligibility_comparison_income | pass |  |
| current_month_five_point_boundary_allows_2488_60 | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| current_month_five_point_boundary_allows_2488_60 | q_five_percentage_point_disregard_changes_overall_magi_eligibility | pass |  |
| current_month_five_point_boundary_allows_2488_60 | q_internal_five_percentage_point_disregard_changes_overall_magi_eligibility | pass |  |
| current_month_five_point_boundary_allows_2488_60 | q_internal_household_eligibility_comparison_income_as_fraction_of_fpl | pass |  |
| current_month_five_point_boundary_allows_2488_60 | q_internal_household_income_after_five_percentage_point_subtraction_as_fraction_of_fpl | pass |  |
| current_month_five_point_boundary_allows_2488_60 | q_internal_selected_budget_period_household_income_as_fraction_of_fpl | pass |  |
| current_month_five_point_boundary_allows_2488_60 | q_medicaid_household_eligibility_comparison_income_as_fraction_of_fpl | pass |  |
| current_beneficiary_annual_election_keeps_year_money_on_year_fpl | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| current_beneficiary_annual_election_keeps_year_money_on_year_fpl | q_internal_projected_annual_household_pre_disregard_magi | pass |  |
| current_beneficiary_annual_election_keeps_year_money_on_year_fpl | q_medicaid_budget_period_contract_valid | pass |  |
| current_beneficiary_annual_election_keeps_year_money_on_year_fpl | q_medicaid_budget_status_contract_valid | pass |  |
| current_beneficiary_annual_election_keeps_year_money_on_year_fpl | q_medicaid_current_month_budget_basis_selected | pass |  |
| current_beneficiary_annual_election_keeps_year_money_on_year_fpl | q_medicaid_current_month_federal_poverty_level_amount | pass |  |
| current_beneficiary_annual_election_keeps_year_money_on_year_fpl | q_medicaid_current_month_five_percentage_point_disregard_amount | pass |  |
| current_beneficiary_annual_election_keeps_year_money_on_year_fpl | q_medicaid_current_month_household_eligibility_comparison_income | pass |  |
| current_beneficiary_annual_election_keeps_year_money_on_year_fpl | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| current_beneficiary_annual_election_keeps_year_money_on_year_fpl | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| current_beneficiary_annual_election_keeps_year_money_on_year_fpl | q_medicaid_projected_annual_budget_basis_selected | pass |  |
| current_beneficiary_annual_election_keeps_year_money_on_year_fpl | q_medicaid_projected_annual_federal_poverty_level_amount | pass |  |
| current_beneficiary_annual_election_keeps_year_money_on_year_fpl | q_medicaid_projected_annual_five_percentage_point_disregard_amount | pass |  |
| current_beneficiary_annual_election_keeps_year_money_on_year_fpl | q_medicaid_projected_annual_household_eligibility_comparison_income | pass |  |
| current_beneficiary_annual_election_keeps_year_money_on_year_fpl | q_medicaid_projected_annual_household_pre_disregard_magi | pass |  |
| current_beneficiary_current_month_election_keeps_month_money_on_month_fpl | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| current_beneficiary_current_month_election_keeps_month_money_on_month_fpl | q_internal_current_month_household_pre_disregard_magi | pass |  |
| current_beneficiary_current_month_election_keeps_month_money_on_month_fpl | q_medicaid_budget_period_contract_valid | pass |  |
| current_beneficiary_current_month_election_keeps_month_money_on_month_fpl | q_medicaid_budget_status_contract_valid | pass |  |
| current_beneficiary_current_month_election_keeps_month_money_on_month_fpl | q_medicaid_current_month_budget_basis_selected | pass |  |
| current_beneficiary_current_month_election_keeps_month_money_on_month_fpl | q_medicaid_current_month_household_eligibility_comparison_income | pass |  |
| current_beneficiary_current_month_election_keeps_month_money_on_month_fpl | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| current_beneficiary_current_month_election_keeps_month_money_on_month_fpl | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| current_beneficiary_current_month_election_keeps_month_money_on_month_fpl | q_medicaid_projected_annual_budget_basis_selected | pass |  |
| current_beneficiary_current_month_election_keeps_month_money_on_month_fpl | q_medicaid_projected_annual_household_eligibility_comparison_income | pass |  |
| current_beneficiary_current_month_election_keeps_month_money_on_month_fpl | q_medicaid_projected_annual_household_pre_disregard_magi | pass |  |
| current_beneficiary_budget_election_unknown_fails_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| current_beneficiary_budget_election_unknown_fails_closed | q_medicaid_budget_period_contract_valid | pass |  |
| current_beneficiary_budget_election_unknown_fails_closed | q_medicaid_current_month_budget_basis_selected | pass |  |
| current_beneficiary_budget_election_unknown_fails_closed | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| current_beneficiary_budget_election_unknown_fails_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| current_beneficiary_budget_election_unknown_fails_closed | q_medicaid_projected_annual_budget_basis_selected | pass |  |
| current_beneficiary_budget_election_unknown_fails_closed | q_medicaid_projected_annual_household_pre_disregard_magi | pass |  |
| current_beneficiary_two_budget_elections_fail_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| current_beneficiary_two_budget_elections_fail_closed | q_medicaid_budget_period_contract_valid | pass |  |
| current_beneficiary_two_budget_elections_fail_closed | q_medicaid_current_month_budget_basis_selected | pass |  |
| current_beneficiary_two_budget_elections_fail_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| current_beneficiary_two_budget_elections_fail_closed | q_medicaid_projected_annual_budget_basis_selected | pass |  |
| current_beneficiary_two_budget_elections_fail_closed | q_medicaid_selected_budget_period_household_income_as_fraction_of_fpl | pass |  |
| contradictory_applicant_and_current_beneficiary_status_fails_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| contradictory_applicant_and_current_beneficiary_status_fails_closed | q_medicaid_budget_period_contract_valid | pass |  |
| contradictory_applicant_and_current_beneficiary_status_fails_closed | q_medicaid_budget_status_contract_valid | pass |  |
| contradictory_applicant_and_current_beneficiary_status_fails_closed | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| contradictory_applicant_and_current_beneficiary_status_fails_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| paragraph_i_alternative_method_trigger_fails_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| paragraph_i_alternative_method_trigger_fails_closed | q_internal_current_month_household_pre_disregard_magi | pass |  |
| paragraph_i_alternative_method_trigger_fails_closed | q_internal_eligible_under_highest_applicable_magi_income_standard | pass |  |
| paragraph_i_alternative_method_trigger_fails_closed | q_medicaid_adult_group_eligible | pass |  |
| paragraph_i_alternative_method_trigger_fails_closed | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| paragraph_i_alternative_method_trigger_fails_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| paragraph_i_alternative_method_trigger_fails_closed | q_paragraph_c_routes_to_paragraph_d_household_income | pass |  |
| paragraph_i_alternative_method_trigger_fails_closed | q_paragraph_i_alternative_household_income_method_required | pass |  |
| paragraph_i_facts_unresolved_after_ordinary_denial_fail_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| paragraph_i_facts_unresolved_after_ordinary_denial_fail_closed | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| paragraph_i_facts_unresolved_after_ordinary_denial_fail_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| paragraph_i_facts_unresolved_after_ordinary_denial_fail_closed | q_paragraph_c_routes_to_paragraph_d_household_income | pass |  |
| paragraph_i_facts_unresolved_after_ordinary_denial_fail_closed | q_paragraph_i_alternative_household_income_method_required | pass |  |
| paragraph_j_non_magi_group_fails_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| paragraph_j_non_magi_group_fails_closed | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| paragraph_j_non_magi_group_fails_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| paragraph_j_non_magi_group_fails_closed | q_paragraph_c_routes_to_paragraph_d_household_income | pass |  |
| paragraph_j_non_magi_group_fails_closed | q_paragraph_j_magi_based_methods_do_not_apply | pass |  |
| paragraph_j_age_65_is_derived_from_canonical_age | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| paragraph_j_age_65_is_derived_from_canonical_age | q_medicaid_parent_or_caretaker_relative_eligible | pass |  |
| paragraph_j_age_65_is_derived_from_canonical_age | q_paragraph_c_routes_to_paragraph_d_household_income | pass |  |
| paragraph_j_age_65_is_derived_from_canonical_age | q_paragraph_j_magi_based_methods_do_not_apply | pass |  |
| contradictory_canonical_and_self_row_ages_fail_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| contradictory_canonical_and_self_row_ages_fail_closed | q_internal_current_month_household_pre_disregard_magi | pass |  |
| contradictory_canonical_and_self_row_ages_fail_closed | q_internal_eligible_under_highest_applicable_magi_income_standard | pass |  |
| contradictory_canonical_and_self_row_ages_fail_closed | q_medicaid_adult_group_eligible | pass |  |
| contradictory_canonical_and_self_row_ages_fail_closed | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| contradictory_canonical_and_self_row_ages_fail_closed | q_medicaid_household_relation_applicant_facts_consistent | pass |  |
| contradictory_canonical_and_self_row_ages_fail_closed | q_medicaid_household_relation_contract_valid | pass |  |
| contradictory_canonical_and_self_row_ages_fail_closed | q_medicaid_household_relation_has_exactly_one_applicant_row | pass |  |
| contradictory_canonical_and_self_row_ages_fail_closed | q_medicaid_household_relation_rows_valid | pass |  |
| contradictory_canonical_and_self_row_ages_fail_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| contradictory_canonical_and_self_row_ages_fail_closed | q_paragraph_c_routes_to_paragraph_d_household_income | pass |  |
| contradictory_canonical_and_self_row_ages_fail_closed | q_paragraph_j_magi_based_methods_do_not_apply | pass |  |
| paragraph_k_elected_special_methodology_fails_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| paragraph_k_elected_special_methodology_fails_closed | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| paragraph_k_elected_special_methodology_fails_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| paragraph_k_elected_special_methodology_fails_closed | q_paragraph_c_routes_to_paragraph_d_household_income | pass |  |
| paragraph_k_elected_special_methodology_fails_closed | q_paragraph_k_special_methodology_applies | pass |  |
| paragraph_k_state_election_unknown_fails_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| paragraph_k_state_election_unknown_fails_closed | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| paragraph_k_state_election_unknown_fails_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| paragraph_k_state_election_unknown_fails_closed | q_paragraph_c_routes_to_paragraph_d_household_income | pass |  |
| paragraph_k_state_election_unknown_fails_closed | q_paragraph_k_special_methodology_applies | pass |  |
| zero_family_size_gates_every_public_output | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| zero_family_size_gates_every_public_output | q_five_percentage_point_disregard_changes_overall_magi_eligibility | pass |  |
| zero_family_size_gates_every_public_output | q_medicaid_adult_group_eligible | pass |  |
| zero_family_size_gates_every_public_output | q_medicaid_current_month_cash_support_included | pass |  |
| zero_family_size_gates_every_public_output | q_medicaid_current_month_federal_poverty_level_amount | pass |  |
| zero_family_size_gates_every_public_output | q_medicaid_current_month_five_percentage_point_disregard_amount | pass |  |
| zero_family_size_gates_every_public_output | q_medicaid_current_month_household_eligibility_comparison_income | pass |  |
| zero_family_size_gates_every_public_output | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| zero_family_size_gates_every_public_output | q_medicaid_household_eligibility_comparison_income_as_fraction_of_fpl | pass |  |
| zero_family_size_gates_every_public_output | q_medicaid_household_income_after_five_percentage_point_subtraction_as_fraction_of_fpl | pass |  |
| zero_family_size_gates_every_public_output | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| zero_family_size_gates_every_public_output | q_medicaid_parent_or_caretaker_relative_eligible | pass |  |
| zero_family_size_gates_every_public_output | q_medicaid_projected_annual_cash_support_included | pass |  |
| zero_family_size_gates_every_public_output | q_medicaid_projected_annual_federal_poverty_level_amount | pass |  |
| zero_family_size_gates_every_public_output | q_medicaid_projected_annual_five_percentage_point_disregard_amount | pass |  |
| zero_family_size_gates_every_public_output | q_medicaid_projected_annual_household_eligibility_comparison_income | pass |  |
| zero_family_size_gates_every_public_output | q_medicaid_projected_annual_household_pre_disregard_magi | pass |  |
| zero_family_size_gates_every_public_output | q_medicaid_scalar_contract_valid | pass |  |
| zero_family_size_gates_every_public_output | q_medicaid_selected_budget_period_household_income_as_fraction_of_fpl | pass |  |
| empty_household_relation_fails_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| empty_household_relation_fails_closed | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| empty_household_relation_fails_closed | q_medicaid_household_relation_contract_valid | pass |  |
| empty_household_relation_fails_closed | q_medicaid_household_relation_has_exactly_one_applicant_row | pass |  |
| empty_household_relation_fails_closed | q_medicaid_household_relation_rows_valid | pass |  |
| empty_household_relation_fails_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| duplicate_self_rows_fail_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| duplicate_self_rows_fail_closed | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| duplicate_self_rows_fail_closed | q_medicaid_household_relation_applicant_facts_consistent | pass |  |
| duplicate_self_rows_fail_closed | q_medicaid_household_relation_contract_valid | pass |  |
| duplicate_self_rows_fail_closed | q_medicaid_household_relation_has_exactly_one_applicant_row | pass |  |
| duplicate_self_rows_fail_closed | q_medicaid_household_relation_rows_valid | pass |  |
| duplicate_self_rows_fail_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| self_label_that_is_not_a_household_member_fails_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| self_label_that_is_not_a_household_member_fails_closed | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| self_label_that_is_not_a_household_member_fails_closed | q_medicaid_household_relation_contract_valid | pass |  |
| self_label_that_is_not_a_household_member_fails_closed | q_medicaid_household_relation_has_exactly_one_applicant_row | pass |  |
| self_label_that_is_not_a_household_member_fails_closed | q_medicaid_household_relation_rows_valid | pass |  |
| self_label_that_is_not_a_household_member_fails_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| tax_filer_cannot_claim_self_to_exclude_own_magi | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| tax_filer_cannot_claim_self_to_exclude_own_magi | q_internal_current_month_household_pre_disregard_magi | pass |  |
| tax_filer_cannot_claim_self_to_exclude_own_magi | q_medicaid_adult_group_eligible | pass |  |
| tax_filer_cannot_claim_self_to_exclude_own_magi | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| tax_filer_cannot_claim_self_to_exclude_own_magi | q_medicaid_household_relation_contract_valid | pass |  |
| tax_filer_cannot_claim_self_to_exclude_own_magi | q_medicaid_household_relation_has_exactly_one_applicant_row | pass |  |
| tax_filer_cannot_claim_self_to_exclude_own_magi | q_medicaid_household_relation_rows_valid | pass |  |
| tax_filer_cannot_claim_self_to_exclude_own_magi | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| tax_filer_cannot_claim_self_to_exclude_own_magi | q_medicaid_parent_or_caretaker_relative_eligible | pass |  |
| raw_row_state_age_election_mismatch_fails_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| raw_row_state_age_election_mismatch_fails_closed | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| raw_row_state_age_election_mismatch_fails_closed | q_medicaid_household_relation_applicant_facts_consistent | pass |  |
| raw_row_state_age_election_mismatch_fails_closed | q_medicaid_household_relation_contract_valid | pass |  |
| raw_row_state_age_election_mismatch_fails_closed | q_medicaid_household_relation_rows_valid | pass |  |
| raw_row_state_age_election_mismatch_fails_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| age_30_nonfiler_does_not_count_live_in_parent | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| age_30_nonfiler_does_not_count_live_in_parent | q_internal_current_month_household_pre_disregard_magi | pass |  |
| age_30_nonfiler_does_not_count_live_in_parent | q_medicaid_applicant_under_state_plan_age | pass |  |
| age_30_nonfiler_does_not_count_live_in_parent | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| age_30_nonfiler_does_not_count_live_in_parent | q_medicaid_household_relation_contract_valid | pass |  |
| age_30_nonfiler_does_not_count_live_in_parent | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| underage_nonfiler_live_in_parent_is_household_member | q_household_row_applicant_under_state_plan_age | pass |  |
| underage_nonfiler_live_in_parent_is_household_member | q_household_row_applicant_uses_non_filer_household_rules | pass |  |
| underage_nonfiler_live_in_parent_is_household_member | q_household_row_internal_medicaid_household_member | pass |  |
| underage_nonfiler_live_in_parent_is_household_member | q_household_row_matches_paragraph_f_3_relationship_body | pass |  |
| underage_nonfiler_live_in_parent_is_household_member | q_medicaid_household_member_for_applicant | pass |  |
| negative_selected_cash_support_fails_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| negative_selected_cash_support_fails_closed | q_medicaid_cash_support_contract_valid_for_selected_basis | pass |  |
| negative_selected_cash_support_fails_closed | q_medicaid_current_month_cash_support_included | pass |  |
| negative_selected_cash_support_fails_closed | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| negative_selected_cash_support_fails_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| paragraph_b_family_size_state_election_unknown_fails_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| paragraph_b_family_size_state_election_unknown_fails_closed | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| paragraph_b_family_size_state_election_unknown_fails_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| paragraph_b_family_size_state_election_unknown_fails_closed | q_medicaid_scalar_contract_valid | pass |  |
| paragraph_f_age_state_election_unknown_fails_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| paragraph_f_age_state_election_unknown_fails_closed | q_medicaid_applicant_under_state_plan_age | pass |  |
| paragraph_f_age_state_election_unknown_fails_closed | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| paragraph_f_age_state_election_unknown_fails_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| paragraph_f_age_state_election_unknown_fails_closed | q_medicaid_scalar_contract_valid | pass |  |
| paragraph_h_3_elected_method_with_unresolved_facts_fails_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| paragraph_h_3_elected_method_with_unresolved_facts_fails_closed | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| paragraph_h_3_elected_method_with_unresolved_facts_fails_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| paragraph_h_3_elected_method_with_unresolved_facts_fails_closed | q_medicaid_scalar_contract_valid | pass |  |
| section_435_119_higher_age_election_is_operational | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| section_435_119_higher_age_election_is_operational | q_medicaid_adult_group_eligible | pass |  |
| section_435_119_higher_age_election_is_operational | q_medicaid_applicant_lives_with_dependent_child_under_state_selected_age | pass |  |
| section_435_119_higher_age_election_is_operational | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| section_435_119_higher_age_election_is_operational | q_medicaid_scalar_contract_valid | pass |  |
| section_435_119_higher_age_election_is_operational | q_medicaid_section_435_119_dependent_child_age_threshold | pass |  |
| section_435_119_higher_age_outside_20_or_21_fails_closed | q_medicaid_adult_group_eligible | pass |  |
| section_435_119_higher_age_outside_20_or_21_fails_closed | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| section_435_119_higher_age_outside_20_or_21_fails_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| section_435_119_higher_age_outside_20_or_21_fails_closed | q_medicaid_scalar_contract_valid | pass |  |
| family_size_fpl_correspondence_unattested_fails_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| family_size_fpl_correspondence_unattested_fails_closed | q_medicaid_current_month_household_pre_disregard_magi | pass |  |
| family_size_fpl_correspondence_unattested_fails_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| family_size_fpl_correspondence_unattested_fails_closed | q_medicaid_scalar_contract_valid | pass |  |
| family_size_fpl_amount_mismatch_with_true_attestation_fails_closed | q_eligible_under_highest_applicable_magi_income_standard | pass |  |
| family_size_fpl_amount_mismatch_with_true_attestation_fails_closed | q_internal_eligible_under_highest_applicable_magi_income_standard | pass |  |
| family_size_fpl_amount_mismatch_with_true_attestation_fails_closed | q_medicaid_adult_group_eligible | pass |  |
| family_size_fpl_amount_mismatch_with_true_attestation_fails_closed | q_medicaid_current_month_federal_poverty_level_amount | pass |  |
| family_size_fpl_amount_mismatch_with_true_attestation_fails_closed | q_medicaid_magi_household_runtime_inputs_valid | pass |  |
| family_size_fpl_amount_mismatch_with_true_attestation_fails_closed | q_medicaid_scalar_contract_valid | pass |  |
| canonical_applicant_under_state_plan_age_positive_coverage | q_medicaid_applicant_under_state_plan_age | pass |  |

