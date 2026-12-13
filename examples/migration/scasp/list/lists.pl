/*  lib/lists.pl — the predicates behind lib/lists.le

    Loaded assert-only as a Prolog resource (docs/user/reference/language.md
    §14.1). No cuts in this file: LE's reasoner runs a resource's clauses
    itself.
*/

%   L is X followed by T: the list whose first item is X and whose other
%   items are T. Either way round: L from X and T, or X and T from L.
is_followed_by(L, X, T) :- L = [X|T].

%   The only element of a list of exactly one; the first; the last.
the_only_element_of_is(L, V) :- L = [V].
the_first_element_of_is(L, V) :- L = [V|_].
the_last_element_of_is(L, V) :- L = [V].
the_last_element_of_is(L, V) :- L = [_, X|T], the_last_element_of_is([X|T], V).

%   The value of a list of one, else `nothing`.
the_value_or_nothing_of_is(L, V) :- L = [V].
the_value_or_nothing_of_is(L, nothing) :- L \= [_].

