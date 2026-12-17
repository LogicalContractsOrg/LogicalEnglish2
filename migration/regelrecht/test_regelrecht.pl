/** <module> Tests of the RegelRecht translator (Phase 3d, first cut of 8 December 2026)

    Run from the root of the LE2 checkout:

        ./myswipl.sh -q -g run_tests -t halt migration/regelrecht/test_regelrecht.pl

    The reader and Gherkin tests need fetch_sources.sh (they are skipped
    without the pinned corpus); the engine tests need fetch_oracle.sh (skipped
    without the `evaluate` binary); the BDD runner tests need
    `fetch_oracle.sh bdd` (skipped without the runner).
*/
:- module(test_regelrecht, []).

:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(process)).
:- use_module('../le2_paths', []).
:- use_module(le2(le_kbs)).
:- use_module(corpus).
:- use_module(rr_reader).
:- use_module(rr_gherkin).
:- use_module(rr_oracle).
:- use_module(rr_export).
:- use_module(rr_bdd).
:- use_module(rr_twin).
:- use_module(rr_import).

twin('/examples/migration/regelrecht/burgerlijk_wetboek_boek_5/erfgrens_2024-01-01.le').

twin_file(F) :- le2_paths:le2_dir(D), twin(T), atom_concat(D, T, F).

have_corpus :- corpus_dir(D), exists_directory(D).
have_engine :- catch(engine_path(_), _, fail).
have_runner :- catch(bdd_runner(_), _, fail).

:- begin_tests(regelrecht).

test(twin_passes_its_scenarios) :-
    twin_file(F),
    le_kbs:runTestsFor(F, R),
    R = test_file(_, Results),
    forall(member(X, Results), X = pass(_, _)).

test(reader_reads_every_law_file, [condition(have_corpus)]) :-
    law_files(Fs), length(Fs, N), N >= 100,
    op_census(Fs, census(N, [], _, _)).

test(gherkin_reads_every_feature, [condition(have_corpus)]) :-
    feature_files(Fs), Fs \== [],
    forall(member(F, Fs), feature_file(F, _)).

test(export_writes_ifs) :-
    twin_file(F),
    read_file_to_string(F, Text, []),
    le_kbs:load_text(Text, _, KB),
    export_regelrecht(KB, le_erfgrens, Yaml, Feature),
    sub_string(Yaml, _, _, _, "output: compensability"),
    sub_string(Yaml, _, _, _, "operation: GREATER_THAN"),     % dates compared directly
    sub_string(Feature, _, _, _, "Scenario: no_summons").

test(export_runs_on_the_engine, [condition(have_engine)]) :-
    twin_file(F),
    tmp_file(rr, Base),
    export_file(F, le_erfgrens, Base),
    atom_concat(Base, '.yaml', Y), atom_concat(Base, '.feature', Fe),
    check_feature(Y, Fe, Rs),
    summary(Rs, counts(21, 0, 0, 0)).

test(export_check_refuses_other_shapes) :-
    Text = "the target language is: prolog.\n\nthe templates are:\n    the fee of *a person* is *an amount*.\n\nthe knowledge base k includes:\n\nthe fee of alice is an amount A if A = 5.\n\nscenario s is:\n    q expects answers [\"the fee of alice is 5\"].\n\nquery q is:\n    the fee of which person is which amount.\n",
    le_kbs:load_text(Text, _, KB),
    check_regelrecht(KB, [], Problems),
    member(problem(_, M), Problems), sub_string(M, _, _, _, "a rule about a particular thing"), !.

test(decision_table_and_several_customers_on_the_engine, [condition(have_engine)]) :-
    le2_paths:le2_dir(D), atom_concat(D, '/examples/regulatory/otherwise_table.le', F),
    tmp_file(rr, Base),
    export_file(F, le_program, Base),
    atom_concat(Base, '.feature', Fe), read_file_to_string(Fe, Feature, []),
    sub_string(Feature, _, _, _, "Scenario: three_customers_cy"),      % a scenario a customer
    atom_concat(Base, '.yaml', Y),
    check_feature(Y, Fe, Rs),
    summary(Rs, counts(6, 0, 0, 0)).

test(export_check_passes_the_twin) :-
    twin_file(F),
    read_file_to_string(F, Text, []),
    le_kbs:load_text(Text, _, KB),
    check_regelrecht(KB, [], []).

test(rulespec_twin_runs_on_the_engine, [condition(have_engine)]) :-
    le2_paths:le2_dir(D), atom_concat(D, '/examples/migration/rulespec/snap/us_statutes_7_2014_a.le', F),
    tmp_file(rr, Base),
    export_file(F, le_program, Base),
    atom_concat(Base, '.yaml', Y), atom_concat(Base, '.feature', Fe),
    check_feature(Y, Fe, Rs),
    summary(Rs, counts(12, 0, 0, 0)).

test(relation_as_foreach_on_the_engine, [condition(have_engine)]) :-
    le2_paths:le2_dir(D), atom_concat(D, '/examples/migration/rulespec/snap/us_statutes_7_2012_j.le', F),
    tmp_file(rr, Base),
    export_file(F, le_program, Base),
    atom_concat(Base, '.yaml', Y), atom_concat(Base, '.feature', Fe),
    read_file_to_string(Y, Yaml, []), sub_string(Yaml, _, _, _, "operation: FOREACH"),
    check_feature(Y, Fe, Rs),
    summary(Rs, counts(2, 0, 0, 0)).

test(gherkin_reads_the_step_forms, [condition(have_corpus)]) :-
    corpus_dir(R),
    atom_concat(R, '/corpus/regulation/nl/wet/participatiewet/scenarios/kostendelersnorm.feature', F),
    feature_file(F, feature(_, _, [scenario(_, _, Steps)|_])),
    memberchk(params(["leeftijd"-"35"]), Steps),                       % an unquoted value
    memberchk(params(["medebewoners"-collection([_, _, _])]), Steps).  % a collection

test(corpus_scenarios_the_same_on_evaluate, [condition(have_engine)]) :-
    corpus_dir(R),
    atom_concat(R, '/corpus/demo/regulation/nl/archiefwet/scenarios/archiefwet_NATIONAAL_ARCHIEF-2024-06-01.feature', F),
    corpus_law_file("archiefwet/overbrenging", "2024-06-01", LF),
    check_feature(LF, F, Rs),                     % several outputs a step; each step its own law
    summary(Rs, counts(S, 0, 0, _)), S > 20.

test(an_array_parameter_as_a_json_cell_on_the_runner, [condition(have_runner)]) :-
    le2_paths:le2_dir(D), atom_concat(D, '/examples/migration/rulespec/miniature/us_policies_test_derived.le', F),
    tmp_file(rr, Base),
    export_file(F, le_program, Base),
    atom_concat(Base, '.yaml', Y), atom_concat(Base, '.feature', Fe),
    bdd_check_law(Y, Fe, Rs),
    Rs = [_|_], forall(member(bdd(_, _, _, St), Rs), St == passed).

test(an_article_per_cited_document_on_the_engine, [condition(have_engine)]) :-
    le2_paths:le2_dir(D), atom_concat(D, '/examples/migration/rulespec/snap/us_policies_usda_snap_fy_2024_cola_deductions.le', F),
    tmp_file(rr, Base),
    export_file(F, le_program, Base),
    atom_concat(Base, '.yaml', Y), atom_concat(Base, '.feature', Fe),
    read_file_to_string(Y, Yaml, []),
    sub_string(Yaml, _, _, _, "  - number: '7 USC 2012(j)'"),
    sub_string(Yaml, _, _, _, "legal_basis: {article: 'USDA SNAP FY 2024 cost-of-living adjustments'}"),
    sub_string(Yaml, _, _, _, "source:\n              output: "),          % one article reads another's output
    check_feature(Y, Fe, Rs),
    summary(Rs, counts(18, 0, 0, 0)).

test(an_article_per_document_and_locator) :-
    Text = "the target language is: prolog.\n\nthe templates are:\n    the rate is *a number*.\n    the allowance of *a person* is *an amount*.\n    the income of *a person* is *an amount*.\n\nthe knowledge base k includes:\n\nrule rate with provenance the Allowance Act at section 2, confer \"The rate is a tenth of the income\":\nthe rate is 10.\n\nrule allowance with provenance the Allowance Act at section 3:\nthe allowance of a person is an amount A\n    if the income of the person is an amount I\n    and the rate is a number R\n    and A = I / R.\n\nscenario s is:\n    the income of bob is 500.\n    q expects answers [\"the allowance of bob is 50\"].\n\nquery q is:\n    the allowance of which person is which amount.\n",
    le_kbs:load_text(Text, _, KB),
    export_regelrecht(KB, allowance, Yaml, _),
    sub_string(Yaml, _, _, _, "  - number: 'section 3'"),
    sub_string(Yaml, _, _, _, "legal_basis: {law: 'the Allowance Act', article: 'section 3'}"),
    sub_string(Yaml, _, _, _, "the Allowance Act, section 3").

test(a_law_lowered_for_the_twin_builder, [condition(have_corpus)]) :-
    rr_oracle:corpus_law_file("zvw/werkgeversbijdrage", "2024-06-01", F),
    lower_law(F, 'rr:zvw/werkgeversbijdrage', Module, tests(Cases, 0)),
    get_dict(rules, Module, Rules),
    member(R, Rules), get_dict(name, R, N), atom_string(N, "zvw_werkgeversbijdrage_in_eurocent"), !,
    R.versions = [V], sub_string(V.formula, _, _, _, "round("),
    length(Cases, 10).

test(the_built_twins_pass_their_scenarios) :-
    le2_paths:twins_dir(regelrecht, D),
    forall(member(T, ['demo/zvw_werkgeversbijdrage_2024-01-01.le',
                      'demo/besluit_kerninstallaties_2024-01-01.le',
                      'demo/werkloosheidswet_2025-01-01.le']),          % (one that includes seven twins)
           ( atomic_list_concat([D, '/', T], F),
             le_kbs:runTestsFor(F, test_file(_, Results)),
             Results = [_|_], forall(member(X, Results), X = pass(_, _)) )).

%   Each twin that includes others has a lock file: the sha256 of the text
%   of each twin it includes when it was built. A twin that changed since
%   (rebuilt, or edited by hand) without the twins that include it is found
%   here.
test(the_included_twins_match_their_locks) :-
    le2_paths:twins_dir(regelrecht, D0), atom_concat(D0, '/demo', D1),     % (the central corpus's twins, and demo/)
    findall(D-L, ( member(D, [D0, D1]), directory_files(D, Es), member(E, Es), sub_atom(E, _, _, 0, '.includes.lock'),
                   atomic_list_concat([D, '/', E], L) ), Locks),
    Locks = [_|_],
    forall(( member(D-L, Locks), read_file_to_string(L, Text, []), split_string(Text, "\n", "", Lines),
             member(Line, Lines), Line \== "", \+ sub_string(Line, 0, 1, _, "#") ),
           (   split_string(Line, " ", " ", [H, File]),
               atomic_list_concat([D, '/', File], F),
               rr_twin:file_sha256(F, H1), atom_string(H1, H)
           ->  true
           ;   format(user_error, "~w: ~w no longer matches~n", [L, Line]), fail
           )).

%   File ▸ Open of a RegelRecht law file, with its scenarios, zipped: the
%   twin opens, and its scenarios pass.
test(file_open_a_law_with_its_scenarios, [condition(have_corpus)]) :-
    corpus_dir(R),
    atom_concat(R, '/corpus/demo/regulation/nl/zvw/werkgeversbijdrage', LawDir),
    tmp_file(rrimp, Tmp), atomic_list_concat([Tmp, '/zvw/scenarios'], SD), make_directory_path(SD),
    atomic_list_concat([LawDir, '/BELASTINGDIENST-2024-01-01.yaml'], LF), atomic_list_concat([Tmp, '/zvw/BELASTINGDIENST-2024-01-01.yaml'], LT),
    copy_file(LF, LT),
    atomic_list_concat([LawDir, '/scenarios/zorgverzekeringswet_BELASTINGDIENST-2024-01-01.feature'], FF),
    atomic_list_concat([SD, '/z.feature'], FT), copy_file(FF, FT),
    atomic_list_concat([Tmp, '/out'], Out), make_directory_path(Out),
    rr_import:detect_regelrecht(LT),
    atomic_list_concat([Tmp, '/zvw'], In),
    rr_import:import_regelrecht(In, Out, imported(LE, Notes)),
    Notes = [N1|_], sub_string(N1, _, _, _, "20 pass 0 fail"),
    le_kbs:runTestsFor(LE, test_file(_, Results)), length(Results, 20),
    forall(member(X, Results), X = pass(_, _)).

%   A twin that includes other twins is refused by the exporter (it would
%   write the included laws' values as parameters), and File ▸ Export's
%   check says so (guru review, recommendation 5).
test(export_refuses_a_twin_that_includes_others) :-
    le2_paths:twins_dir(regelrecht, D),
    atomic_list_concat([D, '/demo/kieswet_2024-01-01.le'], F),
    tmp_file(rrx, Out),
    catch(( export_file(F, le_program, Out), R = exported ), error(rr_export_refused(Ps), _), R = refused(Ps)),
    R = refused(Ps), member(problem(includes, _), Ps),
    read_file_to_string(F, Text, []), le_kbs:load_text(Text, F, KB),
    check_regelrecht(KB, [], Problems), Problems = [_|_].

%   ROUND, CEIL and FLOOR keep their precision (guru review,
%   recommendation 9): 2 decimals, and -2 (eurocents to whole euros).
test(rounding_keeps_its_precision) :-
    b_setval(rr_field_type, none),
    rr_reader:expr(_{operation: "ROUND", value: 34.666, precision: 2}, E1), rr_twin:formula(E1, T1),
    T1 == "(round(34.666 * 100) / 100)",
    rr_reader:expr(_{operation: "CEIL", value: 197251, precision: -2}, E2), rr_twin:formula(E2, T2),
    T2 == "(ceil(197251 / 100) * 100)",
    rr_reader:expr(_{operation: "ROUND", value: 3.5}, E3), rr_twin:formula(E3, T3), T3 == "round(3.5)".

%   A law read twice with different parameters is not one value (guru
%   review, recommendation 1, finding 1): the AOW twin reads the partner's
%   age as an input of its own, so an applicant born in 1965 with a partner
%   born in 1955 is not entitled at 1 March 2025 (RegelRecht's engine:
%   false), and no twin has a rule that makes the partner's bsn the case's.
test(a_partner_is_not_the_applicant) :-
    le2_paths:twins_dir(regelrecht, D),
    atomic_list_concat([D, '/demo/algemene_ouderdomswet_2024-01-01.le'], F),
    read_file_to_string(F, T0, []),
    sub_string(T0, B, _, _, "\nscenario "), sub_string(T0, 0, B, _, Head),
    string_concat(Head, "\nscenario aow_partner is:\n    the calculation date is 2025-03-01.\n    the bsn is 999993653.\n    the geboortedatum is 1965-01-01.\n    the partner bsn is 999990019.\n    the partner geboortedatum is 1955-01-01.\n    the partner leeftijd is 70.\n    the woonperiodes is 40.\n    the verzekerde jaren is 40.\n    q expects answers [].\n\nquery q is:\n    the rule algemene ouderdomswet voldoet aan voorwaarden holds.\n", Text),
    atomic_list_concat([D, '/demo/aow_partner_probe.le'], Probe),          % (beside the twins it includes)
    setup_call_cleanup(( open(Probe, write, S, [encoding(utf8)]), write(S, Text), close(S) ),
        le_kbs:runTestsFor(Probe, test_file(_, Results)),
        delete_file(Probe)),
    Results = [_|_], forall(member(X, Results), X = pass(_, _)),
    forall(( directory_member(D, Le, [extensions([le]), recursive(true)]), read_file_to_string(Le, LT, []) ),
           \+ sub_string(LT, _, _, _, "the bsn is a text if\n    the partner bsn is the text")).

%   What the way back writes is accepted by RegelRecht's schema (guru
%   review, recommendation 6): the excise twin and the step-0 twin, exported,
%   validate against schema/latest with jsonschema (validate_schema.py).
have_schema :- corpus_dir(R), atom_concat(R, '/schema/latest/schema.json', S), exists_file(S),
    catch(( process_create(path(python3), ['-c', 'import jsonschema, yaml'], [process(P)]), process_wait(P, exit(0)) ), _, fail).

test(exports_validate_against_the_schema, [condition(have_schema)]) :-
    corpus_dir(R), atom_concat(R, '/schema/latest/schema.json', Schema),
    le2_paths:twins_dir(regelrecht, D),
    tmp_file(rrs, Tmp), make_directory(Tmp),
    forall(member(T-B, ['demo/wet_op_de_accijns_accijnsplicht_alcohol_2024-01-01.le'-acc, 'burgerlijk_wetboek_boek_5/erfgrens_2024-01-01.le'-erf]),
           ( atomic_list_concat([D, '/', T], F), atomic_list_concat([Tmp, '/', B], Out),
             export_file(F, le_program, Out) )),
    atomic_list_concat([Tmp, '/acc.yaml'], Y1), atomic_list_concat([Tmp, '/erf.yaml'], Y2),
    module_property(test_regelrecht, file(TF)), file_directory_name(TF, Here),
    atomic_list_concat([Here, '/validate_schema.py'], V),
    process_create(path(python3), [V, Schema, Y1, Y2], [stdout(pipe(Out1)), process(P)]),
    read_string(Out1, _, Report), close(Out1), process_wait(P, Status),
    (   Status == exit(0) -> true ; format(user_error, "~s", [Report]), fail ).

%   Unknown is not no (guru review, recommendation 3, finding 3): a Dutch
%   voter of 35 living in Aruba, ingezetenschapsduur and public service not
%   given. RegelRecht: heeft_stemrecht is unknown. The twin answers neither
%   the exception nor its "no", so not heeft stemrecht either; a resident of
%   the Netherlands has the exception's "no".
%   RegelRecht's unknown as LE's conditional answers (the user's choice,
%   17 December 2026): a yes-or-no input the law negates or compares with
%   false, and never tests for null, is assumable. kieswet's Aruba voter
%   with public service not stated: the answer to *heeft stemrecht* rests
%   on public service, and so do the exception and its "no", each the
%   other way round; a case that states public service false is answered
%   outright.
test(unknown_is_a_conditional_answer) :-
    le2_paths:twins_dir(regelrecht, D),
    atomic_list_concat([D, '/demo/kieswet_2024-01-01.le'], F),
    read_file_to_string(F, T0, []),
    sub_string(T0, B, _, _, "\nscenario "), sub_string(T0, 0, B, _, Head),
    W = "the rule werkzaam in nederlandse openbare dienst holds",
    format(string(Sc), "\nscenario aruba is:\n    the calculation date is 2025-03-15.\n    the bsn is 999993653.\n    the geboortedatum is 1990-01-01.\n    the land verblijf is \"ARUBA\".\n    the nationaliteit is \"NEDERLANDS\".\n    the verkiezingsdatum is 2025-10-29.\n    q1 expects answers [\"the rule heeft stemrecht holds\"] and unknowns [\"~w\"].\n    q2 expects answers [\"the rule uitzondering caribisch nederland van toepassing holds\"] and unknowns [\"it is not the case that ~w\"].\n    q3 expects answers [\"the rule not uitzondering caribisch nederland van toepassing holds\"] and unknowns [\"~w\"].\n\nscenario aruba_not_in_service is:\n    the calculation date is 2025-03-15.\n    the bsn is 999993653.\n    the geboortedatum is 1990-01-01.\n    the land verblijf is \"ARUBA\".\n    the nationaliteit is \"NEDERLANDS\".\n    the verkiezingsdatum is 2025-10-29.\n    it is not the case that ~w.\n    q1 expects answers [].\n    q2 expects answers [\"the rule uitzondering caribisch nederland van toepassing holds\"].\n\nscenario netherlands is:\n    the calculation date is 2025-03-15.\n    the bsn is 999993653.\n    the geboortedatum is 1990-01-01.\n    the land verblijf is \"NLD\".\n    the nationaliteit is \"NEDERLANDS\".\n    the verkiezingsdatum is 2025-10-29.\n    q3 expects answers [\"the rule not uitzondering caribisch nederland van toepassing holds\"].\n\nquery q1 is:\n    the rule heeft stemrecht holds.\n\nquery q2 is:\n    the rule uitzondering caribisch nederland van toepassing holds.\n\nquery q3 is:\n    the rule not uitzondering caribisch nederland van toepassing holds.\n", [W, W, W, W]),
    string_concat(Head, Sc, Text),
    atomic_list_concat([D, '/demo/kieswet_aruba_probe.le'], Probe),
    setup_call_cleanup(( open(Probe, write, S, [encoding(utf8)]), write(S, Text), close(S) ),
        le_kbs:runTestsFor(Probe, test_file(_, Results)),
        delete_file(Probe)),
    length(Results, 6), forall(member(X, Results), X = pass(_, _)).

:- end_tests(regelrecht).
