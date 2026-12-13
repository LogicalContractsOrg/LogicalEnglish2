# Migration ledger: cat_al_locatif

Source: Catala (catala-examples) — sources/cat/al_locatif.yaml
Translator: LE2 migration/catala
Date: 2026-12-13
Source licence: Apache-2.0 (catala-examples, Inria and contributors)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 59 |
| approximated | 13 |
| residue | 0 |
| **total** | 72 |

Fidelity: **5 of 5** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| cat:al_locatif#aide_finale_formule_initiale | derived | encoded | derived value -> a rule, the formula's names as conditions | la aide finale formule initiale est *un montant* |  |
| cat:al_locatif#bénéficiaire_aide_adulte_ou_enfant_handicapés | input | encoded | input -> a fact the scenario states | la condition bénéficiaire aide adulte ou enfant handicapés est remplie |  |
| cat:al_locatif#calcul_apl_locatif_abattement_forfaitaire_d823_17 | derived | approximated | derived value -> a rule, the formula's names as conditions | le calcul apl locatif abattement forfaitaire d823 17 est *un montant* | where two of its definitions at one level both apply, Catala stops with a conflict; the twin takes the first |
| cat:al_locatif#calcul_apl_locatif_aide_finale_après_traitement | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif aide finale après traitement est *un montant* |  |
| cat:al_locatif#calcul_apl_locatif_aide_finale_formule_initiale | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif aide finale formule initiale est *un montant* |  |
| cat:al_locatif#calcul_apl_locatif_bénéficiaire_aide_adulte_ou_enfant_handicapés | derived | encoded | derived judgment -> a rule concluding a sentence | la condition calcul apl locatif bénéficiaire aide adulte ou enfant handicapés est remplie |  |
| cat:al_locatif#calcul_apl_locatif_colocation | derived | encoded | derived judgment -> a rule concluding a sentence | la condition calcul apl locatif colocation est remplie |  |
| cat:al_locatif#calcul_apl_locatif_contributions_sociales_date_courante | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif contributions sociales date courante est *une date* |  |
| cat:al_locatif#calcul_apl_locatif_contributions_sociales_exonéré_csg | derived | encoded | derived judgment -> a rule concluding a sentence | la condition calcul apl locatif contributions sociales exonéré csg est remplie |  |
| cat:al_locatif#calcul_apl_locatif_contributions_sociales_lieu | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif contributions sociales lieu est *un code* |  |
| cat:al_locatif#calcul_apl_locatif_contributions_sociales_montant_de_valeur_4191 | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif contributions sociales montant de valeur 4191 est *un montant* |  |
| cat:al_locatif#calcul_apl_locatif_contributions_sociales_montant_de_valeur_8820 | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif contributions sociales montant de valeur 8820 est *un montant* |  |
| cat:al_locatif#calcul_apl_locatif_contributions_sociales_taux_crds | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif contributions sociales taux crds est *un nombre* |  |
| cat:al_locatif#calcul_apl_locatif_date_courante | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif date courante est *une date* |  |
| cat:al_locatif#calcul_apl_locatif_fraction_l832_3 | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif fraction l832 3 est *un nombre* |  |
| cat:al_locatif#calcul_apl_locatif_logement_est_chambre | derived | encoded | derived judgment -> a rule concluding a sentence | la condition calcul apl locatif logement est chambre est remplie |  |
| cat:al_locatif#calcul_apl_locatif_logement_meublé_d842_2 | derived | encoded | derived judgment -> a rule concluding a sentence | la condition calcul apl locatif logement meublé d842 2 est remplie |  |
| cat:al_locatif#calcul_apl_locatif_loyer_principal | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif loyer principal est *un montant* |  |
| cat:al_locatif#calcul_apl_locatif_loyer_référence | derived | approximated | derived value -> a rule, the formula's names as conditions | le calcul apl locatif loyer référence est *un montant* | where two of its definitions at one level both apply, Catala stops with a conflict; where they form a table, the twin's table of unique match reports it too, and otherwise the twin takes the first |
| cat:al_locatif#calcul_apl_locatif_loyer_éligible | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif loyer éligible est *un montant* |  |
| cat:al_locatif#calcul_apl_locatif_montant_forfaitaire_charges_d823_16 | derived | approximated | derived value -> a rule, the formula's names as conditions | le calcul apl locatif montant forfaitaire charges d823 16 est *un montant* | where two of its definitions at one level both apply, Catala stops with a conflict; the twin takes the first |
| cat:al_locatif#calcul_apl_locatif_montant_forfaitaire_d823_16 | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif montant forfaitaire d823 16 est *un montant* |  |
| cat:al_locatif#calcul_apl_locatif_montant_minimal_aide_d823_16 | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif montant minimal aide d823 16 est *un montant* |  |
| cat:al_locatif#calcul_apl_locatif_multiplicateur_majoration_charges_d823_16 | derived | approximated | derived value -> a rule, the formula's names as conditions | le calcul apl locatif multiplicateur majoration charges d823 16 est *un nombre* | where two of its definitions at one level both apply, Catala stops with a conflict; where they form a table, the twin's table of unique match reports it too, and otherwise the twin takes the first |
| cat:al_locatif#calcul_apl_locatif_multiplicateur_majoration_loyer_référence | derived | approximated | derived value -> a rule, the formula's names as conditions | le calcul apl locatif multiplicateur majoration loyer référence est *un nombre* | where two of its definitions at one level both apply, Catala stops with a conflict; the twin takes the first |
| cat:al_locatif#calcul_apl_locatif_multiplicateur_majoration_plafond_loyer_d823_16_2 | derived | approximated | derived value -> a rule, the formula's names as conditions | le calcul apl locatif multiplicateur majoration plafond loyer d823 16 2 est *un nombre* | where two of its definitions at one level both apply, Catala stops with a conflict; the twin takes the first |
| cat:al_locatif#calcul_apl_locatif_multiplicateur_majoration_r0 | derived | approximated | derived value -> a rule, the formula's names as conditions | le calcul apl locatif multiplicateur majoration r0 est *un nombre* | where two of its definitions at one level both apply, Catala stops with a conflict; the twin takes the first |
| cat:al_locatif#calcul_apl_locatif_nombre_personnes_à_charge | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif nombre personnes à charge est *un nombre* |  |
| cat:al_locatif#calcul_apl_locatif_participation_minimale | derived | approximated | derived value -> a rule, the formula's names as conditions | le calcul apl locatif participation minimale est *un montant* | where two of its definitions at one level both apply, Catala stops with a conflict; where they form a table, the twin's table of unique match reports it too, and otherwise the twin takes the first |
| cat:al_locatif#calcul_apl_locatif_participation_personnelle | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif participation personnelle est *un montant* |  |
| cat:al_locatif#calcul_apl_locatif_plafond_dégressivité_d823_16 | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif plafond dégressivité d823 16 est *un montant* |  |
| cat:al_locatif#calcul_apl_locatif_plafond_loyer_d823_16_2 | derived | approximated | derived value -> a rule, the formula's names as conditions | le calcul apl locatif plafond loyer d823 16 2 est *un montant* | where two of its definitions at one level both apply, Catala stops with a conflict; the twin takes the first |
| cat:al_locatif#calcul_apl_locatif_plafond_suppression_d823_16 | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif plafond suppression d823 16 est *un montant* |  |
| cat:al_locatif#calcul_apl_locatif_rapport_loyers | derived | approximated | derived value -> a rule, the formula's names as conditions | le calcul apl locatif rapport loyers est *un nombre* | where two of its definitions at one level both apply, Catala stops with a conflict; where they form a table, the twin's table of unique match reports it too, and otherwise the twin takes the first |
| cat:al_locatif#calcul_apl_locatif_ressources_ménage_arrondies | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif ressources ménage arrondies est *un montant* |  |
| cat:al_locatif#calcul_apl_locatif_réduction_loyer_solidarité | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif réduction loyer solidarité est *un montant* |  |
| cat:al_locatif#calcul_apl_locatif_résidence | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif résidence est *un code* |  |
| cat:al_locatif#calcul_apl_locatif_situation_familiale_calcul_apl | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif situation familiale calcul apl est *un code* |  |
| cat:al_locatif#calcul_apl_locatif_taux_composition_familiale | derived | approximated | derived value -> a rule, the formula's names as conditions | le calcul apl locatif taux composition familiale est *un nombre* | where two of its definitions at one level both apply, Catala stops with a conflict; the twin takes the first |
| cat:al_locatif#calcul_apl_locatif_taux_loyer_éligible | derived | approximated | derived value -> a rule, the formula's names as conditions | le calcul apl locatif taux loyer éligible est *un nombre* | where two of its definitions at one level both apply, Catala stops with a conflict; where they form a table, the twin's table of unique match reports it too, and otherwise the twin takes the first |
| cat:al_locatif#calcul_apl_locatif_taux_loyer_éligible_formule | derived | approximated | derived value -> a rule, the formula's names as conditions | le calcul apl locatif taux loyer éligible formule est *un nombre* | where two of its definitions at one level both apply, Catala stops with a conflict; where they form a table, the twin's table of unique match reports it too, and otherwise the twin takes the first |
| cat:al_locatif#calcul_apl_locatif_taux_prise_compte_ressources | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif taux prise compte ressources est *un nombre* |  |
| cat:al_locatif#calcul_apl_locatif_traitement_aide_finale_contributions_sociales_arrondi_de_aide_finale_formule_initiale | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif traitement aide finale contributions sociales arrondi de aide finale formule initiale est *un montant* |  |
| cat:al_locatif#calcul_apl_locatif_traitement_aide_finale_de_aide_finale_formule_initiale | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif traitement aide finale de aide finale formule initiale est *un montant* |  |
| cat:al_locatif#calcul_apl_locatif_traitement_aide_finale_diminué_de_aide_finale_formule_initiale | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif traitement aide finale diminué de aide finale formule initiale est *un montant* |  |
| cat:al_locatif#calcul_apl_locatif_traitement_aide_finale_minoration_forfaitaire_de_aide_finale_formule_initiale | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif traitement aide finale minoration forfaitaire de aide finale formule initiale est *un montant* |  |
| cat:al_locatif#calcul_apl_locatif_traitement_aide_finale_montée_en_charge_saint_pierre_miquelon_de_aide_finale_formule_initiale | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif traitement aide finale montée en charge saint pierre miquelon de aide finale formule initiale est *un montant* |  |
| cat:al_locatif#calcul_apl_locatif_traitement_aide_finale_réduction_loyer_solidarité_de_aide_finale_formule_initiale | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif traitement aide finale réduction loyer solidarité de aide finale formule initiale est *un montant* |  |
| cat:al_locatif#calcul_apl_locatif_type_aide | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif type aide est *un code* |  |
| cat:al_locatif#calcul_apl_locatif_zone | derived | encoded | derived value -> a rule, the formula's names as conditions | le calcul apl locatif zone est *un code* |  |
| cat:al_locatif#calcul_apl_locatif_âgées_ou_handicap_adultes_hébergées_onéreux_particuliers | derived | encoded | derived judgment -> a rule concluding a sentence | la condition calcul apl locatif âgées ou handicap adultes hébergées onéreux particuliers est remplie |  |
| cat:al_locatif#changement_logement_d842_4 | input | encoded | input -> a fact the scenario states | le changement logement d842 4 est *un code* |  |
| cat:al_locatif#changement_logement_d842_4_Changement_ancien_loyer_principal | input | encoded | input -> a fact the scenario states | le changement logement d842 4 Changement ancien loyer principal est *un montant* |  |
| cat:al_locatif#changement_logement_d842_4_Changement_ancienne_allocation_logement | input | encoded | input -> a fact the scenario states | le changement logement d842 4 Changement ancienne allocation logement est *un montant* |  |
| cat:al_locatif#colocation | input | encoded | input -> a fact the scenario states | la condition colocation est remplie |  |
| cat:al_locatif#date_courante | input | encoded | input -> a fact the scenario states | la date courante est *une date* |  |
| cat:al_locatif#logement_est_chambre | input | encoded | input -> a fact the scenario states | la condition logement est chambre est remplie |  |
| cat:al_locatif#logement_meublé_d842_2 | input | encoded | input -> a fact the scenario states | la condition logement meublé d842 2 est remplie |  |
| cat:al_locatif#loyer_principal | input | encoded | input -> a fact the scenario states | le loyer principal est *un montant* |  |
| cat:al_locatif#montant_forfaitaire_charges_d823_16 | derived | encoded | derived value -> a rule, the formula's names as conditions | le montant forfaitaire charges d823 16 est *un montant* |  |
| cat:al_locatif#nombre_personnes_à_charge | input | encoded | input -> a fact the scenario states | le nombre personnes à charge est *un nombre* |  |
| cat:al_locatif#participation_minimale | derived | encoded | derived value -> a rule, the formula's names as conditions | la participation minimale est *un montant* |  |
| cat:al_locatif#participation_personnelle | derived | encoded | derived value -> a rule, the formula's names as conditions | la participation personnelle est *un montant* |  |
| cat:al_locatif#plafond_loyer_d823_16_2 | derived | encoded | derived value -> a rule, the formula's names as conditions | le plafond loyer d823 16 2 est *un montant* |  |
| cat:al_locatif#ressources_ménage_arrondies | input | encoded | input -> a fact the scenario states | les ressources ménage arrondies est *un montant* |  |
| cat:al_locatif#réduction_loyer_solidarité | input | encoded | input -> a fact the scenario states | la réduction loyer solidarité est *un montant* |  |
| cat:al_locatif#résidence | input | encoded | input -> a fact the scenario states | la résidence est *un code* |  |
| cat:al_locatif#situation_familiale_calcul_apl | input | encoded | input -> a fact the scenario states | la situation familiale calcul apl est *un code* |  |
| cat:al_locatif#taux_composition_familiale | derived | encoded | derived value -> a rule, the formula's names as conditions | le taux composition familiale est *un nombre* |  |
| cat:al_locatif#type_aide | input | encoded | input -> a fact the scenario states | le type aide est *un code* |  |
| cat:al_locatif#zone | input | encoded | input -> a fact the scenario states | la zone est *un code* |  |
| cat:al_locatif#âgées_ou_handicap_adultes_hébergées_onéreux_particuliers | input | encoded | input -> a fact the scenario states | la condition âgées ou handicap adultes hébergées onéreux particuliers est remplie |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Exemple4 | q_montant_forfaitaire_charges_d823_16 | pass |  |
| Exemple4 | q_participation_minimale | pass |  |
| Exemple4 | q_participation_personnelle | pass |  |
| Exemple4 | q_plafond_loyer_d823_16_2 | pass |  |
| Exemple4 | q_taux_composition_familiale | pass |  |

