# The migration smoke test

One small file of each system that the translators read (`migration/`, the
Migration Gallery's twenty-one systems), opened on running servers as the
editors open it, then written in every format that the server offers for the
program, and each written file opened again. It checks the whole door at once:
the upload, the translator, the loaded program and its own tests, the export
menu, each exporter, its refusal and the "Write anyway" partial export, and the
way back.

It is not part of `testing/run_tests.sh`: it needs two servers running, and a
run takes a few minutes. Run it after a change to a translator, an exporter,
`le_import.pl`, `le_writer.pl` or the editors' import and export operations.

## Running it

1. Start LE2 with no sign-in (on a server with a sign-in, the translators are
   for signed-in visitors only, and a file nobody may translate comes back as
   a comment):

   ```sh
   NO_RESTRICTIONS=true swipl -g "use_module(classic_web_api), start_api_server(3050)" -g "thread_get_message(_)"
   ```

2. Start LPS2 beside it, with this LE2 and without the private repository
   (which brings the sign-in):

   ```sh
   cd ../lps2 && NO_RESTRICTIONS=true LPS_PLUS_DIR=none LPS_LE2_LIB=/path/to/LogicalEnglish2 ./lps ide
   ```

3. Run the test from the root of this repository:

   ```sh
   python3 testing/migration_smoke/smoke.py                # every row
   python3 testing/migration_smoke/smoke.py --only dmn,rune
   python3 testing/migration_smoke/smoke.py --json out.json  # every result, for a diff with a later run
   ```

   `--le2 URL` and `--lps2 URL` (or `LE2_URL`, `LPS2_URL`) name other servers.
   Restart a server after a change to its Prolog code: a running server does
   not reload the translators.

The exit status is 1 when anything failed.

## What it reports

For each row of `manifest.tsv`: the program the file became, whether it loads
(on LE2, its own tests are run too: the scenarios that the translator wrote
from the source's tests), the export formats offered, and for each format:

| Result | Meaning |
|---|---|
| `OK` | the exporter wrote the program; `back OK` means the file it wrote was opened again on LE2 and gave a program |
| `REFUSED` | the exporter refused, with the problems it names (the program says something the target cannot say). Then `partial` tells what "Write anyway, with residues" gave: `OK`, or `impossible` when a problem has no place to leave out |
| `SUSPECT` | a refusal whose reason reads like a Prolog exception, not a reason written for a reader: a failure |
| `FAIL` | an error with no reason: a failure |
| `SKIP` | the row's file is not on this machine |

A refusal is not a failure: what an exporter cannot express it must say
(`le_import.pl`, "Exporting to another system"). Read the refusals anyway,
from time to time: a refusal that names the wrong system, shows `_123`
variables, or refuses something the target can say is a bug (see "Fixed by
it" below).

## The samples

`manifest.tsv` lists them: id, system, server, file, importer. Most are the
sources of published twins (`examples/migration/*/sources/`,
`../lps2/examples/migration/*/sources/`). Where a published source does not
exist or may not be copied, the sample is our own:

- `samples/flat_tax.py`: a two-variable OpenFisca model (OpenFisca's packages
  are AGPL-3.0; their twins are private).
- `samples/adult.rosetta`: a one-function Rune model (DRR may be shared only
  without changes).
- `samples/kinship.epilog`: the kinship ruleset of the Epilog examples, its
  data and rules in one file (the importer takes one file).
- The Oracle Intelligent Advisor and Excel samples are the translators' own
  test files (`migration/oia/tests/`, `migration/spreadsheet/testdata/`).
- Socotra's sample is a product of the product library, which states no
  licence: it is read from the translator's download cache
  (`migration/socotra/fetch_sources.sh`), and skipped when the cache is not
  there.

A folder in the manifest is sent as a zip archive of its contents (OIPA's
transaction with its plan files, Socotra's product).

Three systems have two rows: Epilog (a ruleset into LE on LE2, a game into LE
for LPS on LPS2), L4 (rules on LE2, a contract on LPS2) and Drools (LPS2's own
reader, which opens a `.drl` as an LPS program, and LE2's translator, which
writes LE for LPS).

## Fixed by it

The first run (3 December 2026) found, and these were fixed, each with a test:

- An `.xlsx` (any binary file) opened by a visitor who may not use the
  translators crashed with a representation error, in place of the reason
  (`le_import.pl`, `binary_file/1`; `testing/test_le_import.pl`).
- LegalRuleML refused the `the text of … is at "…"` facts that the importers
  write for the sources a twin cites, in LE for LPS (Epilog games, L4
  contracts, Daml, Drools twins); and refused the facts of a function's
  template (`the functions are:`), as in every OIPA twin
  (`migration/legalruleml/test_lrml.pl`).
- LegalRuleML said `a rule for "can_not_fly(_9374)" uses a construct` for a
  conclusion in the opposite form of a template; it now says it in words.
- The Catala and OpenFisca exporters, which share RuleSpec's reading, named
  RuleSpec in their refusals, and showed a condition as a term with `_123`
  variables (`migration/catala/test_catala.pl`).
- RuleSpec, OpenFisca and Catala read facts about the things a program decides
  on (an L4 twin's `the age of alice is 25.`) as a lookup table keyed by the
  thing, and refused the program with "a value no condition gives"
  (`migration/rulespec/test_rulespec.pl`).
