/** <module> `it is not the case that …` as a sentence of its own

    `it is not the case that <sentence>.` in a scenario: the sentence is
    neither proved nor assumed while the scenario is loaded, even where its
    template is `; unknown` (language.md §3, Negated Fact). In a knowledge
    base it is an integrity constraint, the same sentence as `it must not be
    true that …` (§3.3), in every language and in Logical English for LPS.

    Run with:  swipl -q -g run_tests -t halt testing/test_negated_fact.pl
*/

:- module(test_negated_fact, []).

:- use_module(library(plunit)).
:- use_module('../le_kbs').
:- use_module('../le_i18n').
:- use_module('../le_lps').

program(Extra, P) :-
    format(string(P), "the target language is: prolog.

the templates are:
    *a counterparty* is covered.
    *a counterparty* holds a banking licence.
    *a counterparty* is outside the water undertaker class; unknown.

the knowledge base k includes:
~w
a counterparty is covered if
    the counterparty holds a banking licence
    and the counterparty is outside the water undertaker class.

scenario open is:
    acme holds a banking licence.

scenario inside is:
    acme holds a banking licence.
    it is not the case that acme is outside the water undertaker class.

query q is:
    which counterparty is covered.
", [Extra]).

answers(P, S, As) :-
    le_kbs:load_text(P, test_negated_fact, KB),
    le_kbs:createSession(KB, SM), le_kbs:setScenarion(SM, S),
    findall(A, ( le_kbs:query(SM, q, I, _, _), le_kbs:canonical_string(I, A) ), As).

:- begin_tests(negated_fact).

test(an_unknown_is_assumed_where_nothing_is_said) :-
    program("", P), answers(P, open, As),
    assertion(As == ["acme is covered"]).

test(a_negated_fact_is_neither_proved_nor_assumed) :-
    program("", P), answers(P, inside, As),
    assertion(As == []).

test(in_the_knowledge_base_it_is_a_constraint) :-
    program("\nit is not the case that acme is outside the water undertaker class.\n", P),
    le_kbs:load_text(P, test_negated_fact, KB),
    assertion(\+ KB:le_issue(error, _, _, _, _, _)),
    assertion(clause(KB:le_constraint(_), _)),
    answers(P, open, As),
    assertion(As == []).

%   The two wordings of a constraint compile to the same clause.
test(both_wordings_of_a_constraint_are_one, [forall(member(Lang, [en, pt, es, fr, it, de]))]) :-
    le_i18n:kw_synonym_words(Lang, lps_must_not, W1), le_i18n:kw_synonym_words(Lang, not_the_case, W2), !,
    constraint_of(Lang, W1, C1), constraint_of(Lang, W2, C2),
    assertion(C1 =@= C2).

test(several_conditions_in_a_scenario_are_an_error) :-
    program("", P0),
    string_concat(P0, "\nscenario bad is:\n    it is not the case that\n        acme holds a banking licence\n        and acme is covered.\n", P),
    le_kbs:load_text(P, test_negated_fact, KB),
    assertion(KB:le_issue(error, negated_conditions_in_scenario, _, _, _, _)).

test(a_labelled_constraint_of_lps_in_either_wording) :-
    forall(member(W, ["it must not be true that", "it is not the case that"]),
           ( format(string(P), "the target language is: lps.~n~nthe maximum time is 3.~n~nthe actions are:~n    *a person* eats.~n    *a person* sleeps.~n~nthe knowledge base k includes:~n~nrule one_thing: ~w~n    a person eats~n    and the person sleeps.~n~n~w bob eats.~n", [W, W]),
             le_kbs:load_text(P, test_negated_fact, KB),
             findall(I, KB:le_issue(error, I, _, _, _, _), Is),
             assertion(Is == []),
             le_lps:le_lps_text(P, Text, _, _),
             findall(x, sub_string(Text, _, _, _, "d_pre("), Xs),
             assertion(Xs == [x, x]) )).

constraint_of(Lang, Words, C) :-
    atomic_list_concat(Words, ' ', W),
    kb_text(Lang, W, P),
    le_kbs:load_text(P, test_negated_fact, KB),
    clause(KB:le_constraint(_), B0), bare(B0, C).

%   Without the source positions, which the length of the wording moves.
bare(V, V) :- var(V), !.
bare(le_at(G0, _, _), G) :- !, bare(G0, G).
bare(T0, T) :- compound(T0), !, mapargs([A, B]>>bare(A, B), T0, T).
bare(A, A).

kb_text(L, W, P) :-
    kb_words(L, Opener, Templates, KB, Includes, And),
    format(string(P), "~w: prolog.~n~n~w:~n    *a* xa *b*.~n    *a* xb *b*.~n~n~w t ~w:~n~n~w~n    C xa D~n    ~w C xb D.~n",
           [Opener, Templates, KB, Includes, W, And]).

kb_words(L, O, T, K, I, A) :-
    once(le_i18n:language_opener(L, Os)), atomic_list_concat(Os, ' ', O),
    main(L, templates, T), main(L, kb_open, K), main(L, kb_include, I),
    ( L == en -> A = and ; member(L-A, [pt-e, es-y, fr-et, it-e, de-und]) ).

main(L, Key, W) :- once(le_i18n:kw_synonym_words(L, Key, Ws)), atomic_list_concat(Ws, ' ', W).

:- end_tests(negated_fact).
