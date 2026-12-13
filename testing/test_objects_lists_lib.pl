/** <module> lib/objects.le and the elements of lib/lists.le

    The helpers the Rune twins shared only among themselves, now libraries
    any program may include (MigrationsRenewalPlan, review 4, C5): an object
    built at a site from values (equal when its site and values are), the
    only, first and last element of a list, and the value or nothing of a
    list. Uses testing/fixtures/libraries/uses_objects_lists.le.

    Run with:  swipl -q -g run_tests -t halt testing/test_objects_lists_lib.pl
*/

:- module(test_objects_lists_lib, []).

:- use_module(library(plunit)).
:- use_module(library(filesex)).
:- use_module('../le_kbs').
:- use_module('../le_migration', [copy_library/2]).

:- begin_tests(objects_lists_lib).

test(included_libraries_answer, [setup(tmp_dir(Dir)), cleanup(delete_directory_and_contents(Dir))]) :-
    copy_library(lists, Dir), copy_library(objects, Dir),
    atomic_list_concat([Dir, '/uses_objects_lists.le'], File),
    copy_file('testing/fixtures/libraries/uses_objects_lists.le', File),
    le_kbs:runTestsFor(File, test_file(_, Results)),
    assertion(Results = [_, _]),
    assertion(forall(member(R, Results), R = pass(_, _))).

tmp_dir(Dir) :- tmp_file(objlists, Dir), make_directory(Dir).

:- end_tests(objects_lists_lib).
