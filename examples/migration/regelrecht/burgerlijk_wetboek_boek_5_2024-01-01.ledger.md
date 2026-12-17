# Migration ledger: rr_burgerlijk_wetboek_boek_5

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/burgerlijk_wetboek_boek_5.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 15 |
| approximated | 1 |
| residue | 0 |
| **total** | 16 |

Fidelity: **20 of 20** source test expectation(s) reproduced (100%).

**1 further expectation(s) are pending** (RegelRecht's engine gives no answer here (absent or unknown) and the twin gives one: a difference not yet fixed): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:burgerlijk_wetboek_boek_5#beplanting_hoger_dan_scheidsmuur | input | encoded | input -> a fact the scenario states | the beplanting hoger dan scheidsmuur is *a text* |  |
| rr:burgerlijk_wetboek_boek_5#datum_aanmaning_opheffing | input | encoded | input -> a fact the scenario states | the datum aanmaning opheffing is *a date* |  |
| rr:burgerlijk_wetboek_boek_5#datum_ontstaan_schade | input | encoded | input -> a fact the scenario states | the datum ontstaan schade is *a date* |  |
| rr:burgerlijk_wetboek_boek_5#gemeente_code | input | encoded | input -> a fact the scenario states | the gemeente code is *a text* |  |
| rr:burgerlijk_wetboek_boek_5#gemeentelijke_afstand_cm | input | encoded | input -> a fact the scenario states | the gemeentelijke afstand cm is *a number* |  |
| rr:burgerlijk_wetboek_boek_5#naburig_erf_is_openbare_weg_of_water | input | encoded | input -> a fact the scenario states | the naburig erf is openbare weg of water is *a text* |  |
| rr:burgerlijk_wetboek_boek_5#postcode | input | encoded | input -> a fact the scenario states | the postcode is *a number* |  |
| rr:burgerlijk_wetboek_boek_5#toestemming_nabuur_gegeven | input | encoded | input -> a fact the scenario states | the toestemming nabuur gegeven is *a text* |  |
| rr:burgerlijk_wetboek_boek_5#type_beplanting | input | encoded | input -> a fact the scenario states | the type beplanting is *a text* |  |
| rr:burgerlijk_wetboek_boek_5#minimale_afstand_cm | derived | encoded | derived value -> a rule, the formula's names as conditions | the minimale afstand cm is *a number* |  |
| rr:burgerlijk_wetboek_boek_5#minimale_afstand_m | derived | encoded | derived value -> a rule, the formula's names as conditions | the minimale afstand m is *a number* |  |
| rr:burgerlijk_wetboek_boek_5#beplanting_geoorloofd | derived | encoded | derived judgment -> a rule concluding a sentence | the rule beplanting geoorloofd holds |  |
| rr:burgerlijk_wetboek_boek_5#nabuur_kan_zich_verzetten | derived | encoded | derived judgment -> a rule concluding a sentence | the rule nabuur kan zich verzetten holds |  |
| rr:burgerlijk_wetboek_boek_5#vergoedbare_schade | derived | encoded | derived judgment -> a rule concluding a sentence | the rule vergoedbare schade holds |  |
| rr:burgerlijk_wetboek_boek_5#burgerlijk_wetboek_boek_5_gemeentelijke_afstand_cm | derived | encoded | derived value -> a rule, the formula's names as conditions | the burgerlijk wetboek boek 5 gemeentelijke afstand cm is *a number* |  |
| article 42: afwijking van de wettelijke afstand op grond van een plaatselijke gewoonte | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | Een plaatselijke gewoonte is ongeschreven recht: er is geen register, verordening of ander document waaraan de engine dit kan binden. De open_terms/implements-constructie (RFC-003) veronderstelt een bron die een gemeente vaststelt en publiceert; "gewoonte" is per definitie niet dat. Alleen de verordeningstak van lid 2 is gemodelleerd (open term gemeentelijke_afstand_cm). |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Boom_in_Amsterdam_centrum___gemeente_wijkt_af_van_rijkswet | q_minimale_afstand_cm | pass |  |
| Boom_in_Amsterdam_centrum___gemeente_wijkt_af_van_rijkswet | q_minimale_afstand_m | pass |  |
| Boom_buiten_Amsterdam_centrum___APV_zwijgt__de_default_van_de_open_term_geldt | q_minimale_afstand_cm | pass |  |
| Boom_buiten_Amsterdam_centrum___APV_zwijgt__de_default_van_de_open_term_geldt | q_minimale_afstand_m | pass |  |
| Heg_in_Amsterdam___gemeente_volgt_rijkswet | q_minimale_afstand_cm | pass |  |
| Heg_in_Amsterdam___gemeente_volgt_rijkswet | q_minimale_afstand_m | pass |  |
| Boom_in_gemeente_zonder_verordening___de_default_van_de_open_term_geldt | q_minimale_afstand_cm | pass |  |
| Boom_in_gemeente_zonder_verordening___de_default_van_de_open_term_geldt | q_minimale_afstand_m | pass |  |
| Heg_in_gemeente_zonder_verordening___rijkswet_defaults | q_minimale_afstand_cm | pass |  |
| Heg_in_gemeente_zonder_verordening___rijkswet_defaults | q_minimale_afstand_m | pass |  |
| Beplanting_binnen_de_afstand_is_geoorloofd_met_toestemming_van_de_nabuur | q_beplanting_geoorloofd | pass |  |
| Beplanting_binnen_de_afstand_is_geoorloofd_naast_een_openbare_weg | q_beplanting_geoorloofd | pass |  |
| Beplanting_binnen_de_afstand_is_ongeoorloofd_zonder_toestemming_of_openbaar_erf | q_beplanting_geoorloofd | pass |  |
| Geoorloofdheid_is_onbekend_zonder_gegevens_over_toestemming_of_erf | q_beplanting_geoorloofd | pass |  |
| De_nabuur_kan_zich_niet_verzetten_tegen_beplanting_niet_hoger_dan_de_scheidsmuur | q_nabuur_kan_zich_verzetten | pass |  |
| De_nabuur_kan_zich_wel_verzetten_tegen_beplanting_hoger_dan_de_scheidsmuur | q_nabuur_kan_zich_verzetten | pass |  |
| Schade_ontstaan_na_de_aanmaning_is_vergoedbaar | q_vergoedbare_schade | pass |  |
| Schade_ontstaan_voor_de_aanmaning_is_niet_vergoedbaar | q_vergoedbare_schade | pass |  |
| Vergoedbare_schade_is_onbekend_zonder_gegeven_over_de_aanmaning | q_vergoedbare_schade | pass |  |
| Vergoedbare_schade_is_onbekend_zonder_schadedatum_bij_een_bestaande_aanmaning | q_vergoedbare_schade | pass |  |


## Coverage of the law's feature files

The law's feature files state 21 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 20 (20 pass, 0 fail) and keeps 1 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 17 |
| taken: is absent or is unknown (an expectation of no answer, when the twin computes the output) | 4 |
