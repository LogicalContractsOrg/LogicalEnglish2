# RUML ↔ Logical English

*Copyright Miguel Calejo · Apache License 2.0 · published "as is": the tests pass on the versions named below, and there is no promise to follow later versions of the other system. The translators' overview is [`../README.md`](../README.md).*

The translator for **RUML**, the Rulemapping Logic Format, version 1.0.0
(15 November 2026, published by Law as Code Institut GmbH, Berlin;
Rulemapping Group GmbH holds the rights to the specification). A RUML file is
a tree of yes-or-no questions about one case, in JSON, with the data each
question reads (data points), JSONata expressions, and the texts of the law.

The user guide, with the mapping and a worked example, is
[`docs/user/integrations/ruml.md`](../../docs/user/integrations/ruml.md).

## What it reads and writes

- **Reads** `.ruml`, `.ruml-ext` (merged after the hash check), `.rumlc`
  containers and zip files of these, and writes each rulemap as a Logical
  English program, its **twin**, with a ledger and the original under
  `sources/` (File ▸ Open, `ruml_import.pl`; the published twins,
  `ruml_build.pl`).
- **Writes** a Logical English program back as a rulemap (File ▸ Export ▸
  RUML, `ruml_export.pl`).
- **Evaluates** a rulemap on a case, as a RUML evaluator: a rulemap and the
  values of a case in, RUML's own `.ruml-result` out, in either mode (LE2's
  operation `evaluateForeign`, `ruml_result.pl`).

It uses the shared migration machinery of LE2 (`le_writer.pl`,
`le_migration.pl`, `le_import.pl`; `docs/dev/migration.md`).

## What it needs

- SWI-Prolog, as for the rest of LE2.
- Node.js and the packages of `package.json`: `jsonata` 2.2.0 (the
  reference evaluator, which answers the generated cases), `ajv` and
  `ajv-formats` (the schema check), `js-yaml` (the conformance tests). Without
  Node.js, File ▸ Open still writes the twin, with no scenarios.
- For the gates and the build only: `fetch_sources.sh`, which downloads the
  RUML repository, its two parser libraries and the unofficial
  `ruml-tooling` at pinned commits into `.cache/` (gitignored). The schemas
  are read from there.
- For the second opinion only: `pnpm` (through `npx`), to build
  `ruml-tooling`.
- On a server with accounts (lpsPlus beside the checkout, the hosted
  service), the importer and the evaluator are registered only for a
  signed-in session (`le_importers.pl`, `adapter/2`, capability
  `converters`). An anonymous `evaluateForeign` then gets "No evaluator ruml
  on this server."; start the server with `LPS_PLUS_DIR=none` to try it
  without accounts.

## Files

| File | What it does |
|---|---|
| `fetch_sources.sh`, `corpus.pl` | the format's repository, its two libraries and the unofficial tooling at pinned commits, into `.cache/`; the two collections (`spec`, `tests`) and where their twins go |
| `package.json` | the Node half: `jsonata` 2.2.0, `ajv`, `js-yaml` |
| `ruml_reader.pl` | `.ruml`, `.ruml-ext` (merged after the hash check), `.rumlc`; the checks of chapter 8 that change meaning or that no schema states |
| `schema_check.mjs` | the published JSON Schemas, on files (`ruml`, `ruml-result`, `ruml-ext`) |
| `jsonata_parser.pl` | JSONata → a syntax tree; the names an expression reads |
| `ruml_names.pl` | labels → template words |
| `ruml_twin.pl` | a rulemap → the migration term (twin, ledger, tests) |
| `ruml_tests.pl`, `ruml_paths.pl` | RUML's conformance tests, read; paths of a tree |
| `ruml_cases.pl` | generated cases, the reference evaluator's answers (cached in `runs/oracle/`), the second opinion's input |
| `ruml_oracle.mjs`, `oracle_check.mjs` | the reference evaluator ("the oracle"), and its check on RUML's 103 evaluation tests |
| `second_opinion.mjs` | the oracle against `ruml-tooling`'s evaluator on every generated case |
| `ruml_build.pl`, `build.pl` | builds the twins with their ledgers, originals and texts |
| `ruml_import.pl` | File ▸ Open, and the evaluator behind LE2's `evaluateForeign` |
| `ruml_result.pl` | Logical English as a RUML evaluator: a `.ruml-result` |
| `ruml_export.pl` | the way back (File ▸ Export, with its check) |
| `ruml_roundtrip.pl` | the way back checked |
| `gate.pl` | the validation gate and the evaluation gate |
| `test_ruml.pl` | plunit: JSONata, labels, the checks, the three results, both modes, a reason, export and refusal, File ▸ Open |
| `runs/` | the reports of the last runs of the gates, the build and the round trip |

## How to run

From the LE2 checkout:

```sh
migration/ruml/fetch_sources.sh
(cd migration/ruml/.cache/ruml-tooling && npx -y pnpm@9 install --filter @ruml/core... --ignore-scripts && node packages/core/esbuild.mjs)   # the second opinion only
swipl -q -g "use_module('migration/ruml/gate'), gate:validation_gate" -t halt
node migration/ruml/oracle_check.mjs
swipl -q migration/ruml/build.pl                  # both collections (or: -- tests | spec [filter])
swipl -q -g "use_module('migration/le2_paths'), use_module('migration/ruml/gate'), gate:evaluation_gate" -t halt
swipl -q -g "use_module('migration/le2_paths'), use_module('migration/ruml/ruml_build'), ruml_cases:second_opinion([tests, spec])" -t halt
swipl -q migration/ruml/ruml_roundtrip.pl         # (or: -- twins)
swipl -q -g run_tests -t halt migration/ruml/test_ruml.pl
```

`build.pl` rewrites `runs/build-<collection>.txt`: a build with a filter
leaves a report of the filtered rulemaps only.

## How it reads a rulemap

The mapping, construct by construct, is in the user guide and in the header
of `ruml_twin.pl`. In short: every node is a sentence about a case
(`Antragsteller volljährig holds for *a case*`), its words the node's label;
AND is one rule, OR and XOR a rule per child; NOT_AND, NOT_OR and NOT_XOR
the negation of a second sentence (`the conditions of … are met`, `one of
the conditions of … is met`); DELEGATED the translation of its JSONata; a
leaf with `ruml:query` a rule whose conditions are its expression; a leaf
with no deciding capability a person's answer, a fact of the case (`the
answer to <label> for case 1 is true`), undefined until given;
`ruml:ai-query` a judged sentence; data points sentences that scenarios
state; a set a relation between the case and its members.

RUML's three results are Logical English's answers:

| RUML | The twin |
|---|---|
| true | the sentence is proved, and its negation is not |
| false | the sentence is not proved |
| undefined | the sentence and its negation are both proved, each only with unknowns |

The twin reproduces RUML's `complete` mode exactly: a leaf whose expression
has no result (a missing value under a comparison, a `$lookup` of an
unlisted key) has a second rule with the assumable sentence `... would hold
for *a case*`; a DELEGATED or recursive node asks that its children be
`decided`, a sentence defined from the data alone. `ruml_twin.pl` also has
two other modes, for experiments: `plain` (no `decided`: a DELEGATED node
answers from its children as logic does) and `closed` (no missing-value
rules either: a missing value is false). The `optimized` mode is the
evaluator's (`ruml_result.pl`): a walk with RUML's stopping rules.

Generated cases (`ruml_cases.pl`): for a number compared with N, the values
N-1, N and N+1; for a text, the texts it is compared with and one more; for a
truth value, both; for a date, the day before, the day and the day after;
each data point missing in turn; a set that can repeat with zero, one and two
members; at most 40 cases. The oracle answers them in the `complete` mode.

## The way back

`ruml_export.pl` (File ▸ Export ▸ RUML) writes the program's first query
about one thing as the root; one rule an AND, several an OR; a negation a
NOT_AND (a NOT_OR over a twin's `one of the conditions of` sentence); the
conditions on values one `ruml:query` expression; a computed value a
computed data point; the twin's own forms read back as what they were. The
Logical English travels **as comments**, with no name space of its own: each
node's `description` holds its rules, and `metadata.comment` the whole
program. File ▸ Open of such a file keeps that program beside the twin, as
`sources/<name>.original.le`. The scenarios are `ruml:context` entries of the
category `example`, with the values they state (at most 12). Refused, each on
its line: relations between things, a sentence about two things, rules that
use themselves, aggregates other than a twin's count, integrity constraints,
LPS. `ruml:actions` of an original is not written back.

## How it is checked

The gates, the build and the round trip were last run on 24 November 2026;
their reports are in `runs/`. The twins were run again by LE2's example suite
on 7 December 2026 (SWI-Prolog 10.1.12): 3,508 of 3,508 expectations in the
80 twins.

| Check | Result |
|---|---|
| The reader: RUML's 90 validation tests, each file accepted or rejected as expected, by the published schema with the reader's own checks | **90 of 90** (`runs/validation-gate.txt`) |
| The twins: every public rulemap translates; RUML's evaluation tests (the `complete` mode) and the generated cases pass as scenarios | **80 of 83** rulemaps built; the 3 others require another vendor's capability and are refused, as the specification demands (CAP-01). **3,508 of 3,508** expectations pass: the tests' fixtures 1,442, the specification's examples 2,066 (`runs/build-*.txt`). Of these, 384 are what RUML's own 48 `complete`-mode tests assert; the other 3,124 are the oracle's answers to generated cases, and are not the publisher's. 12 more are pending, in the twin of `accept-delegated-nondeterministic-expression.ruml`, where they wait for the residue block of a `$random()` combiner. Ledgers: 288 elements encoded, 158 approximated, 10 residue |
| The oracle on RUML's evaluation tests | **103 of 103** (`runs/oracle-check.txt`) |
| The second opinion: `TechPrototyper/ruml-tooling` (MIT, which its author calls experimental; not the publisher's) on the generated cases with data points | agrees on **527 of 562** evaluations; every difference at the root comes from the first open question below (`runs/second-opinion.txt`). The cases that answer leaves came later and were not put to it: it takes leaf statuses by path |
| Texts, File ▸ Open | the specification's law examples open with their texts: plain text, and a law in RUML Text as Akoma Ntoso XML and as text; anchors as rule provenance; `.ruml`, `.rumlc`, `.ruml-ext`, zip; a Playwright test |
| The evaluator: RUML's 103 evaluation tests through Logical English, every result valid | **103 of 103** (55 `optimized`, 48 `complete`; all of them test the operators of §3.6 on seven fixtures); **103 of 103** result files valid against `ruml-result.schema.json` (`runs/evaluation-gate.txt`) |
| The way back: every twin exports and comes back with the same results | **80 of 80** twins export, all valid; on the originals' generated cases (473, with data and with answers to leaves), **1,575 of 1,575** node results are the same as the original's, but for one node whose expression draws a random number (`runs/roundtrip.txt`) |

### The way back on programs that did not come from RUML

How many of LE2's own programs, and of the twins of the other translators,
can be written as RUML (`runs/roundtrip.txt`, the run of 24 November 2026).
Every exported file is valid against the published schema. RUML speaks about
one case with yes-or-no questions; a program about relations between things,
or one with no sentence about one thing, is refused with its reason, one per
line of the program.

| Programs | Exported | Refused | The commonest reasons |
|---|---|---|---|
| LE2's own (`examples/regulatory`, `examples/moreExamples`, core suite) | 113 of 288 | 175 | a sentence about two things (70); no sentence about one thing to be the root (60); a condition RUML's expressions cannot say (37) |
| DMN twins | 18 of 114 | 96 | no sentence about one thing (45); a sentence about two things (38) |
| RuleSpec twins | 26 of 39 | 13 | |
| L4 twins | 36 of 80 | 44 | |
| LegalRuleML twins | 10 of 24 | 14 | |
| s(CASP) twins | 5 of 17 | 12 | |
| Miniscript twins | 6 of 24 | 18 | |
| Blawx twins | 3 of 15 | 12 | |
| Catala twins | 1 of 12 | 11 | |
| OIPA twins | 0 of 12 | 12 | |

An exported program is a way from that system into RUML, through Logical
English: a DMN model, an L4 rule or a RuleSpec statute that fits RUML's form
becomes a rulemap.

## What is not translated

- `ruml:actions`: listed in the ledger as residue (a reaction, not a rule).
  A companion in Logical English for LPS was considered and has not been
  built.
- JSONata beyond comparisons, `=`, `!=`, `in`, `and`, `or`, `$not`,
  `$boolean`, `$exists`, `$lookup` of a literal object, `? :`, arithmetic,
  `$abs`, `$floor`, `$ceil`, `$sqrt`, `$round`, `$power`, and `$count`,
  `$sum`, `$min`, `$max`, `$average` over `$children` or a set: the node is a
  residue block and undefined.
- `decisionMode` `agreement` and `majority`; the draft operator `undefined`.
- File ▸ Open applies the reader's checks and not the JSON Schemas; a
  container's signatures and the hashes of its manifest are not verified,
  and an encrypted container is refused.
- The reasons in a result file are in English.

### Open points of the specification, as this translator reads it

These are questions that the work met in version 1.0.0. They have not been
sent to the publisher yet (its repository takes them as issues), so the
publisher has not answered them, and this reading may be the wrong one.

1. **A missing value under `=`.** JSONata gives `false` for `dp_x = true`
   when `dp_x` has no value; §4.8 says the result is the node's status, so
   the node is false. The second evaluator says undefined (missing data,
   §5.0). No conformance test covers it. This translator follows the text of
   §4.8; every root-level difference with the second evaluator is this.
2. **Node identifiers.** Seven examples of the specification use the file's
   own `metadata.id` as a node's `id` (NODE-08 forbids it):
   `credit-check`, `root-declaration`, `income-check-with-text-and-actions`,
   `income-query`, `funding-application`, `hardship-case`, `inline-mode`.
3. **Examples that cannot be evaluated as printed**: a modular node with two
   results "because different data points were available", and a recursion
   whose rounds see different data, while the format has one set of data per
   evaluation.
4. **The runner contract** describes tests that set leaf statuses and compare
   whole result files; the published tests give data points and check single
   statuses.

## Licences and the name

- **An independent work.** RUML is a trademark of Rulemapping Group GmbH (an
  application for registration as an EU trade mark has been filed, as the
  specification says). Neither Rulemapping Group GmbH nor Law as Code
  Institut GmbH made this translator or examined it.
- **No claim of conformance.** The specification defines conformance without
  levels (chapter 1.4): a parser or an evaluator conforms or it does not.
  This translator passes the published tests named above, and does not claim
  to conform (see "What is not translated").
- **The licence of what is fetched.** `Law-as-Code-Institute/ruml`, release
  1.0.0 (commit `d2ac818`): Copyright 2026 Rulemapping Group GmbH; the
  specification text (`spec/`) under CC BY-SA 4.0; the examples inside the
  specification (`spec/**/*.examples/`), the schemas and the tests under
  Apache-2.0 (its `LICENSE.md` and `REUSE.toml`). Nothing of it is in this
  folder: `fetch_sources.sh` downloads it into `.cache/`.
- **What is copied, and where.** The 80 rulemaps that have twins (52
  examples of the specification, 28 fixtures of the tests; all Apache-2.0)
  are copied unchanged into `examples/migration/ruml/<collection>/<twin>/sources/`,
  with the notice in `examples/migration/ruml/NOTICE.txt` and in the first
  lines of each twin. No text of the specification is copied.

## Traps

- `findall/3` copies its results: the case variable of a rule must be kept
  shared (`ruml_twin:shared_findall/4`). The twins answered for "a second
  case" until it was.
- A `yall` lambda that reads a variable of its clause without `{X}/` gets a
  copy: helper predicates, or `{X}/[...]>>`.
- The oracle's cache is keyed by the file's content and the request; keyed
  by the path alone, the round trip read stale answers.
- A value of one or two capital letters (`BY`) in a rule is a variable in LE:
  the twin writes constants in quotation marks.
- `pnpm install` run inside `.cache/ruml-tooling` puts its store at the root
  of the repository unless told otherwise: delete the `.pnpm-store` folder
  that it leaves there.
- A comment that contains `/*` (a glob such as `examples/*.le`) ends a
  Prolog block comment early.

## History

Built in November 2026, in steps, each with a gate: the reader (step 1),
the twins (2), generated cases with the oracle and the second opinion (3),
texts and File ▸ Open (4), the evaluator (5) and the way back (6). The
results above are those of 24 November 2026. Two steps were left: a
companion in Logical English for LPS that would carry `ruml:actions`
(delayed by decision), and the translation of real rulemaps from the
publisher, which waits for them. The open points above have not been sent to
the publisher yet. On 7 December 2026 the example suite reproduced every
expectation again; the documentation was rewritten on 8 December 2026.
- **10 December 2026** (MigrationsRenewalPlan, review 3 U3). Every node
  without a text reference cites the rulemap at the node (`rule node_2
  with provenance the_rulemap at node 2:`), so View Original Text and the
  explanations reach its JSON; before, 13 rules of about 470 were labelled.
  Both collections as before (1,442 and 2,066 tests pass); the way back 80
  of 80 twins the same.

### 13 December 2026: rulemaps with German labels as Logisches Deutsch (review 3, U2)

- `ruml_twin.pl`: `rulemap_language/2` counts German and English words in the
  node labels and the data point names (a rulemap tags only its texts with a
  language); option `language(de|en|auto)`. The twin's own sentences come
  from one table, `frame_en/2` and `frame_de/2` (`gilt für *einen Fall*`,
  `würde für *einen Fall* gelten`, `ist für *einen Fall* entschieden`, `die
  Antwort auf … für *einen Fall* ist *ein Wahrheitswert*`, `… *eines Falls* ist
  *eine Zahl*`, ...); the case is `Fall 1`; the header says `language(de)`.
  47 of the 80 twins are German now; every expectation as before (2,066 and
  1,442), the evaluation gate 103 of 103, the way back 80 of 80 (1,575 of
  1,575 node results).
- `ruml_names.pl`: in a German twin, a label word that German LE reads as
  grammar is joined to the next word (`nach_§`, `im_Land`, `liegt_vor`):
  comparisons (`nach`, `vor`, `mindestens`, ...), the negation, contractions,
  keywords and the frames' verbs; a first word that begins a keyword is
  written in small letters (`mindestens zwei Merkmale erfüllt`).
  `set_label_language/1` tells the module which rules apply (the way back
  sets it too).
- `ruml_export.pl`: `german_frame/2` reads the German frames as the English
  ones, whatever articles the loaded program gives the places.
- LE core, for every German program the writer writes (`le_writer.pl`,
  `i18n/writer_words.csv` rows `slot_articles` and `finite_verbs`): a
  variable takes the article and noun of its template's place (`für einen
  Fall`, then `für den Fall`, `des Falls`), a name in a genitive place
  `von` (`Alter des Antragstellers von Fall 1 ist 18`), and a condition its
  finite verb at the end, never after an article or a preposition. The
  reader (`le_grammar.pl`, `parse_literal/7`): a comparison of names read
  from a built-in form (`… liegt vor …`) gives way to a declared template
  read with its verb moved back.


### 13 December 2026: a text's saved copy, the oracle as the source of generated cases (review 3, bugs 1 and 2)

- `text_document/3` declares both the text the reader saved
  (`the text of estg 32a is at "sources/text_estg_32a.txt"`) and the address,
  and writes `is published at` only for a web address: an Akoma Ntoso
  reference such as `/akn/de/act/2024-01-01/estg#sec_32a` opens nothing.
- A generated case cites the oracle that answered it, not the rulemap, which
  does not state it: `as stated in "the oracle, an evaluator written from the
  RUML specification, on generated cases" at generated_1` (German: `das
  Orakel, ein nach der RUML-Spezifikation geschriebener Auswerter, für erzeugte
  Fälle`), as the DMN twins cite Camunda.
