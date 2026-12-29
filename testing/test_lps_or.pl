/** <module> LE for LPS: `or` among conditions, and events observed too early

    An `or` of fluents or events was written as a Prolog `;` around
    `holds(F, T)`: the run stopped with an existence error, or, in a
    constraint, the constraint never applied. After a condition with its own
    time the `or` was read as `and`. Such a body is now one rule for each
    alternative (le_lps.pl, alternative/2), and an `or` where LPS has no
    reading of it is refused.

    An event observed `from 0 to 1` was left out of the run without a word: it
    is an error.

    Run with:  swipl -q -g run_tests -t halt testing/test_lps_or.pl
*/

:- module(test_lps_or, []).

:- use_module(library(plunit)).
:- use_module('../le_lps').
:- use_module('../le_lps_write').

head("the target language is: lps.

the maximum time is 5.

the events are:
    the bell rings.
    *a person* speaks.

the actions are:
    *a person* wakes.

the fluents are:
    *a person* is cold.
    *a person* is hot.
    *a person* is unwell.
    the count is *a number*.

the templates are:
    *a person* may enter.
    *a person* owns the house.
    *a person* rents the house.
    *a number* is unusual.

the knowledge base t includes:

").

translated(Body, Lines, Errors) :-
    head(H), string_concat(H, Body, Doc),
    le_lps_text(Doc, Text, _, Issues),
    split_string(Text, "\n", "", Lines),
    findall(T, member(le_lps_issue(error, T, _, _, _), Issues), Errors).

has(Body, Expected) :-
    translated(Body, Lines, Errors),
    assertion(Errors == []),
    forall(member(E, Expected), assertion(member(E, Lines))),
    assertion(\+ ( member(L, Lines), sub_string(L, _, _, _, ";") )).

refused(Body, Type) :-
    translated(Body, _, Errors),
    assertion(memberchk(Type, Errors)).

:- begin_tests(lps_or).

test(reactive_rule) :-
    has("if a person is cold\n    or the person is hot\nthen the person wakes.",
        ["reactive_rule([holds(is_cold(A),B)],[happens(wakes(A),B,C)]).",
         "reactive_rule([holds(is_hot(A),B)],[happens(wakes(A),B,C)])."]).

%   The `or` after a condition with its own time was read as `and`.
test(events_with_their_times) :-
    has("if the bell rings from a first time to a second time\n    or bob speaks from the first time to the second time\nthen bob wakes from the second time.",
        ["reactive_rule([happens(the_bell_rings,A,B)],[happens(wakes(bob),B,C)]).",
         "reactive_rule([happens(speaks(bob),A,B)],[happens(wakes(bob),B,C)])."]).

test(law_with_two_triggers) :-
    has("when the bell rings\n    or bob speaks\nthen bob is cold.",
        ["initiated(happens(the_bell_rings,A,B),is_cold(bob),[]).",
         "initiated(happens(speaks(bob),A,B),is_cold(bob),[])."]).

test(constraint) :-
    has("it must not be true that\n    a person wakes\n    and the person is cold\n        or the person is hot.",
        ["d_pre([happens(wakes(A),B,C),holds(is_cold(A),B)]).",
         "d_pre([happens(wakes(A),B,C),holds(is_hot(A),B)])."]).

test(intensional_fluent) :-
    has("a person is unwell at a time\n    if the person is cold at the time\n    or the person is hot at the time.",
        ["l_int(holds(is_unwell(A),B),[holds(is_cold(A),B)]).",
         "l_int(holds(is_unwell(A),B),[holds(is_hot(A),B)])."]).

test(negated_or_is_two_negations) :-
    has("if a person is unwell\n    and it is not the case that\n        the person is cold\n        or the person is hot\nthen the person wakes.",
        ["reactive_rule([holds(is_unwell(A),B),holds(not(is_cold(A)),B),holds(not(is_hot(A)),B)],[happens(wakes(A),B,C)])."]).

test(timeless_rule) :-
    has("a person may enter\n    if the person owns the house\n    or the person rents the house.",
        ["l_timeless(may_enter(A),[owns_the_house(A)]).",
         "l_timeless(may_enter(A),[rents_the_house(A)])."]).

%   An `or` of comparisons is a goal that LPS runs as it is.
test(comparisons_stay) :-
    translated("a number is unusual\n    if the number < 2\n    or the number > 10.", Lines, Errors),
    assertion(Errors == []),
    assertion(member("l_timeless(is_unusual(A),[(A<2;A>10)]).", Lines)).

test(refused_in_a_conclusion) :-
    refused("if a person is cold\nthen the person wakes\n    or the person speaks.", not_lps).
test(refused_in_the_effects_of_a_law) :-
    refused("when the bell rings\nthen bob is cold\n    or bob is hot.", not_lps).
test(refused_in_a_count) :-
    refused("if N is the count of each P such that\n        P is cold\n        or P is hot\n    and N > 1\nthen bob wakes.", not_lps).
test(refused_in_initially) :-
    refused("initially bob is cold\n    or bob is hot.", not_lps).

test(too_early) :-
    refused("when the bell rings then bob is cold.\n\nscenario one is:\n    the bell rings from 0 to 1.", lps_observed_too_early).
test(too_early_short_form) :-
    refused("when the bell rings then bob is cold.\n\nscenario one is:\n    the bell rings at 0.", lps_observed_too_early).
test(from_1_to_2_is_observed) :-
    has("when the bell rings then bob is cold.\n\nscenario one is:\n    the bell rings from 1 to 2.",
        ["observe([the_bell_rings],2)."]).

%   A person who is both is counted once; two events are two happenings.
test(an_update_is_made_once) :-
    has("when a person speaks\n    and the person is cold\n        or the person is hot\nthen the count that is a number becomes number + 1.",
        ["updated(happens(speaks(A),B,C),the_count_is(D),D-E,[holds(is_cold(A),B),E is D+1]).",
         "updated(happens(speaks(A),B,C),the_count_is(D),D-E,[holds(is_hot(A),B),holds(not(is_cold(A)),B),E is D+1])."]).
test(two_triggers_update_twice) :-
    has("when the bell rings\n    or bob speaks\nthen the count that is a number becomes number + 1.",
        ["updated(happens(the_bell_rings,A,B),the_count_is(C),C-D,[D is C+1]).",
         "updated(happens(speaks(bob),A,B),the_count_is(C),C-D,[D is C+1])."]).

test(the_converter_leaves_it_out_and_says_so, [nondet]) :-
    le_lps_from_internal([events([e]), fluents([f]), initiated(happens(e,_,_), f, []),
                          observe([e], 1), observe([e], 3)], [kb(t)], Text, Issues),
    assertion(memberchk(issue(warning, lps_observed_too_early, _), Issues)),
    assertion(\+ sub_string(Text, _, _, _, "from 0 to 1")),
    assertion(sub_string(Text, _, _, _, "from 2 to 3")).

:- end_tests(lps_or).
