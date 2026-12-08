# Oracle Intelligent Advisor and Logical English

*Kind: migration guide · Audience: Oracle Intelligent Advisor rule authors and consultants (Policy Modeling, Intelligent Advisor Hub) · Status: current (checked 2026-12-08)*

This guide is for you if you write or maintain Oracle Intelligent Advisor (OIA)
projects, formerly Oracle Policy Automation, and want to read, run or keep your
rules in Logical English (LE). You open a project in the LE editor and get a
Logical English program, its *twin*, that keeps the words of your Word rule
documents: each rule cites the document and the paragraph it comes from, each
rule table becomes a table or a chain of `otherwise` alternatives, each Excel
test case becomes a *scenario* with the values that the test expects, and the
interview becomes a question-by-question screen. The translation goes one way:
nothing writes an OIA project back. An adapter lets the applications that call
your Determinations Server call the twin instead. The words *twin*, *ledger*,
*residue block* and *pending* are defined in [the ideas you will
meet](index.md#the-ideas-you-will-meet); what the translator leaves out is in
[What is not translated](#what-is-not-translated).

## Contents

- [At a glance](#at-a-glance)
- [A small example](#a-small-example)
- [Try it](#try-it)
- [How OIA maps to Logical English](#how-oia-maps-to-logical-english)
- [Differences in meaning](#differences-in-meaning)
- [What is not translated](#what-is-not-translated)
- [The OIA adapter](#the-oia-adapter)
- [How the translation was checked](#how-the-translation-was-checked)
- [The published twins](#the-published-twins)
- [See also](#see-also)

## At a glance

| | |
|---|---|
| Reads | a Word rule document (`.docx`); rule text (`.ruletxt`); a decision service or a flow exported from Intelligent Advisor Hub as JSON; a compiled rule document (`bin/<Document>.docx.xgen`); a deployed `rulebase.xml`, with its `rulebase.stxt` if you have it; or a zip of a Policy Modeling project folder or of a deployed rulebase |
| Writes | a Logical English program with templates, rules that cite their Word document and paragraph, tables, scenarios, queries and an interview view; its ledger; the paragraphs of your rule documents in `sources/` |
| Back to OIA | none |
| Adapter | answers decision services, Batch Assess and SOAP Assess calls, and the Hub's sign-in, from the twin ([The OIA adapter](#the-oia-adapter)) |
| Needs | nothing outside Logical English 2, except Python 3 with the `openpyxl` package on the server to read Excel test files |
| Checked against | the projects' own Excel test cases where they have them; Oracle's two published Assess exchanges for one project; for the others, cases whose expected values were worked out without the twin (an evaluator of the OIA rules, or a separate model of them). Oracle's engine was not run |
| Result | 953 of the 954 expected values of 15 projects agree, and the other one is pending (8 December 2026). See [How the translation was checked](#how-the-translation-was-checked) |
| Twins | the 15 projects' twins are private; `examples/migration/oia/miniature/` is published |
| Licence of the twins | the miniature: Apache-2.0 |

## A small example

The example is a project that we wrote for this guide in the format of a
Policy Modeling project: the Concession Bus Pass. It is not taken from Oracle's
products, documentation or customers. Its rule document has two rules. In
Word, with the Policy Modeling styles, the first rule reads:

> **the applicant is eligible for a concession bus pass if**<br>
> &nbsp;&nbsp;&nbsp;&nbsp;the applicant lives in the city and<br>
> &nbsp;&nbsp;&nbsp;&nbsp;any<br>
> &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;the applicant's age >= 65 or<br>
> &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;the applicant is registered disabled

The second is a rule table for the fee:

| the annual pass fee | |
|---|---|
| 0 | the applicant is eligible for a concession bus pass and the applicant is registered disabled |
| 20 | the applicant is eligible for a concession bus pass |
| 60 | otherwise |

The same paragraphs, with their style names, are in
[`Concession Bus Pass Rules.ruletxt`](../../../examples/migration/oia/miniature/sources/Rules/Concession%20Bus%20Pass%20Rules.ruletxt).
The data model, `projectDataModel.xml`, declares five attributes of the global
entity:

| Attribute text | Name | Type |
|---|---|---|
| the applicant is eligible for a concession bus pass | `eligible` | boolean |
| the applicant lives in the city | `lives_in_city` | boolean |
| the applicant's age | `age` | number |
| the applicant is registered disabled | `registered_disabled` | boolean |
| the annual pass fee | `annual_fee` | currency |

The Excel test file, `Concession Bus Pass Tests.xlsx`, has five test cases on
its sheet *Test Cases*. The last two columns are the expected values:

| Test Case | lives in the city | age | registered disabled | eligible | annual pass fee |
|---|---|---|---|---|---|
| aged_70_in_city | TRUE | 70 | FALSE | TRUE | 20 |
| disabled_in_city | TRUE | 40 | TRUE | TRUE | 0 |
| aged_70_outside_city | FALSE | 70 | FALSE | FALSE | 60 |
| aged_30_in_city | TRUE | 30 | FALSE | FALSE | 60 |
| disabled_outside_city | FALSE | 40 | TRUE | FALSE | 60 |

Oracle's engine was not available to us, so these expected values were worked
out by hand from the rules. The twin that the translator writes, without its
first twelve lines (a header comment and a disclaimer):

<!-- from: examples/migration/oia/miniature/concession_bus_pass.le lines 13-89 -->
```le
the target language is: prolog.

the templates are:
    the applicant is eligible for a concession bus pass.
    the annual pass fee is *a fee*.
    the applicant lives in the city; scenario element.
    the applicant's age is *a number*; scenario element.
    the applicant is registered disabled; scenario element.

the knowledge base concession_bus_pass includes:

the text of "Concession Bus Pass Rules.docx" is at "sources/concession_bus_pass_rules.txt".

rule concession_bus_pass_rules_r1 with provenance "Concession Bus Pass Rules.docx",
        confer "the applicant is eligible for a concession bus pass if":
the applicant is eligible for a concession bus pass if
    the applicant lives in the city
    and the applicant's age is a number N
        and N >= 65
        or the applicant is registered disabled.

rule concession_bus_pass_rules_r2 with provenance "Concession Bus Pass Rules.docx",
        confer "the annual pass fee | 0 | the applicant is eligible for a concession bus pass and | the applicant is registered disabled | 20 | the applicant is eligible for a concession bus pass | 60 | otherwise":
the annual pass fee is a fee if
    the applicant is eligible for a concession bus pass
    and the applicant is registered disabled
    and the fee is equal to 0
    otherwise the applicant is eligible for a concession bus pass
    and the fee is equal to 20
    otherwise the fee is equal to 60.

scenario concession_bus_pass_tests_aged_70_in_city is, as stated in "Concession Bus Pass Tests.xlsx" at test case aged_70_in_city:
    the applicant lives in the city.
    the applicant's age is 70.
    q_annual_pass_fee expects answers ["the annual pass fee is 20"].
    q_applicant_eligible_for_concession_bus_pass expects answers ["the applicant is eligible for a concession bus pass"].

scenario concession_bus_pass_tests_disabled_in_city is, as stated in "Concession Bus Pass Tests.xlsx" at test case disabled_in_city:
    the applicant is registered disabled.
    the applicant lives in the city.
    the applicant's age is 40.
    q_annual_pass_fee expects answers ["the annual pass fee is 0"].
    q_applicant_eligible_for_concession_bus_pass expects answers ["the applicant is eligible for a concession bus pass"].

scenario concession_bus_pass_tests_aged_70_outside_city is, as stated in "Concession Bus Pass Tests.xlsx" at test case aged_70_outside_city:
    the applicant's age is 70.
    q_annual_pass_fee expects answers ["the annual pass fee is 60"].
    q_applicant_eligible_for_concession_bus_pass expects answers [].

scenario concession_bus_pass_tests_aged_30_in_city is, as stated in "Concession Bus Pass Tests.xlsx" at test case aged_30_in_city:
    the applicant lives in the city.
    the applicant's age is 30.
    q_annual_pass_fee expects answers ["the annual pass fee is 60"].
    q_applicant_eligible_for_concession_bus_pass expects answers [].

scenario concession_bus_pass_tests_disabled_outside_city is, as stated in "Concession Bus Pass Tests.xlsx" at test case disabled_outside_city:
    the applicant is registered disabled.
    the applicant's age is 40.
    q_annual_pass_fee expects answers ["the annual pass fee is 60"].
    q_applicant_eligible_for_concession_bus_pass expects answers [].

query q_annual_pass_fee is:
    the annual pass fee is which fee.

query q_applicant_eligible_for_concession_bus_pass is:
    the applicant is eligible for a concession bus pass.

the view interview is:
    the title is "Concession Bus Pass".
    the facts about "the case" are
        the applicant lives in the city,
        the applicant's age is a number,
        the applicant is registered disabled.
    the facts are asked one at a time.
    the result is the answer to query q_annual_pass_fee.
    the result shows its reasons.
    the result can be flipped.
```

What the translator made of each part:

1. Each attribute became a *template*, a sentence pattern with a place for
   each value. A boolean attribute is a sentence with no place; a number or
   currency attribute has a place for its value, named after the attribute's
   last word (`*a fee*`). The attributes that no rule concludes are the
   inputs of the case, marked `; scenario element`.
2. The first rule kept its words and its levels. The `any` group became the
   two indented lines under `the applicant's age is a number N`: the `or`
   line is an alternative to that line, so the rule reads "lives in the city,
   and either 65 or older or registered disabled" ([language reference
   §4](../reference/language.md#sec-4)). The comparison `>= 65` needs the age
   as a value, which is what `is a number N` gives it.
3. Each rule has a label and cites its document. The `confer` quotation is
   checked against the paragraphs of the document in
   `sources/concession_bus_pass_rules.txt`, and an explanation that uses the
   rule shows a § badge that opens the paragraph.
4. The rule table became a chain of `otherwise` alternatives, tried from the
   top, because its cells are conditions rather than values
   ([§17.2](../reference/language.md#sec-17.2)). The last row, `otherwise`,
   is the last alternative.
5. Each Excel test case became a scenario that cites the test file and the
   test case. An input that is FALSE is not stated: a sentence that no
   scenario states is false. An expected FALSE becomes `expects answers []`,
   no answer.
6. The interview became a *view* that asks for the three inputs one at a
   time, and shows the fee with its reasons ([LE Views](../tutorials/views.md)).

The query `q_annual_pass_fee` on the scenario of test case `aged_70_in_city`
answers *the annual pass fee is 20*. Its explanation, in outline (the editor
shows the same steps as a tree):

```
the annual pass fee is 20                                (rule concession_bus_pass_rules_r2, "Concession Bus Pass Rules.docx")
    it is not the case that the applicant is eligible for a concession bus pass and the applicant is registered disabled
        the applicant is eligible for a concession bus pass and the applicant is registered disabled   (not proved)
            the applicant is registered disabled         (not proved)
    the applicant is eligible for a concession bus pass  (rule concession_bus_pass_rules_r1, "Concession Bus Pass Rules.docx")
        the applicant lives in the city
        the applicant's age is 70, as stated in "Concession Bus Pass Tests.xlsx" at test case aged_70_in_city
        70 is greater than or equal to 65
    20 is equal to 20
```

The first row of the table does not apply, because the applicant is not
registered disabled, and the second row does.

## Try it

On the hosted service the translators are available to every signed-in
visitor (see [the sign-in](index.md#the-ideas-you-will-meet)). To run the
example:

1. Open
   [`https://le2.logicalcontracts.com/editor/index.html?example=migration/oia/miniature/concession_bus_pass`](https://le2.logicalcontracts.com/editor/index.html?example=migration/oia/miniature/concession_bus_pass),
   or select **File ▸ Open example from server…** in the editor and choose
   `migration/oia/miniature/concession_bus_pass`.
2. In the **Query** tab, select the scenario
   `concession_bus_pass_tests_aged_70_in_city` and the query
   `q_annual_pass_fee` (see [Running queries](../guide/editor.md#running-queries)).
3. Click **Query**. The answer is *the annual pass fee is 20*.
4. Click the answer to see its explanation.
5. Select **Misc ▸ Run the Program's Tests…** to run the five test cases.
6. Select **Misc ▸ Open Executive View** to answer the interview, which runs
   the program for its users without its text (see [the executive
   view](../guide/executive-view.md)).

To translate one of your own projects:

1. Select **File ▸ Open…** (or **File ▸ Import from Another System…**).
2. Select one of the files of [At a glance](#at-a-glance). To include the
   data model and the Excel test cases, select a zip of the project folder:
   the `.xprj` file, the `Rules` folder, `bin` if the project was built,
   `projectDataModel.xml`, the Excel test files and `testResults.xml`. The zip
   can hold the folder or its contents.
3. Read the note that the editor shows below the menu bar. For the example,
   zipped, it reads "ledger: 8 encoded, 0 approximated, 0 residue (TODO in
   the program)", "5 scenario(s) from the project's test files" and "the
   scenarios run: 10 pass, 0 fail, 0 error". The note also says when the
   server could not read the Excel test files or a rule document, and when a
   rulebase came without its `rulebase.stxt`.
4. Query and explain as above. **File ▸ Show the Ledger…** shows what each
   attribute, rule and test file became, and **File ▸ Show the Original…**
   lists the files in `sources/`.

The translator reads a built project from its `.xgen` files, which Policy
Modeling has checked, and a project that was never built from its Word
documents; both readings give the same rules (see [How the translation was
checked](#how-the-translation-was-checked)). The program takes its name from
the `.xprj` file, the folder or the file you opened: `Synthetic
Rules.docx.xgen` opens as `synthetic_rules.le`. The server keeps your upload
and its translation for one day; select **File ▸ Save As…** to keep the
program.

On your own installation, the scenarios of the example run from the command
line in the root of the repository:

```sh
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/oia/miniature/concession_bus_pass.le', R), print_test_result(R), halt."
```

## How OIA maps to Logical English

The table follows the parts of a Policy Modeling project: the data model, the
rule documents, the functions, entities, and the tests.

| OIA | Logical English | Note |
|---|---|---|
| a boolean attribute of the global entity | a template with no place: `the applicant lives in the city.` | `; opposite:` with your negative form when a rule concludes the attribute false; `; scenario element` when no rule concludes it |
| a value attribute (number, currency, text, date) | a template with a place for the value: `the annual pass fee is *a fee*.` | `the value of …` in front when the text starts with a word that starts an LE section (`the value of the contract price is *a price*`) |
| a role of the global entity ("the Father", "the claim") | a typed place in the templates that mention it, and a named constant for the one individual of the case | see [Roles of the global entity](#roles-of-the-global-entity) |
| a conclusion with its conditions | a labelled rule that cites its document and paragraph: `rule … with provenance "Rules.docx", confer "…":` | |
| levels, `and`, `or`, `any`, `all` | conditions indented as the Word levels are | |
| the automatic *otherwise false* | nothing: a sentence that no rule concludes is false | |
| `not` | `it is not the case that …` | approximated |
| a value conclusion, `the fee = the price * 0.07` | arithmetic on the values: `the price is a price P and F = P * 7 / 100` | decimal constants as fractions |
| `otherwise <value>` | an `otherwise` alternative | |
| a rule table whose cells are all attribute = constant | a decision table `with first match`; the `Else` row is an `any` row | see [Rule tables](#rule-tables) |
| a rule table with conditions or expressions in its cells | a chain of `otherwise` alternatives, in the order of the rows | |
| a citation before a line (`[s 6]`) | a comment above the rule: `% cites: s 6; s 9` | |
| `AddDays`, `AddMonths`, `AddYears`, `DayDifference`, `YearDifference` | the `temporal` library, copied beside the twin: `a later date L is 3 calendar months after the date` | |
| `CurrentDate()` | an input of the case: `the current date is *a date*; scenario element.` | approximated |
| `+` on text, `Text()`, `Contains`, `StartsWith`, `EndsWith`, `Length` | the `text` library (`the joining of [...] is ...`) and LE's own `starts with` | |
| `Minimum`, `Maximum`, `Round`, `Trunc`, a power, a modulo | the `maths` and `rounding` libraries, and LE's `the minimum of … and … is …` | |
| `known(x)`, `unknown(x)`, `X = null`, `is currently known` | for a value, `x is a value` or its negation; for a boolean, the sentence or its opposite, or the negation of both | approximated |
| `uncertain(x)` | a template, `it is uncertain whether x`, which a test case states as a fact | approximated |
| an `Error("…")` or `Warning("…")` event | a rule `the rulebase raises the error "…" if …` | |
| an entity that the case lists, and its containment relationship | an instance template named after the relationship: `*a child* is one of the claimant's children` | see [Entities](#entities) |
| an entity attribute | a template with a place for the instance: `*a child* is a teenager` | |
| `InstanceCount`, `InstanceSum`, `InstanceCountIf`, `InstanceMinimum`, `InstanceMaximum` | an aggregate: `N is the count of each P such that P is one of the payments and …` | |
| `Exists`, `ForAll` | a condition on some instance; `for all cases in which … it is the case that …` | |
| a rule table that infers entity instances | a rule whose rows are alternatives, each matching row adding an instance, and a query that lists them | |
| an Excel test case | a scenario `as stated in "Tests.xlsx" at test case …`, with the inputs as facts and the expected values as `expects answers` | an expected FALSE, `(unknown)` or `(uncertain)` expects no answer |
| a logged SOAP Assess request with its response | a scenario, in the same way | |
| no test files | scenarios from the analysis of the rules | see [Projects without test cases](#projects-without-test-cases) |
| the interview | a view that asks for the inputs one at a time and shows the top conclusion | the questions of your `rulebase.stxt` are kept |
| a rule that the translator cannot map | a residue block that holds the rule's XML | see [What is not translated](#what-is-not-translated) |

### Words

The translator keeps each sentence as you wrote it, and changes only what
Logical English cannot read. It removes punctuation; `%` becomes `percent` and
`/` becomes `or`; and a word that Logical English reserves is replaced, so that
`if` becomes `in case` (likewise `unless`, `either`, `otherwise`, `only if`,
`any of` and `all of`). Typing errors stay, and so do the Word headings that
Policy Modeling compiled as conclusions without conditions: they become facts.
The translator does not read lines in the `Comment` styles, as Policy Modeling
does not.

### Roles of the global entity

The rules about one case often name the people and things in it: "the
Father", "the Child", "the claim". Policy Modeling's parse of each sentence
gives its subject, and when one phrase is the subject of two or more
attributes, the translator makes it a *role*: each template that mentions it
gets a place whose type is the role, and a named constant
([§2.3](../reference/language.md#sec-2.3)) says which individual of the case
the role is, so the rules still read as you wrote them:

```le
the constants are:
    the Father is "the Father".
```

A sentence that a rule concludes in its negative form, and a sentence that
would read like another role's once the role is a place, keep their words.
The translator finds roles only in `.xgen` documents, because a rulebase's
`.stxt` file does not carry Policy Modeling's parse.

### Rule tables

A table whose cells are all attribute = constant keeps its shape. It is named
after what it concludes, and its columns after the attributes it tests and
concludes:

```le
the table notification_type_table is, with first match, with provenance "rulebase.xml":
    row  | branch id | country match flag | business event type    | notification type
    r1   | 20        | "Y"                | "CHARGE_CLFEE"         | "Alert"
```

A rule that reads it says `table notification_type_table for … gives …`
([§17.3](../reference/language.md#sec-17.3)). A table with conditions, sums or
other expressions in its cells becomes a chain of `otherwise` alternatives, as
in the example.

### Entities

Each attribute of an entity becomes a template with a place for the instance,
and a rule about it applies to each instance:

```
a child is a teenager if the child is one of the claimant's children and the age of the child is a number N and N >= 13 and N <= 19
```

An instance is named by its identifying attribute, or by its identifier in the
case if it has none. When the rules infer each instance from the one before
it, as Oracle's *Loan Advisor* infers each monthly payment from the last, the
twin walks the chain from the first instance and remembers each step: the
schedule of 361 payments of that project takes 5 to 8 seconds.

### Projects without test cases

A project without Excel test files gets its scenarios from the analysis of its
rules. For each goal (a conclusion that no other rule reads), the translator
writes one scenario for each way the rules can reach it, and one for each near
miss, in which one input changes so that one condition fails. The expected
values of those scenarios are not computed by the twin: an evaluator of the OIA
rules computes them, with OIA's three-valued reading and decimal arithmetic.
Such a scenario says `as stated in the analysis of the rules`.

## Differences in meaning

OIA reasons with three values; a twin reasons with two. An attribute that
nobody answered is *unknown* in OIA, and so is a conclusion that cannot be
decided without it. In the twin an input that the case does not state is
false, and a conclusion that cannot be proved has no answer. If the example is
given a case in which the applicant lives in the city, is not registered
disabled, and has no age, OIA leaves the eligibility unknown and the fee
unknown, because the second row of the rule table cannot be decided. The twin
answers that the applicant is not eligible and that the fee is 60.

The ledger marks *approximated* each rule whose meaning this can change: rules
with `not`, not-equals, `known` and `unknown`, `uncertain`, and the current
date. In the 15 projects of [How the translation was
checked](#how-the-translation-was-checked), the difference changes one
expected value. Test case 5 of `Witholding_Amount.xlsx` in the GST at
Settlement project leaves the "between associates" questions unanswered and
expects no amount: in the words of the test's own note, it "will not fall
through rule table to hit general case because of uncertain state". The twin
goes on to the `Else` row and answers 91000. That expected value is kept in
its scenario as a comment, marked *pending* with this reason, and counted on
its own line in the ledger. In a project of your own, such a test case fails,
and the ledger's list of test results shows the expected and the actual
value.

`uncertain(x)` cannot be concluded by a rule in the twin: a test case has to
state it. And OIA's arithmetic is decimal, while Logical English computes in
binary floating point; an expected number with decimals is matched by an
answer that rounds to it at that many decimals, as OIA compares currencies.

## What is not translated

A rule that uses one of the following is copied into the twin as a residue
block, with the rule's XML, and the ledger counts it as *residue*:

- temporal reasoning beyond the current date: change points, `ValueAt`,
  `WhenLast` and sums over intervals;
- `If()` used as a value;
- `Number()`, `Substring`, `ExtractDate` and the other functions that turn
  text into values;
- an input whose value is a relationship between two entities, other than a
  containment relationship from the case;
- an entity more than one level below the case;
- a chain of inferred instances whose identifiers do not count up from the
  first.

A rule document that the translator cannot read does not stop the import: it
becomes a comment holding the start of its XML, and the note says how many
there were. The translator does not read `.tsc` test scripts, Excel sheets
that list the instances of an entity, or interview screens (`.xint`). A
rulebase without its `rulebase.stxt` has no negative forms and no interview
questions. A zip is read as one project; its `out` folder and any
`__MACOSX` entries are ignored.

Translate a residue block by hand, or with the residue mode of the Contract
Assistant (see [What could not be translated](index.md#what-could-not-be-translated)).
None of the 15 projects of the next sections has a residue block.

## The OIA adapter

The adapter lets an application that calls your Determinations Server call the
Logical English server instead, with the same requests: only the address and
the API client change. It answers the Hub's sign-in
(`POST /opa-hub/api/12.2.23/auth`), decision services
(`/determinations-server/v2/<deployment>`, with `/batch` and `swagger.json`),
Batch Assess (`/determinations-server/batch/12.2.26/policy-models/<deployment>/assessor`)
and SOAP Assess (`/determinations-server/assess/soap/generic/12.2/<deployment>`).
An outcome asked with `"knownOutcomeStyle": "decision-report"` gets the twin's
explanation, as a tree of sentences rather than in the structure of Oracle's
decision report.

The adapter answers for the twins in its deployment folders: the private
examples, and the folders that the server's `OIA_ADAPTER_DIRS` setting lists.
To try it with the example, start a local server (an installation without
accounts asks for no sign-in) with `OIA_ADAPTER_DIRS` set to
`examples/migration/oia/miniature`; the deployment is then called
`ConcessionBusPass`. A decision service call with the inputs of test case
`aged_70_in_city`, and the reply, as given on 8 December 2026:

```sh
curl -X POST -H 'Content-Type: application/json' \
     -d '{"lives_in_city": true, "age": 70, "registered_disabled": false}' \
     http://localhost:3050/determinations-server/v2/ConcessionBusPass
```

```json
{"annual_fee":20}
```

Without `"age"`, the reply is `{"annual_fee":60}`, for the reason given in
[Differences in meaning](#differences-in-meaning). [Adapters](adapters.md)
describes the mapping file that the translator writes beside each twin
(`<twin>.oia_map.json`), the sign-in with an API client, and the limits.

## How the translation was checked

The unit is the *expected value*: one value of one attribute that a test case
expects. The 15 projects have 954 of them, and the twins gave 953; the one
left is the pending value of the GST project described in [Differences in
meaning](#differences-in-meaning). The expected values were fixed when the
twins were written, in September and October 2026, and every twin gave them
again in a run of its scenarios on 8 December 2026. Oracle's engine was not
run, because it is not available outside Oracle's products. The expected
values come from four places:

| Source of the expected values | Projects | Expected values reproduced |
|---|---|---|
| The projects' own Excel test cases, whose results Policy Modeling recorded (GST at Settlement: 55 of 55 passed in `testResults.xml`, 10 November 2018) | GST at Settlement (55 test cases), VIBECT (97 test cases) | 475 of 476, one pending |
| The analysis of the rules, with an evaluator of OIA's semantics | Warranty Claims, MOM Paternity Leave, DCTAD | 188 of 188 |
| Cases worked out from public criteria (the US Internal Revenue Service's 2022 filing thresholds, Federal Student Aid) or by a separate model of the rules written from the source, never from the twin | Loan Advisor, Do I Need to File, Taxpayer Information, Student Benefits, LAA Feedback Form, Check Answers, and three projects that we wrote | 272 of 272 |
| Oracle's two published Assess exchanges for its Simple Benefits example, and five cases worked out from its rules | Simple Benefits, rebuilt from Oracle's documentation | 18 of 18 |

The gallery's figure of 475 of 476 is the first row alone: the projects with
test cases of their own.

Four projects have both their Word documents and Policy Modeling's `.xgen`
files (Warranty Claims, MOM Paternity Leave, GST at Settlement, Check
Answers). For those, the rules that the translator reads from Word were
compared, rule by rule, with the rules it reads from Policy Modeling's
compilation: all 120 rules are identical.

The miniature of [A small example](#a-small-example) gives its 10 expected
values; those were worked out by hand. The translator's README lists each
project with its source, its size and its result:
[`migration/oia/README.md`](../../../migration/oia/README.md).

## The published twins

Most of the OIA projects that the translator was built on state no licence,
so the twins of all 15 are kept private, and only installations that have the
private examples can open them. The one published twin is the miniature in
`examples/migration/oia/miniature/`: the Word rule document, its rule text,
the data model, the Excel test file, the twin, its ledger and its adapter
mapping, under the Apache License 2.0 of this repository. Its README carries a
notice that it was written in Oracle's file format as an illustration.

## See also

- [Other systems: importing and exporting](index.md), and [the gallery](gallery.md)
- [Adapters: keep the callers of another system](adapters.md)
- [The editor](../guide/editor.md), [LE Views](../tutorials/views.md) and
  [the Logical English reference](../reference/language.md):
  [decision tables](../reference/language.md#sec-17.3),
  [`otherwise` alternatives](../reference/language.md#sec-17.2),
  [rule labels and provenance](../reference/language.md#sec-15.5),
  [the shipped libraries](../reference/language.md#sec-14.2),
  [testing and expectations](../reference/language.md#sec-12)
- The documentation of Oracle Intelligent Advisor:
  [docs.oracle.com/en/cloud/saas/intelligent-advisor](https://docs.oracle.com/en/cloud/saas/intelligent-advisor/index.html)

*Oracle is a registered trademark of Oracle and/or its affiliates. Logical English is
not a product of Oracle, and Oracle does not endorse Logical English.*
