# Migration ledger: rr_zvw_werkgeversbijdrage

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/zvw/werkgeversbijdrage.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 5 |
| approximated | 0 |
| residue | 0 |
| **total** | 5 |

Fidelity: **20 of 20** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:zvw/werkgeversbijdrage#bruto_loon | input | encoded | input -> a fact the scenario states | rs_bruto_loon |  |
| rr:zvw/werkgeversbijdrage#zvw_werkgeversbijdrage_maximum_bijdrage_inkomen | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_zvw_werkgeversbijdrage_maximum_bijdrage_inkomen |  |
| rr:zvw/werkgeversbijdrage#zvw_percentage | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_zvw_percentage |  |
| rr:zvw/werkgeversbijdrage#zvw_werkgeversbijdrage_bijdrage_inkomen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_zvw_werkgeversbijdrage_bijdrage_inkomen_in_eurocent |  |
| rr:zvw/werkgeversbijdrage#zvw_werkgeversbijdrage_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_zvw_werkgeversbijdrage_in_eurocent |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Werknemer_met_modaal_inkomen___volledige_berekening | q_zvw_werkgeversbijdrage_bijdrage_inkomen_in_eurocent | pass |  |
| Werknemer_met_modaal_inkomen___volledige_berekening | q_zvw_werkgeversbijdrage_in_eurocent | pass |  |
| Werknemer_met_laag_inkomen__minimumloon_ | q_zvw_werkgeversbijdrage_bijdrage_inkomen_in_eurocent | pass |  |
| Werknemer_met_laag_inkomen__minimumloon_ | q_zvw_werkgeversbijdrage_in_eurocent | pass |  |
| Werknemer_met_hoog_inkomen___aftopping_op_maximum_bijdrage_inkomen | q_zvw_werkgeversbijdrage_bijdrage_inkomen_in_eurocent | pass |  |
| Werknemer_met_hoog_inkomen___aftopping_op_maximum_bijdrage_inkomen | q_zvw_werkgeversbijdrage_in_eurocent | pass |  |
| Werknemer_met_inkomen_precies_op_maximum | q_zvw_werkgeversbijdrage_bijdrage_inkomen_in_eurocent | pass |  |
| Werknemer_met_inkomen_precies_op_maximum | q_zvw_werkgeversbijdrage_in_eurocent | pass |  |
| Werknemer_met_inkomen_net_onder_maximum | q_zvw_werkgeversbijdrage_bijdrage_inkomen_in_eurocent | pass |  |
| Werknemer_met_inkomen_net_onder_maximum | q_zvw_werkgeversbijdrage_in_eurocent | pass |  |
| Werknemer_met_zeer_hoog_inkomen___maximale_werkgeversbijdrage | q_zvw_werkgeversbijdrage_bijdrage_inkomen_in_eurocent | pass |  |
| Werknemer_met_zeer_hoog_inkomen___maximale_werkgeversbijdrage | q_zvw_werkgeversbijdrage_in_eurocent | pass |  |
| Werknemer_met_nul_inkomen | q_zvw_werkgeversbijdrage_bijdrage_inkomen_in_eurocent | pass |  |
| Werknemer_met_nul_inkomen | q_zvw_werkgeversbijdrage_in_eurocent | pass |  |
| Werknemer_parttime___proportioneel_inkomen | q_zvw_werkgeversbijdrage_bijdrage_inkomen_in_eurocent | pass |  |
| Werknemer_parttime___proportioneel_inkomen | q_zvw_werkgeversbijdrage_in_eurocent | pass |  |
| Directeur_grootaandeelhouder__DGA__met_gebruikelijk_loon | q_zvw_werkgeversbijdrage_bijdrage_inkomen_in_eurocent | pass |  |
| Directeur_grootaandeelhouder__DGA__met_gebruikelijk_loon | q_zvw_werkgeversbijdrage_in_eurocent | pass |  |
| Berekening_met_decimalen_in_bruto_loon | q_zvw_werkgeversbijdrage_bijdrage_inkomen_in_eurocent | pass |  |
| Berekening_met_decimalen_in_bruto_loon | q_zvw_werkgeversbijdrage_in_eurocent | pass |  |


## Coverage of the law's feature files

The law's feature files state 20 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 20 (20 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 20 |
