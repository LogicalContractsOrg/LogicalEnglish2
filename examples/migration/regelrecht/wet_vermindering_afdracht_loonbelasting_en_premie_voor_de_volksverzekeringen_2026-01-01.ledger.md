# Migration ledger: rr_wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen.yaml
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

Fidelity: **32 of 32** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#aantal_uren | input | encoded | input -> a fact the scenario states | the aantal uren is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#bedrag_kosten_en_uitgaven | input | encoded | input -> a fact the scenario states | the bedrag kosten en uitgaven is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#drijft_onderneming | input | encoded | input -> a fact the scenario states | the rule drijft onderneming holds |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#heeft_s_en_o_verklaring_in_referentiejaar | input | encoded | input -> a fact the scenario states | the rule heeft s en o verklaring in referentiejaar holds |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#is_inhoudingsplichtige | input | encoded | input -> a fact the scenario states | the case is inhoudingsplichtige |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#is_publieke_kennisinstelling | input | encoded | input -> a fact the scenario states | the case is publieke kennisinstelling |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#is_s_en_o_belastingplichtige | input | encoded | input -> a fact the scenario states | the case is s en o belastingplichtige |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#jaren_met_s_en_o_verklaring_in_die_periode | input | encoded | input -> a fact the scenario states | the jaren met s en o verklaring in die periode is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#kiest_forfaitaire_kosten | input | encoded | input -> a fact the scenario states | the rule kiest forfaitaire kosten holds |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#lonen_s_en_o_werknemers_referentiejaar | input | encoded | input -> a fact the scenario states | the lonen s en o werknemers referentiejaar is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#som_eerdere_perioden_kalenderjaar | input | encoded | input -> a fact the scenario states | the som eerdere perioden kalenderjaar is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#uren_eerdere_perioden_kalenderjaar | input | encoded | input -> a fact the scenario states | the uren eerdere perioden kalenderjaar is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#verloonde_uren_referentiejaar | input | encoded | input -> a fact the scenario states | the verloonde uren referentiejaar is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#voornemens_s_en_o_te_verrichten | input | encoded | input -> a fact the scenario states | the rule voornemens s en o te verrichten holds |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#was_geen_inhoudingsplichtige_in_vijf_voorafgaande_jaren | input | encoded | input -> a fact the scenario states | the case was geen inhoudingsplichtige in vijf voorafgaande jaren |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#werk_gericht_op_technisch_nieuwe_ontwikkeling | input | encoded | input -> a fact the scenario states | the rule werk gericht op technisch nieuwe ontwikkeling holds |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#werk_gericht_op_technisch_wetenschappelijk_onderzoek | input | encoded | input -> a fact the scenario states | the rule werk gericht op technisch wetenschappelijk onderzoek holds |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#werk_systematisch_georganiseerd | input | encoded | input -> a fact the scenario states | the rule werk systematisch georganiseerd holds |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#werk_valt_onder_vierde_lid | input | encoded | input -> a fact the scenario states | the rule werk valt onder vierde lid holds |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#werk_verricht_in_lidstaat_eu | input | encoded | input -> a fact the scenario states | the rule werk verricht in lidstaat eu holds |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#factor_verloonde_uren | derived | encoded | derived value -> a rule, the formula's names as conditions | the factor verloonde uren is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#forfait_per_uur_boven_grens | derived | encoded | derived value -> a rule, the formula's names as conditions | the forfait per uur boven grens is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#forfait_per_uur_tot_grens | derived | encoded | derived value -> a rule, the formula's names as conditions | the forfait per uur tot grens is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#gemiddeld_uurloon_zonder_referentiejaar | derived | encoded | derived value -> a rule, the formula's names as conditions | the gemiddeld uurloon zonder referentiejaar is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#grens_vermeerdering | derived | encoded | derived value -> a rule, the formula's names as conditions | the grens vermeerdering is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#maximum_jaren_met_verklaring_starter | derived | encoded | derived value -> a rule, the formula's names as conditions | the maximum jaren met verklaring starter is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#percentage_afdrachtvermindering | derived | encoded | derived value -> a rule, the formula's names as conditions | the percentage afdrachtvermindering is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#percentage_vermeerdering | derived | encoded | derived value -> a rule, the formula's names as conditions | the percentage vermeerdering is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#percentage_vermeerdering_starter | derived | encoded | derived value -> a rule, the formula's names as conditions | the percentage vermeerdering starter is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#urengrens_forfait | derived | encoded | derived value -> a rule, the formula's names as conditions | the urengrens forfait is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#is_s_en_o_inhoudingsplichtige | derived | encoded | derived judgment -> a rule concluding a sentence | the case is s en o inhoudingsplichtige |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#is_speur_en_ontwikkelingswerk | derived | encoded | derived judgment -> a rule concluding a sentence | the case is speur en ontwikkelingswerk |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#verstrekt_s_en_o_verklaring | derived | encoded | derived judgment -> a rule concluding a sentence | the rule verstrekt s en o verklaring holds |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#gemiddeld_uurloon_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the gemiddeld uurloon in eurocent is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#uren_onder_urengrens | derived | encoded | derived value -> a rule, the formula's names as conditions | the uren onder urengrens is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#kosten_en_uitgaven_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the kosten en uitgaven in eurocent is *a number* |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#is_starter | derived | encoded | derived judgment -> a rule concluding a sentence | the case is starter |  |
| rr:wet_vermindering_afdracht_loonbelasting_en_premie_voor_de_volksverzekeringen#s_en_o_afdrachtvermindering_in_eurocent | derived | encoded | derived value -> a rule, the formula's names as conditions | the s en o afdrachtvermindering in eurocent is *a number* |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Gemiddeld_uurloon_uit_het_referentiejaar_en_forfaitaire_kosten | q_gemiddeld_uurloon_in_eurocent | pass |  |
| Gemiddeld_uurloon_uit_het_referentiejaar_en_forfaitaire_kosten | q_kosten_en_uitgaven_in_eurocent | pass |  |
| Gemiddeld_uurloon_uit_het_referentiejaar_en_forfaitaire_kosten | q_s_en_o_afdrachtvermindering_in_eurocent | pass |  |
| Gemiddeld_uurloon_uit_het_referentiejaar_en_forfaitaire_kosten | q_verstrekt_s_en_o_verklaring | pass |  |
| Een_starter_krijgt_34_percent_in_plaats_van_20 | q_is_starter | pass |  |
| Een_starter_krijgt_34_percent_in_plaats_van_20 | q_s_en_o_afdrachtvermindering_in_eurocent | pass |  |
| Zonder_S_O_verklaring_in_het_referentiejaar_geldt___29_per_uur | q_gemiddeld_uurloon_in_eurocent | pass |  |
| Zonder_S_O_verklaring_in_het_referentiejaar_geldt___29_per_uur | q_s_en_o_afdrachtvermindering_in_eurocent | pass |  |
| Boven_1_800_uur_telt_het_forfait___4_per_uur_en_de_vermeerdering_stopt_bij_de_grens | q_kosten_en_uitgaven_in_eurocent | pass |  |
| Boven_1_800_uur_telt_het_forfait___4_per_uur_en_de_vermeerdering_stopt_bij_de_grens | q_s_en_o_afdrachtvermindering_in_eurocent | pass |  |
| Zonder_S_O_inhoudingsplichtige_geen_verklaring_en_geen_bedrag | q_s_en_o_afdrachtvermindering_in_eurocent | pass |  |
| Zonder_S_O_inhoudingsplichtige_geen_verklaring_en_geen_bedrag | q_verstrekt_s_en_o_verklaring | pass |  |
| Zonder_forfait_telt_het_bedrag_aan_kosten_en_uitgaven | q_kosten_en_uitgaven_in_eurocent | pass |  |
| Zonder_forfait_telt_het_bedrag_aan_kosten_en_uitgaven | q_s_en_o_afdrachtvermindering_in_eurocent | pass |  |
| Zonder_forfait_telt_het_bedrag_aan_kosten_en_uitgaven | q_uren_onder_urengrens | pass |  |
| Het_forfait_telt_de_uren_van_eerdere_perioden_van_het_kalenderjaar_mee | q_kosten_en_uitgaven_in_eurocent | pass |  |
| Het_forfait_telt_de_uren_van_eerdere_perioden_van_het_kalenderjaar_mee | q_s_en_o_afdrachtvermindering_in_eurocent | pass |  |
| Met_drie_jaren_met_een_verklaring_is_er_geen_starterspercentage | q_is_starter | pass |  |
| Met_drie_jaren_met_een_verklaring_is_er_geen_starterspercentage | q_s_en_o_afdrachtvermindering_in_eurocent | pass |  |
| Zonder_voornemen_geen_verklaring | q_verstrekt_s_en_o_verklaring | pass |  |
| Een_onderneming_met_personeel_die_programmatuur_ontwikkelt | q_is_s_en_o_inhoudingsplichtige | pass |  |
| Een_onderneming_met_personeel_die_programmatuur_ontwikkelt | q_is_speur_en_ontwikkelingswerk | pass |  |
| Een_publieke_kennisinstelling_is_geen_S_O_inhoudingsplichtige | q_is_s_en_o_inhoudingsplichtige | pass |  |
| Een_publieke_kennisinstelling_is_geen_S_O_inhoudingsplichtige | q_is_speur_en_ontwikkelingswerk | pass |  |
| Marktonderzoek_is_geen_speur__en_ontwikkelingswerk | q_is_s_en_o_inhoudingsplichtige | pass |  |
| Marktonderzoek_is_geen_speur__en_ontwikkelingswerk | q_is_speur_en_ontwikkelingswerk | pass |  |
| Het_werk_van_een_S_O_belastingplichtige_zonder_personeel_telt_mee | q_is_s_en_o_inhoudingsplichtige | pass |  |
| Het_werk_van_een_S_O_belastingplichtige_zonder_personeel_telt_mee | q_is_speur_en_ontwikkelingswerk | pass |  |
| Werk_buiten_de_Europese_Unie_telt_niet_mee | q_is_s_en_o_inhoudingsplichtige | pass |  |
| Werk_buiten_de_Europese_Unie_telt_niet_mee | q_is_speur_en_ontwikkelingswerk | pass |  |
| Werk_dat_niet_systematisch_is_georganiseerd_telt_niet_mee | q_is_s_en_o_inhoudingsplichtige | pass |  |
| Werk_dat_niet_systematisch_is_georganiseerd_telt_niet_mee | q_is_speur_en_ontwikkelingswerk | pass |  |


## Coverage of the law's feature files

The law's feature files state 32 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 32 (32 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 31 |
| taken: is absent or is unknown (an expectation of no answer, when the twin computes the output) | 1 |
