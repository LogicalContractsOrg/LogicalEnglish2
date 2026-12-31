# s(CASP) on Logical English

*Kind: reference · Audience: users, developers · Status: current (2026-09-16)*

Logical English 2 can run the **same program** with either of two reasoning engines
(the software that calculates the answers):

- The default **Prolog** engine, which works backwards from the question through the
  rules (SLDNF resolution), under the control of our own interpreter written in
  Prolog, `reasoner.pl`.
- An **s(CASP)** engine. s(CASP) is a goal-directed form of Answer Set Programming:
  it also starts from the question, and calculates the part of a stable model that
  the answer needs (facts that agree with each other and make the answer true).
  `library(scasp)` provides it, and Logical English runs the library inside its own
  process rather than calling a separate program.

This document describes how the s(CASP) support works now and how to use it. For the
reasons behind the design and the list of work packages, see its companion,
[`sCASP_plan.md`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/docs/project/plans/sCASP_plan.md). The engine support is all in
**`le_scasp.pl`**; the operations that pass a question from the editor to the engine,
and the answer back, are in `le_api.pl`; the screens are in `editor/`.

> **Why two engines?** Prolog is fast, calculates totals and counts over many facts,
> and handles `prolog` goals and large collections of facts, so it stays the default.
> s(CASP) adds four things that Logical English's Prolog engine does not do well:
>
> - s(CASP) can answer **with a condition instead of a value**, for example *any
>   amount over 25000*.
> - s(CASP) can find **several stable models**: several possible worlds in which the
>   answer is true.
> - s(CASP) can calculate **what must be true** for the answer to be true
>   (abduction).
> - s(CASP) **proves a negative statement**, where Prolog only fails to find the
>   positive one, so the s(CASP) answer has a real proof of *why* something fails.
>
> s(CASP) also gives correct answers for programs whose rules make a loop through a
> negation (non-stratified programs), on which Prolog can run without end or give an
> incorrect answer.

---

## Contents

- [1. Choosing the engine](#1-choosing-the-engine)
- [2. Architecture](#2-architecture)
  - [Runner (Mode A)](#runner-mode-a)
- [3. Traceability — click-to-source](#3-traceability--click-to-source)
- [4. LE construct → s(CASP) mapping](#4-le-construct--scasp-mapping)
  - [Constraints are relational, not functional](#constraints-are-relational-not-functional)
  - [DNF clause-splitting](#dnf-clause-splitting)
- [5. Answers: constraints, multiple models, abduction](#5-answers-constraints-multiple-models-abduction)
  - [Constraint / symbolic answers (§5b)](#constraint--symbolic-answers-5b)
  - [Multiple models — "possible worlds" (§5a)](#multiple-models--possible-worlds-5a)
  - [Abduction — assumption sets (§5c)](#abduction--assumption-sets-5c)
- [6. Explanations](#6-explanations)
- [7. Negation: De Morgan normalisation](#7-negation-de-morgan-normalisation)
- [8. Unsupported constructs → issues (errors)](#8-unsupported-constructs--issues-errors)
- [9. Stratification check (verifier)](#9-stratification-check-verifier)
- [10. Testing](#10-testing)
- [11. Guidance: which engine, when](#11-guidance-which-engine-when)
- [12. Current status and known limitations](#12-current-status-and-known-limitations)
  - [Forward compatibility (browser)](#forward-compatibility-browser)
- [13. Code map](#13-code-map)
- [14. Reading s(CASP) back](#14-reading-scasp-back)

---

## 1. Choosing the engine

Three things select the engine. When they disagree, each item in this list takes
priority over the item before it:

1. **The program.** The first sentence of a program can name the engine it was
   written for: `the target language is: prolog.` or
   `the target language is: scasp.` (other languages have their own words, for
   example `a linguagem alvo é: scasp.`). The server reads that sentence and keeps
   the result as `kb_target_language/2`, which the editor uses to **preselect** the
   engine in its engine menu (`editor/src/client.ts`, `res.target`).
2. **The engine menu in the editor.** The Query tab has a menu with Prolog and
   s(CASP). The editor keeps the selection in the web address as `?engine=scasp`, so
   a link sent to someone else opens the same program, scenario, query and engine.
   Once you have selected an engine, the program's declaration no longer changes
   that selection (`engineUserSet`).
3. **The setting that shows or hides the engine menu** (Misc menu). Because most
   Logical English programs are for Prolog, the editor can hide the menu for them.
   The setting has two choices: "Always show engine choice" and "Show engine choice
   only for non-Prolog". The editor reads the program text to find which engine it
   declares (`detectTargetLanguage`, `editor/src/i18n.ts`), so the menu shows or
   stays hidden without asking the server first.

When s(CASP) is selected, the editor asks the server for `scaspQuery` instead of the
usual `answer`. The "See s(CASP)" button, next to "See PROLOG", asks for `getScasp`,
which shows the s(CASP) program that Logical English wrote from yours.

**Availability.** s(CASP) is an optional SWI-Prolog pack, and
`le_scasp_available/0` is true only when `library(scasp)` is installed. Without the
pack nothing crashes: each way into the engine stops cleanly with the problem
`scasp_engine_not_installed`, in the reader's language. A query gives that message
as its answer, and See s(CASP) shows it in a dialog box. The ready-made SWI-Prolog
image, `swipl:latest`, does not contain the pack, so the `Dockerfile` installs it
with `pack_install(scasp)`.

---

## 2. Architecture

The two engines are **two children of the same loaded knowledge base** (KB), the
program as the system keeps it in memory. The system writes each engine's program
from that knowledge base, and neither engine passes data to the other:

```
                LE source (.le)
                      │  existing parser
              loaded KB module (clauses + le_dict + le_source_info)
                     ╱                         ╲
         existing Prolog                    le_scasp.pl emitter
          reasoner.pl                     (lower_body / lower_leaf)
              │                                    │
          solve/8                        s(CASP) program text
              │                                    │  consult into a fresh unit
       proof term (success/failure)      scasp(Unit:Goal,[model,tree])
              │                                    │
      postprocess_why → JSON            le_scasp_tree_json (normaliser)
                     ╲                         ╱
                      common explanation-tree JSON
                              │
              existing explanation UI (+ model tabs, constraint answers)
```

The system does **not** give the Prolog code to s(CASP). That code uses `is/2`,
calculates totals and counts with `findall`, and has places where our own
interpreter controls the run, none of which s(CASP) can run. So `le_scasp.pl` writes
a new s(CASP) program from the loaded rules.

The body of a Logical English rule is a tree built from `and/2`, `or/2`, `not/1` and
`le_at/3`, which wraps a condition and records where in the document it came from.
The single conditions at the ends of the tree are its leaves. `le_scasp.pl` removes
each `le_at` wrapper, translates the `and`, `or` and `not`, and changes each leaf into
s(CASP) (§4).

### Runner (Mode A)

`le_scasp_query/6` writes the new program, with the scenario's facts, into a
temporary file that starts with `:- use_module(library(scasp)).`. It then loads the
file and calls `scasp(Unit:Goal, [model(Model), tree(Tree)])`, asking for one stable
model after another. Three points matter:

- **Mode A only.** The rules go into a module as usual clauses. They do *not* go into
  `begin_scasp/end_scasp` units, because `scasp/2` cannot query a program in such a
  unit. The system writes the `#pred`, `#abducible` and opposite directives together
  with the clauses, and `library(scasp)` picks up and records each of them when the
  file loads.
- **The system names the question's variables before the search starts**
  (`name_bindings/3`), because s(CASP) binds the variables in place; `findnsols/4`
  then copies each answer out.
- **The search has a time limit and a size limit.** By default,
  `call_with_time_limit/2` stops it after ten seconds, and `findnsols(Max, …)`
  collects at most 25 models. When the time runs out, the reply is the
  `scasp_timeout` problem, with the results found until then.

---

## 3. Traceability — click-to-source

The system writes each step of an s(CASP) proof tree as a Logical English (LE)
sentence and, when possible, records the part of the document the step came from, so
that clicking the step highlights the rule or the template, as in a Prolog
explanation. `kb_pred_source/4` attaches those parts **for one whole conclusion at a
time**: the head of the rule that defines the conclusion or, if there is none, the
place where its template is declared (from `le_source_info/4`).
`le_kbs:item_to_instance/3` and `canonical_string/2` write each step's sentence, so a
step reads as the English of the program.

---

## 4. LE construct → s(CASP) mapping

`lower_body/5` and `lower_leaf/3` translate each construct:

| LE construct | s(CASP) lowering |
|---|---|
| Rule `H if B` | `H :- B.` (The system changes an `or`, written `;`, in the body into separate rules; see the subsection below.) |
| `and` / `or` | `,` / `;` — then the system changes each `;` into separate clauses |
| `it is not the case that G`, `unless C` | `not G` (negation as failure: the condition is false when the system cannot prove it). De Morgan's laws move the negation inwards (§7) |
| `; opposite: T` | classical negation `-p(…)`, which states the opposite directly. The system writes each rule, fact and condition of the opposite form as `-p(…)`, and its words as `#pred -p(…) :: '…'`. The global constraint `false :- p(X), -p(X).` connects the two, because nothing can be both (`opposite_map/2`, `to_classical/2`, `opposite_constraints/2`) |
| `; assumable` / `; unknown` | `#abducible p(…).` Each model comes back with the set of facts that it had to assume (`abducible_directive/2`). The system cannot assume an element of a scenario (`; undefined`) |
| `it must not be true that …`, or `it is not the case that …` as a sentence of the knowledge base ([language.md](language.md) §3.3) | the global constraint `false :- Conditions.` (`kb_constraint_clauses/2`). Each model, and so each set of assumed facts, must obey the constraint. The Prolog reasoner does the same consistency test on the facts that it assumes (`reasoner:consistent_assumptions/4`) |
| `for all cases in which C it is the case that G` | the negation of a helper rule that searches for a counter-example (the Lloyd–Topor transformation): `not le_forall_K(Shared)` together with `le_forall_K(Shared) :- C, not G.` The helper is necessary because the `forall/2` of s(CASP) can use only one variable at a time, and s(CASP) has no `call/1` |
| The `is_a/2` clauses of the ontology section | clauses of the unit, the same as all other clauses |
| Decision tables, service conditions, `according to` in a rule, `the minimum/maximum of`, a sentence used as a condition (`… is the case`), a condition with no template | one reported problem for each, because the system cannot translate them (§8). The system never puts a Logical English record into the output without a translation |
| Each user template | a `#pred` directive with the Logical English sentence, which marks the slots with `@` and gives their types (`pred_directive/2`). It controls s(CASP)'s `--human` output, and is a second check on the sentences that we write ourselves |
| Comparisons `>`, `>=`, `<`, `=<` | **CLP(ℚ) constraints** `#>`, `#>=`, `#<`, `#=<`: lasting requirements on a number, not tests of a known number |
| Equality / assignment (`is`, `=`) on numbers | `#=`, also a permanent requirement. Between things that are not numbers, usual `=` |
| Arithmetic `+ - * /` etc. | not calculated: it stays inside `#=` as a requirement on the numbers, never `is/2` |
| `is in` (list membership) | `member/2`, which s(CASP) runs constructively, so it also works under a negation, and in a universal statement whose element is not known yet |
| Scenario facts | clauses in the unit, with all values filled in |
| Scenario rules (`a thing belongs to a set if the thing is in the set`, in a scenario) | translated in the same way as the rules of the program, and added to the unit for that scenario only. Before September 2026, the system copied these rules untranslated, so their conditions named nothing that s(CASP) knew, and the rule was never true |
| A query (`which person is happy and the person is rich`, a custom query) | translated as a rule body (`le_scasp_query_goal/6`) into the clauses of a helper, `le_query(Vars)`, whose arguments are the query's variables. The system then asks s(CASP) about the helper; the explanation shows the query's conditions, not the helper. Before the helper existed, a query of more than one condition went to s(CASP) as Logical English's `and/2`, which the unit does not define (`existence_error: scasp_predicate …:and/2`). The helper also prevents an error for a query about a predicate with no clause in the unit (no rule and no fact in this scenario): the query then has no answer, as in Prolog |
| Where a document is published, where its text is (`… is published at …`, `the text of … is at …`) | not written: these are records that the explanation's citations read, not clauses of the program |

### Constraints are relational, not functional

This is the most important translation decision.
`an amount is greater than 25000` becomes `Amount #> 25000`, a requirement that the
amount must obey, not a test on a known amount. Because the requirement stands on
its own, the system can answer a query **with no scenario**, and the answer comes
back *as a condition on the amount*, not as a number (§5).

### DNF clause-splitting

s(CASP) does not allow `;/2`, the *or*, in the body of a clause, so `body_to_dnf/2`
distributes each `;` over the `,` around it: it multiplies each *or* out over the
*and*s, giving one clause for each combination of conditions. It uses only
`append/3` for this, never `findall`, because `findall` copies the terms, and a copy
breaks the link between a variable in the head and the same variable in the body, so
the answers would come back unbound. The system prints each resulting clause as one
unit, so the variables in its head and body still agree.

---

## 5. Answers: constraints, multiple models, abduction

A Prolog answer fills each variable of the question with a specific value. An
s(CASP) answer can say more, so the answers pane has three more functions.

### Constraint / symbolic answers (§5b)

When the answer still has a variable **with no value**, `le_scasp_symbolic_goal/4`
reads the arithmetic requirements that s(CASP) attached to it (through
`copy_term/3`), changes each comparison into English (`greater than`,
`less than or equal to`, and others), and names the value with **the noun that the
template gives for that slot's type**. For example, take this program:

```
a claim of an amount is covered if the amount is greater than 25000.
```

Ask `a claim of which amount is covered`, with no scenario. The answer is:

> *a claim of **any amount greater than 25000** is covered*

The result has `symbolic: true` and a list of `constraints`. Such an answer lets a
user ask *"under what conditions would this hold?"* and get a direct answer.

### Multiple models — "possible worlds" (§5a)

One query can give several stable models, each with its own values for the
variables, its own set of true facts and its own justification. s(CASP) gives a
model for **each combination of true and false values of the assumable facts that
the proof did not need**, so the same "possible world" can come back many times. The
server therefore does three things:

1. It makes one result for each model (`scasp_answers_json/3`).
2. It **deletes the duplicates**. Two results are the same when they have the same
   answer sentence and the same set of assumptions, in any sequence
   (`scasp_dedup_results/2`).
3. It gives numbers to the remaining results, from one upwards, as `modelIndex` of
   `modelCount` (`number_results/4`).

The editor labels each remaining card **"world *i* of *n*"**
(`explanation-view.ts`); on the `/executive` page the label is "possible worlds".
Legal reasoning usually has only one model, and then the editor hides the label, so
the screen is the same as before.

### Abduction — assumption sets (§5c)

To make the query true, a model may have had to **assume** some of the assumable
facts. `le_scasp_assumptions/3` walks the justification tree, collecting each fully
bound `abduced` or `assume` atom and skipping the part of the tree that s(CASP)
keeps for its own internal checks; it then removes duplicates and writes the
assumptions in Logical English. They reach the editor by the **same `unknowns`
route** that the Prolog engine uses for the facts it assumes, so the amber "?" marker
and its tooltip show them with no change to the editor. Assumptions answer the
question *"what would have to be true for X to hold?"*. For example,
`examples/moreExamples/language/abduction/loan_approval.le` has four worlds, each
with its own set of assumptions.

---

## 6. Explanations

s(CASP) gives its justification as a tree of the form `Node-Children`, where each
`Node` is `goal_origin(Atom,Ref)`, sometimes wrapped in one of
`assume/abduced/chs/proved/not/-`. `le_scasp_tree_json/4` changes that tree into the
**same shape of explanation tree** that the screens already read, in JSON
(JavaScript Object Notation, a plain-text format for data):
`{type, literal, children[, start, end, naf, assumed, classicalNegation]}`. That
shape describes how to show an explanation, not how it was proved, so the whole
existing explanation display works unchanged:

- the colours and the tooltips,
- the opening and closing of a step,
- the numbering of nested steps,
- the folding of a sub-explanation that occurs again,
- the Explanation Drill and Copy as Mermaid,
- a click on a step to go to the sentence that it came from.

`node_atom_status/4` and `apply_flags/3` change the state of a node into what the
display shows:

| s(CASP) node | JSON `type` | flag |
|---|---|---|
| plain atom, `proved` | `success` | — |
| `not A` (constructive negation) | `failure` | `naf: true` |
| `-A` (classical negation) | `failure` | `classicalNegation: true` |
| `assume(A)` / `abduced(A)` | `unknown` | `assumed: true` (amber) |
| internal `o_nmr_check` / `o_chk_*` | *deleted* | — |

**A negative statement is proved, not merely missing.** In Prolog, when `\+ G` is
true, all that is known is that the system could not find `G`, and the explanation
shows a red "could not be proven" leaf. s(CASP) *proves* `not G`, with rules it
makes for the negative case, so the tree has a real proof of why `G` fails, one rule
at a time (the `naf` nodes), which explains a failure much better. The Prolog
preference "Detailed failure explanations (per-rule nodes)" tries to come close.

**Trace is only for Prolog.** When s(CASP) is the engine, the editor disables the
step-by-step Trace button (`editor/src/client.ts`), because the justification tree
replaces a trace.

---

## 7. Negation: De Morgan normalisation

In the body of an s(CASP) rule, a negation must have the form **`not <literal>`
only**: `not` can stand in front of a single condition and nothing more, so s(CASP)
rejects `not (a ; b)`, `not (a , b)` and `not not a`. Logical English, however, lets
you use `and` and `or` freely in `it is not the case that …`, so
`demorgan_negate/2`, called by `lower_body(not(G))`, moves the negation inwards until
it stands in front of single conditions:

- `not (A or B)` → `not A and not B`
- `not (A and B)` → `not A or not B` (then DNF removes the `;`, §4)

Under negation as failure this rewriting keeps the meaning. **A negation of a
negation**, however, cannot be stated in this version of s(CASP). The translation
raises `le_scasp_untranslatable(scasp_double_negation)`, which `emit_rules/4` catches,
so the user is told exactly what the problem is instead of meeting a crash. The
problem blocks the program: the s(CASP) engine does not accept it (§8), and it runs
with Prolog only.

`run_models_recover/3` adds a safety net: if s(CASP) still raises a
`permission_error` or a `determinism_error` during the run, it changes the error into
an `unsupported_construct` problem, so the user reads what went wrong instead of an
internal failure (an HTTP 500).

---

## 8. Unsupported constructs → issues (errors)

When a Logical English construct has no equivalent in s(CASP), the translation does
**not** fail silently: it reports `le_scasp_issue(Kind, RuleID, Message)`, where
`RuleID` names the rule that contains the construct. The system **does not accept** a
program with such a construct:

- "See s(CASP)" shows no program, only the list of problems, each with its line.
- The s(CASP) engine does not run the program. (`scaspQuery` answers with an error
  that has the same list.)

The refusal is deliberate. In the text the translation keeps for its own use,
`le_scasp_program_text/3` puts `true` in place of a condition it could not
translate, which makes the rule apply in more cases, so that text would mean
something other than the Logical English.

`le_scasp_check/3` makes the list of problems, and `le_scasp_blocking_issue/1` says
which of them stop a program: all of them except the three problems of the engine
itself (the pack is not installed, the time runs out, the engine rejects a construct
during the run). The exporters to other systems refuse programs in the same way
(`docs/dev/migration.md`, "Exporting: the check before the text"). **All messages
come from the translation dictionaries** (`i18n/messages.csv`, the keys `scasp_*`),
never from the code, so each reaches the reader in the language in use; the code
that answers a request calls `ensure_kb_language/1` first, so the message's language
matches the program's.

| LE construct | Issue key | Handling |
|---|---|---|
| Totals, counts and similar (`sum/count/… of each`) | `scasp_aggregate` | not accepted — use the Prolog engine |
| `prolog <goal>` / `.pl` resources | `scasp_prolog_goal` | not accepted (Prolog only) |
| `for all cases …` (universal) | `scasp_universal` | not accepted (the system translates the usual universal statement with the Lloyd-Topor transformation) |
| Date arithmetic (`… days after …`) | `scasp_date_arithmetic` | not accepted |
| `is known` | `scasp_unsupported_known` | not accepted |
| double negation | `scasp_double_negation` | not accepted: s(CASP) cannot state it (§7) |
| `the minimum/maximum of` | `scasp_min_max` | not accepted |
| Decision tables | `scasp_decision_table` | not accepted |
| Service conditions (semantic comparisons, §17.6 of the language reference) | `scasp_service` | not accepted |
| `according to` in a rule (source-scoped proof) | `scasp_scoped_proof` | not accepted |
| a sentence used as a condition (`… is the case`) | `scasp_meta_call` | not accepted |
| a condition with no template | `scasp_missing_template` | not accepted |
| all other rules that the system cannot translate | `scasp_untranslatable_rule` | not accepted |
| query timeout | `scasp_timeout` | the system gives the answers that it found |
| a construct that the translation did not change (the `and/2` of Logical English, `le_flip/2`, a built-in condition in a comparison, a sentence with no template written as a fact, …) in a rule, a fact or a query | `scasp_leftover_construct` | not accepted: `leftover_in_clauses/2` examines each translated clause, so nothing that belongs to Logical English is left for s(CASP) to call. If such a construct slips through that check, the run reports the same problem, not an error |
| an illegal construct that stays | `scasp_unsupported_construct` | for example, an "or" that the translation could not change into separate clauses |
| pack absent | `scasp_engine_not_installed` | you cannot use the engine |

The system changes an `is different from` between two things that are not numbers
into s(CASP)'s `X \= Y`, which states directly that they differ.

> **Warning about s(CASP) 1.1.4:** When the system can assume facts, a global
> constraint that uses `\=` and still has an unbound variable can give an incorrect
> answer, because a model can assume the very thing the constraint prohibits. A
> constraint with all values filled in gives correct answers.

All of these messages give the same advice: *"run this query with the Prolog
engine"*. The two engines complement each other rather than compete.

---

## 9. Stratification check (verifier)

A program **makes a loop through negation**, and is non-stratified, when a conclusion
depends on its own negation through a chain of rules. The two engines differ on such
programs: Prolog can run without end or give an incorrect answer, but s(CASP)
calculates the stable model.

`le_scasp_stratification/2`, called by `verify/2`, maps which conclusion depends on
which, marks each dependency as positive (`pos`) or negative (`neg`), and searches
for a loop through at least one negative step (one `not`). The editor then shows a
warning with the `non_stratified_desc` message, in the reader's language: *"…{name} depend on one another through negation. The Prolog engine may loop
or give unsound answers — consider running this query with the s(CASP) engine."*

---

## 10. Testing

- **Prolog unit tests:** `testing/test_scasp.pl` tests the translation, the use of De
  Morgan's laws (`or_positive_dnf_expands`, `or_under_negation_demorgan`,
  `double_negation_reports_issue`) and the translated messages
  (`issue_message_localized`). The same file has a **comparison test**, which runs
  the citizenship program on both engines and checks that both agree with the
  answers recorded in its `expects answers`.
- **End-to-end tests of the editor:** `editor/tests/scasp-engine.spec.ts` tests these
  items:
  - the engine menu,
  - the selection of the engine in advance from the declaration of the program,
  - an answer that is a condition instead of a value,
  - the "world *i* of *n*" cards when there are several models,
  - the disabled Trace button with s(CASP).
- **The same run on both engines** is the main quality check (plan §7): the same
  program, scenario and query, answered twice. A difference between the two answers
  is either a fault in the translation or a real difference in meaning, which comes
  from a non-stratified program; the real differences are exactly those that the
  stratification warning shows.

Demo files:

| File | Feature |
|---|---|
| `examples/moreExamples/language/scasp/dual_engine_demo.le` | loop through negation — Prolog gives no answer, s(CASP) finds the stable model |
| `examples/moreExamples/language/scasp/clp_coverage.le` | §5b, an answer that is a condition instead of a value |
| `examples/moreExamples/language/abduction/sunglasses.le` | §5c, a set of assumptions |
| `examples/moreExamples/language/abduction/loan_approval.le` | several models — 4 possible worlds, each world with its own assumptions |

---

## 11. Guidance: which engine, when

- **Prolog** (the default, and much faster): programs with no loop through negation,
  totals and counts, `prolog` goals, large collections of facts, and arithmetic on
  dates.
- **s(CASP)**: programs with a loop through negation, exact arithmetic and answers
  that are conditions, the question "what must be assumed?" (abduction), and rules
  whose variables have too many possible values to list. Also use s(CASP) when the
  *quality of the explanation of a failure* is the most important thing.

The stratification check gives the same advice as a hint in the editor; the choice
is yours.

---

## 12. Current status and known limitations

Work packages 1 to 7 of the plan are complete, with the tests of §10. What remains
are small improvements, none of which stops you from working:

- **There is no "Both" view yet** to show the two engines' answers side by side;
  the comparison exists only as the test that runs both.
- **A number in a condition is not formatted** with a thousands separator or the
  reader's local grouping (`25000`, not `25,000`).
- **A step points to a whole conclusion, not to one condition**
  (`kb_pred_source/4`): clicking a step highlights the head of the rule that defines
  it, or the template, not the exact condition. s(CASP)'s
  `assert_scasp_source_reference/3` could make this more precise.

### Forward compatibility (browser)

Both engines are SWI-Prolog libraries, and SWI-Prolog's s(CASP) is written in pure
Prolog, so the whole design can move unchanged to `swipl-wasm`, which runs
SWI-Prolog in a web browser. There, the engine menu would select which library
answers, on the reader's computer, and the part that reads Logical English would run
in the same copy of Prolog. `le_scasp_query/6` needs nothing that only a server can
give except the temporary file it loads; in the browser it would load the program
from memory.

---

## 13. Code map

| Concern | Location |
|---|---|
| Write the s(CASP) program: `#pred`, `#abducible`, opposites, De Morgan's laws, the CLP constraints, multiply out the `or`s | `le_scasp.pl` — `le_scasp_program_text/3`, `lower_body/5`, `lower_leaf/3`, `demorgan_negate/2`, `body_to_dnf/2` |
| Run a query (Mode A, the time limit, collect the models) | `le_scasp.pl` — `le_scasp_query/6`, `load_scasp_unit/4`, `run_models/6` |
| Change the justification into the form of the display | `le_scasp.pl` — `le_scasp_tree_json/4`, `node_json/3`, `node_atom_status/4` |
| Answers that are a condition instead of a value | `le_scasp.pl` — `le_scasp_symbolic_goal/4` |
| The sets of assumed facts | `le_scasp.pl` — `le_scasp_assumptions/3` |
| Search for loops through negation | `le_scasp.pl` — `le_scasp_stratification/2`; called from `le_verifier.pl` |
| The operations `getScasp` and `scaspQuery`, removing duplicate models and numbering the rest | `le_api.pl` — `handle_get_scasp/2`, `handle_scasp_query/2`, `scasp_dedup_results/2` |
| The sentence that declares the target language | `le_grammar.pl`, `le_kbs.pl` — `kb_target_language/2` |
| The engine menu, "See s(CASP)", the disabled Trace button, the world label | `editor/src/client.ts`, `editor/src/explanation-view.ts`, `editor/src/i18n.ts` |
| The words of the problems, in all languages | `i18n/messages.csv` — `scasp_*`, `non_stratified_desc` |
| Tests | `testing/test_scasp.pl`, `editor/tests/scasp-engine.spec.ts` |

## 14. Reading s(CASP) back

`le_writer:prolog_file_to_ir/3` reads an s(CASP) program back into Logical English,
the same translation in reverse. Each part of the s(CASP) program gives something
back:

- `#pred` gives the templates again, and `@(X:type)` names each slot in a template.
- `-p` gives the opposite form again.
- `#abducible` gives the `; unknown` addition again.
- A `le_forall_K` helper gives the universal statement again.
- `#>`, `#=` and the other symbols give the comparisons and the assignments again.
- A denial gives a query for which the scenarios expect no answer (convention N1).
- `?-` gives a query again.

`testing/scasp_roundtrip.pl` checks the two directions together: it takes the
example programs, and changes each from Logical English to s(CASP), back to Logical
English, and to s(CASP) again. A program counts as the same when both s(CASP)
programs have the same clauses, assumable facts, constraints on opposite forms and
`#pred` words, up to the names of the variables.

On 8 December 2026, with s(CASP) 2.0.2 and SWI-Prolog 10.1.12, the check took the 335
programs of the core example trees (the `lpsPlus/` tree left out). The target
refused 199 of them, because they use a construct with no s(CASP) form (§8), and
wrote the other 136. Of those 136, 119 came back as the same s(CASP) program, 15 came
back different, and 2 (`regulatory/customs/apparel_cbp.le` and
`regulatory/customs/heldout_cbp_2.le`) stopped with an error in the check itself.
The 15 differences have not yet been analysed.

The earlier figure, of 16 September 2026, was 84 of the 88 programs that the target
could then write. The four programs that came back different were these:

- a program with two templates that share a predicate but give its slots different
  types;
- a program with an empty universal statement;
- a program with an unknown that is only partly filled in;
- the ontology-rule case that `le_writer_roundtrip.pl` also leaves out.

(One more program was broken on purpose, with a sentence that has no template written
as a fact; that program is now refused, §8.)

Building the check found four faults in this target, all since repaired:

- Universal statements were written as Prolog's `forall/2`, which s(CASP) rejects.
- Opposite forms were written as separate predicates, with constraints that had no
  effect, instead of as `-p`.
- Elements of a scenario were made assumable.
- Logical English's own records (the ontology record, the flip expectations, the
  services) were written into the program as facts, and so, until 16 September 2026,
  were a document's addresses (`le_text_at/2`, `le_published_at/2`).

The constraints on the opposite forms now name their variables:
`false :- p(A), -p(A).`, not `_126456`.
