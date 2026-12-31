# Migration ledger: cat_apl_accession

Source: Catala (catala-examples) — sources/cat/apl_accession.yaml
Translator: LE2 migration/catala
Date: 2026-12-31
Source licence: Apache-2.0 (catala-examples, Inria and contributors)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 45 |
| approximated | 5 |
| residue | 3 |
| **total** | 53 |

Fidelity: **8 of 8** source test expectation(s) reproduced (100%).

**8 further expectation(s) are pending** (waits for residue r1): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| cat:apl_accession#aide_finale_formule_initiale | derived | encoded | derived value -> a rule, the formula's names as conditions | la aide finale formule initiale est *un montant* |  |
| cat:apl_accession#ancienneté_logement | input | encoded | input -> a fact the scenario states | la ancienneté logement est *un code* |  |
| cat:apl_accession#ancienneté_logement_Ancien | input | encoded | input -> a fact the scenario states | la ancienneté logement Ancien est *un code* |  |
| cat:apl_accession#calcul_nombre_parts_n_nombre_parts_d832_11 | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul nombre parts n nombre parts d832 11 est *un nombre* |  |
| cat:apl_accession#calcul_nombre_parts_nombre_personnes_à_charge | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul nombre parts nombre personnes à charge est *un nombre* |  |
| cat:apl_accession#calcul_nombre_parts_situation_familiale_calcul_apl | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul nombre parts situation familiale calcul apl est *un code* |  |
| cat:apl_accession#calcul_plafond_mensualité_d832_10_3_de_date_entrée_logement | derived | approximated | derived value -> a rule, the formula's names as conditions | le calcul plafond mensualité d832 10 3 de date entrée logement est *un montant* | where two of its definitions at one level both apply, Catala stops with a conflict; the twin takes the first |
| cat:apl_accession#calcul_plafond_mensualité_d832_10_3_de_date_signature_prêt | derived | approximated | derived value -> a rule, the formula's names as conditions | le calcul plafond mensualité d832 10 3 de date signature prêt est *un montant* | where two of its definitions at one level both apply, Catala stops with a conflict; the twin takes the first |
| cat:apl_accession#calcul_équivalence_loyer_minimale_condition_2_du_832_25 | derived | encoded | derived judgment -> a rule concluding a sentence | la condition calcul équivalence loyer minimale condition 2 du 832 25 est remplie |  |
| cat:apl_accession#calcul_équivalence_loyer_minimale_date_courante | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul équivalence loyer minimale date courante est *une date* |  |
| cat:apl_accession#calcul_équivalence_loyer_minimale_montant | derived | residue | residue block r1 with the rule's YAML | le calcul équivalence loyer minimale montant est *un montant* |  |
| cat:apl_accession#calcul_équivalence_loyer_minimale_montant_forfaitaire_d832_26 | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul équivalence loyer minimale montant forfaitaire d832 26 est *un montant* |  |
| cat:apl_accession#calcul_équivalence_loyer_minimale_n_nombre_parts_d832_25 | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul équivalence loyer minimale n nombre parts d832 25 est *un nombre* |  |
| cat:apl_accession#calcul_équivalence_loyer_minimale_ressources_ménage_arrondies | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul équivalence loyer minimale ressources ménage arrondies est *un montant* |  |
| cat:apl_accession#coefficient_multiplicateur_d832_11 | derived | encoded | derived value -> a rule, the formula's names as conditions | le coefficient multiplicateur d832 11 est *un montant* |  |
| cat:apl_accession#coefficient_multiplicateur_d832_17_3 | derived | encoded | derived value -> a rule, the formula's names as conditions | le coefficient multiplicateur d832 17 3 est *un nombre* |  |
| cat:apl_accession#coefficient_multiplicateur_d832_18 | derived | encoded | derived value -> a rule, the formula's names as conditions | le coefficient multiplicateur d832 18 est *un nombre* |  |
| cat:apl_accession#coefficient_prise_en_charge_d832_10 | derived | encoded | derived value -> a rule, the formula's names as conditions | le coefficient prise en charge d832 10 est *un nombre* |  |
| cat:apl_accession#coefficient_prise_en_charge_d832_10_coeff_arrondi | derived | encoded | derived value -> a rule, the formula's names as conditions | le coefficient prise en charge d832 10 coeff arrondi est *un nombre* |  |
| cat:apl_accession#coefficient_prise_en_charge_d832_10_formule | derived | encoded | derived value -> a rule, the formula's names as conditions | le coefficient prise en charge d832 10 formule est *un nombre* |  |
| cat:apl_accession#contributions_sociales_date_courante | derived | encoded | derived value -> a rule, the formula's names as conditions | les contributions sociales date courante est *une date* |  |
| cat:apl_accession#contributions_sociales_exonéré_csg | derived | encoded | derived judgment -> a rule concluding a sentence | la condition contributions sociales exonéré csg est remplie |  |
| cat:apl_accession#contributions_sociales_lieu | derived | encoded | derived value -> a rule, the formula's names as conditions | les contributions sociales lieu est *un code* |  |
| cat:apl_accession#contributions_sociales_taux_crds | derived | encoded | derived value -> a rule, the formula's names as conditions | les contributions sociales taux crds est *un nombre* |  |
| cat:apl_accession#copropriété | input | encoded | input -> a fact the scenario states | la condition copropriété est remplie |  |
| cat:apl_accession#date_courante | input | encoded | input -> a fact the scenario states | la date courante est *une date* |  |
| cat:apl_accession#date_entrée_logement | input | encoded | input -> a fact the scenario states | la date entrée logement est *une date* |  |
| cat:apl_accession#date_signature_prêt | input | encoded | input -> a fact the scenario states | la date signature prêt est *une date* |  |
| cat:apl_accession#is_in_calcul_équivalence_loyer_minimale_tranches_revenus_d832_26 | derived | residue | residue block r2 with the rule's YAML | *un tranche revenu* remplit la condition is in calcul équivalence loyer minimale tranches revenus d832 26 |  |
| cat:apl_accession#is_in_calcul_équivalence_loyer_minimale_tranches_revenus_d832_26_multipliées | derived | residue | residue block r3 with the rule's YAML | *un tranche revenu décimal* remplit la condition is in calcul équivalence loyer minimale tranches revenus d832 26 multipliées |  |
| cat:apl_accession#local_habité_première_fois_bénéficiaire | input | encoded | input -> a fact the scenario states | la condition local habité première fois bénéficiaire est remplie |  |
| cat:apl_accession#mensualité_minimale | derived | approximated | derived value -> a rule, the formula's names as conditions | la mensualité minimale est *un montant* | where two of its definitions at one level both apply, Catala stops with a conflict; where they form a table, the twin's table of unique match reports it too, and otherwise the twin takes the first |
| cat:apl_accession#mensualité_principale | input | encoded | input -> a fact the scenario states | la mensualité principale est *un montant* |  |
| cat:apl_accession#mensualité_éligible | derived | encoded | derived value -> a rule, the formula's names as conditions | la mensualité éligible est *un montant* |  |
| cat:apl_accession#montant_forfaitaire_charges_d832_10 | derived | approximated | derived value -> a rule, the formula's names as conditions | le montant forfaitaire charges d832 10 est *un montant* | where two of its definitions at one level both apply, Catala stops with a conflict; the twin takes the first |
| cat:apl_accession#montant_forfaitaire_d832_10 | derived | encoded | derived value -> a rule, the formula's names as conditions | le montant forfaitaire d832 10 est *un montant* |  |
| cat:apl_accession#montant_limite_tranches_d832_15_1 | derived | encoded | derived value -> a rule, the formula's names as conditions | le montant limite tranches d832 15 1 est *un montant* |  |
| cat:apl_accession#montant_minimal_aide_d832_10 | derived | encoded | derived value -> a rule, the formula's names as conditions | le montant minimal aide d832 10 est *un montant* |  |
| cat:apl_accession#n_nombre_parts_d832_11 | derived | encoded | derived value -> a rule, the formula's names as conditions | le n nombre parts d832 11 est *un nombre* |  |
| cat:apl_accession#nombre_personnes_à_charge | input | encoded | input -> a fact the scenario states | le nombre personnes à charge est *un nombre* |  |
| cat:apl_accession#plafond_mensualité_d832_10_3 | derived | approximated | derived value -> a rule, the formula's names as conditions | le plafond mensualité d832 10 3 est *un montant* | where two of its definitions at one level both apply, Catala stops with a conflict; where they form a table, the twin's table of unique match reports it too, and otherwise the twin takes the first |
| cat:apl_accession#plafond_mensualité_d832_10_3_base | derived | encoded | derived value -> a rule, the formula's names as conditions | le plafond mensualité d832 10 3 base est *un montant* |  |
| cat:apl_accession#ressources_ménage_arrondies | input | encoded | input -> a fact the scenario states | les ressources ménage arrondies est *un montant* |  |
| cat:apl_accession#ressources_ménage_avec_d832_18 | derived | encoded | derived value -> a rule, the formula's names as conditions | les ressources ménage avec d832 18 est *un montant* |  |
| cat:apl_accession#résidence | input | encoded | input -> a fact the scenario states | la résidence est *un code* |  |
| cat:apl_accession#situation_familiale_calcul_apl | input | encoded | input -> a fact the scenario states | la situation familiale calcul apl est *un code* |  |
| cat:apl_accession#situation_r822_11_13_17 | input | encoded | input -> a fact the scenario states | la condition situation r822 11 13 17 est remplie |  |
| cat:apl_accession#taux_francs_vers_euros | derived | encoded | derived value -> a rule, the formula's names as conditions | le taux francs vers euros est *un nombre* |  |
| cat:apl_accession#taux_tranche_inférieure_d832_15_1 | derived | encoded | derived value -> a rule, the formula's names as conditions | le taux tranche inférieure d832 15 1 est *un nombre* |  |
| cat:apl_accession#taux_tranche_supérieure_d832_15_1 | derived | encoded | derived value -> a rule, the formula's names as conditions | le taux tranche supérieure d832 15 1 est *un nombre* |  |
| cat:apl_accession#type_prêt | input | encoded | input -> a fact the scenario states | le type prêt est *un code* |  |
| cat:apl_accession#type_travaux_logement | input | encoded | input -> a fact the scenario states | le type travaux logement est *un code* |  |
| cat:apl_accession#zone | input | encoded | input -> a fact the scenario states | la zone est *un code* |  |

## Residue

- **cat:apl_accession#calcul_équivalence_loyer_minimale_montant** (derived) — residue block r1 with the rule's YAML; in the program: le calcul équivalence loyer minimale montant est *un montant*. 
- **cat:apl_accession#is_in_calcul_équivalence_loyer_minimale_tranches_revenus_d832_26** (derived) — residue block r2 with the rule's YAML; in the program: *un tranche revenu* remplit la condition is in calcul équivalence loyer minimale tranches revenus d832 26. 
- **cat:apl_accession#is_in_calcul_équivalence_loyer_minimale_tranches_revenus_d832_26_multipliées** (derived) — residue block r3 with the rule's YAML; in the program: *un tranche revenu décimal* remplit la condition is in calcul équivalence loyer minimale tranches revenus d832 26 multipliées. 

## Wording to review

2 sentence(s) have a place without a good name: it is called *a value* because the source's own name repeats a word of the sentence, or it still repeats one. The meaning is not affected; a better wording is a person's to give.

- `*un tranche revenu* remplit la condition is in calcul équivalence loyer minimale tranches revenus d832 26`
- `*un tranche revenu décimal* remplit la condition is in calcul équivalence loyer minimale tranches revenus d832 26 multipliées`

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Exemple1 | q_coefficient_prise_en_charge_d832_10 | pass |  |
| Exemple1 | q_mensualité_éligible | pass |  |
| Exemple2 | q_coefficient_prise_en_charge_d832_10 | pass |  |
| Exemple2 | q_mensualité_éligible | pass |  |
| Exemple3 | q_coefficient_prise_en_charge_d832_10 | pass |  |
| Exemple3 | q_mensualité_éligible | pass |  |
| Exemple4 | q_coefficient_prise_en_charge_d832_10 | pass |  |
| Exemple4 | q_mensualité_éligible | pass |  |

