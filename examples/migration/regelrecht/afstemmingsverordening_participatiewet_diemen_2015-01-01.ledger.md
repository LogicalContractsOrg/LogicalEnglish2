# Migration ledger: rr_afstemmingsverordening_participatiewet_diemen

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/afstemmingsverordening_participatiewet_diemen.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 20 |
| approximated | 0 |
| residue | 0 |
| **total** | 20 |

Fidelity: **14 of 14** source test expectation(s) reproduced (100%).

**1 further expectation(s) are pending** (RegelRecht's engine gives no answer here (absent or unknown) and the twin gives one: a difference not yet fixed): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:afstemmingsverordening_participatiewet_diemen#gemeente_code | input | encoded | input -> a fact the scenario states | the gemeente code is *a text* |  |
| rr:afstemmingsverordening_participatiewet_diemen#heeft_als_alleenstaande_ouder_geen_deeltijdarbeid_getracht | input | encoded | input -> a fact the scenario states | the rule heeft als alleenstaande ouder geen deeltijdarbeid getracht holds |  |
| rr:afstemmingsverordening_participatiewet_diemen#heeft_niet_meegewerkt_onderzoek_jongeren | input | encoded | input -> a fact the scenario states | the rule heeft niet meegewerkt onderzoek jongeren holds |  |
| rr:afstemmingsverordening_participatiewet_diemen#heeft_niet_meegewerkt_plan_van_aanpak | input | encoded | input -> a fact the scenario states | the rule heeft niet meegewerkt plan van aanpak holds |  |
| rr:afstemmingsverordening_participatiewet_diemen#heeft_niet_naar_vermogen_arbeid_getracht_te_verkrijgen | input | encoded | input -> a fact the scenario states | the rule heeft niet naar vermogen arbeid getracht te verkrijgen holds |  |
| rr:afstemmingsverordening_participatiewet_diemen#heeft_niet_tijdig_geregistreerd_uwv | input | encoded | input -> a fact the scenario states | the rule heeft niet tijdig geregistreerd uwv holds |  |
| rr:afstemmingsverordening_participatiewet_diemen#heeft_pensioengerechtigde_leeftijd_bereikt | input | encoded | input -> a fact the scenario states | the heeft pensioengerechtigde leeftijd bereikt is *a text* |  |
| rr:afstemmingsverordening_participatiewet_diemen#heeft_tegenprestatie_niet_verricht | input | encoded | input -> a fact the scenario states | the rule heeft tegenprestatie niet verricht holds |  |
| rr:afstemmingsverordening_participatiewet_diemen#is_alleenstaande | input | encoded | input -> a fact the scenario states | the case is alleenstaande |  |
| rr:afstemmingsverordening_participatiewet_diemen#is_gehuwd | input | encoded | input -> a fact the scenario states | the case is gehuwd |  |
| rr:afstemmingsverordening_participatiewet_diemen#is_in_medebewoners | input | encoded | input -> a fact the scenario states | *a medebewoners_item* is in medebewoners |  |
| rr:afstemmingsverordening_participatiewet_diemen#leeftijd | input | encoded | input -> a fact the scenario states | the leeftijd is *a number* |  |
| rr:afstemmingsverordening_participatiewet_diemen#leeftijd_echtgenoot | input | encoded | input -> a fact the scenario states | the leeftijd echtgenoot is *a number* |  |
| rr:afstemmingsverordening_participatiewet_diemen#verlaging_percentage_lid_5 | input | encoded | input -> a fact the scenario states | the verlaging percentage lid 5 is *a number* |  |
| rr:afstemmingsverordening_participatiewet_diemen#afstemmingsverordening_participatiewet_diemen_duur_maanden | derived | encoded | derived value -> a rule, the formula's names as conditions | the afstemmingsverordening participatiewet diemen duur maanden is *a number* |  |
| rr:afstemmingsverordening_participatiewet_diemen#percentage_categorie_1 | derived | encoded | derived value -> a rule, the formula's names as conditions | the percentage categorie 1 is *a number* |  |
| rr:afstemmingsverordening_participatiewet_diemen#percentage_categorie_2 | derived | encoded | derived value -> a rule, the formula's names as conditions | the percentage categorie 2 is *a number* |  |
| rr:afstemmingsverordening_participatiewet_diemen#gedragscategorie | derived | encoded | derived value -> a rule, the formula's names as conditions | the gedragscategorie is *a number* |  |
| rr:afstemmingsverordening_participatiewet_diemen#afstemmingsverordening_participatiewet_diemen_verlaging_percentage | derived | encoded | derived value -> a rule, the formula's names as conditions | the afstemmingsverordening participatiewet diemen verlaging percentage is *a number* |  |
| rr:afstemmingsverordening_participatiewet_diemen#afstemmingsverordening_participatiewet_diemen_duur_maanden | derived | encoded | derived value -> a rule, the formula's names as conditions | the afstemmingsverordening participatiewet diemen duur maanden is *a number* |  |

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
