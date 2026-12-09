# Migration ledger: rr_participatiewet_aio

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/participatiewet/aio.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 64 |
| approximated | 4 |
| residue | 0 |
| **total** | 68 |

Fidelity: **3 of 3** source test expectation(s) reproduced (100%).

**2 further expectation(s) are pending** (it reads residue (verzekerde_jaren of the twin wet_structuur_uitvoeringsorganisatie_werk_en_inkomen_2024-01-01), which the translation does not write): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:participatiewet/aio#adres | input | encoded | input -> a fact the scenario states | rs_adres |  |
| rr:participatiewet/aio#adres_huisnummer | input | encoded | input -> a fact the scenario states | rs_adres_huisnummer |  |
| rr:participatiewet/aio#adres_postcode | input | encoded | input -> a fact the scenario states | rs_adres_postcode |  |
| rr:participatiewet/aio#adres_straat | input | encoded | input -> a fact the scenario states | rs_adres_straat |  |
| rr:participatiewet/aio#adres_type | input | encoded | input -> a fact the scenario states | rs_adres_type |  |
| rr:participatiewet/aio#adres_woonplaats | input | encoded | input -> a fact the scenario states | rs_adres_woonplaats |  |
| rr:participatiewet/aio#algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd | input | encoded | input -> a fact the scenario states | rs_algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd |  |
| rr:participatiewet/aio#beleggingen | input | encoded | input -> a fact the scenario states | rs_beleggingen |  |
| rr:participatiewet/aio#bsn | input | encoded | input -> a fact the scenario states | rs_bsn |  |
| rr:participatiewet/aio#buitenlands_inkomen | input | encoded | input -> a fact the scenario states | rs_buitenlands_inkomen |  |
| rr:participatiewet/aio#eigen_woning | input | encoded | input -> a fact the scenario states | rs_eigen_woning |  |
| rr:participatiewet/aio#geboortedatum | input | encoded | input -> a fact the scenario states | rs_geboortedatum |  |
| rr:participatiewet/aio#heeft_kinderen_onder_12 | input | encoded | input -> a fact the scenario states | rs_heeft_kinderen_onder_12 |  |
| rr:participatiewet/aio#is_in_dienstverbandperiodes | input | encoded | input -> a fact the scenario states | rs_is_in_dienstverbandperiodes |  |
| rr:participatiewet/aio#is_in_kinderen_gegevens | input | encoded | input -> a fact the scenario states | rs_is_in_kinderen_gegevens |  |
| rr:participatiewet/aio#is_in_medebewoners | input | encoded | input -> a fact the scenario states | rs_is_in_medebewoners |  |
| rr:participatiewet/aio#kinderen_gegevens_geboortedatum | input | encoded | input -> a fact the scenario states | rs_kinderen_gegevens_geboortedatum |  |
| rr:participatiewet/aio#land_verblijf | input | encoded | input -> a fact the scenario states | rs_land_verblijf |  |
| rr:participatiewet/aio#levensverwachting_65 | input | encoded | input -> a fact the scenario states | rs_levensverwachting_65 |  |
| rr:participatiewet/aio#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | rs_loon_uit_dienstbetrekking |  |
| rr:participatiewet/aio#nationaliteit | input | encoded | input -> a fact the scenario states | rs_nationaliteit |  |
| rr:participatiewet/aio#onroerend_goed | input | encoded | input -> a fact the scenario states | rs_onroerend_goed |  |
| rr:participatiewet/aio#partner_beleggingen | input | encoded | input -> a fact the scenario states | rs_partner_beleggingen |  |
| rr:participatiewet/aio#partner_bsn | input | encoded | input -> a fact the scenario states | rs_partner_bsn |  |
| rr:participatiewet/aio#partner_buitenlands_inkomen | input | encoded | input -> a fact the scenario states | rs_partner_buitenlands_inkomen |  |
| rr:participatiewet/aio#partner_eigen_woning | input | encoded | input -> a fact the scenario states | rs_partner_eigen_woning |  |
| rr:participatiewet/aio#partner_geboortedatum | input | encoded | input -> a fact the scenario states | rs_partner_geboortedatum |  |
| rr:participatiewet/aio#partner_leeftijd | input | encoded | input -> a fact the scenario states | rs_partner_leeftijd |  |
| rr:participatiewet/aio#partner_loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | rs_partner_loon_uit_dienstbetrekking |  |
| rr:participatiewet/aio#partner_onroerend_goed | input | encoded | input -> a fact the scenario states | rs_partner_onroerend_goed |  |
| rr:participatiewet/aio#partner_pensioenleeftijd | input | encoded | input -> a fact the scenario states | rs_partner_pensioenleeftijd |  |
| rr:participatiewet/aio#partner_reguliere_voordelen | input | encoded | input -> a fact the scenario states | rs_partner_reguliere_voordelen |  |
| rr:participatiewet/aio#partner_resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | rs_partner_resultaat_overige_werkzaamheden |  |
| rr:participatiewet/aio#partner_schulden | input | encoded | input -> a fact the scenario states | rs_partner_schulden |  |
| rr:participatiewet/aio#partner_spaargeld | input | encoded | input -> a fact the scenario states | rs_partner_spaargeld |  |
| rr:participatiewet/aio#partner_uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | rs_partner_uitkeringen_en_pensioenen |  |
| rr:participatiewet/aio#partner_vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | rs_partner_vervreemdingsvoordelen |  |
| rr:participatiewet/aio#partner_winst_uit_onderneming | input | encoded | input -> a fact the scenario states | rs_partner_winst_uit_onderneming |  |
| rr:participatiewet/aio#partnerschap_type | input | encoded | input -> a fact the scenario states | rs_partnerschap_type |  |
| rr:participatiewet/aio#pensioenbedrag_in_eurocent | input | approximated | input -> a fact the scenario states | rs_pensioenbedrag_in_eurocent | it reads residue (verzekerde_jaren of the twin wet_structuur_uitvoeringsorganisatie_werk_en_inkomen_2024-01-01), which the translation does not write |
| rr:participatiewet/aio#persoonsgebonden_aftrek | input | encoded | input -> a fact the scenario states | rs_persoonsgebonden_aftrek |  |
| rr:participatiewet/aio#reguliere_voordelen | input | encoded | input -> a fact the scenario states | rs_reguliere_voordelen |  |
| rr:participatiewet/aio#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | rs_resultaat_overige_werkzaamheden |  |
| rr:participatiewet/aio#schulden | input | encoded | input -> a fact the scenario states | rs_schulden |  |
| rr:participatiewet/aio#spaargeld | input | encoded | input -> a fact the scenario states | rs_spaargeld |  |
| rr:participatiewet/aio#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | rs_uitkeringen_en_pensioenen |  |
| rr:participatiewet/aio#vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | rs_vervreemdingsvoordelen |  |
| rr:participatiewet/aio#verwachting_65 | input | encoded | input -> a fact the scenario states | rs_verwachting_65 |  |
| rr:participatiewet/aio#verzekerde_jaren | input | encoded | input -> a fact the scenario states | rs_verzekerde_jaren |  |
| rr:participatiewet/aio#wet_brp_heeft_partner | input | encoded | input -> a fact the scenario states | rs_wet_brp_heeft_partner |  |
| rr:participatiewet/aio#wet_brp_leeftijd | input | encoded | input -> a fact the scenario states | rs_wet_brp_leeftijd |  |
| rr:participatiewet/aio#wet_inkomstenbelasting_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | rs_wet_inkomstenbelasting_inkomen_in_eurocent |  |
| rr:participatiewet/aio#wet_inkomstenbelasting_partner_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | rs_wet_inkomstenbelasting_partner_inkomen_in_eurocent |  |
| rr:participatiewet/aio#wet_inkomstenbelasting_vermogen_in_eurocent | input | encoded | input -> a fact the scenario states | rs_wet_inkomstenbelasting_vermogen_in_eurocent |  |
| rr:participatiewet/aio#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | rs_winst_uit_onderneming |  |
| rr:participatiewet/aio#woonperiodes | input | encoded | input -> a fact the scenario states | rs_woonperiodes |  |
| rr:participatiewet/aio#participatiewet_aio_maanden_per_jaar | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_participatiewet_aio_maanden_per_jaar |  |
| rr:participatiewet/aio#norm_alleenstaand | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_norm_alleenstaand |  |
| rr:participatiewet/aio#participatiewet_aio_norm_gehuwden | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_participatiewet_aio_norm_gehuwden |  |
| rr:participatiewet/aio#participatiewet_aio_vermogensgrens_alleenstaand | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_participatiewet_aio_vermogensgrens_alleenstaand |  |
| rr:participatiewet/aio#vermogensgrens_gehuwden | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_vermogensgrens_gehuwden |  |
| rr:participatiewet/aio#participatiewet_aio_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_participatiewet_aio_voldoet_aan_voorwaarden |  |
| rr:participatiewet/aio#participatiewet_aio_is_gerechtigd | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_participatiewet_aio_is_gerechtigd |  |
| rr:participatiewet/aio#sociaal_minimum_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_sociaal_minimum_in_eurocent |  |
| rr:participatiewet/aio#totaal_inkomen_in_eurocent | derived | approximated | derived value -> a rule, the formula's names as conditions | rs_totaal_inkomen_in_eurocent | it reads residue (verzekerde_jaren of the twin wet_structuur_uitvoeringsorganisatie_werk_en_inkomen_2024-01-01), which the translation does not write |
| rr:participatiewet/aio#aio_aanvulling_in_eurocent | derived | approximated | derived value -> a rule, the formula's names as conditions | rs_aio_aanvulling_in_eurocent | it reads residue (verzekerde_jaren of the twin wet_structuur_uitvoeringsorganisatie_werk_en_inkomen_2024-01-01), which the translation does not write |
| rr:participatiewet/aio#referentiedatum | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_referentiedatum |  |
| article 47a: inkomensvrijlating art. 33 lid 5 op het inkomen van een AOW- of Anw-gerechtigde bij de AIO-berekening | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | De tekst van art. 33 Participatiewet staat niet in dit bestand en niet in corpus/regulation, dus de hoogte van de vrijlating volgt niet uit een wettekst in de corpus. |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Alleenstaande_met_volledige_AOW_en_geen_ander_inkomen_heeft_geen_aanvulling_nodig | q_participatiewet_aio_is_gerechtigd | pass |  |
| Alleenstaande_met_volledige_AOW_en_geen_ander_inkomen_heeft_geen_aanvulling_nodig | q_participatiewet_aio_voldoet_aan_voorwaarden | pass |  |
| Alleenstaande_met_volledige_AOW_en_geen_ander_inkomen_heeft_geen_aanvulling_nodig | q_sociaal_minimum_in_eurocent | pass |  |


## Coverage of the law's feature files

The law's feature files state 5 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 3 (3 pass, 0 fail) and keeps 2 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 5 |
