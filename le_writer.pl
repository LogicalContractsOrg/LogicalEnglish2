/** <module> The general Logical English writer: Migration IR -> LE text

    Every translator into Logical English — from Socotra product
    configurations, Oracle Intelligent Advisor rulebases, Miniscript policies,
    Solidity contracts, plain Prolog — ends with the same step: a set of
    clauses and a template dictionary become an LE document a lawyer can read
    and the LE server can run. This module is that step (extension E1 of
    lpsPlus/docs/migration/roadmap.md, §4.2 and §7.2). It is
    le_lps_write.pl's idea — render each literal through its template, name
    each variable from the type of the place it first appears in — taken from
    LPS internal terms to the whole of timeless LE: rules with nested
    and/or/negation, `for all cases in which`, aggregates, `otherwise`
    cascades, decision tables, provenance trailers, sections, scenarios with
    expectations, queries and residue markers.

    ## The Migration IR

    A program is `program(Header, Items)`. The IR is documented in full in
    docs/dev/migration.md; in short:

        Header:  kb(Name), target(prolog|lps), comment(Text),
                 includes([Resource, ...]), extends([Base, ...]), provenance_required,
                 facts_background([Program, ...]),
                 extensions(auto|true|false)
        Items:   template(F, "text with *a slot*", Additions)
                 fluent/event/action(F, Text, Additions)       (target lps)
                 constant(F, Name, Value)       a named value (`the constants are:`)
                 constant(F, Name, Value, Opts) the same, Opts [provenance(P)] its citation;
                     when every constant cites the same, the header cites it once
                 rule(Head, Body, Options)   fact(Head, Options)
                 table(Name, Options, Columns, Rows)
                 section(Name)   comment(Text)   blank   raw(Text)
                 residue(Id, Options)
                 scenario(Name, Lines, Options)   query(Name, Body)
                     a scenario's Lines are its facts, its expectations, and
                     table(Name, Options, Columns, Rows) for a table of its own
                 document(Name, Options)   view(Name, Sentences)
                 lps(InternalTerm)                              (target lps)
                 lps(InternalTerm, Options)   the same, with label(L), provenance(P),
                     comment(C): `rule L with provenance …:` before the sentence

    The functor F of a template is the translator's own name for it; the
    literals of the IR use it (`balance(Account, Amount)`), and the writer
    renders them through the template's words. LE derives its own functor
    from the words when it reads the document back, so the translator's name
    never needs to match LE's.

    ## What the writer promises, and what it checks

    It writes the CURRENT language: decision tables where the IR has tables,
    `otherwise` cascades where it has ordered alternatives, provenance
    trailers where it has source locations — not comments standing in for
    them. It writes CORE LE unless the header asks for the InsurLE
    extensions (`extensions(true)`): a nested group that has no line of its
    own to open with (an `otherwise` cascade, a conjunction whose first
    condition is a negation block, a universal or an aggregate) is written
    under one of its own plain conditions, moved to the front when that
    changes nothing (core_single/4); only when that is impossible does it
    fall back to an `all of` / `either` block of the extensions, and records
    an issue. A numbered outline (`numbered(true)`) is written only with the
    extensions; without them the rule is a plain body.

    Everything it cannot write is reported, never dropped silently:
    le_write/3 returns issue(Severity, Code, Message) terms. The round-trip
    tests (testing/test_le_writer.pl) check the claim that matters — that the
    document it writes reads back to the same clauses — on the example
    corpus and on plain Prolog programs.

    ## How variables are named

    From the type of the template place a variable first appears in: the
    first `person` is `a person`, the second `a second person`, and every
    later mention `the person` / `the second person`. A variable that takes
    part in arithmetic, a comparison, an aggregate or a Prolog goal also gets
    an id (`an amount A`, then `A`), because LE reads a bare word in an
    expression as a variable only when it is an id (docs/user/reference/language.md §6.1). In a
    query the first mention is `which person`.
*/

:- module(le_writer, [
    le_write/2,                  % +IR, -Text
    le_write/3,                  % +IR, -Text, -Issues
    ir_dicts/2,                  % +IR, -Dicts
    render_ground_literal/3,     % +Dicts, +Literal, -Text
    render_constant/2,           % +Value, -Text
    template_text_dict/2,        % +Text, -dict(FA, NTs, WV)
    function_shaped/1,           % +Text          (can it be a `the functions are:` line?)
    kb_to_ir/2,                  % +KB, -IR
    kb_to_ir/3,                  % +KB, +Options, -IR
    le_write_kb/2,               % +KB, -Text
    prolog_to_ir/3,              % +Terms, +Options, -IR
    prolog_file_to_ir/3,         % +File, +Options, -IR
    read_prolog_terms/2,         % +File, -Terms  (with s(CASP)'s operators)
    prolog_goal_ir/2             % +PrologBody, -IRBody
  ]).

:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(option)).
:- use_module(library(readutil)).
:- use_module(library(csv)).
:- use_module(le_i18n).
:- use_module(le_grammar).
:- use_module(le_tables).
:- use_module(tokenizer).
:- use_module(le_sugar).

:- dynamic issue_sink/1.
:- dynamic block_sink/1.         % the hoisting pass's record (hoist_blocks/3)
:- dynamic writer_word/3.        % writer_word(Key, Lang, Word): i18n/writer_words.csv

:- dynamic writer_dir/1.
:- prolog_load_context(directory, Dir), retractall(writer_dir(_)), assertz(writer_dir(Dir)).
:- initialization(load_writer_words).

%   The words the writer inserts (articles, ordinals, `which`), per
%   language, from i18n/writer_words.csv.
load_writer_words :-
    retractall(writer_word(_, _, _)),
    writer_dir(Dir),
    atomic_list_concat([Dir, '/i18n/writer_words.csv'], File),
    csv_read_file(File, [Header|Rows], [strip(true), convert(false)]),
    Header =.. [_, _|Langs],
    forall(( member(Row, Rows), Row =.. [_, Key|Cells] ),
           forall(nth1(I, Cells, Cell),
                  ( nth1(I, Langs, Lang),
                    ( Cell == '' -> true ; assertz(writer_word(Key, Lang, Cell)) ) ))).

writer_word(Key, Word) :-
    le_i18n:le_active_language(Lang),
    (   writer_word(Key, Lang, Word) -> true
    ;   writer_word(Key, en, Word)
    ).

%   s(CASP) annotations (`#pred p(X) :: '...'.`) and `not/1` as an operator,
%   for reading s(CASP) and Blawx sources (prolog_file_to_ir/3).
:- op(1150, fx, #).
:- op(1000, xfx, ::).

		 /*******************************
		 *        ENTRY POINTS          *
		 *******************************/

%!  le_write(+IR, -Text) is det.
%!  le_write(+IR, -Text, -Issues) is det.
%
%   Text is the Logical English document for the Migration IR
%   `program(Header, Items)`. Issues lists what could not be written as
%   asked: issue(Severity, Code, Message).
le_write(IR, Text) :-
    le_write(IR, Text, _).

le_write(program(Header, Items0), Text, Issues) :-
    option(min_max(MinMax), Header, arithmetic),
    b_setval(le_writer_min_max, MinMax),
    %  in the program's language: the copula of "... is *a value*" is its
    option(language(Lang0), Header, en),
    le_i18n:with_le_language(Lang0, le_writer:ladder_tables(Header, Items0, ItemsL)),
    le_i18n:with_le_language(Lang0, le_writer:auto_functions(Header, ItemsL, Items00)),
    library_functions(Header, Items00, Items1),
    one_query_per_name(Items1, Items),
    setup_call_cleanup(
        asserta(issue_sink([]), Ref),
        ( write_program(Header, Items, Text0),
          collect_issues(Issues) ),
        erase(Ref)),
    %  the long forms that language.md §18 can say shorter: lists of values
    %  and the conditions of a section (le_sugar.pl); sugar(false) keeps them
    (   ( option(sugar(false), Header) ; Lang0 \== en )
    ->  Text = Text0
    ;   le_sugar:le_sugar(Text0, [], Text)
    ).

%!  ladder_tables(+Header, +Items0, -Items) is det.
%
%   With ladder_tables(true) in the header: a rule whose body is an
%   `otherwise` ladder on one field — each alternative the same conditions,
%   then the field's value tested against a constant, then the conclusion's
%   value a constant; the last alternative perhaps the value alone — is
%   written as a decision table (first match, the key and the value as
%   columns) and one rule that reads the field and looks the value up
%   (MigrationsRenewalPlan §8, wave B; review 2, P1). The `else` stays an
%   `otherwise` of that rule, for a field with no value. Three alternatives
%   at least; other rules are left as they are.
ladder_tables(Header, Items0, Items) :-
    (   memberchk(ladder_tables(true), Header)
    ->  ir_dicts(program(Header, Items0), Dicts),
        foldl(ladder_item(Dicts), Items0, Itemss, 1, _),
        append(Itemss, Items)
    ;   Items = Items0
    ).

ladder_item(Dicts, rule(H, Body, Opts), Out, K0, K) :-
    compound(H), Body = otherwise(Alts), is_list(Alts),
    H =.. [HF|HArgs], last(HArgs, V), var(V),
    catch(ladder_parts(Alts, V, Common, Fields, Rows, Else), _, fail),
    length(HArgs, HN), lookup_td(Dicts, HF, HN, HTD), td_text(HTD, HText),
    quantity_head_words(HText, QWords, ValSlot),
    maplist(field_column(Dicts), Fields, Heads, Slots),
    sort(Slots, SS), length(SS, NS), length(Slots, NS),    % the places tell apart
    !,
    (   memberchk(label(L), Opts) -> TName0 = L ; format(atom(TName0), '~w_table', [HF]) ),
    format(atom(TName), '~w', [TName0]),
    format(atom(TF), '~w_by_table', [HF]),
    writer_word(ladder_for, For), writer_word(ladder_under_table, Under),
    kw(and, And), kw(marker_is, Is),
    format(atom(AndSep), ' ~w ', [And]), atomic_list_concat(Slots, AndSep, PlacesT),
    head_article(HText, Art),
    format(string(TText0), "~w ~w ~w ~w ~w ~w ~w ~w", [Art, QWords, For, PlacesT, Is, ValSlot, Under, TName]),
    normalize_space(string(TText), TText0),
    %  definitions at one level (Catala's, where two applying at once is a
    %  conflict): a table of unique match, which LE reports the same way
    ( memberchk(table_policy(Pol), Opts) -> true ; Pol = first ),
    ( memberchk(provenance(P), Opts) -> TOpts = [policy(Pol), provenance(P)] ; TOpts = [policy(Pol)] ),
    length(Fields, NFs), length(KVs, NFs),
    maplist([f(F, Ins), KV1, G]>>( append(Ins, [KV1], As), G =.. [F|As] ), Fields, KVs, Reads),
    append(KVs, [V], TArgs), TG =.. [TF|TArgs],
    append([Common, Reads, [TG]], BodyL), conj_of(BodyL, Body0),
    (   Else == none -> NewBody = Body0 ; NewBody = otherwise([Body0, Else]) ),
    append(Heads, [QWords], Columns),
    Out = [template(TF, TText, []), table(TName, TOpts, Columns, Rows), rule(H, NewBody, Opts)],
    K is K0 + 1.
ladder_item(_, I, [I], K, K).

%   A field's column heading (its words) and its place in the table's
%   template (its value's place: "*a date*").
field_column(Dicts, f(F, Ins), Head, Slot) :-
    length(Ins, NI), N is NI + 1,
    lookup_td(Dicts, F, N, TD), td_text(TD, Text),
    quantity_head_words(Text, Head, Slot).

td_text(td(_, _, _, _, _, _, Text), Text).

%   The article a template opens with ("the", "le", ...), or ''.
head_article(Text, Art) :-
    format(atom(T), '~w', [Text]),
    atomic_list_concat([W|_], ' ', T),
    (   memberchk(W, [the, le, la, les, o, a, el, der, die, das, il, lo]) -> Art = W ; Art = '' ).

%   (quantity_head_words/3 below gives the words without it)

conj_of([G], G) :- !.
conj_of([G|Gs], and(G, R)) :- conj_of(Gs, R).

%   "the modal factor of *an activity* is *a number*": the words before the
%   first place ("modal factor"), and the value's place ("*a number*").
quantity_head_words(Text0, Words, Slot) :-
    format(atom(Text), '~w', [Text0]),
    kw(marker_is, Is), atomic_list_concat([' ', Is, ' '], Sep),
    atomic_list_concat(Parts, Sep, Text), Parts = [_, _|_],
    last(Parts, Slot), sub_atom(Slot, 0, 1, _, '*'),
    Parts = [P1|_],
    atomic_list_concat(Ws0, ' ', P1),
    (   append(Ws1, [Prep, Pl|_], Ws0), sub_atom(Pl, 0, 1, _, '*'),
        memberchk(Prep, [of, for, on, at, in, de, du, des, do, da, del, von, di, 'd\'']) -> true
    ;   Ws1 = Ws0
    ),
    exclude([W]>>sub_atom(W, 0, 1, _, '*'), Ws1, Ws2),
    ( Ws2 = [Art|Ws3], memberchk(Art, [the, le, la, les, o, a, el, der, die, das, il, lo]) -> true ; Ws3 = Ws2 ),
    Ws3 \== [],
    atomic_list_concat(Ws3, ' ', Words).

%!  ladder_parts(+Alts, +V, -Common, -Fields, -Rows, -Else) is semidet.
%
%   The alternatives of a ladder: the conditions every one has (Common), the
%   fields every one reads and tests (Fields, f(Functor, OtherPlaces)), a row
%   of cells per alternative and its value, and the `else` (or none). An
%   alternative is Common, then reads of the fields each with tests of the
%   value read (a constant in the read; `= C`, `is in [...]`, comparisons),
%   then V given a constant. Three alternatives at least.
ladder_parts(Alts, V, Common, Fields, Rows, Else) :-
    maplist(body_conjuncts, Alts, Lists),
    append(AltLists, [LastL], Lists),
    (   ladder_alt(LastL, V, _, _, _)
    ->  Keyed = Lists, ElseRow = none, Else = none
    ;   append(_, [EA], LastL), constant_value(EA, V, EV),
        Keyed = AltLists, ElseRow = EV, conj_of(LastL, Else)
    ),
    Keyed = [A1|_], length(Keyed, NA), NA >= 3,
    ladder_alt(A1, V, Common, Fields, _),
    Fields \== [],
    maplist(ladder_row(V, Common, Fields), Keyed, KRows),
    length(Fields, NF),
    (   ElseRow == none -> Rows = KRows
    ;   length(Anys, NF), maplist(=(any), Anys), append(Anys, [ElseRow], ERow),
        append(KRows, [ERow], Rows)
    ).

ladder_row(V, Common, Fields, L, Row) :-
    ladder_alt(L, V, C, Fs, Cells-Val),
    C == Common, Fs == Fields,
    append(Cells, [Val], Row).

%   One alternative: Common, then the reads and their tests, then V = Val.
%   Fields in the order of their first read; a field read twice (a date
%   tested on two sides) is one column with both tests.
ladder_alt(L, V, Common, Fields, Cells-Val) :-
    append(Front, [Asg], L), constant_value(Asg, V, Val),
    append(Common, Rest, Front),
    \+ ( member(G, Common), ladder_read(G, _, _, _) ),
    Rest \== [],
    ladder_reads(Rest, [], Reads),
    Reads \== [],
    reads_fields(Reads, [], Fields),
    maplist(field_cell(Reads), Fields, Cells), !.

%   The fields read, in order, each once (no findall/3: it would copy the
%   variables of the other places, and the rows compare them with ==).
reads_fields([], Acc, Fields) :- reverse(Acc, Fields).
reads_fields([r(F, Ins, _)|Rs], Acc, Fields) :-
    (   member(f(F1, Ins1), Acc), F1 == F, Ins1 == Ins
    ->  reads_fields(Rs, Acc, Fields)
    ;   reads_fields(Rs, [f(F, Ins)|Acc], Fields)
    ).

%   r(F, Ins, Tests): each read of a field, and the tests of its value.
ladder_reads([], Acc, Reads) :- reverse(Acc, Reads).
ladder_reads([G|Gs], Acc, Reads) :-
    ladder_read(G, F, Ins, X), !,
    (   atomic(X) -> Tests = [(=)-X], Gs1 = Gs
    ;   var(X), take_tests(Gs, X, Tests, Gs1), Tests \== [],
        \+ ( member(G2, Gs1), sub_var(X, G2) )
    ),
    ladder_reads(Gs1, [r(F, Ins, Tests)|Acc], Reads).

ladder_read(G, F, Ins, X) :-
    compound(G), \+ ladder_test(G, _, _), \+ assign_goal(G, _, _),
    \+ control_structure(G), G \= prolog(_), G \= le_type_check(_, _),
    G =.. [F|Args], Args \== [], append(Ins, [X], Args),
    ( var(X) ; atomic(X) ).

take_tests([G|Gs], X, [T|Ts], Rest) :- ladder_test(G, Y, T), Y == X, !, take_tests(Gs, X, Ts, Rest).
take_tests(Gs, _, [], Gs).

%   A test of a value against a constant, as a cell's part.
ladder_test(X >= C, X, (>=)-C) :- ground(C).
ladder_test(X =< C, X, (=<)-C) :- ground(C).
ladder_test(X > C, X, (>)-C) :- ground(C).
ladder_test(X < C, X, (<)-C) :- ground(C).
ladder_test(le_ge(X, C), X, (>=)-C) :- ground(C).
ladder_test(le_le(X, C), X, (=<)-C) :- ground(C).
ladder_test(le_gt(X, C), X, (>)-C) :- ground(C).
ladder_test(le_lt(X, C), X, (<)-C) :- ground(C).
ladder_test(X = C, X, (=)-C) :- var(X), atomic(C).
ladder_test(le_equal_to(X, C), X, (=)-C) :- atomic(C).
ladder_test(X == C, X, (=)-C) :- atomic(C).
ladder_test(le_is_in(X, L), X, in-L) :- is_list(L), ground(L).
ladder_test(member(X, L), X, in-L) :- is_list(L), ground(L).

%   A field's cell in one alternative: its tests, from every read of it.
field_cell(Reads, f(F, Ins), Cell) :-
    findall(T, ( member(r(F1, Ins1, Ts), Reads), F1 == F, Ins1 == Ins, member(T, Ts) ), Tests),
    Tests \== [],
    tests_cell(Tests, Cell).

tests_cell([(=)-C], C) :- !.
tests_cell([in-L], or_list(L)) :- !.
tests_cell(Tests, cond(E)) :-
    \+ memberchk(in-_, Tests), \+ memberchk((=)-_, Tests),
    tests_expr(Tests, E).

tests_expr([T], T) :- !.
tests_expr([T|Ts], and(T, E)) :- tests_expr(Ts, E).

constant_value(G, V, Val) :-
    (   G = (V1 = Val) ; G = le_assign(V1, Val) ; G = (V1 is Val) ; G = le_equal_to(V1, Val) ),
    V1 == V, atomic(Val), !.

%!  auto_functions(+Header, +Items0, -Items) is det.
%
%   With functions(auto) in the header, every template of the form "... is
%   *a value*" (function_shaped/1) is declared a function, for a translator
%   that does not say which of its templates are (MigrationsRenewalPlan §8,
%   step 2.13): the writer may then write their values the short way. A
%   template with an opposite, a template that is a scenario's element only,
%   and a library's are left as they are (the libraries' own functions are
%   library_functions/3's). le_migration's write_migration/5 checks the
%   result against the source tests, and writes the long form instead when
%   the short one passes fewer of them.
auto_functions(Header, Items0, Items) :-
    (   memberchk(functions(auto), Header)
    ->  maplist(auto_function_item, Items0, Items)
    ;   Items = Items0
    ).

auto_function_item(template(F, Text), I) :- !, auto_function_item(template(F, Text, []), I).
auto_function_item(template(F, Text, Adds), function(F, Text, Adds)) :-
    \+ memberchk(included, Adds),
    \+ memberchk(opposite(_), Adds),
    function_shaped(Text), !.
auto_function_item(I, I).

%!  one_query_per_name(+Items0, -Items) is det.
%
%   A query written again under the same name, with the same body, is the
%   same query: the later copies are left out. A translator that writes a
%   query per source test wrote the same one hundreds of times (146 in the
%   RuleSpec twins, 109 in the Catala ones); its removal "by sort" kept them
%   all, since terms with fresh variables never compare equal (B10). A
%   query of the same name with ANOTHER body is kept, and noted.
one_query_per_name(Items0, Items) :-
    one_query_(Items0, [], Items).

one_query_([], _, []).
one_query_([query(N, B)|Is0], Seen, Is) :- !,
    (   memberchk(N-B0, Seen)
    ->  (   B0 =@= B
        ->  Is = Is1
        ;   note(warning, query_name_twice, "two queries named ~w with different bodies"-[N]),
            Is = [query(N, B)|Is1]
        ),
        one_query_(Is0, Seen, Is1)
    ;   Is = [query(N, B)|Is1],
        one_query_(Is0, [N-B|Seen], Is1)
    ).
one_query_([I|Is0], Seen, [I|Is]) :- one_query_(Is0, Seen, Is).

%!  library_functions(+Header, +Items0, -Items) is det.
%
%   A template a translator declares as a shared library's (`[included]`)
%   whose words are a function of that library (lib/<name>.le, `the
%   functions are:`) is that function, so the writer may write its value the
%   short way, as the library's own users do: `the year of the date` and not
%   `the year of the date is a number N`. The translators re-typed the
%   library's texts as plain templates (MigrationsRenewalPlan §3.1, item 2);
%   this reads the one source instead. A header `library_functions(false)`
%   keeps them plain templates.
library_functions(Header, Items0, Items) :-
    (   memberchk(library_functions(false), Header)
    ->  Items = Items0
    ;   %  only the functions of the libraries the program includes: a
        %  template of the same words in another resource (the Rune twins'
        %  own `rune.le` has `the text of *a value*`, a template there) is
        %  not lib/text's function
        ( memberchk(includes(Incs), Header) -> true ; Incs = [] ),
        library_function_texts(Texts0),
        findall(K, ( member(Lib-K, Texts0), memberchk(Lib, Incs) ), Texts),
        maplist(library_function_item(Texts), Items0, Items)
    ).

library_function_item(Texts, template(F, Text, Adds), function(F, Text, Adds)) :-
    memberchk(included, Adds),
    template_key(Text, Key),
    memberchk(Key, Texts),
    readable_as_operand(Key), !.

library_function_item(_, I, I).

%   A function without inputs is read inside another phrase only when its
%   phrase is a definite name (`the current date`): `the year of today` read
%   `today` as a name, and a DMN twin's rules for "false" fired so.
readable_as_operand(Key) :-
    (   sub_string(Key, B, _, _, " is "), sub_string(Key, 0, B, _, Phrase) -> true ; Phrase = Key ),
    (   sub_string(Phrase, _, _, _, "*") -> true
    ;   sub_string(Phrase, 0, _, _, "the ")
    ).

%   The words of a template, as one key: spaces normalised, no final full stop.
template_key(Text, Key) :-
    format(string(S0), "~w", [Text]),
    normalize_space(string(S1), S0),
    (   string_concat(S2, ".", S1) -> true ; S2 = S1 ),
    string_lower(S2, Key).

:- dynamic library_function_texts_cache/1.

%!  library_function_texts(-Keys) is det.
%
%   Library-Key pairs: the template keys of the functions that lib/*.le
%   declare (the lines of each `the functions are:` section, up to the blank
%   line that ends it), each with its library's name.
library_function_texts(Keys) :-
    library_function_texts_cache(Keys), !.
library_function_texts(Keys) :-
    writer_dir(Dir),
    atomic_list_concat([Dir, '/lib/*.le'], Pattern),
    expand_file_name(Pattern, Files),
    findall(Lib-K, ( member(F, Files), file_base_name(F, B), file_name_extension(Lib, _, B),
                     library_file_function(F, K) ), Ks0),
    sort(Ks0, Keys),
    assertz(library_function_texts_cache(Keys)).

library_file_function(File, Key) :-
    catch(read_file_to_string(File, Text, [encoding(utf8)]), _, fail),
    split_string(Text, "\n", "", Lines),
    append(_, [H|Rest], Lines),
    normalize_space(string(HN), H),
    sub_string(HN, 0, _, _, "the functions are:"),
    append(Section, After, Rest),
    ( After = [Blank|_] -> normalize_space(string(""), Blank) ; After == [] ), !,
    member(L, Section),
    normalize_space(string(LN), L), LN \== "",
    \+ sub_string(LN, 0, _, _, "%"),
    (   sub_string(LN, B, _, _, ";") -> sub_string(LN, 0, B, _, L1) ; L1 = LN ),
    template_key(L1, Key).

note(Severity, Code, Fmt-Args) :- !,
    format(string(Msg), Fmt, Args),
    note(Severity, Code, Msg).
note(_, _, _) :-
    %  The hoisting pass writes each rule once to see what it would make of
    %  it, and throws the text away: what it finds there is found again when
    %  the rule is written for good.
    nb_current(le_writer_quiet, true), !.
note(Severity, Code, Msg) :-
    (   retract(issue_sink(L))
    ->  asserta(issue_sink([issue(Severity, Code, Msg)|L]))
    ;   true
    ).

collect_issues(Issues) :-
    ( issue_sink(L) -> reverse(L, Issues0) ; Issues0 = [] ),
    list_to_set(Issues0, Issues).        % one report per distinct problem

		 /*******************************
		 *     THE TEMPLATE DICTIONARY  *
		 *******************************/

%   A writer dictionary entry:
%       td(F, N, WV, NTs, Kind, Adds, Text)
%   F/N the IR functor, WV the words-and-variables list of the template (as
%   le_grammar builds it), NTs the variable-type pairs, Kind template |
%   fluent | event | action, Adds the additions, Text the declaration text.

%!  ir_dicts(+IR, -Dicts) is det.
ir_dicts(program(_, Items), Dicts) :-
    findall(TD, ( member(I, Items), item_td(I, TD) ), Dicts),
    td_index(Dicts).

%   An index of Dicts by functor and arity, for lookup_td/4 and
%   lookup_td_for/3: they looked for a template by walking the whole list,
%   once for every literal written, and a workbook's twin (2,000 templates,
%   thousands of scenario facts) spent minutes there. The index is kept in
%   thread-local facts, and a (backtrackable) global variable names the list
%   it was made from: it is used only for that very list (same_term/2), and
%   any other list is walked as before.
td_index(Dicts) :-
    flag(le_writer_td_index, Id, Id + 1),
    findall(K-TD, ( member(TD, Dicts), td_key(TD, F, N), K = F/N ), KTDs),
    sort(1, @=<, KTDs, Sorted),          % stable: keeps the order of Dicts
    group_pairs_by_key(Sorted, Groups),
    %  (the index of the last few lists only: a writer may be at work inside
    %  another, the hoisting pass inside le_write/3)
    forall(( td_index_live(Old), Old < Id - 3 ),
           ( retract(td_index_live(Old)), retractall(td_indexed(Old, _, _, _)) )),
    forall(member((F/N)-TDs, Groups), assertz(td_indexed(Id, F, N, TDs))),
    assertz(td_index_live(Id)),
    b_setval(le_writer_td_index, td_index(Dicts, Id)).

:- thread_local td_indexed/4, td_index_live/1.

indexed_tds(Dicts, F, N, TDs) :-
    atom(F), integer(N),
    nb_current(le_writer_td_index, td_index(D0, Id)),
    same_term(D0, Dicts),
    td_index_live(Id), !,
    (   td_indexed(Id, F, N, TDs0) -> TDs = TDs0 ; TDs = [] ).

item_td(Item, TD) :-
    template_item(Item, _, _, _, Adds),
    memberchk(opposite(OText), Adds),
    %  The opposite form is a template of its own for writing a negative
    %  conclusion (the head of an `only if` rule): its LE functor is the one
    %  its words derive.
    template_text_dict(OText, dict([_|OArgs], ONTs, OWV)),
    wv_derives(OWV, OF),
    length(OArgs, N),
    TD = td(OF, N, OWV, ONTs, opposite, [], OText).
item_td(Item, td(F, N, WV, NTs, Kind, Adds, Text)) :-
    template_item(Item, Kind, F, Text, Adds),
    (   template_text_dict(Text, dict([_|Args], NTs, WV))
    ->  length(Args, N0),
        (   declared_arity(Item, N) -> true ; N = N0 ),
        (   N =:= N0 -> true
        ;   note(error, template_arity,
                 "template ~w/~w: its text '~w' has ~w place(s)"-[F, N, Text, N0]),
            fail
        )
    ;   note(error, bad_template, "template ~w: '~w' is not a template"-[F, Text]),
        fail
    ).

%!  function_shaped(+Text) is semidet.
%
%   Whether a template's text can be declared in `the functions are:` (§2.4):
%   it ends with the copula and one place — "the price of *a cup* is *an
%   amount*" — so its value may be written without that last place. For a
%   translator deciding which of the relations it found are functions: a
%   relation that does not end in its value ("*an exposure* is insured under
%   *a policy*", "... is *a value* under table rates") is not one.
function_shaped(Text0) :-
    to_text(Text0, Text),
    kw(marker_is, Is),
    atomic_list_concat([' ', Is, ' '], Sep),
    atomic_list_concat(Parts, Sep, Text), Parts = [_, _|_],
    last(Parts, Last),
    sub_atom(Last, 0, 1, _, '*'),
    sub_atom(Last, _, 1, 0, '*'),
    atomic_list_concat(Stars, '*', Last), length(Stars, 3).

to_text(X, A) :- ( atom(X) -> A = X ; atom_string(A, X) ).

template_item(template(F, Text), template, F, Text, []).
template_item(template(F, Text, Adds), template, F, Text, Adds).
%   A function is an ordinary template of the form "... is *a value*", declared
%   in `the functions are:` (§2.4): its sentence may be written without that
%   last place wherever the value is used, which is what write_rule/4 does
%   through compact_functions/4.
template_item(function(F, Text), function, F, Text, []).
template_item(function(F, Text, Adds), function, F, Text, Adds).
template_item(fluent(F, Text, Adds), fluent, F, Text, Adds).
template_item(event(F, Text, Adds), event, F, Text, Adds).
template_item(action(F, Text, Adds), action, F, Text, Adds).
%   A named constant is the template `the value of <name> is *a <type>*` with
%   its name (docs/user/reference/language.md §2.3); F is its functor.
template_item(constant(F, Name, Value), constant, F, Text, [defines_global(Name)]) :-
    constant_template_text(Name, Value, Text).
template_item(constant(F, Name, Value, _), constant, F, Text, [defines_global(Name)]) :-
    constant_template_text(Name, Value, Text).

constant_template_text(Name, Value, Text) :-
    kw(constant_value_of, VO), kw(marker_is, Is),
    constant_value_type(Value, Type),
    format(atom(Text), '~w ~w ~w *a ~w*', [VO, Name, Is, Type]).

constant_value_type(V, number) :- number(V), !.
constant_value_type(V, text) :- string(V), !.
constant_value_type(_, thing).

declared_arity(Item, N) :-
    template_item(Item, _, F, _, Adds),
    ( memberchk(arity(N), Adds) -> true ; F = _/N ).

%!  template_text_dict(+Text, -Dict) is semidet.
%
%   The template dict LE itself builds for the declaration Text
%   ("*a person* is born in *a place* on *a date*"): dict(FA, NTs, WV).
template_text_dict(Text, dict(FA, NTs, WV)) :-
    tokenizer:tokenize(Text, Tokens0),
    exclude(is_indent, Tokens0, Tokens),
    %  The template alone, with no line of a document around it: a word of
    %  it that a section header opens with ("scenario", "the contract") must
    %  not end it. With no line-start table every position counts as a line
    %  start (le_grammar:at_line_start//0); a table holding one offset no
    %  token has makes none do.
    findall(O, le_grammar:line_start_offset(O), Saved),
    setup_call_cleanup(
        ( retractall(le_grammar:line_start_offset(_)),
          assertz(le_grammar:line_start_offset(-1)) ),
        phrase(le_grammar:template_instance(Parts), Tokens, []),
        le_grammar:restore_line_starts(Saved)),
    le_grammar:process_template(Parts, FA, NTs, WV).

is_indent(indent(_, _)).

td_key(td(F0, N, _, _, _, _, _), F, N) :- ( F0 = F/_ -> true ; F = F0 ).

lookup_td(Dicts, F, N, TD) :-
    indexed_tds(Dicts, F, N, TDs), !,
    TDs = [TD|_].
lookup_td(Dicts, F, N, TD) :-
    member(TD, Dicts),
    td_key(TD, F, N), !.

%   Of several templates of one functor, the one whose place types agree
%   with the type hints of the literal's variables; otherwise the first.
lookup_td_for(Dicts, G, TD) :-
    functor(G, F, N),
    (   indexed_tds(Dicts, F, N, TDs0) -> true
    ;   findall(TD0, ( member(TD0, Dicts), td_key(TD0, F, N) ), TDs0)
    ),
    TDs0 = [First|More],
    (   More \== [], G =.. [_|Args],
        member(TD, [First|More]),
        TD = td(_, _, WV, NTs, _, _, _),
        forall(( nth1(I, Args, A), var(A), current_hint(A, HT) ),
               ( td_arg_type(WV, NTs, N, I, T0), clean_type(T0, HT) ))
    ->  true
    ;   TD = First
    ).

		 /*******************************
		 *         THE DOCUMENT         *
		 *******************************/

write_program(Header, Items, Text) :-
    option(language(Lang), Header, en),
    le_i18n:with_le_language(Lang, le_writer:write_program_(Header, Items, Text)).

write_program_(Header, Items0, Text) :-
    option(target(Target), Header, prolog),
    kb_name(Header, KBName),
    extensions_mode(Header, Ext),
    %  A group core LE cannot open with a plain condition of its own becomes
    %  a rule of its own before anything is written, so that its judgment is
    %  among the templates (hoist_blocks/4).
    hoist_blocks(Ext, Target, Items0, Items),
    ir_dicts(program(Header, Items), Dicts),
    Ctx = ctx(Dicts, Ext, Target),
    with_output_to(string(Text0),
        ( write_header(Header, Target, KBName),
          write_templates(Ctx, Items),
          write_constants(Items),
          write_tables(Ctx, Items),
          write_kb(Ctx, KBName, Items),
          write_scenarios(Ctx, Items),
          write_queries(Ctx, Items),
          write_views(Items) )),
    le_i18n:le_active_language(Lang),
    elide_text(Lang, Text0, Text).

%!  elide_text(+Lang, +Text0, -Text) is det.
%
%   The text as a speaker of Lang writes it: in a language with elisions
%   (languages.csv), a word that elides before a vowel does ("de une" →
%   "d'une", "la autre" → "l'autre", "de *une personne*" → "d'*une
%   personne*"), and a contraction is written as one word ("à le marché" →
%   "au marché", "si il" → "s'il"). A language with contractions and no
%   elisions (Portuguese) contracts always: "de o requerente" → "do
%   requerente". The parser reads both forms
%   (tokenizer:elide/4); text inside double quotes is left as it is.
elide_text(Lang, Text0, Text) :-
    (   catch(le_i18n:language_param(Lang, elisions, Els), _, fail),
        catch(le_i18n:language_param(Lang, contractions, Cons), _, fail),
        ( Els \== [] ; Cons \== [] )
    ->  %  A contraction with an indefinite article is read, not written:
        %  Portuguese "num" (em um) is the usage of Portugal only.
        exclude(indefinite_contraction(Lang), Cons, Cons1),
        split_string(Text0, "\"", "", Parts0),
        elide_parts(Parts0, outside, Els, Cons1, Parts),
        atomic_list_concat(Parts, '"', A), atom_string(A, Text)
    ;   Text = Text0
    ).

indefinite_contraction(Lang, _-[_, B]) :-
    le_i18n:class_member(Lang, article, B),
    \+ le_i18n:class_member(Lang, definite_article, B).

elide_parts([], _, _, _, []).
elide_parts([P0|Ps0], Where, Els, Cons, [P|Ps]) :-
    (   Where == outside -> elide_words(P0, Els, Cons, P), Next = inside
    ;   P = P0, Next = outside
    ),
    elide_parts(Ps0, Next, Els, Cons, Ps).

%   Word by word, keeping the spacing: a short form joins the next word.
%   Line by line: the first word of a line (a rule's conclusion, `la aide
%   logement ... si`) had been read with the line before it and never elided.
elide_words(S0, Els, Cons, S) :-
    split_string(S0, "\n", "", Ls0),
    maplist(elide_line(Els, Cons), Ls0, Ls),
    atomic_list_concat(Ls, '\n', S).

elide_line(Els, Cons, L0, L) :-
    split_string(L0, " ", "", Ws0),
    elide_list(Ws0, Els, Cons, Ws),
    atomic_list_concat(Ws, ' ', L).

elide_list([W1, W2|Ws0], Els, Cons, [CS, W2|Ws]) :-   % an 2021-10-09 → am 2021-10-09
    %  Only before a date: "am 2021-10-09" takes the article of the day's
    %  name, a bare number has none ("ein Gehalt von 1250000", not "vom").
    date_word(W2),
    \+ variable_word(W1),
    lower_atom(W1, A),
    le_i18n:le_active_language(Lang),
    once(le_i18n:value_contraction(Lang, Short, A)), !,
    cased(W1, Short, CS),
    elide_list(Ws0, Els, Cons, Ws).
elide_list([W1, W2|Ws0], Els, Cons, Ws) :-            % à le marché → au marché, si il → s'il
    \+ variable_word(W1), \+ variable_word(W2), \+ capital_word(W2),
    lower_atom(W1, A), lower_atom(W2, B),
    member(C-[A, B], Cons),
    (   Els == [] -> true                               % Portuguese: "de o" is always "do"
    ;   contracts_first(Els, Cons) -> true              % Italian: "a gli amici" is "agli amici"
    ;   vowel_start(W2) -> true                         % (s'il: the second word is the vowel)
    ;   sub_atom(B, _, 1, 0, s) -> true                 % (aux: before any word)
    ;   Ws0 = [W3|_], consonant_start(W3)               % (au, du: before a consonant, not h)
    ),
    !,
    cased(W1, C, CS),
    (   contracts_first(Els, Cons)                      % then elides: "dello anno" → "dell'anno"
    ->  elide_list([CS|Ws0], Els, Cons, Ws)
    ;   Ws = [CS|Ws1], elide_list(Ws0, Els, Cons, Ws1)
    ).
elide_list([W1, W2|Ws0], Els, Cons, Ws) :-             % de une → d'une, la autre → l'autre
    \+ variable_word(W1),
    lower_atom(W1, A), elidable(A, Els, Short), vowel_start(W2), !,
    cased(W1, Short, Sh),
    string_concat(Sh, "'", E0), string_concat(E0, W2, E),
    elide_list([E|Ws0], Els, Cons, Ws).
elide_list([W|Ws0], Els, Cons, [W|Ws]) :- !, elide_list(Ws0, Els, Cons, Ws).
elide_list([], _, _, []).

lower_atom(W, A) :- string_lower(W, L), atom_string(A, L).

%   A language whose contractions are themselves elided (Italian: dell' is
%   dello, which is "di lo") writes a contraction before any word, and then
%   elides it before a vowel ("di lo anno" → "dello anno" → "dell'anno").
%   French elides the second word instead ("à le autre" → "à l'autre").
contracts_first(Els, Cons) :-
    member(_-Full, Els), memberchk(Full-_, Cons), !.

%   A variable the writer named (NE, LE, DE): capitals only, two letters or
%   more. Elided as a word, `et NE est` became `et N'est`, and the rule read
%   another variable (openfisca-france's income tax: no deficit, no income).
variable_word(W) :-
    string_length(W, N), N >= 2,
    string_upper(W, W), string_lower(W, L), L \== W.

%   A date as an answer writes it: 2021-10-09, or 09.10.2021.
date_word(W) :-
    split_string(W, "-.", "", Ps), Ps = [_, _, _],
    forall(member(P, Ps), ( P \== "", string_codes(P, Cs), forall(member(C, Cs), code_type(C, digit)) )).

%   A word written in capitals, one letter or more: a variable (A, NE), never
%   an article. "o máximo de A e J" had become "o máximo da e J".
capital_word(W) :-
    string_upper(W, W), string_lower(W, L), L \== W.

%   The short form of a word that elides: the full form of an elision (de →
%   d), or a definite article one letter longer than the short form of the
%   article (la → l, as le → l).
elidable(A, Els, Short) :-
    member(Short-Full, Els),
    (   A == Full -> true
    ;   le_i18n:class_member(definite_article, Full), le_i18n:class_member(definite_article, A),
        atom_length(Short, SL), atom_length(A, L), L =:= SL + 1, sub_atom(A, 0, SL, _, Short)
    ), !.

%   Short, with a capital when W had one.
cased(W, Short, S) :-
    atom_string(Short, S0),
    (   sub_string(W, 0, 1, _, F), string_upper(F, F), \+ string_lower(F, F)
    ->  sub_string(S0, 0, 1, _, F1), sub_string(S0, 1, _, 0, R), string_upper(F1, FU), string_concat(FU, R, S)
    ;   S = S0
    ).

%   A word that starts with a consonant other than h (which may be mute:
%   "à l'hôtel").
consonant_start(W) :-
    string_codes(W, Cs0),
    ( Cs0 = [0'*|Cs] -> true ; Cs = Cs0 ),
    Cs = [C|_], code_type(C, alpha), \+ vowel_start(W),
    char_code(Ch, C), downcase_atom(Ch, L), L \== h.

%   A word that starts with a vowel, or a template's place that does
%   (`*une personne*`); not h, which may be aspirated.
vowel_start(W) :-
    string_codes(W, Cs0),
    ( Cs0 = [0'*|Cs] -> true ; Cs = Cs0 ),
    Cs = [C|_], code_type(C, alpha),
    char_code(Ch, C), downcase_atom(Ch, L),
    sub_atom('aeiouyàâäéèêëîïôöùûüœæ', _, 1, _, L), !.



kb_name(Header, Name) :- ( memberchk(kb(Name), Header) -> true ; Name = program ).

%   Whether the document may use the InsurLE extensions (`all of` / `either`
%   blocks, numbered outlines). Default false: what the writer produces must
%   read on a server without le_extensions.pl — the twins of other systems
%   are published that way. `extensions(true)` allows them; `extensions(auto)`
%   allows them when the module is loaded (its predicate, not its name: a
%   module-qualified goal in le_grammar creates the module `le_extensions`
%   without the file).
extensions_mode(Header, Ext) :-
    option(extensions(E), Header, false),
    (   E == auto
    ->  ( current_predicate(le_extensions:parse_numbered_body/7) -> Ext = true ; Ext = false )
    ;   Ext = E
    ).

write_header(Header, Target, KBName) :-
    forall(member(comment(C), Header), write_comment_block(0, C)),
    ( memberchk(comment(_), Header) -> nl ; true ),
    kw(meta_target, MT),
    format("~w: ~w.~n", [MT, Target]),
    (   memberchk(provenance_required, Header)
    ->  kw(provenance_required, PR), format("~w.~n", [PR])
    ;   true
    ),
    nl,
    %  `the knowledge base <name> extends <base>, <base>.` (docs/user/reference/lps-target.md §1.1)
    (   memberchk(extends(Bs), Header), Bs \== []
    ->  kw(kb_open, KOE), kw(kb_extends, KE),
        atomic_list_concat(Bs, ', ', BList),
        format("~w ~w ~w ~w.~n~n", [KOE, KBName, KE, BList])
    ;   true
    ),
    (   memberchk(includes(Rs), Header), Rs \== []
    ->  kw(kb_open, KO), kw(resources_include, RI),
        maplist(render_resource, Rs, RTs),
        atomic_list_concat(RTs, ',\n    ', RList),
        format("~w ~w ~w:~n    ~w.~n~n", [KO, KBName, RI, RList])
    ;   true
    ),
    %  `the knowledge base <name> includes these scenarios: <file>, ...`
    (   memberchk(scenarios(SRs), Header), SRs \== []
    ->  kw(kb_open, KOS), kw(scenarios_include, SIR),
        maplist(render_resource, SRs, SRTs),
        atomic_list_concat(SRTs, ',\n    ', SRList),
        format("~w ~w ~w:~n    ~w.~n~n", [KOS, KBName, SIR, SRList])
    ;   true
    ),
    %  `the facts background includes these resources: <program>, ...`
    %  (language.md §14.5)
    (   memberchk(facts_background(BRs), Header), BRs \== []
    ->  kw(facts_background_include, FBI),
        maplist(render_resource, BRs, BRTs),
        atomic_list_concat(BRTs, ',\n    ', BRList),
        format("~w:~n    ~w.~n~n", [FBI, BRList])
    ;   true
    ),
    (   memberchk(services(Ss), Header), Ss \== []
    ->  kw(kb_open, KO2), kw(services_include, SI),
        maplist(render_service, Ss, STs),
        atomic_list_concat(STs, ',\n    ', SList),
        format("~w ~w ~w:~n    ~w.~n~n", [KO2, KBName, SI, SList])
    ;   true
    ),
    forall(( member(setting(K, V), Header), lps_setting_kw(K, KK) ),
           ( kw(KK, KT), format("~w ~w.~n", [KT, V]) )),
    ( memberchk(setting(_, _), Header) -> nl ; true ).

lps_setting_kw(max_time, lps_max_time).
lps_setting_kw(max_real_time, lps_max_real_time).
lps_setting_kw(min_cycle_time, lps_min_cycle_time).

render_resource(R, T) :- format(atom(T), '~w', [R]).
render_service(service(Name, Address, Kind), T) :-
    kw(service_at, At), kw(service_as, As),
    format(atom(T), '~w ~w ~w ~w ~w', [Name, At, Address, As, Kind]).

		 /*******************************
		 *          TEMPLATES           *
		 *******************************/

write_templates(ctx(Dicts, _, Target), _Items) :-
    (   Target == lps
    ->  write_template_section(Dicts, event, events),
        write_template_section(Dicts, action, actions),
        write_template_section(Dicts, fluent, fluents)
    ;   true
    ),
    write_template_section(Dicts, function, functions),
    write_template_section(Dicts, template, templates).

%   `the constants are:` — one line per named value.
%   A constant may cite its source (constant/4, provenance(P)): on its line,
%   as a fact does, or once on the header when every constant cites the same.
write_constants(Items) :-
    findall(c(Name, Value, P),
            (   member(constant(_, Name, Value), Items), P = []
            ;   member(constant(_, Name, Value, Opts), Items),
                ( option(provenance(P0), Opts) -> provenance_parts(P0, P) ; P = [] )
            ),
            Cs),
    (   Cs \== []
    ->  kw(constants, Header),
        (   Cs = [c(_, _, P1)|_], P1 \== [],
            forall(member(c(_, _, P), Cs), P == P1), Cs = [_, _|_]
        ->  trailer_text(P1, HT),
            format("~w, ~w:~n", [Header, HT]),
            Line = header
        ;   format("~w:~n", [Header]),
            Line = own
        ),
        kw(marker_is, Is),
        forall(member(c(Name, Value, P), Cs),
               (   render_constant(Value, VT),
                   (   Line == own, P \== []
                   ->  trailer_text(P, TT),
                       format("    ~w ~w ~w, ~w.~n", [Name, Is, VT, TT])
                   ;   format("    ~w ~w ~w.~n", [Name, Is, VT])
                   )
               )),
        nl
    ;   true
    ).

write_template_section(Dicts, Kind, Key) :-
    include(td_kind(Kind), Dicts, Mine0),
    exclude(td_included, Mine0, Mine),
    (   Mine == []
    ->  true
    ;   kw(Key, Header),
        format("~w:~n", [Header]),
        forall(member(TD, Mine), write_template_line(TD)),
        nl
    ).

td_kind(Kind, TD) :- arg(5, TD, Kind).
td_included(TD) :- arg(6, TD, Adds), memberchk(included, Adds).

write_template_line(td(_, _, _, _, _, Adds, _)) :-
    memberchk(included, Adds), !.        % declared by an included resource
write_template_line(td(_, _, _, _, _, Adds, Text)) :-
    include(real_addition, Adds, Adds1),
    maplist(addition_text, Adds1, ATs),
    atomic_list_concat(ATs, '', Suffix),
    format("    ~w~w.~n", [Text, Suffix]).

real_addition(A) :- \+ A = arity(_), \+ A = comment(_), A \== included.

addition_text(undefined, T)     :- kw(undefined, K), format(atom(T), '; ~w', [K]).
addition_text(scenario_element, T) :- addition_text(undefined, T).
addition_text(assumable, T)     :- kw(unknown, K), format(atom(T), '; ~w', [K]).
addition_text(unknown, T)       :- addition_text(assumable, T).
addition_text(judged, T)        :- kw(judged, K), format(atom(T), '; ~w', [K]).
addition_text(memorable, T)     :- kw(memorable, K), format(atom(T), '; ~w', [K]).
addition_text(one_value, T)     :- kw(one_value, K), format(atom(T), '; ~w', [K]).
addition_text(prepositional, T) :- kw(prepositional, K), format(atom(T), '; ~w', [K]).
addition_text(opposite(O), T)   :- kw(opposite, K), format(atom(T), '; ~w: ~w', [K, O]).
addition_text(synonym(S), T)    :- kw(synonym, K), format(atom(T), '; ~w ~w', [K, S]).
addition_text(via_service(S), T) :- kw(via_service, K), format(atom(T), '; ~w ~w', [K, S]).
addition_text(known_as(F), T)   :- kw(known_as, K), format(atom(T), '; ~w ~w', [K, F]).
addition_text(chain_of(B), T)   :- kw(chain_of, K), format(atom(T), '; ~w: ~w', [K, B]).
addition_text(default(V), T)    :- kw(by_default, K), render_constant(V, VT), format(atom(T), '; ~w ~w', [VT, K]).
%   `; defines global` is no longer in the language (§2.3 replaced it with
%   `the constants are:` and §2.4 with functions): a translator that still
%   asks for it gets a warning, and nothing is written (B14).
addition_text(defines_global(G), '') :-
    note(warning, defines_global_removed,
         "`; defines global ~w` is no longer part of LE: declare a constant (constant/3) or a function"-[G]).

		 /*******************************
		 *            TABLES            *
		 *******************************/

write_tables(Ctx, Items) :-
    forall(member(table(Name, Opts, Columns, Rows), Items),
           write_table(Ctx, 0, Name, Opts, Columns, Rows)).

%   Indent is the column the header opens at: 0 for a table of its own, 4 for
%   one written among the facts of a scenario (its rows go four deeper).
write_table(_Ctx, Indent, Name, Opts, Columns, Rows) :-
    kw(table_open, TO),
    forall(member(comment(C), Opts), write_comment_block(Indent, C)),
    tab(Indent),
    format("~w ~w ", [TO, Name]),
    kw(marker_is, Is),
    (   option(loaded_from(File), Opts)
    ->  kw(table_loaded_from, LF),
        format("~w ~w ~w", [Is, LF, File])
    ;   format("~w", [Is])
    ),
    option(policy(Policy), Opts, unique),
    policy_key(Policy, PK), kw(table_with, With), kw(PK, PW),
    format(", ~w ~w", [With, PW]),
    (   option(provenance(Prov), Opts), Prov \== []
    ->  kw(with_provenance, WP),
        provenance_parts(Prov, Parts),
        rule_provenance_text(Parts, PT),
        format(", ~w ~w", [WP, PT])
    ;   true
    ),
    format(":~n"),
    RowIndent is Indent + 4,
    maplist(cell_header_text, Columns, HTs),
    (   option(loaded_from(_), Opts)
    ->  atomic_list_concat(HTs, ' | ', HLine),
        tab(RowIndent), format("~w~n~n", [HLine])
    ;   maplist(row_texts, Rows, RTs),
        column_widths([HTs|RTs], Ws),
        write_table_row(RowIndent, Ws, HTs),
        forall(member(RT, RTs), write_table_row(RowIndent, Ws, RT)),
        nl
    ).

policy_key(first, first_match).
policy_key(unique, unique_match).
policy_key(all, all_matches).

cell_header_text(C, T) :- format(atom(T), '~w', [C]).

row_texts(Row, Texts) :- maplist(cell_text, Row, Texts).

%   A cell: a constant; `any`; or_list([...]) (alternatives); cond(Expr) with
%   Expr built from Op-Value comparisons (`>=`-1) and and/2, or/2; quote(Q)
%   for a citation column; raw(Text).
cell_text(any, T) :- !, kw(table_any, T).
cell_text(raw(T0), T) :- !, format(atom(T), '~w', [T0]).
cell_text(quote(Q), T) :- !, render_string(Q, T).
cell_text(or_list(Vs), T) :- !,
    maplist(render_constant, Vs, Ts),
    kw(or, Or), format(atom(Sep), ' ~w ', [Or]),
    atomic_list_concat(Ts, Sep, T).
cell_text(cond(E), T) :- !, cond_text(E, T).
cell_text(V, T) :- render_constant(V, T).

cond_text(and(A, B), T) :- !, cond_text(A, TA), cond_text(B, TB), kw(and, K), format(atom(T), '~w ~w ~w', [TA, K, TB]).
cond_text(or(A, B), T) :- !, cond_text(A, TA), cond_text(B, TB), kw(or, K), format(atom(T), '~w ~w ~w', [TA, K, TB]).
cond_text(Op-V, T) :- !, cell_op(Op, OT), render_constant(V, VT), format(atom(T), '~w ~w', [OT, VT]).
cond_text(E, T) :- format(atom(T), '~w', [E]).

cell_op(>=, '>=').  cell_op(=<, '<=').  cell_op(<=, '<=').
cell_op(>, '>').    cell_op(<, '<').    cell_op(=, '=').
cell_op(\=, '!=').  cell_op('!=', '!=').

column_widths(Rows, Ws) :-
    Rows = [First|_], length(First, N),
    numlist(1, N, Is),
    maplist(column_width(Rows), Is, Ws).

column_width(Rows, I, W) :-
    findall(L, ( member(R, Rows), nth1(I, R, C), atom_length(C, L) ), Ls),
    max_list(Ls, W).

padded_cell(W, C, P) :-
    atom_length(C, L), Pad is W - L,
    length(Sp, Pad), maplist(=(' '), Sp),
    atomic_list_concat([C|Sp], P).

write_table_row(Indent, Ws, Cells) :-
    maplist(padded_cell, Ws, Cells, Padded),
    atomic_list_concat(Padded, ' | ', Line0),
    trim_right(Line0, Line),
    tab(Indent), format("~w~n", [Line]).

trim_right(A, T) :-
    atom_codes(A, Cs), reverse(Cs, R), drop_spaces(R, R1), reverse(R1, Cs1), atom_codes(T, Cs1).
drop_spaces([0' |T], R) :- !, drop_spaces(T, R).
drop_spaces(L, L).

		 /*******************************
		 *       THE KNOWLEDGE BASE     *
		 *******************************/

write_kb(Ctx, KBName, Items) :-
    include(ontology_fact, Items, Onto),
    (   Onto == [] -> true
    ;   kw(ontology, O),
        format("~w:~n", [O]),
        setup_call_cleanup(b_setval(le_writer_mode, fact),
                           forall(member(F, Onto), write_ontology_fact(Ctx, F)),
                           b_setval(le_writer_mode, none)),
        nl
    ),
    exclude(ontology_fact, Items, Items1),
    include(kb_item, Items1, KBItems0),
    group_effects(KBItems0, KBItems),
    kw(kb_open, KO), kw(kb_include, KI),
    format("~w ~w ~w:~n~n", [KO, KBName, KI]),
    write_kb_items(Ctx, KBItems).

%   The items one after the other. Consecutive facts of one template are
%   one block, with no blank line between them: a register of 3,000 facts
%   was half blank lines (MigrationsRenewalPlan §3.6).
write_kb_items(_, []).
write_kb_items(Ctx, [I|Is]) :-
    (   Is = [Next|_], same_template_facts(I, Next)
    ->  block_fact(I, I1)
    ;   I1 = I
    ),
    write_kb_item(Ctx, I1),
    write_kb_items(Ctx, Is).

same_template_facts(fact(H1, O1), fact(H2, O2)) :- !,
    \+ memberchk(comment(_), O1), \+ memberchk(comment(_), O2),
    callable(H1), callable(H2), H1 \= not(_), H2 \= not(_),
    functor(H1, F, N), functor(H2, F, N).
same_template_facts(fact(H1), N) :- !, same_template_facts(fact(H1, []), N).
same_template_facts(I, fact(H2)) :- !, same_template_facts(I, fact(H2, [])).
same_template_facts(lps(T1), lps(T2)) :-
    lps_plain_fact(T1), lps_plain_fact(T2),
    functor(T1, F, N), functor(T2, F, N).

lps_plain_fact(T) :-
    callable(T),
    \+ ( functor(T, F, _),
          memberchk(F, [initiated, terminated, updated, effects, reactive_rule, d_pre,
                        l_int, l_events, l_timeless, initial_state, achieve, observe,
                        (:-), maxTime, fluents, events, actions]) ).

block_fact(fact(H, O), fact(H, [blank(false)|O])) :- !.
block_fact(fact(H), fact(H, [blank(false)])) :- !.
block_fact(lps(T), lps_block(T)).



%   Adjacent causal laws of one event under the same conditions are one
%   sentence, `then A and it is not the case that B` (le_lps_write's
%   effects/3): what a source says in one rule — an Epilog operation, a
%   Drools modify — stays one sentence. LE-for-LPS reads it back as the
%   same laws.
group_effects([], []).
group_effects([lps(L)|Is0], [lps(G)|Is]) :-
    law_cause(L, Tr, Cs, E), !,
    adjacent_effects(Is0, Tr-Cs, Es, Is1),
    ( Es == [] -> G = L ; G = effects(Tr, Cs, [E|Es]) ),
    group_effects(Is1, Is).
group_effects([I|Is0], [I|Is]) :- group_effects(Is0, Is).

adjacent_effects([lps(L)|Is0], C, [E|Es], Is) :-
    law_cause(L, Tr, Cs, E), Tr-Cs =@= C, !,
    Tr-Cs = C,
    adjacent_effects(Is0, C, Es, Is).
adjacent_effects(Is, _, [], Is).

law_cause(initiated(Tr, F, Cs), Tr, Cs, initiated(F)).
law_cause(terminated(Tr, F, Cs), Tr, Cs, terminated(F)).
law_cause(updated(Tr, F, Old-New, Cs0), Tr, Cs, updated(F, Old, Expr)) :-
    ensure_lps_writer,
    le_lps_write:select_update_goal(Cs0, New, Expr, Cs).

%   A fact marked `ontology` goes to the ontology section (`the ontology
%   is:`), where it came from.
ontology_fact(fact(H, Opts)) :- memberchk(ontology, Opts), ground(H).

write_ontology_fact(Ctx, F) :-
    ( F = fact(H, _) -> true ; F = fact(H) ),
    clause_naming(Ctx, fact, H, true, St),
    render_head(Ctx, St, H, T),
    format("    ~w.~n", [T]).

kb_item(rule(_, _)).
kb_item(rule(_, _, _)).
kb_item(fact(_)).
kb_item(fact(_, _)).
kb_item(section(_)).
kb_item(comment(_)).
kb_item(blank).
kb_item(raw(_)).
kb_item(residue(_, _)).
kb_item(document(_, _)).
kb_item(lps(_)).
kb_item(lps(_, _)).
kb_item(constraint(_, _)).

write_kb_item(Ctx, rule(H, B)) :- !, write_kb_item(Ctx, rule(H, B, [])).
write_kb_item(Ctx, rule(H, B, Opts)) :- !,
    written_or_noted(rule, H, write_rule(Ctx, H, B, Opts)).
write_kb_item(Ctx, fact(H)) :- !, write_kb_item(Ctx, fact(H, [])).
write_kb_item(Ctx, fact(H, Opts)) :- !, write_fact(Ctx, H, Opts).
write_kb_item(_, section(Name)) :- !,
    kw(marker, M), kw(marker_is, Is),
    format("~w ~w ~w:~n~n", [M, Name, Is]).
write_kb_item(_, comment(C)) :- !, write_comment_block(0, C).
write_kb_item(_, blank) :- !, nl.
write_kb_item(_, raw(T)) :- !, format("~w~n~n", [T]).
write_kb_item(_, residue(Id, Opts)) :- !, write_residue(Id, Opts).
write_kb_item(_, document(Name, Opts)) :- !, write_document_facts(Name, Opts).
write_kb_item(Ctx, lps(Term)) :- !, write_lps_term(Ctx, Term).
write_kb_item(Ctx, lps_block(Term)) :- !,       % a fact the next one follows at once
    with_output_to(string(S0), write_lps_term(Ctx, Term)),
    (   string_concat(S1, "\n\n", S0) -> format("~w~n", [S1]) ; write(S0) ).
write_kb_item(Ctx, lps(Term, Opts)) :- !,
    forall(member(comment(C), Opts), write_comment_block(0, C)),
    write_rule_label(Opts),
    write_lps_term(Ctx, Term).
write_kb_item(Ctx, constraint(B, Opts)) :- !,
    written_or_noted(constraint, none, write_constraint(Ctx, B, Opts)).

%!  written_or_noted(+What, +Head, :Goal) is det.
%
%   Runs Goal, a writer of one rule or constraint, and emits its text only
%   when it succeeds. A writer that throws OR fails never drops the item
%   silently: an error issue is noted and the document gets a comment saying
%   which rule is missing and why.
written_or_noted(What, Head, Goal) :-
    (   catch(( with_output_to(string(Out), Goal) -> R = ok(Out) ; R = failed ), E, R = error(E))
    ->  true
    ;   R = failed
    ),
    (   R = ok(Out1)
    ->  write(Out1)
    ;   (   R = error(E1) -> message_to_codes(E1, Cs), atom_codes(Why, Cs)
        ;   Why = 'the writer found no form for it'
        ),
        (   Head \== none, callable(Head) -> functor(Head, F, N), format(atom(Which), ' for ~w/~w', [F, N])
        ;   Which = ''
        ),
        note(error, rule_not_written, "a ~w~w could not be written: ~w"-[What, Which, Why]),
        format("% a ~w~w the writer could not express (see the ledger): ~w~n~n", [What, Which, Why])
    ).

message_to_codes(E, S) :- catch(message_to_codes_(E, S), _, format(codes(S), '~q', [E])).
message_to_codes_(le_writer_error(Msg), S) :- !, format(codes(S), '~w', [Msg]).
message_to_codes_(E, S) :- format(codes(S), '~q', [E]).

write_comment_block(Indent, Text) :-
    split_string(Text, "\n", "", Lines),
    forall(member(L, Lines),
           ( tab(Indent), ( L == "" -> format("%~n") ; format("% ~w~n", [L]) ) )).

%   A residue marker: the source fragment no deterministic rule translated,
%   kept verbatim (as comments) where its translation belongs, between two
%   lines the Contract Assistant's residue mode recognises and fills in. The
%   TODO line is for a person reading the program: editors list and colour
%   TODO comments, and the fragment below it is what is left to do.
write_residue(Id, Opts) :-
    option(title(Title), Opts, ''),
    format("% RESIDUE ~w BEGIN: ~w~n", [Id, Title]),
    writer_word(todo_residue, Todo),
    format("% TODO: ~w~n", [Todo]),
    (   option(conclusion(S), Opts)
    ->  writer_word(residue_concludes, Kw), format("%   ~w: ~w~n", [Kw, S])
    ;   true
    ),
    (   option(provenance(P), Opts)
    ->  writer_word(residue_provenance, PKw), format("%   ~w: ~w~n", [PKw, P])
    ;   true
    ),
    (   option(locator(Loc), Opts) -> format("%   source: ~w~n", [Loc]) ; true ),
    (   option(note(Note), Opts) -> write_comment_block(0, Note) ; true ),
    (   option(source(Lang, Code), Opts)
    ->  format("%   ~w:~n", [Lang]),
        split_string(Code, "\n", "", CLs),
        forall(member(CL, CLs), format("%   | ~w~n", [CL]))
    ;   true
    ),
    (   option(placeholder(P), Opts) -> format("~w~n", [P]) ; true ),
    format("% RESIDUE ~w END~n~n", [Id]).

write_document_facts(Name, Opts) :-
    render_constant(Name, NT),
    (   option(url(U), Opts)
    ->  render_string(U, UT),
        sys_sentence(le_published_at, [NT, UT], S1), format("~w.~n", [S1])
    ;   true
    ),
    (   option(text(P), Opts)
    ->  render_string(P, PT),
        sys_sentence(le_text_at, [NT, PT], S2), format("~w.~n", [S2])
    ;   true
    ),
    nl.

%   A system template's sentence in the active language
%   (system_templates.csv: its first wording), the slots filled with Args.
sys_sentence(F, Args, Text) :-
    (   le_i18n:system_template_row(F, _, Parts) -> true
    ;   le_i18n:system_template_row(en, F, _, Parts)
    ),
    maplist(sys_part(Args), Parts, Words),
    atomic_list_concat(Words, ' ', Text).

sys_part(Args, slot(N), W) :- !, nth1(N, Args, W).
sys_part(_, W, W).

		 /*******************************
		 *        RULES AND FACTS       *
		 *******************************/

%   A rule whose body the hoisting pass has already prepared (hoist_blocks/3)
%   carries `prepared(Hints)` among its options: its body is the body the
%   writer itself would have made of it, with the groups it named as
%   judgment rules of their own taken out, so the preparation below is not
%   run a second time (it would have nothing left to do, and the type hints
%   its `le_type_check` goals carried are gone from the prepared body).
write_rule(Ctx, Head, Body, Opts) :-
    memberchk(prepared(Hints), Opts), !,
    b_setval(le_writer_hints, Hints),
    write_rule_body(Ctx, Head, Body, Opts).
write_rule(Ctx, Head, Body0, Opts) :-
    prepare_rule(Ctx, Head, Body0, H, B, Hints),
    b_setval(le_writer_hints, Hints),
    write_rule_body(Ctx, H, B, Opts).

%!  prepare_rule(+Ctx, +Head, +Body0, -Head1, -Body, -Hints) is det.
%
%   The rule as the writer writes it: its `@` provenance marks stripped, its
%   body simplified, its globals named and the values its functions ask for
%   compacted into the condition that uses them, with the type hints the
%   `le_type_check` goals of the body carry (Hints), which the naming reads.
prepare_rule(Ctx, Head, Body0, H, B, Hints) :-
    strip_at(Body0, Body1),
    type_hints(Body1, Hints0),
    simplify_body(Body1, Body2),
    implied_negations(Body2, Body),
    (   Body == true
    ->  H = Head, B = true, Hints = Hints0
    ;   copy_term(Head-Body-Hints0, H-B1-Hints),
        name_globals(Ctx, B1, B2),
        compact_functions(Ctx, H, B2, B3), simplify_body(B3, B)
    ).

write_rule_body(Ctx, H, B, Opts) :-
    %  Compaction can empty a body outright: a rule whose only condition
    %  asked a function for the value its head states — "the label of
    %  thimble is our currency." That is a fact, not "... if true".
    (   B == true, option(label(_), Opts)
    ->  %  A labelled rule keeps its label, and the provenance the label
        %  carries: `rule <label> with provenance …:` before the fact.
        forall(member(comment(C), Opts), write_comment_block(0, C)),
        write_rule_label(Opts),
        exclude([O]>>( O = comment(_) ; O = provenance(_) ), Opts, FOpts),
        write_fact(Ctx, H, FOpts)
    ;   B == true
    ->  write_fact(Ctx, H, Opts)
    ;   forall(member(comment(C), Opts), write_comment_block(0, C)),
        write_rule_label(Opts),
        clause_naming(Ctx, rule, H, B, St),
        render_head(Ctx, St, H, HT),
        kw(if, If),
        St = st(_, _, M, _), arg(1, M, Before),
        (   option(numbered(true), Opts),
            Ctx = ctx(_, true, _),           % a numbered outline needs the extensions
            numbered_body(Ctx, St, B, Lines)
        ->  format("~w ~w:~n", [HT, If]),
            forall(member(L, Lines), format("~w~n", [L]))
        ;   setarg(1, M, Before),            % a failed numbered attempt mentioned nothing
            body_nodes(Ctx, St, B, Nodes),
            format("~w ~w~n", [HT, If]),
            write_nodes(Nodes, 4, last)
        ),
        nl
    ).

%   An integrity constraint of a timeless program (docs/user/reference/language.md §3.3):
%   `it must not be true that` and its conditions, named as a rule's body is.
write_constraint(Ctx, Body0, Opts) :-
    strip_at(Body0, Body1),
    type_hints(Body1, Hints0),
    simplify_body(Body1, Body),
    forall(member(comment(C), Opts), write_comment_block(0, C)),
    copy_term(Body-Hints0, B1-Hints),
    name_globals(Ctx, B1, B2),
    compact_functions(Ctx, true, B2, B3), simplify_body(B3, B),
    b_setval(le_writer_hints, Hints),
    clause_naming(Ctx, rule, true, B, St),
    body_nodes(Ctx, St, B, Nodes),
    kw(lps_must_not, MustNot),
    format("~w~n", [MustNot]),
    write_nodes(Nodes, 4, last),
    nl.

%!  compact_functions(+Ctx, +Head, +Body0, -Body) is det.
%
%   A function (`the functions are:`, §2.4) written the compact way: the
%   condition that asks it is dropped, and its value is written, where it is
%   used, as the function's sentence without its last place —
%
%       and the price of the cup is a price and the price > 10
%
%   becomes
%
%       and the price of the cup > 10.
%
%   The phrase may appear more than once: written English that repeats it
%   still asks the function once (le_grammar:check_function_application/7),
%   which is why repeating it is faithful rather than wasteful.
%
%   Dropping a condition is only safe when nothing else needed it *there*, so
%   a goal is compacted only when the value is a variable used elsewhere and
%   every other argument is already known where the goal stood: ground, or a
%   variable the head or an earlier condition binds. A function asked to
%   enumerate — its inputs still open — keeps its condition.
compact_functions(Ctx, Head, Body0, Body) :-
    %  Scope by scope (MigrationsRenewalPlan §8, step 2.2). At each level of
    %  the body — the rule's own conjunction, then each alternative of an
    %  `otherwise` or an `or`, and the body of a negation — a condition that
    %  asks a function is dropped only when every use of its value is in a
    %  plain condition of that SAME level. A phrase written there asks the
    %  function there, so the program is the one it was. A use inside a
    %  nested structure would move the question into it: an alternative of a
    %  cascade guarded by one more condition, a value asked only within a
    %  negation (a Socotra twin's premium, nested under the condition that
    %  bound its value, showed it) — so such a value keeps its condition. And
    %  a function asked within an alternative is shortened only within it.
    compact_scope(Ctx, top(Head), [], Body0, Body).

%!  compact_scope(+Ctx, +Scope, +Known, +Body0, -Body) is det.
%
%   Scope is top(Head), or nested(Forbid): the terms whose variables a
%   condition of a nested scope must not bind for them (the head, and what
%   follows the structure). Known: terms whose variables are known on entry.
compact_scope(Ctx, Scope, Known, Body0, Body) :-
    compact_scope(Ctx, Scope, Known, Body0, Body, _).

compact_scope(Ctx, Scope, Known, Body0, Body, Dropped) :-
    body_conjuncts(Body0, Cs),
    partition(plain_conjunct, Cs, _, Structs),
    (   Scope = top(Head)
    ->  HeadT = Head, Forbid = Structs
    ;   Scope = nested(Out),
        term_variables(Known, KVs),
        HeadT = '$scope'(KVs), Forbid = [Out|Structs]
    ),
    %  (a nested scope's start is marked in what comes before, and a
    %  structure it begins with is kept aside: heads_its_group/3)
    (   Scope = nested(_)
    ->  Before0 = ['$scope_start'|Known],
        ( Cs = [F0|_], \+ plain_conjunct(F0) -> b_setval(le_scope_first, s(F0)) ; b_setval(le_scope_first, none) )
    ;   Before0 = Known, b_setval(le_scope_first, none)
    ),
    (   compact_pass(Ctx, HeadT, Before0, Forbid, Cs, Dropped), Dropped \== []
    %  The conditions that are left keep the shape they had: a body is
    %  rewritten in place, not flattened and rebuilt, so a clause the writer
    %  did not change comes back out of the reader exactly as it went in.
    ->  drop_conjuncts(Dropped, Body0, Body1)
    ;   Body1 = Body0, Dropped = []
    ),
    %  then inside each structure of this level
    (   Structs == []
    ->  Body = Body1
    ;   ( Scope = top(H0) -> Outer0 = H0 ; Scope = nested(Outer0) ),
        rewrite_structs(Ctx, Outer0, Known, Body1, Body)
    ).

plain_conjunct(G) :- \+ ( sub_term(S, G), nonvar(S), control_structure(S) ).

%   The structures of a conjunction, each compacted as a scope of its own:
%   known there is what comes before it; forbidden, what comes after it and
%   the scope that holds it.
rewrite_structs(Ctx, Outer, Known, Body0, Body) :-
    body_conjuncts(Body0, Cs),
    rewrite_list(Cs, Ctx, Outer, Known, Cs1),
    (   Cs1 == Cs -> Body = Body0
    ;   rebuild_like(Body0, Cs, Cs1, Body)
    ).

rewrite_list([], _, _, _, []).
rewrite_list([C|Cs], Ctx, Outer, Known, [C1|Cs1]) :-
    (   plain_conjunct(C)
    ->  C1 = C
    ;   rewrite_struct(Ctx, f(Outer, Cs), Known, C, C1)
    ),
    rewrite_list(Cs, Ctx, Outer, [C|Known], Cs1).

%   `A otherwise B` as LE compiles it, or(A, and(not(Guard), B)), Guard a
%   copy of A's conditions sharing A's variables: A is one scope, and what is
%   dropped there is dropped from its copy in the guard, so that the guard is
%   still A's and the writer still writes `otherwise` (otherwise_pattern/3).
%   B is the next scope; the guard itself is not a scope of its own.
rewrite_struct(Ctx, Out, Known, or(A0, and(not(G0), B0)), or(A, and(not(G), B))) :-
    le_grammar:otherwise_guard(A0, GA), strip_at(GA, GA1), GA1 =@= G0, !,
    compact_scope(Ctx, nested(f(Out, B0)), Known, A0, A, DroppedA),
    drop_conjuncts(DroppedA, G0, G),
    compact_scope(Ctx, nested(f(Out, A, G)), Known, B0, B).
rewrite_struct(Ctx, Out, Known, otherwise(Alts0), otherwise(Alts)) :- !,
    is_list(Alts0),
    maplist(compact_scope(Ctx, nested(Out), Known), Alts0, Alts).
rewrite_struct(Ctx, Out, Known, or(A0, B0), or(A, B)) :- !,
    compact_scope(Ctx, nested(f(Out, B0)), Known, A0, A),
    compact_scope(Ctx, nested(f(Out, A)), Known, B0, B).
rewrite_struct(Ctx, Out, Known, not(G0), not(G)) :- !,
    compact_scope(Ctx, nested(Out), Known, G0, G).
rewrite_struct(_, _, _, S, S).

%   Body0's and-tree with its conjuncts Cs replaced, one by one, by Cs1.
rebuild_like(and(A0, B0), Cs, Cs1, and(A, B)) :- !,
    body_conjuncts(A0, As), length(As, NA),
    length(CA, NA), append(CA, CB, Cs), length(CA1, NA), append(CA1, CB1, Cs1),
    rebuild_like(A0, CA, CA1, A),
    rebuild_like(B0, CB, CB1, B).
rebuild_like(_, [_], [C1], C1).

body_conjuncts(and(A, B), Cs) :- !,
    body_conjuncts(A, As), body_conjuncts(B, Bs), append(As, Bs, Cs).
body_conjuncts(G, [G]).

%   `and`s of conditions, nothing else: no cascade, negation, universal,
%   aggregate or nested block anywhere in the body.
plain_conjunction(and(A, B)) :- !, plain_conjunction(A), plain_conjunction(B).
plain_conjunction(G) :-
    \+ ( sub_term(S, G), nonvar(S), control_structure(S) ).

control_structure(otherwise(_)).
control_structure(or(_, _)).
control_structure(not(_)).
control_structure(forall(_, _)).
control_structure(agg(_, _, _, _)).
control_structure(all_of(_)).
control_structure(either(_)).

%   The conjuncts that are left, in the shape they had. A dropped one is
%   removed, not replaced by `true`: the writer renders a body's conjuncts as
%   sentences, and a `true` among them comes out as a condition named "true",
%   which is no condition at all (an OIPA twin was written that way once).
drop_conjuncts(Dropped, T0, T) :-
    (   var(T0) -> T = T0
    ;   member_eq(T0, Dropped) -> T = true
    ;   T0 = and(A, B)
    ->  drop_conjuncts(Dropped, A, A1), drop_conjuncts(Dropped, B, B1),
        (   A1 == true -> T = B1
        ;   B1 == true -> T = A1
        ;   T = and(A1, B1)
        )
    ;   T = T0
    ).

member_eq(X, [Y|Ys]) :- ( X == Y -> true ; member_eq(X, Ys) ).

%   Which conditions can go, deciding them left to right: Before is what is
%   known by the time each one is reached. The marker is bound here, which is
%   what makes every use of the value write the function's own words.
compact_pass(_, _, _, _, [], []).
compact_pass(Ctx, Head, Before, Forbid, [C|Cs], Dropped) :-
    (   plain_conjunct(C),
        %  a nested group must open with a plain condition: core LE writes a
        %  group whose first line is a structure (an `otherwise`, a negation)
        %  only as an `all of` block of the extensions. Where the scope
        %  begins with a structure, the writer puts in front of it a
        %  condition that shares no variable with it; the last such
        %  condition is not dropped (an OpenFisca-France twin,
        %  cotisations_sociales: `la catégorie … sinon N = 0` lost the
        %  parameter that headed it)
        \+ heads_its_group(Ctx, C, Before),
        function_value_goal(Ctx, C, V, Inputs, Marker),
        %  not used in a structure of this level, or outside this scope
        \+ sub_var(V, Forbid),
        %  the value is used somewhere else, which is where the phrase goes
        ( sub_var(V, Cs) ; sub_var(V, Head) ),
        %  and every use is a place where the phrase can be written at all
        forall(( member(U, [Head|Cs]), sub_var(V, U) ), safe_function_use(Ctx, V, U)),
        %  A phrase that ends with an input place ("the household size of
        %  *a household*") takes in the words that follow it in a sentence:
        %  `the minimum of the household size of the household and 8` gave
        %  the place "the household and 8". Such a phrase goes only where an
        %  operator or the end of the line closes it: a comparison, an
        %  assignment, arithmetic.
        (   ends_with_place(Ctx, C)
        ->  forall(( member(U, [Head|Cs]), sub_var(V, U) ), closed_use(Ctx, V, U)),
            %  and not where the word after it is one of its own words: `the
            %  power of the power of 3 to 4 to 5` reads `the power of 3 to (4
            %  to 5)` (a DMN TCK twin)
            \+ ( member(U, [Head|Cs]), sub_var(V, U), next_word_after(Ctx, V, U, W),
                 template_word_of(Ctx, C, W) ),
            %  and, when an input is a number, not before an
            %  operator: `the area of circle for 10 * 10000000` reads the
            %  input as `10 * 10000000` (an L4 twin's query: a stray `*`);
            %  `the price of the cup * 2` reads as meant
            (   C =.. [_|CArgs], append(CIns, [_], CArgs), member(CI, CIns), number(CI)
            ->  forall(( member(U, [Head|Cs]), sub_var(V, U) ), \+ ends_left_operand(V, U))
            ;   true
            )
        ;   true
        ),
        %  a function without inputs whose phrase is two words (`the pi`) is
        %  not the left operand of an operator: `N = the pi * R * R`
        %  misreads, `N = R * R * the pi` does not (an L4 twin; a grammar
        %  limit, MigrationsRenewalPlan PROGRESS.md)
        (   C =.. [_, _], two_word_phrase(Ctx, C)
        ->  forall(( member(U, [Head|Cs]), sub_var(V, U) ), \+ ends_left_operand(V, U))
        ;   true
        ),
        %  and nowhere that the phrase could not be written. A function is
        %  an arithmetic operand (§2.4) — `N = round(the lookup of the key *
        %  0.9)` — only when its words read back as one operand: none is an
        %  operator, and each input is a variable, a number or a plain word.
        %  Otherwise a value that feeds a formula keeps the condition that
        %  binds it, as writing the phrase there would produce a document
        %  that does not read back.
        (   \+ value_in_arithmetic(V, [Head|Cs])
        ->  true
        ;   \+ value_in_arithmetic(V, Head),
            operand_function(Ctx, C, Inputs)
        ),
        %  and the inputs are known where this condition stood
        forall(member(I, Inputs), known_here(I, Head, Before)),
        %  and the phrase does not end in an id: a variable that arithmetic
        %  or a comparison also uses is written as one (`K`), and "the
        %  table for K" is then read as the variable K, not as the function
        %  applied to it (language.md §6.1; a SNAP twin lost 5 answers so)
        \+ ends_in_id_input(Ctx, C, Inputs, f(Head, Before, Cs, Forbid)),
        %  and, for a value the conclusion states, known before any condition:
        %  LE asks the functions of a conclusion first (le_grammar), so an
        %  input that a condition of the body binds would still be open there
        %  — `the issue age of an activity is the age on a date of …` asked
        %  the age before the date was known, and an OIPA twin failed 40
        %  expectations with an instantiation error.
        (   sub_var(V, Head)
        ->  forall(member(I, Inputs), known_in_head(I, Head))
        ;   true
        )
    ->  V = Marker,
        Dropped = [C|Rest],
        compact_pass(Ctx, Head, Before, Forbid, Cs, Rest)
    ;   compact_pass(Ctx, Head, [C|Before], Forbid, Cs, Dropped)
    ).

%   C is the only condition left that can head a nested group which begins
%   with a structure (compact_pass/6): it shares no variable with the
%   structure, and no such condition of the scope has been kept before it.
heads_its_group(ctx(_, Ext, _), C, Before) :-
    Ext \== true,
    nb_current(le_scope_first, s(F0)),
    append(KeptHere, ['$scope_start'|_], Before), !,
    \+ shares_var(C, F0),
    \+ ( member(K, KeptHere), plain_conjunct(K), \+ shares_var(K, F0) ).

shares_var(A, B) :-
    term_variables(A, As), term_variables(B, Bs),
    member(X, As), member(Y, Bs), X == Y, !.

ends_with_place(ctx(Dicts, _, _), C) :-
    functor(C, F, N), lookup_td(Dicts, F, N, TD),
    function_td_prefix(TD, Prefix, _),
    last(Prefix, L), var(L).

closed_use(_, _, U) :- comparison_goal(U, _, _, _), !.
closed_use(_, _, U) :- assign_goal(U, _, _), !.
closed_use(_, _, U) :- arith_expr(U), !.

%   in a sentence, where the word after the place is not `and` or `or`: a
%   template's own words close the place (`*a date* is *a number* months
%   after *a date*`), a connective does not
closed_use(_, V, U) :-
    word_system_goal(U, Parts), !,
    \+ ( append(_, [arg(A), W|_], Parts), A == V, connective_word(W) ).
closed_use(ctx(Dicts, _, _), V, U) :-
    callable(U), functor(U, F, N), lookup_td(Dicts, F, N, TD), !,
    TD = td(_, _, WV, _, _, _, _),
    copy_term(WV, WV1), template_fa_vars(WV1, FAVars),
    U =.. [_|Args],
    \+ ( nth1(K, Args, A), A == V, nth1(K, FAVars, P),
          append(_, [P1, W|_], WV1), P1 == P, connective_word(W) ).

connective_word(W) :- atom(W), ( kw(and, W) ; kw(or, W) ), !.

%   The word of U's template that follows the place V fills.
next_word_after(ctx(Dicts, _, _), V, U, W) :-
    callable(U), functor(U, F, N), lookup_td(Dicts, F, N, TD),
    TD = td(_, _, WV, _, _, _, _),
    copy_term(WV, WV1), template_fa_vars(WV1, FAVars),
    U =.. [_|Args],
    nth1(K, Args, A), A == V, nth1(K, FAVars, P),
    append(_, [P1, W|_], WV1), P1 == P, atom(W), !.

%   A function whose phrase is two words (`the pi`): `the pi * R` is
%   misread, `the pi * 2` and `the value of pi * R` are not.
two_word_phrase(ctx(Dicts, _, _), C) :-
    functor(C, F, N), lookup_td(Dicts, F, N, TD),
    function_td_prefix(TD, Prefix, _),
    length(Prefix, 2).

%   W is one of the words of C's phrase (its template before `is`).
template_word_of(ctx(Dicts, _, _), C, W) :-
    functor(C, F, N), lookup_td(Dicts, F, N, TD),
    function_td_prefix(TD, Prefix, _),
    member(X, Prefix), atom(X), X == W, !.

%   V ends the left operand of an arithmetic operator in U.
ends_left_operand(V, U) :-
    sub_term(T, U), compound(T), T =.. [Op, L, _],
    memberchk(Op, [+, -, *, /, mod, //, **, ^]),
    rightmost_leaf(L, X), X == V, !.

rightmost_leaf(T, X) :-
    (   compound(T), T =.. [Op, _, R], memberchk(Op, [+, -, *, /, mod, //, **, ^])
    ->  rightmost_leaf(R, X)
    ;   X = T
    ).

%   The function's words end with an input place, filled by a variable that
%   the clause also uses in arithmetic or a comparison (so the writer names
%   it with an id).
ends_in_id_input(ctx(Dicts, _, _), C, Inputs, Clause) :-
    functor(C, F, N), lookup_td(Dicts, F, N, TD),
    function_td_prefix(TD, Prefix, _),
    last(Prefix, LastW), var(LastW),
    TD = td(_, _, WV, _, _, _, _),
    copy_term(WV, WV1), template_fa_vars(WV1, FAVars),
    function_td_prefix(td(x, x, WV1, x, x, x, x), Prefix1, _), last(Prefix1, L1),
    nth1(K, FAVars, FV), FV == L1,
    nth1(K, Inputs, I), var(I),
    id_vars(Clause, IdVs),
    memberchk_eq(I, IdVs).

%   C asks a function for its value: V is its last place, still open, Inputs
%   the others, and Marker what V becomes so that every place it is used
%   writes the function's sentence instead (arg_text/4).
function_value_goal(Ctx, C, V, Inputs, '$function'(F/N, Inputs)) :-
    Ctx = ctx(Dicts, _, _),
    compound(C), functor(C, F, N), N >= 1,
    lookup_td(Dicts, F, N, TD),
    td_kind(function, TD),
    function_td_prefix(TD, _, _),          % it really is "... is *a value*"
    C =.. [_|Args],
    append(Inputs, [V], Args),
    var(V),
    \+ ( member(I, Inputs), I == V ).

%   The function's words up to its copula (and the copula, and the value
%   place): "the price of a cup with capacity *a number* ml" | is | *an amount*.
function_td_prefix(td(_, _, WV, _, _, _, _), Prefix, Value) :-
    append(Prefix, [Is, Value], WV),
    var(Value),
    nonvar(Is), atom(Is), kw(marker_is, Is), !.

%!  function_text(+Ctx, +St, +Marker, -Text) is semidet.
%
%   The function's sentence without its last place, with its inputs written
%   in — "the price of the cup" — in the words of the template itself, and
%   with the clause's own variable names (which is why this waits until the
%   arguments are being written).
function_text(Ctx, St, '$function'(F/N, Inputs), Text) :-
    Ctx = ctx(Dicts, _, _),
    lookup_td(Dicts, F, N, TD),
    copy_term(TD, TDc),
    function_td_prefix(TDc, Prefix, _),
    TDc = td(_, _, WV1, _, _, _, _),
    template_fa_vars(WV1, FAVars),
    append(Inputs, [_Value], Args),
    length(FAVars, N), length(Args, N),
    %  (German: the article of the place, `des Falls`, as render_literal/4)
    TDc = td(_, _, _, _, _, _, TdText),
    (   slot_phrases(TdText, N, Phrases)
    ->  maplist(slot_arg_marker, Args, Phrases, FAVars)
    ;   maplist(arg_marker, Args, FAVars)
    ),
    render_wv(Ctx, St, Prefix, Text).

%!  safe_function_use(+Ctx, +V, +Goal) is semidet.
%
%   Whether the function's phrase may be written where Goal uses its value.
%
%   It may not OPEN a sentence that goes on with the copula: the function's
%   own words would then match that sentence from the start and swallow what
%   follows. "the select recalled of the policy is in [\"Yes\"]" — written for
%   a value that `is in` a list — reads back as the function's value being
%   `in [\"Yes\"]`, a condition that is never true. A Socotra twin lost ten
%   expectations to exactly that.
%
%   So: a symbolic comparison or assignment is safe (there is no copula in
%   it); an argument of a declared template is safe unless the template opens
%   with that very place; a word form ("… is in …", "… is equal to …") is safe
%   only where the value is not the phrase that opens it. Anything else — a
%   goal with no template of its own — is left alone.
safe_function_use(_, _, G) :- comparison_goal(G, _, _, _), !.
safe_function_use(_, _, G) :- assign_goal(G, _, _), !.
safe_function_use(_, V, G) :-
    word_system_goal(G, [First|_]), !,
    \+ ( First = arg(A), A == V ).
safe_function_use(ctx(Dicts, _, _), V, G) :-
    callable(G), functor(G, F, N), lookup_td(Dicts, F, N, TD), !,
    TD = td(_, _, WV, _, _, _, _),
    (   WV = [Opens|_], var(Opens)
    ->  copy_term(WV, WV1),
        WV1 = [Opens1|_],
        template_fa_vars(WV1, FAVars),
        nth1(I, FAVars, Fv), Fv == Opens1,
        G =.. [_|Args], nth1(I, Args, A),
        A \== V
    ;   true
    ).

%!  operand_function(+Ctx, +Goal, +Inputs) is semidet.
%
%   Goal asks a function whose phrase LE reads back as one operand of a
%   formula (le_grammar's operand_run//1): it opens with a word, its words
%   hold no operator or bracket, which would end the operand, and each input is
%   a variable or a number (a text or a date keeps the formula from being read
%   at all).
operand_function(ctx(Dicts, _, _), C, Inputs) :-
    functor(C, F, N), lookup_td(Dicts, F, N, TD),
    function_td_prefix(TD, Prefix, _),
    Prefix = [First|_], atom(First),
    forall(( member(W, Prefix), atom(W) ), operand_word(W)),
    forall(member(I, Inputs), operand_input(I)).

operand_input(I) :- ( var(I) -> true ; number(I) ).

operand_word(W) :-
    atom_codes(W, Cs), Cs \== [],
    forall(member(Ch, Cs), ( code_type(Ch, alnum) ; Ch =:= 0'_ ; Ch =:= 0'\' )),
    \+ memberchk(W, [mod, ceiling, floor, round, truncate, integer, abs, sign, sqrt, min, max]).

%   V is an operand of a formula somewhere in T.
value_in_arithmetic(V, T) :-
    sub_term(S, T), nonvar(S), arith_expr(S), sub_var(V, S), !.

%   Whether X is known where a dropped condition stood: a value, or a variable
%   the head or one of the earlier conditions mentions.
known_in_head(X, Head) :- nonvar(X), X = '$function'(_, Ins), !,
    forall(member(I, Ins), known_in_head(I, Head)).
%   (a calculation is not known in a conclusion: a head does not calculate,
%   and a rounding of `(the doel - the huidige) * 1000` written there was a
%   term, not a number - a DMN twin lost its two expectations so)
known_in_head(X, Head) :- is_list(X), !, forall(member(E, X), known_in_head(E, Head)).
known_in_head(X, _) :- nonvar(X), !, ( atomic(X) ; X = date(_, _, _) ).
known_in_head(X, Head) :- sub_var(X, Head).

known_here(X, _, _) :- nonvar(X), !.
known_here(X, Head, _) :- sub_var(X, Head), !.
known_here(X, _, Before) :- member(C, Before), sub_var(X, C), !.

sub_var(V, T) :- \+ \+ ( sub_term(S, T), S == V ), !.

%   The goal LE inserts where a named constant (§2.3) is used: the name is
%   written instead, where its value is read.
name_globals(Ctx, T0, T) :-
    (   var(T0) -> T = T0
    ;   global_goal(Ctx, T0, V, Name) -> V = '$global'(Name), T = true
    ;   compound(T0) -> T0 =.. [N|As0], maplist(name_globals(Ctx), As0, As), T =.. [N|As]
    ;   T = T0
    ).

global_goal(ctx(Dicts, _, _), G, V, Name) :-
    compound(G), functor(G, F, 1), arg(1, G, V), var(V),
    (   indexed_tds(Dicts, F, 1, TDs) -> true ; TDs = Dicts ),
    member(TD, TDs), td_key(TD, F, 1), TD = td(_, _, _, _, _, Adds, _),
    memberchk(defines_global(Name), Adds), !.

		 /*******************************
		 *       NUMBERED BODIES        *
		 *******************************/

%   A body as the numbered outline of a statute or a Word rule document
%   (docs/user/reference/extensions.md §15.5): `1. ...; and` / `2. either:`
%   / `2.1. ...; or` / `2.2. all of:` / `2.2.1 ...`. Each item ends with the
%   connective that joins it to the next one at its level, the last item of
%   a group with the connective of the group, and the last of all with a
%   full stop. Fails (and the rule is written unnumbered) for a body with a
%   universal or an aggregate, which have no numbered form.
numbered_body(Ctx, St, Body, Lines) :-
    (   chain(Body, or, Alts), Alts = [_, _|_]
    ->  numbered_list(Ctx, St, Alts, or, '', end, Lines)
    ;   chain(Body, and, Conjs),
        numbered_list(Ctx, St, Conjs, and, '', end, Lines)
    ).

%   The operands of a left- or right-nested chain of one connective.
chain(B, Op, Items) :-
    (   binary_conn(B, Op, L, R), \+ otherwise_pattern(B, _, _)
    ->  chain(L, Op, IL), chain(R, Op, IR), append(IL, IR, Items)
    ;   Items = [B]
    ).

numbered_list(Ctx, St, Goals, Op, Prefix, After, Lines) :-
    length(Goals, N),
    numbered_items(Goals, 1, N, Ctx, St, Op, Prefix, After, Lines).

numbered_items([], _, _, _, _, _, _, _, []).
numbered_items([G|Gs], I, N, Ctx, St, Op, Prefix, After, Lines) :-
    format(atom(D), '~w~w', [Prefix, I]),
    ( I < N -> Trail = Op ; Trail = After ),
    numbered_item(Ctx, St, G, D, Trail, L1),
    I1 is I + 1,
    numbered_items(Gs, I1, N, Ctx, St, Op, Prefix, After, L2),
    append(L1, L2, Lines).

numbered_item(Ctx, St, G, D, Trail, [Line|Sub]) :-
    format(atom(SubPrefix), '~w.', [D]),
    (   chain(G, or, Alts), Alts = [_, _|_]
    ->  kw(either, K), format(atom(Line), '~w. ~w:', [D, K]),
        numbered_list(Ctx, St, Alts, or, SubPrefix, Trail, Sub)
    ;   chain(G, and, Conjs), Conjs = [_, _|_]
    ->  kw(all_of, K), format(atom(Line), '~w. ~w:', [D, K]),
        numbered_list(Ctx, St, Conjs, and, SubPrefix, Trail, Sub)
    ;   G = not(N0), line_goal(N0)
    ->  goal_text(Ctx, St, G, T), trail_text(Trail, TT),
        format(atom(Line), '~w. ~w~w', [D, T, TT]), Sub = []
    ;   G = not(N0)
    ->  kw(not_the_case, K), format(atom(Line), '~w. ~w:', [D, K]),
        (   chain(N0, or, Alts), Alts = [_, _|_]
        ->  format(atom(SubPrefix1), '~w1', [SubPrefix]),
            numbered_item(Ctx, St, N0, SubPrefix1, Trail, Sub)
        ;   chain(N0, and, Conjs),
            numbered_list(Ctx, St, Conjs, and, SubPrefix, Trail, Sub)
        )
    ;   line_goal(G)
    ->  goal_text(Ctx, St, G, T), trail_text(Trail, TT),
        format(atom(Line), '~w. ~w~w', [D, T, TT]), Sub = []
    ).

trail_text(end, '.').
trail_text(and, T) :- kw(and, K), format(atom(T), '; ~w', [K]).
trail_text(or, T) :- kw(or, K), format(atom(T), '; ~w', [K]).

write_rule_label(Opts) :-
    (   option(label(L), Opts)
    ->  kw(rule, R),
        (   option(provenance(P), Opts), P \== []
        ->  provenance_parts(P, Parts),
            rule_provenance_text(Parts, PT),
            (   ( memberchk(as_stated_in(_), Parts) ; memberchk(document(_), Parts) )
            ->  kw(with_provenance, WP),
                format("~w ~w ~w ~w:~n", [R, L, WP, PT])
            ;   %  no document, only trailers (`according to`, `because`):
                %  after the label and a comma (language.md §15.5)
                format("~w ~w, ~w:~n", [R, L, PT])
            )
        ;   format("~w ~w:~n", [R, L])
        )
    ;   option(provenance(P), Opts), P \== []
    ->  % A rule can carry provenance only through its label.
        note(warning, provenance_without_label,
             "a rule's provenance needs a label to be written; it was dropped"-[])
    ;   true
    ).

write_fact(Ctx, Head0, Opts) :-
    setup_call_cleanup(b_setval(le_writer_mode, fact),
                       write_fact_(Ctx, Head0, Opts),
                       b_setval(le_writer_mode, none)).

write_fact_(Ctx, Head0, Opts) :-
    forall(member(comment(C), Opts), write_comment_block(0, C)),
    copy_term(Head0, Head),
    clause_naming(Ctx, fact, Head, true, St),
    render_head(Ctx, St, Head, HT),
    (   option(provenance(P), Opts), P \== []
    ->  provenance_parts(P, Parts),
        trailer_text(Parts, TT),
        format("~w, ~w.~n", [HT, TT])
    ;   format("~w.~n", [HT])
    ),
    (   option(blank(false), Opts) -> true ; nl ).

render_head(Ctx, St, not(H), T) :- !,     % a negative conclusion: its opposite form
    (   opposite_text(Ctx, St, H, T0) -> T = T0
    ;   render_literal(Ctx, St, H, T1),
        note(warning, negative_head, "a negated conclusion with no opposite form: ~w"-[T1]),
        T = T1
    ).
render_head(Ctx, St, H, T) :- render_literal(Ctx, St, H, T).

opposite_text(Ctx, St, H, T) :-
    Ctx = ctx(Dicts, _, _),
    functor(H, F, N),
    lookup_td(Dicts, F, N, td(_, _, _, _, _, Adds, _)),
    memberchk(opposite(OText), Adds),
    template_text_dict(OText, dict([_|OArgs], _, OWV)),
    H =.. [_|Args],
    maplist(arg_marker, Args, OArgs),
    render_wv(Ctx, St, OWV, T).

		 /*******************************
		 *      BODY -> LINE NODES      *
		 *******************************/

%   A body is written as a tree of lines, the shape le_grammar reads back:
%   node(Op, Text, Children), Op the connective the line opens with (none |
%   and | or | otherwise). Siblings fold from the top with their own
%   connectives; a line's children fold onto that line's literal — so
%   and(a, or(b, c)) is `a` / `and b` / `    or c`, or(and(a, b), c) is
%   `a` / `and b` / `or c`, and and(or(a, b), c) is `a` / `    or b` /
%   `and c` (le_grammar:fold_nodes/6).

body_nodes(Ctx, St, Body, Nodes) :-
    seq(Ctx, St, Body, Nodes).

%   seq: a list of sibling nodes that folds to the body.
%   Each alternative of an `otherwise` cascade starts from the variables
%   mentioned before the cascade: one an earlier alternative named is not
%   bound in this one (that alternative failed), so it is introduced again
%   and no condition is moved in front of the one that binds it
%   (rotate_front/3). An alternative that tested `P - R > 0` before counting
%   P and R, because the first alternative had counted them, answered
%   wrongly (openfisca-france's rent ceiling). After the cascade, a variable
%   any alternative named counts as mentioned.
seq(Ctx, St, B, Nodes) :-
    otherwise_pattern(B, A, Alt), !,
    alternatives_seq(Ctx, St, A, Alt, NA, NB),
    set_first_op(NB, otherwise, NB1),
    append(NA, NB1, Nodes).
seq(Ctx, St, otherwise([A]), Nodes) :- !, seq(Ctx, St, A, Nodes).
seq(Ctx, St, otherwise([A|As]), Nodes) :- !,
    alternatives_seq(Ctx, St, A, otherwise(As), NA, NB),
    set_first_op(NB, otherwise, NB1),
    append(NA, NB1, Nodes).
%   `A and (B and C)` is `(A and B) and C`: a conjunction under a conjunction
%   whose first condition cannot carry the others as its children (a
%   negation, a universal, an aggregate) joins the outer one's lines, instead
%   of becoming the `all of` block of the extensions (block_single/4).
seq(Ctx, St, B, Nodes) :-
    binary_conn(B, and, L, R),
    binary_conn(R, and, RL, RR),
    \+ otherwise_pattern(R, _, _),
    left_spine(R, Leaf, _),
    \+ ( line_goal(Leaf), \+ Leaf = not(_) ), !,
    seq(Ctx, St, and(and(L, RL), RR), Nodes).
seq(Ctx, St, B, Nodes) :-
    binary_conn(B, Op, L, R), !,
    %  A cascade on the left of a connective is one group, as on its right:
    %  spread into the connective's own lines, `(A otherwise B) and C` would
    %  read back as `A otherwise (B and C)`.
    %  And a disjunction on the left of `and` is one group too, written with
    %  its alternative indented (`a` / `    or b` / `and c`): read top to
    %  bottom, `a` / `or b` / `and c` means the same, but a reader may take it
    %  for `a or (b and c)`, and the verifier warns of it (or_then_and).
    (   ( otherwise_pattern(L, _, _) ; L = otherwise([_, _|_])
        ; Op == and, top_connective(L, or) )
    ->  single(Ctx, St, L, NL0), NL = [NL0]
    ;   seq(Ctx, St, L, NL)
    ),
    single(Ctx, St, R, NR),
    set_op(NR, Op, NR1),
    append(NL, [NR1], Nodes).
seq(Ctx, St, B, [N]) :-
    single(Ctx, St, B, N).

binary_conn(and(L, R), and, L, R).
binary_conn((L, R), and, L, R).
binary_conn(or(L, R), or, L, R).
binary_conn((L ; R), or, L, R) :- \+ L = (_ -> _).

set_op(node(_, T, C), Op, node(Op, T, C)).
set_first_op([N|Ns], Op, [N1|Ns]) :- set_op(N, Op, N1).

%   (alternatives_seq/6: see seq/4's first clauses)
alternatives_seq(Ctx, St, A, Alt, NA, NB) :-
    St = st(_, _, M, _), arg(1, M, M0),
    seq(Ctx, St, A, NA),
    arg(1, M, M1), setarg(1, M, M0),
    seq(Ctx, St, Alt, NB),
    %  (the variables the first alternative added: each list extends M0 at
    %  its front, so they are M1's first elements; appending the whole of M1
    %  doubled M0 at every nested cascade)
    arg(1, M, M2),
    length(M1, L1), length(M0, L0), K is L1 - L0, length(New1, K), append(New1, _, M1),
    append(New1, M2, M12), setarg(1, M, M12).

%   The `A otherwise B` pattern as LE compiles it:
%   or(A, and(not(Guard), B)), with Guard the conditions of A.
otherwise_pattern(or(A, and(not(G), B)), A, B) :-
    le_grammar:otherwise_guard(A, G0),
    strip_at(G0, G1),
    G1 =@= G, G1 = G.

%   single: ONE node that parses to the body.
single(Ctx, St, B, Node) :-
    ( binary_conn(B, _, _, _) ; otherwise_pattern(B, _, _) ; B = otherwise(_) ), !,
    compound_single(Ctx, St, B, Node).
single(Ctx, St, not(G), Node) :- !,
    kw(not_the_case, NTC),
    %  A negation of a negation is a block: on one line, `it is not the case
    %  that it is not the case that X` reads as the generic "is" sentence.
    (   line_goal(G), \+ G = not(_)
    ->  sub_clause(St, goal_text(Ctx, St, G, GT)),
        format(atom(T), '~w ~w', [NTC, GT]),
        Node = node(none, T, [])
    ;   seq(Ctx, St, G, Kids),
        Node = node(none, NTC, Kids)
    ).
single(Ctx, St, forall(C, G), node(none, FA, Kids)) :- !,
    kw(forall, FA), kw(it_the_case, ITC),
    seq(Ctx, St, C, CN),
    seq(Ctx, St, G, GN),
    append(CN, [node(none, ITC, GN)], Kids).
single(Ctx, St, agg(Op, E, G, R), node(none, T, Kids)) :- !,
    aggregate_head(Ctx, St, Op, E, R, T),
    seq(Ctx, St, G, Kids).
single(Ctx, St, according_to(G, S), Node) :- !,
    single(Ctx, St, G, node(Op, T, Kids0)),
    arg_text(Ctx, St, S, ST), kw(according_to, AT),
    format(atom(ScopeLine), '~w ~w', [AT, ST]),
    append(Kids0, [node(none, ScopeLine, [])], Kids),
    Node = node(Op, T, Kids).
single(Ctx, St, G, node(none, T, [])) :-
    sub_clause(St, goal_text(Ctx, St, G, T)).

%   A conjunction or disjunction that has to be ONE line with children: its
%   leftmost condition is the line, every connective up the left spine a child.
compound_single(Ctx, St, B, Node) :-
    left_spine(B, Leaf, Steps),
    (   plain_line(Leaf)
    ->  goal_text(Ctx, St, Leaf, LT),
        maplist(step_node(Ctx, St), Steps, Kids),
        Node = node(none, LT, Kids)
    ;   Ctx = ctx(_, Ext, _), Ext \== true,
        core_single(Ctx, St, B, Node)
    ->  true
    ;   block_single(Ctx, St, B, Node)
    ).

%   A condition that can be a line with other lines nested under it. A
%   negation cannot: `it is not the case that X` with lines nested under it
%   reads them as its own scope.
plain_line(G) :- line_goal(G), \+ G = not(_).

%   The same group in core LE, under a plain condition of its own.
%
%   An `otherwise` cascade nested under a connective is written under the
%   first condition of its first alternative: a line that opens with
%   `otherwise` starts a new alternative of the block it is in, and the
%   block is that condition with the lines nested under it, so the guard of
%   the first alternative is the whole alternative, as the cascade means
%   (language.md §17.2; le_grammar:otherwise_guard/2).
%
%   A conjunction whose first condition needs lines of its own (a negation
%   block, a universal, an aggregate) is written under the first plain
%   condition of the chain that can be moved in front of the conditions
%   before it. It can when every variable it shares with them is bound by
%   then: mentioned earlier in the rule — and, where the condition jumped
%   over binds its variables (an aggregate its result, a nested group), not
%   merely in the head, whose variables may be the rule's outputs. A
%   negation or a universal binds nothing, so a variable it shares with the
%   moved condition need only have been mentioned. Fails — the block of the
%   extensions is then written — when no such condition exists.
core_single(Ctx, St, B, Node) :-
    otherwise_pattern(B, A, Alt), !,
    core_single(Ctx, St, otherwise([A, Alt]), Node).
core_single(Ctx, St, otherwise([A|As]), Node) :- !,
    (   left_spine(A, Leaf, _), plain_line(Leaf) -> A1 = A
    ;   rotate_front(St, A, A1)
    ),
    seq(Ctx, St, otherwise([A1|As]), [node(none, T, K)|Rest]),
    append(K, Rest, Kids),
    Node = node(none, T, Kids).
core_single(Ctx, St, B, Node) :-
    (   rotate_front(St, B, B1)
    ->  true
    ;   rotate_alternatives(St, B, B1)
    ),
    compound_single(Ctx, St, B1, Node).

%   rotate_front(+St, +B, -B1): B with a plain condition of its leftmost
%   `and` chain moved to the front, when one may be (see core_single/4).
rotate_front(St, B, B1) :-
    left_spine(B, Leaf, Steps),
    \+ plain_line(Leaf),
    and_prefix(Steps, Chain, Rest),
    \+ memberchk(otherwise-_, Rest),      % a guard is a set of conditions in an order; leave it
    St = st(_, _, M, _), M = m(Mentioned, HeadVars),
    append(Before, [G|After], Chain),
    plain_line(G),
    term_variables(G, GVs),
    forall(member(X, [Leaf|Before]), may_precede(GVs, X, Mentioned, HeadVars)),
    !,
    append(Before, After, Others),
    foldl(and_step, [Leaf|Others], G, C),
    foldl(apply_step, Rest, C, B1).

%   rotate_alternatives(+St, +B, -B1): a disjunction whose first alternative
%   cannot open the group (a negation alone, say), with the first alternative
%   that can moved to the front. The alternatives of a disjunction are
%   independent — one binds nothing another reads — so their order changes
%   only the order in which the answers are found.
rotate_alternatives(St, B, B1) :-
    top_connective(B, or),
    or_alternatives(B, Alts),
    append(Before, [A|After], Alts), Before \== [],
    (   left_spine(A, Leaf, _), plain_line(Leaf) -> A1 = A
    ;   rotate_front(St, A, A1)
    ),
    !,
    append(Before, After, Others),
    foldl(or_step, Others, A1, B1).

or_step(R, Acc, or(Acc, R)).

%   A condition with the variables GVs may be evaluated before X.
may_precede(GVs, X, Mentioned, HeadVars) :-
    term_variables(X, XVs),
    ( ( X = not(_) ; X = forall(_, _) ) -> Binds = false ; Binds = true ),
    forall(( member(V, GVs), member(V1, XVs), V == V1 ),
           ( member(V2, Mentioned), V2 == V,
             ( Binds == true -> \+ ( member(V3, HeadVars), V3 == V ) ; true ) )).

and_prefix([and-R|Steps], [R|Chain], Rest) :- !, and_prefix(Steps, Chain, Rest).
and_prefix(Steps, [], Steps).

and_step(R, Acc, and(Acc, R)).
apply_step(and-R, Acc, and(Acc, R)).
apply_step(or-R, Acc, or(Acc, R)).

%   left_spine(+Tree, -Leaf, -Steps): Tree = op_n(...op_2(Leaf, R_2)..., R_n),
%   Steps = [op_2-R_2, ..., op_n-R_n].
left_spine(B, Leaf, Steps) :-
    left_spine_(B, Leaf, [], Steps).
%   An `otherwise` cascade is gone down into only where nothing but more
%   alternatives follows it: in a list of sibling lines `otherwise` parts
%   the alternatives and `and` joins within one, so `A otherwise B` followed
%   by `and C` would read as `A otherwise (B and C)`. Such a cascade stays
%   one condition, which needs lines of its own (core_single/4, the hoisting
%   pass). (A translator's cascade, `otherwise([A, B, …])`, likewise.)
left_spine_(B, Leaf, Acc, Steps) :-
    only_otherwise_steps(Acc),
    otherwise_pattern(B, A, Alt), !,
    left_spine_(A, Leaf, [otherwise-Alt|Acc], Steps).
left_spine_(otherwise([A|Alts]), Leaf, Acc, Steps) :-
    Alts \== [], only_otherwise_steps(Acc), !,
    otherwise_steps(Alts, OSteps),
    append(OSteps, Acc, Acc1),
    left_spine_(A, Leaf, Acc1, Steps).
%   (nor as the `or` it is made of: written so, its guard's negation was
%   moved after the alternative's own condition, which then bound the
%   guard's variable)
left_spine_(B, B, Acc, Acc) :-
    ( B = otherwise([_, _|_]) ; otherwise_pattern(B, _, _) ), !.
left_spine_(B, Leaf, Acc, Steps) :-
    binary_conn(B, Op, L, R), !,
    left_spine_(L, Leaf, [Op-R|Acc], Steps).
left_spine_(Leaf, Leaf, Steps, Steps).

only_otherwise_steps([]).
only_otherwise_steps([otherwise-_|Ss]) :- only_otherwise_steps(Ss).

otherwise_steps([], []).
otherwise_steps([X|Xs], [otherwise-X|Ys]) :- otherwise_steps(Xs, Ys).

step_node(Ctx, St, otherwise-Alt, Node) :- !,
    %  `otherwise` is a sibling-level connective, and a child list is a
    %  sibling list: the alternative's first line opens with it.
    single(Ctx, St, Alt, N0), set_op(N0, otherwise, Node).
step_node(Ctx, St, Op-R, Node) :-
    single(Ctx, St, R, N0), set_op(N0, Op, Node).

%   The leftmost condition needs children of its own (a negation block, a
%   universal, an aggregate) and core_single/4 found no plain condition to
%   write the group under: the whole group becomes an `all of` block (an
%   `either` block for a disjunction), from the InsurLE extensions.
block_single(ctx(D, Ext, T), St, B, Node) :-
    (   Ext == true -> true
    ;   collect_block(B)                 % the hoisting pass is running: record it
    ;   note(warning, needs_extensions,
             "a nested group opening with a negation, a universal or an aggregate is written as an 'all of'/'either' block, which needs le_extensions.pl"-[])
    ),
    Ctx = ctx(D, Ext, T),
    (   top_connective(B, or)
    ->  kw(either, Kw), or_alternatives(B, Alts),
        maplist(single(Ctx, St), Alts, Kids)
    ;   kw(all_of, Kw), seq(Ctx, St, B, Kids)
    ),
    Node = node(none, Kw, Kids).

top_connective(B, or) :- ( B = or(_, _) ; B = (_ ; _) ), \+ otherwise_pattern(B, _, _), !.
top_connective(_, and).

or_alternatives(B, Alts) :-
    (   ( B = or(L, R) ; B = (L ; R) ), \+ otherwise_pattern(B, _, _)
    ->  or_alternatives(L, AL), or_alternatives(R, AR), append(AL, AR, Alts)
    ;   Alts = [B]
    ).

		 /*******************************
		 *   A GROUP AS A RULE OF ITS OWN *
		 *******************************/

%!  hoist_blocks(+Ext, +Target, +Items0, -Items) is det.
%
%   Core Logical English writes a nested group as one of the group's own
%   conditions with the rest nested under it (core_single/4). When the group
%   leads with a condition that needs lines of its own — a negation, a
%   universal, an aggregate — and no plain condition of the group may be
%   moved in front of it, there is no condition to open the group with, and
%   the writer's last resort is an `all of` block of the InsurLE extensions
%   (block_single/4). Core LE does not read that block: the program stops
%   parsing, and a twin written that way answers nothing while reporting no
%   error of its own. It cost `universal_credit` 39 of its 146 answers and
%   left the housing allowance's two eligibility twins with no answers at
%   all (migration/openfisca/README.md, migration/catala/README.md,
%   9 October 2026).
%
%   This pass gives such a group a name instead: the group becomes a rule of
%   its own, whose head is a judgment about the variables the group shares
%   with the rest of the rule, and the group's place in the rule becomes one
%   condition, that judgment. The body of a rule is a list of sibling
%   conditions, where a leading negation is no trouble, so the group is
%   written in core LE there. Nothing is lost: the judgment holds exactly
%   when the group does.
%
%   A group named this way may hold another such group, so the pass runs
%   again on what it wrote, up to four times.
hoist_blocks(Ext, Target, Items0, Items) :-
    (   Ext == true                      % the blocks are read: nothing to name
    ->  Items = Items0
    ;   catch(hoist_rounds(4, Ext, Target, Items0, Items1), _, fail),
        is_list(Items1)
    ->  Items = Items1
    ;   Items = Items0                   % whatever went wrong, write as before
    ).

hoist_rounds(N, Ext, Target, Items0, Items) :-
    hoist_rounds(N, Ext, Target, Items0, Items, 1, _).

hoist_rounds(0, _, _, Items, Items, K, K) :- !.
hoist_rounds(N, Ext, Target, Items0, Items, K0, K) :-
    quiet(hoist_round(Ext, Target, Items0, Items1, K0, K1)),
    (   K1 == K0                         % nothing named
    ->  Items = Items1, K = K0
    ;   N1 is N - 1,
        hoist_rounds(N1, Ext, Target, Items1, Items, K1, K)
    ).

%   The pass writes each rule once to find out what the writer would make of
%   it, and throws that text away: what it says about the rule is said again
%   when the rule is written for good.
quiet(Goal) :-
    setup_call_cleanup(b_setval(le_writer_quiet, true),
                       ( call(Goal) -> true ; true ),
                       b_setval(le_writer_quiet, false)).

hoist_round(Ext, Target, Items0, Items, K0, K) :-
    ir_dicts(program([], Items0), Dicts),
    Ctx = ctx(Dicts, Ext, Target),
    hoist_items(Ctx, Items0, K0, K, Items).

hoist_items(_, [], K, K, []).
hoist_items(Ctx, [I0|Is0], K0, K, Items) :-
    (   catch(hoist_item(Ctx, I0, K0, K1, New), _, fail)
    ->  true
    ;   New = [I0], K1 = K0
    ),
    hoist_items(Ctx, Is0, K1, K, Rest),
    append(New, Rest, Items).

rule_parts(rule(H, B), H, B, []).
rule_parts(rule(H, B, Opts), H, B, Opts).

%   One rule: the groups it would write as blocks, each named as a rule.
hoist_item(Ctx, Item0, K0, K, [Main|Extra]) :-
    rule_parts(Item0, H0, B0, Opts0),
    (   memberchk(prepared(Hints), Opts0)
    ->  H = H0, B = B0
    ;   prepare_rule(Ctx, H0, B0, H, B, Hints)
    ),
    B \== true,
    may_need_a_block(B),
    probe_blocks(Ctx, H, B, Hints, Groups0),
    outermost_groups(Groups0, Groups),
    Groups \== [],
    hoist_each(Ctx, Groups, H, B, B1, Hints, K0, K, Extra),
    Extra \== [],
    exclude(prepared_option, Opts0, Opts1),
    copy_term(rule(H, B1, [prepared(Hints)|Opts1]), Main).

prepared_option(prepared(_)).

%   A group becomes a block only where the condition that would open it needs
%   lines of its own — a negation, a universal, an aggregate, a scope. A body
%   with none of those is written as it stands, and is not written twice to
%   find that out.
may_need_a_block(B) :-
    compound(B),
    (   needs_lines(B) -> true
    ;   B =.. [_|As], member(A, As), may_need_a_block(A)
    ), !.

needs_lines(not(_)).
needs_lines(forall(_, _)).
needs_lines(agg(_, _, _, _)).
needs_lines(according_to(_, _)).
needs_lines(otherwise(_)).              % a cascade with conditions after it (left_spine_/4)

%!  probe_blocks(+Ctx, +Head, +Body, +Hints, -Groups) is det.
%
%   Groups are the subterms of Body the writer would write as `all of` /
%   `either` blocks: it writes the rule with a sink in place, which
%   block_single/4 records into. Writing binds nothing, so each group
%   recorded is the very subterm of Body, which is what the naming below
%   replaces.
probe_blocks(Ctx, H, B, Hints, Groups) :-
    S = sink([]),
    setup_call_cleanup(
        b_setval(le_writer_block_sink, S),
        (   b_setval(le_writer_hints, Hints),
            catch(( clause_naming(Ctx, rule, H, B, St),
                    with_output_to(string(_),
                        ( render_head(Ctx, St, H, _),
                          body_nodes(Ctx, St, B, _) )) ),
                  _, true)
        ),
        b_setval(le_writer_block_sink, none)),
    arg(1, S, L), reverse(L, Groups).

collect_block(B) :-
    catch(b_getval(le_writer_block_sink, S), _, fail),
    compound(S), S = sink(L),
    setarg(1, S, [B|L]).

%   A group inside a group the pass is about to name is left to the round
%   that reads the rule the outer group becomes.
%   The groups are the very subterms of the body, which is what the naming
%   replaces: nothing here may copy them (findall would).
outermost_groups(Gs0, Gs) :-
    outermost_(Gs0, Gs0, Gs1),
    distinct_eq(Gs1, Gs).

outermost_([], _, []).
outermost_([G|Gs], All, Out) :-
    (   inside_another(G, All)
    ->  Out = Out1
    ;   Out = [G|Out1]
    ),
    outermost_(Gs, All, Out1).

inside_another(G, Gs) :-
    member(G2, Gs), \+ G2 == G, contains_eq(G2, G), !.

contains_eq(T, S) :-
    compound(T), T =.. [_|As],
    (   member(A, As), A == S
    ->  true
    ;   member(A, As), contains_eq(A, S)
    ), !.

distinct_eq([], []).
distinct_eq([X|Xs0], [X|Xs]) :-
    exclude(==(X), Xs0, Xs1),
    distinct_eq(Xs1, Xs).

hoist_each(_, [], _, B, B, _, K, K, []).
hoist_each(Ctx, [G|Gs], H, B0, B, Hints, K0, K, Items) :-
    (   hoist_one(Ctx, G, H, B0, B1, Hints, K0, TItem, RItem)
    ->  K1 is K0 + 1, Items0 = [TItem, RItem]
    ;   B1 = B0, K1 = K0, Items0 = []
    ),
    hoist_each(Ctx, Gs, H, B1, B, Hints, K1, K, Items1),
    append(Items0, Items1, Items).

%   One group: its template, its rule, and the body with the group replaced
%   by the judgment the template declares. The judgment's places are the
%   variables the group shares with the rest of the rule — the ones a reader
%   of the group needs to know, and the ones the group may bind for the
%   conditions after it.
hoist_one(Ctx, G, H, B0, B, Hints, K, template(F, Text, []), Rule) :-
    replace_eq(B0, G, '$hole', BHole),
    term_variables(H-BHole, OutVs),
    term_variables(G, GVs),
    shared_vars(GVs, OutVs, Args),
    length(Args, N),
    format(atom(F), 'le_group_~w', [K]),
    Head =.. [F|Args],
    group_template_text(Ctx, H, K, Args, H-B0, Text),
    template_text_dict(Text, dict([_|Places], _, _)),
    length(Places, N),                   % the text says what the judgment is
    replace_eq(B0, G, Head, B),
    copy_term(rule(Head, G, [prepared(Hints)]), Rule).

%   The variables of a group a reader of the group needs: the ones the rest
%   of the rule shares with it.
shared_vars([], _, []).
shared_vars([V|Vs], OutVs, Args) :-
    (   member(O, OutVs), O == V
    ->  Args = [V|As]
    ;   Args = As
    ),
    shared_vars(Vs, OutVs, As).

replace_eq(T, Old, New, R) :- T == Old, !, R = New.
replace_eq(T, Old, New, R) :-
    compound(T), \+ is_dict(T), !,
    T =.. [F|As],
    replace_eq_args(As, Old, New, Bs),
    R =.. [F|Bs].
replace_eq(T, _, _, T).

replace_eq_args([], _, _, []).
replace_eq_args([A|As], Old, New, [B|Bs]) :-
    replace_eq(A, Old, New, B),
    replace_eq_args(As, Old, New, Bs).

%!  group_template_text(+Ctx, +Head, +K, +Args, +Term, -Text) is det.
%
%   `condition 3 of the income tax holds for *a tax household* and *an
%   amount*`, in the language the program is written in (i18n/
%   writer_words.csv: group_rule, group_rule_named, group_rule_for). The
%   name is the first words of the rule's own sentence, so that a reader
%   sees which rule the condition belongs to.
group_template_text(Ctx, H, K, Args, Term, Text) :-
    maplist(group_place(Ctx, Term), Args, Places),
    (   group_name(Ctx, H, Name)
    ->  writer_word(group_rule_named, Pat0),
        sys_template_text(Pat0, [K, Name], Opening)
    ;   writer_word(group_rule, Pat1),
        sys_template_text(Pat1, [K], Opening)
    ),
    (   Places == []
    ->  Text = Opening
    ;   writer_word(group_rule_for, For),
        kw(and, And),
        join_with(Places, And, PT),
        format(string(Text), "~w ~w ~w", [Opening, For, PT])
    ).

%   `{1}`, `{2}`: the places of a writer_words pattern.
sys_template_text(Pat, Args, Text) :-
    to_text(Pat, P),
    foldl(fill_place, Args, 1-P, _-Text).

fill_place(A, I-S0, I1-S) :-
    format(atom(Mark), '{~w}', [I]),
    format(atom(AT), '~w', [A]),
    atomic_list_concat(Parts, Mark, S0),
    atomic_list_concat(Parts, AT, S),
    I1 is I + 1.

join_with([X], _, X) :- !.
join_with([X|Xs], And, T) :-
    join_with(Xs, And, T0),
    format(atom(T), '~w ~w ~w', [X, And, T0]).

%   One place of the judgment: the type of the variable, with its article,
%   as the writer would name it in a sentence (`*an amount*`).
group_place(Ctx, Term, V, Place) :-
    var_type(Ctx, Term, V, Type),
    article_for(Type, Type, Art),
    format(atom(Place), '*~w ~w*', [Art, Type]).

%   The rule's name: the words of its sentence before its first place, with
%   a trailing preposition dropped (`the income tax of` → `the income tax`)
%   and any word that would end a template instance joined to its
%   neighbour (a template may not contain `if`, `unless`, `either`, ...).
group_name(ctx(Dicts, _, _), H, Name) :-
    nonvar(H), lookup_td_for(Dicts, H, td(_, _, _, _, _, _, Text)),
    atom_string(Text, S),
    split_string(S, "*", "", [First|_]),
    split_string(First, " ", " \t", Ws0),
    exclude(==(""), Ws0, Ws1),
    Ws1 \== [],
    maplist([X, A]>>atom_string(A, X), Ws1, Ws2),
    drop_trailing_words(Ws2, Ws3),
    Ws3 \== [],
    template_safe_words(Ws3, Ws),
    atomic_list_concat(Ws, ' ', Name).

%   The words that end a name and are not part of it: `for` and `holds`
%   of a group's own template (a group of a group was named "condition 3 of
%   condition 2 of the result holds for holds for"), the copula ("the
%   result is holds") and a preposition. Repeated until none is left.
drop_trailing_words(Ws0, Ws) :-
    (   group_tail_words(Tail), append(Ws1, Tail, Ws0), Ws1 \== []
    ->  drop_trailing_words(Ws1, Ws)
    ;   append(Ws1, [Last], Ws0), Ws1 \== [],
        downcase_atom(Last, L),
        (   writer_word(group_rule_for, For), L == For
        ;   kw(marker_is, Is), L == Is
        )
    ->  drop_trailing_words(Ws1, Ws)
    ;   drop_trailing_particle(Ws0, Ws1), Ws1 \== Ws0, Ws1 \== []
    ->  drop_trailing_words(Ws1, Ws)
    ;   Ws = Ws0
    ).

%   The words of the group sentence after its number: [holds] in English.
group_tail_words(Tail) :-
    writer_word(group_rule, Pat), to_text(Pat, P),
    atomic_list_concat([_, After], '{1}', P),
    split_string(After, " ", " ", Ws0), exclude(==(""), Ws0, Ws1),
    Ws1 \== [],
    maplist([X, A]>>atom_string(A, X), Ws1, Tail).

drop_trailing_particle(Ws0, Ws) :-
    append(Ws, [Last], Ws0),
    (   writer_word(group_rule_of, Of), downcase_atom(Last, L), L == Of
    ->  true
    ;   sub_atom(Last, _, 1, 0, '''')    % an elided preposition: `d'`, `l'`
    ), !.
drop_trailing_particle(Ws, Ws).

%   A template may not contain a word that ends a template instance in the
%   language it is written in (le_grammar's truncators: `if`, `only if`,
%   `unless`, `either`, `any of`, `all of`, `expects`): LE cuts the template
%   off there. Such a word is joined to the one after it, or to the one
%   before when it is last.
template_safe_words(Ws0, Ws) :- template_safe_(Ws0, [], Ws).

template_safe_([], Acc, Ws) :- reverse(Acc, Ws).
template_safe_([W|Ws], Acc, Out) :-
    (   \+ truncating_word(W)
    ->  template_safe_(Ws, [W|Acc], Out)
    ;   Ws = [N|Rest]
    ->  atomic_list_concat([W, N], '_', WN), template_safe_([WN|Rest], Acc, Out)
    ;   Acc = [P|As]
    ->  atomic_list_concat([P, W], '_', PW), template_safe_([], [PW|As], Out)
    ;   atom_concat(W, '_', W2), template_safe_([], [W2|Acc], Out)
    ).

truncating_word(W) :-
    downcase_atom(W, L),
    member(Key, [if, only_if, unless, and_unless, either, any_of, all_of, expects]),
    catch(le_i18n:kw_synonym_words(Key, [L]), _, fail), !.

%   Goals that are written on one line with nothing nested under them.
line_goal(G) :- var(G), !, fail.
line_goal(not(G)) :- !, line_goal(G), \+ G = not(_).
line_goal(G) :- \+ binary_conn(G, _, _, _), \+ G = forall(_, _), \+ G = agg(_, _, _, _),
    \+ G = otherwise(_), \+ G = according_to(_, _), \+ otherwise_pattern(G, _, _).

aggregate_head(Ctx, St, Op, E, R, T) :-
    var_text(Ctx, St, R, RT),
    kw(is_the, IsThe), agg_key(Op, OpK), kw(OpK, OpW), kw(of_each, OfEach), kw(such_that, SuchThat),
    %  `each <element>`: the element by its id alone, and not counted as a
    %  mention, so the goal below still introduces it (`an amount A`).
    St = st(_, Names, _, _),
    (   var(E), name_info(Names, E, ni(_, _, Id)), Id \== none -> ET = Id
    ;   var(E) -> var_text(Ctx, St, E, ET)
    ;   render_constant(E, ET)
    ),
    format(atom(T), '~w ~w ~w ~w ~w ~w', [RT, IsThe, OpW, OfEach, ET, SuchThat]).

agg_key(sum, sum). agg_key(count, count). agg_key(average, average).
agg_key(min, min). agg_key(max, max). agg_key(list, list).

write_nodes(Nodes, Indent, Last) :-
    length(Nodes, N),
    forall(nth1(I, Nodes, Node),
           ( ( I =:= N, Last == last -> L = last ; L = more ),
             write_node(Node, Indent, L) )).

write_node(node(Op, Text, Kids), Indent, Last) :-
    tab(Indent),
    ( Op == none -> true ; kw(Op, OW), format("~w ", [OW]) ),
    format("~w", [Text]),
    (   Kids == []
    ->  ( Last == last -> format(".~n") ; nl )
    ;   nl,
        Indent1 is Indent + 4,
        write_nodes(Kids, Indent1, Last)
    ).

		 /*******************************
		 *    NORMALISING A BODY        *
		 *******************************/

%   The source position wrappers LE puts around every literal.
strip_at(V, V) :- var(V), !.
strip_at(le_at(G, _, _), S) :- !, strip_at(G, S).
strip_at(T, S) :-
    compound(T), T =.. [Op, [each|E], G, R], agg_key(Op, _), !,
    strip_at(G, G1), S =.. [Op, [each|E], G1, R].
strip_at(T, S) :-
    compound(T), T =.. [F|Args],
    memberchk(F, [and, or, not, ',', ';', '\\+', forall, agg, according_to, le_scoped,
                  otherwise, '->']), !,
    ( F == otherwise -> Args = [L], maplist(strip_at, L, L1), S = otherwise(L1)
    ; maplist(strip_at, Args, Args1), S =.. [F|Args1] ).
strip_at(T, T).

%   LE's internal forms and Prolog's, to the IR's.
simplify_body(V, V) :- var(V), !.
simplify_body(G, S) :-
    conj_list(G, Gs), Gs = [_, _|_],
    member(G0, Gs), min_max_goal(G0, _), !,
    foldl([C, Acc0, Acc]>>( min_max_goal(C, C1) -> conj_list(C1, Cs1), append(Acc0, Cs1, Acc)
                          ; append(Acc0, [C], Acc) ), Gs, [], Gs1),
    left_and(Gs1, G1),
    simplify_body(G1, S).
simplify_body(G, S) :- min_max_goal(G, G1), !, simplify_body(G1, S).
simplify_body(and(T, B), S) :- inserted_goal(T), !, simplify_body(B, S).
simplify_body(and(B, T), S) :- inserted_goal(T), !, simplify_body(B, S).
simplify_body(and(true, B), S) :- !, simplify_body(B, S).
simplify_body(T, true) :- inserted_goal(T), !.
simplify_body(and(A, true), S) :- !, simplify_body(A, S).
simplify_body((A, B), S) :- !, simplify_body(and(A, B), S).
simplify_body((C -> T ; E), S) :- !,
    simplify_body(or(and(C, T), and(not(C), E)), S).
simplify_body((C -> T), S) :- !, simplify_body(and(C, T), S).
simplify_body((A ; B), S) :- !, simplify_body(or(A, B), S).
simplify_body(\+ G, S) :- !, simplify_body(not(G), S).
simplify_body(le_scoped(G, Sc), according_to(G1, Sc)) :- !, simplify_body(G, G1).
simplify_body(Agg, agg(Op, E, G1, R)) :-
    compound(Agg), Agg =.. [Op, [each|EL], G, RL], agg_key(Op, _), !,
    agg_var(EL, E), agg_var(RL, R),
    simplify_body(G, G1).
simplify_body(T, S) :-
    compound(T), T =.. [F|Args], memberchk(F, [and, or, not, forall, according_to, agg]), !,
    maplist(simplify_body, Args, Args1), S0 =.. [F|Args1],
    %  a conjunct that simplified to `true` (two named constants read side
    %  by side: and(and(true, true), X)) is dropped
    (   S0 = and(A, B), ( A == true ; B == true ) -> simplify_body(S0, S) ; S = S0 ).
simplify_body(otherwise(L), otherwise(L1)) :- !, maplist(simplify_body, L, L1).
simplify_body(X = Y, le_equal_to(X, Y)) :- !.
simplify_body(X \= Y, le_not_equal_to(X, Y)) :- !.
simplify_body(X \== Y, le_not_equal_to(X, Y)) :- !.
simplify_body(member(X, L), le_is_in(X, L)) :- !.
simplify_body(in(X, L), le_is_in(X, L)) :- !.
simplify_body(known(X), le_known(X)) :- !.
simplify_body(min(X, Y, Z), le_minimum(X, Y, Z)) :- !.
simplify_body(max(X, Y, Z), le_maximum(X, Y, Z)) :- !.
simplify_body(T, T).

%!  min_max_goal(+Goal, -Conditions) is semidet.
%
%   LE has no min/max FUNCTIONS (language.md §7): `Z is max(X, Y)`, or a
%   min/max inside a formula or a comparison, becomes the system condition
%   `the maximum of X and Y is Z` before the goal, a fresh variable standing
%   for the value in the formula. An operand that is itself a formula is
%   computed first (`the maximum of` takes numbers). Goals are rewritten one
%   min/max at a time; simplify_body/2 repeats until none is left.
min_max_goal(G, S) :-
    %  Since December 2026 LE has min and max in its arithmetic (language.md
    %  §7): the conditions are written only when the header asks for them,
    %  min_max(conditions).
    nb_current(le_writer_min_max, conditions),
    nonvar(G),
    (   assign_goal(G, _, _) -> true ; comparison_goal(G, _, _, _) ),
    G =.. [F|Args],
    sub_term(M, Args), compound(M), M =.. [Op, A, B], min_max_template(Op, MF), !,
    (   assign_goal(G, X, E), E == M, var(X)
    ->  V = X, Rest = true
    ;   replace_subterm(M, V, Args, Args1), G1 =.. [F|Args1], Rest = G1
    ),
    min_max_operand(A, A1, PreA),
    min_max_operand(B, B1, PreB),
    MG =.. [MF, A1, B1, V],
    exclude(==(true), [PreA, PreB, MG, Rest], Conds),
    left_and(Conds, S).

%   A conjunction as the list of its conditions, and back, left-nested (the
%   shape the renderer writes as sibling lines).
conj_list(G, [G]) :- var(G), !.
conj_list(and(A, B), Gs) :- !, conj_list(A, As), conj_list(B, Bs), append(As, Bs, Gs).
conj_list((A, B), Gs) :- !, conj_list(A, As), conj_list(B, Bs), append(As, Bs, Gs).
conj_list(G, [G]).

left_and([C|Cs], S) :- foldl([X, Acc0, and(Acc0, X)]>>true, Cs, C, S).

%!  implied_negations(+Body0, -Body) is det.
%
%   A negation that the other conditions of its conjunction make true says
%   nothing: `it is not the case that (it is not the case that A or it is
%   not the case that B)` beside `A` and `B` (the same goals, with the same
%   variables), or `it is not the case that it is not the case that A`
%   beside `A`. Translators write it as the guard "the values exist" before
%   the conditions that read them (199 such blocks in the DMN twins); it is
%   left out (MigrationsRenewalPlan 2.5; review 6, §3.3). Each disjunct must
%   be the negation of a goal of the conjunction itself (==), so the
%   negation holds whenever the conjunction does, and the rule means what it
%   meant. Inside `or`, `otherwise`, a negation and an aggregate, each
%   conjunction is looked at on its own.
implied_negations(V, V) :- var(V), !.
implied_negations(B0, B) :-
    B0 = and(_, _), !,
    and_map(implied_negations, B0, B1),
    conj_list(B1, Gs),
    (   member(G, Gs), implied_by(Gs, G)
    ->  drop_implied(B1, Gs, B2), B = B2
    ;   B = B1
    ).
implied_negations(or(A0, B0), or(A, B)) :- !, implied_negations(A0, A), implied_negations(B0, B).
implied_negations(not(A0), not(A)) :- !, implied_negations(A0, A).
implied_negations(otherwise(L0), otherwise(L)) :- !, maplist(implied_negations, L0, L).
implied_negations(forall(C0, G0), forall(C, G)) :- !, implied_negations(C0, C), implied_negations(G0, G).
implied_negations(agg(Op, E, G0, R), agg(Op, E, G, R)) :- !, implied_negations(G0, G).
implied_negations(G, G).

%   The conjunction's own tree, each goal mapped (its nesting is the
%   writer's layout: it is kept).
and_map(P, and(A0, B0), and(A, B)) :- !, and_map(P, A0, A), and_map(P, B0, B).
and_map(P, G0, G) :- call(P, G0, G).

drop_implied(and(A0, B0), Gs, B) :- !,
    drop_implied(A0, Gs, A), drop_implied(B0, Gs, B1),
    (   A == true -> B = B1 ; B1 == true -> B = A ; B = and(A, B1) ).
drop_implied(G, Gs, true) :- implied_by(Gs, G), !.
drop_implied(G, _, G).

implied_by(Gs, G) :-
    nonvar(G), G = not(D),
    disjuncts_of(D, Ds),
    forall(member(Di, Ds),
           ( nonvar(Di), Di = not(A), nonvar(A), A \= not(_),
             member(C, Gs), C \== G, C == A )), !.

disjuncts_of(V, [V]) :- var(V), !.
disjuncts_of(or(A, B), Ds) :- !, disjuncts_of(A, As), disjuncts_of(B, Bs), append(As, Bs, Ds).
disjuncts_of(D, [D]).

min_max_template(max, le_maximum).
min_max_template(min, le_minimum).

min_max_operand(X, X, true) :- ( var(X) ; number(X) ), !.
min_max_operand(X, V, le_assign(V, X)) :- arith_expr(X), !.
min_max_operand(X, X, true).

replace_subterm(M, V, T0, T) :-
    (   T0 == M -> T = V
    ;   var(T0) -> T = T0
    ;   compound(T0) -> T0 =.. [F|As0], maplist(replace_subterm(M, V), As0, As), T =.. [F|As]
    ;   T = T0
    ).

%   Goals LE adds on its own when it reads a rule (the type checks of typed
%   head places), which it adds again when it reads the written rule.
inserted_goal(T) :- nonvar(T), T = le_type_check(_, _).
inserted_goal(true).

agg_var([var(_, V)], V) :- !.
agg_var([V], V) :- !.
agg_var(V, V).

		 /*******************************
		 *    NAMING THE VARIABLES      *
		 *******************************/

%   The naming state of one clause:
%       st(Mode, Names, Mentioned, Ctx)
%   Mode rule | fact | query | scenario; Names the list Var-ni(Type, Name, Id)
%   (Id none, or the id atom); Mentioned a mutable list of the variables
%   already written (setarg/3 — writing is deterministic).

clause_naming(Ctx, Mode, Head, Body, st(Mode, Names, m([], HeadVars), Ctx)) :-
    term_variables(Head, HeadVars),          % the head's variables: mentioned first, not thereby bound
    term_variables(Head-Body, Vars),
    id_vars(Head-Body, IdVars1),
    prolog_local_vars(Head-Body, Locals),
    append(IdVars1, Locals, IdVars0),
    maplist(var_type(Ctx, Head-Body), Vars, Types),
    pairs_keys_values(Pairs, Vars, Types),
    words_in(Ctx, Head-Body, Words),
    append(Words, Types, Taken),             % an id must not be a type either (`a D D`)
    definite_constants(Head-Body, Reserved),
    name_vars(Pairs, IdVars0, Taken-Reserved, [], [], Names).

%   Names a variable must not take: `the policy` is a constant of the clause,
%   and a variable named `policy` would turn it into a back-reference.
definite_constants(Term, Names) :-
    findall(N, ( sub_atom_const(Term, A), atomic_list_concat([The|Rest], ' ', A),
                 Rest \== [], le_i18n:class_member(definite_article, The),
                 atomic_list_concat(Rest, ' ', N) ), Ns),
    sort(Ns, Names).

sub_atom_const(T, A) :- atom(T), !, A = T.
sub_atom_const(T, A) :- compound(T), T =.. [_|Args], member(X, Args), sub_atom_const(X, A).

var_type(Ctx, Term, V, Type) :-
    (   current_hint(V, T0)
    ->  Type = T0
    ;   typed_occurrence(Ctx, Term, V, T0)
    ->  Type = T0
    ;   writer_word(type_thing, Type)
    ).

%   Type checks LE compiled into a rule it read (le_type_check/2, at the
%   head places where two templates of one functor disagree on the type)
%   say which of those templates the rule was written with.
type_hints(B, Hints) :-
    hint_walk(B, [], Hints).

hint_walk(T, H, H) :- var(T), !.
hint_walk(le_type_check(V, Ty), H, [V-Ty|H]) :- var(V), atom(Ty), !.
hint_walk(T, H0, H) :- compound(T), !, T =.. [_|As], foldl(hint_walk, As, H0, H).
hint_walk(_, H, H).

current_hint(V, T) :-
    nb_current(le_writer_hints, Hints), is_list(Hints),
    member(V0-T, Hints), V0 == V, !.

%   The type of the first place V fills, reading the term left to right.
typed_occurrence(Ctx, Term, V, Type) :-
    sub_goal(Term, G),
    goal_arg_type(Ctx, G, V, Type), !.

sub_goal(T, G) :-
    compound(T),
    (   G = T
    ;   T =.. [_|Args], member(A, Args), sub_goal(A, G)
    ).

goal_arg_type(ctx(Dicts, _, _), G, V, Type) :-
    functor(G, _, N),
    (   lookup_td_for(Dicts, G, td(_, _, WV, NTs, _, _, _))
    ->  copy_term(WV-NTs, _),
        G =.. [_|Args],
        nth1(I, Args, A), A == V,
        td_arg_type(WV, NTs, N, I, Type0),
        clean_type(Type0, Type)
    ;   system_arg_type(G, V, Type)
    ).

%   The type of the I-th argument place of a template: the NTs entry of the
%   I-th argument variable (FA order, which is WV order of first appearance).
td_arg_type(WV, NTs, _N, I, Type) :-
    include(var, WV, Vs0), list_to_set_eq(Vs0, Vs),
    nth1(I, Vs, AV),
    member(K-T, NTs), K == AV, !,
    Type = T.

list_to_set_eq([], []).
list_to_set_eq([X|Xs], [X|Ys]) :- exclude(==(X), Xs, Xs1), list_to_set_eq(Xs1, Ys).

system_arg_type(G, V, T) :-
    G =.. [F|Args], memberchk(F, [le_gt, le_ge, le_lt, le_le, le_minimum, le_maximum,
                                  >, >=, <, =<, min, max]),
    member(A, Args), A == V, !,
    writer_word(type_number, T).
system_arg_type(le_is_days_after(A, B, C), V, T) :-
    ( A == V -> K = type_date ; B == V -> K = type_number ; C == V -> K = type_date ),
    writer_word(K, T).
system_arg_type(le_is_months_after(A, B, C), V, T) :-
    ( A == V -> K = type_date ; B == V -> K = type_number ; C == V -> K = type_date ),
    writer_word(K, T).
system_arg_type(agg(Op, _, _, R), V, T) :-
    R == V, ( Op == list -> writer_word(type_list, T) ; writer_word(type_number, T) ).

clean_type(T0, T) :-
    (   atom(T0), T0 \== any, T0 \== expr, T0 \== ''
    ->  (   catch(le_grammar:head_noun_type(T0, T1), _, fail), T1 \== ''
        ->  T = T1
        ;   T = T0
        )
    ;   writer_word(type_thing, T)
    ).

%   Variables that must be written as ids: in arithmetic, comparisons,
%   aggregates and Prolog goals.
%   Variables that appear only inside `prolog` goals: they have no template
%   place to be named after, and are written as ids. The others are written
%   in the goal as `the <name>`, which the extension resolves.
prolog_local_vars(Term, Locals) :-
    prolog_walk(Term, in, [], [], PVs, OVs),
    exclude(occurs_in_list(OVs), PVs, Locals0),
    list_to_set_eq(Locals0, Locals).

occurs_in_list(L, V) :- memberchk_eq(V, L).

prolog_walk(T, _, P, O, P, O) :- var(T), !.         % reached only through the cases below
prolog_walk(T, _, P0, O0, P, O) :-
    compound(T), ( T = prolog(G) ; T = prolog_call(G) ), !,
    term_variables(G, Vs), append(P0, Vs, P), O = O0.
prolog_walk(T, _, P0, O0, P, O) :-
    compound(T), !,
    T =.. [_|Args],
    foldl(prolog_walk_arg, Args, P0-O0, P-O).
prolog_walk(_, _, P, O, P, O).

prolog_walk_arg(A, P0-O0, P-O) :-
    (   var(A) -> P = P0, O = [A|O0]
    ;   prolog_walk(A, in, P0, O0, P, O)
    ).

%   (A walk, not findall/3: findall copies its solutions, and a copied
%   variable is a stranger to the clause.)
id_vars(Term, Vs) :-
    %  A function's phrase (compact_functions/4) is written in the words of its
    %  own template, so the variables inside it are template places and not
    %  arithmetic operands: they take their names from their places, not ids.
    %  Without this, "the price of the cup > 10" came out as "the price of C".
    mask_functions(Term, Masked),
    id_walk(Masked, [], Vs0),
    prolog_first_vars(Term, PVs),
    append(Vs0, PVs, Vs1),
    list_to_set_eq(Vs1, Vs).

%   A variable first met inside a `prolog` goal (a list taken apart:
%   `prolog (the list=[H|T])`) is new there, and `the <name>` would read as
%   one already met: it is written as an id, which LE reads anywhere.
prolog_first_vars(Term, Vs) :-
    pf_walk(Term, [], _, [], Vs0), reverse(Vs0, Vs).

pf_walk(T, S0, S, V0, V) :- var(T), !,
    ( memberchk_eq(T, S0) -> S = S0 ; S = [T|S0] ), V = V0.
pf_walk(T, S0, S, V0, V) :- compound(T), ( T = prolog(G) ; T = prolog_call(G) ), !,
    term_variables(G, GVs),
    not_met(GVs, S0, New),
    append(New, S0, S), append(New, V0, V).
pf_walk(T, S0, S, V0, V) :- compound(T), !,
    T =.. [_|Args], foldl(pf_walk2, Args, S0-V0, S-V).
pf_walk(_, S, S, V, V).

pf_walk2(A, S0-V0, S-V) :- pf_walk(A, S0, S, V0, V).

not_met([], _, []).
not_met([X|Xs], S, New) :- ( memberchk_eq(X, S) -> New = New1 ; New = [X|New1] ), not_met(Xs, S, New1).

mask_functions(T, T) :- var(T), !.
mask_functions(T, '$masked') :- T = '$function'(_, _), !.
mask_functions(T, O) :- compound(T), !, T =.. [F|As], maplist(mask_functions, As, As1), O =.. [F|As1].
mask_functions(T, T).

id_walk(T, Acc, Acc) :- var(T), !.
id_walk(T, Acc0, Acc) :-
    compound(T), !,
    ( id_args(T, Xs) -> term_variables(Xs, XVs), append(Acc0, XVs, Acc1) ; Acc1 = Acc0 ),
    T =.. [_|Args],
    foldl(id_walk, Args, Acc1, Acc).
id_walk(_, Acc, Acc).

id_args(G, Args) :-
    G =.. [F|Args],
    memberchk(F, [le_gt, le_ge, le_lt, le_le, >, >=, <, =<, le_assign, is, =:=, =\=,
                  le_minimum, le_maximum]), !.
id_args(agg(_, E, _, R), [E, R]) :- !.
id_args(G, Xs) :-
    G =.. [_|Args],
    include(arith_expr, Args, Xs), Xs \== [].

arith_expr(X) :- compound(X), X =.. [Op|Args], length(Args, N),
    (   N =:= 2, memberchk(Op, [+, -, *, /, //, mod, min, max, **, ^])
    ;   N =:= 1, memberchk(Op, [-, ceiling, floor, round, truncate, integer, abs, sign, sqrt])
    ), !.

%   Words of the templates used by the clause: an id must not be one of them.
words_in(ctx(Dicts, _, _), Term, Words) :-
    findall(W, ( sub_goal(Term, G), functor(G, F, N), lookup_td(Dicts, F, N, td(_, _, WV, _, _, _, _)),
                 member(W, WV), atom(W) ), Ws),
    sort(Ws, Words).

name_vars([], _, _, _, _, []).
name_vars([V-Type|Rest], IdVars, Taken-Reserved, Counts0, Ids0, [V-ni(Type, Name, Id)|More]) :-
    next_count(Type, Reserved, Counts0, C, Counts),
    (   ( memberchk_eq(V, IdVars) ; C > 6 ; C > 1, le_grammar:is_id(Type) )
    ->  pick_id(Type, Taken, Ids0, Id), Ids = [Id|Ids0],
        format(atom(Name), '~w ~w', [Type, Id])
    ;   Id = none, Ids = Ids0,
        count_name(C, Type, Name)
    ),
    name_vars(Rest, IdVars, Taken-Reserved, Counts, Ids, More).

%   The next ordinal for a type, skipping the names the clause's constants
%   hold (`the policy` a constant: the first policy variable is `a second
%   policy`).
next_count(Type, Reserved, Counts0, C, [Type-C|Counts1]) :-
    (   select(Type-C0, Counts0, Counts1) -> C1 is C0 + 1 ; C1 = 1, Counts1 = Counts0 ),
    skip_reserved(Type, Reserved, C1, C).

skip_reserved(Type, Reserved, C0, C) :-
    (   C0 =< 6, count_name(C0, Type, Name), memberchk(Name, Reserved)
    ->  C1 is C0 + 1, skip_reserved(Type, Reserved, C1, C)
    ;   C = C0
    ).

count_name(1, Type, Type) :- !.
count_name(C, Type, Name) :-
    (   ordinal(C, Type, Ord) -> format(atom(Name), '~w ~w', [Ord, Type])
    ;   format(atom(Name), '~w~w', [Type, C])     % `thing7`: `thing 7` reads as two places
    ).

memberchk_eq(X, [Y|Ys]) :- ( X == Y -> true ; memberchk_eq(X, Ys) ).

pick_id(Type, Taken, Used, Id) :-
    upcase_atom(Type, UT), sub_atom(UT, 0, 1, _, First),
    id_pool(Pool),
    (   member(Id, [First|Pool]), ok_id(Id, Taken, Used) -> true
    ;   member(A, Pool), member(B, Pool), atom_concat(A, B, Id), ok_id(Id, Taken, Used) -> true
    ;   %  A rule with more variables of one type than two letters can name:
        %  `aides_logement`'s ceiling on a monthly payment is one rule of 912
        %  variables (the whole table of ceilings, inlined), and without a
        %  third letter the naming ran out, so the rule was not written at
        %  all — the twin then had no ceiling and gave the uncapped amount
        %  (migration/catala/README.md, 10 October 2026).
        member(A, Pool), member(B, Pool), member(C, Pool),
        atomic_list_concat([A, B, C], Id), ok_id(Id, Taken, Used)
    ).

id_pool(['N','M','K','P','Q','R','S','T','U','V','W','X','Y','Z','B','C','D','E','F','G','H','J','L']).

%   An id that is a contraction of a language of LE (French DU, AU; German
%   AM, IM; Spanish AL): its parser reads it as the words it stands for, so
%   `round(46,37 * (DU - 1))` became the text `De le - 1` (apl_accession,
%   8 December 2026). Left out whatever the program's language.
contraction_id(Id) :-
    downcase_atom(Id, Low),
    le_i18n:lang_entry(_, Ps), memberchk(contractions-Cs, Ps), memberchk(Low-_, Cs), !.

ok_id(Id, Taken, Used) :-
    \+ memberchk(Id, ['A', 'I', 'O']),
    ( atom_length(Id, 1) -> true ; le_grammar:is_id(Id) ),     % `UK` is a place, never a variable
                                                               % (apl_accession: `UK >= 2019-10-01` compared a text)
    \+ contraction_id(Id),
    \+ memberchk(Id, Used),
    downcase_atom(Id, Low), \+ memberchk(Low, Taken), \+ memberchk(Id, Taken).

%   The ordinal that tells the N-th variable of a type from the others
%   (N from 2 to 6; beyond that, an id).
ordinal(N, Ord) :- ordinal(N, thing, Ord).
ordinal(N, Type, Ord) :-
    between(2, 6, N),
    gender(Type, G),
    format(atom(Key), 'ordinal_~w_~w', [N, G]),
    writer_word(Key, Ord).

name_info(Names, V, Info) :- member(V0-Info, Names), V0 == V, !.

%   The text of one mention of a variable.
var_text(_Ctx, St, V, Text) :-
    St = st(Mode, Names, M, _),
    (   name_info(Names, V, ni(Type, Name, Id))
    ->  true
    ;   Type = thing, Name = thing, Id = none
    ),
    arg(1, M, Mentioned),
    (   memberchk_eq(V, Mentioned)
    ->  (   Id \== none -> Text = Id
        ;   definite_for(Type, The), format(atom(Text), '~w ~w', [The, Name])
        )
    ;   setarg(1, M, [V|Mentioned]),
        (   Mode == query
        ->  which_for(Type, Which), format(atom(Text), '~w ~w', [Which, Name])
        ;   article_for(Type, Name, Art),
            format(atom(Text), '~w ~w', [Art, Name])
        )
    ).

%   The indefinite article for a generated variable of this type.
article_for(Type, Name, Art) :-
    le_i18n:le_active_language(Lang),
    (   Lang == en
    ->  (   sub_atom(Name, 0, 1, _, C0), downcase_atom(C0, C),
            memberchk(C, [a, e, i, o, u])
        ->  Art = an
        ;   Art = a
        )
    ;   gender(Type, G), atom_concat(indefinite_, G, Key), writer_word(Key, Art)
    ).

definite_for(Type, Art) :-
    gender(Type, G), atom_concat(definite_, G, Key), writer_word(Key, Art).

which_for(Type, W) :-
    gender(Type, G), atom_concat(which_, G, Key), writer_word(Key, W).

%   Grammatical gender, guessed from the noun's ending (i18n/
%   writer_words.csv, feminine_endings) — for readability only: the parser
%   accepts every article of the class.
gender(Type, G) :-
    (   atom(Type), writer_word(feminine_endings, Endings),
        atomic_list_concat(Es, '|', Endings),
        head_word(Type, Noun),
        member(E, Es), E \== '', sub_atom(Noun, _, _, 0, E)
    ->  G = f
    ;   G = m
    ).

head_word(Type, W) :- atomic_list_concat(Ws, ' ', Type), last(Ws, W).

		 /*******************************
		 *     RENDERING A CONDITION    *
		 *******************************/

goal_text(Ctx, St, G, T) :- var(G), !, var_text(Ctx, St, G, T).
goal_text(Ctx, St, not(G), T) :- !,
    kw(not_the_case, NTC), goal_text(Ctx, St, G, GT), format(atom(T), '~w ~w', [NTC, GT]).
goal_text(Ctx, St, G, T) :- comparison_goal(G, X, Op, Y), !,
    expr_text(Ctx, St, X, XT), expr_text(Ctx, St, Y, YT),
    format(atom(T), '~w ~w ~w', [XT, Op, YT]).
goal_text(Ctx, St, G, T) :- assign_goal(G, X, E), !,
    arg_text(Ctx, St, X, XT), expr_text(Ctx, St, E, ET),
    format(atom(T), '~w = ~w', [XT, ET]).
goal_text(_Ctx, St, G, T) :- prolog_goal(G, PG), !,
    prolog_text(St, PG, PT), format(atom(T), 'prolog ~w', [PT]).
goal_text(Ctx, St, G, T) :-
    render_literal(Ctx, St, G, T).

comparison_goal(le_gt(X, Y), X, '>', Y).
comparison_goal(le_ge(X, Y), X, '>=', Y).
comparison_goal(le_lt(X, Y), X, '<', Y).
comparison_goal(le_le(X, Y), X, '<=', Y).
comparison_goal(X > Y, X, '>', Y).
comparison_goal(X >= Y, X, '>=', Y).
comparison_goal(X < Y, X, '<', Y).
comparison_goal(X =< Y, X, '<=', Y).

assign_goal(le_assign(X, E), X, E).
assign_goal(X is E, X, E).
assign_goal(X =:= E, X, E).

%   The word-form system templates, rendered through their i18n wording.
word_system_goal(G, Parts) :-
    G =.. [F|Args],
    system_words(F, Args, Parts).

system_words(le_equal_to, [X, Y], [arg(X), is, equal, to, arg(Y)]).
system_words(=, [X, Y], [arg(X), is, equal, to, arg(Y)]).
system_words(le_not_equal_to, [X, Y], [arg(X), is, different, from, arg(Y)]).
system_words(\=, [X, Y], [arg(X), is, different, from, arg(Y)]).
system_words(\==, [X, Y], [arg(X), is, different, from, arg(Y)]).
system_words(le_is, [X, Y], [arg(X), is, arg(Y)]).
system_words(le_known, [X], [arg(X), is, known]).
system_words(known, [X], [arg(X), is, known]).
system_words(le_is_in, [X, L], [arg(X), is, in, arg(L)]).
system_words(le_starts_with, [X, Y], [arg(X), starts, with, arg(Y)]).
system_words(in, [X, L], [arg(X), is, in, arg(L)]).
system_words(le_is_days_after, [A, N, B], [arg(A), is, arg(N), days, after, arg(B)]).
system_words(le_is_months_after, [A, N, B], [arg(A), is, arg(N), months, after, arg(B)]).
system_words(le_minimum, [X, Y, Z], [the, minimum, of, arg(X), and, arg(Y), is, arg(Z)]).
system_words(min, [X, Y, Z], [the, minimum, of, arg(X), and, arg(Y), is, arg(Z)]).
system_words(le_maximum, [X, Y, Z], [the, maximum, of, arg(X), and, arg(Y), is, arg(Z)]).
system_words(max, [X, Y, Z], [the, maximum, of, arg(X), and, arg(Y), is, arg(Z)]).
system_words(is_a, [X, T], [arg(X), is, Art, type(T)]) :- ( atom(T), article_for(T, T, Art) -> true ; Art = a ).
system_words(le_published_at, [D, U], [arg(D), is, published, at, arg(U)]).
system_words(le_text_at, [D, U], [the, text, of, arg(D), is, at, arg(U)]).
system_words(le_admissible_under, [S, C], [arg(S), is, admissible, under, arg(C)]).

part_text(Ctx, St, arg(X), T) :- !, arg_text(Ctx, St, X, T).
part_text(_, _, type(T0), T) :- !, format(atom(T), '~w', [T0]).
part_text(_, _, W, W).

prolog_goal(prolog(G), G).
prolog_goal(prolog_call(G), G).

%   A Prolog goal, its LE variables written as their ids.
prolog_text(st(_, Names, M, _), G, T) :-
    copy_term(G-Names, G1-Names1),
    foldl(bind_prolog_name, Names1, 1-[], _-Subs),
    term_variables(G1, Rest), maplist(=('$VAR'('_')), Rest),
    with_output_to(atom(T0), write_term(G1, [quoted(true), numbervars(true), spacing(next_argument)])),
    foldl(substitute_placeholder, Subs, T0, T1),
    ( sub_atom(T1, 0, 1, _, '(') -> T = T1 ; format(atom(T), '(~w)', [T1]) ),
    term_variables(G, Vs), arg(1, M, Mentioned), append(Vs, Mentioned, M1), setarg(1, M, M1).

%   A variable of the goal: its id, or `the <name>` (through a placeholder
%   the Prolog writer prints as a variable name, replaced afterwards).
bind_prolog_name(V-ni(Type, Name, Id), K0-S0, K-S) :-
    (   var(V), Id \== none
    ->  V = '$VAR'(Id), K = K0, S = S0
    ;   var(V)
    ->  format(atom(PH), 'LEWPH~w', [K0]), V = '$VAR'(PH), K is K0 + 1,
        definite_for(Type, The), format(atom(Ref), '~w ~w', [The, Name]),
        S = [PH-Ref|S0]
    ;   K = K0, S = S0
    ).

substitute_placeholder(PH-Ref, T0, T) :-
    atomic_list_concat(Parts, PH, T0), atomic_list_concat(Parts, Ref, T).

%   A literal through its template.
render_literal(Ctx, St, G, T) :-
    Ctx = ctx(Dicts, _, _),
    (   callable(G), functor(G, _, N), lookup_td_for(Dicts, G, td(_, _, WV0, _, _, _, TdText))
    ->  copy_term(WV0, WV1),
        template_fa_vars(WV1, FAVars),
        G =.. [_|Args],
        (   length(FAVars, N)
        ->  (   slot_phrases(TdText, N, Phrases)
            ->  maplist(slot_arg_marker, Args, Phrases, FAVars)
            ;   maplist(arg_marker, Args, FAVars)
            )
        ;   true
        ),
        verb_last(WV1, WV2),
        render_wv(Ctx, St, WV2, T)
    ;   G = unknown_template(Tokens)
    ->  tokens_text(Tokens, T)
    ;   G = unknown_template(Tokens, _, _)
    ->  tokens_text(Tokens, T)
    ;   G = unknown_tokens(Tokens)
    ->  tokens_text(Tokens, T)
    ;   is_a_goal(Ctx, St, G, T0)
    ->  T = T0
    ;   system_dict(G, WV0)
    ->  copy_term(WV0, WV1),
        template_fa_vars(WV1, FAVars),
        G =.. [_|Args], maplist(arg_marker, Args, FAVars),
        render_wv(Ctx, St, WV1, T)
    ;   word_system_goal(G, Parts)
    ->  maplist(part_text(Ctx, St), Parts, Ts), atomic_list_concat(Ts, ' ', T)
    ;   callable(G), functor(G, F, N)
    ->  format(atom(T0), '~q', [G]),
        note(error, no_template, "no template for ~w/~w (~w)"-[F, N, T0]),
        format(atom(T), '~w', [T0])
    ;   format(atom(T), '~w', [G])
    ).

%   A built-in template of the active language (system_templates.csv), for
%   a functor the IR does not declare: `the query fails at section ...`,
%   `... is semantically similar to ...`. The symbolic comparison forms are
%   written by goal_text/4 before this is reached.
system_dict(G, WV) :-
    callable(G), functor(G, F, N),
    le_system_templates:le_system_template(dict([F|Args], _, WV)),
    length(Args, N),
    \+ ( member(W, WV), atom(W), memberchk(W, ['>=', '<=', '=<', '>', '<', '=']) ), !.

%   `X is a T` (taxonomy), with the language's own indefinite article.
is_a_goal(Ctx, St, is_a(X, T), Text) :-
    arg_text(Ctx, St, X, XT),
    (   var(T) -> arg_text(Ctx, St, T, TT), Noun = TT ; format(atom(TT), '~w', [T]), Noun = T ),
    (   catch(le_i18n:indefinite_isa_words(Noun, Words), _, fail) -> true ; Words = [is, a] ),
    atomic_list_concat(Words, ' ', IsA),
    format(atom(Text), '~w ~w ~w', [XT, IsA, TT]).

%   The words of a sentence LE could not read (an unknown_template of the
%   source), written back as they were.
tokens_text(Tokens, T) :-
    findall(W, ( member(Tk, Tokens), token_word(Tk, W) ), Ws),
    atomic_list_concat(Ws, ' ', T0),
    tidy_punctuation(T0, T).

token_word(word(W, _), W) :- !.
token_word(word(W), W) :- !.
token_word(number(N, _), N) :- !.
token_word(punct(P, _), P) :- !.
token_word(punctuation(P, _), P) :- !.
token_word(string(S, _), T) :- !, render_string(S, T).
token_word(quoteString(S, _), T) :- !, render_string(S, T).
token_word(doubleQuoteString(S, _), T) :- !, render_string(S, T).
token_word(date(D, _), T) :- !, render_constant(D, T).
token_word(var(Ws, _), T) :- !, atomic_list_concat(Ws, ' ', W), format(atom(T), '*~w*', [W]).
token_word(expr(E), T) :- !, tokens_text(E, T0), format(atom(T), '(~w)', [T0]).
token_word(list(L, _), T) :- !, maplist(tokens_text, L, Ts), atomic_list_concat(Ts, ', ', In), format(atom(T), '[~w]', [In]).
token_word(indent(_, _), _) :- !, fail.
token_word(line_comment(_, _), _) :- !, fail.
token_word(multi_comment(_, _), _) :- !, fail.
token_word(T, W) :- format(atom(W), '~w', [T]).

%   The argument variables of a template's word list, in order of first
%   appearance (which is the order of its functor's arguments).
template_fa_vars(WV, Vars) :- include(var, WV, Vs0), list_to_set_eq(Vs0, Vars).

render_wv(Ctx, St, WV, T) :-
    maplist(wv_text(Ctx, St), WV, Ts),
    exclude(==(''), Ts, Ts1),
    atomic_list_concat(Ts1, ' ', T0),
    tidy_punctuation(T0, T).

%   In a language whose articles show the case of a noun (German,
%   writer_words.csv `slot_articles`), a variable is written with the
%   article and the noun of the template's own place: "gilt für *einen
%   Fall*" gives "gilt für einen Fall", then "gilt für den Fall"; "*eines
%   Falls*" gives "des Falls". Only where the place's noun names the
%   variable's type (the reader's noun endings tell Fall and Falls apart);
%   else the article of the type, as before.
slot_phrases(Text0, N, Phrases) :-
    writer_word(slot_articles, SA), SA \== '',
    to_text(Text0, Text),
    atomic_list_concat(Parts, '*', Text),
    findall(P, ( nth0(I, Parts, P0), I mod 2 =:= 1, normalize_space(atom(P), P0) ), Phrases),
    length(Phrases, N).

slot_arg_marker(A, Phrase, '$arg'(A, Phrase)).

slot_var_text(St, V, Phrase, Text) :-
    St = st(Mode, Names, M, _), Mode \== query,
    name_info(Names, V, ni(_Type, Name, Id)), Id == none,
    atomic_list_concat([Art|NounWs], ' ', Phrase), NounWs \== [],
    atomic_list_concat(NounWs, ' ', Noun),
    writer_word(slot_articles, SA), atomic_list_concat(Pairs, '|', SA),
    member(Pair, Pairs), atomic_list_concat([Art, Def], '=', Pair), !,
    same_noun(Name, Noun),
    arg(1, M, Mentioned),
    (   memberchk_eq(V, Mentioned) -> format(atom(Text), '~w ~w', [Def, Noun])
    ;   setarg(1, M, [V|Mentioned]), format(atom(Text), '~w ~w', [Art, Noun])
    ).

%   A name in a place of the genitive ("Alter *eines Falls*"): "von Fall 1",
%   which the reader reads as the name (genitive_preposition).
genitive_name(A, Phrase, Ctx, St, T) :-
    atom(A), \+ number(A),
    sub_atom(Phrase, 0, _, _, 'eines '),
    le_i18n:le_active_language(Lang),
    catch(le_i18n:language_param(Lang, genitive_preposition, GP), _, fail),
    ( is_list(GP) -> GP = [Von|_] ; atomic_list_concat([Von|_], '|', GP) ),
    arg_text(Ctx, St, A, AT),
    format(atom(T), '~w ~w', [Von, AT]).

%   Fall and Falls, Kunde and Kunden: one noun (the language's noun endings).
same_noun(Name, Noun) :-
    format(atom(A), '~w', [Name]), format(atom(B), '~w', [Noun]),
    (   A == B -> true
    ;   le_i18n:le_active_language(Lang),
        catch(le_i18n:language_param(Lang, noun_endings, Es0), _, fail),
        ( is_list(Es0) -> Es = Es0 ; atomic_list_concat(Es, '|', Es0) ),
        (   member(E, Es), atom_concat(A, E, B) -> true
        ;   member(E, Es), atom_concat(B, E, A)
        )
    ).

%   In a condition, a language whose verb goes to the end of a clause after
%   `wenn`, `und`, `dass` (German, word_order verb_moves) has its finite
%   verb written last: "wenn Antragsteller volljährig für den Fall gilt",
%   which the reader reads back as the template (le_grammar,
%   verb_moved_tokens/3). The verb is the template's last word among
%   writer_words.csv `finite_verbs`; only while a condition is written
%   (le_writer_clause = sub).
verb_last(WV, WV1) :-
    nb_current(le_writer_clause, sub),
    writer_word(finite_verbs, FV), FV \== '',
    atomic_list_concat(Vs, '|', FV),
    findall(I, ( nth1(I, WV, W), atom(W), memberchk(W, Vs) ), Is), Is \== [],
    last(Is, I), length(WV, L), I < L,
    %  the reader puts a verb back only where it may stand: not after an
    %  article or a preposition ("Unterschrift liegt vor | gilt" stays)
    (   I > 1, nth1(I, WV, _), I0 is I - 1, nth1(I0, WV, Prev), atom(Prev)
    ->  \+ le_grammar:noun_phrase_opener(word(Prev))
    ;   true
    ),
    nth1(I, WV, Verb, Rest),
    append(Rest, [Verb], WV1), !.
verb_last(WV, WV).

%   (a query is a main clause: its verb stays where the template has it)
sub_clause(St, Goal) :- St = st(query, _, _, _), !, call(Goal).
sub_clause(_, Goal) :-
    (   nb_current(le_writer_clause, Old) -> true ; Old = main ),
    b_setval(le_writer_clause, sub),
    call(Goal),
    b_setval(le_writer_clause, Old).

%   A template's argument places are bound to '$arg'(Value) before its words
%   are written, so a value is never mistaken for one of the words.
arg_marker(A, '$arg'(A)).

wv_text(Ctx, St, X, T) :- nonvar(X), X = '$arg'(A), !, arg_text(Ctx, St, A, T).
wv_text(Ctx, St, X, T) :- nonvar(X), X = '$arg'(A, Phrase), !,
    (   var(A), slot_var_text(St, A, Phrase, T0) -> T = T0
    ;   genitive_name(A, Phrase, Ctx, St, T0) -> T = T0
    ;   arg_text(Ctx, St, A, T)
    ).
wv_text(Ctx, St, X, T) :- var(X), !, arg_text(Ctx, St, X, T).
wv_text(Ctx, St, X, T) :- \+ atomic(X), !, arg_text(Ctx, St, X, T).
wv_text(_, _, W, T) :- ( string(W) -> render_string(W, T) ; format(atom(T), '~w', [W]) ).

%   "a place , a date" -> "a place, a date"; never inside a quoted text,
%   which keeps its own spaces ("at national level, , for").
tidy_punctuation(T0, T) :-
    (   sub_atom(T0, _, _, _, '"')
    ->  atom_codes(T0, Cs), tidy_codes(Cs, out, Ds), atom_codes(T, Ds)
    ;   atomic_list_concat(Parts, ' ,', T0), atomic_list_concat(Parts, ',', T)
    ).

tidy_codes([], _, []).
tidy_codes([0'\\, 0'"|Cs], in, [0'\\, 0'"|Ds]) :- !, tidy_codes(Cs, in, Ds).
tidy_codes([0'"|Cs], S, [0'"|Ds]) :- !, ( S == out -> S1 = in ; S1 = out ), tidy_codes(Cs, S1, Ds).
tidy_codes([0' , 0',|Cs], out, Ds) :- !, tidy_codes([0',|Cs], out, Ds).
tidy_codes([C|Cs], S, [C|Ds]) :- tidy_codes(Cs, S, Ds).

%   A template argument: a variable, a constant, or an embedded sentence (the
%   argument of a meta template such as `*a person* says that *a sentence*`).
arg_text(Ctx, St, X, T) :- var(X), !, var_text(Ctx, St, X, T).
arg_text(_, _, '$global'(Name), Name) :- !.
arg_text(Ctx, St, X, T) :- nonvar(X), X = '$function'(_, _), !, function_text(Ctx, St, X, T).
arg_text(Ctx, St, X, T) :-
    compound(X), \+ is_list(X), \+ X = date(_, _, _), \+ arith_expr(X), \+ X = '$VAR'(_), !,
    goal_text(Ctx, St, X, T).
%   A list with a variable in it, or the phrase of a function or a constant
%   (compact_functions/4, name_globals/3): its elements one by one.
arg_text(Ctx, St, X, T) :- is_list(X), ( \+ ground(X) ; member(E, X), written_marker(E) ), !,
    maplist(arg_text(Ctx, St), X, Ts), atomic_list_concat(Ts, ', ', In),
    format(atom(T), '[~w]', [In]).
arg_text(Ctx, St, X, T) :- arith_expr(X), !, expr_text(Ctx, St, X, T).
arg_text(Ctx, St, X, T) :-                  % an embedded sentence with no places
    atom(X), Ctx = ctx(Dicts, _, _), lookup_td_for(Dicts, X, _), !,
    render_literal(Ctx, St, X, T).
arg_text(_, _, X, T) :- render_constant(X, T).

written_marker(E) :- nonvar(E), ( E = '$function'(_, _) ; E = '$global'(_) ), !.

%   An arithmetic operand: variables as their ids.
expr_text(Ctx, St, X, T) :- var(X), !,
    St = st(_, Names, _, _),
    (   name_info(Names, X, ni(_, _, Id)), Id \== none
    ->  var_text(Ctx, St, X, T0),
        ( T0 == Id -> T = Id ; T = T0 )
    ;   var_text(Ctx, St, X, T)
    ).
expr_text(_, _, X, T) :- number(X), !, render_number(X, T).
expr_text(Ctx, St, X, T) :-
    compound(X), X =.. [Op, A, B], memberchk(Op, [+, -, *, /, //, mod]), !,
    operand_text(Ctx, St, Op, left, A, AT), operand_text(Ctx, St, Op, right, B, BT),
    format(atom(T), '~w ~w ~w', [AT, Op, BT]).
expr_text(Ctx, St, X, T) :-
    compound(X), X =.. [Fn, A], memberchk(Fn, [ceiling, floor, round, truncate, integer, abs, sign, sqrt]), !,
    expr_text(Ctx, St, A, AT),
    format(atom(T), '~w(~w)', [Fn, AT]).
expr_text(Ctx, St, X, T) :-
    compound(X), X =.. [Fn, A, B], memberchk(Fn, [min, max]), !,
    expr_text(Ctx, St, A, AT), expr_text(Ctx, St, B, BT),
    format(atom(T), '~w(~w, ~w)', [Fn, AT, BT]).
expr_text(Ctx, St, -(A), T) :- !, expr_text(Ctx, St, 0 - A, T).
%   An arithmetic function LE has no form for (min and max included: they are
%   conditions in LE, which simplify_body/2 writes them as). arg_text/4 would
%   hand it straight back here, so say so instead of looping.
expr_text(_, _, X, _) :- arith_expr(X), !,
    functor(X, F, N),
    format(string(Msg), "Logical English has no arithmetic form for ~w/~w", [F, N]),
    throw(le_writer_error(Msg)).
expr_text(Ctx, St, X, T) :- arg_text(Ctx, St, X, T).

%   Parentheses where precedence (or the non-associativity of - and /) needs
%   them.
operand_text(Ctx, St, Op, Side, X, T) :-
    expr_text(Ctx, St, X, T0),
    (   compound(X), X =.. [SubOp, _, _], memberchk(SubOp, [+, -, *, /, //, mod]),
        needs_parens(Op, SubOp, Side)
    ->  format(atom(T), '(~w)', [T0])
    ;   T = T0
    ).

prec(+, 1). prec(-, 1). prec(*, 2). prec(/, 2). prec(//, 2). prec(mod, 2).
needs_parens(Op, Sub, _) :- prec(Op, P), prec(Sub, PS), PS < P, !.
needs_parens(Op, Sub, right) :- prec(Op, P), prec(Sub, P), !.

		 /*******************************
		 *          CONSTANTS           *
		 *******************************/

%!  render_constant(+Value, -Text) is det.
%
%   A value as LE reads it back: numbers and dates as themselves, strings
%   in double quotes, lists in brackets, and atoms bare — unless LE would
%   read the bare atom as something else (a variable, a number, a
%   connective), in which case it is quoted, and a translator that cares
%   about the difference between an atom and a string is told.
render_constant(X, T) :- number(X), !, render_number(X, T).
render_constant(date(Y, M, D), T) :- integer(Y), Y >= 0, !,
    format(atom(T), '~|~`0t~d~4+-~|~`0t~d~2+-~|~`0t~d~2+', [Y, M, D]).
%   A year before year 0 is no date LE reads (`-999999999-12-31` is a
%   subtraction): written as the text FEEL writes for it.
render_constant(date(Y, M, D), T) :- integer(Y), !,
    format(string(S), '~d-~|~`0t~d~2+-~|~`0t~d~2+', [Y, M, D]),
    render_string(S, T).
%   In an expected answer, text is written bare: LE shows a string (or a
%   constant it had to quote) in its answers as its words.
render_constant(X, T) :-
    nb_current(le_writer_answer, true),
    ( string(X) ; atom(X), \+ bare_atom_ok(X) ), !,
    format(atom(T), '~w', [X]).
render_constant(X, T) :- string(X), !, render_string(X, T).
render_constant(X, T) :- is_list(X), !,
    maplist(list_element_text, X, Ts),
    %  as it is read, and as LE writes one in its answers
    %  (le_kbs:render_list_value/3: `[bob, carol]`)
    atomic_list_concat(Ts, ', ', In),
    format(atom(T), '[~w]', [In]).
render_constant(X, T) :- atom(X), !,
    (   bare_atom_ok(X) -> T = X
    ;   note(info, quoted_constant, "the constant '~w' is written in quotes"-[X]),
        render_string(X, T)
    ).
render_constant('$VAR'(N), T) :- !, format(atom(T), '~w', [N]).
render_constant(X, T) :- format(atom(T), '~q', [X]).

%   Inside a list, a connective word does not split the element
%   ([fish fillets, prepared or preserved fish]).
list_element_text(X, T) :-
    (   atom(X), X \== '', atomic_list_concat(Ws, ' ', X), \+ member('', Ws),
        atom_codes(X, Cs), \+ ( member(C, Cs), bad_char(C) ),
        \+ catch(atom_number(X, _), _, fail),
        Ws = [W1|_], \+ le_i18n:class_member(article_narrow, W1)
    ->  T = X
    ;   render_constant(X, T)
    ).

render_number(X, T) :- integer(X), !, format(atom(T), '~d', [X]).
%   In an expected answer a number is written as the engine prints the answer
%   it computes (`7.0e+04`), which is what the test runner compares.
render_number(X, T) :- float(X), nb_current(le_writer_answer, true),
    catch(le_kbs:canonical_string(X, S), _, fail), !,
    atom_string(T, S).
render_number(X, T) :- float(X), !,
    (   X =:= float_integer_part(X), abs(X) < 1.0e15
    ->  format(atom(T0), '~1f', [X])
    ;   format(atom(T1), '~w', [X]), \+ sub_atom(T1, _, _, _, e)
    ->  T0 = T1     % the shortest digits that read back as X (2256.46, not 2256.460000000000036)
    ;   format(atom(T1), '~15f', [X]), strip_zeros(T1, T0)
    ),
    localized_decimal(T0, T).
render_number(X, T) :- rational(X), !, F is float(X), render_number(F, T).

%   A comma-decimal language (languages.csv) writes 1,5 for 1.5.
localized_decimal(T0, T) :-
    le_i18n:le_active_language(Lang),
    (   catch(le_i18n:language_param(Lang, decimal_sep, Dec), _, fail),
        Dec \== '.', Dec \== "."
    ->  atomic_list_concat(Parts, '.', T0), atomic_list_concat(Parts, Dec, T)
    ;   T = T0
    ).

strip_zeros(T0, T) :-
    atom_codes(T0, Cs), reverse(Cs, R0),
    drop_zeros(R0, R1), reverse(R1, Cs1), atom_codes(T, Cs1).
drop_zeros([0'0|T], R) :- !, drop_zeros(T, R).
drop_zeros([0'.|T], [0'0, 0'.|T]) :- !.
drop_zeros(L, L).

%   A quotation mark inside the text is written \" (the tokenizer reads it
%   back as the mark itself). Before 26 November 2026 the writer wrote ” in
%   its place, so a legal text with a quotation came back changed.
render_string(S, T) :-
    format(atom(A), '~w', [S]),
    (   sub_atom(A, _, _, _, '"')
    ->  atomic_list_concat(Parts, '"', A), atomic_list_concat(Parts, '\\"', A1),
        format(atom(T), '"~w"', [A1])
    ;   format(atom(T), '"~w"', [A])
    ).

%   An atom LE reads back as the same atom.
bare_atom_ok(A) :-
    A \== '',
    atom_codes(A, Cs),
    \+ ( member(C, Cs), bad_char(C) ),
    atomic_list_concat(Ws, ' ', A),
    \+ member('', Ws),
    Ws = [W1|_],
    %  An indefinite phrase introduces a variable; a definite one (`the UK`)
    %  is a constant, as it was in the source.
    \+ ( Ws = [_, _|_], le_i18n:class_member(article_narrow, W1),
         \+ le_i18n:class_member(definite_article, W1) ),
    \+ ( Ws = [_, _|_], ( le_i18n:class_member(which, W1) ; le_i18n:class_member(each, W1) ) ),
    %  In a fact a connective inside a multi-word constant stays in it (the
    %  template is matched around it); in a rule it would split the line.
    \+ ( member(W, Ws), reserved_in_value(W), \+ ( in_scenario, Ws = [_, _|_], W \== W1 ) ),
    \+ catch(atom_number(A, _), _, fail),
    \+ ( Ws = [One], le_grammar:is_id(One), \+ in_scenario ),
    \+ sub_atom(A, 0, 1, _, '_').

bad_char(C) :- memberchk(C, `,.;:"'|[]()*%#{}\n\t=<>+/`).

%   In a scenario a bare id-like word (Bob, UK) is read as a constant; in a
%   rule it would be a variable.
in_scenario :- nb_current(le_writer_mode, Mode), memberchk(Mode, [scenario, fact]).

reserved_in_value(W) :-
    (   le_i18n:class_member(reserved, W)
    ;   memberchk(W, [if, and, or, unless, otherwise, either, not, that, expects])
    ), !.

		 /*******************************
		 *         PROVENANCE           *
		 *******************************/

%   Provenance in the IR is a list of according_to(Source),
%   as_stated_in(Document), at(Locator), confer(Quote), because(Reason).
provenance_parts(P, P) :- is_list(P), !.
provenance_parts(P, [P]).

trailer_text(Parts, T) :-
    findall(X, trailer_part(Parts, X), Xs),
    atomic_list_concat(Xs, ', ', T).

trailer_part(Parts, T) :- memberchk(according_to(S), Parts), render_constant(S, ST), kw(according_to, K), format(atom(T), '~w ~w', [K, ST]).
trailer_part(Parts, T) :-
    memberchk(as_stated_in(D), Parts), document_text(D, DT), kw(as_stated_in, K),
    (   memberchk(at(L), Parts)
    ->  locator_text(L, LT), kw(at_locator, AtK), format(atom(T), '~w ~w ~w ~w', [K, DT, AtK, LT])
    ;   format(atom(T), '~w ~w', [K, DT])
    ).
trailer_part(Parts, T) :- memberchk(confer(Q), Parts), render_string(Q, QT), kw(confer, K), format(atom(T), '~w ~w', [K, QT]).
trailer_part(Parts, T) :- memberchk(because(R), Parts), render_string(R, RT), kw(because, K), format(atom(T), '~w ~w', [K, RT]).

rule_provenance_text(Parts, T) :-
    (   memberchk(as_stated_in(D), Parts) -> true ; memberchk(document(D), Parts) ),
    !,
    document_text(D, DT),
    (   memberchk(at(L), Parts)
    ->  locator_text(L, LT), kw(at_locator, AtK), format(atom(T0), '~w ~w ~w', [DT, AtK, LT])
    ;   T0 = DT
    ),
    (   memberchk(confer(Q), Parts)
    ->  render_string(Q, QT), kw(confer, K),
        format(atom(T1a), '~w,~n        ~w ~w', [T0, K, QT])
    ;   T1a = T0
    ),
    %  whose reading it is (Rune's industry readings: review 4, R1)
    (   memberchk(according_to(S), Parts)
    ->  render_constant(S, ST), kw(according_to, AK),
        format(atom(T1), '~w,~n        ~w ~w', [T1a, AK, ST])
    ;   T1 = T1a
    ),
    %  the reason (a source's paraphrase: review 1, L2)
    (   memberchk(because(R), Parts)
    ->  render_string(R, RT), kw(because, BK),
        format(atom(T), '~w,~n        ~w ~w', [T1, BK, RT])
    ;   T = T1
    ).
rule_provenance_text(Parts, T) :-
    trailer_text(Parts, T).

%   A document: a constant, or a quoted address/file name when its name
%   would not read back as one.
document_text(D, T) :-
    (   atom(D), bare_atom_ok(D) -> T = D
    ;   render_string(D, T)
    ).

locator_code(C, D) :- ( bad_char(C) -> D = 0'  ; D = C ).

%   A locator is plain words: brackets, dots and the like would end the
%   sentence or open a list, so they become spaces.
%   A locator with punctuation of its own ("Article 12(2), point (b)") is
%   written in quotes, which the reader takes off again (le_provenance's
%   at_locator_text/2); until December 2026 its punctuation became spaces,
%   and the locator read back was another one.
locator_text(L, T) :-
    format(atom(A), '~w', [L]),
    atom_codes(A, Cs),
    (   member(C, Cs), bad_char(C), \+ memberchk(C, `"\n\t`)
    ->  normalize_space(atom(A1), A),
        render_string(A1, T)
    ;   maplist(locator_code, Cs, Ds),
        atom_codes(A1, Ds),
        normalize_space(atom(T), A1)
    ).

		 /*******************************
		 *          SCENARIOS           *
		 *******************************/

write_scenarios(Ctx, Items) :-
    forall(member(scenario(Name, Lines, Opts), Items),
           write_scenario(Ctx, Name, Lines, Opts)).

write_scenario(Ctx, Name, Lines, Opts) :-
    forall(member(comment(C), Opts), write_comment_block(0, C)),
    kw(scenario, S), kw(marker_is, Is),
    (   option(as_stated_in(D), Opts)
    ->  document_text(D, DT), kw(as_stated_in, K),
        (   option(at(Loc), Opts)
        ->  locator_text(Loc, LT), kw(at_locator, AtK),
            format("~w ~w ~w, ~w ~w ~w ~w:~n", [S, Name, Is, K, DT, AtK, LT])
        ;   format("~w ~w ~w, ~w ~w:~n", [S, Name, Is, K, DT])
        )
    ;   format("~w ~w ~w:~n", [S, Name, Is])
    ),
    forall(member(L, Lines), write_scenario_line(Ctx, L)),
    nl.

write_scenario_line(Ctx, L) :-
    setup_call_cleanup(b_setval(le_writer_mode, scenario),
                       scenario_line(Ctx, L),
                       b_setval(le_writer_mode, none)).

scenario_line(Ctx, fact(F)) :- !, scenario_line(Ctx, fact(F, [])).
scenario_line(Ctx, fact(F, Prov)) :- !,
    scenario_literal_text(Ctx, F, T),
    (   Prov \== [], provenance_parts(Prov, Parts), Parts \== []
    ->  trailer_text(Parts, TT), format("    ~w, ~w.~n", [T, TT])
    ;   format("    ~w.~n", [T])
    ).
scenario_line(Ctx, not(F)) :- !,      % `it is not the case that …` (B8)
    scenario_line(Ctx, not(F, [])).
scenario_line(Ctx, not(F, Prov)) :- !,
    scenario_literal_text(Ctx, F, T),
    kw(not_the_case, Not),
    (   Prov \== [], provenance_parts(Prov, Parts), Parts \== []
    ->  trailer_text(Parts, TT), format("    ~w ~w, ~w.~n", [Not, T, TT])
    ;   format("    ~w ~w.~n", [Not, T])
    ).
scenario_line(Ctx, unknown(F)) :- !,
    scenario_literal_text(Ctx, F, T),
    kw(it_is, ItIs), kw(whether, Wh),
    format("    ~w unknown ~w ~w.~n", [ItIs, Wh, T]).
scenario_line(Ctx, expects(Q, Answers)) :- !,
    scenario_line(Ctx, expects(Q, Answers, [])).
scenario_line(Ctx, expects(Q, Answers, Unknowns)) :- !,
    maplist(answer_text(Ctx), Answers, ATs),
    kw(expects, E), kw(answers, A),
    atomic_list_concat(ATs, ', ', AList),
    (   Unknowns == []
    ->  format("    ~w ~w ~w [~w].~n", [Q, E, A, AList])
    ;   Unknowns == any                 % the answers, whatever they rest on
    ->  kw(and_any_unknowns, AAU),
        format("    ~w ~w ~w [~w] ~w.~n", [Q, E, A, AList, AAU])
    ;   maplist(answer_text(Ctx), Unknowns, UTs), atomic_list_concat(UTs, ', ', UList),
        kw(and_unknowns, AU),
        format("    ~w ~w ~w [~w] ~w [~w].~n", [Q, E, A, AList, AU, UList])
    ).
scenario_line(Ctx, expects_changes(Q, Sets)) :- !,
    maplist(change_set_text(Ctx), Sets, STs),
    atomic_list_concat(STs, ', ', SList),
    kw(expects, E), kw(changes, C),
    format("    ~w ~w ~w [~w].~n", [Q, E, C, SList]).
%   A decision table of this scenario, written where its facts are.
scenario_line(Ctx, table(Name, Opts, Columns, Rows)) :- !,
    write_table(Ctx, 4, Name, Opts, Columns, Rows).
scenario_line(_, comment(C)) :- !, write_comment_block(4, C).
scenario_line(_, raw(T)) :- !, format("    ~w~n", [T]).
scenario_line(Ctx, pending(Why, Line)) :- !,
    %  An expectation that cannot hold yet (it waits for a residue block to be
    %  translated, or the translation departs from the source in a documented
    %  way): written as a comment, ready to be restored, and counted in the
    %  ledger.
    format(string(Why0), "~w", [Why]), normalize_space(string(Why1), Why0),   % one line
    writer_word(pending_comment, PW),
    format("    % ~w — ~w:~n", [PW, Why1]),
    with_output_to(string(S), scenario_line(Ctx, Line)),
    split_string(S, "\n", "", Ls),
    forall(( member(L0, Ls), normalize_space(string(L), L0), L \== "" ),
           format("    % ~w~n", [L])).
scenario_line(Ctx, rule(H, B)) :- !,
    %  A rule stated in a scenario, written as in the knowledge base, one
    %  level in.
    b_setval(le_writer_mode, none),
    with_output_to(string(S), write_rule(Ctx, H, B, [])),
    split_string(S, "\n", "", Ls),
    forall(( member(L, Ls), L \== "" ), format("    ~w~n", [L])).
scenario_line(Ctx, F) :- scenario_line(Ctx, fact(F, [])).

change_set_text(Ctx, Set, ST) :-
    maplist(change_text(Ctx), Set, CTs), atomic_list_concat(CTs, ', ', In),
    format(atom(ST), '[~w]', [In]).

scenario_literal_text(Ctx, F, T) :-
    copy_term(F, F1),
    clause_naming(Ctx, scenario, F1, true, St),
    render_head(Ctx, St, F1, T).

%   An expected answer: a string as given, or a ground literal rendered.
answer_text(_, A, T) :- string(A), !, render_string(A, T).
%   The answer to a query of several sentences: each, joined by `and`, as
%   the answer is shown (a twin asks a value of the period the case is
%   about: `the calculation period is 2014 and the rfr ... for 2014 is ...`).
answer_text(Ctx, A, T) :-
    setup_call_cleanup(b_setval(le_writer_answer, true),
                       answer_sentences(Ctx, A, T0),
                       b_setval(le_writer_answer, false)),
    render_string(T0, T).

answer_sentences(Ctx, and(A, B), T) :- !,
    answer_sentences(Ctx, A, TA), answer_sentences(Ctx, B, TB),
    kw(and, K), format(atom(T), '~w ~w ~w', [TA, K, TB]).
answer_sentences(Ctx, A, T) :-
    scenario_literal_text(Ctx, A, T).

change_text(_, C, T) :- string(C), !, render_string(C, T).
change_text(Ctx, add(F), T) :- !, scenario_literal_text(Ctx, F, T0), format(atom(T1), 'add: ~w', [T0]), render_string(T1, T).
change_text(Ctx, remove(F), T) :- !, scenario_literal_text(Ctx, F, T0), format(atom(T1), 'remove: ~w', [T0]), render_string(T1, T).

%!  render_ground_literal(+Dicts, +Literal, -Text) is det.
%
%   A ground literal as its sentence — what an expected answer compares
%   with. Dicts is ir_dicts/2's.
render_ground_literal(Dicts, Lit, Text) :-
    Ctx = ctx(Dicts, false, prolog),
    setup_call_cleanup(asserta(issue_sink([]), Ref),
                       scenario_literal_text(Ctx, Lit, T),
                       erase(Ref)),
    atom_string(T, Text).

		 /*******************************
		 *           QUERIES            *
		 *******************************/

write_queries(Ctx, Items) :-
    forall(member(query(Name, Body), Items),
           write_query(Ctx, Name, Body)).

write_query(Ctx, Name, Body0) :-
    kw(query, Q), kw(marker_is, Is),
    format("~w ~w ~w:~n", [Q, Name, Is]),
    (   (   Body0 = flip(Goal0) -> OpenKey = flip_query
        ;   Body0 = cases(Goal0, any) -> OpenKey = case_exists_query
        ;   Body0 = cases(Goal0, _) -> OpenKey = cases_query
        )
    ->  strip_at(Goal0, Goal1), simplify_body(Goal1, Goal), copy_term(Goal, G),
        clause_naming(Ctx, query, true, G, St),
        kw(OpenKey, FQ),
        format("    ~w~n", [FQ]),
        body_nodes(Ctx, St, G, Nodes),
        write_nodes(Nodes, 8, last)
    ;   strip_at(Body0, Body1), simplify_body(Body1, Body), copy_term(Body, B),
        clause_naming(Ctx, query, true, B, St),
        body_nodes(Ctx, St, B, Nodes),
        write_nodes(Nodes, 4, last)
    ),
    nl.

write_views(Items) :-
    forall(member(view(Name, Sentences), Items),
           ( kw(view_open, VO), kw(marker_is, Is),
             format("~w ~w ~w:~n", [VO, Name, Is]),
             forall(member(S, Sentences), format("    ~w~n", [S])),
             nl )).

		 /*******************************
		 *              LPS             *
		 *******************************/

%   An LPS internal term, written by le_lps_write.pl over a scratch module
%   holding the IR's templates.
write_lps_term(ctx(Dicts, _, _), Term) :-
    ensure_lps_writer,
    lps_scratch_module(Dicts, M),
    (   catch(le_lps_write:le_lps_sentence(M, Term, S), E,
              ( print_message(error, E), fail ))
    ->  format("~w", [S])
    ;   format(atom(T), '~q', [Term]),
        note(error, lps_not_written, "an LPS term could not be written: ~w"-[T])
    ).

%   le_lps_write.pl is loaded on first use: it loads the LPS emitter and the
%   knowledge-base loader, which a Prolog-target writer never needs.
ensure_lps_writer :-
    (   current_predicate(le_lps_write:le_lps_sentence/3)
    ->  true
    ;   writer_dir(Dir),
        atomic_list_concat([Dir, '/le_lps_write'], F),
        use_module(F)
    ).

lps_scratch_module(Dicts, M) :-
    variant_sha1(Dicts, H), atom_concat(le_writer_lps_, H, M),
    (   current_predicate(M:le_dict/1) -> true
    ;   dynamic(M:le_dict/1), dynamic(M:le_lps_functor/2), dynamic(M:le_lps_role/2),
        forall(member(td(F0, N, WV, NTs, Kind, Adds, _), Dicts),
               ( td_key(td(F0, N, WV, NTs, Kind, _, _), F, N),
                 le_grammar:wv_functor(WV, Derived),
                 length(Args, N), copy_term(WV-NTs, WV1-NTs1),
                 template_fa_vars(WV1, Args),
                 findall(G, member(defines_global(G), Adds), Globals),
                 assertz(M:le_dict(dict([Derived|Args], NTs1, WV1, Globals, _, _, _))),
                 ( Derived == F -> true ; assertz(M:le_lps_functor(Derived/N, F)) ),
                 ( memberchk(Kind, [template, opposite, constant]) -> true ; assertz(M:le_lps_role(F/N, Kind)) ) ))
    ).

		 /*******************************
		 *          KEYWORDS            *
		 *******************************/

%   The main spelling of a keyword in the active language.
kw(Key, Text) :-
    (   catch(le_i18n:kw_main_words(Key, Words), _, fail), Words \== []
    ->  atomic_list_concat(Words, ' ', Text)
    ;   kw_default(Key, Text) -> true
    ;   Text = Key
    ).

kw_default(and, and).
kw_default(or, or).
kw_default(otherwise, otherwise).
kw_default(it_is, 'it is').
kw_default(whether, whether).

		 /*******************************
		 *   A LOADED KB, BACK TO LE    *
		 *******************************/

%!  le_write_kb(+KB, -Text) is det.
%
%   A loaded knowledge base module, written back as Logical English through
%   the Migration IR — the writer's own round-trip test bed.
le_write_kb(KB, Text) :-
    kb_to_ir(KB, IR),
    le_write(IR, Text).

%!  kb_to_ir(+KB, -IR) is det.
%
%   The Migration IR of a loaded knowledge base: its own templates, rules,
%   facts, tables, scenarios and queries (not those of included resources;
%   not its views).
kb_to_ir(KB, IR) :-
    kb_to_ir(KB, [], IR).

%!  kb_to_ir(+KB, +Options, -IR) is det.
%
%   As kb_to_ir/2. With text(Doc) in Options (the program's own text, as an
%   exporter's Options carry it) every rule, fact and constraint also has
%   source(Line, Start, End) among its options: the line of Doc it starts on
%   and its character offsets, for an exporter that writes where each part
%   of its output came from (le_import.pl, "Provenance"). Without it the IR
%   is exactly kb_to_ir/2's, so that nothing that compares IRs sees a change.
:- thread_local ir_source_text/1.

kb_to_ir(KB, Options, IR) :-
    (   memberchk(text(Doc0), Options), ( string(Doc0) ; atom(Doc0) )
    ->  atom_string(Doc0, Doc),
        setup_call_cleanup(asserta(ir_source_text(Doc), Ref),
                           kb_to_ir_(KB, IR),
                           erase(Ref))
    ;   kb_to_ir_(KB, IR)
    ).

kb_to_ir_(KB, program(Header, Items)) :-
    %  the program's own name, not the name of a library it includes
    (   catch(le_kbs:program_kb_name(KB, Name0), _, fail) -> Name = Name0
    ;   catch(KB:le_kb(Name0), _, fail) -> Name = Name0
    ;   Name = program
    ),
    ( catch(KB:le_target_language(T), _, fail) -> Target = T ; Target = prolog ),
    (   current_predicate(KB:le_provenance_required/0), KB:le_provenance_required
    ->  PR = [provenance_required] ; PR = [] ),
    ( catch(KB:le_lang(L), _, fail) -> Lang = [language(L)] ; Lang = [] ),
    %  the program's own `includes these resources:`, not those of a library
    %  it includes (whose ranges are in the library's own file)
    findall(R, ( current_predicate(KB:le_included_resource/3), KB:le_included_resource(R, RS, _),
                 own_range(RS) ), Rs0),
    list_to_set(Rs0, Rs),
    ( Rs == [] -> Inc = [] ; Inc = [includes(Rs)] ),
    findall(R, ( current_predicate(KB:le_included_scenarios/3), KB:le_included_scenarios(R, _, _) ), Ss0),
    list_to_set(Ss0, Ss),
    ( Ss == [] -> IncS = [] ; IncS = [scenarios(Ss)] ),
    %  the services it includes (`includes these services:`, B7)
    findall(service(SN, SA, SK), ( current_predicate(KB:le_service/3), KB:le_service(SN, SA, SK) ), Svs0),
    list_to_set(Svs0, Svs),
    ( Svs == [] -> IncSv = [] ; IncSv = [services(Svs)] ),
    %  `extends` and the facts background (B7)
    findall(B, ( current_predicate(KB:le_kb_extends/3), KB:le_kb_extends(_, Bs0, _), member(B, Bs0) ), Ext0),
    list_to_set(Ext0, Ext1),
    ( Ext1 == [] -> Ext = [] ; Ext = [extends(Ext1)] ),
    findall(R, ( current_predicate(KB:le_facts_background/4), KB:le_facts_background(R, _, _, _) ), FB0),
    list_to_set(FB0, FB1),
    ( FB1 == [] -> FB = [] ; FB = [facts_background(FB1)] ),
    append([[kb(Name), target(Target)], Lang, PR, Ext, Inc, IncS, FB, IncSv], Header),
    kb_templates(KB, Templates),
    kb_constants(KB, Constants),
    kb_tables(KB, Tables),
    kb_clauses(KB, Clauses),
    kb_scenarios(KB, Scenarios),
    kb_queries(KB, Queries),
    kb_views(KB, Views),
    append([Templates, Constants, Tables, Clauses, Scenarios, Queries, Views], Items).

%   The views (language.md §17.10), each sentence rebuilt from its words
%   (B7: until 13 December 2026 a program read back lost its views).
kb_views(KB, Items) :-
    findall(view(Name, Texts),
            ( current_predicate(KB:le_view_source/4), KB:le_view_source(Name, Sentences, S, _),
              own_range(S),
              findall(T, ( member(sentence(Toks, _, _), Sentences), view_sentence_text(Toks, T) ), Texts) ),
            Items0),
    list_to_set(Items0, Items).

view_sentence_text(Toks, Text) :-
    foldl(view_token, Toks, ''-none, Text0-_),
    atom_concat(Text0, '.', Text).

view_token(Tok, Acc0-Prev, Acc-Kind) :-
    (   Tok = word(W, _) -> format(atom(T), '~w', [W]), Kind = word
    ;   Tok = number(N, _) -> format(atom(T), '~w', [N]), Kind = word
    ;   Tok = doubleQuoteString(Q, _) -> format(atom(T), '"~w"', [Q]), Kind = word
    ;   Tok = punctuation(P, _) -> T = P, ( memberchk(P, [',', ':', ';', ')']) -> Kind = attach ; Kind = word )
    ;   format(atom(T), '~w', [Tok]), Kind = word
    ),
    (   Acc0 == '' -> Acc = T
    ;   Kind == attach -> atom_concat(Acc0, T, Acc)
    ;   Prev == open -> atom_concat(Acc0, T, Acc)
    ;   atomic_list_concat([Acc0, ' ', T], Acc)
    ),
    true.

%   The named constants (`the constants are:`), each with the value its fact
%   states; their templates and facts are the section's, not written again.
kb_constants(KB, Items) :-
    findall(Item,
            ( current_predicate(KB:le_constant/2), KB:le_constant(Name, F/1),
              G =.. [F, V], once(clause(KB:G, true)),
              (   current_predicate(KB:le_fact_provenance/4),
                  once(KB:le_fact_provenance(_, _, G, Prov)),
                  prov_ir(Prov, P), P \== []
              ->  Item = constant(F, Name, V, [provenance(P)])
              ;   Item = constant(F, Name, V)
              ) ),
            Items).

kb_constant_functor(KB, F/N) :-
    current_predicate(KB:le_constant/2), KB:le_constant(_, F/N).

own_range(Start) :- integer(Start), Start < 10000000.     % not in an included resource

kb_templates(KB, Items) :-
    findall(Start-Item,
            ( current_predicate(KB:le_dict/1),
              clause(KB:le_dict(D), true, Ref),
              D = dict([F|Args], NTs, WV, Globals, Opp, Prep, Unknown),
              \+ le_system_templates:le_system_template(dict([F|Args], _, _)),
              wv_derives(WV, F),                             % the main dict, not a synonym
              length(Args, NA), \+ kb_constant_functor(KB, F/NA),
              catch(KB:le_source_info(Ref, Start, _, template), _, fail),
              wv_template_text(WV, NTs, Text),
              length(Args, N),
              template_additions(KB, F, N, Args, Globals, Opp, Prep, Unknown, Adds),
              ( own_range(Start) -> Adds1 = Adds ; Adds1 = [included|Adds] ),
              %  a template declared in `the functions are:` is written back
              %  there, and its value may be written the compact way
              (   current_predicate(KB:le_function/1), KB:le_function(F/N)
              ->  Item = function(F, Text, Adds1)
              ;   Item = template(F, Text, Adds1)
              ) ),
            Pairs),
    keysort(Pairs, Sorted),
    %  A template with an opposite is two dicts from one declaration (one
    %  source range), the main one asserted first.
    first_per_key(Sorted, Items).

%   The functor LE derives from a template's words: its words and numbers,
%   joined with '_' (le_grammar:extract_functor/2), punctuation left out.
wv_derives(WV, F) :-
    include(functor_part, WV, Parts),
    Parts \== [],
    le_grammar:template_functor(Parts, F).

functor_part(X) :- atom(X), \+ le_grammar:is_punct(X).
functor_part(X) :- number(X).

first_per_key([], []).
first_per_key([K-V|Rest], [V|Vs]) :-
    exclude(same_key(K), Rest, Rest1),
    first_per_key(Rest1, Vs).

same_key(K, K2-_) :- K2 == K.

wv_template_text(WV, NTs, Text) :-
    maplist(wv_template_part(NTs), WV, Ts),
    atomic_list_concat(Ts, ' ', T0),
    tidy_punctuation(T0, Text).

wv_template_part(NTs, X, T) :-
    (   var(X)
    ->  ( member(K-Ty, NTs), K == X -> true ; Ty = thing ),
        slot_text(Ty, T)
    ;   string(X) -> format(atom(T), '"~w"', [X])
    ;   format(atom(T), '~w', [X])
    ).

slot_text(Type, T) :- article_for(Type, Type, Art), format(atom(T), '*~w ~w*', [Art, Type]).

template_additions(KB, F, N, Args, Globals, Opp, Prep, Unknown, Adds) :-
    findall(A,
            (   Unknown == scenario_element, A = undefined
            ;   Unknown == unknown, A = assumable
            ;   Unknown == judged, A = judged
            ;   Prep == prepositional, A = prepositional
            ;   member(G, Globals), atom(G), A = defines_global(G)
            ;   nonvar(Opp), opposite_dict_text(KB, Opp, Args, OT), A = opposite(OT)
            ;   synonym_text(KB, F, N, ST), A = synonym(ST)
            ;   current_predicate(KB:le_service_template/2), KB:le_service_template(F/N, S), A = via_service(S)
            ;   current_predicate(KB:le_memorable/2), KB:le_memorable(F, N), A = memorable
            ;   current_predicate(KB:le_one_value/2), KB:le_one_value(F, N), A = one_value
            ;   current_predicate(KB:le_lps_functor/2), KB:le_lps_functor(F/N, KA), A = known_as(KA)
            ;   current_predicate(KB:le_lps_default/2), KB:le_lps_default(F/N, DV), A = default(DV)
            ;   current_predicate(KB:le_chain/4), KB:le_chain(F, BF, _, _), N == 2,
                KB:le_dict(dict([BF|_], BNTs, BWV, _, _, _, _)), length(BWVArgs, 2),
                template_fa_vars(BWV, BWVArgs), once(wv_template_text(BWV, BNTs, BT)), A = chain_of(BT)
            ),
            Adds).

opposite_dict_text(KB, Opp, _Args, Text) :-
    functor(Opp, OF, ON),
    KB:le_dict(dict([OF|_], NTs, WV, _, _, _, _)),
    length(WVArgs, ON), template_fa_vars(WV, WVArgs), !,
    wv_template_text(WV, NTs, Text).

synonym_text(KB, F, N, Text) :-
    KB:le_dict(dict([F|Args], NTs, WV, _, _, _, _)),
    length(Args, N),
    \+ wv_derives(WV, F),
    wv_template_text(WV, NTs, Text).

%   The GLOBAL tables of the knowledge base. A table written among the facts
%   of a scenario belongs to that scenario, and is written there (kb_scenarios/2).
kb_tables(KB, Items) :-
    findall(Item,
            ( current_predicate(KB:le_table/6),
              KB:le_table(Key, _, _, _, _, _),
              \+ table_scenario(Key, _),
              kb_table_item(KB, Key, Item) ),
            Items).

kb_table_item(KB, Key, table(Name, [policy(P)|Opts], Columns, Rows)) :-
    KB:le_table(Key, Policy, _, Columns, _IdCol, Source),
    table_name(Key, Name),
    policy_key(P, PK), policy_word(PK, Policy),
    ( Source = csv(File) -> Load = [loaded_from(File)] ; Load = [] ),
    %  the table's own `with provenance …` (recorded as table_<name>)
    (   format(atom(TID), 'table_~w', [Name]),
        current_predicate(KB:le_rule_provenance/2),
        KB:le_rule_provenance(TID, Prov),
        prov_ir(Prov, PP), PP \== []
    ->  append(Load, [provenance(PP)], Opts)
    ;   Opts = Load
    ),
    findall(Row, ( current_predicate(KB:le_table_row/6),
                   KB:le_table_row(Key, _, RowId, Cells, _, _),
                   table_row_cells(RowId, Cells, Columns, Row) ), Rows).

policy_word(PK, P) :- policy_key(P, PK), !.
policy_word(P, P) :- policy_key(P, _), !.

table_row_cells(RowId, Cells, Columns, Row) :-
    maplist(ir_cell, Cells, Cs),
    length(Columns, NC), length(Cs, NCs),
    ( NC =:= NCs + 1 -> Row = [RowId|Cs] ; Row = Cs ).

ir_cell(any, any) :- !.
ir_cell(oneof(L), or_list(L)) :- !.
ir_cell(val(V), C) :- !, ( V = or_list(_) -> C = V ; C = V ).
ir_cell(test(E), cond(C)) :- !, ir_test(E, C).
ir_cell(C, raw(C)).

ir_test(cmp(Op, V), Op-V) :- !.
ir_test(and(A, B), and(CA, CB)) :- !, ir_test(A, CA), ir_test(B, CB).
ir_test(or(A, B), or(CA, CB)) :- !, ir_test(A, CA), ir_test(B, CB).
ir_test(E, E).

kb_clauses(KB, Items) :-
    findall(Start-Item,
            ( current_predicate(KB:F/N),
              ( \+ le_kbs:is_system_predicate(F/N) ; F/N == is_a/2 ; F/N == le_constraint/1 ),
              \+ memberchk(F/N, [le_target_language/1, le_lang/1, le_kb_module_fact/1,
                                 le_program_base/1, le_tests_skipped/0, le_dict_fa/3]),
              functor(H, F, N),
              \+ kb_constant_functor(KB, F/N),
              le_kbs:kb_own_predicate(KB, H),
              clause(KB:H, B, Ref),
              \+ B = le_table(_, _),
              catch(KB:le_source_info(Ref, Start, End, ID), _, fail),
              \+ ( atom(ID), atom_concat(chain_, _, ID) ),     % a chain's rules (§18.5)
              own_range(Start),
              clause_item(KB, H, B, ID, Start, Item0),
              with_source(Item0, Start, End, Item) ),
            Pairs0),
    keysort(Pairs0, Pairs),
    sections_in(KB, Pairs, Items).

%   source(Line, Start, End) added to an item's options, when kb_to_ir/3 was
%   given the program's text.
with_source(Item0, Start, End, Item) :-
    (   ir_source_text(Doc), integer(Start)
    ->  offset_line(Doc, Start, Line),
        item_add_option(Item0, source(Line, Start, End), Item1),
        %  the comment lines directly above it (B7: a knowledge base does
        %  not keep comments; the program's text has them)
        (   comment_above(Doc, Line, C), \+ item_has_comment(Item1)
        ->  item_add_option(Item1, comment(C), Item)
        ;   Item = Item1
        )
    ;   Item = Item0
    ).

item_has_comment(rule(_, _, Os)) :- memberchk(comment(_), Os).
item_has_comment(fact(_, Os)) :- memberchk(comment(_), Os).
item_has_comment(constraint(_, Os)) :- memberchk(comment(_), Os).

%!  comment_above(+Doc, +Line, -Text) is semidet.
%
%   The `%` lines that stand directly above line Line of Doc (no blank line
%   between), without their `%` and one space, joined by new lines. The
%   label line of a rule (`rule … :`) may stand between.
comment_above(Doc, Line, Text) :-
    split_string(Doc, "\n", "", Ls),
    L0 is Line - 1, L0 >= 1,
    (   nth1(L0, Ls, Prev), label_line(Prev) -> L1 is L0 - 1 ; L1 = L0 ),
    comment_lines_up(Ls, L1, [], Cs),
    Cs \== [],
    atomic_list_concat(Cs, '\n', A), atom_string(A, Text).

comment_lines_up(Ls, L, Acc, Cs) :-
    (   L >= 1, nth1(L, Ls, S0), normalize_space(string(S), S0), sub_string(S, 0, 1, _, "%")
    ->  sub_string(S, 1, _, 0, R0),
        ( sub_string(R0, 0, 1, _, " ") -> sub_string(R0, 1, _, 0, R) ; R = R0 ),
        L1 is L - 1,
        comment_lines_up(Ls, L1, [R|Acc], Cs)
    ;   Cs = Acc
    ).

label_line(S0) :-
    normalize_space(string(S), S0),
    sub_string(S, _, 1, 0, ":"),
    kw(rule, RL), atom_string(RL, RS),
    sub_string(S, 0, _, _, RS), !.
label_line(_) :- fail.

item_add_option(rule(H, B, Os), O, rule(H, B, [O|Os])) :- !.
item_add_option(fact(H, Os), O, fact(H, [O|Os])) :- !.
item_add_option(constraint(B, Os), O, constraint(B, [O|Os])) :- !.
item_add_option(Item, _, Item).

%!  offset_line(+Doc, +Offset, -Line) is det.
%
%   The 1-based line of Doc that character Offset is on.
offset_line(Doc, Offset, Line) :-
    string_length(Doc, Len),
    O is min(Offset, Len),
    sub_string(Doc, 0, O, _, Before),
    split_string(Before, "\n", "", Parts),
    length(Parts, Line).

clause_item(_, le_constraint(_), B, _, _, constraint(B, [])) :- !.
clause_item(KB, H, true, ID, Start, Item) :- !,
    fact_opts(KB, Start, Opts0),
    %  its trailers (`…, as stated in <document>.`) and its label (a fact
    %  after `rule <label> with provenance …:`)
    (   current_predicate(KB:le_fact_provenance/4),
        once(KB:le_fact_provenance(Start, _, H, Prov)),
        prov_ir(Prov, P), P \== []
    ->  Opts1 = [provenance(P)|Opts0]
    ;   Opts1 = Opts0
    ),
    (   user_label(ID)
    ->  rule_opts(KB, ID, LOpts),
        Item = rule(H, true, LOpts)
    ;   Item = fact(H, Opts1)
    ).
clause_item(KB, H, B, ID, _, rule(H, B, Opts)) :-
    rule_opts(KB, ID, Opts).

fact_opts(KB, Start, Opts) :-
    (   current_predicate(KB:ontology/1),
        clause(KB:ontology(_), true, Ref),
        catch(KB:le_source_info(Ref, OS, OE, ontology), _, fail),
        Start >= OS, Start =< OE
    ->  Opts = [ontology]
    ;   Opts = []
    ).

user_label(ID) :- atom(ID), \+ sub_atom(ID, 0, _, _, rule_), \+ sub_atom(ID, 0, _, _, lps_).

rule_opts(KB, ID, Opts) :-
    (   user_label(ID)
    ->  (   current_predicate(KB:le_rule_provenance/2), KB:le_rule_provenance(ID, Prov)
        ->  prov_ir(Prov, P), Opts0 = [label(ID), provenance(P)]
        ;   Opts0 = [label(ID)]
        )
    ;   Opts0 = []
    ),
    (   current_predicate(KB:le_source_element/3), KB:le_source_element(ID, _, _)
    ->  Opts = [numbered(true)|Opts0]
    ;   Opts = Opts0
    ).

prov_ir(prov(S, D, L, R), P) :-
    findall(X, ( S \== none, X = according_to(S)
               ; D = doc(Const, _), X = as_stated_in(Const)
               ; le_provenance:plain_locator(L, At), X = at(At)
               ; L \== none, le_provenance:quoted_text(L, Q), X = confer(Q)
               ; R \== none, X = because(R) ), P).

%   Section markers, where the rule's section changes.
sections_in(KB, Pairs, Items) :-
    (   current_predicate(KB:le_source_section/2), KB:le_source_section(S, _), S \== main
    ->  foldl(section_step(KB), Pairs, main-[], _-Rev), reverse(Rev, Items)
    ;   pairs_values(Pairs, Items)
    ).

section_step(KB, _-Item, Cur-Acc, New-Acc1) :-
    item_id(Item, ID),
    (   nonvar(ID), KB:le_source_section(S, ID) -> New = S ; New = Cur ),
    (   New \== Cur -> Acc1 = [Item, section(New)|Acc] ; Acc1 = [Item|Acc] ).

item_id(rule(_, _, Opts), ID) :- ( memberchk(label(ID), Opts) -> true ; true ).
item_id(fact(_, _), _).

kb_scenarios(KB, Items) :-
    findall(Start-scenario(Name, Lines, Opts),
            ( current_predicate(KB:scenario/2),
              clause(KB:scenario(Name, Terms), true, Ref),
              catch(KB:le_source_info(Ref, Start, _, _), _, Start = 0),
              own_range(Start),         % not one of "includes these scenarios:"
              scenario_default(KB, Name, Default, Opts),
              scenario_lines(KB, Name, Terms, Lines0),
              maplist(without_default(Default), Lines0, Lines) ),
            Pairs),
    keysort(Pairs, Sorted), pairs_values(Sorted, Items).

%   `scenario <name> is, as stated in <document> at <locator>:` — the default
%   document of its facts, given back as the scenario's options; a fact that
%   cites only that default cites nothing of its own.
scenario_default(KB, Name, P, Opts) :-
    (   current_predicate(KB:le_scenario_provenance/2),
        KB:le_scenario_provenance(Name, Prov),
        prov_ir(Prov, P), memberchk(as_stated_in(_), P)
    ->  include([O]>>( O = as_stated_in(_) ; O = at(_) ), P, Opts)
    ;   P = none, Opts = []
    ).

%   The parts of a fact's citation that only repeat the scenario's default
%   (its document, and its locator) are left out: the scenario says them.
without_default(Default, fact(F, P), fact(F, P1)) :-
    Default \== none, !, own_citation(Default, P, P1).
without_default(Default, not(F, P), not(F, P1)) :-
    Default \== none, !, own_citation(Default, P, P1).
without_default(_, L, L).

own_citation(Default, P, P1) :-
    (   memberchk(as_stated_in(D), P), memberchk(as_stated_in(D), Default)
    ->  exclude(default_part(Default), P, P1)
    ;   P1 = P
    ).

default_part(_, as_stated_in(_)) :- !.
default_part(Default, at(A)) :- memberchk(at(A), Default).

scenario_lines(KB, Name, Terms, Lines) :-
    findall(L, ( member(T, Terms), scenario_term_line(KB, T, L) ), Facts0),
    findall(Table, ( current_predicate(KB:le_table/6),
                     KB:le_table(Key, _, _, _, _, _),
                     table_scenario(Key, Name),
                     kb_table_item(KB, Key, Table) ), Tables),
    append(Facts0, Tables, Facts),
    findall(expects(Q, As, Us), ( current_predicate(KB:le_expected/4), KB:le_expected(Q, Name, As0, Us0),
                                  maplist(expect_string, As0, As),
                                  ( Us0 == any -> Us = any ; maplist(expect_string, Us0, Us) ) ), E1),
    findall(expects_changes(Q, Sets), ( current_predicate(KB:le_expected_changes/3),
                                        KB:le_expected_changes(Q, Name, Sets0),
                                        maplist(maplist(expect_string), Sets0, Sets) ), E2),
    append([Facts, E1, E2], Lines).

scenario_term_line(KB, fact_with_source(F0, S, E), Line) :- !,
    (   F0 \= (_ :- _), current_predicate(KB:le_fact_provenance/4),
        KB:le_fact_provenance(S, E, _, Prov)
    ->  prov_ir(Prov, P),
        ( F0 = le_neg(F1) -> Line = not(F1, P) ; Line = fact(F0, P) )
    ;   scenario_term_line(KB, F0, Line)
    ).
scenario_term_line(_, (H :- B), rule(H, B)) :- !.
scenario_term_line(_, unknown(F), unknown(F)) :- !.
scenario_term_line(_, le_neg(F), not(F)) :- !.
scenario_term_line(_, le_unknown(F), unknown(F)) :- !.
scenario_term_line(_, F, fact(F)).

expect_string(string(S, _), S1) :- !, expect_string(S, S1).
expect_string(S, S1) :- ( string(S) -> S1 = S ; atom(S) -> atom_string(S, S1) ; term_string(S, S1) ).

kb_queries(KB, Items) :-
    findall(Start-query(Name, Goal),
            ( current_predicate(KB:query_info/3),
              clause(KB:query_info(Name, Goal0, _), true, Ref),
              catch(KB:le_source_info(Ref, Start, _, _), _, Start = 0),
              own_range(Start),
              query_goal(Goal0, Goal) ),
            Pairs),
    keysort(Pairs, Sorted), pairs_values(Sorted, Items).

query_goal(le_flip(G, _), flip(G)) :- !.
query_goal(le_cases(G, Mode, _), cases(G, Mode)) :- !.
query_goal(G, G).

		 /*******************************
		 *   PLAIN PROLOG, TO LE (§5.7) *
		 *******************************/

%!  prolog_file_to_ir(+File, +Options, -IR) is det.
%
%   A Prolog (or s(CASP)) file as Migration IR. s(CASP) `#pred` annotations
%   supply the template wording (`#pred parent(X, Y) :: '@(X) is a parent
%   of @(Y)'.`); every other predicate gets the naive verbalisation, its
%   places named after the variables of its first clause.
prolog_file_to_ir(File, Options, IR) :-
    read_prolog_terms(File, Terms),
    prolog_to_ir(Terms, Options, IR).

%!  prolog_goal_ir(+Body, -IRBody) is det.
%
%   A Prolog or s(CASP) clause body as an IR body (conjunctions the way LE
%   reads sibling lines; classical negation left as -(G) for the caller to
%   name). What a reader of a Prolog-generating system (Blawx, Epilog, ...)
%   uses for the bodies it keeps.
prolog_goal_ir(B, G) :- prolog_body(B, G0), left_assoc(G0, G).

%!  read_prolog_terms(+File, -Terms) is det.
%
%   The file's terms with their variable names (Term-Bindings), read with
%   s(CASP)'s operators (#pred, #abducible, ::, not, the CLP(Q) ones).
read_prolog_terms(File, Terms) :-
    setup_call_cleanup(
        ( open(File, read, In), push_scasp_ops ),
        read_terms(In, Terms),
        ( close(In), pop_scasp_ops )).

read_terms(In, Terms) :-
    read_term(In, T, [variable_names(Bs), module(le_writer_ops)]),
    (   T == end_of_file -> Terms = []
    ;   Terms = [T-Bs|Rest], read_terms(In, Rest)
    ).

push_scasp_ops :-
    op(1150, fx, le_writer_ops:(#)),
    op(1100, fx, le_writer_ops:pred),
    op(1100, fx, le_writer_ops:abducible),
    op(1000, xfx, le_writer_ops:(::)),
    op(900, fy, le_writer_ops:not),
    op(700, xfx, le_writer_ops:(#=)),  op(700, xfx, le_writer_ops:(#<>)),
    op(700, xfx, le_writer_ops:(#<)),  op(700, xfx, le_writer_ops:(#>)),
    op(700, xfx, le_writer_ops:(#=<)), op(700, xfx, le_writer_ops:(#>=)).
pop_scasp_ops.

%!  prolog_to_ir(+Terms, +Options, -IR) is det.
%
%   Terms are clauses, each optionally paired with its variable names
%   (Clause-Bindings, as read_term/3's variable_names gives them). Options:
%   kb(Name); queries([Name-Goal, ...]); language(Lang) (the program's
%   language, for the articles and keywords written: en by default).
%
%   s(CASP) programs (§5.7 of the migration report; the reverse of LE's own
%   s(CASP) target, docs/user/reference/scasp.md §4, read backwards):
%
%     #pred p(X) :: '@(X) ...'   the template (`@(X:type)` names the place)
%     -p(X)                      the opposite form of p (`; opposite:`), its
%                                wording from `#pred -p(X) :: ...` or made
%                                from p's; LE's `false :- p(X), -p(X).` is
%                                that link and is not repeated
%     #abducible p(X)            `; assumable`
%     :- B.  /  false :- B.      a denial: an integrity constraint, `it must
%                                not be true that B` (docs/user/reference/language.md §3.3),
%                                which, as in s(CASP), no case and no set of
%                                assumptions may meet
%     X #> Y, #>=, #<, #=<,      comparisons; X #= E with E arithmetic is an
%     #=, #<>                    assignment
%     ?- Q.                      a query (query_<n>)
%     #show, #include, :- ...    directives: not program content
%
%   The target is `scasp` when the program has abducibles, classical
%   negation or denials, `prolog` otherwise.
prolog_to_ir(Terms0, Options, IR) :-
    %  the wording is made in the program's language, whatever the process's
    option(language(Lang), Options, en),
    le_i18n:with_le_language(Lang, le_writer:prolog_to_ir_(Terms0, Options, IR)).

prolog_to_ir_(Terms0, Options, program(Header, Items)) :-
    maplist(term_bindings, Terms0, Terms1),
    fold_foralls(Terms1, Terms),
    option(kb(Name), Options, prolog_program),
    findall(Spec-Words, ( member(T-Bs, Terms), pred_annotation(T, Spec, Words),
                          maplist(bind_var_name, Bs) ), Annotated),
    findall(F/N, ( member(T-_, Terms), ( abducible_spec(T, Sp) ; T = le_unknown(Sp) ),
                   callable(Sp), functor(Sp, F, N) ), Abducibles0),
    sort(Abducibles0, Abducibles),
    classical_negations(Terms, Negated),
    program_predicates(Terms, Preds),
    maplist(predicate_template(Terms, Annotated, Abducibles, Negated), Preds, Templates),
    opposite_functors(Templates, Negated, OppMap),
    %  a relation the program defines is its own, even when Prolog has a
    %  built-in of that name (Epilog's index/1, system:index/1)
    b_setval(le_writer_defined, Preds),
    denials(Terms, OppMap, Denials),
    (   ( Abducibles \== [] ; Negated \== [] ; Denials \== [] ) -> Target0 = scasp ; Target0 = prolog ),
    %  a clause that takes a list apart: lib/lists' sentence (`*a list* is
    %  *an item* followed by *a second list*`) for a Prolog target; residue
    %  for s(CASP), which does not read lists.pl (MigrationsRenewalPlan §8,
    %  review 1 S1)
    findall(Item, ( member(C-Bs, Terms), prolog_clause_item(C, Item0),
                    (   partial_list_clause(C)
                    ->  (   Target0 == prolog, list_pattern_clause(C, Item1)
                        ->  negations_to_opposites(Item1, OppMap, Item)
                        ;   list_pattern_residue(C, Bs, Item)
                        )
                    ;   negations_to_opposites(Item0, OppMap, Item)
                    ) ), Clauses0),
    b_setval(le_writer_defined, []),
    number_residues(Clauses0, 1, Clauses),
    source_queries(Terms, OppMap, SourceQueries),
    option(queries(Qs), Options, []),
    findall(query(QN, QG), member(QN-QG, Qs), Queries),
    Target = Target0,
    (   option(language(Lang), Options) -> LangH = [language(Lang)] ; LangH = [] ),
    (   sub_term(S, Clauses), nonvar(S), S = l_followed_by(_, _, _)
    ->  IncH = [includes([lists])],
        ListsT = [template(l_followed_by, "*a list* is *an item* followed by *a second list*", [included])]
    ;   IncH = [], ListsT = []
    ),
    %  a relation worded `... is *a value*` is a function (review 1, S2),
    %  unless the caller says otherwise
    option(functions(FnOpt), Options, auto),
    ( FnOpt == auto -> FnH = [functions(auto)] ; FnH = [] ),
    append([[kb(Name), target(Target)], LangH, IncH, FnH,
            [comment("Translated from Prolog by le_writer:prolog_to_ir/3.")]], Header),
    append([Templates, ListsT, Clauses, Denials, SourceQueries, Queries], Items).

%!  list_pattern_clause(+Clause, -Item) is semidet.
%
%   A clause whose places hold list patterns (`[H|T]`) with a fresh variable
%   in each such place and lib/lists' sentence `L is H followed by T` before
%   the goals. `[A, B|T]` is two such sentences.
list_pattern_clause(C, Item) :-
    copy_term(C, C1),
    (   C1 = (H0 :- B0) -> true ; H0 = C1, B0 = true ),
    H0 =.. [F|HArgs0],
    maplist(unpattern, HArgs0, HArgs, HPats0), append(HPats0, HPats),
    H =.. [F|HArgs],
    conj_list_of(B0, Gs0),
    maplist(unpattern_goal, Gs0, Gss), append(Gss, Gs1),
    %  the sentences come first: lib/lists' `L is X followed by T` is
    %  `L = [X|T]`, which is what Prolog's head unification does, whether
    %  the clause takes the list apart or builds it
    append(HPats, Gs1, Gs),
    \+ ( sub_term(T, Gs), nonvar(T), T = [_|Tl], \+ is_list(Tl) ),
    \+ ( sub_term(T, H), nonvar(T), T = [_|Tl2], \+ is_list(Tl2) ),
    (   Gs == [] -> Item = fact(H, [])
    ;   list_to_and(Gs, B), Item = rule(H, B, [])
    ).

%   A place's term with its patterns out: the variable, and the sentences.
unpattern(A, A, []) :- \+ partial_list(A), !.
unpattern([X|T0], L, [l_followed_by(L, X, T)|Ps]) :-
    unpattern(T0, T, Ps).

partial_list(T) :- nonvar(T), T = [_|Tl], \+ is_list(Tl).

%   A body goal with patterns in its places: the sentences before it (the
%   unification that Prolog does when it calls the goal).
unpattern_goal(G0, Gs) :-
    (   compound(G0), \+ control_term(G0)
    ->  G0 =.. [GF|As0], maplist(unpattern, As0, As, Pss), append(Pss, Ps),
        G =.. [GF|As],
        append(Ps, [G], Gs)
    ;   Gs = [G0]
    ).

control_term(G) :- functor(G, F, _), memberchk(F, [',', ';', '->', \+, not, findall, forall, aggregate_all]).

conj_list_of(true, []) :- !.
conj_list_of((A, B), Gs) :- !, conj_list_of(A, As), conj_list_of(B, Bs), append(As, Bs, Gs).
conj_list_of(G, [G]).

list_to_and([G|Gs], B) :- foldl([X, A0, and(A0, X)]>>true, Gs, G, B).

%   LE has no list patterns (a list's head and tail, `[H|T]`): such a
%   clause is a residue block, with its text, for a person or the assistant.
partial_list_clause(C) :- sub_term(T, C), nonvar(T), T = [_|Tail], \+ is_list(Tail), !.

list_pattern_residue(C, Bs, residue(_, [title("a clause that takes a list apart"),
                                      source(prolog, Text),
                                      note("Logical English has no list patterns (a list's first element and the rest, [H|T]); a recursive definition over a list is written with an included Prolog resource, or restated with aggregates")])) :-
    with_output_to(string(Text), ( maplist(bind_var_name, Bs), portray_clause(C) )).

number_residues([], _, []).
number_residues([residue(Id, O)|Is], N, [residue(Id, O)|Os]) :- !,
    ( var(Id) -> format(atom(Id), 'list_pattern_~w', [N]) ; true ),
    N1 is N + 1, number_residues(Is, N1, Os).
number_residues([I|Is], N, [I|Os]) :- number_residues(Is, N, Os).

%   LE's s(CASP) target writes a universal as the negation of a helper that
%   looks for a counterexample (le_scasp: `not le_forall_R_K(Shared)` and
%   `le_forall_R_K(Shared) :- C, not G.`, one clause per negated conjunct of
%   G). Read back, the helper is the universal again: forall(C, G).
fold_foralls(Terms0, Terms) :-
    findall(F/N, ( member(T-_, Terms0), T = (H :- _), callable(H), functor(H, F, N),
                   sub_atom(F, 0, _, _, le_forall_) ), Hs0),
    sort(Hs0, Helpers),
    (   Helpers == [] -> Terms = Terms0
    ;   exclude(helper_clause(Helpers), Terms0, Terms1),
        maplist(fold_term(Terms0, Helpers), Terms1, Terms)
    ).

helper_clause(Helpers, (H :- _)-_) :- callable(H), functor(H, F, N), memberchk(F/N, Helpers).

fold_term(All, Helpers, T-Bs, T1-Bs) :- fold_goal(All, Helpers, T, T1).

fold_goal(_, _, V, V) :- var(V), !.
fold_goal(All, Helpers, not(A), forall(C, G)) :-
    callable(A), functor(A, F, N), memberchk(F/N, Helpers), !,
    findall(Hd-Body, ( member((Hd :- Body)-_, All), functor(Hd, F, N) ), Cls0),
    copy_term(Cls0, Cls),
    maplist(unify_head(A), Cls),
    %  (no findall from here: it would copy the variables the universal
    %  shares with the rule)
    maplist(clause_parts, Cls, Parts),
    Parts = [C0-_|_],
    maplist(part_goal, Parts, Gs),
    list_conj(Gs, G1),
    fold_goal(All, Helpers, C0, C),
    fold_goal(All, Helpers, G1, G).
fold_goal(All, Helpers, T, T1) :- compound(T), !,
    T =.. [F|As], fold_args(As, All, Helpers, Bs), T1 =.. [F|Bs].
fold_goal(_, _, T, T).

fold_args([], _, _, []).
fold_args([A|As], All, Hs, [B|Bs]) :- fold_goal(All, Hs, A, B), fold_args(As, All, Hs, Bs).

unify_head(A, Hd-_) :- A = Hd.
clause_parts(_-Body, C-G) :- split_counterexample(Body, C, G).
part_goal(_-G, G).

%   `C, not G`: the condition and the goal (the last conjunct negated).
split_counterexample(Body, C, G) :-
    conj_to_list(Body, L), append(CL, [not(G)], L), !, list_conj(CL, C).

conj_to_list((A, B), L) :- !, conj_to_list(A, LA), conj_to_list(B, LB), append(LA, LB, L).
conj_to_list(G, [G]).
list_conj([], true) :- !.
list_conj([G], G) :- !.
list_conj([G|Gs], (G, R)) :- list_conj(Gs, R).

abducible_spec((# abducible(Spec)), Spec) :- !.
abducible_spec((#(abducible(Spec))), Spec).

%   The predicates the program negates classically (`-p(X)` anywhere).
classical_negations(Terms, Negated) :-
    findall(F/N, ( member(C-_, Terms), \+ C = (:- _), \+ C = (# _),
                   sub_term(-(G), C), callable(G), \+ number(G),
                   functor(G, F, N) ), Ns0),
    findall(F/N, ( member(T-_, Terms), pred_annotation(T, -(Sp), _), functor(Sp, F, N) ), Ns1),
    append(Ns0, Ns1, Ns), list_to_set(Ns, Negated).

%   p/N -> the functor LE derives from p's opposite wording.
opposite_functors(Templates, Negated, Map) :-
    findall(F/N-OF,
            ( member(F/N, Negated),
              member(template(F/N, _, Adds), Templates),
              memberchk(opposite(OText), Adds),
              template_text_dict(OText, dict(_, _, OWV)),
              wv_derives(OWV, OF) ),
            Map).

negations_to_opposites(T, _, T) :- var(T), !.
negations_to_opposites(-(G), Map, O) :- callable(G), functor(G, F, N), memberchk(F/N-OF, Map), !,
    G =.. [_|Args], O =.. [OF|Args].
negations_to_opposites(T, Map, O) :- compound(T), !,
    T =.. [F|As], negations_list(As, Map, Bs), O =.. [F|Bs].
negations_to_opposites(T, _, T).

negations_list([], _, []).
negations_list([A|As], Map, [B|Bs]) :- negations_to_opposites(A, Map, B), negations_list(As, Map, Bs).

%   Denials: LE's integrity constraints, `it must not be true that …`, each
%   with a comment citing the source's (it used to be a query named
%   denial_<n> that every scenario expected to have no answer — convention
%   N1 — before LE had timeless constraints). LE's own link between a
%   predicate and its opposite is skipped.
denials(Terms, Map, Items) :-
    findall(B, ( member(C-_, Terms), ( C = (:- B0) ; C = (false :- B0) ),
                 \+ directive_body(B0), \+ opposite_link(B0), B = B0 ), Bs),
    length(Bs, N), ( N =:= 0 -> Is = [] ; numlist(1, N, Is) ),
    findall(constraint(G, [comment(Cm)]),
            ( nth1(I, Bs, B), member(I, Is),
              prolog_body(B, G0), left_assoc(G0, G1), negations_to_opposites(G1, Map, G),
              format(string(Cm), "Constraint ~w of the source: no case, and nothing assumed, may meet these conditions.", [I]) ),
            Items).

directive_body(B) :- var(B), !, fail.
directive_body(B) :- functor(B, F, _),
    memberchk(F, [use_module, module, dynamic, discontiguous, set_prolog_flag, style_check,
                  ensure_loaded, include, multifile, table, initialization, op]).

opposite_link((P, -(Q))) :- nonvar(P), nonvar(Q), P =@= Q.

%   `?- Q.` in the source: its queries.
source_queries(Terms, Map, Items) :-
    findall(Q, ( member(C-_, Terms), C = (?- Q) ), Qs),
    length(Qs, N), ( N =:= 0 -> Is = [] ; numlist(1, N, Is) ),
    findall(query(QN, G),
            ( nth1(I, Qs, Q), member(I, Is), format(atom(QN), 'query_~w', [I]),
              prolog_body(Q, G0), left_assoc(G0, G1), negations_to_opposites(G1, Map, G) ),
            Items).

bind_var_name(Name = Var) :- ( var(Var) -> Var = Name ; true ).

term_bindings(T-Bs, T-Bs) :- is_list(Bs), !.
term_bindings(T, T-[]).

pred_annotation((# pred(Spec :: W)), Spec, W) :- !.
pred_annotation((#(pred(Spec :: W))), Spec, W) :- !.
pred_annotation((# pred(Spec) :: W), Spec, W).

prolog_clause_item(C, _) :- ( C = (:- _) ; C = (# _) ; C = (?- _) ; C = (false :- _) ), !, fail.
prolog_clause_item(le_unknown(_), _) :- !, fail.       % LE's `; unknown`, as an addition
prolog_clause_item((H :- B), rule(H, B2, [])) :- !, prolog_body(B, B1), left_assoc(B1, B2).
prolog_clause_item(H, fact(H, [])) :- callable(H).

prolog_body(V, V) :- var(V), !.
prolog_body((A, B), and(A1, B1)) :- !, prolog_body(A, A1), prolog_body(B, B1).
prolog_body((C -> T ; E), or(and(C1, T1), and(not(C1), E1))) :- !,
    prolog_body(C, C1), prolog_body(T, T1), prolog_body(E, E1).
prolog_body((A ; B), or(A1, B1)) :- !, prolog_body(A, A1), prolog_body(B, B1).
prolog_body(\+ G, not(G1)) :- !, prolog_body(G, G1).
prolog_body(not(G), not(G1)) :- !, prolog_body(G, G1).
prolog_body(forall(C, G), forall(C1, G1)) :- !, prolog_body(C, C1), prolog_body(G, G1).
prolog_body(aggregate_all(count, G, R), agg(count, E, G1, R)) :- !,
    prolog_body(G, G1),
    ( term_variables(G, Vs), last(Vs, E) -> true ; true ).
prolog_body(aggregate_all(sum(E), G, R), agg(sum, E, G1, R)) :- !, prolog_body(G, G1).
prolog_body(aggregate_all(max(E), G, R), agg(max, E, G1, R)) :- !, prolog_body(G, G1).
prolog_body(aggregate_all(min(E), G, R), agg(min, E, G1, R)) :- !, prolog_body(G, G1).
prolog_body(aggregate_all(bag(E), G, R), agg(list, E, G1, R)) :- !, prolog_body(G, G1).
prolog_body(findall(E, G, R), agg(list, E, G1, R)) :- !, prolog_body(G, G1).
prolog_body(member(X, L), le_is_in(X, L)) :- !.
prolog_body(X = Y, le_equal_to(X, Y)) :- !.
prolog_body(X \= Y, le_not_equal_to(X, Y)) :- !.
prolog_body(X is E, le_assign(X, E)) :- !.
prolog_body(X > Y, le_gt(X, Y)) :- !.
prolog_body(X >= Y, le_ge(X, Y)) :- !.
prolog_body(X < Y, le_lt(X, Y)) :- !.
prolog_body(X =< Y, le_le(X, Y)) :- !.
prolog_body('#>'(X, Y), le_gt(X, Y)) :- !.        % s(CASP)'s CLP(Q) constraints
prolog_body('#>='(X, Y), le_ge(X, Y)) :- !.
prolog_body('#<'(X, Y), le_lt(X, Y)) :- !.
prolog_body('#=<'(X, Y), le_le(X, Y)) :- !.
prolog_body('#<>'(X, Y), le_not_equal_to(X, Y)) :- !.
prolog_body('#='(X, Y), G) :- !,
    (   var(X), compound(Y) -> G = le_assign(X, Y)
    ;   var(Y), compound(X) -> G = le_assign(Y, X)
    ;   G = le_equal_to(X, Y)
    ).
prolog_body(G, prolog(G)) :- prolog_builtin(G), !.
prolog_body(G, G).

%   (A, B, C) is and(A, and(B, C)) in Prolog; LE reads sibling lines as
%   and(and(A, B), C). The same conjunction, written the way LE reads it.
left_assoc(B, B) :- var(B), !.
left_assoc(B, L) :-
    ( B = and(_, _) ; B = or(_, _) ), !,
    functor(B, Op, 2),
    chain(B, Op, Items0),
    maplist(left_assoc, Items0, Items),
    Items = [First|Rest],
    foldl(left_step(Op), Rest, First, L).
left_assoc(B, L) :-
    compound(B), B =.. [F|Args], memberchk(F, [not, forall, agg]), !,
    maplist(left_assoc, Args, Args1), L =.. [F|Args1].
left_assoc(B, B).

left_step(Op, I, Acc, New) :- New =.. [Op, Acc, I].

prolog_builtin(G) :-
    callable(G), functor(G, F, N),
    \+ memberchk(F/N, [true/0]),
    \+ ( nb_current(le_writer_defined, Ds), memberchk(F/N, Ds) ),
    functor(H, F, N),
    predicate_property(system:H, defined), !.

%   `X is a T` is LE's own form (types and the ontology): no template.
own_form(is_a/2).
own_form(le_unknown/1).

program_predicates(Terms, Preds0) :-
    program_predicates_(Terms, Preds1),
    exclude([P]>>own_form(P), Preds1, Preds0).

program_predicates_(Terms, Preds) :-
    findall(F/N, ( member(C-_, Terms), clause_head(C, H), functor(H, F, N) ), Ps0),
    findall(F/N, ( member(C-_, Terms), C = (_ :- B), body_literal(B, L), functor(L, F, N),
                   \+ prolog_builtin(L) ), Ps1),
    findall(F/N, ( member(T-_, Terms), pred_annotation(T, Spec0, _),
                   ( Spec0 = -(Spec) -> true ; Spec0 = not(Spec) -> true ; Spec = Spec0 ),
                   callable(Spec), functor(Spec, F, N) ), Ps2),
    append([Ps0, Ps1, Ps2], Ps), list_to_set(Ps, Preds).

clause_head(C, _) :- ( C = (:- _) ; C = (# _) ; C = (?- _) ; C = (false :- _) ), !, fail.
clause_head((-(H) :- _), H) :- callable(H), !.      % a classical negation's own predicate
clause_head((H :- _), H) :- !.
clause_head(-(H), H) :- callable(H), !.
clause_head(H, H) :- callable(H).

body_literal(V, _) :- var(V), !, fail.
body_literal((A, B), L) :- !, ( body_literal(A, L) ; body_literal(B, L) ).
body_literal((A ; B), L) :- !, ( body_literal(A, L) ; body_literal(B, L) ).
body_literal((A -> B), L) :- !, ( body_literal(A, L) ; body_literal(B, L) ).
body_literal(\+ G, L) :- !, body_literal(G, L).
body_literal(not(G), L) :- !, body_literal(G, L).
body_literal(forall(A, B), L) :- !, ( body_literal(A, L) ; body_literal(B, L) ).
body_literal(aggregate_all(_, G, _), L) :- !, body_literal(G, L).
body_literal(-(G), L) :- callable(G), !, body_literal(G, L).
body_literal(G, G) :- callable(G), \+ comparison_or_builtin(G).

comparison_or_builtin(G) :- functor(G, F, _),
    memberchk(F, [=, \=, is, >, <, >=, =<, member, ==, \==, #=, #<>, #<, #>, #=<, #>=]), !.

%   A template for F/N: the s(CASP) annotation's wording, or the naive
%   verbalisation — the functor's words between the places, the places
%   named after the variables of the first clause that has them.
predicate_template(Terms, Annotated, Abducibles, Negated, F/N, template(F/N, Text, Adds)) :-
    findall(Sp-Wd, ( member(Sp-Wd, Annotated), callable(Sp), \+ Sp = -(_), \+ Sp = not(_), functor(Sp, F, N) ), Wordings),
    (   Wordings = [_|_]
    ->  main_wording(Terms, F, Wordings, Spec-W, Others),
        annotation_text(Terms, Spec, W, Text0),
        findall(synonym(ST), ( member(OS-OW, Others), annotation_text(Terms, OS, OW, ST0), unclash(ST0, ST) ), Syns)
    ;   place_names(Terms, F, N, Names),
        (   N =:= 2, numeric_place(Terms, F, 2) -> Shape = value ; Shape = relation ),
        naive_text(F, Names, Shape, Text0), Syns = []
    ),
    unclash(Text0, Text),
    (   memberchk(F/N, Abducibles) -> A1 = [assumable] ; A1 = [] ),
    (   memberchk(F/N, Negated)
    ->  (   member(-(NSpec)-NW, Annotated), functor(NSpec, F, N)
        ->  annotation_text(Terms, NSpec, NW, OText)
        ;   opposite_wording(Text, OText)
        ),
        A2 = [opposite(OText)]
    ;   A2 = []
    ),
    append([[arity(N)], A1, A2, Syns], Adds).

%   Of several `#pred` wordings of one predicate (LE's synonyms), the main
%   one is the one whose words give the predicate's name; the others are its
%   synonyms.
main_wording(Terms, F, Wordings, Main, Others) :-
    (   member(Sp-W, Wordings),
        annotation_text(Terms, Sp, W, T), template_text_dict(T, dict(_, _, WV)),
        wv_derives(WV, F)
    ->  Main = Sp-W, exclude(==(Sp-W), Wordings, Others)
    ;   Wordings = [Main|Others]
    ).

%   A template whose words are those of one of LE's own sentence forms
%   (`*a thing* is a *a kind*`, `*a thing* is *a value*`, `*a thing* is in
%   *a list*`) would be read as that form: its words change a little.
unclash(Text0, Text) :-
    atom_string(Text0, S),
    split_string(S, "*", "", Parts),
    (   Parts = ["", P1, Mid, P2, ""], normalize_space(string(M), Mid), clash_words(M, New)
    ->  format(atom(Text), "*~w* ~w *~w*", [P1, New, P2])
    ;   Text = Text0
    ).

clash_words("is", "is the same as").
clash_words("is in", "is contained in").

%   The opposite of a template, when the source gives no wording: `is`
%   becomes `is not`, `has` `does not have`, anything else is prefixed by
%   `it is false that`.
opposite_wording(Text, OText) :-
    atom_string(Text, S),
    (   sub_string(S, B, _, A, " is ")
    ->  sub_string(S, 0, B, _, Pre), sub_string(S, _, A, 0, Post),
        format(atom(OText), "~w is not ~w", [Pre, Post])
    ;   sub_string(S, B, _, A, " has ")
    ->  sub_string(S, 0, B, _, Pre), sub_string(S, _, A, 0, Post),
        format(atom(OText), "~w does not have ~w", [Pre, Post])
    ;   format(atom(OText), "it is false that ~w", [S])
    ).

%   The place holds numbers in some fact of the program (`age(bob, 55)`).
numeric_place(Terms, F, I) :-
    member(C-_, Terms), clause_head(C, H), C \= (_ :- _),
    functor(H, F, _), arg(I, H, A), number(A), !.

annotation_text(Terms, Spec, W, Text) :-
    Spec =.. [F|Vars],
    length(Vars, N),
    ( N =:= 0 -> Is = [] ; numlist(1, N, Is) ),
    atom_string(W, S00), normalize_space(string(S0), S00),
    maplist(annotation_place(Terms, F, N, S0), Is, Vars, Places),
    %  a wording that types every place (`@(X:person) ... @(Y:person)`) is
    %  kept as it is; otherwise the places are told apart (`a second ...`)
    (   forall(member(V, Vars), typed_placeholder(S0, V, _, _, _)) -> Distinct = Places
    ;   distinct_place_names(Places, Distinct)
    ),
    foldl(annotation_slot, Vars, Distinct, S0, S1),
    normalize_space(string(S), S1),
    atom_string(Text, S).

%   A one- or two-letter annotation variable (`@(X)`) says nothing: the
%   place takes its name from the clauses' variables instead.
annotation_place(Terms, F, N, W, I, V, Name) :-
    (   typed_placeholder(W, V, Type, _, _) -> Name = Type
    ;   atom(V), atom_length(V, L), L > 2
    ->  place_type(V, Name)
    ;   place_name(Terms, F, N, I, Name)
    ).

%   `@(X:person)` in the wording: the type names the place (LE1 writes its
%   #pred annotations so). Before and After are the text around it.
typed_placeholder(W, V, Type, Before, After) :-
    format(string(TPat), "@(~w:", [V]),
    sub_string(W, B, L, _, TPat),
    B1 is B + L, sub_string(W, B1, _, 0, Rest), sub_string(Rest, E, 1, _, ")"), !,
    sub_string(Rest, 0, E, _, Type0), E1 is E + 1, sub_string(Rest, E1, _, 0, After),
    sub_string(W, 0, B, _, Before),
    normalize_space(atom(Type1), Type0), downcase_atom(Type1, Type2),
    ( Type2 == '' -> fail ; type_words(Type2, Type) ).

type_words(T0, T) :-
    atomic_list_concat(Ws0, ' ', T0), maplist(clean_word, Ws0, Ws),
    exclude(==(thing), Ws, Ws1), ( Ws1 == [] -> T = thing ; atomic_list_concat(Ws1, ' ', T) ).

%   `@(X)` in the annotation's wording becomes the slot `*an x*`. The
%   annotation's arguments are read with their variable names bound to the
%   names (read_term's variable_names), or are atoms already.
annotation_slot(V, Place, S1, S2) :-
    format(string(Pat), "@(~w)", [V]),
    (   sub_string(S1, B, _, A, Pat)
    ->  sub_string(S1, 0, B, _, Pre), sub_string(S1, _, A, 0, Post),
        slot_text(Place, Slot),
        string_concat(Pre, Slot, P1), string_concat(P1, Post, S2)
    ;   typed_placeholder(S1, V, _, Pre, Post)      % @(X:person)
    ->  slot_text(Place, Slot),
        string_concat(Pre, Slot, P1), string_concat(P1, Post, S2)
    ;   S2 = S1
    ).

place_type(V, T) :- ( var(V) -> T = thing ; downcase_atom(V, T0), clean_word(T0, T) ).

%   Each place is named after the first variable found in it, in any clause
%   head or body literal of the predicate.
place_names(_, _, 0, []) :- !.
place_names(Terms, F, N, Names) :-
    numlist(1, N, Is),
    maplist(place_name(Terms, F, N), Is, Names).

place_name(Terms, F, N, I, Name) :-
    (   typed_by_annotation(Terms, F, N, I, Name0)
    ->  Name = Name0
    ;   member(C-Bs, Terms), clause_literal(C, L), functor(L, F, N),
        arg(I, L, A), arg_place_name(Bs, A, Name0), Name0 \== thing
    ->  Name = Name0
    ;   Name = thing
    ).

%   A place of an unannotated predicate takes the type of an annotated
%   place (`#pred p(X) :: '@(X:person) ...'`) that its variable fills in the
%   same clause: `parent(C, A)` beside `born(A, ...)` makes A a person.
typed_by_annotation(Terms, F, N, I, Type) :-
    \+ ( member(T-_, Terms), pred_annotation(T, Spec, _), callable(Spec), functor(Spec, F, N) ),
    member(C-_, Terms), clause_literal(C, L), functor(L, F, N),
    arg(I, L, A), var(A),
    clause_literal(C, L2), L2 \== L, \+ functor(L2, F, N),
    compound(L2),                         % a proposition has no places
    arg(J, L2, A2), A2 == A,
    functor(L2, F2, N2),
    member(T2-Bs2, Terms), pred_annotation(T2, Spec2, W2), callable(Spec2), functor(Spec2, F2, N2),
    arg(J, Spec2, V2), ( var(V2), member(VN = VV, Bs2), VV == V2 -> true ; VN = V2 ),
    atom_string(W2, WS2), normalize_space(string(WS3), WS2),
    typed_placeholder(WS3, VN, Type, _, _), !.

clause_literal(C, L) :- clause_head(C, L).
clause_literal((_ :- B), L) :- body_literal(B, L).

arg_place_name(Bs, A, Name) :-
    (   var(A), member(VN = V, Bs), V == A, \+ sub_atom(VN, 0, _, _, '_'),
        \+ uninformative_name(VN),
        downcase_atom(VN, L), clean_word(L, Name0),
        \+ le_i18n:class_member(qualifier, Name0), \+ le_i18n:class_member(article, Name0)
    ->  Name = Name0
    ;   Name = thing
    ).

%   X, Y, T1: a name that says nothing about what the place holds.
uninformative_name(VN) :-
    atom_codes(VN, [C|Cs]), code_type(C, alpha),
    forall(member(D, Cs), code_type(D, digit)).

alpha_code(C) :- code_type(C, alpha).

clean_word(W0, W) :-
    atom_codes(W0, Cs), include(alpha_code, Cs, Cs1),
    ( Cs1 == [] -> W = thing ; atom_codes(W, Cs1) ).

%   The naive verbalisation (§5.7): correct, and meant to be improved by the
%   assistant or a person. `parent(X, Y)` is `*a person* is the parent of
%   *a child*`; `age(X, N)`, with numbers in the second place, `the age of
%   *a person* is *a number*`; `is_parent_of`, `owns` and the like keep their
%   own words between the places.
naive_text(F, Names, Shape, Text) :-
    functor_words(F, Words),
    length(Names, N),
    distinct_place_names(Names, Places),
    maplist(slot_text, Places, Slots),
    (   N =:= 0 -> atomic_list_concat(Words, ' ', Text)
    ;   N =:= 1 -> Slots = [S1], unary_words(Words, Ws1), atomic_list_concat([S1|Ws1], ' ', Text0), dedupe_is(Text0, Text)
    ;   N =:= 2, Slots = [S1, S2]
    ->  binary_words(Words, Shape, S1, S2, All), atomic_list_concat(All, ' ', Text)
    ;   Slots = [S1, S2|More],
        findall(P, ( member(S, More), member(P, [with, S]) ), Tail),
        append([[S1], Words, [S2], Tail], All),
        atomic_list_concat(All, ' ', Text)
    ).

binary_words(Words, _, S1, S2, All) :-
    (   Words = [W1|_], memberchk(W1, [is, has, have, can, does, was, were, may, must])
    ;   last(Words, WL), memberchk(WL, [of, to, in, on, at, for, with, from, by, than, as])
    ;   Words = [W], sub_atom(W, _, 1, 0, s), \+ sub_atom(W, _, 2, 0, ss)
    ), !,
    append([[S1], Words, [S2]], All).
binary_words(Words, value, S1, S2, All) :- !,
    append([[the], Words, [of, S1, is, S2]], All).
binary_words(Words, relation, S1, S2, All) :-
    append([[S1, is, the], Words, [of, S2]], All).

%   `*a thing* is childless`, `*a thing* is a person`: an adjective-looking
%   single word takes the bare copula, anything else the indefinite article.
unary_words([W], [is, W]) :- adjective_like(W), !.
unary_words([W], [W]) :- verb_like(W), !.            % `*a thing* flies`
unary_words([W], [is, Art, W]) :- !, article_for(W, W, Art).
unary_words([A, N], [is, Art, A, N]) :-                % `*a thing* is a wounded bird`
    adjective_like(A), \+ adjective_like(N), \+ verb_like(N), !, article_for(A, A, Art).
unary_words(Words, [is|Words]).

%   A third-person verb (`flies`, `runs`): a word ending in s, not in ss, us
%   or is.
verb_like(W) :-
    sub_atom(W, _, 1, 0, s),
    \+ ( member(E, [ss, us, is, os, as]), sub_atom(W, _, _, 0, E) ),
    atom_length(W, L), L > 3.

adjective_like(W) :-
    member(Suffix, [ful, less, ous, able, ible, al, ive, ic, ed, ing, ent, ant, y, ish]),
    sub_atom(W, _, _, 0, Suffix), !.

dedupe_is(T0, T) :- ( sub_atom(T0, B, _, A, ' is is '), sub_atom(T0, 0, B, _, P), sub_atom(T0, _, A, 0, S) -> atomic_list_concat([P, ' is ', S], T) ; T = T0 ).

%   Two places of the same name would be the same variable in a query:
%   `a person ... a second person`.
distinct_place_names(Names, Places) :-
    foldl(place_name_step, Names, []-[], _-Rev),
    reverse(Rev, Places).

place_name_step(N, C0-Acc, C1-[P|Acc]) :-
    ( select(N-K0, C0, C2) -> K is K0 + 1 ; K = 1, C2 = C0 ),
    C1 = [N-K|C2],
    ( K =:= 1 -> P = N ; ordinal(K, N, O) -> format(atom(P), '~w ~w', [O, N]) ; format(atom(P), '~w~w', [N, K]) ).

functor_words(F, Words) :-
    atomic_list_concat(Ws0, '_', F),
    exclude(==(''), Ws0, Ws1),
    maplist(spell_digits, Ws1, Wss), append(Wss, Words0),
    ( Words0 == [] -> Words = [holds] ; Words = Words0 ).

spell_digits(W, Ws) :-
    atom_codes(W, Cs),
    (   \+ ( member(C, Cs), code_type(C, digit) ) -> Ws = [W]
    ;   phrase(digit_split(Parts), Cs), maplist(codes_atom, Parts, Ws0),
        maplist(digit_word, Ws0, Ws)
    ).

codes_atom(Cs, A) :- atom_codes(A, Cs).

digit_split([P|Ps]) --> alpha_run(P), { P \== [] }, !, digit_split(Ps).
digit_split([[D]|Ps]) --> [D], { code_type(D, digit) }, !, digit_split(Ps).
digit_split([]) --> [].
alpha_run([C|Cs]) --> [C], { \+ code_type(C, digit) }, !, alpha_run(Cs).
alpha_run([]) --> [].

digit_word(A, W) :- ( atom_number(A, D), integer(D), nth0(D, [zero,one,two,three,four,five,six,seven,eight,nine], W) -> true ; W = A ).
