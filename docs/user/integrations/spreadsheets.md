# Spreadsheets and Logical English

*Kind: migration guide · Audience: analysts who build and maintain Excel workbooks · Status: current (checked 2026-12-08)*

This guide is for you if you build or maintain workbooks in Microsoft Excel
and want the rules that a workbook calculates as a Logical English (LE)
program, which explains each of its answers in sentences. When you open an
`.xlsx` or `.xlsm` workbook in the LE editor, the spreadsheet translator
writes its *twin*: each formula becomes a rule, with the formula above it as
a comment, each lookup range becomes a decision table, each input cell
becomes a fact that a scenario states, and the values that the workbook
calculates become the expected answers of those scenarios. If the workbook
must stay the authority, a program can instead keep it as it is and ask it
for an answer, as a service. There is no way back from LE to a workbook. The
words *twin*, *ledger*, *residue block* and *pending answer* are defined in
[the ideas you will meet](index.md#the-ideas-you-will-meet).

## Contents

- [At a glance](#at-a-glance)
- [Will it work on my workbook?](#will-it-work-on-my-workbook)
- [A small example](#a-small-example)
- [Try it](#try-it)
- [How a workbook maps to Logical English](#how-a-workbook-maps-to-logical-english)
- [Differences in meaning](#differences-in-meaning)
- [What is not translated](#what-is-not-translated)
- [Asking a workbook instead](#asking-a-workbook-instead)
- [How the translation was checked](#how-the-translation-was-checked)
- [The published twins](#the-published-twins)
- [See also](#see-also)

## At a glance

| | |
|---|---|
| Reads | an Excel workbook, `.xlsx` or `.xlsm`. An `.xls` or `.ods` file is refused: save it as `.xlsx` first |
| Writes | one LE program, with the workbook unchanged in `sources/` and a ledger of every input, constant, lookup range and formula. At the end of the program, a comment holds a draft of the program that would ask the workbook instead |
| Back to Excel | none |
| Asking the workbook | a rule can ask a workbook in the program's folder for an answer: see [Asking a workbook instead](#asking-a-workbook-instead) |
| Needs | no Excel. The server needs Node.js 18 or later with the sheet engine's two packages, Formualizer 0.11.1 (an open-source engine for Excel formulas, not a Microsoft product) and fflate 0.8.2 |
| Checked against | the values that Excel saved in each workbook, and new cases that Formualizer calculated from the workbook |
| Result | seven workbooks, ledgers of 13 October 2026: 2,588 values agree with the workbook's, none differ, 484 are pending. See [How the translation was checked](#how-the-translation-was-checked) |
| Twins | `examples/migration/spreadsheet/` |
| Licence of the twins | the published calculator is a work of the United States Government, in the public domain; the small test workbook below is ours, under the Apache License 2.0 |

## Will it work on my workbook?

The translator reads the classic formula language: `IF`, the lookup
functions, arithmetic, the aggregates and dates (the full list is in [the
mapping](#how-a-workbook-maps-to-logical-english)). A formula that uses
anything else becomes a residue block, and the outputs that depend on it are
not checked. Before you open a workbook, look for these:

| In your workbook | What the translator does | What you can do |
|---|---|---|
| `XLOOKUP`, `IFS`, `LET`, `LAMBDA`, `OFFSET`, `INDIRECT`, `DATE`, `TODAY`, `EOMONTH`, text functions, `&` | a residue block | rewrite the formula with `IF`, `VLOOKUP` or `INDEX` and `MATCH` before you open the workbook; or translate the block by hand; or ask the workbook as a service |
| structured references (`Tbl[Amount]`), dynamic arrays and spill references (`A1#`), links to another workbook | a residue block | use ordinary cell ranges; copy the linked values into the workbook |
| whole-column ranges (`SUMIF(A:A,">150")`) | a residue block: the range is not trimmed to the cells in use | use a bounded range, such as `A2:A400` |
| `SUMIF`, `COUNTIF`, `SUM` over more than 400 cells | a residue block | ask the workbook as a service |
| input cells that the workbook does not mark | a cell with a typed value becomes a constant, which the scenarios never vary; an empty cell that a formula reads becomes an input | protect the sheet and unlock the input cells, or give them data validation lists, before you open the workbook; or name the input cells with the translator's `inputs` option |
| a running total (`=K2+J3` filled down) | translated, but as one rule per cell, not one rule for the column | nothing; the twin is longer, not wrong |
| macros (VBA) | not translated; an output that only a macro calculates is not tested | ask the workbook as a service, or write the macro's rules in LE |
| circular references with iterative calculation | not supported: the cells of the loop can be left out of the twin, with no row in the ledger | ask the workbook as a service |

The translator's options (`inputs`, `outputs` for the answer cells of a large
model) are given when you run it on your own installation; the editor uses
the defaults. The [translator's
README](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/spreadsheet/README.md) has the commands.

## A small example

The test workbook `tax.xlsx` (written by
`migration/spreadsheet/testdata/make_fixtures.py`) has two sheets. The sheet
**Calc** is protected; B1 and B4 are its unlocked cells, and B4 also has a
data validation list of `y` and `n`. The Value column is what the workbook
shows for the saved inputs:

| | A | B | Value |
|---|---|---|---|
| **1** | Income | 42000 | 42000 |
| **2** | Rate | `=VLOOKUP(B1,Brackets!A2:B4,2,TRUE)` | 0.2 |
| **3** | Tax | `=IF(B1<12000,0,ROUND(B1*B2,2))` | 8400 |
| **4** | Is the taxpayer resident? | y | y |
| **5** | Tax due | `=IF(B4="y",B3,"not resident")` | 8400 |
| **6** | Surcharge | `=IF(OR(B1>100000,B4="n"),"$250.00",0)+0` | 0 |

The sheet **Brackets** holds the income bands that B2 looks up:

| | A | B |
|---|---|---|
| **1** | Income from | Rate |
| **2** | 0 | 0 |
| **3** | 12000 | 0.2 |
| **4** | 50000 | 0.4 |

**File ▸ Open...** writes the twin below. Its first twelve lines (a header
comment and a disclaimer) are omitted. First come the templates, the table
and one rule for each formula:

<!-- from: examples/migration/spreadsheet/tax/tax.le lines 13-62 -->
```le
the target language is: prolog.

the templates are:
    the income is *a number*; scenario element.
    the answer to is taxpayer resident is *a text*; scenario element.
    the rate is *a number*; memorable.
    the tax is *a number*; memorable.
    the tax due is *a value*; memorable.
    the surcharge is *a number*; memorable.
    the rate for *a key* is *a value* under table rate.

the table rate is, with first match, with provenance "tax.xlsx" at Brackets A2 to B4:
    row | key                  | value
    r1  | >= 0 and < 12000     | 0
    r2  | >= 12000 and < 50000 | 0.2
    r3  | >= 50000             | 0.4

the knowledge base tax includes:

% Calc!B2: =VLOOKUP(B1,Brackets!A2:B4,2,TRUE)
the rate is a number if
    the income is a second number
    and the rate for the second number is the number under table rate.

% Calc!B3: =IF(B1<12000,0,ROUND(B1*B2,2))
the tax is a number N if
    the income is a number M
    and M < 12000
        and N is equal to 0
        otherwise the income is a number K
        and the rate is a number P
        and N = round(K * P * 100 * (1 + 0.000000000001)) / 100.

% Calc!B5: =IF(B4="y",B3,"not resident")
the tax due is a value if
    the answer to is taxpayer resident is a text
    and "y" is equal to the text
        and the tax is the value
        otherwise the value is equal to "not resident".

% Calc!B6: =IF(OR(B1>100000,B4="n"),250,0)+0 (in the file: =IF(OR(B1>100000,B4="n"),"$250.00",0)+0)
the surcharge is a number N if
    the income is a number M
    and the answer to is taxpayer resident is a text
    and a thing T is equal to 250
        and it is not the case that
            it is not the case that M > 100000
            and it is not the case that "n" is equal to the text
        otherwise a thing T is equal to 0
    and N = T + 0.
```

What the translator made of each part:

1. B1 and B4 are the inputs, because they are unlocked on a protected sheet.
   Each became a template marked `scenario element`, so its value comes only
   from a scenario. (A *template* is the pattern of an LE sentence, with a
   place for each value.) The words come from the label to the left of the
   cell. A label that asks a question, *Is the taxpayer resident?*, becomes
   "the answer to is taxpayer resident": the article and the question mark
   go, and "the answer to" is put in front. To get better words, change the
   label in the workbook (for example to *Resident (y/n)*) and open it again,
   or edit the template and every sentence that uses it; the comment above
   each rule and the ledger keep the cell references either way.
2. The range `Brackets!A2:B4`, which an approximate-match `VLOOKUP` reads,
   became the decision table `rate`, named after the column it returns: one
   band per row, from the row's key up to the next row's key, `with first
   match`. The table cites the range it came from, and the rule for B2 asks
   the table for the band of the income.
3. Each formula became a rule, with its cell and its formula in a comment
   above it. The `IF` of B3 became an `otherwise` cascade: the first branch
   if `M < 12000` holds, otherwise the second. The factor in the rounding is
   explained under [Differences in meaning](#differences-in-meaning).
4. B6 gives the text `"$250.00"` and adds 0 to it. Excel in a US-English
   locale reads that text as 250, so the twin uses the number 250, and the
   ledger marks the formula *approximated*. B5 is marked approximated too,
   because the twin compares `"y"` exactly, where Excel ignores the case of
   letters.
5. The `OR` of B6 is written "it is not the case that (B1 is not above
   100000 and B4 is not "n")". Read it as `NOT(AND(NOT(B1>100000),
   NOT(B4="n")))`, which is the same test. The translator avoids LE's own
   `or` here because an LE condition with `or` gives one answer for each
   alternative that holds, so a surcharge with both conditions true would be
   found twice.
6. B5 can give a number or a text, so its template has `*a value*`.
   `memorable` on each formula's template makes a cell that several
   formulas read be worked out once in each query.

Then come the scenarios and the queries:

<!-- from: examples/migration/spreadsheet/tax/tax.le lines 64-144 -->
```le
scenario as_saved is, as stated in "tax.xlsx" at the values saved in the file:
    the income is 42000.
    the answer to is taxpayer resident is "y".

scenario case_1 is, as stated in "tax.xlsx" at a case the sheet computed case_1:
    the income is 19876.
    the answer to is taxpayer resident is "n".
    q_tax_due expects answers ["the tax due is not resident"].
    q_surcharge expects answers ["the surcharge is 250"].

scenario case_2 is, as stated in "tax.xlsx" at a case the sheet computed case_2:
    the income is 100001.
    the answer to is taxpayer resident is "y".
    q_tax_due expects answers ["the tax due is 40000.4"].
    q_surcharge expects answers ["the surcharge is 250"].

scenario case_3 is, as stated in "tax.xlsx" at a case the sheet computed case_3:
    the income is 12001.
    the answer to is taxpayer resident is "y".
    q_tax_due expects answers ["the tax due is 2400.2"].
    q_surcharge expects answers ["the surcharge is 0"].

scenario case_4 is, as stated in "tax.xlsx" at a case the sheet computed case_4:
    the income is 12001.
    the answer to is taxpayer resident is "n".
    q_tax_due expects answers ["the tax due is not resident"].
    q_surcharge expects answers ["the surcharge is 250"].

scenario case_5 is, as stated in "tax.xlsx" at a case the sheet computed case_5:
    the income is 41999.
    the answer to is taxpayer resident is "n".
    q_tax_due expects answers ["the tax due is not resident"].
    q_surcharge expects answers ["the surcharge is 250"].

scenario case_6 is, as stated in "tax.xlsx" at a case the sheet computed case_6:
    the income is 42001.
    the answer to is taxpayer resident is "y".
    q_tax_due expects answers ["the tax due is 8400.2"].
    q_surcharge expects answers ["the surcharge is 0"].

scenario case_7 is, as stated in "tax.xlsx" at a case the sheet computed case_7:
    the income is 21652.
    the answer to is taxpayer resident is "n".
    q_tax_due expects answers ["the tax due is not resident"].
    q_surcharge expects answers ["the surcharge is 250"].

scenario case_8 is, as stated in "tax.xlsx" at a case the sheet computed case_8:
    the income is 49587.
    the answer to is taxpayer resident is "n".
    q_tax_due expects answers ["the tax due is not resident"].
    q_surcharge expects answers ["the surcharge is 250"].

scenario case_9 is, as stated in "tax.xlsx" at a case the sheet computed case_9:
    the income is 9956.
    the answer to is taxpayer resident is "n".
    q_tax_due expects answers ["the tax due is not resident"].
    q_surcharge expects answers ["the surcharge is 250"].

scenario case_10 is, as stated in "tax.xlsx" at a case the sheet computed case_10:
    the income is 49999.
    the answer to is taxpayer resident is "y".
    q_tax_due expects answers ["the tax due is 9999.8"].
    q_surcharge expects answers ["the surcharge is 0"].

scenario case_11 is, as stated in "tax.xlsx" at a case the sheet computed case_11:
    the income is 7395.
    the answer to is taxpayer resident is "n".
    q_tax_due expects answers ["the tax due is not resident"].
    q_surcharge expects answers ["the surcharge is 250"].

scenario case_12 is, as stated in "tax.xlsx" at a case the sheet computed case_12:
    the income is 7342.
    the answer to is taxpayer resident is "n".
    q_tax_due expects answers ["the tax due is not resident"].
    q_surcharge expects answers ["the surcharge is 250"].

query q_tax_due is:
    the tax due is which value.

query q_surcharge is:
    the surcharge is which number.
```

B5 and B6 are the *outputs*, the cells that no other formula reads, and each
has a query. The scenario `as_saved` holds the inputs as the file holds them.
For a workbook saved by Excel it also expects the value that Excel saved in
each output. This test workbook was written by a script, not by Excel, so it
has no saved values, and `as_saved` expects nothing: the twin answers 8400
and 0 for it, the values in the grid above, but no scenario compares them
with Excel's. The twelve `case_` scenarios are inputs that the translator
chose around the thresholds of the formulas and the table (12,000, 50,000
and 100,000) and at random, for which Formualizer calculated the workbook.

The query `q_tax_due` on scenario `case_6` answers *the tax due is 8400.2*.
Its explanation, in outline (the editor shows the same steps as a tree):

```
the tax due is 8400.2
    the answer to is taxpayer resident is y, as stated in "tax.xlsx" at a case the sheet computed case_6
    y is equal to y
    the tax is 8400.2
        the income is 42001, as stated in "tax.xlsx" at a case the sheet computed case_6
        it is not the case that 42001 is less than 12000
        the rate is 0.2
            the income is 42001, as stated in "tax.xlsx" at a case the sheet computed case_6
            the rate for 42001 is 0.2 under table rate          ("tax.xlsx" at Brackets A2 to B4)
                row r2 of table rate
        8400.2 = round(42001*0.2*100*(1+1.0e-12))/100
```

The last lines of the twin are a comment: the draft of a program that asks
the workbook instead, which [Asking a workbook
instead](#asking-a-workbook-instead) explains.

<!-- from: examples/migration/spreadsheet/tax/tax.le lines 147-171 -->
```le
% ASKING THE WORKBOOK ITSELF. Instead of this translation, a program can ask
% the workbook (sources/tax.xlsx) for its answers: declare it as a service,
% give a template to each answer it needs, and say which cells answer the
% template (Logical English 2, docs/user/integrations/spreadsheets.md). A
% draft, to copy out of the comment, keeping the answers needed and rewording
% them:
%
%   the knowledge base tax service includes these services:
%       workbook at sheet:sources/tax.xlsx as a calculator.
%
%   the templates are:
%       the tax due for income *a number* and taxpayer resident *a text* is *a number*; via service workbook.
%       the surcharge for income *a number* and taxpayer resident *a text* is *a number*; via service workbook.
%
%   the cells of service workbook are:
%       the sheet is "Calc".
%       the tax due for income "B1" and taxpayer resident "B4" is "B5".
%       the surcharge for income "B1" and taxpayer resident "B4" is "B6".
%
%   The cells the import read as inputs:
%       "B1" income
%       "B4" taxpayer resident
%   and as answers:
%       "B5" tax due
%       "B6" surcharge
```

## Try it

On the hosted service the translators are available to every signed-in
visitor. The editor is at `https://le2.logicalcontracts.com/editor/index.html`.

To run the example above:

1. Open
   [`https://le2.logicalcontracts.com/editor/index.html?example=migration/spreadsheet/tax/tax`](https://le2.logicalcontracts.com/editor/index.html?example=migration/spreadsheet/tax/tax),
   or select **File ▸ Open example from server...** in the editor and choose
   `migration/spreadsheet/tax/tax`.
2. In the **Query** tab, select the scenario `case_6` and the query
   `q_tax_due` (see [Running queries](../guide/editor.md#running-queries)).
3. Click **Query**. The answer is *the tax due is 8400.2*.
4. Click the answer to see its explanation.
5. Select **File ▸ Show the Original…** to see the workbook's cells next
   to the twin, and **File ▸ Show the Ledger…** to see what each cell
   became.

To translate a workbook of your own:

1. Select **File ▸ Open...** (or **File ▸ Import from Another System…**).
2. Select the `.xlsx` or `.xlsm` file.
3. Read the note that the editor shows with the program. For `tax.xlsx` it
   reads "tax: 5 ledger elements encoded, 2 approximated, 0 residue; 0
   writer errors; 13 scenarios from the sheet's own values, their
   expectations: 24 pass, 0 fail, 0 errors." When the note says that the
   workbook has more than 500 cells taken as inputs, name the inputs or the
   answer cells (see [Will it work on my
   workbook?](#will-it-work-on-my-workbook)).
4. Query and explain as above.

On your own installation, the scenarios of a twin run from the command line,
in the root of the repository:

```sh
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/spreadsheet/tax/tax.le', R), print_test_result(R), halt."
```

## How a workbook maps to Logical English

| In the workbook | In the twin | Note |
|---|---|---|
| an input cell: unlocked on a protected sheet, with a data validation list (even if it is locked), or empty and read by a formula | a template marked `scenario element`, whose value each scenario states | its words come from the cell's label |
| a constant cell that a formula reads (a rate, a limit, a typed assumption) | a fact, citing its cell: `as stated in "file.xlsx" at Sheet B54` | the scenarios do not vary it |
| a defined name (named range), global or scoped to a sheet | the cell or range it names | a name with no label beside its cell gives the template its words |
| a range read by `VLOOKUP`, `HLOOKUP`, `LOOKUP`, or `INDEX` with `MATCH` | a decision table ([language reference §17.3](../reference/language.md#173-decision-tables)) | an approximate match on numbers is a table of bands, `>= k and < next`, with first match; an exact match is a table of keys |
| a lookup whose column is calculated, such as `VLOOKUP(x, table, MIN(n+2, 8))` | a table with two keys: the row's band and the column's number | |
| a formula | a rule, with its cell and formula in a comment above it | its template is `memorable` |
| `IF`, `IFERROR`, `CHOOSE` | an `otherwise` cascade ([§17.2](../reference/language.md#172-otherwise-cascades)) | `IFERROR` takes its second branch when the first has no answer |
| `AND`, `OR`, `NOT`, `ISERROR`, `ISNA`, `ISERR`, `ISNUMBER`, `ISTEXT`, `ISBLANK` | conditions | in an English twin, Excel's own tests are sentences of `lib/sheet` (`the value is numeric`, `the second value comes after 0 in the order of the sheet`, `the value counts in arithmetic as the number`), which the twin includes and has a copy of; a twin in another language writes them as `prolog` goals |
| arithmetic, `ABS`, `INT`, `TRUNC`, `MOD`, `SQRT`, `SIGN`, `VALUE`, `N` | arithmetic | TRUE counts as 1 and FALSE as 0 in direct arithmetic |
| `^` and `POWER` with a constant whole exponent from 1 to 4 | repeated multiplication | any other exponent is residue |
| `ROUND`, `ROUNDUP`, `ROUNDDOWN` | arithmetic that rounds as Excel does | |
| `SUM`, `AVERAGE`, `MIN`, `MAX` | a sum, an average, `the minimum of … and … is …` | inside a range, constant text, TRUE and FALSE are left out, as in Excel; an empty cell in the range is an input (see [Differences in meaning](#differences-in-meaning)) |
| `SUMIF`, `SUMIFS`, `COUNTIF`, `COUNTIFS` over at most 400 cells | a sum of one term per cell: the cell's value, or 1, where every criterion holds | |
| a cell formatted as a date | an LE date, `2026-03-15`, not Excel's serial number | |
| `EDATE`, a date plus a number of days, `YEAR`, `MONTH`, `DAY` | `… is 2 months after …`, `… days after …`, the parts of the date | dates compare by time |
| a column of copies of one formula, each reading only its own row (one row per person or item) | one rule for all the rows, whose template has the row as its first place (`the withholding of *a row* is *an amount*`); a scenario names the rows it fills (`row_7`) | a `SUM` over such a column is an aggregate |
| an output: a formula that no other formula reads and that depends on an input | a query, and an expected answer in each scenario | at most 200 outputs (an option of the translator) |
| a formula, or a part of one, that the translator does not read | a residue block, with the formula | see [What is not translated](#what-is-not-translated) |

The twin is written in the language of the workbook's labels: English,
Portuguese, Spanish, French or Italian. A Portuguese calculator becomes a
program in Portuguese LE.

## Differences in meaning

The ledger marks most of these formulas *approximated*, with the reason in
its note; the exceptions are said below.

- **Errors.** Where Excel shows an error value (`#N/A`, `#VALUE!`,
  `#DIV/0!`), the twin gives no answer. An error in the condition of an `IF`
  is an error of the `IF`, as in Excel. `IFERROR`, `ISERROR` and `ISNA`
  test, in the twin, that a value has no answer, which also happens when an
  input is missing from a scenario.
- **An error inside the branch that an `IF` takes.** Excel shows the error;
  the twin's cascade goes on to the next branch and answers with it.
- **Text comparison.** Excel ignores the case of letters when it compares
  texts (`"Y"="y"` is TRUE); the twin compares them exactly.
- **Text criteria.** In `COUNTIF` and `SUMIF`, a comparison criterion
  (`">150"`) holds in the twin only for a number. Excel also compares text
  with a text criterion (`">m"` counts "nut" and "zebra"); the twin counts
  nothing, and the ledger does not mark this.
- **Empty cells.** In arithmetic and in a reference (`=C13`), an empty input
  is 0, as in Excel. Excel's test for an empty cell, `C13=""`, is read as
  `C13=0`, so an entered 0 also counts as empty. An empty cell inside a
  range that a formula reads is an input, and an input always counts: in
  `AVERAGE(H2:H4)` with H3 empty, the twin divides by 3 where Excel divides
  by 2, and `MIN` and `MAX` see a 0 that Excel skips. The ledger does not
  mark this.
- **Text that reads as a number.** Excel in a US-English locale reads
  `"$35.00"` as 35 in arithmetic (in another locale it shows `#VALUE!`). The
  twin uses the number; Formualizer does not read the text, so the workbook
  that it calculates is given the number too.
- **Approximate lookups.** The bands assume the keys in ascending order, as
  Excel's documentation requires. The translator does not check the order;
  with unsorted keys, Excel's answers and the twin's can differ. An
  approximate match on text keys is read as an exact match.
- **Rounding.** `ROUND(x, 2)` is `round(x * 100 * (1 + 0.000000000001)) /
  100`. LE computes in binary, where 2.675 is a little less than 2.675; the
  nudge of one part in a million million makes LE round half away from zero
  on the decimal that Excel shows, so 2.675 gives 2.68, as in Excel. A value
  that is truly less than one part in a million million below a half rounds
  up in the twin and down in Excel; Excel shows 15 significant digits, so
  such a value looks like a half in Excel too.
- **Order of values.** When a formula compares a number with a text, the
  twin follows Excel: every number comes before every text.
- **Dates before 1 March 1900.** Excel counts a 29 February 1900 that did
  not exist, so a date cell before 1 March 1900 comes out in the twin one
  day earlier than Excel shows it.
- **The engine.** Formualizer, the engine that calculates the generated
  cases and answers a workbook asked as a service, is not Excel. On the
  Medical Loss Ratio calculator it recalculates all 583 formula cells to the
  values that Excel saved, but on some other workbooks it recalculates fewer.
  Before you rely on a workbook as an authority, compare a few of its
  answers with Excel's.

## What is not translated

A residue block keeps the formula and the reason (`% RESIDUE r1 BEGIN` …
`% RESIDUE r1 END`), and the ledger counts it as *residue*. Besides the
functions and references of [Will it work on my
workbook?](#will-it-work-on-my-workbook), a formula becomes a residue block
when it uses a range as one value (which includes array formulas), a
`MATCH` whose match type is not 0 or 1, a reference to a deleted cell
(`#REF!`), or a number minus a date, or when one copy in a copied column
reads another row of that column.

An expected answer whose output depends on a residue block is kept in its
scenario as a comment, with the residue blocks it depends on, and counts
neither as an agreement nor as a difference. In the Medical Loss Ratio twin:

<!-- from: examples/migration/spreadsheet/cms_mlr/cms_mlr.le lines 13710-13711 -->
```le
    % pending — waits for residue r1, r8:
    % q_total_amount_of_rebates expects answers ["the total amount of rebates is 0"].
```

You can translate a residue block by hand, or with the *Migration residue*
mode of the Contract Assistant ([the
assistants](../guide/assistants.md#the-contract-assistant)), and then put
the pending answers back. When the Python tool `olevba` is installed on the
server, the translator keeps the text of the workbook's macros beside it,
as `sources/<name>.vba.txt`.

<a id="what-is-not-supported-yet"></a>

## Asking a workbook instead

Sometimes the workbook must stay the authority: a court's calculator, or a
workbook too large to review. A program can then keep the workbook as it is
and ask it for an answer each time a rule needs one. LE calls such a source
of answers a *service* ([language reference
§17.6](../reference/language.md#176-services-and-semantic-predicates-over-text)).
The program says, in Logical English, which cells each question fills and
which cell holds the answer, so no other file is needed.

The program below asks `tax.xlsx` for the tax due. It is the draft at the
end of the twin above, with the templates reworded and a rule and two
scenarios added. The draft types every answer as `*a number*`; B5 can also
give a text, so here its answer is `*a value*`:

<!-- from: examples/migration/spreadsheet/tax/tax_service.le lines 6-39 -->
```le
the target language is: prolog.

the knowledge base tax service includes these services:
    workbook at sheet:sources/tax.xlsx as a calculator.

the templates are:
    the tax due on an income of *a number* when the answer to resident is *a text* is *a value*; via service workbook.
    the income of *a person* is *a number*.
    the answer of *a person* to resident is *a text*.
    the tax due of *a person* is *a value*.

the cells of service workbook are:
    the sheet is "Calc".
    the tax due on an income of "B1" when the answer to resident is "B4" is "B5".

the knowledge base tax service includes:

the tax due of a person is a value
    if the income of the person is a number
    and the answer of the person to resident is a text
    and the tax due on an income of the number when the answer to resident is the text is the value.

scenario ann is:
    the income of Ann is 42001.
    the answer of Ann to resident is "y".
    q expects answers ["the tax due of Ann is 8400.2"].

scenario bob is:
    the income of Bob is 19876.
    the answer of Bob to resident is "n".
    q expects answers ["the tax due of Bob is not resident"].

query q is:
    the tax due of which person is which value.
```

To write such a program:

1. Put the workbook in the program's folder, or in a folder inside it, and
   give its path after `sheet:`. LE refuses a workbook outside that folder,
   so a program typed into the editor without a folder cannot ask one.
2. Declare the service under `the knowledge base <name> includes these
   services:`. `workbook` is the service's name, and `as a calculator` its
   kind, a description for the reader.
3. End each template that the workbook answers with `; via service` and the
   service's name. The last place is the answer; every other place is a value
   that the question writes into the workbook.
4. Under `the cells of service <name> are:`, write each such template again
   with a cell reference, in double quotes, in each place. `the sheet is
   "Calc".` names the sheet of the references that do not name their own;
   without it they are on the first sheet. Write a cell of another sheet as
   in a formula, `"'Rates 2026'!B4"`. `the cell "B30" is "monthly".` writes
   the same value into a cell for every question. Every other cell keeps the
   value saved in the workbook.
5. Use the template in a rule like any other. The rule must know every
   value of the question before it asks, because a workbook only calculates
   forward from its inputs; if one is unknown, the query stops with an error
   that names the service.

The query `q` on scenario `ann` answers *the tax due of Ann is 8400.2*, and
the explanation credits the workbook:

```
the tax due of Ann is 8400.2
    the income of Ann is 42001
    the answer of Ann to resident is y
    the tax due on an income of 42001 when the answer to resident is y is 8400.2, according to service workbook, because "tax.xlsx computed B5 from B1 = 42001, B4 = y"
```

The verifier checks the section of cells when the program loads, and
reports a sentence that matches no template of the service, a place that is
not a cell reference, a template of the service with no sentence, and a
workbook that is not at its address (the full list is in §17.6).

In a session, LE asks the workbook once for each distinct question and keeps
the answer; a changed workbook, or a changed section of cells, makes a new
question. A date that the program gives is written into its cell as a date,
as Excel reads a date typed into a cell. If the workbook cannot be
calculated (it is missing, it has no such sheet, or the answer cell shows an
error such as `#VALUE!`), the query still answers, but conditionally: the
answer has no value (*the tax due of Ann is _*), and it lists the question to
the workbook (*the tax due on an income of 42001 when the answer to resident
is y is a value*) as an unknown it depends on. The same happens on a server
without Node.js and the sheet engine, and in the copy of the editor that runs
fully in the browser, without a server.

A second example, `examples/regulatory/medicare/vitamin_d_bmi.le`, asks a
small workbook for the body mass index code of a patient.

## How the translation was checked

Each twin's scenarios hold values that the workbook itself calculates, from
three sources:

- the scenario `as_saved`: the inputs as the file holds them, and the values
  that Excel saved for the outputs. These are the only expected answers that
  Excel itself calculated;
- generated cases, twelve unless the translator is told otherwise: inputs
  chosen from a fixed seed, around the thresholds that the formulas and
  tables test and at random, for which Formualizer 0.11.1 calculated the
  workbook. A percentage stays between 0 and 100%, a count among small
  whole numbers, and a date within about a year of the date in the file;
- worked examples that the publisher filled in, when there are any: each
  becomes a scenario, and its saved values are the expected answers.

Where the workbook shows an error value, there is no correct value, so the
scenario expects nothing and says so in a comment.

The unit is one *value*: the value of one output cell in one scenario. The
seven workbooks below were translated on 13 October 2026. Only the first
twin is published, so only its ledger is public; the other publishers give
no licence to publish a changed copy, and those twins and ledgers are kept
privately.

| Workbook | Publisher | Values that agree | Pending |
|---|---|--:|--:|
| Medical Loss Ratio calculator 2025 (`cms_mlr`) | United States Centers for Medicare & Medicaid Services | 854 | 49 |
| Massachusetts calculator of the Supplemental Nutrition Assistance Program (SNAP), October 2026 | Massachusetts Law Reform Institute | 322 | 12 |
| Oklahoma child support computation | Oklahoma Department of Human Services | 1,054 | 419 |
| Kentucky withholding 2026 | Kentucky Department of Revenue | 12 | 0 |
| Portugal's simplified income tax simulator | Ordem dos Contabilistas Certificados | 60 | 4 |
| Santa Catarina's adjusted value-added margin (*MVA ajustada*), for a Brazilian state tax | Secretaria da Fazenda, Santa Catarina | 49 | 0 |
| Liquidity Coverage Ratio tool | European Banking Authority | 237 | 0 |
| **Seven workbooks** | | **2,588** | **484** |

No checked value differs. The pending values depend on residue blocks,
except four in the Portuguese simulator, where the sheet shows an error
inside the branch that an `IF` takes. The Oklahoma twin has the most: 419
values depend on ten residue blocks, so a large part of that workbook is
not checked yet. The Medical Loss Ratio twin was built with six generated
cases instead of twelve, because the full twin is large: seven scenarios of
122 checked outputs each give its 854 values, and its 49 pending values are
the rebate totals of each column, which depend on credibility factors that
use `OFFSET`.

None of these workbooks uses text criteria in `COUNTIF`, an empty input
inside an `AVERAGE`, or unsorted lookup keys in a way that the generated
cases reached; the differences in meaning listed above were found by
reading the translator and by small test workbooks, not in these results.
The translator's README gives the ledger counts and the dates of later runs.

## The published twins

`examples/migration/spreadsheet/` holds:

- `cms_mlr/`: the twin of the "MLR 2025 Calculator and Formula Tool" of the
  Centers for Medicare & Medicaid Services (CMS), which calculates the
  medical loss ratio of a health insurer, its credibility adjustment and the
  rebates owed below the 80% and 85% thresholds. The workbook
  (`sources/cms_mlr_2025.xlsm`) is copied unchanged; it is a work of the
  United States Government, with no copyright protection in the United
  States (17 U.S.C. § 105). The twin has about 24,600 lines and takes minutes
  to load.
- `cms_mlr_preliminary/`: the twin of only two answer cells of the same
  calculator, the preliminary medical loss ratio of individual coverage,
  made with the translator's `outputs` option and three generated cases.
  The file as saved shows nothing in those two cells, so `as_saved` expects
  nothing; the three generated cases give six values (two outputs each),
  which all agree. It loads in about a second.
- `tax/`: the example of this guide, `tax.le`, and the service program
  `tax_service.le` (Apache License 2.0).

CMS did not take part in the translation and does not endorse it: the twin
is not an official statement of the Medical Loss Ratio rules.

## See also

- [Other systems: importing and exporting](index.md), and [the gallery](gallery.md)
- [The editor](../guide/editor.md) and [the Logical English reference](../reference/language.md): §2.5 (memorable templates), §17.2 (`otherwise` cascades), §17.3 (decision tables), §17.6 (services)
- Excel's own overview of formulas: https://support.microsoft.com/en-us/office/overview-of-formulas-in-excel-ecfdc708-9162-49e8-b993-c311f47ca173
- Formualizer: https://github.com/PSU3D0/formualizer

*Microsoft and Excel are trademarks of the Microsoft group of companies.
Logical English is not a product of Microsoft, and Microsoft does not
endorse it.*
