# Migration ledger: rr_subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 20 |
| approximated | 0 |
| residue | 0 |
| **total** | 20 |

Fidelity: **23 of 23** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#contractueel_leveringstarief_elektriciteit | input | encoded | input -> a fact the scenario states | the contractueel leveringstarief elektriciteit is *a number* |  |
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#contractueel_leveringstarief_gas | input | encoded | input -> a fact the scenario states | the contractueel leveringstarief gas is *a number* |  |
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#geleverd_gas | input | encoded | input -> a fact the scenario states | the geleverd gas is *a number* |  |
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#geleverde_elektriciteit | input | encoded | input -> a fact the scenario states | the geleverde elektriciteit is *a number* |  |
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#is_kleinverbruikaansluiting_elektriciteit | input | encoded | input -> a fact the scenario states | the case is kleinverbruikaansluiting elektriciteit |  |
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#is_kleinverbruikaansluiting_gas | input | encoded | input -> a fact the scenario states | the case is kleinverbruikaansluiting gas |  |
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#geleverde_elektriciteit_tot_volumeplafond | derived | encoded | derived value -> a rule, the formula's names as conditions | the geleverde elektriciteit tot volumeplafond is *a number* |  |
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#geleverd_gas_tot_volumeplafond | derived | encoded | derived value -> a rule, the formula's names as conditions | the geleverd gas tot volumeplafond is *a number* |  |
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#plafondtarief_elektriciteit | derived | encoded | derived value -> a rule, the formula's names as conditions | the plafondtarief elektriciteit is *a number* |  |
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#plafondtarief_gas | derived | encoded | derived value -> a rule, the formula's names as conditions | the plafondtarief gas is *a number* |  |
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#plafondtarief_warmte | derived | encoded | derived value -> a rule, the formula's names as conditions | the plafondtarief warmte is *a number* |  |
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#volumeplafond_elektriciteit | derived | encoded | derived value -> a rule, the formula's names as conditions | the volumeplafond elektriciteit is *a number* |  |
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#volumeplafond_gas | derived | encoded | derived value -> a rule, the formula's names as conditions | the volumeplafond gas is *a number* |  |
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#volumeplafond_warmte | derived | encoded | derived value -> a rule, the formula's names as conditions | the volumeplafond warmte is *a number* |  |
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#prijsplafond_toegepast_elektriciteit | derived | encoded | derived judgment -> a rule concluding a sentence | the rule prijsplafond toegepast elektriciteit holds |  |
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#prijsplafond_toegepast_gas | derived | encoded | derived judgment -> a rule concluding a sentence | the rule prijsplafond toegepast gas holds |  |
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#aanpassing_eindfactuur_elektriciteit_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the aanpassing eindfactuur elektriciteit in eurocent is *a number* |  |
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#aanpassing_eindfactuur_gas_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the aanpassing eindfactuur gas in eurocent is *a number* |  |
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#aanpassing_eindfactuur_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the aanpassing eindfactuur in eurocent is *a number* |  |
| rr:subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023#vervaldatum | derived | encoded | derived value -> a rule, the formula's names as conditions | the vervaldatum is *a date* |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Onder_het_volumeplafond_telt_alles_wat_geleverd_is | q_aanpassing_eindfactuur_elektriciteit_in_eurocent | pass |  |
| Onder_het_volumeplafond_telt_alles_wat_geleverd_is | q_aanpassing_eindfactuur_gas_in_eurocent | pass |  |
| Onder_het_volumeplafond_telt_alles_wat_geleverd_is | q_aanpassing_eindfactuur_in_eurocent | pass |  |
| Onder_het_volumeplafond_telt_alles_wat_geleverd_is | q_geleverd_gas_tot_volumeplafond | pass |  |
| Onder_het_volumeplafond_telt_alles_wat_geleverd_is | q_geleverde_elektriciteit_tot_volumeplafond | pass |  |
| Boven_het_volumeplafond_telt_alleen_de_hoeveelheid_tot_het_plafond | q_aanpassing_eindfactuur_in_eurocent | pass |  |
| Boven_het_volumeplafond_telt_alleen_de_hoeveelheid_tot_het_plafond | q_geleverd_gas_tot_volumeplafond | pass |  |
| Boven_het_volumeplafond_telt_alleen_de_hoeveelheid_tot_het_plafond | q_geleverde_elektriciteit_tot_volumeplafond | pass |  |
| Een_contracttarief_onder_het_plafondtarief_krijgt_geen_prijsplafond | q_aanpassing_eindfactuur_elektriciteit_in_eurocent | pass |  |
| Een_contracttarief_onder_het_plafondtarief_krijgt_geen_prijsplafond | q_aanpassing_eindfactuur_in_eurocent | pass |  |
| Een_contracttarief_onder_het_plafondtarief_krijgt_geen_prijsplafond | q_prijsplafond_toegepast_elektriciteit | pass |  |
| Een_contracttarief_onder_het_plafondtarief_krijgt_geen_prijsplafond | q_prijsplafond_toegepast_gas | pass |  |
| Een_tarief_gelijk_aan_het_plafondtarief_krijgt_geen_prijsplafond | q_aanpassing_eindfactuur_in_eurocent | pass |  |
| Een_tarief_gelijk_aan_het_plafondtarief_krijgt_geen_prijsplafond | q_prijsplafond_toegepast_elektriciteit | pass |  |
| Een_tarief_gelijk_aan_het_plafondtarief_krijgt_geen_prijsplafond | q_prijsplafond_toegepast_gas | pass |  |
| Zonder_kleinverbruikaansluiting_voor_gas_geldt_het_plafond_alleen_voor_stroom | q_aanpassing_eindfactuur_gas_in_eurocent | pass |  |
| Zonder_kleinverbruikaansluiting_voor_gas_geldt_het_plafond_alleen_voor_stroom | q_aanpassing_eindfactuur_in_eurocent | pass |  |
| Zonder_kleinverbruikaansluiting_voor_gas_geldt_het_plafond_alleen_voor_stroom | q_geleverd_gas_tot_volumeplafond | pass |  |
| Meer_teruggeleverd_dan_afgenomen_telt_als_nul | q_aanpassing_eindfactuur_elektriciteit_in_eurocent | pass |  |
| Meer_teruggeleverd_dan_afgenomen_telt_als_nul | q_geleverde_elektriciteit_tot_volumeplafond | pass |  |
| Een_halve_cent_wordt_op_een_hele_cent_afgerond | q_aanpassing_eindfactuur_elektriciteit_in_eurocent | pass |  |
| Een_halve_cent_wordt_op_een_hele_cent_afgerond | q_aanpassing_eindfactuur_gas_in_eurocent | pass |  |
| Een_halve_cent_wordt_op_een_hele_cent_afgerond | q_aanpassing_eindfactuur_in_eurocent | pass |  |


## Coverage of the law's feature files

The law's feature files state 23 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 23 (23 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 23 |
