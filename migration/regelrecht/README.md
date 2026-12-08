# RegelRecht ↔ Logical English (Phase 3d)

RegelRecht is the Dutch government's "rules as code" project
(`NederlandseDigitaleDienst/regelrecht`, formerly `MinBZK/regelrecht`,
EUPL-1.2). Each law version is a YAML file: the articles' text, word for word,
beside the logic that runs it. The engine is written in Rust. The tests are
Gherkin scenarios. This folder translates RegelRecht into Logical English (LE)
and back. The plan is in lpsPlus `docs/migration/roadmap.md`, §5.6 and §8
"Phase 3d", revised on 8 December 2026. This README says how far the work got.

## State on 8 December 2026, evening (work stopped at a time limit)

| Step of the plan | State |
|---|---|
| 0. By hand, both ways, on one law | **Done.** BW 5:42 (boundary planting) with the Amsterdam ordinance that fills its open term: the LE twin passes its 21 scenarios; the twin written back by hand as RegelRecht YAML passes 21 of 21 on RegelRecht's engine; the original law passes 21 of 21 too. |
| 1. Oracle and readers | **Done, first cut.** The engine builds without root (`fetch_oracle.sh`). `rr_reader.pl` reads all 110 law files of the pinned corpus. `rr_gherkin.pl` reads all 117 `.feature` files (253 scenarios). `gate.pl` runs 74 features: 92 expectations the same, 9 different, 135 engine errors, 682 not run (they need data tables). |
| 2. Twins written by a program | **Not started.** The only twin is the hand-written one of step 0. |
| 3. LE → RegelRecht (`rr_export.pl`) | **Works on three families of programs.** The step-0 twin: 21 of 21 on the engine. **The 41 RuleSpec twins (Axiom's US rules: SNAP, SSI, CTC, EITC, Medicaid; never RegelRecht): 41 of 41 export, and on RegelRecht's engine all 793 of their expected values are the same, 0 different, 0 errors** (`batch_export.pl`, 8 December 2026, evening). **The Catala twins (French law, in Français Logique): 9 of 13 export, and on the engine 111 of their 124 expected values are the same, 0 different, 13 errors** (`apl_locatif` 49 of 49, `smic` 29 of 29, `apl_foyer` 14 of 14, `section_132` 8 of 8, `bmaf` 6 of 6, `prestations_familiales` 4 of 4, `monthly_base` 1 of 1; `apl_accession` is over the engine's 1 MB limit, 8 errors; `al_locatif` fails the type checker, 5 errors). Refused: `calculette_globale` and `eligibilite_al` (a rule whose value its conditions do not give), `section_121` (an aggregate over a relation of another thing), `eligibilite_apl` (a variable no condition gives a value). What is written: values of a thing (`the W of *a s* is *a v*`) and with no subject (a parameter, a definition when the program states it, an output when a query asks for it); one-place sentences of any shape (booleans); relations (an array parameter of records, either orientation) and `count`/`sum` over them (`FOREACH` with `filter` and `combine: ADD`), derived relations (their base relation, filtered) and what rules derive about a member (inlined inside the `FOREACH` as conditions or as a nested `IF`); tables of any other shape (keyed or dated facts, or rules with a key: unfolded into `IF` cases, up to 64 rows, never recursive); `otherwise` (also nested, its guards as `NOT`), `or` (one case per branch, recursively, up to 64), `not`, comparisons, arithmetic, `A - B = 0`, `floor`/`ceiling`, minimum and maximum, the calculation date; `is in` (IN), `round`, `//` (FLOOR of DIVIDE), `months after` (DATE_ADD, or DATE_DIFF in months when the number is the unknown); propositions (templates with no place) as booleans; in another language than English, the kinds of template by the position of their places; values that a scenario does not state are passed as `null` (absent), not left out (which RegelRecht reads as unknown). A scenario about several things takes the thing with most facts as its subject. The YAML is written at one space a level, with simple comparisons in flow style, to stay under the engine's 1 MB limit (Medicaid: 794 KB). Refused: a query about a template read as a table (`the W for *a thing* is *a value*`, e.g. `examples/regulatory/otherwise_table.le`). In the scenarios an array parameter is a JSON cell (`rr_oracle` reads it; RegelRecht's own BDD runner may want a data table: to check). |
| 4. Logisch Nederlands (Dutch LE) | **Not started.** |
| 5. File ▸ Open and Export, user guide, reviews, video | **Export registered**: `le_importers.pl` has `exporter(regelrecht, …)` and `export_check(regelrecht, …)`, so File ▸ Export offers RegelRecht and refuses with the reasons (`le_import`'s tests pass). Not done: File ▸ Open (needs step 2), the user guide and its `nav.json` entry, the gallery row, the reviews, the video. |

## Files

- `corpus.pl`: the pinned commit (`9a4d7c79`, 8 December 2026; the latest schema is v0.8.26).
- `fetch_sources.sh`: downloads that commit into `.cache/regelrecht` (gitignored).
- `fetch_oracle.sh`: builds the engine's `evaluate` binary. It installs `rustup` as
  a user. When the machine has no `cc`, it uses `pip install ziglang` as the C
  compiler and linker. The first build takes 10 to 20 minutes on two cores.
- `rr_reader.pl`: reads a law file into terms (`read_law/2`). `op_census/2` counts the
  operations. Operations kept whole for now: `AGE`, `DATE_ADD`, `DATE_PART`,
  `DAY_OF_WEEK`, some `LIST`s. Sections the reader does not translate:
  `hooks` (16), `overrides` (1).
- `rr_gherkin.pl`: reads a `.feature` file into terms (`feature_file/2`).
- `rr_oracle.pl`: runs `evaluate` on one law with a scenario's parameters
  (`check_feature/3`, `summary/2`). RegelRecht's "unknown" is a dict
  `{"__unknown": true, …}`; the oracle counts it as `null`.
- `gate.pl`: step 1's gate over the corpus (`swipl -g "consult(gate), gate, halt."`).
- `rr_export.pl`: LE → RegelRecht YAML and a `.feature` file (`export_file/3`).
- `batch_export.pl`: tries the exporter on every program of a folder.
- `test_regelrecht.pl`: 5 plunit tests (`testing/run_tests.sh migration regelrecht`).
- The twin and the written-back files are in LE2
  `examples/migration/regelrecht/burgerlijk_wetboek_boek_5/`:
  - `erfgrens_2024-01-01.le`: the twin.
  - `erfgrens_from_le.yaml` and `.feature`: written by hand.
  - `erfgrens_exported.yaml` and `.feature`: written by `rr_export.pl`.

## What step 0 taught (read before going on)

1. **An input not given is "unknown"; it is not `null` (RFC-036).** When a
   scenario does not pass a parameter, the engine answers "unknown" for every
   output that reads it, whatever the law's `IF` says about `null`. LE has no
   stated null: a fact is there or it is not. So the twin follows the engine.
   The scenario `no_summons` of BW 5:42 shows this: the law's `IF` says
   `false`, but the engine and the `.feature` file both say unknown.
2. **The engine's type checker is strict, and it is a free gate.** It refuses
   an `IF` whose default is `null` when the output is not `nullable` (N3). It
   refuses arithmetic on a value that may be absent, unless the value is first
   tested for absence (N4). It refuses a test for presence after an earlier
   case of the same `IF` has already tested for absence (N1). The exporter
   now marks every output `nullable`. It drops presence tests that an earlier
   case has made redundant (`path_tidy/4`). It turns a last case that has no
   condition into the `default`.
3. **An LE `otherwise` cascade maps to an `IF` directly.** LE lowers it to
   `or(A, and(not(A'), B))`, and `IF` takes the first case that matches, so
   the guards are dropped (`alternatives/2`).
4. **Capitalised codes are an LE trap.** `GM0363` in a rule is read as a
   variable, so the rule matched every municipality, and the twin's tests did
   not see it. The exporter showed it, because it wrote a presence test where
   a comparison was expected. The twin now writes codes in lower case. A
   twin builder must quote or lower-case such values.
5. **The engine's `evaluate` command does not take data tables.** 682 of the
   corpus's expectations give data with
   `Given the following "T" data with key "K"`. RegelRecht's own BDD runner
   (`cargo test --test bdd` in `packages/engine`) handles them. The next
   oracle should drive that runner, or `packages/engine/src/bin/*`, not
   `evaluate`.

## Next, in order (for the agent who picks this up)

1. **The oracle for data tables.** Run RegelRecht's BDD runner on the pinned
   corpus and keep its results per scenario. Then explain the 135 engine
   errors and the 9 differences of `gate.pl`. Some come from
   `Given law … is loaded` laws that the CLI resolves only through
   `extra_laws`, and some from open terms.
2. **The rest of the Catala twins, then other programs.** RuleSpec is done
   (41 of 41, 793 of 793); Catala 9 of 13 (111 the same, 0 different, 13
   errors). Next, in order:
   - `al_locatif`: read the type checker's 2 findings (an output's type);
   - `apl_accession`: over 1 MB; write repeated sub-expressions once (an
     output per derived value read twice) instead of inlining them;
   - `eligibilite_apl`, `calculette_globale`, `eligibilite_al`: find the
     variable that no condition gives a value (`RR_DEBUG=1` times each step;
     the refusal quotes the rule's body);
   - `section_121`: an aggregate over a relation of another thing than the
     rule's subject;
   - `the W for *a thing* is *a value*` asked about by a query is a value now;
     LE decision tables (`… under table …`, `otherwise_table.le`) are not
     written yet;
   - the plan's other candidates (FEMA, an OpenFisca-France allowance, a LOMO
     program); check that RegelRecht's BDD runner takes an array parameter as
     a JSON cell.
3. **The exporter's structure.** It writes one article now. It should write
   one article per LE `section`, the article's `text` from the quoted
   source, and `legal_basis` from the trailers (`as stated in … at …`). It
   should write a `source` with `regulation` and `output` from an include.
   It should take `$id`, `valid_from` and the dates from the program, not
   fixed values. It should also share the analysis with
   `../rulespec/rulespec_export.pl` where the two agree (decision 7 of the
   October plan).
4. **Step 2, `rr_twin.pl`.** Write each IR of `rr_reader.pl` as LE text, after
   the step-0 twin's patterns (`the W of *a s* is *a v*`, cascades, absence
   as `it is not the case that … is a X`). Turn each scenario's parameters
   into facts, in lower case or quoted. Start with the laws whose scenarios
   use parameters only: BW 5, the participation act's `bijstand` (22 of 22
   the same), `wet_open_overheid` (16), `vreemdelingenwet_2000` (4).
5. **Steps 4 and 5** as the plan says: a Dutch column on German's word-order
   machinery (`i18n/languages.csv` and the other CSVs), `le_importers.pl`
   rows (an importer that finds a law by its `$schema`, and an exporter that
   returns `exported(File, Text, Notes, [])` like the other writers), the
   guide `docs/user/integrations/regelrecht.md` with its `nav.json` entry,
   the reviews, and the video.
