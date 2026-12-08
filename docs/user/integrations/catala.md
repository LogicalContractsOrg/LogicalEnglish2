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
| Needs | Nothing outside Logical English to open a file: the translator reads the Catala text and does not run Catala. To run an exported module, Catala itself |
| Checked against | Catala's interpreter, nightly build of 22 August 2026 (`1.2.0+git20260822r08832f46b`), and the exception trees that Catala's compiler reports |
| Result | All 129 checkable expected answers of nine programs agree; 15 more are pending. Four twins exported back pass all 42 of their test scopes on Catala's interpreter. Details in [How the translation was checked](#how-the-translation-was-checked) |
| Twins | `examples/migration/catala/`: twelve programs from `catala-examples`, and the small example below |
| Licence of the twins | Apache-2.0, the licence of `catala-examples` |

## A small example

None of the programs in `catala-examples` is small enough to print whole, so
we cut a miniature from the monthly base of the family allowances
(`Bmaf.catala_fr`) and rewrote it in English Catala. It keeps two of the five
dated definitions of `montant` and adds one test scope of our own:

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

Catala's interpreter runs the test scope with
`catala interpret monthly_base.catala_en --scope=TestMonthlyBase` and reports
"Computation successful!". Opened in Logical English, the file becomes the
following twin, printed whole as the translator wrote it:

<!-- from: examples/migration/catala/monthly_base/monthly_base.le -->
```
% monthly_base — Catala opened in Logical English (scopes MonthlyBase).
% Translated by LE2 migration/catala, from the files alone: Catala was not run.
%
% DISCLAIMER. This program was written by a translator from a program of another
% system. It is provided "as is", without warranty of any kind, express or
% implied, including any warranty that it is accurate, complete or fit for a
% particular purpose. The translation may be wrong: check it against its source
% before relying on it. It is not legal, tax, insurance, financial or other
% professional advice. Its authors accept no liability for any loss or damage
% arising from its use.

the target language is: prolog.

the templates are:
    the amount is *an amount*.
    the current date is *a date*; scenario element.

the knowledge base cat_monthly_base includes:


% monthly_base — cat:monthly_base
the text of "Instruction DSS/SD2B/2019/65 of 25 March 2019; Instruction DSS/SD2B/2020/33 of 18 February 2020" is at "sources/cat/monthly_base.yaml".

rule amount with provenance "Instruction DSS/SD2B/2019/65 of 25 March 2019; Instruction DSS/SD2B/2020/33 of 18 February 2020":
the amount is an amount N if
    the current date is a date D
    and D >= 2019-04-01
    and the current date is a date M
    and M < 2020-04-01
    and N = 413.16
    otherwise the current date is a date K
    and K >= 2020-04-01
    and N = 414.4.

scenario TestMonthlyBase is, as stated in "sources/cat/monthly_base.test.yaml" at case 1:
    the current date is 2020-06-15.
    q_amount expects answers ["the amount is 414.4"].

query q_amount is:
    the amount is which amount.
```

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

Each part of the Catala file has a counterpart in the twin:

- The scope declaration became two *templates*, the sentence patterns that
  name a relation and the types of its arguments (see the
  [glossary](../reference/glossary.md)). The input is marked `scenario
  element`, so each scenario states it; the output is concluded by a rule.
- The two definitions of `amount` became one rule whose parts are joined by
  `otherwise`, in the order of the file. The explanation shows what that
  means: the second part applies because the first one does not. Because the
  translator writes every reference to `current_date` as its own condition,
  the date is read twice in each part, which is verbose but means the same.
- The headings of the literate sections became the rule's provenance, which
  the editor shows beside the rule and in the explanation.
- The test scope became the scenario `TestMonthlyBase`, and its assertion
  became the answer the scenario expects. `$414.40` is written `414.4`,
  because Logical English numbers carry no currency and no trailing zero.
- The ledger (`monthly_base.ledger.md`) marks `amount` as *approximated*: two
  definitions sit at the same level, so where both applied Catala would stop
  with a conflict and the twin would take the first. Here the two conditions
  cannot hold together, so the note is a caution and not a difference (see
  [Differences in meaning](#differences-in-meaning)).

## Try it

On the hosted service the translators are available to every signed-in
visitor (see [the sign-in](index.md#the-ideas-you-will-meet)). To open a
Catala program of your own:

1. Select **File ▸ Open…** (or **File ▸ Import from Another System…**).
2. Choose a `.catala_en` or `.catala_fr` file, or a zip of a module's files
   with its test files.
3. Read the notes that open with the twin. They count the scope variables,
   the ledger's verdicts and the test assertions that the twin reproduces.
4. Choose a scenario and a query, and click **Query**.
5. Click an answer to open its explanation.
6. Select **File ▸ Show the Original…** to see the Catala files beside the
   twin.

The program's scopes are those that no other scope calls, test scopes aside.
Because Catala is not run on an upload, the expected answers are your test
scopes' own assertions. To try the example above instead, open
[the miniature](/editor/index.html?example=migration/catala/monthly_base/monthly_base)
and follow steps 4 to 6.

## How Catala maps to Logical English

The table follows the order of a Catala program. Examples in French are from
the French twins, which use the keywords of Français Logique (`si`, `et`,
`sinon`) and write a decimal comma.

| Catala | Logical English | Note |
|---|---|---|
| `input x content money` | the template `the x is *an amount*`, marked `scenario element` | A fact that each scenario states |
| `output` or `internal` `y content money` | the template `the y is *an amount*`, and one rule that concludes it | |
| `context x` | a rule whose first part is the value a scenario gives (`the gain cap given is N`), `otherwise` the scope's definition | In a sub-scope, the caller's definition replaces it |
| `condition c`, `rule c under condition … consequence fulfilled` | a sentence that holds or not: `the case is property`; in French, `la condition … est remplie` | |
| `definition x under condition c consequence equals e` | one part of x's rule: the conditions c, then `N = e` | |
| several definitions of one variable | one rule, its parts joined by `otherwise` in the order of the source | See [Exceptions](#exceptions) |
| `label` and `exception` | the exception's part first, then the part it overrides, joined by `otherwise` | See [Exceptions](#exceptions) |
| `if … then … else`, `match … with pattern` | `otherwise` | |
| an enumeration without content | a text: `the discount type is "Property"`; `x = A or x = B` becomes `… is in ["A", "B"]` | |
| a structure, an enumeration whose cases carry a value | one fact per leaf, named after the fields and cases that lead to it | Section 121's `ReturnType` |
| `definition x of child` (a parameter of a structure type) | a rule about an individual: `un enfant … remplit la condition droit ouvert si …` | Each child of a test is a scenario |
| a list of structures | each element an individual, with a fact that it is in the list | A sum, `nombre de` and a filter become a sum, a count and a condition over those individuals |
| a variable in states (`état`) | one rule per state, each reading the one before; the last state has the variable's name | |
| a function of a value, a function declared outside the scopes | one rule per argument it is called with; a function outside the scopes is inlined | |
| a sub-scope (`p scope S2`) | S2's rules, copied under the instance name p | |
| `résultat de S avec {…}.x` | inlined, when S's x has one definition without conditions | |
| money, decimal, integer, percentage | numbers | An amount multiplied by a rate is rounded to the cent, and `round of` to the unit, as in Catala |
| a date, a duration | a date (`2019-04-01`); `*a date* is *a number* months after *a date*`; `… days after …` | |
| a test scope (`#[test]`) | a scenario, each `assertion` an expected answer | |
| folds, lists built inside a definition | a residue block | See [What is not translated](#what-is-not-translated) |

### Exceptions

Default logic is where a reader of a twin most needs to see what happened, so
we show the order that the translator gives to an exception. In section 121
of the United States tax code, the gain cap of a joint return is the first
person's cap:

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

<!-- from: examples/migration/catala/section_121/section_121.le lines 331-336 -->
```
rule section121_two_persons_gain_cap with provenance "(1) In general; (A) $500,000 Limitation for certain joint returns":
the section121 two persons gain cap is an amount N if
    the section121 two persons gain cap given is N
    otherwise the rule section121 two persons section 121 b 2 A condition holds
    and N = 500000
    otherwise the section121 two persons section121Person1 gain cap is N.
```

A part after `otherwise` is used only when no part before it applies, which
is the meaning of an exception in Catala. The translator takes the tree of
exceptions from its own reading of the source, and that reading was compared
with the tree that Catala's compiler reports (`catala exceptions`) for the
46 variables of the published programs outside the housing allowance, with no
difference. The housing allowance is checked by its answers instead, because
the compiler's command takes minutes and about 4 GB of memory for each of
its variables.

## Differences in meaning

The twin and Catala give the same answers wherever Catala gives one. They
differ in what happens where Catala stops, and in a few details of types and
dates.

Where two definitions at the same level both apply, Catala stops with a
conflict, and the twin gives the answer of the first one. The ledger marks as
*approximated* every variable where this can happen. We found one real case.
The example of the minimum wage (`Smic.catala_fr`) starts the amount of the
decree of 23 October 2024 for Mayotte on 1 January 2024, while the decree
applies from 1 November, so from January to October 2024 two amounts apply
for Mayotte. Catala stops on that case; the twin leaves it out and records
Catala's reason.

Where no definition applies, Catala stops with "no applicable rule to define
this variable in this situation", and the twin gives no answer. In the small
example, a date before 1 April 2019 does this on both sides.

An `assertion` inside a scope, as opposed to one in a test scope, is not
checked by the twin. The translator can write these assertions as integrity
constraints, but does not by default: Logical English checks every
constraint on every answer, and on the housing allowance five such
constraints made four of its nine test scopes stop answering (three ran out
of time, one out of stack).

Logical English has one kind of number, so money, decimals and integers are
not told apart; rounding follows Catala where Catala rounds implicitly (an
amount times a rate, to the cent). Finally, Catala and Logical English round
differently when a month is added to the 31st, so a date at the end of a
month can differ.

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
keep the sentence that it names as its conclusion and remove the `%` before the
pending answers, so that the scenario checks them again.

## Back to Catala

**File ▸ Export to Another System…**, then **Catala**, writes a Logical
English program as one Catala module in the English dialect. The module has
one scope, `Program`, whose inputs are the program's inputs and whose outputs
are the values and conditions that its rules conclude; each scenario becomes
a test scope. This is what the exporter writes for the twin of the small
example:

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

Its test scope runs with `clerk test`, or with
`catala interpret Cat_monthly_base.catala_en --scope=Test1`, and holds. Notice
three things. The `otherwise` chain comes back as nested
`if … then … else`, not as separate definitions, so the exceptions of the
original are not restored as `exception` declarations. A rule with no last
`otherwise` ends in `impossible`, Catala's own empty default. An amount is
written as a `decimal`, not as `money`. In addition:

- an input whose scenarios give it words becomes an enumeration of those
  words;
- a rule about an individual, such as a child, becomes a definition that
  depends on a structure, and each scenario asserts it of the individual it
  describes;
- a number of months added to a date becomes a Catala duration.

The exporter refuses a program that it cannot write, lists the reasons, and
links each reason to its line. It refuses sums and counts over the things
related to a case, values with dates, rounding up or down, absolute values,
and a nested `otherwise` chain whose last part has conditions.

The exporter does not yet recognise a residue block. A value that a residue
block should conclude becomes an input of the scope, and the test scopes give
it the value 0, so translate the residue before you export a twin.

## How the translation was checked

The expected answers come from Catala's interpreter, in the build named
under [At a glance](#at-a-glance). When the twins were built, on 9 to 11 October 2026, each test scope was run
by Catala's interpreter, and every test scope that the twins check held
there. Two programs, the minimum wage and the monthly base, have no
test scopes of their own; for them we made cases from the middle of each period
that their texts define (and three regions for the minimum wage), ran them on
the interpreter, and took its answers as the expected answers. The example
suite of LE2 then runs every twin against those answers; the figures below
are from its run of 7 December 2026 (`testSuiteCoreStatus.txt`).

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
checked answer yet. The export was checked by running each exported test
scope on the same interpreter (`migration/catala/runs/roundtrip.txt`): the
four programs that export pass all 42 of their test scopes. The refusal of
`al_locatif` was found on 8 December 2026.

The small example was checked on 8 December 2026: its test scope holds on
Catala's interpreter, its twin passes its scenario, and the exported module's
test scope holds.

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
its development are in [`migration/catala/README.md`](../../../migration/catala/README.md).

## See also

- Catala: [catala-lang.org](https://catala-lang.org), [the Catala book](https://book.catala-lang.org/), [catala-examples](https://github.com/CatalaLang/catala-examples)
- [Other systems: importing and exporting](index.md), and [the gallery](gallery.md) of all the translators
- [Logical English in other languages](../guide/languages.md), for Français Logique
- [The language reference](../reference/language.md), for templates, rules, `otherwise` and scenarios
