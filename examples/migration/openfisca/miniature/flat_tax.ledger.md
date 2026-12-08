# Migration ledger: of_flat_tax

Source: Axiom RuleSpec — sources/of/flat_tax.yaml
Translator: LE2 migration/rulespec
Date: 2026-12-08
Source licence: CC-BY-4.0 (rulespec-us, Axiom Foundation)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 3 |
| approximated | 0 |
| residue | 0 |
| **total** | 3 |

Fidelity: **2 of 2** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| of:flat_tax#salary | derived | encoded | derived value -> a rule, the formula's names as conditions | rs_salary |  |
| of:flat_tax#taxes_flat_tax_rate | parameter | encoded | parameter -> a fact, cited, 2 version(s) guarded by the calculation date | rs_taxes_flat_tax_rate |  |
| of:flat_tax#flat_tax | derived | encoded | derived value -> a rule, the formula's names as conditions | rs_flat_tax |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| The_flat_tax_in_2025_at_20_percent | q_flat_tax | pass |  |
| The_flat_tax_in_2026_at_25_percent | q_flat_tax | pass |  |

