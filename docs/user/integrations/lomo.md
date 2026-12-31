# LOMO and Logical English

*Kind: migration guide · Audience: LOMO annotators and publishers of legal metadata (RDF, OWL, SKOS, SHACL, SPARQL) · Status: current (checked 2026-12-08)*

This guide is for annotators and developers who write or publish descriptions
in LOMO, the Legal Obligation Metadata Ontology of the European institutions,
and who want to query those descriptions, or decide cases with them, in
Logical English (LE). The translator reads a LOMO 1.1.0 description in Turtle
and writes a *register*: a Logical English program with one fact for each
triple, whose library applies the hierarchy of the rule classes and the
inverse properties, and works out who is bound and by when. Because LOMO has
no conditions, a register is a skeleton: the conditions of each rule are
written in a second Logical English program that includes the register and
cites the same ELI (European Legislation Identifier). The way back writes a register, or any program whose
rules cite their provisions, as a description checked against LOMO's SHACL
shapes. Where a register reads a description differently from the ontology is
under [Differences in meaning](#differences-in-meaning). The words *twin*,
*ledger* and *written back*, and the sign-in of the hosted service, are
defined in [the ideas you will meet](index.md#the-ideas-you-will-meet).

LOMO is a work of the European institutions (CC BY 4.0). Its authors did not
write or review this translator.

## Contents

- [At a glance](#at-a-glance)
- [A small example](#a-small-example)
- [Try it](#try-it)
- [How LOMO maps to Logical English](#how-lomo-maps-to-logical-english)
- [Differences in meaning](#differences-in-meaning)
- [What is not translated](#what-is-not-translated)
- [Back to LOMO](#back-to-lomo)
- [How the translation was checked](#how-the-translation-was-checked)
- [The published twins](#the-published-twins)
- [See also](#see-also)

## At a glance

| | |
|---|---|
| Reads | A Turtle file (`.ttl`) whose statements use the LOMO namespace `http://data.europa.eu/leg/lomo#`, version 1.1.0 of 21 October 2026, with the deontic modality, temporal function, result category and digital dimension vocabularies and the Publications Office's role authority table. The 23 properties and 4 classes of earlier versions that the published data still uses are read too |
| Writes | The register (`<name>.le`), its ledger, a copy of the Turtle file in `sources/`, and the libraries it includes (`lomo.le`, `temporal.le`, `deontic.le`). The other way: one Turtle file |
| Needs | To open and export a description, nothing outside Logical English: the translator reads Turtle with SWI-Prolog's own parser and has its own SHACL check, so it also runs in the WebAssembly build of LE2, which needs no server. To give a register rdflib's expected answers, and to compare it with LOMO's SPARQL queries, Python with rdflib and pySHACL (`migration/lomo/oracle/setup.sh`); without them a register is written without that scenario |
| Checked against | rdflib (Python) running LOMO's seven SPARQL queries; pySHACL running LOMO's shapes; rdflib's graph isomorphism for the way back |
| Result | On 8 December 2026, 1,978 rows of the seven queries, the same on the RDF and on the registers, in all 132 files; the same 166 SHACL validation results as pySHACL in all 135 files checked. Details in [How the translation was checked](#how-the-translation-was-checked) |
| Twins | `examples/migration/lomo/`: 132 registers (all the data of the LOMO repository, the 65 examples of the specification, four descriptions written for the tests) and three programs that write conditions |
| Licence of the twins | CC BY 4.0 for the 128 registers made from LOMO's data and specification, as changed copies (`examples/migration/lomo/NOTICE.txt`); Apache-2.0 for the four test descriptions, their registers and the conditions programs |

## A small example

Article 6(1) of the General Data Protection Regulation (GDPR) is the example
of LOMO's [issue 166](https://code.europa.eu/drpm/lomo/-/issues/166), which
asks for conditions of applicability: "Processing shall be lawful only if and
to the extent that at least one of the following applies". The issue gives
only the text. The description below was written for the tests of the
translator, and modelling the article as a `SubstantiveRule` with the
modality `dm:Permission` (controllers may process personal data) is its
authors' choice; a reading as a constitutive rule on what counts as lawful
processing would be as defensible. It has one rule, one `Action` and two
`AgentRole`s:

<!-- from: examples/migration/lomo/cases/sources/gdpr_article_6.ttl -->
```turtle
# GDPR Article 6(1), the example of LOMO's open request 166 ("conditions of
# applicability"): "Processing shall be lawful only if and to the extent
# that at least one of the following applies". The description says who
# may process; its conditions are written in Logical English beside it, in
# gdpr_article_6_conditions.le.
@prefix ex: <http://example.org/cases/gdpr6#> .
@prefix lomo: <http://data.europa.eu/leg/lomo#> .
@prefix rdfs: <http://www.w3.org/2000/01/rdf-schema#> .
@prefix dm: <http://data.europa.eu/leg/deontic-modality/> .
@prefix role: <http://publications.europa.eu/resource/authority/role/> .

ex:Norm_GDPR_6_1 a lomo:SubstantiveRule ;
    rdfs:label "GDPR Article 6(1): lawfulness of processing"@en ;
    lomo:hasDeonticModality dm:Permission ;
    lomo:establishedIn <http://data.europa.eu/eli/reg/2016/679/art_6/par_1/oj> ;
    lomo:legalText "Processing shall be lawful only if and to the extent that at least one of the following applies: (a) the data subject has given consent to the processing of his or her personal data for one or more specific purposes; (b) processing is necessary for the performance of a contract to which the data subject is party or in order to take steps at the request of the data subject prior to entering into a contract; (c) processing is necessary for compliance with a legal obligation to which the controller is subject; (d) processing is necessary in order to protect the vital interests of the data subject or of another natural person; (e) processing is necessary for the performance of a task carried out in the public interest or in the exercise of official authority vested in the controller; (f) processing is necessary for the purposes of the legitimate interests pursued by the controller or by a third party, except where such interests are overridden by the interests or fundamental rights and freedoms of the data subject which require protection of personal data, in particular where the data subject is a child."@en ;
    lomo:produces ex:ProcessPersonalData .
ex:ProcessPersonalData a lomo:Action ;
    rdfs:label "process personal data"@en ;
    lomo:hasAgentRole ex:Role_Controller, ex:Role_DataSubject .
ex:Role_Controller a lomo:AgentRole ; lomo:forAgent ex:Controllers ; lomo:withRole role:ADDRESSER .
ex:Role_DataSubject a lomo:AgentRole ; lomo:forAgent ex:DataSubjects ; lomo:withRole role:BENEF .
ex:Controllers a lomo:AgentType ; rdfs:label "Controllers"@en .
ex:DataSubjects a lomo:AgentType ; rdfs:label "Data subjects"@en .
```

Opened in Logical English, the description becomes this register. The
licence and disclaimer header and the list of queries are omitted, and so is
line 46, the fact `norm gdpr 6 1 has the legal text "…"`, which carries the
`legalText` literal unchanged:

<!-- from: examples/migration/lomo/cases/gdpr_article_6.le lines 21-44 -->
```le
the target language is: prolog.

the knowledge base gdpr_article_6 includes these resources:
    lomo.

the knowledge base gdpr_article_6 includes:

the text of the source description is at "sources/gdpr_article_6.ttl".

the text of "http://data.europa.eu/eli/reg/2016/679/art_6/par_1/oj" is at "sources/eli/reg_2016_679_art_6_par_1_oj.txt".

% Who bears a duty: the agent of this role of the action (lomo.le).
the bearer role is addresser.


norm gdpr 6 1 is identified by "http://example.org/cases/gdpr6#Norm_GDPR_6_1".

norm gdpr 6 1 is a substantive rule.

norm gdpr 6 1 has the label "GDPR Article 6(1): lawfulness of processing".

norm gdpr 6 1 has the modality permission.

norm gdpr 6 1 is established in "http://data.europa.eu/eli/reg/2016/679/art_6/par_1/oj".
```

<!-- from: examples/migration/lomo/cases/gdpr_article_6.le lines 48-101 -->
```le
norm gdpr 6 1 produces process personal data.


process personal data is identified by "http://example.org/cases/gdpr6#ProcessPersonalData".

process personal data is an action.

process personal data has the label "process personal data".

process personal data has the agent role role controller.
process personal data has the agent role role data subject.


role controller is identified by "http://example.org/cases/gdpr6#Role_Controller".

role controller is an agent role.

role controller is for the agent controllers.

role controller has the role addresser.


role data subject is identified by "http://example.org/cases/gdpr6#Role_DataSubject".

role data subject is an agent role.

role data subject is for the agent data subjects.

role data subject has the role beneficiary.


controllers is identified by "http://example.org/cases/gdpr6#Controllers".

controllers is an agent type.

controllers has the label "Controllers".


data subjects is identified by "http://example.org/cases/gdpr6#DataSubjects".

data subjects is an agent type.

data subjects has the label "Data subjects".


% The questions of LOMO's requirements document (its competency questions),
% as far as a description can answer them.
scenario description is, as stated in the source description:
    modalities expects answers ["norm gdpr 6 1 has the modality permission"].
    actions_of_rules expects answers ["norm gdpr 6 1 produces process personal data"].
    actions_of_agents expects answers ["controllers acts as addresser in process personal data", "data subjects acts as beneficiary in process personal data"].

query obligations is:
    which rule has the modality obligation for which agent as which role.
```

What the translator made of each part:

- Each IRI is shortened to the words of its local name (`ex:Norm_GDPR_6_1`
  is `norm gdpr 6 1`), and `… is identified by "<IRI>"` keeps the IRI.
- Each triple is one fact: `a lomo:SubstantiveRule` reads `is a substantive
  rule`, `lomo:produces` reads `produces`, `rdfs:label` reads `has the
  label`. SKOS concepts of the controlled vocabularies are plain words:
  `dm:Permission` is `permission`, `role:ADDRESSER` is `addresser`,
  `role:BENEF` is `beneficiary`.
- `the text of "<ELI>" is at "sources/eli/..."` points at the text of
  Article 6(1), taken from the Publications Office; **File ▸ Show the
  Original…** opens it beside the Turtle file.
- `the bearer role is addresser.` is not in the Turtle file: it records the
  translator's choice of the role that bears a rule's action (see
  [Differences in meaning](#differences-in-meaning)).
- The scenario `description` holds the answers that rdflib gives, on the
  Turtle file, to three questions: which rule has which modality, which rule
  produces which action, which agent acts in which role. The register gives
  the same answers.
- The ledger has one row for each of the six subjects, all *encoded*.

The register says who may process personal data, but not when processing is
lawful. The six points of Article 6(1) are written in a second program,
`gdpr_article_6_conditions.le`, which includes the register, states that the
rule now has written conditions, and gives them, each rule citing the ELI of
its point and quoting its words:

<!-- from: examples/migration/lomo/cases/gdpr_article_6_conditions.le lines 15-54 -->
```le
the target language is: prolog.

the templates are:
    *a party* has the consent of the data subject; undefined.
    *a party* processes the data for a contract with the data subject; undefined.
    *a party* processes the data to comply with a legal obligation; undefined.
    *a party* processes the data to protect a vital interest; undefined.
    *a party* processes the data for a task in the public interest; undefined.
    *a party* processes the data for a legitimate interest; undefined.
    the interests of the data subject override the interest of *a party*; undefined.
    the processing of *a party* is lawful; opposite: the processing of *a party* is not lawful.

the knowledge base gdpr_article_6_conditions includes these resources:
    gdpr_article_6.

the knowledge base gdpr_article_6_conditions includes:

norm gdpr 6 1 has written conditions.

rule art_6_1_conditions with provenance "http://data.europa.eu/eli/reg/2016/679/art_6/par_1/oj":
the conditions of norm gdpr 6 1 hold for a party if
    the party counts as controllers
    and the processing of the party is lawful.

rule art_6_1 with provenance "http://data.europa.eu/eli/reg/2016/679/art_6/par_1/oj",
        confer "Processing shall be lawful only if and to the extent that at least one of the following applies":
the processing of a party is lawful only if
    the party has the consent of the data subject
    or the party processes the data for a contract with the data subject
    or the party processes the data to comply with a legal obligation
    or the party processes the data to protect a vital interest
    or the party processes the data for a task in the public interest
    or the party processes the data for a legitimate interest
        and it is not the case that
            the interests of the data subject override the interest of the party.

rule art_6_1_a with provenance "http://data.europa.eu/eli/reg/2016/679/art_6/par_1/pnt_a/oj",
        confer "the data subject has given consent to the processing of his or her personal data for one or more specific purposes":
the processing of a party is lawful if
    the party has the consent of the data subject.
```

The rules for points (b) to (f) follow the same pattern as point (a). The
`only if` rule concludes the opposite, `the processing of a party is not
lawful`, for a party that none of the six points covers; the program's
scenario `no_basis` checks this for a controller with no basis and for one
whose legitimate interest is overridden. Because that derived rule names the
party only under `it is not the case that`, it is asked of a named party
(`the processing of broker is not lawful`), not as `which party`; the
verifier says so with a `negation_only_variable` warning on the rule, which
is expected and does not stop the tests.

In the scenario `six_controllers`, where `shop` is a controller with the
consent of the data subject and five other controllers each have one of the
other bases, the query `permitted` (`it is permitted for which party that which
sentence`) gives six answers. The first is "it is permitted for shop that shop
performs process personal data". Its explanation, which the editor shows as a
tree that opens one level at a time, reads as follows when written out:

```
it is permitted for shop that shop performs process personal data, because
    norm gdpr 6 1 has the modality permission
    and norm gdpr 6 1 applies to shop, because
        norm gdpr 6 1 reaches shop, because
            norm gdpr 6 1 produces process personal data
            and the bearer role is addresser
            and controllers acts as addresser in process personal data, because
                process personal data has the agent role role controller
                and role controller is for the agent controllers
                and role controller has the role addresser
            and shop counts as controllers, because
                shop is of the type controllers
            and the conditions of norm gdpr 6 1 hold for shop        (rule art_6_1_conditions), because
                shop counts as controllers
                and the processing of shop is lawful                  (rule art_6_1_a), because
                    shop has the consent of the data subject
        and it is not the case that norm gdpr 6 1 is set aside for shop by a second rule
            (because no rule is a derogation from norm gdpr 6 1)
    and norm gdpr 6 1 produces process personal data
```

The sentences that the register does not contain come from its library,
`lomo.le`, whose rules join the triples. `it is permitted for a party that the
party performs an action` holds when a rule with the modality permission
applies to the party and produces the action, which is why `produces` appears
twice. A rule *reaches* a party that counts as the agent of the rule's
bearer role (`shop is of the type controllers` is the scenario's fact, read
against `lomo:forAgent`) and for which the rule's conditions hold; it
*applies to* the party when, in addition, no derogating rule reaches the
same party. The lines under `the conditions of norm gdpr 6 1 hold for shop`
come from the conditions program, and the editor shows the ELI and the
quotation of each of its rules beside them. Asked of the register
alone, with the same controller, the same query gives the same answer, but
the conditions are then those of the library, and the explanation says so:

```
            and the conditions of norm gdpr 6 1 hold for shop, because
                norm gdpr 6 1 is a legal rule
                and shop counts as controllers
                and it is not the case that norm gdpr 6 1 has written conditions
```

An answer that rests on the description alone therefore always shows the
line `it is not the case that ... has written conditions`.

## Try it

On the hosted service the translators are available to every signed-in
visitor. To open a description of your own:

1. Select **File ▸ Open...** (or **File ▸ Import from Another System…**).
2. Select a `.ttl` file that uses the LOMO namespace.
3. Read the note that opens with the register. It counts the described
   things and the ledger's verdicts.
4. Select a query, for example `obligations` or `places`, and click
   **Query**.
5. Select **File ▸ Show the Original…** to see the Turtle file beside the
   register, and **File ▸ Show the Ledger…** to see the ledger.

The queries of a register are the competency questions of LOMO's
requirements document that its description can answer (see
[The questions as queries](#the-questions-as-queries)). To add a case, write
a scenario that names parties, their types and the dates of events, as the
example does; to write the conditions of a rule, start a program that
includes the register, as `gdpr_article_6_conditions.le` does. The guide
[`migration/lomo/CONDITIONS_GUIDE.md`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/lomo/CONDITIONS_GUIDE.md)
gives the method in full, from reading the provisions to the tests.

To try the example above instead, open
[the conditions of Article 6(1)](https://le2.logicalcontracts.com/editor/index.html?example=migration/lomo/cases/gdpr_article_6_conditions),
select the scenario `six_controllers` and the query `permitted`, and click
**Query**. The registers of LOMO's own data are among the examples too
(**File ▸ Open example from server...**, folder `migration/lomo/`): Directive
2013/34/EU on financial statements, for example, is
`other/financial_reporting_dir_2013_34_lomo_manual`. On your own computer,
from the root of LE2:

```
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/lomo/cases/gdpr_article_6_conditions.le', R), print_test_result(R), halt."
./myswipl.sh -q migration/lomo/build.pl -- my_description.ttl
```

The first command runs the example's scenarios. The second translates a
description of your own into the folder `examples/migration/lomo/files/` of
the checkout, with a copy of the libraries the register includes; with
Python, rdflib and pySHACL installed by `migration/lomo/oracle/setup.sh`, the
register also gets the scenario `description` with rdflib's answers, and
without them it is written without that scenario. How to compare your own
file with LOMO's SPARQL queries is at the end of
[How the translation was checked](#how-the-translation-was-checked).

## How LOMO maps to Logical English

The register has one fact for each triple; the library `lomo.le`, which every
register includes, declares the sentences and says what they mean together.
The table follows the classes of the ontology.

| LOMO | Logical English | Note |
|---|---|---|
| a subject with an IRI | a name: the shortest ending of the IRI that no other subject of the file has, in words (`…#Norm_PublicationObligation` is `norm publication obligation`), and `… is identified by "<IRI>"` | An ELI is named whole (`eli dir 2013 34 oj`). Names are unique within one file only: see [IRIs, ELIs and literals](#iris-elis-and-literals) |
| a blank node | a name made of its subject and the property (`step publish full report time`) | Or of its `temporalLabel`, when that label has at most five words |
| `rdf:type` of a class of LOMO | `<name> is a substantive rule`, `… is an action`, `… is an agent role` | One sentence per class |
| `LegalRule` and its subclasses | the hierarchy, as rules of the library: a `SubstantiveRule` is also a `PrescriptiveRule` and a `LegalRule` | See [Differences in meaning](#differences-in-meaning) |
| `establishedIn` | `… is established in "<ELI>"` | The library reads the act and the place in the act out of the ELI (queries `rules_of_act`, `places`): see [IRIs, ELIs and literals](#iris-elis-and-literals) |
| `legalText`, `rdfs:label` | `… has the legal text "…"`, `… has the label "…"` | The text exactly as written; language tags other than `@en`, and untagged texts, are recorded: see [IRIs, ELIs and literals](#iris-elis-and-literals) |
| `hasDeonticModality` | `… has the modality obligation` (`permission`, `prohibition`, `right`) | |
| `produces`, `hasAgentRole`, `forAgent`, `withRole` | `… produces <action>`, `<action> has the agent role <role>`, `<role> is for the agent <agent>`, `<role> has the role addresser` (`addressee`, `beneficiary`) | Together: `<agent> acts as addresser in <action>` |
| `derogatesFrom` and `isDerogatedBy`, `specifies` and `isSpecifiedBy`, `hasNext` and `hasPrevious`, `defines` and `isDefinedBy` | one sentence for each property, and one sentence of the library that holds whichever direction the description gives (`… is a derogation from …`) | |
| `atTime`, `TemporalSpecification` | `… has the time specification …`, with `has the function deadline`, `has the duration "P12M"`, `has the frequency "P1Y"`, `has the temporal label "…"` | See [Time](#time) |
| `after`, `before`, `starts`, `finishes`, `overlaps`, `in` and the other temporal relations | `… is timed after …`, `… starts …`, `… is timed within …` | Query `broken_links`: a relation that the dates of the description contradict |
| `Definition`, `hasDefiniendum`, `hasDefiniens` | `… is a definition`, `… has the definiendum "…"` | A definition stays text: see [Who is bound](#who-is-bound) |
| a concept of a controlled vocabulary (deontic modality, temporal function, result category, digital dimension, the role authority table) | a word: `obligation`, `deadline`, `data`, `addresser` | The library gives their labels |
| a property the table does not know | `… has for "eli-lo:unit" the value "EUR"` (or `the resource …`) | So no triple is dropped. The property is written with a prefix of the file's own prefix map (here `eli-lo:` for `http://data.europa.eu/eli-lo/ontology#`), or as a full IRI |
| a literal with a datatype other than the property's | stated once: `the values of "eli-lo:upper_value_limit" have the datatype "xsd:decimal"` | So that the way back restores it |
| a class or property of an earlier version of LOMO | its sentence, when the table has one, or the general form | The ledger lists them |

### IRIs, ELIs and literals

A name is the shortest suffix of an IRI's local part that no other subject of
the same file has, so names are unique within one register only. Logical
English treats a name as one individual across a program: if a program
includes two registers that both use `controllers`, the two subjects become
one, with both IRIs in their `is identified by` facts. Include two registers
only when their shared names mean the same thing, or rename in one of them.

The library splits an ELI into segments and treats as the place in the act
every segment with a subdivision prefix (`art_`, `par_`, `pnt_`, `sub_`,
`anx_`, `rct_`, `cpt_`, `tit_`, `sct_`, `prt_`, `cit_`, `enc_`, `lst_`),
wherever it stands; the other segments, in their order, are the act. So
`…/reg/2016/679/art_6/par_1/oj`, `…/reg/2016/679/oj/art_6/par_1` and
`…/reg/2016/679/oj/eng/art_6/par_1` all give the place "Article 6(1)", and
the acts `…/reg/2016/679/oj` and `…/reg/2016/679/oj/eng`: a language or a
version date after the subdivisions, or before them, stays in the act, so the
same act cited with and without `/eng` counts as two acts.

A text keeps its words exactly. `@en` is the usual language; a property most
of whose texts carry another tag, or none, gets one fact saying so
(`"lomo:legalText" has for "language" the value "fr"`, or `the texts of
"skos:note" have no language`), and a single text that differs from its
property's usual form gets its own fact (`the value "…" has the datatype
"@fr"`, `the text "…" has no language`). Queries return the texts in every
language alike. The way back reads these facts and restores each tag, which
the round trip checks.

### The questions as queries

The translator writes as queries the competency questions of LOMO's
requirements document, grouped as the document groups them (legal rules and
legal sources, prescriptive rules, constitutive rules, actions, agents and
roles, temporal specifications), and adds questions about cases. A register
gets a query only when its description has the triples the question needs:
`kinds`, `texts`, `applies` and `rules_without_conditions` are in all 132
published registers, `places` in 83, `deadlines` in 59, `obligations` in 23,
`frequencies` in 11, `sequence` in 7 and `derogations` in 2.

| Query | The question |
|---|---|
| `rules_of_act`, `places` | Which rules does an act establish, in which article and paragraph? |
| `kinds` | Which things does the description name, and of which class? |
| `obligations`, `permissions`, `prohibitions`, `rights` | Which rule has this modality, for which agent, in which role? |
| `addressers`, `addressees`, `beneficiaries` | Which agent acts in this role in which action? |
| `deadlines`, `triggers`, `frequencies` | What are the temporal specifications of an action? |
| `sequence` | Which action comes before which (`hasNext`)? |
| `derogations`, `specifications` | Which rule derogates from, or specifies, which rule? |
| `texts` | Every literal of the description, for a search |
| `rules_without_conditions` | Which rules have no conditions written for them yet? |
| `applies`, `must_perform`, `met_in_time`, `due_in_2027` | Questions about a case: see below |

### Who is bound

A case is a scenario that names parties and their types:
`acme is of the type controllers.` A rule *reaches* a party when the party
counts as the agent of the rule's bearer role in an action that the rule
produces, and the conditions of the rule hold for that party. A rule
*applies to* a party when it reaches the party and no rule that derogates
from it reaches the same party. Which role bears the action is set by the
register's fact `the bearer role is addresser.`, which can be changed to
`the bearer role is addressee.`; the answers about who is bound, and the
calendar, then follow the addressee (see
[Differences in meaning](#differences-in-meaning) for why the addresser is
the default).

A `Definition` that `defines` an agent type gives the sentence
`<party> meets the definition <definition>`, which a scenario states (a person
decides it) or a program writes as a rule, as
`other/directive_2013_34_conditions.le` does for micro-undertakings.

The specification's three examples of `derogatesFrom` are the register
`spec/derogatesfrom`; its scenarios add the actions and cases that the
examples leave out, and show who is bound in each case.

### Time

The library `temporal.le` calculates with the ISO 8601 durations of
`lomo:duration` and `lomo:frequency`. A deadline with a `temporalLabel`
counts from the event of that name in the case:

<!-- from: examples/migration/lomo/cases/probe.le lines 231-246 -->
```le
scenario case_one is, as stated in the source description:
    acme is of the type controllers.
    acme is of the type undertakings.
    tiny is of the type undertakings.
    tiny is of the type micro undertakings.
    "awareness of a personal data breach" happens to acme on 2026-03-01.
    acme performs notify the breach on 2026-03-05.
    "balance sheet date" happens to acme on 2025-12-31.
    "balance sheet date" happens to tiny on 2025-12-31.
    applies expects answers ["norm gdpr 33 applies to acme", "norm accounts 30 applies to acme", "norm micro 36 applies to tiny"].
    set_aside expects answers ["norm accounts 30 is set aside for tiny by norm micro 36"].
    must_perform expects answers ["acme must perform notify the breach by 2026-03-04 under norm gdpr 33", "acme must perform publish the statements by 2026-12-31 under norm accounts 30"].
    late_on_1_april_2026 expects answers ["acme is late with notify the breach under norm gdpr 33 on 2026-04-01"].
    permitted expects answers ["it is permitted for tiny that tiny performs skip the publication"].
    violations expects answers ["the obligation of acme that acme performs publish the statements is violated"].
    rules_without_conditions expects answers ["norm gdpr 33 has no written conditions", "norm accounts 30 has no written conditions", "norm micro 36 has no written conditions"].
```

In this case, from the register `cases/probe`, GDPR Article 33(1) gives a
deadline of `PT72H` after the awareness of a breach, and Article 30(1) of
Directive 2013/34/EU a deadline of `P12M` after the balance sheet date, from
which Article 36 exempts micro-undertakings. The register's queries answer:

- `must_perform`: "acme must perform notify the breach by 2026-03-04 under
  norm gdpr 33" and "acme must perform publish the statements by 2026-12-31
  under norm accounts 30";
- `late_on_1_april_2026`: "acme is late with notify the breach under norm
  gdpr 33 on 2026-04-01";
- `set_aside`: "norm accounts 30 is set aside for tiny by norm micro 36".

A case that gives the moment of an event, as `"awareness of a personal data
breach" happens to acme at "2026-03-01T14:30".`, gets deadlines exact to the
minute (`must_perform_by_the_moment`, `met_in_time`). A case that gives only
a date gets a deadline in hours counted in whole days, rounded up, as above:
the query `hours_as_days` lists each duration read that way. A `frequency`
gives one date for each period (`due_in_2027`), and a repeating duty has one
occurrence for each period, whose state on a given day is met, breached or
owed (`acme breached the occurrence 2 of submit the report under norm annual
report as of 2027-06-30`, in the register `cases/annual_report`). A date
without a year, such as a `temporalLabel` "30 September", has its own
sentence: `the day "30 September" in the year 2027 is 2027-09-30`.

### The text of a provision

For the published registers of `examples/`, `other/` and `cases/`, the
translator took the text of each provision from its ELI: it fetched the act
from Cellar, the Publications Office's repository, by its CELEX number, and
cut out the article, paragraph or point that the ELI names. The text is kept
in `sources/eli/`, the register points at it
(`the text of "<ELI>" is at "sources/eli/…"`), and the editor compares each
quotation of a rule (`confer "…"`) with it. This works for regulations,
directives and decisions; the ELI of a Commission proposal does not lead to
a text, so the LFDS registers have none. **File ▸ Open...** does not fetch
the texts.

## Differences in meaning

A register gives the answers that LOMO's own SPARQL queries give, but it
reads a description in five ways that the ontology does not state.

The addresser bears the action. LOMO defines no bearer of a duty: the scope
note of `hasAgentRole` asks each `Action` to identify "who performs it and in
what role", and the ontology's example of `AgentRole` gives the addresser
role to the Member States in "Member States shall report to the Commission".
The translator follows that example and takes the agent of the addresser
role as the party bound by a rule. The data does not use the roles evenly:
of the 1,843 uses of `role:ADDRESSER` and `role:ADDRESSEE` in LOMO's 63 data
files, 1,442 are `ADDRESSEE`, 1,389 of them in the files generated from the
Legislative Financial and Digital Statements (LFDS) of Commission proposals.
In those files a data-flow action has an addresser (the provider) and an
addressee (the receiver), but the action of each rule in the requirements
table usually has a single addressee role, naming the actors the provision
concerns, so with the default reading those rules bind no party. For such a
description, change the register's fact to `the bearer role is addressee.`
(see [Who is bound](#who-is-bound)).

The register reads the description as complete. RDF is open-world, while a
register answers by negation as failure: a triple that is not in the file is
false. `rules_without_conditions` lists every rule that no program has given
conditions to, and a rule that no triple says is derogated from is not set
aside. The one query of LOMO's seven that uses `FILTER NOT EXISTS`
(`lomo-requirements.rq`) reads the data in the same way.

The conditions of a rule hold until a program writes them. LOMO 1.1.0 has no
class or property for conditions (`LegalCondition` was removed in version
0.6.10), so a register treats every rule as applicable to every party of the
bearer's type, and shows `it is not the case that … has written conditions`
in each answer that depends on it, as in the example above.

`derogatesFrom` sets a rule aside. LOMO's
[issue 173](https://code.europa.eu/drpm/lomo/-/issues/173) says that
`derogatesFrom` and `specifies` are links between rules that "do not by
themselves implement defeasible override", and that any such logic "belongs
in an external reasoning layer". The library is such a layer: a rule that
derogates from another sets it aside for every party that the derogating
rule reaches. Whether the derogating rule is itself set aside is not asked,
so in a chain where C derogates from B and B from A, A is still set aside
for a party that B reaches, even when C sets B aside for that party. No
description in LOMO's data has such a chain. `specifies` has no effect on
who is bound.

Only the hierarchy of LOMO's rule classes and the inverse pairs are applied.
No other RDFS or OWL entailment is computed: a class is not inferred from
the domain or range of a property, for example. Finally, a duration in hours
after a date with no time of day is rounded up to whole days (see
[Time](#time)).

## What is not translated

No triple is left out. A property that the translator's table does not know
is kept in the general form `… has for "<property>" the value …`, so the
ledgers of the 132 published registers have no *residue*. Four of their
6,546 rows are *approximated*: three `frequency` values of the
settlement description ("Ad-hoc" twice, and a sentence) and the `P24H` of
the specification's example of `TemporalSpecification`. None is a duration
in the form of ISO 8601, so each is kept as text and no date is calculated
from it.

What the register cannot do is decide what LOMO does not say. The conditions
of a rule, a definition's meaning when the definition is only text, and what
follows a breach (LOMO does not describe sanctions) are written in Logical
English, in a program that includes the register, so that the register
stays as the translator wrote it.

## Back to LOMO

**File ▸ Export to Another System…**, then **LOMO**, writes a program as one
Turtle file. The exporter reads a program in one of two ways:

- A register, or a program that includes one: each fact in the sentences of
  `lomo.le` becomes its triple again, a name becomes its IRI or its blank
  node, and a word becomes its concept. The facts that the program adds,
  such as the exemption of Article 36 in `directive_2013_34_conditions.le`,
  become triples too.
- Any other program: each rule with a label and a provision (`rule r with
  provenance "<ELI>", confer "<words>":`) becomes a rule established in
  that ELI, with the words as its `legalText`: a `PrescriptiveRule` with its
  modality, one `Action` and the party as addresser when the rule concludes
  an obligation, a permission or a prohibition, and a `ConstitutiveRule`
  otherwise. When a rule's
  conditions require that another labelled rule's conclusion is not the
  case, the other rule is described as derogating from it. The conditions
  are not written in LOMO: the description refers to the program with
  `rdfs:seeAlso`.

The first reading is used whenever the program, or a register it includes,
has facts in the sentences that `lomo.le` declares. Exporting `gdpr_article_6_conditions.le` therefore gives back the
20 triples of the description of Article 6(1), the same graph as the source
by rdflib's isomorphism, and not descriptions of its six points.

The exporter checks the file against `shapes/lomo-shapes.ttl`, the shapes
for instance data, with the translator's own SHACL check, which runs inside
Logical English, so nothing is sent to an outside service; each validation
result is reported with the file. The check is not a general SHACL engine:
it supports what those shapes use (targets by `sh:targetClass`, with the
subclasses of the ontology, and by `sh:targetSubjectsOf`; on a property
`sh:minCount`, `sh:maxCount`, `sh:nodeKind`, `sh:datatype`,
`sh:uniqueLang`, `sh:in`, and `sh:node` with `sh:hasValue`), and reports any
other constraint as unsupported rather than skipping it. The release's other
two shapes files, `lomo-vocabularies-shapes.ttl` for the controlled
vocabularies and `iopa-shapes.ttl` for interoperability assessments, are not
applied. The exporter
refuses a program that has neither facts of `lomo.le` nor a labelled rule
with a provision, and a program in which a labelled rule cites a document
that has no web address, because LOMO names every rule by the ELI of its
provision. The refusal names the rules to change.

## How the translation was checked

A description has no cases and no engine that runs it, so the translation
was checked against LOMO's own tools, run by the reference implementations
in Python: LOMO's seven SPARQL queries (`queries/*.rq` of the LOMO
repository) by rdflib, LOMO's instance shapes (`shapes/lomo-shapes.ttl`) by
pySHACL, and graph isomorphism by rdflib. The files are the 63 data files of
the LOMO repository at release 1.1.0, the 65 Turtle examples of the
specification (each with the prefixes it uses), the four test descriptions
in `cases/` and, for SHACL, three descriptions broken on purpose. All runs
are of 8 December 2026, except the export of other programs (26 November
2026).

| Check | Files | Result |
|---|---|---|
| The seven SPARQL queries on the RDF (rdflib), and the same tables rebuilt from the register | 132 | the same rows in every file: 1,978 rows |
| LOMO's instance shapes: the translator's own SHACL check against pySHACL | 135 | the same 166 validation results, file by file. The 63 data files conform; 34 of the 65 specification examples do not, being abbreviated (no label, provision, action or agent role) |
| The way back: each register written as Turtle, compared with its source by rdflib's graph isomorphism, blank nodes and language tags included | 132 | the same graph in every file: 30,126 triples |
| The way back for other programs: LE2's examples that cite provisions, and the LegalRuleML twins | 99 programs | 93 exported as conforming descriptions (10,894 triples); 6 refused, each because a rule cites a document that has no web address |
| The scenarios of the registers | the 88 registers that have one (the other 44, all specification examples, lack the triples that the three questions need) | all 246 expected answers reproduced |

The seven SPARQL queries are the tables of LOMO's own documents, not
competency questions, so each is compared with a table that the check
rebuilds from the register's sentences, row by row:

| LOMO query | One row per | Rows | Rebuilt from the register's sentences |
|---|---|---|---|
| `lomo-requirements.rq` | legal rule: label, description, ELIs, actors, processes, categories | 803 | `is a legal rule`, `has the label`, `is established in`, `produces`, `has the agent role`, `is for the agent`, `involves the process`, `has the digital dimension` |
| `lomo-data-flows.rq` | action with a result: type of data, ELIs, provider, receiver, trigger, frequency | 372 | `has the result`, `has the role addresser` / `addressee`, `has the time specification`, `has the function trigger` / `deadline`, `has the frequency` |
| `lomo-data.rq` | dataset: title, ELIs, standards | 302 | `is a dataset`, `has the title`, `is established in`, `conforms to` |
| `lomo-assessment.rq` | assessment statement: type, policy, interpretation, judgement | 201 | `is an assessment`, `results in`, `has the statement type`, `has the interpretation`, `has the judgement`, `cites`, and the general form for `dcterms:type` and `cav:` properties |
| `lomo-assessment-table.rq` | row of an assessment table: label, caption, measures, barriers | 131 | `is an assessment`, `results in`, `has the judgement`, `has the description`, `concerns the service`, `has the title` |
| `lomo-dps.rq` | public service: title, description, ELIs, solutions | 90 | `is a public service`, `has the title`, `has the description`, `is established in`, `cites` |
| `lomo-digital-solutions.rq` | software: title, publisher, ELIs, capabilities | 79 | `is a software`, `has the title`, `is published by`, `is established in`, `has the capability` |

To compare a description of your own, open it (or build it with `build.pl`,
as in [Try it](#try-it)), install the Python judges once with
`migration/lomo/oracle/setup.sh`, and run from the root of LE2, with the
paths of your Turtle file and its register:

```
./myswipl.sh -q -g "use_module(migration/lomo/lomo_gate), gate_file('my.ttl', 'my.le', file(_, Qs)), forall(member(query(Q, NJ, NO, M, E), Qs), (length(M, LM), length(E, LE), format('~w: rdflib ~w rows, register ~w; ~w missing, ~w extra~n', [Q, NJ, NO, LM, LE])))" -t halt
```

It prints one line per query, such as `lomo-requirements: rdflib 1 rows,
register 1; 0 missing, 0 extra` for the example above.

The expected answers of the registers' scenarios are rdflib's answers to
three questions (scenario `description`), the due dates of 2027 from a
calendar written in Python for the 11 data files whose deadlines have a
value (scenario `calendar`), and, for the specification's time and
derogation examples and the test descriptions, answers worked out by hand
before the run. The three conditions programs pass their own 14 expected
answers, and each of their quotations agrees with the text of its provision.

### What the checks found in LOMO's material

- Directive 2013/34/EU has no Article 1a. The specification's example of
  `derogatesFrom` cites it; the exemption of micro-undertakings is
  Article 36(1)(d).
- The specification's example of `TemporalSpecification` writes 24 hours as
  `P24H`; ISO 8601 writes `PT24H`.
- The description of Directive 2013/34/EU in the LOMO repository gives the
  thresholds of 2013 for micro-undertakings (EUR 350 000 and 700 000), which
  Delegated Directive (EU) 2023/2775 raised to EUR 450 000 and 900 000.
- The settlement description gives three `frequency` values that are not
  durations ("Ad-hoc" twice, and a sentence), where LOMO's range is
  `xsd:duration`.

The translator's files, how to run the checks and the record of its
development are in [`migration/lomo/README.md`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/lomo/README.md).

## The published twins

`examples/migration/lomo/` holds 132 registers, each with its ledger and its
Turtle file in `sources/`:

| Folder | Registers | Source |
|---|---|---|
| `examples/` | 10 | `data/examples/batch_1/` of the LOMO repository: example descriptions, one provision each |
| `other/` | 7 | `data/other/`: pilot descriptions of whole acts (financial reporting, settlement finality, vehicle registration, anti-dumping duties, the Cybersecurity Act 2 proposal, environmental assessments) |
| `lfds/` | 46 | `data/lfds/ttl/`: generated from the Legislative Financial and Digital Statements of Commission proposals of 2025 and 2026 |
| `spec/` | 65 | the Turtle examples of the specification page |
| `cases/` | 4 | descriptions written for the tests: GDPR Article 6(1), the probe (GDPR Article 33 and Directive 2013/34/EU Articles 30 and 36), an annual report, time links that their dates contradict |

Three programs write the conditions of rules beside the registers:
`cases/gdpr_article_6_conditions.le`, `cases/gdpr_article_33_conditions.le`
(the exception "unless the personal data breach is unlikely to result in a
risk", and the duty to give reasons for a late notification) and
`other/directive_2013_34_conditions.le` (the size criteria of Article 3,
Article 30, the exemption of Article 36(1)(d) and its limits in Articles
36(7) and 40). A coding assistant wrote them from the texts of the
provisions, following `CONDITIONS_GUIDE.md`; the repository records no
review of them by a lawyer.

The registers of `examples/`, `other/`, `lfds/` and `spec/` are changed
copies of LOMO's data, under CC BY 4.0, (c) European Union, as
`examples/migration/lomo/NOTICE.txt` states. The descriptions of `cases/`,
their registers, the conditions programs and the library are under
Apache-2.0.

LPS2 has the same duties through time: the translator also writes a case of
a register as a program in Logical English for LPS, in which a duty opens
when its trigger happens, closes when the action is done in time, and is
breached when its due time passes; five such programs, with their README,
are in
[LPS2's `examples/migration/lomo/`](https://lps2.logicalcontracts.com/ide?example=migration/lomo/probe_to_1_april_2026.le).

## See also

- LOMO: the specification, <https://drpm.pages.code.europa.eu/lomo/latest/>; the
  repository, with the data, queries and shapes,
  <https://code.europa.eu/drpm/lomo>; the dataset at EU Vocabularies,
  <https://op.europa.eu/en/web/eu-vocabularies/dataset/-/resource?uri=http://publications.europa.eu/resource/dataset/lomo>
- [Other systems: importing and exporting](index.md), and [the gallery](gallery.md) of all the translators
- [LegalRuleML and Logical English](legalruleml.md), whose deontic library `deontic.le` the registers include
- [The language reference](../reference/language.md), for templates, scenarios and `only if`
