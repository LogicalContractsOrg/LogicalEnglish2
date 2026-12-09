# Migration ledger: rr_wet_adviescollege_ict_toetsing

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_adviescollege_ict_toetsing.yaml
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

Fidelity: **16 of 16** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_adviescollege_ict_toetsing#organisatie_type | input | encoded | input -> a fact the scenario states | rs_organisatie_type |  |
| rr:wet_adviescollege_ict_toetsing#project_type | input | encoded | input -> a fact the scenario states | rs_project_type |  |
| rr:wet_adviescollege_ict_toetsing#totale_kosten | input | encoded | input -> a fact the scenario states | rs_totale_kosten |  |
| rr:wet_adviescollege_ict_toetsing#kosten_drempel | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_kosten_drempel |  |
| rr:wet_adviescollege_ict_toetsing#adviesplicht | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_adviesplicht |  |
| rr:wet_adviescollege_ict_toetsing#project_kosten_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_project_kosten_in_eurocent |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| ICT_project_ministerie_van__10_miljoen_valt_onder_adviesplicht | q_adviesplicht | pass |  |
| ICT_project_ministerie_van__10_miljoen_valt_onder_adviesplicht | q_project_kosten_in_eurocent | pass |  |
| ICT_project_ZBO_van__6_miljoen_valt_onder_adviesplicht | q_adviesplicht | pass |  |
| ICT_project_ZBO_van__6_miljoen_valt_onder_adviesplicht | q_project_kosten_in_eurocent | pass |  |
| ICT_project_politie_van__5_miljoen_valt_precies_op_drempel | q_adviesplicht | pass |  |
| ICT_project_politie_van__5_miljoen_valt_precies_op_drempel | q_project_kosten_in_eurocent | pass |  |
| ICT_project_ministerie_van__4_miljoen_valt_niet_onder_adviesplicht | q_adviesplicht | pass |  |
| ICT_project_ministerie_van__4_miljoen_valt_niet_onder_adviesplicht | q_project_kosten_in_eurocent | pass |  |
| Wapensysteem_defensie_van__20_miljoen_valt_niet_onder_adviesplicht | q_adviesplicht | pass |  |
| Wapensysteem_defensie_van__20_miljoen_valt_niet_onder_adviesplicht | q_project_kosten_in_eurocent | pass |  |
| ICT_project_rechterlijke_macht_van__8_miljoen_valt_onder_adviesplicht | q_adviesplicht | pass |  |
| ICT_project_rechterlijke_macht_van__8_miljoen_valt_onder_adviesplicht | q_project_kosten_in_eurocent | pass |  |
| ICT_project_gemeente_van__10_miljoen_valt_niet_onder_adviesplicht | q_adviesplicht | pass |  |
| ICT_project_gemeente_van__10_miljoen_valt_niet_onder_adviesplicht | q_project_kosten_in_eurocent | pass |  |
| Complex_ICT_project_ZBO_met_hoge_kosten_valt_onder_adviesplicht | q_adviesplicht | pass |  |
| Complex_ICT_project_ZBO_met_hoge_kosten_valt_onder_adviesplicht | q_project_kosten_in_eurocent | pass |  |


## Coverage of the law's feature files

The law's feature files state 16 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 16 (16 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 16 |
