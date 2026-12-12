# Epilog and Logical English

*Kind: migration guide · Audience: Epilog programmers (Stanford's Logic Programming course, Sierra, the Gamemaster games) · Status: current (checked 2026-12-12)*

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
Functional terms are not translated;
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
| Result | In 6 rulesets, 21 of the 22 view queries give EpilogJS's answers and 1 is pending. Of the 75 games that EpilogJS plays within 120 seconds, 71 end in EpilogJS's state, and so do the 2 programs with operations. Details in [How the translation was checked](#how-the-translation-was-checked) |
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

<!-- from: examples/migration/epilog/kinship/kinship.le lines 16-80 -->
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
`examples/migration/epilog/kinship/` holds the twin, its ledger and both
sheets.

## Try it

On the hosted service the translators are available to every signed-in
visitor. To open an Epilog ruleset of your own:

1. Put the rule sheet and, if you want the data, the data sheet in one file
   whose name ends in `.epilog` (or `.epi`), one after the other; nothing is
   needed between them. A sheet copied from the Epilog site can be used
   unchanged.
2. Select **File ▸ Open…** (or **File ▸ Import from Another System…**), and
   choose the file.
3. Read the note that opens with the twin. It counts what was translated, for
   example "kinship: an Epilog ruleset, as Logical English (6 elements
   encoded, 0 approximated, 0 residue), with a query per view."
4. Choose a query and click **Query**.
5. Click an answer to open its explanation.
6. Select **File ▸ Show the Original…** to see the Epilog file beside the
   twin.

A ruleset opened in this way differs from a published twin: the facts are
facts of the program rather than a scenario, and the queries have no expected
answers, because nothing in the editor runs EpilogJS. Compare a few answers
with Epilog's, write them into a scenario with `expects answers`, and select
**Misc ▸ Run the Program's Tests…**.

To try the kinship example instead, open
[the kinship twin](https://le2.logicalcontracts.com/editor/index.html?example=migration/epilog/kinship/kinship&scenario=dataset&query=childless),
which arrives with the scenario and the query of the example selected, and
follow steps 4 and 5. On your own machine, from a checkout of this
repository, the scenario's expectations are checked by

```
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/epilog/kinship/kinship.le', R), print_test_result(R), halt."
```

The guide to [the editor](../guide/editor.md) says more about the query panel
and the explanations.

A game is opened in the same way, from its `.hrf` library, and arrives with
`the target language is: lps.` and no play. To run the published
tic-tac-toe twin, which has one:

1. Open [tic-tac-toe in the LPS2 IDE](https://lps2.logicalcontracts.com/ide?example=migration/epilog/tictactoe/tictactoe.le)
   and press **Run**. (From the Logical English editor, a game twin runs with
   the **Run in LPS** button of the query panel, or **Misc ▸ Run in LPS**.)
2. Follow the board on the timeline, which shows each move and each
   *fluent*, a fact that holds over a period of time, as it changes. A move
   that is not legal would be marked *refused by a constraint*.
3. Compare the last state with EpilogJS's, which the twin keeps as a comment
   just before its scenario.

The twin's scenario is EpilogJS's recorded play, and the comment above it is
EpilogJS's state at the end of that play (`tictactoe.le`, lines 147-165, in
LPS2's `examples/migration/epilog/tictactoe/`):

```le
% EpilogJS's state after the play (the twin's final state under LPS2 must be the same):
%   - control(o)
%   - cell(1,1,x)
%   - cell(1,2,x)
%   - cell(1,3,x)
%   - cell(2,1,b)
%   - cell(2,2,b)
%   - cell(2,3,o)
%   - cell(3,1,x)
%   - cell(3,2,o)
%   - cell(3,3,o)
scenario play is:
    the move mark with 1 and 1 is made from 1 to 2.
    the move mark with 3 and 3 is made from 2 to 3.
    the move mark with 1 and 2 is made from 3 to 4.
    the move mark with 2 and 3 is made from 4 to 5.
    the move mark with 3 and 1 is made from 5 to 6.
    the move mark with 3 and 2 is made from 6 to 7.
    the move mark with 1 and 3 is made from 7 to 8.
```

The play comes from `sources/tictactoe.epilog.json`, EpilogJS's record of
the game: the `move` of its k-th step (`mark(1,1)`, `mark(3,3)`, …) is the
k-th line of the scenario, made from time k to time k+1, and the `state` of
its last step is the comment. To play a game that you opened yourself, write
such a scenario. A game opened from a file declares `the maximum time is 20.`;
the published twins stop just after their play (9 for tic-tac-toe). Raise
the number for a play longer than 19 moves.

## How Epilog maps to Logical English

### Rulesets

The table follows the vocabulary of the Epilog site.

| Epilog | Logical English | Note |
|---|---|---|
| a factoid `parent(art,bob)` | a fact, `art is the parent of bob.` | In a published twin, in the scenario `dataset` |
| a view definition `h :- b1 & b2` | a rule `… if … and …` | Several definitions of one view are several rules |
| `~p(X)` | `it is not the case that …` | Negation as failure on both sides |
| `b1 \| b2` in a view body | `… or …` | EpilogJS accepts a disjunction in a body; besttictactoe's `line` uses it |
| `same`, `distinct`, `leq`, `less` | `=`, `is not equal to`, `=<`, `<` | |
| `member(X, [a,b,c])` | `X is in [a, b, c]` | |
| `evaluate(plus(X,times(Y,2)),Z)` | `Z = X + Y * 2` | `plus`, `times`, `minus`, `quotient`; more than two arguments are folded |
| `max(A,B)`, `min(A,B)` inside `evaluate` | two rules, one for `A >= B` and one for `A < B` | Logical English arithmetic has no maximum or minimum |
| `countofall(X, φ, N)`, and `evaluate(countofall(X, φ), N)` | an aggregate: `N is the count of each X such that …` | Both forms; the function form only as the whole expression of `evaluate` |
| `mutex(X1,…,Xn)` | each pair of the arguments `is not equal to` | |
| `symless(X,Y)`, `symleq(X,Y)` | dropped | See [Differences in meaning](#differences-in-meaning) |
| `f(X) := E` | a relation with the value as its last place, `*a thing* f *a second thing*`, defined by `E`; a call inside `evaluate` is a condition before the expression that uses its value | `floor`, `ceiling`, `round`, `abs` and `sqrt` are Logical English arithmetic |
| a list pattern `X!L` | lib/lists' sentence, `the list is an item followed by a second list`, and the program includes `lists` | |
| `setofall`, a functional term | a residue block | See [What is not translated](#what-is-not-translated) |
| a view | a query, `which thing is …` | |

### The wording

The translator words each template from the relation's name and the order of
its arguments, not from English: `gp(X,Y)` becomes `*a thing* is the gp of
*a second thing*`, and a one-argument relation `isparent(X)` becomes `*a
thing* is isparent`. Where a one-argument relation types an argument, as
`node(X)` does in the graphs ruleset, the argument is named after it: `*a
node* is the p of *a second node*`. The first argument always comes first,
so the words "the color of" put mapcoloring's `color(r1,red)` the wrong way
round:

<!-- from: examples/migration/epilog/mapcoloring/mapcoloring.le lines 73-73 -->
```le
    r1 is the color of red.
```

The meaning is right; only the words are poor. Renaming the template to
`*a region* is coloured *a hue*` gives `r1 is coloured red.` Rename templates
by hand, rewriting the sentences that use them, or ask the LE Assistant (see
[the assistants](../guide/assistants.md)) to propose names. The tic-tac-toe
example below shows a game reworded in this way.

### Operation definitions and games

A file is read as a program with operations when it contains at least one
operation definition (`… :: … ==> …`); otherwise it is read as a ruleset. The
games of the Games page (81 games as listed on 31 October 2026, the same as
those of the Gamemaster site, http://gamemaster.stanford.edu) add to Epilog
the relations `role`, `base`, `action`, `init`, `legal`, `goal` and
`terminal`, and define the moves as operations. The translator reads that
vocabulary. It does not read the `next`/`true`/`does` form of the Game
Description Language (see [What is not translated](#what-is-not-translated)).

| Epilog | Logical English for LPS | Note |
|---|---|---|
| a base relation that `init` sets or an operation changes (`cell`, `control`) | a fluent | |
| a move: an operation that no other operation calls, or that `action` declares | an action, worded as a move: `the move mark with *an index* and *a second index* is made` | |
| an operation rule `a :: c ==> e & ~f` | a causal law: `when the move a … is made and c then e and it is not the case that f.` | One law for each operation rule |
| an operation that a move calls (`tick(X)`) | inlined: its conditions and effects join the law of the move | Up to five levels of calls; see [What is not translated](#what-is-not-translated) |
| a view over the state (`line`, `open`) | an *intensional fluent*: true at a time when its body holds in the state at that time | The same as an Epilog view evaluated in the current state |
| a view over relations that never change (`index`, `succ`) | a template without time, with its facts and rules | |
| `init(…)` | `initially …`, with the `init` rules evaluated | |
| `legal(mark(M,N)) :- …` | an intensional fluent `the move mark with … is legal`, and a constraint that refuses a move that is not legal | |
| `goal(R,N)`, `terminal` | the intensional fluents `the goal of *a role* is *a number*` and `the game is terminal` | |
| `control(R)`, `step(N)`, `cell(M,N,X)`, the conventional relations of a game | the fluents `*a role* has the move`, `the game is at step *a number*`, `the cell *an index* by *a second index* holds *a mark*`, with the names of the places that the kinds of the arguments give | Each keeps its own name (`; known as cell`), so the timeline shows it; since 12 December 2026. Another relation is worded from its name: `*a thing* is the row of *a second thing*` |
| `role(R)`, `base(…)`, `action(…)` | no sentence of their own: they give the kinds of the arguments of the fluents and moves | `action(mark(M,N)) :- index(M) & index(N)` makes mark's arguments indexes |

In tic-tac-toe, the move `mark` is defined by three operation rules
(`sources/tictactoe.hrf` in LPS2's `examples/migration/epilog/tictactoe/`,
lines 40-42):

```
mark(M,N) :: control(R)  ==> cell(M,N,R) & ~cell(M,N,b)
mark(M,N) :: control(x) ==> ~control(x) & control(o)
mark(M,N) :: control(o) ==> ~control(o) & control(x)
```

The translator wrote three causal laws and, from `legal(mark(M,N)) :-
cell(M,N,b)`, a constraint (`tictactoe.le` in the same folder, lines
117-134):

```le
when the move mark with an index and a second index is made
    and a role has the move
then the cell the index by the second index holds the role
    and it is not the case that the cell the index by the second index holds b.

when the move mark with an index and a second index is made
    and x has the move
then o has the move
    and it is not the case that x has the move.

when the move mark with an index and a second index is made
    and o has the move
then x has the move
    and it is not the case that o has the move.

it must not be true that
    the move mark with an index and a second index is made
    and it is not the case that the move mark with the index and the second index is legal.
```

A causal law, like an operation rule, evaluates its conditions in the state
before the move, and so does the constraint: a move is refused when it is
not legal in the state in which it is made, as a game manager would refuse
it. Epilog applies the deletions before the additions, so a fluent that one
action both deletes and adds is still true afterwards, and LPS gives the same
result.

With templates renamed by hand, the first two laws read as follows. We ran
this wording, with the third law and a two-square board, in LPS2, and two
moves end with x on one square, o on the other and x to play, as in Epilog:

```le
the actions are:
    a mark is made at row *an index* and column *a second index*; known as mark.

the fluents are:
    the square at row *an index* and column *a second index* holds *a thing*; known as cell.
    it is the turn of *a role*; known as control.

the knowledge base ttt includes:

when a mark is made at row an index and column a second index
    and it is the turn of a role
then the square at row the index and column the second index holds the role
    and it is not the case that the square at row the index and column the second index holds b.

when a mark is made at row an index and column a second index
    and it is the turn of x
then it is the turn of o
    and it is not the case that it is the turn of x.
```

## Differences in meaning

Negation, and the order in which an action's deletions and additions are
applied, behave as in Epilog. The differences are these.

`symless` and `symleq` have no counterpart, because Logical English has no
order on symbols. The translator drops the condition, so the view also lists
the pairs that the order excluded, and the ledger marks the view
*approximated*. In the published twins this happens in four games,
bridgecrossing, family, jealousy and missionaries, in the legality of the two
moves (`legal(left(X,Y))` and `legal(right(X,Y))`). Their twins can
therefore accept moves that Epilog refuses. The recorded plays contain only
EpilogJS's legal moves, so all four twins still end in EpilogJS's state.

A game twin enforces legality but does not pursue it: the program does not
choose moves, and every move comes from the scenario. EpilogJS's final state
is a comment, not an expectation, so **Misc ▸ Run the Program's Tests…** does
not compare it; compare it with the last state on the timeline.

## What is not translated

Where the translator cannot write a sentence in Logical English, it keeps the
Epilog sentence in the twin as a *residue block*, marked
`% RESIDUE <id> BEGIN … END`, and the ledger and the note count it as
*residue*. You can translate a residue block by hand, or with the Contract
Assistant's residue mode (see [the assistants](../guide/assistants.md#the-contract-assistant)).

| Epilog | Residue block | Why |
|---|---|---|
| a sentence with a functional term in an argument (`and(p,q)`, `goodmove(move(U,V,X,Y))`, `init(location(cell(a,1), piece(white,rook,1)))`) | `functional_term_K` | An argument of a Logical English sentence holds a constant, not a term. The game relations `init`, `base`, `action` and `legal` are the exception: their argument is a sentence, which the translator unwraps |
| a sentence whose `evaluate` calls a built-in function that Logical English arithmetic does not have (`remainder`, …, or an aggregate inside a larger expression) | `function_call_K` | `plus`, `times`, `minus`, `quotient`, `max`, `min`, `floor`, `ceiling`, `round`, `abs`, `sqrt`, the functions the program defines with `:=`, and `countofall` as the whole expression, are translated |
| `setofall(X, φ, L)`, and `evaluate(setofall(X, φ), L)` | `aggregate_K` | Logical English's `the list of each … such that` keeps duplicates and the order of finding, where `setofall` gives a set |
| a move whose operations call operations more than five levels deep, or call themselves | `deep_operations_K` | The block holds the Epilog rules of the operation concerned. The effects reached through calls deeper than five have no causal law, and the ledger marks the move *approximated* |
| a state fact of `init` that holds a functional term | `init_terms_1` | |

A relation that only residue sentences define keeps its template and its
query, but the query finds nothing until the block is translated. If
EpilogJS's answers to that query are known, they stay in the scenario as a
comment, as a *pending* answer that counts neither as an agreement nor as a
difference. The only one in the published rulesets is in mapcoloring, whose
`base(color(R,H)) :- region(R) & hue(H)` has a functional term in its head.

The `next`/`true`/`does` form of the Game Description Language
(`next(F) :- true(G) & does(R,A)`) is not read as a game: such a file has no
operation definitions, so it opens as a ruleset in which `next`, `true` and
`does` are ordinary relations without time. None of the 81 libraries of the
Games page uses that form. Rewrite the moves as operation definitions to
translate such a game. The relations `input` and `sees`, which no game of the
Games page uses, have no mapping.

Known limits of a smaller kind:

- A `.txt` file is recognised as Epilog only if it has a rule (`:-`) or an
  operation (`::`) and no line ends with a full stop. Name a file of facts
  alone `.epilog`.
- A relation used with two numbers of arguments, such as `step(T)` and
  `step(T,X)`, becomes two templates, declared `known as step_1` and `known as step_2`;
  these names appear when LPS2 shows the state.
- A constant that is also an English article, such as the column `a` of a
  board, is written as the text `"a"` in a game twin, so that Logical English
  does not read it as the article. Write it so in a scenario too: `the move
  right with "a" is made from 1 to 2.`
- A view with no variables, such as `reflexive :- ~nonreflexive`, draws the
  verifier's warning "Rule without variables", which can be ignored here.

## How the translation was checked

The oracle is EpilogJS, Stanford's interpreter, in the version that the
Epilog site served on 31 October 2026. The twins were built that day, and the
translator's tests were last run on 8 December 2026 with SWI-Prolog 10.1.12
and LPS2 of that date; [`migration/epilog/README.md`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/epilog/README.md)
records the runs.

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
[`examples/migration/epilog/README.md`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/examples/migration/epilog/README.md)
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
[`migration/epilog/README.md`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/epilog/README.md) and in the
catalogue's section "Checking a new Epilog program".

## See also

- Epilog: [the Epilog site](http://epilog.stanford.edu/homepage/index.php), its [Examples](http://epilog.stanford.edu/homepage/examples.php) and [Games](http://epilog.stanford.edu/homepage/games.php) pages, the [Vocabulary](http://epilog.stanford.edu/homepage/vocabulary.php) of predefined relations and functions, and the course [Introduction to Logic Programming](http://logicprogramming.stanford.edu)
- [Other systems: importing and exporting](index.md), and [the gallery](gallery.md) of all the translators
- [Logical English for LPS](../reference/lps-target.md), and in LPS2 [the surface language](https://lps2.logicalcontracts.com/docs/user/reference/le-for-lps) and [the IDE](https://lps2.logicalcontracts.com/docs/user/guide/ide)
- [The language reference](../reference/language.md), for templates, rules, negation and aggregates
