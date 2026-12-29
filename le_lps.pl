/** <module> LPS backend for Logical English 2

    A third execution target, sibling to the Prolog and s(CASP) backends. It
    turns a Logical English document that declares

        the target language is: lps.

    into an LPS *internal-syntax* program — the frozen 2016 vocabulary of
    reactive_rule/2, l_int/2, l_events/2, initiated/3, terminated/3, updated/4,
    d_pre/1, initial_state/1 and observe/2 — together with a provenance list
    that points each generated term back at the `.le` sentence it came from.

    The contract with LPS(2) is lps2's docs/dev/le-lps-interface.md. The surface
    language is lps2's docs/user/reference/le-for-lps.md. Neither
    is restated here; what follows is how this module is built.

    ## Three stages, and why they are separate

    **Parsing** is le_grammar's, unchanged. The LPS sentence forms (`when …
    then …`, `it must not be true that …`, `initially …`) are extra kb_item
    clauses gated on the declared target, and each captures its antecedent and
    consequent as raw token lists. Nothing is interpreted there.

    **The second pass** is this module's, through le_grammar's multifile hooks:

      parse_node_extension/6      the temporal suffixes — `… at T`,
                                  `… from T1 to T2`, `… to T` — and the two
                                  consequent forms that are not literals,
                                  `initiate …` and `… becomes …`
      second_pass_item_extension/4 the LPS sentence forms

    It still interprets nothing about LPS. A condition comes out as
    `lps_at(Goal, T)`, which says only "this goal, at that time". Whether the
    goal is a fluent (so `holds/2`) or an event (so `happens/3`) is not decided
    here, because at second-pass time the declaration sections have not been
    processed yet.

    **The emitter** runs after load, over the KB module, exactly as
    le_scasp.pl does. By then `le_lps_role/2` records which declaration section
    each predicate came from, and that is what settles holds/2 versus
    happens/3. Doing it in one earlier pass would mean either ordering
    constraints on the document (declarations strictly before rules) or a
    second traversal; this way there are neither.

    ## What decides what

      - A literal's ROLE (fluent | event | action | prolog_event | timeless)
        comes from the section its template was declared in, never from how it
        is used. That is the distinction LPS cannot infer and the author must
        state.
      - `when` versus `if` decides causal law versus reactive rule. A `when`
        needs exactly one event or action in its antecedent — the trigger.
      - A temporal suffix is recognised by the HEAD NOUN of its variable being
        `time`. That is what tells `from a first place to a second place`
        (part of a template) from `from a first time to a second time` (a
        temporal annotation), and it is why the two can appear in the same
        sentence, as they do all through goat.le.
*/

:- module(le_lps, [
    le_lps_text/4,               % +LEText, -InternalText, -Provenance, -Issues
    le_lps_file/4,               % +Path, -InternalText, -Provenance, -Issues
    le_lps_module/5,             % +KBModule, +LEText, -Text, -Provenance, -Issues
    le_lps_json/1,               % +Path            (writes the §2 JSON object)
    le_lps_json_text/1,          % +LEText
    le_lps_dict/4,               % +Text, +Provenance, +Issues, -Dict
    le_lps_with_scenario/2,      % +ScenarioName, :Goal   (which scenario is the run)
    le_lps_occurrences/4,        % +KBModule, +LEText, +Offset, -Dict  (where a sentence's predicate is used)
    offset_line_col/4,           % +Text, +Offset, -Line, -Col  (for le_service.pl)
    lps_split_time/5,            % for le_lps_write.pl and the tests
    lps_expand_defaults/2        % +Terms, -Terms   (defaults/1 made explicit)
  ]).

:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- if(exists_source(library(json))).
:- use_module(library(json)).
:- else.
:- use_module(library(http/json)).
:- endif.
:- use_module(le_grammar).
:- use_module(le_i18n).
:- use_module(le_kbs).

:- multifile le_grammar:parse_node_extension/6.
:- multifile le_grammar:second_pass_item_extension/4.


		 /*******************************
		 *     stage 2: the hooks       *
		 *******************************/

%!  le_grammar:parse_node_extension(+Tokens, +Children, +Templates, +VMIn, -VMOut, -Logic) is semidet.
%
%   The three body forms plain LE has no use for. Tried before everything else
%   in parse_node/6, and only under the LPS target, so a plain-LE document is
%   parsed exactly as it is today.

%   "<literal> becomes <expression>", the update form. Written as a relative
%   clause -- "the reward THAT IS a number becomes ..." -- so the literal is
%   recovered by deleting the `that`: "the reward is a number".
le_grammar:parse_node_extension(Tokens, Children, Templates, VMIn, VMOut, Logic) :-
	le_grammar:lps_target,
	split_becomes(Tokens, LitTokens, VarTokens, ExprTokens),
	update_literal(LitTokens, Templates, VMIn, VM1, Literal),
	time_or_var(VarTokens, VM1, VM2, Old),
	%  an amount phrase (LE2 language.md §18.4): "becomes reserve less the
	%  amount, up to the limit"
	(   le_grammar:has_amount_phrase(ExprTokens),
	    le_grammar:amount_expr_tokens(ExprTokens, ExprTokens1)
	->  true
	;   ExprTokens1 = ExprTokens
	),
	lps_expression(ExprTokens1, Templates, VM2, VM3, Expr),
	Wrapped = lps_becomes(Literal, Old, Expr),
	(   Children == []
	->  VMOut = VM3, Logic = Wrapped
	;   nested_conditions(Wrapped, Children, Templates, VM3, VMOut, Logic)
	).

%   "initiate <fluent>" / "terminate <fluent>" in a consequent.
le_grammar:parse_node_extension(Tokens, Children, Templates, VMIn, VMOut, Logic) :-
	le_grammar:lps_target,
	strip_kw(Tokens, Key, Rest),
	memberchk(Key-Wrapper, [lps_initiate-lps_initiate, lps_terminate-lps_terminate]),
	Rest \== [],
	le_grammar:parse_node(Rest, [], Templates, VMIn, VM1, Inner),
	Wrapped =.. [Wrapper, Inner],
	(   Children == []
	->  VMOut = VM1, Logic = Wrapped
	;   nested_conditions(Wrapped, Children, Templates, VM1, VMOut, Logic)
	).

%   A temporal suffix. Stripped here, so the core of the line is parsed by the
%   ordinary machinery -- templates, negation, aggregates and all.
%
%   Children are folded in AFTER the wrap, not passed down into it. A nested
%   line is a further conjunct of the rule, not part of the literal the suffix
%   times: in
%
%       if bob is in a room at a first time
%           and the light in the room is off at the first time
%
%   LE2's indentation makes the second line a child of the first, and passing
%   both into parse_node/6 would put `at a first time` around the conjunction
%   -- lps_at(and(...), T) -- which says something the author did not.
le_grammar:parse_node_extension(Tokens, Children, Templates, VMIn, VMOut, Logic) :-
	le_grammar:lps_target,
	lps_split_time_in(Tokens, Templates, Core, Suffix, VMIn, VM1),
	Core \== [],
	\+ ( template_to_number(Suffix, Tokens, Templates, VMIn),
	     \+ timed_sentence(Suffix, Core, Templates, VM1) ),
	le_grammar:parse_node(Core, [], Templates, VM1, VM2, Inner),
	wrap_time(Suffix, Inner, Wrapped),
	(   Children == []
	->  VMOut = VM2, Logic = Wrapped
	;   nested_conditions(Wrapped, Children, Templates, VM2, VMOut, Logic)
	).

%   The lines under a line, each joined with its own connective (`and`, `or`,
%   `otherwise`), as parse_node/6 joins them under a line of plain LE. Until 29
%   December 2026 they were joined with `and` whatever they said, so `if the
%   bell rings from a time to a second time / or bob speaks …` asked for both.
nested_conditions(Logic0, Children0, Templates, VMIn, VMOut, Logic) :-
	le_grammar:adopt_orphan_forall_markers(Children0, Children),
	le_grammar:warn_or_then_and(Children),
	le_grammar:fold_nodes(Logic0, Children, Templates, VMIn, VMOut, Logic).

%   `… to 5` is the prospective form with an integer time — unless the `to`
%   belongs to a template: `the amount is equal to 5` is le_equal_to/2, and
%   read as `the amount is equal` at time 5 it was a goal of the generic "is"
%   form (a constraint on an EVM twin's uint256 maximum came out that way).
%   A line that is itself an instance of a template (not merely of the
%   generic "is" form) keeps its `to N`.
%   The same holds for `… from 5` (`is different from 5`, le_not_equal_to/2)
%   and `… at 5`.
template_to_number(Suffix, Tokens, Templates, VMIn) :-
	memberchk(Suffix, [to(N), from(N), at(N)]),
	integer(N),
	\+ \+ ( le_grammar:parse_literal(Tokens, Templates, VMIn, _, Lit, _, true),
	        \+ functor(Lit, le_is, 2) ).
%   The same for a time written as a bare name (`from T1 to T2`): when the
%   rule has already named places A and B, `the train goes from A to B` is an
%   instance of its template and keeps `from A to B`. The template must use
%   the name itself: a template that ends in a slot takes any words, and
%   `the train departs from a place A from T1 to T2` would otherwise keep its
%   time as part of a place.
template_to_number(_Suffix, Tokens, Templates, VMIn) :-
	last(Tokens, word(W, _)),
	le_grammar:is_id(W),
	le_grammar:member_var_name(W, V, VMIn),
	\+ \+ ( le_grammar:parse_literal(Tokens, Templates, VMIn, _, Lit, _, true),
	        \+ functor(Lit, le_is, 2),
	        sub_term(S, Lit), S == V ).

%   The time is a bare name (`at T2`), and the sentence without the time is a
%   sentence of a declared fluent, event or action. Then the name is the
%   time, even if a template that ends in a slot could take the name as part
%   of its last value: `the train is in a station at T2` says where the train
%   is at T2, and the station is not T2.
timed_sentence(Suffix, Core, Templates, VM1) :-
	Suffix =.. [_|Times],
	last(Times, T), var(T),
	declared_sentence(Core, Templates, VM1).

declared_sentence(Core, Templates, VM) :-
	(   le_grammar:naf_prefix_tokens(Core, Positive), Positive \== []
	->  true
	;   Positive = Core
	),
	\+ \+ ( le_grammar:parse_literal(Positive, Templates, VM, _, Lit, _, true),
	        callable(Lit), functor(Lit, F, N),
	        le_grammar:lps_section_role(F/N, _) ).

inner_ctx(lps_from_to(_, A, B), _, from_to(A, B)) :- !.
inner_ctx(lps_from(_, T), _, from_to(T, _)) :- !.
inner_ctx(lps_at(_, T), _, at(T)) :- !.
inner_ctx(lps_to(_, T), _, from_to(_, T)) :- !.
inner_ctx(_, Ctx, Ctx).

wrap_time(at(T),         G, lps_at(G, T)).
wrap_time(from_to(A, B), G, lps_from_to(G, A, B)).
wrap_time(from(T),       G, lps_from(G, T)).
wrap_time(to(T),         G, lps_to(G, T)).

%!  le_grammar:second_pass_item_extension(+Templates, +Item, -NewItem, +M) is semidet.

%   A labelled law or constraint: its label is its id (`rule transfer_credit:`).
le_grammar:second_pass_item_extension(Templates, lps_labelled(Label, Item),
				      lps(Kind, Payload, Start, End, Label), M) :-
	with_rule_label(Label,
	    le_grammar:second_pass_item_extension(Templates, Item, lps(Kind, Payload, Start, End, _), M)).

%   A law or constraint whose label carries its provenance: the law as above,
%   and the provenance recorded against the label, as for a rule.
le_grammar:second_pass_item_extension(Templates, lps_labelled_prov(Label, ProvTokens, Item),
				      lps(Kind, Payload, Start, End, Label), M) :-
	with_rule_label(Label,
	    le_grammar:second_pass_item_extension(Templates, Item, lps(Kind, Payload, Start, End, _), M)),
	le_provenance:record_rule_provenance(M, Label, ProvTokens, Start, End).

%   The label of the law being read, for the write-backs that name it (LE2
%   language.md §18.3).
with_rule_label(Label, Goal) :-
	setup_call_cleanup(b_setval(le_rule_label, Label), once(Goal), b_setval(le_rule_label, none)).

%   `this law replaces law <label> of <base>.` — kept as it is for the loader,
%   which gives the next law (constraint) of the knowledge base the label it
%   replaces (le_kbs:process_item/2).
le_grammar:second_pass_item_extension(_, lps_replaces(Kind, Label, Base, Start, End),
				      lps_replaces(Kind, Label, Base, Start, End), _).

le_grammar:second_pass_item_extension(Templates, lps_rule(Kind0, AnteToks, ConsToks, Indent, Start, End),
				      lps(Kind, r(Ante, Cons), Start, End, ID), _M) :-
	item_id(Start, ID),
	le_grammar:parse_body(AnteToks, Indent, Templates, [], VM0, Ante0),
	%  The conditions of the section the rule is in (LE2 language.md §18.2),
	%  after the rule's own conditions, so that a law's trigger stays first.
	le_grammar:section_conditions_logic(Templates, VM0, VM1, SectionLogic),
	(   SectionLogic == true
	->  Ante1 = Ante0
	;   Ante1 = and(Ante0, SectionLogic),
	    section_event_issue(Kind0, SectionLogic)
	),
	%  The write-backs to the law, by its label: their denied conditions
	%  after its own.
	(   nb_current(le_rule_label, Label), Label \== none
	->  le_grammar:rule_exceptions_logic(Label, Templates, VM1, ExcLogic)
	;   ExcLogic = true
	),
	( ExcLogic == true -> Ante = Ante1 ; Ante = and(Ante1, ExcLogic) ),
	le_grammar:parse_body(ConsToks, Indent, Templates, VM1, _, Cons),
	(   Kind0 == if, if_is_when(Ante, Cons)
	->  Kind = when
	;   Kind = Kind0
	).

%   A section's condition that is an event or an action would give a law a
%   second trigger, and a reactive rule a second event: an error at the
%   section's conditions.
section_event_issue(_Kind, SectionLogic) :-
	( SectionLogic = le_at(Inner, Start, End) -> true ; Inner = SectionLogic, Start = 0, End = 0 ),
	conjuncts(Inner, Gs),
	(   member(G, Gs), role_goal([event, action, prolog_event], G),
	    le_kbs:current_compiling_module(M), M \== (-)
	->  le_i18n:le_msg(section_conditions_event_desc, [], Desc),
	    le_i18n:le_msg(section_conditions_event_fix, [], Fix),
	    (   catch(M:le_issue(_, section_conditions_event, _, _, Start, End), _, fail)
	    ->  true
	    ;   assertz(M:le_issue(error, section_conditions_event, Desc, Fix, Start, End))
	    )
	;   true
	).

%   In a language where one word is both "if" and "when" (German `wenn`;
%   keywords.csv: `lps_if_as_when` lists the words), a rule `wenn <an event>
%   dann <fluents>` is a causal law, not a reactive rule: its conclusion says
%   what becomes true or false, and names no event or action to do. Read as a
%   reactive rule it was a goal that nothing could reach, and the run ended in
%   a failure with no explanation ("Wenn ein Schuldner eine Rechnung bezahlt,
%   dann ist die Rechnung nicht mehr offen").
if_is_when(Ante, Cons) :-
	le_i18n:le_active_language(Lang),
	le_i18n:kw_syn(Lang, _, lps_if_as_when, _),
	forall(alternative(Ante, Ante1),
	       ( conjuncts(Ante1, As),
		 include(role_goal([event, action, prolog_event]), As, [_]),
		 \+ ( member(A, As), timed_goal(A) ) )),
	conjuncts(Cons, Cs),
	Cs \== [],
	forall(member(C, Cs), fluent_effect(C)).

role_goal(Roles, G0) :-
	bare_goal(G0, G), callable(G),
	functor(G, F, N),
	le_grammar:lps_section_role(F/N, Role),
	memberchk(Role, Roles).

fluent_effect(G0) :-
	bare_goal(G0, G),
	(   G = lps_becomes(_, _, _) -> true
	;   G = not(G1) -> role_goal([fluent], G1)
	;   role_goal([fluent], G)
	).

timed_goal(G0) :-
	bare_goal(G0, G),
	( G = lps_at(_, _) ; G = lps_from_to(_, _, _) ; G = lps_from(_, _) ; G = lps_to(_, _) ).

bare_goal(le_at(G0, _, _), G) :- !, bare_goal(G0, G).
bare_goal(G, G).

le_grammar:second_pass_item_extension(Templates, lps_denial(BodyToks, Indent, Start, End),
				      lps(denial, Body, Start, End, ID), _M) :-
	item_id(Start, ID),
	le_grammar:parse_body(BodyToks, Indent, Templates, [], _, Body).

%   `initially` with several fluents on ONE line: `initially bob is hungry and
%   bob is sleepy.`, or the same with a comma. A body takes a new line for each
%   condition, so the general reading of that line is one fluent whose last
%   place holds the rest of the line (`is sleepy` of `hungry and bob`). The line
%   is therefore cut at each `and` and each comma first, and the cut is kept
%   when every piece is a sentence of a declared fluent. A fluent with `and` in
%   one of its places (`the owners are alice and bob`) has a piece that is no
%   such sentence, and keeps the general reading.
le_grammar:second_pass_item_extension(Templates, lps_initially(BodyToks, _Indent, Start, End),
				      lps(initially, Body, Start, End, ID), _M) :-
	one_line(BodyToks, Line),
	split_conjuncts(Line, Pieces),
	Pieces = [_, _|_],
	maplist(fluent_sentence(Templates), Pieces, Literals), !,
	item_id(Start, ID),
	literals_and(Literals, Body).
le_grammar:second_pass_item_extension(Templates, lps_initially(BodyToks, Indent, Start, End),
				      lps(initially, Body, Start, End, ID), _M) :-
	item_id(Start, ID),
	le_grammar:parse_body(BodyToks, Indent, Templates, [], _, Body).

%   The tokens of a body that is on one line: the indentation before its first
%   word does not count.
one_line([indent(_, _)|Tokens], Line) :- !, one_line(Tokens, Line).
one_line(Tokens, Tokens) :- \+ memberchk(indent(_, _), Tokens).

split_conjuncts(Tokens, [Piece|Pieces]) :-
	append(Piece, [Sep|Rest], Tokens),
	conjunct_separator(Sep), !,
	Piece \== [],
	split_conjuncts(Rest, Pieces).
split_conjuncts(Tokens, [Tokens]) :- Tokens \== [].

conjunct_separator(punctuation(',', _)).
conjunct_separator(word(W, _)) :- le_i18n:class_member(and, W).

fluent_sentence(Templates, Tokens, le_at(Literal, S, E)) :-
	le_grammar:parse_literal(Tokens, Templates, [], _, Literal, _, false),
	callable(Literal), functor(Literal, F, N),
	le_grammar:lps_section_role(F/N, fluent),
	Tokens = [First|_], last(Tokens, Last),
	le_grammar:token_span(First, S, _), le_grammar:token_span(Last, _, E).

literals_and([L], L) :- !.
literals_and([L|Ls], and(L, Rest)) :- literals_and(Ls, Rest).

le_grammar:second_pass_item_extension(Templates, lps_goal(BodyToks, Indent, Start, End),
				      lps(goal, Body, Start, End, ID), _M) :-
	item_id(Start, ID),
	le_grammar:parse_body(BodyToks, Indent, Templates, [], _, Body0),
	(   swallowed_and(Body0),
	    inline_and_split(BodyToks, Segs), Segs = [_, _|_],
	    maplist(goal_segment(Indent, Templates), Segs, Parts),
	    \+ ( member(P, Parts), swallowed_and(P) )
	->  le_grammar:list_to_conj(Parts, Body)
	;   Body = Body0
	).

%   `the goal is that ball1 lies in roomb and ball2 lies in roomb.` on one
%   line (as le-for-lps.md §3.8 writes it): a body reads `and` as a
%   connective only at the start of a line, so the line was one condition
%   whose place swallowed "roomb and ball2", and the planner found no plan
%   (MigrationsRenewalPlan §4, defect 10). When a value of the reading holds
%   " and ", the line is read again, split at each `and` of its own line.
swallowed_and(T) :-
	sub_term(A, T), atom(A), sub_atom(A, _, _, _, ' and '), !.

inline_and_split(Toks, Segs) :-
	(   append(Before, [AndTok|After], Toks),
	    le_grammar:extract_simple_word(AndTok, W),
	    once(le_i18n:kw_synonym_words(and, [W])),
	    Before \== []
	->
	    inline_and_split(After, Rest),
	    Segs = [Before|Rest]
	;   Segs = [Toks]
	).

goal_segment(Indent, Templates, Toks, Goal) :-
	exclude(le_grammar:is_indent_or_comment, Toks, Toks1),
	Toks1 \== [],
	le_grammar:parse_body(Toks1, Indent, Templates, [], _, Goal).

le_grammar:second_pass_item_extension(_Templates, lps_setting(Key, Value, Start, End),
				      lps(setting, Key-Value, Start, End, ID), _M) :-
	item_id(Start, ID).

%   A rule whose HEAD carries a temporal suffix: an intensional fluent
%   (`… at T if …`) or a composite event (`… from T1 to T2 if …`). Which one it
%   is depends on the head's declared role, so it is left to the emitter.
le_grammar:second_pass_item_extension(Templates, rule(Head, BodyToks, Indent, Start, End, ID0),
				      lps(head_rule, h(WHead, Body), Start, End, ID), _M) :-
	le_grammar:lps_target,
	is_list(BodyToks),
	lps_split_time_in(Head, Templates, Core, Suffix, [], VM0),
	Core \== [],
	( var(ID0) -> item_id(Start, ID) ; ID = ID0 ),
	le_grammar:parse_literal(Core, Templates, VM0, VM1, Literal, _, true),
	wrap_time(Suffix, Literal, WHead),
	(   le_grammar:parse_body(BodyToks, Indent, Templates, VM1, _, Body)
	->  true
	;   Body = true
	).

%   A fact with `from T1 to T2` is an observation, wherever it is written: in a
%   scenario (the usual place) or in the knowledge base. It becomes an ordinary
%   clause so that the scenario machinery carries it unchanged.
le_grammar:second_pass_item_extension(Templates, fact(Head, Start, End),
				      clause(lps_observe(Event, T1, T2), true, Start, End, ID), _M) :-
	le_grammar:lps_target,
	lps_split_time(Head, Core, from_to(T1, T2), [], VM0),
	Core \== [],
	item_id(Start, ID),
	le_grammar:parse_literal(Core, Templates, VM0, _, Event, _, true).

%   The short forms of an observation of an atomic event or action: `alice
%   transfers 5 to bob from 1`, or `… at 1` (the Event Calculus reading),
%   both `from 1 to 2`. `at T` on a FLUENT is a timed fact (next clause).
le_grammar:second_pass_item_extension(Templates, fact(Head, Start, End),
				      clause(lps_observe(Event, T1, T2), true, Start, End, ID), _M) :-
	le_grammar:lps_target,
	(   lps_split_time(Head, Core, from(T1), [], VM0)
	;   lps_split_time(Head, Core, at(T1), [], VM0)
	),
	integer(T1), Core \== [],
	le_grammar:parse_literal(Core, Templates, VM0, _, Event, _, true),
	callable(Event), functor(Event, F, N),
	le_grammar:lps_section_role(F/N, Role), Role \== fluent, !,
	T2 is T1 + 1,
	item_id(Start, ID).

%   A fact with `at T` is a timed fact: an intensional fluent with no body.
le_grammar:second_pass_item_extension(Templates, fact(Head, Start, End),
				      lps(head_rule, h(WHead, true), Start, End, ID), _M) :-
	le_grammar:lps_target,
	lps_split_time(Head, Core, at(T), [], VM0),
	Core \== [],
	item_id(Start, ID),
	le_grammar:parse_literal(Core, Templates, VM0, _, Literal, _, true),
	wrap_time(at(T), Literal, WHead).

item_id(Start, ID) :- format(atom(ID), 'lps_~w', [Start]).


		 /*******************************
		 *     the temporal suffix      *
		 *******************************/

%!  lps_split_time(+Tokens, -Core, -Suffix, +VMIn, -VMOut) is semidet.
%
%   Splits the temporal annotation off the end of a sentence. Suffix is
%   `from_to(T1,T2)`, `at(T)` or `to(T)`; Core is what is left, which is what
%   the ordinary parser sees.
%
%   The RIGHTMOST match wins, and both times must be time-like — a number, or a
%   variable phrase whose head noun is `time`. Without that test
%
%       the farmer rows from the second place to the first place
%                        from the second time to the third time
%
%   would split at the first `from` and lose half the template. With it, the
%   two are told apart by what they are about, which is also how a reader tells
%   them apart.
lps_split_time(Tokens, Core, from_to(T1, T2), VMIn, VMOut) :-
	last_split(Tokens, lps_from, Before, After),
	last_split(After, lps_to, T1Toks, T2Toks),
	time_term(T1Toks, VMIn, VM1, T1),
	time_term(T2Toks, VM1, VMOut, T2),
	Core = Before.
%   `… from T` with no `to`: the event starts at T and its end is not named
%   (an atomic event or action ends at T + 1, which the engine enforces).
%   Tried before `to T`, which would otherwise read `to a recipient from a
%   time` as the prospective form of a template that ends in `to`.
lps_split_time(Tokens, Core, from(T), VMIn, VMOut) :-
	last_split(Tokens, lps_from, Core, TToks),
	time_term(TToks, VMIn, VMOut, T).
lps_split_time(Tokens, Core, at(T), VMIn, VMOut) :-
	last_split(Tokens, lps_at, Core, TToks),
	time_term(TToks, VMIn, VMOut, T).
lps_split_time(Tokens, Core, to(T), VMIn, VMOut) :-
	last_split(Tokens, lps_to, Core, TToks),
	time_term(TToks, VMIn, VMOut, T).
%   In a language whose verb moves (languages.csv, `word_order`: German), the
%   time stands before the last words of the sentence, not after them: "das
%   Feuer wird von einem ersten Zeitpunkt bis zu einem zweiten Zeitpunkt
%   bekämpft", "wenn es zu einem ersten Zeitpunkt ein Feuer gibt". The words
%   after the time (Tail) are then the end of the sentence, and Core is the
%   sentence without its time. A time at the end is found first, by the
%   clauses above.
lps_split_time(Tokens, Core, from_to(T1, T2), VMIn, VMOut) :-
	verb_moves,
	kw_split(Tokens, lps_from, Before, After),
	kw_split(After, lps_to, T1Toks, Rest),
	time_term(T1Toks, VMIn, VM1, T1),
	time_then_tail(Rest, VM1, VMOut, T2, Tail),
	append(Before, Tail, Core).
lps_split_time(Tokens, Core, from(T), VMIn, VMOut) :-
	verb_moves,
	kw_split(Tokens, lps_from, Before, After),
	time_then_tail(After, VMIn, VMOut, T, Tail),
	append(Before, Tail, Core).
lps_split_time(Tokens, Core, at(T), VMIn, VMOut) :-
	verb_moves,
	kw_split(Tokens, lps_at, Before, After),
	time_then_tail(After, VMIn, VMOut, T, Tail),
	append(Before, Tail, Core).
lps_split_time(Tokens, Core, to(T), VMIn, VMOut) :-
	verb_moves,
	kw_split(Tokens, lps_to, Before, After),
	time_then_tail(After, VMIn, VMOut, T, Tail),
	append(Before, Tail, Core).

verb_moves :-
	le_i18n:le_active_language(Lang),
	catch(le_i18n:language_param(Lang, word_order, verb_moves), _, fail).

%   Tokens begin with a time, and Tail, which is not empty, is what follows it.
time_then_tail(Tokens, VMIn, VMOut, T, Tail) :-
	append(TToks, Tail, Tokens),
	TToks \== [], Tail \== [],
	time_term(TToks, VMIn, VMOut, T), !.

%!  lps_split_time_in(+Tokens, +Templates, -Core, -Suffix, +VMIn, -VMOut) is semidet.
%
%   lps_split_time/5, and when that finds no time, the same with a NEW bare
%   name accepted as a time: `the driver stops the train from T1 to T2`, `if
%   there is an emergency at T`, where the rule has not named T1, T2 or T
%   before. A new name is a time only when the two tests of new_time_name/5
%   hold, so `the train goes from B to C` keeps its two places.
lps_split_time_in(Tokens, _Templates, Core, Suffix, VMIn, VMOut) :-
	lps_split_time(Tokens, Core, Suffix, VMIn, VMOut), !.
lps_split_time_in(Tokens, Templates, Core, Suffix, VMIn, VMOut) :-
	last(Tokens, word(W, _)),
	le_grammar:is_id(W),
	setup_call_cleanup(
	    b_setval(le_lps_new_time_names, true),
	    lps_split_time(Tokens, Core, Suffix, VMIn, VMOut),
	    b_setval(le_lps_new_time_names, false)), !,
	Core \== [],
	new_time_name(Tokens, Core, Templates, VMIn, VMOut).

%   1. The sentence without the time is a sentence of a declared fluent,
%      event or action (or the negation of one).
%   2. The whole sentence is not a sentence of a template that takes the last
%      name as one of its values: with a template `*a person* pays *a person*
%      at *a place*`, the words `at LSE` name a place.
new_time_name(Tokens, Core, Templates, VMIn, VM1) :-
	declared_sentence(Core, Templates, VM1),
	last(Tokens, word(W, _)),
	\+ ( le_grammar:parse_literal(Tokens, Templates, VMIn, VM2, Lit2, _, true),
	     \+ functor(Lit2, le_is, 2), \+ functor(Lit2, is_a, 2),
	     Lit2 =.. [_|Args],
	     member(A, Args),
	     (   A == W
	     ;   var(A), le_grammar:member_var_name(W, V, VM2), V == A
	     ) ).

new_time_names :-
	catch(b_getval(le_lps_new_time_names, true), _, fail).

%   Before/After around the LAST occurrence of a keyword, at word level.
last_split(Tokens, Key, Before, After) :-
	findall(B-A, kw_split(Tokens, Key, B, A), Splits),
	Splits \== [],
	last(Splits, Before-After).

kw_split(Tokens, Key, Before, After) :-
	le_i18n:kw_synonym_words(Key, Words),
	append(Before, Rest, Tokens),
	match_words(Words, Rest, After).

match_words([], Rest, Rest).
match_words([W|Ws], [word(W0, _)|Ts], Rest) :- W0 == W, match_words(Ws, Ts, Rest).

%!  time_term(+Tokens, +VMIn, -VMOut, -Term) is semidet.
%
%   A time: an integer, or a variable phrase whose head noun is `time`, or
%   the bare name of a variable the sentence has already introduced:
%   `from a time T1 to a time T2 if … from T1 to T2`. The bare name must be
%   known already, so that `from A to B` naming two new places is not taken
%   for a time; one that names known places is kept by template_to_number/4.
time_term([number(N, _)], VM, VM, N) :- !.
time_term([word(W, _)], VM, VM, Var) :-
	le_grammar:is_id(W),
	le_grammar:member_var_name(W, Var, VM), !.
%   A bare name that the rule has not used before: a time only for
%   lps_split_time_in/6, which checks the rest of the sentence.
time_term([word(W, _)], VMIn, VMOut, Var) :-
	new_time_names,
	le_grammar:is_id(W), !,
	le_grammar:unify_with_vmap(W, Var, VMIn, VMOut, true).
time_term(Tokens, VMIn, VMOut, Var) :-
	Tokens \== [],
	maplist(word_of, Tokens, Words),
	atomic_list_concat(Words, ' ', Phrase),
	le_grammar:head_noun_type(Phrase, Head),
	time_noun(Head),
	le_grammar:extract_var_name(Words, Name),
	le_grammar:unify_with_vmap(Name, Var, VMIn, VMOut, true).
%   A time after the first word of a contraction (languages.csv,
%   `contractions`): Portuguese "até ao segundo momento" is read "até a o
%   segundo momento", and the time is "o segundo momento". The two words of
%   a contraction stand with no space between them, which no two words
%   written apart do.
time_term([word(_, loc(_, M)), word(W, loc(M, E))|Rest], VMIn, VMOut, Var) :-
	Rest \== [],
	time_term([word(W, loc(M, E))|Rest], VMIn, VMOut, Var).

word_of(word(W, _), W).

%   The noun of a time, in the language of the program (i18n/keywords.csv,
%   `lps_time_noun`: time; tempo, momento; Zeitpunkt …).
time_noun(Head) :-
	(   catch(le_i18n:kw_synonym_words(lps_time_noun, [_]), _, fail)
	->  le_i18n:kw_synonym_words(lps_time_noun, [Head]), !
	;   Head == time
	).

%   Like time_term/4 but for any variable phrase (the Old of an update).
time_or_var([number(N, _)], VM, VM, N) :- !.
time_or_var(Tokens, VMIn, VMOut, Var) :-
	maplist(word_of, Tokens, Words),
	le_grammar:extract_var_name(Words, Name), !,
	le_grammar:unify_with_vmap(Name, Var, VMIn, VMOut, true).
%   A bare name the sentence has already introduced: `... becomes amount`
%   (the right-hand side of an update with no arithmetic), which used to
%   drop the whole law without a word.
time_or_var(Tokens, VM, VM, Var) :-
	maplist(word_of, Tokens, Words),
	atomic_list_concat(Words, ' ', Name),
	le_grammar:member_var_name(Name, Var, VM).


		 /*******************************
		 *      the update form         *
		 *******************************/

%   "<phrase> that is <var> becomes <expression>"
split_becomes(Tokens, LitTokens, VarTokens, ExprTokens) :-
	becomes_split(Tokens, Left0, ExprTokens),
	ExprTokens \== [],
	%  a comma on the left of `becomes` only sets off the words `that is
	%  <the old value>` (German: "der Kontostand von dem Empfänger, das ist
	%  eine Zahl, wird zu …"): it is not part of the sentence
	exclude(comma_token, Left0, Left),
	last_split(Left, lps_that_is, Head, VarTokens),
	VarTokens \== [],
	le_i18n:kw_synonym_words(lps_that_is, [_That|Copula]),
	append(Copula, VarTokens, Tail0),
	maplist(as_word_token, Tail0, Tail),
	append(Head, Tail, LitTokens).

comma_token(punctuation(',', _)).
comma_token(punct(',', _)).

%   `<left> becomes <expression>`. In a language whose verb moves
%   (languages.csv, `word_order`: German), the first word of `becomes` may
%   stand first, after a word that took the first place of the sentence:
%   "dann wird <left> zu <expression>" for "<left> wird zu <expression>".
becomes_split(Tokens, Left, ExprTokens) :-
	last_split(Tokens, lps_becomes, Left, ExprTokens), !.
becomes_split([word(W, _)|Tokens], Left, ExprTokens) :-
	verb_moves,
	le_i18n:kw_synonym_words(lps_becomes, [W, W2|Ws]),
	findall(B-A, ( append(B, Rest, Tokens), match_words([W2|Ws], Rest, A) ), Splits),
	Splits \== [],
	last(Splits, Left-ExprTokens), !.

as_word_token(word(W, L), word(W, L)) :- !.
as_word_token(W, word(W, loc(0, 0))).

%!  update_literal(+LitTokens, +Templates, +VMIn, -VMOut, -Literal) is semidet.
%
%   The fluent of an update. `<fluent> that is <old value> becomes …` is read
%   as the sentence `<fluent> is <old value>`, which is the fluent's own
%   sentence when its template is written with "is": "the balance of *a
%   person* is *an amount*". A fluent written with another verb ("der
%   Kontostand *eines Inhabers* beträgt *einen Betrag*") is found by putting
%   that verb where split_becomes/4 put the "is". Without this the update was
%   read as "… is a number", no fluent, and the run changed nothing and said
%   nothing.
update_literal(LitTokens, Templates, VMIn, VMOut, Literal) :-
	le_grammar:parse_literal(LitTokens, Templates, VMIn, VM1, Literal0, _, true),
	fluent_literal(Literal0), !,
	VMOut = VM1, Literal = Literal0.
update_literal(LitTokens, Templates, VMIn, VMOut, Literal) :-
	append(Before, [word(_, loc(0, 0))|After], LitTokens),      % the word that split_becomes/4 put in
	fluent_verb(Templates, Verb),
	append(Before, [word(Verb, loc(0, 0))|After], Tokens1),
	le_grammar:parse_literal(Tokens1, Templates, VMIn, VM1, Literal0, _, true),
	fluent_literal(Literal0), !,
	VMOut = VM1, Literal = Literal0.
update_literal(LitTokens, Templates, VMIn, VMOut, Literal) :-
	le_grammar:parse_literal(LitTokens, Templates, VMIn, VMOut, Literal, _, true).

fluent_literal(L) :-
	callable(L), functor(L, F, N),
	le_grammar:lps_section_role(F/N, fluent).

%   A word of a template that is declared a fluent.
fluent_verb(Templates, Verb) :-
	findall(W,
		( member(D, Templates), D =.. [dict, [F|Args], _, WV|_],
		  length(Args, N), le_grammar:lps_section_role(F/N, fluent),
		  member(W, WV), atom(W) ),
		Ws0),
	sort(Ws0, Ws),
	member(Verb, Ws).

%   The right-hand side: an arithmetic expression, or a bare variable.
lps_expression(Tokens, Templates, VMIn, VMOut, Expr) :-
	(   le_grammar:parse_expression(Tokens, VMIn, VMOut, Templates, Expr, true)
	->  true
	;   time_or_var(Tokens, VMIn, VMOut, Expr)
	->  true
	;   %  A constant: `... becomes side`. The older syntax says this
	    %  often (`divert updates Old to side in trolley_on(Old)`), and
	    %  without this the whole law was dropped, silently.
	    constant_expression(Tokens, Expr), VMOut = VMIn
	).

constant_expression([number(N, _)], N) :- !.
constant_expression([word(W, _)], W).

strip_kw(Tokens, Key, Rest) :-
	member(Key, [lps_initiate, lps_terminate]),
	le_i18n:kw_synonym_words(Key, Words),
	match_words(Words, Tokens, Rest).


		 /*******************************
		 *      stage 3: the emitter    *
		 *******************************/

%!  le_lps_text(+LEText, -InternalText, -Provenance, -Issues) is det.
le_lps_text(LEText, Text, Provenance, Issues) :-
	(   catch(le_kbs:load_text(LEText, KB), E, (print_message(error, E), fail))
	->  le_lps_module(KB, LEText, Text, Provenance, Issues)
	;   Text = "", Provenance = [],
	    Issues = [le_lps_issue(error, parse_error, 'the document did not parse', 0, 0)]
	).

%!  le_lps_file(+Path, -InternalText, -Provenance, -Issues) is det.
%   The file's directory is the base its includes and bases (`extends`)
%   resolve against.
le_lps_file(Path, Text, Provenance, Issues) :-
	read_file_to_string(Path, LEText, [encoding(utf8)]),
	absolute_file_name(Path, Abs), file_directory_name(Abs, Dir),
	(   catch(le_kbs:load_text(LEText, Dir, KB), E, (print_message(error, E), fail))
	->  le_lps_module(KB, LEText, Text, Provenance, Issues)
	;   Text = "", Provenance = [],
	    Issues = [le_lps_issue(error, parse_error, 'the document did not parse', 0, 0)]
	).

%!  le_lps_module(+KB, +LEText, -Text, -Provenance, -Issues) is det.
%
%   The emitter proper: KB is a loaded knowledge base module, LEText its source
%   (used only to turn character offsets into line and column, and may be the
%   empty string, in which case the provenance list comes back empty — which
%   the contract allows).
%
%   **An error refuses the translation.** When any issue is an error — the
%   document's own, or a construct with no LPS reading (not_lps_issues/3) —
%   Text is "" and Provenance [], and the issues say why: an LPS program that
%   means something else than its document would be worse than none. This is
%   what the M8c gate (testing/lps_test.pl) always took "did not translate" to
%   mean; now every caller gets it.
le_lps_module(KB, LEText, Text, Provenance, Issues) :-
	le_kbs:ensure_kb_language(KB),
	with_kb(KB, emit_terms(KB, Entries0, Issues00)),
	default_issues(KB, Entries0, DefaultIssues),
	extends_issues(KB, Entries0, ExtendsIssues),
	with_kb(KB, not_lps_issues(KB, Entries0, NotLPSIssues)),
	append([Issues00, DefaultIssues, ExtendsIssues, NotLPSIssues], Issues0),
	kb_issues(KB, KBIssues),
	append(KBIssues, Issues0, Issues1),
	sort(0, @<, Issues1, Issues2),
	maplist(locate_issue(LEText), Issues2, Issues),
	(   memberchk(le_lps_issue(error, _, _, _, _), Issues)
	->  Text = "", Provenance = []
	;   number_entries(Entries0, 0, Entries),
	    terms_text(Entries, Text),
	    provenance_of(Entries, LEText, Provenance)
	).

%   An entry is e(Term, Start) — Start being the character offset of the
%   sentence it came from, or `none` for a term the emitter generated on its
%   own (the declarations, the planning-mode directive).
number_entries([], _, []).
number_entries([e(T, S)|Es], N, [e(N, T, S)|Rest]) :-
	N1 is N + 1, number_entries(Es, N1, Rest).

terms_text(Entries, Text) :-
	with_output_to(string(Text),
		       forall(member(e(_, Term, _), Entries), write_term_line(Term))).

write_term_line(Term) :-
	\+ \+ ( numbervars(Term, 0, _), format('~q.~n', [Term]) ).

provenance_of(_, "", []) :- !.
provenance_of(Entries, LEText, Provenance) :-
	findall(prov(N, Line, Col),
		( member(e(N, _, Start), Entries), integer(Start),
		  offset_line_col(LEText, Start, Line, Col) ),
		Provenance).

locate_issue(LEText, le_lps_issue(S, T, M, Start, _),
	     le_lps_issue(S, T, M, Line, Col)) :-
	(   integer(Start), LEText \== ""
	->  offset_line_col(LEText, Start, Line, Col)
	;   Line = 0, Col = 0
	).

%!  offset_line_col(+Text, +Offset, -Line, -Col) is det.
%
%   1-based line, 0-based column, as lps2's docs/dev/le-lps-interface.md §2 requires.
offset_line_col(Text, Offset, Line, Col) :-
	string_length(Text, Len),
	(   Offset =< Len
	->  sub_string(Text, 0, Offset, _, Before),
	    split_string(Before, "\n", "", Parts),
	    length(Parts, Line),
	    last(Parts, LastLine),
	    string_length(LastLine, Col)
	;   %  An offset past the end of the document belongs to an included
	    %  resource (`includes these resources:`), whose items keep their
	    %  own file's offsets. There is no file to name yet, so the
	    %  position is the contract's "unknown" rather than a failure —
	    %  which used to take the whole emission down with it.
	    Line = 0, Col = 0
	).

%   LE-side issues the loader already recorded, carried across unchanged.
kb_issues(KB, Issues) :-
	(   current_predicate(KB:le_issue/6)
	->  findall(le_lps_issue(Sev, Type, Msg, Start, 0),
		    KB:le_issue(Sev, Type, Msg, _Fix, Start, _End), Issues)
	;   Issues = []
	).


		 /*******************************
		 *      the term families       *
		 *******************************/

emit_terms(KB, Entries, Issues) :-
	findall(E-I, emit_family(KB, E, I), Pairs),
	pairs_keys_values(Pairs, EntryLists, IssueLists),
	append(EntryLists, Entries),
	append(IssueLists, Issues).

%   Source order within a family, families in the order LPS(2) prefers to read
%   them: settings, declarations, initial state, then everything else.
emit_family(KB, Es, []) :- settings(KB, Es).
emit_family(KB, Es, []) :- declarations(KB, Es).
emit_family(KB, Es, Is) :- defaults_declaration(KB, Es, Is).
emit_family(KB, Es, Is) :- planning_directive(KB, Es, Is).
emit_family(KB, Es, Is) :- initial_states(KB, Es, Is).
emit_family(KB, Es, Is) :- observations(KB, Es, Is).
emit_family(KB, Es, Is) :- timeless(KB, Es, Is).
emit_family(KB, Es, Is) :- head_rules(KB, Es, Is).
emit_family(KB, Es, Is) :- causal_laws(KB, Es, Is).
emit_family(KB, Es, Is) :- reactive_rules(KB, Es, Is).
emit_family(KB, Es, Is) :- denials(KB, Es, Is).
emit_family(KB, Es, Is) :- goals(KB, Es, Is).

item(KB, Kind, Payload, Start) :-
	current_predicate(KB:le_lps_item/3),
	KB:le_lps_item(Kind, Payload, ID),
	( item_start(KB, ID, S) -> Start = S ; Start = none ),
	\+ replaced_item(KB, ID, Start).

		 /*******************************
		 *   extends: bases and child   *
		 *******************************/

%   A knowledge base that extends others (`the knowledge base my token extends
%   erc20, pausable.`, lps2's docs/user/reference/le-for-lps.md §1.1) has their laws and
%   constraints as its own: the loader read them in (le_kbs:fetch_base/4), each
%   keeping its file's positions, so explanations cite the base. What is left
%   here is replacement: a labelled law or constraint of a base is left out
%   when the child says `this law replaces law <label> of <base>.`.

%!  item_origin(+Start, -Origin) is det.
%
%   `main` for a sentence of the document itself, else the resource (its
%   canonical id) whose positions Start is among.
item_origin(Start, Origin) :-
	(   integer(Start), le_grammar:resource_offset_unit(Unit), Start >= Unit
	->  Base is (Start // Unit) * Unit,
	    ( le_kbs:le_resource_base(Base, Id) -> Origin = Id ; Origin = unknown )
	;   Origin = main
	).

%   The base a replacement names: the resource as written in `extends`, or
%   its knowledge base's name.
base_named(KB, Name, Id) :-
	current_predicate(KB:le_kb_base/4),
	KB:le_kb_base(_, Res, Id, BaseName),
	( Name == Res ; Name == BaseName ; atom_string(Name, S), ( atom_string(Res, S) ; atom_string(BaseName, S) ) ), !.

replaced_item(KB, ID, Start) :-
	current_predicate(KB:le_lps_replaces/3),
	KB:le_lps_replaces(_, _-Label, BaseName-_),
	Label == ID,
	item_origin(Start, Origin), Origin \== main,
	base_named(KB, BaseName, Origin), !.

%!  extends_issues(+KB, +Entries, -Issues) is det.
%
%   Loud about what a child changes in its bases: each replacement is a note
%   (the ledger of a translation lists them too), a replacement that names
%   nothing is an error, and a law of the child that changes the same entry
%   on the same action as a law of a base, unlabelled, is an error — the two
%   would both apply, which is rarely what a child that restates a law means.
extends_issues(KB, Entries, Issues) :-
	(   current_predicate(KB:le_kb_base/4), KB:le_kb_base(_, _, _, _)
	->  findall(I, extends_issue(KB, Entries, I), Issues)
	;   Issues = []
	).

extends_issue(KB, _, le_lps_issue(Sev, Type, Desc, Start, 0)) :-
	current_predicate(KB:le_lps_replaces/3),
	KB:le_lps_replaces(ChildID, Kind-Label, BaseName-_),
	( item_start(KB, ChildID, Start) -> true ; Start = none ),
	(   base_named(KB, BaseName, Id),
	    KB:le_lps_item(_, _, Label), item_start(KB, Label, LS), item_origin(LS, Id)
	->  Sev = warning, Type = lps_replaces,
	    le_i18n:le_msg(lps_replaces_desc, [kind-Kind, label-Label, base-BaseName], Desc)
	;   Sev = error, Type = lps_replaces_unknown,
	    le_i18n:le_msg(lps_replaces_unknown_desc, [kind-Kind, label-Label, base-BaseName], Desc)
	).
extends_issue(KB, Entries, le_lps_issue(error, lps_extends_clash, Desc, CS, 0)) :-
	member(e(CT, CS), Entries), item_origin(CS, main),
	law_signature(CT, Sig),
	member(e(BT, BS), Entries), item_origin(BS, Id), Id \== main,
	KB:le_kb_base(_, _, Id, BaseName),
	law_signature(BT, Sig),
	\+ ( current_predicate(KB:le_lps_replaces/3), KB:le_lps_replaces(_, _, _),
	      item_id_at(KB, CS, CID), KB:le_lps_replaces(CID, _, _) ),
	lps_law_words(CT, Words),
	le_i18n:le_msg(lps_extends_clash_desc, [law-Words, base-BaseName], Desc).

item_id_at(KB, Start, ID) :-
	KB:le_source_info(_, Start, _, ID), atom(ID), !.

%   What a law changes: its kind, its action, its fluent, and which of the
%   action's arguments are the fluent's keys (or which constants).
law_signature(T, sig(K, EF/EN, FF/FN, Keys)) :-
	T =.. [K, happens(Ev, _, _), Fl|_], memberchk(K, [initiated, terminated, updated]),
	callable(Ev), compound(Fl),
	functor(Ev, EF, EN), functor(Fl, FF, FN),
	Fl =.. [_|FAs], ( FN > 0 -> append(KeyArgs, [_], FAs) ; KeyArgs = [] ),
	Ev =.. [_|EAs],
	maplist(key_place(EAs), KeyArgs, Keys).

key_place(EAs, K, P) :-
	(   var(K), nth1(I, EAs, A), A == K -> P = arg(I)
	;   atomic(K) -> P = const(K)
	;   P = other
	).

lps_law_words(T, Words) :-
	T =.. [K, happens(Ev, _, _), Fl|_],
	functor(Ev, EF, _), functor(Fl, FF, _),
	format(atom(Words), '~w ~w on ~w', [K, FF, EF]).

item_start(KB, ID, Start) :-
	current_predicate(KB:le_source_info/4),
	KB:le_source_info(_, Start, _, ID), !.

settings(KB, Es) :-
	findall(e(Term, Start),
		( item(KB, setting, Key-Value, Start), Term =.. [Key, Value] ),
		Es).

%!  declarations(+KB, -Entries) is det.
%
%   One list per role, each the most general term of every predicate declared
%   with that role. Emitted even when a program declares nothing of a kind, in
%   which case the list is empty and the term is dropped.
declarations(KB, Es) :-
	findall(e(Term, none),
		( member(Role-Functor, [fluent-fluents, event-events,
					action-actions, prolog_event-prolog_events]),
		  role_terms(KB, Role, Terms), Terms \== [],
		  Term =.. [Functor, Terms] ),
		Es).

role_terms(KB, Role, Terms) :-
	findall(T,
		( current_predicate(KB:le_lps_role/2),
		  KB:le_lps_role(F0/N, Role),
		  lps_functor(KB, F0/N, F),
		  functor(T, F, N) ),
		Terms0),
	sort(Terms0, Terms).

%!  defaults_declaration(+KB, -Entries, -Issues) is det.
%
%   `; <value> by default` on fluents (lps2's docs/user/reference/le-for-lps.md §2), as one
%   `defaults([balance(_, 0), owner('the zero address')])` beside fluents/1:
%   each term the fluent's most general term with its value place holding
%   the default. An LPS2 declaration (upstream LPS has none): the engine reads
%   a fluent whose key is bound and has no stored entry as holding it. A
%   default on anything but a fluent is reported and left out.
defaults_declaration(KB, Es, Is) :-
	findall(D-Ok,
		( current_predicate(KB:le_lps_default/2),
		  KB:le_lps_default(F0/N, V),
		  lps_functor(KB, F0/N, F),
		  functor(D, F, N), arg(N, D, V),
		  ( current_predicate(KB:le_lps_role/2), KB:le_lps_role(F0/N, fluent) -> Ok = true ; Ok = false ) ),
		Pairs),
	findall(D, member(D-true, Pairs), Ds0),
	sort(Ds0, Ds),
	( Ds == [] -> Es = [] ; Es = [e(defaults(Ds), none)] ),
	findall(le_lps_issue(warning, default_not_lps, Desc, none, 0),
		( member(_-false, Pairs), le_i18n:le_msg(default_not_lps_desc, [], Desc) ),
		Is).

%   The default of a fluent term, when it has one: Keys-Default, Keys the
%   term with its value place free.
fluent_default(KB, Fl, Key, Default) :-
	compound(Fl), functor(Fl, F, N),
	current_predicate(KB:le_lps_default/2),
	KB:le_lps_default(F0/N, Default),
	lps_functor(KB, F0/N, F), !,
	functor(Key, F, N),
	Fl =.. [_|As], Key =.. [_|Ks], append(KAs, [_], As), append(KAs, [_], Ks).

%!  default_issues(+KB, +Entries, -Issues) is det.
%
%   What a default makes suspicious (lps2's docs/user/reference/le-for-lps.md §2):
%     - `it is not the case that the balance of X is a thing` — a key always
%       holds a value, its default at least, so the test never succeeds;
%     - a count over a defaulted fluent counts the stored entries only;
%     - an initiation of a defaulted fluent with no termination in the same
%       action: one key could then hold two values.
default_issues(KB, Entries, Issues) :-
	(   current_predicate(KB:le_lps_default/2), KB:le_lps_default(_, _)
	->  findall(Issue, ( member(e(Term, Start), Entries), default_issue(KB, Entries, Term, Start, Issue) ), Issues0),
	    sort(Issues0, Issues)
	;   Issues = []
	).

default_issue(KB, _, Term, Start, le_lps_issue(warning, lps_default_absence, Desc, Start, 0)) :-
	sub_term(S, Term), compound(S), S = holds(not(Fl), _),
	fluent_default(KB, Fl, _, _),
	arg_last(Fl, V), var(V), once_in_term(V, Term),
	fluent_label(KB, Fl, Label),
	le_i18n:le_msg(lps_default_absence_desc, [fluent-Label], Desc).
default_issue(KB, _, Term, Start, le_lps_issue(warning, lps_default_count, Desc, Start, 0)) :-
	sub_term(S, Term), compound(S), S = holds(findall(_, Goals, L), _),
	is_list(Goals), member(holds(Fl, _), Goals), fluent_default(KB, Fl, _, _),
	sub_term(C, Term), compound(C), C = length(L2, _), L2 == L,
	fluent_label(KB, Fl, Label),
	le_i18n:le_msg(lps_default_count_desc, [fluent-Label], Desc).
default_issue(KB, Entries, initiated(happens(Ev, _, _), Fl, _), Start,
	      le_lps_issue(warning, lps_default_two_values, Desc, Start, 0)) :-
	fluent_default(KB, Fl, _, _),
	functor(Ev, EF, EN), functor(Fl, FF, FN),
	\+ ( member(e(terminated(happens(Ev2, _, _), Fl2, _), _), Entries),
	      functor(Ev2, EF, EN), functor(Fl2, FF, FN) ),
	fluent_label(KB, Fl, Label),
	le_i18n:le_msg(lps_default_two_values_desc, [fluent-Label], Desc).

arg_last(T, V) :- functor(T, _, N), N > 0, arg(N, T, V).

once_in_term(V, T) :- aggregate_all(count, ( sub_term(S, T), S == V ), 1).

%   A fluent's template words, for a message.
fluent_label(KB, Fl, Label) :-
	functor(Fl, F, N),
	(   ( current_predicate(KB:le_lps_functor/2), KB:le_lps_functor(F0/N, F) -> true ; F0 = F ),
	    current_predicate(KB:le_dict/1), KB:le_dict(D), D =.. [dict, [F0|As], _, WV|_],
	    length(As, N)
	->  findall(W, ( member(X, WV), ( var(X) -> W = '...' ; W = X ) ), Ws),
	    atomic_list_concat(Ws, ' ', Label)
	;   format(atom(Label), '~w', [F])
	).

%   `; known as f`, or LE2's derived functor when the author did not say.
lps_functor(KB, F0/N, F) :-
	(   current_predicate(KB:le_lps_functor/2),
	    KB:le_lps_functor(F0/N, F1)
	->  F = F1
	;   F = F0
	).

%   A goal is the declaration that this is a planning problem (§3.8). The
%   planning engine's settings are facts over five system templates
%   (i18n/system_templates.csv, planning_setting/3 below), written anywhere in
%   the knowledge base:
%
%       the maximum number of planned actions in a cycle is 1.
%       the planning horizon is 14.
%       the planning search is auto.
%
%   They become the options of the one `:- lps_engine(planning, Options)`
%   directive, in the order written. A document that does not say the search
%   gets search(bfs), as every document with a goal did before these
%   sentences existed.
planning_directive(KB, Es, Is) :-
	findall(O-I, planning_setting_entry(KB, O, I), Pairs),
	pairs_keys_values(Pairs, OLs, ILs),
	append(OLs, Stated), append(ILs, Is0),
	(   item(KB, goal, _, _)
	->  (   memberchk(search(_), Stated)
	    ->	Opts = Stated
	    ;	Opts = [search(bfs)|Stated]
	    ),
	    Es = [e((:- lps_engine(planning, Opts)), none)],
	    Is = Is0
	;   Es = [],
	    (	planning_setting_fact(KB, _, _, Start)
	    ->	le_i18n:le_msg(lps_planning_setting_no_goal, [], Desc),
		Is = [le_lps_issue(warning, lps_planning_setting_no_goal, Desc, Start, 0)|Is0]
	    ;	Is = Is0
	    )
	).

planning_setting_entry(KB, Opts, Issues) :-
	planning_setting_fact(KB, Functor, Value, Start),
	planning_setting(Functor, Option, Check),
	(   nonvar(Value), call(Check, Value)
	->  Opt =.. [Option, Value], Opts = [Opt], Issues = []
	;   Opts = [],
	    planning_setting_values(Functor, Allowed),
	    le_i18n:le_msg(lps_planning_setting_value, [value-Value, allowed-Allowed], Desc),
	    Issues = [le_lps_issue(error, lps_planning_setting_value, Desc, Start, 0)]
	).

%   A fact, not a rule: a setting is read before the program runs.
planning_setting_fact(KB, Functor, Value, Start) :-
	current_predicate(KB:le_source_info/4),
	KB:le_source_info(Ref, Start, _, _),
	catch(clause(KB:Head, true, Ref), _, fail),
	callable(Head), Head =.. [Functor, Value],
	planning_setting(Functor, _, _).

%!  planning_setting(?Functor, ?Option, ?Check) is nondet.
%
%   The system template's functor, the option of lps2's planning engine it
%   states (lps2's docs/user/reference/lps.md, "The planning engine"), and the
%   test of a value.
planning_setting(le_plan_concurrency, max_concurrency, positive_integer).
planning_setting(le_plan_horizon,     horizon,         positive_integer).
planning_setting(le_plan_nodes,       nodes,           positive_integer).
planning_setting(le_plan_search,      search,          plan_search).
planning_setting(le_plan_failure,     on_plan_failure, plan_failure).

positive_integer(N) :- integer(N), N > 0.
plan_search(S)  :- memberchk(S, [auto, bfs, greedy, astar]).
plan_failure(P) :- memberchk(P, [replan, reactive]).

planning_setting_values(le_plan_search,  'auto, bfs, greedy, astar') :- !.
planning_setting_values(le_plan_failure, 'replan, reactive') :- !.
planning_setting_values(_, '1, 2, 3, ...').

initial_states(KB, Es, Is) :-
	findall(E-I,
		( initially(KB, Body, Start),
		  initial_state_entry(KB, Body, Start, E, I0), at_start(Start, I0, I) ),
		Pairs),
	unzip(Pairs, Es, Is).

%   An `initially` sentence of the knowledge base holds in every run. One
%   written in a scenario holds in the run of that scenario only: the scenario
%   is the case, and where the case starts is part of it. (Until November 2026
%   such a sentence was read and then dropped without a word, so the run
%   started from nothing.)
initially(KB, Body, Start) :-
	item(KB, initially, Body, Start).
initially(KB, Body, Start) :-
	run_scenario(KB, Scenario, _),
	Scenario \== none,
	KB:scenario(Scenario, Terms),
	member(lps(initially, Body, Start, _End, _ID), Terms).

initial_state_entry(KB, Body, Start, [e(initial_state(Fluents), Start)], Issues) :-
	conjuncts(Body, Goals),
	lower_all(KB, Goals, none, Fluents0, Issues),
	maplist(bare_fluent, Fluents0, Fluents).

bare_fluent(holds(F, _), F) :- !.
bare_fluent(F, F).

%   Each observation carries the place of its sentence in the scenario, as a
%   rule does: the IDE's explanations link "the observation" to it. Until
%   December 2026 they carried none, and lps2 kept the line of the generated
%   text instead, which in the editor is some line of the opening comments.
%
%   An event that ends before cycle 2 is refused: a run starts from the state
%   at time 1, so LPS never observes it. Until 29 December 2026 it was left out
%   of the run without a word.
observations(KB, Es, Issues) :-
	run_scenario(KB, Scenario, Issues0),
	findall(le_lps_issue(error, lps_observed_too_early, Desc, Src, 0),
		( observed(KB, Scenario, _, T, Src), integer(T), T < 2,
		  le_i18n:le_msg(lps_observed_too_early_desc, [time-T], Desc) ),
		Early),
	append(Issues0, Early, Issues),
	findall(e(observe([Event], T2), Src),
		( observed(KB, Scenario, Event0, T2, Src), rename(Event0, Event) ),
		Es).

%!  le_lps_with_scenario(+Name, :Goal)
%
%   Translate with the scenario Name as the run's observations (`lps run
%   --scenario Name`). Without it the document's only scenario is run, or,
%   with several, the first one, and a warning names the others. Until 29
%   September 2026 the observations of every scenario were run together, as
%   if they were one history.
:- meta_predicate le_lps_with_scenario(+, 0).
le_lps_with_scenario(Name, Goal) :-
	setup_call_cleanup(asserta(chosen_scenario(Name), Ref), Goal, erase(Ref)).

:- dynamic chosen_scenario/1.

scenario_names(KB, Names) :-
	(   current_predicate(KB:scenario/2)
	->  findall(N, KB:scenario(N, _), Ns0), list_to_set(Ns0, Names)
	;   Names = []
	).

run_scenario(KB, Scenario, Issues) :-
	scenario_names(KB, Names),
	(   chosen_scenario(Chosen0)
	->  atom_string(Chosen, Chosen0),
	    (   memberchk(Chosen, Names)
	    ->  Scenario = Chosen, Issues = []
	    ;   atomic_list_concat(Names, ', ', NamesA),
		le_i18n:le_msg(lps_no_such_scenario_desc, [name-Chosen, names-NamesA], Desc),
		Scenario = none,
		Issues = [le_lps_issue(error, lps_no_such_scenario, Desc, none, 0)]
	    )
	;   Names = [First, _|_]
	->  Scenario = First,
	    atomic_list_concat(Names, ', ', NamesA),
	    le_i18n:le_msg(lps_several_scenarios_desc, [name-First, names-NamesA], Desc),
	    Issues = [le_lps_issue(warning, lps_several_scenarios, Desc, none, 0)]
	;   Names = [Only]
	->  Scenario = Only, Issues = []
	;   Scenario = none, Issues = []
	).

observed(KB, Scenario, Event0, T2, Src) :-
	(   Scenario \== none,
	    KB:scenario(Scenario, Terms), member(Term, Terms),
	    scenario_observation(Term, Event0, _T1, T2, Src)
	;   current_predicate(KB:lps_observe/3),
	    KB:lps_observe(Event0, _T1, T2),
	    Src = none
	).

scenario_observation(fact_with_source(lps_observe(E, T1, T2), S, _), E, T1, T2, Src) :-
	( integer(S), S > 0 -> Src = S ; Src = none ).
scenario_observation(lps_observe(E, T1, T2), E, T1, T2, none).

%!  alternative(+Body, -Alternative) is nondet.
%!  alternative(+Body, -Alternative, -Earlier) is nondet.
%
%   LPS has no disjunction of conditions about time: written as `;`, its
%   `holds/2` was called as a predicate that no program defines, and in a
%   constraint the failure was silent. `C if A or B` is `C if A` and `C if B`,
%   so a body with an `or` is one law, rule, constraint or definition for each
%   alternative, all with the place of the one sentence. Alternative is each
%   of them in turn, a body with no such `or`; a body without one is its own
%   only alternative, unchanged.
%
%   `it is not the case that (A or B)` is both `it is not the case that A` and
%   `it is not the case that B`. An `or` of comparisons and memberships only
%   (`the amount < 0 or the amount > 10`) is a goal that LPS runs as it is
%   written, and stays. An `or` that is left somewhere else (in a count, in a
%   conclusion) is refused by lower/5.
alternative(Body, Alternative) :-
	alternative(Body, Alternative, _).

%   Earlier: the alternatives before this one, in the order of the sentence.
alternative(Body, Alternative, Earlier) :-
	(   has_timed_or(Body)
	->  alternatives(Body, Alts),
	    append(Earlier, [Alternative|_], Alts)
	;   Alternative = Body, Earlier = []
	).

has_timed_or(B) :- var(B), !, fail.
has_timed_or(or(A, B)) :- !, \+ ( built_in_only(A), built_in_only(B) ).
has_timed_or(B) :- condition_wrapper(B, Inner, _, _), !, has_timed_or(Inner).
has_timed_or(not(A)) :- !, has_timed_or(A).
has_timed_or(and(A, B)) :- ( has_timed_or(A) -> true ; has_timed_or(B) ).

alternatives(B, [B]) :- \+ has_timed_or(B), !.
alternatives(or(A, B), Alts) :- !,
	alternatives(A, As), alternatives(B, Bs),
	append(As, Bs, Alts).
alternatives(and(A, B), Alts) :- !,
	alternatives(A, As), alternatives(B, Bs),
	findall(I-J, ( nth1(I, As, _), nth1(J, Bs, _) ), Pairs),
	maplist(both(As, Bs), Pairs, Alts).
alternatives(not(A), [Both]) :- !,
	alternatives(A, As),
	maplist(negated, As, Nots),
	le_grammar:list_to_conj(Nots, Both).
alternatives(B, Alts) :-
	condition_wrapper(B, Inner, F, Args), !,
	alternatives(Inner, Is),
	maplist(rewrap(F, Args), Is, Alts).

negated(A, not(A)).

%   (not findall: it would copy the variables the alternatives share with the
%   rest of the sentence)
both(As, Bs, I-J, and(A, B)) :- nth1(I, As, A), nth1(J, Bs, B).

rewrap(F, Args, Inner, B) :- B =.. [F, Inner|Args].

%   A place or a time around a condition: condition_wrapper(+B, -Inner, -Name, -Args).
condition_wrapper(le_at(G, S, E), G, le_at, [S, E]).
condition_wrapper(lps_at(G, T), G, lps_at, [T]).
condition_wrapper(lps_from_to(G, A, B), G, lps_from_to, [A, B]).
condition_wrapper(lps_from(G, T), G, lps_from, [T]).
condition_wrapper(lps_to(G, T), G, lps_to, [T]).

built_in_only(G) :- var(G), !, fail.
built_in_only(le_at(G, _, _)) :- !, built_in_only(G).
built_in_only(not(G)) :- !, built_in_only(G).
built_in_only(and(A, B)) :- !, built_in_only(A), built_in_only(B).
built_in_only(or(A, B)) :- !, built_in_only(A), built_in_only(B).
built_in_only(true) :- !.
built_in_only(G) :- builtin(G, _), !.

%!  timeless(+KB, -Entries, -Issues) is det.
%
%   Everything the author wrote as an ordinary LE fact or rule over templates
%   with no LPS role: the domain vocabulary (`scissors beats paper`), which LPS
%   calls timeless. Facts stay facts; a rule becomes `l_timeless/2`.
timeless(KB, Es, []) :-
	findall(E, timeless_entry(KB, E), Es0),
	%  and the clauses of its Prolog resources (a library's `.pl`, such as
	%  lib/lists' is_followed_by/3): LPS runs the program without LE's
	%  knowledge base, so they travel with it
	findall(E, resource_entry(KB, E), Es1),
	append(Es0, Es1, Es).

resource_entry(KB, e(Term, 0)) :-
	current_predicate(KB:le_prolog_resource/2),
	KB:le_prolog_resource(Cache, _),
	current_predicate(Cache:F/A), functor(H, F, A),
	\+ predicate_property(Cache:H, imported_from(_)),
	catch(clause(Cache:H, B), _, fail),
	(   B == true -> Term = H
	;   conj_goals(B, Gs), Term = l_timeless(H, Gs)
	).

timeless_entry(KB, e(Term, Start)) :-
	current_predicate(KB:le_source_info/4),
	KB:le_source_info(Ref, Start, _, _),
	catch(clause(KB:Head, Body, Ref), _, fail),
	timeless_head(KB, Head),
	rename(Head, Head1),
	(   Body == true
	->  Term = Head1
	;   alternative(Body, Body1),
	    strip_body(Body1, Goals),
	    Term = l_timeless(Head1, Goals)
	).

timeless_head(KB, Head) :-
	callable(Head),
	functor(Head, F, N),
	\+ le_kbs:is_system_predicate(F/N),
	\+ lps_role(KB, Head, _),
	\+ ( N =:= 1, planning_setting(F, _, _) ),
	F \== lps_observe.

%   The body of a timeless rule: LE's and/or tree, flattened, with its le_at
%   wrappers and its built-ins lowered. No times are involved by definition.
strip_body(Body, Goals) :-
	conjuncts(Body, Gs),
	maplist(plain_goal, Gs, Goals).

plain_goal(G0, G) :- strip_le_at(G0, not(N0)), !, plain_goal(N0, N), G = not(N).
plain_goal(G0, (A;B)) :- strip_le_at(G0, or(A0, B0)), !, plain_goal(A0, A), plain_goal(B0, B).
plain_goal(G0, (A,B)) :- strip_le_at(G0, and(A0, B0)), !, plain_goal(A0, A), plain_goal(B0, B).
plain_goal(G0, G) :- strip_le_at(G0, G1), builtin(G1, G2), !, G = G2.
plain_goal(G0, G) :- strip_le_at(G0, G1), rename(G1, G).

head_rules(KB, Es, Is) :-
	findall(E-I,
		( item(KB, head_rule, h(WHead, Body0), Start),
		  alternative(Body0, Body),
		  head_rule_entry(KB, WHead, Body, Start, E, I0), at_start(Start, I0, I) ),
		Pairs),
	unzip(Pairs, Es, Is).

%   `… at T if …` is an intensional fluent; `… from T1 to T2 if …` is a
%   composite event. Which is which is checked against the declaration rather
%   than assumed from the suffix, so a mismatch is reported instead of
%   silently producing a program that cannot fire.
head_rule_entry(KB, lps_at(F0, T), Body, Start, [e(l_int(holds(F, T), Goals), Start)], Is) :- !,
	rename(F0, F),
	body_goals(KB, Body, at(T), Goals, Is).
head_rule_entry(KB, lps_from_to(E0, T1, T2), Body, Start,
		[e(l_events(happens(E, T1, T2), Goals), Start)], Is) :- !,
	rename(E0, E),
	body_goals(KB, Body, from_to(T1, T2), Goals, Is).
head_rule_entry(KB, lps_from(E0, T1), Body, Start,
		[e(l_events(happens(E, T1, T2), Goals), Start)], Is) :- !,
	rename(E0, E),
	body_goals(KB, Body, from_to(T1, T2), Goals, Is).
head_rule_entry(KB, lps_to(E0, T), Body, Start,
		[e(l_events(happens(E, _, T), Goals), Start)], Is) :-
	rename(E0, E),
	body_goals(KB, Body, at(T), Goals, Is).

body_goals(_, true, _, [], []) :- !.
body_goals(KB, Body, Ctx, Goals, Issues) :-
	conjuncts(Body, Gs),
	lower_all(KB, Gs, Ctx, Goals, Issues).

%!  causal_laws(+KB, -Entries, -Issues) is det.
%
%   `when <trigger and conditions> then <effects>`. One law per effect.
causal_laws(KB, Es, Is) :-
	findall(E-I,
		( item(KB, when, r(Ante0, Cons), Start),
		  alternative(Ante0, Ante, Earlier),
		  causal_entry(KB, Ante, Earlier, Cons, Start, E, I0), at_start(Start, I0, I) ),
		Pairs),
	unzip(Pairs, Es, Is).

causal_entry(KB, Ante, Earlier, Cons, Start, Entries, Issues) :-
	conjuncts(Ante, AnteGoals),
	lower_all(KB, AnteGoals, when(T1, T2), Lowered, Is1),
	partition(is_happens, Lowered, Triggers, Conditions),
	(   Triggers = [happens(Ev, T1, T2)]
	->  conjuncts(Cons, ConsGoals),
	    (	member(C0, ConsGoals), bare_goal(C0, lps_becomes(_, _, _))
	    ->	not_earlier(Earlier, KB, AnteGoals, when(T1, T2), Guards, Is2)
	    ;	Guards = [], Is2 = []
	    ),
	    findall(e(Law, Start),
		    ( member(C, ConsGoals),
		      (	  bare_goal(C, lps_becomes(_, _, _))
		      ->  Guards \== never,
			  append(Conditions, Guards, Conditions1)
		      ;	  Conditions1 = Conditions
		      ),
		      causal_law(KB, happens(Ev, T1, T2), Conditions1, C, Law) ),
		    Entries),
	    append(Is1, Is2, Is3),
	    (	member(C, ConsGoals), has_timed_or(C)
	    ->	or_issue(I), Issues = [I|Is3]
	    ;	Issues = Is3
	    )
	;   length(Triggers, NT),
	    le_i18n:le_msg(lps_when_no_trigger_desc, [count-NT], Desc),
	    Entries = [],
	    Issues = [le_lps_issue(error, lps_when_no_trigger, Desc, Start, 0)|Is1]
	).

is_happens(happens(_, _, _)).

%   (the same goal, with the same variables: a lambda would copy them)
also_in(Goals, G) :- member(G1, Goals), G1 == G, !.

%!  not_earlier(+Earlier, +KB, +Goals, +Ctx, -Guards, -Issues) is det.
%
%   The laws made of the alternatives of one sentence (alternative/3) must
%   change a value once: `when a person arrives and the person is tall or the
%   person is loud then the count that is N becomes N + 1` counts one arrival
%   of a person who is both. So an update of a later alternative (Goals) also
%   asks, last, that no earlier one holds. Only what the earlier alternative
%   asks and this one does not is denied. An earlier alternative with another
%   event as its trigger is another happening, and changes the value by
%   itself. Guards is `never` when the earlier one asks nothing more: this
%   alternative then adds nothing.
not_earlier([], _, _, _, [], []).
not_earlier([E|Es], KB, Goals, Ctx, Guards, Issues) :-
	conjuncts(E, EGoals),
	exclude(also_in(Goals), EGoals, More),
	not_earlier(Es, KB, Goals, Ctx, Guards1, Is1),
	(   Guards1 == never
	->  Guards = never, Issues = Is1
	;   More == []
	->  Guards = never, Issues = Is1
	;   lower_all(KB, More, Ctx, Lowered, _),
	    member(L, Lowered), is_happens(L)
	->  Guards = Guards1, Issues = Is1
	;   sub_term(A, More), compound(A), arg(1, A, Each), nonvar(Each), Each = [each|_]
	->  or_issue(I), Guards = Guards1, Issues = [I|Is1]
	;   More = [Only], bare_goal(Only, not(Positive))
	->  lower_all(KB, [Positive], Ctx, Guard, Is2),
	    append(Guard, Guards1, Guards), append(Is2, Is1, Issues)
	;   le_grammar:list_to_conj(More, Conj),
	    lower_all(KB, [not(Conj)], Ctx, Guard, Is2),
	    append(Guard, Guards1, Guards), append(Is2, Is1, Issues)
	).

%   A value that arithmetic would refuse: a variable (whatever it holds, it
%   is already the new value) or a word. Numbers and expressions keep the
%   `is/2` goal they have always had.
plain_value(V) :- var(V), !.
plain_value(V) :- number(V), !, fail.
plain_value(V) :- atom(V), \+ current_arithmetic_function(V), !.
plain_value(V) :- string(V).

causal_law(KB, Trigger, Conds, C, Law) :-
	(   C = lps_becomes(Fluent0, Old, Expr)
	->  rename(Fluent0, Fluent),
	    %  `becomes` with an arithmetic expression needs the goal that
	    %  works it out; `becomes` with a value -- a variable the sentence
	    %  already bound, or a word like `obstacle` -- must NOT have one.
	    %  `New is obstacle` throws, which is how an update that simply
	    %  carries a symbol across used to stop the program.
	    (	plain_value(Expr)
	    ->	Law = updated(Trigger, Fluent, Old-Expr, Conds)
	    ;	append(Conds, [New is Expr], Cs),
		Law = updated(Trigger, Fluent, Old-New, Cs)
	    )
	;   lower(KB, C, none, Lowered, _),
	    (   Lowered = holds(not(F0), _)
	    ->  Kind = terminated
	    ;   Lowered = holds(F0, _)
	    ->  Kind = initiated
	    ;   Lowered = happens(initiate(F0), _, _)
	    ->  Kind = initiated
	    ;   Lowered = happens(terminate(F0), _, _)
	    ->  Kind = terminated
	    ;   fail
	    ),
	    worked_out_places(F0, F, Sums),
	    append(Conds, Sums, Cs),
	    Law =.. [Kind, Trigger, F, Cs]
	).

%!  worked_out_places(+Term0, -Term, -Goals) is det.
%
%   A place of an effect or of a conclusion written as a sum (`… by the first
%   time + 30`) is worked out before the fluent is stored or the action
%   attempted: the place gets a fresh variable, and `V is Sum` joins the
%   conditions. Without it the fluent held `10+30`, which a comparison still
%   worked out but a lookup by value (`… by 40`), the timeline and the
%   explanations did not. Dates (`date(Y,M,D)`) and words are left alone.
worked_out_places(T0, T, Goals) :-
	compound(T0), \+ arithmetic_place(T0), !,
	T0 =.. [F|Args0],
	foldl(worked_out_place, Args0, Args, [], Goals0),
	reverse(Goals0, Goals),
	T =.. [F|Args].
worked_out_places(T, T, []).

worked_out_place(A0, V, G0, [V is A0|G0]) :- arithmetic_place(A0), !.
worked_out_place(A, A, G, G).

arithmetic_place(E) :-
	compound(E),
	compound_name_arity(E, Op, N),
	memberchk(Op/N, [(+)/2, (-)/2, (*)/2, (/)/2, (//)/2, mod/2, (-)/1, min/2, max/2, abs/1]),
	E =.. [_|Args],
	forall(member(X, Args), ( var(X) ; number(X) ; arithmetic_place(X) )).

%   The conclusions of a reactive rule with the sums in their places worked
%   out first (worked_out_places/3).
worked_out_conclusions([], []).
worked_out_conclusions([C0|Cs0], Out) :-
	(   C0 = happens(E0, T1, T2)
	->  worked_out_places(E0, E, Gs), C = happens(E, T1, T2)
	;   C0 = holds(F0, T)
	->  worked_out_places(F0, F, Gs), C = holds(F, T)
	;   C = C0, Gs = []
	),
	worked_out_conclusions(Cs0, Rest),
	append(Gs, [C|Rest], Out).

reactive_rules(KB, Es, Is) :-
	findall(E-I,
		( item(KB, if, r(Ante0, Cons), Start),
		  alternative(Ante0, Ante),
		  reactive_entry(KB, Ante, Cons, Start, E, I0), at_start(Start, I0, I) ),
		Pairs),
	unzip(Pairs, Es, Is).

reactive_entry(KB, Ante, Cons, Start, [e(reactive_rule(A, C), Start)], Issues) :-
	conjuncts(Ante, AnteGoals),
	lower_all(KB, AnteGoals, at(T1), A, Is1),
	consequent_start(A, T1, TC),
	conjuncts(Cons, ConsGoals),
	lower_all(KB, ConsGoals, after(TC), C0, Is2),
	worked_out_conclusions(C0, C),
	append(Is1, Is2, Issues).

%   Where an untimed conclusion starts. With conditions about the state only,
%   at the time the conditions read. With an untimed event among the
%   conditions (`if the door opens then the guest enters`), at the END of that
%   event: the event's start is already past when the engine learns of the
%   event, so an action started there could never happen and the run failed.
%   The state conditions still read the state the event happened in.
consequent_start(A, T1, TC) :-
	(   member(happens(_, TS, TE), A), TS == T1, var(TE)
	->  TC = TE
	;   TC = T1
	).

denials(KB, Es, Is) :-
	findall(E-I,
		( item(KB, denial, Body0, Start),
		  alternative(Body0, Body),
		  denial_entry(KB, Body, Start, E, I0), at_start(Start, I0, I) ),
		Pairs),
	unzip(Pairs, Es, Is).

denial_entry(KB, Body, Start, [e(d_pre(Goals), Start)], Issues) :-
	conjuncts(Body, Gs),
	lower_all(KB, Gs, at(_), Goals, Issues).

goals(KB, Es, Is) :-
	findall(E-I,
		( item(KB, goal, Body, Start),
		  goal_entry(KB, Body, Start, E, I0), at_start(Start, I0, I) ),
		Pairs),
	unzip(Pairs, Es, Is).

goal_entry(KB, Body, Start, [e(achieve(Fluents), Start)], Issues) :-
	conjuncts(Body, Gs),
	lower_all(KB, Gs, none, Lowered, Issues),
	maplist(bare_fluent, Lowered, Fluents).

unzip(Pairs, Es, Is) :-
	pairs_keys_values(Pairs, EL, IL),
	append(EL, Es), append(IL, Is).

%   An issue raised while lowering a goal (which has no position of its own)
%   is placed at the sentence it came from.
at_start(Start, Is0, Is) :- maplist(issue_at(Start), Is0, Is).

issue_at(Start, le_lps_issue(S, T, M, none, C), le_lps_issue(S, T, M, Start, C)) :- !.
issue_at(_, I, I).


		 /*******************************
		 *	      lowering		*
		 *******************************/

%!  lower(+KB, +LEGoal, +Context, -LPSGoal, -Issues) is det.
%
%   One LE body goal to one LPS internal goal. Context supplies the times of an
%   untimed literal: `at(T)` for a condition, `from_to(T1,T2)` for a
%   consequent or a trigger, `none` where there is no time at all (the initial
%   state, a goal).

lower(KB, G0, Ctx, G, Is) :- strip_le_at(G0, G1), G1 \== G0, !, lower(KB, G1, Ctx, G, Is).

lower(_, true, _, true, []) :- !.

lower(KB, lps_at(G, T), _, Out, Is) :- !, lower(KB, G, at(T), Out, Is).
lower(KB, lps_from_to(G, A, B), _, Out, Is) :- !, lower(KB, G, from_to(A, B), Out, Is).
lower(KB, lps_to(G, T), _, Out, Is) :- !, lower(KB, G, from_to(_, T), Out, Is).
%   `… from T` names an event's start only. On a fluent it means nothing a
%   state can say (a fluent holds AT a time): read as `at T`, and said so.
lower(KB, lps_from(G, T), _, Out, Is) :- !,
	lower(KB, G, from_to(T, _), Out0, Is0),
	(   Out0 = holds(F, _)
	->  Out = holds(F, T),
	    le_i18n:le_msg(lps_from_on_fluent_desc, [], Desc),
	    Is = [le_lps_issue(warning, lps_from_on_fluent, Desc, none, 0)|Is0]
	;   Out = Out0, Is = Is0
	).

%   `initiate <fluent> from T1 to T2`: the suffix is parsed INSIDE the
%   initiate (it is written after the fluent), so its times are the effect's,
%   not the enclosing rule's.
lower(KB, lps_initiate(G), Ctx, happens(initiate(F), T1, T2), Is) :- !,
	inner_ctx(G, Ctx, Ctx1),
	lower(KB, G, Ctx1, Inner, Is),
	bare_fluent(Inner, F),
	times(Ctx1, T1, T2).
lower(KB, lps_terminate(G), Ctx, happens(terminate(F), T1, T2), Is) :- !,
	inner_ctx(G, Ctx, Ctx1),
	lower(KB, G, Ctx1, Inner, Is),
	bare_fluent(Inner, F),
	times(Ctx1, T1, T2).

%   Negation. A negated fluent is `holds(not F, T)` — LPS's own form, not a
%   Prolog `\+`; a negated event is `happens(not E, T1, T2)`. A negated
%   conjunction that reads the state (`it is not the case that` over several
%   conditions, one of them a fluent or an event) is `holds(not [G1, …], T)`,
%   which LPS evaluates as one conjunction at T (lps_query.pl); written as a
%   Prolog `not(…)` its `holds/2` would be called as an ordinary predicate,
%   which no program defines. Anything else is ordinary negation as failure.
lower(KB, not(G0), Ctx, Out, Is) :- !,
	lower(KB, G0, Ctx, Inner, Is),
	(   Inner = holds(F, T)       -> Out = holds(not(F), T)
	;   Inner = happens(E, T1, T2) -> Out = happens(not(E), T1, T2)
	;   conj_goals(Inner, Gs), Gs = [_, _|_],
	    once(( member(G, Gs), state_time(G, T) ))
	->  Out = holds(not(Gs), T)
	;   Out = not(Inner)
	).


%   Aggregates. LE gives `count([each|Elems], Goal, [Result])`; LPS evaluates a
%   findall inside `holds/2` so that its inner goals are resolved at the right
%   time (this is the shape the LE1 specimen produced, and what the engine
%   expects).
lower(KB, Agg, Ctx, goals(Out), Is) :-
	Agg =.. [Op, [each|Elems], Goal, Results],
	memberchk(Op, [count, sum, average, min, max, list]), !,
	conjuncts(Goal, Gs),
	lower_all(KB, Gs, Ctx, Inner, Is),
	agg_var(Elems, Elem),
	agg_var(Results, Result),
	aggregate_time(Inner, Ctx, T),
	aggregate_goal(Op, Elem, Inner, Result, T, Out).

%   A conjunction or disjunction that survived flattening -- which happens when
%   a nested `or` branch sits under a conjunct. Kept as a term rather than
%   flattened into the surrounding list, because the two are not the same.
lower(KB, and(A, B), Ctx, ','(A1, B1), Is) :- !,
	lower(KB, A, Ctx, A1, Is1), lower(KB, B, Ctx, B1, Is2), append(Is1, Is2, Is).
lower(KB, or(A, B), Ctx, ';'(A1, B1), Is) :- !,
	lower(KB, A, Ctx, A1, Is1), lower(KB, B, Ctx, B1, Is2), append(Is1, Is2, Is0),
	%  alternative/2 took apart every `or` of a rule's own conditions: one of
	%  fluents or events that is still here is where LPS has no reading of it
	(   built_in_only(or(A, B))
	->  Is = Is0
	;   or_issue(I), Is = [I|Is0]
	).

lower(_, G, _, Out, []) :- builtin(G, Out), !.

%   A plain literal. Its role decides the form; with no role it is a timeless
%   goal, called as Prolog at no particular time. Either way `; known as f`
%   applies, so a timeless template renamed in its declaration is renamed at
%   every use as well.
lower(KB, G, Ctx, Out, []) :-
	callable(G),
	(   lps_role(KB, G, Role)
	->  lps_literal(Role, G, Ctx, Out)
	;   rename(G, Out)
	).

or_issue(le_lps_issue(error, not_lps, Desc, none, 0)) :-
	le_i18n:le_msg(not_lps_or, [], What),
	le_i18n:le_msg(not_lps_desc, [what-What], Desc).

%   LE wraps an aggregate's element and result as var(Name, Var); the name is
%   for explanations and has no place in a program.
agg_var([var(_, V)], V) :- !.
agg_var([X], X) :- !.
agg_var(Xs, Xs).

lower_all(_, [], _, [], []).
lower_all(KB, [G|Gs], Ctx, Out, Issues) :-
	lower(KB, G, Ctx, G1, Is1),
	lower_all(KB, Gs, Ctx, Rest, Is2),
	(   G1 == true      -> Out = Rest
	;   G1 = goals(Many) -> append(Many, Rest, Out)
	%   a conjunction under one time (`the hunger of the person > 2 at the
	%   time`: the function's goal and the comparison) is its goals, in the
	%   list: nested, LPS called ','/2 as a goal of its own and stopped
	;   G1 = (_, _)      -> conj_goals(G1, Gs1), append(Gs1, Rest, Out)
	;   Out = [G1|Rest]
	),
	append(Is1, Is2, Issues).

lps_literal(fluent, G, Ctx, holds(G1, T)) :- rename(G, G1), ctx_time(Ctx, T).
lps_literal(event, G, Ctx, happens(G1, T1, T2)) :- rename(G, G1), times(Ctx, T1, T2).
lps_literal(action, G, Ctx, happens(G1, T1, T2)) :- rename(G, G1), times(Ctx, T1, T2).
lps_literal(prolog_event, G, Ctx, happens(G1, T1, T2)) :- rename(G, G1), times(Ctx, T1, T2).

%   Which time an untimed literal takes from its context. A fluent condition
%   inside a `when` holds at T1 -- the state the event happens IN -- which is
%   where upstream evaluates the conditions of a causal law; a consequent of a
%   reactive rule starts at the antecedent's time and ends whenever it ends.
ctx_time(at(T), T) :- !.
ctx_time(when(T1, _), T1) :- !.
ctx_time(after(T1), T1) :- !.
ctx_time(from_to(_, T2), T2) :- !.
ctx_time(none, _).

times(from_to(T1, T2), T1, T2) :- !.
times(when(T1, T2), T1, T2) :- !.
times(after(T1), T1, _) :- !.
times(at(T), T, _) :- !.
times(none, _, _).

%   `; known as f` applied to a literal.
rename(G0, G) :-
	(   compound(G0), current_kb(KB)
	->  G0 =.. [F0|Args],
	    length(Args, N),
	    lps_functor(KB, F0/N, F1),
	    G =.. [F1|Args]
	;   atom(G0), current_kb(KB)
	->  ( lps_functor(KB, G0/0, F1) -> G = F1 ; G = G0 )
	;   G = G0
	).

lps_role(KB, G, Role) :-
	callable(G),
	functor(G, F, N),
	current_predicate(KB:le_lps_role/2),
	KB:le_lps_role(F/N, Role), !.

%   An aggregate is TWO LPS goals: the findall, which the engine evaluates at
%   the aggregate's time (hence the holds/2 wrapper -- its inner goals are a
%   list, which is LPS's own findall convention), and the reduction, which is
%   ordinary Prolog. Returned as goals/1 so lower_all/5 splices them into the
%   condition list rather than nesting a ','/2 inside one element.
aggregate_goal(count, Elem, Inner, Result, T,
	       [holds(findall(Elem, Inner, L), T), length(L, Result)]) :- !.
aggregate_goal(sum, Elem, Inner, Result, T,
	       [holds(findall(Elem, Inner, L), T), sum_list(L, Result)]) :- !.
aggregate_goal(list, Elem, Inner, Result, T,
	       [holds(findall(Elem, Inner, L), T), L = Result]) :- !.
aggregate_goal(Op, Elem, Inner, Result, T,
	       [holds(findall(Elem, Inner, L), T), Goal]) :-
	memberchk(Op-Pred, [average-mean_list, min-min_list, max-max_list]),
	Goal =.. [Pred, L, Result].

%   The time the findall of an aggregate is evaluated at: the time its goals
%   read the state at. That is the context's time when they are untimed, and
%   the time they name when they say `at the time` — the context's time is
%   then a fresh variable (in a sentence whose other conditions name their
%   times too) that nothing binds, and the findall ran at no particular time.
aggregate_time(Inner, _, T) :-
	sub_term(S, Inner), compound(S), S = holds(_, T0), !,
	T = T0.
aggregate_time(_, Ctx, T) :-
	ctx_time(Ctx, T).

%   LE's built-ins, lowered to the Prolog LPS already runs.
builtin(le_ge(X, Y),          X >= Y).
builtin(le_le(X, Y),          X =< Y).
builtin(le_gt(X, Y),          X > Y).
builtin(le_lt(X, Y),          X < Y).
builtin(le_equal_to(X, Y),    X = Y).
builtin(le_not_equal_to(X, Y), X \= Y).
builtin(le_assign(X, Y),      G) :- assignment(X, Y, G).
builtin(le_is(X, Y),          G) :- assignment(X, Y, G).
builtin(le_is_in(X, L),       member(X, L)).
builtin(le_known(X),          ground(X)).
builtin(prolog_call(G),       G).

%   `X = Y` is arithmetic only when Y can be a number: a list (`the list =
%   [5, 7]`), a text or a name is not a formula, and `X is [5,7]` is a type
%   error at run time. Such a value is unified instead, as LE's own reasoner
%   does (reasoner.pl, le_assign/2).
assignment(X, Y, X = Y) :-
	nonvar(Y), not_arithmetic(Y), !.
assignment(X, Y, X is Y).

not_arithmetic(Y) :- is_list(Y), !.
not_arithmetic(Y) :- string(Y), !.
not_arithmetic(Y) :- nonvar(Y), Y = [_|_], !.       % never binds a variable to a list
not_arithmetic(Y) :- atom(Y), \+ arithmetic_constant(Y).

arithmetic_constant(pi).
arithmetic_constant(e).
arithmetic_constant(inf).
arithmetic_constant(infinite).
arithmetic_constant(nan).
arithmetic_constant(epsilon).
arithmetic_constant(max_tagged_integer).
arithmetic_constant(min_tagged_integer).
arithmetic_constant(random).
arithmetic_constant(random_float).
arithmetic_constant(cputime).
arithmetic_constant(realtime).

		 /*******************************
		 *	 resource budgets	*
		 *******************************/

%!  budget_goal(?Goal, ?Which, ?Of) is nondet.
%
%   The three sentences an author writes about what the *contract* this
%   program becomes may cost (i18n/system_templates.csv: `the gas of …`, `the
%   code size of the contract is …`, `the call data of … is … bytes`). They
%   are conditions of an ordinary integrity constraint, and LPS lowers them to
%   nothing: they are addressed to an exporter.
%   lpsPlus/migration/solidity/lps_solidity.pl reads them off the program and
%   checks each against what it measured of the contract it wrote — the sizes
%   from solc, the gas from an EVM replay of the program's own scenario —
%   refusing to emit a contract that breaks one
%   (lpsPlus/docs/strategy/ExtendingLanguagesCoverage.md §2.1.5 E2).
budget_goal(le_gas_of(Of, _),       gas,       Of).
budget_goal(le_code_size(_),        code_size, contract).
budget_goal(le_call_data_of(Of, _), call_data, Of).

%   And this is what one does when the program is *run* rather than deployed:
%   it says the figure is not modelled here, once, and fails. There is no
%   contract to measure in a run and no gas model yet (§2.1.4's G2), so the
%   alternative would be a budget that quietly holds — worse than no budget.
%   Defined in `user` because a compiled knowledge base is its own module and
%   resolves what it does not define there.
:- multifile
	user:le_gas_of/2,
	user:le_code_size/1,
	user:le_call_data_of/2.

user:le_gas_of(Of, _)       :- le_lps:budget_not_modelled(gas, Of).
user:le_code_size(_)        :- le_lps:budget_not_modelled(code_size, contract).
user:le_call_data_of(Of, _) :- le_lps:budget_not_modelled(call_data, Of).

:- dynamic budget_said/2.

budget_not_modelled(Which, Of) :-
	(   budget_said(Which, Of)
	->  true
	;   assertz(budget_said(Which, Of)),
	    budget_words(Which, Key),
	    le_i18n:le_msg(Key, [what-Of], M),
	    print_message(warning, format('~w', [M]))
	),
	fail.

budget_words(gas, budget_gas_not_modelled).
budget_words(code_size, budget_size_not_modelled).
budget_words(call_data, budget_calldata_not_modelled).

%!  user:le_largest_number(-N) is det.
%
%   `the largest whole number is *a number*` (i18n/system_templates.csv): the
%   largest value a whole number can take where this program is *deployed*.
%   It is here so that a program can say the bound its target enforces anyway
%   —
%
%       it must not be true that
%           a depositor deposits an amount
%           and the balance of the depositor is a second amount
%           and the largest whole number is a third amount
%           and second amount + amount > the third amount.
%
%   — and then mean the same thing in a run as on the chain: LPS refuses the
%   action, and the contract's checked `+` reverts (Panic 0x11) at the same
%   point. Without the sentence the two differ silently, which is what
%   lpsPlus/docs/strategy/ExtendingLanguagesCoverage.md §2.1.2 is about.
%
%   The figure is 2^256 - 1: the EVM's word, which is what
%   lpsPlus/migration/solidity/lps_solidity.pl gives every number it has no
%   narrower type for. A program deployed somewhere narrower says its own
%   bound with an ordinary constant instead.
:- multifile user:le_largest_number/1.

user:le_largest_number(115792089237316195423570985008687907853269984665640564039457584007913129639935).

strip_le_at(le_at(G, _, _), G) :- !.
strip_le_at(G, G).

conjuncts(true, []) :- !.
conjuncts(and(A, B), Gs) :- !, conjuncts(A, As), conjuncts(B, Bs), append(As, Bs, Gs).
conjuncts(','(A, B), Gs) :- !, conjuncts(A, As), conjuncts(B, Bs), append(As, Bs, Gs).
conjuncts(le_at(G, _, _), Gs) :- !, conjuncts(G, Gs).
conjuncts(G, [G]).


		 /*******************************
		 *   what LPS cannot express    *
		 *******************************/

%!  not_lps_issues(+KB, +Entries, -Issues) is det.
%
%   The check before the LPS text is written: a goal of the emitted program
%   that LPS has no reading for is an error at its sentence. The emitter
%   lowers what LPS can run (comparisons, arithmetic, membership,
%   aggregates) and passes anything else through as a timeless goal, which
%   LPS2 would then call as a relation of the program — so what is left of
%   LE's own vocabulary has to be caught here, or the program would silently
%   mean something else:
%     - `for all cases in which … it is the case that …`, and any sentence
%       the emitter could not lower (its le_at/lps_at wrappers are left);
%     - LE's built-ins with no LPS counterpart (date arithmetic, decision
%       tables, `the minimum of`, …: an `le_` goal still standing);
%     - a condition on an assumable (`; unknown`) or judged template: LPS
%       makes no assumptions, so the condition would simply fail;
%     - a condition answered by a service (`; via service`): LPS has none.
not_lps_issues(KB, Entries, Issues) :-
	findall(le_lps_issue(error, not_lps, Desc, Start, 0),
		( member(e(Term, Start), Entries),
		  term_goal(Term, G),
		  not_lps_goal(KB, G, What),
		  le_i18n:le_msg(not_lps_desc, [what-What], Desc) ),
		Issues0),
	list_to_set(Issues0, Issues).

%   The goals of an emitted term, wherever LPS evaluates one.
term_goal(reactive_rule(A, C), G) :- ( body_goal(A, G) ; body_goal(C, G) ).
term_goal(l_int(_, B), G) :- body_goal(B, G).
term_goal(l_events(_, B), G) :- body_goal(B, G).
term_goal(l_timeless(_, B), G) :- body_goal(B, G).
term_goal(initiated(_, _, B), G) :- body_goal(B, G).
term_goal(terminated(_, _, B), G) :- body_goal(B, G).
term_goal(updated(_, _, _, B), G) :- body_goal(B, G).
term_goal(d_pre(B), G) :- body_goal(B, G).

body_goal(V, _) :- var(V), !, fail.
body_goal(L, G) :- is_list(L), !, member(X, L), body_goal(X, G).
body_goal((A, B), G) :- !, ( body_goal(A, G) ; body_goal(B, G) ).
body_goal((A ; B), G) :- !, ( body_goal(A, G) ; body_goal(B, G) ).
body_goal(not(A), G) :- !, body_goal(A, G).
body_goal(\+(A), G) :- !, body_goal(A, G).
body_goal(holds(findall(_, A, _), _), G) :- !, body_goal(A, G).
body_goal(holds(not(F), T), G) :- !, body_goal(holds(F, T), G).
body_goal(goals(L), G) :- !, body_goal(L, G).
body_goal(X, X).

%   What a goal is that LPS cannot evaluate, in words (i18n keys).
%
%   The resource budgets are the exception among LE's own built-ins: they are
%   read by whoever deploys the program, not by LPS, so LPS keeps them as they
%   are written instead of refusing the program that carries one.
not_lps_goal(_, G, _) :- budget_goal(G, _, _), !, fail.
not_lps_goal(_, le_largest_number(_), _) :- !, fail.
not_lps_goal(_, G, What) :-
	compound(G), functor(G, F, N),
	memberchk(F/N, [le_at/3, lps_at/2, lps_from_to/3, lps_from/2, lps_to/2,
			 lps_initiate/1, lps_terminate/1, forall/2, for_all_cases/1]), !,
	(   ( F == forall ; F == for_all_cases ; sub_term(X, G), compound(X), functor(X, forall, 2) )
	->  le_i18n:le_msg(not_lps_universal, [], What)
	;   le_i18n:le_msg(not_lps_unlowered, [], What)
	).
not_lps_goal(_, G, What) :-
	compound(G), G =.. [Op, [each|_], _, _],
	memberchk(Op, [count, sum, average, min, max, list]), !,
	le_i18n:le_msg(not_lps_unlowered, [], What).
not_lps_goal(_, G, What) :-
	callable(G), functor(G, F, N), sub_atom(F, 0, _, _, le_), !,
	(   catch(le_kbs:builtin_goal_string(G, Name0), _, fail) -> Name = Name0
	;   format(string(Name), "~w/~w", [F, N])
	),
	le_i18n:le_msg(not_lps_builtin, [name-Name], What).
not_lps_goal(KB, G, What) :-
	callable(G), functor(G, F, N),
	current_predicate(KB:le_unknown/1),
	once(( clause(KB:le_unknown(U), _), callable(U), functor(U, UF, N),
	       ( UF == F ; functor(G1, UF, N), rename(G1, G2), functor(G2, F, N) ) )), !,
	le_i18n:le_msg(not_lps_assumable, [], What).
not_lps_goal(KB, G, What) :-
	callable(G), functor(G, F, N),
	current_predicate(KB:le_service_template/2),
	KB:le_service_template(F/N, Name), !,
	le_i18n:le_msg(not_lps_service, [name-Name], What).


		 /*******************************
		 *   defaults, made explicit    *
		 *******************************/

%!  lps_expand_defaults(+Terms, -Expanded) is det.
%
%   The same program with its fluent defaults (`defaults/1`) made explicit,
%   for a reader that has none — upstream LPS, or the legal view
%   (le_lps_legal.pl), whose state is a scenario of stated facts: every
%   read of a defaulted fluent in a constraint or a law's conditions becomes
%   two variants, the entry stored (its value) or absent (the default in its
%   place), and every update of one is preceded by a law that stores the
%   default when the entry is absent. That is the shape the Solidity
%   translator wrote before defaults existed (E13); defaults/1 is dropped.
lps_expand_defaults(Terms, Expanded) :-
	(   memberchk(defaults(Ds), Terms), Ds \== []
	->  findall(X, ( member(T, Terms), T \= defaults(_), expand_term_defaults(Ds, T, X) ), Expanded)
	;   exclude(==(defaults([])), Terms, Expanded)
	).

expand_term_defaults(Ds, d_pre(Cs0), d_pre(Cs)) :- !,
	copy_term(Cs0, Cs1),
	expand_reads(Ds, Cs1, Cs).
expand_term_defaults(Ds, T0, T) :-
	T0 =.. [K, Ev, F, Cs0], memberchk(K, [initiated, terminated]), !,
	copy_term(Ev-F-Cs0, Ev1-F1-Cs1),
	expand_reads(Ds, Cs1, Cs),
	T =.. [K, Ev1, F1, Cs].
expand_term_defaults(Ds, updated(Ev0, F0, Ch0, Cs0), T) :- !,
	copy_term(Ev0-F0-Ch0-Cs0, Ev-F-Ch-Cs1),
	expand_reads(Ds, Cs1, Cs),
	(   materialise_default(Ds, Ev, F, Ch, Cs, T)
	;   T = updated(Ev, F, Ch, Cs)
	).
expand_term_defaults(_, T, T).

%   The law that stores the default of an entry an update is about to read,
%   when it is absent — unless the conditions already read the entry (it is
%   there).
materialise_default(Ds, Ev, F, Ch, Cs, initiated(Ev, KeyD, CsD)) :-
	default_of(Ds, F, Key, D),
	Ev = happens(_, T1, _),
	\+ ( member(holds(G, T), Cs), T == T1, G \= not(_), same_key(Ds, G, Key) ),
	Key =.. [Fn|KAs], append(Ks, [_], KAs), append(Ks, [D], DAs), KeyD =.. [Fn|DAs],
	exclude(is_update_goal(Ch), Cs, Cs0),
	(   member(holds(not(G3), T3), Cs0), T3 == T1, same_key(Ds, G3, Key)
	->  CsD = Cs0
	;   CsD = [holds(not(Key), T1)|Cs0]
	).

%   Two terms of one defaulted fluent with the same keys (the same variables).
same_key(Ds, G, Key) :-
	default_of(Ds, G, KG, _),
	KG =.. [F|A1], Key =.. [F|A2],
	append(K1, [_], A1), append(K2, [_], A2), K1 == K2.

%   Each read of a defaulted fluent, stored or absent (nondeterministic:
%   one solution per variant). A read of a given value that is not the
%   default has no absent variant, and a term that tests a defaulted
%   entry's absence has none at all.
expand_reads(_, [], []).
expand_reads(Ds, [G|_], _) :-
	%  a test of a defaulted entry's absence never succeeds: no variant
	G = holds(not(F), _), default_of(Ds, F, _, _),
	functor(F, _, N), arg(N, F, V), var(V), !,
	fail.
expand_reads(Ds, [G|Gs], Out) :-
	(   G = holds(F, T), default_of(Ds, F, Key, D)
	->  (   Out = [G|Rest]
	    ;   functor(F, _, N), arg(N, F, V),
		( var(V) ; V == D ), V = D,
		Out = [holds(not(Key), T)|Rest]
	    )
	;   Out = [G|Rest]
	),
	expand_reads(Ds, Gs, Rest).

%   F is an instance of a defaulted fluent: Key its keys with the value free.
default_of(Ds, F, Key, D) :-
	compound(F), F \= not(_), F \= findall(_, _, _),
	functor(F, Fn, N), member(D0, Ds), functor(D0, Fn, N), !,
	arg(N, D0, D),
	F =.. [Fn|As], append(Ks, [_], As), append(Ks, [_], KAs), Key =.. [Fn|KAs].

is_update_goal(_-New, (X is _)) :- X == New.

		 /*******************************
		 *   the current KB, for rename *
		 *******************************/

:- thread_local current_kb_/1.

current_kb(KB) :- current_kb_(KB).

with_kb(KB, Goal) :-
	setup_call_cleanup(( retractall(current_kb_(_)), assertz(current_kb_(KB)) ),
			   Goal,
			   retractall(current_kb_(_))).


		 /*******************************
		 *	     the JSON		*
		 *******************************/

%!  le_lps_json(+Path) is det.
%
%   Writes the lps2's docs/dev/le-lps-interface.md §2 object to the current output, as one
%   line, so that a caller reading the child's stdout can find it. This is
%   transport 3.3.
le_lps_json(Path) :-
	read_file_to_string(Path, LEText, [encoding(utf8)]),
	le_lps_json_text(LEText).

le_lps_json_text(LEText) :-
	le_lps_text(LEText, Text, Provenance, Issues),
	le_lps_dict(Text, Provenance, Issues, Dict),
	json_write_dict(current_output, Dict, [width(0)]),
	nl.

%!  le_lps_dict(+Text, +Provenance, +Issues, -Dict) is det.
le_lps_dict(Text, Provenance, Issues, _{lps: Text, provenance: P, issues: I}) :-
	findall(_{index: N, line: Line, col: Col, kind: "le"},
		member(prov(N, Line, Col), Provenance), P),
	findall(_{severity: S, type: T, message: M, line: L, col: C},
		( member(le_lps_issue(S0, T0, M0, L, C), Issues),
		  atom_string(S0, S), atom_string(T0, T),
		  ( atom(M0) -> atom_string(M0, M) ; M = M0 ) ),
		I).

%   (lower/5, negation.) The goals of a lowered conjunction, flattened.
conj_goals(G, Gs) :- var(G), !, Gs = [G].
conj_goals((A, B), Gs) :- !, conj_goals(A, As), conj_goals(B, Bs), append(As, Bs, Gs).
conj_goals(goals(L), Gs) :- is_list(L), !, foldl([G, Acc0, Acc]>>(conj_goals(G, Gi), append(Acc0, Gi, Acc)), L, [], Gs).
conj_goals(G, [G]).

%   The time at which a goal reads the state.
state_time(holds(_, T), T).
state_time(happens(_, T, _), T).


		 /*******************************
		 *   where a predicate is used  *
		 *******************************/

%!  le_lps_occurrences(+KB, +LEText, +Offset, -Dict) is semidet.
%
%   The editor's "Show occurrences" for an LE-for-LPS document: the predicate
%   of the sentence at the character Offset, and each place of the document
%   that uses it. A search for the words under the cursor finds `the` and
%   `cell` in every line; this reads the document as the translator does.
%
%       _{le: "*a number* is beside *a number*", functor: is_beside, arity: 2,
%         occurrences: [_{start, end, line, kind}, ...]}
%
%   `kind` says what the place is: template (the declaration), fact, head (the
%   conclusion of a rule with `if`), condition, conclusion (after `then`),
%   initially, scenario. `line` is the line of `start`. Fails when no sentence
%   of a declared template is at Offset.
le_lps_occurrences(KB, LEText, Offset, Dict) :-
	findall(m(F/A, S, E, K), mention(KB, F/A, S, E, K), Ms0),
	sort(Ms0, Ms),
	findall(Len-FA,
		( member(m(FA, S, E, _), Ms), Offset >= S, Offset =< E, Len is E - S ),
		At0),
	keysort(At0, [_-(F/A)|_]),
	findall(_{start: S, end: E, line: Line, kind: K},
		( member(m(F/A, S, E, K), Ms), offset_line_col(LEText, S, Line, _) ),
		Occs0),
	sort(start, @=<, Occs0, Occs),
	(   catch(le_kbs:template_of(KB, F, A, _, Label), _, fail)
	->  true
	;   format(string(Label), "~w/~w", [F, A])
	),
	Dict = _{le: Label, functor: F, arity: A, occurrences: Occs}.

%   Each place of the document that names a predicate, with its characters.
mention(KB, F/A, S, E, template) :-
	current_predicate(KB:le_source_info/4),
	KB:le_source_info(Ref, S, E, template),
	catch(clause(KB:le_dict(D), true, Ref), _, fail),
	D =.. [dict, [F|Args]|_],
	length(Args, A).
%   A fact or a rule with no time: the head is from the start of the sentence
%   to its first condition.
mention(KB, FA, S, E, Kind) :-
	current_predicate(KB:le_source_info/4),
	KB:le_source_info(Ref, S0, E0, ID),
	ID \== template, integer(S0), integer(E0),
	catch(clause(KB:Head, Body, Ref), _, fail),
	a_template(KB, Head, HFA),
	(   Body == true
	->  FA = HFA, S = S0, E = E0, Kind = fact
	;   findall(M, in_term(KB, Body, none, condition, M), BodyMs),
	    (   FA = HFA, S = S0, head_end(BodyMs, E0, E), Kind = head
	    ;   member(m(FA, S, E, Kind), BodyMs)
	    )
	).
%   The sentences that only LPS has.
mention(KB, FA, S, E, Kind) :-
	current_predicate(KB:le_lps_item/3),
	KB:le_lps_item(ItemKind, Payload, ID),
	item_mention(KB, ItemKind, Payload, ID, m(FA, S, E, Kind)).
%   The sentences of the scenarios.
mention(KB, FA, S, E, Kind) :-
	current_predicate(KB:scenario/2),
	KB:scenario(_, Terms), member(Term, Terms),
	scenario_mention(KB, Term, m(FA, S, E, Kind)).

item_mention(KB, Kind, r(Ante, Cons), _, M) :-
	memberchk(Kind, [if, when]),
	(   in_term(KB, Ante, none, condition, M)
	;   in_term(KB, Cons, none, conclusion, M)
	).
item_mention(KB, denial, Body, _, M) :- in_term(KB, Body, none, condition, M).
item_mention(KB, goal, Body, _, M) :- in_term(KB, Body, none, condition, M).
item_mention(KB, initially, Body, _, M) :- in_term(KB, Body, none, initially, M).
item_mention(KB, head_rule, h(WHead, Body), ID, M) :-
	findall(BM, in_term(KB, Body, none, condition, BM), BodyMs),
	(   item_start(KB, ID, S0), integer(S0),
	    unwrapped(WHead, Head), a_template(KB, Head, FA),
	    head_end(BodyMs, S0, E),
	    M = m(FA, S0, E, head)
	;   member(M, BodyMs)
	).

scenario_mention(KB, fact_with_source(Fact, S, E), m(FA, S, E, scenario)) :-
	( Fact = lps_observe(Event, _, _) -> true ; Event = Fact ),
	a_template(KB, Event, FA).
scenario_mention(KB, lps(initially, Body, _, _, _), M) :-
	in_term(KB, Body, none, initially, M).

%   The head of a rule ends where its first condition starts.
head_end(BodyMs, Default, E) :-
	findall(S, member(m(_, S, _, _), BodyMs), Ss),
	(   Ss == [] -> E = Default ; min_list(Ss, E0), E is max(E0 - 1, 0) ).

unwrapped(lps_at(G, _), H) :- !, unwrapped(G, H).
unwrapped(lps_from_to(G, _, _), H) :- !, unwrapped(G, H).
unwrapped(lps_from(G, _), H) :- !, unwrapped(G, H).
unwrapped(lps_to(G, _), H) :- !, unwrapped(G, H).
unwrapped(le_at(G, _, _), H) :- !, unwrapped(G, H).
unwrapped(G, G).

a_template(KB, G, F/A) :-
	callable(G), functor(G, F, A),
	catch(le_kbs:template_of(KB, F, A, _, _), _, fail), !.

%   in_term(+KB, +Term, +Span, +Kind, -Mention): the sentences in a parsed
%   body. le_at(G, S, E) gives the characters of G. On a conjunction they are
%   the characters of its first sentence, which has no le_at of its own.
in_term(_, T, _, _, _) :- var(T), !, fail.
in_term(KB, le_at(G, S, E), _, Kind, M) :- !,
	in_term(KB, G, S-E, Kind, M).
in_term(KB, T, Span, Kind, M) :-
	connective(T, A, B), !,
	(   in_term(KB, A, Span, Kind, M)
	;   in_term(KB, B, none, Kind, M)
	).
in_term(KB, T, S-E, Kind, m(FA, S, E, Kind)) :-
	a_template(KB, T, FA), !.
in_term(KB, T, Span, Kind, M) :-
	compound(T),
	T =.. [_|Args],
	(   Args = [_] -> Next = Span ; Next = none ),
	member(Arg, Args),
	in_term(KB, Arg, Next, Kind, M).

connective(and(A, B), A, B).
connective(or(A, B), A, B).
connective((A, B), A, B).
connective((A ; B), A, B).
