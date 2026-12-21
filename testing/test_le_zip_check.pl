/** <module> The check of a zip before library(zip) opens it (le_zip_check.pl)

    SWI-Prolog's library(zip) aborts the process (a C assertion in
    pl-stream.c) on some damaged archives. Each damaged archive below is
    made from a good one, in Prolog, the way it was met: an empty upload,
    bytes that are no zip, a zip cut short, a zip whose bytes were encoded
    as UTF-8 on the way, an end record with a wrong offset or count, a
    signature inside the comment. All of these abort SWI-Prolog 10.1.12.
    The last test changes bytes of a good archive at random and opens each
    variant the check lets through: if the check is wrong, this test
    process aborts.

    Run with:  swipl -q -g run_tests -t halt testing/test_le_zip_check.pl
*/

:- module(test_le_zip_check, []).

:- use_module(library(plunit)).
:- use_module(library(zip)).
:- use_module(library(base64)).
:- use_module(library(random)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module('../le_zip_check').
:- use_module('../le_import').

		 /*******************************
		 *           ARCHIVES           *
		 *******************************/

good_zip(File) :-
    tmp_file_stream(binary, File, S), close(S),
    setup_call_cleanup(zip_open(File, write, Z, []),
        forall(member(Name-Content, ['a/b.txt'-"hello world, hello world, hello world",
                                     'c.txt'-"a second member"]),
               setup_call_cleanup(zipper_open_new_file_in_zip(Z, Name, Out, []),
                                  write(Out, Content), close(Out))),
        zip_close(Z)).

bytes_of(File, Bytes) :-
    read_file_to_codes(File, Bytes, [type(binary)]).

zip_from_bytes(Bytes, File) :-
    tmp_file_stream(binary, File, S),
    forall(member(B, Bytes), put_byte(S, B)),
    close(S).

%   The archive made from the good one by Change.
variant(Change, File) :-
    good_zip(Good), bytes_of(Good, B0),
    call(Change, B0, B),
    zip_from_bytes(B, File).

%   The position of the last occurrence of a 4-byte signature.
last_sig(Bytes, Sig, Pos) :-
    findall(P, ( append(Before, Rest, Bytes), append(Sig, _, Rest), length(Before, P) ), Ps),
    last(Ps, Pos).
first_sig(Bytes, Sig, Pos) :-
    once(( append(Before, Rest, Bytes), append(Sig, _, Rest) )),
    length(Before, Pos).

set_bytes(Bytes0, At, New, Bytes) :-
    length(New, N),
    length(Pre, At), append(Pre, Rest0, Bytes0),
    length(Old, N), append(Old, Rest, Rest0),
    append([Pre, New, Rest], Bytes).

eocd([0x50,0x4b,0x05,0x06]).
cdh([0x50,0x4b,0x01,0x02]).

empty(_, []).
noise(_, B) :- set_random(seed(7)), length(B, 500), maplist([X]>>random_between(0, 255, X), B).
half(B0, B) :- length(B0, N), H is N // 2, length(B, H), append(B, _, B0).
as_utf8(B0, B) :- atom_codes(A, B0), atom_codes(A, Cs), phrase(utf8_codes(Cs), B).
cd_offset(B0, B) :- eocd(E), last_sig(B0, E, P), At is P + 16, set_bytes(B0, At, [0xff,0xff,0xff,0x00], B).
count(B0, B) :- eocd(E), last_sig(B0, E, P), At is P + 10, set_bytes(B0, At, [0x09,0x00], B).
comment_sig(B0, B) :-
    eocd(E), last_sig(B0, E, P), At is P + 20,
    length(Pad, 20), maplist(=(0x20), Pad), append(E, Pad, Fake), length(Fake, FL),
    set_bytes(B0, At, [FL, 0], B1), append(B1, Fake, B).
encrypted(B0, B) :-
    cdh(C), first_sig(B0, C, P), At is P + 8, nth0(At, B0, F0), F is F0 \/ 1,
    set_bytes(B0, At, [F], B).
bzip2(B0, B) :- cdh(C), first_sig(B0, C, P), At is P + 10, set_bytes(B0, At, [12, 0], B).
prefix(B0, B) :- append([0x4d, 0x5a, 0, 0], B0, B).

utf8_codes([]) --> [].
utf8_codes([C|Cs]) --> utf8_code(C), utf8_codes(Cs).
utf8_code(C) --> { C < 0x80 }, !, [C].
utf8_code(C) --> { B1 is 0xC0 \/ (C >> 6), B2 is 0x80 \/ (C /\ 0x3F) }, [B1, B2].

:- begin_tests(le_zip_check).

test(a_good_archive) :-
    good_zip(F), zip_check(F, R), assertion(R == ok(2)).

test(empty_file) :-
    variant(empty, F), zip_check(F, R), assertion(R == bad(not_zip)).

test(not_a_zip) :-
    variant(noise, F), zip_check(F, R), assertion(R == bad(not_zip)).

test(cut_in_half) :-
    variant(half, F), zip_check(F, R), assertion(R = bad(damaged(_))).

test(encoded_as_utf8_on_the_way) :-
    variant(as_utf8, F), zip_check(F, R), assertion(R = bad(damaged(_))).

test(wrong_offset_of_the_central_directory) :-
    variant(cd_offset, F), zip_check(F, R), assertion(R = bad(damaged(_))).

test(wrong_count_of_entries) :-
    variant(count, F), zip_check(F, R), assertion(R = bad(damaged(_))).

test(a_signature_in_the_comment) :-
    variant(comment_sig, F), zip_check(F, R), assertion(R == bad(damaged(end_record))).

test(encrypted) :-
    variant(encrypted, F), zip_check(F, R), assertion(R == bad(encrypted('a/b.txt'))).

test(a_method_library_zip_cannot_read) :-
    variant(bzip2, F), zip_check(F, R), assertion(R == bad(method('a/b.txt', 12))).

test(bytes_before_the_archive) :-
    variant(prefix, F), zip_check(F, R), assertion(R = bad(damaged(_))).

test(limits) :-
    good_zip(F),
    zip_check(F, R1, [max_entries(1)]), assertion(R1 == bad(too_many(2, 1))),
    zip_check(F, R2, [max_unpacked(10)]), assertion(R2 = bad(too_big(_, 10))).

test(the_message, [error(format(_, _), zip_refused(not_zip))]) :-
    variant(empty, F), zip_must_be_safe(F).

%   File > Open of a damaged zip answers with the reason, and the process
%   is still here to say so.
test(an_upload_is_refused_with_the_reason) :-
    variant(half, F), bytes_of(F, Bytes), atom_codes(A, Bytes), base64(A, B64),
    import_upload("bundle.zip", base64(B64), R, []),
    get_dict(error, R, Msg),
    assertion(sub_string(Msg, _, _, _, "bundle.zip")).

%   Random changes to a good archive: every variant the check lets through
%   opens and reads without aborting (zip_open/4 and the reads may still
%   fail or throw: that is an ordinary error).
test(random_changes_never_abort) :-
    good_zip(Good), bytes_of(Good, B0), length(B0, N),
    set_random(seed(2026)),
    forall(between(1, 150, _),
           (   random_change(B0, N, B),
               zip_from_bytes(B, F),
               zip_check(F, R),
               (   R = ok(_)
               ->  ignore(catch(walk_zip(F), _, true))
               ;   true
               ),
               delete_file(F)
           )).

random_change(B0, _, B) :-
    random_between(1, 3, K),
    numlist(1, K, Ks),
    foldl(change_one, Ks, B0, B).

%   One change: a byte near the end (the end record) or anywhere set to a
%   random value, or the archive cut at a random place.
change_one(_, B0, B) :-
    length(B0, N),
    (   N =:= 0
    ->  B = B0
    ;   random_between(0, 2, Kind),
        Max is N - 1,
        (   Kind =:= 0 -> Lo is max(0, N - 60) ; Lo = 0 ),
        random_between(Lo, Max, At),
        (   Kind =:= 2
        ->  length(B, At), append(B, _, B0)
        ;   random_between(0, 255, V), set_bytes(B0, At, [V], B)
        )
    ).

walk_zip(F) :-
    setup_call_cleanup(zip_open(F, read, Z, []),
                       ( zipper_goto(Z, first) -> walk(Z) ; true ),
                       zip_close(Z)).
walk(Z) :-
    ignore(catch(setup_call_cleanup(zipper_open_current(Z, In, [type(binary)]),
                                    read_stream_to_codes(In, _), close(In)), _, true)),
    (   catch(zipper_goto(Z, next), _, fail) -> walk(Z) ; true ).

:- end_tests(le_zip_check).
