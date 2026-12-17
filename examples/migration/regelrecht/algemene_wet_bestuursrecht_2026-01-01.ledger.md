# Migration ledger: rr_algemene_wet_bestuursrecht

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/algemene_wet_bestuursrecht.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 42 |
| approximated | 22 |
| residue | 11 |
| **total** | 75 |

Fidelity: **9 of 9** source test expectation(s) reproduced (100%).

**20 further expectation(s) are pending** (it reads residue (bekendmaking_datum), which the translation does not write; it reads residue (bekendmaking_datum, in_de_plaats_gesteld_besluit), which the translation does not write; it reads residue (bekendmaking_datum, in_de_plaats_gesteld_primair_besluit), which the translation does not write): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:algemene_wet_bestuursrecht#aanvraag_ondertekend | input | encoded | input -> a fact the scenario states | the rule aanvraag ondertekend holds |  |
| rr:algemene_wet_bestuursrecht#adres_aanvrager | input | encoded | input -> a fact the scenario states | the adres aanvrager is *a text* |  |
| rr:algemene_wet_bestuursrecht#adres_indiener | input | encoded | input -> a fact the scenario states | the adres indiener is *a text* |  |
| rr:algemene_wet_bestuursrecht#besluit_basis | input | encoded | input -> a fact the scenario states | the besluit basis is *a text* |  |
| rr:algemene_wet_bestuursrecht#besluit_taken_on | input | encoded | input -> a fact the scenario states | the besluit taken on is *a text* |  |
| rr:algemene_wet_bestuursrecht#bestreden_besluit_outputs | input | encoded | input -> a fact the scenario states | the bestreden besluit outputs is *a text* |  |
| rr:algemene_wet_bestuursrecht#bezwaar_of_beroepschrift_ondertekend | input | encoded | input -> a fact the scenario states | the rule bezwaar of beroepschrift ondertekend holds |  |
| rr:algemene_wet_bestuursrecht#dagtekening | input | encoded | input -> a fact the scenario states | the dagtekening is *a date* |  |
| rr:algemene_wet_bestuursrecht#dagtekening_bezwaar_of_beroepschrift | input | encoded | input -> a fact the scenario states | the dagtekening bezwaar of beroepschrift is *a date* |  |
| rr:algemene_wet_bestuursrecht#datum_ontvangst | input | encoded | input -> a fact the scenario states | the datum ontvangst is *a date* |  |
| rr:algemene_wet_bestuursrecht#datum_ontvangst_bezwaar_of_beroepschrift | input | encoded | input -> a fact the scenario states | the datum ontvangst bezwaar of beroepschrift is *a date* |  |
| rr:algemene_wet_bestuursrecht#elektronisch_bereikbaar_kenbaar_gemaakt | input | encoded | input -> a fact the scenario states | the rule elektronisch bereikbaar kenbaar gemaakt holds |  |
| rr:algemene_wet_bestuursrecht#geschonden_rechtsregel | input | encoded | input -> a fact the scenario states | the geschonden rechtsregel is *a text* |  |
| rr:algemene_wet_bestuursrecht#gevraagde_beschikking | input | encoded | input -> a fact the scenario states | the gevraagde beschikking is *a text* |  |
| rr:algemene_wet_bestuursrecht#grond_afzien_van_horen | input | encoded | input -> a fact the scenario states | the grond afzien van horen is *a text* |  |
| rr:algemene_wet_bestuursrecht#gronden_bezwaar_of_beroep | input | encoded | input -> a fact the scenario states | the gronden bezwaar of beroep is *a text* |  |
| rr:algemene_wet_bestuursrecht#heroverweging_outputs | input | encoded | input -> a fact the scenario states | the heroverweging outputs is *a text* |  |
| rr:algemene_wet_bestuursrecht#indiener_beroepschrift_niet_in_verzuim | input | encoded | input -> a fact the scenario states | the rule indiener beroepschrift niet in verzuim holds |  |
| rr:algemene_wet_bestuursrecht#indiener_bezwaarschrift_is_belanghebbende | input | encoded | input -> a fact the scenario states | the rule indiener bezwaarschrift is belanghebbende holds |  |
| rr:algemene_wet_bestuursrecht#indiener_bezwaarschrift_niet_in_verzuim | input | encoded | input -> a fact the scenario states | the rule indiener bezwaarschrift niet in verzuim holds |  |
| rr:algemene_wet_bestuursrecht#indiener_is_belanghebbende | input | encoded | input -> a fact the scenario states | the rule indiener is belanghebbende holds |  |
| rr:algemene_wet_bestuursrecht#naam_aanvrager | input | encoded | input -> a fact the scenario states | the naam aanvrager is *a text* |  |
| rr:algemene_wet_bestuursrecht#naam_indiener | input | encoded | input -> a fact the scenario states | the naam indiener is *a text* |  |
| rr:algemene_wet_bestuursrecht#omschrijving_bestreden_besluit | input | encoded | input -> a fact the scenario states | the omschrijving bestreden besluit is *a text* |  |
| rr:algemene_wet_bestuursrecht#rechtsgevolgen_in_stand | input | encoded | input -> a fact the scenario states | the rule rechtsgevolgen in stand holds |  |
| rr:algemene_wet_bestuursrecht#rechtsregel_geschonden | input | encoded | input -> a fact the scenario states | the rule rechtsregel geschonden holds |  |
| rr:algemene_wet_bestuursrecht#termijn_nieuw_besluit | input | encoded | input -> a fact the scenario states | the termijn nieuw besluit is *a date* |  |
| rr:algemene_wet_bestuursrecht#uitspraak_treedt_in_de_plaats | input | encoded | input -> a fact the scenario states | the rule uitspraak treedt in de plaats holds |  |
| rr:algemene_wet_bestuursrecht#elektronisch_verzenden_toegestaan | derived | encoded | derived judgment -> a rule concluding a sentence | the rule elektronisch verzenden toegestaan holds |  |
| rr:algemene_wet_bestuursrecht#bekendmaking_datum | derived | residue | residue block r1 with the rule's YAML | the bekendmaking datum is *a date* |  |
| rr:algemene_wet_bestuursrecht#rechtsmiddel | derived | residue | residue block r2 with the rule's YAML | the rechtsmiddel is *a text* |  |
| rr:algemene_wet_bestuursrecht#rechtsmiddel_door | derived | residue | residue block r3 with the rule's YAML | the rechtsmiddel door is *a text* |  |
| rr:algemene_wet_bestuursrecht#rechtsmiddel_bij | derived | residue | residue block r4 with the rule's YAML | the rechtsmiddel bij is *a text* |  |
| rr:algemene_wet_bestuursrecht#termijn_einddatum | derived | approximated | derived value -> a rule, the formula's names as conditions | the termijn einddatum is *a date* | it reads residue (bekendmaking_datum), which the translation does not write |
| rr:algemene_wet_bestuursrecht#motivering_vereist | derived | encoded | derived judgment -> a rule concluding a sentence | the rule motivering vereist holds |  |
| rr:algemene_wet_bestuursrecht#wettelijk_voorschrift | derived | encoded | derived value -> a rule, the formula's names as conditions | the wettelijk voorschrift is *a text* |  |
| rr:algemene_wet_bestuursrecht#aanvraag_bevat_wat_artikel_4_2_eist | derived | encoded | derived judgment -> a rule concluding a sentence | the rule aanvraag bevat wat artikel 4 2 eist holds |  |
| rr:algemene_wet_bestuursrecht#algemene_wet_bestuursrecht_uiterste_beslisdatum | derived | encoded | derived value -> a rule, the formula's names as conditions | the algemene wet bestuursrecht uiterste beslisdatum is *a date* |  |
| rr:algemene_wet_bestuursrecht#redelijke_beslistermijn_einddatum | derived | encoded | derived value -> a rule, the formula's names as conditions | the redelijke beslistermijn einddatum is *a date* |  |
| rr:algemene_wet_bestuursrecht#bezwaar_of_beroepschrift_bevat_wat_artikel_6_5_eist | derived | encoded | derived judgment -> a rule concluding a sentence | the rule bezwaar of beroepschrift bevat wat artikel 6 5 eist holds |  |
| rr:algemene_wet_bestuursrecht#algemene_wet_bestuursrecht_termijn_weken | derived | encoded | derived value -> a rule, the formula's names as conditions | the algemene wet bestuursrecht termijn weken is *a number* |  |
| rr:algemene_wet_bestuursrecht#termijn_startdatum | derived | approximated | derived value -> a rule, the formula's names as conditions | the termijn startdatum is *a date* | it reads residue (bekendmaking_datum), which the translation does not write |
| rr:algemene_wet_bestuursrecht#laatste_dag_termijn | derived | approximated | derived value -> a rule, the formula's names as conditions | the laatste dag termijn is *a date* | it reads residue (bekendmaking_datum), which the translation does not write |
| rr:algemene_wet_bestuursrecht#bezwaar_of_beroepschrift_tijdig_ingediend | derived | approximated | derived judgment -> a rule concluding a sentence | the rule bezwaar of beroepschrift tijdig ingediend holds | it reads residue (bekendmaking_datum), which the translation does not write |
| rr:algemene_wet_bestuursrecht#rechtsmiddel | derived | residue | residue block r2 with the rule's YAML | the rechtsmiddel is *a text* |  |
| rr:algemene_wet_bestuursrecht#rechtsmiddel_door | derived | residue | residue block r3 with the rule's YAML | the rechtsmiddel door is *a text* |  |
| rr:algemene_wet_bestuursrecht#rechtsmiddel_bij | derived | residue | residue block r4 with the rule's YAML | the rechtsmiddel bij is *a text* |  |
| rr:algemene_wet_bestuursrecht#termijn_einddatum | derived | approximated | derived value -> a rule, the formula's names as conditions | the termijn einddatum is *a date* | it reads residue (bekendmaking_datum), which the translation does not write |
| rr:algemene_wet_bestuursrecht#bezwaar_gaat_voor | derived | encoded | derived judgment -> a rule concluding a sentence | the rule bezwaar gaat voor holds |  |
| rr:algemene_wet_bestuursrecht#beslistermijn_bezwaar_einddatum | derived | approximated | derived value -> a rule, the formula's names as conditions | the beslistermijn bezwaar einddatum is *a date* | it reads residue (bekendmaking_datum), which the translation does not write |
| rr:algemene_wet_bestuursrecht#bezwaar_ontvankelijk | derived | approximated | derived judgment -> a rule concluding a sentence | the rule bezwaar ontvankelijk holds | it reads residue (bekendmaking_datum), which the translation does not write |
| rr:algemene_wet_bestuursrecht#heroverweging_geeft_aanleiding | derived | approximated | derived judgment -> a rule concluding a sentence | the rule heroverweging geeft aanleiding holds | it reads residue (bekendmaking_datum), which the translation does not write |
| rr:algemene_wet_bestuursrecht#bestreden_besluit_herroepen | derived | approximated | derived judgment -> a rule concluding a sentence | the rule bestreden besluit herroepen holds | it reads residue (bekendmaking_datum), which the translation does not write |
| rr:algemene_wet_bestuursrecht#nieuw_besluit | derived | residue | residue block r5 with the rule's YAML | the nieuw besluit is *a number* |  |
| rr:algemene_wet_bestuursrecht#grond_afzien_van_horen_vermelden | derived | encoded | derived value -> a rule, the formula's names as conditions | the grond afzien van horen vermelden is *a text* |  |
| rr:algemene_wet_bestuursrecht#beroep_ontvankelijk | derived | approximated | derived judgment -> a rule concluding a sentence | the rule beroep ontvankelijk holds | it reads residue (bekendmaking_datum), which the translation does not write |
| rr:algemene_wet_bestuursrecht#beroep_gegrond | derived | approximated | derived judgment -> a rule concluding a sentence | the rule beroep gegrond holds | it reads residue (bekendmaking_datum), which the translation does not write |
| rr:algemene_wet_bestuursrecht#uitspraak_strekt_tot | derived | approximated | derived value -> a rule, the formula's names as conditions | the uitspraak strekt tot is *a text* | it reads residue (bekendmaking_datum), which the translation does not write |
| rr:algemene_wet_bestuursrecht#geschonden_geoordeelde_rechtsregel | derived | approximated | derived value -> a rule, the formula's names as conditions | the geschonden geoordeelde rechtsregel is *a text* | it reads residue (bekendmaking_datum), which the translation does not write |
| rr:algemene_wet_bestuursrecht#bestreden_besluit_vernietigd | derived | approximated | derived judgment -> a rule concluding a sentence | the rule bestreden besluit vernietigd holds | it reads residue (bekendmaking_datum), which the translation does not write |
| rr:algemene_wet_bestuursrecht#rechtsgevolgen_vernietigd | derived | approximated | derived judgment -> a rule concluding a sentence | the rule rechtsgevolgen vernietigd holds | it reads residue (bekendmaking_datum), which the translation does not write |
| rr:algemene_wet_bestuursrecht#opdracht_nieuw_besluit | derived | approximated | derived judgment -> a rule concluding a sentence | the rule opdracht nieuw besluit holds | it reads residue (bekendmaking_datum, in_de_plaats_gesteld_besluit), which the translation does not write |
| rr:algemene_wet_bestuursrecht#termijn_nieuw_besluit_einddatum | derived | approximated | derived value -> a rule, the formula's names as conditions | the termijn nieuw besluit einddatum is *a date* | it reads residue (bekendmaking_datum, in_de_plaats_gesteld_besluit), which the translation does not write |
| rr:algemene_wet_bestuursrecht#uitspraak_in_de_plaats | derived | approximated | derived value -> a rule, the formula's names as conditions | the uitspraak in de plaats is *a number* | it reads residue (bekendmaking_datum, in_de_plaats_gesteld_besluit), which the translation does not write |
| rr:algemene_wet_bestuursrecht#primair_besluit_in_de_plaats | derived | approximated | derived value -> a rule, the formula's names as conditions | the primair besluit in de plaats is *a number* | it reads residue (bekendmaking_datum, in_de_plaats_gesteld_primair_besluit), which the translation does not write |
| rr:algemene_wet_bestuursrecht#vernietiging_bestreden_besluit | derived | encoded | derived judgment -> a rule concluding a sentence | the rule vernietiging bestreden besluit holds |  |
| rr:algemene_wet_bestuursrecht#vernietiging_rechtsgevolgen | derived | encoded | derived judgment -> a rule concluding a sentence | the rule vernietiging rechtsgevolgen holds |  |
| rr:algemene_wet_bestuursrecht#in_de_plaats_gesteld_besluit | derived | residue | residue block r6 with the rule's YAML | the in de plaats gesteld besluit is *a number* |  |
| rr:algemene_wet_bestuursrecht#in_de_plaats_gesteld_primair_besluit | derived | residue | residue block r7 with the rule's YAML | the in de plaats gesteld primair besluit is *a number* |  |
| rr:algemene_wet_bestuursrecht#opdracht_tot_nieuw_besluit | derived | approximated | derived judgment -> a rule concluding a sentence | the rule opdracht tot nieuw besluit holds | it reads residue (in_de_plaats_gesteld_besluit), which the translation does not write |
| rr:algemene_wet_bestuursrecht#gestelde_termijn_nieuw_besluit | derived | approximated | derived value -> a rule, the formula's names as conditions | the gestelde termijn nieuw besluit is *a date* | it reads residue (in_de_plaats_gesteld_besluit), which the translation does not write |
| rr:algemene_wet_bestuursrecht#namens_bestuursorgaan | derived | residue | residue block r8 with the rule's YAML | the namens bestuursorgaan is *a text* |  |
| rr:algemene_wet_bestuursrecht#wettelijke_beslistermijn | derived | encoded | derived value -> a rule, the formula's names as conditions | the wettelijke beslistermijn is *a number* |  |
| rr:algemene_wet_bestuursrecht#not_bezwaar_gaat_voor | derived | encoded | derived judgment -> a rule concluding a sentence | the rule not bezwaar gaat voor holds |  |
| rr:algemene_wet_bestuursrecht#not_beroep_ontvankelijk | derived | approximated | derived judgment -> a rule concluding a sentence | the rule not beroep ontvankelijk holds | it reads residue (bekendmaking_datum), which the translation does not write |

## Residue

- **rr:algemene_wet_bestuursrecht#bekendmaking_datum** (derived) — residue block r1 with the rule's YAML; in the program: the bekendmaking datum is *a date*. 
- **rr:algemene_wet_bestuursrecht#rechtsmiddel** (derived) — residue block r2 with the rule's YAML; in the program: the rechtsmiddel is *a text*. 
- **rr:algemene_wet_bestuursrecht#rechtsmiddel_door** (derived) — residue block r3 with the rule's YAML; in the program: the rechtsmiddel door is *a text*. 
- **rr:algemene_wet_bestuursrecht#rechtsmiddel_bij** (derived) — residue block r4 with the rule's YAML; in the program: the rechtsmiddel bij is *a text*. 
- **rr:algemene_wet_bestuursrecht#rechtsmiddel** (derived) — residue block r2 with the rule's YAML; in the program: the rechtsmiddel is *a text*. 
- **rr:algemene_wet_bestuursrecht#rechtsmiddel_door** (derived) — residue block r3 with the rule's YAML; in the program: the rechtsmiddel door is *a text*. 
- **rr:algemene_wet_bestuursrecht#rechtsmiddel_bij** (derived) — residue block r4 with the rule's YAML; in the program: the rechtsmiddel bij is *a text*. 
- **rr:algemene_wet_bestuursrecht#nieuw_besluit** (derived) — residue block r5 with the rule's YAML; in the program: the nieuw besluit is *a number*. 
- **rr:algemene_wet_bestuursrecht#in_de_plaats_gesteld_besluit** (derived) — residue block r6 with the rule's YAML; in the program: the in de plaats gesteld besluit is *a number*. 
- **rr:algemene_wet_bestuursrecht#in_de_plaats_gesteld_primair_besluit** (derived) — residue block r7 with the rule's YAML; in the program: the in de plaats gesteld primair besluit is *a number*. 
- **rr:algemene_wet_bestuursrecht#namens_bestuursorgaan** (derived) — residue block r8 with the rule's YAML; in the program: the namens bestuursorgaan is *a text*. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Objection_comes_first_against_a_decision_not_taken_on_objection | q_bezwaar_gaat_voor | pass |  |
| No_objection_against_a_decision_taken_on_objection | q_bezwaar_gaat_voor | pass |  |
| The_announcement_states_the_statutory_basis_and_the_last_day_of_the_period | q_wettelijk_voorschrift | pass |  |
| An_addressee_who_made_it_known_may_receive_the_message_electronically | q_elektronisch_verzenden_toegestaan | pass |  |
| An_addressee_who_did_not_make_it_known_may_not | q_elektronisch_verzenden_toegestaan | pass |  |
| An_addressee_of_whom_it_is_not_known_may_not | q_elektronisch_verzenden_toegestaan | pass |  |
| Whether_the_addressee_made_it_known_is_a_fact_the_caller_supplies | q_elektronisch_verzenden_toegestaan | pass |  |
| Without_a_term_set_by_statutory_provision_the_decision_is_due_eight_weeks_after_receipt | q_algemene_wet_bestuursrecht_uiterste_beslisdatum | pass |  |
| Without_a_term_set_by_statutory_provision_the_decision_is_due_eight_weeks_after_receipt | q_redelijke_beslistermijn_einddatum | pass |  |


## Coverage of the law's feature files

The law's feature files state 29 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 9 (9 pass, 0 fail) and keeps 20 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 24 |
| taken: is absent or is unknown (an expectation of no answer, when the twin computes the output) | 5 |
