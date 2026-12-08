# Axiom RuleSpec and Logical English

*Kind: migration guide · Audience: authors of RuleSpec modules and developers of the Axiom rules engine · Status: current (checked 2026-12-08)*

This guide is for authors and developers who know the Axiom Foundation's
RuleSpec format: modules, rule records of each `kind`, dated `versions`,
derived relations and the companion `.test.yaml`. The translator reads a
module, with every module it imports, and writes one Logical English (LE)
program, its *twin*: each rule record becomes a rule or a fact that cites
the rule's `source`, and each test case becomes a *scenario*, the facts of
one case with the outputs the test expects. An exporter writes an LE program
back as a RuleSpec module whose test cases the Axiom engine runs. The words
*twin*, *ledger*, *residue block* and *pending answer* are defined in [the
ideas you will meet](index.md#the-ideas-you-will-meet); what the translator
leaves out is in [What is not translated](#what-is-not-translated).

## Contents

- [At a glance](#at-a-glance)
- [A small example](#a-small-example)
- [Try it](#try-it)
- [How RuleSpec maps to Logical English](#how-rulespec-maps-to-logical-english)
  - [Parameters and dated versions](#parameters-and-dated-versions)
  - [Derived rules](#derived-rules)
  - [Derived relations](#derived-relations)
- [Differences in meaning](#differences-in-meaning)
- [What is not translated](#what-is-not-translated)
- [Back to RuleSpec](#back-to-rulespec)
- [How the translation was checked](#how-the-translation-was-checked)
- [The published twins](#the-published-twins)
- [See also](#see-also)

## At a glance

| | |
|---|---|
| Reads | a RuleSpec module (a `.yaml` file whose first key is `format: rulespec/v1`), alone or in a zip file with the modules it imports, laid out as in `rulespec-us` (`us/statutes/7/2014/e/2.yaml`) or side by side; the companion `.test.yaml` when it is there |
| Writes | one LE program for the module and its imports, each imported module's rules under a comment that names its provision; the module files unchanged in `sources/`; a ledger of what each rule record became |
| Back to RuleSpec | **File ▸ Export to Another System… ▸ Axiom RuleSpec**: one module, with the program's scenarios as its test cases |
| Needs | nothing outside Logical English 2. The checks used the Axiom engine (`axiom-rules-engine`, commit `e9757b4` of 5 October 2026), built from source |
| Checked against | the Axiom engine, on the modules' own test files |
| Result | 40 twins of `rulespec-us` modules: all 788 expected answers agree, 22 more are pending; 38 of the 40 twins, written back, pass all their test cases on the engine (October and 1 December 2026). See [How the translation was checked](#how-the-translation-was-checked) |
| Twins | `examples/migration/rulespec/`: `snap/`, `ctc/`, `eitc/`, `ssi/`, `medicaid/` |
| Licence of the twins | CC BY 4.0, the licence of `rulespec-us` |

## A small example

Module `us:statutes/7/2014/e/2/B` of `rulespec-us` holds one parameter, the
20 percent earned income deduction of the Supplemental Nutrition Assistance
Program (SNAP):

<!-- from: examples/migration/rulespec/snap/sources/us/statutes/7/2014/e/2/B.yaml -->
```yaml
format: rulespec/v1
module:
  proof_validation:
    required: true
  source_verification:
    corpus_citation_path: us/statute/7/2014
  summary: |-
    Except as provided in subparagraph (C), a household with earned income shall be allowed a deduction of 20 percent of all earned income.
  deferred_outputs:
    - output: us:statutes/7/2014/e/2/B#snap_earned_income_deduction
      reason: Subparagraph (B) makes the deduction amount subject to the same-section exception in subparagraph (C), but no copied RuleSpec source for 7 USC 2014(e)(2)(C) is available in this workspace to compute the adjusted earned-income base faithfully.
      source_values:
        - us:statutes/7/2014/e/2/B#snap_earned_income_deduction_rate
rules:
  - name: snap_earned_income_deduction_rate
    kind: parameter
    dtype: Rate
    source: 7 USC 2014(e)(2)(B)
    metadata:
      proof:
        atoms:
          - path: versions[0].formula
            kind: parameter
            source:
              corpus_citation_path: us/statute/7/2014
              excerpt: "20 percent of all earned income"
    versions:
      - effective_from: '2008-10-01'
        formula: |-
          0.20
```

Its test file has one case:

<!-- from: examples/migration/rulespec/snap/sources/us/statutes/7/2014/e/2/B.test.yaml -->
```yaml
- name: earned_income_deduction_rate_is_twenty_percent
  period: 2026-01
  input: {}
  output:
    us:statutes/7/2014/e/2/B#snap_earned_income_deduction_rate: 0.2
```

The twin, without its first twelve lines (a header comment and a
disclaimer):

<!-- from: examples/migration/rulespec/snap/us_statutes_7_2014_e_2_b.le lines 13-36 -->
```le
the target language is: prolog.

the templates are:
    the calculation date is *a date*; scenario element.
    the snap earned income deduction rate is *a rate*.

the knowledge base us_statutes_7_2014_e_2_b includes:


% 7 U.S.C. 2014(e)(2)(B) — us:statutes/7/2014/e/2/B
the text of "7 USC 2014(e)(2)(B)" is at "sources/us/statutes/7/2014/e/2/B.yaml".

rule snap_earned_income_deduction_rate with provenance "7 USC 2014(e)(2)(B)":
the snap earned income deduction rate is 0.2 if
    the calculation date is a date D
    and 2008-10-01 <= D.

scenario earned_income_deduction_rate_is_twenty_percent is, as stated in "sources/us/statutes/7/2014/e/2/B.test.yaml" at case 1:
    household_1 is a household.
    the calculation date is 2026-01-01.
    q_snap_earned_income_deduction_rate expects answers ["the snap earned income deduction rate is 0.2"].

query q_snap_earned_income_deduction_rate is:
    the snap earned income deduction rate is which rate.
```

What the translator made of each part:

1. The rule's `name` became the words of a *template*, the sentence pattern
   of LE (`the snap earned income deduction rate is *a rate*`), and its
   `dtype`, `Rate`, the type of the value's place. `the calculation date`
   is a template of every twin that has dated versions, and the scenarios
   state it.
2. The parameter's only version starts on 1 October 2008, so its value is a
   rule, labelled with the rule's `name`, that holds when the calculation
   date is on or after that day (see [Parameters and dated
   versions](#parameters-and-dated-versions)). The rule cites the `source`
   field, and `the text of "7 USC 2014(e)(2)(B)"` points at the module's
   original in `sources/`, which the editor opens from an explanation.
3. The `module` block and the rule's `metadata` are not translated: the
   engine does not execute them either. The `deferred_outputs` entry is
   therefore not in the twin.
4. The test case became a scenario that cites the test file and the case's
   position in it. `period: 2026-01` became the calculation date
   2026-01-01, the period's start (`period_start`), and the output became an
   expected answer of the query `q_snap_earned_income_deduction_rate`, named
   after the rule. The case names no entity and no output belongs to one, so
   the scenario names the default subject, `household_1`.

The query `q_snap_earned_income_deduction_rate` on scenario
`earned_income_deduction_rate_is_twenty_percent` answers *the snap earned
income deduction rate is 0.2*. Its explanation, in outline (the editor shows
the same steps as a tree):

```
the snap earned income deduction rate is 0.2       (rule snap_earned_income_deduction_rate, 7 USC 2014(e)(2)(B))
    the calculation date is 2026-01-01, as stated in "sources/us/statutes/7/2014/e/2/B.test.yaml" at case 1
    2008-10-01 is before or equal to 2026-01-01
```

The module `us:statutes/7/2014/e/2` imports this parameter and computes the
deduction from it; its two derived rules are in [Derived
rules](#derived-rules).

## Try it

On the hosted service the translators are available to every signed-in
visitor (see [the sign-in](index.md#the-ideas-you-will-meet)). The editor is
at `https://le2.logicalcontracts.com/editor/index.html`.

To run the example above:

1. Open
   [`https://le2.logicalcontracts.com/editor/index.html?example=migration/rulespec/snap/us_statutes_7_2014_e_2_b`](https://le2.logicalcontracts.com/editor/index.html?example=migration/rulespec/snap/us_statutes_7_2014_e_2_b),
   or select **File ▸ Open example from server…** in the editor and choose
   `migration/rulespec/snap/us_statutes_7_2014_e_2_b`.
2. In the **Query** tab, select the scenario
   `earned_income_deduction_rate_is_twenty_percent` and the query
   `q_snap_earned_income_deduction_rate` (see [Running
   queries](../guide/editor.md#running-queries)).
3. Click **Query**. The answer is *the snap earned income deduction rate is
   0.2*.
4. Click the answer to see its explanation.
5. Select **File ▸ Show the Original…** to see the module next to the twin.

To translate a module of your own:

1. Select **File ▸ Open…** (or **File ▸ Import from Another System…**).
2. Select the module's `.yaml` file. For its test cases, or for the modules
   it imports, select a zip file that holds them all.
3. Read the note that the editor shows with the program. For the module
   above it reads "us:statutes/7/2014/e/2/B (1 module(s)): 1 ledger elements
   encoded, 0 approximated, 0 residue; 0 writer errors; the test file's
   cases: 1 pass, 0 fail, 0 errors."
4. Query and explain as above.

An import that the zip file does not hold is looked for in the copy of
`rulespec-us` that the translator was built on, when that copy is installed.
An import found in neither place is named in the note, and the names it
would have defined become inputs, which the scenarios state. The Axiom
engine is not run on a file you open: the expected answers are those of the
test file.

On your own installation, the scenarios of a twin run from the command line
in the root of the repository:

```sh
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/rulespec/snap/us_statutes_7_2014_e_2_b.le', R), print_test_result(R), halt."
```

## How RuleSpec maps to Logical English

The table follows the rule kinds of the format reference, then the formula
language and the test file.

| RuleSpec | Logical English | Note |
|---|---|---|
| a module and its `imports` | one program; each imported module's rules under a comment naming its provision, imports first | the engine merges the modules into one namespace, and so does the twin: a name defined in two modules keeps the first module's rule (an approximated ledger row) |
| `kind: parameter`, a number | a fact, or one rule per dated version: `the snap earned income deduction rate is 0.2 if the calculation date is …` | see [Parameters and dated versions](#parameters-and-dated-versions) |
| `kind: parameter` with `indexed_by` and `values` | one fact per row, `the snap maximum allotment table for 3 is 785`; with dated versions, one fact per row and version, and a rule that reads the row in force | a formula's `table[expr]` is a condition on the row at that index |
| `kind: parameter` whose formula is an expression (`1 / 2`) | a rule | the engine also lowers such a parameter as a derived value |
| `kind: derived`, a value | a rule concluding `the <name> of *a household* is *an amount*` | the noun from `entity`; the value's type from `dtype`: `Money` an amount, `Rate` a rate, a count a number |
| `kind: derived`, `dtype: Judgment` | a rule concluding a sentence: `*a household* is snap eligible`, `the snap net income of *a household* exceeds poverty line` | a verb in the name starts the predicate |
| a name that no rule declares | an input: a template marked `scenario element`, whose facts the scenario states | a Boolean input is a sentence, stated when it holds |
| the names a formula reads | the rule's conditions, each name read once: `the snap net income of the household is an amount N` | |
| `+ - * /`, `max`, `min`, `floor`, `ceil` | LE arithmetic, `the maximum of A and B is N`, `floor()`, `ceiling()` | |
| `if … else …`, `elif` | a cascade of `otherwise`; inside arithmetic, a cascade of its own that binds the value | |
| `match x:` with `_ =>` | the same cascade, comparing `x` with each pattern | without `_`, the cascade has no last branch: see [Differences in meaning](#differences-in-meaning) |
| `and`, `or`, `not` in judgment position | conditions in disjunctive normal form: each alternative a rule of its own (`rule …_1`, `…_2`), each `not` pushed inward to a comparison or a sentence | past 12 alternatives, nested |
| `exactly_one(a, b, c)` | the alternatives written out: `a` and not `b` and not `c`, and so on | |
| `a == b` of two Boolean values or judgments | both hold, or neither | |
| `kind: data_relation` with `arguments: [Person, Household]` | a two-place sentence, `*a person* is a member of *a household*` | without `arguments`, the two entities come from the rules that aggregate over the relation |
| `kind: derived_relation` | a rule concluding a two-place sentence | see [Derived relations](#derived-relations) |
| `kind: source_relation` | not executed: the citation stays in `sources/` | |
| `len`, `sum`, `count_where`, `sum_where` over a relation | `the count of each person such that …`, `the sum of each amount such that …` | |
| `period_start`, `period_end` | `the calculation date`, `the calculation period ends on *a date*` | inputs; the scenario states the calculation date, the start of the test case's `period` |
| `rounding:` on a currency output | no rounding; the ledger marks the rule approximated | see [What is not translated](#what-is-not-translated) |
| `source` | the rule's provenance; a quoted part after the citation becomes a `confer`: `with provenance "7 USC 2017(a)", confer "8 percent"` | `period`, `unit` and `metadata` are not read |
| a test case | a scenario citing the test file and the case's position; `input` as facts; a relation's items as related things (`person_1`, `person_2`) with their own facts; each `output` an expected answer of the query `q_<name>` | an output `not_holds` is a query that expects no answer |

### Parameters and dated versions

Every version of a rule is a rule of the twin, guarded by the calculation
date: on or after its `effective_from`, and before the next version's
`effective_from` or, when the version has one, on or before its inclusive
`effective_to`. One exception keeps old provisions short: a rule with a
single version, open at its end, that starts before 1 January 2000 has no
guard, so a parameter of that kind is a plain fact. The Medicaid twin has
such a fact, from a version whose `effective_from` is `'0001-01-01'`:

<!-- from: examples/migration/rulespec/medicaid/us_policies_medicaid_magi_household_income_pipeline.le lines 439-439 -->
```le
the state plan child age threshold is 19, as stated in "42 CFR 435.603(f)(3)(iv)(A)".
```

The parameters of `us:statutes/7/2017/a` start on 1 October 2008, and their
`source` fields quote the statute (`source: 7 USC 2017(a), "8 percent"`), so
each is a labelled rule with a `confer`:

<!-- from: examples/migration/rulespec/snap/us_statutes_7_2017_a.le lines 358-362 -->
```le
rule snap_minimum_allotment_rate with provenance "7 USC 2017(a)",
        confer "8 percent":
the snap minimum allotment rate is 0.08 if
    the calculation date is a date D
    and 2008-10-01 <= D.
```

### Derived rules

The module `us:statutes/7/2014/e/2` declares two derived values of a
`Household`, one of which reads the parameter of the small example through
its `imports`:

<!-- from: examples/migration/rulespec/snap/sources/us/statutes/7/2014/e/2.yaml lines 15-24 -->
```yaml
- name: snap_earned_income_subject_to_deduction
  kind: derived
  entity: Household
  dtype: Money
  period: Month
  unit: USD
  source: 7 USC 2014(e)(2)
  versions:
  - effective_from: '2008-10-01'
    formula: max(0, snap_countable_earned_income - work_supplementation_earned_income)
```

The second rule's formula is
`snap_earned_income_subject_to_deduction * snap_earned_income_deduction_rate`.
In the twin, the two names that no rule declares,
`snap_countable_earned_income` and `work_supplementation_earned_income`,
are inputs of the household, and each formula is the last condition of its
rule:

<!-- from: examples/migration/rulespec/snap/us_statutes_7_2014_e_2.le lines 38-53 -->
```le
rule snap_earned_income_subject_to_deduction with provenance "7 USC 2014(e)(2)":
the snap earned income subject to deduction of a household is an amount N if
    the calculation date is a date D
    and 2008-10-01 <= D
    and the snap countable earned income of the household is an amount M
    and the work supplementation earned income of the household is an amount K
    and a number P = M - K
    and the maximum of 0 and P is N.

rule snap_earned_income_deduction with provenance "7 USC 2014(e)(2)":
the snap earned income deduction of a household is an amount N if
    the calculation date is a date D
    and 2008-10-01 <= D
    and the snap earned income subject to deduction of the household is an amount M
    and the snap earned income deduction rate is a rate R
    and N = M * R.
```

### Derived relations

A `derived_relation` filters its `source_relation` with a judgment. The
twin writes it as a rule concluding a two-place sentence of its own: the
source relation holds, and the related record is not *excluded from* the
relation. *Excluded from* is a judgment whose rules are the negation of the
filter, written once, so that a record that passes the filter in two ways is
counted once by an aggregate over the relation. A filter that always holds
gives no such condition. The `member_relation` and `entity` aliases name the
same sentence.

Of the 5,020 rule files of `rulespec-us` at the commit the twins were built
from, two use a derived relation. One is the Medicaid household pipeline
(42 CFR 435.603(d), the people whose income counts for an applicant), a
relation between two persons:

<!-- from: examples/migration/rulespec/medicaid/us_policies_medicaid_magi_household_income_pipeline.le lines 872-876 -->
```le
rule medicaid_household_member_of_applicant with provenance "42 CFR 435.603(d)(1), executable member-first applicant traversal":
a person is related to a second person by medicaid household member of applicant if
    the calculation date is a date D
    and 2014-01-01 <= D
    and the person is related to the second person by medicaid household candidate row for applicant.
```

When both places of a relation are of one entity, the case's subject is the
second place, its related records are `person_2`, `person_3` and so on, and
each expected answer is about the subject, `person_1`, because the engine
answers for the subject of the request only. The other file, CalFresh's modified
categorical eligibility, imports a composition and is not translated.

## Differences in meaning

The engine evaluates a judgment to one of three values (holds, not-holds,
undetermined) and fails an output whose evaluation reaches an error. A twin
has two values: a sentence is proved, or it is not, and a value is found, or
it is not. Where the engine reports an error, the twin gives no answer, or
reads the sentence as not holding:

- **A missing input.** The engine fails the (query, output) evaluation that
  reaches a missing input, and names the input. In the twin, a value that
  the scenario does not state has no fact, so a rule that reads it gives no
  answer; a Boolean input that the scenario does not state does not hold,
  and `not` of it holds. The scenarios of the published twins state every
  input that their test cases give, so the answers agree; a case that you
  write must state its inputs in the same way.
- **Not-holds and undetermined.** The twin does not distinguish them: both
  are a query with no answer. In an `if` whose condition is undetermined the
  engine takes the `else` branch, as the twin's `otherwise` does.
- **A date before the first version.** The engine fails a row that reaches a
  rule before its commencement (`MissingDerivedFormulaVersion`); the twin
  gives no answer. A rule without a guard (one version, open at its end,
  starting before 2000) answers for any calculation date in the twin.
- **`match` without `_`.** The engine fails with a `no_match` error that
  names the subject; the twin gives no answer.
- **A value of one entity read by a rule of another, outside an
  aggregate.** The engine evaluates the value for the same identifier, and
  so does the twin. The ledger marks each such reading approximated: there
  are 11 in the published twins, in the Child Tax Credit, the Earned Income
  Tax Credit, Supplemental Security Income and Medicaid.
- **Numbers.** The engine computes with exact decimals; the twin computes
  with binary floating-point numbers, in which 386.5 × 0.3 is
  115.94999999999999. An answer and an explanation show such a number with
  the digits that the float holds (115.95), and a scenario compares an
  expected number as a number, within a relative difference of 10⁻¹². Where a
  rule needs exact rounding, the LE library `lib/rounding` rounds at a given
  number of decimals, in the modes of the format reference.

## What is not translated

| Construct | What you see in the twin | What to do |
|---|---|---|
| a composition (`module.kind: composition`) | nothing: the translator does not read it | translate the modules it composes |
| `days_between`, `date_add_days`, `date_add_months`, the `*_over_periods` reductions | a residue block with the rule's YAML; the expected answers that depend on it are pending | write the rule by hand, or with the Contract Assistant |
| a derived relation whose filter tests membership of a relation (`relation_member`), or reads a value of the current entity of another kind | a residue block | as above |
| `rounding:` on a currency output | the rule without rounding, approximated in the ledger | add a condition with `lib/rounding` |

None of the 40 published twins has a residue block. The `rounding:` field
occurs in 6 rules of `rulespec-us`, none of them in the published twins.

## Back to RuleSpec

**File ▸ Export to Another System… ▸ Axiom RuleSpec** writes the program
that is open as one RuleSpec module. The editor puts the test cases after
the module, as a block of comments: save that block as the module's
`.test.yaml` to run it on the engine.

- A template that rules conclude becomes a `derived` rule; a fact without
  a subject a `parameter`; facts with a key an indexed parameter; a
  two-place sentence that no rule concludes a `data_relation`; a two-place
  sentence that rules conclude from another two-place sentence of the same
  two things a `derived_relation` of that source, its filter the rules'
  other conditions; anything else an input.
- A rule's conditions become its formula; several rules for one value or
  sentence become `or`; an `otherwise` cascade becomes `if … else`, or a
  `match` when it compares one value with constants and has no last branch;
  the calculation-date guards become dated versions.
- The scenarios become test cases; a sentence that a scenario does not
  state is `false`, and a pending answer, being a comment, is not written.

The export refuses, with the reason for each part:

- a value concluded only under conditions, with no `otherwise` for the other
  cases (a RuleSpec value cannot be absent);
- a value read of something other than the rule's subject, outside a count
  or a sum over a relation;
- several rules concluding one value that are not dated versions of it;
- a template with three places or more.

## How the translation was checked

The oracle is the Axiom engine, `axiom-rules-engine`, built from source at
commit `e9757b4` (5 October 2026), on `rulespec-us` at commit `f468c8d` (4
October 2026). The engine's released binaries (v0.2.2) refuse fields that
the corpus uses, so the translator's copy of the corpus changes only the
metadata that the engine refuses, and leaves out 22 files whose names it
refuses; rules, formulas and tests are unchanged.
The translator's runner, `rulespec_oracle.py`, turns each test case into an
execution request in the way of Axiom's own harness (`axiom-encode`, which
was not itself run) and runs it in explain mode.

The unit is the *expected answer*: one `output` of one test case, which is
one `expects answers` line in a scenario. The 40 twins hold 214 scenarios,
one per test case.

| Check | Result |
|---|---|
| The translator's parse of each formula against the engine's own lowering of it, on the 44 modules of SNAP, the Child Tax Credit, the Earned Income Tax Credit and Supplemental Security Income in scope | 351 of 351 formulas the same |
| The engine on the twins' test files | 210 of 214 test cases reproduced |
| The twins on the expected answers of the reproduced test cases | 788 of 788 agree; 22 pending |
| The twins written back and run on the engine | 38 of 40 twins pass all their test cases; 2 refused |

The 22 pending answers are in 4 test cases that the runner does not
reproduce on the engine:

- 13, in 3 test cases of 7 U.S.C. 2014(c): the test file gives one input
  under two qualified names
  (`us:regulations/7-cfr/273/10#snap_total_gross_income` and
  `us:statutes/7/2014/c#input.snap_total_gross_income`), which the runner
  passes to the engine as one input. This is a limit of our runner, not a
  test that the module fails.
- 9, in 1 test case of the Medicaid household pipeline
  (`annual_f2i_elected_support_uses_annual_stream`), where the engine's
  outputs differ from those the test file expects.

The two refused twins are `us_statutes_26_24_d` and `us_statutes_26_32`:
both include the Earned Income Tax Credit module, which concludes the
phase-out start (`eitc_phase_out_start`) only under conditions, with no `otherwise`. The 39
twins of SNAP, the Child Tax Credit, the Earned Income Tax Credit and
Supplemental Security Income were checked in October 2026; the Medicaid
twin, 315 of 315 expected answers, and its export, 43 of 43 test cases on
the engine, on 1 December 2026.

The translator's README gives the scripts, the per-twin table and the
record of the work:
[`migration/rulespec/README.md`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/rulespec/README.md).

## The published twins

`examples/migration/rulespec/` holds the 40 twins, with their ledgers, in
five folders: `snap/` (SNAP, 7 U.S.C. 2012-2017 and the cost-of-living
tables of the United States Department of Agriculture), `ctc/` (the Child
Tax Credit, 26 U.S.C. 24), `eitc/` (the Earned Income Tax Credit, 26 U.S.C.
32), `ssi/` (Supplemental Security Income, 42 U.S.C. 1382, 1382a and
1382b) and `medicaid/` (the household income of an applicant for Medicaid
based on modified adjusted gross income, 42 CFR 435.603). A good start is
`snap/us_statutes_7_2017_a.le`, section 2017(a) with the four modules it
imports.

The modules of `rulespec-us` and their test files are the Axiom
Foundation's, under the Creative Commons Attribution 4.0 International
licence (CC BY 4.0). Each folder's `sources/` holds the modules unchanged,
with a `NOTICE.txt`. A twin is a translation of its module, a changed copy,
so it is under CC BY 4.0 too, and it names the Axiom Foundation in its
opening comment and in its ledger. The translator itself is under the
Apache License 2.0.

## See also

- The Axiom Foundation: [axiom.org](https://axiom.org); the modules,
  [`rulespec-us`](https://github.com/TheAxiomFoundation/rulespec-us); the
  engine, [`axiom-rules-engine`](https://github.com/TheAxiomFoundation/axiom-rules-engine)
  (MIT licence), and its [format
  reference](https://github.com/TheAxiomFoundation/axiom-rules-engine/blob/main/docs/rulespec-format.md)
- [OpenFisca, PolicyEngine and Logical English](openfisca.md): the same
  writer of twins, and the same United States benefits as PolicyEngine
  writes them
- [The language reference](../reference/language.md), and [the
  glossary](../reference/glossary.md)
- [Other systems: importing and exporting](index.md), and [the
  gallery](gallery.md)
- A video of the translator: [watch](https://youtu.be/lEL4jQ1CThE)

The Axiom Foundation did not take part in this work and does not endorse
the translator or the twins.
