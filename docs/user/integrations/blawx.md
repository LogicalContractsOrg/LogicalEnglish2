# Blawx and Logical English

*Kind: migration guide · Audience: authors of Blawx encodings · Status: current (checked 2026-12-08)*

This guide is for people who encode legislation in Blawx and want to see what
their encodings become in Logical English (LE). You know Blawx's blocks,
attributed rules, `overrules`, applicability and tests; this guide explains
the Logical English side. The translator reads a project of Blawx 1 and
writes a *twin*: a Logical English program whose rules are the rules of your
encoding, in your own sentence forms, each citing its section, with the text
of the Act beside it (the terms twin, ledger, residue block and pending
answer are defined in
[the ideas you will meet](index.md#the-ideas-you-will-meet)). A Blawx test
has no assertion: it is a fact scenario and a question, and you read the
answers. The translator therefore runs each test on Blawx's reasoner and
writes the answers it gets as the expected answers of a *scenario*, a named
set of facts; it also writes cases of its own from the rules and has Blawx
answer them. The translation goes one way only. Events and Blawx's list
aggregates are not translated.

The translator reads projects of Blawx 1, the open-source (MIT) release that
you install and run yourself; its last version is 1.6.22-alpha, of October
2023. It does not read Blawx 2 or 3, the hosted versions at app.blawx.dev:
when we looked, in October 2026, we found no way to export a project from
them.

## At a glance

| | |
|---|---|
| Reads | A project exported from Blawx 1 (the **Export** button of the rule document's page) as a `.blawx` file, or the YAML file of one of Blawx's example projects, alone or in a `.zip` |
| Writes | A Logical English program and its ledger, and in `sources/` the project file and the text of the Act, which the rules cite. No way back to Blawx |
| Needs | Translating needs nothing more. To compute the expected answers, the server needs Blawx 1.6.22-alpha's reasoner files, Python 3 with PyYAML, and the s(CASP) pack of SWI-Prolog; the hosted service has them |
| Checked against | Blawx's reasoner, reassembled: the s(CASP) program that Blawx 1.6.22-alpha builds for a test, run with the s(CASP) pack of SWI-Prolog that reports itself as s(CASP) 1.1.4, September 2026 |
| Result | All 163 expected answers of 15 projects agree with Blawx; 21 more are pending |
| Twins | `examples/migration/blawx/`: the 15 example projects of Blawx 1.6.22-alpha |
| Licence of the twins | MIT, the licence of Blawx's example projects (`sources/BLAWX_LICENSE` in each folder) |

## A small example

The smallest example project of Blawx is the Mortality Act. Its text has one
numbered section (the project file has two sections, the root and
section 1):

<!-- from: examples/migration/blawx/mortality/sources/mortality.md -->
```
Mortality Act

1. Humans are mortal.
```

The encoding declares two categories, `human` and `mortal`, and one
attributed rule for section 1. The test `Socrates` states that socrates is a
human and asks who is mortal. These are the lines that matter of the s(CASP)
code that Blawx stored for section 1 and for the test, taken from the
`scasp_encoding` fields of `sources/mortality.yaml` (the other `#pred` lines,
the `blawx_category` facts and the block XML are left out):

```prolog
#pred human(X) :: '@(X) is a human'.
#pred mortal(X) :: '@(X) is a mortal'.

according_to(sec_1_section,mortal,A) :- human(A).

% BLAWX CHECK DUPLICATES
holds(sec_1_section,mortal,A) :- according_to(sec_1_section,mortal,A).

% BLAWX CHECK DUPLICATES
  mortal(A) :- holds(sec_1_section,mortal,A).

human(socrates).

?- mortal(Anything).
```

Blawx answers with the binding `Anything = socrates` and an explanation
whose steps are the sentences of `mortal`, `holds` and `according_to` for
section 1. This is the twin, after its opening comment and the disclaimer
(header omitted):

<!-- from: examples/migration/blawx/mortality/mortality.le lines 19-60 -->
```le
the target language is: prolog.

the templates are:
    *a thing* is a mortal.
    *a thing* is a human; scenario element.

the knowledge base mortality includes:

the text of the Mortality Act is at "sources/mortality.md".

the text of the Blawx project is at "sources/mortality.yaml".

% The Act, section by section.
rule section_1 with provenance the Mortality Act at section 1,
        confer "Humans are mortal.":
a thing is a mortal if
    the thing is a human.

scenario socrates is, as stated in the Blawx project at test Socrates:
    socrates is a human.
    socrates expects answers ["socrates is a mortal"].

scenario case_1 is, as stated in the case analysis of the encoding at section 1:
    % a case of the rule of section 1 (blawx_cases.pl), answered by Blawx
    thing_a is a human.
    which_is_a_mortal expects answers ["thing_a is a mortal"].

query socrates is:
    which thing is a mortal.

query which_is_a_mortal is:
    which thing is a mortal.

the view the act is:
    the title is "Mortality Act, as Blawx encodes it".
    the case is a scenario, with the documents it is stated in.
    the facts about "the case" are
        a thing is a human.
    the result is the answer to query which_is_a_mortal.
    the result shows its reasons.
    the result shows its citations.
    the result can be flipped.
```

In the scenario `socrates`, the query `socrates` gives one answer,
"socrates is a mortal". Its explanation, copied as text from the editor,
reads:

```
socrates is a mortal
  socrates is a human, as stated in the Blawx project at test Socrates
```

Blawx's three steps for section 1 (`according_to`, `holds`, the conclusion)
are one step here. The section is not lost: the step carries the rule
`section_1` and its citation, the Mortality Act at section 1, which the
editor shows beside the step and opens as the text of the section.

What the translator made of each part:

1. The two `#pred` sentences became *templates*, the sentence patterns of the
   program's relations (see the [glossary](../reference/glossary.md)).
   Nothing concludes `human`, so it is marked `scenario element`: a fact
   that each scenario states.
2. The three clauses of section 1 became one rule, named after the section
   and citing it with `with provenance`. The citation quotes the first line
   of the section in the Act (`confer "Humans are mortal."`), which the
   editor highlights in the Act's text and the verifier checks against it. A
   section whose first line is a heading, or holds Blawx's markup of a span,
   is cited without a quotation.
3. The test became the scenario `socrates`, and Blawx's answer its expected
   answer. The translator also wrote `case_1`, a case that meets every
   condition of the rule, and had Blawx answer it too
   ([Cases written from the rules](#cases-written-from-the-rules)).
4. The view `the act` presents the Act to its users in the *executive view*,
   the editor's screen that runs a program without showing its text
   ([the executive view](../guide/executive-view.md#views)): the facts of the
   case, the answer, its reasons and citations, and what must change for the
   answer to change.

## Try it

On the hosted service the translators are available to every signed-in
visitor. To open a project of your own:

1. In Blawx 1, open the rule document and click **Export** to save the
   project as a `.blawx` file.
2. In Logical English, select **File ▸ Open…** and choose the file, or a
   `.zip` that contains it. (**File ▸ Import from Another System…** does the
   same, with the file chooser limited to other systems' files.)
3. Read the note that appears below the menu bar with the twin. It gives the
   ledger's counts and how many of Blawx's answers the twin reproduces.
4. Choose a scenario and a query, and click **Query**.
5. Click an answer to open its explanation.
6. Right-click a citation and select **View Original Text** to see the
   section, or select **File ▸ Show the Original…** to see the project file
   and the text of the Act.
7. Select **Misc ▸ Open Executive View** and choose `the act` among the
   **Views:** to use the program as its users would.

The expected answers need Blawx's reasoner on the server. On an installation
of Logical English without it, the scenarios get their facts but no expected
answers, so nothing is checked, and a second note says which of the three
things named under **Needs** in [At a glance](#at-a-glance) is missing.

To open the example above instead, follow
[`https://le2.logicalcontracts.com/editor/index.html?example=migration/blawx/mortality/mortality`](https://le2.logicalcontracts.com/editor/index.html?example=migration/blawx/mortality/mortality)
and start at step 4; the other twins are under **File ▸ Open example from
server...**, in `migration/blawx/`. In a local checkout of LE2, this command
runs the twin's scenarios:

```sh
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/blawx/mortality/mortality.le', R), print_test_result(R), halt."
```

## How Blawx maps to Logical English

The table follows what Blawx generates for a project, in s(CASP).

| Blawx | Logical English | Note |
|---|---|---|
| a category, `#pred C(X) :: '@(X) is a C'` | the template `*a thing* is a C` | When a category types an attribute, its name types the place: `*a test* is a test` |
| an attribute or a relationship, with its `#pred` sentence | a template in the words of the sentence, its places typed and in the order of the sentence | Blawx's possessive `@(X) 's facial hair is …` becomes `the facial hair of *a person* is …`. Brackets in your words become underscores: "qualifies under s3(1)(a)" becomes `qualifies under s3_1_a`, because Logical English would read `s3(1)(a)` as several words |
| an attributed rule, `according_to(S, P, …) :- Body` | a rule that concludes P, named after section S and citing it, with the first line of the section: `rule section_4 with provenance the Rock Paper Scissors Act at section 4, confer "…":` | |
| `holds` and the plain conclusion, and their `% BLAWX CHECK DUPLICATES` copies | nothing: they are folded into the rule | |
| `overrules`: `blawx_defeated(S, P, …) :- holds(S2, P2, …)` | a condition of S's rule: `it is not the case that <P2> under section_S2` | See [Overrules](#overrules) |
| logical negation, `-P(…)` | the opposite form of P's template: `; opposite: *a thing* cannot fly` | |
| default negation, `not P(…)` | `it is not the case that` | |
| applicability, `blawx_applies(S, X)` | `section_5 applies to *a thing*`, with its opposite `does not apply` | |
| facts in a section | facts that cite the section: `rock beats scissors, as stated in the Rock Paper Scissors Act at "section 3(a)", confer "Rock beats Scissors".` | |
| `#abducible P(…)` in a section of the Act (Rule 34's root section) | `; unknown` on P's template: a sentence the reasoner may assume, which an answer then lists among its unknowns | |
| `#abducible P(…)` in a test (the test's assumptions) | nothing in the scenario; the test's expected answer is pending | See [What is not translated](#what-is-not-translated) |
| a constraint, `false :- Body` | an integrity constraint, `it must not be true that …` | A case whose facts break it answers nothing, as in Blawx |
| comparisons of numbers, dates and durations | comparisons | |
| `date_add` | a sentence of the `temporal` library: `… is the period "P30D" after …` | See [Dates](#dates) |
| a date, a datetime, a duration | a date (`2000-01-01`), a moment (`"2000-01-01T00:00"`), a length of time (`"P30D"`, `"PT72H"`) | See [Dates](#dates) |
| `blawx_today`, `blawx_now` | a fact of the day the twin was written | Marked *approximated* in the ledger |
| `blawx_as_of`, `blawx_during`, `blawx_not_interrupted` for each predicate | nothing | No project reads them; the ledger counts them |
| a test: its facts and its `?-` query | a scenario and a query, which expect Blawx's answer | |

### Overrules

In Blawx's example projects, a section that overrules another always
concludes the opposite (`flies` against `-flies`, `may_accept` against
`must_not_accept`), never another value of the same attribute. So the
translator writes `overrules` as plain rules: the overruled rule gets one
condition for each section that can defeat it, and what a defeating section
concludes is held "under" that section. In the New Bird Act ("2. Birds fly.
3. Despite 2, penguins do not fly, subject to 4. …"), Blawx generates
`blawx_defeated(sec_2_section,flies,A) :- holds(sec_3_section,-flies,A).`
and `holds(sec_3_section,-flies,A) :- according_to(sec_3_section,-flies,A),
not blawx_defeated(sec_3_section,-flies,A).`; the twin writes:

<!-- from: examples/migration/blawx/bird/bird.le lines 44-60 -->
```le
rule section_2 with provenance the New Bird Act at section 2:
a thing can fly if
    the thing is a bird
    and it is not the case that the thing cannot fly under section_3.

rule section_3 with provenance the New Bird Act at section 3,
        confer "Despite 2, penguins do not fly, subject to 4.":
a thing cannot fly under section_3 if
    the thing is a penguin
    and it is not the case that the thing can fly under section_4
    and it is not the case that the thing can fly under section_5.

% What section 3 concludes holds.
rule section_3_conclusion with provenance the New Bird Act at section 3,
        confer "Despite 2, penguins do not fly, subject to 4.":
a thing cannot fly if
    the thing cannot fly under section_3.
```

`the thing cannot fly under section_3` is Blawx's
`holds(sec_3_section,-flies,A)`, which already includes section 3's own
defeats by sections 4 and 5. Because no defeat in these projects comes back
to the section it started from, the negations are stratified, and Logical
English's default Prolog engine gives the same answers as Blawx's s(CASP)
reasoner. A project with a cycle of defeats would need
`the target language is: scasp.` (see
[s(CASP), Prolog and Logical English](scasp.md)).

### Dates

Blawx stores a date as the number of seconds since 1970. A date block becomes
that number in the author's browser, at local midnight
(`scasp_generator.js`), and a date the reasoner writes uses the server's time
zone, which Blawx 1.6.22-alpha's settings set to `MST`. The example projects
were written in Mountain time, so 1 January 2000 is 946710000, 07:00 UTC.

The twins write these numbers as Logical English writes dates. A date is a
date (`2000-01-01`). A date with a time of day is a *moment* of the
`temporal` library, written in Blawx's zone, UTC-7, as the author typed it
(`"2000-01-01T00:00"`). A length of time is written in the ISO 8601 form,
in days from one week up (`"P30D"`) and in hours below (`"PT72H"`). Until
12 December 2026 the twins kept the numbers.

`date_add` becomes a sentence of the `temporal` library, which the twin
includes and copies beside itself. In the Net Thirty Act ("The payment due
date of an invoice is 30 days after the date the invoice is issued"), Blawx
generates:

```prolog
according_to(sec_1_section,payment_due_date,Invoice,PD_date) :- invoice(Invoice),
invoice_date(Invoice,Issue_date),
date_add(Issue_date,duration(2592000),Payment_date),
date_add(PD_date,time(0),Payment_date).
```

and the twin writes:

<!-- from: examples/migration/blawx/net30/net30.le lines 36-42 -->
```le
rule section_1 with provenance the Net Thirty Act at section 1,
        confer "The payment due date of an invoice is 30 days after the date the invoice is issued.":
the payment due date of an invoice is a date if
    the invoice is an invoice
    and the invoice date of the invoice is a second date
    and a later date is the period "P30D" after the second date
    and the date is equal to the later date.
```

The second `date_add` adds the time 0 to a date, so it is an equality. The
Covid Test Rule adds an unknown length of time to the moment of the test and
then compares that length with 72 hours. The twin compares the moments
instead: `a later moment is the period "PT72H" after the moment the second
moment and the moment is not later than the moment the later moment`.

### Cases written from the rules

Most of the tests in Blawx's example projects state no facts: they are
starting points for the scenario editor. So the translator also writes cases
from the rules, and Blawx's reasoner answers them in the same way as a test.
For each rule there is a case that meets all its conditions (`case_1`), with
individuals named after their types (`thing_a`, `penguin_a`) and numbers at
the boundary of each comparison; then the near misses, each without one fact
or missing one comparison by one (`case_4_without_fact_1`); and for a rule
that others overrule, one case with each defeating section's case added. A
rule gets at most 10 cases and a project at most 90. These scenarios cite
`the case analysis of the encoding at section …`.

## Differences in meaning

A twin follows the encoding, not the Act, and its expected answers are
Blawx's own, also where the encoding and the Act part ways. In the New Bird
Act, section 5 says "…, except for pingu"; Blawx encodes the span as
`holds(sec_5__span_pingu_section,-blawx_applies,sec_5_section,pingu)`, but
nothing derives `-blawx_applies` from it, so section 5 applies to pingu and
Blawx answers that pingu with a jetpack can fly. The test
`pingu_with_jetpack_cant_fly` expects the opposite in its comment. The twin
expects Blawx's answer and says so in a `NOTE` in the scenario. Its fact
`section_5 does not apply to pingu under section_5_pingu` is one that no rule
reads, and the verifier, which checks a program as it loads and lists
warnings, reports it.

The other differences:

- **Opposite forms.** Under the Prolog engine, an opposite form is a separate
  predicate, and nothing stops a program from proving both a sentence and its
  opposite, where s(CASP) would reject the model. In the example projects the
  defeats keep the two apart, so no answer differs.
- **Today.** `blawx_today` becomes a fact stating the day the twin was
  written, whereas Blawx uses the day it runs. Change that fact before you
  run a test that depends on the date.
- **A rule that defines a category from itself.** Section 34(9)(a) of Rule 34
  has `according_to(…, business, B) :- business(B), B \= practicing_as_a_lawyer`.
  Under the stable model semantics the rule adds nothing, and the businesses
  the Act states stay businesses. But with the rule in Blawx's assembled
  program, the s(CASP) pack proves nothing to be a business, not even
  `widget_sales`, which the Act states as one; a small program with the same
  loop is answered correctly, so this is a behaviour of the pack on Blawx's
  program, not of s(CASP)'s semantics. Blawx's interface uses the same pack,
  so it should answer the same; we did not run it. The twin leaves the rule
  out, the generated cases are answered by Blawx's program without it, and
  the ledger says both.
- **Constants that end in `_<digits>`.** The s(CASP) pack reads `bob_1` back
  as `bob`, so for Blawx `bob_1` and `bob_2` are the same individual. The
  generated cases use `person_a` and `person_b` instead; do the same in your
  own scenarios when you compare answers with Blawx.
- **Dates in another form.** A date that a project stores as
  `datetime(2000,1,5,0,0,0)` (the Covid Test project) is not a number to
  Blawx's date predicates, so the rule fails on it, in Blawx and in the twin.

The translator reads the s(CASP) code that the project file stores for each
section, and does not compile the blocks again; Blawx's changelog warns, at
1.6.12-alpha, that stored code can be older than the release.

## What is not translated

Where the translator cannot state a section, it keeps its s(CASP) code word
for word in a residue block, with the reason:

- **Events**, `blawx_becomes`, `blawx_initially`, `blawx_ultimately` and the
  rules that use them (the Life Act): one block for each section. Logical
  English programs do not change over time; a value that events change,
  such as whether a person is alive, is written in Logical English for LPS,
  the form of Logical English that runs in time in LPS2.
- **List aggregates**, `findall` over Blawx's list predicates (the Lists
  Demonstration).
- **Rules that never apply in Blawx either.** The rules of section
  3(1)(b)(i), (b)(ii) and (c)(ii) of the Old Age Security Act call
  `datetime_add/3` and `not_after/2`, which Blawx 1.6.22-alpha's reasoner does
  not define; the stored code of paragraphs (4) and (5) of Rule 34 does not
  parse, and s(CASP) skips it. Each block says so, and the expected answers
  are those of the Act without these rules, as in Blawx.

Some of Blawx's answers cannot be checked yet, and stay in the scenario as
pending comments with their reasons. A test's own `#abducible` lines (in the
Rock Paper Scissors, Siblings and Numerical Constraints projects) let s(CASP)
assume facts, so Blawx's answers are hypotheses, which a scenario cannot
state. In 16 cases of Rule 34, Blawx's answer depends on assuming a fact
that the Act declares `#abducible`; the twin would give the answer with that
assumption among its unknowns, and the translator does not yet write an
expected answer that allows unknowns. One answer is a variable or a
constraint rather than a value (Old Age Security Act), and one depends on the
residue block of the Lists Demonstration.

The translator does not read the scenario editor's data, the interview, or
the Akoma Ntoso documents that Blawx writes.

## How the translation was checked

Blawx's server is not started. The translator's script `oracle.py`
assembles the s(CASP) program as Blawx 1.6.22-alpha's `run_test` does (its
preamble, the stored code of every section, and the test or the generated
case), with the clock fixed, and asks its query of the s(CASP) pack of
SWI-Prolog. Blawx's own Dockerfile installs the s(CASP) pack from the master
branch of SWI-Prolog/sCASP when its image is built, so no version is pinned
to compare with; the answers were computed in September 2026 with the pack
that reports itself as s(CASP) 1.1.4. You can run the same check on a
project of your own, from a checkout of LE2:

```sh
migration/blawx/fetch_sources.sh
python3 migration/blawx/oracle.py my_project.yaml --all
```

The example suite of LE2 ran every twin against those answers on
7 December 2026:

| Project | Blawx tests | Generated cases | Expected answers, all agreeing | Pending |
|---|---|---|---|---|
| Beard Tax (`beard_tax`) | 1 | 12 | 13 | 0 |
| New Bird Act (`bird`) | 4 | 13 | 17 | 0 |
| Covid Test (`covid_test`) | 3 | 0 | 3 | 0 |
| Life Act (`life_act`) | 2 | 0 | 0 | 0 |
| Lists Demonstration (`list_demo`) | 1 | 0 | 0 | 1 |
| Logical Constraints (`logical_constraints`) | 1 | 0 | 1 | 0 |
| Mortality Act (`mortality`) | 1 | 1 | 2 | 0 |
| Net 30 (`net30`) | 1 | 0 | 1 | 0 |
| Numerical Constraints (`numerical_constraints`) | 1 | 11 | 11 | 1 |
| Old Age Security Act (`oasa`) | 16 | 15 | 20 | 1 |
| Rule 34, Legal Profession (`r34`) | 1 | 90 | 64 | 16 |
| Rock Paper Scissors Act (`rps`) | 3 | 9 | 11 | 1 |
| Siblings (`siblings`) | 4 | 7 | 10 | 1 |
| Wills (`wills`) | 1 | 9 | 10 | 0 |
| Wills Tutorial (`wills_tutorial`) | 1 | 0 | 0 | 0 |
| **Total** | 41 | 167 | 163 | 21 |

The 208 scenarios carry 184 expected answers. The other 24 carry none,
because Blawx's reasoner gave no answer to compare: ten tests of the Old Age
Security Act query `according_to/2`, which Blawx does not define, and end in
an error; the Life Act's two tests query `blawx_during`, which the twin does
not have; the Wills Tutorial's test asks nothing; and eleven of Rule 34's
cases ran past the oracle's time limit. The Covid Test and Net 30 rules use
`date_add`, which the case writer does not solve, so their only expected
answers are the projects' own tests. The test of Logical Constraints is an
inconsistent case by design: Blawx answers nothing, and so does the twin,
whose explanation of the empty answer is the constraint.

## The published twins

`examples/migration/blawx/` holds the twins of the fifteen example projects
of Blawx 1.6.22-alpha (commit `3de892f6`, 18 October 2023, by Lexpedite Legal
Technologies). Each folder has the twin, its ledger (`<name>.ledger.md`),
and in `sources/` the project file unchanged, the text of the Act that the
translator took out of it, and Blawx's MIT licence (`BLAWX_LICENSE`), which
covers the project and the twin made from it. The translator, how to rebuild
the twins and the record of its development are in
[`migration/blawx/README.md`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/blawx/README.md).

## See also

- Blawx: [Blawx on GitHub](https://github.com/Lexpedite/blawx), with its README and example projects
- [Other systems: importing and exporting](index.md), and [the gallery](gallery.md) of all the translators
- [s(CASP), Prolog and Logical English](scasp.md), for s(CASP) programs that Blawx did not write
- [LegalRuleML](legalruleml.md), whose translator writes overriding rules in the same way
- [The language reference](../reference/language.md): [rule labels and provenance](../reference/language.md#155-rule-labels-and-provenance), [integrity constraints](../reference/language.md#33-integrity-constraints-it-must-not-be-true-that-), [views](../reference/language.md#1710-views-how-a-screen-shows-a-program)
