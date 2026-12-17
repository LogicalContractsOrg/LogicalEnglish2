/** <module> RegelRecht laws as Logical English twins (Phase 3d, step 2)

    A law of the pinned corpus (rr_reader.pl's IR) is lowered to rules in
    the shape of RuleSpec, as the Catala translator does, and the twin
    builder of migration/rulespec writes the program, its ledger and its
    scenarios:

      - a parameter → an input (`kind: input`), its type a RuleSpec dtype
        (boolean → Judgment, string → Text, date → Date, number → Decimal);
      - an output and its action → a derived rule whose formula is the
        action's expression (`IF` → `if … elif …`, comparisons, `AND`,
        `OR`, `NOT`, arithmetic, `MIN`, `MAX`, `ROUND`, `FLOOR` and
        `CEIL` with their precision, `IN`); a definition → a derived rule with a constant;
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
:- use_module(library(sha)).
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

:- dynamic lib_/2, upload_law_/3, missing_law_/1, built_with_pending_/1.     % (upload_law_: File ▸ Open's own files, rr_import.pl)                     % lib_(File, Info): a cited law, lowered on its own
:- thread_local unit_suffix_/2, out_expr_/3, neg_done_/1, optional_/1, residue_in_/2, extra_rule_/1, list_ent_/3, item_field_/4, dep_/2, residue_out_/1, bridge_/3, strip_/1, include_/1, presence_/1, field_input_/3, cited_file_/1, overr_/2, module_name_/1, gname_/3, alias_/3, kind_/2, dtype_/2, tri_/1, list_def_/3, input_of_/2, inst_ctx_/3, inst_input_/1, inst_done_/1, null_tested_/1, assum_/1, judged_/1, list_alias_/2.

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
%   Module: the RuleSpec module dict of the law alone; Tests: the test cases
%   (dicts) and the count of expectations left out, tests(Cases, LeftOut).
%   A law it cites (`source: regulation`) is a twin of its own, which the
%   law's twin includes: it is lowered first, on its own (lib_/2), and the
%   law reads its names as that lowering made them, so the two twins say the
%   same templates. Throws rr_twin_refused(Reason) for a law the lowering
%   cannot write.
lower_law(LawFile, Id, Module, Tests) :-
    law_corpus(LawFile, C), nb_setval(rr_corpus, C),
    direct_cited(LawFile, RFs),
    forall(( member(RF, RFs), \+ pending_implementer(LawFile, RF) ), ensure_lib(RF)),
    nb_setval(rr_corpus, C),                    % (again: a cited law's lowering set it)
    lower_one(LawFile, RFs, Id, Module, Tests).

%   direct_cited(+File, -Files): the laws its inputs read, each the version
%   in force at the law's own date (or its latest one).
%   Every version of a cited law in the law's corpus is included, not only
%   the one in force at the citing law's valid_from: each version's rules
%   hold from its valid_from to the day before the next version, so the
%   case's calculation date picks the version when the twin runs, as
%   RegelRecht's engine picks it by the reference date. The implementing
%   regulations of the law's open terms (`implements:`, every version) are
%   read the same way.
direct_cited(F, RFs) :-
    read_law(F, law(Meta, _)),
    law_valid_from(F, Meta, VF),
    findall(RF, ( cited_of(F, VF, RF0), other_versions(RF0, RF) ), RFs0),
    findall(RF, ( implementer(F, _, _, RF0), other_versions(RF0, RF) ), RFs1),
    append(RFs0, RFs1, RFs2),
    sort(RFs2, RFs).

%   other_versions(+File, -Version): File, or another version of its law in
%   the same corpus (a law of an upload or not in the index: File alone).
other_versions(F, V) :-
    (   catch(rr_oracle:law_index_ready, _, fail), rr_oracle:law_index(Id, _, F), law_corpus(F, C), C \== none
    ->  findall(F1, ( rr_oracle:law_index(Id, _, F1), law_corpus(F1, C) ), Vs0), sort(Vs0, Vs), member(V, Vs)
    ;   V = F
    ).

%   implementer(+LawFile, -Term, -ImplId, -ImplFile): a regulation of the
%   law's corpus that fills one of its open terms (`implements: {law: L,
%   open_term: T}`, RFC-003).
:- dynamic impl_index_/4, impl_index_built_/0.
implementer(F, T, IId, IF) :-
    read_law(F, law(Meta, _)), get_dict(id, Meta, L0), atom_string(L, L0),
    law_corpus(F, C),
    impl_index_ready,
    impl_index_(L, T, IId, IF), law_corpus(IF, C).

impl_index_ready :- impl_index_built_, !.
impl_index_ready :-
    law_files(Fs),
    forall(( member(F, Fs), catch(read_law(F, law(M, As)), _, fail), get_dict(id, M, I0), atom_string(I, I0),
             member(article(_, _, MR), As), MR \== none, member(Im, MR.implements), is_dict(Im),
             get_dict(law, Im, L0), get_dict(open_term, Im, T0), atom_string(L, L0), atom_string(T, T0) ),
           assertz(impl_index_(L, T, I, F))),
    assertz(impl_index_built_).

%   A law that names itself as the regulation of an input (`regulation:
%   wet_inkomstenbelasting_2001` inside that law, for its own box1_inkomen)
%   reads its own output: no law is cited, and there is no cycle
%   (input_alias/3 reads the output by its name).
cited_of(F, VF, RF) :-
    read_law(F, law(Meta, Arts)), get_dict(id, Meta, Own0), atom_string(Own, Own0),
    member(article(_, _, MR), Arts), MR \== none, member(I, MR.inputs), get_dict(source, I, S), is_dict(S),
    get_dict(regulation, S, R0), R0 \== null, atom_string(R, R0), R \== Own, cited_file(R, VF, RF).

%   A law it reads: among the files of an upload first (the version in
%   force at Date, or the latest), then in the pinned corpus. A law found in
%   neither: what the law reads from it is an input (missing_law_/1).
cited_file(R, Date, F) :-
    (   findall(VF-F0, ( upload_law_(R, VF, F0), VF @=< Date ), C1), C1 \== [] -> max_member(_-F, C1)
    ;   findall(VF-F0, upload_law_(R, VF, F0), C2), C2 \== [] -> max_member(_-F, C2)
    ;   nb_current(rr_corpus, C), C \== none, same_corpus_law(R, C, Date, F) -> true
    ;   nb_current(rr_corpus, C), C \== none, same_corpus_law(R, C, "9999-12-31", F) -> true
    ;   nb_current(rr_corpus, C), C \== none -> ( missing_law_(R) -> true ; assertz(missing_law_(R)) ), fail
    ;   catch(corpus_law_file(R, Date, F), _, fail) -> true
    ;   catch(corpus_law_file(R, "9999-12-31", F), _, fail) -> true
    ;   ( missing_law_(R) -> true ; assertz(missing_law_(R)) ), fail
    ).

%   The two corpora of the pinned commit are two test corpora, which
%   RegelRecht's engine never loads together: corpus/regulation (central)
%   and corpus/demo/regulation (demo). A law reads, and is versioned,
%   within its own corpus only (rr_corpus: the corpus of the law being
%   built; none in an upload).
law_corpus(F, C) :- ( sub_atom(F, _, _, _, '/corpus/demo/') -> C = demo ; sub_atom(F, _, _, _, '/corpus/regulation/') -> C = central ; C = none ).

same_corpus_law(R, C, Date, F) :-
    catch(rr_oracle:law_index_ready, _, fail),
    findall(VF-F0, ( rr_oracle:law_index(R, VF, F0), law_corpus(F0, C), VF @=< Date ), Cs), Cs \== [],
    max_member(_-F, Cs).

%   ensure_lib(+File): the law of File lowered on its own (once).
ensure_lib(F) :- lib_(F, _), !.
ensure_lib(F) :-
    assertz(lib_(F, pending)),                              % (a law that cites itself: refused below)
    catch(( lower_law(F, Id, Module, Tests), snapshot(F, Id, Module, Tests, Info) ),
          rr_twin_refused(Why), Info = refused(Why)),
    retractall(lib_(F, _)), assertz(lib_(F, Info)),
    %  its twin, at once (the state of its lowering is the current one)
    (   Info = lib(_, _, _, _, _, _, _, _, _, tests(Cases, Left))
    ->  catch(build(F, Id, Module, Cases, Left), E, print_message(error, E))
    ;   Info = refused(W) -> format("refused ~w: ~w~n", [F, W])
    ;   true
    ),
    lower_implementers(F).

%   What a law's own lowering made: its names and their kinds, types, its
%   yes-or-no inputs of three values, the fields of records it reads, and
%   the inputs its module declares (its own and those of the twins it
%   includes).
snapshot(F, Id, Module, Tests, lib(LawId, VF, Names, Types, Tris, Fields, Inputs-Deps-Residue, Id, Module, Tests)) :-
    findall(G-Rs, dep_(G, Rs), Deps), findall(G, residue_out_(G), Residue),
    atom_concat('rr:', LawId, Id),
    read_law(F, law(Meta, _)), law_valid_from(F, Meta, VF1), atom_string(VF, VF1),
    findall(N-G-K, ( gname_(LawId, N, G), kind_(G, K) ), Names),
    findall(G-T, ( member(_-G-_, Names), dtype_(G, T) ), Types0),
    findall(R, ( member(R, Module.rules), get_dict(kind, R, input) ), InRs),
    findall(G-R, ( member(R, InRs), get_dict(name, R, G0), atom_string(G, G0) ), Inputs),       % (whole: an entity too)
    findall(G-T, ( member(G-R, Inputs), get_dict(dtype, R, T) ), ITypes),
    append(Types0, ITypes, Types),
    findall(G, tri_(G), Tris00), findall(opt(G), optional_(G), Opts), append(Tris00, Opts, Tris0), findall(pres(G), presence_(G), Pres),
    findall(list(G, E, M), list_ent_(G, E, M), Lists), findall(item(E, Fd, FG, T), item_field_(E, Fd, FG, T), Items),
    findall(ovr(L, N), overr_(L, N), Ovr),
    findall(assum(G), assum_(G), Assum0), findall(judged(G), judged_(G), Jud),
    findall(lalias(G, LG), list_alias_(G, LG), LAs), append([Assum0, Jud, LAs], Assum),
    append([Tris0, Pres, Lists, Items, Ovr, Assum], Tris),
    findall(G-BF-T, field_input_(G, BF, T), Fields).

lower_one(LawFile, RFs, Id, Module, tests(Cases, LeftOut)) :-
    read_law(LawFile, law(Meta, Arts)),
    get_dict(id, Meta, LawId0), atom_string(LawId, LawId0),
    atom_concat('rr:', LawId, Id),
    nb_setval(rr_cur_law, LawId),
    law_valid_from(LawFile, Meta, VF),
    law_until(LawId, VF, Until), nb_setval(rr_until, Until),
    ( earliest_version(LawFile, LawId, VF) -> nb_setval(rr_open_start, true) ; nb_setval(rr_open_start, false) ),
    law_citations(LawFile, LawId, Arts),
    ( get_dict(name, Meta, Nm0), \+ sub_atom(Nm0, 0, 1, _, '#') -> format(string(Title), "~w", [Nm0]) ; format(string(Title), "~w", [LawId]) ),
    retractall(gname_(_, _, _)), retractall(alias_(_, _, _)), retractall(kind_(_, _)), retractall(dtype_(_, _)),
    retractall(tri_(_)), retractall(optional_(_)), retractall(list_def_(_, _, _)), retractall(input_of_(_, _)), retractall(module_name_(_)), retractall(overr_(_, _)), retractall(cited_file_(_)), retractall(field_input_(_, _, _)), retractall(presence_(_)),
    retractall(bridge_(_, _, _)), retractall(strip_(_)), retractall(include_(_)),
    retractall(dep_(_, _)), retractall(residue_out_(_)), retractall(residue_in_(_, _)),
    retractall(extra_rule_(_)), retractall(list_ent_(_, _, _)), retractall(item_field_(_, _, _, _)),
    retractall(inst_ctx_(_, _, _)), retractall(inst_input_(_)), retractall(inst_done_(_)), retractall(null_tested_(_)), retractall(assum_(_)), retractall(judged_(_)), retractall(list_alias_(_, _)),
    nb_setval(rr_item, none), nb_setval(rr_noas, false),
    findall(A-MR, ( member(article(A, _, MR), Arts), MR \== none ), AMRs0),
    (   AMRs0 == [] -> throw(rr_twin_refused("no article has machine_readable")) ; true ),
    %  the laws it reads, as their own lowerings named them
    forall(( member(RF, RFs), \+ pending_implementer(LawFile, RF) ), cited_names(RF, true)),
    %  an open term that a regulation fills reads that regulation's output
    implementer_terms(LawFile, LawId, AMRs0, AMRs),
    Law = law(LawId, LawFile, VF, AMRs),
    law_names(Law),
    law_aliases(Law),
    law_tri(Law),
    needed([Law], LawId, Needed, Read0),
    findall(X, ( bridge_(_, _, X), X \== period_start ), BXs),             % what it passes is read too
    %  the outputs of a law it includes that its own scenarios evaluate
    %  (`When I evaluate "leeftijd" of "wet_brp"` in its folder): queried here
    other_evaluated(LawFile, LawId, OEs),
    append([Read0, BXs, OEs], Read),
    retractall(out_expr_(_, _, _)), retractall(neg_done_(_)),
    forall(( law_actions(AMRs, Acts), member(A-Out-E, Acts), atom_string(OA, Out), gname_(LawId, OA, G), \+ out_expr_(G, _, _) ),
           assertz(out_expr_(G, A, E))),
    nb_setval(rr_vf, VF),
    findall(R, ( law_actions(AMRs, Acts), member(A-Out-E, Acts),
                 atom_string(OA, Out), gname_(LawId, OA, G), memberchk(G, Needed),
                 out_rule(LawId, A, Out, E, VF, R) ), Derived),
    %  what it passes to a law it reads: a rule of its own (`referentiedatum`
    %  is the calculation date)
    findall(_{name: PG, kind: derived, dtype: T, source: Src, versions: [V]},
            ( bridge_(_, PG, X), ( dtype_(PG, T) -> true ; T = "Decimal" ),
              format(string(Src), "~w, what it passes to a law it reads", [LawId]),
              atom_string(X, F), version(VF, F, V) ), Bridges),
    findall(PG, bridge_(_, PG, _), Bridged),
    findall(R, ( input_of_(LawId, N), \+ alias_(LawId, N, _), gname_(LawId, N, G), memberchk(G, Read), dtype_(G, T), T \= bad(_),
                 \+ memberchk(G, Bridged), R00 = _{name: G, kind: input, dtype: T},
                 ( judged_(G) -> R0 = R00.put(judged, true) ; assum_(G) -> R0 = R00.put(assumable, true) ; R0 = R00 ), R = G-R0 ), IRs0),
    findall(G-_{name: G, kind: input, dtype: T}, field_input_(G, _, T), FRs),      % fields of records the rules read
    %  the outputs of a law it reads, and the inputs of the twins it includes,
    %  declared here too (the same templates); the first taken out of the
    %  twin's text again (strip_/1): the included twin declares them
    sort(Read, ReadSet),
    findall(G-_{name: G, kind: input, dtype: T}, ( member(G, ReadSet), kind_(G, cited(K)), K \== input, dtype_(G, T),
                                                   assertz(strip_(G)) ), CRs0),
    %  a value of an included twin that a case may give in place of its rule
    %  (overridable): the case's input here too
    findall(G-_{name: G, kind: input, dtype: T}, ( overr_(OL, ON), OL \== LawId, gname_(OL, ON, G), \+ memberchk(G, ReadSet),
                                                   ( dtype_(G, T) -> true ; T = "Decimal" ), assertz(strip_(G)) ), CRs1),
    append(CRs0, CRs1, CRs),
    findall(G-R, ( member(RF, RFs), lib_(RF, lib(_, _, _, _, _, _, Ins-_-_, _, _, _)),
                   member(G-R, Ins), \+ memberchk(G, Bridged) ), LRs),
    append([IRs0, FRs, CRs, LRs], IRs1),
    sort(1, @<, IRs1, IRs), pairs_values(IRs, Inputs),
    findall(R, ( member(A-MR, AMRs), member(N0-V0, MR.definitions),
                 atom_string(N, N0), ( is_dict(V0), get_dict(value, V0, V) -> true ; V = V0 ), \+ is_list(V),
                 gname_(LawId, N, G), memberchk(G, Read), formula(lit(V), F), def_dtype(V, T),
                 b_setval(rr_out, none), rule_dict(G, T, A, LawId, VF, F, R) ), Defs),
    findall(R, extra_rule_(R), Extra),                % the members of lists (FOREACH)
    findall(N, ( member(R, Extra), get_dict(name, R, N) ), ENs0),
    %  (a value the law computes is no input of it, though a law it reads
    %  declares it so: the term a regulation of a cycle fills)
    findall(N, ( member(R, Derived), get_dict(name, R, N), atom_string(NA, N), kind_(NA, output) ), DNs), append(ENs0, DNs, ENs),
    exclude(named_in(ENs), Inputs, Inputs1),          % (theirs: with the entity)
    append([Inputs1, Defs, Derived, Bridges, Extra], Rules),
    forall(( member(R, Rules), get_dict(name, R, RN) ), assertz(module_name_(RN))),
    Module = _{format: "rulespec/v1",
               module: _{title: Title, summary: "A RegelRecht law, lowered for the twin builder (migration/regelrecht/rr_twin.pl); the laws it reads are twins of their own, which it includes."},
               rules: Rules},
    law_tests(LawFile, LawId, [LawId], Id, Cases0, LeftOut),
    %  only the scenarios whose calculation date this version is in force at
    %  (the others are the tests of another version of the law)
    include(in_span(VF, Until), Cases0, Cases).

%   implementer_terms(+File, +Law, +AMRs0, -AMRs): each open term that a
%   regulation of the corpus fills (`implements:`, RFC-003) reads that
%   regulation's output of the term's name, through the name `__impl_<T>`:
%   an action of the term's own name that reads the term (`standaardpremie:
%   $standaardpremie`) reads the regulation instead; a term with a default
%   becomes an action whose value is the regulation's when it gives one,
%   and the default otherwise (the engine: a silent implementation leaves
%   the law's own rule). A regulation of a municipality (`gemeente_code`)
%   fills the term only for a case of that municipality, when the law has
%   a `gemeente_code` parameter.
%   A regulation that fills a term of the law and reads the law in turn (the
%   Diemen ordinance and the Participatiewet) is a cycle of two laws, which
%   RegelRecht resolves one output at a time. Neither twin is lowered first:
%   the regulation's lowering is still under way (pending_implementer/2), so
%   the law reads the output by the name the regulation's own lowering gives
%   it (expected_global/4), and includes its twin; LE takes a cycle of
%   includes (each program once).
implementer_terms(F, L, AMRs0, AMRs) :-
    findall(T-IId-Code, ( implementer(F, T, IId, IF), ( pending_implementer(F, IF) ; lib_(IF, lib(_, _, _, _, _, _, _, _, _, _)) ),
                          impl_code(IF, Code) ), TIs0),
    sort(TIs0, TIs),
    forall(( member(T-IId-_, TIs), ( gname_(IId, T, G), \+ pending_implementer(F, _) -> true ; expected_global(IId, T, output, G), pending_include(F, IId) ) ),
           ( atom_concat('__impl_', T, IN), set_alias(L, IN, G),
             ( dtype_(G, _) -> true ; term_dtype(AMRs0, T, DT), assertz(dtype_(G, DT)) ) )),
    nb_setval(rr_cur_amrs, AMRs0),
    maplist(impl_amr(L, TIs), AMRs0, AMRs).

term_dtype(AMRs, T, DT) :-
    (   member(_-MR, AMRs), member(OT, MR.open_terms), get_dict(id, OT, T0), atom_string(T, T0),
        catch(param_dtype(OT, DT), _, fail) -> true
    ;   DT = "Decimal"
    ).

%   A regulation that fills a term of the law, not lowered yet (or under
%   way): it is lowered after the law (lower_law/4 does not lower it first,
%   ensure_lib/1 and twin_file/1 lower it after), so that it can read the
%   law's names.
pending_implementer(F, IF) :- implementer(F, _, _, IF), ( lib_(IF, pending) ; \+ lib_(IF, _) ),
    \+ ( read_law(F, law(M, _)), law_valid_from(F, M, VF), cited_of(F, VF, RF0), other_versions(RF0, IF) ), !.   % (one it also reads: lowered first)

lower_implementers(F) :-
    forall(implementer(F, _, _, IF), ensure_lib(IF)),
    second_pass(F).

%   second_pass(+File): a law lowered while a regulation that fills one of
%   its terms was still to be lowered (a cycle) is lowered and built again
%   once that regulation is, so that its scenarios can give the
%   regulation's inputs (Participatiewet's `gedragscategorie`, which the
%   Diemen ordinance reads).
second_pass(F) :-
    (   built_with_pending_(F), \+ ( implementer(F, _, _, IF), lib_(IF, pending) )
    ->  retractall(built_with_pending_(F)),
        format("second pass ~w (a regulation that fills one of its terms reads it)~n", [F]),
        retractall(lib_(F, _)), assertz(lib_(F, pending)),
        catch(( lower_law(F, Id, Module, Tests), snapshot(F, Id, Module, Tests, Info) ),
              rr_twin_refused(Why), Info = refused(Why)),
        retractall(lib_(F, _)), assertz(lib_(F, Info)),
        (   Info = lib(_, _, _, _, _, _, _, _, _, tests(Cases, Left))
        ->  catch(build(F, Id, Module, Cases, Left), E, print_message(error, E)),
            relock_includers(F)
        ;   true
        )
    ;   true
    ).

%   relock_includers(+File): the lock files of the twins that include the
%   twin of File, written again (the twin changed in a second pass, after
%   the twins of its cycle were built).
relock_includers(F) :-
    out_dir(F, Dir), read_law(F, law(Meta, _)), get_dict(id, Meta, L0), atom_string(L, L0),
    law_valid_from(F, Meta, VF), atomic_list_concat(Ps, '/', L), atomic_list_concat(Ps, '_', Slug),
    format(atom(Me), "~w_~w.le", [Slug, VF]),
    directory_files(Dir, Es),
    forall(( member(E, Es), atom_concat(Base, '.includes.lock', E), atomic_list_concat([Dir, '/', E], LF),
             read_file_to_string(LF, T, []), sub_string(T, _, _, _, Me) ),
           ( split_string(T, "\n", "", Ls),
             findall(I, ( member(Ln, Ls), split_string(Ln, " ", " ", P0), exclude(==(""), P0, [_, IF0]), atom_string(IF, IF0), atom_concat(I, '.le', IF) ), Incs),
             lock_includes(Dir, Base, Incs) )).

%   The twin of a pending regulation, included by its place (every version
%   whose lowering is under way).
pending_include(F, IId) :-
    ( built_with_pending_(F) -> true ; assertz(built_with_pending_(F)) ),
    forall(( implementer(F, _, IId, IF), pending_implementer(F, IF), read_law(IF, law(M, _)), law_valid_from(IF, M, VF0), atom_string(VF, VF0),
             \+ include_(_-IId-VF) ),
           assertz(include_(IF-IId-VF))).

%   expected_global(+Law, +Name, +Kind, -Global): the name own_name/4 gives
%   an output or a definition of Law in Law's own lowering (a common name
%   with the law's name in front).
expected_global(L, N, _, G) :-
    downcase_atom(N, G0),
    (   common_name(G0) -> atomic_list_concat(Ps, '/', L), atomic_list_concat(Ps, '_', Slug), format(atom(G), "~w_~w", [Slug, G0])
    ;   G = G0
    ),
    ( kind_(G, _) -> true ; assertz(kind_(G, cited(output))) ).

impl_code(IF, Code) :-
    catch(yaml_read(IF, Y), _, Y = _{}),
    ( get_dict(gemeente_code, Y, C0), C0 \== null -> format(string(Code), "~w", [C0]) ; Code = none ).

impl_amr(L, TIs, A-MR0, A-MR) :-
    findall(T, ( member(T-IId-_, TIs), atom_concat('__impl_', T, IN), alias_(L, IN, _) ), Ts0), sort(Ts0, Ts),
    (   Ts == [] -> MR = MR0
    ;   %  a term with a default: its value is the default's action (below),
        %  and an action of its own name that only reads it is left out
        exclude(self_read_of_term(MR0, Ts), MR0.actions, Acts0),
        maplist(impl_action(Ts), Acts0, Acts1),
        findall(action(T, E, none), ( member(OT, MR0.open_terms), get_dict(id, OT, T0), atom_string(T, T0), memberchk(T, Ts),
                                      get_dict(default, OT, Df), get_dict(actions, Df, DAs), member(DA, DAs),
                                      rr_reader:action(DA, action(O, DE, _)), atom_string(OA, O), OA == T,
                                      impl_guard(L, T, TIs, Guard),
                                      atom_concat('__impl_', T, IN),
                                      E = if([op('AND', [Guard, op('NOT', [cmp('EQUALS', ref(IN), lit(null))])])-ref(IN)], DE) ), DefActs),
        exclude(defaulted_term(Ts), MR0.open_terms, OTs),
        append(Acts1, DefActs, Acts),
        MR = MR0.put(_{actions: Acts, open_terms: OTs})
    ).

defaulted_term(Ts, OT) :- get_dict(id, OT, T0), atom_string(T, T0), memberchk(T, Ts), get_dict(default, OT, _).

self_read_of_term(MR0, Ts, action(O, E, _)) :-
    atom_string(OA, O), member(OT, MR0.open_terms), get_dict(id, OT, T0), atom_string(OA, T0),
    get_dict(default, OT, _), memberchk(OA, Ts), E = ref(R), atom_string(OA, R), !.

impl_action(Ts, action(O, E0, LB), action(O, E, LB)) :-
    atom_string(OA, O),
    (   memberchk(OA, Ts), sub_term(ref(R), E0), atom_string(OA, R)
    ->  atom_concat('__impl_', OA, IN), atom_string(IN, INS), mapsubterms(swap_ref(R, INS), E0, E)
    ;   E = E0
    ).

swap_ref(R, IN, ref(X), ref(IN)) :- X == R.

impl_guard(_, T, TIs, Guard) :-
    (   member(T-_-Code, TIs), Code \== none, nb_current(rr_cur_amrs, AMRs),
        member(_-MR, AMRs), member(P, MR.parameters), get_dict(name, P, "gemeente_code")
    ->  Guard = cmp('EQUALS', ref("gemeente_code"), lit(Code))
    ;   Guard = lit(true)
    ).

wip(Tags) :- member(T, Tags), atom_string(TA, T), memberchk(TA, ['@wip', wip]), !.

in_span(VF, Until, Case) :-
    format(string(D), "~w", [Case.period.start]),
    D @>= VF, ( Until == none -> true ; D @=< Until ).

named_in(Ns, R) :- get_dict(name, R, N), memberchk(N, Ns).

%   cited_names(+File, +Direct): the names of a cited law's own lowering, and
%   those of the laws it includes in turn (one program, after the include); a
%   name two laws define is refused (their rules would meet).
cited_names(RF, _) :-                              % a version refused, another version of the law not
    lib_(RF, refused(_)), other_versions(RF, RF2), RF2 \== RF, lib_(RF2, lib(_, _, _, _, _, _, _, _, _, _)), !.
cited_names(RF, Direct) :-
    (   lib_(RF, lib(R, VF, Names, Types, Tris, Fields, _-Deps-Residue, _, _, _)) -> true
    ;   lib_(RF, refused(Why)) -> format(string(M), "a law it reads is refused (~w): ~w", [RF, Why]), throw(rr_twin_refused(M))
    ;   format(string(M), "a law it reads reads it in turn (~w)", [RF]), throw(rr_twin_refused(M))
    ),
    (   cited_file_(RF) -> true
    ;   assertz(cited_file_(RF)),
        ( Direct == true -> assertz(include_(RF-R-VF)) ; true ),
        forall(member(N-G-K, Names), cited_name(R, N, G, K)),
        forall(member(G-T, Types), ( dtype_(G, _) -> true ; assertz(dtype_(G, T)) )),
        forall(member(X, Tris), ( X = pres(G) -> ( presence_(G) -> true ; assertz(presence_(G)) )
                                 ; X = opt(G) -> ( optional_(G) -> true ; assertz(optional_(G)) )
                                 ; X = list(G, E, M) -> ( list_ent_(G, E, M) -> true ; assertz(list_ent_(G, E, M)) )
                                 ; X = item(E, F, FG, T) -> ( item_field_(E, F, FG, _) -> true ; assertz(item_field_(E, F, FG, T)) )
                                 ; X = ovr(OL, ON) -> ( overr_(OL, ON) -> true ; assertz(overr_(OL, ON)) )
                                 ; X = assum(AG) -> ( assum_(AG) -> true ; assertz(assum_(AG)) )
                                 ; X = judged(JG) -> ( judged_(JG) -> true ; assertz(judged_(JG)) )
                                 ; X = lalias(LAG, LAL) -> ( list_alias_(LAG, _) -> true ; assertz(list_alias_(LAG, LAL)) )
                                 ; tri_(X) -> true ; assertz(tri_(X)) )),
        forall(member(G-BF-T, Fields), ( field_input_(G, _, _) -> true ; assertz(field_input_(G, BF, T)) )),
        forall(member(G-Rs, Deps), assertz(dep_(G, Rs))),
        forall(member(G, Residue), assertz(residue_out_(G))),
        atomic_list_concat(RPs, '/', R), atomic_list_concat(RPs, '_', RSlug),
        forall(( member(G, Residue), memberchk(_-G-_, Names), \+ residue_in_(G, _) ),
               ( format(atom(Tw), "~w_~w", [RSlug, VF]), assertz(residue_in_(G, Tw)) )),
        direct_cited(RF, RF2s),
        forall(( member(RF2, RF2s), \+ pending_implementer(RF, RF2), \+ lib_(RF2, pending), \+ own_version(RF2) ), cited_names(RF2, false))   % (a cycle through a delegation: see implementer_terms/4)
    ).

%   own_version(+File): a version of the law being lowered, which a law it
%   reads reads in turn (a cycle through a delegation): its names are the
%   law's own.
own_version(F) :- nb_current(rr_cur_law, L), lib_(F, lib(L, _, _, _, _, _, _, _, _, _)), !.

cited_name(R, N, G, K) :-
    (   gname_(R, _, G0), G0 == G -> SameLaw = true ; SameLaw = false ),   % (another version of the same law)
    ( gname_(R, N, G) -> true ; assertz(gname_(R, N, G)) ),
    (   kind_(G, K0)
    ->  (   K0 == cited(input), K == input -> true
        ;   SameLaw == true -> true
        %   a parameter of one law that another law it reads computes, under
        %   the same name (Rotterdam passes the Civil Code's is_onder_curatele
        %   to the Alcohol Act's parameter is_onder_curatele): one value,
        %   which the computing law's rule gives
        ;   K0 == cited(input), K == output -> retractall(kind_(G, _)), assertz(kind_(G, cited(output)))
        ;   K0 == cited(output), K == input -> true
        ;   format(string(M), "~w is a name of two laws it reads (~w)", [G, R]), throw(rr_twin_refused(M))
        )
    ;   assertz(kind_(G, cited(K)))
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
law_names(law(L, LF, _, AMRs)) :-
    law_actions(AMRs, Acts0),
    findall(O, ( member(_-O0-_, Acts0), atom_string(O, O0) ), Outs),
    %  an output whose value the law's scenarios give as a parameter (the
    %  WBSO's is_speur_en_ontwikkelingswerk): the engine takes the value in
    %  place of the rule, and so does the twin (overridable)
    scenario_param_names(LF, SPs),
    forall(( member(SP, SPs), memberchk(SP, Outs), \+ overr_(L, SP) ), assertz(overr_(L, SP))),
    %  a parameter of the name of an output of the same law: a value the case
    %  may give in place of the rule (the twin builder's `overridable`)
    forall(( member(_-MR, AMRs), member(P, MR.parameters), get_dict(name, P, PN0), atom_string(PN, PN0) ),
           (   memberchk(PN, Outs) -> assertz(overr_(L, PN)) ; input_name(L, P) )),
    forall(( member(_-MR, AMRs), member(I, MR.inputs), data_source(I) ), input_name(L, I)),
    %  an open term that an authority decides for each case (RFC-048,
    %  `decided_per_case_by`), without a default: a judgment of the case
    %  (`; judged`), which a scenario gives as a finding
    forall(( member(_-MR, AMRs), member(OT, MR.open_terms), is_dict(OT), get_dict(decided_per_case_by, OT, _),
             \+ get_dict(default, OT, _), get_dict(id, OT, Id0), atom_string(Id, Id0),
             \+ ( atom_concat('__impl_', Id, IN), alias_(L, IN, _) ),
             ( get_dict(type, OT, Ty) -> true ; Ty = "boolean" ) ),
           ( input_name(L, _{name: Id0, type: Ty}),
             ( gname_(L, Id, G), \+ judged_(G) -> assertz(judged_(G)) ; true ) )),
    forall(( member(_-MR, AMRs), member(N0-V0, MR.definitions) ),
           (   ( is_dict(V0), get_dict(value, V0, V) -> true ; V = V0 ), atom_string(N, N0),
               ( is_list(V) -> assertz(list_def_(L, N, V)) ; own_name(L, N, definition, _) ) )),
    law_actions(AMRs, Acts),
    %  an amount in eurocent says so in its name (guru review, recommendation
    %  9: `the hoogte toeslag in eurocent is 197205`, not 197,205 euros)
    retractall(unit_suffix_(_, _)),
    forall(( member(_-MR, AMRs), member(O, MR.outputs), is_dict(O), get_dict(name, O, ON0), atom_string(ON, ON0),
             get_dict(type_spec, O, TS), is_dict(TS), get_dict(unit, TS, U), U == "eurocent", \+ unit_suffix_(ON, _) ),
           assertz(unit_suffix_(ON, '_in_eurocent'))),
    forall(member(_-Out0-_, Acts), ( atom_string(Out, Out0), own_name(L, Out, output, _) )),
    forall(( member(_-MR, AMRs), member(O, MR.outputs), get_dict(name, O, N0), atom_string(N, N0), gname_(L, N, G) ),
           ( catch(param_dtype(O, T), _, fail) -> retractall(dtype_(G, _)), assertz(dtype_(G, T)) ; true )),
    %  an output that is a list input of the law itself (`kinderen`: the
    %  list `kinderen_gegevens` when it has members, else null): a FOREACH
    %  over it, in this law or in a law that reads it, runs over that input
    forall(( member(_-Out0-E, Acts), list_echo(E, LN0), atom_string(Out, Out0), gname_(L, Out, G),
             atom_string(LN, LN0), gname_(L, LN, LG), kind_(LG, input), \+ list_alias_(G, _) ),
           assertz(list_alias_(G, LG))).

list_echo(ref(N), N).
list_echo(if([_-ref(N)], lit(null)), N).

scenario_param_names(F, Ns) :-
    file_directory_name(F, Dir), atomic_list_concat([Dir, '/scenarios'], SD),
    (   exists_directory(SD) -> directory_files(SD, Es) ; Es = [] ),
    findall(N, ( member(E, Es), file_name_extension(_, feature, E), atomic_list_concat([SD, '/', E], FF),
                 catch(feature_file(FF, feature(_, B, Scs)), _, fail),
                 ( member(params(KVs), B) ; member(scenario(_, _, St), Scs), member(params(KVs), St) ),
                 member(N0-_, KVs), atom_string(N, N0) ), Ns0),
    sort(Ns0, Ns).

data_source(I) :-
    \+ ( get_dict(source, I, S), is_dict(S), ( get_dict(regulation, S, R), R \== null ; get_dict(output, S, _) ) ).

%   (A name in the module is in lower case: LE reads a word in capitals as
%   a variable, so `PERCENTAGE_CATEGORIE_1` would be no constant.)
input_name(L, P) :-
    get_dict(name, P, N0), atom_string(N, N0), downcase_atom(N, G),
    (   gname_(L, N, _) -> true
    ;   assertz(gname_(L, N, G)), assertz(input_of_(L, N)),
        (   kind_(G, input) -> true
        ;   kind_(G, cited(input)) -> retractall(kind_(G, _)), assertz(kind_(G, input))   % one fact of the case
        ;   kind_(G, _) -> format(string(M), "~w is an input of ~w and a value another law computes", [N, L]), throw(rr_twin_refused(M))
        ;   assertz(kind_(G, input)),
            catch(param_dtype(P, T), rr_twin_refused(Why), T = bad(Why)),   % refused only when a rule reads it
            assertz(dtype_(G, T))
        )
    ).

own_name(L, N, K, G) :-
    downcase_atom(N, G00),
    ( K == output, unit_suffix_(N, Sfx), \+ sub_atom(G00, _, _, 0, Sfx) -> atom_concat(G00, Sfx, G0) ; G0 = G00 ),
    (   gname_(L, N, G) -> true
    ;   common_name(G00)                     % a name several laws define: always its law's
    ->  atomic_list_concat(Ps, '/', L), atomic_list_concat(Ps, '_', Slug),
        format(atom(G), "~w_~w", [Slug, G0]), assertz(gname_(L, N, G)), assertz(kind_(G, K))
    ;   kind_(G0, _)
    ->  atomic_list_concat(Ps, '/', L), atomic_list_concat(Ps, '_', Slug),
        format(atom(G1), "~w_~w", [Slug, G0]),
        (   kind_(G1, _) -> format(atom(G), "~w_~w", [G1, K]) ; G = G1 ),     % (DUUR_MAANDEN and duur_maanden)
        assertz(gname_(L, N, G)), assertz(kind_(G, K))
    ;   G = G0, assertz(gname_(L, N, G)), assertz(kind_(G, K))
    ).

%   common_name(+Name): an output or a definition that more than one law of
%   the corpus defines (`voldoet_aan_voorwaarden`). Its twin names it with
%   its law's name in front, in every twin, so that two twins one program
%   includes never answer for each other, and a twin's names do not depend
%   on what else is included.
:- dynamic common_names_/1.
common_name(N) :-
    (   common_names_(Ns) -> true
    ;   law_files(Fs),
        findall(N0-Id, ( member(F, Fs), catch(read_law(F, law(M, As)), _, fail), get_dict(id, M, Id),
                         member(article(_, _, MR), As), MR \== none,
                         ( member(action(O, _, _), MR.actions), atom_string(O1, O) ; member(D-_, MR.definitions), atom_string(O1, D) ),
                         downcase_atom(O1, N0) ), Ps0),
        sort(Ps0, Ps), pairs_keys(Ps, Ks0), msort(Ks0, Ks),
        clumped_pairs(Ks, Cs), findall(K, ( member(K-C, Cs), C > 1 ), Ns0), sort(Ns0, Ns),
        assertz(common_names_(Ns))
    ),
    ord_memberchk(N, Ns).

clumped_pairs(Ks, Cs) :- clumped(Ks, Cs).

%   The inputs of a law read as other names: an output of the law, an
%   output of a cited law; and the parameters a citing law passes to it.
law_aliases(law(L, _, _, AMRs)) :-
    findall(I, ( member(_-MR, AMRs), member(I, MR.inputs), get_dict(source, I, S), is_dict(S) ), Is),
    other_calls(Is, Others),
    forall(( member(I, Is), get_dict(source, I, S) ),
           (   memberchk_eq(I, Others)
           ->  (   catch(call_instance(L, I, S), rr_no_instance(_), fail) -> true
               ;   input_name(L, I)
               )
           ;   input_alias(L, I, S)
           )).

memberchk_eq(X, L) :- member(Y, L), Y == X, !.

		 /*******************************
		 *        CALL INSTANCES        *
		 *******************************/

%   call_instance(+Law, +Input, +Source): Input reads an output O of a law
%   R with another value for one of R's parameters (P) than the law's other
%   reads pass: `wet_brp.leeftijd` with `bsn: $partner_bsn`, the toetsingsinkomen
%   of the AWIR with `bsn: $bsn_toeslagpartner`. RegelRecht runs R again for
%   that value, as a function is called again with another argument. The
%   twin does the same with the rules: the rules of R (and of the laws R
%   reads) that O depends on are instantiated for the call, in the citing
%   twin, and every value that depends on the person is renamed for it
%   (`<name>_for_<X>`: *the toetsingsinkomen in eurocent for bsn
%   toeslagpartner*). P itself is the citing law's X; what the law passes
%   alike in both reads (the reference date) is shared; every other input
%   of the instance is a fact of the case about the other person, which a
%   scenario takes from the data tables' row whose key is that person's
%   (inst_facts/3). Values that do not depend on the person (the rates,
%   the thresholds) are not copied. Throws rr_no_instance(Why) when the
%   instance cannot be written (then the read is an input, as before).
call_instance(L, I, S) :-
    get_dict(name, I, N0), atom_string(N, N0),
    get_dict(regulation, S, R0), atom_string(R, R0), get_dict(output, S, O0), atom_string(O, O0),
    ( gname_(R, O, G) -> true ; throw(rr_no_instance("the output is not a name of the law")) ),
    ( get_dict(parameters, S, PD), is_dict(PD) -> true ; throw(rr_no_instance("no parameters")) ),
    findall(P-X, ( get_dict(P0, PD, X0), atom_string(P, P0), dollar_name(X0, X), X \== P, X \== referencedate ), PXs),
    ( PXs = [P-X] -> true ; throw(rr_no_instance("not one parameter of its own value")) ),
    ( resolve(L, X, XG) -> true ; throw(rr_no_instance("the value passed is no name of the law")) ),
    ( gname_(R, P, PG) -> true ; throw(rr_no_instance("the parameter is no name of the law it reads")) ),
    closure_rules(R, Rules),
    cone([G], Rules, [], Cone),
    (   member(Nm, Cone), member(Nm-D, Rules), get_dict(entity, D, _) -> throw(rr_no_instance("members of a list")) ; true ),
    %  what the instance renames: the inputs (but P, and what is passed alike),
    %  and what reads them
    %  the data rows belong to the other person only when P is the key of
    %  the data tables (bsn); a call that passes another date of birth with
    %  the same bsn reads the same rows
    (   data_key(P)
    ->  findall(Nm, ( member(Nm, Cone), Nm \== PG, \+ derived_in(Nm, Rules), \+ bridge_(_, Nm, _) ), Ins)
    ;   Ins = []
    ),
    renamed_closure(Cone, Rules, [PG|Ins], Renamed0),
    subtract(Renamed0, [PG], Renamed),
    (   memberchk(G, Renamed)
    ->  inst_name(G, XG, NewG),
        findall(Old-New, ( member(Old, Renamed), inst_name(Old, XG, New) ), Map0),
        Map = [PG-XG|Map0],
        forall(( member(Old-New, Map0), \+ inst_done_(New) ),
               ( assertz(inst_done_(New)), inst_rules(Old, New, Map, Rules) )),
        findall(Old-New, ( member(Old-New, Map0), memberchk(Old, Ins) ), InMap),
        ( inst_ctx_(XG, X, InMap) -> true ; assertz(inst_ctx_(XG, X, InMap)) ),
        forall(member(_-New, InMap), ( inst_input_(New) -> true ; assertz(inst_input_(New)) )),
        set_alias(L, N, NewG)
    ;   set_alias(L, N, G)                       % (nothing of the person in it: the same value)
    ).

%   data_key(+P): P keys the data tables of the scenarios (`Given the
%   following "T" data with key "bsn"`), in the law's corpus.
:- dynamic data_keys_/1.
data_key(P) :-
    (   data_keys_(Ks) -> true
    ;   corpus_dir(CD),
        findall(K, ( directory_member(CD, F, [recursive(true), extensions([feature])]),
                     catch(feature_file(F, feature(_, B, Scs)), _, fail),
                     ( member(data(_, K0, _), B) ; member(scenario(_, _, St), Scs), member(data(_, K0, _), St) ),
                     atom_string(K, K0) ), Ks0),
        sort(Ks0, Ks), assertz(data_keys_(Ks))
    ),
    memberchk(P, Ks).

dollar_name(X0, X) :- ( string(X0) ; atom(X0) ), atom_string(XA, X0), sub_atom(XA, 0, 1, _, '$'), sub_atom(XA, 1, _, 0, X).

inst_name(Old, XG, New) :- format(atom(New), "~w_for_~w", [Old, XG]).

%   closure_rules(+Law, -Rules): Name-Rule for every rule of the lowered
%   modules of Law (every version) and of the laws it reads, at any depth.
closure_rules(R, Rules) :-
    findall(RF, ( lib_(RF, lib(R, _, _, _, _, _, _, _, _, _)) ), RFs0),
    closure_files(RFs0, [], Files),
    findall(Nm-D, ( member(F, Files), lib_(F, lib(_, _, _, _, _, _, _, _, M, _)), member(D, M.rules),
                    get_dict(name, D, Nm0), atom_string(Nm, Nm0) ), Rules).

closure_files([], Seen, Seen).
closure_files([F|Fs], Seen, All) :-
    (   memberchk(F, Seen) -> closure_files(Fs, Seen, All)
    ;   ( catch(direct_cited(F, More), _, More = []) -> true ; More = [] ),
        include([X]>>lib_(X, lib(_, _, _, _, _, _, _, _, _, _)), More, More1),
        append(Fs, More1, Fs1), closure_files(Fs1, [F|Seen], All)
    ).

derived_in(Nm, Rules) :- member(Nm-D, Rules), get_dict(kind, D, K), K \== input, K \== "input",
    \+ ( rule_formula(D, F), atom_string(Nm, F) ), !.      % (an output that echoes its input of the same name is that input)

%   cone(+Names, +Rules, +Seen, -Cone): the names the rules of Names read,
%   at any depth, Names included.
cone([], _, Seen, Seen).
cone([Nm|Ns], Rules, Seen, Cone) :-
    (   memberchk(Nm, Seen) -> cone(Ns, Rules, Seen, Cone)
    ;   findall(Id, ( member(Nm-D, Rules), rule_formula(D, F), formula_ids(F, Ids), member(Id, Ids), memberchk(Id-_, Rules) ), Ids0),
        sort(Ids0, Ids1), append(Ns, Ids1, Ns1), cone(Ns1, Rules, [Nm|Seen], Cone)
    ).

rule_formula(D, F) :- get_dict(versions, D, Vs), member(V, Vs), get_dict(formula, V, F0), format(string(F), "~w", [F0]).

renamed_closure(Cone, Rules, R0, R) :-
    findall(Nm, ( member(Nm, Cone), \+ memberchk(Nm, R0), derived_in(Nm, Rules),
                  member(Nm-D, Rules), rule_formula(D, F), formula_ids(F, Ids), member(Id, Ids), memberchk(Id, R0) ), New0),
    sort(New0, New),
    (   New == [] -> R = R0 ; append(R0, New, R1), renamed_closure(Cone, Rules, R1, R) ).

%   inst_rules(+Old, +New, +Map, +Rules): the rules of the instance's
%   name New (every version of Old's rule, its formula renamed), and the
%   facts about its type and its three values.
inst_rules(Old, New, Map, Rules) :-
    NewS = New,
    (   derived_in(Old, Rules)
    ->  forall(( member(Old-D, Rules), get_dict(kind, D, K), K \== input, K \== "input", get_dict(versions, D, Vs) ),
               ( maplist(rename_version(Map), Vs, Vs1), D1 = D.put(_{name: NewS, versions: Vs1}),
                 del_dict_if(overridable, D1, D2), assertz(extra_rule_(D2)) ))
    ;   once(member(Old-D, Rules)), D1 = D.put(name, NewS), assertz(extra_rule_(D1)),
        ( get_dict(dtype, D, T0), \+ dtype_(New, _) -> assertz(dtype_(New, T0)) ; true )
    ),
    ( dtype_(Old, T) -> ( dtype_(New, _) -> true ; assertz(dtype_(New, T)) ) ; true ),
    ( derived_in(Old, Rules) -> ( kind_(New, _) -> true ; assertz(kind_(New, output)) ) ; ( kind_(New, _) -> true ; assertz(kind_(New, input)) ) ),
    forall(member(X-Y, [tri-tri, opt-opt, pres-pres, assum-assum]), inst_flag(X-Y, Old, New)),
    ( residue_out_(Old) -> assertz(residue_out_(New)) ; true ),
    ( dep_(Old, Ds) -> maplist(renamed_dep(Map), Ds, Ds1), assertz(dep_(New, Ds1)) ; true ).

renamed_dep(Map, A, B) :- ( memberchk(A-B0, Map) -> B = B0 ; B = A ).

del_dict_if(K, D0, D) :- ( del_dict(K, D0, _, D1) -> D = D1 ; D = D0 ).

inst_flag(assum-_, Old, New) :- ( assum_(Old), \+ assum_(New) -> assertz(assum_(New)) ; true ).
inst_flag(tri-_, Old, New) :- ( tri_(Old), \+ tri_(New) -> assertz(tri_(New)) ; true ).
inst_flag(opt-_, Old, New) :- ( optional_(Old), \+ optional_(New) -> assertz(optional_(New)) ; true ).
inst_flag(pres-_, Old, New) :- ( presence_(Old), \+ presence_(New) -> assertz(presence_(New)) ; true ).

rename_version(Map, V0, V) :-
    get_dict(formula, V0, F0), format(string(F1), "~w", [F0]),
    rename_formula(F1, Map, F), V = V0.put(formula, F).

%   formula_ids(+Formula, -Ids): the names a RuleSpec formula reads (words
%   outside quotes), as atoms.
formula_ids(F, Ids) :-
    string_codes(F, Cs), ids(Cs, Ids0), sort(Ids0, Ids).

ids([], []).
ids([0'"|Cs], Ids) :- !, skip_string(Cs, Rest), ids(Rest, Ids).
ids([C|Cs], [Id|Ids]) :- id_start(C), !, id_chars(Cs, Ws, Rest), atom_codes(Id, [C|Ws]), ids(Rest, Ids).
ids([C|Cs], Ids) :- id_char(C), !, id_chars(Cs, _, Rest), ids(Rest, Ids).      % (a number)
ids([_|Cs], Ids) :- ids(Cs, Ids).

skip_string([], []).
skip_string([0'\\, _|Cs], R) :- !, skip_string(Cs, R).
skip_string([0'"|Cs], Cs) :- !.
skip_string([_|Cs], R) :- skip_string(Cs, R).

id_start(C) :- code_type(C, csymf).
id_char(C) :- code_type(C, csym).
id_chars([C|Cs], [C|Ws], R) :- id_char(C), !, id_chars(Cs, Ws, R).
id_chars(Cs, [], Cs).

rename_formula(F, Map, T) :-
    string_codes(F, Cs), ren(Cs, Map, Out), string_codes(T, Out).

ren([], _, []).
ren([0'"|Cs], Map, [0'"|Out]) :- !, copy_string(Cs, Str, Rest), append(Str, Out1, Out), ren(Rest, Map, Out1).
ren([C|Cs], Map, Out) :- id_start(C), !, id_chars(Cs, Ws, Rest), atom_codes(Id, [C|Ws]),
    ( memberchk(Id-New, Map) -> atom_codes(New, NC) ; NC = [C|Ws] ),
    append(NC, Out1, Out), ren(Rest, Map, Out1).
ren([C|Cs], Map, Out) :- id_char(C), !, id_chars(Cs, Ws, Rest), append([C|Ws], Out1, Out), ren(Rest, Map, Out1).
ren([C|Cs], Map, [C|Out]) :- ren(Cs, Map, Out).

copy_string([], [], []).
copy_string([0'\\, C|Cs], [0'\\, C|S], R) :- !, copy_string(Cs, S, R).
copy_string([0'"|Cs], [0'"], Cs) :- !.
copy_string([C|Cs], [C|S], R) :- copy_string(Cs, S, R).

%   inst_facts(+Steps, +Pairs, -Facts): for each instance (a call for the
%   value of X), the facts of the other person: the rows of the data tables
%   whose key is that person's. The person is the one other key of the
%   scenario's tables that a column of the case's own rows names (the
%   partner_bsn of the applicant's row); none: no facts (unknown, as
%   RegelRecht's engine finds no row).
inst_facts(Steps, Ps, Facts) :-
    findall(F, ( inst_ctx_(_, _, InMap), InMap \== [], other_key(Steps, Ps, V),
                 member(data(_, Key, Recs), Steps), atom_string(KA, Key),
                 member(Rec, Recs), member(K0-KV0, Rec), atom_string(KA, K0), param_input(KV0, KV), key_eq(KV, V),
                 member(C0-CV0, Rec), atom_string(C, C0), C \== KA,
                 inst_cell(C, CV0, InMap, F) ), Fs0),
    sort(1, @<, Fs0, Facts).

%   inst_cell(+Column, +Value, +InMap, -Fact): a cell of the other
%   person's row as a fact of the instance: the input of the column's name,
%   or a field of a record (a JSON object cell) that a rule reads.
inst_cell(C, CV0, InMap, New-CV) :-
    member(Old-New, InMap), gname_(_, C, Old),
    param_input(CV0, CV), \+ json_cell(CV).
inst_cell(C, CV0, InMap, New-FV) :-
    json_cell(CV0), catch(atom_json_dict(CV0, JD, []), _, fail), is_dict(JD),
    gname_(_, C, G0), field_input_(Old, G0-F, _), memberchk(Old-New, InMap),
    get_dict(F, JD, FV), FV \== null, \+ is_dict(FV), \+ is_list(FV).

other_key(Steps, Ps, V) :-
    findall(K-DV, ( member(data(_, Key, _), Steps), atom_string(K, Key), memberchk(K-DV, Ps) ), KDs),
    KDs = [_|_],
    findall(V1, ( member(data(_, Key, Recs), Steps), atom_string(K, Key), memberchk(K-DV, KDs),
                  member(Rec, Recs), member(K0-X0, Rec), atom_string(K, K0), param_input(X0, DV1), key_eq(DV1, DV),   % a row of the case's own
                  member(C0-CV0, Rec), atom_string(C, C0), C \== K, param_input(CV0, V1), \+ key_eq(V1, DV), V1 \== null,
                  member(data(_, Key2, Recs2), Steps), atom_string(K2, Key2), member(Rec2, Recs2),
                  member(K20-KV0, Rec2), atom_string(K2, K20), param_input(KV0, KV), key_eq(KV, V1) ), Vs0),
    sort(Vs0, [V]).

key_eq(A, B) :- format(string(SA), "~w", [A]), format(string(SB), "~w", [B]), SA == SB.

%   other_calls(+Inputs, -Others): the inputs that read a law with another
%   value for one of its parameters than another input passes (guru review,
%   recommendation 1: `wet_brp.leeftijd` with `bsn: $bsn` and with `bsn:
%   $partner_bsn`). A twin has no person in it: every value of a law is one
%   sentence, so both reads would be one value, and the applicant would have
%   the partner's age too. Until the twins have subjects, the read with the
%   other value is an input of the law of its own (`partner_leeftijd`),
%   which a case states, and nothing is passed for it; the read whose value
%   is the parameter's own name (`bsn: $bsn`), or else the first, keeps the
%   alias.
other_calls(Is, Others) :-
    findall(R-P-X-I, ( member(I, Is), get_dict(source, I, S), get_dict(regulation, S, R0), R0 \== null, atom_string(R, R0),
                       get_dict(parameters, S, PD), is_dict(PD), get_dict(P0, PD, X0), atom_string(P, P0),
                       ( ( string(X0) ; atom(X0) ), atom_string(XA, X0), sub_atom(XA, 0, 1, _, '$') -> sub_atom(XA, 1, _, 0, X) ; format(atom(X), "~w", [X0]) ) ),
            Calls),
    findall(I, ( member(R-P-X-I, Calls),
                 findall(X2, member(R-P-X2-_, Calls), Xs0), sort(Xs0, Xs), Xs = [_, _|_],
                 (   memberchk(P, Xs) -> X \== P
                 ;   once(member(R-P-X1-_, Calls)), X \== X1
                 ) ), Others0),
    list_to_set(Others0, Others).


input_alias(L, I, S) :-
    get_dict(name, I, N0), atom_string(N, N0),
    (   get_dict(regulation, S, R0), R0 \== null, atom_string(R, R0), R == L
    ->  get_dict(output, S, O0), atom_string(O, O0),           % the law's own output, read by its name
        (   gname_(L, O, G) -> ( O == N -> true ; set_alias(L, N, G) )
        ;   format(string(M), "~w reads its own ~w, which it does not compute", [L, O]), throw(rr_twin_refused(M))
        ),
        (   get_dict(parameters, S, PD), is_dict(PD)
        ->  forall(get_dict(P, PD, X), pass_parameter(L, L, P, X))
        ;   true
        )
    ;   get_dict(regulation, S, R0), R0 \== null, atom_string(R, R0), missing_law_(R)
    ->  input_name(L, I)                         % a law not at hand: what it gives is an input
    ;   get_dict(regulation, S, R0), R0 \== null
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
        (   G == none -> true
        ;   gname_(R, P, PG), PG == G -> true
        ;   gname_(R, P, PG) -> ( bridge_(R, PG, _) -> true ; assertz(bridge_(R, PG, G)) )
        ;   true
        )
    ;   true                                    % a constant passed: not read yet
    ).

%   A yes-or-no input the law tests for absence has three values: a text,
%   "yes" or "no" (the twin builder's yes-or-no is stated when true).
%   So does (guru review, recommendation 3: unknown is not no) a yes-or-no
%   input the law compares with false or negates, and one the law declares
%   `nullable`: "no" must be stated, and an input not given gives no answer
%   either way (RegelRecht's unknown), not a "no" by negation as failure.
%
%   Of these, one the law never tests for null is an assumable sentence
%   (assum_/1), as LE's conditional answers have it: a case states its
%   "yes" (a fact) or its "no" (`it is not the case that …`); a case that
%   gives neither leaves it open, and an answer that needs it rests on it,
%   listed as an unknown (RegelRecht's unknown, RFC-036, for an output
%   computed by an IF and for a value of an included twin too, which the
%   texts "yes"/"no" could not give). One the law tests for null keeps the
%   three texts ("absent" is not unknown).
law_tri(law(L, _, _, AMRs)) :-
    findall(G, ( law_actions(AMRs, Acts), member(_-_-E, Acts), sub_term(cmp(Op, ref(N0), lit(null)), E),
                 memberchk(Op, ['EQUALS', 'NOT_EQUALS']), atom_string(N, N0), resolve(L, N, G) ), NullT0),
    sort(NullT0, NullT),
    forall(( law_actions(AMRs, Acts), member(_-_-E, Acts), tri_use(E, N0), atom_string(N, N0),
             resolve(L, N, G), kind_(G, input), dtype_(G, "Judgment"), \+ tri_(G), \+ assum_(G) ),
           tri_or_assumable(G, NullT)),
    forall(( member(_-MR, AMRs), ( member(P, MR.parameters) ; member(P, MR.inputs) ), is_dict(P),
             get_dict(nullable, P, true), \+ get_dict(required, P, false), get_dict(name, P, N0), atom_string(N, N0),
             resolve(L, N, G), kind_(G, input), dtype_(G, "Judgment"), \+ tri_(G), \+ assum_(G) ),
           tri_or_assumable(G, NullT)),
    %  an input that is not required: a case that does not give it gives
    %  null (absent), not unknown
    forall(( member(_-MR, AMRs), ( member(P, MR.parameters) ; member(P, MR.inputs) ), is_dict(P),
             get_dict(required, P, false), get_dict(name, P, N0), atom_string(N, N0),
             resolve(L, N, G), ( tri_(G) ; assum_(G) ), \+ optional_(G) ),
           assertz(optional_(G))).

tri_or_assumable(G, NullT) :-
    (   memberchk(G, NullT) -> assertz(tri_(G)), retractall(dtype_(G, _)), assertz(dtype_(G, "Text"))
    ;   assertz(assum_(G))
    ).

tri_use(E, N) :- sub_term(cmp(Op, ref(N), lit(null)), E), memberchk(Op, ['EQUALS', 'NOT_EQUALS']).
tri_use(E, N) :- sub_term(cmp(Op, ref(N), lit(B)), E), memberchk(Op-B, ['EQUALS'-false, 'NOT_EQUALS'-true]).
tri_use(E, N) :- sub_term(op('NOT', [X]), E), sub_term(ref(N), X), \+ sub_atom(N, _, _, _, '.').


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
    atom_string(Out, Out0), gname_(L, Out, G), b_setval(rr_out, Out),
    b_setval(rr_law, L),
    %  a field of a record read as the output's value has the output's type
    ( dtype_(G, OT0), OT0 \= bad(_), OT0 \== "Judgment" -> b_setval(rr_field_type, OT0) ; b_setval(rr_field_type, none) ),
    %  an expression the lowering does not write: residue in the twin (a
    %  function the twin builder does not know, named after what is missing)
    (   catch(formula(E, F), rr_twin_unsupported(Why), residue_formula(Why, F)) -> true
    ;   residue_formula("an expression", F)
    ),
    ( sub_string(F, _, _, _, "_untranslated(") -> assertz(residue_out_(G)) ; true ),
    findall(RN, ( expr_ref(E, N), resolve(L, N, RN) ), RNs0), sort(RNs0, RNs), assertz(dep_(G, RNs)),
    ( dtype_(G, T) -> true ; T = "Decimal" ),
    rule_dict(G, T, A, L, VF, F, R).

residue_formula(Why0, F) :-
    format(string(Why), "~w", [Why0]),
    (   sub_string(Why, B, _, _, "the operation "), B1 is B + 14, sub_string(Why, B1, _, 0, Op0)
    ->  true ; Op0 = "expression" ),
    string_lower(Op0, Op1), string_codes(Op1, Cs0),
    maplist([C0, C]>>( code_type(C0, alnum) -> C = C0 ; C = 0'_ ), Cs0, Cs1),
    atom_codes(Op3, Cs1), atomic_list_concat(Ws0, '_', Op3), exclude(==(''), Ws0, Ws),
    atomic_list_concat(Ws, '_', Op),
    format(string(F), "regelrecht_~w_untranslated(0)", [Op]).

%   version(+VF, +Formula, -Version): a rule's one version, in force from
%   the law's valid_from up to the day before the next version of the same
%   law (law_until/3), so that a twin answers only for its own dates.
%   The earliest version of a law has no first day: RegelRecht's engine
%   answers a case dated before it with it (the 2024 cases of the
%   zorgtoeslag read the AWIR, whose one version is valid from 2025-01-01,
%   and its BDD runner passes them), so the twin does too.
version(VF0, F, V) :-
    ( nb_current(rr_open_start, true) -> VF = "1900-01-01" ; VF = VF0 ),
    (   nb_current(rr_until, U), U \== none
    ->  V = _{effective_from: VF, effective_to: U, formula: F}
    ;   V = _{effective_from: VF, formula: F}
    ).

earliest_version(F, LawId, VF) :-
    law_corpus(F, C), C \== none,
    \+ ( catch(rr_oracle:law_index_ready, _, fail), rr_oracle:law_index(LawId, V0, F0), F0 \== F, law_corpus(F0, C),
         format(string(V), "~w", [V0]), V @< VF ).

%   law_until(+LawId, +VF, -Until): the last day before the next version
%   of the law (in the upload, or in the pinned corpus), or none.
law_until(LawId, VF, Until) :-
    findall(V, ( upload_law_(LawId, V0, _), format(string(V), "~w", [V0]), V @> VF ), Vs1),
    ( nb_current(rr_corpus, C) -> true ; C = none ),
    findall(V, ( catch(rr_oracle:law_index_ready, _, fail), rr_oracle:law_index(LawId, V0, F0), law_corpus(F0, C),
                 format(string(V), "~w", [V0]), V @> VF ), Vs2),
    append(Vs1, Vs2, Vs),
    (   Vs == [] -> Until = none
    ;   min_member(Next, Vs), day_before(Next, Until)
    ).

day_before(D, B) :-
    split_string(D, "-", "", [Y0, M0, D0]), maplist(number_string, [Y, M, Dd], [Y0, M0, D0]),
    date_time_stamp(date(Y, M, Dd, 0, 0, 0, 0, -, -), S0), S is S0 - 43200,
    format_time(string(B), "%Y-%m-%d", S).

rule_dict(N, T, A, LawId, VF, F, R) :-
    rule_citation(LawId, A, Src, Doc),
    version(VF, F, V),
    R0 = _{name: N, kind: derived, dtype: T, source: Src, source_document: Doc, versions: [V]},
    (   gname_(LawId, O, N), overr_(LawId, O) -> R = R0.put(overridable, true) ; R = R0 ).

%   What a rule cites (guru review, recommendation 7): the action's
%   `legal_basis` when it has one (BW 1:389 for curatele's
%   actieve_curatele, not the article whose machine_readable holds it),
%   else the article; and where the text is: the legal basis's or the
%   article's `url` in the law file, wetten.overheid.nl by the BWB id
%   (juriconnect), or else the original law file under sources/<law>/,
%   never the lowering under sources/rr/.
:- thread_local art_url_/2, act_lb_/2, law_src_/2.

law_citations(LawFile, LawId, Arts) :-
    retractall(art_url_(_, _)), retractall(act_lb_(_, _)), retractall(law_src_(_, _)),
    catch(( yaml_read(LawFile, Y), get_dict(articles, Y, As), is_list(As) ), _, As = []),
    forall(( member(Ar, As), is_dict(Ar), get_dict(number, Ar, N0), get_dict(url, Ar, U0) ),
           ( format(atom(N), "~w", [N0]), format(string(U), "~w", [U0]), assertz(art_url_(N, U)) )),
    forall(( member(article(_, _, MR), Arts), MR \== none, member(action(O, _, LB), MR.actions), is_dict(LB) ),
           ( atom_string(OA, O), assertz(act_lb_(OA, LB)) )),
    file_base_name(LawFile, B), format(string(Orig), "sources/~w/~w", [LawId, B]),
    assertz(law_src_(LawId, Orig)).

rule_citation(LawId, A, Src, Doc) :-
    (   nb_current(rr_out, Out), Out \== none, act_lb_(Out, LB), get_dict(article, LB, LA)
    ->  ( get_dict(law, LB, LL) -> true ; LL = LawId ),
        format(string(Src), "~w, article ~w", [LL, LA]),
        (   get_dict(url, LB, U) -> format(string(Doc), "~w", [U])
        ;   get_dict(bwb_id, LB, BW) -> format(string(Doc), "https://wetten.overheid.nl/jci1.3:c:~w&artikel=~w", [BW, LA])
        ;   art_url_(A, Doc) -> true
        ;   law_src_(LawId, Doc)
        )
    ;   format(string(Src), "~w, article ~w", [LawId, A]),
        (   art_url_(A, Doc) -> true ; law_src_(LawId, Doc) -> true ; format(string(Doc), "sources/~w", [LawId]) )
    ).

%!  formula(+Expr, -Text) is det.
%   A RegelRecht expression as a RuleSpec formula; throws
%   rr_twin_unsupported(Why).
formula(E, T) :- f(E, T0), atom_string(T0, T).

f(lit(null), _) :- !, throw(rr_twin_unsupported("a null value outside an IF")).
f(lit(V), T) :- !, lit_text(V, T).
f(ref(N0), T) :- ref_name(N0, G), tri_(G), !, format(atom(T), "(~w == \"yes\")", [G]).
f(ref(N0), T) :- !, ref_name(N0, T).
f(if(Cases, Default), T) :- !, if_text(Cases, Default, T).
f(cmp(Op, ref(N0), lit(null)), T) :- memberchk(Op-O, ['EQUALS'-'==', 'NOT_EQUALS'-'!=']), ref_tri(N0), !,   % (a null the case states)
    ref_name(N0, G), format(atom(T), "(~w ~w \"absent\")", [G, O]).
f(cmp('EQUALS', ref(N), lit(null)), T) :- !, presence_name(N, TN), note_null_test(TN), format(atom(T), "absent(~w)", [TN]).
f(cmp('NOT_EQUALS', ref(N), lit(null)), T) :- !, presence_name(N, TN), note_null_test(TN), format(atom(T), "(not absent(~w))", [TN]).
f(cmp(Op, S, lit(null)), _) :- memberchk(Op, ['EQUALS', 'NOT_EQUALS']), !,
    format(string(M), "an absence test of ~w", [S]), throw(rr_twin_unsupported(M)).
f(cmp(Op, ref(N0), lit(B)), T) :-                       % a yes-or-no of three values
    memberchk(B, [true, false]), ref_name(N0, G), tri_(G), cmp_op(Op, O), !,
    ( B == true -> V = yes ; V = no ), format(atom(T), "(~w ~w \"~w\")", [G, O, V]).
f(cmp(Op, ref(N0), lit(B)), T) :-                       % a yes-or-no the law computes, tested for false: its own "no"
    memberchk(Op-B, ['EQUALS'-false, 'NOT_EQUALS'-true]), neg_output(N0, G), f(negref(G), T), !.
f(cmp('IN', S, op('LIST', Vs)), T) :- !,
    f(S, TS), maplist(eq_text(TS), Vs, Xs),
    atomic_list_concat(Xs, ' or ', J), format(atom(T), "(~w)", [J]).
f(cmp(Op, S, ref(D0)), T) :- memberchk(Op, ['IN', 'NOT_IN']), atom_string(D, D0), b_getval(rr_law, L), list_def_(L, D, Vs), !,
    maplist([V, lit(V)]>>true, Vs, Ls), f(cmp(Op, S, op('LIST', Ls)), T).
f(cmp('NOT_IN', S, op('LIST', Vs)), T) :- !,                  % (still needs the value: unknown is not "not in")
    f(S, TS), maplist({TS}/[V, X]>>( f(V, TV), format(atom(X), "~w != ~w", [TS, TV]) ), Vs, Xs),
    atomic_list_concat(Xs, ' and ', J), format(atom(T), "(~w)", [J]).
f(cmp('NOT_IN', S, L), T) :- !, f(cmp('IN', S, L), T0), format(atom(T), "(not ~w)", [T0]).
f(cmp(Op, S, V), T) :- !,
    (   cmp_op(Op, O) -> true ; format(string(M), "the comparison ~w", [Op]), throw(rr_twin_unsupported(M)) ),
    (   V = lit(X), number(X) -> FT = "Decimal" ; V = lit(X), format(string(XS), "~w", [X]), date_like(XS) -> FT = "Date" ; FT = none ),
    b_setval(rr_field_type, FT),                    % (the type of a record's field compared with it)
    f(S, TS), b_setval(rr_field_type, none), f(V, TV), format(atom(T), "(~w ~w ~w)", [TS, O, TV]).
f(op('NOT', [cmp('EQUALS', ref(N), lit(null))]), T) :- !,      % a presence test on its own: it says something
    f(cmp('NOT_EQUALS', ref(N), lit(null)), T).
%   In an AND, a presence test of a value another condition reads is
%   dropped (that condition needs the value); of a value nothing else reads,
%   it is kept (`the technology is described`).
f(op('AND', Es), T) :- !, exclude(redundant_presence(Es), Es, Es1),
    ( Es1 == [] -> T = true ; maplist(f, Es1, Ts), atomic_list_concat(Ts, ' and ', J), format(atom(T), "(~w)", [J]) ).
f(op('OR', Es), T) :- !, maplist(f, Es, Ts), atomic_list_concat(Ts, ' or ', J), format(atom(T), "(~w)", [J]).
%   NOT is pushed down to what it negates (guru review, recommendation 3):
%   a comparison is turned round, so that it still needs its value (an
%   unknown gives no answer, as RFC-036's NOT of unknown is unknown); a
%   yes-or-no of three values is tested for a stated "no"; NOT of AND and
%   of OR by De Morgan. What is left (a value the twin computes) is LE's
%   negation as failure.
%   negref(G): the name of G's own "no", its rule written once.
f(negref(G), T) :- !,
    format(atom(T), "not_~w", [G]),
    (   neg_done_(G) -> true
    ;   assertz(neg_done_(G)),
        out_expr_(G, A, E), b_getval(rr_law, L), ( nb_current(rr_vf, VF) -> true ; VF = "1900-01-01" ),
        b_setval(rr_out, none),
        (   catch(formula(op('NOT', [E]), F), rr_twin_unsupported(_), fail)
        ->  rule_dict(T, "Judgment", A, L, VF, F, R), assertz(extra_rule_(R)), assertz(dep_(T, [G]))
        ;   retract(neg_done_(G)), fail
        )
    ).

f(op('NOT', [E]), T) :- not_pushed(E, E1), f(E1, T), !.
f(op('NOT', [E]), T) :- !, f(E, T0), format(atom(T), "(not ~w)", [T0]).
f(op('ADD', Es), T) :- member(lit(V), Es), \+ number(V), V \== null, !,   % texts joined
    b_getval(rr_field_type, FT0), b_setval(rr_field_type, "Text"),
    maplist(f, Es, Ts), b_setval(rr_field_type, FT0),
    atomic_list_concat(Ts, ', ', J), format(atom(T), "concat(~w)", [J]).
f(op(Op, Es), T) :- arith(Op, O), !,
    b_getval(rr_field_type, FT0), b_setval(rr_field_type, "Decimal"),     % (a field in arithmetic: a number)
    maplist(f, Es, Ts), b_setval(rr_field_type, FT0),
    atomic_list_concat(Ts, O, J), format(atom(T), "(~w)", [J]).
f(op(Op, [A|As]), T) :- memberchk(Op-Fn, ['MIN'-min, 'MAX'-max]), !,
    f(A, TA), foldl({Fn}/[E, T0, T1]>>( f(E, TE), format(atom(T1), "~w(~w, ~w)", [Fn, T0, TE]) ), As, TA, T).
f(date_diff(F0, T0, U), T) :- !,
    b_getval(rr_field_type, FT0), b_setval(rr_field_type, "Date"),       % (a field of a member here is a date)
    f(F0, TF), f(T0, TT), b_setval(rr_field_type, FT0), atom_string(UA, U),
    (   UA == days -> format(atom(T), "days_between(~w, ~w)", [TF, TT])
    ;   UA == months -> format(atom(T), "months_between(~w, ~w)", [TF, TT])
    ;   UA == years -> format(atom(T), "whole_years(~w, ~w)", [TF, TT])
    ;   format(string(M), "a difference of dates in ~w", [U]), throw(rr_twin_unsupported(M))
    ).
f(op('ROUND', [E]), T) :- !, f(E, TE), format(atom(T), "round(~w)", [TE]).
%   With a precision P: P decimals (P > 0), or to a multiple of 10^-P
%   (P < 0: eurocents to whole euros is -2).
f(op(Op, [E, lit(P)]), T) :- memberchk(Op-Fn, ['ROUND'-round, 'FLOOR'-floor, 'CEIL'-ceil]), integer(P), !,
    f(E, TE),
    (   P > 0 -> M is 10^P, format(atom(T), "(~w(~w * ~w) / ~w)", [Fn, TE, M, M])
    ;   M is 10^(-P), format(atom(T), "(~w(~w / ~w) * ~w)", [Fn, TE, M, M])
    ).
%   FOREACH over a list input: its members are individuals of a type of
%   their own (`kinderen_gegevens_item`), each a member by a yes-or-no input
%   (`is_in_kinderen_gegevens`), its fields inputs of that type; the
%   filter a yes-or-no of the type; a count or a sum is the twin builder's
%   count_over or sum_over, OR "at least one", AND "none that fails". The
%   list of the members' values (no combine) is not lowered.
f(foreach(ref(L0), As00, Body0, Combine0), T) :- !,
    list_entity(L0, G, Ent, Member),
    ( Body0 = filtered(Fl, Body) -> true ; Fl = none, Body = Body0 ),
    format(atom(Combine), "~w", [Combine0]),
    ( As00 = noas(As0) -> NoAs = true ; As0 = As00, NoAs = false ),
    atom_string(As, As0),
    b_getval(rr_item, Saved), b_setval(rr_item, item(As, G, Ent)),
    b_getval(rr_noas, SavedNoAs), b_setval(rr_noas, NoAs),
    (   Combine == 'ADD', Body == lit(1)
    ->  member_pred(Ent, Member, Fl, none, P), format(atom(T), "count_over(~w, ~w)", [Ent, P])
    ;   Combine == 'ADD'
    ->  member_pred(Ent, Member, Fl, none, P),
        b_setval(rr_field_type, "Decimal"), f(Body, TB),
        format(atom(T), "sum_over(~w, ~w, ~w)", [Ent, P, TB])
    ;   Combine == 'OR'
    ->  member_pred(Ent, Member, Fl, Body, P), format(atom(T), "(count_over(~w, ~w) > 0)", [Ent, P])
    ;   Combine == 'AND'
    ->  member_pred(Ent, Member, Fl, op('NOT', [Body]), P), format(atom(T), "(count_over(~w, ~w) == 0)", [Ent, P])
    ;   b_setval(rr_item, Saved), b_setval(rr_noas, SavedNoAs), throw(rr_twin_unsupported("the operation foreach (a list of the members' values)"))
    ),
    b_setval(rr_item, Saved), b_setval(rr_noas, SavedNoAs).
f(foreach(_, _, _, _), _) :- !, throw(rr_twin_unsupported("the operation foreach (over what is not a list input)")).
f(other('AGE', D), T) :- !,                         % whole years from the date of birth
    get_dict(date_of_birth, D, B0), get_dict(reference_date, D, R0),
    rr_reader:expr(B0, B), rr_reader:expr(R0, R),
    b_setval(rr_field_type, "Date"), f(B, TB), f(R, TR),
    format(atom(T), "whole_years(~w, ~w)", [TB, TR]).
f(other('DATE_ADD', D), T) :- !,                    % months or years, then weeks and days, after a date
    get_dict(date, D, D0), rr_reader:expr(D0, DE),
    b_getval(rr_field_type, FT0), b_setval(rr_field_type, "Date"), f(DE, TD), b_setval(rr_field_type, "Decimal"),
    (   get_dict(months, D, M0) -> rr_reader:expr(M0, ME), f(ME, TM0) ; TM0 = none ),
    (   get_dict(years, D, Y0) -> rr_reader:expr(Y0, YE), f(YE, TY), format(atom(TY12), "(~w * 12)", [TY]) ; TY12 = none ),
    exclude(==(none), [TM0, TY12], Ms),
    (   Ms == [] -> T1 = TD
    ;   atomic_list_concat(Ms, ' + ', MS), format(atom(T1), "add_months(~w, ~w)", [TD, MS])
    ),
    (   get_dict(weeks, D, W0) -> rr_reader:expr(W0, WE), f(WE, TW), format(atom(TW7), "(~w * 7)", [TW]) ; TW7 = none ),
    (   get_dict(days, D, Dd0) -> rr_reader:expr(Dd0, DdE), f(DdE, TDd) ; TDd = none ),
    exclude(==(none), [TW7, TDd], Ds),
    b_setval(rr_field_type, FT0),
    (   Ds == [] -> ( Ms == [] -> throw(rr_twin_unsupported("DATE_ADD of nothing")) ; T = T1 )
    ;   atomic_list_concat(Ds, ' + ', DS), format(atom(T), "add_days(~w, ~w)", [T1, DS])
    ).
f(op(Op, [E]), T) :- memberchk(Op-Fn, ['FLOOR'-floor, 'CEIL'-ceil, 'ABS'-abs]), !,
    f(E, TE), format(atom(T), "~w(~w)", [Fn, TE]).
f(E, _) :-
    ( E = op(Op, _) -> true ; E = other(Op, _) -> true ; functor(E, Op, _) ),
    format(string(M), "the operation ~w", [Op]), throw(rr_twin_unsupported(M)).

not_pushed(op('NOT', [E]), E).
not_pushed(ref(N0), negref(G)) :- neg_output(N0, G).            % a yes-or-no the law computes: its own "no"
not_pushed(cmp(Op, ref(N0), lit(B)), Neg) :- memberchk(Op-B, ['EQUALS'-true, 'NOT_EQUALS'-false]), neg_output(N0, G), Neg = negref(G).
not_pushed(cmp(Op, ref(N0), lit(B)), ref(N0)) :- memberchk(Op-B, ['EQUALS'-false, 'NOT_EQUALS'-true]), neg_output(N0, _).
not_pushed(op('OR', Es), op('AND', Ns)) :- maplist([X, op('NOT', [X])]>>true, Es, Ns).
not_pushed(op('AND', Es), op('OR', Ns)) :-          % (a presence test is not redundant here: its NOT is "absent")
    maplist([X, op('NOT', [X])]>>true, Es, Ns).
not_pushed(ref(N0), cmp('NOT_EQUALS', ref(N0), lit(true))) :- \+ nb_current(rr_item, item(_, _, _)), ref_tri(N0).
not_pushed(cmp(Op, ref(N0), lit(B)), cmp(Op1, ref(N0), lit(B))) :-      % (stated, and not that one: "absent" too)
    memberchk(B, [true, false]), memberchk(Op-Op1, ['EQUALS'-'NOT_EQUALS', 'NOT_EQUALS'-'EQUALS']), ref_tri(N0).
not_pushed(cmp(Op, S, V), cmp(Op1, S, V)) :-
    V \= lit(null), V \= lit(true), V \= lit(false),
    memberchk(Op-Op1, ['EQUALS'-'NOT_EQUALS', 'NOT_EQUALS'-'EQUALS', 'GREATER_THAN'-'LESS_THAN_OR_EQUAL',
                       'LESS_THAN_OR_EQUAL'-'GREATER_THAN', 'LESS_THAN'-'GREATER_THAN_OR_EQUAL',
                       'GREATER_THAN_OR_EQUAL'-'LESS_THAN', 'IN'-'NOT_IN', 'NOT_IN'-'IN']).

%   neg_output(+N, -G): $N is a yes-or-no output of this law with a plain
%   expression (no IF, no FOREACH, no operation kept whole): its negation
%   is a rule of its own, `not_<G>`, whose formula is the negation of the
%   expression pushed down to the atoms (RFC-036: NOT of unknown is
%   unknown). The output is then true, false or neither, as in RegelRecht.
neg_output(N0, G) :-
    atom_string(N, N0), \+ sub_atom(N, _, _, _, '.'), b_getval(rr_law, L), resolve(L, N, G),
    kind_(G, output), dtype_(G, "Judgment"), out_expr_(G, _, E), plain_bool(E).

plain_bool(E) :- \+ sub_term(if(_, _), E), \+ sub_term(foreach(_, _, _, _), E), \+ sub_term(other(_, _), E),
    \+ sub_term(date_diff(_, _, _), E).

ref_tri(N0) :- atom_string(N, N0), \+ sub_atom(N, _, _, _, '.'), b_getval(rr_law, L), resolve(L, N, G), tri_(G).   % (no side effect: ref_name/2 retypes)

redundant_presence(Es, op('NOT', [cmp('EQUALS', ref(N), lit(null))])) :-
    member(E, Es), E \= op('NOT', [cmp('EQUALS', _, lit(null))]), sub_term(ref(N1), E), N1 == N, !.

%   list_entity(+Name, -G, -Ent, -Member): the list input Name, the type of
%   its members and the yes-or-no input that says one is in it.
list_entity(L0, G, Ent, Member) :-
    atom_string(L, L0), b_getval(rr_law, Law),
    (   resolve(Law, L, G0), ( list_alias_(G0, G1) -> G = G1 ; G = G0 ), kind_(G, K), memberchk(K, [input, cited(input)]) -> true
    ;   throw(rr_twin_unsupported("the operation foreach (over what is not a list input)"))
    ),
    format(atom(Ent), "~w_item", [G]), format(atom(Member), "is_in_~w", [G]),
    (   list_ent_(G, Ent, Member) -> true
    ;   assertz(list_ent_(G, Ent, Member)),
        retractall(dtype_(G, bad(_))),                % (no input of its own: its members are)
        assertz(extra_rule_(_{name: Member, kind: input, dtype: "Judgment", entity: Ent}))
    ).

%   member_pred(+Ent, +Member, +Filter, +Test, -Pred): a yes-or-no of the
%   members: in the list, kept by the filter and passing the test; the
%   membership alone when there is neither.
member_pred(_, Member, none, none, Member) :- !.
member_pred(Ent, Member, Fl, Test, P) :-
    flag(rr_member_pred, K, K + 1),
    format(atom(P), "~w_~w", [Member, K]),
    b_getval(rr_field_type, FT0), b_setval(rr_field_type, none),
    ( Fl == none -> TF = true ; f(Fl, TF) ),
    ( Test == none -> TT = true ; f(Test, TT) ),
    b_setval(rr_field_type, FT0),
    format(string(F), "(~w and ~w and ~w)", [Member, TF, TT]),
    b_getval(rr_law, Law),
    assertz(extra_rule_(_{name: P, kind: derived, dtype: "Judgment", entity: Ent, source: Law,
                         versions: [_{effective_from: "1900-01-01", formula: F}]})).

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

ref_name(N0, T) :-                                                  % a field of a list's member
    atom_string(N, N0), nb_current(rr_item, item(As, G, Ent)),
    sub_atom(N, B, 1, A, '.'), sub_atom(N, 0, B, _, As), !,
    sub_atom(N, _, A, 0, Field), downcase_atom(Field, F),
    format(atom(T), "~w_~w", [G, F]),
    (   item_field_(Ent, F, T, _) -> true
    ;   ( nb_current(rr_field_type, FT), FT \== none -> true ; FT = "Text" ),
        assertz(item_field_(Ent, F, T, FT)),
        assertz(extra_rule_(_{name: T, kind: input, dtype: FT, entity: Ent}))
    ).
ref_name(N0, T) :-                                                  % no `as`: a bare name that is no name of the law is a field
    atom_string(N, N0), nb_current(rr_noas, true), nb_current(rr_item, item(As, _, _)),
    \+ sub_atom(N, _, _, _, '.'), N \== referencedate, N \== As,
    b_getval(rr_law, L), \+ resolve(L, N, _), !,
    atom_concat(As, '.', AsDot), atom_concat(AsDot, N, N1), ref_name(N1, T).
ref_name(N0, _) :-
    atom_string(N, N0), nb_current(rr_item, item(As, _, _)), atom_string(As, N), !,
    throw(rr_twin_unsupported("the operation foreach (a member read whole)")).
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

note_null_test(G) :- ( null_tested_(G) -> true ; assertz(null_tested_(G)) ).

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
    findall(C-L, ( member(F, Fs), feature_file(F, feature(_, B, Scs)), member(scenario(N, Tags, St), Scs),
                   \+ wip(Tags),                    % (RegelRecht's runner leaves @wip out: not yet what the engine does)
                   append(B, St, All), scenario_case(N, All, LawId, LawIds, Id, C, L) ), CLs),
    pairs_keys_values(CLs, Cases, Ls), sum_list(Ls, LeftOut).

scenario_case(Name, Steps, LawId, LawIds, Id, Case, Left) :-
    \+ ( member(S, Steps), ( S = step(_, _) ; S = fails ) ),
    %  (a law the scenario loads is at hand for the engine: the twin includes
    %  the laws it reads, and a law it does not read changes nothing)
    \+ ( member(eval(_, L0), Steps), atom_string(L, L0), \+ memberchk(L, LawIds), \+ included_law(L) ),
    member(eval(_, _), Steps), !,
    b_setval(rr_law, LawId),
    findall(P-V, ( ( member(params(KVs), Steps) ; member(findings(KVs), Steps) ),          % (a finding: a judgment of the case)
                   member(P0-V0, KVs), atom_string(P, P0), param_input(V0, V) ), Ps),
    findall(P-V, ( member(data(_, Key, Recs), Steps), data_row(Recs, Key, Ps, Rec),
                   member(P0-V0, Rec), atom_string(P, P0), \+ memberchk(P-_, Ps), param_input(V0, V) ), Ds),
    append(Ps, Ds, All0),
    findall(FG-FV, ( member(P-V0, All0), json_cell(V0), catch(atom_json_dict(V0, JD, []), _, fail), is_dict(JD),
                     field_input_(FG, G0-F, _), declared_input(P, G0), get_dict(F, JD, FV) ), Fields),
    append(All0, Fields, All00),
    inst_facts(Steps, All00, IFs),                % (the other person of a call instance)
    append(All00, IFs, All),
    findall(K-V, ( member(P-V10, All),
                   ( field_input_(P, _, _) -> G = P ; inst_input_(P) -> G = P ; declared_input(P, G) ), module_name_(G),
                   %  a null stated: "absent", for a yes-or-no of three values, and
                   %  for a text the law only compares (null is equal to no text,
                   %  so `NOT EQUALS "Didam"` holds, as on RegelRecht's engine)
                   ( V10 == null -> ( tri_(G) -> true ; assum_(G) -> true ; dtype_(G, "Text"), \+ null_tested_(G), \+ presence_(G) ) ; true ),
                   ( json_cell(V10) -> presence_(G), V1 = "present" ; V1 = V10 ),
                   ( tri_(G) -> ( V1 == true -> V = "yes" ; V1 == false -> V = "no" ; V1 == null -> V = "absent" ; V = V1 )
                   ; ( assum_(G) ; judged_(G) ), dtype_(G, "Judgment") -> ( V1 == null -> V = false ; V = V1 )     % (null: absent, a "no", not an open question)
                   ; V1 == null -> V = "absent"
                   ; V = V1 ),
                   format(atom(K), "~w#input.~w", [Id, G]) ), Ins0),
    findall(K-Items, ( member(P-V0, All), json_cell(V0), atom_string(PA, P),
                       declared_list(PA, G, Ent, Member),
                       catch(atom_json_dict(V0, JL, []), _, fail), is_list(JL),
                       format(atom(K), "~w#individuals.~w", [Id, Ent]),
                       maplist(member_record(Id, Ent, Member), JL, Items) ), Lists),
    findall(K-AV, ( optional_(G), module_name_(G), format(atom(K), "~w#input.~w", [Id, G]),
                    \+ memberchk(K-_, Ins0), ( assum_(G) -> AV = false ; AV = "absent" ) ), Absent),         % (sort/4 keeps the first: the stated value)
    append([Ins0, Lists, Absent], Ins1),
    sort(1, @<, Ins1, Ins),
    expects(Steps, LawId, Id, Outs0, Left),
    Outs0 \== [],
    sort(1, @<, Outs0, Outs),
    dict_pairs(In, _, Ins), dict_pairs(Out, _, Outs),
    (   findall(D, member(date(D), Steps), Dts), last(Dts, Date) -> true ; Date = "2025-01-01" ),  % the scenario's own over the Background's
    Case = _{name: Name, period: _{start: Date}, input: In, output: Out}.

%   A law the twin includes (at any depth), whose outputs it can query.
included_law(L) :- gname_(L, _, G), kind_(G, cited(_)), !.

%   other_evaluated(+File, +Law, -Globals): the outputs of included laws
%   that the scenarios of the law's folder expect, after a `When` on them.
other_evaluated(F, Law, Gs) :-
    file_directory_name(F, Dir), atomic_list_concat([Dir, '/scenarios'], SD),
    (   exists_directory(SD) -> directory_files(SD, Es) ; Es = [] ),
    findall(G, ( member(E, Es), file_name_extension(_, feature, E), atomic_list_concat([SD, '/', E], FF),
                 catch(feature_file(FF, feature(_, B, Scs)), _, fail), member(scenario(_, _, St), Scs), append(B, St, All),
                 append(_, [eval(_, L0)|After], All), atom_string(L, L0), L \== Law, included_law(L),
                 member(expect(O0, _), After), atom_string(O, O0), gname_(L, O, G), kind_(G, cited(output)) ), Gs0),
    sort(Gs0, Gs).

%   taint_set(-Set): the values that are residue, or read one, in this twin
%   or a twin it includes, at any depth (build/5 writes their expectations
%   pending).
taint_set(Set) :-
    findall(G, residue_out_(G), S0), sort(S0, S1),
    findall(G-Rs, dep_(G, Rs), Deps),
    taint_fix(S1, Deps, Set).

taint_fix(S0, Deps, S) :-
    findall(G, ( member(G-Rs, Deps), \+ ord_memberchk(G, S0), member(R, Rs), ord_memberchk(R, S0) ), New0),
    sort(New0, New),
    (   New == [] -> S = S0 ; ord_union(S0, New, S1), taint_fix(S1, Deps, S) ).

declared_list(P, G, Ent, Member) :- ( gname_(_, P, G) -> true ; G = P ), list_ent_(G, Ent, Member), !.

member_record(Id, Ent, Member, Item, Rec) :-
    format(atom(KM), "~w#input.~w", [Id, Member]),
    findall(KF-V, ( is_dict(Item), item_field_(Ent, F, FG, _), get_dict(F, Item, V0), V0 \== null,
                    ( is_dict(V0) ; is_list(V0) -> fail ; V = V0 ),
                    format(atom(KF), "~w#input.~w", [Id, FG]) ), Fs),
    dict_pairs(Rec, _, [KM-true|Fs]).

%   An input the module declares: a parameter or data input of some law
%   that no citing law passes.
declared_input(P, G) :- input_of_(L, P), \+ alias_(L, P, _), gname_(L, P, G), !.
declared_input(P, G) :- overr_(L, P), gname_(L, P, G), !.          % the value given in place of its rule
declared_input(P, G) :- gname_(_, P, G), kind_(G, cited(input)), \+ bridge_(_, G, _), !.   % an input of a twin it includes

json_cell(V) :- ( string(V) ; atom(V) ), ( sub_atom(V, 0, 1, _, '{') ; sub_atom(V, 0, 1, _, '[') ), !.

%   The row of a data table that is the case's: the one whose key the
%   parameters give, or the only one.
data_row(Recs, Key, Ps, Rec) :-
    atom_string(KA, Key),
    (   memberchk(KA-KV, Ps), member(Rec, Recs), member(K0-V0, Rec), atom_string(KA, K0),
        param_input(V0, KV0), key_eq(KV0, KV) -> true
    ;   Recs = [Rec]
    ).

%   The expectations, each of the output of the law its `When` evaluates.
expects(Steps, LawId, Id, Outs, Left) :-
    foldl(expect_step(Id), Steps, LawId-([]-0), _-(Outs-Left)).

expect_step(_, eval(_, L0), _-Acc, L-Acc) :- !, atom_string(L, L0).
expect_step(Id, expect(O0, V), L-(Os-N), L-Acc) :- !,
    (   V == unknown, atom_string(O, O0), gname_(L, O, G), kind_(G, output), module_name_(G), dtype_(G, "Judgment")
    ->  format(atom(K), "~w#~w", [Id, G]), Acc = [K-'$unknown'|Os]-N         % unknown: an answer that rests on unknowns
    ;   ( V == null ; V == unknown ), atom_string(O, O0), gname_(L, O, G), kind_(G, output), module_name_(G)
    ->  format(atom(K), "~w#~w", [Id, G]), Acc = [K-'$no_answer'|Os]-N       % no answer: stated (guru review, 3)
    ;   ( V == null ; V == unknown ) -> N1 is N + 1, Acc = Os-N1
    ;   V = step(_) -> Acc = Os-N
    ;   atom_string(O, O0), gname_(L, O, G), ( kind_(G, output) ; kind_(G, cited(output)) ), module_name_(G)
    ->  format(atom(K), "~w#~w", [Id, G]), Acc = [K-V|Os]-N
    ;   Acc = Os-N
    ).
expect_step(_, _, S, S).

%   A `the collection:` parameter (a table of records): a JSON list, as a
%   scenario's list cell is.
param_input(collection(Rows), V) :- !,
    maplist(row_dict, Rows, Ds),
    with_output_to(string(V), json_write_dict(current_output, Ds, [width(0)])).
row_dict(Row, D) :- findall(K-X, ( member(K0-X0, Row), atom_string(K, K0), param_input(X0, X) ), Ps), dict_pairs(D, _, Ps).

param_input(S, V) :- \+ ( string(S) ; atom(S) ), !, V = S.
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
%   A law another law reads gets a twin too, without scenarios of its own
%   when it has none.
twins :-
    retractall(lib_(_, _)),
    law_files(Fs0),
    include([F]>>( file_directory_name(F, D), atom_concat(D, '/scenarios', SD), exists_directory(SD) ), Fs0, Fs),
    forall(member(F, Fs), catch(twin_file(F), E, ( print_message(error, E) ))),
    %  every lock written again from the twins as they are at the end (a
    %  twin of a cycle, or one built twice, may change after a twin that
    %  includes it was locked)
    out_dir(D0), atom_concat(D0, '/demo', D1),
    forall(( member(LD, [D0, D1]), exists_directory(LD), directory_files(LD, Es), member(E, Es),
             atom_concat(Base, '.includes.lock', E), atomic_list_concat([LD, '/', E], LF) ),
           ( read_file_to_string(LF, T, []), split_string(T, "\n", "", Ls),
             findall(I, ( member(Ln, Ls), split_string(Ln, " ", " ", P0), exclude(==(""), P0, [_, IF0]), atom_string(IF, IF0), atom_concat(I, '.le', IF) ), Incs),
             lock_includes(LD, Base, Incs) )).

twin_file(F) :-
    (   lib_(F, _) -> second_pass(F)              % built already, as a law another reads (again: see second_pass/1)
    ;   assertz(lib_(F, pending)),               % (a law of a cycle reads it: implementer_terms/4)
        catch(( lower_law(F, Id, Module, Tests), snapshot(F, Id, Module, Tests, Info) ),
              rr_twin_refused(Why), Info = refused(Why)),
        retractall(lib_(F, _)), assertz(lib_(F, Info)),
        (   Info = refused(Why)
        ->  format("refused ~w: ~w~n", [F, Why])
        ;   Info = lib(_, _, _, _, _, _, _, _, _, tests([], _))
        ->  format("refused ~w: no scenario the lowering takes~n", [F])
        ;   Info = lib(_, _, _, _, _, _, _, _, _, tests(Cases0, Left)),
            build(F, Id, Module, Cases0, Left)
        ),
        lower_implementers(F)
    ).

%   build(+File, +Id, +Module, +Cases, +Left): the twin. Residue
%   propagates: a value that is residue, or reads residue at any depth (in
%   this twin or in a twin it includes, taint_set/1), has its expectations
%   written pending whether they pass or fail (a pass would rest on what is
%   not translated), and its rule is `approximated` in the ledger with a
%   note naming the residue it reads. No scenario is removed.
build(F, Id, Module0, Cases0, Left) :-
    taint_set(Tainted),
    findall(G-Why, ( member(G, Tainted), \+ residue_out_(G), residue_roots(G, Roots0), Roots0 \== [],
                     maplist([X, Y]>>( residue_in_(X, T) -> format(atom(Y), "~w of the twin ~w", [X, T]) ; Y = X ), Roots0, Roots),
                     atomic_list_concat(Roots, ', ', RT),
                     format(atom(Why), "it reads residue (~w), which the translation does not write", [RT]) ), Pending),
    get_dict(rules, Module0, Rules0),
    maplist(mark_approximated(Pending), Rules0, Rules),
    Module = Module0.put(rules, Rules),
    Cases00 = Cases0,
    nb_setval(rr_pending, Pending), nb_setval(rr_pending_cases, []),
    %  a law with several versions in its corpus: each rule keeps its dates
    %  (no constraint that refuses an earlier case), so that a twin that
    %  includes all the versions answers with the one in force on the date
    (   other_versions(F, F2), F2 \== F -> nb_setval(rs_no_common_start, true) ; nb_setval(rs_no_common_start, false) ),
    %  a twin that includes others states the case's date (their rules may read it)
    (   include_(_) -> nb_setval(rs_always_calculation_date, true) ; nb_setval(rs_always_calculation_date, false) ),
    build_once(F, Id, Module, Cases00, LE00, Report00),
    %  RegelRecht's unknown of a yes-or-no is an answer on condition when an
    %  assumable yes-or-no is what is missing; when a number is missing (LE
    %  assumes no numbers), the twin gives no answer, which is RegelRecht's
    %  "no value" too: such an expectation is written as one of no answer
    (   Report00 = report(_, _, _, fidelity(_, _, _, Rows0)),
        findall(S-G, ( member(row(S, Q, fail, _), Rows0), atom_concat(q_, G, Q), unknown_case(Cases00, S, Id, G) ), SGs), SGs \== []
    ->  maplist(no_answer_for(SGs, Id), Cases00, Cases),
        build_once(F, Id, Module, Cases, LE0, Report0)
    ;   Cases = Cases00, LE0 = LE00, Report0 = Report00
    ),
    %  an expectation of no answer (absent, unknown) that the twin answers:
    %  a difference from the engine, written pending with the reason, not
    %  removed (guru review, recommendation 3)
    (   Report0 = report(_, _, _, fidelity(_, _, _, Rows)),
        findall(S-G-Why, ( member(row(S, Q, fail, _), Rows), atom_concat(q_, G, Q), no_answer_case(Cases, S, Id, G),
                           Why = 'RegelRecht''s engine gives no answer here (absent or unknown) and the twin gives one: a difference not yet fixed' ),
                PCs), PCs \== []
    ->  nb_setval(rr_pending_cases, PCs),
        build_once(F, Id, Module, Cases, LE, Report)
    ;   LE = LE0, Report = Report0
    ),
    nb_setval(rr_pending_cases, []),
    length(Pending, NP),
    report(Report, Left, NP),
    catch(coverage(F, LE, Report), E, print_message(error, E)).

%   coverage(+LawFile, +LEFile, +Report): every expectation (`Then output
%   ...`) of the law's feature files, counted once (guru review,
%   recommendation 8): taken and checked (passing or failing), pending, of
%   absent or unknown (no expectation of no answer yet), and not taken,
%   with the reason; appended to the ledger and printed as a `coverage`
%   line (the README's totals add these lines up).
coverage(F, LE, report(_, _, _, Fid)) :-
    read_law(F, law(Meta, _)), get_dict(id, Meta, LawId0), atom_string(LawId, LawId0),
    law_valid_from(F, Meta, VF), ( nb_current(rr_until, Until) -> true ; Until = none ),
    file_directory_name(F, Dir), atomic_list_concat([Dir, '/scenarios'], SD),
    (   exists_directory(SD) -> directory_files(SD, Es) ; Es = [] ),
    findall(FF, ( member(E, Es), file_name_extension(_, feature, E), atomic_list_concat([SD, '/', E], FF) ), Fs0), sort(Fs0, Fs),
    findall(Why, ( member(FF, Fs), catch(feature_file(FF, feature(_, B, Scs)), _, fail), member(scenario(_, Tg, St), Scs),
                   append(B, St, All), member(expect(_, V), All),
                   ( wip(Tg) -> Why = 'not taken: @wip (RegelRecht''s own runner leaves it out)' ; expectation_class(All, V, LawId, VF, Until, Why) ) ), Ws),
    length(Ws, Total),
    msort(Ws, Ws1), clumped(Ws1, Cl0),
    ( Fid = fidelity(Pa, Fa, _, _) -> true ; Pa = 0, Fa = 0 ),
    read_file_to_string(LE, Text, []),
    aggregate_all(count, sub_string(Text, _, _, _, "% pending"), Pend),
    (   selectchk('taken (checked or pending)'-Tk, Cl0, Cl1)
    ->  NW is max(0, Tk - Pa - Fa - Pend), W1 is Tk - NW,
        Cl2 = ['taken: checked or pending'-W1|Cl1],
        ( NW > 0 -> Cl = ['not written: an output the twin does not compute, or a scenario with no expectation it can state'-NW|Cl2] ; Cl = Cl2 )
    ;   Cl = Cl0
    ),
    format(atom(Line), "coverage ~w: ~w expectation(s) in the law's feature files; checked ~w (pass ~w, fail ~w), pending ~w; ~w",
           [LE, Total, Pa, Pa, Fa, Pend, Cl]),
    writeln(Line),
    file_name_extension(Base, _, LE), atom_concat(Base, '.ledger.md', LM),
    (   exists_file(LM)
    ->  setup_call_cleanup(open(LM, append, S, [encoding(utf8)]),
            ( format(S, "~n## Coverage of the law's feature files~n~n", []),
              format(S, "The law's feature files state ~w expectation(s) (`Then output ...`), counting every scenario of the folder, including those of other versions of the law. The twin checks ~w (~w pass, ~w fail) and keeps ~w as pending comments.~n~n| what became of an expectation | count |~n|---|---|~n", [Total, Pa, Pa, Fa, Pend]),
              forall(member(W-N, Cl), format(S, "| ~w | ~w |~n", [W, N])) ),
            close(S))
    ;   true
    ).

expectation_class(Steps, V, LawId, VF, Until, Why) :-
    (   member(fails, Steps) -> Why = 'not taken: the execution fails'
    ;   member(step(_, _), Steps) -> Why = 'not taken: a step the reader does not take'
    ;   member(eval(_, L0), Steps), atom_string(L, L0), L \== LawId, \+ included_law(L) -> Why = 'not taken: a When on a law the twin does not include'
    ;   \+ member(eval(_, _), Steps) -> Why = 'not taken: no When'
    ;   ( findall(D, member(date(D), Steps), Ds), last(Ds, D0) -> format(string(Dt), "~w", [D0]) ; Dt = "2025-01-01" ),
        \+ ( Dt @>= VF, ( Until == none -> true ; Dt @=< Until ) )
    ->  Why = 'another version of the law (its calculation date)'
    ;   ( V == null ; V == unknown ) -> Why = 'taken: is absent or is unknown (an expectation of no answer, when the twin computes the output)'
    ;   V = step(_) -> Why = 'not taken: a value the reader does not take'
    ;   Why = 'taken (checked or pending)'
    ).

unknown_case(Cases, S, Id, G) :-
    member(C, Cases), get_dict(name, C, N0), atom_string(N1, N0), rulespec_twin:case_name(N1, S1), S1 == S,
    format(atom(K), "~w#~w", [Id, G]), get_dict(output, C, Out), get_dict(K, Out, V),
    ( V == '$unknown' ; V == "$unknown" ), !.

no_answer_for(SGs, Id, C0, C) :-
    get_dict(name, C0, N0), atom_string(N1, N0), rulespec_twin:case_name(N1, S1),
    get_dict(output, C0, Out0), dict_pairs(Out0, T, Ps0),
    maplist({S1, SGs, Id}/[K-V0, K-V]>>( ( V0 == '$unknown', member(S1-G, SGs), format(atom(K), "~w#~w", [Id, G]) ) -> V = '$no_answer' ; V = V0 ), Ps0, Ps),
    dict_pairs(Out, T, Ps), C = C0.put(output, Out).

no_answer_case(Cases, S, Id, G) :-
    member(C, Cases), get_dict(name, C, N0), atom_string(N1, N0), rulespec_twin:case_name(N1, S1), S1 == S,
    format(atom(K), "~w#~w", [Id, G]), get_dict(output, C, Out), get_dict(K, Out, V),
    ( V == '$no_answer' ; V == "$no_answer" ), !.

mark_approximated(Pending, R0, R) :-
    (   get_dict(name, R0, N0), atom_string(N, N0), memberchk(N-Why, Pending), \+ get_dict(approximated, R0, _)
    ->  R = R0.put(approximated, Why)
    ;   R = R0
    ).

%   residue_roots(+G, -Roots): the residue values G reads, at any depth.
residue_roots(G, Roots) :-
    findall(R, residue_reach(G, [G], R), Rs0), sort(Rs0, Roots).
residue_reach(G, Seen, R) :-
    dep_(G, Ds), member(D, Ds), \+ memberchk(D, Seen),
    (   residue_out_(D) -> R = D
    ;   residue_reach(D, [D|Seen], R)
    ).

report(report(LE, Issues, Counts, Fid), Left, NA) :-
    include([issue(error, _, _)]>>true, Issues, Errs), length(Errs, NE),
    ( Fid = fidelity(Pa, Fa, U, _) -> true ; Pa = '-', Fa = '-', U = '-' ),
    format("~w  ~w  tests ~w pass ~w fail ~w error  ~w writer error(s); ~w expectation(s) of no value left out; ~w value(s) pending on residue~n",
           [LE, Counts, Pa, Fa, U, NE, Left, NA]),
    forall(member(E, Errs), ( print(E), nl )).

build_once(F, Id, Module, Cases, LE, report(LE, Issues, Counts, Fid)) :-
    read_law(F, law(Meta, _)),
    atom_concat('rr:', LawId, Id),
    law_valid_from(F, Meta, VF1), atom_string(VF, VF1),
    atomic_list_concat(Parts, '/', LawId), atomic_list_concat(Parts, '_', Slug),
    %  all the twins side by side (a twin includes another by its name: LE
    %  takes a local resource only below the including file's folder)
    out_dir(F, Dir),
    atomic_list_concat([Dir, '/sources/rr/', LawId, '_', VF, '.yaml'], ModFile),         % where the twin's citations look
    atomic_list_concat([Dir, '/sources/rr/', LawId, '_', VF, '.test.yaml'], TestFile),
    file_directory_name(ModFile, SrcRR), make_directory_path(SrcRR),
    write_yaml(ModFile, Module), write_yaml(TestFile, Cases),
    copy_originals(F, LawId, Dir),
    %  the twins of the laws it reads: included, by their place beside it
    findall(Inc, ( include_(_-R-RVF), atomic_list_concat(RPs, '/', R), atomic_list_concat(RPs, '_', RSlug),
                   format(atom(Inc), "~w_~w", [RSlug, RVF]) ), Incs0),
    sort(Incs0, Incs),
    findall(_{name: N, status: pass, why: "RegelRecht's BDD runner passes this scenario"},
            ( member(C, Cases), get_dict(name, C, N) ), RCs),
    Run = _{engine: "RegelRecht (BDD runner)", cases: RCs},
    format(atom(Base), "~w_~w", [Slug, VF]),
    source_line(F, SrcLine),
    law_meta_line(F, LawId, MetaLine),
    format(string(Header), "~w — a twin of the RegelRecht law ~w (valid from ~w; NederlandseDigitaleDienst/regelrecht, EUPL-1.2), with the scenarios of its .feature files.~n~w~n~w~nTranslated by LE2 migration/regelrecht.", [Slug, LawId, VF, SrcLine, MetaLine]),
    with_upload([Id-ModFile], [],
                ( ( nb_current(rr_pending, PO) -> true ; PO = [] ),
                  ( nb_current(rr_pending_cases, PC) -> true ; PC = [] ),
                  module_migration(Id, [oracle_runs(Run), header(Header), language(en), subject(none), judgment_subject('the case'), pending_outputs(PO), pending_cases(PC)], M0),
                  findall(SF, ( strip_(G), rulespec_twin:functor_of(G, SF) ), SFs) )),
    relabel(M0, M10),
    with_untranslatables(F, M10, M1),
    %  a shared library a formula used (lib/temporal): one copy beside the twins
    (   M1 = migration(_, program(H1, _), _, _), memberchk(includes(Libs), H1)
    ->  forall(member(Lib, Libs), copy_library(Lib, Dir)) ; true ),
    with_includes(M1, Incs, SFs, M),
    write_migration(M, Dir, Base, report(LE, Issues, Counts, Fid)),
    lock_includes(Dir, Base, Incs).

%   with_untranslatables(+File, +M0, -M): each `untranslatables` entry of
%   the law file (what its authors say the YAML does not encode) is an
%   approximated element of the ledger, with its construct and reason.
with_untranslatables(F, migration(Meta, IR, L0, T), migration(Meta, IR, L, T)) :-
    read_law(F, law(_, Arts)),
    findall(entry(El, untranslatable, approximated, "what the law file's authors list as not encoded (untranslatables): the twin does not encode it either", none, Note),
            ( member(article(A, _, MR), Arts), MR \== none, member(U, MR.untranslatables), is_dict(U),
              ( get_dict(construct, U, C0) -> true ; C0 = "?" ),
              ( get_dict(reason, U, R0) -> true ; R0 = "" ),
              norm_space(C0, C), norm_space(R0, R),
              format(string(El), "article ~w: ~w", [A, C]), Note = R ), Us),
    append(L0, Us, L).

norm_space(S0, S) :- format(string(S1), "~w", [S0]), split_string(S1, " \n\t", " \n\t", Ws0), exclude(==(""), Ws0, Ws), atomic_list_concat(Ws, ' ', A), atom_string(A, S).

%   law_meta_line(+File, +LawId, -Line): `RegelRecht law: {...}`, the
%   law's own `$id`, dates, layer, BWB id, url and name, and the original
%   file under sources/, as JSON on one line of the twin's header. The
%   exporter (rr_export:export_file/3) writes them back (guru review,
%   recommendation 6).
law_meta_line(F, LawId, Line) :-
    catch(yaml_read(F, Y), _, Y = _{}),
    findall(K-V, ( member(K, ['$id', regulatory_layer, publication_date, valid_from, name, bwb_id, url, gemeente_code, officiele_titel]),
                   get_dict(K, Y, V0), V0 \== null, format(string(V), "~w", [V0]) ), Ps0),
    law_valid_from(F, Y, VF),
    ( memberchk(valid_from-_, Ps0) -> Ps1 = Ps0 ; append(Ps0, [valid_from-VF], Ps1) ),
    ( nb_current(rr_until, U), U \== none -> append(Ps1, [valid_to-U], Ps2) ; Ps2 = Ps1 ),
    file_base_name(F, B), format(string(Src), "sources/~w/~w", [LawId, B]),
    append(Ps2, [source-Src], Ps),
    dict_pairs(D, _, Ps),
    with_output_to(string(J), json_write_dict(current_output, D, [width(0)])),
    format(string(Line), "RegelRecht law: ~w", [J]).

%   source_line(+File, -Line): which corpus and commit the law came from,
%   its path there and the sha256 of its text (a demo law is a demo
%   encoding of RegelRecht's test corpus, not its law corpus).
source_line(F, Line) :-
    file_sha256(F, H),
    (   corpus_dir(CD), atom_concat(CD, '/', CD1), atom_concat(CD1, Rel, F)
    ->  corpus_commit(C), sub_atom(C, 0, 8, _, C8), law_corpus(F, K),
        (   K == demo -> Kind = "the demo corpus (corpus/demo: demo encodings for RegelRecht's tests, not its law corpus)"
        ;   Kind = "the central test corpus (corpus/regulation)"
        ),
        format(string(Line), "From ~w at commit ~w: ~w (sha256 ~w).", [Kind, C8, Rel, H])
    ;   file_base_name(F, B), format(string(Line), "From the file ~w (sha256 ~w), not from RegelRecht's corpus.", [B, H])
    ).

%   with_includes(+M0, +Includes, +Functors, -M): the twins it reads in the
%   header (`includes these resources:`), and the templates of the values
%   they compute marked `included` (the included twin declares them).
with_includes(M, [], _, M) :- !.
with_includes(migration(Meta, program(H0, Items0), L, T), Incs, SFs, migration(Meta, program(H, Items), L, T)) :-
    maplist([I, Q]>>format(atom(Q), "\"~w\"", [I]), Incs, QIncs),     % quoted: the parser reads 2020-01-01 as numbers
    (   selectchk(includes(Libs), H0, H1) -> append(Libs, QIncs, All) ; H1 = H0, All = QIncs ),   % (one list: lib/ too)
    append(H1, [includes(All)], H),
    maplist(included_template(SFs), Items0, Items).

%   The template of a value an included twin computes: known to the writer
%   (its words and its type), not declared again (`included`).
included_template(SFs, template(F, T, Os0), template(F, T, Os)) :- memberchk(F, SFs), !,
    exclude(==(undefined), Os0, Os1), Os = [included|Os1].
included_template(_, It, It).

%   lock_includes(+Dir, +Base, +Includes): <Base>.includes.lock beside the
%   twin, one line per included twin: the sha256 of its text, and its place.
%   test_regelrecht.pl checks that each still matches (a twin that changed
%   under the twins that include it).
lock_includes(Dir, Base, Incs) :-
    format(atom(Lock), "~w/~w.includes.lock", [Dir, Base]),
    (   Incs == [] -> ( exists_file(Lock) -> delete_file(Lock) ; true )
    ;   setup_call_cleanup(open(Lock, write, S, [encoding(utf8)]),
            ( format(S, "# The twins this twin includes, and the sha256 of each one's text when it was built~n", []),
              forall(member(I, Incs),
                     ( format(atom(F), "~w/~w.le", [Dir, I]), file_sha256(F, H), format(S, "~w  ~w.le~n", [H, I]) )) ),
            close(S))
    ).

file_sha256(F, Hex) :-
    read_file_to_string(F, T, []),
    sha_hash(T, Hash, [algorithm(sha256), encoding(utf8)]), hash_atom(Hash, Hex).

%   Where the twins go: LE2's examples/migration/regelrecht, or the folder of
%   an import (rr_import.pl sets rr_out_dir).
out_dir(Dir) :- ( nb_current(rr_out_dir, D), D \== none -> Dir = D ; twins_dir(regelrecht, Dir) ).

%   out_dir(+LawFile, -Dir): a law of the demo corpus has its twin in demo/
%   (guru review, recommendation 10: two test corpora, never mixed); its
%   includes are beside it, in the same corpus.
out_dir(F, Dir) :-
    out_dir(Dir0),
    (   \+ ( nb_current(rr_out_dir, D), D \== none ), law_corpus(F, demo)
    ->  atom_concat(Dir0, '/demo', Dir), make_directory_path(Dir),
        atom_concat(Dir0, '/LICENSE', L0), atom_concat(Dir, '/LICENSE', L1),
        ( exists_file(L0), \+ exists_file(L1) -> copy_file(L0, L1) ; true )
    ;   Dir = Dir0
    ).

relabel(migration(Meta0, IR, L, T), migration(Meta, IR, L, T)) :-
    selectchk(source(_), Meta0, Meta1), selectchk(translator(_), Meta1, Meta2),
    selectchk(licence(_), Meta2, Meta3),
    Meta = [source('RegelRecht (NederlandseDigitaleDienst/regelrecht)'), translator('LE2 migration/regelrecht'),
            licence('EUPL-1.2 (RegelRecht: Staat der Nederlanden, Ministerie van Binnenlandse Zaken en Koninkrijksrelaties; the text is in LICENSE beside the twins)')|Meta3].

write_yaml(File, Term) :-
    setup_call_cleanup(open(File, write, S, [encoding(utf8)]), yaml_write(S, Term), close(S)).

%   The law file and its scenarios, under sources/<law>/, as the corpus has
%   them.
copy_originals(F, LawId, Dir) :-
    atomic_list_concat([Dir, '/sources/', LawId], LDir), make_directory_path(LDir),
    file_base_name(F, B), atomic_list_concat([LDir, '/', B], T), copy_file(F, T),
    file_directory_name(F, LD), atomic_list_concat([LD, '/scenarios'], SD),
    (   exists_directory(SD)
    ->  atomic_list_concat([LDir, '/scenarios'], TS), make_directory_path(TS),
        directory_files(SD, Es),
        forall(( member(E, Es), file_name_extension(_, feature, E) ),
               ( atomic_list_concat([SD, '/', E], From), atomic_list_concat([TS, '/', E], To), copy_file(From, To) ))
    ;   true
    ).
