# LogicalEnglish2 documentation

| Folder | What | Published |
|---|---|---|
| [`user/`](user/) | the user documentation: tutorials, guides, references, the API. [`user/nav.json`](user/nav.json) is its table of contents, from which the editor's Help menu, the landing page and the documentation viewer are built | yes, at `/docs/user/…` |
| [`dev/`](dev/) | how the system is built: architecture, the assistants, migration, the debugger, the graph, telemetry, email | no |
| [`project/`](project/) | plans, papers, research material, and an archive of superseded documents | no |

The viewer's shared script, `web_extras/docsview/docs-extras.js` (identical in LE2 and LPS2:
keep the copies equal), gives every document three things. **Search**:
`/docs/search?q=…` searches the documents of `nav.json`, section by section,
deterministically; a document not in `nav.json` is not searched. **Links to
the other IDE**: write them as `https://lps2.logicalcontracts.com/docs/user/…`
(from LE2) or `https://le2.logicalcontracts.com/docs/user/…` (from LPS2); the
viewer rewrites them to wherever the other IDE is (le2.DOMAIN ↔ lps2.DOMAIN; on
localhost ports 3000 ↔ 3060; `?peer=<origin>` overrides). **Diagrams**:
`mermaid` code blocks are drawn with the local `mermaid.min.js`, and their
`click` links are rewritten the same way.

Every document says under its title what kind of document it is, for whom,
and whether it is current. A plan that has been implemented says where its
result is documented.

## How documents are written

This section is the one copy of the writing rule for LE2, LPS2, lpsPlus and
InsurLE2: the other three repositories point here. It replaced, on 8 December
2026, a rule that asked every page to be written in ASD-STE100 Simplified
Technical English for a reader with no technical training. Applied to every
kind of page, that rule produced text that read as childish and repetitive
(the diagnosis is lpsPlus's `docs/strategy/DocumentationUpgrade.md`). What
it got right is kept below.

### Who reads what

Write for the person who will actually read the page. That person is
different for each kind of document, and the header line of each document
names the kind.

| Kind | Reader | Knows | Does not know | Manner |
|---|---|---|---|---|
| Tutorial | A newcomer, who may be a lawyer or a policy officer | Their own field | Logical English, the editor | *We* and *you*; small numbered steps; show what the reader should see after each step; keep explanation to a clause and a link |
| Guide to a feature | A user at work | The basics of the language | This feature | *You*; say what the feature is for, then the steps, then the limits |
| Reference | Someone looking one thing up | Enough to search | The detail | Neutral statements; every entry in the same pattern; an example for each construct; no teaching |
| Migration guide | An expert in the other system, usually a programmer or a modeller | The other system, thoroughly | Logical English or LPS | See "The shape of a migration guide" below |
| Text that the software shows (menu tips, messages, explanations of an answer, an assistant's reply) | Anyone | What is on the screen | Everything else | One or two plain sentences; no project slang |
| Developer document, README | A programmer new to this code | Programming | Our history and our private names | Ordinary technical English; no codes that point to unpublished papers |

### Plain, and written for an adult

Plain language is not simplified language. The test for a sentence is
whether a knowledgeable colleague would say it aloud to this reader. Explain
what this reader does not know, once, where it first matters. Do not explain
what this reader knows already: a Daml developer knows what a compiler is,
and a Catala developer knows what Catala is.

The names of the ideas these systems teach (a template, a scenario, a
fluent, an event, a reactive rule) are part of what is being taught. Use
them, and define each at first use or link to the glossary. Other jargon
(*parse*, *instantiate*, *hook*, *endpoint*, *payload*) is replaced by
ordinary words, or explained where it first appears, unless the page is for
programmers who use the word themselves.

### Sentences

The reader should never have to work out how a sentence is connected with the
one before it. A run of short sentences with one idea each makes the reader do
that, because the connections are what was cut out to make them short. Do not
shorten sentences for its own sake. Keep an idea together with its condition
and its reason: "If the source has its own tests, the translator writes them as
scenarios" is one idea, not two. Keep the words that carry the reasoning (*if*,
*because*, *so*, *but*, *which*, *although*). There is no limit on words; a
sentence past thirty words deserves a second look, and so does a paragraph in
which every sentence has the same length.

**Start with the familiar idea, and end with the new one.** The best way to
connect two sentences is to start the second with something that the reader
already has in mind, which is often the idea that the first one ended with. The
new idea comes last, where the next sentence can pick it up:

| Hard to follow | Easy to follow |
|---|---|
| The translator writes a ledger. Each element of the source has a row. Verdicts are of three kinds. The guide explains them. | The translator also writes a *ledger*, which has one row for each element of the source. Each row gives a *verdict*, which says how well that element was translated. The three verdicts are explained in the guide. |

The sentences on the right are longer and there are fewer of them, but what
makes them easy is their order: *ledger* ends one idea and *row* continues it,
*row* leads to *verdict*, and *verdict* to the guide. The last one is in the
passive voice, and rightly so, because the passive puts the familiar idea
first. Where neither order is more familiar, prefer a subject that acts: "the
editor checks the document" rather than "the document is checked".

### Pronouns

Use *it*, *they*, *this* and *that* when the reader cannot mistake what is
meant. Repeat the noun when another noun has come between, or when the
pronoun would be far from its noun. Write "this value" or "this rule" where a
bare "this" would be vague.

### Words

Choose the word that the readers of this document would use. A language model
has read the whole of the internet and draws on all of it, so it easily picks a
word that is correct but is not common in the field of the document. Such a
word is often only an elegant rewording of one that the document already uses,
and it costs the reader some effort to find out that nothing new was meant.

**Keep to one vocabulary, and a small one.** Before you write a new term, look
for the one that is already there: in this document, in the glossary
(`user/reference/glossary.md`, which is the list for all our documents), or in
the field's own literature. Call each thing by that one name throughout a
document, and by the same name across documents. Use the other system's own
words for its things, and ours for ours. This holds for verbs too, when the
verb names something that matters to the argument: a program that is
*translated* in the first section is not *rendered*, *ported*, *carried over*
or *read into* another language in the third. To repeat a term is not a fault
of style. Ordinary verbs and connectives can vary, as they do in any good
writing.

Address the reader as *you*. Write *see* for a cross-reference, and "follow
these steps" or "To do X:" before a procedure. Spell out an abbreviation the
first time each document uses it. Avoid inflated phrases ("serves as", "plays a
crucial role") and words that are only there to sound formal (*thus*,
*utilise*, *tells* for *says*).

### Verbs that bring things to life

English often gives an inanimate thing a verb of action, and in most cases this
is natural: *the table shows*, *the rule says*, *section 3 describes*, *the
translator writes*. It is easily overdone, and then it is one of the signs by
which a reader recognises text that a machine wrote: a format that *refuses*,
numbers that *tell a story*, a sentence that *earns its place*, two languages
that *meet*. When the verb needs a person, name the person ("we chose the
format because…"), name the program that does the work, or say it with the
passive or with *is* and *has*. In the same way, do not make software think,
feel or want: a translator *writes*, *reads*, *reports*; it does not *believe*
or *decide*.

### Numbers

A number says what it counts, out of how many, compared with what, and when.
Write "The twins gave the same answer as the Catala interpreter (the nightly
build of 22 August 2026) for all 129 expected answers of the nine programs",
not "129 of 129". If some answers could not be checked, say how many and why
in the same place.

### Examples

Introduce every block of program text with a sentence that says what it is,
and say afterwards what the reader should notice. An example is taken from a
file in the repository and runs as printed. When a block is copied from a
file, put a comment just before it, `<!-- from: path/to/file lines 3-20 -->`
(path from the repository root; omit `lines` for the whole file), so that
`testing/check_docs.py` can compare the two. A link from a user document to a file outside `docs/`
(a translator's README, an example) is written as its GitHub URL, because the
hosted viewer serves only `docs/`.

### Say each thing once

A limit is stated in one section. A definition is given at first use, or
linked to the glossary. A paragraph that would be the same in every guide
belongs on one page that the guides link to.

### Steps

A procedure is a numbered list. Each step is one action and starts with the
verb (*Select*, *Click*, *Run*). Say where before what. Put a warning before
the step it applies to, and the result after the list. Names from the screen
are in bold and spelled as the software spells them. This is the part of
Simplified Technical English that suits our documents, and it applies to
procedures only.

### The shape of a migration guide

A migration guide (`user/integrations/<system>.md`) is read by an expert in
the other system. Its title is "*System* and Logical English" (or "… and
LPS"). The sections, in this order:

| Section | Content |
|---|---|
| Opening | Four to six sentences: who the guide is for and what they are assumed to know; what the translator gives them, in their system's own words; which directions exist; what is not covered, with a link down |
| At a glance | One table: reads; writes; needs (outside tools); checked against; result, with its date; where the twins are; licence of the twins |
| A small example | The complete source program, the complete twin, one query with its answer and explanation, and a few lines on what the translator made of each part |
| Try it | Numbered steps to open a file of the reader's own, or the example. The sign-in in one clause, with a link to the shared page |
| How *System* maps to Logical English | A table in the order and vocabulary of the source system: construct, Logical English form, note. Then a short subsection, with a source and twin pair, for each mapping that is not obvious |
| Differences in meaning | Where the twin behaves differently from the source, and why |
| What is not translated | What the translator leaves, what the reader sees in its place (a residue block, a pending answer), and what to do |
| Back to *System* | Only where an exporter exists: what is written, what is refused |
| How the translation was checked | The other system's engine or test suite, its version, the date, a table of results with units, and where the differences are |
| The published twins | What is in `examples/migration/<system>/`, and under which licence |
| See also | The other system's own documentation; our reference pages |

Developer detail (scripts, environment variables, the history of the work)
goes in the translator's README in `migration/<system>/`, which the guide
links to once. The ideas every guide uses (twin, ledger, the three verdicts,
residue block, pending answer, written back, the sign-in) are defined once,
in the section "The ideas you will meet" of `user/integrations/index.md`, and
the guides link there.

Match the register of the source system's own documentation. For the
academic systems (Catala, Epilog, s(CASP), PDDL, Inform 7, Blawx) *we* is
natural in a walk-through, and a sentence of motivation before a mapping is
expected. For the standards (LegalRuleML, LOMO, RUML, DMN, RuleSpec, Rune and
the Common Domain Model, Miniscript, Ponens) state the mapping impersonally,
with exact element names, and do not rank one format against another. For
the vendor and platform systems (Oracle Intelligent Advisor, OIPA, Socotra,
spreadsheets, Solidity, Daml, Drools, OpenFisca, L4) write to *you*
throughout, and show the example as the reader sees it in their own tool.

### Documents in other languages

A document in Portuguese, Spanish, French, Italian or German follows the
same principles in the idiom of that language, as a careful native writer of
technical prose would write it. The examples and word lists of this English
section do not transfer. The names of the language's ideas are those of the
language's own keywords (`i18n/`), and the terms of the glossary are
translated once, in the document, and then kept.

### What to look for when revising

Read the page aloud. Then look for: the same noun as the subject of three
sentences in a row; a run of short sentences that should be one; a definition
of something this reader knows; a sentence that starts with something new, and
leaves its connection with the sentence before to the end or to the reader; a
second word for something that already has a name; a verb that a thing cannot
do; the same fact in two sections; a number without its unit; a bullet list
where a paragraph or a table would say it better; a bold label at the start of
every bullet; a closing sentence that repeats the paragraph; a word that is
only there because a list approved it.
`python3 testing/check_docs.py` reports some of these; it warns, it does not
rewrite.

### What does not change

Program text, screenshots, link targets, quotations and any heading that
another document links to stay as they are. The header line of each
document, in italics under the title, says what kind it is, for whom, and the
date on which its content was last checked against the software.

## The documents

**User documentation** (`user/`)

- Tutorials: [Introduction to Logical English](user/tutorials/intro-to-le/intro-to-le.md), [querying a program](user/tutorials/querying-a-program.md), [LE Views](user/tutorials/views.md); in other languages: [Português Lógico](user/tutorials/intro-pt.md), [Español Lógico](user/tutorials/intro-es.md), [Français Logique](user/tutorials/intro-fr.md), [Italiano Logico](user/tutorials/intro-it.md), [Logisches Deutsch](user/tutorials/intro-de.md)
- Guides: [the editor](user/guide/editor.md), [other languages](user/guide/languages.md), [signing in and licences](user/guide/accounts.md), [the executive view](user/guide/executive-view.md), [readable documents](user/guide/readable-documents.md), [the assistants](user/guide/assistants.md), [coding assistants](user/guide/coding-assistants.md), [the Proof Game](user/guide/proof-game.md), [the verifier's warnings](user/guide/warnings.md), [privacy](user/privacy.md)
- Reference: [the language](user/reference/language.md) (also in [Portuguese](user/reference/language.pt.md), [Spanish](user/reference/language.es.md), [French](user/reference/language.fr.md), [Italian](user/reference/language.it.md) and [German](user/reference/language.de.md)), [the glossary](user/reference/glossary.md), [the extensions](user/reference/extensions.md) (the hosted service), [s(CASP)](user/reference/scasp.md), [LPS as a target](user/reference/lps-target.md), Logical English for LPS (in LPS2: `docs/user/reference/le-for-lps.md`)
- Other systems: [the map, and the ideas every guide uses](user/integrations/index.md), [the gallery](user/integrations/gallery.md), [adapters](user/integrations/adapters.md), and a migration guide per system: [Blawx](user/integrations/blawx.md), [Catala](user/integrations/catala.md), [DMN](user/integrations/dmn.md), [Epilog](user/integrations/epilog.md), [L4](user/integrations/l4.md), [LegalRuleML](user/integrations/legalruleml.md), [LOMO](user/integrations/lomo.md), [Bitcoin Miniscript](user/integrations/miniscript.md), [Oracle Intelligent Advisor](user/integrations/oia.md), [OIPA](user/integrations/oipa.md), [OpenFisca and PolicyEngine](user/integrations/openfisca.md) (and [OpenFisca-France, en français](user/integrations/openfisca-france.md)), [RuleSpec](user/integrations/rulespec.md), [RUML](user/integrations/ruml.md), [Rune](user/integrations/rune.md), [s(CASP), Prolog and LE1](user/integrations/scasp.md), [Socotra](user/integrations/socotra.md), [spreadsheets](user/integrations/spreadsheets.md); Daml, Drools, Inform 7, L4 contracts, PDDL, Ponens and Solidity are in LPS2's `docs/user/integrations/`
- API: [the web API](user/api/web-api.md), [MCP](user/api/mcp.md); and [the history](user/history.md)

**Developer documentation** (`dev/`): [architecture](dev/architecture.md), [the LE Assistant](dev/assistant.md), [the Contract Assistant](dev/contract-assistant.md), [LE Views](dev/views.md), [migration](dev/migration.md), [debugger](dev/debugger.md), [graph](dev/graph.md), [telemetry](dev/telemetry.md), [email](dev/email.md) (Brevo, for the Contract Assistant's results), [deploying as a static site](dev/deploy-vercel.md) (the WebAssembly build: LE2 in the browser, on Vercel), [serving more people](dev/scaling.md) (bigger machines, more machines, the budget of the server's keys), [i18n](../i18n/README.md), the LE2↔LPS2 interface (in LPS2: `docs/dev/le-lps-interface.md`).

**Project documents** (`project/`): [plans](project/plans/), [papers](project/papers/), [research](project/research/), [archive](project/archive/).

The LLM features read documents by path — the language reference in
particular (`le_assistant_light.pl`, lpsPlus's `contract_assistant/le_contract_assistant.pl`,
`AGENTS_LE_template*.md`, `llm/mcp.pl`): move one only together with them.
`vibeCodingNotes.md` is private notes, not served and not in the image.
