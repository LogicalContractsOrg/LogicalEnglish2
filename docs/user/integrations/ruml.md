# RUML and Logical English

*Kind: migration guide · Audience: authors of RUML rulemaps and developers of RUML parsers and evaluators · Status: current (checked 2026-12-08)*

This guide is for readers who know RUML 1.0.0, the Rulemapping Logic Format
published by Law as Code Institut GmbH, Berlin, with its rulemaps, operators,
capabilities and result format, and who want to read, run or check a rulemap
in Logical English (LE). The RUML translator reads a rulemap (`.ruml`, with
its `.ruml-ext` additions, or a `.rumlc` container) and writes an LE program,
the rulemap's *twin*, in which each node is a sentence about one case, each
operator is a set of rules, and each data point is a fact that a scenario
states. The other direction also exists: an exporter writes an LE program as
a rulemap, and LE can act as a RUML evaluator that writes a `.ruml-result`
file in either evaluation mode. `ruml:actions`, the JSONata functions for
texts and dates, and the `decisionMode` values `agreement` and `majority` are
not translated (see [What is not translated](#what-is-not-translated)). The
words *twin*, *ledger*, *residue block* and *pending answer* are defined in
[the ideas you will meet](index.md#the-ideas-you-will-meet).

## Contents

- [At a glance](#at-a-glance)
- [A small example](#a-small-example)
- [Try it](#try-it)
- [How RUML maps to Logical English](#how-ruml-maps-to-logical-english)
- [Differences in meaning](#differences-in-meaning)
- [What is not translated](#what-is-not-translated)
- [Back to RUML](#back-to-ruml)
- [Logical English as a RUML evaluator](#logical-english-as-a-ruml-evaluator)
- [How the translation was checked](#how-the-translation-was-checked)
- [The published twins](#the-published-twins)
- [See also](#see-also)

## At a glance

| | |
|---|---|
| Reads | a RUML 1.0 rulemap: `.ruml`, `.ruml-ext` (merged after its hash check), `.rumlc`, or a zip file of these |
| Writes | one LE program per rulemap, with the rulemap unchanged in `sources/`, its texts as documents, and a ledger of what each node, data point and capability became |
| Back to RUML | **File ▸ Export to Another System… ▸ RUML**: one `.ruml` file, valid against the published JSON Schema |
| Evaluator | the operation `evaluateForeign` of the LE server: a rulemap and a case in, a `.ruml-result` out, in the `complete` or the `optimized` mode |
| Needs | Node.js on the server, for the expected answers of the generated cases (without it a twin opens with no scenarios) |
| Checked against | RUML's 90 validation tests and 103 evaluation tests (release 1.0.0); on generated cases, a reference evaluator written for this translator from the specification, which evaluates expressions with the `jsonata` library 2.2.0 |
| Result | all 3,508 expected answers of the 80 published twins reproduced; 12 more pending in one twin. Details in [How the translation was checked](#how-the-translation-was-checked) |
| Twins | `examples/migration/ruml/`: `spec/` (52 examples of the specification), `tests/` (28 fixtures of the conformance tests) |
| Licence of the twins | Apache-2.0, as the originals (Copyright 2026 Rulemapping Group GmbH) |

## A small example

The example `age-check.ruml` of chapter 5.1 of the specification has one data
point, `dp_age`, and one node, a leaf with a `ruml:query` capability and a
`ruml:actions` capability. This is the whole file:

<!-- from: examples/migration/ruml/spec/5_1_age_check/sources/age-check.ruml -->
```json
{
  "$format": "RUML",
  "$specVersion": "1.0",
  "capabilities": [
    {
      "id": "ruml:datapoints",
      "payload": {
        "data": {
          "dp_age": {
            "name": "Alter des Antragstellers",
            "type": "integer",
            "binding": {
              "type": "input"
            }
          }
        }
      }
    },
    {
      "id": "ruml:query"
    },
    {
      "id": "ruml:actions"
    }
  ],
  "metadata": {
    "id": "a8990415-0348-4966-b31b-68a20d28ee45",
    "version": "1.0.0",
    "status": "inForce",
    "validFrom": "2024-01-01T00:00:00Z",
    "created": "2024-01-10T09:00:00Z",
    "modified": "2024-01-10T09:00:00Z"
  },
  "rulemap": {
    "nodes": {
      "1": {
        "id": "b7326b7d-d8a2-40fa-810b-9b4a9f9f4968",
        "label": "Antragsteller volljährig",
        "capabilities": [
          {
            "id": "ruml:query",
            "payload": {
              "expression": "dp_age >= 18"
            }
          },
          {
            "id": "ruml:actions",
            "payload": {
              "onTrue": {
                "operation": "sendNotification",
                "ref": "notify_approval"
              }
            }
          }
        ]
      }
    }
  }
}
```

A rulemap carries no test cases, so the translator generates them from what
the expressions compare: here an age of 18, no age at all, 17 and 19. A
reference evaluator gives the expected status of each node in each case. The
twin, without its header comment (the rulemap's metadata and a disclaimer):

<!-- from: examples/migration/ruml/spec/5_1_age_check/5_1_age_check.le lines 17-65 -->
```le
the target language is: prolog.

the templates are:
    the Alter des Antragstellers of *a case* is *a number*; scenario element.
    Antragsteller volljährig holds for *a case*.
    Antragsteller volljährig would hold for *a case*; unknown.

the knowledge base r5_1_age_check includes:

the text of the_rulemap is at "sources/age-check.ruml".

Antragsteller volljährig holds for a case if
    the Alter des Antragstellers of the case is a number N
    and N >= 18.

% Where the expression has no result (a value it needs is missing), RUML's answer is undefined: the leaf holds only on the assumption below.
Antragsteller volljährig holds for a case if
    it is not the case that the Alter des Antragstellers of the case is a number
    and Antragsteller volljährig would hold for the case.

scenario generated_1 is, as stated in "age-check.ruml" at generated_1:
    % every data point its first value
    the Alter des Antragstellers of case 1 is 18.
    node_1 expects answers ["Antragsteller volljährig holds for case 1"] and any unknowns.
    not_node_1 expects answers [].

scenario generated_2 is, as stated in "age-check.ruml" at generated_2:
    % dp_age has no value
    node_1 expects answers ["Antragsteller volljährig holds for case 1"] and any unknowns.
    not_node_1 expects answers ["it is not the case that Antragsteller volljährig holds for case 1"] and any unknowns.

scenario generated_3 is, as stated in "age-check.ruml" at generated_3:
    % dp_age is 17
    the Alter des Antragstellers of case 1 is 17.
    node_1 expects answers [].
    not_node_1 expects answers ["it is not the case that Antragsteller volljährig holds for case 1"].

scenario generated_4 is, as stated in "age-check.ruml" at generated_4:
    % dp_age is 19
    the Alter des Antragstellers of case 1 is 19.
    node_1 expects answers ["Antragsteller volljährig holds for case 1"] and any unknowns.
    not_node_1 expects answers [].

query node_1 is:
    Antragsteller volljährig holds for case 1.

query not_node_1 is:
    it is not the case that Antragsteller volljährig holds for case 1.
```

What the translator made of each part:

1. The data point became a *template*, an LE sentence pattern with typed
   places, named after the data point's `name` and marked `; scenario
   element`: only a scenario states its sentences. The type `integer` became
   `*a number*`.
2. The leaf became a sentence about a case, whose words are the node's
   label. Its first rule is the expression `dp_age >= 18`. Its second rule
   covers the case in which JSONata gives no result because `dp_age` has no
   value: the leaf then holds only on an assumption, the *unknown* `would
   hold`, which is how the twin says `undefined` (see [`true`, `false` and
   `undefined`](#true-false-and-undefined)).
3. Each node has two queries, `node_1` for the node's sentence and
   `not_node_1` for its negation. Each generated case is a *scenario*: the
   facts of one case and the answers the reference evaluator expects. An
   expected answer `and any unknowns` accepts an answer that rests on an
   unknown.
4. `ruml:actions` has no counterpart: the ledger lists the capability as
   residue, and the rest of the twin is unaffected. The metadata became the
   comment at the top of the twin, and `the text of the_rulemap` points at
   the original, which **File ▸ Show the Original…** opens.

Run the query `node_1` on the scenario `generated_2`, in which the age is
missing, and the answer is *Antragsteller volljährig holds for case 1* with
one unknown, *Antragsteller volljährig would hold for case 1*. Its
explanation, in outline (the editor shows the same steps as a tree):

```
Antragsteller volljährig holds for case 1
    it is not the case that the Alter des Antragstellers of case 1 is a number
    Antragsteller volljährig would hold for case 1          (unknown)
```

The query `not_node_1` on the same scenario also has an answer resting on the
same unknown, so the node is `undefined`, as the reference evaluator expects.
On `generated_1` the answer to `node_1` has no unknown, and its explanation
cites the case:

```
Antragsteller volljährig holds for case 1
    the Alter des Antragstellers of case 1 is 18, as stated in "age-check.ruml" at generated_1
    18 is greater than or equal to 18
```

## Try it

To open the example, follow
[this link](https://le2.logicalcontracts.com/editor/index.html?example=migration/ruml/spec/5_1_age_check/5_1_age_check)
and go to step 4. Opening a published twin runs no translator, so it needs no
sign-in. To open a rulemap of your own, you need the translator: on the
hosted service the translators are available to every signed-in visitor (see
[the sign-in](index.md#the-ideas-you-will-meet)).

1. Select **File ▸ Open…** (or **File ▸ Import from Another System…**).
2. Choose the `.ruml` file, the `.rumlc` container, or a zip file with the
   rulemap and its `.ruml-ext` files.
3. Read the note that opens with the twin, for example "age-check.ruml: 2
   ledger elements encoded, 1 approximated, 1 residue; 0 writer errors;
   generated cases, answered by an evaluator written from the RUML
   specification: 8 pass, 0 fail, 0 errors."
4. In the **Scenario** and **Query** pickers above the program, choose a
   scenario and a query (see [the editor guide](../guide/editor.md)), and
   click **Query**.
5. Click an answer to open its explanation.
6. Select **File ▸ Show the Ledger…** to see what each node, data point and
   capability became, and **File ▸ Show the Original…** to see the rulemap
   and its texts.

To check the example on your own installation, run from the root of the LE2
checkout:

```sh
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/ruml/spec/5_1_age_check/5_1_age_check.le', R), print_test_result(R), halt."
```

It reports 8 passes, one for each query in each of the four scenarios.

## How RUML maps to Logical English

The table follows the chapters of the specification. Every node is a
sentence with one place, the case: `<label> holds for *a case*`. The case of
every scenario is `case 1`.

| RUML | Logical English | Note |
|---|---|---|
| node (3.5) | a template `<label> holds for *a case*`, and a query for the node and one for its negation | the root's queries are `node_1` and `not_node_1` |
| `AND` (3.6.1) | one rule whose conditions are the children's sentences | |
| `OR`, `XOR` (3.6.2, 3.6.3) | one rule per child | `XOR` evaluates as `OR` in the `complete` mode (3.6.3); neither the specification nor the twin checks that only one child is true |
| `NOT_AND` | a second sentence, `the conditions of <label> are met for *a case*`, with the rule of `AND`, and the rule `<label> holds for a case if it is not the case that the conditions of <label> are met for the case` | see [the negated operators](#the-negated-operators) |
| `NOT_OR`, `NOT_XOR` | the same, with the second sentence `one of the conditions of <label> is met for *a case*` and the rules of `OR` | |
| `DELEGATED` with `ruml:expression` (3.6.4, 4.14) | rules whose conditions are the expression; `$count($children[status = "true"])` counts the sentences `child *a number* of <label> counts for *a case*` | see [DELEGATED](#delegated) |
| operator `undefined` (3.6.5), a draft | not translated: a residue block | |
| data point (4.7), of type `number`, `integer`, `currency`, `percentage` or `count` | `the <name> of *a case* is *a number*; scenario element` | `boolean` is `*a truth value*`, `date` `*a date*`, `datetime` `*a date and time*`, `duration` `*a duration*`, any other type `*a text*`; `unit`, `format` and `validation` are kept as a note in the ledger, not enforced |
| data point read by no expression | no template | the ledger marks it *approximated* |
| set of data points (4.7) | a relation between the case and each member, `*a case* has <name> *a <set>*`, and a sentence for each field of the member | |
| computed data point (`binding.type: computed`) | a rule that calculates the value | |
| `ruml:query` (4.8) | a rule whose conditions are the JSONata expression | and a second rule for no result: see [`true`, `false` and `undefined`](#true-false-and-undefined) |
| leaf with no `decision` capability | a person's answer, a fact of the case: `the answer to <label> for case 1 is true` (or `false`) | `undefined` until a scenario states the answer |
| `ruml:ai-query` (4.9) | a *judged* sentence, `<label> is judged to hold for *a case*`, which a person decides | LE asks no AI model; until a scenario states the judgment, the answer rests on it as an unknown |
| several `decision` capabilities, `decisionMode: fallback` (4.3) | one rule per capability, each applying where the earlier ones give no result | `agreement` and `majority`: see [What is not translated](#what-is-not-translated) |
| `ruml:actions` (4.10) | none | the ledger lists it as residue |
| `ruml:context` (4.11) | none | the ledger lists each context material, *approximated*: listed, not reasoned with |
| `ruml:text-reference` (4.12) | a document of the twin under `sources/`, as plain text, and a law in Akoma Ntoso also as XML | the text that a node *represents* becomes the provenance of the node's rule |
| `ruml:protocol` (4.13) | none in the twin | the evaluator writes the protocol into the result |
| `ruml:tree-reference` (4.15) | none | kept in the ledger |
| `ruml:tree-include` (4.16) | a leaf that is `undefined` | the included rulemap is not available, as 4.16 provides |
| metadata (3.3) | a comment at the top of the twin; the file itself under `sources/` | |

### Labels

A label keeps its words, in its own language and case. Signs that a template
cannot hold are dropped (brackets, quotation marks, punctuation); `>`, `<`,
`=` and `%` become words (`more than`, …). A word in capitals is written in
lower case (`EUR` becomes `eur`), because LE reads a word in capitals as a
variable. The articles *a* and *an* are dropped, and a word that LE reserves
(`if`, `unless`, `otherwise`, `expects`) or the word *is* is joined to the
next word with an underscore. When two nodes have the same label, the second
sentence ends with `node <key>`.

### `true`, `false` and `undefined`

LE has no third truth value. The twin represents RUML's three statuses with
two queries, one for the node's sentence and one for its negation, and with
*unknowns*: sentences of a template marked `; unknown` that an answer may
assume, and that it then lists
([language reference §2.1.4](../reference/language.md#214--assumable)).

| RUML status | The twin |
|---|---|
| `true` | the node's sentence is proved with no unknown; its negation is not |
| `false` | the node's sentence is not proved; its negation is |
| `undefined` | the sentence and its negation are both proved, each only with unknowns |

The unknowns of an `undefined` answer name the leaves that lack a value. A
leaf whose expression can give no result has a second rule for that
situation, as in the example above; an operator then carries `undefined` up
the tree as chapter 3.6 prescribes for the `complete` mode.

### The negated operators

Each negated operator gets a second sentence that collects its children, and
the node is its negation. The fixture
`evaluation-not-or-three-queried-children.ruml` of the conformance tests has
a root with the operator `NOT_OR` over three leaves:

```jsonc
"1": {
  "id": "70db8692-a4bf-4192-9459-c3c1c42cd815",
  "operator": "NOT_OR",
  "label": "root",
  "children": ["2", "3", "4"]
}
```

<!-- from: examples/migration/ruml/tests/3_6_evaluation_not_or_three_queried_children/3_6_evaluation_not_or_three_queried_children.le lines 36-46 -->
```le
one of the conditions of root is met for a case if
    One holds for the case.

one of the conditions of root is met for a case if
    Two holds for the case.

one of the conditions of root is met for a case if
    Three holds for the case.

root holds for a case if
    it is not the case that one of the conditions of root is met for the case.
```

### DELEGATED

A combiner's expression becomes the conditions of the node's rule. Chapter
3.6.4 requires a combiner to give `undefined`, without running, as soon as a
child is `undefined`; the twin does so with a third sentence, `<label> is
decided for *a case*`, which holds where every child has a status from the
data alone. In the specification's example `haertefall.ruml` (4.14), the node
*Härtefall liegt vor* has the operator `DELEGATED` and the expression
`$count($children[status = "true"]) >= 2` over three leaves:

<!-- from: examples/migration/ruml/spec/4_14_haertefall/4_14_haertefall.le lines 47-70 -->
```le
child 1 of Härtefall liegt vor counts for a case if
    Pflegegrad mindestens 3 holds for the case.

child 2 of Härtefall liegt vor counts for a case if
    Eigenanteil über 800 eur holds for the case.

child 3 of Härtefall liegt vor counts for a case if
    Alleinlebend holds for the case.

% Mindestens zwei der drei Härtefallmerkmale müssen vorliegen
Härtefall liegt vor holds for a case if
    Härtefall liegt vor is decided for the case
    and a number M is the count of each N such that
        child a number N of Härtefall liegt vor counts for the case
    and M >= 2.

Härtefall liegt vor holds for a case if
    it is not the case that Härtefall liegt vor is decided for the case
    and Härtefall liegt vor would hold for the case.

Härtefall liegt vor is decided for a case if
    Pflegegrad mindestens 3 is decided for the case
    and Eigenanteil über 800 eur is decided for the case
    and Alleinlebend is decided for the case.
```

The combiner's `description` became the comment before the rule. The leaf
*Alleinlebend*, whose expression is `dp_alleinlebend = true`, is decided in
every case, because that comparison is never without a result (see
[Differences in meaning](#differences-in-meaning)).

## Differences in meaning

- **A missing value under `=`, `!=`, `in`, `and`, `or`.** JSONata gives no
  result for `<`, `<=`, `>` and `>=` when an operand is missing, but `false`
  for `=` and `!=`, and `in`, `and` and `or` also give a result. Chapter 4.8
  makes the expression's result the node's status, so the twin reads
  `dp_wohnsitz = true` with no `dp_wohnsitz` as `false`, not `undefined`.
  Chapter 5.0 lists missing data as a typical cause of `undefined`, and
  another evaluator reads such a node as `undefined`; no conformance test
  decides the question.
- **Evaluation mode.** The twin gives the statuses of the `complete` mode.
  The `optimized` mode, in which `AND` and `XOR` stop at the first child that
  decides them and mark the rest `ignored`, is available only from the
  evaluator (see [Logical English as a RUML evaluator](#logical-english-as-a-ruml-evaluator)).
  The two modes can give different statuses: an `AND` whose first child is
  `undefined` is `undefined` in the `optimized` mode even when a later child
  is `false`.
- **Recursive nodes** (6.4). Every round of a recursion in RUML 1.0 sees the
  same data, so the twin answers as an evaluator does at its depth limit: an
  exit that holds decides the node, and otherwise the node is `undefined`.
  The ledger marks such a node *approximated*.
- **Values of the wrong type.** JSONata gives no result for the text
  `"60000"` compared with the number `50000`, so RUML's status is
  `undefined`. A twin's data point has one type, so a scenario cannot state
  such a value, and this situation is not tested.
- **Data point constraints.** `validation` bounds, `unit` and `format` are
  recorded in the ledger and not checked.

<a id="what-is-not-supported-yet"></a>

## What is not translated

The translator leaves the following, and the ledger gives the reason for
each:

- `ruml:actions`: listed in the ledger as residue; actions are reactions,
  not rules, and nothing in the twin replaces them.
- A JSONata construct other than comparisons, `=`, `!=`, `in`, `and`, `or`,
  `$not`, `$boolean`, `$exists`, `$lookup` of a literal object, the
  conditional `? :`, arithmetic, `$abs`, `$floor`, `$ceil`, `$sqrt`,
  `$round`, `$power`, and `$count`, `$sum`, `$min`, `$max` and `$average`
  over `$children` or a set. The functions for texts and dates (`$substring`,
  `$toMillis` and others), `$now` and `$random` are among those left.
- `decisionMode` `agreement` and `majority` over several `decision`
  capabilities.
- The operator `undefined` of a draft, and a decision capability or a
  combiner that RUML does not define.

A node that uses one of these is kept as a residue block, and the twin's
rule for the node makes it `undefined`, which is what an evaluator answers
for what it cannot evaluate. An expected answer that depends on the node
stays in its scenario as a pending answer. Translate the block by hand, or
with the Contract Assistant; the rest of the twin stays as it is.

The reader also has limits. **File ▸ Open…** applies the reader's own checks
of chapter 8 and not the JSON Schemas, so it can open a file that only a
schema rejects. It does not verify the signature of a `.rumlc` container
(the note says so) or the hashes of its manifest, and it refuses an
encrypted container. A rulemap that requires a capability of another
organisation (`com.example/...`) is refused, as rule `CAP-01` requires of a
tool that does not implement it; three examples of the specification are
refused for that reason.

<a id="the-way-back-from-logical-english-to-ruml"></a>

## Back to RUML

**File ▸ Export to Another System… ▸ RUML** writes the program of the front
tab (the program in the editor's active tab) as one rulemap. The root is the
first query of the program whose goal is one sentence about one thing; the
case is that thing.

| Logical English | RUML |
|---|---|
| a sentence that rules conclude | a node: one rule is an `AND` of its conditions, several rules an `OR` with one child per rule |
| `it is not the case that` before a sentence | a `NOT_AND` over that sentence's node (over its children, or a `NOT_OR`, when the sentence is a twin's own second sentence), and before several sentences a `NOT_AND` over them |
| `or` between conditions | an `OR` node |
| conditions on values | one `ruml:query` expression in JSONata; next to sentences, a leaf of its own |
| a value that a scenario states (`the age of *a case* is *a number*`) | a data point |
| a sentence about the case that scenarios state | a `boolean` data point and a leaf `dp_<name> = true` |
| a judged or assumable sentence | a leaf with no `decision` capability, which a person decides |
| a value that rules calculate | a computed data point |
| a count over `child … counts for` in a twin | `DELEGATED` with `ruml:expression` |
| a scenario | a `ruml:context` entry of the category `example`, with the values it states (at most 12) |

The Logical English text travels as comments: each node's `description`
holds the rules it came from, and `metadata.comment` holds the whole program.
**File ▸ Open…** of such a file keeps that program beside the new twin, as
`sources/<name>.original.le`. The export of the example's twin has this
rulemap (the data points, the context entries and the metadata are left
out here):

```json
"rulemap": {
  "nodes": {
    "1": {
      "id": "b7326b7d-d8a2-40fa-810b-9b4a9f9f4968",
      "label": "Antragsteller volljährig",
      "description": "In Logical English:\nAntragsteller volljährig holds for a case if\n    the Alter des Antragstellers of the case is a number N\n    and N >= 18.",
      "capabilities": [ {"id": "ruml:query", "payload": {"expression": "dp_age >= 18"}} ]
    }
  }
}
```

The twin's own sentences for `undefined` (`would hold`, `is decided`) are not
written, because RUML has its own `undefined`. When the program is a twin, the
export keeps the original's keys, identifiers, labels, operators (an `XOR`
stays an `XOR`), metadata, data points and expressions, and writes a node
that the twin could not translate as the original has it. `ruml:actions` is
not written back.

The export writes nothing, and lists the problems with their places in the
program, when the program has a sentence about two or more things
(`*a person* is a parent of *a person*`), recursive rules, a sum, count or
minimum over things that rules find (other than a twin's count of children),
integrity constraints, or is a program of Logical English for LPS, the
variant for programs that act over time. These are limits of the export, not
always of RUML.

## Logical English as a RUML evaluator

The operation `evaluateForeign` of the LE server (see
[the web API](../api/web-api.md)) reads a rulemap and the values of a case,
evaluates every node with the twin, and replies with a RUML result file. On
the hosted service the request carries the `token` of a signed-in session
([the token](../api/web-api.md#the-token)).

```json
{ "operation": "evaluateForeign", "token": "...",
  "evaluator": "ruml", "name": "age-check.ruml", "text": "<the rulemap>",
  "data": {},
  "options": { "mode": "complete" } }
```

The reply holds `result`, the `.ruml-result` document, and `fileName`. For
this request, with no age given, the result for node 1 is:

```json
"1": {
  "capabilities": [
    { "id": "ruml:query",
      "payload": {"expression": "dp_age >= 18", "inputs": {}, "result": "undefined"} }
  ],
  "lexId": "1",
  "reason": {
    "message": "Antragsteller volljährig has no result: no value for Alter des Antragstellers (dp_age)",
    "type": "default"
  },
  "status": "undefined"
}
```

The options are `mode` (`complete`, the default, or `optimized`), `caseId`,
`maxDepth` (the recursion limit, 500 by default, as in 6.4) and `leaves`, the
statuses of leaves that no capability decides, by `lexId`:
`"leaves": {"5": "true", "6": "false"}`. Each node result has a reason: the
expression and the values it read, the value that is missing, or, for a node
`ignored` in the `optimized` mode, the node that stopped its parent. The
reasons are in English. When the rulemap requires a protocol
(`ruml:protocol`), the result holds it. A leaf that the translator cannot
translate is `undefined`, with its reason.

## How the translation was checked

A rulemap has no test cases of its own, so there are two sources of expected
statuses. The 48 evaluation tests of RUML 1.0.0 that use the `complete` mode
give the statuses that the publisher's tests assert. For every other case,
the translator generates inputs from what the expressions compare (for a
number compared with N, the values N−1, N and N+1; for a truth value, both;
each data point missing in turn), and a reference evaluator, written for
this translator from the specification, gives the expected statuses. It
evaluates each expression with the `jsonata` library 2.2.0, the version
that chapter 4.8 names, and itself passes all 103 evaluation tests of RUML
1.0.0 (55 in the `optimized` mode, 48 in the `complete` mode). Those
statuses are this reading of the specification, not the publisher's.

Each expected status of a node in a case becomes two expected answers in the
twin, one for the node's query and one for its negation. The table counts
expected answers. The twins were built on 24 November 2026, and in the run of
the example suite of 7 December 2026 (SWI-Prolog 10.1.12) every published
twin gave every expected answer.

| Collection | Rulemaps | Expected answers from | Expected answers reproduced |
|---|---|---|---|
| Fixtures of the conformance tests (`tests/`) | 28 | RUML's 48 `complete`-mode evaluation tests (384 answers), and generated cases | 1,442 of 1,442 |
| Examples of the specification (`spec/`) | 52 of 55 (3 refused, see above) | generated cases | 2,066 of 2,066 |
| Total | 80 | 384 from RUML's tests, 3,124 from generated cases | 3,508 of 3,508 |

Twelve more expected answers, in the twin of the fixture
`accept-delegated-nondeterministic-expression.ruml`, are pending: its root
combiner draws `$random()`, which is not translated, so its answers depend
on a residue block. They count neither as agreements nor as differences.

The other checks, all of 24 November 2026:

- The reader: of RUML's 90 validation tests, all 90 files were accepted or
  rejected as each test expects, by the published JSON Schemas and the
  reader's checks together.
- The evaluator: all 103 evaluation tests passed through Logical English, and
  all 103 result files are valid against `ruml-result.schema.json`.
- Back to RUML: all 80 twins were exported, every file valid against the
  schema, and evaluated again on the generated cases of their originals. In
  473 cases, all 1,575 node statuses were the same as the original's. Of
  LE2's own 288 example programs, 113 were exported and 175 refused with
  their reasons.
- A second evaluator, `ruml-tooling` by TechPrototyper (MIT licence, which
  its author calls experimental), agreed with the reference evaluator on 527
  of 562 evaluations of the generated cases with data points. Every
  difference at the root comes from the reading of a missing value under `=`
  described in [Differences in meaning](#differences-in-meaning).

The translator's README describes the scripts, the reference evaluator and
how to run them: [`migration/ruml/README.md`](../../../migration/ruml/README.md).

## The published twins

`examples/migration/ruml/` holds 80 twins, each with its rulemap unchanged in
`sources/`, the texts the rulemap holds, and its ledger:

- `spec/`: 52 examples of the specification, from `spec/en/**/*.examples/`
  of the release 1.0.0 repository.
- `tests/`: 28 fixtures of the conformance tests, from `tests/**/*.fixtures/`.
  A scenario named after a test states what that test asserts; a scenario
  `generated_N` is a generated case.

The originals are Copyright 2026 Rulemapping Group GmbH, under the Apache
License 2.0; the twins are under the same licence. `NOTICE.txt` in that
folder gives the commit and says which files are the publisher's. No text of
the specification is copied.

## See also

- [Other systems: importing and exporting](index.md), and [the gallery](gallery.md)
- [DMN and Logical English](dmn.md), a standard for decision models
- [The Logical English reference](../reference/language.md)
- The RUML specification: https://ruml.org
- The RUML repository: https://github.com/Law-as-Code-Institute/ruml

RUML is a trademark of Rulemapping Group GmbH, which holds the rights to the
specification. The translator is an independent work: neither Rulemapping
Group GmbH nor Law as Code Institut GmbH made or reviewed it, and it does not
claim conformance in the sense of chapter 1.4 of the specification.
