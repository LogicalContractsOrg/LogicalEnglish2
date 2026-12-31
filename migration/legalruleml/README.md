# LegalRuleML ⇄ Logical English

*Copyright Miguel Calejo · Apache License 2.0 · published "as is": the tests pass on the versions named below, and there is no promise to follow later versions of the other system. The translators' overview is [`../README.md`](../README.md).*

The user guide is [`docs/user/integrations/legalruleml.md`](../../docs/user/integrations/legalruleml.md);
this file is for developers of the translator.

## What it reads and writes

It reads a document of the OASIS LegalRuleML Core Specification 1.0, in
either serialisation (compact or normalized; the normalized form's wrapper
edges are dropped first, and the fifteen examples of the specification read
to the same model in both). It writes a Logical English twin with the
**deontic pattern library** (`lib/deontic.le` of LE2, copied beside the
twin), a ledger (`<name>.ledger.md`, `.json`), and the document under
`sources/`. A document has no tests of its own; for the specification's
examples, the scenarios are drafted in `corpus.pl` and their expected
answers are SPINdle's.

The way back (`lrml_export.pl`) writes a Logical English program as a
LegalRuleML document in the compact serialisation, from the LE editor
(**File ▸ Export to Another System…**) and from the LPS2 IDE
(**Misc ▸ Export to another system…**, which reaches the exporter of the
Logical English installation beside it). An LE for LPS program is written as
norms.

## What it needs

- To open a document (File ▸ Open, `lrml_import.pl`) or export a program:
  nothing outside LE2.
- To compute expected answers (the corpus's drafted scenarios, the
  miniature's scenarios): Java and SPINdle 2.2.4, which
  `oracle/fetch_spindle.sh` downloads into `oracle/spindle/` (ignored by git;
  or set `SPINDLE_JAR`). Without SPINdle the translator still writes the
  twin, and leaves each expected answer out as a comment that says why. The
  Docker image of the hosted service installs Java and SPINdle, and its build
  fails unless SPINdle answers the section 29 example (`Dockerfile`, since
  7 December 2026).

## The files

| File | What it does |
|---|---|
| `lrml_reader.pl` | a document → `model(Items)`: statements, rules (strength, if/then, paraphrase), atoms, And/Or/Naf/Neg, Obligation/Permission/Prohibition/Right with Bearer, SuborderList, Violation/Compliance/Reparation, penalties, reparations, overrides, sources, associations and contexts, temporal characteristics, alternatives; keyrefs resolved (a rule or atom takes what it does not restate from the one it names); what a statement's associations give it (`statement_props/3`, `statement_strength/3`, `statement_period/4`) |
| `lrml_twin.pl` | model → migration (`le_migration.pl`): templates, rules, the deontic library, exceptions, provenance, guards, the scenarios' tests (answers from SPINdle), the ledger |
| `lrml_spindle.pl` | the oracle: the document grounded over a scenario's facts, written in SPINdle's DFL, run, and read back |
| `oracle/fetch_spindle.sh` | downloads SPINdle 2.2.4 (copyright 2009-2014 NICTA Ltd.; GNU Lesser General Public License, version 3) from its SourceForge project into `oracle/spindle/`; needs Java |
| `corpus.pl`, `corpus/oasis/` | the specification's fifteen examples, both serialisations, unmodified (copyright OASIS Open; the specification's Notices section in full in `corpus/oasis/NOTICE.txt`); the reviewer's wording and the drafted scenarios |
| `build.pl` | the twins into `examples/migration/legalruleml/<example>/` of LE2 |
| `lrml_export.pl` | LE → LegalRuleML, with the check that refuses what LegalRuleML cannot state (`check_lrml/3`) |
| `roundtrip.pl` | LE → LegalRuleML → LE over LE2's English example programs |
| `lrml_import.pl` | File ▸ Open of a `.lrml` (or an `.xml` whose root is `lrml:LegalRuleML`), in both IDEs |
| `test_lrml.pl` | plunit (30 tests): both serialisations read alike, SPINdle's section 29 answers, every twin passing, the round trip on three programs, the LPS export, the refusals, the schema's shape of an export, team defeat, File ▸ Open |
| `test/team_defeat/` | the four-rule team-defeat document, its twin (whose scenario fails, as it should: it is not an example) and its SPINdle theory |

## How to run

From the LE2 checkout (`/work`), with Java for the oracle:

    migration/legalruleml/oracle/fetch_spindle.sh
    ./myswipl.sh -q migration/legalruleml/build.pl                   # the twins of the corpus
    ./myswipl.sh -q migration/legalruleml/build.pl -- file.lrml ...  # given files
    ./myswipl.sh -q -g run_tests -t halt migration/legalruleml/test_lrml.pl
    ./myswipl.sh -q -g "consult('migration/legalruleml/roundtrip.pl')" -g "roundtrip:main" -t halt

`build.pl` with given files uses the corpus's wording and scenarios when a
file's name is one of the corpus's, and none otherwise. The guide's
miniature (`examples/migration/legalruleml/miniature/`) has two scenarios
that are not in the corpus, so it is rebuilt with `twin_migration/3`
directly:

    ./myswipl.sh -q -t halt -g "
      use_module('migration/legalruleml/lrml_twin'), use_module('migration/le2_paths', []),
      use_module(le2(le_migration)),
      D = 'examples/migration/legalruleml/miniature',
      copy_library(deontic, D),
      twin_migration('examples/migration/legalruleml/miniature/sources/section29.lrml',
        [name(section29), source_copy('section29.lrml'), scenarios([
          scenario(unlicensed, [person(alice), engageCreditActivity(alice)],
                   [comment(\"Alice engages in a credit activity without a licence.\")]),
          scenario(licensed, [person(bob), engageCreditActivity(bob), hasLicence(bob)],
                   [comment(\"Bob holds a licence: the permission overrides the prohibition.\")])])], M),
      write_migration(M, D, section29, _)"

Its `exported/section29.lrml` is what **File ▸ Export to Another System…**
writes for the twin (`lrml_export:export_lrml/3` on the loaded program),
and `spindle/<scenario>.dfl` the theory SPINdle runs for each scenario
(`lrml_spindle:spindle_theory/3`; the guide gives the command).

## The mapping

The user guide has the mapping table, in the order of the specification
([How LegalRuleML maps to Logical English](../../docs/user/integrations/legalruleml.md#how-legalruleml-maps-to-logical-english)).
What the code does beyond it:

- **Defeasibility** is written out as conditions (the convention first
  decided for Blawx): a defeasible rule that another **Override**s, or that a
  non-strict rule with a conflicting conclusion (forbidden vs permitted,
  obliged vs forbidden, p vs not p) attacks with no order between them, holds
  only when the attacker's conditions do not; the attacker's conclusion is
  lined up with the attacked one where they conflict, else their variables
  are shared by name. A **defeater** concludes nothing: it is only such a
  condition. Strict rules are never attacked. A rule whose strength the
  document does not give is defeasible when an Override names it, strict
  otherwise. An attacker about particular individuals (no variables, as in
  the specification's examples) is *named* in the exception (`it is not the
  case that the statement ps2_1 applies`) and its conditions are said once,
  `the statement ps2_1 applies if …`, which its own rule then uses; a
  defeater is such a sentence too.
- **Team defeat is not written.** The exception of an attacked rule is the
  attacker's conditions alone, not "the attacker applies and no rule of the
  attacked side is superior to it". So where a rule S is attacked by S2 and
  a third rule T (on S's side) overrides S2, defeasible logic lets S
  conclude and the twin does not. `team_defeat_notes/2` finds that shape and
  the ledger marks the Override T over S2 *approximated*, naming S. The
  smallest case is `test/team_defeat/` (four rules; SPINdle proves
  `eligible`, the twin does not; its `all_four.dfl` is the theory); none of
  the corpus has the shape. Writing team defeat into the exceptions would
  change every twin with chained priorities and is not done. Checked to
  agree with SPINdle 2.2.4: ambiguity blocking (an ambiguous attacker body
  does not count), a priority chain whose top rule concludes the same
  sentence, and a superior defeater (SPINdle does not let it rescue another
  rule, nor does the twin).
- **`Neg`** of a relation some rule concludes is a relation of its own,
  worded negatively (`it is false that …`, `*a thing* is not a rel3`); `Neg`
  of a fact of the case is `it is not the case that` (the closed world of the
  case, as in the oracle below).
- **Names.** The reviewer's wording (`corpus.pl`, recorded as such), else
  the wording the `Rel` element gives (its text: kept as the template if it
  has `*` places, else words placed after the first argument), else a naive
  wording of its IRI (`engageCreditActivity` → `*a thing* engages credit
  activity`, flagged approximated). A place's type comes from a `Var`'s
  `type` (`:Person` → `*a person*`), else an informative variable name, else
  the kind of its values, else `thing`. An `Ind` named like a variable (`X`)
  is lower-cased, because LE would read `X` as one. The specification's
  schematic examples write their individuals so
  (`<ruleml:Ind>X</ruleml:Ind>` in a rule closed universally): their rules
  are about the individual x, as SPINdle grounds them, and the verifier's
  "rule without variables" on them is the document's, not the translation's.
- **Facts of the case.** A relation that the rules read and that nothing
  concludes (no rule, no fact, no rule of the deontic library: a permission
  no statement grants, the violation of a statement the document lacks, a
  function it names without defining it, the interpretation adopted) is what
  a scenario states: its template is marked `; scenario element`.
- **Templates** are declared only for what the twin writes: a relation that
  occurs only as a defeater's conclusion, or only in a statement the
  translator could not read, gets none, and its ledger entry says which.
- **Reviewer's notes** (`corpus.pl`, `ledger_notes`) explain in the ledger a
  verifier warning that is the document's: ex3's loop through negation (ps2
  overrides ps1, whose reparations oblige what ps2 forbids), ex12's rule
  that makes everyone an infringer.

## The oracle: SPINdle

LegalRuleML ships no tests, and the specification includes no engine. Its
acknowledgements thank NICTA, "that provides SPINdle engine for testing
LegalRuleML": SPINdle (Ho-Pun Lam and Guido Governatori) is a defeasible
(and modal defeasible) logic reasoner. SPINdle does not read LegalRuleML, so
the theory it runs on is this translator's: `lrml_spindle.pl` reads the
document with the same reader as the twin, grounds it over a scenario's
constants (a base atom of a rule instance must be a fact, so the theory
stays small), writes it in DFL, and reads back what is defeasibly proved
(+∂). The reading follows the specification's prose and its worked example
of section 29 (`ps2 > ps1`, penalties as obligations); where the
specification leaves a choice open, the choice is ours, and the twin and the
theory make the same one:

- strict, defeasible and defeater rules (`->`, `=>`, `~>`), per the rule's
  strength (a Context's `appliesStrength` wins);
- Obligation(p) = `[OBL] p`, Prohibition(p) = `[OBL] ¬p`, Permission(p) and
  Right(p) = `[PER] p`, OBL and PER declared in conflict, the bearer an
  argument of the deontic literal;
- violation rules; a SuborderList as a contrary-to-duty chain;
- an Override is superiority between the instances that agree on shared
  variables, and, where the two conclusions do not conflict, a defeater of
  the under rule's applicability;
- the closed world of the case: a fact not stated is false; an atom a rule
  concludes is false by default, below its rules.

Two things observed in SPINdle 2.2.4 shape the theory: it did not accept a
theory of facts alone (a dummy rule is added), and with literals that carry
arguments a defeater of `p(a)` also defeated `p(b)`, so the theory is written
fully ground and propositional (`p__c1_c2`). Several scenarios' theories go
to one run of SPINdle, because starting Java took more time than the
reasoning.

## How it is checked

**The twins against SPINdle.** The twins were rebuilt on 7 December 2026
with SPINdle 2.2.4 on Java (OpenJDK 21); on 8 December 2026 a rebuild of
`ex5_section29new`, `ex3_deontic` and `ex12_usc_17_504_context` wrote the
same files again. The core example suite run of 7 December 2026
(`testSuiteCoreStatus.txt`) passes every expected answer.

| Twin | Source | Scenarios | Expected answers (SPINdle's), all agreeing | Ledger: encoded / approximated / residue |
|---|---|---|---|---|
| `ex5_section29new` | s. 29 of the National Consumer Credit Protection Act 2009 (Cth): prohibition, permission overriding it, two penalties, a three-step suborder list | 4 | 24 | 13 / 0 / 4 |
| `ex12_usc_17_504_context` | 17 USC 504 in three historical versions: prohibition, reparations with statutory, increased and reduced damages, overrides | 4 | 20 | 46 / 0 / 14 |
| `ex3_deontic` | deontic elements, reparations, compliance | 1 | 8 | 14 / 11 / 1 |
| `ex8_defeasible`, `ex8b`, `ex8c` | defeaters, strict and defeasible strengths, keyref templates | 2, 1, 1 | 4, 2, 2 | 7 / 3 / 0 each |
| `ex9b_alternatives` | Alternatives: prescriptive vs constitutive reading | 2 | 8 | 3 / 2 / 6 |
| `ex1_curies`, `ex2_references`, `ex9_alternatives`, `ex10_mix`, `ex11_maternity_alternatives` | CURIEs, references, alternatives, mixed metadata, the Italian maternity-benefit alternatives | none (structure only: schematic relations, or a function the document does not define) | — | 12/5/0, 12/4/1, 18/10/0, 14/5/21, 10/2/0 |
| `miniature/section29` | the guide's example: s. 29's prohibition and the permission that overrides it | 2 | 8 | 7 / 0 / 0 |

In all, 68 expected answers in the seven twins of the specification's
examples, and 8 in the miniature (8 December 2026). ex4, ex6 and ex7 hold
metadata only and are read, not translated.

**The round trip** (`roundtrip.pl`), LE → LegalRuleML → LE over LE2's
English example programs (`examples/moreExamples` and `examples/regulatory`):
on 16 September 2026, of
90 programs, 55 the same (rules, facts and scenario facts, up to variable
names), 31 refused by the exporter, 2 not Prolog-target programs, and 2
different (a multi-word constant with `and` comes back a text, because the
LE writer quotes it and LE reads a quoted constant as a text; and one
program whose `is a` facts name labels with parentheses). On 8 December 2026,
`roundtrip_file/2` on `citizenship`, `tea_party`, `underground_emergency`
(the three of `test_lrml.pl`) and the miniature: all the same. `main/0` over
the present folders (about 300 programs) did not finish in 25 minutes,
because it reports only at the end; run it per file, or with a longer limit.
On 10 December 2026 the whole run took about 15 minutes: 292 programs, 108
the same, 6 different, 178 skipped (refused by the exporter), 0 errors.

**The check before the text.** The exporter refuses a program with anything
LegalRuleML cannot state faithfully, listing each with its line
(`check_lrml/3`, registered as `le_import`'s `export_check`): nothing is
written rather than a document without the rule, unless the user asks for a
partial export (**Write anyway, with residues**, `le_import.pl`), which
writes the rest and lists what it left out. A rule's problem names the
innermost construct with no LegalRuleML form, at that construct's own
position (an `according to` inside `it is not the case that` is reported as
the `according to`, since the negation alone is a Naf); a decision table's
problem has the table's line; a template answered by a service
(`; via service`), which the document would hold false, has the template's
line; an LPS fluent's default too. What carries no meaning for what the
rules conclude (queries, flip queries and expected answers, a scenario's
unstatable test data, the absence of time in an LPS program's reading, a
`; judged` or assumable template, the facts' provenance trailers, the
decision skeleton's sections) is a note.

The exported documents are checked by reading them back. On 8 December
2026 the miniature's export was validated against the specification's
compact XSD (`lrml-compact.xsd`, `ruleml.xsd`, `../datatypes/SimpleWithAttributes.xsd`
from `https://docs.oasis-open.org/legalruleml/legalruleml-core-spec/v1.0/os/xsd-schema/compact/`,
with W3C's `xml.xsd` saved locally and the unresolvable XMLSchema-datatypes
import removed; Python's lxml): valid, as are the miniature's source and the
specification's ex5. This repository does not hold the schemas. Fixed that
day: the CURIE prefixes `le`, `pred`, `func`, `rdf` declared (`lrml:Prefix`
and `xmlns`), keys on the Associations, a FactualStatement's formula inside
`lrml:hasTemplate`, scenario keys made xsd:IDs (`scenario-in_station`).
Still invalid: `ruleml:Reify` (a sentence as a value, which the compact
schema has no place for: every export with a deontic sentence in a
condition, such as ex3, ex5, ex12, citizenship, tea_party), and a deontic
FactualStatement (ex3's `it is obligatory for JaneDoe that …`), which should be a
PrescriptiveStatement.

## What is not translated

Nothing in the published twins is a residue block: the residue entries of
the ledgers (47 in all) are references the documents make to keys they do
not define, which leave nothing to translate: 39 Associations or Contexts
whose target is missing, 3 Overrides and 2 Reparations naming a missing
rule, penalty or statement, one statement and one atom that cannot be read
(a keyref to nothing), and one relation that occurs only there. The
approximated entries (48) are mostly relations worded from their IRIs (25),
Associations inside a rule, on an atom or a deontic formula (10: LE cites a
source per rule), and Associations naming a source the document does not
list (6).

What the specification's examples taught: they illustrate the elements of
the standard and are not complete models of the laws they cite. ex12's
Contexts name rule keys (`rule2`, `rule1-tblock1`) the document does not
define, so its temporal characteristics and strengths apply to nothing, and
its third block's override names `rule2-tblock3` while the rule is keyed
`rule2-tblock23`; ex12 also misspells `claimStatutoryDamanges` in two of its
three blocks (the reviewer keeps it a relation of its own, and the scenarios
state both); ex3 violates `ps0`, which does not exist; ex5 names the same
reparation twice. Semantically, whether a Neg of an unstated fact holds
needs a decision (the closed world of the case, taken by both twin and
oracle), and so does whether an Override between rules whose conclusions do
not conflict means anything (it does, in ex12: the rules are alternative
penalties; both sides read it as the under rule not applying).

## LE → LegalRuleML

`lrml_export.pl` writes the compact serialisation. Each relation is a
`<ruleml:Rel iri="le:F">` whose text is the LE template, so the words travel
with the rules and come back; rules are Constitutive or (for a deontic
conclusion) Prescriptive statements with the rule's own Logical English as
the Paraphrase, strict except for the named defeasibility form (written back
as Overrides between defeasible rules, a defeater as a `Defeater` statement
concluding the complement of what it attacks, two statements that defeat
each other as a conflict with no Override); comparisons and arithmetic are
RIF's built-ins (`pred:numeric-less-than`, `func:numeric-add`), types
`rdf:type`, lists `Plex`, a sentence as a value `Reify`. A negation's own
variables (bound by nothing before it: the rule's variables are universal
over the whole rule, so a bare Naf would read "for some") are declared by an
`Exists` inside the `Naf`, which the reader takes back to the same
condition; so an `otherwise` cascade, which LE compiles to
`A or (not A and B)`, is exported as `Or`/`Naf` with its guards so scoped.
Provenance becomes LegalSources and Associations; each scenario a
`scenario-<name>` Statements block of facts, which `lrml_twin.pl` reads back
as scenarios without expected answers. Queries and expected answers are not
LegalRuleML's: a note (and an `lrml:Comment`) says so.

From the LPS2 IDE, an LE for LPS program is written as norms: a reactive
rule an obligation of the one who acts, a constraint on an action a
prohibition, a causal law a constitutive rule from the event to its effect,
the initial state facts, with a note that the time of events does not carry
over (LegalRuleML's temporal characteristics say when a norm is in force,
not when something happens). A composite event, a goal, a fluent's default,
a constraint between two actions or with no action, and a consequence that
is not an action are refused. An LE for LPS program's IR holds only its
templates, so `applies_lrml/1` asks its LPS reading instead: both IDEs'
export menus (`le_import:export_formats/2`, which the LPS2 IDE reaches
through its `export_formats` operation) offer LegalRuleML when that reading
has anything besides declarations.

## Licences

- The translator: Apache License 2.0, like the rest of LE2.
- The specification's examples in `corpus/oasis/` and in each twin's
  `sources/`: unmodified, copyright OASIS Open 2021, under the
  specification's Notices section, kept in full in `corpus/oasis/NOTICE.txt`
  and `examples/migration/legalruleml/NOTICE.txt`. The twins are derivative
  works that explain the examples; they carry that notice, as it requires,
  and are not OASIS work products.
- The miniature (`examples/migration/legalruleml/miniature/`), source and
  twin: written for the guide, Apache License 2.0.
- SPINdle: GNU Lesser General Public License, version 3; downloaded for a
  build, never kept in this repository.

## History

- 14 September 2026: the reader, the translator, `corpus.pl` and the first
  build, in the InsurLE2 repository ("Phase 2f: LegalRuleML both ways,
  checked by SPINdle"); 15 September: a review of the twins, by translator
  changes and a rebuild; 16 September: the twins moved into LE2's examples,
  and the first round trip over the English examples (see above).
- 18 September 2026: the translator moved to the lpsPlus repository; in
  November 2026, into this repository as `migration/legalruleml/`, when the
  translators became open source (24 November: notices, licences, private
  paths).
- 3 December 2026: export of source declarations, function facts, equality
  and opposite conclusions; partial exports (a decision table goes with the
  rule that binds it).
- 7 December 2026: Java and SPINdle in the Docker image; the twins rebuilt.
- 8 December 2026: the guide's miniature, with SPINdle's theories in
  `spindle/`; this README reorganised; after a practitioner's review, team
  defeat marked in the ledger, and the export's prefixes, association keys,
  fact templates and scenario keys made to fit the compact XSD
  (`test_lrml.pl`: 26 of 26 before, 30 of 30 after).
- **10 December 2026** (MigrationsRenewalPlan, review 1 L1 and L2). A
  rule's provenance has the anchor of its source's IRI as the place in the
  document (`rule ps1 with provenance ls1 at param43:`), and the source's
  paraphrase as `because`. An Association that a Context applies, whose
  own targets are keys the document does not define (ex5's `atom1`..`atom3`
  inside `ps1`), applies to the Context's scope: ex5's `ps1` is cited now.
  Expectations as before.

