/*  The full label of a rule before an LPS law, reactive rule or constraint
    (MigrationsRenewalPlan §4, defect 6): `rule <label> with provenance
    <document> at <locator>, confer "…":` and `rule <label>, as stated in …:`.
    Until December 2026 only a one-word label was read there.
*/
:- use_module('../le_kbs').
:- use_module('../le_original_text').
:- use_module('../le_writer').

:- dynamic fixture_dir/1.
:- prolog_load_context(directory, D),
   atom_concat(D, '/fixtures/le/renewal', F),
   retractall(fixture_dir(_)), assertz(fixture_dir(F)).

load_fixture(KB) :-
    fixture_dir(D),
    atom_concat(D, '/lps_law_provenance.le', F),
    le_kbs:load(F, KB).

:- begin_tests(lps_law_provenance).

test(constraint_and_law_keep_their_provenance) :-
    load_fixture(KB),
    KB:le_rule_provenance(transfer_insufficient_balance, prov(_, doc('ERC20', _), L1, _)),
    assertion(le_provenance:plain_locator(L1, "function _update")),
    assertion(le_provenance:quoted_text(L1, "ERC20InsufficientBalance")),
    KB:le_rule_provenance(transfer_2, prov(_, doc('ERC20', _), "function transfer", _)),
    %  the laws are still there, under their labels
    assertion(KB:le_lps_item(_, _, transfer_2)),
    assertion(KB:le_lps_item(_, _, transfer_insufficient_balance)).

test(original_text_finds_the_law) :-
    load_fixture(KB),
    KB:le_lps_item(_, _, transfer_2), KB:le_source_info(_, S, _, transfer_2),
    Pos is S + 5,
    le_original_text:construct_at(KB, Pos, _, _, C),
    assertion(C = c(law, transfer_2, none, transfer_2)).

test(writer_writes_the_label) :-
    IR = program([kb(t), target(lps)], [
        fluent(balance, "the balance of *an account* is *an amount*", [default(0)]),
        action(transfer, "*a sender* transfers *an amount* to *a recipient*", []),
        lps(initiated(happens(transfer(_, A, R), _, _), balance(R, A), []),
            [label(credit), provenance([as_stated_in('ERC20'), at("function transfer")])])
    ]),
    le_writer:le_write(IR, Text, _),
    assertion(sub_string(Text, _, _, _, "rule credit with provenance")),
    assertion(sub_string(Text, _, _, _, "at function transfer:\nwhen a sender transfers")).

:- end_tests(lps_law_provenance).

:- begin_tests(lps_renewal_core).

lps_text(Name, Text) :-
    fixture_dir(D), atomic_list_concat([D, '/', Name], F),
    read_file_to_string(F, Text, [encoding(utf8)]).

%   `the goal is that A and B.` on one line is two conditions (defect 10).
test(one_line_goal_is_two_conditions) :-
    lps_text('lps_goal_one_line.le', Text),
    le_kbs:load_text(Text, KB),
    le_lps:le_lps_module(KB, Text, Lps, _, _),
    assertion(sub_string(Lps, _, _, _, "achieve([at(ball1,roomb),at(ball2,roomb)])")).

%   A fluent declared as a function too, in the short form with its own
%   time: the goals are in the list, not a nested conjunction (decision 2).
test(fluent_function_with_time_is_flat) :-
    lps_text('lps_fluent_function_timed.le', Text),
    le_kbs:load_text(Text, KB),
    le_lps:le_lps_module(KB, Text, Lps, _, _),
    assertion(sub_string(Lps, _, _, _, "holds(hunger(A,C),B),C>2]")).

:- end_tests(lps_renewal_core).
