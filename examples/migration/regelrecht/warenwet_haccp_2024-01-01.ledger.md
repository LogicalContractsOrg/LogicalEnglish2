# Migration ledger: rr_warenwet_haccp

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/warenwet/haccp.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 14 |
| approximated | 0 |
| residue | 0 |
| **total** | 14 |

Fidelity: **11 of 11** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:warenwet/haccp#bereidt_of_serveert_voedsel | input | encoded | input -> a fact the scenario states | rs_bereidt_of_serveert_voedsel |  |
| rr:warenwet/haccp#heeft_haccp_systeem | input | encoded | input -> a fact the scenario states | rs_heeft_haccp_systeem |  |
| rr:warenwet/haccp#is_geregistreerd_nvwa | input | encoded | input -> a fact the scenario states | rs_is_geregistreerd_nvwa |  |
| rr:warenwet/haccp#sbi_code | input | encoded | input -> a fact the scenario states | rs_sbi_code |  |
| rr:warenwet/haccp#type_haccp_systeem | input | encoded | input -> a fact the scenario states | rs_type_haccp_systeem |  |
| rr:warenwet/haccp#warenwet_haccp_toezichthouder | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_warenwet_haccp_toezichthouder |  |
| rr:warenwet/haccp#warenwet_haccp_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_warenwet_haccp_voldoet_aan_voorwaarden |  |
| rr:warenwet/haccp#is_levensmiddelenbedrijf | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_is_levensmiddelenbedrijf |  |
| rr:warenwet/haccp#heeft_haccp_verplichting | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_heeft_haccp_verplichting |  |
| rr:warenwet/haccp#warenwet_haccp_is_geregistreerd | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_warenwet_haccp_is_geregistreerd |  |
| rr:warenwet/haccp#heeft_haccp_systeem | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_heeft_haccp_systeem |  |
| rr:warenwet/haccp#voldoet_aan_verplichting | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_voldoet_aan_verplichting |  |
| rr:warenwet/haccp#type_haccp_systeem | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_type_haccp_systeem |  |
| rr:warenwet/haccp#warenwet_haccp_toezichthouder | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_warenwet_haccp_toezichthouder |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Restaurant__SBI_56101__zonder_HACCP_systeem___voldoet_niet | q_heeft_haccp_verplichting | pass |  |
| Restaurant__SBI_56101__zonder_HACCP_systeem___voldoet_niet | q_is_levensmiddelenbedrijf | pass |  |
| Restaurant__SBI_56101__zonder_HACCP_systeem___voldoet_niet | q_voldoet_aan_verplichting | pass |  |
| Restaurant__SBI_56101__zonder_HACCP_systeem___voldoet_niet | q_warenwet_haccp_voldoet_aan_voorwaarden | pass |  |
| Bedrijf_met_niet_voedings_SBI_maar_serveert_wel_voedsel___verplichting_geldt | q_heeft_haccp_verplichting | pass |  |
| Bedrijf_met_niet_voedings_SBI_maar_serveert_wel_voedsel___verplichting_geldt | q_is_levensmiddelenbedrijf | pass |  |
| Bedrijf_met_niet_voedings_SBI_maar_serveert_wel_voedsel___verplichting_geldt | q_voldoet_aan_verplichting | pass |  |
| Bedrijf_met_niet_voedings_SBI_maar_serveert_wel_voedsel___verplichting_geldt | q_warenwet_haccp_is_geregistreerd | pass |  |
| Bedrijf_met_niet_voedings_SBI_maar_serveert_wel_voedsel___verplichting_geldt | q_warenwet_haccp_voldoet_aan_voorwaarden | pass |  |
| Kledingwinkel___geen_levensmiddelenbedrijf | q_warenwet_haccp_voldoet_aan_voorwaarden | pass |  |
| IT_bedrijf___geen_levensmiddelenbedrijf | q_warenwet_haccp_voldoet_aan_voorwaarden | pass |  |


## Coverage of the law's feature files

The law's feature files state 21 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 11 (11 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| not written: an output the twin does not compute, or a scenario with no expectation it can state | 1 |
| taken: checked or pending | 11 |
| not taken: a step the reader does not take | 9 |
