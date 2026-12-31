# Migration ledger: cat_apl_foyer

Source: Catala (catala-examples) — sources/cat/apl_foyer.yaml
Translator: LE2 migration/catala
Date: 2026-12-31
Source licence: Apache-2.0 (catala-examples, Inria and contributors)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 41 |
| approximated | 1 |
| residue | 3 |
| **total** | 45 |

Fidelity: **14 of 14** source test expectation(s) reproduced (100%).

**4 further expectation(s) are pending** (waits for residue r1): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| cat:apl_foyer#aide_finale_formule_initiale | derived | encoded | derived value -> a rule, the formula's names as conditions | la aide finale formule initiale est *un montant* |  |
| cat:apl_foyer#calcul_nombre_parts_condition_2_du_832_25 | derived | encoded | derived judgment -> a rule concluding a sentence | la condition calcul nombre parts condition 2 du 832 25 est remplie |  |
| cat:apl_foyer#calcul_nombre_parts_date_courante | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul nombre parts date courante est *une date* |  |
| cat:apl_foyer#calcul_nombre_parts_limitation_majoration_personnes_à_charge | derived | encoded | derived judgment -> a rule concluding a sentence | la condition calcul nombre parts limitation majoration personnes à charge est remplie |  |
| cat:apl_foyer#calcul_nombre_parts_n_nombre_parts_d832_25 | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul nombre parts n nombre parts d832 25 est *un nombre* |  |
| cat:apl_foyer#calcul_nombre_parts_n_nombre_parts_d832_25_base | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul nombre parts n nombre parts d832 25 base est *un nombre* |  |
| cat:apl_foyer#calcul_nombre_parts_n_nombre_parts_d832_25_majoration | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul nombre parts n nombre parts d832 25 majoration est *un nombre* |  |
| cat:apl_foyer#calcul_nombre_parts_nombre_personnes_à_charge | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul nombre parts nombre personnes à charge est *un nombre* |  |
| cat:apl_foyer#calcul_nombre_parts_situation_familiale_calcul_apl | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul nombre parts situation familiale calcul apl est *un code* |  |
| cat:apl_foyer#calcul_équivalence_loyer_minimale_condition_2_du_832_25 | derived | encoded | derived judgment -> a rule concluding a sentence | la condition calcul équivalence loyer minimale condition 2 du 832 25 est remplie |  |
| cat:apl_foyer#calcul_équivalence_loyer_minimale_date_courante | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul équivalence loyer minimale date courante est *une date* |  |
| cat:apl_foyer#calcul_équivalence_loyer_minimale_montant | derived | residue | residue block r1 with the rule's YAML | le calcul équivalence loyer minimale montant est *un montant* |  |
| cat:apl_foyer#calcul_équivalence_loyer_minimale_montant_forfaitaire_d832_26 | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul équivalence loyer minimale montant forfaitaire d832 26 est *un montant* |  |
| cat:apl_foyer#calcul_équivalence_loyer_minimale_n_nombre_parts_d832_25 | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul équivalence loyer minimale n nombre parts d832 25 est *un nombre* |  |
| cat:apl_foyer#calcul_équivalence_loyer_minimale_ressources_ménage_arrondies | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul équivalence loyer minimale ressources ménage arrondies est *un montant* |  |
| cat:apl_foyer#coefficient_multiplicateur_d832_25 | derived | encoded | derived value -> a rule, the formula's names as conditions | le coefficient multiplicateur d832 25 est *un montant* |  |
| cat:apl_foyer#coefficient_prise_en_charge_d832_25 | derived | encoded | derived value -> a rule, the formula's names as conditions | le coefficient prise en charge d832 25 est *un nombre* |  |
| cat:apl_foyer#coefficient_prise_en_charge_d832_25_coeff_arrondi | derived | encoded | derived value -> a rule, the formula's names as conditions | le coefficient prise en charge d832 25 coeff arrondi est *un nombre* |  |
| cat:apl_foyer#coefficient_prise_en_charge_d832_25_formule | derived | encoded | derived value -> a rule, the formula's names as conditions | le coefficient prise en charge d832 25 formule est *un nombre* |  |
| cat:apl_foyer#coefficient_r_d832_25 | derived | encoded | derived value -> a rule, the formula's names as conditions | le coefficient r d832 25 est *un montant* |  |
| cat:apl_foyer#condition_2_du_832_25 | derived | encoded | derived judgment -> a rule concluding a sentence | la condition condition 2 du 832 25 est remplie |  |
| cat:apl_foyer#contributions_sociales_date_courante | derived | encoded | derived value -> a rule, the formula's names as conditions | les contributions sociales date courante est *une date* |  |
| cat:apl_foyer#contributions_sociales_exonéré_csg | derived | encoded | derived judgment -> a rule concluding a sentence | la condition contributions sociales exonéré csg est remplie |  |
| cat:apl_foyer#contributions_sociales_lieu | derived | encoded | derived value -> a rule, the formula's names as conditions | les contributions sociales lieu est *un code* |  |
| cat:apl_foyer#contributions_sociales_taux_crds | derived | encoded | derived value -> a rule, the formula's names as conditions | les contributions sociales taux crds est *un nombre* |  |
| cat:apl_foyer#date_conventionnement | input | encoded | input -> a fact the scenario states | la date conventionnement est *une date* |  |
| cat:apl_foyer#date_courante | input | encoded | input -> a fact the scenario states | la date courante est *une date* |  |
| cat:apl_foyer#is_in_calcul_équivalence_loyer_minimale_tranches_revenus_d832_26 | derived | residue | residue block r2 with the rule's YAML | *un tranche revenu* remplit la condition is in calcul équivalence loyer minimale tranches revenus d832 26 |  |
| cat:apl_foyer#is_in_calcul_équivalence_loyer_minimale_tranches_revenus_d832_26_multipliées | derived | residue | residue block r3 with the rule's YAML | *un tranche revenu décimal* remplit la condition is in calcul équivalence loyer minimale tranches revenus d832 26 multipliées |  |
| cat:apl_foyer#limitation_majoration_personnes_à_charge | derived | encoded | derived judgment -> a rule concluding a sentence | la condition limitation majoration personnes à charge est remplie |  |
| cat:apl_foyer#logement_foyer_jeunes_travailleurs | input | encoded | input -> a fact the scenario states | la condition logement foyer jeunes travailleurs est remplie |  |
| cat:apl_foyer#montant_forfaitaire_d832_24 | derived | encoded | derived value -> a rule, the formula's names as conditions | le montant forfaitaire d832 24 est *un montant* |  |
| cat:apl_foyer#montant_forfaitaire_d832_27 | derived | encoded | derived value -> a rule, the formula's names as conditions | le montant forfaitaire d832 27 est *un montant* |  |
| cat:apl_foyer#montant_minimal_aide_d823_24 | derived | encoded | derived value -> a rule, the formula's names as conditions | le montant minimal aide d823 24 est *un montant* |  |
| cat:apl_foyer#n_nombre_parts_d832_25 | derived | encoded | derived value -> a rule, the formula's names as conditions | le n nombre parts d832 25 est *un nombre* |  |
| cat:apl_foyer#nombre_personnes_à_charge | input | encoded | input -> a fact the scenario states | le nombre personnes à charge est *un nombre* |  |
| cat:apl_foyer#plafond_équivalence_loyer_éligible | derived | approximated | derived value -> a rule, the formula's names as conditions | le plafond équivalence loyer éligible est *un montant* | where two of its definitions at one level both apply, Catala stops with a conflict; where they form a table, the twin's table of unique match reports it too, and otherwise the twin takes the first |
| cat:apl_foyer#redevance | input | encoded | input -> a fact the scenario states | la redevance est *un montant* |  |
| cat:apl_foyer#ressources_ménage_arrondies | input | encoded | input -> a fact the scenario states | les ressources ménage arrondies est *un montant* |  |
| cat:apl_foyer#résidence | input | encoded | input -> a fact the scenario states | la résidence est *un code* |  |
| cat:apl_foyer#situation_familiale_calcul_apl | input | encoded | input -> a fact the scenario states | la situation familiale calcul apl est *un code* |  |
| cat:apl_foyer#type_logement_foyer | input | encoded | input -> a fact the scenario states | le type logement foyer est *un code* |  |
| cat:apl_foyer#zone | input | encoded | input -> a fact the scenario states | la zone est *un code* |  |
| cat:apl_foyer#équivalence_loyer_minimale | derived | encoded | derived value -> a rule, the formula's names as conditions | la équivalence loyer minimale est *un montant* |  |
| cat:apl_foyer#équivalence_loyer_éligible | derived | encoded | derived value -> a rule, the formula's names as conditions | la équivalence loyer éligible est *un montant* |  |

## Residue

- **cat:apl_foyer#calcul_équivalence_loyer_minimale_montant** (derived) — residue block r1 with the rule's YAML; in the program: le calcul équivalence loyer minimale montant est *un montant*. 
- **cat:apl_foyer#is_in_calcul_équivalence_loyer_minimale_tranches_revenus_d832_26** (derived) — residue block r2 with the rule's YAML; in the program: *un tranche revenu* remplit la condition is in calcul équivalence loyer minimale tranches revenus d832 26. 
- **cat:apl_foyer#is_in_calcul_équivalence_loyer_minimale_tranches_revenus_d832_26_multipliées** (derived) — residue block r3 with the rule's YAML; in the program: *un tranche revenu décimal* remplit la condition is in calcul équivalence loyer minimale tranches revenus d832 26 multipliées. 

## Wording to review

2 sentence(s) have a place without a good name: it is called *a value* because the source's own name repeats a word of the sentence, or it still repeats one. The meaning is not affected; a better wording is a person's to give.

- `*un tranche revenu* remplit la condition is in calcul équivalence loyer minimale tranches revenus d832 26`
- `*un tranche revenu décimal* remplit la condition is in calcul équivalence loyer minimale tranches revenus d832 26 multipliées`

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| CasTest1 | q_coefficient_multiplicateur_d832_25 | pass |  |
| CasTest1 | q_coefficient_prise_en_charge_d832_25 | pass |  |
| CasTest1 | q_coefficient_r_d832_25 | pass |  |
| CasTest1 | q_n_nombre_parts_d832_25 | pass |  |
| CasTest1 | q_plafond_équivalence_loyer_éligible | pass |  |
| CasTest3 | q_coefficient_prise_en_charge_d832_25 | pass |  |
| CasTest3 | q_plafond_équivalence_loyer_éligible | pass |  |
| CasTest3 | q_équivalence_loyer_éligible | pass |  |
| CasTest4 | q_coefficient_prise_en_charge_d832_25 | pass |  |
| CasTest4 | q_plafond_équivalence_loyer_éligible | pass |  |
| CasTest4 | q_équivalence_loyer_éligible | pass |  |
| CasTest5 | q_coefficient_prise_en_charge_d832_25 | pass |  |
| CasTest5 | q_plafond_équivalence_loyer_éligible | pass |  |
| CasTest5 | q_équivalence_loyer_éligible | pass |  |

