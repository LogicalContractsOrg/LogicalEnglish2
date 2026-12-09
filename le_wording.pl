/** <module> Wording tables: how a translated program's relations read in English

    One format for the translators that name the relations of a source by
    hand (MigrationsRenewalPlan §8, step 2.11): the format LPS2's Drools
    reader already reads (`<stem>.wording` beside the source), here for all
    of them — Epilog, Daml, PDDL, the old-syntax converter, Solidity.

        % Fire.wording — how the facts and changes of Fire.drl read in English.
        alarm: an alarm is on
        alarm_starts: an alarm goes on; known as alarm_goes_on
        fire_ends: the fire in *a room* is put out; known as fire_is_put_out
        control: *a player* has the move

    One line per relation of the source: its name, a colon, its template
    (the places in asterisks, in the order of the relation's arguments) and,
    after `; known as`, the name the twin gives it (by default the source's).
    Blank lines and lines that start with `%` or `#` are comments.

    A translator looks a relation up with wording_template/4 and falls back
    to its own naive wording when the table has no line for it.
*/
:- module(le_wording, [
    read_wording/2,          % +FileOrText, -Entries
    wording_template/4,      % +Entries, +Name, +Arity, -Text
    wording_known_as/3       % +Entries, +Name, -KnownAs
]).

:- use_module(library(lists)).

%!  read_wording(+Source, -Entries) is det.
%
%   Source is file(File) or text(Text). Entries: w(Name, Text, KnownAs, Line),
%   Name and KnownAs atoms, Text a string. A missing file is no entries.
read_wording(file(File), Entries) :- !,
    (   exists_file(File)
    ->  read_file_to_string(File, Text, [encoding(utf8)]),
        read_wording(text(Text), Entries)
    ;   Entries = []
    ).
read_wording(text(Text), Entries) :-
    split_string(Text, "\n", "\r", Ls),
    findall(w(Name, Txt, As, N),
            ( nth1(N, Ls, L0), normalize_space(string(L), L0),
              L \== "", \+ sub_string(L, 0, 1, _, "%"), \+ sub_string(L, 0, 1, _, "#"),
              once(sub_string(L, B, 1, _, ":")),
              sub_string(L, 0, B, _, N0), normalize_space(atom(Name), N0),
              B1 is B + 1, sub_string(L, B1, _, 0, R0), normalize_space(string(R), R0),
              (   sub_string(R, K, _, _, "; known as ")
              ->  sub_string(R, 0, K, _, Txt0), K1 is K + 11, sub_string(R, K1, _, 0, A0),
                  normalize_space(atom(As), A0)
              ;   Txt0 = R, As = Name
              ),
              normalize_space(string(Txt), Txt0) ),
            Entries).

%!  wording_template(+Entries, +Name, +Arity, -Text) is semidet.
%
%   The template of relation Name/Arity: a line for Name whose template has
%   Arity places.
wording_template(Entries, Name, Arity, Text) :-
    member(w(Name, Text, _, _), Entries),
    places(Text, Arity), !.

%!  wording_known_as(+Entries, +Name, -KnownAs) is semidet.
wording_known_as(Entries, Name, As) :-
    memberchk(w(Name, _, As, _), Entries).

places(Text, N) :-
    split_string(Text, "*", "", Parts),
    length(Parts, L),
    N is (L - 1) // 2.
