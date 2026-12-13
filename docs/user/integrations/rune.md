# Rune and Logical English

*Kind: migration guide · Audience: modellers and developers of the Common Domain Model (CDM) and of ISDA's Digital Regulatory Reporting (DRR) in the Rune DSL · Status: current (checked 2026-12-08)*

This guide is for readers and authors of models in the Rune DSL (FINOS),
in particular the Common Domain Model (CDM) and the Digital Regulatory
Reporting (DRR) rules of the International Swaps and Derivatives Association
(ISDA). It assumes a working knowledge of Rune (`type`, `enum`, `func`,
`reporting rule`, `eligibility rule`, `report`) and of DRR's test packs, and
explains only the Logical English (LE) side. The translator reads `.rosetta`
files together with DRR 7.14.0 and the CDM 6.29, and writes the *closure* of
a `report` as a Logical English program, its *twin* (see
[the ideas you will meet](index.md#the-ideas-you-will-meet)). The closure is
everything the report's fields depend on, transitively: the reporting rules
they name, its eligibility rules, the rules and functions these call, and
the attributes and enumerations all of them read (`rune_closure.pl`). Each field of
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
| Reads | a `.rosetta` file, or a zip of `.rosetta` files, optionally with a test pack in Rune's own format (`pipeline-*.json`, `test-pack-*.json`, the sample inputs and expected reports). The uploaded files are copied into a folder of DRR 7.14.0's `.rosetta` files (which include the CDM 6.29's): an uploaded file whose *file name* is that of a DRR file replaces it, any other is added, and the translator's own parser reads the whole folder as one model. Rune's validator is not run on an upload |
| Writes | for the first `report` the upload declares, three LE files (the report's namespace, DRR's other namespaces it uses, the CDM functions they use), one scenario file per group of the test pack, and a ledger. A file without a `report` becomes the twin of its namespaces' functions |
| Back to Rune | **File ▸ Export to Another System… ▸ Rune**: the changed reporting rules, the report type as a subtype, and the report again; for the twins of DRR's 28 reports only |
| Needs | Python 3 to read the `.rosetta` files, and DRR 7.14.0 downloaded from ISDA's public Maven repository. To run an export on DRR's engine: Java and DRR's compiled Java |
| Checked against | the expected reports of DRR's test packs, which DRR's own Java reproduces exactly (DRR 7.14.0 with the versions its parent POM pins: CDM 6.29.0, Rune 9.95.0, `rosetta-common` 11.133.0); for the CDM's product qualification, the CDM's Java |
| Result | for DRR's 28 reports, 102,550 of 103,504 expected values agree (99.1%, 18 October 2026). Written back and run on DRR's engine, 2,197 of 2,249 reports are identical to DRR's. See [How the translation was checked](#how-the-translation-was-checked) |
| Twins | `examples/migration/rune/miniature/`, a small report of an imaginary regulator |
| Licence of the twins | the miniature: Apache-2.0. The twins of DRR's reports are not published: the ISDA DRR License (September 2023) allows DRR to be used and shared only without modifications, and a twin is a modified copy. The licence of the CDM, the Community Specification License 1.0, allows modified copies |

## A small example

Because the twins of DRR cannot be published, the example is a miniature
written for this guide in the format of Rune. It is not taken from DRR, the
CDM or Rune's own examples:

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

Its test pack is modelled on the format of DRR's test packs (Rune's
`PipelineModel` and `TestPackModel`), without the `assertions` block of
DRR's samples (counts of paths and validation failures), which the
translator does not read. It has two samples, `large-trade` and
`small-trade`, and their expected reports were written by hand from the
rules: Rune's engine was not run on the miniature. The second sample's input
and expected report are:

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

<!-- from: examples/migration/rune/miniature/miniregulator_minirules.le lines 3-64 -->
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
    it is not the case that
        it is not the case that the trade is large trade
    and the value is equal to "true"
    otherwise the value is equal to "false".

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
        it is not the case that it is not the case that it is not the case that instruction is large trade
            (because it is not the case that instruction is large trade,
             because the notional of instruction is 40000
             and 40000 is greater than or equal to 1000000 fails)
        and false is equal to false
    and false is not equal to
```

The last line is the field rule's condition `the value is not equal to ""`,
which leaves an empty text out of the report; the explanation prints the
empty text as nothing.

The twin reads as follows, part by part.

The attributes that a rule reads became *templates*, sentence patterns with
places for their arguments (see the [glossary](../reference/glossary.md)):
`the notional of *a trade* is *a notional*`, where `; one value` records the
cardinality `(1..1)`. No rule reads `currency`, so it has no template and the
scenarios do not state it. The input of a report, whatever its type, is the
individual `instruction`: here a `Trade`, in DRR's trade reports a
`TransactionReportInstruction`. A `boolean` is the text `"true"` or
`"false"`, so `filter cleared = False` became
`the cleared of the trade is "false"`.

`func IsLargeTrade`, whose output is a `boolean`, became a sentence that
holds or not, `a trade is large trade`. The rules and functions are marked
`memorable`, so that each answer is worked out once per query (see
[memorable templates](../reference/language.md#25-memorable-templates--memorable)).

`reporting rule LargeTrade` gives a `boolean` *value*, so the translator has
to turn the sentence into `"true"` or `"false"`. It writes every call of a
boolean `func` used as a value in one form, whatever its arguments: an
`otherwise` cascade whose first alternative gives `"true"` if the call holds,
and whose second gives `"false"`. Because a call can hold in several ways (a
path with several values, several rules), the first alternative tests the
call under a double negation, `it is not the case that it is not the case
that`, which holds once at most; otherwise the rule would give `"true"` once
for each way. The second alternative applies only when the first fails, so
its guard is the negation of that test: the explanation above shows the
three negations. Until 13 December 2026 the two alternatives were rules of
their own, "*a value* meets condition 1 of large trade", because core
Logical English cannot write an alternative of an `or` that begins with a
negation (see [Core Logical English only](#core-logical-english-only)).

Each field of the report type became a rule
`the MiniRegulator MiniRules field <attribute> of a trade is a value`, which
reads the rule of the attribute's `[ruleReference]`. The `eligibility rule`
became the sentence `a trade is reportable` and the query `eligible`. The
field rules do not test eligibility: they give a value for an ineligible
trade too. A sample of a cleared trade (`"cleared" : true`) would have no
answer to `eligible`, and its fields would still be computed. The test pack
format has no place to say that a sample is not reportable, and every
sample of DRR's test packs is reportable, so the translator expects
`eligible` to hold in every scenario; the miniature therefore has no
ineligible sample.

The ledger (`miniregulator_minirules.ledger.md`) marks all five definitions
*encoded*.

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
   The expected values are those of the hand-written expected reports.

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

On a local installation the miniature's scenarios run from the root of the
repository, with nothing downloaded:

```sh
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/rune/miniature/trades.le', R), print_test_result(R), halt."
```

Writing the twin again needs DRR 7.14.0, which
`migration/rune/fetch_sources.sh` downloads; the command is in the
miniature's [README](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/examples/migration/rune/miniature/README.md).

## How Rune maps to Logical English

The table follows the order of a Rune model.

| Rune | Logical English | Note |
|---|---|---|
| `namespace` | one of three files: the report's own namespace (`<report>.le`), DRR's other namespaces (`<report>_drr.le`), the CDM and the models DRR builds on (`<report>_cdm.le`) | Each file includes the next, so an explanation goes from a field down to the facts of the trade |
| an attribute of a `type`, `trade -> product` | a template, `the product of *a trade* is *a product*`; a path is a chain of such sentences | One template per attribute name that the closure reads; an attribute shared by several types has one template, with a general word for its owner |
| an object in the input JSON | an individual named after its type (`party_7`), with a fact for each attribute; the report's input is `instruction` | DRR's copies of one keyed object (a party with its `key`) are one individual |
| an `enum` value | its text in DRR's JSON, in quotes: `"LEI"`, `"NonFinancial"` | |
| a `choice` | the options of the choice, each an attribute | A `type` may extend a `choice`, and then has its options: in the CDM 6.29, `type BasketConstituent extends Observable`, where `Observable` is a `choice` (`observable-asset-type.rosetta`) |
| `func` | a rule with one place for each input and one for the output; a `func` whose output is a `boolean`, a sentence (`*an economic terms* qualifies as asset class credit`) | An input `(1..1)` is a value; `(0..1)` and `(0..*)` are a list |
| `alias` in a `func` | a rule of its own on the function's inputs | |
| a `func` with `[codeImplementation]` | a rule of the library `rune.le` (dates, rounding, `StringContains`), or a [residue block](index.md#the-ideas-you-will-meet), the Rune text kept as a comment with the reason | See [What is not translated](#what-is-not-translated) |
| `reporting rule R from T` | a rule that concludes `the <r> of *a t* is *a value*`, marked `memorable` so that each value is worked out once per query | |
| `eligibility rule` | a sentence about the input, `*a trade* is reportable`, and a query that each scenario expects to hold | |
| `report ... with type`, `[ruleReference]` | one rule per field, `the <body> <corpus> field <field> of an instruction is a value`, with a query per field | The rule follows Rune's `RuleReferenceService`: an outer `[ruleReference for x -> y R]` wins over the attribute's own. A field with `[ruleReference empty]` gets no rule and is not reported |
| `[docReference]` of a regulator's corpus | the field rule's citation: `rule <label> with provenance <document> at "<place>", confer "<provision>":` | See [Citations](#citations) |
| `[docReference ISDA ...]` | the rule's `according to` and `because`: `according to "<source, date>", because "<provision>"`; a second reading, a comment above the rule | Any `[docReference]` whose body name begins with `ISDA` is taken as the industry's reading; the first other one is the citation. LE keeps one document per rule |
| `filter`, `extract`, `then` | conditions on each element, with the implicit `item` bound; the result, `the list of each V such that ...` | |
| `only-element`, `first`, `last`, `distinct`, `count`, `sum`, `max`, `sort` | the list, then an operation of the library: `the only element of *a list* is *a value*` | |
| `exists`, `is absent` | a value exists; `it is not the case that` a value exists | |
| `=`, `<>`, `any =`, `all =` | comparisons, with Rune's reading of an empty side | See [Differences in meaning](#differences-in-meaning) |
| `if ... then ... else` at the top of a rule | when every branch gives a constant (an enumeration's value, a text, a number, `True`): one rule, an `otherwise` cascade, each alternative its test and `the value is equal to "MTMA"`; otherwise one rule per branch, the second with `it is not the case that` the test | The cascade is written only where LE's guard of an alternative is exactly Rune's test, so a branch that gives no value does not fall through to the next one, as in Rune (since 12 December 2026). A cascade that tests one value against constants and gives constants, such as DRR's maps from one enumeration to another (`if dayCountFraction = ... then "A001" else if ...`), is a decision table of first match (`the table cde_1_day_count_convention`) and one rule that looks the value up in it (since 13 December 2026: 14 tables in the trade twins, all in their DRR layers) |
| `if` inside an expression, `or` | alternatives; one that starts with a negation, a list or an aggregate becomes a rule `*a value* meets condition N of <definition>`. An `if … else` inside an expression whose branches give constants, and a yes-or-no function or test used as a value, are an `otherwise` cascade instead (`… and the value is equal to "true" otherwise the value is equal to "false"`, since 13 December 2026) | See [Core Logical English only](#core-logical-english-only) |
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
rule reporting_trade_identifier with provenance MiniRegulator Mini Reporting Rules at "section 4",
        confer "The report shall identify the trade by its identifier.":
the trade identifier of a trade is a value if
    the trade id of the trade is the value.
```

The document is the body and the corpus's display name. The place in it,
after `at`, is the segments of the reference (`dataElement` is written
"data element"), so all the rules of one regulation cite one document. The
editor shows the citation beside the rule and in every explanation that uses
it, so that a field's value can be followed back to the passage of the
regulation.

Each twin also says where the regulations its rules cite are published:
`"CFTC 17 CFR Parts 45 Version 3.0" is published at "https://www.cftc.gov/media/6576/download".`
The addresses of about a dozen regulations (the CPMI-IOSCO critical data
elements, the CFTC's technical specification, the EU and UK reporting
standards, and the Australian, Canadian, Hong Kong, Japanese, Singaporean and
US rules) were checked by hand on 12 December 2026; DTCC's message
specifications have no public address and are cited without one.

An industry reading of DRR (`[docReference ISDA ...]`, a working group's
note) is the rule's `according to`, with the note as its `because`:
`…, according to "ISDA EMIR/CFTC Digital Regulatory Reporting Peer Review, 2022-05-20", because "…"`.
When a rule has several readings, the first is in the citation and the others
are comments above the rule.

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

The twins follow Rune's runtime (Rune 9.95.0, `rune-runtime`) on empty
values. `a = b` is false when one side is empty and the other is not
(`ExpressionEqualityUtilNullSafe.areEqual`), and `a <> b` is true when either
side is empty (`notEqual`). An `if` whose test is empty takes its `then`
branch: `ExpressionOperatorsNullSafe.doIf` and `resultDoIf` take the test
as `test.getMulti().stream().allMatch(Boolean::booleanValue)`, which is true
for an empty list. A function is still called when an input of cardinality `(0..1)` is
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
- **Reference data.** The twins hold 22 of the 2,883 ISO 10383 market
  identifier code (MIC) records, those of the venues the test packs name;
  another venue has no record.
- **The clock.** The library uses DRR's testing clock (the reporting
  timestamp of the test packs, 29 April 2024), as DRR's test harness does.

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

### What the export writes

**File ▸ Export to Another System… ▸ Rune** writes back a twin of one of
DRR's 28 reports after its rules have been changed in Logical English. When
the twin is written, the translator stores a *fingerprint* of each rule (a
digest of its clauses) beside it; the exporter compares the program with
these fingerprints to find the rules that changed. It writes, in a namespace
of its own (`drr.lpsplus.<twin>`):

- each changed reporting rule of the report's namespace, under its name
  followed by `LE`, with a comment that gives the lines of the Logical
  English rules it came from;
- the report type as a subtype, `<Type>LE extends <Type>`, that overrides
  each attribute holding a field whose rule changed, with every
  `[ruleReference]` under that attribute;
- the `report` again, with that type.

Every rule that was not changed stays DRR's own. The exporter refuses, with
the reason and the line, and writes nothing:

- a change to a rule of a lower file (DRR's other namespaces, or the CDM);
- a change to a field's own rule (change the reporting rule it reads
  instead);
- a condition that the way back does not read yet, mostly a condition that
  uses a value that no earlier condition gives.

Of the 1,280 reporting rules in the main files of the 28 twins, 143 are in
the third case. After a refusal, the button **Write anyway, with residues**
writes the changes that can be written, and the rules it leaves out stay
DRR's own (see [When an export is refused](index.md#when-an-export-is-refused)).
A number of more than fifteen significant digits is written back rounded
(see [Differences in meaning](#differences-in-meaning)). A model of one's
own, such as the miniature, is not exported yet.

### Running the export on DRR's engine

When the server has Java and DRR's compiled model, the exporter runs the
file it wrote through Rune's validator and generator and DRR's Java, on
every instruction of the report's test pack. The notes say how many reports
are identical to DRR's expected ones, and which fields differ. The first
export of a session takes a few minutes while the engine starts, and each
later one about a minute. On a server without them, the notes give the
command that runs the file, and a link to the Community edition of Rosetta
(REGnosys, [ui.rosetta-technology.io](https://ui.rosetta-technology.io)),
where the file can be pasted into a model.

<a id="how-well-it-works"></a>

## How the translation was checked

The oracle is DRR's own Java, run as DRR's test harness runs it (references
resolved, DRR's testing clock); on the CFTC Part 45 test pack it reproduces
the expected reports exactly (195 of 195 instructions). The twins are
compared with the expected reports of the test packs. The unit is the
*expected value*: each field value of an expected report (a list's repeated
values counted once), plus one expectation per instruction that the
eligibility rule holds. The run of 18 October 2026:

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

Of the other 954 expected values the twins give none (*missing*), and they
give 605 values that the expected reports do not have (*extra*); the causes
are the residue blocks, the differences in meaning above, and a few
expression shapes read differently. The ESMA count includes three trades of
the test pack with one fact changed, whose expected reports DRR's Java
computed. The way back was measured on 8 October 2026, on the 2,249
instructions of the test packs before DRR's `pre-enrich` samples were added:
1,137 of the 1,280 reporting rules of the twins' main files were written
back, and DRR's engine then gave reports identical to DRR's for 2,197 of
the 2,249 instructions, and for every instruction in 24 of the 28 reports.
The other 52 are 24 reports in each CSA report (a notional quantity whose
limit, 99999999999999999999.99999, is written back as 1.0e+20) and 2 in each
of the HKMA and MAS trade reports (the field `cleared` of two withdrawal
events, where the twins themselves differ from DRR). Also checked: the
parser prints all 10,479 expressions of DRR and the CDM back to their own
tokens (7 October 2026); the twin of the CDM's `cdm.product.qualification`
agrees with the CDM's Java on all 22,000 questions (its 100 functions on
each of 220 products, 8 October 2026); and the miniature passes its 8
expected answers (8 December 2026). The per-report details are in the
translator's [README](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/rune/README.md#how-it-is-checked).

## The published twins

`examples/migration/rune/miniature/` holds the miniature of this guide: the
model and its test pack in `sources/`, the twin in three files, the scenario
file `trades.le`, the libraries that every Rune twin includes (`rune.le` and
`rune.pl`, with `lists` and `objects`, the shared libraries of the language
reference), the ledger, and the files the exporter needs. Its README gives the
disclaimer and the command that writes the twin again. It is under
Apache-2.0, as is this repository.

The twins of DRR's 28 reports, and the twin of the CDM's product
qualification (whose scenarios come from DRR's test pack), are kept
privately by Logical Contracts. A local installation writes them to the
folder named by `LE_PRIVATE_TWINS_DIR`, or to `build/private/`. How to build
and measure them, and the record of the work, are in the translator's
[README](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/rune/README.md).

## See also

- Rune: [finos/rune-dsl](https://github.com/finos/rune-dsl), with its
  documentation in `website/docs/`; the CDM:
  [finos/common-domain-model](https://github.com/finos/common-domain-model)
- [Other systems: importing and exporting](index.md), and [the gallery](gallery.md)
- [The editor](../guide/editor.md), and [the Logical English reference](../reference/language.md)
  (templates, `memorable`, provenance, and section 14 on included files)

*Logical English is not a product of FINOS, ISDA or REGnosys, and they do
not endorse it.*
