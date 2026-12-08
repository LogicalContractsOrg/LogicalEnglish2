# OpenFisca, PolicyEngine and Logical English

*Kind: migration guide · Audience: developers of OpenFisca and PolicyEngine country packages · Status: current (checked 2026-12-08)*

This guide is for developers who write tax and benefit rules as OpenFisca
variables: `Variable` classes with an entity and a `definition_period`,
formulas by date, parameters in YAML with dated values, and YAML tests run
by `openfisca test`. The same holds for PolicyEngine's packages, whose
engine, PolicyEngine Core, is a fork of OpenFisca-Core. The translator
reads a package, or part of one, without installing it, and writes a
Logical English (LE) program, its *twin* (see [the ideas you will
meet](index.md#the-ideas-you-will-meet)): each variable becomes a rule that
cites its `label` and `reference`, each parameter becomes rules dated by the
calculation date, and each YAML test becomes a *scenario*, the facts of one
case with the values the test expects. An exporter writes an LE program back
as one Python module that OpenFisca-Core runs. The parts of a formula that
the translator cannot read are listed under [What is not
translated](#what-is-not-translated). OpenFisca-France has a guide of its
own, in French: [OpenFisca-France et Français Logique](openfisca-france.md).

## Contents

- [At a glance](#at-a-glance)
- [A small example](#a-small-example)
- [Try it](#try-it)
- [How OpenFisca maps to Logical English](#how-openfisca-maps-to-logical-english)
- [Differences in meaning](#differences-in-meaning)
- [What is not translated](#what-is-not-translated)
- [Back to OpenFisca](#back-to-openfisca)
- [How the translation was checked](#how-the-translation-was-checked)
- [The published twins](#the-published-twins)
- [See also](#see-also)

## At a glance

| | |
|---|---|
| Reads | a `.py` file of `Variable` classes, or a zip of a country package or part of it: variable files, `entities.py`, the `parameters/` folder and YAML test files. Reforms are left out |
| Writes | an LE program with the package's tests as scenarios, its ledger, and the files read in `sources/`. A package whose entities are those of OpenFisca-France gives a program in Français Logique |
| Back to OpenFisca | **File ▸ Export to Another System… ▸ OpenFisca**: one Python module for OpenFisca-Core, with the scenarios as YAML tests |
| Needs | Python 3 with PyYAML on the server. Neither OpenFisca nor the package is installed to open a file, and no Python of the upload is run |
| Checked against | the package's own engine on its own tests: OpenFisca-Core and PolicyEngine Core, October 2026 |
| Result | 719 of 774 expected answers agree in six programs from the country template, PolicyEngine US and PolicyEngine UK; 2,639 of 2,655 in six programs of OpenFisca-France; the small example, 2 of 2. See [How the translation was checked](#how-the-translation-was-checked) |
| Twins | the small example only, in `examples/migration/openfisca/` |
| Licence of the twins | the small example: Apache-2.0. The twins of real packages are not published (see [The published twins](#the-published-twins)) |

## A small example

The example is a package of our own, written for this guide in the format of
a country package: it is not taken from OpenFisca. It has two variables of
the country template's `Person`: a monthly salary, which is an input, and a
flat tax on it.

<!-- from: examples/migration/openfisca/miniature/sources/flat_tax.py -->
```python
# Written by Logical Contracts as an illustration, in the file format of OpenFisca
# (a country package's variables). It is not taken from OpenFisca's packages,
# documentation or users. Apache-2.0, like the repository it is published in.
from openfisca_core.model_api import *
from openfisca_country_template.entities import Person


class salary(Variable):
    value_type = float
    entity = Person
    definition_period = MONTH
    label = "Salary"


class flat_tax(Variable):
    value_type = float
    entity = Person
    definition_period = MONTH
    label = "Flat tax on the salary"

    def formula(person, period, parameters):
        return person("salary", period) * parameters(period).taxes.flat_tax_rate
```

The rate is a parameter whose value changes on 1 January 2026:

<!-- from: examples/migration/openfisca/miniature/sources/parameters/taxes/flat_tax_rate.yaml -->
```yaml
# Written by Logical Contracts as an illustration, in the file format of OpenFisca. Apache-2.0.
description: Rate of the flat tax on salaries
values:
  2025-01-01:
    value: 0.2
  2026-01-01:
    value: 0.25
```

Two YAML tests tax the same salary before and after that date:

<!-- from: examples/migration/openfisca/miniature/sources/tests/flat_tax.yaml -->
```yaml
# Written by Logical Contracts as an illustration, in the file format of OpenFisca. Apache-2.0.
- name: The flat tax in 2025, at 20 percent
  period: 2025-06
  input:
    salary: 2000
  output:
    flat_tax: 400

- name: The flat tax in 2026, at 25 percent
  period: 2026-06
  input:
    salary: 2000
  output:
    flat_tax: 500
```

With OpenFisca-Core 46.1.1 and openfisca-country-template 8.2.3, both tests
pass (`check_with_openfisca.py` in the example's folder runs them). Opened in
Logical English, the folder becomes the following twin, here without its
first eleven lines (a header comment and a disclaimer):

<!-- from: examples/migration/openfisca/miniature/flat_tax.le lines 12-76 -->
```le
the target language is: prolog.

the templates are:
    the calculation date is *a date*; scenario element.
    the salary of *a person* is *an amount*; memorable.
    the taxes flat tax rate is *a number*.
    the flat tax of *a person* is *an amount*; memorable.
    the salary given of *a person* is *an amount*; scenario element.

the knowledge base of_flat_tax includes:


% flat_tax (an upload) — of:flat_tax
the text of "Salary — the package's default, where the case states no value" is at "sources/of/flat_tax.yaml".

the text of "Rate of the flat tax on salaries" is at "sources/of/flat_tax.yaml".

the text of "Flat tax on the salary" is at "sources/of/flat_tax.yaml".

rule salary with provenance "Salary — the package's default, where the case states no value":
the salary of a person is an amount N if
    the salary given of the person is N
    otherwise the person is a person
    and N = 0.

rule taxes_flat_tax_rate with provenance "Rate of the flat tax on salaries":
the taxes flat tax rate is 0.2 if
    the calculation date is a date D
    and 2025-01-01 <= D
    and D <= 2025-12-31.

rule taxes_flat_tax_rate with provenance "Rate of the flat tax on salaries":
the taxes flat tax rate is 0.25 if
    the calculation date is a date D
    and 2026-01-01 <= D.

rule flat_tax with provenance "Flat tax on the salary":
the flat tax of a person is an amount N if
    the salary of the person is an amount M
    and the taxes flat tax rate is a number K
    and N = M * K.

% The twin keeps the parameters' values from 2025-01-01 to 2026-12-31 only: a case dated outside them is refused, not answered.
it must not be true that
    the calculation date is a date D
    and D < 2025-01-01.

it must not be true that
    the calculation date is a date D
    and 2026-12-31 < D.

scenario The_flat_tax_in_2025_at_20_percent is, as stated in "sources/of/flat_tax.test.yaml" at case 1:
    person_1 is a person.
    the calculation date is 2025-06-01.
    the salary given of person_1 is 2000.
    q_flat_tax expects answers ["the flat tax of person_1 is 400"].

scenario The_flat_tax_in_2026_at_25_percent is, as stated in "sources/of/flat_tax.test.yaml" at case 2:
    person_1 is a person.
    the calculation date is 2026-06-01.
    the salary given of person_1 is 2000.
    q_flat_tax expects answers ["the flat tax of person_1 is 500"].

query q_flat_tax is:
    the flat tax of which person is which amount.
```

What the translator made of each part:

1. `the templates are:` declares one sentence pattern, or *template*, per
   variable and parameter, with the type of each place between asterisks
   (see the [glossary](../reference/glossary.md)). The entity is the first
   place: `the flat tax of *a person* is *an amount*`. `; scenario element`
   marks a value that only a scenario states, and `; memorable` asks
   Logical English to keep each answer once it is worked out.
2. `salary` is an input, so the test gives it. The twin reads the value the
   test gives (`the salary given of …`) and otherwise the variable's
   `default_value`, 0, as OpenFisca does.
3. The parameter became one rule per dated value. Each tests `the
   calculation date`, which every scenario states: the first day of the
   test's `period`, the instant at which `parameters(period)` reads.
4. The formula became one rule. `person("salary", period)` is the condition
   `the salary of the person is an amount M`, and the product is ordinary
   arithmetic. Each rule cites the variable's `label`; the text of the
   citation is in `sources/of/flat_tax.yaml`, the translator's reading of
   the package.
5. The two `it must not be true that` sentences are *integrity constraints*:
   the twin keeps the parameter values of the years its tests ask about, and
   refuses a case dated outside them rather than answer from values it does
   not have.
6. Each YAML test became a scenario named after the test's `name`. The
   output became the answer that the query `q_flat_tax` must give, and
   `person_1` stands for the test's one person.

The query `q_flat_tax` on the scenario `The_flat_tax_in_2026_at_25_percent`
answers *the flat tax of person_1 is 500*. Its explanation, which the
editor shows as a tree, reads as follows when written out:

```
the flat tax of person 1 is 500.0   (rule flat_tax, "Flat tax on the salary")
    the salary of person 1 is 2000   (rule salary, "Salary — the package's default, where the case states no value")
        the salary given of person 1 is 2000, as stated in "sources/of/flat_tax.test.yaml" at case 2
    the taxes flat tax rate is 0.25   (rule taxes_flat_tax_rate, "Rate of the flat tax on salaries")
        the calculation date is 2026-06-01, as stated in "sources/of/flat_tax.test.yaml" at case 2
        2026-01-01 is before or equal to 2026-06-01
    500.0 = 2000*0.25
```

An explanation writes a name with spaces where the program has underscores
(`person 1`), and the product as LE computed it, in floating point.

## Try it

To open the example, go to
[`https://le2.logicalcontracts.com/editor/index.html?example=migration/openfisca/miniature/flat_tax`](https://le2.logicalcontracts.com/editor/index.html?example=migration/openfisca/miniature/flat_tax),
or select **File ▸ Open example from server…** and choose
`migration/openfisca/miniature/flat_tax`, and then start at step 4. A
published twin opens without a translator. To translate files of your own,
you need the translator: on the hosted service the translators are available
to every signed-in visitor (see [the sign-in](index.md#the-ideas-you-will-meet)).

1. Put your variable files, the `parameters/` folder and the YAML tests in
   one zip file. A single `.py` file also works, without parameters or
   tests. To translate OpenFisca-France files, include its `entities.py`.
2. Select **File ▸ Open…** (or **File ▸ Import from Another System…**) and
   choose the file.
3. Read the note that opens with the twin. For the example it begins
   "flat_tax: 2 variables (1 translated, 0 residue, 1 inputs), 1
   parameters, 2 test cases" and ends with the test cases that pass, fail or
   give errors.
4. In the **Scenario** and **Query** lists above the program, choose a
   scenario and a query, and click **Query** (see [Running
   queries](../guide/editor.md#running-queries)).
5. Click an answer to open its explanation.
6. Select **File ▸ Show the Original…** to see the Python and YAML files
   next to the twin, or **File ▸ Show the Ledger…** to see what became of
   each variable and parameter.

The translator starts from the variables that no other variable of the
upload reads, and follows the variables their formulas read. A variable that
the upload reads but does not define becomes an input that each scenario
states. On your own installation, the example's scenarios run from the root
of the LE2 repository with:

```sh
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/openfisca/miniature/flat_tax.le', R), print_test_result(R), halt."
```

The command that translates the example again is in its
[README](../../../examples/migration/openfisca/miniature/README.md).

## How OpenFisca maps to Logical English

The table follows the parts of a country package. The last column gives
the limits and the special cases.

| OpenFisca | Logical English | Note |
|---|---|---|
| `Person` and a group entity (`Household`, `TaxUnit`, `Famille`…) | the first place of each template: `*a person*`, `*a tax unit*`; a scenario states `person_1 is a person` and `person_1 is a member of tax_unit_1` | |
| a role (`parents`, `enfants`, `ADULT`) | a fact of the scenario: `person_1 is adult in household` | a subrole (`demandeur`, `conjoint`) is the place in the test's list |
| `value_type` float or int | `*an amount*` or `*a number*` | |
| `value_type = bool` | a sentence: `*a spm unit* is snap eligible` | |
| `value_type = Enum` | a code, written as text | |
| `default_value` | the value where no rule and no test gives one | a Boolean input whose default is `True` is turned around: see [Differences in meaning](#differences-in-meaning) |
| `label`, `reference` | the rule's citation: `rule flat_tax with provenance "…"` | |
| `formula`, `formula_2016_12_01`, `end` | one rule per dated formula, each for its dates; after `end`, the default | |
| `adds`, `subtracts`, `add(unit, period, [...])` | a sum | |
| `defined_for = "v"` | the formula's rule, with `v` as a condition; 0 otherwise | |
| `person("x", period)`, `unit("x", period)` | a condition on the variable of the same entity | |
| `unit.sum(unit.members("x", period))`, `.any`, `.all`, `.max`, `.min`, `nb_persons()` | an aggregate over `*a person* is a member of *a unit*` | with `role=`, over the members that hold the role |
| arithmetic on the members' values (`any(ages < 8)`) | a helper rule per person (`member part of …`, `counts for …`), then summed or counted | |
| `where`, `select`, `max_`, `min_`, `clip`, `round_`, `np.floor`, `np.ceil`, `&`, `\|`, `~`, `np.isin` | `otherwise`, the maximum and the minimum, rounding, `and`, `or`, `it is not the case that`, a list of values | |
| `parameters(period).a.b` with dated `values` | one rule per value, tested on `the calculation date` | |
| a parameter indexed by a key (`[state]`, `[size]`) | one fact per row, with its dates | |
| a scale (`brackets` and `calc`) | the brackets written out: each rate times the part of the base in its bracket | |
| `period.last_year`, `period.n_2`, `period.last_month`, `period.last_3_months` | a template with a place for the period, and facts relating the periods: `2022-09 is 2 years before 2024-09` | only for a variable read at another period |
| a YAML test: `period`, `input`, `output` | a scenario: the calculation date, the facts, the expected answers | a test with `reforms`, `parameters` or `extensions` is not read |

### Periods

A variable that every formula reads at the formula's own period has no place
for a period: the scenario is about one period, the test's, and states it as
`the calculation date`. A variable that some formula reads at another period
gets a place for it, and the scenario states the relations between the
periods it names, for example that `2023-09` is two years before
`2025-09`. The French guide has an example, with a monthly allowance that
reads the yearly income of year N-2.

A test that asks a monthly variable for a year is kept, with a note, and its
expected answers are pending: OpenFisca sums the twelve months, and the twin
has one period per scenario. (The twins of installed packages, below, were
built with the engine at hand, which checks that the twelve months are equal
and then writes the case as one month at a twelfth of the yearly figures.)

## Differences in meaning

- In LE a sentence that a scenario does not
  state is false. An input whose `default_value` is `True` (take-up,
  filing) is therefore written as the opposite sentence, for example *a spm
  unit declines snap if eligible* for `takes_up_snap_if_eligible`, so that a
  scenario that says nothing means what the package's default means. The
  twin of an OpenFisca-France upload uses the negative words of French in
  the same way.
- OpenFisca applies a parameter's last value to
  every later date. The twin keeps the values of the years that its tests ask
  about, and refuses a case dated outside them with an integrity constraint.
- OpenFisca computes in NumPy, in 32-bit floating point unless
  the package asks for more; LE computes in 64-bit floating point. NumPy's
  `round_` rounds a half to the even neighbour, and LE rounds it away from
  zero, so the two differ on an amount that ends in exactly half a cent.
- A scenario compares an expected answer exactly, to
  about twelve significant digits. When you open a package, a test's
  `absolute_error_margin` or `relative_error_margin` is not applied, so an
  expected value that OpenFisca accepts within its margin can fail in the
  twin.
- PolicyEngine Core carries an input forward to later periods and
  OpenFisca-Core does not. The twins of the installed PolicyEngine packages
  follow PolicyEngine's rule; an upload, whose engine the translator does
  not know, follows OpenFisca's: a value given for another period than the
  test's own is not carried forward.

## What is not translated

A formula that uses one of the following is not translated:

- a loop or a comprehension over a list that the formula computes;
- a helper function that the upload does not define, or that calls helpers
  more than a few levels deep;
- parameters read at a date that the formula computes, and an instant used as
  a value;
- a value read for a period that the twin cannot name, or read through a
  group at another period in some shapes;
- a random draw of the simulation, and a table of texts kept as a parameter.

In its place the twin has a residue block, marked `% RESIDUE <id> BEGIN` …
`% RESIDUE <id> END`, which holds the Python, the reason, and the sentence
that a translation must conclude. Each expected answer that needs the block
is pending: the scenario keeps it as a comment that names the block, and the
ledger counts it apart. Translate the block by hand, or with the Contract
Assistant, and the pending answers are checked again. The translator
translates loops over a list written in the formula or kept as a parameter,
dictionaries written in the formula, the package's helper functions and the
functions a formula defines inside itself: each is written out where it is
used.

## Back to OpenFisca

**File ▸ Export to Another System… ▸ OpenFisca** writes the program in the
front tab of the editor as one Python module for OpenFisca-Core: the
entities (a person, and each group, with a `member` role), a `Variable` per
template, the parameters as a `ParameterNode`, a function `system()` that
builds the tax and benefit system, and the scenarios as YAML tests in a
string, `TESTS`. The export of the twin above, from the parameters to the
last variable (the module also has an import block and four small helper
functions):

```python
PARAMETERS = ParameterNode('', data={
    # Logical English lines 38, 44
    'taxes_flat_tax_rate': {'values': {'2025-01-01': 0.2, '2026-01-01': 0.25, }},
})


# Logical English line 32
class salary(Variable):
    value_type = float
    entity = Person
    definition_period = MONTH
    label = 'salary'
    reference = "Salary — the package's default, where the case states no value"

    def formula(person, period, parameters):
        P = parameters(period)
        return 0

# Logical English line 49
class flat_tax(Variable):
    value_type = float
    entity = Person
    definition_period = MONTH
    label = 'flat_tax'
    reference = "Flat tax on the salary"

    def formula(person, period, parameters):
        P = parameters(period)
        return (person('salary', period) * P.taxes_flat_tax_rate)
```

Each class cites the line of the LE rule it comes from. The variable names
and labels are the twin's, so a round trip does not give back the original
labels. OpenFisca-Core 46.1.1 runs both tests of this module and they pass
(8 December 2026). The formulas are written in OpenFisca's vector style
(`where`, `select`, `max_`, `min_`, `np.floor`, `unit.sum(unit.members(…))`).

The export writes nothing, and lists the problems with their places, when a
rule reads a value of another entity outside an aggregate over its members
(OpenFisca reads one only through members or roles), when a value is
concluded only under conditions, with no `otherwise`, when a template has
more than two places, and in the other cases that the RuleSpec exporter
refuses ([Axiom RuleSpec and Logical English](rulespec.md)). A twin that
reads a variable at another period is therefore refused.

## How the translation was checked

The twins of real packages were built from the installed packages, on 5 to
13 October 2026. The translator then reads each parameter with the engine's
own values (PolicyEngine's uprating included), and runs each test on the
package's engine: OpenFisca-Core 45.0.5 for the country template 8.1.0,
PolicyEngine Core 3.32.17 for `policyengine-us` and `policyengine-uk`,
and OpenFisca-Core 44.7.1 for OpenFisca-France 176.1.2, set to double
precision. Where the engine computes a variable that the twin does not
translate, its value is stated in the scenario. The expected answers are the
tests' own. The engine is called by the translator's own program
(`of_oracle.py`), not by OpenFisca's test runner: it builds each case with
`SimulationBuilder`, one case per period, and a test that it does not
reproduce is left out. Such a test is not a failure of the package: most of
SNAP's, for example, give a parameter among their inputs, which
PolicyEngine's test runner applies as a reform and this program does not.

The unit is the *expected answer*: one output of one test case. The figures
are those of each twin's ledger (13 October 2026):

| Twin | Package | Expected answers agreeing | Pending |
|---|---|---|---|
| country template | openfisca-country-template | 32 of 32 | 0 |
| Child Benefit | policyengine-uk | 4 of 4 | 0 |
| Universal Credit | policyengine-uk | 219 of 222 | 48 |
| SNAP | policyengine-us | 362 of 409 | 56 |
| Child Tax Credit (CTC) | policyengine-us | 56 of 57 | 0 |
| Earned Income Tax Credit (EITC) | policyengine-us | 46 of 50 | 0 |
| six programs of OpenFisca-France | openfisca-france | 2,639 of 2,655 | 58 |

The 55 English-language answers that differ are listed in each twin's
ledger. The pending answers depend on residue blocks, and are counted neither
as agreements nor as differences. The OpenFisca-France figures, which
include a cross-check whose expected answers are the engine's rather than
tests', are detailed in [the French
guide](openfisca-france.md#ce-que-les-jumeaux-vérifient). Some test cases
are not scenarios at all: a test that gives a value the program computes,
and a test whose expected value is within a margin that is not a whole number
of cents, are left out with their reasons.

The way back was checked by exporting the twins and running their scenarios
on OpenFisca-Core 45.0.5 (`runs/roundtrip.txt` in the translator's folder, 8
October 2026): all 191 test cases of five twins passed (the country template
26, the EITC 28, the CTC 32, Child Benefit 2, Universal Credit 103). SNAP was
refused, because one of its rules about a SNAP unit reads a value of a
person outside an aggregate.

The small example was checked on 8 December 2026: the package's two tests
pass on OpenFisca-Core 46.1.1 with openfisca-country-template 8.2.3, the
twin gives both expected answers, and its export passes both tests on the
same engine.

The translator's README describes the scripts, the environments and the
record of the work: [`migration/openfisca/README.md`](../../../migration/openfisca/README.md).

## The published twins

`examples/migration/openfisca/` holds two small examples of our own, under
Apache-2.0: `miniature/`, the flat tax above, and `miniature_fr/`, the
French allowance of [the French guide](openfisca-france.md). Each has its
sources, its ledger and a script that runs its tests on OpenFisca.

The country packages of OpenFisca and PolicyEngine are under the GNU Affero
General Public License (AGPL-3.0), and a twin is a translation of its
package, so the AGPL-3.0 applies to the twin. This repository is under the
Apache License 2.0 and cannot carry it, so no twin of these packages is
published here: on your own installation the translator writes them to a
private folder, the one that the setting `LE_PRIVATE_TWINS_DIR` names, or
`build/private/`. If you pass a twin on, pass it on under the AGPL-3.0, with
the package's notices. On the hosted service, the twins measured above are
among the private examples that only holders of the Contract Assistant
licence see ([Signing in, and what a licence adds](../guide/accounts.md)).

## See also

- OpenFisca: [openfisca.org](https://openfisca.org) and its documentation,
  [openfisca.org/doc](https://openfisca.org/doc/); PolicyEngine:
  [policyengine.org](https://policyengine.org)
- [OpenFisca-France et Français Logique](openfisca-france.md), the French
  guide
- [Axiom RuleSpec and Logical English](rulespec.md): the twin builder that
  this translator shares, and the same United States benefits written by the
  Axiom Foundation
- [Other systems: importing and exporting](index.md), and [the
  gallery](gallery.md)
- A video of the translator: [watch](https://www.youtube.com/watch?v=WgYGTqR1GJE)

OpenFisca and PolicyEngine are the names of their projects, which did not
take part in this work.
