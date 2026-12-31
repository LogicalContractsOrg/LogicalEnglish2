# Translators into Logical English: the shared machinery

*Kind: developer document · Audience: programmers who maintain a translator or add one · Status: current (checked 2026-12-08)*

A **translator** reads a program of another rule system (a DMN decision
model, a Catala scope, a Solidity contract, an s(CASP) program) and writes it
as Logical English (LE); some translators also write an LE program back in
the other system's format. The program a translator writes is called a
**twin**: it says what the source says, and it carries the source's own tests
as its scenarios, so that running the twin checks the translation.

The translators live in `migration/`, one folder per system, and
[`migration/README.md`](../../migration/README.md) lists them. Each folder's
`README.md` describes its own mapping and results. This document describes
what they all share, which lives in the root of this repository and knows
nothing of any source system, and then shows how to add a translator. The
user's view of the same machinery is in
[`docs/user/integrations/index.md`](../user/integrations/index.md).

## Contents

1. [The parts](#1-the-parts)
2. [Adding a translator](#2-adding-a-translator)
3. [Opening another system's file (`le_import.pl`)](#3-opening-another-systems-file-le_importpl)
4. [The Migration IR](#4-the-migration-ir)
5. [The writer (`le_writer.pl`)](#5-the-writer-le_writerpl)
6. [The ledger, the source tests and fidelity (`le_migration.pl`)](#6-the-ledger-the-source-tests-and-fidelity-le_migrationpl)
7. [Dated versions: the calculation date](#7-dated-versions-the-calculation-date)
8. [Adapters: the mapping file a translator writes](#8-adapters-the-mapping-file-a-translator-writes)
9. [The disclaimer every twin carries](#9-the-disclaimer-every-twin-carries)
10. [History](#10-history)

## 1. The parts

A translator turns the source into a Prolog term, the **Migration IR**
(intermediate representation), and the shared code does the rest:

```
source files ──translator──▶ Migration IR ──le_writer.pl──▶ <name>.le
source tests ──translator──▶ test(...) terms ──le_migration.pl──▶ scenarios with expected answers
             ──translator──▶ ledger entries ──le_migration.pl──▶ <name>.ledger.md, <name>.ledger.json
```

| File | What it does |
|---|---|
| `le_writer.pl` | Writes LE text from the Migration IR (§4, §5). It also turns a loaded LE program back into IR, for the exporters, and reads plain Prolog and s(CASP) into IR |
| `le_migration.pl` | Adds the source's tests to the program as scenarios, writes the **ledger** (one row for each element of the source, saying how it was translated), runs the twin's tests against the source's expected answers, and puts the disclaimer at the top of every twin (§6, §9) |
| `le_argument_names.pl` | Names the places of a twin's sentences, so that a sentence does not say the same word twice ([§5](#the-names-of-the-places-le_argument_namespl)) |
| `le_import.pl` | The registry that the editor's File ▸ Open, File ▸ Export and the evaluators go through, with what every import gets for free: the originals kept beside the program and inside it, and a summary of the ledger (§3) |
| `migration/le_importers.pl` | The rows of that registry for the translators of `migration/`: one row for each translator, which loads it only when a file of its kind is opened or a program is exported. `le_kbs.pl` loads this file when it is there |
| `migration/le2_paths.pl` | Where LE2, LPS2 and the twins are, so that no translator holds a fixed path (below) |
| `le_adapter.pl`, `migration/adapter_access.pl` | The adapter kit: a twin answers the callers of its source system (§8), and who may call it |
| `lib/*.le` (with `lib/*.pl`) | LE libraries that twins include: `temporal` (dates, periods, lock times), `rounding` (half up, half even, down, up, to a step), `feel` (the FEEL functions DMN needs), `deontic` (obligations, permissions, prohibitions), `lists`, `maths`, `text`, `scales` (marginal tax scales), `l4_daydate` (L4's date library) and `lomo` (the words of LOMO). `le_migration:copy_library/2` copies one beside a twin. A template a translator declares `included` whose words are a function of one of them is written as that function |
| `le_wording.pl` | Wording tables: `<stem>.wording` beside a source, one line per relation (`name: words with *places*; known as X`), the format of LPS2's Drools reader, for every translator that names relations by hand. Read by the LPS-to-LE converter (`le_lps_from_internal/4`, option `wording_file`; LPS2 passes the file beside the `.lps` source), PDDL (`<domain>.wording`), Daml (`<project>.wording` in the twin's folder) and Solidity (`<contract>.wording` beside the `.sol`) |
| `docs/dev/residue-reasons.md` | The reasons the twins give for their residue, grouped by what in the language would lift them |

The residue mode of the Contract Assistant, which asks a language model to
translate what a translator left as residue, is not part of this
repository: it is described in the private lpsPlus repository, in
`contract_assistant/docs/residue.md`.

### Where the twins go

A twin lives in the public repository of the language it is written in,
under `examples/migration/<system>/`: timeless LE twins in this repository
(Blawx, Catala, DMN, the Epilog rulesets, the rules of L4, LegalRuleML,
LOMO, Miniscript, OIPA, RuleSpec, RUML, s(CASP), one spreadsheet), and twins
in LE for LPS in LPS2's `examples/migration/` (Daml, Drools, Ponens,
Solidity, the contracts of L4, the Epilog games).

A twin is a translation of its source, so it can be published only where the
source's licence allows a changed copy under this repository's licence, or
beside it with its own licence stated. The twins of these sources are never
written into this repository or into LPS2: the Oracle Intelligent Advisor
projects that state no licence, Socotra's product library, ISDA's Digital
Regulatory Reporting rules (read by the Rune translator), the Dutch
*bruidsschat* DMN files, the spreadsheets of publishers that state no
licence, and OpenFisca and PolicyEngine, whose AGPL-3.0 would apply to the
twins.

`le2_paths:twins_dir/2` says where a system's twins go, from one row of
`twins_home/2` for each system (`le2`, `lps2` or `private`). The private
place is `private_root/1`: `$LE_PRIVATE_TWINS_DIR` if it is set, otherwise a
checkout of lpsPlus that already holds such twins (`$LPS_PLUS_DIR`,
`../lpsPlus`, `/lpsPlus`), otherwise `build/private/` inside this
repository, which git ignores. A translator whose twins are only partly
private (the Rune translator, the spreadsheet translator, the DMN translator
for the *bruidsschat*) asks `private_root/1` itself for those.

### Who can use the translators

The translators are open source, under this repository's Apache-2.0 licence;
their copyright holder is Miguel Calejo (the root `NOTICE`), and they are
published "as is". Every installation of LE2 offers them, though a
translator may need a program of its own (Node.js, Python, Java), as its
README says. The WebAssembly build leaves `migration/` out, except the LOMO
translator, which is plain Prolog (`wasm/pack.pl`).

On a server that has a sign-in (the hosted one), the translators are
available to every signed-in visitor, with no licence. The sign-in is there
so that the limits on use (`le_throttle.pl`) have an account to count
against. On a server without a sign-in, and on the command line, every
request may use them. The check is in one place, `adapter/2` of
`migration/le_importers.pl`, which asks `le_entitlements:entitled(converters)`;
`classic_web_api:identify_visitor/3` says who the visitor is.

### What LE itself gained for the translators

Some sources say things LE could not say before. These were added to the
core language, not to a translator, so that every program can use them:

| What | Where |
|---|---|
| Integer division `//` and remainder `mod` | `le_grammar.pl` |
| A function (`the functions are:`, `docs/user/reference/language.md` §2.4) or a constant as an operand of a formula; the writer uses it where a value's inputs are already known | `le_grammar.pl`, `le_writer.pl` (`operand_function/3`) |
| Integrity constraints, `it must not be true that …` (language.md §3.3) | the Prolog and s(CASP) targets |
| `*a sentence* is the case`, which the deontic library needs | `reasoner.pl` (`le_holds/1`) |

## 2. Adding a translator

The smallest translator is the one for s(CASP) and Prolog, in
`migration/scasp/`: 1,078 lines of Prolog with its tests, where the others
have from about 1,500 lines (Drools) to about 9,900 (DMN), counting their
Prolog, Python, Java and JavaScript but not their corpora. It is small
because the reading of s(CASP) into the IR is in the core (`le_writer:prolog_file_to_ir/3`, §5),
but it has every other part a translator needs: a registry row, a
Migration IR, a ledger, an oracle run in another process, pending answers,
tests, a build script and published twins. This section follows it. For a
translator that builds its IR itself from a foreign format, read
`migration/oipa/` next (`oipa_reader.pl`, 208 lines, reads the XML;
`oipa_twin.pl`, 863 lines, builds the IR).

### 2.1 The files

| File | What it does |
|---|---|
| `scasp_source.pl` | Reads a source file: its clauses with their line numbers and variable names, the scenarios and queries that LE1 wrote into its s(CASP) programs, and the statements s(CASP) cannot read, kept with their text |
| `scasp_twin.pl` | Builds the migration term (§2.3): the IR, the ledger and the tests, whose expected answers come from s(CASP) itself (§2.5) |
| `scasp_import.pl` | What the editor's File ▸ Open calls: `detect_scasp/1` and `import_scasp/3` |
| `corpus.pl`, `build.pl` | The programs the published twins come from, and the script that writes the twins into `examples/migration/scasp/` |
| `test_scasp.pl` | The tests, run by `testing/run_tests.sh migration scasp` |
| `README.md` | What the translator reads and writes, how to run it, the mapping, the results with their date |

### 2.2 The registry row

This is the row in `migration/le_importers.pl`:

<!-- from: migration/le_importers.pl lines 67-70 -->
```prolog
le_import:importer(scasp, "s(CASP) or Prolog program (LE1's s(CASP) translations too)",
                   [pl, scasp, lp], File,
                   scasp_import:import_scasp, scasp_import:detect_scasp) :-
    adapter('scasp/scasp_import.pl', File).
```

The arguments are the translator's id, the title the editor shows, the file
extensions it reads, the Prolog file to load, and the import and detect
predicates. The body, `adapter/2`, checks that the request may use the
translators (§1), and finds the file; `le_import.pl` loads it on first use,
so a row costs nothing at start-up. A build that packs only some
translators offers only those whose file exists.

Several translators share an extension (`xml`, `json`, `zip`, `txt`).
`le_import.pl` asks each one's detect predicate, `call(Detect, +Input)`,
which must succeed only on its own system's material (an exception counts as
failure). `detect_scasp/1` reads the file with s(CASP)'s operators and succeeds when it
holds at least one clause that is not a directive.

The import predicate is called as `call(Import, +Input, +OutDir,
-imported(LEFile, Notes))`. `Input` is the uploaded file, or the directory
an uploaded archive was extracted into. `OutDir` is an empty directory in
which the translator writes the `.le` file and everything it includes or
cites; the editor opens the program from there. `Notes` is a list of strings
that the editor shows after the import: what was translated, what was not,
and what the reader should do about it. `import_scasp/3` copies the source
into `OutDir/sources/`, builds the migration term, calls
`le_migration:write_migration/4`, and writes a note from the counts in the
report it gets back. An import predicate may take a fourth argument,
`Options`, which holds `target(lps)` when the LPS2 IDE is the one opening the
file.

A note can also be a next step: `link(Title, Url)`. The reply carries it in
`links`, not in `notes`, and the editor shows it as a link under its report,
opened in a new tab (only a link to a page of the same server, a `Url` that
starts with `/`). In `Url`, `{source}` stands for the name the program opens
as (`imported/<id>/<name>`) and `{folder}` for its folder (`imported/<id>`),
which the translator cannot know when it writes the note. The InsurML
importer of lpsPlus uses one to open the Contract Assistant on its program.

Some translators are in the private lpsPlus repository. Where the
installation has lpsPlus (`le_plus.pl`), the end of
`migration/le_importers.pl` loads lpsPlus's own `migration/le_importers.pl`,
whose rows join the same table and check their own licence.

An archive whose member names use `\` between folders (some Windows tools
write them) is extracted as its folders.

Before an archive is opened, `le_zip_check.pl` reads its structure in plain
Prolog (it also runs in the WebAssembly build). SWI-Prolog's `library(zip)`
can stop the whole server on a damaged archive. In SWI-Prolog 10.1.12,
`zip_open/4` aborts the process on an empty file, on bytes that are not a
zip, on a zip cut short or encoded as UTF-8 on the way, and on an end record
with a wrong offset or count. An entry whose local header disagrees with its
central header makes `zipper_open_current/3` start the debugger: with no
terminal, that ends the main thread's process or aborts a server thread past
`catch/3`. File ▸ Open answers such an upload with the reason, and nothing is
extracted. A translator that opens a zip itself calls
`zip_must_be_safe(File)` first. That predicate throws
`error(format(Msg), zip_refused(Reason))`. Use `zip_check(File, Result)` when
you want the reason as a term.

An exporter has a row of the same shape, `le_import:exporter/6`, and usually
a check, `le_import:export_check/2` (§3.5).

### 2.3 The migration term

A translator builds one term and hands it to `le_migration.pl`:

```prolog
migration(Meta, program(Header, Items), Ledger, Tests)
```

`program(Header, Items)` is the Migration IR (§4). This is the end of
`scasp_twin:twin_migration/3`, which fills `Meta`:

<!-- from: migration/scasp/scasp_twin.pl lines 119-121 -->
```prolog
    get_time(Now), format_time(atom(Date), '%Y-%m-%d', Now),
    Meta = [program(Name), source('an s(CASP) program'), artifacts([Copy]),
            translator('LE2 migration/scasp (scasp_twin.pl)'), date(Date)].
```

| `Meta` field | Meaning |
|---|---|
| `program(Name)` | The twin's name, which is also the base name of its files |
| `source(System)` | The source system, as the ledger's heading names it |
| `artifacts([...])` | The source files translated |
| `translator(Name)` | Which translator wrote the twin, so that a reader can find it |
| `date(D)` | When the twin was written |
| `licence(L)` | The source's licence, when the translator knows it |

All are optional; the ledger prints those that are present.

Here is a whole source from the s(CASP) corpus, a classic of s(CASP)'s own
tests:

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

And this is its twin, after the opening comment and the disclaimer:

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

Notice what came from where. The templates come from the predicates; the
source has no `#pred` annotations, so their wording is made from the
predicate names (`ab/1` becomes `*a thing* is an ab`). Each `#abducible`
became the addition `; unknown`. The `document` item of the IR became `the
text of the source program is at ...`, which lets File ▸ Show the Original
open the source. The source's one `?-` query became `query_1`, and the
scenario `the_program`, with the expected answer computed by s(CASP), came
from the `Tests` list. The scenario's header cites the source document, so
every fact of a scenario that a source test gives carries that provenance
into explanations.

### 2.4 The ledger

The ledger is a list of entries, one for each element of the source:

```prolog
entry(Element, Kind, Verdict, Mapping, InProgram, Note)
```

| Field | Meaning | In the s(CASP) ledger |
|---|---|---|
| `Element` | The source element, named so that a reader of the source can find it: a predicate, a clause, a field, a file and line | `ab/1`, `a clause of flies/1`, `?- not(flies(tweety))` |
| `Kind` | What sort of element it is, in the source's terms | `predicate`, `rule`, `denial`, `scenario`, `query` |
| `Verdict` | `encoded`, `approximated` or `residue` (below) | `encoded` |
| `Mapping` | The mapping rule that was applied, in a few words; the same text for every element translated the same way | `a template (the #pred wording, else a naive one)` |
| `InProgram` | Where the element is in the twin: a template, a rule's label, a scenario's name, or `the rules` | `*a thing* is an ab` |
| `Note` | Anything a reviewer needs to know about this element; `none` when there is nothing | for a predicate that the rules read and nothing defines: that the source does not define it either |

`ledger.md` prints the entries as a table, after a summary of the counts and
of the source tests reproduced; `ledger.json` holds the same, for programs.
A reviewer reads the ledger to see what was translated and how, without
reading the translator.

The verdict is the field that needs judgement:

- **encoded**: the mapping keeps the meaning. Most elements are encoded.
- **approximated**: the element is translated, but its meaning changes in a
  way you can state, and the note states it. For example, OIPA's `ANBAgeOf`
  (the age at the nearest birthday) is written as the age six calendar
  months later, which can differ by a day at the half-year; Blawx's clock is
  written as a fixed date, the day the twin was built. Choose
  *approximated* whenever a case could get a different answer from the twin
  than from the source, even a rare case. If the twin's tests show such a
  difference, mark the expectation pending (§2.5) with the same reason.
- **residue**: the element is not translated. The translator writes it into
  the program as a residue block (the IR item `residue/2`, §4): a comment
  that keeps the source text, with a placeholder where a translation is
  owed. Choose *residue* rather than an approximation when the twin would
  otherwise be wrong without saying so. Leaving an element out without a
  ledger row is never right.

The Contract Assistant, which converts the text of a contract rather than a
program, uses two more verdicts, `skipped` and `not_addressed` (§6.3).

### 2.5 The oracle and pending answers

The expected answers in a twin's scenarios must not come from the twin.
Every translator gets them from the source system: it runs the other
system's own engine on the source and the case, and writes what the engine
answers. That engine is the **oracle**. The twin passes its tests only when
it agrees with it.

In the s(CASP) translator the oracle is `scasp_twin:oracle_answers/4`. It
writes the source program and the scenario's facts to a temporary file, runs
s(CASP) (SWI-Prolog's `scasp` pack) on it in a separate process with a time
limit, and reads back, for each query, the answers, `constraint` when
s(CASP) answers with a constraint rather than a value, or an error. The
other translators follow the same pattern with their own engine: the
Camunda and Drools DMN engines, the Catala interpreter, EpilogJS, the
OpenFisca engine, a Canton sandbox for Daml, and so on. Where the source
already carries expected results (the DMN conformance tests, RuleSpec's test
files), the translator writes those, and runs the engine as well where it
can. OIPA is the exception: no OIPA engine is available, so its oracle,
`migration/oipa/oipa_eval.py`, is an interpreter written from Oracle's
published guide and sharing no code with the translator; its README says
so.

Some expected answers cannot be checked yet. They are written as
**pending**: in the `Tests` list as `pending(Why, expects(Query, Answers))`,
and in the twin as a comment with its reason. This is a pending answer from
`examples/migration/scasp/obligation/obligation.le`:

<!-- from: examples/migration/scasp/obligation/obligation.le lines 62-63 -->
```le
    % pending — s(CASP) answers with a constraint, not a value:
    % query_1 expects answers [].
```

A pending answer counts neither as an agreement nor as a difference. The
ledger says how many there are and why ("N further expectation(s) are
pending"), and the s(CASP) translator's import note says it again. There
are two sources of pending answers:

- The translator marks one itself, as `query_expectation/5` of
  `scasp_twin.pl` does for a constraint answer, or for an answer of
  s(CASP) that a person checked and found not to follow from the source's
  rules.
- `le_migration.pl` marks one when its query depends on a residue block. A
  residue item that declares `concludes([F, ...])` (the IR functors the
  block would define) makes every expectation whose query reaches one of
  them through the IR's rules pending, with the reason `waits for residue
  <id>`. When the block is translated and the twin rebuilt, the expectation
  is checked again.

The oracle usually needs something that is not in this repository: the
engine, and often the source files. A script in the translator's folder
(`fetch_sources.sh` or similar) downloads them into a `.cache/` folder that
the folder's `.gitignore` excludes. Nothing of another system's engine is
copied here.

### 2.6 Writing the twin, and the tests

`le_migration:write_migration(+Migration, +Dir, +Base, -Report)` writes
`Dir/Base.le`, runs the twin's tests, and writes `Base.ledger.md` and
`Base.ledger.json`. `Report` is `report(LEFile, Issues, counts(Encoded,
Approximated, Residue), Fidelity)`, where `Issues` are the writer's
complaints (§5) and `Fidelity` is `fidelity(Passed, Failed, Errors, Rows)`
or `none` when there are no tests. `build.pl` calls it once for each program
of the corpus, in `le2_paths:twins_dir(scasp, Dir)`, and copies each source
into the twin's `sources/` folder.

The tests are `migration/<system>/test_<name>.pl`, in plunit. A test that
needs the engine, a download or LPS2 is skipped when it is missing, with a
`condition/1` option:

<!-- from: migration/scasp/test_scasp.pl lines 56-58 -->
```prolog
test(scasp_answers_on_the_source, [condition(scasp_installed)]) :-
    oracle_answers([p(a)-[], p(b)-[], (q(X) :- p(X), not(r(X)))-[], r(b)-[]], [], [q(_)], [A]),
    assertion(A == answers([q(a)])).
```

`testing/run_tests.sh migration scasp` runs the tests of one translator, and
`testing/run_tests.sh migration` runs those of all of them, each file in a
process of its own. They are not part of the default run, because several
need a download or another system's engine.

### 2.7 What a new translator owes

1. The folder `migration/<system>/`, with an import predicate and a detect
   predicate, and an exporter with its check if the translator writes the
   other way.
2. A row in `migration/le_importers.pl` (and in the table of
   `migration/README.md`).
3. A row in `twins_home/2` of `migration/le2_paths.pl`. Write `private`
   when the source's licence does not allow a changed copy to be published
   under Apache-2.0 (§1).
4. An oracle: the other system's engine, or the source's own expected
   results, never the twin.
5. Tests in `migration/<system>/test_*.pl` that skip what they cannot
   check, and a row in `testing/migration_smoke/manifest.tsv` with one small
   file of the system, for the smoke test (§3).
6. A `README.md` in the folder, with the common skeleton that
   `migration/README.md` describes: what it reads and writes, what it needs,
   the files, how to run it, the mapping, how it is checked with a dated
   result, what is not translated, the licences.
7. A user guide, `docs/user/integrations/<system>.md`, in the shape that the
   section "The shape of a migration guide" of
   [`docs/README.md`](../README.md#the-shape-of-a-migration-guide) gives,
   and its entry in `docs/user/nav.json`.
8. A row in the table of `docs/user/integrations/gallery.md`, a row in "The
   systems" of `docs/user/integrations/index.md` and a box in its map and in
   `docs/user/integrations/systems-map.html`. If the twins are published, a
   line in `examples/migration/README.md` and a `README.md` in
   `examples/migration/<system>/`. A translator that writes LE for LPS also
   needs the matching rows in LPS2's `docs/user/integrations/`.
9. Licences: a file copied from the other system keeps its notice
   (a `NOTICE.txt` beside it), and the section "Files of other authors" of
   `migration/README.md` names it. Published twins whose source asks for
   attribution get a `NOTICE.txt` in `examples/migration/<system>/`.

## 3. Opening another system's file (`le_import.pl`)

File ▸ Open in the editor, and File ▸ Open in the LPS2 IDE for a `.sol`,
send a file that is not LE to the operation `importForeign`, which hands it
to the translator registered for it (§2.2). `importFormats` lists the
registered translators: the editor's file picker offers their extensions,
and File ▸ Import from Another System… offers only theirs. Tests:
`testing/test_le_import.pl`, `editor/tests/import-foreign.spec.ts`.

**The smoke test of all the translators.** `testing/migration_smoke/` opens
one small file of each system on running LE2 and LPS2 servers, writes each
resulting program in every format the server offers, and opens each written
file again (`python3 testing/migration_smoke/smoke.py`; its README says how
to start the servers). Run it after a change to a translator, an exporter or
`le_import.pl`.

### 3.1 The upload and what cannot be translated

The upload is kept under `tmp/imports/<id>/` for a day. An archive is
extracted there (members that would leave that directory are skipped), the
translation is written beside it, and the program opens as the example
`imported/<id>/<name>` (`le_kbs:le_example_relpath/2`), so its includes and
cited documents are found. A fragment the translator cannot translate is
written into the program as a residue block, whose first line is `% TODO:
…` (`le_writer:write_residue/2`). A file that no translator reads, or one
whose translator fails, still opens: its text becomes a TODO comment, with
the reason.

### 3.2 The originals: `sources/` beside the program

What a program was converted from is kept in a `sources/` folder beside it.
The editor's File ▸ Show the Original… (operation `originals`, which lists
that folder's text files; each opens in the source viewer through
`documentText`) shows it. `le_import.pl` copies an upload there unless the
translator has already put there the files its citations use (the Socotra
translator does, under the product's own paths). A translator writing twins
does the same: the Solidity twins' contracts, the Socotra products'
configuration files, the OIA projects' text files, the documents the
Miniscript twins quote. A document the program cites with `the text of D is
at "sources/…"` is then one of those files. The LPS2 IDE's View ▸ The
original this was converted from reads the same folder. The editor's example
list does not show the contents of a `sources/` folder, since it holds
originals, not programs.

### 3.3 The originals again: inside the program, as a comment

A twin among the examples keeps its `sources/` folder, but an upload does
not: its directory is deleted after a day (`forget_old_uploads/1`), and a
program the reader saves to their own disk takes nothing with it but its own
text. So every uploaded text file is also appended to the program it became,
as one comment at the end (`le_import:embed_originals/2`), under a line that
names it. Every line of that comment starts with `%`, so nothing inside the
original (a `*/` above all) can end the comment early and be read as rules.
This is done in `le_import.pl` alone, so every translator gets it. A file
that is not text (judged from its bytes, not its name), and text beyond
`max_embedded_bytes/1`, are named in the comment instead of being copied,
and a comment that cannot be written never makes an import fail. Tests:
`testing/test_embedded_originals.pl`.

### 3.4 The ledger: summed up in the program, shown whole by the editor

When the translator wrote `<name>.ledger.json` beside the program,
`le_import:prepend_ledger_summary/1` (called after `embed_originals/2`)
puts a short comment at the top of the program: the counts of encoded,
approximated and residue elements, the source's expected answers the
program reproduces, and the name of `<name>.ledger.md`. The whole ledger is
not put in the program, because it can be longer than the program and it
describes the translation, not the program the reader goes on to edit.

The editor shows the whole ledger: the import note's "Open the ledger" (the
reply's `ledger: true`) and File ▸ Show the Ledger… ask the `ledger`
operation (`le_api:handle_ledger/2`), which reads `<program>.ledger.md`
beside the program. The published twins have one too. The ledger window
offers to save the file, since the upload's directory is deleted after a
day. Messages: the keys `import_ledger_*` in `i18n/messages.csv`. Tests:
`testing/test_embedded_originals.pl`, `editor/tests/import-foreign.spec.ts`.

### 3.5 The other way: exporting (`exporter/6`)

File ▸ Export to Another System… in the editor (and the LPS2 IDE's Misc ▸
Export to another system…, through `le_service:le_export/4`) writes the
loaded program in another system's format. An exporter registers itself
with one clause:

```prolog
le_import:exporter(Id, Title, Extension, File, Module:Export, Module:Applies).
%   call(Applies, +KB)                      % is it a program of this kind?
%   call(Export, +KB, +Options, -Result)    % exported(FileName, Text, Notes, Links)
%                                           % or refused(Problems)
%       Options: text(Doc), base(Dir); Links: [link(Title, Url)], a public
%       sandbox or playground the result opens in
le_import:export_check(Id, Module:Check).
%   call(Check, +KB, +Options, -Problems)   % [problem(Where, Message)], Where
%                                           % at(Start, End) | line(N) | none
```

`KB` is the loaded knowledge base, so an exporter reads the program through
`le_writer:kb_to_ir/2` (or the LPS translation), never its text. The
operations are `exportFormats` (the exporters that apply to a program) and
`exportForeign` (the text, notes and links). The editor lists only the
exporters that apply, and shows the result to copy or save, with its notes
and a button for each link. Tests: `testing/test_le_import.pl` (a made-up
exporter with a check), `editor/tests/import-foreign.spec.ts` (both ways,
and a refusal).

**Exporting: the check before the text.** What an exporter cannot express
is never dropped silently, and there are two kinds of it:

- A *problem* loses meaning: a rule, fact, condition or declaration that the
  target has no faithful form for. The program is **refused**: nothing is
  written, and the reply (`le_import:export_refusal/4`) is `{error,
  exporter, problems}`, each problem `{line, message, text}` (the line, and
  the program's own words there). The editor shows the list, each line a
  link to it; the LPS2 IDE does the same in its dialog.
- A *note* loses no meaning (comments, queries and expected answers, layout,
  a key named after its role) and travels with the written text.

`le_import:export_kb/4` runs the exporter's check before `Export`, and
passes `checked(true)` so that the exporter need not check again; an
`Export` that meets a problem only while translating answers
`refused(Problems)`. `Applies` and the check are separate on purpose:
`Applies` decides what the menu offers (a program of this kind), the check
whether this program can be written. An offered exporter may therefore
refuse, and its list says what to change. LE's integrity constraints (`it
must not be true that …`) are in the Migration IR (`constraint(Body,
Options)`); an exporter to a target without constraints asks
`le_import:kb_constraint_problems/3` for them, to refuse the program.

Every other conversion of an LE or LPS program into another language
refuses in the same way, with the same reply:

| Conversion | Where | The check |
|---|---|---|
| LE → Miniscript, LegalRuleML, Daml, and the other exporters of `migration/` | `migration/<system>/` | the `export_check/2` rows of `migration/le_importers.pl`, such as `check_miniscript/3`, `check_lrml/3`, `check_daml/3` |
| LE → s(CASP) (See s(CASP), the s(CASP) engine) | `le_scasp.pl` | `le_scasp_check/3`: an emitter issue that loses meaning (`docs/user/reference/scasp.md` §8) |
| LE for LPS → LPS (`getLps`, LPS2's `le_compile`, Deploy as Solidity, the LPS exporters) | `le_lps.pl` | any error issue, including `not_lps` (LPS2's `docs/user/reference/le-for-lps.md` §8): no LPS text |
| LPS → Solidity | LPS2's `src/syntax/lps_solidity.pl` (its Deploy as Solidity) | `lps_to_solidity/3`'s refusal (reactive rules, Prolog, enumeration, …) |
| LPS → LE (a document) | `le_lps_write.pl` | `le_lps_check/3`; with `residue(true)` (a translator into LE) it writes a comment instead |
| An LPS program in the older `.lps` syntax → LE | `le_lps_write.pl`, `le_lps_from_internal/4` | the templates are made from the relations' own names and tied back with `; known as`; everything the LE form cannot say comes back as an issue. LPS2's `src/syntax/lps_to_le.pl` reads the `.lps` file and calls it |

**What the RuleSpec, OpenFisca and Catala exporters read of the writer's
own forms** (`migration/rulespec/rulespec_export.pl`, which all three share).
A decision table is the family of rules it stands for (`table_rules/2`); a
lookup in a table of first match whose rows have conditions (the writer's
`ladder_tables(true)`) becomes, in the rule that looks it up, the `otherwise`
chain of the rows, each alternative with the rule's other conditions
(`distribute_tables/2`); a rule the writer made of a group it could not write
in core LE (`condition 1 of … holds for …`, `hoist_blocks/4`) is unfolded
where it is used (`unfold_groups/3`, the words from `writer_words.csv` in the
program's language); a value whose every rule only reads its given value is
an input (`given_only/2`).

Some conversions are not covered, for these reasons. LE → Prolog is LE's own
compilation, not a translation. The Mermaid export is a diagram of the
program, not a program. Deploy as WASM bundles the same LPS program with its
engine. The legal view (`le_lps_legal.pl`) is an explanatory reading of a
run, not a program meant to be equivalent. PDDL, Inform 7 and DRL are read
into LPS, never written.

### 3.6 A third way: answering in the other system's result format (`evaluator/5`)

A translator can also let LE act as the other system's evaluator: the other
system's program and the values of a case go in, and that system's own
result file comes out. It registers with one clause:

```prolog
le_import:evaluator(Id, Title, Extensions, File, Module:Evaluate).
%   call(Evaluate, +InputFile, +Case, +Options, -Reply)
%       Case and Options are dicts (the options are the format's own);
%       Reply is {result: <dict>, fileName, notes}
```

The operations `evaluateFormats` and `evaluateForeign` of `le_api.pl`
(fields `evaluator`, `name`, `text` or `base64`, `data`, `options`) store
the program like an upload and call it; an error comes back as `{error}`.
The only evaluator so far is RUML's (`migration/ruml/`,
`docs/user/integrations/ruml.md`): a rulemap and a case go in, and a
`.ruml-result` comes out, decided by the rulemap's twin. Tests:
`testing/test_le_import.pl` (a made-up evaluator).

## 4. The Migration IR

A translator's output is a Prolog term, not text:

```prolog
program(Header, Items)
```

### Header

| Term | Meaning |
|---|---|
| `kb(Name)` | The knowledge base's name |
| `target(prolog)` / `target(lps)` | The target language (default `prolog`) |
| `language(Lang)` | The program's language: `en`, `pt`, `es`, `fr`, `it` or `de` (default `en`) |
| `comment(Text)` | A comment block at the top (attribution, source, licence) |
| `includes([Resource, ...])` | `the knowledge base N includes these resources:` |
| `extends([Base, ...])` | `the knowledge base N extends Base, ....` (target `lps`; `docs/user/reference/lps-target.md` §1.1) |
| `services([service(Name, Address, Kind), ...])` | `... includes these services:` |
| `facts_background([Program, ...])` | `the facts background includes these resources:` (language.md §14.5) |
| `provenance_required` | `scenario facts require provenance.` |
| `extensions(true\|false\|auto)` | Whether the program may use the constructs of `le_extensions.pl` (`all of`/`either` blocks, numbered outlines). The default is `false`: the writer writes core LE, which a server without `le_extensions.pl` can read. `auto` allows them when the module is loaded |
| `setting(max_time, N)` etc. | LPS settings |
| `scenarios([File, ...])` | `the knowledge base N includes these scenarios:` (language.md §14.3) |
| `functions(auto)` | Every template of the form `... is *a value*` (`le_writer:function_shaped/1`) is declared a function, for a translator that does not say which of its templates are. `write_migration/5` writes the long form instead when the short one passes fewer source tests (since 9 December 2026) |
| `library_functions(false)` | Keep a template marked `included` a plain template even when a library of `lib/` declares its words as a function. By default it becomes that function, so its value is written the short way (since 9 December 2026) |
| `min_max(conditions)` | Write a `min`/`max` of the IR as the condition `the minimum of A and B is C`, as before December 2026. By default it stays arithmetic, `min(A, B)` and `max(A, B)` (language.md §7, since 20 December 2026), which LE for LPS can also translate |
| `argument_names(false)` | Leave the names of the places in the program's sentences as the translator wrote them, for a translator whose sentences are written by hand. By default `write_migration/4` applies the rule of `le_argument_names.pl` ([§5](#the-names-of-the-places-le_argument_namespl), since 31 December 2026) |
| `sugar(false)` | Keep the long forms. By default, an English program's text goes through `le_sugar.pl` after it is written: a condition that introduces a thing followed by that thing's membership in a written list is written as a list of values (language.md §18.1), and the conditions that all the rules of a `section … is:` start with become the section's conditions (§18.2) |

### Items

| Item | Written as |
|---|---|
| `template(F, Text, Additions)` | A line of `the templates are:`. `F` is the translator's name for the predicate (its literals use it, with as many arguments as `Text` has places); LE derives its own functor from the words, and the two need not agree. `Text` is the declaration, `"*a person* is born in *a place* on *a date*"`. Additions: `undefined`, `assumable`, `judged`, `prepositional`, `opposite(Text)`, `synonym(Text)`, `via_service(S)`, `known_as(F)`, `default(V)` (a fluent's `; V by default`), `included` (declared by an included resource or a base: known for writing, not written) |
| `constant(F, Name, Value)` / `constant(F, Name, Value, [provenance(P)])` | A line of `the constants are:` (`Name is Value.`, `docs/user/reference/language.md` §2.3). `F` is the functor of its template `the value of Name is *a type*` (`the_value_of_<name words>_is`); where a body reads the value, the writer writes the name. With a citation, the line ends with its trailers; when every constant cites the same, the header cites it once (`the constants are, as stated in …:`) |
| `function(F, Text)` / `function(F, Text, Additions)` | A line of `the functions are:` (language.md §2.4): a template of the form `... is *a value*` whose value may be written without that last place. Use it for a relation the source says is functional (a rate, a lookup, a computed field), and the writer writes the compact form (`and the price of the cup > 10` rather than one condition that binds the value and another that uses it) wherever the value is used and its inputs are already known |
| `fluent/event/action(F, Text, Additions)` | The LPS declaration sections |
| `rule(Head, Body, Options)` | A rule. Options: `label(L)` (`rule L:`), `provenance(P)` (with a label: `rule L with provenance ...:`), `numbered(true)` (a numbered outline, `docs/user/reference/extensions.md` §15.5, written only with `extensions(true)` in the header, and as a plain body otherwise), `comment(Text)` |
| `fact(Head, Options)` | A fact. Options: `provenance(P)`, `ontology` (in `the ontology is:`), `blank(false)`. Consecutive facts of one template are written with no blank line between them |
| `constraint(Body, Options)` | An integrity constraint, `it must not be true that` and the conditions (language.md §3.3). Options: `comment(Text)` |
| `table(Name, Options, Columns, Rows)` | A decision table (language.md §17.3). Options: `policy(first\|unique\|all)`, `loaded_from(File)`, `provenance(P)`. Cells: a constant, `any`, `or_list([...])`, `cond(E)` with `E` built from `Op-Value` (`(>=)-1`) and `and/2`, `or/2`, `quote(Text)` (a citation column), `raw(Text)` |
| `section(Name)` | `section Name is:` |
| `residue(Id, Options)` | A residue block. Options: `title(T)`, `locator(L)`, `source(Language, Code)`, `note(Text)`, `placeholder(LE)`, `conclusion(Sentence)` (the LE sentence the block must conclude, constants included, written as `%   concludes: ...`), `provenance(Trailers)` (what follows `with provenance` in a rule label, written as `%   provenance: ...`, and given to each rule a translation of the block writes), `concludes([F, ...])` (the IR functors the block must conclude; the expectations that depend on them are pending, §2.5) |
| `document(Name, Options)` | `Name is published at "..."` / `the text of Name is at "..."`. Options: `url(U)`, `text(Path)` |
| `scenario(Name, Lines, Options)` | A scenario. Lines: `fact(L)`, `fact(L, Provenance)`, `unknown(L)`, `rule(H, B)`, `expects(Query, Answers)`, `expects(Query, Answers, Unknowns)`, `expects_changes(Query, Sets)`, `pending(Why, Line)` (a line written as a comment, with its reason), `comment(T)`. Answers are strings, or ground IR literals written through their templates. Options: `as_stated_in(Doc)`, `at(Locator)`, the scenario's default provenance |
| `query(Name, Body)` / `query(Name, flip(Goal))` | A query; its variables are written `which <type>` |
| `view(Name, Sentences)` | A view (language.md §17.10), its sentences as given |
| `comment(Text)`, `blank`, `raw(Text)` | Material copied into the knowledge base as it is |
| `lps(Term)` / `lps(Term, Options)` | An LPS internal-syntax term (target `lps`), written by `le_lps_write.pl`. Options: `label(L)`, `provenance(P)`, `comment(Text)`: `rule L with provenance …:` before a law, a reactive rule or a constraint (since 9 December 2026). Adjacent causal laws of one event under the same conditions (`initiated`, `terminated`, `updated`) are one sentence, `then A and B` |

**Provenance** is a list of `according_to(Source)`, `as_stated_in(Document)`,
`at(Locator)`, `confer(Quote)`, `because(Reason)`. A document whose name
would not read back as a constant (`policy.json`) is written in quotes; a
locator with punctuation of its own (`Article 12(2), point (b)`) is written in
quotes too, and read back the same. A citation keeps both `at` and `confer`
(since 9 December 2026: until then the passage replaced the locator).

**Bodies** combine `and/2`, `or/2`, `not/1` (or Prolog's `,`, `;`, `\+`,
`->`), `otherwise([Alt1, Alt2, ...])`, `forall(Condition, Goal)`,
`agg(Op, Element, Goal, Result)` (`Op` one of `sum count average min max`),
`according_to(Goal, Scope)`, `prolog(Goal)`, comparisons (`<`, `=<`, `>`,
`>=`, or LE's `le_gt/2` ...), `X is Expr` / `le_assign(X, Expr)`
(arithmetic with `+ - * / // mod` and
`round/floor/ceiling/truncate/integer/abs/sign/sqrt`), `X = Y`, `X \= Y`,
`member(X, List)`, `min(X, Y, Z)`, `max(X, Y, Z)`, and literals of the IR's
templates. `max(A, B)` and `min(A, B)` inside a formula or a comparison
(`Z is max(X, Y) + 1`) are written as the condition `the maximum of X and Y
is M` before it, since LE has no min and max functions. Any other function
LE has no form for (`**`, `^`) makes the rule an error issue
(`rule_not_written`) and a `%` comment that names it: the writer never drops
a rule or constraint without both. LE's own internal forms (`le_at/3`, the
aggregate terms, `le_type_check/2`) are accepted too, which is how a loaded
knowledge base becomes IR.

Build conjunctions left-associated, `and(and(A, B), C)`, which is how LE
reads lines that follow one another; `le_writer:prolog_to_ir/3` does this
for Prolog sources.

## 5. The writer (`le_writer.pl`)

```prolog
le_write(+IR, -Text).
le_write(+IR, -Text, -Issues).        % issue(Severity, Code, Message)
kb_to_ir(+KBModule, -IR).             % a loaded knowledge base, back to IR
kb_to_ir(+KBModule, +Options, -IR).   % text(Doc): also each rule's source(Line, Start, End)
                                      % and the comment lines above it, comment(Text)
le_write_kb(+KBModule, -Text).
prolog_file_to_ir(+File, +Options, -IR).   % plain Prolog or s(CASP)
prolog_to_ir(+Terms, +Options, -IR).
render_ground_literal(+Dicts, +Literal, -Text).   % an expected answer
template_text_dict(+Text, -Dict).
```

The writer writes the current language: decision tables, `otherwise`
cascades, provenance trailers, rule labels, numbered outlines, the ontology
section, and the comments of an item it is given (`comment(Text)`). A
knowledge base keeps no comments: `kb_to_ir/3` with the program's text
(`text(Doc)`) gives each rule and fact the `%` lines directly above it. What it cannot write it reports in
`Issues`: a literal with no template, a nested group that needs the
constructs of `le_extensions.pl` when they are not allowed, a constant it had
to quote.

**Nesting.** A body is written as a tree of lines, the way LE reads it back:
lines at the same level are combined from left to right with their
connectives, and a line's nested lines are combined with that line's
literal, so `and(a, or(b, c))` is `a` / `and b` / `    or c`. A group with no
line of its own to open with is written under one of its plain conditions.
An `otherwise` cascade nested under a connective is written under the first
condition of its first alternative (a line that opens with `otherwise`
starts a new alternative of the block it is in, so the guard is the whole
alternative; language.md §17.2), but only where nothing except more
alternatives follows it: as sibling lines, `A otherwise B` and then `and C`
read as `A otherwise (B and C)`. A cascade with conditions after it is one
condition that needs lines of its own (`left_spine_/4`; until 11 December
2026 the writer flattened it, and C was skipped whenever A held). A group
whose first condition is a negation block, a universal, an aggregate or
such a cascade is written under the first plain condition that can be
moved in front of it: one whose variables shared with the conditions it
jumps over are bound by then (`core_single/4`). Where there is no such
condition, the group becomes a rule of its own (`condition 1 of … holds
for …`, `hoist_blocks/4`); with `extensions(true)` it is an `all of` /
`either` block of `le_extensions.pl`, and the writer reports it
(`needs_extensions`).

**Variables** are named after the type of the template place each one first
fills (`a person`, `a second person`, `the person`). A variable that takes
part in arithmetic, a comparison or an aggregate also gets a letter (`an
amount A`, then `A`). In a query the first mention is `which person`. A
variable is never given the name of a definite constant of its clause (if
`the policy` is a constant, the policy variable is `a second policy`).
Articles, ordinals and `which` come from `i18n/writer_words.csv`, so the
writer writes Portuguese, Spanish, French, Italian and German programs in
their own words.

**Constants** are written as LE reads them back: numbers (with the
language's decimal separator), ISO dates, strings in double quotes, lists,
and atoms without quotes unless LE would read the bare atom as something
else (an indefinite phrase, a number, a connective, a variable's name in a
rule), in which case they are quoted.

**The round trip** is the writer's claim, tested on the whole example
corpus:

```
./myswipl.sh -q -g "consult('testing/le_writer_roundtrip.pl')" -g "le_writer_roundtrip:main" -t halt
```

LE → knowledge base → IR → LE → knowledge base must give the same clauses,
scenario facts, expected answers, queries and table rows, up to the names of
variables. The script prints how many programs pass; a full run takes more
than 25 minutes. The programs left out, with their reasons, are
listed in `excluded/2` of that file. `testing/test_le_writer.pl` runs a
sample of the round trip, the IR forms one by one, and the Prolog path.

### The names of the places (`le_argument_names.pl`)

A translator names the places of its sentences after the fields of its
source, and the sentence often has the same word already: `there is a
customer called *a name* with tier *a tier*`. A rule then says `with tier a
tier`, which reads badly. `write_migration/4` therefore applies one rule to
the IR of every twin before it writes it: *a place is never named with a word
that the sentence already has*. In a sentence that breaks the rule, the first
of these that applies is done:

1. A label that only repeats the name is dropped: `archives the token *a
   token*` becomes `archives *a token*`. The label stays when the program has
   another sentence that would then have the same words, or a view or a quoted
   text that uses it.
2. The place becomes `*a number*` or `*a date*` when every value the program
   puts there is one, `*an amount*` when its name is a word for money, and
   `*a value*` otherwise.
3. The sentence stays as it is when the name is the type of the thing that
   it, or another sentence of the program, is about (`the employer of *a
   person* is *an employer*`, in a program that also has `the address of *an
   employer*`), when it follows a preposition (`is related to *a household
   member*`), and when two or more of its places would be `*a value*`: the
   reader would have to count them.

The names of types of value (`*a number*`, `*a date*`, `*an amount*`), the
sentences that say what something is (`*a person* is a person`) and the
templates of included libraries are never changed.

The rule cannot find a good name, only avoid a bad one. Each sentence that
got `*a value*`, or that still repeats a word, is therefore listed in the
twin's ledger under "Wording to review", and in `ledger.json` as
`wording_to_review`. The way to put one right is a wording of the
translator's own: a `.wording` file beside a Drools source, the reviewed
table of `migration/solidity/sol_names.pl`. When the twin passes fewer source
tests with the labels dropped, `write_migration/5` keeps them. A translator
that writes with `le_writer:le_write/2` directly, such as Rune's, does not go
through the rule. One that writes the lines of a scenario as text, or further
programs that extend the first, must call `argument_names/3` itself before it
writes them, and set `argument_names(false)`: otherwise the new sentences and
the old lines do not match, and LPS ignores the lines (see
`daml_twin:project_migrations/3`). Tests: `testing/test_argument_names.pl`.

### Reading s(CASP)

The s(CASP) reader is LE's s(CASP) target read backwards
(`docs/user/reference/scasp.md` §4, §13):

| s(CASP) | LE |
|---|---|
| `-p(X)` (classical negation) | p's opposite form (`; opposite:`), worded from `#pred -p(X) :: …` or made from p's wording |
| `#abducible`, or the target's `le_unknown/1` records | `; unknown` |
| a denial, `:- B.` or `false :- B.` | an integrity constraint, `it must not be true that B` (language.md §3.3): as in s(CASP), a case whose facts meet it answers nothing, and no answer may assume what would meet it |
| `#>`, `#>=`, `#<`, `#=<`, `#<>` | comparisons |
| `#=` | an assignment |
| `?- Q.` | a query `query_<n>` |
| the target's `le_forall_K` helpers | universals |
| several `#pred` wordings of one predicate | synonyms |
| `is_a/2` | LE's own form |
| a clause that takes a list apart (`[H\|T]`) | a residue block |

A template whose words would read as one of LE's own forms (`X is Y`, `X is
in Y`) gets one word changed. The option `language(L)` writes in the
program's language. The target is `scasp` when the source has abducibles,
classical negation or denials. `testing/scasp_roundtrip.pl` writes LE
programs as s(CASP), reads them back, and writes them again; on 15 September
2026, 87 of the 93 core example programs that the target can write came back
as the same s(CASP) program (`migration/scasp/README.md`). It needs the
s(CASP) pack, and skips everything without it. `testing/test_scasp_reader.pl`
tests the reader.

### Reading plain Prolog

`prolog_file_to_ir/3` reads a Prolog file (or an s(CASP) file, whose
`#pred p(X) :: '@(X) is ...'` annotations give the wording) and words the
rest simply. Each place is named after the first variable found in it in the
clauses; a one-letter variable, or none, says nothing, so the place becomes
`*a thing*`, `*a second thing*`. `parent(X, Y)` becomes `*a thing* is the
parent of *a second thing*`, and `parent(Parent, Child)` becomes `*a
parent* is the parent of *a child*`. A two-place predicate with a number in
its second place in some fact (`age(bob, 55)`) is worded as a value, `the
age of *a thing* is *a second thing*`; the place is not typed `number`. Goals
of Prolog's built-in predicates become `prolog` goals. The test
`prolog_to_le` in `testing/test_le_writer.pl` runs the source in Prolog,
turns its answers into expected answers, and checks that the LE program
reproduces them.

## 6. The ledger, the source tests and fidelity (`le_migration.pl`)

```prolog
migration(Meta, IR, Ledger, Tests)
Meta   = [program(Name), source(System), artifacts([...]), translator(Name),
          date(D), licence(L)]                  % all optional, §2.3
Ledger = [entry(Element, Kind, Verdict, Mapping, InProgram, Note), ...]   % §2.4
          Verdict: encoded | approximated | residue
                   (a conversion from text adds skipped | not_addressed)
Tests  = [test(Id, Document, Locator, Facts, Expectations), ...]
          Facts: literals, fact(L, Provenance), unknown(L), rule(H, B) (a
          rule of the scenario), comment(Text)
          Expectations: expects(Query, Answers), expects(Query, Answers,
          Unknowns), pending(Why, Expectation)
```

| Predicate | What it does |
|---|---|
| `write_migration(+Migration, +Dir, +Base, -Report)` | Writes `Dir/Base.le`, runs its tests, writes `Base.ledger.md` and `Base.ledger.json` (§2.6) |
| `migration_text(+Migration, -Text, -Issues)` | The LE text alone: the IR with the tests added as scenarios, and the disclaimer |
| `source_tests_scenarios(+Tests, -Items)` | One IR `scenario/3` item for each test |
| `ledger_markdown(+Migration, +Fidelity, -Markdown)`, `ledger_dict(+Migration, +Fidelity, -Dict)` | The ledger as Markdown, and as a dict ready for JSON |
| `ledger_counts(+Ledger, -Counts)` | `counts(Encoded, Approximated, Residue)` |
| `migration_fidelity(+LEFile, +Tests, -Fidelity)` | Runs the written program's tests (`runTestsFor/2`, in a thread with its own stacks) and reports each source test as reproduced or not |
| `write_migration(+Migration, +Dir, +Base, +Options, -Report)` | The same. With `cases_file(true)`, the scenarios and queries go to `Base_cases.le`, which includes `Base`; `Base.le` includes the scenarios of that file (language.md §14.3). Not the default. With `cases_files(MaxBytes)`, a program longer than MaxBytes characters is written so with its scenarios in as many files as make each about MaxBytes (`Base_cases_1.le`, …, the queries in the first); a shorter one stays one file. The OpenFisca builder uses 3,000,000: the RSA twin's 15 MB in one file overflowed the parser. The test run's load limit grows with the size of the program and its files of the cases (100 seconds a megabyte) |
| `copy_library(+Name, +Dir)` | Copies `lib/<Name>.le`, and `lib/<Name>.pl` if there is one, beside a twin. `migration/library_copies.pl` (`check`, `refresh`) finds and refreshes the copies of the published twins that differ from `lib/`, and `testing/test_library_copies.pl` fails when one does |

### 6.1 Source tests as scenarios

Each source test becomes a scenario whose header cites it (`scenario t3 is,
as stated in "tests.xlsx" at case 3:`), so every fact of it carries that
provenance into explanations. The scenario's name is the test's id, with
every character that is not a letter or digit replaced by `_`, and a `t` in
front if it starts with a digit.

### 6.2 Pending expectations

An expectation whose query depends on a residue block that has not been
translated cannot hold yet. When the residue item declares `concludes([F,
...])`, `le_migration.pl` follows the IR's rules from each query, and every
expectation that reaches one of those functors becomes `pending(Why,
Expectation)`: written as a comment in its scenario (`% pending — waits for
residue r1:`, the word in the program's language), counted in the ledger
(`pending_expectations`, and each one with its scenario, query and reason in
`pending` of the ledger's JSON), shown in the summary that File ▸ Open puts at
the top of the program, and checked again once the block is
translated and the twin rebuilt. A rule that gives a case's own value first
(`otherwise` with the given value as its first alternative) stops that
search, for the cases that give the value. A translator may also mark an
expectation pending itself, `pending('approximated: ...', expects(...))`,
for a documented difference from the source, instead of leaving a test that
the twin fails by design.

### 6.3 A ledger of a conversion from text

The Contract Assistant (in the private lpsPlus repository,
`contract_assistant/ca_ledger.pl`) writes its ledger with the same
predicates. Its source elements are the clauses of a document, so it uses
two more verdicts: `skipped` (an element that is not a rule, such as a
procedural clause or a heading; the note says why) and `not_addressed` (a
normative clause that nothing in the program encodes). Both are counted, in
the Markdown's summary and in the JSON's `counts`, only when a ledger has
them. Its JSON entries may also carry `passage`: the original's own words
where the element starts, which View Original Text (`le_original_text.pl`)
looks for before the identifiers of the element. An entry's `in_program` may
name several rules, separated by commas.

How the Contract Assistant translates residue blocks is described in lpsPlus,
`contract_assistant/docs/residue.md`.

## 7. Dated versions: the calculation date

A source that versions its rules by date (RuleSpec's `versions` with
`effective_from`/`effective_to`, OpenFisca's `formula_YYYY_MM_DD`) is written
with no construct of its own. The twin declares the template `the
calculation date is *a date*` as a scenario element, each scenario states
the date (the first day of the source test's period), and each version is a
rule of its own whose conditions start with the date's range. This is from a
RuleSpec twin of the Supplemental Security Income rules:

<!-- from: examples/migration/rulespec/ssi/us_statutes_42_1382_a_3.le lines 30-39 -->
```le
        confer "shall be $2,250 prior to January 1, 1985":
the resource limit amount for paragraph 1 B i and paragraph 2 B is 2250 if
    1974-01-01 <= the calculation date
    and the calculation date < 1985-01-01.

rule resource_limit_amount_for_paragraph_1_B_i_and_paragraph_2_B with provenance "42 USC 1382(a)(3)" at "(A)",
        confer "shall be $2,250 prior to January 1, 1985":
the resource limit amount for paragraph 1 B i and paragraph 2 B is 2400 if
    1985-01-01 <= the calculation date
    and the calculation date < 1986-01-01.
```

The template is declared in the same twin as `the calculation date is *a
date*; scenario element.`, and a scenario says, for example, `the
calculation date is 1985-01-01.` A version open at its end is guarded by its
start only. A rule with a single version, open at its end, that started long
before any case (in the RuleSpec translator, before 2000) has no guard at
all. The exporter back to RuleSpec reads the guards as the versions
(`migration/rulespec/rulespec_export.pl`).

**Numbers in answers.** A twin computes in floating point what its source
computed in exact decimals. An answer shows a float whose shortest form
needs more than 15 significant digits with 15 of them (`115.95`, not
`115.94999999999999`; `le_kbs:number_locale_atom/2`), and a test compares
the numbers of an answer as numbers (`30` is `30.0`;
`le_kbs:normalize_string/2`). When a rule itself must round, `lib/rounding`
rounds exactly.

## 8. Adapters: the mapping file a translator writes

An adapter answers the callers of a source system (its addresses, its
request and reply formats) from the twin. The common part is `le_adapter.pl`
(user documentation: `docs/user/integrations/adapters.md`). A **dialect** is
a module with the routes of one system (`migration/oia/oia_adapter.pl`,
`migration/dmn/dmn_adapter.pl`). A translator whose source has callers
writes, beside the twin, `<twin>.adapter_map.json` (the Oracle Intelligent
Advisor translator writes `<twin>.oia_map.json`, in the same format):

- `title`, `project`, `deployments` (the names a route may use), `entities`
  (Oracle Intelligent Advisor only), `current_date_template`;
- one attribute for each name the callers use: `name` (and `key`, `text`,
  `aliases`), `type`, `derived`, and its `kind`: `value` (`template` with
  one place), `boolean` (`display`, `opposite`), `structure`
  (`components`), `list` and `records` (`template`, `listed`,
  `components`), `evalue` and `ebool` (Oracle Intelligent Advisor's
  entities);
- anything else the dialect needs to write its replies, under a key of its
  own (the DMN translator's `dmn`: namespace, decision ids, hit policies,
  rule ids).

A dialect registers its maps with one clause,
`le_adapter:adapter_dialect(Dialect, Suffix, Roots)`, and answers with
`adapter_deployment/4` and `adapter_decide/6`. Who may call is the
installation's `le_adapter:access_hook/3` (`migration/adapter_access.pl`: on
a server that has accounts, an API client of any account, with no licence;
on a server with no accounts, anybody). `ADAPTERS_OPEN=true` or
`NO_RESTRICTIONS=true` opens every adapter. `testing/test_adapter.pl` tests
the kit on the twins of `examples/migration/dmn/clients/`.

## 9. The disclaimer every twin carries

`migration_text/3` closes the opening comment of every program it writes
with a disclaimer: the program was written by a translator, is provided "as
is", without warranty of any kind, may be wrong, and is not professional
advice. The text is the `twin_disclaimer` row of `i18n/writer_words.csv`, in
the program's language, wrapped at 78 columns (`with_disclaimer/2`). A
translator therefore does nothing to carry it, and rebuilding a twin keeps
it.

## 10. History

The shared machinery was written in September 2026, before the first
translators, and the translators were written in the private lpsPlus
repository from September to November 2026. They moved into this repository
as open source in November 2026. Before the first translators, four defects
of the language were fixed, because translated programs would meet them
often:

- `either` / `any of` / `at least one of` in a plain body joined every `and`
  below it with `or`, so a nested `all of` became a disjunction. Each direct
  child is now one alternative with its own structure (`le_extensions.pl`).
- `it is not the case that ...` in a numbered item was read as a sentence
  with the verb *is*. It is now a negation, with the goal on the item's line
  or as sub-items (`le_extensions.pl`).
- An `; opposite:` form used as a condition was reported as an undefined
  predicate. It is now documented (language.md §2.1.1) and reported as
  `opposite_as_condition`.
- `verify/1` failed on every document in LE for LPS, because the LPS parsing
  hooks were not loaded. `le_kbs.pl` now loads them, and `verify/1` also
  prints the LPS emitter's own diagnostics.
