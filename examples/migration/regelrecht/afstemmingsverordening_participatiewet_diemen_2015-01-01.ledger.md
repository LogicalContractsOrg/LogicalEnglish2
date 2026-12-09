# Migration ledger: rr_afstemmingsverordening_participatiewet_diemen

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/afstemmingsverordening_participatiewet_diemen.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 19 |
| approximated | 0 |
| residue | 0 |
| **total** | 19 |

Fidelity: **14 of 14** source test expectation(s) reproduced (100%).

**1 further expectation(s) are pending** (RegelRecht's engine gives no answer here (absent or unknown) and the twin gives one: a difference not yet fixed): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:afstemmingsverordening_participatiewet_diemen#heeft_als_alleenstaande_ouder_geen_deeltijdarbeid_getracht | input | encoded | input -> a fact the scenario states | rs_heeft_als_alleenstaande_ouder_geen_deeltijdarbeid_getracht |  |
| rr:afstemmingsverordening_participatiewet_diemen#heeft_niet_meegewerkt_onderzoek_jongeren | input | encoded | input -> a fact the scenario states | rs_heeft_niet_meegewerkt_onderzoek_jongeren |  |
| rr:afstemmingsverordening_participatiewet_diemen#heeft_niet_meegewerkt_plan_van_aanpak | input | encoded | input -> a fact the scenario states | rs_heeft_niet_meegewerkt_plan_van_aanpak |  |
| rr:afstemmingsverordening_participatiewet_diemen#heeft_niet_naar_vermogen_arbeid_getracht_te_verkrijgen | input | encoded | input -> a fact the scenario states | rs_heeft_niet_naar_vermogen_arbeid_getracht_te_verkrijgen |  |
| rr:afstemmingsverordening_participatiewet_diemen#heeft_niet_tijdig_geregistreerd_uwv | input | encoded | input -> a fact the scenario states | rs_heeft_niet_tijdig_geregistreerd_uwv |  |
| rr:afstemmingsverordening_participatiewet_diemen#heeft_pensioengerechtigde_leeftijd_bereikt | input | encoded | input -> a fact the scenario states | rs_heeft_pensioengerechtigde_leeftijd_bereikt |  |
| rr:afstemmingsverordening_participatiewet_diemen#heeft_tegenprestatie_niet_verricht | input | encoded | input -> a fact the scenario states | rs_heeft_tegenprestatie_niet_verricht |  |
| rr:afstemmingsverordening_participatiewet_diemen#is_alleenstaande | input | encoded | input -> a fact the scenario states | rs_is_alleenstaande |  |
| rr:afstemmingsverordening_participatiewet_diemen#is_gehuwd | input | encoded | input -> a fact the scenario states | rs_is_gehuwd |  |
| rr:afstemmingsverordening_participatiewet_diemen#is_in_medebewoners | input | encoded | input -> a fact the scenario states | rs_is_in_medebewoners |  |
| rr:afstemmingsverordening_participatiewet_diemen#leeftijd | input | encoded | input -> a fact the scenario states | rs_leeftijd |  |
| rr:afstemmingsverordening_participatiewet_diemen#leeftijd_echtgenoot | input | encoded | input -> a fact the scenario states | rs_leeftijd_echtgenoot |  |
| rr:afstemmingsverordening_participatiewet_diemen#verlaging_percentage_lid_5 | input | encoded | input -> a fact the scenario states | rs_verlaging_percentage_lid_5 |  |
| rr:afstemmingsverordening_participatiewet_diemen#afstemmingsverordening_participatiewet_diemen_duur_maanden | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_afstemmingsverordening_participatiewet_diemen_duur_maanden |  |
| rr:afstemmingsverordening_participatiewet_diemen#percentage_categorie_1 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_percentage_categorie_1 |  |
| rr:afstemmingsverordening_participatiewet_diemen#percentage_categorie_2 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_percentage_categorie_2 |  |
| rr:afstemmingsverordening_participatiewet_diemen#gedragscategorie | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_gedragscategorie |  |
| rr:afstemmingsverordening_participatiewet_diemen#afstemmingsverordening_participatiewet_diemen_verlaging_percentage | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_afstemmingsverordening_participatiewet_diemen_verlaging_percentage |  |
| rr:afstemmingsverordening_participatiewet_diemen#afstemmingsverordening_participatiewet_diemen_duur_maanden | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_afstemmingsverordening_participatiewet_diemen_duur_maanden |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Niet_tijdig_geregistreerd_bij_UWV_geeft_categorie_1 | q_afstemmingsverordening_participatiewet_diemen_duur_maanden | pass |  |
| Niet_tijdig_geregistreerd_bij_UWV_geeft_categorie_1 | q_afstemmingsverordening_participatiewet_diemen_verlaging_percentage | pass |  |
| Niet_tijdig_geregistreerd_bij_UWV_geeft_categorie_1 | q_gedragscategorie | pass |  |
| Niet_meewerken_aan_het_plan_van_aanpak_geeft_categorie_2 | q_afstemmingsverordening_participatiewet_diemen_verlaging_percentage | pass |  |
| Niet_meewerken_aan_het_plan_van_aanpak_geeft_categorie_2 | q_gedragscategorie | pass |  |
| Tegenprestatie_niet_verricht_geeft_ook_categorie_2 | q_gedragscategorie | pass |  |
| Niet_naar_vermogen_arbeid_getracht_te_verkrijgen_geeft_categorie_3 | q_afstemmingsverordening_participatiewet_diemen_verlaging_percentage | pass |  |
| Niet_naar_vermogen_arbeid_getracht_te_verkrijgen_geeft_categorie_3 | q_gedragscategorie | pass |  |
| Samenloop_van_categorie_1_en_categorie_3_geeft_de_zwaarste_categorie | q_gedragscategorie | pass |  |
| Geen_van_de_gedragingen_geeft_geen_gedragscategorie | q_afstemmingsverordening_participatiewet_diemen_verlaging_percentage | pass |  |
| Geen_van_de_gedragingen_geeft_geen_gedragscategorie | q_gedragscategorie | pass |  |
| Art__9_leest_de_categorie_via_art__7_zonder_losse_parameter | q_afstemmingsverordening_participatiewet_diemen_duur_maanden | pass |  |
| Art__9_leest_de_categorie_via_art__7_zonder_losse_parameter | q_afstemmingsverordening_participatiewet_diemen_verlaging_percentage | pass |  |
| Rechtstreeks_meegegeven_gedragscategorie_overschrijft_de_afleiding_via_art__7 | q_afstemmingsverordening_participatiewet_diemen_verlaging_percentage | pass |  |


## Coverage of the law's feature files

The law's feature files state 15 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 14 (14 pass, 0 fail) and keeps 1 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 12 |
| taken: is absent or is unknown (an expectation of no answer, when the twin computes the output) | 3 |
