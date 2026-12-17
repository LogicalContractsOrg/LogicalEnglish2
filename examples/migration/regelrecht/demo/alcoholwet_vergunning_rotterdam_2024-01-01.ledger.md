# Migration ledger: rr_alcoholwet_vergunning_rotterdam

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/alcoholwet/vergunning/rotterdam.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-17
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 54 |
| approximated | 2 |
| residue | 0 |
| **total** | 56 |

Fidelity: **11 of 11** source test expectation(s) reproduced (100%).

**2 further expectation(s) are pending** (it reads residue (is_onder_curatele of the twin burgerlijk_wetboek_handelingsonbekwaamheid_2024-01-01), which the translation does not write): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:alcoholwet/vergunning/rotterdam#adres | input | encoded | input -> a fact the scenario states | the adres is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#adres_huisnummer | input | encoded | input -> a fact the scenario states | the adres huisnummer is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#adres_postcode | input | encoded | input -> a fact the scenario states | the adres postcode is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#adres_straat | input | encoded | input -> a fact the scenario states | the adres straat is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#adres_type | input | encoded | input -> a fact the scenario states | the adres type is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#adres_woonplaats | input | encoded | input -> a fact the scenario states | the adres woonplaats is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#advies_mate_van_gevaar | input | encoded | input -> a fact the scenario states | the advies mate van gevaar is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#advies_uitgebracht | input | encoded | input -> a fact the scenario states | the rule advies uitgebracht holds |  |
| rr:alcoholwet/vergunning/rotterdam#alcoholwet_register_sociale_hygiene_is_geregistreerd | input | encoded | input -> a fact the scenario states | the rule alcoholwet register sociale hygiene is geregistreerd holds |  |
| rr:alcoholwet/vergunning/rotterdam#bsn | input | encoded | input -> a fact the scenario states | the bsn is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#financieringsrisico | input | encoded | input -> a fact the scenario states | the rule financieringsrisico holds |  |
| rr:alcoholwet/vergunning/rotterdam#geboortedatum | input | encoded | input -> a fact the scenario states | the geboortedatum is *a date* |  |
| rr:alcoholwet/vergunning/rotterdam#handelsregisterwet_bedrijfsgegevens_status | input | encoded | input -> a fact the scenario states | the handelsregisterwet bedrijfsgegevens status is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#heeft_alcoholvergunning | input | encoded | input -> a fact the scenario states | the rule heeft alcoholvergunning holds |  |
| rr:alcoholwet/vergunning/rotterdam#heeft_bemoeienis_bedrijfsvoering | input | encoded | input -> a fact the scenario states | the rule heeft bemoeienis bedrijfsvoering holds |  |
| rr:alcoholwet/vergunning/rotterdam#is_in_curatele_als_curandus | input | encoded | input -> a fact the scenario states | *a curatele_als_curandus_item* is in curatele als curandus |  |
| rr:alcoholwet/vergunning/rotterdam#is_in_kinderen_gegevens | input | encoded | input -> a fact the scenario states | *a kinderen_gegevens_item* is in kinderen gegevens |  |
| rr:alcoholwet/vergunning/rotterdam#is_in_medebewoners | input | encoded | input -> a fact the scenario states | *a medebewoners_item* is in medebewoners |  |
| rr:alcoholwet/vergunning/rotterdam#is_onder_curatele | input | encoded | input -> a fact the scenario states | the case is onder curatele |  |
| rr:alcoholwet/vergunning/rotterdam#kinderen_gegevens_geboortedatum | input | encoded | input -> a fact the scenario states | the kinderen gegevens geboortedatum of *a kinderen_gegevens_item* is *a date* |  |
| rr:alcoholwet/vergunning/rotterdam#land_verblijf | input | encoded | input -> a fact the scenario states | the land verblijf is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#mate_van_gevaar | input | encoded | input -> a fact the scenario states | the mate van gevaar is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#nationaliteit | input | encoded | input -> a fact the scenario states | the nationaliteit is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#organisatie_gegevens_aantal_werknemers | input | encoded | input -> a fact the scenario states | the organisatie gegevens aantal werknemers is *a number* |  |
| rr:alcoholwet/vergunning/rotterdam#organisatie_gegevens_datum_aanvang | input | encoded | input -> a fact the scenario states | the organisatie gegevens datum aanvang is *a date* |  |
| rr:alcoholwet/vergunning/rotterdam#organisatie_gegevens_rechtsvorm | input | encoded | input -> a fact the scenario states | the organisatie gegevens rechtsvorm is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#organisatie_gegevens_status | input | encoded | input -> a fact the scenario states | the organisatie gegevens status is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#organisatie_gegevens_vestigingsadres | input | encoded | input -> a fact the scenario states | the organisatie gegevens vestigingsadres is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#partner_bsn | input | encoded | input -> a fact the scenario states | the partner bsn is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#partner_geboortedatum | input | encoded | input -> a fact the scenario states | the partner geboortedatum is *a date* |  |
| rr:alcoholwet/vergunning/rotterdam#partnerschap_type | input | encoded | input -> a fact the scenario states | the partnerschap type is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#registratie_is_geregistreerd | input | encoded | input -> a fact the scenario states | the registratie is geregistreerd is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#registratie_naam | input | encoded | input -> a fact the scenario states | the registratie naam is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#registratie_registratiedatum | input | encoded | input -> a fact the scenario states | the registratie registratiedatum is *a date* |  |
| rr:alcoholwet/vergunning/rotterdam#registratie_registratienummer | input | encoded | input -> a fact the scenario states | the registratie registratienummer is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#relatie_tot_strafbare_feiten | input | encoded | input -> a fact the scenario states | the rule relatie tot strafbare feiten holds |  |
| rr:alcoholwet/vergunning/rotterdam#schriftelijke_verklaring_bevestigd | input | encoded | input -> a fact the scenario states | the rule schriftelijke verklaring bevestigd holds |  |
| rr:alcoholwet/vergunning/rotterdam#slecht_levensgedrag_bij_verlening | input | encoded | input -> a fact the scenario states | the rule slecht levensgedrag bij verlening holds |  |
| rr:alcoholwet/vergunning/rotterdam#type_bedrijf | input | encoded | input -> a fact the scenario states | the type bedrijf is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#vloeroppervlakte_horecalokaliteit | input | encoded | input -> a fact the scenario states | the vloeroppervlakte horecalokaliteit is *a number* |  |
| rr:alcoholwet/vergunning/rotterdam#voldoet_aan_nationale_eisen | input | encoded | input -> a fact the scenario states | the rule voldoet aan nationale eisen holds |  |
| rr:alcoholwet/vergunning/rotterdam#voorschriften_geadviseerd | input | encoded | input -> a fact the scenario states | the rule voorschriften geadviseerd holds |  |
| rr:alcoholwet/vergunning/rotterdam#weigeringsgrond_nationaal | input | approximated | input -> a fact the scenario states | the weigeringsgrond nationaal is *a text* | it reads residue (is_onder_curatele of the twin burgerlijk_wetboek_handelingsonbekwaamheid_2024-01-01), which the translation does not write |
| rr:alcoholwet/vergunning/rotterdam#wet_brp_leeftijd | input | encoded | input -> a fact the scenario states | the wet brp leeftijd is *a number* |  |
| rr:alcoholwet/vergunning/rotterdam#alcoholwet_vergunning_rotterdam_bibob_beschikking_type | derived | encoded | derived value -> a rule, the formula's names as conditions | the alcoholwet vergunning rotterdam bibob beschikking type is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#alcoholwet_vergunning_rotterdam_bibob_ernstig_gevaar | derived | encoded | derived value -> a rule, the formula's names as conditions | the alcoholwet vergunning rotterdam bibob ernstig gevaar is *a text* |  |
| rr:alcoholwet/vergunning/rotterdam#alcoholwet_vergunning_rotterdam_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence | the rule alcoholwet vergunning rotterdam voldoet aan voorwaarden holds |  |
| rr:alcoholwet/vergunning/rotterdam#alcoholwet_vergunning_rotterdam_heeft_recht_op_vergunning | derived | encoded | derived judgment -> a rule concluding a sentence | the rule alcoholwet vergunning rotterdam heeft recht op vergunning holds |  |
| rr:alcoholwet/vergunning/rotterdam#alcoholwet_vergunning_rotterdam_heeft_actieve_vergunning | derived | encoded | derived judgment -> a rule concluding a sentence | the rule alcoholwet vergunning rotterdam heeft actieve vergunning holds |  |
| rr:alcoholwet/vergunning/rotterdam#alcoholwet_vergunning_rotterdam_weigeringsgrond | derived | approximated | derived value -> a rule, the formula's names as conditions | the alcoholwet vergunning rotterdam weigeringsgrond is *a text* | it reads residue (is_onder_curatele of the twin burgerlijk_wetboek_handelingsonbekwaamheid_2024-01-01), which the translation does not write |
| rr:alcoholwet/vergunning/rotterdam#referentiedatum | derived | encoded | derived value -> a rule, the formula's names as conditions | the referentiedatum is *a date* |  |
| rr:alcoholwet/vergunning/rotterdam#leeftijd_leidinggevende | derived | encoded | derived value -> a rule, the formula's names as conditions | the leeftijd leidinggevende is *a number* |  |
| rr:alcoholwet/vergunning/rotterdam#vloeroppervlakte | derived | encoded | derived value -> a rule, the formula's names as conditions | the vloeroppervlakte is *a number* |  |
| rr:alcoholwet/vergunning/rotterdam#is_van_slecht_levensgedrag | derived | encoded | derived judgment -> a rule concluding a sentence | the case is van slecht levensgedrag |  |
| rr:alcoholwet/vergunning/rotterdam#is_ingeschreven_svh_register | derived | encoded | derived judgment -> a rule concluding a sentence | the case is ingeschreven svh register |  |
| rr:alcoholwet/vergunning/rotterdam#beschikking_type | derived | encoded | derived value -> a rule, the formula's names as conditions | the beschikking type is *a text* |  |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| Succesvolle_aanvraag___alle_eisen_artikel_8_en_10_voldaan | q_alcoholwet_vergunning_rotterdam_heeft_recht_op_vergunning | pass |  |
| Succesvolle_aanvraag___alle_eisen_artikel_8_en_10_voldaan | q_alcoholwet_vergunning_rotterdam_voldoet_aan_voorwaarden | pass |  |
| Succesvolle_aanvraag___precies_21_jaar__grenswaarde_artikel_8_lid_1_onder_a_ | q_alcoholwet_vergunning_rotterdam_heeft_recht_op_vergunning | pass |  |
| Succesvolle_aanvraag___precies_21_jaar__grenswaarde_artikel_8_lid_1_onder_a_ | q_alcoholwet_vergunning_rotterdam_voldoet_aan_voorwaarden | pass |  |
| Succesvolle_aanvraag___precies_35_m2_vloeroppervlakte__grenswaarde_artikel_10_lid_2_ | q_alcoholwet_vergunning_rotterdam_heeft_recht_op_vergunning | pass |  |
| Succesvolle_aanvraag___precies_35_m2_vloeroppervlakte__grenswaarde_artikel_10_lid_2_ | q_alcoholwet_vergunning_rotterdam_voldoet_aan_voorwaarden | pass |  |
| Afwijzing___ernstig_gevaar_volgens_Bibob_advies | q_alcoholwet_vergunning_rotterdam_heeft_recht_op_vergunning | pass |  |
| Afwijzing___ernstig_gevaar_volgens_Bibob_advies | q_alcoholwet_vergunning_rotterdam_voldoet_aan_voorwaarden | pass |  |
| Controle___zelfde_gegevens_zonder_Bibob_advies_voldoen_aan_alle_voorwaarden | q_alcoholwet_vergunning_rotterdam_voldoet_aan_voorwaarden | pass |  |
| Afwijzing___onderneming_is_uitgeschreven_uit_handelsregister | q_alcoholwet_vergunning_rotterdam_heeft_recht_op_vergunning | pass |  |
| Afwijzing___onderneming_is_uitgeschreven_uit_handelsregister | q_alcoholwet_vergunning_rotterdam_voldoet_aan_voorwaarden | pass |  |


## Coverage of the law's feature files

The law's feature files state 28 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 11 (11 pass, 0 fail) and keeps 2 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 7 |
| not taken: @wip (RegelRecht's own runner leaves it out) | 15 |
| taken: is absent or is unknown (an expectation of no answer, when the twin computes the output) | 6 |
