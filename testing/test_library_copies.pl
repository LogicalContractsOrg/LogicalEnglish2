/*  Each copy of a library beside a published twin equals lib/
    (MigrationsRenewalPlan §8, step 2.12). After a change to lib/, run
    `swipl -q -g "library_copies:refresh" -t halt migration/library_copies.pl`
    and the twins' tests.
*/
:- use_module('../migration/library_copies').

:- begin_tests(library_copies).

test(no_stale_copy) :-
    library_copies:stale_copies(Ps),
    assertion(Ps == []).

:- end_tests(library_copies).
