/** <module> RegelRecht's own BDD runner as the oracle

    rr_oracle runs the `evaluate` command, which takes parameters only. The
    scenarios that give data tables (`Given the following "T" data with key
    "K"`) or findings (`Given the following findings:`) need RegelRecht's own
    BDD runner: the `bdd` test target of packages/engine, built by
    `sh fetch_oracle.sh bdd`. It runs every scenario of a corpus (bucket A,
    `@wip` left out) with the whole corpus loaded, and writes a JUnit report
    (`BDD_JUNIT`), from which this module keeps one result per scenario.

        bdd_run(+Corpus, -Results)     Corpus = regulation | demo
        Results = [bdd(Feature, Scenario, Line, Status)], Feature relative
        to the corpus folder, Status = passed | failed(Message) | skipped.

        bdd_check_law(+YamlFile, +FeatureFile, -Results)
    runs the runner on one law (an exported one) and its scenarios alone,
    in a corpus of its own made in a temporary folder. The runner takes an
    array parameter as a JSON cell, as rr_export writes it (checked on
    the RuleSpec twin us_policies_test_derived, 8 December 2026).

    A run of both corpora takes about two minutes. The results are also
    written to .cache/bdd_<Corpus>.pl (bdd_results/2 reads them back).

        swipl -g "consult(rr_bdd), bdd_gate, halt."
    prints the totals and, for the scenarios that rr_oracle can run too, the
    scenarios on which the two oracles disagree.
*/
:- module(rr_bdd, [bdd_run/2, bdd_results/2, bdd_runner/1, bdd_gate/0, bdd_check_law/3]).

:- use_module(library(process)).
:- use_module(library(sgml)).
:- use_module(library(xpath)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).
:- use_module(corpus).
:- use_module(rr_gherkin).
:- use_module(rr_oracle).

%!  bdd_runner(-Exe) is det.
%   The newest `bdd-<hash>` executable under packages/target/release/deps.
bdd_runner(Exe) :-
    corpus_dir(Root),
    atomic_list_concat([Root, '/packages/target/release/deps'], Deps),
    (   exists_directory(Deps) -> directory_files(Deps, Es) ; Es = [] ),
    findall(T-P, ( member(E, Es), sub_atom(E, 0, _, _, 'bdd-'), \+ sub_atom(E, _, _, _, '.'),
                   atomic_list_concat([Deps, '/', E], P), time_file(P, T) ), Ps),
    (   Ps == []
    ->  throw(error(existence_error(regelrecht_bdd_runner, Deps), context(_, 'run sh fetch_oracle.sh bdd first')))
    ;   max_member(_-Exe, Ps)
    ).

corpus_path(regulation, 'corpus/regulation').
corpus_path(demo, 'corpus/demo/regulation').

%!  bdd_run(+Corpus, -Results) is det.
bdd_run(Corpus, Results) :-
    bdd_runner(Exe),
    corpus_dir(Root), corpus_path(Corpus, Rel),
    atomic_list_concat([Root, '/', Rel], RegPath),
    cache_file(Corpus, xml, Xml), cache_file(Corpus, log, Log), cache_file(Corpus, pl, Pl),
    atomic_list_concat([Root, '/packages/engine'], Cwd),
    setup_call_cleanup(open(Log, write, LS),
        ( process_create(Exe, [],
                         [ cwd(Cwd), stdout(stream(LS)), stderr(stream(LS)), process(Pid),
                           environment(['BDD_BUCKET'=corpus, 'BDD_JUNIT'=Xml, 'REGULATION_PATH'=RegPath,
                                        'NO_COLOR'='1']) ]),
          process_wait(Pid, _) ),
        close(LS)),
    junit_results(Xml, Rel, Results),
    setup_call_cleanup(open(Pl, write, S, [encoding(utf8)]),
                       forall(member(R, Results), portray_clause(S, R)),
                       close(S)).

%!  bdd_check_law(+YamlFile, +FeatureFile, -Results) is det.
bdd_check_law(Yaml, Feature, Results) :-
    bdd_runner(Exe),
    corpus_dir(Root), atomic_list_concat([Root, '/packages/engine'], Cwd),
    read_file_to_string(Yaml, Y, []),
    (   sub_string(Y, B, _, _, "$id: "), B1 is B + 5, sub_string(Y, B1, _, 0, R0),
        split_string(R0, "\n", "", [Id0|_]) -> normalize_space(atom(Id), Id0) ; Id = law ),
    tmp_file(rrbdd, Tmp),
    format(atom(Dir), "~w/nl/~w", [Tmp, Id]),
    format(atom(Sc), "~w/scenarios", [Dir]),
    make_directory_path(Sc),
    format(atom(YT), "~w/1900-01-01.yaml", [Dir]), copy_file(Yaml, YT),
    file_base_name(Feature, FB), format(atom(FT), "~w/~w", [Sc, FB]), copy_file(Feature, FT),
    format(atom(Xml), "~w/junit.xml", [Tmp]),
    process_create(Exe, [], [ cwd(Cwd), stdout(null), stderr(null), process(Pid),
                              environment(['BDD_BUCKET'=corpus, 'BDD_JUNIT'=Xml, 'REGULATION_PATH'=Tmp,
                                           'NO_COLOR'='1']) ]),
    process_wait(Pid, _),
    (   exists_file(Xml) -> junit_results(Xml, Tmp, Results) ; Results = [] ),
    delete_directory_and_contents(Tmp).

%!  bdd_results(+Corpus, -Results) is semidet.
%   The results of the last run, from .cache/bdd_<Corpus>.pl.
bdd_results(Corpus, Results) :-
    cache_file(Corpus, pl, Pl), exists_file(Pl),
    setup_call_cleanup(open(Pl, read, S, [encoding(utf8)]), read_terms(S, Results), close(S)).

read_terms(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|Ts1], read_terms(S, Ts1) ).

cache_file(Corpus, Ext, F) :-
    module_property(rr_bdd, file(Me)), file_directory_name(Me, Here),
    format(atom(F), "~w/.cache/bdd_~w.~w", [Here, Corpus, Ext]).

%   The JUnit report: a testsuite per feature ("Feature: N: path"), a
%   testcase per scenario ("Scenario: N: path:line:column", the path as
%   the runner was given it, whose part after Rel is kept), with a
%   <failure> or <skipped> child when it did not pass.
junit_results(Xml, Rel, Results) :-
    load_xml(Xml, DOM, [space(remove)]),
    findall(bdd(F, N, L, St),
            ( xpath(DOM, //testcase(@name), Name0),
              xpath(DOM, //testcase(@name=Name0), TC),
              case_name(Name0, Rel, F, N, L),
              case_status(TC, St) ),
            Results0),
    sort(Results0, Results).

case_name(Name0, Rel, F, N, L) :-
    atom_string(Name0, S),
    (   sub_string(S, 0, _, _, "Scenario Outline: ") -> P = "Scenario Outline: "
    ;   sub_string(S, 0, _, _, "Scenario: ") -> P = "Scenario: "
    ;   P = ""
    ),
    string_length(P, PL), sub_string(S, PL, _, 0, S1),
    findall(B, sub_string(S1, B, _, _, ": "), Bs), last(Bs, B),   % the path has no ": "
    sub_string(S1, 0, B, _, N),
    B2 is B + 2, sub_string(S1, B2, _, 0, PathLC),
    split_string(PathLC, ":", "", Parts), append(PathParts, [LineS, _Col], Parts),
    atomic_list_concat(PathParts, ':', Path),
    number_string(L, LineS),
    (   atom_concat('/', Rel1, Rel) -> true ; Rel1 = Rel ),        % the runner drops the leading /
    atom_concat(Rel1, '/', RelS),
    (   sub_atom(Path, Bf, Len, _, RelS) -> Start is Bf + Len, sub_atom(Path, Start, _, 0, F) ; F = Path ).

case_status(TC, St) :-
    (   xpath(TC, failure(@message), M) -> St = failed(M)
    ;   xpath(TC, failure, _) -> St = failed('')
    ;   xpath(TC, error(@message), M) -> St = failed(M)
    ;   xpath(TC, skipped, _) -> St = skipped
    ;   St = passed
    ).

%!  bdd_gate is det.
%   Runs both corpora, prints the scenarios that did not pass, the totals,
%   and the scenarios on which rr_oracle (the `evaluate` command) and the
%   BDD runner disagree.
bdd_gate :-
    foldl(gate_corpus, [regulation, demo], [], All),
    aggregate_all(count, member(_-bdd(_, _, _, passed), All), P),
    aggregate_all(count, member(_-bdd(_, _, _, failed(_)), All), Fl),
    aggregate_all(count, member(_-bdd(_, _, _, skipped), All), Sk),
    length(All, N),
    format("~nBDD runner: ~d scenarios, ~d passed, ~d failed, ~d skipped~n", [N, P, Fl, Sk]),
    cross_check(All).

gate_corpus(Corpus, Acc, All) :-
    bdd_run(Corpus, Rs),
    forall(member(bdd(F, N, L, failed(M)), Rs), format("FAILED ~w:~d ~w~n  ~w~n", [F, L, N, M])),
    findall(Corpus-R, member(R, Rs), Tagged),
    append(Acc, Tagged, All).

%   For each scenario that rr_oracle runs (no data table, no findings): its
%   verdict (every expectation the same) against the runner's.
cross_check(All) :-
    corpus_dir(Root),
    findall(Corpus-F-Name-Verdict,
            ( member(Corpus, [regulation, demo]), corpus_path(Corpus, Rel),
              atomic_list_concat([Root, '/', Rel], RegPath),
              aggregate_all(set(F), member(Corpus-bdd(F, _, _, _), All), Fs),
              member(F, Fs),
              atomic_list_concat([RegPath, '/', F], FF),
              cli_verdicts(FF, Vs), member(Name-Verdict, Vs) ),
            Cli),
    findall(x, ( member(C-F-N-V, Cli), member(C-bdd(F, N, _, St), All), agree(V, St) ), Agree),
    findall(C-F-N-V-St, ( member(C-F-N-V, Cli), member(C-bdd(F, N, _, St), All), \+ agree(V, St) ), Dis),
    length(Agree, NA), length(Dis, ND),
    format("rr_oracle and the BDD runner: ~d scenarios agree, ~d disagree~n", [NA, ND]),
    forall(member(C-F-N-V-St, Dis), format("  DISAGREE ~w/~w: ~w: evaluate ~w, runner ~w~n", [C, F, N, V, St])).

agree(same, passed).
agree(different, failed(_)).

%   cli_verdicts(+FeatureFile, -Verdicts): Name-same|different for each
%   scenario that rr_oracle runs, by the law of its first evaluation.
cli_verdicts(FF, Vs) :-
    catch(( feature_file(FF, feature(_, B, Sc)),
            ( member(eval(_, L), B) ; member(scenario(_, _, St), Sc), member(eval(_, L), St) ), !,
            ( member(date(Dt), B) -> true ; Dt = "2099-01-01" ),
            corpus_law_file(L, Dt, LF),
            check_feature(LF, FF, Rs) ), _, Rs = []),
    findall(N, member(result(N-_, _, _, _), Rs), Ns0), sort(Ns0, Ns),
    findall(N-V, ( member(N, Ns),
                   \+ member(result(N-_, _, _, needs_data), Rs),
                   (   forall(member(result(N-_, _, E, G), Rs), rr_oracle:same(E, G)) -> V = same ; V = different ) ),
            Vs).
