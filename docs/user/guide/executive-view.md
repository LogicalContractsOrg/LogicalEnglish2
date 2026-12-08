# The executive view

*Kind: guide · Audience: users · Status: current (2026-09-16)*

The executive view runs an existing Logical English program for the people who use
it rather than those who write it: they ask it questions, try cases, and read the
reasons for each answer. The executive view does not show the program's text, and it
does not change the program. The page works on a phone and on a desktop computer; on
a phone, tap where this guide says click. The page is at **`/executive`** on the
server (for example `http://localhost:3050/executive`), and the landing page links to
it.

## Contents

- [Choosing a program](#choosing-a-program)
- [Asking a question](#asking-a-question)
- [Reading an answer](#reading-an-answer)
  - [Citations first](#citations-first)
  - [The source viewer](#the-source-viewer)
  - [When there is no answer: why not](#when-there-is-no-answer-why-not)
- [Scenario Variations](#scenario-variations)
- [Views](#views)
- [Links: the address of a result](#links-the-address-of-a-result)
- [From the editor](#from-the-editor)
- [Logging in](#logging-in)
- [Language](#language)

## Choosing a program

When you open `/executive` with nothing added to its address, the page shows a list
of the example programs on the server.

To open a program:

1. Type in **Filter…** to make the list shorter.
2. Click the name of a program.

The program opens. To go back to the list, click the **←** at the top left.

## Asking a question

A program's screen has two lists. The **Scenario** list contains the program's
scenarios (a scenario is a named set of facts that describes one case) and
*(no scenario)*. The **Query** list contains the program's queries, the questions you
can ask it, each shown by its text.

There is no Run button. The program opens on its first scenario and immediately runs
the selected query, and the query runs again whenever you select another item in
either list. The answers appear below the lists.

If problems occurred while the program loaded, the first of them show at the top. If
a program has no queries, the screen says so.

## Reading an answer

Each answer is a card; click it to open its explanation. An answer that is true only
because of an assumption (a fact that the scenario marks as *unknown*) shows those
assumptions after the answer, as *(assuming: …)*.

The explanation is a tree of steps, each indented below the step that it helps to
prove:

- Green shows what the reasoner (the part of the system that finds the answers)
  proved, red what failed, and amber what it assumed.
- A step can be true because something else failed (*it is not the case that …*,
  *for all …*). Such a step keeps those failures closed, behind a small triangle,
  because they record the search, not the reasons.
- A part of the explanation that occurs more than once appears only once, with the
  number of times that it occurred (*×3*), or the words *(shown above)*.

### Citations first

When a program cites its sources, an open answer starts with its **Citations**: the
steps of the proof that cite a document, in the order of the proof. A rule or a table
cites its source with `with provenance`; a fact cites its source with
`as stated in …`, `according to …` or `confer "…"` (see
[the language reference](../reference/language.md) §17.1). Each step shows the
sentence that the reasoner proved, and one line with its source: the rule, the
document, and the quoted text or the place in the document, for example *page 1* or
*paragraph 25*.

- **Copy** puts the numbered list of cited steps on the clipboard, each step with
  its citation.
- **Full explanation ↓** goes to the full tree, closed, below the list.

If the proof of an answer cites nothing, the answer shows the tree immediately.

### The source viewer

A cited step has a **§** button in two cases:

- The server can get the document's text, because the program says where it is,
  with `the text of <document> is at "…"`.
- The document has a published address.

The **§** button opens the document in the source viewer, which marks the cited text.
If the program gives only a web address, the document opens in a new tab.

### When there is no answer: why not

When a query has no answer, the card says *No — no answers for this query.* Under
**Why not**, it shows the conditions that the case did not satisfy. When a program
has more than one way to get to the answer, the card shows only the ways that came
nearest: those in which the most conditions were true before one failed. Each
condition has one of two marks:

- **not stated**: a fact that the case could state, but does not; the record says
  nothing about it.
- **not met**: a test that is false for the values of the case, a fact that the
  case states differently, or a denial whose subject is true.

Next to each condition are the rule that needs it and that rule's citation, and,
after the word *given:*, the facts that the rule compared. A **§** opens the cited
text, as described above. The full explanation of the failure is closed, below.

## Scenario Variations

The **Scenario Variations** button between the two lists opens the editor's
Scenario Variations window on the same program, in a new tab, starting from the
scenario and the query that you selected. There you can change, delete, add or assume
facts, and run queries on the changed case, without changing the program. See
[Scenario Variations](editor.md#scenario-variations) in the editor guide.

## Views

A program can say how its screen must look, in a *view* section at its end (see
[the language reference](../reference/language.md) §17.10, and the tutorial
[LE Views](../tutorials/views.md)). A program with views shows them in a **Views:**
strip at the top. Click a view to open it: it replaces the two lists with its title
and the screen that its author described, which can show:

- the facts of the case in groups, which you can edit;
- the result in large letters;
- the citations or the reasons of the result (*Why not* when the result fails);
- the stage that the result gets to;
- the missing facts;
- the smallest changes that change the result;
- the answers to other questions, as tables;
- a comparison with another scenario;
- the documents next to the facts;
- each case with its result;
- a draft text;
- or an interview, with one question at a time.

**Without a view** shows the lists again.

A program that declares no view gives an **Automatic view**, which the server makes
from the program when you open it. It is the same draft that the editor's
*Generate LE view* button makes, and a note on the screen says so.

A view takes a few seconds to open, because the program must load and the server
must work out the first result. Meanwhile the page says *Opening the view…* and shows
a waiting cursor.

## Links: the address of a result

The address contains everything that the screen shows, so you can bookmark a result
or share it. You can add these parts to the address:

| Parameter | Meaning |
|---|---|
| `program=<name>` | the example program, with its name in the list (for example `citizenship`, `regulatory/eu261_integration`) |
| `scenario=<name>` | the scenario to select |
| `query=<name>` | the query to select |
| `view=<name>` | a view of the program to open; `view=*` opens the automatic view |

Changing the lists changes the address, and so does a view's case list, which sets
`scenario=`. A link that names a program, a scenario and a query runs that query as
soon as it opens. For example:

```
/executive?program=citizenship&scenario=alice&query=one
/executive?program=regulatory/eu261_integration&view=claim%20desk
```

If the address names a scenario or a query that the program does not have, the page
ignores the name and selects the first scenario.

## From the editor

In the editor, **Misc ▸ Open Executive View** opens the program in the executive
view, in a new tab, with the scenario and the query that you selected in the editor.
The new tab shows the program *as it is in the editor*, unsaved changes included, and
the views in its list come from that text too. The **Open the view** link of
*Generate LE view* works in the same way.

The editor passes the text to the executive view through the browser's storage, and
the address contains a `text=` key that names where the text is. If you open such a
link in another browser, the page says that the editor's copy is not in that browser,
and shows the program as you last saved it.

## Logging in

The top right of the page shows **Login**; after you log in, it shows your email
address and **Logout**, as the landing page does. Both send you back to the page that
you were on. Some example programs are available only to users with a specific role:
if you log in with such a role, the list shows those programs, and you can open them
and the documents that they cite.

## Language

The words of the page (buttons, labels and messages) are in the menu language that
you chose in the editor (**Misc → Language**, see
[the editor guide](editor.md#advanced-features)). Until you choose one, the page uses
your browser's preferred language if Logical English has it, and English otherwise.
The program's sentences stay in the program's language.
