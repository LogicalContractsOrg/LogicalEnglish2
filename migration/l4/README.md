# L4 → Logical English

*Kind: developer document · Audience: developers of the L4 translator · Status: current (checked 2026-12-08)*

*Copyright Miguel Calejo · Apache License 2.0 · published "as is": the tests pass on the versions named below, and there is no promise to follow later versions of the other system. The translators' overview is [`../README.md`](../README.md).*

The translator for L4, the language for laws and contracts of Singapore
Management University's Centre for Computational Law, now developed by
Legalese (`smucclaw/l4-ide`, Copyright Singapore Management University,
Apache License 2.0; the last commit of that repository is of 21 April 2026,
and Legalese continues L4 in `legalese/l4-ide` under the same licence). The
user guides are LE2's [`docs/user/integrations/l4.md`](../../docs/user/integrations/l4.md)
(the rules and the history view) and LPS2's `docs/user/integrations/l4.md`
(the contracts).

## What it reads and writes

It reads an `.l4` file, in the L4 of commit `5e082cf` of `smucclaw/l4-ide`,
and writes:

- the **rules** (`DECIDE`, `MEANS`, `DECLARE`, `ASSUME`) as timeless Logical
  English (LE), with each `#EVAL`/`#ASSERT` a scenario, a ledger, and the
  source under `sources/` (`l4_twin.pl`);
- the **contracts** (`GIVETH A DEONTIC …`, `#TRACE`) as LE for LPS, run by
  LPS2, with each `#TRACE` a scenario (`l4_contracts.pl`);
- for each published file with contracts, a **history view**: a timeless LE
  program that reads the contracts over a finished history of events
  (`l4_history.pl`).

There is no way back: nothing writes L4 from LE, apart from `l4_print.pl`,
which writes the reader's model back as L4 for the reader's own check.

## What it needs

- SWI-Prolog and LE2. LPS2 beside LE2 (`/lps2` or `$LPS2_DIR`) to run the
  contracts twins.
- For the expected answers: Node.js 20 or later and L4's evaluator, compiled
  to WebAssembly by its authors (release `vscode-wasm-build-117`), which
  `fetch_oracle.sh` puts in `oracle/`. Without it, File ▸ Open still writes
  the twins, with scenarios and no expected answers.
- For the corpus: `fetch_sources.sh` clones `smucclaw/l4-ide` at commit
  `5e082cf` into `.cache/l4-ide` (the libraries `prelude` and `daydate` that
  a contract imports are read from there too).

## The files

| File | What it does |
|---|---|
| `l4_lex.pl` | the lexer: L4 text → tokens with their lines and columns, following L4's own lexer (`jl4-core/src/L4/Lexer.hs`) token for token; comments dropped, annotations kept, the ditto mark `^` replaced by the token above it |
| `l4_reader.pl` | the reader: tokens → the model below, following L4's own parser (`jl4-core/src/L4/Parser.hs`) construct by construct, including its use of columns; what it cannot read is kept as an `unparsed` item, never dropped |
| `l4_print.pl` | the model written back as L4, for the gate's round trip |
| `l4_oracle.mjs`, `fetch_oracle.sh` | the oracle: L4's evaluator in WebAssembly, run by Node.js: every directive's result, the type at a position (`hover`), and the cache of runs |
| `corpus.pl`, `fetch_sources.sh` | the corpus: 87 files of `smucclaw/l4-ide` at commit `5e082cf` (21 April 2026, the commit that release `vscode-wasm-build-117` was built from), fetched into `.cache/l4-ide`; `unpublished/1` names the files whose twins are built but not published |
| `runs/` | the evaluator's results for each corpus file (`<Id>.json`), the variants' results (`variants/`), the contracts' cached values and probes and the contracts gate's results (`contracts/`), and the reader gate's results (`gate.txt`) |
| `gate.pl` | the reader gate (below) |
| `test_l4.pl` | plunit: the lexer, the reader, the corpus, the reader gate's last run, the two twins of `step0/` |
| `l4_twin.pl` | the rules: the model → a migration (`le_migration.pl`) in timeless LE: templates, rules, records as individuals, the tests as scenarios, the ledger; the variants of a program whose facts are `ASSUME`d |
| `build.pl` | the rules twins into LE2 `examples/migration/l4/<name>/` (`le2_paths:twins_dir/2`), with the source under `sources/` and its licence; runs the variants through the evaluator into `runs/variants/` when their cache is stale |
| `l4_contracts.pl` | the contracts: the model → LE for LPS, one fluent per obligation, permission or prohibition, one scenario per `#TRACE` |
| `l4_history.pl` | the history view of a file's contracts, from the same translation |
| `l4_contracts_build.pl` | the contracts twins into LPS2 `examples/migration/l4/<name>/`, the history views into LE2, and the contracts gate (below) |
| `test_l4_contracts.pl` | plunit: a small contract compiled, run by LPS2 when it is there, and its history view run by LE2; the contracts gate's last run |
| `l4_import.pl` | File ▸ Open of an `.l4` file (through `../le_importers.pl`): the rules twin in the LE editor, the contracts twin in the LPS2 IDE (which passes `target(lps)`), the other written beside it; the file under `sources/`; the evaluator's results as the expectations when it is installed |
| `test_l4_import.pl` | plunit: File ▸ Open through LE2's upload door, as each editor asks |
| `step0/` | the promissory note written by hand in both readings, from which the choice of LE for LPS for contracts was made ([`step0/README.md`](step0/README.md)) |
| `lib_draft/` | a draft library, `deontic_history.le`, for the history views; not moved to LE2's `lib/` (see its README) |
| `spike/` | the first experiments ([`spike/NOTICE.txt`](spike/NOTICE.txt)) |

## How to run

From the LE2 checkout (`/work`):

```sh
migration/l4/fetch_sources.sh          # the corpus, into .cache/
migration/l4/fetch_oracle.sh           # L4's evaluator, into oracle/
./myswipl.sh -q -g run_tests -t halt migration/l4/test_l4.pl
./myswipl.sh -q -g run_tests -t halt migration/l4/test_l4_contracts.pl
./myswipl.sh -q -g run_tests -t halt migration/l4/test_l4_import.pl   # File ▸ Open

# the reader gate (about 3 minutes: every file is run by L4's evaluator again)
./myswipl.sh -q -g "consult('migration/l4/gate.pl'), gate:main" -t halt

# the rules twins, all or by id
./myswipl.sh -q migration/l4/build.pl
./myswipl.sh -q migration/l4/build.pl -- legal_promissory_note

# the contracts twins (into LPS2), the history views, and the contracts gate
./myswipl.sh -q -g "consult('migration/l4/l4_contracts_build.pl')" -g "l4cb:main" -t halt

# one file, as File ▸ Open does it (add [target(lps)] as a third argument for LPS2's choice)
./myswipl.sh -q -g "use_module('migration/l4/l4_import'), import_l4('FILE.l4', 'OUTDIR', R), print(R)" -t halt

# the oracle by hand
node migration/l4/l4_oracle.mjs eval FILE.l4
node migration/l4/l4_oracle.mjs hover FILE.l4 12:15 32:7
node migration/l4/l4_oracle.mjs cache --force ID=FILE.l4   # into runs/ID.json

# reading a file
./myswipl.sh -q -g "use_module('migration/l4/l4_reader'), l4_read_file('FILE.l4', M), print(M)" -t halt
```

## The model

`l4_read_file(+File, -Model)` and `l4_read_text(+Text, -Model)` give

    l4_module(Items, Issues)

`Items` are the program's top-level items in order; `Issues` are the
`unparsed` ones among them. A name is an atom: the text of a plain name or of
a name in backquotes, without the backquotes. A position is `pos(Line1,
Line2)`, the lines an item spans, or `pos(Line, Column)` for a name.

### Items

| Item | L4 |
|---|---|
| `section(Level, Name, Aka, pos(L1, L2))` | `§`, `§§`, … `Name` (or `none`), `AKA` names |
| `import(Name, pos(L1, L2))` | `IMPORT Name` |
| `timezone(Expr, pos(L1, L2))` | `TIMEZONE IS Expr` |
| `declare(Sig, AppForm, TypeDecl, Anns, pos(L1, L2))` | `DECLARE` |
| `decide(Kind, Sig, AppForm, Expr, Anns, pos(L1, L2))` | `DECIDE … IF/IS …` (`Kind = decide`) or `… MEANS …` (`Kind = means`) |
| `assume(Sig, AppForm, Type, Anns, pos(L1, L2))` | `ASSUME … IS Type` (`Type = none` when not given) |
| `directive(Directive, Anns, pos(L1, L2))` | `#EVAL` and the others, below |
| `unparsed(Text, Reason, pos(L1, L2))` | what the reader could not read: the tokens' text, and `parse` or `lexer(Line, Column)` |

- `Sig = sig(Givens, Giveth)`: `Givens` is a list of
  `param(Name, Type, pos(Line, Column))` (`Type = none` when not given);
  `Giveth` is a type or `none`.
- `AppForm = appform(Name, Args, Aka, pos(Line, Column))`: the words of the
  defined name as written, `Name` first, then the parameter names and, for a
  mixfix name, its other words (`` a `plus` b MEANS … `` is
  `appform(a, [plus, b], [], _)`). `l4_mixfix_signature(Sig, AppForm, Parts)`
  gives a mixfix definition's words as `param(P)` and `kw(Word)`.
- `TypeDecl` is `record(Fields)`, `enum(Constructors)` or `synonym(Type)`;
  a field is `field(Name, Type, Computed, pos(Line, Column))`, `Computed` the
  expression after `MEANS` or `none`; a constructor is `con(Name, Fields)`.
- `Anns` is a list of `a(Kind, Text, Line)`, `Kind` one of `desc`, `nlg`,
  `ref`, `export`, `ref_src`, `ref_map`. An annotation on a line of its own
  belongs to the next item; one at the end of a line belongs to the item on
  that line. (Which parameter an annotation on a `GIVEN` line describes is
  its line: compare it with the parameter's position.)

### Types

`type` (`TYPE`), `tyapp(Name, Args)` (`NUMBER` is `tyapp('NUMBER', [])`,
`LIST OF NUMBER` is `tyapp('LIST', [tyapp('NUMBER', [])])`,
`DEONTIC Actor Action` is `tyapp('DEONTIC', [tyapp('Actor', []), tyapp('Action', [])])`),
`fun(ArgTypes, ResultType)` (`FUNCTION FROM A AND B TO C`),
`forall(Names, Type)`. Articles (`A`, `AN`, `THE`) are dropped.

### Directives

`eval(E)`, `evaltrace(E)`, `check(E)`, `assert(E)`, and
`trace(Contract, StartTime, Events)` for
`#TRACE Contract AT StartTime WITH Events`, each event an
`event(Party, Action, Time)` (`PARTY p DOES a AT t`) or an ordinary
expression (`` (`WAIT UNTIL` 20) `` is `app('WAIT UNTIL', [num(20)])`).

### Expressions

| Model | L4 |
|---|---|
| `num(N)`, `str(S)` | a number, a string |
| `app(Name, Args)` | a name (`Args = []`), `f a b`, `f OF a, b` |
| `app_named(Name, [Field=Expr, …])` | `Name WITH Field IS Expr, …` |
| `mixfix([arg(E1), kw(W1), arg(E2), …])` | `` e1 `w1` e2 … `` — a use of a mixfix name, left for the translator to match against the definitions' signatures |
| `proj(E, Field)` | `E's Field` |
| `and(A, B)`, `or`, `implies`, `ror`, `rand`, `eq`, `leq`, `geq`, `lt`, `gt`, `cons`, `plus`, `minus`, `times`, `div`, `mod` | the binary operators, grouped as L4 groups them (`A UNLESS B` is `and(A, not(B))`) |
| `not(E)`, `percent(E)`, `as(E, Type)` | `NOT E`, `E%`, `E AS STRING` |
| `if(C, T, E)` | `IF C THEN T ELSE E` |
| `branch([C1-E1, …], Otherwise)` | `BRANCH IF C1 THEN E1 … OTHERWISE E` |
| `consider(E, Branches)` | `CONSIDER E WHEN P THEN X …`; a branch is `when(Pattern, Expr)` or `otherwise(Expr)` |
| `lam(Params, E)` | `GIVEN x YIELD E` |
| `list(Es)` | `LIST e1, e2` |
| `where(E, LocalDecls)`, `let(LocalDecls, E)` | `E WHERE …`, `LET … IN E`; a local declaration is a `decide/6` or `assume/5` item |
| `deontic(Party, Modal, Action, Provided, Within, Hence, Lest)` | `PARTY p MUST/MAY/SHANT/DO action PROVIDED c WITHIN d HENCE h LEST l`; `Modal` is `must`, `may`, `shant` or `do`; each optional part is `none` when absent |
| `breach(By, Because)` | `BREACH BY p BECAUSE r` (`none` when absent) |
| `event(Party, Action, Time)` | `PARTY p DOES a AT t` |
| `fetch(E)`, `env(E)`, `post(A, B, C)`, `concat(Es)` | `FETCH`, `ENV`, `POST`, `CONCAT` |

A pattern (after `WHEN`, and the action after `MUST`) is `plit(Literal)`,
`pexact(Expr)` (`EXACTLY e`), `papp(Name, Patterns)` or `pcons(P1, P2)`
(`FOLLOWED BY`).

`FULFILLED`, `TRUE`, `FALSE`, `NOTHING`, `JUST` and the constructors of a
choice are names (`app('FULFILLED', [])`): the model does not interpret them.

## The mapping

The user guides give the mapping from the L4 side. As built in `l4_twin.pl`:

- A record type is a type of individuals; each field is a function
  template, `the age of *an applicant* is *a number*` (the part after a
  possessive: `the applicant's age` → `age`), or, for a yes-or-no field,
  `*an applicant* has valid ID` (the type's name put where the field's
  phrase names it, else `has`). A computed field (`age … MEANS current year
  - date of birth`) is a rule over the record's other fields. A constructor
  of a choice with fields is a record type too, with `*a t* is a c`.
- A record written in the program (`alice MEANS Person "Alice" 30`) is an
  individual (`alice`) with one fact per field; a field the program
  computes (`IS Trillion 3`) is a rule; a list of records is a list of
  individuals. A record written in a test is an individual of that test's
  scenario.
- `DECIDE`/`MEANS` giving yes or no is a rule; giving a value, a rule of a
  template ending `is *a value*`. The words: the `@nlg` sentence; the mixfix
  name; the phrase name with each input put where the phrase names it
  (`the applicant is eligible` with input `applicant` → `*an applicant* is
  eligible`); else the name with the inputs after it (a verb phrase takes
  its first input before it), flagged `approximated` in the ledger. LE's
  own words in a name are replaced (`if` → `whether`, `or` → `else`,
  `either` → `one of`, …). Two templates that could read each other's
  sentences are told apart (the enclosing definition's name, `given`
  instead of `for`, `variant two`).
- `ASSUME` is `; undefined` (the scenario states it). `WHERE`/`LET`
  definitions are templates of their own, with the enclosing inputs they
  use. `IF`, `BRANCH` and `CONSIDER` are `otherwise` cascades; a pattern on
  a list (`x FOLLOWED BY rest`) is a `prolog` goal taking the list apart;
  `JUST`/`NOTHING` a value present or absent. `all`/`any`/`elem` are `for
  all cases in which` / `is in`; `sum`, `length`, `maximum`, `minimum` over
  `map`/`filter` are LE's aggregates, and `map`/`filter` kept as a list is
  `the list of each … such that`.
- Dates are LE dates; `Date d m y`, `Day`, `DATE_YEAR` and the other
  daydate functions are `lib/l4_daydate.le`'s templates (LE2), whose
  Prolog half counts days as L4 does (1 January 2025 is day 739616).

**The tests.** Every `#EVAL`/`#ASSERT` is a scenario citing its line. A
yes-or-no definition with constant inputs is queried by its own sentence
(`alice_the_adult is eligible`); any other answer by a check of its own,
`L4's answer at line 40 is reproduced`, whose rule computes the value and
compares it with L4's (a number within one part in a billion, written with
whole numbers). A program whose facts are `ASSUME`d has **variants**: each
assumed type gets one individual, each assumed yes-or-no fact or function
TRUE or FALSE, each assumed function to a type that individual, and each
decision over those is `#EVAL`ed, for every combination of the facts it
rests on (up to eight; else all true, all false and each one flipped).
`build.pl` runs them through the evaluator into `runs/variants/<Id>.json`,
keyed by a hash of the variants' text. A decision that calls itself has no
variants: with one individual per type it would not end.

**The contracts.** Each obligation, permission or prohibition is a fluent
that holds while it is open; L4's events are LE for LPS events with the day
as their last place, one per cycle; a law of the event that meets an
obligation stops its fluent and starts what `HENCE` gives; a law of the
first event after the deadline does the same for `LEST`, as L4's evaluator
notices a missed deadline only at the next event. The rules twin records
each `DEONTIC` definition as residue, with a comment that points to the
contracts twin.

**The history view.** For each obligation, `l4_history.pl` writes a rule for
the day it starts and its deadline, one for the event that meets it, one for
the day it is missed (the first event after the deadline), and one that says
it is still open. Each `#TRACE` is a scenario expecting what the LE for LPS
twin's run ended with. The four rules are written out for each obligation,
in its own words, rather than taken from a shared library (`lib_draft/`):
the library needs one sentence, `the obligation that *a sentence* starts on
*a date*`, for every type of obligation, and since one obligation starts when
another is missed, that sentence depends on its own negation. LE runs such
an unstratified program, but cannot compute it one type at a time: on the
twelve payments of the promissory note the written-out rules take about 9
seconds, and the library did not finish in 60.

## How it is checked

**The reader gate** (`gate.pl`, `runs/gate.txt`, 29 September 2026). L4's
evaluator accepts 82 of the 87 corpus files. The other five are experiments
in syntax the language has left behind (Jersey charities files, the Personal
Data Protection Act), or a file that imports another file of the corpus,
which the WebAssembly evaluator cannot be given. For the 82:

| Check | Result |
|---|---|
| read with nothing left unread, and every directive the evaluator ran (`#EVAL`, `#TRACE`, `#ASSERT`, …) found on the same line | **82 of 82 files** |
| the type recorded for each declared name (the parameters after `GIVEN`, the fields after `HAS`) is the type L4's hover reports there, on five files | **155 of 155 names** |
| the file written back from the model (`l4_print.pl`: every name in backquotes, brackets wherever the model has structure) gives the same results under L4's evaluator | **82 of 82 files**, 654 results |

The round trip is the strong check: an operator grouped differently, an
argument given to the wrong function, a branch attached to the wrong
`CONSIDER` or an obligation's `LEST` given to the wrong obligation changes
a result. The five refused files are read too; three have parts the reader
keeps as `unparsed`, where L4 also stops.

**The rules twins** (`build.pl`; ledgers of 26 October 2026, all
expectations passing again in LE2's example suite of 7 December 2026): **62
twins, 621 of 621 expectations pass** (283 from the files' own
`#EVAL`/`#ASSERT`, 338 from variants), in 45 twins that have expectations;
47 more are pending in 8 twins, each waiting for a residue block. Source
elements: 1,236 encoded, 383 approximated, 159 residue (67 definitions, 49
tests whose expression or answer has no LE form, and 43 contracts, which the
contracts twins translate).

**The contracts** (`l4_contracts_build.pl`, `runs/contracts/gate.txt`, 12
December 2026). Each scenario is run by LPS2 and its final state compared
with L4's result for the trace: fulfilled, the breach (who, why, which
deadline), or the obligations still open; an open obligation's deadline is
checked by asking L4 again, with the clock read on the twin's deadline (the
obligation must still be open) and just after it (it must not). **94 traces
in 15 files: 87 agree with L4, 0 differ, 7 not translated** (the file
`ny-environmental-7.3.l4`, unpublished, is no longer built). The history
views: **236 expectations pass, 0 fail**.

The values a contract file defines (review 4 of the migrations' renewal, L3,
12 December 2026): a value whose definition is a literal (`Interest Rate Per
Annum MEANS 0.15`) is a line of `the constants are:`, and every other one a
rule that LE2's writer writes, its template a function, so its uses are
short (`V = interest rate per annum / months in a year`). Until then they
were LPS timeless clauses, with `if .` after a literal. In the laws, a value
of such a function used once in a calculation is written as its phrase
(`a thing = the value of value of total repayment amount - value`, LE2's
`le_lps_write:function_names/4`), so the promissory note went from 434 lines
to 342; the gate gives the same results.

## What is not translated

- In the rules: a function passed as a value, a record built inside a rule,
  text functions (`CONCAT`, `TOSTRING`, `AS STRING`), conversions
  (`TONUMBER`, `TODATE`), `sqrt`, `TRUNC` with a precision, a list built with
  `FOLLOWED BY`, JSON and web builtins (`FETCH`, `POST`, `ENV`). Each is a
  residue block with the source lines, never dropped; the tests that need it
  are pending.
- In the contracts, 7 traces (`refused/2` of `contract_twin/3`, each kept as
  an empty scenario with its reason):
  - 3, in `ceo_performance_award` (lines 702, 736, 739): "a function applied to fewer or more
    inputs than it takes". The function is one that L4's `daydate` library
    defines several times with different numbers of inputs (`Date` with one
    input or three; `March` as the number 3 or as a function of a day and a
    year). `index_item/1` keeps one definition per name, the last one read,
    so a call with the other number of inputs is refused.
  - 3, in `ceo_performance_award` (lines 705, 710, 714): a field of a value
    that is known only while the contract runs
    (`field_of_unknown('Six Month Avg Market Cap')`).
  - 1, in `ceo_performance_award` (line 731): a list taken apart with
    `FOLLOWED BY` in an action's pattern.
- `RAND` and `ROR` are translated, but not one inside the other.
- A program in several files (the WebAssembly evaluator takes one file).
- L4 syntax later than commit `5e082cf`.

## Licences

The translator is Apache-2.0 (this repository's `LICENSE`). Five files here
are copied or adapted from `smucclaw/l4-ide` at commit `5e082cf` (Copyright
2025 Singapore Management University, Apache License 2.0):
`step0/promissory_note_traces.l4` (after its three-line heading, its lines 4
to 328 are L4's `jl4/examples/legal/promissory-note.l4`, unchanged; the rest
was written here), `spike/rules.l4`, `spike/sale.l4` and `spike/l4run.mjs`
([`spike/NOTICE.txt`](spike/NOTICE.txt) says where each comes from and what
was changed), and the function `load` of `l4_oracle.mjs` (its heading says
so). `l4_lex.pl` and `l4_reader.pl` are new Prolog code that follows the
order of L4's `Lexer.hs` and `Parser.hs`. The L4 files under `sources/` in
the published twins are unchanged copies, each with L4's `LICENSE` and a
`NOTICE.txt`; the exception is `examples/migration/l4/refund/`, whose
`refund.l4` was written for the user guide. L4's evaluator in `oracle/` is
fetched, not committed.

## History

- **Step 0** (September 2026) wrote L4's promissory note both ways by hand
  and decided that contracts go into LE for LPS by default
  ([`step0/README.md`](step0/README.md)).
- **Step 1** built the reader and the oracle, and the reader gate above.
  Two things were found on the way, both in L4's own tools as they were in
  that release (April 2026; a later L4 may differ): L4's parser takes time
  exponential in the depth of brackets (it tries a bracketed expression as
  the start of a field access, `x's f`, and reads it again from the start
  when that fails; a file with a bracket around every subexpression did not
  finish in a minute, so the printer writes brackets only where they are
  needed); and the WebAssembly build of the evaluator runs one file only
  (its store of project files is empty, so an `IMPORT` of another file of the
  program fails there, while the libraries it ships can be imported).
- **Step 2**, the rules (`l4_twin.pl`, `build.pl`). The first route for
  contracts was a hook, `l4_contracts:contract_items(ctx(Model, Options,
  Symbols), Items, Tests, Ledger)`, called by `twin_migration/3` when it
  exists; step 3 took another route (its own documents, `l4_contracts.pl`),
  so the rules twins record each `DEONTIC` definition as residue.
- **Step 3**, the contracts (`l4_contracts.pl`, `l4_history.pl`,
  `l4_contracts_build.pl`); the draft library of `lib_draft/` was not moved
  to LE2.
- **Step 4** (29 September 2026): File ▸ Open (`l4_import.pl`), the users'
  documentation, and a role-play review written from the point of view of an
  L4 developer (not published, and not a review by the makers of L4). The six
  rules twins added by the review are the rules of the files that also have
  contracts. 62 twins, 621 of 621 expectations.
- **Found on the way, in LE2:** `le_writer.pl` wrote a variable first met
  inside a `prolog` goal as `the <name>`, which LE reads as one already met,
  so a goal taking a list apart bound nothing; such a variable is now written
  as an id (`prolog (the list=[T|L])`).
- 1 October 2026: the New York environmental regulation's contracts twin
  was withdrawn from LPS2's examples (`unpublished/1` in `corpus.pl`).
- 24 November 2026: the translator moved, open source, from the private
  lpsPlus repository to LE2's `migration/l4/`.
- 8 December 2026: `examples/migration/l4/refund/`, the example of the user
  guides. The rules twin was written with `import_l4/3`. The contracts twin
  (LPS2's `examples/migration/l4/refund/refund.le`) and the history view
  (`refund_history.le` here) were written by calling the steps of
  `l4cb:build/2`, `check/3` and `history_migration/3` on this one file,
  because `l4cb:main` rebuilds every contracts twin; its three traces agree
  with L4 (fulfilled; breached; open with deadline 54, checked by probes,
  whose cache file was then removed). The ledgers' "Source" and "Source
  licence" lines were corrected by hand, because the translator writes
  `smucclaw/l4-ide` and Singapore Management University for every source.
- **9 December 2026** (MigrationsRenewalPlan, wave A). The timeless twins
  are built with LE2's `functions(auto)` (the LPS twins of contracts are not):
  every template "… is *a value*" is a function, so a rule writes a value
  where it uses it; 552 functions declared in the published twins (330
  before, for record fields only). The twins rebuilt: every test passes, and
  `test_l4.pl` 21 of 21. A list taken apart or built in a pattern
  (`x FOLLOWED BY xs`) is `lib/lists`' sentence, `the list is an item
  followed by a second list`, not a `prolog` goal: the rules twins have no
  `prolog` goal left (12 before). Not done yet: the other library sentences
  in place of residue (CONCAT, TOSTRING, sqrt, TRUNC), literal `MEANS` as
  constants.
- **10 December 2026** (MigrationsRenewalPlan, review 4 L2). The rules
  twins rebuilt after two fixes of LE2's writer, so that `functions(auto)`
  holds where its guard had kept the long form: a phrase whose input is a
  number is not written before an operator (`the area of circle for 10 *
  10000000` read `10 * 10000000` as the input), and a function without
  inputs is not the left operand of an operator (`N = the pi * R * R`
  misreads; a limit of the grammar). 620 of 620 expectations pass.

## Known defects

- `keyword_safe/2` (`l4_twin.pl`) replaces LE's own words inside a name
  (`or` → `else`, `if` → `whether`, …). This changes the reading of a legal
  phrase (`is an individual aged 16 or over` → `… aged 16 else over`), and it
  is not needed when the word is inside the template: LE reads `*a receiver*
  is an individual aged 16 or over` as one template (checked 8 December
  2026). A fix changes the words of many published twins in LE2 and LPS2, so
  it needs a rebuild of all of them and was not made.
- `index_item/1` (`l4_contracts.pl`) keeps one definition per name, so L4's
  overloaded library functions (`Date`, `March`) refuse calls with the other
  number of inputs (4 of the 8 untranslated traces).
- The ledger names `smucclaw/l4-ide` as the source of every file.
