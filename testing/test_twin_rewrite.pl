/*  A published twin, read back and written again, still answers as it did.

    The general writer's round trip (le_writer_roundtrip.pl) compares the
    clauses of the two knowledge bases; this file runs the expectations of
    the rewritten program instead, which is what a reader of an exported
    twin relies on. A twin with functions is the one to watch: the writer
    puts a function's phrase where its value is used, and on 7 December 2026
    the OIPA twin below, written again, answered 24 of its 30 expectations
    (a function nested in the value of a conclusion was asked outer first:
    MigrationsRenewalPlan.md §4, defect 1).
*/
:- use_module('../le_kbs').
:- use_module('../le_writer').
:- use_module('../le_migration').

:- dynamic repo_dir/1.

:- prolog_load_context(directory, D), file_directory_name(D, R),
   retractall(repo_dir(_)), assertz(repo_dir(R)).

:- begin_tests(twin_rewrite).

%   Rewrite Twin (relative to the repository) into a fresh folder beside the
%   files it uses, and run the rewritten program's tests.
rewrite_and_run(Twin, Passed, Total) :-
    repo_dir(Repo),
    directory_file_path(Repo, Twin, Abs),
    file_directory_name(Abs, Dir),
    tmp_file(twin_rewrite, Tmp), make_directory(Tmp),
    forall(( directory_files(Dir, Fs), member(F, Fs), \+ memberchk(F, ['.', '..']),
             directory_file_path(Dir, F, P), exists_file(P) ),
           ( directory_file_path(Tmp, F, Q), copy_file(P, Q) )),
    read_file_to_string(Abs, Text, [encoding(utf8)]),
    setup_call_cleanup(
        ( retractall(le_kbs:le_include_base(_)), assertz(le_kbs:le_include_base(Dir)) ),
        le_kbs:load_text(Text, KB),
        retractall(le_kbs:le_include_base(_))),
    le_writer:kb_to_ir(KB, IR),
    le_writer:le_write(IR, Text2, _Issues),
    file_base_name(Abs, Base),
    directory_file_path(Tmp, Base, Out),
    setup_call_cleanup(open(Out, write, S, [encoding(utf8)]), write(S, Text2), close(S)),
    le_kbs:runTestsFor(Out, test_file(_, Results)),
    aggregate_all(count, member(pass(_, _), Results), Passed),
    length(Results, Total),
    delete_directory_and_contents(Tmp).

test(oipa_annuity_withdrawal_answers_as_before) :-
    rewrite_and_run('examples/migration/oipa/annuity_withdrawal/annuity_withdrawal.le', Passed, Total),
    assertion(Total == 30),
    assertion(Passed == 30).

test(oipa_termlife_grace_check_answers_as_before) :-
    rewrite_and_run('examples/migration/oipa/termlife_grace_check/termlife_grace_check.le', Passed, Total),
    assertion(Total > 0),
    assertion(Passed == Total).

:- end_tests(twin_rewrite).

:- begin_tests(function_phrases).

%   The program of the defects: a function nested in the value of a
%   conclusion (defect 1, B1) and a phrase in two alternatives, in an `or`
%   and inside and after a negation (defect 2, B2). Each query has one
%   expectation; all must pass.
nested_program("the target language is: prolog.

the functions are:
    the customer price is *an amount*; scenario element.
    the employee price is *an amount*; scenario element.
    the employee discount is *an amount*.
    the result e is *an amount*.
    the result h is *an amount*.
    the result k is *an amount*.
    the result m is *an amount*.
    the result two is *an amount*.
    the double of *a number* is *a result*.

the templates are:
    the case is property; scenario element.

the knowledge base nested includes:

the employee discount is an amount N if
    N = the customer price - the employee price.

the double of a number N is a result M if
    M = N * 2.

the result e is the double of the employee discount.

the result h is an amount N if
    the employee discount > 600
    and N = 1
    otherwise the case is property
    and N = the employee discount.

the result k is an amount N if
    the employee discount > 600
    and N = 1
    or the case is property
    and N = the employee discount.

the result m is an amount N if
    the case is property
    and it is not the case that
        the employee discount > 600
    and N = the employee discount.

the result two is an amount N if
    the employee discount > 100
    and N = the employee discount.

scenario one is:
    the customer price is 1500.
    the employee price is 1000.
    the case is property.
    qe expects answers [\"the result e is 1000\"].
    qh expects answers [\"the result h is 500\"].
    qk expects answers [\"the result k is 500\"].
    qm expects answers [\"the result m is 500\"].

query qe is:
    the result e is which amount.
query qh is:
    the result h is which amount.
query qk is:
    the result k is which amount.
query qm is:
    the result m is which amount.
").

test(nested_and_repeated_phrases_answer) :-
    nested_program(Text),
    tmp_file(nested, Base), atom_concat(Base, '.le', F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), write(S, Text), close(S)),
    le_kbs:runTestsFor(F, test_file(_, Results)),
    delete_file(F),
    aggregate_all(count, member(pass(_, _), Results), Passed),
    assertion(Passed == 4),
    length(Results, 4).

%   A phrase written in two conditions of one plain conjunction is still
%   asked once; after a negation it is asked again.
test(phrase_twice_in_a_conjunction_is_one_goal) :-
    nested_program(Text),
    le_kbs:load_text(Text, KB),
    once(clause(KB:the_result_two_is(_), Body2)),
    findall(x, ( sub_term(G, Body2), nonvar(G), G = the_employee_discount_is(_) ), Calls2),
    assertion(length(Calls2, 1)),
    once(clause(KB:the_result_m_is(_), BodyM)),
    findall(x, ( sub_term(G, BodyM), nonvar(G), G = the_employee_discount_is(_) ), CallsM),
    assertion(length(CallsM, 2)).

%   A function's phrase in a one-line negation is asked inside the negation:
%   where it has no value, the negation holds (it was asked before the body,
%   and the rule failed).
test(phrase_in_a_one_line_negation) :-
    Text = "the target language is: prolog.

the functions are:
    the plafond is *a number*.
    the reeds is *a number*.
    the result is *a number*.

the knowledge base neg includes:

the result is a number N if
    it is not the case that the plafond - the reeds > 0
    and N is equal to 0.

scenario one is:
    q expects answers [\"the result is 0\"].

scenario two is:
    the plafond is 5.
    the reeds is 1.
    q expects answers [].

query q is:
    the result is which number.
",
    tmp_file(neg, Base), atom_concat(Base, '.le', F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), write(S, Text), close(S)),
    le_kbs:runTestsFor(F, test_file(_, Results)),
    delete_file(F),
    aggregate_all(count, member(pass(_, _), Results), Passed),
    assertion(Passed == 2).

:- end_tests(function_phrases).

:- begin_tests(list_patterns).

%   A Prolog clause that takes a list apart, read for a Prolog target, is
%   lib/lists' sentence (review 1, S1), and the result runs both ways.
test(list_pattern_is_followed_by) :-
    tmp_file(lp, Dir), make_directory(Dir),
    atom_concat(Dir, '/src.pl', Src),
    setup_call_cleanup(open(Src, write, S),
        format(S, "concat([], L, L).~nconcat([H|T], L, [H|R]) :- concat(T, L, R).~n", []),
        close(S)),
    le_writer:prolog_file_to_ir(Src, [kb(lp)], IR),
    IR = program(Header, _),
    assertion(memberchk(includes([lists]), Header)),
    le_writer:le_write(IR, Text, _),
    assertion(sub_string(Text, _, _, _, "followed by")),
    \+ sub_string(Text, _, _, _, "RESIDUE"),
    le_migration:copy_library(lists, Dir),
    atom_concat(Dir, '/lp.le', F),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]),
        format(O, "~w~nscenario one is:~n    q expects answers [\"[a] concat [b] with [a, b]\"].~n~nquery q is:~n    [a] concat [b] with which thing.~n", [Text]),
        close(O)),
    le_kbs:runTestsFor(F, test_file(_, Results)),
    delete_directory_and_contents(Dir),
    assertion(Results = [pass(_, _)]).

:- end_tests(list_patterns).

:- begin_tests(head_phrases).

%   A phrase goes into a conclusion only when its inputs are known there:
%   LE asks a conclusion's functions before the body, so an input that a
%   condition binds is still open (`the d is the double of a thing T if T =
%   3` raised an instantiation error). Found on 10 December 2026, when a
%   variable of another check in the same clause hid the test.
test(input_bound_by_the_body_stays_in_the_body) :-
    le_write(program([kb(hp)], [
        function(d, "the d is *a value*", []),
        function(times, "the product of *a number* by *a factor* is *a value*", []),
        rule(times(X, F, Y), Y is X * F, []),
        rule(d(V), and(le_assign(N, 3), times(N, 2, V)), []),
        scenario(one, [expects(q, [d(6)])], []),
        query(q, d(_))
    ]), Text, _),
    assertion(\+ sub_string(Text, _, _, _, "the d is the product of")).

%   A phrase that ends with an input place is not nested where the next
%   word is one of its own: `the power of the power of 3 to 4 to 5` reads
%   `the power of 3 to (4 to 5)` (a DMN TCK twin, 10 December 2026).
test(no_nesting_before_its_own_word) :-
    le_write(program([kb(pw)], [
        function(d, "the d is *a value*", []),
        function(pw, "the power of *a number* to *an exponent* is *a value*", []),
        rule(pw(X, E, Y), Y is X ** E, []),
        rule(d(V), and(pw(3, 2, R), pw(R, 2, V)), []),
        scenario(one, [expects(q, [d(81)])], []),
        query(q, d(_))
    ]), Text, _),
    assertion(\+ sub_string(Text, _, _, _, "the power of the power of")).

:- end_tests(head_phrases).

:- begin_tests(writer_keeps_label).

%   A rule whose only conditions ask functions for the value of its
%   conclusion is written as a fact with a phrase; its label, and the
%   provenance the label carries, stay in front of it (B3 of the renewal
%   plan's shared review).
test(emptied_body_keeps_its_label) :-
    IR = program([kb(w), target(prolog)], [
        function(disc, "the employee discount is *an amount*"),
        function(dbl, "the double of *a number* is *a result*"),
        function(res, "the result e is *an amount*"),
        rule(res(R), and(disc(D), dbl(D, R)),
             [label(r_e), provenance([as_stated_in("the act"), at("s 1")])])
    ]),
    le_writer:le_write(IR, Text, _),
    assertion(sub_string(Text, _, _, _, "rule r_e with provenance")),
    assertion(sub_string(Text, _, _, _, "the result e is the double of the employee discount.")).

:- end_tests(writer_keeps_label).

:- begin_tests(cases_file).

%   write_migration/5 with cases_file(true): the scenarios and queries in
%   <base>_cases.le, the program including them; the tests still run
%   (MigrationsRenewalPlan §8, step 2.3).
test(cases_in_a_second_file) :-
    tmp_file(cases, Dir), make_directory(Dir),
    M = migration([program(t), source('the test')],
                  program([kb(t), target(prolog)],
                          [ template(res, "*a person* is resident"),
                            template(elig, "*a person* is eligible"),
                            rule(elig(X), res(X), []),
                            query(q, elig(_)) ]),
                  [],
                  [ test(case1, none, none, [res(bob)], [expects(q, [elig(bob)])]) ]),
    le_migration:write_migration(M, Dir, t, [cases_file(true)], report(F, _, _, Fidelity)),
    assertion(Fidelity = fidelity(1, 0, 0, _)),
    read_file_to_string(F, Main, []),
    assertion(\+ sub_string(Main, _, _, _, "scenario ")),
    assertion(sub_string(Main, _, _, _, "includes these scenarios")),
    atom_concat(Dir, '/t_cases.le', CF),
    read_file_to_string(CF, Cases, []),
    assertion(sub_string(Cases, _, _, _, "scenario case1")),
    assertion(sub_string(Cases, _, _, _, "includes these resources")),
    delete_directory_and_contents(Dir).

%   cases_files(MaxBytes): a program longer than MaxBytes has its scenarios
%   in several files of the cases, the queries in the first; a shorter one
%   is one file. Files of an earlier, larger build are removed.
test(cases_in_several_files) :-
    tmp_file(cases, Dir), make_directory(Dir),
    numlist(1, 12, Ns),
    findall(test(Id, none, none, [res(P)], [expects(q, [elig(P)])]),
            ( member(N, Ns), format(atom(Id), 'case~w', [N]), format(atom(P), 'person~w', [N]) ), Tests),
    M = migration([program(t), source('the test')],
                  program([kb(t), target(prolog)],
                          [ template(res, "*a person* is resident"),
                            template(elig, "*a person* is eligible"),
                            rule(elig(X), res(X), []),
                            query(q, elig(_)) ]),
                  [], Tests),
    atom_concat(Dir, '/t_cases_9.le', Stale),
    setup_call_cleanup(open(Stale, write, S), write(S, "stale"), close(S)),
    le_migration:write_migration(M, Dir, t, [cases_files(600)], report(F, _, _, Fidelity)),
    assertion(Fidelity = fidelity(12, 0, 0, _)),
    assertion(\+ exists_file(Stale)),
    read_file_to_string(F, Main, []),
    assertion(\+ sub_string(Main, _, _, _, "scenario ")),
    assertion(sub_string(Main, _, _, _, "t_cases_2")),
    atom_concat(Dir, '/t_cases_1.le', C1), read_file_to_string(C1, T1, []),
    assertion(sub_string(T1, _, _, _, "query q")),
    atom_concat(Dir, '/t_cases_2.le', C2), read_file_to_string(C2, T2, []),
    assertion(\+ sub_string(T2, _, _, _, "query q")),
    assertion(sub_string(T2, _, _, _, "scenario ")),
    %  a short program: one file
    tmp_file(cases, Dir2), make_directory(Dir2),
    le_migration:write_migration(M, Dir2, t, [cases_files(1000000)], report(F2, _, _, _)),
    read_file_to_string(F2, Main2, []),
    assertion(sub_string(Main2, _, _, _, "scenario case1")),
    delete_directory_and_contents(Dir),
    delete_directory_and_contents(Dir2).

:- end_tests(cases_file).

:- begin_tests(functions_auto).

%   functions(auto): a template "... is *a value*" is declared a function,
%   and its value written the short way (step 2.13).
test(function_shaped_templates_become_functions) :-
    IR = program([kb(t), target(prolog), functions(auto)],
                 [ template(price, "the price of *a cup* is *an amount*"),
                   template(dear, "*a cup* is dear"),
                   rule(dear(C), and(price(C, P), P > 10), []) ]),
    le_writer:le_write(IR, Text, _),
    assertion(sub_string(Text, _, _, _, "the functions are:\n    the price of *a cup* is *an amount*.")),
    assertion(sub_string(Text, _, _, _, "the price of the cup > 10")).

:- end_tests(functions_auto).

:- begin_tests(ladder_tables).

%   ladder_tables(true): an otherwise ladder on one field with constants is a
%   decision table and one rule (MigrationsRenewalPlan §8, wave B).
test(ladder_becomes_a_table) :-
    IR = program([kb(t), target(prolog), ladder_tables(true)],
        [ template(mode, "the billing mode of *an activity* is *a value*", []),
          template(factor, "the modal factor of *an activity* is *a number*", []),
          rule(factor(A, N), otherwise([ and(and(mode(A, X1), le_equal_to(X1, "12")), N = 0.0875),
                                         and(and(mode(A, X2), le_equal_to(X2, "04")), N = 0.26),
                                         and(and(mode(A, X3), le_equal_to(X3, "02")), N = 0.51),
                                         N = 1 ]),
               [label(modal_factor)]) ]),
    le_writer:le_write(IR, Text, _),
    assertion(sub_string(Text, _, _, _, "the table modal_factor is, with first match:")),
    assertion(sub_string(Text, _, _, _, "the modal factor for the value is the number under table modal_factor")),
    assertion(sub_string(Text, _, _, _, "otherwise the number is equal to 1")).

:- end_tests(ladder_tables).
