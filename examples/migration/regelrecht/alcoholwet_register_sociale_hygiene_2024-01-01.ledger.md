# Migration ledger: rr_alcoholwet_register_sociale_hygiene

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/alcoholwet/register_sociale_hygiene.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 8 |
| approximated | 0 |
| residue | 0 |
| **total** | 8 |

Fidelity: 0 source test(s) translated to scenarios; not run.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:alcoholwet/register_sociale_hygiene#registratie_is_geregistreerd | input | encoded | input -> a fact the scenario states | rs_registratie_is_geregistreerd |  |
| rr:alcoholwet/register_sociale_hygiene#registratie_naam | input | encoded | input -> a fact the scenario states | rs_registratie_naam |  |
| rr:alcoholwet/register_sociale_hygiene#registratie_registratiedatum | input | encoded | input -> a fact the scenario states | rs_registratie_registratiedatum |  |
| rr:alcoholwet/register_sociale_hygiene#registratie_registratienummer | input | encoded | input -> a fact the scenario states | rs_registratie_registratienummer |  |
| rr:alcoholwet/register_sociale_hygiene#alcoholwet_register_sociale_hygiene_is_geregistreerd | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_alcoholwet_register_sociale_hygiene_is_geregistreerd |  |
| rr:alcoholwet/register_sociale_hygiene#registratienummer | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_registratienummer |  |
| rr:alcoholwet/register_sociale_hygiene#naam | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_naam |  |
| rr:alcoholwet/register_sociale_hygiene#registratiedatum | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_registratiedatum |  |


## Coverage of the law's feature files

The law's feature files state 0 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
