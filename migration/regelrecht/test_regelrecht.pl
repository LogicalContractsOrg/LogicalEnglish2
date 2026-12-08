/** <module> Tests of the RegelRecht translator (Phase 3d, first cut of 8 December 2026)

    Run from the root of the LE2 checkout:

        ./myswipl.sh -q -g run_tests -t halt migration/regelrecht/test_regelrecht.pl

    The reader and Gherkin tests need fetch_sources.sh (they are skipped
    without the pinned corpus); the engine tests need fetch_oracle.sh (skipped
    without the `evaluate` binary).
*/
:- module(test_regelrecht, []).

:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module('../le2_paths', []).
:- use_module(le2(le_kbs)).
:- use_module(corpus).
:- use_module(rr_reader).
:- use_module(rr_gherkin).
:- use_module(rr_oracle).
:- use_module(rr_export).

twin('/examples/migration/regelrecht/burgerlijk_wetboek_boek_5/erfgrens_2024-01-01.le').

twin_file(F) :- le2_paths:le2_dir(D), twin(T), atom_concat(D, T, F).

have_corpus :- corpus_dir(D), exists_directory(D).
have_engine :- catch(engine_path(_), _, fail).

:- begin_tests(regelrecht).

test(twin_passes_its_scenarios) :-
    twin_file(F),
    le_kbs:runTestsFor(F, R),
    R = test_file(_, Results),
    forall(member(X, Results), X = pass(_, _)).

test(reader_reads_every_law_file, [condition(have_corpus)]) :-
    law_files(Fs), length(Fs, N), N >= 100,
    op_census(Fs, census(N, [], _, _)).

test(gherkin_reads_every_feature, [condition(have_corpus)]) :-
    feature_files(Fs), Fs \== [],
    forall(member(F, Fs), feature_file(F, _)).

test(export_writes_ifs) :-
    twin_file(F),
    read_file_to_string(F, Text, []),
    le_kbs:load_text(Text, _, KB),
    export_regelrecht(KB, le_erfgrens, Yaml, Feature),
    sub_string(Yaml, _, _, _, "output: compensability"),
    sub_string(Yaml, _, _, _, "operation: GREATER_THAN"),     % dates compared directly
    sub_string(Feature, _, _, _, "Scenario: no_summons").

test(export_runs_on_the_engine, [condition(have_engine)]) :-
    twin_file(F),
    tmp_file(rr, Base),
    export_file(F, le_erfgrens, Base),
    atom_concat(Base, '.yaml', Y), atom_concat(Base, '.feature', Fe),
    check_feature(Y, Fe, Rs),
    summary(Rs, counts(21, 0, 0, 0)).

test(export_check_refuses_other_shapes) :-
    le2_paths:le2_dir(D), atom_concat(D, '/examples/regulatory/otherwise_table.le', F),
    read_file_to_string(F, Text, []),
    le_kbs:load_text(Text, _, KB),
    check_regelrecht(KB, [], Problems),
    Problems = [_|_].

test(export_check_passes_the_twin) :-
    twin_file(F),
    read_file_to_string(F, Text, []),
    le_kbs:load_text(Text, _, KB),
    check_regelrecht(KB, [], []).

test(rulespec_twin_runs_on_the_engine, [condition(have_engine)]) :-
    le2_paths:le2_dir(D), atom_concat(D, '/examples/migration/rulespec/snap/us_statutes_7_2014_a.le', F),
    tmp_file(rr, Base),
    export_file(F, le_program, Base),
    atom_concat(Base, '.yaml', Y), atom_concat(Base, '.feature', Fe),
    check_feature(Y, Fe, Rs),
    summary(Rs, counts(12, 0, 0, 0)).

test(relation_as_foreach_on_the_engine, [condition(have_engine)]) :-
    le2_paths:le2_dir(D), atom_concat(D, '/examples/migration/rulespec/snap/us_statutes_7_2012_j.le', F),
    tmp_file(rr, Base),
    export_file(F, le_program, Base),
    atom_concat(Base, '.yaml', Y), atom_concat(Base, '.feature', Fe),
    read_file_to_string(Y, Yaml, []), sub_string(Yaml, _, _, _, "operation: FOREACH"),
    check_feature(Y, Fe, Rs),
    summary(Rs, counts(2, 0, 0, 0)).

:- end_tests(regelrecht).
