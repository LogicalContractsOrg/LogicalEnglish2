# Migration ledger: rr_faillissementswet_wsnp_bewindvoerder

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/faillissementswet_wsnp_bewindvoerder.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 1 |
| approximated | 1 |
| residue | 10 |
| **total** | 12 |

Fidelity: **0 of 0** source test expectation(s) reproduced (0%).

**12 further expectation(s) are pending** (waits for residue r2; waits for residue r3): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:faillissementswet_wsnp_bewindvoerder#actieve_wsnp | derived | residue | residue block r1 with the rule's YAML | rs_actieve_wsnp |  |
| rr:faillissementswet_wsnp_bewindvoerder#faillissementswet_wsnp_bewindvoerder_voldoet_aan_voorwaarden | derived | residue | residue block r2 with the rule's YAML | rs_faillissementswet_wsnp_bewindvoerder_voldoet_aan_voorwaarden |  |
| rr:faillissementswet_wsnp_bewindvoerder#faillissementswet_wsnp_bewindvoerder_heeft_delegaties | derived | residue | residue block r3 with the rule's YAML | rs_faillissementswet_wsnp_bewindvoerder_heeft_delegaties |  |
| rr:faillissementswet_wsnp_bewindvoerder#faillissementswet_wsnp_bewindvoerder_subject_ids | derived | residue | residue block r4 with the rule's YAML | rs_faillissementswet_wsnp_bewindvoerder_subject_ids |  |
| rr:faillissementswet_wsnp_bewindvoerder#faillissementswet_wsnp_bewindvoerder_subject_names | derived | residue | residue block r5 with the rule's YAML | rs_faillissementswet_wsnp_bewindvoerder_subject_names |  |
| rr:faillissementswet_wsnp_bewindvoerder#faillissementswet_wsnp_bewindvoerder_subject_types | derived | residue | residue block r6 with the rule's YAML | rs_faillissementswet_wsnp_bewindvoerder_subject_types |  |
| rr:faillissementswet_wsnp_bewindvoerder#faillissementswet_wsnp_bewindvoerder_delegation_types | derived | residue | residue block r7 with the rule's YAML | rs_faillissementswet_wsnp_bewindvoerder_delegation_types |  |
| rr:faillissementswet_wsnp_bewindvoerder#faillissementswet_wsnp_bewindvoerder_permissions | derived | residue | residue block r8 with the rule's YAML | rs_faillissementswet_wsnp_bewindvoerder_permissions |  |
| rr:faillissementswet_wsnp_bewindvoerder#faillissementswet_wsnp_bewindvoerder_valid_from_dates | derived | residue | residue block r9 with the rule's YAML | rs_faillissementswet_wsnp_bewindvoerder_valid_from_dates |  |
| rr:faillissementswet_wsnp_bewindvoerder#faillissementswet_wsnp_bewindvoerder_valid_until_dates | derived | residue | residue block r10 with the rule's YAML | rs_faillissementswet_wsnp_bewindvoerder_valid_until_dates |  |
| rr:faillissementswet_wsnp_bewindvoerder#is_in_wsnp_registraties | input | encoded | input -> a fact the scenario states | rs_is_in_wsnp_registraties |  |
| article 316: iteratie over variabel aantal WSNP-registraties | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | FOREACH niet beschikbaar in v0.5.1 schema; het aantal actieve schuldsaneringen is dynamisch en kan niet vooraf worden uitgerold |

## Residue

- **rr:faillissementswet_wsnp_bewindvoerder#actieve_wsnp** (derived) — residue block r1 with the rule's YAML; in the program: rs_actieve_wsnp. 
- **rr:faillissementswet_wsnp_bewindvoerder#faillissementswet_wsnp_bewindvoerder_voldoet_aan_voorwaarden** (derived) — residue block r2 with the rule's YAML; in the program: rs_faillissementswet_wsnp_bewindvoerder_voldoet_aan_voorwaarden. 
- **rr:faillissementswet_wsnp_bewindvoerder#faillissementswet_wsnp_bewindvoerder_heeft_delegaties** (derived) — residue block r3 with the rule's YAML; in the program: rs_faillissementswet_wsnp_bewindvoerder_heeft_delegaties. 
- **rr:faillissementswet_wsnp_bewindvoerder#faillissementswet_wsnp_bewindvoerder_subject_ids** (derived) — residue block r4 with the rule's YAML; in the program: rs_faillissementswet_wsnp_bewindvoerder_subject_ids. 
- **rr:faillissementswet_wsnp_bewindvoerder#faillissementswet_wsnp_bewindvoerder_subject_names** (derived) — residue block r5 with the rule's YAML; in the program: rs_faillissementswet_wsnp_bewindvoerder_subject_names. 
- **rr:faillissementswet_wsnp_bewindvoerder#faillissementswet_wsnp_bewindvoerder_subject_types** (derived) — residue block r6 with the rule's YAML; in the program: rs_faillissementswet_wsnp_bewindvoerder_subject_types. 
- **rr:faillissementswet_wsnp_bewindvoerder#faillissementswet_wsnp_bewindvoerder_delegation_types** (derived) — residue block r7 with the rule's YAML; in the program: rs_faillissementswet_wsnp_bewindvoerder_delegation_types. 
- **rr:faillissementswet_wsnp_bewindvoerder#faillissementswet_wsnp_bewindvoerder_permissions** (derived) — residue block r8 with the rule's YAML; in the program: rs_faillissementswet_wsnp_bewindvoerder_permissions. 
- **rr:faillissementswet_wsnp_bewindvoerder#faillissementswet_wsnp_bewindvoerder_valid_from_dates** (derived) — residue block r9 with the rule's YAML; in the program: rs_faillissementswet_wsnp_bewindvoerder_valid_from_dates. 
- **rr:faillissementswet_wsnp_bewindvoerder#faillissementswet_wsnp_bewindvoerder_valid_until_dates** (derived) — residue block r10 with the rule's YAML; in the program: rs_faillissementswet_wsnp_bewindvoerder_valid_until_dates. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|


## Coverage of the law's feature files

The law's feature files state 18 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 12 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 12 |
| not taken: a step the reader does not take | 6 |
