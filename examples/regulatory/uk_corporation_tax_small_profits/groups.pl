% groups.pl: the combinations of two or more persons that can be made from a
% list of holders, for "the same person or persons" of section 18E(4)(b) of the
% Corporation Tax Act 2010 (corporation_tax_small_profits.le includes this file).

combination_of(Holders, Group) :-
    sort(Holders, Sorted),
    some_of(Sorted, Group),
    Group = [_, _|_].

some_of([], []).
some_of([X|Xs], [X|Ys]) :- some_of(Xs, Ys).
some_of([_|Xs], Ys) :- some_of(Xs, Ys).
