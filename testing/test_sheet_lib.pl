/** <module> lib/sheet.le — Excel's tests on values, for the spreadsheet twins

    The spreadsheet translator writes Excel's tests (a number or a text,
    Excel's order of values, equality, the number a value counts as) as the
    sentences of lib/sheet instead of goals of Prolog (MigrationsRenewalPlan,
    review 2, X5). Uses testing/fixtures/libraries/uses_sheet.le.

    Run with:  swipl -q -g run_tests -t halt testing/test_sheet_lib.pl
*/

:- module(test_sheet_lib, []).

:- use_module(library(plunit)).
:- use_module(library(filesex)).
:- use_module('../le_kbs').
:- use_module('../le_migration', [copy_library/2]).

:- begin_tests(sheet_lib).

test(included_library_answers, [setup(tmp_dir(Dir)), cleanup(delete_directory_and_contents(Dir))]) :-
    copy_library(sheet, Dir),
    atomic_list_concat([Dir, '/uses_sheet.le'], File),
    copy_file('testing/fixtures/libraries/uses_sheet.le', File),
    le_kbs:runTestsFor(File, test_file(_, Results)),
    assertion(Results = [_, _, _]),
    assertion(forall(member(R, Results), R = pass(_, _))).

tmp_dir(Dir) :- tmp_file(sheet, Dir), make_directory(Dir).

:- end_tests(sheet_lib).
