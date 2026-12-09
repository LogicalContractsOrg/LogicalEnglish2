# Migration ledger: rr_besluit_kerninstallaties

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/besluit_kerninstallaties.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 12 |
| approximated | 0 |
| residue | 0 |
| **total** | 12 |

Fidelity: **29 of 29** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:besluit_kerninstallaties#aantal_deskundigen | input | encoded | input -> a fact the scenario states | rs_aantal_deskundigen |  |
| rr:besluit_kerninstallaties#financiele_zekerheid_bedrag | input | encoded | input -> a fact the scenario states | rs_financiele_zekerheid_bedrag |  |
| rr:besluit_kerninstallaties#heeft_beveiligingsplan | input | encoded | input -> a fact the scenario states | rs_heeft_beveiligingsplan |  |
| rr:besluit_kerninstallaties#heeft_noodplan | input | encoded | input -> a fact the scenario states | rs_heeft_noodplan |  |
| rr:besluit_kerninstallaties#minimaal_financiele_zekerheid | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_minimaal_financiele_zekerheid |  |
| rr:besluit_kerninstallaties#minimum_aantal_deskundigen | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_minimum_aantal_deskundigen |  |
| rr:besluit_kerninstallaties#besluit_kerninstallaties_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_besluit_kerninstallaties_voldoet_aan_voorwaarden |  |
| rr:besluit_kerninstallaties#financiele_zekerheid_gesteld | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_financiele_zekerheid_gesteld |  |
| rr:besluit_kerninstallaties#beveiligingsplan_voldoet | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_beveiligingsplan_voldoet |  |
| rr:besluit_kerninstallaties#noodplan_voldoet | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_noodplan_voldoet |  |
| rr:besluit_kerninstallaties#deskundigheid_voldoende | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_deskundigheid_voldoende |  |
| rr:besluit_kerninstallaties#administratieve_eisen_voldaan | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_administratieve_eisen_voldaan |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Alle_administratieve_eisen_voldaan | q_administratieve_eisen_voldaan | pass |  |
| Alle_administratieve_eisen_voldaan | q_beveiligingsplan_voldoet | pass |  |
| Alle_administratieve_eisen_voldaan | q_deskundigheid_voldoende | pass |  |
| Alle_administratieve_eisen_voldaan | q_financiele_zekerheid_gesteld | pass |  |
| Alle_administratieve_eisen_voldaan | q_noodplan_voldoet | pass |  |
| Financiële_zekerheid_te_laag | q_administratieve_eisen_voldaan | pass |  |
| Financiële_zekerheid_te_laag | q_financiele_zekerheid_gesteld | pass |  |
| Geen_beveiligingsplan | q_administratieve_eisen_voldaan | pass |  |
| Geen_beveiligingsplan | q_beveiligingsplan_voldoet | pass |  |
| Geen_noodplan | q_administratieve_eisen_voldaan | pass |  |
| Geen_noodplan | q_noodplan_voldoet | pass |  |
| Onvoldoende_deskundigen | q_administratieve_eisen_voldaan | pass |  |
| Onvoldoende_deskundigen | q_deskundigheid_voldoende | pass |  |
| Meerdere_eisen_niet_voldaan | q_administratieve_eisen_voldaan | pass |  |
| Meerdere_eisen_niet_voldaan | q_beveiligingsplan_voldoet | pass |  |
| Meerdere_eisen_niet_voldaan | q_deskundigheid_voldoende | pass |  |
| Meerdere_eisen_niet_voldaan | q_financiele_zekerheid_gesteld | pass |  |
| Meerdere_eisen_niet_voldaan | q_noodplan_voldoet | pass |  |
| Minimale_financiële_zekerheid_precies_voldoende | q_administratieve_eisen_voldaan | pass |  |
| Minimale_financiële_zekerheid_precies_voldoende | q_deskundigheid_voldoende | pass |  |
| Minimale_financiële_zekerheid_precies_voldoende | q_financiele_zekerheid_gesteld | pass |  |
| Ruim_voldoende_financiële_zekerheid_en_deskundigen | q_administratieve_eisen_voldaan | pass |  |
| Ruim_voldoende_financiële_zekerheid_en_deskundigen | q_deskundigheid_voldoende | pass |  |
| Ruim_voldoende_financiële_zekerheid_en_deskundigen | q_financiele_zekerheid_gesteld | pass |  |
| Zeer_hoge_financiële_zekerheid_maar_geen_plannen | q_administratieve_eisen_voldaan | pass |  |
| Zeer_hoge_financiële_zekerheid_maar_geen_plannen | q_beveiligingsplan_voldoet | pass |  |
| Zeer_hoge_financiële_zekerheid_maar_geen_plannen | q_deskundigheid_voldoende | pass |  |
| Zeer_hoge_financiële_zekerheid_maar_geen_plannen | q_financiele_zekerheid_gesteld | pass |  |
| Zeer_hoge_financiële_zekerheid_maar_geen_plannen | q_noodplan_voldoet | pass |  |


## Coverage of the law's feature files

The law's feature files state 29 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 29 (29 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 29 |
