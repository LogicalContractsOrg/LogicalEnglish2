/** <module> Which cases of a twin's outputs no scenario of the law covers

    The small experiment of lpsPlus docs/strategy/RegelRecht_FollowUp.md:
    for each output a twin's scenarios expect (each `q_<output>` query), a
    case search (docs/user/reference/language.md §17.11, le_cases.pl) lists
    every case in which the output has a value or holds: what a scenario
    would have to state, and not state, for that rule path of the law to
    apply. Each case says which of the twin's scenarios (that is, which of
    RegelRecht's own scenarios of the law) cover it. A case no scenario
    covers is a branch of the law file that its feature files never try;
    the search gives a ready-made scenario for it, and the twin's answer to
    that scenario is the value the law file gives there, for the law's
    jurists to confirm or correct.

        swipl -g "consult(case_coverage), case_coverage('examples/migration/regelrecht/wet_open_overheid_2025-02-12.le'), halt."

    case_coverage/2 also writes a Markdown report.
*/
:- module(rr_case_coverage, [case_coverage/1, case_coverage/2, case_coverage/3, propose/4, propose/5, check_proposals/3, print_report/1]).

:- use_module(library(readutil)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(yaml)).
:- use_module(library(filesex)).
:- use_module(rr_oracle).
:- use_module(rr_twin, []).
:- use_module('../le2_paths', []).
:- use_module(le2(le_kbs)).
:- use_module(le2(le_tools)).
:- use_module(le2(le_cases)).

case_coverage(F) :- case_coverage(F, R), print_report(R).

%!  case_coverage(+TwinFile, -Report) is det.
%   Report = report(File, [output(Query, Body, Cases, Note)]), each case
%   case(Words, CoveredBy, Scenario).
case_coverage(F, R) :- case_coverage(F, [], R).

%!  case_coverage(+TwinFile, +Options, -Report) is det.
%   Options: only([q_x, ...]) for some outputs only.
case_coverage(F, Opts, report(F, Outs)) :-
    read_file_to_string(F, T, []),
    findall(Q-Body, query_body(T, Q, Body), QBs00),
    (   memberchk(goals(all), Opts)
    ->  findall(Q-Body, ( output_template(T, Q, Body), output_label(Q, OL),
                          \+ ( member(Q0-_, QBs00), output_label(Q0, OL) ) ), More), append(QBs00, More, QBs0)
    ;   QBs0 = QBs00
    ),
    ( memberchk(only(Only), Opts) -> include({Only}/[Q-_]>>memberchk(Q, Only), QBs0, QBs) ; QBs = QBs0 ),
    file_directory_name(F, Dir),
    findall(output(Q, Body, Cases, Note), ( member(Q-Body, QBs), output_cases(T, Dir, Q, Body, Cases, Note) ), Outs).

%   A template of the twin's own that is no scenario element and no
%   included one: `the uiterste beslisdatum is *a date*`.
output_template(T, Q, Body) :-
    once(sub_string(T, B, _, _, "the templates are:")), sub_string(T, B, _, 0, T1),
    once(sub_string(T1, E, _, _, "\n\n")), sub_string(T1, 0, E, _, Sec),
    split_string(Sec, "\n", " ", Ls), member(L, Ls), sub_string(L, 0, _, 1, L1), \+ sub_string(L1, _, _, _, ";"),
    \+ sub_string(L1, _, _, _, "calculation date"), sub_string(L1, 0, 4, _, "the "), \+ sub_string(L1, 0, _, _, "the templates are"),
    split_string(L1, "*", "", Parts), atomic_list_concat(Parts, '', B0), atom_string(B0, Body),
    format(atom(Q), "q_~w", [B0]).

%   query q_x is:\n    the x is which number.
query_body(T, Q, Body) :-
    split_string(T, "\n", "", Ls),
    append(_, [L1, L2|_], Ls),
    string_concat("query ", R1, L1), string_concat(QS, " is:", R1), sub_string(QS, 0, 2, _, "q_"),
    atom_string(Q, QS),
    normalize_space(string(B0), L2), sub_string(B0, 0, _, 1, Body).    % (without the full stop)

output_cases(T, Dir, Q, Body0, Cases, Note) :-
    general_goal(Body0, Body),
    format(string(Probe), "~s~n~nquery case_probe is:~n    which cases make it the case that~n        ~s.~n", [T, Body]),
    catch(( load_text(Probe, Dir, KB, [skip_tests]),
            createSession(KB, SM),
            KB:query_info(case_probe, le_cases(Goal, Mode, _), _),
            le_cases:cases(Goal, Mode, SM, KB, Cs),
            destroySession(SM),
            findall(case(Text, Covered, Scenario),
                    ( member(C-_, Cs),
                      le_cases:case_words(KB, C, Ws), atomic_list_concat(Ws, ' ', Text),
                      le_cases:case_json(KB, C, J),
                      ( get_dict(coveredBy, J, Covered) -> true ; Covered = [] ),
                      ( get_dict(scenario, J, Scenario) -> true ; Scenario = none ) ),
                    Cases),
            Note = ok ),
          E, ( Cases = [], message_to_codes(E, Note) )),
    ( length(Cases, NC) -> format(user_error, "~w: ~w case(s)~n", [Q, NC]) ; true ) -> true ; true.

message_to_codes(E, Note) :- ( catch(message_to_codes(E, _, Cs), _, fail) -> string_codes(Note, Cs) ; format(string(Note), "~q", [E]) ).

%   `the regio is which text` -> `the regio is a text`
general_goal(B0, B) :-
    split_string(B0, " ", "", Ws0),
    maplist([W0, W]>>( W0 == "which" -> W = "a" ; W = W0 ), Ws0, Ws1),
    fix_articles(Ws1, Ws),
    atomic_list_concat(Ws, ' ', A), atom_string(A, B).

fix_articles([], []).
fix_articles(["a", W|Ws], ["an", W|Ws1]) :- sub_atom(W, 0, 1, _, C), memberchk(C, [a, e, i, o, u]), !, fix_articles(Ws, Ws1).
fix_articles([W|Ws], [W|Ws1]) :- fix_articles(Ws, Ws1).

print_report(report(F, Outs)) :-
    format("~w~n", [F]),
    forall(member(output(Q, B, Cs, N), Outs),
           (   length(Cs, NC), include([case(_, Cov, _)]>>(Cov == []), Cs, Un), length(Un, NU),
               format("~n~w (~w): ~w case(s), ~w covered by no scenario~w~n", [Q, B, NC, NU, N]),
               forall(member(case(W, Cov, S), Cs),
                      (   Cov == [] -> format("  UNCOVERED: ~w~n~w~n", [W, S]) ; format("  covered by ~w: ~w~n", [Cov, W]) ))
           )).

		 /*******************************
		 *   THE EXPERIMENT: PROPOSALS  *
		 *******************************/

%!  propose(+LawId, +TwinFile, +Defaults, +OutDir) is det.
%   For each case of the twin's outputs that no scenario of the law covers:
%   the parameters of its ready-made scenario (every yes-or-no the case
%   does not state is false, every other parameter takes Defaults' value),
%   evaluated by RegelRecht's own engine (rr_oracle:evaluate/5, the
%   pinned commit), written as a Gherkin scenario whose expectations are
%   the engine's outputs (OutDir/proposed.feature). The twin is then built
%   with that feature beside the law's own, in OutDir (never over the
%   published twins), and runs it: an expectation that fails is a
%   disagreement between the twin and the engine, to be explained.
%   Defaults: [Param-Value, ...] for the parameters that are no yes-or-no.
propose(LawId, Twin, Defaults, OutDir) :- propose(LawId, Twin, Defaults, OutDir, []).

%!  propose(+LawId, +TwinFile, +Defaults, +OutDir, +Options) is det.
%   Options: only([q_x, ...]): the cases of those outputs only.
propose(LawId, Twin, Defaults, OutDir, Opts) :-
    rr_oracle:corpus_law_file(LawId, "9999-12-31", LawFile),
    read_file_to_string(LawFile, Yaml, []),
    law_parameters(LawFile, Params, Outputs),
    ( memberchk(only(O1), Opts) -> COpts = [only(O1)] ; COpts = [goals(all)] ),
    case_coverage(Twin, COpts, report(_, Outs)),
    findall(u(Q, W, S), ( member(output(Q, _, Cs, _), Outs), member(case(W, [], S), Cs), S \== none,
                          \+ other_version_case(W) ), Unc0),
    sort(3, @<, Unc0, Unc),                     % (one per distinct scenario)
    length(Unc, NU), format(user_error, "~w uncovered case(s)~n", [NU]),
    make_directory_path(OutDir),
    atomic_list_concat([OutDir, '/proposed.feature'], FF),
    setup_call_cleanup(open(FF, write, Out, [encoding(utf8)]),
        ( format(Out, "Feature: ~w — cases of the law file that its own scenarios do not try~n", [LawId]),
          format(Out, "  # Proposed by a case search on the Logical English twin of the law~n", []),
          format(Out, "  # (LE2 migration/regelrecht/case_coverage.pl). The expected values are~n", []),
          format(Out, "  # those of RegelRecht's own engine; each is for the law's jurists to confirm.~n~n", []),
          format(Out, "  Background:~n    Given the calculation date is \"2025-03-01\"~n", []),
          forall(nth1(I, Unc, u(Q, W, S)),
                 ( case_params(S, Params, Defaults, PVs),
                   rr_oracle:evaluate(Yaml, Outputs, PVs, "2025-03-01", Ans),
                   write_scenario(Out, LawId, Outputs, I, Q, W, PVs, Ans) )) ),
        close(Out)),
    format(user_error, "wrote ~w~n", [FF]).

%   The output a goal is about: `q_the rule heeft lid5 weigeringsgrond
%   holds` -> heeft_lid5_weigeringsgrond.
output_label(Q, O) :-
    ( atom_concat(q_, B, Q) -> true ; B = Q ),
    atomic_list_concat(Ws0, ' ', B),
    exclude([X]>>memberchk(X, [the, rule, holds, is, a, an, number, date, text, which]), Ws0, Ws),
    ( Ws == [] -> O = B ; atomic_list_concat(Ws, '_', O) ).

other_version_case(W) :- sub_atom(W, _, _, _, 'before or equal to 2022-03-31').

law_parameters(F, Params, Outputs) :-
    yaml_read(F, Y),
    findall(N-T, ( member(A, Y.articles), get_dict(machine_readable, A, MR), get_dict(execution, MR, Ex),
                   get_dict(parameters, Ex, Ps), member(P, Ps), atom_string(N, P.name), atom_string(T, P.type) ), Params0),
    sort(Params0, Params),
    findall(O, ( member(A, Y.articles), get_dict(machine_readable, A, MR), get_dict(execution, MR, Ex),
                 get_dict(output, Ex, Os), member(Od, Os), get_dict(name, Od, O) ), Outputs0),
    sort(Outputs0, Outputs).

%   The parameters of a ready-made scenario: a stated yes-or-no is true,
%   its negation false, any other yes-or-no false; a value as stated.
case_params(S, Params, Defaults, PVs) :-
    split_string(S, "\n", " \t", Ls),
    findall(N-V, ( member(N-T, Params),
                   (   T == boolean -> ( stated_true(Ls, N) -> V = true ; V = false )
                   ;   stated_value(Ls, N, V) -> true
                   ;   memberchk(N-V, Defaults) -> true
                   ;   fail ) ), PVs).          % (a parameter neither stated nor defaulted is not passed)

name_words(N, Words) :-
    atomic_list_concat(Ws0, '_', N),
    ( Ws0 = [is|Ws] -> true ; Ws = Ws0 ),
    atomic_list_concat(Ws, ' ', Words).

stated_true(Ls, N) :-
    name_words(N, W), member(L, Ls), \+ sub_string(L, 0, _, _, "it is not the case"),
    ( format(string(A), "the rule ~w holds.", [W]) ; format(string(A), "the case is ~w.", [W]) ), L == A, !.

stated_value(Ls, N, V) :-
    name_words(N, W), format(string(P), "the ~w is ", [W]), member(L, Ls), string_concat(P, R0, L),
    sub_string(R0, 0, _, 1, R), !,
    ( number_string(V, R) -> true ; atom_string(V, R) ).

write_scenario(Out, LawId, Outputs, I, Q, W, PVs, Ans) :-
    output_label(Q, O),
    ( sub_atom(W, B, _, _, ': '), B1 is B + 2, sub_atom(W, B1, _, 0, W1), sub_atom(W1, E, _, _, '; '), sub_atom(W1, 0, E, _, What) -> true ; What = W ),
    format(Out, "~n  # ~w~n", [W]),
    format(Out, "  Scenario: Proposed ~w, ~w: ~w~n", [I, O, What]),
    format(Out, "    Given the following parameters:~n", []),
    forall(member(N-V, PVs), format(Out, "      | ~w | ~w |~n", [N, V])),
    atomic_list_concat(Outputs, ', ', OL),
    format(Out, "    When I evaluate outputs \"~w\" of \"~w\"~n    Then the execution succeeds~n", [OL, LawId]),
    (   Ans = outputs(D)
    ->  dict_pairs(D, _, Ps),
        forall(member(K-V, Ps), expect_line(Out, K, V))
    ;   Ans = error(E), format(Out, "    # the engine: ~w~n", [E])
    ).

expect_line(Out, K, V) :-
    (   V == null -> format(Out, "    Then output \"~w\" is absent~n", [K])
    ;   is_dict(V), get_dict('__unknown', V, true) -> format(Out, "    Then output \"~w\" is unknown~n", [K])
    ;   ( V == true ; V == false ) -> format(Out, "    Then output \"~w\" is ~w~n", [K, V])
    ;   number(V) -> format(Out, "    Then output \"~w\" equals ~w~n", [K, V])
    ;   format(Out, "    Then output \"~w\" equals \"~w\"~n", [K, V])
    ).

%!  check_proposals(+LawId, +FeatureFile, +OutDir) is det.
%   Builds the twin of the law with the proposed feature beside its own
%   (for the build only: the feature is copied into the law's scenarios
%   folder of the pinned corpus and taken away after), into OutDir, so the
%   twin runs the proposed scenarios against the engine's values.
check_proposals(LawId, FF, OutDir) :-
    rr_oracle:corpus_law_file(LawId, "9999-12-31", LawFile),
    file_directory_name(LawFile, D), atomic_list_concat([D, '/scenarios/zz_proposed.feature'], Tmp),
    make_directory_path(OutDir),
    setup_call_cleanup(( copy_file(FF, Tmp), nb_setval(rr_out_dir, OutDir) ),
        rr_twin:twin(LawId),
        ( delete_file(Tmp), nb_setval(rr_out_dir, none) )).
