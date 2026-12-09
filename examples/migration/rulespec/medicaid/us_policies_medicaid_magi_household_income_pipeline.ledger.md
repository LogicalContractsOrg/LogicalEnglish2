# Migration ledger: us_policies_medicaid_magi_household_income_pipeline

Source: Axiom RuleSpec — sources/us/regulations/42-cfr/435/603/e.yaml, sources/us/regulations/42-cfr/435/603/d.yaml, sources/us/regulations/42-cfr/435/603/f.yaml, sources/us/regulations/42-cfr/435/603/h.yaml, sources/us/regulations/42-cfr/435/603/i.yaml, sources/us/regulations/42-cfr/435/119.yaml, sources/us/statutes/26/36B/b.yaml, sources/us/policies/medicaid/magi_household_income_pipeline.yaml
Translator: LE2 migration/rulespec
Date: 2026-12-09
Source licence: CC-BY-4.0 (rulespec-us, Axiom Foundation)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 264 |
| approximated | 1 |
| residue | 0 |
| **total** | 265 |

Fidelity: **314 of 315** source test expectation(s) reproduced (99.7%); 0 fail, 1 could not be run.

**9 further expectation(s) are pending** (the engine does not reproduce this case of the test file (fail)): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| us:regulations/42-cfr/435/603/e#payment_excluded_from_magi_based_income | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_payment_excluded_from_magi_based_income |  |
| us:regulations/42-cfr/435/603/e#magi_based_income | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_magi_based_income |  |
| us:regulations/42-cfr/435/603/d#household_member_income_excluded | derived | encoded | derived judgment -> a rule concluding a sentence | rs_household_member_income_excluded |  |
| us:regulations/42-cfr/435/603/d#household_member_counted_magi_based_income | derived | encoded | derived value -> a rule, the formula's names as conditions | rs_household_member_counted_magi_based_income |  |
| us:regulations/42-cfr/435/603/d#state_option_available_cash_support_included | derived | encoded | derived value -> a rule, the formula's names as conditions | rs_state_option_available_cash_support_included |  |
| us:regulations/42-cfr/435/603/d#member_of_individuals_household | data_relation | encoded | data relation -> a two-place sentence the scenario states | rs_member_of_individuals_household |  |
| us:regulations/42-cfr/435/603/d#fpl_five_percentage_point_disregard_rate | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | rs_fpl_five_percentage_point_disregard_rate |  |
| us:regulations/42-cfr/435/603/d#fpl_five_percentage_point_disregard_amount | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_fpl_five_percentage_point_disregard_amount |  |
| us:regulations/42-cfr/435/603/f#state_plan_child_age_threshold | parameter | encoded | parameter -> a fact, cited | rs_state_plan_child_age_threshold |  |
| us:regulations/42-cfr/435/603/f#state_plan_full_time_student_age_threshold | parameter | encoded | parameter -> a fact, cited | rs_state_plan_full_time_student_age_threshold |  |
| us:regulations/42-cfr/435/603/f#under_state_plan_age | derived | encoded | derived judgment -> a rule concluding a sentence | rs_under_state_plan_age |  |
| us:regulations/42-cfr/435/603/f#tax_dependent_exception_uses_non_filer_household_rules | derived | encoded | derived judgment -> a rule concluding a sentence | rs_tax_dependent_exception_uses_non_filer_household_rules |  |
| us:regulations/42-cfr/435/603/f#non_filer_household_rules_apply | derived | encoded | derived judgment -> a rule concluding a sentence | rs_non_filer_household_rules_apply |  |
| us:regulations/42-cfr/435/603/f#basic_taxpayer_household_member | derived | encoded | derived judgment -> a rule concluding a sentence | rs_basic_taxpayer_household_member |  |
| us:regulations/42-cfr/435/603/f#claimed_tax_dependent_household_member | derived | encoded | derived judgment -> a rule concluding a sentence | rs_claimed_tax_dependent_household_member |  |
| us:regulations/42-cfr/435/603/f#non_filer_household_member | derived | encoded | derived judgment -> a rule concluding a sentence | rs_non_filer_household_member |  |
| us:regulations/42-cfr/435/603/f#spouse_included_in_household | derived | encoded | derived judgment -> a rule concluding a sentence | rs_spouse_included_in_household |  |
| us:regulations/42-cfr/435/603/f#medicaid_household_member | derived | encoded | derived judgment -> a rule concluding a sentence | rs_medicaid_household_member |  |
| us:regulations/42-cfr/435/603/h#current_monthly_budget_period_required_for_applicant_or_new_enrollee | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_current_monthly_budget_period_required_for_applicant_or_new_enrollee |  |
| us:regulations/42-cfr/435/603/h#current_beneficiary_current_monthly_budget_period_available | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_current_beneficiary_current_monthly_budget_period_available |  |
| us:regulations/42-cfr/435/603/h#current_beneficiary_projected_annual_budget_period_available | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_current_beneficiary_projected_annual_budget_period_available |  |
| us:regulations/42-cfr/435/603/h#reasonably_predictable_future_change_budget_adjustment_available | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_reasonably_predictable_future_change_budget_adjustment_available |  |
| us:regulations/42-cfr/435/603/i#fpl_threshold_for_alternative_household_income_method | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | rs_fpl_threshold_for_alternative_household_income_method |  |
| us:regulations/42-cfr/435/603/i#alternative_household_income_method_required_for_medicaid_financial_eligibility | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_alternative_household_income_method_required_for_medicaid_financial_eligibility |  |
| us:regulations/42-cfr/435/119#adult_group_minimum_age | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | rs_adult_group_minimum_age |  |
| us:regulations/42-cfr/435/119#adult_group_maximum_age | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | rs_adult_group_maximum_age |  |
| us:regulations/42-cfr/435/119#adult_group_income_limit_fpl_ratio | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | rs_adult_group_income_limit_fpl_ratio |  |
| us:regulations/42-cfr/435/119#dependent_child_default_age_threshold | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | rs_dependent_child_default_age_threshold |  |
| us:regulations/42-cfr/435/119#dependent_child_age_threshold | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_dependent_child_age_threshold |  |
| us:regulations/42-cfr/435/119#adult_group_age_eligible | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_adult_group_age_eligible |  |
| us:regulations/42-cfr/435/119#parent_or_caretaker_relative_blocked_by_dependent_child | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_parent_or_caretaker_relative_blocked_by_dependent_child |  |
| us:regulations/42-cfr/435/119#adult_group_eligible | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_adult_group_eligible |  |
| us:statutes/26/36B/b#coverage_months | data_relation | encoded | data relation -> a two-place sentence the scenario states | rs_coverage_months |  |
| us:statutes/26/36B/b#required_contribution_annual_to_monthly_divisor | parameter | encoded | parameter -> a fact, cited | rs_required_contribution_annual_to_monthly_divisor |  |
| us:statutes/26/36B/b#required_monthly_contribution | derived | encoded | derived value -> a rule, the formula's names as conditions | rs_required_monthly_contribution |  |
| us:statutes/26/36B/b#premium_assistance_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | rs_premium_assistance_amount |  |
| us:statutes/26/36B/b#premium_assistance_credit_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | rs_premium_assistance_credit_amount |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_household_candidate_row_for_applicant | data_relation | encoded | data relation -> a two-place sentence the scenario states | rs_medicaid_household_candidate_row_for_applicant |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_household_member_of_applicant | derived_relation | encoded | derived relation, 1 version(s) guarded by the calculation date | rs_medicaid_household_member_of_applicant |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_applicant_under_state_plan_age | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_medicaid_applicant_under_state_plan_age |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_candidate_under_state_plan_age | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_household_row_candidate_under_state_plan_age |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_applicant_under_state_plan_age | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_household_row_applicant_under_state_plan_age |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_applicant_uses_non_filer_household_rules | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_household_row_applicant_uses_non_filer_household_rules |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_matches_paragraph_f_3_relationship_body | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_household_row_matches_paragraph_f_3_relationship_body |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_paragraph_f_5_fallback_member | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_household_row_paragraph_f_5_fallback_member |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_internal_medicaid_household_member | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_household_row_internal_medicaid_household_member |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_magi_excluded_from_this_applicant_household | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_household_row_magi_excluded_from_this_applicant_household |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_current_month_counted_magi | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_household_row_current_month_counted_magi |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_projected_annual_counted_magi | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_household_row_projected_annual_counted_magi |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_inputs_valid | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_household_row_inputs_valid |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_household_member_for_applicant | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_medicaid_household_member_for_applicant |  |
| us:policies/medicaid/magi_household_income_pipeline#household_row_is_valid_applicant_member | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_household_row_is_valid_applicant_member |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_household_relation_has_exactly_one_applicant_row | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_medicaid_household_relation_has_exactly_one_applicant_row |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_household_relation_rows_valid | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_medicaid_household_relation_rows_valid |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_household_relation_applicant_facts_consistent | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_medicaid_household_relation_applicant_facts_consistent |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_household_relation_contract_valid | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_medicaid_household_relation_contract_valid |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_budget_status_contract_valid | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_medicaid_budget_status_contract_valid |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_current_month_budget_basis_selected | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_medicaid_current_month_budget_basis_selected |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_projected_annual_budget_basis_selected | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_medicaid_projected_annual_budget_basis_selected |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_budget_period_contract_valid | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_medicaid_budget_period_contract_valid |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_scalar_contract_valid | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_medicaid_scalar_contract_valid |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_cash_support_contract_valid_for_selected_basis | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_medicaid_cash_support_contract_valid_for_selected_basis |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_current_month_cash_support_included | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_internal_current_month_cash_support_included |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_projected_annual_cash_support_included | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_internal_projected_annual_cash_support_included |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_current_month_household_pre_disregard_magi | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_internal_current_month_household_pre_disregard_magi |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_projected_annual_household_pre_disregard_magi | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_internal_projected_annual_household_pre_disregard_magi |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_current_month_relation_orientation_witness | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_internal_current_month_relation_orientation_witness |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_current_month_federal_poverty_level_amount | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_internal_current_month_federal_poverty_level_amount |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_selected_budget_period_household_income_as_fraction_of_fpl | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_internal_selected_budget_period_household_income_as_fraction_of_fpl |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_household_income_after_five_percentage_point_subtraction_as_fraction_of_fpl | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_internal_household_income_after_five_percentage_point_subtraction_as_fraction_of_fpl |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_five_percentage_point_disregard_changes_overall_magi_eligibility | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_internal_five_percentage_point_disregard_changes_overall_magi_eligibility |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_household_eligibility_comparison_income_as_fraction_of_fpl | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_internal_household_eligibility_comparison_income_as_fraction_of_fpl |  |
| us:policies/medicaid/magi_household_income_pipeline#internal_eligible_under_highest_applicable_magi_income_standard | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_internal_eligible_under_highest_applicable_magi_income_standard |  |
| us:policies/medicaid/magi_household_income_pipeline#paragraph_i_alternative_household_income_method_required | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_paragraph_i_alternative_household_income_method_required |  |
| us:policies/medicaid/magi_household_income_pipeline#paragraph_j_magi_based_methods_do_not_apply | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_paragraph_j_magi_based_methods_do_not_apply |  |
| us:policies/medicaid/magi_household_income_pipeline#paragraph_k_special_methodology_applies | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_paragraph_k_special_methodology_applies |  |
| us:policies/medicaid/magi_household_income_pipeline#paragraph_c_routes_to_paragraph_d_household_income | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_paragraph_c_routes_to_paragraph_d_household_income |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_magi_household_runtime_inputs_valid | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_medicaid_magi_household_runtime_inputs_valid |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_current_month_cash_support_included | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_medicaid_current_month_cash_support_included |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_projected_annual_cash_support_included | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_medicaid_projected_annual_cash_support_included |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_current_month_household_pre_disregard_magi | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_medicaid_current_month_household_pre_disregard_magi |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_projected_annual_household_pre_disregard_magi | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_medicaid_projected_annual_household_pre_disregard_magi |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_current_month_federal_poverty_level_amount | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_medicaid_current_month_federal_poverty_level_amount |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_projected_annual_federal_poverty_level_amount | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_medicaid_projected_annual_federal_poverty_level_amount |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_current_month_five_percentage_point_disregard_amount | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_medicaid_current_month_five_percentage_point_disregard_amount |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_projected_annual_five_percentage_point_disregard_amount | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_medicaid_projected_annual_five_percentage_point_disregard_amount |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_selected_budget_period_household_income_as_fraction_of_fpl | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_medicaid_selected_budget_period_household_income_as_fraction_of_fpl |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_household_income_after_five_percentage_point_subtraction_as_fraction_of_fpl | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_medicaid_household_income_after_five_percentage_point_subtraction_as_fraction_of_fpl |  |
| us:policies/medicaid/magi_household_income_pipeline#five_percentage_point_disregard_changes_overall_magi_eligibility | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_five_percentage_point_disregard_changes_overall_magi_eligibility |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_household_eligibility_comparison_income_as_fraction_of_fpl | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_medicaid_household_eligibility_comparison_income_as_fraction_of_fpl |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_current_month_household_eligibility_comparison_income | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_medicaid_current_month_household_eligibility_comparison_income |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_projected_annual_household_eligibility_comparison_income | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_medicaid_projected_annual_household_eligibility_comparison_income |  |
| us:policies/medicaid/magi_household_income_pipeline#eligible_under_highest_applicable_magi_income_standard | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_eligible_under_highest_applicable_magi_income_standard |  |
| us:policies/medicaid/magi_household_income_pipeline#adult_group_applicant_comparison_income_as_fraction_of_fpl | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_adult_group_applicant_comparison_income_as_fraction_of_fpl |  |
| us:policies/medicaid/magi_household_income_pipeline#parent_or_caretaker_applicant_income_at_or_below_state_plan_standard | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_parent_or_caretaker_applicant_income_at_or_below_state_plan_standard |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_section_435_119_higher_age_minimum | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | rs_medicaid_section_435_119_higher_age_minimum |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_section_435_119_higher_age_maximum | parameter | encoded | parameter -> a fact, cited, 1 version(s) guarded by the calculation date | rs_medicaid_section_435_119_higher_age_maximum |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_section_435_119_dependent_child_age_threshold | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_medicaid_section_435_119_dependent_child_age_threshold |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_applicant_lives_with_dependent_child_under_state_selected_age | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_medicaid_applicant_lives_with_dependent_child_under_state_selected_age |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_adult_group_eligible | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_medicaid_adult_group_eligible |  |
| us:policies/medicaid/magi_household_income_pipeline#medicaid_parent_or_caretaker_relative_eligible | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_medicaid_parent_or_caretaker_relative_eligible |  |
| input scholarship_award_or_fellowship_grant_used_for_education_purposes | input | encoded | a name no rule defines -> a fact the scenario states | rs_scholarship_award_or_fellowship_grant_used_for_education_purposes |  |
| input scholarship_award_or_fellowship_grant_used_for_living_expenses | input | encoded | a name no rule defines -> a fact the scenario states | rs_scholarship_award_or_fellowship_grant_used_for_living_expenses |  |
| input distribution_from_alaska_native_corporation_or_settlement_trust | input | encoded | a name no rule defines -> a fact the scenario states | rs_distribution_from_alaska_native_corporation_or_settlement_trust |  |
| input distribution_from_trust_or_restricted_property_under_secretary_of_interior_supervision | input | encoded | a name no rule defines -> a fact the scenario states | rs_distribution_from_trust_or_restricted_property_under_secretary_of_interior_supervision |  |
| input payment_from_rights_in_trust_or_restricted_land | input | encoded | a name no rule defines -> a fact the scenario states | rs_payment_from_rights_in_trust_or_restricted_land |  |
| input payment_from_federally_protected_off_reservation_natural_resource_rights | input | encoded | a name no rule defines -> a fact the scenario states | rs_payment_from_federally_protected_off_reservation_natural_resource_rights |  |
| input distribution_from_natural_resource_real_property_interest_on_or_near_reservation | input | encoded | a name no rule defines -> a fact the scenario states | rs_distribution_from_natural_resource_real_property_interest_on_or_near_reservation |  |
| input distribution_from_exercise_of_federally_protected_real_property_rights | input | encoded | a name no rule defines -> a fact the scenario states | rs_distribution_from_exercise_of_federally_protected_real_property_rights |  |
| input payment_from_cultural_religious_traditional_or_subsistence_item_or_right | input | encoded | a name no rule defines -> a fact the scenario states | rs_payment_from_cultural_religious_traditional_or_subsistence_item_or_right |  |
| input student_financial_assistance_under_bureau_of_indian_affairs_education_program | input | encoded | a name no rule defines -> a fact the scenario states | rs_student_financial_assistance_under_bureau_of_indian_affairs_education_program |  |
| input payment_is_income_under_section_36B_d_2_B_methodologies | input | encoded | a name no rule defines -> a fact the scenario states | rs_payment_is_income_under_section_36B_d_2_B_methodologies |  |
| input payment_received_as_lump_sum | input | encoded | a name no rule defines -> a fact the scenario states | rs_payment_received_as_lump_sum |  |
| input lump_sum_received_in_current_month | input | encoded | a name no rule defines -> a fact the scenario states | rs_lump_sum_received_in_current_month |  |
| input payment_amount | input | encoded | a name no rule defines -> a fact the scenario states | rs_payment_amount |  |
| input included_in_household_of_natural_adopted_or_step_parent | input | encoded | a name no rule defines -> a fact the scenario states | rs_included_in_household_of_natural_adopted_or_step_parent |  |
| input expected_required_to_file_return_under_6012_a_1 | input | encoded | a name no rule defines -> a fact the scenario states | rs_expected_required_to_file_return_under_6012_a_1 |  |
| input tax_dependent_described_in_paragraph_f_2_i | input | encoded | a name no rule defines -> a fact the scenario states | rs_tax_dependent_described_in_paragraph_f_2_i |  |
| input state_option_includes_actually_available_cash_support | input | encoded | a name no rule defines -> a fact the scenario states | rs_state_option_includes_actually_available_cash_support |  |
| input cash_support_exceeds_nominal_amount | input | encoded | a name no rule defines -> a fact the scenario states | rs_cash_support_exceeds_nominal_amount |  |
| input actually_available_cash_support_provided_by_claiming_taxpayer | input | encoded | a name no rule defines -> a fact the scenario states | rs_actually_available_cash_support_provided_by_claiming_taxpayer |  |
| input federal_poverty_level_for_applicable_family_size | input | encoded | a name no rule defines -> a fact the scenario states | rs_federal_poverty_level_for_applicable_family_size |  |
| input person_age | input | encoded | a name no rule defines -> a fact the scenario states | rs_person_age |  |
| input state_plan_elects_full_time_student_age_21 | input | encoded | a name no rule defines -> a fact the scenario states | rs_state_plan_elects_full_time_student_age_21 |  |
| input person_is_full_time_student | input | encoded | a name no rule defines -> a fact the scenario states | rs_person_is_full_time_student |  |
| input tax_dependent_is_not_spouse_or_child_of_claiming_taxpayer | input | encoded | a name no rule defines -> a fact the scenario states | rs_tax_dependent_is_not_spouse_or_child_of_claiming_taxpayer |  |
| input expected_to_be_claimed_by_one_parent_and_living_with_both_parents_and_parents_do_not_expect_joint_return | input | encoded | a name no rule defines -> a fact the scenario states | rs_expected_to_be_claimed_by_one_parent_and_living_with_both_parents_and_parents_do_not_expect_joint_return |  |
| input expected_to_be_claimed_by_non_custodial_parent | input | encoded | a name no rule defines -> a fact the scenario states | rs_expected_to_be_claimed_by_non_custodial_parent |  |
| input expects_to_file_federal_tax_return | input | encoded | a name no rule defines -> a fact the scenario states | rs_expects_to_file_federal_tax_return |  |
| input expects_to_be_claimed_as_tax_dependent | input | encoded | a name no rule defines -> a fact the scenario states | rs_expects_to_be_claimed_as_tax_dependent |  |
| input individual_expects_to_file_tax_return | input | encoded | a name no rule defines -> a fact the scenario states | rs_individual_expects_to_file_tax_return |  |
| input individual_expects_to_be_claimed_as_tax_dependent_by_another_taxpayer | input | encoded | a name no rule defines -> a fact the scenario states | rs_individual_expects_to_be_claimed_as_tax_dependent_by_another_taxpayer |  |
| input candidate_is_the_individual | input | encoded | a name no rule defines -> a fact the scenario states | rs_candidate_is_the_individual |  |
| input individual_expects_to_claim_candidate_as_tax_dependent | input | encoded | a name no rule defines -> a fact the scenario states | rs_individual_expects_to_claim_candidate_as_tax_dependent |  |
| input taxpayer_can_reasonably_establish_candidate_as_tax_dependent | input | encoded | a name no rule defines -> a fact the scenario states | rs_taxpayer_can_reasonably_establish_candidate_as_tax_dependent |  |
| input candidate_is_in_household_of_taxpayer_claiming_individual | input | encoded | a name no rule defines -> a fact the scenario states | rs_candidate_is_in_household_of_taxpayer_claiming_individual |  |
| input candidate_lives_with_individual | input | encoded | a name no rule defines -> a fact the scenario states | rs_candidate_lives_with_individual |  |
| input candidate_is_individuals_spouse | input | encoded | a name no rule defines -> a fact the scenario states | rs_candidate_is_individuals_spouse |  |
| input candidate_is_individuals_child | input | encoded | a name no rule defines -> a fact the scenario states | rs_candidate_is_individuals_child |  |
| input candidate_under_state_plan_age | input | encoded | a name no rule defines -> a fact the scenario states | rs_candidate_under_state_plan_age |  |
| input individual_under_state_plan_age | input | encoded | a name no rule defines -> a fact the scenario states | rs_individual_under_state_plan_age |  |
| input candidate_is_individuals_parent | input | encoded | a name no rule defines -> a fact the scenario states | rs_candidate_is_individuals_parent |  |
| input candidate_is_individuals_sibling | input | encoded | a name no rule defines -> a fact the scenario states | rs_candidate_is_individuals_sibling |  |
| input individual_is_applicant_for_medicaid | input | encoded | a name no rule defines -> a fact the scenario states | rs_individual_is_applicant_for_medicaid |  |
| input individual_not_receiving_medicaid_benefits_when_eligibility_is_determined | input | encoded | a name no rule defines -> a fact the scenario states | rs_individual_not_receiving_medicaid_benefits_when_eligibility_is_determined |  |
| input individual_is_current_medicaid_beneficiary | input | encoded | a name no rule defines -> a fact the scenario states | rs_individual_is_current_medicaid_beneficiary |  |
| input individual_determined_financially_eligible_using_magi_based_methods | input | encoded | a name no rule defines -> a fact the scenario states | rs_individual_determined_financially_eligible_using_magi_based_methods |  |
| input state_plan_elects_current_monthly_household_income_and_family_size_budget_period | input | encoded | a name no rule defines -> a fact the scenario states | rs_state_plan_elects_current_monthly_household_income_and_family_size_budget_period |  |
| input state_plan_elects_projected_annual_household_income_and_family_size_budget_period_for_remainder_of_current_calendar_year | input | encoded | a name no rule defines -> a fact the scenario states | rs_state_plan_elects_projected_annual_household_income_and_family_size_budget_period_for_remainder_of_current_calendar_year |  |
| input eligibility_determined_under_paragraph_h_1_or_h_2 | input | encoded | a name no rule defines -> a fact the scenario states | rs_eligibility_determined_under_paragraph_h_1_or_h_2 |  |
| input agency_adopts_reasonable_prorated_future_change_method | input | encoded | a name no rule defines -> a fact the scenario states | rs_agency_adopts_reasonable_prorated_future_change_method |  |
| input signed_employment_contract_evidences_future_change | input | encoded | a name no rule defines -> a fact the scenario states | rs_signed_employment_contract_evidences_future_change |  |
| input clear_history_evidences_predictable_income_fluctuations | input | encoded | a name no rule defines -> a fact the scenario states | rs_clear_history_evidences_predictable_income_fluctuations |  |
| input other_clear_indicia_evidence_future_income_or_family_size_change | input | encoded | a name no rule defines -> a fact the scenario states | rs_other_clear_indicia_evidence_future_income_or_family_size_change |  |
| input future_income_or_family_size_change_verified_under_income_and_eligibility_verification_requirements | input | encoded | a name no rule defines -> a fact the scenario states | rs_future_income_or_family_size_change_verified_under_income_and_eligibility_verification_requirements |  |
| input household_income_under_this_section_results_in_medicaid_financial_ineligibility | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_income_under_this_section_results_in_medicaid_financial_ineligibility |  |
| input household_income_under_26_cfr_1_36b_1_e_as_fpl_ratio | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_income_under_26_cfr_1_36b_1_e_as_fpl_ratio |  |
| input state_elected_435_222_higher_age_as_of_march_23_2010 | input | encoded | a name no rule defines -> a fact the scenario states | rs_state_elected_435_222_higher_age_as_of_march_23_2010 |  |
| input state_elected_435_222_higher_age | input | encoded | a name no rule defines -> a fact the scenario states | rs_state_elected_435_222_higher_age |  |
| input person_is_parent_or_caretaker_relative | input | encoded | a name no rule defines -> a fact the scenario states | rs_person_is_parent_or_caretaker_relative |  |
| input person_lives_with_dependent_child_under_age_threshold | input | encoded | a name no rule defines -> a fact the scenario states | rs_person_lives_with_dependent_child_under_age_threshold |  |
| input dependent_child_receiving_medicaid | input | encoded | a name no rule defines -> a fact the scenario states | rs_dependent_child_receiving_medicaid |  |
| input dependent_child_receiving_chip | input | encoded | a name no rule defines -> a fact the scenario states | rs_dependent_child_receiving_chip |  |
| input dependent_child_enrolled_in_minimum_essential_coverage | input | encoded | a name no rule defines -> a fact the scenario states | rs_dependent_child_enrolled_in_minimum_essential_coverage |  |
| input person_is_pregnant | input | encoded | a name no rule defines -> a fact the scenario states | rs_person_is_pregnant |  |
| input person_entitled_to_or_enrolled_in_medicare_part_a_or_b | input | encoded | a name no rule defines -> a fact the scenario states | rs_person_entitled_to_or_enrolled_in_medicare_part_a_or_b |  |
| input person_eligible_and_enrolled_for_mandatory_medicaid_under_subpart_b | input | encoded | a name no rule defines -> a fact the scenario states | rs_person_eligible_and_enrolled_for_mandatory_medicaid_under_subpart_b |  |
| input household_income_as_fraction_of_fpl | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_income_as_fraction_of_fpl |  |
| input household_income_for_taxable_year | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_income_for_taxable_year |  |
| input applicable_percentage_for_taxable_year | input | encoded | a name no rule defines -> a fact the scenario states | rs_applicable_percentage_for_taxable_year |  |
| input monthly_premiums_for_exchange_qualified_health_plans_covering_taxpayer_spouse_or_dependents | input | encoded | a name no rule defines -> a fact the scenario states | rs_monthly_premiums_for_exchange_qualified_health_plans_covering_taxpayer_spouse_or_dependents |  |
| input adjusted_monthly_premium_for_applicable_second_lowest_cost_silver_plan | input | encoded | a name no rule defines -> a fact the scenario states | rs_adjusted_monthly_premium_for_applicable_second_lowest_cost_silver_plan |  |
| input premium_assistance_amount_determined_for_coverage_month | input | encoded | a name no rule defines -> a fact the scenario states | rs_premium_assistance_amount_determined_for_coverage_month |  |
| input medicaid_household_age_state_election_is_known | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_household_age_state_election_is_known |  |
| input medicaid_applicant_age | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_applicant_age |  |
| input medicaid_state_plan_elects_full_time_student_age_21 | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_state_plan_elects_full_time_student_age_21 |  |
| input medicaid_applicant_is_full_time_student | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_applicant_is_full_time_student |  |
| input household_row_age_state_election_is_known | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_age_state_election_is_known |  |
| input household_row_candidate_age | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_candidate_age |  |
| input household_row_state_plan_elects_full_time_student_age_21 | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_state_plan_elects_full_time_student_age_21 |  |
| input household_row_candidate_is_full_time_student | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_candidate_is_full_time_student |  |
| input household_row_applicant_age | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_applicant_age |  |
| input household_row_applicant_is_full_time_student | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_applicant_is_full_time_student |  |
| input household_row_applicant_expects_to_file_federal_tax_return | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_applicant_expects_to_file_federal_tax_return |  |
| input household_row_applicant_expects_to_be_claimed_as_tax_dependent | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_applicant_expects_to_be_claimed_as_tax_dependent |  |
| input household_row_applicant_is_described_in_paragraph_f_2_i | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_applicant_is_described_in_paragraph_f_2_i |  |
| input household_row_applicant_is_described_in_paragraph_f_2_ii | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_applicant_is_described_in_paragraph_f_2_ii |  |
| input household_row_applicant_is_described_in_paragraph_f_2_iii | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_applicant_is_described_in_paragraph_f_2_iii |  |
| input household_row_candidate_is_the_applicant | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_candidate_is_the_applicant |  |
| input household_row_candidate_lives_with_applicant | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_candidate_lives_with_applicant |  |
| input household_row_candidate_is_applicants_spouse | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_candidate_is_applicants_spouse |  |
| input household_row_candidate_is_applicants_child | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_candidate_is_applicants_child |  |
| input household_row_candidate_is_applicants_parent | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_candidate_is_applicants_parent |  |
| input household_row_candidate_is_applicants_sibling | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_candidate_is_applicants_sibling |  |
| input household_row_applicant_expects_to_claim_candidate_as_tax_dependent | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_applicant_expects_to_claim_candidate_as_tax_dependent |  |
| input household_row_candidate_tax_dependency_substantiation_is_resolved | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_candidate_tax_dependency_substantiation_is_resolved |  |
| input household_row_taxpayer_can_reasonably_establish_candidate_as_tax_dependent | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_taxpayer_can_reasonably_establish_candidate_as_tax_dependent |  |
| input household_row_candidate_is_in_household_of_taxpayer_claiming_applicant | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_candidate_is_in_household_of_taxpayer_claiming_applicant |  |
| input household_row_candidate_is_in_household_of_natural_adopted_or_step_parent | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_candidate_is_in_household_of_natural_adopted_or_step_parent |  |
| input household_row_candidate_expected_required_to_file_return_under_6012_a_1 | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_candidate_expected_required_to_file_return_under_6012_a_1 |  |
| input household_row_candidate_is_described_in_paragraph_f_2_i | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_candidate_is_described_in_paragraph_f_2_i |  |
| input household_row_current_month_magi_based_income | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_current_month_magi_based_income |  |
| input household_row_projected_annual_magi_based_income | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_projected_annual_magi_based_income |  |
| input household_row_magi_based_income_streams_are_complete | input | encoded | a name no rule defines -> a fact the scenario states | rs_household_row_magi_based_income_streams_are_complete |  |
| input medicaid_applicant_expects_to_file_federal_tax_return | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_applicant_expects_to_file_federal_tax_return |  |
| input medicaid_applicant_expects_to_be_claimed_as_tax_dependent | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_applicant_expects_to_be_claimed_as_tax_dependent |  |
| input medicaid_applicant_is_described_in_paragraph_f_2_i | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_applicant_is_described_in_paragraph_f_2_i |  |
| input medicaid_applicant_is_described_in_paragraph_f_2_ii | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_applicant_is_described_in_paragraph_f_2_ii |  |
| input medicaid_applicant_is_described_in_paragraph_f_2_iii | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_applicant_is_described_in_paragraph_f_2_iii |  |
| input medicaid_household_relation_candidates_are_complete_and_unique | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_household_relation_candidates_are_complete_and_unique |  |
| input medicaid_budget_status_classification_is_resolved | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_budget_status_classification_is_resolved |  |
| input medicaid_state_plan_budget_period_election_is_known | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_state_plan_budget_period_election_is_known |  |
| input applicable_family_size | input | encoded | a name no rule defines -> a fact the scenario states | rs_applicable_family_size |  |
| input annual_federal_poverty_level_for_applicable_family_size | input | encoded | a name no rule defines -> a fact the scenario states | rs_annual_federal_poverty_level_for_applicable_family_size |  |
| input authoritative_fpl_lookup_family_size | input | encoded | a name no rule defines -> a fact the scenario states | rs_authoritative_fpl_lookup_family_size |  |
| input authoritative_fpl_lookup_annual_guideline_amount | input | encoded | a name no rule defines -> a fact the scenario states | rs_authoritative_fpl_lookup_annual_guideline_amount |  |
| input applicable_family_size_fpl_year_region_and_budget_correspondence_attested | input | encoded | a name no rule defines -> a fact the scenario states | rs_applicable_family_size_fpl_year_region_and_budget_correspondence_attested |  |
| input medicaid_paragraph_b_family_size_computation_is_complete | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_paragraph_b_family_size_computation_is_complete |  |
| input medicaid_paragraph_b_family_size_state_elections_are_known | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_paragraph_b_family_size_state_elections_are_known |  |
| input medicaid_state_elects_count_other_pregnant_household_member_as_one | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_state_elects_count_other_pregnant_household_member_as_one |  |
| input medicaid_state_elects_count_other_pregnant_household_member_as_two | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_state_elects_count_other_pregnant_household_member_as_two |  |
| input medicaid_state_elects_count_other_pregnant_household_member_as_self_plus_expected_children | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_state_elects_count_other_pregnant_household_member_as_self_plus_expected_children |  |
| input highest_applicable_magi_standard_selection_complete_and_unadjusted | input | encoded | a name no rule defines -> a fact the scenario states | rs_highest_applicable_magi_standard_selection_complete_and_unadjusted |  |
| input highest_applicable_magi_income_standard_fpl_ratio | input | encoded | a name no rule defines -> a fact the scenario states | rs_highest_applicable_magi_income_standard_fpl_ratio |  |
| input state_plan_parent_or_caretaker_income_standard_fpl_ratio | input | encoded | a name no rule defines -> a fact the scenario states | rs_state_plan_parent_or_caretaker_income_standard_fpl_ratio |  |
| input medicaid_paragraph_h_3_state_method_election_is_known | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_paragraph_h_3_state_method_election_is_known |  |
| input medicaid_agency_elects_paragraph_h_3_future_change_method | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_agency_elects_paragraph_h_3_future_change_method |  |
| input medicaid_paragraph_h_3_future_change_facts_are_resolved | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_paragraph_h_3_future_change_facts_are_resolved |  |
| input medicaid_selected_income_and_family_size_include_elected_verified_paragraph_h_3_adjustment | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_selected_income_and_family_size_include_elected_verified_paragraph_h_3_adjustment |  |
| input medicaid_section_435_119_c_2_state_election_is_known | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_section_435_119_c_2_state_election_is_known |  |
| input medicaid_state_elected_435_222_higher_age_as_of_march_23_2010 | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_state_elected_435_222_higher_age_as_of_march_23_2010 |  |
| input medicaid_state_elected_435_222_higher_age | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_state_elected_435_222_higher_age |  |
| input medicaid_applicant_has_dependent_child_living_with_them | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_applicant_has_dependent_child_living_with_them |  |
| input medicaid_youngest_dependent_child_living_with_applicant_age | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_youngest_dependent_child_living_with_applicant_age |  |
| input cash_support_provided_by_applicant_to_other_candidate | input | encoded | a name no rule defines -> a fact the scenario states | rs_cash_support_provided_by_applicant_to_other_candidate |  |
| input medicaid_cash_support_state_election_is_known | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_cash_support_state_election_is_known |  |
| input medicaid_state_option_includes_actually_available_cash_support | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_state_option_includes_actually_available_cash_support |  |
| input medicaid_cash_support_nominal_amount_determination_is_resolved | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_cash_support_nominal_amount_determination_is_resolved |  |
| input medicaid_current_month_actually_available_cash_support | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_current_month_actually_available_cash_support |  |
| input medicaid_projected_annual_actually_available_cash_support | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_projected_annual_actually_available_cash_support |  |
| input medicaid_cash_support_exceeds_nominal_amount | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_cash_support_exceeds_nominal_amount |  |
| input medicaid_paragraph_i_alternative_income_facts_are_resolved | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_paragraph_i_alternative_income_facts_are_resolved |  |
| input medicaid_household_income_under_26_cfr_1_36b_1_e_as_fpl_ratio | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_household_income_under_26_cfr_1_36b_1_e_as_fpl_ratio |  |
| input medicaid_eligibility_does_not_require_agency_income_determination | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_eligibility_does_not_require_agency_income_determination |  |
| input age_is_condition_of_medicaid_eligibility | input | encoded | a name no rule defines -> a fact the scenario states | rs_age_is_condition_of_medicaid_eligibility |  |
| input medicaid_eligibility_is_being_determined_on_basis_of_blindness_or_disability | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_eligibility_is_being_determined_on_basis_of_blindness_or_disability |  |
| input medicaid_long_term_care_services_and_supports_eligibility_evaluation | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_long_term_care_services_and_supports_eligibility_evaluation |  |
| input medicaid_medicare_cost_sharing_assistance_eligibility_evaluation | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_medicare_cost_sharing_assistance_eligibility_evaluation |  |
| input medicaid_medically_needy_coverage_eligibility_evaluation | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_medically_needy_coverage_eligibility_evaluation |  |
| input medicaid_eligibility_being_determined_under_section_435_214 | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_eligibility_being_determined_under_section_435_214 |  |
| input medicaid_section_435_214_state_option_elections_are_known | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_section_435_214_state_option_elections_are_known |  |
| input medicaid_agency_uses_section_435_214_individual_only_household_option | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_agency_uses_section_435_214_individual_only_household_option |  |
| input medicaid_agency_uses_section_435_214_count_only_individual_magi_option | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_agency_uses_section_435_214_count_only_individual_magi_option |  |
| input medicaid_agency_uses_section_435_214_family_size_increase_option | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_agency_uses_section_435_214_family_size_increase_option |  |
| input medicaid_paragraph_c_exception_classification_is_resolved | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_paragraph_c_exception_classification_is_resolved |  |
| input medicaid_financial_eligibility_is_being_determined | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_financial_eligibility_is_being_determined |  |
| input medicaid_applicant_is_pregnant | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_applicant_is_pregnant |  |
| input medicaid_applicant_is_entitled_to_or_enrolled_in_medicare_part_a_or_b | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_applicant_is_entitled_to_or_enrolled_in_medicare_part_a_or_b |  |
| input medicaid_applicant_is_eligible_and_enrolled_for_mandatory_medicaid | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_applicant_is_eligible_and_enrolled_for_mandatory_medicaid |  |
| input medicaid_applicant_is_parent_or_caretaker_relative | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_applicant_is_parent_or_caretaker_relative |  |
| input medicaid_dependent_child_receives_medicaid | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_dependent_child_receives_medicaid |  |
| input medicaid_dependent_child_receives_chip | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_dependent_child_receives_chip |  |
| input medicaid_dependent_child_has_minimum_essential_coverage | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_dependent_child_has_minimum_essential_coverage |  |
| input medicaid_applicant_is_spouse_of_parent_or_caretaker_relative_living_with_them | input | encoded | a name no rule defines -> a fact the scenario states | rs_medicaid_applicant_is_spouse_of_parent_or_caretaker_relative_living_with_them |  |
| magi_based_income read by a rule of Person | entity | approximated | a value of Payment read for a Person: the engine evaluates it for the same identifier, and so does the twin | rs_magi_based_income |  |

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
| member_first_relation_orientation_is_observable_and_public_outputs_are_gated | q_medicaid_adult_group_eligible | error | Timeout exceeded |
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

