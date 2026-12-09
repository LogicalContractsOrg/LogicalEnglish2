/** <module> Logical English Tokenizer
    
    This module provides predicates for converting Logical English source text
    into a list of tokens. It handles indentation, words, numbers, dates,
    quoted strings, and comments. It also provides a way to convert tokens
    back into a string.
*/

:- module(tokenizer,[tokenize/2, tokenize/4, tokenize_lang/2, tokenize_file/2, tokens_to_string/2]).

:- use_module(library(dcg/basics)).

% Number-locale state for the current tokenization run: the decimal separator
% and thousands separator codes (English: '.' and ','; Portuguese/Spanish/
% French/Italian: ',' and '.'). Set by tokenize/4; plain tokenize/2 uses the
% English/ISO defaults, so existing callers are unaffected.
:- thread_local current_num_seps/2.

num_seps(Dec, Thou) :-
    ( current_num_seps(D, T) -> Dec = D, Thou = T ; Dec = 0'., Thou = 0', ).

%!  tokenize_file(+File:atom, -Tokens:list) is det.
%
%   Reads the content of File and converts it into a list of tokens.
tokenize_file(File,Tokens) :-
    read_file_to_string(File, String, []),
    tokenize(String, Tokens).

%!  tokenize(+String:string, -Tokens:list) is det.
%
%   Converts a string into a list of Logical English tokens, using the
%   English/ISO number locale ('.' decimal point, ',' thousands separator).
tokenize(String, Tokens) :-
    tokenize(String, '.', ',', Tokens).

%!  tokenize(+String, +DecimalSep:atom, +ThousandsSep:atom, -Tokens) is det.
%
%   As tokenize/2 with an explicit number locale. In comma-decimal languages
%   (pt/es/fr/it: DecimalSep = ',', ThousandsSep = '.') a comma DIRECTLY
%   between digits is a decimal separator ("o custo é 1,5") — so list and
%   argument commas there should be followed by a space ("[1, 5]"). A '.'
%   thousands separator groups exactly three digits ("1.234.567"), never
%   clashing with the sentence-final full stop (which is not digit-digit).
tokenize(String, DecSep, ThouSep, Tokens) :-
    tokenize(String, DecSep, ThouSep, none, Tokens).

%!  tokenize(+String, +DecimalSep, +ThousandsSep, +Lang, -Tokens) is det.
%
%   As tokenize/4, for a program in language Lang: a word the language elides
%   (languages.csv, `elisions`: French "l'autre", "d'une", "qu'il") is read as
%   its full form followed by the next word ("le autre", "de une", "que il"),
%   and a contraction (`contractions`: "au", "du", "aux") as its two words
%   ("à le", "de le", "à les"), so that a template and a sentence match
%   whichever way each is written.
tokenize(String, DecSep, ThouSep, Lang, Tokens) :-
    tokenize_codes(String, DecSep, ThouSep, TokensH),
    (   Lang \== none
    ->  join_hyphen_keywords(TokensH, Lang, Tokens0)
    ;   Tokens0 = TokensH
    ),
    (   Lang \== none,
        catch(le_i18n:language_param(Lang, elisions, Elisions), _, fail),
        catch(le_i18n:language_param(Lang, contractions, Contractions), _, fail),
        ( Elisions \== [] ; Contractions \== [] )
    ->  (   catch(le_i18n:language_param(Lang, value_contractions, true), _, fail)
        ->  ValueShort = true
        ;   ValueShort = false
        ),
        elide(Tokens0, Elisions, Contractions-ValueShort, Tokens1)
    ;   Tokens1 = Tokens0
    ),
    (   Lang \== none,
        catch(le_i18n:language_param(Lang, clause_commas, ClauseWords), _, fail),
        ClauseWords \== []
    ->  drop_clause_commas(Tokens1, ClauseWords, Tokens2)
    ;   Tokens2 = Tokens1
    ),
    (   Lang \== none,
        catch(le_i18n:language_param(Lang, dotted_dates, true), _, fail)
    ->  dotted_dates(Tokens2, Tokens3)
    ;   Tokens3 = Tokens2
    ),
    (   Lang \== none,
        catch(le_i18n:language_param(Lang, sentence_capitals, true), _, fail)
    ->  sentence_capitals(Tokens3, Lang, start, Tokens)
    ;   Tokens = Tokens3
    ).

%!  join_hyphen_keywords(+Tokens0, +Lang, -Tokens) is det.
%
%   A keyword word written with a hyphen (Portuguese "torna-se",
%   "verifica-se", French "peut-il", German "Prolog-Ereignisse") is read as
%   three tokens: a word, the hyphen and a word. Where the three stand
%   together with no space and make a word of one of Lang's keywords, they
%   are that one word, so that the keyword is matched. Elsewhere a hyphen
%   stays apart ("x-1", "ICD-10").
join_hyphen_keywords([], _, []).
join_hyphen_keywords([T|Ts], Lang, Out) :-
    (   T = word(A, loc(S, E1)),
        Ts = [punctuation(-, loc(E1, E2)), word(B, loc(E2, E))|Rest],
        atomic_list_concat([A, '-', B], J),
        downcase_atom(J, Jl),
        catch(le_i18n:keyword_hyphen_word(Lang, Jl), _, fail)
    ->  join_hyphen_keywords([word(J, loc(S, E))|Rest], Lang, Out)
    ;   Out = [T|Out1],
        join_hyphen_keywords(Ts, Lang, Out1)
    ).

%!  dotted_dates(+Tokens0, -Tokens) is det.
%
%   A date written day.month.year ("02.03.2026", languages.csv:
%   `dotted_dates`) is the date 2026-03-02. The tokenizer reads it as three
%   numbers with two points between them and no space; here they become the
%   date, when the day and the month can be one.
dotted_dates([number(D, loc(S, E1)), P1, number(M, loc(E2, E3)), P2, number(Y, loc(E4, E))|Ts], [date(date(Y, M, D), loc(S, E))|Out]) :-
    point_token(P1, E1, E2), point_token(P2, E3, E4),
    integer(D), D >= 1, D =< 31,
    integer(M), M >= 1, M =< 12,
    integer(Y), Y >= 1000, Y =< 9999, !,
    dotted_dates(Ts, Out).
dotted_dates([T|Ts], [T|Out]) :- dotted_dates(Ts, Out).
dotted_dates([], []).

point_token(punctuation('.', loc(S, E)), S, E).
point_token(punct('.', loc(S, E)), S, E).

%!  sentence_capitals(+Tokens0, +Lang, +Where, -Tokens) is det.
%
%   In a language that writes the first word of a sentence with a capital
%   (languages.csv, `sentence_capitals`: German), the first word of a line
%   that is the first word of a keyword with a capital ("Die Vorlagen sind:",
%   "Die Wissensbasis", "Für alle Fälle") is read as that keyword's word. A
%   word that is a keyword's first word as it is written ("Szenario") stays.
sentence_capitals([], _, _, []).
sentence_capitals([T|Ts], Lang, Where, [T1|Out]) :-
    (   Where == start, T = word(W, Loc),
        downcase_atom(W, Wl), Wl \== W,
        \+ le_i18n:keyword_first_word(Lang, W),
        le_i18n:keyword_first_word(Lang, Wl)
    ->  T1 = word(Wl, Loc)
    ;   T1 = T
    ),
    (   ( T = indent(_, _) ; T = line_comment(_, _) ; T = multi_comment(_, _) )
    ->  Next = start
    ;   Next = inside
    ),
    sentence_capitals(Ts, Lang, Next, Out).

%!  drop_clause_commas(+Tokens0, +Words, -Tokens) is det.
%
%   A language that writes a comma between clauses (languages.csv,
%   `clause_commas`: German ", wenn", ", dass", ", und") writes it before
%   one of Words (each a word, or a few words: "in denen"). That comma
%   separates two sentences of a rule and is part of neither, so it is left
%   out. An indentation or a comment may stand between
%   the comma and the word. A comma before another word stays: it separates
%   the items of a list or the templates of a section.
%   An entry that ends with a comma ("es sei denn,") is the other way round:
%   the comma AFTER those words is left out ("es sei denn, der Empfänger
%   weist die Erklärung zurück").
drop_clause_commas([], _, []).
drop_clause_commas([T|Ts], Words, Out) :-
    (   comma_token(T),
        member(Phrase, Words),
        \+ sub_atom(Phrase, _, 1, 0, ','),
        atomic_list_concat(PhraseWords, ' ', Phrase),
        next_words(PhraseWords, Ts)
    ->  Out = Out1,
        drop_clause_commas(Ts, Words, Out1)
    ;   T = word(_, _),
        member(Phrase0, Words),
        atom_concat(Phrase, ',', Phrase0),
        atomic_list_concat(PhraseWords, ' ', Phrase),
        phrase_then_comma(PhraseWords, [T|Ts], PhraseTokens, Rest)
    ->  append(PhraseTokens, Out1, Out),
        drop_clause_commas(Rest, Words, Out1)
    ;   Out = [T|Out1],
        drop_clause_commas(Ts, Words, Out1)
    ).

%   Tokens begin with the words of a phrase and then a comma: PhraseTokens are
%   the words, and Rest is what follows the comma.
phrase_then_comma([], [C|Rest], [], Rest) :- comma_token(C).
phrase_then_comma([P|Ps], [word(W, L)|Ts], [word(W, L)|PTs], Rest) :-
    downcase_atom(W, Wl), downcase_atom(P, Wl),
    phrase_then_comma(Ps, Ts, PTs, Rest).

comma_token(punctuation(',', _)).
comma_token(punct(',', _)).

%   The tokens begin with these words (an entry of `clause_commas` is one
%   word or more: "wenn", "in denen"), whatever their capitals.
next_words([], _).
next_words([P|Ps], Ts0) :-
    skip_layout(Ts0, [word(W, _)|Ts]),
    downcase_atom(W, Wl), downcase_atom(P, Wl),
    next_words(Ps, Ts).

skip_layout([T|Ts], Rest) :-
    ( T = indent(_, _) ; T = line_comment(_, _) ; T = multi_comment(_, _) ), !,
    skip_layout(Ts, Rest).
skip_layout(Ts, Ts).

tokenize_codes(String, DecSep, ThouSep, Tokens) :-
    atom_codes(DecSep, [DecCode]),
    atom_codes(ThouSep, [ThouCode]),
    string_codes(String, Codes),
    setup_call_cleanup(
        ( retractall(current_num_seps(_, _)),
          assertz(current_num_seps(DecCode, ThouCode)) ),
        %  the first tokenization is the one: the alternatives the grammar
        %  leaves open held every code of the text alive (a French program
        %  of 85,000 lines ran out of stack while it was being parsed)
        once(phrase(tokens(0, 1, Tokens0), Codes)),
        retractall(current_num_seps(_, _))
    ),
    negative_numbers(Tokens0, none, Tokens).

%!  negative_numbers(+Tokens0, +Previous, -Tokens) is det.
%
%   A minus sign directly followed by a number ("-5", "-2.5") is a negative
%   number when the sign is not glued to a preceding word or number: after
%   the start of a line, a space, an operator or an opening bracket ("has
%   -5 degrees", ">= -2", "[-1, 2]"), but not in "ICD-10", "3-5" or "x-1".
%   Binary subtraction is written with spaces ("the amount - 5"), which this
%   leaves alone because the sign is not attached to the number.
negative_numbers([], _, []).
negative_numbers([T|Rest0], Prev, [T1|Out]) :-
    (   T = punctuation(-, loc(S, E)),
        Rest0 = [number(N, loc(E, E2))|Rest1],
        unary_minus_position(Prev, S)
    ->  M is -N, T1 = number(M, loc(S, E2)), Rest = Rest1
    ;   T1 = T, Rest = Rest0
    ),
    negative_numbers(Rest, T1, Out).

unary_minus_position(none, _) :- !.
unary_minus_position(indent(_, _), _) :- !.
unary_minus_position(punctuation(P, _), _) :- !, \+ memberchk(P, [')', ']']).
unary_minus_position(Prev, S) :-
    arg(2, Prev, loc(_, PrevEnd)),
    PrevEnd < S.

%!  tokenize_lang(+String, -Tokens) is det.
%
%   Tokenizes with the number locale and the elisions of the ACTIVE language
%   (le_i18n).
tokenize_lang(String, Tokens) :-
    (   catch(le_i18n:le_active_language(Lang), _, fail),
        catch(le_i18n:language_param(Lang, decimal_sep, Dec), _, fail),
        catch(le_i18n:language_param(Lang, thousands_sep, Thou), _, fail),
        Dec \== '', Thou \== ''
    ->  tokenize(String, Dec, Thou, Lang, Tokens)
    ;   tokenize(String, Tokens)
    ).

%!  elide(+Tokens0, +Elisions, +Contractions, -Tokens) is det.
%
%   Elisions: Short-Full pairs (l-le, d-de, qu-que), the short form without
%   its apostrophe; a word "l'autre" becomes le and autre, a word "d'" before
%   a template's `*` becomes de. Contractions: Short-Words pairs (au-[à,le]).
%   A capital stays on the first word ("L'autre" → Le autre). The split
%   tokens share the original's place in the text.
%   One clause for every token, the word's case a branch of it: a word also
%   matched a second clause for any token, which left a choice point per
%   word, kept every frame alive, and ran a French program of 85,000 lines
%   (the income-tax twin of openfisca-france) out of stack.
elide([], _, _, []).
elide([T|Ts], Els, Cons, Out) :-
    (   T = word(_, _)
    ->  elide_word(T, Ts, Els, Cons, Out)
    ;   Out = [T|Out1],
        elide(Ts, Els, Cons, Out1)
    ).

elide_word(word(W, loc(S, E)), Ts, Els, Cons0, Out) :-
    ( Cons0 = Cons-ValueShort -> true ; Cons = Cons0, ValueShort = false ),
    atom_codes(W, Cs),
    downcase_atom(W, Wl),
    (   memberchk(Wl-[F0|Rest0], Cons)                  % au, du, s'il: whole words first
    ->  same_case(W, F0, F), M is min(E, S + 1),
        %  Before a number or a date the short form is only its first word:
        %  "am 2021-10-09" is "an 2021-10-09", so that the value of the
        %  template "an *einem Datum*" is the date, not "dem 2021-10-09".
        %  (languages.csv, `value_contractions`)
        %  Before the place of a template, the article goes into the
        %  place: "am *Datum*" is "an *dem Datum*", the template "an *einem
        %  Datum*" whose place an answer writes "an dem Datum" or "am …".
        (   ValueShort == true, Rest0 = [_|_],
            Ts = [Star|Ts1], Star = punctuation(*, loc(_, SE))
        ->  findall(word(X, loc(SE, SE)), member(X, Rest0), ATs),
            append([word(F, loc(S, M)), Star|ATs], Out1, Out),
            elide(Ts1, Els, Cons0, Out1)
        ;   (   ValueShort == true, Ts = [Next|_], number_or_date_token(Next)
            ->  Rest = []
            ;   Rest = Rest0
            ),
            findall(word(X, loc(M, E)), member(X, Rest), RTs),
            append([word(F, loc(S, M))|RTs], Out1, Out),
            elide(Ts, Els, Cons0, Out1)
        )
    ;   append(PCs, [39|RCs], Cs), PCs \== [],
        atom_codes(P0, PCs), downcase_atom(P0, P), memberchk(P-Full0, Els)
    ->  same_case(P0, Full0, Full), length(PCs, PL), M is S + PL + 1,
        %  The full form may be a contraction (Italian "dell'anno": dell'
        %  is dello, which is "di lo").
        full_form_tokens(Full, S, M, Cons, FullTs),
        (   RCs == []
        ->  append(FullTs, Out1, Out),
            elide(Ts, Els, Cons0, Out1)
        ;   %  The word left after the elision may be a contraction itself
            %  ("jusqu'au" is "jusque à le"): it is read as any other word.
            atom_codes(R, RCs), append(FullTs, Out1, Out),
            elide_word(word(R, loc(M, E)), Ts, Els, Cons0, Out1)
        )
    ;   Out = [word(W, loc(S, E))|Out1],
        elide(Ts, Els, Cons0, Out1)
    ).

%   The tokens of the full form of an elision, which share its place in the
%   text: the full form, or its words when it is a contraction.
full_form_tokens(Full, S, E, Cons, Ts) :-
    downcase_atom(Full, Fl),
    (   memberchk(Fl-[F0|Rest], Cons)
    ->  same_case(Full, F0, F), M is min(E, S + 1),
        findall(word(X, loc(M, E)), member(X, Rest), RTs),
        Ts = [word(F, loc(S, M))|RTs]
    ;   Ts = [word(Full, loc(S, E))]
    ).

number_or_date_token(number(_, _)).
number_or_date_token(date(_, _)).

%   Full, with a capital when Short had one.
same_case(Short, Full0, Full) :-
    (   sub_atom(Short, 0, 1, _, C), upcase_atom(C, C), \+ downcase_atom(C, C)
    ->  sub_atom(Full0, 0, 1, _, F), sub_atom(Full0, 1, _, 0, Rest),
        upcase_atom(F, FU), atom_concat(FU, Rest, Full)
    ;   Full = Full0
    ).

%!  tokens_to_string(+Tokens:list, -String:string) is det.
%
%   Converts a list of tokens back into a string representation,
%   preserving relative spacing and indentation.
tokens_to_string([],"") :- !.
tokens_to_string([T|Ts],String) :-
    ( arg(2, T, loc(Start, _)) -> true ; Start = 0 ),
    tokens_to_string_([T|Ts],Start,none,Strings),
    atomic_list_concat(Strings,String).

%!  leading_zeros_width(+N, +Begin, +End, -Width) is semidet.
%
%   The number N was written in the span Begin-End with leading zeros (`01`,
%   `007`): Width is the number of digits written. A span that is as long as
%   N written with thousands separators (`1,000`) is not.
leading_zeros_width(N, Begin, End, Width) :-
    integer(N), N >= 0, integer(Begin), integer(End),
    Width is End - Begin,
    format(atom(A), '~d', [N]),
    atom_length(A, L),
    Width > L,
    Width =\= L + (L - 1) // 3.

% tokens_to_string_(Tokens,EndPositionOfPrevious,KindOfPrevious,Strings)
tokens_to_string_([],_,_,[]).
tokens_to_string_([T|Tokens],LastEnd,Prev,[S|Strings]) :-
    ( arg(2,T,loc(Begin,NewEnd)) ->
        Gap is Begin-LastEnd,
        %  Two words with no gap are the two words of one short form ("im"
        %  read as "in dem", "au" as "à le"): they are written apart.
        (   Gap > 0 -> Advance = " "
        ;   T = word(_, _), Prev == word -> Advance = " "
        ;   Advance = ""
        ),
        (   T=indent(_,_) -> S_ = "", Advance_ = Advance
            ; T=line_comment(_,_) -> S_ = "", Advance_ = Advance
            ; T=multi_comment(_,_) -> S_ = "", Advance_ = Advance
            ; T=quoteString(X,_) -> format(string(S_),"'~a'",[X]), Advance_ = Advance
            ; T=doubleQuoteString(X,_) -> format(string(S_),'"~a"',[X]), Advance_ = Advance
            ; T=var(Words,_) -> 
                atomic_list_concat(Words, ' ', WordsStr),
                format(string(S_), "*~w*", [WordsStr]),
                Advance_ = Advance
            ; arg(1,T,X) -> 
                ( X = date(Y,M,D) -> format(string(S_), "~w-~|~`0t~w~2+-~|~`0t~w~2+", [Y,M,D])
                  % a number written with leading zeros keeps them: the `01`
                  % of the claim reference SYN-01-C1 (see le_grammar's
                  % name_part_word/2)
                ; leading_zeros_width(X, Begin, NewEnd, Len)
                  -> format(string(S_), '~|~`0t~d~*+', [X, Len])
                ; (atom(X); string(X); number(X)) -> S_=X
                ; term_string(X, S_)
                ),
                Advance_ = Advance
            ; S_ = "", Advance_ = ""
        ),
        atomic_list_concat([Advance_,S_],S),
        ( T = word(_, _) -> Kind = word ; Kind = other ),
        tokens_to_string_(Tokens,NewEnd,Kind,Strings)
    ;   % Fallback for tokens without location info
        ( arg(1,T,X) -> S_ = X ; S_ = "" ),
        ( Strings == [] -> S = S_ ; atomic_list_concat([' ', S_], S) ),
        tokens_to_string_(Tokens, LastEnd, Prev, Strings)
    ).


% --- The Main DCG Loop ---

tokens(_, _, []) --> [].

% 1. Handle Newlines: Reset LineStart flag
% Support Windows (\r\n), Unix (\n), and old Mac (\r) line endings
tokens(Idx, _, Ts) -->
    "\r\n", !,
    { NewIdx is Idx + 2 },
    tokens(NewIdx, 1, Ts).
tokens(Idx, _, Ts) -->
    "\n", !,
    { NewIdx is Idx + 1 },
    tokens(NewIdx, 1, Ts).
tokens(Idx, _, Ts) -->
    "\r", !,
    { NewIdx is Idx + 1 },
    tokens(NewIdx, 1, Ts).

% 2. Indent: Triggered only at LineStart
tokens(Idx, 1, [indent(VW, loc(Idx, End))|Ts]) -->
    white_prefix(VW, CC),
    { End is Idx + CC },
    tokens(End, 0, Ts).

% 3. SKIP WHITESPACE (Space/Tab)
tokens(Idx, 0, Ts) -->
    [C], { code_type(C, white) }, !,
    { NewIdx is Idx + 1 },
    tokens(NewIdx, 0, Ts).

% 4. Identify specific tokens (Comments, Dates, Words, Numbers)
% Because we skipped whitespace in step 3, we are now looking exactly at the start of a token.
tokens(Idx, 0, [T|Ts]) -->
    token_match(Idx, T, NextIdx), !,
    tokens(NextIdx, 0, Ts).

% 5. FALLBACK: Any other character as punctuation
tokens(Idx, 0, [punctuation(A, loc(Idx, End))|Ts]) -->
    [C], !,
    { atom_codes(A, [C]), End is Idx + 1 },
    tokens(End, 0, Ts).

% --- Token Definitions (Priority Order) ---

% Multi-character Punctuation
token_match(Idx, punctuation(A, loc(Idx, End)), End) -->
    ">=", !, { A = '>=', End is Idx + 2 }.
token_match(Idx, punctuation(A, loc(Idx, End)), End) -->
    "<=", !, { A = '<=', End is Idx + 2 }.
token_match(Idx, punctuation(A, loc(Idx, End)), End) -->
    "=<", !, { A = '=<', End is Idx + 2 }.
token_match(Idx, punctuation(A, loc(Idx, End)), End) -->
    "==", !, { A = '==', End is Idx + 2 }.
token_match(Idx, punctuation(A, loc(Idx, End)), End) -->
    "!=", !, { A = '!=', End is Idx + 2 }.

% Multi-line Comment: /* ... */
token_match(Idx, multi_comment(Content, loc(Idx, End)), End) -->
    "/*", !,
    string_until_ending("*/", Codes),
    % "*/",
    { string_codes(Content, Codes),
      length(Codes, L),
      End is Idx + L + 4 }.

% Single-line Comment: % ...
token_match(Idx, line_comment(Content, loc(Idx, End)), End) -->
    "%", !,
    string_until_newline(Codes),
    { string_codes(Content, Codes),
      length(Codes, L),
      End is Idx + L + 1 }.

% Date: YYYY-MM-DD
token_match(Idx, date(date(Y, M, D), loc(Idx, End)), End) -->
    digits_strict(Yc), "-", digits_strict(Mc), "-", digits_strict(Dc), !,
    { number_codes(Y, Yc), number_codes(M, Mc), number_codes(D, Dc),
      length(Yc, Ly), length(Mc, Lm), length(Dc, Ld),
      End is Idx + Ly + Lm + Ld + 2 }.

% Quoted String: "..."
% A quotation mark inside the string is written \" and does not end it (a
% passage that quotes a field, confer "the field \"Occasion: Christmas\""):
% the string has the mark itself. Before, the string ended at the backslash,
% the rest of the passage became words and punctuation, and a colon in it
% ended a rule's label: the rule was lost without an error.
token_match(Idx, doubleQuoteString(S, loc(Idx, End)), End) -->
    "\"", !,
    string_until_double_quote(Codes, L),
    { string_codes(S, Codes),
      End is Idx + L + 2 }.

% Quoted String: '...'
% Not a possessive (`*a provider*'s licence`: an apostrophe after an
% argument place, then `s` and a space or punctuation), and never across a
% line: two possessives in a templates section were read as ONE quoted string
% from the first apostrophe to the second, lines apart, and every template
% between them was lost without an error (25 sentences of one program then
% had no template). The apostrophe is then punctuation, as before.
token_match(Idx, quoteString(S, loc(Idx, End)), End) -->
    "'", \+ possessive_s,
    string_until_quote_on_line(Codes), !,
    { string_codes(S, Codes),
      length(Codes, L),
      End is Idx + L + 2 }.



% Number
% Accepts an optional integer part with thousands separators (e.g. 10,000,000),
% which are stripped from the numeric value but counted towards the token length.
token_match(Idx, number(N, loc(Idx, End)), End) -->
    digits_strict(Lead),
    thousands_groups(GroupCodes, SepCount),
    { append(Lead, GroupCodes, IntCodes) },
    { num_seps(DecCode, _) },
    (   decimal_part(DecCode, Fraction) ->
        { append(IntCodes, [0'.|Fraction], AllCodes),
          number_codes(N, AllCodes),
          length(IntCodes, IL), length(Fraction, FL),
          End is Idx + IL + SepCount + 1 + FL }
        ;
        { number_codes(N, IntCodes),
          length(IntCodes, IL),
          End is Idx + IL + SepCount }
    ).


% Word
token_match(Idx, word(A, loc(Idx, End)), End) -->
    [C], { code_type(C, alpha) }, !,
    word_remainder(Rest),
    { atom_codes(A, [C|Rest]),
      length([C|Rest], L),
      End is Idx + L }.

%   Up to the closing apostrophe on the same line; fails at a line's end.
string_until_quote_on_line([]) --> "'", !.
string_until_quote_on_line([C|Cs]) --> [C], { C \== 0'\n, C \== 0'\r }, string_until_quote_on_line(Cs).

possessive_s, [0's, C] --> [0's, C], { \+ code_type(C, alnum) }.
possessive_s, [0's] --> [0's], eos_peek.

eos_peek([], []).

% decimal_part(+DecCode, -Fraction): the decimal separator directly followed
% by digits.
decimal_part(DecCode, Fraction) -->
    [DecCode],
    digits_strict(Fraction).

% --- Helpers ---

% Match characters, consuming the delimiter
%   The codes of a double-quoted string up to its closing mark, \" read as a
%   mark; L is the number of codes in the program's text (with the backslashes).
string_until_double_quote([], 0) --> "\"", !.
string_until_double_quote([0'"|Cs], L) --> "\\\"", !, string_until_double_quote(Cs, L0), { L is L0 + 2 }.
string_until_double_quote([C|Cs], L) --> [C], string_until_double_quote(Cs, L0), { L is L0 + 1 }.

string_until_ending(Delimiter, []) --> Delimiter, !.
string_until_ending(Delimiter, [C|Cs]) --> [C], string_until_ending(Delimiter, Cs).

string_until_newline([]) --> peek_newline, !.
string_until_newline([]) --> eos, !.
string_until_newline([C|Cs]) --> [C], string_until_newline(Cs).

% Lookahead for newline without consuming
peek_newline, [10] --> [10], !.
peek_newline, [13] --> [13], !.

digits_strict([C|Cs]) --> [C], { code_type(C, digit) }, !, digits_maybe(Cs).
digits_maybe([C|Cs])  --> [C], { code_type(C, digit) }, !, digits_maybe(Cs).
digits_maybe([])      --> [].

% Thousands separators: zero or more groups of a comma followed by exactly
% three digits (e.g. ",000"). A group only matches when those three digits are
% NOT immediately followed by another digit, so e.g. "1,2345" stays as the
% number 1 followed by a comma, never an invalid grouping. The collected codes
% exclude the commas; SepCount counts the commas consumed.
thousands_groups(Codes, Count) -->
    thousand_group(Group), !,
    thousands_groups(Rest, Count0),
    { append(Group, Rest, Codes), Count is Count0 + 1 }.
thousands_groups([], 0) --> [].

thousand_group([D1,D2,D3]) -->
    { num_seps(_, ThouCode) },
    [ThouCode], digit_code(D1), digit_code(D2), digit_code(D3),
    not_followed_by_digit.

digit_code(C) --> [C], { code_type(C, digit) }.

% Lookahead: succeeds (without consuming) at end of input or when the next
% character is not a digit. The pushback re-publishes the peeked character.
not_followed_by_digit, [C] --> [C], { \+ code_type(C, digit) }, !.
not_followed_by_digit --> eos.

white_prefix(VW, CC) --> [C], { code_type(C, white), C \== 10, C \== 13 }, !, 
    { ( C == 9 -> VInc = 8; VInc = 1), CInc = 1 },
    white_prefix(VW1, CC1), { VW is VW1 + VInc, CC is CC1 + CInc }.
white_prefix(0, 0) --> [].

%!  word_char(+Code) is semidet.
%
%   A character that continues a word. `csym` is the answer — letters, digits
%   and the underscore — and on a server with a UTF-8 locale it is the whole
%   answer.
%
%   `alnum` is here for the ones where it is not. code_type/2 classifies
%   `csym` through the C library's LC_CTYPE, and two builds do not have a
%   useful one: a server started under LANG=C (le_i18n:ensure_utf8_ctype
%   warns about it) and the WebAssembly build, whose C library has no locales
%   at all. In both, 'ã' is not `csym`, so "são" tokenized as "s", "ã", "o"
%   and a perfectly well formed Portuguese program came back malformed.
%   `alnum` and `alpha` are classified from SWI-Prolog's own Unicode tables
%   instead, and are right everywhere.
%
%   This widens nothing where the locale works: alnum is csym without the
%   underscore, so the second clause can only add characters the first one
%   should have matched and did not.
word_char(C) :- code_type(C, csym), !.
word_char(C) :- code_type(C, alnum).

word_remainder([C|Cs]) --> [C], { word_char(C) }, !, word_remainder(Cs).
% An apostrophe directly after a letter belongs to the word: a possessive or a
% contraction ("employers'", "don't"), or a French or Italian elision ("l'autre",
% "d'une", split by elide/3). It never opens a string constant: a string opens
% at a quote that starts a token ("the name is 'Bob'"). At most one apostrophe
% per word, so a second quote stays available to close a string. The
% typographic apostrophe (U+2019) is read as the plain one. (Code 39 = '.)
word_remainder([39|Cs]) -->
    ( [39] ; [8217] ), !,
    word_remainder_no_quote(Cs).
word_remainder([])     --> [].

% Like word_remainder, but never absorbs a further apostrophe: this caps a word at
% a single apostrophe, keeping a second quote available to delimit a string.
word_remainder_no_quote([C|Cs]) --> [C], { word_char(C) }, !, word_remainder_no_quote(Cs).
word_remainder_no_quote([])     --> [].

% Lookahead: unify Rest with the remaining input without consuming anything.
peek_rest(Rest, Rest, Rest).

% True if a single quote occurs in Codes before the end of the current line.
quote_before_eol([39|_]) :- !.
quote_before_eol([10|_]) :- !, fail.
quote_before_eol([13|_]) :- !, fail.
quote_before_eol([_|Cs]) :- quote_before_eol(Cs).

spaces(N) --> {nonvar(N), N>0, N1 is N-1}, " ", !, spaces(N1).
spaces(N) --> {var(N)}, " ", !, spaces(N1), { N is N1 + 1 }.
spaces(0) --> "".

spaces(N,Spaces) :-
    spaces(N,Spaces_,[]),
    atom_codes(Spaces,Spaces_).
