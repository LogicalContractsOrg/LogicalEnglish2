# LegalRuleML and Logical English

*Kind: migration guide · Audience: authors and implementers of LegalRuleML · Status: current (checked 2026-12-08)*

This guide is for readers of the OASIS LegalRuleML Core Specification 1.0 who
want to know what a LegalRuleML document becomes in Logical English (LE). It
assumes the specification, RuleML and defeasible deontic logic, and explains
the Logical English side. The translator reads a document in the compact or
the normalized serialisation and writes a *twin* (see [the ideas you will
meet](index.md#the-ideas-you-will-meet)): each `lrml:PrescriptiveStatement`
becomes rules that conclude obligations, permissions and prohibitions,
defeasibility becomes explicit conditions, and legal sources become the
provenance of the rules. The way back writes a Logical English program as a
LegalRuleML document in the compact serialisation. Where the twin's reading
departs from defeasible logic is stated in
[Differences in meaning](#differences-in-meaning).

## At a glance

| | |
|---|---|
| Reads | `.lrml` files, and `.xml` files whose root element is `lrml:LegalRuleML`; compact or normalized serialisation |
| Writes | A Logical English program, with the deontic library `deontic.le` beside it, its ledger, and the document in `sources/`. The other way: one LegalRuleML document, compact serialisation |
| Needs | Nothing outside Logical English to open or export a document. To compute expected answers: Java and SPINdle 2.2.4 |
| Checked against | SPINdle 2.2.4, a defeasible deontic logic reasoner by Ho-Pun Lam and Guido Governatori |
| Result | All 68 expected answers of the seven twins of the specification's examples that have scenarios agree with SPINdle (7 December 2026). The exported document of the small example is valid against the specification's compact XSD schema |
| Twins | `examples/migration/legalruleml/`: twelve of the specification's fifteen examples, and the small example below |
| Licence of the twins | The examples keep OASIS's copyright and Notices section; the twins carry that notice. The small example is Apache-2.0 |

## A small example

The specification's examples are too long to print here, so this example is
a miniature of its example ex5: the prohibition of section 29(1) of
Australia's National Consumer Credit Protection Act 2009, the permission of
a licensee that overrides it, and the legal source of both, without the
penalties. Each `ruleml:Rel` carries its wording as its text, and each
`ruleml:Var` a type:

<!-- from: examples/migration/legalruleml/miniature/sources/section29.lrml -->
```xml
<?xml version="1.0"?>
<!-- Section 29 of the National Consumer Credit Protection Act 2009 (Cth), in miniature,
     after the specification's example ex5. Written for the LE2 guide; Apache-2.0. -->
<lrml:LegalRuleML xmlns:lrml="http://docs.oasis-open.org/legalruleml/ns/v1.0/"
    xmlns:ruleml="http://ruleml.org/spec" xmlns="http://example.org/section29#">
  <lrml:LegalSources>
    <lrml:LegalSource key="ls1" sameAs="http://www.comlaw.gov.au/Details/C2009A00134/Html/Text#param43"/>
  </lrml:LegalSources>
  <lrml:Associations>
    <lrml:Association key="asc1">
      <lrml:appliesSource keyref="#ls1"/>
      <lrml:toTarget keyref="#ps1"/>
      <lrml:toTarget keyref="#ps2"/>
    </lrml:Association>
  </lrml:Associations>
  <lrml:Statements key="s29">
    <lrml:PrescriptiveStatement key="ps1">
      <ruleml:Rule closure="universal">
        <lrml:Paraphrase>A person must not engage in a credit activity.</lrml:Paraphrase>
        <lrml:hasStrength><lrml:DefeasibleStrength/></lrml:hasStrength>
        <ruleml:if>
          <ruleml:Atom>
            <ruleml:Rel iri=":person">is a person</ruleml:Rel>
            <ruleml:Var type=":Person">X</ruleml:Var>
          </ruleml:Atom>
        </ruleml:if>
        <ruleml:then>
          <lrml:Prohibition>
            <ruleml:Atom>
              <ruleml:Rel iri=":engageCreditActivity">engages in a credit activity</ruleml:Rel>
              <ruleml:Var type=":Person">X</ruleml:Var>
            </ruleml:Atom>
          </lrml:Prohibition>
        </ruleml:then>
      </ruleml:Rule>
    </lrml:PrescriptiveStatement>
    <lrml:PrescriptiveStatement key="ps2">
      <ruleml:Rule closure="universal">
        <lrml:Paraphrase>A person who holds a licence may engage in a credit activity.</lrml:Paraphrase>
        <lrml:hasStrength><lrml:DefeasibleStrength/></lrml:hasStrength>
        <ruleml:if>
          <ruleml:Atom>
            <ruleml:Rel iri=":hasLicence">holds a credit licence</ruleml:Rel>
            <ruleml:Var type=":Person">X</ruleml:Var>
          </ruleml:Atom>
        </ruleml:if>
        <ruleml:then>
          <lrml:Permission>
            <ruleml:Atom>
              <ruleml:Rel iri=":engageCreditActivity">engages in a credit activity</ruleml:Rel>
              <ruleml:Var type=":Person">X</ruleml:Var>
            </ruleml:Atom>
          </lrml:Permission>
        </ruleml:then>
      </ruleml:Rule>
    </lrml:PrescriptiveStatement>
    <lrml:OverrideStatement>
      <lrml:Override over="#ps2" under="#ps1"/>
    </lrml:OverrideStatement>
  </lrml:Statements>
</lrml:LegalRuleML>
```

The translator wrote the following twin (header comment and disclaimer
omitted). The two scenarios were written for this example, and the answers
they expect are SPINdle's (see
[How the translation was checked](#how-the-translation-was-checked)):

<!-- from: examples/migration/legalruleml/miniature/section29.le lines 16-72 -->
```le
the target language is: prolog.

the knowledge base section29 includes these resources:
    deontic.

the templates are:
    *a person* engages in a credit activity.
    *a person* holds a credit licence; scenario element.
    *a person* is a person; scenario element.

the knowledge base section29 includes:

the text of the source document is at "sources/section29.lrml".

ls1 is published at "http://www.comlaw.gov.au/Details/C2009A00134/Html/Text#param43".

rule ps1 with provenance ls1 at param43,
        because "A person must not engage in a credit activity.":
it is forbidden for a party that the party engages in a credit activity if
    the party is a person
    and it is not the case that the party holds a credit licence.

rule ps2 with provenance ls1 at param43,
        because "A person who holds a licence may engage in a credit activity.":
it is permitted for a party that the party engages in a credit activity if
    the party holds a credit licence.

scenario unlicensed is:
    % Alice engages in a credit activity without a licence.
    alice is a person.
    alice engages in a credit activity.
    prohibitions expects answers ["it is forbidden for alice that alice engages in a credit activity"].
    permissions expects answers [].
    violated_prohibitions expects answers ["the prohibition of alice that alice engages in a credit activity is violated"].
    breaches expects answers ["alice is in breach"].

scenario licensed is:
    % Bob holds a licence: the permission overrides the prohibition.
    bob is a person.
    bob engages in a credit activity.
    bob holds a credit licence.
    prohibitions expects answers [].
    permissions expects answers ["it is permitted for bob that bob engages in a credit activity"].
    violated_prohibitions expects answers [].
    breaches expects answers [].

query prohibitions is:
    it is forbidden for which party that which sentence.

query permissions is:
    it is permitted for which party that which sentence.

query violated_prohibitions is:
    the prohibition of which party that which sentence is violated.

query breaches is:
    which party is in breach.
```

The program has two headers. The first, *includes these resources*, brings
in the deontic library. The second, *includes:*, opens the program itself:
two sentences about documents (where the LegalRuleML file is, and where
`ls1` is published), then the rules, the scenarios and the queries.

The query `violated_prohibitions` in the scenario `unlicensed` gives one
answer, *the prohibition of alice that alice engages in a credit activity is
violated*. Its explanation, which the editor shows as a tree that opens one
level at a time, reads as follows in outline:

```
the prohibition of alice that alice engages in a credit activity is violated   (deontic library)
    it is forbidden for alice that alice engages in a credit activity                  (rule ps1, source ls1)
        alice is a person
        it is not the case that alice holds a credit licence
            alice holds a credit licence: not proved
    alice engages in a credit activity
```

In the scenario `licensed` the same query has no answer, and `permissions`
gives *it is permitted for bob that bob engages in a credit activity*.

Each part of the document has a counterpart in the twin:

- Each `lrml:PrescriptiveStatement` became a rule labelled with its key,
  which concludes a sentence of the deontic library: *it is forbidden
  for a party that …* for `lrml:Prohibition`, *it is permitted for a party
  that …* for `lrml:Permission`.
- The `lrml:Override` of ps1 by ps2 became the last condition of ps1, an
  *exception*: the prohibition holds only where ps2's condition does not.
  See [Defeasibility](#defeasibility).
- Each `ruleml:Rel` became a *template*, a sentence pattern with a place for
  each argument (see the [glossary](../reference/glossary.md)). The text of
  the `ruleml:Rel` gave the words, and the `type` of the `ruleml:Var` gave
  the place, `*a person*`. The mark `scenario element` says that the
  relation is an input: only a scenario states it, and the proof is as
  usual, so an unstated instance is false. The verifier then does not warn
  that no rule defines it.
- The `lrml:Association` of `ls1` with both statements became `with
  provenance ls1` on both rules, and the explanation names the source beside
  the rule. Each `lrml:Paraphrase` became a comment above its rule.
- The translator wrote one query for each kind of conclusion of the deontic
  library that the twin can draw.
- The ledger (`section29.ledger.md`) marks all seven elements of the
  document *encoded*.

## Try it

On the hosted service the translators are available to every signed-in
visitor. To open a LegalRuleML document of your own:

1. Select **File ▸ Open…** (or **File ▸ Import from Another System…**).
2. Choose the `.lrml` file, or an `.xml` file whose root element is
   `lrml:LegalRuleML`.
3. Read the note that opens with the twin. It counts the elements of the
   ledger by verdict.
4. Add a scenario with the facts of a case, before the queries, in the
   form of the small example:

   ```le
   scenario carol is:
       carol is a person.
       carol engages in a credit activity.
   ```

5. Choose the scenario and a query, such as `prohibitions`, and click
   **Query**.
6. Click an answer to open its explanation.
7. Select **File ▸ Show the Original…** to see the document beside the twin,
   or **File ▸ Show the Ledger…** to see what became of each element.

To try the example above instead, open
[the miniature](https://le2.logicalcontracts.com/editor/index.html?example=migration/legalruleml/miniature/section29&scenario=unlicensed&query=violated_prohibitions)
and follow steps 5 to 7. The LPS2 IDE opens the same files with its own
**File ▸ Open…**. If you open one of the specification's examples, you get
its twin, with the same wording and the same scenarios.

To run the miniature's scenarios on your own computer, from an LE2 checkout:

```sh
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/legalruleml/miniature/section29.le', R), print_test_result(R), halt."
```

The editor does not compute SPINdle's answers for a scenario that you add.
To compare your own scenario with SPINdle, write its theory and run SPINdle
on it, as [How the translation was checked](#how-the-translation-was-checked)
shows for the miniature.

## How LegalRuleML maps to Logical English

The table follows the elements of the specification.

| LegalRuleML | Logical English | Note |
|---|---|---|
| `lrml:Statements` | the rules and facts of one program | A block named `scenario-<name>`, as the exporter writes it, becomes a scenario |
| `lrml:ConstitutiveStatement` | a rule labelled with the statement's key: `rule cs1:` | |
| `lrml:PrescriptiveStatement` with `lrml:Obligation`, `lrml:Permission`, `lrml:Prohibition` | a rule that concludes *it is obligatory / permitted / forbidden for a party that a sentence* | The party is the `lrml:Bearer`; without a bearer, the first argument of the sentence |
| `lrml:Right` | *it is permitted for a party that a sentence* | The correlative duties of other parties are not written |
| `lrml:FactualStatement` | a fact | |
| `lrml:SuborderList` | one rule for each element, labelled `<key>_1`, `<key>_2`, …; each element after the first has, as conditions, the violation of every element before it | See [Penalties and reparations](#penalties-and-reparations) |
| `lrml:PenaltyStatement`, `lrml:ReparationStatement` with `lrml:Reparation` | rules that conclude the penalty's obligations from a violation of the statement that the reparation names | |
| `lrml:Violation`, `lrml:Compliance` of a statement, in a condition | *the obligation (prohibition) of a party that a sentence is violated*, *a party complies with the obligation that a sentence* | Templates of the deontic library |
| `lrml:hasStrength`: `lrml:StrictStrength`, `lrml:DefeasibleStrength`, `lrml:Defeater` | exceptions on the rules that a defeasible rule or a defeater attacks | See [Defeasibility](#defeasibility) |
| `lrml:OverrideStatement`, `lrml:Override` | an exception on the `under` rule: the `over` rule's conditions do not hold | |
| `lrml:LegalSources`, `lrml:LegalSource` | a document: `ls1 is published at "http://…"` | |
| `lrml:LegalReferences`, `lrml:LegalReference` | a document named by `refersTo`, published at its `refID` | `refIDSystemName` and `refIDSystemSource` are not kept |
| `lrml:Association`, `lrml:Context` with `lrml:appliesSource` | `with provenance ls1` on the rules of its targets | An association with an atom or a deontic formula inside a rule is not kept. The anchor of the source's IRI is the place in the document (`with provenance ls1 at param43`) |
| `lrml:TemporalCharacteristics` | conditions on *the relevant date*: on or after the start, before the end | A scenario states the relevant date |
| `lrml:Alternatives` | each alternative's rules have the condition `the interpretation adopted is <alternative>` | A scenario says which interpretation it adopts |
| `lrml:Paraphrase` | a comment above the rule | |
| `lrml:Authority`, `lrml:Jurisdiction` | a comment in the header of the twin | |
| `ruleml:Rel` | a template | See [Names](#names) |
| `ruleml:Var`, `ruleml:Ind` | a variable (*a person*, *the party*); a name (`alice`) | |
| `ruleml:And`, `ruleml:Or` | `and`, `or` | An `or` line indented under a condition is an alternative to that condition alone |
| `ruleml:Naf` | `it is not the case that` | |
| `ruleml:Neg` of a relation that a rule concludes | a relation of its own, with a negative wording: `*a thing* is not a rel3` | |
| `ruleml:Neg` of a fact of the case | `it is not the case that` | See [Differences in meaning](#differences-in-meaning) |

### Penalties and reparations

In ex5, the penalty `pen2` is a suborder list of three obligations, and a
reparation applies it to violations of ps1. The twin writes one rule for each
element. An element holds when every element before it, starting with the
violated prohibition itself, has been violated, so the conditions accumulate
along the list. The second element:

<!-- from: examples/migration/legalruleml/ex5_section29new/ex5_section29new.le lines 50-53 -->
```le
rule reparation_1_2:
it is obligatory for a party that the party is imprisoned for 2 years if
    the prohibition of the party that the party engages in a credit activity is violated
    and the obligation of the party that the party pays 200 penalty units is violated.
```

The deontic library says when a statement is violated: an obligation when
its sentence is not the case, a prohibition when its sentence is the case. A
party is in breach when one of its obligations or prohibitions is violated.
The library is also in LE2's `lib/` folder, and any program can include it
([shipped libraries](../reference/language.md#142-shipped-libraries-lib)).

### Defeasibility

Logical English has no priority between rules, so the translator writes
defeat as conditions on the rule that is defeated. A defeasible rule that an
`lrml:Override` puts under another, or that a non-strict rule attacks with a
conflicting conclusion and no override between the two, gets one exception
for each attacker: `it is not the case that` followed by the attacker's
conditions. Conflicting conclusions are a prohibition and a permission of
the same sentence, an obligation and a prohibition of it, or a relation and
its `ruleml:Neg`. A strict rule is never attacked. Where the document does
not give a rule's strength, the translator makes it defeasible if an
`lrml:Override` names it and strict otherwise; that default is the
translator's, not the specification's.

When the attacker is about named individuals, as in the specification's
schematic examples, its conditions are written once, as a rule that concludes
*the statement <key> applies*, and each rule that it defeats has the negation
of that sentence. In ex3, ps2 overrides ps1. ps2's conclusion is a suborder
list of two elements, so it is two rules, `ps2_1` and `ps2_2`, and ps1 has
two exceptions. In the conditions, the indented `or` line is an alternative
to the line above it only: *rel2 is obliged or rel2 is permitted*.

<!-- from: examples/migration/legalruleml/ex3_deontic/ex3_deontic.le lines 54-68 -->
```le
rule ps1:
it is forbidden for y that x is not a rel3 if
    ps0 is violated
    and it is permitted for y that x is a rel1
    and it is obligatory for y that x is a rel2
        or it is permitted for y that x is a rel2
    and it is not the case that ps2_1 applies
    and it is not the case that ps2_2 applies.

% when ps2_1 applies, the rules it overrides or attacks do not
ps2_1 applies if
    ps0 is violated
    and it is permitted for y that x is a rel1
    and it is obligatory for y that x is a rel2
        or it is permitted for y that x is a rel2.
```

An `lrml:Defeater` concludes nothing of its own, so it is only such a
sentence, *the statement cs2 applies if …*, negated in each rule that it
attacks. An attacker about variables, such as the tiers of damages in ex12
(17 USC 504), keeps its conditions inside the exception, as in the small
example.

### Names

The words of a template come, in this order, from a wording recorded with
the twin by its reviewer (for the specification's examples, whose relation
names are not English), from the text of the `ruleml:Rel` element, or from
its IRI. A text with `*` places, such as `*a person* holds a credit licence`,
is kept as the template; other words follow the first argument, as in the
small example. A wording made from an IRI, such as
`engageCreditActivity` → `*a thing* engages credit activity`, is marked
*approximated* in the ledger, and is worth rewording in the twin. The type of
a place comes from the `type` of a `ruleml:Var`, from an informative
variable name, or from the values, and is *a thing* otherwise. A
`ruleml:Ind` named like a variable, such as `X`, is written in lower case,
`x`, because Logical English reads a capital letter as a variable.

## Differences in meaning

The twin follows one reading of the document, and so does the theory that
the translator gives SPINdle. Where the specification leaves a choice open,
the choice below is the translator's.

**Team defeat.** In defeasible logic, an attacker of a rule is beaten by any
superior rule for the same conclusion, not only by the rule it attacks. The
twin's exception names the attacker's conditions and nothing else, so a rule
that defeasible logic lets conclude through another rule's priority does not
conclude in the twin. The smallest case has four rules: r1 and r3 conclude
that a person is eligible, r2 and r4 that the person is not, r1 overrides r2
and r3 overrides r4, and nothing orders r1 against r4 or r3 against r2.
The translator writes them so:

<!-- from: migration/legalruleml/test/team_defeat/team_defeat.le lines 33-53 -->
```le
rule r1:
a person is eligible if
    the person has applied
    and it is not the case that the person lives abroad.

rule r2:
a person is not eligible if
    the person is in debt
    and it is not the case that the person has applied
    and it is not the case that the person suffers hardship.

rule r3:
a person is eligible if
    the person suffers hardship
    and it is not the case that the person is in debt.

rule r4:
a person is not eligible if
    the person lives abroad
    and it is not the case that the person has applied
    and it is not the case that the person suffers hardship.
```

When all four conditions hold, SPINdle proves *eligible* (+∂), because each
attacker is beaten by some rule for *eligible*; the twin concludes neither
*eligible* nor *not eligible*. The document, the twin and SPINdle's theory
are in `migration/legalruleml/test/team_defeat/`, and the translator's tests
check this difference. The ledger marks an `lrml:Override` *approximated*
when the document has this shape, a rule attacked by a rule that a third
rule overrides, and *encoded* otherwise. None of the specification's
examples, and not the small example, has this shape.

**Other parts of defeasible logic.** An attacker counts in the twin only when
its conditions are proved, and those conditions are themselves translated
with their own exceptions, so an attacker whose body is only ambiguous does
not count: this is ambiguity blocking, which is also SPINdle's default, and
the two agreed on a test of it. A chain of priorities in which the top rule
concludes the same sentence as the bottom one gives the same conclusion in
both, through the top rule. A superior defeater does not rescue another
rule in either: SPINdle 2.2.4 did not prove the conclusion in that case, and
neither does the twin.

**Cycles.** A cycle of defeats, a rule that defeats a rule that defeats it
back, is a cycle through negation in the twin. The verifier warns about such
a program, and its answers can depend on the engine (see
[s(CASP)](../reference/scasp.md#1-choosing-the-engine)). The twin of ex3 has
such a cycle, and its ledger says so.

**The closed world of a case.** A fact that a scenario does not state is
false, so `ruleml:Neg` of an unstated fact holds, and an obligation is
violated when its sentence is not stated. The specification describes a
violation as the opposite of the content, `-A`; a reader that takes
`ruleml:Neg` as strong negation needs a proof of `-A`, and finds no
violation where the twin finds one. The theory given to SPINdle makes the
same closed-world choice as the twin, so the check does not show this
difference.

**An override between rules whose conclusions do not conflict** (in ex12,
alternative penalties) is read as "the `under` rule does not apply when the
`over` rule does". A priority has no effect without a conflict; the
translator and the theory given to SPINdle both take the reading above.

**No time.** The twin reads the document as it applies to one case:
whether a party is obliged, and whether the obligation is violated, in that
case. An obligation complied with later, or a deadline, is not part of this
reading. `lrml:TemporalCharacteristics` select the rules in force on the
relevant date, and nothing more.

## What is not translated

No element of the published twins is left as a *residue block*. The
ledgers' residue entries, 43 in all, record references to keys that the
documents do not define, and the twin leaves those references out: an
`lrml:Association` or `lrml:Context` whose target is missing (35), an
`lrml:Override` or `lrml:Reparation` that names a missing rule, penalty or
statement (5), and three parts that depend on such a reference. Most of
these are in ex10 and ex12. ex12's contexts, for instance, name rule keys
(`rule2`, `rule1-tblock1`) that ex12 does not define, so its temporal
characteristics and strengths apply to nothing.

Other elements are translated with a change, which the ledger marks
*approximated* and explains:

- a relation worded from its IRI (25 in the published twins);
- the `lrml:Association` of an atom or a deontic formula inside a rule,
  which is not kept, because Logical English cites a source for a whole rule
  (9);
- an `lrml:Association` whose targets the document does not define, which
  an `lrml:Context` applies: its source goes to the rules of the Context's
  scope, as in ex5, where `ps1` cites `ls1 at param43` (4);
- a source that an `lrml:Association` names and the document does not list (6);
- an `lrml:Violation` of a statement that the document does not contain,
  such as ex3's `ps0`, which becomes a fact for the scenarios to state (3);
- an `lrml:Override` in the team-defeat shape of the previous section (none
  in the published twins).

Documents that hold only metadata, such as the specification's ex4, ex6 and
ex7, are read, and give no rules.

A document has no queries and no expected answers. The twin of a document of
your own therefore has the translator's queries and no scenarios, unless the
document has `scenario-<name>` blocks of facts, as an exported program does;
those become scenarios without expected answers.

## Back to LegalRuleML

In the LE editor, **File ▸ Export to Another System…** writes the program as
a LegalRuleML document in the compact serialisation. In the LPS2 IDE the same
exporter is under **Misc ▸ Export to another system…**. The document opens
in a window with the exporter's notes, and the **Copy** and **Save…**
buttons.

Each relation becomes a `ruleml:Rel` whose IRI is `le:` and the relation's
name, and whose text is the Logical English template, so the wording comes
back when the document is opened again. The prefixes `le:`, `pred:`, `func:`
and `rdf:` are declared both as `lrml:Prefix` elements and as XML
namespaces. A rule becomes an `lrml:ConstitutiveStatement`, or an
`lrml:PrescriptiveStatement` when it concludes an obligation, a permission or
a prohibition of the deontic library. Its `lrml:Paraphrase` is the rule's own
Logical English sentence, not a paraphrase written for people. This is the
statement that the exporter writes for rule ps1 of the small example:

<!-- from: examples/migration/legalruleml/miniature/exported/section29.lrml lines 43-76 -->
```xml
    <lrml:PrescriptiveStatement key="ps1">
      <ruleml:Rule key=":rule-ps1" closure="universal">
	<lrml:Paraphrase>it is forbidden for a party that the party engages in a credit activity if the party is a person and it is not the case that the party holds a credit licence.</lrml:Paraphrase>
	<lrml:hasStrength>
	  <lrml:StrictStrength/>
	</lrml:hasStrength>
	<ruleml:if>
	  <ruleml:And>
	    <ruleml:Atom>
	      <ruleml:Rel iri="le:is_a_person">*a person* is a person</ruleml:Rel>
	      <ruleml:Var>X1</ruleml:Var>
	    </ruleml:Atom>
	    <ruleml:Naf>
	      <ruleml:Atom>
		<ruleml:Rel iri="le:holds_a_credit_licence">*a person* holds a credit licence</ruleml:Rel>
		<ruleml:Var>X1</ruleml:Var>
	      </ruleml:Atom>
	    </ruleml:Naf>
	  </ruleml:And>
	</ruleml:if>
	<ruleml:then>
	  <lrml:Prohibition>
	    <ruleml:slot>
	      <lrml:Bearer/>
	      <ruleml:Var>X1</ruleml:Var>
	    </ruleml:slot>
	    <ruleml:Atom>
	      <ruleml:Rel iri="le:engages_in_a_credit_activity">*a person* engages in a credit activity</ruleml:Rel>
	      <ruleml:Var>X1</ruleml:Var>
	    </ruleml:Atom>
	  </lrml:Prohibition>
	</ruleml:then>
      </ruleml:Rule>
    </lrml:PrescriptiveStatement>
```

The `lrml:Override` of the original does not come back. In the twin it had
become an exception, and the exporter writes that exception as a
`ruleml:Naf` in a strict rule. The exported theory is therefore not the
original: a defeasible logic reasoner sees a strict rule that nothing can
defeat, with a negation as failure in its body, which SPINdle's own format
does not have. Exported rules are strict, except where the twin has the
named form of [Defeasibility](#defeasibility), *the statement <key>
applies*: that form goes back as an `lrml:Override` between defeasible
rules, a defeater as an `lrml:Defeater` statement that concludes the
opposite of what it attacks, and two statements that defeat each other as a
conflict with no override.

The rest of the mapping, in this direction:

- `and`, `or` and `it is not the case that` become `ruleml:And`, `ruleml:Or`
  and `ruleml:Naf`. A negation that introduces its own variable becomes a
  `ruleml:Naf` of a `ruleml:Exists` that declares it, because the variables
  of a rule are universal over the whole rule, and a bare `Naf` would mean
  "for some value, not". Logical English's `otherwise` (a further
  alternative, used only when the ones before it fail) goes out as
  `Or(A, And(Naf(A), B))`.
- Comparisons and arithmetic become built-ins of the Rule Interchange Format
  (RIF), such as `pred:numeric-less-than` and `func:numeric-add`; `is a`
  becomes `rdf:type`, a list a `ruleml:Plex`, and a sentence used as a value
  a `ruleml:Reify`.
- A rule's label becomes the statement's key, and the source it cites an
  `lrml:LegalSource` with an `lrml:Association`.
- The facts of each scenario become an `lrml:Statements` block named
  `scenario-<name>`. Queries and expected answers are not exported, and a
  note says so, in the window and as an `lrml:Comment`.

Other notes report what changes meaning only for a case that does not state
something. A judged or assumable template (one whose unstated instances
Logical English leaves open, as a question for a person or an assumption)
reads as false to a LegalRuleML reader.

**Validity.** The exported document of the small example is valid against
the specification's compact XSD schema (`lrml-compact.xsd` with its RuleML
schema, checked on 8 December 2026). Two constructs still make an export
invalid. The first is a sentence used as a value, such as the sentence
inside *the prohibition of a party that … is violated* in a condition: the
exporter writes it as a `ruleml:Reify`, which the compact schema does not
allow. The second is an obligation, permission or prohibition stated as a
fact. The exports of the twins of ex3, ex5 and ex12 have the first, and that
of ex3 also the second, so they are not valid.

**Refusals.** If the program uses something that LegalRuleML cannot state,
the exporter writes nothing, and a window titled *Not translated to
LegalRuleML …* lists each problem with its line (see
[When an export is refused](index.md#when-an-export-is-refused)). The button
**Write anyway, with residues** then writes the parts that can be
translated, and adds the others at the end as comments. The constructs
refused are aggregates (`the sum of each …`), universals (`for all cases in
which …`), decision tables, `according to` (proof from one source's
evidence), templates answered by a service, values with parts, integrity
constraints, `prolog` goals and the built-ins for dates and lists.

**Programs in Logical English for LPS** are exported as norms. A reactive
rule such as *if a payer owes an amount then the payer pays the amount*
becomes an `lrml:Obligation` of the payer, a constraint on an action a
prohibition of that action, a causal law a constitutive rule from the event
to its effect, and the initial state facts. LegalRuleML says when a norm is
in force but has no events, so the times at which each norm holds are not
kept, and a note says so.

## How the translation was checked

LegalRuleML has no engine and its examples have no tests, so the scenarios of
the twins were written for them, from the examples' paraphrases and the law
they encode, by a coding assistant (Claude, in Claude Code) in September
2026. The answers they expect come from SPINdle 2.2.4, which the
specification's acknowledgements mention ("NICTA that provides SPINdle engine
for testing LegalRuleML"). SPINdle reads its own format, DFL, not
LegalRuleML, so the translator writes the document and each scenario's
facts as a theory, grounded over the scenario's individuals. A prohibition of
p is `[OBL] -p`, a permission `[PER] p`, the two modes are declared in
conflict, and an `lrml:Override` is a superiority. This is the theory for
the scenario `licensed` of the small example:

<!-- from: examples/migration/legalruleml/miniature/spindle/licensed.dfl -->
```
OBL != PER
PER != OBL

>> p_person_0__c0
>> p_engage_credit_activity_1__c0
>> p_has_licence_2__c0

r0: le_nothing => le_nothing_follows
r1_ps1: p_person_0__c0 => [OBL] -o_engage_credit_activity_1__c0_c0
r2_ps2: p_has_licence_2__c0 => [PER] o_engage_credit_activity_1__c0_c0
v1: [OBL] -o_engage_credit_activity_1__c0_c0, p_engage_credit_activity_1__c0 -> v_prohibition_pos_engage_credit_activity_1__c0_c0
r2_ps2 > r1_ps1
```

Each literal is ground and propositional: `p_` is a relation of the case,
`o_` the content of a deontic literal, `v_` a violation, and `c0` the
scenario's first individual (here `bob`). `r0` is there because SPINdle
2.2.4 did not accept a theory of facts alone, and `v1` is the violation rule
of the deontic library. SPINdle proves `+d [PER] o_engage_credit_activity…`
and not the obligation or the violation, which are the scenario's expected
answers. To write this theory and run SPINdle on it, from an LE2 checkout
with Java:

```sh
migration/legalruleml/oracle/fetch_spindle.sh
swipl -q -t halt -g "use_module('migration/legalruleml/lrml_reader'), use_module('migration/legalruleml/lrml_spindle'), read_lrml('examples/migration/legalruleml/miniature/sources/section29.lrml', M), spindle_theory(M, scenario(licensed, [lit(person,[bob]), lit(engageCreditActivity,[bob]), lit(hasLicence,[bob])], []), T), write(T)" > licensed.dfl
java -jar migration/legalruleml/oracle/spindle/SPINdle_2.2.4/dist/spindle_2.2.4.jar licensed.dfl
```

The facts are given in the document's own vocabulary (`hasLicence`, not the
template). The theory of the scenario `unlicensed` is beside this one, in
`examples/migration/legalruleml/miniature/spindle/`.

The twins were rebuilt with SPINdle on 7 December 2026, and the example suite
of LE2 ran them the same day:

| Twin | Example of the specification | Scenarios | Expected answers, all agreeing with SPINdle |
|---|---|---|---|
| `ex5_section29new` | section 29 of the National Consumer Credit Protection Act 2009 (Australia), as made in 2009: a prohibition, a permission that overrides it, two penalties, a suborder list of three obligations | 4 | 24 |
| `ex12_usc_17_504_context` | 17 USC 504 in three historical versions: a prohibition, statutory, increased and reduced damages, overrides | 4 | 20 |
| `ex3_deontic` | obligations, permissions, reparations, compliance, overrides | 1 | 8 |
| `ex8_defeasible`, `ex8b_defeasible`, `ex8c_defeasible` | defeaters, strict and defeasible strength | 2, 1, 1 | 4, 2, 2 |
| `ex9b_alternatives` | two alternative readings of one provision | 2 | 8 |
| `ex1_curies`, `ex2_references`, `ex9_alternatives`, `ex10_mix`, `ex11_maternity_alternatives` | CURIEs, references, alternatives, metadata, the alternatives of the Italian maternity benefit | none: structure only | — |

An expected answer is one query in one scenario, and may list several
answers or none. All 68 agree, and none is pending; the small example adds
8, which also agree. The check shows that each twin agrees with defeasible
deontic logic on the reading described under
[Differences in meaning](#differences-in-meaning), and on scenarios that do
not have the team-defeat shape. It does not show that the authors of a
document meant that reading.

The way back is checked by exporting a program and opening the document
again: the rules, facts and scenario facts must be the same, up to the names
of variables. The translator's tests do this for three of LE2's examples,
and the small example passes it too; the README of the translator has the
wider runs.

## The published twins

`examples/migration/legalruleml/` holds the twins of twelve of the fifteen
examples of the LegalRuleML Core Specification Version 1.0 (OASIS Standard,
30 August 2021); ex4, ex6 and ex7 hold metadata only. Each twin has its
ledger (`<name>.ledger.md`), the deontic library `deontic.le`, and the
example in `sources/`, unmodified. The examples are copyright OASIS Open
2021, under the specification's Notices section, which `NOTICE.txt` in that
folder holds in full; the twins are derivative works that explain the
examples, carry that notice, and are not OASIS work products.
`MAKING_OF.md` says who wrote what. The folder `miniature/` holds the small
example of this guide, with the document the exporter writes for it in
`exported/` and SPINdle's theories in `spindle/`; it is Apache-2.0.

The section 29 example has the penalties of the Act as made in 2009: a civil
penalty of 2,000 penalty units, and a criminal penalty of 200 penalty units,
2 years' imprisonment, or both. The Act has changed since; in the
compilation of 12 June 2024 the civil penalty is 5,000 penalty units and
the criminal penalty is 2 years' imprisonment. The Act gives the largest
penalty that a court can order, and the example states each penalty as an
obligation, so the twin does too.

The translator, how to rebuild the twins and the record of its development
are in [`migration/legalruleml/README.md`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/legalruleml/README.md).

## See also

- LegalRuleML: [LegalRuleML Core Specification Version 1.0](https://docs.oasis-open.org/legalruleml/legalruleml-core-spec/v1.0/legalruleml-core-spec-v1.0.html), with its examples and schemas; [the OASIS LegalRuleML Technical Committee](https://www.oasis-open.org/committees/legalruleml/)
- [SPINdle](https://sourceforge.net/projects/spindlereasoner/), version 2.2.4 (GNU Lesser General Public License; not part of Logical English)
- [Other systems: importing and exporting](index.md), and [the gallery](gallery.md) of all the translators; [Blawx](blawx.md), which also writes defeasibility as conditions; [Bitcoin Miniscript](miniscript.md), the other exporter for programs without time
- The language reference: [shipped libraries (deontic.le)](../reference/language.md#142-shipped-libraries-lib), [rule labels and provenance](../reference/language.md#155-rule-labels-and-provenance), [and, or and their order](../reference/language.md#4-logical-operators), [decision tables](../reference/language.md#173-decision-tables), [`according to`](../reference/language.md#175-source-scoped-proof-according-to-in-a-rule); [Logical English for LPS](../reference/lps-target.md)
- In LPS2: [the IDE guide](https://lps2.logicalcontracts.com/docs/user/guide/ide), [LE for LPS](https://lps2.logicalcontracts.com/docs/user/reference/le-for-lps)
