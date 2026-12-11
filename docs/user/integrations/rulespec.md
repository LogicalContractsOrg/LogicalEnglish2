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
| Needs | nothing outside Logical English 2: the hosted service, or a checkout of the repository with SWI-Prolog (see its [README](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/README.md)). The checks used the Axiom engine (`axiom-rules-engine`, commit `e9757b4` of 5 October 2026), built from source |
| Checked against | the Axiom engine, on the modules' own test files |
| Result | 40 twins of `rulespec-us` modules. The engine reproduces 210 of their 214 test cases; in those, all 788 expected answers of the twins agree, and the 22 of the other 4 cases are pending. 38 of the 40 twins, written back, pass all their regenerated test cases on the engine. See [How the translation was checked](#how-the-translation-was-checked) |
| Twins | `examples/migration/rulespec/`: `snap/`, `ctc/`, `eitc/`, `ssi/`, `medicaid/` |
| Licence of the twins | CC BY 4.0, the licence of `rulespec-us` |

## A small example

Module `us:statutes/7/2014/e/2/B` of `rulespec-us` holds one parameter, the
20 percent earned income deduction of the Supplemental Nutrition Assistance
Program (SNAP). Its `rules:` block:

<!-- from: examples/migration/rulespec/snap/sources/us/statutes/7/2014/e/2/B.yaml lines 14-30 -->
```yaml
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

The `module:` block above it (lines 2-13) holds a summary, the
verification settings and one `deferred_outputs` entry.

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

<!-- from: examples/migration/rulespec/snap/us_statutes_7_2014_e_2_b.le lines 13-38 -->
```le
the target language is: prolog.

the functions are:
    the calculation date is *a date*; scenario element.
    the snap earned income deduction rate is *a rate*.

the knowledge base us_statutes_7_2014_e_2_b includes:


% 7 U.S.C. 2014(e)(2)(B) — us:statutes/7/2014/e/2/B
"7 USC 2014(e)(2)(B)" is published at "https://uscode.house.gov/view.xhtml?req=granuleid:USC-prelim-title7-section2014".
the text of "7 USC 2014(e)(2)(B)" is at "sources/us/statutes/7/2014/e/2/B.yaml".

the snap earned income deduction rate is 0.2, as stated in "7 USC 2014(e)(2)(B)", confer "20 percent of all earned income".

% Every rule of the twin applies from 2008-10-01: a case dated earlier is refused, not answered.
it must not be true that
    the calculation date < 2008-10-01.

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
   `dtype`, `Rate`, the type of the value's place. The template has the
   form `... is *a value*`, so it is declared as a *function* (`the
   functions are:`, language reference §2.4): a rule can then write the value
   where it uses it, without a condition that only names it. `the
   calculation date` is a function of every twin that has dated versions,
   and the scenarios state it.
2. The parameter's only version starts on 1 October 2008, as every rule of
   the module does, so its value is a fact, and one constraint (`it must not
   be true that …`) refuses a case dated before that day (see [Parameters
   and dated versions](#parameters-and-dated-versions)). The fact cites the `source`
   field, with the proof's `excerpt` as the quoted words (`confer`), which
   the editor highlights in the module's original; `the text of "7 USC
   2014(e)(2)(B)"` points at that original in `sources/`, and `is published
   at` at the section on the US Code's own site.
3. The `module:` block and the rest of the rule's `metadata` are not
   translated, as the engine does not execute them either; so the
   `deferred_outputs` entry is not in the twin.
4. The test case became a scenario that cites the test file and the case's
   position in it. `period: 2026-01` became the calculation date
   2026-01-01, the period's start (`period_start`), and the output became an
   expected answer of the query `q_snap_earned_income_deduction_rate`, named
   after the rule; the module qualifier of the output key is dropped. The
   case names no entity and no output belongs to one, so the scenario names
   the default subject, `household_1`.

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
would have defined become inputs of the twin. The Axiom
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
| a module and its `imports` | one program; each imported module's rules under a comment naming its provision, imports first | rule names lose their module qualifier: see [Differences in meaning](#differences-in-meaning) |
| `kind: parameter`, a number | a fact, or one rule per dated version: `the snap earned income deduction rate is 0.2 if the calculation date is …` | see [Parameters and dated versions](#parameters-and-dated-versions) |
| `kind: parameter` with `indexed_by` and `values` | one fact per row, `the snap maximum allotment table for 3 is 785`; with dated versions, a decision table with an `in force` column and a rule that looks up the row in force on the calculation date | a formula's `table[expr]` is a condition on the row at that index |
| `kind: parameter` whose formula is an expression (`1 / 2`) | a rule | the engine also lowers such a parameter as a derived value |
| `kind: derived`, a value | a rule concluding `the <name> of *a household* is *an amount*` | the noun from `entity`; the value's type from `dtype`: `Money` an amount, `Rate` a rate, a count a number |
| `kind: derived`, `dtype: Judgment` | a rule concluding a sentence: `*a household* is snap eligible`, `the snap net income of *a household* exceeds poverty line` | the words are the name's words: a verb in the name (`is`, `has`, `exceeds`, …) starts the predicate, and no article is added |
| a name that no rule declares | an input: a template marked `scenario element`, whose facts the scenario states | a Boolean input is a sentence, stated when it holds |
| the names a formula reads | the rule's conditions, each name read once: `the snap net income of the household is an amount N` | |
| `+ - * /`, `max`, `min`, `floor`, `ceil` | LE arithmetic, `the maximum of A and B is N`, `floor()`, `ceiling()` | |
| `if … else …`, `elif` | a cascade of `otherwise`; inside arithmetic, a cascade of its own that binds the value | |
| `match x:` whose every arm is `k => t[k]`, for exactly the keys of the table `t` | the look-up of the table at `x`: `the eitc phase in rate of a tax unit is the eitc phase in rates for the eitc capped child count of the tax unit` | |
| `match x:` with `_ =>` | the same cascade, comparing `x` with each pattern | without `_`, the cascade has no last branch: see [Differences in meaning](#differences-in-meaning) |
| `and`, `or`, `not` in judgment position | conditions in disjunctive normal form: each alternative a rule of its own (`rule …_1`, `…_2`), each `not` pushed inward to a comparison or a sentence | a formula whose normal form would have more than 12 alternatives is written as one rule, with its `or` and `not` kept nested inside it |
| `exactly_one(a, b, c)` | the alternatives written out: `a` and not `b` and not `c`, and so on | |
| `a == b` of two Boolean values or judgments | both hold, or neither | |
| `kind: data_relation` with `arguments: [Person, Household]` | a two-place sentence, `*a person* is a member of *a household*` | without `arguments`, the two entities come from the rules that aggregate over the relation |
| `kind: derived_relation` | a rule concluding a two-place sentence | see [Derived relations](#derived-relations) |
| `kind: source_relation` (a legal edge: `restates`, `sets`, `amends`, …) | nothing: the record stays in the module in `sources/` | not the `source_relation` key of a derived relation, which is translated. A same-kind `sets` record with a `value`, which the engine lowers into a parameter binding, is not translated either; no published twin has one |
| `len`, `sum`, `count_where`, `sum_where` over a relation | `the count of each person such that …`, `the sum of each amount such that …` | |
| `period_start`, `period_end` | `the calculation date`, `the calculation period ends on *a date*` | inputs. The translator states the calculation date in each scenario, from the start of the test case's `period`; it does not state the period's end, which a case that reads `period_end` must state (no published twin reads it) |
| `rounding:` on a currency output | no rounding; the ledger marks the rule approximated | see [What is not translated](#what-is-not-translated) |
| `source` | the rule's provenance; a quoted part after the citation becomes a `confer`: `with provenance "7 USC 2017(a)", confer "8 percent"` | |
| `period`, `unit`, `source_url`, `metadata` of a rule | nothing | the format reference calls them descriptive; see [Differences in meaning](#differences-in-meaning) |
| a test case | a scenario citing the test file and the case's position; `input` as facts; a relation's items as related things (`person_1`, `person_2`) with their own facts; each `output` an expected answer of the query `q_<name>` | keys lose their qualifier (`…/B#snap_earned_income_deduction_rate` is `q_snap_earned_income_deduction_rate`); an output `not_holds` is a query that expects no answer |

### Parameters and dated versions

Every version of a rule is a rule of the twin, guarded by the calculation
date: on or after its `effective_from`, and before the next version's
`effective_from` or, when the version has one, on or before its inclusive
`effective_to`. Two kinds of rule have no guard:

- A rule with a single version, open at its end, that starts before
  1 January 2000. No test case of the corpus in scope is dated before such
  a start (the unguarded versions of the published twins start in 1974,
  1975, 1990 or `'0001-01-01'`); the cost is stated under [Differences in
  meaning](#differences-in-meaning).
- Every rule of a twin whose dated rules all have one open version with the
  same start. The twin states that start once, as a constraint: a case
  dated earlier is refused, with the reason, as the engine refuses it
  (`us_statutes_7_2014_e_2_b` above, from 1 October 2008).

A parameter of either kind is a plain fact. The Medicaid twin has one,
from a version whose `effective_from` is `'0001-01-01'`:

<!-- from: examples/migration/rulespec/medicaid/us_policies_medicaid_magi_household_income_pipeline.le lines 434-434 -->
```le
the state plan child age threshold is 19, as stated in "42 CFR 435.603(f)(3)(iv)(A)", confer "Age 19".
```

The parameters of `us:statutes/7/2017/a` start on 1 October 2008, while
other rules of its twin start later, so each keeps its guard; their
`source` fields quote the statute (`source: 7 USC 2017(a), "8 percent"`), so
each is a labelled rule with a `confer`:

<!-- from: examples/migration/rulespec/snap/us_statutes_7_2017_a.le lines 283-286 -->
```le
rule snap_minimum_allotment_rate with provenance "7 USC 2017(a)",
        confer "8 percent":
the snap minimum allotment rate is 0.08 if
    2008-10-01 <= the calculation date.
```

A parameter with `indexed_by` whose values have dated versions is a
decision table (first match) with a column `in force`: each row is a key
and a version, and the cell states the version's dates. One rule looks the
table up on the calculation date. The FY 2026 standard deductions of the 48
states are such a table (a twin whose other rules start on other days):

<!-- from: examples/migration/rulespec/snap/us_policies_usda_snap_fy_2026_cola_deductions.le lines 44-53 -->
```le

the table snap_standard_deduction_48_states_dc_table is, with first match, with provenance "USDA SNAP FY 2026 maximum allotments and deductions":
    household size | in force      | amount
    1              | >= 2025-10-01 | 209
    2              | >= 2025-10-01 | 209
    3              | >= 2025-10-01 | 209
    4              | >= 2025-10-01 | 223
    5              | >= 2025-10-01 | 261
    6              | >= 2025-10-01 | 299

```

<!-- from: examples/migration/rulespec/snap/us_policies_usda_snap_fy_2026_cola_deductions.le lines 113-114 -->
```le
the snap standard deduction 48 states dc table for a household size is an amount if
    the snap standard deduction 48 states dc table for the household size on the calculation date is the amount under table snap_standard_deduction_48_states_dc_table.
```

The export reads such a table back as the parameter's versions.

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

<!-- from: examples/migration/rulespec/snap/us_statutes_7_2014_e_2.le lines 37-44 -->
```le
rule snap_earned_income_subject_to_deduction with provenance "7 USC 2014(e)(2)":
the snap earned income subject to deduction of a household is an amount N if
    a number M = the snap countable earned income of the household - the work supplementation earned income of the household
    and the maximum of 0 and M is N.

rule snap_earned_income_deduction with provenance "7 USC 2014(e)(2)":
the snap earned income deduction of a household is an amount N if
    N = the snap earned income subject to deduction of the household * the snap earned income deduction rate.
```

### Derived relations

A `derived_relation` keeps the pairs of its `source_relation` for which its
judgment formula holds. The twin writes it as a rule concluding a two-place
sentence of its own: the source relation holds of the pair, and the related
record is not *excluded from* the relation. *Excluded from* is a judgment
whose rule is the negation of the filter. The filter is negated and written
once, rather than written as one rule per alternative, so that a record that
passes the filter in two ways is still one record when an aggregate counts
or sums over the relation. A filter that always holds gives no *excluded
from* condition.

The folder `examples/migration/rulespec/miniature/` holds a module of our
own after the SNAP-unit example of the engine's `docs/rulespec.md`, with a
filter of two alternatives:

<!-- from: examples/migration/rulespec/miniature/sources/us/policies/test/derived.yaml lines 10-35 -->
```yaml
  - name: snap_member_eligible
    kind: derived
    entity: Person
    dtype: Judgment
    versions:
      - effective_from: '2020-01-01'
        formula: has_ssn and not student_ineligible
  - name: snap_unit
    kind: derived_relation
    source: an invented SNAP unit
    derived_relation:
      arity: 2
      source_relation: member_of_household
      entity: SnapUnit
      member_relation: members
      slot_entities: [Person, Household]
    versions:
      - effective_from: '2020-01-01'
        formula: snap_member_eligible or is_elderly
  - name: snap_unit_size
    kind: derived
    entity: SnapUnit
    dtype: Integer
    versions:
      - effective_from: '2020-01-01'
        formula: len(members)
```

`member_of_household` is a `data_relation` with `arguments: [Person,
Household]`. The twin of the module:

<!-- from: examples/migration/rulespec/miniature/us_policies_test_derived.le lines 37-62 -->
```le
a person is snap member eligible if
    the calculation date is a date D
    and 2020-01-01 <= D
    and the person has ssn
    and it is not the case that the person is student ineligible.

a person is excluded from snap unit if
    the calculation date is a date D
    and 2020-01-01 <= D
    and the person is a person
    and it is not the case that the person is snap member eligible
    and it is not the case that the person is elderly.

rule snap_unit with provenance "an invented SNAP unit":
a person is related to a household by snap unit if
    the calculation date is a date D
    and 2020-01-01 <= D
    and the person is a member of the household
    and it is not the case that the person is excluded from snap unit.

the snap unit size of a household is a number N if
    the calculation date is a date D
    and 2020-01-01 <= D
    and the household is a household
    and N is the count of each P such that
        a person P is related to the household by snap unit.
```

1. `snap_member_eligible or is_elderly` became one *excluded from* rule:
   not eligible and not elderly. A person who is both eligible and elderly
   is in the unit once.
2. The relation's sentence, `*a person* is related to *a household* by
   snap unit`, puts the related record (the `Person` slot) first and the
   current entity (the `Household` slot) second, in the order of
   `slot_entities`.
3. `member_relation: members` is another name for the relation, so
   `len(members)` counts the pairs of `snap unit`. `entity: SnapUnit` is
   another name for the current entity, so `snap_unit_size`, declared for a
   `SnapUnit`, is a rule of the household.

The module's test file has three cases, which the twin passes; the engine
passes them too.

Of the 5,020 rule files of `rulespec-us` at the commit the twins were built
from, two use a derived relation. One is the Medicaid household pipeline
(42 CFR 435.603(d), the people whose income counts for an applicant), whose
relation links two persons. Its sentence reads `*a person* is related to *a
second person* by medicaid household member of applicant`: the first place
is a member of the household, and the second place is the applicant, who is
the subject of each test case. The scenarios call the applicant `person_1`
and the other people `person_2`, `person_3` and so on, and each expected
answer is about `person_1`, because the engine answers for the subject of
the request only. The other file, CalFresh's modified categorical
eligibility, imports a composition and is not translated.

## Differences in meaning

The engine evaluates a judgment to holds, not-holds or undetermined, and
fails an output whose evaluation reaches an error. A twin has two values: a
sentence is proved or it is not, and a value is found or it is not. Where the
engine reports an error, the twin gives no answer, or reads the sentence as
not holding:

- **A missing input.** The engine fails the (query, output) evaluation that
  reaches a missing input, and names the input. In the twin, a value that
  the scenario does not state has no fact, so a rule that reads it gives no
  answer; a Boolean input that is not stated does not hold, and `not` of it
  holds. The scenarios of the published twins state every input that their
  test cases give, so the answers agree; a case that you write must give
  its inputs in the same way.
- **Not-holds and undetermined.** The twin does not distinguish them: both
  are a query with no answer. In an `if` whose condition is undetermined,
  the engine evaluates the `else` branch ([execution
  semantics](https://github.com/TheAxiomFoundation/axiom-rules-engine/blob/main/docs/execution-semantics.md),
  "Conditionals are lazy"), as the twin's `otherwise` does.
- **A date before the first version.** The engine fails a row that reaches a
  rule before its commencement (`MissingDerivedFormulaVersion`); the twin
  gives no answer. A rule without a guard because it starts before 2000
  answers in the twin for a calculation date before its start, where the
  engine fails. Where every rule of a twin starts on one day, the twin's
  constraint refuses an earlier case, as the engine does.
- **`match` without `_`.** The engine fails with a `no_match` error that
  names the subject; the twin gives no answer.
- **Module qualifiers.** The engine compiles a module and its imports into
  one program, in which a short name has one definition: it rejects two
  derived rules of one name, and two parameters of one name unless their
  declarations are compatible, which it merges with a warning. Requests and
  test files address outputs and inputs by qualified ids
  (`us:statutes/7/2017/a#input.household_size`). The twin drops the
  qualifier: a name is its words. Where the engine would reject a duplicate,
  the twin keeps the first module's rule and the ledger marks the second
  approximated; no published twin has such a duplicate. An input that a test
  file gives under two qualified names, as the test file of 7 U.S.C. 2014(c)
  does, is one input in the twin.
- **`period`.** The format reference lists a rule's `period` and `unit` as
  descriptive fields: the engine evaluates every output for the period of
  the request, and so does the twin, for the calculation date. Neither
  converts a monthly value into a yearly one, so dropping `period` changes
  no answer. The functions that do combine periods, the `*_over_periods`
  reductions, are not translated (see [What is not
  translated](#what-is-not-translated)).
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
that is open as one RuleSpec module, `us:policies/logical-english/<name>`,
where `<name>` is the program's knowledge base name. A twin's imported
modules are inlined into that module, and every input and output is
qualified with its id (`us:policies/logical-english/us_statutes_7_2014_e_2#input.snap_countable_earned_income`).
The original `.test.yaml` therefore does not run against the exported
module unchanged. The export writes its own test cases, from the program's
scenarios: the editor puts them after the module, as a block of comments,
to be saved as the module's `.test.yaml`. For a twin, those cases carry the
inputs and expected outputs of the original test cases, under the new
ids.

- A template that rules conclude becomes a `derived` rule; a fact without
  a subject a `parameter`; facts with a key an indexed parameter; a
  two-place sentence that no rule concludes a `data_relation`; a two-place
  sentence that rules conclude from another two-place sentence of the same
  two things a `derived_relation` of that source, its filter the rules'
  other conditions; anything else an input.
- A rule's conditions become its formula; several rules for one value or
  sentence become `or`; an `otherwise` cascade becomes `if … else`, or a
  `match` when it compares one value with constants and has no last branch;
  the calculation-date guards become dated versions, a table with an `in
  force` column a parameter's dated versions, and the twin's constraint on
  the calculation date the start of every version that has none.
- The scenarios become test cases; a sentence that a scenario does not
  state is `false`, and a pending answer, being a comment, is not written.

The export refuses, with the reason for each part:

- a value concluded only under conditions, with no `otherwise` for the other
  cases (a RuleSpec value cannot be absent);
- a rule that reads a value of another thing than the one it concludes
  about (in RuleSpec terms, a value of an entity other than the rule's
  `entity`), unless it reads it inside a count or a sum over a relation;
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

The corpus changes are those of `prepare_root.py`: in `module.source_verification`,
a list of `corpus_citation_path` values keeps its first, and fields other
than `corpus_citation_path`, `source_sha256` and `upstream_source_check`
(the `values` copy of the parameter values, for the corpus checker) are
dropped; files and folders whose names the engine refuses (`47:294.yaml`,
`He-W 704`, a name with an en dash) are left out.

To run the engine on one module and its test file, from
`migration/rulespec/` in a checkout of the repository (Rust is needed to
build the engine):

```sh
./fetch_sources.sh                 # rulespec-us at f468c8d, normalised into .cache/root/rulespec-us
./fetch_oracle.sh                  # builds axiom-rules-engine at e9757b4
python3 rulespec_oracle.py --force us:statutes/7/2014/e/2/B
```

The last command prints `us:statutes/7/2014/e/2/B: compile ok; 1 pass, 0
fail, 0 error` and writes the engine's values beside the expected ones in
`runs/us_statutes_7_2014_e_2_B.json`. It compiles the module with
`axiom-rules-engine compile --program <module>.yaml --rulespec-root
.cache/root/rulespec-us --output compiled.json`, then sends one JSON
request per test case to `axiom-rules-engine run-compiled --artifact
compiled.json`, with the case's inputs under their qualified ids and the
period of the case.

The unit is the *expected answer*: one `output` of one test case, which is
one `expects answers` line in a scenario. The 40 twins hold 214 scenarios,
one per test case.

| Check | Result |
|---|---|
| The translator's parse of each formula against the engine's own lowering of it, on the 44 modules of SNAP, the Child Tax Credit, the Earned Income Tax Credit and Supplemental Security Income in scope | 351 of 351 formulas the same |
| The engine on the twins' test files | 210 of 214 test cases reproduced |
| The twins on the expected answers of the reproduced test cases | 788 of 788 agree; 22 pending |
| The twins written back and run on the engine | 41 of 41 modules pass all their test cases (12 December 2026) |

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

Until 12 December 2026 two twins were refused, `us_statutes_26_24_d` and
`us_statutes_26_32`: the Earned Income Tax Credit module concluded the
phase-out start only under date guards, with no `otherwise`. Its rules all
start on 1 January 2026, so the twin now states that start once, and the
export reads it back as each version's start. The 39 twins of SNAP, the
Child Tax Credit, the Earned Income Tax Credit and Supplemental Security
Income were checked in October 2026; the Medicaid twin, 315 of 315 expected
answers, and its export, 43 of 43 test cases on the engine, on 1 December
2026.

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
imports. Each folder's `sources/` holds the modules and test files
unchanged, with a `NOTICE.txt`; the twins, as translations of
`rulespec-us`, are under its CC BY 4.0 licence and name the Axiom
Foundation in their opening comment and their ledger.

`miniature/` holds the derived-relation module of [Derived
relations](#derived-relations), which is ours and not from `rulespec-us`,
with its twin, under the Apache License 2.0.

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
