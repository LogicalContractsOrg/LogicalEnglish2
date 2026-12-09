# Migration ledger: rr_wgbo_vertegenwoordiger

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wgbo_vertegenwoordiger.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-08
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 3 |
| approximated | 0 |
| residue | 9 |
| **total** | 12 |

Fidelity: **14 of 14** source test expectation(s) reproduced (100%).

**13 further expectation(s) are pending** (waits for residue r2): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden |  |
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordigingen | derived | residue | residue block r1 with the rule's YAML | rs_wgbo_vertegenwoordigingen |  |
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_heeft_delegaties | derived | residue | residue block r2 with the rule's YAML | rs_wgbo_vertegenwoordiger_heeft_delegaties |  |
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_subject_ids | derived | residue | residue block r3 with the rule's YAML | rs_wgbo_vertegenwoordiger_subject_ids |  |
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_subject_names | derived | residue | residue block r4 with the rule's YAML | rs_wgbo_vertegenwoordiger_subject_names |  |
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_subject_types | derived | residue | residue block r5 with the rule's YAML | rs_wgbo_vertegenwoordiger_subject_types |  |
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_delegation_types | derived | residue | residue block r6 with the rule's YAML | rs_wgbo_vertegenwoordiger_delegation_types |  |
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_permissions | derived | residue | residue block r7 with the rule's YAML | rs_wgbo_vertegenwoordiger_permissions |  |
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_valid_from_dates | derived | residue | residue block r8 with the rule's YAML | rs_wgbo_vertegenwoordiger_valid_from_dates |  |
| rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_valid_until_dates | derived | residue | residue block r9 with the rule's YAML | rs_wgbo_vertegenwoordiger_valid_until_dates |  |
| rr:wgbo_vertegenwoordiger#is_in_familie_relaties | input | encoded | input -> a fact the scenario states | rs_is_in_familie_relaties |  |
| input familie_relaties_item | input | encoded | a name no rule defines -> a fact the scenario states | rs_familie_relaties_item |  |

## Residue

- **rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordigingen** (derived) — residue block r1 with the rule's YAML; in the program: rs_wgbo_vertegenwoordigingen. 
- **rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_heeft_delegaties** (derived) — residue block r2 with the rule's YAML; in the program: rs_wgbo_vertegenwoordiger_heeft_delegaties. 
- **rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_subject_ids** (derived) — residue block r3 with the rule's YAML; in the program: rs_wgbo_vertegenwoordiger_subject_ids. 
- **rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_subject_names** (derived) — residue block r4 with the rule's YAML; in the program: rs_wgbo_vertegenwoordiger_subject_names. 
- **rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_subject_types** (derived) — residue block r5 with the rule's YAML; in the program: rs_wgbo_vertegenwoordiger_subject_types. 
- **rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_delegation_types** (derived) — residue block r6 with the rule's YAML; in the program: rs_wgbo_vertegenwoordiger_delegation_types. 
- **rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_permissions** (derived) — residue block r7 with the rule's YAML; in the program: rs_wgbo_vertegenwoordiger_permissions. 
- **rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_valid_from_dates** (derived) — residue block r8 with the rule's YAML; in the program: rs_wgbo_vertegenwoordiger_valid_from_dates. 
- **rr:wgbo_vertegenwoordiger#wgbo_vertegenwoordiger_valid_until_dates** (derived) — residue block r9 with the rule's YAML; in the program: rs_wgbo_vertegenwoordiger_valid_until_dates. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Echtgenoot_is_WGBO_vertegenwoordiger_voor_wilsonbekwame_partner | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Geregistreerd_partner_is_WGBO_vertegenwoordiger_voor_wilsonbekwame_partner | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Ouder_is_WGBO_vertegenwoordiger_voor_wilsonbekwaam_meerderjarig_kind | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Kind_is_WGBO_vertegenwoordiger_voor_wilsonbekwame_ouder | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Broer_is_WGBO_vertegenwoordiger_voor_wilsonbekwame_zus | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Zus_is_WGBO_vertegenwoordiger_voor_wilsonbekwame_broer | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Levensgezel_is_WGBO_vertegenwoordiger__gelijk_aan_partner_in_hierarchie_ | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Persoon_zonder_familierelatie_met_wilsonbekwame_heeft_geen_WGBO_vertegenwoordiging | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Persoon_is_vertegenwoordiger_voor_meerdere_wilsonbekwame_familieleden | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| WGBO_vertegenwoordiger_krijgt_volledige_medische_beslissingsrechten | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Persoon_met_zowel_wilsbekwame_als_wilsonbekwame_familieleden | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Schriftelijk_gemachtigde_is_WGBO_vertegenwoordiger__art__7_465_lid_3_BW_ | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Grootouder_is_WGBO_vertegenwoordiger_voor_wilsonbekwaam_kleinkind__art__7_465_lid_3_BW_ | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |
| Kleinkind_is_WGBO_vertegenwoordiger_voor_wilsonbekwame_grootouder__art__7_465_lid_3_BW_ | q_wgbo_vertegenwoordiger_voldoet_aan_voorwaarden | pass |  |

