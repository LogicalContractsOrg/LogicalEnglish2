/** <module> RegelRecht's Gherkin scenarios (`.feature`) -> terms

    The step vocabulary is the one of `bdd/grammar.yaml` in RegelRecht; the
    steps read so far are those the corpus uses:

        Given the calculation date is "D"            -> date(D)
        Given law "L" is loaded                      -> load(L)
        Given the following parameters: | k | v |    -> params([k-v])
        Given parameter "k" is "v" / is 40000        -> params([k-v])
        Given parameter "k" is the collection: | f | -> params([k-collection(Rows)])  (Rows: [[f-v]])
        Given the following "T" data with key "K":   -> data(T, K, Rows)  (Rows: [[k-v]])
        Given the following findings: | k | v |      -> findings([k-v])  (open terms decided per case)
        When I evaluate "O" of "L"                   -> eval(O, L)
        When I evaluate outputs "O1, O2" of "L"      -> eval("O1, O2", L)  (rr_oracle splits it)
        Then output "O" equals V / is true|false     -> expect(O, V)
        Then output "O" is absent                    -> expect(O, null)     (no value)
        Then output "O" is unknown                   -> expect(O, unknown)  (an input not given, RFC-036)
        Then the execution succeeds                  -> succeeds
        anything else                                -> step(Text)  (kept, counted)

    feature_file(+File, -Feature): Feature = feature(Name, Background, Scenarios),
    Scenario = scenario(Name, Tags, Steps). A table belongs to the step above it.
*/
:- module(rr_gherkin, [feature_file/2, feature_files/1]).

:- use_module(library(readutil)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(filesex)).
:- use_module(corpus).

feature_files(Files) :-
    corpus_dir(Root),
    findall(F, ( directory_member(Root, F, [recursive(true), extensions([feature])]) ), Fs),
    sort(Fs, Files).

feature_file(File, feature(Name, Background, Scenarios)) :-
    read_file_to_string(File, S, []),
    split_string(S, "\n", "\r", Lines0),
    include(content_line, Lines0, Lines1),
    maplist([L, T]>>normalize_space(string(T), L), Lines1, Lines),
    blocks(Lines, none, [], Blocks),
    (   member(feature(Name), Blocks) -> true ; Name = "" ),
    (   member(background(BSteps), Blocks) -> steps(BSteps, Background) ; Background = [] ),
    findall(scenario(N, Tags, St),
            ( member(scenario(N, Tags, Raw), Blocks), steps(Raw, St) ),
            Scenarios).

content_line(L) :-
    normalize_space(string(T), L), T \== "", \+ sub_string(T, 0, 1, _, "#").

% blocks(+Lines, +PendingTags, +Acc, -Blocks)
blocks([], _, Acc, Blocks) :- reverse(Acc, Blocks).
blocks([L|Ls], Tags, Acc, Blocks) :-
    (   sub_string(L, 0, _, _, "Feature:")
    ->  sub_string(L, 8, _, 0, N0), normalize_space(string(N), N0),
        blocks(Ls, none, [feature(N)|Acc], Blocks)
    ;   sub_string(L, 0, 1, _, "@")
    ->  split_string(L, " ", "", Ts), blocks(Ls, Ts, Acc, Blocks)
    ;   sub_string(L, 0, _, _, "Background:")
    ->  take_steps(Ls, Raw, Rest), blocks(Rest, none, [background(Raw)|Acc], Blocks)
    ;   ( sub_string(L, 0, _, _, "Scenario:") ; sub_string(L, 0, _, _, "Scenario Outline:") )
    ->  sub_string(L, B, _, _, ":"), !, B1 is B + 1, sub_string(L, B1, _, 0, N0),
        normalize_space(string(N), N0),
        ( Tags == none -> T1 = [] ; T1 = Tags ),
        take_steps(Ls, Raw, Rest), blocks(Rest, none, [scenario(N, T1, Raw)|Acc], Blocks)
    ;   blocks(Ls, Tags, Acc, Blocks)       % the feature's free text
    ).

take_steps([], [], []).
take_steps([L|Ls], Raw, Rest) :-
    (   ( sub_string(L, 0, _, _, "Scenario") ; sub_string(L, 0, 1, _, "@")
        ; sub_string(L, 0, _, _, "Background:") ; sub_string(L, 0, _, _, "Examples:") )
    ->  Raw = [], Rest = [L|Ls]
    ;   Raw = [L|Raw1], take_steps(Ls, Raw1, Rest)
    ).

% steps(+RawLines, -Steps): a step line and the table lines that follow it.
steps([], []).
steps([L|Ls], [Step|Steps]) :-
    take_table(Ls, Rows, Rest),
    step_text(L, Text),
    step(Text, Rows, Step),
    steps(Rest, Steps).

take_table([L|Ls], [Cells|Rows], Rest) :-
    sub_string(L, 0, 1, _, "|"), !,
    split_string(L, "|", " ", Parts0),
    Parts0 = [_|Parts1], append(Cells0, [_], Parts1), !,
    maplist([C, V]>>normalize_space(string(V), C), Cells0, Cells),
    take_table(Ls, Rows, Rest).
take_table(Ls, [], Ls).

step_text(L, Text) :-
    member(K, ["Given ", "When ", "Then ", "And ", "But "]),
    sub_string(L, 0, Len, _, K), !,
    sub_string(L, Len, _, 0, Text).
step_text(L, L).

step(T, _, date(D)) :- quoted_after(T, "the calculation date is ", [D]), !.
step(T, _, load(L)) :- quoted_after(T, "law ", [L]), sub_string(T, _, _, 0, "is loaded"), !.
step(T, Rows, params(KVs)) :-
    sub_string(T, 0, _, _, "the following parameters"), !,
    findall(K-V, member([K, V], Rows), KVs).
step(T, Rows, params([K-collection(Recs)])) :-
    quoted_after(T, "parameter ", [K]), sub_string(T, _, _, 0, "is the collection:"), !,
    table_records(Rows, Recs).
step(T, _, params([K-V])) :- quoted_after(T, "parameter ", [K, V]), !.
step(T, _, params([K-V])) :-                    % parameter "k" is 40000 (a number or true/false, unquoted)
    quoted_after(T, "parameter ", [K]),
    split_string(T, "\"", "", Parts), last(Parts, Tail0),
    normalize_space(string(Tail), Tail0), sub_string(Tail, 0, _, _, "is "), !,
    sub_string(Tail, 3, _, 0, V).
step(T, Rows, findings(KVs)) :-
    sub_string(T, 0, _, _, "the following findings"), !,
    findall(K-V, member([K, V], Rows), KVs).
step(T, Rows, data(Table, Key, Recs)) :-
    sub_string(T, 0, _, _, "the following "), quoted(T, [Table, Key|_]), !,
    table_records(Rows, Recs).
step(T, _, eval(O, L)) :- quoted_after(T, "I evaluate ", [O, L]), !.
step(T, _, expect(O, V)) :-
    quoted_after(T, "output ", [O|_]), !,
    format(string(Head), "output \"~w\"", [O]),               % the text after the output's name
    sub_string(T, B, HL, _, Head), B1 is B + HL, sub_string(T, B1, _, 0, Tail0),
    normalize_space(string(Tail), Tail0),
    (   sub_string(Tail, 0, _, _, "equals ") -> sub_string(Tail, 7, _, 0, V0), value(V0, V)
    ;   sub_string(Tail, 0, _, _, "is ") -> sub_string(Tail, 3, _, 0, V0), value(V0, V)
    ;   V = step(Tail)
    ).
step("the execution succeeds", _, succeeds) :- !.
step(T, _, fails) :- sub_string(T, 0, _, _, "the execution fails"), !.
step(T, Rows, step(T, Rows)).

table_records([Header|Body], Recs) :- !,
    findall(R, ( member(Row, Body), pairs_keys_values(R, Header, Row) ), Recs).
table_records([], []).

value(S0, V) :-
    normalize_space(string(S), S0),
    (   S == "true" -> V = true
    ;   S == "false" -> V = false
    ;   S == "unknown" -> V = unknown
    ;   ( S == "absent" ; S == "null" ) -> V = null
    ;   number_string(N, S) -> V = N
    ;   S == "\"null\"" -> V = null                       % (`equals "null"`: the runner reads no value)
    ;   sub_string(S, 0, 1, _, "\""), sub_string(S, 1, _, 1, In) -> V = In
    ;   V = S
    ).

quoted_after(T, Prefix, Qs) :- sub_string(T, 0, _, _, Prefix), quoted(T, Qs).

quoted(T, Qs) :-
    split_string(T, "\"", "", Parts),
    findall(Q, ( nth1(I, Parts, Q), I mod 2 =:= 0 ), Qs).
