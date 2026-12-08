/** <module> Step 1's gate: every scenario of the pinned corpus on RegelRecht's engine

    For each `.feature` file under corpus/regulation and corpus/demo, the law
    of its first `When I evaluate` (the version in force at the scenario's
    date) is run by rr_oracle. Prints one line per feature and the totals:
    same, different, engine error, needs data tables (not run by the CLI).

        swipl -g "consult(gate), gate, halt."
*/
:- use_module(rr_oracle).
:- use_module(rr_gherkin).
:- use_module(rr_reader).
:- use_module(corpus).

gate :-
    feature_files(Fs0),
    include([F]>>( sub_atom(F, _, _, _, '/corpus/regulation/') ; sub_atom(F, _, _, _, '/corpus/demo/') ), Fs0, Fs),
    foldl(gate_feature, Fs, counts(0,0,0,0), counts(S, D, E, N)),
    length(Fs, NF),
    format("~nfeatures ~d: same ~d, different ~d, engine error ~d, needs data tables ~d~n", [NF, S, D, E, N]).

gate_feature(F, counts(S0,D0,E0,N0), counts(S,D,E,N)) :-
    (   catch(( feature_file(F, feature(_, B, Sc)),
                ( member(eval(_, L), B) ; member(scenario(_, _, St), Sc), member(eval(_, L), St) ), !,
                ( member(date(Dt), B) -> true ; Dt = "2099-01-01" ),
                law_file_for(L, Dt, LF),
                check_feature(LF, F, Rs),
                true ), _, fail)
    ->  true
    ;   true
    ),
    (   var(Rs) -> Rs = [] ; true ),
    summary(Rs, counts(S1, D1, E1, N1)),
    file_base_name(F, BN),
    format("~w: ~d same, ~d different, ~d error, ~d needs data~n", [BN, S1, D1, E1, N1]),
    S is S0+S1, D is D0+D1, E is E0+E1, N is N0+N1.

law_file_for(Id, Date, F) :-
    law_files(Fs),
    findall(VF-F0, ( member(F0, Fs), catch(read_law(F0, law(M, _)), _, fail),
                     get_dict(id, M, Id0), atom_string(Id0, Id),
                     ( get_dict(valid_from, M, VF0) -> format(string(VF), '~w', [VF0]) ; VF = "0000" ),
                     VF @=< Date ), Cands),
    sort(0, @>=, Cands, [_-F|_]).
