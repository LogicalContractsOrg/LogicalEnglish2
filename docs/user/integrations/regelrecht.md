# RegelRecht and Logical English

*Kind: migration guide · Audience: authors of RegelRecht law files and developers of its engine · Status: current (checked 2026-12-17)*

This guide is for authors and developers who know RegelRecht
(`NederlandseDigitaleDienst/regelrecht`, EUPL-1.2): law files with the text of
each article beside its `machine_readable` block, `$id` and `valid_from`,
`source: regulation` between laws, and the Gherkin scenarios that the BDD
runner executes. The translator reads a law file and writes a Logical English
(LE) program, its *twin*: each output's action becomes a rule that cites the
action's `legal_basis`, each parameter an input that a scenario states, and
each Gherkin scenario a *scenario* of the twin, the facts of one case with the
outputs it expects. A law that reads another law includes that law's twin. An
exporter writes an LE program back as a RegelRecht law file with its
scenarios. The words *twin*, *ledger*, *residue block* and *pending answer*
are defined in [the ideas you will meet](index.md#the-ideas-you-will-meet);
what the translator leaves out is in [What is not translated](#what-is-not-translated).

## Contents

- [At a glance](#at-a-glance)
- [A small example](#a-small-example)
- [Try it](#try-it)
- [How RegelRecht maps to Logical English](#how-regelrecht-maps-to-logical-english)
- [Differences in meaning](#differences-in-meaning)
- [What is not translated](#what-is-not-translated)
- [Back to RegelRecht](#back-to-regelrecht)
- [How the translation was checked](#how-the-translation-was-checked)
- [The published twins](#the-published-twins)
- [See also](#see-also)

## At a glance

| | |
|---|---|
| Reads | a RegelRecht law file (YAML), alone or in a zip file with the laws it reads and its `scenarios/` folder; a law the upload does not contain is taken from RegelRecht's corpus at commit `aab17467` when the server has it |
| Writes | one LE program per law, which includes the twins of the laws it reads; the law files and their `.feature` files unchanged under `sources/`; a ledger of what each element became, ending with a count of what became of every expectation of the law's feature files |
| Back to RegelRecht | **File ▸ Export to Another System… ▸ RegelRecht law file**: one law file, with the program's scenarios as Gherkin |
| Needs | nothing outside Logical English 2. The checks used RegelRecht's engine and its BDD runner, built from the same commit (`migration/regelrecht/fetch_oracle.sh`) |
| Checked against | RegelRecht's BDD runner and its `evaluate` command, on the laws' own scenarios |
| Result | 98 twins: 75 of the demo corpus (`corpus/demo/regulation`) and 23 of the central test corpus (`corpus/regulation`); no law of either corpus is refused. The twins check 792 expected values, and all 792 pass. Of the 259 expectations in the central corpus's feature files, 235 are checked and pass. Written back, 13 twins give 155 of 155 expected values the same on RegelRecht's engine, and their law files pass RegelRecht's schema. See [How the translation was checked](#how-the-translation-was-checked) |
| Twins | `examples/migration/regelrecht/` (the central corpus) and `examples/migration/regelrecht/demo/` (the demo corpus) |
| Licence of the twins | EUPL-1.2, the licence of RegelRecht |

## A small example

Article 7 of the *Wet op de accijns* (the excise act), in RegelRecht's demo
corpus, sets the duty on beer: a rate per hectolitre for each per cent of
alcohol, a minimum, and an alcohol percentage rounded down to one decimal.
The law file keeps the article's text, its address on wetten.overheid.nl, and
the logic. The action that computes the rate:

<!-- from: examples/migration/regelrecht/demo/sources/wet_op_de_accijns/accijnsplicht_alcohol/DOUANE-2024-01-01.yaml lines 505-505 -->
```yaml
          - output: tarief_bier
```

Its value is a `ROUND` of an `IF`: for a small brewery, the larger of the
reduced rate times the percentage and the minimum; otherwise the same with
the ordinary rate. In both, the percentage is `FLOOR` with `precision: 1`.

The twin of that action is one rule. It cites the article; a line elsewhere
in the twin says where the article's text is:

<!-- from: examples/migration/regelrecht/demo/wet_op_de_accijns_accijnsplicht_alcohol_2024-01-01.le lines 76-76 -->
```
the text of "Wet op de accijns, article 7" is at "https://wetten.overheid.nl/BWBR0005251/2024-01-01#HoofdstukII_Artikel7".
```

<!-- from: examples/migration/regelrecht/demo/wet_op_de_accijns_accijnsplicht_alcohol_2024-01-01.le lines 428-440 -->
```
rule tarief_bier_in_eurocent with provenance "Wet op de accijns, article 7":
the tarief bier in eurocent is a number N if
    the case is kleine brouwerij
        and the tarief bier klein per hl per procent is a number M
        and the alcoholpercentage is a number K
        and the tarief bier minimum per hl is a number P
        and a number Q = M * (floor(K * 10) / 10)
        and the maximum of Q and P is a number R
        otherwise the tarief bier per hl per procent is a number S
            and the alcoholpercentage is a number T
            and the tarief bier minimum per hl is a number U
            and a number V = S * (floor(T * 10) / 10)
            and the maximum of V and U is R
```

The `IF` became an `otherwise` cascade, and the first case that holds gives
the value, as in RegelRecht. The output's `type_spec` says eurocent, so the
template says so too. The definitions of the article (812, 751, 2613) are
facts of the twin. The rule has no guard on the calculation date: the law
has one version, and the first version of a law has no start date (see
[Differences in meaning](#differences-in-meaning)).

The scenario *Bier tegen het gewone tarief van artikel 7 lid 1* of the law's
`.feature` file is a scenario of the twin:

<!-- from: examples/migration/regelrecht/demo/wet_op_de_accijns_accijnsplicht_alcohol_2024-01-01.le lines 479-485 -->
```
scenario Bier_tegen_het_gewone_tarief_van_artikel_7_lid_1 is, as stated in "sources/rr/wet_op_de_accijns/accijnsplicht_alcohol.test.yaml" at case 2:
    the activiteit is "handel".
    the alcoholpercentage is 5.
    the hoeveelheid hectoliter is 10.
    the type product is "bier".
    q_tarief_per_hectoliter_in_eurocent expects answers ["the tarief per hectoliter in eurocent is 4060"].
    q_verschuldigde_accijns_in_eurocent expects answers ["the verschuldigde accijns in eurocent is 40600"].
```

The twin answers 4060 and 40600, as RegelRecht's engine does. With an alcohol
percentage of 5.28 it answers 4222: the percentage counts as 5.2.

## Try it

1. In the LE editor, choose **File ▸ Import from Another System…**.
2. Choose a RegelRecht law file, or a zip file that holds the law file, the
   laws it reads and a `scenarios/` folder of `.feature` files. In a zip file,
   the law that no other law of the upload reads is the one that opens.
3. Read the note: how many scenarios the translator took, how many of their
   expected values the twin reproduces, and which laws it reads. Those laws
   are twins of their own, saved beside it.
4. Choose a scenario and a query, and press **Query**. The explanation names
   the rules and facts of the answer; a citation opens the article.
5. Choose **Misc ▸ Run the Program's Tests** to run every scenario.

To open a published twin instead, open
`examples/migration/regelrecht/demo/wet_op_de_accijns_accijnsplicht_alcohol_2024-01-01`
from the examples.

## How RegelRecht maps to Logical English

| RegelRecht | Logical English |
|---|---|
| a law version (`$id`, `valid_from`) | one twin, `<id>_<valid_from>.le`; its rules hold from `valid_from` up to the day before the next version of the same law in the same corpus. A file without `valid_from` takes the date in its file name |
| a parameter | an input: a template that a scenario states (*the alcoholpercentage is 5*) |
| an output and its action | a rule that concludes the output, citing the action's `legal_basis` (*Burgerlijk Wetboek Boek 1, article 389*), or else the article that holds the action |
| a definition | a fact |
| `IF` with `cases` and `default` | an `otherwise` cascade; a case whose value is `null` gives no value, and the later cases are guarded by its negation |
| `AND`, `OR`, `NOT`, comparisons, `IN` | conditions; `NOT` is pushed down to the comparisons it negates (see [Differences in meaning](#differences-in-meaning)) |
| `ADD`, `SUBTRACT`, `MULTIPLY`, `DIVIDE`, `MIN`, `MAX` | arithmetic; `ADD` of texts is the joining of the texts (LE's `lib/text.le`) |
| `ROUND`, `FLOOR`, `CEIL` with `precision` | `round`, `floor`, `ceiling` of the value scaled by the precision: `precision: 1` is one decimal, `precision: -2` is whole hundreds |
| `AGE`, `DATE_DIFF` in days, months or years, `DATE_ADD` in months or years | the date functions of LE (`whole_years`, `months_between`, `add_months`) |
| `FOREACH` over a list parameter | the members are individuals of a type of their own; a count or a sum over them, `OR` as "at least one", `AND` as "none that fails" |
| an input with `source: regulation` | the output of the other law's twin, which this twin includes (`includes these resources:`), in all its versions: the date of the case picks the version |
| an input that reads another law with other parameter values (`bsn: $bsn_toeslagpartner`) | the rules that the output needs, written in the twin for that call: *the toetsingsinkomen in eurocent for bsn toeslagpartner*. The facts of the other person come from the row of the data tables with that person's key |
| an input that reads the law's own output (`regulation:` the law itself) | that output |
| an open term that a regulation fills (`implements:`) | the output of that regulation's twin, which this twin includes; a municipal regulation applies to a case of its `gemeente_code` |
| an open term that an authority decides for each case (`decided_per_case_by`) | a judged template (`; judged`); the scenario's `Given the following findings` gives its value |
| a scenario of the law's `.feature` files | a scenario of the twin, with its parameters and the rows of its data tables as facts, and each `Then output … equals` as an expected answer |
| `Then output … is absent` | an expectation of no answer (`expects answers []`) |
| `Then output … is unknown` | for a yes-or-no: an answer on condition (`and any unknowns`, see [Differences in meaning](#differences-in-meaning)); for a number: no answer |
| `untranslatables` | rows of the ledger, marked approximated, with the construct and the reason |

## Differences in meaning

- **Unknown and absent.** RegelRecht has three values for a yes-or-no:
  true, false and unknown (RFC-036). The twin uses the conditional answers of
  LE. A yes-or-no input that the law negates, compares with false, or declares
  `nullable` is an *assumable* sentence (`; unknown`). A scenario states its
  "yes" as a fact and its "no" as `it is not the case that …`. When a scenario
  states neither, an answer that needs the sentence depends on it, and the
  answer lists it as an *unknown*. For example, in the kieswet twin, a voter
  in Aruba whose public service is not given has *heeft stemrecht* on
  condition that *werkzaam in Nederlandse openbare dienst* holds. RegelRecht
  says "unknown"; the twin also says which fact decides. This applies to
  outputs that an `IF` computes and to the values of included twins too. LE
  does not assume numbers: when a missing number makes RegelRecht say
  unknown, the twin gives no answer. A yes-or-no that the law tests for null
  has the values "yes", "no" and "absent".
- **A law read for another person.** When a law reads another law with a
  different parameter value (the partner's `bsn`), RegelRecht runs the other
  law again for that value, as a function is called again. The twin writes
  the rules that the read needs for that call, and gives each value that
  depends on the person a name of its own. When the value is not a key of the
  data tables (a date of birth), the rows are shared.
- **Residue.** An expression that the translator does not write is a residue
  block in its twin. Every expectation of a value that reads residue, in the
  twin or in a twin it includes, is a pending answer: a comment that names
  the residue. The twin does not claim it.
- **The first version of a law.** RegelRecht's engine answers a case dated
  before the first version of a law with that version (the 2024 zorgtoeslag
  cases read the AWIR, valid from 2025-01-01). So the rules of the first
  version of a law have no start date in the twin.

## What is not translated

The translator refuses no law of RegelRecht's two corpora (17 December 2026).
These become residue in the twin: `LIST`; a `FOREACH` that lists the values
of the members, or that runs over a list that another law computes; `DATE`.
The sections `hooks`, `overrides`, `produces` and `temporal` are not read. A
scenario that expects the execution to fail is not taken. A scenario whose
`When` evaluates a law that the twin does not include is not taken. The
ledger counts each of these.

## Back to RegelRecht

**File ▸ Export to Another System… ▸ RegelRecht law file** writes one law
file and its scenarios as Gherkin. An article is written for each document
the rules cite. A twin's header holds a line `% RegelRecht law: {…}` with the
law's `$id`, dates, `bwb_id`, `url` and its original file; from it the
exporter writes those keys, the latest `$schema`, and the number, text and
`url` of each article. The version's dates become `valid_from` and `valid_to`,
not conditions.

The exporter refuses a program, with the reasons, when it includes another
program (a twin of a law it reads: write each law on its own first), or when a
query asks for a value that no rule of the program concludes. In the editor,
**File ▸ Export** writes the program without the header line's keys; to write
a published twin back with them, use `rr_export:export_file/3` in
`migration/regelrecht`.

## How the translation was checked

1. **The oracle on RegelRecht's own corpus.** The BDD runner, built from the
   commit of 8 December, passes 536 of the 536 scenarios of the two corpora.
   This checks the oracle, not the translation.
2. **The twins.** Each twin runs its scenarios when it is built. On
   17 December 2026, with RegelRecht at commit `aab17467`, the twins check
   792 expected values, and all 792 pass. The feature files of the central
   corpus state 259 expectations: 235 of them are checked and pass, and none
   fails. Most of the others are pending answers, because they read residue.
   The demo corpus states 859 expectations: 557 of them are checked and pass. Each ledger says what became of
   the expectations of its law, and `migration/regelrecht/coverage_totals.pl`
   adds them up.
4. **The cases that no scenario tries.** A case search (see
   [the language reference](../reference/language.md#1711-case-searches-every-case-and-properties))
   on each output of a twin lists every case of the law and the scenarios
   that cover it. For the Wet open overheid, RegelRecht's own scenarios try
   1 of the 11 cases of the absolute refusal grounds of article 5.1.
   `migration/regelrecht/case_coverage.pl` writes a scenario for each case
   that no scenario covers, with the values of RegelRecht's engine, and runs
   it on the twin.
3. **The way back.** 13 twins that include no other twin, written back, give
   155 of 155 expected values the same on RegelRecht's engine. These compare
   the export with the twin's own scenarios. The exported law files of the
   excise act and of article 5:42 of the Civil Code pass RegelRecht's JSON
   schema with no error (`migration/regelrecht/validate_schema.py`).

## The published twins

The twins of the demo corpus are in `examples/migration/regelrecht/demo/`.
That corpus holds demo encodings that RegelRecht's tests use, and several of
its data bindings were made up for the demo: it is not RegelRecht's law
corpus. The 23 twins of the central test corpus are in
`examples/migration/regelrecht/`, with a table that says, for each of its 30
law files, whether it has a twin and why not. Each twin's header names its
corpus, the commit, the law file's path and its sha256. Beside each twin are
its ledger and, for a twin that includes others, a lock file with the sha256
of each included twin.

`examples/migration/regelrecht/burgerlijk_wetboek_boek_5/` holds a twin
written by hand: article 5:42 of the Civil Code with the Amsterdam ordinance
that fills its open term, and the same law written back.

## See also

- [Other systems and Logical English](index.md), the list of the systems the
  translators read and write.
- `migration/regelrecht/README.md` in the repository: the state of the
  translator, and what is left to do.
- [Axiom RuleSpec and Logical English](rulespec.md): the twin builder that
  the RegelRecht translator uses.
