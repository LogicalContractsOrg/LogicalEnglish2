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
