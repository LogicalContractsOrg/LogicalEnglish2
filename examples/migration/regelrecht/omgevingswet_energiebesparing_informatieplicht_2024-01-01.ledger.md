# Migration ledger: rr_omgevingswet_energiebesparing_informatieplicht

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/omgevingswet/energiebesparing/informatieplicht.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 28 |
| approximated | 0 |
| residue | 0 |
| **total** | 28 |

Fidelity: **5 of 5** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:omgevingswet/energiebesparing/informatieplicht#elektriciteit_kwh | input | encoded | input -> a fact the scenario states | rs_elektriciteit_kwh |  |
| rr:omgevingswet/energiebesparing/informatieplicht#gasverbruik_m3 | input | encoded | input -> a fact the scenario states | rs_gasverbruik_m3 |  |
| rr:omgevingswet/energiebesparing/informatieplicht#is_woonfunctie | input | encoded | input -> a fact the scenario states | rs_is_woonfunctie |  |
| rr:omgevingswet/energiebesparing/informatieplicht#organisatie_gegevens_aantal_werknemers | input | encoded | input -> a fact the scenario states | rs_organisatie_gegevens_aantal_werknemers |  |
| rr:omgevingswet/energiebesparing/informatieplicht#organisatie_gegevens_datum_aanvang | input | encoded | input -> a fact the scenario states | rs_organisatie_gegevens_datum_aanvang |  |
| rr:omgevingswet/energiebesparing/informatieplicht#organisatie_gegevens_rechtsvorm | input | encoded | input -> a fact the scenario states | rs_organisatie_gegevens_rechtsvorm |  |
| rr:omgevingswet/energiebesparing/informatieplicht#organisatie_gegevens_status | input | encoded | input -> a fact the scenario states | rs_organisatie_gegevens_status |  |
| rr:omgevingswet/energiebesparing/informatieplicht#organisatie_gegevens_vestigingsadres | input | encoded | input -> a fact the scenario states | rs_organisatie_gegevens_vestigingsadres |  |
| rr:omgevingswet/energiebesparing/informatieplicht#verblijfsobject_gebruiksdoel | input | encoded | input -> a fact the scenario states | rs_verblijfsobject_gebruiksdoel |  |
| rr:omgevingswet/energiebesparing/informatieplicht#verblijfsobject_oppervlakte | input | encoded | input -> a fact the scenario states | rs_verblijfsobject_oppervlakte |  |
| rr:omgevingswet/energiebesparing/informatieplicht#verblijfsobject_status | input | encoded | input -> a fact the scenario states | rs_verblijfsobject_status |  |
| rr:omgevingswet/energiebesparing/informatieplicht#vestigingsadres | input | encoded | input -> a fact the scenario states | rs_vestigingsadres |  |
| rr:omgevingswet/energiebesparing/informatieplicht#drempel_elektriciteit_kwh | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_drempel_elektriciteit_kwh |  |
| rr:omgevingswet/energiebesparing/informatieplicht#drempel_gas_m3 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_drempel_gas_m3 |  |
| rr:omgevingswet/energiebesparing/informatieplicht#drempel_onderzoek_elektriciteit_kwh | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_drempel_onderzoek_elektriciteit_kwh |  |
| rr:omgevingswet/energiebesparing/informatieplicht#drempel_onderzoek_gas_m3 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_drempel_onderzoek_gas_m3 |  |
| rr:omgevingswet/energiebesparing/informatieplicht#rapportage_frequentie_jaren | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_rapportage_frequentie_jaren |  |
| rr:omgevingswet/energiebesparing/informatieplicht#omgevingswet_energiebesparing_informatieplicht_rapportage_methode | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_omgevingswet_energiebesparing_informatieplicht_rapportage_methode |  |
| rr:omgevingswet/energiebesparing/informatieplicht#omgevingswet_energiebesparing_informatieplicht_volgende_deadline | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_omgevingswet_energiebesparing_informatieplicht_volgende_deadline |  |
| rr:omgevingswet/energiebesparing/informatieplicht#omgevingswet_energiebesparing_informatieplicht_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_omgevingswet_energiebesparing_informatieplicht_voldoet_aan_voorwaarden |  |
| rr:omgevingswet/energiebesparing/informatieplicht#heeft_energiebesparingsplicht | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_heeft_energiebesparingsplicht |  |
| rr:omgevingswet/energiebesparing/informatieplicht#heeft_informatieplicht | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_heeft_informatieplicht |  |
| rr:omgevingswet/energiebesparing/informatieplicht#heeft_onderzoeksplicht | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_heeft_onderzoeksplicht |  |
| rr:omgevingswet/energiebesparing/informatieplicht#rapportage_frequentie_jaren | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_rapportage_frequentie_jaren |  |
| rr:omgevingswet/energiebesparing/informatieplicht#volgende_rapportage_deadline | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_volgende_rapportage_deadline |  |
| rr:omgevingswet/energiebesparing/informatieplicht#omgevingswet_energiebesparing_informatieplicht_rapportage_methode | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_omgevingswet_energiebesparing_informatieplicht_rapportage_methode |  |
| rr:omgevingswet/energiebesparing/informatieplicht#omgevingswet_energiebesparing_informatieplicht_bevoegd_gezag | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_omgevingswet_energiebesparing_informatieplicht_bevoegd_gezag |  |
| rr:omgevingswet/energiebesparing/informatieplicht#adres | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_adres |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Grootverbruiker_zonder_woonfunctie_boven_de_elektriciteitsdrempel_heeft_energiebesparings__en_informatieplicht | q_heeft_energiebesparingsplicht | pass |  |
| Grootverbruiker_zonder_woonfunctie_boven_de_elektriciteitsdrempel_heeft_energiebesparings__en_informatieplicht | q_heeft_informatieplicht | pass |  |
| Grootverbruiker_zonder_woonfunctie_boven_de_elektriciteitsdrempel_heeft_energiebesparings__en_informatieplicht | q_heeft_onderzoeksplicht | pass |  |
| Grootverbruiker_zonder_woonfunctie_boven_de_elektriciteitsdrempel_heeft_energiebesparings__en_informatieplicht | q_omgevingswet_energiebesparing_informatieplicht_voldoet_aan_voorwaarden | pass |  |
| Woonfunctie_op_het_BAG_adres_is_uitgezonderd_van_de_energiebesparingsplicht | q_omgevingswet_energiebesparing_informatieplicht_voldoet_aan_voorwaarden | pass |  |


## Coverage of the law's feature files

The law's feature files state 5 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 5 (5 pass, 0 fail) and keeps 0 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 5 |
