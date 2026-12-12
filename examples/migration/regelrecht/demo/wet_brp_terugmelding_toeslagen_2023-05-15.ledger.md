# Migration ledger: rr_wet_brp_terugmelding_toeslagen

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_brp/terugmelding/toeslagen.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-12
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 11 |
| approximated | 0 |
| residue | 0 |
| **total** | 11 |

Fidelity: 0 source test(s) translated to scenarios; not run.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_brp/terugmelding/toeslagen#adres_huisnummer | input | encoded | input -> a fact the scenario states | the adres huisnummer is *a text* |  |
| rr:wet_brp/terugmelding/toeslagen#adres_postcode | input | encoded | input -> a fact the scenario states | the adres postcode is *a text* |  |
| rr:wet_brp/terugmelding/toeslagen#toeslag_adres | input | encoded | input -> a fact the scenario states | the toeslag adres is *a text* |  |
| rr:wet_brp/terugmelding/toeslagen#toeslag_adres_huisnummer | input | encoded | input -> a fact the scenario states | the toeslag adres huisnummer is *a text* |  |
| rr:wet_brp/terugmelding/toeslagen#toeslag_adres_postcode | input | encoded | input -> a fact the scenario states | the toeslag adres postcode is *a text* |  |
| rr:wet_brp/terugmelding/toeslagen#toeslagen_onderzoek | input | encoded | input -> a fact the scenario states | the toeslagen onderzoek is *a text* |  |
| rr:wet_brp/terugmelding/toeslagen#toeslagen_onderzoek_adres_geverifieerd | input | encoded | input -> a fact the scenario states | the toeslagen onderzoek adres geverifieerd is *a text* |  |
| rr:wet_brp/terugmelding/toeslagen#wet_brp_terugmelding_toeslagen_twijfel_adres_afwijking | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet brp terugmelding toeslagen twijfel adres afwijking is *a text* |  |
| rr:wet_brp/terugmelding/toeslagen#twijfel_onderzoek | derived | encoded | derived value -> a rule, the formula's names as conditions | the twijfel onderzoek is *a text* |  |
| rr:wet_brp/terugmelding/toeslagen#wet_brp_terugmelding_toeslagen_heeft_gerede_twijfel_adres | derived | encoded | derived judgment -> a rule concluding a sentence | the rule wet brp terugmelding toeslagen heeft gerede twijfel adres holds |  |
| rr:wet_brp/terugmelding/toeslagen#wet_brp_terugmelding_toeslagen_twijfel_reden | derived | encoded | derived value -> a rule, the formula's names as conditions | the wet brp terugmelding toeslagen twijfel reden is *a text* |  |


## Coverage of the law's feature files

The law's feature files state 0 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
