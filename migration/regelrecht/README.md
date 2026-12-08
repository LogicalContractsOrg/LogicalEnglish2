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
| 3. LE → RegelRecht (`rr_export.pl`) | **Works on two families of programs.** The step-0 twin: 21 of 21 on the engine. The RuleSpec twins (Axiom's US rules, never RegelRecht): **27 of 41 export, and on RegelRecht's engine 189 of their 205 expected values are the same, 0 different**. The 16 errors: 13 in `ctc/us_statutes_26_24_h` (a sentence about a second thing, the taxpayer, is an input the `.feature` does not pass: "Variable not found"), 2 scenarios that ask for a constant directly, 1 in the miniature (its `.feature` gives `earned_income` twice). The 14 refused: 10 use template shapes not written yet (the SNAP COLA tables `… for *a household size* …` and other templates of three places, a relation that a rule concludes), 1 a disjunction that gives the value beyond 16 cases, and 3 take longer than the batch's 20 seconds (`ssi/…1382_e_1`, `snap/…2015_f`, `eitc/…32_c_2`: to look at). Shapes written: `the W of *a s* is *a v*`, `the W is *a v*` (a parameter, or a definition when the program states it as a fact), one-thing sentences (booleans), an `or` that gives the value (one `IF` case per branch, up to 16), a negated guard of an `otherwise` nested in a condition (`NOT` of its tests; its own variables, the rule's value among them, are local to it), `X = E` on a known `X` (a test), **relations as `FOREACH`** (`*a person* is a member of *a household*`: an array parameter, one record per member with the member's facts as fields; `the count of each …` and `the sum of each …` → `FOREACH` with `as: item`, a `filter` from the conditions about the member and `combine: ADD`), `otherwise`, `or`, `not`, comparisons, arithmetic, `floor`/`ceiling`, minimum and maximum, the calculation date. In the scenarios an array parameter is a JSON cell (`| a_member_of | [{"…": true}] |`): `rr_oracle` reads it, but RegelRecht's own BDD grammar may want a data table instead (to check). `examples/regulatory`: 0 of 199. |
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
2. **The 14 refused RuleSpec twins and the 16 errors, then other programs.**
   Run `swipl -g "consult(batch_export), batch('examples/migration/rulespec'), halt."`
   (27 of 41 now, 189 the same, 0 different, 16 errors). In order:
   - the SNAP COLA tables (6 twins): a value by household size, `the W for
     *a number* is *an amount*`, which becomes a RegelRecht `definitions`
     table or an `IF` on the size;
   - the 3 time-outs: profile `export_file/3` on each;
   - a sentence about a second thing: pass it in the `.feature` (CTC 13 errors);
   - the miniature's duplicate `earned_income`;
   - then whether RegelRecht's BDD runner takes an array parameter as a JSON
     cell, and the plan's other candidates (FEMA, an OpenFisca-France
     allowance, a LOMO program).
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
