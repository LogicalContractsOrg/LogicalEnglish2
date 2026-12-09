/*  The copies of lib/ beside the published twins (MigrationsRenewalPlan §8,
    step 2.12). A translator copies the libraries a twin includes into the
    twin's folder (le_migration:copy_library/2), so that a twin is a
    self-contained folder; a copy then drifts when lib/ changes and the
    twin is not rebuilt (30 of the 35 copies of temporal.le had on 7
    December 2026).

        swipl -q -g "library_copies:check" -t halt migration/library_copies.pl
        swipl -q -g "library_copies:refresh" -t halt migration/library_copies.pl

    check lists the copies that differ from lib/ (and fails when there is
    one); refresh copies lib/ over them. A refreshed library can change an
    answer: run the twins' tests after a refresh.
*/
:- module(library_copies, [stale_copies/1, check/0, refresh/0]).

:- use_module(library(lists)).
:- use_module(library(filesex)).

le2_root(Root) :-
    prolog_load_context(directory, D), !, file_directory_name(D, Root).
:- dynamic root_/1.
:- le2_root(R), retractall(root_(R)), assertz(root_(R)).

%   Where published twins are: LE2's, and LPS2's when it is beside LE2.
twin_roots(Roots) :-
    root_(R),
    atomic_list_concat([R, '/examples/migration'], A),
    file_directory_name(R, P), atomic_list_concat([P, '/lps2/examples/migration'], B),
    include(exists_directory, [A, B, '/lps2/examples/migration'], Roots0),
    sort(Roots0, Roots).

%!  stale_copies(-Pairs) is det.  Pairs: Copy-Library, each differing.
stale_copies(Pairs) :-
    root_(R),
    atomic_list_concat([R, '/lib'], Lib),
    directory_files(Lib, Fs0),
    exclude([F]>>sub_atom(F, 0, _, _, '.'), Fs0, Fs),
    twin_roots(Roots),
    findall(C-L,
            ( member(Root, Roots),
              directory_member(Root, C, [recursive(true)]),
              \+ sub_atom(C, _, _, _, '/sources/'),
              file_base_name(C, B), memberchk(B, Fs),
              atomic_list_concat([Lib, '/', B], L),
              \+ same_content(C, L) ),
            Pairs).

same_content(A, B) :-
    read_file_to_string(A, SA, [encoding(octet)]),
    read_file_to_string(B, SB, [encoding(octet)]),
    SA == SB.

check :-
    stale_copies(Ps),
    forall(member(C-_, Ps), format("stale: ~w~n", [C])),
    length(Ps, N), format("~w stale library copies~n", [N]),
    N =:= 0.

refresh :-
    stale_copies(Ps),
    forall(member(C-L, Ps), ( copy_file(L, C), format("refreshed: ~w~n", [C]) )).
