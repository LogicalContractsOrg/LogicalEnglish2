# Migration ledger: termlife_premium_payment

Source: an OIPA transaction (Rules Palette XML) — PremiumPayment/Transaction.xml
Translator: LE2 migration/oipa (oipa_twin.pl)
Date: 2026-12-13

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 12 |
| approximated | 0 |
| residue | 0 |
| **total** | 12 |

Fidelity: **12 of 12** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| PremiumPayment/Transaction.xml MathVariable AmountMV | mathvariable | encoded | FIELD -> the activity field Amount, a fact of the case | the amount of *an activity* is *an amount* |  |
| PremiumPayment/Transaction.xml MathVariable ModalPremiumMV | mathvariable | encoded | POLICYFIELD -> the policy field ModalPremium the activity finds, a fact of the case | the modal premium of the policy before *an activity* is *an amount* |  |
| PremiumPayment/Transaction.xml MathVariable PaidToDateMV | mathvariable | encoded | POLICYFIELD -> the policy field PaidToDate the activity finds, a fact of the case | the paid to date of the policy before *an activity* is *a date* |  |
| PremiumPayment/Transaction.xml MathVariable BillingModeMV | mathvariable | encoded | POLICYFIELD -> the policy field BillingMode the activity finds, a fact of the case | the billing mode of the policy before *an activity* is *a value* |  |
| PremiumPayment/Transaction.xml MathVariable RatioMV | mathvariable | encoded | EXPRESSION -> a rule, the MathVariables it reads as conditions | the ratio of *an activity* is *a number* |  |
| PremiumPayment/Transaction.xml MathVariable ModesPaidMV | mathvariable | encoded | FUNCTION -> LE's date and number built-ins | the modes paid of *an activity* is *an amount* |  |
| PremiumPayment/Transaction.xml MathVariable MonthsPerModeMV | mathvariable | encoded | reassigned (MathIF) -> an otherwise cascade, the latest assignment first | the months per mode of *an activity* is *a number* |  |
| PremiumPayment/Transaction.xml MathVariable MonthsAdvancedMV | mathvariable | encoded | EXPRESSION -> a rule, the MathVariables it reads as conditions | the months advanced of *an activity* is *a number* |  |
| PremiumPayment/Transaction.xml MathVariable NewPaidToDateMV | mathvariable | encoded | FUNCTION -> LE's date and number built-ins | the new paid to date of *an activity* is *a date* |  |
| PremiumPayment/Transaction.xml MathVariable UnappliedAmountMV | mathvariable | encoded | EXPRESSION -> a rule, the MathVariables it reads as conditions | the unapplied amount of *an activity* is *an amount* |  |
| PremiumPayment/ValidateExpressions.xml P001 | validation | encoded | ValidateExpressions Expression -> `the activity fails the check` | P001 | A payment of $$$AmountMV$$$ is less than one modal premium ($$$ModalPremiumMV$$$). |
| PremiumPayment/CopyToPolicyFields.xml NewPaidToDateMV -> PaidToDate | copy | encoded | CopyToPolicyFields -> the policy field after the activity (only an activity that fails no check) | PaidToDate |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| monthly_payer_p1 | new_paid_to_date | pass |  |
| monthly_payer_p1 | unapplied_amount | pass |  |
| monthly_payer_p1 | checks | pass |  |
| monthly_payer_p1 | policy_after_paid_to_date | pass |  |
| monthly_payer_p2 | new_paid_to_date | pass |  |
| monthly_payer_p2 | unapplied_amount | pass |  |
| monthly_payer_p2 | checks | pass |  |
| monthly_payer_p2 | policy_after_paid_to_date | pass |  |
| annual_smoker_p1 | new_paid_to_date | pass |  |
| annual_smoker_p1 | unapplied_amount | pass |  |
| annual_smoker_p1 | checks | pass |  |
| annual_smoker_p1 | policy_after_paid_to_date | pass |  |

