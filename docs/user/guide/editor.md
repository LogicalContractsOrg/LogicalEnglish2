# How to use the Logical English 2 web application

*Kind: guide · Audience: users · Status: current (2026-09-20)*

The Logical English (LE) web application is a simple integrated development
environment: one screen where you write a Logical English program, run it, and find
and correct its mistakes.

## Contents

- [How to use the Logical English 2 web application](#how-to-use-the-logical-english-2-web-application)
  - [Contents](#contents)
  - [Getting Started](#getting-started)
  - [Executive Mode (run a program without editing)](#executive-mode-run-a-program-without-editing)
  - [File Operations](#file-operations)
    - [Opening and Saving](#opening-and-saving)
    - [Other systems' files: import and export](#other-systems-files-import-and-export)
    - [Example names, and the names they used to have](#example-names-and-the-names-they-used-to-have)
    - [Saving via URL (Quick Save)](#saving-via-url-quick-save)
    - [Several documents: file tabs](#several-documents-file-tabs)
  - [Writing Logic and Issue Reporting](#writing-logic-and-issue-reporting)
  - [Running Queries](#running-queries)
  - [The Scenario Editor](#the-scenario-editor)
    - [Layout](#layout)
    - [Editing facts](#editing-facts)
    - [Write it in English (LLM-assisted)](#write-it-in-english-llm-assisted)
      - [With a facts background](#with-a-facts-background)
    - [Saving your work](#saving-your-work)
  - [The Query Editor](#the-query-editor)
  - [Scenario Variations](#scenario-variations)
    - [Layout](#layout-1)
    - [Running and sharing](#running-and-sharing)
  - [Generate LE view (LE Assistant)](#generate-le-view-le-assistant)
  - [Explanations and Navigation](#explanations-and-navigation)
    - [Reading the Explanation Tree](#reading-the-explanation-tree)
    - [The Explanation Drill](#the-explanation-drill)
    - [Repeated Sub-explanations](#repeated-sub-explanations)
    - [The Explanation Context Menu](#the-explanation-context-menu)
    - [Explanation Preferences](#explanation-preferences)
    - [Why not: a query with no answer](#why-not-a-query-with-no-answer)
  - [Advanced Features](#advanced-features)
  - [Finding documentation](#finding-documentation)
  - [More guides](#more-guides)

## Getting Started

The landing page (`/`) shows a list of all the example programs. The list puts the
examples in folders that you can open and close. Two optional settings in the
page's web address are useful when you share a link:

*   `?dir=<subdirectory>` shows only one example subdirectory. Examples are
    `/?dir=abduction`, or a folder in a folder, `/?dir=insureLE2/testing`. A
    "[show all]" link goes back to the full list.
*   `?expand=all` opens all the folders.

The folder `private/` is not listed. A program in it opens, without a login, only
when you know its exact name, for example
`/editor/index.html?example=private/acme/contract`. The address `/?dir=private/acme`
shows the programs of the folder `acme`, but `/?dir=private` shows none. The programs
of `private/` do not show in the list of examples, in the search of the examples, in
**File > Open example from server...** or in the browser-only copy of the site. An
unlisted program is not a secret: anybody who has its name can open it. On an
installation that has the private lpsPlus repository, the folder is that repository's
`examples/private/`; without lpsPlus, there is no folder `private/`.

Above the list of examples, a box **searches the examples**, in the same way as the
box below *Documentation* searches the documents. To search the examples:

1. Type some words, or a phrase in quotation marks.
2. Select where to search: everywhere, in the names, in the templates, or in the text.

The programs that match show below the box, best match first, each with the line
that matched. Click a program to see its first lines. To open it in the editor,
double-click it, press Enter or click the *Open* button. The same panel is the
editor's picker (`File > Open example from server...`, below).

Each folder has a small link symbol (🔗) after its name. Click the symbol to copy
the folder's web address, which you can then paste into a message; the symbol shows
"Copied" for a short time. The address is the page with `?dir=<the folder>`, and it
opens the page with that folder open and in view. The browser's **Copy link** command
(on the symbol's right-click menu) copies the same address.

Some folders have a README, a short text that says what is in the folder. Such a
folder has a **📖 About this folder** button after its name, which opens the README in
a panel next to the list without opening or closing the folder. A README says where
to start, gives a short list of steps to try, and links to more documents. A link to a
program in the README opens that program in the editor, and often also selects a
scenario and a question, so that the program is ready to run.

To close the panel, click **Close** or press Escape. The page's address with
`?readme=<the folder>` opens the panel on that folder's README. The link symbol (🔗)
at the top of the panel, and the browser's **Copy link** command on its right-click
menu, copy that address.

The line **Other languages** of the landing page goes to the programs in Português
Lógico, Español Lógico, Français Logique, Italiano Logico and Logisches Deutsch. The guide
[Logical English in other languages](languages.md) says how a program selects its
language.

1.  **Open the editor:** Go to the address of the editor (for example,
    `http://localhost:3050/editor/`).
2.  **The parts of the screen:**
    *   **Top:** A header. The header shows the name of the file that you edit and the
        program that the server loaded.
    *   **Middle:** The writing area. The writing area uses the Monaco editor. It
        shows the words of the language in colours and marks mistakes.
    *   **Bottom:** A panel with tabs. One tab is for Queries and one tab is for the
        LE Assistant.

## Executive Mode (run a program without editing)

Some people only want to **use** a program: ask it questions and try other
scenarios, without writing or changing rules. For them, there is a plain screen at
**`/executive`** (for example `http://localhost:3050/executive`), which also works
well on a phone. The full guide is [The executive view](executive-view.md). In
summary:

- **Select a program.** When you open `/executive` with nothing added to the address,
  the screen shows a list of the example programs. To make the list shorter, type
  some letters. Tap a program to open it.
- **Select a scenario and a question.** The program screen has two pickers:
  **Scenario** (the program's scenarios, or *(no scenario)*) and **Query** (the
  program's queries). There is no "run" button: the query runs on the first scenario
  when the program opens, and again each time that you change a picker. The answers
  show below.
- **See why.** Each answer is a card. Tap the card to open its explanation as an
  indented tree. Green shows the conditions that are true. The tree also shows the
  *unknowns* that the system assumed. Some steps are true only because the
  statement that they deny failed ("it is not the case that …"); the tree keeps
  those failures closed.
- **Citations first.** A program can cite its sources: rules and tables
  `with provenance`, and facts `as stated in …, confer "…"`. For such a program, an
  open answer shows a list of its **cited steps**, in the order of the proof, each
  with the rule, the document and the passage. If the system has the document's
  text, a **§** button opens the passage in it. **Copy** puts the list on the
  clipboard, and **Full explanation** opens the whole tree. A link next to the
  list's heading goes straight down to the tree, past a long list of citations.
- **Why not.** A query with no answer shows a list of the conditions that the case
  did not satisfy, each marked *not stated* (the case does not give the fact) or
  *not met* (the case gives another fact). Each condition also shows the rule that
  needs it, the rule's citation, and the facts that the rule compared.
- **Examine variations.** A **Scenario Variations** button between the two pickers
  opens the full [Scenario Variations](#scenario-variations) window on the same
  program, where you can change facts and compare results.
- **Views.** A program can declare views
  ([the language reference](../reference/language.md) §17.10): screens for its
  users. A program with views lists them at the top. When you select a view, it
  replaces the two pickers with the screen that its author described, which can
  show:
  - the facts of the case in groups,
  - the result in large text, and its citations,
  - the stage that the case gets to,
  - what is missing, and what would change the result,
  - the related documents,
  - each case with its result,
  - an interview that asks one question at a time.

  Add `&view=<name>` to the address to open one view directly. A program with no views
  of its own gives an **Automatic view**, which the executive view makes from the
  program when it opens it (`&view=*`). For how to write a view, see
  [Introducing LE Views](../tutorials/views.md).
- **Login.** The top right shows **Login** (or the user and **Logout**). A user whose
  account has the correct licence also sees the private programs
  ([Signing in, and what a licence adds](accounts.md)).

The web address contains everything that the screen shows, so you can share a
result or keep it as a bookmark: `/executive?program=<name>`, and, if necessary,
`&scenario=<name>`, `&query=<name>` and `&view=<name>`. A link that names a program,
a scenario and a query runs the query as soon as the page opens. The executive view
only reads the program; it never changes it.

## File Operations

### Opening and Saving

New and Open each put the document in a new tab. Save and Save As work on the tab
that is in front (see [file tabs](#several-documents-file-tabs) below).

Each menu item has a tooltip that says what the item does: put the mouse pointer on
the item to see it.

*   **New File:** `File > New` opens a new, empty document.
*   **Open Local File:** `File > Open...` loads a `.le` file from your computer.
    It also opens the files of other systems that the server can translate: the
    server translates such a file into a new tab, with a note that says what it did.
    The same file always gives the same translation. A part of the file that the
    server cannot translate stays in the program as a `% TODO` comment, in the
    original's words. The server keeps the translation, and everything that it
    includes or cites, for one day. See
    [Other systems' files](#other-systems-files-import-and-export) below.
*   **Import from Another System:** `File > Import from Another System…` does the same
    translation, but shows only the files of other systems. Its tooltip lists the
    systems that this server can translate from; if there are none, the item is
    hidden.
*   **Show the Original:** `File > Show the Original…` shows, in the source viewer,
    the files that the system converted a program from. By convention, these files
    are in the `sources/` folder next to the program: `File > Open` puts a file that
    you uploaded there when it translates it, and the twins of other systems' programs
    keep their originals there too (the contract of a Solidity twin, the
    configuration files of a Socotra product, the rule documents and rulebase of an
    Oracle Intelligent Advisor project). A single file opens directly; for more
    files, a list shows first. For a program with no `sources/` folder, a message
    says so.
*   **Show the Ledger:** `File > Show the Ledger…` shows the ledger of a program that
    the system translated from another system: a table with one row for each
    element of the source, which says whether the element was translated with its
    meaning unchanged (*encoded*), with a change of meaning (*approximated*, with the
    reason), or not at all (*residue*). The ledger is the file `<program>.ledger.md`
    next to the program. To save a copy, click **Save the Ledger**. For a program
    with no ledger, a message says so.
*   **View Original Text:** `File > View Original Text` shows in the source viewer
    where the line at the cursor came from. The same item is on the editor's menu
    when you right-click a line of a program. The editor tries four things, in this
    order.
    (a) If the cursor is on a citation (a fact or rule with provenance, a scenario
    "as stated in" a document, or `the text of … is at …`), the viewer shows the
    cited passage, or, if the program gives only the address where the document is
    published, that address.
    (b) If not, the editor takes the rule, fact, decision table, template, scenario or
    query at the cursor and searches for it in the program's originals: the
    `sources/` folder, and the documents whose text the program locates. It finds the
    passage through the program's links, and highlights it. These links are:
    the label of the element (`rule ps1:` finds the element whose key is `ps1`; the
    comparison ignores capitals, `_` and `-`);
    the entries about the element in the migration ledger of the program, the file
    `<program>.ledger.json` that records the origin of each translated part;
    and all that the element cites.
    (c) If the editor finds no passage but the program keeps originals, the viewer
    shows the originals, with a note that no passage was found.
    (d) If the program keeps no original text, the viewer says so.
    For example, in `migration/legalruleml/ex12_usc_17_504_context`, View Original
    Text in `rule ps2_tblock1` shows the LegalRuleML statement `ps2-tblock1` of the
    source.
*   **New from URL:** `File > New from URL...` opens a copy of a Logical English
    program at a web address. If that program's `includes these resources:` names a
    file by a relative path, or if the program cites documents, the editor looks for
    those files next to that address.
*   **Tests:** `Misc > Run the Program's Tests…` runs each expectation that the
    program states, and lists them, each with the expected result and the result
    that came. Click a row to open that expectation's scenario and query.
*   **Open example from server:** `File > Open example from server...` shows the
    server's examples as a tree of folders, each with the number of examples it
    contains and their subject, for example `citizenship` at the top, `domains/tax/`
    and `migration/`. Click a folder to open it. The editor remembers which folders
    you left open.

    To search the examples, type in the box above the tree. Each word that you type
    must be in the result. A phrase in quotation marks must be in the result exactly
    as you wrote it. The list next to the box selects where to search:
    **everywhere** (the default), **in names** (the name of the program and its first
    comment), **in templates** (its declaration sections: the templates, the
    predicates, the ontology, the fluents, the events) or **in the text** (all the
    text: rules, scenarios and comments).

    While you type, the editor filters the tree by name. After a short time, the
    server answers with the programs that match, best match first, each with the line
    that matched. A program with your word in its name comes before one with the word
    in a template, which comes before one with the word only in its text.

    To select a program, click it or use the arrow keys; its first lines show below
    the list. To open it, double-click it, press Enter or click the *Open* button. The
    editor opens a copy, so your changes never change the server's file. The same
    panel is on the landing page, above the examples.
*   **Save:** `File > Save` or `Save As...` saves your work back to your computer.
*   **Export to Another System:** `File > Export to Another System…` writes the
    program in another system's format, if the server has a writer for a system that
    suits the program (see below).
*   **QR code:** `File > QR code…` shows a QR code that opens this document with the
    scenario and query that you selected, so that you can continue the work, for
    example on a phone. **Copy URL** copies the same address as plain text.

> **⚠️ Browser Compatibility:** To save directly back to the file that you opened, you
> need a browser that lets a web page write to a file on your computer (through the
> *File System Access API*), such as Chrome or Edge. In other browsers, for example
> Safari and Firefox, "Save" downloads the file.

### Other systems' files: import and export

A Logical English server translates the files of 21 other systems into Logical
English, and writes Logical English programs in the formats of 11 of them (the
registry `migration/le_importers.pl`, December 2026). The translators are open
source, in the Logical English software's folder `migration/`, so every server has
them. On the hosted service the translators are available to every signed-in visitor
(see [the sign-in](../integrations/index.md#the-ideas-you-will-meet) and
[Signing in, and what a licence adds](accounts.md)).

The copy of the editor that runs fully in the browser, without a server, has no
translators: it hides `Import from Another System…`, and its `File > Open...` shows
only `.le` files. For the full guide, with a document for each system, see
[Other systems: importing and exporting](../integrations/index.md).

*   **What the server reads** (`File > Open...` and
    `File > Import from Another System…`; the tooltip shows the systems from which
    this server translates):
    *   a Bitcoin Miniscript policy or descriptor;
    *   an Oracle Intelligent Advisor project or rulebase;
    *   a Socotra product configuration;
    *   a Solidity contract (read as LE for LPS; LPS, Logic Production System, is
        the companion system for rules that act over time);
    *   an s(CASP) or Prolog program (also the s(CASP) translations of LE1);
    *   a Blawx project;
    *   a Drools rule base (DRL);
    *   an Epilog program;
    *   a LegalRuleML document;
    *   an Oracle Insurance Policy Administration transaction (Rules Palette XML);
    *   a Daml source (read as LE for LPS);
    *   Ponens policies (read as LE for LPS);
    *   an L4 file;
    *   an Axiom RuleSpec module;
    *   OpenFisca or PolicyEngine code;
    *   a Catala program;
    *   a Rune model (ISDA's Digital Regulatory Reporting, or the Common Domain Model);
    *   a RUML rulemap;
    *   a DMN decision model;
    *   a spreadsheet (Excel);
    *   a LOMO description.
*   **What the server writes** (`File > Export to Another System…`; this item shows
    only the formats that are possible for the program):
    *   a Bitcoin Miniscript policy, with a link to the Minsc playground;
    *   LegalRuleML;
    *   Daml, for an LE for LPS program;
    *   Ponens policies;
    *   an Axiom RuleSpec module;
    *   OpenFisca;
    *   Catala;
    *   a RUML rulemap;
    *   a DMN 1.6 decision model;
    *   Rune, for a twin of a Digital Regulatory Reporting report;
    *   a LOMO description.

    The result shows with its notes, and with **Copy** and **Save…** buttons.
*   **Refusals.** If the server cannot write the program correctly in the selected
    format, it writes nothing, and a dialog lists the problems, each with its line
    (the line number is a link) and the program's words on that line. **See s(CASP)**
    and the s(CASP) engine refuse programs in the same way.
*   **The twins.** The examples folder `migration/` holds the translators' results on
    published programs of other systems, one folder for each system. Each twin has its
    migration ledger (the record of where each translated part came from) and its
    `sources/` folder, which **Show the Original** opens.

### Example names, and the names they used to have

You open an example by its **name**: `/editor/index.html?example=<name>`. The same
name identifies the example to the executive view (`/executive?program=<name>`), the
QR code, the landing page and the web API. The name is the example's path in the
example tree, without the `.le`, for example `citizenship`, `domains/tax/payg`,
`collections/kowalski-book/underground_emergency` and
`regulatory/eu261_integration`.

**An example that moves keeps its old name.** The example folders were regrouped by
purpose, and all links, QR codes, papers and videos from before that change still
work, because the server sends an old name on to the current one. For example,
`?example=rkBook/underground_emergency` opens
`collections/kowalski-book/underground_emergency`. The old names are in two tables of
`le_kbs.pl`: `example_alias/2` for a single example and `example_dir_alias/2` for a
whole directory. The test `testing/test_example_alias.pl` checks that each row still
leads to a file that exists.

These are the changed directory names; each change applies to everything in the
directory:

| Old name | Opens today |
|---|---|
| `abduction/…` | `language/abduction/…` |
| `prolog_resources/…` | `language/includes/prolog_resources/…` |
| `tax/…` | `domains/tax/…` |
| `rkBook/…` | `collections/kowalski-book/…` |
| `LogicalThinkingInAgeOfAI/…` | `collections/logical-thinking-talk/…` |
| `RulesRus/…` | `regulatory/…` |
| `testing/…` | `fixtures/…` (the test fixtures, shown to users who logged in) |
| `insureLE2/customs/…` | `regulatory/customs/…` |
| `insureLE2/medicare/…` | `regulatory/medicare/…` |
| `insureLE2/migration/…` | `lpsPlus/migration/…` |
| `insureLE2/migration/oipa/…` | `migration/oipa/…` |
| `insureLE2/migration/epilog/…` | `migration/epilog/…` (the Epilog rulesets; the Epilog games are in LPS2) |
| `lpsPlus/customs/…` | `regulatory/customs/…` |
| `lpsPlus/medicare/…` | `regulatory/medicare/…` |
| `lpsPlus/migration/oipa/…` | `migration/oipa/…` |
| `lpsPlus/migration/epilog/…` | `migration/epilog/…` (the Epilog rulesets; the Epilog games are in LPS2) |

Some single programs moved on their own: `sums`, `citizenship_including`,
`white_rabbit` and about thirty others, each with one `example_alias/2` row (that
table is the full list). You do not have to do anything to use an old name: it opens
the example.

### Saving via URL (Quick Save)

The editor keeps a copy of the program that you edit in the browser's address, in
the part of the address called `text`.

*   **To "save" your work:** Copy the current address from the address bar of your
    browser.
*   **To "load" the work again:** Paste that address into a new tab. In this way you
    can share a short program, or bookmark one version of your rules.

### Several documents: file tabs

The strip above the editor has one tab for each open document, as a browser has one
tab for each page. A tab shows the document's name, and a dot when the document has
changes that you did not save.

*   To close a tab, click that dot. When the mouse pointer is on the tab, an `×`
    replaces the dot, and you can click the `×`. A middle click also closes the tab.
*   The `+` at the end of the strip opens a new, empty document in a new tab, as
    `File > New` does.
*   A document that you open with `File > Open...`, `Open example from server...` or
    `New from URL...` also goes into a new tab. But if the document is already open,
    its tab comes to the front.
*   When the editor starts, it shows an empty document. If you did not type in it,
    the next document that you open replaces it, so no empty tab stays.
*   `Save` and `Save As...` work on the tab that is in front.

The program of each tab has its own panels. When you click a tab, the editor shows
that document, and its program also goes into these panels:

*   the **Query** panel, with its scenarios, queries, answers and explanation, as you
    left them;
*   the **LE Assistant**, which keeps a separate conversation for each program;
*   the Source Graph.

The address bar also changes: it names the example that is now in the panels, or
contains its text, together with its scenario and query.

A rule of an **included resource** can prove a step of an explanation. When you click
that step, the resource opens in a new tab at the rule, or its tab comes to the front
if it is already open. The panels stay on the program that the explanation is about,
so you can continue to follow the explanation, and that program's tab has a dotted
line below it. Click one of the program's own steps to bring its tab back. If you
click the resource's tab yourself, the resource becomes the program in the panels.

While the server loads a program, the scenario and query pickers show a busy cursor.
If you click one of them, the whole window shows a waiting cursor until the program
is loaded, and then the menu opens.

## Writing Logic and Issue Reporting

The editor examines the document while you type:

*   **Colours:** The editor shows keywords, variables and templates in different
    colours, so that you can tell them apart.
*   **Mistakes:** A red wavy line below a sentence shows that the editor cannot read
    the sentence, or that a template is missing.
*   **Quick fixes:** Put the mouse pointer on a mistake to see the repairs that the
    editor offers, for example to add the missing template for you.
*   **When you can run:** While the document has mistakes, the editor disables the
    "Query" button in the bottom panel.
*   **Show definition (F12):** Right-click a word and select **Show definition**. The
    editor goes to the rule or template that defines that word. On the name of an
    included resource (`… includes these resources: deontic.`) or of a base
    (`… extends token:`), **Show definition** opens the resource: a Logical English
    resource in a new tab, a Prolog resource in the source viewer. **Go back** takes
    you back to where you were.
*   **Where it is explained:** Put the mouse pointer on a warning or an error. The
    note that shows ends with a link to the section of the language reference that
    the message cites, or to the message's entry in the
    [warnings guide](warnings.md).

A **?** button opens the section of the documentation about the part of the screen
that contains it. These buttons are next to the query controls, the answers, the
explanation and the LE Assistant, and at the top of the Scenario Editor, Query
Editor, Scenario Variations, Explanation Drill, Proof Game and executive view.

![Editor Selection](images/an_editor_selection.png)

## Running Queries

To run a query:

1.  **Send the program to the server:** The editor sends your program to the server
    automatically. The header at the top shows the session identifier, the name that
    the server gives to your working session.
2.  **Select a scenario:** In the **Query** tab, select one of the scenarios that
    your program defines (for example `scenario alice is:`). You can also select
    "Another..." and type your own facts.
3.  **Select a query:** Select one of the queries that your program defines (for
    example `query one is:`).
4.  **Run the query:** Click the **Query** button.

    If a query is still running after a few seconds, an **Interrupt** button shows.
    If a query does not finish in 4 minutes, the server stops it and says so in the
    answers; either a rule makes a loop, or the search is too large. The answers that
    the query found before it stopped still show, with a note that more answers are
    possible and a **Keep going** button, which runs the query again with twice the
    time.

    On a large program, for example a translated regulation, the answers can have a
    note that the explanations do not show why each condition of the form "it is not
    the case that ..." is true. Leaving those parts out lets the query answer in time.
5.  **Flip the result:** **Flip…** asks which smallest change to the scenario would
    change the answer. To flip a result:
    1. Select an answer.
    2. Click **Flip…**. The dialog proposes the question *which minimal change to the
       scenario makes it the case that it is not the case that* the answer.
    3. To ask for the answer itself, clear the **it is not the case that** checkbox.
       Or edit the sentence, for example to ask about another answer.
    4. Click **Flip**.

    If you did not select an answer, the dialog proposes the query. **Flip** runs the
    proposed question as your own query on the selected scenario. Each answer is a set
    of facts to add or remove (`add: …`, `remove: …`), explained by the proof on the
    changed scenario. See [the language reference](../reference/language.md) §17.7.
6.  **All cases at the same time:** Some queries start with
    *which cases make it the case that* or *is there a case in which*. Such a query
    is a case search ([the language reference](../reference/language.md) §17.11),
    which does not use the selected scenario. Each answer is one case, shown as a card
    with:
    *   a label, for example *case 2 of 6*;
    *   the facts and comparisons that the case needs;
    *   a line that names the program's scenarios that cover the case, or says that
        no scenario covers it.

    A case that no scenario covers has the button **Add as scenario**, which writes a
    ready-made scenario for the case into the program, after the last scenario. The
    query stays selected: click **Query** again, and the card shows
    *covered by scenario case_2*. The explanation of a case shows the rules that the
    case uses, with the facts that it assumes.

    To start a case search from the menu:
    1. Select a query.
    2. Select **Misc → Find Cases**, then **Which cases make it the case that…** or
       **Is there a case in which…**. The dialog proposes the sentence of the
       selected query.
    3. Edit the sentence if necessary. Write the sentence as a condition of a rule,
       for example *a person gets rent support*.
    4. Click **Find**.

    The search runs as your own query. You can change the query and run it again.

## The Scenario Editor

A scenario is a named set of facts that your queries run on. With the **Scenario
Editor**, you make and change a scenario as a **form with blanks** instead of typing
the facts, so you do not have to remember a template's exact words. To open the
Scenario Editor, select **Edit → Edit Scenarios…**; it opens in a separate window.

### Layout

*   **Top:** A **Scenario** picker and a **Name** field. In the picker, select
    **New…** to start a new scenario, or select a scenario to load it for editing. The
    **Name** field holds the scenario's name in your program.
*   **Middle:** A vertical list of the facts of the scenario, one fact on each row.
*   **Bottom:** An **Add fact** picker, and the **Copy** / **Insert into Editor**
    buttons.

### Editing facts

The editor shows each fact as one row made from a template: the template's fixed
words are plain **labels**, and each of its slots is a **field** that you can edit.
For the template `*a person* is born in *a place* on *a date*`, a fact shows as:

> `[a person]` is born in `[a place]` on `[a date]`

You can change the fields but not the words around them, so you cannot break the
words by accident. Each field shows, in pale text, the template variable that it
replaces (for example *a person*), and becomes wider when you type into it.

When the program's rules expect specific values in a slot, for example *knitted*,
*woven* and other values for a fabric construction, the field **suggests** those
values while you type, and lists them when you put the mouse pointer on it. When you
load an existing scenario, the Scenario Editor finds each fact's template and fills
in the fields for you.

*   **Cite the passage.** The **❝** button on a row opens a field for the place in
    the document that states the fact. Type the passage, and the Scenario Editor
    writes it as `confer "…"`; the scenario's **Provenance** names the document. You
    can also type your own phrase after the fact, for example `according to …` or
    `as stated in … at …`. If a fact already has a citation, the row shows it, and you
    can change it.

*   **Add a fact:**
    1. Select a template from the **Add fact** menu.
    2. Click **+ Add**.
    3. Fill in the fields.

    The menu shows only the templates that can be scenario facts: those with
    **`; undefined`** (a *scenario element*) and those that a scenario already uses.
    Plain "*X* is a *type*" statements are also possible.
*   **Delete a fact:** Click the **✕** on its row.
*   **Assume (unknown):** Each row has an **Assume** checkbox on the right. Select it
    to mark the fact as *unknown*: the Scenario Editor then writes the fact with
    `it is unknown whether …` in front of it, and you cannot change its fields. If the
    program already declares a fact as unknown, its checkbox is already selected.
    Clear the checkbox to make the fact an ordinary fact again.
*   **Test lines** (`… expects answers …`) are too complex for this form, so it does
    not show them. The Scenario Editor keeps them aside and writes them back as
    comments, so that the scenario you save is still valid. Check these lines and make
    them active again in the main editor.
*   **Other lines that match no template** show in grey, so that nothing is lost, and
    you cannot change them there: edit them in the main editor. The Scenario Editor
    does not show comments (lines that start with `%`).

### Write it in English (LLM-assisted)

To write the facts in ordinary language instead, select **Write it in English**, the
last item in the **Add fact** menu. In the dialog that opens, type one or more
sentences that state precise facts. A large language model (LLM, a program that reads
and writes ordinary language) turns your sentences into Logical English facts that use
**the templates that your program already has**. The new facts come as ordinary rows
that you can edit.

*   **The model uses only your templates.** It fills in templates that you already
    have, and does not make new sentence patterns. It also corrects the words and the
    tense: "Miguel *was* born in Portugal" becomes
    `Miguel is born in Portugal on a date`. If your sentence gives no value for one of
    the blanks, the model keeps the blank's words (for example `a date`), and you fill
    in the value. If you need new templates first, add them in the main editor or with
    the **LE Assistant**.
*   **You must set a language model.** It is the same model, with the same keys, as
    for the LE Assistant; set them in the main editor in
    **Misc → API Keys & Assistant Settings…**. The dialog shows the name of the model
    that it will use, or says that there is none. For more, see
    [The assistants](assistants.md#write-it-in-english).
*   **The editor checks the facts before it adds them.** It checks the proposed facts
    against your program and compares the result with the problems that the program
    already had, so only *new* problems count. If there are none, the editor adds the
    facts immediately; if there are, it **warns** you, and you can select
    **Insert anyway**, or rewrite your sentences and select **Regenerate**.

#### With a facts background

A program can name a **facts background**: programs that say what the words of a text
mean in the words of the rules (see the
[language reference, §14.5](../reference/language.md#145-a-facts-background-the-facts-background-includes-these-resources)).
When the program has one, **Write it in English** works in two steps:

1.  The model writes what the text says, in the program's templates and the
    background's **noted templates**. The dialog gives the model these templates and
    the words that the background knows; the model infers nothing.
2.  The system runs the background's rules on these facts, and adds the program's
    facts that follow.

Before it inserts the facts, the dialog shows a list for you to check:

*   Each fact has a checkbox. Clear the checkbox of a fact that you do not want.
*   A fact that a background program gave has a **badge** with that program's name,
    for example *garment presumptions*. Put the pointer on the badge to see the rule
    and the passage of the text that the fact comes from.
*   **Questions for you**: two background rules gave two different values, so the
    dialog inserts neither, and you decide.
*   **Left out**: the text states a value, and a background rule gives another value;
    the text's value is kept.
*   **Noted, and no background rule used it**: a word of the text that the background
    does not know. Tell the author of the background.

Select **Insert** to add the facts that have a check mark.

**Apply the facts background.** When the program has a facts background, the Scenario
Editor shows the button **Apply the facts background**. Use it when you write the facts
yourself, in the rows: the system runs the background's rules on the rows, and adds
the facts that follow. For example, the row "the kind of tee is T-shirt" can add
"the fabric of tee is lightweight, according to garment presumptions".

### Saving your work

*   **Copy:** Copies the whole scenario block (`scenario <name> is:` followed by its
    facts) to the clipboard, to paste elsewhere.
*   **Insert into Editor:** Writes the scenario back into the main editor and closes
    the Scenario Editor window. If you loaded a scenario that exists, the new text
    **replaces** that scenario. The editor **adds** a new scenario **at the end**.

The Scenario Editor does not check your Logical English. As with all edits, the
**server makes the last decision**: it checks the program the next time the editor
loads it, and reports problems in the usual way. If the Scenario Editor window has
changes that you did not copy or insert, it asks you to confirm before it closes.

## The Query Editor

The **Query Editor** makes and changes queries as the Scenario Editor makes
scenarios: as rows with blanks, not as lines that you type. To open it, select
**Edit → Edit Queries…**; it opens in a separate window. Select **New…** to start a
new query, or select a query to load it, then give the query a **Name**.

A query is a list of **conditions**, each using one of your templates. Fill in its
blanks, or type a phrase such as `which person` to make the query report a value. You
choose how the conditions connect:

*   **Add condition:** Select a template, click **+ Add**, and fill in the fields. Each
    condition after the first has an **and / or** chooser in front of it, set to
    **and**, which you can change. A sequence such as *A and B or C* reads from top to
    bottom.
*   **Negate** a condition: Select its **not** checkbox. The Query Editor then writes
    the condition as `it is not the case that …`.
*   **Indent** a condition (⇥ moves it right, ⇤ moves it left): this puts the
    condition *inside* the condition above it. The indentation shows how the **and**s
    and **or**s group: a condition further to the right binds more tightly, exactly as
    indentation works in Logical English.
*   **Write it in English:** The last item in the **Add condition** menu opens the
    same language-model dialog as in the Scenario Editor. Write the query in ordinary
    language; the system writes its conditions from your templates, checks them, and
    adds them at the end. See [Write it in English](#write-it-in-english-llm-assisted).
*   **Copy** puts the `query <name> is:` block on the clipboard. **Insert into Editor**
    writes the query back. It **replaces** the query that you loaded, or **adds** a
    new query at the end.

The Query Editor is simple on purpose. It does not cover every part of a Logical
English query, for example conditions grouped inside other conditions, or sums and
counts over many facts: write those in the main editor. As with the Scenario Editor,
the **server makes the last decision** when it next loads the program.

## Scenario Variations

In the **Scenario Variations** window, you take a scenario, **change it**, and
immediately run one or more queries on the changed version, without changing your
program. The window is for "what if" questions: what if Alice were *not* a citizen?
To open it, click the **Scenario Variations** button in the **Query** tab, between
**Query** and **Trace**. The window opens separately, showing the scenario that you
selected in the Query tab.

### Layout

*   **Scenario picker** (top): Select the scenario to start from. Select `(empty)` to
    make a scenario from nothing.
*   **Scenario facts:** The same form with blanks as in the
    [Scenario Editor](#the-scenario-editor). You can change the fields, delete facts,
    **Add fact** from a template, or select **Assume** to run a fact as *unknown*.
    **Copy Scenario** puts the resulting `scenario … is:` block on the clipboard.
*   **Queries:** A list of the queries to run. **Add Query** adds one of your
    program's queries, and the ✕ on each query removes it.
*   **Query** button (bottom): Runs **all** the queries in the list on the facts as
    they are now. Below each query are the usual answers and explanation, with notes
    when you put the mouse pointer on an assumed step. Click a step of an explanation
    to **show its rule or fact in the main editor window**.

### Running and sharing

Click **Query** to run all the queries. The button is then disabled until you change
a fact or the list of queries, so you can always see whether the results below match
the current facts.

While you work, the window keeps its **web address current**: the address contains
the changed scenario, the list of queries and the program. Copy it to **share exactly
what you see** with someone else, as you share a program from the editor.

## Generate LE view (LE Assistant)

The **Generate LE view** button in the header of the LE Assistant adds, at the end of
the program, a draft of a view for it
([the language reference](../reference/language.md) §17.10). The draft puts the facts
that a case can state in one group, keeps the judged facts separate, uses the first
query as the result, and lists what the program can show: citations, the stage,
documents, a flip.

The draft does not need a language model. You can edit it, for example to put the
facts in groups with titles, put the important value at the top of the result, or
add questions for an interview; or you can send the improvement that the assistant's
input box then proposes. The verifier checks that everything the view names exists.

The **Open the view** link in the reply opens the view in the executive view, on the
program as it is in the editor; nothing is saved. If the program's knowledge base has
no name, the view uses the file's name. The draft leaves out templates whose words
contain a comma or a full stop, because the lists in a view cannot contain them. Tutorial: [Introducing LE Views](../tutorials/views.md).

## Explanations and Navigation

After a query runs:

*   **Answers:** The answers show on the left of the bottom panel.
*   **Explanation tree:** Click an answer, and its reasons show on the right, in
    ordinary English, as a tree of steps. When a query has *no* answer, the tree
    explains *why* it failed.
*   **Go to the rule:**
    *   Click a step in the explanation tree, and the editor moves to that step's rule
        or fact. If the rule is in an included resource, the editor goes to that
        resource's tab (see [file tabs](#several-documents-file-tabs)).
    *   The editor highlights those lines, so you can quickly check the reasoning.

### Reading the Explanation Tree

*   **Colours** show the result of each step:
    *   **green** for a condition that is *true*;
    *   **red** for a condition that *failed*;
    *   **amber** for an *unknown* condition: the program could not prove it true or
        false, but assumed that it is true, because its template is declared
        "unknown".
*   **Notes on each step:** Put the mouse pointer on a step to read its result, for
    example "Succeeded: this condition was proven" or "Failed: this condition could
    not be proven". For a negated condition that is true, the note is "Succeeded: this
    negative condition holds (the inner statement could not be proven)".
*   **Open and close:** A step with steps below it has a `-`/`+` button. At the start,
    the top two levels are open. For each answer, the editor remembers which steps you
    left open, so you can move between answers freely.
*   **Numbers for the steps:** Select **Misc → Hierarchical Numbering** to put the
    position of each step in the tree in front of it, for example `1.2.3`.
*   **Important reason:** When a summary is available, the **EXPLANATION** title is
    underlined; put the mouse pointer on it to see a one-line summary of the selected
    answer. The summary matches the tree as you see it, so it follows your setting for
    repeated sub-explanations. Right-click the title and select
    **Show important reason**: the tree opens down to that step, and the step
    flashes.

### The Explanation Drill

The **Explanation Drill** is a separate window that takes you through an answer's
explanation as a series of yes-or-no questions, so that you can find and understand
the reason that matters to you. You can keep working in the editor while it is open.
To open the drill, right-click the **EXPLANATION** title and select
**Explanation Drill…**.

The drill treats the explanation as a tree of possible causes. At each step, it shows
the **important reason** for the part of the tree that you are in, and asks
**"Accept?"**:

*   **Yes** — You understand that part. The drill puts the part aside and goes to the
    next most important reason of the remaining reasons.
*   **Not yet** — You want more detail. The drill goes into that reason and asks about
    *its* most important part.

The words *"Understanding why …:"* at the top of the window name the statement that
the drill explains, and a bar below them fills as you mark parts as understood.

Each question keeps your answer (Yes, Not yet, or none yet), so you can go back and
change an earlier answer at any time; the drill then asks again from that point. The
**✕** on a question deletes it and your answer to it, keeps the other answers, and
makes the drill work out again what to ask next.

When the drill asks a new question, it **highlights that question's rule** in the
main editor, and the drill window stays in front. Click a question card to highlight
its rule again. If you answered *Not yet* to a reason and then accepted all its parts,
the reason itself is accepted, and the drill goes back to the open reasons around it,
for example the answer's other conditions. When you accept all the reasons, the bar
is full and the drill shows *"Nothing else to show."*

### Repeated Sub-explanations

A large tree, especially one that explains a failure, often contains the same part
of an explanation many times. By default, the editor folds the repeated parts:

*   A part of an explanation that occurs many times shows **once, in italics**, in its
    usual green, red or amber. Put the mouse pointer on it to see how many times it
    occurred: "N repeated sub-explanations", or "N repeated occurrences" for a
    condition with no steps below it.
*   A repeated part that has a full copy elsewhere in the tree has a small `↩` mark.
    **Right-click → "Go to full sub-explanation"** moves to the full copy, opens the
    closed steps above it, and highlights it for a short time. A repeated part with no
    full copy (for example, a plain repeated condition) has no mark and no menu item.
*   The **Hide repeated explanations** setting, on by default, controls the folding.
    Turn it off to see each occurrence in full.

### The Explanation Context Menu

Right-click in the explanation tree. The menu has these items:

*   **Copy Explanation:** Copies the whole tree, with all its branches, to the
    clipboard as plain text and as formatted text, to paste into a document.
*   **Copy as Mermaid diagram:** Copies the whole tree as a
    [Mermaid](https://mermaid.js.org) flowchart (Mermaid writes a diagram as text), to
    paste where Mermaid diagrams are shown: GitHub, Obsidian, Notion, mermaid.live.
    The steps that are true, failed or assumed keep the tree's green, red and amber.
    The explanation menu of Scenario Variations has the same item.
*   **Go to full sub-explanation:** Shows only on a repeated step that has a full copy
    elsewhere (see above).

### Explanation Preferences

Select **Misc → EXPLANATIONS → Preferences...**. You can set these preferences:

*   **Prefix for failed nodes:** The text that the editor puts in front of each failed
    step when you copy an explanation, useful when you paste the explanation where the
    colours are lost.
*   **Detailed failure explanations (per-rule nodes):** When more than one rule can
    prove a statement and the statement fails, this setting makes the tree show one
    step for each rule that the system tried, which goes to that rule and has the
    rule's failed conditions below it. The extra detail makes explanations slower, so
    the setting is off by default.
*   **Hide repeated explanations:** See the subsection above. On by default.
*   **Larger important reasons:** When a query fails, its important reason can name
    only the first condition that failed at the deepest level, or all of them. With
    this setting on (the default), the reason names all of them, up to three: "it is
    not the case that X, nor that Y, nor that Z".

### Why not: a query with no answer

In the editor, a query with no answer shows **No answers (false)** and an explanation
of the failure, with the conditions that the system tried; those that failed are red.
Some programs put their rules into the sections *applicability*, *question* and
*remedy* ([the language reference](../reference/language.md) §17.4). For such a
program, the first step of the tree is a checklist of those sections: "applicability
passed, question failed, remedy not reached". The **Detailed failure explanations**
setting (see above) adds one step for each rule that the system tried.

The [executive view](executive-view.md#when-there-is-no-answer-why-not) gives the same
information in a shorter form, below the heading **Why not**, and so does every view
that `shows its reasons`. They show only the conditions that the case did not
satisfy, taken from the ways to the answer that came nearest (those in which the
most conditions were true). Each condition has one of two marks:

*   **not stated**: the case could state this fact, but does not;
*   **not met**: a test that is false on the values of the case, a fact that the case
    states differently, or a denial whose subject is true.

Next to each condition are the rule that needs it, the rule's citation, and the
facts that the rule compared. To see all of this for the program that you have open,
select **Misc → Open Executive View**. The tutorial
[Querying a program](../tutorials/querying-a-program.md) shows failed queries on an
example.

## Advanced Features

*   **Menu language:** **Misc → Language** opens a list where you select the language
    of the menus, the buttons and the messages: English, Português, Español,
    Français, Italiano or Deutsch. The page reloads in that language, and the browser
    remembers your choice. Until you choose, the editor uses your browser's preferred
    language if Logical English has it, and English otherwise. The menu language is
    unrelated to the program's language: you can edit a program in Español Lógico
    with English menus, for example. See
    [Logical English in other languages](languages.md#the-language-of-the-menus).
*   **Executive view:** ([guide](executive-view.md)) **Misc → Open Executive View**
    opens the program's executive view in a new tab, with the scenario and query that
    you selected in the editor and the program's views at the top. It shows the
    program as it is in the editor, unsaved changes included, because the editor
    passes the text to the new tab through the browser's storage. If you copy a link
    from that tab and open it in another browser, that browser shows the saved
    program.
*   **LPS programs:** A document can declare `the target language is: lps.`. Such a
    document does not answer queries but runs over time, so the query bar shows two
    other buttons in place of the usual ones.

    **Run in LPS** (also at **Misc → Run in LPS**) opens the Logical English → LPS
    page with the document as it is in the editor, and runs it with the LPS engine;
    the page shows the timeline, the changes of state and the explanations. The LPS
    engine is the LPS2 program, which must already be running: start it with
    `LPS_LE2_LIB=<this checkout> ./lps ide` in your copy of LPS2, where
    `<this checkout>` is the folder that contains this copy of Logical English 2.

    **Legal View** (also at **Misc → Legal View of This LPS Program**) opens the
    program's *legal view* in a new tab. The legal view, made by `le_lps_legal.pl`, is
    an ordinary Logical English program that the system makes afresh each time and
    never stores. It restates the timed program as rules about what is permitted:
    *   The integrity constraints of each action become one rule that says who can do
        that action.
    *   Each causal law becomes a rule about effects
        (`… transferring … results in the balance of … being …`).
    *   The fluents (the facts that change over time) become scenario elements.
    *   The program's calls become its queries: can this occur? what does it change?
        There is also a flip query: what must change to permit it?

    When the LPS server is running, the system makes the legal view from a real run
    of the program, with one scenario for each call that the program's scenario makes,
    holding the state just before that call. The call's questions become
    expectations: whether the call can occur (true exactly when the run accepted the
    call), and what it changes. So **Misc → Run the Program's Tests…** on the legal
    view tests the view against the program. Without the LPS server, the legal view
    has only one scenario: the program's start state. Constraints that refer to two
    actions at the same time, and actions that no rule of the program controls, are
    written as comments, not as permissions.
*   **Source Graph:** **Misc → View Source Graph** opens a diagram of the program in a
    new browser tab, which you can move around in. Templates, rules, facts, scenarios,
    types and queries show as boxes, and the lines between them show which item uses
    which, which depends on which, which denies which, and which is a kind of which.

    A panel at the side selects how the boxes are arranged, the diagram's direction,
    and which kinds of box and line show; the editor remembers those choices. Click a
    box, and the editor highlights its text. When you move the cursor in the editor,
    the diagram selects the matching box.

    Right-click a box to see these items:
    *   **Copy Node** copies its text to the clipboard.
    *   **Copy URL** copies a link that you can share. The link opens the diagram on
        that box.
    *   **Redraw from here**.

    The **Copy Mermaid** button copies the diagram *as you see it* as a
    [Mermaid](https://mermaid.js.org) flowchart: the kinds of box and line that show
    now, the scenarios selected now, and the direction that you set. Scenarios become
    boxes around their facts. Paste the result into GitHub, Obsidian, or anywhere else
    that shows Mermaid diagrams.
*   **Radial Tree:** The radial tree shows one query as a tree, in a new browser
    tab. The query is in a circle at the centre; around it, ring after ring, are the
    rules that can conclude it and each rule's conditions (the sentences after "if").
    To open the radial tree:
    1.  Select a query in the **Query** panel.
    2.  Select **Misc → Radial Tree**.

    You can also right-click a query in the editor and select **Radial Tree**. The
    editor says so when the text that you selected is not a query.

    Small coloured words above a sentence show how the items below it combine:
    *   **OR**: one of the items is sufficient. Two or more rules that conclude the
        same sentence are alternatives. Their lines are dashed.
    *   **AND**: all the items are necessary.
    *   **NOT**: the sentence is true when its condition is not true ("it is not
        the case that").

    A full dot is a condition that facts give (the program's facts, or the
    scenarios' facts), and an empty dot is a condition that rules conclude. A
    dotted circle shows that the tree stops there: double-click it, or increase
    the **Depth**, to see more.

    The **Tests** panel at the right shows each of the program's scenarios, with the
    answers that the scenario expects, the answers that the query gets, and the
    result: **Pass** or **Fail**. Below each sentence of the tree, a line such as
    "held in 2 of 5" says in how many scenarios that sentence is true. Click a
    scenario in the panel, and the tree shows **Yes** or **No** above each sentence
    for that scenario, with the lines to the true sentences in green. Click the
    scenario again to bring back the counts.

    Click a sentence to highlight its text in the editor. Double-click a sentence to
    hide or show the items below it. The checkboxes at the top hide or show the
    counts, the facts, and the **Tests** panel.
*   **LE Assistant:** Use the **LE Assistant** tab to ask questions about your
    program, or to get help when you write new rules. The **Light Mode** checkbox in
    the tab's header selects one of two assistants: Light, the default, is a fast
    assistant that runs on the server, and Deep is a full coding assistant. Both need
    a model and an API key (the password that lets this program use that model); set
    them in **Misc → API Keys & Assistant Settings…**. See
    [The assistants](assistants.md), which also describes the Contract Assistant web
    page.
*   **s(CASP) engine:** The **Engine** picker next to the query answers a query with
    s(CASP) instead of Prolog; **Misc → ENGINE PICKER** controls whether the picker
    shows. To see how your program reads in s(CASP), right-click in the editor and
    select **See s(CASP)**. If s(CASP) cannot state the program correctly, the system
    refuses the translation and lists the problems. See
    [s(CASP)](../reference/scasp.md).
*   **Proof Game:** The **Proof Game** button in the Query tab opens a game in which
    you build the proof of the selected query yourself. See
    [the Proof Game](proof-game.md).
*   **Debugger:** With the debugger, you can follow a query one step at a time.
    *   To see what your rules become in Prolog, right-click in the editor and select
        **See PROLOG**.
    *   To go through the query, click the **Trace** button in the Query tab.
    *   To set a breakpoint (a place where the query stops and waits for you), click
        in the margin to the left of a line number; a red dot shows it.

    In the debug panel:
    *   **Step** (F11) goes to the next goal.
    *   **Step over** (F10) goes to the next goal at the same level or above.
    *   **Continue** (F5) goes to the next breakpoint or the next answer.
    *   **Stop** stops the query.

    Each time the query stops, the panel shows the goals that are still open and the
    values of the current goal's variables.

## Finding documentation

*   **Search:** Three boxes search the text of all user documents:
    **Help ▸ Search the documentation…**, the box at the top of each document, and the
    box below *Documentation* on the landing page. A section matches only if all your
    words are in it, and a phrase in quotation marks must be in it exactly as you
    wrote it. The results are sections, grouped by document, best first; a word in a
    heading counts most, and the same words always give the results in the same
    order. A link at the bottom of the results repeats the search in the LPS2
    documentation.
*   **Documentation for this:** Right-click a word of the program and select
    **Documentation for this**. The search looks for what the word *is*, not for its
    letters:
    *   A variable such as `X` or `a person` finds the documentation about variables.
    *   A date finds the documentation about dates.
    *   A word of a template finds the documentation about templates.
    *   A keyword such as `if`, `it is not the case that` or `the templates are:`
        finds the documentation about that keyword.

    If you select more than one word, the search looks for the selection as you wrote
    it. The results page also offers the word itself as a separate search.
*   **Other systems:** **Help ▸ Other systems: import and export** opens the
    [map of the integrations](../integrations/index.md), with a document for each
    system.

## More guides

*   [The executive view](executive-view.md): run a program without its text,
    citations, why not, views, links.
*   [Other systems](../integrations/index.md): a map of the integrations, a document
    for each system, the files of other systems, exports and refusals, the migration
    twins.
*   [The assistants](assistants.md): the LE Assistant, Write it in English, the
    Contract Assistant.
*   [Querying a program](../tutorials/querying-a-program.md): a tutorial on queries,
    explanations, variations, flips and the Explanation Drill.
*   [The Proof Game](proof-game.md) and [the verifier's warnings](warnings.md).
