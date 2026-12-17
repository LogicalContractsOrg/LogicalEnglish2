# Migration ledger: rr_kernenergiewet

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/kernenergiewet.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 17 |
| approximated | 1 |
| residue | 2 |
| **total** | 20 |

Fidelity: **9 of 9** source test expectation(s) reproduced (100%).

**10 further expectation(s) are pending** (waits for residue r1; waits for residue r2): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:kernenergiewet#aantal_deskundigen | input | encoded | input -> a fact the scenario states | the aantal deskundigen is *a number* |  |
| rr:kernenergiewet#activiteit_type | input | encoded | input -> a fact the scenario states | the activiteit type is *a text* |  |
| rr:kernenergiewet#beveiligingsplan_voldoet | input | encoded | input -> a fact the scenario states | the rule beveiligingsplan voldoet holds |  |
| rr:kernenergiewet#dosis_buiten_locatie | input | encoded | input -> a fact the scenario states | the dosis buiten locatie is *a number* |  |
| rr:kernenergiewet#dosislimiet_overschreden | input | encoded | input -> a fact the scenario states | the rule dosislimiet overschreden holds |  |
| rr:kernenergiewet#financiele_zekerheid_bedrag | input | encoded | input -> a fact the scenario states | the financiele zekerheid bedrag is *a number* |  |
| rr:kernenergiewet#financiele_zekerheid_gesteld | input | encoded | input -> a fact the scenario states | the rule financiele zekerheid gesteld holds |  |
| rr:kernenergiewet#heeft_beveiligingsplan | input | encoded | input -> a fact the scenario states | the rule heeft beveiligingsplan holds |  |
| rr:kernenergiewet#heeft_noodplan | input | encoded | input -> a fact the scenario states | the rule heeft noodplan holds |  |
| rr:kernenergiewet#is_nieuwe_installatie | input | encoded | input -> a fact the scenario states | the case is nieuwe installatie |  |
| rr:kernenergiewet#noodplan_voldoet | input | encoded | input -> a fact the scenario states | the rule noodplan voldoet holds |  |
| rr:kernenergiewet#technologie_beschrijving | input | encoded | input -> a fact the scenario states | the technologie beschrijving is *a text* |  |
| rr:kernenergiewet#verwachte_dosis_huid | input | encoded | input -> a fact the scenario states | the verwachte dosis huid is *a number* |  |
| rr:kernenergiewet#verwachte_dosis_jaar | input | encoded | input -> a fact the scenario states | the verwachte dosis jaar is *a number* |  |
| rr:kernenergiewet#kernenergiewet_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence | the rule kernenergiewet voldoet aan voorwaarden holds |  |
| rr:kernenergiewet#vergunning_vereist | derived | encoded | derived judgment -> a rule concluding a sentence | the rule vergunning vereist holds |  |
| rr:kernenergiewet#weigeringsgronden | derived | residue | residue block r1 with the rule's YAML | the weigeringsgronden is *a number* |  |
| rr:kernenergiewet#vergunning_toegestaan | derived | residue | residue block r2 with the rule's YAML | the rule vergunning toegestaan holds |  |
| rr:kernenergiewet#verouderde_technologie_te_beoordelen | derived | encoded | derived judgment -> a rule concluding a sentence | the rule verouderde technologie te beoordelen holds |  |
| article 15: "naar het oordeel van de Autoriteit ... zal zijn verouderd" (art. 15b lid 2) | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | De tekst legt het oordeel over technologische veroudering expliciet bij de Autoriteit; er is geen norm die de engine zelf kan toepassen (geen drempel, geen lijst van verouderde technieken). verouderde_technologie_te_beoordelen signaleert wanneer de casus uit lid 2 zich voordoet (oprichting van een nieuwe installatie met een technologiebeschrijving); of die techniek verouderd zal zijn is en blijft een discretionair oordeel. |

## Residue

- **rr:kernenergiewet#weigeringsgronden** (derived) — residue block r1 with the rule's YAML; in the program: the weigeringsgronden is *a number*. 
- **rr:kernenergiewet#vergunning_toegestaan** (derived) — residue block r2 with the rule's YAML; in the program: the rule vergunning toegestaan holds. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Transport_van_splijtstoffen_met_voldoende_dosis_en_financiële_zekerheid | q_vergunning_vereist | pass |  |
| Bezit_van_splijtstoffen_met_te_hoge_stralingsdosis | q_vergunning_vereist | pass |  |
| Nieuwe_kerninstallatie_zonder_financiële_zekerheid | q_vergunning_vereist | pass |  |
| Exploitatie_van_kerninstallatie_met_alle_voorwaarden_voldaan | q_vergunning_vereist | pass |  |
| Transport_van_ertsen_met_lage_stralingsdosis | q_vergunning_vereist | pass |  |
| Weigering_wegens_onvoldoende_beveiliging__art__15b_lid_1_onder_c_ | q_vergunning_vereist | pass |  |
| Verouderde_technologie_te_beoordelen_bij_oprichting_nieuwe_installatie__art__15b_lid_2_ | q_verouderde_technologie_te_beoordelen | pass |  |
| Geen_beoordeling_verouderde_technologie_zonder_technologiebeschrijving | q_verouderde_technologie_te_beoordelen | pass |  |
| Meerdere_weigeringsgronden_tegelijk__hoge_dosis_en_geen_financiële_zekerheid_ | q_vergunning_vereist | pass |  |


## Coverage of the law's feature files

The law's feature files state 19 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 9 (9 pass, 0 fail) and keeps 10 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 19 |
