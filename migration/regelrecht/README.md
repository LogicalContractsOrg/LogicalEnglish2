# RegelRecht ↔ Logical English (Phase 3d)

RegelRecht is the Dutch government's "rules as code" project
(`NederlandseDigitaleDienst/regelrecht`, formerly `MinBZK/regelrecht`,
EUPL-1.2). Each law version is a YAML file: the articles' text, word for word,
beside the logic that runs it. The engine is written in Rust. The tests are
Gherkin scenarios. This folder translates RegelRecht into Logical English (LE)
and back. The plan is in lpsPlus `docs/migration/roadmap.md`, §5.6 and §8
"Phase 3d", revised on 8 December 2026. This README says how far the work got.

## State on 8 December 2026, late evening

| Step of the plan | State |
|---|---|
| 0. By hand, both ways, on one law | **Done.** BW 5:42 (boundary planting) with the Amsterdam ordinance that fills its open term: the LE twin passes its 21 scenarios; the twin written back by hand as RegelRecht YAML passes 21 of 21 on RegelRecht's engine; the original law passes 21 of 21 too. |
| 1. Oracle and readers | **Done.** The engine and RegelRecht's own BDD runner build without root (`sh fetch_oracle.sh bdd`). `rr_reader.pl` reads all 110 law files of the pinned corpus; `rr_gherkin.pl` reads all 117 `.feature` files. Two oracles: **the BDD runner** (`rr_bdd.pl`) runs every scenario, data tables and findings too: **536 scenarios, 536 passed** (124 of `corpus/regulation`, 412 of `corpus/demo`; about two minutes). **The `evaluate` command** (`rr_oracle.pl`, `gate.pl`), for the scenarios with parameters only: **221 expectations the same, 0 different, 0 errors**; 697 need the runner (data tables or findings). Where both run a scenario (129), they agree on all 129. The 135 errors and 9 differences of the first cut were all ours, none RegelRecht's (see *What step 1 taught*). |
| 2. Twins written by a program | **Works on 21 laws** (`rr_twin.pl`). A law and the laws it cites are lowered to rules in RuleSpec's shape, as the Catala translator does, and RuleSpec's twin builder writes the program, its ledger and its scenarios. **21 twins; every expectation they state passes in LE: 188 of 188.** **Written back by `rr_export.pl`, they and the step-0 twin give 209 of 209 the same on RegelRecht's engine** (`algemene_ouderdomswet_gegevens` is not written back: its 3 expectations wait on `year_of`, residue). What is lowered: parameters (a yes-or-no the law tests for absence as a text, "yes" or "no"); a parameter named after an output of the same law as that output, `overridable`; outputs and their actions (IF, comparisons, AND/OR/NOT, arithmetic, MIN/MAX, ROUND, FLOOR, CEIL, IN, also over a list definition, DATE_DIFF, AGE, DATE_ADD in months or years); definitions; an input from another output of the law or of another law (`source: regulation`: the cited law is lowered into the same module, only the outputs some written rule reads, its parameters taking what the citing law passes, `$referencedate` the calculation date); data sources (`source: {}`): the scenario's table row whose key is the case's; a field of a record (`$adres.postcode` → an input `adres_postcode`, typed by what it is compared with or assigned to; `$referencedate.year`, `.iso`); a record a rule reads whole as a code, or tests only for absence ("present"); an open term's default. Every name is in lower case (LE reads capitals as a variable); a name another law has taken gets its law's name in front. A presence test is dropped, an absence test is `absent(x)` (added to RuleSpec's twin builder). Of 65 law versions with scenarios, 44 are refused: FOREACH (25), no scenario the lowering takes (5), an input of one law that another computes (3), LIST (2), DATE (2), DATE_ADD in days (2), IN over a name (1), a name the law does not declare (4). |
| 3. LE → RegelRecht (`rr_export.pl`) | **Works on three families of programs.** The step-0 twin: 21 of 21 on the engine. **The 41 RuleSpec twins (Axiom's US rules: SNAP, SSI, CTC, EITC, Medicaid; never RegelRecht): 41 of 41 export, and on RegelRecht's engine all 793 of their expected values are the same, 0 different, 0 errors** (`batch_export.pl`, 8 December 2026, evening). **The Catala twins (French law, in Français Logique): 9 of 13 export, and on the engine all 124 of their expected values are the same, 0 different, 0 errors** (`apl_locatif` 49 of 49, `smic` 29 of 29, `apl_foyer` 14 of 14, `section_132` 8 of 8, `apl_accession` 8 of 8, `bmaf` 6 of 6, `al_locatif` 5 of 5, `prestations_familiales` 4 of 4, `monthly_base` 1 of 1). The rules of `calculette_globale`, `eligibilite_al` and `eligibilite_apl` are written now; the three are refused only because their expected answers are pending in the LE twins too (they wait on residue), so there is nothing to test. `section_121` is refused: a sum over a set of periods, which for two persons rules derive. **`examples/regulatory/otherwise_table.le`** (an otherwise cascade, a decision table, three customers): 6 of 6. What is written: values of a thing (`the W of *a s* is *a v*`) and with no subject (a parameter, a definition when the program states it, an output when a query asks for it); one-place sentences of any shape (booleans); relations (an array parameter of records, either orientation) and `count`/`sum` over them (`FOREACH` with `filter` and `combine: ADD`), derived relations (their base relation, filtered) and what rules derive about a member (inlined inside the `FOREACH` as conditions or as a nested `IF`); tables of any other shape (keyed or dated facts, or rules with a key: unfolded into `IF` cases, up to 64 rows, never recursive); decision tables (`… under table T`, §17.3: an `IF` with a case per row, `first match` and `unique match`; `all matches` refused); `otherwise` (also nested, its guards as `NOT`), a value computed on the way by a cascade or an `or` (each branch gives the same one variable) written once as an output of its own (`<output>_value_<k>`) instead of multiplying the rule's cases, `or` (one case per branch, recursively, up to 64), `not`, comparisons, arithmetic, `A - B = 0`, `floor`/`ceiling`, minimum and maximum, the calculation date; `is in` (IN), `round`, `//` (FLOOR of DIVIDE), `months after` (DATE_ADD, or DATE_DIFF in months when the number is the unknown); propositions (templates with no place) as booleans; in another language than English, the kinds of template by the position of their places; values that a scenario does not state are passed as `null` (absent), not left out (which RegelRecht reads as unknown). A scenario about several things whose expected answers name them is written as one Gherkin scenario per thing (`<scenario>_<thing>`), with that thing's facts and the expectations that name it; otherwise the thing with most facts is the subject. The YAML is written at one space a level, simple comparisons in flow style and on the line of their `-`, and a presence test is left out where the value is only compared with `EQUALS` to a literal (false when absent; the type checker asks for none there), to stay under the engine's 1 MB limit (Medicaid: 794 KB, `apl_accession`: 965 KB, from 2.6 MB). In the scenarios an array parameter is a JSON cell, and RegelRecht's own BDD runner takes it so (`rr_bdd:bdd_check_law/3`, checked on `us_policies_test_derived`). **Articles:** one per document the rules cite (`with provenance D` or `… at L`), numbered by the locator when there is one (else the document), in the order of their first output; the article's text names the document and quotes the passages the rules quote (`confer "…"`), and says where the document's text is (`the text of D is at …`); each output's action cites it as `legal_basis` (`{law: D, article: L}`, or `{article: D}`); an article reads another article's output as an `input` whose `source` is that output (RegelRecht passes the scenario's parameters on, checked on the engine); outputs whose rules cite nothing are in article `1`. `$id` is the program's knowledge base name. Medicaid's pipeline: 86 articles; `apl_accession`: 18 articles, 981 KB (close to the 1 MB limit). |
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
- `gate.pl`: step 1's gate over the corpus with `evaluate` (`swipl -g "consult(gate), gate, halt."`).
- `rr_bdd.pl`: RegelRecht's own BDD runner as the oracle (`bdd_run/2` per corpus,
  results kept in `.cache/bdd_<corpus>.pl`; `bdd_check_law/3` for one exported law;
  `swipl -g "consult(rr_bdd), bdd_gate, halt."` runs both corpora and compares
  the two oracles).
- `rr_export.pl`: LE → RegelRecht YAML and a `.feature` file (`export_file/3`).
- `batch_export.pl`: tries the exporter on every program of a folder.
- `rr_twin.pl`: RegelRecht → LE twins (`twin/1`, `twins/0`; step 2).
- `test_regelrecht.pl`: 17 plunit tests (`testing/run_tests.sh migration regelrecht`).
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

## What step 1 taught (8 December 2026, late evening)

1. **The first gate's 135 errors and 9 differences were our reader's.** Five
   causes: `When I evaluate outputs "a, b" of "L"` names several outputs
   (110 errors); each `When` names its own law, not the feature's first one;
   `parameter "k" is 40000` has no quotes, and `parameter "k" is the
   collection:` takes a table; a cell `{…}` is a JSON object (a decision
   value of the AWB); `is absent` is `null`, while `is unknown` is
   RegelRecht's unknown, and the two are not the same. A scenario's own
   calculation date comes after the Background's. `rr_oracle` also passes
   the laws a law cites (`regulation: X`, at any depth), as the runner has
   the whole corpus loaded, and finds a law's version by an index of the
   corpus (the gate: 28 seconds, from several minutes).
2. **The runner needs the C compiler to take Rust's target names.** zig
   refuses `--target=x86_64-unknown-linux-gnu`; `fetch_oracle.sh`'s
   wrappers drop the vendor part. `RUSTFLAGS` is set because the
   workspace's cargo configuration links with `mold`.
3. **`UK` and `DU` were variables that LE does not read as variables.**
   `le_grammar:is_id/1` leaves `UK` out (*the UK* is a place), and French
   reads `DU` as *de le*. `le_writer`'s variable names now skip both kinds
   (`ok_id/3`, `contraction_id/1`). The twins that had them were rebuilt
   by their translators: Catala `apl_accession`, `apl_locatif`,
   `al_locatif`, and the spreadsheet `cms_mlr` (all their tests still pass;
   `cms_mlr` needs `pip install oletools` to keep its macros in the
   ledger). In each, a case that used the variable could never apply.

## Next, in order (for the agent who picks this up)

1. **The rest of the candidates.** RuleSpec is done (41 of 41, 793 of
   793); Catala 9 of 13 (124 of 124), and three of the other four wait on
   expected answers that the LE twins do not have yet. Left:
   - `section_121`: a sum over a set of things (`*a period* is in …`)
     that is not a relation of the rule's subject; for two persons the set
     is itself derived by rules;
   - FEMA (`examples/regulatory/fema`): relations between a claim and its
     losses (`arises under`, `has`) and queries about a template read as
     a table;
   - OpenFisca-France's `prime_rentree` (a miniature): periods (`2024-09`),
     period arithmetic and a three-place value (income of a person for a
     period);
   - LOMO: the programs describe rules and have no expected answers, so
     there is nothing to check on RegelRecht; `deontic.le` reads
     `le_holds/1`.
2. **What is left of the exporter's structure.** Articles, their text and
   `legal_basis` are written (above). Left: an included program
   (`includes these resources:`) as a law of its own, read through
   `source: {regulation: …, output: …}` (no twin includes one, so nothing
   tests it yet); `valid_from` and the publication date from the program
   (no program states them; `1900-01-01` now); sharing the analysis with
   `../rulespec/rulespec_export.pl` where the two agree (decision 7 of the
   October plan). LE keeps one of a rule's locator and its quote: with
   both (`at section 3, confer "…"`), the quote replaces the locator
   (`le_provenance:light_provenance/2`), so such an article is numbered by
   its document.
3. **Step 2, the rest.** In order of the laws they would bring:
   - FOREACH (25): mostly a count of the members of a list that meet a
     condition (`combine: ADD`, body 1: 38 in the corpus) and the list of a
     field of each member (`combine: none`: 60). RuleSpec's twin builder
     has relations and `count_where`, but between entities (a person and
     a household), and these twins have no entity (`subject(none)`): the
     lowering must give the case an entity and the list's members one of
     their own, a `data_relation` between them, and the scenario's JSON
     list as the relation's rows (as RuleSpec's tests give them);
   - `year_of` and the parts of a date (`DATE`, the calculation date's
     month): LE has them in `lib/temporal.le`, which the twins would
     include (`algemene_ouderdomswet_gegevens`, `zorgtoeslagwet`);
   - an input of one law that another law computes (`is_onder_curatele`);
   - DATE_ADD in days or weeks; LIST; IN over a name;
   - an open term's implementing regulation (BW 5:42 with the Amsterdam
     ordinance, which step 0 wrote by hand);
   - expectations of no value (`is absent`), which the twin builder cannot
     state yet (left out and counted; none in the 21 twins);
   - the way back of a sum of `if`s that the twin builder writes as a
     helper sentence ("condition 1 of …").
4. **Steps 4 and 5** as the plan says: a Dutch column on German's word-order
   machinery (`i18n/languages.csv` and the other CSVs), `le_importers.pl`
   rows (an importer that finds a law by its `$schema`, and an exporter that
   returns `exported(File, Text, Notes, [])` like the other writers), the
   guide `docs/user/integrations/regelrecht.md` with its `nav.json` entry,
   the reviews, and the video.
