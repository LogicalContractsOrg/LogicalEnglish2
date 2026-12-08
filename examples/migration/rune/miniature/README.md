# Mini trade report: a miniature in the format of Rune

This program was written by Logical Contracts as an illustration, in the file format of
Rune (the Rune DSL, a project of FINOS). It is not taken from the products, documentation or
customers of FINOS, REGnosys or ISDA: not from ISDA's Digital Regulatory Reporting (DRR),
not from the Common Domain Model (CDM), not from Rune's own examples. Rune, FINOS, ISDA and
DRR are names and trademarks of their owners, and no endorsement is implied. The format is
shown so that users of Rune can see how the translator reads it. The files are published
under the repository's licence (Apache-2.0).

DRR's licence allows its use only without changes, so the twins of DRR's reports are kept
private. This small report of an imaginary regulator stands in for them in the
documentation.

## The files

| File | What it is |
|---|---|
| `sources/miniature-reporting.rosetta` | the model: a trade, a report with three fields, one function (is the trade large?), one eligibility rule (a trade that is not cleared is reported) and three reporting rules |
| `sources/config/pipeline-report-mini-trade.json`, `test-pack-report-mini-trade-trades.json` | the test pack, modelled on the format of DRR's test packs (Rune's `PipelineModel` and `TestPackModel`): which function makes the report, and two samples. DRR's samples also carry an `assertions` block (counts of paths and validation failures), which the translator does not read; it is left out here |
| `sources/input/trades/*.json`, `sources/output/mini-trade-report/trades/*.json` | the two trades, and the report expected for each |
| `miniregulator_minirules.le` | the twin: the report's rules and fields |
| `trades.le` | the scenarios: one for each sample of the test pack, with the values of its expected report |
| `miniregulator_minirules_drr.le`, `miniregulator_minirules_cdm.le` | the layers for the rules of DRR and of the CDM that a model uses; this model uses none, so both are empty |
| `rune.le`, `rune.pl` | the library that every Rune twin includes (Rune's operations on lists, written for the translator) |
| `miniregulator_minirules.ledger.md` | the ledger |
| `*.templates.pl`, `*.fingerprints.pl` | what the way back (from Logical English to Rune) needs |

## The result

The translator encoded the 5 definitions (1 function, 1 eligibility rule, 3 reporting
rules), with nothing approximated and nothing left as residue. The scenarios give the 8
expected values of the 2 samples, eligibility included (8 of 8, `runTestsFor` on
`trades.le`, 8 December 2026).

Rune's own engine was not run on this model: Rune runs a model as Java that its generator
writes, and the translator's harness for that is built for DRR's reports. The expected
reports were written by hand from the rules.

Running the scenarios needs nothing downloaded:

```sh
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/rune/miniature/trades.le', R), print_test_result(R), halt."
```

## How to write the twin again

From the root of the LE2 repository, after `migration/rune/fetch_sources.sh` (the translator
reads a model laid over DRR 7.14.0, which that script downloads):

```sh
./myswipl.sh -q -g "use_module('migration/le2_paths'), use_module('migration/rune/rune_import'), import_rune('examples/migration/rune/miniature/sources', 'examples/migration/rune/miniature', R), print(R), nl, halt." && rm -f examples/migration/rune/miniature/writer_issues_*.txt
```

It takes about 30 seconds. The last step deletes the writer's notes, which are empty.
