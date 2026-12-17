# Migration ledger: rr_burgerlijk_wetboek_mentorschap

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/burgerlijk_wetboek_mentorschap.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 3 |
| approximated | 1 |
| residue | 9 |
| **total** | 13 |

Fidelity: **6 of 6** source test expectation(s) reproduced (100%).

**9 further expectation(s) are pending** (waits for residue r2; waits for residue r3; waits for residue r4): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:burgerlijk_wetboek_mentorschap#burgerlijk_wetboek_mentorschap_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence | the rule burgerlijk wetboek mentorschap voldoet aan voorwaarden holds |  |
| rr:burgerlijk_wetboek_mentorschap#actief_mentorschap | derived | residue | residue block r1 with the rule's YAML | the actief mentorschap is *a number* |  |
| rr:burgerlijk_wetboek_mentorschap#burgerlijk_wetboek_mentorschap_heeft_delegaties | derived | residue | residue block r2 with the rule's YAML | the rule burgerlijk wetboek mentorschap heeft delegaties holds |  |
| rr:burgerlijk_wetboek_mentorschap#burgerlijk_wetboek_mentorschap_subject_ids | derived | residue | residue block r3 with the rule's YAML | the burgerlijk wetboek mentorschap subject ids is *a number* |  |
| rr:burgerlijk_wetboek_mentorschap#burgerlijk_wetboek_mentorschap_subject_names | derived | residue | residue block r4 with the rule's YAML | the burgerlijk wetboek mentorschap subject names is *a number* |  |
| rr:burgerlijk_wetboek_mentorschap#burgerlijk_wetboek_mentorschap_subject_types | derived | residue | residue block r5 with the rule's YAML | the burgerlijk wetboek mentorschap subject types is *a number* |  |
| rr:burgerlijk_wetboek_mentorschap#burgerlijk_wetboek_mentorschap_delegation_types | derived | residue | residue block r6 with the rule's YAML | the burgerlijk wetboek mentorschap delegation types is *a number* |  |
| rr:burgerlijk_wetboek_mentorschap#burgerlijk_wetboek_mentorschap_permissions | derived | residue | residue block r7 with the rule's YAML | the burgerlijk wetboek mentorschap permissions is *a number* |  |
| rr:burgerlijk_wetboek_mentorschap#burgerlijk_wetboek_mentorschap_valid_from_dates | derived | residue | residue block r8 with the rule's YAML | the burgerlijk wetboek mentorschap valid from dates is *a number* |  |
| rr:burgerlijk_wetboek_mentorschap#burgerlijk_wetboek_mentorschap_valid_until_dates | derived | residue | residue block r9 with the rule's YAML | the burgerlijk wetboek mentorschap valid until dates is *a number* |  |
| rr:burgerlijk_wetboek_mentorschap#is_in_mentorschap_registraties | input | encoded | input -> a fact the scenario states | *a mentorschap_registraties_item* is in mentorschap registraties |  |
| input mentorschap_registraties_item | input | encoded | a name no rule defines -> a fact the scenario states | the mentorschap registraties item is *a value* |  |
| article 450: iteratie over variabel aantal mentorschap-registraties | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | FOREACH niet beschikbaar in v0.5.1 schema; het aantal actieve mentorschap-registraties is dynamisch en kan niet vooraf worden uitgerold |

## Residue

- **rr:burgerlijk_wetboek_mentorschap#actief_mentorschap** (derived) — residue block r1 with the rule's YAML; in the program: the actief mentorschap is *a number*. 
- **rr:burgerlijk_wetboek_mentorschap#burgerlijk_wetboek_mentorschap_heeft_delegaties** (derived) — residue block r2 with the rule's YAML; in the program: the rule burgerlijk wetboek mentorschap heeft delegaties holds. 
- **rr:burgerlijk_wetboek_mentorschap#burgerlijk_wetboek_mentorschap_subject_ids** (derived) — residue block r3 with the rule's YAML; in the program: the burgerlijk wetboek mentorschap subject ids is *a number*. 
- **rr:burgerlijk_wetboek_mentorschap#burgerlijk_wetboek_mentorschap_subject_names** (derived) — residue block r4 with the rule's YAML; in the program: the burgerlijk wetboek mentorschap subject names is *a number*. 
- **rr:burgerlijk_wetboek_mentorschap#burgerlijk_wetboek_mentorschap_subject_types** (derived) — residue block r5 with the rule's YAML; in the program: the burgerlijk wetboek mentorschap subject types is *a number*. 
- **rr:burgerlijk_wetboek_mentorschap#burgerlijk_wetboek_mentorschap_delegation_types** (derived) — residue block r6 with the rule's YAML; in the program: the burgerlijk wetboek mentorschap delegation types is *a number*. 
- **rr:burgerlijk_wetboek_mentorschap#burgerlijk_wetboek_mentorschap_permissions** (derived) — residue block r7 with the rule's YAML; in the program: the burgerlijk wetboek mentorschap permissions is *a number*. 
- **rr:burgerlijk_wetboek_mentorschap#burgerlijk_wetboek_mentorschap_valid_from_dates** (derived) — residue block r8 with the rule's YAML; in the program: the burgerlijk wetboek mentorschap valid from dates is *a number*. 
- **rr:burgerlijk_wetboek_mentorschap#burgerlijk_wetboek_mentorschap_valid_until_dates** (derived) — residue block r9 with the rule's YAML; in the program: the burgerlijk wetboek mentorschap valid until dates is *a number*. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Mentor_heeft_actief_mentorschap | q_burgerlijk_wetboek_mentorschap_voldoet_aan_voorwaarden | pass |  |
| Persoon_is_geen_mentor | q_burgerlijk_wetboek_mentorschap_voldoet_aan_voorwaarden | pass |  |
| Beeindigd_mentorschap_geeft_geen_actieve_delegaties | q_burgerlijk_wetboek_mentorschap_voldoet_aan_voorwaarden | pass |  |
| Mentor_met_meerdere_betrokkenen | q_burgerlijk_wetboek_mentorschap_voldoet_aan_voorwaarden | pass |  |
| Mentor_met_mix_van_actief_en_beeindigd_mentorschap | q_burgerlijk_wetboek_mentorschap_voldoet_aan_voorwaarden | pass |  |
| Mentorschap_met_einddatum_in_de_toekomst_is_nog_actief | q_burgerlijk_wetboek_mentorschap_voldoet_aan_voorwaarden | pass |  |


## Coverage of the law's feature files

The law's feature files state 15 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 6 (6 pass, 0 fail) and keeps 9 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 15 |
