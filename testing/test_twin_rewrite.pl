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

:- end_tests(function_phrases).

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
