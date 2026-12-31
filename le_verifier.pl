/** <module> Logical English Verifier
    
    This module performs load-time verifications on a Logical English knowledge base.
    It checks for missing templates, undefined predicates, untested predicates,
    rules without variables, and other potential issues.
*/

:- module(le_verifier, [verify/2, verify/3, print_issue/1, is_intensional/3, find_in_body/2,
                        unmatched_sentences/3, slot_values/5, slot_open/4, with_rule_index/2,
                        read_by_a_rule/3, fact_value_warnings/3]).

:- use_module(le_kbs, [is_system_predicate/1, run_one_test/3, canonical_string/2, ensure_kb_language/1]).
:- use_module(le_i18n).
:- use_module(le_system_templates, [le_system_template/1]).
:- use_module(le_scasp, []).
:- use_module(le_documents, []).
:- use_module(le_views, []).
:- use_module(le_sheet_cells, []).
:- use_module(le_background, []).   % the checks of a facts background
:- use_module(library(ordsets)).
:- use_module(library(assoc)).
:- use_module(library(rbtrees)).
:- use_module(library(isub)).

%!  verify(+KBModule:atom, -Issues:list) is det.
%
%   Performs load-time verifications on a Logical English knowledge base.
verify(KB, Issues) :-
    verify(KB, [], Issues).

%!  verify(+KBModule:atom, +Options:list, -Issues:list) is det.
%
%   As verify/2. With Option skip_tests, the expected-answer tests embedded in
%   the KB are not run (the failed_test check is skipped): running them means
%   answering every test query, which can take tens of seconds on large KBs —
%   far too slow for callers that only need the cheap static checks, such as
%   the example-listing endpoints.
verify(KB, Options, Issues) :-
    ensure_kb_language(KB),
    nb_setval(le_query_reachable, none),       % computed once per verification
    nb_setval(le_body_functors, none),         % likewise (template_used/3)
    nb_setval(le_template_used, none),
    nb_setval(le_view_functors, none),         % likewise (template_used/3)
    nb_setval(le_used_template_labels, none),  % likewise (shadowing_templates/3)
    %  the budget is this verification's: a test run after it (runTestsFor,
    %  in the same thread) has none
    setup_call_cleanup(
        tests_budget_start,
        ( setof(Issue, guarded_check_issue(KB, Options, Issue), Issues) -> true; Issues = [] ),
        nb_setval(le_tests_deadline, none)).

%   Each check on its own: a check that throws loses its own issues, never
%   the others'. One check once threw on a program with the template
%   `*a property* is *a property kind*` (Prolog's is/2) and the setof above
%   then reported NOTHING, so the program looked clean while every one of its
%   tests stopped with a run-time error, and no repair round was told why.
guarded_check_issue(KB, Options, Issue) :-
    clause(check_issue(KB, Options, Issue), Body),
    catch(Body, E,
          ( E = time_limit_exceeded -> throw(E)
          ; print_message(warning, format("A verifier check failed and was skipped: ~q", [E])),
            fail )).

% The embedded tests a verification runs (failed_test below) share a time
% budget, prolog flag le_verify_tests_seconds (default 5): a program with many
% scenarios is not held up running all of them each time it is loaded — the
% editor loads it at every change. The tests left over are reported once
% (tests_not_run); the test runner (runTests, runTestsFor) runs them all.
:- create_prolog_flag(le_verify_tests_seconds, 5, [type(integer), keep(true)]).

tests_budget_start :-
    current_prolog_flag(le_verify_tests_seconds, Budget),
    get_time(Now), Deadline is Now + Budget,
    nb_setval(le_tests_deadline, Deadline),
    nb_setval(le_tests_skipped, 0).

% True while the budget lasts; past it, counts the test as not run and fails.
test_in_budget :-
    (   nb_current(le_tests_deadline, Deadline), number(Deadline)
    ->  get_time(Now),
        (   Now =< Deadline
        ->  true
        ;   nb_getval(le_tests_skipped, N0), N is N0 + 1, nb_setval(le_tests_skipped, N),
            fail
        )
    ;   true
    ).

check_issue(KB, _, Issue) :- missing_template(KB, Issue).
check_issue(KB, _, Issue) :- undefined_predicate(KB, Issue).
check_issue(KB, _, Issue) :- negated_unknown(KB, Issue).
check_issue(KB, _, Issue) :- suspicious_is_a(KB, Issue).
check_issue(KB, _, Issue) :- suspicious_is(KB, Issue).
check_issue(KB, _, Issue) :- defined_scenario_element(KB, Issue).
check_issue(KB, _, Issue) :- untested_predicate(KB, Issue).
check_issue(KB, _, Issue) :- rule_without_variables(KB, Issue).
check_issue(KB, _, Issue) :- facts_rules_ratio(KB, Issue).
check_issue(KB, Options, Issue) :- \+ memberchk(skip_tests, Options), query_cannot_give_expected(KB, Issue).
check_issue(KB, Options, Issue) :- \+ memberchk(skip_tests, Options), failed_test(KB, Issue).
check_issue(KB, Options, Issue) :- \+ memberchk(skip_tests, Options), tests_not_run(KB, Issue).
check_issue(KB, _, Issue) :- redefined_system_template(KB, Issue).
check_issue(KB, _, Issue) :- builtin_template(KB, Issue).
check_issue(KB, _, Issue) :- template_without_arguments(KB, Issue).
check_issue(KB, _, Issue) :- unbound_aggregate_variable(KB, Issue).
check_issue(KB, _, Issue) :- single_variable_fact(KB, Issue).
check_issue(KB, _, Issue) :- detached_condition(KB, Issue).
check_issue(KB, _, Issue) :- restated_cases_rule(KB, Issue).
check_issue(KB, _, Issue) :- negation_only_variable(KB, Issue).
check_issue(KB, _, Issue) :- unnamed_conclusion_variable(KB, Issue).
check_issue(KB, _, Issue) :- article_variant_constant(KB, Issue).
check_issue(KB, _, Issue) :- negation_in_name(KB, Issue).
check_issue(KB, _, Issue) :- unread_condition(KB, Issue).
check_issue(KB, _, Issue) :- variable_with_more_words(KB, Issue).
check_issue(KB, _, Issue) :- name_like_number(KB, Issue).
check_issue(KB, _, Issue) :- comparison_of_names(KB, Issue).
check_issue(KB, _, Issue) :- near_variable_name(KB, Issue).
check_issue(KB, _, Issue) :- homonym_templates(KB, Issue).
check_issue(KB, _, Issue) :- single_variable_scenario_fact(KB, Issue).
check_issue(KB, _, Issue) :- unmarked_meta_template(KB, Issue).
check_issue(KB, _, Issue) :- non_stratified(KB, Issue).
check_issue(KB, _, Issue) :- unused_template(KB, Issue).
check_issue(KB, _, Issue) :- unconsumed_facts(KB, Issue).
check_issue(KB, _, Issue) :- judged_with_rules(KB, Issue).
check_issue(KB, _, Issue) :- judgment_without_provenance(KB, Issue).
check_issue(KB, _, Issue) :- fact_without_provenance(KB, Issue).
check_issue(KB, _, Issue) :- service_undeclared(KB, Issue).
check_issue(KB, _, Issue) :- quote_not_found(KB, Issue).
check_issue(KB, _, Issue) :- text_not_read(KB, Issue).
check_issue(KB, _, Issue) :- unread_value(KB, Issue).
check_issue(KB, _, Issue) :- mistyped_value(KB, Issue).
check_issue(KB, _, Issue) :- le_views:view_issue(KB, Issue).
check_issue(KB, _, Issue) :- le_sheet_cells:cells_issue(KB, Issue).
check_issue(KB, _, Issue) :- memorable_under_negation(KB, Issue).
check_issue(KB, _, Issue) :- memorable_calls_prolog(KB, Issue).
check_issue(KB, _, Issue) :- le_background:background_issue(KB, Issue).

% --- A value no rule reads, and one they do read is close ---
% A scenario fact puts a constant where the program's rules test constants —
% "the fabric construction of X is knit" where the rules read knitted, woven,
% nonwoven, felt, lace — and the program mentions that constant nowhere: no
% rule, fact or table row can ever match it, and the query just fails. When a
% value the rules read is close to it (a variant, a misspelling: knit and
% knitted, polyster and polyester), the fact is reported with those values.
% A value the program mentions anywhere (in a list, a table cell, another
% rule) is never reported; nor is one like none of the values read — a name,
% or a free description the program deliberately does not interpret ("the
% principal use of X is protecting a mobile phone").
unread_value(KB, issue(unread_value, Description, Fix, Start, End)) :-
    current_predicate(KB:scenario/2),
    once(KB:scenario(_, _)),
    program_constants(KB, Known),
    findall(c(F/A/I, V, Head, S, E),
            ( KB:scenario(_, Terms),
              member(fact_with_source(Head, S, E), Terms),
              compound(Head), Head \= (_ :- _),
              functor(Head, F, A), \+ sub_atom(F, 0, _, _, le_),
              arg(I, Head, V), atom(V),
              \+ get_assoc(V, Known, _),
              % "policy level 1 is a policy level": a type the program
              % declares (a placeholder's type), not a value its rules test.
              \+ ( F == is_a, I == 2, current_predicate(KB:le_type/1), KB:le_type(V) ) ),
            Candidates),
    Candidates \== [],
    findall(Slot, member(c(Slot, _, _, _, _), Candidates), Slots0),
    sort(Slots0, Slots),
    with_rule_index(KB,
        findall(Slot-Values,
                ( member(Slot, Slots), Slot = F/A/I,
                  % a template named like one of Prolog's own predicates
                  % (builtin_template) has no clauses to read
                  catch(slot_values(KB, F, A, I, Values), _, fail), Values \== [] ),
                Read)),
    member(c(Slot, V, Head, Start, End), Candidates),
    memberchk(Slot-Values, Read),
    nearest_values(V, Values, Nearest),
    Nearest = [_|_],
    fact_le_text(KB, Head, Text),
    shown_values(Values, Shown),
    le_i18n:le_msg(unread_value_desc, [value-V, text-Text, values-Shown], Description),
    atomic_list_concat(Nearest, ', ', Suggestion),
    le_i18n:le_msg(unread_value_fix, [suggestion-Suggestion], Fix).

% --- A number written as text, or text written as a number ---
% "the claims of policy 1 is "2"" where the rules compare that place with the
% NUMBER 2 (or "... is 2" where they read the text "2"): the fact looks right
% and reads right, and no rule can ever match it — the query silently takes
% another branch. Reported whenever the rules read the value in the other form
% and never in the one written.
mistyped_value(KB, issue(mistyped_value, Description, Fix, Start, End)) :-
    current_predicate(KB:scenario/2),
    once(KB:scenario(_, _)),
    findall(Head-(S-E),
            ( KB:scenario(_, Terms),
              member(fact_with_source(Head, S, E), Terms) ),
            Facts),
    Facts \== [],
    pairs_keys(Facts, Heads),
    fact_value_warnings(KB, Heads, Warnings),
    member(w(mistyped, Head, _, Description, Fix), Warnings),
    memberchk(Head-(Start-End), Facts).

%!  fact_value_warnings(+KB, +Heads, -Warnings) is det.
%
%   The values of the facts Heads that no rule can read where they stand:
%   w(mistyped, Head, Value, Description, Fix) for a number written as text or
%   text written as a number (see mistyped_value/2), and w(unread, ...) for a
%   constant the rules never read when one they do read is close
%   (unread_value/2). For facts that are not a scenario of the program — a
%   custom scenario typed in a screen — so that a screen can say so before it
%   answers.
fact_value_warnings(KB, Heads, Warnings) :-
    findall(c(F/A/I, V, Head),
            ( member(Head, Heads), compound(Head), Head \= (_ :- _),
              functor(Head, F, A), \+ sub_atom(F, 0, _, _, le_),
              arg(I, Head, V), ( string(V) ; number(V) ; atom(V) ) ),
            Candidates),
    (   Candidates == []
    ->  Warnings = []
    ;   findall(Slot, member(c(Slot, _, _), Candidates), Slots0),
        sort(Slots0, Slots),
        with_rule_index(KB,
            findall(Slot-Values,
                    ( member(Slot, Slots), Slot = F/A/I,
                      catch(slot_values_typed(KB, F, A, I, Values), _, fail), Values \== [] ),
                    Read)),
        program_constants(KB, Known),
        findall(W, ( member(c(Slot, V, Head), Candidates),
                     memberchk(Slot-Values, Read),
                     value_warning(KB, Known, Head, V, Values, W) ),
                Warnings0),
        sort(Warnings0, Warnings)
    ).

value_warning(KB, _, Head, V, Values, w(mistyped, Head, V, Description, Fix)) :-
    other_form(V, Other),
    \+ ( member(X, Values), same_value(X, V) ),
    member(X, Values), same_value(X, Other), !,
    fact_le_text(KB, Head, Text),
    value_text(V, VT), value_text(Other, OT),
    ( number(Other) -> Msg = mistyped_number_desc ; string(Other) -> Msg = mistyped_text_desc ; Msg = mistyped_name_desc ),
    le_i18n:le_msg(Msg, [value-VT, text-Text, other-OT], Description),
    le_i18n:le_msg(mistyped_value_fix, [other-OT], Fix).
value_warning(KB, Known, Head, V, Values0, w(unread, Head, V, Description, Fix)) :-
    atom(V), \+ get_assoc(V, Known, _),
    exclude(number, Values0, Values),
    nearest_values(V, Values, Nearest), Nearest = [_|_],
    fact_le_text(KB, Head, Text),
    shown_values(Values, Shown),
    le_i18n:le_msg(unread_value_desc, [value-V, text-Text, values-Shown], Description),
    atomic_list_concat(Nearest, ', ', Suggestion),
    le_i18n:le_msg(unread_value_fix, [suggestion-Suggestion], Fix).

%   the same value in another form: "2" and 2, SG and "SG"
other_form(V, N) :- string(V), catch(number_string(N, V), _, fail), !.
other_form(V, N) :- atom(V), catch(atom_number(V, N), _, fail), !.
other_form(N, S) :- number(N), number_string(N, S).
other_form(V, S) :- atom(V), atom_string(V, S).
other_form(S, V) :- string(S), atom_string(V, S).

same_value(X, Y) :- number(X), number(Y), !, X =:= Y.
same_value(X, Y) :- string(X), string(Y), !, X == Y.
same_value(X, Y) :- atom(X), atom(Y), !, X == Y.

value_text(V, T) :- string(V), !, format(atom(T), '"~w"', [V]).
value_text(V, T) :- format(atom(T), '~w', [V]).

% Every atom the program's own rules, facts and decision-table rows mention —
% not its scenarios, whose values are what is being checked.
program_constants(KB, Known) :-
    findall(C,
            (   current_predicate(KB:P/N),
                \+ le_kbs:is_system_predicate(P/N),
                functor(G, P, N),
                catch(clause(KB:G, B), _, fail),
                term_atom((G :- B), C)
            ;   current_predicate(KB:le_table_row/6),
                KB:le_table_row(_, _, _, Cells, _, _),
                term_atom(Cells, C)
            ),
            Cs0),
    sort(Cs0, Cs),
    findall(C-true, member(C, Cs), Pairs),
    list_to_assoc(Pairs, Known).

term_atom(T, C) :- atom(T), !, C = T.
term_atom(T, C) :- compound(T), T =.. [_|Args], member(A, Args), term_atom(A, C).

% the values most like V (letter-for-letter similarity), best first
nearest_values(V, Values, Nearest) :-
    findall(D-W, ( member(W, Values), atom(W),
                   catch(isub(V, W, D, [normalize(true)]), _, fail), D >= 0.6 ), Scored),
    sort(1, @>=, Scored, Sorted),
    findall(W, member(_-W, Sorted), Ws),
    ( length(Ws, N), N > 3 -> length(Nearest, 3), append(Nearest, _, Ws) ; Nearest = Ws ).

shown_values(Values, Shown) :-
    length(Values, N),
    (   N > 12
    ->  length(Some, 12), append(Some, _, Values),
        atomic_list_concat(Some, ', ', S0),
        format(atom(Shown), "~w, ... (~w in all)", [S0, N])
    ;   atomic_list_concat(Values, ', ', Shown)
    ).

% --- Quotations, `confer "..."` (docs/user/reference/language.md §15.5, §17.1) ---
% A fact or rule cites a passage of a document ("as stated in <document> at
% "<quotation>"") and the program says where the document's text is, in a
% file beside it ("the text of <document> is at "sources/x.txt""): the
% quotation must be in that text (white space and letter case aside). Texts
% at URLs are not fetched to verify.
% A document that the program quotes and whose text it gives in a file, but
% the file cannot be read (it is missing, or outside the program's folder):
% said once, on the first quotation, instead of leaving its quotations
% unchecked in silence.
text_not_read(KB, Issue) :-
    current_predicate(KB:le_text_at/2),
    ( current_predicate(KB:le_program_base/1), KB:le_program_base(Base) -> true ; Base = (-) ),
    KB:le_text_at(Doc, Address0),
    atom_string(Address0, Address),
    \+ le_documents:is_url(Address),
    once(quoted_citation(KB, Doc1, _, Start, End, _)),
    once(( quoted_citation(KB, Doc1, _, Start, End, _), le_provenance:same_document(Doc, Doc1) )),
    catch(( le_documents:document_text(Address, Base, [], _) -> Why = none ; Why = "it cannot be read" ),
          E, text_error_why(E, Why)),
    Why \== none,
    le_i18n:le_msg(text_not_read_desc, [document-Doc, address-Address, why-Why], Description),
    le_i18n:le_msg(text_not_read_fix, [], Fix),
    Issue = issue(text_not_read, Description, Fix, Start, End).

text_error_why(error(document_error(Why), _), Why) :- !.
text_error_why(error(existence_error(_, _), _), "the file does not exist") :- !.
text_error_why(E, Why) :- message_to_codes(E, Why) -> true ; term_string(E, Why).

message_to_codes(E, Why) :- catch(message_to_codes(E, [], Cs), _, fail), string_codes(Why, Cs).

quote_not_found(KB, Issue) :-
    current_predicate(KB:le_text_at/2),
    findall(c(Doc, Quote, Start, End, What),
            quoted_citation(KB, Doc, Quote, Start, End, What), Cs),
    Cs \== [],
    ( current_predicate(KB:le_program_base/1), KB:le_program_base(Base) -> true ; Base = (-) ),
    % each document's text is read and normalised once
    findall(Doc, member(c(Doc, _, _, _, _), Cs), Docs0),
    sort(Docs0, Docs),
    findall(Doc-(Address-Norm),
            ( member(Doc, Docs),
              KB:le_text_at(Doc0, Address0),
              le_provenance:same_document(Doc0, Doc),
              atom_string(Address0, Address),
              \+ le_documents:is_url(Address),
              catch(le_documents:document_text(Address, Base, [], Text), _, fail),
              le_provenance:normalized_text(Text, Norm) ),
            Texts),
    member(c(Doc, Quote, Start, End, What), Cs),
    memberchk(Doc-(Address-Norm), Texts),
    \+ le_provenance:quote_in_normalized(Quote, Norm),
    le_i18n:le_msg(quote_not_found_desc, [quote-Quote, document-Doc, where-What], Description),
    le_i18n:le_msg(quote_not_found_fix, [address-Address], Fix0),
    (   closest_passage(Quote, Norm, Passage)
    ->  le_i18n:le_msg(quote_not_found_closest, [passage-Passage], Closest),
        atomic_list_concat([Fix0, ' ', Closest], Fix)
    ;   Fix = Fix0
    ),
    Issue = issue(quote_not_found, Description, Fix, Start, End).

%   The sentence of the document that shares the most words with a quotation
%   the document does not hold: usually the passage the writer meant, copied
%   with a word changed. Offered in the fix, so that whoever repairs the
%   quotation (a person, or the Contract Assistant's repair rounds, which do
%   not see the document) can copy the real one. Only when three fifths of
%   the quotation's longer words (three at least) are in it.
closest_passage(Quote, norm(T, _), Passage) :-
    passage_words(Quote, QWs),
    length(QWs, NQ), NQ > 0,
    split_string(T, ".;:", " ", Sentences0),
    exclude(==(""), Sentences0, Sentences),
    findall(Score-S,
            ( member(S, Sentences),
              string_length(S, Len), Len >= 12,
              passage_words(S, SWs),
              ord_intersection(QWs, SWs, Shared),
              length(Shared, Score) ),
            Scored),
    max_member(Best-S0, Scored),
    Best >= 3, Best * 5 >= NQ * 3,
    (   string_length(S0, L), L > 300
    ->  sub_string(S0, 0, 300, _, S1), string_concat(S1, "…", Passage)
    ;   Passage = S0
    ).

passage_words(Text, Words) :-
    string_lower(Text, Lower),
    split_string(Lower, " \t\n,()\"'“”‘’", " \t\n,()\"'“”‘’", Ws0),
    include(content_word, Ws0, Ws),
    sort(Ws, Words).

content_word(W) :- string_length(W, N), N > 3.

quoted_citation(KB, Doc, Quote, Start, End, What) :-
    current_predicate(KB:le_fact_provenance/4),
    KB:le_fact_provenance(Start, End, _, prov(_, doc(Doc, _), Loc, _)),
    Loc \== none,
    le_provenance:quoted_text(Loc, Quote),
    le_i18n:le_msg(quote_where_fact, [], What).
quoted_citation(KB, Doc, Quote, Start, End, What) :-
    current_predicate(KB:le_rule_provenance/2),
    KB:le_rule_provenance(ID, prov(_, doc(Doc, _), Loc, _)),
    Loc \== none,
    le_provenance:quoted_text(Loc, Quote),
    ( clause(KB:le_source_info(_, Start, End, ID), true) -> true ; Start = 0, End = 0 ),
    le_i18n:le_msg(quote_where_rule, [id-ID], What).

% --- Services (docs/user/reference/language.md §17.6) ---
% "; via service X" naming no declared service, or a built-in semantic
% template used with no service declared "as a semantic matcher".
service_undeclared(KB, issue(service_undeclared, Description, Fix, Start, End)) :-
    current_predicate(KB:le_service_template/2),
    KB:le_service_template(F/A, Name),
    \+ ( current_predicate(KB:le_service/3), KB:le_service(Name, _, _) ),
    le_i18n:le_msg(service_undeclared_desc, [name-Name], Description),
    le_i18n:le_msg(service_undeclared_fix, [name-Name], Fix),
    ( le_kbs:template_of(KB, F, A, Dict, _), template_source(KB, Dict, Start, End) -> true ; Start = 0, End = 0 ).
service_undeclared(KB, issue(service_undeclared, Description, Fix, Start, End)) :-
    member(F/A, [le_semantically_similar/2, le_best_match/3, le_satisfies_description/2]),
    functor(Lit, F, A),
    current_predicate(KB:P/N), functor(H, P, N),
    \+ is_system_predicate(P/N),
    le_kbs:kb_own_predicate(KB, H),
    clause(KB:H, Body, Ref),
    find_in_body(Body, Lit0), subsumes_term(Lit, Lit0),
    \+ semantic_matcher_declared(KB),
    le_i18n:le_msg(semantic_matcher_undeclared_desc, [], Description),
    le_i18n:le_msg(semantic_matcher_undeclared_fix, [], Fix),
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true ; Start = 0, End = 0 ), !.

semantic_matcher_declared(KB) :-
    catch(le_services:semantic_matcher(KB, _), _, fail).

% --- `; memorable` templates (docs/user/reference/language.md §2.5) ---

%   A memorable call under a negation. `it is not the case that`, `unless`
%   and the guard of `otherwise` all compile to not/1, and a negation stops
%   at the first answer of its goal — while a memorable call computes every
%   answer before giving the first (reasoner:memo_solve/8). The caching
%   effort is wasted unless the same call is also made outside a negation.
%   Reported at the negation (its source range when it has one, else the
%   rule's), once per negation and template; a negation nested in the goal
%   of another is not reported again.
memorable_under_negation(KB, issue(memorable_under_negation, Description, Fix, Start, End)) :-
    current_predicate(KB:le_memorable/2),
    kb_rule(KB, _Head, Body, Ref),
    negated_goal(Body, Goal, NegRange),
    find_in_body(Goal, Lit),
    memorable_literal(KB, Lit, F, A),
    %  the same call made outside a negation too keeps the caching: so does
    %  every `otherwise`, which reads `A otherwise B` as A, or not A and B
    %  (a twin of a tax code had 9,398 such warnings, all false, and spent two
    %  minutes of its load writing them)
    \+ positive_call(Body, F, A),
    memorable_label(KB, F, A, Label),
    le_i18n:le_msg(memorable_under_negation_desc, [name-Label], Description),
    le_i18n:le_msg(memorable_under_negation_fix, [name-Label], Fix),
    (   NegRange = range(Start, End) -> true
    ;   clause(KB:le_source_info(Ref, Start, End, _), true) -> true
    ;   Start = 0, End = 0
    ).

%   A memorable predicate whose rule runs an embedded `prolog` goal
%   (§15.6): the goal could change the state the cached answers were
%   computed from, and the cache would not know.
memorable_calls_prolog(KB, issue(memorable_calls_prolog, Description, Fix, Start, End)) :-
    current_predicate(KB:le_memorable/2),
    KB:le_memorable(F, A),
    functor(Head, F, A),
    le_kbs:kb_own_predicate(KB, Head),
    clause(KB:Head, Body, Ref),
    body_has_prolog_goal(Body),
    memorable_label(KB, F, A, Label),
    le_i18n:le_msg(memorable_calls_prolog_desc, [name-Label], Description),
    le_i18n:le_msg(memorable_calls_prolog_fix, [name-Label], Fix),
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true ; Start = 0, End = 0 ).

kb_rule(KB, Head, Body, Ref) :-
    current_predicate(KB:F/A),
    \+ is_system_predicate(F/A),
    functor(Head, F, A),
    le_kbs:kb_own_predicate(KB, Head),
    clause(KB:Head, Body, Ref),
    Body \== true.

memorable_literal(KB, Lit, F, A) :-
    callable(Lit),
    functor(Lit, F, A),
    KB:le_memorable(F, A).

memorable_label(KB, F, A, Label) :-
    (   le_kbs:template_of(KB, F, A, _, Label0) -> Label = Label0
    ;   format(atom(Label), "~w/~w", [F, A])
    ).

%   negated_goal(+Body, -Goal, -Range): Goal is negated somewhere in Body
%   (the goal of a not/1, not descended into further); Range is the
%   negation's source range, range(Start, End), or none.
negated_goal(le_at(not(G), S, E), G, range(S, E)) :- !.
negated_goal(le_at(B, _, _), G, R) :- !, negated_goal(B, G, R).
negated_goal(not(G), G, none) :- !.
negated_goal((A, B), G, R) :- !, ( negated_goal(A, G, R) ; negated_goal(B, G, R) ).
negated_goal(and(A, B), G, R) :- !, ( negated_goal(A, G, R) ; negated_goal(B, G, R) ).
negated_goal((A ; B), G, R) :- !, ( negated_goal(A, G, R) ; negated_goal(B, G, R) ).
negated_goal(or(A, B), G, R) :- !, ( negated_goal(A, G, R) ; negated_goal(B, G, R) ).
negated_goal((C -> T ; E), G, R) :- !, ( negated_goal(C, G, R) ; negated_goal(T, G, R) ; negated_goal(E, G, R) ).
negated_goal(forall(A, B), G, R) :- !, ( negated_goal(A, G, R) ; negated_goal(B, G, R) ).
negated_goal(once(B), G, R) :- !, negated_goal(B, G, R).
negated_goal(le_scoped(B, _), G, R) :- !, negated_goal(B, G, R).
negated_goal(le_flip(B, _), G, R) :- !, negated_goal(B, G, R).
negated_goal(Agg, G, R) :-
    compound(Agg), Agg =.. [Type, _, B, _],
    memberchk(Type, [sum, count, min, max, average]), !,
    negated_goal(B, G, R).

%   Body calls F/A outside any negation.
positive_call(Body, F, A) :-
    positive_literal(Body, L), callable(L), functor(L, F, A), !.

positive_literal(V, _) :- var(V), !, fail.
positive_literal(le_at(B, _, _), L) :- !, positive_literal(B, L).
positive_literal(not(_), _) :- !, fail.
positive_literal(\+(_), _) :- !, fail.
positive_literal(forall(_, _), _) :- !, fail.
positive_literal((A, B), L) :- !, ( positive_literal(A, L) ; positive_literal(B, L) ).
positive_literal(and(A, B), L) :- !, ( positive_literal(A, L) ; positive_literal(B, L) ).
positive_literal((A ; B), L) :- !, ( positive_literal(A, L) ; positive_literal(B, L) ).
positive_literal(or(A, B), L) :- !, ( positive_literal(A, L) ; positive_literal(B, L) ).
positive_literal((C -> T ; E), L) :- !, ( positive_literal(C, L) ; positive_literal(T, L) ; positive_literal(E, L) ).
positive_literal(once(B), L) :- !, positive_literal(B, L).
positive_literal(le_scoped(B, _), L) :- !, positive_literal(B, L).
positive_literal(Agg, L) :-
    compound(Agg), Agg =.. [Type, _, B, _],
    memberchk(Type, [sum, count, min, max, average]), !,
    positive_literal(B, L).
positive_literal(L, L).

body_has_prolog_goal(Body) :-
    sub_term(T, Body), compound(T), T = prolog_call(_), !.


% --- Judged templates and provenance (docs/user/reference/language.md §3.3) ---

%!  is_judged_functor(+KB, ?F, ?A) is nondet.
%
%   F/A is declared `; judged` in KB.
is_judged_functor(KB, F, A) :-
    current_predicate(KB:le_dict/1),
    clause(KB:le_dict(dict([F|Args], _, _, _, _, _, Unknown)), true),
    Unknown == judged,
    length(Args, A).

% A judged predicate is decided, not derived: a rule concluding it is an error.
judged_with_rules(KB, issue(judged_with_rules, Description, Fix, Start, End)) :-
    is_judged_functor(KB, F, A),
    functor(Head, F, A),
    current_predicate(KB:F/A),
    le_kbs:kb_own_predicate(KB, Head),
    clause(KB:Head, Body, Ref),
    Body \== true,
    predicate_le_label(KB, F, A, Label),
    le_i18n:le_msg(judged_with_rules_desc, [template-Label], Description),
    le_i18n:le_msg(judged_with_rules_fix, [], Fix),
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true ; Start = 0, End = 0 ).

% A judgment stated in a scenario should say who made it or why.
judgment_without_provenance(KB, issue(judgment_without_provenance, Description, Fix, Start, End)) :-
    current_predicate(KB:scenario/2),
    KB:scenario(Name, Terms),
    member(fact_with_source(Term, Start, End), Terms),
    ( Term = (Head :- _) -> true ; Head = Term ),
    compound(Head),
    functor(Head, F, A),
    is_judged_functor(KB, F, A),
    \+ ( current_predicate(KB:le_fact_provenance/4),
         KB:le_fact_provenance(Start, End, _, prov(Src, _, _, Rat)),
         ( Src \== none ; Rat \== none ) ),
    fact_le_text(KB, Head, Text),
    le_i18n:le_msg(judgment_without_provenance_desc, [text-Text, scenario-Name], Description),
    le_i18n:le_msg(judgment_without_provenance_fix, [], Fix).

% Under "scenario facts require provenance.", every scenario fact needs a trailer.
fact_without_provenance(KB, issue(fact_without_provenance, Description, Fix, Start, End)) :-
    current_predicate(KB:le_provenance_required/0),
    KB:le_provenance_required,
    current_predicate(KB:scenario/2),
    KB:scenario(Name, Terms),
    member(fact_with_source(Term, Start, End), Terms),
    ( Term = (Head :- _) -> true ; Head = Term ),
    compound(Head),
    \+ functor(Head, le_unknown, _),
    \+ functor(Head, unknown_template, _),
    % where a document is (le_published_at/2, le_text_at/2) is not evidence
    \+ functor(Head, le_published_at, 2),
    \+ functor(Head, le_text_at, 2),
    \+ ( current_predicate(KB:le_fact_provenance/4),
         KB:le_fact_provenance(Start, End, _, _) ),
    fact_le_text(KB, Head, Text),
    le_i18n:le_msg(fact_without_provenance_desc, [text-Text, scenario-Name], Description),
    le_i18n:le_msg(fact_without_provenance_fix, [], Fix).

%!  unmatched_sentences(+KB:atom, +Scope, -Occurrences:list) is det.
%
%   The sentences of KB's scenarios and queries that matched NO declared
%   template. The parser does not reject them and does not warn: it parks them
%   in the loaded knowledge base as `unknown_template(Tokens, Start, End)`
%   terms, so a scenario fact or a query condition that says nothing at all
%   reaches the reasoner, decides nothing, and is reported by nobody.
%
%   Scope selects what to look at: `all`, `scenario(Name)` or `query(Name)`.
%   Occurrences are `unmatched(Where, Start, Text)`, Where being scenario(Name)
%   or query(Name), Start the character offset in the source and Text the words
%   as the author wrote them.
%
%   Deliberately NOT one of the check_issue/3 clauses of verify/2: turning this
%   into a load-time issue would change the diagnostics of every existing
%   document (and there are examples in this repository that would light up).
%   The LLM-facing callers — the Contract Assistant and the English→Logical
%   English conversion — ask for it explicitly, because for machine-written text
%   it is the single most valuable check there is: it is exactly how a fragment
%   that means nothing passes for a fragment that verifies clean.
unmatched_sentences(KB, Scope, Occurrences) :-
    findall(unmatched(scenario(Name), Start, Text),
            ( scope_admits(Scope, scenario(Name)),
              current_predicate(KB:scenario/2), KB:scenario(Name, Facts),
              unknown_template_in(Facts, Start, Text) ),
            Scenarios),
    findall(unmatched(query(Name), Start, Text),
            ( scope_admits(Scope, query(Name)),
              current_predicate(KB:query_info/3), KB:query_info(Name, Goal, _),
              unknown_template_in(Goal, Start, Text) ),
            Queries),
    append(Scenarios, Queries, All),
    sort(All, Occurrences).

scope_admits(all, _) :- !.
scope_admits(Where, Where).

%   A plain sub_term/2 walk is WRONG here: an unbound variable in a query goal
%   unifies with the pattern, so every query with a variable in it reported an
%   unmatched sentence at an unbound offset. Recurse explicitly and never match
%   through a variable.
unknown_template_in(Term, Start, Text) :-
    nonvar(Term),
    Term = unknown_template(Tokens, Start, _End),
    integer(Start),
    unmatched_tokens_text(Tokens, Text).
unknown_template_in(Term, Start, Text) :-
    compound(Term),
    \+ ( nonvar(Term), Term = unknown_template(_, _, _) ),
    arg(_, Term, Arg),
    unknown_template_in(Arg, Start, Text).

unmatched_tokens_text(Tokens, Text) :-
    findall(W, ( member(T, Tokens), nonvar(T), T = word(W, _) ), Words),
    atomic_list_concat(Words, ' ', Atom),
    atom_string(Atom, Text).

% --- Stratification (loops through negation) ---
% Reuse the s(CASP) dependency-graph analysis: a cycle through a `not` edge means
% the program is not stratified. Advisory — s(CASP) handles such programs under
% stable-model semantics, so we point the user at that engine rather than error.
non_stratified(KB, issue(non_stratified, Description, Fix, Start, End)) :-
    catch(le_scasp:le_scasp_stratification(KB, Cycles), _, fail),
    Cycles \== [],
    member(Cycle, Cycles),
    cycle_names(Cycle, NamesAtom),
    le_i18n:le_msg(non_stratified_desc, [name-NamesAtom], Description),
    le_i18n:le_msg(non_stratified_fix, [], Fix),
    ( cycle_source(KB, Cycle, Start, End) -> true ; Start = 0, End = 0 ).

% cycle_names(+Cycle:list(F/A), -Atom): a readable "p, q and r" list of the
% predicate names in the negation cycle.
cycle_names(Cycle, Atom) :-
    findall(N, ( member(F/_, Cycle), N = F ), Ns0),
    sort(Ns0, Ns),
    atomic_list_concat(Ns, ', ', Atom).

% cycle_source(+KB, +Cycle, -Start, -End): the source span of a rule defining one
% of the cycle's predicates, so the issue anchors into the editor.
cycle_source(KB, Cycle, Start, End) :-
    member(F/A, Cycle),
    functor(Head, F, A),
    KB:le_source_info(Ref, Start, End, _),
    clause(KB:Head, Body, Ref), Body \== true, !.

% --- 1. Missing template ---
missing_template(KB, issue(missing_template, Description, Fix, Start, End)) :-
    (   current_predicate(KB:unknown_template/1), clause(KB:unknown_template(Tokens), _, Ref)
    ;   current_predicate(KB:F/A), functor(Head, F, A), le_kbs:kb_own_predicate(KB, Head),
        clause(KB:Head, Body, Ref), find_in_body(Body, unknown_template(Tokens))
    ),
    le_grammar:reconstruct_name(Tokens, Name),
    le_i18n:le_msg(missing_template_desc, [name-Name], Description),
    (   program_argument_types(KB, Types), Types \== []
    ->  typed_template_hypothesis(Tokens, Types, Hypothesis)
    ;   tokens_to_template_hypothesis(Tokens, Hypothesis)
    ),
    format(atom(Fix), "~w.", [Hypothesis]),
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true; Start = 0, End = 0).
%   A fact of a scenario that is the sentence of no template. It was kept as
%   nothing at all, with no message: "Bert was born in the year 2000 in
%   Bern." in a scenario, in a program with no template for it, changed no
%   answer and the tests passed.
missing_template(KB, issue(missing_template, Description, Fix, Start, End)) :-
    current_predicate(KB:scenario/2),
    KB:scenario(_, Terms),
    member(fact_with_source(unknown_template(Tokens, Start, End), _, _), Terms),
    le_grammar:reconstruct_name(Tokens, Name),
    le_i18n:le_msg(missing_template_desc, [name-Name], Description),
    (   program_argument_types(KB, Types), Types \== []
    ->  typed_template_hypothesis(Tokens, Types, Hypothesis)
    ;   tokens_to_template_hypothesis(Tokens, Hypothesis)
    ),
    format(atom(Fix), "~w.", [Hypothesis]).
%   A fact of a scenario that matched only the built-in "is" of two values
%   ("Dora è nata all'Aquila." with a template `è nata in *un luogo*`: the
%   person "is" the value "nata a lo Aquila"). A built-in is never read from
%   the facts, so the fact was lost with no message.
missing_template(KB, issue(missing_template, Description, Fix, Start, End)) :-
    current_predicate(KB:scenario/2),
    KB:scenario(_, Terms),
    member(fact_with_source(le_is(A, B), Start, End), Terms),
    atomic(A), atomic(B), \+ number(B),
    le_kbs:copula_render_word(Cop),
    atomic_list_concat([A, Cop, B], ' ', Text),
    split_string(Text, " ", " ", Ws0), exclude(==(""), Ws0, Ws1),
    maplist([S, word(W, loc(0, 0))]>>atom_string(W, S), Ws1, Tokens),
    le_grammar:reconstruct_name(Tokens, Name),
    le_i18n:le_msg(missing_template_desc, [name-Name], Description),
    (   program_argument_types(KB, Types), Types \== []
    ->  typed_template_hypothesis(Tokens, Types, Hypothesis)
    ;   tokens_to_template_hypothesis(Tokens, Hypothesis)
    ),
    format(atom(Fix), "~w.", [Hypothesis]).

%!  typed_template_hypothesis(+Tokens, +Types, -Hypothesis) is det.
%
%   The template a missing sentence needs, read with the program's own kinds
%   of things (the names of its templates' argument places): "the provider",
%   "a second person" become `*a provider*`, `*a second person*`; every other
%   word stays as written. Guessing from capitals made "the Agent's Australian
%   financial services licence has no restriction preventing the proposal"
%   into `the *a Agent's* *a Australian* financial services licence ...`,
%   a suggestion that misled every repair round that read it.
typed_template_hypothesis(Tokens, Types, Hypothesis) :-
    findall(W, ( member(T, Tokens), token_word(T, W) ), Words),
    typed_parts(Words, Types, Parts),
    atomic_list_concat(Parts, ' ', Hypothesis).

token_word(var(Ws, _), W) :- !, atomic_list_concat(Ws, ' ', W0), format(atom(W), "*~w*", [W0]).
token_word(T, W) :- le_grammar:extract_simple_word(T, W).

typed_parts([], _, []).
typed_parts([Art|Ws], Types, [P|Ps]) :-
    downcase_atom(Art, LA), memberchk(LA, [a, an, the]),
    between(1, 4, N), length(TWs, N), append(TWs, Rest, Ws),
    atomic_list_concat(TWs, ' ', TypeName), memberchk(TypeName, Types), !,
    TWs = [First|_],
    ( sub_atom(First, 0, 1, _, C), memberchk(C, [a, e, i, o, u]) -> A = an ; A = a ),
    format(atom(P), "*~w ~w*", [A, TypeName]),
    typed_parts(Rest, Types, Ps).
typed_parts([W|Ws], Types, [W|Ps]) :-
    typed_parts(Ws, Types, Ps).

%   The names of the argument places of the program's templates (`provider`,
%   `second person`), longest first.
program_argument_types(KB, Types) :-
    findall(T, ( catch(KB:le_dict(dict(_, NTs, _, _, _, _, _)), _, fail),
                 member(_-T0, NTs), atom(T0), T0 \== any,
                 T = T0 ), Ts0),
    sort(Ts0, Ts1),
    map_list_to_pairs([T, L]>>( atom_length(T, L0), L is -L0 ), Ts1, Ps),
    keysort(Ps, SPs), pairs_values(SPs, Types).

tokens_to_template_hypothesis(Tokens, Hypothesis) :-
    group_hypothesis_parts(Tokens, Grouped),
    maplist(hyp_part_to_string, Grouped, Strings),
    atomic_list_concat(Strings, ' ', Hypothesis).

group_hypothesis_parts([], []).
group_hypothesis_parts([var(Words, _)|Rest], [var(Words)|Grouped]) :- !,
    group_hypothesis_parts(Rest, Grouped).
% Article + ID -> *article ID*
group_hypothesis_parts([word(Art, _), word(ID, _)|Rest], [var([LowArt, ID])|Grouped]) :-
    le_grammar:is_article(Art),
    le_grammar:is_id(ID), !,
    downcase_atom(Art, LowArt),
    group_hypothesis_parts(Rest, Grouped).
% Just an ID -> *ID*
group_hypothesis_parts([word(ID, _)|Rest], [var([ID])|Grouped]) :-
    le_grammar:is_id(ID), !,
    group_hypothesis_parts(Rest, Grouped).
% Article + Word -> *article Word* 
% Only if Word is followed by a stop word or end of tokens
group_hypothesis_parts([word(Art, _), word(W, _)|Rest], [var([LowArt, W])|Grouped]) :-
    le_grammar:is_article(Art),
    \+ is_stop_word(W),
    (   Rest = [] 
    ;   Rest = [T|_], le_grammar:extract_simple_word(T, NextW), is_stop_word(NextW)
    ), !,
    downcase_atom(Art, LowArt),
    group_hypothesis_parts(Rest, Grouped).
% Proper name -> *a Name*
group_hypothesis_parts([word(W, _)|Rest], [var([a, W])|Grouped]) :-
    le_grammar:is_proper_name_atom(W),
    \+ le_grammar:is_article(W), !,
    group_hypothesis_parts(Rest, Grouped).
% Regular word
group_hypothesis_parts([T|Rest], [word(W)|Grouped]) :-
    le_grammar:extract_simple_word(T, W),
    group_hypothesis_parts(Rest, Grouped).

is_stop_word(W) :- le_grammar:is_reserved(W).
is_stop_word(W) :- le_grammar:is_ignorable(W).
is_stop_word(W) :- le_grammar:is_punct(W).

hyp_part_to_string(var(Words), String) :-
    atomic_list_concat(Words, ' ', Name),
    format(atom(String), '*~w*', [Name]).
hyp_part_to_string(word(W), W).

% --- 2. Undefined predicate ---
undefined_predicate(KB, issue(Type, Description, Fix, Start, End)) :-
    current_predicate(KB:F/A), functor(Head, F, A),
    \+ is_system_predicate(F/A),
    \+ predicate_property(KB:Head, imported_from(_)),
    clause(KB:Head, Body, Ref),
    find_in_body(Body, Literal),
    Literal \= unknown_template(_),
    \+ is_defined(KB, Literal),
    \+ is_built_in_literal(Literal),
    functor(Literal, FL, AL),
    % Suppress for predicates declared as scenario elements — those are
    % intentionally undefined in the KB; they live only in scenarios.
    \+ is_scenario_element_functor(KB, FL, AL),
    % ... and for templates answered by a service at run time.
    \+ ( current_predicate(KB:le_service_template/2), KB:le_service_template(FL/AL, _) ),
    % ... and for a template of an LE-for-LPS program renamed `; known as f`:
    % its predicate f is defined by the program's companion .lps file
    % (lps2 docs/user/reference/le-for-lps.md §7), which LE2 never reads.
    \+ ( current_predicate(KB:le_lps_functor/2), KB:le_lps_functor(FL/AL, _) ),
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true; Start = 0, End = 0),
    % ... and for a template an included library's rules read and leaves to the
    % programs that include it (an extension point: "the policy has no
    % specific documentation requirements", which some policies state and
    % others need not).
    \+ ( in_included_resource(Start), le_kbs:template_of(KB, FL, AL, _, _) ),
    (   opposite_form_of(KB, FL, AL, Positive)
    ->  % The condition is the declared `; opposite:` form of a template, and
        % nothing concludes it: an opposite states a negative CONCLUSION (the
        % head of an `only if` rule, say); it is not the negation of the
        % template in a condition. Say so, rather than "undefined predicate"
        % (defect D3 of InsurLE2/docs/migration/roadmap.md, Appendix A).
        Type = opposite_as_condition,
        ( le_kbs:template_of(KB, FL, AL, _, Opposite) -> true ; Opposite = FL ),
        le_i18n:le_msg(opposite_as_condition_desc, [opposite-Opposite, template-Positive], Description),
        le_i18n:le_msg(opposite_as_condition_fix, [template-Positive], Fix)
    ;   Type = undefined_predicate,
        le_i18n:le_msg(undefined_predicate_desc, [functor-FL, arity-AL], Description),
        le_i18n:le_msg(undefined_predicate_fix, [], Fix)
    ).

% --- A negated unknown ---
%   `it is not the case that X`, where X's template is declared `; unknown`:
%   when no fact settles X, the condition holds only by assuming X false
%   (reasoner.pl, conditional negation), and every answer that needs it
%   lists that assumption. The usual cause is an exclusion translated as a
%   negation over a template declared unknown so that a scenario may leave
%   it unsaid; the author may have meant "false unless stated".
negated_unknown(KB, issue(negated_unknown, Description, Fix, Start, End)) :-
    current_predicate(KB:le_unknown/1),
    current_predicate(KB:F/A), functor(Head, F, A),
    \+ is_system_predicate(F/A),
    \+ predicate_property(KB:Head, imported_from(_)),
    clause(KB:Head, Body, _),
    negated_literal(Body, none, Lit, Start, End),
    Lit \= unknown_template(_),
    \+ \+ ( copy_term(Lit, L1), clause(KB:le_unknown(L1), _) ),
    functor(Lit, FL, AL),
    ( le_kbs:template_of(KB, FL, AL, _, Label) -> true ; Label = FL ),
    le_i18n:le_msg(negated_unknown_desc, [template-Label], Description),
    le_i18n:le_msg(negated_unknown_fix, [template-Label], Fix).

%   A literal under a negation, with the negation's place in the source.
negated_literal(le_at(not(G), S, E), _, L, S, E) :- !, find_in_body(G, L).
negated_literal(le_at(G, _, _), P, L, S, E) :- !, negated_literal(G, P, L, S, E).
negated_literal(not(G), P, L, S, E) :- !, P = pos(S, E), find_in_body(G, L).
negated_literal(G, P, L, S, E) :-
    compound(G), memberchk(G, [(_, _), and(_, _), (_ ; _), or(_, _)]), !,
    arg(I, G, Sub), I =< 2,
    negated_literal(Sub, P, L, S, E).
negated_literal(forall(A, B), P, L, S, E) :- !, ( negated_literal(A, P, L, S, E) ; negated_literal(B, P, L, S, E) ).

%   FL/AL is the opposite form declared by a template; Positive is that
%   template's own wording, with its placeholders.
opposite_form_of(KB, FL, AL, Positive) :-
    current_predicate(KB:le_dict_opposite/3),
    KB:le_dict_opposite(FL, AL, Dict), !,
    arg(1, Dict, [F|Args]),
    length(Args, N),
    ( le_kbs:template_of(KB, F, N, _, Label) -> Positive = Label ; Positive = F ).

% --- 2a. Suspicious "is a" (predicate absorbed into a constant type) ---
% The generic "*X* is a *Y*" template matches almost any "... is ..." sentence,
% greedily absorbing everything after "is" into the constant type Y. So a rule
% head or condition whose intended template was never declared (e.g. "a vehicle
% is allowed to park in a parking zone at a time") parses silently into a bogus
% is_a(_, 'allowed to park in a parking zone at a time') instead of being flagged
% as a missing template. We detect the tell-tale sign: an is-a literal whose type
% is a multi-word *constant* containing connective words (articles, prepositions,
% conjunctions) that no genuine type name would contain.
suspicious_is_a(KB, issue(suspicious_is_a, Description, Fix, Start, End)) :-
    current_predicate(KB:F/A),
    functor(Head, F, A),
    le_kbs:kb_own_predicate(KB, Head),
    clause(KB:Head, Body, Ref),
    ( Lit = Head ; find_in_body(Body, Lit) ),
    nonvar(Lit), Lit = is_a(_, Type),
    suspicious_type_phrase(Type, Phrase),
    le_i18n:le_msg(suspicious_is_a_desc, [phrase-Phrase], Description),
    le_i18n:le_msg(suspicious_is_a_fix, [], Fix),
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true; Start = 0, End = 0).

% --- 2a-bis. Suspicious "is" (predicate absorbed into a constant value) ---
% The same trap as suspicious_is_a, one template over. The generic "*X* is *Y*"
% fallback (le_is/2) is tried last by parse_literal_real/7, so any "... is ..."
% sentence whose intended template was never matched lands there instead of
% being reported as a missing template — and a single differing word is enough
% to miss. "the loss is not part of another claim different from the single
% claim", against a template declared as "... is not part of an OTHER claim
% ...", compiles to le_is(Loss, 'not part of another claim different from the
% single claim'): a goal that can never succeed, silently making the enclosing
% rule unprovable. Same tell-tale sign as the is-a case: a multi-word constant
% full of connectives is a swallowed predicate, not a value.
suspicious_is(KB, issue(suspicious_is, Description, Fix, Start, End)) :-
    current_predicate(KB:F/A),
    functor(Head, F, A),
    le_kbs:kb_own_predicate(KB, Head),
    clause(KB:Head, Body, Ref),
    ( Lit = Head ; find_in_body(Body, Lit) ),
    nonvar(Lit), Lit = le_is(_, Value),
    suspicious_type_phrase(Value, Phrase),
    le_i18n:le_msg(suspicious_is_desc, [phrase-Phrase], Description),
    le_i18n:le_msg(suspicious_is_fix, [], Fix),
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true; Start = 0, End = 0).

% suspicious_type_phrase(+Type, -Phrase): Type is a constant atom made of at
% least three words, one of which is a connective — i.e. it looks like an
% absorbed predicate rather than a type name. A string is never suspicious: the
% parser makes one only of text the author wrote in quotes ("300 to 384 hours
% (Band 2)", a band name of a published rule table), which is a value on purpose.
suspicious_type_phrase(Type, Phrase) :-
    atom(Type),
    Phrase = Type,
    atomic_list_concat(Words, ' ', Phrase),
    length(Words, N), N >= 3,
    member(W, Words), W \== '', downcase_atom(W, WL), connective_word(WL), !.

connective_word(W) :-
    le_i18n:class_member(connective_heuristic, W).

% --- 2b. Defined scenario element ---
% Fires when a predicate declared 'undefined' (scenario element) has a fact or
% rule head in the knowledge base. Scenario facts (inside a scenario section)
% are stored in scenario/2, not as direct KB clauses, so they are not caught —
% only genuine KB-level facts and rule heads trigger this.
defined_scenario_element(KB, issue(defined_scenario_element, Description, Fix, Start, End)) :-
    is_scenario_element_functor(KB, F, A),
    functor(Head, F, A),
    current_predicate(KB:F/A),
    le_kbs:kb_own_predicate(KB, Head),
    clause(KB:Head, _, Ref),
    le_i18n:le_msg(defined_scenario_element_desc, [functor-F, arity-A], Description),
    le_i18n:le_msg(defined_scenario_element_fix, [], Fix),
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true; Start = 0, End = 0).

%!  is_scenario_element_functor(+KB, ?F, ?A) is nondet.
%
%   True when F/A corresponds to a template declared 'undefined' (scenario
%   element) in KB. Checks the stored le_dict 7-arg form.
is_scenario_element_functor(KB, F, A) :-
    current_predicate(KB:le_dict/1),
    clause(KB:le_dict(dict([F|Args], _, _, _, _, _, Unknown)), true),
    Unknown == scenario_element,
    length(Args, A).

% find_in_body(+Body, -Literal)
% Recursively finds literals in a rule body.
% WARNING: This logic is dependent on the structure of solve_real/8 in reasoner.pl
find_in_body(prolog_call(_), _) :- !, fail.
find_in_body(le_at(G, _, _), L) :- !, find_in_body(G, L).
find_in_body((A, B), L) :- !, (find_in_body(A, L) ; find_in_body(B, L)).
find_in_body(and(A, B), L) :- !, (find_in_body(A, L) ; find_in_body(B, L)).
find_in_body((A ; B), L) :- !, (find_in_body(A, L) ; find_in_body(B, L)).
find_in_body(or(A, B), L) :- !, (find_in_body(A, L) ; find_in_body(B, L)).
find_in_body(not(B), L) :- !, find_in_body(B, L).
find_in_body(le_scoped(B, _), L) :- !, find_in_body(B, L).
find_in_body(le_flip(B, _), L) :- !, find_in_body(B, L).
find_in_body(forall(A, B), L) :- !, (find_in_body(A, L) ; find_in_body(B, L)).
find_in_body(sum(_, G, _), L) :- !, find_in_body(G, L).
find_in_body(count(_, G, _), L) :- !, find_in_body(G, L).
find_in_body(min(_, G, _), L) :- !, find_in_body(G, L).
find_in_body(max(_, G, _), L) :- !, find_in_body(G, L).
find_in_body(average(_, G, _), L) :- !, find_in_body(G, L).
find_in_body(list([each|_], G, _), L) :- !, find_in_body(G, L).
find_in_body(true, _) :- !, fail.
find_in_body(fail, _) :- !, fail.
find_in_body(unknown_tokens(_), _) :- !, fail.
find_in_body(L, L).

is_defined(KB, Literal) :-
    catch(is_defined_real(KB, Literal), _, fail).

is_defined_real(KB, Literal) :-
    functor(Literal, F, A),
    (   Literal = is_a(_, _) -> true
    ;   memberchk(F/A, [and/2, or/2, not/1, forall/2, true/0, fail/0, sum/3, count/3, min/3, max/3, average/3]) -> true
    ;   memberchk(F/A, [le_is/2, le_equal_to/2, le_not_equal_to/2, le_assign/2, le_ge/2, le_le/2, le_gt/2, le_lt/2, le_known/1, le_is_in/2, le_type_check/2, le_table/2, le_fails_at_section/1, le_query_fails_at_section/2,
                       le_semantically_similar/2, le_best_match/3, le_satisfies_description/2, le_flip/2,
                       le_holds/1]) -> true
    ;   (F == says_that, A == 2) -> true
    ;   safe_clause(KB, Literal) -> true
    ;   prolog_resource_predicate(KB, F, A) -> true
    ;   safe_scenario_fact(KB, F, A) -> true
    ;   clause(KB:le_unknown(Literal), _) -> true
    ;   fail
    ).

%   The predicate of Literal has a clause in the program: a rule or a fact of
%   its own (dynamic), or a clause of a Prolog resource it includes (static,
%   such as lib/temporal.pl's date arithmetic). Asked of the predicate, not of
%   the call: `it is obligatory for a party that the thing is a rel2` calls a defined
%   predicate even when no rule concludes an obligation about rel2, and
%   "undefined predicate is_obliged_that/2" would be false.
safe_clause(KB, Literal) :-
    functor(Literal, F, A),
    current_predicate(KB:F/A),
    functor(Head, F, A),
    \+ predicate_property(KB:Head, imported_from(_)),
    (   le_kbs:kb_own_predicate(KB, Head)
    ->  clause(KB:Head, _)
    ;   predicate_property(KB:Head, number_of_clauses(N)), N > 0
    ).

%   F/A is defined by a Prolog resource the program includes, directly or
%   through an included Logical English library (lib/temporal.le includes
%   temporal.pl): le_kbs:load_prolog_resource/4 loads each into a cache
%   module, recorded as le_prolog_resource(Cache, Id).
prolog_resource_predicate(KB, F, A) :-
    current_predicate(KB:le_prolog_resource/2),
    KB:le_prolog_resource(Cache, _),
    current_predicate(Cache:F/A), !.

safe_scenario_fact(KB, F, A) :-
    scenario_functors(KB, FAs),
    get_assoc(F/A, FAs, _).

%   The predicates the scenarios of KB state, found once for a set of
%   scenarios: asked of every condition of every rule, a pass over every
%   scenario's facts each time took most of a minute on a twin of 434
%   scenarios. The key names the set: the module, how many scenarios it has,
%   and the first and last of their clauses, which a reload replaces.
scenario_functors(KB, FAs) :-
    current_predicate(KB:scenario/2),
    predicate_property(KB:scenario(_, _), number_of_clauses(N)), N > 0,
    nth_clause(KB:scenario(_, _), 1, R1), nth_clause(KB:scenario(_, _), N, RN),
    Key = k(KB, N, R1, RN),
    (   nb_current(le_scenario_functors, Key-FAs0)
    ->  FAs = FAs0
    ;   findall(F/A-true,
                ( clause(KB:scenario(_, Facts), _),
                  member(FactItem, Facts),
                  ( FactItem = fact_with_source(Fact0, _, _) -> true ; Fact0 = FactItem ),
                  % a rule stated in a scenario defines its head's predicate
                  ( Fact0 = (Fact :- _) -> true ; Fact = Fact0 ),
                  callable(Fact), functor(Fact, F, A) ),
                Pairs0),
        sort(Pairs0, Pairs),
        list_to_assoc(Pairs, FAs),
        nb_setval(le_scenario_functors, Key-FAs)
    ).

is_built_in_literal(L) :- reasoner:is_built_in(L).
is_built_in_literal(says_that(_, _)).
is_built_in_literal(le_table(_, _)).
is_built_in_literal(le_fails_at_section(_)).
is_built_in_literal(le_query_fails_at_section(_, _)).

% --- 3. Untested predicate ---
%   Reported AT the first rule head that defines the predicate (these are
%   intensional by construction, so there always is one) and named by its
%   Logical English template, not by the Prolog functor/arity the reader never
%   wrote.
untested_predicate(KB, issue(untested_predicate, Description, Fix, Start, End)) :-
    current_predicate(KB:F/A),
    functor(G, F, A),
    \+ is_system_predicate(F/A),
    \+ reasoner:is_built_in(G),
    \+ predicate_property(KB:G, imported_from(_)),
    is_intensional(KB, F, A),
    \+ is_reachable_from_query(KB, F, A),
    predicate_le_label(KB, F, A, Label),
    first_rule_source(KB, F, A, Start, End),
    % A library's rules (an included resource's) are there to be used or
    % not: a program that includes lib/temporal.le is not asked to query
    % every template of it.
    \+ in_included_resource(Start),
    le_i18n:le_msg(untested_predicate_desc, [template-Label], Description),
    le_i18n:le_msg(untested_predicate_fix, [], Fix).

%!  predicate_le_label(+KB, +F, +A, -Label) is det.
%
%   The predicate as the author wrote it — its template, with the argument
%   places starred (`*a claim* is covered under *a section*`). Falls back to
%   functor/arity when no template can be found (imported or system predicates).
predicate_le_label(KB, F, A, Label) :-
    (   le_kbs:template_of(KB, F, A, _Dict, Label0)
    ->  Label = Label0
    ;   format(string(Label), "~w/~w", [F, A])
    ).

%!  first_rule_source(+KB, +F, +A, -Start, -End) is det.
first_rule_source(KB, F, A, Start, End) :-
    functor(Head, F, A),
    (   le_kbs:kb_own_predicate(KB, Head),
        clause(KB:Head, _, Ref),
        clause(KB:le_source_info(Ref, Start0, End0, _), true)
    ->  Start = Start0, End = End0
    ;   Start = 0, End = 0
    ).

is_intensional(KB, F, A) :-
    functor(G, F, A),
    le_kbs:kb_own_predicate(KB, G),
    KB:clause(G, Body),
    Body \== true, !.

% --- 3b. Unused template ---
%
% A template the program declares but never uses anywhere — no rule head, no
% rule condition, no fact, no scenario fact, no query. It is dead vocabulary:
% it costs the reader attention, it is never type-checked against a use, and
% (when marked `undefined`) it invites a scenario that will never be read.
% Generated programs are especially prone to it: a drafting model invents leaf
% classifications like `*a cost* is a cost; undefined.` that no rule consults.
%
% A template an INCLUDED resource declares is not this program's to use: a
% library offers vocabulary to every program that includes it, and each uses
% part of it (a shared DMEPOS library declares a weight that the oxygen policy
% never reads). It is reported when the library itself is verified.
unused_template(KB, issue(unused_template, Description, Fix, Start, End)) :-
    le_kbs:template_of(KB, F, A, Dict, Label),
    \+ template_used(KB, F, A),
    template_source(KB, Dict, Start, End),
    \+ in_included_resource(Start),
    le_i18n:le_msg(unused_template_desc, [template-Label], Description),
    unused_template_fix(KB, Label, Fix).

%!  in_included_resource(+Offset) is semidet.
%   Offset is a position in a resource the program includes, not in its own text.
in_included_resource(Offset) :-
    integer(Offset),
    le_grammar:resource_offset_unit(Unit),
    Offset >= Unit.

%!  unused_template_fix(+KB, +Label, -Fix) is det.
%
%   "Never used" is easy to disbelieve when the program is full of sentences
%   that LOOK like uses. They usually belong to a LONGER template declared in
%   the same program — `*a claim* is excluded from *a section*` reads as unused
%   while a dozen `*a claim* is excluded from the employers liability section
%   for ...` templates carry all the traffic, because the parser matches the
%   longest template. Say so, and name one, or the reader hunts a phantom bug.
unused_template_fix(KB, Label, Fix) :-
    (   shadowing_templates(KB, Label, [Example|Rest])
    ->  length(Rest, N0), N is N0 + 1,
        le_i18n:le_msg(unused_template_shadowed_fix,
                       [count-N, example-Example], Fix)
    ;   le_i18n:le_msg(unused_template_fix, [], Fix)
    ).

%!  shadowing_templates(+KB, +Label, -Labels) is det.
%
%   The USED templates that open with the same words as this one — the ones the
%   sentences the reader is looking at actually match. Shortest first, so the
%   example shown is the one closest to the template being explained.
shadowing_templates(KB, Label, Labels) :-
    template_prefix(Label, Prefix),
    Prefix \== "",
    used_template_labels(KB, Used),
    findall(Len-Other,
            ( member(Other, Used),
              Other \== Label,
              sub_string(Other, 0, _, _, Prefix),
              string_length(Other, Len) ),
            Pairs),
    sort(Pairs, Sorted),
    findall(L, member(_-L, Sorted), Labels),
    Labels \== [].

%   The labels of the templates the program uses, once per verification:
%   asked for each unused template, the search of every template was
%   quadratic (a twin of 4,600 functions, most unused in a part loaded
%   alone, took six minutes).
used_template_labels(KB, Labels) :-
    (   nb_current(le_used_template_labels, KB-L0), L0 \== none
    ->  Labels = L0
    ;   findall(Other, ( le_kbs:template_of(KB, OF, OA, _, Other), template_used(KB, OF, OA) ), Labels),
        nb_setval(le_used_template_labels, KB-Labels)
    ).

% What a template commits to before its SECOND argument place — the words a
% longer template has to repeat to shadow it.
% `*claim* is excluded from *section*` -> "*claim* is excluded from ".
% A template with fewer than two arguments commits to all of itself.
template_prefix(Label, Prefix) :-
    findall(P, sub_string(Label, P, 1, _, "*"), Stars),
    (   nth0(2, Stars, Third)
    ->  sub_string(Label, 0, Third, _, Prefix)
    ;   Prefix = Label
    ).

%!  template_used(+KB, +F, +A) is semidet.
%
%   (Remembered for the rest of the verification: shadowing_templates/3 asks
%   again for every pair of templates.)
template_used(KB, F, A) :-
    (   nb_current(le_template_used, KB-Memo0), Memo0 \== none -> Memo = Memo0 ; empty_assoc(Memo) ),
    (   get_assoc(F/A, Memo, Ans) -> true
    ;   ( template_used_(KB, F, A) -> Ans = true ; Ans = false ),
        put_assoc(F/A, Memo, Ans, Memo1),
        nb_setval(le_template_used, KB-Memo1)
    ),
    Ans == true.

%
%   Anywhere at all: as the head of a rule or fact, inside any rule body,
%   inside a scenario's facts, or inside a query.
template_used_(KB, F, A) :-
    functor(Head, F, A),
    current_predicate(KB:F/A),
    le_kbs:kb_own_predicate(KB, Head),
    clause(KB:Head, _), !.
template_used_(KB, F, A) :-
    body_functors(KB, Used),
    get_assoc(F/A, Used, _), !.
%   Used by an LPS sentence. An `lps`-target program's rules are not Prolog
%   clauses — they are le_lps_item/3 payloads handed to the LPS2 engine — so
%   the clause-walking cases above find nothing and every template in a
%   perfectly ordinary LPS program is reported as dead vocabulary.
template_used_(KB, F, A) :-
    current_predicate(KB:le_lps_item/3),
    KB:le_lps_item(_, Payload, _),
    contains_literal(Payload, F, A), !.
template_used_(KB, F, A) :-
    safe_scenario_fact(KB, F, A), !.
%   Used inside an embedded sentence, the argument of a template such as
%   `it is obligatory for *a party* that *a sentence*`: "it is obligatory for y that x is a rel4"
%   uses `*a thing* is a rel4` as much as a condition would.
template_used_(KB, F, A) :-
    current_predicate(KB:Other/OA),
    \+ is_system_predicate(Other/OA),
    functor(H, Other, OA),
    le_kbs:kb_own_predicate(KB, H),
    clause(KB:H, Body),
    ( embeds_literal(H, F, A) ; find_in_body(Body, L), embeds_literal(L, F, A) ), !.
template_used_(KB, F, A) :-
    current_predicate(KB:scenario/2),
    KB:scenario(_, Facts),
    member(Item, Facts),
    ( Item = fact_with_source(Fact, _, _) -> true ; Fact = Item ),
    embeds_literal(Fact, F, A), !.
template_used_(KB, F, A) :-
    current_predicate(KB:query_info/3),
    KB:query_info(_, Goal, _),
    find_in_body(Goal, L),
    embeds_literal(L, F, A), !.
%   Named by a view: the view asks for it as a fact of the case, or shows it.
%   The verifier said "never used" of a template that a view names, and a
%   clean-up that believed it broke the view (view_unknown_template).
template_used_(KB, F, A) :-
    view_functors(KB, Used),
    get_assoc(F/A, Used, _), !.

view_functors(KB, Used) :-
    (   nb_current(le_view_functors, KB-Used0), Used0 \== none
    ->  Used = Used0
    ;   findall(F/A-x, catch(le_views:view_template(KB, F, A), _, fail), Pairs0),
        sort(Pairs0, Pairs),
        list_to_assoc(Pairs, Used),
        nb_setval(le_view_functors, KB-Used)
    ).

%   body_functors(+KB, -Used): every F/A a condition of a rule or a query
%   names, computed once per verification (a program of a thousand templates
%   would otherwise walk every rule body once per template).
body_functors(KB, Used) :-
    (   nb_current(le_body_functors, KB-Used0), Used0 \== none
    ->  Used = Used0
    ;   findall(F/A-x,
                (   current_predicate(KB:Other/OA),
                    \+ is_system_predicate(Other/OA),
                    functor(H, Other, OA),
                    le_kbs:kb_own_predicate(KB, H),
                    clause(KB:H, Body),
                    find_in_body(Body, Literal), callable(Literal),
                    functor(Literal, F, A)
                ;   current_predicate(KB:query_info/3),
                    KB:query_info(_, Goal, _),
                    find_in_body(Goal, Literal), callable(Literal),
                    functor(Literal, F, A)
                ), Pairs0),
        sort(Pairs0, Pairs),
        list_to_assoc(Pairs, Used),
        nb_setval(le_body_functors, KB-Used)
    ).

%   F/A is inside one of Literal's arguments (not Literal itself).
embeds_literal(Literal, F, A) :-
    compound(Literal),
    arg(_, Literal, Sub),
    contains_literal(Sub, F, A), !.

%!  contains_literal(+Term, +F, +A) is semidet.
%
%   Does this term mention F/A anywhere inside it? An LPS payload is a nest of
%   `r/2`, `and/2`, `lps_at/2`, `le_at/3` and friends around the literals, and
%   the only thing wanted here is whether the template appears at all.
contains_literal(T, F, 0) :-
    atom(T), T == F, !.                 % a propositional template: `there is a fire`
contains_literal(T, F, A) :-
    compound(T),
    (   functor(T, F, A)
    ;   arg(_, T, Sub), contains_literal(Sub, F, A)
    ), !.

% --- 3c. Facts nobody reads ---
%
% The template is not dead vocabulary — the program states FACTS through it, in
% the knowledge base or in a scenario — but nothing ever reads them: no rule
% condition mentions it and no query asks about it. Data nothing consults
% changes no answer, so the fact is a statement the program silently ignores.
%
% This is the expensive half of `unused_template`. A dead template costs the
% reader attention; an unread FACT costs a wrong decision: a payment limit, an
% excess or an exclusion stated in a scenario and never consulted means the
% rules that should have been bounded by it are computing unbounded answers,
% and every test still passes because nothing was ever going to read it.
%
% Only EXTENSIONAL predicates are reported. A predicate with rules of its own
% that no query reaches is already `untested_predicate`, which says the same
% thing about a derivation rather than about data.
%   A named constant (`the constants are:`, le_summary.md §2.3) that nothing
%   reads is said as such: its template and fact are the section's, not the
%   author's words.
unconsumed_facts(KB, issue(unused_constant, Description, Fix, Start, End)) :-
    current_predicate(KB:le_constant/2),
    KB:le_constant(Name, F/A),
    once(template_data(KB, F, A, knowledge_base, Start, End)),
    \+ template_consumed(KB, F, A),
    le_i18n:le_msg(unused_constant_desc, [constant-Name], Description),
    le_i18n:le_msg(unused_constant_fix, [], Fix).
unconsumed_facts(KB, issue(unconsumed_facts, Description, Fix, Start, End)) :-
    scenario_data_index(KB, Index),
    le_kbs:template_of(KB, F, A, _Dict, Label),
    \+ ( current_predicate(KB:le_constant/2), KB:le_constant(_, F/A) ),
    once(template_data(KB, Index, F, A, Where, Start, End)),
    % `current_predicate` FIRST, always. is_intensional/3 probes the predicate
    % with predicate_property/clause, and probing one the KB never defined —
    % every `; undefined` template is one — creates it in the module, which
    % breaks the reasoner's later rendering of that program. Templates with no
    % predicate at all are extensional by definition anyway.
    \+ ( current_predicate(KB:F/A), is_intensional(KB, F, A) ),
    \+ template_consumed(KB, F, A),
    unconsumed_facts_desc(Where, Label, Description),
    le_i18n:le_msg(unconsumed_facts_fix, [], Fix).

unconsumed_facts_desc(knowledge_base, Label, Description) :-
    le_i18n:le_msg(unconsumed_facts_desc, [template-Label], Description).
unconsumed_facts_desc(scenario(Name), Label, Description) :-
    le_i18n:le_msg(unconsumed_scenario_facts_desc, [template-Label, scenario-Name],
                   Description).

%!  template_data(+KB, +F, +A, -Where, -Start, -End) is nondet.
%
%   The program states a fact through F/A: a knowledge-base fact (a clause with
%   a `true` body) or a scenario fact. Where says which, and the source span
%   anchors the warning at the ignored DATA — the sentence the reader wrote and
%   believes is doing something — rather than at the template declaration.
template_data(KB, F, A, knowledge_base, Start, End) :-
    functor(Head, F, A),
    current_predicate(KB:F/A),
    le_kbs:kb_own_predicate(KB, Head),
    clause(KB:Head, true, Ref),
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true ; Start = 0, End = 0 ).
template_data(KB, F, A, scenario(Name), Start, End) :-
    current_predicate(KB:scenario/2),
    KB:scenario(Name, Terms),
    member(Item, Terms),
    ( Item = fact_with_source(Term, Start, End) -> true ; Term = Item, Start = 0, End = 0 ),
    ( Term = (Head :- _) -> true ; Head = Term ),
    compound(Head),
    functor(Head, F, A).

%   template_data/6 with the scenario facts found in Index
%   (scenario_data_index/2): the walk through every scenario for each
%   template took seconds on a workbook's twin (2,000 templates, 13
%   scenarios of 1,700 facts).
template_data(KB, _, F, A, knowledge_base, Start, End) :-
    template_data(KB, F, A, knowledge_base, Start, End).
template_data(_, Index, F, A, scenario(Name), Start, End) :-
    rb_lookup(F/A, at(Name, Start, End), Index).

%   The first scenario fact of each F/A (the one template_data/6 finds
%   first): at(Scenario, Start, End).
scenario_data_index(KB, Index) :-
    rb_new(I0),
    (   current_predicate(KB:scenario/2)
    ->  findall(Name-Terms, KB:scenario(Name, Terms), Scenarios),
        foldl(scenario_data_entries, Scenarios, I0, Index)
    ;   Index = I0
    ).

scenario_data_entries(Name-Terms, I0, I) :-
    foldl(scenario_data_entry(Name), Terms, I0, I).

scenario_data_entry(Name, Item, I0, I) :-
    (   ( Item = fact_with_source(Term, Start, End) -> true ; Term = Item, Start = 0, End = 0 ),
        ( Term = (Head :- _) -> true ; Head = Term ),
        compound(Head),
        functor(Head, F, A),
        \+ rb_lookup(F/A, _, I0)
    ->  rb_insert_new(I0, F/A, at(Name, Start, End), I)
    ;   I = I0
    ).

%!  template_consumed(+KB, +F, +A) is semidet.
%
%   Something READS F/A: a rule condition, a query, or an LPS sentence. Note
%   the asymmetry with template_used/3 — a fact or a rule HEAD is a use of the
%   template but not a consumer of its facts, which is the whole point here.
%   A condition of a rule or a query names it: the set body_functors/2
%   computes once per verification (a pass over every rule per template
%   took half a minute on a twin of 2,600 templates).
template_consumed(KB, F, A) :-
    body_functors(KB, Used),
    get_assoc(F/A, Used, _), !.
%   A sentence the program talks about (`it is obligatory for the lender that the
%   lender pays ...`, a place holding a literal) is read when the program
%   asks whether a sentence is the case (le_holds/1, lib/deontic.le's
%   violations and compliance).
template_consumed(KB, F, A) :-
    reads_sentences(KB),
    current_predicate(KB:Other/OA),
    \+ is_system_predicate(Other/OA),
    functor(H, Other, OA),
    le_kbs:kb_own_predicate(KB, H),
    clause(KB:H, Body),
    ( find_in_body(Body, Literal) ; Literal = H ),
    compound(Literal), arg(_, Literal, Sentence),
    contains_literal(Sentence, F, A), !.
%   An integrity constraint (`it must not be true that …`, le_constraint/1,
%   a system predicate) reads what its conditions mention.
template_consumed(KB, F, A) :-
    current_predicate(KB:le_constraint/1),
    clause(KB:le_constraint(_), Body),
    find_in_body(Body, Literal),
    functor(Literal, F, A), !.
%   An LPS program's rules are le_lps_item/3 payloads, not clauses, and the
%   payload nests head and body together — so any mention counts, rather than
%   reporting every fact template of a perfectly ordinary LPS program.
template_consumed(KB, F, A) :-
    current_predicate(KB:le_lps_item/3),
    KB:le_lps_item(_, Payload, _),
    contains_literal(Payload, F, A), !.

%   Some rule asks whether a sentence is the case (`the sentence is the case`).
reads_sentences(KB) :-
    current_predicate(KB:Other/OA),
    \+ is_system_predicate(Other/OA),
    functor(H, Other, OA),
    le_kbs:kb_own_predicate(KB, H),
    clause(KB:H, Body),
    find_in_body(Body, le_holds(_)), !.

%!  template_source(+KB, +Dict, -Start, -End) is det.
%   The template's clause first, then its source record, which is indexed
%   on the clause reference: the other way round (every template record
%   tried against the template) was quadratic, a third of the load of a
%   program that declares 2,000 functions (13 December 2026).
template_source(KB, Dict, Start, End) :-
    (   current_predicate(KB:le_source_info/4),
        catch(clause(KB:le_dict(Dict), true, Ref), _, fail),
        KB:le_source_info(Ref, Start0, End0, template)
    ->  Start = Start0, End = End0
    ;   Start = 0, End = 0
    ).

is_reachable_from_query(KB, F, A) :-
    query_reachable(KB, Reached),
    ord_memberchk(F/A, Reached).

% query_reachable(+KB, -Reached): the predicates the queries use, directly or
% through the rules of the program's own predicates (ordered set), found once
% per verification by a breadth-first walk of the dependency graph. (Walking
% every path from every query again for each predicate grew exponentially
% with the program: a 250-predicate program spent seconds on it.)
query_reachable(KB, Reached) :-
    (   nb_current(le_query_reachable, cache(KB0, Reached0)), KB0 == KB
    ->  Reached = Reached0
    ;   findall(F/A, ( current_predicate(KB:query_info/3),
                       KB:query_info(_, Goal, _),
                       find_in_body(Goal, L), functor(L, F, A) ), Start1),
        findall(FA, lps_sentence_uses(KB, FA), Start2),
        append(Start1, Start2, Start0),
        sort(Start0, Start),
        reach_closure(KB, Start, Start, Reached),
        nb_setval(le_query_reachable, cache(KB, Reached))
    ).

%   An LPS program is not used through its queries: a run uses it. The
%   sentences that only LPS has (a reactive rule, a law, a constraint, a rule
%   with a time, `initially`, a goal) are where a run starts, so a predicate
%   that one of them uses is reached. Without this, each rule with no time of
%   an LPS document had the warning `untested_predicate`, in a document that
%   by its nature has no query.
lps_sentence_uses(KB, F/A) :-
    current_predicate(KB:le_lps_item/3),
    KB:le_lps_item(Kind, Payload, _),
    Kind \== setting,
    sub_term(T, Payload),
    callable(T),
    functor(T, F, A),
    current_predicate(KB:F/A),
    functor(G, F, A),
    le_kbs:kb_own_predicate(KB, G).

reach_closure(_, [], Reached, Reached) :- !.
reach_closure(KB, Frontier, Reached0, Reached) :-
    findall(F1/A1,
            ( member(F/A, Frontier),
              functor(G, F, A),
              current_predicate(KB:F/A),
              le_kbs:kb_own_predicate(KB, G),
              KB:clause(G, Body),
              find_in_body(Body, L), functor(L, F1, A1) ),
            Next0),
    sort(Next0, Next),
    ord_subtract(Next, Reached0, New),
    ord_union(Reached0, New, Reached1),
    reach_closure(KB, New, Reached1, Reached).

% --- 4. Rule without variables ---
rule_without_variables(KB, issue(rule_without_variables, Description, Fix, Start, End)) :-
    % Suppress this warning for a wholly propositional program: if EVERY rule is
    % ground it is obviously propositional by design, so flagging each rule is
    % just noise (e.g. abduction/planning KBs whose beliefs are propositional).
    \+ mostly_ground(KB),
    ground_rule(KB, Head, Body, Ref),
    rule_texts(KB, Head, Body, HeadText, BodyText),
    le_i18n:le_msg(rule_without_variables_desc, [head-HeadText, body-BodyText], Description),
    le_i18n:le_msg(rule_without_variables_fix, [], Fix),
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true; Start = 0, End = 0).

% a_rule(+KB, -Head, -Body, -Ref): a user rule (a clause with a real body, not an
% imported/system predicate).
a_rule(KB, Head, Body, Ref) :-
    current_predicate(KB:F/A), functor(Head, F, A),
    \+ predicate_property(KB:Head, imported_from(_)),
    clause(KB:Head, Body, Ref),
    Body \== true.

ground_rule(KB, Head, Body, Ref) :-
    a_rule(KB, Head, Body, Ref), ground(Head), ground(Body).

%   the sentences of the rule, for the message
rule_texts(KB, Head, Body, HeadText, BodyText) :-
    fact_le_text(KB, Head, HeadText),
    strip_positions(Body, Body1),
    (   catch(le_kbs:item_to_instance(KB, Body1, Tokens), _, fail),
        catch(canonical_string(Tokens, A), _, fail)
    ->  atom_string(A, BodyText)
    ;   term_string(Body1, BodyText)
    ).

strip_positions(le_at(G, _, _), G1) :- !, strip_positions(G, G1).
strip_positions(T, T1) :- compound(T), !, T =.. [F|As], maplist(strip_positions, As, As1), T1 =.. [F|As1].
strip_positions(T, T).

% mostly_ground(+KB): the program has rules and more than half of them are
% ground: it is propositional by design — a program about a single case, as
% the decision rulebases of systems with one global entity are written ("the
% margin scheme applies if the payment type is margin scheme") — and a ground
% rule is its norm, not concrete data misplaced in a rule. (A program with a
% ground rule or two among general ones is still told about them.)
mostly_ground(KB) :-
    aggregate_all(count, a_rule(KB, _, _, _), Total), Total > 0,
    aggregate_all(count, ( a_rule(KB, H, B, _), ground(H), ground(B) ), Ground),
    Ground * 2 > Total.

% --- 5. Facts/Rules ratio ---
%
% Not for every target. count_rules/2 counts Prolog clauses with bodies in the
% KB's module, which is what `the target language is: prolog` produces. An
% `lps` program asserts none: its rules become reactive_rule/2, updated/4 and
% d_pre/1 facts handed to the LPS2 engine, so the heuristic sees a program of
% facts alone and reports missing_rules on a program that is nothing but rules.
% Same for too_many_facts, and for the same reason.
counts_prolog_rules(KB) :-
    le_kbs:kb_target_language(KB, Target),
    memberchk(Target, [prolog, scasp]).

facts_rules_ratio(KB, issue(missing_rules, Description, Fix, 0, 0)) :-
    counts_prolog_rules(KB),
    count_rules(KB, Rules),
    Rules == 0,
    count_facts(KB, Facts),
    Facts > 0,
    le_i18n:le_msg(missing_rules_desc, [], Description),
    le_i18n:le_msg(missing_rules_fix, [], Fix).
facts_rules_ratio(KB, issue(too_many_facts, Description, Fix, 0, 0)) :-
    counts_prolog_rules(KB),
    count_rules(KB, Rules),
    Rules > 0,
    count_facts(KB, Facts),
    Facts > Rules * 5,
    le_i18n:le_msg(too_many_facts_desc, [facts-Facts, rules-Rules], Description),
    le_i18n:le_msg(too_many_facts_fix, [], Fix).

% --- 6. Failed tests ---

% A query that can never give its expected answers. The expected answer
% "conference proposal may proceed" read against the templates is
% may_proceed('conference proposal'); the query "the proposal may proceed",
% with no `which`, is may_proceed('the proposal'), a constant. Or the query
% "which check has which result for which proposal" matches a more general
% template than its answers do. Either way the test fails with no answer at
% all, and "Expected [...], Actual []" does not say why: a repair round
% rewrote rules for a query that could not match them. Reported once per
% query, at its first expectation that no literal of the query unifies with.
query_cannot_give_expected(KB, issue(query_cannot_give_expected, Description, Fix, Start, End)) :-
    current_predicate(KB:le_expected/4),
    current_predicate(KB:query_info/3),
    findall(Q, clause(KB:le_expected(Q, _, _, _), true), Qs0),
    sort(Qs0, Qs),
    member(QueryName, Qs),
    once(KB:query_info(QueryName, Goal, _)),
    \+ ( Goal = le_flip(_, _) ; Goal = le_cases(_, _, _) ),
    query_literals(Goal, Literals),
    once(( clause(KB:le_expected(QueryName, ScenarioName, Expected, ExpU), true, Ref),
           member(E, Expected),
           expected_answer_text(E, Text),
           answer_readings(KB, Text, Readings),
           Readings = [AnswerGoal|_],
           \+ ( member(R, Readings), member(L, Literals), same_shape(L, R) ) )),
    % a test that passes shows the query can give its answers, whatever the
    % readings say (an answer's value can hold the words of a template)
    test_in_budget,
    run_one_test(KB, test(QueryName, ScenarioName, Expected, ExpU), Result),
    Result \= pass(_, _), Result \= not_run(_, _),
    query_literals(Goal, QLs), ( QLs = [QL] -> true ; QL = Goal ),
    goal_reading(QL, QReading),
    goal_reading(AnswerGoal, AReading),
    le_i18n:le_msg(query_cannot_give_expected_desc,
                   [query-QueryName, scenario-ScenarioName, answer-Text,
                    query_reading-QReading, answer_reading-AReading], Description),
    le_i18n:le_msg(query_cannot_give_expected_fix, [], Fix),
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true ; Start = 0, End = 0 ).

query_literals(G, Ls) :- var(G), !, Ls = [G].
query_literals(le_at(G, _, _), Ls) :- !, query_literals(G, Ls).
query_literals((A, B), Ls) :- !, query_literals(A, LA), query_literals(B, LB), append(LA, LB, Ls).
query_literals(and(A, B), Ls) :- !, query_literals(A, LA), query_literals(B, LB), append(LA, LB, Ls).
query_literals(G, [G]).

%   Every reading of an expected answer as one plain literal of the
%   program's own templates (a reading as the built-in "*a thing* is *a
%   value*" is left out: an answer such as "the answer to X is" ends in that
%   word only because its value is empty). No reading, no report.
answer_readings(KB, Text, Readings) :-
    % an answer that reads as a conjunction or a negation is the instance of
    % a whole query body, not of one literal
    \+ ( catch(( tokenizer:tokenize_lang(Text, Ts0), le_grammar:set_token_pos(0),
                 le_kbs:custom_query_body(KB, Ts0, Body) ), _, fail),
         \+ single_answer_literal(Body, _) ),
    catch(( tokenizer:tokenize_lang(Text, Tokens),
            le_grammar:set_token_pos(0),
            findall(R, ( le_kbs:parse_query_to_goal(KB, Tokens, G, _),
                         single_answer_literal(G, R),
                         \+ functor(R, le_is, _) ),
                    Readings0) ),
          _, Readings0 = []),
    Readings0 \== [],
    Readings = Readings0.

%   A query literal can give the answer: they unify once strings and atoms
%   are the same (a quoted value is a string in one, an atom in the other).
same_shape(L, R) :-
    copy_term(L-R, L1-R1),
    texts_as_atoms(L1, L2), texts_as_atoms(R1, R2),
    L2 = R2, !.

texts_as_atoms(T, T) :- var(T), !.
texts_as_atoms(T, A) :- string(T), !, atom_string(A, T).
texts_as_atoms(T, T) :- atomic(T), !.
texts_as_atoms(T, T2) :-
    T =.. [F|As], maplist(texts_as_atoms, As, As2), T2 =.. [F|As2].

%   An expected answer read as one plain literal: only then is "no literal of
%   the query unifies with it" sure to mean the query cannot give it (an
%   answer that is itself a conjunction or a negation is the whole query's
%   instance, and is left alone).
single_answer_literal(Goal, L) :-
    query_literals(Goal, [L]),
    nonvar(L),
    \+ memberchk(L, [not(_), (\+ _), or(_, _), (_ ; _)]).

expected_answer_text(string(S, _), T) :- !, atom_string(S, T).
expected_answer_text(S, T) :- atomic(S), atom_string(S, T).

%   A goal as the reader of a message can compare two of them: the predicate,
%   and its arguments with `_` for a `which` variable.
goal_reading(Goal, Reading) :-
    copy_term(Goal, G),
    term_variables(G, Vs), maplist(=('$VAR'('_')), Vs),
    format(string(Reading), "~W", [G, [quoted(true), numbervars(true)]]).

failed_test(KB, issue(failed_test, Description, Fix, Start, End)) :-
    current_predicate(KB:le_expected/4),
    clause(KB:le_expected(QueryName, ScenarioName, ExpectedStrings, ExpectedUnknowns), true, Ref),
    test_in_budget,
    run_one_test(KB, test(QueryName, ScenarioName, ExpectedStrings, ExpectedUnknowns), Result),
    Result \= pass(_, _),
    %  cut short by the load's allowance: counted with the tests not run
    (   Result = not_run(_, _)
    ->  nb_getval(le_tests_skipped, N0), N is N0 + 1, nb_setval(le_tests_skipped, N),
        fail
    ;   true
    ),
    (   Result = fail(_, _, Expected, Actual) ->
        le_i18n:le_msg(failed_test_desc, [query-QueryName, scenario-ScenarioName, expected-Expected, actual-Actual], Description)
    ;   Result = fail(_, _, Expected, Actual, ExpectedU, ActualU) ->
        le_i18n:le_msg(failed_test_unknowns_desc, [query-QueryName, scenario-ScenarioName, expected-Expected, actual-Actual, expected_unknowns-ExpectedU, actual_unknowns-ActualU], Description)
    ;   Result = error(_, _, Error) ->
        le_i18n:le_msg(failed_test_error_desc, [query-QueryName, scenario-ScenarioName, error-Error], Description)
    ;   le_i18n:le_msg(failed_test_plain_desc, [query-QueryName, scenario-ScenarioName], Description)
    ),
    le_i18n:le_msg(failed_test_fix, [], Fix),
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true; Start = 0, End = 0).

% The expected minimal change sets of a flip query (le_flip.pl).
failed_test(KB, issue(failed_test, Description, Fix, Start, End)) :-
    current_predicate(KB:le_expected_changes/3),
    clause(KB:le_expected_changes(QueryName, ScenarioName, Sets), true, Ref),
    test_in_budget,
    run_one_test(KB, test_changes(QueryName, ScenarioName, Sets), Result),
    Result \= pass(_, _),
    (   Result = fail(_, _, Expected, Actual)
    ->  le_i18n:le_msg(failed_test_desc, [query-QueryName, scenario-ScenarioName, expected-Expected, actual-Actual], Description)
    ;   Result = error(_, _, Error)
    ->  le_i18n:le_msg(failed_test_error_desc, [query-QueryName, scenario-ScenarioName, error-Error], Description)
    ;   le_i18n:le_msg(failed_test_plain_desc, [query-QueryName, scenario-ScenarioName], Description)
    ),
    le_i18n:le_msg(failed_test_fix, [], Fix),
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true; Start = 0, End = 0).

% The embedded tests the verification's time budget left unrun (see
% test_in_budget/0): reported once, so that a clean load is not mistaken for
% passing tests.
tests_not_run(KB, issue(tests_not_run, Description, Fix, 0, 0)) :-
    nb_current(le_tests_skipped, N), integer(N), N > 0,
    aggregate_all(count, clause(KB:le_expected(_, _, _, _), true), T1),
    aggregate_all(count, clause(KB:le_expected_changes(_, _, _), true), T2),
    Total is T1 + T2,
    current_prolog_flag(le_verify_tests_seconds, Budget),
    le_i18n:le_msg(tests_not_run_desc, [count-N, total-Total, seconds-Budget], Description),
    le_i18n:le_msg(tests_not_run_fix, [], Fix).

% --- An aggregate over a thing the rule has not yet named ---
% "the capped amount for a claim component is an amount P if P is the max of
% each V such that the payable benefit for the claim component is V": nothing
% before the aggregate says WHICH claim component, so the aggregate ranges
% over all of them, and the rule answers once, for no component in
% particular, with the maximum over the whole claim. Readers expect one
% answer per component. A condition before the aggregate that names the
% thing (`a claim has the claim component`) gives them that.
unbound_aggregate_variable(KB, issue(unbound_aggregate_variable, Description, Fix, Start, End)) :-
    current_predicate(KB:F/A),
    functor(Head, F, A),
    le_kbs:kb_own_predicate(KB, Head),
    clause(KB:Head, Body, Ref),
    body_conjuncts(Body, Conjs),
    append(Before, [Agg|_], Conjs),
    aggregate_literal(Agg, Each, Goal, Result),
    term_variables(Head, HVs),
    term_variables(Goal, GVs),
    term_variables([Each, Result], Own),
    term_variables(Before, Bound),
    member(V, HVs),
    memberchk_eq(V, GVs),
    \+ memberchk_eq(V, Own),
    \+ memberchk_eq(V, Bound),
    !,
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true ; Start = 0, End = 0 ),
    le_i18n:le_msg(unbound_aggregate_variable_desc, [], Description),
    le_i18n:le_msg(unbound_aggregate_variable_fix, [], Fix).

body_conjuncts(le_at(G, _, _), Cs) :- !, body_conjuncts(G, Cs).
body_conjuncts(and(A, B), Cs) :- !, body_conjuncts(A, As), body_conjuncts(B, Bs), append(As, Bs, Cs).
body_conjuncts((A, B), Cs) :- !, body_conjuncts(A, As), body_conjuncts(B, Bs), append(As, Bs, Cs).
body_conjuncts(G, [G]).

aggregate_literal(le_at(G, _, _), E, Goal, R) :- !, aggregate_literal(G, E, Goal, R).
aggregate_literal(G, Each, Goal, Result) :-
    compound(G), G =.. [Op, Each, Goal, Result],
    memberchk(Op, [sum, count, average, min, max, list]).

memberchk_eq(X, [Y|Ys]) :- ( X == Y -> true ; memberchk_eq(X, Ys) ).

% --- A template that is one of Prolog's own predicates ---
% A template whose only fixed word is `is` (`*the amount of insurance under
% another policy* is *an amount*`) becomes the predicate is/2, which is
% Prolog's arithmetic: every sentence "X is ..." of the program, the date
% comparisons included (`D is after or equal to S`), is then read as an
% instance of it and dies at run time ("... is not a function"). The same
% holds of any template named like a predicate the system defines.
builtin_template(KB, issue(builtin_template, Description, Fix, Start, End)) :-
    current_predicate(KB:le_dict/1),
    clause(KB:le_dict(Dict), true, Ref),
    arg(1, Dict, [F|Args]),
    atom(F),
    length(Args, N),
    prolog_reserved_functor(F, N),
    \+ le_system_template_functor(F, N),
    arg(3, Dict, WV),
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true ; Start = 0, End = 0 ),
    canonical_string(WV, TemplateStr),
    le_i18n:le_msg(builtin_template_desc, [template-TemplateStr], Description),
    le_i18n:le_msg(builtin_template_fix, [], Fix).

% --- A template that looks as if it had arguments, but has none ---
% An argument place of a template is written between asterisks: `*a taxpayer*
% is married`. Written without them, `a taxpayer is married` is a template
% with no argument at all, a single proposition: a scenario cannot say WHICH
% taxpayer is married, and a query `which amount ...` answers with the
% template's own words. A model writing its first Logical English program
% makes this mistake: in a benchmark run (lpsPlus
% docs/strategy/ContractAssistantBenchmarking.md §4.2) GPT-6 Luna declared
% all 57 templates of a tax-credit program this way, and the program loaded
% and passed its own checks. So a template with no argument is reported when
% it starts with an indefinite article and two more words (`a taxpayer is
% married`), or ends with an indefinite article and a kind of value (`... is
% an amount`, `... is a date`: keywords.csv class value_kind). Propositions
% are left alone: `the sky is blue`, `the game is a draw`, `a holds` (a
% proposition named "a"). A scan of LE2's 612 example programs on 12 November
% 2026 left two reports, both propositions that do start with "a" (`a trial
% balance is defined`).
template_without_arguments(KB, issue(template_without_arguments, Description, Fix, Start, End)) :-
    current_predicate(KB:le_dict/1),
    clause(KB:le_dict(Dict), true, Ref),
    arg(1, Dict, [F]),
    atom(F),
    arg(3, Dict, WV),
    is_list(WV),
    clause(KB:le_source_info(Ref, Start, End, _), true),
    \+ le_system_template(dict([F], _, _)),
    indefinite_article_place(WV, Article),
    canonical_string(WV, TemplateStr),
    le_i18n:le_msg(template_without_arguments_desc, [template-TemplateStr, article-Article], Description),
    le_i18n:le_msg(template_without_arguments_fix, [], Fix).

indefinite_article_place([W, _, _|_], W) :-
    indefinite_article(W), !.
indefinite_article_place(WV, W) :-
    append(_, [W, Last], WV),
    indefinite_article(W),
    le_i18n:class_member(value_kind, Last).

%   An article of the program's language that is not a definite one
%   (English: a, an, some).
indefinite_article(W) :-
    atom(W),
    le_i18n:class_member(article, W),
    \+ le_i18n:class_member(definite_article, W).

%   The names a template must not take: Prolog's arithmetic, comparison and
%   control, which the rules already use under these names.
prolog_reserved_functor(F, 2) :- memberchk(F, [is, =, \=, ==, \==, <, >, =<, >=, =:=, =\=, @<, @>, @=<, @>=, ',', ;, ->, =..]).
prolog_reserved_functor(F, 1) :- memberchk(F, [not, call, \+]).

le_system_template_functor(F, N) :-
    le_system_template(dict([F|As], _, _)), length(As, N), !.

% --- 7. Redefined system template ---
redefined_system_template(KB, issue(redefined_system_template, Description, Fix, Start, End)) :-
    current_predicate(KB:le_dict/1),
    clause(KB:le_dict(Dict), true, Ref),
    (Dict = dict(FA, NTs, WV, _, _, _, _) ; Dict = dict(FA, NTs, WV, _, _, _) ; Dict = dict(FA, NTs, WV, _, _) ; Dict = dict(FA, NTs, WV, _) ; Dict = dict(FA, NTs, WV)),
    % It's a user template if it's not in system templates
    \+ le_system_template(dict(FA, NTs, WV)),
    % And it matches a system template's words
    le_system_template(dict(_SysFA, _SysNTs, SysWV)),
    templates_match(WV, SysWV),
    % And it has no rules or facts
    FA = [F|Args],
    length(Args, Arity),
    functor(G, F, Arity),
    \+ is_defined(KB, G),
    % A template answered by a service has no rules by design.
    \+ ( current_predicate(KB:le_service_template/2), KB:le_service_template(F/Arity, _) ),
    % So has a scenario element (`; undefined`): its facts come from the
    % scenarios, which a library of rules included by them does not have.
    \+ is_scenario_element_functor(KB, F, Arity),
    % ... nor a fluent or action of an LPS program: its laws and its initial
    % state (le_lps_item/3 payloads) define it, not Prolog clauses.
    \+ ( current_predicate(KB:le_lps_item/3), KB:le_lps_item(_, Payload, _),
         contains_literal(Payload, F, Arity) ),
    % Get source info
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true; Start = 0, End = 0),
    canonical_string(WV, TemplateStr),
    le_i18n:le_msg(redefined_system_template_desc, [template-TemplateStr], Description),
    le_i18n:le_msg(redefined_system_template_fix, [], Fix).

templates_match(WV1, WV2) :-
    length(WV1, L), length(WV2, L),
    maplist(match_token, WV1, WV2).

match_token(T1, T2) :-
    (is_var_placeholder(T1) ; var(T1)),
    (is_var_placeholder(T2) ; var(T2)), !.
match_token(T, T).

is_var_placeholder(var(_)).
is_var_placeholder(var(_, _)).

count_rules(KB, Count) :-
    findall(1, (
        current_predicate(KB:F/A),
        \+ is_system_predicate(F/A),
        functor(Head, F, A),
        le_kbs:kb_own_predicate(KB, Head),
        KB:clause(Head, Body),
        Body \== true
    ), L),
    %  an integrity constraint is a rule of the program too
    (   current_predicate(KB:le_constraint/1)
    ->  aggregate_all(count, clause(KB:le_constraint(_), _), NC)
    ;   NC = 0
    ),
    length(L, NR),
    Count is NR + NC.

count_facts(KB, Count) :-
    findall(1, (
        current_predicate(KB:F/A),
        \+ is_system_predicate(F/A),
        functor(Head, F, A),
        le_kbs:kb_own_predicate(KB, Head),
        KB:clause(Head, true)
    ), L1),
    length(L1, Count).

% --- 8. Fact with a likely-accidental variable ---
% A fact written as "a person likes cats." or "some person likes cats." turns
% the subject into a *variable* (because "a"/"an"/"some" + noun introduces
% one), so the fact is true of everything rather than a statement about one
% individual: LE has no "there is one" reading of a fact. The author usually
% does not realise this. We warn whenever a fact (a clause with a 'true' body)
% has a variable, one or several ("a person likes a thing."). A subject written
% as a proper name ("fluffy") is a constant, so such a fact carries no variable
% and is not flagged. The issue keeps the name it had when the check was for
% exactly one variable. The fact is quoted as its author wrote it
% (le_fact_written/3), so that "some" is not shown as "a".
single_variable_fact(KB, issue(single_variable_fact, Description, Fix, Start, End)) :-
    current_predicate(KB:F/A),
    \+ is_system_predicate(F/A),
    functor(Head, F, A),
    \+ predicate_property(KB:Head, imported_from(_)),
    clause(KB:Head, true, Ref),
    \+ ground(Head),
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true ; Start = 0, End = 0 ),
    fact_written_text(KB, Head, Start, End, Text),
    le_i18n:le_msg(single_variable_fact_desc, [text-Text], Description),
    le_i18n:le_msg(single_variable_fact_fix, [], Fix).

%   The fact as its author wrote it, when the grammar kept that; otherwise the
%   sentence rebuilt from the clause.
fact_written_text(KB, _Head, Start, End, Text) :-
    current_predicate(KB:le_fact_written/3),
    KB:le_fact_written(Start, End, Text), !.
fact_written_text(KB, Head, _Start, _End, Text) :-
    fact_le_text(KB, Head, Text).

% --- 8b. A condition that shares nothing with the rest of its rule ---
% "a proposal has an established regulatory basis for a provider if the
% proposal involves the provider and the provider has a licence covering a
% financial service and an Australian financial services licence is current
% on a date": the last condition's arguments are variables that appear nowhere
% else in the rule, so it asks only whether ANY licence is current on ANY
% date, and it multiplies the search by every such fact. Reported when the
% rule has other conditions too, and each argument of the condition is a
% name or a variable that appears once in the rule (its type checks aside),
% the first a variable: "if a case supplies agreementD and the proposal ..."
% holds for every proposal as soon as any case supplies the addendum, while
% "the start date is a date" asks about the named date and is left alone. Only the
% conditions of the rule's conjunction are read: one under a negation, an
% `or` or an aggregate is left alone.
detached_condition(KB, issue(detached_condition, Description, Fix, Start, End)) :-
    kb_rule(KB, Head, Body, _Ref),
    conjunction_conditions(Body, Conds),
    Conds = [_, _|_],
    member(c(Lit, Start, End), Conds),
    compound(Lit),
    functor(Lit, F, A), A > 0,
    \+ is_system_predicate(F/A), \+ sub_atom(F, 0, _, _, le_),
    Lit =.. [_|Args],
    %  a name among the arguments (`a case supplies agreementD`) links the
    %  condition to nothing either: it still holds if any such fact exists.
    %  A name as the subject (`the start date is a date`) asks about that
    %  named thing, and is left alone.
    Args = [First|_], var(First),
    partition(var, Args, Vs, _Constants),
    strip_type_checks(Body, Plain),
    forall(member(V, Vs), occurrences_of_var(V, Head-Plain, 1)),
    fact_le_text(KB, Lit, Text),
    le_i18n:le_msg(detached_condition_desc, [text-Text], Description),
    le_i18n:le_msg(detached_condition_fix, [], Fix).

% --- A rule that restates its own cases ---
% `a provider qualifies for an exemption under a paragraph of subsection
% 911A(2) if the provider qualifies for an exemption under paragraph a of
% subsection 911A(2) or ... under paragraph l ...`: each condition is the
% rule's own conclusion with a name in the place where the conclusion has a
% variable, and that variable is in no other part of the rule. The rules for
% each paragraph already conclude the template, so the rule adds no answer of
% its own, only wrong ones (it says that the provider qualifies under every
% paragraph). And it calls itself: each condition is answered by the rule
% again, the loop check stops only a call that repeats one exactly, and the
% search runs through the orders of the paragraphs (912,520 calls in 15
% seconds for 23 paragraphs, a test that never ended). Only conditions outside
% a negation are read.
restated_cases_rule(KB, issue(restated_cases_rule, Description, Fix, Start, End)) :-
    kb_rule(KB, Head, Body, Ref),
    strip_type_checks(Body, Plain),
    once(( positive_literal(Plain, Lit),
           own_case_of(Head, Lit, Head-Plain) )),
    fact_le_text(KB, Head, Text),
    le_i18n:le_msg(restated_cases_rule_desc, [text-Text], Description),
    le_i18n:le_msg(restated_cases_rule_fix, [], Fix),
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true ; Start = 0, End = 0 ).

%   Lit is Head with a name in at least one place where Head has a variable
%   that is in no other part of the rule, and the same in every other place.
own_case_of(Head, Lit, Rule) :-
    compound(Lit),
    functor(Head, F, A), functor(Lit, F, A),
    Head =.. [_|HAs], Lit =.. [_|LAs],
    foldl(own_case_arg(Rule), HAs, LAs, false, Named),
    Named == true.

own_case_arg(_, H, L, N, N) :- H == L, !.
own_case_arg(Rule, H, L, _, true) :-
    var(H), atomic(L),
    occurrences_of_var(H, Rule, 1).

% --- One name written with and without its article ---
% `*a proposal* has *a check* with result *a result*` reads the article as
% part of the name: the query `which proposal has the uk exemption check with
% result which result` asks about 'the uk exemption check', and the rules that
% write `a proposal has uk exemption check with result passes` conclude about
% 'uk exemption check'. Two things for the engine, so no rule answers the
% query (a run of the Contract Assistant failed 8 of its 9 tests this way, with
% every check passing underneath). A name that begins with a definite article
% of the program's language, in a rule, a query or a scenario, is reported
% when the same name without the article is in the program too: once per
% name, at a rule or query that has the name with the article.
article_variant_constant(KB, issue(article_variant_constant, Description, Fix, Start, End)) :-
    findall(C-Where, program_name(KB, C, Where), Pairs0),
    sort(Pairs0, Pairs),
    findall(C, member(C-_, Pairs), Cs0), sort(Cs0, Cs),
    member(With, Cs),
    definite_article_prefix(With, Without),
    ord_memberchk(Without, Cs),
    once(member(With-where(Start, End), Pairs)),
    le_i18n:le_msg(article_variant_constant_desc, [with-With, without-Without], Description),
    le_i18n:le_msg(article_variant_constant_fix, [], Fix).

%   program_name(+KB, -Name, -where(Start, End)): a name (an atom) in an
%   argument of a rule, a query or a scenario fact.
program_name(KB, C, where(S, E)) :-
    kb_rule(KB, H, B, Ref),
    ( clause(KB:le_source_info(Ref, S, E, _), true) -> true ; S = 0, E = 0 ),
    strip_type_checks(H-B, T),
    goal_name(T, C).
program_name(KB, C, where(0, 0)) :-
    current_predicate(KB:query_info/3),
    KB:query_info(_, G, _),
    goal_name(G, C).
program_name(KB, C, where(S, E)) :-
    current_predicate(KB:scenario/2),
    KB:scenario(_, Terms),
    member(fact_with_source(F, S, E), Terms),
    goal_name(F, C).

%   An atom in an argument place of a literal of T.
goal_name(T, C) :-
    sub_term(L, T), compound(L),
    functor(L, F, N), N > 0,
    \+ is_system_predicate(F/N), \+ sub_atom(F, 0, _, _, le_),
    arg(_, L, A), atom(A),          % (a variable argument must not bind C)
    sub_atom(A, _, 1, _, ' '),
    C = A.

%   (In a language whose articles change with the case, every form of the
%   definite article counts: `des Kunz` and `Kunz`, `der Bank` and `Bank`.)
definite_article_prefix(With, Without) :-
    catch(le_i18n:le_active_language(L), _, fail),
    catch(le_i18n:language_param(L, inflection_endings, Endings), _, fail), Endings \== [],
    atomic_list_concat([Art|Rest], ' ', With), Rest \== [],
    downcase_atom(Art, ArtL),
    le_i18n:class_member(L, definite_article, ArtL), !,
    atomic_list_concat(Rest, ' ', Without).
definite_article_prefix(With, Without) :-
    (   catch(le_i18n:le_active_language(L), _, fail) -> true ; L = en ),
    (   current_predicate(le_writer:writer_word/3)
    ->  findall(A, ( member(K, [definite_m, definite_f]), le_writer:writer_word(K, L, A) ), As0)
    ;   As0 = []
    ),
    ( As0 == [] -> As = [the] ; As = As0 ),
    member(Art, As),
    atom_concat(Art, ' ', P),
    atom_concat(P, Without, With),
    Without \== '', !.

% --- A sentence that was read as something else, with no other sign ---
% Four checks on the names (the atoms) in the argument places of a program.
% Each reports a sentence that the parser accepted and, most probably,
% misread: a German law professor who wrote ordinary German found that every
% one of them loaded without a message and gave a wrong legal result.

%   any_argument(+KB, -Atom, -Literal, -where(Start, End)): an atom in an
%   argument place of a literal of a rule, a query or a scenario fact, the
%   built-in comparisons among them.
any_argument(KB, A, L, where(S, E)) :-
    kb_rule(KB, H, B, Ref),
    ( clause(KB:le_source_info(Ref, S, E, _), true) -> true ; S = 0, E = 0 ),
    strip_type_checks(H-B, T),
    literal_argument(T, A, L).
any_argument(KB, A, L, where(0, 0)) :-
    current_predicate(KB:query_info/3),
    KB:query_info(_, G, _),
    literal_argument(G, A, L).
any_argument(KB, A, L, where(S, E)) :-
    current_predicate(KB:scenario/2),
    KB:scenario(_, Terms),
    member(fact_with_source(F, S, E), Terms),
    literal_argument(F, A, L).

literal_argument(T, A, L) :-
    sub_term(L, T), compound(L),
    functor(L, F, N), N > 0,
    \+ memberchk(F, [le_at, and, or, not, ',', ';', '-', ':', forall, le_scoped, '\\+']),
    arg(_, L, A0), atom(A0),
    A = A0.

% `die Person nicht` as the name of somebody (German `nicht`, `kein`): the
% words of a negation inside a name. In a language with `negation_words`
% (languages.csv) a sentence with `nicht` that is a sentence of the program
% without it IS a negation; what is left here was not one. The words are the
% class `negation_word` of keywords.csv.
negation_in_name(KB, issue(negation_in_name, Description, Fix, Start, End)) :-
    findall(A-W-Where,
            ( any_argument(KB, A, _, Where),
              atomic_list_concat(Words, ' ', A),
              member(W0, Words), downcase_atom(W0, W),
              le_i18n:class_member(negation_word, W) ),
            Found0),
    sort(1, @<, Found0, Found),            % once for each name
    member(Name-Word-where(Start, End), Found),
    le_i18n:le_msg(negation_in_name_desc, [name-Name, word-Word], Description),
    le_i18n:le_msg(negation_in_name_fix, [name-Name, word-Word], Fix).

% A condition of a rule that the system could not read at all
% (unknown_tokens: a punctuation mark it cannot place). Such a condition is
% never true, and before this check it failed without a message: a German
% list of conditions with commas ("wenn die Person … geboren wurde,
% der Zeitpunkt … liegt und …") gave no answer and no warning.
unread_condition(KB, issue(unread_condition, Description, Fix, Start, End)) :-
    findall(Start0-End0-Text,
            ( current_predicate(KB:F/A), functor(Head, F, A),
              le_kbs:kb_own_predicate(KB, Head),
              clause(KB:Head, Body, _),
              sub_term(T, Body), nonvar(T), T = unknown_tokens(Tokens),
              Tokens \== [],
              le_grammar:tokens_range(Tokens, Start0, End0),
              tokenizer:tokens_to_string(Tokens, Text0),
              normalize_space(atom(Text), Text0) ),
            Found0),
    sort(Found0, Found),
    member(Start-End-Text, Found),
    (   sub_atom(Text, _, 1, 0, ',')
    ->  le_i18n:le_msg(unread_condition_comma_fix, [], Fix)
    ;   le_i18n:le_msg(unread_condition_fix, [], Fix)
    ),
    le_i18n:le_msg(unread_condition_desc, [text-Text], Description).

% `1.5` in a program whose language writes 1,5; `2.50`; `1 000`; `1250.5 €`;
% `9. Oktober 2021`: a number, an amount or a date that was read as a name. A
% name compares greater than every number, so `der Betrag größer als 1.000
% ist` held for each of them.
name_like_number(KB, issue(name_like_number, Description, Fix, Start, End)) :-
    findall(A-Where, ( any_argument(KB, A, _, Where), number_like_name(A) ), Found0),
    sort(1, @<, Found0, Found),
    member(Name-where(Start, End), Found),
    le_i18n:le_msg(name_like_number_desc, [name-Name], Description),
    le_i18n:le_msg(name_like_number_fix, [], Fix).

number_like_name(A) :-
    atom_string(A, S),
    (   re_match("^[0-9][0-9., ']*[0-9]?\\s*(€|EUR|Euro|\\$|£|%)?$"/x, S)
    ;   re_match("^[0-9]{1,2}\\.?\\s+\\p{L}+\\s+[0-9]{4}$", S)
    ;   re_match("^[0-9]{1,2}[./][0-9]{1,2}[./][0-9]{2,4}$", S)
    ), !.

% `sofern nicht der Zustand der Person seiner Natur nach ein vorübergehender
% ist` read as the comparison "… ist nach …" of two names: a comparison of
% numbers or of dates with a name of several words on one side.
comparison_of_names(KB, issue(comparison_of_names, Description, Fix, Start, End)) :-
    findall(A-F-Where,
            ( any_argument(KB, A, L, Where),
              functor(L, F, 2), memberchk(F, [le_gt, le_lt, le_ge, le_le]),
              sub_atom(A, _, 1, _, ' '),
              \+ number_like_name(A) ),
            Found0),
    sort(1, @<, Found0, Found),
    member(Name-Functor-where(Start, End), Found),
    le_i18n:le_msg(comparison_of_names_desc, [name-Name, functor-Functor], Description),
    le_i18n:le_msg(comparison_of_names_fix, [name-Name], Fix).

% `ein Beamter ist vereidigt, wenn der Beamte einen Eid leistet`: a phrase
% with a definite article that was read as a name, in a rule that has a
% variable whose name differs from it only in its ending. For a language
% whose nouns change their ending (languages.csv, `noun_endings`); the endings
% listed there are taken as the same variable when the rule is read, and are
% not reported.
near_variable_name(KB, issue(near_variable_name, Description, Fix, Start, End)) :-
    catch(le_i18n:le_active_language(Lang), _, fail),
    catch(le_i18n:language_param(Lang, noun_endings, Endings), _, fail),
    Endings \== [],
    findall(A-V-where(S, E),
            ( kb_rule(KB, H, B, Ref),
              clause(KB:le_source_info(Ref, S, E, ID), true),
              current_predicate(KB:le_var_names/2),
              KB:le_var_names(ID, Pairs),
              strip_type_checks(H-B, T),
              literal_argument(T, A, _),
              atomic_list_concat([Art|Rest], ' ', A), Rest \== [],
              le_i18n:class_member(definite_article, Art),
              atomic_list_concat(Rest, ' ', Without),
              member(_-V, Pairs), atom(V),
              near_names(Without, V) ),
            Found0),
    sort(1, @<, Found0, Found),
    member(Name-Variable-where(Start, End), Found),
    le_i18n:le_msg(near_variable_name_desc, [name-Name, variable-Variable], Description),
    le_i18n:le_msg(near_variable_name_fix, [], Fix).

% `zum Zeitpunkt der Geburt`, in a rule that has the variable `Zeitpunkt`: a
% phrase with a definite article that begins with the name of a variable
% and has more words after it. It is read as a name of its own, and the
% condition holds for nothing; the reader meant the variable. For a
% language whose nouns change their ending (languages.csv, `noun_endings`).
variable_with_more_words(KB, issue(variable_with_more_words, Description, Fix, Start, End)) :-
    catch(le_i18n:le_active_language(Lang), _, fail),
    catch(le_i18n:language_param(Lang, noun_endings, Endings), _, fail),
    Endings \== [],
    findall(A-V-where(S, E),
            ( kb_rule(KB, H, B, Ref),
              clause(KB:le_source_info(Ref, S, E, ID), true),
              current_predicate(KB:le_var_names/2),
              KB:le_var_names(ID, Pairs),
              strip_type_checks(H-B, T),
              literal_argument(T, A, _),
              atomic_list_concat([Art|Rest], ' ', A), Rest = [_, _|_],
              le_i18n:class_member(definite_article, Art),
              member(_-V, Pairs), atom(V),
              atomic_list_concat(VWords, ' ', V),
              append(VWords, [Next|_], Rest),
              le_i18n:class_member(article, Next) ),
            Found0),
    sort(1, @<, Found0, Found),
    member(Name-Variable-where(Start, End), Found),
    le_i18n:le_msg(variable_with_more_words_desc, [name-Name, variable-Variable], Description),
    le_i18n:le_msg(variable_with_more_words_fix, [variable-Variable], Fix).

%   Two names with the same beginning (four letters or more) and at most
%   three other letters at the end of each.
near_names(A, B) :-
    A \== B,
    atom_codes(A, As), atom_codes(B, Bs),
    common_prefix(As, Bs, P, RA, RB),
    length(P, LP), LP >= 4,
    length(RA, LA), LA =< 3,
    length(RB, LB), LB =< 3.

common_prefix([X|As], [X|Bs], [X|P], RA, RB) :- !, common_prefix(As, Bs, P, RA, RB).
common_prefix(RA, RB, [], RA, RB).

% --- A conclusion whose thing only a negation names ---
% `a proposal has the uk exemption check with result more information needed
% if it is not the case that the proposal passes the uk exemption check and it
% is not the case that the proposal fails the uk exemption check`: no
% condition outside the negations names the proposal. A negation never names
% a thing, so the negations ask whether ANY proposal passes, and the answer
% is the unnamed `_ has the uk exemption check with result more information
% needed`, whatever the case says of the proposal. A variable of the
% conclusion that is in the rule's conditions only under `it is not the case
% that` is reported (the type checks that LE adds name every variable and
% are not counted).
negation_only_variable(KB, issue(negation_only_variable, Description, Fix, Start, End)) :-
    kb_rule(KB, Head, Body, Ref),
    strip_type_checks(Body, Plain),
    term_variables(Head, HVs), HVs \== [],
    drop_negations(Plain, Positive),
    term_variables(Positive, PVs),
    term_variables(Plain, BVs),
    once(( member(V, HVs),
           \+ ( member(W, PVs), W == V ),
           member(W2, BVs), W2 == V )),
    fact_le_text(KB, Head, Text),
    le_i18n:le_msg(negation_only_variable_desc, [text-Text], Description),
    le_i18n:le_msg(negation_only_variable_fix, [], Fix),
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true ; Start = 0, End = 0 ).

% --- A conclusion whose things no condition names ---
% `a person likes cats if the weather is fine.` reads "for every person", like
% the fact `a person likes cats.` (§6.3): the person is in no condition, so
% `42 likes cats` succeeds and `which person likes cats` answers `_ likes
% cats`. The type check that LE adds for a conclusion's variable does not
% prevent this: it accepts a value of no known type, and it is added only
% where two templates disagree about the type of a place. `some` in a
% conclusion is a variable too, so the check reports it as well.
% Reported: a rule whose conclusion has variables and none of them is in any
% condition (under `it is not the case that` included: a variable only there
% is negation_only_variable). The rule is then a fact with a side condition.
% A rule whose conditions name SOME of the conclusion's variables is not
% reported: `a group at a total percent outweighs an other group at an other
% total percent if the total > the other total` (a helper whose caller always
% gives the groups) and `a person satisfies section 3(3)(b) on a date if ...`
% (true on every date) leave a variable free on purpose. On the examples, the
% wider check (any variable in no condition) reported 153 rules, mostly such
% ones; this one reports 5, all of them "for every" by accident or by design.
unnamed_conclusion_variable(KB, issue(unnamed_conclusion_variable, Description, Fix, Start, End)) :-
    kb_rule(KB, Head, Body, Ref),
    strip_type_checks(Body, Plain),
    term_variables(Head, HVs), HVs \== [],
    term_variables(Plain, BVs),
    \+ ( member(V, HVs), member(W, BVs), W == V ),
    fact_le_text(KB, Head, Text),
    le_i18n:le_msg(unnamed_conclusion_variable_desc, [text-Text], Description),
    le_i18n:le_msg(unnamed_conclusion_variable_fix, [], Fix),
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true ; Start = 0, End = 0 ).

drop_negations(V, V) :- var(V), !.
drop_negations(not(_), true) :- !.
drop_negations(T, T) :- \+ compound(T), !.
drop_negations(T, P) :-
    T =.. [F|As], maplist(drop_negations, As, Bs), P =.. [F|Bs].

% --- Two templates with the same words ---
% `*an interest form* shows federal income tax withheld of *an amount*` and
% `*a dividend form* shows federal income tax withheld of *an amount*` differ
% only in the names of their argument places. The names are not types: both
% declare one predicate, so a sum over the dividend forms' withholding also
% sums every interest form's. (A Form 1040 program counted tax withheld twice
% this way.) One relation for several kinds of thing is often meant (`the
% name of *a person*`, `the name of *a company*`), and does no harm while
% each rule says which thing it is about. The harm comes from a condition (or a query)
% that tells the kinds apart by the name alone: in the place where the names
% differ it has a variable that the rule's conclusion does not name and that
% no other condition fixes, the other conditions naming it being of the same
% kind (`a dividend form belongs to a person on the return and the dividend
% form shows ... of X`, where `*an interest form* belongs to ...` has the same
% words too). The pair is reported only when some rule has such a
% condition: at the later declaration, once,
% naming the first one with other names. A declaration repeated with the
% same names is not this warning; a pair that lies wholly in included
% resources is left to them.
homonym_templates(KB, Issue) :-
    homonym_pairs(KB, Pairs),
    Pairs \== [],
    findall(F/A-Is, member(pair(_, _, F/A, Is, _, _), Pairs), Places0),
    sort(Places0, Places),
    member(pair(Start, End, F/A, Is, Label, Label0), Pairs),
    once(kind_by_name_alone(KB, F, A, Is, Places)),
    le_i18n:le_msg(homonym_templates_desc, [template-Label, other-Label0], Description),
    le_i18n:le_msg(homonym_templates_fix, [], Fix),
    Issue = issue(homonym_templates, Description, Fix, Start, End).

%   pair(Start, End, F/A, Places, Label, OtherLabel): a template declared at
%   Start..End with the words of an earlier one and other names, in the
%   argument places Places.
homonym_pairs(KB, Pairs) :-
    current_predicate(KB:le_source_info/4), !,
    findall(Pair, homonym_pair(KB, Pair), Pairs).
homonym_pairs(_, []).

homonym_pair(KB, pair(Start, End, FA, Is, Label, Label0)) :-
    findall(t(S, E, F/A, Names, Label),
            ( KB:le_source_info(Ref, S, E, template),
              catch(clause(KB:le_dict(Dict), true, Ref), _, fail),
              template_parts(Dict, [F|Args], NTs, WV),
              \+ le_system_templates:le_system_template(dict([F|Args], NTs, WV)),
              length(Args, A),
              findall(N, member(_-N, NTs), Names),
              template_label(NTs, WV, Label) ),
            Ts0),
    msort(Ts0, Ts),
    append(_, [t(Start, End, FA, Names, Label)|_], Ts),
    once(( member(t(S0, _, FA, Names0, Label0), Ts),
           S0 < Start,
           Names0 \== Names,
           \+ generalised_names(Names0, Names) )),
    \+ ( in_included_resource(S0), in_included_resource(Start) ),
    findall(I, ( nth1(I, Names0, N1), nth1(I, Names, N2), N1 \== N2 ), Is).

%   A condition of a rule on F/A whose argument, in one of the places Is
%   where the two templates' names differ, is a variable that only names
%   say the kind of: the conclusion does not name it, and every condition
%   that has it as an argument has it in such a place of such a template
%   (Places). The name in the sentence is all that tells the kinds apart,
%   and the name does not count.
kind_by_name_alone(KB, F, A, Is, Places) :-
    rule_or_query(KB, Head, Body),
    sub_term(Lit, Body), compound(Lit), functor(Lit, F, A),
    member(I, Is), arg(I, Lit, V), var(V),
    \+ occurrences_of_var(V, Head, 1),
    forall(( sub_term(L2, Body), compound(L2), functor(L2, F2, A2),
             \+ sub_atom(F2, 0, _, _, le_),
             once(( KB:le_dict(D2), arg(1, D2, [F2|As2]), length(As2, A2) )),
             arg(J, L2, V2), V2 == V ),
           ( memberchk(F2/A2-Is2, Places), memberchk(J, Is2) )).

%   A query is the same case as a condition, with no conclusion: `which
%   report is accountable`, where `*a claim* is accountable` has the same
%   words, also answers with every accountable claim (a user's report,
%   2026-12-05: the two templates loaded without a word, and the query
%   listed claims as reports).
rule_or_query(KB, Head, Body) :-
    kb_rule(KB, Head, Body, _).
rule_or_query(KB, none, Goal) :-
    current_predicate(KB:query_info/3),
    KB:query_info(_, Goal, _).

%   `*a funding record*` beside `*a record*`, `*a financial service*` beside
%   `*a service*`: in each place where the names differ, one is the head
%   noun of the other, a kind of it. One predicate for both is then what the
%   author meant, and is not reported.
generalised_names(Ns1, Ns2) :-
    forall(( nth1(I, Ns1, N1), nth1(I, Ns2, N2), N1 \== N2 ),
           ( head_noun_of(N1, N2) ; head_noun_of(N2, N1) )).

head_noun_of(Head, Name) :-
    atom(Head), atom(Name),
    atomic_list_concat(Ws, ' ', Name), Ws = [_, _|_],
    last(Ws, Head).

template_parts(dict(FA, NTs, WV, _, _, _, _), FA, NTs, WV) :- !.
template_parts(dict(FA, NTs, WV, _, _, _), FA, NTs, WV) :- !.
template_parts(dict(FA, NTs, WV, _, _), FA, NTs, WV) :- !.
template_parts(dict(FA, NTs, WV, _), FA, NTs, WV) :- !.
template_parts(dict(FA, NTs, WV), FA, NTs, WV).

template_label(NTs, WV, Label) :-
    copy_term(NTs-WV, NTsC-WVC),
    maplist(le_kbs:starred_type, NTsC),
    le_kbs:canonical_string(WVC, Label).

%   The conditions of a conjunction, with their source ranges, without type
%   checks; a negation, an `or` or an aggregate is not descended into.
conjunction_conditions(B, Cs) :-
    phrase(conj_conds(B, none), Cs).

conj_conds(V, _) --> { var(V) }, !, [].
conj_conds(and(A, B), R) --> !, conj_conds(A, R), conj_conds(B, R).
conj_conds((A, B), R) --> !, conj_conds(A, R), conj_conds(B, R).
conj_conds(le_at(G, S, E), _) --> !, conj_conds(G, range(S, E)).
conj_conds(le_type_check(_, _), _) --> !, [].
conj_conds(true, _) --> !, [].
conj_conds(G, range(S, E)) --> { callable(G) }, !, [c(G, S, E)].
conj_conds(G, none) --> { callable(G) }, !, [c(G, 0, 0)].
conj_conds(_, _) --> [].

strip_type_checks(V, V) :- var(V), !.
strip_type_checks(le_type_check(_, _), true) :- !.
strip_type_checks(T, T) :- \+ compound(T), !.
strip_type_checks(T, P) :-
    T =.. [F|As], maplist(strip_type_checks, As, Bs), P =.. [F|Bs].

% --- 8a. Scenario fact with a likely-accidental variable ---
% The same trap as single_variable_fact, but inside a scenario: "a person is
% happy" quietly introduces a *variable*, so the scenario fact holds for every
% person. ("the individual is happy" is safe: a definite phrase that nothing
% introduced names the constant 'the individual', in a scenario as in the
% knowledge base.) Such a
% fact compiles to a clause whose body is just the type check, and scenario
% facts are stored as terms inside scenario/2 rather than as KB clauses, so the
% check above does not see them. Rules and unknown facts (whose bodies contain
% more than type checks) are skipped.
single_variable_scenario_fact(KB, issue(single_variable_fact, Description, Fix, Start, End)) :-
    current_predicate(KB:scenario/2),
    KB:scenario(Name, Terms),
    member(fact_with_source(Term, Start, End), Terms),
    (   Term = (Head :- Body)
    ->  body_only_type_checks(Body)
    ;   Head = Term
    ),
    compound(Head),
    Head \= unknown_template(_),
    \+ ground(Head),
    fact_written_text(KB, Head, Start, End, Text),
    le_i18n:le_msg(single_variable_scenario_fact_desc, [text-Text, scenario-Name], Description),
    le_i18n:le_msg(single_variable_scenario_fact_fix, [], Fix).

body_only_type_checks((A, B)) :- !, body_only_type_checks(A), body_only_type_checks(B).
%  two type checks or more are joined by and/2 (le_grammar:build_type_restriction/3)
body_only_type_checks(and(A, B)) :- !, body_only_type_checks(A), body_only_type_checks(B).
body_only_type_checks(le_type_check(_, _)).
body_only_type_checks(true).

% Render a fact head as readable LE text, falling back to the raw term.
fact_le_text(KB, Head, Text) :-
    (   catch(le_kbs:item_to_instance(KB, Head, Tokens), _, fail),
        catch(canonical_string(Tokens, Atom), _, fail)
    ->  atom_string(Atom, Text)
    ;   term_string(Head, Text)
    ).

% --- 9. Compound argument in a non-meta template slot ---
% When a sentence spans several templates that are NOT declared prepositional,
% the recursive parse can quietly swallow the tail of the sentence into a
% template slot as a COMPOUND term built from another template — e.g. with the
% templates "we will make *a payment*" and "*a payment* under *a policy*", the
% fact "we will make this payment under this policy" parses as
% we_will_make(under('this payment','this policy')), whereas the author almost
% certainly expected an atomic payment. Embedding a literal in a slot is only
% natural for a META-template, whose slot is, by convention, immediately
% preceded by the word 'that' (or 'says'). So warn whenever a head or body
% literal of a user template carries an embedded-template argument in a slot
% that is not marked that way.
unmarked_meta_template(KB, issue(unmarked_meta_template, Description, Fix, Start, End)) :-
    current_predicate(KB:F/A),
    \+ is_system_predicate(F/A),
    functor(Head, F, A),
    \+ predicate_property(KB:Head, imported_from(_)),
    clause(KB:Head, Body, Ref),
    ( Lit = Head ; find_in_body(Body, Lit) ),
    nonvar(Lit),
    compound(Lit),
    functor(Lit, LF, LA),
    user_template_functor(KB, LF, LA),
    arg(I, Lit, Arg),
    embedded_template_instance(KB, Arg),
    \+ template_meta_slot(KB, LF, LA, I),
    fact_le_text(KB, Arg, ArgText),
    fact_le_text(KB, Lit, LitText),
    le_i18n:le_msg(unmarked_meta_template_desc, [literal-LitText, arg-ArgText], Description),
    le_i18n:le_msg(unmarked_meta_template_fix, [], Fix),
    ( clause(KB:le_source_info(Ref, Start, End, _), true) -> true; Start = 0, End = 0).

% An argument that is an instance of a user-declared template (not data such as
% a date or a list): the tell-tale of an embedded literal in the slot.
embedded_template_instance(KB, Arg) :-
    compound(Arg),
    \+ is_list(Arg),
    Arg \= date(_),
    Arg \= date(_, _, _),
    functor(Arg, AF, AN),
    user_template_functor(KB, AF, AN).

%!  user_template_functor(+KB, +F, +A) is semidet.
%
%   F/A is the functor of a template the user declared (KB:le_dict holds only
%   user templates; system templates live in le_system_templates).
user_template_functor(KB, F, A) :-
    current_predicate(KB:le_dict/1),
    dict_fa_wv(Dict, [F|Args], _),          % (the functor bound before the
    clause(KB:le_dict(Dict), true),         % lookup, so that it is indexed:
    length(Args, A), !.                     % a scan per literal was quadratic)

% dict_fa_wv(+Dict, -FunctorArgs, -WordsAndVars): destructure the stored le_dict
% across its historical layouts. FunctorArgs and WordsAndVars share variables.
dict_fa_wv(dict(FA, _, WV, _, _, _, _), FA, WV).
dict_fa_wv(dict(FA, _, WV, _, _, _), FA, WV).
dict_fa_wv(dict(FA, _, WV, _, _), FA, WV).
dict_fa_wv(dict(FA, _, WV, _), FA, WV).
dict_fa_wv(dict(FA, _, WV), FA, WV).

%!  template_meta_slot(+KB, +F, +A, +I) is semidet.
%
%   The I-th slot of some template for F/A is a META-variable: in the template's
%   word list the slot is immediately preceded by 'that' (or 'says'), so an
%   embedded literal is its intended value (see le_grammar:is_meta_prev/1).
template_meta_slot(KB, F, A, I) :-
    current_predicate(KB:le_dict/1),
    dict_fa_wv(Dict, [F|Args], WV),
    clause(KB:le_dict(Dict), true),
    length(Args, A),
    nth1(I, Args, V),
    append(_, [PrevWord, Slot | _], WV),
    Slot == V,
    atom(PrevWord),
    le_grammar:is_meta_prev(PrevWord), !.

% --- Printing ---
print_issues(Issues) :-
    forall(member(Issue, Issues), print_issue(Issue)).

print_issue(issue(Type, Description, Fix, Start, End)) :-
    format(atom(Msg), "~w~n    Fix: ~w~n    Position: ~w-~w", [Description, Fix, Start, End]),
    print_message(warning, Type - [Msg]).

%!  verifier_issue_kind(?Type) is semidet.
%
%   Type is a kind of issue the verifier reports: one of the kinds listed, or
%   any kind with a description in i18n/messages.csv (`<kind>_desc`). A kind
%   missing from the list (non_stratified was) made the message system read
%   the text as a format string and fail with "too many arguments".
verifier_issue_kind(Type) :-
    atom(Type),
    (   memberchk(Type, [missing_template, undefined_predicate, opposite_as_condition, negated_unknown, suspicious_is_a, misplaced_expectation, defined_scenario_element, untested_predicate, tests_not_run, rule_without_variables, missing_rules, too_many_facts, failed_test, query_cannot_give_expected, redefined_system_template, scenario_before_rules, missing_trailing_dot, prepositional_arity, prepositional_first_arg, reserved_word_in_template, single_variable_fact, template_without_arguments, include_too_deep, restricted_resource, skipped_directive, module_directive_stripped, missing_resource, unsafe_prolog_goal, stray_asterisk, unmarked_meta_template, unused_template, unconsumed_facts, unused_constant, image_nonground, image_on_rule, image_bad_url, image_template_vars, judged_with_rules, judgment_without_provenance, fact_without_provenance, malformed_provenance, quote_not_found, unread_value, mistyped_value, view_unknown_sentence, view_unknown_template, view_unknown_query, view_unknown_scenario, view_bad_question, view_duplicate_name, view_not_judged, view_derived_fact, view_no_result, view_said_twice, view_headed_by_unknown, view_stage_without_sections, view_nothing_cited, view_unknown_section, view_keeps_derived])
    ->  true
    ;   atom_concat(Type, '_desc', Key),
        le_i18n:msg_entry(en, Key, _)
    ).

% Extend prolog:message to handle our issues
:- multifile prolog:message//1.
prolog:message(Type - [Msg, Start, End]) -->
    { verifier_issue_kind(Type) },
    [ '~w: ~w at ~w-~w' - [Type, Msg, Start, End] ].
prolog:message(Type - [Msg]) -->
    { verifier_issue_kind(Type) },
    [ '~w: ~w' - [Type, Msg] ].

% ---------------------------------------------------------------------------
% The values a placeholder can take
% ---------------------------------------------------------------------------
% A fact whose value the program's rules cannot read states nothing ("the cut
% of style X indicates male" where the rules test men and women). For a
% template, each placeholder has the values the program itself uses there,
% found one step along the rules: the facts of another predicate that shares
% the variable in a rule's conditions ("the kind of a good is a kind and the
% kind falls in the family ..."), the members of a list it is tested against
% ("... is in [woven, nonwoven]"), and the constants passed where the variable
% flows into a rule's conclusion — including the cells of a decision table's
% column. Read by the unread_value warning, by the editor's pick lists
% (le_kbs:get_kb_metadata/2) and by the facts-from-a-document prompt
% (nl_to_le.pl).

%!  slot_values(+KB, +F, +A, +I, -Values:list) is det.
slot_values(KB, F, A, I, Values) :-
    slot_values_typed(KB, F, A, I, Vs0),
    exclude(number, Vs0, Values).

% The same, numbers included (what the rules compare a place with, of every
% type: the check of a number written as text needs the numbers).
%   Where the values come from is found first, and each source read once: a
%   variable every condition of a rule shares (the period of a tax rule) led
%   to the same facts from each of thousands of rules, and the check of a
%   twin of a tax code took more than ten minutes.
slot_values_typed(KB, F, A, I, Values) :-
    findall(Src, slot_source(KB, F, A, I, Src), Srcs0),
    sort(Srcs0, Srcs),
    findall(V, ( member(Src, Srcs), source_value(KB, Src, V) ), Vs0),
    sort(Vs0, Values).

slot_value(KB, F, A, I, V) :-
    slot_source(KB, F, A, I, Src),
    source_value(KB, Src, V).

source_value(_, value(V), V) :- !.
source_value(KB, Src, V) :-
    (   rule_index(KB, _)
    ->  term_hash(Src, H),                  % (the first argument: indexed)
        (   source_memo(H, KB, Src, Vs) -> true
        ;   findall(V0, source_value_(KB, Src, V0), Vs0), sort(Vs0, Vs),
            assertz(source_memo(H, KB, Src, Vs))
        ),
        member(V, Vs)
    ;   source_value_(KB, Src, V)
    ).

source_value_(KB, facts(F2, A2, J), V) :-
    (   fact_argument(KB, F2, A2, J, V)
    ;   % a condition read from a decision table ("the subheading for the
        % use is the code under table uses"): the values of its column
        table_column_value(KB, F2, A2, J, V)
    ).
source_value_(KB, head(HF, HA, K), V) :- head_argument_value(KB, HF, HA, K, V).

%   The values of each source, while an index of the rules lives
%   (with_rule_index/2): many slots share their sources.
:- thread_local source_memo/4.

slot_source(KB, F, A, I, Src) :-
    rule_calling(KB, F/A, Head, Body),
    find_in_body(Body, Lit),
    functor(Lit, F, A),
    arg(I, Lit, Arg),
    (   atomic(Arg), Arg \== [] -> Src = value(Arg)
    ;   var(Arg),
        (   find_in_body(Body, Lit2), Lit2 \== Lit, compound(Lit2),
            functor(Lit2, F2, A2), \+ sub_atom(F2, 0, _, _, le_),
            arg(J, Lit2, Arg2), Arg2 == Arg,
            % a taxonomy test ("the cover is an exposure") reads a type, not
            % a value of the place
            F2 \== is_a,
            Src = facts(F2, A2, J)
        ;   % "the construction is in [woven, nonwoven, felt]"
            find_in_body(Body, le_is_in(Arg0, List)), Arg0 == Arg,
            is_list(List), member(V, List), atomic(V),
            Src = value(V)
        ;   compound(Head), arg(K, Head, HArg), HArg == Arg,
            functor(Head, HF, HA),
            Src = head(HF, HA, K)
        )
    ).

% The rules whose conditions mention F/A. Within with_rule_index/2 they come
% from an index built once (the editor asks for every placeholder of every
% template at each load); otherwise from a pass over the rules.
%   The index lives in a global variable of the thread, not in a clause:
%   reading a clause copies its term, and a copy of the index of a program
%   of 2,600 rules at each of thousands of reads took the verifier of such a
%   program more than ten minutes.
rule_index(KB, Index) :-
    nb_current(le_rule_index, KB-Index).

rule_calling(KB, FA, Head, Body) :-
    (   rule_index(KB, Index)
    ->  get_assoc(FA, Index, Rules),
        member(Rule, Rules),
        copy_term(Rule, Head-Body)          % (fresh variables, as a clause gives)
    ;   kb_rule(KB, Head, Body),
        once(( find_in_body(Body, Lit), functor(Lit, F, A), F/A == FA ))
    ).

%!  with_rule_index(+KB, :Goal) is semidet.
:- meta_predicate with_rule_index(+, 0).
with_rule_index(KB, Goal) :-
    findall(F/A-(Head-Body),
            ( kb_rule(KB, Head, Body),
              findall(F0/A0, ( find_in_body(Body, Lit), callable(Lit), functor(Lit, F0, A0) ), FAs0),
              sort(FAs0, FAs),
              member(F/A, FAs) ),
            Pairs0),
    keysort(Pairs0, Pairs),
    group_pairs_by_key(Pairs, Grouped),
    list_to_assoc(Grouped, Index),
    (   nb_current(le_rule_index, Outer) -> true ; Outer = none ),
    setup_call_cleanup(( retractall(source_memo(_, KB, _, _)), nb_setval(le_rule_index, KB-Index) ),
                       Goal,
                       ( nb_setval(le_rule_index, Outer), retractall(source_memo(_, KB, _, _)) )).

%!  read_by_a_rule(+KB, +F, +A) is semidet.
%
%   A condition of some rule of the program is of predicate F/A (through the
%   index of with_rule_index/2 when one is built).
read_by_a_rule(KB, F, A) :-
    (   rule_index(KB, Index)
    ->  get_assoc(F/A, Index, [_|_])
    ;   kb_rule(KB, _, Body),
        find_in_body(Body, Lit), callable(Lit), functor(Lit, F, A)
    ), !.

kb_rule(KB, Head, Body) :-
    current_predicate(KB:P/N), functor(Head, P, N),
    le_kbs:kb_own_predicate(KB, Head),
    clause(KB:Head, Body), Body \== true.

fact_argument(KB, F, A, J, V) :-
    functor(G, F, A),
    current_predicate(KB:F/A),
    clause(KB:G, true),
    arg(J, G, V), atomic(V).

% the constants given to position K of a derived predicate: in the conditions
% that call it, and in its own facts
head_argument_value(KB, HF, HA, K, V) :-
    (   rule_calling(KB, HF/HA, _, Body2),
        find_in_body(Body2, Call),
        functor(Call, HF, HA),
        arg(K, Call, V0),
        (   atomic(V0), V0 \== [] -> V = V0
        ;   % a variable there, tested in the same conditions against a list
            var(V0),
            find_in_body(Body2, le_is_in(X, List)), X == V0,
            is_list(List), member(V, List), atomic(V)
        )
    ;   fact_argument(KB, HF, HA, K, V)
    ;   table_column_value(KB, HF, HA, K, V)
    ).

%!  slot_open(+KB, +F, +A, +I) is semidet.
%
%   The rules accept any value in place I of F/A: the value flows into a
%   column of a decision table that has a row reading "any" (or "-") there.
%   A plastics article whose use is none of those named ("protecting mobile
%   phones") falls in the table's last row, "other": the value is read, and
%   a warning that no rule reads it made "Write it in English" delete a
%   right fact (RatioTariff §3.6). The check of a fresh fragment (nl_to_le.pl)
%   then reports only a value close to one the rules read: a slip.
slot_open(KB, F, A, I) :-
    slot_source(KB, F, A, I, Src),
    ( Src = head(TF, TA, K) ; Src = facts(TF, TA, K) ),
    table_column_open(KB, TF, TA, K), !.

table_column_open(KB, HF, HA, K) :-
    current_predicate(KB:le_table/6),
    KB:le_table(Name, _, HF/HA, _, _, _),
    KB:le_table_row(Name, _, _, Cells, _, _),
    nth1(K, Cells, Cell), Cell == any, !.

% the values of column K of the decision table bound to HF/HA (le_tables.pl):
% a constant cell, or one of the alternatives of an "or" cell
table_column_value(KB, HF, HA, K, V) :-
    current_predicate(KB:le_table/6),
    KB:le_table(Name, _, HF/HA, _, _, _),
    KB:le_table_row(Name, _, _, Cells, _, _),
    nth1(K, Cells, Cell),
    (   Cell = val(V) -> true
    ;   Cell = oneof(Vs) -> member(V, Vs)
    ),
    atomic(V).

