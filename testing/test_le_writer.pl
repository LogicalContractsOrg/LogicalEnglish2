/** <module> The general LE writer (Migration IR -> LE), E1 of the migration roadmap

    InsurLE2/docs/migration/roadmap.md §4.2, §7.2; docs/dev/migration.md.

    Run with:  swipl -q -g run_tests -t halt testing/test_le_writer.pl
    (or via testing/run_tests.sh unit). The whole-corpus round trip is
    testing/le_writer_roundtrip.pl; a sample of it runs here.
*/

:- module(test_le_writer, []).

:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(time)).
:- use_module('../le_kbs').
:- use_module('../le_writer').
:- use_module('../le_migration').
:- use_module('le_writer_roundtrip').

%   Load a written document and run every expectation it carries.
text_results(Text, Results) :-
    le_kbs:set_le_issue_reporting(false),
    call_cleanup(le_kbs:load_text(Text, KB), le_kbs:set_le_issue_reporting(true)),
    findall(R, ( current_predicate(KB:le_expected/4), KB:le_expected(Q, S, A, U),
                 le_kbs:run_one_test(KB, test(Q, S, A, U), R) ), Results).

text_errors(Text, Errors) :-
    le_kbs:set_le_issue_reporting(false),
    call_cleanup(le_kbs:load_text(Text, KB), le_kbs:set_le_issue_reporting(true)),
    findall(T-D, ( current_predicate(KB:le_issue/6), KB:le_issue(error, T, D, _, _, _) ), Errors).

all_pass(Results) :- Results \== [], forall(member(R, Results), R = pass(_, _)).

:- begin_tests(le_writer_ir).

%   A program built from the IR alone: every body form the writer knows.
ir_program(program([kb(tax), comment("An IR test program.")], [
    template(income, "the income of *a taxpayer* is *an amount*", [undefined]),
    template(children, "the number of children of *a taxpayer* is *a number*", [undefined]),
    template(tax, "the tax of *a taxpayer* is *an amount*", []),
    template(pays, "*a taxpayer* pays *an amount* to *a person*", [undefined]),
    template(total, "the total paid by *a taxpayer* is *an amount*", []),
    template(happy, "*a person* is happy", [undefined]),
    template(exempt, "*a taxpayer* is exempt", []),
    template(member, "*a customer* is a member", [undefined]),
    template(student, "*a customer* is a student", [undefined]),
    template(rate, "the discount rate for *a customer* is *a rate*", []),
    template(customer, "*a customer* is a customer", [undefined]),
    template(share, "the share of *a taxpayer* is *an amount*", []),
    template(cost, "the shipping cost for a weight of *a number* kg is *a cost* under table shipping", []),
    template(parcel, "the parcel of *a customer* weighs *a number* kg", [undefined]),
    template(shipping, "the shipping cost for *a customer* is *a cost*", []),
    table(shipping, [policy(first)], [band, 'weight kg', cost],
          [[s, cond((=<)-1), 5], [m, cond(and((>)-1, (=<)-10)), 12], [l, cond((>)-10), 30]]),
    rule(tax(P, T), and(and(income(P, I), T is I * 0.2), not(and(children(P, N), N >= 2))),
         [label(tax_base), provenance([as_stated_in('the tax act'), at('section 1')])]),
    rule(tax(P2, T2), and(and(and(income(P2, I2), children(P2, N2)), N2 >= 2), T2 is I2 * 0.15),
         [label(tax_children)]),
    rule(total(P3, S3), and(income(P3, _), agg(sum, A3, pays(P3, A3, _), S3)), []),
    rule(exempt(P4), and(income(P4, _), forall(pays(P4, _, Q4), happy(Q4))), []),
    rule(rate(C5, R5), and(customer(C5), otherwise([and(member(C5), R5 = 20),
                                                  and(student(C5), R5 = 10),
                                                  R5 = 0])), []),
    rule(share(P6, S6), and(income(P6, I6), S6 is I6 // 3 + I6 mod 3), []),
    rule(shipping(C7, K7), and(parcel(C7, W7), cost(W7, K7)), []),
    residue(r1, [title("a plugin the translator could not read"),
                 source(javascript, "premium = base * factor(state);")]),
    scenario(one, [
        fact(income(ann, 1000), [as_stated_in('the return'), confer("1000")]),
        fact(income(bob, 1000)),
        fact(children(bob, 3)),
        fact(pays(ann, 10, cy)), fact(pays(ann, 5, dee)),
        fact(happy(cy)), fact(happy(dee)),
        fact(customer(ann)), fact(customer(bob)), fact(customer(cy)),
        fact(member(ann)), fact(student(ann)), fact(student(bob)),
        fact(parcel(ann, 0.5)), fact(parcel(bob, 4)), fact(parcel(cy, 40)),
        expects(taxes, [tax(ann, 200.0), tax(bob, 150.0)]),
        expects(totals, [total(ann, 15), total(bob, 0)]),
        expects(exemptions, [exempt(ann), exempt(bob)]),
        expects(rates, [rate(ann, 20), rate(bob, 10), rate(cy, 0)]),
        expects(shares, [share(ann, 334), share(bob, 334)]),
        expects(shipping, [shipping(ann, 5), shipping(bob, 12), shipping(cy, 30)])
    ], []),
    query(taxes, tax(_, _)),
    query(totals, total(_, _)),
    query(exemptions, exempt(_)),
    query(rates, rate(_, _)),
    query(shares, share(_, _)),
    query(shipping, shipping(_, _))
])).

test(ir_program_verifies_and_passes) :-
    ir_program(IR),
    le_write(IR, Text, Issues),
    \+ member(issue(error, _, _), Issues),
    text_errors(Text, Errors),
    assertion(Errors == []),
    text_results(Text, Results),
    assertion(all_pass(Results)).

test(ir_forms_are_the_current_language) :-
    ir_program(IR),
    le_write(IR, Text),
    % a decision table, an otherwise cascade, provenance trailers, a label
    assertion(sub_string(Text, _, _, _, "the table shipping is, with first match:")),
    assertion(sub_string(Text, _, _, _, "otherwise the customer is a student")),
    assertion(sub_string(Text, _, _, _, "rule tax_base with provenance the tax act at section 1:")),
    assertion(sub_string(Text, _, _, _, "1000, as stated in the return, confer \"1000\"")),
    assertion(sub_string(Text, _, _, _, "is the sum of each")),
    assertion(sub_string(Text, _, _, _, "for all cases in which")),
    assertion(sub_string(Text, _, _, _, "// 3 + ")),
    assertion(sub_string(Text, _, _, _, "% RESIDUE r1 BEGIN")),
    assertion(sub_string(Text, _, _, _, "%   | premium = base * factor(state);")).

%   A function (`the functions are:`, §2.4): its own section, and its value
%   written where it is used rather than in a condition of its own.
function_ir(program([kb(cups)], [
    template(expensive, "*a cup* is expensive", []),
    template(capacity, "the capacity of *a cup* is *a number* ml", [undefined]),
    function(price, "the price of *a cup* is *an amount*", []),
    rule(price(C, A), and(capacity(C, K), A is K / 10), []),
    rule(expensive(C2), and(capacity(C2, _), and(price(C2, P), le_gt(P, 10))), []),
    scenario(one, [ fact(capacity(mug, 200)), fact(capacity(thimble, 20)),
                    expects(dear, [expensive(mug)]) ], []),
    query(dear, expensive(_))
])).

test(a_function_is_a_section_and_is_used_compactly) :-
    function_ir(IR),
    le_write(IR, Text, Issues),
    assertion(\+ member(issue(error, _, _), Issues)),
    assertion(sub_string(Text, _, _, _, "the functions are:")),
    assertion(sub_string(Text, _, _, _, "the price of *a cup* is *an amount*")),
    %  the value where it is used, and no condition of its own
    assertion(sub_string(Text, _, _, _, "and the price of the cup > 10")),
    assertion(\+ sub_string(Text, _, _, _, "the price of the cup is an amount")),
    %  and it reads back: the program it wrote answers its own expectation
    text_errors(Text, Errors),
    assertion(Errors == []),
    text_results(Text, Results),
    assertion(all_pass(Results)).

%   A value that feeds a formula is written the compact way too: a function
%   applied is an arithmetic operand (§2.4), and the document reads back.
test(a_function_feeding_arithmetic_is_an_operand) :-
    le_write(program([kb(cups)], [
        template(dear, "*a cup* is dear", []),
        template(capacity, "the capacity of *a cup* is *a number* ml", [undefined]),
        function(price, "the price of *a cup* is *an amount*", []),
        rule(price(C0, A), and(capacity(C0, K), A is K / 10), []),
        rule(dear(C), and(capacity(C, _), and(price(C, P), le_gt(P * 2 + 1, 10))), []),
        scenario(one, [ fact(capacity(mug, 200)), fact(capacity(thimble, 20)),
                        expects(dear, [dear(mug)]) ], []),
        query(dear, dear(_))
    ]), Text, Issues),
    assertion(\+ member(issue(error, _, _), Issues)),
    assertion(sub_string(Text, _, _, _, "the price of the cup * 2 + 1 > 10")),
    assertion(\+ sub_string(Text, _, _, _, "the price of the cup is an amount")),
    text_errors(Text, Errors),
    assertion(Errors == []),
    text_results(Text, Results),
    assertion(all_pass(Results)).

%   But not when an input is a text: a formula with a text in it is not read
%   as a formula, so the condition that binds the value stays.
test(a_function_with_a_text_input_keeps_its_condition_in_arithmetic) :-
    le_write(program([kb(cups)], [
        template(dear, "*a cup* is dear", []),
        function(price, "the price of *a cup* is *an amount*", []),
        rule(dear(C), and(C = c, and(price("mug", P), le_gt(P * 2, 10))), [])
    ]), Text, Issues),
    assertion(\+ member(issue(error, _, _), Issues)),
    assertion(sub_string(Text, _, _, _, "the price of \"mug\" is an amount")).

%   A value used where WORDS FOLLOW the phrase keeps its condition: written
%   compactly, "the select recalled of the policy is in [...]" reads back as
%   the function's value being `in [...]`. Ten expectations of a Socotra twin
%   went that way before the writer knew it.
test(a_function_before_a_word_form_keeps_its_condition) :-
    le_write(program([kb(uw)], [
        template(note, "the note for *a policy* is *a text*", []),
        function(recalled, "the select recalled of *a policy* is *a value*", [undefined]),
        rule(note(P, "rejected"), and(recalled(P, V), le_is_in(V, ["Yes"])), [])
    ]), Text, Issues),
    assertion(\+ member(issue(error, _, _), Issues)),
    assertion(sub_string(Text, _, _, _, "the select recalled of the policy is a value")),
    assertion(\+ sub_string(Text, _, _, _, "the select recalled of the policy is in")).

%   Conditions that compact away are REMOVED, not replaced by `true`: a `true`
%   among a body's conditions is written as a condition named "true", which no
%   template declares. An OIPA twin lost six expectations that way.
test(compacted_conditions_leave_no_true) :-
    le_write(program([kb(dates)], [
        template(due, "the due date of *an activity* is *a date*", []),
        function(advanced, "the months advanced of *an activity* is *a number*", [undefined]),
        function(paid, "the paid to date of *an activity* is *a date*", [undefined]),
        rule(due(A, D), and(paid(A, P), and(advanced(A, N), le_is_months_after(D, N, P))), [])
    ]), Text, Issues),
    assertion(\+ member(issue(error, _, _), Issues)),
    assertion(\+ sub_string(Text, _, _, _, "    true")),
    assertion(sub_string(Text, _, _, _,
        "the date is the months advanced of the activity months after the paid to date of the activity")).

test(missing_template_is_reported) :-
    le_write(program([kb(x)], [template(p, "*a thing* is p", []), rule(p(X), q(X), [])]), _, Issues),
    assertion(memberchk(issue(error, no_template, _), Issues)).

test(variables_named_from_their_places) :-
    le_write(program([kb(x)], [template(mother, "*a person* is the mother of *a person*", []),
                               template(gm, "*a person* is a grandmother of *a person*", []),
                               rule(gm(A, C), and(mother(A, B), mother(B, C)), [])]), Text),
    assertion(sub_string(Text, _, _, _, "a person is a grandmother of a second person if")),
    assertion(sub_string(Text, _, _, _, "the person is the mother of a third person")),
    assertion(sub_string(Text, _, _, _, "and the third person is the mother of the second person.")).

test(constants_that_would_read_as_something_else_are_quoted) :-
    render_constant('a car', T1), assertion(T1 == '"a car"'),
    render_constant('012', T2), assertion(T2 == '"012"'),
    render_constant('the UK', T3), assertion(T3 == 'the UK'),
    render_constant(date(2021, 3, 9), T4), assertion(T4 == '2021-03-09'),
    %  a decimal is written with the digits that read back as it, no float noise
    le_writer:render_number(2256.46, T7), assertion(T7 == '2256.46'),
    le_writer:render_number(27077.49370354708, T8), assertion(T8 == '27077.49370354708'),
    render_constant(0.2, T5), assertion(T5 == '0.2').

test(multilingual_articles) :-
    le_write(program([kb(x), language(pt)],
                     [template(rica, "*uma pessoa* fica rica", []),
                      template(aposta, "*uma pessoa* aposta em *um número*", []),
                      rule(rica(P), aposta(P, _), [])]), Text),
    assertion(sub_string(Text, _, _, _, "a linguagem alvo é: prolog.")),
    assertion(sub_string(Text, _, _, _, "uma pessoa fica rica se")),
    assertion(sub_string(Text, _, _, _, "a pessoa aposta em um número.")).

test(numbered_body, [condition(current_predicate(le_extensions:parse_numbered_body/7))]) :-
    IR = program([kb(pension), extensions(true)], [
        template(eligible, "*a claimant* is eligible for a pension", []),
        template(poor, "*a claimant* is poor", [undefined]),
        template(sick, "*a claimant* is sick", [undefined]),
        template(other_income, "*a claimant* has another form of income", [undefined]),
        rule(eligible(C), or(poor(C), and(sick(C), not(other_income(C)))), [label(pension), numbered(true)]),
        scenario(sick, [fact(sick(ann)), expects(q, [eligible(ann)])], []),
        scenario(income, [fact(sick(ann)), fact(other_income(ann)), expects(q, [])], []),
        query(q, eligible(_))]),
    le_write(IR, Text),
    assertion(sub_string(Text, _, _, _, "a claimant is eligible for a pension if:")),
    assertion(sub_string(Text, _, _, _, "2.2. it is not the case that the claimant has another form of income.")),
    text_results(Text, Results),
    assertion(all_pass(Results)).

%   Without `extensions(true)` a numbered outline is written as a plain body.
test(numbered_body_needs_extensions) :-
    IR = program([kb(pension)], [
        template(eligible, "*a claimant* is eligible for a pension", []),
        template(poor, "*a claimant* is poor", [undefined]),
        template(sick, "*a claimant* is sick", [undefined]),
        template(other_income, "*a claimant* has another form of income", [undefined]),
        rule(eligible(C), or(poor(C), and(sick(C), not(other_income(C)))), [label(pension), numbered(true)]),
        scenario(sick, [fact(sick(ann)), expects(q, [eligible(ann)])], []),
        scenario(income, [fact(sick(ann)), fact(other_income(ann)), expects(q, [])], []),
        query(q, eligible(_))]),
    le_write(IR, Text, Issues),
    assertion(Issues == []),
    assertion(\+ sub_string(Text, _, _, _, "if:")),
    assertion(\+ sub_string(Text, _, _, _, "1.")),
    text_results(Text, Results),
    assertion(all_pass(Results)).

%   An `otherwise` cascade nested under `and` (a Socotra premium: a
%   discount on one channel) is core LE: written under the first condition
%   of its first alternative, whose guard is then the whole alternative.
test(nested_cascade_is_core_le) :-
    IR = program([kb(auto)], [
        template(value, "the value of *a vehicle* is *a number*", [undefined]),
        template(direct, "*a vehicle* is sold direct", [undefined]),
        template(premium, "the premium of *a vehicle* is *a number*", []),
        rule(premium(V, N), and(value(V, M), otherwise([and(direct(V), N = M * 0.9), N = M])), []),
        scenario(direct, [fact(value(car, 100)), fact(direct(car)), expects(q, [premium(car, 90.0)])], []),
        scenario(agent, [fact(value(car, 100)), expects(q, [premium(car, 100)])], []),
        query(q, premium(_, _))]),
    le_write(IR, Text, Issues),
    assertion(Issues == []),
    assertion(\+ sub_string(Text, _, _, _, "all of")),
    assertion(sub_string(Text, _, _, _, "    and the vehicle is sold direct\n        and the number is equal to N * 0.9\n        otherwise the number is equal to N.")),
    text_results(Text, Results),
    assertion(all_pass(Results)).

%   An alternative opening with a negation block is written under a plain
%   condition of its own moved to the front (the negation binds nothing);
%   one opening with an aggregate whose result the other condition reads
%   cannot be, and keeps the `all of` block of the extensions, reported.
test(negation_first_group_is_core_le) :-
    IR = program([kb(auto)], [
        template(value, "the value of *a vehicle* is *a number*", [undefined]),
        template(direct, "*a vehicle* is sold direct", [undefined]),
        template(big, "*a vehicle* is big", [undefined]),
        template(ok, "*a vehicle* is ok", []),
        rule(ok(V), or(big(V), and(not(and(direct(V), big(V))), value(V, _))), []),
        scenario(s, [fact(value(car, 100)), fact(direct(car)), fact(big(van)), expects(q, [ok(car), ok(van)])], []),
        query(q, ok(_))]),
    le_write(IR, Text, Issues),
    assertion(Issues == []),
    assertion(\+ sub_string(Text, _, _, _, "either")),
    assertion(sub_string(Text, _, _, _, "    or the value of the vehicle is a number\n        and it is not the case that\n")),
    text_results(Text, Results),
    assertion(all_pass(Results)).

%   A group whose first condition is an aggregate whose result the condition
%   after it reads cannot be opened by a plain condition of its own: core LE
%   has no shape for it where it stands, so it becomes a rule of its own and
%   its place becomes that rule's judgment (hoist_blocks/4). The `all of`
%   block of the extensions, which core LE cannot read, is gone, and so is
%   the remark that went with it.
test(aggregate_first_group_becomes_a_rule) :-
    IR = program([kb(auto)], [
        template(value, "the value of *a vehicle* is *a number*", [undefined]),
        template(big, "*a vehicle* is big", [undefined]),
        template(ok, "the fleet of *a vehicle* is large", []),
        rule(ok(V), or(big(V), and(agg(count, X, value(X, _), N),
                                   and(N > 2, value(V, _)))), []),
        scenario(three, [fact(value(car, 1)), fact(value(van, 2)), fact(value(bus, 3)),
                         expects(q, [ok(car), ok(van), ok(bus)])], []),
        query(q, ok(_))]),
    le_write(IR, Text, Issues),
    assertion(Issues == []),
    assertion(\+ sub_string(Text, _, _, _, "all of")),
    assertion(sub_string(Text, _, _, _, "condition 1 of the fleet holds for *a vehicle*")),
    text_errors(Text, Errors),
    assertion(Errors == []),
    text_results(Text, Results),
    assertion(all_pass(Results)).

%   An `otherwise` cascade followed by more conditions, in an alternative of
%   another cascade: as sibling lines, `A otherwise B` and then `and C` read
%   as `A otherwise (B and C)`, which skipped C for every case of A (the
%   writer did so, an OpenFisca income-tax rule and the round trip of a
%   program read from its text). The cascade is a unit there: in the
%   translators' list form the group becomes a rule of its own; in the form
%   read from text it is written as `or` with its guard.
test(cascade_followed_by_conditions_keeps_its_meaning) :-
    Ts = [template(unemployed, "*a person* is unemployed", [undefined]),
          template(low, "the low minimum is *a number*", [undefined]),
          template(high, "the high minimum is *a number*", [undefined]),
          template(salary, "the salary of *a person* is *a number*", [undefined]),
          template(allowance, "the allowance of *a person* is *a number*", [])],
    Ss = [scenario(s, [fact(low(10)), fact(high(20)), fact(unemployed(ann)), fact(salary(ann, 100)), fact(salary(bob, 100)),
                       expects(q, [allowance(ann, 110), allowance(bob, 120)])], []),
          query(q, allowance(_, _))],
    List = and(salary(P, S), otherwise([and(otherwise([and(unemployed(P), low(M)), high(M)]), N = S + M), N = 0])),
    append(Ts, [rule(allowance(P, N), List, [])|Ss], Items1),
    le_write(program([kb(a)], Items1), Text1, Issues1),
    assertion(Issues1 == []),
    assertion(\+ sub_string(Text1, _, _, _, "all of")),
    text_results(Text1, Results1),
    assertion(all_pass(Results1)),
    Or = and(salary(P2, S2), otherwise([and(or(and(unemployed(P2), low(M2)), and(not(and(unemployed(P2), low(M2))), high(M2))), N2 = S2 + M2), N2 = 0])),
    append(Ts, [rule(allowance(P2, N2), Or, [])|Ss], Items2),
    le_write(program([kb(a)], Items2), Text2, Issues2),
    assertion(Issues2 == []),
    text_results(Text2, Results2),
    assertion(all_pass(Results2)).

%   The same group in a program that has the extensions: the block stays,
%   with the remark that it needs them.
test(aggregate_first_group_keeps_the_block_with_extensions) :-
    IR = program([kb(auto), extensions(true)], [
        template(value, "the value of *a vehicle* is *a number*", [undefined]),
        template(big, "*a vehicle* is big", [undefined]),
        template(size, "the fleet size of *a vehicle* is *a number*", []),
        rule(size(V, N), or(and(big(V), N = 1), and(agg(count, X, value(X, _), N), N > 2)), [])]),
    le_write(IR, Text, _),
    assertion(sub_string(Text, _, _, _, "or all of\n        N is the count of each")).

test(scenario_header_with_a_locator_keeps_its_lines) :-
    le_write(program([kb(x)], [template(p, "*a thing* is p", [undefined]),
                               scenario(s1, [fact(p(a)), expects(q, [p(a)])],
                                        [as_stated_in("tests.xlsx"), at('case 3')]),
                               query(q, p(_))]), Text),
    assertion(sub_string(Text, _, _, _, "scenario s1 is, as stated in \"tests.xlsx\" at case 3:\n    a is p.")),
    text_results(Text, Results),
    assertion(all_pass(Results)).

test(comparison_of_an_arithmetic_operand_is_evaluated) :-
    le_write(program([kb(x)], [template(after, "block *a height* is at least *a number* blocks after block *a first height*", []),
                               rule(after(H, N, F), H - F >= N, []),
                               scenario(s, [expects(q, []), expects(r, [after(2000, 1000, 100)])], []),
                               query(q, after(1050, 1000, 100)),
                               query(r, after(2000, 1000, 100))]), Text),
    text_results(Text, Results),
    assertion(all_pass(Results)).

%   `L is the list of each X such that …` (29 September 2026), written from
%   the IR and from Prolog's findall/3, and an expected answer with a list
%   in it written as LE prints it, with commas.
test(list_aggregate_written_and_passes) :-
    IR = program([kb(lists)], [
        template(pays, "*a taxpayer* pays *an amount* to *a person*", [undefined]),
        template(payments, "the payments of *a taxpayer* are *a list*", []),
        rule(payments(P, L), agg(list, A, pays(P, A, _), L), []),
        scenario(one, [
            fact(pays(ann, 10, cy)), fact(pays(ann, 5, dee)),
            expects(lists, [payments(ann, [10, 5])])
        ], []),
        query(lists, payments(ann, _))
    ]),
    le_write(IR, Text),
    assertion(sub_string(Text, _, _, _, "is the list of each")),
    assertion(sub_string(Text, _, _, _, "[10, 5]")),
    text_results(Text, Results),
    assertion(all_pass(Results)),
    le_writer:prolog_body(findall(E, pays(ann, E, _), R), G),
    assertion(G = agg(list, _, _, R)).

%   German (Logisches Deutsch): a variable takes the article and the noun of
%   its template's place ("für einen Fall", "für den Fall", "des Falls"), a
%   name in a genitive place "von", and a condition its verb at the end;
%   the reader reads it back (MigrationsRenewalPlan review 3, U2).
test(german_articles_and_verb_last) :-
    le_write(program([language(de), kb(foerder)], [
        template(volljaehrig, "Antragsteller volljährig gilt für *einen Fall*", []),
        template(alter, "Alter des Antragstellers *eines Falls* ist *eine Zahl*", []),
        rule(volljaehrig(C), and(alter(C, N), le_ge(N, 18)), []),
        scenario(eins, [ fact(alter('Fall 1', 18)),
                         expects(q, [volljaehrig('Fall 1')]) ], []),
        scenario(zwei, [ fact(alter('Fall 1', 17)), expects(q, []) ], []),
        query(q, volljaehrig(_))
    ]), Text, Issues),
    le_i18n:set_le_language(default),
    assertion(\+ member(issue(error, _, _), Issues)),
    assertion(sub_string(Text, _, _, _, "Antragsteller volljährig gilt für einen Fall wenn\n    Alter des Antragstellers des Falls eine Zahl")),
    assertion(sub_string(Text, _, _, _, " ist\n    und ")),
    assertion(sub_string(Text, _, _, _, "Alter des Antragstellers von Fall 1 ist 18.")),
    text_errors(Text, Errors),
    assertion(Errors == []),
    text_results(Text, Results),
    le_i18n:set_le_language(default),
    assertion(all_pass(Results)).

%   The same in a function's phrase written in place: "Alter des
%   Antragstellers des Falls >= 18".
test(german_function_phrase_takes_the_places_article) :-
    le_write(program([language(de), kb(foerder2)], [
        template(volljaehrig, "Antragsteller volljährig gilt für *einen Fall*", []),
        function(alter, "Alter des Antragstellers *eines Falls* ist *eine Zahl*", []),
        rule(volljaehrig(C), and(alter(C, N), le_ge(N, 18)), []),
        scenario(eins, [ fact(alter('Fall 1', 18)), expects(q, [volljaehrig('Fall 1')]) ], []),
        query(q, volljaehrig(_))
    ]), Text, Issues),
    le_i18n:set_le_language(default),
    assertion(\+ member(issue(error, _, _), Issues)),
    assertion(sub_string(Text, _, _, _, "Alter des Antragstellers des Falls >= 18")),
    text_errors(Text, Errors),
    assertion(Errors == []),
    text_results(Text, Results),
    le_i18n:set_le_language(default),
    assertion(all_pass(Results)).

%   A negation that the other conditions make true is left out: "it is not
%   the case that (it is not the case that A or it is not the case that B)"
%   beside A and B (MigrationsRenewalPlan 2.5). One that is not implied stays.
test(implied_negation_left_out) :-
    le_write(program([kb(ages)], [
        template(old, "*a person* is old", []),
        template(age, "the age of *a person* is *a number*", []),
        template(limit, "the limit is *a number*", []),
        template(barred, "*a person* is barred", []),
        rule(old(P), and(not(or(not(age(P, A)), not(limit(L)))),
                          and(age(P, A), and(limit(L), and(le_gt(A, L), not(barred(P)))))), []),
        scenario(s, [ fact(age(bob, 80)), fact(limit(65)), expects(q, [old(bob)]) ], []),
        query(q, old(_))
    ]), Text, Issues),
    assertion(\+ member(issue(error, _, _), Issues)),
    assertion(\+ sub_string(Text, _, _, _, "it is not the case that\n")),
    assertion(sub_string(Text, _, _, _, "it is not the case that the person is barred")),
    text_errors(Text, Errors),
    assertion(Errors == []),
    text_results(Text, Results),
    assertion(all_pass(Results)).

:- end_tests(le_writer_ir).

:- begin_tests(le_writer_roundtrip).

%   LE -> knowledge base -> IR -> LE -> knowledge base, the same clauses.
roundtrips(File) :-
    le_writer_roundtrip:roundtrip_file(File, Outcome),
    assertion(Outcome == same).

test(citizenship) :- roundtrips('examples/moreExamples/citizenship.le').

%   B7: `extends`, the facts background and (given the program's text) the
%   comments above rules come back.
test(extends_background_and_comments, [setup(b7_dir(Dir)), cleanup(delete_directory_and_contents(Dir))]) :-
    forall(member(F-T, [ 'base.le'-"the target language is: prolog.\n\nthe templates are:\n    *a person* is young.\n\nthe knowledge base base includes:\n\na person is young if\n    the person is bob.\n",
                         'bg.le'-"the target language is: prolog.\n\nthe templates are:\n    *a thing* is a fruit.\n\nthe knowledge base bg includes:\n\napple is a fruit.\n" ]),
           ( atomic_list_concat([Dir, '/', F], P), setup_call_cleanup(open(P, write, S), write(S, T), close(S)) )),
    Main = "the target language is: prolog.\n\nthe knowledge base main extends base.\n\nthe facts background includes these resources:\n    bg.\n\nthe templates are:\n    *a person* is happy.\n\nthe knowledge base main includes:\n\n% Happy when young,\n% says the act.\na person is happy if\n    the person is young.\n\nquery q is:\n    which person is happy.\n",
    le_kbs:load_text(Main, Dir, KB),
    le_writer:kb_to_ir(KB, [text(Main)], IR),
    IR = program(H, _),
    assertion(memberchk(extends([base]), H)),
    assertion(memberchk(facts_background([bg]), H)),
    le_write(IR, Out),
    assertion(sub_string(Out, _, _, _, "the knowledge base main extends base.")),
    assertion(sub_string(Out, _, _, _, "the facts background includes these resources:\n    bg.")),
    assertion(sub_string(Out, _, _, _, "% Happy when young,\n% says the act.\na person is happy if")).

b7_dir(Dir) :- tmp_file(b7, Dir), make_directory(Dir).
test(otherwise_and_tables) :- roundtrips('examples/regulatory/otherwise_table.le').
test(tables_in_a_scenario) :- roundtrips('examples/regulatory/scenario_table.le').
test(provenance_views_scoped) :- roundtrips('examples/regulatory/eu261_integration.le').
% (a or b) and c is written with its alternative indented, so that it reads
% back the same and raises no or_then_and warning.
test(and_or_precedence) :- roundtrips('testing/fixtures/le/and_or_precedence.le').
test(aggregates) :- roundtrips('examples/moreExamples/domains/tax/sbpp_0.le').
test(portuguese) :- roundtrips('examples/pt/desconhecidos.le').
%   A program read back keeps its views and services (B7).
test(views_and_services) :-
    le_kbs:load('examples/regulatory/semantic_match.le', KB1, [skip_tests]),
    le_writer:kb_to_ir(KB1, program(H, _)),
    assertion(memberchk(services([service(matcher, 'stub:matcher', 'semantic matcher')]), H)),
    le_kbs:load('examples/migration/blawx/covid_test/covid_test.le', KB2, [skip_tests]),
    le_writer:kb_to_ir(KB2, program(_, Items)),
    memberchk(view('the act', Ss), Items),
    assertion(memberchk('the title is "Covid Test Rule, as Blawx encodes it".', Ss)),
    assertion(memberchk('the result can be flipped.', Ss)).
test(numbering, [condition(current_module(le_extensions))]) :-
    roundtrips('examples/moreExamples/language/extensions/numbering_test.le').

:- end_tests(le_writer_roundtrip).

:- begin_tests(prolog_to_le).

%   Plain Prolog to LE (§5.7): the translated program answers as Prolog does.
%   The expectations come from running the source — the scenario generator's
%   principle: the source's behaviour is the oracle.
prolog_oracle_ir(File, Queries, IR) :-
    prolog_file_to_ir(File, [kb(from_prolog), queries(Queries)], program(H, Items0)),
    % the source's own answers, by running it (its s(CASP) annotations aside)
    le_writer:read_prolog_terms(File, Terms),
    forall(( current_predicate(prolog_oracle_src:P/A), functor(Hd, P, A),
             \+ predicate_property(prolog_oracle_src:Hd, imported_from(_)) ),
           abolish(prolog_oracle_src:P/A)),
    forall(( member(C-_, Terms), \+ C = (:- _), \+ C = (#(_)) ),
           ( ( C = (Hd0 :- _) -> true ; Hd0 = C ),
             functor(Hd0, P0, A0), dynamic(prolog_oracle_src:P0/A0), assertz(prolog_oracle_src:C) )),
    findall(expects(QN, Answers),
            ( member(QN-G, Queries),
              findall(G, prolog_oracle_src:G, Answers0), sort(Answers0, Answers) ),
            Expects),
    append(Items0, [scenario(from_source, Expects, [])], Items),
    IR = program(H, Items).

test(family_answers_as_prolog) :-
    prolog_oracle_ir('testing/fixtures/prolog_to_le/family.pl',
                     [ancestors-ancestor(_, _), siblings-sibling(_, _), childless-childless(_),
                      adults-adult(_), gaps-grandparent_age_gap(_, _, _), counts-children_count(_, _)],
                     IR),
    le_write(IR, Text, Issues),
    \+ member(issue(error, _, _), Issues),
    text_results(Text, Results),
    assertion(all_pass(Results)).

test(scasp_pred_annotations_give_the_wording) :-
    prolog_oracle_ir('testing/fixtures/prolog_to_le/eligibility.pl', [eligible-eligible(_)], IR),
    le_write(IR, Text),
    assertion(sub_string(Text, _, _, _, "*a claimant* is eligible for the benefit")),
    assertion(sub_string(Text, _, _, _, "the income of *a claimant* is *an amount*")),
    text_results(Text, Results),
    assertion(all_pass(Results)).

%   `Z is max(X, Y)` (min, and either inside a formula or a comparison) is
%   written as LE's own arithmetic max and min (language.md §7, since
%   December 2026). The written rules compute what Prolog's max/min compute.
test(min_max_in_arithmetic_stay_arithmetic) :-
    min_max_program(H, Items),
    call_with_time_limit(20, le_write(program(H, Items), Text, Issues)),
    assertion(\+ member(issue(error, _, _), Issues)),
    assertion(sub_string(Text, _, _, _, "max(")),
    assertion(sub_string(Text, _, _, _, "min(")),
    assertion(\+ sub_string(Text, _, _, _, "the maximum of")),
    text_results(Text, Results),
    assertion(all_pass(Results)).

min_max_program(H, Items) :-
    Clauses = [ (bigger(X, Y, Z) :- num(X), num(Y), Z is max(X, Y)),
                (lesser(X1, Y1, Z1) :- num(X1), num(Y1), Z1 is min(X1, Y1) + 1),
                (capped(X2, Y2) :- num(X2), num(Y2), Y2 > max(X2 * 2, 5)) ],
    prolog_to_ir(Clauses, [], program(H, Items0)),
    append(Items0, [scenario(s, [fact(num(3)), fact(num(7)),
                                 expects(big, [bigger(3, 3, 3), bigger(3, 7, 7), bigger(7, 3, 7), bigger(7, 7, 7)]),
                                 expects(less, [lesser(3, 3, 4), lesser(3, 7, 4), lesser(7, 3, 4), lesser(7, 7, 8)]),
                                 expects(cap, [capped(3, 7)])], []),
                    query(big, bigger(_, _, _)), query(less, lesser(_, _, _)), query(cap, capped(_, _))],
           Items).

%   With min_max(conditions) in the header, the system condition `the
%   maximum of X and Y is Z`, as before (it used to loop in the writer).
test(min_max_in_arithmetic_are_conditions) :-
    min_max_program(H0, Items),
    H = [min_max(conditions)|H0],
    call_with_time_limit(20, le_write(program(H, Items), Text, Issues)),
    assertion(\+ member(issue(error, _, _), Issues)),
    assertion(sub_string(Text, _, _, _, "the maximum of")),
    assertion(sub_string(Text, _, _, _, "the minimum of")),
    assertion(\+ sub_string(Text, _, _, _, "max(")),
    text_results(Text, Results),
    assertion(all_pass(Results)).

%   A formula LE has no form for is an error issue and a comment naming the
%   rule, never a hang or a rule dropped without a word.
test(inexpressible_arithmetic_is_reported) :-
    prolog_to_ir([(square(X, Y) :- Y is X ** 2)], [], IR),
    call_with_time_limit(20, le_write(IR, Text, Issues)),
    assertion(memberchk(issue(error, rule_not_written, _), Issues)),
    assertion(sub_string(Text, _, _, _, "% a rule for square/2 the writer could not express")).

:- end_tests(prolog_to_le).

:- begin_tests(le_migration_pending).

%   An expectation whose query reaches what an open residue block must
%   conclude is pending: a comment in its scenario, counted in the ledger.
test(residue_dependent_expectations_are_pending) :-
    IR = program([kb(x)], [
        template(base, "the base premium of *a policy* is *an amount*", [undefined]),
        template(premium, "the premium of *a policy* is *an amount*", []),
        template(total, "the total of *a policy* is *an amount*", []),
        template(fee, "the fee of *a policy* is *an amount*", []),
        residue(r1, [title("the premium plugin"), concludes([premium])]),
        rule(total(P, T), and(premium(P, A), T is A + 5), []),
        rule(fee(P, F), and(base(P, B), F is B / 10), []),
        query(totals, total(_, _)), query(fees, fee(_, _))]),
    Tests = [test(t1, "tests.json", 'case 1', [base(p1, 100)],
                  [expects(totals, [total(p1, 125)]), expects(fees, [fee(p1, 10)])])],
    le_migration:migration_text(migration([], IR, [], Tests), Text, _),
    assertion(sub_string(Text, _, _, _, "% pending — waits for residue r1:")),
    assertion(sub_string(Text, _, _, _, "% totals expects answers")),
    text_results(Text, Results),
    assertion(Results = [pass(fees, t1)]),
    le_migration:ledger_markdown(migration([], IR, [], Tests), none, MD),
    assertion(sub_string(MD, _, _, _, "1 further expectation(s) are pending")).

%   The walk through the rules follows chains of any length and stops at a
%   cycle: a query two rules away from the residue waits for it, a query
%   whose rules call each other without reaching it does not.
test(pending_through_chains_and_cycles) :-
    IR = program([kb(x)], [
        residue(r1, [title("the premium plugin"), concludes([premium])]),
        rule(a(P, X), and(b(P, X), c(P, _)), []),
        rule(b(P, X), and(a(P, X), premium(P, X)), []),
        rule(c(P, X), d(P, X), []),
        rule(d(P, X), c(P, X), []),
        query(qa, a(_, _)), query(qc, c(_, _))]),
    Tests = [test(t1, "tests.json", 'case 1', [], [expects(qa, []), expects(qc, [])])],
    le_migration:migration_pending(migration([], IR, [], Tests), migration(_, _, _, [test(_, _, _, _, Es)])),
    assertion(Es = [pending(_, expects(qa, [])), expects(qc, [])]).

%   A case that gives the value of an overridable rule does not wait for the
%   residue behind that rule; a case that does not give it still waits. Many
%   cases sharing one set of given values are walked once (the RSA's 207
%   cases had been left waiting by a bound on the number of cases).
test(given_value_stops_the_walk) :-
    %  (70 queries of 301 cases: more than the 20,000 pairs the bound allowed)
    findall(query(Q, total(_, _)), ( between(1, 69, I), atom_concat(q, I, Q) ), Qs),
    append([residue(r1, [title("the premium plugin"), concludes([premium_calc])]),
            rule(premium(P, X), otherwise([premium_given(P, X), premium_calc(P, X)]), []),
            rule(total(P, T), and(premium(P, A), T is A + 5), []),
            query(totals, total(_, _))], Qs, Items),
    IR = program([kb(x)], Items),
    numlist(1, 300, Ns),
    findall(test(N, "tests.json", 'case', [premium_given(p1, 100)], [expects(totals, [total(p1, 105)])]),
            member(N, Ns), Given),
    Tests = [test(t0, "tests.json", 'case 0', [], [expects(totals, [])])|Given],
    le_migration:migration_pending(migration([], IR, [], Tests), migration(_, _, _, Out)),
    Out = [test(_, _, _, _, E0), test(_, _, _, _, E1)|_],
    assertion(E0 = [pending(_, _)]),
    assertion(E1 = [expects(totals, _)]),
    assertion(\+ ( member(test(_, _, _, _, Es), Out), Es \== E0, member(pending(_, _), Es) )).

%   A value left as residue that a case may give: its rule reads the given
%   value, and a case that gives it does not wait for the block.
test(given_value_of_a_residue) :-
    IR = program([kb(x)], [
        residue(r1, [title("the allowance"), concludes([allowance])]),
        rule(allowance(P, X), and(is_a(P, person), allowance_given(P, X)), []),
        rule(income(P, T), and(allowance(P, A), T is A + 5), []),
        query(incomes, income(_, _))]),
    Tests = [test(t0, "tests.json", 'case 0', [], [expects(incomes, [])]),
             test(t1, "tests.json", 'case 1', [allowance_given(p1, 100)], [expects(incomes, [income(p1, 105)])])],
    le_migration:migration_pending(migration([], IR, [], Tests), migration(_, _, _, Out)),
    assertion(Out = [test(_, _, _, _, [pending(_, _)]), test(_, _, _, _, [expects(incomes, _)])]).

%   A value given for other months does not give the one a case expects.
test(given_for_another_period_still_waits) :-
    IR = program([kb(x)], [
        residue(r1, [title("the housing part"), concludes([housing])]),
        rule(fictive(F, P, X), otherwise([fictive_given(F, P, X), and(housing(F, H), X is H + 1)]), []),
        query(fictives, fictive(_, _, _))]),
    Tests = [test(t1, "tests.json", 'case 1', [fictive_given(f1, m9, 5)], [expects(fictives, [fictive(f1, m10, 7)])]),
             test(t2, "tests.json", 'case 2', [fictive_given(f1, m10, 7)], [expects(fictives, [fictive(f1, m10, 7)])])],
    le_migration:migration_pending(migration([], IR, [], Tests), migration(_, _, _, Out)),
    assertion(Out = [test(_, _, _, _, [pending(_, _)]), test(_, _, _, _, [expects(fictives, _)])]).

%   A residue that names its conclusion carries it in a `concludes:` line,
%   the one the Contract Assistant's residue mode checks the fill against.
test(residue_conclusion_line) :-
    IR = program([kb(x)], [
        template(meets, "*a counterparty* meets *a condition*", []),
        residue(c1, [title("condition c1"), conclusion("a counterparty meets condition c1"),
                     source(english, "The counterparty is an English company."),
                     placeholder("it is unknown whether a counterparty meets condition c1.")])]),
    le_write(IR, Text, _),
    assertion(sub_string(Text, _, _, _, "%   concludes: a counterparty meets condition c1\n")).

:- end_tests(le_migration_pending).
