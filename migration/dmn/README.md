# DMN and FEEL → Logical English, and back

*Kind: developer document · Audience: developers of the DMN translator, the exporter and the adapter · Status: current (checked 2026-12-08)*

*Copyright Miguel Calejo · Apache License 2.0 · published "as is": the tests pass on the versions named below, and there is no promise to follow later versions of the other system. The translators' overview is [`../README.md`](../README.md).*

The user guide is [`docs/user/integrations/dmn.md`](../../docs/user/integrations/dmn.md):
it has a complete example, the mapping in DMN's own terms, and the results.
This README is for someone who wants to run, check or change the code.

## What it reads and writes

- **Reads** a DMN model, versions 1.1 to 1.6 (the OMG's Decision Model and
  Notation, with FEEL as its expression language): a `.dmn` file, or an
  `.xml` file whose root is `definitions` in a DMN namespace (the Dutch STTR
  files of the Omgevingswet), alone or zipped with the models it imports. A
  model holds input data, decisions (decision tables, literal expressions,
  boxed contexts, invocations), business knowledge models (BKMs: functions),
  decision services, and imports of other models. A TCK test file beside the
  model (`<model>-test-01.xml`) gives the scenarios.
- **Writes** one Logical English program per model, its twin: the inputs and
  decisions are functions (language.md §2.4), the decision tables LE
  decision tables (§17.3) with their hit policy, FEEL's built-in functions
  templates of the shared libraries (`lib/text`, `lib/rounding`,
  `lib/temporal`, `lib/maths`, and `lib/feel`, written for this translator),
  and the model's tests scenarios. Beside the twin: the ledger, the model
  in `sources/`, and (from the build) the adapter's mapping file
  `<twin>.adapter_map.json`.
- **The way back** (`dmn_export.pl`) writes a Logical English program as one
  DMN 1.6 model, with its scenarios as a TCK test file in a trailing comment.
- **The adapter** (`dmn_adapter.pl`, on LE2's adapter kit `le_adapter.pl`)
  answers the REST APIs of Kogito, KIE Server, Camunda 7 and Camunda 8 from
  the twins.

It uses the shared migration machinery of LE2 (`le_writer.pl`,
`le_migration.pl`; `docs/dev/migration.md`).

## What it needs

- To translate (File ▸ Open, `build.pl` on a downloaded corpus): SWI-Prolog
  and this checkout, nothing else. An upload is translated without an
  engine, so a model without a TCK test file gets no scenarios.
- To fetch the corpora: `fetch_sources.sh` (git, unzip).
- For the oracles and the checks: Java 21 and Maven, to build
  `oracle/` (Apache KIE Drools DMN 10.2.0, the version the DMN TCK publishes
  results for) and `oracle-camunda/` (Camunda 7.23.0's DMN engine with the
  Scala FEEL engine).

## The files

| File | What it does |
|---|---|
| `fetch_sources.sh`, `corpus.pl` | the four collections at pinned commits into `.cache/` (gitignored); the bruidsschat's July 2023 STTR files unpacked into `.cache/sttr`; the client examples' two models (`client_file/3`) into `.cache/clients`; where each collection's twins go |
| `clients/` | the cases of the client examples' models (`<model>.cases.json`): the requests of the examples' own documentation, and a few more |
| `oracle/` | the oracle: Apache KIE Drools DMN 10.2.0 as one jar (`oracle/build.sh`, Java 21 and Maven): `eval` (cases in, results out, JSON), `drg` (Drools' reading of a model), `tck` (the kit's cases, run as the kit's Drools runner runs them: 3,389 of the 3,391 cases of Drools' published result pass, where the published run has 3,388; `oracle/src/.../Tck.java` is a port of a part of that runner, Apache-2.0). `oracle/README.md` |
| `oracle-camunda/` | the second oracle: Camunda 7.23's DMN engine (camunda-engine-dmn with the Scala FEEL engine) as one jar, for Camunda Modeler's DMN 1.1 dialect (unqualified type names, process variables as inputs), which Drools does not run; reports each decision's result list and matched rules |
| `dmn_reader.pl` | DMN XML (1.1 to 1.6, STTR's extensions) → one model term |
| `feel_parser.pl` | FEEL → a syntax tree: expressions and unary tests, names with spaces resolved against the names in scope |
| `dmn_names.pl` | DMN names → template words (camelCase, STTR's escapes, numbers, articles, LE's reserved words and the copula) |
| `dmn_tests.pl` | the TCK's test files, and BDT's Bruno requests, as cases |
| `dmn_cases.pl` | generated cases for a model with no tests of its own (every bruidsschat and RONL model, a BDT model without Bruno requests): a case per table row, half of them with the questions the row does not read left unanswered; a name a column reads that the model does not declare (Camunda's process variables) is an input too |
| `dmn_oracle.pl` | the oracle on a model's cases (cached by a hash in `runs/oracle/`, gitignored) |
| `dmn_twin.pl` | a model and the models it imports → the migration term |
| `dmn_build.pl`, `build.pl` | builds the twins, with their ledgers and originals; `diagnose_model/3` builds one with an expectation for every decision |
| `dmn_import.pl` | File ▸ Open (LE2's `le_import.pl` registry, `../le_importers.pl`) |
| `dmn_adapter_map.pl` | the adapter's mapping beside each twin, `<twin>.adapter_map.json` (`docs/user/integrations/adapters.md`): an attribute per input and decision of the model (value, structure, list, records), aliases (a table's output name), and the DMN facts the engines' replies name (namespace, decision ids, hit policies, rule ids) |
| `dmn_adapter.pl` | the DMN adapter: Kogito (`/kogito/...`), KIE Server (`/kie-server/services/rest/server/...`), Camunda 7 (`/engine-rest/...`), Camunda 8 (`/v2/decision-definitions/evaluation`), an OAuth sign-in, `/dmn-adapter`; access by `../adapter_access.pl` |
| `dmn_adapter_check.pl` | the adapter on every collection's own tests |
| `dmn_export.pl` | the way back: a Logical English program as a DMN 1.6 model and its scenarios as a TCK test file (File ▸ Export; registered in `../le_importers.pl` with its export check) |
| `dmn_roundtrip.pl` | the way back checked: export, then the TCK's runner on Drools |
| `gate.pl` | the gate: the parse of every FEEL text, the DRG against Drools' |
| `test_dmn.pl` | plunit: the parser, the names, three small models (hit policies, FEEL's three values, STTR's idiom), File ▸ Open, a TCK model, the last gate runs |
| `runs/` | the logs of the last runs, quoted below |

## How to run

From the root of the LE2 checkout:

```sh
migration/dmn/fetch_sources.sh                 # the corpus
migration/dmn/oracle/build.sh                  # the oracle (Java 21, Maven)
swipl -q -g "use_module('migration/dmn/gate'), gate:parse_gate_all, gate:drg_gate_all" -t halt
swipl -q migration/dmn/build.pl                # every collection
swipl -q migration/dmn/build.pl -- tck 0004    # the models of a collection whose file name has 0004
swipl -q -g run_tests -t halt migration/dmn/test_dmn.pl
migration/dmn/oracle-camunda/build.sh          # the second oracle (Camunda 7.23)
swipl -q migration/dmn/build.pl -- clients     # the client examples' twins
swipl -q migration/dmn/dmn_adapter_check.pl    # the adapter on every collection's tests
swipl -q migration/dmn/dmn_roundtrip.pl        # the way back on Drools (or: -- tck | file.le ...)
```

`dmn_roundtrip.pl` rewrites `runs/roundtrip.txt` even when it is given only
some programs; restore the file after a partial run. To translate one model
without writing into the examples, call the importer directly:

```sh
swipl -q -g "use_module('migration/le2_paths'), use_module('migration/dmn/dmn_import'), \
  import_dmn('model.dmn', '/tmp/out', R), print(R), nl, halt"
```

## The mapping

The guide's table, [How DMN maps to Logical English](../../docs/user/integrations/dmn.md#how-dmn-maps-to-logical-english),
is the reference. The detail the guide leaves out:

| DMN | The twin says |
|---|---|
| an input, a decision of one value | a function of no place: `the risk category is *a text*.` A value used in a formula is an operand: `N = the monthly salary * 12` |
| a structure (an item definition with components) | a function per component: `the rate of the approval is *a text*.` A structure passed to a service is the union of its parts in every model that reads it |
| a list of values, a list of structures | a relation, one fact per element, and `the … are listed` (FEEL distinguishes an empty list from null); the places of a structure are named after its components (`the bereken isolatie opties include *a delta r* with *an extra dikte mm* with …`) |
| a decision table with simple cells | an LE decision table with its hit policy: UNIQUE `with unique match`, FIRST `with first match`, ANY `with first match` (approximated: DMN also reports rows that disagree), PRIORITY and OUTPUT ORDER rows reordered by the order of the output's allowed values (a stable sort, `order_rows/4`), PRIORITY then `with first match`, COLLECT, RULE ORDER and OUTPUT ORDER `with all matches`; SUM, COUNT, MIN and MAX an aggregate over the matches |
| a table column with `-` or `not(…)` cells | read through `the … or null` (the value, or the word null), so a row with `-` matches where the input is null, as in DMN. A column that also compares numbers is read plainly (approximated: where its input is null the table has no answer) |
| any other table | a rule per row; FIRST, PRIORITY and ANY as an `otherwise` cascade; COLLECT with an aggregation over the rows' relation |
| a literal expression | a rule per alternative of its value; a boolean decision `… is true if …` and `… is false if …`, with no answer where FEEL gives null (FEEL's three values) |
| `x = null`, `x != null` | `it is not the case that the x is a value`, `the x is a value` |
| a context | its entries, each in scope for the next; evaluated on the program's own inputs, each entry is a function of the twin (`the checks as list of the is_eligible is …`), and a result that is the last entry is that entry's logic; a context without a result is a structure |
| a BKM | a function with places; a BKM of an imported model, or one with lists or structures for parameters, is inlined where it is invoked |
| a decision service (of the model, or of an imported one) | invoked on the program's own inputs with one output: a function of the twin, `the <service> result is *a value*`, written once however often it is invoked; otherwise inlined where it is invoked, its output decision computed in its own model, its inputs bound to what the caller passes |
| `for`, `some`, `every`, a filter `L[…]`, `L[1]` | over a relation: its elements; over a list written in place: its items |
| FEEL's built-in functions | LE's arithmetic (`floor`, `ceiling`, `abs`, `sqrt`), `lib/rounding` (`decimal`, `floor`/`ceiling` with a scale, `round half up`), `lib/text`, `lib/temporal` (dates, `years and months duration`), `lib/feel` (the rest); a null or a wrong argument gives null |
| dates, `@"2020-01-01"`, years-and-months durations | LE dates; a duration is a number of months, `.years` and `.months` its parts |
| STTR's questions (`vraagTekst`) | a view, `the facts are asked one at a time.`, with `the question for … is "…".` per question |
| a decision's description, a rule's annotations, STTR's `conclusieToelichting` | a comment on the rule (a native table: before the table, row by row) |
| each rule | labelled, and citing the model and its decision (`rule X with provenance the model at decision Y, rule 3:`) |
| a table not kept as a table (`row_rules/7`) | U, C, R and O: a rule per row, so overlapping U rows give two answers instead of an error |
| hit policy U, two rows matching (native table) | LE2's tables raise `le_table_error(unique_violation(Table, Rows))`; DMN gives an error and null |
| C+ (SUM) with no row matching | 0 (LE's sum of nothing); Drools 10.2.0 gives null. C# gives 0 in both (probe model, 8 December 2026) |
| a model of Camunda Modeler (`exporter` attribute) | an input entry that is a boolean expression is the test itself, as Camunda's engine reads it (`camunda_reading/1`); Drools 10.2.0 compares the input with the expression's value, also in a DMN 1.3 model (probe, 8 December 2026). The twin of a non-Camunda model writes such an entry as a comparison of the input with `true`/`false`, which reproduces Drools but reads oddly |

The DMN translator declares no `concludes` for its residue blocks, so
`le_migration.pl` marks no expectation pending: an expectation that depends
on a residue block fails, and the compliance level 3 figure counts it so.

### The way back

A value no rule concludes is an `inputData` (typed by its noun); a value
rules conclude is a decision whose rules, in order, are one FEEL literal
`if <conditions> then <value> else ... else null` (each value a condition
reads is guarded `x != null`, since a Logical English condition on a missing
value fails); a sentence is a boolean input (false unless stated) or a
boolean decision (`if (c1) or (c2) then true else false`); a list is a list
input or a decision of `for ... return` and `flatten`; an LE decision table
is a DMN decision table, as the decision when its one rule only reads the
table, otherwise as a business knowledge model (`<table>_table`) that the
rules invoke (several outputs: a context, `.column`); a template with places
that rules conclude is a BKM; `otherwise` and disjunctions that give the
value are split into the rules of the cascade; aggregates are `count`,
`sum`, `min`, `max`; the templates of lib/temporal, rounding, maths, text
and feel that FEEL has are its functions. With the program's text in the
options (as the editor sends it), each decision's `description` gives the
LE line it comes from.

A program about one kind of thing (`the household income of *an applicant*
...`) is lowered to one case: the subject's place leaves the templates
(`the household income of the applicant`) and each subject of a scenario is
a test case of its own. Names with a FEEL word (`or`, `for`, `null`, ...) are
written with underscores. Refused, with the reason: relations between
things, abduction (`assumable`), a scenario's own table, a value both stated
and concluded, anything FEEL has no form for here. Every input of a test
case is given (null where the scenario says nothing: DMN refuses a missing
input), and a list's expected elements are in the order the program gives
them in the scenario (a COLLECT table's order).

## How it is checked

The twins' scenarios hold the expected results: the TCK's own test cases,
BDT's Bruno requests, or, for a model with no tests, the oracle's answers to
generated cases. The builds that fixed those results ran on 26 and 27
October 2026 (`runs/build-*.txt`); the LE example suite of 7 December 2026
(`testSuiteCoreStatus.txt`) passed every published twin. The counts are of
expected answers: a structured result counts once per component.

| Collection | Models | Twins in | Expected results from | Result |
|---|---|---|---|---|
| DMN TCK, compliance level 2 (`dmn-tck/tck`, Apache-2.0) | 28 | LE2 `examples/migration/dmn/tck/` | the kit's 116 test cases (126 result nodes) | 138 of 138 expected answers |
| RONL examples (`sgort/linked-data-explorer`, EUPL-1.2) | 16 distinct (32 files) | LE2 `examples/migration/dmn/ronl/` | generated cases; the 13 models of Camunda Modeler answered by Camunda 7.23's own engine (every input given, null where the case leaves it), the 3 others by Drools | 399 of 399, in 16 models |
| Benefit Decision Toolkit (Code for Philly, MIT) | 37 | LE2 `examples/migration/dmn/bdt/` | its Bruno requests | 195 of 195, in 25 models |
| The client examples' models: Kogito's Traffic Violation, Camunda's Dinner Decisions (Apache-2.0) | 2 | LE2 `examples/migration/dmn/clients/` | `clients/*.cases.json` (13 cases), answered by Drools and by Camunda 7.23's own engine | 33 of 33 |
| The Omgevingswet's bruidsschat, STTR (KOOP) | 196 | not published: the private place's `examples/migration/dmn/sttr/` (`../le2_paths.pl`, `private_root/1`; terms of reuse not confirmed) | generated, answered by Drools | 6,364 of 6,364, in 196 models |
| DMN TCK, compliance level 3 (FEEL) | 128 | not published: the private place's `examples/migration/dmn/tck3/` (a measurement, not examples) | the kit's test cases | 1,745 of 3,559 (49%) |

Twelve BDT models have no tests: libraries of types and functions, and
checks whose only input is a structure (`situation`), for which the
generator makes no values. Their twins are built and loaded; their logic is
tested where a tested model uses it.

**The way back** (`dmn_roundtrip.pl`, `runs/roundtrip.txt`; each exported
model's TCK test file run with the TCK's runner on Drools 10.2.0). Rerun on
8 December 2026 with the same result as on 27 October:

| Programs | Exported | Test cases |
|---|---|---|
| The public twins (TCK 28, RONL 16, BDT 37, clients 2) and LE2 `examples/regulatory/dmn_export/childcare_support.le` | 84 of 84 (12 without a scenario that expects a decision's answer) | 422 of 424 pass. The 2 others are cases of RONL's home-battery subsidy whose application date is the text "anders", not a date; the twin and Camunda answer 0, the exported model on Drools null; not yet examined |
| Other hand-written LE programs (LE2 `examples/regulatory/*.le` and `examples/moreExamples/**`, 99), 27 October; the log of this run is not kept | 20; 79 refused, each with its reason | 38 of 38 pass |

**The adapter** (`dmn_adapter_check.pl`, `runs/adapter-check.txt`, 27
October 2026): every expected result of the collections' own tests, sent
through the adapter as a caller sends it and compared as JSON, one per
result node (a structure counts once, which is why these counts are lower
than the twins'): 126 of the TCK's 126 results, 195 of BDT's 195, 179 of
RONL's 183 and 26 of the clients' 26. The four RONL results that differ (Heusdenpas Eindresultaat) are
a rule of Camunda's that matches and gives only nulls: Camunda answers a
structure of nulls, the twin has no value and the adapter answers null.
Kogito's README request, KIE Server's Java client (`kie-server-client`),
Camunda's `@camunda8/sdk` (Node, no sign-in and OAuth) and Camunda 7's REST
calls ran unchanged but for the address (a demonstration that is not in this
repository; its comparison gets 26 of 26 answers equal to Drools' and
Camunda's on the original models).

**The gate**: every FEEL text of the four collections parses (50,930 of
50,930, `runs/gate.txt`), and the decision requirements graph the reader
builds equals Drools' own reading, counted in models that Drools compiles:
all 28 of TCK level 2, all 196 of the bruidsschat, all 38 of BDT, all 4 of
RONL, and 121 of the 125 of TCK level 3 (the four others differ in imports
and local references), `runs/drg-gate.txt`.

## What is not translated

- **Times, date-and-times, days-and-time durations.** LE has no type for
  them; the TCK's level 3 uses them in about 700 cases, the three real
  collections not at all.
- **Ranges and functions as values, `instance of`, regular expressions
  (`matches`, `replace`, `split`), the context functions (`get value`,
  `context put`, `context merge`).** Residue blocks, with the FEEL text.
- **Java BKMs** (BDT's `invoke decision service`).
- **Includes instead of inlining.** An imported model's BKMs and services
  are inlined, so a library model's logic is written in each twin that uses
  it (a point raised by a DMN modeller's review). The copied rules are
  between a `BEGIN of inlined logic` and an `END of inlined logic` comment,
  which name what they copy (the service or BKM, its model and file) and
  suggest moving it to a separate, included file. A service function is one
  block; a decision whose conditions copy imported logic is one block, with
  the service functions it reads before it.
- **The adapter** does not offer KIE Server's XML formats, Camunda's
  processes, deployments and history, a decision table's matched rules
  (Camunda 8 gets an empty `matchedRules`), or Kogito's tracing and
  explainability services.

## The collections: whose they are, and their licences

Nothing of another project is in this folder but one port (below). The
models are downloaded into `.cache/` (`fetch_sources.sh`), which git
ignores. The build copies each published model, unchanged, into
`sources/` beside its twin in `examples/migration/dmn/`, and the README of
each collection there gives the licence.

| Collection | Whose | Licence | What the twins' folder holds for it |
|---|---|---|---|
| DMN TCK (`dmn-tck/tck`) | the DMN TCK contributors | Apache-2.0 (`LICENSE-ASL-2.0.txt`; no `NOTICE` file) | the notice in `tck/README.md`; the licence text is LE2's own `LICENSE` |
| RONL examples (`sgort/linked-data-explorer`) | RONL, Regels Overheid Nederland (the author that the repository's `package.json` names; the repository has no copyright notice) | EUPL-1.2 (`LICENSE`) | `ronl/LICENSE` (the text, copied from the repository) and the notice in `ronl/README.md`. The EUPL-1.2 is a copyleft licence and the Apache License is not among its compatible licences, so the twins of these models are under the EUPL-1.2 too |
| Benefit Decision Toolkit (`CodeForPhilly/benefit-decision-toolkit`) | Code for Philly | MIT (`LICENSE.md`) | `bdt/BDT_LICENSE` (the copyright notice and the text, copied from the repository) |
| Kogito's and Camunda's examples | the Apache Software Foundation's Apache KIE (incubating); Camunda Services GmbH | Apache-2.0 | the notices in `clients/README.md` |
| The bruidsschat (`koop/PR04/bruidsschat-teruglevering`) | the Dutch government (KOOP) | none stated | nothing: not published |

`oracle/src/main/java/org/lpsplus/dmnoracle/Tck.java` reads a TCK test
file as `DroolsTCKTest` of the kit's Drools runner does
(`runners/dmn-tck-runner-drools`, Apache License 2.0): its value parsing is
a port of that class's `parseType`, and its comparison follows
`CompareValuesUtil`. The two oracles call Apache KIE Drools and Camunda 7
as libraries that Maven downloads; none of their code is copied here. No
schema file of the OMG is in this repository.

DMN is a trademark of the Object Management Group. The projects named here
did not take part in this work and do not endorse it.

## History

The translator was planned as Phase 4 of the migration roadmap and built in
the lpsPlus repository; it moved here, open source, on 24 November 2026.

- **26 October 2026.** Steps 0 to 3: the reader, the FEEL parser, the gate,
  the twins of the four collections and of the bruidsschat, the TCK level 3
  measurement. The same evening, the way back (`dmn_export.pl`) and the
  adapter (`dmn_adapter.pl`, on LE2's adapter kit). A column that reads the
  name of another table's *output* rather than of a decision is that
  decision's value, not a free input: a generated case that gave it a value
  made Drools use the value and the twin compute the decision (RONL's SZW
  Bijstand, found and fixed).
- **27 October 2026.** Camunda 7.23's engine became the oracle of Camunda
  Modeler files, and their boolean-expression input entries are read as
  Camunda reads them (RONL's home-battery subsidy). Two tables may output
  the same name: a table whose entry for the name is the name itself only
  passes on a value computed elsewhere, and a reader of the name finds it in
  the other (RONL's SVB Leeftijds Informatie beside SVB Bereken Leeftijden).
  The adapter check and the way back were rerun (the figures above).
- **24 November 2026.** Moved to LE2 `migration/dmn/`.
- **8 December 2026.** The way back rerun: unchanged.

Traps met on the way, for whoever changes the code:

- `findall/3` copies variables. The variables of the rule that a table's
  outputs bind, and the alternatives of a split `otherwise`, must be built
  without it (`out_fields/5`, `and_product/3`). An environment (a BKM's
  parameters, a context's entries, a loop's element) is therefore made of
  ground references (`'$ref'(Key)`), bound back to variables after the
  compilation: a variable in the environment would be copied apart from the
  goal that binds it (`groundify/4`, `bind_refs/4`).
- `b_setval/2` copies its value too: a list of the rule's variables cannot
  travel through it.
- Dict access (`C.status`) inside `aggregate_all/3`, which is autoloaded,
  is evaluated before the goal runs: use `get_dict/3`.
- yall lambdas over outer variables behave differently once LE2's modules
  are loaded (goal expansion turns the lambda into a predicate and the outer
  variable into a fresh one): the code has no lambda that uses an outer
  variable.
- A Logical English expectation of several answers is a set, sorted; a DMN
  list is ordered. The exported test lists them in the order the program
  gives them (`in_program_order/4`, `queryScenario/6`).
- A DMN name holding `is` (`isAffordable`) breaks every sentence the name is
  in: LE reads the first `is` as the copula. The word is joined to the next.
- Camunda refuses a case that leaves an input out: the generated cases give
  every input, null where unstated.
- Camunda's SDK reads the access token as a JSON Web Token; the adapter's
  OAuth route wraps the signed token in one (`adapter_sign_in_jwt/3`).
- Drools answers STTR's COLLECT decisions with `[]` only with its type check
  off (`--no-typecheck`), as Kogito runs.
- **10 December 2026** (wave B). The public collections rebuilt: BDT 195
  of 195, RONL 399 of 399, TCK 138 of 138, clients 33 of 33. Each table
  cites the model at its decision. The rebuild found three defects of the
  writer and the grammar, fixed in LE2's core: a function phrase in a
  one-line negation (its goals were placed outside the negation), a
  calculation in a conclusion (written as a term), and `today` as an
  operand (a function without inputs whose phrase is not a definite name
  stays a template).


### 12 December 2026: a table whose input needs a conversion (MigrationsRenewalPlan, review 2, D2)

A decision table column whose every cell is `-` or compares a conversion of
the column's input with constants of that conversion
(`date("2024-07-01") <= date(dagVanAanvraag) and date(dagVanAanvraag) <=
date("2024-12-31")`) is an LE table: the conversion is the column's input
(`the date written as the dag van aanvraag`), each cell its comparisons
(`>= 2024-07-01 and <= 2024-12-31`), and the place of the table's template a
date (`converted_column/5` in `dmn_twin.pl`). Such a table was a rule per row,
with a second rule per row for a missing input. RONL's Bijstandsnormtermijn:
five rows instead of ten rules; 42 of 42 as before, and the way back on
Drools 14 of 14 as before. Test `converted_input_is_a_table`.
