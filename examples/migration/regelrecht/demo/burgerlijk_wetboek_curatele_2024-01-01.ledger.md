# Migration ledger: rr_burgerlijk_wetboek_curatele

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/burgerlijk_wetboek_curatele.yaml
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

Fidelity: **7 of 7** source test expectation(s) reproduced (100%).

**8 further expectation(s) are pending** (waits for residue r2; waits for residue r3): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence | the rule burgerlijk wetboek curatele voldoet aan voorwaarden holds |  |
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_actieve_curatele | derived | residue | residue block r1 with the rule's YAML | the burgerlijk wetboek curatele actieve curatele is *a number* |  |
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_heeft_delegaties | derived | residue | residue block r2 with the rule's YAML | the rule burgerlijk wetboek curatele heeft delegaties holds |  |
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_subject_ids | derived | residue | residue block r3 with the rule's YAML | the burgerlijk wetboek curatele subject ids is *a number* |  |
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_subject_names | derived | residue | residue block r4 with the rule's YAML | the burgerlijk wetboek curatele subject names is *a number* |  |
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_subject_types | derived | residue | residue block r5 with the rule's YAML | the burgerlijk wetboek curatele subject types is *a number* |  |
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_delegation_types | derived | residue | residue block r6 with the rule's YAML | the burgerlijk wetboek curatele delegation types is *a number* |  |
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_permissions | derived | residue | residue block r7 with the rule's YAML | the burgerlijk wetboek curatele permissions is *a number* |  |
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_valid_from_dates | derived | residue | residue block r8 with the rule's YAML | the burgerlijk wetboek curatele valid from dates is *a number* |  |
| rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_valid_until_dates | derived | residue | residue block r9 with the rule's YAML | the burgerlijk wetboek curatele valid until dates is *a number* |  |
| rr:burgerlijk_wetboek_curatele#is_in_curatele_registraties | input | encoded | input -> a fact the scenario states | *a curatele_registraties_item* is in curatele registraties |  |
| input curatele_registraties_item | input | encoded | a name no rule defines -> a fact the scenario states | the curatele registraties item is *a value* |  |
| article 378: iteratie over variabel aantal curatele-registraties | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | FOREACH niet beschikbaar in v0.5.1 schema; het aantal actieve curatele-registraties is dynamisch en kan niet vooraf worden uitgerold |

## Residue

- **rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_actieve_curatele** (derived) — residue block r1 with the rule's YAML; in the program: the burgerlijk wetboek curatele actieve curatele is *a number*. 
- **rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_heeft_delegaties** (derived) — residue block r2 with the rule's YAML; in the program: the rule burgerlijk wetboek curatele heeft delegaties holds. 
- **rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_subject_ids** (derived) — residue block r3 with the rule's YAML; in the program: the burgerlijk wetboek curatele subject ids is *a number*. 
- **rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_subject_names** (derived) — residue block r4 with the rule's YAML; in the program: the burgerlijk wetboek curatele subject names is *a number*. 
- **rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_subject_types** (derived) — residue block r5 with the rule's YAML; in the program: the burgerlijk wetboek curatele subject types is *a number*. 
- **rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_delegation_types** (derived) — residue block r6 with the rule's YAML; in the program: the burgerlijk wetboek curatele delegation types is *a number*. 
- **rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_permissions** (derived) — residue block r7 with the rule's YAML; in the program: the burgerlijk wetboek curatele permissions is *a number*. 
- **rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_valid_from_dates** (derived) — residue block r8 with the rule's YAML; in the program: the burgerlijk wetboek curatele valid from dates is *a number*. 
- **rr:burgerlijk_wetboek_curatele#burgerlijk_wetboek_curatele_valid_until_dates** (derived) — residue block r9 with the rule's YAML; in the program: the burgerlijk wetboek curatele valid until dates is *a number*. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Curator_heeft_actieve_curatele_voor_curandus | q_burgerlijk_wetboek_curatele_voldoet_aan_voorwaarden | pass |  |
| Persoon_zonder_curatele_registraties_heeft_geen_delegaties | q_burgerlijk_wetboek_curatele_voldoet_aan_voorwaarden | pass |  |
| Beeindigde_curatele_met_status_BEEINDIGD_geeft_geen_delegaties | q_burgerlijk_wetboek_curatele_voldoet_aan_voorwaarden | pass |  |
| Curatele_met_einddatum_in_het_verleden_geeft_geen_delegaties | q_burgerlijk_wetboek_curatele_voldoet_aan_voorwaarden | pass |  |
| Curator_met_meerdere_curandussen_heeft_meerdere_delegaties | q_burgerlijk_wetboek_curatele_voldoet_aan_voorwaarden | pass |  |
| Mix_van_actieve_en_beeindigde_curatele | q_burgerlijk_wetboek_curatele_voldoet_aan_voorwaarden | pass |  |
| Curatele_met_toekomstige_einddatum_is_nog_actief | q_burgerlijk_wetboek_curatele_voldoet_aan_voorwaarden | pass |  |


## Coverage of the law's feature files

The law's feature files state 15 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 7 (7 pass, 0 fail) and keeps 8 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 15 |
