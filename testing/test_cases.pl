/** <module> Case searches: every case in which a goal holds, and properties

    docs/user/reference/language.md §17.11; le_cases.pl.

    Run with:  swipl -q -g run_tests -t halt testing/test_cases.pl
    (or via testing/run_tests.sh unit)
*/

:- module(test_cases, []).

:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module('../le_kbs').
:- use_module('../le_tools').

%   The cases of a query, each as cs(Words, CoveredBy, ScenarioText).
cases_of(KB, Query, Cases) :-
    createSession(KB, SM),
    KB:query_info(Query, le_cases(Goal, Mode, _), _),
    le_cases:cases(Goal, Mode, SM, KB, Cs),
    destroySession(SM),
    findall(cs(Text, Covered, Scenario),
            ( member(C-_, Cs),
              le_cases:case_words(KB, C, Ws), atomic_list_concat(Ws, ' ', Text),
              le_cases:case_json(KB, C, J),
              ( get_dict(coveredBy, J, Covered) -> true ; Covered = none ),
              ( get_dict(scenario, J, Scenario) -> true ; Scenario = none ) ),
            Cases).

answers(KB, Scenario, Query, Answers) :-
    createSession(KB, SM),
    setScenarion(SM, Scenario),
    findall(A, ( query(SM, Query, I, _, _), canonical_string(I, A) ), Answers0),
    destroySession(SM),
    msort(Answers0, Answers).

:- begin_tests(cases).

% Six ways to British citizenship by birth; the program's scenarios cover
% three of them (`harry` states the father as a fact, which no rule reads as
% a scenario element, so it covers none).
test(citizenship_cases, [nondet]) :-
    load_text("the target language is: prolog.

the templates are:
*a person* acquires British citizenship on *a date*.
*a person* is born in *a place* on *a date*,
*a date* is after commencement,
*a person* is the mother of *a person*,
*a person* is the father of *a person*,
*a person* is a British citizen on *a date*,
*a person* is settled in the UK on *a date*,
*a person* says that *a sentence*,
*a person* is qualified to determine fatherhood.

the knowledge base citizenship cases includes:

a person acquires British citizenship on a date
if the person is born in the UK on the date
	and the date is after commencement
	and an other person is the mother of the person
    	or the other person is the father of the person
	and the other person is a British citizen on the date
    	or the other person is settled in the UK on the date.

a person is the father of an other person
if a third person says
    that the person is the father of the other person
    and the third person is qualified to determine fatherhood.

a person X is the father of a person Y
    if X says that X is the father of Y.

scenario alice is:
    John is born in the UK on 2021-10-09.
	2021-10-09 is after commencement.
	Alice is the mother of John.
	Alice is a British citizen on 2021-10-09.

scenario trust_harry is:
	John is born in the UK on 2021-10-09.
	2021-10-09 is after commencement.
	Harry says that Harry is the father of John.
	Harry is settled in the UK on 2021-10-09.

query paths is:
    which cases make it the case that
        a person acquires British citizenship on a date.
", KB),
    cases_of(KB, paths, Cases),
    length(Cases, 6),
    Cases = [cs(T1, C1, S1)|_],
    sub_atom(T1, 0, _, _, 'case 1 of 6: a person is born in the UK on a date and the date is after commencement and an other person is the mother of the person'),
    C1 == [alice],
    sub_string(S1, _, _, _, "person_2 is the mother of person_1."),
    findall(C, member(cs(_, C, _), Cases), Covers),
    msort(Covers, Sorted),
    Sorted == [[], [], [], [], [alice], [trust_harry]].

test(numbers_and_negation, [nondet]) :-
    load('examples/regulatory/case_search.le', KB),
    cases_of(KB, 'support cases', [cs(T, Covered, _)]),
    Covered == [ana],
    sub_atom(T, _, _, _, 'the amount is less than or equal to 15000'),
    sub_atom(T, _, _, _, 'it is not the case that the person receives other benefits'),
    sub_atom(T, _, _, _, 'it is not the case that the person is excluded from rent support').

% A property the rules break: the case is found, with an income in the gap
% between the exclusion and the income limit.
test(broken_property, [nondet]) :-
    load('examples/regulatory/case_search.le', KB),
    cases_of(KB, 'both eligible and excluded', Cases),
    length(Cases, 2),
    member(cs(T, [], S), Cases),
    sub_atom(T, _, _, _, 'the amount is greater than 15000 and the amount is less than 20000'),
    sub_string(S, _, _, _, "person_1 has an income of 17500.").

test(property_that_holds) :-
    load('examples/regulatory/case_search.le', KB),
    cases_of(KB, 'support for a student', [cs(T, none, none)]),
    T == 'there is no such case: the search covered every case'.

% The ready-made scenario of a case meets it: added to the program, the
% goal holds in it.
test(scenario_meets_its_case, [nondet]) :-
    load('examples/regulatory/case_search.le', KB),
    cases_of(KB, 'both eligible and excluded', Cases),
    member(cs(_, [], Scenario), Cases),
    read_file_to_string('examples/regulatory/case_search.le', Src, []),
    format(string(Src1), "~w~n~w~n~nquery check is:~n    which person is eligible for rent support~n    and the person is excluded from rent support.~n", [Src, Scenario]),
    load_text(Src1, KB1),
    answers(KB1, case_2, check, As),
    As \== [].

test(answers_render_the_case) :-
    load('examples/regulatory/case_search.le', KB),
    answers(KB, ana, 'support for a student', As),
    As == ["there is no such case: the search covered every case"].

%   The tools of the MCP server and the REST interface (le_tools.pl): a case
%   search written as the query's text, its answers with the case, and the
%   scenario of a case no scenario covers.
test(case_search_through_the_tools) :-
    read_file_to_string('examples/regulatory/case_search.le', Text, []),
    le_tool_query(_{program_text: Text,
                    query: "is there a case in which a person is eligible for rent support and the person is excluded from rent support"},
                  R),
    R.results = [_, A2],
    sub_string(A2.answer, 0, _, _, "case 2 of 2"),
    A2.case.coveredBy == [],
    sub_string(A2.case.scenario, _, _, _, "has an income of 17500."),
    le_tool_query(_{program_text: Text,
                    query: "is there a case in which a person gets rent support and the person is a student"},
                  R2),
    R2.results = [N],
    N.answer == "there is no such case: the search covered every case".

%   A fact with a variable, as a language model writes "a person" where the
%   case names one: the reply says so.
test(tool_notes_a_fact_with_a_variable, [nondet]) :-
    read_file_to_string('examples/regulatory/case_search.le', Text, []),
    le_tool_query(_{program_text: Text, query: "which person gets rent support",
                    facts: "a person is a resident.\nana has an income of 12000."}, R),
    R.notes = [Note],
    sub_string(Note, _, _, _, "'a person is a resident' has a variable"),
    le_tool_query(_{program_text: Text, query: "which person gets rent support",
                    facts: "ana is a resident.\nana has an income of 12000."}, R2),
    \+ get_dict(notes, R2, _).

%   A fact that matches no template: the reply says that no rule reads it.
test(tool_notes_a_fact_with_no_template, [nondet]) :-
    read_file_to_string('examples/regulatory/case_search.le', Text, []),
    le_tool_query(_{program_text: Text, query: "which person gets rent support",
                    facts: "ana is a resident.\nana is a pensioner.\nana has an income of 12000."}, R),
    R.notes = [Note],
    sub_string(Note, _, _, _, "'ana is a pensioner' matches no template").

%   Two people of a case whose identity is open are not one person. A denied
%   proof that needs them to be the same is made to fail by keeping them
%   different, not by losing the case: "there is no such case: the search
%   covered every case" was the answer here.
unknown_people("the target language is: prolog.

the templates are:
    *a person* is linked with *a second person*.
    *a person* is close to *a second person*.
    *a person* is a friend of *a second person*.
    *a person* is married to *a second person*; undefined.
    *a person* is a brother of *a second person*; undefined.

the knowledge base unknown people includes:

a person is close to a second person
    if the person is married to the second person.

a person is close to a second person
    if the person is a brother of the second person.

a person is linked with a second person
    if the person is married to a third person
    and the third person is a brother of the second person.

a person is a friend of a second person
    if the person is linked with the second person.

query linked but not close is:
    is there a case in which
        a person is linked with a second person
        and it is not the case that
            the person is close to the second person.

query linked but not a friend is:
    is there a case in which
        a person is linked with a second person
        and it is not the case that
            the person is a friend of the second person.
").

test(two_unknown_people_may_differ, [nondet]) :-
    unknown_people(Text), load_text(Text, KB),
    cases_of(KB, 'linked but not close', [cs(T, [], Scenario)]),
    sub_atom(T, _, _, _, 'the second person is a brother of an other second person'),
    %  the scenario names three people, and meets the case
    sub_string(Scenario, _, _, _, "person_1 is married to second_person_1."),
    sub_string(Scenario, _, _, _, "second_person_1 is a brother of second_person_2."),
    format(string(Text1), "~w~n~w~n~nquery linked is:~n    which person is linked with which second person.~n~nquery close is:~n    which person is close to second_person_2.~n", [Text, Scenario]),
    load_text(Text1, KB1),
    answers(KB1, case_1, linked, ["person 1 is linked with second person 2"]),
    answers(KB1, case_1, close, ["second person 1 is close to second person 2"]).

test(a_property_of_unknown_people_that_holds) :-
    unknown_people(Text), load_text(Text, KB),
    cases_of(KB, 'linked but not a friend', [cs(T, none, none)]),
    T == 'there is no such case: the search covered every case'.

:- end_tests(cases).
