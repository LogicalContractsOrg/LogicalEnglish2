# Other systems: importing and exporting

*Kind: guide · Audience: experts in another rule system, and users who open its files · Status: current (checked 2026-12-08)*

The editor of Logical English 2 (LE2) opens the files of other rule systems and
contract systems as Logical English (LE), and writes some Logical English
programs back in the format of another system. Both directions are done by
*translators*: programs that follow fixed mapping rules, so that the same file
always gives the same result, and that use no language model. A translator
reports whatever it could not translate, and leaves it in the program where a
person can see it.

This page is the map of the translators: which systems the editor reads and
writes, what you get when you open another system's file, and what happens when
an export is refused. It also defines, in [The ideas you will meet](#the-ideas-you-will-meet),
the words that every guide to a system uses. Each system has its own guide,
linked from [the table](#the-systems). The results of the checks, system by
system, are in [the Migration Gallery](gallery.md).

## Contents

- [What a twin looks like](#what-a-twin-looks-like)
- [The ideas you will meet](#the-ideas-you-will-meet)
- [The map](#the-map)
- [The systems](#the-systems)
- [Opening another system's file](#opening-another-systems-file)
  - [What you get](#what-you-get)
  - [What could not be translated](#what-could-not-be-translated)
- [Show the Original](#show-the-original)
- [Exporting to another system](#exporting-to-another-system)
  - [When an export is refused](#when-an-export-is-refused)
- [The migration twins among the examples](#the-migration-twins-among-the-examples)
- [Adapters: keep the callers](#adapters-keep-the-callers)
- [See also](#see-also)

## What a twin looks like

The Epilog site of Stanford University has a small ruleset about family
relations. Its rules file, `kinship.rules`, defines grandparents, ancestors and
a few other relations over the facts of a separate data file, which say who is
the parent of whom:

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

The Epilog translator wrote the twin `kinship.le`. Its first three rules are
these:

<!-- from: examples/migration/epilog/kinship/kinship.le lines 30-39 -->
```le
a thing is the gp of a second thing if
    the thing is the parent of a third thing
    and the third thing is the parent of the second thing.

a thing is the anc of a second thing if
    the thing is the parent of the second thing.

a thing is the anc of a second thing if
    the thing is the parent of a third thing
    and the third thing is the anc of the second thing.
```

Each Epilog view became a rule, and each predicate became a *template* (a
sentence pattern such as `*a thing* is the parent of *a second thing*`). The six
facts of the data file became a *scenario* called `dataset`, and the answers
that EpilogJS, the Epilog engine, gives for each view became the scenario's
expected answers, for example
`gp expects answers ["art is the gp of cal", "art is the gp of cam", "art is the gp of cat", "art is the gp of coe"].`
Beside the twin are its ledger, `kinship.ledger.md`, which lists the five views
as *encoded* and reports that the twin reproduces EpilogJS's answers to all five
queries, and the folder `sources/`, which holds the two Epilog files unchanged.
To open it, see [the twin of `kinship`](/editor/index.html?example=migration/epilog/kinship/kinship).

## The ideas you will meet

The guides to the systems use the words below without defining them again. The
terms of Logical English itself (template, scenario, query, explanation) are in
the [glossary](../reference/glossary.md).

**Translator, importer, exporter.** A translator reads the files of one other
system and writes Logical English (an *importer*), or reads a Logical English
program and writes the other system's format (an *exporter*). Each translator is
a folder of `migration/` in LE2; the list is in
[the overview of the translators](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/README.md).

**Twin.** The Logical English program that an importer writes from a program of
another system. A twin says what its source says, in Logical English sentences,
and carries the source's own tests as scenarios with expected answers, so that
running the twin's tests checks the translation against the other system. The
example above is a twin. Most twins are written in timeless Logical English and
run in this editor; the twins of contracts, games and other programs that act
over time are written in *Logical English for LPS* and run in LPS2 (see
[the map](#the-map)).

**Ledger.** The record of a translation, kept beside the twin as
`<name>.ledger.md`, with a copy for programs to read, `<name>.ledger.json`.
It has one row for each element of the source (a rule, a table, a test): the
element, its kind, its *verdict* (below), the mapping that translated it, where
it is in the twin, and a note. Above the rows, a summary gives the count of each
verdict and the result of the source's tests, in the form "Fidelity: **5 of 5**
source test expectation(s) reproduced". To read the ledger of the program in the
front tab, select **File ▸ Show the Ledger…**; after an import, the note below
the menu bar also has a link, **Open the ledger**. The window that shows the
ledger has a button **Save the Ledger**.

**Encoded, approximated, residue.** The three verdicts of the ledger. An element
is *encoded* when a documented mapping rule translated it with its meaning
unchanged. It is *approximated* when the mapping changes its meaning in a
documented way, and the note of its row says how. In the Catala twins, for
example, the note reads "where two of its definitions at one level both apply,
Catala stops with a conflict; the twin takes the first". It is *residue* when no
mapping rule could translate it: the element is then copied into the twin as a
residue block. Some translators use two more verdicts: *skipped*, for an
element that is not a rule (the note says why), and *not addressed*, for a rule
that nothing in the twin encodes.

**Residue block.** The place in a twin where an untranslated element of the
source is kept, word for word, as comments. The translators write it between a
`% RESIDUE <id> BEGIN` line and a `% RESIDUE <id> END` line, with a `% TODO`
line that says what is left to do, the reason the element was not translated,
and the source text after `|` marks. This block is from the Epilog map-colouring
twin, whose source uses a term inside another term, which a place of a Logical
English template cannot hold:

<!-- from: examples/migration/epilog/mapcoloring/mapcoloring.le lines 44-49 -->
```le
% RESIDUE functional_term_1 BEGIN: a sentence with the functional term color(R,H)
% TODO: translate the fragment below by hand, or with the Contract Assistant (residue mode); it was not translated automatically
% a Logical English place holds a constant, not a term (such as not(X), and(P,Q) or cell(a,1)): restate the term as a relation, or write it in an included Prolog resource
%   epilog:
%   | base(color(R,H)) :- region(R) & hue(H)
% RESIDUE functional_term_1 END
```

You can translate a residue block by hand, or let the residue mode of the
Contract Assistant do it (see [What could not be translated](#what-could-not-be-translated)).

**Pending expected answer.** An expected result of a source test that the twin
does not check yet. The translator keeps it in its scenario as a comment, after a
line `% pending — <reason>:`, and the ledger counts it on a separate line
("**49 further expectation(s) are pending** … and are not counted above"). A
pending answer counts neither as an agreement nor as a difference. Most are
pending because the query depends on a residue block, and they become ordinary
expectations again when that block is translated. This pair is from the twin of
a Medical Loss Ratio workbook:

<!-- from: examples/migration/spreadsheet/cms_mlr/cms_mlr.le lines 13708-13709 -->
```le
    % pending — waits for residue r1, r8:
    % q_total_amount_of_rebates expects answers ["the total amount of rebates is 0"].
```

A few are pending for another reason, which the comment states: the other
system's own engine does not reproduce that test case
(`% pending — the engine does not reproduce this case of the test file (fail):`
in two RuleSpec twins), or its answer is of a kind that a Logical English answer
cannot be, such as an assumption or a symbolic constraint (in Blawx and s(CASP)
twins). The count is of expected results, so a guide says how many are pending
and why, next to the number that agrees.

**Oracle.** In testing, the program whose answers are taken as correct. For a
twin, the oracle is the other system's own engine (the Catala interpreter,
EpilogJS, a Drools session, the Axiom engine) run on the source and its tests.
Where that engine cannot be run, a guide names what was used instead, and says
so in its results.

**Written back, the way back.** A program is *written back* when an exporter
turns it into the other system's format, usually so that it can be run on the
other system's engine as a check. The way back is that direction as a whole:
LE to the other system. An exporter first checks that it can say everything in
the program faithfully; if it cannot, it *refuses* and lists the reasons, and
writes nothing (see [When an export is refused](#when-an-export-is-refused)).

**Adapter.** A part of the LE server that answers the applications that used to
call the other system, in that system's own format and at its own addresses, from
the twin. An adapter exists for Oracle Intelligent Advisor and for the DMN engines
Kogito, KIE Server, Camunda 7 and Camunda 8; see [Adapters](adapters.md).

**The sign-in.** The translators are open source, under the Apache License 2.0
of the rest of LE2, and part of every installation of Logical English 2: you do
not install a separate product, although some translators need an outside tool
(Node.js, Python or Java), as the README of each translator says. On the hosted
service (`le2.logicalcontracts.com`) they are available to every signed-in
visitor, with no licence; the sign-in is there so that the service's usage
limits can be counted per account ([Signing in, and what a licence
adds](../guide/accounts.md)). An installation without accounts, such as LE2 on
your own computer, offers them to every visitor. The translators and the twins
are published "as is": nobody undertakes to keep a translator in step with new
versions of the system it reads or writes.

## The map

An arrow into Logical English is an importer; a double arrow means that an
exporter also exists. **LE for LPS** is Logical English with
`the target language is: lps.`: programs that act over time, run in LPS2, the
editor of the sister system LPS (Logic Production System). The systems drawn
next to LE for LPS have their guides in LPS2. Click a system to open its guide.

```mermaid
flowchart LR
  subgraph ins["Insurance products"]
    SO["Socotra"]
    OP["OIPA"]
  end

  subgraph rac["Rules as code"]
    OIA["Oracle Intelligent Advisor"]
    BX["Blawx"]
    EP["Epilog"]
    L4["L4"]
    XL["Excel workbooks"]
  end

  subgraph core["Logical English"]
    LE(["<b>LE</b><br/>timeless rules, scenarios,<br/>explanations, views"])
    LPS(["<b>LE for LPS</b> · in LPS2<br/>actions, fluents, causal laws,<br/>a timeline"])
    LE <-- "one language,<br/>target lps" --> LPS
  end

  subgraph both["Both ways"]
    RS["Axiom RuleSpec"]
    OF["OpenFisca · PolicyEngine"]
    CA["Catala"]
    RU["Rune · CDM · DRR"]
    SC["s(CASP) · Prolog · LE1"]
    LR["LegalRuleML"]
    MS["Bitcoin Miniscript"]
    DMN["DMN · FEEL · STTR"]
    RM["RUML"]
    LO["LOMO"]
  end

  subgraph lpsside["On the LPS2 side"]
    DR["Drools DRL"]
    SOL["Solidity / EVM"]
    DA["Daml / Canton"]
    PO["Ponens"]
  end

  SO --> LE
  OP --> LE
  OIA --> LE
  BX --> LE
  EP -- "rulesets" --> LE
  EP -- "games" --> LPS
  L4 -- "rules" --> LE
  L4 -- "contracts" --> LPS
  XL -- "formulas as rules" --> LE
  LE -. "asks, as a service" .-> XL
  DR -- "decision services" --> LE
  DR -- "stateful rules" --> LPS

  LE <--> RS
  LE <--> OF
  LE <--> CA
  LE <--> RU
  LE <--> SC
  LE <--> LR
  LE <--> MS
  LE <--> DMN
  LE <--> RM
  LE <--> LO
  LPS <--> SOL
  LPS -- "as norms" --> LR
  LPS <--> DA
  LPS <--> PO

  click SO "socotra" "Socotra and Logical English"
  click OP "oipa" "OIPA and Logical English"
  click OIA "oia" "Oracle Intelligent Advisor and Logical English"
  click BX "blawx" "Blawx and Logical English"
  click EP "epilog" "Epilog and Logical English"
  click L4 "l4" "L4 and Logical English"
  click RS "rulespec" "Axiom RuleSpec and Logical English"
  click XL "spreadsheets" "Spreadsheets and Logical English"
  click DMN "dmn" "DMN and Logical English"
  click RM "ruml" "RUML and Logical English"
  click LO "lomo" "LOMO and Logical English"
  click OF "openfisca" "OpenFisca, PolicyEngine and Logical English"
  click CA "catala" "Catala and Logical English"
  click RU "rune" "Rune and Logical English"
  click SC "scasp" "s(CASP), Prolog and LE1"
  click LR "legalruleml" "LegalRuleML and Logical English"
  click MS "miniscript" "Bitcoin Miniscript and Logical English"
  click LE "../reference/language" "The Logical English reference"
  click LPS "https://lps2.logicalcontracts.com/docs/user/integrations/index" "LPS2: other systems"
  click DR "https://lps2.logicalcontracts.com/docs/user/integrations/drools" "Drools and LPS (LPS2 documentation)"
  click SOL "https://lps2.logicalcontracts.com/docs/user/integrations/solidity" "Solidity and LPS (LPS2 documentation)"
  click DA "https://lps2.logicalcontracts.com/docs/user/integrations/daml" "Daml and LPS (LPS2 documentation)"
  click PO "https://lps2.logicalcontracts.com/docs/user/integrations/ponens" "Ponens and LPS (LPS2 documentation)"
```

LPS2 also reads two systems without Logical English, PDDL and Inform 7; they are
on its own map, [other systems in LPS2](https://lps2.logicalcontracts.com/docs/user/integrations/index).

## The systems

| System | Directions | Guide |
|---|---|---|
| Axiom RuleSpec module (United States statutes, regulations and policies, in YAML) | import, export | [Axiom RuleSpec](rulespec.md) |
| Bitcoin Miniscript policy or descriptor | import, export | [Bitcoin Miniscript](miniscript.md) |
| Blawx project (version 1) | import | [Blawx](blawx.md) |
| Catala program (English or French), with its test scopes | import, export | [Catala](catala.md) |
| Daml (Canton) | import, export, as LE for LPS | [Daml, in the LPS2 documentation](https://lps2.logicalcontracts.com/docs/user/integrations/daml) |
| DMN decision model (OMG DMN 1.1 to 1.6, FEEL; the Dutch STTR files), with a TCK test file next to it | import; export as DMN 1.6, with the scenarios as TCK test cases; an adapter answers the callers of Kogito, KIE Server and Camunda | [DMN](dmn.md) |
| Drools rule base (DRL) | import, as LE for LPS, or as a decision service in LE when the rules only insert facts | [Drools, in the LPS2 documentation](https://lps2.logicalcontracts.com/docs/user/integrations/drools) |
| Epilog program | import: rulesets as LE, games as LE for LPS | [Epilog](epilog.md) |
| Excel workbook (`.xlsx`, `.xlsm`): formulas, lookup tables, the values the workbook saved | import; a program can also ask a workbook as a service | [Spreadsheets](spreadsheets.md) |
| L4 file | import: rules as LE, contracts as LE for LPS | [L4](l4.md) |
| LegalRuleML document (OASIS) | import, export | [LegalRuleML](legalruleml.md) |
| LOMO description (Turtle: the Legal Obligation Metadata Ontology of the European institutions) | import, export | [LOMO](lomo.md) |
| Oracle Insurance Policy Administration (OIPA) transaction | import | [OIPA](oipa.md) |
| Oracle Intelligent Advisor project or rulebase | import; an adapter answers the callers of Oracle Intelligent Advisor | [Oracle Intelligent Advisor](oia.md) |
| OpenFisca or PolicyEngine model (Python variables, YAML parameters and tests) | import, export | [OpenFisca and PolicyEngine](openfisca.md) |
| Ponens policies | import, export, as LE for LPS | [Ponens, in the LPS2 documentation](https://lps2.logicalcontracts.com/docs/user/integrations/ponens) |
| RegelRecht law file (Dutch laws as code, in YAML), with its Gherkin scenarios | import, export | [RegelRecht](regelrecht.md) |
| RUML rulemap (the Rulemapping Logic Format 1.0) | import, export; LE can also answer a case in RUML's result format | [RUML](ruml.md) |
| Rune file: ISDA's Digital Regulatory Reporting, the Common Domain Model, or a model of your own | import; export, run on DRR's own engine | [Rune](rune.md) |
| s(CASP) or Prolog program, and the s(CASP) translations of LE1 | import; the other way, **See s(CASP)** in the editor and the s(CASP) engine | [s(CASP), Prolog and LE1](scasp.md) |
| Socotra product configuration | import | [Socotra](socotra.md) |
| Solidity contract | import, as LE for LPS; LPS2 writes a contract back with **Deploy as Solidity…** | [Solidity, in the LPS2 documentation](https://lps2.logicalcontracts.com/docs/user/integrations/solidity) |

## Opening another system's file

**File ▸ Open...** opens a Logical English file (`.le`), and also a file of every
system for which the server has a translator. **File ▸ Import from Another System…**
does the same but offers only the files of other systems; its tooltip lists the
systems that this server can translate from. Several systems share the
extensions `zip`, `xml`, `json` and `txt`, so the translators that accept the
extension look at the content, and the one that recognises the file translates
it. A zipped project is unpacked first; an archive that holds a single folder
is read as that folder.

The server translates the file and opens the result in a new tab. A note below
the menu bar names the translator, says how many parts of the file it could not
translate, and gives the counts of the ledger, with a link, **Open the ledger**.
Click the `×` of the note to close it.

A program in Logical English for LPS (`the target language is: lps.`) acts over
time: it does not answer queries here, and the editor offers **Run in LPS** and
**Legal View** instead. Running it needs the LPS2 server (see
[the editor guide](../guide/editor.md#advanced-features)).

The copy of LE2 that runs entirely in the browser, without a server (the
WebAssembly build), carries one translator only, LOMO
([LOMO and Logical English](lomo.md)), because LOMO needs no outside tool. In
that copy **File ▸ Import from Another System…** and **File ▸ Export to Another System…**
offer only LOMO, and **File ▸ Open...** shows `.le` files and LOMO descriptions
(`.ttl`).

### What you get

The result is an ordinary Logical English program, and you can query it, edit it
and save it with **File ▸ Save As...**. If the source file has its own tests, the
translator writes them as scenarios with expected answers, and
**Misc ▸ Run the Program's Tests…** shows which of them the program passes. The
program starts with a comment that summarises the ledger: the count of each
verdict, how many of the source's expected answers the program reproduces, and
the name of the ledger file. The full ledger is not put in the program, because
it can be longer than the program; it stays beside it on the server, and you can
save it from its window.

The server keeps the uploaded file, its translation, and the files that the
program includes or cites, for one day, so that citations and **Show the
Original…** work while you work on the program. The uploaded file is also kept
inside the program, as one long comment at the end, under a line that names the
file, so that a program you save to your own computer still carries its source.
A file that is not text (a PDF, an archive, a spreadsheet), or a file that is too
long, is named in that comment instead.

### What could not be translated

A translator never abandons a whole file because of one part that it cannot
read: it writes that part into the program as a residue block (see
[The ideas you will meet](#the-ideas-you-will-meet)), and the expected answers that
depend on it become pending. You can translate a residue block by hand. The
*Migration residue* mode of the Contract Assistant can also do it: it translates
only the residue blocks, and then runs the program's tests on the result
([the assistants](../guide/assistants.md#the-contract-assistant)).

A file that no translator recognises still opens: the editor shows a program
that holds the file's text inside a `% TODO` comment, with the reason why no
translator took it. An archive that no translator recognises is refused.

## Show the Original

**File ▸ Show the Original…** shows the files that a program was translated from,
in the source viewer. They are in a `sources/` folder beside the program: an
import puts the uploaded file there, and the published twins keep their originals
there. If there is one file it opens at once; if there are several, the editor
first lists them. Files that are not text (PDF, images, archives) are not listed,
because the viewer shows only text.

**View Original Text**, in the File menu and in the menu that opens when you
right-click a line, goes to the passage of the original that the sentence at the
cursor was translated from. It follows the links that the translators write into
the program: the label of the sentence (`rule ps2_tblock1:` finds the source
element with the key `ps2-tblock1`), the ledger's rows for that sentence, and
whatever the sentence cites. Where the source both defines and mentions an
element, the definition is shown. On a citation, the command opens the cited
passage. If nothing is found, the originals open with a note that says so.

A program can also cite one of those files as the text of a document
(`the text of the policy file is at "sources/…"`); in the explanation of an
answer, the § badge next to a cited step then opens the passage.

## Exporting to another system

**File ▸ Export to Another System…** writes the program of the front tab in the
format of another system. The menu offers only the exporters that apply to that
program: if one applies, the export starts at once, and if several apply, the
editor asks which. The result opens in a window with the exporter's notes (what
the export did not keep, such as comments or layout, although the meaning is
kept), **Copy** and **Save…** buttons, a button for each public playground that
can open the result, and the exported text.

The exporters are these:

| Exporter | Writes | Applies to |
|---|---|---|
| Axiom RuleSpec | a RuleSpec module (YAML), with the scenarios as its test cases | rule programs |
| Bitcoin Miniscript | a Miniscript policy, with its Miniscript and a Minsc link | spending-policy programs |
| Catala | one Catala scope (English dialect), with the scenarios as test scopes | rule programs |
| Daml | one Daml contract, each action a choice, with its scenario as a Daml Script | LE for LPS programs |
| DMN | a DMN 1.6 model with FEEL expressions and decision tables, with the scenarios as TCK test cases | rule programs about one case or one kind of thing |
| LegalRuleML | a LegalRuleML document: rules, obligations and their sources | rule programs |
| LOMO | a LOMO description in Turtle: a register written back, or the rules that cite provisions, described in LOMO's terms | registers, and programs that cite provisions |
| OpenFisca | an OpenFisca tax and benefit system (Python), with the scenarios as its tests | rule programs |
| Ponens | Ponens policies, one for each law that records a breach | LE for LPS programs |
| RegelRecht law file | a RegelRecht law file (YAML), with the scenarios as Gherkin | rule programs about one case |
| RUML | a RUML rulemap: the first query as a tree, its conditions in JSONata, its text in comments | rule programs |
| Rune | the rules changed in a twin of a DRR report, for DRR's own engine | twins of DRR reports |

For example, the editor offers both Miniscript and LegalRuleML for
`migration/miniscript/core_2of3_multisig`. The LPS2 editor has the same exporters
in **Misc ▸ Export to another system…**, and one more of its own,
**Misc ▸ Deploy as Solidity…**. The s(CASP) program of a Logical English program
is shown by **See s(CASP)** (see [s(CASP)](../reference/scasp.md)).

### When an export is refused

An exporter first checks whether it can write the program faithfully. If the
program uses something that the other system cannot express, the exporter
refuses and writes nothing, rather than write a program with another meaning. A
window titled *Not translated to …* says how many problems the exporter found and
lists them; for a problem at a place in the program, it gives the line (a link to
it), the words at that line, and what the other system lacks.

Two examples show refusals:

- `regulatory/eu261_integration` to LegalRuleML. The program has a decision
  table, which LegalRuleML cannot state, and one rule cites a source
  (`according to`) inside `it is not the case that`. The window gives the line of
  the table and, for the second problem, points at the `according to` itself:
  `it is not the case that` alone exports without a problem.
- `migration/miniscript/core_2of3_multisig` to LegalRuleML. The spending rule
  counts signatures (`a number N is the count of each K such that …`), and
  LegalRuleML has no aggregates. The Miniscript exporter writes the same program.

An integrity constraint (`it must not be true that …`) is a problem for every
system that has no constraints of its own. The editor refuses in the same way
wherever it translates a program into another language: **See s(CASP)** and the
s(CASP) engine show the same list when a program uses something that s(CASP)
cannot state.

## The migration twins among the examples

The translators were run on published programs of their source systems, and the
twins whose sources allow it are among the examples. To open one, select
**File ▸ Open example from server...**, or use the landing page. Each has its
ledger, the tests of its source as scenarios, and its `sources/` folder. The
folders of `examples/migration/` in LE2 are these:

- `blawx/`: 15 Blawx projects, Acts encoded in Blawx version 1;
- `catala/`: Catala programs of United States tax law and of French law
  (Français Logique), the French housing allowance among them;
- `dmn/`: the DMN Technology Compatibility Kit (TCK) at compliance level 2, the
  Benefit Decision Toolkit of Code for Philly, and example models of Dutch
  government rules (RONL, under the EUPL-1.2);
- `epilog/`: the rulesets of the Epilog site (the README of that folder lists
  them);
- `l4/`: the examples and courses of L4, their rules;
- `legalruleml/`: the examples of the LegalRuleML specification;
- `lomo/`: LOMO descriptions of EU legislation, as registers;
- `miniscript/`: Bitcoin spending policies, each with a custody view, flip
  queries for lost keys, and scenarios from recorded spending attempts on a test
  chain;
- `oipa/`: OIPA transactions on example plans that we wrote;
- `regelrecht/`: Dutch laws from RegelRecht's corpora (the demo corpus in
  `demo/`), among them the excise act, the election act and the healthcare
  allowance;
- `rulespec/`: United States benefit and tax rules from the RuleSpec programs of
  Axiom (SNAP food assistance, the Child Tax Credit, the Earned Income Tax
  Credit, Supplemental Security Income, Medicaid);
- `ruml/`: the examples of the RUML specification and the fixtures of its tests;
- `scasp/`: s(CASP) programs, including LE1's own;
- `spreadsheet/`: the 2025 Medical Loss Ratio calculator of the United States
  Centers for Medicare & Medicaid Services.

The twins written in Logical English for LPS (Daml, Drools, Ponens, Solidity,
the contracts of L4, the Epilog games) are among the examples of LPS2.

Some twins are not published, because the licence of their source does not
allow a changed copy to be published under this repository's Apache License
2.0: the public Oracle Intelligent Advisor projects that state no licence,
Socotra's product library, ISDA's Digital Regulatory Reporting (DRR) rules, the
Dutch *bruidsschat* decision tables, the spreadsheets whose publishers state no
licence, and the models of OpenFisca and PolicyEngine, whose AGPL-3.0 licence
would apply to their twins. The translators of these systems are open source
like the others. When you run one on your own installation, it writes its twins
to a private folder: the one that the setting `LE_PRIVATE_TWINS_DIR` names, or
`build/private/` in LE2. The twins made by the authors are in the private
repository lpsPlus, in `examples/migration/`; an installation that has lpsPlus
shows them only to visitors who hold the LE Contract Assistant licence, which includes the private examples
([Signing in, and what a licence adds](../guide/accounts.md)).

## Adapters: keep the callers

A twin can also answer the applications that called the other system, in that
system's format. The part of the server that does this is an adapter: there is
one for Oracle Intelligent Advisor, and one for the DMN engines Kogito, KIE
Server, Camunda 7 and Camunda 8. See [Adapters](adapters.md).

## See also

- [The Migration Gallery](gallery.md): the result of each translator, with a twin
  to open and a video.
- [The glossary](../reference/glossary.md), [the editor guide](../guide/editor.md),
  [the language reference](../reference/language.md).
- [Logical English for LPS](../reference/lps-target.md), and in LPS2:
  [the LE for LPS reference](https://lps2.logicalcontracts.com/docs/user/reference/le-for-lps)
  and [other systems in LPS2](https://lps2.logicalcontracts.com/docs/user/integrations/index).
- For developers: how the translators work, the ledger, and how to add a translator,
  [migration](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/docs/dev/migration.md); the code of the translators,
  [the folder `migration/`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/README.md).
