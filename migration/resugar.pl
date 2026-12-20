/*  Rewrite twins that are already written with the short forms of
    language.md §7 and §18, without running their translators again.

    le_writer.pl now writes min and max as arithmetic and, through
    le_sugar.pl, lists of values and the conditions of a section. A twin
    written before December 2026 has the long forms. This tool applies the
    same transforms to a twin's text:

    - `the minimum of A and B is C` (and `maximum`), where A and B are ids or
      numbers, becomes `C = min(A, B)` (`max`);
    - le_sugar:le_sugar/3: lists of values and section conditions.

    A twin keeps the new text only when every test of the program gives the
    same result as before (the same passes, the same failures); otherwise
    the file is left as it was, and the tool says why.

    ./myswipl.sh -q migration/resugar.pl -- [--dry] <file or folder> ...

    It reports, for each file: changed, unchanged, or kept (with the tests
    that differ). Only English twins are changed (le_sugar.pl reads English).
*/

:- use_module('../le_kbs').
:- use_module('../le_sugar').
:- use_module(library(pcre)).
:- use_module(library(readutil)).

:- initialization(main, main).

main(Argv) :-
    ( selectchk('--dry', Argv, Paths) -> Dry = true ; Paths = Argv, Dry = false ),
    findall(F, ( member(P, Paths), le_files(P, Fs), member(F, Fs) ), Files),
    foldl(resugar_file(Dry), Files, c(0, 0, 0), c(C, U, K)),
    format("~w changed, ~w unchanged, ~w kept as they were~n", [C, U, K]).

le_files(P, Fs) :-
    (   exists_directory(P)
    ->  findall(F, ( directory_member(P, F, [recursive(true), extensions([le])]) ), Fs0), msort(Fs0, Fs)
    ;   Fs = [P]
    ).

resugar_file(Dry, File, c(C0, U0, K0), c(C, U, K)) :-
    read_file_to_string(File, T0, []),
    (   \+ english(T0)
    ->  format("~w: not English, left~n", [File]), C = C0, U is U0 + 1, K = K0
    ;   catch(resugar_text(T0, T1), E, ( print_message(error, E), T1 = T0 )),
        (   T1 == T0
        ->  U is U0 + 1, C = C0, K = K0
        ;   same_results(File, T0, T1, Verdict),
            (   Verdict == same
            ->  (   Dry == true
                ->  format("~w: would change~n", [File])
                ;   setup_call_cleanup(open(File, write, S), write(S, T1), close(S)),
                    format("~w: changed~n", [File])
                ),
                C is C0 + 1, U = U0, K = K0
            ;   Verdict = differ(Why),
                format("~w: kept (~w)~n", [File, Why]),
                K is K0 + 1, C = C0, U = U0
            )
        )
    ).

english(T) :- re_match("^the target language is:"/m, T), \+ re_match("^(a linguagem|el lenguaje|la langue|il linguaggio|die Zielsprache)"/mi, T).

resugar_text(T0, T) :-
    min_max_text(T0, T1),
    le_sugar(T1, [], T).

%   `the minimum of A and B is C` -> `C = min(A, B)`, A, B and C ids or numbers.
min_max_text(T0, T) :-
    re_replace("the (minimum|maximum) of ([A-Z][A-Z0-9]*|[0-9][0-9.]*) and ([A-Z][A-Z0-9]*|[0-9][0-9.]*) is ([A-Z][A-Z0-9]*)"/g,
               "\\4 = \\1(\\2, \\3)", T0, T1),
    re_replace("= minimum\\("/g, "= min(", T1, T2),
    re_replace("= maximum\\("/g, "= max(", T2, T).

%   The program's tests give the same results with the new text, in the
%   twin's own folder (its includes and sources resolve as before).
same_results(File, T0, T1, Verdict) :-
    results(File, T0, R0),
    file_directory_name(File, Dir),
    format(atom(Tmp), '~w/.resugar_tmp.le', [Dir]),
    setup_call_cleanup(
        ( open(Tmp, write, S), write(S, T1), close(S) ),
        results(Tmp, T1, R1),
        delete_file(Tmp)),
    (   R0 == error
    ->  Verdict = differ("its tests could not run")
    ;   R0 == [] , \+ re_match("expects", T0)
    ->  Verdict = differ("it has no tests")
    ;   R0 == R1 -> Verdict = same
    ;   format(string(Why), "results differ: ~w before, ~w after", [R0, R1]),
        Verdict = differ(Why)
    ).

results(File, _, Rs) :-
    catch(( le_kbs:runTestsFor(File, test_file(_, Results)),
            findall(Q-S-K, ( member(R, Results), result_key(R, Q, S, K) ), Rs0),
            msort(Rs0, Rs) ),
          E, ( print_message(error, E), Rs = error )).

result_key(R, Q, S, K) :- R =.. [K, Q, S|_].
