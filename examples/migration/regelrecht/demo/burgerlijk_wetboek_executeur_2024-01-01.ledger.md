# Migration ledger: rr_burgerlijk_wetboek_executeur

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/burgerlijk_wetboek_executeur.yaml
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

Fidelity: **9 of 9** source test expectation(s) reproduced (100%).

**12 further expectation(s) are pending** (waits for residue r2; waits for residue r3): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:burgerlijk_wetboek_executeur#burgerlijk_wetboek_executeur_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence | the rule burgerlijk wetboek executeur voldoet aan voorwaarden holds |  |
| rr:burgerlijk_wetboek_executeur#actief_executeurschap | derived | residue | residue block r1 with the rule's YAML | the actief executeurschap is *a number* |  |
| rr:burgerlijk_wetboek_executeur#burgerlijk_wetboek_executeur_heeft_delegaties | derived | residue | residue block r2 with the rule's YAML | the rule burgerlijk wetboek executeur heeft delegaties holds |  |
| rr:burgerlijk_wetboek_executeur#burgerlijk_wetboek_executeur_subject_ids | derived | residue | residue block r3 with the rule's YAML | the burgerlijk wetboek executeur subject ids is *a number* |  |
| rr:burgerlijk_wetboek_executeur#burgerlijk_wetboek_executeur_subject_names | derived | residue | residue block r4 with the rule's YAML | the burgerlijk wetboek executeur subject names is *a number* |  |
| rr:burgerlijk_wetboek_executeur#burgerlijk_wetboek_executeur_subject_types | derived | residue | residue block r5 with the rule's YAML | the burgerlijk wetboek executeur subject types is *a number* |  |
| rr:burgerlijk_wetboek_executeur#burgerlijk_wetboek_executeur_delegation_types | derived | residue | residue block r6 with the rule's YAML | the burgerlijk wetboek executeur delegation types is *a number* |  |
| rr:burgerlijk_wetboek_executeur#burgerlijk_wetboek_executeur_permissions | derived | residue | residue block r7 with the rule's YAML | the burgerlijk wetboek executeur permissions is *a number* |  |
| rr:burgerlijk_wetboek_executeur#burgerlijk_wetboek_executeur_valid_from_dates | derived | residue | residue block r8 with the rule's YAML | the burgerlijk wetboek executeur valid from dates is *a number* |  |
| rr:burgerlijk_wetboek_executeur#burgerlijk_wetboek_executeur_valid_until_dates | derived | residue | residue block r9 with the rule's YAML | the burgerlijk wetboek executeur valid until dates is *a number* |  |
| rr:burgerlijk_wetboek_executeur#is_in_executeur_registraties | input | encoded | input -> a fact the scenario states | *an executeur_registraties_item* is in executeur registraties |  |
| input executeur_registraties_item | input | encoded | a name no rule defines -> a fact the scenario states | the executeur registraties item is *a value* |  |
| article 144: iteratie over variabel aantal executeurschap-registraties | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | FOREACH niet beschikbaar in v0.5.1 schema; het aantal actieve executeurschappen is dynamisch en kan niet vooraf worden uitgerold |

## Residue

- **rr:burgerlijk_wetboek_executeur#actief_executeurschap** (derived) — residue block r1 with the rule's YAML; in the program: the actief executeurschap is *a number*. 
- **rr:burgerlijk_wetboek_executeur#burgerlijk_wetboek_executeur_heeft_delegaties** (derived) — residue block r2 with the rule's YAML; in the program: the rule burgerlijk wetboek executeur heeft delegaties holds. 
- **rr:burgerlijk_wetboek_executeur#burgerlijk_wetboek_executeur_subject_ids** (derived) — residue block r3 with the rule's YAML; in the program: the burgerlijk wetboek executeur subject ids is *a number*. 
- **rr:burgerlijk_wetboek_executeur#burgerlijk_wetboek_executeur_subject_names** (derived) — residue block r4 with the rule's YAML; in the program: the burgerlijk wetboek executeur subject names is *a number*. 
- **rr:burgerlijk_wetboek_executeur#burgerlijk_wetboek_executeur_subject_types** (derived) — residue block r5 with the rule's YAML; in the program: the burgerlijk wetboek executeur subject types is *a number*. 
- **rr:burgerlijk_wetboek_executeur#burgerlijk_wetboek_executeur_delegation_types** (derived) — residue block r6 with the rule's YAML; in the program: the burgerlijk wetboek executeur delegation types is *a number*. 
- **rr:burgerlijk_wetboek_executeur#burgerlijk_wetboek_executeur_permissions** (derived) — residue block r7 with the rule's YAML; in the program: the burgerlijk wetboek executeur permissions is *a number*. 
- **rr:burgerlijk_wetboek_executeur#burgerlijk_wetboek_executeur_valid_from_dates** (derived) — residue block r8 with the rule's YAML; in the program: the burgerlijk wetboek executeur valid from dates is *a number*. 
- **rr:burgerlijk_wetboek_executeur#burgerlijk_wetboek_executeur_valid_until_dates** (derived) — residue block r9 with the rule's YAML; in the program: the burgerlijk wetboek executeur valid until dates is *a number*. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Executeur_heeft_actieve_nalatenschap | q_burgerlijk_wetboek_executeur_voldoet_aan_voorwaarden | pass |  |
| Persoon_is_geen_executeur | q_burgerlijk_wetboek_executeur_voldoet_aan_voorwaarden | pass |  |
| Nalatenschap_is_afgewikkeld__status_AFGEWIKKELD_ | q_burgerlijk_wetboek_executeur_voldoet_aan_voorwaarden | pass |  |
| Executeur_heeft_benoeming_afgewezen | q_burgerlijk_wetboek_executeur_voldoet_aan_voorwaarden | pass |  |
| Executeur_met_meerdere_actieve_nalatenschappen | q_burgerlijk_wetboek_executeur_voldoet_aan_voorwaarden | pass |  |
| Executeur_met_mix_van_actieve_en_afgewikkelde_nalatenschappen | q_burgerlijk_wetboek_executeur_voldoet_aan_voorwaarden | pass |  |
| Executeurschap_met_einddatum_in_de_toekomst_blijft_actief | q_burgerlijk_wetboek_executeur_voldoet_aan_voorwaarden | pass |  |
| Executeurschap_met_einddatum_in_het_verleden_is_niet_meer_actief | q_burgerlijk_wetboek_executeur_voldoet_aan_voorwaarden | pass |  |
| Executeur_heeft_correct_rechten_voor_nalatenschap_beheer | q_burgerlijk_wetboek_executeur_voldoet_aan_voorwaarden | pass |  |


## Coverage of the law's feature files

The law's feature files state 21 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 9 (9 pass, 0 fail) and keeps 12 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 21 |
