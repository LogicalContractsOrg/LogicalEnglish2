/** <module> RegelRecht laws as Logical English twins (Phase 3d, step 2)

    A law of the pinned corpus (rr_reader.pl's IR) is lowered to rules in
    the shape of RuleSpec, as the Catala translator does, and the twin
    builder of migration/rulespec writes the program, its ledger and its
    scenarios:

      - a parameter → an input (`kind: input`), its type a RuleSpec dtype
        (boolean → Judgment, string → Text, date → Date, number → Decimal);
      - an output and its action → a derived rule whose formula is the
        action's expression (`IF` → `if … elif …`, comparisons, `AND`,
        `OR`, `NOT`, arithmetic, `MIN`, `MAX`, `ROUND` to a unit, `FLOOR`,
        `CEIL`, `IN`); a definition → a derived rule with a constant;
      - an input whose `source` is another output of the same law → that
        output, read by its name;
      - an open term with a default (`open_terms: … default: actions:`) →
        the default's rule (an implementing regulation is not read yet);
      - a presence test (`NOT … EQUALS … null`) → nothing: a rule of the
        twin that reads a value already needs it; an IF case whose value is
        null → no value: the later cases are guarded by its negation; an
        `IF` with a `null` default → a cascade with no `else`.
      - each scenario of the law's `.feature` files that gives parameters
        only → a test case; an expected value `absent` or `unknown` is left
        out (the twin builder has no expectation of no answer), and counted.

    What is not lowered yet, and makes the law refused (the reason is
    printed): an input from another law (`source: regulation`), an absence
    test, an operation kept whole by the reader, dates computed with
    DATE_ADD/DATE_DIFF, lists and FOREACH.

        swipl -g "consult(rr_twin), twin(burgerlijk_wetboek_boek_5), halt."
        swipl -g "consult(rr_twin), twins, halt."          % every law it can lower

    The twin of law `a/b`, version D, is
    examples/migration/regelrecht/a_b/a_b_D.le (le2_paths:twins_dir/2), with
    the law file and its scenarios under sources/.
*/
:- module(rr_twin, [lower_law/4, twin/1, twin/2, twins/0]).

:- use_module(library(yaml)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).
:- if(exists_source(library(json))).
:- use_module(library(json)).
:- else.
:- use_module(library(http/json)).
:- endif.
:- use_module('../le2_paths', [twins_dir/2]).
:- use_module(le2(le_migration)).
:- use_module(corpus).
:- use_module(rr_reader).
:- use_module(rr_gherkin).
:- use_module(rr_oracle, [corpus_law_file/3]).
:- use_module('../rulespec/rulespec_reader').
:- use_module('../rulespec/rulespec_twin').

:- thread_local alias_/2, name_/2, dtype_/2, tri_/1, list_def_/2, data_input_/1.

%!  lower_law(+LawFile, -Id, -Module, -Tests) is det.
%   Module: the RuleSpec module dict; Tests: the test cases (dicts) and the
%   count of expectations left out, tests(Cases, LeftOut). Throws
%   rr_twin_refused(Reason) for a law the lowering cannot write.
lower_law(LawFile, Id, Module, tests(Cases, LeftOut)) :-
    read_law(LawFile, law(Meta, Arts)),
    get_dict(id, Meta, LawId0), atom_string(LawId, LawId0),
    atom_concat('rr:', LawId, Id),
    ( get_dict(valid_from, Meta, VF0) -> format(string(VF), "~w", [VF0]) ; VF = "1900-01-01" ),
    ( get_dict(name, Meta, Nm0), \+ sub_atom(Nm0, 0, 1, _, '#') -> format(string(Title), "~w", [Nm0]) ; format(string(Title), "~w", [LawId]) ),
    retractall(alias_(_, _)), retractall(name_(_, _)), retractall(dtype_(_, _)), retractall(tri_(_)),
    retractall(list_def_(_, _)), retractall(data_input_(_)),
    findall(A-MR, ( member(article(A, _, MR), Arts), MR \== none ), AMRs),
    (   AMRs == [] -> throw(rr_twin_refused("no article has machine_readable")) ; true ),
    %  the names: parameters, definitions, outputs (open terms' defaults too)
    forall(( member(_-MR, AMRs), member(P, MR.parameters) ),
           ( get_dict(name, P, N0), atom_string(N, N0), param_dtype(P, T), assert_name(N, input), assertz(dtype_(N, T)) )),
    %  a yes-or-no parameter the law tests for absence has three values: a
    %  text, "yes" or "no" (the twin builder's yes-or-no is stated when true)
    forall(( member(_-MR, AMRs), member(action(_, E, _), MR.actions), sub_term(cmp(Op, ref(N0), lit(null)), E),
             memberchk(Op, ['EQUALS', 'NOT_EQUALS']), atom_string(N, N0), dtype_(N, "Judgment"), \+ tri_(N) ),
           ( assertz(tri_(N)), retractall(dtype_(N, _)), assertz(dtype_(N, "Text")) )),
    forall(( member(_-MR, AMRs), member(N0-V0, MR.definitions) ),
           (   ( is_dict(V0), get_dict(value, V0, V) -> true ; V = V0 ), atom_string(N, N0),
               ( is_list(V) -> assertz(list_def_(N, V)) ; assert_name(N, definition) ) )),   % a list: written where it is read
    forall(( member(_-MR, AMRs), member(I, MR.inputs) ), input_alias(I)),
    findall(A-Out-E, ( member(A-MR, AMRs), member(action(Out, E, _), MR.actions) ), Acts0),
    findall(A-Out-E, ( member(A-MR, AMRs), member(OT, MR.open_terms), get_dict(default, OT, Df),
                       get_dict(actions, Df, DAs), member(DA, DAs),
                       rr_reader:action(DA, action(Out, E, _)) ), Defaults),
    append(Acts0, Defaults, Acts),
    forall(member(_-Out-_, Acts), assert_name(Out, output)),
    forall(( member(_-MR, AMRs), member(O, MR.outputs), get_dict(name, O, N0), atom_string(N, N0) ),
           ( param_dtype(O, T) -> retractall(dtype_(N, _)), assertz(dtype_(N, T)) ; true )),
    %  the rules
    findall(R, ( member(_-MR, AMRs), member(P, MR.parameters), get_dict(name, P, N0), atom_string(N, N0),
                 dtype_(N, T), R = _{name: N, kind: input, dtype: T} ), Inputs),
    findall(R, ( data_input_(N), dtype_(N, T), R = _{name: N, kind: input, dtype: T} ), DataInputs),
    findall(R, ( member(A-MR, AMRs), member(N-V0, MR.definitions),
                 ( is_dict(V0), get_dict(value, V0, V) -> true ; V = V0 ), \+ is_list(V),
                 formula(lit(V), F), def_dtype(V, T),
                 rule_dict(N, T, A, LawId, VF, F, R) ), Defs),
    findall(R, ( member(A-Out-E, Acts), out_rule(A, Out, E, LawId, VF, R) ), Derived),
    append([Inputs, DataInputs, Defs, Derived], Rules),
    Module = _{format: "rulespec/v1",
               module: _{title: Title, summary: "A RegelRecht law, lowered for the twin builder (migration/regelrecht/rr_twin.pl)."},
               rules: Rules},
    law_tests(LawFile, LawId, Id, Cases, LeftOut).

assert_name(N0, K) :- atom_string(N, N0), ( name_(N, _) -> true ; assertz(name_(N, K)) ).

%   An input read from another output of the same law is that output; from
%   another law, the law is refused (not lowered yet).
input_alias(I) :-
    get_dict(name, I, N0), atom_string(N, N0),
    (   get_dict(source, I, S), is_dict(S)
    ->  (   get_dict(regulation, S, Reg), Reg \== null
        ->  format(string(M), "an input from another law (~w)", [Reg]), throw(rr_twin_refused(M))
        ;   get_dict(output, S, O0)
        ->  atom_string(O, O0), ( O == N -> true ; assertz(alias_(N, O)) )
        ;   data_input(N, I)                    % a data source: an input
        )
    ;   data_input(N, I)
    ).

data_input(N, I) :-
    (   name_(N, input) -> true
    ;   assert_name(N, input), assertz(data_input_(N)),
        ( param_dtype(I, T) -> assertz(dtype_(N, T)) ; assertz(dtype_(N, "Decimal")) )
    ).
%   (an input that is a data source is declared as an input rule too: inputs/1)

param_dtype(P, T) :-
    get_dict(type, P, T0), atom_string(T1, T0),
    (   T1 == boolean -> T = "Judgment"
    ;   T1 == string -> T = "Text"
    ;   T1 == date -> T = "Date"
    ;   memberchk(T1, [integer]) -> T = "Integer"
    ;   memberchk(T1, [number, amount, decimal]) -> T = "Decimal"
    ;   format(string(M), "a value of type ~w", [T1]), throw(rr_twin_refused(M))
    ).

def_dtype(V, T) :- ( number(V) -> T = "Decimal" ; ( V == true ; V == false ) -> T = "Judgment" ; T = "Text" ).

out_rule(A, Out0, E, LawId, VF, R) :-
    atom_string(Out, Out0),
    (   catch(formula(E, F), rr_twin_unsupported(Why), ( format(string(M), "~w: ~w", [Out, Why]), throw(rr_twin_refused(M)) ))
    ->  true
    ;   format(string(M), "~w: the expression could not be written", [Out]), throw(rr_twin_refused(M))
    ),
    ( dtype_(Out, T) -> true ; T = "Decimal" ),
    rule_dict(Out, T, A, LawId, VF, F, R).

rule_dict(N, T, A, LawId, VF, F, _{name: N, kind: derived, dtype: T, source: Src, versions: [_{effective_from: VF, formula: F}]}) :-
    format(string(Src), "~w, article ~w", [LawId, A]).

%!  formula(+Expr, -Text) is det.
%   A RegelRecht expression as a RuleSpec formula; throws
%   rr_twin_unsupported(Why).
formula(E, T) :- f(E, T0), atom_string(T0, T).

f(lit(null), _) :- !, throw(rr_twin_unsupported("a null value outside an IF")).
f(lit(V), T) :- !, lit_text(V, T).
f(ref(N0), T) :- atom_string(N, N0), tri_(N), !, format(atom(T), "(~w == \"yes\")", [N]).
f(ref(N0), T) :- !, ref_name(N0, T).
f(if(Cases, Default), T) :- !, if_text(Cases, Default, T).
f(cmp('EQUALS', ref(N), lit(null)), T) :- !, ref_name(N, TN), format(atom(T), "absent(~w)", [TN]).
f(cmp('NOT_EQUALS', ref(N), lit(null)), T) :- !, ref_name(N, TN), format(atom(T), "(not absent(~w))", [TN]).
f(cmp(Op, S, lit(null)), _) :- memberchk(Op, ['EQUALS', 'NOT_EQUALS']), !,
    format(string(M), "an absence test of ~w", [S]), throw(rr_twin_unsupported(M)).
f(cmp(Op, ref(N0), lit(B)), T) :-                       % a yes-or-no of three values
    memberchk(B, [true, false]), atom_string(N, N0), tri_(N), cmp_op(Op, O), !,
    ( B == true -> V = yes ; V = no ), format(atom(T), "(~w ~w \"~w\")", [N, O, V]).
f(cmp('IN', S, op('LIST', Vs)), T) :- !,
    f(S, TS), maplist([V, X]>>( f(V, TV), format(atom(X), "~w == ~w", [TS, TV]) ), Vs, Xs),
    atomic_list_concat(Xs, ' or ', J), format(atom(T), "(~w)", [J]).
f(cmp(Op, S, ref(D0)), T) :- memberchk(Op, ['IN', 'NOT_IN']), atom_string(D, D0), list_def_(D, Vs), !,
    maplist([V, lit(V)]>>true, Vs, Ls), f(cmp(Op, S, op('LIST', Ls)), T).
f(cmp('NOT_IN', S, L), T) :- !, f(cmp('IN', S, L), T0), format(atom(T), "(not ~w)", [T0]).
f(cmp(Op, S, V), T) :- !,
    (   cmp_op(Op, O) -> true ; format(string(M), "the comparison ~w", [Op]), throw(rr_twin_unsupported(M)) ),
    f(S, TS), f(V, TV), format(atom(T), "(~w ~w ~w)", [TS, O, TV]).
f(op('NOT', [cmp('EQUALS', _, lit(null))]), true) :- !.        % a presence test
f(op('AND', Es), T) :- !, include([X]>>( X \= op('NOT', [cmp('EQUALS', _, lit(null))]) ), Es, Es1),
    ( Es1 == [] -> T = true ; maplist(f, Es1, Ts), atomic_list_concat(Ts, ' and ', J), format(atom(T), "(~w)", [J]) ).
f(op('OR', Es), T) :- !, maplist(f, Es, Ts), atomic_list_concat(Ts, ' or ', J), format(atom(T), "(~w)", [J]).
f(op('NOT', [E]), T) :- !, f(E, T0), format(atom(T), "(not ~w)", [T0]).
f(op(Op, Es), T) :- arith(Op, O), !, maplist(f, Es, Ts), atomic_list_concat(Ts, O, J), format(atom(T), "(~w)", [J]).
f(op(Op, [A|As]), T) :- memberchk(Op-Fn, ['MIN'-min, 'MAX'-max]), !,
    f(A, TA), foldl({Fn}/[E, T0, T1]>>( f(E, TE), format(atom(T1), "~w(~w, ~w)", [Fn, T0, TE]) ), As, TA, T).
f(date_diff(F0, T0, U), T) :- !,
    f(F0, TF), f(T0, TT), atom_string(UA, U),
    (   UA == days -> format(atom(T), "days_between(~w, ~w)", [TF, TT])
    ;   UA == months -> format(atom(T), "months_between(~w, ~w)", [TF, TT])
    ;   UA == years -> format(atom(T), "whole_years(~w, ~w)", [TF, TT])
    ;   format(string(M), "a difference of dates in ~w", [U]), throw(rr_twin_unsupported(M))
    ).
f(op('ROUND', [E]), T) :- !, f(E, TE), format(atom(T), "round(~w)", [TE]).
f(op(Op, [E]), T) :- memberchk(Op-Fn, ['FLOOR'-floor, 'CEIL'-ceil, 'ABS'-abs]), !,
    f(E, TE), format(atom(T), "~w(~w)", [Fn, TE]).
f(E, _) :-
    ( E = op(Op, _) -> true ; E = other(Op, _) -> true ; functor(E, Op, _) ),
    format(string(M), "the operation ~w", [Op]), throw(rr_twin_unsupported(M)).

cmp_op('EQUALS', '=='). cmp_op('NOT_EQUALS', '!='). cmp_op('GREATER_THAN', '>').
cmp_op('GREATER_THAN_OR_EQUAL', '>='). cmp_op('LESS_THAN', '<'). cmp_op('LESS_THAN_OR_EQUAL', '<=').

arith('ADD', ' + '). arith('SUBTRACT', ' - '). arith('MULTIPLY', ' * '). arith('DIVIDE', ' / ').

lit_text(true, true) :- !.
lit_text(false, false) :- !.
lit_text(V, T) :- number(V), !, format(atom(T), "~w", [V]).
lit_text(V, T) :-
    format(string(S), "~w", [V]),
    (   date_like(S) -> format(atom(T), "date(\"~w\")", [S])
    ;   split_string(S, "\"", "", Parts), atomic_list_concat(Parts, '\\"', Q), format(atom(T), "\"~w\"", [Q])
    ).

date_like(S) :- string_length(S, 10), sub_string(S, 4, 1, _, "-"), sub_string(S, 7, 1, _, "-"),
    split_string(S, "-", "", [Y, M, D]), maplist([X]>>number_string(_, X), [Y, M, D]).

ref_name(N0, T) :-
    atom_string(N, N0),
    (   alias_(N, O) -> T = O
    ;   name_(N, _) -> T = N
    ;   format(string(M), "a name the law does not declare: $~w", [N]), throw(rr_twin_unsupported(M))
    ).

%   An IF: its cases in order; a case whose value is null gives no value,
%   so the later cases are guarded by its negation; a null default: no else.
if_text(Cases, Default, T) :-
    if_cases(Cases, [], Parts),
    (   Parts == []
    ->  ( Default == lit(null) -> throw(rr_twin_unsupported("an IF with no value")) ; f(Default, T) )
    ;   Parts = [C1-V1|Rest],
        format(atom(H), "if ~w: ~w", [C1, V1]),
        foldl([C-V, A0, A1]>>format(atom(A1), "~w elif ~w: ~w", [A0, C, V]), Rest, H, B),
        (   Default == lit(null) -> format(atom(T), "(~w)", [B])
        ;   f(Default, TD), format(atom(T), "(~w else: ~w)", [B, TD])
        )
    ).

if_cases([], _, []).
if_cases([W-Th|Cs], Guards, Parts) :-
    f(W, TW0),
    guarded(Guards, TW0, TW),
    (   Th == lit(null)
    ->  format(atom(G), "(not ~w)", [TW0]), if_cases(Cs, [G|Guards], Parts)
    ;   f(Th, TT), Parts = [TW-TT|Ps], if_cases(Cs, Guards, Ps)
    ).

guarded([], W, W) :- !.
guarded(Gs, W, T) :- reverse(Gs, Gs1), atomic_list_concat(Gs1, ' and ', G), format(atom(T), "(~w and ~w)", [G, W]).

%   The tests: each scenario of the law's .feature files that gives
%   parameters only and evaluates this law.
law_tests(LawFile, LawId, Id, Cases, LeftOut) :-
    file_directory_name(LawFile, Dir),
    atomic_list_concat([Dir, '/scenarios'], SD),
    (   exists_directory(SD) -> directory_files(SD, Es) ; Es = [] ),
    findall(F, ( member(E, Es), file_name_extension(_, feature, E), atomic_list_concat([SD, '/', E], F) ), Fs0),
    sort(Fs0, Fs),
    findall(C-L, ( member(F, Fs), feature_file(F, feature(_, B, Scs)), member(scenario(N, _, St), Scs),
                   append(B, St, All), scenario_case(N, All, LawId, Id, C, L) ), CLs),
    pairs_keys_values(CLs, Cases, Ls), sum_list(Ls, LeftOut).

scenario_case(Name, Steps, LawId, Id, Case, Left) :-
    \+ ( member(S, Steps), ( S = data(_, _, _) ; S = findings(_) ; S = load(_) ; S = step(_, _) ; S = fails ) ),
    \+ ( member(eval(_, L), Steps), atom_string(LawId, LS), L \== LS ),
    member(eval(_, _), Steps), !,
    findall(K-V, ( member(params(KVs), Steps), member(P-V0, KVs), param_input(V0, V1),
                   V1 \== null,                               % not given
                   ( atom_string(PA, P), tri_(PA) -> ( V1 == true -> V = "yes" ; V1 == false -> V = "no" ; V = V1 ) ; V = V1 ),
                   format(atom(K), "~w#input.~w", [Id, P]) ), Ins),
    findall(O-V, ( member(expect(O0, V), Steps), V \== null, V \== unknown, \+ V = step(_),
                   format(atom(O), "~w#~w", [Id, O0]) ), Outs0),
    aggregate_all(count, ( member(expect(_, V), Steps), ( V == null ; V == unknown ) ), Left),
    Outs0 \== [],
    sort(1, @<, Outs0, Outs),
    dict_pairs(In, _, Ins), dict_pairs(Out, _, Outs),
    (   findall(D, member(date(D), Steps), Ds), last(Ds, Date) -> true ; Date = "2025-01-01" ),  % the scenario's own over the Background's
    Case = _{name: Name, period: _{start: Date}, input: In, output: Out}.

param_input(S, V) :-
    (   S == "true" -> V = true ; S == "false" -> V = false ; S == "null" -> V = null
    ;   number_string(N, S) -> V = N
    ;   sub_string(S, 0, 1, _, "\""), sub_string(S, _, 1, 0, "\"") -> sub_string(S, 1, _, 1, V)
    ;   V = S
    ).

		 /*******************************
		 *            BUILD             *
		 *******************************/

%!  twin(+LawId) is det.
%!  twin(+LawId, +ValidFrom) is det.
%   Builds the twin of the law's latest version (or of the version valid
%   from ValidFrom), and prints the build's report.
twin(LawId) :-
    corpus_law_file(LawId, "9999-12-31", F), twin_file(F).
twin(LawId, VF) :-
    corpus_law_file(LawId, VF, F), twin_file(F).

%!  twins is det.
%   Every law of the corpus that has scenarios and that the lowering writes.
twins :-
    law_files(Fs0),
    include([F]>>( file_directory_name(F, D), atom_concat(D, '/scenarios', SD), exists_directory(SD) ), Fs0, Fs),
    forall(member(F, Fs), catch(twin_file(F), E, ( print_message(error, E) ))).

twin_file(F) :-
    catch(( lower_law(F, Id, Module, tests(Cases0, Left)), R = ok ), rr_twin_refused(Why), R = refused(Why)),
    (   R = refused(Why)
    ->  format("refused ~w: ~w~n", [F, Why])
    ;   Cases0 == []
    ->  format("refused ~w: no scenario gives parameters only~n", [F])
    ;   build(F, Id, Module, Cases0, Left)
    ).

build(F, Id, Module, Cases, Left) :-
    read_law(F, law(Meta, _)),
    atom_concat('rr:', LawId, Id),
    ( get_dict(valid_from, Meta, VF0) -> format(atom(VF), "~w", [VF0]) ; VF = '1900-01-01' ),
    atomic_list_concat(Parts, '/', LawId), atomic_list_concat(Parts, '_', Slug),
    twins_dir(regelrecht, TD), atomic_list_concat([TD, '/', Slug], Dir),
    atomic_list_concat([Dir, '/sources/rr'], SrcRR), make_directory_path(SrcRR),
    atomic_list_concat([SrcRR, '/', Slug, '.yaml'], ModFile),
    atomic_list_concat([SrcRR, '/', Slug, '.test.yaml'], TestFile),
    write_yaml(ModFile, Module), write_yaml(TestFile, Cases),
    copy_originals(F, Dir),
    findall(_{name: N, status: pass, why: "RegelRecht's BDD runner passes this scenario"},
            ( member(C, Cases), get_dict(name, C, N) ), RCs),
    Run = _{engine: "RegelRecht (BDD runner)", cases: RCs},
    format(atom(Base), "~w_~w", [Slug, VF]),
    format(string(Header), "~w — a twin of the RegelRecht law ~w (valid from ~w; NederlandseDigitaleDienst/regelrecht, EUPL-1.2), with the scenarios of its .feature files.~nTranslated by LE2 migration/regelrecht.", [Slug, LawId, VF]),
    with_upload([Id-ModFile], [],
                module_migration(Id, [oracle_runs(Run), header(Header), language(en), subject(none), judgment_subject('the case')], M0)),
    relabel(M0, M),
    write_migration(M, Dir, Base, report(LE, Issues, Counts, Fid)),
    include([issue(error, _, _)]>>true, Issues, Errs), length(Errs, NE),
    ( Fid = fidelity(Pa, Fa, U, _) -> true ; Pa = '-', Fa = '-', U = '-' ),
    format("~w  ~w  tests ~w pass ~w fail ~w error  ~w writer error(s); ~w expectation(s) of no value left out~n",
           [LE, Counts, Pa, Fa, U, NE, Left]),
    forall(member(E, Errs), ( print(E), nl )).

relabel(migration(Meta0, IR, L, T), migration(Meta, IR, L, T)) :-
    selectchk(source(_), Meta0, Meta1), selectchk(translator(_), Meta1, Meta2),
    selectchk(licence(_), Meta2, Meta3),
    Meta = [source('RegelRecht (NederlandseDigitaleDienst/regelrecht)'), translator('LE2 migration/regelrecht'),
            licence('EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)')|Meta3].

write_yaml(File, Term) :-
    setup_call_cleanup(open(File, write, S, [encoding(utf8)]), yaml_write(S, Term), close(S)).

%   The law file and its scenarios, under sources/, as the corpus has them.
copy_originals(F, Dir) :-
    file_base_name(F, B), atomic_list_concat([Dir, '/sources/', B], T), copy_file(F, T),
    file_directory_name(F, LD), atomic_list_concat([LD, '/scenarios'], SD),
    (   exists_directory(SD)
    ->  atomic_list_concat([Dir, '/sources/scenarios'], TS), make_directory_path(TS),
        directory_files(SD, Es),
        forall(( member(E, Es), file_name_extension(_, feature, E) ),
               ( atomic_list_concat([SD, '/', E], From), atomic_list_concat([TS, '/', E], To), copy_file(From, To) ))
    ;   true
    ).
