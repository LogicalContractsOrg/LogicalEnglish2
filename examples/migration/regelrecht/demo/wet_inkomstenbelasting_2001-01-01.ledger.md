# Migration ledger: rr_wet_inkomstenbelasting

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_inkomstenbelasting.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 108 |
| approximated | 0 |
| residue | 0 |
| **total** | 108 |

Fidelity: **17 of 17** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_inkomstenbelasting#adres | input | encoded | input -> a fact the scenario states | the adres is *a text* |  |
| rr:wet_inkomstenbelasting#adres_huisnummer | input | encoded | input -> a fact the scenario states | the adres huisnummer is *a text* |  |
| rr:wet_inkomstenbelasting#adres_postcode | input | encoded | input -> a fact the scenario states | the adres postcode is *a text* |  |
| rr:wet_inkomstenbelasting#adres_straat | input | encoded | input -> a fact the scenario states | the adres straat is *a text* |  |
| rr:wet_inkomstenbelasting#adres_type | input | encoded | input -> a fact the scenario states | the adres type is *a text* |  |
| rr:wet_inkomstenbelasting#adres_woonplaats | input | encoded | input -> a fact the scenario states | the adres woonplaats is *a text* |  |
| rr:wet_inkomstenbelasting#algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd | input | encoded | input -> a fact the scenario states | the algemene ouderdomswet leeftijdsbepaling pensioenleeftijd is *a number* |  |
| rr:wet_inkomstenbelasting#beleggingen | input | encoded | input -> a fact the scenario states | the beleggingen is *a number* |  |
| rr:wet_inkomstenbelasting#bsn | input | encoded | input -> a fact the scenario states | the bsn is *a text* |  |
| rr:wet_inkomstenbelasting#buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the buitenlands inkomen is *a number* |  |
| rr:wet_inkomstenbelasting#eigen_woning | input | encoded | input -> a fact the scenario states | the eigen woning is *a number* |  |
| rr:wet_inkomstenbelasting#geboortedatum | input | encoded | input -> a fact the scenario states | the geboortedatum is *a date* |  |
| rr:wet_inkomstenbelasting#heeft_kinderen_onder_12 | input | encoded | input -> a fact the scenario states | the rule heeft kinderen onder 12 holds |  |
| rr:wet_inkomstenbelasting#is_in_kinderen_gegevens | input | encoded | input -> a fact the scenario states | *a kinderen_gegevens_item* is in kinderen gegevens |  |
| rr:wet_inkomstenbelasting#is_in_medebewoners | input | encoded | input -> a fact the scenario states | *a medebewoners_item* is in medebewoners |  |
| rr:wet_inkomstenbelasting#kinderen_gegevens_geboortedatum | input | encoded | input -> a fact the scenario states | the kinderen gegevens geboortedatum of *a kinderen_gegevens_item* is *a date* |  |
| rr:wet_inkomstenbelasting#land_verblijf | input | encoded | input -> a fact the scenario states | the land verblijf is *a text* |  |
| rr:wet_inkomstenbelasting#levensverwachting_65 | input | encoded | input -> a fact the scenario states | the levensverwachting 65 is *a number* |  |
| rr:wet_inkomstenbelasting#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the loon uit dienstbetrekking is *a number* |  |
| rr:wet_inkomstenbelasting#nationaliteit | input | encoded | input -> a fact the scenario states | the nationaliteit is *a text* |  |
| rr:wet_inkomstenbelasting#onroerend_goed | input | encoded | input -> a fact the scenario states | the onroerend goed is *a number* |  |
| rr:wet_inkomstenbelasting#partner_beleggingen | input | encoded | input -> a fact the scenario states | the partner beleggingen is *a number* |  |
| rr:wet_inkomstenbelasting#partner_bsn | input | encoded | input -> a fact the scenario states | the partner bsn is *a text* |  |
| rr:wet_inkomstenbelasting#partner_buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the partner buitenlands inkomen is *a number* |  |
| rr:wet_inkomstenbelasting#partner_eigen_woning | input | encoded | input -> a fact the scenario states | the partner eigen woning is *a number* |  |
| rr:wet_inkomstenbelasting#partner_geboortedatum | input | encoded | input -> a fact the scenario states | the partner geboortedatum is *a date* |  |
| rr:wet_inkomstenbelasting#partner_loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the partner loon uit dienstbetrekking is *a number* |  |
| rr:wet_inkomstenbelasting#partner_onroerend_goed | input | encoded | input -> a fact the scenario states | the partner onroerend goed is *a number* |  |
| rr:wet_inkomstenbelasting#partner_reguliere_voordelen | input | encoded | input -> a fact the scenario states | the partner reguliere voordelen is *a number* |  |
| rr:wet_inkomstenbelasting#partner_resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the partner resultaat overige werkzaamheden is *a number* |  |
| rr:wet_inkomstenbelasting#partner_schulden | input | encoded | input -> a fact the scenario states | the partner schulden is *a number* |  |
| rr:wet_inkomstenbelasting#partner_spaargeld | input | encoded | input -> a fact the scenario states | the partner spaargeld is *a number* |  |
| rr:wet_inkomstenbelasting#partner_uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the partner uitkeringen en pensioenen is *a number* |  |
| rr:wet_inkomstenbelasting#partner_vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the partner vervreemdingsvoordelen is *a number* |  |
| rr:wet_inkomstenbelasting#partner_winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the partner winst uit onderneming is *a number* |  |
| rr:wet_inkomstenbelasting#partnerschap_type | input | encoded | input -> a fact the scenario states | the partnerschap type is *a text* |  |
| rr:wet_inkomstenbelasting#persoonsgebonden_aftrek | input | encoded | input -> a fact the scenario states | the persoonsgebonden aftrek is *a number* |  |
| rr:wet_inkomstenbelasting#reguliere_voordelen | input | encoded | input -> a fact the scenario states | the reguliere voordelen is *a number* |  |
| rr:wet_inkomstenbelasting#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the resultaat overige werkzaamheden is *a number* |  |
| rr:wet_inkomstenbelasting#schulden | input | encoded | input -> a fact the scenario states | the schulden is *a number* |  |
| rr:wet_inkomstenbelasting#spaargeld | input | encoded | input -> a fact the scenario states | the spaargeld is *a number* |  |
| rr:wet_inkomstenbelasting#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the uitkeringen en pensioenen is *a number* |  |
| rr:wet_inkomstenbelasting#vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the vervreemdingsvoordelen is *a number* |  |
| rr:wet_inkomstenbelasting#verwachting_65 | input | encoded | input -> a fact the scenario states | the verwachting 65 is *a number* |  |
| rr:wet_inkomstenbelasting#wet_brp_heeft_partner | input | encoded | input -> a fact the scenario states | the rule wet brp heeft partner holds |  |
| rr:wet_inkomstenbelasting#wet_brp_leeftijd | input | encoded | input -> a fact the scenario states | the wet brp leeftijd is *a number* |  |
| rr:wet_inkomstenbelasting#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the winst uit onderneming is *a number* |  |
| rr:wet_inkomstenbelasting#algemene_heffingskorting_afbouw | derived | encoded | derived value -> a rule, the formula's names as conditions | the algemene heffingskorting afbouw is *a number* |  |
| rr:wet_inkomstenbelasting#algemene_heffingskorting_afbouw_aow | derived | encoded | derived value -> a rule, the formula's names as conditions | the algemene heffingskorting afbouw aow is *a number* |  |
| rr:wet_inkomstenbelasting#algemene_heffingskorting_afbouw_start | derived | encoded | derived value -> a rule, the formula's names as conditions | the algemene heffingskorting afbouw start is *a number* |  |
| rr:wet_inkomstenbelasting#algemene_heffingskorting_max | derived | encoded | derived value -> a rule, the formula's names as conditions | the algemene heffingskorting max is *a number* |  |
| rr:wet_inkomstenbelasting#algemene_heffingskorting_max_aow | derived | encoded | derived value -> a rule, the formula's names as conditions | the algemene heffingskorting max aow is *a number* |  |
| rr:wet_inkomstenbelasting#algemene_heffingskorting_nulpunt | derived | encoded | derived value -> a rule, the formula's names as conditions | the algemene heffingskorting nulpunt is *a number* |  |
| rr:wet_inkomstenbelasting#arbeidskorting_afbouw | derived | encoded | derived value -> a rule, the formula's names as conditions | the arbeidskorting afbouw is *a number* |  |
| rr:wet_inkomstenbelasting#arbeidskorting_afbouw_aow | derived | encoded | derived value -> a rule, the formula's names as conditions | the arbeidskorting afbouw aow is *a number* |  |
| rr:wet_inkomstenbelasting#arbeidskorting_afbouw_start | derived | encoded | derived value -> a rule, the formula's names as conditions | the arbeidskorting afbouw start is *a number* |  |
| rr:wet_inkomstenbelasting#arbeidskorting_max | derived | encoded | derived value -> a rule, the formula's names as conditions | the arbeidskorting max is *a number* |  |
| rr:wet_inkomstenbelasting#arbeidskorting_max_aow | derived | encoded | derived value -> a rule, the formula's names as conditions | the arbeidskorting max aow is *a number* |  |
| rr:wet_inkomstenbelasting#arbeidskorting_nulpunt | derived | encoded | derived value -> a rule, the formula's names as conditions | the arbeidskorting nulpunt is *a number* |  |
| rr:wet_inkomstenbelasting#box1_schijf1_grens | derived | encoded | derived value -> a rule, the formula's names as conditions | the box1 schijf1 grens is *a number* |  |
| rr:wet_inkomstenbelasting#box1_tarief1 | derived | encoded | derived value -> a rule, the formula's names as conditions | the box1 tarief1 is *a number* |  |
| rr:wet_inkomstenbelasting#box1_tarief1_aow | derived | encoded | derived value -> a rule, the formula's names as conditions | the box1 tarief1 aow is *a number* |  |
| rr:wet_inkomstenbelasting#box1_tarief2 | derived | encoded | derived value -> a rule, the formula's names as conditions | the box1 tarief2 is *a number* |  |
| rr:wet_inkomstenbelasting#box1_tarief2_aow | derived | encoded | derived value -> a rule, the formula's names as conditions | the box1 tarief2 aow is *a number* |  |
| rr:wet_inkomstenbelasting#box2_schijf1_grens | derived | encoded | derived value -> a rule, the formula's names as conditions | the box2 schijf1 grens is *a number* |  |
| rr:wet_inkomstenbelasting#box2_tarief1 | derived | encoded | derived value -> a rule, the formula's names as conditions | the box2 tarief1 is *a number* |  |
| rr:wet_inkomstenbelasting#box2_tarief2 | derived | encoded | derived value -> a rule, the formula's names as conditions | the box2 tarief2 is *a number* |  |
| rr:wet_inkomstenbelasting#box3_belastingtarief | derived | encoded | derived value -> a rule, the formula's names as conditions | the box3 belastingtarief is *a number* |  |
| rr:wet_inkomstenbelasting#box3_forfaitair_rendement | derived | encoded | derived value -> a rule, the formula's names as conditions | the box3 forfaitair rendement is *a number* |  |
| rr:wet_inkomstenbelasting#box3_heffingsvrije_voet_alleenstaand | derived | encoded | derived value -> a rule, the formula's names as conditions | the box3 heffingsvrije voet alleenstaand is *a number* |  |
| rr:wet_inkomstenbelasting#box3_heffingsvrije_voet_partners | derived | encoded | derived value -> a rule, the formula's names as conditions | the box3 heffingsvrije voet partners is *a number* |  |
| rr:wet_inkomstenbelasting#box3_rendement | derived | encoded | derived value -> a rule, the formula's names as conditions | the box3 rendement is *a number* |  |
| rr:wet_inkomstenbelasting#inkomensafhankelijke_combinatiekorting_basis | derived | encoded | derived value -> a rule, the formula's names as conditions | the inkomensafhankelijke combinatiekorting basis is *a number* |  |
| rr:wet_inkomstenbelasting#inkomensafhankelijke_combinatiekorting_max | derived | encoded | derived value -> a rule, the formula's names as conditions | the inkomensafhankelijke combinatiekorting max is *a number* |  |
| rr:wet_inkomstenbelasting#inkomensafhankelijke_combinatiekorting_min_inkomen | derived | encoded | derived value -> a rule, the formula's names as conditions | the inkomensafhankelijke combinatiekorting min inkomen is *a number* |  |
| rr:wet_inkomstenbelasting#inkomensafhankelijke_combinatiekorting_percentage | derived | encoded | derived value -> a rule, the formula's names as conditions | the inkomensafhankelijke combinatiekorting percentage is *a number* |  |
| rr:wet_inkomstenbelasting#wet_inkomstenbelasting_box1_inkomen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet inkomstenbelasting box1 inkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#wet_inkomstenbelasting_box2_inkomen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet inkomstenbelasting box2 inkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#box3_bezittingen | derived | encoded | derived value -> a rule, the formula's names as conditions | the box3 bezittingen is *a number* |  |
| rr:wet_inkomstenbelasting#box3_inkomen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the box3 inkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#belastbaar_inkomen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the belastbaar inkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#box1_inkomen_na_aftrek | derived | encoded | derived value -> a rule, the formula's names as conditions | the box1 inkomen na aftrek is *a number* |  |
| rr:wet_inkomstenbelasting#resterende_aftrek_na_box1 | derived | encoded | derived value -> a rule, the formula's names as conditions | the resterende aftrek na box1 is *a number* |  |
| rr:wet_inkomstenbelasting#box3_inkomen_na_aftrek | derived | encoded | derived value -> a rule, the formula's names as conditions | the box3 inkomen na aftrek is *a number* |  |
| rr:wet_inkomstenbelasting#resterende_aftrek_na_box3 | derived | encoded | derived value -> a rule, the formula's names as conditions | the resterende aftrek na box3 is *a number* |  |
| rr:wet_inkomstenbelasting#box2_inkomen_na_aftrek | derived | encoded | derived value -> a rule, the formula's names as conditions | the box2 inkomen na aftrek is *a number* |  |
| rr:wet_inkomstenbelasting#is_aow_leeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions | the is aow leeftijd is *a number* |  |
| rr:wet_inkomstenbelasting#box1_belasting_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the box1 belasting in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#box2_belasting_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the box2 belasting in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#box3_belasting_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the box3 belasting in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#algemene_heffingskorting_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the algemene heffingskorting in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#arbeidskorting_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the arbeidskorting in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#inkomensafhankelijke_combinatiekorting_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the inkomensafhankelijke combinatiekorting in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#totale_heffingskortingen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the totale heffingskortingen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#totale_belastingschuld_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the totale belastingschuld in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#buitenlands_inkomen | derived | encoded | derived value -> a rule, the formula's names as conditions | the buitenlands inkomen is *a number* |  |
| rr:wet_inkomstenbelasting#wet_inkomstenbelasting_inkomen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet inkomstenbelasting inkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#wet_inkomstenbelasting_vermogen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet inkomstenbelasting vermogen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#partner_box1_inkomen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the partner box1 inkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#partner_box2_inkomen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the partner box2 inkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#partner_box3_inkomen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the partner box3 inkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#partner_buitenlands_inkomen | derived | encoded | derived value -> a rule, the formula's names as conditions | the partner buitenlands inkomen is *a number* |  |
| rr:wet_inkomstenbelasting#wet_inkomstenbelasting_partner_inkomen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet inkomstenbelasting partner inkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#gezamenlijk_vermogen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the gezamenlijk vermogen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#bezittingen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the bezittingen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#bedrijfsinkomen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the bedrijfsinkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#maandelijks_inkomen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the maandelijks inkomen in eurocent is *a number* |  |
| rr:wet_inkomstenbelasting#referentiedatum | derived | encoded | derived value -> a rule, the formula's names as conditions | the referentiedatum is *a date* |  |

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
