# Migration ledger: criminaljustice

Source: an s(CASP) program — criminaljustice-scasp.pl
Translator: LE2 migration/scasp (scasp_twin.pl)
Date: 2026-12-13

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 28 |
| approximated | 0 |
| residue | 0 |
| **total** | 28 |

Fidelity: **2 of 2** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| has_with_in_under_of/6 | predicate | encoded | a template (the #pred wording, else a naive one) | *a person* has *a right* with *a thing* in *a proceeding* under *an article* of *a law* |  |
| exception_to_applies_to_under_of/4 | predicate | encoded | a template (the #pred wording, else a naive one) | exception to *an article* applies to *a person* under *an article* of *a law* |  |
| member/2 | predicate | encoded | a template (the #pred wording, else a naive one) | *a thing* is the member of *a second thing* | Source defect: the source states facts of member/2, the name of a built-in, and its rules call only the built-in, so nothing reads them (the verifier reports the facts unconsumed). |
| is_in/3 | predicate | encoded | a template (the #pred wording, else a naive one) | *a person* is *a status* in *a proceeding* |  |
| is_involved_in/2 | predicate | encoded | a template (the #pred wording, else a naive one) | *a person* is involved in *a proceeding* |  |
| is_ongoing/1 | predicate | encoded | a template (the #pred wording, else a naive one) | *a proceeding* is ongoing |  |
| knows/2 | predicate | encoded | a template (the #pred wording, else a naive one) | *a person* knows *a language* |  |
| has_been_made_aware_that/2 | predicate | encoded | a template (the #pred wording, else a naive one) | *a person* has been made aware that *a fact* | Declared dynamic by the source and given no clause there: data a scenario supplies, so the twin marks its template a scenario element (; undefined). |
| understands/2 | predicate | encoded | a template (the #pred wording, else a naive one) | *a person* understands *a language* | Declared dynamic by the source and given no clause there: data a scenario supplies, so the twin marks its template a scenario element (; undefined). |
| is_represented_by/2 | predicate | encoded | a template (the #pred wording, else a naive one) | *a person* is represented by *a lawyer* | Declared dynamic by the source and given no clause there: data a scenario supplies, so the twin marks its template a scenario element (; undefined). |
| speaks/2 | predicate | encoded | a template (the #pred wording, else a naive one) | *a person* speaks *a language* | Declared dynamic by the source and given no clause there: data a scenario supplies, so the twin marks its template a scenario element (; undefined). |
| has/2 | predicate | encoded | a template (the #pred wording, else a naive one) | *a proceeding* has *a status* | Declared dynamic by the source and given no clause there: data a scenario supplies, so the twin marks its template a scenario element (; undefined). |
| is_in_danger_of/2 | predicate | encoded | a template (the #pred wording, else a naive one) | *a person* isin danger of *a thing* | Declared dynamic by the source and given no clause there: data a scenario supplies, so the twin marks its template a scenario element (; undefined). |
| is_in_the_language/2 | predicate | encoded | a template (the #pred wording, else a naive one) | *a proceeding* isin the language *a language* | Declared dynamic by the source and given no clause there: data a scenario supplies, so the twin marks its template a scenario element (; undefined). |
| has_in_under/4 | predicate | encoded | a template (the #pred wording, else a naive one) | *a person* has *a right* in *a proceeding* under *an article* | As in the source: declared and never used (the verifier reports the template unused). |
| is_an_exception_to/2 | predicate | encoded | a template (the #pred wording, else a naive one) | *an exception* is an exception to *an article* | As in the source: declared and never used (the verifier reports the template unused). |
| has_in/3 | predicate | encoded | a template (the #pred wording, else a naive one) | *a person* has *a right* in *a proceeding* | As in the source: declared and never used (the verifier reports the template unused). |
| a clause of has_with_in_under_of/6 | rule | encoded | a clause -> an LE rule | *a person* has *a right* with *a thing* in *a proceeding* under *an article* of *a law* |  |
| a clause of exception_to_applies_to_under_of/4 | rule | encoded | a clause -> an LE rule | exception to *an article* applies to *a person* under *an article* of *a law* |  |
| a clause of member/2 | rule | encoded | a clause -> an LE rule | *a thing* is the member of *a second thing* |  |
| a clause of is_in/3 | rule | encoded | a clause -> an LE rule | *a person* is *a status* in *a proceeding* |  |
| a clause of is_involved_in/2 | rule | encoded | a clause -> an LE rule | *a person* is involved in *a proceeding* |  |
| a clause of is_ongoing/1 | rule | encoded | a clause -> an LE rule | *a proceeding* is ongoing |  |
| a clause of knows/2 | rule | encoded | a clause -> an LE rule | *a person* knows *a language* |  |
| Scenario one | scenario | encoded | an LE1 scenario -> a scenario | one |  |
| Scenario two | scenario | encoded | an LE1 scenario -> a scenario | two |  |
| ?- exception_to_applies_to_under_of(_1486,_1488,_1490,_1492) | query | encoded | a ?- query -> a query, asked in every scenario | the queries |  |
| a fact of member/2 with a variable | source | encoded | as the source has it | the rules | As in the source: a fact with a variable holds for every value of it (the verifier notes a fact that introduces a variable). |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| one | query_1 | pass |  |
| two | query_1 | pass |  |

