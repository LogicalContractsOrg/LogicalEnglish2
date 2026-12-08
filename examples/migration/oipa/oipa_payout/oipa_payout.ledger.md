# Migration ledger: oipa_payout

Source: an OIPA transaction (Rules Palette XML) — Payout/Transaction.xml
Translator: LE2 migration/oipa (oipa_twin.pl)
Date: 2026-12-08

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 4 |
| approximated | 0 |
| residue | 3 |
| **total** | 7 |

Fidelity: 0 source test(s) translated to scenarios; not run.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| Payout/Transaction.xml MathLoop FundLoop | mathloop | residue | MathLoop is not translated: a residue block with its XML (MathVariables set inside: FundTotalMV) | r2 |  |
| Payout/Transaction.xml MathVariable GrossAmountMV | mathvariable | encoded | FIELD -> the activity field GrossAmount, a fact of the case | GrossAmountMV |  |
| Payout/Transaction.xml MathVariable ChargeMV | mathvariable | encoded | reassigned (MathIF) -> an otherwise cascade, the latest assignment first; read between its assignments, so its first value (the assignments made so far) is a rule of its own | ChargeMV |  |
| Payout/Transaction.xml MathVariable FirstNetMV | mathvariable | encoded | EXPRESSION -> a rule, the MathVariables it reads as conditions | FirstNetMV |  |
| Payout/Transaction.xml MathVariable SecondNetMV | mathvariable | encoded | EXPRESSION -> a rule, the MathVariables it reads as conditions | SecondNetMV |  |
| Payout/Transaction.xml MathVariable FundTotalMV | mathvariable | residue | set inside the MathLoop FundLoop: part of its residue block r2 | FundTotalMV |  |
| Payout/Transaction.xml MathVariable BalanceMV | mathvariable | residue | not translated (a MathVariable of TYPE SQL, which the translator does not read): residue block r1 with its XML | BalanceMV |  |

## Residue

- **Payout/Transaction.xml MathLoop FundLoop** (mathloop) — MathLoop is not translated: a residue block with its XML (MathVariables set inside: FundTotalMV); in the program: r2. 
- **Payout/Transaction.xml MathVariable FundTotalMV** (mathvariable) — set inside the MathLoop FundLoop: part of its residue block r2; in the program: FundTotalMV. 
- **Payout/Transaction.xml MathVariable BalanceMV** (mathvariable) — not translated (a MathVariable of TYPE SQL, which the translator does not read): residue block r1 with its XML; in the program: BalanceMV. 

