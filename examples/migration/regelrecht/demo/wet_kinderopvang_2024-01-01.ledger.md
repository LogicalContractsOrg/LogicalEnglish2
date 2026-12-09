# Migration ledger: rr_wet_kinderopvang

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_kinderopvang.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 68 |
| approximated | 3 |
| residue | 1 |
| **total** | 72 |

Fidelity: **0 of 0** source test expectation(s) reproduced (0%).

**11 further expectation(s) are pending** (it reads residue (gewerkte_uren of the twin wet_structuur_uitvoeringsorganisatie_werk_en_inkomen_2024-01-01), which the translation does not write; waits for residue r1): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_kinderopvang#aanvraag_soort_opvang | input | encoded | input -> a fact the scenario states | rs_aanvraag_soort_opvang |  |
| rr:wet_kinderopvang#adres | input | encoded | input -> a fact the scenario states | rs_adres |  |
| rr:wet_kinderopvang#adres_huisnummer | input | encoded | input -> a fact the scenario states | rs_adres_huisnummer |  |
| rr:wet_kinderopvang#adres_postcode | input | encoded | input -> a fact the scenario states | rs_adres_postcode |  |
| rr:wet_kinderopvang#adres_straat | input | encoded | input -> a fact the scenario states | rs_adres_straat |  |
| rr:wet_kinderopvang#adres_type | input | encoded | input -> a fact the scenario states | rs_adres_type |  |
| rr:wet_kinderopvang#adres_woonplaats | input | encoded | input -> a fact the scenario states | rs_adres_woonplaats |  |
| rr:wet_kinderopvang#algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd | input | encoded | input -> a fact the scenario states | rs_algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd |  |
| rr:wet_kinderopvang#beleggingen | input | encoded | input -> a fact the scenario states | rs_beleggingen |  |
| rr:wet_kinderopvang#binnen_aanloopperiode | input | encoded | input -> a fact the scenario states | rs_binnen_aanloopperiode |  |
| rr:wet_kinderopvang#bsn | input | encoded | input -> a fact the scenario states | rs_bsn |  |
| rr:wet_kinderopvang#buitenlands_inkomen | input | encoded | input -> a fact the scenario states | rs_buitenlands_inkomen |  |
| rr:wet_kinderopvang#eigen_woning | input | encoded | input -> a fact the scenario states | rs_eigen_woning |  |
| rr:wet_kinderopvang#geboortedatum | input | encoded | input -> a fact the scenario states | rs_geboortedatum |  |
| rr:wet_kinderopvang#gewerkte_uren | input | encoded | input -> a fact the scenario states | rs_gewerkte_uren |  |
| rr:wet_kinderopvang#heeft_kinderen_onder_12 | input | encoded | input -> a fact the scenario states | rs_heeft_kinderen_onder_12 |  |
| rr:wet_kinderopvang#is_geregistreerd | input | encoded | input -> a fact the scenario states | rs_is_geregistreerd |  |
| rr:wet_kinderopvang#is_in_dienstverbandperiodes | input | encoded | input -> a fact the scenario states | rs_is_in_dienstverbandperiodes |  |
| rr:wet_kinderopvang#is_in_kinderen_gegevens | input | encoded | input -> a fact the scenario states | rs_is_in_kinderen_gegevens |  |
| rr:wet_kinderopvang#is_in_medebewoners | input | encoded | input -> a fact the scenario states | rs_is_in_medebewoners |  |
| rr:wet_kinderopvang#kinderen_gegevens_geboortedatum | input | encoded | input -> a fact the scenario states | rs_kinderen_gegevens_geboortedatum |  |
| rr:wet_kinderopvang#land_verblijf | input | encoded | input -> a fact the scenario states | rs_land_verblijf |  |
| rr:wet_kinderopvang#levensverwachting_65 | input | encoded | input -> a fact the scenario states | rs_levensverwachting_65 |  |
| rr:wet_kinderopvang#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | rs_loon_uit_dienstbetrekking |  |
| rr:wet_kinderopvang#nationaliteit | input | encoded | input -> a fact the scenario states | rs_nationaliteit |  |
| rr:wet_kinderopvang#onroerend_goed | input | encoded | input -> a fact the scenario states | rs_onroerend_goed |  |
| rr:wet_kinderopvang#partner_beleggingen | input | encoded | input -> a fact the scenario states | rs_partner_beleggingen |  |
| rr:wet_kinderopvang#partner_bsn | input | encoded | input -> a fact the scenario states | rs_partner_bsn |  |
| rr:wet_kinderopvang#partner_buitenlands_inkomen | input | encoded | input -> a fact the scenario states | rs_partner_buitenlands_inkomen |  |
| rr:wet_kinderopvang#partner_eigen_woning | input | encoded | input -> a fact the scenario states | rs_partner_eigen_woning |  |
| rr:wet_kinderopvang#partner_geboortedatum | input | encoded | input -> a fact the scenario states | rs_partner_geboortedatum |  |
| rr:wet_kinderopvang#partner_gewerkte_uren | input | encoded | input -> a fact the scenario states | rs_partner_gewerkte_uren |  |
| rr:wet_kinderopvang#partner_inkomen | input | encoded | input -> a fact the scenario states | rs_partner_inkomen |  |
| rr:wet_kinderopvang#partner_loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | rs_partner_loon_uit_dienstbetrekking |  |
| rr:wet_kinderopvang#partner_onroerend_goed | input | encoded | input -> a fact the scenario states | rs_partner_onroerend_goed |  |
| rr:wet_kinderopvang#partner_reguliere_voordelen | input | encoded | input -> a fact the scenario states | rs_partner_reguliere_voordelen |  |
| rr:wet_kinderopvang#partner_resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | rs_partner_resultaat_overige_werkzaamheden |  |
| rr:wet_kinderopvang#partner_schulden | input | encoded | input -> a fact the scenario states | rs_partner_schulden |  |
| rr:wet_kinderopvang#partner_spaargeld | input | encoded | input -> a fact the scenario states | rs_partner_spaargeld |  |
| rr:wet_kinderopvang#partner_uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | rs_partner_uitkeringen_en_pensioenen |  |
| rr:wet_kinderopvang#partner_vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | rs_partner_vervreemdingsvoordelen |  |
| rr:wet_kinderopvang#partner_winst_uit_onderneming | input | encoded | input -> a fact the scenario states | rs_partner_winst_uit_onderneming |  |
| rr:wet_kinderopvang#partnerschap_type | input | encoded | input -> a fact the scenario states | rs_partnerschap_type |  |
| rr:wet_kinderopvang#persoonsgebonden_aftrek | input | encoded | input -> a fact the scenario states | rs_persoonsgebonden_aftrek |  |
| rr:wet_kinderopvang#reguliere_voordelen | input | encoded | input -> a fact the scenario states | rs_reguliere_voordelen |  |
| rr:wet_kinderopvang#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | rs_resultaat_overige_werkzaamheden |  |
| rr:wet_kinderopvang#schulden | input | encoded | input -> a fact the scenario states | rs_schulden |  |
| rr:wet_kinderopvang#spaargeld | input | encoded | input -> a fact the scenario states | rs_spaargeld |  |
| rr:wet_kinderopvang#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | rs_uitkeringen_en_pensioenen |  |
| rr:wet_kinderopvang#vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | rs_vervreemdingsvoordelen |  |
| rr:wet_kinderopvang#verwachte_partner_uren | input | encoded | input -> a fact the scenario states | rs_verwachte_partner_uren |  |
| rr:wet_kinderopvang#verwachting_65 | input | encoded | input -> a fact the scenario states | rs_verwachting_65 |  |
| rr:wet_kinderopvang#wet_brp_heeft_partner | input | encoded | input -> a fact the scenario states | rs_wet_brp_heeft_partner |  |
| rr:wet_kinderopvang#wet_brp_leeftijd | input | encoded | input -> a fact the scenario states | rs_wet_brp_leeftijd |  |
| rr:wet_kinderopvang#wet_inkomstenbelasting_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | rs_wet_inkomstenbelasting_inkomen_in_eurocent |  |
| rr:wet_kinderopvang#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | rs_winst_uit_onderneming |  |
| rr:wet_kinderopvang#inkomensdrempel_1 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_inkomensdrempel_1 |  |
| rr:wet_kinderopvang#inkomensdrempel_2 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_inkomensdrempel_2 |  |
| rr:wet_kinderopvang#max_hours_per_year | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_max_hours_per_year |  |
| rr:wet_kinderopvang#max_uurtarief_bso | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_max_uurtarief_bso |  |
| rr:wet_kinderopvang#max_uurtarief_dagopvang | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_max_uurtarief_dagopvang |  |
| rr:wet_kinderopvang#min_hours_partner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_min_hours_partner |  |
| rr:wet_kinderopvang#min_hours_per_week | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_min_hours_per_week |  |
| rr:wet_kinderopvang#percentage_1 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_percentage_1 |  |
| rr:wet_kinderopvang#percentage_2 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_percentage_2 |  |
| rr:wet_kinderopvang#percentage_3 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_percentage_3 |  |
| rr:wet_kinderopvang#wet_kinderopvang_voldoet_aan_voorwaarden | derived | approximated | derived judgment -> a rule concluding a sentence | rs_wet_kinderopvang_voldoet_aan_voorwaarden | it reads residue (gewerkte_uren of the twin wet_structuur_uitvoeringsorganisatie_werk_en_inkomen_2024-01-01), which the translation does not write |
| rr:wet_kinderopvang#wet_kinderopvang_is_gerechtigd | derived | approximated | derived judgment -> a rule concluding a sentence | rs_wet_kinderopvang_is_gerechtigd | it reads residue (gewerkte_uren of the twin wet_structuur_uitvoeringsorganisatie_werk_en_inkomen_2024-01-01), which the translation does not write |
| rr:wet_kinderopvang#jaarbedrag_in_eurocent | derived | residue | residue block r1 with the rule's YAML | rs_jaarbedrag_in_eurocent |  |
| rr:wet_kinderopvang#referentiedatum | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_referentiedatum |  |
| rr:wet_kinderopvang#is_in_aangegeven_uren | input | encoded | input -> a fact the scenario states | rs_is_in_aangegeven_uren |  |
| article 1.5: iteratie over variabel aantal kinderen voor toeslagberekening | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | FOREACH niet beschikbaar in v0.5.1 schema; het aantal aangegeven kinderopvanguren per kind is dynamisch en kan niet vooraf worden uitgerold |

## Residue

- **rr:wet_kinderopvang#jaarbedrag_in_eurocent** (derived) — residue block r1 with the rule's YAML; in the program: rs_jaarbedrag_in_eurocent. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|


## Coverage of the law's feature files

The law's feature files state 11 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 11 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 11 |
