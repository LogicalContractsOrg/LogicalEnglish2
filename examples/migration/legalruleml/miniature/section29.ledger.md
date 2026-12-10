# Migration ledger: section29

Source: a LegalRuleML document (OASIS LegalRuleML Core 1.0) — section29.lrml
Translator: LE2 migration/legalruleml (lrml_twin.pl)
Date: 2026-12-10

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 7 |
| approximated | 0 |
| residue | 0 |
| **total** | 7 |

Fidelity: **8 of 8** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| Rel engageCreditActivity/1 | relation | encoded | Rel -> a template (the wording the document gives the relation) | *a person* engages in a credit activity |  |
| Rel hasLicence/1 | relation | encoded | Rel -> a template (the wording the document gives the relation) | *a person* holds a credit licence |  |
| Rel person/1 | relation | encoded | Rel -> a template (the wording the document gives the relation) | *a person* is a person |  |
| prescriptive statement ps1 | statement | encoded | PrescriptiveStatement -> rules concluding obligations, permissions or prohibitions (deontic.le) | ps1 |  |
| prescriptive statement ps2 | statement | encoded | PrescriptiveStatement -> rules concluding obligations, permissions or prohibitions (deontic.le) | ps2 |  |
| Override ps2 over ps1 | override | encoded | Override -> the under rule holds only when the over rule does not apply (E2) | ps1 |  |
| source ls1 | source | encoded | LegalSource -> a document; the rules it is associated with cite it (with provenance) | ls1 |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| unlicensed | prohibitions | pass |  |
| unlicensed | permissions | pass |  |
| unlicensed | violated_prohibitions | pass |  |
| unlicensed | breaches | pass |  |
| licensed | prohibitions | pass |  |
| licensed | permissions | pass |  |
| licensed | violated_prohibitions | pass |  |
| licensed | breaches | pass |  |

