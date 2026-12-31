# Glossary

*Kind: reference · Audience: users of Logical English 2 · Status: current (checked 2026-12-20)*

The terms of Logical English (LE), of its editor, and of the translators of other
systems, in alphabetical order. Each entry gives a short definition and a link to
the page that explains the term in full. The terms of LPS, the sister system for
programs that act over time, are in [the glossary of LPS2](https://lps2.logicalcontracts.com/docs/user/reference/glossary).
The migration terms have a fuller definition, written for experts in other
systems, in [The ideas you will meet](../integrations/index.md#the-ideas-you-will-meet).

[A](#a) · [B](#b) · [C](#c) · [D](#d) · [E](#e) · [F](#f) · [H](#h) · [I](#i) ·
[J](#j) · [K](#k) · [L](#l) · [M](#m) · [N](#n) · [O](#o) · [P](#p) · [Q](#q) ·
[R](#r) · [S](#s) · [T](#t) · [U](#u) · [V](#v) · [W](#w)

## A

**Adapter** — A part of the LE server that answers the applications which used to
call another system (Oracle Intelligent Advisor, or a DMN engine such as Kogito or
Camunda), in that system's format, from the twin. See
[Adapters](../integrations/adapters.md).

**Aggregate** — A value calculated from all the answers to a condition: a `sum`,
`count`, `average`, `min`, `max` or `list`, as in
`the total is the sum of each amount such that …`. See
[the reference, §5](language.md#5-aggregates).

**Amount phrase** — A way to write a calculation as a policy does:
`up to the limit`, `the loss less the deductible`, `whichever is the less`,
`the least of the following:`. The system calculates it with `min` and `max`. See
[the reference, §18.4](language.md#184-amount-phrases-up-to-less-whichever-is-the-less).

**Answer** — One way in which a query is true, written as a sentence with the
values found, such as `alice is a british citizen`. An answer can depend on
unknowns. See [Run a query](../tutorials/intro-to-le/intro-to-le.md#3-run-a-query).

**Approximated** — The ledger's verdict for an element of another system's
program that was translated with a documented change of meaning; the note of its
row says what changed. See [The ideas you will meet](../integrations/index.md#the-ideas-you-will-meet).

**Assumable template** — A template marked `; assumable` (or `; unknown`): when the
program cannot prove a sentence of this template, an answer may assume it, and lists
it among its unknowns. See [the reference, §2.1.4](language.md#214--assumable).

## B

**Bento Box** — A way to show an explanation as boxes inside boxes: the outer box
is the rule that proved the answer, the inner boxes its conditions, the smallest
boxes the facts. See [the tutorial, §12](../tutorials/intro-to-le/intro-to-le.md#12-bento-box-an-explanation-as-boxes-in-boxes).

## C

**Case search** — A query that lists every kind of case in which a condition is
true (`which cases make it the case that …`), or looks for a case that breaks a
property (`is there a case in which …`). See
[the reference, §17.11](language.md#1711-case-searches-every-case-and-properties).

**Causal chain** — A template marked `; chain of: <template>`: a sentence of
the first template is true when sentences of the second one link the two things
through any number of steps, as in *caused directly or indirectly*. See
[the reference, §18.5](language.md#185-causal-chains--chain-of).

**Citation** — The part of a fact or a rule that names the document it comes from,
with `according to`, `as stated in`, `because` or `confer`. In an explanation, a §
badge next to a cited step opens the passage. See
[the reference, §17.1.1](language.md#1711-trailers-after-a-fact-according-to-as-stated-in-because-confer)
and [Cite your sources](../tutorials/intro-to-le/intro-to-le.md#17-cite-your-sources).

**Comment** — Text that the system does not read as part of the program: the rest
of a line after `%` or `#`, or text between `/*` and `*/`. See
[the reference, §10](language.md#10-comments).

**Constant** — A fixed value in a sentence, such as `alice`, `12570` or a date.
A *named constant* is a value given a name in the section `the constants are:`, such
as `the fee is 5.` See [the reference, §2.3](language.md#23-named-constants-the-constants-are).

**Contract Assistant** — The assistant that writes a first draft of a program from
a contract, its schedules and its cases, and that can translate the residue blocks
of a twin. It needs a licence on the hosted service. See
[the assistants](../guide/assistants.md#the-contract-assistant).

## D

**Debugger** — The editor's tool for following a query step by step, with
breakpoints on lines of the program. See
[the tutorial, §18](../tutorials/intro-to-le/intro-to-le.md#18-the-debugger-breakpoints-and-steps).

**Decision table** — A relation written as a grid, with a column for each place of
its template and a row for each case (`the table <name> is`). See
[the reference, §17.3](language.md#173-decision-tables).

**Document** — In a program, the name of a text that facts and rules cite, such as
`the benefit act`. Two built-in templates say where it is:
`<document> is published at "<address>".` and `the text of <document> is at "<address>".`
See [the reference, §17.1.4](language.md#1714-the-location-of-a-document-is-published-at-and-the-text-of--is-at).

## E

**Editor** — The web application in which you write, run and test Logical English
programs. See [How to use the LE2 web application](../guide/editor.md).

**Encoded** — The ledger's verdict for an element of another system's program that a
documented mapping rule translated with its meaning unchanged. See
[The ideas you will meet](../integrations/index.md#the-ideas-you-will-meet).

**Executive view** — A page that runs a program for the people who use it rather
than write it: they choose a question and a case, and read the answer and its
reasons, without seeing the program's text. See
[The executive view](../guide/executive-view.md).

**Expectation** — A line in a scenario that states the answers a query must give,
`<query name> expects answers ["…"].`, optionally with the unknowns they may depend
on. The tests of a program are its expectations. See
[the reference, §12](language.md#12-testing-and-expectations).

**Explanation** — The reasons for an answer, shown as a tree: the rule that gave the
answer, then the conditions of that rule and how each was proved, down to the facts.
See [Read an explanation](../tutorials/intro-to-le/intro-to-le.md#4-read-an-explanation).

**Explanation Drill** — A window that takes you through an explanation as a series of
yes-or-no questions, to find the main reason for an answer. See
[the editor guide](../guide/editor.md#the-explanation-drill).

**Exporter** — A translator that writes a Logical English program in another system's
format (**File ▸ Export to Another System…**). See
[Exporting to another system](../integrations/index.md#exporting-to-another-system).

## F

**Fact** — A sentence that states something as true, with no conditions, such as
`Alice is a person.` A fact names its individuals; a phrase with *a* or *some* in a
fact makes it true for every value. See [the reference, §3](language.md#3-rules-and-facts).

**Facts background** — Programs that the system uses only to read facts from a text,
named in the section `the facts background includes these resources:`. See
[the reference, §14.5](language.md#145-a-facts-background-the-facts-background-includes-these-resources).

**File tab** — The tab of one open document in the editor. Each tab keeps its own
queries, answers and assistant conversation. See
[the editor guide](../guide/editor.md#several-documents-file-tabs).

**Flip query** — A query that asks which smallest change to a scenario would change
an outcome (`which minimal change to the scenario makes it the case that …`). See
[the reference, §17.7](language.md#177-flip-queries-which-minimal-change-flips-the-outcome).

**Function** — A template of the form `… is *a value*`, declared in the section
`the functions are:`, whose value can be written in place without its last place.
See [the reference, §2.4](language.md#24-functions-the-functions-are).

## H

**Hosted service** — Logical English 2 as run by its authors at
`le2.logicalcontracts.com`, with sign-in, licences and usage limits. See
[Signing in, and what a licence adds](../guide/accounts.md).

## I

**Important reason** — The one line of an explanation that best explains an answer,
or the missing condition that best explains a failure. See
[the tutorial, §11](../tutorials/intro-to-le/intro-to-le.md#11-the-important-reason-of-an-explanation).

**Importer** — A translator that reads a file of another system and writes it as
Logical English (**File ▸ Import from Another System…**). See
[Opening another system's file](../integrations/index.md#opening-another-systems-file).

**Included resource** — Another Logical English file, or a Prolog file, that a
program brings in with `the knowledge base <name> includes these resources:`. See
[the reference, §14](language.md#14-included-resources).

**Integrity constraint** — A sentence that says some conditions must never be true
together: `it must not be true that …`, or `it is not the case that …` at the start of a
sentence of the knowledge base. Nothing is concluded from it. See
[the reference, §3.3](language.md#33-integrity-constraints-it-must-not-be-true-that-).

## J

**Judged template** — A template marked `; judged`, whose sentences a person
decides rather than rules calculate; a sentence of it is a *judgment*. See
[the reference, §2.1.6](language.md#216--judged).

## K

**Knowledge base** — The rules and facts of a program, in the section
`the knowledge base <name> includes:`. In ordinary use, the whole program. See
[the reference, §1](language.md#1-document-sections).

## L

**Label** — A name given to a rule, `rule <name>:` on the line before it, which
explanations, ledgers and **View Original Text** use to identify it. See
[the reference, §15.5](language.md#155-rule-labels-and-provenance).

**List of values** — A condition that a value is one of the items listed
under it, `the cause is any of the following:`, or one of the items of a list
with a name, `any of the insured perils`. `none of` and `all of` are the other
forms. See [the reference, §18.1](language.md#181-lists-of-values-any-of-the-following).

**LE Assistant** — A chat with a language model about the program in the open tab,
in the bottom panel of the editor: it explains, fixes and drafts rules. See
[the assistants](../guide/assistants.md#the-le-assistant).

**LE for LPS** — Logical English with `the target language is: lps.`: programs that
act over time (events, actions, fluents), run in LPS2. See
[Logical English for LPS](lps-target.md).

**Ledger** — The record of a translation from another system, kept beside the twin
as `<name>.ledger.md`: one row for each element of the source, with its verdict.
**File ▸ Show the Ledger…** opens it. See
[The ideas you will meet](../integrations/index.md#the-ideas-you-will-meet).

## M

**Memorable template** — A template marked `; memorable`, whose answers the system
calculates only once during a query and then reuses. See
[the reference, §2.1.7](language.md#217--memorable).

**Meta-template** — A template that has a whole sentence in one of its places, such
as `*the act* says that *a sentence*`. See [the reference, §11](language.md#11-meta-templates).

## N

**Negation** — A condition written `it is not the case that …`, which is true when
the program cannot prove the sentence that follows. See
[the reference, §4](language.md#4-logical-operators).

## O

**Ontology** — The section `the ontology is:`, which says which kinds of thing are
kinds of other things, such as `a student is a person.` See
[the reference, §8](language.md#8-taxonomy-ontology).

**Oracle** — In testing, the program whose answers are taken as correct: for a twin,
the other system's own engine. See
[The ideas you will meet](../integrations/index.md#the-ideas-you-will-meet).

**otherwise** — A word that starts a new alternative in the conditions of a rule;
the first alternative that applies gives the conclusion. See
[the reference, §17.2](language.md#172-otherwise-cascades).

## P

**Pending expected answer** — An expected answer of another system's test that a
twin does not check yet, kept in its scenario as a comment after
`% pending — <reason>:`; it counts neither as an agreement nor as a difference. See
[The ideas you will meet](../integrations/index.md#the-ideas-you-will-meet).

**Place** — A phrase between asterisks in a template, such as `*a person*`, which a
sentence fills with a value or a variable. Logicians call it an argument. See
[the reference, §2](language.md#2-templates).

**Program** — A Logical English document: its templates, knowledge base, scenarios
and queries, usually in one `.le` file. See
[the reference, §1](language.md#1-document-sections).

**Proof Game** — A puzzle in which you build the proof of an answer by moving rules
and facts together on the screen. See [The Proof Game](../guide/proof-game.md).

## Q

**Query** — A question to the program, in the section `query <name> is:`, such as
`which person is a british citizen.` See
[the reference, §3.2](language.md#32-query-bodies).

**Query Editor** — The editor's window for writing a query as rows with blanks,
from the program's templates (**Edit ▸ Edit Queries…**). See [the editor guide](../guide/editor.md#the-query-editor).

## R

**Readable document** — A program set out for a person who reads it without the
editor, with numbered statements and headings, in several formats. See
[Readable documents](../guide/readable-documents.md).

**Residue, residue block** — *Residue* is the ledger's verdict for an element of
another system's program that was not translated. The element is kept, word for
word, in a *residue block* of comments between `% RESIDUE <id> BEGIN` and
`% RESIDUE <id> END`. See
[The ideas you will meet](../integrations/index.md#the-ideas-you-will-meet).

**Rule** — A sentence with a conclusion and conditions: `conclusion if conditions.`
See [the reference, §3](language.md#3-rules-and-facts).

## S

**s(CASP)** — A second reasoning engine that the editor can use, which also answers
with constraints, possible worlds and assumptions. See [s(CASP)](scasp.md).

**Scenario** — A named set of facts about one case, in the section
`scenario <name> is:`, usually with expectations, so that it also serves as a test.
See [the reference, §1](language.md#1-document-sections).

**Scenario Editor** — The editor's window for writing the facts of a scenario as a
form with blanks, from the program's templates (**Edit ▸ Edit Scenarios…**). See [the editor guide](../guide/editor.md#the-scenario-editor).

**Scenario Variations** — A window in which you change the facts of a scenario and
run the queries again, without changing the program. See
[the editor guide](../guide/editor.md#scenario-variations).

**Section** — A part of a program that starts with a header ending in a colon, such
as `the templates are:` or `query one is:`. Inside a knowledge base, a rule section
(`section <name> is:`) is only a label for the rules that follow, while
`section <name> applies where:` adds its conditions to each of those rules. See
[the reference, §1](language.md#1-document-sections), [§3.1](language.md#31-rule-sections)
and [§18.2](language.md#182-conditions-of-a-section-section--applies-where).

**Sentence** — A statement of the program that matches a template, with a value or
a variable in each place. See [the reference, §2](language.md#2-templates).

**Service** — A program outside Logical English that answers the sentences of a
template, for questions that rules cannot decide (`… includes these services:`). See
[the reference, §17.6](language.md#176-services-and-semantic-predicates-over-text).

**Session** — The working copy of your program on the server, which the editor
creates when you first need one. See
[the tutorial, §1](../tutorials/intro-to-le/intro-to-le.md#1-the-editor-an-overview).

**Sign-in** — On the hosted service, the translators are available to every
signed-in visitor, with no licence; the sign-in lets the service count its usage
limits per account. See
[The ideas you will meet](../integrations/index.md#the-ideas-you-will-meet).

**Source Graph** — A diagram of the program, in a new tab, with the connections
between its templates, rules and facts (**Misc ▸ View Source Graph**). See
[the editor guide](../guide/editor.md#advanced-features).

## T

**Target language** — The first statement of a program, such as
`the target language is: prolog.`, which says how the program runs. A program in
another human language declares it in that language. See
[the reference, §1](language.md#1-document-sections) and
[Logical English in other languages](../guide/languages.md).

**Template** — A sentence pattern, made of words and places, declared in the section
`the templates are:`. Every sentence of a program matches a template. See
[the reference, §2](language.md#2-templates).

**Test** — See *Expectation*. **Misc ▸ Run the Program's Tests…** runs all the
expectations of a program. See
[the tutorial, §14](../tutorials/intro-to-le/intro-to-le.md#14-tests-say-what-you-expect).

**Translator** — A program that reads the files of another system and writes
Logical English (an importer), or the reverse (an exporter), by fixed mapping rules
and without a language model. See
[Other systems: importing and exporting](../integrations/index.md).

**Twin** — The Logical English program that an importer writes from a program of
another system, with that system's tests as its scenarios. See
[The ideas you will meet](../integrations/index.md#the-ideas-you-will-meet).

## U

**Unknown** — A sentence that an answer assumes to be true because the program
could not prove it, listed with the answer. See
[the tutorial, §8](../tutorials/intro-to-le/intro-to-le.md#8-unknowns-find-an-answer-with-an-assumption).

## V

**Variable** — A phrase that stands for any thing of its kind, such as `a person`
(which introduces it) or `the person` (which refers back to it). See
[the reference, §6](language.md#6-variables-and-constants).

**Verifier** — The part of the editor that checks a program each time it loads,
and reports warnings and errors in the code. See
[The verifier's warnings](../guide/warnings.md).

**View** — A section of a program that says how a screen shows the program to its
users: which facts a case states, how they are grouped, and which query gives the
result. See [the reference, §17.10](language.md#1710-views-how-a-screen-shows-a-program)
and [LE Views](../tutorials/views.md).

## W

**Why not** — The explanation of a query that has no answer: the conditions that
failed, and why. See [the editor guide](../guide/editor.md#why-not-a-query-with-no-answer).

**Write-back** — A sentence that limits a labelled rule from elsewhere in
the program, as a policy writes back cover that an exclusion took away:
`rule flood does not apply if the property is in zone a.` Not to be confused with
a program *written back* to another system (below). See
[the reference, §18.3](language.md#183-write-backs-rule--does-not-apply-if-).

**Written back, the way back** — A program is *written back* when an exporter turns
it into another system's format, usually to run it on that system's engine as a
check; *the way back* is that direction as a whole. See
[The ideas you will meet](../integrations/index.md#the-ideas-you-will-meet).
