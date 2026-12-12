/** <module> File ▸ Export → RegelRecht (LE -> a RegelRecht law file and its scenarios)

    Phase 3d, step 3 (lpsPlus docs/migration/roadmap.md, §8 Phase 3d, revised
    8 December 2026). FIRST CUT, written on 8 December 2026 against one
    program (examples/migration/regelrecht/burgerlijk_wetboek_boek_5/
    erfgrens_2024-01-01.le, whose hand-written YAML this reproduces); see
    README.md "State" for what it does not do yet.

    What becomes what:
      - a template `the W of *a s* is *a v*` that rules conclude -> an output
        `w` (nullable: an LE value may be absent);
      - such a template that nothing concludes -> a parameter `w`; its type
        from the slot's noun (date, number, amount) or from the values the
        rules and scenarios give (yes/no -> boolean), else string;
      - the rules of one output, in program order -> one IF, a case per
        rule, `default: null`; an `otherwise` cascade (lowered by LE to
        `or(A, and(not(A'), B))`) -> one case per alternative, the guards
        dropped (IF is first-match);
      - a condition `the w of s is c` -> EQUALS $w c; `it is not the case
        that the w of s is X` (X new) -> EQUALS $w null; a value read into a
        variable -> $w where the variable is used, and NOT (EQUALS $w null)
        as the case's condition; comparisons (of numbers and of dates: LE reads
        `is after` as >) -> GREATER_THAN, ...; `X = E`
        -> the arithmetic of E; `X is after Y` (dates) -> GREATER_THAN of
        DATE_DIFF in days;
      - yes / no / unknown -> true / false / null;
      - each scenario -> a Gherkin scenario: its facts the parameters, each
        expected answer a `When I evaluate` and a `Then output`.

    Since the evening of 8 December also: a value with no subject (`the W is
    *a v*`) -> a parameter, or a `definitions` entry when the program states
    it as a fact; a sentence about one thing (`*a s* is W`, `the W of *a s*
    applies`) -> a boolean output (default false) or a boolean parameter
    (the scenarios give false when they do not state it); `or` -> OR; a
    negated test -> NOT; `the minimum/maximum of A and B is C` -> MIN/MAX;
    an intermediate `X = E`; the calculation date -> a date parameter and
    the scenario's `Given the calculation date`.

    Refused: templates of more than one subject or two places (relations,
    still to do: FOREACH over an array parameter),
    a rule whose conditions read another subject, aggregates, lists,
    anything the translation below does not know.

    export_regelrecht(+KB, +LawId, -Yaml, -Feature) is det, throws
    rr_export_refused(Reasons).
*/
:- module(rr_export, [export_regelrecht/4, export_file/3,
                      export_regelrecht/3, applies_regelrecht/1, check_regelrecht/3]).

:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module(library(json)).
:- use_module(library(yaml)).
:- use_module('../le2_paths', []).
:- use_module(le2(le_writer), []).
:- use_module(le2(le_kbs), []).

%!  export_file(+LeFile, +LawId, +OutBase) is det.
%   Writes OutBase.yaml and OutBase.feature.
export_file(LeFile, LawId, OutBase) :-
    export_file(LeFile, LawId, OutBase, []).

%!  export_file(+LeFile, +LawId, +OutBase, +Options) is det.
%   Options: law_meta(Dict), the law's `$id`, `valid_from`, `valid_to`,
%   `publication_date`, `regulatory_layer`, `bwb_id`, `url`, `name` and
%   `source` (its original law file, relative to the program); by default
%   the `% RegelRecht law: {...}` line of a twin's header (rr_twin.pl).
%   Without them, the law has `$id` LawId and no url (which RegelRecht's
%   schema asks for).
export_file(LeFile, LawId, OutBase, Options) :-
    read_file_to_string(LeFile, Text, []),
    (   memberchk(law_meta(M0), Options) -> true
    ;   header_meta(Text, M0) -> true
    ;   M0 = _{}
    ),
    file_directory_name(LeFile, Dir),
    set_law_meta(M0, Dir),
    le_kbs:load_text(Text, LeFile, KB),            % (its includes are relative to it)
    call_cleanup(export_regelrecht(KB, LawId, Yaml, Feature), retractall(meta_(_, _))),
    atom_concat(OutBase, '.yaml', Y), atom_concat(OutBase, '.feature', F),
    setup_call_cleanup(open(Y, write, S1, [encoding(utf8)]), write(S1, Yaml), close(S1)),
    setup_call_cleanup(open(F, write, S2, [encoding(utf8)]), write(S2, Feature), close(S2)).

%   header_meta(+Text, -Meta): the JSON of the `% RegelRecht law: ` line.
header_meta(Text, M) :-
    sub_string(Text, B, _, _, "% RegelRecht law: "), B1 is B + 18,
    sub_string(Text, B1, _, 0, Rest), ( sub_string(Rest, E, _, _, "\n") -> true ; string_length(Rest, E) ),
    sub_string(Rest, 0, E, _, J), catch(atom_json_dict(J, M, []), _, fail), !.

:- dynamic meta_/2, src_article_/3.
set_law_meta(M, Dir) :-
    retractall(meta_(_, _)), retractall(src_article_(_, _, _)),
    forall(get_dict(K, M, V), assertz(meta_(K, V))),
    (   get_dict(source, M, S), atomic_list_concat([Dir, '/', S], SF), exists_file(SF),
        catch(yaml_read(SF, Y), _, fail), get_dict(articles, Y, As), is_list(As)
    ->  forall(( member(A, As), is_dict(A), get_dict(number, A, N0) ),
               ( format(atom(N), "~w", [N0]),
                 ( get_dict(text, A, T0) -> format(string(T), "~w", [T0]) ; T = "" ),
                 ( get_dict(url, A, U0) -> format(string(U), "~w", [U0]) ; U = none ),
                 assertz(src_article_(N, T, U)) ))
    ;   true
    ).

export_regelrecht(KB, LawId0, Yaml, Feature) :-
    ( meta_('$id', MId) -> atom_string(LawId, MId) ; LawId = LawId0 ),     % (the law's own $id, when the twin says it)
    le_writer:kb_to_ir(KB, program(Header, Items0)),
    strip_version_guards(Items0, Items),
    %  (a template under `the functions are:` is one too)
    findall(F-T, ( member(template(F, T, _), Items) ; member(function(F, T, _), Items) ; member(function(F, T), Items) ), Templates),
    retractall(tmpl_(_, _)), forall(member(F-T, Templates), assertz(tmpl_(F, T))),
    retractall(lang_(_)), ( memberchk(language(L0), Header) -> assertz(lang_(L0)) ; assertz(lang_(en)) ),
    retractall(rr_query_(_)), forall(member(query(_, QG0), Items), assertz(rr_query_(QG0))),
    retractall(prog_states_(_)),
    forall(( ( member(fact(G, _), Items) ; member(rule(G, _, _), Items) ), functor(G, F, _) ), assertz(prog_states_(F))),
    retractall(kind_(_, _)),
    forall(( member(F-_, Templates), template_kind(F, Templates, K) ), assertz(kind_(F, K))),
    retractall(rel_orient_(_, _)),
    forall(( member(rule(H, B, _), Items), compound(H), arg(1, H, S), var(S), sub_term(A, B), nonvar(A),
             aggregate_goal(A, _, Goal, _, _), sub_term(R, Goal), compound(R), R =.. [F, X, _],
             kind_(F, relation), X == S, \+ rel_orient_(F, _) ),
           assertz(rel_orient_(F, first))),
    retractall(out_doc_(_, _)), retractall(doc_file_(_, _)), retractall(art_law_(_, _, _)), retractall(art_quote_(_, _)),
    forall(( member(rule(H, _, O), Items), functor(H, F, _), memberchk(provenance(Ps), O),
             memberchk(as_stated_in(Doc), Ps), rr_name(F, N) ),
           (   (   memberchk(at(Loc), Ps)
               ->  format(atom(Art0), "~w", [Loc]),          % the same locator in two documents: two articles
                   ( art_law_(Art0, Doc0, _), Doc0 \== Doc -> format(atom(Art), "~w, ~w", [Doc, Loc]) ; Art = Art0 )
               ;   format(atom(Art), "~w", [Doc])
               ),
               ( out_doc_(N, _) -> true ; assertz(out_doc_(N, Art)) ),
               ( art_law_(Art, _, _) -> true ; ( nonvar(Loc) -> L = Loc ; L = none ), assertz(art_law_(Art, Doc, L)) ),
               forall(( member(confer(Q), Ps), \+ art_quote_(Art, Q) ), assertz(art_quote_(Art, Q))) )),
    forall(member(fact(le_text_at(Doc, File), _), Items), ( atom_string(DA, Doc), assertz(doc_file_(DA, File)) )),
    retractall(dtable_(_, _, _, _)),
    forall(member(table(TN, TOpts, TCols, TRows), Items), assertz(dtable_(TN, TOpts, TCols, TRows))),
    retractall(table_fact_(_)), retractall(table_rule_(_, _)),
    forall(( member(fact(G, _), Items), functor(G, F, _), kind_(F, table) ), assertz(table_fact_(G))),
    forall(( member(rule(H, B, _), Items), functor(H, F, _), kind_(F, table) ), assertz(table_rule_(H, B))),
    findall(H-B, ( member(rule(H, B, _), Items), \+ ( functor(H, F, _), template_kind(F, Templates, table) ) ), Rules),
    findall(Sc, ( member(Sc, Items), Sc = scenario(_, _, _) ), Scenarios),
    retractall(rr_query_(_)), forall(member(query(_, QG0), Items), assertz(rr_query_(QG0))),
    findall(F, ( member(H-_, Rules), functor(H, F, _) ), Fs0), list_to_set(Fs0, Outputs0),
    %  what rules conclude about a member (read inside a FOREACH) is inlined there, not an output
    findall(F, ( member(F, Outputs0), ( template_kind(F, Templates, relation) ; member_read(F, Rules) ) ), MemberOuts),
    %  ... unless a rule also reads it about its own subject: then it is an output as well
    findall(F, ( member(F, MemberOuts), \+ template_kind(F, Templates, relation),
                 member(H-B, Rules), compound(H), arg(1, H, S), sub_term(G, B), compound(G), functor(G, F, _),
                 arg(1, G, X), X == S ), Both0),
    findall(F, ( member(F, MemberOuts), member(query(_, QG), Items), compound(QG), functor(QG, F, _) ), Asked),
    append(Both0, Asked, Both1), list_to_set(Both1, Both),
    subtract(Outputs0, MemberOuts, Outputs1), append(Outputs1, Both, Outputs),
    findall(N-V, ( member(fact(G, _), Items), G =.. [F, V0], memberchk(F-_, Templates),
                   \+ memberchk(F, Fs0), \+ ( member(F2-_, Templates), F2 == F, sentence_t(F2, Templates) ),
                   rr_name(F, N), value_term(V0, [], lit(V)) ), Defs0),
    %  a constant that a query asks for is an output (RegelRecht answers outputs only)
    findall(F-N-V, ( member(N-V, Defs0), member(F-_, Templates), rr_name(F, N),
                     member(query(_, QG), Items), compound(QG), functor(QG, F, 1) ), AskedDefs),
    findall(N-V, ( member(N-V, Defs0), \+ memberchk(_-N-_, AskedDefs) ), Defs),
    findall(F, ( member(F-_, Templates), template_kind(F, Templates, K), \+ memberchk(F, Fs0),
                 K \== relation, member_attribute(F, Rules, Scenarios, Templates) ), Attrs0),
    member_rule_reads(MemberOuts, Rules, Templates, Fs0, Reads),
    append(Attrs0, Reads, Attrs1),
    list_to_set(Attrs1, Attrs), step(attrs, true),
    findall(F, ( member(F-_, Templates), \+ memberchk(F, Fs0), \+ memberchk(F, Attrs),
                 \+ ( rr_name(F, N), memberchk(N-_, Defs0) ),
                 \+ template_kind(F, Templates, table), \+ template_kind(F, Templates, dtable) ), Inputs),
    retractall(attr_(_)), forall(member(F, Attrs), assertz(attr_(F))),
    retractall(rule_(_, _)), forall(member(H-B, Rules), assertz(rule_(H, B))),
    step(refusals, refusals(Templates, Rules, Scenarios, Problems0)),
    include_refusals(Header, PI),
    findall(problem(F, "a query asks for it, but no rule concludes it here: it would be written as a parameter (the rules that conclude it are not in this program)"),
            ( member(F, Inputs), \+ ( rr_name(F, N), memberchk(N-_, Defs0) ),
              rr_query_(G), compound_or_atom_functor(G, F) ), PQ0),
    sort(PQ0, PQ),
    append([PI, PQ, Problems0], Problems),
    (   Problems \== [] -> throw(error(rr_export_refused(Problems), _)) ; true ),
    step(params, maplist(param_entry(Rules, Scenarios, Templates), Inputs, Params)),
    retractall(ptype_(_, _)), forall(member(param(N, Ty), Params), assertz(ptype_(N, Ty))),
    retractall(output_(_)), forall(member(F, Outputs), assertz(output_(F))),
    retractall(def_(_)), forall(member(N-_, Defs), assertz(def_(N))),
    retractall(aux_(_, _)), retractall(aux_of_(_, _)),
    step(actions, maplist(output_action(Rules), Outputs, Actions0)),
    findall(action(N, if(Cs, D)), aux_(N, if(Cs, D)), AuxActions),
    append(AuxActions, Actions0, Actions1),
    findall(F, member(F-_-_, AskedDefs), AskedFs), append(Outputs, AskedFs, Outputs2),
    findall(action(N, if([], lit(V))), member(_-N-V, AskedDefs), ConstActions),
    append(ConstActions, Actions1, Actions2),
    %  a number compared with a text parameter is that text (a code: 1011)
    textual(Actions2, Actions),
    with_output_to(string(Yaml), write_law(LawId, Defs, Params, Outputs2, Actions)),
    findall(Q-G, member(query(Q, G), Items), Queries),
    step(feature, with_output_to(string(Feature), write_feature(LawId, Templates, Scenarios, Queries))).

%   textual(+Actions0, -Actions): a number compared with a parameter of
%   type string is written as a text (`sbi_code == '1011'`): RegelRecht's
%   type checker refuses to compare a text with a number (T3), and LE reads
%   a code of digits as a number on both sides.
textual(T0, T) :- var(T0), !, T = T0.
textual(cmp(Op, ref(N), lit(V)), cmp(Op, ref(N), lit(A))) :- number(V), ptype_(N, string), !, format(atom(A), "~w", [V]).
textual(cmp(Op, lit(V), ref(N)), cmp(Op, lit(A), ref(N))) :- number(V), ptype_(N, string), !, format(atom(A), "~w", [V]).
textual(in(ref(N), L0), in(ref(N), L)) :- ptype_(N, string), !,
    maplist([V, A]>>( number(V) -> format(atom(A), "~w", [V]) ; A = V ), L0, L).
textual(T0, T) :- compound(T0), !, T0 =.. [F|As0], maplist(textual, As0, As), T =.. [F|As].
textual(T, T).

%   step(+Name, :Goal): Goal, timed on standard error when RR_DEBUG is set.
step(Name, G) :-
    (   getenv('RR_DEBUG', _)
    ->  get_time(A), call(G), get_time(B), D is B - A, format(user_error, "rr_export ~w ~3f s~n", [Name, D])
    ;   call(G)
    ).

:- thread_local art_law_/3, art_quote_/2, out_doc_/2, doc_file_/2, aux_of_/2, dtable_/4, aux_/2, ptype_/2, tmpl_/2, lang_/1, prog_states_/1, rr_query_/1, kind_/2, output_/1, def_/1, attr_/1, table_fact_/1, table_rule_/2, rule_/2, rel_orient_/2.

%   A template about the members of a relation: used on the aggregated thing
%   of a count or sum, or stated in a scenario about a member.
member_attribute(F, Rules, Scenarios, Templates) :-
    (   member(_-B, Rules), sub_term(A, B), nonvar(A), aggregate_goal(A, P, Goal, _, _),
        sub_term(G, Goal), nonvar(G), G =.. [F, Q|_], Q == P
    ;   member(scenario(_, Ss, _), Scenarios), scenario_fact(Ss, G), G =.. [F, M|_],
        member_thing(Ss, Templates, M)
    ), !.

%   member_rule_reads(+MemberOuts, +Rules, +Templates, +Concluded, -Reads): the
%   given facts (not concluded by rules) that the rules of the members' derived
%   sentences and relations read, through each other: the records' fields.
member_rule_reads(MOs, Rules, Templates, Concluded, Reads) :-
    mr_closure(MOs, [], Rules, Seen),
    findall(F, ( member(MO, Seen), member(H-B, Rules), functor(H, MO, _), compound(H), arg(1, H, Mv),
                 sub_term(G, B), compound(G), arg(1, G, X), X == Mv,      % about the member only
                 functor(G, F, _), \+ memberchk(F, Concluded), template_kind(F, Templates, K),
                 memberchk(K, [value2, sentence]) ), Reads0),
    list_to_set(Reads0, Reads).

mr_closure([], Seen, _, Seen).
mr_closure([F|Fs], Seen, Rules, Out) :-
    (   memberchk(F, Seen) -> mr_closure(Fs, Seen, Rules, Out)
    ;   findall(G1, ( member(H-B, Rules), functor(H, F, _), sub_term(G, B), compound(G), functor(G, G1, _),
                      member(H2-_, Rules), functor(H2, G1, _) ), More),
        append(Fs, More, Fs1), mr_closure(Fs1, [F|Seen], Rules, Out)
    ).

member_read(F, Rules) :-
    member(_-B, Rules), sub_term(A, B), nonvar(A), aggregate_goal(A, P, Goal, _, _),
    sub_term(G, Goal), nonvar(G), G =.. [F, Q|_], Q == P, !.

aggregate_goal(count([each, var(_, P)], Goal, [var(_, N)]), P, Goal, N, count).
aggregate_goal(sum([each, var(_, V)], Goal, [var(_, N)]), V, Goal, N, sum).
kind(F, K) :- kind_(F, K), !.

%   include_refusals(+Header, -Problems): a program that includes another
%   program (a twin of a law it reads) is not written back yet: the law
%   would need the included law as a law of its own, read through
%   `source: regulation` (README, "Next"). An LE2 library (lib/temporal.le,
%   lib/text.le, ...) is not such a program: its functions are written
%   inline.
include_refusals(Header, Problems) :-
    (   memberchk(includes(Incs), Header) -> true ; Incs = [] ),
    findall(problem(includes, M),
            ( member(I0, Incs), format(atom(I), "~w", [I0]), \+ le2_library(I),
              format(string(M), "it includes ~w, another program; a law that reads another law is not written back yet (write each law on its own, read by `source: regulation`)", [I]) ),
            Problems).

le2_library(I) :-
    file_base_name(I, B), file_name_extension(Base, _, B),
    memberchk(Base, [temporal, text, lists, maths, rounding, deontic, feel, l4_daydate, lomo]).

compound_or_atom_functor(G, F) :- ( atom(G) -> G == F ; compound(G), functor(G, F, _) ).

refusals(Templates, Rules, Problems) :-
    refusals(Templates, Rules, [], Problems).

refusals(Templates, Rules, Scenarios, Problems) :-
    findall(problem(F, "a template that is not `the W of *a thing* is *a value*`, `the W is *a value*` or `*a thing* is W`"),
            ( member(F-_, Templates), \+ value_template(F, Templates), \+ ignored_template(F) ), P1),
    findall(problem(F, Why),
            ( member(H-B, Rules), functor(H, F, _),
              catch(( rule_case(H, B, _), fail ), error(rr_unsupported(Why), _), true ) ),
            P2),
    findall(problem(scenarios, "no scenario whose answers can become RegelRecht tests"),
            ( Scenarios \== none, \+ ( member(scenario(_, Ss, _), Scenarios), member(expects(Q, As, _), Ss), testable(Q, As) ) ), P3),
    P4 = [],                       % several things: the scenario's subject is the one with most facts (main_subject/3)
    findall(problem(F, "a query about a template that is read as a table (`the W for *a thing* is *a value*`): not an output yet"),
            ( rr_query_(G), compound(G), functor(G, F, _), template_kind(F, Templates, table) ), P6s),
    sort(P6s, P6),
    findall(problem(F, "a rule about a particular thing"),
            ( member(H-_, Rules), H =.. [F, S, _], nonvar(S) ), P5),
    append([P1, P2, P3, P4, P5, P6], Problems).

%   testable(+Query, +Answers): an expectation the feature can state: some
%   answers, or none for a yes-or-no question (`is false`).
testable(_, [_|_]) :- !.
testable(Q, []) :- rr_query_(G), ( atom(G) -> F = G ; compound(G), functor(G, F, 1) ),
    query_named(Q, G), ( kind_(F, sentence) ; kind_(F, prop) ), !.

query_named(_, _).      % (rr_query_/1 keeps the goals, not their names: any yes-or-no query will do)

%   template_kind(+F, +Templates, -Kind): dtable `… under table T` (a
%   decision table's template, dtable_read/5), value2 `the W of *a s* is *a v*`,
%   value1 `the W is *a v*` (no subject), sentence `*a s* is W` (one place).
template_kind_(F, Templates, dtable) :-
    member(F-T, Templates), sub_string(T, _, _, _, " under table "), !.
template_kind_(F, Templates, value2) :- value_template2(F, Templates), !.
template_kind_(F, Templates, value2) :-                % `the W for *a s* is *a v*`, asked about a thing
    member(F-T, Templates), sub_string(T, 0, _, _, "the "), sub_string(T, _, _, 0, "*"),
    split_string(T, "*", "", Parts), length(Parts, 5), sub_string(T, _, _, _, "* is *"),
    rr_query_(Q), sub_term(G, Q), compound(G), functor(G, F, 2), !.
template_kind_(F, Templates, value1) :-
    member(F-T, Templates), sub_string(T, 0, _, _, "the "),
    split_string(T, "*", "", Parts), length(Parts, 3),
    sub_string(T, _, _, 0, "*"), sub_string(T, _, _, _, " is *"), !.
template_kind_(F, Templates, prop) :-                % no place at all: a proposition
    member(F-T, Templates), \+ sub_string(T, _, _, _, "*"), !.
template_kind_(F, Templates, value1) :-              % other languages: words, then the value
    \+ lang_(en), member(F-T, Templates), \+ sub_string(T, 0, _, _, "the "),
    split_string(T, "*", "", [First, _, ""]), First \== "", !.
template_kind_(F, Templates, value2) :-              % other languages: words, the thing, words, the value
    \+ lang_(en), member(F-T, Templates), \+ sub_string(T, 0, _, _, "the "),
    split_string(T, "*", "", [First, _, _, _, ""]), First \== "", prog_or_query_value(F), !.
template_kind_(F, Templates, sentence) :-           % one thing, words around it, no value
    member(F-T, Templates),
    split_string(T, "*", "", Parts), length(Parts, 3), !.

template_kind_(F, Templates, relation) :-             % *a thing* ... *a second thing*
    member(F-T, Templates), sub_string(T, 0, _, _, "*"),
    split_string(T, "*", "", Parts), length(Parts, 5), !.

template_kind_(F, Templates, value2) :-                % two places that only the scenarios state:
    member(F-T, Templates),                            % an input about the thing
    split_string(T, "*", "", Parts), length(Parts, 5), \+ prog_states_(F), !.
%   In another language a two-place template ending in its value is a value
%   of the thing when rules conclude it for any thing or a query asks for it.
prog_or_query_value(F) :- rr_query_(Q), sub_term(G, Q), compound(G), functor(G, F, 2), !.
prog_or_query_value(F) :- \+ prog_states_(F), !.

template_kind_(F, Templates, table) :-                % any other shape of two places or more:
    member(F-T, Templates),                            % read through its facts or rules,
    split_string(T, "*", "", Parts), length(Parts, L), L >= 5, !.   % never an input or output

template_kind(F, Templates, K) :- template_kind_(F, Templates, K0), !, K = K0.

value_template(F, Templates) :- template_kind(F, Templates, _).

value_template2(F, Templates) :-
    two_place(F, Templates),
    member(F-T, Templates), sub_string(T, 0, _, _, "the "),
    sub_string(T, _, _, 0, "*"), sub_string(T, _, _, _, " of *"), sub_string(T, _, _, _, "* is *").

ignored_template(le_text_at).

%   member_thing(+Facts, +Templates, ?M): M is a member of a relation in a scenario.
member_thing(Ss, Templates, M) :-
    scenario_fact(Ss, G), G =.. [F, A, B], template_kind(F, Templates, relation),
    ( subject_first(F) -> M = B ; M = A ).

%   subject_first(+F): the relation F is written with the subject first
%   (`the tax unit is related to a coverage month by …`), as a rule reads it.
subject_first(F) :- rel_orient_(F, first), !.

scenario_fact(Ss, G) :- member(Fa, Ss), ( Fa = fact(G) ; Fa = fact(G, _) ), G \= is_a(_, _).

two_place(F, _) :- atom(F), current_op(_, _, F), !, fail.
two_place(F, Templates) :- member(F-T, Templates), split_string(T, "*", "", Parts), length(Parts, 5).

%   rr_name(+Functor, -Name): the_minimum_distance_in_centimetres_of_is -> minimum_distance_in_centimetres
rr_name(F, N) :-
    atom_string(F, S0),
    (   string_concat("the_rule_", S10, S0), string_concat(S11, "_holds", S10)   % a twin's yes-or-no: its output's name
    ->  S1 = S11
    ;   string_concat("the_", S1, S0) -> true
    ;   string_concat("is_", S1, S0) -> true
    ;   S1 = S0
    ),
    (   string_concat(S2, "_of_is", S1) -> true
    ;   string_concat(S2, "_is", S1) -> true
    ;   S2 = S1
    ),
    atom_string(N, S2).

% ---------------------------------------------------------------- File ▸ Export

%!  applies_regelrecht(+KB) is semidet.
%   A timeless program with at least one rule (le_importers.pl).
applies_regelrecht(KB) :-
    le_writer:kb_to_ir(KB, program(H, Items)),
    \+ memberchk(target(lps), H),
    memberchk(rule(_, _, _), Items), !.

%!  check_regelrecht(+KB, +Options, -Problems) is det.
%   le_import's export check: [] or problem(none, Message) per refusal.
check_regelrecht(KB, _Options, Problems) :-
    catch(( export_regelrecht(KB, le_program, _, _), Problems = [] ),
          E,
          (   E = error(rr_export_refused(Ps), _)
          ->  findall(problem(none, M), ( member(problem(W, M0), Ps), format(string(M), "~w: ~w", [W, M0]) ), Problems)
          ;   message_to_string(E, S), Problems = [problem(none, S)]
          )).

%!  export_regelrecht(+KB, +Options, -Result) is det.
%   Result = exported(File, Text, Notes, []): the law file, and the
%   scenarios as a commented Gherkin block to save beside it.
export_regelrecht(KB, _Options, Result) :-
    le_writer:kb_to_ir(KB, program(H, _)),
    ( memberchk(kb(Name), H) -> true ; Name = program ),
    catch(( export_regelrecht(KB, Name, Yaml, Feature), R = ok ), error(rr_export_refused(Ps), _), R = refused(Ps)),
    (   R = refused(Ps)
    ->  findall(problem(none, M), ( member(problem(W, M0), Ps), format(string(M), "~w: ~w", [W, M0]) ), Problems),
        Result = refused(Problems)
    ;   split_string(Feature, "\n", "", FLs),
        findall(L, ( member(T, FLs), ( T == "" -> L = "#" ; string_concat("# ", T, L) ) ), CLs),
        atomic_list_concat(CLs, '\n', Commented),
        format(string(Text), "~s~n# ---------------------------------------------------------------------~n# The scenarios, as RegelRecht scenarios. Save the lines below, without~n# their leading '# ', as scenarios/~w.feature beside the law file.~n# ---------------------------------------------------------------------~n~s~n",
               [Yaml, Name, Commented]),
        format(atom(File), '~w.yaml', [Name]),
        Notes = ["The law file is one RegelRecht YAML file; its scenarios follow it as a commented Gherkin block.",
                 "Run it with RegelRecht's engine (packages/engine, the evaluate binary or the BDD runner).",
                 "Each document the rules cite (`with provenance ...`) is an article: its text quotes the passages the rules quote, and each output cites it as its legal_basis. Outputs that cite nothing are in article 1."],
        Result = exported(File, Text, Notes, [])
    ).

% ---------------------------------------------------------------- parameters

param_entry(Rules, Scenarios, Templates, F, param(N, Type)) :-
    rr_name(F, N),
    findall(V, ( ( member(_-B, Rules), sub_term(G, B) ; member(scenario(_, Ss, _), Scenarios), scenario_fact(Ss, G) ),
                 nonvar(G), ( G =.. [F, _, V] ; kind(F, value1), G =.. [F, V] ), nonvar(V) ), Vs),
    member(F-T, Templates),
    (   kind(F, relation) -> Type = array
    ;   kind(F, prop) -> Type = boolean
    ;   kind(F, sentence) -> Type = boolean
    ;   sub_string(T, _, _, _, "*a date*") -> Type = date
    ;   ( sub_string(T, _, _, _, "*a text*") ; sub_string(T, _, _, _, "*un texte*") ) -> Type = string
    ;   member(V, Vs), V = date(_, _, _) -> Type = date
    ;   Vs \== [], forall(member(V, Vs), memberchk(V, [yes, no, unknown])) -> Type = boolean
    ;   Vs \== [], forall(member(V, Vs), number(V)) -> Type = number
    ;   ( sub_string(T, _, _, _, "*a number*") ; sub_string(T, _, _, _, "*an amount*") ) -> Type = number
    ;   member(V, Vs), ( atom(V) ; string(V) ), \+ memberchk(V, [yes, no, unknown]) -> Type = string
    ;   Type = number                           % read in comparisons and arithmetic, never a word
    ).

% ---------------------------------------------------------------- actions

output_action(Rules, F, action(N, if(Cases, Default))) :-
    rr_name(F, N),
    b_setval(rr_aux_of, N),
    findall(Cs, ( member(H-B, Rules), functor(H, F, _), rule_case(H, B, Cs) ), Css),
    append(Css, Cases0),
    path_tidy(Cases0, [], Cases, Default0),
    (   ( kind(F, sentence) ; kind(F, prop) ), Default0 == lit(null) -> Default = lit(false) ; Default = Default0 ).

%   path_tidy(+Cases, +Absent, -Cases1, -Default): RegelRecht's type checker
%   follows the IF's path. A case that tests `$x == null` alone tells the
%   later cases that x is present, and a presence test there is refused as
%   redundant (N1): drop it. A case left with no condition is the default.
path_tidy([], _, [], lit(null)).
path_tidy([W0-T0|Cs], Absent, Out, Default) :-
    drop_known(W0, Absent, W1),
    present_tidy(W1, [], W2, Present),
    tidy_value(Present, T0, T),
    drop_eq_presence(W2, T, W),
    (   W == lit(true)
    ->  Out = [], Default = T
    ;   ( W = cmp('EQUALS', ref(X), lit(null)) -> Absent1 = [X|Absent] ; Absent1 = Absent ),
        Out = [W-T|Out1],
        path_tidy(Cs, Absent1, Out1, Default)
    ).

%   drop_eq_presence(+When, +Then, -When1): a presence test of a value that
%   the same AND reads only in EQUALS with a literal is redundant, because
%   RegelRecht's EQUALS of an absent value and a literal is false (and its
%   type checker asks for no presence test there, unlike ordering
%   comparisons and arithmetic, N4). Kept when Then reads the value.
%   (apl_accession: a third of its size.)
drop_eq_presence(op('AND', Cs0), T, W) :- !,
    exclude(eq_presence(Cs0, T), Cs0, Cs),
    (   Cs == [] -> W = lit(true) ; Cs = [C] -> W = C ; W = op('AND', Cs) ).
drop_eq_presence(W, _, W).

eq_presence(Cs, T, op('NOT', [cmp('EQUALS', ref(X), lit(null))])) :-
    \+ sub_term(ref(X), T),
    member(cmp('EQUALS', ref(Y), lit(V)), Cs), Y == X, V \== null, !,
    forall(( member(C, Cs), sub_term(ref(Z), C), Z == X ),
           (   C = op('NOT', [cmp('EQUALS', ref(_), lit(null))])
           ;   C = cmp('EQUALS', ref(_), lit(V1)), V1 \== null
           )).

drop_known(op('AND', Cs0), Absent, W) :- !,
    exclude(present_test(Absent), Cs0, Cs),
    (   Cs == [] -> W = lit(true) ; Cs = [C] -> W = C ; W = op('AND', Cs) ).
drop_known(C, Absent, lit(true)) :- present_test(Absent, C), !.
drop_known(W, _, W).

present_test(Absent, op('NOT', [cmp('EQUALS', ref(X), lit(null))])) :- memberchk(X, Absent).

%   present_tidy(+When, +Present, -When1, -Present1): inside one condition, a
%   presence test of a value already tested present on the way in (an
%   enclosing AND before it) is redundant, and the type checker refuses it (N1).
present_tidy(op('NOT', [cmp('EQUALS', ref(X), lit(null))]), P, lit(true), P) :- memberchk(X, P), !.
present_tidy(op('NOT', [cmp('EQUALS', ref(X), lit(null))]) , P, op('NOT', [cmp('EQUALS', ref(X), lit(null))]), [X|P]) :- !.
present_tidy(op('AND', Cs), P, W, P1) :- !,
    foldl(tidy_conj, Cs, []-P, RCs-P1), reverse(RCs, Cs1),
    exclude(==(lit(true)), Cs1, Cs2),
    (   Cs2 == [] -> W = lit(true) ; Cs2 = [C] -> W = C ; W = op('AND', Cs2) ).
present_tidy(op(Op, Cs), P, op(Op, Cs1), P) :- memberchk(Op, ['OR', 'NOT']), !,
    maplist(tidy_inner(P), Cs, Cs1).
present_tidy(cmp(Op, A, B), P, cmp(Op, A1, B1), P) :- !,
    tidy_value(P, A, A1), tidy_value(P, B, B1).
present_tidy(W, P, W, P).

tidy_value(P, foreach(C, F, B), foreach(C, F1, B1)) :- !,
    (   F == none -> F1 = none
    ;   present_tidy(F, P, F2, _), ( F2 == lit(true) -> F1 = none ; F1 = F2 )
    ),
    tidy_value(P, B, B1).
tidy_value(P, op(Op, Es), op(Op, Es1)) :- \+ memberchk(Op, ['AND', 'OR', 'NOT']), !,
    maplist(tidy_value(P), Es, Es1).
tidy_value(P, if(Cs, D), if(Cs1, D1)) :- !,
    maplist(tidy_case(P), Cs, Cs1), tidy_value(P, D, D1).
tidy_value(_, E, E).

tidy_case(P, W-T, W1-T1) :-
    present_tidy(W, P, W2, P1), ( W2 == lit(true) -> W1 = lit(true) ; W1 = W2 ), tidy_value(P1, T, T1).

tidy_conj(C, Acc-P, [C1|Acc]-P1) :- present_tidy(C, P, C1, P1).
tidy_inner(P, C, C1) :- present_tidy(C, P, C1, _).

%   rule_case(+Head, +Body, -Cases): the IF cases of one rule.
rule_case(H, B, Cases) :-
    (   atom(H) -> Subj = '$none', Val = '$sentence'      % a proposition: true when a case holds
    ;   H =.. [_, Subj, Val] -> true
    ;   H =.. [F, X], kind(F, sentence) -> Subj = X, Val = '$sentence'
    ;   H =.. [_, Val], Subj = '$none'
    ),
    strip(B, B0),
    unfold(B0, [], B1),
    b_setval(rr_cur_val, Val),
    alternatives(B1, Alts00),
    maplist(mark_value_ors, Alts00, Alts0),
    foldl(expand_ors, Alts0, [], RAlts), reverse(RAlts, Alts),
    maplist(alt_case(Subj, Val), Alts, Cases).

%   expand_ors(+Alt, +Acc0, -Acc): an `or` among an alternative's conditions
%   becomes one alternative per branch (the IF's cases, in order), so that a
%   branch may give the value. Up to 16 alternatives; beyond, the `or` stays.
expand_ors(Alt, Acc0, Acc) :-
    conjuncts(Alt, Cs),
    foldl(branch_count, Cs, 1, N),       % counted first: the expansion is a product
    (   N > 1, N =< 64
    ->  dnf(Cs, Ds),                     % no findall: the variables must stay shared
        conj_all(Ds, Acc0, Acc)
    ;   Acc = [Alt|Acc0]
    ).

branch_count(C, N0, N) :-
    (   C = or(_, _)
    ->  disjuncts(C, Bs), foldl(branch_size, Bs, 0, K), N is N0 * K
    ;   N = N0
    ).

%   mark_value_ors(+Alt, -Alt1): a value cascade among Alt's conditions whose
%   variable the conditions before it do not mention is wrapped as vor(G),
%   which expand_ors leaves whole and cond/3 writes as one IF.
mark_value_ors(Alt, Alt1) :-
    conjuncts(Alt, Cs),
    mark_cs(Cs, [], Cs1),
    list_conj(Cs1, Alt1).

mark_cs([], _, []).
mark_cs([C|Cs], Prev, [C1|Cs1]) :-
    (   value_or(C, X, _), \+ ( term_variables(Prev, Vs), memberchk_eq(X, Vs) ) -> C1 = vor(C) ; C1 = C ),
    mark_cs(Cs, [C|Prev], Cs1).

memberchk_eq(X, [Y|Ys]) :- ( X == Y -> true ; memberchk_eq(X, Ys) ).

%   value_or(+G, -X, -Alts): G is an `or` (an otherwise cascade or a plain
%   disjunction) each of whose branches gives a value to the same variable X
%   (by `X = E` or by reading a value, `the W is a X`),
%   which is not the rule's own value: a value computed on the way. It is
%   written once, as an IF (cond/3), instead of multiplying the cases of the
%   rule by its branches, with the earlier branches repeated as guards
%   (apl_accession: 2.6 MB, over RegelRecht's 1 MB limit).
value_or(G, X, Alts) :-
    G = or(_, _),
    alternatives(G, Alts0),
    (   Alts0 = [_, _|_] -> Alts = Alts0 ; disjuncts(G, Alts) ),
    Alts = [A1|_],
    conjuncts(A1, Cs1),
    given_by_all(Cs1, Alts, Xs0),        % no findall: it would copy the variables
    term_variables(Xs0, [X]),            % exactly one: a table's rows give the key and the values too
    (   nb_current(rr_cur_val, V) -> X \== V ; true ).

given_by_all([], _, []).
given_by_all([G|Gs], Alts, Xs) :-
    (   gives(G, X0), var(X0),
        forall(member(A, Alts), ( conjuncts(A, Cs), member(Gy, Cs), gives(Gy, Y), Y == X0 ))
    ->  Xs = [X0|Xs1] ; Xs = Xs1 ),
    given_by_all(Gs, Alts, Xs1).

gives(le_assign(X, _), X).
gives(le_is(X, _), X).
gives(le_equal_to(X, _), X).
gives(G, X) :- compound(G), G =.. [F, X], kind_(F, value1).      % a value read: `the W is a V`

branch_size(Br, K0, K) :- conjuncts(Br, Cs), foldl(branch_count, Cs, 1, N), K is K0 + N.

conj_all([], Acc, Acc).
conj_all([D|Ds], Acc0, Acc) :- list_conj(D, C), conj_all(Ds, [C|Acc0], Acc).

dnf([], [[]]).
dnf([or(A, B)|Cs], Ds) :- !,
    disjuncts(or(A, B), Bs),
    dnf(Cs, Rest),
    cross(Bs, Rest, Ds).
dnf([C|Cs], Ds) :- dnf(Cs, Rest), prefix_all(Rest, [C], Ds).

cross([], _, []).
cross([Br|Bs], Rest, Ds) :-
    conjuncts(Br, BCs), dnf(BCs, BDs),              % an `or` inside a branch too
    prefix_each(BDs, Rest, D1),
    cross(Bs, Rest, D2), append(D1, D2, Ds).

prefix_each([], _, []).
prefix_each([P|Ps], Rest, Ds) :- prefix_all(Rest, P, D1), prefix_each(Ps, Rest, D2), append(D1, D2, Ds).

prefix_all([], _, []).
prefix_all([R|Rs], P, [D|Ds]) :- append(P, R, D), prefix_all(Rs, P, Ds).

list_conj([C], C) :- !.
list_conj([C|Cs], and(C, R)) :- list_conj(Cs, R).
list_conj([], true).

strip(X, Y) :- var(X), !, Y = X.
strip(le_at(X, _, _), Y) :- !, strip(X, Y).
strip(X, Y) :- compound(X), \+ var(X), !, X =.. [F|As], maplist(strip, As, Bs), Y =.. [F|Bs].
strip(X, X).

%   unfold(+Body, +Depth, -Body1): a read of a table becomes an `or` over its
%   rows (each a conjunction of `X = c`: a test when X is known, the value
%   otherwise) or over the bodies of the rules that conclude it (a renamed
%   copy, its head unified with the read).
unfold(G, _, G) :- var(G), !.
unfold(and(A, B), St, and(A1, B1)) :- !, unfold(A, St, A1), unfold(B, St, B1).
unfold(or(A, B), St, or(A1, B1)) :- !, unfold(A, St, A1), unfold(B, St, B1).
unfold(not(A), St, not(A1)) :- !, unfold(A, St, A1).
unfold(G, St, G1) :-
    compound(G), functor(G, F, N), kind_(F, table), !,
    (   memberchk(F, St) -> throw(error(rr_unsupported("a table read inside its own rules"), _)) ; true ),
    (   length(St, L), L >= 3 -> throw(error(rr_unsupported("tables read through more than three levels"), _)) ; true ),
    G =.. [F|Args],
    findall(Row, ( table_fact_(Fact), functor(Fact, F, N), Fact =.. [F|Cs], Row = Cs ), Rows),
    findall(H-B, ( table_rule_(H, B), functor(H, F, N) ), Rules0),
    row_alternatives(Rows, Args, RowAlts),
    rule_alternatives(Rules0, G, [F|St], RuleAlts),
    append(RowAlts, RuleAlts, Alts),
    length(Alts, NA),
    (   Alts == [] -> throw(error(rr_unsupported("a table with no rows"), _))
    ;   NA > 64 -> throw(error(rr_unsupported("a table of more than 64 rows"), _))
    ;   list_or(Alts, G1)
    ).
unfold(G, _, G).

row_alternatives([], _, []).
row_alternatives([Cs|Rows], Args, Alts) :-
    (   row_conds(Args, Cs, Conds) -> list_conj(Conds, C), Alts = [C|Alts1] ; Alts = Alts1 ),
    row_alternatives(Rows, Args, Alts1).

row_conds([], [], []).
row_conds([A|As], [C|Cs], Conds) :-
    (   var(A) -> Conds = [le_assign(A, C)|Conds1]
    ;   A == C -> Conds = Conds1
    ;   ground(A), ground(C), A \== C -> fail
    ;   Conds = [le_eq(A, C)|Conds1]
    ),
    row_conds(As, Cs, Conds1).

rule_alternatives([], _, _, []).
rule_alternatives([H0-B0|Rs], G, D, [B2|Alts]) :-
    copy_term(H0-B0, H-B),
    strip(B, B1),
    H = G,
    unfold(B1, D, B2),
    rule_alternatives(Rs, G, D, Alts).

list_or([A], A) :- !.
list_or([A|As], or(A, R)) :- list_or(As, R).

% An otherwise cascade: or(A, and(not(_), Rest)) -> A, then Rest's alternatives.
alternatives(or(A, and(not(_), R)), [A|As]) :- !, alternatives(R, As).
alternatives(and(not(_), R), As) :- R = or(_, _), !, alternatives(R, As).
alternatives(A, [A]).

alt_case(Subj, Val, Body, When-Then) :-
    conjuncts(Body, Cs),
    foldl(cond(Subj, Val), Cs, s([], [], none), s(Conds0, _, Then0)),
    reverse(Conds0, Conds1),
    list_to_set(Conds1, Conds),                % a value read twice is tested once (N1)
    (   Then0 \== none -> Then = Then0
    ;   Val == '$sentence' -> Then = lit(true)
    ;   value_term(Val, [], Then)
    ),
    (   Then == unbound -> throw(error(rr_unsupported("the value of the rule is not given by its conditions"), _)) ; true ),
    (   ( sub_term(U, Conds) ; sub_term(U, Then) ), U == unbound
    ->  format(string(Msg), "a variable that no condition gives a value, in: ~q", [Body]),
        throw(error(rr_unsupported(Msg), _))
    ;   true
    ),
    (   Conds == [] -> When = lit(true)
    ;   Conds = [C] -> When = C
    ;   When = op('AND', Conds)
    ).

conjuncts(and(A, B), Cs) :- !, conjuncts(A, CA), conjuncts(B, CB), append(CA, CB, Cs).
conjuncts(A, [A]).

% cond(+Subj, +Val, +Goal, +S0, -S): S = s(Conds, Bindings(Var-Expr), Then)
cond(Subj, Val, G, s(Cs, Bs, T), s(Cs1, Bs1, T1)) :-
    (   ( G = is_a(_, _) ; G == true )                   % a type, or a version guard taken out: no condition
    ->  Cs1 = Cs, Bs1 = Bs, T1 = T
    ;   compound(G), functor(G, F, _), kind_(F, dtable)   % a decision table: an IF over its rows
    ->  G =.. [F|Args], append(Ins, [Out], Args),
        dtable_read(F, Ins, Bs, IfE),
        (   nb_current(rr_aux_of, Of), Of \== '$item' -> aux_output(Of, IfE, Aux), Ex = ref(Aux) ; Ex = IfE ),
        (   var(Out), \+ bound(Out, Bs)
        ->  Cs1 = [op('NOT', [cmp('EQUALS', Ex, lit(null))])|Cs],
            (   Out == Val -> Bs1 = Bs, T1 = Ex ; Bs1 = [Out-Ex|Bs], T1 = T )
        ;   expr(Out, Bs, EO), Cs1 = [cmp('EQUALS', Ex, EO)|Cs], Bs1 = Bs, T1 = T
        )
    ;   atom(G), kind(G, prop)
    ->  rr_name(G, Nm), Cs1 = [cmp('EQUALS', ref(Nm), lit(true))|Cs], Bs1 = Bs, T1 = T
    ;   G = not(N), atom(N), kind(N, prop)
    ->  rr_name(N, Nm), Cs1 = [cmp('EQUALS', ref(Nm), lit(false))|Cs], Bs1 = Bs, T1 = T
    ;   G = not(N), N =.. [F, _], kind(F, sentence)
    ->  rr_name(F, Nm), Cs1 = [cmp('EQUALS', ref(Nm), lit(false))|Cs], Bs1 = Bs, T1 = T
    ;   G = not(N), N =.. [F, X], kind(F, value1), var(X), \+ bound(X, Bs)
    ->  rr_name(F, Nm), Cs1 = [cmp('EQUALS', ref(Nm), lit(null))|Cs], Bs1 = Bs, T1 = T
    ;   G =.. [F, _], kind(F, sentence)
    ->  rr_name(F, Nm), Cs1 = [cmp('EQUALS', ref(Nm), lit(true))|Cs], Bs1 = Bs, T1 = T
    ;   G =.. [F, X], kind(F, value1)
    ->  rr_name(F, Nm),
        (   var(X), bound(X, Bs) -> expr(X, Bs, EX), Cs1 = [cmp('EQUALS', ref(Nm), EX)|Cs], Bs1 = Bs
        ;   var(X), def_(Nm) -> Cs1 = Cs, Bs1 = [X-ref(Nm)|Bs]          % a definition is never absent
        ;   var(X) -> Cs1 = [op('NOT', [cmp('EQUALS', ref(Nm), lit(null))])|Cs], Bs1 = [X-ref(Nm)|Bs]
        ;   value_term(X, Bs, EX), Cs1 = [cmp('EQUALS', ref(Nm), EX)|Cs], Bs1 = Bs
        ),
        (   X == Val -> T1 = ref(Nm) ; T1 = T )
    ;   G = not(N), N =.. [F, S, X], S == Subj, var(X), \+ bound(X, Bs)
    ->  rr_name(F, Nm), Cs1 = [cmp('EQUALS', ref(Nm), lit(null))|Cs], Bs1 = Bs, T1 = T
    ;   G = not(N),                       % a guard: the rule's value, unbound here, is local too
        catch(branch_cond(Subj, '$no_value', Bs, N, W), error(rr_unsupported(_), _), fail)
    ->  Cs1 = [op('NOT', [W])|Cs], Bs1 = Bs, T1 = T          % its own variables are its own
    ;   G = not(_)
    ->  format(string(Msg), "a negation other than the absence of a value: ~q", [G]),
        throw(error(rr_unsupported(Msg), _))
    ;   G =.. [Op, X, E], memberchk(Op-_, [le_is-x, le_assign-x]), X == Val
    ->  expr(E, Bs, Ex), Cs1 = Cs, Bs1 = Bs, T1 = Ex
    ;   G =.. [Op, X, E], memberchk(Op, [le_equal_to, le_eq]), X == Val, var(X), \+ bound(X, Bs)
    ->  expr(E, Bs, Ex), Cs1 = Cs, Bs1 = Bs, T1 = Ex          % `the code is equal to "X"`: the value
    ;   aggregate_goal(G, V, Goal, N, Agg)                 % count / sum over a relation
    ->  foreach_expr(Subj, V, Goal, Agg, Bs, Ex),
        (   N == Val -> Bs1 = Bs, T1 = Ex ; Bs1 = [N-Ex|Bs], T1 = T ),
        Cs1 = Cs
    ;   ( G = vor(G0) -> true ; G0 = G ),
        value_or(G0, X, Alts), \+ bound(X, Bs)              % a value computed on the way
    ->  maplist(value_case(Subj, X, Bs), Alts, Cases0),
        path_tidy(Cases0, [], Cases, Default),
        IfE = if(Cases, Default),
        (   nb_current(rr_aux_of, Of), Of \== '$item'
        ->  aux_output(Of, IfE, Aux), Ex = ref(Aux)
        ;   Ex = IfE
        ),
        Cs1 = [op('NOT', [cmp('EQUALS', Ex, lit(null))])|Cs], Bs1 = [X-Ex|Bs], T1 = T
    ;   ( G = vor(G1) -> true ; G1 = G ), G1 = or(_, _)          % a disjunction of tests
    ->  disjuncts(G1, Ds),
        maplist(branch_cond(Subj, Val, Bs), Ds, Ws),
        Cs1 = [op('OR', Ws)|Cs], Bs1 = Bs, T1 = T
    ;   ( G = le_minimum(A, B, X), Op = 'MIN' ; G = le_maximum(A, B, X), Op = 'MAX' ), var(X)   % the minimum of A and B is X
    ->  expr(A, Bs, EA), expr(B, Bs, EB),
        (   X == Val -> Bs1 = Bs, T1 = op(Op, [EA, EB]) ; Bs1 = [X-op(Op, [EA, EB])|Bs], T1 = T ),
        Cs1 = Cs
    ;   G = le_assign(L, E), nonvar(L)                       % `A - B = 0`: a test
    ->  expr(L, Bs, EL), expr(E, Bs, EE), Cs1 = [cmp('EQUALS', EL, EE)|Cs], Bs1 = Bs, T1 = T
    ;   G = le_assign(X, E), var(X), bound(X, Bs)            % `X = E` on a known X: a test
    ->  expr(X, Bs, EX), expr(E, Bs, EE), Cs1 = [cmp('EQUALS', EX, EE)|Cs], Bs1 = Bs, T1 = T
    ;   G = le_assign(X, E), var(X), \+ bound(X, Bs)          % an intermediate value
    ->  expr(E, Bs, Ex), Cs1 = Cs, Bs1 = [X-Ex|Bs], T1 = T
    ;   G = le_is_months_after(L, N, D), var(N), \+ bound(N, Bs), ( nonvar(L) ; bound(L, Bs) )
    ->  expr(D, Bs, ED), expr(L, Bs, EL),                   % how many months: whole months between
        Cs1 = Cs, Bs1 = [N-date_diff(ED, EL, months)|Bs], T1 = T
    ;   G = le_is_months_after(L, N, D)                      % L is N months after D
    ->  expr(D, Bs, ED), expr(N, Bs, EN), Ex = date_add(ED, months, EN),
        (   var(L), \+ bound(L, Bs), L \== Val -> Cs1 = Cs, Bs1 = [L-Ex|Bs], T1 = T
        ;   L == Val -> Cs1 = Cs, Bs1 = Bs, T1 = Ex
        ;   expr(L, Bs, EL), Cs1 = [cmp('EQUALS', EL, Ex)|Cs], Bs1 = Bs, T1 = T
        )
    ;   G = le_is_in(A, L), is_list(L)                       % X is in [..]
    ->  expr(A, Bs, EA), maplist([V, lit(V1)]>>( atom_string(V1, V) -> true ; V1 = V ), L, _),
        Cs1 = [in(EA, L)|Cs], Bs1 = Bs, T1 = T
    ;   G =.. [Op, A, B], cmp_op(Op, ROp)
    ->  expr(A, Bs, EA), expr(B, Bs, EB), Cs1 = [cmp(ROp, EA, EB)|Cs], Bs1 = Bs, T1 = T
    ;   G =.. [Op, A, B], memberchk(Op, [le_after, is_after]), true
    ->  expr(A, Bs, EA), expr(B, Bs, EB),
        Cs1 = [cmp('GREATER_THAN', date_diff(EB, EA, days), lit(0))|Cs], Bs1 = Bs, T1 = T
    ;   G =.. [F, S, X], S == Subj
    ->  rr_name(F, Nm),
        (   var(X), bound(X, Bs) -> expr(X, Bs, EX), Cs1 = [cmp('EQUALS', ref(Nm), EX)|Cs], Bs1 = Bs
        ;   var(X), def_(Nm) -> Cs1 = Cs, Bs1 = [X-ref(Nm)|Bs]          % a definition is never absent
        ;   var(X) -> Cs1 = [op('NOT', [cmp('EQUALS', ref(Nm), lit(null))])|Cs], Bs1 = [X-ref(Nm)|Bs]
        ;   value_term(X, Bs, EX), Cs1 = [cmp('EQUALS', ref(Nm), EX)|Cs], Bs1 = Bs
        ),
        (   X == Val -> T1 = ref(Nm) ; T1 = T )
    ;   format(string(M), "a condition the writer does not know: ~q", [G]),
        throw(error(rr_unsupported(M), _))
    ).

bound(X, Bs) :- member(Y-_, Bs), Y == X, !.

%   dtable_read(+F, +Ins, +Bs, -IfE): the decision table of template F read
%   with the input arguments Ins: an IF with a case per row, in order, whose
%   value is the row's last cell. `first match` is the IF's own order;
%   `unique match` too (LE stops with an error when two rows apply, and
%   RegelRecht answers the first); `all matches` is refused. A row whose
%   inputs are all `any` is the default, and the rows after it are dropped.
dtable_read(F, Ins, Bs, if(Cases, Default)) :-
    tmpl_(F, Tx), sub_string(Tx, B, Len, _, " under table "), B1 is B + Len,
    sub_string(Tx, B1, _, 0, N0), split_string(N0, "", " .", [N1]), atom_string(TN, N1),
    (   dtable_(TN, Opts, Cols, Rows) -> true
    ;   format(string(M), "the decision table ~w is not in the program", [TN]), throw(error(rr_unsupported(M), _))
    ),
    (   memberchk(policy(all), Opts) -> throw(error(rr_unsupported("a decision table with all matches"), _)) ; true ),
    length(Ins, NI), length(Cols, NC),
    (   NC =:= NI + 2 -> Named = true
    ;   NC =:= NI + 1 -> Named = false
    ;   throw(error(rr_unsupported("a decision table with a citation column"), _))
    ),
    maplist(dtable_arg(Bs), Ins, IEs),
    %  the inputs present, in each case: the IF is an output of its own, and
    %  the type checker asks for it before a comparison (N4); LE reads the
    %  table only with its inputs known, so nothing changes
    %  (an input inside a calculation too: `MIN($household_size, 6)`)
    findall(R, ( sub_term(ref(R), IEs), \+ def_(R) ), Rs0), list_to_set(Rs0, Rs),
    findall(op('NOT', [cmp('EQUALS', ref(R), lit(null))]), member(R, Rs), Present),
    findall(W-lit(V), ( member(Row0, Rows), ( Named == true -> Row0 = [_|Row] ; Row = Row0 ),
                        append(Cells, [V0], Row), dtable_value(V0, V),
                        maplist(cell_cond, Cells, IEs, Ws1), exclude(==(lit(true)), Ws1, Ws2),
                        ( Ws2 == [] -> Ws = Ws2 ; append(Present, Ws2, Ws) ),
                        ( Ws == [] -> W = lit(true) ; Ws = [W] -> true ; W = op('AND', Ws) ) ),
            Cases0),
    path_tidy(Cases0, [], Cases, Default).

dtable_arg(Bs, X, E) :-
    (   var(X), \+ bound(X, Bs) -> throw(error(rr_unsupported("a decision table read with an input that has no value"), _))
    ;   expr(X, Bs, E)
    ).

dtable_value(V0, V) :-
    (   atomic(V0) -> V = V0
    ;   value_term(V0, [], lit(V)) -> true
    ;   format(string(M), "a decision table answer the writer does not know: ~q", [V0]), throw(error(rr_unsupported(M), _))
    ).

%   cell_cond(+Cell, +Arg, -W): what an input cell says of its argument.
cell_cond(C, _, lit(true)) :- ( var(C) ; memberchk(C, ['-', any, '']) ), !.
cell_cond(cond(C), A, W) :- !, cell_test(C, A, W).
cell_cond(or(X, Y), A, op('OR', [WX, WY])) :- !, cell_cond(X, A, WX), cell_cond(Y, A, WY).
cell_cond(V0, A, cmp('EQUALS', A, lit(V))) :- dtable_value(V0, V).

cell_test(and(X, Y), A, op('AND', [WX, WY])) :- !, cell_test(X, A, WX), cell_test(Y, A, WY).
cell_test(or(X, Y), A, op('OR', [WX, WY])) :- !, cell_test(X, A, WX), cell_test(Y, A, WY).
cell_test(Op-V0, A, W) :-
    dtable_value(V0, V),
    (   memberchk(Op-ROp, [(<)-'LESS_THAN', (=<)-'LESS_THAN_OR_EQUAL', (<=)-'LESS_THAN_OR_EQUAL', (>)-'GREATER_THAN',
                           (>=)-'GREATER_THAN_OR_EQUAL', (=)-'EQUALS', (==)-'EQUALS'])
    ->  W = cmp(ROp, A, lit(V))
    ;   memberchk(Op, [(\=), '!=', (\==)])
    ->  W = op('NOT', [cmp('EQUALS', A, lit(V))])
    ;   format(string(M), "a decision table cell the writer does not know: ~q", [Op-V0]), throw(error(rr_unsupported(M), _))
    ).

%   value_case(+Subj, +X, +Bs, +Branch, -Case): a branch of a value cascade
%   as an IF case whose value is the one the branch gives X.
value_case(Subj, X, Bs, Br, When-Then) :-
    conjuncts(Br, Cs),
    foldl(cond(Subj, X), Cs, s([], Bs, none), s(Conds0, _, Then)),
    (   Then == none -> throw(error(rr_unsupported("a cascade branch that gives no value"), _)) ; true ),
    reverse(Conds0, Conds1), list_to_set(Conds1, Conds),
    (   Conds == [] -> When = lit(true) ; Conds = [C] -> When = C ; When = op('AND', Conds) ).

%   aux_output(+Of, +IfE, -Name): the output that holds IfE, named after the
%   output whose rules compute it (`<output>_value_<k>`); the same IF twice
%   is one output.
aux_output(_, IfE, Name) :- aux_(Name, E), E =@= IfE, !.
aux_output(Of, IfE, Name) :-
    aggregate_all(count, ( aux_(N0, _), atom_concat(Of, '_value_', P), sub_atom(N0, 0, _, _, P) ), K0),
    K is K0 + 1,
    format(atom(Name), "~w_value_~d", [Of, K]),
    assertz(aux_(Name, IfE)), assertz(aux_of_(Name, Of)).

%   foreach_expr(+Subj, +V, +Goal, +Agg, +Bs, -Expr): the relation of Goal
%   whose second thing is Subj is the collection; for a count V is the
%   member, for a sum V is the member's value; the other conditions about
%   the member are the filter, reading `$item.<field>`.
foreach_expr(Subj, V, Goal, Agg, Bs, foreach(ref(Coll), Filter, Body)) :-
    conjuncts(Goal, Cs),
    (   select(R, Cs, Rest0), R =.. [F, M, S], kind(F, relation), S == Subj
    ->  true
    ;   select(R, Cs, Rest0), R =.. [F, S, M], kind(F, relation), S == Subj
    ->  true
    ;   throw(error(rr_unsupported("an aggregate that is not over a relation of the rule's subject"), _))
    ),
    (   rule_(H0, _), functor(H0, F, 2)                % a derived relation: its base, filtered
    ->  derived_relation(F, M, Subj, Base, Extra),
        rr_name(Base, Coll), append(Extra, Rest0, Rest)
    ;   rr_name(F, Coll), Rest = Rest0
    ),
    (   Agg == count, M == V -> Body = lit(1), Rest1 = Rest
    ;   Agg == sum, select(VG, Rest, Rest1), VG =.. [VF, M2, X], M2 == M, X == V
    ->  (   rule_(VH, _), functor(VH, VF, 2)           % a value that rules derive about the member
        ->  derived_item_value(VF, Body0),             % a member without it adds nothing to the sum
            ( Body0 = if(Cs0, lit(null)) -> Body = if(Cs0, lit(0)) ; Body = Body0 )
        ;   rr_name(VF, VN), atom_concat('item.', VN, IR), Body = ref(IR)
        )
    ;   throw(error(rr_unsupported("an aggregate whose value is not a value of the member"), _))
    ),
    partition(mentions(M), Rest1, MemberGoals, Others),
    foldl(cond(Subj, '$no_value'), Others, s([], Bs, none), s(OCs0, _, _)),
    reverse(OCs0, OCs),
    maplist(item_cond(M, Bs), MemberGoals, Fs0),
    append(OCs, Fs0, Fs),
    (   Fs == [] -> Filter = none ; Fs = [Fi] -> Filter = Fi ; Filter = op('AND', Fs) ).

item_cond(M, _, G, W) :-                 % a sentence about the member that rules derive
    G =.. [F, X], X == M, kind(F, sentence), rule_(H0, _), functor(H0, F, 1), !,
    derived_item_cond(F, W).
item_cond(M, _, not(G), op('NOT', [W])) :-
    G =.. [F, X], X == M, kind(F, sentence), rule_(H0, _), functor(H0, F, 1), !,
    derived_item_cond(F, W).
item_cond(M, _, G, cmp('EQUALS', ref(R), lit(true))) :-
    G =.. [F, X], X == M, !, item_ref(F, R).
item_cond(M, _, not(G), cmp('EQUALS', ref(R), lit(false))) :-
    G =.. [F, X], X == M, !, item_ref(F, R).
item_cond(M, Bs, G, cmp('EQUALS', ref(R), E)) :-
    G =.. [F, X, V], X == M, nonvar(V), !, item_ref(F, R), value_term(V, Bs, E).
item_cond(_, _, G, _) :-
    format(string(Msg), "a condition on a member the writer does not know: ~q", [G]),
    throw(error(rr_unsupported(Msg), _)).

item_ref(F, R) :- rr_name(F, N), atom_concat('item.', N, R).

mentions(M, G) :- sub_term(X, G), X == M, !.

%   derived_item_cond(+F, -W): the rules of the sentence F, about one member,
%   as one condition on `$item`: the OR of the cases that conclude it (the
%   cases of a sentence conclude true; its default is false), with every
%   value about the member read as `$item.<field>`.
%   derived_relation(+F, +M, +S, -Base, -Conds): the one rule of the relation
%   F reads a given relation Base of the same two things; its other
%   conditions are about the member.
derived_relation(F, M, S, Base, Conds) :-
    findall(H-B, ( rule_(H0, B0), functor(H0, F, 2), copy_term(H0-B0, H-B) ), [H-B]), !,
    H =.. [F, M, S],
    strip(B, B1), conjuncts(B1, Cs),
    (   select(R, Cs, Conds0), R =.. [Base, M1, S1], M1 == M, S1 == S, kind(Base, relation),
        \+ ( rule_(H2, _), functor(H2, Base, 2) )
    ->  exclude([C]>>(C = is_a(_, _)), Conds0, Conds)
    ;   throw(error(rr_unsupported("a derived relation that does not read a given relation"), _))
    ).
derived_relation(_, _, _, _, _) :-
    throw(error(rr_unsupported("a relation concluded by more than one rule"), _)).

%   derived_item_value(+F, -Expr): the rules of the value F about one member,
%   as an IF expression on `$item`.
derived_item_value(F, E) :-
    b_setval(rr_aux_of, '$item'),          % no output of its own inside a FOREACH: inlined
    findall(Cs, ( rule_(H0, B0), functor(H0, F, 2), copy_term(H0-B0, H-B), rule_case(H, B, Cs) ), Css),
    append(Css, Cases0),
    path_tidy(Cases0, [], Cases, Default),
    itemize(if(Cases, Default), E).

derived_item_cond(F, W) :-
    b_setval(rr_aux_of, '$item'),
    findall(Cs, ( rule_(H0, B0), functor(H0, F, 1), copy_term(H0-B0, H-B), rule_case(H, B, Cs) ), Css),
    append(Css, Cases),
    findall(Wh, member(Wh-lit(true), Cases), Whs),
    (   Whs = [W0] -> true ; W0 = op('OR', Whs) ),
    itemize(W0, W).

itemize(cmp('EQUALS', ref(N), lit(B)), W) :-          % a derived sentence inside: inlined too
    kind_(F, sentence), rr_name(F, N), rule_(H0, _), functor(H0, F, 1), !,
    derived_item_cond(F, W0),
    ( B == false -> W = op('NOT', [W0]) ; W = W0 ).
itemize(ref(N), E) :-                                   % a derived value inside: inlined too
    kind_(F, value2), rr_name(F, N), rule_(H0, _), functor(H0, F, 2), !,
    derived_item_value(F, E).
itemize(ref(N), ref(R)) :- !,
    (   kind_(F, K), memberchk(K, [value2, sentence]), rr_name(F, N) -> atom_concat('item.', N, R) ; R = N ).
itemize(T, T) :- \+ compound(T), !.
itemize(T, T1) :- T =.. [Fn|As], maplist(itemize, As, As1), T1 =.. [Fn|As1].

disjuncts(or(A, B), Ds) :- !, disjuncts(A, DA), disjuncts(B, DB), append(DA, DB, Ds).
disjuncts(A, [A]).

%   A branch of a disjunction: its tests only. A branch that gives the rule
%   its value, or a value that a later condition uses, is not a test: refused.
branch_cond(Subj, Val, Bs, D, W) :-
    conjuncts(D, Cs),
    foldl(cond(Subj, Val), Cs, s([], Bs, none), s(Ws0, _, Then)),
    (   Then \== none -> throw(error(rr_unsupported("a disjunction that gives the rule its value"), _)) ; true ),
    reverse(Ws0, Ws1), list_to_set(Ws1, Ws),
    (   Ws = [W] -> true ; Ws == [] -> W = lit(true) ; W = op('AND', Ws) ).

cmp_op(le_gt, 'GREATER_THAN'). cmp_op(le_lt, 'LESS_THAN').
cmp_op(le_ge, 'GREATER_THAN_OR_EQUAL'). cmp_op(le_le, 'LESS_THAN_OR_EQUAL').
cmp_op(le_eq, 'EQUALS'). cmp_op(le_equal_to, 'EQUALS'). cmp_op(le_not_equal_to, 'NOT_EQUALS'). cmp_op(le_neq, 'NOT_EQUALS'). cmp_op(>, 'GREATER_THAN'). cmp_op(<, 'LESS_THAN').
cmp_op(>=, 'GREATER_THAN_OR_EQUAL'). cmp_op(=<, 'LESS_THAN_OR_EQUAL').

expr(X, Bs, E) :- var(X), !, ( member(Y-E, Bs), Y == X -> true ; E = unbound ).
expr(A+B, Bs, op('ADD', [EA, EB])) :- !, expr(A, Bs, EA), expr(B, Bs, EB).
expr(A-B, Bs, op('SUBTRACT', [EA, EB])) :- !, expr(A, Bs, EA), expr(B, Bs, EB).
expr(A*B, Bs, op('MULTIPLY', [EA, EB])) :- !, expr(A, Bs, EA), expr(B, Bs, EB).
expr(A/B, Bs, op('DIVIDE', [EA, EB])) :- !, expr(A, Bs, EA), expr(B, Bs, EB).
expr(floor(A), Bs, round('FLOOR', EA)) :- !, expr(A, Bs, EA).
expr(round(A), Bs, round('ROUND', EA)) :- !, expr(A, Bs, EA).
expr(A // B, Bs, round('FLOOR', op('DIVIDE', [EA, EB]))) :- !, expr(A, Bs, EA), expr(B, Bs, EB).   % integer division of non-negative amounts
expr(truncate(A), Bs, round('FLOOR', EA)) :- !, expr(A, Bs, EA).     % LE truncates only non-negative amounts here
expr(ceiling(A), Bs, round('CEIL', EA)) :- !, expr(A, Bs, EA).
expr(X, Bs, E) :- value_term(X, Bs, E).

value_term(X, Bs, E) :- var(X), !, ( member(Y-E, Bs), Y == X -> true ; E = unbound ).
value_term(yes, _, lit(true)) :- !.
value_term(no, _, lit(false)) :- !.
value_term(unknown, _, lit(null)) :- !.
value_term(date(Y, M, D), _, lit(S)) :- !, format(string(S), "~d-~|~`0t~d~2+-~|~`0t~d~2+", [Y, M, D]).
value_term(X, _, lit(X)) :- atomic(X), !.
value_term(X, _, _) :- format(string(M), "a value the writer does not know: ~q", [X]),
    throw(error(rr_unsupported(M), _)).

% ---------------------------------------------------------------- YAML

sentence_t(F, Templates) :- template_kind(F, Templates, sentence).

%   write_law(+LawId, +Defs, +Params, +Outputs, +Actions): one article per
%   document that the rules cite (`as stated in D`), in the order of their
%   first output; an output whose rules cite none, and the values computed
%   on the way for it, go with it (or to an article `1`). An article reads
%   another article's output as an `input` whose `source` is that output
%   (RegelRecht passes the parameters on), and declares the parameters and
%   definitions it reads. Each action cites its document (`legal_basis`).
write_law(LawId, Defs, Params, Outputs, Actions) :-
    format("---~n# Written by Logical English (migration/regelrecht/rr_export.pl).~n"),
    format("$schema: https://raw.githubusercontent.com/MinBZK/regelrecht/refs/tags/schema-v0.8.26/schema/v0.8.26/schema.json~n"),
    ( meta_('$id', Id) -> true ; Id = LawId ),
    ( meta_(regulatory_layer, RL) -> true ; RL = 'WET' ),
    ( meta_(valid_from, VF) -> true ; VF = '1900-01-01' ),
    ( meta_(publication_date, PD) -> true ; PD = VF ),
    format("$id: ~w~nregulatory_layer: ~w~npublication_date: '~w'~nvalid_from: '~w'~n", [Id, RL, PD, VF]),
    ( meta_(valid_to, VT) -> format("valid_to: '~w'~n", [VT]) ; true ),
    forall(( member(K, [name, bwb_id, url, gemeente_code, officiele_titel]), meta_(K, V) ),
           ( format("~w: ", [K]), scalar(V), nl )),
    format("~narticles:~n"),
    findall(N-T, ( member(F, Outputs), rr_name(F, N), member(action(N, if(Cs0, D)), Actions),
                   append(Cs0, [x-D], Cs),
                   (   tmpl_(F, Tx), sub_string(Tx, _, _, 0, "date*") -> T = date
                   ;   compared_with_text(N, Actions) -> T = string            % used as a text
                   ;   output_type(Cs, T)
                   ) ), OutTypes0),
    findall(N-T, ( member(action(N, if(Cs0, D)), Actions), aux_(N, _),       % values computed on the way
                   append(Cs0, [x-D], Cs),
                   (   member(_-lit(V), Cs), atom(V), atom_string(V, S), sub_string(S, 4, 1, _, "-"),
                       sub_string(S, 7, 1, _, "-") -> T = date
                   ;   output_type(Cs, T)
                   ) ), AuxTypes),
    append(OutTypes0, AuxTypes, OutTypes),
    findall(N-A, ( member(N-_, OutTypes), action_article(N, A) ), NAs),
    findall(A, member(_-A, NAs), As0), list_to_set(As0, Arts),
    forall(nth1(I, Arts, A),
           write_article(I, A, NAs, OutTypes, Defs, Params, Actions)).

%   article_number(+Art, -Number): `<this law>, article N` is article N
%   (the twin's citation of its own law); another citation is kept whole.
article_number(A, N) :-
    format(string(S), "~w", [A]),
    (   sub_string(S, B, _, After, ", article "), sub_string(S, 0, B, _, Law),
        ( meta_('$id', Id), atom_string(Id, Law) ; meta_(name, Nm), atom_string(Nm, Law) ; \+ meta_('$id', _) ),
        B1 is B + 10, sub_string(S, B1, After, 0, N0)
    ->  atom_string(N, N0)
    ;   N = A
    ).

%   article_url(+Art, +Number, -Url): where the article's text is: the
%   program's `the text of D is at "http..."`, the law file's article,
%   or the law's url.
article_url(A, Num, U) :-
    (   art_law_(A, Doc, _), atom_string(DA, Doc), doc_file_(DA, F), sub_atom(F, 0, _, _, http) -> U = F
    ;   doc_file_(A, F), sub_atom(F, 0, _, _, http) -> U = F
    ;   src_article_(Num, _, U0), U0 \== none -> U = U0
    ;   meta_(url, U)
    ), !.

%   strip_version_guards(+Items0, -Items): the version's dates are the
%   law's valid_from (and valid_to), not conditions: a twin's rule guarded
%   by `the calculation date is a date D and <valid_from> <= D` (and
%   `D <= <valid_to>`) loses the guard; the calculation date goes too when
%   nothing else reads it.
strip_version_guards(Items0, Items) :-
    (   meta_(valid_from, VF0) -> date_of(VF0, VF)
    ;   inferred_valid_from(Items0, VF)
    ->  %  no law version given: the latest date from which the twin's
        %  guards hold (a RuleSpec twin's `2023-10-01 <= the calculation
        %  date`), which every earlier guard is implied by (13 December 2026)
        VF = date(Y, M, D), format(atom(VFA), '~w-~|~`0t~d~2+-~|~`0t~d~2+', [Y, M, D]),
        assertz(meta_(valid_from, VFA))
    ;   VF = none
    ),
    (   meta_(valid_to, VT0) -> date_of(VT0, VT) ; VT = none ),
    (   VF == none, VT == none -> Items = Items0
    ;   ( VF \== none -> undate_tables(VF, Items0, Items1) ; Items1 = Items0 ),
        maplist(strip_rule(VF, VT), Items1, Items2),
        %  a rule whose only conditions were the version's dates is a fact
        maplist([I0, I]>>( I0 = rule(H, B, O), B == true -> I = fact(H, O) ; I = I0 ), Items2, Items)
    ).

%   undate_tables(+VF, +Items0, -Items): a table of a parameter's dated
%   versions (a key, an "in force" column of dates, the value: the RuleSpec
%   twin builder's since 11 December 2026) is, for one law version, its rows
%   in force on the law's valid_from, without the dates; its look-up
%   `the X for *a k* on *a date* is *a v* under table T` loses the date.
undate_tables(VF, Items0, Items) :-
    findall(TN-keep(Rows), ( member(table(TN, _, [_, _, _], Rows0), Items0),
                             Rows0 \== [], forall(member([_, C, _], Rows0), date_cell_cond(C)),
                             findall([K, V], ( member([K, C, V], Rows0), in_force_on(C, VF) ), Rows) ), Dated),
    (   Dated == [] -> Items = Items0
    ;   findall(F-F2, ( member(template(F, T, _), Items0), member(TN-_, Dated),
                        atom_concat(' under table ', TN, Suffix), sub_atom(T, _, _, 0, Suffix),
                        sub_atom(T, _, _, _, ' on *a date* is '),
                        atom_concat(F, '_on_valid_from', F2) ), Renames),
        maplist(undate_item(Dated, Renames), Items0, Items1),
        %  the rule that only looks the table up on the calculation date (`the
        %  X table for a k is a v if the X table for the k on the calculation
        %  date is the v under table T`) is the look-up itself
        findall(W-F2, ( member(rule(H, B, _), Items1), functor(H, W, 2),
                        strip_at_all(B, B1), conj_goals(B1, Gs),
                        select(L, Gs, Rest), compound(L), functor(L, F2, 2), memberchk(_-F2, Renames),
                        forall(member(R, Rest), R = the_calculation_date_is(_)) ), Wrappers),
        exclude(wrapper_item(Wrappers), Items1, Items2),
        maplist(undate_item([], Wrappers), Items2, Items)
    ).

wrapper_item(Ws, rule(H, _, _)) :- functor(H, W, 2), memberchk(W-_, Ws).
wrapper_item(Ws, template(W, _, _)) :- memberchk(W-_, Ws).
wrapper_item(Ws, function(W, _, _)) :- memberchk(W-_, Ws).
wrapper_item(Ws, function(W, _)) :- memberchk(W-_, Ws).

strip_at_all(V, V) :- var(V), !.
strip_at_all(le_at(G, _, _), S) :- !, strip_at_all(G, S).
strip_at_all(G, S) :- compound(G), !, G =.. [F|As], maplist(strip_at_all, As, Bs), S =.. [F|Bs].
strip_at_all(G, G).

conj_goals(V, [V]) :- var(V), !.
conj_goals(and(A, B), Gs) :- !, conj_goals(A, GA), conj_goals(B, GB), append(GA, GB, Gs).
conj_goals(G, [G]).

date_cell_cond(cond(E)) :- date_cond(E).
date_cond(_-date(_, _, _)) :- !.
date_cond(and(A, B)) :- date_cond(A), date_cond(B).

in_force_on(cond(E), VF) :- in_force_e(E, VF).
in_force_e(and(A, B), VF) :- !, in_force_e(A, VF), in_force_e(B, VF).
in_force_e(Op-Dt, VF) :-
    date_key(VF, KV), date_key(Dt, KD),
    (   memberchk(Op, [>=]) -> KV @>= KD
    ;   memberchk(Op, [>]) -> KV @> KD
    ;   memberchk(Op, [=<, <=]) -> KV @=< KD
    ;   memberchk(Op, [<]) -> KV @< KD
    ).
date_key(date(Y, M, D), Y-M-D).

undate_item(Dated, _, table(TN, O, [C1, _, C3], _), table(TN, O, [C1, C3], Rows)) :-
    memberchk(TN-keep(Rows), Dated), !.
undate_item(_, Renames, template(F, T0, A), template(F2, T, A)) :-
    memberchk(F-F2, Renames), !,
    atomic_list_concat(Parts, ' on *a date* is ', T0), atomic_list_concat(Parts, ' is ', T).
undate_item(_, Renames, rule(H, B0, O), rule(H, B, O)) :- !, undate_goal(Renames, B0, B).
undate_item(_, _, I, I).

undate_goal(_, V, V) :- var(V), !.
undate_goal(Rs, G0, G) :-
    compound(G0), G0 =.. [F, K, _, V], memberchk(F-F2, Rs), !, G =.. [F2, K, V].
undate_goal(Rs, G0, G) :-
    compound(G0), G0 =.. [F, K, V], memberchk(F-F2, Rs), !, G =.. [F2, K, V].
undate_goal(Rs, G0, G) :-
    compound(G0), !, G0 =.. [F|As0], maplist(undate_goal(Rs), As0, As), G =.. [F|As].
undate_goal(_, G, G).

date_le(date(Y1, M1, D1), date(Y2, M2, D2)) :- ( Y1-M1-D1 ) @=< ( Y2-M2-D2 ).

%   The lower bounds of the calculation date in the rules' guards, the
%   latest of them; fails when there is none or a guard has an upper bound.
inferred_valid_from(Items, VF) :-
    findall(Dt, ( member(rule(_, B, _), Items), sub_term(G, B), compound(G),
                  G = le_le(Dt, X), var(X), Dt = date(_, _, _) ), Dts),
    Dts \== [],
    \+ ( member(rule(_, B, _), Items), sub_term(G, B), compound(G), G = le_le(X, date(_, _, _)), var(X) ),
    max_member(VF, Dts).

date_of(S, date(Y, M, D)) :- split_string(S, "-", "", [Y0, M0, D0]), maplist(number_string, [Y, M, D], [Y0, M0, D0]).

strip_rule(VF, VT, rule(H, B0, O), rule(H, B, O)) :- !,
    cd_vars(B0, [], Ds),                              % (not findall/3: it would copy the variables)
    strip_goal(VF, VT, Ds, B0, B1),
    (   Ds = [D], occurrences_of_var(D, B1, 1), occurrences_of_var(D, H, 0)
    ->  strip_cd(D, B1, B2)
    ;   B2 = B1
    ),
    simplify_true(B2, B).
strip_rule(_, _, I, I).

cd_vars(G, Ds0, Ds) :-
    (   var(G) -> Ds = Ds0
    ;   G = the_calculation_date_is(D), var(D) -> Ds = [D|Ds0]
    ;   compound(G) -> G =.. [_|As], foldl(cd_vars, As, Ds0, Ds)
    ;   Ds = Ds0
    ).

strip_goal(VF, VT, Ds, G0, G) :-
    (   var(G0) -> G = G0
    ;   G0 = le_at(X, _, _), guard(VF, VT, Ds, X) -> G = true
    ;   guard(VF, VT, Ds, G0) -> G = true
    ;   compound(G0), G0 = and(A0, B0) -> strip_goal(VF, VT, Ds, A0, A), strip_goal(VF, VT, Ds, B0, B), G = and(A, B)
    ;   G0 = le_at(X0, P1, P2), X0 = and(_, _) -> strip_goal(VF, VT, Ds, X0, X), G = le_at(X, P1, P2)
    ;   G = G0
    ).

guard(VF, _, Ds, le_le(Dt, D)) :- VF \== none, date_le(Dt, VF), var(D), member(D1, Ds), D1 == D, !.
guard(_, VT, Ds, le_le(D, Dt)) :- VT \== none, Dt == VT, var(D), member(D1, Ds), D1 == D, !.

strip_cd(D, G0, G) :-
    (   var(G0) -> G = G0
    ;   ( G0 = le_at(the_calculation_date_is(X), _, _) ; G0 = the_calculation_date_is(X) ), X == D -> G = true
    ;   G0 = and(A0, B0) -> strip_cd(D, A0, A), strip_cd(D, B0, B), G = and(A, B)
    ;   G0 = le_at(X0, P1, P2), X0 = and(_, _) -> strip_cd(D, X0, X), G = le_at(X, P1, P2)
    ;   G = G0
    ).

simplify_true(G0, G) :-
    (   var(G0) -> G = G0
    ;   G0 = and(A0, B0) -> simplify_true(A0, A), simplify_true(B0, B),
        ( A == true -> G = B ; B == true -> G = A ; G = and(A, B) )
    ;   G0 = le_at(X0, P1, P2), X0 = and(_, _) -> simplify_true(X0, X), ( X == true -> G = true ; G = le_at(X, P1, P2) )
    ;   G = G0
    ).

action_article(N, A) :-
    (   aux_of_(N, Of) -> action_article(Of, A)
    ;   out_doc_(N, A) -> true
    ;   A = '1'
    ).

write_article(I, A, NAs, OutTypes, Defs, Params, Actions) :-
    findall(N, member(N-A, NAs), Ns),
    findall(action(N, If), ( member(action(N, If), Actions), memberchk(N, Ns) ), Acts),
    findall(R, ( sub_term(ref(R), Acts), atom(R) ), Rs0), sort(Rs0, Rs),
    findall(param(N, T), ( member(param(N, T), Params), once(( memberchk(N, Rs) ; I == 1 )) ), Ps),
    findall(N-V, ( member(N-V, Defs), memberchk(N, Rs) ), Ds),
    findall(N-T, ( member(N, Rs), \+ memberchk(N, Ns), member(N-T, OutTypes) ), Ins),
    article_number(A, Num),
    format("  - number: "), scalar(Num), nl,
    (   article_url(A, Num, Url) -> format("    url: "), scalar(Url), nl ; true ),
    format("    text: |~n"),
    (   src_article_(Num, ST, _), ST \== ""          % the article's own text, from the law file the twin came from
    ->  split_string(ST, "\n", "", SLs), forall(member(SL, SLs), format("      ~w~n", [SL]))
    ;   \+ art_law_(A, _, _)                    % outputs whose rules cite no document
    ->  format("      (The rules of the program that cite no document.)~n")
    ;   art_law_(A, Doc, Loc),
        (   Loc == none -> format("      ~w~n", [Doc]) ; format("      ~w, ~w~n", [Doc, Loc]) ),
        forall(art_quote_(A, Q), format("~n      > ~w~n", [Q])),          % the passages the rules quote
        (   atom_string(DA, Doc), doc_file_(DA, File) -> format("~n      The text is in ~w.~n", [File]) ; true )
    ),
    format("    machine_readable:~n"),
    (   Ds == [] -> true
    ;   format("      definitions:~n"),
        forall(member(N-V, Ds), ( format("        ~w:~n          value: ", [N]), scalar(V), nl ))
    ),
    format("      execution:~n"),
    (   Ps == [] -> true
    ;   format("        parameters:~n"),
        forall(member(param(N, T), Ps),
               format("          - name: ~w~n            type: ~w~n            nullable: true~n            required: false~n", [N, T]))
    ),
    (   Ins == [] -> true
    ;   format("        input:~n"),
        forall(member(N-T, Ins),
               format("          - name: ~w~n            type: ~w~n            nullable: true~n            source:~n              output: ~w~n", [N, T, N]))
    ),
    format("        output:~n"),
    forall(( member(N, Ns), member(N-T, OutTypes) ),
           format("          - name: ~w~n            type: ~w~n            nullable: true~n", [N, T])),
    format("        actions:~n"),
    forall(member(action(N, if(Cs, D)), Acts),
           ( format("          - output: ~w~n", [N]),
             (   A \== '1', \+ aux_(N, _), art_law_(A, Doc, Loc)   % a value computed on the way: its output's article says it
             ->  (   Loc == none -> format("            legal_basis: {article: "), scalar(Doc), format("}~n")
                 ;   format("            legal_basis: {law: "), scalar(Doc), format(", article: "), scalar(Loc), format("}~n")
                 )
             ;   true
             ),
             format("            value:~n"),
             write_if(Cs, D, 26) )).

%   compared_with_text(+N, +Actions): some condition compares $N with a text.
compared_with_text(N, Actions) :-
    sub_term(cmp(_, ref(N), lit(V)), Actions), ( atom(V) ; string(V) ),
    \+ memberchk(V, [true, false, null]), \+ ( atom_string(V, S), sub_string(S, 4, 1, _, "-") ), !.

output_type(Cs, T) :-
    (   forall(member(_-Th, Cs), ( Th = lit(V), memberchk(V, [true, false, null]) )) -> T = boolean
    ;   member(_-lit(V), Cs), atomic(V), \+ number(V), atom_string(V, S), sub_string(S, 4, 1, _, "-"),
        sub_string(S, 7, 1, _, "-"), string_length(S, 10) -> T = date               % a date
    ;   member(_-lit(V), Cs), ( atom(V) ; string(V) ), \+ memberchk(V, [true, false, null]),
        \+ ( atom_string(V, S), sub_string(S, 4, 1, _, "-") ) -> T = string     % a text, not a date
    ;   member(_-ref(N), Cs), ptype_(N, string) -> T = string
    ;   T = number
    ).

write_if([], D, I) :- !, write_expr(D, I).
write_if(Cs, D, I) :-
    ind(I), format("operation: IF~n"), ind(I), format("cases:~n"),
    I2 is I + 2, I8 is I + 8,                % keys of a `- ` item align two columns after the dash
    forall(member(W-Th, Cs),
           ( ind(I2), format("- when:~n"), write_expr(W, I8),
             ind(I2), format("  then:"), write_value(Th, I8) )),
    ind(I), format("default:"), write_value(D, I + 2).

write_value(lit(V), _) :- !, format(" "), scalar(V), nl.
write_value(ref(N), _) :- !, format(" $~w~n", [N]).
write_value(E, I0) :- I is I0, nl, write_expr(E, I).

write_expr(lit(true), I) :- !, ind(I), format("operation: EQUALS~n"), ind(I), format("subject: 1~n"), ind(I), format("value: 1~n").
write_expr(E, I) :- flow(E, Text), !, ind(I), format("~s~n", [Text]).   % one line: RegelRecht's 1 MB limit
write_expr(cmp(Op, S, V), I) :- !,
    ind(I), format("operation: ~w~n", [Op]),
    ind(I), format("subject:"), write_value(S, I + 2),
    ind(I), format("value:"), write_value(V, I + 2).
write_expr(op('NOT', [E]), I) :- !,
    ind(I), format("operation: NOT~n"), ind(I), format("value:~n"), I2 is I + 2, write_expr(E, I2).
write_expr(op(Op, Es), I) :- memberchk(Op, ['AND', 'OR']), !,
    ind(I), format("operation: ~w~n", [Op]), ind(I), format("conditions:~n"),
    I2 is I + 2, I4 is I + 4,
    forall(member(E, Es),
           (   E \= lit(true), flow(E, Text)            % `- {…}` on one line: the 1 MB limit
           ->  ind(I2), format("- ~s~n", [Text])
           ;   ind(I2), format("-~n"), write_expr(E, I4)
           )).
write_expr(op(Op, Es), I) :- !,
    ind(I), format("operation: ~w~n", [Op]), ind(I), format("values:~n"),
    I2 is I + 2, I4 is I + 4,
    forall(member(E, Es), ( ind(I2), format("-"), write_value(E, I4) )).
write_expr(if(Cs, D), I) :- !, write_if(Cs, D, I).
write_expr(date_add(D, Unit, N), I) :- !,
    ind(I), format("operation: DATE_ADD~n"),
    ind(I), format("date:"), write_value(D, I + 2),
    ind(I), format("~w:", [Unit]), write_value(N, I + 2).
write_expr(in(E, L), I) :- !,
    ind(I), format("operation: IN~n"),
    ind(I), format("subject:"), write_value(E, I + 2),
    ind(I), format("values:~n"),
    forall(member(V, L), ( ind(I + 2), format("- "), scalar(V), nl )).
write_expr(round(Op, E), I) :- !,
    ind(I), format("operation: ~w~n", [Op]),
    ind(I), format("precision: 0~n"),
    ind(I), format("value:"), write_value(E, I + 2).
write_expr(foreach(Coll, Filter, Body), I) :- !,
    ind(I), format("operation: FOREACH~n"),
    ind(I), format("collection:"), write_value(Coll, I + 2),
    ind(I), format("as: item~n"),
    (   Filter == none -> true
    ;   ind(I), format("filter:~n"), I2 is I + 2, write_expr(Filter, I2)
    ),
    ind(I), format("body:"), write_value(Body, I + 2),
    ind(I), format("combine: ADD~n").
write_expr(date_diff(F, T, U), I) :- !,
    ind(I), format("operation: DATE_DIFF~n"),
    ind(I), format("from:"), write_value(F, I + 2),
    ind(I), format("to:"), write_value(T, I + 2),
    ind(I), format("in: ~w~n", [U]).
write_expr(ref(N), I) :- !, ind(I), format("$~w~n", [N]).
write_expr(lit(V), I) :- !, ind(I), scalar(V), nl.
write_expr(E, _) :-                       % never write_value again: that loops
    format(string(M), "a value the writer cannot write: ~q", [E]),
    throw(error(rr_unsupported(M), _)).

%   flow(+Expr, -Text): a comparison of simple values (or its NOT) in YAML flow style.
flow(cmp(Op, S, V), T) :-
    flow_value(S, TS), flow_value(V, TV), !,
    format(string(T), "{operation: ~w, subject: ~s, value: ~s}", [Op, TS, TV]).
flow(op('NOT', [E]), T) :-
    flow(E, TE), !,
    format(string(T), "{operation: NOT, value: ~s}", [TE]).

flow_value(ref(N), T) :- !, format(string(T), "$~w", [N]).
flow_value(lit(V), T) :- with_output_to(string(T), scalar(V)).

scalar(null) :- !, format("null").
scalar(true) :- !, format("true").
scalar(false) :- !, format("false").
scalar(V) :- number(V), !, format("~w", [V]).
scalar(V) :- format(string(S), "~w", [V]), split_string(S, "'", "", Parts),
    atomic_list_concat(Parts, "''", Q), format("'~w'", [Q]).        % a quote is written twice

ind(I0) :- I is I0 // 2, forall(between(1, I, _), put_char(' ')).   % one space a level: RegelRecht's 1 MB limit

% ---------------------------------------------------------------- Gherkin

write_feature(LawId, Templates, Scenarios, Queries) :-
    format("Feature: ~w, written by Logical English~n~n", [LawId]),
    findall(F, ( member(F-_, Templates), kind(F, sentence) ), Sentences0), list_to_set(Sentences0, Sentences),
    forall(member(scenario(Name, Ss, _), Scenarios),
           (   scenario_subjects(Ss, Templates, Subjects), Subjects = [_, _|_]
           ->  forall(member(S, Subjects),
                      ( format(atom(NameS), "~w_~w", [Name, S]),
                        write_scenario(LawId, Templates, Sentences, Queries, NameS, Ss, S, about(S, Subjects)) ))
           ;   main_subject(Ss, Templates, Main),
               write_scenario(LawId, Templates, Sentences, Queries, Name, Ss, Main, all)
           )).

%   scenario_subjects(+Facts, +Templates, -Subjects): the things of a scenario
%   about several (customers, say) that its expected answers name, each
%   written as a Gherkin scenario of its own (RegelRecht evaluates a law for
%   one subject at a time). [] or one thing: the scenario is written whole.
scenario_subjects(Ss, Templates, Subjects) :-
    findall(X, ( scenario_fact(Ss, G), G =.. [F, X|_], atom(X), memberchk(F-_, Templates),
                 \+ template_kind(F, Templates, relation), \+ template_kind(F, Templates, value1),
                 \+ member_thing(Ss, Templates, X) ), Xs0),
    sort(Xs0, Xs),
    include(named_by_an_answer(Ss), Xs, Subjects).

named_by_an_answer(Ss, X) :-
    member(expects(_, Answers, _), Ss), member(A, Answers), answer_names(A, X), !.

answer_names(A, X) :- split_string(A, " ", "", Ws), atom_string(X, XS), memberchk(XS, Ws).

about_or_none(S, Subjects, A) :- ( answer_names(A, S) -> true ; \+ ( member(S2, Subjects), answer_names(A, S2) ) ).

%   write_scenario(..., +Name, +Facts, +Main, +Which): Which = all, or
%   about(S, Subjects): only the expectations that name S or no subject.
write_scenario(LawId, Templates, Sentences, Queries, Name, Ss, Main, Which) :-
    (   scenario_fact(Ss, the_calculation_date_is(date(Y, M, D)))
    ->  format(string(Date), "~d-~|~`0t~d~2+-~|~`0t~d~2+", [Y, M, D])
    ;   Date = "2024-06-01"
    ),
    format("  Scenario: ~w~n    Given the calculation date is \"~w\"~n    Given the following parameters:~n", [Name, Date]),
    forall(( scenario_fact(Ss, G), G =.. [F, V], kind(F, value1) ),
           ( rr_name(F, N), value_term(V, [], lit(X)), format("      | ~w | ", [N]), cell(N, X), format(" |~n") )),
    forall(( scenario_fact(Ss, G), G =.. [F, X0, V], kind(F, value2), X0 == Main ),
           ( rr_name(F, N), value_term(V, [], lit(X)), format("      | ~w | ", [N]), cell(N, X), format(" |~n") )),
    %  a value that the scenario does not state is null (absent), not "not given" (unknown)
    forall(( ptype_(N, Ty), \+ memberchk(Ty, [boolean, array]),
             member(F-_, Templates), rr_name(F, N), memberchk(K, [value1, value2]), kind(F, K),
             \+ ( scenario_fact(Ss, G), functor(G, F, _), ( K == value1 ; arg(1, G, X1), X1 == Main ) ) ),
           format("      | ~w | null |~n", [N])),
    forall(( member(F-_, Templates), kind(F, relation), \+ output_(F) ),
           ( rr_name(F, N), relation_records(Ss, F, Recs),
             format("      | ~w | ~w |~n", [N, Recs]) )),
    forall(member(F, Sentences),
           ( rr_name(F, N),
             ( scenario_fact(Ss, G), G =.. [F, Who], Who == Main -> X = true ; X = false ),
             ( \+ rule_concludes(F) -> format("      | ~w | ~w |~n", [N, X]) ; true ) )),
    forall(( member(F-_, Templates), kind(F, prop), \+ rule_concludes(F) ),
           ( rr_name(F, N), ( scenario_fact(Ss, F) -> X = true ; X = false ),
             format("      | ~w | ~w |~n", [N, X]) )),
    forall(member(expects(Q, Answers0, _), Ss),
           ( (   Which = about(S, Subjects)
             ->  include(about_or_none(S, Subjects), Answers0, Answers)
             ;   Answers = Answers0
             ),
             (   Answers == [], Answers0 \== [] -> true
             ;   feature_expects(LawId, Q, Answers, Queries)
             ) )),
    nl.

%   relation_records(+Facts, +F, -Json): the members of relation F as a JSON
%   array of records, each with the member's attributes (sentences true or
%   false, values when stated).
relation_records(Ss, F, Json) :-
    findall(M, ( scenario_fact(Ss, G), G =.. [F, A, B], ( subject_first(F) -> M = B ; M = A ) ), Ms),
    findall(Rec, ( member(M, Ms),
                   findall(K-V, ( attr_(A), rr_name(A, K),
                                  (   kind(A, sentence) -> ( scenario_fact(Ss, G1), G1 =.. [A, M] -> V = true ; V = false )
                                  ;   scenario_fact(Ss, G2), G2 =.. [A, M, V0], value_term(V0, [], lit(V))
                                  ) ), KVs),
                   dict_pairs(Rec, _, KVs) ), Recs),
    with_output_to(string(Json), json_write_dict(current_output, Recs, [width(0)])).

%   subject_reads(+F): a rule outside the members' rules reads F (so the subject has it too).
subject_reads(F) :- output_(O), rule_(H, B), functor(H, O, _), sub_term(G, B), compound(G), functor(G, F, _), !.

%   main_subject(+Facts, +Templates, -S): the thing that is not a member of a
%   relation with the most facts; facts about any other thing are left out
%   (a parameter has no subject).
main_subject(Ss, Templates, S) :-
    findall(X, ( scenario_fact(Ss, G), G =.. [F, X|_], memberchk(F-_, Templates),
                 \+ template_kind(F, Templates, relation), \+ template_kind(F, Templates, value1),
                 \+ member_thing(Ss, Templates, X) ), Xs),
    (   Xs == [] -> S = '$none'
    ;   msort(Xs, Sorted), clumped(Sorted, Counts),
        findall(N-X, member(X-N, Counts), NXs), max_member(_-S, NXs)
    ).

rule_concludes(F) :- kind_(F, _), clause(output_(F), true).

feature_expects(LawId, Q, [], Queries) :-
    member(Q-G, Queries), ( functor(G, F, 1), kind(F, sentence) ; atom(G), F = G, kind(F, prop) ), !,
    rr_name(F, N),
    format("    When I evaluate \"~w\" of \"~w\"~n    Then output \"~w\" is false~n", [N, LawId, N]).
feature_expects(LawId, Q, Answers, Queries) :-
    forall(member(A, Answers), feature_expect(LawId, Q, A, Queries)).

% "the minimum distance in centimetres of p is 100" -> output minimum_distance_in_centimetres, 100
feature_expect(LawId, _, A, _) :-
    split_string(A, " ", "", Ws),
    append(Pre, ["of", _, "is", V], Ws), Pre = ["the"|NWs], !,
    atomic_list_concat(NWs, '_', N),
    expect_line(LawId, N, V).
feature_expect(LawId, Q, A, Queries) :-
    member(Q-G, Queries), functor(G, F, Ar), rr_name(F, N), !,
    (   Ar == 1, kind(F, sentence) -> expect_line(LawId, N, "yes")
    ;   Ar == 0, kind(F, prop) -> expect_line(LawId, N, "yes")
    ;   split_string(A, " ", "", Ws), last(Ws, V), expect_line(LawId, N, V)
    ).
feature_expect(_, _, A, _) :- format("    # not written: ~w~n", [A]).

expect_line(LawId, N, V0) :-
    (   split_string(V0, ",", "", [A, B]), number_string(_, A), number_string(_, B)   % a decimal comma
    ->  atomics_to_string([A, ".", B], V)
    ;   V = V0
    ),
    format("    When I evaluate \"~w\" of \"~w\"~n", [N, LawId]),
    (   V == "yes" -> format("    Then output \"~w\" is true~n", [N])
    ;   V == "no" -> format("    Then output \"~w\" is false~n", [N])
    ;   V == "unknown" -> format("    Then output \"~w\" is unknown~n", [N])
    ;   format("    Then output \"~w\" equals ~w~n", [N, V])
    ).

plain(X) :- ( X == null -> write(null) ; write(X) ).

%   A number given to a parameter of type string is a text: a quoted cell.
cell(N, X) :-
    (   ptype_(N, string), ( number(X) ; atomic(X), atom_number(X, _) ) -> format("\"~w\"", [X])
    ;   plain(X)
    ).

% "the minimum distance in centimetres of p is 100" -> output minimum_distance_in_centimetres, 100
feature_expect(LawId, A) :-
    split_string(A, " ", "", Ws),
    append(Pre, ["of", _, "is", V], Ws), Pre = ["the"|NWs], !,
    atomic_list_concat(NWs, '_', N),
    format("    When I evaluate \"~w\" of \"~w\"~n", [N, LawId]),
    (   V == "yes" -> format("    Then output \"~w\" is true~n", [N])
    ;   V == "no" -> format("    Then output \"~w\" is false~n", [N])
    ;   V == "unknown" -> format("    Then output \"~w\" is unknown~n", [N])
    ;   format("    Then output \"~w\" equals ~w~n", [N, V])
    ).
feature_expect(_, A) :- format("    # not written: ~w~n", [A]).
