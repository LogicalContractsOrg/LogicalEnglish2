# OIPA → Logical English

*Copyright Miguel Calejo · Apache License 2.0 · published "as is": the tests pass on the versions named below, and there is no promise to follow later versions of the other system. The translators' overview is [`../README.md`](../README.md).*

The user guide is [`docs/user/integrations/oipa.md`](../../docs/user/integrations/oipa.md).

## What it reads and writes

It reads the configuration of an **Oracle Insurance Policy Administration**
(OIPA) transaction: the business rules XML of the transaction (`Fields` and
`Math` sections) and its attached rules (`ValidateExpressions.xml`,
`SpawnActivities.xml`, `CopyToPolicyFields.xml`), with the plan's rates
(`Rates.csv`, AsRate) and plan fields (`PlanFields.csv`, AsPlanField). It
writes one Logical English twin per transaction in the timeless reading: an
activity's values from its fields, the policy it finds and the plan. Each
twin has a rule per MathVariable citing it, a decision table per rate
description, rules for checks, spawns and copies to policy fields, a view,
queries for the logged values, the ledger, and the configuration copied to
`sources/`. There is no exporter back to OIPA.

There is no public OIPA and no public configuration, so the translator is
built on a **synthetic corpus** written from the forms of Oracle's public
*XML Configuration Guide* for OIPA (release 9.7, docs.oracle.com), with the
expected values computed **independently** of the translator. Nothing here
was run on an OIPA installation: the translator is checked against this
repository's own reading of the guide, not against Oracle's engine.

Where the corpus departs from the guide: the layout of a plan as a folder
(`<Transaction>/Transaction.xml`, `Rates.csv`, `PlanFields.csv`) is this
repository's, because OIPA keeps a configuration in its database. The spawns
of a transaction are read from a file `SpawnActivities.xml` (`<Spawn>` with
`<Tests>`), which is this corpus's form: in the guide they are the
`<Spawns>` section of the transaction's XML (`<Spawn IF="...">`), and the
reader does not read that section yet.

## What it needs

SWI-Prolog (checked with 10.1.12) and the LE2 checkout. Python 3 (standard
library only) for `oipa_eval.py`, which `build.pl` and the tests call to
compute the expected values. File ▸ Open needs nothing beyond LE2.

## The files

| File | What it does |
|---|---|
| `corpus/annuity/`, `corpus/termlife/` | two synthetic plans: a deferred annuity (Deposit, Withdrawal with a free amount, a surrender charge by policy year and a MathIF, FullSurrender spawned by a withdrawal that leaves too little) and a level term life policy (Issue with ANB issue age, a premium rate by age, gender and tobacco, modal premiums; PremiumPayment advancing the paid-to date; GraceCheck spawning a lapse); per transaction `Transaction.xml` and its attached rules; per plan `Rates.csv`, `PlanFields.csv` and `cases.json` (policy lives: activities in order) |
| `oipa_reader.pl` | a plan directory → transactions: fields, MathVariables in order (FIELD, POLICYFIELD, PLANFIELD, VALUE, EXPRESSION, FUNCTION, IIF, RATE) and MathIFs, validations, spawns, copies; the guide's expression operators (`And Or Not = <> != < > <= >= + - * / ^ %`, functions) |
| `oipa_twin.pl` | a transaction → a migration (`le_migration.pl`): templates, rules, a loaded decision table per rate description, plan facts, checks, spawns, the policy after the activity, a view, queries, the policy lives' activities as scenarios, the ledger |
| `oipa_eval.py` | **the reference calculator** (the test oracle of this folder; it is not Oracle's engine): an interpreter of OIPA transaction math in Python, written from the guide and sharing no code with the translator (Decimal arithmetic, ROUND half up, the guide's definitions of DurationOf, ANBAgeOf, DaysDiffOf, MonthsAdd, TruncateNumber, MinOf, MaxOf; RATE by exact criteria with DEFAULT; attached rules; a refused activity changes nothing; a spawned transaction runs at once). It plays each policy life and reports every activity's values |
| `build.pl` | the twins into LE2's `examples/migration/oipa/<plan>_<transaction>/` (`le2_paths:twins_dir/2`) |
| `oipa_import.pl` | File ▸ Open of a transaction's `.xml` (root `<Transaction>` with a Math or Fields section), or of a `.zip` of a plan folder or of one transaction's folder: the attached rules and the plan's `Rates.csv` / `PlanFields.csv` are read when they sit beside the transaction; the twin is laid out as `build.pl`'s (`sources/<Transaction>/Transaction.xml`, where the citations point); the note says what was read and what was not |
| `test_oipa.pl` | plunit: the operators, the reader, every twin passing, File ▸ Open, reassignment and residue |

## How to run

From the root of the LE2 checkout:

    ./myswipl.sh -q migration/oipa/build.pl
    ./myswipl.sh -q -g run_tests -t halt migration/oipa/test_oipa.pl

or `testing/run_tests.sh migration oipa`. To build one plan into another
directory, without touching the published twins:

    swipl -q -g "use_module('migration/oipa/oipa_twin'), build_plan('migration/oipa/corpus/termlife', '/tmp/out'), halt"

and to import one file as File ▸ Open does:

    swipl -q -g "use_module('migration/oipa/oipa_import'), import_oipa('Payout.xml', '/tmp/out', R), print(R), halt"

`examples/migration/oipa/oipa_payout/` was written by the second command,
from an indented copy of the transaction in `test_oipa.pl`'s
`order_loops_and_residue` test.

## The mapping

The table, with examples, is in the guide's section
[How OIPA maps to Logical English](../../docs/user/integrations/oipa.md#how-oipa-maps-to-logical-english).
In short:

- An activity field (`FIELD Activity:GrossAmount`) is `the gross amount of
  *an activity* is *an amount*`, a fact of the case; a policy field is `the
  account value of the policy before *an activity* is ...`; a plan field is a
  fact of the program cited to `PlanFields.csv` (or to the MathVariable's
  DEFAULT). The twin, being one transaction, says what its activities are
  (`an activity is a withdrawal if the effective date of the activity is a
  date`), and that sentence is the condition of a line that reads nothing
  else of the activity (a fallback, a copy).
- A MathVariable is a function with one rule citing it; the variables it
  reads are conditions or values in its arithmetic; `ROUND="2"` is
  `round(E * 100) / 100`; an INTEGER from a division is truncated; a VALUE
  set once is written in place. The template's type comes from DATATYPE
  (DATE, INTEGER, DECIMAL/CURRENCY → amount unless the name ends in Rate,
  Percent, Factor or Ratio, else value).
- IIF, and a MathIF that sets a variable set before it, are `otherwise`
  cascades, the latest assignment first. A MathVariable that reads a variable
  between two of its assignments reads the value it had then: that value is
  a rule of its own (`the first value of the charge of *an activity*`). A
  variable read before any assignment is residue.
- RATE is a decision table loaded from a CSV beside the twin (the plan's
  rates of that description), `with unique match`, its DEFAULT the cascade's
  last line. The rate's `<EffectiveDate>` parameter is not read.
- FUNCTION (names and definitions from the 9.7 guide's function table,
  https://docs.oracle.com/cd/E39062_01/xml_guide/math_elements/FUNCTION.html;
  DaysDiffOf is value2 minus value1): DurationOf, DaysDiffOf, MonthsAdd from `lib/temporal`;
  TruncateNumber, MinOf, MaxOf, AbsOf as arithmetic; ANBAgeOf is the age six
  calendar months later, marked approximated.
- ValidateExpressions → `*an activity* fails the check *a code*` (message as
  comment, `$$$X$$$` placeholders as `[the x]`, ErrorOnFalse negated, and an
  Expression without TYPE read as ErrorOnFalse, the guide's default;
  `WARNING`, `OVERRIDABLE` and `WORKFLOWTASK` are not read, so a warning is
  translated as an error);
  SpawnActivities → `*an activity* spawns *a transaction*`;
  CopyToPolicyFields → `the <field> of the policy after *an activity* is
  ...`. When the transaction has checks, the last two require that the
  activity fails none.
- A view per transaction: the activity's fields and the policy it finds as
  inputs, the first logged value as the result, with its citations.

## How it is checked

`build.pl` runs `oipa_eval.py` over each plan's `cases.json` and writes the
values it reports into the scenarios as `expects answers` lines; the tests
then run every twin. Result on 8 December 2026 (SWI-Prolog 10.1.12, Python
3.13.5): the regenerated twins are identical to the published ones apart
from the ledger's date, and every expectation passes.

| Twin | Scenarios | Expectations (the calculator's values) | Ledger enc/approx/residue |
|---|---|---|---|
| `annuity_deposit` | 3 | 12/12 | 13/0/0 |
| `annuity_withdrawal` | 6 | 30/30 | 20/0/0 |
| `annuity_full_surrender` | 1 | 3/3 | 12/0/0 |
| `termlife_issue` | 4 | 40/40 | 20/1/0 |
| `termlife_premium_payment` | 3 | 12/12 | 12/0/0 |
| `termlife_grace_check` | 2 | 6/6 | 9/0/0 |

**103 of 103** expectations (29 of them expect no answer) reproduce the
calculator's values. The policy lives cover a deposit refused for being zero,
a withdrawal refused for exceeding the account value, a withdrawal after the
surrender charge period, a withdrawal that spawns the full surrender, a
payment below one modal premium, a lapse spawned 44 days past due, an issue
refused for age and face amount, and an insured just 18 at the nearest
birthday.

Known blemishes in the output (not fixed here): the twin's opening comment
says the scenarios' values come from `oipa_eval.py` even for a File ▸ Open
import, which has no scenarios; `termlife_issue` gets two verifier warnings
(`mistyped_value`) on its tobacco codes `N` and `Y`, written unquoted in the
scenarios, although its tests pass; and only `Transaction.xml` gets a `the
text of ... is at ...` line, so a citation of an attached rule file has no
file to point to.

## What is not translated

SQL, MULTIFIELD, OBJECT, COLLECTION, SEGMENTFIELD and the other MathVariable
types not listed above, a FIELD of an entity other than Activity, Policy and
Plan (`Valuation:`), a FIELD set inside a MathIF, the functions not listed above,
and a reference to a variable the transaction does not set: each is a
`% RESIDUE` block with the MathVariable's XML (every assignment of it),
concluding its template, and a ledger row *residue*. A `MathLoop` (or any
other element of the Math section the reader does not know) is one residue
block with its XML, concluding the MathVariables set inside it, with a
ledger row for the loop and one per variable. A check, spawn or copy that
reads what cannot be translated is left out with a ledger note. Assignments
to funds (Assignment elements) and Valuation are not read, nor is any other
section of the transaction's XML than `Fields` and `Math` (the `<Spawns>`
section among them), and the ledger has no row for those.

## Licences

The code is Apache-2.0. Oracle is a registered trademark of Oracle and/or
its affiliates. This translator is not an Oracle product, and Oracle does
not endorse it. No Oracle configuration or code is copied here: the names of
elements, attributes and functions are the guide's, and the corpus, the
calculator and everything else were written for this repository (by an AI
agent, Claude, at Miguel Calejo's request; `examples/migration/oipa/MAKING_OF.md`).
The twins are published under the same licence.

## History

- **14 September 2026** — built in the InsurLE2 repository on the synthetic
  corpus (the design notes' Phase 2b), with the first results above; revised
  on 15 September after a review of the twins. Moved to the private lpsPlus
  repository on 18 September; the twins were published in LE2 on 23
  September; the translator itself was published as open source in LE2's
  `migration/oipa/` in November 2026.
- **The verdict on functional expressions.** The question was whether
  relational arithmetic is readable on a real transaction or LE needs
  functional expressions. On these transactions: not needed. A MathVariable
  is already a named intermediate value, so one rule per variable, reading
  the variables it names, is a one-to-one reading of the configuration and
  cites it line by line; expressions stay short because OIPA's own style
  breaks them into variables. Two small frictions remain: rounding
  (`round(E * 100) / 100`, where a `rounded to 2 decimals` form would read
  better, a candidate for a built-in) and reassignment by MathIF, which the
  `otherwise` cascade states exactly, with a rule for each earlier value a
  MathVariable reads between two assignments. (The twins have since been
  rebuilt to declare their values under `the functions are:`, so that rules
  use them inside arithmetic.)
- **8 December 2026** — README reorganised; `examples/migration/oipa/oipa_payout/`
  added as the published example of a single-file import. After a
  practitioner's review of the guide: an `Expression` without `TYPE` is read
  as ErrorOnFalse (the guide's default; it was ErrorOnTrue), and a FIELD of
  an entity other than Activity, Policy and Plan is residue with its own
  reason (it was reported as "set inside a MathIF"). Neither changes a
  published twin. The corpus comments no longer say "InsurLE2 Phase 2b".
- **9 December 2026** (MigrationsRenewalPlan, wave A). The library's
  sentences are functions without the translator saying so (LE2's writer
  reads `lib/*.le`): `the duration of an activity is the age on the effective
  date of the activity of someone born on the issue date of the policy`. A
  function nested in the value of a conclusion is asked first now (LE2's
  grammar), which this shape needed. 103 of 103.
- **9 December 2026, later** (wave B). MathIFs that test one field against
  constants and assign constants are a decision table (LE2's writer, header
  `ladder_tables(true)`): `termlife_issue`'s modal factor is a table of its
  billing modes. 103 of 103.

## Not done

The LPS twin of a plan (the policy's life: activities as events, policy
fields as fluents, CopyToPolicyFields as causal laws). The calculator already
plays the lives, which gives it its oracle; it waits for a pilot whose
Assignments say which transactions change the policy. A real configuration
export: the first customer is the first corpus. Reading the `<Spawns>`
section of a transaction.
