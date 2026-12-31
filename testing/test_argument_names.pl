/*  The names of the places in a translator's sentences (le_argument_names.pl):
    a place is never named with a word that its sentence already has.
*/
:- use_module('../le_argument_names').

renamed(Text0, Text) :- renamed([template(f/1, Text0, [])], [], [Text|_], _).

%   The texts and the reviews of Items' templates, by the rule.
renamed(Items0, Extra, Texts, Review) :-
    append(Items0, Extra, Items1),
    argument_names(program([kb(t)], Items1), program(_, Items), Review),
    findall(S, ( member(template(_, T, _), Items), atom_string(T, S) ), Texts).

:- begin_tests(argument_names).

test(a_label_that_repeats_the_name_goes, T == "*a party* archives *a token*") :-
    renamed("*a party* archives the token *a token*", T).

test(a_field_becomes_a_value, T-R == "there is a customer called *a name* with tier *a value*"-[value]) :-
    renamed([template(customer/2, "there is a customer called *a name* with tier *a tier*", [])], [], [T], Rs),
    findall(W, member(review(_, W), Rs), R).

%   Two or more would have to be counted by the reader: they stay, listed.
test(several_fields_keep_their_names, T-R == Text-[repeated]) :-
    Text = "*a party* creates *an iou* with issuer *an issuer* and owner *an owner*",
    renamed([template(create/3, Text, [])], [], [T], Rs),
    findall(W, member(review(_, W), Rs), R).

%   A kind of thing that other sentences are about is more than a field.
test(a_kind_of_thing_keeps_its_name, T-R == "the employer of *a person* is *an employer*"-[repeated]) :-
    renamed([template(employer/2, "the employer of *a person* is *an employer*", [])],
            [template(address/2, "the address of *an employer* is *a street*", [])], [T|_], Rs),
    findall(W, member(review(_, W), Rs), R).

test(after_a_preposition_a_thing_is_named, T-R == "the snap household of *a household* has a disabled member"-[repeated]) :-
    renamed([template(h/1, "the snap household of *a household* has a disabled member", [])], [], [T], Rs),
    findall(W, member(review(_, W), Rs), R).

test(a_place_that_holds_numbers_is_a_number, T-R == "the discount for *a customer* has rate *a number*"-[]) :-
    renamed([template(discount/2, "the discount for *a customer* has rate *a rate*", [])],
            [scenario(one, [fact(discount(ann, 5), [])], [])], [T], R).

test(the_name_of_a_type_stays, T == "the calculation date is *a date*") :-
    renamed("the calculation date is *a date*", T).

test(what_something_is_stays, T == "*a person* is a person") :-
    renamed("*a person* is a person", T).

test(nothing_repeated_nothing_changed, T-R == Text-[]) :-
    Text = "*a caller* removes *an account* from the minters",
    renamed([template(remove/2, Text, [])], [], [T], R).

test(a_program_can_ask_to_be_left_alone, Items == Items0) :-
    Items0 = [template(h/2, "the hash function of *a hash* is *a function*", [])],
    argument_names(program([argument_names(false)], Items0), program(_, Items), []).

test(repeated_names_are_found, Ns == ["a tier"]) :-
    repeated_names("there is a customer called *a name* with tier *a tier*", Ns0),
    findall(S, ( member(N, Ns0), atom_string(N, S) ), Ns).

:- end_tests(argument_names).
