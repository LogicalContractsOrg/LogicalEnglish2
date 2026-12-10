# Socotra → Logical English

*Kind: developer document · Audience: developers of the translators · Status: current (checked 2026-12-08)*

*Copyright Miguel Calejo · Apache License 2.0 · published "as is": the tests pass on the versions named below, and there is no promise to follow later versions of the other system. The translators' overview is [`../README.md`](../README.md). The user guide is [`docs/user/integrations/socotra.md`](../../docs/user/integrations/socotra.md).*

## What it reads and writes

The translator reads a classic Socotra product configuration (JSON, Liquid
and CSV, the format of `socotra/product-library`) and writes a Logical
English twin, with a migration ledger, and generated quotes priced by the
product's own Liquid as scenarios. Every rule cites the file and the passage
it comes from, and the product's files are copied into the twin's `sources/`.

It reads the Liquid premium calculations that Socotra's documentation marks
as legacy ("Premium Calculations (Legacy)", in favour of the JavaScript
Rating Plugin); plugins are not read. It goes in one direction only. The
translator is not Socotra's: Socotra did not make it and did not review it,
and nothing here runs Socotra's software.

Two entry points:

- `socotra_reader.pl`, `build_product/3,4` and `build_all/2,3`: the product
  library's twins, written to the private place of `../le2_paths.pl`
  (`$LE_PRIVATE_TWINS_DIR`, or `build/private/` in LE2, which git ignores),
  under `examples/migration/socotra/` there.
- `socotra_import.pl`: the File ▸ Open adapter (LE2's `le_import.pl`
  registry, `migration/le_importers.pl`), for a zip or folder that a user
  uploads, and for a lone `policy.json` or `exposure.json`.

## What it needs

- SWI-Prolog and LE2 (`le_writer.pl`, `le_migration.pl`).
- For the quotes: Python 3 with `python-liquid` 2.x, run as `python3` from
  the PATH (`pip install "python-liquid>=2,<3"`). Without it the import
  writes the twin without scenarios and says why; `build_product/4` and
  `build_all/3` can reuse an earlier `quotes.json` (`reuse_quotes(true)`).
  The server image (`Dockerfile`) installs `python3` but not
  `python-liquid`, so the hosted service writes twins without quotes.
- For the product library: `fetch_sources.sh` and git.

## The files

| File | What it is |
|---|---|
| `socotra_reader.pl` | the reader: product model → Migration IR (LE2's `le_writer.pl`), ledger and scenarios (`le_migration.pl`) |
| `liquid.pl` | a parser for the Liquid the product library uses (assign, if/elsif/else/unless, case/when, for, comment, filters) |
| `oracle.py` | the reference run: executes the product's own Liquid with python-liquid and Socotra's filters as shims, over generated quotes |
| `socotra_sources.pl` | where each rule comes from: every cited file a document of the twin (GitHub page at the pinned commit; text in the twin's `sources/`), each rule at its passage (a quotation, or a line locator) |
| `socotra_import.pl` | the File ▸ Open adapter: a zip or folder of a product configuration → a twin, with the product's files copied into its `sources/<Product>/`; a lone `policy.json` / `exposure.json` → its fields |
| `fetch_sources.sh` | clones the sources into `sources/.cache/` (git-ignored) at pinned commits |
| `test_socotra.pl` | plunit tests: the parser, snippet translations, values, one product end to end, documents and passages, imports |

## How to run

```sh
cd migration/socotra        # in LE2
./fetch_sources.sh                                   # sources/.cache/{product-library,public}
# The twins go to the private place (Out), never to this repository's examples/.
# one product
swipl -g "use_module(socotra_reader), le2_paths:twins_dir(socotra, Out), build_product('sources/.cache/product-library/Pet', Out, R), print(R), halt."
# all 17 (about 25 s)
swipl -g "use_module(socotra_reader), le2_paths:twins_dir(socotra, Out), build_all('sources/.cache/product-library', Out), halt."
# without python-liquid: reuse each twin's quotes.json
swipl -g "use_module(socotra_reader), le2_paths:twins_dir(socotra, Out), build_all('sources/.cache/product-library', Out, [reuse_quotes(true)]), halt."
# tests
swipl -q -g run_tests -t halt test_socotra.pl
```

`build_product/3` runs the oracle (at most 10 quotes per product),
translates, writes `<product>/<product>.le`, the CSV tables, `quotes.json`,
the ledger (`.ledger.md`, `.ledger.json`) and runs the twin's scenarios. Its
report is `report(LEFile, Errors, counts(Encoded, Approximated, Residue),
fidelity(Passed, Failed, Errors, Rows))`.

The import, as File ▸ Open calls it:

```prolog
socotra_import:import_socotra(+InputDir, +OutDir, -imported(LEFile, Notes)).
socotra_import:detect_socotra(+InputDir).
```

The published miniature, `examples/migration/socotra/miniature/`, is written
again with `import_socotra` on its own `sources/` folder (its README gives
the command).

### Opening a configuration in the editor (File ▸ Open)

`import_socotra/3` takes a zip (unpacked by `le_import.pl`) or a folder
holding the product-library layout (`<Product>/policy/policy.json`,
exposures, perils, `.premium.liquid`, taxes, fees, tables) or Socotra's
`products/<name>/policy/...`, found up to three levels down. The
translation is the reader's; a script it cannot follow is a residue block,
and the rest is translated. The product's Liquid, JSON and CSV files are
copied into `sources/<Product>/` beside the program and are the rules'
documents (`the text of "Homeowners/policy/..." is at
"sources/Homeowners/policy/..."`; quotations checked against them). When
the product folder is already inside the output's `sources/`, a file is
not copied onto itself.

Quotes come from the reference run when python3 with python-liquid is
installed; otherwise, or when the run fails, the program has no scenarios,
and the note and the program's header say that the quote scenarios were
skipped and why (no python3, no python-liquid, or the run's last error
line). The note says "ten generated quotes" whatever the number (the
miniature has seven). An upload with several products translates the first
in name order and names the others. A lone `.json` that is a classic
configuration's `policy.json` or `exposure.json` (a `fields` list of named,
typed fields) is translated as the product folder it belongs in: its fields
as scenario elements (`product_migration/4` with `declare_fields(true)`), no
rules, queries or view, and a note that the scripts and tables need the
zipped folder.

### Documents and passages

Every rule cites the file it was translated from, and that file is a
document of the twin, so the editor's source viewer opens it (§ in the
executive view, *Show definition* on a provenance trailer). For the
product library's twins it is also published at the pinned commit:

```le
"Contract Surety/policy/exposures/bid/perils/license.premium.liquid" is published at "https://github.com/socotra/product-library/blob/df4a7f8.../Contract%20Surety/policy/exposures/bid/perils/license.premium.liquid".
the text of "Contract Surety/policy/exposures/bid/perils/license.premium.liquid" is at "sources/Contract Surety/policy/exposures/bid/perils/license.premium.liquid".
```

Each rule also points at its passage (`socotra_sources.pl`): a short passage
without double quotes is quoted (`confer "{{ premium | set_year_premium }}"`,
which the viewer highlights), a longer one is a line locator (`at lines 3
to 9`, `at line 18`). The passage is found from what the rule is: the k-th
quantity of a variable is the k-th if/case/for block assigning it counted
from the end (the reader numbers a variable's quantities from its last value
back), with the plain assignment just before it; an output rule is the line
of its `set_*` filter; the i-th `add_*` output the i-th `add_*` filter. All
284 rules the Liquid produces across the 17 twins are located; the lookup
rules cite their CSV table as a whole. The quotes are a document too (`the
text of Pet rating quotes is at "quotes.json"`).

A limit: a decision set by a filter (`{{ "reject" | set_underwriting_decision }}`)
rather than by `assign` is located as a whole, so every rule of its cascade
cites the span from the first to the last setting (the miniature's two
decision rules both cite lines 7 to 17), not its own `if`. Locating each
step would mean numbering filter settings from the end as `widen/6` does for
`assign` blocks.

## The mapping

The user guide has the mapping table in the source's order:
[How Socotra maps to Logical English](../../docs/user/integrations/socotra.md#how-socotra-maps-to-logical-english).
In the reader's terms:

| Socotra | Logical English |
|---|---|
| policy / exposure / peril fields (`policy.json`, `exposure.json`, `perils/*.json`) | scenario-element templates: `the <field> of *a policy* is *a value*`, `the <field> of *a vehicle* is *a number*`, `the <field> for *a peril* on *an exposure* is ...` (dates as LE dates; select values as strings, or numbers when they read as one) |
| exposure kinds | a type per kind (`a vehicle`, `a work cover`); each quote states both `vehicle 1 is a vehicle` and `vehicle 1 is an exposure` |
| peril characteristics (limits, deductible, lump sum) | `the deductible for *a peril* on *an exposure* is *an amount*` |
| `<peril>.premium.liquid` | rules, by symbolic execution: an `assign` is a value; branches that give a variable different values are an `otherwise` cascade (a quantity `the <peril> <variable> for *a vehicle* is *a number*`, one per step when reassigned; *a value* when a branch gives it a text); `round: d` is `round(x * 10^d) / 10^d.0`, half away from zero and a double, as the reference Liquid; `set_year_premium`, `set_month_premium`, `set_year_technical_premium`, `add_year_commission` ... are the conclusions `the yearly premium for *a peril* on *an exposure* is *an amount*` ... guarded by `the exposure is covered for <peril>` |
| `taxes/<tax>.premium.liquid` | `the <tax> tax for *a peril* on *an exposure* is *an amount*` (the peril's premium read as its yearly premium) |
| `underwriting.guidelines.liquid` | `the underwriting decision for *a policy* is *a decision*`, `the underwriting notes for *a policy* include *a note*`; a decision set later overrides one set earlier (last write wins: cascades) |
| `policy.calculations.liquid` (`add_fee`) | `the <fee> fee for *a policy* is *an amount*` and its description |
| `data.policy.characteristics[0].gross_premium` / `gross_taxes` | derived: the sum of the perils' yearly premiums / taxes |
| loops over the exposures / perils | an existential condition, a sum aggregate for an accumulator, a decision "written when some item satisfies its condition" |
| `data.policy.exposures[0]` | an exposure of the policy (approximated: equivalent when the policy has one exposure of the kind) |
| `"table" \| lookup: key` | a CSV-loaded decision table (unique match) citing the carrier's file, read through `the <table> lookup of *a key* is *a value*`, which gives 0 for a missing key (Liquid's nil) |
| `timestamp_millis_print: "YYYY"` of a date | `the year of *a date* is *a number*` (`lib/temporal`, copied beside the twin) |
| everything else | a residue block (`% RESIDUE rN BEGIN ... END`) with the Liquid source, why it was not translated, what it must conclude and which fields the quotes state for it |

Conventions (the ledgers record each use):

- **Arithmetic** (called E4 in the ledgers). The reference Liquid: whole
  numbers stay whole and whole ÷ whole is integer division (`//` in the
  twin); otherwise IEEE doubles; `round` rounds half away from zero; nil is
  0 in arithmetic and false in a comparison. The twins do no rounding of
  their own: an amount is the double the source computes, so expectations
  compare exactly.
- **Values.** A value is read as LE's CSV loader reads a cell (`0005` is 5;
  `.9` becomes `0.9` in the copied table); a value opening with a comparison
  sign, which a CSV cell would read as a condition, is spelled out (`<50%`
  → `under 50%`) in the scenarios, the rules and the copied table alike.
- **Source defects** (a variable never assigned, a table the product lacks,
  a misspelt variable) are translated as Liquid reads them (nil) and listed.

### Scenarios: generated quotes, priced by the product's own Liquid

There are no rating tests in the product library, and `socotra/public`'s
`premium_test` prices a single peril against a live Socotra tenant (its
`test_peril.json` is a request, with no expected result), so `oracle.py`
makes the tests without the platform. It builds a base quote (the first
value of each select, representative numbers by field name, a table's first
key for a lookup field) and variants (each other select value, each other
table key, twice each threshold a script compares a number with), for the
fields some script reads, spread over at most 10 quotes, and executes the
product's Liquid on each with python-liquid, Socotra's filters as shims and
the arithmetic above. Every output (premiums, technical premiums,
commissions, taxes, fees, underwriting decision and notes) becomes an
expectation of that quote's scenario (`as stated in "<Product> rating
quotes" at quote <id>`). A peril whose script the reference run itself
cannot execute is left uncovered in the quote. Variants change one field at
a time, so a rule whose condition needs two non-default values (the
miniature's cargo bicycle kept outdoors) is not tested; there is no option
to add a quote by hand.

## How it is checked

These figures compare each twin with the reference run (`oracle.py`), not
with Socotra's platform, which was not run.

- The product library (commit `df4a7f8`), ledgers of 26 October 2026,
  python-liquid 2.3.1: 17 twins, 519 rules, 25 tables, 140 quote scenarios.
  All 992 expectations that can run pass, and 14 of 17 products reproduce
  every quote; the 100 other expectations depend on the four residue blocks
  and are pending (Homeowners 20, Product Liability 50, Travel Multi Trip
  30). The ledgers count 1,265 elements encoded, 76 approximated, 4
  residue. All load with 0 errors; the largest (Workers Compensation) runs
  its 130 tests in 2.6 s. Per product: the twins' index (private).
- The miniature, 8 December 2026, python-liquid 2.3.7: 28 of 28
  expectations of 7 quotes; 16 elements encoded, 1 approximated.
- `test_socotra.pl`: the unit tests; the end-to-end product test runs only
  when `fetch_sources.sh` has fetched the product library.

## What is not translated

Plugins, document templates (`*.template.liquid`: the ledger lists them),
claims forms and permissions. In a script: a filter that is neither Liquid
arithmetic nor a Socotra output filter, arithmetic on dates or times, a
variable assigned inside a loop and read after it, a loop over a repeatable
field group, an unknown tag. Each is a residue block holding the whole
script. In the product library:

| Product | Script | Why |
|---|---|---|
| Homeowners | `underwriting.guidelines.liquid` | a variable assigned inside the loop over the exposures and read after it (Liquid keeps the last item's value) |
| Product Liability | `Explosion_Mobile.premium.liquid` | a loop over a repeatable field group read through `field_groups_by_locator`, and a looked-up text split into an array |
| Travel Multi Trip | `benefit.premium.liquid`, `medical.premium.liquid` | the coverage timestamps, and `get_30_360_day_count`, a filter that is not Liquid (the reference run cannot execute these scripts either) |

The expectations that depend on these blocks (Homeowners' underwriting;
Product Liability's mobile explosion premium and the taxes, gross premium
and fees built on it; Travel's peril premiums) are pending: `le_migration`
finds them from the IR — a query whose rules reach what a residue block must
conclude (`concludes([...])` on the residue item) — and writes them as
comments, restored when the block is translated.

## Licences

`socotra/product-library` has no licence file. Its files are never copied
into this repository: `fetch_sources.sh` clones it into `sources/.cache/`
(git-ignored) and the twins are generated from that cache. The twins are
derived works, and each carries a copy of its product's configuration files
in `sources/`, so the twins are not published. They are written only to the
private place (`le2_paths:twins_dir(socotra, Dir)`), never to
`examples/migration/` of this repository; every ledger header states the
licence status (`licence` in its meta). `socotra/public` is MIT (the licence
text is in its README: "Copyright (c) 2022 Socotra"); it is fetched for
reference only (its `premium_test` harness is what the oracle's shims
follow) and nothing from it is copied. Its `product_examples/` folder holds
four product configurations under that MIT licence; the rating files of its
`pet` example are the same as those of the product library's `Pet`.

The miniature in `examples/migration/socotra/miniature/` is our own product,
written in Socotra's format, under Apache-2.0 with a disclaimer.

## History

- 13 September 2026: built as Phase 1a of the migration roadmap (reader,
  Liquid parser, reference-run oracle, fetch script, tests; 17 private twins
  with ledgers, quote scenarios and a quote-desk view each). Every test that
  could run passed (992), 14 of the 17 products reproduced every quote, and
  the 100 expectations behind the four residue blocks were pending.
- Residue mode, tried once: the Homeowners block was given to the Contract
  Assistant's residue mode (`le_contract_assistant.pl`, `mode: "residue"`,
  the twin as skeleton) with `gpt-5.5`: one draft and one repair call, 61 s,
  and the block came back translated with 0 errors and 80 of 80 tests
  passing (from 60 of 80). The rules and the run are in
  `homeowners/residue_r1_live_run.md`, beside the private twin. The twin
  itself keeps the block as residue until a person adopts the rules.
- 26 October 2026: the private twins regenerated (the current ledgers).
- November 2026: moved from the private lpsPlus repository into LE2's
  `migration/`.
- 8 December 2026: the miniature published; `copy_sources/3` no longer
  empties a file when the product folder is already in the output's
  `sources/` (it used to copy each file onto itself), with a test.
- 8 December 2026: after a practitioner's review, the miniature's first
  underwriting note no longer says "refer" next to a `reject`; the twin was
  written again, and differs only in that note.
- **9 December 2026** (MigrationsRenewalPlan, wave A). A field's title, as
  the product's file gives it, is the words of its template (`the annual
  revenue of *a location*`, not `the revenuethisyear of *a location*`), when
  no other field of the scope has that title and it holds no word that LE
  reserves (`register_title/3`, `field_words/3`). The 17 private twins
  rebuilt: 992 of 992.
- **9 December 2026, later** (wave B). An `if/elsif/else` (or a `case`) that
  tests one field against constants and gives constants, three branches or
  more, is a decision table (first match) and one rule that reads the field
  and looks the value up (`ladder_table/6`); the `else` stays an `otherwise`
  of that rule, for a field with no value. About 15 ladders of the private
  twins became tables (`the medical payments claims multiplier for the
  claims past five years of the policy is N under table …`). 992 of 992.

