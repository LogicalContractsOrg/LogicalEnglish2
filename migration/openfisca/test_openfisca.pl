/** <module> Tests of the OpenFisca / PolicyEngine translator (Phase 3b)

    Run from the LE2 checkout (/work), after fetch_sources.sh:

        ./myswipl.sh -q -g run_tests -t halt migration/openfisca/test_openfisca.pl

    The twins are read as built (of_build.pl); the static reader, the import
    and the export run here; the check on openfisca-core is skipped when the
    environment of fetch_sources.sh is missing.
*/

:- module(test_openfisca, []).

:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(filesex)).
:- use_module(library(process)).
:- use_module('../le2_paths', [twins_dir/2, le2_dir/1]).
:- use_module(le2(le_kbs)).
:- use_module(of_import).
:- use_module(of_export).

:- dynamic dir/1.
:- prolog_load_context(directory, D), retractall(dir(_)), assertz(dir(D)).

twin(Group, P, F) :- twins_dir(Group, D), format(atom(F), '~w/~w/~w.le', [D, P, P]).
%   A twin of OpenFisca is not published (the sources are AGPL-3.0):
%   of_build.pl writes it to the private place (le2_paths:private_root/1),
%   and the tests that read it are skipped without it.
twin_built(Group, P) :- twin(Group, P, F), exists_file(F).

passes(File, Pass, Fail) :-
    runTestsFor(File, R0), ( R0 = test_file(_, Rs) -> true ; Rs = R0 ),
    aggregate_all(count, member(pass(_, _), Rs), Pass),
    length(Rs, All), Fail is All - Pass.

venv :- dir(D), atomic_list_concat([D, '/.cache/venv/bin/python'], P), exists_file(P).
template :- dir(D), atomic_list_concat([D, '/.cache/country-template/openfisca_country_template'], P), exists_directory(P).

:- begin_tests(openfisca_twins).

test(country_template_twin, [condition(twin_built(openfisca, country_template)), true(F == 0)]) :-
    twin(openfisca, country_template, File), passes(File, P, F), P >= 11.

test(the_twin_cites_the_package, [condition(twin_built(openfisca, country_template))]) :-
    twin(openfisca, country_template, File), read_file_to_string(File, T, []),
    sub_string(T, _, _, _, "openfisca_country_template"),
    sub_string(T, _, _, _, "the social security contribution of a person is an amount").

:- end_tests(openfisca_twins).

:- begin_tests(openfisca_import, [condition(template)]).

%   A marginal scale is a table of brackets and one sum (review 3, O1).
test(a_scale_is_a_table, [condition(twin_built(openfisca, country_template))]) :-
    twin(openfisca, country_template, File), read_file_to_string(File, S, []),
    assertion(sub_string(S, _, _, _, "the table taxes_social_security_contribution is, with all matches")),
    assertion(sub_string(S, _, _, _, "    lower bound | upper bound      | in force")),
    assertion(sub_string(S, _, _, _, "and the rate of taxes social security contribution between a lower bound L and an upper bound U on the date is a rate R under table taxes_social_security_contribution")),
    assertion(\+ sub_string(S, _, _, _, "social security contribution bracket 1 rate")).

test(import_without_the_engine) :-
    dir(D), atomic_list_concat([D, '/.cache/country-template/openfisca_country_template'], Pkg),
    tmp_file(of, Out), make_directory_path(Out),
    import_openfisca(Pkg, Out, imported(LE, [N|_])),
    exists_file(LE),
    sub_string(N, _, _, _, "pass, 0 fail"),
    delete_directory_and_contents(Out).

:- end_tests(openfisca_import).

:- begin_tests(openfisca_export).

test(export_of_the_country_twin, [condition(twin_built(openfisca, country_template))]) :-
    twin(openfisca, country_template, File),
    read_file_to_string(File, Text, []), file_directory_name(File, Dir),
    le_kbs:load_text(Text, Dir, KB),
    openfisca_module(KB, M, T),
    sub_string(M, _, _, _, "class social_security_contribution(Variable):"),
    %  the social security contribution's scale is OpenFisca's calc() again (O1)
    sub_string(M, _, _, _, ".calc(person('salary', period))"),
    sub_string(M, _, _, _, "{'brackets': ["),
    sub_string(T, _, _, _, "output:").

test(runs_on_openfisca_core, [condition(( venv, twin_built(openfisca, country_template) ))]) :-
    dir(D), twin(openfisca, country_template, File),
    atomic_list_concat([D, '/of_roundtrip.pl'], RT),
    le2_dir(L), atomic_list_concat([L, '/myswipl.sh'], SW),
    process_create(SW, ['-q', RT, '--', File], [stdout(pipe(O)), cwd(L)]),
    read_string(O, _, S), close(O),
    sub_string(S, _, _, _, " 0 fail, 0 error").

%   A case's group values go to the group of their variable's entity (a
%   Universal Credit case gives the household's savings beside the benefit
%   unit's values), and a judgment the rules derive that a case states is an
%   input that sets it (a partner's limited capability for work): before,
%   OpenFisca refused 35 of the 167 cases and 9 failed.
test(case_values_go_to_their_entity) :-
    T = "the target language is: prolog.

the templates are:
    *a person* is a member of *a benunit*.
    *a person* is a member of *a household*.
    the savings of *a household* is *an amount*.
    *a person* is disabled.
    *a person* is limited.
    *a benunit* is eligible.

the knowledge base care includes:

a person is limited if
    the person is disabled.

a benunit is eligible if
    the benunit is a benunit
    and a number N is the count of each P such that
        a person P is a member of the benunit
        and P is limited
    and N > 0.

scenario one is:
    benunit_1 is a benunit.
    the savings of benunit_1 is 100.
    person_1 is a person.
    person_1 is a member of benunit_1.
    person_1 is limited.
    q expects answers [\"benunit_1 is eligible\"].

query q is:
    which benunit is eligible.
",
    le_kbs:load_text(T, KB),
    openfisca_module(KB, _, Tests),
    assertion(sub_string(Tests, _, _, _, "      p1:\n        limited: true")),
    assertion(sub_string(Tests, _, _, _, "    households:\n      g1:\n        members: [p1]\n        savings: 100")),
    assertion(\+ sub_string(Tests, _, _, _, "    benunits:\n      g1:\n        members: [p1]\n        savings")).

%   A case about a benefit unit that states a value of its household (the
%   SNAP cases' state code) gives it to the household's group.
test(another_groups_value_comes_with_the_case) :-
    T = "the target language is: prolog.

the templates are:
    *a person* is a member of *a benunit*.
    *a person* is a member of *a household*.
    the region of *a household* is *a text*.
    *a person* is northern.
    *a benunit* is eligible.

the knowledge base care includes:

a person is northern if
    the person is a member of a household
    and the region of the household is \"north\".

a benunit is eligible if
    the benunit is a benunit
    and a number N is the count of each P such that
        a person P is a member of the benunit
        and P is northern
    and N > 0.

scenario one is:
    benunit_1 is a benunit.
    household_1 is a household.
    the region of household_1 is \"north\".
    person_1 is a person.
    person_1 is a member of benunit_1.
    person_1 is a member of household_1.
    q expects answers [\"benunit_1 is eligible\"].

query q is:
    which benunit is eligible.
",
    le_kbs:load_text(T, KB),
    openfisca_module(KB, _, Tests),
    assertion(sub_string(Tests, _, _, _, "    households:\n      g1:\n        members: [p1]\n        region: north")).

%   A household of two benefit units is two groups, each with its own
%   members and values (Universal Credit's cases of several benefit units).
test(several_groups_of_one_kind) :-
    T = "the target language is: prolog.

the templates are:
    *a person* is a member of *a benunit*.
    *a person* is a member of *a household*.
    the capital of *a benunit* is *an amount*.
    *a person* is counted.
    the counted members of *a household* is *a number*.

the knowledge base care includes:

a person is counted if
    the person is a member of a benunit
    and the capital of the benunit > 100.

the counted members of a household is N if
    the household is a household
    and a number N is the count of each P such that
        a person P is a member of the household
        and P is counted.

scenario one is:
    household_1 is a household.
    benunit_1 is a benunit.
    benunit_2 is a benunit.
    the capital of benunit_1 is 500.
    the capital of benunit_2 is 50.
    person_1 is a person.
    person_2 is a person.
    person_3 is a person.
    person_1 is a member of benunit_1.
    person_2 is a member of benunit_2.
    person_3 is a member of benunit_1.
    person_1 is a member of household_1.
    person_2 is a member of household_1.
    person_3 is a member of household_1.
    q expects answers [\"the counted members of household_1 is 2\"].

query q is:
    the counted members of which household is which number.
",
    le_kbs:load_text(T, KB),
    openfisca_module(KB, _, Tests),
    assertion(sub_string(Tests, _, _, _, "    benunits:\n      g1:\n        members: [p1, p3]\n        capital: 500\n      g2:\n        members: [p2]\n        capital: 50")).

%   A marginal scale (review 3, O1): the table of brackets and the sum the
%   twin builder writes are OpenFisca's brackets and calc() again.
test(a_scale_is_calc_again) :-
    T = "the target language is: prolog.

the templates are:
    the salary of *a person* is *an amount*.
    the contribution of *a person* is *an amount*.
    the calculation date is *a date*.
    the rate of contribution scale between *a lower bound* and *an upper bound* on *a date* is *a rate* under table contribution_scale.

the knowledge base scale includes:

the table contribution_scale is, with all matches:
    lower bound | upper bound      | in force                        | rate
    0           | 12000            | >= 2013-01-01 and <= 2016-12-31 | 0.03
    12000       | 1000000000000000 | >= 2013-01-01 and <= 2016-12-31 | 0.1
    0           | 6000             | >= 2017-01-01                   | 0.02
    6000        | 1000000000000000 | >= 2017-01-01                   | 0.06

the contribution of a person is an amount N if
    the salary of the person is an amount M
    and N is the sum of each T such that
        the calculation date is a date D
        and the rate of contribution scale between a lower bound L and an upper bound U on D is a rate R under table contribution_scale
        and the minimum of M and U is a number K
        and a number P = K - L
        and the maximum of 0 and P is a number Q
        and T = R * Q.

scenario one is:
    the calculation date is 2017-06-01.
    the salary of bob is 10000.
    q expects answers [\"the contribution of bob is 360\"].

query q is:
    the contribution of which person is which amount.
",
    le_kbs:load_text(T, KB),
    openfisca_module(KB, M, _),
    assertion(sub_string(M, _, _, _, "'contribution_scale': {'brackets': [")),
    assertion(sub_string(M, _, _, _, "'2013-01-01': 12000, '2017-01-01': 6000")),
    assertion(sub_string(M, _, _, _, "P.contribution_scale.calc(person('salary', period))")).

%   A value a case may give, after the date guards of a rule in force for a
%   period, is still the rule's given value (a PolicyEngine-US twin's
%   snap_max_allotment was refused for it); a value another variable gives
%   in words is a text, and the largest of the members' texts is the first
%   member's (numpy has no maximum of words).
test(given_after_date_guards_and_text_values) :-
    T = "the target language is: prolog.

the functions are:
    the calculation date is *a date*; scenario element.

the templates are:
    *a person* is a member of *a household*.
    the allotment of *a household* is *an amount*.
    the allotment given of *a household* is *an amount*; scenario element.
    the region of *a household* is *a text*.
    the member region of *a person* is *an amount*.
    the main region of *a household* is *a text*.

the knowledge base snapish includes:

the member region of a person is an amount N if
    the person is a member of a household
    and the region of the household is N.

the allotment of a household is an amount N if
    1900-01-01 <= the calculation date
    and the calculation date <= 2026-09-30
    and the allotment given of the household is N
        otherwise the household is a household
        and N = 10.

the main region of a household is a text T if
    the household is a household
    and T is the maximum of each K such that
        a person is a member of the household
        and the member region of the person is an amount K.

the allotment of a household is an amount N if
    2026-10-01 <= the calculation date
    and the allotment given of the household is N
        otherwise the household is a household
        and N = 20.

scenario one is:
    the calculation date is 2025-01-01.
    household_1 is a household.
    the region of household_1 is \"CONTIGUOUS_US\".
    person_1 is a person.
    person_1 is a member of household_1.
    q expects answers [\"the allotment of household_1 is 10\"].
    r expects answers [\"the main region of household_1 is CONTIGUOUS_US\"].

query r is:
    the main region of which household is which text.

query q is:
    the allotment of which household is which amount.
",
    le_kbs:load_text(T, KB),
    openfisca_module(KB, M, _),
    assertion(sub_string(M, _, _, _, "class member_region(Variable):\n    value_type = str")),
    assertion(sub_string(M, _, _, _, "household.value_from_first_person(household.members('member_region', period))")).

:- end_tests(openfisca_export).
