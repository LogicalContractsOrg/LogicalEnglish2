# Blawx → Logical English

*Kind: developer document · Audience: developers of the Blawx translator · Status: current (checked 2026-12-08)*

*Copyright Miguel Calejo · Apache License 2.0 · published "as is": the tests pass on the versions named below, and there is no promise to follow later versions of the other system. The translators' overview is [`../README.md`](../README.md).*

The user guide is [`docs/user/integrations/blawx.md`](../../docs/user/integrations/blawx.md):
it has a complete example (the Mortality Act), the mapping in Blawx's terms
and the results. This README is for someone who wants to run, check or
change the code.

## What it reads and writes

It reads a [Blawx](https://github.com/Lexpedite/blawx) project: legislation
in Blawx's "Clean" markdown, the s(CASP) code that Blawx compiled from the
blocks of each section, and the project's tests. The project is a `.blawx`
export or the YAML of an example project (Django fixtures: `blawx.ruledoc`,
`blawx.workspace`, `blawx.blawxtest`), alone or zipped. It writes a Logical
English program in the **Act's own words**, each rule citing its section,
with the project's tests as scenarios whose expected answers are **Blawx's
own** (its reasoner, run), plus cases written from each rule and answered by
Blawx the same way; a view of the Act; the ledger; and in `sources/` the
project file, the Act's text (`<id>.md`, which the program cites) and Blawx's
licence. There is no way back to Blawx.

**Which Blawx.** Version 1, the open-source release (MIT licence, Copyright
(c) 2022 Lexpedite Legal Technologies Ltd.), at v1.6.22-alpha. The hosted
service at `app.blawx.dev` is a later version (Blawx 2 and 3), and the
translator does not read its projects.

It uses the shared migration machinery of LE2 (`le_writer.pl`,
`le_migration.pl`; `docs/dev/migration.md`); outside this folder, the only
Blawx-specific code is the translator's row in `../le_importers.pl`.

## What it needs

- SWI-Prolog and this checkout of LE2: enough to translate.
- For the expected answers: Blawx v1.6.22-alpha's reasoner files
  (`fetch_sources.sh` downloads them into `.cache/`, which git ignores),
  Python 3 with PyYAML, and the s(CASP) pack (`pack_install(scasp)`), which
  may be later than the one a Blawx installation has. Without them a twin
  gets its scenarios' facts but no expected answers, and a second note says
  which is missing. `runs/` keeps the answers to Blawx's own examples, so a
  rebuild of those needs Python only when a project changes.

## The files

| File | What it does |
|---|---|
| `fetch_sources.sh` | Blawx v1.6.22-alpha (MIT, commit `3de892f6`, 18 October 2023, its last release) into `.cache/` |
| `blawx_reader.pl` | A project → the Act's text, each section's s(CASP) clauses with their comments, the tests; section ids → locators (`section 34(1)(b)(i)`) and constants (`section_34_1_b_i`) |
| `blawx_twin.pl` | Project → migration: templates, rules, defeats, facts, constraints, residue, the tests as scenarios, a view, the ledger; `build_twin/4` writes a twin directory |
| `blawx_cases.pl` | Cases written from the rules: each rule met, each near miss, each defeat (the satisfaction analysis of the Miniscript twins) |
| `oracle.py` | Blawx's reasoner, run: the assembly of `run_test` in Blawx's `reasoner.py` (its preamble, `passthrough.py`, `ldap.py`, `dates.py`, `aggregates.py`, `events.py`; every section's encoding with the `% BLAWX CHECK DUPLICATES` lines de-duplicated; the test) under `library(scasp)`, with the clock fixed |
| `runs/` | The oracle's answers (tests, generated cases) |
| `build.pl` | Builds the 15 twins into `examples/migration/blawx/<project>/` |
| `blawx_import.pl` | The File ▸ Open adapter (LE2's `le_import.pl` registry, `../le_importers.pl`): a `.blawx` export or example YAML (alone or zipped) → its twin |
| `test_blawx.pl` | plunit: the reader, the wording, the defeats, every twin passing, the import adapter |
| `results.py` | The results table below, from the built twins and their ledgers |

## How to run

From the root of the LE2 checkout:

```sh
migration/blawx/fetch_sources.sh
./myswipl.sh -q migration/blawx/build.pl              # all 15 twins
./myswipl.sh -q migration/blawx/build.pl -- bird      # one
./myswipl.sh -q -g run_tests -t halt migration/blawx/test_blawx.pl
python3 migration/blawx/oracle.py <project.yaml> --all   # Blawx's answers to its tests
```

The twins run in LE2's core example suite (`testing/run_tests.sh le`).

## The mapping

| Blawx generates | The twin says |
|---|---|
| `blawx_category(C)`, `#pred C(X) :: '@(X) is a C'` | `*a thing* is a C` (the category itself as the place's type when it types an attribute: `*a test* is a test`) |
| `blawx_attribute(Cat, A, Type)`, `blawx_relationship(R, T1, ...)` with their `#pred` | a template in the `#pred`'s words, places typed by `Cat`/`Type`, in the order of the sentence (not of Blawx's arguments); Blawx's possessive `@(X) 's facial hair is …` → `the facial hair of *a person* is …`; a type word before its own place dropped (`business @(X)` → `*a business*`) |
| `according_to(S, P, Xs) :- Body` | a rule concluding P, labelled after the section and cited: `rule section_4 with provenance the Rock Paper Scissors Act at section 4:` |
| `holds(S, P, Xs) :- according_to(S, P, Xs)` and `P(Xs) :- holds(S, P, Xs)` (and their `% BLAWX CHECK DUPLICATES` copies) | nothing: Blawx's plumbing, collapsed into the rules |
| `holds(S, P, Xs) :- according_to(...), not blawx_defeated(S, P, Xs)` with `blawx_defeated(S, P, Xs) :- holds(S2, P2, Ys)` | the rule's guard: `and it is not the case that <P2> under section_S2` |
| `holds(S, P, Xs)` or `according_to(S, P, Xs)` read by a rule, a defeat, a fact or a test | a template of its own: `*a thing* can fly under *a provision*`, concluded by S's rule, with a rule linking it to the plain conclusion (`% What section 4 concludes holds.`) |
| `-P(Xs)` (classical negation) | P's opposite form (`; opposite: *a thing* cannot fly`; `is` → `is not`, `can` → `cannot`, `applies` → `does not apply`) |
| facts in a section | facts citing it (`rock beats scissors, as stated in the … Act at section 3(a)`) |
| `#abducible p(...)` in a section | `; unknown` (the writer's form of `; assumable`) |
| `false :- Body` | an integrity constraint, `it must not be true that …` (`docs/user/reference/language.md` §3.3): as in s(CASP), a case whose facts meet it is inconsistent and answers nothing. Until 15 September 2026 it was a query `denial_1` that every scenario expected to have no answer |
| `blawx_diseq`, `blawx_comparison`, `date_compare`, `duration_compare`, `#>=` … | comparisons |
| `date_add(A, duration(K), B)` | `lib/temporal`'s `B is the period "P30D" after A` (a date) or `… after the moment A` (a moment); `… before …` when B is known and A is not |
| `date_add(A, D, B)` with D unknown, then `duration_compare(D, lte, duration(K))` | `C is the period "PT72H" after the moment A and B is not later than the moment C` (`lt`: `is before`; `gte`, `gt`: their negations) |
| `date_add(A, time(0), B)` | `A is equal to B` |
| `date(T)`, `datetime(T)`, `duration(T)` | T is seconds since 1970, as Blawx stores them: a date is an LE date (`2000-01-01`), a date and time a moment of `lib/temporal` in Blawx's zone, UTC-7 (`"2000-01-01T00:00"`), a length of time the ISO form (`"P30D"`, `"PT72H"`; in days from a week). Until 12 December 2026 the twins wrote the numbers |
| `blawx_today`, `blawx_now` | a fact of the day the twin was built (the oracle uses the same clock), approximated |
| `blawx_as_of`, `blawx_during`, `blawx_not_interrupted` per predicate | left out (the temporal boilerplate; nothing in a project reads it; the ledger counts it) |
| `blawx_becomes`, `blawx_initially`, `blawx_ultimately` and their rules | one residue block per section: a value events change is an LPS fluent, or `lib/temporal`'s periods |
| `findall` with Blawx's list predicates | residue |
| a call to a predicate Blawx's reasoner does not define (`datetime_add`, `not_after` in the OAS Act) | residue, saying that the rule never applies in Blawx |
| a rule needing its own conclusion (`business(X) :- business(X), …`) | left out: it adds nothing in the least model or the stable models, and a Prolog reading would loop |
| a test's facts, `?- query.` | a scenario and a query; the expected answer is Blawx's answer (`?- not G.` → `G` expects no answer when Blawx proves `not G`) |
| a template the verifier would report undefined, unused or unread, because the source is so or because the clauses that use it are residue | the ledger's Note column says which (`template_notes/7`: read or defined only by residue blocks, facts nothing reads, a declaration never used; a reading found by hand is a `hand_template_note/3`, the Bird Act's "except for pingu") |
| an input (a template no rule concludes) | `; undefined`, and a line of the view's "facts about the case", unless it is `#abducible`, which the view leaves to the result's unknowns |
| a test's `#abducible`s, a symbolic answer | the expected answer kept as a pending comment (Blawx's answers are hypotheses) |

### Defeasibility (`overrules`)

Three projects use Blawx's defeasibility layer: the New Bird Act (section 3
defeats 2; 4 and 5 defeat 3), the OAS Act (section 4(1) defeats 3(1)) and
Rule 34 of the Legal Profession Rules (17 defeats between paragraphs (1)–(6)).
In every case the overriding sections conclude **different** things
(`flies` against `-flies`, `may_accept` against `must_not_accept`,
`may_be_paid` against its negation), never alternative values of one
conclusion. So `otherwise` (alternatives of one conclusion) does not apply,
and no priority construct is needed: Blawx's own layer is written as plain LE
rules. A defeasible rule carries its defeaters' failure as its guard, and a
defeater's conclusion is held per section (the user guide shows the Bird
Act's rules beside Blawx's code). On this corpus the defeat graphs are
acyclic, so the negation as failure is stratified and the Prolog target
answers as Blawx does. A cycle of defeats would need the s(CASP) target; none
occurs.

## How it is checked

Two sources of expected answers, both answered by Blawx's reasoner as
`oracle.py` runs it (Blawx's server is not started, and the blocks are not
compiled again):

- **the projects' own tests** (41). Most of them state no facts (they are
  the scenario editor's starting points), so they check little beyond
  "nothing without facts";
- **cases written from the rules** (`blawx_cases.pl`): for each rule, a case
  meeting every positive condition (individuals named after their types,
  `person_a`; numbers at the boundary of their comparisons), each near miss
  (one fact left out; one comparison missed by one), and for a defeasible
  rule the case with each defeater's own case added. Capped at 10 per rule
  and 90 per project.

**Result.** The answers in `runs/` were computed on 14–15 September 2026 with
version 1.1.4 of the s(CASP) pack; the ledgers are dated 15 and 23 September
2026, and LE2's example suite passed every twin on 7 December 2026
(`testSuiteCoreStatus.txt`). The 41 tests and 167 generated cases (208
scenarios) carry 184 expected answers: **163, all of which the twins meet**,
and 21 kept as pending comments, each with its reason (19 where Blawx's
answer depends on assuming facts the case does not state: 3 abductive tests
and 16 cases of Rule 34; 1 symbolic answer, in the OAS Act; 1 depending on
the list aggregate's residue). The other 24 scenarios carry none: the OAS
Act's 10 tests that query `according_to/2` end in an error in Blawx, the Life
Act's 2 tests query `blawx_during`, which the twin does not have, one test
asks nothing (Wills Tutorial), and 11 of Rule 34's cases ran past the
oracle's time limit. On 8 December 2026 the Mortality Act's twin was rebuilt
and was identical to the published one but for the ledger's date, and
`oracle.py` with s(CASP) pack 2.0.2 gave the same answer to its test.

| Project | Rules | Blawx tests | Generated cases | Expected answers | Pending | Pass / fail | Ledger (enc/approx/residue) |
|---|---|---|---|---|---|---|---|
| `beard_tax` | 5 | 1 | 12 | 13 | 0 | 13 / 0 | 17/0/0 |
| `bird` | 6 | 4 | 13 | 17 | 0 | 17 / 0 | 25/0/0 |
| `covid_test` | 1 | 3 | 0 | 3 | 0 | 3 / 0 | 18/0/0 |
| `life_act` | 0 | 2 | 0 | 0 | 0 | 0 / 0 | 5/0/5 |
| `list_demo` | 0 | 1 | 0 | 0 | 1 | 0 / 0 | 6/0/1 |
| `logical_constraints` | 0 | 1 | 0 | 1 | 0 | 1 / 0 | 9/0/0 |
| `mortality` | 1 | 1 | 1 | 2 | 0 | 2 / 0 | 7/0/0 |
| `net30` | 1 | 1 | 0 | 1 | 0 | 1 / 0 | 7/0/0 |
| `numerical_constraints` | 3 | 1 | 11 | 11 | 1 | 11 / 0 | 11/1/0 |
| `oasa` | 13 | 16 | 15 | 20 | 1 | 20 / 0 | 58/11/5 |
| `r34` | 42 | 1 | 90 | 64 | 16 | 64 / 0 | 142/1/2 |
| `rps` | 1 | 3 | 9 | 11 | 1 | 11 / 0 | 19/1/0 |
| `siblings` | 2 | 4 | 7 | 10 | 1 | 10 / 0 | 13/1/0 |
| `wills` | 2 | 1 | 9 | 10 | 0 | 10 / 0 | 10/0/0 |
| `wills_tutorial` | 0 | 1 | 0 | 0 | 0 | 0 / 0 | 3/0/0 |
| **total** | 77 | 41 | 167 | 163 | 21 | 163 / 0 | |

"Rules" counts the Act's rules as written (not the rules linking a section's
conclusion to the plain one). The Covid Test and Net 30 rules compute with
dates (`date_add`), which the case generator does not solve, so their only
expected answers are the projects' own tests; the Life Act and the Lists
Demonstration have none that can be active (events and list aggregates are
residue), and the Logical Constraints' one test is the inconsistency itself
(no answer, in Blawx and in the twin). Every twin loads without errors and
runs in the core example suite in about three seconds altogether.

**Known defects (found 8 December 2026).**

- `r34.le` has two scenarios named `case_20_with_sec_34__subsec_2_section`:
  `blawx_cases.pl` wrote the same case id twice (`runs/r34.cases.json` has it
  twice too).
- 12 of Rule 34's 90 generated cases end with "Time limit exceeded" in
  `runs/r34.cases.json`. Eleven of them carry no expected answer, but
  `case_20_without_fact_2` carries a pending `expects answers []` whose
  reason says that Blawx's answer needs an assumption: the reason should be
  the time limit.
- The ledger line for the temporal boilerplate appended the count of
  unparsable clauses to its note ("… reads them0"); `boilerplate_ledger/2`
  was fixed on 8 December 2026, and the published ledgers keep the old note
  until the twins are rebuilt.

**Which s(CASP) Blawx runs.** Blawx 1.6.22-alpha's Dockerfile installs the
pack from the master branch of SWI-Prolog/sCASP when the image is built, so
a Blawx installation has whatever s(CASP) was current then; nothing is
pinned. The oracle reassembles Blawx's program and runs it on the pack
installed here (September 2026: the pack reporting s(CASP) 1.1.4; 8 December
2026: pack 2.0.2, whose default implementation still reports 1.1.4).
Besides the version, it differs from Blawx in two ways: the clock is fixed,
and generated cases add facts.

**Dates.** A date block is converted to seconds in the author's browser at
local midnight (`new Date(y, m-1, d)` in `scasp_generator.js`); a date the
reasoner writes uses the server's zone (`TIME_ZONE = 'MST'` in
`blawx/settings.py`). The example projects' dates are Mountain midnights
(946710000 = 2000-01-01T07:00Z).

**`#abducible` in a project.** Rule 34 declares two abducibles in its root
section (`associated_with/2`, `associated_with_a_business/2`): these become
`; unknown` templates. Rock Paper Scissors, Siblings and Numerical
Constraints declare abducibles in a test's encoding (the assumptions of the
test): those tests' expected answers are pending.

## Findings about the example projects

These are about the fifteen example files as v1.6.22-alpha ships them. The
translator reads the s(CASP) text that each file stores (`scasp_encoding`);
it does not compile the blocks again. Blawx's CHANGELOG says, at
v1.6.12-alpha, that after a change of the code generator a user may need to
open each section and save it again, so a stored encoding can be older than
the release. For example, v1.6.22-alpha's generator (`scasp_generator.js`)
writes no call of `datetime_add/3` or `not_after/2`, which the OAS Act's
stored encoding calls.

- **The Bird Act's "except for pingu" does not take effect.** Section 5
  reads "…, except for pingu" (a span of the text); Blawx encodes the span
  as `holds(sec_5__span_pingu_section, -blawx_applies, sec_5_section, pingu)`
  and section 5's applicability as `blawx_applies(sec_5_section, A) :- not
  -blawx_applies(sec_5_section, A)`, but nothing derives `-blawx_applies`
  from the span's `holds`, so section 5 applies to pingu and pingu with a
  jetpack flies. The test `pingu_with_jetpack_cant_fly` says in its comment
  that it expects the opposite; Blawx's reasoner (and so the twin, which
  follows the code) answers that pingu can fly. The twin's fact
  `section_5 does not apply to pingu under section_5_pingu` is one no rule
  reads (the verifier says so), and `section_5 does not apply to …` is an
  opposite form nothing concludes.
- **A circular rule empties a predicate in s(CASP).** Rule 34's section
  9(a) has `according_to(sec_34__subsec_9__para_a_section, business, B) :-
  business(B), B \= practicing_as_a_lawyer` (its author's comment: "This is
  hopelessly circular, but it is what the law says"). With it in the
  program, `library(scasp)` 1.1.4 proves nothing to be a business, not
  `widget_sales`, stated as a fact in the Act's root, so every rule reading
  `business` fails in Blawx; without it, the stated businesses are
  businesses. This is the pack's behaviour on Blawx's assembled program, not
the stable model semantics, under which the stated businesses stay
businesses; Blawx's interface was not run to confirm it shows the same. The
rule adds nothing in the least model or the stable models,
  so the twin leaves it out (the ledger says so), and the generated cases are
  answered by Blawx's program without it (`runs/r34.cases.json`'s flag
  `--drop-circular`; the ledger says that too). A small program with the
  same loop (`b(x). b(X) :- b(X), X \= y.`) answers `x`; the loop through
  Blawx's `holds`/`according_to` layer does not.
- **s(CASP) merges constants ending in `_<digits>`.** In `library(scasp)`
  (the 2026 pack), an atom such as `x_1` comes back as `x`: `p(x_1)`
  answers `p(x)`, and `x_1 \= x_2` fails. The generated cases name their
  individuals `person_a`, `person_b` for that reason.
- **OAS Act, v1.6.22:** the rules of section 3(1)(b)(i), (b)(ii) and
  (c)(ii) call `datetime_add/3` and `not_after/2` and compare with
  `date(1977,7,1)`, none of which the release's reasoner defines (its date
  predicates take seconds): those rules never apply in Blawx. Ten of the
  project's sixteen tests query `according_to/2`, which is not defined
  either, and end in an error in Blawx; they carry no expected answer.
- **The Logical Constraints example** is inconsistent by design (sections
  2 and 4 give Bob two ages, section 3 forbids it): s(CASP) has no model, so
  Blawx answers nothing to any query. The twin states section 3 as an
  integrity constraint, so it answers nothing too, and the explanation of the
  empty answer is the constraint and the proof of its conditions.
- **Four stored clauses do not parse.** Two are in the temporal boilerplate
  (Rock Paper Scissors: `-throwA,B,C),…`) and are left out with it; two are
  the rules of Rule 34's paragraphs (4) and (5), whose "no law-related
  service" condition came out as `not service(S)provides(BE,S)law_related(S)`.
  s(CASP) skips a clause that does not parse, so in Blawx those paragraphs
  never let a practitioner accept an appointment; the twin keeps them
  verbatim as residue blocks that say so, and its answers, like Blawx's, are
  those of the Act without them.
- **A date written `datetime(2000,1,5,0,0,0)`** (the Covid Test's `old_test`)
  is not a number to Blawx's date predicates, so the rule fails on it; the
  twin keeps it as text, and fails the same way.

## What is not translated

Residue, with the source kept verbatim: the event calculus of the Life Act
(its two tests query `blawx_during`, which the twin does not have: no
expected answer), Blawx's list aggregates (Lists Demonstration), the OAS
Act's date rules and Rule 34's two broken clauses (these never apply in
Blawx, so the expected answers reading them stand). Not read at all: Blawx's
scenario-editor data (`fact_scenario` JSON, empty in all fifteen examples),
its interview ("bot") and its Akoma Ntoso output (the Act's text is cited as
markdown, sections as locators).

Two decisions of the translation: the templates are Blawx's `#pred`
sentences, kept with LE's possessive, sentence-ordered places, and citations
written with underscores (`s3_1_a`) because LE splits a word at a parenthesis
or a hyphen; and dates stay numbers of seconds (Blawx's representation),
because converting would change every value in the scenarios and Blawx's
dates are instants (7:00 UTC for a Mountain midnight), not days.

## Licences

`oracle.py` copies two functions of Blawx's `blawx/reasoner.py`
(`get_variables`, `simplify_rule`), and the loop of its `assemble` follows
that of `run_test`; `runs/` holds the answers to the queries of Blawx's
examples. Blawx's MIT licence is in [`BLAWX_LICENSE`](BLAWX_LICENSE), copied
unchanged from Blawx's `LICENSE`, and beside each project file in the twins
(`sources/BLAWX_LICENSE`), where it covers the project and the twin made from
it.

## History

- 14 September 2026: the translator and the first build of the fifteen
  twins; 15 September, the findings of a review applied by translator changes
  and a rebuild. Integrity constraints replaced the `denial_1` query that day,
  and the Logical Constraints test stopped being pending.
- 23 September 2026: inputs that are `#abducible` left out of the view's
  "facts about the case" (the view listed them, and the verifier reported
  them); twins rebuilt after the writer stopped using constructs outside core
  Logical English.
- November 2026: the translator published as open source in
  `migration/blawx/`.
- **9 December 2026** (MigrationsRenewalPlan, wave A). Each rule's citation
  quotes the first line of its section of the Act (`confer`, 88 of the 95
  rules; a heading or a line with Blawx's span markup quotes nothing), and a
  locator with punctuation is written in quotes (`at "section 3(1)(a)"`).
  `build.pl` reads Blawx's answers kept in `runs/` when the reasoner cannot
  run here (`cached_run/3`): a rebuild without the oracle had written twins
  with no expected answers. 163 of 163.

