# Migration ledger: rr_regeling_vaststelling_schoolvakanties_20252030

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/regeling_vaststelling_schoolvakanties_20252030.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 12 |
| approximated | 0 |
| residue | 1 |
| **total** | 13 |

Fidelity: **33 of 33** source test expectation(s) reproduced (100%).

**1 further expectation(s) are pending** (waits for residue r1): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:regeling_vaststelling_schoolvakanties_20252030#deel_van_gemeente | input | encoded | input -> a fact the scenario states | the deel van gemeente is *a text* |  |
| rr:regeling_vaststelling_schoolvakanties_20252030#eerste_jaar_schooljaar | input | encoded | input -> a fact the scenario states | the eerste jaar schooljaar is *a number* |  |
| rr:regeling_vaststelling_schoolvakanties_20252030#gemeente | input | encoded | input -> a fact the scenario states | the gemeente is *a text* |  |
| rr:regeling_vaststelling_schoolvakanties_20252030#jaar | input | encoded | input -> a fact the scenario states | the jaar is *a number* |  |
| rr:regeling_vaststelling_schoolvakanties_20252030#provincie | input | encoded | input -> a fact the scenario states | the provincie is *a text* |  |
| rr:regeling_vaststelling_schoolvakanties_20252030#regio_van_school | derived | residue | residue block r1 with the rule's YAML | the regio van school is *a text* |  |
| rr:regeling_vaststelling_schoolvakanties_20252030#regio | derived | encoded | derived value -> a rule, the formula's names as conditions | the regio is *a text* |  |
| rr:regeling_vaststelling_schoolvakanties_20252030#kerstvakantie_eerste_dag | derived | encoded | derived value -> a rule, the formula's names as conditions | the kerstvakantie eerste dag is *a date* |  |
| rr:regeling_vaststelling_schoolvakanties_20252030#kerstvakantie_laatste_dag | derived | encoded | derived value -> a rule, the formula's names as conditions | the kerstvakantie laatste dag is *a date* |  |
| rr:regeling_vaststelling_schoolvakanties_20252030#meivakantie_eerste_dag | derived | encoded | derived value -> a rule, the formula's names as conditions | the meivakantie eerste dag is *a date* |  |
| rr:regeling_vaststelling_schoolvakanties_20252030#meivakantie_laatste_dag | derived | encoded | derived value -> a rule, the formula's names as conditions | the meivakantie laatste dag is *a date* |  |
| rr:regeling_vaststelling_schoolvakanties_20252030#zomervakantie_eerste_dag | derived | encoded | derived value -> a rule, the formula's names as conditions | the zomervakantie eerste dag is *a date* |  |
| rr:regeling_vaststelling_schoolvakanties_20252030#zomervakantie_laatste_dag | derived | encoded | derived value -> a rule, the formula's names as conditions | the zomervakantie laatste dag is *a date* |  |

## Residue

- **rr:regeling_vaststelling_schoolvakanties_20252030#regio_van_school** (derived) — residue block r1 with the rule's YAML; in the program: the regio van school is *a text*. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Een_gemeente_in_Noord_Holland_ligt_in_regio_Noord | q_regio | pass |  |
| Zeewolde_ligt_in_regio_Midden__de_rest_van_Flevoland_in_Noord | q_regio | pass |  |
| Almere_ligt_in_regio_Noord | q_regio | pass |  |
| Eemnes_ligt_in_regio_Noord__de_rest_van_Utrecht_in_Midden | q_regio | pass |  |
| De_voormalige_gemeente_Abcoude_ligt_in_regio_Noord | q_regio | pass |  |
| Amersfoort_ligt_in_regio_Midden | q_regio | pass |  |
| Hattem_ligt_als_enige_gemeente_van_Gelderland_in_regio_Noord | q_regio | pass |  |
| Apeldoorn_ligt_in_regio_Midden | q_regio | pass |  |
| Nijmegen_ligt_in_regio_Zuid | q_regio | pass |  |
| De_voormalige_gemeente_Didam_in_Montferland_ligt_in_regio_Zuid | q_regio | pass |  |
| Montferland_buiten_Didam_ligt_in_regio_Midden | q_regio | pass |  |
| De_kern_Dussen_in_Altena_ligt_in_regio_Zuid | q_regio | pass |  |
| Altena_buiten_Aalburg__Hank_en_Dussen_ligt_in_regio_Midden | q_regio | pass |  |
| Een_gemeente_in_Limburg_ligt_in_regio_Zuid | q_regio | pass |  |
| Bonaire_ligt_in_regio_Caribisch_Nederland | q_regio | pass |  |
| West_Betuwe_noemt_artikel_3_niet__dus_ligt_het_in_geen_regio | q_regio | pass |  |
| De_kerstvakantie_van_het_schooljaar_2026_2027_geldt_voor_elke_regio | q_kerstvakantie_eerste_dag | pass |  |
| De_kerstvakantie_van_het_schooljaar_2026_2027_geldt_voor_elke_regio | q_kerstvakantie_laatste_dag | pass |  |
| De_kerstvakantie_van_het_schooljaar_2026_2027_geldt_voor_elke_regio | q_meivakantie_eerste_dag | pass |  |
| De_kerstvakantie_van_het_schooljaar_2026_2027_geldt_voor_elke_regio | q_meivakantie_laatste_dag | pass |  |
| Caribisch_Nederland_heeft_geen_kerst__en_meivakantie_uit_artikel_5 | q_kerstvakantie_eerste_dag | pass |  |
| Caribisch_Nederland_heeft_geen_kerst__en_meivakantie_uit_artikel_5 | q_meivakantie_laatste_dag | pass |  |
| De_zomervakantie_van_2027_verschilt_per_regio | q_zomervakantie_eerste_dag | pass |  |
| De_zomervakantie_van_2027_verschilt_per_regio | q_zomervakantie_laatste_dag | pass |  |
| In_regio_Zuid_loopt_de_zomervakantie_van_2027_tot_in_september | q_zomervakantie_eerste_dag | pass |  |
| In_regio_Zuid_loopt_de_zomervakantie_van_2027_tot_in_september | q_zomervakantie_laatste_dag | pass |  |
| Voor_een_jaar_buiten_de_regeling_stelt_zij_geen_zomervakantie_vast | q_zomervakantie_eerste_dag | pass |  |
| De_voormalige_gemeente_Aalburg_in_Altena_ligt_in_regio_Zuid | q_regio | pass |  |
| De_kern_Hank_in_Altena_ligt_in_regio_Zuid | q_regio | pass |  |
| Neder_Betuwe_ligt_in_regio_Midden | q_regio | pass |  |
| De_voormalige_gemeente_Dodewaard_in_Neder_Betuwe_ligt_in_regio_Zuid | q_regio | pass |  |
| De_grote_vakantie_van_2028_in_Caribisch_Nederland | q_zomervakantie_eerste_dag | pass |  |
| De_grote_vakantie_van_2028_in_Caribisch_Nederland | q_zomervakantie_laatste_dag | pass |  |


## Coverage of the law's feature files

The law's feature files state 34 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 33 (33 pass, 0 fail) and keeps 1 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 29 |
| taken: is absent or is unknown (an expectation of no answer, when the twin computes the output) | 5 |
