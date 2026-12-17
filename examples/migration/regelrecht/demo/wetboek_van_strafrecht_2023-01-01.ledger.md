# Migration ledger: rr_wetboek_van_strafrecht

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wetboek_van_strafrecht.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 6 |
| approximated | 1 |
| residue | 0 |
| **total** | 7 |

Fidelity: 0 source test(s) translated to scenarios; not run.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wetboek_van_strafrecht#heeft_stemrecht_uitsluiting | derived | encoded | derived judgment -> a rule concluding a sentence | the rule heeft stemrecht uitsluiting holds |  |
| rr:wetboek_van_strafrecht#is_in_stemrecht_uitsluitingen | input | encoded | input -> a fact the scenario states | *a stemrecht_uitsluitingen_item* is in stemrecht uitsluitingen |  |
| rr:wetboek_van_strafrecht#stemrecht_uitsluitingen_startdatum | input | encoded | input -> a fact the scenario states | the stemrecht uitsluitingen startdatum of *a stemrecht_uitsluitingen_item* is *a text* |  |
| rr:wetboek_van_strafrecht#stemrecht_uitsluitingen_einddatum | input | encoded | input -> a fact the scenario states | the stemrecht uitsluitingen einddatum of *a stemrecht_uitsluitingen_item* is *a text* |  |
| rr:wetboek_van_strafrecht#is_in_stemrecht_uitsluitingen_9 | derived | encoded | derived judgment -> a rule concluding a sentence | *a stemrecht_uitsluitingen_item* is in stemrecht uitsluitingen 9 |  |
| input stemrecht_uitsluitingen_item | input | encoded | a name no rule defines -> a fact the scenario states | the stemrecht uitsluitingen item is *a value* |  |
| article 28: iteratie over variabel aantal stemrecht-uitsluitingen | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | FOREACH niet beschikbaar in v0.5.1 schema; het aantal uitsluitingen is dynamisch en kan niet vooraf worden uitgerold |


## Coverage of the law's feature files

The law's feature files state 0 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
