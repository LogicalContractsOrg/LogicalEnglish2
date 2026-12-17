# The Migration Gallery: twenty-three systems, and how each twin was checked

*Kind: gallery · Audience: experts in another rule system, deciding whether Logical English can read their programs · Status: current (checked 2026-12-08)*

Logical English (LE) is English that a computer can run as rules. Each
translator of LE2 reads the files of another rule system and writes the same
rules as a Logical English program, which we call its *twin*. The tests of the
other system come across too, as *scenarios*: the facts of a case, together
with the answers that the other system gives for it. Running the scenarios
therefore checks the twin against the system it was translated from, and this
page reports that check for each of the twenty-three systems. The words *twin*,
*ledger*, *pending* and *written back* are defined in
[The ideas you will meet](index.md#the-ideas-you-will-meet).

Where a twin can be published, its **Open** link runs it in your browser, with
no account and nothing to install. Where the licence of the source does not
allow a twin to be published, the row says so, and the video shows the twin
running. The [map of the systems](/docs/user/integrations/systems-map.html)
shows twenty-two of them (not yet RegelRecht) and the ideas they share (exceptions, decision
tables, obligations and others); click a system there to see its result, with
links to its guide and a twin.

The organisations that make these systems did not write, review or endorse the
translators or the twins. The names of the systems are trademarks of their
owners.

## Contents

- [The Migration Gallery: twenty-three systems, and how each twin was checked](#the-migration-gallery-twenty-three-systems-and-how-each-twin-was-checked)
  - [Contents](#contents)
  - [How to read the results](#how-to-read-the-results)
  - [The twenty-three systems](#the-twenty-three-systems)
  - [Try one in two minutes](#try-one-in-two-minutes)
  - [A free twin of your own program](#a-free-twin-of-your-own-program)
  - [See also](#see-also)

## How to read the results

Each result says what was counted, out of how many, against which engine, and
when. The unit differs between systems, because each system tests something
different: an answer to a query, a value in a cell, a field of a report, the
final state of a run.

- **"788 of 788 expected answers"** means that the tests of the other system
  expect 788 answers that the twins can check, and the twins give every one. A
  difference, where there is one, is explained in the system's guide.
- **Pending** expected answers are not checked yet, usually because they depend
  on a part of the source that was not translated. The twins keep them as
  comments, with the reason, and they count neither as agreements nor as
  differences. The row says how many there are and why.
- **Preliminary** marks a translator that leaves a large part of a large real
  program for a person to translate: a good start, not yet a finished program.
  The row says which part.
- **Written back** means that a twin, or another Logical English program, was
  translated back into the other system's format and run on that system's
  engine. A program that the other system cannot express is refused, with the
  lines and the reasons; a refusal is counted as such, never as a program with
  another meaning.
- Each twin has a *ledger* beside it, which lists every element of the source as
  translated, translated with a documented change of meaning, or left for a
  person. To see the source next to the twin, select **File ▸ Show the
  Original…** in the editor.

The dates are those of the run that produced the figures: the date in the twins'
ledgers where the twins are published, otherwise the month of the guide that
reports them.

## The twenty-three systems

"Both ways" means that an exporter can also write a Logical English program back
in the format of the other system. *LE for LPS* is Logical English for programs
that act over time, such as contracts; it runs in the sister editor, LPS2 (Logic
Production Systems 2). The systems whose twins run in LPS2 (Daml, Drools, the
Epilog games, the L4 contracts, PDDL, Ponens, Solidity) are described in more
detail in [the Migration Gallery of LPS2](https://lps2.logicalcontracts.com/docs/user/integrations/gallery).

| System | Direction | Checked against, and the result | Twin | Video | Guide |
|---|---|---|---|---|---|
| **Axiom RuleSpec** (United States benefit and tax rules) | both ways | Against the Axiom engine (`axiom-rules-engine`), October and December 2026: 788 of 788 expected answers in 40 programs. 22 more are pending: 13 because of a limit of our test runner on section 2014(c), 9 in a Medicaid case where the engine's outputs differ from the test file. Written back: 38 of the 40 programs pass all their tests on the Axiom engine; the export refuses the other 2, with the reasons | [Open](/editor/index.html?example=migration/rulespec/snap/us_policies_usda_snap_fy_2024_cola_maximum_allotments) | [watch](https://youtu.be/lEL4jQ1CThE) | [guide](/docs/user/integrations/rulespec) |
| **Bitcoin Miniscript** (spending policies) | both ways | September 2026: 361 of 361 expected outcomes in 12 policies. 271 are checked against an evaluator written from the Miniscript specification (BIP 379); the other 90 are spending attempts sent to a node of the Tape test chain, which accepted 16 and refused 74, as the twins say | [Open](/editor/index.html?example=migration/miniscript/liana_inheritance/liana_inheritance) | [watch](https://www.youtube.com/watch?v=04Vbk13G7K4) | [guide](/docs/user/integrations/miniscript) |
| **Blawx**, version 1 (rules as code, Canada; not the hosted Blawx 2 and 3) | into LE | Against the s(CASP) program that Blawx version 1 generates for each project, run with the s(CASP) library of SWI-Prolog, September 2026: 163 of 163 expected answers in 15 projects. 21 more are pending: 19 need s(CASP) to assume a fact the case does not state, 1 is a symbolic answer, and 1 depends on a residue block | [Open](/editor/index.html?example=migration/blawx/rps/rps) | [watch](https://www.youtube.com/watch?v=_CdWVsLthhk) | [guide](/docs/user/integrations/blawx) |
| **Catala** (laws as programs, in English and French) | both ways, *preliminary*: parts of the French housing allowance are residue | Against the Catala interpreter (nightly build of 22 August 2026), October 2026: 129 of 129 expected answers in 9 programs, and 1 of 1 in the miniature `monthly_base` (8 December 2026). 15 more expected answers are pending because they depend on residue blocks; 3 more programs have no checked answers yet. Written back: 4 programs, whose 42 of 42 tests pass on the Catala interpreter; the export refuses 3 more programs, with the reasons | [Open](/editor/index.html?example=migration/catala/smic/smic) (the French minimum wage, in Français Logique) | [watch](https://www.youtube.com/watch?v=GEm6ybIKyWM) | [guide](/docs/user/integrations/catala) |
| **Daml** (contracts on Canton, the ledger software of the Canton Network) | both ways, as LE for LPS | Against a Canton sandbox, and the IDE Ledger of Daml Script for the 4 scripts that set the time, October 2026: 18 of 22 scripts end with exactly the active contracts of Daml. The guide explains the other 4 | [Open in LPS2](https://lps2.logicalcontracts.com/ide?example=migration/daml/simple_iou/simple_iou.le) | [watch](https://www.youtube.com/watch?v=9Svirhcghb4) | [guide](https://lps2.logicalcontracts.com/docs/user/integrations/daml) |
| **DMN** (decision models and their FEEL expressions: the OMG standard, and the Dutch STTR profile) | both ways | Against the expected results of the DMN Technology Compatibility Kit (TCK) and of the Benefit Decision Toolkit, and on generated cases against Camunda 7.23 and Drools 10.2 (Apache KIE, incubating), October 2026: 138 of 138 expected answers in the 28 models of TCK compliance level 2; 195 of 195 in the Benefit Decision Toolkit of Code for Philly; 399 of 399 in the example models of Dutch government rules (RONL). At compliance level 3 the translator is not complete: 1,745 of 3,559. Written back as DMN 1.6 (27 October 2026): 422 of 424 test cases of the 83 public twins and one example program pass on Drools with the TCK's runner | [Open](/editor/index.html?example=migration/dmn/bdt/homestead_exemption/homestead_exemption) | [watch](https://www.youtube.com/watch?v=CiCwgb599Tk) | [guide](/docs/user/integrations/dmn) |
| **Drools** (business rule files; a project of Apache KIE, incubating) | into LE and LE for LPS | Against a session of Drools 10.2.0, October 2026: 5 of 5 small rule bases (2 examples of Drools, 3 written for the check) end with the same working memory as Drools. The Java code in the rules is not translated | [Open in LPS2](https://lps2.logicalcontracts.com/ide?example=migration/drools/insurance/insurance.le) | [watch](https://www.youtube.com/watch?v=sdb3BJdb5jE) | [guide](https://lps2.logicalcontracts.com/docs/user/integrations/drools) |
| **Epilog** (a logic programming language from Stanford University) | into LE and LE for LPS | Against EpilogJS, the Epilog engine, October 2026: in 6 rulesets, 21 of 21 queries give the answers of EpilogJS, and 1 more is pending because it depends on a residue block (a term inside a term, in `mapcoloring`). 71 of 75 games, and 2 programs with operations, end in the same state as in EpilogJS | [Open](/editor/index.html?example=migration/epilog/kinship/kinship) (rulesets); [games in LPS2](https://lps2.logicalcontracts.com/ide?example=migration/epilog/tictactoe/tictactoe.le) | [watch](https://www.youtube.com/watch?v=hqGWqiyA4So) | [guide](/docs/user/integrations/epilog) |
| **Excel workbooks** (calculators kept in spreadsheets) | into LE | Against the values that Excel saved in each workbook, and new cases calculated by an open-source spreadsheet engine (Formualizer, not Excel), October 2026: 2,588 checked values in 7 workbooks agree, and 484 more are pending. The published workbook: 854 of 854 values, 49 more pending because they depend on residue blocks. The other 6 workbooks state no licence, so their twins are not published | [Open](/editor/index.html?example=migration/spreadsheet/cms_mlr/cms_mlr) (the 2025 Medical Loss Ratio calculator of the United States Centers for Medicare & Medicaid Services) | [watch](https://www.youtube.com/watch?v=cVKjigqVvlo) | [guide](/docs/user/integrations/spreadsheets) |
| **L4** (legal rules and contracts; Legalese, from Singapore Management University) | into LE and LE for LPS | Against the L4 evaluator (the release of 21 April 2026), September and October 2026: 621 of 621 expected rule answers in 45 programs, and 47 more pending in 8 programs because they depend on residue blocks. 87 of 95 contract runs end at the same point as in L4; the translator did not translate the other 8 | [Open](/editor/index.html?example=migration/l4/british_citizen_act/british_citizen_act) | [watch](https://www.youtube.com/watch?v=Rb0rHYy1Ys8) | [guide](/docs/user/integrations/l4) |
| **LegalRuleML** (an OASIS Standard for legal rules) | both ways | Against SPINdle 2.2.4, the defeasible logic reasoner used to test the standard, on a theory that the translator writes from each example, December 2026: 68 of 68 expected answers in the 7 examples of the standard that have scenarios. 5 more examples are translated with no scenarios. The scenarios were written for the twins; they are not part of the standard | [Open](/editor/index.html?example=migration/legalruleml/ex5_section29new/ex5_section29new) | [watch](https://www.youtube.com/watch?v=oPdimQmfE4M) | [guide](/docs/user/integrations/legalruleml) |
| **LOMO** (descriptions of the rules of EU law: the Legal Obligation Metadata Ontology of the European institutions) | both ways | A description has no cases, so the check is on LOMO's own tools, 8 December 2026. LOMO's seven search queries, run by rdflib: the same 1,978 rows on the RDF data and on the registers, in 132 of 132 files. LOMO's validity rules: the same 166 results as pySHACL, in 135 of 135 files. Written back: 132 of 132 registers give the same graph again (30,126 triples); in November, 93 of LE2's 99 programs that cite provisions become valid descriptions, and the export refuses the other 6, with the reasons | [Open](/editor/index.html?example=migration/lomo/other/financial_reporting_dir_2013_34_lomo_manual&query=obligations) | [watch](https://youtu.be/7vOGJLsDIlQ) | [guide](/docs/user/integrations/lomo) |
| **Oracle Insurance Policy Administration (OIPA)** (life and annuity transactions) | into LE | Against a calculator of the transaction formulas that we wrote from Oracle's public configuration guide, not against OIPA, October 2026: 103 of 103 values in 6 example transactions that we wrote, which are not configurations of Oracle | [Open](/editor/index.html?example=migration/oipa/termlife_grace_check/termlife_grace_check) | [watch](https://www.youtube.com/watch?v=IFxy2gi_BjU) | [guide](/docs/user/integrations/oipa) |
| **Oracle Intelligent Advisor** (rules for public services and insurance) | into LE | Against the test results stored in the projects, 8 December 2026: 953 of 954 expected values agree in the 15 translated projects; the other one is pending (GST at Settlement, test case 5). It comes from Oracle Intelligent Advisor's *unknown*: when a test does not answer a question that a rule table needs, Oracle Intelligent Advisor gives no result, and Logical English reads the missing answer as false | Not published: the projects state no licence. A [miniature of our own](/editor/index.html?example=migration/oia/miniature/concession_bus_pass) is published. Also, [Open](/editor/index.html?example=regulatory/dfe_funding/dfe_16_19_funding&scenario=full_time&query=OnProgPayment) the 16 to 19 funding rulebase of England, which the Department for Education publishes as rule documents. A coding assistant (Claude Code, with Claude Opus 5.5) wrote it by hand from those documents: it is not a translation, and it was checked against an independent second reading, not against Oracle's engine | [watch](https://www.youtube.com/watch?v=i4qEYqAnvUs) | [guide](/docs/user/integrations/oia) |
| **PDDL** (the Planning Domain Definition Language: actions, a first state and a goal) | into LPS only; LPS2 reads PDDL itself, not through Logical English | Against a PDDL plan simulator that reads the PDDL files, not the translation, and replays each plan, December 2026: 14 of 14 example problems get a plan, and the simulator accepts all 14. For the 12 problems whose shortest plan is known, the planner finds it. The largest problem, `logistics-p1`, takes about three minutes | [Open in LPS2](https://lps2.logicalcontracts.com/ide?example=planning/blocks-p1.pddl) (four blocks, stacked into one tower) | [watch](https://www.youtube.com/watch?v=6csWIzdZiJI) | [guide](https://lps2.logicalcontracts.com/docs/user/integrations/pddl) |
| **PolicyEngine and OpenFisca** (tax and benefit models) | both ways, *preliminary*: large parts of the country models are residue | Against the engines of the models, October 2026: 719 of the 774 expected answers that the twins can check, in 6 programs from 3 models (the country template of OpenFisca, PolicyEngine US, PolicyEngine UK); the ledger of each twin lists the 55 that differ. On the model of France: 2,286 of 2,302 income tax answers, in 432 test cases | Not published: the licence of the models (AGPL-3.0) would apply to the twins | [watch](https://www.youtube.com/watch?v=WgYGTqR1GJE) | [guide](/docs/user/integrations/openfisca) |
| **Ponens** (policies that examine the record of an AI agent's session; its packs follow texts of ESMA, NIST, IOSCO, MISRA, DO-178C and others) | both ways, as LE for LPS | Against `ponens trace check`, the Ponens evaluator, October 2026: 11,236 of 11,236 verdicts, from 212 of Ponens's 213 policies (13 packs, and the policies in no pack), each on 53 traces. Ponens gives no verdict on the other policy. Written back: the same 11,236 | [Open in LPS2](https://lps2.logicalcontracts.com/ide?example=migration/ponens/esma_mifid_ai_investment_services/esma_mifid_ai_investment_services.le) | (not yet on the channel) | [guide](https://lps2.logicalcontracts.com/docs/user/integrations/ponens) |
| **RegelRecht** (Dutch laws as code: the text of each article beside its logic, from the Dutch government) | both ways | Against the expected answers of RegelRecht's feature files (commit `aab17467`), 17 December 2026: 792 of 792 expected answers in 98 twins, 75 of them of RegelRecht's demo corpus and 23 of its central test corpus; no law refused. Expected answers that depend on residue are pending, and each one names the residue. Written back: 13 twins give 155 of 155 expected answers the same on RegelRecht's engine, and their law files pass RegelRecht's schema; the export refuses a twin that includes other twins | [Open](/editor/index.html?example=migration/regelrecht/demo/wet_op_de_accijns_accijnsplicht_alcohol_2024-01-01) | [watch](https://youtu.be/Q_-_oQpD82E) | [guide](/docs/user/integrations/regelrecht) |
| **RUML** (rulemaps of laws: the Rulemapping Logic Format 1.0, published by Law as Code Institut GmbH, Berlin) | both ways; Logical English can also answer a case of a rulemap, without claiming conformance to RUML | Against RUML's 103 evaluation tests and, on generated cases, an evaluator that the authors of the translator wrote from the specification (the publisher of RUML has published none), November 2026: 3,508 of 3,508 expected answers in 80 rulemaps (384 from RUML's tests, 3,124 from generated cases), and 12 more pending in 1 rulemap because they depend on a residue block. As an evaluator: 103 of 103 of RUML's tests, in both modes. Written back: 80 of 80 rulemaps give the same results (1,575 of 1,575 node results) | [Open](/editor/index.html?example=migration/ruml/spec/4_14_haertefall/4_14_haertefall) | [watch](https://youtu.be/3pDlUJKa1jI) | [guide](/docs/user/integrations/ruml) |
| **Rune** (the language of the Common Domain Model, a FINOS project, and of ISDA's Digital Regulatory Reporting rules) | both ways | Against the expected reports of the test pack of Digital Regulatory Reporting (DRR 7.14.0), October 2026: 102,550 of 103,504 expected values (99.1%; a field value, or one eligibility expectation per report instruction), in DRR's 28 reports. Written back: 2,197 of 2,249 report instructions give output identical to those of DRR's own engine | Not published: DRR's licence allows its rules to be shared only without changes | (not yet on the channel) | [guide](/docs/user/integrations/rune) |
| **s(CASP) and Prolog** (logic programs) | both ways | Against s(CASP) itself, September 2026: 21 of 21 expected answers in 15 programs, and 2 more pending (one answer is a constraint, not a value; in the other, s(CASP)'s answer contradicts the program's own rules, and the twin follows the rules). The way back: of 93 Logical English examples written as s(CASP) and read again, 87 give the same s(CASP) program | [Open](/editor/index.html?example=migration/scasp/loanwithcure/loanwithcure) | [watch](https://www.youtube.com/watch?v=BI6TJf6TVHk) | [guide](/docs/user/integrations/scasp) |
| **Socotra** (insurance products) | into LE | Against the Liquid scripts of the products, run by a separate Liquid interpreter on generated quotes, not on Socotra's platform, September 2026: 992 of 992 expected values that can run, and 100 more pending, in the 17 products of the public product library | Not published: the product library states no licence | [watch](https://www.youtube.com/watch?v=bNIW68EFP2c) | [guide](/docs/user/integrations/socotra) |
| **Solidity** (Ethereum smart contracts) | both ways, as LE for LPS | Against the record of the Ethereum main network (822 logged USDC transfers, mints and burns, replayed as calls), September 2026: 849 of 849 values agree. The way back is checked with the Solidity compiler and an Ethereum virtual machine | [Open in LPS2](https://lps2.logicalcontracts.com/ide?example=migration/solidity/replay/usdc_window.le) (a shorter replay: 201 logs, 215 of 215 values) | [watch](https://www.youtube.com/watch?v=xksKg0QvW6Y) | [guide](https://lps2.logicalcontracts.com/docs/user/integrations/solidity) |

## Try one in two minutes

The LegalRuleML specification has an example from section 29 of Australia's
National Consumer Credit Protection Act, with the penalties that the Act had in
2009. Section 29 says that no one may engage in a credit activity without a
licence, and sets the penalties.

To run its twin:

1. Open the [twin of section 29](/editor/index.html?example=migration/legalruleml/ex5_section29new/ex5_section29new&scenario=unlicensed_trader&query=obligations).
   The link selects the scenario `unlicensed_trader` and the query `obligations`.
2. Click **Query**. Two answers appear: alice is obliged to pay 200 penalty units,
   and alice is obliged to pay 2000 civil penalty units.
3. Click an answer. The explanation gives the reason: alice engages in a credit
   activity without a credit licence, so she breaks the prohibition, and the
   penalty is the one the example gives. (In the Act, each penalty is the largest
   a court can order, and today's Act has different penalties.)
4. Select the scenario `licensed_trader` and the query `permissions`. The answer
   is that bob, who holds a licence, is permitted to engage in a credit activity.
5. Select **File ▸ Show the Original…**. The editor shows the LegalRuleML
   document that the twin was translated from.

## A free twin of your own program

Send us one program, rulebase or spreadsheet of yours, from one of the systems
above. Within five working days you receive its Logical English twin, its
ledger, and a link that runs the twin in the browser. This service is free, and
you keep the result. We publish nothing without your written permission. Write
to <licensing@logicalcontracts.com>, or use the form at
<https://logicalcontracts.com/home/contact-us/>.

The translators themselves are open source and part of every installation of
LE2; on the hosted service they are available to every signed-in visitor (see
[the sign-in](index.md#the-ideas-you-will-meet)). The translators and the twins
are provided "as is", without warranty: check a twin against its source before
you rely on it.

## See also

- [The map of the systems](/docs/user/integrations/systems-map.html): the ideas
  that twenty-two of the systems share, on a map that you can move and zoom.
- [Other systems: importing and exporting](/docs/user/integrations/index): what
  the translators do, the ideas they share, and the guide to each system.
- [The Migration Gallery in LPS2](https://lps2.logicalcontracts.com/docs/user/integrations/gallery):
  the systems whose programs run in LPS2, with an example of each to open there.
- [Signing in, and what a licence adds](/docs/user/guide/accounts).
- The videos, all on one channel: <https://www.youtube.com/@logicalcontracts>.
