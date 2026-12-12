# Migration ledger: rr_participatiewet

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/participatiewet.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-12
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 24 |
| approximated | 3 |
| residue | 0 |
| **total** | 27 |

Fidelity: **12 of 12** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:participatiewet#heeft_pensioengerechtigde_leeftijd_bereikt | input | encoded | input -> a fact the scenario states | the heeft pensioengerechtigde leeftijd bereikt is *a text* |  |
| rr:participatiewet#is_alleenstaande | input | encoded | input -> a fact the scenario states | the case is alleenstaande |  |
| rr:participatiewet#is_gehuwd | input | encoded | input -> a fact the scenario states | the case is gehuwd |  |
| rr:participatiewet#leeftijd | input | encoded | input -> a fact the scenario states | the leeftijd is *a number* |  |
| rr:participatiewet#leeftijd_echtgenoot | input | encoded | input -> a fact the scenario states | the leeftijd echtgenoot is *a number* |  |
| rr:participatiewet#percentage_lid_5 | derived | encoded | derived value -> a rule, the formula's names as conditions | the percentage lid 5 is *a number* |  |
| rr:participatiewet#norm_alleenstaande | derived | encoded | derived value -> a rule, the formula's names as conditions | the norm alleenstaande is *a number* |  |
| rr:participatiewet#participatiewet_norm_gehuwden | derived | encoded | derived value -> a rule, the formula's names as conditions | the participatiewet norm gehuwden is *a number* |  |
| rr:participatiewet#participatiewet_verlaging_percentage | derived | encoded | derived value -> a rule, the formula's names as conditions | the participatiewet verlaging percentage is *a number* |  |
| rr:participatiewet#participatiewet_duur_maanden | derived | encoded | derived value -> a rule, the formula's names as conditions | the participatiewet duur maanden is *a number* |  |
| rr:participatiewet#verlaging_percentage_lid_5 | derived | encoded | derived value -> a rule, the formula's names as conditions | the verlaging percentage lid 5 is *a number* |  |
| rr:participatiewet#voldoet_aan_voorwaarden_artikel_21 | derived | encoded | derived judgment -> a rule concluding a sentence | the rule voldoet aan voorwaarden artikel 21 holds |  |
| rr:participatiewet#normbedrag_artikel_21_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the normbedrag artikel 21 in eurocent is *a number* |  |
| rr:participatiewet#aantal_kostendelende_medebewoners | derived | encoded | derived value -> a rule, the formula's names as conditions | the aantal kostendelende medebewoners is *a number* |  |
| rr:participatiewet#is_kostendelersnorm_van_toepassing | derived | encoded | derived judgment -> a rule concluding a sentence | the case is kostendelersnorm van toepassing |  |
| rr:participatiewet#rekengetal_a | derived | encoded | derived value -> a rule, the formula's names as conditions | the rekengetal_a is *a number* |  |
| rr:participatiewet#heeft_recht_op_bijstand | derived | encoded | derived judgment -> a rule concluding a sentence | the rule heeft recht op bijstand holds |  |
| rr:participatiewet#verlaging_bedrag | derived | encoded | derived value -> a rule, the formula's names as conditions | the verlaging bedrag is *a number* |  |
| rr:participatiewet#uitkering_bedrag_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the uitkering bedrag in eurocent is *a number* |  |
| rr:participatiewet#participatiewet_verlaging_percentage | derived | encoded | derived value -> a rule, the formula's names as conditions | the participatiewet verlaging percentage is *a number* |  |
| rr:participatiewet#participatiewet_duur_maanden | derived | encoded | derived value -> a rule, the formula's names as conditions | the participatiewet duur maanden is *a number* |  |
| rr:participatiewet#is_in_medebewoners | input | encoded | input -> a fact the scenario states | *a medebewoners_item* is in medebewoners |  |
| rr:participatiewet#not_voldoet_aan_voorwaarden_artikel_21 | derived | encoded | derived judgment -> a rule concluding a sentence | the rule not voldoet aan voorwaarden artikel 21 holds |  |
| input medebewoners_item | input | encoded | a name no rule defines -> a fact the scenario states | the medebewoners item is *a value* |  |
| article 22a: de norm per kalendermaand als functie van A en B (lid 1) | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | De formule staat in de BWB-bron als afbeelding en niet als tekst, dus de verhouding tussen A en B volgt niet uit de wettekst. |
| article 22a: de norm voor gehuwden (lid 2) | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | Lid 2 is de som van de normen uit lid 1 voor elk van de rechthebbende echtgenoten, en die norm volgt hierboven al niet uit de tekst. |
| article 22a: de norm bij een echtgenoot van 18, 19 of 20 jaar (lid 3) | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | Lid 3 geeft voor dit huishouden een eigen norm van € 581,43 of € 269,51 plus de norm voor de echtgenoot van 21 jaar of ouder, en die laatste volgt uit lid 1, dat hierboven onvertaalbaar is. |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Een_alleenstaande_van_21_of_ouder_met_drie_medebewoners | q_aantal_kostendelende_medebewoners | pass |  |
| Een_alleenstaande_van_21_of_ouder_met_drie_medebewoners | q_is_kostendelersnorm_van_toepassing | pass |  |
| Een_alleenstaande_van_21_of_ouder_met_drie_medebewoners | q_rekengetal_a | pass |  |
| Een_belanghebbende_jonger_dan_21_valt_buiten_dit_artikel | q_aantal_kostendelende_medebewoners | pass |  |
| Een_belanghebbende_jonger_dan_21_valt_buiten_dit_artikel | q_is_kostendelersnorm_van_toepassing | pass |  |
| Een_echtgenoot_van_21_of_ouder_telt_mee_in_A | q_rekengetal_a | pass |  |
| Een_echtgenoot_jonger_dan_21_telt_niet_mee_in_A | q_rekengetal_a | pass |  |
| Bij_een_echtgenoot_van_18__19_of_20_jaar_geldt_lid_3__niet_lid_1 | q_rekengetal_a | pass |  |
| Zonder_medebewoners_is_de_kostendelersnorm_niet_van_toepassing | q_aantal_kostendelende_medebewoners | pass |  |
| Zonder_medebewoners_is_de_kostendelersnorm_niet_van_toepassing | q_is_kostendelersnorm_van_toepassing | pass |  |
| Medebewoners_onder_de_21_tellen_gewoon_mee | q_is_kostendelersnorm_van_toepassing | pass |  |
| Medebewoners_onder_de_21_tellen_gewoon_mee | q_rekengetal_a | pass |  |


## Coverage of the law's feature files

The law's feature files state 34 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 12 (12 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| not written: an output the twin does not compute, or a scenario with no expectation it can state | 22 |
| taken: checked or pending | 12 |
