# DMN and Logical English

*Kind: migration guide · Audience: DMN modellers and developers (Camunda, Drools and Kogito, the DMN TCK) · Status: current (checked 2026-12-08)*

This guide is for modellers and developers who know Decision Model and
Notation (DMN) and its expression language FEEL, and who want to read, run or
keep their decision models in Logical English (LE). The DMN translator reads
a model of DMN 1.1 to 1.6, including the STTR profile of the Dutch
Environment and Planning Act (*Omgevingswet*), and writes an LE program, the
model's *twin*, in which each `inputData` and `decision` becomes a sentence
named after it, a `decisionTable` stays a table with its hit policy, and the
test cases of a DMN Technology Compatibility Kit (TCK) test file become
scenarios with their expected results. The
other direction also exists: an exporter writes an LE program as a DMN 1.6
model with a TCK test file, and the DMN adapter lets a client of Kogito, KIE
Server or Camunda evaluate the twin in place of the original model. Times,
date-and-time values, days-and-time durations and a few FEEL functions are
not translated (see [What is not translated](#what-is-not-translated)). The
words *twin*, *ledger*, *residue block* and *pending answer* are defined in
[the ideas you will meet](index.md#the-ideas-you-will-meet).

## Contents

- [At a glance](#at-a-glance)
- [A small example](#a-small-example)
- [Try it](#try-it)
- [How DMN maps to Logical English](#how-dmn-maps-to-logical-english)
- [Differences in meaning](#differences-in-meaning)
- [What is not translated](#what-is-not-translated)
- [Back to DMN](#back-to-dmn)
- [The DMN adapter](#the-dmn-adapter)
- [How the translation was checked](#how-the-translation-was-checked)
- [The published twins](#the-published-twins)
- [See also](#see-also)

## At a glance

| | |
|---|---|
| Reads | a DMN 1.1 to 1.6 model: a `.dmn` file, or an `.xml` file whose root is `definitions` in a DMN namespace (the STTR files); alone, or in a zip file with the models it imports and its TCK test file |
| Writes | one LE program per model, with the model unchanged in `sources/` and a ledger of what each decision became |
| Back to DMN | **File ▸ Export to Another System… ▸ DMN**: a DMN 1.6 model, and the program's scenarios as a TCK test file |
| Adapter | answers the REST calls of Kogito, KIE Server, Camunda 7 and Camunda 8 from the twins |
| Needs | nothing outside Logical English 2 to translate a model. The checks below used Java 21 with Apache KIE Drools 10.2.0 and Camunda 7.23's DMN engine |
| Checked against | the expected results of the DMN TCK and of the Benefit Decision Toolkit; for models without tests, the answers of Drools 10.2.0 or Camunda 7.23 to generated cases (26 and 27 October 2026; the twins last reproduced every result on 7 December 2026) |
| Result | all 765 expected answers of the 83 published twins reproduced; compliance level 3 of the TCK only in part. Details in [How the translation was checked](#how-the-translation-was-checked) |
| Twins | `examples/migration/dmn/`: `tck/`, `ronl/`, `bdt/`, `clients/` |
| Licence of the twins | the licence of each model: Apache-2.0 (TCK, client examples), MIT (Benefit Decision Toolkit), EUPL-1.2 (RONL) |

## A small example

Model `0002-input-data-number` of the TCK's compliance level 2 has one
`inputData`, *Monthly Salary*, and one `decision`, *Yearly Salary*, whose
logic is a `literalExpression`. This is the whole file, diagram included:

<!-- from: examples/migration/dmn/tck/0002_input_data_number/sources/0002-input-data-number.dmn -->
```xml
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<definitions namespace="https://github.com/agilepro/dmn-tck" name="0002-input-data-number" id="_0002-input-data-number" xmlns="https://www.omg.org/spec/DMN/20230324/MODEL/" xmlns:di="http://www.omg.org/spec/DMN/20180521/DI/" xmlns:dmndi="https://www.omg.org/spec/DMN/20230324/DMNDI/" xmlns:dc="http://www.omg.org/spec/DMN/20180521/DC/" xmlns:triso="http://www.trisotech.com/2015/triso/modeling" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
    <decision name="Yearly Salary" id="d_YearlySalary">
        <variable typeRef="number" name="Yearly Salary"/>
        <informationRequirement id="_94534179-9eda-4522-b970-aaffcb4e0c97">
            <requiredInput href="#i_MonthlySalary"/>
        </informationRequirement>
        <literalExpression>
            <text>12 * Monthly Salary</text>
        </literalExpression>
    </decision>
    <inputData name="Monthly Salary" id="i_MonthlySalary">
        <variable typeRef="number" name="Monthly Salary"/>
    </inputData>
    <dmndi:DMNDI>
        <dmndi:DMNDiagram id="_0002-input-data-number_D1">
            <dmndi:Size height="650.0" width="650.0"/>
            <dmndi:DMNShape dmnElementRef="d_YearlySalary" id="_0002-input-data-number_s1">
                <dc:Bounds height="61.0" width="154.0" x="150.0" y="150.0"/>
            </dmndi:DMNShape>
            <dmndi:DMNShape dmnElementRef="i_MonthlySalary" id="_0002-input-data-number_s2">
                <dc:Bounds height="60.0" width="153.0" x="151.0" y="331.0"/>
            </dmndi:DMNShape>
            <dmndi:DMNEdge dmnElementRef="_94534179-9eda-4522-b970-aaffcb4e0c97" id="_0002-input-data-number_e1">
                <di:waypoint x="227.0" y="331.0"/>
                <di:waypoint x="227.0" y="211.0"/>
            </dmndi:DMNEdge>
        </dmndi:DMNDiagram>
    </dmndi:DMNDI>
</definitions>
```

Its test file, `0002-input-data-number-test-01.xml`, has one test case: a
*Monthly Salary* of 10000 expects a *Yearly Salary* of 120000. From the model
and that test file the translator writes this twin, which is printed whole:

<!-- from: examples/migration/dmn/tck/0002_input_data_number/0002_input_data_number.le -->
```le
% The Logical English twin of the DMN model "0002-input-data-number" (0002-input-data-number.dmn), written by the DMN translator.
%
% DISCLAIMER. This program was written by a translator from a program of another
% system. It is provided "as is", without warranty of any kind, express or
% implied, including any warranty that it is accurate, complete or fit for a
% particular purpose. The translation may be wrong: check it against its source
% before relying on it. It is not legal, tax, insurance, financial or other
% professional advice. Its authors accept no liability for any loss or damage
% arising from its use.

the target language is: prolog.

the functions are:
    the monthly salary is *a number*.
    the yearly salary is *a number*.

the knowledge base n0002_input_data_number includes:

the text of the_model is at "sources/0002-input-data-number.dmn".

rule yearly_salary_1 with provenance the model at decision Yearly Salary:
the yearly salary is a number N if
    N = 12 * the monthly salary.

scenario t001 is, as stated in "0002-input-data-number-test-01.xml" at test case 001 Testing valid input:
    the monthly salary is 10000.
    q_d_yearly_salary expects answers ["the yearly salary is 120000"].

query q_d_yearly_salary is:
    the yearly salary is which number.
```

What the translator made of each part:

- The input and the decision are *functions*: sentence patterns (LE calls
  them *templates*) whose last argument, after `is`, is a value, with the
  `typeRef` as its type. A rule can then use `the monthly salary` as a value
  inside a formula, as FEEL does ([language reference
  §2.4](../reference/language.md#sec-2.4)).
- The `literalExpression` became one rule, labelled `yearly_salary_1`.
  Its provenance, *the model at decision Yearly Salary*, is cited by every
  explanation that uses the rule, and `the text of the_model` points at the
  original file, which **File ▸ Show the Original…** opens.
- The test case became a *scenario*: the facts of one case, each citing the
  test file and the test case, and the result the test expects for the
  decision's *query*. There is one query per decision, named `q_d_` and the
  decision's name.
- The `DMNDI` diagram has no counterpart. The `informationRequirement`
  edges are implicit in the twin: a rule requires the values its conditions
  read.

Run the query `q_d_yearly_salary` on the scenario `t001`, and the answer is
*the yearly salary is 120000*. Its explanation, here in outline (the editor
shows the same steps as a tree), cites the rule's source and the test case:

```
the yearly salary is 120000                     (rule yearly_salary_1, the model at decision Yearly Salary)
    the monthly salary is 10000, as stated in "0002-input-data-number-test-01.xml" at test case 001 Testing valid input
    120000 = 12*10000
```

### A decision table

The TCK's `0004-simpletable-U` decides a loan approval with a decision table
of hit policy UNIQUE. In a modeller the table reads as follows (the model
file is [`0004-simpletable-U.dmn`](../../../examples/migration/dmn/tck/0004_simpletable_u/sources/0004-simpletable-U.dmn),
135 lines of XML):

| U | Age (number) | RiskCategory (string) | isAffordable (boolean) | Approval Status (string) |
|---|---|---|---|---|
| | | `"High", "Low", "Medium"` | | `"Approved", "Declined"` |
| 1 | `>=18` | `"Medium","Low"` | `true` | `"Approved"` |
| 2 | `<18` | `"Medium","Low"` | `true` | `"Declined"` |
| 3 | `-` | `"High"` | `true` | `"Declined"` |
| 4 | `-` | `-` | `false` | `"Declined"` |

The second row holds the `inputValues` and `outputValues`. The twin, without
its header comment and disclaimer:

<!-- from: examples/migration/dmn/tck/0004_simpletable_u/0004_simpletable_u.le lines 11-63 -->
```le
the target language is: prolog.

the functions are:
    the age is *a number*.
    the risk category is *a text*.
    the is_affordable is *a truth value*.
    the approval status is *a text*.
    the risk category or null is *a text*.

the templates are:
    the approval status for *a number* and *a text* and *a truth value* is *a value* under table approval_status.

the table approval_status is, with unique match:
    age   | risk category     | is_affordable | value
    >= 18 | "Medium" or "Low" | true          | "Approved"
    < 18  | "Medium" or "Low" | true          | "Declined"
    any   | "High"            | true          | "Declined"
    any   | any               | false         | "Declined"

the knowledge base n0004_simpletable_u includes:

the text of the_model is at "sources/0004-simpletable-U.dmn".

the risk category or null is the risk category, as stated in the model at decision Approval Status.

rule approval_status_2 with provenance the model at decision Approval Status:
the risk category or null is null if
    it is not the case that the risk category is a text.

rule approval_status_3 with provenance the model at decision Approval Status:
the approval status is a text if
    the approval status for the age and the risk category or null and the is_affordable is the text under table approval_status.

scenario t001 is, as stated in "0004-simpletable-U-test-01.xml" at test case 001:
    the age is 18.
    the risk category is "Medium".
    the is_affordable is true.
    q_d_approval_status expects answers ["the approval status is Approved"].

scenario t002 is, as stated in "0004-simpletable-U-test-01.xml" at test case 002:
    the age is 17.
    the risk category is "Medium".
    the is_affordable is true.
    q_d_approval_status expects answers ["the approval status is Declined"].

scenario t003 is, as stated in "0004-simpletable-U-test-01.xml" at test case 003:
    the age is 18.
    the risk category is "High".
    the is_affordable is true.
    q_d_approval_status expects answers ["the approval status is Declined"].

query q_d_approval_status is:
    the approval status is which text.
```

Notice three things. The LE table keeps the rows, the cells and the hit
policy (`with unique match`); a `-` cell is `any`, and a list of strings is
joined with `or` ([language reference §17.3](../reference/language.md#sec-17.3)).
The *RiskCategory* column is read through `the risk category or null`, so
that row 4, whose cell is `-`, also matches when *RiskCategory* is null, as
in DMN. The *Age* column, which compares numbers, is read plainly, and the
ledger marks the table *approximated* for that reason (see
[Differences in meaning](#differences-in-meaning)). On scenario `t002` the
answer is *the approval status is Declined*, and the explanation names the
row:

```
the approval status is Declined                 (rule approval_status_3, the model at decision Approval Status)
    the is affordable is true, as stated in "0004-simpletable-U-test-01.xml" at test case 002
    the risk category or null is Medium, as stated in the model at decision Approval Status
        the risk category is Medium, as stated in "0004-simpletable-U-test-01.xml" at test case 002
    the age is 17, as stated in "0004-simpletable-U-test-01.xml" at test case 002
    the approval status for 17 and Medium and true is Declined under table approval status
        row 2 of table approval status
```

The name `isAffordable` became `is_affordable`, because LE reads the first
*is* of a sentence as the place where its value begins (see
[Names](#names)).

## Try it

To open one of your own models:

1. Select **File ▸ Open…** (or **File ▸ Import from Another System…**).
2. Select the `.dmn` file. To get scenarios from its TCK test file, or to
   include the models it imports, select a zip file that holds the model,
   the imported models and `<model>-test-01.xml`.
3. Read the note that comes with the program, for example "0002-input-data-number.dmn:
   1 ledger elements encoded, 0 approximated, 0 residue; 0 writer errors;
   the test file's cases: 1 pass, 0 fail, 0 errors."
4. Select a scenario and a query, then click **Query**.
5. Click the answer to see its explanation.
6. Select **File ▸ Show the Original…** to see the DMN file beside the
   twin.

On the hosted service the translators are available to every signed-in
visitor (see [the sign-in](index.md#the-ideas-you-will-meet)). To try the
decision table above instead, open
[`tck/0004_simpletable_u`](/editor/index.html?example=migration/dmn/tck/0004_simpletable_u/0004_simpletable_u)
from the examples. A model whose inputs carry question texts (STTR's
`vraagTekst`) also gets a view that asks them one at a time: open
`ronl/decision_105946`, then select **Misc ▸ Open Executive View**.

## How DMN maps to Logical English

The table follows the elements of the DMN metamodel, then FEEL.

| DMN | Logical English | Note |
|---|---|---|
| `inputData` | a function with no argument: `the age is *a number*.` | the type comes from the `typeRef`: number, text, truth value, date |
| `decision` with one value | a function, and rules that conclude it, each labelled and citing the decision: `rule yearly_salary_1 with provenance the model at decision Yearly Salary:` | |
| `itemDefinition` with `itemComponent`s | one function per component: `the rate of the approval is *a text*.` | a structure passed to a decision service is the union of the components every model reads |
| a collection (`isCollection`, a list value) | one fact per element, and `the … are listed`; the arguments of a structured element are named after its components: `the bereken isolatie opties include *a delta r* with *an extra dikte mm* with …` | `are listed` keeps FEEL's distinction between an empty list and null |
| `decisionTable` whose entries are values, comparisons and lists of them | an LE decision table with its hit policy | see the hit policies below |
| hit policy U, F | `with unique match`, `with first match` | |
| hit policy P | `with first match`, the rows reordered by the order of the output's `outputValues` | |
| hit policy A | `with first match` | approximated: see [Differences in meaning](#differences-in-meaning) |
| hit policy C, R | `with all matches` | the decision has one answer per matching row |
| hit policy O | `with all matches`, the rows reordered as for P | |
| hit policy C with SUM, COUNT, MIN, MAX | an aggregate over the matching rows: `N is the sum of each V such that …` | |
| an input entry `-` | `any`; in a column that does not compare numbers, the column reads `the … or null`, so `-` also matches null | a numeric column is read plainly: see [Differences in meaning](#differences-in-meaning) |
| `decisionTable` with other entries | one rule per row; F, P and A as a chain of `otherwise` | |
| `literalExpression` | one rule per alternative of the value; arithmetic stays arithmetic: `N = the principal of the loan * the rate of the loan / 12` | |
| `literalExpression` of type boolean | rules for *true* and rules for *false*, and no answer where FEEL gives null | see [Null and three-valued logic](#null-and-three-valued-logic) |
| `x = null`, `x != null` | `it is not the case that the x is a value`, `the x is a value` | |
| `context` | each entry in scope for the next; evaluated on the model's own inputs, each entry is a function of the twin, and a result entry is the decision's logic | a `context` without a result entry is a structure |
| `businessKnowledgeModel` and its `invocation` | a function with arguments: `the pmt of *a value* and … is *a value*` | a BKM with list or structure parameters is copied where it is invoked |
| `decisionService` | invoked on the model's own inputs with one output, a function `the <service> result is *a value*`; otherwise copied where it is invoked | |
| `import` | the imported model's BKMs and decision services are copied into the twin between the comments `BEGIN of inlined logic` and `END of inlined logic`, which name the model they come from | you can move such a block to a file of its own and include it in each program that uses it |
| FEEL `for`, `some`, `every`, a filter `L[…]`, `L[1]` | over a list's facts, or over the items of a list written in place | |
| FEEL built-in functions | the templates of `lib/text`, `lib/rounding`, `lib/temporal`, `lib/maths` and `lib/feel`: `decimal(x, 2)` is `the rounding of x to 2 decimals half even` | a null or a wrong argument gives null, as in FEEL |
| `date("2020-01-01")`, `@"2020-01-01"`, years and months durations | LE dates; a duration is a number of months, `.years` and `.months` its parts | |
| `description`, a rule's `annotationEntry`, STTR's `conclusieToelichting` | a comment on the rule, or before the table | |
| STTR's `vraagTekst` | a view: `the facts are asked one at a time.`, with `the question for … is "…".` per input | |
| a TCK `testCase` | a scenario with an expected answer per `resultNode`; a structured result is expected component by component | |

### Null and three-valued logic

FEEL's `and` and `or` are three-valued, and a twin has no null value: a
decision that is null has no answer. A boolean decision is therefore written
as two sets of rules, one concluding *true* and one concluding *false*, so
that *false* stays distinct from *no answer*. In TCK model
`0106-feel-ternary-logic`, the decision *DecisionAnd* is the literal
expression `A and B`, and its twin is:

<!-- from: examples/migration/dmn/tck/0106_feel_ternary_logic/0106_feel_ternary_logic.le lines 23-34 -->
```le
rule decision_and_1 with provenance the model at decision DecisionAnd:
the decision and is true if
    the value is true
    and the b is true.

rule decision_and_2 with provenance the model at decision DecisionAnd:
the decision and is false if
    the value is false.

rule decision_and_3 with provenance the model at decision DecisionAnd:
the decision and is false if
    the b is false.
```

With *A* null and *B* true, no rule applies, and the query has no answer, as
FEEL gives null; with *A* null and *B* false, rule `decision_and_3` gives
*false*, as FEEL does. The input named *A* became `the value` (see
[Names](#names)).

### Names

A DMN name becomes the words of a template, in lower case: `Monthly Salary`
is `the monthly salary`, and a camelCase name is split (`RiskCategory`, `the
risk category`). Punctuation and STTR's escapes of FEEL keywords (`_of`,
`_in`) go, and a number is joined to the word before it (`artikel_22_28`).
The articles *a* and *an* are dropped, because LE reads `a member` in a
condition as a new variable; a name that was only an article, such as the
input *A* of `0106-feel-ternary-logic`, becomes `value`. A word that LE
reserves (`if`, `unless`, `expects`, …) and the word *is* are joined to the
next word with an underscore (`is_affordable`). When two names would give
the same words, the second gets a number word. STTR's suffixes such as `UR`
(*uitvoeringsregel*) and `CR` (*conclusieregel*) stay in the words, in
lower case.

## Differences in meaning

- With hit policy ANY, the twin answers with the first matching row; DMN
  also reports an error when the matching rows give different outputs. The
  ledger marks such a table *approximated*.
- In a column that compares numbers and has `-` cells, the twin's table has
  no answer when that input is null, whereas DMN matches the rows with `-`.
  The ledger marks such a table *approximated*, as for `0004-simpletable-U`
  above.
- FEEL numbers are decimals of 34 digits; LE computes in binary floating
  point. Where a rule needs exact decimal rounding, `lib/rounding` rounds on
  an exact fraction, so 2.675 to 2 decimals half up is 2.68.
- For a model saved by Camunda Modeler, an input entry that is itself a
  boolean expression (`date(dagVanAanvraag) <= date("2024-12-31")`) is read
  as Camunda's engine reads it: as the test, whatever the input's value.
  Drools and the specification compare the input with the expression's
  value instead.

<a id="what-is-not-supported-yet"></a>

## What is not translated

A decision or business knowledge model whose logic uses one of the
following is not translated:

- `time`, `date and time` and `days and time duration` values, for which LE
  has no type;
- ranges and functions as values, and `instance of`;
- the functions `matches`, `replace` and `split`;
- the functions `get value`, `context put` and `context merge`;
- a business knowledge model implemented in Java.

In its place the twin has a residue block, marked `% RESIDUE <id> BEGIN` …
`% RESIDUE <id> END`, which holds the FEEL text, and the ledger counts it as
*residue*. Translate the block by hand, or with the Contract Assistant; the
rest of the twin stays as it is. The DMN translator does not mark expected
answers as pending: an expected answer that depends on a residue block
counts as not reproduced. Among the published twins, only two models of the
Benefit Decision Toolkit have residue blocks: the Java business knowledge
model `invoke decision service`, the decision that calls it, and `spouse id`,
a `context` with a filter. Neither model has test cases of its own.

<a id="the-way-back-from-logical-english-to-dmn"></a>

## Back to DMN

**File ▸ Export to Another System… ▸ DMN** writes the program of the front
tab as one DMN 1.6 model, which a DMN engine can then run. At the end of the
text, a comment holds the program's scenarios as a TCK test file: save that
part, without the comment's first and last lines, as `<name>-test-01.xml`
next to the model. The export of the twin above is:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<definitions xmlns="https://www.omg.org/spec/DMN/20240513/MODEL/" id="_ba09cd8bd5a1" name="n0002_input_data_number" namespace="https://logicalenglish.org/dmn/n0002_input_data_number"
             expressionLanguage="https://www.omg.org/spec/DMN/20240513/FEEL/" typeLanguage="https://www.omg.org/spec/DMN/20240513/FEEL/"
             exporter="Logical English (LE2 migration/dmn)" exporterVersion="1">
  <description>Written from the Logical English program n0002_input_data_number.</description>
  <inputData id="_40db13aefbae" name="monthly salary">
    <variable name="monthly salary" typeRef="number"/>
  </inputData>
  <decision id="_8f3d127877b4" name="yearly salary">
    <description>Logical English line 22</description>
    <variable name="yearly salary" typeRef="number"/>
    <informationRequirement id="_52dd733ae2ad"><requiredInput href="#_40db13aefbae"/></informationRequirement>
    <literalExpression id="_e9b429086204" typeRef="number">
      <text>if monthly salary != null then (12 * monthly salary) else null</text>
    </literalExpression>
  </decision>
</definitions>
```

Each `decision` cites, in its `description`, the line of the LE rule it
comes from. The guard `monthly salary != null` is there because an LE
condition on a missing value fails, where FEEL would propagate null. The
test file in the comment that follows the model has one `testCase`, `t001`,
with the same input and expected result as the original.

| Logical English | DMN |
|---|---|
| a value that no rule concludes (`the age is *a number*`) | an `inputData`, typed by its noun |
| a sentence with no value that no rule concludes | a boolean `inputData`: false when a scenario does not state it |
| a value that rules conclude | a `decision` whose rules, in order, are one `literalExpression`: `if <conditions of rule 1> then <value> else if … else null` |
| a sentence that rules conclude | a boolean `decision`: true when a rule applies, false otherwise |
| a list (`the children include *a name*`) | a list `inputData`, or a `decision` whose value is a list |
| a decision table | a `decisionTable` with its hit policy (`unique match` U, `first match` F, `all matches` C). A decision that only reads the table is the table; otherwise the table is a `businessKnowledgeModel` that the decision invokes |
| a template with arguments that rules conclude | a `businessKnowledgeModel` |
| `it is not the case that`, `or`, `otherwise`, comparisons, arithmetic | `not(…)`, `or`, `if … then … else`, comparisons, arithmetic |
| `the count`, `sum`, `min` or `max of each …` | `count(…)`, `sum(…)`, `min(…)`, `max(…)` |
| the templates of `lib/temporal`, `lib/rounding`, `lib/maths`, `lib/text` that FEEL has | FEEL's own functions: `date(…)`, `decimal(…)`, `years and months duration(…)`, `string join(…)` |
| a scenario | a TCK `testCase`. A query that expects no answer expects null (false for a sentence, `[]` for a list) |

Many LE programs are about one kind of thing at a time:
`the household income of *an applicant* is *an amount*`. A DMN model
evaluates one case, so the export makes that thing the case: the template
becomes `the household income of the applicant`, and each applicant of a
scenario becomes a `testCase` of its own. The example
`examples/regulatory/dmn_export/childcare_support.le` is written this way.

The export writes nothing, and lists the problems with their places in the
program, when the program has relations between two things
(`*a person* is the parent of *a person*`), templates that may be assumed
(abduction), a table inside a scenario, a value that a scenario states and
rules also conclude (in DMN a value is an input or a decision, not both),
or a condition with no FEEL form.

## The DMN adapter

A client of a DMN engine can call the Logical English server in place of the
engine, and gets its reply, in that engine's format, from the twin: Kogito
and Apache KIE services at `/kogito/<model>`, KIE Server at
`/kie-server/services/rest/server/…`, Camunda 7 at `/engine-rest/…` and
Camunda 8 at `/v2/decision-definitions/evaluation`. Only the engine's
address changes in the client. `?explain=true` on a Kogito `dmnresult`
call adds each decision's explanation. The adapter reads the mapping file
the translator writes next to each published twin
(`<twin>.adapter_map.json`); [Adapters](adapters.md) describes that file,
the sign-in and the limits. The adapter does not offer KIE Server's XML
formats, Camunda's processes, deployments and history, the matched rules of
a decision table (Camunda 8 gets an empty list), or Kogito's tracing
services.

## How the translation was checked

Each twin's scenarios hold the expected results of its model: the TCK's own
test cases, the Benefit Decision Toolkit's Bruno requests, or, for a model
without tests, the answers of a DMN engine to generated cases (one case per
table row, half of them leaving unanswered the inputs that the row does not
read). The engines were Apache KIE Drools 10.2.0, and Camunda 7.23's DMN
engine for the files saved by Camunda Modeler, whose DMN 1.1 dialect Drools
does not run. The expected results were obtained on 26 and 27 October 2026.
In the run of the example suite of 7 December 2026 every published twin
gave every expected answer. An expected answer is one value of one decision
in one case; a structured result counts once per component.

| Collection | Models | Expected results from | Expected answers reproduced |
|---|---|---|---|
| DMN TCK, compliance level 2 | 28 | the TCK's 116 test cases | 138 of 138 |
| Benefit Decision Toolkit (Code for Philly) | 37, of which 25 have tests | its Bruno requests | 195 of 195 |
| RONL examples (Dutch government rules) | 16 | Camunda 7.23 (13 models), Drools 10.2.0 (3) | 399 of 399 |
| Kogito's Traffic Violation, Camunda's Dinner Decisions | 2 | Drools 10.2.0, Camunda 7.23, on the 13 cases of the examples' documentation and a few more | 33 of 33 |
| The Omgevingswet's *bruidsschat* (STTR, July 2023), not published | 196 | Drools 10.2.0 | 6,364 of 6,364 |
| DMN TCK, compliance level 3, not published | 128 | the TCK's test cases | 1,745 of 3,559 (49%) |

Compliance level 3 tests FEEL function by function; the answers not given
are mostly the constructs of [What is not translated](#what-is-not-translated),
times and date-and-times alone accounting for about 700 cases.

The other two directions were checked as well:

- Back to DMN: the 83 published twins and `childcare_support.le` were
  exported and their TCK test files run with the TCK's runner on Drools
  10.2.0. On 8 December 2026 all 84 exported, and 422 of their 424 test
  cases passed. The two others are cases of RONL's home-battery subsidy whose
  application date is the text "anders": the twin and Camunda answer 0, the
  exported model on Drools answers null. Of 99 other LE programs in the
  examples, 20 exported and passed their 38 test cases, and 79 were refused
  with their reasons (27 October 2026).
- The adapter: on 27 October 2026 every expected result of the four
  published collections was sent through the adapter as a client sends it,
  and the JSON reply was compared with it, one result per `resultNode`.
  Of the 530 results, 526 were equal: all 126 of the TCK, all 195 of the
  Benefit Decision Toolkit, all 26 of the client models, and 179 of the 183
  of RONL. The four that differ are one decision of RONL's Heusdenpas
  model, for which Camunda answers a structure whose components are all
  null and the adapter answers null. In a separate demonstration, which is
  not published, Kogito's own README request, KIE Server's Java client,
  Camunda 8's Node.js client `@camunda8/sdk` (with and without OAuth) and
  Camunda 7's REST calls ran unchanged but for the address, and their 26
  results were those of Drools and Camunda on the original models.

The translator's README describes the scripts, the oracles and how to run
them: [`migration/dmn/README.md`](../../../migration/dmn/README.md).

## The published twins

`examples/migration/dmn/` holds 83 twins, each with its model in
`sources/`, its ledger and its adapter mapping file:

- `tck/`: the 28 models of compliance level 2 of the DMN TCK (Apache-2.0).
- `ronl/`: 16 example models of Dutch government rules from
  `sgort/linked-data-explorer`. These models and their twins are under the
  European Union Public Licence 1.2 (EUPL-1.2), not under the Apache
  License of Logical English.
- `bdt/`: the 37 models of the Benefit Decision Toolkit of Code for Philly,
  Philadelphia tax relief (MIT).
- `clients/`: Traffic Violation, the model of Kogito's example, and Dinner
  Decisions, the model of Camunda's example (Apache-2.0).

The README of each folder gives the copyright and licence of its models. The
RONL and Benefit Decision Toolkit models are the work of their authors, not
the official texts of the rules they describe. The hand-written program
used to check the export is `examples/regulatory/dmn_export/childcare_support.le`.

## See also

- [Other systems: importing and exporting](index.md), and [the gallery](gallery.md)
- [Adapters: keep the callers of another system](adapters.md)
- [The Logical English reference](../reference/language.md)
- The DMN specification: https://www.omg.org/dmn/
- The DMN TCK: https://github.com/dmn-tck/tck
- The Benefit Decision Toolkit: https://github.com/CodeForPhilly/benefit-decision-toolkit
- RONL examples: https://github.com/sgort/linked-data-explorer

DMN is a trademark of the Object Management Group. The names Drools, Kogito,
KIE Server and Camunda belong to their owners. The owners of these names,
and the authors of the models, did not take part in this work.
