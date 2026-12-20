# Constructs from the wordings of policies and laws

Small programs, one for each construct of the
[language reference](/docs/user/reference/language) §18, with the arithmetic
functions `min` and `max` of §7. Each construct is a short form of ordinary
Logical English, so the answers, explanations and tests are those of the long
form. Each program's scenarios check its construct.

| Program | Construct | Reference |
|---|---|---|
| [min_max](min_max.le?scenario=tv&query=settle) | `min(A, B)` and `max(A, B)` in arithmetic | §7 |
| [lists](lists.le?scenario=leak&query=paid) | lists of values: `any of the following:`, `none of the following:`, `all of the following:`, a list with a name | §18.1 |
| [sections](sections.le?scenario=leak&query=paid) | conditions shared by a section: `section buildings applies where:` | §18.2 |
| [writebacks](writebacks.le?scenario=sprinkler&query=ex) | write-backs: `rule … does not apply if …`, three levels deep, and an endorsement | §18.3 |
| [amounts](amounts.le?scenario=tv&query=settle) | amount phrases: `whichever is the less`, `less`, `up to`, `the least of the following:` | §18.4 |
| [chains](chains.le?scenario=chain&query=ex) | causal chains: `; chain of:` | §18.5 |

The examples come from insurance wordings: the FEMA flood policy
(`examples/regulatory/fema`), the ISO homeowners form and a UK business policy.
