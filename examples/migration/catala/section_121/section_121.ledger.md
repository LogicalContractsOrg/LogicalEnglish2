# Migration ledger: cat_section_121

Source: Catala (catala-examples) — sources/cat/section_121.yaml
Translator: LE2 migration/catala
Date: 2026-12-12
Source licence: Apache-2.0 (catala-examples, Inria and contributors)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 85 |
| approximated | 0 |
| residue | 0 |
| **total** | 85 |

Fidelity: **6 of 6** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| cat:section_121#begin | input | encoded | input -> a fact the scenario states | the begin of *a period* is *a date* |  |
| cat:section_121#end | input | encoded | input -> a fact the scenario states | the end of *a period* is *a date* |  |
| cat:section_121#is_in_section121_single_person_property_ownage | input | encoded | input -> a fact the scenario states | *a period* is in section121 single person property ownage |  |
| cat:section_121#is_in_section121_single_person_property_usage_as_principal_residence | input | encoded | input -> a fact the scenario states | *a period* is in section121 single person property usage as principal residence |  |
| cat:section_121#is_in_section121_two_persons_period_merge_output_periods | derived | encoded | derived judgment -> a rule concluding a sentence | *a period* is in section121 two persons period merge output periods |  |
| cat:section_121#is_in_section121_two_persons_period_merge_periods1 | derived | encoded | derived judgment -> a rule concluding a sentence | *a period* is in section121 two persons period merge periods1 |  |
| cat:section_121#is_in_section121_two_persons_period_merge_periods2 | derived | encoded | derived judgment -> a rule concluding a sentence | *a period* is in section121 two persons period merge periods2 |  |
| cat:section_121#is_in_section121_two_persons_person1_property_ownage | derived | encoded | derived judgment -> a rule concluding a sentence | *a period* is in section121 two persons person1 property ownage |  |
| cat:section_121#is_in_section121_two_persons_person1_property_usage_as_principal_residence | derived | encoded | derived judgment -> a rule concluding a sentence | *a period* is in section121 two persons person1 property usage as principal residence |  |
| cat:section_121#is_in_section121_two_persons_person2_property_ownage | derived | encoded | derived judgment -> a rule concluding a sentence | *a period* is in section121 two persons person2 property ownage |  |
| cat:section_121#is_in_section121_two_persons_person2_property_usage_as_principal_residence | derived | encoded | derived judgment -> a rule concluding a sentence | *a period* is in section121 two persons person2 property usage as principal residence |  |
| cat:section_121#is_in_section121_two_persons_return_type_JointReturn_person1_property_ownage | input | encoded | input -> a fact the scenario states | *a period* is in section121 two persons return type JointReturn person1 property ownage |  |
| cat:section_121#is_in_section121_two_persons_return_type_JointReturn_person1_property_usage_as_principal_residence | input | encoded | input -> a fact the scenario states | *a period* is in section121 two persons return type JointReturn person1 property usage as principal residence |  |
| cat:section_121#is_in_section121_two_persons_return_type_JointReturn_person2_property_ownage | input | encoded | input -> a fact the scenario states | *a period* is in section121 two persons return type JointReturn person2 property ownage |  |
| cat:section_121#is_in_section121_two_persons_return_type_JointReturn_person2_property_usage_as_principal_residence | input | encoded | input -> a fact the scenario states | *a period* is in section121 two persons return type JointReturn person2 property usage as principal residence |  |
| cat:section_121#is_in_section121_two_persons_return_type_SingleReturnSurvivingSpouse_death_spouse_info_at_time_of_death_property_ownage | input | encoded | input -> a fact the scenario states | *a period* is in section121 two persons return type SingleReturnSurvivingSpouse death spouse info at time of death property ownage |  |
| cat:section_121#is_in_section121_two_persons_return_type_SingleReturnSurvivingSpouse_death_spouse_info_at_time_of_death_property_usage_as_principal_residence | input | encoded | input -> a fact the scenario states | *a period* is in section121 two persons return type SingleReturnSurvivingSpouse death spouse info at time of death property usage as principal residence |  |
| cat:section_121#is_in_section121_two_persons_return_type_SingleReturnSurvivingSpouse_return_property_ownage | input | encoded | input -> a fact the scenario states | *a period* is in section121 two persons return type SingleReturnSurvivingSpouse return property ownage |  |
| cat:section_121#is_in_section121_two_persons_return_type_SingleReturnSurvivingSpouse_return_property_usage_as_principal_residence | input | encoded | input -> a fact the scenario states | *a period* is in section121 two persons return type SingleReturnSurvivingSpouse return property usage as principal residence |  |
| cat:section_121#is_in_section121_two_persons_return_type_SingleReturn_property_ownage | input | encoded | input -> a fact the scenario states | *a period* is in section121 two persons return type SingleReturn property ownage |  |
| cat:section_121#is_in_section121_two_persons_return_type_SingleReturn_property_usage_as_principal_residence | input | encoded | input -> a fact the scenario states | *a period* is in section121 two persons return type SingleReturn property usage as principal residence |  |
| cat:section_121#is_in_section121_two_persons_section121Person1_property_ownage | derived | encoded | derived judgment -> a rule concluding a sentence | *a period* is in section121 two persons section121Person1 property ownage |  |
| cat:section_121#is_in_section121_two_persons_section121Person1_property_usage_as_principal_residence | derived | encoded | derived judgment -> a rule concluding a sentence | *a period* is in section121 two persons section121Person1 property usage as principal residence |  |
| cat:section_121#is_in_section121_two_persons_section121Person2_property_ownage | derived | encoded | derived judgment -> a rule concluding a sentence | *a period* is in section121 two persons section121Person2 property ownage |  |
| cat:section_121#is_in_section121_two_persons_section121Person2_property_usage_as_principal_residence | derived | encoded | derived judgment -> a rule concluding a sentence | *a period* is in section121 two persons section121Person2 property usage as principal residence |  |
| cat:section_121#section121_single_person_date_of_sale_or_exchange | input | encoded | input -> a fact the scenario states | the section121 single person date of sale or exchange is *a date* |  |
| cat:section_121#section121_single_person_gain_cap | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 single person gain cap is *an amount* |  |
| cat:section_121#section121_single_person_gain_from_sale_or_exchange_of_property | input | encoded | input -> a fact the scenario states | the section121 single person gain from sale or exchange of property is *an amount* |  |
| cat:section_121#section121_single_person_income_excluded_from_gross_income | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 single person income excluded from gross income is *an amount* |  |
| cat:section_121#section121_single_person_income_excluded_from_gross_income_uncapped | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 single person income excluded from gross income uncapped is *an amount* |  |
| cat:section_121#section121_single_person_other_section_121a_sale | input | encoded | input -> a fact the scenario states | the section121 single person other section 121a sale is *a text* |  |
| cat:section_121#section121_single_person_other_section_121a_sale_MostRecentSaleWhereSection121aApplied_date_of_sale_or_exchange | input | encoded | input -> a fact the scenario states | the section121 single person other section 121a sale MostRecentSaleWhereSection121aApplied date of sale or exchange is *a date* |  |
| cat:section_121#section121_single_person_requirements_met | derived | encoded | derived judgment -> a rule concluding a sentence | the rule section121 single person requirements met holds |  |
| cat:section_121#section121_single_person_requirements_ownership_met | derived | encoded | derived judgment -> a rule concluding a sentence | the rule section121 single person requirements ownership met holds |  |
| cat:section_121#section121_single_person_requirements_usage_met | derived | encoded | derived judgment -> a rule concluding a sentence | the rule section121 single person requirements usage met holds |  |
| cat:section_121#section121_single_person_section_121_b_3_applies | derived | encoded | derived judgment -> a rule concluding a sentence | the rule section121 single person section 121 b 3 applies holds |  |
| cat:section_121#section121_two_persons_date_of_sale_or_exchange | input | encoded | input -> a fact the scenario states | the section121 two persons date of sale or exchange is *a date* |  |
| cat:section_121#section121_two_persons_gain_cap | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons gain cap is *an amount* |  |
| cat:section_121#section121_two_persons_gain_cap_person_1 | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons gain cap person 1 is *an amount* |  |
| cat:section_121#section121_two_persons_gain_cap_person_2 | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons gain cap person 2 is *an amount* |  |
| cat:section_121#section121_two_persons_gain_from_sale_or_exchange_of_property | input | encoded | input -> a fact the scenario states | the section121 two persons gain from sale or exchange of property is *an amount* |  |
| cat:section_121#section121_two_persons_income_excluded_from_gross_income | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons income excluded from gross income is *an amount* |  |
| cat:section_121#section121_two_persons_income_excluded_from_gross_income_uncapped | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons income excluded from gross income uncapped is *an amount* |  |
| cat:section_121#section121_two_persons_person1_other_section_121a_sale | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons person1 other section 121a sale is *a text* |  |
| cat:section_121#section121_two_persons_person1_other_section_121a_sale_MostRecentSaleWhereSection121aApplied_date_of_sale_or_exchange | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons person1 other section 121a sale MostRecentSaleWhereSection121aApplied date of sale or exchange is *a date* |  |
| cat:section_121#section121_two_persons_person2_other_section_121a_sale | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons person2 other section 121a sale is *a text* |  |
| cat:section_121#section121_two_persons_person2_other_section_121a_sale_MostRecentSaleWhereSection121aApplied_date_of_sale_or_exchange | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons person2 other section 121a sale MostRecentSaleWhereSection121aApplied date of sale or exchange is *a date* |  |
| cat:section_121#section121_two_persons_return_date | input | encoded | input -> a fact the scenario states | the section121 two persons return date is *a date* |  |
| cat:section_121#section121_two_persons_return_type | input | encoded | input -> a fact the scenario states | the section121 two persons return type is *a text* |  |
| cat:section_121#section121_two_persons_return_type_JointReturn_person1_other_section_121a_sale | input | encoded | input -> a fact the scenario states | the section121 two persons return type JointReturn person1 other section 121a sale is *a text* |  |
| cat:section_121#section121_two_persons_return_type_JointReturn_person1_other_section_121a_sale_MostRecentSaleWhereSection121aApplied_date_of_sale_or_exchange | input | encoded | input -> a fact the scenario states | the section121 two persons return type JointReturn person1 other section 121a sale MostRecentSaleWhereSection121aApplied date of sale or exchange is *a date* |  |
| cat:section_121#section121_two_persons_return_type_JointReturn_person2_other_section_121a_sale | input | encoded | input -> a fact the scenario states | the section121 two persons return type JointReturn person2 other section 121a sale is *a text* |  |
| cat:section_121#section121_two_persons_return_type_JointReturn_person2_other_section_121a_sale_MostRecentSaleWhereSection121aApplied_date_of_sale_or_exchange | input | encoded | input -> a fact the scenario states | the section121 two persons return type JointReturn person2 other section 121a sale MostRecentSaleWhereSection121aApplied date of sale or exchange is *a date* |  |
| cat:section_121#section121_two_persons_return_type_SingleReturnSurvivingSpouse_date_of_spouse_death | input | encoded | input -> a fact the scenario states | the section121 two persons return type SingleReturnSurvivingSpouse date of spouse death is *a date* |  |
| cat:section_121#section121_two_persons_return_type_SingleReturnSurvivingSpouse_death_spouse_info_at_time_of_death_other_section_121a_sale | input | encoded | input -> a fact the scenario states | the section121 two persons return type SingleReturnSurvivingSpouse death spouse info at time of death other section 121a sale is *a text* |  |
| cat:section_121#section121_two_persons_return_type_SingleReturnSurvivingSpouse_death_spouse_info_at_time_of_death_other_section_121a_sale_MostRecentSaleWhereSection121aApplied_date_of_sale_or_exchange | input | encoded | input -> a fact the scenario states | the section121 two persons return type SingleReturnSurvivingSpouse death spouse info at time of death other section 121a sale MostRecentSaleWhereSection121aApplied date of sale or exchange is *a date* |  |
| cat:section_121#section121_two_persons_return_type_SingleReturnSurvivingSpouse_return_other_section_121a_sale | input | encoded | input -> a fact the scenario states | the section121 two persons return type SingleReturnSurvivingSpouse return other section 121a sale is *a text* |  |
| cat:section_121#section121_two_persons_return_type_SingleReturnSurvivingSpouse_return_other_section_121a_sale_MostRecentSaleWhereSection121aApplied_date_of_sale_or_exchange | input | encoded | input -> a fact the scenario states | the section121 two persons return type SingleReturnSurvivingSpouse return other section 121a sale MostRecentSaleWhereSection121aApplied date of sale or exchange is *a date* |  |
| cat:section_121#section121_two_persons_return_type_SingleReturn_other_section_121a_sale | input | encoded | input -> a fact the scenario states | the section121 two persons return type SingleReturn other section 121a sale is *a text* |  |
| cat:section_121#section121_two_persons_return_type_SingleReturn_other_section_121a_sale_MostRecentSaleWhereSection121aApplied_date_of_sale_or_exchange | input | encoded | input -> a fact the scenario states | the section121 two persons return type SingleReturn other section 121a sale MostRecentSaleWhereSection121aApplied date of sale or exchange is *a date* |  |
| cat:section_121#section121_two_persons_section121Person1_date_of_sale_or_exchange | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons section121Person1 date of sale or exchange is *a date* |  |
| cat:section_121#section121_two_persons_section121Person1_gain_cap | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons section121Person1 gain cap is *an amount* |  |
| cat:section_121#section121_two_persons_section121Person1_gain_from_sale_or_exchange_of_property | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons section121Person1 gain from sale or exchange of property is *an amount* |  |
| cat:section_121#section121_two_persons_section121Person1_income_excluded_from_gross_income | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons section121Person1 income excluded from gross income is *an amount* |  |
| cat:section_121#section121_two_persons_section121Person1_income_excluded_from_gross_income_uncapped | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons section121Person1 income excluded from gross income uncapped is *an amount* |  |
| cat:section_121#section121_two_persons_section121Person1_other_section_121a_sale | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons section121Person1 other section 121a sale is *a text* |  |
| cat:section_121#section121_two_persons_section121Person1_other_section_121a_sale_MostRecentSaleWhereSection121aApplied_date_of_sale_or_exchange | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons section121Person1 other section 121a sale MostRecentSaleWhereSection121aApplied date of sale or exchange is *a date* |  |
| cat:section_121#section121_two_persons_section121Person1_requirements_met | derived | encoded | derived judgment -> a rule concluding a sentence | the rule section121 two persons section121Person1 requirements met holds |  |
| cat:section_121#section121_two_persons_section121Person1_requirements_ownership_met | derived | encoded | derived judgment -> a rule concluding a sentence | the rule section121 two persons section121Person1 requirements ownership met holds |  |
| cat:section_121#section121_two_persons_section121Person1_requirements_usage_met | derived | encoded | derived judgment -> a rule concluding a sentence | the rule section121 two persons section121Person1 requirements usage met holds |  |
| cat:section_121#section121_two_persons_section121Person1_section_121_b_3_applies | derived | encoded | derived judgment -> a rule concluding a sentence | the rule section121 two persons section121Person1 section 121 b 3 applies holds |  |
| cat:section_121#section121_two_persons_section121Person2_date_of_sale_or_exchange | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons section121Person2 date of sale or exchange is *a date* |  |
| cat:section_121#section121_two_persons_section121Person2_gain_cap | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons section121Person2 gain cap is *an amount* |  |
| cat:section_121#section121_two_persons_section121Person2_gain_from_sale_or_exchange_of_property | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons section121Person2 gain from sale or exchange of property is *an amount* |  |
| cat:section_121#section121_two_persons_section121Person2_income_excluded_from_gross_income | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons section121Person2 income excluded from gross income is *an amount* |  |
| cat:section_121#section121_two_persons_section121Person2_income_excluded_from_gross_income_uncapped | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons section121Person2 income excluded from gross income uncapped is *an amount* |  |
| cat:section_121#section121_two_persons_section121Person2_other_section_121a_sale | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons section121Person2 other section 121a sale is *a text* |  |
| cat:section_121#section121_two_persons_section121Person2_other_section_121a_sale_MostRecentSaleWhereSection121aApplied_date_of_sale_or_exchange | derived | encoded | derived value -> a rule, the formula's names as conditions | the section121 two persons section121Person2 other section 121a sale MostRecentSaleWhereSection121aApplied date of sale or exchange is *a date* |  |
| cat:section_121#section121_two_persons_section121Person2_requirements_met | derived | encoded | derived judgment -> a rule concluding a sentence | the rule section121 two persons section121Person2 requirements met holds |  |
| cat:section_121#section121_two_persons_section121Person2_requirements_ownership_met | derived | encoded | derived judgment -> a rule concluding a sentence | the rule section121 two persons section121Person2 requirements ownership met holds |  |
| cat:section_121#section121_two_persons_section121Person2_requirements_usage_met | derived | encoded | derived judgment -> a rule concluding a sentence | the rule section121 two persons section121Person2 requirements usage met holds |  |
| cat:section_121#section121_two_persons_section121Person2_section_121_b_3_applies | derived | encoded | derived judgment -> a rule concluding a sentence | the rule section121 two persons section121Person2 section 121 b 3 applies holds |  |
| cat:section_121#section121_two_persons_section121a_requirements_met | derived | encoded | derived judgment -> a rule concluding a sentence | the rule section121 two persons section121a requirements met holds |  |
| cat:section_121#section121_two_persons_section_121_b_2_A_condition | derived | encoded | derived judgment -> a rule concluding a sentence | the rule section121 two persons section 121 b 2 A condition holds |  |
| input Period | input | encoded | a name no rule defines -> a fact the scenario states | the Period is *a value* |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Test1 | q_section121_single_person_requirements_met | pass |  |
| Test2 | q_section121_single_person_requirements_met | pass |  |
| Test3 | q_section121_single_person_requirements_met | pass |  |
| Test4 | q_section121_single_person_requirements_met | pass |  |
| Test5 | q_section121_two_persons_income_excluded_from_gross_income | pass |  |
| Test6 | q_section121_two_persons_income_excluded_from_gross_income | pass |  |

