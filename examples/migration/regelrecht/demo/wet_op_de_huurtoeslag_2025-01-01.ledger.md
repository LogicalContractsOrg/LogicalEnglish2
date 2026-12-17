# Migration ledger: rr_wet_op_de_huurtoeslag

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_op_de_huurtoeslag.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 95 |
| approximated | 0 |
| residue | 0 |
| **total** | 95 |

Fidelity: **6 of 6** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_op_de_huurtoeslag#adres | input | encoded | input -> a fact the scenario states | the adres is *a text* |  |
| rr:wet_op_de_huurtoeslag#adres_huisnummer | input | encoded | input -> a fact the scenario states | the adres huisnummer is *a text* |  |
| rr:wet_op_de_huurtoeslag#adres_postcode | input | encoded | input -> a fact the scenario states | the adres postcode is *a text* |  |
| rr:wet_op_de_huurtoeslag#adres_straat | input | encoded | input -> a fact the scenario states | the adres straat is *a text* |  |
| rr:wet_op_de_huurtoeslag#adres_type | input | encoded | input -> a fact the scenario states | the adres type is *a text* |  |
| rr:wet_op_de_huurtoeslag#adres_woonplaats | input | encoded | input -> a fact the scenario states | the adres woonplaats is *a text* |  |
| rr:wet_op_de_huurtoeslag#algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd | input | encoded | input -> a fact the scenario states | the algemene ouderdomswet leeftijdsbepaling pensioenleeftijd is *a number* |  |
| rr:wet_op_de_huurtoeslag#belastbaar_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the belastbaar inkomen in eurocent is *a number* |  |
| rr:wet_op_de_huurtoeslag#beleggingen | input | encoded | input -> a fact the scenario states | the beleggingen is *a number* |  |
| rr:wet_op_de_huurtoeslag#box3_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the box3 inkomen in eurocent is *a number* |  |
| rr:wet_op_de_huurtoeslag#bsn | input | encoded | input -> a fact the scenario states | the bsn is *a text* |  |
| rr:wet_op_de_huurtoeslag#buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the buitenlands inkomen is *a number* |  |
| rr:wet_op_de_huurtoeslag#eigen_woning | input | encoded | input -> a fact the scenario states | the eigen woning is *a number* |  |
| rr:wet_op_de_huurtoeslag#geboortedatum | input | encoded | input -> a fact the scenario states | the geboortedatum is *a date* |  |
| rr:wet_op_de_huurtoeslag#gezamenlijk_vermogen_in_eurocent | input | encoded | input -> a fact the scenario states | the gezamenlijk vermogen in eurocent is *a number* |  |
| rr:wet_op_de_huurtoeslag#heeft_kinderen_onder_12 | input | encoded | input -> a fact the scenario states | the rule heeft kinderen onder 12 holds |  |
| rr:wet_op_de_huurtoeslag#huishoudgrootte | input | encoded | input -> a fact the scenario states | the huishoudgrootte is *a number* |  |
| rr:wet_op_de_huurtoeslag#huurprijs | input | encoded | input -> a fact the scenario states | the huurprijs is *a number* |  |
| rr:wet_op_de_huurtoeslag#is_in_kinderen_gegevens | input | encoded | input -> a fact the scenario states | *a kinderen_gegevens_item* is in kinderen gegevens |  |
| rr:wet_op_de_huurtoeslag#is_in_medebewoners | input | encoded | input -> a fact the scenario states | *a medebewoners_item* is in medebewoners |  |
| rr:wet_op_de_huurtoeslag#kinderen_gegevens_geboortedatum | input | encoded | input -> a fact the scenario states | the kinderen gegevens geboortedatum of *a kinderen_gegevens_item* is *a date* |  |
| rr:wet_op_de_huurtoeslag#land_verblijf | input | encoded | input -> a fact the scenario states | the land verblijf is *a text* |  |
| rr:wet_op_de_huurtoeslag#levensverwachting_65 | input | encoded | input -> a fact the scenario states | the levensverwachting 65 is *a number* |  |
| rr:wet_op_de_huurtoeslag#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the loon uit dienstbetrekking is *a number* |  |
| rr:wet_op_de_huurtoeslag#nationaliteit | input | encoded | input -> a fact the scenario states | the nationaliteit is *a text* |  |
| rr:wet_op_de_huurtoeslag#onroerend_goed | input | encoded | input -> a fact the scenario states | the onroerend goed is *a number* |  |
| rr:wet_op_de_huurtoeslag#partner_beleggingen | input | encoded | input -> a fact the scenario states | the partner beleggingen is *a number* |  |
| rr:wet_op_de_huurtoeslag#partner_box1_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the partner box1 inkomen in eurocent is *a number* |  |
| rr:wet_op_de_huurtoeslag#partner_box2_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the partner box2 inkomen in eurocent is *a number* |  |
| rr:wet_op_de_huurtoeslag#partner_box3_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the partner box3 inkomen in eurocent is *a number* |  |
| rr:wet_op_de_huurtoeslag#partner_bsn | input | encoded | input -> a fact the scenario states | the partner bsn is *a text* |  |
| rr:wet_op_de_huurtoeslag#partner_buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the partner buitenlands inkomen is *a number* |  |
| rr:wet_op_de_huurtoeslag#partner_eigen_woning | input | encoded | input -> a fact the scenario states | the partner eigen woning is *a number* |  |
| rr:wet_op_de_huurtoeslag#partner_geboortedatum | input | encoded | input -> a fact the scenario states | the partner geboortedatum is *a date* |  |
| rr:wet_op_de_huurtoeslag#partner_loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the partner loon uit dienstbetrekking is *a number* |  |
| rr:wet_op_de_huurtoeslag#partner_onroerend_goed | input | encoded | input -> a fact the scenario states | the partner onroerend goed is *a number* |  |
| rr:wet_op_de_huurtoeslag#partner_reguliere_voordelen | input | encoded | input -> a fact the scenario states | the partner reguliere voordelen is *a number* |  |
| rr:wet_op_de_huurtoeslag#partner_resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the partner resultaat overige werkzaamheden is *a number* |  |
| rr:wet_op_de_huurtoeslag#partner_schulden | input | encoded | input -> a fact the scenario states | the partner schulden is *a number* |  |
| rr:wet_op_de_huurtoeslag#partner_spaargeld | input | encoded | input -> a fact the scenario states | the partner spaargeld is *a number* |  |
| rr:wet_op_de_huurtoeslag#partner_uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the partner uitkeringen en pensioenen is *a number* |  |
| rr:wet_op_de_huurtoeslag#partner_vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the partner vervreemdingsvoordelen is *a number* |  |
| rr:wet_op_de_huurtoeslag#partner_winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the partner winst uit onderneming is *a number* |  |
| rr:wet_op_de_huurtoeslag#partnerschap_type | input | encoded | input -> a fact the scenario states | the partnerschap type is *a text* |  |
| rr:wet_op_de_huurtoeslag#persoonsgebonden_aftrek | input | encoded | input -> a fact the scenario states | the persoonsgebonden aftrek is *a number* |  |
| rr:wet_op_de_huurtoeslag#reguliere_voordelen | input | encoded | input -> a fact the scenario states | the reguliere voordelen is *a number* |  |
| rr:wet_op_de_huurtoeslag#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the resultaat overige werkzaamheden is *a number* |  |
| rr:wet_op_de_huurtoeslag#schulden | input | encoded | input -> a fact the scenario states | the schulden is *a number* |  |
| rr:wet_op_de_huurtoeslag#spaargeld | input | encoded | input -> a fact the scenario states | the spaargeld is *a number* |  |
| rr:wet_op_de_huurtoeslag#subsidiabele_servicekosten | input | encoded | input -> a fact the scenario states | the subsidiabele servicekosten is *a number* |  |
| rr:wet_op_de_huurtoeslag#totale_belastingschuld_in_eurocent | input | encoded | input -> a fact the scenario states | the totale belastingschuld in eurocent is *a number* |  |
| rr:wet_op_de_huurtoeslag#totale_heffingskortingen_in_eurocent | input | encoded | input -> a fact the scenario states | the totale heffingskortingen in eurocent is *a number* |  |
| rr:wet_op_de_huurtoeslag#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the uitkeringen en pensioenen is *a number* |  |
| rr:wet_op_de_huurtoeslag#verblijfsadres | input | encoded | input -> a fact the scenario states | the verblijfsadres is *a text* |  |
| rr:wet_op_de_huurtoeslag#vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the vervreemdingsvoordelen is *a number* |  |
| rr:wet_op_de_huurtoeslag#verwachting_65 | input | encoded | input -> a fact the scenario states | the verwachting 65 is *a number* |  |
| rr:wet_op_de_huurtoeslag#wet_brp_heeft_partner | input | encoded | input -> a fact the scenario states | the rule wet brp heeft partner holds |  |
| rr:wet_op_de_huurtoeslag#wet_brp_leeftijd | input | encoded | input -> a fact the scenario states | the wet brp leeftijd is *a number* |  |
| rr:wet_op_de_huurtoeslag#wet_inkomstenbelasting_box1_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting box1 inkomen in eurocent is *a number* |  |
| rr:wet_op_de_huurtoeslag#wet_inkomstenbelasting_box2_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting box2 inkomen in eurocent is *a number* |  |
| rr:wet_op_de_huurtoeslag#wet_inkomstenbelasting_partner_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting partner inkomen in eurocent is *a number* |  |
| rr:wet_op_de_huurtoeslag#wet_inkomstenbelasting_toetsingsinkomen_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting toetsingsinkomen inkomen in eurocent is *a number* |  |
| rr:wet_op_de_huurtoeslag#wet_inkomstenbelasting_toetsingsinkomen_partner_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting toetsingsinkomen partner inkomen in eurocent is *a number* |  |
| rr:wet_op_de_huurtoeslag#wet_inkomstenbelasting_vermogen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting vermogen in eurocent is *a number* |  |
| rr:wet_op_de_huurtoeslag#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the winst uit onderneming is *a number* |  |
| rr:wet_op_de_huurtoeslag#aftoppingsgrens_1_2 | derived | encoded | derived value -> a rule, the formula's names as conditions | the aftoppingsgrens 1 2 is *a number* |  |
| rr:wet_op_de_huurtoeslag#aftoppingsgrens_3_plus | derived | encoded | derived value -> a rule, the formula's names as conditions | the aftoppingsgrens 3 plus is *a number* |  |
| rr:wet_op_de_huurtoeslag#inkomensgrens_alleenstaande | derived | encoded | derived value -> a rule, the formula's names as conditions | the inkomensgrens alleenstaande is *a number* |  |
| rr:wet_op_de_huurtoeslag#inkomensgrens_partners | derived | encoded | derived value -> a rule, the formula's names as conditions | the inkomensgrens partners is *a number* |  |
| rr:wet_op_de_huurtoeslag#kwaliteitskortingsgrens | derived | encoded | derived value -> a rule, the formula's names as conditions | the kwaliteitskortingsgrens is *a number* |  |
| rr:wet_op_de_huurtoeslag#maximale_huurgrens | derived | encoded | derived value -> a rule, the formula's names as conditions | the maximale huurgrens is *a number* |  |
| rr:wet_op_de_huurtoeslag#maximale_servicekosten | derived | encoded | derived value -> a rule, the formula's names as conditions | the maximale servicekosten is *a number* |  |
| rr:wet_op_de_huurtoeslag#minimum_inkomensijkpunt_alleenstaande | derived | encoded | derived value -> a rule, the formula's names as conditions | the minimum inkomensijkpunt alleenstaande is *a number* |  |
| rr:wet_op_de_huurtoeslag#minimum_inkomensijkpunt_partners | derived | encoded | derived value -> a rule, the formula's names as conditions | the minimum inkomensijkpunt partners is *a number* |  |
| rr:wet_op_de_huurtoeslag#wet_op_de_huurtoeslag_minimum_leeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet op de huurtoeslag minimum leeftijd is *a number* |  |
| rr:wet_op_de_huurtoeslag#normhuur_bij_minimum_inkomen | derived | encoded | derived value -> a rule, the formula's names as conditions | the normhuur bij minimum inkomen is *a number* |  |
| rr:wet_op_de_huurtoeslag#normhuur_bij_referentie_inkomen | derived | encoded | derived value -> a rule, the formula's names as conditions | the normhuur bij referentie inkomen is *a number* |  |
| rr:wet_op_de_huurtoeslag#referentie_inkomensijkpunt_alleenstaande | derived | encoded | derived value -> a rule, the formula's names as conditions | the referentie inkomensijkpunt alleenstaande is *a number* |  |
| rr:wet_op_de_huurtoeslag#referentie_inkomensijkpunt_partners | derived | encoded | derived value -> a rule, the formula's names as conditions | the referentie inkomensijkpunt partners is *a number* |  |
| rr:wet_op_de_huurtoeslag#subsidiepercentage_boven_aftop | derived | encoded | derived value -> a rule, the formula's names as conditions | the subsidiepercentage boven aftop is *a number* |  |
| rr:wet_op_de_huurtoeslag#subsidiepercentage_onder_kwaliteitskortingsgrens | derived | encoded | derived value -> a rule, the formula's names as conditions | the subsidiepercentage onder kwaliteitskortingsgrens is *a number* |  |
| rr:wet_op_de_huurtoeslag#subsidiepercentage_tussen_kwaliteit_aftop | derived | encoded | derived value -> a rule, the formula's names as conditions | the subsidiepercentage tussen kwaliteit aftop is *a number* |  |
| rr:wet_op_de_huurtoeslag#wet_op_de_huurtoeslag_vermogensgrens_alleenstaande | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet op de huurtoeslag vermogensgrens alleenstaande is *a number* |  |
| rr:wet_op_de_huurtoeslag#vermogensgrens_partners | derived | encoded | derived value -> a rule, the formula's names as conditions | the vermogensgrens partners is *a number* |  |
| rr:wet_op_de_huurtoeslag#wet_op_de_huurtoeslag_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence | the rule wet op de huurtoeslag voldoet aan voorwaarden holds |  |
| rr:wet_op_de_huurtoeslag#wet_op_de_huurtoeslag_is_gerechtigd | derived | encoded | derived judgment -> a rule concluding a sentence | the rule wet op de huurtoeslag is gerechtigd holds |  |
| rr:wet_op_de_huurtoeslag#basishuur_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the basishuur in eurocent is *a number* |  |
| rr:wet_op_de_huurtoeslag#subsidiebedrag_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the subsidiebedrag in eurocent is *a number* |  |
| rr:wet_op_de_huurtoeslag#referentiedatum | derived | encoded | derived value -> a rule, the formula's names as conditions | the referentiedatum is *a date* |  |
| rr:wet_op_de_huurtoeslag#adres_woonplaats_for_partner_bsn | input | encoded | input -> a fact the scenario states | the adres woonplaats for partner bsn is *a text* |  |
| rr:wet_op_de_huurtoeslag#adres_straat_for_partner_bsn | input | encoded | input -> a fact the scenario states | the adres straat for partner bsn is *a text* |  |
| rr:wet_op_de_huurtoeslag#adres_postcode_for_partner_bsn | input | encoded | input -> a fact the scenario states | the adres postcode for partner bsn is *a text* |  |
| rr:wet_op_de_huurtoeslag#adres_huisnummer_for_partner_bsn | input | encoded | input -> a fact the scenario states | the adres huisnummer for partner bsn is *a text* |  |
| rr:wet_op_de_huurtoeslag#adres_for_partner_bsn | input | encoded | input -> a fact the scenario states | the adres for partner bsn is *a text* |  |
| rr:wet_op_de_huurtoeslag#verblijfsadres_for_partner_bsn | derived | encoded | derived value -> a rule, the formula's names as conditions | the verblijfsadres for partner bsn is *a text* |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Persoon_onder_18_heeft_geen_recht_op_huurtoeslag | q_wet_op_de_huurtoeslag_voldoet_aan_voorwaarden | pass |  |
| Basishuur_wordt_naar_boven_afgerond_op_hele_euro_s | q_basishuur_in_eurocent | pass |  |
| Basishuur_wordt_naar_boven_afgerond_op_hele_euro_s | q_subsidiebedrag_in_eurocent | pass |  |
| Alleenstaande_met_laag_inkomen_en_hogere_huur | q_subsidiebedrag_in_eurocent | pass |  |
| Alleenstaande_met_laag_inkomen_en_hogere_huur | q_wet_op_de_huurtoeslag_voldoet_aan_voorwaarden | pass |  |
| Te_hoog_inkomen_voor_huurtoeslag | q_wet_op_de_huurtoeslag_voldoet_aan_voorwaarden | pass |  |


## Coverage of the law's feature files

The law's feature files state 6 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 6 (6 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 6 |
