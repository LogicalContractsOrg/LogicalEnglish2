# Daml ↔ Logical English for LPS

*Copyright Miguel Calejo · Apache License 2.0 · published "as is": the tests pass on the versions named below, and there is no promise to follow later versions of the other system. The translators' overview is [`../README.md`](../README.md).*

This folder holds two translators for Daml 3, the smart-contract language of
Canton. The way in reads the Daml **source** of a project (not Daml-LF) and
writes its twin in Logical English for LPS, which LPS2 runs; its oracle is Daml
itself, on a local Canton sandbox. The way back writes a Logical English for
LPS program as a Daml module, with its scenario as a Daml Script, and its gate
runs that module on Canton too. The user guide is LPS2's
[`docs/user/integrations/daml.md`](https://github.com/LogicalContractsOrg/lps2/blob/main/docs/user/integrations/daml.md),
which has the mapping, a worked example and the results for a Daml developer.

## What it reads and writes

- **Reads** Daml 3 source: a `.daml` file, or a directory or `.zip` of a
  project's `.daml` files. The reader covers Daml's declarative subset:
  modules, imports, `data` records, `template` (fields, `signatory`,
  `observer`, `ensure`, `choice` with `nonconsuming`/`preconsuming`/`postconsuming`,
  `with` arguments, `controller`, `do`), functions, and expressions. A
  declaration it does not cover is kept whole as `other(Kind, Text)`, so
  nothing is dropped silently.
- **Writes** one `.le` document (target language `lps`) for the project's
  first Daml Script, one more `<project>_<script>.le` for each further script
  (it `extends` the first), and a ledger for each (`<twin>.ledger.md` /
  `.json`). The published twins also get the Daml sources in `sources/` and,
  above the scenario, the active contracts that Daml ended with (from the
  oracle's cached runs).
- **Writes back** (File ▸ Export to Another System ▸ Daml, or Misc ▸ Export to
  another system… in LPS2) a `Main.daml` module: one `State` contract, one
  choice for each action, and the scenario as a Daml Script.

Both directions are registered in `../le_importers.pl`:
`le_import:importer(daml, …)` (File ▸ Open, `daml_import.pl`),
`le_import:exporter(daml, …)` and `le_import:export_check(daml, …)`
(`daml_export.pl`). LPS2 reaches them through its LE2 installation
(`LPS_LE2_LIB`).

## What it needs

SWI-Prolog (10.1.12 used) and LE2; LPS2 to run the twins and the tests. The
twins and `test_daml.pl` need neither Daml nor a sandbox, because the oracle's
runs are cached in `runs/`. To fetch the corpus, to make new oracle runs and to
run the gate you need the Daml SDK: `dpm` 3.5.x (`~/.dpm/bin/dpm`, or `$DPM`),
which brings Canton and needs a JDK, version 17 or later. `../le2_paths.pl`
finds LE2 and LPS2 (see the Solidity README for the order it tries).

## The files

| File | What it does |
|---|---|
| `daml_syntax.pl` | The reader: a tokenizer, Haskell's layout rule (implicit blocks after `where`/`with`/`do`/`let`/`of`, `let … in`, `if/then/else` in `do`), and a DCG for the subset above, with expressions by precedence climbing (records and record update, sections, backquoted infixes, `do`, `if`, lists, tuples) |
| `daml_model.pl` | A project's model: records, templates with their flattened fields, choices, script functions, type aliases. Two templates of one name are an error, not a merge |
| `daml_twin.pl` | The twin: templates as fluents, creates and choices as actions, who may do what as integrity constraints, choice bodies run symbolically as causal laws, Daml Scripts as scenarios, and the ledger of what was encoded, approximated or left as residue |
| `daml_oracle.pl` | The oracle: each script run by Daml (Canton sandbox, else Daml Script's in-memory ledger), and the active contracts it ends with read back; runs cached in `runs/` |
| `daml_export.pl` | The way back, LE for LPS → Daml |
| `daml_gate.pl` | The gate of the way back: the exported module built and run on Canton, its final state compared with LPS2's, and a mutant's |
| `daml_import.pl` | The File ▸ Open adapter for `.daml` files and zipped Daml projects |
| `corpus.pl`, `build.pl`, `fetch_sources.sh` | The corpus (the SDK's own templates) and the build of the twins into LPS2's `examples/migration/daml/` |
| `test_daml.pl` | plunit: the reader, every twin against Daml's final state, File ▸ Open, the exporter, the gate's last run |
| `runs/` | The oracle's runs (`<project>__<script>.json`: the contracts, and the ledger that answered) and the gate's last results (`gate.txt`) |

## How to run it

From the LE2 checkout:

```sh
migration/daml/fetch_sources.sh                                  # the SDK templates, into .cache/ (needs dpm)
./myswipl.sh -q migration/daml/build.pl                          # every twin
./myswipl.sh -q migration/daml/build.pl -- skeleton quickstart   # some
./myswipl.sh -q -g run_tests -t halt migration/daml/test_daml.pl # the tests (about 6 minutes)

# translate a project of your own (a .daml file, a directory or a .zip) into OUT/
./myswipl.sh -q -g "use_module('migration/daml/daml_import'), import_daml('path/to/project', 'OUT', R), print(R), nl" -t halt

# the oracle and the gate (start a sandbox first: ~/.dpm/bin/dpm sandbox, about 90 s)
./myswipl.sh -q -g "use_module('migration/daml/daml_oracle'), oracle_run(quickstart, [force(true)])" -t halt
./myswipl.sh -q -g "use_module('migration/daml/daml_gate'), gate_main" -t halt
```

`build.pl` writes into `le2_paths:twins_dir(daml, _)`, LPS2's
`examples/migration/daml/`.

## The mapping

The user guide's
[mapping table](https://github.com/LogicalContractsOrg/lps2/blob/main/docs/user/integrations/daml.md#how-daml-maps-to-logical-english-for-lps)
lists every construct. What a developer of this code also needs:

- **Contract ids are places of the actions**, supplied by the scenario (the
  names the script binds, `aliceTV` → `alice_tv`), never invented by the twin:
  LPS has no fresh-id generator that a law could use. A constraint refuses a
  create whose id is already active.
- **Authorization.** The submitter of a create, or the authorizers of a choice
  (its controllers and its contract's signatories), must include every
  signatory of the created contract; a list of signatories (`signatory
  alreadySigned`) becomes a constraint on each member (`an element is in the
  already signed list and the element is different from the party`).
- **Choice bodies** are run symbolically: creates, archives, fetches, nested
  exercises (inlined; a contract created and consumed in one transaction never
  reaches the state) and `assert`/`assertMsg`/`===`, conjunct by conjunct. A
  conjunct the twin cannot state is noted in the ledger, never dropped.
- **Scripts**: `submit`, `submitMustFail`, `createCmd`, `exerciseCmd`,
  `createAndExerciseCmd` (two observations, the create then the exercise),
  `archiveCmd`, `allocateParty*`, `let` and helper scripts. Parties are
  constants made from their hints in lower case. Queries, the script's own
  assertions, user management and time are ledger rows of kind
  `script_statement`, verdict approximated.

### The oracle

Each script is built as a package of its own (a DAR named after the run), its
party hints suffixed with the run's tag (the only change to the sources), and
run by `dpm script` on the Canton sandbox. A generated wrapper runs the script,
then asks every party it allocated for the contracts of every template, and
returns them (`--output-file`). Scripts that set the time (`setTime`,
`passTime`) fail on the sandbox, which was started with its default wall-clock
time; they run on Daml Script's in-memory ledger instead (`dpm script
--ide-ledger`), and the run says so. (`dpm sandbox --static-time` exists and
was not tried.) The twin's final state (`lps state` in LPS2) is compared with
the payloads, contract ids left out (the ledger's are hashes).

### The way back

The exporter does not use contract keys: Canton 3.x has them only for packages
compiled for Daml-LF 2.3 (`--target=2.3`), and they are not unique, so a fluent
cannot be looked up by its values. It writes the whole LPS state as **one**
contract, `State`, whose fields are the fluents as lists of records (a fluent
with no places is a `Bool`). An operator party is its signatory and every party
of the program an observer. Each action is a choice of `State`, its controller
the acting party (the action's first place). An integrity constraint on an
action is an `assertMsg` before the update, one on states an `assertMsg` on the
new state. The causal laws are the update (terminations and the old values of
updates computed on the state before, initiations added, `dedup` since a fluent
is a set). `initially` is the created `State`; the scenario is a Daml Script
that submits each observed action with `trySubmit` (a refused one leaves the
state as it was, as LPS2 refuses it) and returns the final `State`. Beside each
part written from a sentence, a comment gives the sentence's line
(`-- Logical English line 74: …`; `lines 84, 88` where one part merges
several), and the message of a constraint's `assertMsg` gives its line too
(`refused by the constraint at line 73 of the program (Give)`; without a line,
the constraint's position in the LPS reading). A `let` binds only the fields
of a record that the condition uses, and a condition does not end in
`&& True`.

A record's fields and a choice's arguments are named by the places of the LE
templates (`issuer : Party`, `observersPartyList : [Party]`; a choice argument
that a `State` field already names gets `Arg`), `a1`, `a2`, … only for a
relation with no template.

Types come from the program: a place that holds an acting party, or shares a
variable with one, is a `Party` (not when the program states facts about it,
nor when it holds a number or a date); a number, or a place a law compares or
computes with, a `Decimal`; lists are lists of those (`[Party]` when a member
is a party, a law takes a member of it to a party's place, or the place is
called a list of parties, as a twin calls a Daml `[Party]` field:
`*an observers party list*`); else `Text`. A party a law names (`the
treasury`) is a field of `State` the script allocates (Daml has no party
literals). A fluent's default (`0 by default`) is its value when no record has
it; the program's facts are alternatives; `findall`, `length` and `is in` are
Daml's list functions.

**Rules are functions.** A rule asked with some of its places known is a
function from those to the list of the others: `the preceding business day for
a trade of a date is a second date`, asked with the trade and the date, becomes
`thePrecedingBusinessDayForOfIs_bbf : State -> Text -> Date -> [Date]` (`b` a
known place, `f` one asked for; a `Bool` when every place is known). There is
one function for each pattern in which a law, a constraint or another rule asks
the rule, each clause a list of answers, so recursive rules are recursive
functions. Intensional fluents and the predicates the program states as facts
are functions too (the facts written as alternatives would copy the conditions
after them once per fact). A predicate the program leaves to Prolog, in its
`.lps` companion, comes from a **Daml companion**, `<knowledge base>.daml`
beside the program (or the file of the option `daml_companion(File)`); the
refusal lists the functions missing with their types. Dates are Daml's `Date`.

**A reactive rule is a cycle.** A reactive rule whose conditions read the
state and the rules (no event), and which takes actions, is the operator's
nonconsuming choice `ReactiveCycle`: on the state as it is, the actions the
rules call for that the constraints allow (`<action>Allowed`), each taken in
turn. The script exercises it once for each of LPS's cycles, up to the
program's maximum time, the events observed in between. LPS takes one cycle's
actions together; the module takes them one after another, which differs only
for actions of one cycle that bear on each other.

**Refused**, with the reason and the line (`check_daml/3`, run by le_import's
`export_check` before anything is written): a reactive rule that reacts to an
event (a program off the ledger must watch for it; Daml 2's triggers were such
programs) or takes an action of a party (only that party can take it in Daml,
not the operator's cycle); composite events; constraints relating two actions;
a goal to plan; a place that holds a party in one statement and a list in
another; a predicate left to Prolog with no Daml companion; any error of the
program's LPS reading. A **partial export** (`partial(true)`, the editors'
"Write anyway, with residues") leaves out each refused sentence, and every
sentence that uses what it defines, and lists them as comments at the end of
the module.

The gate (`daml_gate.pl`) builds the module with `dpm build`, runs its script
on Canton, and compares the final `State` with LPS2's final state; a mutant
(no law terminates anything) must end elsewhere.

## How it is checked

### Twins against Daml

Daml's final active contracts against the twin's final state under LPS2, per
Daml Script: 22 scripts of 11 projects, the templates of SDK 3.5.10. Daml ran
on a Canton 3.5 sandbox unless noted. Oracle runs of 15 September 2026; the
comparison (`test_daml.pl`) last run on 8 December 2026 with SWI-Prolog
10.1.12 and LPS2 of that date: all 10 tests passed, the 22 final states as
below.

| Project | Source (SDK template) | Script | Daml ran on | Twin = Daml | Ledger (enc/approx/residue) |
|---|---|---|---|---|---|
| `skeleton` | skeleton | `setup` | Canton | yes | 5/5/0 |
| `token` | daml-intro-daml-scripts | `token_test`, `_1`, `_2`, `_3` | Canton | yes (4/4) | 3/0/0 |
| `simple_iou` | daml-intro-choices | `test_iou` | Canton | yes | 4/1/0 |
| `contact` | daml-intro-choices | `choice_test` | Canton | yes | 5/5/0 |
| `restrictions` | daml-intro-constraints | `test_restrictions` | in-memory (`setTime`) | **no** (expected) | 5/11/6 |
| `parties` | daml-intro-parties | `iou_test`, `simple_iou_test` | Canton; in-memory (`passTime`) | yes (2/2) | 24/7/0 |
| `quickstart` | quickstart-java | `iou_test`, `trade_test` | Canton | yes (2/2) | 19/11/1 |
| `compose` | daml-intro-compose | `setupRoles`, `test_asset`, `test_issuance`, `test_merge`, `test_split`, `tradeSetup`, `test_trade` | Canton | yes (6/7), `test_trade` **no** (expected) | 33/6/0 |
| `coin_issuance` | daml-patterns | `coinIssuance` | in-memory (`passTime`) | **no** (expected) | 28/10/1 |
| `locking` | daml-patterns | `locking` | in-memory (`passTime`) | yes | 17/3/0 |
| `multiparty` | daml-patterns | `multiplePartyAgreementTest` | Canton | yes (since 13 December 2026) | 9/2/0 |

19 of 22 scripts end, in the twin, with exactly Daml's contracts, including the
quickstart's delivery-versus-payment trade (nested exercises, transient
contracts), every `submitMustFail` a refused call. The three that do not, and
why (`expected_difference/3` in `test_daml.pl`, which asserts that they still
differ):

- `restrictions`: `Redeem` reads the ledger's time and branches on a `case`;
  the `ensure`'s `T.length`/`T.isUpper` conjuncts are text functions. Residue,
  so the twin keeps IOUs Daml redeems.
- `compose test_trade`: the script passes a value it queried from the ledger
  (`queryContractId`) into `Trade`'s create; the symbolic run of the script
  does not know ledger values.
- `coin_issuance`: `Lock` takes a maturity (`addRelTime now (days 2)`) and
  `Clawback`/`Unlock` compare it with `getTime`; time is not stated, so the
  lock and what follows are skipped.

### The way back, on Canton

Every program the exporter accepts, written as Daml, built with `dpm build` and
its script run on the Canton 3.5 sandbox, ends in LPS2's final state of the
program. The last run of the gate on Canton was on **18 October 2026**
(`runs/gate.txt`; the reasons of its refusals were reworded on 24 November
2026):

| Programs | Exported | On Canton = LPS2 | Mutant ends elsewhere |
|---|---|---|---|
| the 22 Daml twins | 22 | 22 | 19 (the other three terminate nothing their scenario can see: `token_test_1`, `token_test_2`, `multiparty`) |
| LPS2's finance examples (`examples/finance/`, 2) | 2 (the CDM's interest-rate reset, with its Daml companion; the trade lifecycle record) | 2 | 1 (the record's demo scenario ends nothing) |
| LPS2's Logical English examples (`examples/le/`, 19 at the time) | 2 (`token`, `fee_token`) | 2 | 2 |
| | 17 refused, with the reason | | 8 reactive rules that wait for events, 6 composite events, 2 constraints relating two actions, 1 reactive rule taking a party's action |

Each of the interest-rate reset's eight scenarios, made the program's first in
a copy, ends on Canton in LPS2's final state too; seven mutants end elsewhere
(in *overnight without method* the step is refused and nothing ends). So the
full cycle Daml → LE → Daml holds on the corpus: for the 18 scripts whose twin
ends as Daml does, the exported Daml ends, on Canton, in the state the original
Daml ends in.

**Not run on Canton since.** The exporter changed on 18 November 2026 (line
comments, partial exports) and on 8 December 2026 (simpler conditions, see
History), and LPS2's `examples/le/` now has 23 programs. On
8 December 2026, without a sandbox, the exporter accepts 3 of the 23
(`token`, `fee_token`, and `life`, which was changed on 1 December 2026 and is
no longer refused) and refuses 20; both finance examples still export.
`test_daml.pl` checks the text of exported modules, not that they build. Run
the gate again before quoting a newer result.

## What is not translated

Residue, listed in the ledger with its reason: contract keys, interfaces and
`implements`, `case`, type classes and `instance` declarations, `data` types
that are not records, helper functions inside choices, text functions, a choice
that adds to a list held in a field (`newObserver :: observers`), and time
(`getTime`, `setTime`, `passTime`, `addRelTime`). A choice the reader does not
parse is kept as a residue block that holds only its first line; the whole
choice is in `sources/`. Observers are not in the twin (approximated: Daml's
privacy model, not its state). A submission by several parties at once is not
read.

**Daml Finance** is not in the corpus, and not feasible for a source reader as
it stands. The Daml Finance templates (`dpm new --template finance-settlement`
and the other `finance-*` templates) are written against Daml Finance's
**interfaces**, which come as pre-built DARs (`data-dependencies:
.lib/daml-finance-*.dar`), not as source: a holding is created through an
interface factory, `implements` blocks give the choices, and the scripts
exercise interface choices on interface contract ids. A source reader sees the
calls but not what they do. Two ways forward: read Daml-LF (the DAR's compiled
package, which has every interface and instance) instead of source, a reader of
its own of about this one's size; or read Daml Finance's own source repository
(Apache-2.0) as a project, with interfaces as `the knowledge base … extends …`
and `implements` as `this law replaces …`.

## Licences

The corpus is the Daml SDK's own templates (`dpm new`), © Digital Asset
(Switzerland) GmbH and/or its affiliates, Apache License 2.0. Each twin's
`sources/` holds the files it was made from, unchanged, with a `NOTICE.txt` and
the licence's text (`LICENSE`, the copy the SDK's `dpm new` ships, kept here as
`LICENSE-Apache-2.0.txt`). `.cache/` (the fetched templates) and `oracle/work/`
(the oracle's and the gate's packages) are not kept.

## History

- **15 September 2026.** The way in and the oracle: 22 scripts, 18 ending as
  Daml does. The way back as one `State` contract, gated on Canton: the 22
  twins and 2 of LPS2's 17 Logical English examples of the time.
- **18 October 2026.** Rules, intensional fluents and fact tables written as
  Daml functions, reactive rules that read the state as `ReactiveCycle`, Daml
  companions; the gate's corpus gained LPS2's finance examples (results above).
- **18 November 2026.** Line comments in the exported module; partial exports.
- **24 November 2026.** Published in LE2's `migration/` (it was developed in a
  private repository); the refusal of event-driven reactive rules reworded.
- **8 December 2026.** After a Daml developer's review of the user guide, the
  exported conditions were made readable: `let` bindings the condition does not
  use are left out (`wrap_let/3`; the yall-free `findall`, because of the
  `apply_macros` trap under Findings), `&& True` is no longer written
  (`and_rest/3`), the update reads `this.<field>` throughout instead of mixing
  it with the bare field, and an `assertMsg` names its constraint's line.
  `test_daml.pl` passed before and after (10 of 10); the 22 twins, both finance
  examples and the three accepted `examples/le/` programs still export. Not yet
  built on Canton.

### Decisions

- **Source, not Daml-LF.** The twin reads what a lawyer and a developer read,
  with its comments and names; the price is Daml Finance (above).
- **Contract ids are places of the actions**, supplied by the scenario, never
  invented by the twin.
- **Authorization as constraints.** A command Daml rejects is a call LPS2
  refuses, with the constraint that refused it; `submitMustFail` is a refused
  call in the scenario, commented as such.
- **One twin per project, a program per further script** that extends the
  first, so each script has its own scenario and final state.
- **Daml itself is the oracle**, on a real Canton sandbox, with its runs cached
  so builds and tests need neither.
- **The way back as one `State` contract**: without unique contract keys a
  fluent cannot be a contract looked up by its values; one contract with lists
  keeps LPS's reading (a set of fluents, laws computed on the state before)
  exact, at the price of every choice consuming the one contract.

### Findings

- LE2 core (fixed there): `le_lps_write`'s expression writer dropped the quotes
  of a string in a condition (`name /= ""` came out as `name \= `), so the
  twins left such conditions out; they keep them now (`the name is equal to
  ""`, the skeleton's `ensure`). The writer also put a space before commas
  (`issuer the issuer , owner …`) and loaded with a discontiguous-clauses
  warning; both gone.
- LE2 core (fixed there, found by the gate on 18 October 2026): a variable of a
  qualifier and five words of type (`a second final contract signatories party
  list`, in the `multiparty` twin) was read as words, a constant, which made
  its constraint weaker and its export not build; the qualifier no longer
  counts towards LE2's limit of five words (`le_grammar.pl`,
  `extract_var_name/2`).
- The translation must not depend on what was loaded before it: a server that
  loads `library(sandbox)` first makes `library(apply_macros)` global, which
  compiles yall lambdas, and a variable used inside a lambda without `{V}/`
  became a fresh one, so every choice was residue (`test_daml.pl`,
  `file_open_load_order`).
- Daml: the sandbox, started with wall-clock time, rejects the SDK's own tests
  that `setTime`/`passTime`; the in-memory ledger runs them.
- Daml: party hints are global to a sandbox, so every run of a script needs
  hints of its own; and a package name may not have a segment starting with a
  digit.
- Daml: the SDK's `daml-patterns` has four templates called `TransferProposal`
  in four modules; a project must take one.

## 13 December 2026: "is active", and a field by its name (review 5, D1)

- Each template with fields has the fluent `*a simple iou* is active`, defined
  from its fluent; the checks "the contract must be active" and "the id is
  new" use it (`active_fluent/4`, `active_items/3`).
- A check that reads one field of a contract reads that field's fluent, which
  is declared a function as well: `the party is different from the owner of
  the simple iou` (`field_checks/4`, `field_items/5`). LE2's LPS writer now
  shortens a fluent declared a function (`le_lps_write:function_names/4`), and
  never writes a function's phrase at the start of a comparison in words
  (`the name of the asset is equal to ""` would read back as the name being
  `equal to ""`).
- The 22 twins rebuilt: `test_daml.pl` passes (every twin's final state is
  Daml's); the gate on a Canton 3.5 sandbox (SDK 3.5.10): 26 SAME, as before.

## 13 December 2026: helper functions, membership, lists built in place (review 5, D2)

- The reader takes a function whose argument is a record pattern
  (`toSign Pending { alreadySigned, finalContract } = ...`) and a right
  section of a function in backquotes (`` (`notElem` alreadySigned) ``).
- A call of a helper function in a condition is expanded in place
  (`helper/3`); `elem` and `notElem` are membership conditions, and
  `filter (`notElem` l2) l1` splits into its two ways of failing:
  ``signer `elem` toSign this`` gives "it is not the case that the signer is in
  the final contract signatories party list" and "the signer is in the already
  signed party list" as two constraints of `Sign`.
- `sort a == sort b` is "the same members" (approximated in the ledger: exact
  for lists without repeats, as `ensure unique` makes them).
- `x :: l`, a list held in a contract with a party put before it, is lib/lists'
  `a list is an item followed by a second list` in the law (the twin includes
  lists); the exporter writes it back as `(x :: l)`. LE2's translation to LPS
  now carries the clauses of a program's Prolog resources, so LPS2 runs it.
- Results: `multiparty` has no residue and ends exactly as Daml
  (`agreement([alice,bob,clare,dave])`; 19 of 22 scripts now); quickstart's
  `AddObserver` and coin issuance's list update are translated (residue 2 → 1
  each). `test_daml.pl` passes; the gate on Canton: 26 SAME, as before.


## 13 December 2026: wording files

`project_migrations/3` takes `wording_file(File)` or `wording(Entries)` (LE2's
`le_wording.pl` format); `build.pl` passes `<project>.wording` when the twin's
folder has one (`simple_iou.wording` does). A template's or action's line
replaces its invented words when it has as many places. `test_daml.pl` passes;
the gate on Canton: 26 SAME.
