# Migration ledger: refund

Source: an L4 program written for the guide — refund.l4
Translator: LE2 migration/l4 (l4_twin.pl)
Date: 2026-12-08
Source licence: Apache-2.0 (written for the guide docs/user/integrations/l4.md of LE2)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 7 |
| approximated | 0 |
| residue | 1 |
| **total** | 8 |

Fidelity: **2 of 2** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| Purchase | record | encoded | a type of individuals, one template per field | Purchase |  |
| Party | choice | encoded | named individuals | Party |  |
| Action | choice | encoded | named individuals | Action |  |
| gives a right to a refund | definition | encoded | pred | *a purchase* gives a right to a refund |  |
| refund process | contract | residue | the contracts half (step 3) | refund process |  |
| #EVAL at line 27 | test | encoded | a query and the evaluator's answer | line_27 |  |
| #EVAL at line 28 | test | encoded | a query and the evaluator's answer | line_28 |  |
| refund process | contract | encoded | a contract -> LE for LPS (LPS2) and a history view (step 3) | refund process |  |

## Residue

- **refund process** (contract) — the contracts half (step 3); in the program: refund process. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| line_27 | line_27 | pass |  |
| line_28 | line_28 | pass |  |

