# Migration ledger: team_defeat

Source: a LegalRuleML document (OASIS LegalRuleML Core 1.0) — team_defeat.lrml
Translator: LE2 migration/legalruleml (lrml_twin.pl)
Date: 2026-12-08

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 9 |
| approximated | 2 |
| residue | 0 |
| **total** | 11 |

Fidelity: **1 of 2** source test expectation(s) reproduced (50%); 1 fail, 0 could not be run.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| Rel abroad/1 | relation | encoded | Rel -> a template (the wording the document gives the relation) | *a person* lives abroad |  |
| Rel applied/1 | relation | encoded | Rel -> a template (the wording the document gives the relation) | *a person* has applied |  |
| Rel eligible/1 | relation | encoded | Rel -> a template (the wording the document gives the relation) | *a person* is eligible |  |
| Rel hardship/1 | relation | encoded | Rel -> a template (the wording the document gives the relation) | *a person* suffers hardship |  |
| Rel inDebt/1 | relation | encoded | Rel -> a template (the wording the document gives the relation) | *a person* is in debt |  |
| constitutive statement r1 | statement | encoded | ConstitutiveStatement -> an LE rule | r1 |  |
| constitutive statement r2 | statement | encoded | ConstitutiveStatement -> an LE rule | r2 |  |
| constitutive statement r3 | statement | encoded | ConstitutiveStatement -> an LE rule | r3 |  |
| constitutive statement r4 | statement | encoded | ConstitutiveStatement -> an LE rule | r4 |  |
| Override r1 over r2 | override | approximated | Override -> the under rule holds only when the over rule does not apply (E2); not team defeat: in defeasible logic this Override also lets r3 conclude against r2, which the twin does not | r2 |  |
| Override r3 over r4 | override | approximated | Override -> the under rule holds only when the over rule does not apply (E2); not team defeat: in defeasible logic this Override also lets r1 conclude against r4, which the twin does not | r4 |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| all_four | eligible | fail | expected [ann is eligible], got [] |
| all_four | not_eligible | pass |  |

