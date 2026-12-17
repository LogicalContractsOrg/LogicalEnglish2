# Migration ledger: rr_wet_structuur_uitvoeringsorganisatie_werk_en_inkomen

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_structuur_uitvoeringsorganisatie_werk_en_inkomen.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 13 |
| approximated | 1 |
| residue | 0 |
| **total** | 14 |

Fidelity: 0 source test(s) translated to scenarios; not run.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_structuur_uitvoeringsorganisatie_werk_en_inkomen#dagen_per_jaar | derived | encoded | derived value -> a rule, the formula's names as conditions | the dagen per jaar is *a number* |  |
| rr:wet_structuur_uitvoeringsorganisatie_werk_en_inkomen#een_dag | derived | encoded | derived value -> a rule, the formula's names as conditions | the een dag is *a number* |  |
| rr:wet_structuur_uitvoeringsorganisatie_werk_en_inkomen#uren_per_dag | derived | encoded | derived value -> a rule, the formula's names as conditions | the uren per dag is *a number* |  |
| rr:wet_structuur_uitvoeringsorganisatie_werk_en_inkomen#verzekerde_jaren | derived | encoded | derived value -> a rule, the formula's names as conditions | the verzekerde jaren is *a number* |  |
| rr:wet_structuur_uitvoeringsorganisatie_werk_en_inkomen#gewerkte_uren | derived | encoded | derived value -> a rule, the formula's names as conditions | the gewerkte uren is *a number* |  |
| rr:wet_structuur_uitvoeringsorganisatie_werk_en_inkomen#is_in_dienstverbandperiodes | input | encoded | input -> a fact the scenario states | *a dienstverbandperiodes_item* is in dienstverbandperiodes |  |
| rr:wet_structuur_uitvoeringsorganisatie_werk_en_inkomen#dienstverbandperiodes_start_date | input | encoded | input -> a fact the scenario states | the dienstverbandperiodes start date of *a dienstverbandperiodes_item* is *a date* |  |
| rr:wet_structuur_uitvoeringsorganisatie_werk_en_inkomen#dienstverbandperiodes_end_date | input | encoded | input -> a fact the scenario states | the dienstverbandperiodes end date of *a dienstverbandperiodes_item* is *a text* |  |
| rr:wet_structuur_uitvoeringsorganisatie_werk_en_inkomen#is_in_uitkeringsperiodes | input | encoded | input -> a fact the scenario states | *an uitkeringsperiodes_item* is in uitkeringsperiodes |  |
| rr:wet_structuur_uitvoeringsorganisatie_werk_en_inkomen#uitkeringsperiodes_start_date | input | encoded | input -> a fact the scenario states | the uitkeringsperiodes start date of *an uitkeringsperiodes_item* is *a date* |  |
| rr:wet_structuur_uitvoeringsorganisatie_werk_en_inkomen#uitkeringsperiodes_end_date | input | encoded | input -> a fact the scenario states | the uitkeringsperiodes end date of *an uitkeringsperiodes_item* is *a text* |  |
| input dienstverbandperiodes_item | input | encoded | a name no rule defines -> a fact the scenario states | the dienstverbandperiodes item is *a value* |  |
| input uitkeringsperiodes_item | input | encoded | a name no rule defines -> a fact the scenario states | the uitkeringsperiodes item is *a value* |  |
| article 33: iteratie over variabel aantal dienstverband- en uitkeringsperiodes | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | FOREACH niet beschikbaar in v0.5.1 schema; het aantal periodes is dynamisch en kan niet vooraf worden uitgerold |


## Coverage of the law's feature files

The law's feature files state 0 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
