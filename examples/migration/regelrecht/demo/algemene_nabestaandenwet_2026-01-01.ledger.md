# Migration ledger: rr_algemene_nabestaandenwet

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/algemene_nabestaandenwet.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 59 |
| approximated | 3 |
| residue | 1 |
| **total** | 63 |

Fidelity: **5 of 5** source test expectation(s) reproduced (100%).

**10 further expectation(s) are pending** (it reads residue (heeft_kind_onder_18), which the translation does not write; waits for residue r1): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:algemene_nabestaandenwet#adres | input | encoded | input -> a fact the scenario states | rs_adres |  |
| rr:algemene_nabestaandenwet#adres_huisnummer | input | encoded | input -> a fact the scenario states | rs_adres_huisnummer |  |
| rr:algemene_nabestaandenwet#adres_postcode | input | encoded | input -> a fact the scenario states | rs_adres_postcode |  |
| rr:algemene_nabestaandenwet#adres_straat | input | encoded | input -> a fact the scenario states | rs_adres_straat |  |
| rr:algemene_nabestaandenwet#adres_type | input | encoded | input -> a fact the scenario states | rs_adres_type |  |
| rr:algemene_nabestaandenwet#adres_woonplaats | input | encoded | input -> a fact the scenario states | rs_adres_woonplaats |  |
| rr:algemene_nabestaandenwet#algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd | input | encoded | input -> a fact the scenario states | rs_algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd |  |
| rr:algemene_nabestaandenwet#ao_percentage | input | encoded | input -> a fact the scenario states | rs_ao_percentage |  |
| rr:algemene_nabestaandenwet#beleggingen | input | encoded | input -> a fact the scenario states | rs_beleggingen |  |
| rr:algemene_nabestaandenwet#bsn | input | encoded | input -> a fact the scenario states | rs_bsn |  |
| rr:algemene_nabestaandenwet#buitenlands_inkomen | input | encoded | input -> a fact the scenario states | rs_buitenlands_inkomen |  |
| rr:algemene_nabestaandenwet#eigen_woning | input | encoded | input -> a fact the scenario states | rs_eigen_woning |  |
| rr:algemene_nabestaandenwet#geboortedatum | input | encoded | input -> a fact the scenario states | rs_geboortedatum |  |
| rr:algemene_nabestaandenwet#heeft_kinderen_onder_12 | input | encoded | input -> a fact the scenario states | rs_heeft_kinderen_onder_12 |  |
| rr:algemene_nabestaandenwet#is_in_kinderen_gegevens | input | encoded | input -> a fact the scenario states | rs_is_in_kinderen_gegevens |  |
| rr:algemene_nabestaandenwet#is_in_medebewoners | input | encoded | input -> a fact the scenario states | rs_is_in_medebewoners |  |
| rr:algemene_nabestaandenwet#kinderen_gegevens_geboortedatum | input | encoded | input -> a fact the scenario states | rs_kinderen_gegevens_geboortedatum |  |
| rr:algemene_nabestaandenwet#land_verblijf | input | encoded | input -> a fact the scenario states | rs_land_verblijf |  |
| rr:algemene_nabestaandenwet#levensverwachting_65 | input | encoded | input -> a fact the scenario states | rs_levensverwachting_65 |  |
| rr:algemene_nabestaandenwet#loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | rs_loon_uit_dienstbetrekking |  |
| rr:algemene_nabestaandenwet#nationaliteit | input | encoded | input -> a fact the scenario states | rs_nationaliteit |  |
| rr:algemene_nabestaandenwet#onroerend_goed | input | encoded | input -> a fact the scenario states | rs_onroerend_goed |  |
| rr:algemene_nabestaandenwet#overlijdensdatum_partner | input | encoded | input -> a fact the scenario states | rs_overlijdensdatum_partner |  |
| rr:algemene_nabestaandenwet#partner_beleggingen | input | encoded | input -> a fact the scenario states | rs_partner_beleggingen |  |
| rr:algemene_nabestaandenwet#partner_bsn | input | encoded | input -> a fact the scenario states | rs_partner_bsn |  |
| rr:algemene_nabestaandenwet#partner_buitenlands_inkomen | input | encoded | input -> a fact the scenario states | rs_partner_buitenlands_inkomen |  |
| rr:algemene_nabestaandenwet#partner_eigen_woning | input | encoded | input -> a fact the scenario states | rs_partner_eigen_woning |  |
| rr:algemene_nabestaandenwet#partner_geboortedatum | input | encoded | input -> a fact the scenario states | rs_partner_geboortedatum |  |
| rr:algemene_nabestaandenwet#partner_loon_uit_dienstbetrekking | input | encoded | input -> a fact the scenario states | rs_partner_loon_uit_dienstbetrekking |  |
| rr:algemene_nabestaandenwet#partner_onroerend_goed | input | encoded | input -> a fact the scenario states | rs_partner_onroerend_goed |  |
| rr:algemene_nabestaandenwet#partner_reguliere_voordelen | input | encoded | input -> a fact the scenario states | rs_partner_reguliere_voordelen |  |
| rr:algemene_nabestaandenwet#partner_resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | rs_partner_resultaat_overige_werkzaamheden |  |
| rr:algemene_nabestaandenwet#partner_schulden | input | encoded | input -> a fact the scenario states | rs_partner_schulden |  |
| rr:algemene_nabestaandenwet#partner_spaargeld | input | encoded | input -> a fact the scenario states | rs_partner_spaargeld |  |
| rr:algemene_nabestaandenwet#partner_uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | rs_partner_uitkeringen_en_pensioenen |  |
| rr:algemene_nabestaandenwet#partner_vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | rs_partner_vervreemdingsvoordelen |  |
| rr:algemene_nabestaandenwet#partner_verzekerd | input | encoded | input -> a fact the scenario states | rs_partner_verzekerd |  |
| rr:algemene_nabestaandenwet#partner_winst_uit_onderneming | input | encoded | input -> a fact the scenario states | rs_partner_winst_uit_onderneming |  |
| rr:algemene_nabestaandenwet#partnerschap_type | input | encoded | input -> a fact the scenario states | rs_partnerschap_type |  |
| rr:algemene_nabestaandenwet#persoonsgebonden_aftrek | input | encoded | input -> a fact the scenario states | rs_persoonsgebonden_aftrek |  |
| rr:algemene_nabestaandenwet#reguliere_voordelen | input | encoded | input -> a fact the scenario states | rs_reguliere_voordelen |  |
| rr:algemene_nabestaandenwet#resultaat_overige_werkzaamheden | input | encoded | input -> a fact the scenario states | rs_resultaat_overige_werkzaamheden |  |
| rr:algemene_nabestaandenwet#schulden | input | encoded | input -> a fact the scenario states | rs_schulden |  |
| rr:algemene_nabestaandenwet#spaargeld | input | encoded | input -> a fact the scenario states | rs_spaargeld |  |
| rr:algemene_nabestaandenwet#uitkeringen_en_pensioenen | input | encoded | input -> a fact the scenario states | rs_uitkeringen_en_pensioenen |  |
| rr:algemene_nabestaandenwet#vervreemdingsvoordelen | input | encoded | input -> a fact the scenario states | rs_vervreemdingsvoordelen |  |
| rr:algemene_nabestaandenwet#verwachting_65 | input | encoded | input -> a fact the scenario states | rs_verwachting_65 |  |
| rr:algemene_nabestaandenwet#wet_brp_heeft_partner | input | encoded | input -> a fact the scenario states | rs_wet_brp_heeft_partner |  |
| rr:algemene_nabestaandenwet#wet_brp_leeftijd | input | encoded | input -> a fact the scenario states | rs_wet_brp_leeftijd |  |
| rr:algemene_nabestaandenwet#wet_inkomstenbelasting_inkomen_in_eurocent | input | encoded | input -> a fact the scenario states | rs_wet_inkomstenbelasting_inkomen_in_eurocent |  |
| rr:algemene_nabestaandenwet#winst_uit_onderneming | input | encoded | input -> a fact the scenario states | rs_winst_uit_onderneming |  |
| rr:algemene_nabestaandenwet#ao_drempel | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_ao_drempel |  |
| rr:algemene_nabestaandenwet#bruto_uitkering | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_bruto_uitkering |  |
| rr:algemene_nabestaandenwet#algemene_nabestaandenwet_maanden_per_jaar | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_algemene_nabestaandenwet_maanden_per_jaar |  |
| rr:algemene_nabestaandenwet#vrijlating_maandelijks | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_vrijlating_maandelijks |  |
| rr:algemene_nabestaandenwet#heeft_kind_onder_18 | derived | residue | residue block r1 with the rule's YAML | rs_heeft_kind_onder_18 |  |
| rr:algemene_nabestaandenwet#algemene_nabestaandenwet_voldoet_aan_voorwaarden | derived | approximated | derived judgment -> a rule concluding a sentence | rs_algemene_nabestaandenwet_voldoet_aan_voorwaarden | it reads residue (heeft_kind_onder_18), which the translation does not write |
| rr:algemene_nabestaandenwet#algemene_nabestaandenwet_is_gerechtigd | derived | approximated | derived judgment -> a rule concluding a sentence | rs_algemene_nabestaandenwet_is_gerechtigd | it reads residue (heeft_kind_onder_18), which the translation does not write |
| rr:algemene_nabestaandenwet#bruto_uitkering | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_bruto_uitkering |  |
| rr:algemene_nabestaandenwet#inkomenskorting_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_inkomenskorting_in_eurocent |  |
| rr:algemene_nabestaandenwet#netto_uitkering_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_netto_uitkering_in_eurocent |  |
| rr:algemene_nabestaandenwet#referentiedatum | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_referentiedatum |  |
| article 14: "ongehuwd" en "niet tot het huishouden van een ander behoort" als eisen aan het kind (art. 14 lid 1 onder a) | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | De Wet BRP levert per kind alleen kind_bsn en geboortedatum (zie bindings.yaml "kinderen_gegevens"); er is geen bronveld voor de burgerlijke staat van een kind, en geen bronveld voor de vraag of een kind tot het huishouden van een ander (dan de nabestaande) behoort. De leeftijdstoets (AGE < 18) is wel gemodelleerd (output heeft_kind_onder_18). |

## Residue

- **rr:algemene_nabestaandenwet#heeft_kind_onder_18** (derived) — residue block r1 with the rule's YAML; in the program: rs_heeft_kind_onder_18. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Nabestaande_met_kind_onder_18_jaar_zonder_inkomen | q_inkomenskorting_in_eurocent | pass |  |
| Nabestaande_met_kind_onder_18_jaar_zonder_inkomen | q_netto_uitkering_in_eurocent | pass |  |
| Nabestaande_met_arbeidsongeschiktheid_45__of_meer | q_netto_uitkering_in_eurocent | pass |  |
| Nabestaande_met_inkomen_boven_vrijlating | q_inkomenskorting_in_eurocent | pass |  |
| Nabestaande_met_inkomen_boven_vrijlating | q_netto_uitkering_in_eurocent | pass |  |


## Coverage of the law's feature files

The law's feature files state 16 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 5 (5 pass, 0 fail) and keeps 10 as pending comments.

| what became of an expectation | count |
|---|---|
| not written: an output the twin does not compute, or a scenario with no expectation it can state | 1 |
| taken: checked or pending | 15 |
