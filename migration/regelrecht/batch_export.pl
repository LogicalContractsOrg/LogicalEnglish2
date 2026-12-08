/** <module> Step 3's wide gate: try rr_export on many LE programs

    swipl -g "consult(batch_export), batch('examples/regelatory-or-other-dir'), halt."
    For each .le file under the folder (relative to LE2): exported or refused
    (the first reason); each exported law is run on RegelRecht's engine with
    the scenarios the exporter wrote (rr_oracle), and the counts printed.
*/
:- use_module(rr_export).
:- use_module(rr_oracle).
:- use_module(library(filesex)).
:- use_module(library(time)).

batch(Dir0) :-
    atomic_list_concat(['/work/', Dir0], Dir),
    findall(F, directory_member(Dir, F, [recursive(true), extensions([le])]), Fs),
    tmp_file(rrx, Tmp), make_directory(Tmp),
    foldl(one(Tmp), Fs, t(0,0,0,0,0), t(E, R, S, D, X)),
    format("~nexported ~d, refused or failed ~d; on the engine: same ~d, different ~d, error ~d~n", [E, R, S, D, X]).

one(Tmp, F, t(E0,R0,S0,D0,X0), t(E,R,S,D,X)) :-
    file_base_name(F, B), file_name_extension(Base, _, B),
    atomic_list_concat([Tmp, '/', Base], Out),
    (   catch(call_with_time_limit(20, export_file(F, le_program, Out)), Err, true) -> true ; Err = failed ),
    (   var(Err)
    ->  atom_concat(Out, '.yaml', Y), atom_concat(Out, '.feature', Fe),
        catch(( check_feature(Y, Fe, Rs), summary(Rs, counts(S1, D1, X1, _)) ), _, (S1 = 0, D1 = 0, X1 = 1)),
        format("EXPORTED ~w: same ~d different ~d error ~d~n", [F, S1, D1, X1]),
        ( D1 + X1 > 0 -> atom_concat(Out, '.yaml', Yk), format("  kept ~w~n", [Yk]) ; true ),
        E is E0+1, R = R0, S is S0+S1, D is D0+D1, X is X0+X1
    ;   ( nonvar(Err), Err = error(rr_export_refused([problem(_, M)|_]), _) -> true
        ; nonvar(Err) -> format(string(M0), "~q", [Err]), sub_string(M0, 0, _, _, M1), string_length(M1, L), ( L > 100 -> sub_string(M1, 0, 100, _, M) ; M = M1 )
        ; M = "failed" ),
        format("refused ~w: ~w~n", [F, M]),
        E = E0, R is R0+1, S = S0, D = D0, X = X0
    ).
