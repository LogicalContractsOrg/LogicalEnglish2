# Migration ledger: us_statutes_26_24_d

Source: Axiom RuleSpec — sources/us/statutes/26/112.yaml, sources/us/statutes/26/32/c/2.yaml, sources/us/statutes/26/152/c.yaml, sources/us/statutes/26/911/a.yaml, sources/us/statutes/26/931.yaml, sources/us/statutes/26/933.yaml, sources/us/statutes/26/151.yaml, sources/us/statutes/26/7703.yaml, sources/us/policies/irs/rev-proc-2025-32/earned-income-credit.yaml, sources/us/statutes/26/32.yaml, sources/us/statutes/26/24/d.yaml
Translator: LE2 migration/rulespec
Date: 2026-12-31
Source licence: CC-BY-4.0 (rulespec-us, Axiom Foundation)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 226 |
| approximated | 2 |
| residue | 0 |
| **total** | 228 |

Fidelity: **32 of 32** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| us:statutes/26/112#hospitalization_after_combat_zone_termination_limit_years | parameter | encoded | parameter -> a fact, cited | the hospitalization after combat zone termination limit years is *a number* |  |
| us:statutes/26/112#amount_excluded_from_gross_income_by_reason_of_section_112 | derived | encoded | derived value -> a rule, the formula's names as conditions | the amount excluded from gross income by reason of section 112 of *a tax unit* is *an amount* |  |
| us:statutes/26/32/c/2#earned_income_before_section_112_election | derived | encoded | derived value -> a rule, the formula's names as conditions | the earned income before section 112 election of *a tax unit* is *an amount* |  |
| us:statutes/26/32/c/2#earned_income | derived | encoded | derived value -> a rule, the formula's names as conditions | the earned income of *a tax unit* is *an amount* |  |
| us:statutes/26/152/c#abode_fraction_threshold | parameter | encoded | parameter -> a fact, cited | the abode fraction threshold is *a number* |  |
| us:statutes/26/152/c#support_fraction_threshold | parameter | encoded | parameter -> a fact, cited | the support fraction threshold is *a number* |  |
| us:statutes/26/152/c#child_age_limit | parameter | encoded | parameter -> a fact, cited | the child age limit is *a number* |  |
| us:statutes/26/152/c#student_age_limit | parameter | encoded | parameter -> a fact, cited | the student age limit is *a number* |  |
| us:statutes/26/152/c#qualifying_child_relationship | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is qualifying child relationship |  |
| us:statutes/26/152/c#age_requirements_met | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is age requirements met |  |
| us:statutes/26/152/c#individual_filed_joint_return_with_spouse_other_than_only_for_claim_of_refund | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is individual filed joint return with spouse other than only for claim of refund |  |
| us:statutes/26/152/c#parents_claiming_child_do_not_file_joint_return_together | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is parents claiming child do not file joint return together |  |
| us:statutes/26/152/c#qualifying_child_before_tiebreaker | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is qualifying child before tiebreaker |  |
| us:statutes/26/152/c#tiebreaker_treats_individual_as_qualifying_child_of_taxpayer | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is tiebreaker treats individual as qualifying child of taxpayer |  |
| us:statutes/26/152/c#qualifying_child | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is qualifying child |  |
| us:statutes/26/911/a#foreign_earned_income_excluded_from_gross_income | derived | encoded | derived value -> a rule, the formula's names as conditions | the foreign earned income excluded from gross income of *a person* is *an amount* |  |
| us:statutes/26/911/a#housing_cost_amount_excluded_from_gross_income | derived | encoded | derived value -> a rule, the formula's names as conditions | the housing cost amount excluded from gross income of *a person* is *an amount* |  |
| us:statutes/26/911/a#section_911_amount_excluded_from_gross_income | derived | encoded | derived value -> a rule, the formula's names as conditions | the section 911 amount excluded from gross income of *a person* is *an amount* |  |
| us:statutes/26/911/a#section_911_amount_exempt_from_taxation | derived | encoded | derived value -> a rule, the formula's names as conditions | the section 911 amount exempt from taxation of *a person* is *an amount* |  |
| us:statutes/26/931#possession_is_specified_possession | derived | encoded | derived judgment -> a rule concluding a sentence | the possession of *a tax unit* is specified possession |  |
| us:statutes/26/931#amount_excluded_from_gross_income_under_section_931 | derived | encoded | derived value -> a rule, the formula's names as conditions | the amount excluded from gross income under section 931 of *a tax unit* is *an amount* |  |
| us:statutes/26/931#section_931_disallowed_deductions_excluding_section_151 | derived | encoded | derived value -> a rule, the formula's names as conditions | the section 931 disallowed deductions excluding section 151 of *a tax unit* is *an amount* |  |
| us:statutes/26/931#deductions_other_than_section_151_allowed_after_section_931 | derived | encoded | derived value -> a rule, the formula's names as conditions | the deductions other than section 151 allowed after section 931 of *a tax unit* is *an amount* |  |
| us:statutes/26/931#section_931_disallowed_credits | derived | encoded | derived value -> a rule, the formula's names as conditions | the section 931 disallowed credits of *a tax unit* is *an amount* |  |
| us:statutes/26/931#credits_allowed_after_section_931 | derived | encoded | derived value -> a rule, the formula's names as conditions | the credits allowed after section 931 of *a tax unit* is *an amount* |  |
| us:statutes/26/933#puerto_rico_residence_before_change_minimum_years | parameter | encoded | parameter -> a fact, cited | the puerto rico residence before change minimum years is *a number* |  |
| us:statutes/26/933#entire_year_puerto_rico_source_income_excluded | derived | encoded | derived value -> a rule, the formula's names as conditions | the entire year puerto rico source income excluded of *a tax unit* is *an amount* |  |
| us:statutes/26/933#change_year_puerto_rico_source_income_excluded | derived | encoded | derived value -> a rule, the formula's names as conditions | the change year puerto rico source income excluded of *a tax unit* is *an amount* |  |
| us:statutes/26/933#income_excluded_from_gross_income_under_section_933 | derived | encoded | derived value -> a rule, the formula's names as conditions | the income excluded from gross income under section 933 of *a tax unit* is *an amount* |  |
| us:statutes/26/933#section_933_disallowed_deductions_other_than_section_151 | derived | encoded | derived value -> a rule, the formula's names as conditions | the section 933 disallowed deductions other than section 151 of *a tax unit* is *an amount* |  |
| us:statutes/26/933#section_933_disallowed_credits | derived | encoded | derived value -> a rule, the formula's names as conditions | the section 933 disallowed credits of *a tax unit* is *an amount* |  |
| us:statutes/26/151#exemption_individual_of_tax_unit | data_relation | encoded | data relation -> a two-place sentence the scenario states | *a person* is a exemption individual of *a tax unit* |  |
| us:statutes/26/151#senior_deduction_individual_of_tax_unit | data_relation | encoded | data relation -> a two-place sentence the scenario states | *a person* is a senior deduction individual of *a tax unit* |  |
| us:statutes/26/151#statutory_exemption_amount_base | parameter | encoded | parameter -> a fact, cited | the statutory exemption amount base is *an amount* |  |
| us:statutes/26/151#exemption_phaseout_rate_per_increment | parameter | encoded | parameter -> a fact, cited | the exemption phaseout rate per increment is *a rate* |  |
| us:statutes/26/151#exemption_phaseout_increment | parameter | encoded | parameter -> a fact, cited | the exemption phaseout increment is *an amount* |  |
| us:statutes/26/151#exemption_phaseout_increment_separate | parameter | encoded | parameter -> a fact, cited | the exemption phaseout increment separate is *an amount* |  |
| us:statutes/26/151#exemption_phaseout_maximum_percentage | parameter | encoded | parameter -> a fact, cited | the exemption phaseout maximum percentage is *a rate* |  |
| us:statutes/26/151#post_2017_exemption_amount | parameter | encoded | parameter -> a fact, cited | the post 2017 exemption amount is *an amount* |  |
| us:statutes/26/151#senior_deduction_base_amount | parameter | encoded | parameter -> a fact, cited | the senior deduction base amount is *an amount* |  |
| us:statutes/26/151#senior_deduction_age_threshold | parameter | encoded | parameter -> a fact, cited | the senior deduction age threshold is *a number* |  |
| us:statutes/26/151#senior_deduction_phaseout_rate | parameter | encoded | parameter -> a fact, cited | the senior deduction phaseout rate is *a rate* |  |
| us:statutes/26/151#senior_deduction_phaseout_threshold_other | parameter | encoded | parameter -> a fact, cited | the senior deduction phaseout threshold other is *an amount* |  |
| us:statutes/26/151#senior_deduction_phaseout_threshold_joint | parameter | encoded | parameter -> a fact, cited | the senior deduction phaseout threshold joint is *an amount* |  |
| us:statutes/26/151#exemption_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | the exemption amount of *a tax unit* is *an amount* |  |
| us:statutes/26/151#exemption_individual_eligible | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is exemption individual eligible |  |
| us:statutes/26/151#section_151_exemption_deduction | derived | encoded | derived value -> a rule, the formula's names as conditions | the section 151 exemption deduction of *a tax unit* is *an amount* |  |
| us:statutes/26/151#senior_deduction_qualified_individual | derived | encoded | derived judgment -> a rule concluding a sentence | the senior deduction of *a person* qualified individual |  |
| us:statutes/26/151#senior_deduction_modified_adjusted_gross_income | derived | encoded | derived value -> a rule, the formula's names as conditions | the senior deduction modified adjusted gross income of *a tax unit* is *an amount* |  |
| us:statutes/26/151#senior_deduction_phaseout_threshold | derived | encoded | derived value -> a rule, the formula's names as conditions | the senior deduction phaseout threshold of *a tax unit* is *an amount* |  |
| us:statutes/26/151#senior_deduction_amount_per_qualified_individual | derived | encoded | derived value -> a rule, the formula's names as conditions | the senior deduction amount per qualified individual of *a tax unit* is *an amount* |  |
| us:statutes/26/151#senior_deduction_eligible | derived | encoded | derived judgment -> a rule concluding a sentence | *a tax unit* is senior deduction eligible |  |
| us:statutes/26/151#senior_deduction | derived | encoded | derived value -> a rule, the formula's names as conditions | the senior deduction of *a tax unit* is *an amount* |  |
| us:statutes/26/7703#living_apart_child_of_tax_unit | data_relation | encoded | data relation -> a two-place sentence the scenario states | *a person* is a living apart child of *a tax unit* |  |
| us:statutes/26/7703#child_principal_abode_fraction_threshold | parameter | encoded | parameter -> a fact, cited | the child principal abode fraction threshold is *a rate* |  |
| us:statutes/26/7703#household_cost_fraction_threshold | parameter | encoded | parameter -> a fact, cited | the household cost fraction threshold is *a rate* |  |
| us:statutes/26/7703#spouse_absence_period_months | parameter | encoded | parameter -> a fact, cited | the spouse absence period months is *a number* |  |
| us:statutes/26/7703#taxpayer_married_under_general_rule | derived | encoded | derived judgment -> a rule concluding a sentence | *a tax unit* is taxpayer married under general rule |  |
| us:statutes/26/7703#living_apart_child_has_required_abode_and_deduction | derived | encoded | derived judgment -> a rule concluding a sentence | the living apart child of *a person* has required abode and deduction |  |
| us:statutes/26/7703#taxpayer_not_considered_married_when_living_apart | derived | encoded | derived judgment -> a rule concluding a sentence | *a tax unit* is taxpayer not considered married when living apart |  |
| us:statutes/26/7703#taxpayer_considered_married_after_living_apart_rule | derived | encoded | derived judgment -> a rule concluding a sentence | *a tax unit* is taxpayer considered married after living apart rule |  |
| us:policies/irs/rev-proc-2025-32/earned-income-credit#eitc_earned_income_amounts | parameter | encoded | indexed parameter -> one fact per row | the eitc earned income amounts for *a child count* is *an amount* |  |
| us:policies/irs/rev-proc-2025-32/earned-income-credit#eitc_maximum_credit_amounts | parameter | encoded | indexed parameter -> one fact per row | the eitc maximum credit amounts for *a child count* is *an amount* |  |
| us:policies/irs/rev-proc-2025-32/earned-income-credit#eitc_threshold_phaseout_amounts_joint | parameter | encoded | indexed parameter -> one fact per row | the eitc threshold phaseout amounts joint for *a child count* is *an amount* |  |
| us:policies/irs/rev-proc-2025-32/earned-income-credit#eitc_completed_phaseout_amounts_joint | parameter | encoded | indexed parameter -> one fact per row | the eitc completed phaseout amounts joint for *a child count* is *an amount* |  |
| us:policies/irs/rev-proc-2025-32/earned-income-credit#eitc_threshold_phaseout_amounts_other | parameter | encoded | indexed parameter -> one fact per row | the eitc threshold phaseout amounts other for *a child count* is *an amount* |  |
| us:policies/irs/rev-proc-2025-32/earned-income-credit#eitc_completed_phaseout_amounts_other | parameter | encoded | indexed parameter -> one fact per row | the eitc completed phaseout amounts other for *a child count* is *an amount* |  |
| us:policies/irs/rev-proc-2025-32/earned-income-credit#eitc_maximum_investment_income | parameter | encoded | parameter -> a fact, cited | the eitc maximum investment income is *an amount* |  |
| us:statutes/26/32#qualifying_child_of_tax_unit | data_relation | encoded | data relation -> a two-place sentence the scenario states | *a person* is a qualifying child of *a tax unit* |  |
| us:statutes/26/32#eitc_phase_in_rates | parameter | encoded | indexed parameter -> one fact per row | the eitc phase in rates for *a child count* is *a rate* |  |
| us:statutes/26/32#eitc_phase_out_rates | parameter | encoded | indexed parameter -> one fact per row | the eitc phase out rates for *a child count* is *a rate* |  |
| us:statutes/26/32#eitc_childless_minimum_age | parameter | encoded | parameter -> a fact, cited | the eitc childless minimum age is *a number* |  |
| us:statutes/26/32#eitc_childless_age_ceiling_exclusive | parameter | encoded | parameter -> a fact, cited | the eitc childless age ceiling exclusive is *a number* |  |
| us:statutes/26/32#eitc_qualifying_child_base | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is eitc qualifying child base |  |
| us:statutes/26/32#eitc_qualifying_child | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is eitc qualifying child |  |
| us:statutes/26/32#eitc_child_count | derived | encoded | derived value -> a rule, the formula's names as conditions | the eitc child count of *a tax unit* is *a number* |  |
| us:statutes/26/32#eitc_capped_child_count | derived | encoded | derived value -> a rule, the formula's names as conditions | the eitc capped child count of *a tax unit* is *a number* |  |
| us:statutes/26/32#eitc_phase_in_rate | derived | encoded | derived value -> a rule, the formula's names as conditions | the eitc phase in rate of *a tax unit* is *a rate* |  |
| us:statutes/26/32#eitc_phase_out_rate | derived | encoded | derived value -> a rule, the formula's names as conditions | the eitc phase out rate of *a tax unit* is *a rate* |  |
| us:statutes/26/32#eitc_earned_income_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | the eitc earned income amount of *a tax unit* is *an amount* |  |
| us:statutes/26/32#eitc_maximum | derived | encoded | derived value -> a rule, the formula's names as conditions | the eitc maximum of *a tax unit* is *an amount* |  |
| us:statutes/26/32#eitc_phase_out_start | derived | encoded | derived value -> a rule, the formula's names as conditions | the eitc phase out start of *a tax unit* is *an amount* |  |
| us:statutes/26/32#eitc_phase_out_income | derived | encoded | derived value -> a rule, the formula's names as conditions | the eitc phase out income of *a tax unit* is *an amount* |  |
| us:statutes/26/32#eitc_phased_in | derived | encoded | derived value -> a rule, the formula's names as conditions | the eitc phased in of *a tax unit* is *an amount* |  |
| us:statutes/26/32#eitc_reduction | derived | encoded | derived value -> a rule, the formula's names as conditions | the eitc reduction of *a tax unit* is *an amount* |  |
| us:statutes/26/32#eitc_before_eligibility | derived | encoded | derived value -> a rule, the formula's names as conditions | the eitc before eligibility of *a tax unit* is *an amount* |  |
| us:statutes/26/32#eitc_childless_age_eligible | derived | encoded | derived judgment -> a rule concluding a sentence | *a person* is eitc childless age eligible |  |
| us:statutes/26/32#eitc_demographic_eligible | derived | encoded | derived judgment -> a rule concluding a sentence | *a tax unit* is eitc demographic eligible |  |
| us:statutes/26/32#eitc_identification_requirements_satisfied | derived | encoded | derived judgment -> a rule concluding a sentence | *a tax unit* is eitc identification requirements satisfied |  |
| us:statutes/26/32#eitc_investment_income_eligible | derived | encoded | derived judgment -> a rule concluding a sentence | *a tax unit* is eitc investment income eligible |  |
| us:statutes/26/32#eitc_allowed | derived | encoded | derived judgment -> a rule concluding a sentence | *a tax unit* is eitc allowed |  |
| us:statutes/26/32#eitc | derived | encoded | derived value -> a rule, the formula's names as conditions | the eitc of *a tax unit* is *an amount* |  |
| us:statutes/26/24/d#ctc_refundable_phase_in_rate | parameter | encoded | parameter -> a fact, cited | the ctc refundable phase in rate is *a rate* |  |
| us:statutes/26/24/d#ctc_refundable_phase_in_threshold | parameter | encoded | parameter -> a fact, cited | the ctc refundable phase in threshold is *an amount* |  |
| us:statutes/26/24/d#ctc_refundable_min_children_for_ss_excess | parameter | encoded | parameter -> a fact, cited | the ctc refundable min children for ss excess is *a number* |  |
| us:statutes/26/24/d#ctc_social_security_half_share | parameter | encoded | parameter -> a fact, cited | the ctc social security half share is *a rate* |  |
| us:statutes/26/24/d#ctc_phase_in_earned_income_base | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc phase in earned income base of *a tax unit* is *an amount* |  |
| us:statutes/26/24/d#ctc_phase_in_relevant_earnings | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc phase in relevant earnings of *a tax unit* is *an amount* |  |
| us:statutes/26/24/d#ctc_social_security_tax | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc social security tax of *a tax unit* is *an amount* |  |
| us:statutes/26/24/d#ctc_social_security_excess | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc social security excess of *a tax unit* is *an amount* |  |
| us:statutes/26/24/d#ctc_refundable_limitation_increase_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc refundable limitation increase amount of *a tax unit* is *an amount* |  |
| us:statutes/26/24/d#ctc_refundable_tax_increase | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc refundable tax increase of *a tax unit* is *an amount* |  |
| us:statutes/26/24/d#ctc_refundable_cap | derived | encoded | derived value -> a rule, the formula's names as conditions | the ctc refundable cap of *a tax unit* is *an amount* |  |
| us:statutes/26/24/d#ctc_refundable_foreign_income_eligible | derived | encoded | derived judgment -> a rule concluding a sentence | *a tax unit* is ctc refundable foreign income eligible |  |
| us:statutes/26/24/d#refundable_ctc | derived | encoded | derived value -> a rule, the formula's names as conditions | the refundable ctc of *a tax unit* is *an amount* |  |
| us:statutes/26/24/d#non_refundable_ctc | derived | encoded | derived value -> a rule, the formula's names as conditions | the non refundable ctc of *a tax unit* is *an amount* |  |
| input member_below_grade_of_commissioned_officer_in_armed_forces | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is member below grade of commissioned officer in armed forces |  |
| input served_in_combat_zone_during_month | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is served in combat zone during month |  |
| input hospitalized_resulting_from_combat_zone_wounds_disease_or_injury | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is hospitalized resulting from combat zone wounds disease or injury |  |
| input months_beginning_after_combatant_activities_termination | input | encoded | a name no rule defines -> a fact the scenario states | the months beginning after combatant activities termination of *a tax unit* is *a number* |  |
| input vietnam_combat_zone_hospitalization_month_after_january_1978 | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is vietnam combat zone hospitalization month after january 1978 |  |
| input active_service_compensation_as_enlisted_member_excluding_pensions_and_retirement_pay | input | encoded | a name no rule defines -> a fact the scenario states | the active service compensation as enlisted member excluding pensions and retirement pay of *a tax unit* is *an amount* |  |
| input commissioned_officer_in_armed_forces_excluding_commissioned_warrant_officer | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is commissioned officer in armed forces excluding commissioned warrant officer |  |
| input active_service_compensation_as_commissioned_officer_excluding_pensions_and_retirement_pay | input | encoded | a name no rule defines -> a fact the scenario states | the active service compensation as commissioned officer excluding pensions and retirement pay of *a tax unit* is *an amount* |  |
| input maximum_enlisted_amount_for_commissioned_officer_months | input | encoded | a name no rule defines -> a fact the scenario states | the maximum enlisted amount for commissioned officer months of *a tax unit* is *a number* |  |
| input armed_forces_member_in_missing_status_during_vietnam_conflict_as_result_of_conflict | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is armed forces member in missing status during vietnam conflict as result of conflict |  |
| input officially_absent_from_post_of_duty_without_authority | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is officially absent from post of duty without authority |  |
| input armed_forces_missing_status_active_service_compensation | input | encoded | a name no rule defines -> a fact the scenario states | the armed forces missing status active service compensation of *a tax unit* is *an amount* |  |
| input civilian_employee_in_missing_status_during_vietnam_conflict_as_result_of_conflict | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is civilian employee in missing status during vietnam conflict as result of conflict |  |
| input civilian_employee_missing_status_active_service_compensation | input | encoded | a name no rule defines -> a fact the scenario states | the civilian employee missing status active service compensation of *a tax unit* is *an amount* |  |
| input employee_compensation_includible_in_gross_income | input | encoded | a name no rule defines -> a fact the scenario states | the employee compensation includible in gross income of *a tax unit* is *an amount* |  |
| input net_earnings_from_self_employment_after_self_employment_tax_deduction | input | encoded | a name no rule defines -> a fact the scenario states | the net earnings from self employment after self employment tax deduction of *a tax unit* is *an amount* |  |
| input pension_or_annuity_amount | input | encoded | a name no rule defines -> a fact the scenario states | the pension or annuity amount of *a tax unit* is *an amount* |  |
| input nonresident_alien_income_not_connected_with_united_states_business | input | encoded | a name no rule defines -> a fact the scenario states | the nonresident alien income not connected with united states business of *a tax unit* is *an amount* |  |
| input penal_institution_service_compensation | input | encoded | a name no rule defines -> a fact the scenario states | the penal institution service compensation of *a tax unit* is *an amount* |  |
| input subsidized_state_work_activity_service_compensation | input | encoded | a name no rule defines -> a fact the scenario states | the subsidized state work activity service compensation of *a tax unit* is *an amount* |  |
| input taxpayer_elects_to_treat_section_112_excluded_amounts_as_earned_income | input | encoded | a name no rule defines -> a fact the scenario states | the taxpayer of *a tax unit* elects to treat section 112 excluded amounts as earned income |  |
| input individual_is_child_of_taxpayer_or_descendant_of_such_child | input | encoded | a name no rule defines -> a fact the scenario states | the individual of *a person* is child of taxpayer or descendant of such child |  |
| input individual_is_sibling_stepsibling_or_descendant_of_such_relative | input | encoded | a name no rule defines -> a fact the scenario states | the individual of *a person* is sibling stepsibling or descendant of such relative |  |
| input individual_is_permanently_and_totally_disabled | input | encoded | a name no rule defines -> a fact the scenario states | the individual of *a person* is permanently and totally disabled |  |
| input individual_is_younger_than_taxpayer | input | encoded | a name no rule defines -> a fact the scenario states | the individual of *a person* is younger than taxpayer |  |
| input individual_age_at_close_of_calendar_year | input | encoded | a name no rule defines -> a fact the scenario states | the individual age at close of calendar year of *a person* is *a number* |  |
| input individual_is_student | input | encoded | a name no rule defines -> a fact the scenario states | the individual of *a person* is student |  |
| input filing_status | input | encoded | a name no rule defines -> a fact the scenario states | the filing status of *a person* is *a code* |  |
| input return_filed_only_for_claim_of_refund | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is return filed only for claim of refund |  |
| input parents_filing_status | input | encoded | a name no rule defines -> a fact the scenario states | the parents filing status of *a person* is *a code* |  |
| input individual_principal_place_of_abode_with_taxpayer_fraction | input | encoded | a name no rule defines -> a fact the scenario states | the individual principal place of abode with taxpayer fraction of *a person* is *a rate* |  |
| input individual_own_support_fraction_provided_by_individual | input | encoded | a name no rule defines -> a fact the scenario states | the individual own support fraction provided by individual of *a person* is *a rate* |  |
| input individual_may_be_claimed_as_qualifying_child_by_two_or_more_taxpayers | input | encoded | a name no rule defines -> a fact the scenario states | the individual of *a person* may be claimed as qualifying child by two or more taxpayers |  |
| input parents_of_individual_may_claim_individual_but_no_parent_claims | input | encoded | a name no rule defines -> a fact the scenario states | the parents of individual of *a person* may claim individual but no parent claims |  |
| input taxpayer_is_parent_of_individual | input | encoded | a name no rule defines -> a fact the scenario states | the taxpayer of *a person* is parent of individual |  |
| input taxpayer_adjusted_gross_income_higher_than_highest_parent_adjusted_gross_income | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is taxpayer adjusted gross income higher than highest parent adjusted gross income |  |
| input child_resided_with_taxpayer_parent_for_longest_period | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is child resided with taxpayer parent for longest period |  |
| input child_resided_with_both_parents_same_amount_of_time_and_taxpayer_parent_has_highest_adjusted_gross_income | input | encoded | a name no rule defines -> a fact the scenario states | the child resided with both parents same amount of time and taxpayer parent of *a person* has highest adjusted gross income |  |
| input no_parent_of_individual_is_a_claiming_taxpayer | input | encoded | a name no rule defines -> a fact the scenario states | the no parent of individual of *a person* is claiming taxpayer |  |
| input taxpayer_has_highest_adjusted_gross_income_among_claiming_taxpayers | input | encoded | a name no rule defines -> a fact the scenario states | the taxpayer of *a person* has highest adjusted gross income among claiming taxpayers |  |
| input individual_is_qualified_individual | input | encoded | a name no rule defines -> a fact the scenario states | the individual of *a person* is qualified individual |  |
| input election_made_for_foreign_earned_income | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is election made for foreign earned income |  |
| input foreign_earned_income_of_individual | input | encoded | a name no rule defines -> a fact the scenario states | the foreign earned income of individual of *a person* is *an amount* |  |
| input election_made_for_housing_cost_amount | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is election made for housing cost amount |  |
| input housing_cost_amount_of_individual | input | encoded | a name no rule defines -> a fact the scenario states | the housing cost amount of individual of *a person* is *an amount* |  |
| input possession_is_guam | input | encoded | a name no rule defines -> a fact the scenario states | the possession of *a tax unit* is guam |  |
| input possession_is_american_samoa | input | encoded | a name no rule defines -> a fact the scenario states | the possession of *a tax unit* is american samoa |  |
| input possession_is_northern_mariana_islands | input | encoded | a name no rule defines -> a fact the scenario states | the possession of *a tax unit* is northern mariana islands |  |
| input bona_fide_resident_of_specified_possession_during_entire_taxable_year | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is bona fide resident of specified possession during entire taxable year |  |
| input income_derived_from_sources_within_specified_possessions | input | encoded | a name no rule defines -> a fact the scenario states | the income derived from sources within specified possessions of *a tax unit* is *an amount* |  |
| input income_effectively_connected_with_trade_or_business_within_specified_possessions | input | encoded | a name no rule defines -> a fact the scenario states | the income effectively connected with trade or business within specified possessions of *a tax unit* is *an amount* |  |
| input amounts_paid_for_services_as_employee_of_united_states_or_agency | input | encoded | a name no rule defines -> a fact the scenario states | the amounts paid for services as employee of united states or agency of *a tax unit* is *a value* |  |
| input deductions_other_than_section_151_before_section_931_denial | input | encoded | a name no rule defines -> a fact the scenario states | the deductions other than section 151 before section 931 denial of *a tax unit* is *an amount* |  |
| input deductions_properly_allocable_or_chargeable_to_amounts_excluded_under_section_931 | input | encoded | a name no rule defines -> a fact the scenario states | the deductions properly allocable or chargeable to amounts excluded under section 931 of *a tax unit* is *an amount* |  |
| input credits_before_section_931_denial | input | encoded | a name no rule defines -> a fact the scenario states | the credits before section 931 denial of *a tax unit* is *a value* |  |
| input credits_properly_allocable_or_chargeable_to_amounts_excluded_under_section_931 | input | encoded | a name no rule defines -> a fact the scenario states | the credits properly allocable or chargeable to amounts excluded under section 931 of *a tax unit* is *a value* |  |
| input individual_is_bona_fide_resident_of_puerto_rico_during_entire_taxable_year | input | encoded | a name no rule defines -> a fact the scenario states | the individual of *a tax unit* is bona fide resident of puerto rico during entire taxable year |  |
| input income_derived_from_sources_within_puerto_rico | input | encoded | a name no rule defines -> a fact the scenario states | the income derived from sources within puerto rico of *a tax unit* is *an amount* |  |
| input amounts_received_for_services_performed_as_employee_of_united_states_or_agency | input | encoded | a name no rule defines -> a fact the scenario states | the amounts received for services performed as employee of united states or agency of *a tax unit* is *a value* |  |
| input individual_is_citizen_of_united_states | input | encoded | a name no rule defines -> a fact the scenario states | the individual of *a tax unit* is citizen of united states |  |
| input individual_changes_residence_from_puerto_rico_during_taxable_year | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is individual changes residence from puerto rico during taxable year |  |
| input bona_fide_resident_of_puerto_rico_years_before_change | input | encoded | a name no rule defines -> a fact the scenario states | the bona fide resident of puerto rico years before change of *a tax unit* is *a number* |  |
| input puerto_rico_source_income_attributable_to_puerto_rican_residence_period_before_change | input | encoded | a name no rule defines -> a fact the scenario states | the puerto rico source income attributable to puerto rican residence period before change of *a tax unit* is *an amount* |  |
| input amounts_received_for_services_performed_as_employee_of_united_states_or_agency_attributable_to_period_before_change | input | encoded | a name no rule defines -> a fact the scenario states | the amounts received for services performed as employee of united states or agency attributable to period before change of *a tax unit* is *a value* |  |
| input deductions_other_than_section_151_before_section_933_denial | input | encoded | a name no rule defines -> a fact the scenario states | the deductions other than section 151 before section 933 denial of *a tax unit* is *an amount* |  |
| input deductions_other_than_section_151_properly_allocable_or_chargeable_to_amounts_excluded_under_section_933 | input | encoded | a name no rule defines -> a fact the scenario states | the deductions other than section 151 properly allocable or chargeable to amounts excluded under section 933 of *a tax unit* is *an amount* |  |
| input credits_before_section_933_denial | input | encoded | a name no rule defines -> a fact the scenario states | the credits before section 933 denial of *a tax unit* is *a value* |  |
| input credits_properly_allocable_or_chargeable_to_amounts_excluded_under_section_933 | input | encoded | a name no rule defines -> a fact the scenario states | the credits properly allocable or chargeable to amounts excluded under section 933 of *a tax unit* is *a value* |  |
| input taxable_year_begins_after_exemption_amount_zero_start | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is taxable year begins after exemption amount zero start |  |
| input tin_included_on_return_claiming_exemption | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is tin included on return claiming exemption |  |
| input is_taxpayer | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is taxpayer |  |
| input is_spouse_of_taxpayer | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is spouse of taxpayer |  |
| input spouse_has_no_gross_income_for_calendar_year | input | encoded | a name no rule defines -> a fact the scenario states | the spouse of *a person* has no gross income for calendar year |  |
| input spouse_is_dependent_of_another_taxpayer | input | encoded | a name no rule defines -> a fact the scenario states | the spouse of *a person* is dependent of another taxpayer |  |
| input taxpayer_is_individual | input | encoded | a name no rule defines -> a fact the scenario states | the taxpayer of *a tax unit* is individual |  |
| input qualified_individual_social_security_number_included_on_return | input | encoded | a name no rule defines -> a fact the scenario states | *a person* qualified individual social security number included on return |  |
| input age | input | encoded | a name no rule defines -> a fact the scenario states | the age of *a person* is *a number* |  |
| input adjusted_gross_income | input | encoded | a name no rule defines -> a fact the scenario states | the adjusted gross income of *a tax unit* is *an amount* |  |
| input taxable_year_begins_before_senior_deduction_termination | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is taxable year begins before senior deduction termination |  |
| input spouse_dies_during_taxable_year | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is spouse dies during taxable year |  |
| input taxpayer_married_at_time_of_spouse_death | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is taxpayer married at time of spouse death |  |
| input taxpayer_married_at_close_of_taxable_year | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is taxpayer married at close of taxable year |  |
| input legally_separated_under_decree_of_divorce_or_separate_maintenance | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is legally separated under decree of divorce or separate maintenance |  |
| input person_is_child_within_federal_tax_child_definition | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is child within federal tax child definition |  |
| input taxpayer_household_is_child_principal_place_of_abode | input | encoded | a name no rule defines -> a fact the scenario states | the taxpayer household of *a person* is child principal place of abode |  |
| input child_principal_abode_fraction_of_taxable_year | input | encoded | a name no rule defines -> a fact the scenario states | the child principal abode fraction of taxable year of *a person* is *a number* |  |
| input would_be_entitled_to_child_deduction_but_for_parent_release_rule | input | encoded | a name no rule defines -> a fact the scenario states | *a person* would be entitled to child deduction but for parent release rule |  |
| input taxpayer_files_separate_return | input | encoded | a name no rule defines -> a fact the scenario states | the taxpayer of *a tax unit* files separate return |  |
| input taxpayer_maintains_household_as_home | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is taxpayer maintains household as home |  |
| input taxpayer_household_cost_fraction_furnished | input | encoded | a name no rule defines -> a fact the scenario states | the taxpayer household cost fraction furnished of *a tax unit* is *a rate* |  |
| input spouse_not_member_of_household_final_month_count | input | encoded | a name no rule defines -> a fact the scenario states | the spouse not member of household final month count of *a tax unit* is *a number* |  |
| input qualifying_child_principal_place_of_abode_is_in_united_states | input | encoded | a name no rule defines -> a fact the scenario states | the qualifying child principal place of abode of *a person* is in united states |  |
| input qualifying_child_name_age_and_tin_included_on_return | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is qualifying child name age and tin included on return |  |
| input qualifying_child_marital_status_requires_section_151_entitlement | input | encoded | a name no rule defines -> a fact the scenario states | the qualifying child marital status of *a person* requires section 151 entitlement |  |
| input taxpayer_entitled_to_section_151_deduction_for_child_or_would_be_but_for_section_152_e | input | encoded | a name no rule defines -> a fact the scenario states | the taxpayer entitled to section 151 deduction for child or of *a person* would be but for section 152 e |  |
| input childless_taxpayer_principal_place_of_abode_in_united_states_more_than_half_year | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is childless taxpayer principal place of abode in united states more than half year |  |
| input childless_taxpayer_or_spouse_age_eligible_for_eitc | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is childless taxpayer or spouse age eligible for eitc |  |
| input taxpayer_is_dependent_for_section_151_to_another_taxpayer | input | encoded | a name no rule defines -> a fact the scenario states | the taxpayer of *a tax unit* is dependent for section 151 to another taxpayer |  |
| input taxpayer_is_qualifying_child_of_another_taxpayer | input | encoded | a name no rule defines -> a fact the scenario states | the taxpayer of *a tax unit* is qualifying child of another taxpayer |  |
| input taxpayer_claims_section_911_benefits | input | encoded | a name no rule defines -> a fact the scenario states | the taxpayer of *a tax unit* claims section 911 benefits |  |
| input taxpayer_is_nonresident_alien_for_any_portion_of_year | input | encoded | a name no rule defines -> a fact the scenario states | the taxpayer of *a tax unit* is nonresident alien for any portion of year |  |
| input taxpayer_treated_as_resident_by_section_6013_g_or_h_election | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is taxpayer treated as resident by section 6013 g or h election |  |
| input satisfies_eitc_separated_spouse_rules | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* satisfies eitc separated spouse rules |  |
| input taxable_year_is_full_12_months | input | encoded | a name no rule defines -> a fact the scenario states | the taxable year of *a tax unit* is full 12 months |  |
| input taxable_year_closed_by_reason_of_taxpayer_death | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is taxable year closed by reason of taxpayer death |  |
| input eitc_disallowance_period_applies | input | encoded | a name no rule defines -> a fact the scenario states | the eitc disallowance period of *a tax unit* applies |  |
| input prior_deficiency_denial_without_required_eligibility_information | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* is prior deficiency denial without required eligibility information |  |
| input taxpayer_includes_required_social_security_number_on_return | input | encoded | a name no rule defines -> a fact the scenario states | the taxpayer of *a tax unit* includes required social security number on return |  |
| input spouse_includes_required_social_security_number_on_return | input | encoded | a name no rule defines -> a fact the scenario states | the spouse of *a tax unit* includes required social security number on return |  |
| input eitc_relevant_investment_income | input | encoded | a name no rule defines -> a fact the scenario states | the eitc relevant investment income of *a tax unit* is *an amount* |  |
| input employee_3101_3201a_taxes | input | encoded | a name no rule defines -> a fact the scenario states | the employee 3101 3201a taxes of *a tax unit* is *a value* |  |
| input american_employer_foreign_affiliate_equivalent_3121l_taxes | input | encoded | a name no rule defines -> a fact the scenario states | the american employer foreign affiliate equivalent 3121l taxes of *a tax unit* is *a value* |  |
| input self_employment_1401_taxes | input | encoded | a name no rule defines -> a fact the scenario states | the self employment 1401 taxes of *a tax unit* is *a value* |  |
| input railroad_3211a_taxes | input | encoded | a name no rule defines -> a fact the scenario states | the railroad 3211a taxes of *a tax unit* is *a value* |  |
| input special_refund_social_security_taxes_under_6413c | input | encoded | a name no rule defines -> a fact the scenario states | the special refund social security taxes under 6413c of *a tax unit* is *a value* |  |
| input qualifying_children_count | input | encoded | a name no rule defines -> a fact the scenario states | the qualifying children count of *a tax unit* is *a number* |  |
| input aggregate_subpart_c_credits_with_increased_26a_limit | input | encoded | a name no rule defines -> a fact the scenario states | the aggregate subpart c credits with increased 26a limit of *a tax unit* is *a value* |  |
| input aggregate_subpart_c_credits_without_subsection | input | encoded | a name no rule defines -> a fact the scenario states | the aggregate subpart c credits without subsection of *a tax unit* is *a value* |  |
| input ctc_credit_without_subsection_and_26a_limit | input | encoded | a name no rule defines -> a fact the scenario states | the ctc credit without subsection and 26a limit of *a tax unit* is *an amount* |  |
| input elects_foreign_earned_income_exclusion_under_911 | input | encoded | a name no rule defines -> a fact the scenario states | *a tax unit* elects foreign earned income exclusion under 911 |  |
| section_911_amount_excluded_from_gross_income read by a rule of TaxUnit | entity | approximated | a value of Person read for a TaxUnit: the engine evaluates it for the same identifier, and so does the twin | the section 911 amount excluded from gross income of *a person* is *an amount* |  |
| filing_status read by a rule of TaxUnit | entity | approximated | a value of Person read for a TaxUnit: the engine evaluates it for the same identifier, and so does the twin | the filing status of *a person* is *a code* |  |

## Wording to review

5 sentence(s) have a place without a good name: it is called *a value* because the source's own name repeats a word of the sentence, or it still repeats one. The meaning is not affected; a better wording is a person's to give.

- `the eitc phase in rate of *a tax unit* is *a value*`
- `the eitc phase out rate of *a tax unit* is *a value*`
- `the ctc social security tax of *a tax unit* is *an amount*`
- `the ctc refundable tax increase of *a tax unit* is *an amount*`
- `the net earnings from self employment after self employment tax deduction of *a tax unit* is *an amount*`

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| two_children_earned_income_phase_in_refundable_amount | q_ctc_phase_in_earned_income_base | pass |  |
| two_children_earned_income_phase_in_refundable_amount | q_ctc_phase_in_relevant_earnings | pass |  |
| two_children_earned_income_phase_in_refundable_amount | q_ctc_refundable_cap | pass |  |
| two_children_earned_income_phase_in_refundable_amount | q_ctc_refundable_foreign_income_eligible | pass |  |
| two_children_earned_income_phase_in_refundable_amount | q_ctc_refundable_limitation_increase_amount | pass |  |
| two_children_earned_income_phase_in_refundable_amount | q_ctc_refundable_min_children_for_ss_excess | pass |  |
| two_children_earned_income_phase_in_refundable_amount | q_ctc_refundable_phase_in_rate | pass |  |
| two_children_earned_income_phase_in_refundable_amount | q_ctc_refundable_phase_in_threshold | pass |  |
| two_children_earned_income_phase_in_refundable_amount | q_ctc_refundable_tax_increase | pass |  |
| two_children_earned_income_phase_in_refundable_amount | q_ctc_social_security_excess | pass |  |
| two_children_earned_income_phase_in_refundable_amount | q_ctc_social_security_half_share | pass |  |
| two_children_earned_income_phase_in_refundable_amount | q_ctc_social_security_tax | pass |  |
| two_children_earned_income_phase_in_refundable_amount | q_non_refundable_ctc | pass |  |
| two_children_earned_income_phase_in_refundable_amount | q_refundable_ctc | pass |  |
| three_children_social_security_excess_is_greater_than_earned_income_phase_in | q_ctc_phase_in_earned_income_base | pass |  |
| three_children_social_security_excess_is_greater_than_earned_income_phase_in | q_ctc_phase_in_relevant_earnings | pass |  |
| three_children_social_security_excess_is_greater_than_earned_income_phase_in | q_ctc_refundable_cap | pass |  |
| three_children_social_security_excess_is_greater_than_earned_income_phase_in | q_ctc_refundable_foreign_income_eligible | pass |  |
| three_children_social_security_excess_is_greater_than_earned_income_phase_in | q_ctc_refundable_limitation_increase_amount | pass |  |
| three_children_social_security_excess_is_greater_than_earned_income_phase_in | q_ctc_refundable_tax_increase | pass |  |
| three_children_social_security_excess_is_greater_than_earned_income_phase_in | q_ctc_social_security_excess | pass |  |
| three_children_social_security_excess_is_greater_than_earned_income_phase_in | q_ctc_social_security_tax | pass |  |
| three_children_social_security_excess_is_greater_than_earned_income_phase_in | q_non_refundable_ctc | pass |  |
| three_children_social_security_excess_is_greater_than_earned_income_phase_in | q_refundable_ctc | pass |  |
| section_112_excluded_amount_counts_as_earned_income | q_ctc_phase_in_earned_income_base | pass |  |
| section_112_excluded_amount_counts_as_earned_income | q_ctc_phase_in_relevant_earnings | pass |  |
| section_112_excluded_amount_counts_as_earned_income | q_ctc_refundable_foreign_income_eligible | pass |  |
| section_112_excluded_amount_counts_as_earned_income | q_non_refundable_ctc | pass |  |
| section_112_excluded_amount_counts_as_earned_income | q_refundable_ctc | pass |  |
| section_911_foreign_earned_income_exclusion_exception_denies_refundable_credit | q_ctc_refundable_foreign_income_eligible | pass |  |
| section_911_foreign_earned_income_exclusion_exception_denies_refundable_credit | q_non_refundable_ctc | pass |  |
| section_911_foreign_earned_income_exclusion_exception_denies_refundable_credit | q_refundable_ctc | pass |  |

