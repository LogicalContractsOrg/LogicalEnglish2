# Prime de rentrée: a miniature in the style of OpenFisca-France

This program was written by Logical Contracts as an illustration, in the file format of
OpenFisca and in the style of OpenFisca-France. It is not taken from OpenFisca-France or any
other OpenFisca package, documentation or user, and the *prime de rentrée* it computes is
imaginary: no law defines it. OpenFisca and OpenFisca-France are the names of their projects,
which did not take part in this work and do not endorse it. The format is shown so that
developers of OpenFisca-France can see how the translator reads it, in the French guide
`docs/user/integrations/openfisca-france.md`. The files are published under the repository's
licence (Apache-2.0).

OpenFisca-France is under the GNU Affero General Public License, which this repository cannot
carry, so the twins of its programs are kept private. This small package stands in for them.

## The files

| File | What it is |
|---|---|
| `sources/prime_rentree.py` | three variables: an individual's age (monthly, an integer) and yearly earned income, and the tax household's (`foyer_fiscal`) prime, which reads the declarants' income of year N-2 and pays an amount for each dependant (`personne_a_charge`) under 18 |
| `sources/entities.py` | the four entities of OpenFisca-France and their roles, reduced to what the example needs; the translator recognises OpenFisca-France by its `foyer_fiscal` entity, and the check below builds the tax and benefit system from this file |
| `sources/parameters/` | the amount per child (400 € from 1 August 2024, 410 € from 1 August 2025) and the income ceiling (30,000 €) |
| `sources/tests/prime_rentree.yaml` | three OpenFisca tests: a single parent in 2024, a couple under the ceiling in 2025 (one child is 19), the same couple over the ceiling |
| `prime_rentree.le` | the twin, in Français Logique, with the three tests as scenarios |
| `prime_rentree.ledger.md`, `.ledger.json` | the ledger |
| `sources/of/prime_rentree.yaml`, `prime_rentree.test.yaml` | the package and its tests as the reader wrote them on the way to the twin; the twin cites them |
| `check_with_openfisca.py` | runs the tests on OpenFisca's own engine (below) |

The example uses the tax household rather than the family because its words read as French in
the twin: the twin's writer gives a feminine group name a masculine article (*un famille*), and
counting members writes *la nombre*; both are in LE2's shared writer, not in this translator.

## The result

The translator encoded the 13 ledger elements, with nothing approximated and nothing left as
residue. The twin gives the 3 expected values of the 3 tests (`runTestsFor`, 8 December 2026).
The third test is the one that checks the period: if the twin read the income of 2025 rather
than that of 2023, the household would be under the ceiling and be paid 410 €.

OpenFisca's engine checked the tests on 8 December 2026: 3 of 3 with OpenFisca-Core 46.1.1, and
3 of 3 with OpenFisca-Core 44.7.1, the version OpenFisca-France 176.1.2 runs on. The package
brings its own entities, so openfisca-france need not be installed:

```sh
pip install openfisca-core
cd examples/migration/openfisca/miniature_fr
python3 check_with_openfisca.py sources
```

The package is not installable, so the script builds the tax and benefit system from
`sources/entities.py`, adds the variables and parameters, and calls OpenFisca's `run_tests`
(the function behind `openfisca test`).

The export back to OpenFisca (File > Export to Another System > OpenFisca) refuses this twin:
it reads a value at another period, which needs a template of three places.

## How to write the twin again

From the root of the LE2 repository, with python3 and PyYAML:

```sh
T=$(mktemp -d)/prime_rentree && mkdir -p "$T" && cp -r examples/migration/openfisca/miniature_fr/sources/prime_rentree.py examples/migration/openfisca/miniature_fr/sources/entities.py examples/migration/openfisca/miniature_fr/sources/parameters examples/migration/openfisca/miniature_fr/sources/tests "$T" && ./myswipl.sh -q -g "use_module('migration/le2_paths'), use_module('migration/openfisca/of_import'), import_openfisca('$T', 'examples/migration/openfisca/miniature_fr', R), print(R), nl, halt." && rm -rf examples/migration/openfisca/miniature_fr/.of
```

The files are copied to a folder named `prime_rentree` because the twin takes its name from
the folder. The translator leaves its working files in `.of/`, which the last step deletes.
