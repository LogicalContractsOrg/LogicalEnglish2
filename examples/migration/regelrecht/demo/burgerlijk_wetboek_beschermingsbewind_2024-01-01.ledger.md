# Migration ledger: rr_burgerlijk_wetboek_beschermingsbewind

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/burgerlijk_wetboek_beschermingsbewind.yaml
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

Fidelity: **11 of 11** source test expectation(s) reproduced (100%).

**12 further expectation(s) are pending** (waits for residue r2; waits for residue r3): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:burgerlijk_wetboek_beschermingsbewind#burgerlijk_wetboek_beschermingsbewind_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence | the rule burgerlijk wetboek beschermingsbewind voldoet aan voorwaarden holds |  |
| rr:burgerlijk_wetboek_beschermingsbewind#actief_bewind | derived | residue | residue block r1 with the rule's YAML | the actief bewind is *a number* |  |
| rr:burgerlijk_wetboek_beschermingsbewind#burgerlijk_wetboek_beschermingsbewind_heeft_delegaties | derived | residue | residue block r2 with the rule's YAML | the rule burgerlijk wetboek beschermingsbewind heeft delegaties holds |  |
| rr:burgerlijk_wetboek_beschermingsbewind#burgerlijk_wetboek_beschermingsbewind_subject_ids | derived | residue | residue block r3 with the rule's YAML | the burgerlijk wetboek beschermingsbewind subject ids is *a number* |  |
| rr:burgerlijk_wetboek_beschermingsbewind#burgerlijk_wetboek_beschermingsbewind_subject_names | derived | residue | residue block r4 with the rule's YAML | the burgerlijk wetboek beschermingsbewind subject names is *a number* |  |
| rr:burgerlijk_wetboek_beschermingsbewind#burgerlijk_wetboek_beschermingsbewind_subject_types | derived | residue | residue block r5 with the rule's YAML | the burgerlijk wetboek beschermingsbewind subject types is *a number* |  |
| rr:burgerlijk_wetboek_beschermingsbewind#burgerlijk_wetboek_beschermingsbewind_delegation_types | derived | residue | residue block r6 with the rule's YAML | the burgerlijk wetboek beschermingsbewind delegation types is *a number* |  |
| rr:burgerlijk_wetboek_beschermingsbewind#burgerlijk_wetboek_beschermingsbewind_permissions | derived | residue | residue block r7 with the rule's YAML | the burgerlijk wetboek beschermingsbewind permissions is *a number* |  |
| rr:burgerlijk_wetboek_beschermingsbewind#burgerlijk_wetboek_beschermingsbewind_valid_from_dates | derived | residue | residue block r8 with the rule's YAML | the burgerlijk wetboek beschermingsbewind valid from dates is *a number* |  |
| rr:burgerlijk_wetboek_beschermingsbewind#burgerlijk_wetboek_beschermingsbewind_valid_until_dates | derived | residue | residue block r9 with the rule's YAML | the burgerlijk wetboek beschermingsbewind valid until dates is *a number* |  |
| rr:burgerlijk_wetboek_beschermingsbewind#is_in_bewind_registraties | input | encoded | input -> a fact the scenario states | *a bewind_registraties_item* is in bewind registraties |  |
| input bewind_registraties_item | input | encoded | a name no rule defines -> a fact the scenario states | the bewind registraties item is *a value* |  |
| article 431: iteratie over variabel aantal bewind-registraties | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | FOREACH niet beschikbaar in v0.5.1 schema; het aantal actieve beschermingsbewind-registraties is dynamisch en kan niet vooraf worden uitgerold |

## Residue

- **rr:burgerlijk_wetboek_beschermingsbewind#actief_bewind** (derived) — residue block r1 with the rule's YAML; in the program: the actief bewind is *a number*. 
- **rr:burgerlijk_wetboek_beschermingsbewind#burgerlijk_wetboek_beschermingsbewind_heeft_delegaties** (derived) — residue block r2 with the rule's YAML; in the program: the rule burgerlijk wetboek beschermingsbewind heeft delegaties holds. 
- **rr:burgerlijk_wetboek_beschermingsbewind#burgerlijk_wetboek_beschermingsbewind_subject_ids** (derived) — residue block r3 with the rule's YAML; in the program: the burgerlijk wetboek beschermingsbewind subject ids is *a number*. 
- **rr:burgerlijk_wetboek_beschermingsbewind#burgerlijk_wetboek_beschermingsbewind_subject_names** (derived) — residue block r4 with the rule's YAML; in the program: the burgerlijk wetboek beschermingsbewind subject names is *a number*. 
- **rr:burgerlijk_wetboek_beschermingsbewind#burgerlijk_wetboek_beschermingsbewind_subject_types** (derived) — residue block r5 with the rule's YAML; in the program: the burgerlijk wetboek beschermingsbewind subject types is *a number*. 
- **rr:burgerlijk_wetboek_beschermingsbewind#burgerlijk_wetboek_beschermingsbewind_delegation_types** (derived) — residue block r6 with the rule's YAML; in the program: the burgerlijk wetboek beschermingsbewind delegation types is *a number*. 
- **rr:burgerlijk_wetboek_beschermingsbewind#burgerlijk_wetboek_beschermingsbewind_permissions** (derived) — residue block r7 with the rule's YAML; in the program: the burgerlijk wetboek beschermingsbewind permissions is *a number*. 
- **rr:burgerlijk_wetboek_beschermingsbewind#burgerlijk_wetboek_beschermingsbewind_valid_from_dates** (derived) — residue block r8 with the rule's YAML; in the program: the burgerlijk wetboek beschermingsbewind valid from dates is *a number*. 
- **rr:burgerlijk_wetboek_beschermingsbewind#burgerlijk_wetboek_beschermingsbewind_valid_until_dates** (derived) — residue block r9 with the rule's YAML; in the program: the burgerlijk wetboek beschermingsbewind valid until dates is *a number*. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Bewindvoerder_heeft_actief_volledig_bewind_voor_rechthebbende | q_burgerlijk_wetboek_beschermingsbewind_voldoet_aan_voorwaarden | pass |  |
| Bewindvoerder_met_meerdere_rechthebbenden | q_burgerlijk_wetboek_beschermingsbewind_voldoet_aan_voorwaarden | pass |  |
| Persoon_is_geen_bewindvoerder___geen_registraties | q_burgerlijk_wetboek_beschermingsbewind_voldoet_aan_voorwaarden | pass |  |
| Bewind_is_beeindigd_door_datum_einde_in_het_verleden | q_burgerlijk_wetboek_beschermingsbewind_voldoet_aan_voorwaarden | pass |  |
| Bewind_is_beeindigd_door_status_BEEINDIGD | q_burgerlijk_wetboek_beschermingsbewind_voldoet_aan_voorwaarden | pass |  |
| Bewind_met_toekomstige_einddatum_is_nog_actief | q_burgerlijk_wetboek_beschermingsbewind_voldoet_aan_voorwaarden | pass |  |
| Gedeeltelijk_bewind___beperkt_tot_specifieke_goederen | q_burgerlijk_wetboek_beschermingsbewind_voldoet_aan_voorwaarden | pass |  |
| Combinatie_van_actief_en_beeindigd_bewind | q_burgerlijk_wetboek_beschermingsbewind_voldoet_aan_voorwaarden | pass |  |
| Bewindvoerder_krijgt_volledige_rechten_voor_financiele_zaken__Art__1_441_BW_ | q_burgerlijk_wetboek_beschermingsbewind_voldoet_aan_voorwaarden | pass |  |
| Bewind_ingegaan_voor_peildatum_is_actief | q_burgerlijk_wetboek_beschermingsbewind_voldoet_aan_voorwaarden | pass |  |
| Bewind_met_einddatum_na_peildatum_is_nog_actief | q_burgerlijk_wetboek_beschermingsbewind_voldoet_aan_voorwaarden | pass |  |


## Coverage of the law's feature files

The law's feature files state 23 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 11 (11 pass, 0 fail) and keeps 12 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 23 |
