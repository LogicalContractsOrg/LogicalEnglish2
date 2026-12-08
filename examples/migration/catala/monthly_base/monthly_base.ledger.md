# Migration ledger: cat_monthly_base

Source: Catala (a miniature cut from catala-examples) — sources/cat/monthly_base.yaml
Translator: LE2 migration/catala
Date: 2026-12-08
Source licence: Apache-2.0 (catala-examples, Inria and contributors)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 1 |
| approximated | 1 |
| residue | 0 |
| **total** | 2 |

Fidelity: **1 of 1** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| cat:monthly_base#amount | derived | approximated | derived value -> a rule, the formula's names as conditions | rs_amount | where two of its definitions at one level both apply, Catala stops with a conflict; the twin takes the first |
| cat:monthly_base#current_date | input | encoded | input -> a fact the scenario states | rs_current_date |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| TestMonthlyBase | q_amount | pass |  |

