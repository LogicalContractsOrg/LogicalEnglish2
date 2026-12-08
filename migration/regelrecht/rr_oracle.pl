/** <module> RegelRecht's own engine as the oracle

    Runs the `evaluate` binary of RegelRecht's engine (built by
    fetch_oracle.sh from the pinned commit) on one law file, with the
    parameters, the calculation date and the other laws a scenario of a
    `.feature` file gives, and compares its outputs with the scenario's
    `Then output` steps.

    evaluate reads JSON on stdin: law_yaml, output_names, params, date,
    extra_laws (the YAML text of the laws the scenario loads), and writes
    `outputs` or `error`.

    What it does not run yet: scenarios that give data tables
    (`Given the following "T" data with key "K"`). The CLI has no data
    sources; RegelRecht's own BDD runner (`cargo test --test bdd` in
    packages/engine) has. Such scenarios are counted as `needs_data`.

    check_feature(+LawFile, +FeatureFile, -Results): Results is a list of
    result(Scenario, Output, Expected, Got) with Got = value or error(Msg)
    or needs_data, for each `Then output` of each scenario.
*/
:- module(rr_oracle, [check_feature/3, evaluate/5, engine_path/1, summary/2]).

:- use_module(library(process)).
:- use_module(library(json)).
:- use_module(library(readutil)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(corpus).
:- use_module(rr_gherkin).
:- use_module(rr_reader).

engine_path(P) :-
    corpus_dir(Root),
    atomic_list_concat([Root, '/packages/target/release/evaluate'], P),
    (   exists_file(P) -> true
    ;   throw(error(existence_error(regelrecht_engine, P), context(_, 'run fetch_oracle.sh first')))
    ).

%!  evaluate(+LawYaml, +Outputs, +Params, +Date, -Answer) is det.
%   Answer = outputs(Dict) or error(Message). Extra laws in Params' key
%   '$extra_laws' (a list of YAML texts).
evaluate(LawYaml, Outputs, Params0, Date, Answer) :-
    engine_path(Exe),
    (   select('$extra_laws'-Extra, Params0, Params) -> true ; Extra = [], Params = Params0 ),
    findall(K-V, ( member(K0-V, Params), atom_string(K, K0) ), Ps), dict_pairs(PD, _, Ps),
    Req = _{law_yaml:LawYaml, output_names:Outputs, params:PD, date:Date, extra_laws:Extra},
    with_output_to(string(In), json_write_dict(current_output, Req, [width(0)])),
    process_create(Exe, [], [stdin(pipe(I)), stdout(pipe(O)), stderr(null), process(Pid)]),
    set_stream(I, encoding(utf8)), set_stream(O, encoding(utf8)),
    format(I, "~s", [In]), close(I),
    read_string(O, _, Out), close(O), process_wait(Pid, _),
    (   catch(atom_json_dict(Out, R, []), _, fail)
    ->  (   get_dict(error, R, E), E \== null -> Answer = error(E)
        ;   get_dict(outputs, R, Os) -> Answer = outputs(Os)
        ;   Answer = error(no_outputs)
        )
    ;   Answer = error(Out)
    ).

check_feature(LawFile, FeatureFile, Results) :-
    read_file_to_string(LawFile, LawYaml, []),
    feature_file(FeatureFile, feature(_, Background, Scenarios)),
    findall(R, ( member(scenario(Name, Tags, Steps), Scenarios),
                 append(Background, Steps, All),
                 scenario_results(LawFile, LawYaml, Name, Tags, All, R) ),
            Rs),
    append(Rs, Results).

scenario_results(LawFile, LawYaml, Name, Tags, Steps, Results) :-
    ( member(date(Date), Steps) -> true ; Date = "2025-01-01" ),
    findall(K-V, ( member(params(KVs), Steps), member(K-V0, KVs), param_value(V0, V) ), Params0),
    findall(Y, ( member(load(L), Steps), law_yaml_for(LawFile, L, Date, Y) ), Extra),
    Params = ['$extra_laws'-Extra|Params0],
    (   memberchk(data(_, _, _), Steps) -> NeedsData = true ; NeedsData = false ),
    eval_groups(Steps, Groups),
    findall(result(Name-Tags, O, Exp, Got),
            ( member(eval(O0, _)-Exps, Groups),
              (   NeedsData == true -> Ans = needs_data
              ;   evaluate(LawYaml, [O0], Params, Date, Ans)
              ),
              member(expect(O, Exp), Exps),
              got(Ans, O, Got) ),
            Results).

% eval_groups: each `When I evaluate` with the `Then output` steps after it.
eval_groups([], []).
eval_groups([eval(O, L)|Ss], [eval(O, L)-Exps|Gs]) :- !,
    take_expects(Ss, Exps, Rest), eval_groups(Rest, Gs).
eval_groups([_|Ss], Gs) :- eval_groups(Ss, Gs).

take_expects([expect(O, V)|Ss], [expect(O, V)|Es], Rest) :- !, take_expects(Ss, Es, Rest).
take_expects([S|Ss], Es, Rest) :- S \= eval(_, _), !, take_expects(Ss, Es, Rest).
take_expects(Ss, [], Ss).

got(needs_data, _, needs_data) :- !.
got(error(E), _, error(E)) :- !.
got(outputs(Os), O, V) :- atom_string(K, O), ( get_dict(K, Os, V) -> true ; V = missing ).

param_value(S, V) :-
    (   sub_string(S, 0, 1, _, "["), catch(atom_json_dict(S, V0, []), _, fail) -> V = V0   % an array of records
    ;   S == "true" -> V = true ; S == "false" -> V = false
    ;   S == "null" -> V = null
    ;   number_string(N, S) -> V = N
    ;   V = S
    ).

% The YAML of a law the scenario loads: by its $id, the version in force at Date.
law_yaml_for(_, Id, Date, Yaml) :-
    law_files(Fs),
    findall(VF-F, ( member(F, Fs), catch(read_law(F, law(M, _)), _, fail),
                    get_dict(id, M, Id0), atom_string(Id0, Id),
                    ( get_dict(valid_from, M, VF0) -> format(string(VF), '~w', [VF0]) ; VF = "0000" ),
                    VF @=< Date ), Cands),
    sort(0, @>=, Cands, [_-F|_]),
    read_file_to_string(F, Yaml, []).

%!  summary(+Results, -Counts) is det.
summary(Results, counts(Same, Different, Errors, NeedsData)) :-
    aggregate_all(count, ( member(result(_, _, E, G), Results), same(E, G) ), Same),
    aggregate_all(count, ( member(result(_, _, E, G), Results), \+ same(E, G),
                           G \= error(_), G \== needs_data ), Different),
    aggregate_all(count, member(result(_, _, _, error(_)), Results), Errors),
    aggregate_all(count, member(result(_, _, _, needs_data), Results), NeedsData).

same(null, G) :- is_dict(G), get_dict('__unknown', G, true), !.   % RFC-036: an unknown value
same(E, G) :- number(E), number(G), !, abs(E - G) < 1.0e-9.
same(E, G) :- E == G, !.
same(E, G) :- string(E), atom(G), atom_string(G, E), !.
same(E, G) :- atom(E), string(G), atom_string(E, G).
