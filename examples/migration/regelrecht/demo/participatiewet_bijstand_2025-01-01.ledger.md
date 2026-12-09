# Migration ledger: rr_participatiewet_bijstand

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/participatiewet/bijstand.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 88 |
| approximated | 2 |
| residue | 0 |
| **total** | 90 |

Fidelity: **3 of 3** source test expectation(s) reproduced (100%).

**2 further expectation(s) are pending** (it reads residue (woonsituatie of the twin wet_brp_2020-01-01), which the translation does not write): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:participatiewet/bijstand#aantal_studerend_gezin | input | encoded | input -> a fact the scenario states | rs_aantal_studerend_gezin |  |
| rr:participatiewet/bijstand#adres | input | encoded | input -> a fact the scenario states | rs_adres |  |
| rr:participatiewet/bijstand#adres_huisnummer | input | encoded | input -> a fact the scenario states | rs_adres_huisnummer |  |
| rr:participatiewet/bijstand#adres_postcode | input | encoded | input -> a fact the scenario states | rs_adres_postcode |  |
| rr:participatiewet/bijstand#adres_straat | input | encoded | input -> a fact the scenario states | rs_adres_straat |  |
| rr:participatiewet/bijstand#adres_type | input | encoded | input -> a fact the scenario states | rs_adres_type |  |
| rr:participatiewet/bijstand#adres_woonplaats | input | encoded | input -> a fact the scenario states | rs_adres_woonplaats |  |
| rr:participatiewet/bijstand#algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd | input | encoded | input -> a fact the scenario states | rs_algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd |  |
| rr:participatiewet/bijstand#bedrijfsinkomen_in_eurocent | input | encoded | input -> a fact the scenario states | rs_bedrijfsinkomen_in_eurocent |  |
| rr:participatiewet/bijstand#beleggingen | input | encoded | input -> a fact the scenario states | rs_beleggingen |  |
| rr:participatiewet/bijstand#bezittingen_in_eurocent | input | encoded | input -> a fact the scenario states | rs_bezittingen_in_eurocent |  |
| rr:participatiewet/bijstand#bsn | input | encoded | input -> a fact the scenario states | rs_bsn |  |
| rr:participatiewet/bijstand#buitenlands_inkomen | input | encoded | input -> a fact the scenario states | rs_buitenlands_inkomen |  |
| rr:participatiewet/bijstand#eigen_woning | input | encoded | input -> a fact the scenario states | rs_eigen_woning |  |
| rr:participatiewet/bijstand#eu_inschrijving_type | input | encoded | input -> a fact the scenario states | rs_eu_inschrijving_type |  |
| rr:participatiewet/bijstand#geboortedatum | input | encoded | input -> a fact the scenario states | rs_geboortedatum |  |
| rr:participatiewet/bijstand#heeft_kinderen_onder_12 | input | encoded | input -> a fact the scenario states | rs_heeft_kinderen_onder_12 |  |
| rr:participatiewet/bijstand#heeft_nederlandse_nationaliteit | input | encoded | input -> a fact the scenario states | rs_heeft_nederlandse_nationaliteit |  |
| rr:participatiewet/bijstand#huishoudgrootte | input | encoded | input -> a fact the scenario states | rs_huishoudgrootte |  |
| rr:participatiewet/bijstand#inrichting_type | input | encoded | input -> a fact the scenario states | rs_inrichting_type |  |
| rr:participatiewet/bijstand#is_gedetineerd | input | encoded | input -> a fact the scenario states | rs_is_gedetineerd |  |
| rr:participatiewet/bijstand#is_in_kinderen_gegevens | input | encoded | input -> a fact the scenario states | rs_is_in_kinderen_gegevens |  |
| rr:participatiewet/bijstand#is_in_medebewoners | input | encoded | input -> a fact the scenario states | rs_is_in_medebewoners |  |
| rr:participatiewet/bijstand#is_student | input | encoded | input -> a fact the scenario states | rs_is_student |  |
| rr:participatiewet/bijstand#kinderen_gegevens_geboortedatum | input | encoded | input -> a fact the scenario states | rs_kinderen_gegevens_geboortedatum |  |
| rr:participatiewet/bijstand#land_verblijf | input | encoded | input -> a fact the scenario states | rs_land_verblijf |  |
| rr:participatiewet/bijstand#levensverwachting_65 | input | encoded | input -> a fact the scenario states | rs_levensverwachting_65 |  |
| rr:participatiewet/bijstand#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | rs_loon_uit_dienstbetrekking |  |
| rr:participatiewet/bijstand#maandelijks_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | rs_maandelijks_inkomen_in_eurocent |  |
| rr:participatiewet/bijstand#nationaliteit | input | encoded | input -> a fact the scenario states | rs_nationaliteit |  |
| rr:participatiewet/bijstand#onderwijstype | input | encoded | input -> a fact the scenario states | rs_onderwijstype |  |
| rr:participatiewet/bijstand#onroerend_goed | input | encoded | input -> a fact the scenario states | rs_onroerend_goed |  |
| rr:participatiewet/bijstand#ontvangt_studiefinanciering | input | approximated | input -> a fact the scenario states | rs_ontvangt_studiefinanciering | it reads residue (woonsituatie of the twin wet_brp_2020-01-01), which the translation does not write |
| rr:participatiewet/bijstand#partner_aantal_studerend_gezin | input | encoded | input -> a fact the scenario states | rs_partner_aantal_studerend_gezin |  |
| rr:participatiewet/bijstand#partner_beleggingen | input | encoded | input -> a fact the scenario states | rs_partner_beleggingen |  |
| rr:participatiewet/bijstand#partner_bezittingen | input | encoded | input -> a fact the scenario states | rs_partner_bezittingen |  |
| rr:participatiewet/bijstand#partner_bsn | input | encoded | input -> a fact the scenario states | rs_partner_bsn |  |
| rr:participatiewet/bijstand#partner_buitenlands_inkomen | input | encoded | input -> a fact the scenario states | rs_partner_buitenlands_inkomen |  |
| rr:participatiewet/bijstand#partner_eigen_woning | input | encoded | input -> a fact the scenario states | rs_partner_eigen_woning |  |
| rr:participatiewet/bijstand#partner_geboortedatum | input | encoded | input -> a fact the scenario states | rs_partner_geboortedatum |  |
| rr:participatiewet/bijstand#partner_inkomen | input | encoded | input -> a fact the scenario states | rs_partner_inkomen |  |
| rr:participatiewet/bijstand#partner_loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | rs_partner_loon_uit_dienstbetrekking |  |
| rr:participatiewet/bijstand#partner_onderwijstype | input | encoded | input -> a fact the scenario states | rs_partner_onderwijstype |  |
| rr:participatiewet/bijstand#partner_onroerend_goed | input | encoded | input -> a fact the scenario states | rs_partner_onroerend_goed |  |
| rr:participatiewet/bijstand#partner_ouder1_inkomen | input | encoded | input -> a fact the scenario states | rs_partner_ouder1_inkomen |  |
| rr:participatiewet/bijstand#partner_ouder2_inkomen | input | encoded | input -> a fact the scenario states | rs_partner_ouder2_inkomen |  |
| rr:participatiewet/bijstand#partner_reguliere_voordelen | input | encoded | input -> a fact the scenario states | rs_partner_reguliere_voordelen |  |
| rr:participatiewet/bijstand#partner_resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | rs_partner_resultaat_overige_werkzaamheden |  |
| rr:participatiewet/bijstand#partner_schulden | input | encoded | input -> a fact the scenario states | rs_partner_schulden |  |
| rr:participatiewet/bijstand#partner_spaargeld | input | encoded | input -> a fact the scenario states | rs_partner_spaargeld |  |
| rr:participatiewet/bijstand#partner_uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | rs_partner_uitkeringen_en_pensioenen |  |
| rr:participatiewet/bijstand#partner_vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | rs_partner_vervreemdingsvoordelen |  |
| rr:participatiewet/bijstand#partner_winst_uit_onderneming | input | encoded | input -> a fact the scenario states | rs_partner_winst_uit_onderneming |  |
| rr:participatiewet/bijstand#partner_woonsituatie | input | encoded | input -> a fact the scenario states | rs_partner_woonsituatie |  |
| rr:participatiewet/bijstand#partnerschap_type | input | encoded | input -> a fact the scenario states | rs_partnerschap_type |  |
| rr:participatiewet/bijstand#persoonsgebonden_aftrek | input | encoded | input -> a fact the scenario states | rs_persoonsgebonden_aftrek |  |
| rr:participatiewet/bijstand#reguliere_voordelen | input | encoded | input -> a fact the scenario states | rs_reguliere_voordelen |  |
| rr:participatiewet/bijstand#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | rs_resultaat_overige_werkzaamheden |  |
| rr:participatiewet/bijstand#schulden | input | encoded | input -> a fact the scenario states | rs_schulden |  |
| rr:participatiewet/bijstand#spaargeld | input | encoded | input -> a fact the scenario states | rs_spaargeld |  |
| rr:participatiewet/bijstand#status | input | encoded | input -> a fact the scenario states | rs_status |  |
| rr:participatiewet/bijstand#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | rs_uitkeringen_en_pensioenen |  |
| rr:participatiewet/bijstand#verblijfsadres | input | encoded | input -> a fact the scenario states | rs_verblijfsadres |  |
| rr:participatiewet/bijstand#verblijfsvergunning_type | input | encoded | input -> a fact the scenario states | rs_verblijfsvergunning_type |  |
| rr:participatiewet/bijstand#vergunning_gegevens_einddatum | input | encoded | input -> a fact the scenario states | rs_vergunning_gegevens_einddatum |  |
| rr:participatiewet/bijstand#vergunning_gegevens_ingangsdatum | input | encoded | input -> a fact the scenario states | rs_vergunning_gegevens_ingangsdatum |  |
| rr:participatiewet/bijstand#vergunning_gegevens_status | input | encoded | input -> a fact the scenario states | rs_vergunning_gegevens_status |  |
| rr:participatiewet/bijstand#vergunning_gegevens_type | input | encoded | input -> a fact the scenario states | rs_vergunning_gegevens_type |  |
| rr:participatiewet/bijstand#vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | rs_vervreemdingsvoordelen |  |
| rr:participatiewet/bijstand#verwachting_65 | input | encoded | input -> a fact the scenario states | rs_verwachting_65 |  |
| rr:participatiewet/bijstand#wet_brp_heeft_partner | input | encoded | input -> a fact the scenario states | rs_wet_brp_heeft_partner |  |
| rr:participatiewet/bijstand#wet_brp_leeftijd | input | encoded | input -> a fact the scenario states | rs_wet_brp_leeftijd |  |
| rr:participatiewet/bijstand#wet_inkomstenbelasting_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | rs_wet_inkomstenbelasting_inkomen_in_eurocent |  |
| rr:participatiewet/bijstand#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | rs_winst_uit_onderneming |  |
| rr:participatiewet/bijstand#woonsituatie | input | encoded | input -> a fact the scenario states | rs_woonsituatie |  |
| rr:participatiewet/bijstand#basisbedrag_alleenstaand_21_plus | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_basisbedrag_alleenstaand_21_plus |  |
| rr:participatiewet/bijstand#basisbedrag_partners_21_plus | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_basisbedrag_partners_21_plus |  |
| rr:participatiewet/bijstand#kostendelersnorm_factor_1 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_kostendelersnorm_factor_1 |  |
| rr:participatiewet/bijstand#kostendelersnorm_factor_2 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_kostendelersnorm_factor_2 |  |
| rr:participatiewet/bijstand#kostendelersnorm_factor_3 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_kostendelersnorm_factor_3 |  |
| rr:participatiewet/bijstand#kostendelersnorm_factor_4 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_kostendelersnorm_factor_4 |  |
| rr:participatiewet/bijstand#participatiewet_bijstand_minimum_leeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_participatiewet_bijstand_minimum_leeftijd |  |
| rr:participatiewet/bijstand#participatiewet_bijstand_vermogensgrens_alleenstaand | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_participatiewet_bijstand_vermogensgrens_alleenstaand |  |
| rr:participatiewet/bijstand#participatiewet_bijstand_vermogensgrens_partner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_participatiewet_bijstand_vermogensgrens_partner |  |
| rr:participatiewet/bijstand#participatiewet_bijstand_voldoet_aan_voorwaarden | derived | approximated | derived judgment -> a rule concluding a sentence | rs_participatiewet_bijstand_voldoet_aan_voorwaarden | it reads residue (woonsituatie of the twin wet_brp_2020-01-01), which the translation does not write |
| rr:participatiewet/bijstand#participatiewet_bijstand_is_gerechtigd | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_participatiewet_bijstand_is_gerechtigd |  |
| rr:participatiewet/bijstand#participatiewet_bijstand_basisbedrag_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_participatiewet_bijstand_basisbedrag_in_eurocent |  |
| rr:participatiewet/bijstand#kostendelersnorm | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_kostendelersnorm |  |
| rr:participatiewet/bijstand#aanvullend_gelijkgestelde_verblijfsvergunning | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_aanvullend_gelijkgestelde_verblijfsvergunning |  |
| rr:participatiewet/bijstand#referentiedatum | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_referentiedatum |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Alleenstaande_met_recht_op_bijstand_heeft_kostendelersnorm_1_0 | q_kostendelersnorm | pass |  |
| Huishouden_van_drie_kostendelende_personen_heeft_kostendelersnorm_0_43 | q_kostendelersnorm | pass |  |
| Huishouden_van_vijf_of_meer_kostendelende_personen_heeft_geen_bekende_kostendelersnorm | q_kostendelersnorm | pass |  |


## Coverage of the law's feature files

The law's feature files state 5 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 3 (3 pass, 0 fail) and keeps 2 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 4 |
| taken: is absent or is unknown (an expectation of no answer, when the twin computes the output) | 1 |
