# Migration ledger: us_statutes_26_32_c_2

Source: Axiom RuleSpec — sources/us/statutes/26/112.yaml, sources/us/statutes/26/32/c/2.yaml
Translator: LE2 migration/rulespec
Date: 2026-12-31
Source licence: CC-BY-4.0 (rulespec-us, Axiom Foundation)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 25 |
| approximated | 0 |
| residue | 0 |
| **total** | 25 |

Fidelity: **4 of 4** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| us:statutes/26/112#hospitalization_after_combat_zone_termination_limit_years | parameter | encoded | parameter -> a fact, cited | the hospitalization after combat zone termination limit years is *a number* |  |
| us:statutes/26/112#amount_excluded_from_gross_income_by_reason_of_section_112 | derived | encoded | derived value -> a rule, the formula's names as conditions | the amount excluded from gross income by reason of section 112 of *a tax unit* is *an amount* |  |
| us:statutes/26/32/c/2#earned_income_before_section_112_election | derived | encoded | derived value -> a rule, the formula's names as conditions | the earned income before section 112 election of *a tax unit* is *an amount* |  |
| us:statutes/26/32/c/2#earned_income | derived | encoded | derived value -> a rule, the formula's names as conditions | the earned income of *a tax unit* is *an amount* |  |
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

## Wording to review

1 sentence(s) have a place without a good name: it is called *a value* because the source's own name repeats a word of the sentence, or it still repeats one. The meaning is not affected; a better wording is a person's to give.

- `the net earnings from self employment after self employment tax deduction of *a tax unit* is *an amount*`

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| employee_compensation_plus_self_employment_earnings | q_earned_income | pass |  |
| explicit_exclusions_reduce_earned_income | q_earned_income | pass |  |
| section_112_election_adds_excluded_combat_zone_amount | q_earned_income | pass |  |
| auto_output_earned_income_before_section_112_election | q_earned_income_before_section_112_election | pass |  |

