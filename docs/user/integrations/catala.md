# Catala and Logical English

*Kind: migration guide · Audience: Catala developers · Status: current (checked 2026-12-08)*

This guide is for people who write Catala and want to know what their programs
become in Logical English (LE). We assume that you know Catala well, including
scopes, default logic and its exceptions, test scopes and the literate style,
and we explain only the Logical English side. The translator reads a program
in the English or the French dialect, with its test scopes, and writes a
*twin* (see [the ideas you will meet](index.md#the-ideas-you-will-meet)): each
scope variable becomes a rule that cites the section of the law it formalises,
and each test scope becomes a *scenario*, a named set of facts with the
answers that the test asserts. A French program becomes a program in
Français Logique, the French form of Logical English, and the way back writes a
Logical English program as a Catala module whose test scopes run on Catala's
interpreter. Some constructs, mainly folds and lists built inside a definition,
are not translated yet; [What is not translated](#what-is-not-translated)
lists them.

## At a glance

| | |
|---|---|
| Reads | `.catala_en` and `.catala_fr` files, or a zip of a module's files with its test files. The Polish dialect is not read |
| Writes | A Logical English program (in English for `.catala_en`, in Français Logique for `.catala_fr`), its ledger, and a copy of the Catala files in `sources/`. The other way: one `.catala_en` module |
| Needs | Nothing outside Logical English to open a file. Catala itself to run an exported module |
| Checked against | Catala's interpreter, nightly build of 22 August 2026 (`1.2.0+git20260822r08832f46b`), and the exception trees that Catala's compiler reports |
| Result | 129 expected answers agree and 15 are pending, in nine programs; 42 test scopes pass on the way back. See [How the translation was checked](#how-the-translation-was-checked) |
| Twins | `examples/migration/catala/`: twelve programs from `catala-examples`, and the small example below |
| Licence of the twins | Apache-2.0, the licence of `catala-examples` |

## A small example

None of the programs in `catala-examples` is small enough to print whole, so
we cut a miniature from the monthly base of the family allowances
(`Bmaf.catala_fr`) and rewrote it in English Catala. It keeps two of the five
dated definitions of `montant` and adds one test scope of our own. You can
[download the file](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/examples/migration/catala/monthly_base/sources/monthly_base.catala_en):

<!-- from: examples/migration/catala/monthly_base/sources/monthly_base.catala_en -->
~~~
# Monthly base of the family allowances

A miniature cut from `base_mensuelle_allocations_familiales/Bmaf.catala_fr`
of catala-examples (Apache-2.0, commit e67e424) and rewritten in English
Catala: two of its five dated definitions (the second without its end
date), and one test of our own.

```catala-metadata
declaration scope MonthlyBase:
  input current_date content date
  output amount content money
```

## Instruction DSS/SD2B/2019/65 of 25 March 2019

The monthly base used to compute the family allowances is raised from
€411.92 to €413.16 on 1 April 2019.

```catala
scope MonthlyBase:
  definition amount
  under condition
    current_date >= |2019-04-01| and current_date < |2020-04-01|
  consequence equals $413.16
```

## Instruction DSS/SD2B/2020/33 of 18 February 2020

The monthly base is raised from €413.16 to €414.40 on 1 April 2020.

```catala
scope MonthlyBase:
  definition amount
  under condition current_date >= |2020-04-01|
  consequence equals $414.40
```

## Test

```catala
#[test]
declaration scope TestMonthlyBase:
  monthly_base scope MonthlyBase

scope TestMonthlyBase:
  definition monthly_base.current_date equals |2020-06-15|
  assertion monthly_base.amount = $414.40
```
~~~

In a Catala project, once `clerk start` has set up the standard library,
`catala interpret monthly_base.catala_en --scope=TestMonthlyBase` reports
"Computation successful!". Opened in Logical English, the file becomes the
following twin. We print it as the translator wrote it, without its first
eleven lines, which name the source and give the disclaimer that every twin
carries:

<!-- from: examples/migration/catala/monthly_base/monthly_base.le lines 12-37 -->
```
the target language is: prolog.

the functions are:
    the amount is *an amount*.
    the current date is *a date*; scenario element.

the knowledge base cat_monthly_base includes:


% monthly_base — cat:monthly_base
the text of "Instruction DSS/SD2B/2019/65 of 25 March 2019; Instruction DSS/SD2B/2020/33 of 18 February 2020" is at "sources/cat/monthly_base.yaml".

rule amount with provenance "Instruction DSS/SD2B/2019/65 of 25 March 2019; Instruction DSS/SD2B/2020/33 of 18 February 2020":
the amount is an amount N if
    the current date >= 2019-04-01
    and the current date < 2020-04-01
    and N = 413.16
    otherwise the current date >= 2020-04-01
    and N = 414.4.

scenario TestMonthlyBase is, as stated in "sources/cat/monthly_base.test.yaml" at case 1:
    the current date is 2020-06-15.
    q_amount expects answers ["the amount is 414.4"].

query q_amount is:
    the amount is which amount.
```

For a reader new to Logical English, the parts are these:

- `the target language is: prolog.` is the first statement of every
  program; it also says which language the program is written in.
- `the functions are:` declares the sentence patterns of the program, one per
  scope variable, with the type of each argument in asterisks (see the
  [glossary](../reference/glossary.md)). Each has the form `... is *a value*`,
  so it is a *function*: a rule can write its value where it uses it, as
  `the current date >= 2019-04-01`. `; scenario element` marks the input:
  each scenario states it, and no rule concludes it.
- `the knowledge base cat_monthly_base includes:` opens the rules.
- `the text of "…" is at "…"` says where the text of the cited headings is
  kept, so that the editor can open it from a citation.
- `rule amount with provenance "…":` names the rule after the Catala variable
  and cites the headings of the literate sections that its definitions sit
  under.
- A capital letter (`N`) is a logical variable: `N = 414.4` gives the amount
  its value. `the current date >= 2019-04-01` tests the date that the scenario
  states; the full form, `the current date is a date D and D >= 2019-04-01`,
  means the same.
- The two definitions of `amount` became one rule whose parts are joined by
  `otherwise`, in the order of the file: a part is used only when the parts
  before it do not apply.
- The test scope became the scenario `TestMonthlyBase`, and its assertion
  became the answer the scenario expects, `q_amount expects answers [...]`.
  `$414.40` is written `414.4`, because Logical English numbers carry no
  currency.

The query `q_amount` in the scenario `TestMonthlyBase` gives one answer,
"the amount is 414.4". Its explanation, which the editor shows as a tree that
opens one level at a time, reads as follows when written out:

```
the amount is 414.4, because
    it is not the case that the current date is a date and a date is after or
        equal to 2019-04-01 and the current date is a date and a date is
        before 2020-04-01
        (because 2020-06-15 is before 2020-04-01 fails)
    and the current date is 2020-06-15, as stated in
        "sources/cat/monthly_base.test.yaml" at case 1
    and 2020-06-15 is after or equal to 2020-04-01
    and 414.4 = 414.4
```

An explanation reads a comparison of dates in words: `<` as "before" and
`>=` as "after or equal to". The first line under the answer shows the
`otherwise`: the second part applies because the first does not.

The ledger (`monthly_base.ledger.md`) marks `amount` as *approximated*. Its two
definitions sit at the same level, so where both applied Catala would stop
with a conflict and the twin would take the first. Here the two conditions
cannot hold together, so the note is a caution and not a difference (see
[Differences in meaning](#differences-in-meaning)).

## Try it

To open the example, follow
[this link](/editor/index.html?example=migration/catala/monthly_base/monthly_base)
and go to step 4. Opening a published twin runs no translator, so it needs no
sign-in. To open a Catala program of your own, you need a translator: on the
hosted service the translators are available to every signed-in visitor (see
[the sign-in](index.md#the-ideas-you-will-meet)).

1. Select **File ▸ Open…** (or **File ▸ Import from Another System…**).
2. Choose a `.catala_en` or `.catala_fr` file, or a zip of a module's files
   with its test files.
3. Read the notes that open with the twin. They count the scope variables,
   the ledger's verdicts and the test assertions that the twin reproduces.
4. In the **Scenario** and **Query** pickers above the program, choose a
   scenario and a query (see [the editor guide](../guide/editor.md)), and
   click **Query**.
5. Click an answer to open its explanation.
6. Select **File ▸ Show the Original…** to see the Catala files beside the
   twin.

The program's scopes are those that no other scope calls, test scopes aside.
Catala is not run on an upload, so the expected answers are your test
scopes' own assertions.

## How Catala maps to Logical English

The table follows the order of a Catala program. Examples in French are from
the French twins, which use the keywords of Français Logique (`si`, `et`,
`sinon`) and write a decimal comma.

| Catala | Logical English | Note |
|---|---|---|
| `input x content money` | the template `the x is *an amount*`, marked `scenario element` | A fact that each scenario states |
| `output` or `internal` `y content money` | the template `the y is *an amount*`, and one rule that concludes it | |
| a variable with the `context` qualifier (`context x`, `context output x`) | a rule whose first part is the value a scenario gives (`the gain cap given is N`), `otherwise` the scope's definition | In a sub-scope, the caller's definition replaces it |
| a variable of type `condition` (`rule c under condition … consequence fulfilled`) | `the rule <scope> <c> holds`; in French, `la condition … est remplie` | |
| a variable of type `boolean` | a sentence that holds or not: `the case is property` | |
| `definition x under condition c consequence equals e` | one part of x's rule: the conditions c, then `N = e` | |
| several definitions of one variable, `label` and `exception` | one rule, its parts joined by `otherwise` | See [Exceptions](#exceptions) |
| several definitions of one variable whose conditions compare the same inputs with constants (a value by date and by residence) | a decision table and one rule that looks the value up in it; of unique match when the definitions are all at one level (`la table brut_horaire est, avec correspondance unique`, since 13 December 2026), of first match otherwise | `smic`: 399 lines became 207. The way back to Catala reads the table as the definitions again |
| `if … then … else`, `match … with pattern` | `otherwise` | |
| an enumeration without content | a text: `the discount type is "Property"`; `x = A or x = B` becomes `… is in ["A", "B"]` | |
| a structure, an enumeration whose cases carry a value | one fact per leaf, named after the fields and cases that lead to it | See [Structures and enumerations](#structures-and-enumerations) |
| `definition x of child` (a parameter of a structure type) | a rule about an individual: `un enfant … remplit la condition droit ouvert si …` | Each child of a test is a scenario |
| a list of structures | each element an individual, with a fact that it is in the list | A sum, `nombre de` and a filter become a sum, a count and a condition over those individuals |
| a function of a list (`f of periods`) | inlined where it is called, as a sum over the elements | See [A function of a list](#a-function-of-a-list) |
| a variable in states (`état`) | one rule per state, each reading the one before; the last state has the variable's name | |
| a function of a value, a function declared outside the scopes | one rule per argument it is called with; a function outside the scopes is inlined | |
| a sub-scope (`p scope S2`) | S2's rules, copied under the instance name p | |
| `résultat de S avec {…}.x` | inlined, when S's x has one definition without conditions | |
| money, decimal, integer, percentage | numbers | See [Differences in meaning](#differences-in-meaning) for rounding |
| a date, a duration | a date (`2019-04-01`); `*a date* is *a number* months after *a date*` (a year is 12 months); `… days after …` | See [Differences in meaning](#differences-in-meaning) for ambiguous dates |
| a test scope (`#[test]`) | a scenario, each `assertion` an expected answer | |
| folds, lists built inside a definition | a residue block | See [What is not translated](#what-is-not-translated) |

### Exceptions

Default logic is where a reader of a twin most needs to see what happened.
The translator flattens each variable's exception tree into one priority
order, depth first: a definition's exceptions come before it, exceptions to
exceptions before those, and siblings (definitions at the same level) in the
order of the source, labelled exception groups before unlabelled exceptions.
The order becomes a chain of `otherwise`. Where Catala would report a
conflict between siblings, the twin therefore takes the first one that
applies, except where all of a variable's definitions are siblings and form
a table: that table is of unique match, and a conflict is an error, as in
Catala; see [Differences in meaning](#differences-in-meaning).

In section 121 of the United States tax code, the gain cap of a joint return
is the first person's cap:

<!-- from: examples/migration/catala/section_121/sources/us_tax_code/section_121.catala_en lines 243-244 -->
```
scope Section121TwoPersons:
  definition gain_cap equals section121Person1.gain_cap
```

and an exception raises it to $500,000 when the conditions of paragraph
(2)(A) hold:

<!-- from: examples/migration/catala/section_121/sources/us_tax_code/section_121.catala_en lines 305-309 -->
```
  exception
  definition gain_cap
  under condition section_121_b_2_A_condition
  consequence equals
    $500,000
```

`gain_cap` is also declared `context`, so a test may give its value. The twin
writes all three in one rule, most specific first:

<!-- from: examples/migration/catala/section_121/section_121.le lines 328-333 -->
```
rule section121_two_persons_gain_cap with provenance "(1) In general; (A) $500,000 Limitation for certain joint returns":
the section121 two persons gain cap is an amount N if
    the section121 two persons gain cap given is N
    otherwise the rule section121 two persons section 121 b 2 A condition holds
    and N = 500000
    otherwise the section121 two persons section121Person1 gain cap is N.
```

`section_121_b_2_A_condition` is a variable of type `condition`, so its
template is `the rule … holds`. The translator takes the tree of exceptions
from its own reading of the source. That reading was compared with the tree
that Catala's compiler reports (`catala exceptions`) for the 46 variables of
the published programs outside the housing allowance, with no difference. The
housing allowance is checked by its answers instead, because the compiler's
command takes minutes and about 4 GB of memory for each of its variables.

### Structures and enumerations

A structure, or an enumeration whose cases carry a value, is not kept as one
value. Each leaf of it becomes a fact of its own, named after the path of
fields and cases that leads to it. Section 121 declares a return type whose
cases carry structures:

<!-- from: examples/migration/catala/section_121/sources/us_tax_code/section_121.catala_en lines 50-68 -->
```
declaration structure PersonalData:
  data property_ownage content list of Period
  data property_usage_as_principal_residence
    content list of Period
  data other_section_121a_sale content OtherSection121aSale

declaration structure JointReturn:
  data person1 content PersonalData
  data person2 content PersonalData

declaration structure DeadSpouseInfo:
  data return content PersonalData
  data date_of_spouse_death content date
  data death_spouse_info_at_time_of_death content PersonalData

declaration enumeration ReturnType:
  -- SingleReturn content PersonalData
  -- JointReturn content JointReturn
  -- SingleReturnSurvivingSpouse content DeadSpouseInfo
```

Its test `Test6` gives a joint return of two persons:

<!-- from: examples/migration/catala/section_121/sources/us_tax_code/tests/test_section_121.catala_en lines 146-158 -->
```
scope Test6:
  definition scope121.date_of_sale_or_exchange equals data_.date_of_sale_or_exchange
  definition scope121.return_date equals data_.return_date
  definition scope121.gain_from_sale_or_exchange_of_property equals
    data_.gain_from_sale_or_exchange_of_property
  definition scope121.return_type equals
    T.ReturnType.JointReturn content (
      T.JointReturn {
        -- person1: data_.person_ok_1
        -- person2: data_.person_ok_2
      }
    )
  assertion scope121.income_excluded_from_gross_income = $350,000
```

The scenario of the twin states the same return leaf by leaf. A list leaf,
such as a person's periods of ownership, becomes one fact per element, and
each period is an individual with its own begin and end:

<!-- from: examples/migration/catala/section_121/section_121.le lines 673-694 -->
```
scenario Test6 is, as stated in "sources/cat/section_121.test.yaml" at case 6:
    period_1 is a period.
    the begin of period_1 is 2017-01-01.
    the end of period_1 is 2021-01-01.
    period_1 is in section121 two persons return type JointReturn person1 property ownage.
    period_1 is in section121 two persons return type JointReturn person1 property usage as principal residence.
    period_1 is in section121 two persons return type JointReturn person2 property ownage.
    period_2 is a period.
    the begin of period_2 is 2015-01-01.
    the end of period_2 is 2017-01-02.
    period_2 is in section121 two persons return type JointReturn person2 property usage as principal residence.
    period_3 is a period.
    the begin of period_3 is 2019-01-01.
    the end of period_3 is 2020-01-01.
    period_3 is in section121 two persons return type JointReturn person2 property usage as principal residence.
    the section121 two persons date of sale or exchange is 2021-01-01.
    the section121 two persons gain from sale or exchange of property is 350000.
    the section121 two persons return date is 2021-01-01.
    the section121 two persons return type is "JointReturn".
    the section121 two persons return type JointReturn person1 other section 121 a sale is "NoOtherSaleWhereSection121aApplied".
    the section121 two persons return type JointReturn person2 other section 121 a sale is "NoOtherSaleWhereSection121aApplied".
    q_section121_two_persons_income_excluded_from_gross_income expects answers ["the section121 two persons income excluded from gross income is 350000"].
```

The case itself becomes a text, `the section121 two persons return type is
"JointReturn"`: a rule that matches on the return type tests that text and
then reads the leaves of the case.

### A function of a list

Section 121 defines a function that sums the qualifying parts of a list of
periods, and calls it with each of the person's two lists:

<!-- from: examples/migration/catala/section_121/sources/us_tax_code/section_121.catala_en lines 179-198 -->
```
  definition aggregate_periods_from_last_five_years of periods equals
    Duration.sum of
      (
        map each period among periods to
          if date_of_sale_or_exchange <= period.begin + 5 year then
            period.end - period.begin
          else
            (
              if date_of_sale_or_exchange >= period.end + 5 year then
                0 day
              else ((period.end + 5 year) - date_of_sale_or_exchange)
            )
      )

  # Regulation 1.121-1(c)(1): 2 years = 730 days
  # Regulation 1.121-1(c)(1): the periods of ownage and usage
  # don't have to overlap
  rule requirements_ownership_met
  under condition aggregate_periods_from_last_five_years of property_ownage >= 730 day
  consequence fulfilled
```

The twin has no separate rule for the function. Each call is inlined as a sum
over the elements of the list it is given; this is the call on
`property_ownage`:

<!-- from: examples/migration/catala/section_121/section_121.le lines 277-297 -->
```
rule section121_single_person_requirements_ownership_met with provenance "(a) Exclusion":
the rule section121 single person requirements ownership met holds if
    a number U is the sum of each N such that
        a period is in section121 single person property ownage
        and the section121 single person date of sale or exchange is a date D
            and the begin of the period is a second date
            and a date M is 60 months after the second date
            and D <= M
            and the begin of the period is a fourth date
            and the end of the period is a fifth date
            and the fifth date is a number N days after the fourth date
            otherwise the section121 single person date of sale or exchange is a date K
                and the end of the period is a date P
                and a date Q is 60 months after P
                and K >= Q
                and N = 0
            otherwise the section121 single person date of sale or exchange is a date R
                and the end of the period is a date S
                and a date T is 60 months after S
                and T is N days after R
    and U >= 730.
```

The `if … else` inside the `map` became an `otherwise` chain inside the sum,
`5 year` became 60 months, and a difference of two dates became
`… days after …`.

## Differences in meaning

The twin and Catala give the same answers wherever Catala gives one, except
for the rounding and date cases at the end of this section. They differ in
what happens where Catala stops.

Where two definitions at the same level both apply, Catala stops with a
conflict. When all of a variable's definitions are at one level and form a
table, the twin's table is of unique match, and the twin stops with an error
that names the two rows (`unique_violation(brut_horaire, [18, 20])`).
Elsewhere the twin gives the answer of the first one. The ledger marks as
*approximated* every variable where this can happen. We found one real case.
The example of the minimum wage (`Smic.catala_fr`) starts the amount of the
decree of 23 October 2024 for Mayotte on 1 January 2024, while the decree
applies from 1 November, so from January to October 2024 two amounts apply
for Mayotte. Catala stops on the generated case for Mayotte in mid-2024. The
twin has no scenario for that case, and the reason is kept with the case in
`smic/sources/cat/smic.test.yaml`: "Catala stops with a conflict: two
definitions apply at once".

Where no definition applies, the pinned build of Catala stops with "no
applicable rule to define this variable in this situation", and the twin
gives no answer. In the small example, a date before 1 April 2019 does this
on both sides.

An `assertion` inside a scope, as opposed to one in a test scope, is not
checked by the twin. The translator can write these assertions as integrity
constraints, but does not by default: Logical English checks every
constraint on every answer, and on the housing allowance five such
constraints made four of its nine test scopes stop answering (three ran out
of time, one out of stack).

Logical English has one kind of number. The translator follows Catala's
types where Catala rounds: an amount multiplied or divided by a decimal is
rounded to the cent, half away from zero, and an amount divided by an amount
is a decimal and is not rounded. The twin computes in binary floating point,
whereas Catala computes exactly, so a product that falls exactly on half a
cent can round the other way: `$1.00 * 1.005` is $1.01 in Catala and 1 in the
twin.

Adding months or years to a date can be ambiguous (31 January plus one
month). Catala stops with an error on such a date unless the scope declares
`date round down` or `date round up` (in French, `date arrondi inférieur` or
`date arrondi supérieur`). The twin always behaves as `date round down`: it
goes to the last day of the shorter month. The translator does not read the
declaration, so a scope that declares `date round up` can differ on such a
date. The age checks of `prologue_france` (`France.catala_fr`), which several
of the French twins use, declare `date arrondi supérieur`; for a person born
on 29 February, the twin reaches an age one day before Catala does.

## What is not translated

Where the translator cannot read a definition, it keeps the definition's Catala
text in the twin as a *residue block* (see
[the ideas you will meet](index.md#the-ideas-you-will-meet)), with the reason
and the sentence that a translation must conclude. All the residue blocks of
the published twins are in five programs of the housing allowance, 32 blocks
in all, and the translator gives these reasons for them:

| Reason in the residue block | Blocks |
|---|---|
| a function call | 16 |
| a list transformed | 6 |
| a list filtered | 4 |
| a list | 2 |
| a test over the elements of a list | 2 |
| the field of a structure | 2 |

Two constructs of the housing allowance account for much of this: a list
built inside a definition, and a list of an enumeration whose cases carry
structures (the household's dependants), whose elements have no structure
type to become individuals of. Folds over a list are not translated either.

A scenario's expected answer that depends on a residue block is *pending*: the
twin keeps it in the scenario as a comment that names the block, and it
counts neither as an agreement nor as a difference. In the published twins
15 expected answers are pending: 4 in `apl_foyer` and 8 in `apl_accession`,
which depend on the same block (the `équivalence loyer minimale`), and 3 in
the two eligibility programs. When you translate a residue block by hand,
keep the sentence that it names as its conclusion and remove the `%` before
the pending answers, so that the scenario checks them again.

## Back to Catala

**File ▸ Export to Another System…**, then **Catala**, writes a Logical
English program as one Catala module in the English dialect. On the hosted
service the exporters, like the translators, need the sign-in. This is what
the exporter writes for the twin of the small example:

<!-- from: examples/migration/catala/monthly_base/exported/Cat_monthly_base.catala_en -->
~~~
> Module Cat_monthly_base

# Written from a Logical English program

Written by Logical English's translator (LE2 migration/catala).

```catala
declaration scope Program:
  input current_date content date
  output amount content decimal

scope Program:
  # Logical English line 25
  definition amount equals
    (if ((current_date >= |2019-04-01|) and (current_date < |2020-04-01|)) then 413.16 else (if (current_date >= |2020-04-01|) then 414.4 else impossible))
```


## Test 1: TestMonthlyBase

```catala
#[test]
declaration scope Test1:
  output program scope Program

scope Test1:
  definition program.current_date equals |2020-06-15|
  assertion program.amount = 414.4
```
~~~

The module runs with `catala interpret Cat_monthly_base.catala_en
--scope=Test1`, set up as for the source above, and its test scope holds.
Compared with a module written by hand, it differs in six ways:

1. There is one scope, `Program`, whose inputs are the program's inputs and
   whose outputs are the values and conditions that its rules conclude.
2. The `otherwise` chain comes back as nested `if … then … else` in a single
   definition, so the exceptions of the original are not restored as
   `label` and `exception`.
3. A rule whose last part has conditions ends in `impossible`. Catala raises
   an error there ("\"impossible\" computation reached"), where the original
   would have reported that no definition applies. The case is the same; the
   message is not.
4. An amount is written as a `decimal`, not as `money`. This is a real loss:
   the module no longer rounds an amount to the cent by itself. Where the
   twin rounded, the rounding comes back as `round of (x * 100.0) / 100.0`,
   so the answers are the same; but a Catala program that calls the module
   must convert its outputs with `money of`, and anything you add to the
   module computes with decimals.
5. Each scenario becomes a test scope. The test scope declares the scope it
   tests as `output program scope Program`, so that `catala interpret` prints
   the values it computed; the source's `monthly_base scope MonthlyBase`
   declares the same thing as an internal sub-scope, which is why that run
   prints only "Computation successful!".
6. An input whose scenarios give it words becomes an enumeration of those
   words; a rule about an individual, such as a child, becomes a definition
   that depends on a structure; and a number of months added to a date
   becomes a Catala duration.

The exporter refuses a program that it cannot write, lists the reasons, and
links each reason to its line. It refuses sums and counts over the things
related to a case, values with dates, rounding up or down, and absolute
values. It also refuses an `otherwise` chain nested inside a rule's
conditions, one that computes a value used further on, when its last part
has conditions, because the `if … then … else` it would become needs a
last branch. The rule's own chain may end with conditions, as in the small
example, where the exporter writes `impossible`.

The exporter does not yet recognise a residue block. A value that a residue
block should conclude becomes an input of the scope, and the test scopes give
it the value 0, so translate the residue before you export a twin.

## How the translation was checked

When the twins were built, on 9 to 11 October 2026, each test scope was run
by Catala's interpreter (the build named under [At a glance](#at-a-glance)),
and every test scope that the twins check held there. Two programs, the
minimum wage and the monthly base, have no test scopes of their own; for them
we made cases from the middle of each period that their texts define (and
three regions for the minimum wage), ran them on the interpreter, and took
its answers as the expected answers. The example suite of LE2 then runs every
twin against those answers; the figures below are from its run of 7 December
2026 (`testSuiteCoreStatus.txt`). The way back was checked by running each
exported test scope on the same interpreter
(`migration/catala/runs/roundtrip.txt`).

| Program (in `catala-examples`) | Dialect | Expected answers, all agreeing | Pending | Exported back: test scopes passing on Catala |
|---|---|---|---|---|
| Section 132, qualified employee discounts (`section_132`) | English | 8 (3 test scopes) | 0 | 3 of 3 |
| Section 121, sale of a principal residence (`section_121`) | English | 6 (one and two persons) | 0 | refused: a sum over a list of periods |
| Minimum wage, 2019 to 2024 (`smic`) | French | 29 (generated cases) | 0 | 29 of 29 |
| Monthly base of the family allowances (`bmaf`) | French | 6 (generated cases) | 0 | 6 of 6 |
| Family benefits, eligibility (`prestations_familiales`) | French | 4 (one case per child) | 0 | 4 of 4 |
| Housing allowance, rental calculation (`apl_locatif`) | French | 49 (9 test scopes) | 0 | refused: two nested `otherwise` chains |
| Housing allowance, residence (`apl_foyer`) | French | 14 | 4 | not exported: residue |
| Allocation de logement, rented home (`al_locatif`) | French | 5 | 0 | refused: a nested `otherwise` chain |
| Housing allowance, purchase of a home (`apl_accession`) | French | 8 | 8 | not exported: residue |
| Housing allowance, eligibility (`eligibilite_apl`, `eligibilite_al`) | French | 0 | 3 | not exported: residue |
| Housing allowance, the whole calculator (`calculette_globale`) | French | none: its two test scopes are not scenarios yet | 0 | not exported: residue |

In all, the twins gave the same answer as Catala's interpreter for all 129
expected answers that could be checked, across nine programs. Another 15
expected answers are pending, for the reasons given in
[What is not translated](#what-is-not-translated), and three programs give no
checked answer yet. The four programs that export pass all 42 of their test
scopes on the interpreter. The small example passes on all three counts: its
test scope on Catala, its scenario in the twin, and the exported module's test
scope on Catala.

## The published twins

`examples/migration/catala/` holds twelve twins of programs in
`catala-examples` (commit `e67e424` of 30 June 2026, by the Catala team and its
contributors, Apache-2.0), and the small example `monthly_base/`. Each twin has
its ledger (`<name>.ledger.md`) and a `sources/` folder. In `sources/` the
`.catala_en` and `.catala_fr` files are unchanged copies of the files the twin
was read from, a selection and not the whole example; `sources/cat/` holds two
files that the translator wrote, the rules as it read them and the test cases,
which the scenarios cite. The twins are under Apache-2.0, as is this
repository. The translator itself, how to rebuild the twins and the record of
its development are in [`migration/catala/README.md`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/catala/README.md).

## See also

- Catala: [catala-lang.org](https://catala-lang.org), [the Catala book](https://book.catala-lang.org/), [catala-examples](https://github.com/CatalaLang/catala-examples)
- [Other systems: importing and exporting](index.md), and [the gallery](gallery.md) of all the translators
- [Logical English in other languages](../guide/languages.md), for Français Logique
- [The language reference](../reference/language.md), for templates, rules, `otherwise` and scenarios
