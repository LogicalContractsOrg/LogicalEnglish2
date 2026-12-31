# Migration ledger: annuity_full_surrender

Source: an OIPA transaction (Rules Palette XML) — FullSurrender/Transaction.xml
Translator: LE2 migration/oipa (oipa_twin.pl)
Date: 2026-12-31

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 12 |
| approximated | 0 |
| residue | 0 |
| **total** | 12 |

Fidelity: **3 of 3** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| FullSurrender/Transaction.xml MathVariable EffectiveDateMV | mathvariable | encoded | FIELD -> the activity field EffectiveDate, a fact of the case | the effective date of *an activity* is *a date* |  |
| FullSurrender/Transaction.xml MathVariable AccountValueMV | mathvariable | encoded | POLICYFIELD -> the policy field AccountValue the activity finds, a fact of the case | the account value of the policy before *an activity* is *an amount* |  |
| FullSurrender/Transaction.xml MathVariable IssueDateMV | mathvariable | encoded | POLICYFIELD -> the policy field IssueDate the activity finds, a fact of the case | the issue date of the policy before *an activity* is *a date* |  |
| FullSurrender/Transaction.xml MathVariable DurationMV | mathvariable | encoded | FUNCTION -> LE's date and number built-ins | the duration of *an activity* is *a number* |  |
| FullSurrender/Transaction.xml MathVariable PolicyYearMV | mathvariable | encoded | EXPRESSION -> a rule, the MathVariables it reads as conditions | the policy year of *an activity* is *a number* |  |
| FullSurrender/Transaction.xml MathVariable SurrenderChargeRateMV | mathvariable | encoded | RATE -> a decision table loaded from the plan's rates, DEFAULT as the last line | the surrender charge rate of *an activity* is *a number* |  |
| FullSurrender/Transaction.xml MathVariable SurrenderChargeMV | mathvariable | encoded | EXPRESSION -> a rule, the MathVariables it reads as conditions | the surrender charge of *an activity* is *an amount* |  |
| FullSurrender/Transaction.xml MathVariable SurrenderValueMV | mathvariable | encoded | EXPRESSION -> a rule, the MathVariables it reads as conditions | the surrender value of *an activity* is *an amount* |  |
| FullSurrender/Transaction.xml MathVariable ClosedValueMV | mathvariable | encoded | VALUE -> the constant 0 | ClosedValueMV |  |
| FullSurrender/Transaction.xml MathVariable SurrenderedStatusMV | mathvariable | encoded | VALUE -> the constant Surrendered | SurrenderedStatusMV |  |
| FullSurrender/CopyToPolicyFields.xml ClosedValueMV -> AccountValue | copy | encoded | CopyToPolicyFields -> the policy field after the activity (only an activity that fails no check) | AccountValue |  |
| FullSurrender/CopyToPolicyFields.xml SurrenderedStatusMV -> PolicyStatus | copy | encoded | CopyToPolicyFields -> the policy field after the activity (only an activity that fails no check) | PolicyStatus |  |

## Wording to review

1 sentence(s) have a place without a good name: it is called *a value* because the source's own name repeats a word of the sentence, or it still repeats one. The meaning is not affected; a better wording is a person's to give.

- `the surrender charge rate for duration *a duration* is *a value* under table surrender_charge`

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| drained_w1_fullsurrender | surrender_value | pass |  |
| drained_w1_fullsurrender | policy_after_account_value | pass |  |
| drained_w1_fullsurrender | policy_after_policy_status | pass |  |

