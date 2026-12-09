# Migration ledger: rr_wet_op_het_kindgebonden_budget

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/wet_op_het_kindgebonden_budget.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 45 |
| approximated | 2 |
| residue | 2 |
| **total** | 49 |

Fidelity: **0 of 0** source test expectation(s) reproduced (0%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:wet_op_het_kindgebonden_budget#aantal_kinderen | input | encoded | input -> a fact the scenario states | rs_aantal_kinderen |  |
| rr:wet_op_het_kindgebonden_budget#adres | input | encoded | input -> a fact the scenario states | rs_adres |  |
| rr:wet_op_het_kindgebonden_budget#adres_huisnummer | input | encoded | input -> a fact the scenario states | rs_adres_huisnummer |  |
| rr:wet_op_het_kindgebonden_budget#adres_postcode | input | encoded | input -> a fact the scenario states | rs_adres_postcode |  |
| rr:wet_op_het_kindgebonden_budget#adres_straat | input | encoded | input -> a fact the scenario states | rs_adres_straat |  |
| rr:wet_op_het_kindgebonden_budget#adres_type | input | encoded | input -> a fact the scenario states | rs_adres_type |  |
| rr:wet_op_het_kindgebonden_budget#adres_woonplaats | input | encoded | input -> a fact the scenario states | rs_adres_woonplaats |  |
| rr:wet_op_het_kindgebonden_budget#belastingdienst_vermogen_vermogen | input | encoded | input -> a fact the scenario states | rs_belastingdienst_vermogen_vermogen |  |
| rr:wet_op_het_kindgebonden_budget#geboortedatum | input | encoded | input -> a fact the scenario states | rs_geboortedatum |  |
| rr:wet_op_het_kindgebonden_budget#inkomensgegevens_toetsingsinkomen | input | encoded | input -> a fact the scenario states | rs_inkomensgegevens_toetsingsinkomen |  |
| rr:wet_op_het_kindgebonden_budget#is_in_kinderen_gegevens | input | encoded | input -> a fact the scenario states | rs_is_in_kinderen_gegevens |  |
| rr:wet_op_het_kindgebonden_budget#is_in_medebewoners | input | encoded | input -> a fact the scenario states | rs_is_in_medebewoners |  |
| rr:wet_op_het_kindgebonden_budget#kinderen_data | input | encoded | input -> a fact the scenario states | rs_kinderen_data |  |
| rr:wet_op_het_kindgebonden_budget#kinderen_data_aantal_kinderen | input | encoded | input -> a fact the scenario states | rs_kinderen_data_aantal_kinderen |  |
| rr:wet_op_het_kindgebonden_budget#kinderen_data_kinderen_leeftijden | input | encoded | input -> a fact the scenario states | rs_kinderen_data_kinderen_leeftijden |  |
| rr:wet_op_het_kindgebonden_budget#kinderen_data_ontvangt_kinderbijslag | input | encoded | input -> a fact the scenario states | rs_kinderen_data_ontvangt_kinderbijslag |  |
| rr:wet_op_het_kindgebonden_budget#kinderen_gegevens_geboortedatum | input | encoded | input -> a fact the scenario states | rs_kinderen_gegevens_geboortedatum |  |
| rr:wet_op_het_kindgebonden_budget#kinderen_woonlanden | input | encoded | input -> a fact the scenario states | rs_kinderen_woonlanden |  |
| rr:wet_op_het_kindgebonden_budget#land_verblijf | input | encoded | input -> a fact the scenario states | rs_land_verblijf |  |
| rr:wet_op_het_kindgebonden_budget#nationaliteit | input | encoded | input -> a fact the scenario states | rs_nationaliteit |  |
| rr:wet_op_het_kindgebonden_budget#ontvangt_kinderbijslag | input | encoded | input -> a fact the scenario states | rs_ontvangt_kinderbijslag |  |
| rr:wet_op_het_kindgebonden_budget#partner_bsn | input | encoded | input -> a fact the scenario states | rs_partner_bsn |  |
| rr:wet_op_het_kindgebonden_budget#partner_geboortedatum | input | encoded | input -> a fact the scenario states | rs_partner_geboortedatum |  |
| rr:wet_op_het_kindgebonden_budget#partnerschap_type | input | encoded | input -> a fact the scenario states | rs_partnerschap_type |  |
| rr:wet_op_het_kindgebonden_budget#uwv_toetsingsinkomen_toetsingsinkomen | input | encoded | input -> a fact the scenario states | rs_uwv_toetsingsinkomen_toetsingsinkomen |  |
| rr:wet_op_het_kindgebonden_budget#vermogensgegevens_vermogen | input | encoded | input -> a fact the scenario states | rs_vermogensgegevens_vermogen |  |
| rr:wet_op_het_kindgebonden_budget#wet_brp_heeft_partner | input | encoded | input -> a fact the scenario states | rs_wet_brp_heeft_partner |  |
| rr:wet_op_het_kindgebonden_budget#afbouwpercentage | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_afbouwpercentage |  |
| rr:wet_op_het_kindgebonden_budget#alo_kop | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_alo_kop |  |
| rr:wet_op_het_kindgebonden_budget#basisbedrag_per_kind | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_basisbedrag_per_kind |  |
| rr:wet_op_het_kindgebonden_budget#drempelinkomen_alleenstaand | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_drempelinkomen_alleenstaand |  |
| rr:wet_op_het_kindgebonden_budget#drempelinkomen_partner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_drempelinkomen_partner |  |
| rr:wet_op_het_kindgebonden_budget#extra_12_15_jaar | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_extra_12_15_jaar |  |
| rr:wet_op_het_kindgebonden_budget#extra_16_17_jaar | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_extra_16_17_jaar |  |
| rr:wet_op_het_kindgebonden_budget#extra_drempel_partner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_extra_drempel_partner |  |
| rr:wet_op_het_kindgebonden_budget#wet_op_het_kindgebonden_budget_vermogensgrens_alleenstaand | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_wet_op_het_kindgebonden_budget_vermogensgrens_alleenstaand |  |
| rr:wet_op_het_kindgebonden_budget#wet_op_het_kindgebonden_budget_vermogensgrens_partner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_wet_op_het_kindgebonden_budget_vermogensgrens_partner |  |
| rr:wet_op_het_kindgebonden_budget#wet_op_het_kindgebonden_budget_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_wet_op_het_kindgebonden_budget_voldoet_aan_voorwaarden |  |
| rr:wet_op_het_kindgebonden_budget#leeftijdstoeslagen | derived | residue | residue block r1 with the rule's YAML | rs_leeftijdstoeslagen |  |
| rr:wet_op_het_kindgebonden_budget#woonlandfactor | derived | residue | residue block r2 with the rule's YAML | rs_woonlandfactor |  |
| rr:wet_op_het_kindgebonden_budget#alo_kop_bedrag | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_alo_kop_bedrag |  |
| rr:wet_op_het_kindgebonden_budget#wet_op_het_kindgebonden_budget_heeft_partner | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_wet_op_het_kindgebonden_budget_heeft_partner |  |
| rr:wet_op_het_kindgebonden_budget#kindgebonden_budget_jaar | derived | approximated | derived value -> a rule, the formula's names as conditions | rs_kindgebonden_budget_jaar | it reads residue (leeftijdstoeslagen, woonlandfactor), which the translation does not write |
| rr:wet_op_het_kindgebonden_budget#woonlandpercentage | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_woonlandpercentage |  |
| rr:wet_op_het_kindgebonden_budget#referentiedatum | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_referentiedatum |  |
| rr:wet_op_het_kindgebonden_budget#bsn | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_bsn |  |
| rr:wet_op_het_kindgebonden_budget#bsn | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_bsn |  |
| rr:wet_op_het_kindgebonden_budget#is_in_kinderen_woonlanden | input | encoded | input -> a fact the scenario states | rs_is_in_kinderen_woonlanden |  |
| article 2: iteratie over variabel aantal kinderen voor leeftijdstoeslag | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | FOREACH niet beschikbaar in v0.5.1 schema; het aantal kinderen is dynamisch en kan niet vooraf worden uitgerold |

## Residue

- **rr:wet_op_het_kindgebonden_budget#leeftijdstoeslagen** (derived) — residue block r1 with the rule's YAML; in the program: rs_leeftijdstoeslagen. 
- **rr:wet_op_het_kindgebonden_budget#woonlandfactor** (derived) — residue block r2 with the rule's YAML; in the program: rs_woonlandfactor. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|


## Coverage of the law's feature files

The law's feature files state 23 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| not written: an output the twin does not compute, or a scenario with no expectation it can state | 23 |
| taken: checked or pending | 0 |
