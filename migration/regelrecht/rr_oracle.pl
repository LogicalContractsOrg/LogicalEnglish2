/** <module> RegelRecht's own engine as the oracle

    Runs the `evaluate` binary of RegelRecht's engine (built by
    fetch_oracle.sh from the pinned commit) on one law file, with the
    parameters, the calculation date and the other laws a scenario of a
    `.feature` file gives, and compares its outputs with the scenario's
    `Then output` steps.

    evaluate reads JSON on stdin: law_yaml, output_names, params, date,
    extra_laws (the YAML text of the laws the scenario loads), and writes
    `outputs` or `error`.

    What it does not run: scenarios that give data tables
    (`Given the following "T" data with key "K"`) or findings (`Given the
    following findings:`, open terms decided per case). The CLI takes
    neither; RegelRecht's own BDD runner does (rr_bdd.pl). Such scenarios
    are counted as `needs_data`.

    check_feature(+LawFile, +FeatureFile, -Results): Results is a list of
    result(Scenario, Output, Expected, Got) with Got = value or error(Msg)
    or needs_data, for each `Then output` of each scenario.
*/
:- module(rr_oracle, [check_feature/3, evaluate/5, engine_path/1, summary/2, corpus_law_file/3]).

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
    law_header(LawYaml, LawId, _),
    feature_file(FeatureFile, feature(_, Background, Scenarios)),
    findall(R, ( member(scenario(Name, Tags, Steps), Scenarios),
                 append(Background, Steps, All),
                 scenario_results(LawFile-LawId-LawYaml, Name, Tags, All, R) ),
            Rs),
    append(Rs, Results).

%   Each `When I evaluate` runs on the law it names: LawFile when that is
%   LawFile's own $id and LawFile is not of the corpus, otherwise the corpus
%   version in force at the scenario's date.
%   The other laws the engine gets (`extra_laws`): those the scenario loads,
%   and every law they and the evaluated law cite (`regulation: X`, at any
%   depth), as RegelRecht's own BDD runner has the whole corpus loaded.
scenario_results(Main, Name, Tags, Steps, Results) :-
    (   findall(D, member(date(D), Steps), Ds), last(Ds, Date) -> true ; Date = "2025-01-01" ),  % the scenario's own date over the Background's
    findall(K-V, ( member(params(KVs), Steps), member(K-V0, KVs), param_value(V0, V) ), Params),
    findall(L, member(load(L), Steps), Loaded),
    (   ( memberchk(data(_, _, _), Steps) ; memberchk(findings(_), Steps) )   % the CLI takes neither
    ->  NeedsData = true ; NeedsData = false ),
    eval_groups(Steps, Groups),
    findall(result(Name-Tags, O, Exp, Got),
            ( member(eval(O0, L)-Exps, Groups),
              (   NeedsData == true -> Ans = needs_data
              ;   eval_law(Main, L, Date, Yaml, Id)
              ->  extra_laws(Id, Yaml, Loaded, Date, Extra),
                  split_string(O0, ",", " ", Os),
                  evaluate(Yaml, Os, ['$extra_laws'-Extra|Params], Date, Ans)
              ;   format(string(M), "Law not in the corpus at ~w: ~w", [Date, L]), Ans = error(M)
              ),
              member(expect(O, Exp), Exps),
              got(Ans, O, Got) ),
            Results).

eval_law(F-Id-Yaml, L, _, Yaml, Id) :-
    atom_string(Id, L), law_index_ready, \+ law_index(_, _, F), !.     % a law not of the corpus (an exported one)
eval_law(_, L, Date, Yaml, Id) :-
    corpus_law_file(L, Date, F), read_file_to_string(F, Yaml, []), atom_string(Id, L).

extra_laws(Id, Yaml, Loaded, Date, Extra) :-
    findall(R, cites(Yaml, R), Rs0),
    append(Loaded, Rs0, Start),
    closure(Start, Date, [Id], [], Extra).

closure([], _, _, Acc, Extra) :- reverse(Acc, Extra).
closure([L0|Ls], Date, Seen, Acc, Extra) :-
    atom_string(L, L0),
    (   memberchk(L, Seen) -> closure(Ls, Date, Seen, Acc, Extra)
    ;   corpus_law_file(L, Date, F)
    ->  read_file_to_string(F, Y, []),
        findall(R, cites(Y, R), Rs),
        append(Ls, Rs, Ls1),
        closure(Ls1, Date, [L|Seen], [Y|Acc], Extra)
    ;   closure(Ls, Date, [L|Seen], Acc, Extra)
    ).

cites(Yaml, R) :-
    split_string(Yaml, "\n", "", Lines), member(Line, Lines),
    normalize_space(string(T), Line),
    sub_string(T, 0, _, _, "regulation: "), sub_string(T, 12, _, 0, R0),
    split_string(R0, "", "\"' ", [R1]), R1 \== "", atom_string(R, R1).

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

%   A cell: an array or object (JSON), true/false/null, a number, text in
%   double quotes (`"56102"` is text), or other text. A collection is a list
%   of records, each cell typed the same way.
param_value(collection(Rows), V) :- !,
    maplist([R, D]>>( maplist([K-C, K1-CV]>>( atom_string(K1, K), param_value(C, CV) ), R, Ps),
                      dict_pairs(D, _, Ps) ), Rows, V).
param_value(S, V) :-
    (   ( sub_string(S, 0, 1, _, "[") ; sub_string(S, 0, 1, _, "{") ),
        catch(atom_json_dict(S, V0, []), _, fail) -> V = V0
    ;   S == "true" -> V = true ; S == "false" -> V = false
    ;   S == "null" -> V = null
    ;   number_string(N, S) -> V = N
    ;   sub_string(S, 0, 1, _, "\""), sub_string(S, _, 1, 0, "\""), string_length(S, Len), Len >= 2
    ->  sub_string(S, 1, _, 1, V)
    ;   V = S
    ).

%!  corpus_law_file(+Id, +Date, -File) is semidet.
%   The version of law Id in force at Date (the latest valid_from not after it).
corpus_law_file(Id0, Date, F) :-
    atom_string(Id, Id0),
    law_index_ready,
    findall(VF-F0, ( law_index(Id, VF, F0), VF @=< Date ), Cands),
    sort(0, @>=, Cands, [_-F|_]).

:- dynamic law_index/3, law_index_built/0.

law_index_ready :- law_index_built, !.
law_index_ready :-
    law_files(Fs),
    forall(( member(F, Fs), read_file_to_string(F, Y, []), law_header(Y, Id, VF0) ),
           (   VF0 == "0000", rr_reader:law_valid_from(F, _{}, VF1), VF1 \== "1900-01-01"
           ->  assertz(law_index(Id, VF1, F))          % (the version date in the file's name)
           ;   assertz(law_index(Id, VF0, F))
           )),
    assertz(law_index_built).

%   $id and valid_from from the top-level lines of a law's YAML.
law_header(Yaml, Id, VF) :-
    split_string(Yaml, "\n", "", Lines),
    (   top_value(Lines, "$id", Id0) -> atom_string(Id, Id0) ; Id = '' ),
    (   top_value(Lines, "valid_from", VF0) -> VF = VF0 ; VF = "0000" ).

%   The value of a top-level key; a folded one (`$id: >-`) is on the next line.
top_value(Lines, Key, V) :-
    string_concat(Key, ":", K1),
    append(_, [Line|Rest], Lines), sub_string(Line, 0, Len, _, K1), !,
    sub_string(Line, Len, _, 0, V0), split_string(V0, "", "\"' \r", [V1]),
    (   memberchk(V1, [">-", ">", "|", "|-", ""]), Rest = [Next|_]
    ->  split_string(Next, "", "\"' \r", [V])
    ;   V = V1
    ).

%!  summary(+Results, -Counts) is det.
summary(Results, counts(Same, Different, Errors, NeedsData)) :-
    aggregate_all(count, ( member(result(_, _, E, G), Results), same(E, G) ), Same),
    aggregate_all(count, ( member(result(_, _, E, G), Results), \+ same(E, G),
                           G \= error(_), G \== needs_data ), Different),
    aggregate_all(count, member(result(_, _, _, error(_)), Results), Errors),
    aggregate_all(count, member(result(_, _, _, needs_data), Results), NeedsData).

same(unknown, G) :- is_dict(G), get_dict('__unknown', G, true), !.   % RFC-036: an input not given
same(E, G) :- number(E), number(G), !, abs(E - G) < 1.0e-9.
same(E, G) :- E == G, !.
same(E, G) :- string(E), atom(G), atom_string(G, E), !.
same(E, G) :- atom(E), string(G), atom_string(E, G).
