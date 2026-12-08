# Rune and Logical English

*Kind: migration guide · Audience: modellers and developers of the Common Domain Model (CDM) and of ISDA's Digital Regulatory Reporting (DRR) in the Rune DSL · Status: current (checked 2026-12-08)*

This guide is for readers and authors of models in the Rune DSL (FINOS),
in particular the Common Domain Model (CDM) and the Digital Regulatory
Reporting (DRR) rules of the International Swaps and Derivatives Association
(ISDA). It assumes a working knowledge of Rune (`type`, `enum`, `func`,
`reporting rule`, `eligibility rule`, `report`) and of DRR's test packs, and
explains only the Logical English (LE) side. The translator reads `.rosetta`
files laid over DRR 7.14.0 and the CDM 6.29, and writes the closure of a
`report` (its reporting rules, eligibility rules and functions) as a
Logical English program, its *twin* (see
[the ideas you will meet](index.md#the-ideas-you-will-meet)); each field of
the report becomes a rule that cites its `[docReference]`, and each sample of
the report's test pack becomes a *scenario* with the values of the expected
report. An exporter writes the reporting rules changed in Logical English
back as Rune and runs them on DRR's engine. Functions that DRR implements in
Java, and a few expression shapes, are not translated:
[What is not translated](#what-is-not-translated) lists them.

## Contents

- [At a glance](#at-a-glance)
- [A small example](#a-small-example)
- [Try it](#try-it)
- [How Rune maps to Logical English](#how-rune-maps-to-logical-english)
- [Differences in meaning](#differences-in-meaning)
- [What is not translated](#what-is-not-translated)
- [Back to Rune](#back-to-rune)
- [How the translation was checked](#how-the-translation-was-checked)
- [The published twins](#the-published-twins)
- [See also](#see-also)

## At a glance

| | |
|---|---|
| Reads | a `.rosetta` file, or a zip of `.rosetta` files, optionally with a test pack in Rune's own format (`pipeline-*.json`, `test-pack-*.json`, the sample inputs and expected reports). The upload is laid over DRR 7.14.0 and the CDM 6.29: a file with the name of a DRR file replaces it, any other file is added |
| Writes | for the first `report` the upload declares, three LE files (the report's namespace, DRR's other namespaces it uses, the CDM functions they use), one scenario file per group of the test pack, and a ledger. A file without a `report` becomes the twin of its namespaces' functions |
| Back to Rune | **File ▸ Export to Another System… ▸ Rune**: the changed reporting rules, the report type as a subtype, and the report again; for the twins of DRR's 28 reports only |
| Needs | Python 3 to read the `.rosetta` files, and DRR 7.14.0 downloaded from ISDA's public Maven repository. To run an export on DRR's engine: Java and DRR's compiled Java |
| Checked against | the expected reports of DRR's test packs, which DRR's own Java (DRR 7.14.0, CDM 6.29.0, Rune 9.95.0) reproduces exactly; for the CDM's product qualification, the CDM's Java |
| Result | for DRR's 28 reports, 102,550 of 103,504 expected values agree (99.1%, 18 October 2026). Written back and run on DRR's engine, 2,197 of 2,249 reports are identical to DRR's. See [How the translation was checked](#how-the-translation-was-checked) |
| Twins | `examples/migration/rune/miniature/`, a small report of an imaginary regulator |
| Licence of the twins | the miniature: Apache-2.0. The twins of DRR's reports are not published: the ISDA DRR License (September 2023) allows DRR to be used and shared only without modifications, and a twin is a modified copy. The licence of the CDM, the Community Specification License 1.0, allows modified copies |

## A small example

Because the twins of DRR cannot be published, the example is a miniature
written for this guide in the format of Rune. It is not taken from DRR, the
CDM or Rune's own examples. It declares a `Trade`, a report type with three
fields, one `func`, one `eligibility rule`, three `reporting rule`s, and the
`report` that ties them together:

<!-- from: examples/migration/rune/miniature/sources/miniature-reporting.rosetta -->
```
namespace miniature.reporting : <"A miniature trade report of an imaginary regulator.">
version "1"

// Written by Logical Contracts as an illustration, in the file format of Rune (the Rune DSL of FINOS).
// It is not taken from ISDA's Digital Regulatory Reporting, the CDM or Rune's own examples. Apache-2.0.

body Authority MiniRegulator <"An imaginary regulator.">

corpus Regulation "Mini Reporting Rules" MiniRules

type Trade:
    tradeId string (1..1)
    notional number (1..1)
    currency string (1..1)
    cleared boolean (1..1)

type MiniTradeReport:
    tradeIdentifier string (1..1)
        [ruleReference TradeIdentifier]
    notionalAmount number (1..1)
        [ruleReference NotionalAmount]
    largeTrade boolean (1..1)
        [ruleReference LargeTrade]

func IsLargeTrade: <"A trade of one million or more.">
    inputs:
        trade Trade (1..1)
    output:
        result boolean (1..1)
    set result:
        trade -> notional >= 1000000

report MiniRegulator MiniRules in T+1
    from Trade
    when IsReportable
    with type MiniTradeReport

eligibility rule IsReportable from Trade: <"A trade that is not cleared is reported.">
    filter cleared = False

reporting rule TradeIdentifier from Trade: <"Trade identifier">
    tradeId

reporting rule NotionalAmount from Trade: <"Notional amount">
    notional

reporting rule LargeTrade from Trade: <"Large trade">
    IsLargeTrade(item)
```

Its test pack, in the format that Rune's own tools read, has two samples,
`large-trade` and `small-trade`. The second sample's input and expected
report are:

<!-- from: examples/migration/rune/miniature/sources/input/trades/small-trade.json -->
```json
{ "tradeId" : "T-1002", "notional" : 40000, "currency" : "USD", "cleared" : false }
```

<!-- from: examples/migration/rune/miniature/sources/output/mini-trade-report/trades/small-trade.json -->
```json
{ "tradeIdentifier" : "T-1002", "notionalAmount" : 40000, "largeTrade" : false }
```

The translator writes the report's namespace as the following program. The
header comment, with the translator's disclaimer, is omitted:

<!-- from: examples/migration/rune/miniature/miniregulator_minirules.le lines 3-73 -->
```
the target language is: prolog.

the knowledge base miniregulator_minirules includes these resources:
    miniregulator_minirules_drr.

the templates are:
    the MiniRegulator MiniRules field *a field* of *a trade* is *a value*.
    the cleared of *a trade* is *a flag*; one value.
    the notional of *a trade* is *a notional*; one value.
    the trade id of *a trade* is *a trade id*; one value.
    *a trade* is large trade; memorable.
    *a trade* is reportable; memorable.
    the large trade of *a trade* is *a value*; memorable.
    the notional amount of *a trade* is *a value*; memorable.
    the trade identifier of *a trade* is *a value*; memorable.
    *a value* meets condition 1 of large trade beside *a second value*.
    *a value* meets condition 2 of large trade beside *a second value*.

the knowledge base miniregulator_minirules includes:

% function miniature.reporting.IsLargeTrade: A trade of one million or more.
a trade is large trade if
    the notional of the trade is a notional N
    and N >= 1000000.

% eligibility rule miniature.reporting.IsReportable: A trade that is not cleared is reported.
a trade is reportable if
    the cleared of the trade is "false".

% reporting rule miniature.reporting.LargeTrade: Large trade
the large trade of a trade is a value if
    the trade meets condition 1 of large trade beside the value
    or the trade meets condition 2 of large trade beside the value.

a value meets condition 2 of large trade beside a second value if
    it is not the case that the value is large trade
    and the second value is equal to "false".

a value meets condition 1 of large trade beside a second value if
    it is not the case that
        it is not the case that the value is large trade
    and the second value is equal to "true".

% reporting rule miniature.reporting.NotionalAmount: Notional amount
the notional amount of a trade is a value if
    the notional of the trade is the value.

% reporting rule miniature.reporting.TradeIdentifier: Trade identifier
the trade identifier of a trade is a value if
    the trade id of the trade is the value.

the MiniRegulator MiniRules field tradeIdentifier of a trade is a value if
    the trade identifier of the trade is the value
    and the value is not equal to "".

the MiniRegulator MiniRules field notionalAmount of a trade is a value if
    the notional amount of the trade is the value
    and the value is not equal to "".

the MiniRegulator MiniRules field largeTrade of a trade is a value if
    the large trade of the trade is the value
    and the value is not equal to "".

query field_trade_identifier is:
    the MiniRegulator MiniRules field tradeIdentifier of instruction is which value.

query field_notional_amount is:
    the MiniRegulator MiniRules field notionalAmount of instruction is which value.

query field_large_trade is:
    the MiniRegulator MiniRules field largeTrade of instruction is which value.
```

The two lower layers, `miniregulator_minirules_drr.le` and
`miniregulator_minirules_cdm.le`, are empty here, because the miniature uses
no rule of DRR and no function of the CDM. The test pack becomes this
scenario file:

<!-- from: examples/migration/rune/miniature/trades.le -->
```
% MiniRegulator MiniRules: the scenarios of the model's own test pack, group trades, one per input, with the values of its expected report.

the target language is: prolog.

the knowledge base trades includes these resources:
    miniregulator_minirules.

the knowledge base trades includes:

scenario trades_large_trade is:
    the cleared of instruction is "false".
    the notional of instruction is 2500000.
    the trade id of instruction is "T-1001".
    eligible expects answers ["instruction is reportable"].
    field_trade_identifier expects answers ["the MiniRegulator MiniRules field tradeIdentifier of instruction is T-1001"].
    field_notional_amount expects answers ["the MiniRegulator MiniRules field notionalAmount of instruction is 2500000"].
    field_large_trade expects answers ["the MiniRegulator MiniRules field largeTrade of instruction is true"].

scenario trades_small_trade is:
    the cleared of instruction is "false".
    the notional of instruction is 40000.
    the trade id of instruction is "T-1002".
    eligible expects answers ["instruction is reportable"].
    field_trade_identifier expects answers ["the MiniRegulator MiniRules field tradeIdentifier of instruction is T-1002"].
    field_notional_amount expects answers ["the MiniRegulator MiniRules field notionalAmount of instruction is 40000"].
    field_large_trade expects answers ["the MiniRegulator MiniRules field largeTrade of instruction is false"].

query report is:
    the MiniRegulator MiniRules field which field of instruction is which value.

query eligible is:
    instruction is reportable.

query field_large_trade is:
    the MiniRegulator MiniRules field largeTrade of instruction is which value.

query field_notional_amount is:
    the MiniRegulator MiniRules field notionalAmount of instruction is which value.

query field_trade_identifier is:
    the MiniRegulator MiniRules field tradeIdentifier of instruction is which value.
```

In the scenario `trades_small_trade`, the query `field_large_trade` gives
one answer, "the MiniRegulator MiniRules field largeTrade of instruction is
false". The editor shows its explanation as a tree that opens one level at a
time; written out, it reads:

```
the MiniRegulator MiniRules field largeTrade of instruction is false, because
    the large trade of instruction is false, because
        instruction meets condition 2 of large trade beside false, because
            it is not the case that instruction is large trade
                (because the notional of instruction is 40000
                 and 40000 is greater than or equal to 1000000 fails)
            and false is equal to false
    and false is not equal to
```

The last line is the check that the value is not the empty text `""`, which
the explanation prints as nothing.

Each part of the Rune model has a counterpart in the twin:

- Each attribute that a rule reads became a *template*, a sentence pattern
  with places for its arguments (see the [glossary](../reference/glossary.md)),
  such as `the notional of *a trade* is *a notional*`; `; one value` records
  the cardinality `(1..1)`. `currency` is read by no rule, so it has no
  template, and the scenarios do not state it.
- The input of the report is always the individual `instruction`, the name
  that DRR's twins give to a `TransactionReportInstruction`. Each attribute
  of the sample input is a fact about it.
- `func IsLargeTrade`, whose output is a `boolean`, became a sentence that
  holds or not: `a trade is large trade`. A `boolean` value is the text
  `"true"` or `"false"`, so `filter cleared = False` became
  `the cleared of the trade is "false"`.
- `reporting rule LargeTrade` must give `true` or `false`, so the translator
  wrote it as two alternatives, each a rule of its own ("meets condition 1",
  "meets condition 2"). The first contains a double negation because the
  translator writes each alternative of an `or` that starts with a negation
  as a separate rule (see [Core Logical English only](#core-logical-english-only)).
  The editor's verifier warns about these two rules: a negation calls a
  `memorable` sentence, and a place is named only under a negation. Both
  warnings concern efficiency and form; the rules are always called with the
  trade given, and the answers are correct.
- Each field of the report type became a rule
  `the MiniRegulator MiniRules field <attribute> of a trade is a value`,
  named by the attribute, which reads the rule of its `[ruleReference]`.
  The condition `the value is not equal to ""` leaves out an empty text, as
  DRR's report leaves out an empty field.
- The `eligibility rule` became the query `eligible`, which each scenario
  expects to hold; the field rules do not test it, as `when IsReportable`
  is the report's condition, not the rules'.
- The ledger (`miniregulator_minirules.ledger.md`) marks all five
  definitions *encoded*.

## Try it

On the hosted service the translators are available to every signed-in
visitor (see [the sign-in](index.md#the-ideas-you-will-meet)). To run the
miniature:

1. Open
   [`https://le2.logicalcontracts.com/editor/index.html?example=migration/rune/miniature/trades`](https://le2.logicalcontracts.com/editor/index.html?example=migration/rune/miniature/trades),
   or select **File ▸ Open example from server…** and choose
   `migration/rune/miniature/trades`.
2. In the **Query** tab, select the scenario `trades_small_trade` and the
   query `field_large_trade` (see [Running queries](../guide/editor.md#running-queries)).
3. Click **Query**. The answer is *the MiniRegulator MiniRules field
   largeTrade of instruction is false*.
4. Click the answer to see its explanation.
5. Select **Misc ▸ Run the Program's Tests…** to check both scenarios.

To translate another model:

1. Select **File ▸ Open…** (or **File ▸ Import from Another System…**).
2. Choose a `.rosetta` file, or a zip of `.rosetta` files. To get scenarios
   from the model's own test pack, put its `pipeline-*.json` and
   `test-pack-*.json` files, with the inputs and expected reports they name,
   in the zip, as in the miniature's `sources/` folder. A DRR report without
   such files gets the scenarios of DRR's own test pack.
3. Read the notes that open with the twin. They count the definitions
   encoded, approximated and left as residue, and the scenarios written.
4. Open a scenario file and query, as above.

The translation runs over the whole of DRR 7.14.0 and takes from about half
a minute for the miniature to several minutes for a DRR trade report. A trade
report's twin also takes minutes to load the first time it is queried; later
queries take seconds.

On a local installation, after `migration/rune/fetch_sources.sh`, the
scenarios run from the root of the repository with:

```sh
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/rune/miniature/trades.le', R), print_test_result(R), halt."
```

The command that writes the miniature's twin again is in its
[README](../../../examples/migration/rune/miniature/README.md).

## How Rune maps to Logical English

The table follows the order of a Rune model.

| Rune | Logical English | Note |
|---|---|---|
| `namespace` | one of three files: the report's own namespace (`<report>.le`), DRR's other namespaces (`<report>_drr.le`), the CDM and the models DRR builds on (`<report>_cdm.le`) | Each file includes the next, so an explanation goes from a field down to the facts of the trade |
| an attribute of a `type`, `trade -> product` | a template, `the product of *a trade* is *a product*`; a path is a chain of such sentences | One template per attribute name that the closure reads; an attribute shared by several types has one template, with a general word for its owner |
| an object in the input JSON | an individual named after its type (`party_7`), with a fact for each attribute; the report's input is `instruction` | DRR's copies of one keyed object (a party with its `key`) are one individual |
| an `enum` value | its text in DRR's JSON, in quotes: `"LEI"`, `"NonFinancial"` | |
| a `choice` | the options of the choice, each an attribute | A type that extends a choice has the choice's options |
| `func` | a rule with one place for each input and one for the output; a `func` whose output is a `boolean`, a sentence (`*an economic terms* qualifies as asset class credit`) | An input `(1..1)` is a value; `(0..1)` and `(0..*)` are a list |
| `alias` in a `func` | a rule of its own on the function's inputs | |
| a `func` with `[codeImplementation]` | a rule of the library `rune.le` (dates, rounding, `StringContains`), or a residue block | See [What is not translated](#what-is-not-translated) |
| `reporting rule R from T` | a rule that concludes `the <r> of *a t* is *a value*`, marked `memorable` so that each value is worked out once per query | |
| `eligibility rule` | a sentence about the input, `*a trade* is reportable`, and a query that each scenario expects to hold | |
| `report ... with type`, `[ruleReference]` | one rule per field, `the <body> <corpus> field <field> of an instruction is a value`, with a query per field | The rule follows Rune's `RuleReferenceService`: an outer `[ruleReference for x -> y R]` wins over the attribute's own |
| `[docReference]` of a regulator's corpus | the field rule's citation: `rule <label> with provenance "<document, place>", confer "<provision>":` | See [Citations](#citations) |
| `[docReference ISDA ...]` (the industry's reading) | a comment above the rule, `Industry reading, <source, date>: "<provision>"` | LE keeps one document per rule |
| `filter`, `extract`, `then` | conditions on each element, with the implicit `item` bound; the result, `the list of each V such that ...` | |
| `only-element`, `first`, `last`, `distinct`, `count`, `sum`, `max`, `sort` | the list, then an operation of the library: `the only element of *a list* is *a value*` | |
| `exists`, `is absent` | a value exists; `it is not the case that` a value exists | |
| `=`, `<>`, `any =`, `all =` | comparisons, with Rune's reading of an empty side | See [Differences in meaning](#differences-in-meaning) |
| `if ... then ... else` at the top of a rule | one rule per branch; the second has `it is not the case that` the test | |
| `if` inside an expression, `or` | alternatives; one that starts with a negation, a list or an aggregate becomes a rule `*a value* meets condition N of <definition>` | See [Core Logical English only](#core-logical-english-only) |
| a list of twenty constants or more, or of `enum` values turned into text | one membership, `the value is in [...]` | DRR's list of 250 floating rate names is one condition |
| a constructor, `PriceFormat { decimal: ..., ... }` | a value made from the place in the source and the inputs, with a rule for each attribute | |
| a test pack (`pipeline-*.json`, `test-pack-*.json`) | one scenario file per test pack, one scenario per sample, one expected answer per field value and one for eligibility | |

### Citations

The miniature cites nothing. With one annotation added to its
`TradeIdentifier`:

```
reporting rule TradeIdentifier from Trade: <"Trade identifier">
    [docReference MiniRegulator MiniRules section "4" provision "The report shall identify the trade by its identifier."]
    tradeId
```

the translator writes the rule with a label and a citation (this pair was
produced by running the translator on a copy of the miniature with that
line added; it is not a file of the repository):

```
% reporting rule miniature.reporting.TradeIdentifier: Trade identifier
rule reporting_trade_identifier with provenance "MiniRegulator Mini Reporting Rules, section 4",
        confer "The report shall identify the trade by its identifier.":
the trade identifier of a trade is a value if
    the trade id of the trade is the value.
```

The document is the body and the corpus's display name, followed by each
segment of the reference (`dataElement` is written "data element"). The
editor shows the citation beside the rule and in every explanation that uses
it, so that a field's value can be followed back to the passage of the
regulation.

### Core Logical English only

Core Logical English cannot write an alternative of an `or` that starts
with a negation, a list or an aggregate inside a larger condition. The
translator writes each such alternative as a rule of its own, "*a value*
meets condition N of <definition>", whose places are the variables that the
alternative shares with the rest of its rule; an alternative that shares
more than twenty variables is left in place. The places are joined by
*beside* rather than *with*, because *with* occurs inside attribute names
("the payout leg with auxiliary"). The twins therefore need nothing beyond
core Logical English, and the exporter reads these rules back in place.

## Differences in meaning

The twins follow Rune's runtime (`ExpressionOperatorsNullSafe` of Rune 9.95.0)
on empty values: `a = b` is false when one side is empty, `a <> b` is true
when either side is empty, and an `if` whose test is empty takes its `then`
branch, because the runtime takes a test as true when all of its values are
true. A function is still called when an input of cardinality `(0..1)` is
empty; the input is then `nothing`. A field of one value takes the rule's
value only when the rule gives exactly one value, as DRR's generated Java
does, and an empty text is not reported.

The other differences:

- **`distinct` of objects.** DRR compares two objects by their contents; the
  twin compares the individuals' names, so two objects with the same contents
  count twice. This accounts for most of the differences in the report of
  the Japan Financial Services Agency (JFSA): 170 values of its technical
  record identifier.
- **Numbers.** A Logical English number with a fraction is a floating-point
  number, so a number of more than fifteen significant digits is rounded.
  The default notional 99999999999999999999.99999 of the reports of the
  Canadian Securities Administrators (CSA) becomes 1.0e20.
- **Reference data.** DRR's Java fetches the ISO 10383 market identifier
  codes (MICs) from iso20022.org while it runs. The twins hold, as facts, the
  records of the 22 venues that the test packs name, out of 2,883; another
  venue has no record.
- **The clock.** The library uses DRR's testing clock (the reporting
  timestamp of the test packs, 29 April 2024), as DRR's test harness does.

Each report reads one instruction at a time, and DRR reports each event in
the life of a trade separately, so the twins are Logical English programs
and not programs of Logical English for LPS, which would be needed for
values that change over time.

## What is not translated

Where the translator cannot write a definition, the twin keeps its Rune text
as a *residue block* (see [the ideas you will meet](index.md#the-ideas-you-will-meet)),
with the reason, and the ledger records it. In DRR's trade reports the
residue is mainly:

- functions that DRR implements in Java and that compute rather than read:
  `Create_ContinuousPriceSchedule` and `Create_ContinuousQuantitySchedule`
  (the schedules of a trade whose notional or price changes over time),
  `BusinessCenterHolidays`, `VectorOperation`, `ToTime` and `ToDateTime`;
- a `switch` on types.

The ledger of the CFTC Part 45 twin, for example, has 1,033 definitions
encoded, 5 approximated (each loses one branch of a `switch`, or a name the
translator cannot resolve) and 4 residue; those of the two EMIR trade
reports, 1,172 and 1,164 encoded, 5 approximated and 12 residue each.

The scenarios of a DRR test pack keep every expected value. A value that
depends on a residue block is not marked *pending*: the twin does not give
it, and the measure in
[How the translation was checked](#how-the-translation-was-checked) counts it
as missing.

The `condition` blocks of a `type` and the `condition` and `post-condition`
blocks of a `func` are read but not translated, so a twin does not validate
its input. The reporting timeline of a `report` (`in T+1`) is not used.

## Back to Rune

**File ▸ Export to Another System… ▸ Rune** writes back a twin of one of
DRR's 28 reports after its rules have been changed in Logical English. The
twin records a fingerprint of each rule as it was written, so the exporter
knows which rules changed. It writes, in a namespace of its own
(`drr.lpsplus.<twin>`):

- each changed reporting rule of the report's namespace, as Rune again,
  under its name followed by `LE`, with a comment that gives the lines of the
  Logical English rules it came from;
- the report type as a subtype, `<Type>LE extends <Type>`, that overrides
  each attribute holding a field whose rule changed, with every
  `[ruleReference]` under that attribute;
- the `report` again, with that type.

Every rule that was not changed stays DRR's own. When the server has Java
and DRR's compiled model, the exporter then runs the result on DRR's engine:
Rune's validator reads the file, Rune's generator writes its Java, and DRR's
Java computes the report of each instruction of the test pack. The notes say
how many reports are identical to DRR's expected ones and which fields
differ. The first export of a session takes a few minutes while the engine
starts, and each later one about a minute. Otherwise the notes give the
command that runs it, and a link to the Community edition of Rosetta
(REGnosys, [ui.rosetta-technology.io](https://ui.rosetta-technology.io)),
where the file can be pasted into a model.

The exporter refuses, with the reason and the line, and writes nothing:

- a change to a rule of a lower file (DRR's other namespaces, or the CDM);
- a change to a field's own rule (change the reporting rule it reads
  instead);
- a condition that the way back does not read yet, mostly a condition that
  uses a value that no earlier condition gives.

Of the 1,280 reporting rules in the main files of the 28 twins, 143 are in
the third case. **Write anyway, with residues** exports the other changes,
and the rules it had to leave out stay DRR's own. A number of more than fifteen significant digits is written back
rounded (see [Differences in meaning](#differences-in-meaning)). A model of
one's own, such as the miniature, is not exported yet.

<a id="how-well-it-works"></a>

## How the translation was checked

The oracle is DRR's own Java: DRR 7.14.0 with the CDM 6.29.0 and Rune
9.95.0, from ISDA's public Maven repository, run as DRR's test harness runs
it (references resolved, DRR's testing clock). On the 195 instructions of
the CFTC Part 45 test pack it gives the expected report of the test pack for
all 195, 11,652 of 11,652 field values. The twins are therefore compared with
the expected reports of the test packs.

The unit of the forward check is the *expected value*: each field value of
an instruction's expected report (a list's repeated values counted once),
plus one expectation per instruction that the report's eligibility rule
holds. A value is *missing* when the twin does not give it, and *extra*
when the twin gives a value that the expected report does not have. The
figures are from the run of 18 October 2026, after DRR's two `pre-enrich`
samples of each trade report were added to the scenarios:

| Report | Regulator | Instructions | Expected values that agree |
|---|---|---|---|
| CFTC Part 45, swap data reporting | Commodity Futures Trading Commission (United States) | 197 | 11,910 of 11,960 (99.6%) |
| CFTC Part 43, real-time public reporting | Commodity Futures Trading Commission | 197 | 8,127 of 8,163 (99.6%) |
| SEC trade | Securities and Exchange Commission (United States) | 178 | 8,858 of 8,888 (99.7%) |
| SEC PPD, public price dissemination | Securities and Exchange Commission | 178 | 6,838 of 6,855 (99.8%) |
| CSA trade | Canadian Securities Administrators | 219 | 12,084 of 12,163 (99.4%) |
| CSA PPD, public price dissemination | Canadian Securities Administrators | 219 | 8,538 of 8,600 (99.3%) |
| ESMA EMIR trade | European Securities and Markets Authority (European Union) | 189 | 9,601 of 9,675 (99.2%) |
| FCA UK EMIR trade | Financial Conduct Authority (United Kingdom) | 156 | 8,027 of 8,093 (99.2%) |
| ASIC trade | Australian Securities and Investments Commission | 178 | 6,148 of 6,193 (99.3%) |
| MAS trade | Monetary Authority of Singapore | 178 | 6,654 of 6,707 (99.2%) |
| HKMA trade | Hong Kong Monetary Authority | 178 | 8,406 of 8,619 (97.5%) |
| JFSA trade | Japan Financial Services Agency | 178 | 6,734 of 6,963 (96.7%) |
| 16 margin and valuation reports | the eight regulators above other than the SEC, one of each kind | 28 | 625 of 625 (100%) |
| **All 28 reports** | nine regulators in eight jurisdictions | **2,273** | **102,550 of 103,504 (99.1%)** |

In all, 954 expected values are missing and 605 values are extra. The ESMA
count includes three trades of DRR's test pack with one fact changed, whose
expected reports were computed by DRR's Java. The differences are the values
that depend on a residue block, the differences in meaning above, and a few
expression shapes read differently (a change in notional after a partial
termination, a fixing date, the action type of three event chains in CFTC
Part 45).

The way back was measured on 8 October 2026, before the `pre-enrich`
samples were added, so on 2,249 instructions: the 2,221 of the twelve trade
reports and the 28 of the margin and valuation reports. Every reporting rule
of the main file of each twin was written back, changed or not: 1,137 of
the 1,280 rules (89%); the other 143 are those of
[Back to Rune](#back-to-rune). The result, run on DRR's engine, gave 2,249
reports, one per instruction, and 2,197 of them (97.7%) are identical to
DRR's expected report. Twenty-four of the 28 reports are identical for every
instruction. The 52 reports that differ are 25 in each CSA report (24 in a
notional quantity whose limit, 99999999999999999999.99999, is written back
as 1.0e+20, and one in a leg 2 quantity), and 2 in each of the HKMA and MAS
trade reports (the field `cleared` of two withdrawal events, where the twins
themselves differ from DRR).

Three further checks:

- The parser of Rune expressions, written after Rune's grammar
  (`Rosetta.xtext` of Rune 9.95.0), prints all 10,479 expressions of DRR and
  of the CDM it carries back to their own tokens (7 October 2026).
- The twin of the CDM's `cdm.product.qualification` (172 definitions, 1
  approximated) gives the same answer as the CDM's Java for all 22,000
  questions asked: its 100 qualification functions on each of the 220
  products of DRR's test pack (8 October 2026).
- The miniature passes its 8 expected answers (3 fields and eligibility for
  each of its 2 samples) on 8 December 2026. Its expected reports were
  written by hand from the rules: Rune's engine was not run on it.

## The published twins

`examples/migration/rune/miniature/` holds the miniature of this guide: the
model and its test pack in `sources/`, the twin in three files, the scenario
file `trades.le`, the library `rune.le` and `rune.pl` that every Rune twin
includes, the ledger, and the files the exporter needs. Its README gives the
disclaimer and the command that writes the twin again. It is under
Apache-2.0, as is this repository.

The twins of DRR's 28 reports, and the twin of the CDM's product
qualification (whose scenarios come from DRR's test pack), are kept
privately by Logical Contracts. A local installation writes them to the
folder named by `LE_PRIVATE_TWINS_DIR`, or to `build/private/`. How to build
and measure them, and the record of the work, are in the translator's
[README](../../../migration/rune/README.md).

## See also

- Rune: [finos/rune-dsl](https://github.com/finos/rune-dsl), with its
  documentation in `website/docs/`; the CDM:
  [finos/common-domain-model](https://github.com/finos/common-domain-model)
- [Other systems: importing and exporting](index.md), and [the gallery](gallery.md)
- [The editor](../guide/editor.md), and [the Logical English reference](../reference/language.md)
  (templates, `memorable`, provenance, and section 14 on included files)

*Logical English is not a product of FINOS, ISDA or REGnosys, and they do
not endorse it.*
