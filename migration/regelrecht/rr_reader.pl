/** <module> RegelRecht law files (YAML) -> an intermediate representation

    Reads one law file of RegelRecht (NederlandseDigitaleDienst/regelrecht,
    schema v0.5.x to v0.8.x; the version is the one the file's `$schema`
    names) into a term that the twin writer and the census use:

        law(Meta, Articles)
          Meta     = dict: id, schema, layer, valid_from, name, bwb_id, url
          Articles = [article(Number, Text, MR)]
          MR       = none
                   | mr{definitions, open_terms, implements, parameters,
                        inputs, outputs, actions, untranslatables, produces,
                        residue}

    An action is action(Output, Expr, LegalBasis). An expression is
        lit(V)                 a number, a string, true, false or null
        ref(Name)              `$name`
        op(Op, Args)           arithmetic, logic, comparison, list operations
        cmp(Op, Subject, Value) a comparison written with subject/value
        if(Cases, Default)     Cases = [When-Then]
        foreach(Over, As, Body, Combine)   Body = filtered(Filter, B) when it has a filter
        date_diff(From, To, Unit), date_op(Op, Dict)
        other(Op, Dict)        an operation the reader keeps whole (residue)

    The parts of a file the first pass does not translate (`procedure`,
    `projection`, `hooks`, unknown keys) go to `residue`, by name.
*/
:- module(rr_reader, [read_law/2, law_files/1, op_census/2, law_valid_from/3]).

:- use_module(library(yaml)).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(filesex)).
:- use_module(corpus).

%!  read_law(+File, -Law) is det.
read_law(File, law(Meta, Articles)) :-
    yaml_read(File, D),
    meta(D, Meta),
    (   get_dict(articles, D, As), is_list(As) -> true ; As = [] ),
    maplist(article, As, Articles).

meta(D, Meta) :-
    findall(Y-V,
            ( member(K-Y, ['$id'-id, '$schema'-schema, regulatory_layer-layer,
                           valid_from-valid_from, name-name, bwb_id-bwb_id, url-url]),
              get_dict(K, D, V) ),
            Pairs),
    dict_pairs(Meta0, meta, Pairs),
    (   get_dict(schema, Meta0, S)
    ->  schema_version(S, Ver), put_dict(schema_version, Meta0, Ver, Meta)
    ;   Meta = Meta0
    ).

schema_version(S, Ver) :-
    atom_string(S, Str),
    (   sub_string(Str, B, _, _, "schema-v"),
        B1 is B + 8,
        sub_string(Str, B1, _, 0, Rest),
        split_string(Rest, "/", "", [Ver|_])
    ->  true
    ;   Ver = unknown
    ).

article(A, article(Number, Text, MR)) :-
    ( get_dict(number, A, N) -> term_string_atom(N, Number) ; Number = '?' ),
    ( get_dict(text, A, Text) -> true ; Text = "" ),
    (   get_dict(machine_readable, A, M), is_dict(M)
    ->  machine_readable(M, MR)
    ;   MR = none
    ).

term_string_atom(N, A) :- ( atom(N) -> A = N ; format(atom(A), '~w', [N]) ).

machine_readable(M, mr{definitions:Defs, open_terms:OTs, implements:Impl,
                       parameters:Params, inputs:Ins, outputs:Outs, actions:Acts,
                       untranslatables:Untr, produces:Prod, residue:Res}) :-
    ( get_dict(definitions, M, DD), is_dict(DD) -> dict_pairs(DD, _, Defs) ; Defs = [] ),
    list_key(open_terms, M, OTs),
    list_key(implements, M, Impl),
    list_key(untranslatables, M, Untr),
    ( get_dict(execution, M, E), is_dict(E) -> true ; E = _{} ),
    list_key(parameters, E, Params),
    list_key(input, E, Ins),
    list_key(output, E, Outs),
    list_key(actions, E, As),
    maplist(action, As, Acts),
    ( get_dict(produces, E, Prod) -> true ; Prod = none ),
    findall(K, ( get_dict(K, M, _),
                 \+ memberchk(K, [definitions, open_terms, implements, untranslatables,
                                  execution, requires, competent_authority, endpoint]) ),
            Res0),
    findall(K, ( get_dict(K, E, _),
                 \+ memberchk(K, [parameters, input, output, actions, produces]) ),
            Res1),
    append(Res0, Res1, Res).

list_key(K, D, L) :- ( get_dict(K, D, L0), is_list(L0) -> L = L0 ; L = [] ).

action(A, action(Out, Expr, LB)) :-
    ( get_dict(output, A, Out) -> true ; Out = '?' ),
    (   get_dict(operation, A, _) -> expr(A, Expr)       % (an operation on the action itself: `operation: ROUND, value: …`)
    ;   get_dict(value, A, V) -> expr(V, Expr)
    ;   Expr = lit(null)
    ),
    ( get_dict(legal_basis, A, LB) -> true ; LB = none ).

%!  expr(+YAML, -Expr) is det.
expr(V, ref(Name)) :-
    ( string(V) ; atom(V) ), atom_string(A, V), sub_atom(A, 0, 1, _, '$'), !,
    sub_atom(A, 1, _, 0, Name).
expr(V, lit(V)) :- \+ is_dict(V), \+ is_list(V), !.
expr(L, op('LIST', Es)) :- is_list(L), !, maplist(expr, L, Es).
expr(D, E) :-
    get_dict(operation, D, Op0), atom_string(Op, Op0), !,
    op_expr(Op, D, E).
expr(D, other(dict, D)).

op_expr('IF', D, if(Cases, Default)) :- !,
    list_key(cases, D, Cs),
    maplist(case, Cs, Cases),
    ( get_dict(default, D, Df) -> expr(Df, Default) ; Default = lit(null) ).
op_expr(Op, D, cmp(Op, S, V)) :-
    get_dict(subject, D, S0), !,
    expr(S0, S),
    ( get_dict(value, D, V0) -> expr(V0, V) ; get_dict(values, D, V0) -> expr(V0, V) ; V = lit(null) ).
op_expr('FOREACH', D, foreach(Over, As, Body, Combine)) :- !,
    ( get_dict(collection, D, C0) -> expr(C0, Over) ; get_dict(over, D, C0) -> expr(C0, Over) ; Over = lit(null) ),
    ( get_dict(as, D, As) -> true ; As = noas(item) ),     % (no `as`: the member's fields are bare names too, RFC-049)
    ( get_dict(value, D, B0) -> expr(B0, Body0) ; get_dict(body, D, B0) -> expr(B0, Body0) ; Body0 = lit(null) ),
    (   get_dict(filter, D, F0) -> expr(F0, Fl), Body = filtered(Fl, Body0)     % only the members the filter keeps
    ;   Body = Body0
    ),
    ( get_dict(combine, D, Combine) -> true ; Combine = none ).
op_expr('DATE_DIFF', D, date_diff(F, T, U)) :- !,
    ( get_dict(from, D, F0) -> expr(F0, F) ; F = lit(null) ),
    ( get_dict(to, D, T0) -> expr(T0, T) ; T = lit(null) ),
    ( get_dict(in, D, U) -> true ; U = days ).
%   ROUND, CEIL and FLOOR keep their precision (RFC-023: decimals in the
%   value's own unit; negative: to tens, hundreds, ...) as a second operand.
op_expr(Op, D, op(Op, [E, lit(P)])) :-
    memberchk(Op, ['ROUND', 'CEIL', 'FLOOR']),
    get_dict(precision, D, P), integer(P), P =\= 0,
    get_dict(value, D, V), !,
    expr(V, E).
op_expr(Op, D, op(Op, Es)) :-
    (   get_dict(values, D, Vs), is_list(Vs) -> true
    ;   get_dict(conditions, D, Vs), is_list(Vs) -> true
    ;   get_dict(value, D, V) -> Vs = [V]
    ), !,
    maplist(expr, Vs, Es).
op_expr(Op, D, other(Op, D)).

case(C, When-Then) :-
    ( get_dict(when, C, W) -> expr(W, When) ; When = lit(true) ),
    ( get_dict(then, C, T) -> expr(T, Then) ; Then = lit(null) ).

%!  law_files(-Files) is det.
%   Every law file of the pinned corpus (the folders of law_dirs/1),
%   leaving out scenario folders.
law_files(Files) :-
    corpus_dir(Root),
    law_dirs(Dirs),
    findall(F, ( member(D, Dirs),
                 atomic_list_concat([Root, '/', D], Dir),
                 exists_directory(Dir),
                 directory_member(Dir, F, [recursive(true), extensions([yaml])]),
                 \+ sub_atom(F, _, _, _, '/scenarios/') ),
            Files0),
    sort(Files0, Files).

%!  op_census(+Files, -Report) is det.
%   Reads each file; Report = census(Read, Failed, OpCounts, ResidueCounts).
op_census(Files, census(Read, Failed, Ops, Res)) :-
    foldl(census_file, Files, c([], [], [], []), c(R0, F0, O0, S0)),
    length(R0, Read), reverse(F0, Failed),
    msort(O0, O1), clumped(O1, Ops),
    msort(S0, S1), clumped(S1, Res).

census_file(F, c(R, Fl, O, S), c(R1, Fl1, O1, S1)) :-
    (   catch(read_law(F, law(_, Arts)), E, (print_message(warning, E), fail))
    ->  R1 = [F|R], Fl1 = Fl,
        findall(Op, ( member(article(_, _, MR), Arts), MR \== none,
                      member(action(_, X, _), MR.actions), sub_op(X, Op) ), Ops),
        findall(K, ( member(article(_, _, MR), Arts), MR \== none,
                     member(K, MR.residue) ), Ks),
        append(Ops, O, O1), append(Ks, S, S1)
    ;   R1 = R, Fl1 = [F|Fl], O1 = O, S1 = S
    ).

sub_op(if(Cs, D), Op) :- ( Op = 'IF' ; member(W-T, Cs), ( sub_op(W, Op) ; sub_op(T, Op) ) ; sub_op(D, Op) ).
sub_op(op(O, Es), Op) :- ( Op = O ; member(E, Es), sub_op(E, Op) ).
sub_op(cmp(O, S, V), Op) :- ( Op = O ; sub_op(S, Op) ; sub_op(V, Op) ).
sub_op(foreach(O, _, B, _), Op) :- ( Op = 'FOREACH' ; sub_op(O, Op) ; sub_op(B, Op) ).
sub_op(filtered(F, B), Op) :- ( sub_op(F, Op) ; sub_op(B, Op) ).
sub_op(date_diff(F, T, _), Op) :- ( Op = 'DATE_DIFF' ; sub_op(F, Op) ; sub_op(T, Op) ).
sub_op(other(O, _), Op) :- O \== dict, atom_concat('kept:', O, Op).

%!  law_valid_from(+File, +Meta, -VF:string) is det.
%   The law's `valid_from`; when the file has none, the date its name ends
%   with (the central corpus names a version by its date,
%   `wet/zorgverzekeringswet/2025-01-01.yaml`, as RegelRecht's loader reads
%   it); else "1900-01-01".
law_valid_from(F, Meta, VF) :-
    (   get_dict(valid_from, Meta, VF0) -> format(string(VF), "~w", [VF0])
    ;   file_base_name(F, B), file_name_extension(Base, _, B), atom_length(Base, L), L >= 10,
        L0 is L - 10, sub_atom(Base, L0, 10, 0, D), atom_string(D, DS),
        split_string(DS, "-", "", [Y, M, Dd]), maplist([X]>>number_string(_, X), [Y, M, Dd]),
        string_length(Y, 4)
    ->  VF = DS
    ;   VF = "1900-01-01"
    ).
