# Migration ledger: rr_vreemdelingenwet_2000

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/vreemdelingenwet_2000.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 2 |
| approximated | 0 |
| residue | 0 |
| **total** | 2 |

Fidelity: **3 of 3** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:vreemdelingenwet_2000#minister_is_bevoegd | derived | encoded | derived judgment -> a rule concluding a sentence | the rule minister is bevoegd holds |  |
| rr:vreemdelingenwet_2000#vreemdelingenwet_2000_termijn_weken | derived | encoded | derived value -> a rule, the formula's names as conditions | the vreemdelingenwet 2000 termijn weken is *a number* |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Vreemdelingenwet_beschikking_triggers_AWB_hooks_with_override | q_minister_is_bevoegd | pass |  |
| Vreemdelingenwet_beschikking_triggers_AWB_hooks_with_override | q_vreemdelingenwet_2000_termijn_weken | pass |  |
| Vreemdelingenwet_Art_14___minister_is_bevoegd_is_always_true | q_minister_is_bevoegd | pass |  |


## Coverage of the law's feature files

The law's feature files state 4 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 3 (3 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| not written: an output the twin does not compute, or a scenario with no expectation it can state | 1 |
| taken: checked or pending | 3 |
