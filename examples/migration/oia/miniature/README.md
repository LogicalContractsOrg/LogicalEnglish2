# Concession Bus Pass: a miniature in the format of Oracle Intelligent Advisor

This program was written by Logical Contracts as an illustration, in the file format of
Oracle Intelligent Advisor. It is not taken from Oracle's products, documentation or
customers. Oracle and Oracle Intelligent Advisor are trademarks of Oracle and/or its
affiliates, and no endorsement is implied. The format is shown so that users of Oracle
Intelligent Advisor can see how the translator reads it. The files are published under the
repository's licence (Apache-2.0).

The real projects that the translator was built on cannot be published, so their twins are
kept private. This small project stands in for them in the documentation.

## The files

| File | What it is |
|---|---|
| `sources/Rules/Concession Bus Pass Rules.docx` | the rule document, as a Word file with Policy Modeling's paragraph styles |
| `sources/Rules/Concession Bus Pass Rules.ruletxt` | the same rules as text, one paragraph a line with its style; the Word file is written from it by `migration/oia/sources/extra/make_docx.py` |
| `sources/projectDataModel.xml` | the type of each attribute (yes or no, a number, an amount) |
| `sources/Concession Bus Pass Tests.xlsx` | five test cases, in the layout of an Excel test file of Policy Modeling (sheet "Test Cases"); the sheet "About" holds the notice above |
| `concession_bus_pass.le` | the twin: the Logical English program that the translator wrote, with the five test cases as scenarios |
| `concession_bus_pass.ledger.md`, `.ledger.json` | the ledger: what became of each attribute and rule |
| `sources/concession_bus_pass_rules.txt` | the paragraphs of the rule document, which the rules of the twin quote |
| `concession_bus_pass.oia_map.json` | the mapping that the OIA adapter reads to answer decision service, Batch Assess and SOAP Assess calls for the deployment `ConcessionBusPass` (see `docs/user/integrations/oia.md`, "The OIA adapter") |

The rule document has two rules: who may have a concession bus pass (a person who lives in
the city and is 65 or older, or is registered disabled), and the annual fee, as a rule table
(0, 20 or 60).

## The result

The translator encoded all 8 elements of the project (5 attributes, 2 rules, 1 test file),
with nothing approximated and nothing left as residue. The twin reproduces the 10 expected
values of the 5 test cases (10 of 10, run with `runTestsFor` on 8 December 2026).

Oracle's own engine was not run: it is not available outside Oracle's products. The
expected values of the test cases were worked out by hand from the rules.

## How to write the twin again

From the root of the LE2 repository:

```sh
./myswipl.sh -q -g "use_module('migration/oia/oia_migrate'), use_module(library(http/json)), D = 'examples/migration/oia/miniature', atom_concat(D, '/sources', S), atom_concat(S, '/Concession Bus Pass Tests.xlsx', T), oia_migrate:read_model(S, docx, concession_bus_pass, M), oia_migrate:with_line_start(oia_ir:oia_migration(M, [T], [title(\"Concession Bus Pass\"), licence('written by Logical Contracts as an illustration in the file format of Oracle Intelligent Advisor, not taken from Oracle; Apache-2.0 (README.md)'), artifacts(['sources/Rules/Concession Bus Pass Rules.docx, sources/projectDataModel.xml, sources/Concession Bus Pass Tests.xlsx'])], G)), oia_ir:oia_adapter_map(M, [title(\"Concession Bus Pass\")], Map), atom_concat(D, '/concession_bus_pass.oia_map.json', MF), setup_call_cleanup(open(MF, write, MS, [encoding(utf8)]), json_write_dict(MS, Map, [width(100)]), close(MS)), oia_migrate:write_doc_texts(M, D), oia_migrate:with_line_start(le_migration:write_migration(G, D, concession_bus_pass, R)), R = report(_, _, C, fidelity(P, F, E, _)), format('~w; fidelity ~w pass, ~w fail, ~w error~n', [C, P, F, E]), halt."
```

The command also writes the adapter's mapping file; `oia_adapter_map/3` must run after `oia_migration/4`, whose state it reads. The Excel file needs python3 with openpyxl. The command gives the twin a title and a licence
line of its own. Opening the folder `sources` with File > Open in the editor gives the same
rules and scenarios, under the name "sources".
