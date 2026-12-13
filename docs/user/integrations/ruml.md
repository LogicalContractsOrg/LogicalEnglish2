# RUML and Logical English

*Kind: migration guide · Audience: authors of RUML rulemaps and developers of RUML parsers and evaluators · Status: current (checked 2026-12-08)*

This guide is for readers who know RUML 1.0.0, the Rulemapping Logic Format,
and want to run or check a rulemap in Logical English (LE): the translator
writes each rulemap as an LE program, its *twin*, writes an LE program back
as a rulemap, and lets LE act as a RUML evaluator that writes a
`.ruml-result`. The words *twin*, *ledger*, *residue block* and *pending
answer* are defined in [the ideas you will meet](index.md#the-ideas-you-will-meet);
what the translator leaves out is listed in
[What is not translated](#what-is-not-translated).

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
| Result | all 3,508 expected answers of the 80 published twins reproduced; 12 more pending in one twin (see [How the translation was checked](#how-the-translation-was-checked)) |
| Twins | `examples/migration/ruml/`: `spec/` (52 examples of the specification), `tests/` (28 fixtures of the conformance tests) |
| Licence of the twins | Apache-2.0, as the originals (Copyright 2026 Rulemapping Group GmbH) |

## A small example

The example `age-check.ruml` of chapter 5.1 of the specification has one data
point, `dp_age`, and one leaf with a `ruml:query` capability and a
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

<!-- from: examples/migration/ruml/spec/5_1_age_check/5_1_age_check.le lines 19-67 -->
```le
die Zielsprache ist: prolog.

die Vorlagen sind:
    Alter des Antragstellers *eines Falls* ist *eine Zahl*; undefiniert.
    Antragsteller volljährig gilt für *einen Fall*.
    Antragsteller volljährig würde für *einen Fall* gelten; unbekannt.

die Wissensbasis r5_1_age_check enthält:

der Text von the_rulemap ist unter "sources/age-check.ruml".

Regel node_1 mit Quellenangabe the_rulemap bei node 1:
Antragsteller volljährig gilt für einen Fall wenn
    Alter des Antragstellers des Falls eine Zahl Z ist
    und Z >= 18.

% Where the expression has no result (a value it needs is missing), RUML's answer is undefined: the leaf holds only on the assumption below.
Antragsteller volljährig gilt für einen Fall wenn
    es ist nicht der Fall dass Alter des Antragstellers des Falls eine Zahl ist
    und Antragsteller volljährig für den Fall gelten würde.

Szenario generated_1 ist, wie angegeben in "das Orakel, ein nach der RUML-Spezifikation geschriebener Auswerter, für erzeugte Fälle" bei generated_1:
    % every data point its first value
    Alter des Antragstellers von Fall 1 ist 18.
    node_1 erwartet die Antworten ["Antragsteller volljährig gilt für Fall 1"] und beliebige Unbekannte.
    not_node_1 erwartet die Antworten [].

Szenario generated_2 ist, wie angegeben in "das Orakel, ein nach der RUML-Spezifikation geschriebener Auswerter, für erzeugte Fälle" bei generated_2:
    % dp_age has no value
    node_1 erwartet die Antworten ["Antragsteller volljährig gilt für Fall 1"] und beliebige Unbekannte.
    not_node_1 erwartet die Antworten ["es ist nicht der Fall dass Antragsteller volljährig gilt für Fall 1"] und beliebige Unbekannte.

Szenario generated_3 ist, wie angegeben in "das Orakel, ein nach der RUML-Spezifikation geschriebener Auswerter, für erzeugte Fälle" bei generated_3:
    % dp_age is 17
    Alter des Antragstellers von Fall 1 ist 17.
    node_1 erwartet die Antworten [].
    not_node_1 erwartet die Antworten ["es ist nicht der Fall dass Antragsteller volljährig gilt für Fall 1"].

Szenario generated_4 ist, wie angegeben in "das Orakel, ein nach der RUML-Spezifikation geschriebener Auswerter, für erzeugte Fälle" bei generated_4:
    % dp_age is 19
    Alter des Antragstellers von Fall 1 ist 19.
    node_1 erwartet die Antworten ["Antragsteller volljährig gilt für Fall 1"] und beliebige Unbekannte.
    not_node_1 erwartet die Antworten [].

Abfrage node_1 ist:
    Antragsteller volljährig gilt für Fall 1.

Abfrage not_node_1 ist:
    es ist nicht der Fall dass Antragsteller volljährig gilt für Fall 1.
```

The rulemap's labels are German, so the twin is in Logisches Deutsch, LE in
German ([Languages](../guide/languages.md)): its sentences read `Antragsteller
volljährig gilt für einen Fall`, and in a condition the verb goes to the end
(`wenn Alter des Antragstellers des Falls eine Zahl Z ist`). A rulemap does not
say the language of its labels, so the translator counts German and English
words in its labels and data point names; a rulemap with English labels gets
an English twin (`… holds for *a case*`). The data point became a *template*,
an LE sentence pattern with typed places, marked `; undefiniert` (English:
`; undefined`) because a case may leave it without a value. The leaf's second
rule covers the case in which `dp_age >= 18` has no result: the leaf then
holds only on an *unknown*, the assumed sentence `… würde für den Fall
gelten` (English: `… would hold for the case`), which is how the twin writes
`undefined`. Each node has two
queries, `node_1` for its sentence and `not_node_1` for the negation, and the
pair gives the node's status (see [`true`, `false` and
`undefined`](#true-false-and-undefined)). `ruml:actions` has no counterpart
in the twin; the ledger lists it as residue.

Run the query `node_1` on the scenario `generated_2`, in which the age is
missing, and the answer is *Antragsteller volljährig gilt für Fall 1* with
one unknown, *Antragsteller volljährig würde für Fall 1 gelten*. Its
explanation, in outline (the editor shows the same steps as a tree):

```
Antragsteller volljährig gilt für Fall 1
    es ist nicht der Fall dass Alter des Antragstellers von Fall 1 ist eine Zahl
    Antragsteller volljährig würde für Fall 1 gelten          (unknown)
```

The query `not_node_1` on the same scenario also has an answer, resting on the
same unknown, so the node is `undefined`, as the reference evaluator expects.
On `generated_1` the answer to `node_1` has no unknown, `not_node_1` has no
answer, and the explanation cites the case and its source, the reference
evaluator that answered it (a generated case is not in the rulemap):

```
Antragsteller volljährig gilt für Fall 1
    Alter des Antragstellers von Fall 1 ist 18, wie angegeben in "das Orakel, ein nach der RUML-Spezifikation geschriebener Auswerter, für erzeugte Fälle" bei generated_1
    18 ist größer oder gleich 18
```

## Try it

To open the example, follow
[this link](https://le2.logicalcontracts.com/editor/index.html?example=migration/ruml/spec/5_1_age_check/5_1_age_check)
and go to step 4. Opening a published twin needs no sign-in. To open a
rulemap of your own on the hosted service, sign in first: the translators are
available to every signed-in visitor.

1. Select **File ▸ Open…** (or **File ▸ Import from Another System…**).
2. Choose the `.ruml` file, the `.rumlc` container, or a zip file with the
   rulemap and its `.ruml-ext` files.
3. Read the note that opens with the twin, for example "age-check.ruml: 2
   ledger elements encoded, 1 approximated, 1 residue; 0 writer errors;
   generated cases, answered by an evaluator written from the RUML
   specification: 8 pass, 0 fail, 0 errors."
4. In the **Scenario** and **Query** pickers above the program, choose a
   scenario and the query `node_1` (see [the editor guide](../guide/editor.md)),
   and click **Query**. Then run `not_node_1` on the same scenario.
5. Read the status from the two answers, as in the table of
   [`true`, `false` and `undefined`](#true-false-and-undefined). Click an
   answer to open its explanation.
6. Select **File ▸ Show the Ledger…** to see what each node, data point and
   capability became, and **File ▸ Show the Original…** to see the rulemap
   and its texts.

To run all the expected answers of the example on your own installation, run
from the root of the LE2 checkout:

```sh
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/ruml/spec/5_1_age_check/5_1_age_check.le', R), print_test_result(R), halt."
```

It reports 8 passes, one for each query in each of the four scenarios. To
compare a node's status with RUML's own result format, use the evaluator
([Logical English as a RUML evaluator](#logical-english-as-a-ruml-evaluator)).

## How RUML maps to Logical English

The table follows the chapters of the specification. The translator's own
conventions, where the specification leaves the reading open or LE has no
direct equivalent, are explained under
[Differences in meaning](#differences-in-meaning).

| RUML | Logical English | Note |
|---|---|---|
| node (3.5) | a template `<label> holds for *a case*`; queries `node_<key>` and `not_node_<key>` | the case of every scenario is `case 1` |
| labels in German (more German than English words in the labels and the data point names) | the twin in Logisches Deutsch: `<label> gilt für *einen Fall*`, `<name> *eines Falls* ist *eine Zahl*`, `die Antwort auf <label> für *einen Fall* ist *ein Wahrheitswert*`, `<label> würde für *einen Fall* gelten`, `die Bedingungen von <label> sind für *einen Fall* erfüllt`; the case is `Fall 1` | since 13 December 2026. A word of a label that German LE reads as grammar (`nach`, `vor`, `mindestens`, `nicht`, `im`, `ist`, …) is joined to the next word: `Haftung nach_§ 823 bgb`, `Wohnsitz im_Land` |
| `AND` (3.6.1) | one rule whose conditions are the children's sentences | |
| `OR`, `XOR` (3.6.2, 3.6.3) | one rule per child | `XOR` evaluates as `OR` in the `complete` mode |
| `NOT_AND` | the rule of `AND` for a second sentence, `the conditions of <label> are met for *a case*`, and `<label> holds for a case if it is not the case that the conditions of <label> are met for the case` | see [The negated operators](#the-negated-operators) |
| `NOT_OR`, `NOT_XOR` | the same, with the rules of `OR` and the second sentence `one of the conditions of <label> is met for *a case*` | |
| `DELEGATED` with `ruml:expression` (3.6.4, 4.14) | rules whose conditions are the expression, read on the children's sentences | see [DELEGATED](#delegated) |
| operator `undefined` (3.6.5), in a draft | not translated | |
| data point (4.7) of type `number`, `integer`, `currency`, `percentage`, `count` | `the <name> of *a case* is *a number*; scenario element` | |
| … of type `boolean` | `… is *a truth value*` | |
| … of type `date`, `datetime`, `duration` | `… is *a date*`, `*a date and time*`, `*a duration*` | |
| … of type `string`, `enum`, `time` and the other specialised types (`email`, `iban`, `location`, …) | `… is *a text*` | an `enum`'s `options` are not checked |
| … of type `object`, whose `set` names a set type in `sets` (4.7.4) | a relation between the case and each instance, `*a case* has <name> *a <set>*`, and a sentence for each field of the set type | `cardinality` with `max` > 1 gives several instances |
| binding `input` or `external` (4.7.2) | the data point's sentence, stated by a scenario | |
| binding `computed` | a rule that calculates the value | |
| `unit`, `format`, `validation`, `sensitive` | a note in the ledger | not checked |
| data point that no expression reads | no template | the ledger marks it *approximated* |
| `ruml:query` (4.8) | a rule whose conditions are the JSONata expression, and a second rule for no result | |
| leaf with no `decision` capability | the leaf holds if a scenario states `the answer to <label> for case 1 is true` | see [Differences in meaning](#differences-in-meaning) |
| `ruml:ai-query` (4.9) | a *judged* sentence, `<label> is judged to hold for *a case*` | see [Differences in meaning](#differences-in-meaning) |
| `decisionMode: fallback` (4.3) | one rule per capability, each applying where the earlier ones are `undefined` | see [Several decision capabilities](#several-decision-capabilities) |
| `decisionMode` `agreement`, `majority` | not translated | |
| `ruml:actions` (4.10) | none | the ledger lists it as residue |
| `ruml:context` (4.11) | none | the ledger lists each context material, *approximated*: listed, not reasoned with |
| `ruml:text-reference` (4.12) | a document of the twin under `sources/`, as plain text, and a law in Akoma Ntoso also as XML | the text that a node *represents* becomes the provenance of the node's rule |
| `ruml:protocol` (4.13) | none in the twin | the evaluator writes the protocol into the result |
| `ruml:tree-reference` (4.15) | none | kept in the ledger |
| `ruml:tree-include` (4.16) | a leaf that is `undefined` | the included rulemap is not available, as 4.16 provides |
| metadata (3.3) | a comment at the top of the twin; the file itself under `sources/` | |

### `true`, `false` and `undefined`

LE has no third truth value. The twin represents RUML's three statuses with
the two queries of each node and with *unknowns*, sentences of a template
marked `; unknown` that an answer may assume, and that it then lists
([language reference §2.1.4](../reference/language.md#214--assumable)).

| RUML status | `node_<key>` | `not_node_<key>` |
|---|---|---|
| `true` | an answer | no answer |
| `false` | no answer | an answer, with no unknown |
| `undefined` | an answer resting on an unknown | an answer resting on an unknown |

The negation query is what separates `true` from `undefined`. A node can be
`true` and still have, beside its answer with no unknown, a second answer
that rests on an unknown (an `OR` with one `true` child and one `undefined`
child, for example). An answer proved with no unknown makes the negation
fail, so `not_node_<key>` has no answer. This is why the expectation of the
node's query in a `true` case ends with `and any unknowns`, and the
expectation of the negation is the empty list.

`it is not the case that S` behaves the same way. If `S` is proved with no
unknown, the negation fails; if `S` is not proved, the negation holds; if `S`
is proved only with unknowns, the negation holds too, resting on the same
unknowns. So `undefined` passes through a negation unchanged, and true and
false are swapped, as 3.6.1 prescribes for the negated operators.

### The negated operators

Each negated operator gets a second sentence that collects its children, and
the node is its negation. The fixture
`evaluation-not-or-three-queried-children.ruml` of the conformance tests has
a root with the operator `NOT_OR` over three leaves, each of which reads
`$lookup({'yes': true, 'no': false}, dp_answer_<n>)`:

```jsonc
"1": {
  "id": "70db8692-a4bf-4192-9459-c3c1c42cd815",
  "operator": "NOT_OR",
  "label": "root",
  "children": ["2", "3", "4"]
}
```

<!-- from: examples/migration/ruml/tests/3_6_evaluation_not_or_three_queried_children/3_6_evaluation_not_or_three_queried_children.le lines 37-50 -->
```le
one of the conditions of root is met for a case if
    One holds for the case.

rule node_1 with provenance the_rulemap at node 1:
one of the conditions of root is met for a case if
    Two holds for the case.

rule node_1 with provenance the_rulemap at node 1:
one of the conditions of root is met for a case if
    Three holds for the case.

rule node_1 with provenance the_rulemap at node 1:
root holds for a case if
    it is not the case that one of the conditions of root is met for the case.
```

In the test `operator-not-or--complete--no-unknown-no` the answers are `no`,
`unknown` and `no`, and RUML's expected status of the root is `undefined`.
The query `node_1` answers *root holds for case 1* with this explanation:

```
root holds for case 1
    it is not the case that one of the conditions of root is met for case 1
        one of the conditions of root is met for case 1
            Two holds for case 1
                it is not the case that the Answer 2 of case 1 is yes
                it is not the case that the Answer 2 of case 1 is no
                Two would hold for case 1          (unknown)
```

`not_node_1` answers with the same unknown, so the root is `undefined`. With
`no`, `no`, `no` the second sentence is not proved, the root is `true`, and
`not_node_1` has no answer.

### DELEGATED

A combiner's expression becomes the conditions of the node's rule. To give
`undefined` as soon as a child is `undefined` (3.6.4), the twin adds a third
sentence, `<label> is decided for *a case*`, which holds where every child
has a status from the data alone. In the specification's example
`haertefall.ruml` (4.14), the node *Härtefall liegt vor* has the operator
`DELEGATED` and the expression `$count($children[status = "true"]) >= 2` over
three leaves:

<!-- from: examples/migration/ruml/spec/4_14_haertefall/4_14_haertefall.le lines 50-74 -->
```le
das Kind Nummer 1 von Härtefall liegt_vor zählt für einen Fall wenn
    Pflegegrad mindestens_3 für den Fall gilt.

das Kind Nummer 2 von Härtefall liegt_vor zählt für einen Fall wenn
    Eigenanteil über 800 eur für den Fall gilt.

das Kind Nummer 3 von Härtefall liegt_vor zählt für einen Fall wenn
    Alleinlebend für den Fall gilt.

% Mindestens zwei der drei Härtefallmerkmale müssen vorliegen
Regel node_2 mit Quellenangabe the_rulemap bei node 2:
Härtefall liegt_vor gilt für einen Fall wenn
    Härtefall liegt_vor für den Fall entschieden ist
    und eine Zahl N ist die Anzahl von jedem Z für die gilt dass
        das Kind Nummer eine Zahl Z von Härtefall liegt_vor für den Fall zählt
    und N >= 2.

Härtefall liegt_vor gilt für einen Fall wenn
    es ist nicht der Fall dass Härtefall liegt_vor für den Fall entschieden ist
    und Härtefall liegt_vor für den Fall gelten würde.

Härtefall liegt_vor ist für einen Fall entschieden wenn
    Pflegegrad mindestens_3 für den Fall entschieden ist
    und Eigenanteil über 800 eur für den Fall entschieden ist
    und Alleinlebend für den Fall entschieden ist.
```

The combiner's `description` became the comment before the rule. The forms
of `$children` that the published examples use are read as follows:

| In the expression | In the twin | Example (`examples/migration/ruml/spec/`) |
|---|---|---|
| `$count($children[status = "true"])` | the count of the sentences `child *a number* of <label> counts for *a case*`, one rule per child: the child holds | `4_14_haertefall` |
| `$count($children[status = 'false'])` | the same count, one rule per child: `it is not the case that` the child holds | `3_6_at_most_one_missing` |
| `$count($children)` | the number of children, a constant | `3_6_majority_of_children` |
| `$children[i].status = 'true'` (or `'false'`) | the sentence of child *i* (or its negation) as a condition | `3_6_subsidiarity` |

### Several decision capabilities

With `decisionMode: fallback`, each capability after the first applies only
where the earlier ones give `undefined`, and the `would hold` rule comes once,
after the last. In the specification's example `node-capabilities.ruml`
(4.3), the leaf *Antragsteller volljährig* has a `ruml:query` (`dp_age >=
18`) and then a `ruml:ai-query`:

<!-- from: examples/migration/ruml/spec/4_3_node_capabilities/4_3_node_capabilities.le lines 51-59 -->
```le
Regel node_3 mit Quellenangabe the_rulemap bei node 3:
Antragsteller volljährig gilt für einen Fall wenn
    Alter des Falls eine Zahl Z ist
    und Z >= 18.

Regel node_3 mit Quellenangabe the_rulemap bei node 3:
Antragsteller volljährig gilt für einen Fall wenn
    es ist nicht der Fall dass Alter des Falls eine Zahl ist
    und Antragsteller volljährig für den Fall als zutreffend beurteilt wird.
```

The judged sentence takes over exactly where the query has no result. A
judgment that no scenario states is an unknown of the answer, so the leaf is
`undefined` until a person decides it.

## Differences in meaning

- **A missing value under `=`: an open question.** JSONata gives no result
  for `<`, `<=`, `>` and `>=` when an operand is missing, but `false` for
  `=` and `!=`; `in`, `and` and `or` also give a result. Chapter 4.8 says
  that a data point without a value has no entry in the input document and
  that the expression's result is the node's status, so the twin reads
  `dp_wohnsitz = true` with no `dp_wohnsitz` as `false`. Chapter 5.0 lists
  missing data as a typical cause of `undefined`, and 3.6.4 notes that
  JSONata "would otherwise count such a child as not fulfilled". Another
  evaluator reads such a node as `undefined` (35 of 562 evaluations differ,
  see [How the translation was checked](#how-the-translation-was-checked)).
  No conformance test decides the question, and it has not yet been put to
  the publisher.
- **A leaf with no `decision` capability.** The specification gives such a
  leaf no rule; an evaluator reports it `undefined` (5.0, "capability without
  result"), and the test runner of Appendix A sets its status from outside.
  The twin follows Appendix A: the status is a fact of the case, `the answer
  to <label> for case 1 is true` (or `false`), and the leaf is `undefined`
  until a scenario states it.
- **`ruml:ai-query`.** In 4.9 a model decides the leaf from its `prompt`. LE
  calls no model: the leaf becomes a judged sentence that a person states in
  a scenario, and until then it is `undefined`. The `model`, `prompt` and
  `effort` stay in the original.
- **Labels are rewritten.** A label becomes the words of a template, and
  some of its text changes: signs that a template cannot hold go (brackets,
  quotation marks, punctuation); `>`, `<`, `=` and `%` become words (`Income
  > 30,000 EUR?` becomes `Income more than 30000 eur`); a word in capitals is
  written in lower case, because LE reads it as a variable; the articles *a*
  and *an* go; a word that LE reserves, and *is*, is joined to the next word
  with an underscore. When two nodes have the same label, the second
  sentence ends with `node <key>`. A data point's `name` is set inside the
  English frame `the … of *a case* is …`, which gives mixed sentences such
  as `the Alter des Antragstellers of case 1 is 18`. The ledger keeps each
  original label.
- **Evaluation mode.** The twin gives the statuses of the `complete` mode;
  the `optimized` mode is the evaluator's.
- **Recursive nodes** (6.4). Every round of a recursion sees the same data
  in RUML 1.0, so the twin answers as an evaluator does at its depth limit:
  an exit that holds decides the node, and otherwise the node is
  `undefined`. The ledger marks such a node *approximated*.
- **Values of the wrong type.** JSONata gives no result for the text
  `"60000"` compared with the number `50000`. A twin's data point has one
  type, so a scenario cannot state such a value.

<a id="what-is-not-supported-yet"></a>

## What is not translated

The translator leaves the following, and the ledger gives the reason for
each:

- `ruml:actions`: actions are reactions, not rules, and nothing in the twin
  replaces them.
- A JSONata construct other than comparisons, `=`, `!=`, `in`, `and`, `or`,
  `$not`, `$boolean`, `$exists`, `$lookup` of a literal object, the
  conditional `? :`, arithmetic, `$abs`, `$floor`, `$ceil`, `$sqrt`,
  `$round`, `$power`, and `$count`, `$sum`, `$min`, `$max` and `$average`
  over `$children` or a set. The functions for texts and dates (`$substring`,
  `$toMillis` and others), `$now` and `$random` are among those left.
- `decisionMode` `agreement` and `majority`.
- The operator `undefined` of a draft, and a decision capability or a
  combiner that RUML does not define.

A node that uses one of these is kept as a residue block, and the twin's
rule for the node makes it `undefined`, which is what an evaluator answers
for what it cannot evaluate. An expected answer that depends on the node
stays in its scenario as a pending answer. Translate the block by hand, or
with the Contract Assistant.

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

**File ▸ Export to Another System… ▸ RUML** writes the program in the
editor's active tab as one rulemap. The root is the first query of the
program whose goal is one sentence about one thing; the case is that thing.

| Logical English | RUML |
|---|---|
| a sentence that rules conclude | a node: one rule is an `AND` of its conditions, several rules an `OR` with one child per rule |
| `it is not the case that` before a sentence | a `NOT_AND` over that sentence's node (over its children, or a `NOT_OR`, when the sentence is a twin's own second sentence), and before several sentences a `NOT_AND` over them |
| `or` between conditions | an `OR` node |
| conditions on values | one `ruml:query` expression in JSONata; next to sentences, a leaf of its own |
| a value that a scenario states (`the age of *a case* is *a number*`) | a data point |
| a sentence about the case that scenarios state | a `boolean` data point and a leaf `dp_<name> = true` |
| a judged or assumable sentence | a leaf with no `decision` capability |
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
variant for programs that act over time.

## Logical English as a RUML evaluator

The operation `evaluateForeign` of the LE server (see
[the web API](../api/web-api.md)) reads a rulemap and the values of a case,
evaluates every node with the twin, and replies with `result`, a RUML result
document, and `fileName`. On your own installation, with the server
started on port 3050 (`swipl -g "use_module(classic_web_api), start_api_server(3050)"`),
this command evaluates the example for an age of 25, the case of the specification's own
`age-check.ruml-result`:

```sh
cd examples/migration/ruml/spec/5_1_age_check/sources
python3 -c 'import json; print(json.dumps({"operation": "evaluateForeign", "token": "myToken123",
  "evaluator": "ruml", "name": "age-check.ruml", "text": open("age-check.ruml").read(),
  "data": {"dp_age": 25}, "options": {"mode": "complete"}}))' |
curl -s -X POST http://localhost:3050/leapi -H 'Content-Type: application/json' --data-binary @-
```

The `result` of the reply (identifiers and times vary):

```json
{
  "$format": "RUML-Result",
  "$specVersion": "1.0",
  "evaluation": {
    "capabilities": [ {"id": "ruml:datapoints"}, {"id": "ruml:query"}, {"id": "ruml:actions"} ],
    "id": "6222707c-0fa6-43ee-a831-6fbe9bf135ec",
    "mode": "complete",
    "results": {
      "1": {
        "capabilities": [
          { "id": "ruml:query",
            "payload": {"expression": "dp_age >= 18", "inputs": {"dp_age": 25}, "result": "true"} }
        ],
        "evaluatedAt": "2026-12-08T01:46:22+00:00",
        "lexId": "1",
        "reason": "true: dp_age >= 18 (dp_age = 25)",
        "status": "true"
      }
    },
    "startTimestamp": "2026-12-08T01:46:22+00:00",
    "timestamp": "2026-12-08T01:46:22+00:00",
    "toolId": "logical-english-ruml",
    "toolVersion": "1.0.0"
  },
  "rumlReference": {
    "hash": "sha3-256:f5a173c7033e20714f225dc8ea7fa0bd7d80854df18b4add5dbb59271480592d",
    "id": "a8990415-0348-4966-b31b-68a20d28ee45"
  }
}
```

It is valid against `ruml-result.schema.json`, as is the result with no age
(status `undefined`, reason type `default`, message "Antragsteller
volljährig has no result: no value for Alter des Antragstellers (dp_age)").
Compared with the specification's `age-check.ruml-result`, the status, the
query's payload and the node's `evaluatedAt` are the same in kind; the
reason is the evaluator's own text, in English, and the result has no
`ruml:actions` entry, because the evaluator triggers no actions.

The options are `mode` (`complete` or `optimized`), `caseId`, `maxDepth` (500
by default) and `leaves`, the statuses of leaves that no capability decides,
by `lexId`: `"leaves": {"5": "true", "6": "false"}`. A node `ignored` in the
`optimized` mode has as reason the node that stopped its parent. When the
rulemap requires a protocol (`ruml:protocol`), the result holds it. A server
with a sign-in, such as the hosted service, evaluates only for a signed-in
session; to others it replies "No evaluator ruml on this server."

## How the translation was checked

A rulemap has no test cases of its own, so there are two sources of expected
statuses. The 48 evaluation tests of RUML 1.0.0 that use the `complete` mode
give the statuses that the publisher's tests assert. For every other case,
the translator generates inputs from what the expressions compare (for a
number compared with N, the values N−1, N and N+1; for a truth value, both;
each data point missing in turn), and a reference evaluator, written for
this translator from the specification, gives the expected statuses. It
evaluates each expression with the `jsonata` library 2.2.0, the version that
chapter 4.8 names, and passes all 103 evaluation tests of RUML 1.0.0 (55 in
the `optimized` mode, 48 in the `complete` mode). Its statuses are this
reading of the specification, not the publisher's.

Each expected status of a node in a case becomes two expected answers in the
twin, one for each of the node's two queries; the table counts expected
answers. In the run of the example suite of 7 December 2026 (SWI-Prolog
10.1.12) every published twin gave every expected answer.

| Collection | Rulemaps | Expected answers from | Expected answers reproduced |
|---|---|---|---|
| Fixtures of the conformance tests (`tests/`) | 28 | RUML's 48 `complete`-mode evaluation tests (384 answers), and generated cases | 1,442 of 1,442 |
| Examples of the specification (`spec/`) | 52 of 55 (3 refused, see above) | generated cases | 2,066 of 2,066 |
| Total | 80 | 384 from RUML's tests, 3,124 from generated cases | 3,508 of 3,508 |

Twelve more expected answers, in the twin of the fixture
`accept-delegated-nondeterministic-expression.ruml`, are pending: its root
combiner draws `$random()`, which is not translated.

| Other check (24 November 2026) | Result |
|---|---|
| The reader on RUML's 90 validation tests, by the published JSON Schemas and the reader's checks together | all 90 accepted or rejected as expected |
| The evaluator on RUML's 103 evaluation tests | all 103 passed; all 103 result files valid against `ruml-result.schema.json` |
| Back to RUML: the 80 twins exported and evaluated again on their originals' generated cases | all 80 exports valid; 1,575 of 1,575 node statuses the same, in 473 cases |
| A second evaluator, `ruml-tooling` by TechPrototyper (MIT licence, which its author calls experimental), on the generated cases with data points | agrees on 527 of 562 evaluations; every difference at the root is the missing value under `=` (see [Differences in meaning](#differences-in-meaning)) |

The translator's README gives the scripts, the reports of each run and how
to repeat them: [`migration/ruml/README.md`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/ruml/README.md).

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
specification; RUML 1.0.0 was published by Law as Code Institut GmbH,
Berlin. The translator is an independent work: neither company made or
reviewed it, and it does not claim conformance in the sense of chapter 1.4
of the specification.
