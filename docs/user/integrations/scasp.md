# s(CASP), Prolog and Logical English

*Kind: migration guide · Audience: s(CASP) and Prolog programmers, and authors of LE1 programs · Status: current (checked 2026-12-08)*

This guide is for logic programmers who know s(CASP), the goal-directed
answer set programming system with constraints of Joaquín Arias and
colleagues, or plain Prolog, and who want to see what their programs become
in Logical English (LE). We assume stable models, constructive negation,
`#abducible`, dual rules and justification trees, and explain only the
Logical English side. The translator reads a program of Prolog clauses with
s(CASP)'s extensions, including the s(CASP) translations that LE1, the first
Logical English, wrote of its documents, and writes a *twin* (see
[the ideas you will meet](index.md#the-ideas-you-will-meet)) whose scenarios
expect s(CASP)'s own answers on the source. There is no exporter in the
other direction, because Logical English already writes any program it can
state as s(CASP) and can answer queries with s(CASP)
([Back to s(CASP)](#back-to-scasp)). List patterns and the constructs of
other answer set programming dialects are not translated
([What is not translated](#what-is-not-translated)).

## At a glance

| | |
|---|---|
| Reads | `.pl`, `.scasp` and `.lp` files: Prolog clauses with s(CASP)'s operators (`#pred`, `#abducible`, `-p`, `not`, `#>` and the other constraint comparisons), and LE1's s(CASP) translations |
| Writes | A Logical English program, its ledger and a copy of the source in `sources/`. No exporter: **See s(CASP)** shows a Logical English program as s(CASP), and the **Engine:** picker answers queries with s(CASP) |
| Needs | Nothing to translate. To compute the expected answers, the s(CASP) pack of SWI-Prolog (`library(scasp)`) where the translator runs; the hosted service has it |
| Checked against | s(CASP) for SWI-Prolog, run on each source: version 1.1.4 of the pack when the twins were built, in September 2026 |
| Result | All 21 expected answers of 15 programs agree; 2 more are pending. Reading back what **See s(CASP)** writes gave the same s(CASP) program for 84 of the 88 example programs it could state (16 September 2026). Details in [How the translation was checked](#how-the-translation-was-checked) |
| Twins | `examples/migration/scasp/`: 17 programs from the tests of the s(CASP) pack, 13 of them LE1 translations |
| Licence of the twins | Apache-2.0, the licence of the s(CASP) pack |

## A small example

`abdbirds.pl` is one of the classic programs in the tests of the s(CASP)
pack. It has three abducibles, a default with an exception, and one query:

<!-- from: examples/migration/scasp/abdbirds/sources/abdbirds.pl -->
```prolog
% Birds with abducibles. If we observe that a bird is abnormal, we can use our
% abducibles to speculate why.

#abducible wounded_bird(X).
#abducible penguin(X).
#abducible ab(X).

% Sam, Tweety and John are birds.
bird(sam).
bird(tweety).
bird(john).

% penguins and wounded birds are abnormal
ab(X) :- penguin(X).
ab(X) :- wounded_bird(X).

% birds that are not abnormal can fly
flies(X) :- bird(X), not ab(X).

?- not flies(tweety).
```

s(CASP) 2.0.2, run as `swipl app/scasp.pl abdbirds.pl` from the pack's
folder, gives three answers to the query, whose models contain `ab(tweety)`
alone, `ab(tweety)` with `penguin(tweety)`, and `ab(tweety)` with
`wounded_bird(tweety)`. This is the twin, after its opening comment and the
disclaimer (header omitted):

<!-- from: examples/migration/scasp/abdbirds/abdbirds.le lines 13-48 -->
```le
the target language is: scasp.

the templates are:
    *a thing* is a bird.
    *a thing* is an ab; unknown.
    *a thing* flies.
    *a thing* is a penguin; unknown.
    *a thing* is a wounded bird; unknown.

the knowledge base abdbirds includes:

the text of the source program is at "sources/abdbirds.pl".

sam is a bird.

tweety is a bird.

john is a bird.

a thing is an ab if
    the thing is a penguin.

a thing is an ab if
    the thing is a wounded bird.

a thing flies if
    the thing is a bird
    and it is not the case that the thing is an ab.

scenario the_program is, as stated in the source program:
    % s(CASP) answers by abducing why tweety does not fly (a penguin, a
    % wounded bird, abnormal): LE lists such an assumption among its unknowns
    query_1 expects answers ["it is not the case that tweety flies"] and any unknowns.

query query_1 is:
    it is not the case that tweety flies.
```

Because the twin declares `the target language is: scasp.`, the editor
selects the s(CASP) engine when the program loads. In the scenario
`the_program`, `query_1` then gives the same three answers as s(CASP) on the
source, each labelled with its world and what it assumes:

```
world 1 of 3  it is not the case that tweety flies
              assuming tweety is an ab
world 2 of 3  it is not the case that tweety flies
              assuming tweety is a penguin
world 3 of 3  it is not the case that tweety flies
              assuming tweety is a wounded bird
```

The explanation of an answer is s(CASP)'s justification tree, in the words
of the templates. Copied as text from the editor, the second world's reads:

```
x tweety flies
  tweety is a bird
  tweety is an ab
    tweety is a penguin
```

The root is the negated goal, marked `x` as a sentence that fails: tweety
does not fly because tweety is a bird and is abnormal, and is abnormal
because tweety is a penguin, which the editor marks as assumed.

What the translator made of each part:

1. Each predicate became a *template*, the sentence pattern that names a
   relation and the types of its arguments (see the
   [glossary](../reference/glossary.md)). The source has no `#pred`
   annotations, so the wording is made from the predicate names, which is
   why `ab/1` reads `*a thing* is an ab`. Rename it to `*a thing* is
   abnormal` and the twin reads better; the ledger lists every template the
   translator worded this way.
2. Each `#abducible` became `; unknown` on its template, which marks a
   sentence the reasoner may assume (`; assumable` is the same addition,
   [language reference §2.1.4](../reference/language.md#214--assumable)).
   An abducible that also has rules, such as `ab/1`, keeps them.
3. `not` became `it is not the case that`. The `?-` query became `query_1`,
   and since the source has no scenarios, the translator made one,
   `the_program`, whose expected answer is s(CASP)'s answer on the source. The
   comment and `and any unknowns` were added to the published twin on
   21 November 2026, when Logical English's own engine started to list such
   assumptions (see [How the translation was checked](#how-the-translation-was-checked)).

## Try it

On the hosted service the translators are available to every signed-in
visitor (see [the sign-in](index.md#the-ideas-you-will-meet)). To open a
program of your own:

1. Select **File ▸ Open…** (or **File ▸ Import from Another System…**).
2. Choose a `.pl`, `.scasp` or `.lp` file. At least one clause must be a
   fact or a rule.
3. Read the note that opens with the twin. It gives the ledger's counts and
   how many of s(CASP)'s answers on the source the twin reproduces.
4. Read the templates first, and rename those whose wording was made from a
   predicate name.
5. Choose a scenario and a query, check the engine in the **Engine:** picker
   beside **Query**, and click **Query**.
6. Click an answer to open its explanation.
7. Select **Misc ▸ Run the Program's Tests…** to check every expected answer,
   or **File ▸ Show the Original…** to see the source beside the twin.

To open the example above instead, follow
[`https://le2.logicalcontracts.com/editor/index.html?example=migration/scasp/abdbirds/abdbirds`](https://le2.logicalcontracts.com/editor/index.html?example=migration/scasp/abdbirds/abdbirds)
and start at step 5; the other twins are under **File ▸ Open example from
server...**, in `migration/scasp/`. In a local checkout of LE2, this command
runs the twin's scenario:

```sh
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/scasp/abdbirds/abdbirds.le', R), print_test_result(R), halt."
```

## How s(CASP) and Prolog map to Logical English

| s(CASP) or Prolog | Logical English | Note |
|---|---|---|
| `#pred p(X,Y) :: '@(X:person) is born in @(Y:place)'` | the template `*a person* is born in *a place*` | The wording is kept as written, typing errors included. Several `#pred` wordings of one predicate become synonyms |
| a predicate with no `#pred` | a wording from its name: `parent(X,Y)` gives `*a thing* is the parent of *a second thing*`, `flies(X)` gives `*a thing* flies` | An unannotated argument takes the type of an annotated one that its variable fills in the same clause |
| a fact, a rule | a fact, a rule | |
| `not p(X)` | `it is not the case that` | |
| `-p(X)`, with `#pred -p(X) :: …` | the opposite form of p: `*a thing* can fly; opposite: *a thing* can not fly` | See [Classical negation](#classical-negation) |
| `#abducible p(X)` | `; unknown` on p's template | |
| `:- Body.` or `false :- Body.` | an integrity constraint, `it must not be true that …` | [Language reference §3.3](../reference/language.md#33-integrity-constraints-it-must-not-be-true-that-) |
| `X #> Y`, `#>=`, `#<`, `#=<`, `#<>` | comparisons | |
| `X #= E` | an assignment when E is an expression and X is not yet bound, otherwise an equality | |
| `?- Goal.` | a query `query_<n>`, asked in every scenario | |
| `is_a/2` | Logical English's own `is a` | |
| a program's own `forall/2` (by double negation) | a universal, `for all cases in which … it is the case that …` | |
| a Prolog built-in | a `prolog` goal | [Language reference §15.6](../reference/language.md#156-embedded-prolog-goals) |
| a predicate declared `dynamic` with no clauses | a template marked `scenario element`, whose facts each scenario states | |
| `[H|T]` patterns, other dialects' statements | a residue block | See [What is not translated](#what-is-not-translated) |
| `#show`, `#include`, other directives | nothing | Not program content |

The translator writes `the target language is: scasp.` when the source has
abducibles, classical negation or denials, and `prolog` otherwise.

### Classical negation

s(CASP)'s `-p` becomes an *opposite form*: a second wording declared on p's
template, which rules can conclude. In the `birds` program of the s(CASP)
tests, `flies/1` has both forms:

<!-- from: examples/migration/scasp/birds/sources/birds.pl lines 20-27 -->
```prolog
#pred flies(X) :: '@(X) can fly'.
% birds can fly if they are not abnormal
flies(X) :- bird(X), not ab(X).

#pred -flies(X) :: '@(X) can not fly'.
% explicit closed world assumptions
-flies(X) :- ab(X).
-flies(X) :- -bird(X).
```

The two `#pred` wordings become one template with its opposite, and each
clause a rule:

<!-- from: examples/migration/scasp/birds/birds.le lines 47-55 -->
```le
a thing can fly if
    the thing is a bird
    and it is not the case that the thing is an ab.

a thing can not fly if
    the thing is an ab.

a thing can not fly if
    the thing is not a bird.
```

The template is `*a thing* can fly; opposite: *a thing* can not fly.`
(line 20 of the twin). A condition `the thing can not fly` asks for a proof
of the opposite form, as `-flies(X)` does in s(CASP); it is not
`it is not the case that the thing can fly`.

### LE1's s(CASP) translations

LE1 compiled each document into an s(CASP) program: the sentences became
clauses with `#pred` annotations, each scenario a block of clauses inside a
comment, and the queries followed the program. The translator reads all of
it, so an LE1 program comes into LE2 through its s(CASP) translation, with
its scenarios and with s(CASP)'s answers as its tests. This is the smallest
one in the pack's tests:

<!-- from: examples/migration/scasp/family_le/sources/family-le-scasp.pl -->
```prolog
:-module('family-scasp+http://tests.com', []).
source_lang(en).
% s(CASP) Programming 
:- use_module(library(scasp)).
% Uncomment to suppress warnings
%:- style_check(-discontiguous).
:- style_check(-singleton).
:- set_prolog_flag(scasp_forall, prev).
:- dynamic is_a_parent_of/2, is_a_grandparent_of/2.
#pred is_a_parent_of(B,C) :: ' @(B:person) is a  parent  of  @(C:person) '.
#pred is_a_grandparent_of(B,C) :: ' @(B:person) is a  grandparent  of  @(C:person) '.
is_a_grandparent_of(A, B) :-
    is_a_parent_of(A, C),
    is_a_parent_of(C, B).
/* Scenario one */
is_a_parent_of(john, mary).
is_a_parent_of(mary, john).
% */ 
/** <examples> */
?- is_a_grandparent_of(_102530,_102532).
/* **/
```

and its twin (header omitted):

<!-- from: examples/migration/scasp/family_le/family_le.le lines 13-34 -->
```le
the target language is: prolog.

the templates are:
    *a person* is a grandparent of *a person*.
    *a person* is a parent of *a person*; scenario element.

the knowledge base family_le includes:

the text of the source program is at "sources/family-le-scasp.pl".

a person is a grandparent of a second person if
    the person is a parent of a third person
    and the third person is a parent of the second person.

scenario one is, as stated in the source program at scenario one:
    john is a parent of mary.
    mary is a parent of john.
    query_1 expects answers ["john is a grandparent of john", "mary is a grandparent of mary"].

query query_1 is:
    which person is a grandparent of which second person.
```

The module line, `source_lang/1` and the loader's directives are left out.
A scenario is read whether LE1 commented it out or left it live between
`/* Scenario x */` and `/* % */`, and a rule inside a scenario becomes a rule
of that scenario. LE1 wrote a date as Unix time (`1633737600.0` in a place
of type `date`), which becomes `2021-10-09`. LE1's programs call
`is_days_after/3` without defining it; each call becomes Logical English's
`*a date* is *a number* days after *a date*`, and when the translator runs
s(CASP) on the source it supplies LE1's meaning, 86,400 seconds a day.

## Differences in meaning

Under the s(CASP) engine, a twin is answered by s(CASP) itself, from the
program that **See s(CASP)** shows, so it has the stable model semantics of
the source. The differences are in Logical English's default engine, which
is Prolog with abduction, and in a few readings of the translator.

- **Negation as failure.** Under the Prolog engine, `it is not the case
  that` is negation as failure over SLD resolution. On a stratified program
  this agrees with the stable model; on a program where a predicate depends
  negatively on itself it may not terminate, or may give an answer that no
  stable model supports. The verifier warns about such programs, and the
  translator gives them `the target language is: scasp.` only when they also
  have abducibles, classical negation or denials.
- **Classical negation.** Under the Prolog engine, an opposite form is a
  separate predicate, and nothing stops a program from proving both p and
  its opposite. **See s(CASP)** writes the opposite form back as `-p`, with
  the constraint `false :- p(X), -p(X).`, so under the s(CASP) engine the
  two are inconsistent as in the source.
- **Abduction.** Under the Prolog engine, a `; unknown` sentence is assumed
  when it helps an answer, and the assumptions are listed as the answer's
  *unknowns*; an integrity constraint rejects or repairs an answer whose
  assumptions break it. s(CASP) enumerates one model for each consistent
  choice of the abducibles instead, and the s(CASP) engine shows each as a
  world. The expected answers of the twins are checked under the Prolog
  engine, which is why `abdbirds` expects its answer `and any unknowns`.
- **Answers that are constraints.** s(CASP) can answer `A #> 3` where Prolog
  would need a value. The s(CASP) engine shows such an answer in words; a
  scenario's expected answer is compared as text, so the translator keeps
  such an expectation pending (`obligation`).
- **Constants that end in `_<digits>`.** The s(CASP) pack reads an atom such
  as `x_1` back as `x`, so for s(CASP) `x_1` and `x_2` are the same
  individual. Name individuals `person_a` and `person_b` when you compare
  answers with s(CASP).
- **Disequality with open abducibles.** Version 1.1.4 of the pack can give
  unsound answers for a constraint whose `is different from` (`\=`) still has
  open variables when abducibles are involved; it is sound once the values
  are bound.

## What is not translated

Where the translator cannot state a clause, it keeps the clause in the twin
as a residue block (see
[the ideas you will meet](index.md#the-ideas-you-will-meet)) with its
reason. Two kinds of clause become residue:

- A clause that takes a list apart (`[H|T]`). Logical English has no list
  patterns: restate the definition with an aggregate or `is in`, or keep it
  in an included Prolog resource
  ([language reference §14.1](../reference/language.md#141-prolog-resources-pl)).
  The `list` twin has one such block.
- A statement of another answer set programming dialect, mostly clingo: a
  choice rule `{a;b}.`, a disjunctive head `a ; b.`, cardinality bounds
  `1 { … } 1`, `#count`, ranges `1..n`, weak constraints `:~` and `#const`.
  Each becomes a block `not_scasp_<n>` with its text and line. A choice is
  usually restated with abducibles, or as one rule per alternative with a
  negated condition.

An expected answer whose query depends on what a residue block concludes is
*pending*: it stays in the scenario as a comment that gives the reason, and
counts neither as an agreement nor as a difference. When a block names
nothing that a query could reach, such as a weak constraint or `#const`,
every expected answer of the program is pending, because s(CASP) ran on the
source without it. If s(CASP) is not installed where the translator runs, each
expected answer is pending with the reason
`s(CASP) did not answer on the source`, and the note says so.

## Back to s(CASP)

There is no **File ▸ Export** to s(CASP). Right-click in the editor and
select **See s(CASP)** to see the whole program as s(CASP), with a `#pred`
annotation for each template, `-p` for the opposite forms, `#abducible` for
the `; unknown` templates and `false :- …` for the constraints; **Copy**
copies it. A program that uses something s(CASP) cannot state (an aggregate,
a `prolog` goal, a decision table, date arithmetic, `according to`) is
refused, with the list of its problems and their lines, rather than
approximated ([s(CASP) reference §8](../reference/scasp.md#8-unsupported-constructs--issues-errors)).
The **Engine:** picker beside **Query** answers with s(CASP) from the same
program, and refuses the same programs; **Misc ▸ Always show engine choice**
and **Misc ▸ Show engine choice only for non-Prolog** decide when the picker
is shown ([s(CASP) reference §1](../reference/scasp.md#1-choosing-the-engine)).

**See PROLOG** shows the Prolog clause that Logical English compiles one rule
into, for the rule at the cursor. That clause carries the positions of its
words in the document (`le_at/3`) for the explanations, and runs only inside
Logical English: there is no export to Prolog. Prolog code that a program
needs can be included as a `.pl` resource
([language reference §14.1](../reference/language.md#141-prolog-resources-pl)).

## How the translation was checked

**Against s(CASP).** The translator runs each source on the s(CASP) pack of
SWI-Prolog, in a process of its own, and writes s(CASP)'s answers as the
scenarios' expected answers; the twin's own engine must then give the same
answers. The twins were built with version 1.1.4 of the pack, and their
ledgers are dated 23 September 2026. The example suite of LE2 runs every twin
against those answers; the figures below are from its run of 7 December 2026
(`testSuiteCoreStatus.txt`).

| Programs | Expected answers, all agreeing | Pending |
|---|---|---|
| 13 LE1 translations (`citizenshiptrust`, `criminaljustice`, `family_le`, `impossibleancestor`, `isdapermissioncorrected`, `itispermittedthat`, `list`, `loanwithcure`, `minicontract`, `obligation`, `simplerps`, `subset`, `turingcomplete`) | 17 | 2 |
| 4 classics of s(CASP) (`abdbirds`, `birds`, `family`, `classic_negation_inconstistent`) | 4 | 0 |

In all, the twins agree with s(CASP) on the 21 expected answers that could be
checked, in 15 programs; the other two programs have only a pending answer
each. For `obligation`, s(CASP) answers with a constraint, not a value. For
`loanwithcure`, it answers that the borrower defaults on 2016-06-06,
although the program's own cure rule holds on that date (asked alone,
`cures_the_failure_of_on_or_before(the_borrower, obligation2, …)` succeeds),
so by the program's rules the default's "not cured" condition fails. We
believe the cause is the pack's constructive negation over the anonymous
variable in `is_that/2`, but have not reported it to the s(CASP) authors.
The twin follows the rules and gives no default, and keeps s(CASP)'s answer
as a pending comment with that reason.

On 8 December 2026 we ran `abdbirds.pl` again on version 2.0.2 of the pack,
which gives the three answers shown in [A small example](#a-small-example),
and the twin's three worlds under the s(CASP) engine are the same. The
translator itself, run that day on `abdbirds.pl`, writes the expected answer
without `and any unknowns`; that expectation fails under the Prolog engine,
which now lists the assumption, so the published twin carries the
hand-edited line shown above.

**The way back.** `testing/scasp_roundtrip.pl` takes every program of LE2's
core examples, writes it as s(CASP) as **See s(CASP)** does, reads that back
with this translator, and writes it as s(CASP) again; the two s(CASP)
programs must have the same clauses, abducibles, constraints and `#pred`
wordings, up to the names of variables. The last complete run, on
16 September 2026, covered 88 programs that could be written as s(CASP), and
84 of them came back the same; the four that did not are listed in
[the s(CASP) reference, §14](../reference/scasp.md#14-reading-scasp-back-september-2026).
The collection of examples has grown since to 1,663 programs, and a run over
all of them, started on 8 December 2026, had not finished when this guide
was checked.

## The published twins

`examples/migration/scasp/` holds 17 twins of programs from the tests of the
s(CASP) pack for SWI-Prolog
([SWI-Prolog/sCASP](https://github.com/SWI-Prolog/sCASP), Apache-2.0,
copyright 2019 Joaquín Arias), copied without change into each twin's
`sources/`. Thirteen are LE1 translations from `test/le_programs`; four are
classics from `test/all_programs`. `MAKING_OF.md` in that folder says where
each comes from. Each twin has its ledger (`<name>.ledger.md`). The twins are
under Apache-2.0, as is this repository. The translator, how to rebuild the
twins and the record of its development are in
[`migration/scasp/README.md`](../../../migration/scasp/README.md).

## See also

- s(CASP): [s(CASP) for SWI-Prolog](https://github.com/SWI-Prolog/sCASP), [the original for Ciao Prolog](https://gitlab.software.imdea.org/ciao-lang/sCASP); LE1: [LogicalEnglish](https://github.com/LogicalContractsOrg/LogicalEnglish)
- [Other systems: importing and exporting](index.md), and [the gallery](gallery.md) of all the translators
- [s(CASP) on Logical English](../reference/scasp.md), the reference for the engine and for **See s(CASP)**
- [Blawx](blawx.md), which compiles its encodings into s(CASP) and has its own translator
- [The language reference](../reference/language.md), for templates, `; unknown`, opposite forms and integrity constraints
