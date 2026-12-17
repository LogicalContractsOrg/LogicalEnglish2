# Migration ledger: rr_wet_brp_laa

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_brp/laa.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 28 |
| approximated | 0 |
| residue | 0 |
| **total** | 28 |

Fidelity: **13 of 13** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_brp/laa#aantal_bewoners | input | encoded | input -> a fact the scenario states | the aantal bewoners is *a number* |  |
| rr:wet_brp/laa#aantal_onbestelbaar | input | encoded | input -> a fact the scenario states | the aantal onbestelbaar is *a number* |  |
| rr:wet_brp/laa#adres_huisnummer | input | encoded | input -> a fact the scenario states | the adres huisnummer is *a text* |  |
| rr:wet_brp/laa#adres_postcode | input | encoded | input -> a fact the scenario states | the adres postcode is *a text* |  |
| rr:wet_brp/laa#belasting_adres | input | encoded | input -> a fact the scenario states | the belasting adres is *a text* |  |
| rr:wet_brp/laa#belasting_adres_huisnummer | input | encoded | input -> a fact the scenario states | the belasting adres huisnummer is *a text* |  |
| rr:wet_brp/laa#belasting_adres_postcode | input | encoded | input -> a fact the scenario states | the belasting adres postcode is *a text* |  |
| rr:wet_brp/laa#is_woonfunctie | input | encoded | input -> a fact the scenario states | the case is woonfunctie |  |
| rr:wet_brp/laa#langdurig_afwezig | input | encoded | input -> a fact the scenario states | the langdurig afwezig is *a text* |  |
| rr:wet_brp/laa#onbestelbaar_retour | input | encoded | input -> a fact the scenario states | the onbestelbaar retour is *a text* |  |
| rr:wet_brp/laa#toeslag_adres | input | encoded | input -> a fact the scenario states | the toeslag adres is *a text* |  |
| rr:wet_brp/laa#toeslag_adres_huisnummer | input | encoded | input -> a fact the scenario states | the toeslag adres huisnummer is *a text* |  |
| rr:wet_brp/laa#toeslag_adres_postcode | input | encoded | input -> a fact the scenario states | the toeslag adres postcode is *a text* |  |
| rr:wet_brp/laa#toeslagen_onderzoek | input | encoded | input -> a fact the scenario states | the toeslagen onderzoek is *a text* |  |
| rr:wet_brp/laa#toeslagen_onderzoek_adres_geverifieerd | input | encoded | input -> a fact the scenario states | the toeslagen onderzoek adres geverifieerd is *a text* |  |
| rr:wet_brp/laa#verblijfsobject_gebruiksdoel | input | encoded | input -> a fact the scenario states | the verblijfsobject gebruiksdoel is *a text* |  |
| rr:wet_brp/laa#verblijfsobject_oppervlakte | input | encoded | input -> a fact the scenario states | the verblijfsobject oppervlakte is *a number* |  |
| rr:wet_brp/laa#verblijfsobject_status | input | encoded | input -> a fact the scenario states | the verblijfsobject status is *a text* |  |
| rr:wet_brp/laa#wet_brp_terugmelding_belastingdienst_heeft_gerede_twijfel_adres | input | encoded | input -> a fact the scenario states | the rule wet brp terugmelding belastingdienst heeft gerede twijfel adres holds |  |
| rr:wet_brp/laa#wet_brp_terugmelding_cjib_heeft_gerede_twijfel_adres | input | encoded | input -> a fact the scenario states | the rule wet brp terugmelding cjib heeft gerede twijfel adres holds |  |
| rr:wet_brp/laa#wet_brp_terugmelding_toeslagen_heeft_gerede_twijfel_adres | input | encoded | input -> a fact the scenario states | the rule wet brp terugmelding toeslagen heeft gerede twijfel adres holds |  |
| rr:wet_brp/laa#hoog_bewoners_drempel | derived | encoded | derived value -> a rule, the formula's names as conditions | the hoog bewoners drempel is *a number* |  |
| rr:wet_brp/laa#onderzoekstermijn_maanden | derived | encoded | derived value -> a rule, the formula's names as conditions | the onderzoekstermijn maanden is *a number* |  |
| rr:wet_brp/laa#reactietermijn_weken | derived | encoded | derived value -> a rule, the formula's names as conditions | the reactietermijn weken is *a number* |  |
| rr:wet_brp/laa#genereer_signaal | derived | encoded | derived judgment -> a rule concluding a sentence | the rule genereer signaal holds |  |
| rr:wet_brp/laa#signaal_type | derived | encoded | derived value -> a rule, the formula's names as conditions | the signaal type is *a text* |  |
| rr:wet_brp/laa#reactietermijn_weken | derived | encoded | derived value -> a rule, the formula's names as conditions | the reactietermijn weken is *a number* |  |
| rr:wet_brp/laa#onderzoekstermijn_maanden | derived | encoded | derived value -> a rule, the formula's names as conditions | the onderzoekstermijn maanden is *a number* |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Belastingdienst_meldt_twijfel_over_adres___genereert_signaal_type_MELDING | q_genereer_signaal | pass |  |
| Belastingdienst_meldt_twijfel_over_adres___genereert_signaal_type_MELDING | q_signaal_type | pass |  |
| Toeslagen_meldt_twijfel_over_adres___genereert_signaal_type_MELDING | q_genereer_signaal | pass |  |
| Toeslagen_meldt_twijfel_over_adres___genereert_signaal_type_MELDING | q_signaal_type | pass |  |
| CJIB_meldt_twijfel_over_adres___genereert_signaal_type_MELDING | q_genereer_signaal | pass |  |
| CJIB_meldt_twijfel_over_adres___genereert_signaal_type_MELDING | q_signaal_type | pass |  |
| Profiel__Overbewoning____hoog_aantal_bewoners_op_adres_zonder_woonfunctie | q_genereer_signaal | pass |  |
| Profiel__Overbewoning____hoog_aantal_bewoners_op_adres_zonder_woonfunctie | q_signaal_type | pass |  |
| Normaal_adres_zonder_meldingen_of_profielen___geen_signaal | q_genereer_signaal | pass |  |
| Hoog_aantal_bewoners_maar_met_woonfunctie___geen_signaal | q_genereer_signaal | pass |  |
| Adres_zonder_woonfunctie_maar_met_laag_aantal_bewoners___geen_signaal | q_genereer_signaal | pass |  |
| Combinatie_van_melding_en_profiel___signaal_type_blijft_MELDING | q_genereer_signaal | pass |  |
| Combinatie_van_melding_en_profiel___signaal_type_blijft_MELDING | q_signaal_type | pass |  |


## Coverage of the law's feature files

The law's feature files state 17 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 13 (13 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| not written: an output the twin does not compute, or a scenario with no expectation it can state | 4 |
| taken: checked or pending | 13 |
