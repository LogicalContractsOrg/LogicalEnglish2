# Axiom RuleSpec → Logical English

*Copyright Miguel Calejo · Apache License 2.0 · published "as is": the tests pass on the versions named below, and there is no promise to follow later versions of the other system. The translators' overview is [`../README.md`](../README.md). The user guide is [`docs/user/integrations/rulespec.md`](../../docs/user/integrations/rulespec.md).*

## What it reads and writes

It reads **RuleSpec**, the format in which the Axiom Foundation publishes
United States statutes, regulations and agency policies as executable
modules (`rulespec-us`, CC BY 4.0; the engine `axiom-rules-engine`, MIT).
A module is one YAML file for one provision, with its tests in a companion
`.test.yaml`; it imports other modules by a durable identifier
(`us:statutes/7/2014/e/6/A`).

It writes one Logical English program per module, holding the module and
every module it imports, each rule citing its provision, and the module's
tests as scenarios; a migration ledger beside it; and the originals under
`sources/`. The way back writes a Logical English program as a RuleSpec
module whose test cases Axiom's engine runs. Both directions use the shared
migration machinery of LE2 (`le_writer.pl`, `le_migration.pl`; see
`docs/dev/migration.md`).

`rulespec_twin.pl` is also the writer of the OpenFisca, PolicyEngine and
Catala twins (`../openfisca/`, `../catala/`): those readers build a RuleSpec-like
module and call `module_migration/3`, passing `source(_)`, `translator(_)`
and `licence(_)` options so that the ledger names their own source,
translator and licence (the defaults are RuleSpec's; `licence(none)` leaves
the line out).

## What it needs

- To open a module (File ▸ Open) or translate one: nothing outside LE2.
  SWI-Prolog's `library(yaml)` reads the YAML; `rs_yaml_read/2` expands
  first what it does not read (more than 17 anchors, an anchor on a scalar,
  `<<` merges).
- To rebuild the published twins: the corpus, `rulespec-us` at commit
  `f468c8d` (4 October 2026), fetched by `fetch_sources.sh` into
  `.cache/rulespec-us`, and the engine's answers in `runs/`.
- To check against the engine: Rust and Python 3, to build
  `axiom-rules-engine` from source at commit `e9757b4` (5 October 2026)
  with `fetch_oracle.sh` and run it with `rulespec_oracle.py`.

## The files

| File | What it does |
|---|---|
| `fetch_sources.sh`, `corpus.pl`, `prepare_root.py` | the corpus: `rulespec-us` at commit `f468c8d` (4 October 2026) into `.cache/rulespec-us`; the copy the engine loads, `.cache/root/rulespec-us`, with only the metadata the engine refuses normalised (below); the modules written as twins |
| `fetch_oracle.sh`, `rulespec_oracle.py` | the oracle: the engine built from source at commit `e9757b4` (5 October 2026), and a runner that turns each test case into an execution request as Axiom's own harness does (`axiom-encode`), runs it in explain mode and keeps the results in `runs/<module>.json` |
| `rulespec_reader.pl` | YAML (SWI-Prolog's `library(yaml)`, with the anchors and merges it does not read expanded first: `rs_yaml_read/2`), the import closure, and a parser of the formula language written after the format reference (`docs/rulespec-format.md` of the engine) |
| `gate.pl` | the reader's parse of every formula against the engine's lowering |
| `rulespec_twin.pl` | a module and its imports → the migration term: templates, rules, facts, tests as scenarios, the ledger |
| `rulespec_build.pl`, `build.pl` | builds the twins into LE2 (`le2_paths:twins_dir(rulespec, D)`), with the originals under each group's `sources/` |
| `rulespec_import.pl` | File ▸ Open (LE2's `le_import.pl` registry, `../le_importers.pl`) |
| `rulespec_export.pl`, `roundtrip.pl` | File ▸ Export to Another System… → RuleSpec, and the round trip through Axiom's engine |
| `test_rulespec.pl` | plunit: the grammar, the YAML anchors and merges, the closure, the wording, three twins, a derived relation both ways, an import with a missing module, the export and its refusals, the round trip's last run |
| `test_fixtures/` | a module of the engine's SNAP-unit example of a derived relation, and its tests (written for the translator's tests; the engine passes them) |
| `results.py` | the table below |

## How to run

From the root of the LE2 checkout:

```sh
migration/rulespec/fetch_sources.sh     # the corpus, normalised
migration/rulespec/fetch_oracle.sh      # the engine (Rust; see the script)
python3 migration/rulespec/rulespec_oracle.py --all-under us/statutes/7   # the engine on the tests
python3 migration/rulespec/rulespec_oracle.py --force us:statutes/7/2014/e/2/B   # one module (RULESPEC_RUNS=dir to write elsewhere)
./myswipl.sh -q migration/rulespec/gate.pl < /dev/null
./myswipl.sh -q migration/rulespec/build.pl                    # all twins
./myswipl.sh -q migration/rulespec/build.pl -- us:statutes/7/2017/a
./myswipl.sh -q migration/rulespec/roundtrip.pl < /dev/null    # LE -> RuleSpec -> engine
./myswipl.sh -q -g run_tests -t halt migration/rulespec/test_rulespec.pl
```

**The engine and the corpus are a moving pair.** The released binaries
(v0.2.2, 20 August 2026) refuse fields the corpus has used since September,
and the corpus itself lists 636 load failures, of 527 modules, on its own
pinned engine (`tools/known-engine-load-failures.txt` at the commit above). Every class of those failures but
one is metadata the engine does not execute, so `prepare_root.py` copies the
jurisdiction folders and changes only that: a list of citation paths keeps
its first, an unknown `source_verification` field (a copy of the parameter
values for the corpus checker) is dropped, 22 files and folders whose names
the engine refuses (`47:294.yaml`, `He-W 704`, an en dash) are left out.
Rules, formulas and tests are untouched; the list is
`.cache/root/normalised.txt`. Composition modules (`module.kind:
composition`) are compiled by another command and are not translated.

## The mapping

The user guide has the same mapping for a RuleSpec author; this table has
the details a maintainer needs.

| RuleSpec | The twin says |
|---|---|
| a module and its `imports` | one program: each imported module's rules under a comment naming its provision, imports first. The engine compiles the closure into one program too (`src/compile.rs`: a duplicate derived rule is an error, duplicate parameters are merged with a warning when compatible and an error otherwise), but requests address inputs and outputs by qualified id (`module#name`, `module#input.name`). The twin drops the qualifier; a name defined twice keeps the first module's rule, an approximated ledger row (none in the published twins) |
| `kind: parameter`, a number | one rule per version, guarded by the calculation date and labelled with the rule's name: `rule snap_minimum_allotment_rate with provenance "7 USC 2017(a)", confer "8 percent": the snap minimum allotment rate is 0.08 if the calculation date is a date D and 2008-10-01 <= D.`; a fact when the guard is dropped (see dated `versions`): `the state plan child age threshold is 19, as stated in "42 CFR 435.603(f)(3)(iv)(A)".` The `source` field is the provenance, a quoted part of it a `confer`; the provision is a document whose text is the module's original in `sources/` |
| an indexed parameter (`indexed_by`, `values`) | one fact per row: `the snap maximum allotment table for 3 is 785` |
| a parameter whose formula is an expression (`1 / 2`) | a rule (the engine, too, lowers it as a derived value) |
| `kind: derived`, a value | a rule concluding `the <name> of *a household* is *an amount*` (the noun from `entity`, the value's from `dtype`: Money an amount, Rate a rate, a count a number) |
| `kind: derived`, `dtype: Judgment` | a rule concluding a sentence: `*a household* is snap eligible`, `*a household* fails gross income standard`, `the snap net income of *a household* exceeds poverty line` (the name's verb, when it has one, starts the predicate) |
| a name no rule defines | an input: a template the scenario states (`; undefined`); read as a condition, a sentence stated when true (LE reads a sentence not stated as not holding, which is the engine's `not_holds`, not its `undetermined`) |
| a formula's names | conditions, each read once: `the snap net income of the household is an amount N` |
| `+ - * /`, `max`, `min`, `floor`, `ceil` | LE arithmetic, `the maximum of A and B is C`, `floor()`, `ceiling()` |
| `table[expr]` | a condition on the table's fact at the index |
| `if … : … elif … : … else: …` | an `otherwise` cascade; inside arithmetic, a cascade of its own binding the value |
| `match x:` with `_` | the same, comparing `x` with each pattern; without `_`, the cascade has no last branch: no value, where the engine stops with an evaluation error (the format reference asks for the `_` arm) |
| `and`, `or`, `not` in a judgment | the conditions in disjunctive normal form: each alternative a rule of its own (`rule …_1`, `…_2`), negations pushed inward, a comparison one unit; past 12 alternatives, nested |
| `exactly_one(a, b, c)` | the alternatives written out: a and not b and not c, … |
| `data_relation` (`arguments: [Person, Household]`) | a two-place sentence, `*a person* is a member of *a household*`; without `arguments`, the entities of the rules that aggregate over it (the group) and of the values they read of each record (the member); two of one kind, `*a person* is related to *an other person* by …`, the case's subject the second, its records `person_2`, `person_3`, … and each question asked of the subject |
| `derived_relation` (`source_relation`, `current_slot`, `related_slot`, `member_relation`, `entity`) | a rule concluding a two-place sentence: the source relation holds, and the related record is not *excluded from* the relation, a judgment whose rules are the filter's negation (none when the filter always holds); the alias names the same sentence, and a rule scoped to the `entity` is of the current entity. A filter that tests membership of a relation, or reads a value of the current entity of another kind, is residue |
| `len`, `sum`, `count_where`, `sum_where` over a relation | `the count of each person such that …`, `the sum of each amount such that …` |
| `period_start` | `the calculation date`, which the scenario states |
| dated `versions` | each version a rule guarded by the calculation date (on or after its start, before the next version's start or on or before its inclusive `effective_to`); a rule with one version open at its end that starts before 2000 carries no guard (it is in force for every test) |
| an `else: 0` branch, a rule naming its subject only under a negation | the condition `the household is a household`, each scenario stating `household_1 is a household`, so the answer names the household |
| `rounding:` on a money output | approximated in the ledger (6 rules of the whole corpus, none in scope); `lib/rounding` has the modes |
| a test case | a scenario citing the test file and the case; its inputs facts, a relation's items related things with their own facts, each output an expectation of the query named after the rule (`q_snap_regular_month_allotment`); `not_holds` an expectation with no answer |
| `a == b` of two yes-or-no values (a declared `Boolean` input, a judgment) | both hold, or neither |
| `days_between`, `date_add_*`, `*_over_periods` | residue blocks with the rule's YAML (none in the twins of scope) |

## The way back

`rulespec_export.pl` reads a loaded program (`le_writer:kb_to_ir/2`), not its
text. A template concluded by rules becomes a derived rule; a fact without a
subject a parameter; facts with a key an indexed parameter; a two-place
sentence no rule concludes a data relation (without `arguments` when its two
places are of one kind); a two-place sentence its rules conclude from
another two-place sentence of the same two things a `derived_relation` of
that source, its filter the rules' other conditions; anything else an input. A rule's
conditions become its formula: the values its conditions read become names,
its arithmetic the formula, its comparisons and sentences the conditions;
several rules for one sentence `or`; an `otherwise` cascade `if … else`, or
a `match` when it has no last branch and compares one value with constants;
the calculation-date guards dated versions. The scenarios become the test
cases, a sentence not stated `false`. It refuses, with the reason, a value
concluded only under conditions (RuleSpec has no "no value"), a value read
of something other than the rule's subject outside an aggregate, several
rules concluding one value that are not dated versions, and a template of
three places or more. The editor's export puts the test cases after the
module as a commented block (one file); `export_files/4` writes the two.

## How it is checked

- **The gate** (`gate.pl`, `runs/gate.txt`, 24 November 2026): the reader's
  parse of every formula of the 44 modules in scope for SNAP, the Child Tax
  Credit, the EITC and SSI equals the engine's own lowering of it, 351 of
  351.
- **The oracle** (`rulespec_oracle.py`, `runs/<module>.json`): the engine,
  run by this translator's own runner (Axiom's harness `axiom-encode` was
  not run), reproduces 210 of the 214 test cases of the 40 twins' modules.
  In 3 cases of 7 U.S.C. 2014(c) the test file gives one value under two
  qualified names (`us:regulations/7-cfr/273/10#snap_total_gross_income`
  and `us:statutes/7/2014/c#input.snap_total_gross_income`), which the
  runner hands to the engine as one input: a limit of the runner. In 1
  Medicaid case (`annual_f2i_elected_support_uses_annual_stream`) the
  engine's outputs differ from the test file's.
- **The twins** (`build.pl`, each twin's ledger; 7 October 2026, Medicaid 1
  December 2026): 1,512 ledger elements encoded, 11 approximated (a value
  of one entity read by a rule of another, outside an aggregate, which the
  engine also evaluates for the same identifier), no residue; **788 of 788
  expected answers pass** in 214 scenarios. 22 more are pending, as
  comments in their scenarios: the 13 of the 3 cases of 2014(c) and the 9
  of the one Medicaid case above.
- **The way back** (`roundtrip.pl`, `runs/roundtrip.txt`, 1 December
  2026): 38 of the 40 twins, exported, compile and pass every test case on
  the engine; 2 (`us_statutes_26_24_d`, `us_statutes_26_32`) are refused,
  because the EITC module they include concludes `eitc_phase_out_start`
  only under conditions; none disagrees.
- **The miniature** (`examples/migration/rulespec/miniature/`, 8 December
  2026): the twin of `test_fixtures/`, written by `rulespec_import.pl`, 5
  of 5 expected answers; its header and ledger name it as our own module
  (Apache-2.0), not as `rulespec-us`, by hand.
- **Unit tests** (`test_rulespec.pl`): the grammar, the YAML anchors and
  merges, the import closure, the wording, three twins, a derived relation
  both ways (`test_fixtures/`, a module of the engine's own SNAP-unit
  example, which the engine passes 3 of 3), an import with a missing
  module, the export and its refusals, the round trip's last run.

The table (written by `results.py`):

| Group | Twin | Modules | Encoded | Approx. | Residue | Expectations pass | fail | error | Pending | Engine on the test file |
|---|---|---|---|---|---|---|---|---|---|---|
| ctc | `us_statutes_26_24` | 2 | 70 | 0 | 0 | 28 | 0 | 0 | 0 | 4 of 4 |
| ctc | `us_statutes_26_24_d` | 11 | 226 | 2 | 0 | 32 | 0 | 0 | 0 | 4 of 4 |
| ctc | `us_statutes_26_24_h` | 1 | 24 | 0 | 0 | 20 | 0 | 0 | 0 | 4 of 4 |
| eitc | `us_statutes_26_32` | 10 | 202 | 2 | 0 | 28 | 0 | 0 | 0 | 5 of 5 |
| eitc | `us_statutes_26_32_c_2` | 2 | 25 | 0 | 0 | 4 | 0 | 0 | 0 | 4 of 4 |
| medicaid | `us_policies_medicaid_magi_household_income_pipeline` | 8 | 264 | 1 | 0 | 315 | 0 | 0 | 9 | 42 of 43 |
| snap | `us_policies_usda_snap_fy_2024_cola_deductions` | 2 | 20 | 0 | 0 | 18 | 0 | 0 | 0 | 6 of 6 |
| snap | `us_policies_usda_snap_fy_2024_cola_income_eligibility_standards` | 1 | 32 | 0 | 0 | 45 | 0 | 0 | 0 | 5 of 5 |
| snap | `us_policies_usda_snap_fy_2024_cola_maximum_allotments` | 1 | 17 | 0 | 0 | 4 | 0 | 0 | 0 | 4 of 4 |
| snap | `us_policies_usda_snap_fy_2026_cola_deductions` | 2 | 20 | 0 | 0 | 18 | 0 | 0 | 0 | 6 of 6 |
| snap | `us_policies_usda_snap_fy_2026_cola_income_eligibility_standards` | 1 | 10 | 0 | 0 | 9 | 0 | 0 | 0 | 3 of 3 |
| snap | `us_policies_usda_snap_fy_2026_cola_maximum_allotments` | 1 | 17 | 0 | 0 | 11 | 0 | 0 | 0 | 3 of 3 |
| snap | `us_statutes_7_2012_j` | 1 | 3 | 0 | 0 | 2 | 0 | 0 | 0 | 2 of 2 |
| snap | `us_statutes_7_2012_m_4` | 1 | 5 | 0 | 0 | 4 | 0 | 0 | 0 | 4 of 4 |
| snap | `us_statutes_7_2014_a` | 1 | 10 | 0 | 0 | 12 | 0 | 0 | 0 | 4 of 4 |
| snap | `us_statutes_7_2014_c` | 4 | 23 | 0 | 0 | 4 | 0 | 0 | 13 | 1 of 4 |
| snap | `us_statutes_7_2014_d` | 1 | 10 | 0 | 0 | 8 | 0 | 0 | 0 | 6 of 6 |
| snap | `us_statutes_7_2014_e_2` | 2 | 5 | 0 | 0 | 4 | 0 | 0 | 0 | 2 of 2 |
| snap | `us_statutes_7_2014_e_2_b` | 1 | 1 | 0 | 0 | 1 | 0 | 0 | 0 | 1 of 1 |
| snap | `us_statutes_7_2014_e_6_a` | 3 | 13 | 0 | 0 | 4 | 0 | 0 | 0 | 2 of 2 |
| snap | `us_statutes_7_2014_g` | 1 | 19 | 0 | 0 | 12 | 0 | 0 | 0 | 4 of 4 |
| snap | `us_statutes_7_2015_b_1` | 1 | 27 | 0 | 0 | 22 | 0 | 0 | 0 | 6 of 6 |
| snap | `us_statutes_7_2015_d_2` | 8 | 76 | 0 | 0 | 9 | 0 | 0 | 0 | 3 of 3 |
| snap | `us_statutes_7_2015_d_2_a` | 1 | 8 | 0 | 0 | 8 | 0 | 0 | 0 | 4 of 4 |
| snap | `us_statutes_7_2015_d_2_b` | 1 | 6 | 0 | 0 | 4 | 0 | 0 | 0 | 4 of 4 |
| snap | `us_statutes_7_2015_d_2_c` | 2 | 43 | 0 | 0 | 8 | 0 | 0 | 0 | 4 of 4 |
| snap | `us_statutes_7_2015_d_2_d` | 1 | 3 | 0 | 0 | 3 | 0 | 0 | 0 | 3 of 3 |
| snap | `us_statutes_7_2015_d_2_e` | 1 | 6 | 0 | 0 | 4 | 0 | 0 | 0 | 4 of 4 |
| snap | `us_statutes_7_2015_d_2_f` | 1 | 8 | 0 | 0 | 4 | 0 | 0 | 0 | 4 of 4 |
| snap | `us_statutes_7_2015_e` | 1 | 38 | 0 | 0 | 20 | 0 | 0 | 0 | 4 of 4 |
| snap | `us_statutes_7_2015_f` | 1 | 16 | 0 | 0 | 35 | 0 | 0 | 0 | 14 of 14 |
| snap | `us_statutes_7_2017_a` | 5 | 39 | 0 | 0 | 17 | 0 | 0 | 0 | 4 of 4 |
| ssi | `us_statutes_42_1382_a_1` | 4 | 41 | 1 | 0 | 5 | 0 | 0 | 0 | 4 of 4 |
| ssi | `us_statutes_42_1382_a_2` | 4 | 40 | 1 | 0 | 5 | 0 | 0 | 0 | 4 of 4 |
| ssi | `us_statutes_42_1382_a_3` | 1 | 4 | 0 | 0 | 6 | 0 | 0 | 0 | 3 of 3 |
| ssi | `us_statutes_42_1382_b` | 2 | 24 | 2 | 0 | 6 | 0 | 0 | 0 | 3 of 3 |
| ssi | `us_statutes_42_1382_e_1` | 3 | 70 | 2 | 0 | 20 | 0 | 0 | 0 | 12 of 12 |
| ssi | `us_statutes_42_1382a_b_2` | 1 | 15 | 0 | 0 | 5 | 0 | 0 | 0 | 5 of 5 |
| ssi | `us_statutes_42_1382a_b_4` | 1 | 16 | 0 | 0 | 20 | 0 | 0 | 0 | 5 of 5 |
| ssi | `us_statutes_42_1382b_a` | 1 | 16 | 0 | 0 | 4 | 0 | 0 | 0 | 4 of 4 |
| **all** | 40 twins | 97 | 1512 | 11 | 0 | **788** | 0 | 0 | 22 | 210 of 214 |

"Engine on the test file" is the run of `rulespec_oracle.py` on the twin's
own module; a twin's expected answers are the test file's, and the cases
the engine does not reproduce are pending in the twin.

## What is not translated

- Compositions (`module.kind: composition`), which the engine compiles with
  another command. CalFresh's modified categorical eligibility, one of the 2
  corpus files with a `derived_relation`, imports one and is not translated.
- `days_between`, `date_add_*` and the `*_over_periods` reductions: residue
  blocks with the rule's YAML (none in the published twins).
- A `derived_relation` whose filter tests membership of a relation
  (`relation_member`), or reads a value of the current entity of another
  kind: residue.
- `rounding:` on a money output: no rounding, approximated in the ledger
  (6 rules of the whole corpus, none in the twins).
- `source_relation`: kept as provenance, not executed.

## Known issues

- The exporter writes one module, `us:policies/logical-english/<kb name>`,
  with the imports inlined and every key qualified with that id, so a
  twin's original `.test.yaml` does not run against it; `roundtrip.pl`
  runs the test cases the exporter regenerates from the scenarios.
- A same-kind `source_relation` `sets` record with a `value` (which the
  engine lowers into a parameter binding) is ignored like every
  `source_relation`; none occurs in the modules in scope.
- `period_end` reads `the calculation period ends on`, which the scenarios
  do not state (no module in scope reads it).

- The comment at the top of `rulespec_twin.pl` says that a rule with one
  version open at its end carries no guard; `version_spans/2` also requires
  that version to start before 1 January 2000.

## Licence

The translator is not a product of the Axiom Foundation, and nothing here
implies that the Axiom Foundation endorses it or the twins.

- **The programs.** `rulespec-us` is the Axiom Foundation's
  (<https://github.com/TheAxiomFoundation/rulespec-us>). Its `NOTICE` puts
  the encodings, their test cases, the parameter values and the provenance
  metadata under the Creative Commons Attribution 4.0 International licence
  (CC BY 4.0, <https://creativecommons.org/licenses/by/4.0/legalcode>), its
  incidental tooling under the Apache License 2.0, and claims no licence
  over the law itself. The attribution it suggests is: "Axiom Foundation
  RuleSpec corpus (CC BY 4.0), https://github.com/TheAxiomFoundation".
- **What of them is in LE2.** The modules of the twins and their test
  files, unchanged, under each group's `sources/` in
  `examples/migration/rulespec/` (a `NOTICE.txt` beside them); the twins,
  which are translations of those modules (changed copies), with the
  attribution in each program's opening comment and in its ledger; and
  `runs/*.json` here, which hold the names and expected values of the test
  cases and the formulas as the engine lowers them (`runs/NOTICE.txt`).
  That material stays under CC BY 4.0; the Apache License 2.0 of this
  repository covers the translator and what the translator adds.
- **The engine and the harness.** `axiom-rules-engine` and `axiom-encode`
  are the Axiom Foundation's, MIT licence. Neither is copied here:
  `fetch_oracle.sh` downloads the engine, and `rulespec_oracle.py` is
  written anew after the way `axiom-encode` builds its requests.
- **Who may use the translator.** It is open source. On the hosted service
  it is available to every signed-in visitor (the `converters` capability
  of `le_entitlements.pl`).

## History

- **5 October 2026.** The gate (step 1), the twins of SNAP, the Child Tax
  Credit, the EITC and SSI (step 2: 39 twins), File ▸ Open and the way
  back (step 3). The corpus at `f468c8d`, the engine at `e9757b4`.
- **7 October 2026.** The published twins rebuilt (the date in their
  ledgers).
- **1 December 2026.** Derived relations (`derived_relation`), "a source
  relation filtered with a judgment formula" (the engine's
  `docs/rulespec.md`), both ways: a rule concluding a two-place sentence
  (the source relation, and the related record not *excluded from* the
  relation; the filter written once and negated, so that a record that
  passes it in two ways counts once; `member_relation` and `entity` aliases
  the same relation and its current entity). The Medicaid household
  pipeline (42 CFR 435.603) became the fortieth twin, 315 of 315, and
  written back 43 of 43 test cases on the engine. The same work fixed two
  things a rebuild of the 39 twins would have met: a relation whose
  sentence names its second argument first (`*a person* is a dependent of
  *a tax unit*`, declared [TaxUnit, Person]) is known before the rules are
  written, and a Boolean compared with `==` is read as yes or no; and
  `rs_yaml_read/2` reads the YAML that `library(yaml)` does not.
- **December 2026.** `module_migration/3` takes `source`, `translator` and
  `licence` options, for the OpenFisca, PolicyEngine and Catala doors that
  share it; each query is declared once.
- **9 December 2026** (MigrationsRenewalPlan, wave A). The twins are built
  with LE2's `functions(auto)`: every template "… is *a value*" is a
  function, and a rule writes the value where it uses it (`2008-10-01 <= the
  calculation date`). A citation inside the module's own provision is that
  provision at a locator (`"26 USC 32" at "(a)(1)"`, `module_provision/2`),
  with the US Code's or the eCFR's address (`statute_address/2`); the
  proof's `excerpt` is the rule's quotation (`confer`); the exporter joins
  document and locator again. A decision table of a hand-written program is
  exported as an indexed parameter (`table_rules/2`). The 40 twins rebuilt:
  18,307 lines became 16,126; the lines that only name a value, 37% of the
  body lines, 19%; every test passes; each query declared once; the way
  back, 39 exported and reproduced by the engine, 2 refused, as before.


### 11–12 December 2026: dated tables, lookups, one start (MigrationsRenewalPlan R1, R4, R5)

- **R1.** A parameter by a key with dated versions is a first-match decision
  table with an `in force` column, and one rule that looks it up on the
  calculation date; the 316 facts with a `9999-12-31` end are gone. The
  export reads such a table back as the versions (`rulespec_export.pl`,
  `table_rule/7`, `dated_lookups/2`).
- **R4.** A `match` without a default whose every arm is `k => t[k]`, for
  exactly the keys of `t`, is the look-up `t[x]` (`lookup_match/4`): the
  EITC's phase-in and phase-out rates are one line each.
- **R5.** When every dated rule of a twin has one open version and they all
  start on one day (from 2000 on), the guards go and one constraint refuses
  an earlier case (`common_start/1`, `start_constraint/1`); the export
  reads the constraint as the start of every version that has none. Date
  guards in the twins: 104 lines are left, in modules with several starts.
- The 40 twins rebuilt: every test passes. The way back on the engine:
  **41 of 41** modules pass all their test cases (39, and 2 refused,
  before: `us_statutes_26_24_d` and `us_statutes_26_32`, whose EITC module
  concluded the phase-out start only under date guards).
- Tests: `dated_versions_are_a_table_and_come_back`,
  `a_match_lookup_and_one_start`.
