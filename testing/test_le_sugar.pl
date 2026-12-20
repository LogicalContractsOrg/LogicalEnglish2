/*  Tests of le_sugar.pl: the long forms of a list of values and of the
    conditions of a section (language.md §18.1, §18.2) are written short, and
    the program means the same.

    swipl -g run_tests -t halt testing/test_le_sugar.pl
*/
:- use_module(library(plunit)).
:- use_module('../le_kbs').
:- use_module('../le_sugar').

fixture(Text) :-
    read_file_to_string('testing/fixtures/le/sugar_long_forms.le', Text, []).

passes(Text) :-
    tmp_file_stream(text, File, S), write(S, Text), close(S),
    le_kbs:runTestsFor(File, R),
    delete_file(File),
    R \== [],
    forall(member(X, R), X = pass(_, _)).

:- begin_tests(le_sugar).

test(list_of_values) :-
    fixture(T0),
    le_sugar_lists(T0, T),
    assertion(sub_string(T, _, _, _, "and the loss is caused by any of the following:\n        escape of water; or\n        theft.")),
    assertion(\+ sub_string(T, _, _, _, "is in [")),
    assertion(passes(T)).

test(section_conditions) :-
    fixture(T0),
    le_sugar_sections(T0, T),
    assertion(sub_string(T, _, _, _, "section exclusions applies where:\n    the loss is to a property\n    and the property is part of the buildings.")),
    assertion(sub_string(T, _, _, _, "a loss is excluded\n    if the loss is caused gradually.")),
    assertion(passes(T)).

test(both_and_unchanged_meaning) :-
    fixture(T0),
    assertion(passes(T0)),
    le_sugar(T0, [], T),
    assertion(T \== T0),
    assertion(passes(T)).

%   A membership whose thing is used again is left as it is.
test(thing_used_elsewhere_is_kept) :-
    T0 = "a loss is odd\n    if the loss is caused by a cause\n    and the cause is in [fire, storm]\n    and the cause is recent.\n",
    le_sugar_lists(T0, T),
    assertion(T == T0).

:- end_tests(le_sugar).
