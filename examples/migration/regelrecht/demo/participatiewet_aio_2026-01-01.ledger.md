# Migration ledger: rr_participatiewet_aio

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/participatiewet/aio.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 71 |
| approximated | 1 |
| residue | 0 |
| **total** | 72 |

Fidelity: **5 of 5** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:participatiewet/aio#adres | input | encoded | input -> a fact the scenario states | the adres is *a text* |  |
| rr:participatiewet/aio#adres_huisnummer | input | encoded | input -> a fact the scenario states | the adres huisnummer is *a text* |  |
| rr:participatiewet/aio#adres_postcode | input | encoded | input -> a fact the scenario states | the adres postcode is *a text* |  |
| rr:participatiewet/aio#adres_straat | input | encoded | input -> a fact the scenario states | the adres straat is *a text* |  |
| rr:participatiewet/aio#adres_type | input | encoded | input -> a fact the scenario states | the adres type is *a text* |  |
| rr:participatiewet/aio#adres_woonplaats | input | encoded | input -> a fact the scenario states | the adres woonplaats is *a text* |  |
| rr:participatiewet/aio#algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd | input | encoded | input -> a fact the scenario states | the algemene ouderdomswet leeftijdsbepaling pensioenleeftijd is *a number* |  |
| rr:participatiewet/aio#beleggingen | input | encoded | input -> a fact the scenario states | the beleggingen is *a number* |  |
| rr:participatiewet/aio#bsn | input | encoded | input -> a fact the scenario states | the bsn is *a text* |  |
| rr:participatiewet/aio#buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the buitenlands inkomen is *a number* |  |
| rr:participatiewet/aio#dienstverbandperiodes_end_date | input | encoded | input -> a fact the scenario states | the dienstverbandperiodes end date of *a dienstverbandperiodes_item* is *a text* |  |
| rr:participatiewet/aio#dienstverbandperiodes_start_date | input | encoded | input -> a fact the scenario states | the dienstverbandperiodes start date of *a dienstverbandperiodes_item* is *a date* |  |
| rr:participatiewet/aio#eigen_woning | input | encoded | input -> a fact the scenario states | the eigen woning is *a number* |  |
| rr:participatiewet/aio#geboortedatum | input | encoded | input -> a fact the scenario states | the geboortedatum is *a date* |  |
| rr:participatiewet/aio#geboortedatum_for_partner_bsn | input | encoded | input -> a fact the scenario states | the geboortedatum for partner bsn is *a date* |  |
| rr:participatiewet/aio#heeft_kinderen_onder_12 | input | encoded | input -> a fact the scenario states | the rule heeft kinderen onder 12 holds |  |
| rr:participatiewet/aio#is_in_dienstverbandperiodes | input | encoded | input -> a fact the scenario states | *a dienstverbandperiodes_item* is in dienstverbandperiodes |  |
| rr:participatiewet/aio#is_in_kinderen_gegevens | input | encoded | input -> a fact the scenario states | *a kinderen_gegevens_item* is in kinderen gegevens |  |
| rr:participatiewet/aio#is_in_medebewoners | input | encoded | input -> a fact the scenario states | *a medebewoners_item* is in medebewoners |  |
| rr:participatiewet/aio#is_in_uitkeringsperiodes | input | encoded | input -> a fact the scenario states | *an uitkeringsperiodes_item* is in uitkeringsperiodes |  |
| rr:participatiewet/aio#kinderen_gegevens_geboortedatum | input | encoded | input -> a fact the scenario states | the kinderen gegevens geboortedatum of *a kinderen_gegevens_item* is *a date* |  |
| rr:participatiewet/aio#land_verblijf | input | encoded | input -> a fact the scenario states | the land verblijf is *a text* |  |
| rr:participatiewet/aio#levensverwachting_65 | input | encoded | input -> a fact the scenario states | the levensverwachting 65 is *a number* |  |
| rr:participatiewet/aio#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the loon uit dienstbetrekking is *a number* |  |
| rr:participatiewet/aio#nationaliteit | input | encoded | input -> a fact the scenario states | the nationaliteit is *a text* |  |
| rr:participatiewet/aio#onroerend_goed | input | encoded | input -> a fact the scenario states | the onroerend goed is *a number* |  |
| rr:participatiewet/aio#partner_beleggingen | input | encoded | input -> a fact the scenario states | the partner beleggingen is *a number* |  |
| rr:participatiewet/aio#partner_bsn | input | encoded | input -> a fact the scenario states | the partner bsn is *a text* |  |
| rr:participatiewet/aio#partner_buitenlands_inkomen | input | encoded | input -> a fact the scenario states | the partner buitenlands inkomen is *a number* |  |
| rr:participatiewet/aio#partner_eigen_woning | input | encoded | input -> a fact the scenario states | the partner eigen woning is *a number* |  |
| rr:participatiewet/aio#partner_geboortedatum | input | encoded | input -> a fact the scenario states | the partner geboortedatum is *a date* |  |
| rr:participatiewet/aio#partner_loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | the partner loon uit dienstbetrekking is *a number* |  |
| rr:participatiewet/aio#partner_onroerend_goed | input | encoded | input -> a fact the scenario states | the partner onroerend goed is *a number* |  |
| rr:participatiewet/aio#partner_reguliere_voordelen | input | encoded | input -> a fact the scenario states | the partner reguliere voordelen is *a number* |  |
| rr:participatiewet/aio#partner_resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the partner resultaat overige werkzaamheden is *a number* |  |
| rr:participatiewet/aio#partner_schulden | input | encoded | input -> a fact the scenario states | the partner schulden is *a number* |  |
| rr:participatiewet/aio#partner_spaargeld | input | encoded | input -> a fact the scenario states | the partner spaargeld is *a number* |  |
| rr:participatiewet/aio#partner_uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the partner uitkeringen en pensioenen is *a number* |  |
| rr:participatiewet/aio#partner_vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the partner vervreemdingsvoordelen is *a number* |  |
| rr:participatiewet/aio#partner_winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the partner winst uit onderneming is *a number* |  |
| rr:participatiewet/aio#partnerschap_type | input | encoded | input -> a fact the scenario states | the partnerschap type is *a text* |  |
| rr:participatiewet/aio#pensioenbedrag_in_eurocent | input | encoded | input -> a fact the scenario states | the pensioenbedrag in eurocent is *a number* |  |
| rr:participatiewet/aio#persoonsgebonden_aftrek | input | encoded | input -> a fact the scenario states | the persoonsgebonden aftrek is *a number* |  |
| rr:participatiewet/aio#reguliere_voordelen | input | encoded | input -> a fact the scenario states | the reguliere voordelen is *a number* |  |
| rr:participatiewet/aio#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | the resultaat overige werkzaamheden is *a number* |  |
| rr:participatiewet/aio#schulden | input | encoded | input -> a fact the scenario states | the schulden is *a number* |  |
| rr:participatiewet/aio#spaargeld | input | encoded | input -> a fact the scenario states | the spaargeld is *a number* |  |
| rr:participatiewet/aio#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | the uitkeringen en pensioenen is *a number* |  |
| rr:participatiewet/aio#uitkeringsperiodes_end_date | input | encoded | input -> a fact the scenario states | the uitkeringsperiodes end date of *an uitkeringsperiodes_item* is *a text* |  |
| rr:participatiewet/aio#uitkeringsperiodes_start_date | input | encoded | input -> a fact the scenario states | the uitkeringsperiodes start date of *an uitkeringsperiodes_item* is *a date* |  |
| rr:participatiewet/aio#vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | the vervreemdingsvoordelen is *a number* |  |
| rr:participatiewet/aio#verwachting_65 | input | encoded | input -> a fact the scenario states | the verwachting 65 is *a number* |  |
| rr:participatiewet/aio#verzekerde_jaren | input | encoded | input -> a fact the scenario states | the verzekerde jaren is *a number* |  |
| rr:participatiewet/aio#wet_brp_heeft_partner | input | encoded | input -> a fact the scenario states | the rule wet brp heeft partner holds |  |
| rr:participatiewet/aio#wet_brp_leeftijd | input | encoded | input -> a fact the scenario states | the wet brp leeftijd is *a number* |  |
| rr:participatiewet/aio#wet_inkomstenbelasting_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting inkomen in eurocent is *a number* |  |
| rr:participatiewet/aio#wet_inkomstenbelasting_partner_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting partner inkomen in eurocent is *a number* |  |
| rr:participatiewet/aio#wet_inkomstenbelasting_vermogen_in_eurocent | input | encoded | input -> a fact the scenario states | the wet inkomstenbelasting vermogen in eurocent is *a number* |  |
| rr:participatiewet/aio#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | the winst uit onderneming is *a number* |  |
| rr:participatiewet/aio#woonperiodes | input | encoded | input -> a fact the scenario states | the woonperiodes is *a number* |  |
| rr:participatiewet/aio#participatiewet_aio_maanden_per_jaar | derived | encoded | derived value -> a rule, the formula's names as conditions | the participatiewet aio maanden per jaar is *a number* |  |
| rr:participatiewet/aio#norm_alleenstaand | derived | encoded | derived value -> a rule, the formula's names as conditions | the norm alleenstaand is *a number* |  |
| rr:participatiewet/aio#participatiewet_aio_norm_gehuwden | derived | encoded | derived value -> a rule, the formula's names as conditions | the participatiewet aio norm gehuwden is *a number* |  |
| rr:participatiewet/aio#participatiewet_aio_vermogensgrens_alleenstaand | derived | encoded | derived value -> a rule, the formula's names as conditions | the participatiewet aio vermogensgrens alleenstaand is *a number* |  |
| rr:participatiewet/aio#vermogensgrens_gehuwden | derived | encoded | derived value -> a rule, the formula's names as conditions | the vermogensgrens gehuwden is *a number* |  |
| rr:participatiewet/aio#participatiewet_aio_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence | the rule participatiewet aio voldoet aan voorwaarden holds |  |
| rr:participatiewet/aio#participatiewet_aio_is_gerechtigd | derived | encoded | derived judgment -> a rule concluding a sentence | the rule participatiewet aio is gerechtigd holds |  |
| rr:participatiewet/aio#sociaal_minimum_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the sociaal minimum in eurocent is *a number* |  |
| rr:participatiewet/aio#totaal_inkomen_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the totaal inkomen in eurocent is *a number* |  |
| rr:participatiewet/aio#aio_aanvulling_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the aio aanvulling in eurocent is *a number* |  |
| rr:participatiewet/aio#referentiedatum | derived | encoded | derived value -> a rule, the formula's names as conditions | the referentiedatum is *a date* |  |
| article 47a: inkomensvrijlating art. 33 lid 5 op het inkomen van een AOW- of Anw-gerechtigde bij de AIO-berekening | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | De tekst van art. 33 Participatiewet staat niet in dit bestand en niet in corpus/regulation, dus de hoogte van de vrijlating volgt niet uit een wettekst in de corpus. |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Alleenstaande_met_volledige_AOW_en_geen_ander_inkomen_heeft_geen_aanvulling_nodig | q_aio_aanvulling_in_eurocent | pass |  |
| Alleenstaande_met_volledige_AOW_en_geen_ander_inkomen_heeft_geen_aanvulling_nodig | q_participatiewet_aio_is_gerechtigd | pass |  |
| Alleenstaande_met_volledige_AOW_en_geen_ander_inkomen_heeft_geen_aanvulling_nodig | q_participatiewet_aio_voldoet_aan_voorwaarden | pass |  |
| Alleenstaande_met_volledige_AOW_en_geen_ander_inkomen_heeft_geen_aanvulling_nodig | q_sociaal_minimum_in_eurocent | pass |  |
| Alleenstaande_met_volledige_AOW_en_geen_ander_inkomen_heeft_geen_aanvulling_nodig | q_totaal_inkomen_in_eurocent | pass |  |


## Coverage of the law's feature files

The law's feature files state 5 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 5 (5 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 5 |
