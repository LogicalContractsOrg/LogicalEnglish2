/*  Tests of the constructs from the wordings of policies and laws
    (language.md §18) beyond the examples of
    examples/moreExamples/language/wordings/, whose scenarios the LE suite
    runs: the faults found while they were built.

    swipl -g run_tests -t halt testing/test_wordings.pl
*/
:- module(test_wordings, []).
:- use_module(library(plunit)).
:- use_module('../le_kbs').

load(File, KB) :- read_file_to_string(File, T, []), le_kbs:load_text(T, KB).

clause_body(KB, Head, Body) :- clause(KB:Head, Body).

issues(KB, Types) :- findall(T, KB:le_issue(_, T, _, _, _, _), Types).

passes(File) :-
    le_kbs:runTestsFor(File, test_file(_, Rs)), Rs \== [],
    forall(member(R, Rs), R = pass(_, _)).

:- begin_tests(wordings).

%   A plain `section … is:` ends the conditions of the section before it:
%   the rule after it has none of them (a choice point used to put off the
%   cleanup of the conditions).
test(section_marker_ends_conditions) :-
    load('testing/fixtures/le/section_conditions_end.le', KB),
    clause_body(KB, pays(_), B),
    assertion(\+ ( sub_term(S, B), compound(S), S = is_adult(_) )),
    assertion(passes('testing/fixtures/le/section_conditions_end.le')).

%   The rules of a chain are there each time the program is loaded (they
%   were added once per module, so a second load had none).
test(chain_rules_on_every_load) :-
    F = 'examples/moreExamples/language/wordings/chains.le',
    load(F, _), load(F, KB2),
    assertion(( current_predicate(KB2:N/2), sub_atom(N, _, _, _, indirectly),
                functor(H, N, 2), clause(KB2:H, _) )),
    assertion(passes(F)).

test(writeback_errors) :-
    load('testing/fixtures/le/writeback_errors.le', KB),
    issues(KB, Ts),
    assertion(memberchk(exception_unknown_rule, Ts)),
    assertion(memberchk(exception_cycle, Ts)).

%   French: `le moins élevé des montants suivants` is "the least of the
%   following", although its `moins` is also "less": a min, no max.
test(french_least_of) :-
    L = loc(0, 0),
    Ws = [le, moins, 'élevé', de, les, montants, suivants],    % `des` as the French reader reads it
    findall(word(W, L), member(W, Ws), Kw),
    append(Kw, [punctuation(':', L), word(plafond, L), punctuation(';', L), word('coût', L)], Tokens),
    le_i18n:with_le_language(fr, le_grammar:amount_expr_tokens(Tokens, Expr)),
    assertion(Expr = [word(min, _)|_]),
    assertion(\+ memberchk(word(max, _), Expr)).

%   Each phrase acts on all before it: `K less T or M, whichever is the
%   lesser` is min(max(K - T, 0), M) (it was max(K - T, 0) alone).
test(whichever_after_less) :-
    assertion(passes('testing/fixtures/le/amount_whichever_after_less.le')).

%   A template whose own words hold `up to` is read as that template, in a
%   head and in a condition, not as an amount phrase (it was, for
%   `the learner is repeating up to one full final year of T level`).
test(template_words_are_not_a_phrase) :-
    assertion(passes('testing/fixtures/le/template_words_up_to.le')).

%   `the heading is any of the following:` is the membership of the heading,
%   without the note for values that are not values.
test(value_list_after_is) :-
    F = 'testing/fixtures/le/value_list_after_is.le',
    load(F, KB),
    issues(KB, Ts),
    assertion(\+ memberchk(value_list_sentences, Ts)),
    assertion(passes(F)).

:- end_tests(wordings).
