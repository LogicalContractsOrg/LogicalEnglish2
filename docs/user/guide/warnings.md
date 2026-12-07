# Logical English Load-Time Warnings

*Kind: guide · Audience: users · Status: current (2026-10-04)*

The system shows these warnings when it loads a program. The warnings apply only to
programs that the system can already read. In such programs, all sentences are
written correctly.

## Missing template for '...'

A phrase of more than one word is in the conditions of a rule. But the program
declares no template for that phrase. A template is a sentence pattern that tells LE
the words of a sentence.  
**Fix:** Add a template for the phrase to the `the templates are:` section.

## Undefined predicate '...'

A rule uses a predicate in its conditions. A predicate is a kind of statement. But no
part of the program tells when that statement is true. No rule concludes the
statement, and no scenario gives the statement as a fact.  
**Fix:** Add a rule that defines the predicate. Or, add fact sentences for the
predicate in the applicable scenarios.

## This predicate is not tested by any query: '...'

No `query` in the program can reach this predicate. The rules define this predicate;
the scenarios do not give it. The warning identifies the predicate by its template
(`*a claim* is covered under *a section*`). The warning also points to the first rule
that concludes the predicate.  
**Fix:** Add a query that tests the predicate. Then add expected answers with
`expects answers` in a scenario.

## This template is never used: '...'

The program declares a template, but the template is not in any other part of the
program. It is not in the conclusion of a rule or in the conditions of a rule. It is
not in a fact, in a scenario or in a query. Words that nothing uses take the
attention of the reader. Also, no use of the words ever tests them. Programs that a
computer writes frequently make such classifications (`*a cost* is a cost; undefined.`).
No rule uses these classifications.  
**Fix:** Delete the template, or use it.

## Test failed for query '...' in scenario '...'

The query gives answers that are different from the expected answers. The scenario
gives the expected answers (`<query> expects answers [...] and unknowns [...]`).
Some older examples have an old `.le.tests` file adjacent to the program. In that
case, the expected answers can also come from that file.  
**Fix:** Examine the logic of your rules, or the facts in the scenario.

## Template '...' has no word of its own besides "is" (an error)

All the words of the template are between asterisks, but not the word *is*. An
example is `*the amount of other insurance* is *an amount*`. In the system, such a
template replaces the template that the system uses for arithmetic. Thus the system
reads each "... is ..." sentence of the program as a use of this template. This
includes a comparison of dates, for example `D is after or equal to S`. Each answer
that needs such a sentence stops with an error.  
**Fix:** Write the fixed words outside the asterisks:
`the amount of other insurance under *a policy* is *an amount*`.

## An aggregate speaks of something no condition before it names

An aggregate is a calculation on a set of values, for example a maximum. A conclusion
of a rule names a thing (`the capped amount for a claim component is ...`). An
aggregate in the rule also refers to that thing
(`the max of each V such that the payable benefit for the claim component is V`).
But no condition before the aggregate tells which thing it is. Thus the aggregate
uses all of these things together. The rule then gives one answer, but not for one
specific thing.  
**Fix:** Name the thing in a condition before the aggregate, for example
`a claim has the claim component`.

## The condition '...' shares nothing with the rest of its rule

A rule has two or more conditions. One condition contains only variables, or
variables and a name, and these variables are in no other part of the rule. A
variable is a part of a rule that different values can fill. An example is the
last condition of this rule:

```
a proposal has an established regulatory basis for a provider
    if the proposal involves the provider
    and the provider has a licence covering a financial service
    and an Australian financial services licence is current on a date.
```

This condition does not ask about the licence of the provider. It asks whether a
licence is current on a date, for any licence and any date. Thus the rule is true
when some other licence is current. Also, the system must examine each such fact for
each answer of the rule, and the answers become slow. A condition with a name and a
new variable, `and a case supplies agreement D`, is the same: it is true when any
case supplies the agreement. A condition whose first part is a name, `the start
date is a date`, asks about that named thing, and is not reported.  
**Fix:** Connect the condition to the rule. Use *the* for a thing that the rule
already names: `and the licence of the provider is current on the date of the
proposal`. If the rule really needs only that some such fact exists, declare a
template without variables for it (`there is a current licence.`). Then write a rule
that concludes it from the condition.

## The rule for '...' has a condition that is its own conclusion with a name in place of a variable

A variable is a part of a rule that different values can fill. In this rule,
each condition is the conclusion again, with a name (`paragraph a`,
`paragraph b`) in the place of the variable `a paragraph`:

```
a provider qualifies for an exemption under a paragraph
    if the provider qualifies for an exemption under paragraph a
    or the provider qualifies for an exemption under paragraph b.
```

The rules for paragraph a and paragraph b already give the conclusion. Thus this
rule gives no new correct answer. It gives wrong answers: it says that the
provider qualifies under each paragraph. Also, the rule uses itself to answer
each condition. With many paragraphs, the system examines them in each possible
order, and a query can take minutes.  
**Fix:** Delete the rule. A condition that asks for any paragraph (`and the
provider qualifies for an exemption under a paragraph`) gets its answers from the
rules for each paragraph.

## The name '...' and the name '...' differ only by the article

A template has argument places. An article in an argument place is part of the
name. This template has no article before its second argument place:

```
*a proposal* has *a check* with result *a result*.
```

A query asks `which proposal has the uk exemption check with result which
result`. Thus the query asks about the name `the uk exemption check`. A rule says
`a proposal has uk exemption check with result passes`. That rule is about the name
`uk exemption check`. For the system these are two different things. Thus the rule
does not answer the query.  
**Fix:** Write the name the same way in each rule, query, scenario and expected
answer. Use the article everywhere or nowhere. Or put the article into the words
of the template: `*a proposal* has the *a check* check with result *a result*`.

## In the rule for '...', a thing of the conclusion is named only in conditions under 'it is not the case that'

A condition under `it is not the case that` does not name a thing. It asks if the
sentence is true for anything. In this rule, only such conditions name the
proposal:

```
a proposal has the uk exemption check with result more information needed
    if it is not the case that
        the proposal passes the uk exemption check
    and it is not the case that
        the proposal fails the uk exemption check.
```

Thus the rule does not ask about one specific proposal. The answer shows the
proposal as `_`, a variable without a name, and the answer does not change with
the facts of the case.  
**Fix:** Before the negations, add a condition that names the thing. Use a fact
that each case gives about it, for example `if the proposal occurs on a date`.

## In the rule for '...', a thing of the conclusion is in no condition

The conclusion of the rule has a variable, and no condition of the rule names the
variable. Examine this rule:

```
a person likes cats
    if the weather is fine.
```

No condition names the person. Thus the rule has the meaning "each person likes cats
when the weather is fine", as the fact `a person likes cats.` has the meaning "each
person likes cats". The query `42 likes cats` succeeds. The answer to
`which person likes cats` shows the person as `_`, a variable without a name. The
type of the variable (`person`) does not stop the value 42. The system rejects a value
only when a fact gives the value a different type. A conclusion with `some`
(`some person likes cats if ...`) has the same meaning, and gets the same warning.
The system gives the warning only when no variable of the conclusion is in a
condition. A rule whose conditions name some of the variables of its conclusion
gets no warning.  
**Fix:** Add a condition that names the thing:
`a person likes cats if the person is a resident and the weather is fine.` If you
mean one individual, give its name in the conclusion:
`person one likes cats if the weather is fine.` If the rule must be true for each
value, you can keep the rule as it is.

## The template '...' has the same words as '...'

Two templates have the same words. Only the names in their argument places are
different. An argument place is a part of a template between asterisks, for
example `*an amount*`. The system does not use these names as types. Thus the
two templates are one relation, and each sentence of one template also agrees
with the other template. An example is this pair:

```
*an interest form* shows federal income tax withheld of *an amount*.
*a dividend form* shows federal income tax withheld of *an amount*.
```

A rule that adds the tax withheld on each dividend form also adds the tax
withheld on each interest form:

```
a return has dividend withholding of an amount T
    if T is the sum of each W such that
        a dividend form shows federal income tax withheld of W.
```

The system reports the pair only when a rule has a condition of this kind. In
the condition, only the name `a dividend form` tells the two kinds of form
apart: the conclusion of the rule does not name the form, and no other
condition tells which kind of form it is. A second condition with a template
of the same kind does not tell it either, for example
`a dividend form belongs to the return` beside `*an interest form* belongs to
*a return*`. One
relation for two kinds of thing is often correct, for example `the name of *a
person*` and `the name of *a company*`, when each rule says which thing it is
about.

A query of this kind also causes the warning. Consider `*a claim* is
accountable` and `*a report* is accountable`. The query `which report is
accountable` also gives each accountable claim, because only the name `report`
tells the two kinds apart. The query `which report is filed and the report is
accountable` does not cause the warning, because `is filed` tells which kind of
thing it is. A pair where one name is the last word of the other name, `*a funding
record*` and `*a record*`, is not reported.  
**Fix:** Give one of the two templates a word of its own, outside the argument
places: `*a dividend form* shows dividend tax withheld of *an amount*`. If the
two templates are one relation, keep one template.

## The template '...' has no words outside its argument places (an error)

All the words of the template are between asterisks. An example is
`*an exemption expressly covers a trustee service*; undefined.` A template of this
kind agrees with each sentence of the program. Thus the system read conditions such
as `the date is before 2027-03-31` and `the text of the policy is at "..."` as facts
of this template. The system now ignores the template.  
**Fix:** Write the fixed words outside the asterisks:
`*an exemption* expressly covers a trustee service; undefined.`

## The template '...' puts an apostrophe after an argument place

The template has a possessive after an argument place, for example
`*a provider*'s licence covers *a proposal*`. A sentence of the program writes the
possessive as one word: `the provider's licence covers the proposal`. Thus no sentence
agrees with this template, and the system reports each sentence as a sentence without
a template.  
**Fix:** Write the possessive with *of*, in the template and in the sentences:
`the licence of *a provider* covers *a proposal*`.

## Fact '...' introduces a variable ('a/an/some ...') rather than naming an individual

A fact contains a phrase with "a", "an" or "some", for example
`a person likes cats.` or `some person likes cats.` Such a phrase starts a variable.
A variable is a part of a sentence that different values can fill. In a fact, a
variable has the meaning "each": the fact is true for each person. Thus the query
`bob likes cats` succeeds, and the query `42 likes cats` succeeds also. Logical
English has no sentence with the meaning "one person, whose name is not known,
likes cats". The warning shows the fact as you wrote it. The system gives the warning
for a fact of the knowledge base and for a fact of a scenario, with one variable or
with more than one.  
**Fix:** Give a name to the individual: `bob likes cats.` When you do not know the
name, make one: `person one likes cats.` Do not write `any person`: the system
reads these two words as a name. If the fact must be true for each person, write a
rule with a condition: `a person likes cats if the person is a resident.` Then the
reader sees that the sentence is general. A different system that reads LE can give
`some` the meaning "there is one" in a fact. A fact that names its individual has the
same meaning in the two systems.

## Rule without variables: ...

The conclusion of the rule and the conditions of the rule do not contain a variable.
A variable is a part of a rule that different values can fill. Each part of this rule
names one specific value.  
**Fix:** Move the specific values into a scenario. A rule must use variables.

## The template '...' has no argument

No word of the template is between asterisks, but the template starts or ends with
an article ("a", "an"), as if it has an argument. An example is
`a taxpayer's earned income credit for 2026 is an amount.` As written, the template
is one statement. A scenario cannot say which taxpayer, and a question with "which"
replies with the words of the template.  
**Fix:** Put each argument place between asterisks:
`*a taxpayer*'s earned income credit for *a year* is *an amount*.`

## Query '...' gives different amounts for the same thing (several_amounts)

The `verify` tool of the MCP server shows this warning ([MCP](../api/mcp.md)). In a
scenario, a query gives two or more amounts of money for the same thing. An example
is both 0 and 75 as the dependent care deduction of one household. Usually two
rules both apply. A condition is missing in one rule, or one word of a template has
a typing error. Then the rule for "no deduction" does not see the fact that gives
the deduction.  
**Fix:** Make the rules exclude one another. If more than one amount is correct,
ask for the sum or the list of the amounts.

## Missing rules / Too many facts

- **Missing rules:** The program contains only facts and no rules.  
- **Too many facts:** The facts are more than 5 times the number of rules.  
**Fix:** Add rules that find conclusions from the facts.

---

**Note:** For a "Missing template" warning, the editor gives a **Quick Fix**. A
lightbulb shows the Quick Fix. The Quick Fix proposes a template and writes the
template into the program for you.
