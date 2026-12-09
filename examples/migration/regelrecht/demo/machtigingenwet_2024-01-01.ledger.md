# Migration ledger: rr_machtigingenwet

Source: RegelRecht (NederlandseDigitaleDienst/regelrecht) — sources/rr/machtigingenwet.yaml
Translator: LE2 migration/regelrecht
Date: 2026-12-09
Source licence: EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 3 |
| approximated | 2 |
| residue | 10 |
| **total** | 15 |

Fidelity: **0 of 0** source test expectation(s) reproduced (0%).

**16 further expectation(s) are pending** (waits for residue r2): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| rr:machtigingenwet#machtigingenwet_voldoet_aan_voorwaarden | derived | encoded | derived judgment -> a rule concluding a sentence, 1 version(s) guarded by the calculation date | rs_machtigingenwet_voldoet_aan_voorwaarden |  |
| rr:machtigingenwet#bevoegde_functionarissen | derived | residue | residue block r1 with the rule's YAML | rs_bevoegde_functionarissen |  |
| rr:machtigingenwet#machtigingenwet_heeft_delegaties | derived | residue | residue block r2 with the rule's YAML | rs_machtigingenwet_heeft_delegaties |  |
| rr:machtigingenwet#machtigingenwet_subject_ids | derived | residue | residue block r3 with the rule's YAML | rs_machtigingenwet_subject_ids |  |
| rr:machtigingenwet#machtigingenwet_subject_names | derived | residue | residue block r4 with the rule's YAML | rs_machtigingenwet_subject_names |  |
| rr:machtigingenwet#machtigingenwet_subject_types | derived | residue | residue block r5 with the rule's YAML | rs_machtigingenwet_subject_types |  |
| rr:machtigingenwet#machtigingenwet_delegation_types | derived | residue | residue block r6 with the rule's YAML | rs_machtigingenwet_delegation_types |  |
| rr:machtigingenwet#bevoegdheden | derived | residue | residue block r7 with the rule's YAML | rs_bevoegdheden |  |
| rr:machtigingenwet#machtigingenwet_permissions | derived | residue | residue block r8 with the rule's YAML | rs_machtigingenwet_permissions |  |
| rr:machtigingenwet#machtigingenwet_valid_from_dates | derived | residue | residue block r9 with the rule's YAML | rs_machtigingenwet_valid_from_dates |  |
| rr:machtigingenwet#machtigingenwet_valid_until_dates | derived | residue | residue block r10 with the rule's YAML | rs_machtigingenwet_valid_until_dates |  |
| rr:machtigingenwet#is_in_functionarissen | input | encoded | input -> a fact the scenario states | rs_is_in_functionarissen |  |
| input functionarissen_item | input | encoded | a name no rule defines -> a fact the scenario states | rs_functionarissen_item |  |
| article 240: iteratie over variabel aantal functionarissen en bevoegdheden | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | FOREACH niet beschikbaar in v0.5.1 schema; het aantal functionarissen en bevoegdheden per rechtspersoon is dynamisch en kan niet vooraf worden uitgerold |
| article 240: vertegenwoordigingsbevoegdheid van eigenaar (eenmanszaak), vennoot/maat (VOF, maatschap) en beherend vennoot (CV) (definitie eigenaar_functies) | untranslatable | approximated | what the law file's authors list as not encoded (untranslatables): the twin does not encode it either |  | Art. 2:240 BW regelt uitsluitend de vertegenwoordiging van rechtspersonen met een bestuur in de zin van Boek 2 BW. Eenmanszaak, VOF, maatschap en CV zijn geen rechtspersonen en hebben geen bestuur; hun vertegenwoordigingsbevoegdheid berust op Boek 7A BW (titel 9, maatschap/vennootschap) en op de vennootschapsovereenkomst, niet op art. 2:240. Die wettekst staat niet in dit corpus (alleen Burgerlijk Wetboek Boek 2 en de Handelsregisterwet 2007), dus de grondslag kan hier niet worden aangehaald. |

## Residue

- **rr:machtigingenwet#bevoegde_functionarissen** (derived) — residue block r1 with the rule's YAML; in the program: rs_bevoegde_functionarissen. 
- **rr:machtigingenwet#machtigingenwet_heeft_delegaties** (derived) — residue block r2 with the rule's YAML; in the program: rs_machtigingenwet_heeft_delegaties. 
- **rr:machtigingenwet#machtigingenwet_subject_ids** (derived) — residue block r3 with the rule's YAML; in the program: rs_machtigingenwet_subject_ids. 
- **rr:machtigingenwet#machtigingenwet_subject_names** (derived) — residue block r4 with the rule's YAML; in the program: rs_machtigingenwet_subject_names. 
- **rr:machtigingenwet#machtigingenwet_subject_types** (derived) — residue block r5 with the rule's YAML; in the program: rs_machtigingenwet_subject_types. 
- **rr:machtigingenwet#machtigingenwet_delegation_types** (derived) — residue block r6 with the rule's YAML; in the program: rs_machtigingenwet_delegation_types. 
- **rr:machtigingenwet#bevoegdheden** (derived) — residue block r7 with the rule's YAML; in the program: rs_bevoegdheden. 
- **rr:machtigingenwet#machtigingenwet_permissions** (derived) — residue block r8 with the rule's YAML; in the program: rs_machtigingenwet_permissions. 
- **rr:machtigingenwet#machtigingenwet_valid_from_dates** (derived) — residue block r9 with the rule's YAML; in the program: rs_machtigingenwet_valid_from_dates. 
- **rr:machtigingenwet#machtigingenwet_valid_until_dates** (derived) — residue block r10 with the rule's YAML; in the program: rs_machtigingenwet_valid_until_dates. 

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|


## Coverage of the law's feature files

The law's feature files state 17 expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks 0 (0 pass, 0 fail) and keeps 16 as pending comments.

| what became of an expectation | count |
|---|---|
| taken: checked or pending | 16 |
| not taken: a step the reader does not take | 1 |
