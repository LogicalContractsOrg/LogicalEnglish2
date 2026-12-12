# Migration ledger: rr_algemene_ouderdomswet_leeftijdsbepaling

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/algemene_ouderdomswet/leeftijdsbepaling.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-12
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 24 |
| approximated | 1 |
| residue | 0 |
| **total** | 25 |

Fidelity: **3 of 3** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:algemene_ouderdomswet/leeftijdsbepaling#geboortedatum | input | encoded | input -> a fact the scenario states | the geboortedatum is *a date* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#levensverwachting_65 | input | encoded | input -> a fact the scenario states | the levensverwachting 65 is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#verwachting_65 | input | encoded | input -> a fact the scenario states | the verwachting 65 is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#basis_pensioenleeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions | the basis pensioenleeftijd is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#levensverwachting_constante | derived | encoded | derived value -> a rule, the formula's names as conditions | the levensverwachting constante is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#pensioenleeftijd_constante | derived | encoded | derived value -> a rule, the formula's names as conditions | the pensioenleeftijd constante is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#pensioenleeftijd_voorafgaand_jaar | derived | encoded | derived value -> a rule, the formula's names as conditions | the pensioenleeftijd voorafgaand jaar is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#verhoging_2013 | derived | encoded | derived value -> a rule, the formula's names as conditions | the verhoging 2013 is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#verhoging_2014 | derived | encoded | derived value -> a rule, the formula's names as conditions | the verhoging 2014 is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#verhoging_2015 | derived | encoded | derived value -> a rule, the formula's names as conditions | the verhoging 2015 is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#verhoging_2016 | derived | encoded | derived value -> a rule, the formula's names as conditions | the verhoging 2016 is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#verhoging_2017 | derived | encoded | derived value -> a rule, the formula's names as conditions | the verhoging 2017 is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#verhoging_2018 | derived | encoded | derived value -> a rule, the formula's names as conditions | the verhoging 2018 is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#verhoging_2019 | derived | encoded | derived value -> a rule, the formula's names as conditions | the verhoging 2019 is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#verhoging_2020 | derived | encoded | derived value -> a rule, the formula's names as conditions | the verhoging 2020 is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#verhoging_2021 | derived | encoded | derived value -> a rule, the formula's names as conditions | the verhoging 2021 is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#verhoging_2022 | derived | encoded | derived value -> a rule, the formula's names as conditions | the verhoging 2022 is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#verhoging_2023 | derived | encoded | derived value -> a rule, the formula's names as conditions | the verhoging 2023 is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#verhoging_2024 | derived | encoded | derived value -> a rule, the formula's names as conditions | the verhoging 2024 is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#verhoging_2025 | derived | encoded | derived value -> a rule, the formula's names as conditions | the verhoging 2025 is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#verhoging_bij_overschrijding | derived | encoded | derived value -> a rule, the formula's names as conditions | the verhoging bij overschrijding is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#verhogingsdrempel | derived | encoded | derived value -> a rule, the formula's names as conditions | the verhogingsdrempel is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#verhouding_levensverwachting | derived | encoded | derived value -> a rule, the formula's names as conditions | the verhouding levensverwachting is *a number* |  |
| rr:algemene_ouderdomswet/leeftijdsbepaling#algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions | the algemene ouderdomswet leeftijdsbepaling pensioenleeftijd is *a number* |  |
| article 7a: P uit de formule van art. 7a lid 2 (de pensioengerechtigde leeftijd in het kalenderjaar voorafgaand aan het jaar van verhoging) als jaargebonden, per verhogingsronde vastgestelde waarde | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | Lid 3 koppelt elke verhoging aan een vijf jaar eerder vastgestelde Staatscourant-bekendmaking; dit corpus heeft geen tabel van pensioengerechtigde leeftijden per kalenderjaar na 2025 om P uit af te leiden. `pensioenleeftijd_voorafgaand_jaar` is daarom een vaste waarde (67, de bij tekst laatst vastgestelde leeftijd, lid 1 onder n), correct voor de eerste verhogingsronde (2026) maar niet voor rondes daarna. |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Geboren_in_1960_valt_onder_lid_1_onder_n__67_jaar___niet_onder_de_formule_van_lid_2 | q_algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd | pass |  |
| Formule_lid_2_geeft_geen_verhoging_als_V_kleiner_is_dan_0_25 | q_algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd | pass |  |
| Formule_lid_2_geeft_een_verhoging_van_drie_maanden_als_V_minstens_0_25_is | q_algemene_ouderdomswet_leeftijdsbepaling_pensioenleeftijd | pass |  |


## Coverage of the law's feature files

The law's feature files state 3 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 3 (3 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 3 |
