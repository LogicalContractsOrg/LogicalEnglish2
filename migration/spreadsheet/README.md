# Spreadsheets into Logical English

*Copyright Miguel Calejo · Apache License 2.0 · published "as is": the tests pass on the versions named below, and there is no promise to follow later versions of the other system. The translators' overview is [`../README.md`](../README.md).*

*Kind: developer guide · Audience: developers · Status: current (checked 2026-12-08)*

The user guide is [`docs/user/integrations/spreadsheets.md`](../../docs/user/integrations/spreadsheets.md):
it has a complete example (the workbook `testdata/tax.xlsx` and its twin),
the mapping from workbook to Logical English, the differences in meaning and
the results. This README is for someone who changes or runs the translator.

## What it reads and writes

It reads an Excel workbook (`.xlsx` or `.xlsm`) and writes a Logical English
(LE) program, the workbook's *twin*: inputs as templates that scenarios
state, constants as facts citing their cells, lookup ranges as decision
tables, each formula as a rule (its formula kept as a comment above it), and
one query per output. Every expected answer of the scenarios is a value the
workbook itself computed (see [How it is checked](#how-it-is-checked)). It
also writes the ledger (`<name>.ledger.md`, `<name>.ledger.json`), copies
the workbook into `sources/`, and appends, as a comment at the end of the
twin, a draft of the program that would ask the workbook through LE2's
`sheet:` services address instead of translating it (language.md §17.6).

`.xls` and `.ods` files are refused with the reason (save them as `.xlsx`).
There is no exporter back to a workbook.

The words of a template come from the cell's label: the text to its left, or
above it, cleaned of numbering, brackets and instructions
(`xlsx_ir:label_words/2`), or a defined name that points at the cell. The
program is written in the language of the labels (English, Portuguese,
Spanish, French, Italian), detected from their common small words
(`xlsx_ir:detect_language/1`) or given with `language(L)`.

## What it needs

Node 18 or later and `npm ci` in LE2's `services/sheet` (Formualizer 0.11.1,
fflate 0.8.2). Nothing else is needed: no Excel, no Python, no LibreOffice.
The tests that read a workbook are skipped when the two packages are not
installed. Python is optional: when oletools' `olevba` is installed, the
importer keeps the text of a workbook's macros beside it
(`sources/<name>.vba.txt`); `testdata/make_fixtures.py` writes the test
workbooks with openpyxl; the survey scripts use Python alone.

## The files

| File | What it does |
|---|---|
| LE2 `services/sheet/sheet_engine.mjs` | reads the workbook (cells, saved values, styles, names, validations, comments) and evaluates it with Formualizer, an open-source engine for Excel formulas (not a Microsoft product) compiled to WebAssembly. The same module serves LE2's `sheet:` services and runs in a browser |
| `xlsx_front.mjs` | the workbook as JSON (`read`), cases evaluated (`eval`), the coverage survey (`survey`) |
| `xlsx_ir.pl` | structure recovery, labels, formulas as rules, tables, ledger entries |
| `xlsx_tests.pl` | the scenarios, from the saved values and from cases the sheet engine evaluates |
| `xlsx_import.pl` | the adapter that File ▸ Open calls (registered in `../le_importers.pl`), and `import_workbook/4` |
| `build.pl` | the twins of the pilot workbooks (`build_all`, `build(Name)`): a public-domain workbook's twin in `examples/migration/spreadsheet/`, the others in the private place (`le2_paths:private_root/1`, see [`../README.md`](../README.md)), which is not published |
| `fetch_sources.sh` | downloads the workbooks of the survey and the pilots into `.cache/files` |
| `survey.sh`, `survey_corpus.sh`, `harvest_corpus.py`, `survey_report.py` | how much of each workbook the engine recomputes as Excel saved it: `survey.md`, `survey_corpus.md`, `corpus.json` |
| `crosscheck/snap_crosscheck.pl` | the Massachusetts SNAP sheet against the RuleSpec twin of 7 USC 2017(a); `crosscheck/snap_crosscheck.md` |
| `testdata/` | `tax.xlsx`, `adult_bmi.xlsx` (the workbook of `examples/regulatory/medicare/vitamin_d_bmi.le`), `grant.xlsx`, written by `make_fixtures.py` |
| `test_spreadsheet.pl` | the plunit tests |

## How to run it

From this folder. Translate one workbook into a folder, with the editor's
defaults:

```sh
swipl -g "use_module(xlsx_import), import_workbook('testdata/tax.xlsx', '/tmp/tax', [], imported(F, Notes)), forall(member(N, Notes), writeln(N)), halt."
```

The published example `examples/migration/spreadsheet/tax/tax.le` is that
command with `../../examples/migration/spreadsheet/tax` as the folder. The
other published and private twins:

```sh
./fetch_sources.sh
swipl -g "consult(build), build_all, halt."        # or build(cms_mlr)
```

The tests: `swipl -g run_tests -t halt test_spreadsheet.pl`, or
`testing/run_tests.sh migration spreadsheet` from the repository root.

Options of `import_workbook(File, Dir, Options, Result)`; the editor uses
none of them:

| Option | Meaning |
|---|---|
| `inputs([Ref...])` | the input cells, when the workbook does not mark them (no protection, no validation lists) |
| `outputs([Ref...])` | the answer cells: only what they need is translated (for a large model) |
| `examples([Workbook...])` | workbooks of the same layout filled in by the publisher: each a scenario, its saved values the expected answers |
| `cases(N)` | generated cases, default 12 (0 for none) |
| `seed(S)` | the seed of the generated cases, default 2026 |
| `max_outputs(N)` | default 200 |
| `language(L)`, `name(Base)` | the program's language and base name |
| `known_departures([Scenario-Reason])` | expectations written as pending, with the reason |
| `outputs(all)` with `expect_errors(true)` | for a diagnosis: every translated cell is expected, and where the sheet shows an error LE must answer nothing; the first cell that differs is where to look |

When a workbook has more than 500 cells taken as inputs (empty cells a
formula reads, on sheets that do not mark their inputs), the import's note
says so and suggests `inputs` or `outputs`.

## The mapping

The table is in the user guide,
[How a workbook maps to Logical English](../../docs/user/integrations/spreadsheets.md#how-a-workbook-maps-to-logical-english).
Points of implementation that the guide does not give:

- **Errors.** An IF reads the cells its condition needs before choosing a
  branch, so an error in the condition is an error of the IF, as in Excel.
  `ISERROR` computes its argument: a division by zero has no value (LE2's `=`
  fails on it), so `ISERROR` holds.
- **Numbers and text.** Arithmetic on a value that may not be a number goes
  through the helper `*a value* counts in arithmetic as *a number*` (TRUE as
  1, FALSE as 0, a text of digits as its number, any other text: no value,
  Excel's `#VALUE!`).
- **Text that reads as a number.** Formualizer 0.11 does not read
  `"$35.00"` as 35 in arithmetic, as Excel does. Such a literal is rewritten
  as its number, in the workbook the oracle evaluates and in the rules
  alike, and the ledger marks the formula approximated.
- **Equality in a cascade** is written with the constant first, or with
  Prolog's equality between two values, so that LE's guard keeps it
  (language.md §17.2).
- **ROUND** is `round(X * 10^N * (1 + 1e-12)) / 10^N` (`xlsx_ir:round_expr/3`):
  the relative nudge, far below the 15 digits a cell shows, makes LE round
  half away from zero on the decimal shown (`2.675` → `2.68`).
- **Every formula's template is memorable** (language.md §2.5).
- **A range with the sheet named at both ends** (`'Pt 2'!D14:'Pt 2'!D17`)
  is one range.
- **A column of copies of one formula** is recognised when the copies are
  the same in R1C1 terms and every reference is on the copy's own row.
- The ledger marks approximated: every formula that uses `IFERROR`,
  `ISERROR` or `ISNA`, or compares with a text literal
  (`xlsx_ir:approximation/2`); a text literal read as a number; a table with
  text keys under an approximate match.

## How it is checked

Every expected answer is a value the workbook itself computed
(`xlsx_tests.pl`): the scenario `as_saved` (the inputs as the file holds
them, and the values Excel saved for the outputs); generated cases, inputs
drawn from a fixed seed around the thresholds the formulas and tables test
and at random, each evaluated by the sheet engine (a percentage between 0
and 100%, a count among small numbers, a date within about a year of the
date saved); and, with `examples([...])`, one scenario per filled example
workbook. A value the sheet shows as an error is not expected, and the
scenario says so in a comment. Only `as_saved` holds values Excel itself
computed. `survey.md` and `survey_corpus.md` give, for each workbook
surveyed, how many formula cells the engine recomputes to the value Excel
saved: all 583 of `cms_mlr_2025.xlsm`, fewer for some other workbooks.

Results, from the ledgers of 13 October 2026; a value is one output cell in
one scenario (the ledger's "source test expectation"):

| Twin | Where | Ledger encoded / approximated / residue | Values that agree | Pending |
|---|---|---|--:|--:|
| `cms_mlr` (CMS Medical Loss Ratio calculator 2025) | published | 2,015 / 163 / 17 | 854 | 49 |
| `ma_snap` (Massachusetts SNAP calculator, October 2026) | private | 115 / 25 / 4 | 322 | 12 |
| `ok_child_support` (Oklahoma child support computation) | private | 271 / 68 / 10 | 1,054 | 419 |
| `ky_withholding` (Kentucky withholding 2026) | private | 5 / 0 / 0 | 12 | 0 |
| `pt_irs_simplificado` (Portuguese simplified income tax simulator) | private | 124 / 7 / 0 | 60 | 4 |
| `sc_mva_ajustada` (Santa Catarina adjusted margin) | private | 12 / 0 / 0 | 49 | 0 |
| `eba_lcr` (EBA Liquidity Coverage Ratio tool) | private | 1,320 / 1 / 0 | 237 | 0 |
| **Seven workbooks** | | | **2,588** | **484** |

No checked value differs. The pending values depend on residue blocks,
except the four of `pt_irs_simplificado` (`known_departures`: the sheet
shows an error inside the branch its IF takes). Also published:
`cms_mlr_preliminary` (two answer cells of the same calculator, built with
`outputs([...])`, ledger of 4 December 2026: 6 values agree) and `tax`
(the guide's example, ledger of 8 December 2026: 24 values agree). The
example suite's run of 7 December 2026 passed all 854 values of `cms_mlr`
and all 6 of `cms_mlr_preliminary`.

`test_spreadsheet.pl` checks the labels, translates `tax.xlsx` (every
expectation of its scenarios must pass) and `grant.xlsx` (the idioms: INDEX
with MATCH, CHOOSE, EDATE on a date input, a defined name, COUNTIF and
SUMIF), copies the service draft of `tax.xlsx` out of its comment and asks
the workbook with it, and checks that an `.xls` file is refused.

## What is not translated

A formula that uses a function `xlsx_ir:fn_val//4` does not read
(`OFFSET`, `INDIRECT`, `XLOOKUP`, `IFS`, `LET`, `LAMBDA`, `SUMPRODUCT`,
`DATE`, `TODAY`, `EOMONTH`, the text functions), text joined with `&`, a
structured reference (`Tbl[Amount]`), a spill reference (`A1#`), a link to
another workbook, a whole-column or whole-row range (`A:A`; the reader
rejects it before the range could be trimmed, and the ledger's reason then
wrongly names the function, e.g. "the function SUMIF"), a range used as one
value, a sum
or conditional sum over more than 400 cells, a `MATCH` of match type other
than 0 or 1, `#REF!`, a reference to another row of copied rows, a power
with an exponent that is not a small whole number, or a number minus a date,
becomes a residue block (`le_writer`), for the Contract Assistant's residue
mode. Each `throw(residue(Reason))` in `xlsx_ir.pl` is one such case.
Macros are not translated (their text is kept when `olevba` is installed).
Cells that read each other in a loop (a circular reference) are nobody's
output, and in a small test they were left out of the twin and of the
ledger.

Known gaps that the ledger does not mark (found with small probe workbooks
on 8 December 2026, not in the pilot results):

- `cell_tests//2` lets a comparison criterion of `COUNTIF`/`SUMIF` hold only
  for a number, so `COUNTIF(G2:G4,">m")` counts nothing where Excel compares
  the texts; the formula is still marked encoded.
- An empty cell inside a range a formula reads is an input, and
  `counts_in_sum/1` always counts an input: `AVERAGE` divides by it and
  `MIN`/`MAX` see its 0, where Excel skips the blank.
- An approximate lookup on numbers is turned into bands in the sheet's row
  order; the order of the keys is not checked.

## Asking the sheet instead: the `sheet:` address

Every import drafts, at the end of the twin and in comments, the LE that
asks the workbook instead of the translation: the service line, a template
for each answer it found (when the inputs are few enough to be the places of
one sentence), and the section `the cells of service workbook are:` that says
which cells answer each template, followed by the list of the input and
answer cells with their labels. No file is written beside the workbook: the
binding is part of the program (`le_sheet_cells.pl`, `le_services.pl`).
`examples/migration/spreadsheet/tax/tax_service.le` is the draft for
`tax.xlsx`, reworded; `examples/regulatory/medicare/vitamin_d_bmi.le` asks a
BMI workbook for a patient's ICD-10 code; the private
`ok_child_support_service` asks Oklahoma's own calculator for each parent's
base obligation.

## Licences

The translator is Apache-2.0. Formualizer
(<https://github.com/PSU3D0/formualizer>, by Frank Colson and the
Formualizer contributors; MIT or Apache License 2.0, at the user's choice)
and fflate (by Arjun Barrett; MIT licence) are installed by `npm`, and
neither is copied into this repository; nor is any Python package.

A twin is published only when its workbook allows it: `cms_mlr_2025.xlsm` is
a work of the United States Government (17 U.S.C. § 105), and the test
workbooks are ours. The other pilot workbooks state no licence for reuse (the
EBA tool is for information only), so `build.pl` writes their twins into the
private place.

Microsoft and Excel are trademarks of the Microsoft group of companies. This
translator is not a Microsoft product, and Microsoft does not endorse it.

## History

- 12–13 October 2026: built in four phases from design notes that are not
  published. Phase 0 surveyed public workbooks (how much of each the engine
  recomputes as saved); phases 1–3 wrote the importer, the oracle scenarios
  and the `sheet:` services address. The ledgers of the seven pilot
  workbooks date from 13 October.
- 24 November 2026: published with the other translators under
  `migration/`; tests skip what a clean clone lacks.
- 4 December 2026: `cms_mlr_preliminary`, a twin of two answer cells that
  loads in about a second.
- 8 December 2026: `examples/migration/spreadsheet/tax/` (the user guide's
  example) and this README reorganised. In `testdata/tax.xlsx`, B4 is now
  unlocked as well as validated (a locked cell on a protected sheet cannot
  be filled in Excel). Generated cases are written in the order of their
  numbers (`case_2` before `case_10`; `xlsx_tests:workbook_tests/4`); the
  published twins keep their old order until they are rebuilt.
