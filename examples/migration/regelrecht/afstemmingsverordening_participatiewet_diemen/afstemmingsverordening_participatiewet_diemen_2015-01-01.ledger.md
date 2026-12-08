# Migration ledger: rr_afstemmingsverordening_participatiewet_diemen

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/afstemmingsverordening_participatiewet_diemen.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-08
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 14 |
| approximated | 0 |
| residue | 0 |
| **total** | 14 |

Fidelity: **12 of 12** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:afstemmingsverordening_participatiewet_diemen#heeft_als_alleenstaande_ouder_geen_deeltijdarbeid_getracht | input | encoded | input -> a fact the scenario states | rs_heeft_als_alleenstaande_ouder_geen_deeltijdarbeid_getracht |  |
| rr:afstemmingsverordening_participatiewet_diemen#heeft_niet_meegewerkt_onderzoek_jongeren | input | encoded | input -> a fact the scenario states | rs_heeft_niet_meegewerkt_onderzoek_jongeren |  |
| rr:afstemmingsverordening_participatiewet_diemen#heeft_niet_meegewerkt_plan_van_aanpak | input | encoded | input -> a fact the scenario states | rs_heeft_niet_meegewerkt_plan_van_aanpak |  |
| rr:afstemmingsverordening_participatiewet_diemen#heeft_niet_naar_vermogen_arbeid_getracht_te_verkrijgen | input | encoded | input -> a fact the scenario states | rs_heeft_niet_naar_vermogen_arbeid_getracht_te_verkrijgen |  |
| rr:afstemmingsverordening_participatiewet_diemen#heeft_niet_tijdig_geregistreerd_uwv | input | encoded | input -> a fact the scenario states | rs_heeft_niet_tijdig_geregistreerd_uwv |  |
| rr:afstemmingsverordening_participatiewet_diemen#heeft_tegenprestatie_niet_verricht | input | encoded | input -> a fact the scenario states | rs_heeft_tegenprestatie_niet_verricht |  |
| rr:afstemmingsverordening_participatiewet_diemen#duur_maanden | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_duur_maanden |  |
| rr:afstemmingsverordening_participatiewet_diemen#percentage_categorie_1 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_percentage_categorie_1 |  |
| rr:afstemmingsverordening_participatiewet_diemen#percentage_categorie_2 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_percentage_categorie_2 |  |
| rr:afstemmingsverordening_participatiewet_diemen#percentage_lid_5 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_percentage_lid_5 |  |
| rr:afstemmingsverordening_participatiewet_diemen#gedragscategorie | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_gedragscategorie |  |
| rr:afstemmingsverordening_participatiewet_diemen#verlaging_percentage | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verlaging_percentage |  |
| rr:afstemmingsverordening_participatiewet_diemen#afstemmingsverordening_participatiewet_diemen_duur_maanden | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_afstemmingsverordening_participatiewet_diemen_duur_maanden |  |
| rr:afstemmingsverordening_participatiewet_diemen#verlaging_percentage_lid_5 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_verlaging_percentage_lid_5 |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Niet_tijdig_geregistreerd_bij_UWV_geeft_categorie_1 | q_afstemmingsverordening_participatiewet_diemen_duur_maanden | pass |  |
| Niet_tijdig_geregistreerd_bij_UWV_geeft_categorie_1 | q_gedragscategorie | pass |  |
| Niet_tijdig_geregistreerd_bij_UWV_geeft_categorie_1 | q_verlaging_percentage | pass |  |
| Niet_meewerken_aan_het_plan_van_aanpak_geeft_categorie_2 | q_gedragscategorie | pass |  |
| Niet_meewerken_aan_het_plan_van_aanpak_geeft_categorie_2 | q_verlaging_percentage | pass |  |
| Tegenprestatie_niet_verricht_geeft_ook_categorie_2 | q_gedragscategorie | pass |  |
| Niet_naar_vermogen_arbeid_getracht_te_verkrijgen_geeft_categorie_3 | q_gedragscategorie | pass |  |
| Niet_naar_vermogen_arbeid_getracht_te_verkrijgen_geeft_categorie_3 | q_verlaging_percentage | pass |  |
| Samenloop_van_categorie_1_en_categorie_3_geeft_de_zwaarste_categorie | q_gedragscategorie | pass |  |
| Art__9_leest_de_categorie_via_art__7_zonder_losse_parameter | q_afstemmingsverordening_participatiewet_diemen_duur_maanden | pass |  |
| Art__9_leest_de_categorie_via_art__7_zonder_losse_parameter | q_verlaging_percentage | pass |  |
| Rechtstreeks_meegegeven_gedragscategorie_overschrijft_de_afleiding_via_art__7 | q_verlaging_percentage | pass |  |

