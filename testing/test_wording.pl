/*  le_wording.pl: the one format of wording tables (MigrationsRenewalPlan
    §8, step 2.11), the format of LPS2's Drools reader.
*/
:- use_module('../le_wording').

:- begin_tests(wording).

test(read_and_look_up) :-
    read_wording(text("% a comment\nalarm: an alarm is on\n\nfire_ends: the fire in *a room* is put out; known as fire_is_put_out\ncontrol: *a player* has the move\n"), Es),
    assertion(length(Es, 3)),
    assertion(wording_template(Es, control, 1, "*a player* has the move")),
    assertion(wording_template(Es, alarm, 0, "an alarm is on")),
    assertion(\+ wording_template(Es, control, 2, _)),
    assertion(wording_known_as(Es, fire_ends, fire_is_put_out)),
    assertion(wording_known_as(Es, alarm, alarm)).

test(missing_file_is_no_entries) :-
    read_wording(file('/nonexistent/x.wording'), Es),
    assertion(Es == []).

:- end_tests(wording).
