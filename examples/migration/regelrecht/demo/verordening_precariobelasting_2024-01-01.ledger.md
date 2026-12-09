# Migration ledger: rr_verordening_precariobelasting

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/verordening_precariobelasting.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 16 |
| approximated | 0 |
| residue | 0 |
| **total** | 16 |

Fidelity: **16 of 16** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:verordening_precariobelasting#heeft_actieve_vergunning | input | encoded | input -> a fact the scenario states | rs_heeft_actieve_vergunning |  |
| rr:verordening_precariobelasting#heeft_terras | input | encoded | input -> a fact the scenario states | rs_heeft_terras |  |
| rr:verordening_precariobelasting#is_openbare_weg | input | encoded | input -> a fact the scenario states | rs_is_openbare_weg |  |
| rr:verordening_precariobelasting#organisatie_gegevens_aantal_werknemers | input | encoded | input -> a fact the scenario states | rs_organisatie_gegevens_aantal_werknemers |  |
| rr:verordening_precariobelasting#organisatie_gegevens_datum_aanvang | input | encoded | input -> a fact the scenario states | rs_organisatie_gegevens_datum_aanvang |  |
| rr:verordening_precariobelasting#organisatie_gegevens_rechtsvorm | input | encoded | input -> a fact the scenario states | rs_organisatie_gegevens_rechtsvorm |  |
| rr:verordening_precariobelasting#organisatie_gegevens_status | input | encoded | input -> a fact the scenario states | rs_organisatie_gegevens_status |  |
| rr:verordening_precariobelasting#organisatie_gegevens_vestigingsadres | input | encoded | input -> a fact the scenario states | rs_organisatie_gegevens_vestigingsadres |  |
| rr:verordening_precariobelasting#vergunde_oppervlakte | input | encoded | input -> a fact the scenario states | rs_vergunde_oppervlakte |  |
| rr:verordening_precariobelasting#precario_tarief_per_m2 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_precario_tarief_per_m2 |  |
| rr:verordening_precariobelasting#vrijstellingsdrempel_m2 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_vrijstellingsdrempel_m2 |  |
| rr:verordening_precariobelasting#verordening_precariobelasting_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_verordening_precariobelasting_voldoet_aan_voorwaarden |  |
| rr:verordening_precariobelasting#is_belastingplichtig | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_is_belastingplichtig |  |
| rr:verordening_precariobelasting#tarief_per_m2_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_tarief_per_m2_in_eurocent |  |
| rr:verordening_precariobelasting#heffingsmaatstaf_m2 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_heffingsmaatstaf_m2 |  |
| rr:verordening_precariobelasting#belasting_per_jaar_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_belasting_per_jaar_in_eurocent |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Belastingplichtig___terras_80_m___boven_vrijstellingsdrempel_ | q_belasting_per_jaar_in_eurocent | pass |  |
| Belastingplichtig___terras_80_m___boven_vrijstellingsdrempel_ | q_heffingsmaatstaf_m2 | pass |  |
| Belastingplichtig___terras_80_m___boven_vrijstellingsdrempel_ | q_is_belastingplichtig | pass |  |
| Belastingplichtig___terras_80_m___boven_vrijstellingsdrempel_ | q_tarief_per_m2_in_eurocent | pass |  |
| Belastingplichtig___terras_80_m___boven_vrijstellingsdrempel_ | q_verordening_precariobelasting_voldoet_aan_voorwaarden | pass |  |
| Belastingplichtig___terras_precies_50_m___op_vrijstellingsdrempel_ | q_belasting_per_jaar_in_eurocent | pass |  |
| Belastingplichtig___terras_precies_50_m___op_vrijstellingsdrempel_ | q_heffingsmaatstaf_m2 | pass |  |
| Belastingplichtig___terras_precies_50_m___op_vrijstellingsdrempel_ | q_is_belastingplichtig | pass |  |
| Belastingplichtig___terras_precies_50_m___op_vrijstellingsdrempel_ | q_verordening_precariobelasting_voldoet_aan_voorwaarden | pass |  |
| Belastingplichtig___klein_terras_20_m___onder_vrijstellingsdrempel_ | q_belasting_per_jaar_in_eurocent | pass |  |
| Belastingplichtig___klein_terras_20_m___onder_vrijstellingsdrempel_ | q_heffingsmaatstaf_m2 | pass |  |
| Belastingplichtig___klein_terras_20_m___onder_vrijstellingsdrempel_ | q_is_belastingplichtig | pass |  |
| Belastingplichtig___klein_terras_20_m___onder_vrijstellingsdrempel_ | q_verordening_precariobelasting_voldoet_aan_voorwaarden | pass |  |
| Niet_belastingplichtig___geen_terras | q_verordening_precariobelasting_voldoet_aan_voorwaarden | pass |  |
| Niet_belastingplichtig___geen_actieve_terrasvergunning | q_verordening_precariobelasting_voldoet_aan_voorwaarden | pass |  |
| Niet_belastingplichtig___locatie_niet_op_openbare_weg | q_verordening_precariobelasting_voldoet_aan_voorwaarden | pass |  |


## Coverage of the law's feature files

The law's feature files state 16 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 16 (16 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 16 |
