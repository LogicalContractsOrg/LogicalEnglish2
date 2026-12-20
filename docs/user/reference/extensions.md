# Logical English Extensions

*Kind: reference · Audience: users, developers, the assistants (read whole by the LLM features where the extensions are loaded) · Status: current (2026-12-20)*

The constructs on this page work only where the proprietary `le_extensions.pl`
module is installed, which is the case on the hosted Logical English (LE) service.
A server without the module, such as a new copy of this published code, cannot read
a program that uses one of these constructs, so the program fails before it runs.
The module is installed as a symbolic link (a file that points to the real file)
next to the LE2 sources; see the InsurLE2 README.

The section numbers continue from the language reference
([language.md](language.md) §15). Three things that began as extensions are now
described there as core Logical English, which every server understands: `only if`
rules (§15.1), rule labels and provenance (§15.5) and embedded `prolog` goals
(§15.6). The other sections this page mentions (§2.2, §4, §13, …) are also in the
language reference.

## Contents
- [15.2 `which` relative clauses](#152-which-relative-clauses-requires-le_extensionspl)
- [15.3 `unless` inside rule bodies](#153-unless-inside-rule-bodies-requires-le_extensionspl)
- [15.4 Grouped alternatives](#154-grouped-alternatives-either--any-of--at-least-one-of--all-of-requires-le_extensionspl)
- [15.5 Numbered rule bodies](#155-numbered-rule-bodies-requires-le_extensionspl)
- [15.7 Prepositional chaining](#157-prepositional-chaining-requires-le_extensionspl)

### 15.2 `which` relative clauses **[requires le_extensions.pl]**
`which` continues a condition with one more clause about the **last variable** of
the condition immediately before it, so that you do not have to write the name of
that variable a second time:
```le
a person is an ancestor of a descendant if
    the person is a parent of a child
    which is an ancestor of the descendant.
```
(In this example, `which` means `the child`.) Rule heads and facts can also have
`which` clauses ("big conclusions"). In **rule heads and facts**, the head keeps
only the words before the first `which`. Each `which` clause becomes one more
condition of the rule:
```le
we will cover a cost
    which is in respect of a damage
    which is caused by a burst pipe
if it is not the case that
    the damage is caused by wear and tear or negligence.
```
The system reads this rule as the conclusion `we will cover a cost`, with the two
`which` clauses as more conditions. A fact on its own with `which` clauses becomes
a rule in the same way.

### 15.3 `unless` inside rule bodies **[requires le_extensions.pl]**
Core Logical English has two forms. The first form is `Head if Body unless Condition.`
(§4). The second form is `Head unless Body.`, which means
`Head if it is not the case that Body`. The extension also lets you write `unless`
(or `and unless`) **inside** a body, either on the same line as the condition it
denies or at the start of an indented block. In both cases it means
`and it is not the case that <the negated conditions>`:
```le
we will pay a claim if
    the claim is covered
    and unless
        the claim is fraudulent
        and the fraud is proven.
```

### 15.4 Grouped alternatives: `either:` / `any of:` / `at least one of:` / `all of:` **[requires le_extensions.pl]**
A body line that contains one of these connecting words groups the indented lines
below it. `either`, `any of` and `at least one of` join those lines with *or*, so
one of them is enough; `all of` joins them with *and*, so each must be true, and is
useful inside an `or` block. Each line immediately below the connecting word is one
alternative, and each alternative can have its own shape, so an `all of` inside an
`either` still needs all of its own lines:
```le
the claimant is eligible for a pension if
    either
        the claimant is poor
        all of
            the claimant is sick
            the claimant has been sick for more than 6 months
            it is not the case that
                the claimant has another form of income
        the claimant has been entitled to a pension previously.
```
In a numbered body (§15.5), an item can deny a condition, for example
`1.2.3. it is not the case that the claimant has another form of income; or`. The
denied condition can be on the item's own line, as in that example, or in the
numbered items below it (`1.2.3. it is not the case that:` followed by
`1.2.3.1. ...`).

A line with words before `any of the following:` (for example `the loss is
caused by any of the following:`) is not this block: it is a list of values of
core Logical English ([language.md §18.1](language.md#181-lists-of-values-any-of-the-following)),
whose lines are values that complete the line, not whole sentences. A write-back
to a numbered item (`item 4.2 of rule jd does not apply if …`) is not available;
a write-back names a whole rule ([language.md §18.3](language.md#183-write-backs-rule--does-not-apply-if-)).

### 15.5 Numbered rule bodies **[requires le_extensions.pl]**
A rule can have a label, written `rule <name>: Head if ...`. A rule can also have
`with provenance`, which records the source of the rule. The label and the
provenance are parts of core Logical English: see
[language.md §15.5](language.md#155-rule-labels-and-provenance).

When the extension is installed, you can write a rule body that starts with `if:` as
a numbered outline, whose numbers follow those of a statute or of a clause in a
contract:
```le
rule jd:
an A has a relevant asset a B if:
1. the A is affiliated with a C; and
2. the C is connected to a D; and
3. the D owns the B; and
4. either:
4.1. the B is used in the business of the A; or
4.2. all of:
4.2.1. the A is connected to an E; and
4.2.2. the B is used in the business of the E.
```
`le_source_element(RuleID, Designator, Goal)` gets each numbered condition by its
number, for example goal 4.2.1 of rule `jd`. With that number, a reader can find the
words of the statute or contract that the condition came from. See
`examples/moreExamples/language/extensions/numbering_test.le`.

### 15.7 Prepositional chaining **[requires le_extensions.pl]**
§2.2 describes the `; prepositional` template marker and how to use it in a chain.
In a chain you do not write the first argument, so one sentence means more than one
condition joined by *and*. The extensions module works out the chain.
