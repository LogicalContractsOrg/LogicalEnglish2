/** <module> The coverage of RegelRecht's feature files, added up over the twins

    Each twin's ledger ends with "Coverage of the law's feature files": what
    became of every expectation (`Then output ...`) of its law's scenarios.
    This adds those tables up, per corpus, and counts the expectations of
    the feature files whose law has no twin (guru review, recommendation 8:
    the README's totals were added up by hand).

        swipl -g "consult(coverage_totals), coverage_totals, halt."

    An expectation of another version of a law is counted by the twin of that
    version (the row "another version" of each ledger is left out); one whose
    version has no twin is counted as "the law (or this version) has no twin".
*/
:- module(rr_coverage_totals, [coverage_totals/0, coverage_totals/2]).

:- use_module(library(readutil)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module('../le2_paths', [twins_dir/2]).
:- use_module(corpus).
:- use_module(rr_gherkin).

coverage_totals :-
    forall(member(C-Label, [central-'the central test corpus (corpus/regulation)', demo-'the demo corpus (corpus/demo)']),
           (   coverage_totals(C, rows(Total, Rows)),
               format("~n~w: ~w expectation(s) in its feature files~n", [Label, Total]),
               forall(member(W-N, Rows), format("  ~t~w~8| ~w~n", [N, W]))
           )).

%!  coverage_totals(+Corpus, -Rows) is det.
%   Rows = rows(Total, [Why-Count, ...]), Corpus central or demo.
coverage_totals(C, rows(Total, Rows)) :-
    feature_total(C, Total),
    twins_dir(regelrecht, D0),
    ( C == demo -> atom_concat(D0, '/demo', D) ; D = D0 ),
    directory_files(D, Es),
    findall(W-N, ( member(E, Es), atom_concat(_, '.ledger.md', E), atomic_list_concat([D, '/', E], F),
                   ledger_rows(F, Rs), member(W-N, Rs), \+ sub_atom(W, 0, _, _, 'another version') ), WNs),
    keysort(WNs, S), group_pairs_by_key(S, G),
    findall(W-N, ( member(W-Ns, G), sum_list(Ns, N) ), Rows0),
    findall(N, member(_-N, Rows0), Ns0), sum_list(Ns0, Counted),
    Rest is Total - Counted,
    ( Rest > 0 -> append(Rows0, ['the law (or this version of it) has no twin'-Rest], Rows) ; Rows = Rows0 ).

ledger_rows(F, Rows) :-
    read_file_to_string(F, T, []),
    (   sub_string(T, B, _, _, "## Coverage of the law's feature files")
    ->  sub_string(T, B, _, 0, Sec), split_string(Sec, "\n", "", Ls),
        findall(W-N, ( member(L, Ls), split_string(L, "|", " ", ["", W0, N0, ""]), number_string(N, N0), atom_string(W, W0) ), Rows0),
        %  "taken: checked or pending" split by the sentence above the table
        (   selectchk('taken: checked or pending'-Tk, Rows0, Rows1),
            sub_string(Sec, P0, _, _, "The twin checks "), sub_string(Sec, P0, _, 0, S1),
            split_string(S1, " (),", " (),", Ws0), exclude(==(""), Ws0, Ws), Ws = ["The", "twin", "checks", _, Pa0, "pass", Fa0, "fail", "and", "keeps", Pe0|_],
            maplist(number_string, [Pa, Fa, Pe], [Pa0, Fa0, Pe0])
        ->  Other is Tk - Pa - Fa - Pe,
            include([_-N]>>(N > 0), ['taken: checked, and passing'-Pa, 'taken: checked, and failing'-Fa,
                                     'taken: pending (it reads residue, or a known difference)'-Pe, 'taken: other'-Other], Ts),
            append(Ts, Rows1, Rows)
        ;   Rows = Rows0
        )
    ;   Rows = []
    ).

%   Every expectation of the corpus's feature files, each counted once.
feature_total(C, Total) :-
    corpus_dir(CD),
    ( C == demo -> atom_concat(CD, '/corpus/demo/regulation', Root) ; atom_concat(CD, '/corpus/regulation', Root) ),
    directory_member(Root, F, [recursive(true), extensions([feature])]),
    aggregate_all(count, ( directory_member(Root, F1, [recursive(true), extensions([feature])]),
                           catch(feature_file(F1, feature(_, B, Scs)), _, fail),
                           member(scenario(_, _, St), Scs), append(B, St, All), member(expect(_, _), All) ), Total),
    nonvar(F), !.
feature_total(_, 0).
