# Migration ledger: us_statutes_42_1382b_a

Source: Axiom RuleSpec — sources/us/statutes/42/1382b/a.yaml
Translator: LE2 migration/rulespec
Date: 2026-12-12
Source licence: CC-BY-4.0 (rulespec-us, Axiom Foundation)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 16 |
| approximated | 0 |
| residue | 0 |
| **total** | 16 |

Fidelity: **4 of 4** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| us:statutes/42/1382b/a#alaska_native_stock_inalienability_exclusion_period_years | parameter | encoded | parameter -> a fact, cited | the alaska native stock inalienability exclusion period years is *a number* |  |
| us:statutes/42/1382b/a#assistance_resource_exclusion_period_months | parameter | encoded | parameter -> a fact, cited | the assistance resource exclusion period months is *a number* |  |
| us:statutes/42/1382b/a#prior_underpayment_resource_exclusion_period_months | parameter | encoded | parameter -> a fact, cited | the prior underpayment resource exclusion period months is *a number* |  |
| us:statutes/42/1382b/a#post_receipt_resource_exclusion_period_months | parameter | encoded | parameter -> a fact, cited | the post receipt resource exclusion period months is *a number* |  |
| us:statutes/42/1382b/a#qualifying_gift_child_age_ceiling_years | parameter | encoded | parameter -> a fact, cited | the qualifying gift child age ceiling years is *a number* |  |
| us:statutes/42/1382b/a#annual_cash_gift_resource_exclusion_cap | parameter | encoded | parameter -> a fact, cited | the annual cash gift resource exclusion cap is *an amount* |  |
| us:statutes/42/1382b/a#life_insurance_face_value_disregard_threshold | parameter | encoded | parameter -> a fact, cited | the life insurance face value disregard threshold is *an amount* |  |
| us:statutes/42/1382b/a#life_insurance_policy_counted_resource_value | derived | encoded | derived value -> a rule, the formula's names as conditions | the life insurance policy counted resource value of *an asset* is *an amount* |  |
| us:statutes/42/1382b/a#qualifying_cash_gift_excluded_resource_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | the qualifying cash gift excluded resource amount of *a person* is *an amount* |  |
| input total_face_value_of_all_life_insurance_policies_on_same_person | input | encoded | a name no rule defines -> a fact the scenario states | the total face value of all life insurance policies on same person of *an asset* is *an amount* |  |
| input cash_surrender_value | input | encoded | a name no rule defines -> a fact the scenario states | the cash surrender value of *an asset* is *an amount* |  |
| input individual_age_years | input | encoded | a name no rule defines -> a fact the scenario states | the individual age years of *a person* is *a number* |  |
| input individual_has_life_threatening_condition | input | encoded | a name no rule defines -> a fact the scenario states | the individual of *a person* has life threatening condition |  |
| input gift_from_organization_described_in_section_501_c_3_exempt_under_section_501_a | input | encoded | a name no rule defines -> a fact the scenario states | *a person* is gift from organization described in section 501 c 3 exempt under section_501_a |  |
| input gift_is_cash | input | encoded | a name no rule defines -> a fact the scenario states | the gift of *a person* is cash |  |
| input cash_gift_amount | input | encoded | a name no rule defines -> a fact the scenario states | the cash gift amount of *a person* is *an amount* |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| life_insurance_policy_disregarded_when_total_face_value_at_threshold | q_life_insurance_policy_counted_resource_value | pass |  |
| life_insurance_policy_counted_at_cash_surrender_value_when_total_face_value_exceeds_threshold | q_life_insurance_policy_counted_resource_value | pass |  |
| qualifying_cash_gift_excluded_up_to_annual_cap | q_qualifying_cash_gift_excluded_resource_amount | pass |  |
| cash_gift_not_excluded_when_child_age_condition_fails | q_qualifying_cash_gift_excluded_resource_amount | pass |  |

