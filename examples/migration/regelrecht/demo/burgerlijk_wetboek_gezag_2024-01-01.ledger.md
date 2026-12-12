# Migration ledger: rr_burgerlijk_wetboek_gezag

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/burgerlijk_wetboek_gezag.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-12
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 4 |
| approximated | 1 |
| residue | 9 |
| **total** | 14 |

Fidelity: **0 of 0** source test expectation(s) reproduced (0%).

**9 further expectation(s) are pending** (waits for residue r2): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:burgerlijk_wetboek_gezag#burgerlijk_wetboek_gezag_meerderjarigheid_leeftijd | derived | encoded | derived value -> a rule, the formula's names as conditions | the burgerlijk wetboek gezag meerderjarigheid leeftijd is *a number* |  |
| rr:burgerlijk_wetboek_gezag#burgerlijk_wetboek_gezag_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence | the rule burgerlijk wetboek gezag voldoet aan voorwaarden holds |  |
| rr:burgerlijk_wetboek_gezag#bevoegde_gezag_relaties | derived | residue | residue block r1 with the rule's YAML | the bevoegde gezag relaties is *a number* |  |
| rr:burgerlijk_wetboek_gezag#burgerlijk_wetboek_gezag_heeft_delegaties | derived | residue | residue block r2 with the rule's YAML | the rule burgerlijk wetboek gezag heeft delegaties holds |  |
| rr:burgerlijk_wetboek_gezag#burgerlijk_wetboek_gezag_subject_ids | derived | residue | residue block r3 with the rule's YAML | the burgerlijk wetboek gezag subject ids is *a number* |  |
| rr:burgerlijk_wetboek_gezag#burgerlijk_wetboek_gezag_subject_names | derived | residue | residue block r4 with the rule's YAML | the burgerlijk wetboek gezag subject names is *a number* |  |
| rr:burgerlijk_wetboek_gezag#burgerlijk_wetboek_gezag_subject_types | derived | residue | residue block r5 with the rule's YAML | the burgerlijk wetboek gezag subject types is *a number* |  |
| rr:burgerlijk_wetboek_gezag#burgerlijk_wetboek_gezag_delegation_types | derived | residue | residue block r6 with the rule's YAML | the burgerlijk wetboek gezag delegation types is *a number* |  |
| rr:burgerlijk_wetboek_gezag#burgerlijk_wetboek_gezag_permissions | derived | residue | residue block r7 with the rule's YAML | the burgerlijk wetboek gezag permissions is *a number* |  |
| rr:burgerlijk_wetboek_gezag#burgerlijk_wetboek_gezag_valid_from_dates | derived | residue | residue block r8 with the rule's YAML | the burgerlijk wetboek gezag valid from dates is *a number* |  |
| rr:burgerlijk_wetboek_gezag#burgerlijk_wetboek_gezag_valid_until_dates | derived | residue | residue block r9 with the rule's YAML | the burgerlijk wetboek gezag valid until dates is *a number* |  |
| rr:burgerlijk_wetboek_gezag#is_in_gezag_relaties | input | encoded | input -> a fact the scenario states | *a gezag_relaties_item* is in gezag relaties |  |
| input gezag_relaties_item | input | encoded | a name no rule defines -> a fact the scenario states | the gezag relaties item is *a value* |  |
| article 245: iteratie over variabel aantal gezagsrelaties | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | FOREACH niet beschikbaar in v0.5.1 schema; het aantal gezagsrelaties per persoon is dynamisch en kan niet vooraf worden uitgerold |

## Residue

- **rr:burgerlijk_wetboek_gezag#bevoegde_gezag_relaties** (derived) — residue block r1 with the rule's YAML; in the program: the bevoegde gezag relaties is *a number*. 
- **rr:burgerlijk_wetboek_gezag#burgerlijk_wetboek_gezag_heeft_delegaties** (derived) — residue block r2 with the rule's YAML; in the program: the rule burgerlijk wetboek gezag heeft delegaties holds. 
- **rr:burgerlijk_wetboek_gezag#burgerlijk_wetboek_gezag_subject_ids** (derived) — residue block r3 with the rule's YAML; in the program: the burgerlijk wetboek gezag subject ids is *a number*. 
- **rr:burgerlijk_wetboek_gezag#burgerlijk_wetboek_gezag_subject_names** (derived) — residue block r4 with the rule's YAML; in the program: the burgerlijk wetboek gezag subject names is *a number*. 
- **rr:burgerlijk_wetboek_gezag#burgerlijk_wetboek_gezag_subject_types** (derived) — residue block r5 with the rule's YAML; in the program: the burgerlijk wetboek gezag subject types is *a number*. 
- **rr:burgerlijk_wetboek_gezag#burgerlijk_wetboek_gezag_delegation_types** (derived) — residue block r6 with the rule's YAML; in the program: the burgerlijk wetboek gezag delegation types is *a number*. 
- **rr:burgerlijk_wetboek_gezag#burgerlijk_wetboek_gezag_permissions** (derived) — residue block r7 with the rule's YAML; in the program: the burgerlijk wetboek gezag permissions is *a number*. 
- **rr:burgerlijk_wetboek_gezag#burgerlijk_wetboek_gezag_valid_from_dates** (derived) — residue block r8 with the rule's YAML; in the program: the burgerlijk wetboek gezag valid from dates is *a number*. 
- **rr:burgerlijk_wetboek_gezag#burgerlijk_wetboek_gezag_valid_until_dates** (derived) — residue block r9 with the rule's YAML; in the program: the burgerlijk wetboek gezag valid until dates is *a number*. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|


## Coverage of the law's feature files

The law's feature files state 10 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 9 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 9 |
| not taken: a step the reader does not take | 1 |
