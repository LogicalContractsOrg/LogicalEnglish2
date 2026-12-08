# Migration ledger: rr_omgevingswet_energiebesparing_informatieplicht

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/omgevingswet/energiebesparing/informatieplicht.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-08
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 19 |
| approximated | 0 |
| residue | 0 |
| **total** | 19 |

Fidelity: **5 of 5** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:omgevingswet/energiebesparing/informatieplicht#elektriciteit_kwh | input | encoded | input -> a fact the scenario states | rs_elektriciteit_kwh |  |
| rr:omgevingswet/energiebesparing/informatieplicht#gasverbruik_m3 | input | encoded | input -> a fact the scenario states | rs_gasverbruik_m3 |  |
| rr:omgevingswet/energiebesparing/informatieplicht#verblijfsobject_gebruiksdoel | input | encoded | input -> a fact the scenario states | rs_verblijfsobject_gebruiksdoel |  |
| rr:omgevingswet/energiebesparing/informatieplicht#drempel_elektriciteit_kwh | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_drempel_elektriciteit_kwh |  |
| rr:omgevingswet/energiebesparing/informatieplicht#drempel_gas_m3 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_drempel_gas_m3 |  |
| rr:omgevingswet/energiebesparing/informatieplicht#drempel_onderzoek_elektriciteit_kwh | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_drempel_onderzoek_elektriciteit_kwh |  |
| rr:omgevingswet/energiebesparing/informatieplicht#drempel_onderzoek_gas_m3 | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_drempel_onderzoek_gas_m3 |  |
| rr:omgevingswet/energiebesparing/informatieplicht#rapportage_frequentie_jaren | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_rapportage_frequentie_jaren |  |
| rr:omgevingswet/energiebesparing/informatieplicht#rapportage_methode | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_rapportage_methode |  |
| rr:omgevingswet/energiebesparing/informatieplicht#volgende_deadline | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_volgende_deadline |  |
| rr:omgevingswet/energiebesparing/informatieplicht#voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_voldoet_aan_voorwaarden |  |
| rr:omgevingswet/energiebesparing/informatieplicht#heeft_energiebesparingsplicht | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_heeft_energiebesparingsplicht |  |
| rr:omgevingswet/energiebesparing/informatieplicht#heeft_informatieplicht | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_heeft_informatieplicht |  |
| rr:omgevingswet/energiebesparing/informatieplicht#heeft_onderzoeksplicht | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_heeft_onderzoeksplicht |  |
| rr:omgevingswet/energiebesparing/informatieplicht#rapportage_frequentie_jaren | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_rapportage_frequentie_jaren |  |
| rr:omgevingswet/energiebesparing/informatieplicht#volgende_rapportage_deadline | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_volgende_rapportage_deadline |  |
| rr:omgevingswet/energiebesparing/informatieplicht#rapportage_methode | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_rapportage_methode |  |
| rr:omgevingswet/energiebesparing/informatieplicht#bevoegd_gezag | derived | encoded | derived value -> a rule, the formula's names as conditions, 1 version(s) guarded by the calculation date | rs_bevoegd_gezag |  |
| rr:omgevingswet/energiebesparing/informatieplicht#is_woonfunctie | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_is_woonfunctie |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Grootverbruiker_zonder_woonfunctie_boven_de_elektriciteitsdrempel_heeft_energiebesparings__en_informatieplicht | q_heeft_energiebesparingsplicht | pass |  |
| Grootverbruiker_zonder_woonfunctie_boven_de_elektriciteitsdrempel_heeft_energiebesparings__en_informatieplicht | q_heeft_informatieplicht | pass |  |
| Grootverbruiker_zonder_woonfunctie_boven_de_elektriciteitsdrempel_heeft_energiebesparings__en_informatieplicht | q_heeft_onderzoeksplicht | pass |  |
| Grootverbruiker_zonder_woonfunctie_boven_de_elektriciteitsdrempel_heeft_energiebesparings__en_informatieplicht | q_voldoet_aan_voorwaarden | pass |  |
| Woonfunctie_op_het_BAG_adres_is_uitgezonderd_van_de_energiebesparingsplicht | q_voldoet_aan_voorwaarden | pass |  |

