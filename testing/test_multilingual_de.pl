/* test_multilingual_de.pl — Logisches Deutsch.

   German needs four things that the other languages do not (languages.csv:
   `word_order`, `inflection_endings`, `noun_endings`, `clause_commas`,
   `value_contractions`), and these tests check each one on small programs:

   - the verb of a template stands last after `wenn` and `dass`, and first
     after a word that takes the first place of the sentence;
   - an adjective that tells two variables apart changes its ending with the
     article and the case ("ein erster", "der erste", "dem ersten"), and a
     noun may add an ending in another case ("der Kunde", "dem Kunden");
   - a comma separates the clauses of a rule;
   - `am`, `im`, `zum` are `an dem`, `in dem`, `zu dem`, and before a date or
     a number only `an`, `in`, `zu`.

   The example programs of examples/de/ run with the example suite.
*/
:- use_module(library(plunit)).
:- use_module('../le_kbs').
:- use_module('../le_i18n').
:- use_module('../tokenizer').

:- begin_tests(multilingual_de).

test(detect_de) :-
    tokenizer:tokenize("die Zielsprache ist: prolog.", Ts),
    le_i18n:detect_language_tokens(Ts, de).

test(de_keywords, [nondet]) :-
    le_i18n:with_le_language(de, (
        le_i18n:kw_synonym_words(if, [wenn]),
        le_i18n:kw_synonym_words(if, [falls]),
        le_i18n:class_member(article, einem),
        le_i18n:class_member(definite_article, dem),
        le_i18n:kw_synonym_words(not_the_case, [es, ist, nicht, der, 'Fall', dass]),
        le_i18n:kw_synonym_words(lps_time_noun, ['Zeitpunkt'])
    )).

test(de_number_locale) :-
    tokenizer:tokenize("das Gehalt ist 1.250.000 und der Bonus ist 10.000,5", ',', '.', Ts),
    memberchk(number(1250000, _), Ts),
    memberchk(number(10000.5, _), Ts).

%   am, im, zum: two words, except before a date or a number.
test(de_contractions) :-
    tokenizer:tokenize("John wurde am 2021-10-09 im Vereinigten Königreich zum Bürger", ',', '.', de, Ts),
    findall(W, member(word(W, _), Ts), Ws),
    Ws == ['John', wurde, an, in, dem, 'Vereinigten', 'Königreich', zu, dem, 'Bürger'].

%   Before the place of a template, the article of a short form goes into
%   the place: "am *Datum*" is "an *dem Datum*".
test(de_contraction_before_slot) :-
    tokenizer:tokenize("wurde am *Datum* in", ',', '.', de, Ts),
    findall(W, ( member(T, Ts), ( T = word(W, _) ; T = punctuation(W, _) ) ), Ws),
    Ws == [wurde, an, *, dem, 'Datum', *, in].

%   A comma before wenn, dass, und is no part of the sentence; a comma in a
%   list stays.
test(de_clause_commas) :-
    tokenizer:tokenize("A ist glücklich, wenn A reich ist, und [1, 5]", ',', '.', de, Ts),
    findall(P, member(punctuation(P, _), Ts), Ps),
    msort(Ps, Sorted),
    Sorted == [',', '[', ']'].

test(de_qualifier_endings) :-
    le_i18n:with_le_language(de, (
        le_grammar:normalize_var_name('erster Zeitpunkt', N1),
        le_grammar:normalize_var_name('ersten Zeitpunkt', N2),
        le_grammar:normalize_var_name('erste Zeitpunkt', N3),
        le_grammar:normalize_var_name('andere Person', N4),
        le_grammar:normalize_var_name('anderen Person', N5)
    )),
    N1 == N2, N2 == N3, N4 == N5, N1 \== N4.

%   In English nothing is cut off a variable's name.
test(en_names_unchanged) :-
    le_i18n:with_le_language(en, le_grammar:normalize_var_name('other person', N)),
    N == 'other person'.

test(de_noun_endings) :-
    le_i18n:with_le_language(de, (
        le_grammar:vm_member('Kunden', V1, ['Kunde'-x]),
        le_grammar:vm_member('Betrags', V2, ['Betrag'-y]),
        \+ le_grammar:vm_member('Kundin', _, ['Kunde'-x])
    )),
    V1 == x, V2 == y.

test(en_no_noun_endings, [fail]) :-
    le_i18n:with_le_language(en, le_grammar:vm_member(persons, _, [person-x])).

%   A capital at the start of a line, where the word begins a keyword.
test(de_sentence_capitals) :-
    tokenizer:tokenize("Die Vorlagen sind:\n*eine Person* ist reich.\nSzenario s ist:\nBob ist reich.", ',', '.', de, Ts),
    findall(W, member(word(W, _), Ts), Ws),
    Ws = [die, 'Vorlagen', sind, eine, 'Person', ist, reich, 'Szenario', s, ist, 'Bob', ist, reich].

%   The first sentence of a program with a capital still names its language.
test(detect_de_capital) :-
    tokenizer:tokenize("Die Zielsprache ist: prolog.", Ts),
    le_i18n:detect_language_tokens(Ts, de).

%   A date written day.month.year, and German numbers beside it.
test(de_dotted_dates) :-
    tokenizer:tokenize("am 02.03.2026 und 1.250.000 und 10.000,50", ',', '.', de, Ts),
    memberchk(date(date(2026, 3, 2), _), Ts),
    memberchk(number(1250000, _), Ts),
    memberchk(number(10000.5, _), Ts).

%   The comma after "es sei denn" and the comma before it.
test(de_es_sei_denn_commas) :-
    tokenizer:tokenize("A ist wirksam, es sei denn, B weist A zurück", ',', '.', de, Ts),
    \+ memberchk(punctuation(',', _), Ts).

%   In German a short word with a capital is a word, not a variable.
test(de_short_names_are_names, [nondet]) :-
    le_i18n:with_le_language(de, ( \+ le_grammar:is_id('Bob'), \+ le_grammar:is_id('Rad'),
                                   le_grammar:is_id('B'), le_grammar:is_id('T1') )),
    le_i18n:with_le_language(en, le_grammar:is_id('Bob')).

:- end_tests(multilingual_de).

%   Whole programs, with the sentences as German writes them. Each program
%   carries its own expected answers (`erwartet die Antworten`), and passes
%   when every one of them is given.
:- begin_tests(multilingual_de_programs).

%   The program Text passes all its own tests, and there is at least one.
passes(Text) :-
    tmp_file_stream(text, File0, S0), close(S0),
    atom_concat(File0, '.le', File),
    setup_call_cleanup(
        ( open(File, write, S, [encoding(utf8)]), write(S, Text), close(S) ),
        le_kbs:runTestsFor(File, test_file(_, Results)),
        %  (loading a program leaves its language the active one of this
        %  thread: the next test file expects none)
        ( catch(delete_file(File), _, true), catch(delete_file(File0), _, true),
          le_i18n:set_le_language(default) )),
    Results \== [],
    forall(member(R, Results), R = pass(_, _)).

%   The verb last after `wenn` and `dass`; the negation inside a `wenn`
%   clause ("es nicht der Fall ist, dass"); commas between the clauses; a
%   variable in another case ("ein Kunde", "den Kunden", "welcher Kunde").
test(verb_last_negation_and_cases) :-
    passes("die Zielsprache ist: prolog.

die Vorlagen sind:
*eine Person* ist glücklich.
*eine Person* ist reich.
*eine Person* mag *ein Ding*.
*eine Person* zahlt *einen Betrag* an *einen Kunden*.
*ein Kunde* hat *einen Betrag* erhalten.

die Wissensbasis Test enthält:

eine Person ist glücklich,
    wenn die Person reich ist
    und es nicht der Fall ist, dass die Person Brokkoli mag.

ein Kunde hat einen Betrag erhalten,
    wenn eine Person den Betrag an den Kunden zahlt.

Szenario s ist:
    alice ist reich.
    bob ist reich.
    bob mag Brokkoli.
    alice zahlt 5 an carl.
    gluecklich erwartet die Antworten [\"alice ist glücklich\"].
    erhalten erwartet die Antworten [\"carl hat 5 erhalten\"].

Abfrage gluecklich ist:
    welche Person ist glücklich.

Abfrage erhalten ist:
    welcher Kunde hat welchen Betrag erhalten.
").

%   Two variables of one type, told apart by an adjective whose ending
%   changes ("eine andere Person", "der anderen Person", "die andere
%   Person"); a sentence after `dass` with its verb last; the short forms
%   `am` and `vom` before a date and before a noun.
test(adjective_endings_inner_sentence_and_dates) :-
    passes("die Zielsprache ist: prolog.

die Vorlagen sind:
*eine Person* ist die Mutter von *einer Person*.
*eine Person* ist ein Kind von *einer Person*.
*eine Person* erklärt, dass *ein Satz*.
*eine Person* ist an *einem Datum* volljährig.
*eine Person* wurde an *einem Datum* geboren.

die Wissensbasis Test enthält:

eine Person ist ein Kind von einer anderen Person,
    wenn die andere Person die Mutter von der Person ist.

eine Person ist ein Kind von einer anderen Person,
    wenn eine dritte Person erklärt, dass die andere Person die Mutter von der Person ist.

eine Person ist an einem Datum volljährig,
    wenn die Person an einem anderen Datum geboren wurde
    und das Datum nach dem anderen Datum liegt.

Szenario s ist:
    anna ist die Mutter von ben.
    carl erklärt, dass anna die Mutter von dora ist.
    ben wurde am 2000-01-01 geboren.
    kinder erwartet die Antworten [\"ben ist ein Kind von anna\", \"dora ist ein Kind von anna\"].
    volljaehrig erwartet die Antworten [\"ben ist am 2026-11-25 volljährig\"].

Abfrage kinder ist:
    welches Kind ist ein Kind von welcher Person.

Abfrage volljaehrig ist:
    welche Person ist am 2026-11-25 volljährig.
").

%   The same programs with `falls` and with the verb in the second place
%   (the order of the template) are read as well.
test(falls_and_template_order) :-
    passes("die Zielsprache ist: prolog.

die Vorlagen sind:
*eine Person* ist glücklich.
*eine Person* ist reich.

die Wissensbasis Test enthält:

eine Person ist glücklich
    falls die Person ist reich.

Szenario s ist:
    alice ist reich.
    q erwartet die Antworten [\"alice ist glücklich\"].

Abfrage q ist:
    welche Person ist glücklich.
").

%   What a German law professor wrote, and what was misread without a word
%   before: negation with `nicht`, a verb in two parts at the end of a
%   clause, `es sei denn,` with its commas, the genitive of a variable and of
%   a name, a capital at the start of each sentence, a date written
%   day.month.year, and a threshold with `mindestens`.
test(natural_legal_german) :-
    passes("Die Zielsprache ist: prolog.

Die Vorlagen sind:
*eine Person* ist ein Mensch,
*eine Person* ist geschäftsunfähig,
*eine Person* hat das siebente Lebensjahr vollendet,
*eine Erklärung* geht *einem Empfänger* an *einem Datum* zu,
*eine Erklärung* wird an *einem Datum* wirksam,
*ein Empfänger* weist *eine Erklärung* zurück,
die Bestellung *eines Kunden* ist wirksam,
*ein Kunde* schuldet *einen Betrag*,
*ein Kunde* ist ein Großkunde.

Die Wissensbasis Recht enthält:

Eine Person ist geschäftsunfähig,
    wenn die Person ein Mensch ist
    und die Person nicht das siebente Lebensjahr vollendet hat.

Eine Erklärung wird an einem Datum wirksam,
    wenn die Erklärung einem Empfänger an dem Datum zugeht,
    es sei denn, der Empfänger weist die Erklärung zurück.

Ein Kunde ist ein Großkunde,
    wenn die Bestellung des Kunden wirksam ist
    und der Kunde einen Betrag schuldet
    und der Betrag mindestens 1.000 ist.

Szenario faelle ist:
    Max ist ein Mensch.
    Otto ist ein Mensch.
    Otto hat das siebente Lebensjahr vollendet.
    Kündigung1 geht Meier am 02.03.2026 zu.
    Kündigung2 geht Schulz am 03.03.2026 zu.
    Schulz weist Kündigung2 zurück.
    die Bestellung von Kunz ist wirksam.
    Kunz schuldet 1.250,50.
    die Bestellung des Lang ist wirksam.
    Lang schuldet 999,99.
    wer erwartet die Antworten [\"Max ist geschäftsunfähig\"].
    wirksam erwartet die Antworten [\"Kündigung1 wird am 2026-03-02 wirksam\"].
    gross erwartet die Antworten [\"Kunz ist ein Großkunde\"].

Abfrage wer ist:
    welche Person ist geschäftsunfähig.

Abfrage wirksam ist:
    welche Erklärung wird an welchem Datum wirksam.

Abfrage gross ist:
    welcher Kunde ist ein Großkunde.
").

%   Times as legal German writes them (a German reader's review, December
%   2026): `zu einem Zeitpunkt`, `am *Datum*` in a template, `ab dem
%   09.10.2021` and `Der 09.10.2021 …` (an article before a date), and
%   `diese andere Person`, `zu diesem Zeitpunkt` (a demonstrative is a
%   definite article).
test(legal_german_times) :-
    passes("Die Zielsprache ist: prolog.

Die Vorlagen sind:
*eine Person* erwirbt zu *einem Zeitpunkt* die britische Staatsangehörigkeit,
*eine Person* wurde am *Datum* in *einem Ort* geboren,
*ein Zeitpunkt* liegt nach dem Inkrafttreten der maßgeblichen Regelung,
*eine Person* ist die Mutter *einer Person*,
*eine Person* besitzt zu *einem Zeitpunkt* die britische Staatsangehörigkeit,
*eine Person* besitzt ab *einem Zeitpunkt* die britische Staatsangehörigkeit.

Die Wissensbasis Test enthält:

Eine Person erwirbt zu einem Zeitpunkt die britische Staatsangehörigkeit,
wenn die Person an diesem Zeitpunkt im Vereinigten Königreich geboren wurde
    und der Zeitpunkt nach dem Inkrafttreten der maßgeblichen Regelung liegt
    und eine andere Person die Mutter der Person ist
    und diese andere Person zu diesem Zeitpunkt die britische Staatsangehörigkeit besitzt.

Eine Person besitzt zu einem Zeitpunkt die britische Staatsangehörigkeit,
wenn die Person ab einem anderen Zeitpunkt die britische Staatsangehörigkeit besitzt
    und der andere Zeitpunkt nicht nach dem Zeitpunkt liegt.

Szenario frueher ist:
    John wurde am 09.10.2021 im Vereinigten Königreich geboren.
    Der 09.10.2021 liegt nach dem Inkrafttreten der maßgeblichen Regelung.
    Alice ist die Mutter von John.
    Alice besitzt ab dem 01.01.1990 die britische Staatsangehörigkeit.
    eins erwartet die Antworten [\"John erwirbt zum 2021-10-09 die britische Staatsangehörigkeit\"].

Szenario spaeter ist:
    John wurde am 09.10.2021 im Vereinigten Königreich geboren.
    Der 09.10.2021 liegt nach dem Inkrafttreten der maßgeblichen Regelung.
    Alice ist die Mutter von John.
    Alice besitzt ab dem 10.10.2021 die britische Staatsangehörigkeit.
    eins erwartet die Antworten [].

Abfrage eins ist:
    welche Person erwirbt zu welchem Zeitpunkt die britische Staatsangehörigkeit.
").

%   A sentence that is still not read is reported, not taken in silence:
%   `kein`, a number written with a point, a nominalised adjective.
test(misreadings_are_reported) :-
    Text = "Die Zielsprache ist: prolog.

Die Vorlagen sind:
*ein Beamter* ist vereidigt,
*ein Beamter* leistet *einen Eid*,
*ein Vermieter* hat *einem Mieter* die Untervermietung untersagt,
*ein Mieter* darf untervermieten,
*ein Ding* kostet *einen Betrag*.

Die Wissensbasis Test enthält:

Ein Beamter ist vereidigt,
    wenn der Beamte einen Eid leistet.

Ein Mieter darf untervermieten,
    wenn kein Vermieter dem Mieter die Untervermietung untersagt hat.

Szenario s ist:
    der Helm kostet 1.5.

Abfrage q ist:
    welcher Mieter darf untervermieten.
",
    load_text(Text, M),
    findall(K, M:le_issue(_, K, _, _, _, _), Kinds0),
    le_i18n:set_le_language(default),
    sort(Kinds0, Kinds),
    assertion(memberchk(near_variable_name, Kinds)),
    assertion(memberchk(negation_in_name, Kinds)),
    assertion(memberchk(name_like_number, Kinds)).

%   The two other forms of the reviewed rule that are not read are
%   reported: a list of conditions with commas, and more words after a
%   variable ("zum Zeitpunkt der Prüfung").
test(comma_list_and_words_after_variable_are_reported) :-
    Text = "Die Zielsprache ist: prolog.

Die Vorlagen sind:
*ein Ding* kostet zu *einem Zeitpunkt* mehr als 1.000 Euro,
*ein Ding* ist zu *einem Zeitpunkt* verfügbar,
*ein Ding* ist zu *einem Zeitpunkt* teuer.

Die Wissensbasis Test enthält:

Ein Ding ist zu einem Zeitpunkt teuer,
    wenn das Ding zum Zeitpunkt der Prüfung mehr als 1.000 Euro kostet
    und das Ding zu dem Zeitpunkt verfügbar ist.

Ein Ding ist zu einem Zeitpunkt teuer,
    wenn das Ding zu dem Zeitpunkt verfügbar ist,
    das Ding zu dem Zeitpunkt mehr als 1.000 Euro kostet.

Szenario s ist:
    der Helm kostet zum 01.01.2026 mehr als 1.000 Euro.
    der Helm ist zum 01.01.2026 verfügbar.

Abfrage q ist:
    welches Ding ist zu welchem Zeitpunkt teuer.
",
    load_text(Text, M),
    findall(K, M:le_issue(_, K, _, _, _, _), Kinds0),
    le_i18n:set_le_language(default),
    sort(Kinds0, Kinds),
    assertion(memberchk(unread_condition, Kinds)),
    assertion(memberchk(variable_with_more_words, Kinds)).

:- end_tests(multilingual_de_programs).
