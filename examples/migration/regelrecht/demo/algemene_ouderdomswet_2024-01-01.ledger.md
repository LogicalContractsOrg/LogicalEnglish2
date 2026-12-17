# Migration ledger: rr_algemene_ouderdomswet

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/algemene_ouderdomswet.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 91 |
| approximated | 0 |
| residue | 0 |
| **total** | 91 |

Fidelity: **6 of 6** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:algemene_ouderdomswet#adres | input | encoded | input -> a fact the scenario states | the adres is *a text* |  |
| rr:algemene_ouderdomswet#adres_huisnummer | input | encoded | input -> a fact the scenario states | the adres huisnummer is *a text* |  |
| rr:algemene_ouderdomswet#adres_postcode | input | encoded | input -> a fact the scenario states | the adres postcode is *a text* |  |
| rr:algemene_ouderdomswet#adres_straat | input | encoded | input -> a fact the scenario states | the adres straat is *a text* |  |
| rr:algemene_ouderdomswet#adres_type | input | encoded | input -> a fact the scenario states | the adres type is *a text* |  |
| rr:algemene_ouderdomswet#adres_woonplaats | input | encoded | input -> a fact the scenario states | the adres woonplaats is *a text* |  |
| rr:algemene_ouderdomswet#algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd | input | encoded | input -> a fact the scenario states | the algemene ouderdomswet leeftijdsbepaling pensioenleeftijd is *a number* |  |
| rr:algemene_ouderdomswet#beleggingen | input | encoded | input -> a fact the scenario states | the beleggingen is *a number* |  |
| rr:algemene_ouderdomswet#bsn | input | encoded | input -> a fact the scenario states | the bsn is *a text* |  |
| rr:algemene_ouderdomswet#buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the buitenlands inkomen is *a number* |  |
| rr:algemene_ouderdomswet#dienstverbandperiodes_end_date | input | encoded | input -> a fact the scenario states | the dienstverbandperiodes end date of *a dienstverbandperiodes_item* is *a text* |  |
| rr:algemene_ouderdomswet#dienstverbandperiodes_start_date | input | encoded | input -> a fact the scenario states | the dienstverbandperiodes start date of *a dienstverbandperiodes_item* is *a date* |  |
| rr:algemene_ouderdomswet#eigen_woning | input | encoded | input -> a fact the scenario states | the eigen woning is *a number* |  |
| rr:algemene_ouderdomswet#geboortedatum | input | encoded | input -> a fact the scenario states | the geboortedatum is *a date* |  |
| rr:algemene_ouderdomswet#heeft_kinderen_onder_12 | input | encoded | input -> a fact the scenario states | the rule heeft kinderen onder 12 holds |  |
| rr:algemene_ouderdomswet#is_in_dienstverbandperiodes | input | encoded | input -> a fact the scenario states | *a dienstverbandperiodes_item* is in dienstverbandperiodes |  |
| rr:algemene_ouderdomswet#is_in_kinderen_gegevens | input | encoded | input -> a fact the scenario states | *a kinderen_gegevens_item* is in kinderen gegevens |  |
| rr:algemene_ouderdomswet#is_in_medebewoners | input | encoded | input -> a fact the scenario states | *a medebewoners_item* is in medebewoners |  |
| rr:algemene_ouderdomswet#is_in_uitkeringsperiodes | input | encoded | input -> a fact the scenario states | *an uitkeringsperiodes_item* is in uitkeringsperiodes |  |
| rr:algemene_ouderdomswet#kinderen_gegevens_geboortedatum | input | encoded | input -> a fact the scenario states | the kinderen gegevens geboortedatum of *a kinderen_gegevens_item* is *a date* |  |
| rr:algemene_ouderdomswet#land_verblijf | input | encoded | input -> a fact the scenario states | the land verblijf is *a text* |  |
| rr:algemene_ouderdomswet#levensverwachting_65 | input | encoded | input -> a fact the scenario states | the levensverwachting 65 is *a number* |  |
| rr:algemene_ouderdomswet#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the loon uit dienstbetrekking is *a number* |  |
| rr:algemene_ouderdomswet#nationaliteit | input | encoded | input -> a fact the scenario states | the nationaliteit is *a text* |  |
| rr:algemene_ouderdomswet#onroerend_goed | input | encoded | input -> a fact the scenario states | the onroerend goed is *a number* |  |
| rr:algemene_ouderdomswet#partner_beleggingen | input | encoded | input -> a fact the scenario states | the partner beleggingen is *a number* |  |
| rr:algemene_ouderdomswet#partner_bsn | input | encoded | input -> a fact the scenario states | the partner bsn is *a text* |  |
| rr:algemene_ouderdomswet#partner_buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the partner buitenlands inkomen is *a number* |  |
| rr:algemene_ouderdomswet#partner_eigen_woning | input | encoded | input -> a fact the scenario states | the partner eigen woning is *a number* |  |
| rr:algemene_ouderdomswet#partner_geboortedatum | input | encoded | input -> a fact the scenario states | the partner geboortedatum is *a date* |  |
| rr:algemene_ouderdomswet#partner_loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the partner loon uit dienstbetrekking is *a number* |  |
| rr:algemene_ouderdomswet#partner_onroerend_goed | input | encoded | input -> a fact the scenario states | the partner onroerend goed is *a number* |  |
| rr:algemene_ouderdomswet#partner_reguliere_voordelen | input | encoded | input -> a fact the scenario states | the partner reguliere voordelen is *a number* |  |
| rr:algemene_ouderdomswet#partner_resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the partner resultaat overige werkzaamheden is *a number* |  |
| rr:algemene_ouderdomswet#partner_schulden | input | encoded | input -> a fact the scenario states | the partner schulden is *a number* |  |
| rr:algemene_ouderdomswet#partner_spaargeld | input | encoded | input -> a fact the scenario states | the partner spaargeld is *a number* |  |
| rr:algemene_ouderdomswet#partner_uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the partner uitkeringen en pensioenen is *a number* |  |
| rr:algemene_ouderdomswet#partner_vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the partner vervreemdingsvoordelen is *a number* |  |
| rr:algemene_ouderdomswet#partner_winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the partner winst uit onderneming is *a number* |  |
| rr:algemene_ouderdomswet#partnerschap_type | input | encoded | input -> a fact the scenario states | the partnerschap type is *a text* |  |
| rr:algemene_ouderdomswet#persoonsgebonden_aftrek | input | encoded | input -> a fact the scenario states | the persoonsgebonden aftrek is *a number* |  |
| rr:algemene_ouderdomswet#reguliere_voordelen | input | encoded | input -> a fact the scenario states | the reguliere voordelen is *a number* |  |
| rr:algemene_ouderdomswet#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the resultaat overige werkzaamheden is *a number* |  |
| rr:algemene_ouderdomswet#schulden | input | encoded | input -> a fact the scenario states | the schulden is *a number* |  |
| rr:algemene_ouderdomswet#spaargeld | input | encoded | input -> a fact the scenario states | the spaargeld is *a number* |  |
| rr:algemene_ouderdomswet#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the uitkeringen en pensioenen is *a number* |  |
| rr:algemene_ouderdomswet#uitkeringsperiodes_end_date | input | encoded | input -> a fact the scenario states | the uitkeringsperiodes end date of *an uitkeringsperiodes_item* is *a text* |  |
| rr:algemene_ouderdomswet#uitkeringsperiodes_start_date | input | encoded | input -> a fact the scenario states | the uitkeringsperiodes start date of *an uitkeringsperiodes_item* is *a date* |  |
| rr:algemene_ouderdomswet#vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the vervreemdingsvoordelen is *a number* |  |
| rr:algemene_ouderdomswet#verwachting_65 | input | encoded | input -> a fact the scenario states | the verwachting 65 is *a number* |  |
| rr:algemene_ouderdomswet#verzekerde_jaren | input | encoded | input -> a fact the scenario states | the verzekerde jaren is *a number* |  |
| rr:algemene_ouderdomswet#wet_brp_heeft_partner | input | encoded | input -> a fact the scenario states | the rule wet brp heeft partner holds |  |
| rr:algemene_ouderdomswet#wet_brp_leeftijd | input | encoded | input -> a fact the scenario states | the wet brp leeftijd is *a number* |  |
| rr:algemene_ouderdomswet#wet_inkomstenbelasting_partner_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting partner inkomen in eurocent is *a number* |  |
| rr:algemene_ouderdomswet#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the winst uit onderneming is *a number* |  |
| rr:algemene_ouderdomswet#woonperiodes | input | encoded | input -> a fact the scenario states | the woonperiodes is *a number* |  |
| rr:algemene_ouderdomswet#basisbedrag_alleenstaand | derived | encoded | derived value -> a rule, the formula's names as conditions | the basisbedrag alleenstaand is *a number* |  |
| rr:algemene_ouderdomswet#basisbedrag_gedeeld | derived | encoded | derived value -> a rule, the formula's names as conditions | the basisbedrag gedeeld is *a number* |  |
| rr:algemene_ouderdomswet#inkomensgrens_partner | derived | encoded | derived value -> a rule, the formula's names as conditions | the inkomensgrens partner is *a number* |  |
| rr:algemene_ouderdomswet#jaren_voor_volledig_pensioen | derived | encoded | derived value -> a rule, the formula's names as conditions | the jaren voor volledig pensioen is *a number* |  |
| rr:algemene_ouderdomswet#kortingsdeler | derived | encoded | derived value -> a rule, the formula's names as conditions | the kortingsdeler is *a number* |  |
| rr:algemene_ouderdomswet#partner_toeslag_maximum | derived | encoded | derived value -> a rule, the formula's names as conditions | the partner toeslag maximum is *a number* |  |
| rr:algemene_ouderdomswet#algemene_ouderdomswet_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence | the rule algemene ouderdomswet voldoet aan voorwaarden holds |  |
| rr:algemene_ouderdomswet#algemene_ouderdomswet_is_gerechtigd | derived | encoded | derived judgment -> a rule concluding a sentence | the rule algemene ouderdomswet is gerechtigd holds |  |
| rr:algemene_ouderdomswet#algemene_ouderdomswet_basisbedrag_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the algemene ouderdomswet basisbedrag in eurocent is *a number* |  |
| rr:algemene_ouderdomswet#opbouwpercentage | derived | encoded | derived value -> a rule, the formula's names as conditions | the opbouwpercentage is *a number* |  |
| rr:algemene_ouderdomswet#pensioenbedrag_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the pensioenbedrag in eurocent is *a number* |  |
| rr:algemene_ouderdomswet#referentiedatum | derived | encoded | derived value -> a rule, the formula's names as conditions | the referentiedatum is *a date* |  |
| rr:algemene_ouderdomswet#geboortedatum_for_partner_bsn | input | encoded | input -> a fact the scenario states | the geboortedatum for partner bsn is *a date* |  |
| rr:algemene_ouderdomswet#wet_brp_leeftijd_for_partner_bsn | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet brp leeftijd for partner bsn is *a number* |  |
| rr:algemene_ouderdomswet#algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd_for_partner_geboortedatum | derived | encoded | derived value -> a rule, the formula's names as conditions | the algemene ouderdomswet leeftijdsbepaling pensioenleeftijd for partner geboortedatum is *a number* |  |
| input basis_pensioenleeftijd | input | encoded | a name no rule defines -> a fact the scenario states | the basis pensioenleeftijd is *a value* |  |
| input verhoging_2013 | input | encoded | a name no rule defines -> a fact the scenario states | the verhoging 2013 is *a value* |  |
| input verhoging_2014 | input | encoded | a name no rule defines -> a fact the scenario states | the verhoging 2014 is *a value* |  |
| input verhoging_2015 | input | encoded | a name no rule defines -> a fact the scenario states | the verhoging 2015 is *a value* |  |
| input verhoging_2016 | input | encoded | a name no rule defines -> a fact the scenario states | the verhoging 2016 is *a value* |  |
| input verhoging_2017 | input | encoded | a name no rule defines -> a fact the scenario states | the verhoging 2017 is *a value* |  |
| input verhoging_2018 | input | encoded | a name no rule defines -> a fact the scenario states | the verhoging 2018 is *a value* |  |
| input verhoging_2019 | input | encoded | a name no rule defines -> a fact the scenario states | the verhoging 2019 is *a value* |  |
| input verhoging_2020 | input | encoded | a name no rule defines -> a fact the scenario states | the verhoging 2020 is *a value* |  |
| input verhoging_2021 | input | encoded | a name no rule defines -> a fact the scenario states | the verhoging 2021 is *a value* |  |
| input verhoging_2022 | input | encoded | a name no rule defines -> a fact the scenario states | the verhoging 2022 is *a value* |  |
| input verhoging_2023 | input | encoded | a name no rule defines -> a fact the scenario states | the verhoging 2023 is *a value* |  |
| input verhoging_2024 | input | encoded | a name no rule defines -> a fact the scenario states | the verhoging 2024 is *a value* |  |
| input verhoging_2025 | input | encoded | a name no rule defines -> a fact the scenario states | the verhoging 2025 is *a value* |  |
| input pensioenleeftijd_voorafgaand_jaar | input | encoded | a name no rule defines -> a fact the scenario states | the pensioenleeftijd voorafgaand jaar is *a value* |  |
| input verhouding_levensverwachting | input | encoded | a name no rule defines -> a fact the scenario states | the verhouding levensverwachting is *a value* |  |
| input levensverwachting_constante | input | encoded | a name no rule defines -> a fact the scenario states | the levensverwachting constante is *a value* |  |
| input pensioenleeftijd_constante | input | encoded | a name no rule defines -> a fact the scenario states | the pensioenleeftijd constante is *a value* |  |
| input verhogingsdrempel | input | encoded | a name no rule defines -> a fact the scenario states | the verhogingsdrempel is *a value* |  |
| input verhoging_bij_overschrijding | input | encoded | a name no rule defines -> a fact the scenario states | the verhoging bij overschrijding is *a value* |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Persoon_met_gemengde_verzekeringsjaren_ontvangt_gedeeltelijk_pensioen | q_algemene_ouderdomswet_voldoet_aan_voorwaarden | pass |  |
| Persoon_met_gemengde_verzekeringsjaren_ontvangt_gedeeltelijk_pensioen | q_pensioenbedrag_in_eurocent | pass |  |
| Persoon_met_volledige_opbouw_ontvangt_volledig_pensioen | q_pensioenbedrag_in_eurocent | pass |  |
| Persoon_met_partner_ontvangt_lager_basisbedrag | q_pensioenbedrag_in_eurocent | pass |  |
| Te_jonge_persoon_is_nog_niet_AOW_gerechtigd | q_algemene_ouderdomswet_voldoet_aan_voorwaarden | pass |  |
| Partner_onder_AOW_leeftijd_geeft_recht_op_toeslag | q_pensioenbedrag_in_eurocent | pass |  |


## Coverage of the law's feature files

The law's feature files state 6 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 6 (6 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 6 |
