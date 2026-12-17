# Migration ledger: rr_burgerlijk_wetboek_volmacht

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/burgerlijk_wetboek_volmacht.yaml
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

Fidelity: **12 of 12** source test expectation(s) reproduced (100%).

**12 further expectation(s) are pending** (waits for residue r2; waits for residue r3): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:burgerlijk_wetboek_volmacht#burgerlijk_wetboek_volmacht_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence | the rule burgerlijk wetboek volmacht voldoet aan voorwaarden holds |  |
| rr:burgerlijk_wetboek_volmacht#actieve_volmachten | derived | residue | residue block r1 with the rule's YAML | the actieve volmachten is *a number* |  |
| rr:burgerlijk_wetboek_volmacht#burgerlijk_wetboek_volmacht_heeft_delegaties | derived | residue | residue block r2 with the rule's YAML | the rule burgerlijk wetboek volmacht heeft delegaties holds |  |
| rr:burgerlijk_wetboek_volmacht#burgerlijk_wetboek_volmacht_subject_ids | derived | residue | residue block r3 with the rule's YAML | the burgerlijk wetboek volmacht subject ids is *a number* |  |
| rr:burgerlijk_wetboek_volmacht#burgerlijk_wetboek_volmacht_subject_names | derived | residue | residue block r4 with the rule's YAML | the burgerlijk wetboek volmacht subject names is *a number* |  |
| rr:burgerlijk_wetboek_volmacht#burgerlijk_wetboek_volmacht_subject_types | derived | residue | residue block r5 with the rule's YAML | the burgerlijk wetboek volmacht subject types is *a number* |  |
| rr:burgerlijk_wetboek_volmacht#burgerlijk_wetboek_volmacht_delegation_types | derived | residue | residue block r6 with the rule's YAML | the burgerlijk wetboek volmacht delegation types is *a number* |  |
| rr:burgerlijk_wetboek_volmacht#burgerlijk_wetboek_volmacht_permissions | derived | residue | residue block r7 with the rule's YAML | the burgerlijk wetboek volmacht permissions is *a number* |  |
| rr:burgerlijk_wetboek_volmacht#burgerlijk_wetboek_volmacht_valid_from_dates | derived | residue | residue block r8 with the rule's YAML | the burgerlijk wetboek volmacht valid from dates is *a number* |  |
| rr:burgerlijk_wetboek_volmacht#burgerlijk_wetboek_volmacht_valid_until_dates | derived | residue | residue block r9 with the rule's YAML | the burgerlijk wetboek volmacht valid until dates is *a number* |  |
| rr:burgerlijk_wetboek_volmacht#is_in_volmacht_registraties | input | encoded | input -> a fact the scenario states | *a volmacht_registraties_item* is in volmacht registraties |  |
| input volmacht_registraties_item | input | encoded | a name no rule defines -> a fact the scenario states | the volmacht registraties item is *a value* |  |
| article 60: iteratie over variabel aantal volmacht-registraties | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | FOREACH niet beschikbaar in v0.5.1 schema; het aantal actieve volmachten is dynamisch en kan niet vooraf worden uitgerold |

## Residue

- **rr:burgerlijk_wetboek_volmacht#actieve_volmachten** (derived) — residue block r1 with the rule's YAML; in the program: the actieve volmachten is *a number*. 
- **rr:burgerlijk_wetboek_volmacht#burgerlijk_wetboek_volmacht_heeft_delegaties** (derived) — residue block r2 with the rule's YAML; in the program: the rule burgerlijk wetboek volmacht heeft delegaties holds. 
- **rr:burgerlijk_wetboek_volmacht#burgerlijk_wetboek_volmacht_subject_ids** (derived) — residue block r3 with the rule's YAML; in the program: the burgerlijk wetboek volmacht subject ids is *a number*. 
- **rr:burgerlijk_wetboek_volmacht#burgerlijk_wetboek_volmacht_subject_names** (derived) — residue block r4 with the rule's YAML; in the program: the burgerlijk wetboek volmacht subject names is *a number*. 
- **rr:burgerlijk_wetboek_volmacht#burgerlijk_wetboek_volmacht_subject_types** (derived) — residue block r5 with the rule's YAML; in the program: the burgerlijk wetboek volmacht subject types is *a number*. 
- **rr:burgerlijk_wetboek_volmacht#burgerlijk_wetboek_volmacht_delegation_types** (derived) — residue block r6 with the rule's YAML; in the program: the burgerlijk wetboek volmacht delegation types is *a number*. 
- **rr:burgerlijk_wetboek_volmacht#burgerlijk_wetboek_volmacht_permissions** (derived) — residue block r7 with the rule's YAML; in the program: the burgerlijk wetboek volmacht permissions is *a number*. 
- **rr:burgerlijk_wetboek_volmacht#burgerlijk_wetboek_volmacht_valid_from_dates** (derived) — residue block r8 with the rule's YAML; in the program: the burgerlijk wetboek volmacht valid from dates is *a number*. 
- **rr:burgerlijk_wetboek_volmacht#burgerlijk_wetboek_volmacht_valid_until_dates** (derived) — residue block r9 with the rule's YAML; in the program: the burgerlijk wetboek volmacht valid until dates is *a number*. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Gevolmachtigde_heeft_actieve_algemene_volmacht | q_burgerlijk_wetboek_volmacht_voldoet_aan_voorwaarden | pass |  |
| Algemene_volmacht_geeft_volledige_rechten__LEZEN__CLAIMS_INDIENEN__BESLUITEN_ONTVANGEN_ | q_burgerlijk_wetboek_volmacht_voldoet_aan_voorwaarden | pass |  |
| Gevolmachtigde_heeft_actieve_bijzondere_volmacht | q_burgerlijk_wetboek_volmacht_voldoet_aan_voorwaarden | pass |  |
| Bijzondere_volmacht_geeft_beperkte_rechten__alleen_LEZEN_ | q_burgerlijk_wetboek_volmacht_voldoet_aan_voorwaarden | pass |  |
| Persoon_zonder_volmacht_registratie_is_geen_gevolmachtigde | q_burgerlijk_wetboek_volmacht_voldoet_aan_voorwaarden | pass |  |
| Herroepen_volmacht_geeft_geen_bevoegdheid | q_burgerlijk_wetboek_volmacht_voldoet_aan_voorwaarden | pass |  |
| Inactieve_volmacht_geeft_geen_bevoegdheid | q_burgerlijk_wetboek_volmacht_voldoet_aan_voorwaarden | pass |  |
| Verlopen_volmacht_geeft_geen_bevoegdheid | q_burgerlijk_wetboek_volmacht_voldoet_aan_voorwaarden | pass |  |
| Volmacht_met_toekomstige_einddatum_is_nog_actief | q_burgerlijk_wetboek_volmacht_voldoet_aan_voorwaarden | pass |  |
| Gevolmachtigde_met_meerdere_volmachten_van_verschillende_volmachtgevers | q_burgerlijk_wetboek_volmacht_voldoet_aan_voorwaarden | pass |  |
| Gevolmachtigde_met_een_actieve_en_een_herroepen_volmacht | q_burgerlijk_wetboek_volmacht_voldoet_aan_voorwaarden | pass |  |
| Volmacht_geldig_vanaf_ingangsdatum_wordt_correct_geregistreerd | q_burgerlijk_wetboek_volmacht_voldoet_aan_voorwaarden | pass |  |


## Coverage of the law's feature files

The law's feature files state 24 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 12 (12 pass, 0 fail) and keeps 12 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 24 |
