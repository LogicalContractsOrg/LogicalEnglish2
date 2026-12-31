/** <module> Tests of the RuleSpec translator (Phase 3a)

    Run from the root of the LE2 checkout, after fetch_sources.sh and
    prepare_root.py:

        ./myswipl.sh -q -g run_tests -t halt migration/rulespec/test_rulespec.pl

    The engine's answers are read from runs/ (rulespec_oracle.py writes
    them); the round-trip test is skipped when the engine has not been built
    (fetch_oracle.sh).
*/

:- module(test_rulespec, []).

:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(filesex)).
:- use_module('../le2_paths', [twins_dir/2]).
:- use_module(le2(le_kbs)).
:- use_module(le2(le_migration)).
:- use_module(rulespec_reader).
:- use_module(rulespec_twin).
:- use_module(rulespec_import).
:- use_module(rulespec_export).

:- dynamic dir/1.
:- prolog_load_context(directory, D), retractall(dir(_)), assertz(dir(D)).

twin_file(Group, Id, F) :-
    twins_dir(rulespec, Root), module_twin_name(Id, N),
    format(atom(F), '~w/~w/~w.le', [Root, Group, N]).

%   The fetched sources of RuleSpec (fetch_sources.sh, then prepare_root.py,
%   put rulespec-us in .cache/root/): the tests that read a module of the
%   corpus are skipped without it.
fetched(Id) :- module_file(Id, F), exists_file(F).

passes(File, Pass, Fail) :-
    runTestsFor(File, R0),
    ( R0 = test_file(_, Rs) -> true ; Rs = R0 ),
    aggregate_all(count, member(pass(_, _), Rs), Pass),
    length(Rs, All), Fail is All - Pass.

:- begin_tests(rulespec_reader).

test(formula_grammar) :-
    parse_formula("if household_size <= limit:\n    floor((cost * rate) + 0.5)\nelse:\n    0", T),
    T == if(cmp(=<, id(household_size), id(limit)), call(floor, [bin(+, bin(*, id(cost), id(rate)), num(0.5))]), num(0)).

test(precedence) :-
    parse_formula("a or b and not c", T),
    T == or(id(a), and(id(b), not(id(c)))),
    parse_formula("x - 2 * y + 1", T2),
    T2 == bin(+, bin(-, id(x), bin(*, num(2), id(y))), num(1)).

test(match_with_and_without_fallback) :-
    parse_formula("match n:\n  0 => 0.0765\n  1 => 0.34\n  _ => 0.45", T1),
    T1 == match(id(n), [num(0)-num(0.0765), num(1)-num(0.34)], num(0.45)),
    parse_formula("match n:\n  0 => a[0]\n  1 => a[1]", T2),
    T2 == match(id(n), [num(0)-index(a, num(0)), num(1)-index(a, num(1))], none).

test(table_and_aggregates) :-
    parse_formula("t[max(min(size, 8), 1)] + sum_where(member_of_household, income, counted)", T),
    T = bin(+, index(t, call(max, [call(min, [id(size), num(8)]), num(1)])),
            call(sum_where, [id(member_of_household), id(income), id(counted)])).

test(a_yaml_number_is_a_formula) :-
    parse_formula(150000.0, num(150000.0)).

test(closure_imports_first, [condition(fetched('us:statutes/7/2017/a'))]) :-
    module_closure('us:statutes/7/2017/a', Ms),
    findall(I, member(module(I, _), Ms), Ids),
    last(Ids, 'us:statutes/7/2017/a'),
    memberchk('us:policies/usda/snap/fy-2026-cola/maximum-allotments', Ids),
    nth1(P1, Ids, 'us:statutes/7/2014/e/2'), nth1(P2, Ids, 'us:statutes/7/2014/e/6/A'), P1 < P2.

test(path_identifier) :-
    path_module_id('/x/rulespec-us/us/statutes/7/2017/a.yaml', Id), Id == 'us:statutes/7/2017/a',
    path_module_id('/up/us-co/regulations/10-ccr-2506-1/4.207.3.yaml', Id2), Id2 == 'us-co:regulations/10-ccr-2506-1/4.207.3'.

%   library(yaml) fails, without a message, on a file of more than 17
%   anchors, and refuses an anchor on a scalar; the corpus's Medicaid
%   fixtures have 70 anchors and `<<` merges (rs_yaml_read/2).
test(yaml_anchors_aliases_and_merges) :-
    tmp_file_stream(text, F, O),
    format(O, "p: &jan 2026-01~nq: *jan~nl:~n", []),
    forall(between(1, 20, I), format(O, "  - &a~w~n    k~w: ~w~n", [I, I, I])),
    format(O, "m:~n  <<:~n    - *a3~n    - &b~n      k3: 99~n      z: 1~n  own: 2~nn:~n  <<: *b~n", []),
    close(O),
    rs_yaml_read(F, D), delete_file(F),
    get_dict(p, D, P), get_dict(q, D, Q), P == Q, Q == "2026-01",
    get_dict(l, D, L), length(L, 20), nth1(20, L, L20), get_dict(k20, L20, 20),
    get_dict(m, D, M), get_dict(k3, M, 3), get_dict(z, M, 1), get_dict(own, M, 2),
    get_dict(n, D, N), get_dict(k3, N, 99).

:- end_tests(rulespec_reader).

:- begin_tests(rulespec_twin).

test(wording) :-
    judgment_text(snap_eligible, 'Household', T1), T1 == "*a household* is snap eligible",
    judgment_text(household_fails_gross_income_standard, 'Household', T2), T2 == "*a household* fails gross income standard",
    judgment_text(snap_net_income_exceeds_poverty_line, 'Household', T3), T3 == "the snap net income of *a household* exceeds poverty line",
    words_of(is_a_member_if_eligible, W), W == [is, member, when, eligible].

test(snap_allotment_twin, [true(P-F == 17-0)]) :-
    twin_file(snap, 'us:statutes/7/2017/a', File), passes(File, P, F).

test(eitc_twin_reproduces_the_engine, [true(F == 0)]) :-
    twin_file(eitc, 'us:statutes/26/32', File), passes(File, P, F), P > 20.

test(no_residue_in_the_snap_twin, [condition(fetched('us:statutes/7/2017/a'))]) :-
    module_migration('us:statutes/7/2017/a', [], migration(_, _, Ledger, _)),
    \+ member(entry(_, _, residue, _, _, _), Ledger).

%   A French twin spells each word of a name as the source's own labels
%   spell it: openfisca-france calls a variable `credit_impot_logement` and
%   labels it *Crédit d'impôt pour le logement*, so the twin's sentence reads
%   *le crédit impôt logement*. A word the labels write oftener without its
%   accent keeps the name's own spelling (`controle` here).
test(a_french_twin_takes_the_accents_of_the_labels) :-
    tmp_file(rs, D), make_directory_path(D),
    atomic_list_concat([D, '/m.yaml'], F),
    setup_call_cleanup(open(F, write, O),
        format(O, "format: rulespec/v1~nmodule:~n  title: Impôt sur le revenu~nrules:~n  - name: credit_impot_logement~n    kind: derived~n    entity: FoyerFiscal~n    dtype: Money~n    source: Crédit d'impôt pour le logement, un crédit d'impôt de plus~n    versions:~n      - effective_from: '2020-01-01'~n        formula: taux_controle * 2~n  - name: taux_controle~n    kind: parameter~n    dtype: Decimal~n    source: Taux du controle (ce controle, un contrôle)~n    versions:~n      - effective_from: '2020-01-01'~n        formula: 0.5~n", []),
        close(O)),
    atom_concat('of:', F, Id),
    with_upload([Id-F], [],
                module_migration(Id, [language(fr)], migration(_, program(_, Items), _, _))),
    once(( member(template(_, T, _), Items), sub_atom(T, _, _, _, 'crédit impôt logement') )),
    once(( member(template(_, T2, _), Items), sub_atom(T2, _, _, _, 'taux controle') )),
    delete_directory_and_contents(D).

test(an_import_that_is_not_there_becomes_inputs) :-
    tmp_file(rs, D), make_directory_path(D),
    atomic_list_concat([D, '/m.yaml'], F),
    setup_call_cleanup(open(F, write, O),
        format(O, "format: rulespec/v1~nimports:~n  - us:statutes/99/no/such~nrules:~n  - name: pay~n    kind: derived~n    entity: Person~n    dtype: Money~n    versions:~n      - effective_from: '2020-01-01'~n        formula: base * 2~n", []),
        close(O)),
    atomic_list_concat([D, '/out'], Out),
    import_rulespec(F, Out, imported(LE, Notes)),
    exists_file(LE),
    once(( member(N, Notes), sub_string(N, _, _, _, "us:statutes/99/no/such") )),
    read_file_to_string(LE, Text, []),
    sub_string(Text, _, _, _, "the base of *a person* is"),
    delete_directory_and_contents(D).

%   A number a function gives, used as a condition, holds when it is not
%   zero (Python's rule): `not sum(member_of_famille.x)` in openfisca-france's
%   ppa_forfait_logement was residue, and with it the whole PPA.
test(a_function_value_as_a_condition) :-
    tmp_file(rs, D), make_directory_path(D),
    atomic_list_concat([D, '/m.yaml'], F),
    setup_call_cleanup(open(F, write, O),
        format(O, "format: rulespec/v1~nrules:~n  - name: rent~n    kind: input~n    entity: Person~n    dtype: Money~n  - name: fees~n    kind: input~n    entity: Person~n    dtype: Money~n  - name: owes_nothing~n    kind: derived~n    entity: Person~n    dtype: Judgment~n    versions:~n      - effective_from: '2020-01-01'~n        formula: not max(rent, fees)~n", []),
        close(O)),
    atomic_list_concat([D, '/out'], Out),
    import_rulespec(F, Out, imported(LE, _)),
    read_file_to_string(LE, Text, []),
    assertion(\+ sub_string(Text, _, _, _, "RESIDUE")),
    assertion(sub_string(Text, _, _, _, "owes nothing if")),
    assertion(sub_string(Text, _, _, _, "it is not the case that max(N, M) = 0")),
    delete_directory_and_contents(D).

%   A condition used as a number is 1 or 0 (Python's True is 1):
%   `min(1, a or b)` in openfisca-france's housing allowance was residue.
test(a_condition_as_a_number) :-
    tmp_file(rs, D), make_directory_path(D),
    atomic_list_concat([D, '/m.yaml'], F),
    setup_call_cleanup(open(F, write, O),
        format(O, "format: rulespec/v1~nrules:~n  - name: rent~n    kind: input~n    entity: Person~n    dtype: Money~n  - name: share~n    kind: derived~n    entity: Person~n    dtype: Money~n    versions:~n      - effective_from: '2020-01-01'~n        formula: min(1, rent > 100)~n", []),
        close(O)),
    atomic_list_concat([D, '/out'], Out),
    import_rulespec(F, Out, imported(LE, _)),
    read_file_to_string(LE, Text, []),
    assertion(\+ sub_string(Text, _, _, _, "RESIDUE")),
    assertion(sub_string(Text, _, _, _, "the share of a person is")),
    delete_directory_and_contents(D).

%   A sum over the subject's members names the subject first, even when a
%   value of the subject comes before it in the IR: the writer folds that
%   value into the calculation after the sum, and the sum would range over
%   every group of the members (RSA's resources, three times the value).
%   A citation "Title (address) — note": the document is the title, published
%   at the address, the note the rule's reason (review 3, O2).
test(a_cited_address_is_the_documents) :-
    retractall(rulespec_twin:doc_url(_, _)),
    rulespec_twin:cited("Alaska Adult Public Assistance (https://www.ssa.gov/a.pdf#page=1) — the package's default", P),
    assertion(P == [as_stated_in("Alaska Adult Public Assistance"), because("the package's default")]),
    rulespec_twin:statute_address("Alaska Adult Public Assistance", U),
    assertion(U == "https://www.ssa.gov/a.pdf#page=1"),
    rulespec_twin:cited("Alaska Adult Public Assistance (https://www.ssa.gov/other.pdf)", P2),
    assertion(P2 == [as_stated_in("Alaska Adult Public Assistance (https://www.ssa.gov/other.pdf)")]),
    retractall(rulespec_twin:doc_url(_, _)).

test(a_member_sum_names_its_subject_first) :-
    Sum = agg(sum, N, and(rs_member_of(I, S), rs_share(I, N)), K),
    assertion(rulespec_twin:aggregate_first(and(rs_benefits(S, V), and(Sum, M is V + K)), S)),
    %  a condition that names the subject before the sum is enough
    assertion(\+ rulespec_twin:aggregate_first(and(rs_eligible(S), and(Sum, M is K)), S)).

%   A parameter by a key with dated versions is a table with an "in force"
%   column, and one rule that looks the table up on the calculation date
%   (MigrationsRenewalPlan, R1); the export reads it back as the versions.
test(dated_versions_are_a_table_and_come_back) :-
    tmp_file(rs, D), make_directory_path(D),
    atomic_list_concat([D, '/m.yaml'], F),
    setup_call_cleanup(open(F, write, O),
        format(O, "format: rulespec/v1~nrules:~n  - name: allotment_table~n    kind: parameter~n    dtype: Money~n    indexed_by: household_size~n    versions:~n      - effective_from: '2024-10-01'~n        values:~n          1: 292~n          2: 536~n      - effective_from: '2025-10-01'~n        values:~n          1: 298~n          2: 546~n", []),
        close(O)),
    atomic_list_concat([D, '/out'], Out),
    import_rulespec(F, Out, imported(LE, _)),
    read_file_to_string(LE, Text, []),
    assertion(sub_string(Text, _, _, _, "household size | in force")),
    assertion(sub_string(Text, _, _, _, ">= 2024-10-01 and <= 2025-09-30 | 292")),
    assertion(sub_string(Text, _, _, _, "| >= 2025-10-01 ")),
    assertion(\+ sub_string(Text, _, _, _, "9999")),
    file_directory_name(LE, LD), le_kbs:load_text(Text, LD, KB),
    export_rulespec(KB, [text(Text)], exported(_, Y, _, _)),
    assertion(sub_string(Y, _, _, _, "effective_from: '2024-10-01'")),
    assertion(sub_string(Y, _, _, _, "effective_from: '2025-10-01'")),
    delete_directory_and_contents(D).

%   A `match` whose every arm reads a table at its own key is the look-up
%   of the table (R4); rules that all start on one day have no date guard,
%   and one constraint refuses a case dated earlier (R5), which the export
%   reads back as each version's start.
test(a_match_lookup_and_one_start) :-
    tmp_file(rs, D), make_directory_path(D),
    atomic_list_concat([D, '/m.yaml'], F),
    setup_call_cleanup(open(F, write, O),
        format(O, "format: rulespec/v1~nrules:~n  - name: rates~n    kind: parameter~n    dtype: Rate~n    indexed_by: child_count~n    versions:~n      - effective_from: '2026-01-01'~n        values:~n          0: 0.1~n          1: 0.3~n  - name: children~n    kind: input~n    entity: TaxUnit~n    dtype: Integer~n  - name: rate~n    kind: derived~n    entity: TaxUnit~n    dtype: Rate~n    versions:~n      - effective_from: '2026-01-01'~n        formula: |-~n          match children:~n              0 => rates[0]~n              1 => rates[1]~n", []),
        close(O)),
    Id = 'upload:r45',
    with_upload([Id-F], [], module_migration(Id, [functions(auto)], M)),
    atomic_list_concat([D, '/out'], Out), make_directory_path(Out),
    write_migration(M, Out, r45, report(LE, _, _, _)),
    read_file_to_string(LE, Text, []),
    assertion(sub_string(Text, _, _, _, "is the rates for the children of the tax unit.")),
    assertion(\+ sub_string(Text, _, _, _, "<= the calculation date")),
    assertion(sub_string(Text, _, _, _, "the calculation date < 2026-01-01")),
    le_kbs:load_text(Text, Out, KB),
    export_rulespec(KB, [text(Text)], exported(_, Y, _, _)),
    assertion(\+ sub_string(Y, _, _, _, "1900-01-01")),
    assertion(sub_string(Y, _, _, _, "effective_from: '2026-01-01'")),
    delete_directory_and_contents(D).

%   A derived relation (the engine's docs/rulespec.md example of a SNAP
%   unit, with a filter of two alternatives): test_fixtures/, whose three
%   cases Axiom's engine passed (1 December 2026, rulespec_oracle.py with
%   RULESPEC_ROOT=test_fixtures). The twin concludes the relation by a rule,
%   the filter written once and negated, so that a member eligible in two
%   ways counts once; the `member_relation` and the `entity` aliases name the
%   same relation and the household.
test(a_derived_relation_becomes_a_rule) :-
    dir(Here), atomic_list_concat([Here, '/test_fixtures/us/policies/test/derived.yaml'], F),
    Id = 'us:policies/test/derived',
    with_upload([Id-F], [], module_migration(Id, [], M)),
    M = migration(_, program(_, Items), _, _),
    once(( member(template(_, T1, []), Items), sub_atom(T1, _, _, _, 'is related to *a household* by snap unit') )),
    once(( member(template(_, T2, _), Items), sub_atom(T2, _, _, _, 'the snap unit size of *a household*') )),
    once(( member(template(_, T3, _), Items), sub_atom(T3, _, _, _, 'excluded from snap unit') )),
    tmp_file(rs, D), make_directory_path(D),
    write_migration(M, D, derived, report(File, _, _, fidelity(P, Fa, E, _))),
    P == 5, Fa == 0, E == 0,
    %  and back: a RuleSpec derived relation of the same source
    read_file_to_string(File, Text, []), le_kbs:load_text(Text, D, KB),
    export_files(KB, 'us:policies/logical-english/t', Out, _),
    sub_string(Out, _, _, _, "kind: derived_relation"),
    sub_string(Out, _, _, _, "source_relation: member_of_household"),
    delete_directory_and_contents(D).

%   The corpus's one module with a derived relation the engine compiles:
%   the applicant's household of 42 CFR 435.603(d), the candidate rows a
%   rule keeps (a relation between two persons).
test(medicaid_household_twin, [true(F == 0)]) :-
    twin_file(medicaid, 'us:policies/medicaid/magi_household_income_pipeline', File),
    passes(File, P, F), P >= 300.

:- end_tests(rulespec_twin).

:- begin_tests(rulespec_export).

engine_built :-
    dir(D), atomic_list_concat([D, '/.cache/engine-src/target/release/axiom-rules-engine'], E), exists_file(E).

test(export_of_the_snap_twin) :-
    twin_file(snap, 'us:statutes/7/2017/a', File),
    read_file_to_string(File, Text, []), file_directory_name(File, Dir),
    le_kbs:load_text(Text, Dir, KB),
    applies_rulespec(KB),
    export_files(KB, 'us:policies/logical-english/t', M, T),
    sub_string(M, _, _, _, "  - name: snap_regular_month_allotment"),
    sub_string(M, _, _, _, "max(snap_allotment_before_minimum, snap_minimum_monthly_allotment)"),
    sub_string(M, _, _, _, "indexed_by: household_size"),
    sub_string(T, _, _, _, "us:policies/logical-english/t#snap_regular_month_allotment: 182").

test(a_value_under_conditions_only_is_refused) :-
    Text = "the target language is: prolog.\n\nthe templates are:\n    the pay of *a person* is *an amount*.\n    the base of *a person* is *an amount*.\n    *a person* is employed.\n\nthe knowledge base t includes:\n\nthe pay of a person is an amount if\n    the person is employed\n    and the base of the person is a base\n    and the amount = the base * 2.\n",
    le_kbs:load_text(Text, '.', KB),
    check_rulespec(KB, [], Problems),
    member(problem(_, M), Problems), sub_string(M, _, _, _, "only under conditions"), !.

test(round_trip_on_the_engine, [condition(engine_built)]) :-
    dir(D), atomic_list_concat([D, '/runs/roundtrip.txt'], R),
    exists_file(R), read_file_to_string(R, S, []),
    sub_string(S, _, _, _, "the engine disagrees or fails: 0").

%   Facts about the things a program decides on (an L4 twin's `the age of
%   alice is 25.`) are those things' data, not a lookup table keyed by them:
%   the export was refused with "a value no condition gives"
%   (testing/migration_smoke).
test(facts_about_subjects_are_inputs) :-
    T = "the target language is: prolog.

the functions are:
    the age of *an applicant* is *a number*.

the templates are:
    *an applicant* is an adult.

the knowledge base adults includes:

an applicant is an adult if
    the age of the applicant >= 18.

the age of alice is 25.
the age of charlie is 16.
",
    le_kbs:load_text(T, KB),
    check_rulespec(KB, [text(T)], Ps),
    assertion(Ps == []).

%   A decision table of values is an indexed parameter (MigrationsRenewalPlan
%   §8, step 2.8): until December 2026 a program with a table was refused.
test(decision_table_is_an_indexed_parameter) :-
    T = "the target language is: prolog.

the templates are:
    the rate for a household of *a size* is *a number* under table rates.
    the allotment of *a household* is *an amount*.
    the size of *a household* is *a number*.

the knowledge base snap includes:

the table rates is, with first match:
    size | number
    1    | 298
    2    | 546

the allotment of a household is an amount if
    the size of the household is a size
    and the rate for a household of the size is the amount under table rates.
",
    le_kbs:load_text(T, KB),
    export_rulespec(KB, [text(T)], exported(_, Y, _, _)),
    assertion(sub_string(Y, _, _, _, "indexed_by: size")),
    assertion(sub_string(Y, _, _, _, "2: 546")).

%   A table of first match whose rows have conditions on two inputs (the
%   writer's ladder_tables(true), a Catala definition by date and residence):
%   the rule that looks it up becomes the chain of its rows
%   (distribute_tables/2); it was refused as a relation of three places.
test(a_table_with_conditions_becomes_a_chain) :-
    T = "the target language is: prolog.

the functions are:
    the current date is *a date*; scenario element.
    the residence is *a code*; scenario element.
    the hourly wage is *an amount*.

the templates are:
    the wage for *a date* and *a code* is *an amount* under table wages.

the knowledge base smic includes:

the table wages is, with first match:
    current date | residence  | wage
    < 2020-01-01 | \"Mayotte\" | 7.57
    < 2020-01-01 | any        | 10.03
    any          | any        | 10.15

the hourly wage is an amount if
    the wage for the current date and the residence is the amount under table wages.
",
    le_kbs:load_text(T, KB),
    check_rulespec(KB, [text(T)], Problems),
    assertion(Problems == []),
    export_rulespec(KB, [text(T)], exported(_, Y, _, _)),
    assertion(sub_string(Y, _, _, _, "10.15")).

%   A rule the writer made of a group it could not write in core LE
%   (hoist_blocks/4) is unfolded where it is used (unfold_groups/3); as a
%   relation it gave a value no condition gives (a PolicyEngine-UK twin).
test(the_writers_group_rule_is_unfolded) :-
    T = "the target language is: prolog.

the templates are:
    the capital of *a household* is *an amount*.
    the reported capital of *a household* is *an amount*.
    condition 1 of the capital holds for *a household* and *a thing*.

the knowledge base cap includes:

the capital of a household is an amount N if
    condition 1 of the capital holds for the household and N.

condition 1 of the capital holds for a household and a thing T if
    the reported capital of the household is an amount M
    and T = M * 2.
",
    le_kbs:load_text(T, KB),
    check_rulespec(KB, [text(T)], Problems),
    assertion(Problems == []).

:- end_tests(rulespec_export).
