# Oracle Intelligent Advisor and Logical English

*Kind: migration guide · Audience: Oracle Intelligent Advisor rule authors and consultants (Policy Modeling, Intelligent Advisor Hub) · Status: current (checked 2026-12-08)*

This guide is for you if you write or maintain Oracle Intelligent Advisor (OIA)
projects, formerly Oracle Policy Automation, and want to read, run or keep your
rules in Logical English (LE). You open a project in the LE editor and get a
Logical English program, its *twin*, that keeps the words of your Word rule
documents: each rule names its document and quotes the paragraph it comes from, each
rule table becomes a table or a chain of `otherwise` alternatives, each Excel
test case becomes a *scenario* with the values that the test expects, and the
interview becomes a question-by-question screen. The translation goes one way:
nothing writes an OIA project back. An adapter lets the applications that call
your Determinations Server call the twin instead. The words *twin*, *ledger*,
*residue block* and *pending* are defined in [the ideas you will
meet](index.md#the-ideas-you-will-meet). Read [Differences in
meaning](#differences-in-meaning) before you rely on a twin, or on the adapter,
for a case in which some inputs are not given: a twin has no *unknown*.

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
| Checked against | the projects' own Excel test cases where they have them; Oracle's two published Assess exchanges for one project; for the others, cases whose expected values were worked out without the twin (an evaluator of the OIA rules, or a separate model of them). Oracle's engine was not available to run |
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
[`Concession Bus Pass Rules.ruletxt`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/examples/migration/oia/miniature/sources/Rules/Concession%20Bus%20Pass%20Rules.ruletxt).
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
one sheet, *Test Cases*. As in a test file that Policy Modeling writes, the
heading cells carry its named styles: `OPM - Input Heading` over the three
inputs, `OPM - Expected Heading` over the last two columns, the expected
values. The translator uses those styles to separate the inputs from the expected values. A
real test file also has a sheet for each entity, which lists its instances;
the translator does not read those sheets yet.

| Test Case | lives in the city | age | registered disabled | eligible | annual pass fee |
|---|---|---|---|---|---|
| aged_70_in_city | TRUE | 70 | FALSE | TRUE | 20 |
| disabled_in_city | TRUE | 40 | TRUE | TRUE | 0 |
| aged_70_outside_city | FALSE | 70 | FALSE | FALSE | 60 |
| aged_30_in_city | TRUE | 30 | FALSE | FALSE | 60 |
| disabled_outside_city | FALSE | 40 | TRUE | FALSE | 60 |

The expected values were worked out by hand from the rules. The twin that
the translator writes, without its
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
3. Each rule has a label, names its document, and quotes (`confer`) the first
   line of its paragraph; for the rule table, the quotation is the table's
   cells joined by `|`. The quotation is checked against the paragraphs of the
   document in `sources/concession_bus_pass_rules.txt`. In the editor, each
   step of an explanation that uses the rule has a § mark: click it to see
   the paragraph.
4. The rule table became a chain of `otherwise` alternatives, tried from the
   top, because its cells are conditions rather than values
   ([§17.2](../reference/language.md#sec-17.2)). The last row, `otherwise`,
   is the last alternative.
5. Each Excel test case became a scenario that cites the test file and the
   test case. An input that is FALSE is not stated, because a sentence that no
   scenario states is false (an attribute with a negative form gets that form
   as a fact instead). An expected FALSE becomes `expects answers []`, no
   answer.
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

`20 is equal to 20` is the step that gives the fee its value from the row.

## Try it

On the hosted service the translators are available to every signed-in
visitor. To run the example:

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

The translator reads a built project from its `.xgen` files, and a project
that was never built from its Word documents; both readings give the same
rules (see [How the translation was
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
| a boolean attribute of the global entity | a template with no place: `the applicant lives in the city.` | when a rule concludes the attribute false, or tests it known, the template also gets its negative form: `the applicant has submitted form one; opposite: the applicant has not submitted form one.` The negative form is the one in your `rulebase.stxt`, or, in an `.xgen` document, one made from Policy Modeling's parse of the sentence. An attribute that no rule concludes is an input of the case, marked `; scenario element` |
| a value attribute (number, currency, text, date) | a template with a place for the value: `the annual pass fee is *a fee*.` | `the value of …` in front when the text starts with a word that starts an LE section (`the value of the contract price is *a price*`) |
| a role of the global entity ("the Father", "the claim") | a typed place in the templates that mention it, and a named constant for the one individual of the case | see [Roles of the global entity](#roles-of-the-global-entity) |
| a conclusion with its conditions | a labelled rule that cites its document and paragraph: `rule … with provenance "Rules.docx", confer "…":` | |
| levels, `and`, `or`, `any`, `all` | conditions indented as the Word levels are | |
| the automatic *otherwise false* | nothing: a sentence that no rule concludes is false | |
| `not` | `it is not the case that …` | approximated |
| a value conclusion, `the fee = the price * 0.07` | arithmetic on the values: `the price is a price P and F = P * 7 / 100` | decimal constants as fractions |
| `otherwise <value>` | an `otherwise` alternative | |
| a rule table whose cells are all attribute = constant | an LE decision table, in which the first matching row gives the value (`with first match`); the last row, `otherwise`, is a row whose cells are `any`, which match every value | see [Rule tables](#rule-tables) |
| a rule table with conditions or expressions in its cells | a chain of `otherwise` alternatives, in the order of the rows | |
| a citation before a line (`[s 6]`) | a comment above the rule: `% cites: s 6; s 9` | |
| `AddDays`, `AddMonths`, `AddYears`, `DayDifference`, `MonthDifference`, `YearDifference` | the `temporal` library, copied beside the twin: `a later date L is 3 calendar months after the date` | |
| `CurrentDate()` | an input of the case: `the current date is *a date*; scenario element.` | approximated |
| `+` on text, `Text`, `Contains`, `StartsWith`, `EndsWith`, `Length` | the `text` library (`the joining of [...] is ...`) and LE's own `starts with` | |
| `Minimum`, `Maximum`, `Round`, `Trunc` | the `rounding` library, and LE's `the minimum of … and … is …` | |
| `Xy` (a power), `Remainder` | the `maths` library, and LE's `mod` | read from `.xgen` and `rulebase.xml` only: see [What is not translated](#what-is-not-translated) |
| `<attribute> is known`, `is currently known`, `it is known whether …`, `is unknown`, `it is certain whether …`, and `= null` as the Hub samples write it; `Known(…)` and `Unknown(…)` in compiled form | for a value, `x is a value` or its negation; for a boolean, the sentence or its negative form, or the negation of both | approximated |
| `it is uncertain whether …`, `is uncertain`; `Uncertain(…)` in compiled form | a template, `it is uncertain whether x`, which a test case states as a fact | approximated |
| an `Error("…")` or `Warning("…")` event | a rule `the rulebase raises the error "…" if …` | |
| an entity that the case lists, and its containment relationship | an instance template named after the relationship: `*a child* is one of the claimant's children` | see [Entities](#entities) |
| an entity attribute | a template with a place for the instance: `*a child* is a teenager` | |
| `InstanceCount`, `InstanceSum`, `InstanceCountIf`, `InstanceMinimum`, `InstanceMaximum` | an aggregate: `N is the count of each P such that P is one of the payments and …` | |
| `Exists`, `ForAll` | a condition on some instance; for `ForAll`, LE's universal condition, `for all cases in which <the instance is one of …> it is the case that <condition>` | |
| a rule table that infers entity instances | a rule whose rows are alternatives, each matching row adding an instance, and a query that lists them | |
| an Excel test case | a scenario `as stated in "Tests.xlsx" at test case …`, with the inputs as facts and the expected values as `expects answers` | an expected FALSE, `(unknown)` or `(uncertain)` expects no answer |
| a logged SOAP Assess request with its response | a scenario, in the same way | |
| no test files | scenarios from the analysis of the rules | see [Projects without test cases](#projects-without-test-cases) |
| the interview | a view that asks for the inputs one at a time and shows the top conclusion | the questions of your `rulebase.stxt` are kept |
| a rule that the translator cannot map | a residue block that holds the rule's XML | see [What is not translated](#what-is-not-translated) |

### Words

The translator keeps each sentence as you wrote it, and changes only what
Logical English cannot read. It removes punctuation, `%` becomes `percent`,
and a word that Logical English reserves is replaced, so that `if` becomes
`in case` (likewise `unless`, `either`, `otherwise`, `only if`, `any of` and
`all of`). `/` becomes `or`, which changes the meaning of a text such as
"km/h" or "1/2 share": check the templates of such attributes in the ledger.
Typing errors stay as you wrote them. A line in a conclusion style with no
conditions under it is a fact in OIA, and stays a fact in the twin, even when
it reads like a heading (`Property Details` in one of the projects).

### Roles of the global entity

The rules about one case often name the people and things in it: "the
Father", "the Child", "the claim". Policy Modeling's parse of each sentence
gives its subject, and when one phrase is the subject of two or more
attributes, the translator makes it a *role*: each template that mentions it
gets a place whose type is the role, and a named constant (a name that the
program defines once, [§2.3](../reference/language.md#sec-2.3)) says which
individual of the case the role is, so the rules still read as you wrote
them:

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

`with first match` means that the first matching row, from the top, gives
the value, as in OIA. A rule that reads the table says `table
notification_type_table for … gives …`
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

A twin has no *unknown* and no *uncertain* value. An input that the case does
not give is false if it is a boolean, and has no value otherwise; a boolean
conclusion that the rules cannot prove is false; a value conclusion that the
rules cannot give has no answer. Where OIA would answer *unknown*, a twin
therefore answers as if the missing inputs were false or absent, and nothing
in the answer says that an input was missing.

In the example, take a case in which the applicant lives in the city, is not
registered disabled, and has no age. In OIA the eligibility is unknown, so the
second row of the fee table cannot be decided, and the fee is unknown. The
twin answers that the applicant is not eligible and that the fee is 60. The
same holds for the adapter (see [The OIA adapter](#the-oia-adapter)): a caller
that relies on *unknown* to decide what to ask next gets a final answer
instead.

When no row of a value rule table applies and the table has no `otherwise`
row, OIA gives the attribute an uncertain value. The twin has no answer for
it, and the adapter returns `null`. An uncertain input can only be stated by a
test case, as a fact.

The ledger marks *approximated* each rule whose meaning this can change: rules
with `not`, not-equals, known and unknown tests, uncertain tests, and the
current date. In the 15 projects of [How the translation was
checked](#how-the-translation-was-checked), the difference changes one
expected value. Test case 5 of `Witholding_Amount.xlsx` in the GST at
Settlement project leaves the "between associates" questions unanswered and
expects no amount: in the words of the test's own note, it "will not fall
through rule table to hit general case because of uncertain state". The twin
goes on to the `otherwise` row and answers 91000. That expected value is kept
in its scenario as a comment, marked *pending* with this reason. In a project
of your own, such a test case fails, and the ledger shows the expected and the
actual value.

OIA's arithmetic is decimal, while Logical English computes in binary floating
point and keeps all digits. A test passes when the twin's number, rounded to
as many decimals as the expected number has, equals it: an expected 2398.20
passes for 2398.2021006110276 ([§12](../reference/language.md#sec-12)). A
whole number is compared exactly.

## What is not translated

A rule that uses one of the following is copied into the twin as a residue
block, with the rule's XML, and the ledger counts it as *residue*:

- temporal reasoning beyond the current date: change points, `ValueAt`,
  `WhenLast` and sums over intervals;
- `If` used as a value;
- `Number`, `Date`, `DateTime`, `Substring`, and the functions that take a
  part of a date (`ExtractDay`, `ExtractMonth`, `ExtractYear`, `ExtractDate`);
- an input whose value is a relationship between two entities, other than a
  containment relationship from the case;
- an entity more than one level below the case;
- a chain of inferred instances whose identifiers do not count up from the
  first.

In a Word document or a `.ruletxt`, the translator recognises the functions
of the mapping table except `Xy`, `Remainder`, `Known(…)`, `Unknown(…)` and
`Uncertain(…)`, which it reads only from the compiled forms: write the
sentence forms (`is known`, `it is uncertain whether`) instead. A function
call it does not recognise is not always reported as residue: it can be read
as words of an attribute (`ExtractYear(the start date)` becomes a template
`extractYear the start date is *a date*`), or the rule can be missing from the
twin. Check the ledger for such templates, and for rules that are not there.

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
the API client change. It answers:

| Call | Address on the LE server | Note |
|---|---|---|
| the Hub's sign-in | `POST /opa-hub/api/<version>/auth` | form-encoded `grant_type=client_credentials`, `client_id`, `client_secret`; replies with `access_token`, `token_type` and `expires_in` (3600) |
| a decision service | `POST /determinations-server/v2/<deployment>`, `…/batch`, `GET …/swagger.json`; also `/determinations-server/project/v2/<project>/<version>` | the paths of Oracle's Decision Service REST API; the project version is not checked |
| Batch Assess | `POST /determinations-server/batch/<version>/policy-models/<deployment>/assessor` | |
| SOAP Assess | `POST /determinations-server/assess/soap/generic/12.2/<deployment>` (also `10.4`) | the generic WSDL's `assess-request`, answered with an `assess-response` |

`<version>` in the sign-in and Batch Assess addresses can be any version: the
adapter does not check it. The outputs of a decision service are its output
contract when the project comes from the Hub, and otherwise its goals, the
conclusions that no other rule reads. In Batch Assess, an outcome with any
`knownOutcomeStyle` other than `value-only` (`decision-report`,
`base-attributes`) gets the twin's explanation in `@decisionReports`, as a tree
of sentences rather than in the structure of Oracle's decision report.
`unknownOutcomeStyle` is ignored, because an outcome is never unknown.

**The hazard for callers.** The adapter answers every outcome as the twin
does: an input that the case does not send is false, or has no value, and the
outcome is a final answer, never *unknown*. A caller that sends partial cases
and relies on *unknown* to know which questions to ask next (an interview, or
a portal that collects the data in steps) would stop asking and use a wrong
answer. Such a caller must send every input that the rules read. The inputs
are the `input` part of the deployment's `swagger.json`, and, in the mapping
file, the attributes whose `derived` is false.

To try the adapter on your own computer with the example, start the server
from the root of LE2 with the sign-in switched off:

```sh
OIA_ADAPTER_OPEN=true swipl -g "use_module(classic_web_api), start_api_server(3050)" -g "thread_get_message(_)"
```

Then sign in as a client of the Hub would:

```sh
curl -X POST -d 'grant_type=client_credentials&client_id=my-client&client_secret=my-secret' \
     http://localhost:3050/opa-hub/api/12.2.17/auth
```

```json
{"access_token":"open","expires_in":3600,"token_type":"Bearer"}
```

With the sign-in switched off, every client gets the token `open`. A decision
service call with the inputs of test case `aged_70_in_city`:

```sh
curl -X POST -H 'Authorization: Bearer open' -H 'Content-Type: application/json' \
     -d '{"lives_in_city": true, "age": 70, "registered_disabled": false}' \
     http://localhost:3050/determinations-server/v2/ConcessionBusPass
```

```json
{"annual_fee":20}
```

A Batch Assess call with two cases, the second without an age:

```sh
curl -X POST -H 'Authorization: Bearer open' -H 'Content-Type: application/json' \
     -d '{"outcomes": ["eligible", "annual_fee"],
          "cases": [{"@id": 1, "lives_in_city": true, "age": 70, "registered_disabled": false},
                    {"@id": 2, "lives_in_city": true, "registered_disabled": false}]}' \
     http://localhost:3050/determinations-server/batch/12.2.30/policy-models/ConcessionBusPass/assessor
```

```json
{"cases": [{"@id": 1, "annual_fee": 20, "eligible": true},
           {"@id": 2, "annual_fee": 60, "eligible": false}],
 "summary": {"casesIgnored": 0, "casesProcessed": 2, "casesRead": 2,
             "processorCasesPerSec": 70.0, "processorDurationSec": 0.03}}
```

The second case is the hazard above: OIA would leave both outcomes unknown.
The two `processor` figures vary from run to run. The adapter finds the
example's twin in `examples/migration/oia/`, with the mapping file
`concession_bus_pass.oia_map.json` that the translator writes beside each
twin. [Adapters](adapters.md) describes that file, the sign-in on a server
with accounts, and the limits that all adapters share.

## How the translation was checked

The unit is the *expected value*: one value of one attribute that a test case
expects. The 15 projects have 954 of them, and the twins gave 953; the one
left is the pending value of the GST project described in [Differences in
meaning](#differences-in-meaning). The twins were last run on 8 December 2026.
Oracle's engine is not available outside Oracle's products, so the expected
values come from four other places:

| Source of the expected values | Projects | Expected values reproduced |
|---|---|---|
| The projects' own Excel test cases, whose results Policy Modeling recorded (GST at Settlement: 55 of 55 passed in `testResults.xml`, 10 November 2018) | GST at Settlement (55 test cases), VIBECT (97 test cases) | 475 of 476, one pending |
| The analysis of the rules, with an evaluator of OIA's semantics | Warranty Claims, MOM Paternity Leave, DCTAD | 188 of 188 |
| Cases worked out from public criteria (the US Internal Revenue Service's 2022 filing thresholds, Federal Student Aid) or by a separate model of the rules written from the source, never from the twin | Loan Advisor, Do I Need to File, Taxpayer Information, Student Benefits, LAA Feedback Form, Check Answers, and three projects that we wrote | 272 of 272 |
| Oracle's two published Assess exchanges for its Simple Benefits example, and five cases worked out from its rules | Simple Benefits, rebuilt from Oracle's documentation | 18 of 18 |

Four projects have both their Word documents and Policy Modeling's `.xgen`
files (Warranty Claims, MOM Paternity Leave, GST at Settlement, Check
Answers). For those, the rules that the translator reads from Word were
compared, rule by rule, with the rules it reads from Policy Modeling's
compilation: all 120 rules are identical.

The miniature of [A small example](#a-small-example) gives its 10 expected
values; those were worked out by hand. The translator's README lists each
project with its source, its size and its result:
[`migration/oia/README.md`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/oia/README.md).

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
