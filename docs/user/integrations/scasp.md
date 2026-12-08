# s(CASP), Prolog and Logical English

*Kind: migration guide · Audience: s(CASP) and Prolog programmers, and authors of LE1 programs · Status: current (checked 2026-12-08)*

This guide is for logic programmers who know s(CASP), the goal-directed
answer set programming system with constraints, or plain Prolog, and who
want to see what their programs become in Logical English (LE). We assume
stable models, constructive negation, abduction and justification trees, and
explain only the Logical English side. The translator reads a program of
Prolog clauses with s(CASP)'s extensions, including the s(CASP) translations
that LE1, the first Logical English, wrote of its documents, and writes a
*twin*, a Logical English program whose scenarios expect s(CASP)'s own
answers on the source (the terms twin, ledger, residue block and pending
answer are defined in
[the ideas you will meet](index.md#the-ideas-you-will-meet)). There is no
exporter: Logical English shows any program it can state as s(CASP), and can
answer with s(CASP) ([Back to s(CASP)](#back-to-scasp)). List patterns and
the constructs of other answer set programming dialects are not translated.

## At a glance

| | |
|---|---|
| Reads | `.pl`, `.scasp` and `.lp` files: Prolog clauses with s(CASP)'s operators (`#pred`, `#abducible`, `-p`, `not`, `#>` and the other constraint comparisons), and LE1's s(CASP) translations |
| Writes | A Logical English program, its ledger and a copy of the source in `sources/` |
| Needs | Translating needs nothing more. To compute the expected answers, the s(CASP) pack of SWI-Prolog (`library(scasp)`) where the translator runs; the hosted service has it |
| Checked against | s(CASP) for SWI-Prolog run on each source, the pack that reports itself as s(CASP) 1.1.4, September 2026 |
| Result | All 21 expected answers of 15 programs agree; 2 more are pending. Details in [How the translation was checked](#how-the-translation-was-checked) |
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

Run from the pack's folder (`~/.local/share/swi-prolog/pack/scasp` in a
user installation) as `swipl app/scasp.pl -s0 --tree --human abdbirds.pl`,
s(CASP) gives three answers; without `-s0` it stops at the first. Each
abduces only what its derivation touches. The second answer reads:

```
there is no evidence that flies holds for tweety, because
   bird holds for tweety, and
   ab holds for tweety, because
      penguin holds for tweety, because
         it is assumed that penguin holds for tweety, and
         abducible holds for penguin(tweety), because
            abducible holds for penguin(tweety), because
               it is assumed that there is no evidence that o_abducible holds for penguin(tweety)
```

The first abduces `ab(tweety)` directly, and the third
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
selects the s(CASP) engine when the program loads, and `query_1` in the
scenario `the_program` gives the same three answers, each labelled with its
world and what it assumes:

```
world 1 of 3  it is not the case that tweety flies
              assuming tweety is an ab
world 2 of 3  it is not the case that tweety flies
              assuming tweety is a penguin
world 3 of 3  it is not the case that tweety flies
              assuming tweety is a wounded bird
```

The explanation is s(CASP)'s justification, in the words of the templates
and without the `abducible`/`o_abducible` bookkeeping. Copied as text from
the editor, the second world's reads (`x` marks the goal that fails, and the
editor marks `tweety is a penguin` as assumed):

```
x tweety flies
  tweety is a bird
  tweety is an ab
    tweety is a penguin
```

Under Logical English's default Prolog engine, the one that checks the
scenarios, `query_1` gives one answer, "it is not the case that tweety
flies", with one unknown, "tweety is a penguin". That is why the expected
answer ends in `and any unknowns`, which accepts an answer whatever it
assumes.

Three things to notice:

1. Each predicate became a *template*, the sentence pattern of a relation
   (see the [glossary](../reference/glossary.md)). Without `#pred`
   annotations the wording is made from the predicate name, so `ab/1` reads
   `*a thing* is an ab`; the ledger lists every template worded this way.
2. Each `#abducible` became `; unknown` on its template. An abducible that
   also has rules, such as `ab/1`, keeps them. Loading the twin gives the
   verifier's warning `negated_unknown` on `it is not the case that the thing
   is an ab`: a negation over an assumable sentence holds only as an
   assumption, which is the abduction above.
3. The `?-` query became `query_1`. The source has no scenarios, so the
   translator made one, `the_program`, whose expected answer is s(CASP)'s
   answer on the source.

## Try it

On the hosted service the translators are available to every signed-in
visitor. To open a program of your own:

1. Select **File ▸ Open…**. (**File ▸ Import from Another System…** does the
   same, with the file chooser limited to other systems' files.)
2. Choose a `.pl`, `.scasp` or `.lp` file. At least one clause must be a
   fact or a rule.
3. Read the note that appears below the menu bar with the twin. It gives the
   ledger's counts and how many of s(CASP)'s answers on the source the twin
   reproduces.
4. Read the templates, and rename those whose wording was made from a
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
| `-p(X)`, with `#pred -p(X) :: …` | the opposite form of p, a second wording on p's template: `*a thing* can fly; opposite: *a thing* can not fly` | See [Classical negation](#classical-negation) |
| `#abducible p(X)` | `; unknown` on p's template | |
| `:- Body.` or `false :- Body.` | an integrity constraint, `it must not be true that …` | [Language reference §3.3](../reference/language.md#33-integrity-constraints-it-must-not-be-true-that-) |
| `X #> Y`, `#>=`, `#<`, `#=<`, `#<>` | comparisons | |
| `X #= E` | an assignment `X = E` when E is an arithmetic expression, otherwise an equality | See [Differences in meaning](#differences-in-meaning) |
| `?- Goal.` | a query `query_<n>`, asked in every scenario | |
| `is_a/2` | Logical English's own `is a` | |
| `forall/2` defined by the program itself, as LE1 wrote it (`forall(A,B) :- not(wrong(A,B)).` with `wrong(A,B) :- once(A), not(once(B)).`) | a universal, `for all cases in which … it is the case that …` | |
| a Prolog built-in | a `prolog` goal | [Language reference §15.6](../reference/language.md#156-embedded-prolog-goals) |
| a predicate declared `dynamic` with no clauses | a template marked `scenario element`, whose facts each scenario states | |
| `[H|T]` patterns, other dialects' statements | a residue block | See [What is not translated](#what-is-not-translated) |
| `#show`, `#include`, other directives | nothing | |

The translator writes `the target language is: scasp.` when the source has
abducibles, classical negation or denials, or when it is not stratified
(predicates that depend on one another through negation), so that the
editor answers such a program with s(CASP) by default; otherwise it writes
`prolog`.

### Classical negation

s(CASP)'s `-p` becomes an *opposite form*: a second wording declared on p's
template, which rules can conclude. Every opposite form is classical
negation, whatever its words: `*a thing* is not a bird` is `-bird(X)`, not
`not bird(X)`. As a condition it asks for a proof of the opposite form; the
negation as failure of a sentence is always written `it is not the case
that`. The `birds` program of the s(CASP) tests uses both negations:

<!-- from: examples/migration/scasp/birds/sources/birds.pl -->
```prolog
% Given 3 birds, which can fly?

#pred penguin(X) :: '@(X) is a penguin'.
penguin(sam). % sam is a penguin
#pred wounded_bird(X) :: '@(X) is a wounded bird'.
wounded_bird(john). % john is wounded

#pred bird(X) :: '@(X) is a bird'.
bird(tweety). % tweety is just a bird
% penguines and wounded birds are still birds
bird(X) :- penguin(X,Y), s(C).
bird(X) :- wounded_bird(X).

%% #pred ab(X) :: '@(X) is abnormal'.
%% #pred not ab(X) :: '@(X) is not abnormal'.
% penguins and wounded birds are abnormal
ab(X) :- penguin(X).
ab(X) :- wounded_bird(X).

#pred flies(X) :: '@(X) can fly'.
% birds can fly if they are not abnormal
flies(X) :- bird(X), not ab(X).

#pred -flies(X) :: '@(X) can not fly'.
% explicit closed world assumptions
-flies(X) :- ab(X).
-flies(X) :- -bird(X).

-wounded_bird(X) :- not wounded_bird(X).

-bird(X) :- not bird(X).

-penguin(X) :- not penguin(X).

-ab(X) :- not ab(X).


?- flies(X).
```

This is the twin, header omitted:

<!-- from: examples/migration/scasp/birds/birds.le lines 13-73 -->
```le
the target language is: scasp.

the templates are:
    *a thing* is a penguin; opposite: *a thing* is not a penguin.
    *a thing* is a wounded bird; opposite: *a thing* is not a wounded bird.
    *a thing* is a bird; opposite: *a thing* is not a bird.
    *a thing* is an ab; opposite: *a thing* is not an ab.
    *a thing* can fly; opposite: *a thing* can not fly.
    *a thing* is the penguin of *a second thing*.
    *a thing* is a s.

the knowledge base birds includes:

the text of the source program is at "sources/birds.pl".

sam is a penguin.

john is a wounded bird.

tweety is a bird.

a thing is a bird if
    the thing is the penguin of a second thing
    and a third thing is a s.

a thing is a bird if
    the thing is a wounded bird.

a thing is an ab if
    the thing is a penguin.

a thing is an ab if
    the thing is a wounded bird.

a thing can fly if
    the thing is a bird
    and it is not the case that the thing is an ab.

a thing can not fly if
    the thing is an ab.

a thing can not fly if
    the thing is not a bird.

a thing is not a wounded bird if
    it is not the case that the thing is a wounded bird.

a thing is not a bird if
    it is not the case that the thing is a bird.

a thing is not a penguin if
    it is not the case that the thing is a penguin.

a thing is not an ab if
    it is not the case that the thing is an ab.

scenario the_program is, as stated in the source program:
    query_1 expects answers ["tweety can fly"].

query query_1 is:
    which thing can fly.
```

The closed-world rules `-p(X) :- not p(X)` become rules whose condition is
`it is not the case that` and whose conclusion is the opposite form, so the
two negations stay apart. The source's clause
`bird(X) :- penguin(X,Y), s(C).` calls a `penguin/2` and an `s/1` that it
never defines (it probably meant `penguin(X)`). The twin keeps the clause as
it is, with the templates `*a thing* is the penguin of *a second thing*` and
`*a thing* is a s`; nothing makes it true, in s(CASP) or in the twin, so sam
is not a bird and only tweety can fly. The ledger marks both predicates as a
source defect, and the verifier reports them undefined.

### LE1's s(CASP) translations

LE1 compiled each document into an s(CASP) program, with its scenarios as
blocks of clauses inside comments and its queries after the program. The
translator reads all of it, so an LE1 program comes into LE2 through its
s(CASP) translation, with its scenarios and with s(CASP)'s answers as its
tests. This is the smallest one in the pack's tests:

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
program that **See s(CASP)** shows, so it has the source's semantics. The
differences are in Logical English's default engine, Prolog with abduction,
which is also the engine that checks the scenarios.

- **Negation as failure.** Under the Prolog engine, `it is not the case
  that` is negation as failure over SLD resolution. On a program that is not
  stratified it may not terminate, or may give an answer that no stable
  model supports; the verifier warns, and the translator declares such a
  program `scasp`.
- **Classical negation.** Under the Prolog engine, an opposite form is a
  separate predicate, and nothing stops a program from proving both p and
  its opposite. s(CASP) rejects any model with both `p` and `-p`; **See
  s(CASP)** also writes `false :- p(X), -p(X).` for each opposite form, which
  s(CASP) does not need but which states the link.
- **Abduction.** Under the Prolog engine, a `; unknown` sentence is assumed
  when it helps an answer, and the assumptions are listed as the answer's
  unknowns. s(CASP) returns one partial model and justification for each
  derivation of the query, abducing only what that derivation touches, and
  can return the same model more than once; the s(CASP) engine shows each
  distinct one as a world.
- **`#=`.** In s(CASP), `X #= E` is a constraint over rational numbers that
  works in every direction. Under the Prolog engine it is an assignment, so
  E must be computable when the condition is reached. Under the s(CASP)
  engine the twin's comparisons are constraints again.
- **Answers that are constraints.** s(CASP) can answer with a constraint
  such as `A #> 3`. The s(CASP) engine shows it in words, but an expected
  answer is compared as text, so the translator keeps such an expected
  answer pending (the case of `obligation`, below).
- **Constants that end in `_<digits>`.** The pack writes a predicate's arity
  as a `_N` suffix of its name internally, and an atom such as `x_1` comes
  back as `x`: `p(x_1). p(x_2). q(X,Y) :- p(X), p(Y), X \= Y.` has no model.
  Name individuals `person_a` and `person_b` when you compare answers with
  s(CASP).

## What is not translated

Where the translator cannot state a clause, it keeps the clause in the twin
as a residue block, with its reason. Two kinds of clause become residue:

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
pending, with its reason. When a block names nothing that a query could
reach, such as a weak constraint or `#const`, every expected answer of the
program is pending, because s(CASP) ran on the source without it. If s(CASP)
is not installed where the translator runs, each expected answer is pending
with the reason `s(CASP) did not answer on the source`, and the note says so.

## Back to s(CASP)

Right-click in the editor and select **See s(CASP)** to see the whole program
as s(CASP), with a `#pred` annotation for each template, `-p` for the
opposite forms, `#abducible` for the `; unknown` templates and `false :- …`
for the constraints; **Copy** copies it. A program that uses something
s(CASP) cannot state (an aggregate, a `prolog` goal, a decision table, date
arithmetic, `according to`) is refused, with its problems and their lines,
rather than approximated
([s(CASP) reference §8](../reference/scasp.md#8-unsupported-constructs--issues-errors)).
The **Engine:** picker beside **Query** answers with s(CASP) from the same
program, and refuses the same programs; **Misc ▸ Always show engine choice**
and **Misc ▸ Show engine choice only for non-Prolog** decide when the picker
is shown ([s(CASP) reference §1](../reference/scasp.md#1-choosing-the-engine)).
Read back with this translator, the program that **See s(CASP)** writes gave
the same s(CASP) program again for 119 of the 136 core example programs it
could state, on 8 December 2026 with s(CASP) 2.0.2; 15 came back different
(not yet analysed) and 2 stopped the check with an error
([s(CASP) reference §14](../reference/scasp.md#14-reading-scasp-back)).

**See PROLOG** shows the Prolog clause that Logical English compiles the rule
at the cursor into. The clause carries the positions of its words in the
document (`le_at/3`) for the explanations, and runs only inside Logical
English: there is no export to Prolog. Prolog code that a program needs can
be included as a `.pl` resource
([language reference §14.1](../reference/language.md#141-prolog-resources-pl)).

## How the translation was checked

The translator runs each source on the s(CASP) pack in a process of its own
and writes s(CASP)'s answers as the scenarios' expected answers; the twin
must then give the same answers under the Prolog engine. The twins were
built in September 2026 with the pack that reports itself as s(CASP) 1.1.4.
The example suite of LE2 ran every twin against those answers on 7 December
2026:

| Programs | Expected answers, all agreeing | Pending |
|---|---|---|
| 13 LE1 translations (`citizenshiptrust`, `criminaljustice`, `family_le`, `impossibleancestor`, `isdapermissioncorrected`, `itispermittedthat`, `list`, `loanwithcure`, `minicontract`, `obligation`, `simplerps`, `subset`, `turingcomplete`) | 17 | 2 |
| 4 classics of s(CASP) (`abdbirds`, `birds`, `family`, `classic_negation_inconstistent`, the pack's own spelling) | 4 | 0 |

The two pending answers are the only expected answers of their programs.
For `obligation`, s(CASP) answers with a constraint, not a value. For
`loanwithcure`, s(CASP) answers that the borrower defaults on 2016-06-06,
although the program's own cure rule holds on that date, so by the program's
rules the default's "not cured" condition fails. We believe the cause is the
pack's constructive negation over an anonymous variable; we have not yet
reported it to the s(CASP) authors. The twin follows the rules and gives no
default, and keeps s(CASP)'s answer as a pending comment with that reason.
The translator's README has the details and the history of these runs.

## The published twins

`examples/migration/scasp/` holds 17 twins of programs from the tests of the
s(CASP) pack for SWI-Prolog
([SWI-Prolog/sCASP](https://github.com/SWI-Prolog/sCASP), Apache-2.0; its
licence names Joaquín Arias, 2019, and the SWI-Prolog port is Jan
Wielemaker's), copied without change into each twin's `sources/`. Thirteen
are LE1 translations from `test/le_programs`; four are classics from
`test/all_programs`. `MAKING_OF.md` in that folder says where each comes
from. Each twin has its ledger (`<name>.ledger.md`). The twins are under
Apache-2.0, as is this repository. The translator, how to rebuild the twins
and the record of its development are in
[`migration/scasp/README.md`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/scasp/README.md).

## See also

- s(CASP): [s(CASP) for SWI-Prolog](https://github.com/SWI-Prolog/sCASP), [the original for Ciao Prolog](https://gitlab.software.imdea.org/ciao-lang/sCASP); LE1: [LogicalEnglish](https://github.com/LogicalContractsOrg/LogicalEnglish)
- [Other systems: importing and exporting](index.md), and [the gallery](gallery.md) of all the translators
- [s(CASP) on Logical English](../reference/scasp.md), the reference for the engine and for **See s(CASP)**
- [Blawx](blawx.md), which compiles its encodings into s(CASP) and has its own translator
