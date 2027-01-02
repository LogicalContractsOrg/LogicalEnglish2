% The articles that a heading of the tariff names, each described by its own
% name, obtain the code of that heading (examples/regulatory/customs).
% "mantilla" was missing from the accessories of headings 6117 and 6214: found
% on 2 January 2027 by comparing the facts with the words of the heading, since
% none of the rulings that the model is compared with is about a mantilla.

:- use_module(library(plunit)).
:- use_module('../le_kbs').
:- use_module('../le_tools').

:- begin_tests(customs_headings).

articles_of_6214([shawl, scarf, muffler, mantilla, veil]).

article_facts(Kind, Facts) :-
    format(string(Facts),
           "the kind of the ~w is ~w.\nthe fabric construction of the ~w is woven.\nthe ~w contains 100 percent of silk.\n",
           [Kind, Kind, Kind, Kind]).

test(every_article_that_6214_names_gets_its_code) :-
    articles_of_6214(Kinds),
    maplist(article_facts, Kinds, Parts),
    atomics_to_string(Parts, Facts),
    once(le_tool_query(_{example_name: "regulatory/customs/tariff",
                         query: "the subheading of which good is which code",
                         facts: Facts}, R)),
    findall(A, ( member(X, R.results), A = X.answer ), As0),
    sort(As0, As),
    findall(E, ( member(K, Kinds),
                 format(string(E), "the subheading of the ~w is 6214.10", [K]) ), Es0),
    sort(Es0, Es),
    assertion(As == Es).

atomics_to_string(Parts, S) :- atomic_list_concat(Parts, A), atom_string(A, S).

:- end_tests(customs_headings).
