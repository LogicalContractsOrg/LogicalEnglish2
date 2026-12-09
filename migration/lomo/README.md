# LOMO ⇄ Logical English

*Copyright Miguel Calejo · Apache License 2.0 · published "as is": the tests pass on LOMO 1.1.0 (21 October 2026), and there is no promise to follow later versions of LOMO. The translators' overview is [`../README.md`](../README.md). The user guide is [`docs/user/integrations/lomo.md`](../../docs/user/integrations/lomo.md).*

## What it reads and writes

LOMO, the Legal Obligation Metadata Ontology of the European institutions
(`http://data.europa.eu/leg/lomo`, `https://code.europa.eu/drpm/lomo`), is a
vocabulary for *describing* the rules of a legal text: the kind of rule, its
provision (by ELI), its words, its modality, its actions, agents and roles,
its results and its times. It has no conditions, no values and no cases.

- **Import.** A LOMO description (Turtle) becomes a Logical English
  **register**: one fact per triple, in the sentences of `lib/lomo.le`, with
  the competency questions of LOMO's requirements document as queries, a
  ledger, and the Turtle file copied to `sources/`. The build of the
  published registers also fetches the text of each cited provision into
  `sources/eli/`.
- **Export.** A register, or any program whose labelled rules cite their
  provisions, becomes a Turtle description, checked against LOMO's SHACL
  shapes before it is given.
- **Through time.** A case of a register (a scenario) becomes a program in
  Logical English for LPS over LPS2's `examples/migration/lomo/lomo_calendar.le`.

## What it needs

Nothing outside SWI-Prolog to import or export: the reader uses
`library(semweb/turtle)` only, and the SHACL check is our own
(`lomo_shacl.pl`), so the translator also runs in the WebAssembly build
(`wasm/pack.pl`), where `semweb/rdf_db` and `library(process)` are missing
and are not loaded at load time. The checks need Python with rdflib and
pySHACL (`oracle/setup.sh` installs them in `oracle/.venv`); fetching the
texts of provisions needs `curl`; the LPS gate needs LPS2 beside this
checkout.

## The files

| File | What it does |
|---|---|
| `lomo_words.pl` | the one table of LOMO's words: classes, properties, the controlled vocabularies, and the templates of `lib/lomo.le` that hold them |
| `lomo_reader.pl` | a Turtle file → triples, each value classified; a name for every subject (the shortest unique ending of its IRI, in words) |
| `lomo_twin.pl` | triples → the register (Migration IR for `le_migration.pl`): facts, the questions as queries, the ledger. Option `bearer(addresser)` (default) or `bearer(addressee)`: the role whose agent bears a duty, written as the fact `the bearer role is ….` |
| `lomo_shacl.pl` | LOMO's SHACL shapes (`shapes/lomo-shapes.ttl`) checked here: an interpreter of the SHACL constraints the shapes use |
| `lomo_gate.pl` | the gates: LOMO's seven SPARQL queries on the RDF (rdflib) and on the register; our SHACL check against pySHACL; the scenario of each register |
| `corpus.pl`, `corpus/lomo-1.1.0/` | the data, ontology, vocabularies, shapes and queries of the LOMO repository, unmodified (CC BY 4.0, `corpus/NOTICE.txt`) |
| `corpus/spec-examples/` | the 65 Turtle examples of the specification page, with the prefixes they use |
| `corpus/broken/` | three descriptions broken on purpose, for the test of the SHACL check |
| `corpus/cases/` | four descriptions of our own (Apache-2.0): the probe (GDPR Article 33, Directive 2013/34/EU Articles 30 and 36), GDPR Article 6(1), an annual report, time links that their dates contradict |
| `oracle/` | the judges: `sparql_judge.py` (rdflib; also the Python calendar), `shacl_judge.py` (pySHACL), `iso_judge.py` (rdflib's graph isomorphism); `setup.sh` installs them in `oracle/.venv`; `cache/` keeps their answers until a data file is newer |
| `spec_cases.pl` | the scenarios written for the specification's examples and for `corpus/cases/`, with answers worked out before the run |
| `agent_written/<set>/` | programs beside the registers of `<set>`, written by a coding assistant from the texts of the provisions: the conditions of GDPR Articles 6(1) and 33(1) and of Directive 2013/34/EU Articles 3, 30, 36(1)(d), 36(7) and 40 |
| `lomo_eli.pl` | the text of a provision from its ELI: the act from Cellar (by CELEX number), the article, paragraph or point cut out by the ids of its XHTML |
| `lomo_lps.pl` | a case of a register through time: `lps_case(+Register, +Scenario, +Last, +OutFile, -Expected)` writes the LE-for-LPS program; `lps_gate/1` runs each case in LPS2 and compares its final state with the timeless reading of the last day |
| `lomo_export.pl` | Logical English → LOMO (a register written back; other programs' cited rules described), checked by `lomo_shacl.pl` |
| `lomo_roundtrip.pl` | the gates of the way back: every register back to Turtle, compared by rdflib's isomorphism (`main`); LE2's examples that cite provisions exported or refused with reasons (`examples`) |
| `lomo_import.pl` | File ▸ Open of a `.ttl` (registered in `../le_importers.pl`, with the exporter) |
| `build.pl` | the registers into `examples/migration/lomo/{examples,other,lfds,spec,cases}/`, or of given files into `files/` |
| `CONDITIONS_GUIDE.md` | for coding assistants: how to write the conditions of a description from the legislation it cites, as a full Logical English program |
| `test_lomo.pl` | plunit: the words, the names, every register's scenario, the gates of the import, SHACL, LPS and the way back |

## How to run

From the LE2 checkout (one at a time: each loads every register):

    migration/lomo/oracle/setup.sh                     # rdflib and pySHACL, once
    ./myswipl.sh -q migration/lomo/build.pl            # every register
    ./myswipl.sh -q migration/lomo/build.pl -- my.ttl  # one description, into examples/migration/lomo/files/
    ./myswipl.sh -q -g "use_module(migration/lomo/lomo_gate), gate_main" -t halt
    ./myswipl.sh -q -g "use_module(migration/lomo/lomo_gate), shacl_gate_main" -t halt
    ./myswipl.sh -q -g "use_module(migration/lomo/lomo_roundtrip), lomo_roundtrip:main" -t halt
    ./myswipl.sh -q -g "use_module(migration/lomo/lomo_roundtrip), lomo_roundtrip:examples" -t halt
    ./myswipl.sh -q -g "use_module(migration/lomo/lomo_lps), lps_gate_main" -t halt
    ./myswipl.sh -q -g run_tests -t halt migration/lomo/test_lomo.pl

`gate_main` takes about 20 minutes; `shacl_gate_main` under a minute with
the judges' cache; `lomo_roundtrip:main` about 10 minutes, or much longer
when each register's scenarios are run as it loads (start SWI-Prolog with
`create_prolog_flag(le_verify_tests_seconds, 0, [type(integer)])` to skip
them). Without `oracle/.venv`, `build.pl` and File ▸ Open still write the
registers, but without the scenario `description` (`gate_tests/2` catches
the missing judge).

One description against LOMO's seven queries (a register made by
`build.pl` or File ▸ Open):

    ./myswipl.sh -q -g "use_module(migration/lomo/lomo_gate), gate_file('my.ttl', 'my.le', file(_, Qs)), forall(member(query(Q, NJ, NO, M, E), Qs), (length(M, LM), length(E, LE), format('~w: rdflib ~w rows, register ~w; ~w missing, ~w extra~n', [Q, NJ, NO, LM, LE])))" -t halt

## The mapping

The table of classes and properties, the questions, who is bound, time and
the readings that differ from the ontology are in the user guide,
[How LOMO maps to Logical English](../../docs/user/integrations/lomo.md#how-lomo-maps-to-logical-english).
The details that only a developer needs:

- **One fact per triple.** `rdf:type` → `<thing> is a substantive rule`;
  a property of the table → its sentence (`… has the modality obligation`,
  `… is established in "<ELI>"`); any other property → the general form
  `… has for "eli-lo:unit" the value "EUR"` (or `the resource …`), so nothing
  is dropped. A subject with an IRI has `… is identified by "<IRI>"`.
- **Names.** The shortest ending of the IRI that no other subject of the
  file has, in words (`…#Norm_PublicationObligation` → `norm publication
  obligation`; `…/analysis/description/1` → `description 1`); an ELI is
  named whole (`eli dir 2013 34 oj`); a blank node after its subject and the
  property (`step publish full report time`), or after its temporal label
  when that has at most five words other than the templates' small words. A
  name never starts with a word LE reserves (`rule`, `the`, `a`, …), never
  holds a word that joins conditions (`and`, `either`, …), and is never one
  of the words of LOMO's vocabularies.
- **Words of the vocabularies** (deontic modality, temporal function, result
  category, digital dimensions, and the three roles of the Publications
  Office's authority table) are words: `obligation`, `deadline`,
  `addresser`, `data`. `lib/lomo.le` gives their labels.
- **Literals.** A text keeps its words exactly (a quotation mark is written
  `\"`); the language tag `en` is the default; a property whose texts have no
  tag, or whose values carry another datatype, says so once (`the values of
  "eli-lo:upper_value_limit" have the datatype "xsd:decimal"`).
- **Older words.** The data uses 23 properties and 4 classes that 1.1.0 no
  longer declares; they are read (in their own sentence when the table has
  one, else the general form) and the ledger names them.
- **Queries.** A question of `lomo_twin:question/4` becomes a query of the
  register only when the description uses the facts it needs.
- **Through time.** LE for LPS counts and does no calendar arithmetic, so
  `lomo_lps.pl` asks LE2 for every due date and writes the answers as facts:
  each date of the case becomes a number of days, each moment a number of
  minutes; time 1 is the first day (or minute) of the case. In LPS, the first
  occurrence of a repeating duty is open from the start of the run, not from
  the event that starts the rhythm.

## How it is checked

On 8 December 2026 (LOMO 1.1.0; rdflib's rows cached on 4 December 2026):

- LOMO's seven SPARQL queries give the same rows on the RDF and on the
  registers in **132 of 132 files, 1,978 rows** (`lomo-requirements` 803,
  `lomo-data-flows` 372, `lomo-data` 302, `lomo-assessment` 201,
  `lomo-assessment-table` 131, `lomo-dps` 90, `lomo-digital-solutions` 79):
  the 63 data files, the 65 specification examples and the 4 cases.
- Our SHACL check agrees with pySHACL in **135 of 135 files, result by
  result (166 results)**: the 63 data files and the 4 cases conform; 34 of the
  65 specification examples do not (abbreviated: no label, provision, action
  or agent role); the 3 broken files give 16 results.
- The way back: all **132 registers** written as Turtle give the same
  graph as their source by rdflib's isomorphism, blank nodes included
  (**30,126 triples**).
- The example suite of 7 December 2026: the 88 registers that have a
  scenario reproduce all 246 expected answers; the three conditions programs
  their 14.

The guide's example, on 8 December 2026: the translator, run again on
`corpus/cases/gdpr_article_6.ttl`, writes the published register except for
the line that points at the provision's text (only `build.pl` adds it); the
register passes its scenario, `gdpr_article_6_conditions.le` its six
expected answers, and the export of that program gives back the source's 20
triples (rdflib: the same graph). The program prints a
`negation_only_variable` warning on its `only if` rule: the derived rule
`the processing of a party is not lawful` names the party only under
negation, by the nature of `only if`, so it is asked of named parties.

On 26 November 2026: 93 of LE2's 99 programs that cite provisions exported
as conforming descriptions (10,894 triples), the other 6 refused (a rule
cites a document with no web address); the five LPS cases ended in LPS2 with
exactly the open, met and breached duties of the timeless reading.

## What is not translated

Nothing is dropped (the general form keeps any property), and the 132
ledgers have no residue. Four elements are approximated: three `frequency`
values of the settlement description and the `P24H` of the specification's
`TemporalSpecification` example, which are not ISO 8601 durations and are
kept as text. Not computed: a chain of derogations; RDFS or OWL entailment
beyond the hierarchy of the rule classes; the text of a Commission
proposal's provision (its ELI leads to no text); provision texts on File ▸
Open (only `build.pl` fetches them).

## Licences

The corpus (`corpus/lomo-1.1.0/`, `corpus/spec-examples/`) and the registers
made from it are CC BY 4.0, (c) European Union, with the notices of
`corpus/NOTICE.txt` and `examples/migration/lomo/NOTICE.txt`. The code, the
library `lib/lomo.le`, `corpus/cases/` and the agent-written programs are
Apache-2.0. The makers of LOMO did not write, review or endorse this
translator.

## Pitfalls

- pySHACL 0.40 never finished when given the ontology as `ont_graph`; the
  judge joins the ontology to the data graph instead (the same union).
- rdflib normalises the lexical form of a duration (`P1W` → `P7D`) unless
  `NORMALIZE_LITERALS` is off.
- A rule of `lib/lomo.pl` must not rely on a cut: LE's reasoner runs those
  clauses itself.
- A query of an included library is not a query of the program: the
  questions are written into each register.
- LE's reasoner runs the clauses of a library's `.pl` itself: no cut, no
  lambda (`yall`) and no other meta-call inside them.
- A template declared in a second `the templates are:` placed among the
  rules is not read, and a negation of its sentence is then always true.
- EUR-Lex answers automated clients with a challenge page; the Publications
  Office's Cellar serves the same act by CELEX number.
- The WebAssembly image of SWI-Prolog has `semweb/turtle` but neither
  `semweb/rdf_db` nor `library(process)`: the translator does not load them at
  load time.
- A full build beside another large job was stopped by the memory limit
  (oom_kill); run the build alone.
- A name made of a long label (a sentence) is full of the templates' own
  small words (*of*, *for*, *to*, *the*), and LE's reading of each fact about
  it then explodes: one register needed more than 6 GB to load. Names come
  from addresses, and from a blank node's temporal label only when it has at
  most five words without those words.

## History

The translator was built on 26 November 2026 in eight steps of a private plan; the results below are those of that day.

**Step 1** — 63 of 63 files read; 63 registers, 0 writer errors, each
passing its scenario (3 questions whose expected answers are rdflib's).
LOMO's seven search queries give the same tables on the RDF and on the
registers: **1,898 rows, 63 of 63 files, 7 of 7 queries**
(requirements 733, data flows 367, data 302, assessment 201, assessment
table 131, public services 87, digital solutions 77). With the specification's
65 examples and our 3 cases: 1,977 rows, 131 of 131 files. The comparison found
two defects of LE2's shared writer, both fixed for every translator: a
quotation mark inside a text came back as `”`, and a space before a comma
inside a text was removed.

**Step 2** — our check of LOMO's validity rules agrees with pySHACL on **131
of 131 files, result by result (166 results)**: the 63 data files (all
valid), the 65 examples of the specification (34 not valid: abbreviated
examples without a label, a provision, an action or an agent role) and the
three broken ones. The specification's example of `lomo:TemporalSpecification`
writes 24 hours as `P24H`, which is not an ISO 8601 length of time
(`PT24H`).

**Step 3 (time)** — `lib/temporal.le` reads ISO 8601 lengths of time
(`P12M`, `P4Y1D`, `PT72H`: hours count as whole days, rounded up, and
`*a duration* counts hours as whole days` says so), rhythms, and dates
without a year; `lib/lomo.le` gives the first and last date of a time
specification, the twelve relations between them, the links that their
dates contradict (`broken_links`), and the timeless calendar. The
specification's time examples run as scenarios with dates worked out by
hand (all pass). On the 11 data files whose deadlines have a value, the
calendar of 2027 agrees with a calendar written in Python with no Logical
English (`oracle/sparql_judge.py`, `calendar`), and each such register
carries it as its scenario `calendar`.

**Step 4 (who is bound)** — parties and their types, definitions that give
the meaning of an agent type, the condition slot of every rule (`the
conditions of R hold for P` holds until a program writes it, and the
explanation says `it is not the case that R has written conditions`),
derogation (a derogating rule sets a rule aside for the parties it
*reaches*: stratified, so no warning, and no chain of derogations), the
deontic sentences of `lib/deontic.le` (with a right and its correlative
duty, added there), and a party's calendar (`must perform … by`, `met`,
`is late with`). The specification's three derogation examples (10 of 10),
GDPR Article 6(1) with its six points and `only if` (6 of 6), and the probe
of the plan from a register the reader wrote (12 of 12) pass.

**Step 5 (LPS)** — `lomo_calendar.le` in LPS2: one-off duties, and
repeating duties (the next occurrence starts when the clock passes the due
time of the current one). Five cases (the probe to two last days, the probe
to the minute, Directive 2013/34/EU, an annual report three times) end in
LPS2 with exactly the open, met and breached duties that the timeless
reading gives for the last day. A date of the case is a number of days, a
moment a number of minutes.

**Hours** — a case that gives the moment of an event (`"2026-03-01T14:30"`)
gets deadlines exact to the minute (`lib/temporal.le`: `the period … after
the moment …`; `lib/lomo.le`: `must perform … by the moment …`, `met … in
time`, `is late with … at …`); with a date only, hours count in whole days,
rounded up, and the answer says so.

**Step 6 (provisions)** — agent-written (Opus 5.5), as asked (no Contract Assistant, no
profile of it): `lomo_eli.pl` gets the text of a provision from its ELI;
the registers of `examples/`, `other/` and `cases/` carry the texts of the
provisions they cite (`sources/eli/`) as documents, so quotations are checked
and File ▸ Show the Original shows them. The conditions programs of `agent_written/`
cite and quote each provision; their cases, with answers worked out from
the text first, pass (GDPR Article 33: 3 of 3; Directive 2013/34/EU: 5 of 5).
Reading the text found that the directive has **no Article 1a**: the
specification's example of `derogatesFrom` and the plan's probe cite one;
the exemption of micro-undertakings is Article 36(1)(d). The description of
the directive in the LOMO repository has the limits of 2013, which
Delegated Directive (EU) 2023/2775 changed.

**Step 7 (the way back)** — every register goes back to Turtle, and rdflib
finds the same graph, blank nodes included (`lomo_roundtrip:main`; the first
run found 28 registers whose values did not fit their property's kind, or
kept a datatype of their own: fixed in the reader and the writer). LE2's
examples that cite provisions, and the LegalRuleML twins, are exported or
refused with their reasons (`lomo_roundtrip:examples`; 99 programs cite their provisions: 93 become valid descriptions (10,894 statements); the other 6 are refused, and the export tells why (a rule cites a document that has no web address)).

**Step 8** — the guide (`docs/user/integrations/lomo.md`, in `nav.json`),
the row of the Migration Gallery, File ▸ Open of a `.ttl` and File ▸
Export ▸ LOMO (`editor/tests/lomo.spec.ts`), a review in the role of a
LOMO annotator (not published; a message to the LOMO project was prepared
and not sent), and a video. The browser build packs the
translator (`wasm/pack.pl`): the reader, the register, the validity check and the
export use only the Turtle reader of SWI-Prolog, which the WebAssembly image
has; the judges and the download of provisions need Python and curl and are
loaded only when called. Checked on the WebAssembly build of 26 November
2026 (`./wasm/build.sh --skip-editor`, served by `wasm/runtime/serve.mjs`):
`importFormats` offers LOMO alone, File ▸ Open of `corpus/cases/probe.ttl`
opens its register, and File ▸ Export ▸ LOMO writes its 61 statements back.
- **9 December 2026** (MigrationsRenewalPlan, wave A). LE2's writer writes
  consecutive facts of one template with no blank line between them: the
  registers lost about a thousand blank lines. The twins were rebuilt; every
  test passes, as before.

