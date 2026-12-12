# RegelRecht ↔ Logical English (Phase 3d)

RegelRecht is the Dutch government's "rules as code" project
(`NederlandseDigitaleDienst/regelrecht`, formerly `MinBZK/regelrecht`,
EUPL-1.2). Each law version is a YAML file: the articles' text, word for word,
beside the logic that runs it. The engine is written in Rust. The tests are
Gherkin scenarios. This folder translates RegelRecht into Logical English (LE)
and back. The plan is in lpsPlus `docs/migration/roadmap.md`, §5.6 and §8
"Phase 3d", revised on 8 December 2026. This README says how far the work got.

## State on 9 December 2026

| Step of the plan | State |
|---|---|
| 0. By hand, both ways, on one law | **Done.** BW 5:42 (boundary planting) with the Amsterdam ordinance that fills its open term: the LE twin passes its 21 scenarios; the twin written back by hand as RegelRecht YAML passes 21 of 21 on RegelRecht's engine; the original law passes 21 of 21 too. |
| 1. Oracle and readers | **Done.** The engine and RegelRecht's own BDD runner build without root (`sh fetch_oracle.sh bdd`). `rr_reader.pl` reads all 110 law files of the pinned corpus; `rr_gherkin.pl` reads all 117 `.feature` files. Two oracles: **the BDD runner** (`rr_bdd.pl`) runs every scenario, data tables and findings too: **536 scenarios, 536 passed** (this checks the oracle on RegelRecht's own corpus, not the translation) (124 of `corpus/regulation`, 412 of `corpus/demo`; about two minutes). **The `evaluate` command** (`rr_oracle.pl`, `gate.pl`), for the scenarios with parameters only: **221 expectations the same, 0 different, 0 errors**; 697 need the runner (data tables or findings). Where both run a scenario (129), they agree on all 129. The 135 errors and 9 differences of the first cut were all ours, none RegelRecht's (see *What step 1 taught*). |
| 2. Twins written by a program | **Works, one twin per law** (`rr_twin.pl`, 9 December 2026). A law is lowered to rules in RuleSpec's shape, as the Catala translator does, and RuleSpec's twin builder writes the program, its ledger and its scenarios. **A law another law reads is a twin of its own, which the reader's twin includes** (`includes these resources: "wet_brp_2020-01-01", …`): the cited law is lowered first, on its own, and the citing law reads its names, types, lists and records as that lowering made them, so both twins say the same templates. All the twins are side by side in `examples/migration/regelrecht/` (LE takes a local resource only below the including file's folder); a resource name is quoted (the parser reads `2020-01-01` as numbers). What a law passes to a law it reads (`referentiedatum: $verkiezingsdatum`) is a rule of the citing twin. **A lock file beside each twin that includes others** (`<twin>.includes.lock`) holds the sha256 of each included twin's text when it was built; `test_regelrecht.pl` checks that they still match. **FOREACH over a list input**: its members are individuals of a type of their own (`kinderen_gegevens_item`), in the list by a yes-or-no input (`is_in_kinderen_gegevens`), their fields inputs of that type; the filter is a yes-or-no of the type, a count or sum the twin builder's `count_over`/`sum_over`, OR at least one, AND none that fails; a scenario's JSON list gives the members (`individuals.<type>`). Texts joined by ADD are lib/text's `the joining of`; the year of a date lib/temporal's (both copied once beside the twins). **75 twins (70 of the demo corpus in `demo/`, 5 of the central test corpus); those that state expectations pass 327 of 327 in LE (9 December 2026, after the guru review: see below)**; an expectation that reads residue is pending, never removed. An expression the lowering does not write is residue in its twin (a list of the members' values, a FOREACH over a list another law computes, DATE, DATE_ADD in days). A name that several laws of the corpus define (63, `voldoet_aan_voorwaarden`) has its law's name in front in every twin. Refused: laws that read each other (a cycle: the AWB, `wet_inkomstenbelasting_2001`, two regulations), and `is_onder_curatele` (a parameter of one law that another computes). **Written back by `rr_export.pl`**: 13 twins that include nothing give 155 of 155 the same on the engine (these compare the export with the twin's own kept scenarios, not with the law's feature files); a twin that includes others is refused (`rr_export_refused`, also in File ▸ Export's check), until the exporter writes a law per twin and reads the others by `source: regulation`. The exported YAML validates against RegelRecht's schema (`validate_schema.py`). |
| 3. LE → RegelRecht (`rr_export.pl`) | **Works on three families of programs.** The step-0 twin: 21 of 21 on the engine. **The 41 RuleSpec twins (Axiom's US rules: SNAP, SSI, CTC, EITC, Medicaid; never RegelRecht): 41 of 41 export, and on RegelRecht's engine all 793 of their expected values are the same, 0 different, 0 errors** (`batch_export.pl`, 8 December 2026, evening). **The Catala twins (French law, in Français Logique): 9 of 13 export, and on the engine all 124 of their expected values are the same, 0 different, 0 errors** (`apl_locatif` 49 of 49, `smic` 29 of 29, `apl_foyer` 14 of 14, `section_132` 8 of 8, `apl_accession` 8 of 8, `bmaf` 6 of 6, `al_locatif` 5 of 5, `prestations_familiales` 4 of 4, `monthly_base` 1 of 1). The rules of `calculette_globale`, `eligibilite_al` and `eligibilite_apl` are written now; the three are refused only because their expected answers are pending in the LE twins too (they wait on residue), so there is nothing to test. `section_121` is refused: a sum over a set of periods, which for two persons rules derive. **`examples/regulatory/otherwise_table.le`** (an otherwise cascade, a decision table, three customers): 6 of 6. What is written: values of a thing (`the W of *a s* is *a v*`) and with no subject (a parameter, a definition when the program states it, an output when a query asks for it); one-place sentences of any shape (booleans); relations (an array parameter of records, either orientation) and `count`/`sum` over them (`FOREACH` with `filter` and `combine: ADD`), derived relations (their base relation, filtered) and what rules derive about a member (inlined inside the `FOREACH` as conditions or as a nested `IF`); tables of any other shape (keyed or dated facts, or rules with a key: unfolded into `IF` cases, up to 64 rows, never recursive); decision tables (`… under table T`, §17.3: an `IF` with a case per row, `first match` and `unique match`; `all matches` refused); `otherwise` (also nested, its guards as `NOT`), a value computed on the way by a cascade or an `or` (each branch gives the same one variable) written once as an output of its own (`<output>_value_<k>`) instead of multiplying the rule's cases, `or` (one case per branch, recursively, up to 64), `not`, comparisons, arithmetic, `A - B = 0`, `floor`/`ceiling`, minimum and maximum, the calculation date; `is in` (IN), `round`, `//` (FLOOR of DIVIDE), `months after` (DATE_ADD, or DATE_DIFF in months when the number is the unknown); propositions (templates with no place) as booleans; in another language than English, the kinds of template by the position of their places; values that a scenario does not state are passed as `null` (absent), not left out (which RegelRecht reads as unknown). A scenario about several things whose expected answers name them is written as one Gherkin scenario per thing (`<scenario>_<thing>`), with that thing's facts and the expectations that name it; otherwise the thing with most facts is the subject. The YAML is written at one space a level, simple comparisons in flow style and on the line of their `-`, and a presence test is left out where the value is only compared with `EQUALS` to a literal (false when absent; the type checker asks for none there), to stay under the engine's 1 MB limit (Medicaid: 794 KB, `apl_accession`: 965 KB, from 2.6 MB). In the scenarios an array parameter is a JSON cell, and RegelRecht's own BDD runner takes it so (`rr_bdd:bdd_check_law/3`, checked on `us_policies_test_derived`). **Articles:** one per document the rules cite (`with provenance D` or `… at L`), numbered by the locator when there is one (else the document), in the order of their first output; the article's text names the document and quotes the passages the rules quote (`confer "…"`), and says where the document's text is (`the text of D is at …`); each output's action cites it as `legal_basis` (`{law: D, article: L}`, or `{article: D}`); an article reads another article's output as an `input` whose `source` is that output (RegelRecht passes the scenario's parameters on, checked on the engine); outputs whose rules cite nothing are in article `1`. `$id` is the program's knowledge base name. Medicaid's pipeline: 86 articles; `apl_accession`: 18 articles, 981 KB (close to the 1 MB limit). |
| 4. Logisch Nederlands (Dutch LE) | **Not started.** |
| 5. File ▸ Open and Export, user guide, reviews, video | **File ▸ Open and File ▸ Export work.** `le_importers.pl` registers `importer(regelrecht, …)` (`rr_import.pl`: a law file, or a zip of a law with the laws it reads and its `scenarios/` folder; the law no other uploaded law reads opens, the laws it reads are twins beside it, from the upload or from the pinned corpus when the server has it, and a law in neither makes what it gives an input, with a note) and `exporter(regelrecht, …)` with its `export_check` (`le_import`'s 31 tests pass; `test_regelrecht.pl` opens zvw/werkgeversbijdrage zipped with its scenarios: 20 of 20). The user guide is `docs/user/integrations/regelrecht.md` (in `nav.json`, 9 December 2026); the video is lpsPlus `docs/sales/videos/regelrecht_in_le.cjs` (`RegelRechtInLE.mp4`); the review is lpsPlus `docs/reviews/RegelRecht_guruReport.md`. The gallery row is in `docs/user/integrations/gallery.md` (its video cell waits for the uploaded video; the systems map does not show RegelRecht yet). |

## The guru review of 9 December 2026: what is done, what is left

lpsPlus `docs/reviews/RegelRecht_guruReport.md` (a RegelRecht developer's
review of the twins) ends with 13 recommendations. Recommendations 1 to 10
were worked on on 9 December 2026, one commit each (`git log --grep "guru
review"`). For the agent who picks this up, per recommendation:

1. **Persons (partly done).** A law read twice with different values for one
   parameter (`wet_brp.leeftijd` with `bsn: $bsn` and with `bsn:
   $partner_bsn`) no longer becomes one value: the read with the other value
   is an input of its own (`partner_leeftijd`), and no twin has the rule *the
   bsn is a text if the partner bsn is the text* any more (`other_calls/2`).
   The AOW applicant of 60 with a partner of 70 is no longer entitled
   (test `a_partner_is_not_the_applicant`). **Left:** persons as subjects
   (*the leeftijd of \*a person\**), the partner read through `wet_brp`'s
   `partner_bsn`, every row of a data table keyed by `bsn` (`data_row/4`
   keeps one), so that the corpus scenarios *Partner die geen verzekerde is*
   (210773) and *Partner onder AOW-leeftijd* (121000) pass.
2. **Residue propagates (done).** `build/5` computes `taint_set/1` over the
   twin and the twins it includes; every expectation of a tainted value is
   pending (`% pending — it reads residue (X of the twin Y) …`, the twin
   builder's `pending_outputs` option) and the rule is *approximated* in the
   ledger. `set_aside` is gone: kieswet has its 9 scenarios.
3. **Unknown apart from no (done, but for IFs and included twins).** A boolean input that the law
   compares with false, negates, or declares `nullable` (and required) has
   three values (`"yes"`, `"no"`, `"absent"` when a case states null; an
   input that is not required and not given is `"absent"`). `NOT` is pushed
   down to the atoms (De Morgan, comparisons turned round, `NOT_IN` as `!=`),
   so an unknown input gives no answer. `is absent` and `is unknown` are
   expectations of no answer (`'$no_answer'` → `expects answers []` in
   `rulespec_twin.pl`); 2 that the twin answers anyway are pending with the
   difference named (handelsregisterwet_jaarrekening, the Diemen
   afstemmingsverordening). A yes-or-no output of the law with a plain
   expression (no IF, FOREACH or operation kept whole) that the law negates
   or compares with false has its own "no", `not_<output>`: the negation of
   its expression pushed down to the atoms (RFC-036), so kieswet's Aruba
   voter, with ingezetenschapsduur and public service not given, has neither
   *uitzondering* nor its "no", and no *heeft stemrecht* (test
   `unknown_is_not_no`). **Left:** the same for an output computed by an IF,
   and for a yes-or-no of an included twin (still negation as failure).
4. **Versions by date (done).** `valid_from` from the file name when the key
   is missing (`rr_reader:law_valid_from/3`, also in `rr_oracle`'s index); a
   rule ends the day before the next version of the same law in the same
   corpus (`effective_to`); a twin takes only the scenarios of its own dates;
   `sources/rr/<law>_<valid_from>.yaml`. No twin is `_1900-01-01`. **Left:**
   a cited law is still the version in force at the citing law's
   `valid_from` (not per scenario date).
5. **The exporter refuses (done).** A twin that includes another program,
   and a query about a template no rule concludes (it would be a parameter),
   throw `rr_export_refused`; `check_regelrecht/3` reports them; batch: each
   twin refused or passing. **Left:** the `'the text'` subject case (no longer
   reached: such twins are refused).
6. **YAML our corpus accepts (done).** `% RegelRecht law: {…}` in each
   twin's header; `export_file/4` writes `$id`, dates, `bwb_id`, `url`,
   `name`, the latest `$schema`, each article's number, url and text from the
   law file; version guards become `valid_from`/`valid_to`; booleans named by
   their output. Accijns and erfgrens validate with 0 errors (test
   `exports_validate_against_the_schema`); `erfgrens_exported.yaml`
   regenerated. **Left:** `$referencedate` in place of a `calculation_date`
   parameter where a rule still reads the date (AGE, DATE_ADD).
7. **The law and our notes (done).** A rule cites its action's `legal_basis`
   (*Burgerlijk Wetboek Boek 1, article 389*) and its text is at the url of
   the law file (else the original under `sources/<law>/`); `untranslatables`
   are *approximated* rows of the ledger. **Left:** `produces` and
   `temporal`.
8. **Coverage (done, per twin).** Each ledger ends with *Coverage of the
   law's feature files*. Totals of 9 December: the 55 feature files under
   `sources/` state 771 expectations; per twin, 490 taken (checked or
   pending; 327 checked and passing), 10 of no answer (`is absent`, `is
   unknown`), 163 in scenarios with a step the reader
   does not take, 45 with a `When` on another law, 27 not written (an output
   the twin does not compute), 22 of another version (counted under both
   versions), the rest in laws that have no twin. **Left:** a script that
   adds these up into this table instead of by hand.
9. **Rounding (done for precision).** `ROUND`, `CEIL` and `FLOOR` keep their
   precision (the excise twin now floors to one decimal, the
   huurtoeslag twin to whole euros). An output whose `type_spec` unit is
   eurocent says so in its name (*the hoogte toeslag in eurocent is …*).
   **Left:** units of inputs (an input's name is shared by the laws that
   read it), record fields typed from the declaration, list outputs typed as
   lists; a fixture run on RegelRecht's engine.
10. **Two corpora (done).** A law reads and is versioned within its corpus;
    demo twins in `examples/migration/regelrecht/demo/` (72 `example_alias`
    rows for the old names); each header names corpus, commit, path and
    sha256 (part of 11); the participatiewet crash (a `the collection:`
    parameter) is fixed; the folder README has a line per law file of the
    central corpus.

Known issue from recommendation 4: a twin's scenarios still say *as stated
in "sources/rr/<law>.test.yaml"*, the name before the files were named by
version (`<law>_<valid_from>.test.yaml`); the twin builder derives that path
from the module's id (`rulespec_twin:source_file_rel/2`). Pass the file's
path to the twin builder, or name the module by its version.

Not touched: recommendations 11 (a source lock in place of the twin lock),
12 (File ▸ Open notes) and 13 (Dutch readability). Rebuild all twins with
`swipl -g "consult(rr_twin), twins, halt."` (about 30 seconds); delete the
generated files first when names change (`*.le`, `*.ledger.*`, `*.lock`,
`sources/` in both folders, keeping `burgerlijk_wetboek_boek_5/`, `README.md`
and `LICENSE`).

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
- `rr_import.pl`: File ▸ Open of a RegelRecht law file (the importer of `le_importers.pl`).
- `validate_schema.py`: validates law files against RegelRecht's JSON schema (`jsonschema`).
- `test_regelrecht.pl`: 24 plunit tests (`testing/run_tests.sh migration regelrecht`).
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
   - the way back of a twin that includes others (above);
   - laws that read each other (a cycle of includes, which LE allows);
   - FOREACH: the list of a field of each member (`combine: none`, 60 in
     the corpus: a list output), and a FOREACH over a list that another
     law computes (wet_brp's `kinderen`);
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

### 13 December 2026: the twins rebuilt; RuleSpec's dated twins exported again

- The twins rebuilt with the RuleSpec builder of 11–13 December (one start
  constraint in place of a date in every rule; dated tables; the ledger's
  "in the program" in words): every test passes as before.
- The export of a RuleSpec twin whose rules are guarded by the calculation
  date (since RuleSpec R1 and R5 of 11–12 December) had been refused (the
  test `an_article_per_cited_document_on_the_engine`). `rr_export.pl` now:
  infers the law's `valid_from` from the guards when none is given (the
  latest date from which they hold) and drops the guards it implies
  (`inferred_valid_from/2`); writes a table of dated versions as its rows in
  force on that date, without the date column, its look-up without the date
  and the rule that only looked it up inlined (`undate_tables/3`); writes a
  rule left with no condition as a fact; reads the templates of `the
  functions are:`; and tests the presence of an input used inside a
  calculation (`MIN($household_size, 6)`) before a decision table compares it
  (the engine's N4). SNAP's cost-of-living deductions: 18 of 18 on the engine.

