# Migration ledger: rr_kernenergiewet

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/kernenergiewet.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 17 |
| approximated | 1 |
| residue | 2 |
| **total** | 20 |

Fidelity: **6 of 6** source test expectation(s) reproduced (100%).

**4 further expectation(s) are pending** (waits for residue r2): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:kernenergiewet#aantal_deskundigen | input | encoded | input -> a fact the scenario states | rs_aantal_deskundigen |  |
| rr:kernenergiewet#activiteit_type | input | encoded | input -> a fact the scenario states | rs_activiteit_type |  |
| rr:kernenergiewet#beveiligingsplan_voldoet | input | encoded | input -> a fact the scenario states | rs_beveiligingsplan_voldoet |  |
| rr:kernenergiewet#dosis_buiten_locatie | input | encoded | input -> a fact the scenario states | rs_dosis_buiten_locatie |  |
| rr:kernenergiewet#dosislimiet_overschreden | input | encoded | input -> a fact the scenario states | rs_dosislimiet_overschreden |  |
| rr:kernenergiewet#financiele_zekerheid_bedrag | input | encoded | input -> a fact the scenario states | rs_financiele_zekerheid_bedrag |  |
| rr:kernenergiewet#financiele_zekerheid_gesteld | input | encoded | input -> a fact the scenario states | rs_financiele_zekerheid_gesteld |  |
| rr:kernenergiewet#heeft_beveiligingsplan | input | encoded | input -> a fact the scenario states | rs_heeft_beveiligingsplan |  |
| rr:kernenergiewet#heeft_noodplan | input | encoded | input -> a fact the scenario states | rs_heeft_noodplan |  |
| rr:kernenergiewet#is_nieuwe_installatie | input | encoded | input -> a fact the scenario states | rs_is_nieuwe_installatie |  |
| rr:kernenergiewet#noodplan_voldoet | input | encoded | input -> a fact the scenario states | rs_noodplan_voldoet |  |
| rr:kernenergiewet#technologie_beschrijving | input | encoded | input -> a fact the scenario states | rs_technologie_beschrijving |  |
| rr:kernenergiewet#verwachte_dosis_huid | input | encoded | input -> a fact the scenario states | rs_verwachte_dosis_huid |  |
| rr:kernenergiewet#verwachte_dosis_jaar | input | encoded | input -> a fact the scenario states | rs_verwachte_dosis_jaar |  |
| rr:kernenergiewet#kernenergiewet_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_kernenergiewet_voldoet_aan_voorwaarden |  |
| rr:kernenergiewet#vergunning_vereist | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_vergunning_vereist |  |
| rr:kernenergiewet#weigeringsgronden | derived | residue | residue block r1 with the rule's YAML | rs_weigeringsgronden |  |
| rr:kernenergiewet#vergunning_toegestaan | derived | residue | residue block r2 with the rule's YAML | rs_vergunning_toegestaan |  |
| rr:kernenergiewet#verouderde_technologie_te_beoordelen | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_verouderde_technologie_te_beoordelen |  |
| article 15: "naar het oordeel van de Autoriteit ... zal zijn verouderd" (art. 15b lid 2) | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | De tekst legt het oordeel over technologische veroudering expliciet bij de Autoriteit; er is geen norm die de engine zelf kan toepassen (geen drempel, geen lijst van verouderde technieken). verouderde_technologie_te_beoordelen signaleert wanneer de casus uit lid 2 zich voordoet (oprichting van een nieuwe installatie met een technologiebeschrijving); of die techniek verouderd zal zijn is en blijft een discretionair oordeel. |

## Residue

- **rr:kernenergiewet#weigeringsgronden** (derived) — residue block r1 with the rule's YAML; in the program: rs_weigeringsgronden. 
- **rr:kernenergiewet#vergunning_toegestaan** (derived) — residue block r2 with the rule's YAML; in the program: rs_vergunning_toegestaan. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Bezit_van_splijtstoffen_met_te_hoge_stralingsdosis | q_vergunning_vereist | pass |  |
| Nieuwe_kerninstallatie_zonder_financiële_zekerheid | q_vergunning_vereist | pass |  |
| Weigering_wegens_onvoldoende_beveiliging__art__15b_lid_1_onder_c_ | q_vergunning_vereist | pass |  |
| Verouderde_technologie_te_beoordelen_bij_oprichting_nieuwe_installatie__art__15b_lid_2_ | q_verouderde_technologie_te_beoordelen | pass |  |
| Geen_beoordeling_verouderde_technologie_zonder_technologiebeschrijving | q_verouderde_technologie_te_beoordelen | pass |  |
| Meerdere_weigeringsgronden_tegelijk__hoge_dosis_en_geen_financiële_zekerheid_ | q_vergunning_vereist | pass |  |


## Coverage of the law's feature files

The law's feature files state 16 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 6 (6 pass, 0 fail) and keeps 4 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 10 |
| not taken: a step the reader does not take | 6 |
