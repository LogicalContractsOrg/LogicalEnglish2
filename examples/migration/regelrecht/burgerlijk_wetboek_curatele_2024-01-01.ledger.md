# Migration ledger: rr_burgerlijk_wetboek_curatele

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/burgerlijk_wetboek_curatele.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 3 |
| approximated | 1 |
| residue | 9 |
| **total** | 13 |

Fidelity: **5 of 5** source test expectation(s) reproduced (100%).

**4 further expectation(s) are pending** (waits for residue r2): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_burgerlijk_wetboek_curatele_voldoet_aan_voorwaarden |  |
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_actieve_curatele | derived | residue | residue block r1 with the rule's YAML | rs_burgerlijk_wetboek_curatele_actieve_curatele |  |
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_heeft_delegaties | derived | residue | residue block r2 with the rule's YAML | rs_burgerlijk_wetboek_curatele_heeft_delegaties |  |
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_subject_ids | derived | residue | residue block r3 with the rule's YAML | rs_burgerlijk_wetboek_curatele_subject_ids |  |
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_subject_names | derived | residue | residue block r4 with the rule's YAML | rs_burgerlijk_wetboek_curatele_subject_names |  |
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_subject_types | derived | residue | residue block r5 with the rule's YAML | rs_burgerlijk_wetboek_curatele_subject_types |  |
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_delegation_types | derived | residue | residue block r6 with the rule's YAML | rs_burgerlijk_wetboek_curatele_delegation_types |  |
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_permissions | derived | residue | residue block r7 with the rule's YAML | rs_burgerlijk_wetboek_curatele_permissions |  |
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_valid_from_dates | derived | residue | residue block r8 with the rule's YAML | rs_burgerlijk_wetboek_curatele_valid_from_dates |  |
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_valid_until_dates | derived | residue | residue block r9 with the rule's YAML | rs_burgerlijk_wetboek_curatele_valid_until_dates |  |
| rr:burgerlijk_wetboek_curatele#is_in_curatele_registraties | input | encoded | input -> a fact the scenario states | rs_is_in_curatele_registraties |  |
| input curatele_registraties_item | input | encoded | a name no rule defines -> a fact the scenario states | rs_curatele_registraties_item |  |
| article 378: iteratie over variabel aantal curatele-registraties | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | FOREACH niet beschikbaar in v0.5.1 schema; het aantal actieve curatele-registraties is dynamisch en kan niet vooraf worden uitgerold |

## Residue

- **rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_actieve_curatele** (derived) — residue block r1 with the rule's YAML; in the program: rs_burgerlijk_wetboek_curatele_actieve_curatele. 
- **rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_heeft_delegaties** (derived) — residue block r2 with the rule's YAML; in the program: rs_burgerlijk_wetboek_curatele_heeft_delegaties. 
- **rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_subject_ids** (derived) — residue block r3 with the rule's YAML; in the program: rs_burgerlijk_wetboek_curatele_subject_ids. 
- **rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_subject_names** (derived) — residue block r4 with the rule's YAML; in the program: rs_burgerlijk_wetboek_curatele_subject_names. 
- **rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_subject_types** (derived) — residue block r5 with the rule's YAML; in the program: rs_burgerlijk_wetboek_curatele_subject_types. 
- **rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_delegation_types** (derived) — residue block r6 with the rule's YAML; in the program: rs_burgerlijk_wetboek_curatele_delegation_types. 
- **rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_permissions** (derived) — residue block r7 with the rule's YAML; in the program: rs_burgerlijk_wetboek_curatele_permissions. 
- **rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_valid_from_dates** (derived) — residue block r8 with the rule's YAML; in the program: rs_burgerlijk_wetboek_curatele_valid_from_dates. 
- **rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_valid_until_dates** (derived) — residue block r9 with the rule's YAML; in the program: rs_burgerlijk_wetboek_curatele_valid_until_dates. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Curator_heeft_actieve_curatele_voor_curandus | q_burgerlijk_wetboek_curatele_voldoet_aan_voorwaarden | pass |  |
| Persoon_zonder_curatele_registraties_heeft_geen_delegaties | q_burgerlijk_wetboek_curatele_voldoet_aan_voorwaarden | pass |  |
| Curator_met_meerdere_curandussen_heeft_meerdere_delegaties | q_burgerlijk_wetboek_curatele_voldoet_aan_voorwaarden | pass |  |
| Mix_van_actieve_en_beeindigde_curatele | q_burgerlijk_wetboek_curatele_voldoet_aan_voorwaarden | pass |  |
| Curatele_met_toekomstige_einddatum_is_nog_actief | q_burgerlijk_wetboek_curatele_voldoet_aan_voorwaarden | pass |  |


## Coverage of the law's feature files

The law's feature files state 13 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 5 (5 pass, 0 fail) and keeps 4 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 9 |
| not taken: a step the reader does not take | 4 |
