# Logical English (LE) Syntax Summary

*Kind: reference · Audience: users, developers, the assistants (read whole by the LLM features) · Status: current (2026-12-20)*

This document summarises the constructs of Logical English (LE) that the system understands. A construct is one form of sentence or section of the language. The list is that of the constructs which `le_grammar.pl`, the part of the software that reads an LE document, accepts.

## Table of Contents
- [Logical English (LE) Syntax Summary](#logical-english-le-syntax-summary)
  - [Table of Contents](#table-of-contents)
  - [1. Document Sections](#1-document-sections)
  - [2. Templates](#2-templates)
    - [2.1 Template additions (after `;`)](#21-template-additions-after-)
      - [2.1.1 `; opposite: <template>`](#211--opposite-template)
      - [2.1.2 `; synonym <template>`](#212--synonym-template)
      - [2.1.3 `; prepositional`](#213--prepositional)
      - [2.1.4 `; assumable`](#214--assumable)
      - [2.1.5 `; undefined`](#215--undefined)
      - [2.1.6 `; judged`](#216--judged)
      - [2.1.7 `; memorable`](#217--memorable)
      - [2.1.8 `; one value`](#218--one-value)
      - [2.1.9 `; via service <name>`](#219--via-service-name)
      - [2.1.10 `; image "<address>"`](#2110--image-address)
      - [2.1.11 `; <value> by default`](#2111--value-by-default)
      - [2.1.12 `; known as <name>`](#2112--known-as-name)
    - [2.2 Prepositional templates](#22-prepositional-templates)
    - [2.3 Named constants: `the constants are:`](#23-named-constants-the-constants-are)
    - [2.4 Functions: `the functions are:`](#24-functions-the-functions-are)
    - [2.5 Memorable templates: `; memorable`](#25-memorable-templates--memorable)
  - [3. Rules and Facts](#3-rules-and-facts)
    - [3.1 Rule Sections](#31-rule-sections)
    - [3.2 Query bodies](#32-query-bodies)
    - [3.3 Integrity constraints: `it must not be true that …`](#33-integrity-constraints-it-must-not-be-true-that-)
  - [4. Logical Operators](#4-logical-operators)
  - [5. Aggregates](#5-aggregates)
  - [6. Variables and Constants](#6-variables-and-constants)
    - [6.0 Definite descriptions: back-reference or global constant](#60-definite-descriptions-back-reference-or-global-constant)
    - [6.1 Variable names and types](#61-variable-names-and-types)
    - [6.2 Type checking](#62-type-checking)
    - [6.3 A variable in a fact: "each", not "one"](#63-a-variable-in-a-fact-each-not-one)
  - [7. Arithmetic and Comparisons](#7-arithmetic-and-comparisons)
    - [7.1 Date Handling and Comparisons](#71-date-handling-and-comparisons)
  - [8. Taxonomy (Ontology)](#8-taxonomy-ontology)
  - [9. Ignorable Words](#9-ignorable-words)
  - [10. Comments](#10-comments)
  - [11. Meta-Templates](#11-meta-templates)
  - [12. Testing and Expectations](#12-testing-and-expectations)
  - [13. System Predicates](#13-system-predicates)
  - [14. Included Resources](#14-included-resources)
  - [15. LE Extensions](#15-le-extensions)
  - [16. Humanizing LE](#16-humanizing-le)
  - [17. Regulatory-decision constructs](#17-regulatory-decision-constructs)
    - [17.1 Provenance trailers and judged templates](#171-provenance-trailers-and-judged-templates)
      - [17.1.1 Trailers after a fact: `according to`, `as stated in`, `because`, `confer`](#1711-trailers-after-a-fact-according-to-as-stated-in-because-confer)
      - [17.1.2 The default document of a scenario: `scenario <name> is, as stated in <document>:`](#1712-the-default-document-of-a-scenario-scenario-name-is-as-stated-in-document)
      - [17.1.3 Required provenance: `scenario facts require provenance.`](#1713-required-provenance-scenario-facts-require-provenance)
      - [17.1.4 The location of a document: `is published at` and `the text of … is at`](#1714-the-location-of-a-document-is-published-at-and-the-text-of--is-at)
      - [17.1.5 Judged templates: `<template>; judged.`](#1715-judged-templates-template-judged)
      - [17.1.6 The values that the rules test for in a place](#1716-the-values-that-the-rules-test-for-in-a-place)
    - [17.2 `otherwise` cascades](#172-otherwise-cascades)
    - [17.3 Decision tables](#173-decision-tables)
    - [17.4 The decision skeleton: applicability, question, remedy](#174-the-decision-skeleton-applicability-question-remedy)
    - [17.5 Source-scoped proof: `according to` in a rule](#175-source-scoped-proof-according-to-in-a-rule)
    - [17.6 Services and semantic predicates over text](#176-services-and-semantic-predicates-over-text)
    - [17.7 Flip queries: which minimal change flips the outcome](#177-flip-queries-which-minimal-change-flips-the-outcome)
    - [17.8 Factors and precedent: a pattern, not syntax](#178-factors-and-precedent-a-pattern-not-syntax)
    - [17.9 Facts from a document](#179-facts-from-a-document)
    - [17.10 Views: how a screen shows a program](#1710-views-how-a-screen-shows-a-program)
    - [17.11 Case searches: every case, and properties](#1711-case-searches-every-case-and-properties)
  - [18. Constructs from the wordings of policies and laws](#18-constructs-from-the-wordings-of-policies-and-laws)
    - [18.1 Lists of values: `any of the following:`](#181-lists-of-values-any-of-the-following)
    - [18.2 Conditions of a section: `section … applies where:`](#182-conditions-of-a-section-section--applies-where)
    - [18.3 Write-backs: `rule … does not apply if …`](#183-write-backs-rule--does-not-apply-if-)
    - [18.4 Amount phrases: `up to`, `less`, `whichever is the less`](#184-amount-phrases-up-to-less-whichever-is-the-less)
    - [18.5 Causal chains: `; chain of:`](#185-causal-chains--chain-of)

## 1. Document Sections
A program is written in sections. Each section header says how the system reads the sentences that follow it, and ends with a colon `:`.

- **Included Resources:** `the knowledge base <name> includes these resources:` or `the contract <name> includes these resources:`. This section brings in other LE files, or documents at a web address (URL). Write this section before the main knowledge base header.
- **Facts Background:** `the facts background includes these resources:`. This section names the programs that the system uses only to read facts from a text (§14.5).
- **Included Scenarios:** `the knowledge base <name> includes these scenarios:`. This section brings in the scenarios and the queries of other LE files, with their rules (§14.3). Write this section before the main knowledge base header.
- **Knowledge Base:** `the knowledge base <name> includes:` or `the contract <name> states that:`
- **Scenario:** `scenario <name> is:`. This section states the facts of one case, usually a case that tests the program.
  - A scenario can include expectations: `<QueryName> expects answers [<List of Strings>] and unknowns [<List of Strings>].` You can omit the word `answers`. With `and any unknowns`, the test checks only the answers (§12).
- **Query:** `query <name> is:`. This section says what the program must try to prove. The
  body of a query can be a **full condition, the same as the body of a rule**. It is
  not necessarily one sentence: the body can join conditions with `and`, `or`,
  negation (`it is not the case that …`) and `for all cases in which …` (see §3.2).
- **Ontology:** `the ontology is:`. This section says which kinds of thing are kinds of other things.
- **Templates:** `the predicates are:` or `the templates are:`. This section gives the sentence patterns of the program.
- **Constants:** `the constants are:`. This section gives named values, one on each line: `the fee is 5.` (§2.3).
- **Functions:** `the functions are:`. This section gives templates of the form `... is *a value*`. You can write the value of such a template without its last place (§2.4).
- **Bases (LPS target):** LPS (Logic Production System) is the companion system for rules about time and change. `the knowledge base <name> extends <base>, <base>.` brings in the templates, laws and constraints of the bases, but not their instance (`le_lps_surface.md` §1.1).
- **Dynamics:** `the fluents are:` or `the events are:`. These sections are for reasoning about time. In the LPS target, a sentence needs times only where it relates two moments. For example, `if there is a fire in a room and it is not the case that an alarm is on then an alarm goes on.` tests its conditions at one time and starts its action at that time. The sentence `when an alarm goes on then an alarm is on.` also needs no times (`le_lps_surface.md` §3.1).
- **Meta:** `the target language is: prolog.` This line is necessary before the system can make Prolog.

## 2. Templates
A **template** is a sentence pattern: it says how to write one kind of sentence. In
logic, a template declares a **predicate**, that is, a named relation, which the
Prolog program that the system makes from Logical English uses.

**Form.** A template is a sequence of words and **places**. A place is a phrase
between asterisks, such as `*a person*`. Each place stands for one thing.
- **"Place", "argument", "parameter".** This document uses the word *place*. In
  logic and in Prolog, the same thing is an **argument** of the predicate. Other
  documents also use the words *parameter* and *slot*. The four words have the same
  meaning here.
- **The sequence of the places.** The places of a template are numbered from left
  to right. The first place is the first argument of the predicate, and so on. The
  number of places is the arity of the predicate. Example:
  `*a person* is a friend of *another person*` has two places, and its predicate has
  two arguments.
- **The type of a place.** The **head noun** of the phrase between the asterisks is
  the type of the place (`person`). See §6 for how the system separates names
  and types.
- **A template with no place** is a fixed sentence, such as `the power is on`. In
  logic, it is a proposition.

**A sentence that matches a template.** A sentence matches a template when it has
the same words, and something in each place. In each place, the sentence has a
**value** (a constant, such as `alice` or `12570`) or a **variable** (such as
`a person` or `the person`). When a sentence has a value in a place, this document
says that the value **fills** the place. When a proof finds the value of a variable,
logicians say that the proof **binds** the variable, or **instantiates** it.
- **The scope of a variable.** If you write the same variable twice in one
  sentence, or in one query, the two mean the same thing.
  - `which person is the father of which person` matches only when a person is the
    father of himself.
  - Use `which person is the father of which other person` for two
    different persons.

### 2.1 Template additions (after `;`)
After a template, you can write one or more **additions**. Each addition starts with
`;` and comes before the full stop of the template:
```le
the templates are:
    *a damage* is accidental; judged.
    *a payment* is in respect of *a claim*; synonym *a payment* covers *a claim*.
```
An addition changes how the system reads or solves the sentences of the template.
The table lists all the additions; each has a subsection below.

| Addition | Synonyms | In short | Section |
|---|---|---|---|
| `; opposite: <template>` | | A second template for the opposite statement. | [2.1.1](#211--opposite-template) |
| `; synonym <template>` | | A second wording of the same relation. | [2.1.2](#212--synonym-template) |
| `; prepositional` | `; composite` | A template of two places that can extend the condition before it. | [2.1.3](#213--prepositional) |
| `; assumable` | `; unknown`, `; assumed` | A sentence that the program cannot prove can be assumed. | [2.1.4](#214--assumable) |
| `; undefined` | `; scenario element` | The sentences come only from scenarios. | [2.1.5](#215--undefined) |
| `; judged` | `; open textured`, `; evaluative` | A person decides the sentences. Rules do not calculate them. | [2.1.6](#216--judged) |
| `; memorable` | `; memoised`, `; memoized`, `; cached` | The answers are kept and used again during one query. | [2.1.7](#217--memorable) |
| `; one value` | `; single valued` | The last place has one value for each choice of the other places. | [2.1.8](#218--one-value) |
| `; via service <name>` | | A service gives the answers when the query runs. | [2.1.9](#219--via-service-name) |
| `; image "<address>"` | | A picture for the sentence in the Bento Box. | [2.1.10](#2110--image-address) |
| `; <value> by default` | | LPS target only: the value of the last place when no fact gives one. | [2.1.11](#2111--value-by-default) |
| `; known as <name>` | | LPS target only: the name of the predicate. | [2.1.12](#2112--known-as-name) |

**Combinations.** A template can have more than one addition, in any sequence.
There are two limits:
- `; assumable`, `; undefined` and `; judged` exclude each other. When a template
  has more than one of the three, only the last one has an effect.
- A template with `; synonym` cannot have other additions (§2.1.2).

The keywords of the additions are in the language of the program. For example,
`; julgado` is the Portuguese form of `; judged`. The file `i18n/keywords.csv` gives
all the forms.

#### 2.1.1 `; opposite: <template>`
**Form.** `<template>; opposite: <second template>`. The second template has the
same places as the first template, in the same sequence.

**Meaning.** The second template is the wording of the opposite statement. A rule
can conclude the opposite form, and an explanation can show it. In logic, the
opposite form is a **separate predicate**. It is not the negation of the first
predicate: the system does not prove one form from the other.

**Use as a condition.** As a condition, the opposite form asks about the separate
predicate. Only a rule that concludes the opposite form can prove it. Such a rule is
an `only if` rule (§15.1). To test that the first form is not true, write
`it is not the case that` before the first form.

**Checks.** The verifier gives the warning `opposite_as_condition` when a condition
uses an opposite form that nothing concludes.

**Example.**
```le
*a claimant* has another form of income; opposite: *a claimant* does not have another form of income.
```
The condition `the claimant does not have another form of income` is true only when
a rule concludes it. The condition
`it is not the case that the claimant has another form of income` is true when the
program cannot prove `the claimant has another form of income`.

#### 2.1.2 `; synonym <template>`
**Form.** `<template>; synonym <second template>`. A template can have more than
one `; synonym` addition, one after the other.

**Meaning.** The second template is a **second way to say the same thing**. The two
templates declare the **same predicate**. You can write a fact, the head of a rule,
a condition and a query in each form. The places of the two templates correspond
**by their sequence**: the first place to the first place, and so on, so the two
forms must have their places in the same sequence.

**Display.** By default, the system shows the first form, that is, the form that you
wrote first. An explanation shows each step in the form of the rule or fact that
proves the step. A query shows its answers in the form that the query uses.

**Checks.** A template with a synonym **cannot have other additions** (`opposite`,
`prepositional`, `assumable`, `undefined`). The system reports such a template as a
`synonym_with_other_additions` error.

**Example.**
```le
*a payment* is in respect of *a claim*; synonym *a payment* covers *a claim*.
```
The fact `p covers c` is the same fact as `p is in respect of c`.

#### 2.1.3 `; prepositional`
**Form.** `<template>; prepositional`. The synonym is `; composite`. The template has
exactly two places, and its first word is a place.

**Meaning.** A sentence of the template can extend the condition before it, without
its first place. §2.2 gives the full description.

#### 2.1.4 `; assumable`
**Form.** `<template>; assumable`. The synonyms are `; unknown` and `; assumed`.

**Meaning.** When the program cannot prove a sentence of this template, the answer
can depend on the **assumption** that the sentence is true. The answer then lists
the sentence as one of its **unknowns**: an unknown is a sentence that must be true
for the answer to be true. In logic, such a sentence is an **abducible**, and this
kind of reasoning is abductive logic programming.
- When the facts and rules prove the sentence, the sentence is not also an
  unknown.
- Integrity constraints set the limits of the assumptions (§3.3).

**Negation.** `it is not the case that` before an assumable sentence is true only as
an assumption, when no fact says whether the sentence is true. The answer then lists
the sentence as false among its unknowns: it is an answer on condition that the
sentence is false. The same applies when the sentence is proved by rules that need an
assumption:
1. If the facts and rules prove the sentence without an assumption, the negation is
   false.
2. If no rule proves the sentence, even with assumptions, the negation is true.
3. Otherwise, the negation is true on condition that each way to prove the sentence
   fails. For each such way, the answer assumes that one of its assumptions is false.
4. The negation sees what its answer has already assumed in the conditions before
   it. A way to prove the sentence that needs the contrary of those assumptions does
   not count: for example, two values of a `; one value` template (§2.1.8), or a
   sentence that the answer assumes false. A way whose assumptions the answer
   already makes proves the sentence, and the negation is false.

For example, a residual heading of a tariff applies if no other heading applies. If
another heading applies only when the principal use of the good is household use,
the residual heading applies on condition that the principal use is not household
use. A query therefore gives one answer for each possible decision (§17.1.5).

**Checks.** The verifier gives the warning `negated_unknown` for an assumable
sentence after `it is not the case that`.

**Example.**
```le
the templates are:
    *a person* pays tax in *a country*.
    *a person* is resident in *a country*; assumable.

the knowledge base tax includes:
    a person pays tax in a country if the person is resident in the country.
```
A scenario has no fact about the residence of bob. The answer
`bob pays tax in France` then has the unknown `bob is resident in France`.

#### 2.1.5 `; undefined`
**Form.** `<template>; undefined`. The synonym is `; scenario element` (two words).

**Meaning.** The sentences of this template come only from **scenarios**: they
describe a case. The knowledge base has no facts and no rules for them. In logic,
the predicate is an input (an open predicate) of the program. The proof is as
usual: a sentence that no scenario states is false.

**Checks.** The verifier changes its checks for the template in two ways:
- It does **not** give the warning `undefined_predicate`, although the knowledge
  base has no rule and no fact for the template.
- It gives the warning `defined_scenario_element` when the knowledge base has a fact
  of the template, or a rule that concludes it.

**Example.** `*a person* has passed the test; undefined.`

#### 2.1.6 `; judged`
**Form.** `<template>; judged`. The synonyms are `; open textured` and
`; evaluative`.

**Meaning.** A person **decides** the sentences of this template. Rules do not
calculate them. A sentence of such a template is a **judgment**. Lawyers call such
a matter *open-textured*. In a template with two or more places, the **last place
holds the decision**, and the other places say what the decision is about. In
logic, a judged template is an assumable template with one integrity constraint: one
decision for each combination of values in the other places.

**Checks.** A rule that concludes a judged template is an error
(`judged_with_rules`). A judgment in a scenario without `according to` or `because`
causes the warning `judgment_without_provenance`.

§17.1.5 gives the full description and an example.

#### 2.1.7 `; memorable`
**Form.** `<template>; memorable`. The synonyms are `; memoised`, `; memoized` and
`; cached`.

**Meaning.** During one query, the system calculates the answers to each distinct
question of the template only once, and uses them again. In logic programming,
this method is tabling, or memoization. §2.5 gives the full description.

#### 2.1.8 `; one value`
**Form.** `<template>; one value`. The synonym is `; single valued`.

**Meaning.** The **last place of the template has one value** for each choice of
values in the other places. In logic, this is a functional dependency. Two parts of
the system read this addition:
- **The case search** (§17.11) takes two facts of such a template about the same
  things to be one fact, so a case never needs a person with two incomes, or a
  report with two reporting parties.
- **An assumable template** (§2.1.4) with this addition is not assumed with a new
  value when the facts and rules already prove a value for the same things. One
  answer also never assumes two values for the same things. For example,
  `the income of *a person* is *an amount*; one value; assumable.` assumes an income
  only for a person whose income the program cannot prove.

Otherwise, queries give the same answers with and without the addition. A scenario
that states two values still has the two values.

**Example.** `the income of *a person* is *an amount*; one value.` A person has one
income.

The translator from Rune, the language of the Common Domain Model (a FINOS project), marks with
`; one value` each attribute that has only one value in Rune.

#### 2.1.9 `; via service <name>`
**Form.** `<template>; via service <name>`. `<name>` is the name of a service that
the program declares.

**Meaning.** When a query runs, the service gives the answers to the sentences of
this template. The rules do not calculate them. §17.6 describes services.

#### 2.1.10 `; image "<address>"`
**Form.** `; image "<address>"` after a template with no places, or after a scenario
fact with no variables, before its full stop. `<address>` is a full web address in
double quotes. It starts with `http://` or `https://`.

**Meaning.** The **Bento Box** shows the picture in the location of the sentence. The
Bento Box is the editor display of an explanation as boxes in boxes (see §12 of
the [introduction to LE](../tutorials/intro-to-le/intro-to-le.md#12-bento-box-an-explanation-as-boxes-in-boxes)).
The picture has no effect on the answers.
- **On a scenario fact:** the picture is for that fact. Example:
  `pad one is a pad on step grid; image "https://…/drum.png".`
- **On a template with no places:** the picture is for that sentence, in all
  locations where no fact has a picture of its own. Example:
  `the power is on; image "https://…/plug.png".`

**Checks.** The verifier gives a warning for a picture on a fact with variables
(`image_nonground`), on a rule (`image_on_rule`), and on a template with places
(`image_template_vars`). It also gives a warning for an address that is not a full
web address (`image_bad_url`). In each of these cases, the system ignores the
picture.

See `examples/moreExamples/domains/other/sequencer.le`.

#### 2.1.11 `; <value> by default`
**Form.** `<template>; <value> by default`, after a template of a **fluent**, in a
program for the **LPS target**. A fluent is a fact that can change with time. LPS
(Logic Production System) is the companion system for rules about time and change.

**Meaning.** `<value>` is the value of the last place of the template when no fact
gives a value. Examples: `the balance of *an account* is *an amount*; 0 by default`,
`…; the zero address by default`. The LPS documentation describes it
(`le_lps_surface.md` §2).

**Checks.** The system reports a default on a template that is not a fluent of the
LPS target (`default_not_lps`).

#### 2.1.12 `; known as <name>`
**Form.** `<template>; known as <name>`, in a program for the **LPS target**.

**Meaning.** `<name>` is the name of the predicate in the program that the system
makes for LPS. Without this addition, the system makes the name from the words of
the template. The LPS documentation describes it (`le-for-lps.md` §2).

### 2.2 Prepositional templates
A prepositional template relates two things and **starts with one of them**, so it can extend the condition before it. In a chain of such templates, you can omit the first argument: the system adds it from the previous condition, using the variable whose type agrees.
- **Declaration:**
  ```le
  *a payment* under *a policy*; prepositional.
  ```
- **Constraints:** the template must have exactly two `*variable*` arguments, and its first word must be a `*variable*`. The system reports a template that does not obey these rules as a `prepositional_arity` or a `prepositional_first_arg` issue.
- **Chained usage** (without the first argument; the chain needs `le_extensions.pl`, [extensions.md](extensions.md) §15.7):
  ```le
  we will make a payment under this policy in respect of a claim
  ```
  The system expands this text to the conjunction
  ```le
  we will make a payment
  and the payment under this policy
  and the payment in respect of a claim
  ```
  Each prepositional template becomes an **extra condition** of the rule. This is true when the chain is in the head of the rule, and also when the chain is in its conditions.
- **Standalone usage** is also possible: write the first argument (for example `the payment under this policy`), and the sentence matches the template directly.

### 2.3 Named constants: `the constants are:`
This section gives named values, one on each line, in the form `<name> is <value>.`:
```le
the constants are:
    the tax free allowance is 12570.
    the unlimited allowance is 115792089237316195423570985008687907853269984665640564039457584007913129639935.
```
The name then has the meaning of the value in each rule, scenario or query that
uses it: `a person pays tax if the person earns an income and the income > the tax free allowance.`
An explanation shows the value as a reason.

Each line declares the template `the value of <name> is *a <type>*`. The type
is `number`, `text` or `thing`, from the form of the value. The line also states
the one fact of that template: `the value of <name> is <value>`. For example, the
first line above declares the template `the value of the tax free allowance is *a number*`
and states the fact `the value of the tax free allowance is 12570`.
You can therefore also put the value into a variable:
`the value of the tax free allowance is an allowance A`. You can also write the name
in arithmetic, as in `the tax is (the income - the tax free allowance) * 0.2`
(§2.4 says how the system reads the operands).

A variable of a rule is stronger than a constant with the same name. In this
program, `the rabbit` in the rule is the rabbit that `A rabbit` introduces, not
`jonas`:

```le
the constants are:
    the rabbit is jonas.

the knowledge base rabbits includes:
    A rabbit is happy if the rabbit has baby rabbits.
```

The name has the meaning of the constant only in a rule that does not introduce a
variable with that name, for example
`a creature is happy if the rabbit has baby rabbits.`

The system finds the type of the value from the value as you wrote it: a number, a
piece of text, or a name. When the name itself contains the word `is`, the value
is the part after the last `is`. The verifier reports a constant that nothing uses
(`unused_constant`). `le_writer.pl`, the part of the software that writes an LE
program out again, writes the section from the item `constant(F, Name, Value)`, or
`constant(F, Name, Value, [provenance(P)])` for a constant with a citation.

A constant can cite its source as a fact does (§17.1), after its value. When all
the constants of the section come from one document, cite it once, on the header;
a line with its own citation keeps it:
```le
the constants are, as stated in the Finance Act 2026:
    the standard rate is 0.2, as stated in the Finance Act 2026 at section 4.
    the reduced rate is 0.05.
```
Here the reduced rate cites the Finance Act 2026, and the standard rate cites its
section 4. An explanation shows the citation with the value.

A constant is a special case of a **function** (§2.4): its value is written, not
calculated. When the rules calculate the value, use the functions section.

### 2.4 Functions: `the functions are:`
A **function** is an ordinary template of the form `... is *a value*`. Its last
place, after the word `is`, is the value that the function gives. You declare a
function in a separate section:
```le
the functions are:
    the price of a cup with capacity *a number* ml is *an amount*.
```
When you declare the function, you can write the sentence **without its last
place** in each location where a value is necessary. For example, these two conditions

```le
    and the price of a cup with capacity the capacity ml is a price
    and the price > 10
```

can become one condition:

```le
    and the price of a cup with capacity the capacity ml > 10
```

Nothing else changes: the full sentence still works. An ordinary rule or
fact defines the function (`the price of a cup with capacity a number ml is an amount if the amount is the number / 10.`).
A function can also be a relation with **several answers**, and then each sentence
that uses it also has several answers. When one sentence uses the same function
twice in the same way, the system asks the question **once**, so the
repeated phrase does not multiply the answers. The same holds for one phrase in
two conditions joined by `and`. Where the earlier use cannot give its value to
the later one, because it is in another alternative of an `otherwise` or an
`or`, or inside a negation, the system asks the function again where the later
phrase is. A function written in a place of another function
(`the double of the employee discount`) is asked first, so the outer function
gets its value.

A function with no place of its own is a value with a name, for example
`our policy is *a policy*`, used as `our policy`. It replaces the `; defines global`
addition, which the system no longer has. A value that you write is a constant
(§2.3); a value that the rules calculate is a function. The name of a function is
the words of its sentence, not a separate invented name. When a program still has
`; defines global`, the system reports it at that line (`defines_global_removed`).

Important details:

- **A phrase that ends in an id is a variable** (§6.1). `the count of the list L`
  is the variable `L`, not the function `the count of the list *a list*` applied
  to `L`. When the words before the id are a declared function, the verifier
  reports it (`phrase_read_as_variable`). To apply the function, give the
  variable a name in words where you introduce it (`a list` … `the count of the
  list the list`), or ask the function in a condition of its own.
- **Where you can write it.** In each location where a value is necessary: a
  comparison, an `is`, a place of another template, or the value of the head of
  a rule (`the label of thimble is our currency.`). A fact whose value is the value
  of a function is a rule.
- **Arithmetic.** You can write the function as an operand of arithmetic (an
  operand is a value that `+`, `-`, `*`, `/` or `mod` operates on), as in most
  programming languages, in a condition:
  `the amount = the price of a cup with capacity 200 ml + 5`.
  You can write a constant (§2.3) in the same way. A fact or the head of a rule does
  not calculate: the fact `the total is the price of a cup with capacity 200 ml + 5.`
  gives the answer `the total is 20+5`. These rules apply:
  - The operand is all the words and numbers up to the next operator, so the
    function operates first: `the double of the price of the cup + the fee` is the
    double of the price, plus the fee.
  - To give the function a calculated value, put the value in brackets:
    `the double of (the fee + 1) - 1`.
  - A function can be the value of a place of another function:
    `the double of the price of a cup with capacity 200 ml`.
  - A variable of the rule is stronger than a constant or a function with the same
    name, as in §2.3.
  - The name of a variable in arithmetic must still be an id (§7).
- **Nothing can follow the phrase where the sentence continues with `is`.**
  `the price of the cup > 10` is correct, and `the label is our currency` is also
  correct. But `the price of the cup is in [10, 20]` is not correct. The sentence of
  the function matches from the start, and it reads `in [10, 20]` as its value. For
  these forms (`is in`, `is equal to`, `is a`, or a template that starts with the
  place that you fill), put the value into a variable in a separate condition.
- **The condition goes first.** The system puts the question that asks the function
  for its value before the condition that uses the value, so that a comparison can
  operate.
- **The system checks the form.** The verifier reports a line of the section that
  does not have the form `... is *a value*` (`function_not_is_form`). That line
  stays an ordinary template.
- **LPS.** The same section, with the same meaning, is available with
  `the target language is: lps.` (`/lps2/examples/le/functions.le`). A fluent, an
  event or an action keeps its own declaration section, because that section gives
  it its LPS role. To write the value of a fluent in the short form, declare its
  template in both sections: in `the fluents are:`, with its additions, and again,
  bare, in `the functions are:`. Then `the balance of the sender < the amount` is
  the same condition as `the balance of the sender is an amount A and A < the
  amount`, at the time of the condition, and so is the short form with a time of
  its own (`the hunger of the person > 2 at the time`). A template only in
  `the functions are:` is not a fluent.
- **The writer** changes a program back into LE text. It writes the section again
  from the item `function(F, Text)`. When the program uses a value after its inputs
  are known, the writer writes the function in the short form. The translators from
  other systems also make this form.

The worked example is
`examples/moreExamples/language/templates/functions.le`.

### 2.5 Memorable templates: `; memorable`
A query on a large program frequently proves the same thing many times. Several
rules, or several cases of one rule, reach the same condition with the same values.
After the query, the explanation shows the repetition: it puts the repeated parts
together. The `; memorable` addition prevents the repeated work itself, for the
templates that you select:
```le
the templates are:
    *an ancestor* is an ancestor of *a person*; memorable.
```
- **What the system keeps.** The first time that a query asks a question of the
  template, the system calculates **all** the answers to that question, each with
  its unknowns and its explanation. A later question that is the same, with only
  other names for its variables, is answered from what the system kept: for example
  `which ancestor is an ancestor of Lettice` again. But `is Owen an ancestor of Lettice`
  is another question. The system identifies a question that it answered before by
  a short code, calculated from the shape of the question.
- **The system uses again only completed questions.** The system keeps a question
  when it has calculated all the answers. When the check against endless loops
  (below) stops the work on a question because of a question *outside* it, the
  system does not keep the question: its answers are correct only in the location
  where the program asked it, and the next time the system calculates the question
  again.
- **Recursion through a value that is not known yet.** (Recursion is a rule that
  uses itself.) Without the marker, the system prevents a rule that uses itself
  without end. It refuses a condition that is the same as a condition that it proves
  at that time, in the form that the condition had when its proof started. An example
  is `the obligation starts on a day`, asked during the proof of
  `the obligation starts on a day`. So a rule such as
  ```le
  the obligation starts on a day if
      the obligation starts on an earlier day
      and a person pays on the day
      and the day > the earlier day.
  ```
  finds the days that follow the first day of the obligation, but not the days that
  follow those days. When you mark the template with `; memorable`, the system answers
  the same question inside its own work from the answers that it found until then.
  The system repeats the work, round after round, until a round finds no new answer.
  The question then has all its answers: each day that follows an earlier day.
  (Logicians call the result the least fixpoint. When the recursion goes through
  `it is not the case that`, the rounds may never become stable; the system then
  stops after 200 rounds and does not keep the answers.)
- **Same answers, same explanations.** The recursion above is the only case where
  the marker finds answers that the plain rule cannot find. In all other cases, the
  marker changes when the system does the work, not what the system concludes. A
  question that the system answers from what it kept gives the answers
  of the first time, in the same sequence. Its explanation is the same
  proof, so the editor puts repeated explanations together, as usual.
  When such a question has no answer, the system reads two things from the first
  time: the explanation of the failure, and the alternatives that it tried until
  none was left. There is one difference: the first time, the system calculates all
  the answers before it uses the first one, so a query that stops early (with
  `once`, or with a time limit) does all that work at the start.
- **Long chains.** A chain of kept questions, each answered from the question before
  it, is not a proof without control. An example is the 360 monthly payments of a
  loan, where each balance comes from the balance of the previous month. The system
  proves each link of the chain once. A proof without control stops at a limit
  of 100 conditions inside one another. The system starts this count again inside
  each kept question. The limit for such chains is 5,000 kept questions inside one
  another.
- **Explanations of long chains.** When an explanation has a maximum of 150 steps,
  the system keeps all of it. Otherwise, the system keeps its first levels: as many
  levels as keep it at that size. Without this limit, a chain of instances that read
  each other makes an explanation that grows exponentially with the length of the
  chain. The explanation shows the reasons of each link where the program asks that
  link. In an explanation, a list of more than 12 items shows its first 10 items and
  the number of items.
- **For each query, not for each session.** The system forgets the kept answers when
  a query starts. The facts of a session change between queries: for example, you
  set a scenario, or a flip query tries changes. An answer that the system calculated
  with other facts can be incorrect. In one query, some proofs occur inside
  another proof: a why-not attempt, a section check, a constraint check of an
  assumption, a flip. Each such proof keeps its own answers separately. A scoped
  proof (`according to`, §17.5) also keeps its own answers.
- **When it is useful.** The marker is useful for a template that the program asks
  many times with the same arguments, and that has a slow proof. Examples are a count
  that uses itself, a classification that many rules use, and a relation that the
  system builds from facts step by step. A template that the system only finds in a
  table of facts gets no benefit, and the system must still calculate the code of
  each question. To select the templates, look at the repeated explanations that the
  editor shows.
- **Warnings.** The verifier reports:
  - `memorable_under_negation`: a memorable question asked under
    `it is not the case that`, under `unless`, or in the guard of `otherwise`. A
    negation stops at the first answer, but a memorable question calculates all the
    answers before it gives the first one, so the work is wasted unless the
    program also asks the same question outside a negation;
  - `memorable_calls_prolog`: a rule of the memorable relation runs an embedded
    `prolog` goal (§15.6). A goal can change something that the program does not see,
    and then the kept answers are out of date without anything noticing.
- **Only for the Prolog target.** The part that answers queries for the Prolog
  target reads the marker. The s(CASP) and LPS targets ignore it. The writer keeps
  the marker when it writes the program again.

See `examples/moreExamples/language/memoization/` (`lattice_paths.le`,
`family_relatives.le`, `memorable_warnings.le`).

## 3. Rules and Facts
- **Fact:** a plain statement that ends with a full stop.
  - `Alice is a person.`
  - A fact must name its individuals. A phrase with `a`, `an` or `some` in a fact is a variable, and the fact is then true for each value: see §6.3.
- **Rule:** a statement with a head and a body. The head is the conclusion. The body gives the conditions.
  - `Head if Body.`
  - `*a person* is eligible if *a person* is a citizen.`
- **Unknown Fact:** a statement that says that one specific sentence of a template is unknown. You can put such a statement in the knowledge base, where it applies to all scenarios. You can also put it in one `scenario` section.
  - `it is unknown whether *a payment* is in respect of claim 01.` This statement sets the second argument to 'claim 01', and it keeps the first argument open. The synonyms `it is assumed whether ...` and `it is assumable whether ...` have the same meaning.
- **Negated Fact:** in a `scenario` section, a statement that one sentence of a template is *not* true: `it is not the case that`, followed by the sentence.
  - `it is not the case that portsmouth water limited is outside the water undertaker class.`

  While the scenario is loaded, the system does not prove the sentence and does not assume it. This is also true when the template has the `; unknown` addition. With such a statement, a scenario says that a finding had the opposite result. In the knowledge base, a sentence that starts with the same words is an integrity constraint (§3.3). In a rule, `it is not the case that` stays a condition (§4).

### 3.1 Rule Sections
You can put the rules of a knowledge base into named **sections**, but this is not necessary. A section marker is a line of this form:
```le
section <name> is:
```
Each rule, and each fact, that follows the marker is in the section `<name>`, until the next marker. The system records the section of each rule in `le_source_section/2` (see §13). A section name is only a label: it does not change how the rules operate when the system answers a query.

Conventions:
- When a knowledge base has no section markers, all its rules are in the default section **`main`**.
- The names **`applicability`**, **`question`** and **`remedy`** are reserved for the decision skeleton (§17.4). The three names do not change how the system answers a query. But when a query fails, the system reports the failure against these names.
- The rules before the first section marker are also in **`main`**.

There is a short form for a frequently used section called `annexes`:
```le
the annexes to the contract are:
```
This line is exactly the same as `section annexes is:`. The synonym `the annexes to the knowledge base are:` has the same meaning.

Example:
```le
the knowledge base example includes:

a customer is preferred if the customer is loyal.   % belongs to section 'main'

the annexes to the contract are:

rule extra:
a customer is loyal if the customer is old.         % belongs to section 'annexes'
```

### 3.2 Query bodies
The system reads the body of a `query <name> is:` section **exactly as it reads
the body of a rule**. The body is a full condition, and not necessarily one
sentence. The body can join conditions with the operators of §4:

- **Conjunction / disjunction** with `and` / `or`. The conditions share their
  variables, so the same name refers to the same individual:
  ```le
  query both is:
      a person is happy
      and the person is healthy.
  ```
- **Negation** with `it is not the case that …`. As in the body of a rule, the
  negated goal goes on a separate indented line:
  ```le
  query safe is:
      a person is happy
      and it is not the case that
          the person is sad.
  ```
- **Universals** with `for all cases in which … it is the case that …`. Use the
  same indented shape as in rules (see §4 and `examples/.../subset.le`):
  ```le
  query all_happy is:
      for all cases in which
          a person is a dragon
          it is the case that
          the person is happy.
  ```

Usually, a query is one sentence, for example `which dragon is happy.` Such a query
operates as before. For a query of several conditions, the system writes each answer
from the words of the query, with the values that it found for the variables:
`"bob is happy and bob is healthy"`.

> The layout rules of the body of a rule also apply here. A negated sentence, and
> each part of a `for all cases`, must be on a separate indented line. If you
> write all of `… and it is not the case that the person is sad` on one line,
> the system does **not** separate the negation (rule bodies have the same limit),
> so put the negated sentence on the next line.

### 3.3 Integrity constraints: `it must not be true that …`
An **integrity constraint** says that some conditions must never be true at the same
time; it is also called a *denial*. A constraint is written in the knowledge base.
It is similar to the body of a rule, but nothing is concluded from it. The same
sentence is correct in all target languages:
```le
it must not be true that
    a person is resident in a country
    and the person is resident in a second country
    and the country is different from the second country.
```
You can also start a constraint with `it is not the case that`. The two sentences
have the same meaning, so you can choose the one that reads better:
```le
it is not the case that
    a person is resident in a country
    and the person is resident in a second country
    and the country is different from the second country.
```
In a scenario, `it is not the case that` states a negated fact instead (§3), and it
takes one sentence. With several conditions there, the system reports the error
`negated_conditions_in_scenario`: write one negated fact for each sentence that is
not true, or move the sentence to the knowledge base.

What a constraint does depends on the target language:
- **Prolog target**: a constraint checks what an answer **assumes**, that is,
  the templates that have the `; unknown` addition in §2. (Reasoning that assumes what
  it cannot prove is called abductive logic programming.) When the system finds an
  answer because it assumes something, it keeps the answer only when the case agrees
  with all constraints. For this check, the system takes the assumptions as true and
  assumes nothing else; each thing that is not stated and not assumed is false, so
  a constraint can use `it is not the case that`.
  - When the negation of an assumable thing breaks a constraint, the
    system **repairs the answer with more assumptions**. An example is the
    constraint `it must not be true that a person is married to a second person and it is not the case that the second person is married to the person`.
    When the system assumes that dan is married to erin, it then also assumes that
    erin is married to dan. The answer lists the two unknowns.
  - In all other cases, the system **rejects the answer**. With the first
    constraint above, the system cannot assume that alice, who lives in Spain, is
    resident in France, so it does not give alice as a person who pays tax
    in France.
  - When the **facts** of a case break a constraint without an assumption, and
    no assumption can repair the case, the case is **inconsistent, and nothing
    follows from it**: no query has an answer. The explanation of the empty
    answer is the constraint, together with the proof of its conditions ("the case
    breaks a constraint …").
  - Constraints do not change other things: ordinary `if` rules, queries, and the
    definite answers of consistent cases. A program with no constraints operates
    exactly as before constraints existed.
- **s(CASP) target**: the system writes each constraint as a global
  constraint, `false :- Conditions.`. Each model must agree with this constraint,
  and so must each set of assumed sentences (`#abducible`). A caution: s(CASP) 1.1.4
  gives incorrect results for a constraint that still has open variables and uses
  `is different from` together with assumed sentences. The system operates correctly
  on a constraint whose values are all fixed.
- **LPS target**: the same sentence is an LPS constraint on actions and states
  (`d_pre/1`, `le_lps_surface.md` §3.7). In LPS, actions and events are the
  abducibles. The reactive engine and the planner never select an action that
  breaks a constraint.

See `examples/moreExamples/language/unknowns/assumption_constraints.le`. Some
translators bring s(CASP) and Prolog programs into LE (`le_writer:prolog_to_ir/3`).
These translators read a denial, `:- Body.` or `false :- Body.`, as a constraint of
this kind.

## 4. Logical Operators
- **And:** `and` (or a new line with the same indentation)
- **Or:** `or`; grouped alternatives `either`, `any of`, `all of` ([extensions.md](extensions.md) §15.4)
- **Which operator applies first:** the system reads the lines at the same
  indentation from the top. Its own connective joins each line to all the lines
  above it. For example,
  ```le
  a person is eligible
      if the person is a resident
      or the person is a citizen
      and the person is an adult.
  ```
  means (resident or citizen) and adult: the `and` line applies to the two
  alternatives above it. Because a reader can think that it means resident or
  (citizen and adult), the verifier gives a warning each time that an `and` line
  follows an `or` line at the same indentation. To stop the warning, use the
  indentation to show the meaning that you intend:
  - for resident or (citizen and adult), indent the `and` line below the `or`
    line that it is part of;
  - for (resident or citizen) and adult, indent the `or` line below the line
    that it is an alternative to, and do not move the `and` line.

  An `or` line that follows an `and` line causes no warning: `a` / `and b` /
  `or c` means (a and b) or c, as most readers expect.
- **Otherwise:** a line that starts with `otherwise` starts a new alternative, which applies only when all the earlier alternatives fail (§17.2).
- **According to:** `<condition> according to <source>` proves the condition only from the evidence of that source (§17.5).
- **Negation:** `it is not the case that` or `not the case that`
  - `it is not the case that *a person* is a citizen`
  - `not the case that *a person* is a citizen`
- **Conditional Negation:** `unless`
  - `Head if Body unless Condition.` (The same as `Head if Body and not Condition.`)
- **Universal Quantification:**
  ```le
  for all cases in which
      <condition 1>
      <condition 2>
  it is the case that
      <consequence>
  ```

## 5. Aggregates
An aggregate calculates one value from a full set of answers.
- **Operators:** `sum`, `count`, `average`, `min`, `max`, `list`
- **Syntax:** `<ResultVar> is the <Op> of each <Var> such that <Goal>`
- **Example:** `*Total* is the sum of each *Amount* such that *the account* has *Amount*`
- **Lists:** `L is the list of each A such that the customer pays A` gives the
  answers themselves, as a list. The values stay in the sequence in which the
  system finds them. This is the sequence of the facts and rules that give them. When
  the system finds a value twice, the value is in the list twice. The list of
  nothing is the empty list, `[]`. An answer shows a list with commas between its
  values: `[50, 20, 50]`. (In other languages: `a lista de cada`, `la lista de cada`,
  `la liste de chaque`, `la lista di ogni`, `die Liste von jedem`.) See
  `examples/moreExamples/language/aggregates/lists.le`.
- **Nothing to aggregate:** when no answer agrees with the goal, the sum and
  the count are 0, and the list is `[]`. The minimum, the maximum and the
  average of nothing do not exist, so the condition fails and the rule gives
  no answer. (Before 29 September 2026 these values were 0, so "the first
  payment after the deadline" was time 0 when there was no such payment.)
- **Scope:** the conditions of `such that` are the lines that are indented below it.
  A line at the level of the aggregate itself (`and N > 3`) is a condition that
  comes after the aggregate. The same is true where the aggregate is the first
  condition, on the line of the header
  (`the total is large if N is the sum of each I such that`, and in LE for LPS
  `if … then` and `when … then`). It is also true in a query section, whose body
  can start with an aggregate:
  ```le
  query total is:
      a number N is the sum of each I such that
          a person pays I
      and N > 12.
  ```
- **Name the thing first.** Examine
  `the capped amount for a claim component is an amount P if P is the max of each V such that the payable benefit for the claim component is V`.
  Here, no condition before the aggregate says which claim component, so the
  aggregate uses the benefits of all components together, and the rule gives one
  answer, for no specific component. Name the component first:
  `if a claim has the claim component and P is the max of each V such that ...`.
  The verifier gives a warning for the first form (`unbound_aggregate_variable`).
- **Answers and explanations** show an aggregate as a sentence, with the value
  that the system found and the conditions:
  `15 is the sum of each I such that a person pays I`. When a noun names the thing
  that the aggregate counts or adds, the sentence uses `the <noun>` in those
  conditions: `2 is the count of each amount such that bob owes the amount`.

## 6. Variables and Constants
- **Variables:**
  - Explicit: `*my variable*`
  - Implicit: `a person`, `some person`, `each person`, `which person`, and also
    `the person`, but **only as a back-reference**: see §6.0.
  - Special: `who`, `what`, `when`, `where`

### 6.0 Definite descriptions: back-reference or global constant
An **indefinite** phrase (`a person`, `an amount`, `some rabbit`) *starts* a
variable. A **definite** phrase (`the person`, `the white rabbit`) never starts a
variable. A definite phrase is a variable only when the *same sentence* started a
variable with that name before. Otherwise, the definite phrase is the name of a
**global constant**. A global constant is the one individual that the phrase refers
to, written with its article (`the white rabbit`). It is the same individual in all
rules, scenarios and queries of the program.

```le
a rabbit is in a hurry
    if the rabbit is late for an appointment.       % "the rabbit" = the head's variable

a person falls down the rabbit hole
    if the person follows the white rabbit          % "the white rabbit" = a constant,
    and the white rabbit is late for the tea party. % and so is "the tea party"
```
The second rule is about **one** rabbit. A scenario fact
`the white rabbit is late for the tea party` is about the same individual, because a
definite phrase in a scenario was always a constant. See
`examples/moreExamples/language/templates/white_rabbit.le`.

Important results of this rule:
- The sequence in a sentence is important, not only the presence of the name. The
  phrase that starts the variable must come first. The system reads the head of a
  rule before its conditions, and it reads the conditions from left to right. LE is
  usually written in this sequence.
- A back-reference with an incorrect spelling (`the peron`) no longer becomes a
  variable that matches all things without a message. It becomes a constant that no
  other part of the program uses, so the rule never applies.
- To use a definite phrase as a variable that nothing starts, name it
  explicitly: `*the white rabbit*` (§6.1).

### 6.1 Variable names and types
A variable phrase can have a **name** and a **type**, so that several variables can share a type and still be distinguished:
- **Type** = the **head noun** of the phrase. The full phrase is the **name** of the variable. The name decides whether two phrases are about the same thing, and the system shows it on the screen.
- **Leading qualifier:** an ordinal (`first`, `second`, …, `tenth`), or one of `other, another, new, previous, next, current, last, same, original, single, given`, before the noun. A qualifier marks a variable of the same type but distinct from the other variables, so `a first person` and `a second person` are **two different variables, both of type `person`**, and the system accepts a `person` value in each of the two places.
  - `*a first person* greets *a second person*`: two `person` arguments. See `examples/moreExamples/language/templates/named_vars.le`.
- **All-caps id convention:** a short name at the end, one capital letter or a short word in capital letters, is the name of the variable. The noun or nouns before the name are the type. `a person X` and `a person Y` are two different variables of type `person`. The same is true for `a number N` and `a date D`.
- **Real multi-word types** (with no leading qualifier and no id at the end) stay complete. For example, `a bodily injury` has the type `bodily injury`, and `a repair cost` has the type `repair cost`.
- **A maximum of five words.** After the article, a variable phrase has at most five words, not counting a leading qualifier: `a second final contract signatories party list` is a variable (the qualifier `second` and five words of type). The system reads a longer phrase as words, that is, as a constant.
- When the *same* phrase occurs again (`a first person` … `the first person`), it refers to the same individual, as in §2.

### 6.2 Type checking
The system uses the **type** of a variable (§6.1) to reject values that are not of that type. The check is **late**: it occurs when the argument has a value. It is also **tolerant**: it rejects a value only when there is a clear conflict, and it always accepts a value whose type is unknown. The system looks for `is_a` facts in the **knowledge base**, and also in the scenario facts of the current **session**.

- **Instance values.** A value has a known type when an `is_a` fact, such as the scenario fact `this payment is a payment`, gives that type. The system accepts such a value in a place of type `T` only when the value *is a* `T`: directly, through the `is_a` taxonomy, or because the head nouns are the same. For example, the system **rejects** a value that is declared a `payment` in a place for an `amount`. The system accepts a value with **no** known type in all places.
- **Type values.** A value can itself be a *type*, as in taxonomy reasoning (`*sub* isa *super*`). Such a value must be a sub-type of the type of the place, but only when the type of the place is part of the ontology, that is, when something is a `T`, or `T` is a something. A placeholder type such as `super`, which nothing is and which is not above or below another type, sets no requirement, so the system accepts a real type such as `dragon` in that place.
- **Universal types.** `any`, and the universal types `thing`, `object`, `entity`, `asset`, `element`, accept all values.
- **Separate the rules that conclude the same relation.** When the heads of two rules conclude one relation but declare **different argument types**, the type keeps the rules separate. For example, take these two prepositional bridges:
  ```le
  a payment in respect of a claim if the payment is in respect of the claim.
  an amount  in respect of a claim if the amount  is in respect of the claim.
  ```
  The fact `this payment is in respect of this claim`, together with `this payment is a payment`, matches **only** the first rule, because the head of the second rule asks for an `amount` and rejects `this payment`. The system checks the head of a rule in this way **only when the templates do not agree** about the type of a place. Here, the first argument is a `payment` in one template and an `amount` in the other template. When the templates agree, the type cannot distinguish one rule from the other, so the system does not check the head. A single `affiliate` template is an example: a `company` can correctly operate as an `affiliate`.
  The two templates are still one predicate: only the head of a rule is checked. A condition or a query that tells the two kinds apart by the name alone, such as the query `which payment is in respect of which claim`, also matches the facts and conclusions about amounts, and the verifier warns about it (`homonym_templates`). The two bridge rules alone do not give this warning, because each conclusion names its kind.

In an explanation, the system shows a type check as the statement that it checks, for example `this payment is a payment`.

- **Constants:**
  - Proper names: `Alice`, `Bob`
  - Strings: `"Hello"`, `'World'`
  - Numbers: `42`, `3.14`
  - Dates: `2023-10-27`

### 6.3 A variable in a fact: "each", not "one"
An indefinite phrase (`a person`, `an amount`, `some person`) starts a variable in
all sentences. The meaning of the variable changes with the position of the phrase:

- **In a condition of a rule**, a variable that is not in the conclusion has the
  meaning "there is one". `a person is happy if the person owns a cat` is true when
  the person owns one cat or more.
- **In the conclusion of a rule, and in a fact**, a variable has the meaning "each".
  The fact `a person likes cats.` says that each person likes cats. The fact
  `some person likes cats.` has the same meaning, although in English "some" does
  not mean "each". The query `42 likes cats` succeeds with each of the two facts.

LE has no fact with the meaning "one individual, whose name is not known, likes
cats". With the Prolog target, each variable of a fact or of a conclusion applies to
all values. To say that one such individual exists, give a name to the individual:

```le
person one likes cats.
```

To say that the sentence is true for each individual, write a rule with a
condition, so that the reader sees that the sentence is general:

```le
a person likes cats
    if the person is a resident.
```

The verifier gives a warning for a fact with a variable (`single_variable_fact`),
in the knowledge base and in a scenario. The verifier also gives a warning for a rule
when no condition names a variable of its conclusion
(`unnamed_conclusion_variable`): `a person likes cats if the weather is fine.` has the
meaning "each person". See [Warnings](../guide/warnings.md).
`any person` is not a variable. The system reads the two words as the name of one
individual.

Do not use `some` in a fact or in the conclusion of a rule. Another system that
reads LE can give `some` the meaning "there is one" in these positions, and then the
same program gives different answers in the two systems. A program that names its
individuals gives the same answers in the two systems. An example is
`examples/moreExamples/collections/logical-thinking-talk/leniency.le`. Its scenarios
name `the non-aggressive attitude`, and two facts about that attitude are about the
same attitude.

## 7. Arithmetic and Comparisons
- **Math:** `+`, `-`, `*`, `/`, `( )`, integer division `//` and remainder `mod` (`S = B // 3 + B mod 3`). Contract code that keeps a fixed number of decimals uses this arithmetic. (For example, contracts on Ethereum keep an amount as a whole number of a small unit: 1 ether is 10^18 wei.)
- **Functions:** the arithmetic functions `ceiling`, `floor`, `round`, `truncate`, `integer`, `abs`, `sign` and `sqrt` each take one argument in brackets, and `min` and `max` take two (below), as in `the result is the multiple * ceiling(the amount / the multiple)`. Prolog calculates them with `is/2` while the query runs.
- **Constants and functions as operands:** the name of a constant (§2.3) and a function written without its last place (§2.4) can be operands, as in the condition `the amount = the price of a cup with capacity 200 ml + the fee`.
- **Comparison:** `=`, `>`, `<`, `>=`, `<=`, `==`, `!=` (`==` is `is equal to`, `!=` is `is different from`). A formula can be on **each side**: `N mod 3 = 2`, `2 = N mod 3`, `N mod 3 == 2` and `N mod 3 is equal to 2` all calculate `N mod 3` and compare the numbers. When one side has no value yet, `=` gives it the value of the other side, as in `R = N mod 3`. The system compares values that are not formulas (names, pieces of text, dates) exactly as they are written.
- **Variable names in expressions:** in an arithmetic expression, the system takes a word as a variable only when the word is an **id**. An id is one capital letter, or a short word in capital letters (see §6.1), as in `ENT = ETI * ATR - TO`. A descriptive word in lower case or mixed case, such as `amount` or `exposure`, is part of a *type* and not a variable name, so in an expression it is not the same thing as a variable of the head of the rule. Use ids (for example `EXP`, `IAOR`, `A`) for variables in arithmetic.
- **System Templates:**
  - `*V1* is equal to *V2*`
  - `*V1* is greater than or equal to *V2*` (for numbers)
  - `*V1* is less than or equal to *V2*` (for numbers)
  - `*V1* is greater than *V2*` (for numbers)
  - `*V1* is less than *V2*` (for numbers)
  - `*V1* is after or equal to *V2*` (for dates)
  - `*V1* is before or equal to *V2*` (for dates)
  - `*V1* is after *V2*` (for dates)
  - `*V1* is before *V2*` (for dates)
  - `*V1* is *V2* days after *V3*` (for dates and numbers)
  - `*V1* is *V2* months after *V3*` (calendar months, for dates). When V3 and
    V2 are known, the system calculates V1. It keeps the day of the month if the
    later month has that day, and otherwise uses the last day of the
    month (31 August plus 6 months is 28 February). When the two dates are known,
    the system calculates V2 as the number of FULL months between them (28 February
    is 6 months after 28 August, but 27 February is only 5 months after it). Write a
    deadline as
    `a limit is 6 months after the date and the other date is before or equal to the limit`.
    Do not write it as "183 days": six months after 28 August is 184 days later.
  - `*V1* is known`
  - `*V1* is the case` (V1 is a sentence). This template proves the sentence that a
    variable holds: `the sentence is the case`. `lib/deontic.le` uses this template
    to check the content of an obligation.
  - `*V1* is in *V2*` (V1 is one of the members of the list V2)
  - `the minimum of *V1* and *V2* is *V3*` (for numbers)
  - `the maximum of *V1* and *V2* is *V3*` (for numbers)
- **`min` and `max`** take two arguments in brackets, separated by a comma:
  `the payment = min(the amount after the excess, the limit)`. They are also
  arithmetic functions, so their arguments can be formulas, functions (§2.4)
  and constants (§2.3), and one can be inside the other:
  `P = min(max(R - the excess, 0), the limit)`. A word `min` or `max` that
  no bracket follows is an ordinary word. The conditions
  `the minimum of A and B is C` and `the maximum of A and B is C` mean the
  same and stay valid, but LE for LPS cannot translate them: write `min`
  and `max` in a program for LPS. The amount phrases of §18.4 (`up to`,
  `less`, `whichever is the less`) are written as these functions.

### 7.1 Date Handling and Comparisons
Logical English uses a date as a value of its own kind, the same as a number or a name:
- **Representation:** the system identifies a date when it reads the document. Internally, it keeps the date as a term of the form `date(Year, Month, Day)`, for example `date(2021, 10, 9)`.
- **Type System:** `date` is an ordinary type. When a template declares a variable such as `*a date*`, the system itself adds the type `date` to the types of the program, as it does for the type of each place of a template (`le_type/1`, §13).
- **Comparisons:** built-in templates compare two dates by their sequence in time:
  - `*V1* is after *V2*` (maps to `le_gt`)
  - `*V1* is before *V2*` (maps to `le_lt`)
  - `*V1* is after or equal to *V2*` (maps to `le_ge`)
  - `*V1* is before or equal to *V2*` (maps to `le_le`)
  Each of these templates becomes one of the standard comparison operators of Prolog (`@>`, `@<`, `@>=`, `@=<`). These operators compare `date(Y, M, D)` terms in the correct sequence of time.

## 8. Taxonomy (Ontology)
- **Is-a hierarchy:** `<Subtype> is a <Supertype>` or `<Subtype> is an <Supertype>`
- **Example:** `a student is a person.`

## 9. Ignorable Words
When the system compares a sentence with a template, it ignores some filler words, so that you can write the sentence in a natural way:
- `a`, `an`, `the`
- `is`, `are`, `was`, `were`
- `has`, `have`, `had`
- `do`, `does`, `did`, `been`

## 10. Comments
- **Line Comments:** `%` or `#`. Before the first sentence of the program (the one that names the target language) only `%` is a comment: a `#` line there is reported as an unknown section.
- **Block Comments:** `/* ... */`

**Notices.** A comment that starts with one of the words `Copyright`, `©`, `(c)`,
`Licence`, `License`, `Licensed under`, `Disclaimer`, `Legal notice` or
`SPDX-License-Identifier:` is a **notice**. The other languages have their own words
(category `notice` of `i18n/keywords.csv`). A notice continues to the next empty
comment line and has no effect on the program. Use a notice to give the
copyright, the licence or a disclaimer of the program:

```le
% Copyright 2026 Example Ltd. All rights reserved.
% Licensed under the Apache License, Version 2.0.
%
% A usual comment.
```

A readable document of the program (File > Save as a Readable Document) leaves out
the usual comments, because a comment can be a private note of the author, but it
always shows the notices. See
[Readable documents](../guide/readable-documents.md).

## 11. Meta-Templates
A template can take a full sentence as one of its arguments.
- **Keywords:** `says`, `that`
- **Example:** `*the act* says that *the person* is liable.`
- **It is the case that:** starts the consequence of a universal quantification, or puts a statement inside it.

## 12. Testing and Expectations
A scenario can state the answers that a query must give. The test runner then checks these answers.
- **Syntax:** `<QueryName> expects answers ["Answer 1", "Answer 2"] and unknowns ["Unknown 1"].` (The `and unknowns [...]` part is optional. The word `answers` is also optional.)
- **The answers, with all unknowns:** `<QueryName> expects answers ["Answer 1"] and any unknowns.`
  Without an `and unknowns [...]` part, an expectation also says that the
  answers do not depend on unknowns. With `and any unknowns`, the test checks only
  the answers: an answer that depends on unknowns passes, whichever unknowns they
  are. Use this form when you expect a change in what an answer depends on, but no
  change in the answer, for example in a program whose conditions are not all
  translated into rules yet.
- The expectation names the query directly. Do **not** put
  `query` before it. (The system reports a section keyword at the start as a
  misplaced expectation.)
- **Flip queries** (§17.7) state their expected minimal change sets: `<QueryName> expects changes [["add: <fact>"], ["remove: <fact>", "add: <fact>"]].`
- **When they run:** the test runner (`runTests`, `runTestsFor/2`) runs all
  expectations. Verification, which occurs each time that the editor loads a
  program, also runs the expectations, in a limited time (the Prolog setting
  `le_verify_tests_seconds`, 5 seconds by default). When the time ends, the system
  stops the test that is running. The system reports the tests that did not run,
  and the test that it stopped, once, as a `tests_not_run` warning, so a
  program with many scenarios, or with one slow test, still opens quickly. The test
  runner runs all tests in full.
- **Numbers with decimals.** When an expected number has decimals, an answer passes
  if its number rounds to the expected number at that number of decimals:
  `["the minimum monthly repayment is 2398.20"]` passes when the answer is
  2398.2021006110276. A tester writes an amount to the cent, as the test cases of
  other rule systems do. (Oracle Intelligent Advisor compares a currency as it shows
  it.) The arithmetic of the system keeps all digits. The system compares the exact
  text first. It still compares a whole number (`2398`) exactly.
- **Example:**
  ```le
  scenario alice is:
      John is born in the UK on 2021-10-09.
      one expects answers ["John acquires British citizenship on 2021-10-09"] and unknowns ["John is a good person"].
      two expects ["John is a British citizen"].
      three expects ["John acquires British citizenship on 2021-10-09"] and any unknowns.
  ```

## 13. System Predicates
Logical English gives several built-in predicates. These are named relations that the system itself defines. A program uses them through the `prolog` keyword (§15.6). With these predicates, a program can also ask questions about itself.

- **`le_my_kb(KB)`**: gives `KB` the name of the knowledge base that runs.
- **`le_my_id(ID)`**: gives `ID` the identifier of the rule or fact that the system uses.
- **`le_type(Type)`**: true when `Type` is a type that the ontology or the templates define.
- **`is_a(Subtype, Supertype)`**: true when `Subtype` is below `Supertype` in the taxonomy.
- **`le_source_element(RuleID, Designator, Goal)`**: says which condition of a numbered rule each designator (such as `1.1.a`) refers to.
- **`le_source_section(SectionName, RuleID)`**: gives the section of each rule (see §3.1). A rule with no section marker above it is in `main`.
- **`le_source_info(Ref, Start, End, ID)`**: gives the location in the source file (the first and the last character), and the identifier of the rule or fact.
- **`le_issue(Severity, Type, Description, Fix, Start, End)`**: one problem that the system found when it read or checked the program. The problem is an error or a warning.
- **`le_dict(dict(FunctorArgs, NamedTypes, WordsAndVars))`**: holds a template in the internal form of the system.
- **`le_kb(Name)`**: holds the name that the source gives to the knowledge base.
- **`scenario(Name, Facts)`**: holds the facts of a named scenario.
- **`query_info(Name, Goal, Items)`**: holds the data that the system has about a named query.
- **`le_expected(QueryName, ScenarioName, ExpectedAnswers)`**: holds the answers that a query must give in a scenario.
- **`ontology(Content)`**: holds the ontology section exactly as you wrote it.

## 14. Included Resources
A Logical English program can include other LE programs with an `includes these resources:` header.
- **Syntax:**
  ```le
  the knowledge base myKB includes these resources:
      Resource1, Resource2.
  ```
- **Resources:** a resource is a file path relative to the program (for example `royal_family`), or a web address (`https://le2.logicalcontracts.com/source/royal_family`). It is not necessary to write `.le` at the end.
- **Behavior:** the system adds the included rules, facts, templates and ontology to the knowledge base that includes them. It uses them when it answers a query. It ignores the scenarios and the queries of an included resource. To get the scenarios and the queries of a file, use `includes these scenarios:` (§14.3).
- **Transitivity:** an included resource can include other resources. There is a limit on the length of the chain (the Prolog setting `le_include_max_depth`, 5 by default). When a resource is included twice, or when there is a circle of includes, the system finds the problem and skips the resource. The system finds the path of each resource **relative to the file that includes it**. That is, the path is relative to the folder of that file, or to its folder on the web.
- **Local-path restriction:** a resource can be a file on the same computer. You can include such a file only when it is below the folder of the file that includes it, or when it is a file that all users can read on the server, as `restricted_paths` permits. This restriction does not apply to a resource at an `http(s)` address on another computer.
- **Source positions:** each included `.le` resource has its own range of character positions. The system moves the positions of the characters of the resource into that range (a multiple of `le_grammar:resource_offset_unit/1`, one range for each resource, `le_kbs:resource_base/2`). So the system never confuses the records for a resource (where a rule starts and ends, the identifier of a rule, a condition, a problem, and a note of the origin of a fact) with those of the document that includes it. Each reply of the `/leapi` address of the server marks a range in a resource with `resource`, `resourceExample`, `resourceLine`, `resourceStart` and `resourceEnd` (`le_kbs:annotate_resource_ranges/2`). For a step of an explanation, a node of the graph and *Show definition*, the editor then opens the resource at that line in a new tab, instead of selecting text in the document on the screen. The editor shows the problems of a resource on the `includes these resources:` section. A printed message gives the file and the line, `(apparel.le, line 53)`.

### 14.1 Prolog resources (`.pl`)
A resource whose name ends with `.pl` (a file or a web address) is a **Prolog resource**. Such a resource gives an LE knowledge base a file of Prolog facts and predicates, for example a large lookup table. The LE program uses that file through a *thin layer*: a small number of templates, and rules whose conditions are `prolog` goals (§15.6). The main program includes the layer, and the layer includes the `.pl` file:
```le
% layer.le
the knowledge base layer includes these resources:
    postcodes_facts.pl.
the templates are:
    *a postcode* is in *a region*.
the knowledge base layer includes:
    a postcode is in a region if
        prolog postcode_region(the postcode, the region).
```
- **The system only stores the clauses of the file. It never runs the file** (it never uses `consult`). It stores the clauses in a separate module, with a name from the content of the file. A reasoning session then imports that module. During the load, the system obeys only three directives: `dynamic/1`, `discontiguous/1` and `use_module(library(...))`. It removes a `:- module(...)` directive, with a warning, and it loads the clauses that follow. It skips all other directives, with a warning. So a `.pl` file from another location cannot run code just because a program includes it.
- **Safety while a query runs:** `library(sandbox)` checks each goal of a `prolog` condition before the goal runs. The check lets the predicates of LE itself run, because they only read data and change nothing. An installation that trusts its programs can stop the check by setting the Prolog setting `le_sandbox_prolog` to `false`.
- **One load:** the system loads a `.pl` file again when the time of the last change of the file is later. It gets a `.pl` file at a web address once for each run of the server, so when you edit the LE program, the system does not load a large file of facts again.
- See `examples/moreExamples/language/includes/prolog_resources/` (postcodes: main → thin layer → facts `.pl`).

### 14.2 Shipped libraries (`lib/`)
A library is an ordinary LE resource in `lib/`. The system copies a library into the
folder of the program that includes it (`le_migration:copy_library/2` does the copy
for the translators), so a program and its libraries are in one directory.
- **`lib/temporal.le`** (+ `temporal.pl`): dates, periods and lock times.
  The library has
  `the age on *a date* of someone born on *a birth date* is *a number*`,
  full years / months / days between two dates,
  `*a later date* is *a number* years after *a date*`, `... calendar months after ...`,
  `*a date* is in the period from *a start date* to *an end date*`,
  `*a date* is within the last *a number* months before *a reference date*` (and
  `days`), the first and last day of a month, the year / month / weekday of a date,
  leap years, and Bitcoin lock times
  (`the lock time *a number* is a block height` / `is a time`,
  `block *a height* is at least *a number* blocks after block *a first height*`).
  Each template is answered by the predicate of `temporal.pl` with its name, so
  the library is part of core LE. In a program that includes the
  library, the verifier does not report the templates of the library as untested.
  The library also calculates with lengths of time in the ISO 8601 form
  (`"P12M"`, `"P20D"`, `"PT72H"`):
  `*a later date* is the period *a duration* after *a date*` (and `before`),
  `the occurrence *a number* of every *a duration* after *a date* is *a later date*`,
  `*a date* is a date of every *a duration* from *a start date* in the period from *a first date* to *a last date*`
  (the dates of a rhythm), and `the day *a text* in the year *a number* is *a date*`
  (a date without its year: "30 September"). A **moment** is a date with a time of
  day, written as a text the ISO way (`"2026-03-01T14:30"`):
  `*a later moment* is the period *a duration* after the moment *a moment*` is exact to
  the minute, and `*a moment* is before the moment *a second moment*`,
  `*a moment* is not later than the moment *a second moment*` and
  `the date of the moment *a moment* is *a date*` compare and convert. Added to a date
  without a time of day, hours count as whole days, rounded up, and
  `*a duration* counts hours as whole days` says when.
  `the occurrence *a number* of every *a duration* from *a start date* up to *a day* is *a date*`
  gives the occurrences of a rhythm that are due by a day, and the next one.
  See `testing/fixtures/temporal/uses_temporal.le`.
- **`lib/text.le`** (+ `text.pl`): pieces of text.
  `the joining of *a list* is *a text*` (the items of the list one after the other,
  a number without a `.0` at the end, a date as 2026-10-15),
  `the text of *a value* is *a text*`, `the length of *a text* is *a number*`,
  `*a text* contains *a part*`, `*a text* ends with *a part*` (`starts with` is part
  of LE itself, §7), `*a text* split at *a separator* has the part *a part*` (each
  piece between two separators, without the spaces at its ends: the levels of a
  shop's category "toys & hobbies > remote control toys", split at ">"). The rule systems that the translators read make messages and
  HTML in this way (in Oracle Intelligent Advisor: `"Feedback for " + the parent form`,
  `Contains(the screen, "&")`). See
  `testing/fixtures/libraries/uses_text_maths_lists.le` (run by
  `testing/test_text_maths_lists_libs.pl`).
- **`lib/maths.le`** (+ `maths.pl`):
  `the power of *a number* to *an exponent* is *a result*`. The expressions of LE do
  not have a power operation (for example, the repayment of an annuity:
  `the power of 1.005 to -360`).
- **`lib/feel.le`** (+ `feel.pl`): the built-in functions of FEEL, the expression
  language of DMN, that the other libraries do not have. The DMN translator uses it
  (`integrations/dmn.md`). The library has a date written as text
  (`the date written as *a text* is *a date*`), a date from its parts, the day of the
  month, substrings and case, the functions of a list (count, sum, minimum, maximum,
  mean, median, product, the item at a position, a sublist, the distinct values,
  flattening, concatenation, union), the rounding modes of FEEL that
  `lib/rounding` does not have (away from zero, toward zero, half toward zero),
  `*a number* is odd`, `*a number* is even`, and FEEL's `all()` and `any()` with
  three values (`the conjunction of the list *a list* is *a truth value*`: no value
  when an item is not a truth). Each template that gives one value is a function
  (§2.4). See `testing/fixtures/feel/uses_feel.le` (run by
  `testing/test_feel_lib.pl`).
- **`lib/sheet.le`** (+ `sheet.pl`): Excel's tests on the values of cells, for the
  twins of spreadsheets (`integrations/spreadsheets.md`): `*a value* is numeric`,
  `*a value* is text`, `*a value* comes before *a second value* in the order of the
  sheet` (and `comes after`; every number comes before every text, as in Excel),
  `*a value* is identical to *a second value*`, `*a number* is numerically equal to
  *a second number*`, and `*a value* counts in arithmetic as *a number*` (a number
  as itself, TRUE as 1, FALSE as 0, a text of digits as its number). See
  `testing/fixtures/libraries/uses_sheet.le` (run by `testing/test_sheet_lib.pl`).
- **`lib/lists.le`** (+ `lists.pl`):
  `*a list* is *an item* followed by *a second list*`. With this template, you can
  make a list one item at a time, in each direction (for example, the payments of a
  loan from the first to the last, each payment from the payment before it). The
  library also has `the only element of *a list* is *a value*` (a list of exactly
  one), `the first element of …`, `the last element of …`, and `the value or
  nothing of *a list* is *a value*`: the value of a list of one, else the name
  `nothing` (an input that has one value or none). See
  `testing/fixtures/libraries/uses_objects_lists.le` (run by
  `testing/test_objects_lists_lib.pl`).
- **`lib/objects.le`** (+ `objects.pl`): `the object built at *a site* with *an
  input* … is *a value*`, with up to eight inputs. A rule names a new thing that it
  builds from values it has: the same site with the same values is the same object,
  so two objects are compared by their contents. An object that no rule has built
  is not invented. The Rune twins use it for the objects that Rune's constructors
  build.
- **`lib/scales.le`**: a marginal scale (a tax schedule in brackets).
  `the part of *an amount* between *a lower bound* and *an upper bound* is *a part*`
  is a function: the part of the amount above the lower bound and not above the
  upper bound. A program states its brackets as a decision table, one row for each
  bracket, and adds the tax of each part with `the sum of each … such that`; the
  comment at the top of the library shows the rule (the French income tax scale,
  `testing/fixtures/le/renewal/scales_test.le`).
- **`lib/deontic.le`**: obligations, permissions and prohibitions (the
  deontic pattern library). The library has
  `it is obligatory / permitted / forbidden for *a party* that *a sentence*` (or
  `*a party* is obliged / permitted / forbidden that *a sentence*`),
  `the obligation (prohibition) of *a party* that *a sentence* is violated`,
  `*a party* complies with the obligation that *a sentence*`,
  `*a party* is in breach`. A program concludes the deontic statements. The library
  says when a statement is violated: the sentence of an obligation is not the case,
  or the sentence of a prohibition is the case. The reparation of a program is a rule
  that concludes a new obligation from a violation:
  `it is obligatory for a person that the person pays 200 penalty units if the prohibition of the person that the person engages in a credit activity is violated`.
  A right: `*a party* has the right that *a sentence*` is a permission of the
  holder, and `the right of *a party* that *a sentence* binds *a second party*`
  makes the obligation of the second party (the correlative duty).
  The library says nothing about time. It says who has an obligation, and what is
  violated, in one case. The translator for LegalRuleML (`migration/legalruleml/`) writes
  its programs with this library.
- **`lib/lomo.le`** (+ `lomo.pl`): the words of LOMO, the Legal Obligation Metadata
  Ontology of the European institutions, and what a LOMO description means: the
  kinds of rule, the links in both directions, who acts in which role, the acts and
  articles of an ELI, the dates of a time specification, rhythms and the calendar,
  who is bound in a case, the conditions of a rule (`the conditions of *a rule* hold
  for *a party*`: they hold until a program writes them, and each answer says so),
  derogation, and the duties of a party (`must perform ... by ...`, `met`, `is late
  with`). The library includes `temporal` and `deontic`. The LOMO translator
  (`migration/lomo/`) writes its registers with this library. See
  [LOMO and Logical English](../integrations/lomo.md).

### 14.3 Scenarios from other files (`includes these scenarios:`)
A program can get its scenarios and its queries from another file with an `includes these scenarios:` header.
- **Syntax:**
  ```le
  the knowledge base tax includes these scenarios:
      cases/2025, cases/edge.
  ```
- **Names of files:** you write the names of the files as for `includes these resources:` (§14). The paths, the limit on the length of the chain, the local-path restriction and the `.le` extension are the same.
- **Behavior:** the system reads all of each file. It keeps the scenarios and the queries of the file, with their `expects` lines. It also keeps all that `includes these resources:` keeps: the rules, the facts, the templates and the ontology.
- **A scenario file can include the rules that it tests.** Write `includes these resources:` in the scenario file; you can then also open the scenario file and run it alone. When the program includes the same rules, the system reads them only once.
- **The scenarios of a resource are not included.** When the scenario file includes a resource, the system ignores the scenarios and the queries of that resource. When the scenario file has its own `includes these scenarios:` line, the system keeps those scenarios too.
- **Order:** the scenarios of the program come first, then the included scenarios. A run that does not select a scenario uses the first scenario.
- **Names must be different.** When two scenarios, or two queries, have the same name, the system shows an error (`included_case_clash`) on the `includes these scenarios:` line. The error gives the two locations, for example `at line 11 and at fee_cases.le, line 8`.
- **Tests:** the tests of the included scenarios run with the tests of the program. The test suite (`runTests`) runs a scenario file only through the program that includes it. It does not run the scenario file alone, because the file can have no rules of its own. This applies when the program is in the same folder as the scenario file, or in a folder above it.
- **The editor:** the list of scenarios shows the included scenarios. *Show definition* on a name of a file opens the file. The editor shows the problems of a scenario file on the `includes these scenarios:` line.
- See `examples/moreExamples/language/includes/scenarios/` (`fee.le` includes the rules of `fee_rules.le` and the scenarios of `fee_cases.le`), and `testing/test_include_scenarios.pl`.

### 14.4 Three ways to use the text of a different file
A document can use the text of another file in three ways, which the table compares.

| | `includes these resources:` | `extends` | Companion `.lps` file |
|---|---|---|---|
| Where you can use it | Plain LE and LE for LPS. | LE for LPS. Plain LE reads the line, but only the LPS checks use it. | LPS2 only. |
| How a document asks for it | A section before the knowledge base. | `the knowledge base X extends B.` | The document does not ask. LPS2 uses `foo.lps` with `foo.le` because the two files have the same name. |
| Where the software is | LE2 `le_kbs.pl`, `fetch_resources/3`. | LE2 `le_kbs.pl`, `fetch_base/4`. The checks are in `le_lps.pl`. | LPS2 `src/edges/lps_le.pl`. |
| What the document gets | The templates, the rules, the ontology, and the resources of the file. For LPS, also the `initially` sentences and the settings. | Only the agreement: the templates, the laws, the constraints and the timeless rules. | LPS and Prolog clauses: `display/2`, `findall`, the settings of the engine. |
| What the document does not get | The scenarios and the queries. | The scenarios, the queries, the `initially` sentences and the settings. | — |
| Special abilities | A `.pl` resource gives Prolog clauses to `prolog` goals (§14.1). Only the LE2 reasoner uses them. The LPS translation does not use them. | `this law replaces law L of B.`, and the warnings `lps_replaces` and `lps_extends_clash`. | — |

`includes these scenarios:` (§14.3) is a fourth way. It gets all that `includes these resources:` gets, and also the scenarios and the queries. For LPS, it also keeps the `initially` sentences of the file, because they describe a case.

### 14.5 A facts background: `the facts background includes these resources:`
A text often does not use the words of the rules: a shop listing says "Tee Shirt" and
"Craft of Weaving: Knit", while the rules read "the kind of the garment is T-shirt" and
"the fabric construction of the garment is knitted". A **facts background** is the knowledge
that connects the two sets of words. The system uses it only when it reads facts from a
text.

**Form.**
```le
the facts background includes these resources:
    background/garment_words, background/garment_presumptions.
```
- Write the names as for `includes these resources:` (§14). A name is a path relative to
  the program, or a web address.
- Each name is an ordinary Logical English program, a **background program**. You can
  open, verify and test a background program alone.
- A program gets the facts background that it names, and also the facts backgrounds
  that its included programs name.

**What the system does with it.**
- **The system does not reason with a background program.** A query, a test, a view and
  an export of the program give the same result as without the section.
- "Write it in English" (see the Scenario Editor guide), the editor's assistant and
  the tools for other assistants use the facts background as follows:
  1. They give the reader (a language model) the scenario templates of the program and
     the **noted templates** of the background.
  2. The reader writes each fact that the text states in a scenario template of the
     program, as without a background. Then the reader also writes what the text says in
     the noted templates, in words close to the words of the text. The reader does not
     guess facts that the text does not state, and does not choose between two values
     that the text gives. The instruction to the reader has an example, taken from the
     background programs: a noted fact, and a fact of the program that the background
     gives from that noted fact.
  3. The system runs each background program on these facts, in the sequence of the
     section. Each program also gets the facts that the programs before it gave.
  4. The system returns only facts of the program's scenario templates. It does not
     return the noted facts.

**The three kinds of templates of a background program.**

| Kind | What it is | Example |
|---|---|---|
| Noted template | What a reader can write from a text. Mark it `; undefined` in the background program. | `*a thing* is called *a name*; undefined.` |
| Own knowledge | Facts and rules of the background. | `*a name* is a word for the kind *a kind*.` |
| Shared template | A template of the main program, with the same words. The background rules conclude it. | `the kind of *a garment* is *a kind*.` |

The values of a noted fact are compared in lower case. Write the words of a background
program in lower case: `"tee shirt" is a word for the kind T-shirt.`

**Where each fact comes from.** Each fact that a background program gives has the trailers
of §17.1:
```le
the fabric of tee is lightweight, according to garment presumptions,
    because "tshirt_fabric", confer "Men Tee Shirt".
```
- `according to` gives the name of the knowledge base of the background program.
- `because` gives the name of the rule.
- `confer` gives the passage of the text that the noted fact under it quotes.

**Presumptions.** A rule that is always true is a **bridge** ("PVC is polyvinyl
chloride"). A rule that is true when the text does not say otherwise is a
**presumption** ("a T-shirt is of lightweight fabric"). The two kinds use the same
syntax. Put the presumptions in a background program of their own, so that each fact says
which kind of rule gave it and the source-scoped proof of §17.5 gives two readings,
without and with presumptions:
```le
a garment is classified in a heading by a reading
    if the reading is in [strict reading, full reading]
    and the heading of the garment is the heading
        according to the reading.

garment words is admissible under strict reading.
garment words is admissible under full reading.
garment presumptions is admissible under full reading.
```

**When facts disagree.** The reading step applies these rules. The rules do not change
the reasoner.
- **A fact that the text states is stronger than a fact that a background rule gives.**
  For a template with one value (a template of `the functions are:`, §2.4), the system
  does not return a value that a background rule gives when the text states another
  value; it shows a note instead.
- **Two background rules that give two values** of a template with one value give
  **alternatives**. The system does not choose: it keeps each value apart, with the
  facts that rest on that value (a presumption about a T-shirt goes with the value
  T-shirt). The system also shows a question to the person who reviews the facts.
- **Two values that the text states** of a template with one value also give
  alternatives, with the passage of each value. (The system finds these values only
  in a template that a background program also declares.)
- **Alternatives give several scenarios.** Each scenario takes one value of each
  alternative. A query on each scenario gives the answers of the case. When all the
  scenarios give the same answer, that is the answer. When they give different
  answers, each answer rests on its value, and the explanation shows it. The
  operation `applyFactsBackground` gives the alternatives (Web API guide). The
  dialog of "Write it in English" shows the question, and puts into the scenario
  only the facts that have one value.
- To put one background rule before another, write the sequence in the background
  program: an `otherwise` cascade (§17.2), or a condition on the noted facts.

**The verifier** shows these warnings on the line of the section:

| Warning | Meaning |
|---|---|
| `background_missing` | The system cannot find or load a background program. |
| `background_decides` | A background rule concludes a template that the rules of the program conclude, such as a heading or a code. A background must not decide the answer. |
| `background_unread_value` | A background rule concludes a value that no rule of the program reads. |
| `background_unused_noted` | No rule of the background reads a noted template. |
| `background_shares_nothing` | The background concludes no template of the program. |
| `background_without_source` | A background rule has no source (`with provenance`). |

See `examples/moreExamples/language/includes/facts_background/`.

### 14.6 Published ontologies (`examples/ontologies/`)
An **ontology** is a published table of words and of the links between them. The most
important link is "is a kind of": a loafer is a kind of shoe, and a shoe is a kind of
footwear. A program can use an ontology for the general meaning of a word, so that it
needs its own words only where a text gives a more specific meaning.

**What LE2 has.**
- **WordNet** (Open English WordNet 2025, https://en-word.net). WordNet is a dictionary
  of English. Each sense of a noun has its words, a definition, and the senses that it
  is a kind of. The licence is Creative Commons Attribution 4.0.
- The ontology layer is `examples/ontologies/wordnet.le`. It is a small LE program with
  templates. Include it as a resource:
  ```le
  the knowledge base shop words includes these resources:
      ../ontologies/wordnet.
  ```
  A program anywhere can include a file of `lib/` or of `examples/ontologies/`. Write
  the path relative to the program.

**The templates of `wordnet.le`.**

| Template | What it gives |
|---|---|
| `*a name* is a kind of *a word* in WordNet at the distance *a number* through the sense *a sense*.` | A sense of the name is a kind of a sense with the word. The distance is the number of "is a kind of" links (0: the same sense). |
| `the first sense of *a name* under *a class* in WordNet is *a sense*.` | The most frequent sense of the name that is a kind of the class. Use it to read a name in one domain: "loafer" under "footwear" is the shoe, not the idle person. |
| `the WordNet definition of *a sense* is *a text*.` | The definition of the sense. |
| `the WordNet words of *a sense* are *a text*.` | The words of the sense, for example "footwear, footgear". |

- A name can be singular or plural, in any case ("Slippers" is read as "slipper").
- WordNet does not have every phrase. When it does not have a phrase, the system reads
  the longest ending of the phrase that WordNet has, one link further up: "chest
  bag" is a kind of "bag".

**Where the ontology is kept.**
1. The repository does not keep the ontology. The first query that needs it downloads
   the release once (10 megabytes), which takes about 15 seconds.
2. The system converts the release to Prolog facts and keeps them in a cache folder:
   `tmp/ontologies/` under the repository, or the folder that the environment variable
   `LE_ONTOLOGY_DIR` names. Later loads take less than one second.
3. To prepare a server or a computer that has no connection later, download the
   ontology in advance:
   `swipl -g "use_module(le_ontology), ontology_install(wordnet)" -t halt`.
   Then copy the cache folder.
- When the download is not possible, the query stops with an error that says how to
  install the ontology. The browser version of LE2 cannot download an ontology.

**Use an ontology for a general meaning, and a text for a specific meaning.** An
ontology is not the law. In WordNet, the first sense of "pants" is women's underpants
("bloomers, pants, drawers, knickers"). The tariff reads "pants" as trousers. Write a rule that uses the ontology only when no
word of the program knows the name, so that each word of a cited text is used first.
`examples/regulatory/customs/background/footwear.le` has such a rule
(`footwear_kind_by_wordnet`). The rule gives a name that no word knows the kind of its
nearest WordNet ancestor that is a kind of the program, and only through the most
frequent sense of the name under "footwear" or "container".

The ontology module is `le_ontology.pl`. Its predicates only read the tables, so a
`prolog` condition can call them (§15.6). See `examples/ontologies/`.

## 15. LE Extensions
This section is about features that are not in the core constructs above.
Three of these features are part of core LE, and this document describes them:
`only if` rules (§15.1), rule labels with their provenance (§15.5) and embedded
`prolog` goals (§15.6). The other constructs of this section are `which` relative
clauses (§15.2), `unless` in the conditions of a rule (§15.3), grouped alternatives
`either:` / `any of:` / `at least one of:` / `all of:` (§15.4), numbered rule
bodies (§15.5) and prepositional chaining (§15.7). These constructs need the
proprietary `le_extensions.pl` module, which is installed where Logical
English is available as a hosted service; without it, these constructs
are not available. [LE Extensions](extensions.md) describes them, with the same
section numbers.

### 15.1 `only if` rules (necessary conditions)
`Head only if Body.` says that Body is a **necessary** condition for Head.
This is the rule read in the opposite direction. The system changes the sentence
into the rule *"opposite-of-Head if it is not the case that Body"*:
- When the template of the head declares an `; opposite:` form, the derived rule
  concludes that form, so the program can say directly
  `we will not pay X` when a condition for the payment fails.
- When there is no declared opposite, the conclusion is the plain negation of Head.
```le
the templates are:
    I will marry *a woman*; opposite I will not marry *a woman*.
    I love *a woman*.

I will marry a woman if the woman is "Alice".   % sufficient condition
I will marry a woman only if I love the woman.  % necessary condition:
                                                % I will not marry W if
                                                % it is not the case that I love W
```
An ordinary `if` rule gives a sufficient condition. An `only if` rule operates as a
constraint and makes negative conclusions. See
`examples/moreExamples/language/negation/only_if.le`.

### 15.5 Rule labels and provenance
A rule can have a label: `rule <name>: Head if ...`. The label becomes the
identifier of the rule. `le_source_element/3` and `le_source_info/4` show this
identifier (§13). A label can also give the origin of the rule. This is core LE,
and it needs no extension. The label names a document and, if possible, a location
in that document:
```le
rule note_61_4_pockets with provenance HTSUS Chapter 61,
        confer "Headings 6105 and 6106 do not cover garments with pockets below the waist":
a garment is excluded from heading a heading
    if heading the heading is a shirt heading
    and the garment has pockets below the waist.
```
Write `with provenance <document>`. The document is a name, or a quoted piece of
text such as a web address (`with provenance "https://example.org/act.html#s2"`).
After the document, you can write `at <locator>` (`at section 4`), or
`, confer "<passage>"`, a quotation of the document (§17.1).
The system also accepts here the trailers of a fact (`according to`,
`as stated in`, `because`), and a trailer straight after the label and a comma,
with no `with provenance`: `rule tax1, because "Income is reported in the
following year.":`. A citation with both a locator and a passage
(`at section 4, confer "…"`) keeps both: the source viewer opens the passage,
and the explanation shows the locator. In an LPS document
(`the target language is: lps.`) the same label can stand before a law, a
reactive rule or a constraint. The system records the provenance as
`le_rule_provenance(ID, Prov)`. Prov has the same shape as for a fact. The
provenance changes nothing in the proof. Explanations and the editor show it
(§17.1, *Documents*). The header of a decision table accepts the same addition:
`the table apparel is, with first match, with provenance ...:`. The system records
it with the identifier of the table, `table_<name>`.

### 15.6 Embedded Prolog goals
A condition of the form `prolog <goal>` runs a goal that you write directly in
Prolog. Put two or more goals in brackets: `prolog (g1, g2)`. In the goal, write an
LE variable as a `the <name>` phrase, as a `*a name*` marker, or as an ALL-CAPS id.
The variable then gets the value that the goal finds for it. Such goals frequently
use the built-in predicates of §13. A program also uses a Prolog resource (§14.1) in
this way:
```le
an id has designator a d if
    prolog (le_my_kb(KB), KB:le_source_element(the id, the d, the g)).

a postcode is in a region if
    prolog postcode_region(the postcode, the region).
```
- **Safety:** `library(sandbox)` checks each `prolog` goal before the goal
  runs (§14.1). When the check rejects a goal, the query stops with an error.
- **Explanations** show the goal as a built-in step. The other target
  languages do not run such a goal. s(CASP) reports it as not supported
  ([scasp.md](scasp.md)).
- **Kept answers:** the verifier reports a memorable template (§2.5)
  whose rules use a `prolog` goal (`memorable_calls_prolog`), because a goal that
  changes something elsewhere can make the kept answers out of date.

See `examples/moreExamples/language/prolog/prolog_call.le`,
`language/includes/prolog_resources/` and `language/rules/rule_id_test.le`.

## 16. Humanizing LE
Lawyers and other domain experts read LE programs more frequently than they write
them. The guidelines below use the features above to keep a program similar to
ordinary text:

- **Use `only if` for necessary conditions.** Policy text says "we will pay
  only if the premium has been paid". Write exactly that. Also declare the
  natural `; opposite:` form, so that the derived negative conclusion has the words
  that the author of the text would use (`we will not pay ...`).
- **Use prepositional additions to make a chain in one sentence.** Declare
  `; prepositional` for relations that are similar to prepositional phrases, so that a
  condition can be
  `we will make a payment under this policy in respect of a claim`, and not three
  unnatural sentences that repeat the subject.
- **Use `which` to continue an idea.**
  `a parent of a child which is an ancestor of the descendant` does not need a
  second invented variable name that you must repeat.
- **Use `unless` for exceptions.** When the source text gives a condition as an
  exception, `unless the claim is fraudulent` is much easier to read than
  `and it is not the case that the claim is fraudulent`.
- **Use `either:` / `any of:` blocks** for lists of alternatives. Do not use
  `or` lines at many levels, mainly when the source text is itself a list.
- **Copy the structure of the source document**: name each rule with
  `rule <label>:` from the clause that it encodes. Use numbered bodies when the
  clause is a numbered list. Put rules into groups with `section ... is:` / the
  annexes header. Cite the clause in a `%` comment. When a reader can find the
  origin of each rule, the program is easier to read.
- **Declare `; synonym:` forms**, so that a fact, a line of a scenario and a query can
  each use the words that are most natural in their location. An explanation shows
  each sentence in the words that you wrote it in.
- **Keep the words of templates near to the source text**. Let the ignorable
  words (a/an/the/is/are...) give the grammar. Use several short templates, each
  with its parts clearly visible. Do not use one template as long as a full
  sentence, because such a template hides the logic in it.
- **Say how the program knows each statement**. Use `; assumable` for a matter of
  expert judgment, and `; undefined` for the data of a case. A reader then sees
  immediately which statements are evidence, which are decisions of a person, and
  which statements the rules calculate.
- **Give individuals names with a meaning**: descriptive constants without
  determiners (`claim one`, `wrist injury`, `United Kingdom`). These names occur
  exactly in answers and explanations.

## 17. Regulatory-decision constructs
This section is about the constructs for programs that apply written rules to
recorded cases. Such a program has the shape of a regulatory decision. Is the rule
applicable? What is the answer to the one contested question? What follows? Each
fact has a source, and a person decides the contested question.
The examples are in `examples/regulatory/`. `eu261_integration.le` uses all of
these constructs together, on the facts of the Wallentin-Hermann judgment of the
Court of Justice of the European Union. Two larger applications are also there.
`examples/regulatory/customs/` classifies goods under a tariff. It runs the General
Rules of Interpretation and the notes of Chapters 39, 61 and 62 on rulings of US
Customs and Border Protection and on EU binding tariff informations.
`examples/regulatory/medicare/` holds the 58 coverage policies for durable medical
equipment. It runs them on claims and on decisions of the Medicare Appeals Council.
The two applications are examples, given "as is", and they are not advice. The
first comment of each program says this in full.

### 17.1 Provenance trailers and judged templates
The **provenance** of a fact says where the fact comes from: who states it, in which
document, and why. This section gives the constructs that record provenance, and the
`; judged` addition for the matters that a person decides:

| Subsection | Construct |
|---|---|
| 17.1.1 | `<fact>, according to …, as stated in … at …, because "…", confer "…"` |
| 17.1.2 | `scenario <name> is, as stated in <document>:` |
| 17.1.3 | `scenario facts require provenance.` |
| 17.1.4 | `<document> is published at "<address>"` and `the text of <document> is at "<address>"` |
| 17.1.5 | `<template>; judged.` |
| 17.1.6 | The values that the rules test for in a place, and the warning `unread_value` |

#### 17.1.1 Trailers after a fact: `according to`, `as stated in`, `because`, `confer`
**Form.**
```
<fact>, <trailer>, <trailer>, … .
```
A **trailer** is one of the four forms of this table. Each trailer comes after a
comma, and the trailers can be in any sequence. A fact of a scenario and a fact of the
knowledge base can have trailers.

| Trailer | Meaning |
|---|---|
| `according to <source>` | Who states the fact: a party, a witness, a document type, a service, a court. `<source>` is an ordinary constant. |
| `as stated in <document> at <locator>` | Where the fact is written. `at <locator>` is optional. |
| `because "<text>"` | The reason for the fact. |
| `confer "<passage>"` | A quotation of the passage of the document that states the fact. The document is the document of `as stated in`, or the default document of the scenario (17.1.2). |

- The trailers can start on the line of the fact, or on the next line. In the second
  case, the line of the fact ends with the comma.
- A comma that is *not* followed by a trailer keyword stays part of the fact, as
  usual.
- When a fact has no `according to`, its source is its document.

**Meaning.** The trailers **do not change the proof**. A fact with trailers has the
same effect on the answers as the same fact without trailers. The system keeps the
trailers with the fact. An **explanation** shows a proved fact with its trailers, as
you wrote them. (For programmers: the Prolog form of this record is
`le_provenance(Fact, Source, Document, Locator, Rationale)`, with `none` for a part
that the fact does not give.)

**Example.**
```le
scenario decided is:
    claim one is for the burst pipe, as stated in the claim form at section 2.
    the burst pipe is accidental,
        according to the loss adjuster, as stated in report LA-17 at page 3,
        because "corrosion was not visible on inspection".
```
An explanation that uses the second fact shows
`the burst pipe is accidental, according to the loss adjuster, as stated in report LA-17 at page 3, because "..."`.

#### 17.1.2 The default document of a scenario: `scenario <name> is, as stated in <document>:`
**Form.**
```
scenario <name> is, as stated in <document>:
```
**Meaning.** `<document>` is the **default document** of the scenario. It applies to
each fact of the scenario as follows:
- A fact with no trailers has the default document.
- A fact whose trailers name no document (`confer`, `according to`, `because`) has
  the default document.
- A fact with its own `as stated in` has its own document.

**Example.** Usually, a scenario takes all its facts from one document. The header
names that document once, and each fact refers only to its own passage:
```le
scenario ny_n362700 is, as stated in ruling NY N362700:
    style 1025AD is an upper body garment,
        confer "is a men’s upper body garment constructed from 92 percent polyester".
    style 1025AD is napped.
    style 1000AD has pockets below the waist,
        according to CBP, confer "a portion of each of these pockets is below the waist".
    style 1025AD is shown in the catalogue, as stated in the importer's catalogue at page 3.
```

#### 17.1.3 Required provenance: `scenario facts require provenance.`
**Form.** `scenario facts require provenance.` This statement is about the full
program. Write it after the target-language line.

**Meaning.** Each scenario fact without a trailer causes the warning
`fact_without_provenance`. The answers do not change.

#### 17.1.4 The location of a document: `is published at` and `the text of … is at`
**Form.** A document that a fact cites is an ordinary constant
(`ruling NY N362700`, `the benefit act`) or a quoted piece of text, such as a web
address. Two built-in templates give the location of a document:
```
<document> is published at "<address>".
the text of <document> is at "<address>".
```
**Meaning.**
- `is published at` gives the page that a reader opens.
- `the text of … is at` gives the plain text of the document. The address is a file
  in the folder of the program, or a web address. The system looks for the file only
  in the folder of the program, never outside it. At a web address, the system takes
  the `text` field of a reply in JSON (a usual format for data that programs
  send to other programs). When the reply is a web page, the system takes the text of
  the page. The system cannot use a PDF file.
- The two facts do not need their own provenance.

**Example.**
```le
ruling NY N362700 is published at "https://rulings.cbp.gov/ruling/N362700".
the text of ruling NY N362700 is at "sources/cbp/N362700.txt".
```

**Effects.** With the two facts:
- **The verifier checks each quotation.** It looks for the passage of a `confer`
  trailer (`confer "a zipper garage at the top of the collar"`) in the text of the
  document, when that text is a file in the folder of the program or in a folder
  under it. It ignores differences of white space, of no-break spaces, of letter
  case, and of typographic and plain quotation marks and apostrophes (’ and '). If
  it still cannot find the passage, it compares letters and digits only, so that
  punctuation, dashes and the marks of markdown (`*`, `_`, `#`, `|`) do not count.
  A passage that leaves words out with `...` is found when each of its parts is in
  the text, in order, and each part has three words or more. A changed word still
  counts. It gives the warning `quote_not_found` when it cannot find the passage, and the
  warning `text_not_read` when it cannot read the file, for example because the
  address leaves the folder of the program (`../sources/act.txt`), and then it cannot
  check the quotations of that document. A locator in quotes,
  such as `at "section 4, paragraph a)"`, is a location, not a quotation, and the
  verifier does not look for it.
- **Explanations show the source.** Each step of an explanation that a cited fact or
  a labelled rule proves has its provenance. The editor marks the step with a **§**
  badge; a click on the badge opens the source viewer, which shows the
  text of the document, with the quoted passage highlighted. *Open original* opens
  the published address, at the quotation. The executive view lists the cited steps
  of an answer, each with its citation.
  (For programmers: the step has the field
  `provenance: {source, document, locator, quote, rationale, url, text}`, and also
  `rule` for a rule, and the field `plain`, its sentence without the trailers. The
  `documentText` operation of the server gives the text of a document. When the
  published address has no anchor of its own, the editor adds a `#:~:text=`
  fragment, so that the browser goes to the quotation.)
- **The editor opens the source from the program.** The context menu of the editor
  has the item **Show original text** on each line that cites a document with an
  address. Such lines are a fact with provenance, the `with provenance` label of a
  rule or a table and the lines below it, a scenario "as stated in" a document (its
  header and its facts), and a `… is published at` or `the text of … is at`
  statement. The editor opens the same source viewer, at the passage that the line
  quotes. When only the published address is known, that page opens. When a line is
  in a scenario with a default document, and the line names its own document, the
  editor opens the document of the line.
  (For programmers: the reply that loads the program lists these lines in
  `citations`. The `provenanceAt` operation gives the document of the line at the
  cursor.)

#### 17.1.5 Judged templates: `<template>; judged.`
**Form.** `<template>; judged.` The synonyms of `; judged` are `; open textured` and
`; evaluative`.

**Definitions.**
- A sentence of a judged template is a **judgment**.
- In a template with two or more places, the **last place holds the decision**. The
  values in the other places say what the decision is about: the **subject** of the
  decision. Two judgments with the same subject and different decisions are two
  different decisions about the same subject.
- In a template with one place, the full sentence is the judgment. There is no
  separate decision place.

**Meaning.** A person decides the judgments. Rules do not calculate them.
1. A judgment is true when a fact states it. Usually, the fact is in a scenario, with
   provenance (17.1.1).
2. A judgment that no fact states can be an **assumption** of an answer, as for an
   assumable template (§2.1.4). The answer then lists the judgment as one
   of its unknowns. An explanation shows it with the words *(judgment needed)*, for
   example `the burst pipe is accidental (judgment needed)`.
3. Rule 2 has one exception: when a fact states a decision for a subject, another
   decision for the same subject cannot be an assumption.
4. An assumed judgment always has the decision that a condition of a rule names.
5. An answer assumes at most one decision for each subject. An answer that needs
   two different decisions about the same subject is not given.
6. A condition `it is not the case that` over a judgment that nobody made is true on
   condition that the judgment is false (§2.1.4, *Negation*).
7. A table with `first match` that reads a judgment that nobody made gives one answer
   for each row. Each answer assumes a decision that the row names. A row with `any`
   assumes a decision that the earlier rows do not name. The answer says the decisions
   that it excludes, for example "the principal use of the box is not ornament".

**Checks.**
- A rule that concludes a judged template is an **error** (`judged_with_rules`).
  A person decides the matter, so a rule must not calculate it.
- A judgment in a scenario without `according to` or `because` causes the warning
  `judgment_without_provenance`. A recorded decision must say who made it, or why.

**Example.** A customs officer decides the principal use of a good. Lawyers call such
a matter *open-textured*.
```le
the templates are:
    *a good* is taxed at *a rate*.
    *a good* is imported; undefined.
    the principal use of *a good* is *a use*; judged.

the knowledge base tariff includes:

a good is taxed at 5
    if the good is imported
    and the principal use of the good is household use.

a good is taxed at 10
    if the good is imported
    and the principal use of the good is industrial use.
```
The subject of the decision is a good. The decision is a use, such as household use.
1. **A person recorded the decision.** A scenario has the fact
   `the principal use of the bin is household use, according to CBP.` The answer to
   `which good is taxed at which rate` is `the bin is taxed at 5`. The rate 10 is
   not an answer, because of rule 3: the decision for the bin is in the scenario.
2. **Nobody recorded a decision yet.** There are two answers:
   `the bin is taxed at 5` and `the bin is taxed at 10`. Each answer lists the
   judgment that it depends on as an unknown:
   `the principal use of the bin is household use` for the first answer, and
   `the principal use of the bin is industrial use` for the second answer. The
   explanation of the first answer shows
   `the principal use of the bin is household use (judgment needed)`.

**Put the decision in the last place.** Only the last place is the decision, so
the template `*a good* is *a kind*; judged.` is usually not correct. With this
template, the judgment `the bin is a container` makes the judgment
`the bin is a plastic article` impossible, because the kind is in the last place.
A good can be of more than one kind, and a person decides each kind separately.
Give the decision a place of its own instead, after the good and the kind:
```le
    the classification of *a good* as *a kind* is *a decision*; judged.
```
This template has three places: the good, the kind and the decision, for example
`accepted` or `rejected`. The subject of each decision is a combination of a good and
a kind. A rule then names the decision that it needs, for example
`the classification of the good as container is accepted`.

**`; judged` and `; assumable`.** In logic, a judged template is an assumable
template (§2.1.4) with one integrity constraint (§3.3): one decision for each subject.
For the example above, this constraint has the same effect on the answers:
```le
it must not be true that
    the principal use of a good is a use
    and the principal use of the good is a second use
    and the use is different from the second use.
```
For a judged template with one place, there is no difference in the answers. So
`; judged` does not let a program prove more: it shows the reader that a person
decides the matter, and that rules do not calculate it. It also adds the two checks
above and the words *judgment needed* in an explanation. The views (§17.10) also
show the judgments apart from the other facts. Without `; judged`, you must write
the constraint yourself for each template, and these checks are not done.

#### 17.1.6 The values that the rules test for in a place
**Definition.** For each place of a scenario template, the **expected values** are
the values that the rules of the program test for in that place. The system finds
them in the conditions of the rules that use the template:
- a constant that a condition writes in the place. The cells of a column of a
  decision table are such constants;
- the facts of a second relation that a condition joins to the place through a
  shared variable;
- the members of a list that a condition compares with the place (`is in [...]`);
- the values that the rules test for in a place of the conclusion of a rule, when
  the rule gives the value of the place to that conclusion.

**Effects.**
- The fact forms of the editor, in the Scenario Editor and in Scenario Variations,
  suggest the expected values for the place. The prompt that gets facts from a
  document also lists them.
- The verifier gives the warning **`unread_value`** when a scenario fact has, in a
  place, a value that no rule, fact or table row uses, and an expected value of that
  place is similar to it. The verifier does not report a value that is not similar
  to an expected value, such as a free description or a name.

**Example.** The rules test the fabric construction of a style for the values
`knitted`, `woven` and other values. The scenario fact
`the fabric construction of style A is knit` causes the warning `unread_value`, with
the question "Did you mean knitted?".

See `examples/regulatory/judged_damage.le`, and the customs and Medicare
programs (`examples/regulatory/customs/`, `examples/regulatory/medicare/`). In these
programs, each rule, table and fact cites its passage.

### 17.2 `otherwise` cascades
A line of conditions that **starts** with `otherwise` starts a new alternative.
The word `otherwise` binds less strongly than `and` and `or`, so all the text
before it, in the same block, is the previous alternative.
```le
the discount rate for a customer is a rate
    if the customer is a member and the rate is 20
    otherwise the customer is a student and the rate is 10
    otherwise the rate is 0.
```
`A otherwise B` means `A`, or else `B`, but only when `A` fails. The system
changes the pair into `A or (it is not the case that A, and B)`. The failure
of all earlier alternatives is therefore the guard of each alternative, and exactly one of
the alternatives applies. Details:
- **The guard is the conditions of the earlier alternative.** Some conditions only
  set a result, such as `and the rate is 20`, which gives a value to a variable
  that no other condition of the alternative uses. The system does not put such a
  condition in the guard, so the question "is the discount rate for ann 10?" does
  not pass the guard just because 10 is not 20. The system decides this from the
  words only. It takes a variable as a result each time that no other condition of
  the alternative uses the variable. This is also true when the rule gave that
  variable a value *before* the cascade. So when an alternative ends with a test
  of such a variable (`… and the code is equal to "X"`), the guard of the next
  alternative does not have that test. Write the test with the constant first
  (`"X" is equal to the code`), and the guard keeps it.
- **Decide one case at a time.** The guard operates when the system fails to prove
  something, so its variables must have values before the system reaches the
  cascade. Find the individual first, for example in the rule that uses this rule:
  `if the customer is a customer and the discount rate for the customer is the rate`.
  Then let the cascade decide.
- **Layout.** Only a line that *starts* with the keyword is a cascade line.
  `the claim is otherwise covered` is an ordinary sentence. In a nested block (for
  example, below `it is not the case that`), the indentation sets the limits of a
  cascade, as for all other conditions. Take a line such as
  `the customer is a member and the rate is 20`: when the full line matches only a
  general pattern (`... is a ...`, `... is ...`, or a comparison such as `... = ...`),
  and each part matches separately, the system splits the line at its `and`. This is
  true on each side of the general pattern that included the `and`. So a one-line
  alternative
  (`otherwise the guest has an unbirthday today and the percentage is 10`) has the
  same meaning as the same alternative on two lines.
- **Explanations** show a guard that failed as a negation that refers to the
  `otherwise` line: `it is not the case that cy is a member`.

See `examples/regulatory/otherwise_table.le`.

### 17.3 Decision tables
A **decision table** writes one relation as a grid. It has a column for each
argument and a row for each case. A table is for the ONE template whose words give
the name of the table. The template says `under table <name>`, and the table says
`the table <name> is`:

```le
the templates are:
    the shipping cost for a weight of *a number* kg is *a cost* under table shipping.

the table shipping is, with first match:
    band | weight kg          | cost
    s    | <= 1               | 5
    m    | > 1 and <= 10      | 12
    l    | > 10               | 30
```

Read a row as a rule. The row `m` says *the shipping cost for a weight of a
weight kg is 12 if the weight > 1 and the weight <= 10*. The system also changes the
row into that rule, so a query, an explanation and the verifier all see ordinary
rules about `the shipping cost …`. The grid adds what rules cannot say in one
location: the sequence in which the system tries the rows, and what to do when more
than one row applies (the **hit policy**, below).

**Where you write a table.** You can write a table in each location where you can
write a rule: in a separate section, as above, between the rules of a knowledge
base, or between the facts of a scenario, with the same indentation as the facts. The table
ends at the first line that is not a row, that is, the first line without a `|`.
The rules or facts after that line continue as before.

A table in a **scenario** is part of that scenario, exactly as its facts are. The
table answers only while that scenario is the case. It **replaces** a table with the
same name elsewhere, so a case can bring its own rates, its own
price list, its own schedule:

```le
scenario year 2025 is:
    the income of ann is 20000.
    the table rates is, with first match:
        band | income   | rate
        low  | <= 10000 | 5
        high | > 10000  | 30
```

Only an **indented** table is part of a scenario, with the same indentation as its
facts. A table at the margin after a scenario is a separate section: the
table for the full program.

A table of **one column** is the exception. It has no `|`, so the system cannot
distinguish its rows from ordinary sentences, and the rows continue to the next
section. Write such a table as a separate section.

**Ask the table.** `under table shipping` is part of the words of the template,
so a rule (or a query) that uses the table also writes these words:

```le
the shipping cost for a customer is a cost
    if the order of the customer weighs a number kg
    and the shipping cost for a weight of the number kg is the cost under table shipping.
```

**The header line.** Write `the table <name> is`, then these parts, each optional, in this sequence:

| Written | Meaning |
|---|---|
| `loaded from <file>.csv` | the rows are in a CSV (comma-separated values) file, not in the section (*Rows in a file*, below). |
| `, with first match` / `, with unique match` / `, with all matches` | the hit policy: what to do when more than one row applies. The default is `with unique match`. |
| `, with provenance <document>` | the document that this table encodes, exactly as for a labelled rule (§17.1). It is also the document of the passages of a `confer` column. |

Then write `:`. The provenance can give the passage that the full table changes into
rules, the same as the provenance of a rule:
`, with provenance <document>, confer "<passage>"`.

**Columns and arguments.** The columns are the arguments of the template, **in
sequence**. The table concludes the **last** column. The columns before it are the
data that the table receives. Two columns are not arguments:

- **A row name**, in one more column at the front. An explanation then cites
  the row with that name (`row m of table shipping`). Without such a column, an
  explanation cites the row with its number (`row 2`).
- **A citation column**, in any location (*Citing a passage per row*, below).

The system reports `table_arity_mismatch` when the other columns do not agree with
the arguments of the template.

**What a cell can say.** A cell of an **input** column says what that argument must be:

| Cell | Matches |
|---|---|
| a value: `silk`, `5`, `"Of silk"`, `2026-08-31` | that value. The system reads it exactly as it reads the same words in a scenario. |
| nothing, `-`, or `any` | all values: this column has no condition for this row |
| `silk or wool or cotton` | one of those values |
| `> 1 and <= 10` | a condition: `<`, `<=`, `>`, `>=`, `=`, `!=` (the system also accepts `=<` and `==`), joined by `and` / `or` |

A cell is a condition only when *each* part of it is a condition, so a value
whose own words include `and` or `or` is still that value
(`with acute and chronic bronchitis`).

A cell of the **last** column is the answer, not a test. Such a cell holds a
value, or several values joined by `or`, which answer one at a time.
The system reports `table_bad_output` for all other contents.

When the cell of an input in a row is a **condition**, that input must have a
value before the system uses the table, because the system can check a condition
against a value, but a condition cannot make a value. When the system uses the
table while such an input has no value, the query stops with an error that names
that column.

**Hit policies.** The system tries the rows from the top.

| Policy | When more than one row applies | For |
|---|---|---|
| `with first match` | the first row answers, and the system does not try the other rows | bands and cascades, where the last rows are the general case |
| `with unique match` (the default) | an error when the query runs, which names the rows. The table said that the case had only one possible row, and this was not true. | tables whose rows must not apply at the same time |
| `with all matches` | each row that applies gives one answer | a relation, not a function: for example, a code list or a table of pairs |

`with unique match` gives an error only for a case that the query actually asked
the table about. Several rows can apply to an input that is still unknown.

**Rows in a file.** You can put a long table in a CSV file in the folder of the
program, or in a directory below that folder. The section then holds only the
header line and the column headings:

```le
the table postcode_region is loaded from postcodes.csv, with unique match:
    postcode | region
```

The system reads cells as above, with two differences that are important for data:

- **The output cell of a CSV row is always a value**, also when its text
  contains `or` or `and`. (`Duchenne or Becker muscular dystrophy` is one
  answer, not two.)
- **Codes keep their shape.** The system puts quotes around a cell of text again
  when it reads the cell, so `012` or `G71.01` stays that code, and does not
  become the number 12.

When the first row of the CSV file only repeats the column headings, the system
skips that row. The system keeps the rows in memory, and it reads them again when the
file changes. A table from a file has no citation column. The system reports
`table_csv_missing` when the file is not there. A table in a scenario can also come
from a file, so a case can bring its own data file.

**Citing a passage per row.** In a table that is written in the program, one
column can cite, row by row, the passage that each row encodes, for example the
line of a statute for a band, or the line of a tariff for a subheading. The heading
of this column is `confer`, for passages of the document that the `with provenance`
of the table names, or `as stated in <document>`, for passages of
another document. Each cell is a quoted passage, or empty:

```le
the table woven is, with first match, with provenance HTSUS General Rules of Interpretation,
        confer "the classification of goods in the subheadings of a heading ...":
    row | heading | material | code      | as stated in HTSUS Chapter 62
    w93 | 6214    | silk     | "6214.10" | "Of silk or silk waste:6214.10"
```

The system removes the citation column before it matches the other columns with the
arguments of the template, so the citation column is not an argument. The passage
of each row becomes the provenance of that row, exactly as the passage of a fact does
(§17.1). The step of the explanation for the row has the provenance, and its
**§** badge opens the passage. *View Original Text* on the row also finds the
passage. The verifier checks the quotation against the text of the document
(`quote_not_found`).

**What the system makes from a table.** It writes one rule for the template,
`Head :- le_table(Name, Args)`, and one record for each row (`le_table/6`,
`le_table_row/6`). It records these with the name of the table, or with
`in_scenario(<scenario>, <name>)` for a table in a scenario, so one name can hold
different rows in different scenarios. The system connects the template to a table
once, to the table that is written first. The system decides which table answers
while the query runs, from the scenario that the session has loaded. An explanation
cites the row that answered (`row m of table shipping`). For a table in the program,
that citation refers to the line of the row.

The system reports these problems when it loads the program:
`table_without_template` (no template says `under table <name>`),
`table_arity_mismatch`, `table_row_width` (a row with an incorrect number of
cells), `table_bad_cell`, `table_bad_output` and `table_csv_missing`.

See `examples/regulatory/otherwise_table.le`, `loaded_table.le`
(+ `shipping.csv`) and `scenario_table.le` (a table for each scenario). For a table
in a worked program, see §16 of the [gentle
introduction](../tutorials/intro-to-le/intro-to-le.md#a-decision-table).

### 17.4 The decision skeleton: applicability, question, remedy
The decision skeleton needs no new keyword. The large shape of a decision is: *is the rule
applicable, what is the answer to the question, what follows*. You write this shape
with the ordinary section markers (§3.1) and three reserved names. Each language
has its own three names, in `i18n/keywords.csv`:
```le
section applicability is:
a person is in scope if the person is resident.
section question is:
a person is eligible for help if the person is in scope and the person is on a low income.
section remedy is:
the help for a person is an amount if the person is eligible for help and ...
```
The system answers a query as usual. The three names add a way to read a
query that **fails**:
- **`the query fails at section *a section*`** (also `the query fails at *a section*`)
  is a built-in template. It is true when the first query of the program, with the
  name "the query", has no answer. It names the section where the query fails.
  The sequence of the checklist is applicability, question, remedy, and then the
  other named sections in the sequence of the program. The section where the query
  fails is the first section in this sequence that holds a rule for something that
  the attempt tried to prove and could not prove. `the query *a name* fails at section *a section*` does the
  same for a named query.
  ```le
  query stage is:
      the query fails at which section.
  ```
  For a person who is not resident, this query answers
  `the query fails at applicability`.
- **The explanation of a failure starts with the checklist**:
  `section checklist: applicability passed, question failed, remedy not reached`.
  This does not change a program that does not use the reserved names.

See `examples/regulatory/sections_benefit.le`.

### 17.5 Source-scoped proof: `according to` in a rule
In the conditions of a rule, or of a query, `according to <scope>` limits the proof
of the conditions before it to the evidence of one source. With this construct, you
write the burden of proof:
```le
a tenant owes the late penalty
    if the rent of the tenant is overdue
    and the notice was delivered to the tenant
        according to the landlord.

the courier is admissible under the landlord.
```
`G according to S` is true only when the system can prove G from these data: the
rules and facts of the program, together with only the **scenario facts** whose
source is **admissible under S**. The source of a fact is the source that its
`according to` names. If there is no `according to`, the source is the document of
its `as stated in` (§17.1). A scenario fact with no provenance is never admissible
in a scoped proof. The facts of the knowledge base are always admissible, because
they are rules, not evidence.
- **Layout.** Written on a separate line, indented below one condition,
  `according to <scope>` applies to that condition. Written on a line after several
  conditions at the same level, it applies to all of them, for example to the
  conditions of an `it is not the case that` block. You can also write it at the
  end of the line of the condition.
- **Admissibility** is the built-in template `*a source* is admissible under *a scope*`.
  Alone, it is true only when the source and the scope are the same. A program can
  add facts or rules to make it apply to more sources
  (`the maintenance log is admissible under the carrier.`).
- **The scope** is an ordinary value: a constant (`the landlord`), a variable
  that the rule started before, or a new variable. `according to a party` gives
  the party whose evidence proves the condition.
- **Presumptions** need no special syntax:
  `G if it is not the case that <not-G> according to <the other side>`.
- **Explanations** show `the notice was delivered to ann according to the landlord`.
  A scoped proof that fails lists the evidence that it could not use:
  `the notice was delivered to ann, according to ann, is not admissible under the landlord`.
- The s(CASP) engine does not have this construct.

See `examples/regulatory/scoped_notice.le`.

### 17.6 Services and semantic predicates over text
Rules cannot decide some questions, because their arguments are unstructured text: "is
this description a vehicle?". A program can declare **services**, and let these
services answer such templates:
```le
the knowledge base semantic match includes these services:
    matcher at https://models.example.org/match as a semantic matcher,
    classifier at llm:openai/gpt-oss-120b as a semantic matcher.

the templates are:
    the best match of *a text* among *a list* is *a category*; via service matcher.
```
- **Declaration**: write `the knowledge base <name> includes these services:`.
  Then write `<name> at <address> as a <kind>` for each service. Put commas between
  the services, and a full stop at the end. The name of a service is one word. An
  address has one of four forms:
  - With `http(s)://...`, the system sends the question to that address as JSON.
    The reply is `{"answers": [[arg, ...], ...], "rationale": "..."}`.
  - With `llm:<model>`, the system asks a large language model through
    `llm/llm_client.pl`. An example is `llm:openai/gpt-oss-120b` on Groq with
    `GROQ_API_KEY`. The system gives the model the template and the arguments that
    are known.
  - With `stub:matcher` or `stub:judge`, the system asks a substitute service for
    tests, which always gives the same answer. The LE server has these
    services at `/test_services/<name>`.
  - With `sheet:<workbook>`, the system asks a spreadsheet in the folder of the
    program (*A spreadsheet as a service*, below).
- **`; via service <name>`** (a template addition): that service answers the
  questions about the template. The **last** argument can be unknown, and then the
  service gives its value. All other arguments must have a value when the system
  reaches the question, or the query stops with an error. When all the
  arguments are known, the service answers yes or no.
- **Built-in semantic templates**. The first service of the program that is declared
  `as a semantic matcher` answers these templates:
  `*a text* is semantically similar to *a second text*`,
  `the best match of *a text* among *a list* is *an item*`,
  `*a text* satisfies the description *a description*`.
- **Ask once, keep the answer.** The system sends each distinct request
  **once in each session**. Two requests are distinct when one of these differs:
  the service; the template; the inputs, written in one standard form
  (regular spaces in text, sorted lists); the version of the service (its address,
  or the model); or the version of the request format. When the Prolog setting
  `le_service_cache_dir` names a directory, the system also keeps the answers in
  that directory. It records them with the request itself, not with the program.
  The system uses them again in later sessions and in other programs. It refuses an
  answer that it kept for another model or another version.
- **Attribution.** An answer goes into the proof with the service as its source. Its
  explanation is
  `the best match of ... is vehicle, according to service matcher, because "<the service's rationale>"`.
  A scoped proof (§17.5) accepts the answer only under
  `according to service matcher`, or under a scope that the service is admissible
  under.
- **A service that the system cannot reach**: when there is no kept answer from
  before, the question becomes an unknown. The query still gives answers, with that
  condition, and nothing breaks.
- **Write the answers as facts**:
  `le_services:service_materialise(Session, KB, Lines)` writes the answers that a
  session used as ordinary scenario facts
  (`the best match of "..." among [...] is vehicle, according to service matcher, as stated in cache at <hash>.`).
  A program that has those facts runs without the service and without the kept
  answers, so you can repeat a run with the same result.
- **A spreadsheet as a service.** A workbook (an Excel `.xlsx` or `.xlsm`
  file) in the folder of the program can answer a template without a
  translation, for example the calculator of an authority. A section of the
  program, `the cells of service <name> are:`, says which cells answer each
  template. Each sentence of the section is an instance of a template that the
  service answers, with a cell reference in double quotes in each place. The system
  writes the values that a question gives for the first places into those cells,
  then calculates the workbook. The cell of the last place holds the answer:
  ```le
  the knowledge base vitamin d bmi includes these services:
      bmi at sheet:sources/bmi/adult_bmi.xlsx as a calculator.

  the templates are:
      the ICD10 code of the BMI of *a number* kg and *a number* cm is *a code*; via service bmi.

  the cells of service bmi are:
      the sheet is "BMI".
      the ICD10 code of the BMI of "B1" kg and "B2" cm is "B4".
  ```
  The section can have two other sentences:
  - `the sheet is "<name>"` names the sheet of the cells that do not name their own
    sheet. (Write a cell of another sheet as in Excel, `"'Rates 2026'!B4"`.)
    Without this sentence, the cells are on the first sheet of the workbook.
  - `the cell "<cell>" is <value>.` gives a cell the same text or number for all
    questions.

  All other cells keep the value that is saved in the workbook. The phrases of the
  section are keywords of the language of the program (`as células do serviço bmi são:`,
  `a folha é`, `a célula`, in Portuguese). The explanation gives the workbook as the
  source
  (`according to service bmi, because "adult_bmi.xlsx computed B4 from B1 = 118, B2 = 170"`).
  The workbook must be in the folder of the program. A changed workbook is a new
  version, so the system does not use again an answer that it kept from the old
  version. To ask a spreadsheet, the server must have Node and the packages of the
  sheet engine (`npm ci` in `services/sheet`). When these are not there, and in the
  editions that run in the browser, the question becomes an unknown.

  The verifier reports these errors:
  - a sentence of the section that it cannot read (`cells_unknown_sentence`);
  - a sentence about a template that the service does not answer
    (`cells_not_backed`);
  - a place that is not a cell reference (`cells_not_a_cell`);
  - two sentences for one template (`cells_twice`);
  - a section for a service that is not a workbook (`cells_unknown_service`);
  - a template that a workbook answers but that has no sentence (`cells_missing`);
  - an address with a `#` (`sheet_address_port`, the form of an earlier version).

  The verifier gives a warning for a workbook that is not at the address
  (`sheet_no_workbook`). See
  `examples/regulatory/medicare/vitamin_d_bmi.le` and
  [Spreadsheets](../integrations/spreadsheets.md#asking-a-workbook-instead).
- The verifier reports `service_undeclared` as an error in two cases: when
  `; via service X` names a service X that the program does not declare, and when a
  program uses a built-in semantic template but declares no semantic matcher.

See `examples/regulatory/semantic_match.le` (a substitute service, with tests)
and `semantic_llm.le` (a classifier that uses a large language model). The second
program states no expected answers, because its answers depend on the model.

### 17.7 Flip queries: which minimal change flips the outcome
```le
query flip_rich is:
    which minimal change to the scenario makes it the case that
        rich gets help to pay rent.

query flip_bob is:
    which minimal change to the scenario makes it the case that
        it is not the case that bob gets help to pay rent.
```
The answers are the **smallest sets of changes** that get the result: the smallest
number of changes, and each set of that size that operates. After such a set of
changes, the goal is true directly, with no assumptions. For
`it is not the case that G`, G then has no proof. One change **adds** or
**removes** one fact of a scenario-element template, that is, of a template with
the mark `; undefined` or `; judged` (§17.1). In a program that marks no template,
a change can apply to each template that no rule concludes. A flip never changes
what the rules calculate.
- The system writes an answer as its changes: `add: rich is on a low income`.
  The word `and` joins several changes. When the goal is true already, the answer
  is `no change is needed`. The proof of the changed scenario explains the answer.
- An undecided instance of a judged template is a one-step change, the same as the
  other changes. This change is a judgment (`add: the burst pipe is accidental`).
- **Expectations**: `flip_bob expects changes [["remove: bob is on a low income"], ["remove: bob is on other benefits"]].`
  (The sequence is not important, in a set and between sets.)
- **How the search operates.** The explanation guides the search, and the system
  checks each answer that it proposes. The system examines only changes that come
  from what an attempt at the goal used. Such a change is either a scenario-element
  sentence that the attempt asked for and did not find as a fact (the system can add
  it), or a scenario fact that the attempt used (the system can remove it).
  When the sentence that the attempt asked for has an open place, and the
  scenario gives no answer for it (for example
  *for all cases in which bob is a parent of an other dragon* when bob has no
  children), the system puts in the place each individual of the type of the
  place that the scenario names, so it examines
  `add: bob is a parent of alice`. The system never invents a new individual, and
  never fills a place for a number, a date, a list or text. It ignores a sentence
  with more than two open places, and does not fill a sentence that the scenario
  answers already (a claim that names its item does not get a second item). It
  never examines all the facts that the program can state. A set of changes grows
  one change at a time: the system applies each set to a copy of the session and
  solves the goal again, and the attempt of each set gives the next changes to
  examine. A change that opens a new path therefore brings the conditions of that
  path into the search. Two Prolog settings set the limits of the search:
  `le_flip_max_changes` (3 by default) and `le_flip_max_evaluations` (400).
- **Kept facts**: a request can name templates that the flip must not change (the
  `keep` field of `answeringQuery`, a list of template labels, and
  `the flip keeps …` in a view, §17.10). These are the facts that define the case,
  so no answer proposes to change them to another item code or another
  beneficiary.
- **Without a written query**: you can also ask a flip as your own query. The custom
  query field of the editor, and the `customQuery` of `answeringQuery`, accept the
  sentence, as they accept all query bodies. The conditions of the body are joined
  by `and`, `or` and `it is not the case that`. The **Flip…** button of the editor,
  next to **Query**, writes the sentence for you. The goal is the negation of the
  answer that you selected: it asks what makes that answer not true. When the query
  has no answer, the goal is the query itself. You can edit the sentence
  before it runs. The goal can still have variables
  (`the heading of which good is 3924`).

See `examples/regulatory/flip_housing.le`.

### 17.8 Factors and precedent: a pattern, not syntax
To decide an open-textured issue (an issue marked `; judged`) from earlier
decisions, no special construct is necessary. The method is the *result model* of
precedential constraint of Horty. `examples/regulatory/precedent.le` is a library
in plain LE. A program includes this library as a resource, and gives
three things:
- **factors**, as rules that name them: `a damage has factor suddenness if the damage occurred suddenly.`
  The program also gives the direction of each factor: `suddenness favours accidental.` / `wear and tear disfavours accidental.`;
- **the case base**, as facts about each decided case, cited with trailers
  (§17.1): `kitchen flood has factor suddenness, as stated in decision D-1 at paragraph 4.`
  / `kitchen flood decided for accidental, according to the ombudsman, ... because "...".`;
- **the connection into the rules**, which is an `otherwise` cascade (§17.2) around
  the judged template:
  ```le
  a damage counts as accidental
      if the damage is forced for accidental by a case
      otherwise the damage is accidental
      and it is not the case that
          the damage is forced against accidental by a case.
  ```
A case that decided for an issue *forces* a new situation for that issue in this
condition. The new situation has at least the factors in favour of the decided
case, and at most the factors against of the decided case. A case that decided against forces in
the same way, in the opposite direction. When a decision is forced, the explanation
is the analogy itself: the cited decision, and each factor that the two cases share,
with its source. When no decision is forced, the judged template stays open, and the
system reports it as a judgment needed. To check that the case base does not
contradict itself, ask the template `*an issue* has an inconsistent case base` of
the library as a query. See `examples/regulatory/precedent_pattern.le`.

### 17.9 Facts from a document
The *Write it in English…* dialog of the Scenario Editor can also get facts from a
document. Under *From a document*, give the name of the document: the
constant that the new facts will cite. You can also give the address of the text of
the document: a web address or a file in the folder of the program. *Fetch
text* loads the text. Paste or fetch the text, then click *Generate*. This function
is not limited to a specific kind of document or program:
- each fact that the system writes is a sentence of one of the templates of the
  program, which include the templates of the resources that the program includes.
  Each fact cites the passage that states it:
  `<fact>, confer "<passage copied from the text>"`, under a scenario whose
  header names the document (or `as stated in <document>, confer "..."`);
- when the program marks its scenario templates with `; undefined` or
  `; judged`, the system offers only those templates. With each template, it gives
  the values that its rules test for in each place, also the values of a column
  of a decision table that the place goes to (§17.1.6)
  (`the kind of *a good* is *a kind*    [*a kind*: coat, dress, jacket, ...]`, a
  maximum of 200 values). The model then writes the words of the rules, and not
  near-synonyms that no rule uses. When the program marks none of its templates,
  the system offers all templates;
- the system asks the model for little reasoning (`reasoning(minimal)`), and it
  lets the model give long replies (`max_tokens(16384)`), so the system does not
  cut a long document in the middle of a fact. In the reply, the system changes a
  `%` outside a quoted passage into the word `percent`, because in LE a `%` starts
  a comment. It moves a full stop before the trailer of a fact to after the trailer;
- the system writes a `; judged` template when the text reports the decision of
  a person (`according to <who>`, `because "..."`). It also writes a `; judged`
  template when the author of the text states the value in plain words. For
  example, when a shop listing says that a product is a decoration, the fact names
  the author: `the principal use of item 74 is ornament, according to the seller,
  confer "Artificial Decorations"`. A value that the text only suggests is not
  written, and the program then answers on condition (§2.1.4). The system never writes a
  template that the rules conclude: the conclusions of the document are what the
  rules must calculate again, not facts to give to the program;
- the system checks each passage against the text. It gives the warning
  `quote_not_in_text` when the model wrote the passage in different words and did
  not copy it. Then the system checks the facts against the program, as it checks
  all *Write it in English* results;
- when you gave an address, the system also adds the facts that say where the
  document is (§17.1, *Documents*), so the § badges of the new facts show their
  passages.
The editor keeps the provenance of each fact with its row. In the software, this
function is `nl_to_le:english_to_le/8` with the options `document(Name)` and
`base(Dir)`.

### 17.10 Views: how a screen shows a program
A **view** says how a screen that runs the program looks to the person who uses
it. It says which facts a case states, how the screen puts them into groups, which
query gives the result, and what the screen shows next to the result. A view is a
section of fixed sentences, in the program or in a resource that the program
includes. Nothing reasons with those sentences, just as nothing reasons with
`scenario facts require provenance.`:
```le
the view claim desk is:
    the title is "Passenger claim desk".
    the case is a scenario, with the documents it is stated in.
    the facts about "the booking" are
        a passenger is booked on a flight,
        the distance of a flight is a number km.
    the judgments are
        an event is beyond the actual control of a carrier.
    every fact shows who states it.
    the result is the answer to query claim, headed by the amount, in euros.
    the result shows the stage it reaches.
    the result shows its citations.
    the answers to "which case decided for which issue" are listed as "Precedents".
    the result is compared with scenario bird_strike.
    the result can be flipped.
    the documents of the case are shown beside the facts.
```
The executive view (`/executive?program=<program>&view=<name>`) shows the view
with ready-made parts on the screen. When a program has views, the executive view
lists them. The facts, questions and results that a view names are **sentences of
the templates of the program**. You write them as you write the conditions of a
rule. The table below gives the sentences that a view can use. They are in the
category `view` of `i18n/keywords.csv`, so you write a view in the language of
the program:

| Sentence | What the screen shows |
|---|---|
| `the title is "<text>"` | the title of the screen |
| `the case is a scenario[, with the documents it is stated in]` | a list from which you select one of the scenarios of the program (or a new case); the documents that its facts cite |
| `the case is about <constant>` | the subject of the facts that the answers of an interview state |
| `the facts about "<title>" are <instance>, <instance>, …` | a group of fact rows that you can edit, each with its citation. The facts of the group that the case does not state: one click states each fact. |
| `the judgments are <instance>, …` | the `; judged` facts, separately |
| `the other facts can be added` / `… cannot be added` | whether the case can state facts of other templates |
| `every fact shows who states it` | the `according to` of each fact |
| `the result is the answer to query <name>[, headed by <the word>][, in <unit>]` | the answers of the query. The value of its `which <word>` is in large type. |
| `the result is whether <instance>` | a yes/no result, for the query that the view writes |
| `the result reads "<text>" when it holds` / `… when it does not` | the result in the words of the view |
| `the result shows its citations` | the cited steps of the proof. Each step opens its passage. |
| `the result shows its reasons` | the facts that the result depends on. For a result that FAILS: **why not**, that is, the conditions that it did not satisfy (below) |
| `the result shows the stage it reaches` | the checklist of the applicability / question / remedy sections (§17.4) |
| `the result asks what is missing` | the case facts that the failed proof looked for. One click states each fact. |
| `the facts are asked one at a time` | an interview: the questions of the view. The screen asks each question only while the answer can still depend on it. |
| `the question for <instance> is "<text>"` | the question for a fact (and its words in the reasons and the flip) |
| `the result can be flipped[, as "<text>"]` | the minimal changes that change the result (§17.7) |
| `the flip keeps <instance>, <instance>, …` | facts that the flip never adds, removes or changes. These facts define the case (the item and its code, a date of service), so no answer proposes another one. |
| `the section <name> reads "<text>"` | the stage checklist and "fails at" in the words of the view (`the section remedy reads "Conditions of payment"`) |
| `the answers to "<query body>" are listed as "<title>"` | a table of the answers of another query, with a column for each `which` |
| `the result is compared with scenario <name>` | the result of another scenario, and where it fails |
| `the documents of the case are shown beside the facts` | the cited documents. The documents of the case are open, with their passages marked. |
| `the cases are listed with their results` | all scenarios, each with its result and its expectation, run one after the other ("running case i of N", and a button to stop) |
| `the case is flagged as "<label>" when "<query body>"` / `… when query <name> has an answer` | a banner above all other parts each time that the query has an answer for the case (a refusal, a referral: a decision that stops the process). Use the second form for a query with text values, because a quoted query body cannot hold text values. |
| `the numbers are shown with <N> decimals` | the numbers of the screen, with N decimals. Without this sentence, the screen removes only the noise of floating point: it shows 698.4000000000001 as 698.4. |
| `the draft reads "<text with {the result}, {the answer}, {the answers}, {the facts}, {the citations}, {the reasons}, {the missing}, {the case}>"` | a text, filled from the result, that you can copy |
| `the draft reads "<text>" when it holds` / `… when it does not` | a text for each outcome: an approval and a refusal |

- **The verifier checks the view.** These are errors:
  - a sentence that matches no view form (`view_unknown_sentence`);
  - a sentence of no template (`view_unknown_template`);
  - a query or a scenario that the program does not have
    (`view_unknown_query`, `view_unknown_scenario`);
  - a question for a table that is not a query (`view_bad_question`);
  - two views with one name (`view_duplicate_name`).

  These are warnings:
  - a judgment whose template does not have the mark `; judged` (`view_not_judged`);
  - a fact that the case can state but that the rules also conclude
    (`view_derived_fact`);
  - no result (`view_no_result`);
  - a sentence written twice (`view_said_twice`);
  - a heading that the query does not ask for (`view_headed_by_unknown`);
  - the stage checklist in a program without the reserved sections
    (`view_stage_without_sections`);
  - citations or documents in a program that cites nothing (`view_nothing_cited`);
  - a section that the program does not have (`view_unknown_section`);
  - a kept fact that the rules conclude (`view_keeps_derived`).
- **Why not.** When a result fails, the reasons panel lists the
  **conditions that the case did not satisfy** (`le_why_not.pl`; `answeringQuery`
  with `whyNot: true` replies `unmet`). The system reads them from the explanation of
  the failure, one rule for each attempt. When several rules can conclude
  something, the system follows only the attempts that came CLOSEST: those in which
  the most conditions were true before the condition that failed. From those
  attempts, it takes the attempts that satisfied the largest part of themselves.
  So the system never gives as a reason the first test of
  another alternative (for example, the list of codes of another policy).
  Each condition at the end of the list is one of two kinds:
  - `not stated`: a fact that the case can state but does not state. The record
    says nothing about it.
  - `not met`: a comparison that is false for the values of the case, a negation
    whose subject is true, a fact that the case states with another value, a
    judgment recorded in the opposite direction, or something that no rule concludes.

  The screen shows each condition with the rule that asks for it, the provenance of
  that rule, and the facts that the rule compared. The citations of a failed result
  are the passages of those rules. `openQuestions` asks only for the facts that the
  closest attempts do not have. A draft names them as `{the reasons}` (all of them)
  and `{the missing}` (the facts to ask for). A list placeholder on a separate line
  gives one item on each line. `\n` in a draft starts a new line.
- **Edit the case.** When you change a fact, the results become out of date, and a
  **Re-evaluate** button comes on. Pressing Enter in a field does the same.
  An *automatically* box evaluates again after each change. After the new
  evaluation, the editor highlights the answers that changed, and it puts a line
  through the answers that are no longer there. The rules cannot use some values in
  their place: a number in quotation marks where the rules compare it with a
  number, text written as a number, or a value that is nearly the same as a value
  that the rules test for. The editor reports such a value above the result
  (`answeringQuery` replies `valueWarnings` for a case that you typed;
  le_verifier:fact_value_warnings/3. The same check on the scenarios of a program
  gives the `mistyped_value` warning). A fact that gives only a type
  (`vehicle 1 is a vehicle`) stays in the case, but the screen shows it on one line,
  not as a separate row. Each part of the screen says what it is when you put the
  mouse pointer on it.
- **When the editor loads a program**, the reply has each view, ready to use
  (`views`, le_views:program_views/2). The `answeringQuery` operation adds the
  section `checklist`, and `unmet` with it. `openQuestions` gives the facts that a
  failed proof looked for. `draftView` makes a draft of a view.
- **The automatic view.** When a program declares no view of its own, the executive
  view offers one view (`view=*`). This view is the draft that the next item
  describes. The system calculates it only when you open the view (the operation
  `automaticView`, le_views:automatic_view/3). A view that the program declares
  replaces it.
- ***Generate LE view*** of the LE Assistant adds a first view, made from the
  program itself: its case facts as one group, its judged templates, its first
  query (or its first conclusion) as the result, and all other things that the
  program can show. The assistant then proposes a request to make that view better.

A tutorial that makes a view step by step: [IntroducingLEViews.md](../tutorials/views.md).
See the views of `examples/regulatory/eu261_integration.le` (a claims desk),
`flip_housing.le` (an interview), `judged_damage.le`, `sections_benefit.le`
(its view *rent decision*: sections in its own words, why not, a flip that
keeps a fact, a letter for each outcome),
`examples/regulatory/customs/cbp_62.le` (a classification worksheet), and the
coverage desks of `examples/regulatory/medicare/pap_cases.le` and `pmd_cases.le`.

### 17.11 Case searches: every case, and properties
```le
query support cases is:
    which cases make it the case that
        a person gets rent support.

query both eligible and excluded is:
    is there a case in which
        a person is eligible for rent support
        and the person is excluded from rent support.
```
A **case** is what a scenario must say to make a goal true. It lists the facts that
the scenario states, the facts that the scenario must not state, and the values
that those facts must have. A scenario tests one case. A case search examines all
the cases that a program permits, without a scenario.

- **`which cases make it the case that G`** lists each case in which G is true.
  Each answer is one case, in general terms: *case 1 of 1: a person is a
  resident and the person has an income of an amount and the amount is less
  than or equal to 15000 and it is not the case that the person receives other
  benefits and it is not the case that the person is a student*. Each answer
  also names the scenarios of the program that satisfy the case, or says that no
  scenario covers it. A case that no scenario covers is a case that the tests of
  the program never tried. To list the cases in which G fails, ask about
  `it is not the case that G`.
- **`is there a case in which G`** looks for a case that breaks a property.
  Write G as the situation that must never occur:
  *a person is eligible for rent support and the person is excluded from rent support*.
  Each answer is a case in which the situation occurs. When there is no such case,
  the one answer says so, and says whether the search examined all cases
  (*there is no such case: the search covered every case*) or stopped at one
  of its limits. A scenario can expect that answer
  (`… expects answers ["there is no such case: the search covered every case"]`),
  which makes the property one of the tests of the program.
- **In the editor.** **Misc → Find Cases** asks either search about the selected
  query. The editor shows the sentence of the query in a dialog, where you can edit it.
- **A ready-made scenario.** Each case comes with a scenario that satisfies it.
  The search selects the individuals and the values: `person_1`, an income of
  17500 between the limits 15000 and 20000, a date that agrees with the date
  comparisons. In the editor, a case that no scenario covers has the button
  **Add as scenario**. The button adds that scenario to the program, with
  the name `case_2` (or the next unused name). Run the query again, and the
  case shows *covered by scenario case_2*.
- **Which facts a case can state.** A case states facts of the
  scenario-element templates, as a flip does (§17.7). These are the templates with
  the mark `; undefined` or `; judged`. In a program that marks no template, these
  are the templates that no rule concludes. When the program itself states the facts
  of a template (for example, a table of rates), the search reads that template from
  those facts and never assumes it. The search can also assume a template with the
  mark `; unknown` (§3.3). The integrity constraints of the program
  (`it must not be true that …`, §3.3) remove the cases that they prohibit.
- **How the search operates.** The search is the reasoning of Logical English
  itself, run on an empty scenario. Each time that the reasoning needs a fact of a
  scenario-element template, it assumes the fact. When it needs a fact to
  be absent (`it is not the case that …`), it records each way in which the fact
  can be true, and when the case is complete, it makes sure that none of these ways is
  true. An assumed fact that the case does not state is simply absent. A comparison
  that can make the fact true is replaced by its opposite
  (*the amount is less than or equal to 15000*). A comparison on a number that is not
  known yet becomes a constraint on that number. A constraint solver (the
  `library(clpq)` of SWI-Prolog) keeps the constraints, removes the cases whose
  constraints contradict each other, and gives each number its limits. The search
  solves date comparisons in the same way, in days. Two facts of a template whose
  last place holds a value (*a person has an income of an amount*), or of a
  template with the mark `; one value` (§2.1.8), are read as one fact: a person has one
  income. When a smaller case already gives a case, the search does not list that
  case.
- **Totals and lists of assumed facts.** A count of facts that the case assumes is
  read as *at least* the number of facts that the case shows. A note says this.
  A list of these facts is the facts that the case shows. A total is the sum of the
  values that the case shows, which include the values that are not known yet. The
  search keeps the total as a constraint.
- **What the search does not do exactly**: each answer says this in a note.
  It can be a total or count (`is the sum of each …`) or a `for all cases in which`
  on assumed facts (above), a condition that the search could not solve and kept
  without change, or a limit that the search reached. Four Prolog settings set the
  limits: `le_cases_max` (200 cases), `le_cases_seconds` (60 seconds),
  `le_cases_max_negation_proofs` (40 ways to prove the goal of one
  `it is not the case that`) and `le_cases_max_denials` (64). "Every case" means
  each combination of the facts that the templates of the program permit, in
  those limits.
- **Without a written query**: as with all query bodies, you can also type a case
  search in the custom query field of the editor.

See `examples/regulatory/case_search.le`, and the query `rn cases` of
`examples/regulatory/medicare/aeds_cases.le` (41 cases of the Medicare coverage
of external defibrillators, of which the test claims of the program cover nine).

## 18. Constructs from the wordings of policies and laws

Insurance policies, schedules and many laws say some things in a fixed way:
a list after "any of the following:", conditions that apply to a whole
section, an exception that names the clause it limits ("this exclusion does
not apply to …"), amounts with limits and excesses, and causes that act
"directly or indirectly". The constructs of this section let a program say
these things in the same way. Each one is a short form of ordinary Logical
English: the system changes it into the conditions that §3–§7 describe,
and answers, explanations and tests are those of the long form. They are
part of core Logical English, and LE for LPS reads them too, except where a
section says otherwise.

### 18.1 Lists of values: `any of the following:`

A condition that ends with `any of the following:` is a **stem**. Each line
below it gives one value that completes the sentence:

```le
rule named_perils:
we will pay for a loss if
    the loss is caused by any of the following:
        fire;
        lightning;
        storm;
        flood; or
        escape of water
    and it is not the case that
        the loss is excluded.
```

The values fill the last place of the sentence, so the system reads the
condition as one sentence with a variable in that place and a list:
`the loss is caused by a cause and the cause is in [fire, lightning, storm,
flood, escape of water]` (§7, `*V1* is in *V2*`).

- `none of the following:` says that the sentence is true of no value of the
  list: `it is not the case that` the pair of conditions above. As every
  negation (§4), it comes after a condition that names the thing: as the first
  condition of a rule asked `which loss …`, it asks whether any loss is caused
  by one of the values.
- `all of the following:` (or `each of the following:`) asks for each value
  in turn: one condition for each value, joined by `and`.
- **A thing and its values.** After a thing that the rule already names,
  `the heading is any of the following:` is the membership of that thing:
  `the heading is in [3920, 3921]`.
- **The order of the conditions.** The system asks the sentence first, with
  its place open, then checks the value against the list. When the sentence
  is slow to answer with its place open (it tries every heading), write the
  membership first, as `the heading is in [...]`, and the sentence after it.
- **A list with a name.** A list that several rules use can be a constant
  (§2.3), and a condition can then name it with `any of` or `none of`:
  ```le
  the constants are:
      the named perils is [fire, lightning, storm, flood, escape of water].
  ...
      and the loss is caused by any of the named perils
  ```
- **The items.** Each item is one line. The system removes a `;`, a `,`, a
  `; or` or a `; and` at the end of the line, and a marker `(a)`, `(1)`,
  `(iv)` or `a)` at its start. (A marker with a full stop, such as `a.`, is
  not possible, because a full stop ends a sentence of Logical English.) The
  system does not divide an item at its commas or at its *or*, because the
  words of one item can contain them: `land, lawns, trees, shrubs or growing
  crops` is one value, and a scenario must give exactly that value. Write
  one value on each line when each value must be separate. A value of
  several words, such as `escape of water`, is one value.
- **Values that are not values.** When the items do not fill the same place
  of one sentence (for example, when they are parts of sentences: `it
  continues indefinitely; it has no known cure`), the system reads the
  completed sentences, joined by `or` (`and` for `all of the following`),
  and gives the note `value_list_sentences`, so that an author who meant a
  list of values sees that the values did not fill one place.
- The words before the phrase must be a stem: a line that starts with
  `any of:` and nothing before it is the grouped block of the InsurLE
  extensions (extensions.md §15.4), which has whole sentences on its lines.

See `examples/moreExamples/language/wordings/lists.le`.

### 18.2 Conditions of a section: `section … applies where:`

A policy often says once what holds for a whole group of clauses: "The
following exclusions apply to Coverage A", "These meanings apply within this
section". A section marker (§3.1) can carry such conditions. They apply to
each rule of the section, up to the next section marker:

```le
section buildings applies where:
    a loss is to a property
    and the property is part of the buildings
    and the loss happens during the period of insurance.

rule wear_and_tear:
a loss is excluded if the loss is caused gradually.

rule unoccupied:
a loss is excluded if
    the property has been unoccupied for more than 60 consecutive days
    and the loss is caused by any of the following:
        escape of water; or
        theft.
```

The system reads the section's conditions after the head of each rule and
before the rule's own conditions. So `rule wear_and_tear` means:
`a loss is excluded if the loss is to a property and the property is part of
the buildings and the loss happens during the period of insurance and the
loss is caused gradually`.

- **The things of the head.** In the section's conditions, a phrase `a
  <thing>` or `an <thing>` that names a thing of the rule's head is that
  thing: `a loss` above is the loss of each rule's head. The other phrases
  with `a` name new things, which the rules then name with `the`, as
  `rule unoccupied` names `the property`.
- **Facts.** A fact in the section becomes a rule whose conditions are the
  section's: `a loss is a buildings loss.` there means `a loss is a
  buildings loss if` the three conditions.
- **Write-backs** (§18.3) in the section do not take its conditions: they are
  read in the rule they limit, which has them already.
- The name of the section is recorded as for any section (§3.1), and the
  marker `section <name> is:` (without conditions) ends the conditions of the
  section before it.
- **LE for LPS.** In a causal law (`when … then …`) the section's conditions
  come after the law's own conditions, so that the event that triggers the
  law stays its only event. A condition of the section that is an event or an
  action is an error (`section_conditions_event`): it would give each law a
  second trigger.
- A condition of the section that cannot be read is an error at the section
  (`section_conditions_unread`), and the rules are read without the
  section's conditions.

See `examples/moreExamples/language/wordings/sections.le`.

### 18.3 Write-backs: `rule … does not apply if …`

An exclusion in a policy is often followed by an exception to it: "However,
this exclusion does not apply to …". Insurers call this a **write-back**. A
write-back is a rule of its own that names, by its label (§15.5), the rule it
limits, and says when that rule does not apply:

```le
rule self_propelled_vehicles with provenance the policy at article IV.5,
    confer "Self-propelled vehicles or machines, including their parts and equipment.":
a claim component is excluded if
    the claim component concerns a property
    and the property is a self-propelled vehicle.

rule unlicensed_service_vehicles with provenance the policy at article IV.5,
    confer "However, we do cover self-propelled vehicles or machines not licensed for use on public roads":
rule self_propelled_vehicles does not apply if
    it is not the case that the property is licensed for use on public roads
    and the property is used mainly to service the described location.
```

The system adds `and it is not the case that` and the write-back's
conditions to the rule it names. So `rule self_propelled_vehicles` gives no
answer for a property that is not licensed for public roads and services the
location.

- **The things of the rule.** The write-back's conditions are read in the rule
  that it limits, so `the property` is that rule's property. A phrase with
  `a` names a new thing, as in any condition.
- **Exceptions to exceptions.** A write-back can have a label, and another
  write-back can name it. The system applies the innermost first: the
  conditions of the inner write-back go inside the negation that the outer one
  adds. The three levels of the freezing clause of a homeowners policy
  (freezing; unless reasonable care was used; but for a building with a
  sprinkler system, only some care counts) are three rules in
  `examples/moreExamples/language/wordings/writebacks.le`.
- **A rule that never applies.** `rule unoccupied does not apply.` (without
  conditions) removes the rule: it never gives an answer. An endorsement of
  a schedule that deletes a clause is written in this way.
- **Its meaning.** A write-back says only that the rule it names does not apply.
  It does not make anything true. When a write-back says "we do cover …", the
  cover still comes from the rule that grants it, which is what the wordings
  mean by "any otherwise covered claim".
- **A labelled fact** that a write-back names becomes a rule with the
  write-back's negation as its only condition.
- **Errors.** A write-back that names no rule of the program
  (`exception_unknown_rule`), write-backs that limit each other in a cycle
  (`exception_cycle`), and conditions that cannot be read in the rule they
  limit (`exception_unread`) are errors at the write-back.
- The system records each write-back as `le_exception(Rule, WriteBack, Start,
  End)` in the knowledge base (§13), for explanations and for the writer.
- **LE for LPS.** A write-back can name a labelled causal law or reactive
  rule (LPS2's `le-for-lps.md` §3.4). Its conditions go after the law's own,
  as `holds(not …)` for a fluent.

See `examples/moreExamples/language/wordings/writebacks.le`.

### 18.4 Amount phrases: `up to`, `less`, `whichever is the less`

A settlement clause says how an amount is calculated, in the order in which
it is calculated: "the cost of repair or the market value, whichever is the
less, less the excess, up to the single article limit". The same words can
be the value of a sentence:

```le
rule settlement:
the settlement of a claim is
    the cost of repair of the item or the market value of the item, whichever is the less,
    less the excess,
    up to the single article limit
if the claim is for an item.
```

| Phrase | Means | The system writes |
|---|---|---|
| `A, up to L` (or `but not more than L`) | A, but not more than L | `min(A, L)` |
| `A less D` | the part of A above D, and 0 when D is more than A | `max(A - D, 0)` |
| `A or B, whichever is the less` (`the lesser`, `the lower`) | the smaller of the two | `min(A, B)` |
| `A or B, whichever is the greater` (`the higher`) | the larger of the two | `max(A, B)` |
| `the least of the following:` (`the greatest of the following:`), one value a line | the smallest (largest) of them | `min(A, min(B, C))` |

Each phrase acts on all that comes before it, as the policy is read. The
values are numbers, constants (§2.3), functions (§2.4), variables and
arithmetic (`the nights of the stay * 100, up to 2000`).

- **Where.** In the value of a rule's head, of a fact, and of a condition:
  `and P is the market value of the item less the excess, up to the limit`.
  The value must fill the last place of a sentence whose type is an amount
  (`amount`, `limit`, `excess`, `payment`, `benefit` and the like), or the
  place after `is` when a variable comes before it. Elsewhere the words keep
  their ordinary meaning, and `less than` is never a phrase.
- **When the amount is calculated.** In a head or a fact, after the rule's
  own conditions, which name what the amount uses (`the item` above). The
  rule then means `the settlement of a claim is an amount AMA if the claim is
  for an item and AMA = min(max(min(the cost of repair of the item, the
  market value of the item) - the excess, 0), the single article limit)`
  (§7).
- **`less` never gives a negative amount**, because an excess or a deductible
  takes the payment to nothing, not below it. Write `A - D` for a difference
  that can be negative.
- **Lines.** A phrase can go on over several lines when each line after the
  first starts with a modifier (`less`, `up to`, `whichever is …`). `the
  least of the following:` takes its values from the lines below it, in a
  condition only, because a `;` in a rule's head starts an addition (§2.1):
  ```le
      and P is the least of the following:
          the building limit;
          the replacement cost of the claim; or
          the amount spent of the claim,
          less the excess
  ```
- **LE for LPS.** The phrases are also the value of an update:
  `then the reserve that is a reserve becomes reserve less amount`.

See `examples/moreExamples/language/wordings/amounts.le`.

### 18.5 Causal chains: `; chain of:`

A cover clause pays for a loss "caused by" a peril; an exclusion takes away
a loss "caused directly or indirectly by" a peril. A scenario states the
direct causes, and "directly or indirectly" is the chain of them. A template
addition (§2.1) says that one template is the chain of another:

```le
the templates are:
    *an event* is caused directly by *an event*.
    *an event* is caused directly or indirectly by *an event*; chain of: *an event* is caused directly by *an event*.
```

The system then has these two rules, which you do not write:

```le
an event is caused directly or indirectly by a cause
    if the event is caused directly by the cause.
an event is caused directly or indirectly by a cause
    if the event is caused directly by an other event
    and the other event is caused directly or indirectly by the cause.
```

- Both templates have two places: the thing first, the cause (or the next
  thing in the chain) second (`chain_not_binary` otherwise).
- A cycle in the facts (a causes b, b causes a) ends: the reasoner does not
  ask the same question again inside itself.
- **"Regardless of any other cause."** A policy's anti-concurrent causation
  clause ("Such loss is excluded regardless of any other cause or event
  contributing concurrently or in any sequence to the loss") needs no
  construct. An exclusion in Logical English is true when one cause in the
  chain is an excluded peril, and the other causes cannot make it false. A
  policy without such a clause, under the efficient proximate cause doctrine
  of some jurisdictions, needs the opposite: a judged finding (§17.1.5) of
  which cause was the efficient one.
- **LE for LPS.** For timeless templates only. A chain of fluents or events is
  a question of the order of events, which the causal laws of LPS answer
  (`chain_in_time`).

See `examples/moreExamples/language/wordings/chains.le`.
