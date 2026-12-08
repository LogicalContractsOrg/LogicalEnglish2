% Multilingual (Portuguese pilot) regression tests: language detection from the
% opener statement, locale-aware number tokenization (O-3 option B), keyword
% lexicon lookups, localized diagnostics, and localized number rendering.
:- use_module('../le_kbs').
:- use_module('../le_i18n').
:- use_module('../tokenizer').
:- use_module('../le_lps').
:- use_module('../le_api').

:- begin_tests(multilingual_pt).

test(detect_en) :-
    tokenizer:tokenize("the target language is: prolog.", Ts),
    le_i18n:detect_language_tokens(Ts, en).

test(detect_pt) :-
    tokenizer:tokenize("a linguagem alvo é: prolog.", Ts),
    le_i18n:detect_language_tokens(Ts, pt).

test(detect_none_fails, [fail]) :-
    tokenizer:tokenize("o tempo está bom.", Ts),
    le_i18n:detect_language_tokens(Ts, _).

test(pt_decimal_comma) :-
    tokenizer:tokenize("o custo é 1,5", ',', '.', Ts),
    memberchk(number(1.5, _), Ts).

test(pt_thousands_dot) :-
    tokenizer:tokenize("o total é 1.234.567", ',', '.', Ts),
    memberchk(number(1234567, _), Ts).

test(pt_list_commas_survive) :-
    tokenizer:tokenize("[1, 5]", ',', '.', Ts),
    memberchk(number(1, _), Ts),
    memberchk(number(5, _), Ts),
    memberchk(punctuation(',', _), Ts).

test(en_decimal_point_unchanged) :-
    tokenizer:tokenize("pi is 3.14 and big is 10,000,000", Ts),
    memberchk(number(3.14, _), Ts),
    memberchk(number(10000000, _), Ts).

test(pt_keywords) :-
    le_i18n:with_le_language(pt, (
        le_i18n:kw_synonym_words(if, [se]),
        le_i18n:kw_synonym_words(forall, [para, todos, os, casos, em, que]),
        le_i18n:class_member(article, uma),
        le_i18n:class_member(article, 'Uma'),
        le_i18n:class_member(meta_marker, que),
        \+ le_i18n:class_member(article, the)
    )).

test(en_fallback_when_language_unset) :-
    le_i18n:kw_synonym_words(if, [if]),
    le_i18n:class_member(article, an).

test(pt_message_catalog) :-
    le_i18n:with_le_language(pt,
        le_i18n:le_msg(missing_template_desc, [name-'x voa'], Msg)),
    Msg == 'Falta um modelo para \'x voa\''.

test(msg_en_fallback_for_empty_cell) :-
    le_i18n:with_le_language(pt,
        le_i18n:le_msg(parsing_failed_desc, [], Msg)),
    atom(Msg).

test(pt_system_templates_active) :-
    le_i18n:with_le_language(pt,
        ( le_system_templates:le_system_template(dict([le_gt, _, _], _, WV)),
          include(atom, WV, Words),
          Words == [é, superior, a] )).

test(pt_program_loads_and_records_language) :-
    le_kbs:load_text("a linguagem alvo é: prolog.\n\nos modelos são:\n*uma pessoa* voa.\n\na base de conhecimento voo inclui:\nfred voa.\n\nconsulta um é:\nqual pessoa voa.\n", M),
    M:le_lang(pt).

test(pt_number_rendering) :-
    le_i18n:with_le_language(pt, le_kbs:token_to_atom(number(1.5, loc(0,0)), A)),
    A == '1,5'.

test(en_number_rendering_unchanged) :-
    % Reset the thread flag (an earlier test's load_text left it at pt).
    le_i18n:set_le_language(default),
    le_kbs:token_to_atom(number(1.5, loc(0,0)), A),
    A == '1.5'.

:- end_tests(multilingual_pt).

% --- Phase 5 languages (es/fr/it): detection + lexicon spot checks -----------
:- begin_tests(multilingual_es_fr_it).

test(detect_es) :-
    tokenizer:tokenize("el lenguaje objetivo es: prolog.", Ts),
    le_i18n:detect_language_tokens(Ts, es).

test(detect_fr) :-
    tokenizer:tokenize("la langue cible est: prolog.", Ts),
    le_i18n:detect_language_tokens(Ts, fr).

test(detect_it) :-
    tokenizer:tokenize("il linguaggio obiettivo è: prolog.", Ts),
    le_i18n:detect_language_tokens(Ts, it).

test(es_keywords) :-
    le_i18n:with_le_language(es, (
        le_i18n:kw_synonym_words(if, [si]),
        le_i18n:class_member(article, una),
        le_i18n:kw_synonym_words(forall, [para, todos, los, casos, en, que])
    )).

test(fr_keywords) :-
    le_i18n:with_le_language(fr, (
        le_i18n:kw_synonym_words(if, [si]),
        le_i18n:class_member(article, une),
        le_i18n:kw_synonym_words(not_the_case, [il, est, faux, que])
    )).

test(it_keywords) :-
    le_i18n:with_le_language(it, (
        le_i18n:kw_synonym_words(if, [se]),
        le_i18n:class_member(article, una),
        le_i18n:kw_synonym_words(forall, [per, tutti, i, casi, in, cui])
    )).

test(es_system_template, [nondet]) :-
    le_i18n:with_le_language(es,
        ( le_system_templates:le_system_template(dict([le_gt, _, _], _, WV)),
          include(atom, WV, Words),
          Words == [es, superior, a] )).

test(language_flag_reset_after_suite) :-
    le_i18n:set_le_language(default).

:- end_tests(multilingual_es_fr_it).

% --- Five gaps found while writing the LPS examples in pt/es/fr/it (2026-12-08) --
:- begin_tests(multilingual_gaps).

words_of(Lang, S, Ws) :-
    tokenizer:tokenize(S, ',', '.', Lang, Ts),
    findall(W, member(word(W, _), Ts), Ws).

%   A keyword word with a hyphen is one word ("torna-se"); a hyphen elsewhere
%   stays apart.
test(pt_hyphen_keyword) :-
    words_of(pt, "um número torna-se número + quantia", Ws),
    Ws == [um, número, 'torna-se', número, quantia],
    tokenizer:tokenize("x-1 ICD-10", ',', '.', pt, Ts),
    memberchk(punctuation(-, _), Ts).

test(de_hyphen_keyword) :-
    words_of(de, "die Prolog-Ereignisse sind", Ws),
    Ws == [die, 'Prolog-Ereignisse', sind].

%   Portugal's "num" is "em um"; "até ao segundo momento" names a time.
test(pt_num_and_ate_ao, [nondet]) :-
    words_of(pt, "num primeiro momento", Ws),
    Ws == [em, um, primeiro, momento],
    tokenizer:tokenize("ao segundo momento", ',', '.', pt, Ts0),
    exclude([T]>>(T = indent(_, _)), Ts0, Ts),
    le_i18n:with_le_language(pt, le_lps:time_term(Ts, [], VM, T)),
    VM = [Name-V], Name == 'segundo momento', V == T.

test(es_primer_tercer) :-
    le_i18n:with_le_language(es, (
        le_i18n:class_member(qualifier, primer),
        le_i18n:class_member(qualifier, tercer) )).

%   The word left after an elision may be a contraction: jusqu'au.
test(fr_jusquau) :-
    words_of(fr, "jusqu'au moment", Ws),
    Ws == [jusque, à, le, moment].

%   Italian contractions, also after an elision; written back short.
test(it_contractions) :-
    words_of(it, "nel Regno Unito dell'anno agli amici", Ws),
    Ws == [in, il, 'Regno', 'Unito', di, lo, anno, a, gli, amici],
    le_writer:elide_text(it, "in il Regno Unito di lo anno a gli amici di la casa", T),
    T == "nel Regno Unito dell'anno agli amici della casa".

test(fr_writer_unchanged) :-
    le_writer:elide_text(fr, "à le autre à le marché si il", T),
    T == "à l'autre au marché s'il".

%   A scenario fact that matches no template, only the built-in "è", is
%   reported.
test(it_unmatched_fact_reported, [nondet]) :-
    le_kbs:load_text("il linguaggio obiettivo è: prolog.\n\ni modelli sono:\n*una persona* è nata in *un luogo*.\n\nla base di conoscenza k include:\n\nuna persona è nata in Italia se la persona è nata in Roma.\n\nscenario uno è:\n    Dora è nata all'Aquila.\n    Eva è nata nel Lazio.\n", M),
    once(M:le_issue(_, missing_template, D, _, _, _)),
    sub_atom(D, _, _, _, 'Dora'),
    M:scenario(uno, Terms),
    memberchk(fact_with_source(è_nata_in('Eva', 'il Lazio'), _, _), Terms).

%   "nor that" and the name of a number in the program's language.
test(it_nor_that_and_type_name) :-
    le_i18n:with_le_language(it, (
        le_api:append_nor_phrase("non è il caso che b", "non è il caso che a", O),
        le_writer:writer_word(type_number, N) )),
    O == "non è il caso che a, né che b",
    N == numero.

test(reset_language) :-
    le_i18n:set_le_language(default).

:- end_tests(multilingual_gaps).

% --- Gaps found by the authors of the tutorials and references (2026-12-08) --
:- begin_tests(multilingual_gaps_references).

:- use_module('../le_background').

%   The program Text passes all its own tests, and there is at least one.
ml_passes(Text) :-
    tmp_file_stream(text, File0, S0), close(S0),
    atom_concat(File0, '.le', File),
    setup_call_cleanup(
        ( open(File, write, S, [encoding(utf8)]), write(S, Text), close(S) ),
        le_kbs:runTestsFor(File, test_file(_, Results)),
        ( catch(delete_file(File), _, true), catch(delete_file(File0), _, true),
          le_i18n:set_le_language(default) )),
    Results \== [],
    forall(member(R, Results), R = pass(_, _)).

%   The literals of an explanation of query Q in scenario S of Text.
ml_literals(Text, Q, S, Lits) :-
    le_api:handle_explain(_{document: Text, theQuery: Q, scenario: S}, R),
    le_i18n:set_le_language(default),
    get_dict(results, R, Rs),
    findall(L, ml_lit(Rs, L), Lits).

ml_lit(N, L) :- is_dict(N), get_dict(literal, N, L).
ml_lit(N, L) :- is_dict(N), get_dict(children, N, Cs), member(C, Cs), ml_lit(C, L).
ml_lit(Ns, L) :- is_list(Ns), member(N, Ns), ml_lit(N, L).

%   German: "von dem" is "vom" before a date only, not before a number.
test(de_vom_only_before_a_date) :-
    le_i18n:with_le_language(de,
        le_writer:elide_text(de, "ein Gehalt von 1250000 an 2021-10-09 von 2021-01-01", T)),
    T == "ein Gehalt von 1250000 am 2021-10-09 vom 2021-01-01".

%   German: a name in a genitive place is written with "von"; an expected
%   answer may still leave it out.
test(de_genitive_von, [nondet]) :-
    Text = "die Zielsprache ist: prolog.

die Vorlagen sind:
*eine Person* ist der Vater *einer Person*.
*eine Person* hat ein Gehalt von *einem Betrag*.

die Wissensbasis k enthält:

Szenario s ist:
    Harry ist der Vater von John.
    Harry hat ein Gehalt von 1.250.000.
    v erwartet die Antworten [\"Harry ist der Vater John\"].
    g erwartet die Antworten [\"Harry hat ein Gehalt von 1250000\"].

Abfrage v ist:
    Harry ist der Vater welcher Person.

Abfrage g ist:
    welche Person hat ein Gehalt von welchem Betrag.
",
    ml_passes(Text),
    ml_literals(Text, "v", "s", L1), memberchk("Harry ist der Vater von John", L1),
    ml_literals(Text, "g", "s", L2), memberchk("Harry hat ein Gehalt von 1250000", L2).

%   A case search and an aggregate write the type with the article its
%   templates give it.
test(pt_case_and_aggregate_articles) :-
    Text = "a linguagem alvo é: prolog.

os modelos são:
*uma pessoa* é residente.
*uma pessoa* tem baixos rendimentos.
*uma pessoa* recebe ajuda.
*uma pessoa* é feliz.
*um número* pessoas são felizes.

a base de conhecimento ajuda inclui:
uma pessoa recebe ajuda
    se a pessoa é residente
    e a pessoa tem baixos rendimentos.
um número N pessoas são felizes
    se N é a contagem de cada pessoa tal que
        a pessoa é feliz.

cenário rui é:
    rui é residente.
    rui tem baixos rendimentos.
    rui é feliz.

consulta casos é:
    que casos fazem com que uma pessoa recebe ajuda.

consulta conta é:
    qual número pessoas são felizes.
",
    ml_literals(Text, "casos", "rui", L1),
    memberchk("caso 1 de 1: uma pessoa é residente e a pessoa tem baixos rendimentos; coberto pelo cenário rui", L1),
    ml_literals(Text, "conta", "rui", L2),
    memberchk("1 é a contagem de cada pessoa tal que a pessoa é feliz", L2).

test(it_aggregate_article) :-
    Text = "il linguaggio obiettivo è: prolog.

i modelli sono:
*una persona* è felice.
*un numero* persone sono felici.

la base di conoscenza k include:
un numero N persone sono felici
    se N è il conteggio di ogni persona tale che
        la persona è felice.

scenario s è:
    rui è felice.
    ana è felice.

interrogazione q è:
    quale numero persone sono felici.
",
    ml_literals(Text, "q", "s", L),
    member(A, L), sub_string(A, 0, _, _, "2 è il conteggio"),
    sub_string(A, _, _, 0, "tale che la persona è felice"), !.

test(es_taxonomy_article) :-
    Text = "el lenguaje objetivo es: prolog.

las plantillas son:
*una persona* es feliz.

la base de conocimiento k incluye:
una persona es una persona si la persona es feliz.

escenario s es:
    luis es feliz.

consulta q es:
    qué persona es una persona.
",
    ml_literals(Text, "q", "s", L),
    memberchk("luis es una persona", L).

%   French: "des" is "de les", and written back short.
test(fr_des) :-
    tokenizer:tokenize("Ann est propriétaire des chats", ',', '.', fr, Ts),
    findall(W, member(word(W, _), Ts), Ws),
    Ws == ['Ann', est, propriétaire, de, les, chats],
    le_i18n:with_le_language(fr, le_writer:elide_text(fr, "propriétaire de les chats", T)),
    T == "propriétaire des chats".

%   French: the negation of an explanation's (elided) literal.
test(fr_negation_of_elided_literal) :-
    le_i18n:with_le_language(fr, (
        le_api:negate_literal("il n'est pas vrai que Léa est triste", A),
        le_api:negate_literal("elle est triste", B) )),
    A == "Léa est triste",
    B == "il n'est pas vrai qu'elle est triste".

%   The facts background's reading scenario is in the program's language.
test(background_scenario_header) :-
    le_kbs:load_text("a linguagem alvo é: prolog.\n\nos modelos são:\n*uma coisa* é boa.\n\na base de conhecimento k inclui:\nlua é boa.\n", MP),
    le_kbs:load_text("die Zielsprache ist: prolog.\n\ndie Vorlagen sind:\n*ein Ding* ist gut.\n\ndie Wissensbasis k enthält:\nMond ist gut.\n", MD),
    le_i18n:set_le_language(default),
    le_background:scenario_header(MP, r, P),
    le_background:scenario_header(MD, r, D),
    le_background:scenario_header(none, r, E),
    P == "cenário r é:", D == "Szenario r ist:", E == "scenario r is:".

%   No English word or wrong gender in these messages.
test(messages_in_the_language) :-
    le_i18n:with_le_language(es, le_i18n:le_msg(quote_where_rule, [id-r1], R)),
    R == 'La regla r1',
    le_i18n:with_le_language(pt, le_i18n:le_msg(section_not_reached, [section-'remédio'], N)),
    N == 'remédio: por examinar',
    le_i18n:with_le_language(it, le_i18n:le_msg(known_as_not_lps_fix, [], F)),
    \+ sub_atom(F, _, _, _, 'the target').

%   "é desconhecido se …" is an unknown fact, not a rule ("se" is also "if").
test(pt_unknown_fact) :-
    le_kbs:load_text("a linguagem alvo é: prolog.\n\nos modelos são:\n*uma pessoa* é residente.\n*uma pessoa* recebe ajuda.\n\na base de conhecimento k inclui:\numa pessoa recebe ajuda\n    se a pessoa é residente.\né desconhecido se rui é residente.\n\ncenário s é:\n    é desconhecido se ana é residente.\n", M),
    le_i18n:set_le_language(default),
    M:le_unknown(é_residente(rui)),
    M:scenario(s, Ts),
    memberchk(fact_with_source(le_unknown(é_residente(ana)), _, _), Ts),
    \+ M:le_issue(error, _, _, _, _, _).

%   German: an aggregate and a condition with a list, the verb last.
test(de_verb_last_aggregate_and_list) :-
    ml_passes("die Zielsprache ist: prolog.

die Vorlagen sind:
*eine Person* ist ein Kunde.
*eine Person* zahlt *einen Betrag*.
*eine Person* zahlt insgesamt *einen Betrag*.
die Wahl von *einem Ding* unter *einer Liste* ist *eine Kategorie*.
*ein Ding* gehört zu *einer Kategorie*.
*ein Ding* ist ein Ding.

die Wissensbasis Test enthält:

Eine Person zahlt insgesamt einen Betrag,
    wenn die Person ein Kunde ist
    und der Betrag die Summe von jedem Teilbetrag ist, so dass
        die Person den Teilbetrag zahlt.

ein Ding gehört zu einer Kategorie,
    wenn das Ding ein Ding ist
    und die Wahl von dem Ding unter [obst, fahrzeug] die Kategorie ist.

Szenario s ist:
    Bob ist ein Kunde.
    Bob zahlt 50.
    Bob zahlt 20.
    Apfel ist ein Ding.
    die Wahl von Apfel unter [obst, fahrzeug] ist obst.
    q erwartet die Antworten [\"Bob zahlt insgesamt 70\"].
    r erwartet die Antworten [\"Apfel gehört zu obst\"].

Abfrage q ist:
    welche Person zahlt insgesamt welchen Betrag.

Abfrage r ist:
    welches Ding gehört zu welcher Kategorie.
").

test(reset_language_references) :-
    le_i18n:set_le_language(default).

:- end_tests(multilingual_gaps_references).
