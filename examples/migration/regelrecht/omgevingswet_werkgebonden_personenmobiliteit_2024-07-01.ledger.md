# Migration ledger: rr_omgevingswet_werkgebonden_personenmobiliteit

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/omgevingswet/werkgebonden_personenmobiliteit.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 6 |
| approximated | 0 |
| residue | 0 |
| **total** | 6 |

Fidelity: **4 of 4** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:omgevingswet/werkgebonden_personenmobiliteit#aantal_werknemers | input | encoded | input -> a fact the scenario states | rs_aantal_werknemers |  |
| rr:omgevingswet/werkgebonden_personenmobiliteit#verstrekt_mobiliteitsvergoeding | input | encoded | input -> a fact the scenario states | rs_verstrekt_mobiliteitsvergoeding |  |
| rr:omgevingswet/werkgebonden_personenmobiliteit#werknemers_drempel | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_werknemers_drempel |  |
| rr:omgevingswet/werkgebonden_personenmobiliteit#omgevingswet_werkgebonden_personenmobiliteit_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_omgevingswet_werkgebonden_personenmobiliteit_voldoet_aan_voorwaarden |  |
| rr:omgevingswet/werkgebonden_personenmobiliteit#rapportageverplichting | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_rapportageverplichting |  |
| rr:omgevingswet/werkgebonden_personenmobiliteit#aantal_werknemers | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_aantal_werknemers |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Organisatie_met_100_werknemers_is_verplicht_te_rapporteren | q_omgevingswet_werkgebonden_personenmobiliteit_voldoet_aan_voorwaarden | pass |  |
| Organisatie_met_100_werknemers_is_verplicht_te_rapporteren | q_rapportageverplichting | pass |  |
| Organisatie_met_99_werknemers_is_niet_verplicht_te_rapporteren | q_omgevingswet_werkgebonden_personenmobiliteit_voldoet_aan_voorwaarden | pass |  |
| Organisatie_zonder_mobiliteitsvergoeding_hoeft_niet_te_rapporteren | q_omgevingswet_werkgebonden_personenmobiliteit_voldoet_aan_voorwaarden | pass |  |


## Coverage of the law's feature files

The law's feature files state 17 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 4 (4 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| not written: an output the twin does not compute, or a scenario with no expectation it can state | 1 |
| taken: checked or pending | 4 |
| not taken: a When on another law | 12 |
