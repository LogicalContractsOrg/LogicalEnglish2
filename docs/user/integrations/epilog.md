# Epilog and Logical English

*Kind: migration guide · Audience: Epilog programmers (Stanford's Logic Programming course, Sierra, the Gamemaster games) · Status: current (checked 2026-12-08)*

This guide is for people who write Epilog, the language of Stanford's Epilog
site and of its *Introduction to Logic Programming*, and who want to see their
rulesets and games in Logical English (LE). We assume that you know datasets,
view definitions, operation definitions and the game vocabulary of the Games
page, and we explain only the Logical English side. The translator reads one
Epilog file. A ruleset becomes a *twin* (see
[the ideas you will meet](index.md#the-ideas-you-will-meet)) in which each
view definition is a rule and each view has a query. A file with operation
definitions, a game in particular, becomes a program in *LE for LPS*, the form
of Logical English that runs over time, in which each operation rule is a
causal law. The translation goes one way only: nothing writes Epilog back.
Functional terms, function definitions and list patterns are not translated;
[What is not translated](#what-is-not-translated) says what you get instead.

## Contents

- [At a glance](#at-a-glance)
- [A small example](#a-small-example)
- [Try it](#try-it)
- [How Epilog maps to Logical English](#how-epilog-maps-to-logical-english)
  - [Rulesets](#rulesets)
  - [The wording](#the-wording)
  - [Operation definitions and games](#operation-definitions-and-games)
- [Differences in meaning](#differences-in-meaning)
- [What is not translated](#what-is-not-translated)
- [How the translation was checked](#how-the-translation-was-checked)
- [The published twins](#the-published-twins)
- [See also](#see-also)

## At a glance

| | |
|---|---|
| Reads | One Epilog file: `.epilog`, `.epi`, `.hrf` (a game library of the Games page), or a `.txt` file that reads as Epilog. Rules and data must be in the same file |
| Writes | For a ruleset, a Logical English program with a rule for each view definition and a query for each view. For a file with operation definitions, a program in LE for LPS. With either, a ledger and a copy of the file in `sources/` |
| Needs | Nothing outside Logical English to open a file: the translator has its own reader of Epilog and does not run EpilogJS. A game twin runs in LPS2 (**Run in LPS** in the editor, or the LPS2 IDE) |
| Checked against | EpilogJS, Stanford's interpreter, in the version that the Epilog site served on 31 October 2026: the answers to each view's open query for the rulesets, and the final state after a recorded play for the games |
| Result | In 6 rulesets, 21 of the 22 view queries give EpilogJS's answers and 1 is pending. Of the 75 games that EpilogJS plays within 120 seconds, 71 end in EpilogJS's state, and so do the 2 programs with operations. Rechecked on 8 December 2026; details in [How the translation was checked](#how-the-translation-was-checked) |
| Twins | The rulesets in `examples/migration/epilog/`; the games and the programs with operations in LPS2's `examples/migration/epilog/` |
| Licence of the twins | See [The published twins](#the-published-twins) |

## A small example

The kinship ruleset of the Examples page defines grandparents, ancestors and
childless persons. Its rule sheet:

<!-- from: examples/migration/epilog/kinship/sources/kinship.rules -->
```
gp(X,Z) :- parent(X,Y) & parent(Y,Z)

anc(X,Z) :- parent(X,Z)
anc(X,Z) :- parent(X,Y)& anc(Y,Z)

person(X) :- parent(X,Y)
person(Y) :- parent(X,Y)

isparent(X) :- parent(X,Y)
childless(X) :- person(X) & ~isparent(X)
```

and its data sheet:

<!-- from: examples/migration/epilog/kinship/sources/kinship.data -->
```
parent(art,bob)
parent(art,bea)
parent(bob,cal)
parent(bob,cam)
parent(bea,cat)
parent(bea,coe)
```

The translator wrote the following twin (its first 15 lines, a comment that
names the source and a disclaimer, are omitted here):

<!-- from: examples/migration/epilog/kinship/kinship.le lines 16-81 -->
```le
the target language is: prolog.

the templates are:
    *a thing* is the gp of *a second thing*.
    *a thing* is the anc of *a second thing*.
    *a thing* is a person.
    *a thing* is isparent.
    *a thing* is childless.
    *a thing* is the parent of *a second thing*.

the knowledge base kinship includes:

the text of the ruleset is at "sources/kinship.rules".

a thing is the gp of a second thing if
    the thing is the parent of a third thing
    and the third thing is the parent of the second thing.

a thing is the anc of a second thing if
    the thing is the parent of the second thing.

a thing is the anc of a second thing if
    the thing is the parent of a third thing
    and the third thing is the anc of the second thing.

a thing is a person if
    the thing is the parent of a second thing.

a thing is a person if
    a second thing is the parent of the thing.

a thing is isparent if
    the thing is the parent of a second thing.

a thing is childless if
    the thing is a person
    and it is not the case that the thing is isparent.

scenario dataset is, as stated in the dataset:
    art is the parent of bob.
    art is the parent of bea.
    bob is the parent of cal.
    bob is the parent of cam.
    bea is the parent of cat.
    bea is the parent of coe.
    anc expects answers ["art is the anc of bea", "art is the anc of bob", "art is the anc of cal", "art is the anc of cam", "art is the anc of cat", "art is the anc of coe", "bea is the anc of cat", "bea is the anc of coe", "bob is the anc of cal", "bob is the anc of cam"].
    childless expects answers ["cal is childless", "cam is childless", "cat is childless", "coe is childless"].
    gp expects answers ["art is the gp of cal", "art is the gp of cam", "art is the gp of cat", "art is the gp of coe"].
    isparent expects answers ["art is isparent", "bea is isparent", "bob is isparent"].
    person expects answers ["art is a person", "bea is a person", "bob is a person", "cal is a person", "cam is a person", "cat is a person", "coe is a person"].

query anc is:
    which thing is the anc of which second thing.

query childless is:
    which thing is childless.

query gp is:
    which thing is the gp of which second thing.

query isparent is:
    which thing is isparent.

query person is:
    which thing is a person.
```

The query `childless` in the scenario `dataset` gives four answers: cal, cam,
cat and coe are childless. The editor shows the explanation of each answer as
a tree that opens one level at a time. Written out, the explanation of the
first answer reads:

```
cal is childless, because
    cal is a person, because
        bob is the parent of cal, as stated in the dataset
    and it is not the case that cal is isparent, because
        cal is isparent fails, because
            cal is the parent of a second thing fails
```

The translator made the following of each part of the two sheets:

1. Each relation became a *template*, the sentence pattern that names a
   relation and the kinds of its arguments (see the
   [glossary](../reference/glossary.md)). The words come from the relation's
   name, which is why `isparent(X)` reads "cal is isparent"; see
   [The wording](#the-wording).
2. Each view definition became a rule with the same body, in the same order.
   The negation `~isparent(X)` became `it is not the case that`, which is
   negation as failure, as in Epilog.
3. The data sheet became the *scenario* `dataset`, a named set of facts that
   a query can be run against. Each view has a query, and the scenario
   expects for each query the answers that EpilogJS gave to the view's open
   query on the same two sheets.
4. The line `the text of the ruleset is at …` names the rule sheet, so that
   **File ▸ Show the Original…** can show it beside the twin.

The ledger, `kinship.ledger.md`, lists the five views as *encoded* and reports
that the twin reproduces EpilogJS's answers to all five queries.

## Try it

On the hosted service the translators are available to every signed-in
visitor (see [the sign-in](index.md#the-ideas-you-will-meet)). To open an
Epilog ruleset of your own:

1. Put the rules, and the facts if you want them, in one file whose name
   ends in `.epilog` (or `.epi`). A rule sheet copied from the Epilog site
   can be used unchanged.
2. Select **File ▸ Open…** (or **File ▸ Import from Another System…**), and
   choose the file.
3. Read the note that opens with the twin. For the kinship rule sheet and
   data sheet in one file it reads "kinship: an Epilog ruleset, as Logical
   English (6 elements encoded, 0 approximated, 0 residue), with a query per
   view. The wording is naive (named after the relations): improve it with
   the assistant."
4. Choose a query and click **Query**.
5. Click an answer to open its explanation.
6. Select **File ▸ Show the Original…** to see the Epilog file beside the
   twin.

A file that you open in this way differs from the published twin in two
respects. The facts stay facts of the program, not a scenario, and the ledger
counts them as one element, which is why the note above counts six elements
where the published ledger counts five. The queries have no expected
answers, because nothing in the editor runs EpilogJS. Compare a few answers
with Epilog's, write them into a scenario with `expects answers`, and then
select **Misc ▸ Run the Program's Tests…**.

To open a game, follow the same steps with its `.hrf` library. The twin
declares `the target language is: lps.` and has no play yet, so the note asks
you to add a scenario of moves, one move from each time to the next. For
tic-tac-toe, the first two moves of EpilogJS's recorded play are:

```le
scenario play is:
    the move mark with 1 and 1 is made from 1 to 2.
    the move mark with 3 and 3 is made from 2 to 3.
```

Then click **Run in LPS** (also under **Misc**). The play runs in a new
window, whose timeline shows each move and each *fluent*, a fact that holds
over a period of time, as it changes. A move that is not legal is marked
*refused by a constraint*. A game opened from a file stops at time 20
(`the maximum time is 20.`); raise that number for a longer play. The LPS2
IDE opens the same files with its own **Open…**, through the same translator.

To try the example above instead, open
[the kinship twin](https://le2.logicalcontracts.com/editor/index.html?example=migration/epilog/kinship/kinship&scenario=dataset&query=childless),
which arrives with the scenario and the query of the example selected, and
follow steps 4 to 6. On your own machine, from a checkout of this
repository, the scenario's expectations are checked by

```
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/epilog/kinship/kinship.le', R), print_test_result(R), halt."
```

The guide to [the editor](../guide/editor.md) says more about the query panel
and the explanations.

## How Epilog maps to Logical English

### Rulesets

The table follows the vocabulary of the Epilog site.

| Epilog | Logical English | Note |
|---|---|---|
| a factoid `parent(art,bob)` | a fact, `art is the parent of bob.` | In a published twin, in the scenario `dataset` |
| a view definition `h :- b1 & b2` | a rule `… if … and …` | Several definitions of one view are several rules |
| `~p(X)` | `it is not the case that …` | See [Differences in meaning](#differences-in-meaning) |
| `b1 \| b2` | `… or …` | |
| `same`, `distinct`, `leq`, `less` | `=`, `is not equal to`, `=<`, `<` | |
| `evaluate(plus(X,times(Y,2)),Z)` | `Z = X + Y * 2` | `plus`, `times`, `minus`, `quotient`; more than two arguments are folded |
| `max(A,B)`, `min(A,B)` inside `evaluate` | two rules, one for `A >= B` and one for `A < B` | Logical English arithmetic has no maximum or minimum |
| `countofall(X, p(X) & q(X), N)` | an aggregate: the number of each X such that … | |
| `mutex(X1,…,Xn)` | each pair of the values is different | See the defect under [What is not translated](#what-is-not-translated) |
| `symless(X,Y)`, `symleq(X,Y)` | dropped | See [Differences in meaning](#differences-in-meaning) |
| a functional term, `f(X) := …`, a list pattern `X!L` | a residue block | See [What is not translated](#what-is-not-translated) |
| a view | a query, `which thing is …` | |

### The wording

The translator words each template from the relation's name and the order of
its arguments, not from English: `gp(X,Y)` becomes `*a thing* is the gp of
*a second thing*`, a one-argument relation `isparent(X)` becomes `*a thing* is
isparent`. Where a
one-argument relation types an argument, as `node(X)` does in the graphs
ruleset, the argument is named after it: `*a node* is the p of *a second
node*`. Because the first argument always comes first, a sentence can read
backwards. The mapcoloring data sheet's `color(r1,red)` becomes:

<!-- from: examples/migration/epilog/mapcoloring/mapcoloring.le lines 73-73 -->
```le
    r1 is the color of red.
```

The meaning is unaffected, but you will want better words before you show
the program to anyone. Rename the templates by hand, or ask the LE Assistant
(see [the assistants](../guide/assistants.md)) to propose names.

A constant that is also an English article, such as the column `a` of a
board or a person `a` in Bridge Crossing, is written as the text `"a"` in a
game twin, so that Logical English does not read it as the article. Write it
the same way in a scenario of your own: `the move right with "a" is made from
1 to 2.`

### Operation definitions and games

A file is read as a program with operations when it contains at least one
operation definition (`… :: … ==> …`); otherwise it is read as a ruleset. The
games of the Games page, which are the 81 games of the Gamemaster site
(http://gamemaster.stanford.edu), add to Epilog the relations `role`, `base`,
`action`, `init`, `legal`, `goal` and `terminal`, and define the moves as
operations. The translator reads that vocabulary. It does not read the older
Game Description Language of General Game Playing, which defines the next
state with `next`, `true` and `does` (see [What is not translated](#what-is-not-translated)).

| Epilog | Logical English for LPS | Note |
|---|---|---|
| a base relation that `init` sets or an operation changes (`cell`, `control`) | a fluent | A name used with two arities becomes two templates, known in LPS as `step_1` and `step_2` |
| a move: an operation that no other operation calls, or that `action` declares | an action, worded as a move: `the move mark with *an index* and *a second index* is made` | |
| an operation rule `a :: c ==> e & ~f` | a causal law: `when the move a … is made and c then e and it is not the case that f.` | One law for each operation rule |
| an operation that a move calls (`tick(X)`) | inlined: its conditions and effects join the law of the move | Down to five levels of calls |
| a view over the state (`line`, `open`) | an *intensional fluent*, one that rules derive from other fluents at each time | |
| a view over relations that never change (`index`, `succ`) | a template without time, with its facts and rules | |
| `init(…)` | `initially …`, with the `init` rules evaluated | |
| `legal(mark(M,N)) :- …` | an intensional fluent `the move mark with … is legal`, and a constraint that refuses a move that is not legal | |
| `goal(R,N)`, `terminal` | the intensional fluents `the goal of *a role* is *a number*` and `the game is terminal` | |
| `role(R)`, `base(…)`, `action(…)` | no sentence of their own: they give the kinds of the arguments of the fluents and moves | `action(mark(M,N)) :- index(M) & index(N)` makes mark's arguments indexes |

In tic-tac-toe, the move `mark` is defined by three operation rules
(`examples/migration/epilog/tictactoe/sources/tictactoe.hrf` in LPS2, lines
40-42):

```
mark(M,N) :: control(R)  ==> cell(M,N,R) & ~cell(M,N,b)
mark(M,N) :: control(x) ==> ~control(x) & control(o)
mark(M,N) :: control(o) ==> ~control(o) & control(x)
```

and the translator wrote three causal laws and, from `legal(mark(M,N)) :-
cell(M,N,b)`, a constraint (`tictactoe.le` in the same folder, lines
117-134):

```le
when the move mark with an index and a second index is made
    and a role is a control
then the index cell the second index with the role
    and it is not the case that the index cell the second index with b.

when the move mark with an index and a second index is made
    and x is a control
then o is a control
    and it is not the case that x is a control.

when the move mark with an index and a second index is made
    and o is a control
then x is a control
    and it is not the case that o is a control.

it must not be true that
    the move mark with an index and a second index is made
    and it is not the case that the move mark with the index and the second index is legal.
```

A causal law, like an operation rule, evaluates its conditions in the state
before the move. Epilog applies the deletions before the additions, so a
fluent that one action both deletes and adds is still true afterwards, and
LPS gives the same result.

## Differences in meaning

Negation is the same on both sides. Both read `~` and `it is not the case
that` as negation as failure under the closed-world assumption, and both
expect the program to be stratified, so a view and the rule it became give
the same answers on the same data.

`symless` and `symleq` have no counterpart, because Logical English has no
order on symbols. The translator drops the condition, so the view lists the
pairs that the order excluded as well: each pair in both orders, and, after
`symless`, a value paired with itself where the other conditions allow it.
The ledger marks each view that used them *approximated*. In the published
twins this happens in four games, bridgecrossing, family, jealousy and
missionaries, and in each of them the views concerned are the legality of the
two moves (`legal(left(X,Y))` and `legal(right(X,Y))`). Their twins can
therefore accept moves that Epilog refuses: a pair of persons in the other
order and, where `symless` was dropped, a person paired with themself if
nothing else excludes it. The recorded plays
contain only EpilogJS's legal moves, so all four twins still end in
EpilogJS's state.

A game twin enforces legality but does not pursue it. As a game manager
would, the constraint refuses a move that is not legal, and the program does
not choose moves: every move comes from the scenario. The final state that
EpilogJS reached on the recorded play is a comment just before the scenario
`play`, not an expectation, so **Misc ▸ Run the Program's Tests…** does not
compare it; compare it with the last state on the timeline yourself.

A view with no variables, such as `reflexive :- ~nonreflexive` in the graphs
ruleset, is correct in both languages, but the Logical English verifier warns
about each such rule ("Rule without variables"). The warning can be ignored.

## What is not translated

Where the translator cannot write a sentence in Logical English, it keeps the
Epilog sentence in the twin as a *residue block* (see
[the ideas you will meet](index.md#the-ideas-you-will-meet)), marked
`% RESIDUE <id> BEGIN … END`, and the ledger and the note count it as
*residue*. You can translate a residue block by hand, or with the Contract
Assistant's residue mode (see [the assistants](../guide/assistants.md#the-contract-assistant)).

| Epilog | Residue block | Why |
|---|---|---|
| a sentence with a functional term in an argument (`and(p,q)`, `goodmove(move(U,V,X,Y))`, `init(location(cell(a,1), piece(white,rook,1)))`) | `functional_term_K` | An argument of a Logical English sentence holds a constant, not a term. The game relations `init`, `base`, `action` and `legal` are the exception: their argument is a sentence, which the translator unwraps |
| a function definition `f(X) := …` | `function_definition_K` | Logical English has no user-defined functions in expressions |
| a sentence whose `evaluate` calls any other function (one defined with `:=`, or `rem`, `floor`, …) | `function_call_K` | Only `plus`, `times`, `minus`, `quotient`, `max` and `min` are translated |
| a clause that takes a list apart (`mem(X,X!Y)`) | `list_pattern_K` | |
| `setofall(X, φ, L)` | `aggregate_K` | Not translated: Logical English's `the list of each … such that` keeps duplicates and the order of finding, where `setofall` gives a set |
| a move whose chain of calls is deeper than five operations, or calls itself | `deep_operations_K`, with the operations below that depth | The ledger marks the move *approximated* |
| a state fact of `init` that holds a functional term | `init_terms_1` | |

A relation that only residue sentences define keeps its template and its
query, but the query finds nothing until the block is translated. If
EpilogJS's answers to that query are known, they stay in the scenario as a
comment, as a *pending* answer that counts neither as an agreement nor as a
difference. The only one in the published rulesets is in mapcoloring, whose
`base(color(R,H)) :- region(R) & hue(H)` has a functional term in its head.

The older Game Description Language (`next(F) :- true(G) & does(R,A)`) is
not read as a game. Such a file has no operation definitions, so it opens as
a ruleset in which `next`, `true` and `does` are ordinary relations without
time. No program of the Epilog or Gamemaster sites uses that form. Rewrite the
moves as operation definitions to translate the game. The relations `input`
and `sees`, which no game of the site uses, have no mapping.

A `.txt` file is recognised as Epilog only if it has a rule (`:-`) or an
operation (`::`) and no line ends with a full stop, which would make it
Prolog. A file that holds only facts must therefore be named `.epilog` or
`.epi`. In a `.epilog` file a full stop is a syntax error, as it is for
EpilogJS.

`mutex` has a defect, found on 8 December 2026: the translator writes the
inequalities between new variables instead of the arguments of `mutex`, so
the condition does not constrain the rule. No published twin is affected,
because on the Epilog site `mutex` occurs only in the cryptarithmetic
ruleset and the badsendmoremoney game, which have no twin, and in sophia and
badsophia, inside a sentence that is residue for another reason. Until it is
fixed,
replace `mutex(X,Y,Z)` with `distinct(X,Y) & distinct(X,Z) & distinct(Y,Z)`.

## How the translation was checked

The oracle is EpilogJS, the version that the Epilog site served on
31 October 2026, run under Node.js. The twins were built on 31 October 2026
and checked again on 8 December 2026 with SWI-Prolog 10.1.12 and the LPS2
engine of that date: the kinship twin was rebuilt and came out identical to
the published one, and every test of the translator
(`migration/epilog/test_epilog.pl`) passed, with the results below.

For a ruleset, the unit is a view's query. EpilogJS answers the view's open
query on the rule sheet and the data sheet, and the scenario `dataset`
expects that whole set of answers; a query agrees when the twin gives exactly
the same set. The kinship query `anc`, for example, is one expectation of ten
answers.

| Ruleset (Examples page) | View queries agreeing | Pending |
|---|---|---|
| base (a data sheet without rules: one query for its relation) | 1 of 1 | 0 |
| blocks | 6 of 6 | 0 |
| graphs | 6 of 6 | 0 |
| kinship | 5 of 5 | 0 |
| mapcoloring (our colouring; the site leaves it to the visitor) | 2 of 2 | 1 |
| metalevel (our data sheet; the site gives none) | 1 of 1 | 0 |
| **all six** | **21 of 21** | **1** |

For a game, the unit is a play. EpilogJS plays up to 12 moves, chosen by a
fixed rule from its legal moves (reproducible, not a strategy), and records
the state after each move. LPS2 runs the same moves on the twin, and the twin
agrees when its final state is EpilogJS's final state. The two programs with
operations and no game rules (triples and grapheditor) were checked in the
same way, with operations that we chose applied to their data sheets.

| Games page | Games |
|---|---|
| listed | 81 |
| with an empty library (twoplustwo, badtwoplustwo, sendmoremoney) | 3 |
| translated | 78 |
| not played by EpilogJS within 120 seconds (badqueens, badsendmoremoney, badtictactoe, slow by design) | 3 |
| played by EpilogJS | 75 |
| final state agrees | 71 |
| final state differs: functional terms in the state (skirmish, skirmish1) | 2 |
| final state differs, cause not found (reversum: some colours reversed; ttcc4: some pieces missing) | 2 |

The translator's own reader of Epilog is held to EpilogJS's parser: each of
the 113 texts fetched from the site (rule sheets, data sheets, worksheet
programs and game libraries) is parsed by both, and all 113 give the same
sentences with the same variables.

The Examples page has 23 items. Besides the six rulesets and two programs
above, buttonsandlights and tictactoe are the games of the same names, and
the others have no twin, for the reasons that the catalogue in
[`examples/migration/epilog/README.md`](../../../examples/migration/epilog/README.md)
gives one by one: mostly functional terms (boolean, satisfiability, zebra),
list patterns with infinite open queries (lists, sets, nlp), or no Epilog
text on the page.

## The published twins

`examples/migration/epilog/` holds the six ruleset twins. LPS2's
`examples/migration/epilog/` holds the 71 game twins and the two programs
with operations, each with its library (`.hrf`) and EpilogJS's recorded play
(`<name>.epilog.json`) in `sources/`. LPS2 runs these twins, and its
[gallery](https://lps2.logicalcontracts.com/docs/user/integrations/gallery)
reports their results with a link to
[tic-tac-toe](https://lps2.logicalcontracts.com/ide?example=migration/epilog/tictactoe/tictactoe.le),
whose timeline fills the board move by move.

The files in `sources/` are copies of the texts of the Epilog site, made in
October 2026 and unchanged, except the data sheets of mapcoloring, metalevel
and grapheditor, which are ours and say so in their first lines. The Epilog
texts are the work of the site's authors at Stanford University. They state no
licence; Stanford confirmed in October 2026 that everything on the site
except EpilogJS is public, and the texts and their twins are published on
that basis, each twin with the repository's disclaimer. EpilogJS itself may
be used only by nonprofit research institutions for non-profit purposes and
may not be redistributed, so it is not in either repository: the translator
does not need it, and it is fetched only to rebuild or check twins. Stanford
University did not make or review the translator.

The translator, how to rebuild the twins and how to check a new Epilog
program against EpilogJS are in
[`migration/epilog/README.md`](../../../migration/epilog/README.md) and in the
catalogue's section "Checking a new Epilog program".

## See also

- Epilog: [the Epilog site](http://epilog.stanford.edu/homepage/index.php), its [Examples](http://epilog.stanford.edu/homepage/examples.php) and [Games](http://epilog.stanford.edu/homepage/games.php) pages, the [Vocabulary](http://epilog.stanford.edu/homepage/vocabulary.php) of predefined relations and functions, and the course [Introduction to Logic Programming](http://logicprogramming.stanford.edu)
- [Other systems: importing and exporting](index.md), and [the gallery](gallery.md) of all the translators
- [Logical English for LPS](../reference/lps-target.md), and in LPS2 [the surface language](https://lps2.logicalcontracts.com/docs/user/reference/le-for-lps) and [the IDE](https://lps2.logicalcontracts.com/docs/user/guide/ide)
- [The language reference](../reference/language.md), for templates, rules, negation and aggregates
