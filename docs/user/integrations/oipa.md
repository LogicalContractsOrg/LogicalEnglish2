# Oracle Insurance Policy Administration and Logical English

*Kind: migration guide · Audience: OIPA configurators (Rules Palette, business rules XML) · Status: current (checked 2026-12-08)*

This guide is for configurators of Oracle Insurance Policy Administration
(OIPA) who want to read, run and test a transaction's configuration as a
Logical English (LE) program. You are assumed to know transactions and
activities, the Math section and its MathVariable types, MathIF, the business
rules attached to a transaction, and plan, policy and activity fields. The
translator reads the business rules XML of one transaction and writes a
*twin* (see [the ideas you will meet](index.md#the-ideas-you-will-meet)): one
rule per MathVariable, each citing the MathVariable it states, a decision
table per `RATE`, and rules for the attached validations, spawns and copies to
policy fields. The translation goes one way only: nothing writes OIPA
configuration back. The limits that decide how much of a real transaction
comes through are in the first table below.

## Contents

- [At a glance](#at-a-glance)
- [A small example](#a-small-example)
- [Try it](#try-it)
- [How OIPA maps to Logical English](#how-oipa-maps-to-logical-english)
- [Differences in meaning](#differences-in-meaning)
- [What is not translated](#what-is-not-translated)
- [How the translation was checked](#how-the-translation-was-checked)
- [The published twins](#the-published-twins)
- [See also](#see-also)

## At a glance

| | |
|---|---|
| Reads | The business rules XML of one transaction (`.xml` whose root is `<Transaction>`, with a `Math` or `Fields` section), or a zip of a plan folder or of one transaction's folder, with the attached rules and the plan's rates and plan fields as CSV files (see [What to upload](#what-to-upload)) |
| Does not read | The `<Spawns>` section of a transaction: spawns are read only from a separate `SpawnActivities.xml`, a form of our own, so the spawns of a real transaction are not translated. Segment, client and role fields and every MathVariable type other than `FIELD` (Activity, Policy, Plan), `POLICYFIELD`, `PLANFIELD`, `VALUE`, `EXPRESSION`, `FUNCTION`, `IIF` and `RATE`: `SQL`, `COLLECTION` and the others are kept as residue. Business rule overrides: you give the XML of one level. The effective date of a rate. The `WARNING` and `OVERRIDABLE` attributes of a validation |
| Writes | One LE program per transaction, its ledger, and the XML and CSV files unchanged in `sources/` |
| Back to OIPA | No exporter |
| Needs | Nothing outside Logical English 2 |
| Checked against | A reference calculator of transaction math that we wrote from Oracle's public *OIPA XML Configuration Guide* (release 9.7). It is not Oracle's engine: no twin was run on an OIPA installation |
| Result | The six published twins give all 103 expected results of their 19 scenarios (8 December 2026) |
| Twins | `examples/migration/oipa/`: six transactions of two example plans, and one single-file import |
| Licence of the twins | Apache-2.0. The plans were written for this repository; they are not Oracle configurations |

## A small example

The GraceCheck transaction of the example term life plan counts the days
since the policy's paid-to date and spawns a Lapse when they exceed the
plan's grace period. Its Math section, without the XML declaration and a
comment:

<!-- from: examples/migration/oipa/termlife_grace_check/sources/GraceCheck/Transaction.xml lines 5-18 -->
```xml
<Transaction>
  <Math>
    <MathVariables>
      <MathVariable VARIABLENAME="EffectiveDateMV" TYPE="FIELD" DATATYPE="DATE">Activity:EffectiveDate</MathVariable>
      <MathVariable VARIABLENAME="PaidToDateMV" TYPE="POLICYFIELD" DATATYPE="DATE">PaidToDate</MathVariable>
      <MathVariable VARIABLENAME="PolicyStatusMV" TYPE="POLICYFIELD" DATATYPE="TEXT">PolicyStatus</MathVariable>
      <MathVariable VARIABLENAME="GracePeriodDaysMV" TYPE="PLANFIELD" DATATYPE="INTEGER" DEFAULT="31">GracePeriodDays</MathVariable>
      <MathVariable VARIABLENAME="DaysPastDueMV" TYPE="FUNCTION" DATATYPE="INTEGER" LOG="Yes">DaysDiffOf(PaidToDateMV,EffectiveDateMV)</MathVariable>
      <MathVariable VARIABLENAME="YesMV" TYPE="VALUE" DATATYPE="TEXT">Yes</MathVariable>
      <MathVariable VARIABLENAME="NoMV" TYPE="VALUE" DATATYPE="TEXT">No</MathVariable>
      <MathVariable VARIABLENAME="InGraceMV" TYPE="IIF" EXPRESSION="DaysPastDueMV &gt; 0 And DaysPastDueMV &lt;= GracePeriodDaysMV" DATATYPE="TEXT" LOG="Yes">YesMV,NoMV</MathVariable>
    </MathVariables>
  </Math>
</Transaction>
```

The spawn, in the file `SpawnActivities.xml` beside the transaction (our
form; the translator does not read a `<Spawns>` section):

<!-- from: examples/migration/oipa/termlife_grace_check/sources/GraceCheck/SpawnActivities.xml -->
```xml
<?xml version="1.0" encoding="UTF-8"?>
<SpawnActivities>
  <Spawn>
    <Tests>
      <Test>DaysPastDueMV &gt; GracePeriodDaysMV And PolicyStatusMV = 'Active'</Test>
    </Tests>
    <Transaction SPAWNCODE="01">Lapse</Transaction>
  </Spawn>
</SpawnActivities>
```

And the plan fields of the plan, the rows of AsPlanField that the plan needs:

<!-- from: examples/migration/oipa/termlife_grace_check/sources/PlanFields.csv -->
```
Name,Value
PolicyFee,60
GracePeriodDays,31
```

The twin, without its 13-line header (a comment and a disclaimer). Its two
scenarios are two monthly checks of one policy, with the values the reference
calculator gave for them:

<!-- from: examples/migration/oipa/termlife_grace_check/termlife_grace_check.le lines 14-95 -->
```le
the target language is: prolog.

the knowledge base termlife_grace_check includes these resources:
    temporal.

the functions are:
    the effective date of *an activity* is *a date*.
    the paid to date of the policy before *an activity* is *a date*.
    the policy status of the policy before *an activity* is *a value*.
    the days past due of *an activity* is *a number*.
    the in grace of *an activity* is *a value*.
    the grace period days of the plan is *a number*.

the templates are:
    *an activity* is a grace check.
    *an activity* spawns *a transaction*.

the knowledge base termlife_grace_check includes:

the text of "GraceCheck/Transaction.xml" is at "sources/GraceCheck/Transaction.xml".

the grace period days of the plan is 31, as stated in "PlanFields.csv" at GracePeriodDays.

% An activity of this program is a grace check: the GraceCheck transaction it processes.
an activity is a grace check if
    the effective date of the activity is a date.

rule days_past_due with provenance "GraceCheck/Transaction.xml" at MathVariable DaysPastDueMV:
the days past due of an activity is a number if
    the effective date of the activity is a date
    and the date is the number days after the paid to date of the policy before the activity.

rule in_grace with provenance "GraceCheck/Transaction.xml" at MathVariable InGraceMV:
the in grace of an activity is a value if
    the days past due of the activity is a number N
    and N > 0
        and N <= the grace period days of the plan
    and the value is equal to "Yes"
    otherwise the activity is a grace check
    and the value is equal to "No".

rule spawn_1 with provenance "GraceCheck/SpawnActivities.xml" at Spawn 1:
an activity spawns Lapse if
    the policy status of the policy before the activity is a value
    and the days past due of the activity > the grace period days of the plan
        and the value is equal to Active.

scenario monthly_payer_g1 is:
    the effective date of g1 is 2024-05-20.
    the paid to date of the policy before g1 is 2024-06-01.
    the policy status of the policy before g1 is Active.
    days_past_due expects answers ["the days past due of g1 is -12"].
    in_grace expects answers ["the in grace of g1 is No"].
    spawns expects answers [].

scenario monthly_payer_g2 is:
    the effective date of g2 is 2024-07-15.
    the paid to date of the policy before g2 is 2024-06-01.
    the policy status of the policy before g2 is Active.
    days_past_due expects answers ["the days past due of g2 is 44"].
    in_grace expects answers ["the in grace of g2 is No"].
    spawns expects answers ["g2 spawns Lapse"].

query days_past_due is:
    the days past due of which activity is which number.

query in_grace is:
    the in grace of which activity is which value.

query spawns is:
    which activity spawns which transaction.

the view grace_check is:
    the title is "GraceCheck (termlife)".
    the case is a scenario.
    the facts about "the activity" are
        the effective date of an activity is a date.
    the facts about "the policy it finds" are
        the paid to date of the policy before an activity is a date,
        the policy status of the policy before an activity is a value.
    the result is the answer to query days_past_due.
    the result shows its citations.
```

What the translator made of each part:

1. Each field became a *function*, a sentence pattern whose last place, after
   *is*, holds a value (see the [glossary](../reference/glossary.md)). The
   activity field and the policy fields are facts that a scenario gives. *The
   policy before the activity* is the policy record as it stands when the
   activity processes; it is not a comparison of dates. The plan field is a fact of the program, with its
   value from `PlanFields.csv` and a citation of that file.
2. Each computed MathVariable became one rule, labelled with the
   MathVariable's name and citing it (`with provenance … at MathVariable
   DaysPastDueMV`). `DaysDiffOf` became the date library's `… is … days after
   …`. The IIF became an `otherwise` cascade: the first value under the
   condition, otherwise the second. The VALUE variables `YesMV` and `NoMV`
   were written in place as `"Yes"` and `"No"`. A line indented under
   another belongs to the same `And` of the source; the indentation does not
   change the meaning.
3. The spawn became a rule that concludes `an activity spawns Lapse`, with
   the `<Test>` as its conditions. In it, *a value* names the policy status,
   and *the value* refers back to it. `Active` and `"Yes"` are both texts:
   LE reads a one-word constant with or without quotes as the same value,
   and the translator quotes only the values of a VALUE MathVariable. The
   `SPAWNCODE`, which decides the effective date of the spawned activity, is
   not kept, because the twin does not run the spawned transaction.
4. Every MathVariable with `LOG="Yes"` became a query, and the first of them
   is the result of the *view*: a form in which a user enters the activity's
   fields and the policy it finds, and sees the days past due with the
   MathVariables they come from (see [LE Views](../tutorials/views.md)).
5. A rule of LE must say which activity it is about. The second line of the
   `in_grace` cascade reads nothing from the activity, so the translator
   gives it the condition `the activity is a grace check`, which holds for
   any activity with an effective date. Without it, the line would hold for
   anything at all.

The scenarios came from a *policy life* of the example plan: a list of
activities in date order, which the reference calculator processes one after
the other. The query `spawns` on scenario `monthly_payer_g2` answers *g2 spawns Lapse*.
Its explanation, in outline (the editor shows the same steps as a tree):

```
g2 spawns Lapse                                         (rule spawn_1, "GraceCheck/SpawnActivities.xml" at Spawn 1)
    the policy status of the policy before g2 is Active
    the grace period days of the plan is 31, as stated in "PlanFields.csv" at GracePeriodDays
    the days past due of g2 is 44                       (rule days_past_due, "GraceCheck/Transaction.xml" at MathVariable DaysPastDueMV)
        the effective date of g2 is 2024-07-15
        the paid to date of the policy before g2 is 2024-06-01
        2024-07-15 is 44 days after 2024-06-01
    44 is greater than 31
    Active is equal to Active
```

On scenario `monthly_payer_g1` the activity is dated before the paid-to
date, so the days past due are -12 (Oracle's guide defines `DaysDiffOf` as
value2 minus value1), the policy is not in grace, and nothing is spawned.

## Try it

On the hosted service the translators are available to every signed-in
visitor.

To run the example above:

1. Open
   [`https://le2.logicalcontracts.com/editor/index.html?example=migration/oipa/termlife_grace_check/termlife_grace_check`](https://le2.logicalcontracts.com/editor/index.html?example=migration/oipa/termlife_grace_check/termlife_grace_check),
   or select **File ▸ Open example from server…** in the editor and choose
   `migration/oipa/termlife_grace_check`.
2. In the **Query** tab, select the scenario `monthly_payer_g2` and the query
   `spawns`.
3. Click **Query**. The answer is *g2 spawns Lapse*.
4. Click the answer to see its explanation.
5. Put the cursor in the rule `days_past_due` and select **View Original
   Text** in the context menu. The transaction's XML opens at the
   MathVariable that the rule cites.
6. Select **Misc ▸ Run the Program's Tests…** to run both scenarios.

On your own installation, the scenarios run from the command line in the
root of the repository:

```sh
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/oipa/termlife_grace_check/termlife_grace_check.le', R), print_test_result(R), halt."
```

### What to upload

The translator reads a layout of files that is our own, since OIPA keeps
its configuration in the database. You can upload one of these:

- **A zip of a plan folder.** The folder has one subfolder per transaction,
  named after it, with its `Transaction.xml` and the attached rules that it
  has: `ValidateExpressions.xml`, `SpawnActivities.xml`,
  `CopyToPolicyFields.xml`. Beside the subfolders are `Rates.csv` and
  `PlanFields.csv` (below). An upload opens one program in one tab, so the
  translator translates the first transaction in alphabetical order and
  names the others in its note; to translate another, zip that
  transaction's folder with the two CSV files.
- **A zip of one transaction's folder**, with or without the two CSV files.
- **The XML of one transaction**, copied from the Rules Palette into a
  `.xml` file. The file's name becomes the transaction's name
  (`Withdrawal.xml` gives `Withdrawal`); a file called `Transaction.xml` takes
  its name from the root element's `NAME` attribute, or is called
  `Transaction`. An upload of one file brings nothing with it, so the twin
  has no checks, spawns or copies, each rate table is empty, and each plan
  field takes its MathVariable's `DEFAULT` or has no value.

`Rates.csv` holds the rows of AsRate that the plan uses: a first column
`RateDescription`, one column per criterion, named as the `NAME` of the
`RateCriteria` that reads it, and a last column `Rate`:

<!-- from: examples/migration/oipa/termlife_issue/sources/Rates.csv lines 1-2 -->
```
RateDescription,IssueAge,Gender,Tobacco,Rate
TermPremium,18,01,N,0.60
```

`PlanFields.csv` has the columns `Name` and `Value`, as in the example
above. `SpawnActivities.xml` holds `<Spawn>` elements with `<Tests>`, as in
the example. If your transaction has a `<Spawns>` section, either move its
spawns into a `SpawnActivities.xml` of this form or write the spawn rules in
the twin yourself.

Give the XML at the level that applies to the activities you want to
compare. Overrides at the plan or state level, and inheritance from the
global level, are not resolved: the translator reads only the files you
give it.

To translate a file:

1. Select **File ▸ Open…** (or **File ▸ Import from Another System…**).
2. Select the zip or the `.xml` file. The twin opens in a new tab, named
   `<plan>_<transaction>.le` for a plan folder and `oipa_<transaction>.le`
   otherwise.
3. Read the note below the menu bar. It counts the ledger's verdicts and
   lists the files that were read and those that were not. For the single
   file of the [published import](#the-published-twins) it begins
   "oipa_payout: 4 MathVariables and rules encoded, 0 approximated, 3 residue
   (each a % RESIDUE block with its XML); 0 writer errors."
4. Select **File ▸ Show the Ledger…** to see what each MathVariable,
   validation, spawn and copy became.
5. Select **File ▸ Save As…** to keep the program. The server keeps an
   upload and its translation for one day.

### Checking a twin against your OIPA

An uploaded transaction has no scenarios, because the upload has no
activities. Until you add one, the editor warns that the activity and policy
fields are not defined; they are the facts of a case. To compare the twin
with your OIPA:

1. Process an activity of the transaction in a test environment.
2. Write a scenario with the activity's effective date and fields, and the
   policy fields that the Math reads as they stood before the activity.
3. For each MathVariable with `LOG="Yes"`, add an `expects answers` line
   with the value that OIPA logged for the activity (the logged math of
   AsActivityMath, which holds the ending value of each logged MathVariable).
4. Select **Misc ▸ Run the Program's Tests…**. Each expectation is listed as
   passed, or with what was expected and what the twin gave.

## How OIPA maps to Logical English

The table follows the business rules XML of a transaction: the Math section
first, then the attached rules. *An activity* is the activity that the
transaction processes.

| OIPA | Logical English | Note |
|---|---|---|
| The transaction | `an activity is a withdrawal if the effective date of the activity is a date.` | one transaction per program |
| `FIELD` `Activity:GrossAmount` | a function, `the gross amount of *an activity* is *an amount*.`, given by a scenario | the `DATATYPE` sets the type: `DATE` a date, `INTEGER` a number, `DECIMAL` and `CURRENCY` an amount (a number when the name ends in Rate, Percent, Factor or Ratio), anything else a value |
| `POLICYFIELD` `AccountValue`, or `FIELD` `Policy:AccountValue` | `the account value of the policy before *an activity* is *an amount*.`, given by a scenario | the policy record as it stands when the activity processes. A `FIELD` of `Valuation:` is residue |
| `PLANFIELD`, or `FIELD` `Plan:…` | a fact of the program, `the minimum balance of the plan is 2000, as stated in "PlanFields.csv" at MinimumBalance.` | without `PlanFields.csv`, the `DEFAULT`, cited to the MathVariable |
| `VALUE` assigned once | the constant, written where it is used | |
| `EXPRESSION` | a rule; the MathVariables it reads are its values: `N = the duration of the activity + 1` | operators `And Or Not = <> != < > <= >= + - * / ^ %` |
| `ROUND="2"` | `round(E * 100) / 100` | |
| `DATATYPE="INTEGER"` on a division | `truncate(…)` | |
| `FUNCTION` `DurationOf` | `the age on *a date* of someone born on *a date*`: whole years | from the date library, `lib/temporal` |
| `FUNCTION` `ANBAgeOf` | the age six calendar months later | approximated, see [Differences in meaning](#differences-in-meaning) |
| `FUNCTION` `DaysDiffOf(A, B)` | `B is N days after A` | value2 minus value1, as Oracle defines it: negative when B is before A |
| `FUNCTION` `MonthsAdd` | `… months after …`, in calendar months | |
| `FUNCTION` `TruncateNumber`, `MinOf`, `MaxOf`, `AbsOf` | `truncate`, the minimum, the maximum, `abs` | |
| `IIF` | an `otherwise` cascade: the first value under the `EXPRESSION`, otherwise the second | |
| `MathIF` that assigns a MathVariable again | one `otherwise` cascade for that MathVariable, the latest assignment first; when the MathIFs test one field against constants and assign constants (three or more), a decision table with first match, `the modal factor for the value is N under table modal_factor` | nested MathIFs join their conditions; any other element inside a MathIF is residue |
| `RATE` | a decision table loaded from a CSV file beside the twin, `with unique match`; the `DEFAULT` is the last line of the cascade | |
| `LOG="Yes"` | a query for that value; the first is the result of the view | |
| `SQL`, `MULTIFIELD`, `OBJECT`, `COLLECTION`, `SEGMENTFIELD`, a `MathLoop` | a residue block | |
| `ValidateExpressions` `Expression` | `*an activity* fails the check *a code*`, with the `ERRORNUMBER` as the code and the `MESSAGE` as a comment | `ErrorOnFalse`, the default `TYPE`, is negated |
| `SpawnActivities` `Spawn` | `*an activity* spawns *a transaction*` | these two only for an activity that fails no check |
| `CopyToPolicyFields` `Field` | `the account value of the policy after *an activity* is *a value*` | |

### Reassignment

When a `MathIF` assigns a MathVariable again, the translator writes one
`otherwise` cascade with the latest assignment first, so that the last
assignment wins. In the example annuity's Withdrawal transaction, the
surrender charge is set to 0 after the seventh policy year:

<!-- from: examples/migration/oipa/annuity_withdrawal/sources/Withdrawal/Transaction.xml lines 33-37 -->
```xml
      <MathVariable VARIABLENAME="SurrenderChargeMV" TYPE="EXPRESSION" DATATYPE="DECIMAL" ROUND="2">ChargeableAmountMV * SurrenderChargeRateMV</MathVariable>
      <!-- after the surrender charge period, no charge whatever the table says -->
      <MathIF IF="PolicyYearMV &gt; 7">
        <MathVariable VARIABLENAME="SurrenderChargeMV" TYPE="VALUE" DATATYPE="DECIMAL">0</MathVariable>
      </MathIF>
```

<!-- from: examples/migration/oipa/annuity_withdrawal/annuity_withdrawal.le lines 88-94 -->
```le
rule surrender_charge with provenance "Withdrawal/Transaction.xml" at MathVariable SurrenderChargeMV:
the surrender charge of an activity is an amount N if
    the policy year of the activity is a number M
    and M > 7
    and N = 0
    otherwise the chargeable amount of the activity is an amount K
    and N = round(K * the surrender charge rate of the activity * 100) / 100.
```

A MathVariable that reads another *between* two of its assignments gets the
value it had at that point. The translator writes that earlier value as a
rule of its own, and the ledger row of the reassigned MathVariable says so.
In this single-file import, `FirstNetMV` reads `ChargeMV` before the `MathIF`
changes it, and `SecondNetMV` reads it after:

<!-- from: examples/migration/oipa/oipa_payout/sources/Payout/Transaction.xml lines 12-17 -->
```xml
      <MathVariable VARIABLENAME="ChargeMV" TYPE="VALUE" DATATYPE="DECIMAL">100</MathVariable>
      <MathVariable VARIABLENAME="FirstNetMV" TYPE="EXPRESSION" DATATYPE="DECIMAL" LOG="Yes">GrossAmountMV - ChargeMV</MathVariable>
      <MathIF IF="GrossAmountMV &gt; 1000">
        <MathVariable VARIABLENAME="ChargeMV" TYPE="VALUE" DATATYPE="DECIMAL">0</MathVariable>
      </MathIF>
      <MathVariable VARIABLENAME="SecondNetMV" TYPE="EXPRESSION" DATATYPE="DECIMAL" LOG="Yes">GrossAmountMV - ChargeMV</MathVariable>
```

<!-- from: examples/migration/oipa/oipa_payout/oipa_payout.le lines 40-60 -->
```le
rule charge_first_value with provenance "Payout/Transaction.xml" at MathVariable ChargeMV:
the first value of the charge of an activity is an amount N if
    the activity is a payout
    and N = 100.

rule charge with provenance "Payout/Transaction.xml" at MathVariable ChargeMV:
the charge of an activity is an amount N if
    the gross amount of the activity is an amount M
    and M > 1000
    and N = 0
    otherwise the activity is a payout
    and N = 100.

rule first_net with provenance "Payout/Transaction.xml" at MathVariable FirstNetMV:
the first net of an activity is an amount N if
    the first value of the charge of the activity is an amount M
    and N = the gross amount of the activity - M.

rule second_net with provenance "Payout/Transaction.xml" at MathVariable SecondNetMV:
the second net of an activity is an amount N if
    N = the gross amount of the activity - the charge of the activity.
```

The condition of a `MathIF` reads the values set before the `MathIF`. A
MathVariable read before any assignment becomes residue.

### Rates

A `RATE` MathVariable becomes a decision table. The translator writes the
rows of its `RateDescription` from `Rates.csv` into a CSV file beside the
twin, one column per `RateCriteria` and one for the rate, and the table loads
that file. Codes stay codes (`02`, `N`). In the Withdrawal twin:

<!-- from: examples/migration/oipa/annuity_withdrawal/annuity_withdrawal.le lines 43-44 -->
```le
the table surrender_charge is loaded from surrender_charge.csv, with unique match:
    duration | rate
```

<!-- from: examples/migration/oipa/annuity_withdrawal/annuity_withdrawal.le lines 81-86 -->
```le
rule surrender_charge_rate with provenance "Withdrawal/Transaction.xml" at MathVariable SurrenderChargeRateMV:
the surrender charge rate of an activity is a number N if
    the policy year of the activity is a second number
    and the surrender charge rate for duration the second number is N under table surrender_charge
    otherwise the activity is a withdrawal
    and N = 0.
```

The last line of the cascade is the `DEFAULT="0"`. *A second number* is
LE's name for a second, unknown number in one rule: here the policy year,
which the table reads as its duration. The `<EffectiveDate>` parameter of
the rate is not read, and `Rates.csv` has no date column: a twin uses one
set of rates whatever the activity's date.

### Validations, spawns and copies

A validation becomes a rule that concludes `fails the check`, with the
`ERRORNUMBER` as the code. Its `MESSAGE` becomes the comment above the rule,
with each `$$$…MV$$$` placeholder replaced by the name of the value. An
`ErrorOnFalse` expression, which is also the reading of an `Expression`
without `TYPE`, is negated, so that the rule always says when the check
fails. The `WARNING` and `OVERRIDABLE` attributes are not read: every
expression is translated as an error that the activity cannot pass. From the
Withdrawal transaction:

<!-- from: examples/migration/oipa/annuity_withdrawal/sources/Withdrawal/ValidateExpressions.xml lines 4-4 -->
```xml
  <Expression TYPE="ErrorOnTrue" MESSAGE="A withdrawal of $$$GrossAmountMV$$$ exceeds the account value of $$$AccountValueMV$$$." ERRORNUMBER="W002">GrossAmountMV &gt; AccountValueMV</Expression>
```

<!-- from: examples/migration/oipa/annuity_withdrawal/annuity_withdrawal.le lines 109-112 -->
```le
% A withdrawal of [the gross amount] exceeds the account value of [the account value].
rule w002 with provenance "Withdrawal/ValidateExpressions.xml" at Expression W002:
an activity fails the check "W002" if
    the gross amount of the activity > the account value of the policy before the activity.
```

The spawn and copy rules of a transaction with validations end with the
condition `it is not the case that the activity fails the check a code`. A
copy states what the policy field becomes after the activity:

<!-- from: examples/migration/oipa/annuity_withdrawal/annuity_withdrawal.le lines 120-122 -->
```le
rule copy_account_value with provenance "Withdrawal/CopyToPolicyFields.xml" at Field AccountValue:
the account value of the policy after an activity is the remaining value of the activity if
    it is not the case that the activity fails the check a code.
```

The translator also writes the queries `checks` and `spawns`, and one
`policy_after_…` query per copied field.

### Names

The words of a template come from the MathVariable's name, without the `MV`
suffix and split at capitals: `NetAmountMV` is `the net amount of *an
activity*`, and `InGraceMV` is `the in grace of *an activity*`. An
explanation shows the words with spaces where a program has underscores. If
the words matter to the readers of a twin, rename the templates in it.

## Differences in meaning

- **One activity at a time.** A twin computes one activity from the policy
  it finds. A copy to a policy field states the value after the activity,
  but it does not change the policy for a later activity, and a spawn does
  not run the spawned transaction. Each scenario gives the policy as the
  activity finds it. Suspense, reversals and the activity's own status are
  not part of the twin either.
- **A refused activity still has values.** For an activity that fails a
  validation, the twin answers the Math values all the same; only the spawns
  and copies are withheld.
- **Warnings and overrides.** OIPA can process an activity despite a
  validation with `WARNING="Yes"` (where the transaction has a
  VerificationScreen rule) or an error that a user overrides. In the twin
  both withhold the spawns and copies.
- **The effective date is required.** The lines of a cascade that read
  nothing else from the activity (an IIF's second value, a `DEFAULT`, a
  VALUE assigned under no condition) have the condition `the activity is a
  withdrawal` (point 5 of the example). A scenario without an effective date
  gets none of those values.
- **ANBAgeOf.** Oracle's guide moves the second date to the nearest
  anniversary of the first. The twin writes the age six calendar months
  later. The two can differ by one day around the half-year,
  so the ledger marks such a MathVariable *approximated*. The Issue twin is
  the one published twin that has one.
- **Binary numbers.** A twin calculates in binary floating point, and
  rounds where the configuration has `ROUND`.
  Between two rounding points a value can carry a tiny error, and a value
  exactly halfway between two cents can round down where decimal arithmetic
  rounds up. Compare amounts after rounding.
- **Rates without dates.** A rate is looked up by its criteria only.
- **Codes are values.** Write text criteria and fields (a gender of `02`, a
  tobacco class of `N`) in a scenario exactly as in the rates file, for instance `the insured
  gender of the policy before i1 is "02".`

## What is not translated

When the translator cannot read a MathVariable, it keeps the MathVariable's
XML (every assignment of it) in a residue block, with the reason and the
template that a translation must conclude, and the ledger row says
*residue*. The rules that read such a MathVariable are translated, but they
have no answer until the block is translated. From the single-file import:

<!-- from: examples/migration/oipa/oipa_payout/oipa_payout.le lines 62-69 -->
```le
% RESIDUE r1 BEGIN: Payout/Transaction.xml MathVariable BalanceMV
% TODO: translate the fragment below by hand, or with the Contract Assistant (residue mode); it was not translated automatically
%   source: Payout/Transaction.xml
% Not translated: a MathVariable of TYPE SQL, which the translator does not read.
% Conclude: the balance of *an activity* is *an amount*.
%   OIPA XML:
%   | <MathVariable VARIABLENAME="BalanceMV" TYPE="SQL" DATATYPE="DECIMAL">SELECT Balance FROM AsPolicy</MathVariable>
% RESIDUE r1 END
```

These become residue blocks:

- MathVariables of any type other than `FIELD`, `POLICYFIELD`, `PLANFIELD`,
  `VALUE`, `EXPRESSION`, `FUNCTION`, `IIF` and `RATE`: `SQL`, `MULTIFIELD`,
  `OBJECT`, `COLLECTION`, `SEGMENTFIELD` and the others, so segment, client
  and role fields;
- a `FIELD` of an entity other than Activity, Policy and Plan (`Valuation:`),
  and a `FIELD` MathVariable assigned inside a `MathIF`;
- a call of any function other than DurationOf, ANBAgeOf, DaysDiffOf,
  MonthsAdd, TruncateNumber, MinOf, MaxOf and AbsOf (the names of the
  [function table](https://docs.oracle.com/cd/E39062_01/xml_guide/math_elements/FUNCTION.html)
  of the 9.7 guide; DaysAdd, YearsAdd, YearsDiffOf and the others
  are residue);
- a reference to a MathVariable that the transaction does not set, or has
  not set yet;
- a `MathLoop`, or any other element of the Math section that the reader does
  not know: one block with its XML, which must conclude every MathVariable set
  inside it. The ledger has a row for the loop and one for each of those
  MathVariables.

A validation, spawn or copy that reads something untranslatable is left
out, and its ledger row says why. The translator reads no section of the
transaction's XML other than `Fields` and `Math`: the `<Spawns>` section,
`Assignment` elements and valuation get no ledger row at all.

Translate a residue block by hand, or with the residue mode of the Contract
Assistant.

## How the translation was checked

There is no public OIPA installation to check against, so the expected
results come from a reference calculator of transaction math, written in
Python from the same public *OIPA XML Configuration Guide* (release 9.7).
The calculator shares no code with the translator; it works in decimal, rounds half up,
applies the guide's functions, looks up rates by exact criteria with their
`DEFAULT`, applies the attached rules, leaves the policy unchanged after a
refused activity, and runs a spawned transaction at once. It plays each
plan's policy lives, the activities of a few policies in date order, and
records every activity's logged values, checks, spawns and copies. Each
activity becomes a scenario of its transaction's twin. Where the guide
leaves a point open, the calculator and the twin make the same choice,
and that choice has not been checked against Oracle's engine.

An expected result is the list of answers that one query must give in one
scenario; 29 of the 103 are empty lists, such as *nothing is spawned*.

| Twin | Transaction | Scenarios | Expected results reproduced | Ledger: encoded, approximated, residue |
|---|---|---|---|---|
| `annuity_deposit` | Deposit: premium tax, a bonus by size (an IIF), the new account value; 2 validations | 3 | 12 of 12 | 13, 0, 0 |
| `annuity_withdrawal` | Withdrawal: policy year, free amount, a surrender charge rate by policy year (a RATE), a MathIF, the net amount; 2 validations; spawns FullSurrender; copies the account value | 6 | 30 of 30 | 20, 0, 0 |
| `annuity_full_surrender` | FullSurrender, spawned by a withdrawal: the surrender value; copies the value and the status | 1 | 3 of 3 | 12, 0, 0 |
| `termlife_issue` | Issue: issue age at the nearest birthday, a premium rate by age, gender and tobacco class (192 rows), annual and modal premiums; 2 validations; 6 copies | 4 | 40 of 40 | 20, 1, 0 |
| `termlife_premium_payment` | PremiumPayment: whole modes paid, the new paid-to date; 1 validation | 3 | 12 of 12 | 12, 0, 0 |
| `termlife_grace_check` | GraceCheck: days past due, in grace (an IIF); spawns Lapse | 2 | 6 of 6 | 9, 0, 0 |

The results above are those of 8 December 2026, with SWI-Prolog 10.1.12.
The policy lives include a deposit refused for being zero, a
withdrawal refused for exceeding the account value, a withdrawal after the
surrender charge period, one that spawns the full surrender, a payment below
one modal premium, a lapse spawned 44 days past due, an issue refused for age
and face amount, and an insured who has just turned 18 at the nearest
birthday.

The translator's README describes the calculator, the build and the tests:
[`migration/oipa/README.md`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/oipa/README.md).

## The published twins

`examples/migration/oipa/` holds:

- six twins of two example plans, a deferred annuity (`annuity_deposit`,
  `annuity_withdrawal`, `annuity_full_surrender`) and a level term life
  policy (`termlife_issue`, `termlife_premium_payment`,
  `termlife_grace_check`), each with its ledger, its rate tables, the date
  library and the plan's configuration in `sources/`;
- `oipa_payout`, the import of one `Payout.xml` with no attached rules and
  no scenarios, as **File ▸ Open…** writes it; it shows a reassignment and
  two residue blocks.

The two plans and the Payout transaction were written for this repository
from the forms of Oracle's public guide. They are not Oracle configurations,
and no Oracle configuration was copied. They and their twins are under the
Apache License 2.0, like the rest of Logical English 2. Every twin begins
with a disclaimer: it is provided "as is", and it is not insurance or
financial advice.

## See also

- [Other systems: importing and exporting](index.md), and [the gallery](gallery.md)
- In the Logical English reference: [decision tables](../reference/language.md#173-decision-tables),
  [`otherwise` cascades](../reference/language.md#172-otherwise-cascades),
  [rule labels and provenance](../reference/language.md#155-rule-labels-and-provenance),
  [the `temporal` library](../reference/language.md#142-shipped-libraries-lib),
  [arithmetic](../reference/language.md#7-arithmetic-and-comparisons),
  [testing and expectations](../reference/language.md#12-testing-and-expectations)
- [LE Views](../tutorials/views.md) and [the editor](../guide/editor.md)
- Oracle's OIPA documentation:
  - [OIPA XML Configuration Guide](https://docs.oracle.com/cd/F25688_01/xml_guide/Content/introduction/index.htm)
  - [MathVariable Element](https://docs.oracle.com/cd/E59346_01/xml_guide/content/math_elements/mathvariable_element.htm)
  - [Math Pane](https://docs.oracle.com/cd/E40981_01/rules_palette/Content/Transactions/Math_Pane.htm) (Rules Palette)

*Oracle is a registered trademark of Oracle and/or its affiliates. Logical English is
not a product of Oracle, and Oracle does not endorse Logical English.*
