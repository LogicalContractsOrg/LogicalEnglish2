# Logical English Load-Time Warnings

*Kind: guide · Audience: users · Status: current (2026-10-04)*

The system shows these warnings when it loads a program. They apply only to programs
that the system can already read, in which every sentence is written correctly. Each
warning below says what the system found and how to fix it.

## Missing template for '...'

A phrase of more than one word is in the conditions of a rule, but the program
declares no template for it. A template is the sentence pattern that gives LE the
words of a sentence.  
**Fix:** Add a template for the phrase to the `the templates are:` section.

## Undefined predicate '...'

A rule uses a predicate in its conditions, but no part of the program says when that
statement is true. (A predicate is a kind of statement.) No rule concludes it, and no
scenario gives it as a fact.  
**Fix:** Add a rule that defines the predicate, or add facts for it in the scenarios
that need them.

## This predicate is not tested by any query: '...'

The rules define this predicate and the scenarios do not give it, but no `query` in
the program can reach it. The warning identifies the predicate by its template
(`*a claim* is covered under *a section*`) and points to the first rule that
concludes it.  
**Fix:** Add a query that tests the predicate, and expected answers for it with
`expects answers` in a scenario.

## This template is never used: '...'

The program declares a template that no other part of the program uses: no rule's
conclusion or conditions, no fact, no scenario and no query. Words that nothing uses
distract the reader, and nothing ever tests them. Programs written by a computer
often contain such classifications (`*a cost* is a cost; undefined.`) that no rule
uses.  
**Fix:** Delete the template, or use it.

## Test failed for query '...' in scenario '...'

The query gives answers other than the expected answers, which the scenario states
(`<query> expects answers [...] and unknowns [...]`). Some older examples have an
old `.le.tests` file next to the program; the expected answers can also come from
that file.  
**Fix:** Examine the logic of your rules, or the facts in the scenario.

## Template '...' has no word of its own besides "is" (an error)

All the words of the template are between asterisks except *is*, for example
`*the amount of other insurance* is *an amount*`. Such a template replaces the
template that the system uses for arithmetic, so the system reads every "... is ..."
sentence of the program as a use of it, including a comparison of dates such as
`D is after or equal to S`. Each answer that needs such a sentence stops with an
error.  
**Fix:** Write the fixed words outside the asterisks:
`the amount of other insurance under *a policy* is *an amount*`.

## An aggregate speaks of something no condition before it names

An aggregate is a calculation on a set of values, for example a maximum. Here the
rule's conclusion names a thing (`the capped amount for a claim component is ...`),
and an aggregate in the rule refers to it as well
(`the max of each V such that the payable benefit for the claim component is V`).
But no condition before the aggregate says which thing it is, so the aggregate uses
all such things together, and the rule gives one answer that is not about any one
of them.  
**Fix:** Name the thing in a condition before the aggregate, for example
`a claim has the claim component`.

## The condition '...' shares nothing with the rest of its rule

A rule has two or more conditions, and one of them contains only variables, or
variables and a name, that appear nowhere else in the rule. (A variable is a part of
a rule that different values can fill.) The last condition of this rule is an
example:

```
a proposal has an established regulatory basis for a provider
    if the proposal involves the provider
    and the provider has a licence covering a financial service
    and an Australian financial services licence is current on a date.
```

This condition does not ask about the provider's licence. It asks whether any licence
is current on any date, so the rule is true when some other licence is current. The
system must also examine each such fact for each answer of the rule, which makes the
answers slow. A condition with a name and a new variable, such as
`and a case supplies agreement D`, has the same problem: it is true when any case
supplies the agreement. A condition whose first part is a name, such as `the start
date is a date`, asks about that named thing, and is not reported.  
**Fix:** Connect the condition to the rule. Use *the* for a thing that the rule
already names: `and the licence of the provider is current on the date of the
proposal`. If the rule really needs only that some such fact exists, declare a
template without variables for it (`there is a current licence.`) and write a rule
that concludes it from the condition.

## The rule for '...' has a condition that is its own conclusion with a name in place of a variable

In this rule, each condition is the conclusion again, with a name (`paragraph a`,
`paragraph b`) in place of the variable `a paragraph`:

```
a provider qualifies for an exemption under a paragraph
    if the provider qualifies for an exemption under paragraph a
    or the provider qualifies for an exemption under paragraph b.
```

The rules for paragraph a and paragraph b already give the conclusion, so this rule
adds no correct answer. It does add wrong ones: it says that the provider qualifies
under every paragraph. The rule also uses itself to answer each condition, so with
many paragraphs the system tries them in every possible order, and a query can take
minutes.  
**Fix:** Delete the rule. A condition that asks for any paragraph (`and the
provider qualifies for an exemption under a paragraph`) gets its answers from the
rules for each paragraph.

## The name '...' and the name '...' differ only by the article

An article in an argument place of a template is part of the name. This template has
no article before its second argument place:

```
*a proposal* has *a check* with result *a result*.
```

The query `which proposal has the uk exemption check with result which result`
therefore asks about the name `the uk exemption check`, while the rule
`a proposal has uk exemption check with result passes` is about the name
`uk exemption check`. For the system these are two different things, so the rule
does not answer the query.  
**Fix:** Write the name the same way in every rule, query, scenario and expected
answer: with the article everywhere or nowhere. Or put the article into the words
of the template: `*a proposal* has the *a check* check with result *a result*`.

## In the rule for '...', a thing of the conclusion is named only in conditions under 'it is not the case that'

A condition under `it is not the case that` does not name a thing: it asks whether the
sentence is true for anything. In this rule, only such conditions name the proposal:

```
a proposal has the uk exemption check with result more information needed
    if it is not the case that
        the proposal passes the uk exemption check
    and it is not the case that
        the proposal fails the uk exemption check.
```

So the rule does not ask about any one proposal. The answer shows the proposal as
`_`, a variable without a name, and it does not change with the facts of the case.  
**Fix:** Before the negations, add a condition that names the thing, using a fact
that every case gives about it, for example `if the proposal occurs on a date`.

## In the rule for '...', a thing of the conclusion is in no condition

The rule's conclusion has a variable, and no condition of the rule names it, as in
this rule:

```
a person likes cats
    if the weather is fine.
```

No condition names the person, so the rule means "every person likes cats when the
weather is fine", just as the fact `a person likes cats.` means "every person likes
cats". The query `42 likes cats` succeeds, and the answer to `which person likes
cats` shows the person as `_`, a variable without a name. The variable's type
(`person`) does not stop the value 42: the system rejects a value only when a fact
gives the value another type. A conclusion with `some` (`some person likes cats if
...`) means the same and gets the same warning. The warning appears only when no
variable of the conclusion is in a condition; a rule whose conditions name some of
its conclusion's variables gets none.  
**Fix:** Add a condition that names the thing:
`a person likes cats if the person is a resident and the weather is fine.` If you
mean one individual, give its name in the conclusion:
`person one likes cats if the weather is fine.` If the rule must be true for every
value, you can keep it as it is.

## The template '...' has the same words as '...'

Two templates have the same words, and only the names in their argument places
differ. (An argument place is a part of a template between asterisks, for example
`*an amount*`.) The system does not use these names as types, so the two templates
are one relation, and every sentence of one also agrees with the other. For example:

```
*an interest form* shows federal income tax withheld of *an amount*.
*a dividend form* shows federal income tax withheld of *an amount*.
```

A rule that adds the tax withheld on each dividend form then also adds the tax
withheld on each interest form:

```
a return has dividend withholding of an amount T
    if T is the sum of each W such that
        a dividend form shows federal income tax withheld of W.
```

The system reports the pair only when a rule has a condition like this one, in which
only the name `a dividend form` tells the two kinds of form apart: the rule's
conclusion does not name the form, and no other condition says which kind it is. A
second condition with a template of the same kind does not say it either, for
example `a dividend form belongs to the return` beside `*an interest form* belongs to
*a return*`. One relation for two kinds of thing is often correct, for example
`the name of *a person*` and `the name of *a company*`, when each rule says which
thing it is about.

A query can cause the warning too. With `*a claim* is accountable` and `*a report* is
accountable`, the query `which report is accountable` also gives each accountable
claim, because only the name `report` tells the two kinds apart. The query `which
report is filed and the report is accountable` does not cause the warning, because
`is filed` says which kind of thing it is. A pair in which one name is the last word
of the other, such as `*a funding record*` and `*a record*`, is not reported.  
**Fix:** Give one of the two templates a word of its own, outside the argument
places: `*a dividend form* shows dividend tax withheld of *an amount*`. If the
two templates are one relation, keep only one.

## The template '...' has no words outside its argument places (an error)

All the words of the template are between asterisks, for example
`*an exemption expressly covers a trustee service*; undefined.` Such a template
agrees with every sentence of the program, so the system used to read conditions
such as `the date is before 2027-03-31` and `the text of the policy is at "..."` as
facts of this template. The system now ignores the template.  
**Fix:** Write the fixed words outside the asterisks:
`*an exemption* expressly covers a trustee service; undefined.`

## The template '...' puts an apostrophe after an argument place

The template has a possessive after an argument place, for example
`*a provider*'s licence covers *a proposal*`. A sentence of the program writes the
possessive as one word (`the provider's licence covers the proposal`), so no sentence
agrees with this template, and the system reports each such sentence as a sentence
without a template.  
**Fix:** Write the possessive with *of*, in the template and in the sentences:
`the licence of *a provider* covers *a proposal*`.

## Fact '...' introduces a variable ('a/an/some ...') rather than naming an individual

A fact contains a phrase with "a", "an" or "some", for example
`a person likes cats.` or `some person likes cats.` Such a phrase starts a variable,
and in a fact a variable means "every": the fact is true for every person. So the
query `bob likes cats` succeeds, and so does `42 likes cats`. Logical English has no
sentence that means "one person, whose name is not known, likes cats". The warning
shows the fact as you wrote it. It appears for a fact of the knowledge base and for
a fact of a scenario, with one variable or more.  
**Fix:** Give the individual a name: `bob likes cats.` When you do not know the
name, make one up: `person one likes cats.` Do not write `any person`, because the
system reads these two words as a name. If the fact must be true for every person,
write a rule with a condition, `a person likes cats if the person is a resident.`,
so that the reader sees that the sentence is general. Another system that reads LE
may give `some` the meaning "there is one" in a fact; a fact that names its
individual means the same in both systems.

## Rule without variables: ...

Neither the rule's conclusion nor its conditions contain a variable: every part of
the rule names one specific value.  
**Fix:** Move the specific values into a scenario. A rule must use variables.

## The template '...' has no argument

No word of the template is between asterisks, but the template starts or ends with
an article ("a", "an"), as if it had an argument. An example is
`a taxpayer's earned income credit for 2026 is an amount.` As written, the template
is one statement: a scenario cannot say which taxpayer, and a question with "which"
replies with the words of the template.  
**Fix:** Put each argument place between asterisks:
`*a taxpayer*'s earned income credit for *a year* is *an amount*.`

## Query '...' gives different amounts for the same thing (several_amounts)

The `verify` tool of the MCP server shows this warning ([MCP](../api/mcp.md)). In a
scenario, a query gives two or more amounts of money for the same thing, for example
both 0 and 75 as one household's dependent care deduction. Usually two rules both
apply: a condition is missing from one of them, or a word of a template has a typing
error, so the rule for "no deduction" does not see the fact that gives the
deduction.  
**Fix:** Make the rules exclude one another. If more than one amount is correct,
ask for the sum or the list of the amounts.

## Missing rules / Too many facts

- **Missing rules:** The program contains facts and no rules.  
- **Too many facts:** The program has more than five times as many facts as rules.  
**Fix:** Add rules that draw conclusions from the facts.

---

**Note:** For a "Missing template" warning, the editor offers a **Quick Fix**, shown
by a lightbulb. The Quick Fix proposes a template and writes it into the program for
you.
