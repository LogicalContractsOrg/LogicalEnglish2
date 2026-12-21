:- module(le_zip_check,
          [ zip_check/2,            % +File, -Result
            zip_check/3,            % +File, -Result, +Options
            zip_must_be_safe/1,     % +File
            zip_must_be_safe/2,     % +File, +Options
            zip_reason_text/2       % +Reason, -Text
          ]).

/** <module> A check of a zip archive before library(zip) opens it

SWI-Prolog's library(zip) (minizip inside, SWI-Prolog 10.1.12) aborts the
whole process, with "Sunlock: Assertion failed" in pl-stream.c, when
zip_open/4 is given a file that minizip does not accept as an archive: an
empty file, a file that is not a zip, a zip cut in half, a zip whose bytes
were re-encoded as UTF-8 on the way, a zip whose end record gives a wrong
offset or count of its central directory. A server that opens an uploaded
zip with zip_open/4 can be stopped by one upload.

zip_check/2 reads the structure of the archive with ordinary binary reads
and seeks, in Prolog only (so it runs in the WebAssembly build too), and
says whether zip_open/4 can be given the file. It checks what minizip checks
when it opens an archive, and more strictly:

  1. the end-of-central-directory record is there, whole, near the end of
     the file (with its Zip64 locator and record when the archive needs them);
  2. the archive is on one disk;
  3. the central directory starts and ends where the end record says, and
     ends exactly where the end record (or the Zip64 record) begins: no
     bytes before the archive (a self-extracting program) and no gaps;
  4. it holds as many entries as the end record says, each a whole
     central-directory header;
  5. each entry's local header is inside the file, before the central
     directory, has the local signature, agrees with its central header as
     minizip requires (method, name length, CRC and sizes), and its data fit
     before the central directory;
  6. no entry is encrypted, and each is stored or deflated (the only
     methods library(zip) reads);
  7. the archive has at most `max_entries` entries (default 100000) and
     unpacks to at most `max_unpacked` bytes (default 1 GiB, the sizes the
     central directory declares: minizip reads no more than the declared
     size of an entry).

What it does not check: the compressed data themselves (a damaged deflate
stream or a wrong CRC is an ordinary error of zipper_open_current/3 or of
closing the entry, which the caller can catch).
*/

:- use_module(library(lists)).
:- use_module(library(option)).
:- use_module(le_i18n).

%!  zip_check(+File, -Result) is det.
%!  zip_check(+File, -Result, +Options) is det.
%
%   Result is `ok(Entries)`, Entries the number of entries, or
%   `bad(Reason)`, Reason a term that zip_reason_text/2 puts in words:
%   not_zip, damaged(Detail), split, encrypted(Name), method(Name, M),
%   too_many(N, Max), too_big(Bytes, Max). Options: max_entries(N),
%   max_unpacked(Bytes).
zip_check(File, Result) :-
    zip_check(File, Result, []).

zip_check(File, Result, Options) :-
    catch(setup_call_cleanup(
              open(File, read, S, [type(binary)]),
              check_stream(S, File, Options, Result0),
              close(S)),
          E,
          Result0 = bad(damaged(E))),
    Result = Result0.

%!  zip_must_be_safe(+File) is det.
%!  zip_must_be_safe(+File, +Options) is det.
%
%   Throws error(format(Message), zip_refused(Reason)) unless zip_check/3
%   finds File safe to open; Message says why, in the program's language.
zip_must_be_safe(File) :-
    zip_must_be_safe(File, []).

zip_must_be_safe(File, Options) :-
    zip_check(File, Result, Options),
    (   Result = ok(_)
    ->  true
    ;   Result = bad(Reason),
        zip_reason_text(Reason, Why),
        file_base_name(File, Base),
        le_msg(zip_refused, [file-Base, reason-Why], Msg),
        throw(error(format("~w", [Msg]), zip_refused(Reason)))
    ).

%!  zip_reason_text(+Reason, -Text) is det.
zip_reason_text(not_zip, T) :- !, le_msg(zip_reason_not_zip, [], T).
zip_reason_text(damaged(_), T) :- !, le_msg(zip_reason_damaged, [], T).
zip_reason_text(split, T) :- !, le_msg(zip_reason_split, [], T).
zip_reason_text(encrypted(N), T) :- !, le_msg(zip_reason_encrypted, [name-N], T).
zip_reason_text(method(N, M), T) :- !, le_msg(zip_reason_method, [name-N, method-M], T).
zip_reason_text(too_many(N, Max), T) :- !, le_msg(zip_reason_too_many, [n-N, max-Max], T).
zip_reason_text(too_big(B, Max), T) :- !,
    MB is ceiling(B / 1048576), MaxMB is Max // 1048576,
    le_msg(zip_reason_too_big, [mb-MB, max-MaxMB], T).
zip_reason_text(R, T) :- format(atom(T), "~q", [R]).

		 /*******************************
		 *         THE STRUCTURE        *
		 *******************************/

check_stream(S, File, Options, Result) :-
    size_file(File, Size),
    option(max_entries(MaxN), Options, 100000),
    option(max_unpacked(MaxU), Options, 1073741824),
    (   find_eocd(S, Size, EPos, Fits)
    ->  (   Fits == true
        ->  catch(check_archive(S, Size, EPos, MaxN, MaxU, Result),
                  bad(Why), Result = bad(Why))
        ;   Result = bad(damaged(end_record))
        )
    ;   starts_like_a_zip(S)
    ->  Result = bad(damaged(no_end_record))
    ;   Result = bad(not_zip)
    ).

starts_like_a_zip(S) :-
    catch(read_at(S, 0, 4, [0x50,0x4b,0x03,0x04]), _, fail).

%   The end-of-central-directory record: the last "PK\5\6" in the last
%   65557 bytes (22 bytes of record, at most 65535 of comment) with a whole
%   record after it, the one minizip takes. Fits is false when the comment
%   the record declares does not fit in the file (minizip would read a
%   signature inside a comment as the record, and abort on it).
find_eocd(S, Size, Pos, Fits) :-
    Size >= 22,
    Tail is min(Size, 65557),
    Start is Size - Tail,
    read_at(S, Start, Tail, Bytes),
    findall(P, ( append(Before, [0x50,0x4b,0x05,0x06|_], Bytes),
                 length(Before, P0), P is Start + P0,
                 P + 22 =< Size ),
            Ps),
    last(Ps, Pos),
    Off is Pos - Start,
    length(Skip, Off), append(Skip, Rec, Bytes),
    u16(Rec, 20, CommentLen),
    ( Pos + 22 + CommentLen =:= Size -> Fits = true ; Fits = false ).

check_archive(S, Size, EPos, MaxN, MaxU, ok(N)) :-
    read_at(S, EPos, 22, E),
    u16(E, 4, Disk), u16(E, 6, CDDisk),
    u16(E, 8, NDisk), u16(E, 10, N16),
    u32(E, 12, CDSize32), u32(E, 16, CDOff32),
    (   ( N16 =:= 0xFFFF ; CDSize32 =:= 0xFFFFFFFF ; CDOff32 =:= 0xFFFFFFFF ; NDisk =:= 0xFFFF )
    ->  zip64_end(S, EPos, N, CDSize, CDOff, CDEnd)
    ;   ( Disk =\= 0 ; CDDisk =\= 0 ) -> throw(bad(split))
    ;   NDisk =\= N16 -> throw(bad(damaged(entry_count)))
    ;   N = N16, CDSize = CDSize32, CDOff = CDOff32, CDEnd = EPos
    ),
    (   CDOff + CDSize =:= CDEnd -> true
    ;   CDOff + CDSize < CDEnd -> throw(bad(damaged(bytes_before_the_archive)))
    ;   throw(bad(damaged(central_directory_overruns)))
    ),
    (   N =< MaxN -> true ; throw(bad(too_many(N, MaxN))) ),
    (   N * 46 =< CDSize -> true ; throw(bad(damaged(entry_count))) ),
    read_at(S, CDOff, CDSize, CD),
    entries(CD, 0, N, S, Size, CDOff, 0, Unpacked),
    (   Unpacked =< MaxU -> true ; throw(bad(too_big(Unpacked, MaxU))) ).

%   The Zip64 locator, 20 bytes before the end record, and the Zip64 end
%   record it points at; CDEnd is where that record begins.
zip64_end(S, EPos, N, CDSize, CDOff, CDEnd) :-
    LPos is EPos - 20,
    (   LPos >= 0 -> true ; throw(bad(damaged(no_zip64_locator))) ),
    read_at(S, LPos, 20, L),
    (   L = [0x50,0x4b,0x06,0x07|_] -> true ; throw(bad(damaged(no_zip64_locator))) ),
    u32(L, 4, RDisk), u64(L, 8, RPos), u32(L, 16, Disks),
    (   RDisk =:= 0, Disks =< 1 -> true ; throw(bad(split)) ),
    (   RPos + 56 =< LPos -> true ; throw(bad(damaged(zip64_record))) ),
    read_at(S, RPos, 56, R),
    (   R = [0x50,0x4b,0x06,0x06|_] -> true ; throw(bad(damaged(zip64_record))) ),
    u32(R, 16, Disk), u32(R, 20, CDDisk),
    u64(R, 24, NDisk), u64(R, 32, N),
    u64(R, 40, CDSize), u64(R, 48, CDOff),
    (   Disk =:= 0, CDDisk =:= 0 -> true ; throw(bad(split)) ),
    (   NDisk =:= N -> true ; throw(bad(damaged(entry_count))) ),
    CDEnd = RPos.

%   Each central-directory header in turn: whole, inside CD, and its entry
%   readable (local header, data before the central directory, method).
entries(CD, _, 0, _, _, _, U, U) :- !,
    ( CD == [] -> true ; throw(bad(damaged(central_directory_longer_than_its_entries))) ).
entries(CD, I, K, S, Size, CDOff, U0, U) :-
    (   CD = [0x50,0x4b,0x01,0x02|_], length(H, 46), append(H, Rest0, CD)
    ->  true
    ;   throw(bad(damaged(central_header(I))))
    ),
    u16(H, 8, Flags), u16(H, 10, Method),
    u32(H, 20, CSize32), u32(H, 24, USize32),
    u16(H, 28, NL), u16(H, 30, EL), u16(H, 32, CL),
    u16(H, 34, Disk16), u32(H, 42, Off32),
    VarLen is NL + EL + CL,
    (   length(Var, VarLen), append(Var, Rest, Rest0)
    ->  true
    ;   throw(bad(damaged(central_header(I))))
    ),
    length(NameCodes, NL), append(NameCodes, AfterName, Var),
    length(Extra, EL), append(Extra, _Comment, AfterName),
    atom_codes(Name, NameCodes),
    zip64_fields(Extra, USize32, CSize32, Off32, Disk16, USize, CSize, Off, Disk),
    (   Disk =:= 0 -> true ; throw(bad(split)) ),
    (   Flags /\ 1 =:= 0 -> true ; throw(bad(encrypted(Name))) ),
    (   memberchk(Method, [0, 8]) -> true ; throw(bad(method(Name, Method))) ),
    u32(H, 16, CRC),
    local_entry(S, Size, CDOff, I, Off, CSize, central(Method, CRC, CSize32, USize32, NL)),
    U1 is U0 + USize,
    I1 is I + 1, K1 is K - 1,
    entries(Rest, I1, K1, S, Size, CDOff, U1, U).

%   The sizes, offset and disk of a Zip64 entry: those that are all ones in
%   the header are in the extra field 0x0001, in this order.
zip64_fields(Extra, U32, C32, O32, D16, U, C, O, D) :-
    (   ( U32 =:= 0xFFFFFFFF ; C32 =:= 0xFFFFFFFF ; O32 =:= 0xFFFFFFFF ; D16 =:= 0xFFFF )
    ->  (   extra_block(Extra, 0x0001, Data) -> true ; throw(bad(damaged(zip64_extra))) ),
        z64(U32, 0xFFFFFFFF, 8, Data, D1, U),
        z64(C32, 0xFFFFFFFF, 8, D1, D2, C),
        z64(O32, 0xFFFFFFFF, 8, D2, D3, O),
        z64(D16, 0xFFFF, 4, D3, _, D)
    ;   U = U32, C = C32, O = O32, D = D16
    ).

z64(V32, All, Len, Data0, Data, V) :-
    (   V32 =:= All
    ->  (   length(B, Len), append(B, Data, Data0) -> true ; throw(bad(damaged(zip64_extra))) ),
        le_int(B, V)
    ;   V = V32, Data = Data0
    ).

extra_block(Extra, Id, Data) :-
    Extra = [A, B, C, D|Rest],
    Id0 is A + B*256, Len is C + D*256,
    length(Block, Len), append(Block, More, Rest), !,
    (   Id0 =:= Id -> Data = Block ; extra_block(More, Id, Data) ).

%   The local header: inside the file, before the central directory, with
%   its signature, its data before the central directory, and agreeing with
%   the central header the way minizip wants it to when an entry is opened
%   (unz64local_CheckCurrentFileCoherencyHeader): the same method and name
%   length, and the same CRC and sizes unless its bit 3 says that they come
%   after the data. An entry that disagrees makes zipper_open_current/3
%   print an error, and the error starts the debugger: in the main thread
%   with no terminal, the process exits; in a server's thread, the thread
%   is aborted past any catch/3.
local_entry(S, Size, CDOff, I, Off, CSize, central(Method, CRC, CSize32, USize32, CNL)) :-
    (   Off + 30 =< CDOff, Off + 30 =< Size -> true ; throw(bad(damaged(local_header(I)))) ),
    read_at(S, Off, 30, L),
    (   L = [0x50,0x4b,0x03,0x04|_] -> true ; throw(bad(damaged(local_header(I)))) ),
    u16(L, 6, LFlags), u16(L, 8, LMethod),
    u32(L, 14, LCRC), u32(L, 18, LCSize), u32(L, 22, LUSize),
    u16(L, 26, NL), u16(L, 28, EL),
    (   LMethod =:= Method, NL =:= CNL,
        (   LFlags /\ 8 =\= 0
        ->  true
        ;   LCRC =:= CRC,
            ( LCSize =:= 0xFFFFFFFF ; LCSize =:= CSize32 ),
            ( LUSize =:= 0xFFFFFFFF ; LUSize =:= USize32 )
        )
    ->  true
    ;   throw(bad(damaged(local_header_disagrees(I))))
    ),
    (   Off + 30 + NL + EL + CSize =< CDOff -> true ; throw(bad(damaged(entry_data(I)))) ).

		 /*******************************
		 *            BYTES             *
		 *******************************/

read_at(S, Pos, Len, Bytes) :-
    seek(S, Pos, bof, _),
    read_bytes(Len, S, Bytes0),
    (   length(Bytes0, Len) -> Bytes = Bytes0 ; throw(bad(damaged(cut_short))) ).

read_bytes(0, _, []) :- !.
read_bytes(N, S, Bytes) :-
    get_byte(S, B),
    (   B == -1
    ->  Bytes = []
    ;   Bytes = [B|Bs], N1 is N - 1, read_bytes(N1, S, Bs)
    ).

u16(Bytes, At, V) :- nth0(At, Bytes, A), At1 is At+1, nth0(At1, Bytes, B), V is A + B*256.
u32(Bytes, At, V) :- u16(Bytes, At, L), At2 is At+2, u16(Bytes, At2, H), V is L + H*65536.
u64(Bytes, At, V) :- u32(Bytes, At, L), At4 is At+4, u32(Bytes, At4, H), V is L + H*4294967296.

le_int([], 0).
le_int([B|Bs], V) :- le_int(Bs, V1), V is B + V1*256.
