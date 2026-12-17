# Migration ledger: rr_wet_inkomstenbelasting_toetsingsinkomen

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_inkomstenbelasting/toetsingsinkomen.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 59 |
| approximated | 0 |
| residue | 0 |
| **total** | 59 |

Fidelity: **17 of 17** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_inkomstenbelasting/toetsingsinkomen#adres | input | encoded | input -> a fact the scenario states | the adres is *a text* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#adres_huisnummer | input | encoded | input -> a fact the scenario states | the adres huisnummer is *a text* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#adres_postcode | input | encoded | input -> a fact the scenario states | the adres postcode is *a text* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#adres_straat | input | encoded | input -> a fact the scenario states | the adres straat is *a text* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#adres_type | input | encoded | input -> a fact the scenario states | the adres type is *a text* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#adres_woonplaats | input | encoded | input -> a fact the scenario states | the adres woonplaats is *a text* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd | input | encoded | input -> a fact the scenario states | the algemene ouderdomswet leeftijdsbepaling pensioenleeftijd is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#belastbaar_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the belastbaar inkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#beleggingen | input | encoded | input -> a fact the scenario states | the beleggingen is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#box3_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the box3 inkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#bsn | input | encoded | input -> a fact the scenario states | the bsn is *a text* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the buitenlands inkomen is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#eigen_woning | input | encoded | input -> a fact the scenario states | the eigen woning is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#geboortedatum | input | encoded | input -> a fact the scenario states | the geboortedatum is *a date* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#heeft_kinderen_onder_12 | input | encoded | input -> a fact the scenario states | the rule heeft kinderen onder 12 holds |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#is_in_kinderen_gegevens | input | encoded | input -> a fact the scenario states | *a kinderen_gegevens_item* is in kinderen gegevens |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#is_in_medebewoners | input | encoded | input -> a fact the scenario states | *a medebewoners_item* is in medebewoners |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#kinderen_gegevens_geboortedatum | input | encoded | input -> a fact the scenario states | the kinderen gegevens geboortedatum of *a kinderen_gegevens_item* is *a date* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#land_verblijf | input | encoded | input -> a fact the scenario states | the land verblijf is *a text* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#levensverwachting_65 | input | encoded | input -> a fact the scenario states | the levensverwachting 65 is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the loon uit dienstbetrekking is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#nationaliteit | input | encoded | input -> a fact the scenario states | the nationaliteit is *a text* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#onroerend_goed | input | encoded | input -> a fact the scenario states | the onroerend goed is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_beleggingen | input | encoded | input -> a fact the scenario states | the partner beleggingen is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_box1_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the partner box1 inkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_box2_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the partner box2 inkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_box3_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the partner box3 inkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_bsn | input | encoded | input -> a fact the scenario states | the partner bsn is *a text* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the partner buitenlands inkomen is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_eigen_woning | input | encoded | input -> a fact the scenario states | the partner eigen woning is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_geboortedatum | input | encoded | input -> a fact the scenario states | the partner geboortedatum is *a date* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the partner loon uit dienstbetrekking is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_onroerend_goed | input | encoded | input -> a fact the scenario states | the partner onroerend goed is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_reguliere_voordelen | input | encoded | input -> a fact the scenario states | the partner reguliere voordelen is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the partner resultaat overige werkzaamheden is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_schulden | input | encoded | input -> a fact the scenario states | the partner schulden is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_spaargeld | input | encoded | input -> a fact the scenario states | the partner spaargeld is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the partner uitkeringen en pensioenen is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the partner vervreemdingsvoordelen is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partner_winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the partner winst uit onderneming is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#partnerschap_type | input | encoded | input -> a fact the scenario states | the partnerschap type is *a text* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#persoonsgebonden_aftrek | input | encoded | input -> a fact the scenario states | the persoonsgebonden aftrek is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#reguliere_voordelen | input | encoded | input -> a fact the scenario states | the reguliere voordelen is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the resultaat overige werkzaamheden is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#schulden | input | encoded | input -> a fact the scenario states | the schulden is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#spaargeld | input | encoded | input -> a fact the scenario states | the spaargeld is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#totale_belastingschuld_in_eurocent | input | encoded | input -> a fact the scenario states | the totale belastingschuld in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#totale_heffingskortingen_in_eurocent | input | encoded | input -> a fact the scenario states | the totale heffingskortingen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the uitkeringen en pensioenen is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the vervreemdingsvoordelen is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#verwachting_65 | input | encoded | input -> a fact the scenario states | the verwachting 65 is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#wet_brp_heeft_partner | input | encoded | input -> a fact the scenario states | the rule wet brp heeft partner holds |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#wet_brp_leeftijd | input | encoded | input -> a fact the scenario states | the wet brp leeftijd is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#wet_inkomstenbelasting_box1_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting box1 inkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#wet_inkomstenbelasting_box2_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting box2 inkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#wet_inkomstenbelasting_partner_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting partner inkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the winst uit onderneming is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#wet_inkomstenbelasting_toetsingsinkomen_inkomen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet inkomstenbelasting toetsingsinkomen inkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting/toetsingsinkomen#wet_inkomstenbelasting_toetsingsinkomen_partner_inkomen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet inkomstenbelasting toetsingsinkomen partner inkomen in eurocent is *a number* |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Berekening_inkomstenbelasting_voor_alleenstaande_met_inkomen_uit_verschillende_boxen | q_belastbaar_inkomen_in_eurocent | pass |  |
| Berekening_inkomstenbelasting_voor_alleenstaande_met_inkomen_uit_verschillende_boxen | q_box3_inkomen_in_eurocent | pass |  |
| Berekening_inkomstenbelasting_voor_alleenstaande_met_inkomen_uit_verschillende_boxen | q_totale_belastingschuld_in_eurocent | pass |  |
| Berekening_inkomstenbelasting_voor_alleenstaande_met_inkomen_uit_verschillende_boxen | q_wet_inkomstenbelasting_box1_inkomen_in_eurocent | pass |  |
| Berekening_inkomstenbelasting_voor_alleenstaande_met_inkomen_uit_verschillende_boxen | q_wet_inkomstenbelasting_box2_inkomen_in_eurocent | pass |  |
| Berekening_inkomstenbelasting_voor_gepensioneerde_met_AOW | q_box3_inkomen_in_eurocent | pass |  |
| Berekening_inkomstenbelasting_voor_gepensioneerde_met_AOW | q_totale_belastingschuld_in_eurocent | pass |  |
| Berekening_inkomstenbelasting_voor_gepensioneerde_met_AOW | q_wet_inkomstenbelasting_box1_inkomen_in_eurocent | pass |  |
| Berekening_inkomstenbelasting_voor_gepensioneerde_met_AOW | q_wet_inkomstenbelasting_box2_inkomen_in_eurocent | pass |  |
| Berekening_inkomstenbelasting_voor_werkende_ouder_met_heffingskortingen | q_box3_inkomen_in_eurocent | pass |  |
| Berekening_inkomstenbelasting_voor_werkende_ouder_met_heffingskortingen | q_totale_belastingschuld_in_eurocent | pass |  |
| Berekening_inkomstenbelasting_voor_werkende_ouder_met_heffingskortingen | q_totale_heffingskortingen_in_eurocent | pass |  |
| Berekening_inkomstenbelasting_voor_werkende_ouder_met_heffingskortingen | q_wet_inkomstenbelasting_box1_inkomen_in_eurocent | pass |  |
| Berekening_inkomstenbelasting_voor_werkende_ouder_met_heffingskortingen | q_wet_inkomstenbelasting_box2_inkomen_in_eurocent | pass |  |
| Berekening_box_3_partnerinkomen_zonder_dubbele_heffingsvrije_voet | q_box3_inkomen_in_eurocent | pass |  |
| Berekening_box_3_partnerinkomen_zonder_dubbele_heffingsvrije_voet | q_partner_box3_inkomen_in_eurocent | pass |  |
| Berekening_box_3_partnerinkomen_zonder_dubbele_heffingsvrije_voet | q_wet_inkomstenbelasting_partner_inkomen_in_eurocent | pass |  |


## Coverage of the law's feature files

The law's feature files state 17 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 17 (17 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 17 |
