# Migration ledger: rr_algemene_wet_inkomensafhankelijke_regelingen

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/algemene_wet_inkomensafhankelijke_regelingen.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 27 |
| approximated | 0 |
| residue | 0 |
| **total** | 27 |

Fidelity: **3 of 3** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:algemene_wet_inkomensafhankelijke_regelingen#aanslag_of_navorderingsaanslag_vastgesteld | input | encoded | input -> a fact the scenario states | the rule aanslag of navorderingsaanslag vastgesteld holds |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#belastbaar_loon | input | encoded | input -> a fact the scenario states | the belastbaar loon is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#beleggingen | input | encoded | input -> a fact the scenario states | the beleggingen is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#eigen_woning | input | encoded | input -> a fact the scenario states | the eigen woning is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#inkomensgegeven_in_eurocent | input | encoded | input -> a fact the scenario states | the inkomensgegeven in eurocent is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the loon uit dienstbetrekking is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#niet_in_nederland_belastbaar_inkomen | input | encoded | input -> a fact the scenario states | the niet in nederland belastbaar inkomen is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#onroerend_goed | input | encoded | input -> a fact the scenario states | the onroerend goed is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#partner_bsn | input | encoded | input -> a fact the scenario states | the partner bsn is *a text* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#partnerschap_type | input | encoded | input -> a fact the scenario states | the partnerschap type is *a text* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#reguliere_voordelen | input | encoded | input -> a fact the scenario states | the reguliere voordelen is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the resultaat overige werkzaamheden is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#schulden | input | encoded | input -> a fact the scenario states | the schulden is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#spaargeld | input | encoded | input -> a fact the scenario states | the spaargeld is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the uitkeringen en pensioenen is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the vervreemdingsvoordelen is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#verzamelinkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the verzamelinkomen in eurocent is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#voorschot | input | encoded | input -> a fact the scenario states | the voorschot is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the winst uit onderneming is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#algemene_wet_inkomensafhankelijke_regelingen_berekeningsjaar | derived | encoded | derived value -> a rule, the formula's names as conditions | the algemene wet inkomensafhankelijke regelingen berekeningsjaar is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#heeft_toeslagpartner | derived | encoded | derived judgment -> a rule concluding a sentence | the rule heeft toeslagpartner holds |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#bsn_toeslagpartner | derived | encoded | derived value -> a rule, the formula's names as conditions | the bsn toeslagpartner is *a text* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#algemene_wet_inkomensafhankelijke_regelingen_toetsingsinkomen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the algemene wet inkomensafhankelijke regelingen toetsingsinkomen in eurocent is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#aantal_termijnen_voorschot | derived | encoded | derived value -> a rule, the formula's names as conditions | the aantal termijnen voorschot is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#termijnbedrag_voorschot_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the termijnbedrag voorschot in eurocent is *a number* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#algemene_wet_inkomensafhankelijke_regelingen_wet_naam | derived | encoded | derived value -> a rule, the formula's names as conditions | the algemene wet inkomensafhankelijke regelingen wet naam is *a text* |  |
| rr:algemene_wet_inkomensafhankelijke_regelingen#kalenderjaar | derived | encoded | derived value -> a rule, the formula's names as conditions | the kalenderjaar is *a number* |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Een_voorschot_dat_deelbaar_is_door_twaalf | q_aantal_termijnen_voorschot | pass |  |
| Een_voorschot_dat_deelbaar_is_door_twaalf | q_termijnbedrag_voorschot_in_eurocent | pass |  |
| Een_termijn_in_hele_centen | q_termijnbedrag_voorschot_in_eurocent | pass |  |


## Coverage of the law's feature files

The law's feature files state 3 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 3 (3 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 3 |
