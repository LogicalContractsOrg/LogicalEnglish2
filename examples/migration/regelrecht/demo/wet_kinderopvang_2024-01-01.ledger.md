# Migration ledger: rr_wet_kinderopvang

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_kinderopvang.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 87 |
| approximated | 3 |
| residue | 1 |
| **total** | 91 |

Fidelity: **0 of 0** source test expectation(s) reproduced (0%).

**11 further expectation(s) are pending** (it reads residue (gewerkte_uren of the twin wet_structuur_uitvoeringsorganisatie_werk_en_inkomen_2024-01-01), which the translation does not write; waits for residue r1): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_kinderopvang#aanvraag_soort_opvang | input | encoded | input -> a fact the scenario states | the aanvraag soort opvang is *a text* |  |
| rr:wet_kinderopvang#adres | input | encoded | input -> a fact the scenario states | the adres is *a text* |  |
| rr:wet_kinderopvang#adres_huisnummer | input | encoded | input -> a fact the scenario states | the adres huisnummer is *a text* |  |
| rr:wet_kinderopvang#adres_postcode | input | encoded | input -> a fact the scenario states | the adres postcode is *a text* |  |
| rr:wet_kinderopvang#adres_straat | input | encoded | input -> a fact the scenario states | the adres straat is *a text* |  |
| rr:wet_kinderopvang#adres_type | input | encoded | input -> a fact the scenario states | the adres type is *a text* |  |
| rr:wet_kinderopvang#adres_woonplaats | input | encoded | input -> a fact the scenario states | the adres woonplaats is *a text* |  |
| rr:wet_kinderopvang#algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd | input | encoded | input -> a fact the scenario states | the algemene ouderdomswet leeftijdsbepaling pensioenleeftijd is *a number* |  |
| rr:wet_kinderopvang#beleggingen | input | encoded | input -> a fact the scenario states | the beleggingen is *a number* |  |
| rr:wet_kinderopvang#binnen_aanloopperiode | input | encoded | input -> a fact the scenario states | the binnen aanloopperiode is *a text* |  |
| rr:wet_kinderopvang#bsn | input | encoded | input -> a fact the scenario states | the bsn is *a text* |  |
| rr:wet_kinderopvang#buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the buitenlands inkomen is *a number* |  |
| rr:wet_kinderopvang#eigen_woning | input | encoded | input -> a fact the scenario states | the eigen woning is *a number* |  |
| rr:wet_kinderopvang#geboortedatum | input | encoded | input -> a fact the scenario states | the geboortedatum is *a date* |  |
| rr:wet_kinderopvang#gewerkte_uren | input | encoded | input -> a fact the scenario states | the gewerkte uren is *a number* |  |
| rr:wet_kinderopvang#heeft_kinderen_onder_12 | input | encoded | input -> a fact the scenario states | the rule heeft kinderen onder 12 holds |  |
| rr:wet_kinderopvang#is_geregistreerd | input | encoded | input -> a fact the scenario states | the case is geregistreerd |  |
| rr:wet_kinderopvang#is_in_dienstverbandperiodes | input | encoded | input -> a fact the scenario states | *a dienstverbandperiodes_item* is in dienstverbandperiodes |  |
| rr:wet_kinderopvang#is_in_kinderen_gegevens | input | encoded | input -> a fact the scenario states | *a kinderen_gegevens_item* is in kinderen gegevens |  |
| rr:wet_kinderopvang#is_in_medebewoners | input | encoded | input -> a fact the scenario states | *a medebewoners_item* is in medebewoners |  |
| rr:wet_kinderopvang#kinderen_gegevens_geboortedatum | input | encoded | input -> a fact the scenario states | the kinderen gegevens geboortedatum of *a kinderen_gegevens_item* is *a date* |  |
| rr:wet_kinderopvang#land_verblijf | input | encoded | input -> a fact the scenario states | the land verblijf is *a text* |  |
| rr:wet_kinderopvang#levensverwachting_65 | input | encoded | input -> a fact the scenario states | the levensverwachting 65 is *a number* |  |
| rr:wet_kinderopvang#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the loon uit dienstbetrekking is *a number* |  |
| rr:wet_kinderopvang#nationaliteit | input | encoded | input -> a fact the scenario states | the nationaliteit is *a text* |  |
| rr:wet_kinderopvang#onroerend_goed | input | encoded | input -> a fact the scenario states | the onroerend goed is *a number* |  |
| rr:wet_kinderopvang#partner_beleggingen | input | encoded | input -> a fact the scenario states | the partner beleggingen is *a number* |  |
| rr:wet_kinderopvang#partner_bsn | input | encoded | input -> a fact the scenario states | the partner bsn is *a text* |  |
| rr:wet_kinderopvang#partner_buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the partner buitenlands inkomen is *a number* |  |
| rr:wet_kinderopvang#partner_eigen_woning | input | encoded | input -> a fact the scenario states | the partner eigen woning is *a number* |  |
| rr:wet_kinderopvang#partner_geboortedatum | input | encoded | input -> a fact the scenario states | the partner geboortedatum is *a date* |  |
| rr:wet_kinderopvang#partner_loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the partner loon uit dienstbetrekking is *a number* |  |
| rr:wet_kinderopvang#partner_onroerend_goed | input | encoded | input -> a fact the scenario states | the partner onroerend goed is *a number* |  |
| rr:wet_kinderopvang#partner_reguliere_voordelen | input | encoded | input -> a fact the scenario states | the partner reguliere voordelen is *a number* |  |
| rr:wet_kinderopvang#partner_resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the partner resultaat overige werkzaamheden is *a number* |  |
| rr:wet_kinderopvang#partner_schulden | input | encoded | input -> a fact the scenario states | the partner schulden is *a number* |  |
| rr:wet_kinderopvang#partner_spaargeld | input | encoded | input -> a fact the scenario states | the partner spaargeld is *a number* |  |
| rr:wet_kinderopvang#partner_uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the partner uitkeringen en pensioenen is *a number* |  |
| rr:wet_kinderopvang#partner_vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the partner vervreemdingsvoordelen is *a number* |  |
| rr:wet_kinderopvang#partner_winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the partner winst uit onderneming is *a number* |  |
| rr:wet_kinderopvang#partnerschap_type | input | encoded | input -> a fact the scenario states | the partnerschap type is *a text* |  |
| rr:wet_kinderopvang#persoonsgebonden_aftrek | input | encoded | input -> a fact the scenario states | the persoonsgebonden aftrek is *a number* |  |
| rr:wet_kinderopvang#reguliere_voordelen | input | encoded | input -> a fact the scenario states | the reguliere voordelen is *a number* |  |
| rr:wet_kinderopvang#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the resultaat overige werkzaamheden is *a number* |  |
| rr:wet_kinderopvang#schulden | input | encoded | input -> a fact the scenario states | the schulden is *a number* |  |
| rr:wet_kinderopvang#spaargeld | input | encoded | input -> a fact the scenario states | the spaargeld is *a number* |  |
| rr:wet_kinderopvang#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the uitkeringen en pensioenen is *a number* |  |
| rr:wet_kinderopvang#vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the vervreemdingsvoordelen is *a number* |  |
| rr:wet_kinderopvang#verwachte_partner_uren | input | encoded | input -> a fact the scenario states | the verwachte partner uren is *a number* |  |
| rr:wet_kinderopvang#verwachting_65 | input | encoded | input -> a fact the scenario states | the verwachting 65 is *a number* |  |
| rr:wet_kinderopvang#wet_brp_heeft_partner | input | encoded | input -> a fact the scenario states | the rule wet brp heeft partner holds |  |
| rr:wet_kinderopvang#wet_brp_leeftijd | input | encoded | input -> a fact the scenario states | the wet brp leeftijd is *a number* |  |
| rr:wet_kinderopvang#wet_inkomstenbelasting_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting inkomen in eurocent is *a number* |  |
| rr:wet_kinderopvang#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the winst uit onderneming is *a number* |  |
| rr:wet_kinderopvang#inkomensdrempel_1 | derived | encoded | derived value -> a rule, the formula's names as conditions | the inkomensdrempel 1 is *a number* |  |
| rr:wet_kinderopvang#inkomensdrempel_2 | derived | encoded | derived value -> a rule, the formula's names as conditions | the inkomensdrempel 2 is *a number* |  |
| rr:wet_kinderopvang#max_hours_per_year | derived | encoded | derived value -> a rule, the formula's names as conditions | the max hours per year is *a number* |  |
| rr:wet_kinderopvang#max_uurtarief_bso | derived | encoded | derived value -> a rule, the formula's names as conditions | the max uurtarief bso is *a number* |  |
| rr:wet_kinderopvang#max_uurtarief_dagopvang | derived | encoded | derived value -> a rule, the formula's names as conditions | the max uurtarief dagopvang is *a number* |  |
| rr:wet_kinderopvang#min_hours_partner | derived | encoded | derived value -> a rule, the formula's names as conditions | the min hours partner is *a number* |  |
| rr:wet_kinderopvang#min_hours_per_week | derived | encoded | derived value -> a rule, the formula's names as conditions | the min hours per week is *a number* |  |
| rr:wet_kinderopvang#percentage_1 | derived | encoded | derived value -> a rule, the formula's names as conditions | the percentage 1 is *a number* |  |
| rr:wet_kinderopvang#percentage_2 | derived | encoded | derived value -> a rule, the formula's names as conditions | the percentage 2 is *a number* |  |
| rr:wet_kinderopvang#percentage_3 | derived | encoded | derived value -> a rule, the formula's names as conditions | the percentage 3 is *a number* |  |
| rr:wet_kinderopvang#wet_kinderopvang_voldoet_aan_voorwaarden | derived | approximated | derived judgment -> a rule concluding a sentence | the rule wet kinderopvang voldoet aan voorwaarden holds | it reads residue (gewerkte_uren of the twin wet_structuur_uitvoeringsorganisatie_werk_en_inkomen_2024-01-01), which the translation does not write |
| rr:wet_kinderopvang#wet_kinderopvang_is_gerechtigd | derived | approximated | derived judgment -> a rule concluding a sentence | the rule wet kinderopvang is gerechtigd holds | it reads residue (gewerkte_uren of the twin wet_structuur_uitvoeringsorganisatie_werk_en_inkomen_2024-01-01), which the translation does not write |
| rr:wet_kinderopvang#jaarbedrag_in_eurocent | derived | residue | residue block r1 with the rule's YAML | the jaarbedrag in eurocent is *a number* |  |
| rr:wet_kinderopvang#referentiedatum | derived | encoded | derived value -> a rule, the formula's names as conditions | the referentiedatum is *a date* |  |
| rr:wet_kinderopvang#partnerschap_type_for_partner_bsn | input | encoded | input -> a fact the scenario states | the partnerschap type for partner bsn is *a text* |  |
| rr:wet_kinderopvang#spaargeld_for_partner_bsn | input | encoded | input -> a fact the scenario states | the spaargeld for partner bsn is *a number* |  |
| rr:wet_kinderopvang#schulden_for_partner_bsn | input | encoded | input -> a fact the scenario states | the schulden for partner bsn is *a number* |  |
| rr:wet_kinderopvang#onroerend_goed_for_partner_bsn | input | encoded | input -> a fact the scenario states | the onroerend goed for partner bsn is *a number* |  |
| rr:wet_kinderopvang#beleggingen_for_partner_bsn | input | encoded | input -> a fact the scenario states | the beleggingen for partner bsn is *a number* |  |
| rr:wet_kinderopvang#vervreemdingsvoordelen_for_partner_bsn | input | encoded | input -> a fact the scenario states | the vervreemdingsvoordelen for partner bsn is *a number* |  |
| rr:wet_kinderopvang#reguliere_voordelen_for_partner_bsn | input | encoded | input -> a fact the scenario states | the reguliere voordelen for partner bsn is *a number* |  |
| rr:wet_kinderopvang#winst_uit_onderneming_for_partner_bsn | input | encoded | input -> a fact the scenario states | the winst uit onderneming for partner bsn is *a number* |  |
| rr:wet_kinderopvang#uitkeringen_en_pensioenen_for_partner_bsn | input | encoded | input -> a fact the scenario states | the uitkeringen en pensioenen for partner bsn is *a number* |  |
| rr:wet_kinderopvang#resultaat_overige_werkzaamheden_for_partner_bsn | input | encoded | input -> a fact the scenario states | the resultaat overige werkzaamheden for partner bsn is *a number* |  |
| rr:wet_kinderopvang#loon_uit_dienstbetrekking_for_partner_bsn | input | encoded | input -> a fact the scenario states | the loon uit dienstbetrekking for partner bsn is *a number* |  |
| rr:wet_kinderopvang#eigen_woning_for_partner_bsn | input | encoded | input -> a fact the scenario states | the eigen woning for partner bsn is *a number* |  |
| rr:wet_kinderopvang#box3_bezittingen_for_partner_bsn | derived | encoded | derived value -> a rule, the formula's names as conditions | the box3 bezittingen for partner bsn is *a number* |  |
| rr:wet_kinderopvang#wet_brp_heeft_partner_for_partner_bsn | derived | encoded | derived judgment -> a rule concluding a sentence | the rule wet brp heeft partner for partner bsn holds |  |
| rr:wet_kinderopvang#wet_inkomstenbelasting_box1_inkomen_in_eurocent_for_partner_bsn | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet inkomstenbelasting box1 inkomen in eurocent for partner bsn is *a number* |  |
| rr:wet_kinderopvang#wet_inkomstenbelasting_box2_inkomen_in_eurocent_for_partner_bsn | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet inkomstenbelasting box2 inkomen in eurocent for partner bsn is *a number* |  |
| rr:wet_kinderopvang#box3_inkomen_in_eurocent_for_partner_bsn | derived | encoded | derived value -> a rule, the formula's names as conditions | the box3 inkomen in eurocent for partner bsn is *a number* |  |
| rr:wet_kinderopvang#wet_inkomstenbelasting_inkomen_in_eurocent_for_partner_bsn | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet inkomstenbelasting inkomen in eurocent for partner bsn is *a number* |  |
| rr:wet_kinderopvang#is_in_aangegeven_uren | input | encoded | input -> a fact the scenario states | *an aangegeven_uren_item* is in aangegeven uren |  |
| input box3_heffingsvrije_voet_partners | input | encoded | a name no rule defines -> a fact the scenario states | the box3 heffingsvrije voet partners is *a value* |  |
| input box3_heffingsvrije_voet_alleenstaand | input | encoded | a name no rule defines -> a fact the scenario states | the box3 heffingsvrije voet alleenstaand is *a value* |  |
| input box3_forfaitair_rendement | input | encoded | a name no rule defines -> a fact the scenario states | the box3 forfaitair rendement is *a value* |  |
| article 1.5: iteratie over variabel aantal kinderen voor toeslagberekening | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | FOREACH niet beschikbaar in v0.5.1 schema; het aantal aangegeven kinderopvanguren per kind is dynamisch en kan niet vooraf worden uitgerold |

## Residue

- **rr:wet_kinderopvang#jaarbedrag_in_eurocent** (derived) — residue block r1 with the rule's YAML; in the program: the jaarbedrag in eurocent is *a number*. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|


## Coverage of the law's feature files

The law's feature files state 11 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 11 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 11 |
