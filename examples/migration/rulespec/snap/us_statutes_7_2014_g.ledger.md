# Migration ledger: us_statutes_7_2014_g

Source: Axiom RuleSpec — sources/us/statutes/7/2014/g.yaml
Translator: LE2 migration/rulespec
Date: 2026-12-31
Source licence: CC-BY-4.0 (rulespec-us, Axiom Foundation)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 19 |
| approximated | 0 |
| residue | 0 |
| **total** | 19 |

Fidelity: **12 of 12** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| us:statutes/7/2014/g#snap_household_resource_limit_base_amount | parameter | encoded | parameter -> a fact, cited | the snap household resource limit base amount is *an amount* |  |
| us:statutes/7/2014/g#snap_household_resource_limit_base_amount_with_elderly_or_disabled_member | parameter | encoded | parameter -> a fact, cited | the snap household resource limit base amount with elderly or disabled member is *an amount* |  |
| us:statutes/7/2014/g#allowable_financial_resources_rounding_increment | parameter | encoded | parameter -> a fact, cited | the allowable financial resources rounding increment is *an amount* |  |
| us:statutes/7/2014/g#statutory_household_resource_limit_base_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | the statutory household resource limit base amount of *a household* is *an amount* |  |
| us:statutes/7/2014/g#next_annual_household_resource_limit_amount | derived | encoded | derived value -> a rule, the formula's names as conditions | the next annual household resource limit amount of *a household* is *an amount* |  |
| us:statutes/7/2014/g#licensed_vehicle_resource_fair_market_value_threshold | parameter | encoded | parameter -> a fact, cited | the licensed vehicle resource fair market value threshold is *an amount* |  |
| us:statutes/7/2014/g#vehicle_excluded_from_financial_resources_under_vehicle_exceptions | derived | encoded | derived judgment -> a rule concluding a sentence | *an asset* is vehicle excluded from financial resources under vehicle exceptions |  |
| us:statutes/7/2014/g#licensed_vehicle_countable_resource_amount_under_default_rule | derived | encoded | derived value -> a rule, the formula's names as conditions | the licensed vehicle countable resource amount under default rule of *an asset* is *an amount* |  |
| input household_includes_elderly_or_disabled_member | input | encoded | a name no rule defines -> a fact the scenario states | *a household* includes elderly or disabled member |  |
| input prior_unrounded_household_resource_limit_amount | input | encoded | a name no rule defines -> a fact the scenario states | the prior unrounded household resource limit amount of *a household* is *an amount* |  |
| input consumer_price_index_change_for_12_month_period_ending_preceding_june | input | encoded | a name no rule defines -> a fact the scenario states | the consumer price index change for 12 month period ending preceding june of *a household* is *a number* |  |
| input vehicle_used_to_produce_earned_income | input | encoded | a name no rule defines -> a fact the scenario states | *an asset* is vehicle used to produce earned income |  |
| input vehicle_necessary_for_transport_of_physically_disabled_household_member | input | encoded | a name no rule defines -> a fact the scenario states | *an asset* is vehicle necessary for transport of physically disabled household member |  |
| input vehicle_depended_on_to_carry_household_fuel_or_water | input | encoded | a name no rule defines -> a fact the scenario states | *an asset* is vehicle depended on to carry household fuel or water |  |
| input vehicle_provides_household_primary_source_of_fuel_or_water | input | encoded | a name no rule defines -> a fact the scenario states | the vehicle of *an asset* provides household primary source of fuel or water |  |
| input asset_is_licensed_vehicle | input | encoded | a name no rule defines -> a fact the scenario states | *an asset* is licensed vehicle |  |
| input asset_is_used_for_household_transportation_or_to_obtain_or_continue_employment | input | encoded | a name no rule defines -> a fact the scenario states | *an asset* is used for household transportation or to obtain or continue employment |  |
| input state_vehicle_allowance_standards_apply_in_lieu_of_default_vehicle_rule | input | encoded | a name no rule defines -> a fact the scenario states | *an asset* is state vehicle allowance standards apply in lieu of default vehicle rule |  |
| input asset_fair_market_value | input | encoded | a name no rule defines -> a fact the scenario states | the asset fair market value of *an asset* is *an amount* |  |

## Wording to review

3 sentence(s) have a place without a good name: it is called *a value* because the source's own name repeats a word of the sentence, or it still repeats one. The meaning is not affected; a better wording is a person's to give.

- `the statutory household resource limit base amount of *a household* is *an amount*`
- `the next annual household resource limit amount of *a household* is *an amount*`
- `the prior unrounded household resource limit amount of *a household* is *an amount*`

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| household_resource_limit_with_elderly_member_and_annual_adjustment | q_allowable_financial_resources_rounding_increment | pass |  |
| household_resource_limit_with_elderly_member_and_annual_adjustment | q_next_annual_household_resource_limit_amount | pass |  |
| household_resource_limit_with_elderly_member_and_annual_adjustment | q_snap_household_resource_limit_base_amount | pass |  |
| household_resource_limit_with_elderly_member_and_annual_adjustment | q_snap_household_resource_limit_base_amount_with_elderly_or_disabled_member | pass |  |
| household_resource_limit_with_elderly_member_and_annual_adjustment | q_statutory_household_resource_limit_base_amount | pass |  |
| licensed_vehicle_default_countable_amount | q_licensed_vehicle_countable_resource_amount_under_default_rule | pass |  |
| licensed_vehicle_default_countable_amount | q_licensed_vehicle_resource_fair_market_value_threshold | pass |  |
| licensed_vehicle_default_countable_amount | q_vehicle_excluded_from_financial_resources_under_vehicle_exceptions | pass |  |
| licensed_vehicle_state_alternative_displaces_default_rule | q_licensed_vehicle_countable_resource_amount_under_default_rule | pass |  |
| licensed_vehicle_state_alternative_displaces_default_rule | q_vehicle_excluded_from_financial_resources_under_vehicle_exceptions | pass |  |
| licensed_vehicle_earned_income_use_exclusion | q_licensed_vehicle_countable_resource_amount_under_default_rule | pass |  |
| licensed_vehicle_earned_income_use_exclusion | q_vehicle_excluded_from_financial_resources_under_vehicle_exceptions | pass |  |

