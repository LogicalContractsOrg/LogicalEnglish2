# Migration ledger: us_policies_test_derived

Source: Axiom RuleSpec — sources/us/policies/test/derived.yaml
Translator: LE2 migration/rulespec
Date: 2026-12-08
Source licence: Apache-2.0 (an invented module of our own, not from rulespec-us)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 11 |
| approximated | 0 |
| residue | 0 |
| **total** | 11 |

Fidelity: **5 of 5** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| us:policies/test/derived#member_of_household | data_relation | encoded | data relation -> a two-place sentence the scenario states | rs_member_of_household |  |
| us:policies/test/derived#snap_member_eligible | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_snap_member_eligible |  |
| us:policies/test/derived#snap_unit | derived_relation | encoded | derived relation, 1 version(s) guarded by the calculation date | rs_snap_unit |  |
| us:policies/test/derived#snap_unit_size | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_snap_unit_size |  |
| us:policies/test/derived#snap_unit_earned_income | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_snap_unit_earned_income |  |
| us:policies/test/derived#household_size | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_household_size |  |
| input has_ssn | input | encoded | a name no rule defines -> a fact the scenario states | rs_has_ssn |  |
| input student_ineligible | input | encoded | a name no rule defines -> a fact the scenario states | rs_student_ineligible |  |
| input earned_income | input | encoded | a name no rule defines -> a fact the scenario states | rs_earned_income |  |
| input is_adult | input | encoded | a name no rule defines -> a fact the scenario states | rs_is_adult |  |
| input is_elderly | input | encoded | a name no rule defines -> a fact the scenario states | rs_is_elderly |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| one_member_left_out | q_household_size | pass |  |
| one_member_left_out | q_snap_unit_earned_income | pass |  |
| a_member_eligible_in_two_ways_counts_once | q_household_size | pass |  |
| a_member_eligible_in_two_ways_counts_once | q_snap_unit_earned_income | pass |  |
| the_unit_size | q_snap_unit_size | pass |  |

