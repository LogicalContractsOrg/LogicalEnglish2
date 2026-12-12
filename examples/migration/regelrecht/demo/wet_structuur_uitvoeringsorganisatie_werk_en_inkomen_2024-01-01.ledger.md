# Migration ledger: rr_wet_structuur_uitvoeringsorganisatie_werk_en_inkomen

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_structuur_uitvoeringsorganisatie_werk_en_inkomen.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-12
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 3 |
| approximated | 1 |
| residue | 2 |
| **total** | 6 |

Fidelity: 0 source test(s) translated to scenarios; not run.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_structuur_uitvoeringsorganisatie_werk_en_inkomen#dagen_per_jaar | derived | encoded | derived value -> a rule, the formula's names as conditions | the dagen per jaar is *a number* |  |
| rr:wet_structuur_uitvoeringsorganisatie_werk_en_inkomen#uren_per_dag | derived | encoded | derived value -> a rule, the formula's names as conditions | the uren per dag is *a number* |  |
| rr:wet_structuur_uitvoeringsorganisatie_werk_en_inkomen#verzekerde_jaren | derived | residue | residue block r1 with the rule's YAML | the verzekerde jaren is *a number* |  |
| rr:wet_structuur_uitvoeringsorganisatie_werk_en_inkomen#gewerkte_uren | derived | residue | residue block r2 with the rule's YAML | the gewerkte uren is *a number* |  |
| rr:wet_structuur_uitvoeringsorganisatie_werk_en_inkomen#is_in_dienstverbandperiodes | input | encoded | input -> a fact the scenario states | *a dienstverbandperiodes_item* is in dienstverbandperiodes |  |
| article 33: iteratie over variabel aantal dienstverband- en uitkeringsperiodes | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | FOREACH niet beschikbaar in v0.5.1 schema; het aantal periodes is dynamisch en kan niet vooraf worden uitgerold |

## Residue

- **rr:wet_structuur_uitvoeringsorganisatie_werk_en_inkomen#verzekerde_jaren** (derived) — residue block r1 with the rule's YAML; in the program: the verzekerde jaren is *a number*. 
- **rr:wet_structuur_uitvoeringsorganisatie_werk_en_inkomen#gewerkte_uren** (derived) — residue block r2 with the rule's YAML; in the program: the gewerkte uren is *a number*. 


## Coverage of the law's feature files

The law's feature files state 0 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
