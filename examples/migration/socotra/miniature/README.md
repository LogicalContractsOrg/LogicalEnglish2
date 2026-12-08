# Bicycle: a miniature in the format of Socotra

This program was written by Logical Contracts as an illustration, in the file format of
Socotra. It is not taken from Socotra's products, documentation or customers. Socotra is a
trademark of Socotra, Inc., and no endorsement is implied. The format is shown so that users
of Socotra can see how the translator reads it. The files are published under the
repository's licence (Apache-2.0).

The products of Socotra's product library state no licence, so their twins are kept
private. This small product stands in for them in the documentation. It is a classic product
configuration (JSON and Liquid), the format that the translator reads.

## The files

| File | What it is |
|---|---|
| `sources/Bicycle/policy/policy.json` | the policy's field: the sales channel (Direct or Agent) |
| `sources/Bicycle/policy/exposures/Bicycle/exposure.json` | the bicycle's fields: its type, its price, and whether it is kept indoors at night |
| `sources/Bicycle/policy/exposures/Bicycle/perils/theft.json` | the one peril, theft, with its deductible and its limit |
| `sources/Bicycle/policy/exposures/Bicycle/perils/theft.premium.liquid` | the price: 5 percent of the bicycle's price, 20 more for an electric bicycle, 20 percent less when it is kept indoors; a commission of 10 percent when an agent sells the policy |
| `sources/Bicycle/policy/underwriting.guidelines.liquid` | two underwriting rules: a bicycle that cost more than 6000 is rejected, and so is a cargo bicycle that is not kept indoors |
| `bicycle.le` | the twin, with the quotes as scenarios and a quote desk view |
| `bicycle.ledger.md`, `.ledger.json` | the ledger: what became of each field, script and rule |
| `quotes.json` | the quotes that the reference run priced (below) |

## The result

The translator encoded 16 elements and approximated 1: the underwriting script reads the
policy's first exposure, and the twin reads any exposure of the policy, which is the same
when a policy has one bicycle. Nothing is left as residue. Socotra has no test files of its own,
so the translator makes quotes: a base quote and quotes that change one field at a time (7
quotes here). The reference run prices each quote with the product's own Liquid, run by
python-liquid with Socotra's filters imitated (`migration/socotra/oracle.py`). The twin gives
the 28 values of the 7 quotes (28 of 28, run with `runTestsFor` on 8 December 2026).

Socotra's own platform was not run. Because the quotes change one field at a time, no quote
has a cargo bicycle kept outdoors: the second underwriting rule is translated but not tested by
the generated quotes, and the translator has no option to add a quote of your choosing. That
quote was checked by hand on 8 December 2026: the reference run and the twin both reject it
with the cargo note and price it at 50.0.

## How to write the twin again

From the root of the LE2 repository, with python3 and python-liquid 2.x (`pip install
"python-liquid>=2,<3"`):

```sh
./myswipl.sh -q -g "use_module('migration/le2_paths'), use_module('migration/socotra/socotra_import'), import_socotra('examples/migration/socotra/miniature/sources', 'examples/migration/socotra/miniature', R), print(R), nl, halt."
```

The translator copies the product's files into `sources/` beside the twin. Run on `sources/`
itself, it leaves each file as it is (before 8 December 2026 it copied each file onto itself
and emptied it). The twin's first comment holds the date of the run. Without python-liquid the
twin is written without its quote scenarios.
