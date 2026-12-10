# s(CASP) and Prolog → Logical English

*Kind: developer document · Audience: developers of the s(CASP) and Prolog translator · Status: current (checked 2026-12-08)*

*Copyright Miguel Calejo · Apache License 2.0 · published "as is": the tests pass on the versions named below, and there is no promise to follow later versions of the other system. The translators' overview is [`../README.md`](../README.md).*

The user guide is [`docs/user/integrations/scasp.md`](../../docs/user/integrations/scasp.md):
it has a complete example (`abdbirds`), the mapping and the results. This
README is for someone who wants to run, check or change the code.

## What it reads and writes

It reads s(CASP) programs and plain Prolog (`.pl`, `.scasp`, `.lp`), and in
particular **LE1's own s(CASP) translations**, the nearest thing to an
LE1 → LE2 migration corpus. It writes a twin: a Logical English program, its
ledger, and the source in `sources/`, with the source's `?-` queries and
LE1's scenarios as scenarios whose expected answers are **s(CASP)'s own
answers on the source**.

The reading itself is in LE2's core: `le_writer:prolog_file_to_ir/3`, which is
LE's s(CASP) target read backwards (`docs/dev/migration.md` §5, "Reading
s(CASP)", and `docs/user/reference/scasp.md` §14). This folder adds what a
*source file* says around its program (LE1's scenarios, queries, metadata),
the oracle, the ledger's notes and the twins. There is no exporter: LE2
itself writes a program as s(CASP) (`../../le_scasp.pl`, **See s(CASP)** in
the editor). Blawx, which generates s(CASP), has its own translator in
`../blawx/`.

## What it needs

- SWI-Prolog and this checkout of LE2.
- The s(CASP) pack, `library(scasp)` (`pack_install(scasp)`), for the
  expected answers. Without it a twin is still written, and each expected
  answer is kept as a pending comment, "s(CASP) did not answer on the source".
- For the corpus, the pack's own `test/` folder (found through
  `library(scasp)`; `SCASP_TEST_DIR` overrides).

## The files

| File | What it does |
|---|---|
| `scasp_source.pl` | Reads a source: its terms with their lines and variable names (s(CASP)'s operators), the statements s(CASP) does not read or only clingo means (kept with their text), LE1's scenarios (`/* Scenario x … % */`, commented out, or live between `/* Scenario x */` and `/* % */`), its `?-` queries; LE1's metadata (`source_lang/1`) is left out |
| `scasp_twin.pl` | The migration: the core reader's IR, the scenarios with their rules, the expected answers from s(CASP) on the source, LE1's dates and `is_days_after/3`, the ledger |
| `corpus.pl`, `build.pl` | The corpus (the pack's `test/le_programs` and four classics of `test/all_programs`) and the build into `examples/migration/scasp/` |
| `scasp_import.pl` | The File ▸ Open adapter for `.pl`, `.scasp`, `.lp` (LE2's `le_import.pl` registry, `../le_importers.pl`) |
| `test_scasp.pl` | plunit: the source reader, the oracle, every twin, the adapter |

## How to run

From the root of LE2, with the s(CASP) pack installed:

```sh
./myswipl.sh -q migration/scasp/build.pl                    # the corpus
./myswipl.sh -q migration/scasp/build.pl -- some.pl other.pl
./myswipl.sh -q -g run_tests -t halt migration/scasp/test_scasp.pl
./myswipl.sh -q -g "consult('testing/scasp_roundtrip.pl')" -g "scasp_roundtrip:main" -t halt   # the way back
```

## The mapping

The user guide has the mapping table. The core reader: `#pred` wording →
templates (`@(X:type)` names the place; an unannotated predicate's place
takes the type of an annotated place its variable fills in the same clause);
`-p` → p's opposite form; `#abducible` → `; unknown`; a denial (`:- B.` or
`false :- B.`) → an integrity constraint, `it must not be true that …`
(`docs/user/reference/language.md` §3.3); `#>`… → comparisons; `?-` →
queries; `is_a/2` → LE's own form; `[H|T]` patterns → residue. Until
15 September 2026 a denial became a query `denial_<n>` that every scenario
expected to have no answer; it is a constraint now. This translator adds:

| Source | Twin |
|---|---|
| an LE1 scenario (either form) | a scenario; its rules are rules of the scenario |
| each `?-` query | a query, asked in every scenario |
| the expected answers | s(CASP)'s own answers on the source plus the scenario (`library(scasp)`, in a process of its own); a constraint answer, or an adjudicated one, is pending with its reason |
| LE1's Unix-time dates (`1633737600.0` in a `date` place) | dates (`2021-10-09`) |
| LE1's `is_days_after/3` (called, never defined) | LE2's `*a date* is *a number* days after *a date*`; the oracle gives the source LE1's meaning (86,400 s a day), unless the program defines it itself (`obligation`) |
| a program's own `forall/2` (by double negation through `wrong/2` and `once/1`) | LE's universal; the oracle runs the source's universals as a counterexample search (Lloyd–Topor), since s(CASP) has neither Prolog's `forall/2` nor `call/1` |
| a predicate the source declares `dynamic` and gives no clause, that its rules or queries read | a scenario element (`; undefined`): the data a scenario supplies, as LE1 meant by declaring it dynamic |
| what the source leaves (a predicate read and defined nowhere, an LE1 built-in s(CASP) lacks such as `has_as_head_before/3`, a declaration never used, facts nothing reads, a fact with a variable, rules not stratified, a predicate defined only by a scenario's rule) | as in the source, and said in the ledger's Note column (`source_diagnostics/6`), so that every verifier warning left on a twin is explained there; a reading found by hand is a `hand_note/3` (the nested `that` sentences of `obligation`, which LE2's parser reads the wrong way round) |
| a clingo-only statement (choice rule `{a;b}.`, disjunctive head `a ; b.`) or one that does not read (`1 { … } 1`, `#count`, `1..n`, `:~ … [w@p]`, `#const`) | a residue block `not_scasp_<n>` with its text and line (`scasp_source.pl` keeps them as `'$not_scasp'(Kind, Text, Line)`); expected answers reaching what its head names are pending, and all of them when it names nothing |

## How it is checked

**The oracle** is s(CASP) itself: the source, with each scenario's facts,
run by `library(scasp)` in a separate process. The twins were built with a
pack that reports itself as s(CASP) 1.1.4 (`scasp_version/1` in
`prolog/scasp/options.pl`); their ledgers are dated 23 September 2026. The
pack installed here on 8 December 2026 is a checkout of 2 December
(`VERSION` 2.0.2, with the new implementation `sscasp` beside the old); its
default implementation still reports 1.1.4. On it, `app/scasp.pl -s0
abdbirds.pl` gives the same three answers as the twin's three worlds under
LE's s(CASP) engine: a check of today's pack, not of a newer engine. LE2's
example suite runs every twin; the figures are from its run of 7 December
2026 (`testSuiteCoreStatus.txt`).

| Twin | Source | Expected answers passing | Pending | Ledger (enc/approx/residue) |
|---|---|---|---|---|
| `citizenshiptrust` | LE1 | 4 | 0 | 20/0/0 |
| `criminaljustice` | LE1 | 2 | 0 | 26/0/0 |
| `family_le` | LE1 | 1 | 0 | 5/0/0 |
| `impossibleancestor` | LE1 (a rule in a scenario) | 2 | 0 | 9/0/0 |
| `isdapermissioncorrected` | LE1 (sentences as values) | 1 | 0 | 13/0/0 |
| `itispermittedthat` | LE1 | 1 | 0 | 13/0/0 |
| `list` | LE1 (own forall, list patterns) | 1 | 0 | 12/0/1 |
| `loanwithcure` | LE1 (dates) | 0 | 1 (adjudicated) | 16/0/0 |
| `minicontract` | LE1 | 1 | 0 | 11/0/0 |
| `obligation` | LE1 (its own date arithmetic) | 0 | 1 (a constraint answer) | 21/0/0 |
| `simplerps` | LE1 | 1 | 0 | 8/0/0 |
| `subset` | LE1 (own forall) | 2 | 0 | 8/0/0 |
| `turingcomplete` | LE1 | 1 | 0 | 16/0/0 |
| `birds` | s(CASP) classic (classical negation) | 1 | 0 | 16/0/0 |
| `family` | s(CASP) classic | 1 | 0 | 29/0/0 |
| `classic_negation_inconstistent` | s(CASP) classic | 1 | 0 | 2/0/0 |
| `abdbirds` | s(CASP) classic (abducibles) | 1 | 0 | 8/0/0 |

21 of 21 expected answers reproduce s(CASP)'s answers on the sources, in 15
programs; two more are pending with their reasons. `escrow-scasp.jump` and
`bec_theory.incl` of `le_programs` are not Prolog files and are not in the
corpus.

**The adjudication (`loanwithcure`).** The source calls `is_days_after/3` and
does not define it, so s(CASP) ran the source with the oracle's definition.
With it, s(CASP) answers that the borrower defaults on 2016-06-06, yet the
program's own cure rule holds on that date (payment on 2016-06-05, notice on
2016-06-06: `cures_the_failure_of_on_or_before(the_borrower, obligation2, …06-06)`
succeeds when asked alone), so by the program's rules the default's
not-cured condition fails. The likely cause is the pack's constructive
negation over the anonymous variable in `is_that/2`: a reading made here by
hand, and this repository records no report of it to the s(CASP) authors.
The twin gives no default. The expected answer is kept, pending, with that
reason; the twin is never the oracle.

**`abdbirds` and conditional negation.** On 21 November 2026 (commit
`2fb5c367`, conditional negation in `reasoner.pl`) LE's Prolog engine began
to list the assumption behind `it is not the case that tweety flies` among
the answer's unknowns. The published twin was edited by hand in that commit:
its expected answer gained `and any unknowns` and a comment. The translator
was not changed, so a rebuild (checked 8 December 2026) writes the
expectation without `and any unknowns`, and the twin's own fidelity check
then fails (0 of 1). Until the translator writes `and any unknowns` for an
answer that s(CASP) reached by abduction, do not rebuild `abdbirds`.
`docs/dev/migration.md` uses this pair as its walk-through.

**The way back.** `testing/scasp_roundtrip.pl` writes every program of LE2's
core examples as s(CASP) (`le_scasp`), reads it back with
`prolog_file_to_ir/3`, writes it as Logical English and as s(CASP) again, and
compares the two s(CASP) programs: clauses, abducibles, the constraints that
link opposite forms, and `#pred` wordings, up to variable names. A program
the target refuses is skipped. Recorded results: 83 of 88 the same on
14 September 2026, 87 of 93 on 15 September (after the `\=` and refusal
fixes below), and 84 of 88 on 16 September (`docs/user/reference/scasp.md`
§14, which lists the four differences); the records do not say why the
totals differ. The corpus is now 1,663 programs (`corpus/1`, 8 December 2026);
a run over it takes about three hours on one core, at about eight programs a
minute, and a partial run that day gave 190 the same, 29 different and 155
skipped among the first 374. A run over the 335 core example programs only
(the `lpsPlus/` tree left out), file by file, on 8 December 2026 with s(CASP)
2.0.2: 199 refused by the target, 136 written as s(CASP), of which 119 came back
the same, 15 different (not yet analysed) and 2 stopped with an error in the
check (`regulatory/customs/apparel_cbp.le`, `heldout_cbp_2.le`). `corpus/1`
should leave the `lpsPlus/` tree out, as the core suite does.

**The engine a twin declares.** The core reader writes `the target language
is: scasp.` when the source has abducibles, classical negation or denials.
Since 8 December 2026 `twin_migration/3` also declares `scasp` when
`negation_cycles/2` finds predicates that depend on one another through
negation (the program is not stratified), so that the editor answers such a
twin with s(CASP) by default. The scenarios are still checked by LE's Prolog
engine. Of the published twins only `family` changed (its `test1`/`test2`/
`test3` cycle); it was rebuilt, and passes under both engines.
`test_scasp.pl` passed all 25 tests before and after the change.

**Not reproduced.** `docs/user/reference/scasp.md` says that s(CASP) 1.1.4
answers unsoundly a constraint with `\=` over open variables together with
abducibles; this folder has no program that shows it, and the guide no
longer repeats it.

## What is not translated

List patterns (`[H|T]`) and the statements of other answer set programming
dialects become residue blocks, as in the mapping above. The user guide says
what a reader finds in their place.

## Licences

The corpus is the s(CASP) pack's tests (https://github.com/SWI-Prolog/sCASP,
Apache License 2.0, copyright 2019 Joaquin Arias), copied unchanged into each
twin's `sources/`; the twins are under Apache-2.0 too.

## History

**What building this found in LE2 core (fixed there), September 2026.**

- The s(CASP) target wrote universals as Prolog's `forall/2`, which s(CASP)
  rejects; opposite forms as separate predicates with vacuous constraints
  instead of classical negation; scenario elements as abducibles; and LE's
  own records (the ontology record, flip expectations, services) into the
  unit as facts. All four now follow `docs/user/reference/scasp.md` §4. Since
  15 September 2026 a non-numeric `is different from` is s(CASP)'s `\=`, and
  a program with a construct s(CASP) cannot lower is refused rather than
  emitted with `true` in its place.
- Query answers showed a sentence-valued argument as a Prolog term
  (`designates_that('Alice', occurs_at(…))`); they show its words now.
- Expected answers wrote quoted text in quotes (`”article_7_(_3_)”`), which
  never matched LE's answers; text is written bare in answers now.
- A scenario's rule could not be passed to `le_migration` as a source test
  line (`rule(H, B)` now is).
- The naive wording: propositional predicates (`rain`) failed; a
  third-person verb (`flies`) is `*a thing* flies`, not `is a flies`; a
  one-letter variable name says nothing (`*a thing*`, not `*a x*`); the
  reader writes in the program's language whatever the process's is.

**Later.** 15 September 2026: denials became integrity constraints. 23
September 2026: `dynamic` predicates without clauses became scenario
elements (before, the verifier reported each one undefined); the twins were
rebuilt. November 2026: the translator was published in `migration/scasp/`;
`abdbirds` was edited by hand for conditional negation (above). 8 December
2026: a program that is not stratified declares `scasp`; `family` rebuilt.
- **10 December 2026** (MigrationsRenewalPlan §8, review 1 S1). A clause
  that takes a list apart (`[H|T]`) is no longer residue for a Prolog
  target: each pattern is lib/lists' sentence `the list is an item
  followed by a rest`, before the goals (it is `L = [H|T]`, the head
  unification of Prolog), and the twin includes `lists`, copied beside it
  by `write_migration`. For the `scasp` target the clause stays residue
  (s(CASP) does not read `lists.pl`). The twin `list` waits for a rebuild
  on a machine with `library(scasp)`.

