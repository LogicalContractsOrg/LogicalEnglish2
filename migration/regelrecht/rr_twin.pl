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

:- thread_local presence_/1, field_input_/3, cited_file_/1, overr_/2, module_name_/1, gname_/3, alias_/3, kind_/2, dtype_/2, tri_/1, list_def_/3, input_of_/2.

%   The state of one lowering, over the law and the laws it cites:
%     gname_(Law, Name, Global)  a name of Law (a parameter, a data input, a
%                                definition, an output) in the module;
%     alias_(Law, Name, Global)  an input of Law read as another name: an
%                                output (of Law or of a cited law), a
%                                parameter the citing law passes, or
%                                period_start (`$referencedate`);
%     kind_(Global, Kind)        input | definition | output;
%     dtype_(Global, Type), tri_(Global) (a yes-or-no of three values);
%     list_def_(Law, Name, Values); input_of_(Law, Name) (a parameter or a
%     data input of Law, declared unless aliased).

%!  lower_law(+LawFile, -Id, -Module, -Tests) is det.
%   Module: the RuleSpec module dict of the law and every law it cites
%   (`source: regulation`), at the main law's date; Tests: the test cases
%   (dicts) and the count of expectations left out, tests(Cases, LeftOut).
%   Throws rr_twin_refused(Reason) for a law the lowering cannot write.
lower_law(LawFile, Id, Module, tests(Cases, LeftOut)) :-
    read_law(LawFile, law(Meta, _)),
    get_dict(id, Meta, LawId0), atom_string(LawId, LawId0),
    atom_concat('rr:', LawId, Id),
    ( get_dict(valid_from, Meta, VF0) -> format(string(VF), "~w", [VF0]) ; VF = "1900-01-01" ),
    ( get_dict(name, Meta, Nm0), \+ sub_atom(Nm0, 0, 1, _, '#') -> format(string(Title), "~w", [Nm0]) ; format(string(Title), "~w", [LawId]) ),
    retractall(gname_(_, _, _)), retractall(alias_(_, _, _)), retractall(kind_(_, _)), retractall(dtype_(_, _)),
    retractall(tri_(_)), retractall(list_def_(_, _, _)), retractall(input_of_(_, _)), retractall(module_name_(_)), retractall(overr_(_, _)), retractall(cited_file_(_)), retractall(field_input_(_, _, _)), retractall(presence_(_)),
    closure([LawId-LawFile], VF, [], Laws),
    (   member(law(LawId, _, _, AMRs0), Laws), AMRs0 == [] -> throw(rr_twin_refused("no article has machine_readable")) ; true ),
    forall(( member(law(L, F, _, _), Laws), L \== LawId ), assertz(cited_file_(F))),
    forall(member(L, Laws), law_names(L)),
    forall(member(L, Laws), law_aliases(L)),
    forall(member(L, Laws), law_tri(L)),
    needed(Laws, LawId, Needed, Read),
    findall(R, ( member(law(L, _, LVF, AMRs), Laws), law_actions(AMRs, Acts), member(A-Out-E, Acts),
                 atom_string(OA, Out), gname_(L, OA, G), memberchk(G, Needed),
                 out_rule(L, A, Out, E, LVF, R) ), Derived),
    findall(R, ( input_of_(L, N), \+ alias_(L, N, _), gname_(L, N, G), memberchk(G, Read), dtype_(G, T), T \= bad(_),
                 R0 = _{name: G, kind: input, dtype: T}, R = G-R0 ), IRs0),
    findall(G-_{name: G, kind: input, dtype: T}, field_input_(G, _, T), FRs),      % fields of records the rules read
    append(IRs0, FRs, IRs1),
    sort(1, @<, IRs1, IRs), pairs_values(IRs, Inputs),
    findall(R, ( member(law(L, _, LVF, AMRs), Laws), member(A-MR, AMRs), member(N0-V0, MR.definitions),
                 atom_string(N, N0), ( is_dict(V0), get_dict(value, V0, V) -> true ; V = V0 ), \+ is_list(V),
                 gname_(L, N, G), memberchk(G, Read), formula(lit(V), F), def_dtype(V, T),
                 rule_dict(G, T, A, L, LVF, F, R) ), Defs),
    append([Inputs, Defs, Derived], Rules),
    forall(( member(R, Rules), get_dict(name, R, RN) ), assertz(module_name_(RN))),
    Module = _{format: "rulespec/v1",
               module: _{title: Title, summary: "A RegelRecht law and the laws it cites, lowered for the twin builder (migration/regelrecht/rr_twin.pl)."},
               rules: Rules},
    findall(L, member(law(L, _, _, _), Laws), LawIds),
    law_tests(LawFile, LawId, LawIds, Id, Cases, LeftOut).

%   closure(+Queue, +Date, +Seen, -Laws): the law and the laws its inputs
%   cite, each the version in force at Date (or its latest one).
closure([], _, Acc, Laws) :- reverse(Acc, Laws).
closure([L-F|Q], Date, Acc, Laws) :-
    (   memberchk(law(L, _, _, _), Acc) -> closure(Q, Date, Acc, Laws)
    ;   read_law(F, law(Meta, Arts)),
        ( get_dict(valid_from, Meta, VF0) -> format(string(VF), "~w", [VF0]) ; VF = "1900-01-01" ),
        findall(A-MR, ( member(article(A, _, MR), Arts), MR \== none ), AMRs),
        findall(R-RF, ( member(_-MR, AMRs), member(I, MR.inputs), get_dict(source, I, S), is_dict(S),
                        get_dict(regulation, S, R0), R0 \== null, atom_string(R, R0),
                        cited_file(R, Date, RF) ), Cited),
        append(Q, Cited, Q1),
        closure(Q1, Date, [law(L, F, VF, AMRs)|Acc], Laws)
    ).

cited_file(R, Date, F) :-
    (   corpus_law_file(R, Date, F) -> true
    ;   corpus_law_file(R, "9999-12-31", F) -> true
    ;   format(string(M), "a cited law that is not in the corpus (~w)", [R]), throw(rr_twin_refused(M))
    ).

%   needed(+Laws, +Main, -Outputs, -Read): the outputs to write (every
%   output of the main law, and those of a cited law that a written rule
%   reads, at any depth) and every name those rules read.
needed(Laws, Main, Outs, Read) :-
    findall(L-OA-E, ( member(law(L, _, _, AMRs), Laws), law_actions(AMRs, Acts), member(_-O-E, Acts), atom_string(OA, O) ), LOEs),
    findall(G, ( member(Main-O-_, LOEs), gname_(Main, O, G) ), Start),
    need(Start, LOEs, [], Outs, [], Read).

need([], _, Outs, Outs, Read, Read).
need([G|Gs], LOEs, Done, Outs, Read0, Read) :-
    (   memberchk(G, Done) -> need(Gs, LOEs, Done, Outs, Read0, Read)
    ;   findall(R, ( member(L-O-E, LOEs), gname_(L, O, G), expr_ref(E, N), resolve(L, N, R) ), Rs0),
        sort(Rs0, Rs),
        findall(R, ( member(R, Rs), kind_(R, output) ), More),
        append(Gs, More, Gs1), append(Read0, [G|Rs], Read1),
        need(Gs1, LOEs, [G|Done], Outs, Read1, Read)
    ).

%   A name an expression reads: `ref(N)`, or a `$n` inside an operation the
%   reader kept whole (AGE, DATE_ADD).
expr_ref(E, N) :- sub_term(ref(N0), E), atom_string(N, N0).
expr_ref(E, N) :- sub_term(other(_, D), E), is_dict(D), dict_pairs(D, _, Ps), member(_-V, Ps),
    ( string(V) ; atom(V) ), atom_string(VA, V), sub_atom(VA, 0, 1, _, '$'), sub_atom(VA, 1, _, 0, N).

law_actions(AMRs, Acts) :-
    findall(A-Out-E, ( member(A-MR, AMRs), member(action(Out, E, _), MR.actions) ), Acts0),
    findall(A-Out-E, ( member(A-MR, AMRs), member(OT, MR.open_terms), get_dict(default, OT, Df),
                       get_dict(actions, Df, DAs), member(DA, DAs),
                       rr_reader:action(DA, action(Out, E, _)) ), Defaults),
    append(Acts0, Defaults, Acts).

%   The names of a law. A parameter or a data input is one fact of the case
%   whatever law asks for it: the same name in two laws is one input. A
%   definition or an output whose name another law has taken gets the law's
%   name in front.
law_names(law(L, _, _, AMRs)) :-
    law_actions(AMRs, Acts0),
    findall(O, ( member(_-O0-_, Acts0), atom_string(O, O0) ), Outs),
    %  a parameter of the name of an output of the same law: a value the case
    %  may give in place of the rule (the twin builder's `overridable`)
    forall(( member(_-MR, AMRs), member(P, MR.parameters), get_dict(name, P, PN0), atom_string(PN, PN0) ),
           (   memberchk(PN, Outs) -> assertz(overr_(L, PN)) ; input_name(L, P) )),
    forall(( member(_-MR, AMRs), member(I, MR.inputs), data_source(I) ), input_name(L, I)),
    forall(( member(_-MR, AMRs), member(N0-V0, MR.definitions) ),
           (   ( is_dict(V0), get_dict(value, V0, V) -> true ; V = V0 ), atom_string(N, N0),
               ( is_list(V) -> assertz(list_def_(L, N, V)) ; own_name(L, N, definition, _) ) )),
    law_actions(AMRs, Acts),
    forall(member(_-Out0-_, Acts), ( atom_string(Out, Out0), own_name(L, Out, output, _) )),
    forall(( member(_-MR, AMRs), member(O, MR.outputs), get_dict(name, O, N0), atom_string(N, N0), gname_(L, N, G) ),
           ( catch(param_dtype(O, T), _, fail) -> retractall(dtype_(G, _)), assertz(dtype_(G, T)) ; true )).

data_source(I) :-
    \+ ( get_dict(source, I, S), is_dict(S), ( get_dict(regulation, S, R), R \== null ; get_dict(output, S, _) ) ).

%   (A name in the module is in lower case: LE reads a word in capitals as
%   a variable, so `PERCENTAGE_CATEGORIE_1` would be no constant.)
input_name(L, P) :-
    get_dict(name, P, N0), atom_string(N, N0), downcase_atom(N, G),
    (   gname_(L, N, _) -> true
    ;   assertz(gname_(L, N, G)), assertz(input_of_(L, N)),
        (   kind_(G, input) -> true
        ;   kind_(G, _) -> format(string(M), "~w is an input of ~w and a value another law computes", [N, L]), throw(rr_twin_refused(M))
        ;   assertz(kind_(G, input)),
            catch(param_dtype(P, T), rr_twin_refused(Why), T = bad(Why)),   % refused only when a rule reads it
            assertz(dtype_(G, T))
        )
    ).

own_name(L, N, K, G) :-
    downcase_atom(N, G0),
    (   gname_(L, N, G) -> true
    ;   kind_(G0, _)
    ->  atomic_list_concat(Ps, '/', L), atomic_list_concat(Ps, '_', Slug),
        format(atom(G1), "~w_~w", [Slug, G0]),
        (   kind_(G1, _) -> format(atom(G), "~w_~w", [G1, K]) ; G = G1 ),     % (DUUR_MAANDEN and duur_maanden)
        assertz(gname_(L, N, G)), assertz(kind_(G, K))
    ;   G = G0, assertz(gname_(L, N, G)), assertz(kind_(G, K))
    ).

%   The inputs of a law read as other names: an output of the law, an
%   output of a cited law; and the parameters a citing law passes to it.
law_aliases(law(L, _, _, AMRs)) :-
    forall(( member(_-MR, AMRs), member(I, MR.inputs), get_dict(source, I, S), is_dict(S) ),
           input_alias(L, I, S)).

input_alias(L, I, S) :-
    get_dict(name, I, N0), atom_string(N, N0),
    (   get_dict(regulation, S, R0), R0 \== null
    ->  atom_string(R, R0), get_dict(output, S, O0), atom_string(O, O0),
        (   gname_(R, O, G) -> set_alias(L, N, G)
        ;   format(string(M), "~w reads ~w, which ~w does not compute", [L, O, R]), throw(rr_twin_refused(M))
        ),
        (   get_dict(parameters, S, PD), is_dict(PD)
        ->  forall(get_dict(P, PD, X), pass_parameter(L, R, P, X))
        ;   true
        )
    ;   get_dict(output, S, O0)
    ->  atom_string(O, O0), ( O == N -> true ; gname_(L, O, G) -> set_alias(L, N, G) ; true )
    ;   true                                    % a data source: an input (law_names/1)
    ).

set_alias(L, N, G) :- ( alias_(L, N, _) -> true ; assertz(alias_(L, N, G)) ).

%   A parameter P of the cited law R takes what the citing law L passes: a
%   name of L, or `$referencedate`, the calculation date.
pass_parameter(L, R, P0, X0) :-
    atom_string(P, P0),
    (   ( string(X0) ; atom(X0) ), atom_string(XA, X0), sub_atom(XA, 0, 1, _, '$')
    ->  sub_atom(XA, 1, _, 0, X),
        (   X == referencedate -> G = period_start
        ;   alias_(L, X, G) -> true
        ;   gname_(L, X, G) -> true
        ;   G = none
        ),
        ( G == none -> true ; G == P -> true ; set_alias(R, P, G) )
    ;   true                                    % a constant passed: not read yet
    ).

%   A yes-or-no input the law tests for absence has three values: a text,
%   "yes" or "no" (the twin builder's yes-or-no is stated when true).
law_tri(law(L, _, _, AMRs)) :-
    forall(( law_actions(AMRs, Acts), member(_-_-E, Acts), sub_term(cmp(Op, ref(N0), lit(null)), E),
             memberchk(Op, ['EQUALS', 'NOT_EQUALS']), atom_string(N, N0),
             resolve(L, N, G), kind_(G, input), dtype_(G, "Judgment"), \+ tri_(G) ),
           ( assertz(tri_(G)), retractall(dtype_(G, _)), assertz(dtype_(G, "Text")) )).

%   resolve(+Law, +Name, -Global): what a `$name` of Law reads.
resolve(L, N, G) :-
    (   alias_(L, N, G) -> true
    ;   gname_(L, N, G) -> true
    ;   N == referencedate -> G = period_start
    ).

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

out_rule(L, A, Out0, E, VF, R) :-
    atom_string(Out, Out0), gname_(L, Out, G),
    b_setval(rr_law, L),
    %  a field of a record read as the output's value has the output's type
    ( dtype_(G, OT0), OT0 \= bad(_), OT0 \== "Judgment" -> b_setval(rr_field_type, OT0) ; b_setval(rr_field_type, none) ),
    (   catch(formula(E, F), rr_twin_unsupported(Why), ( format(string(M), "~w: ~w", [G, Why]), throw(rr_twin_refused(M)) ))
    ->  true
    ;   format(string(M), "~w: the expression could not be written", [G]), throw(rr_twin_refused(M))
    ),
    ( dtype_(G, T) -> true ; T = "Decimal" ),
    rule_dict(G, T, A, L, VF, F, R).

rule_dict(N, T, A, LawId, VF, F, R) :-
    format(string(Src), "~w, article ~w", [LawId, A]),
    R0 = _{name: N, kind: derived, dtype: T, source: Src, versions: [_{effective_from: VF, formula: F}]},
    (   gname_(LawId, O, N), overr_(LawId, O) -> R = R0.put(overridable, true) ; R = R0 ).

%!  formula(+Expr, -Text) is det.
%   A RegelRecht expression as a RuleSpec formula; throws
%   rr_twin_unsupported(Why).
formula(E, T) :- f(E, T0), atom_string(T0, T).

f(lit(null), _) :- !, throw(rr_twin_unsupported("a null value outside an IF")).
f(lit(V), T) :- !, lit_text(V, T).
f(ref(N0), T) :- ref_name(N0, G), tri_(G), !, format(atom(T), "(~w == \"yes\")", [G]).
f(ref(N0), T) :- !, ref_name(N0, T).
f(if(Cases, Default), T) :- !, if_text(Cases, Default, T).
f(cmp('EQUALS', ref(N), lit(null)), T) :- !, presence_name(N, TN), format(atom(T), "absent(~w)", [TN]).
f(cmp('NOT_EQUALS', ref(N), lit(null)), T) :- !, presence_name(N, TN), format(atom(T), "(not absent(~w))", [TN]).
f(cmp(Op, S, lit(null)), _) :- memberchk(Op, ['EQUALS', 'NOT_EQUALS']), !,
    format(string(M), "an absence test of ~w", [S]), throw(rr_twin_unsupported(M)).
f(cmp(Op, ref(N0), lit(B)), T) :-                       % a yes-or-no of three values
    memberchk(B, [true, false]), ref_name(N0, G), tri_(G), cmp_op(Op, O), !,
    ( B == true -> V = yes ; V = no ), format(atom(T), "(~w ~w \"~w\")", [G, O, V]).
f(cmp('IN', S, op('LIST', Vs)), T) :- !,
    f(S, TS), maplist(eq_text(TS), Vs, Xs),
    atomic_list_concat(Xs, ' or ', J), format(atom(T), "(~w)", [J]).
f(cmp(Op, S, ref(D0)), T) :- memberchk(Op, ['IN', 'NOT_IN']), atom_string(D, D0), b_getval(rr_law, L), list_def_(L, D, Vs), !,
    maplist([V, lit(V)]>>true, Vs, Ls), f(cmp(Op, S, op('LIST', Ls)), T).
f(cmp('NOT_IN', S, L), T) :- !, f(cmp('IN', S, L), T0), format(atom(T), "(not ~w)", [T0]).
f(cmp(Op, S, V), T) :- !,
    (   cmp_op(Op, O) -> true ; format(string(M), "the comparison ~w", [Op]), throw(rr_twin_unsupported(M)) ),
    (   V = lit(X), number(X) -> FT = "Decimal" ; V = lit(X), format(string(XS), "~w", [X]), date_like(XS) -> FT = "Date" ; FT = none ),
    b_setval(rr_field_type, FT),                    % (the type of a record's field compared with it)
    f(S, TS), b_setval(rr_field_type, none), f(V, TV), format(atom(T), "(~w ~w ~w)", [TS, O, TV]).
f(op('NOT', [cmp('EQUALS', _, lit(null))]), true) :- !.        % a presence test
f(op('AND', Es), T) :- !, include([X]>>( X \= op('NOT', [cmp('EQUALS', _, lit(null))]) ), Es, Es1),
    ( Es1 == [] -> T = true ; maplist(f, Es1, Ts), atomic_list_concat(Ts, ' and ', J), format(atom(T), "(~w)", [J]) ).
f(op('OR', Es), T) :- !, maplist(f, Es, Ts), atomic_list_concat(Ts, ' or ', J), format(atom(T), "(~w)", [J]).
f(op('NOT', [E]), T) :- !, f(E, T0), format(atom(T), "(not ~w)", [T0]).
f(op(Op, Es), T) :- arith(Op, O), !,
    b_getval(rr_field_type, FT0), b_setval(rr_field_type, "Decimal"),     % (a field in arithmetic: a number)
    maplist(f, Es, Ts), b_setval(rr_field_type, FT0),
    atomic_list_concat(Ts, O, J), format(atom(T), "(~w)", [J]).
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
f(other('AGE', D), T) :- !,                         % whole years from the date of birth
    get_dict(date_of_birth, D, B0), get_dict(reference_date, D, R0),
    rr_reader:expr(B0, B), rr_reader:expr(R0, R), f(B, TB), f(R, TR),
    format(atom(T), "whole_years(~w, ~w)", [TB, TR]).
f(other('DATE_ADD', D), T) :- !,                    % months or years after a date
    get_dict(date, D, D0), rr_reader:expr(D0, DE), f(DE, TD),
    (   get_dict(months, D, M0) -> rr_reader:expr(M0, ME), f(ME, TM)
    ;   get_dict(years, D, Y0) -> rr_reader:expr(Y0, YE), f(YE, TY), format(atom(TM), "(~w * 12)", [TY])
    ;   throw(rr_twin_unsupported("DATE_ADD in days or weeks"))
    ),
    format(atom(T), "add_months(~w, ~w)", [TD, TM]).
f(op(Op, [E]), T) :- memberchk(Op-Fn, ['FLOOR'-floor, 'CEIL'-ceil, 'ABS'-abs]), !,
    f(E, TE), format(atom(T), "~w(~w)", [Fn, TE]).
f(E, _) :-
    ( E = op(Op, _) -> true ; E = other(Op, _) -> true ; functor(E, Op, _) ),
    format(string(M), "the operation ~w", [Op]), throw(rr_twin_unsupported(M)).

eq_text(TS, V, X) :- f(V, TV), format(atom(X), "~w == ~w", [TS, TV]).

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
    atom_string(N, N0), sub_atom(N, B, 1, A, '.'), !,                 % a field of a record
    sub_atom(N, 0, B, _, Base), sub_atom(N, _, A, 0, Field),
    (   Base == referencedate
    ->  (   Field == year -> T = 'year_of(period_start)'
        ;   memberchk(Field, [iso, date]) -> T = period_start
        ;   format(string(M), "the field ~w of the calculation date", [Field]), throw(rr_twin_unsupported(M))
        )
    ;   b_getval(rr_law, L), resolve(L, Base, G0), kind_(G0, input)
    ->  downcase_atom(Field, F), format(atom(T), "~w_~w", [G0, F]),
        (   field_input_(T, _, _) -> true
        ;   ( nb_current(rr_field_type, FT), FT \== none -> true ; FT = "Text" ),
            assertz(field_input_(T, G0-F, FT)), assertz(kind_(T, input))
        )
    ;   format(string(M), "a field of a name the law does not declare: $~w", [N]), throw(rr_twin_unsupported(M))
    ).
ref_name(N0, T) :-
    atom_string(N, N0), b_getval(rr_law, L),
    (   resolve(L, N, T) -> true
    ;   format(string(M), "a name the law does not declare: $~w", [N]), throw(rr_twin_unsupported(M))
    ),
    (   dtype_(T, bad(Why))
    ->  (   sub_string(Why, _, _, _, "object")       % a "record" read as one value: a code (wet_brp's partnerschap_type)
        ->  retractall(dtype_(T, _)), assertz(dtype_(T, "Text"))
        ;   format(string(M2), "~w: ~w", [T, Why]), throw(rr_twin_unsupported(M2))
        )
    ;   true
    ).

%   A name tested for absence: a record or a list that a rule only tests
%   for absence is a text, "present" when the case gives it.
presence_name(N0, T) :-
    atom_string(N, N0), b_getval(rr_law, L),
    (   \+ sub_atom(N, _, _, _, '.'), resolve(L, N, G), dtype_(G, bad(_))
    ->  retractall(dtype_(G, _)), assertz(dtype_(G, "Text")), assertz(presence_(G)), T = G
    ;   ref_name(N0, T)
    ).

%   An IF: its cases in order; a case whose value is null gives no value,
%   so the later cases are guarded by its negation; a null default: no else.
if_text(Cases, Default, T) :-
    if_cases(Cases, [], Parts),
    (   Parts == []
    ->  ( Default == lit(null) -> throw(rr_twin_unsupported("an IF with no value")) ; f(Default, T) )
    ;   Parts = [true-V1|_] -> T = V1                % a first case that always holds: its value
    ;   Parts = [C1-V1|Rest],
        format(atom(H), "if ~w: ~w", [C1, V1]),
        foldl([C-V, A0, A1]>>format(atom(A1), "~w elif ~w: ~w", [A0, C, V]), Rest, H, B),
        (   Default == lit(null) -> format(atom(T), "(~w)", [B])
        ;   f(Default, TD), format(atom(T), "(~w else: ~w)", [B, TD])
        )
    ).

if_cases([], _, []).
if_cases([W-Th|Cs], Guards, Parts) :-
    b_getval(rr_field_type, FT0), b_setval(rr_field_type, none), f(W, TW0), b_setval(rr_field_type, FT0),
    guarded(Guards, TW0, TW),
    (   Th == lit(null)
    ->  format(atom(G), "(not ~w)", [TW0]), if_cases(Cs, [G|Guards], Parts)
    ;   f(Th, TT), Parts = [TW-TT|Ps], if_cases(Cs, Guards, Ps)
    ).

guarded([], W, W) :- !.
guarded(Gs, W, T) :- reverse(Gs, Gs1), atomic_list_concat(Gs1, ' and ', G), format(atom(T), "(~w and ~w)", [G, W]).

%   The tests: each scenario of the law's .feature files that evaluates
%   the law or a law it cites, with parameters and data tables (the row
%   whose key is the case's, or the only row) as its inputs.
law_tests(LawFile, LawId, LawIds, Id, Cases, LeftOut) :-
    file_directory_name(LawFile, Dir),
    atomic_list_concat([Dir, '/scenarios'], SD),
    (   exists_directory(SD) -> directory_files(SD, Es) ; Es = [] ),
    findall(F, ( member(E, Es), file_name_extension(_, feature, E), atomic_list_concat([SD, '/', E], F) ), Fs0),
    sort(Fs0, Fs),
    findall(C-L, ( member(F, Fs), feature_file(F, feature(_, B, Scs)), member(scenario(N, _, St), Scs),
                   append(B, St, All), scenario_case(N, All, LawId, LawIds, Id, C, L) ), CLs),
    pairs_keys_values(CLs, Cases, Ls), sum_list(Ls, LeftOut).

scenario_case(Name, Steps, LawId, LawIds, Id, Case, Left) :-
    \+ ( member(S, Steps), ( S = findings(_) ; S = step(_, _) ; S = fails ) ),
    \+ ( member(load(L0), Steps), atom_string(L, L0), \+ memberchk(L, LawIds) ),
    \+ ( member(eval(_, L0), Steps), atom_string(L, L0), \+ memberchk(L, LawIds) ),
    member(eval(_, _), Steps), !,
    b_setval(rr_law, LawId),
    findall(P-V, ( member(params(KVs), Steps), member(P0-V0, KVs), atom_string(P, P0), param_input(V0, V) ), Ps),
    findall(P-V, ( member(data(_, Key, Recs), Steps), data_row(Recs, Key, Ps, Rec),
                   member(P0-V0, Rec), atom_string(P, P0), \+ memberchk(P-_, Ps), param_input(V0, V) ), Ds),
    append(Ps, Ds, All0),
    findall(FG-FV, ( member(P-V0, All0), json_cell(V0), catch(atom_json_dict(V0, JD, []), _, fail), is_dict(JD),
                     field_input_(FG, G0-F, _), declared_input(P, G0), get_dict(F, JD, FV) ), Fields),
    append(All0, Fields, All),
    findall(K-V, ( member(P-V10, All), V10 \== null,
                   ( field_input_(P, _, _) -> G = P ; declared_input(P, G) ), module_name_(G),
                   ( json_cell(V10) -> presence_(G), V1 = "present" ; V1 = V10 ),
                   ( tri_(G) -> ( V1 == true -> V = "yes" ; V1 == false -> V = "no" ; V = V1 ) ; V = V1 ),
                   format(atom(K), "~w#input.~w", [Id, G]) ), Ins0),
    sort(1, @<, Ins0, Ins),
    expects(Steps, LawId, Id, Outs0, Left),
    Outs0 \== [],
    sort(1, @<, Outs0, Outs),
    dict_pairs(In, _, Ins), dict_pairs(Out, _, Outs),
    (   findall(D, member(date(D), Steps), Dts), last(Dts, Date) -> true ; Date = "2025-01-01" ),  % the scenario's own over the Background's
    Case = _{name: Name, period: _{start: Date}, input: In, output: Out}.

%   An input the module declares: a parameter or data input of some law
%   that no citing law passes.
declared_input(P, G) :- input_of_(L, P), \+ alias_(L, P, _), gname_(L, P, G), !.
declared_input(P, G) :- overr_(L, P), gname_(L, P, G), !.          % the value given in place of its rule

json_cell(V) :- ( string(V) ; atom(V) ), ( sub_atom(V, 0, 1, _, '{') ; sub_atom(V, 0, 1, _, '[') ), !.

%   The row of a data table that is the case's: the one whose key the
%   parameters give, or the only one.
data_row(Recs, Key, Ps, Rec) :-
    atom_string(KA, Key),
    (   memberchk(KA-KV, Ps), member(Rec, Recs), member(K0-V0, Rec), atom_string(KA, K0),
        param_input(V0, KV) -> true
    ;   Recs = [Rec]
    ).

%   The expectations, each of the output of the law its `When` evaluates.
expects(Steps, LawId, Id, Outs, Left) :-
    foldl(expect_step(Id), Steps, LawId-([]-0), _-(Outs-Left)).

expect_step(_, eval(_, L0), _-Acc, L-Acc) :- !, atom_string(L, L0).
expect_step(Id, expect(O0, V), L-(Os-N), L-Acc) :- !,
    (   ( V == null ; V == unknown ) -> N1 is N + 1, Acc = Os-N1
    ;   V = step(_) -> Acc = Os-N
    ;   atom_string(O, O0), gname_(L, O, G), kind_(G, output), module_name_(G)
    ->  format(atom(K), "~w#~w", [Id, G]), Acc = [K-V|Os]-N
    ;   Acc = Os-N
    ).
expect_step(_, _, S, S).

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
    forall(cited_file_(CF),                             % the laws it cites, beside it
           ( file_directory_name(CF, CD), corpus_dir(Root), atom_concat(Root, Rel0, CD),
             atom_concat('/', Rel, Rel0), file_base_name(CF, CB),
             atomic_list_concat([Dir, '/sources/cited/', Rel], CTD), make_directory_path(CTD),
             atomic_list_concat([CTD, '/', CB], CTF), copy_file(CF, CTF) )),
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
