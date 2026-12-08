# Migration ledger: Bicycle

Source: an imported Socotra product configuration — policy.json, exposures/, perils/, *.premium.liquid, underwriting.guidelines.liquid, policy.calculations.liquid, taxes/, tables/
Translator: LE2 migration/socotra/socotra_reader.pl
Date: 2026-12-08

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 16 |
| approximated | 1 |
| residue | 0 |
| **total** | 17 |

Fidelity: **28 of 28** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| Bicycle/policy/exposures/Bicycle/perils/theft.premium.liquid | branch merge | encoded | if/elsif/else or case: a quantity defined by an otherwise cascade (first matching branch) | the theft premium at step two for *a bicycle* is *a number* (theft_premium_2) |  |
| Bicycle/policy/exposures/Bicycle/perils/theft.premium.liquid | branch merge | encoded | if/elsif/else or case: a quantity defined by an otherwise cascade (first matching branch) | the theft premium for *a bicycle* is *a number* (theft_premium_1) |  |
| Bicycle/policy/exposures/Bicycle/perils/theft.premium.liquid | output | encoded | set_* filter: the conclusion of a rule | theft_yearly_premium_final |  |
| Bicycle/policy/exposures/Bicycle/perils/theft.premium.liquid | output | encoded | add_* filter: the conclusion of a rule, under the conditions of its branch | theft_year_commission_one_final |  |
| Bicycle/policy/exposures/Bicycle/perils/theft.premium.liquid | script | encoded | Liquid script: symbolic execution into rules | the rules labelled with its name |  |
| Bicycle/policy/underwriting.guidelines.liquid | branch merge | encoded | if/elsif/else or case: a quantity defined by an otherwise cascade (first matching branch) | the provisional underwriting decision at step two for *a policy* is *a decision* (underwriting_underwriting_decision_2) |  |
| Bicycle/policy/underwriting.guidelines.liquid | branch merge | encoded | if/elsif/else or case: a quantity defined by an otherwise cascade (first matching branch) | the provisional underwriting decision for *a policy* is *a decision* (underwriting_underwriting_decision_1) |  |
| Bicycle/policy/underwriting.guidelines.liquid | output | encoded | set_* filter: the conclusion of a rule | underwriting_underwriting_decision_final |  |
| Bicycle/policy/underwriting.guidelines.liquid | output | encoded | add_* filter: the conclusion of a rule, under the conditions of its branch | underwriting_note_one_final |  |
| Bicycle/policy/underwriting.guidelines.liquid | output | encoded | add_* filter: the conclusion of a rule, under the conditions of its branch | underwriting_note_two_final |  |
| Bicycle/policy/underwriting.guidelines.liquid | script | encoded | Liquid script: symbolic execution into rules | the rules labelled with its name |  |
| policy.json field channel | select | encoded | a field: a scenario-element template | the channel of *a policy* is *a value* |  |
| exposures/Bicycle/exposure.json field bicycle_type | select | encoded | a field: a scenario-element template | the bicycle type of *a bicycle* is *a value* |  |
| exposures/Bicycle/exposure.json field bicycle_price | number | encoded | a field: a scenario-element template | the bicycle price of *a bicycle* is *a number* |  |
| exposures/Bicycle/exposure.json field stored_indoors | select | encoded | a field: a scenario-element template | the stored indoors of *a bicycle* is *a value* |  |
| exposures/Bicycle/perils/theft.json | peril | encoded | a peril: `*an exposure* is covered for *a peril*`, its characteristics scenario facts | theft |  |
| data.policy.exposures[0] | data access | approximated | the first exposure of the policy: read as an exposure of the policy |  | equivalent when the policy has one exposure of the kind |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| quote_base | underwriting_decision | pass |  |
| quote_base | underwriting_notes | pass |  |
| quote_base | yearly_commissions | pass |  |
| quote_base | yearly_premiums | pass |  |
| quote_policy_channel_Agent | underwriting_decision | pass |  |
| quote_policy_channel_Agent | underwriting_notes | pass |  |
| quote_policy_channel_Agent | yearly_commissions | pass |  |
| quote_policy_channel_Agent | yearly_premiums | pass |  |
| quote_exposure_Bicycle_bicycle_type_Mountain | underwriting_decision | pass |  |
| quote_exposure_Bicycle_bicycle_type_Mountain | underwriting_notes | pass |  |
| quote_exposure_Bicycle_bicycle_type_Mountain | yearly_commissions | pass |  |
| quote_exposure_Bicycle_bicycle_type_Mountain | yearly_premiums | pass |  |
| quote_exposure_Bicycle_bicycle_type_Electric | underwriting_decision | pass |  |
| quote_exposure_Bicycle_bicycle_type_Electric | underwriting_notes | pass |  |
| quote_exposure_Bicycle_bicycle_type_Electric | yearly_commissions | pass |  |
| quote_exposure_Bicycle_bicycle_type_Electric | yearly_premiums | pass |  |
| quote_exposure_Bicycle_bicycle_type_Cargo | underwriting_decision | pass |  |
| quote_exposure_Bicycle_bicycle_type_Cargo | underwriting_notes | pass |  |
| quote_exposure_Bicycle_bicycle_type_Cargo | yearly_commissions | pass |  |
| quote_exposure_Bicycle_bicycle_type_Cargo | yearly_premiums | pass |  |
| quote_exposure_Bicycle_bicycle_price_12000 | underwriting_decision | pass |  |
| quote_exposure_Bicycle_bicycle_price_12000 | underwriting_notes | pass |  |
| quote_exposure_Bicycle_bicycle_price_12000 | yearly_commissions | pass |  |
| quote_exposure_Bicycle_bicycle_price_12000 | yearly_premiums | pass |  |
| quote_exposure_Bicycle_stored_indoors_No | underwriting_decision | pass |  |
| quote_exposure_Bicycle_stored_indoors_No | underwriting_notes | pass |  |
| quote_exposure_Bicycle_stored_indoors_No | yearly_commissions | pass |  |
| quote_exposure_Bicycle_stored_indoors_No | yearly_premiums | pass |  |

