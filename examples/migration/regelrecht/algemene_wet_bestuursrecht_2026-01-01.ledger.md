# Migration ledger: rr_algemene_wet_bestuursrecht

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/algemene_wet_bestuursrecht.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 28 |
| approximated | 14 |
| residue | 22 |
| **total** | 64 |

Fidelity: **7 of 7** source test expectation(s) reproduced (100%).

**5 further expectation(s) are pending** (it reads residue (laatste_dag_termijn), which the translation does not write; it reads residue (wettelijke_beslistermijn), which the translation does not write; waits for residue r2; waits for residue r3; waits for residue r4): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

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
| rr:algemene_wet_bestuursrecht#gevraagde_beschikking | input | encoded | input -> a fact the scenario states | the gevraagde beschikking is *a text* |  |
| rr:algemene_wet_bestuursrecht#grond_afzien_van_horen | input | encoded | input -> a fact the scenario states | the grond afzien van horen is *a text* |  |
| rr:algemene_wet_bestuursrecht#gronden_bezwaar_of_beroep | input | encoded | input -> a fact the scenario states | the gronden bezwaar of beroep is *a text* |  |
| rr:algemene_wet_bestuursrecht#heroverweging_outputs | input | encoded | input -> a fact the scenario states | the heroverweging outputs is *a text* |  |
| rr:algemene_wet_bestuursrecht#naam_aanvrager | input | encoded | input -> a fact the scenario states | the naam aanvrager is *a text* |  |
| rr:algemene_wet_bestuursrecht#naam_indiener | input | encoded | input -> a fact the scenario states | the naam indiener is *a text* |  |
| rr:algemene_wet_bestuursrecht#omschrijving_bestreden_besluit | input | encoded | input -> a fact the scenario states | the omschrijving bestreden besluit is *a text* |  |
| rr:algemene_wet_bestuursrecht#elektronisch_verzenden_toegestaan | derived | encoded | derived judgment -> a rule concluding a sentence | the rule elektronisch verzenden toegestaan holds |  |
| rr:algemene_wet_bestuursrecht#bekendmaking_datum | derived | residue | residue block r1 with the rule's YAML | the bekendmaking datum is *a date* |  |
| rr:algemene_wet_bestuursrecht#rechtsmiddel | derived | residue | residue block r5 with the rule's YAML | the rechtsmiddel is *a text* |  |
| rr:algemene_wet_bestuursrecht#rechtsmiddel_door | derived | residue | residue block r6 with the rule's YAML | the rechtsmiddel door is *a text* |  |
| rr:algemene_wet_bestuursrecht#rechtsmiddel_bij | derived | residue | residue block r7 with the rule's YAML | the rechtsmiddel bij is *a text* |  |
| rr:algemene_wet_bestuursrecht#termijn_einddatum | derived | approximated | derived value -> a rule, the formula's names as conditions | the termijn einddatum is *a date* | it reads residue (laatste_dag_termijn), which the translation does not write |
| rr:algemene_wet_bestuursrecht#motivering_vereist | derived | encoded | derived judgment -> a rule concluding a sentence | the rule motivering vereist holds |  |
| rr:algemene_wet_bestuursrecht#wettelijk_voorschrift | derived | encoded | derived value -> a rule, the formula's names as conditions | the wettelijk voorschrift is *a text* |  |
| rr:algemene_wet_bestuursrecht#aanvraag_bevat_wat_artikel_4_2_eist | derived | encoded | derived judgment -> a rule concluding a sentence | the rule aanvraag bevat wat artikel 4 2 eist holds |  |
| rr:algemene_wet_bestuursrecht#algemene_wet_bestuursrecht_uiterste_beslisdatum | derived | approximated | derived value -> a rule, the formula's names as conditions | the algemene wet bestuursrecht uiterste beslisdatum is *a date* | it reads residue (wettelijke_beslistermijn), which the translation does not write |
| rr:algemene_wet_bestuursrecht#redelijke_beslistermijn_einddatum | derived | residue | residue block r2 with the rule's YAML | the redelijke beslistermijn einddatum is *a date* |  |
| rr:algemene_wet_bestuursrecht#bezwaar_of_beroepschrift_bevat_wat_artikel_6_5_eist | derived | encoded | derived judgment -> a rule concluding a sentence | the rule bezwaar of beroepschrift bevat wat artikel 6 5 eist holds |  |
| rr:algemene_wet_bestuursrecht#algemene_wet_bestuursrecht_termijn_weken | derived | encoded | derived value -> a rule, the formula's names as conditions | the algemene wet bestuursrecht termijn weken is *a number* |  |
| rr:algemene_wet_bestuursrecht#termijn_startdatum | derived | residue | residue block r3 with the rule's YAML | the termijn startdatum is *a date* |  |
| rr:algemene_wet_bestuursrecht#laatste_dag_termijn | derived | residue | residue block r4 with the rule's YAML | the laatste dag termijn is *a date* |  |
| rr:algemene_wet_bestuursrecht#bezwaar_of_beroepschrift_tijdig_ingediend | derived | approximated | derived judgment -> a rule concluding a sentence | the rule bezwaar of beroepschrift tijdig ingediend holds | it reads residue (laatste_dag_termijn), which the translation does not write |
| rr:algemene_wet_bestuursrecht#rechtsmiddel | derived | residue | residue block r5 with the rule's YAML | the rechtsmiddel is *a text* |  |
| rr:algemene_wet_bestuursrecht#rechtsmiddel_door | derived | residue | residue block r6 with the rule's YAML | the rechtsmiddel door is *a text* |  |
| rr:algemene_wet_bestuursrecht#rechtsmiddel_bij | derived | residue | residue block r7 with the rule's YAML | the rechtsmiddel bij is *a text* |  |
| rr:algemene_wet_bestuursrecht#termijn_einddatum | derived | approximated | derived value -> a rule, the formula's names as conditions | the termijn einddatum is *a date* | it reads residue (laatste_dag_termijn), which the translation does not write |
| rr:algemene_wet_bestuursrecht#bezwaar_gaat_voor | derived | encoded | derived judgment -> a rule concluding a sentence | the rule bezwaar gaat voor holds |  |
| rr:algemene_wet_bestuursrecht#beslistermijn_bezwaar_einddatum | derived | residue | residue block r8 with the rule's YAML | the beslistermijn bezwaar einddatum is *a date* |  |
| rr:algemene_wet_bestuursrecht#bezwaar_ontvankelijk | derived | residue | residue block r9 with the rule's YAML | the rule bezwaar ontvankelijk holds |  |
| rr:algemene_wet_bestuursrecht#heroverweging_geeft_aanleiding | derived | approximated | derived judgment -> a rule concluding a sentence | the rule heroverweging geeft aanleiding holds | it reads residue (bezwaar_ontvankelijk), which the translation does not write |
| rr:algemene_wet_bestuursrecht#bestreden_besluit_herroepen | derived | approximated | derived judgment -> a rule concluding a sentence | the rule bestreden besluit herroepen holds | it reads residue (bezwaar_ontvankelijk), which the translation does not write |
| rr:algemene_wet_bestuursrecht#nieuw_besluit | derived | residue | residue block r10 with the rule's YAML | the nieuw besluit is *a number* |  |
| rr:algemene_wet_bestuursrecht#grond_afzien_van_horen_vermelden | derived | encoded | derived value -> a rule, the formula's names as conditions | the grond afzien van horen vermelden is *a text* |  |
| rr:algemene_wet_bestuursrecht#beroep_ontvankelijk | derived | residue | residue block r11 with the rule's YAML | the rule beroep ontvankelijk holds |  |
| rr:algemene_wet_bestuursrecht#beroep_gegrond | derived | residue | residue block r12 with the rule's YAML | the rule beroep gegrond holds |  |
| rr:algemene_wet_bestuursrecht#uitspraak_strekt_tot | derived | approximated | derived value -> a rule, the formula's names as conditions | the uitspraak strekt tot is *a text* | it reads residue (beroep_gegrond, beroep_ontvankelijk), which the translation does not write |
| rr:algemene_wet_bestuursrecht#geschonden_geoordeelde_rechtsregel | derived | residue | residue block r13 with the rule's YAML | the geschonden geoordeelde rechtsregel is *a text* |  |
| rr:algemene_wet_bestuursrecht#bestreden_besluit_vernietigd | derived | approximated | derived judgment -> a rule concluding a sentence | the rule bestreden besluit vernietigd holds | it reads residue (beroep_gegrond), which the translation does not write |
| rr:algemene_wet_bestuursrecht#rechtsgevolgen_vernietigd | derived | approximated | derived judgment -> a rule concluding a sentence | the rule rechtsgevolgen vernietigd holds | it reads residue (beroep_gegrond, vernietiging_rechtsgevolgen), which the translation does not write |
| rr:algemene_wet_bestuursrecht#opdracht_nieuw_besluit | derived | approximated | derived judgment -> a rule concluding a sentence | the rule opdracht nieuw besluit holds | it reads residue (beroep_gegrond, in_de_plaats_gesteld_besluit, vernietiging_rechtsgevolgen), which the translation does not write |
| rr:algemene_wet_bestuursrecht#termijn_nieuw_besluit_einddatum | derived | approximated | derived value -> a rule, the formula's names as conditions | the termijn nieuw besluit einddatum is *a date* | it reads residue (beroep_gegrond, gestelde_termijn_nieuw_besluit, in_de_plaats_gesteld_besluit, vernietiging_rechtsgevolgen), which the translation does not write |
| rr:algemene_wet_bestuursrecht#uitspraak_in_de_plaats | derived | approximated | derived value -> a rule, the formula's names as conditions | the uitspraak in de plaats is *a number* | it reads residue (beroep_gegrond, in_de_plaats_gesteld_besluit, vernietiging_rechtsgevolgen), which the translation does not write |
| rr:algemene_wet_bestuursrecht#primair_besluit_in_de_plaats | derived | approximated | derived value -> a rule, the formula's names as conditions | the primair besluit in de plaats is *a number* | it reads residue (beroep_gegrond, in_de_plaats_gesteld_primair_besluit, vernietiging_rechtsgevolgen), which the translation does not write |
| rr:algemene_wet_bestuursrecht#vernietiging_bestreden_besluit | derived | encoded | derived judgment -> a rule concluding a sentence | the rule vernietiging bestreden besluit holds |  |
| rr:algemene_wet_bestuursrecht#vernietiging_rechtsgevolgen | derived | residue | residue block r14 with the rule's YAML | the rule vernietiging rechtsgevolgen holds |  |
| rr:algemene_wet_bestuursrecht#in_de_plaats_gesteld_besluit | derived | residue | residue block r15 with the rule's YAML | the in de plaats gesteld besluit is *a number* |  |
| rr:algemene_wet_bestuursrecht#in_de_plaats_gesteld_primair_besluit | derived | residue | residue block r16 with the rule's YAML | the in de plaats gesteld primair besluit is *a number* |  |
| rr:algemene_wet_bestuursrecht#opdracht_tot_nieuw_besluit | derived | approximated | derived judgment -> a rule concluding a sentence | the rule opdracht tot nieuw besluit holds | it reads residue (in_de_plaats_gesteld_besluit, vernietiging_rechtsgevolgen), which the translation does not write |
| rr:algemene_wet_bestuursrecht#gestelde_termijn_nieuw_besluit | derived | residue | residue block r17 with the rule's YAML | the gestelde termijn nieuw besluit is *a date* |  |
| rr:algemene_wet_bestuursrecht#namens_bestuursorgaan | derived | residue | residue block r18 with the rule's YAML | the namens bestuursorgaan is *a text* |  |
| rr:algemene_wet_bestuursrecht#wettelijke_beslistermijn | derived | residue | residue block r19 with the rule's YAML | the wettelijke beslistermijn is *a number* |  |

## Residue

- **rr:algemene_wet_bestuursrecht#bekendmaking_datum** (derived) — residue block r1 with the rule's YAML; in the program: the bekendmaking datum is *a date*. 
- **rr:algemene_wet_bestuursrecht#rechtsmiddel** (derived) — residue block r5 with the rule's YAML; in the program: the rechtsmiddel is *a text*. 
- **rr:algemene_wet_bestuursrecht#rechtsmiddel_door** (derived) — residue block r6 with the rule's YAML; in the program: the rechtsmiddel door is *a text*. 
- **rr:algemene_wet_bestuursrecht#rechtsmiddel_bij** (derived) — residue block r7 with the rule's YAML; in the program: the rechtsmiddel bij is *a text*. 
- **rr:algemene_wet_bestuursrecht#redelijke_beslistermijn_einddatum** (derived) — residue block r2 with the rule's YAML; in the program: the redelijke beslistermijn einddatum is *a date*. 
- **rr:algemene_wet_bestuursrecht#termijn_startdatum** (derived) — residue block r3 with the rule's YAML; in the program: the termijn startdatum is *a date*. 
- **rr:algemene_wet_bestuursrecht#laatste_dag_termijn** (derived) — residue block r4 with the rule's YAML; in the program: the laatste dag termijn is *a date*. 
- **rr:algemene_wet_bestuursrecht#rechtsmiddel** (derived) — residue block r5 with the rule's YAML; in the program: the rechtsmiddel is *a text*. 
- **rr:algemene_wet_bestuursrecht#rechtsmiddel_door** (derived) — residue block r6 with the rule's YAML; in the program: the rechtsmiddel door is *a text*. 
- **rr:algemene_wet_bestuursrecht#rechtsmiddel_bij** (derived) — residue block r7 with the rule's YAML; in the program: the rechtsmiddel bij is *a text*. 
- **rr:algemene_wet_bestuursrecht#beslistermijn_bezwaar_einddatum** (derived) — residue block r8 with the rule's YAML; in the program: the beslistermijn bezwaar einddatum is *a date*. 
- **rr:algemene_wet_bestuursrecht#bezwaar_ontvankelijk** (derived) — residue block r9 with the rule's YAML; in the program: the rule bezwaar ontvankelijk holds. 
- **rr:algemene_wet_bestuursrecht#nieuw_besluit** (derived) — residue block r10 with the rule's YAML; in the program: the nieuw besluit is *a number*. 
- **rr:algemene_wet_bestuursrecht#beroep_ontvankelijk** (derived) — residue block r11 with the rule's YAML; in the program: the rule beroep ontvankelijk holds. 
- **rr:algemene_wet_bestuursrecht#beroep_gegrond** (derived) — residue block r12 with the rule's YAML; in the program: the rule beroep gegrond holds. 
- **rr:algemene_wet_bestuursrecht#geschonden_geoordeelde_rechtsregel** (derived) — residue block r13 with the rule's YAML; in the program: the geschonden geoordeelde rechtsregel is *a text*. 
- **rr:algemene_wet_bestuursrecht#vernietiging_rechtsgevolgen** (derived) — residue block r14 with the rule's YAML; in the program: the rule vernietiging rechtsgevolgen holds. 
- **rr:algemene_wet_bestuursrecht#in_de_plaats_gesteld_besluit** (derived) — residue block r15 with the rule's YAML; in the program: the in de plaats gesteld besluit is *a number*. 
- **rr:algemene_wet_bestuursrecht#in_de_plaats_gesteld_primair_besluit** (derived) — residue block r16 with the rule's YAML; in the program: the in de plaats gesteld primair besluit is *a number*. 
- **rr:algemene_wet_bestuursrecht#gestelde_termijn_nieuw_besluit** (derived) — residue block r17 with the rule's YAML; in the program: the gestelde termijn nieuw besluit is *a date*. 
- **rr:algemene_wet_bestuursrecht#namens_bestuursorgaan** (derived) — residue block r18 with the rule's YAML; in the program: the namens bestuursorgaan is *a text*. 
- **rr:algemene_wet_bestuursrecht#wettelijke_beslistermijn** (derived) — residue block r19 with the rule's YAML; in the program: the wettelijke beslistermijn is *a number*. 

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


## Coverage of the law's feature files

The law's feature files state 29 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 7 (7 pass, 0 fail) and keeps 5 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 12 |
| not taken: a findings step | 17 |
