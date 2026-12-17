# Migration ledger: rr_wet_studiefinanciering

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_studiefinanciering.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 89 |
| approximated | 3 |
| residue | 0 |
| **total** | 92 |

Fidelity: 0 source test(s) translated to scenarios; not run.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_studiefinanciering#aantal_studerend_gezin | input | encoded | input -> a fact the scenario states | the aantal studerend gezin is *a number* |  |
| rr:wet_studiefinanciering#adres | input | encoded | input -> a fact the scenario states | the adres is *a text* |  |
| rr:wet_studiefinanciering#adres_huisnummer | input | encoded | input -> a fact the scenario states | the adres huisnummer is *a text* |  |
| rr:wet_studiefinanciering#adres_postcode | input | encoded | input -> a fact the scenario states | the adres postcode is *a text* |  |
| rr:wet_studiefinanciering#adres_straat | input | encoded | input -> a fact the scenario states | the adres straat is *a text* |  |
| rr:wet_studiefinanciering#adres_type | input | encoded | input -> a fact the scenario states | the adres type is *a text* |  |
| rr:wet_studiefinanciering#adres_woonplaats | input | encoded | input -> a fact the scenario states | the adres woonplaats is *a text* |  |
| rr:wet_studiefinanciering#algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd | input | encoded | input -> a fact the scenario states | the algemene ouderdomswet leeftijdsbepaling pensioenleeftijd is *a number* |  |
| rr:wet_studiefinanciering#beleggingen | input | encoded | input -> a fact the scenario states | the beleggingen is *a number* |  |
| rr:wet_studiefinanciering#bsn | input | encoded | input -> a fact the scenario states | the bsn is *a text* |  |
| rr:wet_studiefinanciering#buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the buitenlands inkomen is *a number* |  |
| rr:wet_studiefinanciering#eigen_woning | input | encoded | input -> a fact the scenario states | the eigen woning is *a number* |  |
| rr:wet_studiefinanciering#geboortedatum | input | encoded | input -> a fact the scenario states | the geboortedatum is *a date* |  |
| rr:wet_studiefinanciering#heeft_kinderen_onder_12 | input | encoded | input -> a fact the scenario states | the rule heeft kinderen onder 12 holds |  |
| rr:wet_studiefinanciering#is_in_kinderen_gegevens | input | encoded | input -> a fact the scenario states | *a kinderen_gegevens_item* is in kinderen gegevens |  |
| rr:wet_studiefinanciering#is_in_medebewoners | input | encoded | input -> a fact the scenario states | *a medebewoners_item* is in medebewoners |  |
| rr:wet_studiefinanciering#kinderen_gegevens_geboortedatum | input | encoded | input -> a fact the scenario states | the kinderen gegevens geboortedatum of *a kinderen_gegevens_item* is *a date* |  |
| rr:wet_studiefinanciering#land_verblijf | input | encoded | input -> a fact the scenario states | the land verblijf is *a text* |  |
| rr:wet_studiefinanciering#levensverwachting_65 | input | encoded | input -> a fact the scenario states | the levensverwachting 65 is *a number* |  |
| rr:wet_studiefinanciering#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the loon uit dienstbetrekking is *a number* |  |
| rr:wet_studiefinanciering#nationaliteit | input | encoded | input -> a fact the scenario states | the nationaliteit is *a text* |  |
| rr:wet_studiefinanciering#onderwijstype | input | encoded | input -> a fact the scenario states | the onderwijstype is *a text* |  |
| rr:wet_studiefinanciering#onroerend_goed | input | encoded | input -> a fact the scenario states | the onroerend goed is *a number* |  |
| rr:wet_studiefinanciering#partner_aantal_studerend_gezin | input | encoded | input -> a fact the scenario states | the partner aantal studerend gezin is *a number* |  |
| rr:wet_studiefinanciering#partner_beleggingen | input | encoded | input -> a fact the scenario states | the partner beleggingen is *a number* |  |
| rr:wet_studiefinanciering#partner_bsn | input | encoded | input -> a fact the scenario states | the partner bsn is *a text* |  |
| rr:wet_studiefinanciering#partner_buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the partner buitenlands inkomen is *a number* |  |
| rr:wet_studiefinanciering#partner_eigen_woning | input | encoded | input -> a fact the scenario states | the partner eigen woning is *a number* |  |
| rr:wet_studiefinanciering#partner_geboortedatum | input | encoded | input -> a fact the scenario states | the partner geboortedatum is *a date* |  |
| rr:wet_studiefinanciering#partner_loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the partner loon uit dienstbetrekking is *a number* |  |
| rr:wet_studiefinanciering#partner_onderwijstype | input | encoded | input -> a fact the scenario states | the partner onderwijstype is *a text* |  |
| rr:wet_studiefinanciering#partner_onroerend_goed | input | encoded | input -> a fact the scenario states | the partner onroerend goed is *a number* |  |
| rr:wet_studiefinanciering#partner_reguliere_voordelen | input | encoded | input -> a fact the scenario states | the partner reguliere voordelen is *a number* |  |
| rr:wet_studiefinanciering#partner_resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the partner resultaat overige werkzaamheden is *a number* |  |
| rr:wet_studiefinanciering#partner_schulden | input | encoded | input -> a fact the scenario states | the partner schulden is *a number* |  |
| rr:wet_studiefinanciering#partner_spaargeld | input | encoded | input -> a fact the scenario states | the partner spaargeld is *a number* |  |
| rr:wet_studiefinanciering#partner_uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the partner uitkeringen en pensioenen is *a number* |  |
| rr:wet_studiefinanciering#partner_vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the partner vervreemdingsvoordelen is *a number* |  |
| rr:wet_studiefinanciering#partner_winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the partner winst uit onderneming is *a number* |  |
| rr:wet_studiefinanciering#partnerschap_type | input | encoded | input -> a fact the scenario states | the partnerschap type is *a text* |  |
| rr:wet_studiefinanciering#persoonsgebonden_aftrek | input | encoded | input -> a fact the scenario states | the persoonsgebonden aftrek is *a number* |  |
| rr:wet_studiefinanciering#reguliere_voordelen | input | encoded | input -> a fact the scenario states | the reguliere voordelen is *a number* |  |
| rr:wet_studiefinanciering#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the resultaat overige werkzaamheden is *a number* |  |
| rr:wet_studiefinanciering#schulden | input | encoded | input -> a fact the scenario states | the schulden is *a number* |  |
| rr:wet_studiefinanciering#spaargeld | input | encoded | input -> a fact the scenario states | the spaargeld is *a number* |  |
| rr:wet_studiefinanciering#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the uitkeringen en pensioenen is *a number* |  |
| rr:wet_studiefinanciering#vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the vervreemdingsvoordelen is *a number* |  |
| rr:wet_studiefinanciering#verwachting_65 | input | encoded | input -> a fact the scenario states | the verwachting 65 is *a number* |  |
| rr:wet_studiefinanciering#wet_brp_heeft_partner | input | encoded | input -> a fact the scenario states | the rule wet brp heeft partner holds |  |
| rr:wet_studiefinanciering#wet_brp_leeftijd | input | encoded | input -> a fact the scenario states | the wet brp leeftijd is *a number* |  |
| rr:wet_studiefinanciering#wet_inkomstenbelasting_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting inkomen in eurocent is *a number* |  |
| rr:wet_studiefinanciering#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the winst uit onderneming is *a number* |  |
| rr:wet_studiefinanciering#woonsituatie | input | encoded | input -> a fact the scenario states | the woonsituatie is *a text* |  |
| rr:wet_studiefinanciering#basisbeurs_hbo_thuis | derived | encoded | derived value -> a rule, the formula's names as conditions | the basisbeurs hbo thuis is *a number* |  |
| rr:wet_studiefinanciering#basisbeurs_hbo_uit | derived | encoded | derived value -> a rule, the formula's names as conditions | the basisbeurs hbo uit is *a number* |  |
| rr:wet_studiefinanciering#basisbeurs_mbo_thuis | derived | encoded | derived value -> a rule, the formula's names as conditions | the basisbeurs mbo thuis is *a number* |  |
| rr:wet_studiefinanciering#basisbeurs_mbo_uit | derived | encoded | derived value -> a rule, the formula's names as conditions | the basisbeurs mbo uit is *a number* |  |
| rr:wet_studiefinanciering#basisbeurs_wo_thuis | derived | encoded | derived value -> a rule, the formula's names as conditions | the basisbeurs wo thuis is *a number* |  |
| rr:wet_studiefinanciering#basisbeurs_wo_uit | derived | encoded | derived value -> a rule, the formula's names as conditions | the basisbeurs wo uit is *a number* |  |
| rr:wet_studiefinanciering#inkomen_grens_geen_beurs | derived | encoded | derived value -> a rule, the formula's names as conditions | the inkomen grens geen beurs is *a number* |  |
| rr:wet_studiefinanciering#inkomensdrempel_basis | derived | encoded | derived value -> a rule, the formula's names as conditions | the inkomensdrempel basis is *a number* |  |
| rr:wet_studiefinanciering#max_aanvullende_beurs_hbo | derived | encoded | derived value -> a rule, the formula's names as conditions | the max aanvullende beurs hbo is *a number* |  |
| rr:wet_studiefinanciering#max_aanvullende_beurs_mbo | derived | encoded | derived value -> a rule, the formula's names as conditions | the max aanvullende beurs mbo is *a number* |  |
| rr:wet_studiefinanciering#max_aanvullende_beurs_wo | derived | encoded | derived value -> a rule, the formula's names as conditions | the max aanvullende beurs wo is *a number* |  |
| rr:wet_studiefinanciering#verhoging_drempel_per_kind | derived | encoded | derived value -> a rule, the formula's names as conditions | the verhoging drempel per kind is *a number* |  |
| rr:wet_studiefinanciering#studiefinanciering_in_eurocent | derived | approximated | derived value -> a rule, the formula's names as conditions | the studiefinanciering in eurocent is *a number* | it reads residue (woonsituatie of the twin wet_brp_2020-01-01), which the translation does not write |
| rr:wet_studiefinanciering#partner_studiefinanciering_in_eurocent | derived | approximated | derived value -> a rule, the formula's names as conditions | the partner studiefinanciering in eurocent is *a number* | it reads residue (woonsituatie of the twin wet_brp_2020-01-01), which the translation does not write |
| rr:wet_studiefinanciering#is_student | derived | encoded | derived judgment -> a rule concluding a sentence | the case is student |  |
| rr:wet_studiefinanciering#ontvangt_studiefinanciering | derived | approximated | derived judgment -> a rule concluding a sentence | the rule ontvangt studiefinanciering holds | it reads residue (woonsituatie of the twin wet_brp_2020-01-01), which the translation does not write |
| rr:wet_studiefinanciering#referentiedatum | derived | encoded | derived value -> a rule, the formula's names as conditions | the referentiedatum is *a date* |  |
| rr:wet_studiefinanciering#partnerschap_type_for_partner_bsn | input | encoded | input -> a fact the scenario states | the partnerschap type for partner bsn is *a text* |  |
| rr:wet_studiefinanciering#spaargeld_for_partner_bsn | input | encoded | input -> a fact the scenario states | the spaargeld for partner bsn is *a number* |  |
| rr:wet_studiefinanciering#schulden_for_partner_bsn | input | encoded | input -> a fact the scenario states | the schulden for partner bsn is *a number* |  |
| rr:wet_studiefinanciering#onroerend_goed_for_partner_bsn | input | encoded | input -> a fact the scenario states | the onroerend goed for partner bsn is *a number* |  |
| rr:wet_studiefinanciering#beleggingen_for_partner_bsn | input | encoded | input -> a fact the scenario states | the beleggingen for partner bsn is *a number* |  |
| rr:wet_studiefinanciering#vervreemdingsvoordelen_for_partner_bsn | input | encoded | input -> a fact the scenario states | the vervreemdingsvoordelen for partner bsn is *a number* |  |
| rr:wet_studiefinanciering#reguliere_voordelen_for_partner_bsn | input | encoded | input -> a fact the scenario states | the reguliere voordelen for partner bsn is *a number* |  |
| rr:wet_studiefinanciering#winst_uit_onderneming_for_partner_bsn | input | encoded | input -> a fact the scenario states | the winst uit onderneming for partner bsn is *a number* |  |
| rr:wet_studiefinanciering#uitkeringen_en_pensioenen_for_partner_bsn | input | encoded | input -> a fact the scenario states | the uitkeringen en pensioenen for partner bsn is *a number* |  |
| rr:wet_studiefinanciering#resultaat_overige_werkzaamheden_for_partner_bsn | input | encoded | input -> a fact the scenario states | the resultaat overige werkzaamheden for partner bsn is *a number* |  |
| rr:wet_studiefinanciering#loon_uit_dienstbetrekking_for_partner_bsn | input | encoded | input -> a fact the scenario states | the loon uit dienstbetrekking for partner bsn is *a number* |  |
| rr:wet_studiefinanciering#eigen_woning_for_partner_bsn | input | encoded | input -> a fact the scenario states | the eigen woning for partner bsn is *a number* |  |
| rr:wet_studiefinanciering#buitenlands_inkomen_for_partner_bsn | input | encoded | input -> a fact the scenario states | the buitenlands inkomen for partner bsn is *a number* |  |
| rr:wet_studiefinanciering#box3_bezittingen_for_partner_bsn | derived | encoded | derived value -> a rule, the formula's names as conditions | the box3 bezittingen for partner bsn is *a number* |  |
| rr:wet_studiefinanciering#wet_brp_heeft_partner_for_partner_bsn | derived | encoded | derived judgment -> a rule concluding a sentence | the rule wet brp heeft partner for partner bsn holds |  |
| rr:wet_studiefinanciering#wet_inkomstenbelasting_box1_inkomen_in_eurocent_for_partner_bsn | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet inkomstenbelasting box1 inkomen in eurocent for partner bsn is *a number* |  |
| rr:wet_studiefinanciering#wet_inkomstenbelasting_box2_inkomen_in_eurocent_for_partner_bsn | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet inkomstenbelasting box2 inkomen in eurocent for partner bsn is *a number* |  |
| rr:wet_studiefinanciering#wet_inkomstenbelasting_inkomen_in_eurocent_for_partner_bsn | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet inkomstenbelasting inkomen in eurocent for partner bsn is *a number* |  |
| rr:wet_studiefinanciering#box3_inkomen_in_eurocent_for_partner_bsn | derived | encoded | derived value -> a rule, the formula's names as conditions | the box3 inkomen in eurocent for partner bsn is *a number* |  |
| input box3_heffingsvrije_voet_partners | input | encoded | a name no rule defines -> a fact the scenario states | the box3 heffingsvrije voet partners is *a value* |  |
| input box3_heffingsvrije_voet_alleenstaand | input | encoded | a name no rule defines -> a fact the scenario states | the box3 heffingsvrije voet alleenstaand is *a value* |  |
| input box3_forfaitair_rendement | input | encoded | a name no rule defines -> a fact the scenario states | the box3 forfaitair rendement is *a value* |  |


## Coverage of the law's feature files

The law's feature files state 0 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
