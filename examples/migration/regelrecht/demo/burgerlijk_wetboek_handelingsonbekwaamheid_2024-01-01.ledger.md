# Migration ledger: rr_burgerlijk_wetboek_handelingsonbekwaamheid

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/burgerlijk_wetboek_handelingsonbekwaamheid.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 2 |
| approximated | 2 |
| residue | 11 |
| **total** | 15 |

Fidelity: **2 of 2** source test expectation(s) reproduced (100%).

**10 further expectation(s) are pending** (it reads residue (is_onder_curatele), which the translation does not write; waits for residue r2): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:burgerlijk_wetboek_handelingsonbekwaamheid#burgerlijk_wetboek_handelingsonbekwaamheid_actieve_curatele | derived | residue | residue block r1 with the rule's YAML | the burgerlijk wetboek handelingsonbekwaamheid actieve curatele is *a number* |  |
| rr:burgerlijk_wetboek_handelingsonbekwaamheid#is_onder_curatele | derived | residue | residue block r2 with the rule's YAML | the case is onder curatele |  |
| rr:burgerlijk_wetboek_handelingsonbekwaamheid#is_handelingsonbekwaam | derived | approximated | derived judgment -> a rule concluding a sentence | the case is handelingsonbekwaam | it reads residue (is_onder_curatele), which the translation does not write |
| rr:burgerlijk_wetboek_handelingsonbekwaamheid#curator_bsn | derived | residue | residue block r3 with the rule's YAML | the curator bsn is *a number* |  |
| rr:burgerlijk_wetboek_handelingsonbekwaamheid#burgerlijk_wetboek_handelingsonbekwaamheid_base_permissions | derived | residue | residue block r4 with the rule's YAML | the burgerlijk wetboek handelingsonbekwaamheid base permissions is *a number* |  |
| rr:burgerlijk_wetboek_handelingsonbekwaamheid#burgerlijk_wetboek_handelingsonbekwaamheid_heeft_delegaties | derived | encoded | derived judgment -> a rule concluding a sentence | the rule burgerlijk wetboek handelingsonbekwaamheid heeft delegaties holds |  |
| rr:burgerlijk_wetboek_handelingsonbekwaamheid#burgerlijk_wetboek_handelingsonbekwaamheid_subject_ids | derived | residue | residue block r5 with the rule's YAML | the burgerlijk wetboek handelingsonbekwaamheid subject ids is *a number* |  |
| rr:burgerlijk_wetboek_handelingsonbekwaamheid#burgerlijk_wetboek_handelingsonbekwaamheid_subject_names | derived | residue | residue block r6 with the rule's YAML | the burgerlijk wetboek handelingsonbekwaamheid subject names is *a number* |  |
| rr:burgerlijk_wetboek_handelingsonbekwaamheid#burgerlijk_wetboek_handelingsonbekwaamheid_subject_types | derived | residue | residue block r7 with the rule's YAML | the burgerlijk wetboek handelingsonbekwaamheid subject types is *a number* |  |
| rr:burgerlijk_wetboek_handelingsonbekwaamheid#burgerlijk_wetboek_handelingsonbekwaamheid_delegation_types | derived | residue | residue block r8 with the rule's YAML | the burgerlijk wetboek handelingsonbekwaamheid delegation types is *a number* |  |
| rr:burgerlijk_wetboek_handelingsonbekwaamheid#burgerlijk_wetboek_handelingsonbekwaamheid_permissions | derived | residue | residue block r9 with the rule's YAML | the burgerlijk wetboek handelingsonbekwaamheid permissions is *a number* |  |
| rr:burgerlijk_wetboek_handelingsonbekwaamheid#burgerlijk_wetboek_handelingsonbekwaamheid_valid_from_dates | derived | residue | residue block r10 with the rule's YAML | the burgerlijk wetboek handelingsonbekwaamheid valid from dates is *a number* |  |
| rr:burgerlijk_wetboek_handelingsonbekwaamheid#burgerlijk_wetboek_handelingsonbekwaamheid_valid_until_dates | derived | residue | residue block r11 with the rule's YAML | the burgerlijk wetboek handelingsonbekwaamheid valid until dates is *a number* |  |
| rr:burgerlijk_wetboek_handelingsonbekwaamheid#is_in_curatele_als_curandus | input | encoded | input -> a fact the scenario states | *a curatele_als_curandus_item* is in curatele als curandus |  |
| article 381: iteratie over variabel aantal curatele-registraties (als curandus) | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | FOREACH niet beschikbaar in v0.5.1 schema; het aantal curatele-registraties is dynamisch en kan niet vooraf worden uitgerold |

## Residue

- **rr:burgerlijk_wetboek_handelingsonbekwaamheid#burgerlijk_wetboek_handelingsonbekwaamheid_actieve_curatele** (derived) — residue block r1 with the rule's YAML; in the program: the burgerlijk wetboek handelingsonbekwaamheid actieve curatele is *a number*. 
- **rr:burgerlijk_wetboek_handelingsonbekwaamheid#is_onder_curatele** (derived) — residue block r2 with the rule's YAML; in the program: the case is onder curatele. 
- **rr:burgerlijk_wetboek_handelingsonbekwaamheid#curator_bsn** (derived) — residue block r3 with the rule's YAML; in the program: the curator bsn is *a number*. 
- **rr:burgerlijk_wetboek_handelingsonbekwaamheid#burgerlijk_wetboek_handelingsonbekwaamheid_base_permissions** (derived) — residue block r4 with the rule's YAML; in the program: the burgerlijk wetboek handelingsonbekwaamheid base permissions is *a number*. 
- **rr:burgerlijk_wetboek_handelingsonbekwaamheid#burgerlijk_wetboek_handelingsonbekwaamheid_subject_ids** (derived) — residue block r5 with the rule's YAML; in the program: the burgerlijk wetboek handelingsonbekwaamheid subject ids is *a number*. 
- **rr:burgerlijk_wetboek_handelingsonbekwaamheid#burgerlijk_wetboek_handelingsonbekwaamheid_subject_names** (derived) — residue block r6 with the rule's YAML; in the program: the burgerlijk wetboek handelingsonbekwaamheid subject names is *a number*. 
- **rr:burgerlijk_wetboek_handelingsonbekwaamheid#burgerlijk_wetboek_handelingsonbekwaamheid_subject_types** (derived) — residue block r7 with the rule's YAML; in the program: the burgerlijk wetboek handelingsonbekwaamheid subject types is *a number*. 
- **rr:burgerlijk_wetboek_handelingsonbekwaamheid#burgerlijk_wetboek_handelingsonbekwaamheid_delegation_types** (derived) — residue block r8 with the rule's YAML; in the program: the burgerlijk wetboek handelingsonbekwaamheid delegation types is *a number*. 
- **rr:burgerlijk_wetboek_handelingsonbekwaamheid#burgerlijk_wetboek_handelingsonbekwaamheid_permissions** (derived) — residue block r9 with the rule's YAML; in the program: the burgerlijk wetboek handelingsonbekwaamheid permissions is *a number*. 
- **rr:burgerlijk_wetboek_handelingsonbekwaamheid#burgerlijk_wetboek_handelingsonbekwaamheid_valid_from_dates** (derived) — residue block r10 with the rule's YAML; in the program: the burgerlijk wetboek handelingsonbekwaamheid valid from dates is *a number*. 
- **rr:burgerlijk_wetboek_handelingsonbekwaamheid#burgerlijk_wetboek_handelingsonbekwaamheid_valid_until_dates** (derived) — residue block r11 with the rule's YAML; in the program: the burgerlijk wetboek handelingsonbekwaamheid valid until dates is *a number*. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Handelingsonbekwame_heeft_SELF_delegatie_met_alleen_leesrecht | q_burgerlijk_wetboek_handelingsonbekwaamheid_heeft_delegaties | pass |  |
| Handelingsbekwame_heeft_SELF_delegatie_met_volledige_rechten | q_burgerlijk_wetboek_handelingsonbekwaamheid_heeft_delegaties | pass |  |


## Coverage of the law's feature files

The law's feature files state 12 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 2 (2 pass, 0 fail) and keeps 10 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 12 |
