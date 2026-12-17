# Migration ledger: rr_algemene_wet_inzake_rijksbelastingen

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/algemene_wet_inzake_rijksbelastingen.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 15 |
| approximated | 0 |
| residue | 0 |
| **total** | 15 |

Fidelity: 0 source test(s) translated to scenarios; not run.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:algemene_wet_inzake_rijksbelastingen#aanslag_of_navorderingsaanslag_vastgesteld | input | encoded | input -> a fact the scenario states | the rule aanslag of navorderingsaanslag vastgesteld holds |  |
| rr:algemene_wet_inzake_rijksbelastingen#belastbaar_loon | input | encoded | input -> a fact the scenario states | the belastbaar loon is *a number* |  |
| rr:algemene_wet_inzake_rijksbelastingen#beleggingen | input | encoded | input -> a fact the scenario states | the beleggingen is *a number* |  |
| rr:algemene_wet_inzake_rijksbelastingen#eigen_woning | input | encoded | input -> a fact the scenario states | the eigen woning is *a number* |  |
| rr:algemene_wet_inzake_rijksbelastingen#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the loon uit dienstbetrekking is *a number* |  |
| rr:algemene_wet_inzake_rijksbelastingen#onroerend_goed | input | encoded | input -> a fact the scenario states | the onroerend goed is *a number* |  |
| rr:algemene_wet_inzake_rijksbelastingen#reguliere_voordelen | input | encoded | input -> a fact the scenario states | the reguliere voordelen is *a number* |  |
| rr:algemene_wet_inzake_rijksbelastingen#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the resultaat overige werkzaamheden is *a number* |  |
| rr:algemene_wet_inzake_rijksbelastingen#schulden | input | encoded | input -> a fact the scenario states | the schulden is *a number* |  |
| rr:algemene_wet_inzake_rijksbelastingen#spaargeld | input | encoded | input -> a fact the scenario states | the spaargeld is *a number* |  |
| rr:algemene_wet_inzake_rijksbelastingen#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the uitkeringen en pensioenen is *a number* |  |
| rr:algemene_wet_inzake_rijksbelastingen#vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the vervreemdingsvoordelen is *a number* |  |
| rr:algemene_wet_inzake_rijksbelastingen#verzamelinkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the verzamelinkomen in eurocent is *a number* |  |
| rr:algemene_wet_inzake_rijksbelastingen#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the winst uit onderneming is *a number* |  |
| rr:algemene_wet_inzake_rijksbelastingen#inkomensgegeven_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | the inkomensgegeven in eurocent is *a number* |  |


## Coverage of the law's feature files

The law's feature files state 0 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
