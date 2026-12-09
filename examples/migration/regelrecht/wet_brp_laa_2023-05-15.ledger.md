# Migration ledger: rr_wet_brp_laa

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_brp/laa.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 28 |
| approximated | 0 |
| residue | 0 |
| **total** | 28 |

Fidelity: **3 of 3** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_brp/laa#aantal_bewoners | input | encoded | input -> a fact the scenario states | rs_aantal_bewoners |  |
| rr:wet_brp/laa#aantal_onbestelbaar | input | encoded | input -> a fact the scenario states | rs_aantal_onbestelbaar |  |
| rr:wet_brp/laa#adres_huisnummer | input | encoded | input -> a fact the scenario states | rs_adres_huisnummer |  |
| rr:wet_brp/laa#adres_postcode | input | encoded | input -> a fact the scenario states | rs_adres_postcode |  |
| rr:wet_brp/laa#belasting_adres | input | encoded | input -> a fact the scenario states | rs_belasting_adres |  |
| rr:wet_brp/laa#belasting_adres_huisnummer | input | encoded | input -> a fact the scenario states | rs_belasting_adres_huisnummer |  |
| rr:wet_brp/laa#belasting_adres_postcode | input | encoded | input -> a fact the scenario states | rs_belasting_adres_postcode |  |
| rr:wet_brp/laa#is_woonfunctie | input | encoded | input -> a fact the scenario states | rs_is_woonfunctie |  |
| rr:wet_brp/laa#langdurig_afwezig | input | encoded | input -> a fact the scenario states | rs_langdurig_afwezig |  |
| rr:wet_brp/laa#onbestelbaar_retour | input | encoded | input -> a fact the scenario states | rs_onbestelbaar_retour |  |
| rr:wet_brp/laa#toeslag_adres | input | encoded | input -> a fact the scenario states | rs_toeslag_adres |  |
| rr:wet_brp/laa#toeslag_adres_huisnummer | input | encoded | input -> a fact the scenario states | rs_toeslag_adres_huisnummer |  |
| rr:wet_brp/laa#toeslag_adres_postcode | input | encoded | input -> a fact the scenario states | rs_toeslag_adres_postcode |  |
| rr:wet_brp/laa#toeslagen_onderzoek | input | encoded | input -> a fact the scenario states | rs_toeslagen_onderzoek |  |
| rr:wet_brp/laa#toeslagen_onderzoek_adres_geverifieerd | input | encoded | input -> a fact the scenario states | rs_toeslagen_onderzoek_adres_geverifieerd |  |
| rr:wet_brp/laa#verblijfsobject_gebruiksdoel | input | encoded | input -> a fact the scenario states | rs_verblijfsobject_gebruiksdoel |  |
| rr:wet_brp/laa#verblijfsobject_oppervlakte | input | encoded | input -> a fact the scenario states | rs_verblijfsobject_oppervlakte |  |
| rr:wet_brp/laa#verblijfsobject_status | input | encoded | input -> a fact the scenario states | rs_verblijfsobject_status |  |
| rr:wet_brp/laa#wet_brp_terugmelding_belastingdienst_heeft_gerede_twijfel_adres | input | encoded | input -> a fact the scenario states | rs_wet_brp_terugmelding_belastingdienst_heeft_gerede_twijfel_adres |  |
| rr:wet_brp/laa#wet_brp_terugmelding_cjib_heeft_gerede_twijfel_adres | input | encoded | input -> a fact the scenario states | rs_wet_brp_terugmelding_cjib_heeft_gerede_twijfel_adres |  |
| rr:wet_brp/laa#wet_brp_terugmelding_toeslagen_heeft_gerede_twijfel_adres | input | encoded | input -> a fact the scenario states | rs_wet_brp_terugmelding_toeslagen_heeft_gerede_twijfel_adres |  |
| rr:wet_brp/laa#hoog_bewoners_drempel | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_hoog_bewoners_drempel |  |
| rr:wet_brp/laa#onderzoekstermijn_maanden | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_onderzoekstermijn_maanden |  |
| rr:wet_brp/laa#reactietermijn_weken | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_reactietermijn_weken |  |
| rr:wet_brp/laa#genereer_signaal | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_genereer_signaal |  |
| rr:wet_brp/laa#signaal_type | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_signaal_type |  |
| rr:wet_brp/laa#reactietermijn_weken | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_reactietermijn_weken |  |
| rr:wet_brp/laa#onderzoekstermijn_maanden | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_onderzoekstermijn_maanden |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Normaal_adres_zonder_meldingen_of_profielen___geen_signaal | q_genereer_signaal | pass |  |
| Hoog_aantal_bewoners_maar_met_woonfunctie___geen_signaal | q_genereer_signaal | pass |  |
| Adres_zonder_woonfunctie_maar_met_laag_aantal_bewoners___geen_signaal | q_genereer_signaal | pass |  |


## Coverage of the law's feature files

The law's feature files state 12 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 3 (3 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 3 |
| not taken: a step the reader does not take | 9 |
