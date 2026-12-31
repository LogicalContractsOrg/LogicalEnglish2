/** <module> Migrations into Logical English: the ledger and the source tests

    What every translator into LE shares after the writer (le_writer.pl):
    extension E14 of lpsPlus/docs/migration/roadmap.md (§4.3, §4.5,
    §7.2) — the MIGRATION LEDGER and the SCENARIO GENERATOR — and the check
    that joins them, the migration's FIDELITY.

    ## The ledger

    One entry per element of the source (a field, a rule, a table, a
    function, a test), with one of three verdicts:

      - encoded      mapped by a documented rule, meaning unchanged;
      - approximated mapped, with a documented change of meaning (closed-world
                     negation for an unknown value, a rational for a float,
                     first-hit order written as exceptions);
      - residue      not mapped: left as a residue marker for the Contract
                     Assistant, an assumable template, or a comment.

    A conversion from TEXT (the Contract Assistant's) has two more: `skipped`
    (an element that is not a rule — a procedural clause, a heading — with
    the reason in the note) and `not_addressed` (a normative element nothing
    in the program encodes). They are counted only when present.

    The ledger, not the pass rate, is what a customer signs off. Its
    in-program half is the provenance trailers the IR carries (`rule r12
    with provenance policy.json at perils collision:`): the same source
    locator appears in both, so one can be read from the other.

    ## Source tests as scenarios

    The source system's own tests (OIA test scripts, Socotra rating tests,
    Miniscript satisfactions, on-chain transactions) become LE scenarios with
    `expects` lines, each scenario citing the test it comes from in its header
    (`scenario t3 is, as stated in "tests.xlsx" at case 3:`), so an
    explanation of any of its facts names its source.

    ## Fidelity

    migration_fidelity/3 runs the written program's tests (runTestsFor/2)
    and reports, per source test, whether the translation reproduces the
    source's behaviour — the pass rate beside the ledger's counts.

    ## The migration term

        migration(Meta, IR, Ledger, Tests)

        Meta    source(System), artifacts([Path|Name, ...]), translator(Name),
                program(Name), date(Stamp) — as known
        IR      program(Header, Items), le_writer's Migration IR
        Ledger  [entry(Element, Kind, Verdict, Mapping, InProgram, Note), ...]
        Tests   [test(Id, Document, Locator, Facts, Expectations), ...]
                Facts: IR literals, or fact(Literal, Provenance)
                Expectations: expects(Query, Answers) / expects(Query,
                Answers, Unknowns), answers as IR literals or strings
*/

:- module(le_migration, [
    source_tests_scenarios/2,    % +Tests, -ScenarioItems
    migration_text/3,            % +Migration, -LEText, -Issues
    ledger_counts/2,             % +Ledger, -Counts
    ledger_markdown/3,           % +Migration, +Fidelity, -Markdown
    ledger_dict/3,               % +Migration, +Fidelity, -Dict
    migration_fidelity/3,        % +LEFile, +Tests, -Fidelity
    write_migration/4,           % +Migration, +Dir, +BaseName, -Report
    write_migration/5,           % +Migration, +Dir, +BaseName, +Options, -Report
    copy_library/2               % +Name, +Dir
  ]).

:- use_module(library(lists)).
:- use_module(library(pairs)).
:- use_module(library(rbtrees)).
:- use_module(library(apply)).
:- use_module(library(option)).
:- if(exists_source(library(json))).
:- use_module(library(json)).
:- else.
:- use_module(library(http/json)).
:- endif.
:- use_module(le_writer).
:- use_module(le_argument_names).
:- use_module(le_kbs).

		 /*******************************
		 *      SOURCE TESTS -> LE      *
		 *******************************/

%!  source_tests_scenarios(+Tests, -Items) is det.
%
%   One IR scenario per source test, its header citing the test.
source_tests_scenarios(Tests, Items) :-
    maplist(test_scenario, Tests, Items).

test_scenario(test(Id, Doc, Loc, Facts, Expects), scenario(Name, Lines, Opts)) :-
    scenario_name(Id, Name),
    maplist(test_fact_line, Facts, FactLines),
    append(FactLines, Expects, Lines),
    (   Doc == none -> Opts = []
    ;   Loc == none -> Opts = [as_stated_in(Doc)]
    ;   Opts = [as_stated_in(Doc), at(Loc)]
    ).

test_fact_line(fact(L, P), fact(L, P)) :- !.
test_fact_line(unknown(L), unknown(L)) :- !.
test_fact_line(not(L), not(L)) :- !.                 % `it is not the case that …` (a stated "no" of an assumable sentence)
test_fact_line(rule(H, B), rule(H, B)) :- !.      % a rule of the scenario
test_fact_line(comment(C), comment(C)) :- !.
test_fact_line(L, fact(L)).

name_code(C, D) :- ( code_type(C, alnum) -> D = C ; D = 0'_ ).

%   A scenario name is one word: the test id with every non-alphanumeric
%   character replaced.
scenario_name(Id, Name) :-
    format(atom(A), '~w', [Id]),
    atom_codes(A, Cs),
    maplist(name_code, Cs, Ds0),
    ( Ds0 = [D0|_], code_type(D0, digit) -> Ds = [0't|Ds0] ; Ds = Ds0 ),
    atom_codes(Name, Ds).

		 /*******************************
		 *        THE PROGRAM           *
		 *******************************/

%!  migration_text(+Migration, -Text, -Issues) is det.
%
%   The LE document of a migration: its IR with the source tests appended as
%   scenarios (before the queries, where scenarios go), and the disclaimer
%   every translated program carries closing its opening comment.
migration_text(Migration0, Text, Issues) :-
    migration_pending(Migration0, migration(_Meta, program(Header0, Items0), _Ledger, Tests)),
    source_tests_scenarios(Tests, Scenarios),
    append(Items0, Scenarios, Items),
    with_disclaimer(Header0, Header),
    le_write(program(Header, Items), Text, Issues).

write_texts(Migration, Dir, Base, LEFile, Options, Issues) :-
    remove_case_files(Dir, Base),
    (   option(cases_file(true), Options)
    ->  write_split(Migration, Dir, Base, LEFile, 1, Issues)
    ;   option(cases_files(Max), Options), integer(Max), Max > 0
    ->  migration_text(Migration, Text, Issues0),
        string_length(Text, Len),
        (   Len =< Max
        ->  write_text(LEFile, Text), Issues = Issues0
        ;   K is max(2, ceiling(Len / Max)),
            print_message(informational, format("~w: ~w characters, the scenarios in ~w files of the cases", [Base, Len, K])),
            write_split(Migration, Dir, Base, LEFile, K, Issues)
        )
    ;   migration_text(Migration, Text, Issues),
        write_text(LEFile, Text)
    ).

%   The program in LEFile, its scenarios and queries in K files of the
%   cases (one: <Base>_cases.le; more: <Base>_cases_1.le, ...).
write_split(Migration, Dir, Base, LEFile, K, Issues) :-
    migration_texts_split(Migration, Base, K, Text, CaseTexts, Issues),
    write_text(LEFile, Text),
    forall(member(CB-CT, CaseTexts),
           ( atomic_list_concat([Dir, '/', CB, '.le'], CF), write_text(CF, CT) )).

%   The files of the cases an earlier build wrote: a build with fewer
%   files must not leave the others behind (the program would not include
%   them, but a reader would find them).
remove_case_files(Dir, Base) :-
    atomic_list_concat([Base, '_cases'], Prefix),
    (   exists_directory(Dir)
    ->  forall(( directory_files(Dir, Fs), member(F, Fs),
                 file_name_extension(Stem, le, F), atom_concat(Prefix, Rest, Stem),
                 ( Rest == '' ; atom_concat('_', N, Rest), atom_number(N, I), integer(I) ) ),
               ( atomic_list_concat([Dir, '/', F], P), delete_file(P) ))
    ;   true
    ).

%   functions(auto) in the program's header (le_writer:auto_functions/3):
%   when the short form passes fewer source tests than the long one, the
%   long one is written (MigrationsRenewalPlan §8, step 2.13).
auto_functions_guard(Migration, Dir, Base, LEFile, Options, Tests, Fidelity0, Fidelity) :-
    Migration = migration(Meta, program(Header, Items), Ledger, Tests),
    (   memberchk(functions(auto), Header),
        fidelity_passed(Fidelity0, P0),
        fidelity_total(Fidelity0, T0), P0 < T0
    ->  selectchk(functions(auto), Header, Header1),
        Long = migration(Meta, program(Header1, Items), Ledger, Tests),
        atomic_list_concat([LEFile, '.long'], LongFile),
        write_texts(Long, Dir, Base, LongFile, Options, _),
        catch(migration_fidelity(LongFile, Tests, Fidelity1), _, Fidelity1 = none),
        (   fidelity_passed(Fidelity1, P1), P1 > P0
        ->  copy_file(LongFile, LEFile), Fidelity = Fidelity1,
            print_message(informational, format("~w: the long form passes ~w source tests, the short ~w: the long form is kept", [Base, P1, P0]))
        ;   Fidelity = Fidelity0,
            %  the long form wrote its own files of the cases, under the
            %  same names: the short form's are written again
            (   ( option(cases_file(true), Options) ; option(cases_files(_), Options) )
            ->  write_texts(Migration, Dir, Base, LEFile, Options, _)
            ;   true
            )
        ),
        delete_file(LongFile)
    ;   Fidelity = Fidelity0
    ).

fidelity_passed(fidelity(P, _, _, _), P).
fidelity_total(fidelity(P, F, E, _), T) :- T is P + F + E.

%!  migration_texts_split(+Migration, +Base, +K, -Text, -CaseTexts, -Issues) is det.
%
%   The program without its scenarios and queries, and the K files that
%   have them, as CaseBase-Text pairs (write_migration/5: cases_file(true)
%   is one file, <Base>_cases; cases_files(MaxBytes) more, <Base>_cases_1,
%   ..., the queries in the first). Each file of the cases includes the
%   program; the program includes the scenarios of each.
migration_texts_split(Migration0, Base, K, Text, CaseTexts, Issues) :-
    migration_pending(Migration0, Migration),
    Migration = migration(_Meta, program(Header0, Items0), _Ledger, Tests),
    source_tests_scenarios(Tests, Scenarios),
    append(Items0, Scenarios, Items),
    partition(case_item, Items, Cases, Rules),
    partition(query_item, Cases, Queries, Scens),
    atom_concat(Base, '_cases', CasesBase0),
    (   K =< 1
    ->  Chunks = [Cases], Bases = [CasesBase0]
    ;   chunks(Scens, K, Chunks0),
        Chunks0 = [C1|Cs], append(Queries, C1, Q1), Chunks = [Q1|Cs],
        length(Chunks, NC),
        findall(B, ( between(1, NC, N), format(atom(B), '~w_~w', [CasesBase0, N]) ), Bases)
    ),
    (   Cases == []
    ->  Header1 = Header0
    ;   ( selectchk(scenarios(S0), Header0, H0) -> true ; S0 = [], H0 = Header0 ),
        append(S0, Bases, S1),
        append(H0, [scenarios(S1)], Header1)
    ),
    with_disclaimer(Header1, Header),
    le_write(program(Header, Rules), Text, Issues1),
    %  each file of the cases: the program's words (not written again) and its cases
    include(declaration_item, Items, Decls0),
    maplist(as_included, Decls0, Decls),
    findall(H, ( member(H, Header0), cases_header_item(H) ), CH0),
    foldl(case_text(Header0, CH0, Base, Decls), Bases, Chunks, CaseTexts, Issues1, Issues).

case_text(Header0, CH0, Base, Decls, CB, Chunk, CB-CT, Is0, Is) :-
    (   memberchk(kb(KB), Header0)
    ->  atom_concat(Base, Suffix, CB), atom_concat(KB, Suffix, CK)
    ;   CK = CB
    ),
    append([[kb(CK)], CH0, [includes([Base]), library_functions(false)]], CHeader),
    append(Decls, Chunk, CasesItems),
    le_write(program(CHeader, CasesItems), CT, Is1),
    append(Is0, Is1, Is).

query_item(query(_, _)).

%   Items in K groups of about the same size (the size of each item's term),
%   in their order.
chunks(Items, K, Chunks) :-
    maplist([I, W-I]>>( term_size(I, W0) -> W = W0 ; W = 1 ), Items, WIs),
    foldl([W-_, S0, S]>>(S is S0 + W), WIs, 0, Total),
    Target is Total / K,
    chunk_(WIs, Target, 0, [], Chunks0),
    exclude(==([]), Chunks0, Chunks).

chunk_([], _, _, Acc, [Chunk]) :- reverse(Acc, Chunk).
chunk_([W-I|WIs], Target, S0, Acc, Chunks) :-
    S is S0 + W,
    (   Acc \== [], S > Target
    ->  reverse(Acc, Chunk), Chunks = [Chunk|Chunks1],
        chunk_(WIs, Target, W, [I], Chunks1)
    ;   chunk_(WIs, Target, S, [I|Acc], Chunks)
    ).

case_item(scenario(_, _, _)).
case_item(scenario(_, _)).
case_item(query(_, _)).

declaration_item(I) :- functor(I, F, _),
    memberchk(F, [template, function, fluent, event, action, constant]).

%   A declaration the cases file has from the program it includes: known to
%   the writer, not written again.
as_included(template(F, T), template(F, T, [included])) :- !.
as_included(template(F, T, A), template(F, T, [included|A])) :- !.
as_included(function(F, T), function(F, T, [included])) :- !.
as_included(function(F, T, A), function(F, T, [included|A])) :- !.
as_included(constant(F, N, V), template(F, T, [included])) :- !,
    le_writer:constant_template_text(N, V, T).
as_included(constant(F, N, V, _), template(F, T, [included])) :- !,
    le_writer:constant_template_text(N, V, T).
as_included(I0, I) :-
    I0 =.. [K, F, T, A], memberchk(K, [fluent, event, action]), !,
    I =.. [K, F, T, [included|A]].
as_included(I, I).

cases_header_item(target(_)).
cases_header_item(language(_)).

%!  with_disclaimer(+Header0, -Header) is det.
%
%   Header0 with the disclaimer (i18n/writer_words.csv, `twin_disclaimer`)
%   as its last comment, wrapped at 78 columns, after an empty comment line
%   when other comments come before it. A header that has it already is left
%   as it is.
with_disclaimer(Header0, Header) :-
    %  in the program's own language, not the one that happened to be
    %  active (an English Catala twin had the French text: B11, step 2.7)
    (   memberchk(language(L), Header0), le_writer:writer_word(twin_disclaimer, L, D0)
    ->  D = D0
    ;   le_writer:writer_word(twin_disclaimer, en, D)
    ),
    wrap_words(D, 78, Wrapped),
    (   memberchk(comment(Wrapped), Header0)
    ->  Header = Header0
    ;   memberchk(comment(_), Header0)
    ->  atomic_list_concat(['\n', Wrapped], C),
        append(Header0, [comment(C)], Header)
    ;   append(Header0, [comment(Wrapped)], Header)
    ).

wrap_words(Text, Width, Wrapped) :-
    split_string(Text, " ", " ", Words0),
    exclude(==(""), Words0, Words),
    wrap_lines(Words, Width, Lines),
    atomic_list_concat(Lines, '\n', Wrapped).

wrap_lines([], _, []).
wrap_lines([W|Ws], Width, [Line|Lines]) :-
    fill_line(Ws, Width, W, Line, Rest),
    wrap_lines(Rest, Width, Lines).

fill_line([W|Ws], Width, Acc, Line, Rest) :-
    string_length(Acc, LA), string_length(W, LW),
    LA + 1 + LW =< Width, !,
    atomic_list_concat([Acc, ' ', W], Acc1),
    fill_line(Ws, Width, Acc1, Line, Rest).
fill_line(Ws, _, Line, Line, Ws).

		 /*******************************
		 *   EXPECTATIONS NOT YET DUE   *
		 *******************************/

%!  migration_pending(+Migration0, -Migration) is det.
%
%   An expectation whose query depends on what an untranslated residue block
%   must conclude cannot hold until the block is translated: it becomes
%   pending(residue(Id), Expectation) — written as a comment in its scenario,
%   counted in the ledger — instead of a test the twin fails by
%   construction. A residue item declares what it concludes with the option
%   concludes([F, ...]) (IR functors); a query depends on it when its body
%   reaches one of them through the IR's rules. A reader may also mark an
%   expectation pending itself: pending(Reason, expects(...)) in a test.
migration_pending(M, M) :-
    %  walked already (write_migration/5 walks once, then hands the result to
    %  migration_text/3 and the ledger, which walked it again each: B21)
    M = migration(Meta, _, _, _), is_list(Meta), memberchk(pending_walked, Meta), !.
migration_pending(migration(Meta0, IR, Ledger, Tests0), migration(Meta, IR, Ledger, Tests)) :-
    ( is_list(Meta0) -> Meta = [pending_walked|Meta0] ; Meta = Meta0 ),
    IR = program(_, Items),
    findall(Id-Fs, ( member(residue(Id, Opts), Items), memberchk(concludes(Fs), Opts), Fs \== [] ), Rs),
    (   Rs == []
    ->  Tests = Tests0
    ;   rule_graph(Items, Graph),
        query_waits(Items, Graph, Rs, [], Waits),
        overrides(Items, Overrides0),
        %  (the refinement walks the waiting pairs again for each set of
        %  given values; on a tax twin, hundreds of cases each giving a
        %  different set, that took hours: it is left out there, and those
        %  expectations wait as before. The work is the sets of given
        %  values, times the waiting pairs, times the rules a walk may
        %  visit: the RSA's 207 cases share few sets, and a bound on the
        %  cases alone had left 205 of them out.)
        length(Waits, NW), rb_size(Graph, NG),
        (   Overrides0 == [] -> Overrides = []
        ;   findall(Cut, ( member(T, Tests0), test_cut(Overrides0, T, Cut), Cut \== [] ), Cuts0),
            sort(Cuts0, Cuts), length(Cuts, NC),
            ( NC * NW * NG =< 50000000 -> Overrides = Overrides0 ; Overrides = [] )
        ),
        empty_assoc(Memo0),
        foldl(pending_test(Items, Graph, Rs, Overrides, Waits), Tests0, Tests, Memo0, _)
    ).

query_waits(Items, Graph, Rs, Cut, Waits) :-
    findall(Q-Id, ( member(query(Q, B), Items), body_functors(B, QFs),
                    reachable(Graph, QFs, Cut, Seen),
                    member(Id-Fs, Rs), once(( member(T, Fs), rb_lookup(T, _, Seen) )) ), Waits).

%   The pairs of Waits0 (a query, a residue block it reaches) that still
%   hold when the walk stops at Cut: only those pairs are walked again, and
%   each walk stops at the block's first conclusion it meets. (Walking
%   every query again for every case made a tax twin's build take hours:
%   its cases give different sets of values.)
still_waiting(Items, Graph, Rs, Cut, Waits0, Waits) :-
    include(still_waits(Items, Graph, Rs, Cut), Waits0, Waits).

still_waits(Items, Graph, Rs, Cut, Q-Id) :-
    once(member(query(Q, B), Items)), body_functors(B, QFs),
    memberchk(Id-Fs, Rs),
    list_to_ord_set(Fs, Targets),
    rb_new(Seen0),
    reaches(QFs, Graph, Cut, Targets, Seen0).

reaches([F|Fs], Graph, Cut, Targets, Seen0) :-
    (   ord_memberchk(F, Cut) -> reaches(Fs, Graph, Cut, Targets, Seen0)   % (the case gives it)
    ;   ord_memberchk(F, Targets) -> true
    ;   rb_lookup(F, _, Seen0) -> reaches(Fs, Graph, Cut, Targets, Seen0)
    ;   rb_insert_new(Seen0, F, true, Seen1),
        ( \+ ord_memberchk(F, Cut), rb_lookup(F, Cs, Graph) -> append(Cs, Fs, Next) ; Next = Fs ),
        reaches(Next, Graph, Cut, Targets, Seen1)
    ).

%   A rule whose first alternative is the value a case gives (an
%   `overridable` rule: the given value, otherwise the rule's own, as a
%   Catala `context` variable): Head functor - the given value's functor.
%   Also a rule that only reads another value, for what a residue block
%   concludes (a twin's rule for the given value of a variable left as
%   residue): a case that gives that value has the conclusion without the
%   block.
overrides(Items, Pairs) :-
    findall(F-G, ( ( member(rule(H, B, _), Items) ; member(rule(H, B), Items) ),
                   callable(H), override_given(B, Given), compound(Given), \+ connective(Given),
                   functor(H, F, _), functor(Given, G, _), F \== G ), Pairs0),
    findall(F-G, ( ( member(rule(H, B, _), Items) ; member(rule(H, B), Items) ),
                   callable(H), functor(H, F, _), residue_conclusion(Items, F),
                   only_reads(B, Given), functor(Given, G, _), F \== G ), Pairs1),
    append(Pairs0, Pairs1, Pairs2),
    sort(Pairs2, Pairs).

residue_conclusion(Items, F) :-
    member(residue(_, Opts), Items), memberchk(concludes(Fs), Opts), memberchk(F, Fs), !.

%   (a type guard first: `the person is an individu and ...`)
only_reads(and(T, B), G) :- !, compound(T), functor(T, is_a, 2), only_reads(B, G).
only_reads(G, G) :- compound(G), \+ connective(G), \+ functor(G, is_a, 2).

%   (under the guard of a dated version of the rule, too)
override_given(otherwise([Given|_]), Given) :- !.
override_given(and(_, B), Given) :- override_given(B, Given).

%   A case that gives such a value does not wait for the residue behind
%   the rule it overrides: the walk stops at that rule (the housing
%   allowance's resources, which every case of the cross-check gives,
%   hid the personal participation that reads them).
%   (one walk per set of given values: the cases of a tax twin mostly give
%   the same ones)
pending_test(Items, Graph, Rs, Overrides, Waits0, test(I, D, L, F, E0), test(I, D, L, F, E), Memo0, Memo) :-
    test_cut(Overrides, test(I, D, L, F, E0), Cut),
    (   ( Cut == [] ; Waits0 == [] ) -> Waits = Waits0, Memo = Memo0
    ;   get_assoc(Cut, Memo0, Waits) -> Memo = Memo0
    ;   still_waiting(Items, Graph, Rs, Cut, Waits0, Waits), put_assoc(Cut, Memo0, Waits, Memo)
    ),
    maplist(pending_expectation(Waits), E0, E).

%   The rules a test's given values override: where its walks stop. A rule
%   whose value the test itself expects is overridden only when a given
%   value is for that same thing (the same family, the same month): the
%   RSA's cases give `ppa_fictive` for the months before, and expect it for
%   their own month, which the given values do not give.
test_cut(Overrides, test(_, _, _, F, E), Cut) :-
    (   Overrides == []
    ->  Cut = []
    ;   findall(G, ( sub_term(T, F), compound(T), functor(T, G, _) ), Gs0), sort(Gs0, Gs),
        findall(H, ( member(H-G, Overrides), ord_memberchk(G, Gs), \+ expected_not_given(H, G, F, E) ), Cut0),
        sort(Cut0, Cut)
    ).

expected_not_given(H, G, F, E) :-
    sub_term(A, E), compound(A), functor(A, H, N), N >= 2,
    A =.. [_|AArgs], append(Key, [_], AArgs),
    \+ ( sub_term(T, F), compound(T), functor(T, G, N), T =.. [_|TArgs], append(Key, [_], TArgs) ), !.

pending_expectation(Waits, E0, E) :-
    (   E0 = expects(Q, _) ; E0 = expects(Q, _, _) ),
    findall(Id, member(Q-Id, Waits), Ids0), sort(Ids0, Ids), Ids \== []
    ->  atomic_list_concat(Ids, ', ', IdsA),
        format(atom(Why), 'waits for residue ~w', [IdsA]),
        E = pending(Why, E0)
    ;   E = E0.

%   A red-black tree from each rule head functor to its callees (several
%   rules merge). A tree, not a list: a twin of a whole tax code has
%   thousands of rules, and every query walks the graph.
rule_graph(Items, Graph) :-
    findall(F-Cs, ( ( member(rule(H, B, _), Items) ; member(rule(H, B), Items) ),
                    callable(H), functor(H, F, _), body_functors(B, Cs) ), Pairs0),
    keysort(Pairs0, Pairs),
    group_pairs_by_key(Pairs, Groups),
    findall(F-All, ( member(F-Css, Groups), append(Css, All0), sort(All0, All) ), Graph0),
    list_to_rbtree(Graph0, Graph).

body_functors(B, Fs) :-
    findall(F, ( sub_term(G, B), compound(G), \+ connective(G), functor(G, F, _) ), Fs0),
    findall(F, ( sub_term(G, B), atom(G), G \== true, F = G ), Fs1),
    append(Fs0, Fs1, Fs2), sort(Fs2, Fs).

connective(G) :- functor(G, F, N), memberchk(F/N, [and/2, or/2, not/1, (',')/2, (;)/2, (\+)/1,
                                                   forall/2, agg/4, otherwise/1, according_to/2]).

%   Seen: the functors Starts reach through Graph, Starts among them, as a
%   red-black tree. Computed once per query, then checked against every
%   residue block: walking the graph once per (query, block) pair, over
%   lists, never finished on the income-tax twin of openfisca-france.
%   Cut: functors reached but not followed (a value the case gives).
reachable(Graph, Starts, Cut, Seen) :-
    rb_new(Seen0),
    reach(Starts, Graph, Cut, Seen0, Seen).

reach([], _, _, Seen, Seen).
reach([F|Fs], Graph, Cut, Seen0, Seen) :-
    (   rb_lookup(F, _, Seen0)
    ->  reach(Fs, Graph, Cut, Seen0, Seen)
    ;   rb_insert_new(Seen0, F, true, Seen1),
        ( \+ memberchk(F, Cut), rb_lookup(F, Cs, Graph) -> append(Cs, Fs, Next) ; Next = Fs ),
        reach(Next, Graph, Cut, Seen1, Seen)
    ).

pending_count(Tests, N) :-
    aggregate_all(count, ( member(test(_, _, _, _, Es), Tests), member(pending(_, _), Es) ), N).

		 /*******************************
		 *          THE LEDGER          *
		 *******************************/

%!  ledger_counts(+Ledger, -Counts) is det.
%
%   Counts is counts(Encoded, Approximated, Residue).
%!  ledger_text_counts(+Ledger, -Skipped, -NotAddressed) is det.
%
%   The two verdicts of a conversion from text (see the module header).
ledger_text_counts(Ledger, S, N) :-
    aggregate_all(count, member(entry(_, _, skipped, _, _, _), Ledger), S),
    aggregate_all(count, member(entry(_, _, not_addressed, _, _, _), Ledger), N).

ledger_counts(Ledger, counts(E, A, R)) :-
    aggregate_all(count, member(entry(_, _, encoded, _, _, _), Ledger), E),
    aggregate_all(count, member(entry(_, _, approximated, _, _, _), Ledger), A),
    aggregate_all(count, member(entry(_, _, residue, _, _, _), Ledger), R).

%!  ledger_markdown(+Migration, +Fidelity, -Markdown) is det.
%
%   Fidelity is migration_fidelity/3's result, or `none`.
ledger_markdown(Migration0, Fidelity, Markdown) :-
    migration_pending(Migration0, migration(Meta, _IR, Ledger, Tests)),
    with_output_to(string(Markdown), write_ledger(Meta, Ledger, Tests, Fidelity)).

write_ledger(Meta, Ledger, Tests, Fidelity) :-
    option(program(Program), Meta, program),
    option(source(System), Meta, 'the source'),
    format("# Migration ledger: ~w~n~n", [Program]),
    format("Source: ~w", [System]),
    (   option(artifacts(As), Meta), As \== []
    ->  atomic_list_concat(As, ', ', AT), format(" — ~w", [AT])
    ;   true
    ),
    nl,
    ( option(translator(Tr), Meta) -> format("Translator: ~w~n", [Tr]) ; true ),
    ( option(date(D), Meta) -> format("Date: ~w~n", [D]) ; true ),
    ( option(licence(L), Meta) -> format("Source licence: ~w~n", [L]) ; true ),
    nl,
    ledger_counts(Ledger, counts(E, A, R)),
    ledger_text_counts(Ledger, Skipped, NotAddressed),
    Total is E + A + R + Skipped + NotAddressed,
    format("## Summary~n~n| Verdict | Source elements |~n|---|---|~n"),
    format("| encoded | ~w |~n| approximated | ~w |~n| residue | ~w |~n", [E, A, R]),
    ( Skipped > 0 -> format("| skipped | ~w |~n", [Skipped]) ; true ),
    ( NotAddressed > 0 -> format("| not addressed | ~w |~n", [NotAddressed]) ; true ),
    format("| **total** | ~w |~n~n", [Total]),
    write_fidelity_summary(Fidelity, Tests),
    format("A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person."),
    ( Skipped + NotAddressed > 0
    ->  format(" An element is **skipped** when it is not a rule (the note says why) and **not addressed** when it is a rule that nothing in the program encodes.")
    ;   true
    ),
    format("~n~n"),
    format("## Source elements~n~n| Source element | Kind | Verdict | Mapping | In the program | Note |~n|---|---|---|---|---|---|~n"),
    forall(member(entry(El, K, V, M, In, N), Ledger),
           ( maplist(md_cell, [El, K, V, M, In, N], Cs),
             atomic_list_concat(Cs, ' | ', Row),
             format("| ~w |~n", [Row]) )),
    nl,
    include(is_residue, Ledger, Residue),
    (   Residue == [] -> true
    ;   format("## Residue~n~n"),
        forall(member(entry(El, K, _, M, In, N), Residue),
               ( md_cell(El, ElT), md_cell(In, InT), md_cell(M, MT), md_cell(N, NT),
                 format("- **~w** (~w) — ~w; in the program: ~w. ~w~n", [ElT, K, MT, InT, NT]) )),
        nl
    ),
    write_wording_review(Meta),
    write_fidelity_detail(Fidelity).

%   The sentences whose places the shared rule could not name well
%   (le_argument_names.pl): each once, with what a person may do.
write_wording_review(Meta) :-
    (   option(wording_review(Rs), Meta), Rs = [_|_]
    ->  findall(T, member(review(T, _), Rs), Ts0), list_to_set(Ts0, Ts), length(Ts, N),
        format("## Wording to review~n~n~w sentence(s) have a place without a good name: it is called *a value* because the source's own name repeats a word of the sentence, or it still repeats one. The meaning is not affected; a better wording is a person's to give.~n~n", [N]),
        forall(member(T, Ts), format("- `~w`~n", [T])), nl
    ;   true
    ).

is_residue(entry(_, _, residue, _, _, _)).

write_fidelity_summary(none, Tests) :- !,
    length(Tests, N),
    format("Fidelity: ~w source test(s) translated to scenarios; not run.~n~n", [N]),
    write_pending_summary(Tests).
write_fidelity_summary(fidelity(Pass, Fail, Err, _), Tests) :-
    Total is Pass + Fail + Err,
    (   Total > 0 -> Pct is round(1000 * Pass / Total) / 10 ; Pct = 0 ),
    format("Fidelity: **~w of ~w** source test expectation(s) reproduced (~w%)", [Pass, Total, Pct]),
    ( Fail + Err > 0 -> format("; ~w fail, ~w could not be run", [Fail, Err]) ; true ),
    format(".~n~n"),
    write_pending_summary(Tests).

write_pending_summary(Tests) :-
    pending_count(Tests, N),
    (   N =:= 0 -> true
    ;   findall(W, ( member(test(_, _, _, _, Es), Tests), member(pending(W, _), Es) ), Ws0),
        sort(Ws0, Ws), atomic_list_concat(Ws, '; ', WT),
        format("**~w further expectation(s) are pending** (~w): they are written as comments in their scenarios, and are not counted above. Each is restored when what it waits for is done.~n~n", [N, WT])
    ).

write_fidelity_detail(none) :- !.
write_fidelity_detail(fidelity(_, _, _, Rows)) :-
    format("## Source tests~n~n| Source test | Query | Result | Detail |~n|---|---|---|---|~n"),
    forall(member(row(S, Q, R, D), Rows),
           ( md_cell(D, DT), format("| ~w | ~w | ~w | ~w |~n", [S, Q, R, DT]) )),
    nl.

md_cell(X, T) :-
    (   X == none -> T = ''
    ;   format(string(S0), '~w', [X]),
        split_string(S0, "|\n", "", Parts), atomic_list_concat(Parts, ' ', T)
    ).

%!  ledger_dict(+Migration, +Fidelity, -Dict) is det.
%
%   The ledger as JSON-ready data.
ledger_dict(Migration0, Fidelity, Dict) :-
    migration_pending(Migration0, migration(Meta, _, Ledger, Tests)),
    ledger_counts(Ledger, counts(E, A, R)),
    ledger_text_counts(Ledger, S, N),
    maplist(entry_dict, Ledger, Entries),
    length(Tests, NT),
    pending_count(Tests, NPending),
    fidelity_dict(Fidelity, FD),
    meta_dict(Meta, MD),
    Counts0 = _{encoded: E, approximated: A, residue: R},
    ( S + N > 0 -> Counts = Counts0.put(_{skipped: S, not_addressed: N}) ; Counts = Counts0 ),
    findall(_{scenario: SN, query: QS, reason: WS},
            ( member(test(Id, _, _, _, Es), Tests), member(pending(W, Exp), Es),
              scenario_name(Id, SN0), atom_string(SN0, SN),
              ( compound(Exp), arg(1, Exp, Q) -> json_text(Q, QS) ; QS = "" ),
              json_text(W, WS) ),
            Pending),
    Dict0 = _{meta: MD, counts: Counts,
              entries: Entries, source_tests: NT, pending_expectations: NPending,
              pending: Pending, fidelity: FD},
    (   option(wording_review(Rs), Meta), Rs = [_|_]
    ->  findall(TS, ( member(review(T, _), Rs), format(string(TS), "~w", [T]) ), Ts0), list_to_set(Ts0, Ts),
        Dict = Dict0.put(wording_to_review, Ts)
    ;   Dict = Dict0
    ).

entry_dict(entry(El, K, V, M, In, N), _{element: ElS, kind: KS, verdict: VS,
                                        mapping: MS, in_program: InS, note: NS}) :-
    maplist(json_text, [El, K, V, M, In, N], [ElS, KS, VS, MS, InS, NS]).

json_text(X, S) :- ( X == none -> S = "" ; format(string(S), '~w', [X]) ).

fidelity_dict(none, null) :- !.
fidelity_dict(fidelity(P, F, E, Rows), _{passed: P, failed: F, errors: E, tests: Ts}) :-
    maplist(row_dict, Rows, Ts).

row_dict(row(S, Q, R, D), _{scenario: SS, query: QS, result: RS, detail: DS}) :-
    maplist(json_text, [S, Q, R, D], [SS, QS, RS, DS]).

meta_dict(Meta, D) :-
    findall(K-V, ( member(M, Meta), M =.. [K, V0], K \== wording_review, meta_value(V0, V) ), Pairs),
    dict_pairs(D, _, Pairs).

meta_value(V0, V) :- is_list(V0), !, maplist(json_text, V0, V).
meta_value(V0, V) :- json_text(V0, V).

		 /*******************************
		 *           FIDELITY           *
		 *******************************/

%!  migration_fidelity(+LEFile, +Tests, -Fidelity) is det.
%
%   Runs the written program's expectations (runTestsFor/2) and reports each
%   one against the source test its scenario came from:
%   fidelity(Passed, Failed, Errors, Rows), Rows of row(Scenario, Query,
%   pass|fail|error, Detail).
migration_fidelity(File, Tests, fidelity(P, F, E, Rows)) :-
    tests_of_file(File, Results),
    findall(S, ( member(test(Id, _, _, _, _), Tests), scenario_name(Id, S) ), Names),
    include(result_of_tests(Names), Results, Mine),
    maplist(result_row, Mine, Rows),
    aggregate_all(count, member(row(_, _, pass, _), Rows), P),
    aggregate_all(count, member(row(_, _, fail, _), Rows), F),
    aggregate_all(count, member(row(_, _, error, _), Rows), E).

%   The program's tests run in a thread of their own, with stacks of their
%   own: the caller holds the whole migration (its rules, ledger and tests)
%   on its stacks, and the twin of a tax code (85,000 lines) ran out of
%   stack while it was being read for its tests, which then counted none.
%   Its load may take as long as its size needs: 300 seconds, or 100 per
%   megabyte of the program and its files of the cases (write_migration/5's
%   cases_files: RSA's 15 MB of scenarios take some 15 minutes to read).
tests_of_file(File, Results) :-
    load_seconds_for(File, Secs),
    thread_create(( set_load_seconds(Secs),
                    ( le_kbs:runTestsFor(File, test_file(_, Rs)) -> thread_exit(results(Rs)) ; thread_exit(none) ) ),
                  Id, []),
    thread_join(Id, Status),
    (   Status = exited(results(Results)) -> true
    ;   Status = exception(Ex) -> throw(Ex)
    ;   Results = []
    ).

load_seconds_for(File, Secs) :-
    file_directory_name(File, Dir), file_base_name(File, B),
    atomic_list_concat([Base|_], '.', B),          % (the long form's rsa.le.long too)
    atom_concat(Base, '_cases', Prefix),
    findall(Sz, ( ( F = File
                  ; directory_files(Dir, Fs), member(F0, Fs), atom_concat(Prefix, _, F0),
                    file_name_extension(_, le, F0), atomic_list_concat([Dir, '/', F0], F) ),
                  exists_file(F), size_file(F, Sz) ), Szs),
    sum_list(Szs, Bytes),
    ( current_prolog_flag(le_test_load_seconds, S0), number(S0) -> true ; S0 = 300 ),
    Secs is max(S0, ceiling(Bytes / 1000000 * 100)).

set_load_seconds(Secs) :-
    (   current_prolog_flag(le_test_load_seconds, _)
    ->  set_prolog_flag(le_test_load_seconds, Secs)
    ;   create_prolog_flag(le_test_load_seconds, Secs, [type(integer)])
    ).

result_of_tests(Names, R) :-
    result_scenario(R, S),
    ( Names == [] -> true ; memberchk(S, Names) ).

result_scenario(pass(_, S), S).
result_scenario(fail(_, S, _, _, _, _), S).
result_scenario(fail(_, S, _, _), S).
result_scenario(error(_, S, _), S).

result_row(pass(Q, S), row(S, Q, pass, none)).
result_row(fail(Q, S, Exp, Act, _, _), row(S, Q, fail, D)) :-
    format(string(D), "expected ~w, got ~w", [Exp, Act]).
result_row(fail(Q, S, Exp, Act), row(S, Q, fail, D)) :-
    format(string(D), "expected ~w, got ~w", [Exp, Act]).
result_row(error(Q, S, M), row(S, Q, error, M)).

		 /*******************************
		 *       WRITING IT ALL OUT     *
		 *******************************/

%!  write_migration(+Migration, +Dir, +BaseName, -Report) is det.
%
%   Writes <Dir>/<BaseName>.le, runs its source tests, and writes
%   <Dir>/<BaseName>.ledger.md and .ledger.json. Report is
%   report(LEFile, Issues, Counts, Fidelity).
write_migration(Migration0, Dir, Base, Report) :-
    write_migration(Migration0, Dir, Base, [], Report).

%!  write_migration(+Migration, +Dir, +Base, +Options, -Report) is det.
%
%   As write_migration/4. With cases_file(true) in Options, the scenarios
%   and the queries — the source tests, and any the translator wrote — go to
%   a second file, <Base>_cases.le, which includes the program
%   (`includes these resources:`); the program includes the scenarios of
%   that file (`includes these scenarios:`, language.md §14.3). A reader who
%   opens the twin sees its rules; the tests still run with the program
%   (MigrationsRenewalPlan §8, step 2.3). Not the default.
%   With cases_files(MaxBytes), a program whose text is longer than
%   MaxBytes characters is written so, its scenarios in as many files of
%   the cases as make each about MaxBytes (<Base>_cases_1.le, ...): no file
%   is too large to parse (the RSA twin of OpenFisca-France, 15 MB, overflowed
%   the tokenizer as one file). A shorter program is one file, as without
%   the option.
write_migration(Migration0, Dir, Base, Options, Report) :-
    migration_pending(Migration0, Migration1),
    %  the places of the translator's sentences, named by the shared rule
    %  (le_argument_names.pl); a form that passes fewer source tests than the
    %  one before it is not kept (a test may quote a label that went)
    named_migration(Migration1, [], Migration2),
    write_named(Migration2, Dir, Base, Options, Report2),
    Report2 = report(_, _, _, Fid2),
    (   ( Migration2 == Migration1 ; all_pass(Fid2) )
    ->  Report = Report2
    ;   named_migration(Migration1, [labels(false)], Migration3),
        write_named(Migration3, Dir, Base, Options, Report3),
        Report3 = report(_, _, _, Fid3),
        (   all_pass(Fid3)
        ->  Report = Report3
        ;   write_named(Migration1, Dir, Base, Options, Report1),
            Report1 = report(_, _, _, Fid1),
            maplist(passed_or_none, [Fid2, Fid3, Fid1], [P2, P3, P1]),
            best_form([P2-Migration2, P3-Migration3, P1-Migration1], Best),
            (   Best == Migration1
            ->  Report = Report1
            ;   write_named(Best, Dir, Base, Options, Report)
            )
        )
    ).

named_migration(migration(Meta0, IR0, Ledger, Tests), Opts, migration(Meta, IR, Ledger, Tests)) :-
    le_argument_names:argument_names(IR0, Opts, IR, Review),
    (   Review \== [], is_list(Meta0)
    ->  Meta = [wording_review(Review)|Meta0]
    ;   Meta = Meta0
    ).

all_pass(none).
all_pass(fidelity(_, 0, 0, _)).

passed_or_none(fidelity(P, _, _, _), P) :- !.
passed_or_none(_, 0).

%   The first form that passes the most source tests.
best_form(Ps, Best) :-
    findall(P, member(P-_, Ps), Counts), max_list(Counts, Max), memberchk(Max-Best, Ps).

write_named(Migration, Dir, Base, Options, report(LEFile, Issues, Counts, Fidelity)) :-
    make_directory_path(Dir),
    atomic_list_concat([Dir, '/', Base, '.le'], LEFile),
    %  a shipped library the program includes is copied beside it (a
    %  translator that already copies it loses nothing)
    (   Migration = migration(_, program(H, _), _, _), memberchk(includes(Libs), H)
    ->  forall(( member(L, Libs), atom(L), lib_dir(LD),
                 atomic_list_concat([LD, '/', L, '.le'], LF), exists_file(LF) ),
               copy_library(L, Dir))
    ;   true
    ),
    write_texts(Migration, Dir, Base, LEFile, Options, Issues),
    Migration = migration(_, _, Ledger, Tests),
    ledger_counts(Ledger, Counts),
    (   Tests == [] -> Fidelity = none
    ;   catch(migration_fidelity(LEFile, Tests, Fidelity0), E,
              ( print_message(error, E), Fidelity0 = none )),
        auto_functions_guard(Migration, Dir, Base, LEFile, Options, Tests, Fidelity0, Fidelity)
    ),
    ledger_markdown(Migration, Fidelity, MD),
    atomic_list_concat([Dir, '/', Base, '.ledger.md'], MDFile),
    write_text(MDFile, MD),
    ledger_dict(Migration, Fidelity, Dict),
    atomic_list_concat([Dir, '/', Base, '.ledger.json'], JFile),
    setup_call_cleanup(open(JFile, write, Out, [encoding(utf8)]),
                       json_write_dict(Out, Dict, [width(100)]),
                       close(Out)).

%!  copy_library(+Name, +Dir) is det.
%
%   Copies the shipped library lib/<Name>.le (and lib/<Name>.pl when there
%   is one) into Dir, beside the program that includes it: a migrated twin
%   is a self-contained directory. The library of E3, `temporal`, is the one
%   the translators use.
copy_library(Name, Dir) :-
    lib_dir(Lib),
    make_directory_path(Dir),
    forall(( member(Ext, [le, pl]),
             atomic_list_concat([Lib, '/', Name, '.', Ext], Src),
             exists_file(Src) ),
           ( atomic_list_concat([Dir, '/', Name, '.', Ext], Dst),
             copy_file(Src, Dst) )).

:- dynamic migration_dir/1.
:- prolog_load_context(directory, D), retractall(migration_dir(_)), assertz(migration_dir(D)).

lib_dir(Lib) :- migration_dir(D), atomic_list_concat([D, '/lib'], Lib).

write_text(File, Text) :-
    setup_call_cleanup(open(File, write, Out, [encoding(utf8)]),
                       write(Out, Text),
                       close(Out)).
