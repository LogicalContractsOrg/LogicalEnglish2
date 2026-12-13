/*  lib/sheet.pl — the predicates behind lib/sheet.le

    Excel's tests on the values of cells, for the spreadsheet translator
    (MigrationsRenewalPlan review 2, X5). Excel's order of values puts every
    number before every text, as the standard order of Prolog terms does.

    The predicates are the templates of sheet.le, under the names LE gives
    them (a template's words, its slots left out), with their arguments in
    the order of the slots: LE calls them directly.

    Loaded assert-only as a Prolog resource (docs/user/reference/language.md
    §14.1). No cuts and no closures in this file: LE's reasoner runs a
    resource's clauses itself — each clause carries the test that tells it
    from the others.
*/

is_numeric(X) :- number(X).
is_text(X) :- string(X).
comes_before_in_the_order_of_the_sheet(X, Y) :- nonvar(X), nonvar(Y), compare(<, X, Y).
comes_after_in_the_order_of_the_sheet(X, Y) :- nonvar(X), nonvar(Y), compare(>, X, Y).
is_identical_to(X, Y) :- X == Y.
is_numerically_equal_to(X, Y) :- number(X), number(Y), X =:= Y.
counts_in_arithmetic_as(V, V) :- number(V).
counts_in_arithmetic_as(T, N) :- string(T), number_string(N, T).
counts_in_arithmetic_as(true, 1).
counts_in_arithmetic_as(false, 0).
