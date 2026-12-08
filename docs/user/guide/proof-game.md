# The Proof Game — A Teacher's Guide

*Kind: guide · Audience: teachers · Status: current (2026-09-20)*

The **Proof Game** turns a Logical English query (a question to the program) into a
hands-on puzzle. Students do not read a proof: they *build* one, moving rules and
facts together until they have explained **why** an answer is true, or why something
is **not** true. The game makes the central ideas of logical reasoning (rules, facts,
variables, matching, negation, and "for all") visible, as things that students can
move on the screen.

This guide explains the main ideas and how to teach a lesson with the game. You do
not need to know about programming to read it.

---

## 1. What the game is for

To answer a query, Logical English **connects rules and facts together** into a
proof. In the Proof Game, a student rebuilds that chain by hand:

- The **query** (the question) is at the top.
- Below it are the **rules** and **facts** of the knowledge base (the program's set
  of rules and facts), as cards that you can move.
- The student **connects** the cards so that each condition of each rule is
  satisfied, down to plain facts.

When all the parts connect correctly, the proof is **complete**, and the game shows
colours and plays a sound. When two connected cards contradict each other, the game
shows a **clash**. Both kinds of feedback come immediately, so students learn by
trying things out.

The game works for every query in every `.le` knowledge base. The examples in this
guide use
[`examples/moreExamples/happy_dragon.le`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/examples/moreExamples/happy_dragon.le).

---

## 2. Launching the game

To launch the game:

1. Open a knowledge base in the **editor**. The editor sends it to the server
   automatically.
2. In the **Query** tab, select a **scenario** (the set of facts that the reasoning
   uses).
3. Select a **query**.
4. Click the **Proof Game** button.

The game opens in a new window.

> You can also play a query that has **no** answer in the selected scenario. The game
> then builds the proof that the query **fails** (see §6.1).

---

## 3. The board and the pieces

| Piece | What it is | How it behaves |
|-------|-----------|----------------|
| **Query card** (top) | The question to answer, for example *"which dragon is happy"* | Has one socket below it, for the rule or fact that answers the question. |
| **Rule card** | A rule from the knowledge base: a **head** at the top, and below it one **condition** box for each condition of the body | Its head connects **upward** into the thing that it helps to prove. Each condition has a socket that you must fill. |
| **Fact card** | A plain fact from the scenario or the knowledge base | Connects upward to satisfy a condition. Facts have no conditions. A branch of the proof ends at a fact. |
| **Assumption card** (dashed amber border) | An **assumable** statement: a template (a sentence pattern with slots for values) that has the declaration `; assumable`, or a line *"it is unknown whether …"* in a scenario | Works as a fact, but nothing *proves* it: when you connect the card, you **assume** that the statement is true. The game uses assumption cards for **abduction**, which explains something observed by assuming a cause for it: *"the grass is wet"* because we assume that *"it rained"*. |
| **FAIL card** (a red stop sign) | "This is not true" | Satisfies a **negation**, that is, a condition *"it is not the case that …"*. In a game for a query that has no answer (§6.1), it also says that nothing could prove a goal. |

**Connections** are arrows. To make one, drag from a card's **output** (its top) to a
**condition socket** (the bottom of a condition box). An arrow means *"this card
gives that condition."*

### Colours and feedback

- Each **predicate** (a kind of statement that the program can make, for example
  *is a dragon* or *is happy*) has its own colour, listed in the **Predicates
  Legend**. The colours help students find the cards that can connect.
- **Green** = part of a complete proof.
- **Red (clash)** = two connected cards disagree about the person or thing that they
  talk about. (A variable cannot be two things at the same time.)
- **Dark red (failing)** = a card that shows that something **fails** (see §6).

---

## 4. The central idea: matching and bindings

Most rules talk about *some* person, dragon or thing through a **variable**, a
phrase such as *"a creature"* or *"a dragon"*. A fact talks about a **specific**
person or thing, for example *"alice"*.

When you connect a fact to a condition, the game **binds** the variable to the fact's
value, and the text on the cards changes to show it. For example, if you connect
*"alice is a dragon"* to a rule's condition *"a creature is a dragon"*, that creature
becomes **alice** everywhere in the rule.

- If two connections try to bind the same variable to **different** values, you get
  a red **clash**. A clash makes unification visible: the matching of variables to
  values, which every proof depends on.
- A branch of the proof is complete when it ends in **facts**, the things that are
  true in the scenario.
- The game **calculates** some conditions instead of proving them: arithmetic
  (*"the amount is the rent / 2"*), comparisons (*"the rent =< 1000"*) and date
  calculations. No card gives these conditions, so their boxes have no socket, and
  the game calculates them as soon as the connected cards give their inputs. For
  example, if you connect *"the rent of ann is 800"*, the rule's head becomes
  *"the help for ann is 400"*.
- If the calculation is false, the connection clashes, for example a rent of 1200
  under *"the rent =< 1000"*.
- A condition with alternatives, such as *"N >= 3 or N = 2 and the patient is
  flagged"*, keeps its socket for the alternative that a card proves. When the
  calculated alternative is true (a class of 3), you do not have to connect a card.

**Teaching point:** a proof is not one step but a *tree*, with the query at the root,
the rules in the middle and the facts at the leaves. The student grows the tree until
each leaf is a fact.

---

## 5. "For all cases" conditions

Some rules use a "forall" claim: *"for all cases in which … it is the case that …"*.
On a rule card, this condition shows **two sockets**:

- one socket for the **case** ("for all cases in which *a creature is a parent of a
  dragon*"), and
- one socket for the **consequence** ("it is the case that *the other creature is
  healthy*").

To satisfy the condition, the student gives a card for the case, for example the
fact *alice is a parent of bob*, and a card that proves the consequence, for example
the rule that makes *bob* healthy. Together, the two cards show in the simplest way
that the claim is true for this case.

---

## 6. Negation and "failure mode" — proving that something is **not** true

Negation is the most powerful teaching idea of the game.

A rule can contain a condition such as *"it is not the case that the creature
smokes"*. To satisfy it, the student must show that every attempt to prove that the
creature smokes **fails**. There are two ways to do this:

1. **The quick way: a FAIL card.** Move a **FAIL** card, the red stop sign, onto the
   negation socket. The card says "this is not true", and the negation is satisfied.
   The quick way suits younger students, or a first attempt.

2. **The thorough way: build the failure.** Connect the **rule that can prove the
   statement** to the negation socket. The game shows that connection as a dashed
   arrow labelled **"not the case"**, and the rule changes to **failing mode**, in
   dark red: it now explains *why* the statement fails. The student then builds the
   failure below the rule, one condition at a time, until a condition cannot be
   satisfied: a FAIL card at the end of a branch.

**Worked failure (happy_dragon).** Why is *bob smokes* false? First, no fact in the
scenario states that bob smokes. Second, the smoking rule needs a creature that is a
parent of bob, is a dragon, and smokes. Bob's only parent is **alice**, who is a
dragon, but **alice does not smoke**, because no fact states that she smokes and
nobody is a parent of *alice*. The failure tree that the student builds follows
exactly that chain of reasoning:

```
it is not the case that bob smokes
  bob smokes                         (fails)
    a creature is a parent of bob    (there is one — alice — a choice point)
    alice smokes                     (fails)
      a creature is a parent of alice  (fails — there is none)
```

A failure can contain a proof. In
[`examples/moreExamples/collections/logical-thinking-talk/heart_failure.le`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/examples/moreExamples/collections/logical-thinking-talk/heart_failure.le)
(scenario `high_creatinine`, query `withheld`), "the guideline recommends aldosterone
antagonists for Frank" fails because its condition *"it is not the case that Frank
has a contraindication to aldosterone antagonists"* fails, and that negation fails
because the contraindication **is true**. So, below that condition of the failing
card, you put the usual green proof of Frank's contraindication. Each negation turns
the work around: a failure to build becomes a success to build, and the other way
round.

**Teaching point:** you prove "true" and "false" in different ways. A positive proof
needs **one** way to succeed; a negation needs **all** the ways to **fail**. In
failing mode, students see this difference for themselves, without being told.

### 6.1 A query with no answer: playing the failure

The same idea applies to a **whole query that has no answer**. Select such a
scenario and query, and open the game as usual. The toolbar then says *"No answer:
build the proof that this query FAILS"*, and the **query card itself** is in failing
mode, in dark red. Below it, you build a failure, exactly as below a negation:

- a **FAIL** card at each place where nothing could prove a goal, and
- **one failing-mode card for each rule that the reasoner tried**, with the
  condition that failed built below it in the same way.

The proof is complete when you have shown that every possible way to succeed fails.
**Show Proof** builds that answer key here, as in the other games.

A failed query in the game is the counterpart of *Why not* in the editor, which lists
the conditions that a failed query did not satisfy: in the editor, the student reads
the reasons; in the game, the class builds them.

**Worked example.** A claim is payable if it is for an item with code "A1", the item
was furnished to a person, and that person is hypoxemic, plus one more condition. A
person is hypoxemic if the person's saturation is 88 or less. The record states the
item and the person, but no saturation, so the query *"which claim is payable"* has
no answer:

```
which claim is payable                 (fails)
  a claim is payable                   (the rule that tried; its first three
                                        conditions hold, the fourth does not)
    Ann is hypoxemic                   (fails)
      a person is hypoxemic            (the rule that tried)
        the saturation of Ann is a number   (FAIL — the record is silent)
```

**Teaching point:** a query that fails is not an error, and not merely a "no": it is
a conclusion with its own proof, which shows exactly what is missing from the case.

---

## 7. Choosing which answer to prove

A query such as *"which dragon is happy"* often has **more than one** answer, with
very different proofs. When it does, an **"Answer to prove"** list appears in the
toolbar: select the answer that you want the class to work on.

Some answers are true only because something is **assumed** (see the Assumption card),
and the list gives each of them with its assumption. For example, for
[`examples/moreExamples/language/abduction/grass_is_wet.le`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/examples/moreExamples/language/abduction/grass_is_wet.le)
the list gives *"the grass is wet, assuming it rained"* and *"the grass is wet,
assuming the sprinkler was on"*: two **explanations** of the same observation, each
with its own proof to build.

In `happy_dragon.le`, for example:

- **"bob is happy"** is true *vacuously*: Bob is a parent of nobody, so the "for all
  cases" condition has nothing to check. This makes a good first example.
- **"alice is happy"** needs the full failure argument about smoking from §6, a rich,
  advanced example.

When you change the answer, the same cards stay on the board; only the target
changes.

---

## 8. Reusing a rule: the Clone Tool

Sometimes a proof needs the **same rule twice**, most often in a failure tree: in
the example above, the proof uses the smoking rule once for *bob* and again for
*alice*. Because each card connects in only one place, you make a copy of the card.

- The **Clone Tool** button appears **only when the proof of the selected answer
  needs a copy**, so it is not in your way until then.
- Click **Clone Tool** to make it active (it becomes highlighted), then click a card
  to copy it.
- To remove a copy, click it to select it, and press **Delete** (or **Backspace**).
  The game always keeps at least the original of each card.

---

## 9. The toolbar at a glance

| Control | What it does |
|---------|--------------|
| **Answer to prove** | (Appears only when there is more than one answer.) Selects the answer to build a proof for. |
| **No answer: build the proof that this query FAILS** | (Appears only for a query with no answer.) Shows that the whole board is in failing mode. See §6.1. |
| **Child Mode (Hide Text)** | Hides all the words and shows only coloured shapes, so students match cards by **colour and structure**, not by reading. Good for younger students, and to show the *shape* of a proof. Leave the box clear to keep all the words. |
| **Clone Tool** | (Appears only when necessary.) Click to make it active, then click a card to copy it. |
| **Show Proof** | Builds the full proof automatically: the "answer key". Use it to demonstrate, to check a student's attempt, or to show a failure tree that is hard to find. |
| **Auto Layout** | Puts the cards in a tree that is easy to read. |
| **Predicates Legend** | Shows a list of the predicates, each with its colour. |
| **+ / − / ⛶** | Zoom in, zoom out, and fit the board to the screen. |
| **Theme** | Dark, light, or high-contrast. |

When you click a card, the editor also **highlights the related text**, so the class
can connect the puzzle piece to the rule or fact that it came from.

---

## 10. A suggested lesson plan

A lesson of 30–40 minutes with `happy_dragon.le`:

1. **Warm-up (positive proof).** Load the `smoky` scenario and the query `happy`.
   Select the answer **"bob is happy."** Ask the class to connect cards from the query
   down to facts. Explain **matching/bindings** as they work. Let a **clash** happen
   on purpose, and discuss why it is wrong.
2. **"forall" conditions.** Show the *"for all cases"* condition and its two sockets.
   Discuss what it means to check a claim "for each case."
3. **Change the answer.** Change "Answer to prove" to **"alice is happy."** The board
   looks almost the same, but now there is a *negation* to satisfy.
4. **Negation, the easy way.** Satisfy *"it is not the case that bob smokes"* with a
   **FAIL** card. The proof is complete. Ask: *but why does bob not smoke?*
5. **Negation, the real way.** Remove the FAIL card. Connect the **smoking rule** to
   the negation. (Show the label *"not the case"* and the change of colour to failing
   mode.) Use the **Clone Tool** to apply the smoking rule again for *alice*. Continue
   to a **FAIL leaf**. Discuss why, to prove *false*, **all** ways must fail.
6. **Show the answer.** Click **Show Proof**, and compare the result with the class's
   attempt.

---

## 11. Concept glossary for the classroom

- **Query**: the question that we try to answer.
- **Rule**: "if these conditions are true, then this conclusion is true."
- **Fact**: something that is true in the selected scenario.
- **Variable**: a placeholder such as *"a creature"*, which can stand for different
  individuals.
- **Binding / matching (unification)**: when you connect cards, a variable gets a
  specific value. All the reasoning rests on this.
- **Clash**: a contradiction, where a variable would have to be two different things
  at the same time.
- **Proof tree**: the query at the top, the rules in the middle, the facts at the
  bottom.
- **Negation as failure**: something is "not true" exactly when each attempt to prove
  it **fails**. You play a query with no answer in this way, as one full failure
  (§6.1).
- **Assumption / abduction**: you cannot prove an assumable statement, only
  **assume** it. When you use it, you explain an observation with a hypothesis ("the
  grass is wet **if we assume** it rained").
- **Failing mode**: a rule in dark red, which explains a failure, not a success.
- **"for all cases"**: a claim that must be true for each applicable case.

---

*Tip:* Start in **Child Mode**, to show the *shape* of a proof, then show the text, to
connect that shape to the real Logical English sentences. The same board serves a
first lesson about reasoning as well as a serious discussion of negation and
quantification.
