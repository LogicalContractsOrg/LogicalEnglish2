# DMN and Logical English

*Kind: migration guide · Audience: DMN modellers and developers (Camunda, Drools and Kogito, the DMN TCK) · Status: current (checked 2026-12-08)*

This guide is for modellers and developers who know Decision Model and
Notation (DMN) and FEEL and want to read, run or keep their decision models
in Logical English (LE). The DMN translator writes a model as an LE program,
its *twin*, in which a `decisionTable` stays a table with its hit policy and
the test cases of a DMN Technology Compatibility Kit (TCK) test file become
scenarios. An exporter goes the other way, and an adapter lets Kogito, KIE
Server and Camunda clients call the twin. The words *twin*, *ledger*,
*residue block* and *pending answer* are defined in [the ideas you will
meet](index.md#the-ideas-you-will-meet); what the translator leaves out is
in [What is not translated](#what-is-not-translated).

## Contents

- [At a glance](#at-a-glance)
- [A small example](#a-small-example)
- [Try it](#try-it)
- [How DMN maps to Logical English](#how-dmn-maps-to-logical-english)
- [Null and the hit policies](#null-and-the-hit-policies)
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
| Reads | a DMN 1.1 to 1.6 model: a `.dmn` file, or an `.xml` file whose root is `definitions` in a DMN namespace; alone, or in a zip file with the models it imports and its TCK test files. This includes the STTR files of the Dutch Environment and Planning Act (*Omgevingswet*): DMN models in the profile *Standaard Toepasbare Regels*, whose inputs carry the question put to the citizen (`vraagTekst`) |
| Writes | one LE program per model, with the model unchanged in `sources/` and a ledger of what each decision became |
| Back to DMN | **File ▸ Export to Another System… ▸ DMN**: a DMN 1.6 model, and the program's scenarios as a TCK test file |
| Adapter | answers the REST calls of Kogito, KIE Server, Camunda 7 and Camunda 8 from the twins |
| Needs | nothing outside Logical English 2 to translate a model. The checks used Java 21 with Apache KIE Drools 10.2.0 and Camunda 7.23's DMN engine |
| Checked against | the TCK's expected results, the Benefit Decision Toolkit's tests, and Drools or Camunda on generated cases |
| Result | all 765 expected answers of the 83 published twins (October 2026; reproduced again on 7 December 2026); compliance level 3 of the TCK in part. See [How the translation was checked](#how-the-translation-was-checked) |
| Twins | `examples/migration/dmn/`: `tck/`, `ronl/`, `bdt/`, `clients/` |
| Licence of the twins | that of each model: Apache-2.0 (TCK, client examples), MIT (Benefit Decision Toolkit), EUPL-1.2 (RONL) |

## A small example

Model `0002-input-data-number` of the TCK's compliance level 2 has one
`inputData`, *Monthly Salary*, and one `decision`, *Yearly Salary*, whose
logic is a `literalExpression`. Its DMN elements, without the `definitions`
element around them and the `DMNDI` diagram after them:

<!-- from: examples/migration/dmn/tck/0002_input_data_number/sources/0002-input-data-number.dmn lines 3-14 -->
```xml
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
```

The model's test file has one test case: a *Monthly Salary* of 10000
expects a *Yearly Salary* of 120000. The twin, without its first ten lines
(a header comment and a disclaimer):

<!-- from: examples/migration/dmn/tck/0002_input_data_number/0002_input_data_number.le lines 11-30 -->
```le
the target language is: prolog.

the functions are:
    the monthly salary is *a number*.
    the yearly salary is *a number*.

the knowledge base n0002_input_data_number includes:

the text of the_model is at "sources/0002-input-data-number.dmn".

rule yearly_salary_1 with provenance the model at decision Yearly Salary:
the yearly salary is a number N if
    N = 12 * the monthly salary.

scenario t001 is, as stated in "0002-input-data-number-test-01.xml" at "test case 001 (Testing valid input)":
    the monthly salary is 10000.
    q_d_yearly_salary expects answers ["the yearly salary is 120000"].

query q_d_yearly_salary is:
    the yearly salary is which number.
```

What the translator made of each part:

1. The input and the decision are *functions*: sentence patterns (LE calls
   them *templates*) whose last argument, after `is`, is a value, typed by
   the `typeRef`. A rule can then use `the monthly salary` as a value inside
   a formula, as FEEL does ([language reference
   §2.4](../reference/language.md#sec-2.4)). The names are lower-cased (see
   [Names](#names)).
2. The `literalExpression` became one rule, labelled `yearly_salary_1`.
   Every explanation that uses the rule cites its provenance, *the model at
   decision Yearly Salary*, and `the text of the_model` points at the
   original file.
3. The test case became a *scenario*: the facts of one case, each citing the
   test file and the test case, and the answer expected of the decision's
   *query*. There is one query per decision, named `q_d_` and the decision's
   name.
4. The `informationRequirement` is implicit: a rule requires the values its
   conditions read.

The query `q_d_yearly_salary` on scenario `t001` answers *the yearly salary
is 120000*. Its explanation, in outline (the editor shows the same steps as
a tree):

```
the yearly salary is 120000                     (rule yearly_salary_1, the model at decision Yearly Salary)
    the monthly salary is 10000, as stated in "0002-input-data-number-test-01.xml" at test case 001 Testing valid input
    120000 = 12*10000
```

### A second example: 0004-simpletable-U, hit policy U

The TCK's `0004-simpletable-U` decides a loan approval with a decision table
of hit policy UNIQUE. As a modeller shows it (the 135 lines of XML are in
[`0004-simpletable-U.dmn`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/examples/migration/dmn/tck/0004_simpletable_u/sources/0004-simpletable-U.dmn)):

| U | Age (number) | RiskCategory (string) | isAffordable (boolean) | Approval Status (string) |
|---|---|---|---|---|
| | | `"High", "Low", "Medium"` | | `"Approved", "Declined"` |
| 1 | `>=18` | `"Medium","Low"` | `true` | `"Approved"` |
| 2 | `<18` | `"Medium","Low"` | `true` | `"Declined"` |
| 3 | `-` | `"High"` | `true` | `"Declined"` |
| 4 | `-` | `-` | `false` | `"Declined"` |

The twin, without its first ten lines:

<!-- from: examples/migration/dmn/tck/0004_simpletable_u/0004_simpletable_u.le lines 11-64 -->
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

the table approval_status is, with unique match, with provenance the model at decision Approval Status:
    age   | risk category     | is_affordable | value
    >= 18 | "Medium" or "Low" | true          | "Approved"
    < 18  | "Medium" or "Low" | true          | "Declined"
    any   | "High"            | true          | "Declined"
    any   | any               | false         | "Declined"

the knowledge base n0004_simpletable_u includes:

the text of the_model is at "sources/0004-simpletable-U.dmn".

rule approval_status_1 with provenance the model at decision Approval Status:
the risk category or null is the risk category.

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

1. The LE table keeps the rows, the cells and the hit policy (`with unique
   match`); a `-` cell is `any`, and a list of strings is joined with `or`
   ([language reference §17.3](../reference/language.md#sec-17.3)).
2. The table is the logic of a template, `the approval status for … is …
   under table approval_status`, which the decision's rule reads with the
   decision's inputs.
3. The *RiskCategory* column is read through `the risk category or null`,
   so that row 4 also matches when *RiskCategory* is null, as in DMN. The
   *Age* column is read plainly, which is why the ledger marks this table
   *approximated* (see [Null and the hit policies](#null-and-the-hit-policies)).
4. `isAffordable` became `is_affordable` (see [Names](#names)).

On scenario `t002` the answer is *the approval status is Declined*, and the
explanation names the row:

```
the approval status is Declined                 (rule approval_status_3, the model at decision Approval Status)
    the is affordable is true, as stated in "0004-simpletable-U-test-01.xml" at test case 002
    the risk category or null is Medium, as stated in the model at decision Approval Status
        the risk category is Medium, as stated in "0004-simpletable-U-test-01.xml" at test case 002
    the age is 17, as stated in "0004-simpletable-U-test-01.xml" at test case 002
    the approval status for 17 and Medium and true is Declined under table approval status
        row 2 of table approval status
```

An explanation writes the words of a template and the name of a table with
spaces where the program has underscores (`is affordable`, `approval
status`).

The test files of both models are in the TCK repository, at the commit the
twins were built from:
[`0002-input-data-number-test-01.xml`](https://github.com/dmn-tck/tck/blob/1e349176e5ae689d924a2a2c7a8df25c220d8b07/TestCases/compliance-level-2/0002-input-data-number/0002-input-data-number-test-01.xml)
and
[`0004-simpletable-U-test-01.xml`](https://github.com/dmn-tck/tck/blob/1e349176e5ae689d924a2a2c7a8df25c220d8b07/TestCases/compliance-level-2/0004-simpletable-U/0004-simpletable-U-test-01.xml).

## Try it

On the hosted service the translators are available to every signed-in
visitor (see [the sign-in](index.md#the-ideas-you-will-meet)). The editor is
at `https://le2.logicalcontracts.com/editor/index.html`.

To run the decision table above:

1. Open
   [`https://le2.logicalcontracts.com/editor/index.html?example=migration/dmn/tck/0004_simpletable_u/0004_simpletable_u`](https://le2.logicalcontracts.com/editor/index.html?example=migration/dmn/tck/0004_simpletable_u/0004_simpletable_u),
   or select **File ▸ Open example from server…** in the editor and choose
   `migration/dmn/tck/0004_simpletable_u`.
2. In the **Query** tab, select the scenario `t002` and the query
   `q_d_approval_status` (see [Running queries](../guide/editor.md#running-queries)).
3. Click **Query**. The answer is *the approval status is Declined*.
4. Click the answer to see its explanation.
5. Select **File ▸ Show the Original…** to see the DMN file next to the
   twin.

To translate one of your own models:

1. Select **File ▸ Open…** (or **File ▸ Import from Another System…**).
2. Select the `.dmn` file. For scenarios from its TCK test files (every
   `*-test-*.xml` next to the model counts), or for the models it imports,
   select a zip file that holds them all.
3. Read the note the editor shows with the program. For the model above it
   reads "0002-input-data-number.dmn: 1 ledger elements encoded, 0
   approximated, 0 residue; 0 writer errors; the test file's cases: 1 pass,
   0 fail, 0 errors."
4. Query and explain as above.

On your own installation, the scenarios of a twin run from the command line
in the root of the repository:

```sh
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/dmn/tck/0004_simpletable_u/0004_simpletable_u.le', R), print_test_result(R), halt."
```

A twin of an STTR model also gets a *view* that puts its questions one at a
time, as the Dutch government's permit portal (the *Omgevingsloket*) does.
Open `migration/dmn/ronl/decision_105946` as in step 1, then select **Misc ▸
Open Executive View**, which runs the program for its users without its
text (see [the executive view](../guide/executive-view.md)).

## How DMN maps to Logical English

The table follows the elements of the DMN metamodel, then FEEL. The
semantics of null and of each hit policy are in the next section.

| DMN | Logical English | Note |
|---|---|---|
| `inputData` | a function with no argument: `the age is *a number*.` | typed by its `typeRef`: number, text, truth value, date |
| `decision` with one value | a function, and rules that conclude it, each labelled and citing the decision: `rule yearly_salary_1 with provenance the model at decision Yearly Salary:` | |
| `itemDefinition` with `itemComponent`s | one function per component: `the rate of the approval is *a text*.` | |
| a collection (`isCollection`, a list value) | one fact per element, and `the … are listed`; the arguments of a structured element are named after its components: `the bereken isolatie opties include *a delta r* with *an extra dikte mm* with …` | `are listed` keeps an empty list distinct from null |
| `decisionTable` whose input expressions are names, whose input entries are literals, comparisons with a number, numeric ranges, lists of literals, `not(…)` or `-`, and whose output entries are literals | an LE decision table with its hit policy | |
| `decisionTable` with any other entry (an expression that reads another name, a function call, a computed output) | one rule per row: for F, P and A a chain of `otherwise`; for U, C, R and O one rule per row, every matching row giving an answer; for C+, C#, C< and C> an aggregate over the rows | U is not checked for overlapping rows here |
| `defaultOutputEntry` | the value where no row matches, as the last `otherwise` | |
| `literalExpression` | one rule per alternative of the value; arithmetic stays arithmetic: `N = the principal of the loan * the rate of the loan / 12` | |
| `literalExpression` of type boolean | rules concluding *true* and rules concluding *false* | see [Null and the hit policies](#null-and-the-hit-policies) |
| `x = null`, `x != null` | `it is not the case that the x is a value`, `the x is a value` | |
| `context` evaluated on the model's own inputs | each entry a function of the twin, in scope for the next; the result entry is the decision's logic | |
| `context` used inside another expression | its entries, bound in the rules that use them | a `context` without a result entry is a structure |
| `businessKnowledgeModel` and its `invocation` | a function with arguments: `the pmt of *a value* and … is *a value*` | a BKM with list or structure parameters is copied where it is invoked |
| `decisionService` invoked with the model's own inputs, and with one output decision | a function, `the <service> result is *a value*`, written once | |
| `decisionService` invoked with other values | its output decision copied where it is invoked, with its parameters bound to the arguments | |
| `import` | the imported model's `itemDefinition`s type the twin's values, and the `inputData` its services read become inputs of the twin; its BKMs and decision services are copied into the twin between the comments `BEGIN of inlined logic` and `END of inlined logic`, which name the model they come from | you can move such a block to a file of its own and include it in each program that uses it |
| FEEL `for`, `some`, `every`, a filter `L[…]`, `L[1]` | over a list's facts, or over the items of a list written in place | |
| FEEL built-in functions | the templates of `lib/text`, `lib/rounding`, `lib/temporal`, `lib/maths` and `lib/feel`: `decimal(x, 2)` is `the rounding of x to 2 decimals half even` | a null or a wrong argument gives null |
| `date("2020-01-01")`, `@"2020-01-01"`, years and months durations | LE dates; a duration is a number of months, `.years` and `.months` its parts | |
| `description`, a rule's `annotationEntry`, STTR's `conclusieToelichting` | a comment on the rule, or before the table | |
| STTR's `vraagTekst` | a view: `the facts are asked one at a time.`, with `the question for … is "…".` per input | |
| a TCK `testCase` | a scenario with the expected answers of its `resultNode`s | |

### Names

A DMN name becomes the words of a template, in lower case: `Monthly Salary`
is `the monthly salary`, and a camelCase name is split (`RiskCategory`, `the
risk category`). Punctuation and STTR's escapes of FEEL keywords (`_of`,
`_in`) go, and a number is joined to the word before it (`artikel_22_28`).
The articles *a* and *an* are dropped, because LE reads `a member` in a
condition as a new variable; a name that was only an article, such as the
input *A* of TCK model `0106-feel-ternary-logic`, becomes `value`. A word
that LE reserves (`if`, `unless`, `expects`, …) and the word *is* are joined
to the next word with an underscore (`is_affordable`), because LE reads the
first *is* of a sentence as the start of its value. When two names would
give the same words, the second gets a number word. The STTR models name
their rules with suffixes, such as `UR` (*uitvoeringsregel*, a question) and
`CR` (*conclusieregel*, a conclusion), which stay in the words, in lower
case.

## Null and the hit policies

A twin has no null value. A FEEL value that is null is, in the twin, a value
with no fact and no answer: the query for that decision has no answer, and
a condition that reads the value fails. The one place the word `null`
appears is `the … or null`, which the translator writes for a table column
that has `-` or `not(…)` cells. It is the input's value, or the text `null`
when the input has none, so that a `-` row still matches, as in DMN. A
column that also compares numbers (`>=18`, `[1..10]`) cannot be read that
way, because the text `null` cannot be compared with a number: it is read
plainly, and where its input is null the table has no answer, while DMN
matches its `-` rows. The ledger marks such a table *approximated*.

A boolean decision is written as rules concluding *true* and rules
concluding *false*, and has no answer where FEEL gives null. In
`0106-feel-ternary-logic`, the decision *DecisionAnd* is `A and B`:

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

The hit policies, for a table the twin keeps as a table:

| Hit policy | The twin | DMN |
|---|---|---|
| U | `with unique match`. When two rows match, the query stops with an error that names them (`unique match violated`) | an error, and the result is null |
| F | `with first match`: the first matching row | the same |
| P | `with first match`, the rows first put in the order of the `outputValues`; with several outputs, by the first output's order, then the second's | the same |
| A | `with first match` | the same value when the matching rows agree; an error when they do not. The ledger marks the table *approximated* |
| C, R, O | `with all matches`: one answer per matching row; O orders the rows as P does | one result, a list (in rule order for R, in output order for O) |
| C+, C#, C<, C> | the sum, count, minimum or maximum of the matching rows' outputs | the same |
| any, no row matching | the `defaultOutputEntry` if there is one, otherwise no answer | the default, otherwise null |

An expected list of a C, R or O decision is compared, in a scenario, with
the set of the query's answers: the order of R and O, and a value repeated
in the list, are not checked.

## Differences in meaning

- An expected list is compared as a set (see the previous section).
- C+ with no matching row answers 0; Drools 10.2.0 gives null. C# with no
  matching row answers 0 in both.
- FEEL numbers are decimals; LE computes in binary floating point. Where a
  rule needs exact decimal rounding, `lib/rounding` rounds on an exact
  fraction, so 2.675 to 2 decimals half up is 2.68.
- In a model saved by Camunda Modeler, an input entry that is itself a
  boolean expression (`date(dagVanAanvraag) <= date("2024-12-31")`) is the
  test in Camunda's engine, whatever the input's value, and the twin of such
  a model reads it the same way. Drools 10.2.0 compares the input with the
  expression's value instead (checked on a DMN 1.3 model on 8 December
  2026), and so does the twin of a model from any other modeller.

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

<a id="what-is-not-supported-yet"></a>
<a id="the-way-back-from-logical-english-to-dmn"></a>

## Back to DMN

**File ▸ Export to Another System… ▸ DMN** writes the program in the
editor's front tab as one DMN 1.6 model. At the end of the text, a comment
holds the program's scenarios as a TCK test file: save that part, without
the comment's first and last lines, as `<name>-test-01.xml` next to the
model. The export of the `0002` twin:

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

The names are the twin's, so a round trip does not give back the original
names: *Monthly Salary* comes back as `monthly salary`, and the exported
test file uses the new names. Each `decision` cites, in its `description`,
the line of the LE rule it comes from. Every rule becomes one branch of an
`if … then … else`, guarded by `!= null` for each value its conditions
read: the exporter's uniform way of saying that an LE condition on a value
with no answer fails, whatever FEEL would make of the expression.

| Logical English | DMN |
|---|---|
| a value that no rule concludes (`the age is *a number*`) | an `inputData`, typed by its noun |
| a sentence with no value that no rule concludes | a boolean `inputData` |
| a value that rules conclude | a `decision` whose rules, in order, are one `literalExpression`: `if <conditions of rule 1> then <value> else if … else null` |
| a sentence that rules conclude | a boolean `decision`: true when a rule applies, false otherwise |
| a list (`the children include *a name*`) | a list `inputData`, or a `decision` whose value is a list |
| a decision table | a `decisionTable` with its hit policy (`unique match` U, `first match` F, `all matches` C). A decision that only reads the table is the table; otherwise the table is a `businessKnowledgeModel` that the decision invokes |
| a template with arguments that rules conclude | a `businessKnowledgeModel` |
| `it is not the case that`, `or`, `otherwise`, comparisons, arithmetic | `not(…)`, `or`, `if … then … else`, comparisons, arithmetic |
| `the count`, `sum`, `min` or `max of each …` | `count(…)`, `sum(…)`, `min(…)`, `max(…)` |
| the templates of `lib/temporal`, `lib/rounding`, `lib/maths`, `lib/text` that FEEL has | FEEL's own functions: `date(…)`, `decimal(…)`, `years and months duration(…)`, `string join(…)` |
| a scenario | a TCK `testCase`, with every input given (null where the scenario says nothing). A query that expects no answer expects null (false for a sentence, `[]` for a list) |

Two readings change on the way out. LE reads a program under the closed
world assumption: a sentence that a scenario does not state is false. The
exported boolean `inputData` is therefore given as false where the scenario
says nothing, and a boolean decision is false when no rule applies, where
DMN would give null. And many LE programs are about one kind of thing at a
time, `the household income of *an applicant* is *an amount*`; a DMN model
evaluates one case, so the export makes that thing the case: the template
becomes `the household income of the applicant`, and each applicant of a
scenario becomes a `testCase` of its own
(`examples/regulatory/dmn_export/childcare_support.le` is written this way).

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
written next to each published twin (`<twin>.adapter_map.json`);
[Adapters](adapters.md) describes that file, the sign-in and the limits.
The adapter does not offer KIE Server's XML formats, Camunda's processes,
deployments and history, the matched rules of a decision table (Camunda 8
gets an empty list), or Kogito's tracing services.

## How the translation was checked

Each twin's scenarios hold the expected results of its model: the TCK's own
test cases, the Bruno requests (HTTP test files) of the Benefit Decision
Toolkit, or, for a model without tests, the answers of a DMN engine to
generated cases, one per table row, half of them leaving out the inputs that the row does not read. The engine was Apache KIE Drools
10.2.0, except for the RONL files, which were saved by Camunda Modeler
with content that Drools does not load (Java type names such as `integer`,
empty input entries, missing information requirements, process variables
read as inputs) and were answered by Camunda 7.23's DMN engine. The expected
results were fixed on 26 and 27 October 2026, and every published twin gave
every expected answer again in the run of the example suite of 7 December
2026.

The unit is the *expected answer*: one value of one decision in one test
case, a structured result counting once per component. The TCK's level 2
has 116 test cases with 126 `resultNode`s, which give 138 expected answers.

| Collection | Models | Expected results from | Expected answers reproduced |
|---|---|---|---|
| DMN TCK, compliance level 2 | 28 | the TCK's test cases | 138 of 138 |
| Benefit Decision Toolkit (Code for Philly, Philadelphia tax relief) | 37, of which 25 have tests | its Bruno requests | 195 of 195 |
| RONL (*Regels Overheid Nederland*, example models of Dutch government rules) | 16 | Camunda 7.23 (13 models), Drools 10.2.0 (3) | 399 of 399 |
| Kogito's Traffic Violation, Camunda's Dinner Decisions | 2 | Drools 10.2.0 and Camunda 7.23, on 13 cases: those of the examples' documentation and a few more | 33 of 33 |
| The Omgevingswet's *bruidsschat* (the STTR rules that the State handed over to the municipalities when the Omgevingswet took effect; July 2023 files), not published | 196 | Drools 10.2.0 | 6,364 of 6,364 |
| DMN TCK, compliance level 3, not published | 128 | the TCK's test cases | 1,745 of 3,559 (49%) |

Most of the 1,814 expected answers of level 3 that the twins do not give
use a construct of [What is not translated](#what-is-not-translated); times
and date-and-times alone account for about 700 test cases.

The other two directions:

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
  and the JSON reply was compared with it, one result per `resultNode`, so
  that a structure counts once. Of the 530 results, 526 were equal: all 126
  of the TCK, all 195 of the Benefit Decision Toolkit, all 26 of the client
  models, and 179 of the 183 of RONL. The four that differ are one decision
  of RONL's Heusdenpas model, for which Camunda answers a structure whose
  components are all null and the adapter answers null. In a separate
  demonstration, which is not published, Kogito's own README request, KIE
  Server's Java client, Camunda 8's Node.js client `@camunda8/sdk` (with and
  without OAuth) and Camunda 7's REST calls ran unchanged but for the
  address, and their 26 results were those of Drools and Camunda on the
  original models.

The translator's README describes the scripts, the engines used as oracles
and how to run them: [`migration/dmn/README.md`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/dmn/README.md).

## The published twins

`examples/migration/dmn/` holds 83 twins, each with its model in
`sources/`, its ledger and its adapter mapping file:

- `tck/`: the 28 models of compliance level 2 of the DMN TCK (Apache-2.0).
- `ronl/`: 16 RONL models from `sgort/linked-data-explorer`. These models
  and their twins are under the European Union Public Licence 1.2
  (EUPL-1.2), not under the Apache License of Logical English.
- `bdt/`: the 37 models of the Benefit Decision Toolkit (MIT).
- `clients/`: Traffic Violation, the model of Kogito's example, and Dinner
  Decisions, the model of Camunda's example (Apache-2.0).

The README of each folder gives the copyright and licence of its models. The
RONL and Benefit Decision Toolkit models are the work of their authors, not
the official texts of the rules they describe. The hand-written program
used to check the export is `examples/regulatory/dmn_export/childcare_support.le`.

## See also

- [Other systems: importing and exporting](index.md), and [the gallery](gallery.md)
- [Adapters: keep the callers of another system](adapters.md)
- [The editor](../guide/editor.md) and [the Logical English reference](../reference/language.md)
- The DMN specification: https://www.omg.org/dmn/
- The DMN TCK: https://github.com/dmn-tck/tck
- The Benefit Decision Toolkit: https://github.com/CodeForPhilly/benefit-decision-toolkit
- RONL examples: https://github.com/sgort/linked-data-explorer

DMN is a trademark of the Object Management Group. The names Drools, Kogito,
KIE Server and Camunda belong to their owners. The owners of these names,
and the authors of the models, did not take part in this work.
