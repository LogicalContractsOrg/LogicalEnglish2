# Migration ledger: rr_wet_op_de_accijns_accijnsplicht_alcohol

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_op_de_accijns/accijnsplicht_alcohol.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 38 |
| approximated | 0 |
| residue | 0 |
| **total** | 38 |

Fidelity: **31 of 31** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_op_de_accijns/accijnsplicht_alcohol#activiteit | input | encoded | input -> a fact the scenario states | the activiteit is *a text* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#alcoholpercentage | input | encoded | input -> a fact the scenario states | the alcoholpercentage is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#heeft_agp_vergunning_register | input | encoded | input -> a fact the scenario states | the rule heeft agp vergunning register holds |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#hoeveelheid_hectoliter | input | encoded | input -> a fact the scenario states | the hoeveelheid hectoliter is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#is_kleine_brouwerij | input | encoded | input -> a fact the scenario states | the case is kleine brouwerij |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#type_product | input | encoded | input -> a fact the scenario states | the type product is *a text* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#grens_bier_alcohol | derived | encoded | derived value -> a rule, the formula's names as conditions | the grens bier alcohol is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#grens_overig_alcohol | derived | encoded | derived value -> a rule, the formula's names as conditions | the grens overig alcohol is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#type_bier | derived | encoded | derived value -> a rule, the formula's names as conditions | the type bier is *a text* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#type_overige_alcohol | derived | encoded | derived value -> a rule, the formula's names as conditions | the type overige alcohol is *a text* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#type_tussenproduct_mousserend | derived | encoded | derived value -> a rule, the formula's names as conditions | the type tussenproduct mousserend is *a text* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#type_tussenproduct_niet_mousserend | derived | encoded | derived value -> a rule, the formula's names as conditions | the type tussenproduct niet mousserend is *a text* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#type_wijn_mousserend | derived | encoded | derived value -> a rule, the formula's names as conditions | the type wijn mousserend is *a text* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#type_wijn_niet_mousserend | derived | encoded | derived value -> a rule, the formula's names as conditions | the type wijn niet mousserend is *a text* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#activiteit_opslag | derived | encoded | derived value -> a rule, the formula's names as conditions | the activiteit opslag is *a text* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#activiteit_productie | derived | encoded | derived value -> a rule, the formula's names as conditions | the activiteit productie is *a text* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#tarief_bier_klein_per_hl_per_procent | derived | encoded | derived value -> a rule, the formula's names as conditions | the tarief bier klein per hl per procent is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#tarief_bier_minimum_per_hl | derived | encoded | derived value -> a rule, the formula's names as conditions | the tarief bier minimum per hl is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#tarief_bier_per_hl_per_procent | derived | encoded | derived value -> a rule, the formula's names as conditions | the tarief bier per hl per procent is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#grens_wijn_alcohol | derived | encoded | derived value -> a rule, the formula's names as conditions | the grens wijn alcohol is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#tarief_wijn_hoog_per_hl | derived | encoded | derived value -> a rule, the formula's names as conditions | the tarief wijn hoog per hl is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#tarief_wijn_laag_per_hl | derived | encoded | derived value -> a rule, the formula's names as conditions | the tarief wijn laag per hl is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#grens_tussen_alcohol | derived | encoded | derived value -> a rule, the formula's names as conditions | the grens tussen alcohol is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#tarief_tussen_hoog_per_hl | derived | encoded | derived value -> a rule, the formula's names as conditions | the tarief tussen hoog per hl is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#tarief_tussen_laag_per_hl | derived | encoded | derived value -> a rule, the formula's names as conditions | the tarief tussen laag per hl is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#tarief_overige_per_hl_per_procent | derived | encoded | derived value -> a rule, the formula's names as conditions | the tarief overige per hl per procent is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#wet_op_de_accijns_accijnsplicht_alcohol_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence | the rule wet op de accijns accijnsplicht alcohol voldoet aan voorwaarden holds |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#is_accijnsgoed | derived | encoded | derived judgment -> a rule concluding a sentence | the case is accijnsgoed |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#accijnscategorie | derived | encoded | derived value -> a rule, the formula's names as conditions | the accijnscategorie is *a text* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#tarief_per_hectoliter_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the tarief per hectoliter in eurocent is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#verschuldigde_accijns_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the verschuldigde accijns in eurocent is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#agp_vergunning_vereist | derived | encoded | derived judgment -> a rule concluding a sentence | the rule agp vergunning vereist holds |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#voldoet_aan_vergunningsplicht | derived | encoded | derived judgment -> a rule concluding a sentence | the rule voldoet aan vergunningsplicht holds |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#tarief_bier_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the tarief bier in eurocent is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#tarief_wijn_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the tarief wijn in eurocent is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#tarief_tussenproduct_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the tarief tussenproduct in eurocent is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#tarief_overige_alcohol_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the tarief overige alcohol in eurocent is *a number* |  |
| rr:wet_op_de_accijns/accijnsplicht_alcohol#heeft_agp_vergunning | derived | encoded | derived judgment -> a rule concluding a sentence | the rule heeft agp vergunning holds |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Bier_met_een_gebroken_alcoholpercentage_rondt_naar_beneden_af | q_accijnscategorie | pass |  |
| Bier_met_een_gebroken_alcoholpercentage_rondt_naar_beneden_af | q_is_accijnsgoed | pass |  |
| Bier_met_een_gebroken_alcoholpercentage_rondt_naar_beneden_af | q_tarief_per_hectoliter_in_eurocent | pass |  |
| Bier_met_een_gebroken_alcoholpercentage_rondt_naar_beneden_af | q_verschuldigde_accijns_in_eurocent | pass |  |
| Bier_tegen_het_gewone_tarief_van_artikel_7_lid_1 | q_tarief_per_hectoliter_in_eurocent | pass |  |
| Bier_tegen_het_gewone_tarief_van_artikel_7_lid_1 | q_verschuldigde_accijns_in_eurocent | pass |  |
| Kleine_brouwerij_betaalt_het_verlaagde_tarief_van_artikel_7_lid_2 | q_tarief_per_hectoliter_in_eurocent | pass |  |
| Kleine_brouwerij_betaalt_het_verlaagde_tarief_van_artikel_7_lid_2 | q_verschuldigde_accijns_in_eurocent | pass |  |
| Zwak_bier_valt_terug_op_het_minimumbedrag | q_tarief_per_hectoliter_in_eurocent | pass |  |
| Het_minimumbedrag_geldt_per_hectoliter__ook_bij_een_grote_partij | q_tarief_per_hectoliter_in_eurocent | pass |  |
| Het_minimumbedrag_geldt_per_hectoliter__ook_bij_een_grote_partij | q_verschuldigde_accijns_in_eurocent | pass |  |
| Ook_het_verlaagde_tarief_van_lid_2_kent_hetzelfde_minimum_per_hectoliter | q_tarief_per_hectoliter_in_eurocent | pass |  |
| Ook_het_verlaagde_tarief_van_lid_2_kent_hetzelfde_minimum_per_hectoliter | q_verschuldigde_accijns_in_eurocent | pass |  |
| Alcoholvrij_bier_is_geen_accijnsgoed | q_is_accijnsgoed | pass |  |
| Alcoholvrij_bier_is_geen_accijnsgoed | q_verschuldigde_accijns_in_eurocent | pass |  |
| Alcoholvrij_bier_is_geen_accijnsgoed | q_wet_op_de_accijns_accijnsplicht_alcohol_voldoet_aan_voorwaarden | pass |  |
| Wijn_boven_8_5_vol_valt_onder_het_hoge_tarief_van_artikel_10 | q_accijnscategorie | pass |  |
| Wijn_boven_8_5_vol_valt_onder_het_hoge_tarief_van_artikel_10 | q_tarief_per_hectoliter_in_eurocent | pass |  |
| Wijn_boven_8_5_vol_valt_onder_het_hoge_tarief_van_artikel_10 | q_verschuldigde_accijns_in_eurocent | pass |  |
| Wijn_tot_en_met_8_5_vol_valt_onder_het_lage_tarief_van_artikel_10 | q_tarief_per_hectoliter_in_eurocent | pass |  |
| Mousserende_wijn_betaalt_hetzelfde_als_niet_mousserende | q_tarief_per_hectoliter_in_eurocent | pass |  |
| Tussenproduct_boven_15_vol_valt_onder_het_hoge_tarief_van_artikel_11d | q_accijnscategorie | pass |  |
| Tussenproduct_boven_15_vol_valt_onder_het_hoge_tarief_van_artikel_11d | q_tarief_per_hectoliter_in_eurocent | pass |  |
| Tussenproduct_boven_15_vol_valt_onder_het_hoge_tarief_van_artikel_11d | q_verschuldigde_accijns_in_eurocent | pass |  |
| Gedistilleerd_met_een_gebroken_alcoholpercentage_rondt_naar_beneden_af | q_accijnscategorie | pass |  |
| Gedistilleerd_met_een_gebroken_alcoholpercentage_rondt_naar_beneden_af | q_tarief_per_hectoliter_in_eurocent | pass |  |
| Produceren_zonder_AGP_vergunning_voldoet_niet_aan_de_vergunningsplicht | q_agp_vergunning_vereist | pass |  |
| Produceren_zonder_AGP_vergunning_voldoet_niet_aan_de_vergunningsplicht | q_heeft_agp_vergunning | pass |  |
| Produceren_zonder_AGP_vergunning_voldoet_niet_aan_de_vergunningsplicht | q_voldoet_aan_vergunningsplicht | pass |  |
| Handelen_vraagt_geen_AGP_vergunning | q_agp_vergunning_vereist | pass |  |
| Handelen_vraagt_geen_AGP_vergunning | q_voldoet_aan_vergunningsplicht | pass |  |


## Coverage of the law's feature files

The law's feature files state 31 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 31 (31 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 31 |
