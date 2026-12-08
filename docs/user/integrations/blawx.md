# Blawx and Logical English

*Kind: migration guide · Audience: authors of Blawx encodings · Status: current (checked 2026-12-08)*

This guide is for people who encode legislation in Blawx and want to see what
their encodings become in Logical English (LE). You know Blawx's blocks,
attributed rules, `overrules` and applicability, its tests, and the s(CASP)
code that Blawx generates for each section; this guide explains the Logical
English side. The translator reads a project of Blawx 1 and writes a *twin*
(see [the ideas you will meet](index.md#the-ideas-you-will-meet)): each rule
of the encoding becomes a rule in the words of your own sentence forms that
cites its section, the text of the Act stays beside the program, and each
test becomes a *scenario* that expects the answer Blawx itself gives. The
translation goes one way only: nothing writes a Blawx project back. Events
and Blawx's list aggregates are not translated
([What is not translated](#what-is-not-translated)).

**Which versions.** The translator reads projects of Blawx 1, the open-source
(MIT) release that you install and run yourself; its last version is
1.6.22-alpha, of October 2023. It does not read Blawx 2 or 3, the hosted
versions at app.blawx.dev. As of October 2026 those keep each project inside
the service, and we found no way to export one, so there is no file to open.

## At a glance

| | |
|---|---|
| Reads | A project exported from Blawx 1 as a `.blawx` file, or the YAML file of one of Blawx's example projects, alone or in a `.zip` |
| Writes | A Logical English program, its ledger, a view of the Act, and in `sources/` the project file and the text of the Act, which the rules cite. No way back to Blawx |
| Needs | Nothing to translate. To compute the expected answers, the server needs Blawx 1.6.22-alpha's reasoner files, Python 3 with PyYAML, and the s(CASP) pack of SWI-Prolog; the hosted service has them |
| Checked against | Blawx's reasoner: the s(CASP) program that Blawx 1.6.22-alpha assembles for a test (its preamble, the project's stored s(CASP) code, the test), run with the s(CASP) pack of SWI-Prolog, version 1.1.4, in September 2026 |
| Result | All 163 expected answers of 15 projects agree with Blawx; 21 more are pending. Details in [How the translation was checked](#how-the-translation-was-checked) |
| Twins | `examples/migration/blawx/`: the 15 example projects of Blawx 1.6.22-alpha |
| Licence of the twins | MIT, the licence of Blawx's example projects (`sources/BLAWX_LICENSE` in each folder) |

## A small example

The smallest example project of Blawx is the Mortality Act, whose text is
one section:

<!-- from: examples/migration/blawx/mortality/sources/mortality.md -->
```
Mortality Act

1. Humans are mortal.
```

Its encoding declares two categories, `human` and `mortal`, and one
attributed rule for section 1; its one test, `Socrates`, states that
socrates is a human and asks who is mortal. These are the lines that matter
of the s(CASP) code that Blawx stored for section 1 and for the test, taken
from the `scasp_encoding` fields of `sources/mortality.yaml` (the other 16
`#pred` lines, the `blawx_category` facts and the block XML are left out):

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

Blawx answers the test with `Anything = socrates`. This is the twin, after
its opening comment and the disclaimer (header omitted):

<!-- from: examples/migration/blawx/mortality/mortality.le lines 19-59 -->
```le
the target language is: prolog.

the templates are:
    *a thing* is a mortal.
    *a thing* is a human; scenario element.

the knowledge base mortality includes:

the text of the Mortality Act is at "sources/mortality.md".

the text of the Blawx project is at "sources/mortality.yaml".

% The Act, section by section.
rule section_1 with provenance the Mortality Act at section 1:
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

The editor also marks the first line with the rule `section_1` and its
citation.

What the translator made of each part:

1. The two `#pred` sentences became *templates*, the sentence patterns that
   name a relation and the types of its arguments (see the
   [glossary](../reference/glossary.md)). Nothing concludes `human`, so it
   is marked `scenario element`: a fact that each scenario states.
2. The three clauses of section 1, `according_to`, `holds` and the plain
   conclusion, became one rule, named after the section and citing it with
   `with provenance`. The editor shows the citation beside the rule and in
   the explanation, and opens the text of section 1 from it.
3. The test became the scenario `socrates`, and Blawx's answer its expected
   answer. The translator also wrote `case_1`, a case that meets every
   condition of the rule, and had Blawx answer it too
   ([Cases written from the rules](#cases-written-from-the-rules)).
4. The view `the act` presents the program to its users in the executive
   view, the editor's screen that runs a program without showing its text
   ([the executive view](../guide/executive-view.md#views)): the facts of the
   case, the answer, its reasons and citations, and a flip, which shows what
   must change for the answer to change.

## Try it

On the hosted service the translators are available to every signed-in
visitor (see [the sign-in](index.md#the-ideas-you-will-meet)). To open a
project of your own:

1. In Blawx, export the project as a `.blawx` file, or take the YAML file of
   one of Blawx's example projects.
2. In Logical English, select **File ▸ Open…** (or **File ▸ Import from
   Another System…**) and choose the file, or a `.zip` that contains it.
3. Read the note that opens with the twin. It gives the ledger's counts and
   how many of Blawx's answers the twin reproduces.
4. Choose a scenario and a query, and click **Query**.
5. Click an answer to open its explanation.
6. Right-click a citation and select **View Original Text** to see the
   section, or select **File ▸ Show the Original…** to see the project file
   and the text of the Act.
7. Select **Misc ▸ Open Executive View** and choose `the act` among the
   **Views:** to use the program as its users would.

The editor reads a file as Blawx when it contains a `blawx.ruledoc`. To open
the example above instead, follow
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
| an attribute or a relationship, with its `#pred` sentence | a template in the words of the sentence, its places typed and in the order of the sentence | Blawx's possessive `@(X) 's facial hair is …` becomes `the facial hair of *a person* is …` |
| an attributed rule, `according_to(S, P, …) :- Body` | a rule that concludes P, named after section S and citing it: `rule section_4 with provenance the Rock Paper Scissors Act at section 4:` | |
| `holds` and the plain conclusion, and their `% BLAWX CHECK DUPLICATES` copies | nothing: they are folded into the rule | |
| `overrules`: `blawx_defeated(S, P, …) :- holds(S2, P2, …)` | a condition of S's rule: `it is not the case that <P2> under section_S2` | See [Overrules](#overrules) |
| logical negation, `-P(…)` | the opposite form of P's template: `; opposite: *a thing* cannot fly` | |
| default negation, `not P(…)` | `it is not the case that` | |
| applicability, `blawx_applies(S, X)` | `section_5 applies to *a thing*`, with its opposite `does not apply` | |
| facts in a section | facts that cite the section: `rock beats scissors, as stated in the Rock Paper Scissors Act at section 3 a.` | |
| `#abducible P(…)` in a section | `; unknown` on P's template: a sentence the reasoner may assume | |
| a constraint, `false :- Body` | an integrity constraint, `it must not be true that …` | A case whose facts break it answers nothing, as in Blawx |
| comparisons of numbers, dates and durations | comparisons | |
| `date_add` | an assignment (`M = T - N`), in the direction its bound values allow | |
| a date, a datetime, a duration | a number of seconds since 1970, as Blawx stores it | See [Differences in meaning](#differences-in-meaning) |
| `blawx_today`, `blawx_now` | a fact of the day the twin was written | Marked *approximated* in the ledger |
| `blawx_as_of`, `blawx_during`, `blawx_not_interrupted` for each predicate | nothing | No project reads them; the ledger counts them |
| a test: its facts and its `?-` query | a scenario and a query, which expect Blawx's answer | |

### Overrules

In Blawx's example projects, a section that overrules another always
concludes the opposite (`flies` against `-flies`, `may_accept` against
`must_not_accept`), never another value of the same attribute. So the
translator writes `overrules` as plain rules: the overruled rule gets one
condition for each section that can defeat it, and each defeating section
concludes "under" its own section, so that the program can say which section
a conclusion comes from. The New Bird Act reads "2. Birds fly. 3. Despite 2,
penguins do not fly, subject to 4. 4. Penguins on planes can fly. 5. Despite
3, cartoon penguins with jetpacks can fly". Blawx stored this s(CASP) code
for sections 2 and 3 (from the `scasp_encoding` fields of
`examples/migration/blawx/bird/sources/bird.yaml`, without the `#pred`
lines):

```prolog
according_to(sec_2_section,flies,A) :- bird(A).
holds(sec_2_section,flies,A) :- according_to(sec_2_section,flies,A), not blawx_defeated(sec_2_section,flies,A).
flies(A) :- holds(sec_2_section,flies,A).

blawx_defeated(sec_2_section,flies,A) :- holds(sec_3_section,-flies,A).
blawx_defeated(sec_3_section,-flies,A) :- holds(sec_4_section,flies,A).
according_to(sec_3_section,-flies,A) :- penguin(A).
holds(sec_3_section,-flies,A) :- according_to(sec_3_section,-flies,A), not blawx_defeated(sec_3_section,-flies,A).
-flies(A) :- holds(sec_3_section,-flies,A).
```

and section 5 adds `blawx_defeated(sec_3_section,-flies,A) :-
holds(sec_5_section,flies,A).` The twin writes the same as:

<!-- from: examples/migration/blawx/bird/bird.le lines 43-57 -->
```le
rule section_2 with provenance the New Bird Act at section 2:
a thing can fly if
    the thing is a bird
    and it is not the case that the thing cannot fly under section_3.

rule section_3 with provenance the New Bird Act at section 3:
a thing cannot fly under section_3 if
    the thing is a penguin
    and it is not the case that the thing can fly under section_4
    and it is not the case that the thing can fly under section_5.

% What section 3 concludes holds.
rule section_3_conclusion with provenance the New Bird Act at section 3:
a thing cannot fly if
    the thing cannot fly under section_3.
```

`the thing cannot fly under section_3` is Blawx's
`holds(sec_3_section,-flies,A)`: it already includes section 3's own
defeats. Because no defeat in these projects comes back to the section it
started from, the negations are stratified, and Logical English's default
Prolog engine gives the same answers as Blawx's s(CASP) reasoner. A project
with a cycle of defeats would need `the target language is: scasp.` (see
[s(CASP), Prolog and Logical English](scasp.md)).

### Cases written from the rules

Most of the tests in Blawx's example projects state no facts: they are
starting points for the scenario editor, and check little more than that
nothing follows from nothing. So the translator also writes cases from the
rules, and Blawx's reasoner answers them in the same way as a test. For each
rule there is a case that meets all its conditions (`case_1`), with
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
expects Blawx's answer and says so in a `NOTE` in the scenario; its fact
`section_5 does not apply to pingu under section_5_pingu` is one that no rule
reads, which the verifier reports.

The other differences are these:

- **Opposite forms.** Under the Prolog engine, an opposite form is a separate
  predicate, and nothing stops a program from proving both a sentence and its
  opposite. In s(CASP), `P` and `-P` together are inconsistent. In the example
  projects the defeats keep the two apart, so no answer differs.
- **Dates.** Blawx stores a date as the number of seconds since 1970, and the
  twins keep that number (`bob was born on 946710000`). Such a date is an
  instant, 07:00 UTC for a midnight in Mountain time, not a day. A date that
  Blawx stores in another form (`datetime(2000,1,5,0,0,0)` in the Covid Test
  project) is not a number to Blawx's date predicates, so the rule fails on
  it, in Blawx and in the twin.
- **Today.** `blawx_today` becomes a fact stating the day the twin was
  written, whereas Blawx uses the day it runs. Change that fact before you
  run a test that depends on the date.
- **A rule that defines a category from itself.** Section 34(9)(a) of Rule 34
  has `according_to(…, business, B) :- business(B), B \= practicing_as_a_lawyer`.
  With it, the s(CASP) pack proves nothing to be a business, not even
  `widget_sales`, which the Act states as one; without it, the stated
  businesses are businesses. The rule adds nothing to any stable model, so the
  twin leaves it out, the cases are answered by Blawx's program without it,
  and the ledger says both.
- **Constants that end in `_<digits>`.** The s(CASP) pack reads `bob_1` back
  as `bob`, so for Blawx `bob_1` and `bob_2` are the same individual. The
  generated cases use `person_a` and `person_b` instead; do the same in your
  own scenarios when you compare answers with Blawx.
- **Your own words.** The templates are your `#pred` sentences as Blawx
  wrote them from the blocks, so they read as well as those do (the category
  guards of Rule 34 sit on separate lines, and *the EA* comes into its
  sentences). Section constants keep their underscores (`section_3`,
  `s3_1_a`), because Logical English would split a name at a bracket.

The translator reads the s(CASP) code that the project file stores for each
section; it does not compile the blocks again. Blawx's changelog says, at
1.6.12-alpha, that a section may have to be opened and saved again after the
code generator changes, so the stored code can be older than the release.

## What is not translated

Where the translator cannot state a section, it keeps its s(CASP) code word
for word in a residue block (see
[the ideas you will meet](index.md#the-ideas-you-will-meet)) with the
reason:

- **Events**, `blawx_becomes`, `blawx_initially`, `blawx_ultimately` and the
  rules that use them (the Life Act): one block for each section. A value
  that events change belongs in a Logical English for LPS program, in LPS2,
  or in the periods of the temporal library.
- **List aggregates**, `findall` over Blawx's list predicates (the Lists
  Demonstration).
- **Rules that never apply in Blawx either.** The rules of section
  3(1)(b)(i), (b)(ii) and (c)(ii) of the Old Age Security Act call
  `datetime_add/3` and `not_after/2`, which Blawx 1.6.22-alpha's reasoner does
  not define; the stored code of paragraphs (4) and (5) of Rule 34 does not
  parse, and s(CASP) skips it. Each block says so, and the expected answers
  are those of the Act without these rules, as in Blawx.

An expected answer is *pending* when the twin cannot check it: it stays in
the scenario as a comment with its reason, and counts neither as an
agreement nor as a difference. In the published twins 21 are pending. In 19
of them Blawx's answer depends on assuming facts the case does not state:
three tests let s(CASP) assume `#abducible` facts (in the Rock Paper Scissors,
Siblings and Numerical Constraints projects), and in 16 cases of Rule 34
Blawx's answer needs an assumption the case does not state, which Logical
English would report as an unknown. One answer is symbolic, a variable or a
constraint rather than a value (Old Age Security Act), and one depends on the
residue block of the Lists Demonstration. Without Blawx's reasoner on the
server, a scenario gets its facts but no expected answer, and a second note
says which of the three things in [At a glance](#at-a-glance) is missing.

The translator does not read the scenario editor's data, the interview, or
the Akoma Ntoso documents that Blawx writes; the program cites the Act from
its marked-up text, by section.

## How the translation was checked

Blawx's server is not started. The translator's script `oracle.py` assembles
the s(CASP) program as Blawx 1.6.22-alpha does for a test (Blawx's preamble,
the stored code of every section, and the test or the generated case) and
asks its query of the s(CASP) pack of SWI-Prolog. The answers were computed
in September 2026 with version 1.1.4 of the pack and are kept with the
translator; the ledgers are dated 15 and 23 September 2026. The example suite
of LE2 runs every twin against those answers; the figures below are from its
run of 7 December 2026 (`testSuiteCoreStatus.txt`).

The fifteen projects have 41 tests, and the translator wrote 167 cases from
their rules: 208 scenarios. They carry 184 expected answers, of which 163 are
checked and 21 pending. The other 24 scenarios carry none, because Blawx's
reasoner gave no answer to compare: ten tests of the Old Age Security Act
query `according_to/2`, which Blawx does not define, and end in an error;
the Life Act's two tests query `blawx_during`, which the twin does not have;
one test (Wills Tutorial) asks nothing; and eleven of Rule 34's cases ran
out of time in Blawx's reasoner.

| Project | Blawx tests | Generated cases | Expected answers, all agreeing | Pending | Ledger: encoded / approximated / residue |
|---|---|---|---|---|---|
| Beard Tax (`beard_tax`) | 1 | 12 | 13 | 0 | 17 / 0 / 0 |
| New Bird Act (`bird`) | 4 | 13 | 17 | 0 | 25 / 0 / 0 |
| Covid Test (`covid_test`) | 3 | 0 | 3 | 0 | 18 / 0 / 0 |
| Life Act (`life_act`) | 2 | 0 | 0 | 0 | 5 / 0 / 5 |
| Lists Demonstration (`list_demo`) | 1 | 0 | 0 | 1 | 6 / 0 / 1 |
| Logical Constraints (`logical_constraints`) | 1 | 0 | 1 | 0 | 9 / 0 / 0 |
| Mortality Act (`mortality`) | 1 | 1 | 2 | 0 | 7 / 0 / 0 |
| Net 30 (`net30`) | 1 | 0 | 1 | 0 | 7 / 0 / 0 |
| Numerical Constraints (`numerical_constraints`) | 1 | 11 | 11 | 1 | 11 / 1 / 0 |
| Old Age Security Act (`oasa`) | 16 | 15 | 20 | 1 | 58 / 11 / 5 |
| Rule 34, Legal Profession (`r34`) | 1 | 90 | 64 | 16 | 142 / 1 / 2 |
| Rock Paper Scissors Act (`rps`) | 3 | 9 | 11 | 1 | 19 / 1 / 0 |
| Siblings (`siblings`) | 4 | 7 | 10 | 1 | 13 / 1 / 0 |
| Wills (`wills`) | 1 | 9 | 10 | 0 | 10 / 0 / 0 |
| Wills Tutorial (`wills_tutorial`) | 1 | 0 | 0 | 0 | 3 / 0 / 0 |
| **Total** | 41 | 167 | 163 | 21 | |

The Covid Test and Net 30 rules compute with `date_add`, which the case
writer does not solve, so their only expected answers are the projects' own
tests. The one test of Logical Constraints is an inconsistent case by design
(sections 2 and 4 give Bob two ages, section 3 forbids it): Blawx answers
nothing, and so does the twin, whose explanation of the empty answer is the
constraint.

On 8 December 2026 we wrote the Mortality Act's twin again with the
translator, and it is the published twin; `oracle.py`, run that day with
version 2.0.2 of the s(CASP) pack, gives the same answer to its test.

## The published twins

`examples/migration/blawx/` holds the twins of the fifteen example projects
of Blawx 1.6.22-alpha (commit `3de892f6`, 18 October 2023, by Lexpedite Legal
Technologies). Each folder has the twin, its ledger (`<name>.ledger.md`), and
in `sources/` the project file unchanged, the text of the Act that the
translator took out of it, and Blawx's MIT licence (`BLAWX_LICENSE`), which
covers the project and the twin made from it. `MAKING_OF.md` there says how
each file was made. The translator, how to rebuild the twins and the record
of its development are in
[`migration/blawx/README.md`](../../../migration/blawx/README.md).

## See also

- Blawx: [Blawx on GitHub](https://github.com/Lexpedite/blawx), with its README and example projects
- [Other systems: importing and exporting](index.md), and [the gallery](gallery.md) of all the translators
- [s(CASP), Prolog and Logical English](scasp.md), for s(CASP) programs that Blawx did not write
- [LegalRuleML](legalruleml.md), whose translator writes overriding rules in the same way
- [The executive view](../guide/executive-view.md#views) and [why not](../guide/executive-view.md#when-there-is-no-answer-why-not), for the view `the act`
- [The language reference](../reference/language.md): [rule labels and provenance](../reference/language.md#155-rule-labels-and-provenance), [integrity constraints](../reference/language.md#33-integrity-constraints-it-must-not-be-true-that-), [views](../reference/language.md#1710-views-how-a-screen-shows-a-program)
