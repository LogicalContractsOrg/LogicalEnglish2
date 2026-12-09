# Migration ledger: rr_pensioenwet

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/pensioenwet.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 34 |
| approximated | 0 |
| residue | 0 |
| **total** | 34 |

Fidelity: **14 of 14** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:pensioenwet#adres | input | encoded | input -> a fact the scenario states | rs_adres |  |
| rr:pensioenwet#adres_huisnummer | input | encoded | input -> a fact the scenario states | rs_adres_huisnummer |  |
| rr:pensioenwet#adres_postcode | input | encoded | input -> a fact the scenario states | rs_adres_postcode |  |
| rr:pensioenwet#adres_straat | input | encoded | input -> a fact the scenario states | rs_adres_straat |  |
| rr:pensioenwet#adres_type | input | encoded | input -> a fact the scenario states | rs_adres_type |  |
| rr:pensioenwet#adres_woonplaats | input | encoded | input -> a fact the scenario states | rs_adres_woonplaats |  |
| rr:pensioenwet#bsn | input | encoded | input -> a fact the scenario states | rs_bsn |  |
| rr:pensioenwet#franchise | input | encoded | input -> a fact the scenario states | rs_franchise |  |
| rr:pensioenwet#geboortedatum | input | encoded | input -> a fact the scenario states | rs_geboortedatum |  |
| rr:pensioenwet#is_in_kinderen_gegevens | input | encoded | input -> a fact the scenario states | rs_is_in_kinderen_gegevens |  |
| rr:pensioenwet#is_in_medebewoners | input | encoded | input -> a fact the scenario states | rs_is_in_medebewoners |  |
| rr:pensioenwet#kinderen_gegevens_geboortedatum | input | encoded | input -> a fact the scenario states | rs_kinderen_gegevens_geboortedatum |  |
| rr:pensioenwet#land_verblijf | input | encoded | input -> a fact the scenario states | rs_land_verblijf |  |
| rr:pensioenwet#nationaliteit | input | encoded | input -> a fact the scenario states | rs_nationaliteit |  |
| rr:pensioenwet#partner_bsn | input | encoded | input -> a fact the scenario states | rs_partner_bsn |  |
| rr:pensioenwet#partner_geboortedatum | input | encoded | input -> a fact the scenario states | rs_partner_geboortedatum |  |
| rr:pensioenwet#partnerschap_type | input | encoded | input -> a fact the scenario states | rs_partnerschap_type |  |
| rr:pensioenwet#pensioen_leeftijd_fonds | input | encoded | input -> a fact the scenario states | rs_pensioen_leeftijd_fonds |  |
| rr:pensioenwet#pensioengevend_loon | input | encoded | input -> a fact the scenario states | rs_pensioengevend_loon |  |
| rr:pensioenwet#pensioenjaren | input | encoded | input -> a fact the scenario states | rs_pensioenjaren |  |
| rr:pensioenwet#pensioenkapitaal | input | encoded | input -> a fact the scenario states | rs_pensioenkapitaal |  |
| rr:pensioenwet#type_regeling | input | encoded | input -> a fact the scenario states | rs_type_regeling |  |
| rr:pensioenwet#wet_brp_leeftijd | input | encoded | input -> a fact the scenario states | rs_wet_brp_leeftijd |  |
| rr:pensioenwet#pensioenwet_maanden_per_jaar | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenwet_maanden_per_jaar |  |
| rr:pensioenwet#omrekenfactor_kapitaal | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_omrekenfactor_kapitaal |  |
| rr:pensioenwet#opbouw_eindloon | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_opbouw_eindloon |  |
| rr:pensioenwet#opbouw_middelloon | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_opbouw_middelloon |  |
| rr:pensioenwet#pensioenwet_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_pensioenwet_voldoet_aan_voorwaarden |  |
| rr:pensioenwet#is_gepensioneerd | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_is_gepensioneerd |  |
| rr:pensioenwet#pensioenkapitaal | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenkapitaal |  |
| rr:pensioenwet#pensioenwet_pensioenleeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioenwet_pensioenleeftijd |  |
| rr:pensioenwet#pensioen_uitkering_bruto_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioen_uitkering_bruto_in_eurocent |  |
| rr:pensioenwet#pensioen_uitkering_maandelijks_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_pensioen_uitkering_maandelijks_in_eurocent |  |
| rr:pensioenwet#referentiedatum | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_referentiedatum |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Gepensioneerde_met_beschikbare_premieregeling | q_is_gepensioneerd | pass |  |
| Gepensioneerde_met_beschikbare_premieregeling | q_pensioen_uitkering_maandelijks_in_eurocent | pass |  |
| Gepensioneerde_met_beschikbare_premieregeling | q_pensioenwet_voldoet_aan_voorwaarden | pass |  |
| Gepensioneerde_met_middelloonregeling | q_is_gepensioneerd | pass |  |
| Gepensioneerde_met_middelloonregeling | q_pensioen_uitkering_maandelijks_in_eurocent | pass |  |
| Gepensioneerde_met_middelloonregeling | q_pensioenwet_voldoet_aan_voorwaarden | pass |  |
| Gepensioneerde_met_eindloonregeling | q_is_gepensioneerd | pass |  |
| Gepensioneerde_met_eindloonregeling | q_pensioen_uitkering_maandelijks_in_eurocent | pass |  |
| Gepensioneerde_met_eindloonregeling | q_pensioenwet_voldoet_aan_voorwaarden | pass |  |
| Persoon_nog_niet_pensioengerechtigd | q_pensioenwet_voldoet_aan_voorwaarden | pass |  |
| Persoon_zonder_pensioenkapitaal | q_pensioenwet_voldoet_aan_voorwaarden | pass |  |
| Vervroegd_pensioen_bij_lagere_pensioenleeftijd | q_pensioen_uitkering_maandelijks_in_eurocent | pass |  |
| Vervroegd_pensioen_bij_lagere_pensioenleeftijd | q_pensioenwet_pensioenleeftijd | pass |  |
| Vervroegd_pensioen_bij_lagere_pensioenleeftijd | q_pensioenwet_voldoet_aan_voorwaarden | pass |  |


## Coverage of the law's feature files

The law's feature files state 15 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 14 (14 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| not written: an output the twin does not compute, or a scenario with no expectation it can state | 1 |
| taken: checked or pending | 14 |
