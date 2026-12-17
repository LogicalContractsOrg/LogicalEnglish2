# Migration ledger: rr_wgbo_vertegenwoordiger

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wgbo_vertegenwoordiger.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 3 |
| approximated | 3 |
| residue | 9 |
| **total** | 15 |

Fidelity: **17 of 17** source test expectation(s) reproduced (100%).

**19 further expectation(s) are pending** (waits for residue r2; waits for residue r3): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence | the rule wgbo vertegenwoordiger voldoet aan voorwaarden holds |  |
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordigingen | derived | residue | residue block r1 with the rule's YAML | the wgbo vertegenwoordigingen is *a number* |  |
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_heeft_delegaties | derived | residue | residue block r2 with the rule's YAML | the rule wgbo vertegenwoordiger heeft delegaties holds |  |
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_subject_ids | derived | residue | residue block r3 with the rule's YAML | the wgbo vertegenwoordiger subject ids is *a number* |  |
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_subject_names | derived | residue | residue block r4 with the rule's YAML | the wgbo vertegenwoordiger subject names is *a number* |  |
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_subject_types | derived | residue | residue block r5 with the rule's YAML | the wgbo vertegenwoordiger subject types is *a number* |  |
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_delegation_types | derived | residue | residue block r6 with the rule's YAML | the wgbo vertegenwoordiger delegation types is *a number* |  |
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_permissions | derived | residue | residue block r7 with the rule's YAML | the wgbo vertegenwoordiger permissions is *a number* |  |
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_valid_from_dates | derived | residue | residue block r8 with the rule's YAML | the wgbo vertegenwoordiger valid from dates is *a number* |  |
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_valid_until_dates | derived | residue | residue block r9 with the rule's YAML | the wgbo vertegenwoordiger valid until dates is *a number* |  |
| rr:wgbo_vertegenwoordiger#is_in_familie_relaties | input | encoded | input -> a fact the scenario states | *a familie_relaties_item* is in familie relaties |  |
| input familie_relaties_item | input | encoded | a name no rule defines -> a fact the scenario states | the familie relaties item is *a value* |  |
| article 465: iteratie over variabel aantal WGBO-vertegenwoordigingen | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | FOREACH niet beschikbaar in v0.5.1 schema; het aantal vertegenwoordigingsrelaties is dynamisch en kan niet vooraf worden uitgerold |
| article 465: Art. 7:465 lid 1 en 2 BW ("indien de patiënt de leeftijd van twaalf jaren nog niet heeft bereikt ... jegens de ouders die het gezag over de patiënt uitoefenen dan wel jegens zijn voogd" resp. "tenzij zodanige patiënt meerderjarig is en onder curatele staat of ten behoeve van hem het mentorschap is ingesteld, in welke gevallen nakoming jegens de curator of de mentor geschiedt") | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | Deze leden vergen, per patiënt in $familie_relaties, een opzoeking in burgerlijk_wetboek_gezag (patiënt onder de twaalf) resp. burgerlijk_wetboek_curatele en burgerlijk_wetboek_mentorschap (patiënt meerderjarig en wilsonbekwaam). Een cross-law `source` wordt eenmalig bij het inladen van een input opgelost met de actie-parameters (bv. $bsn); er is geen operatie om die aanroep te herhalen per item van een FOREACH over $familie_relaties met het bsn van dat item als parameter. Zonder die opzoeking kan de actie niet vaststellen of lid 3 (de rangorde die deze actie wel modelleert) hier toepassing mist doordat lid 1 of 2 al voorziet. |
| article 465: nullable veld binnen een item van de array-input $familie_relaties (bv. of een specifieke relatie schriftelijk is gemachtigd, of "dat niet wenst") | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | `nullable` is in dit schema alleen declareerbaar op een top-level input of output, niet op een veld binnen een item van een array. De afwezigheid van een schriftelijk gemachtigde ("ontbreekt zodanige persoon") wordt daarom getoetst als "geen enkele relatie in de lijst heeft is_gemachtigd true", niet als een nullable veld. |

## Residue

- **rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordigingen** (derived) — residue block r1 with the rule's YAML; in the program: the wgbo vertegenwoordigingen is *a number*. 
- **rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_heeft_delegaties** (derived) — residue block r2 with the rule's YAML; in the program: the rule wgbo vertegenwoordiger heeft delegaties holds. 
- **rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_subject_ids** (derived) — residue block r3 with the rule's YAML; in the program: the wgbo vertegenwoordiger subject ids is *a number*. 
- **rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_subject_names** (derived) — residue block r4 with the rule's YAML; in the program: the wgbo vertegenwoordiger subject names is *a number*. 
- **rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_subject_types** (derived) — residue block r5 with the rule's YAML; in the program: the wgbo vertegenwoordiger subject types is *a number*. 
- **rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_delegation_types** (derived) — residue block r6 with the rule's YAML; in the program: the wgbo vertegenwoordiger delegation types is *a number*. 
- **rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_permissions** (derived) — residue block r7 with the rule's YAML; in the program: the wgbo vertegenwoordiger permissions is *a number*. 
- **rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_valid_from_dates** (derived) — residue block r8 with the rule's YAML; in the program: the wgbo vertegenwoordiger valid from dates is *a number*. 
- **rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_valid_until_dates** (derived) — residue block r9 with the rule's YAML; in the program: the wgbo vertegenwoordiger valid until dates is *a number*. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Echtgenoot_is_WGBO_vertegenwoordiger_voor_wilsonbekwame_partner | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Geregistreerd_partner_is_WGBO_vertegenwoordiger_voor_wilsonbekwame_partner | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Patient_is_wilsbekwaam___geen_WGBO_vertegenwoordiging | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Ouder_is_WGBO_vertegenwoordiger_voor_wilsonbekwaam_meerderjarig_kind | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Kind_is_WGBO_vertegenwoordiger_voor_wilsonbekwame_ouder | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Broer_is_WGBO_vertegenwoordiger_voor_wilsonbekwame_zus | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Zus_is_WGBO_vertegenwoordiger_voor_wilsonbekwame_broer | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Levensgezel_is_WGBO_vertegenwoordiger__gelijk_aan_partner_in_hierarchie_ | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Persoon_zonder_familierelatie_met_wilsonbekwame_heeft_geen_WGBO_vertegenwoordiging | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Persoon_is_vertegenwoordiger_voor_meerdere_wilsonbekwame_familieleden | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Neef_nicht_is_geen_geldige_WGBO_vertegenwoordiger | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| WGBO_vertegenwoordiger_krijgt_volledige_medische_beslissingsrechten | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Persoon_met_zowel_wilsbekwame_als_wilsonbekwame_familieleden | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Schriftelijk_gemachtigde_is_WGBO_vertegenwoordiger__art__7_465_lid_3_BW_ | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Echtgenoot_die_niet_wenst_op_te_treden_is_geen_WGBO_vertegenwoordiger__art__7_465_lid_3_BW_ | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Grootouder_is_WGBO_vertegenwoordiger_voor_wilsonbekwaam_kleinkind__art__7_465_lid_3_BW_ | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Kleinkind_is_WGBO_vertegenwoordiger_voor_wilsonbekwame_grootouder__art__7_465_lid_3_BW_ | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |


## Coverage of the law's feature files

The law's feature files state 36 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 17 (17 pass, 0 fail) and keeps 19 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 36 |
