/*  lib/objects.pl — the predicates behind lib/objects.le

    An object is o(Site, Inputs): built at Site from the values Inputs, so
    that two objects are the same exactly when their site and their values
    are. Given the object, the site and the values are read from it; else the
    object is built only from known (ground) values.

    The predicates are the templates of objects.le, under the names LE gives
    them (a template's words, its slots left out), with their arguments in
    the order of the slots: LE calls them directly. Loaded assert-only as a
    Prolog resource (docs/user/reference/language.md §14.1): no cuts.
*/

le_object(Site, Inputs, O) :- nonvar(O), O = o(Site, Inputs).
le_object(Site, Inputs, O) :- var(O), ground(Inputs), O = o(Site, Inputs).

the_object_built_at_is(S, O) :- le_object(S, [], O).
the_object_built_at_with_is(S, I1, O) :- le_object(S, [I1], O).
the_object_built_at_with_with_is(S, I1, I2, O) :- le_object(S, [I1, I2], O).
the_object_built_at_with_with_with_is(S, I1, I2, I3, O) :- le_object(S, [I1, I2, I3], O).
the_object_built_at_with_with_with_with_is(S, I1, I2, I3, I4, O) :- le_object(S, [I1, I2, I3, I4], O).
the_object_built_at_with_with_with_with_with_is(S, I1, I2, I3, I4, I5, O) :- le_object(S, [I1, I2, I3, I4, I5], O).
the_object_built_at_with_with_with_with_with_with_is(S, I1, I2, I3, I4, I5, I6, O) :- le_object(S, [I1, I2, I3, I4, I5, I6], O).
the_object_built_at_with_with_with_with_with_with_with_is(S, I1, I2, I3, I4, I5, I6, I7, O) :- le_object(S, [I1, I2, I3, I4, I5, I6, I7], O).
the_object_built_at_with_with_with_with_with_with_with_with_is(S, I1, I2, I3, I4, I5, I6, I7, I8, O) :- le_object(S, [I1, I2, I3, I4, I5, I6, I7, I8], O).
