/** <module> LE for LPS: where a predicate is used, and which rules a run reaches

    Two fixes of 1 December 2026, found on lps2's examples/le/life.le:

    - le_lps_occurrences/4: the predicate of the sentence at a character, and
      each place of the document that uses it. lps2's editor searched for the
      word under the cursor, and found `the` in every line.
    - `untested_predicate` counts the sentences that only LPS has as users of
      a predicate. A rule with no time that a reactive rule uses had the
      warning, in a document that by its nature has no query.

    Run with:  swipl -q -g run_tests -t halt testing/test_lps_occurrences.pl
*/

:- module(test_lps_occurrences, []).

:- use_module(library(plunit)).
:- use_module('../le_lps').
:- use_module('../le_kbs').

doc("the target language is: lps.

the maximum time is 3.

the actions are:
    *a person* rests.

the fluents are:
    *a person* is tired.

the templates are:
    *a person* is a worker.
    *a person* may rest.
    *a person* is idle.

the knowledge base workers includes:

bob is a worker.

a person may rest if
    the person is a worker.

a person is idle if
    the person is a worker.

initially bob is tired.

if a person is tired at a time
    and the person may rest
then the person rests from the time.

when a person rests
then it is not the case that the person is tired.
").

%   The occurrences of the predicate of the first sentence that has Needle.
occurrences(Needle, Label, Pairs) :-
    doc(Doc),
    le_kbs:load_text(Doc, KB),
    sub_string(Doc, Offset, _, _, Needle), !,
    Offset1 is Offset + 2,
    le_lps_occurrences(KB, Doc, Offset1, D),
    Label = D.le,
    findall(L-K, ( member(O, D.occurrences), L = O.line, K = O.kind ), Pairs).

:- begin_tests(lps_occurrences).

test(from_a_condition_of_a_reactive_rule) :-
    occurrences("the person may rest\n", _, Pairs),
    assertion(Pairs == [13-template, 20-head, 29-condition]).

test(from_the_head_of_a_rule) :-
    occurrences("a person may rest if", _, Pairs),
    assertion(Pairs == [13-template, 20-head, 29-condition]).

test(a_fluent) :-
    occurrences("a person is tired at a time", _, Pairs),
    assertion(Pairs == [9-template, 26-initially, 28-condition, 33-conclusion]).

test(an_action) :-
    occurrences("a person rests\nthen", _, Pairs),
    assertion(Pairs == [6-template, 30-conclusion, 32-condition]).

test(a_fact_and_its_uses) :-
    occurrences("bob is a worker", _, Pairs),
    assertion(Pairs == [12-template, 18-fact, 21-condition, 24-condition]).

test(nothing_at_a_keyword, [fail]) :-
    doc(Doc),
    le_kbs:load_text(Doc, KB),
    le_lps_occurrences(KB, Doc, 3, _).

%   `may rest` is used by a reactive rule: no warning. `is idle` is used by
%   nothing: the warning stays.
test(a_run_reaches_what_its_sentences_use) :-
    doc(Doc),
    le_lps_text(Doc, _, _, Issues),
    findall(M, member(le_lps_issue(warning, untested_predicate, M, _, _), Issues), Ms),
    assertion(Ms = [_]),
    Ms = [M],
    assertion(sub_atom(M, _, _, _, 'is idle')).

:- end_tests(lps_occurrences).
