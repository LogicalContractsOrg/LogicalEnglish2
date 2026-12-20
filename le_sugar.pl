/** <module> The constructs from the wordings of policies, written back

    LE2's language reference §18 has short forms of ordinary Logical English
    taken from insurance policies and laws. A program that a translator or the
    Contract Assistant writes says the same things at length. This module
    finds, in the text of such a program, two of the long forms and writes
    them as the short ones:

    - a condition that introduces a thing (`and the loss is caused by a
      cause`) followed by a membership of that thing in a written list (`and
      the cause is in [fire, storm, flood]`), the thing used nowhere else in
      the rule: a list of values (§18.1);
    - the rules of a section (`section exclusions is:`) that all start with
      the same conditions: the conditions of the section (§18.2).

    It works on the text, so le_writer.pl, LPS2's writer and the Contract
    Assistant's Prolog-to-LE step can all use it, and it changes only what it
    recognises exactly. The other constructs are written by le_writer.pl
    itself (min and max, chains), or come from the source's own structure
    (write-backs).
*/
:- module(le_sugar, [
    le_sugar/3,                 % +Text0, +Options, -Text
    le_sugar_lists/2,           % +Text0, -Text
    le_sugar_sections/2         % +Text0, -Text
]).

:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pcre), []).

%!  le_sugar(+Text0, +Options, -Text) is det.
%
%   Options: lists(Bool) (default true), sections(Bool) (default true).
le_sugar(Text0, Options, Text) :-
    (   option_true(sections, Options) -> le_sugar_sections(Text0, Text1) ; Text1 = Text0 ),
    (   option_true(lists, Options) -> le_sugar_lists(Text1, Text) ; Text = Text1 ).

option_true(K, Options) :-
    O =.. [K, V],
    ( memberchk(O, Options) -> V == true ; true ).

		 /*******************************
		 *        LISTS OF VALUES       *
		 *******************************/

%!  le_sugar_lists(+Text0, -Text) is det.
le_sugar_lists(Text0, Text) :-
    split_string(Text0, "\n", "", Lines0),
    rules_lines(Lines0, Lines),
    atomic_list_concat(Lines, '\n', A),
    atom_string(A, Text).

%   The lines, rule by rule (a rule ends at a line that ends with a full
%   stop), each rule rewritten.
rules_lines([], []).
rules_lines(Lines0, Lines) :-
    take_rule(Lines0, Rule0, Rest),
    sugar_rule_lists(Rule0, Rule),
    rules_lines(Rest, Lines1),
    append(Rule, Lines1, Lines).

take_rule([L|Ls], [L|Rule], Rest) :-
    (   rule_end(L) -> Rule = [], Rest = Ls
    ;   Ls == [] -> Rule = [], Rest = []
    ;   take_rule(Ls, Rule, Rest)
    ).

rule_end(L) :- split_string(L, "", " \t", [S]), sub_string(S, _, 1, 0, ".").

sugar_rule_lists(Rule0, Rule) :-
    (   append(Before, [L1, L2|After], Rule0),
        list_pair(L1, L2, Rule0, New)
    ->  append(Before, New, R1), append(R1, After, Rule1),
        sugar_rule_lists(Rule1, Rule)
    ;   append(Before, [L0|After0], Rule0),
        or_chain(Before, L0, After0, New, After)
    ->  append(Before, New, R1), append(R1, After, Rule1),
        sugar_rule_lists(Rule1, Rule)
    ;   Rule = Rule0
    ).

%   An or-chain that is a whole block: "<ind>if <stem> <v1>" (or the first
%   line under a line that ends with `that` or a colon), then "<ind>or <stem>
%   <v2>" ..., each value one word or one quoted text, and nothing more at
%   that level after it. An `and` line before an `or` line groups otherwise
%   in Logical English ((x and A) or B), so a chain that starts with `and`
%   is left as it is.
or_chain(Before, L0, After0, New, After) :-
    re_matchsub("^(?<ind>\\s*)(?<conn>if\\s+)?(?<stem>\\S.*\\S)\\s+(?<v>\"[^\"]*\"|[A-Za-z0-9_]+)\\s*$", L0, M0, []),
    get_dict(ind, M0, Ind), get_dict(stem, M0, Stem), get_dict(v, M0, V0),
    (   get_dict(conn, M0, C), C \== "" -> true
    ;   last(Before, P), re_match("(\\bthat|:|\\bif)\\s*$", P)
    ),
    \+ sub_string(Stem, _, _, _, " if "),
    \+ re_match("^(and|or|otherwise|either|it is not)\\b", Stem),
    or_lines(After0, Ind, Stem, Vs, Stop, After),
    Vs = [_|_],
    (   Stop == "."
    ->  true
    ;   After = [Next|_], re_matchsub("^(?<ind>\\s*)", Next, MN, []), get_dict(ind, MN, NInd),
        string_length(NInd, NL), string_length(Ind, IL), NL < IL
    ;   After == []
    ),
    get_dict(conn, M0, Conn0), ( Conn0 == "" -> Conn = "" ; Conn = "if " ),
    format(string(Head), "~w~w~w any of the following:", [Ind, Conn, Stem]),
    string_concat(Ind, "    ", ItemInd),
    items_lines([V0|Vs], ItemInd, Stop, Items),
    New = [Head|Items].

or_lines([L|Ls], Ind, Stem, [V|Vs], Stop, After) :-
    re_matchsub("^(?<ind>\\s*)or\\s+(?<stem>\\S.*\\S)\\s+(?<v>\"[^\"]*\"|[A-Za-z0-9_]+)(?<stop>\\.?)\\s*$", L, M, []),
    get_dict(ind, M, Ind), get_dict(stem, M, Stem), get_dict(v, M, V), !,
    get_dict(stop, M, Stop0),
    (   Stop0 == "." -> Vs = [], Stop = ".", After = Ls
    ;   or_lines(Ls, Ind, Stem, Vs, Stop, After) -> true
    ;   Vs = [], Stop = "", After = Ls
    ).

%   L1: "<indent><words> a <type>" (or "an"), perhaps with an id after the
%   type ("a cause C", as the Contract Assistant writes); L2: "<indent>and the
%   <type> is in [<items>]", or "and <id> is in [...]", or "and the <type>
%   <id> is in [...]", with an optional final full stop; the thing named
%   nowhere else in the rule.
list_pair(L1, L2, Rule, New) :-
    re_matchsub("^(?<ind>\\s*)(?<stem>.*\\S)\\s+(?:a|an)\\s+(?<type>[a-z][a-z ]*[a-z])(?:\\s+(?<id>[A-Z][A-Z0-9]*))?\\s*$", L1, M1, []),
    get_dict(type, M1, Type),
    ( get_dict(id, M1, Id0), Id0 \== "" -> Id = Id0 ; Id = none ),
    l2_match(L2, Type, Id, ItemsS, Stop),
    get_dict(ind, M1, Ind), get_dict(stem, M1, Stem),
    \+ sub_string(Stem, _, _, _, " if "),           % not a head and its first condition on one line
    split_string(ItemsS, ",", " ", Items), Items = [_, _|_],
    forall(member(I, Items), I \== ""),
    %  the thing is used nowhere else in the rule
    atomic_list_concat(['the ', Type], ThePhrase),
    findall(x, ( member(L, Rule), L \== L2, L \== L1,
                 ( sub_string(L, _, _, _, ThePhrase)
                 ; Id \== none, format(string(IdRe), "\\b~w\\b", [Id]), re_match(IdRe, L) ) ), []),
    string_concat(Ind, "    ", ItemInd),
    format(string(Head), "~w~w any of the following:", [Ind, Stem]),
    items_lines(Items, ItemInd, Stop, ItemLines),
    New = [Head|ItemLines].

l2_match(L2, Type, Id, ItemsS, Stop) :-
    re_matchsub("^\\s*and\\s+(?<subj>.+?)\\s+is\\s+in\\s+\\[(?<items>[^\\]\\[\"']*)\\](?<stop>\\.?)\\s*$", L2, M2, []),
    get_dict(subj, M2, Subj), get_dict(items, M2, ItemsS), get_dict(stop, M2, Stop),
    (   format(string(S1), "the ~w", [Type]), Subj == S1 -> true
    ;   Id \== none, Subj == Id -> true
    ;   Id \== none, format(string(S2), "the ~w ~w", [Type, Id]), Subj == S2
    ).

items_lines([I], Ind, Stop, [L]) :- !, format(string(L), "~w~w~w", [Ind, I, Stop]).
items_lines([I, J], Ind, Stop, [L|Ls]) :- !,
    format(string(L), "~w~w; or", [Ind, I]),
    items_lines([J], Ind, Stop, Ls).
items_lines([I|Is], Ind, Stop, [L|Ls]) :-
    format(string(L), "~w~w;", [Ind, I]),
    items_lines(Is, Ind, Stop, Ls).

		 /*******************************
		 *    CONDITIONS OF A SECTION   *
		 *******************************/

%!  le_sugar_sections(+Text0, -Text) is det.
%
%   In each `section <name> is:` block whose rules (two or more, each with a
%   label line `rule <id>:` or not) all start with the same condition lines,
%   those lines become the section's conditions. A block with a fact, or with
%   a rule that has no other condition, is left as it is.
le_sugar_sections(Text0, Text) :-
    split_string(Text0, "\n", "", Lines0),
    sections_lines(Lines0, Lines),
    atomic_list_concat(Lines, '\n', A),
    atom_string(A, Text).

sections_lines([], []).
sections_lines([L|Ls], Out) :-
    (   re_matchsub("^section (?<name>.+) is:\\s*$", L, M, [])
    ->  get_dict(name, M, Name),
        take_block(Ls, Block, Rest),
        (   sugar_section(Name, Block, New) -> true ; New = [L|Block] ),
        sections_lines(Rest, Out1),
        append(New, Out1, Out)
    ;   sections_lines(Ls, Out1),
        Out = [L|Out1]
    ).

%   The lines up to the next section marker, or a line that starts another
%   part of the document (scenario, query, a section of declarations).
take_block([], [], []).
take_block([L|Ls], Block, Rest) :-
    (   block_end(L) -> Block = [], Rest = [L|Ls]
    ;   Block = [L|B1], take_block(Ls, B1, Rest)
    ).

block_end(L) :- re_match("^(section |scenario |query |the [a-z ]+ (are|is):|the knowledge base )", L).

sugar_section(Name, Block, New) :-
    block_rules(Block, Pre, Rules),
    Rules = [_, _|_],
    maplist(rule_parts, Rules, Parts),
    Parts = [p(_, _, Conds1)|_],
    common_prefix(Parts, Conds1, Shared),
    Shared = [_|_],
    forall(member(p(_, _, Cs), Parts), ( length(Shared, N), length(Cs, NC), NC > N )),
    section_lines(Name, Shared, SecLines0),
    (   Pre = [P1|_], blank_or_comment(P1) -> append(SecLines1, [""], SecLines0), SecLines = SecLines1 ; SecLines = SecLines0 ),
    maplist(rule_without(Shared), Parts, RuleLines),
    append(RuleLines, RL),
    append([SecLines, Pre, RL], New).

%   Pre: blank and comment lines before the first rule; Rules: each a list of
%   lines, separated by blank lines, every rule with a body (`if`).
block_rules(Block, Pre, Rules) :-
    append(Pre, Body, Block),
    forall(member(L, Pre), blank_or_comment(L)),
    Body = [F|_], \+ blank_or_comment(F), !,
    split_rules(Body, Rules).

blank_or_comment(L) :- split_string(L, "", " \t", [S]), ( S == "" ; sub_string(S, 0, 1, _, "%") ).

split_rules([], []).
split_rules(Lines, [Rule|Rules]) :-
    take_rule_block(Lines, Rule, Rest),
    split_rules(Rest, Rules).

take_rule_block([L|Ls], [L|Rule], Rest) :-
    (   rule_end(L)
    ->  trailing_blanks(Ls, Blanks, Rest), Rule = Blanks
    ;   Ls == [] -> Rule = [], Rest = []
    ;   take_rule_block(Ls, Rule, Rest)
    ).

trailing_blanks([L|Ls], [L|Bs], Rest) :- blank_or_comment(L), !, trailing_blanks(Ls, Bs, Rest).
trailing_blanks(Ls, [], Ls).

%   p(HeadLines, Trailer, Conds): the lines up to and with the head, the blank
%   lines after the rule, and its conditions, each without its connective
%   (`if`, `and`) and without the final full stop. A condition that goes on
%   over several lines, or an `or` line, makes the rule unfit.
rule_parts(Rule, p(HeadLines, Trailer, Conds)) :-
    append(Lines, Trailer, Rule),
    forall(member(T, Trailer), blank_or_comment(T)),
    Lines = [_|_], last(Lines, Last), rule_end(Last), !,
    append(HeadLines, CondLines, Lines),
    CondLines = [C1|_],
    re_match("^\\s+if\\s", C1),
    \+ ( member(H, HeadLines), re_match("\\sif\\s*$|\\sif\\s", H) ),
    maplist(cond_text, CondLines, Conds).

cond_text(L, c(Ind, S)) :-
    re_matchsub("^(?<ind>\\s+)(?:if|and)\\s+(?<c>.*?)\\.?\\s*$", L, M, []),
    get_dict(ind, M, Ind), get_dict(c, M, S),
    \+ sub_string(S, _, _, 0, ":"),
    \+ sub_string(S, _, _, 0, "that").

common_prefix(Parts, Conds1, Shared) :-
    findall(N, ( nth1(N, Conds1, _),
                 length(P, N), append(P, _, Conds1),
                 forall(member(p(_, _, Cs), Parts), ( length(P2, N), append(P2, _, Cs), same_conds(P, P2) )) ),
            Ns),
    (   Ns == [] -> Shared = []
    ;   max_list(Ns, Max), length(Shared, Max), append(Shared, _, Conds1)
    ).

same_conds([], []).
same_conds([c(_, A)|As], [c(_, B)|Bs]) :- A == B, same_conds(As, Bs).

section_lines(Name, Shared, [L0|Ls]) :-
    format(string(L0), "section ~w applies where:", [Name]),
    Shared = [c(_, F)|Rest],
    format(string(L1), "    ~w", [F]),
    findall(L, ( member(c(_, C), Rest), format(string(L), "    and ~w", [C]) ), Ls0),
    append([L1|Ls0], [], Ls1),
    last_with_stop(Ls1, Ls2),
    append(Ls2, [""], Ls).

last_with_stop(Ls0, Ls) :-
    append(B, [L], Ls0), string_concat(L, ".", L1), append(B, [L1], Ls).

rule_without(Shared, p(HeadLines, Trailer, Conds), Lines) :-
    length(Shared, N), length(Drop, N), append(Drop, Keep, Conds),
    Keep = [c(Ind, F)|Rest],
    format(string(L1), "~wif ~w", [Ind, F]),
    findall(L, ( member(c(I, C), Rest), format(string(L), "~wand ~w", [I, C]) ), Ls0),
    last_with_stop([L1|Ls0], CLines),
    append([HeadLines, CLines, Trailer], Lines).
