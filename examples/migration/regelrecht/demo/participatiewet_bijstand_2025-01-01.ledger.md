# Migration ledger: rr_participatiewet_bijstand

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/participatiewet/bijstand.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 106 |
| approximated | 2 |
| residue | 0 |
| **total** | 108 |

Fidelity: **3 of 3** source test expectation(s) reproduced (100%).

**2 further expectation(s) are pending** (it reads residue (woonsituatie of the twin wet_brp_2020-01-01), which the translation does not write): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:participatiewet/bijstand#aantal_studerend_gezin | input | encoded | input -> a fact the scenario states | the aantal studerend gezin is *a number* |  |
| rr:participatiewet/bijstand#adres | input | encoded | input -> a fact the scenario states | the adres is *a text* |  |
| rr:participatiewet/bijstand#adres_huisnummer | input | encoded | input -> a fact the scenario states | the adres huisnummer is *a text* |  |
| rr:participatiewet/bijstand#adres_postcode | input | encoded | input -> a fact the scenario states | the adres postcode is *a text* |  |
| rr:participatiewet/bijstand#adres_straat | input | encoded | input -> a fact the scenario states | the adres straat is *a text* |  |
| rr:participatiewet/bijstand#adres_type | input | encoded | input -> a fact the scenario states | the adres type is *a text* |  |
| rr:participatiewet/bijstand#adres_woonplaats | input | encoded | input -> a fact the scenario states | the adres woonplaats is *a text* |  |
| rr:participatiewet/bijstand#algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd | input | encoded | input -> a fact the scenario states | the algemene ouderdomswet leeftijdsbepaling pensioenleeftijd is *a number* |  |
| rr:participatiewet/bijstand#bedrijfsinkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the bedrijfsinkomen in eurocent is *a number* |  |
| rr:participatiewet/bijstand#beleggingen | input | encoded | input -> a fact the scenario states | the beleggingen is *a number* |  |
| rr:participatiewet/bijstand#bezittingen_in_eurocent | input | encoded | input -> a fact the scenario states | the bezittingen in eurocent is *a number* |  |
| rr:participatiewet/bijstand#bsn | input | encoded | input -> a fact the scenario states | the bsn is *a text* |  |
| rr:participatiewet/bijstand#buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the buitenlands inkomen is *a number* |  |
| rr:participatiewet/bijstand#buitenlands_inkomen_for_partner_bsn | input | encoded | input -> a fact the scenario states | the buitenlands inkomen for partner bsn is *a number* |  |
| rr:participatiewet/bijstand#eigen_woning | input | encoded | input -> a fact the scenario states | the eigen woning is *a number* |  |
| rr:participatiewet/bijstand#eu_inschrijving_type | input | encoded | input -> a fact the scenario states | the eu inschrijving type is *a text* |  |
| rr:participatiewet/bijstand#geboortedatum | input | encoded | input -> a fact the scenario states | the geboortedatum is *a date* |  |
| rr:participatiewet/bijstand#heeft_kinderen_onder_12 | input | encoded | input -> a fact the scenario states | the rule heeft kinderen onder 12 holds |  |
| rr:participatiewet/bijstand#heeft_nederlandse_nationaliteit | input | encoded | input -> a fact the scenario states | the rule heeft nederlandse nationaliteit holds |  |
| rr:participatiewet/bijstand#huishoudgrootte | input | encoded | input -> a fact the scenario states | the huishoudgrootte is *a number* |  |
| rr:participatiewet/bijstand#inrichting_type | input | encoded | input -> a fact the scenario states | the inrichting type is *a text* |  |
| rr:participatiewet/bijstand#is_gedetineerd | input | encoded | input -> a fact the scenario states | the case is gedetineerd |  |
| rr:participatiewet/bijstand#is_in_kinderen_gegevens | input | encoded | input -> a fact the scenario states | *a kinderen_gegevens_item* is in kinderen gegevens |  |
| rr:participatiewet/bijstand#is_in_medebewoners | input | encoded | input -> a fact the scenario states | *a medebewoners_item* is in medebewoners |  |
| rr:participatiewet/bijstand#is_student | input | encoded | input -> a fact the scenario states | the case is student |  |
| rr:participatiewet/bijstand#kinderen_gegevens_geboortedatum | input | encoded | input -> a fact the scenario states | the kinderen gegevens geboortedatum of *a kinderen_gegevens_item* is *a date* |  |
| rr:participatiewet/bijstand#land_verblijf | input | encoded | input -> a fact the scenario states | the land verblijf is *a text* |  |
| rr:participatiewet/bijstand#levensverwachting_65 | input | encoded | input -> a fact the scenario states | the levensverwachting 65 is *a number* |  |
| rr:participatiewet/bijstand#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the loon uit dienstbetrekking is *a number* |  |
| rr:participatiewet/bijstand#maandelijks_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the maandelijks inkomen in eurocent is *a number* |  |
| rr:participatiewet/bijstand#nationaliteit | input | encoded | input -> a fact the scenario states | the nationaliteit is *a text* |  |
| rr:participatiewet/bijstand#onderwijstype | input | encoded | input -> a fact the scenario states | the onderwijstype is *a text* |  |
| rr:participatiewet/bijstand#onroerend_goed | input | encoded | input -> a fact the scenario states | the onroerend goed is *a number* |  |
| rr:participatiewet/bijstand#ontvangt_studiefinanciering | input | approximated | input -> a fact the scenario states | the rule ontvangt studiefinanciering holds | it reads residue (woonsituatie of the twin wet_brp_2020-01-01), which the translation does not write |
| rr:participatiewet/bijstand#partner_aantal_studerend_gezin | input | encoded | input -> a fact the scenario states | the partner aantal studerend gezin is *a number* |  |
| rr:participatiewet/bijstand#partner_beleggingen | input | encoded | input -> a fact the scenario states | the partner beleggingen is *a number* |  |
| rr:participatiewet/bijstand#partner_bsn | input | encoded | input -> a fact the scenario states | the partner bsn is *a text* |  |
| rr:participatiewet/bijstand#partner_buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the partner buitenlands inkomen is *a number* |  |
| rr:participatiewet/bijstand#partner_eigen_woning | input | encoded | input -> a fact the scenario states | the partner eigen woning is *a number* |  |
| rr:participatiewet/bijstand#partner_geboortedatum | input | encoded | input -> a fact the scenario states | the partner geboortedatum is *a date* |  |
| rr:participatiewet/bijstand#partner_loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the partner loon uit dienstbetrekking is *a number* |  |
| rr:participatiewet/bijstand#partner_onderwijstype | input | encoded | input -> a fact the scenario states | the partner onderwijstype is *a text* |  |
| rr:participatiewet/bijstand#partner_onroerend_goed | input | encoded | input -> a fact the scenario states | the partner onroerend goed is *a number* |  |
| rr:participatiewet/bijstand#partner_reguliere_voordelen | input | encoded | input -> a fact the scenario states | the partner reguliere voordelen is *a number* |  |
| rr:participatiewet/bijstand#partner_resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the partner resultaat overige werkzaamheden is *a number* |  |
| rr:participatiewet/bijstand#partner_schulden | input | encoded | input -> a fact the scenario states | the partner schulden is *a number* |  |
| rr:participatiewet/bijstand#partner_spaargeld | input | encoded | input -> a fact the scenario states | the partner spaargeld is *a number* |  |
| rr:participatiewet/bijstand#partner_uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the partner uitkeringen en pensioenen is *a number* |  |
| rr:participatiewet/bijstand#partner_vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the partner vervreemdingsvoordelen is *a number* |  |
| rr:participatiewet/bijstand#partner_winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the partner winst uit onderneming is *a number* |  |
| rr:participatiewet/bijstand#partnerschap_type | input | encoded | input -> a fact the scenario states | the partnerschap type is *a text* |  |
| rr:participatiewet/bijstand#persoonsgebonden_aftrek | input | encoded | input -> a fact the scenario states | the persoonsgebonden aftrek is *a number* |  |
| rr:participatiewet/bijstand#reguliere_voordelen | input | encoded | input -> a fact the scenario states | the reguliere voordelen is *a number* |  |
| rr:participatiewet/bijstand#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the resultaat overige werkzaamheden is *a number* |  |
| rr:participatiewet/bijstand#schulden | input | encoded | input -> a fact the scenario states | the schulden is *a number* |  |
| rr:participatiewet/bijstand#spaargeld | input | encoded | input -> a fact the scenario states | the spaargeld is *a number* |  |
| rr:participatiewet/bijstand#status | input | encoded | input -> a fact the scenario states | the status is *a text* |  |
| rr:participatiewet/bijstand#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the uitkeringen en pensioenen is *a number* |  |
| rr:participatiewet/bijstand#verblijfsadres | input | encoded | input -> a fact the scenario states | the verblijfsadres is *a text* |  |
| rr:participatiewet/bijstand#verblijfsvergunning_type | input | encoded | input -> a fact the scenario states | the verblijfsvergunning type is *a text* |  |
| rr:participatiewet/bijstand#vergunning_gegevens_einddatum | input | encoded | input -> a fact the scenario states | the vergunning gegevens einddatum is *a text* |  |
| rr:participatiewet/bijstand#vergunning_gegevens_ingangsdatum | input | encoded | input -> a fact the scenario states | the vergunning gegevens ingangsdatum is *a text* |  |
| rr:participatiewet/bijstand#vergunning_gegevens_status | input | encoded | input -> a fact the scenario states | the vergunning gegevens status is *a text* |  |
| rr:participatiewet/bijstand#vergunning_gegevens_type | input | encoded | input -> a fact the scenario states | the vergunning gegevens type is *a text* |  |
| rr:participatiewet/bijstand#vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the vervreemdingsvoordelen is *a number* |  |
| rr:participatiewet/bijstand#verwachting_65 | input | encoded | input -> a fact the scenario states | the verwachting 65 is *a number* |  |
| rr:participatiewet/bijstand#wet_brp_heeft_partner | input | encoded | input -> a fact the scenario states | the rule wet brp heeft partner holds |  |
| rr:participatiewet/bijstand#wet_brp_leeftijd | input | encoded | input -> a fact the scenario states | the wet brp leeftijd is *a number* |  |
| rr:participatiewet/bijstand#wet_inkomstenbelasting_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting inkomen in eurocent is *a number* |  |
| rr:participatiewet/bijstand#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the winst uit onderneming is *a number* |  |
| rr:participatiewet/bijstand#woonsituatie | input | encoded | input -> a fact the scenario states | the woonsituatie is *a text* |  |
| rr:participatiewet/bijstand#basisbedrag_alleenstaand_21_plus | derived | encoded | derived value -> a rule, the formula's names as conditions | the basisbedrag alleenstaand 21 plus is *a number* |  |
| rr:participatiewet/bijstand#basisbedrag_partners_21_plus | derived | encoded | derived value -> a rule, the formula's names as conditions | the basisbedrag partners 21 plus is *a number* |  |
| rr:participatiewet/bijstand#kostendelersnorm_factor_1 | derived | encoded | derived value -> a rule, the formula's names as conditions | the kostendelersnorm factor 1 is *a number* |  |
| rr:participatiewet/bijstand#kostendelersnorm_factor_2 | derived | encoded | derived value -> a rule, the formula's names as conditions | the kostendelersnorm factor 2 is *a number* |  |
| rr:participatiewet/bijstand#kostendelersnorm_factor_3 | derived | encoded | derived value -> a rule, the formula's names as conditions | the kostendelersnorm factor 3 is *a number* |  |
| rr:participatiewet/bijstand#kostendelersnorm_factor_4 | derived | encoded | derived value -> a rule, the formula's names as conditions | the kostendelersnorm factor 4 is *a number* |  |
| rr:participatiewet/bijstand#participatiewet_bijstand_minimum_leeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions | the participatiewet bijstand minimum leeftijd is *a number* |  |
| rr:participatiewet/bijstand#participatiewet_bijstand_vermogensgrens_alleenstaand | derived | encoded | derived value -> a rule, the formula's names as conditions | the participatiewet bijstand vermogensgrens alleenstaand is *a number* |  |
| rr:participatiewet/bijstand#participatiewet_bijstand_vermogensgrens_partner | derived | encoded | derived value -> a rule, the formula's names as conditions | the participatiewet bijstand vermogensgrens partner is *a number* |  |
| rr:participatiewet/bijstand#participatiewet_bijstand_voldoet_aan_voorwaarden | derived | approximated | derived judgment -> a rule concluding a sentence | the rule participatiewet bijstand voldoet aan voorwaarden holds | it reads residue (woonsituatie of the twin wet_brp_2020-01-01), which the translation does not write |
| rr:participatiewet/bijstand#participatiewet_bijstand_is_gerechtigd | derived | encoded | derived judgment -> a rule concluding a sentence | the rule participatiewet bijstand is gerechtigd holds |  |
| rr:participatiewet/bijstand#participatiewet_bijstand_basisbedrag_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the participatiewet bijstand basisbedrag in eurocent is *a number* |  |
| rr:participatiewet/bijstand#kostendelersnorm | derived | encoded | derived value -> a rule, the formula's names as conditions | the kostendelersnorm is *a number* |  |
| rr:participatiewet/bijstand#aanvullend_gelijkgestelde_verblijfsvergunning | derived | encoded | derived value -> a rule, the formula's names as conditions | the aanvullend gelijkgestelde verblijfsvergunning is *a number* |  |
| rr:participatiewet/bijstand#referentiedatum | derived | encoded | derived value -> a rule, the formula's names as conditions | the referentiedatum is *a date* |  |
| rr:participatiewet/bijstand#partnerschap_type_for_partner_bsn | input | encoded | input -> a fact the scenario states | the partnerschap type for partner bsn is *a text* |  |
| rr:participatiewet/bijstand#spaargeld_for_partner_bsn | input | encoded | input -> a fact the scenario states | the spaargeld for partner bsn is *a number* |  |
| rr:participatiewet/bijstand#schulden_for_partner_bsn | input | encoded | input -> a fact the scenario states | the schulden for partner bsn is *a number* |  |
| rr:participatiewet/bijstand#onroerend_goed_for_partner_bsn | input | encoded | input -> a fact the scenario states | the onroerend goed for partner bsn is *a number* |  |
| rr:participatiewet/bijstand#beleggingen_for_partner_bsn | input | encoded | input -> a fact the scenario states | the beleggingen for partner bsn is *a number* |  |
| rr:participatiewet/bijstand#vervreemdingsvoordelen_for_partner_bsn | input | encoded | input -> a fact the scenario states | the vervreemdingsvoordelen for partner bsn is *a number* |  |
| rr:participatiewet/bijstand#reguliere_voordelen_for_partner_bsn | input | encoded | input -> a fact the scenario states | the reguliere voordelen for partner bsn is *a number* |  |
| rr:participatiewet/bijstand#winst_uit_onderneming_for_partner_bsn | input | encoded | input -> a fact the scenario states | the winst uit onderneming for partner bsn is *a number* |  |
| rr:participatiewet/bijstand#uitkeringen_en_pensioenen_for_partner_bsn | input | encoded | input -> a fact the scenario states | the uitkeringen en pensioenen for partner bsn is *a number* |  |
| rr:participatiewet/bijstand#resultaat_overige_werkzaamheden_for_partner_bsn | input | encoded | input -> a fact the scenario states | the resultaat overige werkzaamheden for partner bsn is *a number* |  |
| rr:participatiewet/bijstand#loon_uit_dienstbetrekking_for_partner_bsn | input | encoded | input -> a fact the scenario states | the loon uit dienstbetrekking for partner bsn is *a number* |  |
| rr:participatiewet/bijstand#eigen_woning_for_partner_bsn | input | encoded | input -> a fact the scenario states | the eigen woning for partner bsn is *a number* |  |
| rr:participatiewet/bijstand#box3_bezittingen_for_partner_bsn | derived | encoded | derived value -> a rule, the formula's names as conditions | the box3 bezittingen for partner bsn is *a number* |  |
| rr:participatiewet/bijstand#wet_brp_heeft_partner_for_partner_bsn | derived | encoded | derived judgment -> a rule concluding a sentence | the rule wet brp heeft partner for partner bsn holds |  |
| rr:participatiewet/bijstand#wet_inkomstenbelasting_box1_inkomen_in_eurocent_for_partner_bsn | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet inkomstenbelasting box1 inkomen in eurocent for partner bsn is *a number* |  |
| rr:participatiewet/bijstand#wet_inkomstenbelasting_box2_inkomen_in_eurocent_for_partner_bsn | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet inkomstenbelasting box2 inkomen in eurocent for partner bsn is *a number* |  |
| rr:participatiewet/bijstand#box3_inkomen_in_eurocent_for_partner_bsn | derived | encoded | derived value -> a rule, the formula's names as conditions | the box3 inkomen in eurocent for partner bsn is *a number* |  |
| rr:participatiewet/bijstand#maandelijks_inkomen_in_eurocent_for_partner_bsn | derived | encoded | derived value -> a rule, the formula's names as conditions | the maandelijks inkomen in eurocent for partner bsn is *a number* |  |
| rr:participatiewet/bijstand#bezittingen_in_eurocent_for_partner_bsn | derived | encoded | derived value -> a rule, the formula's names as conditions | the bezittingen in eurocent for partner bsn is *a number* |  |
| input box3_heffingsvrije_voet_partners | input | encoded | a name no rule defines -> a fact the scenario states | the box3 heffingsvrije voet partners is *a value* |  |
| input box3_heffingsvrije_voet_alleenstaand | input | encoded | a name no rule defines -> a fact the scenario states | the box3 heffingsvrije voet alleenstaand is *a value* |  |
| input box3_forfaitair_rendement | input | encoded | a name no rule defines -> a fact the scenario states | the box3 forfaitair rendement is *a value* |  |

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
