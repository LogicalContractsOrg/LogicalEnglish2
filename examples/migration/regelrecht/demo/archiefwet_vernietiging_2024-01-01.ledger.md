# Migration ledger: rr_archiefwet_vernietiging

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/archiefwet/vernietiging.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 8 |
| approximated | 0 |
| residue | 0 |
| **total** | 8 |

Fidelity: **10 of 10** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:archiefwet/vernietiging#aanmaakdatum | input | encoded | input -> a fact the scenario states | the aanmaakdatum is *a date* |  |
| rr:archiefwet/vernietiging#bewaartermijn_jaren | input | encoded | input -> a fact the scenario states | the bewaartermijn jaren is *a number* |  |
| rr:archiefwet/vernietiging#op_selectielijst_vernietiging | input | encoded | input -> a fact the scenario states | the op selectielijst vernietiging is *a text* |  |
| rr:archiefwet/vernietiging#selectielijst_gepubliceerd | input | encoded | input -> a fact the scenario states | the selectielijst gepubliceerd is *a text* |  |
| rr:archiefwet/vernietiging#selectielijst_vastgesteld | input | encoded | input -> a fact the scenario states | the selectielijst vastgesteld is *a text* |  |
| rr:archiefwet/vernietiging#mag_vernietigd_worden | derived | encoded | derived judgment -> a rule concluding a sentence | the rule mag vernietigd worden holds |  |
| rr:archiefwet/vernietiging#vernietig_vanaf_datum | derived | encoded | derived value -> a rule, the formula's names as conditions | the vernietig vanaf datum is *a date* |  |
| rr:archiefwet/vernietiging#reden_niet_vernietigen | derived | encoded | derived value -> a rule, the formula's names as conditions | the reden niet vernietigen is *a text* |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Document_op_selectielijst_mag_vernietigd_worden_na_bewaartermijn | q_mag_vernietigd_worden | pass |  |
| Document_op_selectielijst_mag_vernietigd_worden_na_bewaartermijn | q_vernietig_vanaf_datum | pass |  |
| Document_op_selectielijst_mag_nog_niet_vernietigd_worden_voor_einde_bewaartermijn | q_mag_vernietigd_worden | pass |  |
| Document_op_selectielijst_mag_nog_niet_vernietigd_worden_voor_einde_bewaartermijn | q_reden_niet_vernietigen | pass |  |
| Document_niet_op_selectielijst_mag_niet_vernietigd_worden | q_mag_vernietigd_worden | pass |  |
| Document_niet_op_selectielijst_mag_niet_vernietigd_worden | q_reden_niet_vernietigen | pass |  |
| Document_mag_niet_vernietigd_worden_als_selectielijst_niet_is_vastgesteld | q_mag_vernietigd_worden | pass |  |
| Document_mag_niet_vernietigd_worden_als_selectielijst_niet_is_vastgesteld | q_reden_niet_vernietigen | pass |  |
| Document_mag_niet_vernietigd_worden_als_selectielijst_niet_is_gepubliceerd | q_mag_vernietigd_worden | pass |  |
| Document_mag_niet_vernietigd_worden_als_selectielijst_niet_is_gepubliceerd | q_reden_niet_vernietigen | pass |  |


## Coverage of the law's feature files

The law's feature files state 35 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 10 (10 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 10 |
| not taken: a When on a law the twin does not include | 25 |
