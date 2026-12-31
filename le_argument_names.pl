/** <module> The names of the places in a translator's sentences

    A translator names the places of its templates after the fields of its
    source: `Driver(age, record)` became `there is a driver ... with age *an
    age* and record *a record*`, and a rule then said `with age an age and
    record a record`. One word was both part of what the sentence says and
    the name of the thing that fills it.

    The rule for every translator, applied to its Migration IR before the
    program is written (le_migration:write_migration/5):

      A place is never named with a word that the sentence already has.

    In a sentence that breaks the rule, the first of these that applies:

      1. A label that only repeats the name is left out: `*a party* archives
         the token *a token*` is `*a party* archives *a token*`, and `the
         person age of *a person*` is `the age of *a person*`. Not when the
         sentence would then have the words of another one of the program, or
         when a text the program quotes (a view, raw text) has the label.
      2. The place takes a more abstract name: `a number` or `a date` when
         every value the program puts there is one, `an amount` when its
         name is a word for money, and `a value` otherwise.
      3. The sentence stays, where the name is the type of the thing that
         it, or another sentence of the program, is about (`the coin owner
         of *a locked coin*`; `the employer of *a person* is *an employer*`,
         when the program also says `the address of *an employer*`): `a
         value` would say less. So it would after a preposition, where a
         thing is named and not the value of a field (`is related to *a
         household member*`). And so does a sentence with two or more places that
         would be `a value`: in `creates an iou with issuer *a value*, owner
         *a second value*, currency *a third value*` a reader has to count,
         and a repeated word is the lesser fault.

    `a number`, `a date`, `an amount` and the other names of a type of value
    (the class value_kind of i18n/keywords.csv, value_types of
    i18n/writer_words.csv) are never replaced: they are the abstract name
    already, and the forms and the checks of types read them. So `the
    calculation date is *a date*` stays. So does the sentence that says what
    something is, `*a person* is a person`.

    What is changed by 2 without a better name than `a value`, and what stays
    by 3, is returned as the sentences to review: the translation's ledger
    lists them, and a wording of the translator's own (a `.wording` file, a
    reviewed table) puts them right.

    A template of an included library is not touched: its words are not the
    translator's. Nor is a person's own program written back
    (le_writer:le_write_kb/2), which does not come through here.
*/

:- module(le_argument_names, [
    argument_names/3,            % +Program0, -Program, -Review
    argument_names/4,            % +Program0, +Options, -Program, -Review
    repeated_names/2             % +TemplateText, -Names
  ]).

:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(option)).
:- use_module(library(assoc)).
:- use_module(le_i18n).
:- use_module(le_writer).

%!  argument_names(+Program0, -Program, -Review) is det.
%!  argument_names(+Program0, +Options, -Program, -Review) is det.
%
%   Program is the IR Program0 with the places of its templates named by the
%   rule above. Review lists what a person should look at: review(Text, Why),
%   Text the template as written, Why `value` (named `a value` for want of a
%   better name) or `repeated` (the word is still there twice). Options:
%   labels(false) leaves every label where it is. A header with
%   argument_names(false) is left as it is.
argument_names(P0, P, Review) :- argument_names(P0, [], P, Review).

argument_names(program(Header, Items), _, program(Header, Items), []) :-
    memberchk(argument_names(false), Header), !.
argument_names(program(Header, Items0), Options, program(Header, Items), Review) :-
    option(language(Lang), Header, en),
    once(le_i18n:with_le_language(Lang, le_argument_names:named_items(Options, Items0, Items, Review))).

named_items(Options, Items0, Items, Review) :-
    findall(I-T, ( nth1(I, Items0, Item), item_text(Item, T) ), Texts0),
    maplist([I-T, I-P]>>text_parts(T, P), Texts0, Parts0),
    entities(Parts0, Entities),
    (   option(labels(false), Options)
    ->  Parts1 = Parts0
    ;   quoted_text(Items0, Quoted),
        without_labels(Parts0, Items0, Entities, Quoted, Parts1)
    ),
    (   member(_-P1, Parts1), repeated_places(P1, _, [_|_])
    ->  item_values(Items0, Values)
    ;   empty_assoc(Values)
    ),
    subjects(Parts1, Subjects), append(Entities, Subjects, Things),
    abstract_all(Parts1, Items0, Things, Values, Parts, Reviews),
    append(Reviews, Review0), list_to_set(Review0, Review),
    list_to_assoc(Parts0, A0), list_to_assoc(Parts, A),
    renamed_items(Items0, 1, A0, A, Items).

%   The declarations whose words are the translator's own.
item_text(Item, Text) :-
    declaration(Item, _, Text, Adds),
    \+ memberchk(included, Adds).

declaration(Item, F, Text, Adds) :-
    compound(Item), Item =.. [K, F, Text|More],
    memberchk(K, [template, function, fluent, event, action]),
    ( More = [Adds] -> is_list(Adds) ; More == [], Adds = [] ),
    ( string(Text) ; atom(Text) ), !.

declared_functor(F/_, F) :- !.
declared_functor(F, F).

		 /*******************************
		 *       A TEMPLATE'S TEXT      *
		 *******************************/

%   text_parts(+Text, -Parts): words(String) and place(String) in turn.
text_parts(Text, Parts) :-
    atomic_list_concat(Bits, '*', Text),
    text_parts_(Bits, words, Parts), !.

text_parts_([], _, []).
text_parts_([B|Bs], words, [words(B)|Ps]) :- text_parts_(Bs, place, Ps).
text_parts_([B|Bs], place, [place(B)|Ps]) :- text_parts_(Bs, words, Ps).

parts_text(Parts, Text) :-
    maplist([P, B]>>( P = words(B) ; P = place(B) ), Parts, Bits), !,
    atomic_list_concat(Bits, '*', Text0),
    normalize_space(string(Text), Text0).

%   The words of a phrase, in lower case; and as they are compared, a plural
%   `s` left out.
phrase_words(Phrase, Ws) :-
    string_lower(Phrase, L), string_codes(L, Cs0),
    maplist([C, D]>>( ( code_type(C, alnum) ; C =:= 0'\' ) -> D = C ; D = 0'\s ), Cs0, Cs),
    string_codes(S, Cs), split_string(S, " ", " ", Ss0),
    exclude(==(""), Ss0, Ss), maplist([X, A]>>atom_string(A, X), Ss, Ws).

stem(W, S) :- ( atom_concat(S0, s, W), atom_length(S0, N), N >= 3 -> S = S0 ; S = W ).

%   The words of a place's name that name something: not its article, nor
%   `second`, `new`, `of`.
name_words(Name, Ws) :-
    phrase_words(Name, Ws0),
    exclude(joining_word, Ws0, Ws1),
    ( Ws1 == [] -> Ws = [] ; exclude(qualifying_word, Ws1, Ws2), ( Ws2 == [] -> Ws = Ws1 ; Ws = Ws2 ) ).

joining_word(W) :-
    ( le_i18n:class_member(article, W) ; le_i18n:class_member(connective_heuristic, W) ), !.
qualifying_word(W) :- le_i18n:class_member(qualifier, W), !.

%!  repeated_names(+Text, -Names) is det.
%
%   The names of the places of a template that share a word with the
%   template's own words, whatever the rule above makes of them.
repeated_names(Text, Names) :-
    text_parts(Text, Parts),
    own_words(Parts, Own),
    findall(N, ( member(place(N), Parts), shares_word(N, Own) ), Names).

own_words(Parts, Own) :-
    findall(S, ( member(words(W), Parts), phrase_words(W, Ws), member(X, Ws),
                 \+ joining_word(X), stem(X, S) ), Own0),
    sort(Own0, Own).

shares_word(Name, Own) :-
    name_words(Name, Ws), member(W, Ws), stem(W, S), memberchk(S, Own), !.

%   The places that break the rule: I-Name, I the part's number.
repeated_places(Parts, Own, Places) :-
    own_words(Parts, Own),
    findall(I-N, ( nth1(I, Parts, place(N)), shares_word(N, Own), \+ value_type(N) ), Places).

%   A name that is the type of a value is the abstract name already.
value_type(Name) :-
    name_words(Name, [W]),
    ( le_i18n:class_member(value_kind, W) ; writer_words(value_types, Ws), memberchk(W, Ws) ), !.

writer_words(Key, Ws) :-
    le_writer:writer_word(Key, Cell), atomic_list_concat(Ws, '|', Cell).

%   The nouns the program declares as kinds of thing: `*a person* is a person`,
%   `*a token* is a token with owner ...`.
entities(Parts, Entities) :-
    findall(Ws, ( member(_-[_, place(N), words(W)|_], Parts), membership(N, W, Ws) ), Es0),
    sort(Es0, Entities).

%   The nouns some sentence of the program is about: `*a company* owns ...`,
%   `the address of *a company* is ...`.
subjects(Parts, Subjects) :-
    findall(Ws, ( member(_-P, Parts), P = [_, place(N)|_], subject_place(P, 2), name_words(N, Ws), Ws \== [] ), Ss0),
    sort(Ss0, Subjects).

membership(Name, Words, Ws) :-
    name_words(Name, Ws), Ws \== [],
    phrase_words(Words, [Is|Rest0]), le_i18n:class_member(copula, Is),
    ( Rest0 = [A|Rest], le_i18n:class_member(article, A) -> true ; Rest = Rest0 ),
    append(Ws, _, Rest), !.

is_membership([words(B), place(N), words(W)|_]) :-
    normalize_space(string(""), B), membership(N, W, _).

		 /*******************************
		 *     1. REPEATED LABELS       *
		 *******************************/

%   Every label that can go, in one step, so that two sentences which would
%   become the same both keep theirs.
without_labels(Parts0, Items, Entities, Quoted, Parts) :-
    maplist(short_form(Entities, Quoted), Parts0, Short),
    %  the words of every other declaration, an included library's too
    findall(K, ( member(It, Items), declaration(It, _, T, As), memberchk(included, As),
                 text_parts(T, P), words_key(P, K) ), Lib),
    findall(K, ( member(_-P, Short), words_key(P, K) ), Ks0),
    findall(K, ( member(_-P, Parts0), words_key(P, K) ), Ks1),
    append([Lib, Ks0], Taken0), msort(Taken0, Taken),
    maplist(chosen_form(Taken, Ks1), Parts0, Short, Parts).

chosen_form(_, _, I-P, I-P, I-P) :- !.
chosen_form(Taken, Olds, I-P0, I-P, I-Q) :-
    words_key(P, K),
    (   selectchk(K, Taken, Rest), \+ memberchk(K, Rest), \+ memberchk(K, Olds)
    ->  Q = P
    ;   Q = P0
    ).

words_key(Parts, Key) :-
    maplist([P, K]>>( P = words(W) -> phrase_words(W, K) ; K = '*' ), Parts, Key).

short_form(Entities, Quoted, I-P0, I-P) :-
    (   \+ is_membership(P0),
        repeated_places(P0, _, Places), Places \== [],
        short_form_(P0, Places, Entities, P1), P1 \== P0,
        says_something(P1),
        \+ quoted_words(P0, Quoted)
    ->  P = P1
    ;   P = P0
    ).

short_form_(P0, Places, Entities, P) :-
    foldl(drop_label(Entities), Places, P0, P).

%   `the token *a token*`, `step *a step* ends`: the label just before the
%   place, at the start of the sentence or after `the`. A label after `with`,
%   `and`, a comma says which place it is, and stays. And `the person age of
%   *a person*`: the name at the start of the phrase.
drop_label(_Entities, I-Name, P0, P) :-
    name_words(Name, Ns), Ns \== [],
    J is I - 1, nth1(J, P0, words(W0)),
    split_words(W0, Toks0),
    (   append(Before, Lab, Toks0), Lab \== [], maplist([T, A]>>( string_lower(T, L), atom_string(A, L) ), Lab, Ns)
    ->  (   append(Before1, [The], Before), definite(The)
        ->  true
        ;   Before == [], J =:= 1
        ->  Before1 = []
        ;   fail
        )
    ;   J =:= 1, Toks0 = [The|Rest], definite(The),
        append(Lab, After, Rest), Lab \== [], maplist([T, A]>>( string_lower(T, L), atom_string(A, L) ), Lab, Ns),
        append(Mid, [Of], After), Mid \== [], atom_string(OfA, Of), joining_word(OfA),
        \+ le_i18n:class_member(copula, OfA),
        Before1 = [The|After]
    ), !,
    atomic_list_concat(Before1, ' ', W1),
    ( J > 1 -> Lead = " " ; Lead = "" ),
    ( Before1 == [] -> W = Lead ; atomic_list_concat([Lead, W1, " "], W2), atom_string(W2, W) ),
    nth1(J, P0, _, R0), nth1(J, P1, words(W), R0),
    %  `the coin owner of the coin *a coin*` loses one label, not two
    P = P1.
drop_label(_, _, P, P).

definite(T) :- string_lower(T, L), atom_string(A, L), le_i18n:class_member(definite_article, A), !.

split_words(W, Ts) :- split_string(W, " \t\n", " \t\n", Ts0), exclude(==(""), Ts0, Ts).

%   What is left still says something: a word that is more than `is`, `of`.
says_something(Parts) :-
    member(words(W), Parts), phrase_words(W, Ws), member(X, Ws),
    \+ joining_word(X), \+ le_i18n:class_member(copula, X), \+ le_i18n:class_member(ignorable, X), !.

%   The texts of the program that repeat its sentences as they are.
quoted_text(Items, Quoted) :-
    findall(S, ( member(I, Items), quoting(I, X), format(string(S0), "~w", [X]), string_lower(S0, S) ), Ss),
    atomic_list_concat(Ss, '\n', Quoted).

quoting(raw(T), T).
quoting(view(_, Ss), T) :- ( is_list(Ss) -> member(T, Ss) ; T = Ss ).
quoting(residue(_, Os), Os).
quoting(scenario(_, Ls, _), T) :- member(L, Ls), ( L = raw(T) ; L = pending(_, raw(T)) ).

quoted_words(Parts, Quoted) :-
    Quoted \== '',
    findall(W, ( member(words(W0), Parts), string_lower(W0, W1), normalize_space(string(W), W1), W \== "" ), Ws),
    Ws \== [],
    forall(member(W, Ws), sub_atom(Quoted, _, _, _, W)).

		 /*******************************
		 *   2 AND 3. ABSTRACT NAMES    *
		 *******************************/

abstract_all([], _, _, _, [], []).
abstract_all([I-P0|Ps0], Items, Es, Vs, [I-P|Ps], [R|Rs]) :-
    (   is_membership(P0)
    ->  P = P0, R = []
    ;   repeated_places(P0, _, Places),
        nth1(I, Items, Item), declaration(Item, F0, _, _), declared_functor(F0, F),
        findall(K, nth1(K, P0, place(_)), Ks), length(Ks, N),
        foldl(abstract_place(any, Es, Vs, F, N, Ks), Places, P0-[], P1-R1),
        (   include(==(value), R1, [_, _|_])
        ->  foldl(abstract_place(typed, Es, Vs, F, N, Ks), Places, P0-[], P-R0)
        ;   P = P1, R0 = R1
        ),
        sort(R0, Whys), parts_text(P, T), findall(review(T, W), member(W, Whys), R)
    ),
    abstract_all(Ps0, Items, Es, Vs, Ps, Rs).

%   Which: `any` name, or only a `typed` one (`a number`, `a date`, `an
%   amount`), a place that has none keeping its own.
abstract_place(Which, Entities, Values, F, N, Ks, K-Name, P0-R0, P-R) :-
    name_words(Name, Ws),
    (   ( memberchk(Ws, Entities) ; subject_place(P0, K) ; kind_label(P0, K, Ws) )
    ->  P = P0, R = [repeated|R0]
    ;   nth1(A, Ks, K),
        ( get_assoc(F/N, Values, Cols), nth1(A, Cols, Seen) -> true ; Seen = none ),
        abstract_noun(Ws, Seen, Noun, Why),
        (   Why == value, ( Which == typed ; after_preposition(P0, K) )
        ->  P = P0, R = [repeated|R0]
        ;   free_name(Noun, P0, New),
            nth1(K, P0, _, Rest), nth1(K, P, place(New), Rest),
            ( Why == none -> R = R0 ; R = [Why|R0] )
        )
    ).

%   The thing the sentence is about: its first place, when the sentence
%   opens with it (`*a minter* removes ...`) or with a phrase that belongs to
%   it (`the coin owner of *a coin* is ...`).
subject_place(Parts, K) :-
    K =:= 2, Parts = [words(W), place(Name)|Rest],
    phrase_words(W, Ws),
    name_words(Name, Ns0),
    (   ( Ws == [] ; Ws == Ns0 ) -> true
    ;   last(Ws, Of), \+ le_i18n:class_member(copula, Of), joining_word(Of), name_words(Name, Ns), \+ append(_, Ns, Ws),
        member(place(_), Rest)
    ), !.

%   `the household of *a household* has ...`, `is related to *a household
%   member*`: what follows `of`, `to`, `for` is a thing; a field's value
%   follows its label (`with tier *a tier*`) or a verb (`is *a tier*`).
after_preposition(Parts, K) :-
    J is K - 1, nth1(J, Parts, words(W)), phrase_words(W, Ws), last(Ws, P),
    joining_word(P), \+ le_i18n:class_member(copula, P), \+ le_i18n:class_member(article, P), !.

%   `archives the token *a token*`, where the label could go but for another
%   sentence of the same words, or a text that quotes it: the label says what
%   kind of thing is there. So does one after a contraction that holds the
%   article (`du contrat *un contrat*`).
kind_label(Parts, K, Ns) :-
    J is K - 1, nth1(J, Parts, words(W)), phrase_words(W, Ws),
    append(Before, Ns, Ws), last(Before, The),
    (   le_i18n:class_member(definite_article, The)
    ->  nth1(K, Parts, place(N)),
        drop_label([], K-N, Parts, Short), says_something(Short)
    ;   le_i18n:le_active_language(Lang),
        le_i18n:language_param(Lang, contractions, Cs), memberchk(The-_, Cs)
    ), !.

abstract_noun(_, number, Noun, none) :- !, le_writer:writer_word(type_number, Noun).
abstract_noun(_, date, Noun, none) :- !, le_writer:writer_word(type_date, Noun).
abstract_noun(Ws, Seen, Noun, none) :-
    Seen == none, last(Ws, W), le_i18n:class_member(money_type, W), !,
    once(writer_words(value_types, [Noun|_])).
abstract_noun(_, _, Noun, value) :- le_writer:writer_word(type_value, Noun).

%   `a value`, and `a second value` where the sentence has one.
free_name(Noun, Parts, Name) :-
    findall(N, ( member(place(N0), Parts), phrase_words(N0, Ws), atomic_list_concat(Ws, ' ', N) ), Used),
    between(1, 20, I),
    (   I =:= 1 -> Phrase = Noun
    ;   le_writer:ordinal(I, Noun, Ord) -> format(atom(Phrase), '~w ~w', [Ord, Noun])
    ;   format(atom(Phrase), '~w ~w', [Noun, I])
    ),
    le_writer:article_for(Noun, Phrase, Art),
    format(atom(Name), '~w ~w', [Art, Phrase]),
    \+ memberchk(Name, Used), !.

%   What the program's own literals put in each place: F/N to a list of
%   `none` (nothing but variables), `number`, `date` or `other`.
item_values(Items, Values) :-
    empty_assoc(A0),
    foldl(term_values, Items, A0, Values).

term_values(T, A, A) :- ( var(T) ; atomic(T) ), !.
term_values(T, A0, A) :-
    T =.. [F|Args],
    (   date_term(T) -> A = A0
    ;   maplist(value_kind, Args, Ks), length(Args, N),
        (   get_assoc(F/N, A0, Ks0)
        ->  maplist(join_kind, Ks0, Ks, Ks1), ( Ks1 == Ks0 -> A1 = A0 ; put_assoc(F/N, A0, Ks1, A1) )
        ;   put_assoc(F/N, A0, Ks, A1)
        ),
        foldl(term_values, Args, A1, A)
    ).

date_term(date(_, _, _)).
date_term(date(_, _, _, _, _, _, _, _, _)).

value_kind(V, none) :- var(V), !.
value_kind(V, number) :- number(V), !.
value_kind(V, date) :- date_term(V), !.
value_kind(V, date) :- atom(V), atom_length(V, 10), catch(parse_time(V, iso_8601, _), _, fail), !.
value_kind(_, other).

join_kind(none, K, K) :- !.
join_kind(K, none, K) :- !.
join_kind(K, K, K) :- !.
join_kind(_, _, other).

		 /*******************************
		 *       THE ITEMS AGAIN        *
		 *******************************/

renamed_items([], _, _, _, []).
renamed_items([Item0|Items0], I, A0, A, [Item|Items]) :-
    (   get_assoc(I, A0, P0), get_assoc(I, A, P), P0 \== P
    ->  parts_text(P, Text),
        Item0 =.. [K, F, _|More0],
        findall(O-N, ( nth1(J, P0, place(O)), nth1(J, P, place(N)), O \== N ), Pairs),
        maplist(renamed_additions(Pairs), More0, More),
        Item =.. [K, F, Text|More]
    ;   Item = Item0
    ),
    I1 is I + 1,
    renamed_items(Items0, I1, A0, A, Items).

%   The other wordings of the sentence name the same places.
renamed_additions(Pairs, Adds0, Adds) :-
    maplist(renamed_addition(Pairs), Adds0, Adds).

renamed_addition(Pairs, Add0, Add) :-
    compound(Add0), Add0 =.. [K, T0], memberchk(K, [opposite, synonym]),
    ( atom(T0) ; string(T0) ), !,
    text_parts(T0, Ps0),
    maplist(renamed_place(Pairs), Ps0, Ps),
    parts_text(Ps, T), Add =.. [K, T].
renamed_addition(_, Add, Add).

renamed_place(Pairs, place(O), place(N)) :-
    member(O1-N, Pairs), atom_string(O, S), atom_string(O1, S), !.
renamed_place(_, P, P).
