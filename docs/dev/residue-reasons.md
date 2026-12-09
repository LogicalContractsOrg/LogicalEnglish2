# Why the translators leave residue, and what would lift it

*Kind: developer reference · Audience: whoever renews a translator · Updated 2026-12-09 (MigrationsRenewalPlan §8, step 2.10).*

A residue block (`% RESIDUE <id> BEGIN … END`) is a fragment of a source that a
translator did not turn into Logical English. Each block gives a reason. This
table groups the reasons that the committed twins give, counted over the twins of
LE2, LPS2 and the private corpus on 9 December 2026, and says for each group which
part of the language would lift it today, or what is still missing. The next
review of a translator can start here instead of reading every block.

To count again: `python3 residue_reasons.py` (in `/lpsPlus/docs/migration/MigrationsRenewalPlan/baseline/`).
A "block" is one residue block; one source construct can give several.

## The reasons, by what would lift them

| Group | Translators (blocks) | What lifts it now | Status |
|---|---|---|---|
| A list taken apart (`[H\|T]`), a list built or filtered, a test over the elements of a list | s(CASP) 1, Catala 14, Daml 2, Blawx 1 | `lib/lists.le` (`*a list* is *an item* followed by *a second list*`), the `list` aggregate (language.md §8), `lib/feel.le` (count, sum, distinct values, sublist) | Lifted for s(CASP) and Blawx (review 1, verified); Catala's list transformations need the translator to write the aggregate |
| A user-defined function in an expression (Epilog `:=`, a Daml helper) | Epilog 6, Daml 5 | `the functions are:` (§2.4), functions as operands of arithmetic (since 26 October 2026), nested functions asked inner first (since 9 December 2026) | Lifted in the language; the readers still send the definitions to residue |
| A term in a place (`not(X)`, `cell(a,N)`) | Epilog 12 | A relation with one place per part, which the translator must name (a wording table, step 2.11) | Open |
| A value with no LE form: a record field of a record (`x OF y`), a record built (`WITH … IS …`), text joined | L4 39 | Functions for record fields (L4 already declares them), `lib/text.le` for joining, nested functions (since 9 December 2026) | Partly lifted: about 18 of 67 blocks (review 4) |
| A spreadsheet function the reader does not read (OFFSET, PROPER, CONCATENATE, `&`, `#REF!`) | Spreadsheets 27 | `lib/text.le` for PROPER, CONCATENATE and `&`; OFFSET needs a `lib/sheet` (not written); `#REF!` is an error of the workbook | Partly lifted |
| A Python or numpy call (`array()`, `arange()`, a subscript, `offset()`, sub-periods) | OpenFisca 41, PolicyEngine 9 | A subscript into a parameter table is a decision table (step 2.8, `rulespec_export` reads tables since 9 December 2026); periods need the dated parameters of wave B | Open |
| RegelRecht `foreach` over what is not a list input, lists, untyped expressions | RegelRecht 123 | The `list` aggregate and `lib/lists.le` | Open (the translator writes the residue) |
| A loop, an SQL value, a timestamp the twin does not model (OIPA MathLoop, Socotra loops) | OIPA 2, Socotra 4 | An aggregate over the items of a repeatable group (§8) | Open |
| Time and events of the source (Blawx's event calculus, `datetime_add`) | Blawx 8 | `lib/temporal.le` (periods, moments); LE for LPS for events | Open |
| Code with no rule meaning (Java consequences in Drools, a Solidity path left for the assistant, a random number in RUML) | Drools 5, Solidity 2, RUML 1 | — | Not a language gap |
| A clause the source system itself cannot load (a Blawx syntax error) | Blawx 2 | — | Not a language gap |

## Reasons that are no longer true

Some blocks still give a reason that the language has since lifted. A translator
that writes one of these should be changed to translate the fragment:

- "Logical English has no list patterns" (the Prolog reader shared by s(CASP), Blawx
  and Epilog): `lib/lists.le` has them since 15 October 2026.
- "Logical English has no user-defined functions in expressions" (Epilog): functions
  are in the language since 18 September 2026, and are operands of arithmetic since
  26 October 2026.
