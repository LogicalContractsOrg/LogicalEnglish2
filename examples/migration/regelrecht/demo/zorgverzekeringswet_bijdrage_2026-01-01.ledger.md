# Migration ledger: rr_zorgverzekeringswet_bijdrage

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/zorgverzekeringswet/bijdrage.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 58 |
| approximated | 1 |
| residue | 0 |
| **total** | 59 |

Fidelity: **16 of 16** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:zorgverzekeringswet/bijdrage#adres | input | encoded | input -> a fact the scenario states | the adres is *a text* |  |
| rr:zorgverzekeringswet/bijdrage#adres_huisnummer | input | encoded | input -> a fact the scenario states | the adres huisnummer is *a text* |  |
| rr:zorgverzekeringswet/bijdrage#adres_postcode | input | encoded | input -> a fact the scenario states | the adres postcode is *a text* |  |
| rr:zorgverzekeringswet/bijdrage#adres_straat | input | encoded | input -> a fact the scenario states | the adres straat is *a text* |  |
| rr:zorgverzekeringswet/bijdrage#adres_type | input | encoded | input -> a fact the scenario states | the adres type is *a text* |  |
| rr:zorgverzekeringswet/bijdrage#adres_woonplaats | input | encoded | input -> a fact the scenario states | the adres woonplaats is *a text* |  |
| rr:zorgverzekeringswet/bijdrage#algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd | input | encoded | input -> a fact the scenario states | the algemene ouderdomswet leeftijdsbepaling pensioenleeftijd is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#beleggingen | input | encoded | input -> a fact the scenario states | the beleggingen is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#bsn | input | encoded | input -> a fact the scenario states | the bsn is *a text* |  |
| rr:zorgverzekeringswet/bijdrage#buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the buitenlands inkomen is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#eigen_woning | input | encoded | input -> a fact the scenario states | the eigen woning is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#geboortedatum | input | encoded | input -> a fact the scenario states | the geboortedatum is *a date* |  |
| rr:zorgverzekeringswet/bijdrage#heeft_kinderen_onder_12 | input | encoded | input -> a fact the scenario states | the rule heeft kinderen onder 12 holds |  |
| rr:zorgverzekeringswet/bijdrage#is_in_kinderen_gegevens | input | encoded | input -> a fact the scenario states | *a kinderen_gegevens_item* is in kinderen gegevens |  |
| rr:zorgverzekeringswet/bijdrage#is_in_medebewoners | input | encoded | input -> a fact the scenario states | *a medebewoners_item* is in medebewoners |  |
| rr:zorgverzekeringswet/bijdrage#kinderen_gegevens_geboortedatum | input | encoded | input -> a fact the scenario states | the kinderen gegevens geboortedatum of *a kinderen_gegevens_item* is *a date* |  |
| rr:zorgverzekeringswet/bijdrage#land_verblijf | input | encoded | input -> a fact the scenario states | the land verblijf is *a text* |  |
| rr:zorgverzekeringswet/bijdrage#levensverwachting_65 | input | encoded | input -> a fact the scenario states | the levensverwachting 65 is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the loon uit dienstbetrekking is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#nationaliteit | input | encoded | input -> a fact the scenario states | the nationaliteit is *a text* |  |
| rr:zorgverzekeringswet/bijdrage#onroerend_goed | input | encoded | input -> a fact the scenario states | the onroerend goed is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#partner_beleggingen | input | encoded | input -> a fact the scenario states | the partner beleggingen is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#partner_bsn | input | encoded | input -> a fact the scenario states | the partner bsn is *a text* |  |
| rr:zorgverzekeringswet/bijdrage#partner_buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the partner buitenlands inkomen is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#partner_eigen_woning | input | encoded | input -> a fact the scenario states | the partner eigen woning is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#partner_geboortedatum | input | encoded | input -> a fact the scenario states | the partner geboortedatum is *a date* |  |
| rr:zorgverzekeringswet/bijdrage#partner_loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the partner loon uit dienstbetrekking is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#partner_onroerend_goed | input | encoded | input -> a fact the scenario states | the partner onroerend goed is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#partner_reguliere_voordelen | input | encoded | input -> a fact the scenario states | the partner reguliere voordelen is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#partner_resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the partner resultaat overige werkzaamheden is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#partner_schulden | input | encoded | input -> a fact the scenario states | the partner schulden is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#partner_spaargeld | input | encoded | input -> a fact the scenario states | the partner spaargeld is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#partner_uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the partner uitkeringen en pensioenen is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#partner_vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the partner vervreemdingsvoordelen is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#partner_winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the partner winst uit onderneming is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#partnerschap_type | input | encoded | input -> a fact the scenario states | the partnerschap type is *a text* |  |
| rr:zorgverzekeringswet/bijdrage#persoonsgebonden_aftrek | input | encoded | input -> a fact the scenario states | the persoonsgebonden aftrek is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#reguliere_voordelen | input | encoded | input -> a fact the scenario states | the reguliere voordelen is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the resultaat overige werkzaamheden is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#schulden | input | encoded | input -> a fact the scenario states | the schulden is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#spaargeld | input | encoded | input -> a fact the scenario states | the spaargeld is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the uitkeringen en pensioenen is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the vervreemdingsvoordelen is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#verwachting_65 | input | encoded | input -> a fact the scenario states | the verwachting 65 is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#wet_brp_heeft_partner | input | encoded | input -> a fact the scenario states | the rule wet brp heeft partner holds |  |
| rr:zorgverzekeringswet/bijdrage#wet_brp_leeftijd | input | encoded | input -> a fact the scenario states | the wet brp leeftijd is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#wet_inkomstenbelasting_box1_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting box1 inkomen in eurocent is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the winst uit onderneming is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#zorgverzekeringswet_bijdrage_maximum_bijdrage_inkomen | derived | encoded | derived value -> a rule, the formula's names as conditions | the zorgverzekeringswet bijdrage maximum bijdrage inkomen is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#percentage_hoog | derived | encoded | derived value -> a rule, the formula's names as conditions | the percentage hoog is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#percentage_laag | derived | encoded | derived value -> a rule, the formula's names as conditions | the percentage laag is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#zorgverzekeringswet_bijdrage_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence | the rule zorgverzekeringswet bijdrage voldoet aan voorwaarden holds |  |
| rr:zorgverzekeringswet/bijdrage#is_aow_gerechtigd | derived | encoded | derived judgment -> a rule concluding a sentence | the case is aow gerechtigd |  |
| rr:zorgverzekeringswet/bijdrage#bijdrage_type | derived | encoded | derived value -> a rule, the formula's names as conditions | the bijdrage type is *a text* |  |
| rr:zorgverzekeringswet/bijdrage#zorgverzekeringswet_bijdrage_bijdrage_inkomen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the zorgverzekeringswet bijdrage bijdrage inkomen in eurocent is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#bijdrage_inkomen_begrensd_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the bijdrage inkomen begrensd in eurocent is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#verschuldigde_bijdrage_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the verschuldigde bijdrage in eurocent is *a number* |  |
| rr:zorgverzekeringswet/bijdrage#referentiedatum | derived | encoded | derived value -> a rule, the formula's names as conditions | the referentiedatum is *a date* |  |
| article 41: optelling van de vier IB-bestanddelen (loon, winst uit onderneming, resultaat overige werkzaamheden, periodieke uitkeringen) tot het bijdrage-inkomen, zonder eigenwoningforfait | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | wet_inkomstenbelasting in deze corpus exposeert loon_uit_dienstbetrekking, winst_uit_onderneming, resultaat_overige_werkzaamheden en uitkeringen_en_pensioenen alleen als inputs, niet als outputs; alleen de opgetelde box1_inkomen (mét eigenwoningforfait) is een output van die wet. De vier bestanddelen kunnen daardoor niet los als source-outputs worden opgehaald om de juiste optelling te modelleren. |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Werknemer_met_hoog_tarief__werkgeversheffing_ | q_bijdrage_type | pass |  |
| Werknemer_met_hoog_tarief__werkgeversheffing_ | q_verschuldigde_bijdrage_in_eurocent | pass |  |
| Werknemer_met_hoog_tarief__werkgeversheffing_ | q_zorgverzekeringswet_bijdrage_bijdrage_inkomen_in_eurocent | pass |  |
| Werknemer_met_hoog_tarief__werkgeversheffing_ | q_zorgverzekeringswet_bijdrage_voldoet_aan_voorwaarden | pass |  |
| AOW_gerechtigde_met_laag_tarief | q_bijdrage_type | pass |  |
| AOW_gerechtigde_met_laag_tarief | q_is_aow_gerechtigd | pass |  |
| AOW_gerechtigde_met_laag_tarief | q_verschuldigde_bijdrage_in_eurocent | pass |  |
| AOW_gerechtigde_met_laag_tarief | q_zorgverzekeringswet_bijdrage_voldoet_aan_voorwaarden | pass |  |
| Zelfstandige_zonder_werkgever | q_bijdrage_type | pass |  |
| Zelfstandige_zonder_werkgever | q_verschuldigde_bijdrage_in_eurocent | pass |  |
| Zelfstandige_zonder_werkgever | q_zorgverzekeringswet_bijdrage_voldoet_aan_voorwaarden | pass |  |
| Werknemer_met_inkomen_boven_maximum | q_bijdrage_inkomen_begrensd_in_eurocent | pass |  |
| Werknemer_met_inkomen_boven_maximum | q_bijdrage_type | pass |  |
| Werknemer_met_inkomen_boven_maximum | q_verschuldigde_bijdrage_in_eurocent | pass |  |
| Werknemer_met_inkomen_boven_maximum | q_zorgverzekeringswet_bijdrage_voldoet_aan_voorwaarden | pass |  |
| Persoon_zonder_inkomen_is_toch_bijdrageplichtig__art__41_onvoorwaardelijk_ | q_zorgverzekeringswet_bijdrage_voldoet_aan_voorwaarden | pass |  |


## Coverage of the law's feature files

The law's feature files state 16 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 16 (16 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 16 |
