# Migration ledger: us_statutes_26_24

Source: Axiom RuleSpec — sources/us/statutes/26/24/h.yaml, sources/us/statutes/26/24.yaml
Translator: LE2 migration/rulespec
Date: 2026-12-31
Source licence: CC-BY-4.0 (rulespec-us, Axiom Foundation)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 70 |
| approximated | 0 |
| residue | 0 |
| **total** | 70 |

Fidelity: **28 of 28** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| us:statutes/26/24/h#dependent_of_tax_unit | data_relation | encoded | data relation -> a two-place sentence the scenario states | *a person* is a dependent of *a tax unit* |  |
| us:statutes/26/24/h#ctc_child_amount_under_subsection_h | parameter | encoded | parameter -> a fact, cited | the ctc child amount under subsection h is *an amount* |  |
| us:statutes/26/24/h#ctc_joint_phase_out_threshold_under_subsection_h | parameter | encoded | parameter -> a fact, cited | the ctc joint phase out threshold under subsection h is *an amount* |  |
| us:statutes/26/24/h#ctc_other_phase_out_threshold_under_subsection_h | parameter | encoded | parameter -> a fact, cited | the ctc other phase out threshold under subsection h is *an amount* |  |
| us:statutes/26/24/h#ctc_other_dependent_amount_under_subsection_h | parameter | encoded | parameter -> a fact, cited | the ctc other dependent amount under subsection h is *an amount* |  |
| us:statutes/26/24/h#ctc_refundable_per_child_cap_under_subsection_h | parameter | encoded | parameter -> a fact, cited | the ctc refundable per child cap under subsection h is *an amount* |  |
| us:statutes/26/24/h#ctc_refundable_phase_in_threshold_under_subsection_h | parameter | encoded | parameter -> a fact, cited | the ctc refundable phase in threshold under subsection h is *an amount* |  |
| us:statutes/26/24/h#ctc_child_ssn_requirement_satisfied_under_subsection_h | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is ctc child ssn requirement satisfied under subsection h |  |
| us:statutes/26/24/h#ctc_child_credit_disallowed_by_ssn_requirement_under_subsection_h | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is ctc child credit disallowed by ssn requirement under subsection h |  |
| us:statutes/26/24/h#ctc_qualifying_child_under_subsection_h | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is ctc qualifying child under subsection h |  |
| us:statutes/26/24/h#ctc_other_dependent_under_subsection_h | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is ctc other dependent under subsection h |  |
| us:statutes/26/24/h#ctc_qualifying_children_under_subsection_h | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc qualifying children under subsection h of *a tax unit* is *a number* |  |
| us:statutes/26/24/h#ctc_other_dependents_under_subsection_h | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc other dependents under subsection h of *a tax unit* is *a number* |  |
| us:statutes/26/24/h#ctc_phase_out_threshold_under_subsection_h | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc phase out threshold under subsection h of *a tax unit* is *an amount* |  |
| us:statutes/26/24/h#ctc_maximum_before_phase_out_under_subsection_h | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc maximum before phase out under subsection h of *a tax unit* is *an amount* |  |
| us:statutes/26/24/h#ctc_refundable_maximum_under_subsection_h | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc refundable maximum under subsection h of *a tax unit* is *an amount* |  |
| us:statutes/26/24#ctc_qualifying_child_of_tax_unit | data_relation | encoded | data relation -> a two-place sentence the scenario states | *a person* is a ctc qualifying child of *a tax unit* |  |
| us:statutes/26/24#ctc_child_amount_base | parameter | encoded | parameter -> a fact, cited | the ctc child amount base is *an amount* |  |
| us:statutes/26/24#ctc_phaseout_reduction_per_increment | parameter | encoded | parameter -> a fact, cited | the ctc phaseout reduction per increment is *an amount* |  |
| us:statutes/26/24#ctc_phaseout_increment | parameter | encoded | parameter -> a fact, cited | the ctc phaseout increment is *an amount* |  |
| us:statutes/26/24#ctc_joint_threshold_base | parameter | encoded | parameter -> a fact, cited | the ctc joint threshold base is *an amount* |  |
| us:statutes/26/24#ctc_unmarried_threshold_base | parameter | encoded | parameter -> a fact, cited | the ctc unmarried threshold base is *an amount* |  |
| us:statutes/26/24#ctc_separate_threshold_base | parameter | encoded | parameter -> a fact, cited | the ctc separate threshold base is *an amount* |  |
| us:statutes/26/24#ctc_child_age_ceiling_exclusive | parameter | encoded | parameter -> a fact, cited | the ctc child age ceiling exclusive is *a number* |  |
| us:statutes/26/24#ctc_full_taxable_year_months | parameter | encoded | parameter -> a fact, cited | the ctc full taxable year months is *a number* |  |
| us:statutes/26/24#ctc_fraud_disallowance_years | parameter | encoded | parameter -> a fact, cited | the ctc fraud disallowance years is *a number* |  |
| us:statutes/26/24#ctc_reckless_disallowance_years | parameter | encoded | parameter -> a fact, cited | the ctc reckless disallowance years is *a number* |  |
| us:statutes/26/24#ctc_modified_adjusted_gross_income | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc modified adjusted gross income of *a tax unit* is *an amount* |  |
| us:statutes/26/24#ctc_qualifying_child | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is ctc qualifying child |  |
| us:statutes/26/24#ctc_child_identification_requirement_satisfied | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is ctc child identification requirement satisfied |  |
| us:statutes/26/24#ctc_qualifying_children_count | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc qualifying children count of *a tax unit* is *a number* |  |
| us:statutes/26/24#ctc_taxpayer_identification_requirement_satisfied | derived | encoded | derived judgment -> a rule concluding a sentence | *a tax unit* is ctc taxpayer identification requirement satisfied |  |
| us:statutes/26/24#ctc_full_taxable_year_requirement_satisfied | derived | encoded | derived judgment -> a rule concluding a sentence | *a tax unit* is ctc full taxable year requirement satisfied |  |
| us:statutes/26/24#ctc_prior_claim_restriction_satisfied | derived | encoded | derived judgment -> a rule concluding a sentence | *a tax unit* is ctc prior claim restriction satisfied |  |
| us:statutes/26/24#ctc_phaseout_threshold_base | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc phaseout threshold base of *a tax unit* is *an amount* |  |
| us:statutes/26/24#ctc_phaseout_threshold | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc phaseout threshold of *a tax unit* is *an amount* |  |
| us:statutes/26/24#ctc_maximum_before_phaseout | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc maximum before phaseout of *a tax unit* is *an amount* |  |
| us:statutes/26/24#ctc_phaseout_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc phaseout amount of *a tax unit* is *an amount* |  |
| us:statutes/26/24#ctc_before_advance_payments | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc before advance payments of *a tax unit* is *an amount* |  |
| us:statutes/26/24#ctc_after_advance_payments | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc after advance payments of *a tax unit* is *an amount* |  |
| input taxpayer_or_spouse_ssn_included_on_return | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is taxpayer or spouse ssn included on return |  |
| input qualifying_child_ssn_included_on_return | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is qualifying child ssn included on return |  |
| input taxpayer_or_spouse_ssn_is_valid_for_subsection_h | input | encoded | a name no rule defines -> a fact the scenario states | the taxpayer or spouse ssn of *a person* is valid for subsection h |  |
| input qualifying_child_ssn_is_valid_for_subsection_h | input | encoded | a name no rule defines -> a fact the scenario states | the qualifying child ssn of *a person* is valid for subsection h |  |
| input ctc_child_satisfies_subsection_c | input | encoded | a name no rule defines -> a fact the scenario states | the ctc child of *a person* satisfies subsection c |  |
| input ctc_person_satisfies_dependency_rules | input | encoded | a name no rule defines -> a fact the scenario states | the ctc person of *a person* satisfies dependency rules |  |
| input noncitizen_exception_to_other_dependent_credit_under_subsection_h | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is noncitizen exception to other dependent credit under subsection h |  |
| input filing_status | input | encoded | a name no rule defines -> a fact the scenario states | the filing status of *a tax unit* is *a code* |  |
| input adjusted_gross_income | input | encoded | a name no rule defines -> a fact the scenario states | the adjusted gross income of *a tax unit* is *an amount* |  |
| input ctc_foreign_earned_income_exclusion_adjustment | input | encoded | a name no rule defines -> a fact the scenario states | the ctc foreign earned income exclusion adjustment of *a tax unit* is *an amount* |  |
| input ctc_possession_income_exclusion_adjustment | input | encoded | a name no rule defines -> a fact the scenario states | the ctc possession income exclusion adjustment of *a tax unit* is *an amount* |  |
| input ctc_puerto_rico_income_exclusion_adjustment | input | encoded | a name no rule defines -> a fact the scenario states | the ctc puerto rico income exclusion adjustment of *a tax unit* is *an amount* |  |
| input ctc_child_satisfies_dependency_rules | input | encoded | a name no rule defines -> a fact the scenario states | the ctc child of *a person* satisfies dependency rules |  |
| input age | input | encoded | a name no rule defines -> a fact the scenario states | the age of *a person* is *a number* |  |
| input ctc_child_deduction_allowed | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is ctc child deduction allowed |  |
| input certain_noncitizen_exception_applies | input | encoded | a name no rule defines -> a fact the scenario states | the certain noncitizen exception of *a person* applies |  |
| input qualifying_child_name_included_on_return | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is qualifying child name included on return |  |
| input qualifying_child_tin_included_on_return | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is qualifying child tin included on return |  |
| input qualifying_child_tin_issued_on_or_before_return_due_date | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is qualifying child tin issued on or before return due date |  |
| input ctc_child_missing_identification | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is ctc child missing identification |  |
| input taxpayer_identification_number_issued_after_return_due_date | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is taxpayer identification number issued after return due date |  |
| input taxable_year_months | input | encoded | a name no rule defines -> a fact the scenario states | the taxable year months of *a tax unit* is *a number* |  |
| input taxable_year_closed_by_reason_of_taxpayer_death | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is taxable year closed by reason of taxpayer death |  |
| input ctc_fraud_disallowance_period_applies | input | encoded | a name no rule defines -> a fact the scenario states | the ctc fraud disallowance period of *a tax unit* applies |  |
| input ctc_reckless_or_intentional_disregard_disallowance_period_applies | input | encoded | a name no rule defines -> a fact the scenario states | the ctc reckless or intentional disregard disallowance period of *a tax unit* applies |  |
| input prior_deficiency_denial_without_required_eligibility_information | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is prior deficiency denial without required eligibility information |  |
| input ctc_phaseout_joint_threshold_applies | input | encoded | a name no rule defines -> a fact the scenario states | the ctc phaseout joint threshold of *a tax unit* applies |  |
| input ctc_phaseout_separate_threshold_applies | input | encoded | a name no rule defines -> a fact the scenario states | the ctc phaseout separate threshold of *a tax unit* applies |  |
| input ctc_subsection_h_special_rules_apply | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is ctc subsection h special rules apply |  |
| input ctc_advance_payments_received | input | encoded | a name no rule defines -> a fact the scenario states | the ctc advance payments received of *a tax unit* is *an amount* |  |

## Wording to review

1 sentence(s) have a place without a good name: it is called *a value* because the source's own name repeats a word of the sentence, or it still repeats one. The meaning is not affected; a better wording is a person's to give.

- `the ctc person of *a person* satisfies dependency rules`

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| qualifying_child_person_positive_and_identification | q_ctc_child_age_ceiling_exclusive | pass |  |
| qualifying_child_person_positive_and_identification | q_ctc_child_identification_requirement_satisfied | pass |  |
| qualifying_child_person_positive_and_identification | q_ctc_qualifying_child | pass |  |
| qualifying_child_noncitizen_exception_not_holds | q_ctc_child_identification_requirement_satisfied | pass |  |
| qualifying_child_noncitizen_exception_not_holds | q_ctc_qualifying_child | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_after_advance_payments | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_before_advance_payments | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_child_amount_base | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_fraud_disallowance_years | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_full_taxable_year_months | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_full_taxable_year_requirement_satisfied | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_joint_threshold_base | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_maximum_before_phaseout | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_modified_adjusted_gross_income | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_phaseout_amount | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_phaseout_increment | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_phaseout_reduction_per_increment | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_phaseout_threshold | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_phaseout_threshold_base | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_prior_claim_restriction_satisfied | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_qualifying_children_count | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_reckless_disallowance_years | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_separate_threshold_base | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_taxpayer_identification_requirement_satisfied | pass |  |
| post_2017_joint_credit_composes_subsection_h_and_phaseout | q_ctc_unmarried_threshold_base | pass |  |
| taxpayer_tin_after_due_date_disallows_credit | q_ctc_after_advance_payments | pass |  |
| taxpayer_tin_after_due_date_disallows_credit | q_ctc_before_advance_payments | pass |  |
| taxpayer_tin_after_due_date_disallows_credit | q_ctc_taxpayer_identification_requirement_satisfied | pass |  |

