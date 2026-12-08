# Flat tax: a miniature in the format of OpenFisca

This program was written by Logical Contracts as an illustration, in the file format of
OpenFisca. It is not taken from OpenFisca's packages, documentation or users. OpenFisca is
the name of the OpenFisca project, and no endorsement is implied. The format is shown so that
users of OpenFisca can see how the translator reads it. The files are published under the
repository's licence (Apache-2.0).

The country packages of OpenFisca and PolicyEngine are under the GNU Affero General Public
License, which this repository cannot carry, so their twins are kept private. This small
model stands in for them in the documentation. It grew from
`testing/migration_smoke/samples/flat_tax.py`, which was also written for this repository.

## The files

| File | What it is |
|---|---|
| `sources/flat_tax.py` | two variables: a person's monthly salary, and the flat tax on it |
| `sources/parameters/taxes/flat_tax_rate.yaml` | the rate of the tax, a parameter with two dated values: 20 percent from 1 January 2025, 25 percent from 1 January 2026 |
| `sources/tests/flat_tax.yaml` | two OpenFisca tests: the same salary taxed in June 2025 and in June 2026 |
| `flat_tax.le` | the twin, with the two tests as scenarios |
| `flat_tax.ledger.md`, `.ledger.json` | the ledger |
| `sources/of/flat_tax.yaml`, `flat_tax.test.yaml` | the model and the tests as the reader wrote them on the way to the twin; the twin cites them |
| `check_with_openfisca.py` | runs the tests on OpenFisca's own engine (below) |

## The result

The translator encoded the 3 elements (2 variables, 1 parameter), with nothing approximated
and nothing left as residue. The twin gives the 2 expected values of the 2 tests (2 of 2,
run with `runTestsFor` on 8 December 2026). The twin answers only for dates when the rate is
known (2025 and 2026): for another date it refuses the case.

OpenFisca's own engine checked the tests on 8 December 2026: 2 of 2 with OpenFisca-Core 46.1.1
and openfisca-country-template 8.2.3. To run them:

```sh
pip install openfisca-core openfisca-country-template
cd examples/migration/openfisca/miniature
python3 check_with_openfisca.py sources
```

The model uses the country template's `Person`, so the check needs that package. The template
has a `salary` variable of its own, which the script replaces with the miniature's. The
miniature is not an installable package, so the script calls OpenFisca's `run_tests` (the
function behind `openfisca test`) on the template's tax and benefit system with the miniature's
variables and rate added.

## How to write the twin again

From the root of the LE2 repository, with python3 and PyYAML:

```sh
T=$(mktemp -d)/flat_tax && cp -r examples/migration/openfisca/miniature/sources "$T" && ./myswipl.sh -q -g "use_module('migration/le2_paths'), use_module('migration/openfisca/of_import'), import_openfisca('$T', 'examples/migration/openfisca/miniature', R), print(R), nl, halt." && rm -rf examples/migration/openfisca/miniature/.of
```

The folder is copied to one named `flat_tax` because the twin takes its name from the folder.
The translator leaves its working files in `.of/`, which the last step deletes.
