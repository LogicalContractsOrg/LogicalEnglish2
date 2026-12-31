/** <module> Logical English Grammar and Parser
    
    This module implements the DCG for Logical English and the second-pass
    logic that transforms tokens into executable Prolog terms. It handles
    the structure of KBs, scenarios, queries, and templates.
*/

:- module(le_grammar, [parse_le_file/3, parse_le_text/3, parse_le_tokens/3, match_instance_to_template/6, match_instance_to_template/7, reconstruct_name/2,
    kb_items//1, second_pass_item/4, parse_literal/6, prepare_templates/2,
    set_token_pos/1, get_token_pos/1, is_id/1, is_article/1, is_reserved/1, is_ignorable/1, is_proper_name_atom/1, is_punct/1,
    extract_var_name_extension/2, unify_with_vmap_extension/5, post_parse_literal_hook/4, parse_node_extension/6, second_pass_item_extension/4,
    extract_var_name/2, unify_with_vmap/5, extract_simple_word/2, extract_var_info_from_words/3, head_noun_type/2,
    resolve_prolog_tokens/5]).

:- multifile extract_var_name_extension/2, unify_with_vmap_extension/5, post_parse_literal_hook/4, parse_node_extension/6, second_pass_item_extension/4, match_template_with_chaining/8.

%!  literal_parsed_hook(+Tokens, +Literal, +Instance) is semidet.
%
%   Called after each sentence of a rule, fact, query or LPS sentence is
%   matched to its template: Tokens are the sentence's tokens (each with its
%   source location), Literal the goal it became, Instance the template's
%   words with the arguments in place. It records nothing unless a module
%   defines it; le_readable.pl does, while it draws a program as a readable
%   document, to find where each sentence is and which template it uses.
:- multifile literal_parsed_hook/3.

:- use_module(le_entitlements, []).
:- use_module(tokenizer, [tokenize/2, tokenize_file/2, tokens_to_string/2]).
:- use_module(le_system_templates).
:- use_module(le_i18n).
:- use_module(library(dcg/basics)).
:- use_module(library(uri)).
:- use_module(library(rbtrees)).

% Source offsets at which a line's first token begins (see record_line_starts/1):
% what tells a section header from the same word inside a sentence.
:- thread_local line_start_offset/1.

%!  set_token_pos(+Pos:integer) is det.
%
%   Sets the current token position in a global variable (of this thread,
%   and not undone on backtracking, like the thread-local fact it was: a
%   retract and an assert at every token matched were a tenth of the time
%   of loading a large program).
set_token_pos(Pos) :-
    nb_setval(le_current_token_pos, Pos).

%!  get_token_pos(-Pos:integer) is det.
%
%   Gets the current token position (0 when none was set in this thread).
get_token_pos(Pos) :-
    ( nb_current(le_current_token_pos, P) -> Pos = P; Pos = 0).

:- thread_local current_le_target/1.

%!  set_le_target(+Target:atom) is det.
%
%   Records the target language declared by the document being parsed, so the
%   DCG can offer target-specific sentence forms. Reset by parse_le_tokens/3.
set_le_target(Target) :-
    retractall(current_le_target(_)),
    assertz(current_le_target(Target)).

%!  le_target(-Target:atom) is det.
%
%   The target of the document being parsed; `prolog` when none was declared.
le_target(Target) :-
    ( current_le_target(T) -> Target = T ; Target = prolog ).

%!  lps_target is semidet.
%
%   True while parsing a document that declared `the target language is: lps.`
lps_target :- current_le_target(lps).

:- thread_local current_allow_commas/1.

%!  set_allow_commas(+Val:boolean) is det.
%
%   Sets whether commas are allowed inside template instances.
set_allow_commas(Val) :-
    retractall(current_allow_commas(_)),
    assertz(current_allow_commas(Val)).

%!  get_allow_commas(-Val:boolean) is det.
%
%   Gets whether commas are allowed inside template instances.
get_allow_commas(Val) :-
    ( current_allow_commas(V) -> Val = V ; Val = true ).

%!  with_allow_commas(+Val:boolean, +DCGGoal)// is det.
%
%   DCG non-terminal that temporarily sets allow_commas to Val while executing DCGGoal,
%   ensuring the state is correctly restored on success, failure, or backtracking.
with_allow_commas(Val, DCGGoal, StateIn, StateOut) :-
    get_allow_commas(Old),
    set_allow_commas(Val),
    (   phrase(DCGGoal, StateIn, StateOut),
        set_allow_commas(Old)
    ;   set_allow_commas(Old),
        fail
    ).

:- discontiguous second_pass_item/4.
:- discontiguous second_pass_ontology_item/4.
:- discontiguous second_pass_scenario_item/4.
:- discontiguous second_pass_query_item/4.
:- discontiguous is_indent_or_comment/1.
:- discontiguous multi_word_var/3.
:- discontiguous is_operator/1.
:- discontiguous part_to_token/2.

%!  parse_le_file(+FilePath:atom, -Doc:term) is det.
%
%   Tokenizes and parses a Logical English file.
parse_le_file(FilePath, Doc, M) :-
    read_file_to_string(FilePath, Text, []),
    %  the document's own file, which its includes must not read again: a
    %  file of its scenarios that includes it (le_migration's cases_files)
    %  read the whole program a second time (le_kbs:fetch_resources/3)
    absolute_file_name(FilePath, Abs),
    (   nb_current(le_top_document, Saved) -> true ; Saved = none ),
    setup_call_cleanup(
        nb_setval(le_top_document, Abs),
        parse_le_text(Text, Doc, M),
        nb_setval(le_top_document, Saved)).

parse_le_text(Text, Doc, M) :-
    tokenize_for_language(Text, Tokens),
    with_source_text(Text, parse_le_tokens(Tokens, Doc, M)).

% The source text of the document being parsed, so that sentence parts whose
% exact spelling matters — the document and locator of a provenance trailer
% ("as stated in C-549/07 at paragraph 11") — can be read back verbatim rather
% than rebuilt from tokens (the tokenizer reads "07" as the number 7).
%   It is kept in a global variable of the thread, not in a clause: reading
%   a clause copies its term, and the whole text was copied at each trailer
%   read back (a quarter of the parse of an 85,000-line program).
current_source_text(Text) :-
    nb_current(le_source_text, t(Text)).

%!  with_source_text(+Text, :Goal) is semidet.
%
%   Runs Goal with Text as the current source text, restoring the previous one
%   afterwards: an included resource is parsed by a nested call.
:- meta_predicate with_source_text(+, 0).
with_source_text(Text, Goal) :-
    (   nb_current(le_source_text, Saved) -> true ; Saved = none ),
    setup_call_cleanup(
        nb_setval(le_source_text, t(Text)),
        Goal,
        nb_setval(le_source_text, Saved)).

% Included resources. Each .le resource of a load is parsed with its offsets
% moved into a range of its own — a multiple of resource_offset_unit that
% le_kbs:resource_base/2 allocates per resource — so that every source range
% recorded for it (a
% clause, a condition, an issue, a provenance record, a rule id "rule_<start>")
% is told apart from the including document's, whose offsets stay below the
% unit. le_kbs records which resource each base belongs to
% (le_resource_origin/3), and the explanation, issue and navigation code turns
% a moved offset back into "this resource, this offset".
resource_offset_unit(1000000000).

% The text of each resource parsed in the current load, by base, so that the
% second pass (which runs after all resources are merged) reads trailers back
% from the right text.
:- thread_local resource_source_text/2.

%!  register_resource_source_text(+Base, +Text) is det.
register_resource_source_text(Base, Text) :-
    assertz(resource_source_text(Base, Text)).


%!  offset_base(+Offset, -Base) is det.
%
%   The base of the document an offset belongs to: 0 for the including
%   document, the resource's base for a moved offset.
offset_base(Offset, Base) :-
    resource_offset_unit(Unit),
    Base is (Offset // Unit) * Unit.

%!  shift_tokens(+Base, +Tokens, -Shifted) is det.
%
%   The tokens of a resource with their offsets moved by Base.
shift_tokens(0, Tokens, Tokens) :- !.
shift_tokens(Base, Tokens, Shifted) :-
    maplist(shift_token(Base), Tokens, Shifted).

shift_token(Base, T, T1) :-
    (   compound(T),
        T =.. L,
        append(Front, [loc(S, E)], L),
        integer(S), integer(E)
    ->  S1 is S + Base, E1 is E + Base,
        append(Front, [loc(S1, E1)], L1),
        T1 =.. L1
    ;   T1 = T
    ).

%!  source_substring(+Start, +End, -String) is semidet.
%
%   The verbatim source text between two offsets: of the document being
%   parsed, or — for a moved offset — of the resource it belongs to.
source_substring(Start, End, String) :-
    integer(Start), integer(End), End >= Start,
    offset_base(Start, Base),
    (   Base =:= 0
    ->  current_source_text(Text)
    ;   resource_source_text(Base, Text)
    ),
    From is Start - Base,
    Len is End - Start,
    catch(sub_string(Text, From, Len, _, String), _, fail).


%!  parse_le_text(+Text:string, -Doc:term) is det.
%
%   Tokenizes and parses Logical English source text.
parse_le_text(Text, Doc) :-
    tokenize_for_language(Text, Tokens),
    parse_le_tokens(Tokens, Doc).

%!  tokenize_for_language(+Text, -Tokens) is det.
%
%   Tokenizes Text respecting the number locale of the language its first
%   statement declares: a first pass with the default (English/ISO) locale is
%   enough to read the opener; when the declared language uses different
%   number separators (e.g. Portuguese "1.234,56"), the text is re-tokenized
%   with that locale.
tokenize_for_language(Text, Tokens) :-
    tokenize(Text, Tokens0),
    (   once(le_i18n:detect_language_tokens(Tokens0, Lang)),
        le_i18n:language_param(Lang, decimal_sep, Dec),
        le_i18n:language_param(Lang, thousands_sep, Thou),
        Dec \== '', Thou \== '',
        (   \+ (Dec == '.', Thou == ',')
        ;   le_i18n:language_param(Lang, elisions, Els), Els \== []
        ;   le_i18n:language_param(Lang, contractions, Cons), Cons \== []
        )
    ->  tokenizer:tokenize(Text, Dec, Thou, Lang, Tokens)     % (its number locale and elisions)
    ;   Tokens = Tokens0
    ).

%!  parse_le_tokens(+Tokens:list, -Doc:term) is det.
%
%   Parses a list of tokens into a Logical English document structure.
%   Performs a second pass to resolve templates and variables.
parse_le_tokens(Tokens, doc(NewSections), M) :-
    ( le_kbs:do_log -> print_message(informational,'Parsing LE tokens...~n'); true),
    % Detect the program's language from its first statement (the opener
    % declared in i18n/languages.csv, e.g. "the target language is" /
    % "a linguagem alvo é"). Per O-1: when no opener matches, default to
    % English. The active language drives every kw//1 terminal below.
    ( le_i18n:detect_language_tokens(Tokens, Lang) -> true ; Lang = en ),
    le_i18n:set_le_language(Lang),
    retractall(current_le_target(_)),
    ( nonvar(M), M \== (-) ->
        retractall(M:le_lang(_)), assertz(M:le_lang(Lang))
    ; true ),
    % The line-start table belongs to THIS document (see next_section_start//0):
    % an included resource is parsed by a nested call, so save and restore.
    findall(O, line_start_offset(O), SavedStarts),
    (   setup_call_cleanup(record_line_starts(Tokens),
                           phrase(doc(Sections), Tokens),
                           restore_line_starts(SavedStarts))
    ->  true
        ;
        print_message(error, "DCG phrase(doc(Sections), Tokens) failed"),
        fail
    ),
    check_scenario_before_rules(Sections, M),
    % The resources of this load: a nested parse_le_tokens (none today) would
    % start its own numbering, so save and restore.
    findall(B-T, resource_source_text(B, T), SavedResources),
    setup_call_cleanup(
        retractall(resource_source_text(_, _)),
        ( le_kbs:fetch_resources(Sections, MergedSections, M),
          (   second_pass(MergedSections, NewSections, M) ->  true
              ;
              print_message(error, "second_pass failed"),
              fail
          ) ),
        ( retractall(resource_source_text(_, _)),
          forall(member(B-T, SavedResources), assertz(resource_source_text(B, T))) )).

check_scenario_before_rules(Sections, M) :-
    forall(
        ( nth1(_, Sections, scenario(Name, _, Start, End)),
          once((member(Other, Sections), is_rule_bearing_section(Other), section_start(Other, StartOther), StartOther > Start))
        ),
        ( le_i18n:le_msg(scenario_before_rules_desc, [name-Name], Desc),
          le_i18n:le_msg(scenario_before_rules_fix, [], Fix),
          (nonvar(M) -> assertz(M:le_issue(error, scenario_before_rules, Desc, Fix, Start, End)) ; true)
        )
    ).

section_start(kb(_, _, S, _), S).
section_start(scenario(_, _, S, _), S).
section_start(query(_, _, S, _), S).
section_start(ontology(_, S, _), S).
section_start(unknown_section(_, S, _), S).
section_start(meta(_), 0).
section_start(templates(_), 0).
section_start(constants(_, _, S, _), S).
section_start(predicates(_), 0).
section_start(fluents(_), 0).
section_start(events(_), 0).
section_start(actions(_), 0).
section_start(prolog_events(_), 0).
section_start(lps_setting(_, _, S, _), S).
section_start(provenance_required(S, _), S).
section_start(table(_, _, _, _, _, S, _), S).
section_start(services(_, _, S, _), S).
section_start(scenario_resources(_, _, S, _), S).
section_start(facts_background(_, S, _), S).
section_start(facts_background(_, _, S, _), S).

% Only KNOWLEDGE BASE rules count for the "scenario before rules" ordering check.
% Scenarios (and queries) may legitimately contain their own local rules, so they
% must NOT be treated as rule-bearing here — otherwise an earlier scenario would
% be wrongly flagged as appearing before a later scenario's rule.
is_rule_bearing_section(kb(_, Content, _, _)) :- member(Item, Content), is_rule_item(Item).
is_rule_bearing_section(unknown_section(Tokens, _, _)) :-
    member(word(W, _), Tokens),
    ( le_i18n:class_member(if, W) ; le_i18n:class_member(unless, W) ), !.

% The tokens of a rule label's provenance: everything up to the colon that
% ends the label (a URL is a quoted string, so its own colons are inside it).
rule_provenance_tokens([T|Ts]) --> [T], { \+ T = punctuation(':', _) }, !,
    rule_provenance_tokens(Ts).
rule_provenance_tokens([]) --> [].

% After a rule's label: a write-back (language.md §18.3), the rule, or a fact
% (label_fact).
labelled_item(ID, exception(Target, Body, Indent, Start, End, ID)) -->
    exception_sentence(Target, Body, Indent, Start, End), !.
labelled_item(ID, rule(Head, Body, Indent, Start, End, ID)) -->
    rule_after_label(Head, Body, Indent, Start, End), !.
labelled_item(ID, label_fact(Head, Start, End, ID)) -->
    template_instance(Head),
    { Head = [First|_], get_token_start(First, Start) },
    any_indent, t(punctuation('.', loc(_, End))).

% "rule <label> does not apply if <conditions>." or "rule <label> does not
% apply."
exception_sentence(Target, Body, Indent, Start, End) -->
    any_indent, kw_start(rule, Start), ( t(word(Target)) | t(number(Target)) ),
    kw(does_not_apply),
    any_indent(N),
    (   kw(if) -> body(Body, End)
    ;   any_indent, t(punctuation('.', loc(_, End))), { Body = none }
    ),
    { Indent = N }.

rule_after_label(Head, Body, Indent, Start, End) -->
    template_instance(Head),
    { Head = [First|_], get_token_start(First, Start) },
    any_indent(N),
    (   kw(if), t(punctuation(':')) ->
        numbered_body(Body, End)
    ;   kw(only_if) ->
        body(Body0, End), { Body = only_if(Body0) }
    ;   kw(if) ->
        body(Body, End)
    ;   kw(unless), t(punctuation(':')) ->
        numbered_body(Body0, End), { Body = unless(Body0) }
    ;   kw(unless) ->
        body(Body0, End), { Body = unless(Body0) }
    ),
    { Indent = N }.

%   What a label may stand before: a law, a reactive rule or a constraint, the
%   last in either wording.
lps_labelled_sentence(not_the_case(_, Body, Indent, Start, End), lps_denial(Body, Indent, Start, End)) :- !.
lps_labelled_sentence(Item, Item) :- functor(Item, F, _), memberchk(F, [lps_rule, lps_denial]).

%   The tokens of the fact, when what follows is one template instance and the
%   end of the sentence; nothing is consumed.
negated_fact_ahead(Head, S, S) :-
    (   template_instance(Head0, S, S1),
        any_indent(S1, S2), t(punctuation('.'), S2, _)
    ->  Head = Head0
    ;   Head = none
    ).

%   The conditions stand on several lines, the later ones opened by `and` or
%   `or` (a template instance runs over the ends of lines).
several_conditions(Tokens) :-
    append(_, [indent(_, _), word(W, _)|_], Tokens),
    ( le_i18n:class_member(and, W) ; le_i18n:class_member(or, W) ), !.

is_rule_item(rule(_, _, _, _, _, _)).
is_rule_item(rule_prov(_, _)).
is_rule_item(label_fact(_, _, _, _)).
is_rule_item(fact(_, _, _)).

% ---------------------------------------------------------------------------
% Lexicon-driven keyword terminals
%
% The DCG below matches keywords through kw//1 and friends rather than inline
% English atoms: the surface words come from i18n/keywords.csv for the ACTIVE
% language (set from the program's first statement), so the grammar STRUCTURE
% is shared across languages and only the terminals are data-driven.
% ---------------------------------------------------------------------------

%!  kw(+Key)// is nondet.
%
%   Matches one synonym (a word sequence, longest first) of keyword Key in the
%   active language, skipping indents/comments between words like t//1 does.
kw(Key) -->
    { le_i18n:kw_synonym_words(Key, Words) },
    kw_words(Words).

kw_words([]) --> [].
kw_words([W|Ws]) --> t(word(W)), kw_words(Ws).

%!  kw_start(+Key, -Start)// is nondet.
%
%   As kw//1, also returning the source start of the first word.
kw_start(Key, Start) -->
    { le_i18n:kw_synonym_words(Key, Words), Words = [W0|Ws] },
    t(word(W0, loc(Start, _))),
    kw_words(Ws).

%!  kw_loc(+Key, -Start, -End)// is nondet.
%
%   As kw//1, also returning the full source range of the matched phrase.
kw_loc(Key, Start, End) -->
    { le_i18n:kw_synonym_words(Key, Words) },
    (   { Words = [W] }
    ->  t(word(W, loc(Start, End)))
    ;   { Words = [W0|Ws] },
        t(word(W0, loc(Start, _))),
        kw_words_end(Ws, End)
    ).

kw_words_end([W], End) --> !, t(word(W, loc(_, End))).
kw_words_end([W|Ws], End) --> t(word(W)), kw_words_end(Ws, End).

%!  kw_words_eq(+Key, +Atoms) is semidet.
%
%   Atoms (a full word list) is exactly one synonym of Key in the active
%   language. Non-DCG counterpart of kw//1 for token-list checks.
kw_words_eq(Key, Atoms) :-
    le_i18n:kw_synonym_words(Key, Words),
    Words == Atoms, !.

%!  match_word_prefix(+Words, +Tokens, -Rest) is semidet.
%
%   Tokens starts with word tokens spelling Words; Rest is what follows.
match_word_prefix([], Rest, Rest).
match_word_prefix([W|Ws], [word(W0, _)|Ts], Rest) :-
    W0 == W,
    match_word_prefix(Ws, Ts, Rest).

%!  tokens_match_words(+Tokens, +Words) is semidet.
%
%   The token list spells exactly the given word list.
tokens_match_words([], []).
tokens_match_words([T|Ts], [W|Ws]) :-
    extract_simple_word(T, W0),
    W0 == W,
    tokens_match_words(Ts, Ws).

% DCG for Logical English
% doc(Sections) parses the entire document into a list of sections.
doc(Sections) --> { set_allow_commas(true) }, sections(Sections), any_indent.

% sections([S|Ss]) parses one or more sections.
sections([S|Ss]) --> section(S), !, sections(Ss).
sections([]) --> [].

% section(extends(...)) parses "the knowledge base <name> extends <base>, <base>."
% (lps2's docs/user/reference/le-for-lps.md §1.1): the bases are found the way included resources
% are, and give their templates, laws, constraints and timeless rules — never
% their `initially`, settings, scenarios or queries (le_kbs:fetch_resources/3).
% Tried before the kb sections, whose name would otherwise run on to the next
% `includes`.
section(extends(Name, Bases, Start, End)) -->
    any_indent, kw_start(kb_open, Start), kb_name_tokens_extends(Tokens), { Tokens \== [] },
    kw(kb_extends),
    { reconstruct_name(Tokens, Name) },
    resource_list(Bases, End).

% section(resources(...)) parses a resources inclusion section.
section(resources(Name, Resources, Start, End)) -->
    any_indent, kw_start(kb_open, Start), kb_name_tokens(Tokens), kw(resources_include), t(punctuation(':', _)),
    { reconstruct_name(Tokens, Name) },
    resource_list(Resources, End).

section(resources(Name, Resources, Start, End)) -->
    any_indent, kw_start(contract_open, Start), kb_name_tokens(Tokens), kw(resources_include), t(punctuation(':', _)),
    { reconstruct_name(Tokens, Name) },
    resource_list(Resources, End).

% section(facts_background(...)) parses "the facts background includes these
% resources: <program>, ...": programs used only to read facts from a text
% (le_background.pl; docs/user/reference/language.md §14.5). They are not
% read with the includes, and the program never reasons with them.
section(facts_background(Resources, Start, End)) -->
    any_indent, kw_start(facts_background_include, Start), t(punctuation(':', _)),
    resource_list(Resources, End).

% section(scenario_resources(...)) parses "the knowledge base <name> includes
% these scenarios: <file>, ...": files read as resources are, but whose
% scenarios and queries (with their `expects` lines) are kept, as are their
% rules and templates (le_kbs:fetch_resources/3; language.md §14).
section(scenario_resources(Name, Resources, Start, End)) -->
    any_indent, kw_start(kb_open, Start), kb_name_tokens(Tokens), kw(scenarios_include), t(punctuation(':', _)),
    { reconstruct_name(Tokens, Name) },
    resource_list(Resources, End).

section(scenario_resources(Name, Resources, Start, End)) -->
    any_indent, kw_start(contract_open, Start), kb_name_tokens(Tokens), kw(scenarios_include), t(punctuation(':', _)),
    { reconstruct_name(Tokens, Name) },
    resource_list(Resources, End).

% section(services(...)) parses a services declaration (docs/user/reference/language.md §17.6):
%     the knowledge base kb includes these services:
%         matcher at https://models.example.org/embed as a semantic matcher,
%         judge at llm:openai/gpt-oss-120b as a judgment assistant.
section(services(Name, Services, Start, End)) -->
    any_indent, kw_start(kb_open, Start), kb_name_tokens(Tokens), kw(services_include), t(punctuation(':', _)),
    { reconstruct_name(Tokens, Name) },
    service_list(Services, End).

% section(kb(...)) parses a knowledge base section.
section(kb(Name, Content, Start, End)) -->
    any_indent, kw_start(kb_open, Start), kb_name_tokens(Tokens), kw(kb_include), t(punctuation(':', _)),
    { reconstruct_name(Tokens, Name) },
    { ( le_kbs:do_log -> print_message(informational,'Parsing KB: ~w~n' - [Name]); true) },
    kb_content(Content, End),
    { ( le_kbs:do_log -> print_message(informational,'Finished KB: ~w~n' - [Name]); true) }.

section(kb(Name, Content, Start, End)) -->
    any_indent, kw_start(contract_open, Start), kb_name_tokens_contract(Tokens), kw(contract_states), t(punctuation(':', _)),
    { reconstruct_name(Tokens, Name) },
    { ( le_kbs:do_log -> print_message(informational,'Parsing KB (contract): ~w~n' - [Name]); true) },
    kb_content(Content, End),
    { ( le_kbs:do_log -> print_message(informational,'Finished KB (contract): ~w~n' - [Name]); true) }.

% A misplaced expectation: an "expects answers [...]" line prefixed with a section
% keyword such as 'query', e.g. "query one expects answers [...]" written inside a
% scenario. Tried before the scenario/query section rules so it is reported as a
% clear syntactic error instead of silently starting a bogus query section that
% swallows the real queries.
section(misplaced_expectation(Start, End)) -->
    any_indent, t(word(Kw, loc(Start, _))),
    { ( le_i18n:class_member(query, Kw) -> true ; le_i18n:class_member(scenario, Kw) ) },
    section_name_tokens(NameTokens),
    kw(expects), ( kw(answers) -> [] ; [] ),
    t(punctuation('[')), list_elements(_), t(punctuation(']')),
    (   kw(and_any_unknowns) -> []
    ;   kw(and_unknowns), t(punctuation('[')), list_elements(_), t(punctuation(']')) -> [] ; [] ),
    (   any_indent, t(punctuation('.', loc(_, End))) -> [] ; { get_token_pos(End) } ),
    {   reconstruct_name(NameTokens, Name),
        le_i18n:le_msg(misplaced_expectation_desc, [kw-Kw, name-Name], Desc),
        le_i18n:le_msg(misplaced_expectation_fix, [kw-Kw], Fix),
        ( le_kbs:current_compiling_module(M), nonvar(M)
          -> assertz(M:le_issue(error, misplaced_expectation, Desc, Fix, Start, End))
          ;  true )
    }.

% section(provenance_required(...)) parses the program-level statement
% "scenario facts require provenance." — every scenario fact must then carry a
% provenance trailer (see fact_prov below), or the verifier warns. Tried before
% the scenario section, whose keyword it shares in English.
section(provenance_required(Start, End)) -->
    any_indent, kw_start(provenance_required, Start),
    t(punctuation('.', loc(_, End))).

% section(scenario(...)) parses a scenario section.
% "scenario <name> is, as stated in <document>:" gives its facts a default
% provenance (docs/user/reference/language.md §17.1): the header's trailers are kept as a
% scenario_provenance(Tokens, Start, End) item ahead of the facts.
section(scenario(Name, Content, Start, End)) -->
    any_indent, kw_start(scenario, Start), section_name_tokens(Tokens), kw(marker_is),
    (   t(punctuation(',', loc(PS, _))), trailer_ahead
    ->  rule_provenance_tokens(ProvTokens), { ProvTokens \== [] },
        t(punctuation(':', loc(_, PE))),
        { Default = [scenario_provenance(ProvTokens, PS, PE)] }
    ;   t(punctuation(':', _)), { Default = [] }
    ),
    { reconstruct_name(Tokens, Name) },
    kb_content(1, Content0, End),
    { append(Default, Content0, Content) }.

% section(query(...)) parses a query section. The body is captured with its
% indentation preserved (like a rule body) so it can be a full body expression —
% and / or / "it is not the case that …" / "for all cases …" — not just a single
% template instance. The whole body is one raw item, parsed in the second pass.
section(query(Name, [query_raw(BodyTokens, BStart, End)], Start, End)) -->
    any_indent, kw_start(query, Start), section_name_tokens(Tokens), kw(marker_is), t(punctuation(':', _)),
    { reconstruct_name(Tokens, Name) },
    body(BodyTokens, End),
    { ( body_first_start(BodyTokens, BStart) -> true ; BStart = Start ) }.

% section(table(...)) parses a decision table written as a section of its own.
% The same block is also an item of a knowledge base or a scenario
% (kb_items//1), so the grammar of a table lives in table_block//1.
section(Section) --> table_block(Section).

% section(view(...)) parses a view (docs/user/reference/language.md §17.10): "the view <name>
% is:" and its sentences, which say how a screen shows the program — which
% facts the case states, which query is the result, what is shown beside it.
% The lines are kept as tokens and interpreted by le_views.pl against the whole
% program (its templates, queries and scenarios), so a view may name what an
% included resource declares.
section(view(Name, Rows, Start, End)) -->
    any_indent, kw_start(view_open, Start),
    section_name_tokens(NameTokens), { NameTokens \== [] },
    kw(marker_is), t(punctuation(':', loc(_, HEnd))),
    table_rows(Rows),
    {   reconstruct_name(NameTokens, Name),
        ( last(Rows, row(_, _, End0)) -> End = End0 ; End = HEnd )
    }.

% section(service_cells(...)) parses the cells of a service whose address is a
% workbook (docs/user/reference/language.md §17.6): "the cells of service <name>
% are:" and its sentences, each an instance of a template the service backs
% with cell references in its places ("the tax on "B2" is "B7"."). Like a
% view, the lines are kept as tokens and read by le_sheet_cells.pl against the
% whole program.
section(service_cells(Name, Rows, Start, End)) -->
    any_indent, kw_start(cells_open, Start),
    cells_name_tokens(NameTokens), { NameTokens \== [] },
    kw(cells_are), t(punctuation(':', loc(_, HEnd))),
    table_rows(Rows),
    {   reconstruct_name(NameTokens, Name),
        ( last(Rows, row(_, _, End0)) -> End = End0 ; End = HEnd )
    }.

% section(ontology(...)) parses an ontology section.
section(ontology(Content, Start, End)) -->
    any_indent, kw_start(ontology, Start), t(punctuation(':', _)),
    kb_content(Content, End).

% section(predicates(...)) parses a predicates declaration section.
section(predicates(Dicts)) -->
    any_indent, kw(predicates), t(punctuation(':', _)),
    templates(Dicts).

% section(templates(...)) parses a templates declaration section.
section(templates(Dicts)) -->
    any_indent, kw(templates), t(punctuation(':', _)),
    templates(Dicts).

% section(functions(...)) parses "the functions are:" (docs/user/reference/language.md
% §2.4). Its lines are templates, declared exactly as `the templates are:`
% declares them, and each must be of the form "... is *a value*": the last
% place, after the copula, is the value the function gives. Such a template may
% then be written WITHOUT that last place wherever a value is expected —
% `the price of a cup with capacity 200 > 10` — which is what
% check_function_application/7 does when the sentence is read.
%
% The mark is the term function(Arity) in the dict's Globals field, which is
% where LE already keeps "this template's value can be written without its last
% argument" (the field is otherwise the names of `the constants are:`). It
% therefore inherits the ordering rule that matters: a goal that BINDS a value
% is placed before the literal that uses it (is_global_extra_goal/2).
section(functions(Dicts)) -->
    any_indent, kw(functions), t(punctuation(':', _)),
    templates(Dicts0),
    { maplist(as_function_dict, Dicts0, Dicts) }.

% section(constants(...)) parses "the constants are:" (docs/user/reference/language.md §2.3).
% Each line names one value — `the unlimited allowance is 115…` — and is short
% for a template that names its value, and one fact:
%     the value of the unlimited allowance is *a number*   (its name: the unlimited allowance)
%     the value of the unlimited allowance is 115….
% The name is then a global (§6.0) wherever a rule, a scenario or a query uses
% it, and the fact is timeless (an LPS law reads it at any time). The type of
% the value is taken from the literal: a number, a text, or a name.
%
% A constant can cite its source like a fact (`the rate is 0.2, as stated in
% the act at section 4.`), and the header can cite one for every line that
% cites none (`the constants are, as stated in the act:`), which saves a
% citation per line when all of them come from one document. Until December
% 2026 a trailer on a line became part of the value, and the rules that used
% the constant silently failed (MigrationsRenewalPlan §4, defect 4).
section(constants(Dicts, Facts, Start, End)) -->
    any_indent, kw_start(constants, Start),
    (   t(punctuation(',', _)), rule_provenance_tokens(HeaderProv), { HeaderProv \== [] }
    ->  []
    ;   { HeaderProv = [] }
    ),
    t(punctuation(':', loc(_, HEnd))),
    constant_lines(Dicts, Facts0, HEnd, End),
    { maplist(constant_default_provenance(HeaderProv), Facts0, Facts) }.


% section(fluents(...)) parses a fluents declaration section.
section(fluents(Dicts)) -->
    any_indent, kw(fluents), t(punctuation(':', _)),
    templates(Dicts).

% section(events(...)) parses an events declaration section.
section(events(Dicts)) -->
    any_indent, kw(events), t(punctuation(':', _)),
    templates(Dicts).

% section(actions(...)) and section(prolog_events(...)) are the two declaration
% sections LPS needs and plain LE has no use for (lps2's docs/user/reference/le-for-lps.md §2).
% LPS distinguishes ACTIONS, which the agent performs and whose preconditions
% are checked, from EVENTS, which happen to it; that distinction is
% load-bearing in the engine and cannot be inferred from use. Both are ordinary
% template sections — only the role differs, and le_kbs records it.
section(actions(Dicts)) -->
    any_indent, kw(actions), t(punctuation(':', _)),
    templates(Dicts).

section(prolog_events(Dicts)) -->
    any_indent, kw(prolog_events), t(punctuation(':', _)),
    templates(Dicts).

% section(meta(...)) parses a meta-information section (the target-language
% opener; its phrase per language comes from i18n/languages.csv). The declared
% execution target (an atom from le_allowed_target/1) is captured so the loader
% can select the backend; an unrecognised target makes this rule fail, falling
% back to unknown_section as before.
section(meta(Target)) -->
    any_indent,
    { le_i18n:le_active_language(Lang),
      ( le_i18n:language_opener(Lang, OpenerWords) -> true
      ; le_i18n:language_opener(en, OpenerWords) ) },
    kw_words(OpenerWords),
    t(punctuation(':', _)), t(word(Target)), { le_allowed_target(Target) },
    t(punctuation('.', _)),
    %  The declared target is needed DURING the parse, not only after it: the
    %  LPS sentence forms (kb_item(lps_*)) are gated on it so that a plain-LE
    %  document keeps exactly the grammar it has today. The declaration is the
    %  first section, so by the time any rule is read the flag is set.
    { set_le_target(Target) }.

% section(lps_setting(...)) parses one of the LPS run-length settings, which
% are written at the top level of a document rather than inside a knowledge
% base -- they are about the run, not about the domain.
section(lps_setting(Key, Value, Start, End)) -->
    { lps_target },
    any_indent, { member(Key-Kw, [maxTime-lps_max_time,
                                  maxRealTime-lps_max_real_time,
                                  minCycleTime-lps_min_cycle_time]) },
    kw_start(Kw, Start),
    t(number(Value)),
    any_indent, t(punctuation('.', loc(_, End))).

% section(unknown_section(...)) is a fallback for unrecognized sections.
section(unknown_section(Tokens, Start, End)) -->
    [T], { get_token_start(T, Start) },
    consume_until_next_section(Ts),
    { append([T], Ts, Tokens) },
    { last(Tokens, Last), ( get_token_end(Last, End) -> true ; End = Start) }.

% The file (or URL) a loaded table reads: every token up to the ',' or ':'.
table_source_tokens([T|Ts]) -->
    [T], { \+ is_punctuation(T, ','), \+ is_punctuation(T, ':'), T \= indent(_, _) }, !,
    table_source_tokens(Ts).
table_source_tokens([]) --> [].

hit_policy(first) --> kw(first_match), !.
hit_policy(all) --> kw(all_matches), !.
hit_policy(unique) --> kw(unique_match).

% table_block(Table) parses a decision table (docs/user/reference/language.md §17.3):
%     the table shipping is, with first match:
%         band | weight kg | cost
%         s    | <= 1      | 5
% or, with its rows in a CSV file,
%     the table postcode_region is loaded from postcodes.csv, with unique match:
%         postcode | region
% The header and the rows are kept as token lines; le_tables.pl interprets them
% in the second pass, where the template the table is bound to is known.
% Either header may end with ", with provenance <provenance>" (as a labelled
% rule, §15.5): the block is then table_prov(Table, ProvTokens).
table_block(Section) --> table_block(_, Section).

table_block(Indent, Section) -->
    any_indent(Indent), kw_start(table_open, Start),
    section_name_tokens(NameTokens), { NameTokens \== [] },
    kw(marker_is),
    (   kw(table_loaded_from)
    ->  table_source_tokens(SrcTokens), { SrcTokens \== [],
        reconstruct_resource_name(SrcTokens, File), Source = file(File) }
    ;   { Source = inline }
    ),
    (   t(punctuation(',', _)), kw(with_provenance)
    ->  rule_provenance_tokens(ProvTokens), { Policy = unique }
    ;   t(punctuation(',', _)), kw(table_with)
    ->  hit_policy(Policy),
        (   t(punctuation(',', _)), kw(with_provenance)
        ->  rule_provenance_tokens(ProvTokens)
        ;   { ProvTokens = [] }
        )
    ;   { Policy = unique, ProvTokens = [] }
    ),
    t(punctuation(':', loc(_, HEnd))),
    table_line(Header, _, HLineEnd),
    { ( has_cell_separator(Header) -> RowsHaveCells = true ; RowsHaveCells = false ) },
    table_data_rows(RowsHaveCells, Rows),
    {   reconstruct_name(NameTokens, Name),
        (   last(Rows, row(_, _, End0)) -> End = End0
        ;   HLineEnd > HEnd -> End = HLineEnd
        ;   End = HEnd
        ),
        Table = table(Name, Policy, Source, Header, Rows, Start, End),
        ( ProvTokens == [] -> Section = Table ; Section = table_prov(Table, ProvTokens) )
    }.

% The rows of a decision table: the lines that hold a cell separator. A table
% may be written inside a knowledge base or a scenario, among its rules and
% facts (docs/user/reference/language.md §17.3), so the rows end at the first
% line that is not one — an ordinary sentence, which belongs to the section the
% table sits in — and not only at the next section header. A row with the wrong
% number of cells is still a row (table_row_width says so); a line with no cell
% separator at all is not.
%
% A table of a SINGLE column has no separator to go by: its rows are lines like
% any other, so they run to the next section, as every table's did. Such a table
% is written as a section of its own.
table_data_rows(false, Rows) --> table_rows(Rows).
table_data_rows(true, [row(Ts, S, E)|Rs]) -->
    \+ next_section_start, table_line(Ts, S, E), { has_cell_separator(Ts) }, !,
    table_data_rows(true, Rs).
table_data_rows(true, []) --> [].

has_cell_separator(Tokens) :-
    member(T, Tokens), extract_simple_word(T, '|'), !.

% One line of a table: the tokens between two line breaks (comments dropped,
% comment-only lines skipped). Stops at the next section. Used by the view
% section, whose lines are sentences rather than rows.
table_rows([row(Ts, S, E)|Rs]) -->
    \+ next_section_start, table_line(Ts, S, E), !, table_rows(Rs).
table_rows([]) --> [].

table_line(Tokens, S, E) -->
    [indent(_, _)],
    table_line_tokens(Tokens0),
    {   exclude(is_indent_or_comment, Tokens0, Tokens1) },
    (   { Tokens1 == [] }
    ->  table_line(Tokens, S, E)
    ;   { Tokens = Tokens1, Tokens = [F|_], last(Tokens, L),
          get_token_start(F, S), get_token_end(L, E) }
    ).

table_line_tokens([T|Ts]) --> [T], { T \= indent(_, _) }, !, table_line_tokens(Ts).
table_line_tokens([]) --> [].

% A table header ahead (non-consuming): "the table <name> is" followed by
% ',' / ':' / "loaded from". Precise enough that a sentence which merely begins
% with "the table" does not end the section it is in.
table_header_ahead(S, S) :-
    table_header_(S, _).

table_header_ -->
    kw(table_open), section_name_tokens(NameTokens), { NameTokens \== [] },
    kw(marker_is),
    ( kw(table_loaded_from) ; t(punctuation(',', _)) ; t(punctuation(':', _)) ), !.

% A view header ahead (non-consuming): "the view <name> is:".
view_header_ahead(S, S) :-
    view_header_(S, _).

view_header_ -->
    kw(view_open), section_name_tokens(NameTokens), { NameTokens \== [] },
    kw(marker_is), t(punctuation(':', _)), !.

% A header of the cells of a service ahead (non-consuming).
cells_header_ahead(S, S) :-
    cells_header_(S, _).

cells_header_ -->
    kw(cells_open), cells_name_tokens(NameTokens), { NameTokens \== [] },
    kw(cells_are), t(punctuation(':', _)), !.

cells_name_tokens([T|Ts]) -->
    \+ kw(cells_are), \+ t(punctuation(':', _)), \+ t(punctuation('.', _)),
    t(T), !,
    cells_name_tokens(Ts).
cells_name_tokens([]) --> [].

% le_allowed_target(?Target) enumerates the execution backends a program may
% declare via the target-language opener line (kept out of the section/3 DCG
% clauses so they stay contiguous).
le_allowed_target(prolog).
le_allowed_target(scasp).
% LPS: the document is a reactive program, not a query-answering knowledge
% base. See lps2's docs/user/reference/le-for-lps.md and le_lps.pl.
le_allowed_target(lps).
% A program that embeds LE2 may declare a target of its own, for documents that
% it compiles itself from the clauses LE2 produces (for example the CORE, with
% `the target language is: core.`): it adds a clause le_embedder_target(core).
% LE2 declares none, so a document of an unknown target is refused as before.
le_allowed_target(T) :- catch(le_embedder_target(T), _, fail).
:- multifile le_embedder_target/1.
:- dynamic le_embedder_target/1.

% body_first_start(+BodyTokens, -Start): source start of a query body (its first
% non-indent token), used for the query item's location.
body_first_start([indent(_, _)|Ts], S) :- !, body_first_start(Ts, S).
body_first_start([T|_], S) :- get_token_start(T, S).

% kb_name_tokens(Tokens) consumes tokens until the 'includes' keyword.
kb_name_tokens([T|Ts]) -->
    \+ kw(kb_include),
    t(T), !,
    kb_name_tokens(Ts).
kb_name_tokens([]) --> [].

% kb_name_tokens_extends(Tokens): the name before `extends`, on one line.
kb_name_tokens_extends([T|Ts]) -->
    \+ kw(kb_extends), \+ kw(kb_include),
    [T], { T = word(_, _) ; T = number(_, _) }, !,
    kb_name_tokens_extends(Ts).
kb_name_tokens_extends([]) --> [].

% kb_name_tokens_contract(Tokens) consumes tokens until the 'states that' keyword.
kb_name_tokens_contract([T|Ts]) -->
    \+ kw(contract_states),
    t(T), !,
    kb_name_tokens_contract(Ts).
kb_name_tokens_contract([]) --> [].

% section_name_tokens(Tokens) consumes tokens forming a scenario/query name. It
% stops at 'is'/':' (the header terminator) and also at 'expects' or '.', which a
% name never legitimately contains — without those guards a malformed expectation
% prefixed with a section keyword (e.g. "query one expects answers [...]") would
% greedily swallow the rest of the document, including the real queries.
section_name_tokens([T|Ts]) -->
    \+ kw(marker_is),
    \+ kw(marker_applies_where),
    \+ t(punctuation(':', _)),
    \+ kw(expects),
    \+ t(punctuation('.', _)),
    t(T), !,
    section_name_tokens(Ts).
section_name_tokens([]) --> [].

% query_name_tokens(Tokens) consumes tokens until 'expects'.
query_name_tokens([T|Ts]) -->
    \+ kw(expects),
    \+ t(punctuation('.')),
    t(T),
    !,
    query_name_tokens(Ts).
query_name_tokens([]) --> [].

reconstruct_name(Parts, Name) :-
    maplist(name_part_word, Parts, Words),
    reconstruct_name_acc(Words, Name).

%   A number inside a name keeps the digits it was written with: the
%   tokenizer reads the `01` of `SYN-01-C1` as the number 1, and a claim
%   reference written with a leading zero (the usual style of claim, policy
%   and case numbers) came out as `SYN-1-C1`, which no expected answer naming
%   `SYN-01-C1` could match.
name_part_word(number(N, loc(S, E)), W) :-
    tokenizer:leading_zeros_width(N, S, E, Len), !,
    format(atom(W), '~|~`0t~d~*+', [N, Len]).
name_part_word(Part, Word) :-
    extract_simple_word(Part, Word).

reconstruct_name_acc([], '') :- !.
reconstruct_name_acc([W], W) :- !.
reconstruct_name_acc([W1, W2 | Rest], Name) :-
    ( (is_punct(W1) ; is_punct(W2)) -> Sep = ''; Sep = ' '),
    reconstruct_name_acc([W2 | Rest], RestName),
    atomic_list_concat([W1, Sep, RestName], '', Name).

%   (facts, indexed on the word: it is asked of every word read)
is_punct(W) :- punct_word(W).

punct_word('-'). punct_word('.'). punct_word(','). punct_word(':'). punct_word(';').
punct_word('('). punct_word(')'). punct_word('['). punct_word(']'). punct_word('{').
punct_word('}'). punct_word('/'). punct_word('\\'). punct_word('\''). punct_word('"').
punct_word('*'). punct_word('>='). punct_word('<='). punct_word('=='). punct_word('!=').
punct_word('='). punct_word('>'). punct_word('<'). punct_word('+').

% consume_until_next_section(Tokens) consumes all tokens until the start of a new section.
consume_until_next_section([T|Ts]) -->
    \+ next_section_start,
    [T], !,
    consume_until_next_section(Ts).
consume_until_next_section([]) --> [].

% next_section_start matches the beginning of any Logical English section.
% The per-language guard prefixes live under the 'guard' key in
% i18n/keywords.csv (for English: "the knowledge", "the contract", "scenario",
% "query", "the ontology", "the predicates", "the templates", "the fluents",
% "the events", "the target").
%
% A section header starts a LINE. The same words inside a sentence are ordinary
% vocabulary: `*a claim* involves a scenario tested of *a description*` was
% being cut in half at "scenario", and everything after it reported as an
% unknown section. The test is on the keyword's own source offset (recorded by
% record_line_starts/1 when the document is tokenized) rather than on a
% preceding indent token, because by the time an item parser looks ahead for
% the next section it has usually consumed the indent already.
next_section_start --> any_indent, at_line_start, section_opener.
% (A line-start test once, then the openers: this runs for every token of a
% multi-line sentence.) "scenario facts require provenance." is a top-level
% statement too, and in languages whose phrase does not open with a guard word
% it must still end the section before it; a table header is recognised by
% its whole shape (table_header_ahead//0).
section_opener --> \+ contract_sentence_ahead, kw(guard).
% An LPS setting (`the maximum time is 7.`) is a section of its own, in an LPS
% document only: a resource list before it (`… extends token.`) ends there.
section_opener --> { lps_target }, ( kw(lps_max_time) ; kw(lps_max_real_time) ; kw(lps_min_cycle_time) ).
section_opener --> kw(provenance_required).
section_opener --> table_header_ahead.
section_opener --> view_header_ahead.
section_opener --> cells_header_ahead.

% "the contract" opens a header only as `the contract <name> states that:`,
% which has a colon before its full stop. A sentence that starts with the same
% words and has no colon -- the template `the contract is fulfilled; known as
% fulfilled.`, a fact `the contract is signed.` -- is ordinary vocabulary; it
% was taken for a header and reported as an unknown section.
contract_sentence_ahead(S, S) :-
    phrase(kw(contract_open), S, Rest),
    no_colon_before_stop(Rest).

no_colon_before_stop([T|Ts]) :-
    (   T = punctuation('.', _) -> true
    ;   T = punctuation(':', _) -> fail
    ;   no_colon_before_stop(Ts)
    ).

% Non-consuming: the next token begins a line. With no table recorded — a
% fragment parsed directly through kb_items//1, say — every position qualifies,
% which is what those callers saw before line starts were tracked at all.
at_line_start(S, S) :-
    (   \+ line_start_offset(_)
    ->  true
    ;   S = [T|_],
        token_offset(T, Off),
        line_start_offset(Off)
    ).

token_offset(T, Off) :-
    compound(T),
    T =.. [_|Args],
    last(Args, loc(Off, _)).

%!  record_line_starts(+Tokens) is det.
%
%   The source offsets at which a line's first token begins: the very first
%   token, and every token that follows an indent (the tokenizer emits one per
%   line, collapsing runs of blank lines). Thread-local, rebuilt per document —
%   parses are per-thread and one document at a time.
record_line_starts(Tokens) :-
    retractall(line_start_offset(_)),
    record_line_starts_(Tokens, true).

restore_line_starts(Saved) :-
    retractall(line_start_offset(_)),
    forall(member(O, Saved), assertz(line_start_offset(O))).

record_line_starts_([], _).
record_line_starts_([T|Ts], First) :-
    (   T = indent(_, _)
    ->  record_line_starts_(Ts, true)
    ;   ( First == true, token_offset(T, Off)
        ->  ( line_start_offset(Off) -> true ; assertz(line_start_offset(Off)) )
        ;   true
        ),
        record_line_starts_(Ts, false)
    ).

resource_list([R|Rs], End) -->
    any_indent, resource_item(R),
    (   t(punctuation(',', _)) -> resource_list(Rs, End)
    ;   t(punctuation('.', loc(_, End))), peek_next_section_start -> { Rs = [] }
    ).

service_list([S|Ss], End) -->
    service_item(S),
    (   t(punctuation(',', _)) -> service_list(Ss, End)
    ;   t(punctuation('.', loc(_, End))) -> { Ss = [] }
    ).

% "<name> at <address> as a <kind>": the address runs up to the first
% "as" separated from it by a space (an address contains no space).
service_item(service(Name, Address, Kind, S, E)) -->
    any_indent, service_name_tokens(NameToks), { NameToks \== [], NameToks = [F|_], get_token_start(F, S) },
    kw(service_at),
    service_address_tokens(AddrToks, none), { AddrToks \== [] },
    kw(service_as),
    service_kind_tokens(KindToks), { KindToks \== [], last(KindToks, L), get_token_end(L, E) },
    {   reconstruct_name(NameToks, Name),
        reconstruct_resource_name(AddrToks, Address),
        reconstruct_name(KindToks, Kind)
    }.

service_name_tokens([T|Ts]) --> \+ kw(service_at), [T], { T \= indent(_, _) }, !, service_name_tokens(Ts).
service_name_tokens([]) --> [].

service_address_tokens([T|Ts], Prev) -->
    \+ ( { Prev = prev(PE) }, service_as_after_gap(PE) ),
    [T], { T \= indent(_, _), \+ is_punctuation(T, ','), get_token_end(T, TE) }, !,
    service_address_tokens(Ts, prev(TE)).
service_address_tokens([], _) --> [].

service_as_after_gap(PrevEnd, S, S) :-
    S = [T|_], get_token_start(T, TS), TS > PrevEnd,
    phrase(kw(service_as), S, _).

service_kind_tokens([T|Ts]) -->
    [T], { T \= indent(_, _), \+ is_punctuation(T, ','), \+ is_punctuation(T, '.') }, !,
    service_kind_tokens(Ts).
service_kind_tokens([]) --> [].

peek_next_section_start(Tokens, Tokens) :-
    phrase(next_section_start, Tokens, _).

resource_item(Resource) -->
    resource_tokens(Tokens),
    { reconstruct_resource_name(Tokens, Resource) }.

%!  reconstruct_resource_name(+Tokens, -Resource) is det.
%
%   A resource identifier (URL or file path) contains no internal spaces, but
%   the tokenizer splits it at digit<->letter and punctuation boundaries (a
%   UUID like 89d78cb0 becomes number(89), word(d78cb0)). Reconstruct it from
%   the tokens' SOURCE POSITIONS: emit each token's text directly when it abuts
%   the previous one (prev end == next start), inserting a single space only
%   across a genuine source gap. This preserves the exact URL/path.
reconstruct_resource_name(Tokens, Resource) :-
    reconstruct_resource_parts(Tokens, none, Parts),
    atomic_list_concat(Parts, '', Joined),
    normalize_space(atom(Resource), Joined).

reconstruct_resource_parts([], _, []).
reconstruct_resource_parts([T|Ts], Prev, Parts) :-
    extract_simple_word(T, W),
    get_token_start(T, Start),
    get_token_end(T, End),
    ( ( Prev = prev(PrevEnd), integer(PrevEnd), integer(Start), Start > PrevEnd )
    -> Parts = [' ', W | Rest]
    ;  Parts = [W | Rest] ),
    reconstruct_resource_parts(Ts, prev(End), Rest).

resource_tokens([T]) -->
    [T], { \+ is_punctuation(T, ','), \+ is_punctuation(T, '.') }.
resource_tokens([T|Ts]) -->
    [T], { \+ is_punctuation(T, ',') },
    resource_tokens(Ts).

is_punctuation(punctuation(P, _), P).

% kb_content(Content, End) parses the items within a knowledge base or scenario.
% MinTableIndent is the least indentation at which a decision table counts as an
% item of the section rather than as a section of its own: 0 in a knowledge base,
% whose rules are written at the margin, and 1 in a scenario, whose facts are
% indented — so that a table written at the margin after a scenario is the global
% table it has always been, and only an indented one belongs to the scenario.
kb_content(Content, End) --> kb_content(0, Content, End).

kb_content(MinTableIndent, Content, End) -->
    kb_items(MinTableIndent, Content),
    { ( Content = [] -> End = 0; last(Content, Last), get_item_end(Last, End)) }.

get_item_end(rule(_, _, _, _, End, _), End) :- !.
get_item_end(label_fact(_, _, End, _), End) :- !.
% A labelled rule with provenance ends where its rule does: the item's last
% argument is the provenance's token list, not a position.
get_item_end(rule_prov(Rule, _), End) :- !, get_item_end(Rule, End).
% A table with provenance likewise ends where its table does.
get_item_end(table_prov(Table, _), End) :- !, get_item_end(Table, End).
get_item_end(Item, End) :-
    Item =.. List,
    last(List, End).

% kb_items([I|Is]) parses a sequence of rules or facts.
% A decision table is an item like any other: written among the rules of a
% knowledge base, or among the facts of a scenario, it does not end the section
% it is in (docs/user/reference/language.md §17.3). It is tried before the
% next-section test because a table header DOES open a section at the top level
% (section_opener//0).
kb_items(Items) --> kb_items(0, Items).

kb_items(Min, [I|Is]) --> table_block(N, I), { N >= Min }, !, kb_items(Min, Is).
kb_items(Min, [I|Is]) --> \+ next_section_start, kb_item(I), !, kb_items(Min, Is).
kb_items(_, []) --> [].

% kb_item(section_marker(Name, Start, End)) divides the rules of a knowledge
% base into named sections. Every rule that follows the marker belongs to
% section Name until the next marker (recorded via le_source_section/2). Rules
% before any marker, or in a KB with no markers, belong to section 'main'.
% kb_item(section_where(Name, Conds, Start, End)): a section whose rules all
% share conditions (language.md §18.2): "section cause exclusions applies
% where: a claim component seeks coverage under a cover and ...". The
% conditions are a body, read in each rule of the section (second_pass_content).
kb_item(section_where(Name, Conds, Start, End)) -->
    kw_start(marker, Start), section_name_tokens(Tokens), { Tokens \== [] },
    kw(marker_applies_where), t(punctuation(':', _)), !,
    body(Conds, End),
    { reconstruct_name(Tokens, Name) }.
kb_item(section_marker(Name, Start, End)) -->
    kw_start(marker, Start), section_name_tokens(Tokens), { Tokens \== [] },
    kw(marker_is), t(punctuation(':', loc(_, End))),
    { reconstruct_name(Tokens, Name) }.
% Shorthand for "section annexes is:": "the annexes to the contract are:"
% (synonym: "the annexes to the knowledge base are:").
kb_item(section_marker(annexes, Start, End)) -->
    kw_start(annexes, Start), t(punctuation(':', loc(_, End))).

% kb_item(expected_changes(QueryName, Sets, Start, End)) parses the expectation
% of a flip query (docs/user/reference/language.md §17.7): the minimal change sets, as lists
% of "add: <fact>" / "remove: <fact>" strings:
%     flip_bob expects changes [["remove: bob is on a low income"], ["remove: bob is on other benefits"]].
kb_item(expected_changes(QueryName, Sets, Start, End)) -->
    query_name_tokens(Tokens), { Tokens \== [], reconstruct_name(Tokens, QueryName) },
    { Tokens = [First|_], get_token_start(First, Start) },
    kw(expects), kw(changes), !,
    t(punctuation('[')), change_sets(Sets), t(punctuation(']')),
    any_indent, t(punctuation('.', loc(_, End))).

% kb_item(expected(QueryName, Answers, Unknowns, Start, End)) parses "QueryName expects answers [Answers] and unknowns [Unknowns]."
% "... and any unknowns." gives Unknowns = any: the answers are checked, not what they rest on.
% The 'answers' word is optional: "QueryName expects [Answers]" means the same
% thing, and reads better for a numbered query. Without this, such a line
% matched no kb_item at all and the whole tail of the scenario was swallowed by
% the unknown_section fallback — the expectation just never ran.
kb_item(expected(QueryName, Answers, Unknowns, Start, End)) -->
    query_name_tokens(Tokens), { Tokens \== [], reconstruct_name(Tokens, QueryName) },
    { Tokens = [First|_], get_token_start(First, Start) },
    kw(expects), ( kw(answers) -> [] ; [] ),
    t(punctuation('[')), list_elements(Answers), t(punctuation(']')),
    (   kw(and_any_unknowns)
    ->  { Unknowns = any }       % the answers alone are the test (§12)
    ;   kw(and_unknowns), t(punctuation('[')), list_elements(Unknowns), t(punctuation(']'))
    ->  []
    ;   { Unknowns = [] }
    ),
    (   (any_indent, t(punctuation('.' , loc(_, End))))
    ->  []
    ;   {
          le_kbs:current_compiling_module(M),
          get_token_pos(Pos),
          le_i18n:le_msg(missing_trailing_dot_desc, [], Desc),
          le_i18n:le_msg(missing_trailing_dot_fix, [], Fix),
          (nonvar(M) -> assertz(M:le_issue(error, missing_trailing_dot, Desc, Fix, Start, Pos)) ; true),
          End = Pos
        }
    ).


% ---------------------------------------------------------------------------
% LPS sentence forms (lps2's docs/user/reference/le-for-lps.md §3).
%
% Every one of these is gated on `lps_target`, so a plain-LE document keeps
% exactly the grammar it has today: none of these clauses can even be tried.
% They come BEFORE kb_item(rule(...)) because each starts with a keyword that
% would otherwise be read as the first word of a template instance.
%
% None of them interprets anything. The antecedent and consequent are captured
% as token lists and handed to the ordinary second-pass body parser, so `and`,
% `or`, `it is not the case that`, aggregates and indentation all behave as
% they do everywhere else. What the temporal suffixes mean, and which literal
% is a fluent and which an event, is settled later still — in le_lps.pl, which
% is the only module that knows anything about LPS.
% ---------------------------------------------------------------------------

% "rule <label>: <an LPS sentence>" — a labelled law or constraint, which a
% knowledge base that extends this one can replace by naming it (§1.1).
kb_item(lps_labelled(Label, Item)) -->
    { lps_target },
    any_indent, kw(rule), ( t(word(Label)) | t(number(Label)) ), t(punctuation(':')),
    kb_item(Item0), { lps_labelled_sentence(Item0, Item) }, !.
% The full label of §15.5 before a law, a reactive rule or a constraint:
% `rule transfer_2 with provenance ERC20 at "function _update", confer
% "ERC20InsufficientBalance":` (or `rule <label>, as stated in …:`). Until
% December 2026 only a one-word label was read there, so no LPS twin could
% point a law at its source (MigrationsRenewalPlan §4, defect 6).
kb_item(lps_labelled_prov(Label, ProvTokens, Item)) -->
    { lps_target },
    any_indent, kw(rule), ( t(word(Label)) | t(number(Label)) ),
    (   kw(with_provenance) -> [] ; t(punctuation(',')) ),
    rule_provenance_tokens(ProvTokens), { ProvTokens \== [] },
    t(punctuation(':')),
    kb_item(Item0), { lps_labelled_sentence(Item0, Item) }, !.

% "this law replaces law <label> of <base>." / "this constraint replaces
% constraint <label> of <base>." — the next law (constraint) of this knowledge
% base takes the place of the labelled one of a base it extends (§1.1).
kb_item(lps_replaces(Kind, Label, Base, Start, End)) -->
    { lps_target },
    any_indent,
    (   kw_start(lps_this_law_replaces, Start) -> { Kind = law }
    ;   kw_start(lps_this_constraint_replaces, Start), { Kind = constraint }
    ),
    ( t(word(Label)) | t(number(Label)) ),
    kw(lps_of),
    replaced_base_tokens(BaseToks), { BaseToks \== [] },
    t(punctuation('.', loc(_, End))),
    { reconstruct_name(BaseToks, Base) }.

% "when <antecedent> then <consequent>." — a causal law.
kb_item(lps_rule(when, Ante, Cons, Indent, Start, End)) -->
    { lps_target },
    any_indent(Indent), kw_start(lps_when, Start), !,
    lps_antecedent(Ante),
    kw(lps_then),
    body(Cons, End).

% "if <antecedent> then <consequent>." — a reactive rule.
kb_item(lps_rule(if, Ante, Cons, Indent, Start, End)) -->
    { lps_target },
    any_indent(Indent), kw_start(lps_if, Start),
    lps_antecedent(Ante),
    kw(lps_then), !,
    body(Cons, End).

% "it must not be true that <conditions>." — an integrity constraint. `it is not
% the case that <conditions>.` is the same sentence: not_the_case, below.
kb_item(lps_denial(Body, Indent, Start, End)) -->
    { lps_target },
    any_indent(Indent), kw_start(lps_must_not, Start), !,
    body(Body, End).

% The same sentence in a Prolog or s(CASP) program: a constraint on what a
% proof may assume. An answer whose assumptions (`; unknown` templates),
% together with the facts and rules, make the conditions true is no answer
% (reasoner:consistent_assumptions/4; le_summary.md §3.3).
kb_item(denial(Body, Indent, Start, End)) -->
    { \+ lps_target },
    any_indent(Indent), kw_start(lps_must_not, Start), !,
    body(Body, End).

% "initially <fluents>." — the initial state.
kb_item(lps_initially(Body, Indent, Start, End)) -->
    { lps_target },
    any_indent(Indent), kw_start(lps_initially, Start), !,
    body(Body, End).

% "the goal is that <fluents>." — a planning goal.
kb_item(lps_goal(Body, Indent, Start, End)) -->
    { lps_target },
    any_indent(Indent), kw_start(lps_goal, Start), !,
    body(Body, End).

% "the maximum time is N." and its two real-time siblings.
kb_item(lps_setting(Key, Value, Start, End)) -->
    { lps_target },
    any_indent, { member(Key-Kw, [maxTime-lps_max_time,
                                  maxRealTime-lps_max_real_time,
                                  minCycleTime-lps_min_cycle_time]) },
    kw_start(Kw, Start), !,
    t(number(Value)),
    any_indent, t(punctuation('.', loc(_, End))).

% kb_item(rule_prov(Rule, ProvTokens)) parses a labelled rule whose label
% carries its provenance (docs/user/reference/language.md §15.5):
%     rule note_61_4 with provenance as stated in HTSUS Chapter 61 note 4
%         at "https://hts.usitc.gov/...#page=2":
%     a garment is excluded from heading a heading if ...
% The provenance is either a quoted string (a URL, or any citation) or the
% trailers of a fact (§17.1: according to / as stated in ... at ... /
% because "..."), read in the second pass; Rule is the ordinary rule item.
% A label may also stand before a fact ("rule ias with provenance the order:
% the value of the index is 537.13."): the item is then label_fact(Head, Start,
% End, ID), compiled as the fact, under the label's name, with the label's
% provenance. Until 14 October 2026 the section did not parse, and the whole
% knowledge base was lost with it (unknown_section).
kb_item(rule_prov(Item, ProvTokens)) -->
    kw(rule), (t(word(ID)) | t(number(ID))), kw(with_provenance), !,
    rule_provenance_tokens(ProvTokens), { ProvTokens \== [] },
    t(punctuation(':')),
    labelled_item(ID, Item).

% The same, with the trailer straight after the label and a comma, no
% document named: `rule tax1, because "If income is earned ...":`. Until
% December 2026 this was an unknown_section error, and the rule was missing
% from every answer (MigrationsRenewalPlan §4, defect 8). The trailer is read
% as the provenance, as after `with provenance`.
kb_item(rule_prov(Item, ProvTokens)) -->
    kw(rule), (t(word(ID)) | t(number(ID))), t(punctuation(',')),
    rule_provenance_tokens(ProvTokens), { ProvTokens \== [] },
    t(punctuation(':')), !,
    labelled_item(ID, Item).

% kb_item(exception(Target, Body, Indent, Start, End, ID)): a write-back,
% "rule unoccupied does not apply if the property is empty for less than 30
% days." (language.md §18.3). Body is the conditions, or none: `rule
% unoccupied does not apply.` Tried before the labelled rule below, whose cut
% after `rule` would take it.
kb_item(exception(Target, Body, Indent, Start, End, _)) -->
    exception_sentence(Target, Body, Indent, Start, End), !.
% kb_item(rule(Head, Body, Indent, Start, End, ID)) parses a Logical English rule (Head if Body).
kb_item(Item) -->
    kw(rule), !, (t(word(ID)) | t(number(ID))), t(punctuation(':')),
    labelled_item(ID, Item).

% kb_item(unknown_fact(Head, Start, End)) parses "it is unknown whether <template instance>."
% It is tried before a rule: in a language whose word for "whether" is also
% its word for "if" (Portuguese and Italian `se`, Spanish and French `si`),
% "é desconhecido se a pessoa é residente." was read as a rule whose
% conclusion is "é desconhecido".
kb_item(unknown_fact(Head, Start, End)) -->
    kw(it_is), unknown_keyword, kw(whether),
    template_instance(Head),
    { Head = [First|_], get_token_start(First, Start) },
    any_indent, t(punctuation('.', loc(_, End))).

kb_item(rule(Head, Body, Indent, Start, End, ID)) -->
    template_instance(Head),
    { Head = [First|_], get_token_start(First, Start) },
    any_indent(N),
    (   kw(if), t(punctuation(':')) ->
        numbered_body(Body, End)
    ;   kw(only_if) ->
        body(Body0, End), { Body = only_if(Body0) }
    ;   kw(if) ->
        body(Body, End)
    ;   kw(unless), t(punctuation(':')) ->
        numbered_body(Body0, End), { Body = unless(Body0) }
    ;   kw(unless) ->
        body(Body0, End), { Body = unless(Body0) }
    ),
    { Indent = N, ID = _ }.

% kb_item(not_the_case(Head, Body, Indent, Start, End)) parses "it is not the case
% that <conditions>." as a sentence of its own. What it states depends on where
% it stands, which the second pass knows:
%   - in a scenario, that a fact is NOT so: it is neither proved nor assumed
%     while the scenario is loaded (language.md §12). Head is the fact's
%     tokens, or `none` where the sentence is no single template instance;
%   - in a knowledge base, an integrity constraint, the same as `it must not be
%     true that <conditions>.` (§3.3). Body is the conditions.
% Without this, the line parsed as a fact of the template with "it" and "not the
% case that <subject>" for arguments, and silently stated nothing. The rule
% above comes first: a sentence with an `if` is a rule.
kb_item(not_the_case(Head, Body, Indent, Start, End)) -->
    %  one with a citation on its own line is fact_prov's, below: read here,
    %  the citation became words of the fact
    \+ sentence_has_trailer,
    any_indent(Indent), kw_start(not_the_case, Start),
    negated_fact_ahead(Head),
    body(Body, End).

% kb_item(fact_prov(Head, Trailers, Full, Start, End)) parses a fact carrying
% provenance trailers (docs/user/reference/language.md §17.1):
%     the burst pipe is accidental,
%         according to the loss adjuster, as stated in report LA-17 at page 3,
%         because "corrosion was not visible on inspection".
% Each trailer follows a comma and opens with its keyword (according to / as
% stated in / because), in any order. A comma inside the fact that is NOT
% followed by a trailer keyword stays part of the fact, as before. A trailer
% block may start on the fact's own line (the comma is then inside the template
% instance) or on the next line (the instance stops at a line-ending comma).
% Trailers are kept as tokens here and interpreted in the second pass, where
% the split is settled against the templates (provenance_split/4): a template
% may itself contain trailer words.
kb_item(fact_prov(Core, Trailers, Full, Start, End)) -->
    sentence_has_trailer,
    template_instance(Head0),
    { Head0 = [First|_], get_token_start(First, Start),
      split_inline_provenance(Head0, Core, Inline) },
    (   t(punctuation(',', CommaLoc)), trailer_ahead
    ->  provenance_tokens(Cont),
        { append(Head0, [punct(',', CommaLoc)|Cont], Full) }
    ;   { Cont = [], Full = Head0 }
    ),
    { append(Inline, Cont, Trailers), Trailers \== [], Core \== [] },
    any_indent, t(punctuation('.', loc(_, End))).

% kb_item(fact_image(...)) parses a fact carrying an image addition:
%     <fact>; image "https://…".
% The template instance stops at ';' (is_terminator), so the addition parses
% cleanly after it. The image is meant for GROUND scenario facts (rendered by
% the Bento Box); the second pass validates and stores it — a non-ground fact
% or an ill-formed URL yields a warning instead.
kb_item(fact_image(Head, URL, UStart, UEnd, Start, End)) -->
    template_instance(Head),
    { Head = [First|_], get_token_start(First, Start) },
    any_indent, t(punct(';')), kw(image),
    ( t(doubleQuoteString(URL, loc(UStart, UEnd))) | t(quoteString(URL, loc(UStart, UEnd))) ),
    any_indent, t(punctuation('.', loc(_, End))).

% kb_item(fact(Head, Start, End)) parses a Logical English fact (Head.).
kb_item(fact(Head, Start, End)) -->
    template_instance(Head),
    { Head = [First|_], get_token_start(First, Start) },
    any_indent, t(punctuation('.', loc(_, End))).

%!  provenance_split(+Full, +Templates, -Core, -Trailers) is semidet.
%
%   Where the fact ends and its trailers begin. A template may itself contain
%   a trailer phrase ("the limit for *a section* is *an amount*, as stated in
%   your schedule."): a sentence (or a prefix of it, before later trailers)
%   that is an instance of such a template, with the phrase among the
%   template's own words, keeps it. Otherwise the fact ends at the FIRST comma
%   before a trailer keyword — a longer prefix could only "match" by letting a
%   slot or the generic "is" fallback swallow a trailer.
provenance_split(Full, Templates, Core, Trailers) :-
    findall(C-T,
            ( append(C, [Comma|T], Full), C \== [],
              comma_part(Comma), starts_with_trailer_keyword(T) ),
            Splits),
    (   owned_trailer_parse(Full, Templates)
    ->  Core = Full, Trailers = []
    ;   Splits = [_|Longer0],                 % all but the first (shortest) split,
        reverse(Longer0, Longer),             % longest first
        member(C-T, Longer),
        owned_trailer_parse(C, Templates),
        le_provenance:parse_provenance_trailers(T, _)
    ->  Core = C, Trailers = T
    ;   Splits = [Core-Trailers|_]
    ).

% Tokens parse as an instance of a user template whose own words contain a
% trailer phrase. Only such a template can own a trailer, and most programs
% have none: then the (costly) parse of the whole fact is not attempted.
owned_trailer_parse(Tokens, Templates) :-
    some_template_owns_trailer(Templates),
    \+ \+ ( parse_literal(Tokens, Templates, [], _, Lit, Instance),
            \+ functor(Lit, le_is, 2), \+ functor(Lit, is_a, 2),
            is_list(Instance),
            include(atom, Instance, Words),
            member(Key, [according_to, as_stated_in, because]),
            le_i18n:kw_synonym_words(Key, KW),
            contig_subseq(KW, Words) ).

% The answer is the same for every fact of a pass (same template list), so it
% is computed once per list and kept in a global variable.
some_template_owns_trailer(Templates) :-
    (   nb_current(le_owned_trailer_cache, cache(Key, Answer)),
        Key == Templates
    ->  true
    ;   (   template_owning_trailer(Templates) -> Answer = true ; Answer = false ),
        nb_setval(le_owned_trailer_cache, cache(Templates, Answer))
    ),
    Answer == true.

template_owning_trailer(Templates) :-
    findall(KW, ( member(Key, [according_to, as_stated_in, because]),
                  le_i18n:kw_synonym_words(Key, KW) ), KWs),
    member(dict(_, _, WordsAndVars, _, _, _, _, _, _, _), Templates),
    include(atom, WordsAndVars, Words),
    member(KW, KWs),
    contig_subseq(KW, Words), !.

% Before the sentence's end, a comma is followed by a trailer keyword
% (non-consuming): the cheap test that spares every other fact a second parse.
sentence_has_trailer(S, S) :-
    has_trailer_(S).

%   A point ends the sentence only at the end of a line (is_terminator): the
%   points of a name ("R.J. tests ..., confer ...") do not, and a fact that
%   began with such a name lost its trailer to the fact's own words.
has_trailer_([T|Ts]) :-
    (   T = punctuation('.', _), sentence_ends_here(Ts) -> fail
    ;   T = punctuation(',', _), starts_with_trailer_keyword(Ts) -> true
    ;   has_trailer_(Ts)
    ).

sentence_ends_here([]).
sentence_ends_here([T|_]) :- is_indent_or_comment(T).

% The upcoming tokens open a provenance trailer (non-consuming).
trailer_ahead(S, S) :-
    skip_indents(S, S1),
    starts_with_trailer_keyword(S1).

starts_with_trailer_keyword(Tokens) :-
    member(Key, [according_to, as_stated_in, because, confer]),
    le_i18n:kw_synonym_words(Key, Words),
    tokens_word_prefix(Words, Tokens, _), !.

% tokens_word_prefix(+Words, +Tokens, -Rest): Tokens (template parts or raw
% tokens, indents skipped) spell Words, followed by Rest.
tokens_word_prefix([], Rest, Rest).
tokens_word_prefix([W|Ws], Tokens0, Rest) :-
    skip_indents(Tokens0, [T|Ts]),
    extract_simple_word(T, W0), W0 == W,
    tokens_word_prefix(Ws, Ts, Rest).

% The raw tokens of a trailer block, up to (not including) the '.' that ends
% the fact. Indents and comments are dropped: they carry no meaning here.
provenance_tokens([T|Ts]) -->
    any_indent, [T], { T \= punctuation('.', _) }, !,
    provenance_tokens(Ts).
provenance_tokens([]) --> [].

%!  split_inline_provenance(+Parts, -Core, -Trailers) is det.
%
%   Splits a template instance at its first comma that is followed by a
%   provenance keyword: Core is the fact proper, Trailers the tokens after
%   that comma ([] when the instance carries no inline trailer).
split_inline_provenance(Parts, Core, Trailers) :-
    (   append(Core0, [Comma|Rest], Parts),
        comma_part(Comma),
        starts_with_trailer_keyword(Rest)
    ->  Core = Core0, Trailers = Rest
    ;   Core = Parts, Trailers = []
    ).

comma_part(punct(',', _)).
comma_part(punctuation(',', _)).

change_sets([S|Ss]) -->
    t(punctuation('[')), change_strings(S), t(punctuation(']')),
    ( t(punctuation(',')) -> change_sets(Ss) ; { Ss = [] } ).
change_sets([]) --> [].

change_strings([S|Ss]) -->
    ( t(doubleQuoteString(S, _)) | t(quoteString(S, _)) ),
    ( t(punctuation(',')) -> change_strings(Ss) ; { Ss = [] } ).
change_strings([]) --> [].

% The antecedent of a when/if: every token up to the `then` that starts a line
% (or follows the antecedent inline). `then` cannot appear inside a template
% instance — it is a reserved word in every language column of keywords.csv —
% so this needs no lookahead beyond the keyword itself.
lps_antecedent([T|Ts]) --> \+ lps_then_ahead, \+ is_body_terminator, body_token(T), !, lps_antecedent(Ts).
lps_antecedent([]) --> [].

lps_then_ahead --> any_indent, kw(lps_then).

get_token_start(T, Start) :-
    ( T =.. [_, _, loc(Start, _)] -> true; T =.. [_, loc(Start, _)] -> true; Start = 0).

get_token_end(T, End) :-
    ( T =.. [_, _, loc(_, End)] -> true; T =.. [_, loc(_, End)] -> true; End = 0).

% templates(Ds) parses a list of template definitions. Each template definition
% may produce one or more dicts (a main dict plus an optional synthesized opposite
% dict that allows the opposite form to be matched directly during parsing).
templates(AllDicts) -->
    \+ next_section_start,
    template(TDicts), !,
    (   (t(punct('.')) ; t(punct(',')))
    ->  ( templates(MoreDicts) | { MoreDicts = [] } ),
        { wordless_template_error(TDicts, TDicts1),
          possessive_template_warning(TDicts1),
          append(TDicts1, MoreDicts, AllDicts) }
    ;   reserved_word_template_error(TDicts)
    ->  % recover: drop the truncated template, parse the rest of the section
        ( templates(AllDicts) | { AllDicts = [] } )
    ;   warn_truncated_template(TDicts), { AllDicts = TDicts }
    ).
templates([]) --> [].

%!  wordless_template_error(+Dicts0, -Dicts) is det.
%
%   A template with no word outside its argument places (`*an exemption
%   expressly covers a superannuation trustee service*; undefined.`) matches
%   every sentence: in one program it took 174 conditions, the comparisons of
%   dates among them, and the `the text of` statements, which then named no
%   document. It is reported as an error and dropped, so that the sentences it
%   took are reported as sentences without a template instead.
wordless_template_error([dict(_, _, WV, Start, End, _, _, _, _)|_], []) :-
    is_list(WV), WV \== [],
    \+ ( member(W, WV), nonvar(W) ), !,
    (   le_kbs:current_compiling_module(M), M \== (-)
    ->  (   current_source_text(Src), integer(Start), integer(End), End > Start,
            L is End - Start, catch(sub_string(Src, Start, L, _, T), _, fail)
        ->  true
        ;   T = ''
        ),
        le_i18n:le_msg(wordless_template_desc, [template-T], Desc),
        le_i18n:le_msg(wordless_template_fix, [], Fix),
        assertz(M:le_issue(error, wordless_template, Desc, Fix, Start, End))
    ;   true
    ).
%   A template named like one of Prolog's own predicates (`*a provider* is *a
%   named provider*`, functor is/2) took every "... is ..." sentence of the
%   program, the date comparisons and the arithmetic among them: also an
%   error, and also dropped (le_verifier's builtin_template message).
wordless_template_error([dict([F|Args], _, WV, Start, End, _, _, _, _)|_], []) :-
    atom(F), length(Args, N),
    catch(le_verifier:prolog_reserved_functor(F, N), _, fail),
    \+ catch(le_verifier:le_system_template_functor(F, N), _, fail), !,
    (   le_kbs:current_compiling_module(M), M \== (-)
    ->  ( catch(le_verifier:canonical_string(WV, T), _, fail) -> true ; T = '' ),
        le_i18n:le_msg(builtin_template_desc, [template-T], Desc),
        le_i18n:le_msg(builtin_template_fix, [], Fix),
        assertz(M:le_issue(error, builtin_template, Desc, Fix, Start, End))
    ;   true
    ).
wordless_template_error(Dicts, Dicts).

%!  possessive_template_warning(+Dicts) is det.
%
%   `*a provider*'s licence covers *a proposal*`: a sentence writes the
%   possessive as one word ("the provider's licence"), the template as an
%   argument place followed by an apostrophe, so no sentence ever matches it.
%   A warning at the template; each sentence that uses it is a missing
%   template.
possessive_template_warning([dict(_, _, WV, Start, End, _, _, _, _)|_]) :-
    is_list(WV),
    append(_, [V, '\''|_], WV), var(V), !,
    (   le_kbs:current_compiling_module(M), M \== (-)
    ->  (   current_source_text(Src), integer(Start), integer(End), End > Start,
            L is End - Start, catch(sub_string(Src, Start, L, _, T), _, fail)
        ->  true
        ;   T = ''
        ),
        %  Two argument places with no word between them ("*einem Käufer*
        %  *eine Sache*") are read the same way, and are a different mistake.
        (   T \== '', re_match("\\*\\s+\\*", T), \+ sub_string(T, _, _, _, "'")
        ->  le_i18n:le_msg(adjacent_places_desc, [template-T], Desc),
            le_i18n:le_msg(adjacent_places_fix, [], Fix),
            assertz(M:le_issue(warning, adjacent_places, Desc, Fix, Start, End))
        ;   le_i18n:le_msg(possessive_template_desc, [template-T], Desc),
            le_i18n:le_msg(possessive_template_fix, [], Fix),
            assertz(M:le_issue(warning, possessive_template, Desc, Fix, Start, End))
        )
    ;   true
    ).
possessive_template_warning(_).

% A parsed template is not followed by its '.'/',' terminator and the next token
% is one of the reserved words that end a template instance (if, unless, either,
% only if, any of, all of, expects): the template was silently cut off at that
% word. Without recovery the remainder of the templates section is lost too, so
% missing_template errors then surface on unrelated templates further down.
% Report a targeted error at the offending template, skip to the end of its
% line, and let the rest of the section parse. The truncated template itself is
% dropped, so the rule or fact using the full sentence is flagged as missing its
% template rather than silently matching a cut-off one.
reserved_word_template_error(TDicts) -->
    any_indent,
    reserved_template_truncator(Word, WEnd),
    { ( TDicts = [dict(_, _, _, TStart, _, _, _, _, _) | _] -> true ; TStart = WEnd ),
      ( le_kbs:current_compiling_module(M), M \== (-)
      ->  le_i18n:le_msg(reserved_word_in_template_desc, [word-Word], Desc),
          le_i18n:le_msg(reserved_word_in_template_fix, [], Fix),
          assertz(M:le_issue(error, reserved_word_in_template, Desc, Fix, TStart, WEnd))
      ;   true
      ) },
    skip_to_period.

reserved_template_truncator(Phrase, End) -->
    { member(Key, [only_if, any_of, all_of]),
      le_i18n:kw_synonym_words(Key, Words) },
    kw_words_end_open(Words, End), !,
    { atomic_list_concat(Words, ' ', Phrase) }.
reserved_template_truncator(W, End) -->
    t(word(W, loc(_, End))),
    { ( le_i18n:class_member(if, W)
      ; le_i18n:class_member(unless, W)
      ; le_i18n:class_member(either, W)
      ; le_i18n:class_member(expects, W)
      ), ! }.

% Like kw_words_end//2 but also accepts a single-word phrase without a cut.
kw_words_end_open([W], End) --> t(word(W, loc(_, End))).
kw_words_end_open([W|Ws], End) --> { Ws \== [] }, t(word(W)), kw_words_end_open(Ws, End).

% Skip everything up to and including the next '.', so the templates section can
% continue after a truncated template line.
skip_to_period --> [punctuation('.', _)], !.
skip_to_period --> [_], !, skip_to_period.
skip_to_period --> [].

% A template was parsed but is not followed by a '.'/',' terminator: if what
% follows is a section keyword (scenario, query, the knowledge base, ...) on a
% line that ends with '.' (rather than a ':' section header), the template was
% silently cut off by a reserved word appearing inside it. Warn about it. This is
% a non-consuming look-ahead (S, S), so parsing is unaffected.
warn_truncated_template(TDicts, S, S) :-
    (   reserved_word_truncation(S, Word, DotEnd),
        TDicts = [dict(_, _, _, TStart, _, _, _, _, _) | _]
    ->  ( le_kbs:current_compiling_module(M), M \== (-)
        ->  le_i18n:le_msg(reserved_word_in_template_section_desc, [word-Word], Desc),
            le_i18n:le_msg(reserved_word_in_template_section_fix, [], Fix),
            assertz(M:le_issue(warning, reserved_word_in_template, Desc, Fix, TStart, DotEnd))
        ;   true )
    ;   true
    ).

% True when the upcoming tokens are a section keyword followed (on the same '.'-
% terminated line, before any ':') by more content — i.e. a truncated template.
reserved_word_truncation(Tokens0, Word, DotEnd) :-
    skip_indents(Tokens0, Tokens),
    section_keyword_head(Tokens, Word),
    period_before_colon(Tokens, DotEnd).

skip_indents([indent(_, _) | T], T2) :- !, skip_indents(T, T2).
skip_indents(T, T).

section_keyword_head([word(W, _) | _], W) :- le_i18n:class_member(scenario, W), !.
section_keyword_head([word(W, _) | _], W) :- le_i18n:class_member(query, W), !.
section_keyword_head([word(A, _), word(KW, _) | _], KW) :-
    le_i18n:class_member(definite_article, A),
    le_i18n:class_member(reserved_word, KW).

period_before_colon([punctuation('.', loc(_, E)) | _], E) :- !.
period_before_colon([punctuation(':', _) | _], _) :- !, fail.
period_before_colon([_ | T], E) :- period_before_colon(T, E).

% The base named by `this law replaces law <label> of <base>.` (kb_item(lps_replaces(...))).
replaced_base_tokens([T|Ts]) -->
    [T], { T \= punctuation('.', _), T \= indent(_, _) }, !,
    replaced_base_tokens(Ts).
replaced_base_tokens([]) --> [].

% The lines of a `the constants are:` section (section(constants(...)) above).
constant_lines(Dicts, [F|Fs], _, End) -->
    \+ next_section_start,
    constant_line(D, F, E1), !,
    constant_lines(Ds, Fs, E1, End),
    { append(D, Ds, Dicts) }.
constant_lines([], [], End, End) --> [].

%   A line with no citation of its own takes the header's.
constant_default_provenance([], F, F) :- !.
constant_default_provenance(HP, fact(Head, S, E), fact_prov(Head, HP, Full, S, E)) :- !,
    append(Head, [punctuation(',', loc(S, S))|HP], Full).
constant_default_provenance(_, F, F).


constant_line(Dicts, Item, End) -->
    any_indent,
    constant_tokens(Toks0), { Toks0 = [First|_] },
    t(punctuation('.', loc(_, End))),
    {   get_token_start(First, Start),
        %   a citation after the value: `…, as stated in <document> …`
        (   append(Toks, [Comma|Trailers], Toks0), Toks \== [],
            comma_part(Comma), starts_with_trailer_keyword(Trailers)
        ->  true
        ;   Toks = Toks0, Trailers = []
        ),
        constant_split(Toks, NameToks, IsTok, ValueToks),
        constant_value_type(ValueToks, Type),
        le_i18n:kw_main_words(constant_value_of, VOWords),
        maplist(synthetic_word(Start), VOWords, VOToks),
        %   The marker is internal (constant_global_marker/1), not the written
        %   `; defines global` that §2.3 replaced: a constant is not a program
        %   using a syntax that no longer exists.
        constant_global_marker(Marker),
        DGToks = [word(Marker, loc(Start, Start))],
        Star = punctuation('*', loc(Start, Start)),
        append([VOToks, NameToks,
                [IsTok, Star, word(a, loc(Start, Start)), word(Type, loc(Start, Start)), Star,
                 punctuation(';', loc(Start, Start))],
                DGToks, NameToks, [punctuation('.', loc(End, End))]], TToks),
        phrase(template(Dicts), TToks, _),
        %   The template read must carry the constant's name. A `;` in the
        %   line (`the rate is 5 ; opposite: …`) ends the template before
        %   the name, and a constant with no name is not a constant: the
        %   line is left for the rest of the grammar to report.
        Dicts = [MainDict|_], arg(6, MainDict, [_|_]),
        append([VOToks, NameToks, [IsTok], ValueToks], Head),
        (   Trailers == []
        ->  Item = fact(Head, Start, End)
        ;   append(Head, [Comma|Trailers], Full),
            Item = fact_prov(Head, Trailers, Full, Start, End)
        )
    }.

constant_tokens([T|Ts]) -->
    [T], { \+ T = punctuation('.', _), \+ T = indent(_, _),
           \+ T = line_comment(_, _), \+ T = multi_comment(_, _) }, !,
    constant_tokens(Ts).
constant_tokens([]) --> [].

%   Name and value around the LAST copula (`is`): a name may contain one.
constant_split(Toks, NameToks, IsTok, ValueToks) :-
    findall(N-I-V, ( append(N, [I|V], Toks), I = word(W, _),
                     once(le_i18n:kw_synonym_words(marker_is, [W])),
                     N \== [], V \== [] ), Splits),
    last(Splits, NameToks-IsTok-ValueToks).

constant_value_type([number(_, _)], number) :- !.
constant_value_type([doubleQuoteString(_, _)], text) :- !.
constant_value_type([quoteString(_, _)], text) :- !.
constant_value_type(_, thing).

synthetic_word(Start, W, word(W, loc(Start, Start))).

% template(Dicts) parses a single template definition into a list of dicts.
% The list always contains the main dict and, if an opposite was declared, a
% second synthesized dict for the opposite words so it can be matched directly.
% The Prep field is bound to the atom 'prepositional' if the template is marked
% prepositional; otherwise it is left unbound.
template(Dicts) -->
    template_instance(Tokens),
    { Tokens = [First|_], get_token_start(First, Start), last(Tokens, Last), get_token_end(Last, End) },
    { process_template(Tokens, FunctorArgs, NamesTypes, WordsAndVars) },
    { record_genitive_slots(Tokens, FunctorArgs) },
    { record_type_articles(Tokens) },
    { record_slot_articles(Tokens, FunctorArgs) },
    template_additions(Globals, Opposite, OppositeWV, Prep, Unknown, Synonyms, NamesTypes, FunctorArgs, Start, End),
    { warn_template_over_lines(Start, End) },
    { validate_prepositional_template(Prep, FunctorArgs, WordsAndVars, Start, End) },
    { validate_synonym_template(Synonyms, Globals, Opposite, Prep, Unknown, Start, End) },
    { MainDict = dict(FunctorArgs, NamesTypes, WordsAndVars, Start, End, Globals, Opposite, Prep, Unknown),
      (   nonvar(Opposite), nonvar(OppositeWV) ->
          MainLit =.. FunctorArgs,
          Opposite =.. [OppF | OppArgs],
          OppFA = [OppF | OppArgs],
          OppositeDict = dict(OppFA, NamesTypes, OppositeWV, Start, End, Globals, MainLit, Prep, Unknown),
          BaseDicts = [MainDict, OppositeDict]
      ;   BaseDicts = [MainDict]
      ),
      % Each synonym becomes an extra dict with the SAME FunctorArgs (so its surface
      % form parses to the same literal). Copy each so its variables are independent.
      findall(SynDict,
              ( member(SynWV, Synonyms),
                copy_term(dict(FunctorArgs, NamesTypes, SynWV), dict(SynFA, SynNTs, SynWVc)),
                SynDict = dict(SynFA, SynNTs, SynWVc, Start, End, [], _, _, _) ),
              SynDicts),
      append(BaseDicts, SynDicts, Dicts)
    }.

%!  global_marker(-Written) is semidet.
%
%   What names the value of a template: `; defines global <name>`, as written
%   (Written = true, and no longer part of the language), or the marker the
%   constants section synthesises for itself (Written = false).
global_marker(true) --> kw(defines_global), !.
global_marker(false) --> { constant_global_marker(Marker) }, t(word(Marker, _)).

%   A word no tokenizer produces, so no program can write it.
constant_global_marker('$le constant global').

%!  defines_global_removed(+Start, +End) is det.
%
%   `; defines global` is gone from the language (§2.3, §2.4): say so, at the
%   template that still carries it, with what to write instead.
defines_global_removed(Start, End) :-
    (   le_kbs:current_compiling_module(M), M \== (-)
    ->  le_i18n:le_msg(defines_global_removed_desc, [], Desc),
        le_i18n:le_msg(defines_global_removed_fix, [], Fix),
        assertz(M:le_issue(error, defines_global_removed, Desc, Fix, Start, End))
    ;   true
    ).

%!  warn_template_over_lines(+Start, +End) is det.
%
%   A template ends at its period, not at the end of its line. A templates
%   section written one template per line with no periods is therefore read
%   as ONE long template, and every sentence that uses one of them is then
%   reported as missing its template, far from the cause. A template whose
%   text goes on to a new line indented no deeper than its own first line is
%   almost always that mistake (a template continued on purpose is indented
%   further), so say so at the template.
warn_template_over_lines(Start, End) :-
    (   le_kbs:current_compiling_module(M), M \== (-),
        source_substring(Start, End, S),
        sub_string(S, B, 1, _, "\n"),
        B1 is B + 1,
        sub_string(S, B1, _, 0, Next),
        leading_blanks(Next, Ind, Rest),
        Rest \== "", \+ sub_string(Rest, 0, 1, _, "\n"), \+ sub_string(Rest, 0, 1, _, "\r"),
        first_line_indent(Start, Ind0),
        Ind =< Ind0,
        \+ M:le_issue(_, template_over_lines, _, _, Start, _)
    ->  le_i18n:le_msg(template_over_lines_desc, [], Desc),
        le_i18n:le_msg(template_over_lines_fix, [], Fix),
        assertz(M:le_issue(warning, template_over_lines, Desc, Fix, Start, End))
    ;   true
    ).

leading_blanks(S, N, Rest) :-
    (   sub_string(S, 0, 1, _, C), memberchk(C, [" ", "\t"])
    ->  sub_string(S, 1, _, 0, S1), leading_blanks(S1, N1, Rest), N is N1 + 1
    ;   N = 0, Rest = S
    ).

%   The indentation of the line a template starts on (0 when the text before
%   it on its line is not only blanks, or cannot be read).
first_line_indent(Start, Ind) :-
    offset_base(Start, Base),
    From is max(Base, Start - 400),
    (   source_substring(From, Start, Before)
    ->  split_string(Before, "\n", "", Parts), last(Parts, Line),
        ( leading_blanks(Line, Ind, "") -> true ; Ind = 0 )
    ;   Ind = 0
    ).

% A template with a synonym must not carry any other addition (opposite,
% prepositional, unknown, undefined). Report an issue if it does; the
% synonym dicts are still produced so the surface forms remain usable.
validate_synonym_template([], _, _, _, _, _, _) :- !.
validate_synonym_template(Synonyms, Globals, Opposite, Prep, Unknown, Start, End) :-
    Synonyms \== [],
    ( Globals \== [] ; nonvar(Opposite) ; nonvar(Prep) ; nonvar(Unknown) ),
    !,
    ( le_kbs:current_compiling_module(M), M \== (-) ->
        le_i18n:le_msg(synonym_with_other_additions_desc, [], Desc),
        le_i18n:le_msg(synonym_with_other_additions_fix, [], Fix),
        assertz(M:le_issue(error, synonym_with_other_additions, Desc, Fix, Start, End))
    ;   true ).
validate_synonym_template(_, _, _, _, _, _, _).

template_additions(Globals, Opposite, OppositeWV, Prep, Unknown, Synonyms, NTs, FunctorArgs, TStart, TEnd) -->
    t(punctuation(';', _)),
    %   `; defines global <name>` was a third way to say what `the constants
    %   are:` and `the functions are:` (§2.3, §2.4) now say between them: a
    %   value with a name, and a value the rules compute, written where a value
    %   goes. It is no longer part of the language. The keyword is still read,
    %   so that a program that has it is told exactly that, at the line, rather
    %   than failing to parse a template for no stated reason; the name still
    %   works while the author moves it, so nothing silently changes meaning.
    (   global_marker(Written) ->
        template_instance(Tokens),
        { reconstruct_name(Tokens, G),
          ( Written == true -> defines_global_removed(TStart, TEnd) ; true ) },
        template_additions(Gs, Opposite, OppositeWV, Prep, Unknown, Synonyms, NTs, FunctorArgs, TStart, TEnd),
        { Globals = [G|Gs] }
    ;   kw(opposite) ->
        template_instance(OppositeTokens0),
        % The colon written after 'opposite:' is captured as a punct token here;
        % strip it before processing so it doesn't show up in WordsAndVars.
        { (OppositeTokens0 = [punct(':', _)|RestTokens] -> OppositeTokens = RestTokens ; OppositeTokens = OppositeTokens0) },
        { process_template(OppositeTokens, OppositeFunctorArgs, _OppositeNamesTypes, OppositeWV) },
        % Unify variables by position so main args and opposite args share Prolog vars.
        { FunctorArgs = [_|Args], OppositeFunctorArgs = [OppF|OppArgs], unify_args(Args, OppArgs) },
        { Opposite =.. [OppF | OppArgs] },
        template_additions(Globals, _, _, Prep, Unknown, Synonyms, NTs, FunctorArgs, TStart, TEnd)
    ;   kw(synonym) ->
        % A synonym maps a second surface form to the SAME predicate. Parse the
        % alternative template and unify its arguments (by position) with the main
        % template's so they share Prolog variables; its words become an extra dict
        % with the main FunctorArgs. Several synonyms may be chained.
        template_instance(SynonymTokens0),
        { (SynonymTokens0 = [punct(':', _)|SynRest] -> SynonymTokens = SynRest ; SynonymTokens = SynonymTokens0) },
        { process_template(SynonymTokens, SynonymFunctorArgs, _SynNTs, SynonymWV) },
        { FunctorArgs = [_|Args2], SynonymFunctorArgs = [_|SynArgs], unify_args(Args2, SynArgs) },
        template_additions(Globals, Opposite, OppositeWV, Prep, Unknown, Syns, NTs, FunctorArgs, TStart, TEnd),
        { Synonyms = [SynonymWV|Syns] }
    ;   prepositional_keyword ->
        { Prep = prepositional },
        template_additions(Globals, Opposite, OppositeWV, _, Unknown, Synonyms, NTs, FunctorArgs, TStart, TEnd)
    ;   unknown_keyword ->
        { Unknown = unknown },
        template_additions(Globals, Opposite, OppositeWV, Prep, _, Synonyms, NTs, FunctorArgs, TStart, TEnd)
    ;   undefined_keyword ->
        { Unknown = scenario_element },
        template_additions(Globals, Opposite, OppositeWV, Prep, _, Synonyms, NTs, FunctorArgs, TStart, TEnd)
    ;   kw(judged) ->
        % "; judged" (open textured, evaluative): an assumable scenario element
        % whose instances are DECISIONS, recorded as provenance-bearing facts
        % and never derived by rules. Solved exactly like "; assumable"; the
        % verifier, the explanation and flip queries key on the marker.
        { Unknown = judged },
        template_additions(Globals, Opposite, OppositeWV, Prep, _, Synonyms, NTs, FunctorArgs, TStart, TEnd)
    ;   kw(memorable) ->
        % "; memorable" (docs/user/reference/language.md §2.5): calls on this
        % template are memoized during a query — the first call of each
        % distinct (variant) call computes every answer, with its explanation,
        % and the later variant calls of the same query replay them
        % (reasoner:memo_solve/8). Recorded as le_memorable(F, A) in the
        % compiling module, like a service binding.
        { record_memorable_template(FunctorArgs) },
        template_additions(Globals, Opposite, OppositeWV, Prep, Unknown, Synonyms, NTs, FunctorArgs, TStart, TEnd)
    ;   kw(chain_of) ->
        % "; chain of: *an event* is caused directly by *an event*"
        % (docs/user/reference/language.md §18.5): this template is the chain
        % of that one; the second pass writes the two rules of the closure.
        template_instance(BaseTokens0),
        { (BaseTokens0 = [punct(':', _)|BaseTokens] -> true ; BaseTokens = BaseTokens0) },
        { process_template(BaseTokens, BaseFA, _, _) },
        { record_chain_template(FunctorArgs, BaseFA, TStart, TEnd) },
        template_additions(Globals, Opposite, OppositeWV, Prep, Unknown, Synonyms, NTs, FunctorArgs, TStart, TEnd)
    ;   kw(one_value) ->
        % "; one value" (docs/user/reference/language.md §2): the template's
        % last place has at most one value for each value of its other places
        % (an attribute of cardinality one). A case search (le_cases.pl) then
        % takes two facts that give it for the same owner to be one fact.
        { record_one_value_template(FunctorArgs) },
        template_additions(Globals, Opposite, OppositeWV, Prep, Unknown, Synonyms, NTs, FunctorArgs, TStart, TEnd)
    ;   kw(via_service) ->
        % "; via service matcher": goals on this template are answered at run
        % time by the declared service (le_services.pl), called once per
        % distinct request.
        t(word(Service)),
        { record_service_template(FunctorArgs, Service) },
        template_additions(Globals, Opposite, OppositeWV, Prep, Unknown, Synonyms, NTs, FunctorArgs, TStart, TEnd)
    ;   kw(known_as) ->
        % "; known as played" binds this template to an LPS functor
        % (lps2's docs/user/reference/le-for-lps.md §2). The generated internal syntax, the
        % timeline lanes, the state-transitions diagram and any companion .lps
        % file all name the predicate, so the author needs to be able to
        % choose it rather than accept LE2's derived `has_played`.
        t(word(Functor)),
        { record_template_functor(FunctorArgs, Functor, TStart, TEnd) },
        template_additions(Globals, Opposite, OppositeWV, Prep, Unknown, Synonyms, NTs, FunctorArgs, TStart, TEnd)
    ;   default_value(Value), kw(by_default) ->
        % "; 0 by default" on a fluent (lps2's docs/user/reference/le-for-lps.md §2): the value
        % its LAST place holds for every key no fact is stored for — a
        % Solidity mapping's zero, a C+ `default`. Recorded like `known as`.
        { record_template_default(FunctorArgs, Value, TStart, TEnd) },
        template_additions(Globals, Opposite, OppositeWV, Prep, Unknown, Synonyms, NTs, FunctorArgs, TStart, TEnd)
    ;   kw(image) ->
        % "; image "URL"" on a TEMPLATE: only meaningful on a no-variable
        % (propositional) template — its single ground literal then renders as
        % that image in the Bento Box (a fallback when the scenario fact
        % carries no image of its own). A template with variables gets a
        % warning and the image is dropped.
        ( t(doubleQuoteString(URL, loc(UStart, UEnd))) | t(quoteString(URL, loc(UStart, UEnd))) ),
        { record_template_image(FunctorArgs, URL, UStart, UEnd) },
        template_additions(Globals, Opposite, OppositeWV, Prep, Unknown, Synonyms, NTs, FunctorArgs, TStart, TEnd)
    ).
template_additions([], _, _, _, _, [], _, _, _, _) --> [].

%!  record_template_functor(+FunctorArgs, +Functor, +TStart, +TEnd) is det.
%
%   Records `; known as f` for the template whose derived functor is the head
%   of FunctorArgs. Recorded as a fact in the compiling module rather than
%   carried in the dict, so that nothing about the dict's shape — which nine
%   other predicates destructure — has to change for a target-specific
%   annotation.
record_template_functor(FunctorArgs, Functor, TStart, TEnd) :-
    (   le_kbs:current_compiling_module(M), M \== (-)
    ->  FunctorArgs = [Derived|Args],
        length(Args, Arity),
        (   le_grammar:lps_target
        ->  assertz(M:le_lps_functor(Derived/Arity, Functor))
        ;   le_i18n:le_msg(known_as_not_lps_desc, [], Desc),
            le_i18n:le_msg(known_as_not_lps_fix, [], Fix),
            assertz(M:le_issue(warning, known_as_not_lps, Desc, Fix, TStart, TEnd))
        )
    ;   true
    ).

%!  default_value(-Value)// is nondet.
%
%   The constant of a `; <value> by default` addition: a number, a quoted
%   text, or a name (`the zero address`) — the shortest run of words that the
%   keyword follows.
default_value(N) --> t(number(N, _)).
default_value(S) --> t(doubleQuoteString(S, _)).
default_value(S) --> t(quoteString(S0, _)), { atom_string(S0, S) }.
default_value(A) --> default_words(Ws), { atomic_list_concat(Ws, ' ', A) }.

default_words([W]) --> t(word(W, _)).
default_words([W|Ws]) --> t(word(W, _)), default_words(Ws).

%!  record_template_default(+FunctorArgs, +Value, +TStart, +TEnd) is det.
%
%   Records `; <value> by default` as le_lps_default(F/A, Value) in the
%   compiling module (le_lps.pl emits it as `defaults([...])`). Only an LPS
%   fluent has one: a template with no place for the value, or a document
%   that is not an LPS program, gets a warning instead.
record_template_default(FunctorArgs, Value, TStart, TEnd) :-
    (   le_kbs:current_compiling_module(M), M \== (-)
    ->  FunctorArgs = [Derived|Args],
        length(Args, Arity),
        (   le_grammar:lps_target, Arity >= 1
        ->  assertz(M:le_lps_default(Derived/Arity, Value))
        ;   le_i18n:le_msg(default_not_lps_desc, [], Desc),
            le_i18n:le_msg(default_not_lps_fix, [], Fix),
            assertz(M:le_issue(warning, default_not_lps, Desc, Fix, TStart, TEnd))
        )
    ;   true
    ).

%!  record_memorable_template(+FunctorArgs) is det.
%
%   `; memorable` (docs/user/reference/language.md §2.5): records
%   le_memorable(F, A) in the compiling module; the reasoner memoizes the
%   calls of that predicate within a query (reasoner:memorable_goal/3).
record_memorable_template(FunctorArgs) :-
    (   le_kbs:current_compiling_module(M), M \== (-)
    ->  FunctorArgs = [F|Args], length(Args, A),
        (   current_predicate(M:le_memorable/2), M:le_memorable(F, A)
        ->  true
        ;   assertz(M:le_memorable(F, A))
        )
    ;   true
    ).

%!  record_chain_template(+FunctorArgs, +BaseFA, +Start, +End) is det.
%
%   `; chain of: <template>`: records le_chain(F, BF, Start, End) in the
%   compiling module, for two templates of two places each.
record_chain_template([F|Args], [BF|BArgs], Start, End) :-
    (   le_kbs:current_compiling_module(M), M \== (-)
    ->  (   length(Args, 2), length(BArgs, 2)
        ->  assertz(M:le_chain(F, BF, Start, End))
        ;   le_i18n:le_msg(chain_not_binary_desc, [], Desc),
            le_i18n:le_msg(chain_not_binary_fix, [], Fix),
            assertz(M:le_issue(error, chain_not_binary, Desc, Fix, Start, End))
        )
    ;   true
    ).

%   The two rules of each chain (language.md §18.5), added once, to the first
%   knowledge base of the program: H(X, Z) if B(X, Z); H(X, Z) if B(X, Y) and
%   H(Y, Z). The reasoner's loop check ends a cycle in the facts.
chain_clauses(M, Clauses) :-
    (   current_predicate(M:le_chain/4),
        \+ nb_current(le_chains_written, true)
    ->  nb_setval(le_chains_written, true),
        findall(C, ( M:le_chain(F, BF, S, E),
                     (   chain_in_time(F, BF)
                     ->  chain_issue(chain_in_time, S, E), fail
                     ;   chain_clause(F, BF, S, E, C)
                     ) ), Clauses)
    ;   Clauses = []
    ).

%   In LE for LPS, a chain of fluents or events is a question of the order of
%   events, which LPS's causal laws answer: refused.
chain_in_time(F, BF) :-
    lps_target,
    member(G, [F/2, BF/2]),
    catch(lps_section_role(G, Role), _, fail),
    memberchk(Role, [fluent, event, action, prolog_event]), !.

chain_issue(Type, S, E) :-
    (   le_kbs:current_compiling_module(M), M \== (-)
    ->  atom_concat(Type, '_desc', DK), atom_concat(Type, '_fix', FK),
        le_i18n:le_msg(DK, [], Desc), le_i18n:le_msg(FK, [], Fix),
        assertz(M:le_issue(error, Type, Desc, Fix, S, E))
    ;   true
    ).

chain_clause(F, BF, S, E, clause(H, B, S, E, ID)) :-
    H =.. [F, X, Z], B =.. [BF, X, Z],
    format(atom(ID), 'chain_~w_1', [F]).
chain_clause(F, BF, S, E, clause(H, and(B, H2), S, E, ID)) :-
    H =.. [F, X, Z], B =.. [BF, X, Y], H2 =.. [F, Y, Z],
    format(atom(ID), 'chain_~w_2', [F]).

%!  record_one_value_template(+FunctorArgs) is det.
%
%   `; one value`: records le_one_value(F, A) in the compiling module.
record_one_value_template(FunctorArgs) :-
    (   le_kbs:current_compiling_module(M), M \== (-)
    ->  FunctorArgs = [F|Args], length(Args, A),
        (   current_predicate(M:le_one_value/2), M:le_one_value(F, A)
        ->  true
        ;   assertz(M:le_one_value(F, A))
        )
    ;   true
    ).

%!  record_service_template(+FunctorArgs, +Service) is det.
%
%   Records `; via service <name>` for the template, as
%   le_service_template(F/A, Name) in the compiling module.
record_service_template(FunctorArgs, Service) :-
    (   le_kbs:current_compiling_module(M), M \== (-)
    ->  FunctorArgs = [F|Args], length(Args, A),
        assertz(M:le_service_template(F/A, Service))
    ;   true
    ).

%!  record_genitive_slots(+Tokens, +FunctorArgs) is det.
%
%   In a language that says a genitive with a preposition as well
%   (languages.csv, `genitive_preposition`: German `von`), a place of a
%   template written as a genitive after a noun ("der Vater *einer
%   Person*") takes a name with that preposition: the parser reads "der
%   Vater von John", and an answer or an explanation writes it so, not "der
%   Vater John". Stores le_genitive_slot(Functor, N) for the N-th place. A
%   place is a genitive when its article is a genitive article of the
%   language (keywords.csv, class `genitive_article`: `eines`, `einer`,
%   `des`) and the word before it is a noun (it
%   has a capital) after an article.
record_genitive_slots(Tokens, FunctorArgs) :-
    (   le_kbs:current_compiling_module(M), M \== (-),
        FunctorArgs = [F|_],
        le_i18n:le_active_language(Lang),
        catch(le_i18n:language_param(Lang, genitive_preposition, [_|_]), _, fail)
    ->  findall(N, genitive_slot(Tokens, N), Ns),
        forall(member(N, Ns),
               ( M:le_genitive_slot(F, N) -> true ; assertz(M:le_genitive_slot(F, N)) ))
    ;   true
    ).

genitive_slot(Tokens, N) :-
    include([T]>>(T = var(_, _) ; T = var(_)), Tokens, Vars),
    nth1(N, Vars, Var),
    nth1(I, Tokens, Var), I >= 3,
    ( Var = var([A|_], _) ; Var = var([A|_]) ),
    le_i18n:class_member(genitive_article, A),
    I1 is I - 1, I2 is I - 2,
    nth1(I1, Tokens, word(Noun, _)),
    nth1(I2, Tokens, word(Art, _)),
    sub_atom(Noun, 0, 1, _, C), char_type(C, upper(_)),
    (   le_i18n:class_member(article, Art) -> true
    ;   le_i18n:class_member(definite_article, Art)
    ).

%!  record_slot_articles(+Tokens, +FunctorArgs) is det.
%
%   In a language whose articles change with the case (languages.csv,
%   `inflection_endings`: German), the article of each place of a template,
%   as le_slot_article(Functor, N, Article). An answer or an explanation
%   that names an open place writes it with that article: "Bea besitzt ab
%   einem Zeitpunkt …" for the template "*eine Person* besitzt ab *einem
%   Zeitpunkt* …", not "ab ein Zeitpunkt".
record_slot_articles(Tokens, [F|_]) :-
    (   le_kbs:current_compiling_module(M), M \== (-),
        le_i18n:le_active_language(Lang),
        catch(le_i18n:language_param(Lang, inflection_endings, [_|_]), _, fail)
    ->  include([T]>>(T = var(_, _) ; T = var(_)), Tokens, Vars),
        forall(( nth1(N, Vars, Var),
                 ( Var = var([Art, _|_], _) ; Var = var([Art, _|_]) ),
                 is_article(Art),
                 \+ M:le_slot_article(F, N, _) ),
               assertz(M:le_slot_article(F, N, Art)))
    ;   true
    ).
record_slot_articles(_, []).

%!  record_type_articles(+Tokens) is det.
%
%   The article each type has in the templates ("*uma pessoa*": pessoa,
%   uma), the first one met, as le_type_article(Type, Article): the system
%   writes the type with an article of the same gender where it names a
%   place itself (a case of a case search, the element of an aggregate:
%   le_kbs:type_gender/3).
record_type_articles(Tokens) :-
    (   le_kbs:current_compiling_module(M), M \== (-)
    ->  forall(( member(T, Tokens), ( T = var(Words, _) ; T = var(Words) ),
                 Words = [Art, _|_], is_article(Art),
                 extract_var_info_from_words(Words, _, Type),
                 \+ M:le_type_article(Type, _) ),
               assertz(M:le_type_article(Type, Art)))
    ;   true
    ).

%!  record_template_image(+FunctorArgs, +URL, +UStart, +UEnd) is det.
%
%   Stores le_template_image(Functor, URL) for a no-variable template with a
%   well-formed http(s) URL; otherwise asserts a warning and drops the image.
record_template_image(FunctorArgs, URL0, UStart, UEnd) :-
    (   \+ ( le_kbs:current_compiling_module(M), M \== (-) ) -> true
    ;   le_kbs:current_compiling_module(M),
        (   FunctorArgs = [_|Args], Args \== []
        ->  le_i18n:le_msg(image_template_vars_desc, [], Desc),
            le_i18n:le_msg(image_template_vars_fix, [], Fix),
            assertz(M:le_issue(warning, image_template_vars, Desc, Fix, UStart, UEnd))
        ;   \+ well_formed_image_url(URL0)
        ->  le_i18n:le_msg(image_bad_url_desc, [url-URL0], Desc),
            le_i18n:le_msg(image_bad_url_fix, [], Fix),
            assertz(M:le_issue(warning, image_bad_url, Desc, Fix, UStart, UEnd))
        ;   FunctorArgs = [F],
            atom_string(URL, URL0),
            assertz(M:le_template_image(F, URL))
        )
    ).

% prepositional_keyword matches the marker declaring a template prepositional (a
% chainable phrase constraining a variable). English accepts 'prepositional' and
% its synonym 'composite'; both map to the same downstream 'prepositional'
% semantics. The surface words come from the 'prepositional' lexicon key.
prepositional_keyword --> kw(prepositional).

% unknown_keyword matches the marker declaring a template (or fact) as
% assumable/abducible. English accepts 'unknown' and its synonyms 'assumed' and
% 'assumable'; all map to the same downstream 'unknown' semantics.
unknown_keyword --> kw(unknown).

% undefined_keyword marks a template as a scenario element: facts matching it
% are expected only in scenarios, never defined in the knowledge base. The
% verifier will suppress 'undefined_predicate' warnings for it and instead warn
% if it appears as a fact or rule head in the knowledge base.
undefined_keyword --> kw(undefined).


% validate_prepositional_template(+Prep, +FunctorArgs, +WordsAndVars, +Start, +End)
% Reports an issue if the template marked 'prepositional' is malformed.
validate_prepositional_template(Prep, _, _, _, _) :- var(Prep), !.
validate_prepositional_template(prepositional, [_Functor|Args], WordsAndVars, Start, End) :-
    ( le_kbs:current_compiling_module(M) -> true ; M = (-) ),
    length(Args, N),
    (   N == 2 -> true
    ;   le_i18n:le_msg(prepositional_arity_desc, [n-N], Desc),
        le_i18n:le_msg(prepositional_arity_fix, [], Fix),
        (M \== (-) -> assertz(M:le_issue(error, prepositional_arity, Desc, Fix, Start, End)) ; true)
    ),
    (   WordsAndVars = [V|_], var(V) -> true
    ;   le_i18n:le_msg(prepositional_first_arg_desc, [], Desc2),
        le_i18n:le_msg(prepositional_first_arg_fix, [], Fix2),
        (M \== (-) -> assertz(M:le_issue(error, prepositional_first_arg, Desc2, Fix2, Start, End)) ; true)
    ).
validate_prepositional_template(_, _, _, _, _).

unify_args([], []).
unify_args([A|As], [B|Bs]) :- A = B, unify_args(As, Bs).

process_template(Tokens, FunctorArgs, NamesTypes, WordsAndVars) :-
    extract_functor(Tokens, Functor),
    process_template_parts(Tokens, Args, NamesTypes, WordsAndVars),
    (   is_a_taxonomy_template(WordsAndVars, Args, Type, SuperType) ->
        FunctorArgs = [is_a, Type, SuperType]
    ;   FunctorArgs = [Functor|Args]
    ).

is_a_taxonomy_template(WordsAndVars, Args, Type, SuperType) :-
    WordsAndVars = [Type | Rest],
    le_i18n:kw_synonym_words(is_a, IsAWords),
    append(Prefix, [SuperType], Rest),
    Prefix == IsAWords,
    member_var(Type, Args),
    member_var(SuperType, Args).

member_var(V, [H|_]) :- V == H, !.
member_var(V, [_|T]) :- member_var(V, T).

extract_functor(Tokens, Functor) :-
    findall(W, (member(T, Tokens), (T = word(W, _) ; T = number(W, _))), Words),
    template_functor(Words, Functor).

%!  template_functor(+Words, -Functor) is det.
%
%   A template's functor: its words joined with '_'. A name that would begin
%   with `le_` (a French or Italian template beginning with the article
%   "le": "le taux de *une catégorie* est *un nombre*") is given a `t_` in
%   front, since the system reserves `le_` for its own built-in predicates.
template_functor(Words, Functor) :-
    atomic_list_concat(Words, '_', F0),
    (   sub_atom(F0, 0, _, _, le_) -> atom_concat(t_, F0, Functor) ; Functor = F0 ).

process_template_parts([], [], [], []).
process_template_parts([var(Words, _)|Ps], [V|Args], [V-Type|NTs], [V|WVs]) :-
    !, extract_var_info_from_words(Words, _Name, Type),
    process_template_parts(Ps, Args, NTs, WVs).
process_template_parts([var(Words)|Ps], [V|Args], [V-Type|NTs], [V|WVs]) :-
    !, extract_var_info_from_words(Words, _Name, Type),
    process_template_parts(Ps, Args, NTs, WVs).
process_template_parts([word(W, _)|Ps], Args, NTs, [W|WVs]) :-
    !, process_template_parts(Ps, Args, NTs, WVs).
process_template_parts([number(N, _)|Ps], Args, NTs, [N|WVs]) :-
    !, process_template_parts(Ps, Args, NTs, WVs).
process_template_parts([punct(P, _)|Ps], Args, NTs, [P|WVs]) :-
    !, process_template_parts(Ps, Args, NTs, WVs).
process_template_parts([punctuation(P, _)|Ps], Args, NTs, [P|WVs]) :-
    !, process_template_parts(Ps, Args, NTs, WVs).
process_template_parts([expr(_)|Ps], [V|Args], [V-expr|NTs], [V|WVs]) :-
    !, process_template_parts(Ps, Args, NTs, WVs).
process_template_parts([date(D, _)|Ps], Args, NTs, [D|WVs]) :-
    !, process_template_parts(Ps, Args, NTs, WVs).
process_template_parts([string(S, _)|Ps], Args, NTs, [S|WVs]) :-
    !, process_template_parts(Ps, Args, NTs, WVs).
process_template_parts([list(_, _)|Ps], [V|Args], [V-list|NTs], [V|WVs]) :-
    !, process_template_parts(Ps, Args, NTs, WVs).
process_template_parts([list(_)|Ps], [V|Args], [V-list|NTs], [V|WVs]) :-
    !, process_template_parts(Ps, Args, NTs, WVs).

extract_var_info_from_words(Words, Name, Type) :-
    ( Words = [Art | Rest], Rest \== [], is_article(Art) -> atomic_list_concat(Rest, ' ', Type); atomic_list_concat(Words, ' ', Type)),
    Name = Type.

is_article(A) :- le_i18n:class_member(article, A).

is_ignorable(W) :- le_i18n:class_member(ignorable, W).

% template_instance(Tokens) parses a sequence of tokens that form a template instance.
template_instance([P|Ps]) -->
    template_instance_part(P),
    template_instance_tail(Ps).

% template_instance_tail(Tokens) parses the remainder of a template instance.
template_instance_tail([P|Ps]) -->
    \+ is_terminator,
    \+ next_section_start,
    template_instance_part(P), !,
    template_instance_tail(Ps).
template_instance_tail([]) --> [].

% template_instance_part(Part) parses a single component of a template instance.
template_instance_part(var(Words, loc(Start, End))) --> t(punctuation('*', loc(Start, _))), template_var_words(Words), t(punctuation('*', loc(_, End))).
template_instance_part(word(W, Loc)) --> t(word(W, Loc)).
template_instance_part(number(N, Loc)) --> t(number(N, Loc)).
template_instance_part(date(D, Loc)) --> t(date(D, Loc)).
template_instance_part(string(S, Loc)) --> t(quoteString(S, Loc)).
template_instance_part(string(S, Loc)) --> t(doubleQuoteString(S, Loc)).
% A list part carries its source location like every other part — without it,
% an item STARTING with a list (e.g. the fact "[Alice, Bob] is a set.") got
% Start = 0, which downstream (addSessionFact) means "no source info", so such
% scenario facts lost their source ranges and e.g. never appeared as Proof
% Game cards.
template_instance_part(list(L, loc(Start, End))) --> t(punct('[', loc(Start, _))), list_elements(L), t(punct(']', loc(_, End))).
template_instance_part(expr(E)) --> t(punct('(')), template_instance(E), t(punct(')')).
template_instance_part(punct(P, Loc)) --> t(punctuation(P, Loc)), { \+ member(P, ['[', ']', '(', ')']) }.
template_instance_part(punct('(', Loc)) --> t(punctuation('(', Loc)).
template_instance_part(punct(')', Loc)) --> t(punctuation(')', Loc)).

% template_var_words(Words) parses the words inside a *variable*.
template_var_words([W|Ws]) --> t(word(W)), !, template_var_words(Ws).
template_var_words([]) --> [].

% list_elements(Elements) parses a comma-separated list of template instances.
list_elements([E|Es]) --> with_allow_commas(false, template_instance(E)), ( t(punct(',')), !, list_elements(Es) | { Es = [] } ).
list_elements([]) --> [].

numbered_body(numbered(Body), End) --> 
    numbered_body_tokens(Body), 
    any_indent, t(punctuation('.', loc(_, End))).

numbered_body_tokens([T|Ts]) -->
    \+ is_real_terminator,
    [T], !,
    numbered_body_tokens(Ts).
numbered_body_tokens([]) --> [].

is_real_terminator(Ts, Ts) :-
    Ts = [punctuation('.', _), indent(_, _) | _].
is_real_terminator(Ts, Ts) :-
    Ts = [punctuation('.', _)].

% body(Body, End) parses the body of a rule, ending with a period.
body(Body, End) --> body_tokens(Body), any_indent, t(punctuation('.', loc(_, End))).

% body_tokens(Tokens) parses the sequence of tokens in a rule body.
body_tokens([T|Ts]) --> \+ is_body_terminator, body_token(T), !, body_tokens(Ts).
body_tokens([]) --> [].

% body_token(Token) parses a single token in a rule body, including indentation.
body_token(T) --> [T].

% is_terminator matches tokens that end a template instance (period, comma, or 'if').
%
% It is asked before every word of every sentence, and its alternatives
% look up the words of eight keywords each time (a third of the time of
% loading a workbook's twin): a token that cannot begin any of them is
% refused at once. The alternatives are tried only before one of ; . , or
% before a word that begins one of the eight keywords (any of their
% synonyms), and a token refused here matches none of them: nothing else
% changes, the position noted by t//1 included.
is_terminator --> terminator_may_start, is_terminator_.

terminator_may_start(S, S) :-
    terminator_words(Ws),
    (   Ws == any
    ->  true
    ;   terminator_skip(S, S1),
        S1 = [T|_],
        (   T = punctuation(P, _) -> memberchk(P, [';', '.', ','])
        ;   T = word(W, _) -> memberchk(W, Ws)
        )
    ).

terminator_skip([T|Ts], S) :-
    ( T = indent(_, _) ; T = line_comment(_, _) ; T = multi_comment(_, _) ), !,
    terminator_skip(Ts, S).
terminator_skip(S, S).

terminator_keys([only_if, if, unless, either, any_of, all_of, and_unless, expects]).

%   The first words of the keywords' synonyms in the active language (`any`
%   when one of them has no words, and matches before anything), kept for
%   that language and that generation of the keyword tables
%   (le_i18n:load_i18n/0).
:- dynamic terminator_words_cache/3.
terminator_words(Ws) :-
    le_i18n:le_active_language(Lang),
    flag(le_i18n_generation, N, N),
    (   terminator_words_cache(Lang, N, Ws0)
    ->  Ws = Ws0
    ;   terminator_keys(Keys),
        findall(Words, ( member(K, Keys), le_i18n:kw_synonym_words(K, Words) ), All),
        (   memberchk([], All) -> Ws = any
        ;   findall(W, member([W|_], All), Ws1), sort(Ws1, Ws)
        ),
        retractall(terminator_words_cache(Lang, _, _)),
        assertz(terminator_words_cache(Lang, N, Ws))
    ).

is_terminator_ --> any_indent, kw(only_if).
is_terminator_ --> any_indent, t(punctuation(';', _)).
is_terminator_ --> any_indent, kw(if), t(punctuation(':', _)).
is_terminator_ --> any_indent, kw(unless), t(punctuation(':', _)).
is_terminator_ --> any_indent, t(punctuation('.', _)), peek_terminator.
is_terminator_ --> any_indent, t(punctuation(',', _)), { \+ get_allow_commas(true) }.
is_terminator_ --> any_indent, t(punctuation(',', _)), peek_terminator, \+ amount_modifier_ahead.
is_terminator_ --> any_indent, kw(if).
is_terminator_ --> any_indent, kw(unless).
is_terminator_ --> any_indent, kw(either).
is_terminator_ --> any_indent, kw(any_of).
is_terminator_ --> any_indent, kw(all_of).
is_terminator_ --> any_indent, kw(and_unless).
is_terminator_ --> any_indent, kw(expects).

% A line-ending comma does not end a sentence when the next line starts with
% an amount modifier (language.md §18.4): "... whichever is the less, / less
% the excess, / up to the limit".
amount_modifier_ahead(S, S) :-
    terminator_skip(S, S1),
    amount_keyword_at(S1, K, _), amount_modifier_key(K), !.

peek_terminator, [T] --> [T], { is_indent_or_comment(T) }, !.
peek_terminator --> eos.

% is_body_terminator matches the period that ends a rule body.
is_body_terminator --> any_indent, t(punctuation('.', _)).

% any_indent matches any number of indentation tokens and comments.
any_indent --> any_indent(_).

% any_indent(N) matches indentation and returns the level N.
any_indent(N) --> [indent(N1, _)], !, any_indent_tail(N1, N).
any_indent(N) --> [line_comment(_, _)], !, any_indent(N).
any_indent(N) --> [multi_comment(_, _)], !, any_indent(N).
any_indent(0) --> [].

% any_indent_tail(N1, N) handles subsequent indentation tokens and comments.
any_indent_tail(_, N) --> [indent(N2, _)], !, any_indent_tail(N2, N).
any_indent_tail(N1, N) --> [line_comment(_, _)], !, any_indent_tail(N1, N).
any_indent_tail(N1, N) --> [multi_comment(_, _)], !, any_indent_tail(N1, N).
any_indent_tail(N, N) --> [].

% t(Token) is a helper to match a token while skipping preceding indentation/comments.
t(T) --> any_indent, [T], { T \= indent(_, _), T \= line_comment(_, _), T \= multi_comment(_, _), ( T =.. [_, _, loc(Start, _)] -> set_token_pos(Start); true) }.
t(word(W, L)) --> any_indent, [word(W, L)], { L = loc(Start, _), set_token_pos(Start) }.
t(word(W)) --> any_indent, [word(W, L)], { L = loc(Start, _), set_token_pos(Start) }.
t(number(N, L)) --> any_indent, [number(N, L)], { L = loc(Start, _), set_token_pos(Start) }.
t(number(N)) --> any_indent, [number(N, L)], { L = loc(Start, _), set_token_pos(Start) }.
t(punctuation(P, L)) --> any_indent, [punctuation(P, L)], { L = loc(Start, _), set_token_pos(Start) }.
t(punctuation(P)) --> any_indent, [punctuation(P, L)], { L = loc(Start, _), set_token_pos(Start) }.
t(punct(P, L)) --> any_indent, [punctuation(P, L)], { L = loc(Start, _), set_token_pos(Start) }.
t(punct(P)) --> any_indent, [punctuation(P, L)], { L = loc(Start, _), set_token_pos(Start) }.
t(date(D, L)) --> any_indent, [date(D, L)], { L = loc(Start, _), set_token_pos(Start) }.
t(date(D)) --> any_indent, [date(D, L)], { L = loc(Start, _), set_token_pos(Start) }.
t(quoteString(S, L)) --> any_indent, [quoteString(S, L)], { L = loc(Start, _), set_token_pos(Start) }.
t(doubleQuoteString(S, L)) --> any_indent, [doubleQuoteString(S, L)], { L = loc(Start, _), set_token_pos(Start) }.

skip_comments --> any_indent.

% Semantics: Helper functions
is_proper_name_atom(W) :-
    atom(W),
    atom_codes(W, [C|Codes]),
    code_type(C, upper),
    % Must not be all caps (those are IDs/variables)
    ( Codes == [] -> true ; member(C2, Codes), code_type(C2, lower) ).

is_upper_atom(W) :-
    atom(W),
    atom_codes(W, Codes),
    forall(member(C, Codes), (code_type(C, upper) ; code_type(C, digit) ; C == 0'_)).

is_all_caps(Atom) :-
    atom_codes(Atom, Codes),
    maplist(is_upper_code, Codes).

is_upper_code(C) :- code_type(C, upper).
is_upper_code(C) :- code_type(C, digit).
is_upper_code(0'_).

is_proper_name(Words) :-
    Words \== [],
    forall(member(W, Words), is_proper_name_atom(W)).

is_id(W) :- atom(W), atom_length(W, 1), is_upper_atom(W).
is_id(W) :- atom(W), atom_length(W, L), L =< 6, is_all_caps(W), \+ (W == 'UK').
is_id(W) :- atom(W), atom_length(W, L), L =< 3, is_proper_name_atom(W),
    %  not in a language that writes every noun with a capital (languages.csv,
    %  `sentence_capitals`: German): there "Rad", "Tag", "Ort" and the names
    %  "Bob", "Eva", "Jan" are words, and a variable has a capital letter
    %  alone or capitals only ("B", "T1", "AB").
    \+ ( le_i18n:le_active_language(Lang),
         catch(le_i18n:language_param(Lang, sentence_capitals, true), _, fail) ).

is_reserved(W) :- le_i18n:class_member(reserved, W).

extract_id(Words, Name) :-
    \+ (member(W, Words), is_reserved(W)),
    ( append(TypeWords, [ID], Words), TypeWords \== [], is_id(ID) -> Name = ID; atomic_list_concat(Words, ' ', Name)).

extract_var_name(Words, Name) :-
    extract_var_name_extension(Words, Name), !.
extract_var_name(Words, Name) :-
    (   Words = [Art | Rest], Rest \== [], is_article(Art),
        \+ capital_id_not_article(Art, Rest) ->
            %  (at most five words of type: a qualifier that tells two
            %  variables of one type apart, `a second`, is not one of them)
            strip_leading_qualifiers(Rest, Core), length(Core, L), L =< 5,
            extract_id(Rest, Name)
        ; Words = [W1 | Rest], Rest \== [], le_i18n:class_member(each, W1) ->
            length(Rest, L), L =< 5,
            extract_id(Rest, Name)
        ; Words = [W1 | Rest], Rest \== [], le_i18n:class_member(wh_var, W1) ->
            length(Rest, L), L =< 5,
            extract_id(Rest, Name)
        ; Words = [W], wh_pronoun(W) -> capitalize_atom(W, Name)
        ; Words = [W], is_id(W) -> Name = W
    ).

%   A capital `A` (or another one-letter article written in capitals) is the
%   variable A, not the article, when what follows it is not a word: in
%   `P = A - 2000` the phrase `A - 2000` is an expression on the variable A.
%   Read as the article, it named a fresh variable "- 2000", and the rule
%   computed nothing (a Contract Assistant draft paid the deductible instead of
%   the loss less the deductible).
capital_id_not_article(Art, [Next|_]) :-
    is_id(Art),
    \+ ( atom(Next), atom_codes(Next, [C|_]), code_type(C, alpha) ).

% A standalone interrogative pronoun usable as a variable ("who", "what",
% "when", "where" in English); its capitalised surface becomes the variable
% name ('Who', 'What', ...), whatever the language.
wh_pronoun(W) :-
    (   le_i18n:class_member(who, W)
    ;   le_i18n:class_member(what, W)
    ;   le_i18n:class_member(when, W)
    ;   le_i18n:class_member(where, W)
    ), !.

capitalize_atom(W, Cap) :-
    atom_codes(W, [C|Cs]),
    ( code_type(C, lower(U)) -> atom_codes(Cap, [U|Cs]) ; Cap = W ).

%!  allow_var_name(+Mode, +Words, -Name) is semidet.
%
%   Decides whether a sequence of Words introduces a variable, and under
%   what determiner policy:
%   - Mode == true: any article (a/an/the/some) or id introduces a variable
%     (the classic rule/query behaviour). A *definite* phrase is only ever an
%     anaphoric reference, never an introduction: see definite_is_anaphoric/3.
%   - Mode == indefinite: only an indefinite determiner (a/an/some) introduces
%     a fresh variable. A definite phrase ("the repair cost") is left to be
%     treated as a constant individual. Used when parsing scenario facts, where
%     "a damage" is an (existentially) typed variable but "the repair cost" is a
%     specific individual.
allow_var_name(true, Words, Name) :- \+ arithmetic_phrase(Words), extract_var_name(Words, Name).
allow_var_name(indefinite, Words, Name) :- \+ definite_phrase(Words), \+ arithmetic_phrase(Words), extract_var_name(Words, Name).

%   A phrase with an operator of arithmetic in it is a calculation, never a
%   variable's description: "the minimum participation + C" had been read as
%   the variable C (a phrase that ends in an id is that variable), so `M =
%   the minimum participation + C` gave M = C, silently; likewise `N = the pi
%   * R`. A hyphen counts only directly before the last word (`the base - C`;
%   `the x-ray machine C` is a name).
arithmetic_phrase(Words) :-
    append(Front, [_], Words), Front \== [],
    (   member(Op, Front), memberchk(Op, ['+', '*', '/'])
    ->  true
    ;   append(_, ['-'], Front), length(Front, NF), NF >= 3
    ).

definite_phrase([Art | _]) :- le_i18n:class_member(definite_article, Art).

%!  definite_is_anaphoric(+Words, +Name, +VMIn) is semidet.
%
%   Gate applied to a phrase that allow_var_name/3 accepted as a variable, in
%   rule/query mode. An *indefinite* phrase ("a white rabbit") introduces a
%   variable and always passes. A *definite* phrase ("the white rabbit") is a
%   variable only when that same variable has already been introduced in the
%   same sentence — i.e. its name is in the variable map. Otherwise it is not a
%   variable at all: it falls through to the constant branches of
%   extract_value_from_parts/8 and denotes a global constant, 'the white
%   rabbit', the same individual named by that phrase anywhere else in the
%   program (scenarios included, where definite phrases are already constants).
%
%   To force a variable out of a definite phrase that nothing introduced, name
%   it explicitly: *the white rabbit*.
definite_is_anaphoric(Words, _Name, _VMIn) :- \+ definite_phrase(Words), !.
definite_is_anaphoric(_Words, Name, VMIn) :-
    normalize_var_name(Name, NormName),
    vm_member(NormName, _, VMIn).

unify_with_vmap(Name, Var, VMIn, VMOut, IsVar) :-
    unify_with_vmap_extension(Name, Var, VMIn, VMOut, IsVar), !.
unify_with_vmap(Name, Var, VMIn, VMOut, IsVar) :-
    normalize_var_name(Name, NormName),
    (   (IsVar == true ; is_id(Name)) ->  
        ( vm_member(NormName, ExistingVar, VMIn) -> Var = ExistingVar, VMOut = VMIn; VMOut = [NormName-Var|VMIn])
        ;   
        vm_member(NormName, ExistingVar, VMIn) -> Var = ExistingVar, VMOut = VMIn
        ;   
        % Not a known variable and no article/ID, so it's a constant
        Var = Name, VMOut = VMIn
    ).

unify_with_vmap(Name, Var, VMIn, VMOut) :-
    unify_with_vmap(Name, Var, VMIn, VMOut, false).

normalize_var_name(Name, Norm) :-
    re_replace("_"/g, " ", Name, N1),
    re_replace("  +"/g, " ", N1, N2),
    atom_string(Norm0, N2),
    inflected_var_name(Norm0, Norm).

%!  inflected_var_name(+Name, -Norm) is det.
%
%   In a language whose adjectives take endings (languages.csv,
%   `inflection_endings`: German), the words that tell two variables of one
%   type apart (the class `qualifier`: first, second, other …) change with
%   the article and the case: "ein erster Zeitpunkt", "der erste Zeitpunkt",
%   "dem ersten Zeitpunkt", "eine andere Person", "der anderen Person". All
%   name one variable, so the ending of such a word is left out of the name.
%   Any other language: the name as it is.
inflected_var_name(Name, Norm) :-
    le_i18n:le_active_language(Lang),
    catch(le_i18n:language_param(Lang, inflection_endings, Endings), _, fail),
    Endings \== [], !,
    atomic_list_concat(Words, ' ', Name),
    maplist(qualifier_stem(Lang, Endings), Words, Stems),
    atomic_list_concat(Stems, ' ', Norm).
inflected_var_name(Name, Name).

qualifier_stem(Lang, Endings, W, Stem) :-
    le_i18n:class_member(Lang, qualifier, W),
    member(E, Endings),
    atom_concat(Stem0, E, W), Stem0 \== '', !,
    Stem = Stem0.
qualifier_stem(_, _, W, W).

%!  vm_member(+NormName, -Var, +VM) is semidet.
%
%   The variable that NormName names in the variable map. In a language
%   whose nouns add an ending in another case (languages.csv, `noun_endings`:
%   German "der Kunde" and "dem Kunden", "ein Betrag" and "des Betrags"), a
%   name that is not in the map names the variable whose name differs from it
%   only by one of those endings.
vm_member(NormName, Var, VM) :-
    member(NormName-Var0, VM), !, Var = Var0.
vm_member(NormName, Var, VM) :-
    le_i18n:le_active_language(Lang),
    catch(le_i18n:language_param(Lang, noun_endings, Endings), _, fail),
    Endings \== [],
    atom(NormName),
    member(Other-Var0, VM), atom(Other),
    differ_by_ending(NormName, Other, Endings), !,
    Var = Var0.

differ_by_ending(A, B, Endings) :-
    (   atom_concat(B, E, A) ; atom_concat(A, E, B) ),
    memberchk(E, Endings), !.

match_part(punctuation(P, _), P, VM, VM, _, _) :- atom(P), !.
match_part(punct(P, _), P, VM, VM, _, _) :- atom(P), !.
match_part(punct(P), P, VM, VM, _, _) :- atom(P), !.
match_part(word(W, _), W, VM, VM, _, _) :- atom(W), !.
match_part(word(W), W, VM, VM, _, _) :- atom(W), !.
match_part(number(N, _), N, VM, VM, _, _) :- number(N), !.
match_part(number(N), N, VM, VM, _, _) :- number(N), !.
match_part(string(S, _), S, VM, VM, _, _) :- string(S), !.
match_part(string(S), S, VM, VM, _, _) :- string(S), !.
match_part(Part, V, VMIn, VMOut, Templates, AllowVars) :- var(V), !, extract_value(Part, V, VMIn, VMOut, Templates, AllowVars).

check_global_abbreviation(Words, Templates, Var, VMIn, VMOut) :-
    reconstruct_name_acc(Words, Name),
    % Find a template that defines this name as a global (the templates
    % that define any, indexed once per template list)
    global_templates(Templates, GTs),
    GTs \== [],
    member(dict(FunctorArgs, _NTs, _WV, _S, _E, _NIW, Globals, _Opposite, _Prep, _Unknown), GTs),
    member(Name, Globals),
    !,
    % Use the template's identity (e.g., its Functor) to group variables in VM
    FunctorArgs = [Functor | _],
    (   member(global_template(Functor)-Var, VMIn) ->
        VMOut = VMIn
    ;   copy_term(FunctorArgs, [Functor | Args]),
        member(Var, Args),
        Goal =.. [Functor | Args],
        VMOut = [global_template(Functor)-Var, extra_goal(Goal) | VMIn]
    ).

global_templates(Templates, GTs) :-
    (   catch(b_getval(le_global_templates, globals(Cached, G0)), _, fail),
        Cached == Templates
    ->  GTs = G0
    ;   include(has_globals, Templates, GTs),
        b_setval(le_global_templates, globals(Templates, GTs))
    ).

has_globals(dict(_, _, _, _, _, _, Globals, _, _, _)) :- Globals \== [].

%!  check_function_application(+Parts, +Templates, -Value, +VMIn, -VMOut,
%!                              +AllowVars, +Depth) is semidet.
%
%   Parts are a declared function (`the functions are:`, §2.4) written without
%   its last place — `the price of a cup with capacity 200` where a value is
%   expected. Match them against the function's words up to its copula, which
%   binds its other arguments, and give back the variable of the last place as
%   the value, with the goal that computes it as an extra goal. Like a
%   constant's goal (is_global_extra_goal/2), that goal is placed BEFORE the
%   literal using the value, since it is what binds it.
%
%   The same application written twice in one sentence is one goal and one
%   variable: a function may be a relation with several answers, and asking it
%   twice would multiply them.
check_function_application(Parts, Templates, Value, VMIn, VMOut, AllowVars, Depth) :-
    Depth =< 1,
    %  Cheapest test first: this runs for every value of every sentence, and a
    %  program that declares no function must pay almost nothing for it.
    once(( member(D0, Templates), function_dict(D0) )),
    %  Then the words: an application begins (articles aside) with the first
    %  word of its function's phrase. Most values of a sentence begin with no
    %  function's word, and matching them against every template first cost
    %  a third of the load of a twin whose scenarios are 200,000 facts
    %  (OpenFisca's RSA, which declares functions)
    function_lead_words(Templates, Leads),
    (   Leads == any -> true
    ;   parts_lead_word(Parts, W), memberchk(W, Leads)
    ),
    %  A phrase binds tighter than arithmetic: in `the share of the unit *
    %  (the cost of the unit / 12) + 1` the share is of the unit, not of the
    %  whole calculation; `the double of (the fee + 1)` takes a bracketed one.
    %  Tested before any template is matched: the reader of a calculation
    %  asks about every span of it (an income-tax twin's long formulas spent
    %  most of their parse matching spans with operators against functions).
    \+ top_level_operator(Parts, 0),
    %  Not a complete instance of anything: `the price … is 30` is a literal,
    %  not the value of a function.
    \+ match_template(Parts, Templates, VMIn, _, _, AllowVars, Depth),
    function_candidates(Templates, Parts, Cands),
    member(_-Dict, Cands),
    copy_term(Dict, dict(FunctorArgs, _, WV, _, _, _, _, _, _, _)),
    function_prefix(WV, Prefix, ValueVar),
    match_instance_to_template(Parts, Prefix, VMIn, VM1, Templates, AllowVars, Depth),
    Goal =.. FunctorArgs,
    !,
    (   member(function_app(Seen)-SeenVar, VM1), same_application(Seen, Goal)
    ->  Value = SeenVar,
        %  Still waiting to be placed (the same sentence): one goal. Placed
        %  already, with an earlier condition: that condition may be in
        %  another alternative of an `otherwise` or an `or`, or inside a
        %  negation, where its answer does not reach this one, so it is asked
        %  again here, of the same value. In a plain conjunction the second
        %  goal only confirms the value the first one gave.
        (   member(extra_goal(G0), VM1), G0 == Seen
        ->  VMOut = VM1
        ;   VMOut = [extra_goal(Seen) | VM1]
        )
    ;   Value = ValueVar,
        inner_goals_first(VMIn, VM1, Inner, VM2),
        append(Inner, [function_app(Goal)-ValueVar, extra_goal(Goal) | VM2], VMOut)
    ).

%   The functions whose phrase may begin the value Parts: those that begin
%   with its first word (articles aside), and those that begin with a place,
%   in the order of the templates (the first that matches is the reading).
%   Indexed once per template list: an income-tax twin declares 4,600
%   functions, and each operand of its long sums was matched against all of
%   them (most of the 520 s its program took to parse).
%   Keyed by the rarest word of the phrase (all of them must be in the
%   value for the phrase to match, so any one is a sound key): keyed by its
%   first word, 2,000 functions `the amount N of *a person* is *a number*`
%   were each matched against every operand that begins with `amount`, the
%   most of the time a long sum took to read (13 December 2026).
function_candidates(Templates, Parts, Cands) :-
    (   catch(b_getval(le_function_index, fidx(Cached, Assoc0, Any0)), _, fail),
        Cached == Templates
    ->  Assoc = Assoc0, Any = Any0
    ;   findall(I-D-Ws, ( nth1(I, Templates, D), function_dict(D),
                          copy_term(D, dict(_, _, WV, _, _, _, _, _, _, _)),
                          function_prefix(WV, Prefix, _),
                          prefix_words(Prefix, Ws) ), IDWs),
        findall(W, ( member(_-_-Ws, IDWs), sort(Ws, Us), member(W, Us) ), AllWs),
        msort(AllWs, SortedWs), clumped(SortedWs, Counts), list_to_assoc(Counts, CountA),
        findall(K-(I-D), ( member(I-D-Ws, IDWs),
                           (   findall(C-W, ( member(W, Ws), get_assoc(W, CountA, C) ), CWs),
                               keysort(CWs, [_-K0|_]) -> K = K0 ; K = any ) ), LIDs),
        findall(ID, member(any-ID, LIDs), Any),
        exclude([K-_]>>(K == any), LIDs, Keyed),
        keysort(Keyed, Sorted), group_pairs_by_key(Sorted, Groups),
        list_to_assoc(Groups, Assoc),
        b_setval(le_function_index, fidx(Templates, Assoc, Any))
    ),
    findall(W, ( member(P, Parts), extract_simple_word(P, W), atomic(W) ), PWs0),
    sort(PWs0, PWs),
    foldl(word_hits(Assoc), PWs, Any, Cands).

word_hits(Assoc, W, Acc, Out) :-
    ( get_assoc(W, Assoc, L) -> ord_union(Acc, L, Out) ; Out = Acc ).

%   The fixed words of a phrase, without the ignorable ones (articles).
prefix_words(Prefix, Ws) :-
    findall(W, ( member(W, Prefix), atomic(W), \+ ( atom(W), is_ignorable(W) ) ), Ws).

%   The first words of the declared functions' phrases (articles aside),
%   once per template list; `any` when a phrase begins with a place.
function_lead_words(Templates, Leads) :-
    (   catch(b_getval(le_function_leads, leads(Cached, L0)), _, fail),
        Cached == Templates
    ->  Leads = L0
    ;   findall(L, ( member(D, Templates), function_dict(D),
                     copy_term(D, dict(_, _, WV, _, _, _, _, _, _, _)),
                     function_prefix(WV, Prefix, _),
                     lead_of_prefix(Prefix, L) ), Ls),
        (   memberchk(any, Ls) -> Leads = any ; sort(Ls, Leads) ),
        b_setval(le_function_leads, leads(Templates, Leads))
    ).

lead_of_prefix([], any).
lead_of_prefix([T|Ts], L) :-
    (   var(T) -> L = any
    ;   atom(T), is_ignorable(T) -> lead_of_prefix(Ts, L)
    ;   atom(T) -> L = T
    ;   L = any
    ).

%   The first word of a value that is not ignorable; fails where the value
%   begins with something else (a number, a text), which no function's word
%   matches.
parts_lead_word([P|Ps], W) :-
    (   extract_simple_word(P, W0), atom(W0)
    ->  (   is_ignorable(W0), Ps \== [] -> parts_lead_word(Ps, W) ; W = W0 )
    ;   fail
    ).

%!  inner_goals_first(+VMIn, +VM1, -Inner, -VM2) is det.
%
%   A function nested in another — `the double of the employee discount` —
%   is asked first: its value is an input of the outer one. The goals that
%   reading Goal's places added (those in VM1 and not in VMIn)
%   are taken out of VM1 and put back in front of Goal's own, so the
%   collected conditions read inner, then outer. Asked outer first, the outer
%   function ran with an unknown input: `M = N * 2` left `500*2` as the value
%   of a conclusion, and a library function raised an instantiation error.
%   The entries stay among the new ones that lead the list, which is what
%   collect_literal_extra_goals/3 counts on.
inner_goals_first(VMIn, VM1, Inner, VM2) :-
    inner_goal_entries(VM1, VMIn, Inner),
    (   Inner == []
    ->  VM2 = VM1
    ;   exclude_eq(VM1, Inner, VM2)
    ).

%   The extra_goal/1 entries of VM that are new (not in VMIn): all of them
%   came from reading the function's own places, so all of them must be asked
%   before it — including the inner function of an inner function, whose
%   value is not one of Goal's own inputs. Collected without findall/3, which
%   would copy them: they must stay the very entries of the map.
inner_goal_entries([], _, []).
inner_goal_entries([E|Es], VMIn, Inner) :-
    (   E = extra_goal(_),
        \+ memberchk_eq(E, VMIn)
    ->  Inner = [E|Inner1]
    ;   Inner = Inner1
    ),
    inner_goal_entries(Es, VMIn, Inner1).

exclude_eq([], _, []).
exclude_eq([E|Es], Out, Rest) :-
    (   memberchk_eq(E, Out) -> Rest = Rest1 ; Rest = [E|Rest1] ),
    exclude_eq(Es, Out, Rest1).



%   The same application: the same function asked of the same inputs — the
%   same variables, not merely variables in the same places. A variant test
%   (=@=) took `the x of the second point - the x of the point` for one
%   application while both points were still unbound, and the difference
%   was always 0 (an L4 twin).
same_application(Seen, Goal) :-
    Seen =.. [F|SArgs], Goal =.. [F|GArgs],
    append(SIns, [_], SArgs), append(GIns, [_], GArgs),
    maplist(==, SIns, GIns).

%!  function_arithmetic(+Parts, +Templates, -Expr, +VMIn, -VMOut, +AllowVars)
%!      is semidet.
%
%   Parts are arithmetic with a function or a constant as an operand:
%   `the double of the price of a cup with capacity 200 ml + the fee`. Read
%   as the expression, so that the function binds tighter than the operator —
%   double(price) + fee. Tried before check_function_application/7, which
%   would otherwise take everything after `the double of` as the function's
%   argument: double(price + fee). Only when the program declares a function
%   or a constant, an operator is at the top level of Parts (not inside
%   brackets), and the expression did read one: anything else keeps the
%   reading it had.
function_arithmetic(Parts, Templates, Expr, VMIn, VMOut, AllowVars) :-
    once(( member(D0, Templates), ( function_dict(D0) ; has_globals(D0) ) )),
    top_level_operator(Parts, 0),
    parse_expression(Parts, VMIn, VMOut, Templates, Expr, AllowVars),
    \+ number(Expr), \+ var(Expr),
    %  (a function read earlier in the rule is asked again: an extra goal)
    once(( member(E, VMOut), \+ memberchk_eq(E, VMIn),
           ( E = function_app(_)-_ ; E = global_template(_)-_ ; E = extra_goal(_) ) )).

memberchk_eq(X, [Y|Ys]) :- ( X == Y -> true ; memberchk_eq(X, Ys) ).

top_level_operator([P|Ps], D) :-
    (   ( P = punct(Op, _) ; P = punctuation(Op, _) ; P = punct(Op) )
    ->  (   Op == '(' -> D1 is D + 1, top_level_operator(Ps, D1)
        ;   Op == ')' -> D1 is D - 1, top_level_operator(Ps, D1)
        ;   D =:= 0, memberchk(Op, ['+', '-', '*', '/']) -> true
        ;   top_level_operator(Ps, D)
        )
    ;   ( P = word(mod, _) ; P = word(mod) ), D =:= 0 -> true
    ;   top_level_operator(Ps, D)
    ).

%!  as_function_dict(+Dict, -FunctionDict) is det.
%
%   Mark one line of `the functions are:` as a function, having checked that it
%   can be one. A template that is not of the form "... is *a value*" is
%   reported (function_not_is_form) and left unmarked, so the rest of the
%   program still parses and only the functional shorthand is missing.
as_function_dict(Dict0, Dict) :-
    Dict0 = dict(FA, NTs, WV, Start, End, Globals, Opposite, Prep, Unknown),
    FA = [_|Args], length(Args, N),
    (   function_prefix(WV, _, _)
    ->  Dict = dict(FA, NTs, WV, Start, End, [function(N)|Globals], Opposite, Prep, Unknown)
    ;   (   le_kbs:current_compiling_module(M), M \== (-)
        ->  le_i18n:le_msg(function_not_is_form_desc, [], Desc),
            le_i18n:le_msg(function_not_is_form_fix, [], Fix),
            assertz(M:le_issue(error, function_not_is_form, Desc, Fix, Start, End))
        ;   true
        ),
        Dict = Dict0
    ).
as_function_dict(Dict, Dict).

%!  function_prefix(+WordsAndVars, -Prefix, -Value) is semidet.
%
%   A function's words up to its value: WordsAndVars is Prefix, then the copula
%   ("is"), then the one variable the function gives. Prefix is what a use
%   without the last place has to match.
function_prefix(WV, Prefix, Value) :-
    append(Prefix, [Is, Value], WV),
    var(Value),
    nonvar(Is), atom(Is),
    le_i18n:kw_synonym_words(marker_is, [Is]), !.

%!  function_dict(+Dict) is semidet.
%
%   A template declared in `the functions are:` (as_function_dict/2 marks it).
function_dict(dict(_, _, _, _, _, _, Globals, _, _, _)) :-
    is_list(Globals), memberchk(function(_), Globals).

%   "der Zustand von Quirin", "der Kontostand von dem Empfänger": in a
%   language that says a genitive with a preposition as well (languages.csv,
%   `genitive_preposition`: German `von`, and the article `des`), a value
%   that begins with it is the value without it. So one template, "der Zustand *einer Person*", takes
%   "der Zustand der Person" and "der Zustand von Quirin".
extract_value_from_parts([P|Parts], Value, VMIn, VMOut, Templates, NoTransform, AllowVars, Depth) :-
    Parts \== [],
    ( P = word(W, _) ; P = word(W) ), atom(W),
    le_i18n:le_active_language(Lang),
    catch(le_i18n:language_param(Lang, genitive_preposition, Preps), _, fail),
    memberchk(W, Preps),
    %  An article of the genitive is in the list too ("die Bestellung des
    %  Kunz" is about Kunz). It stays where the phrase is a variable of the
    %  rule ("die Bestellung des Kunden", after "ein Kunde").
    \+ (   le_i18n:class_member(definite_article, W),
           maplist(extract_simple_word, [P|Parts], Words),
           allow_var_name(AllowVars, Words, Name),
           definite_is_anaphoric(Words, Name, VMIn)
       ), !,
    extract_value_from_parts(Parts, Value, VMIn, VMOut, Templates, NoTransform, AllowVars, Depth).
%   In a language with `value_contractions` (German), a definite article
%   before a date is not part of the value: "der 09.10.2021 liegt nach …",
%   "ab dem 09.10.2021". The date is the value.
extract_value_from_parts([P, D], Value, VM, VM, _, _, _, _) :-
    ( P = word(W, _) ; P = word(W) ), atom(W),
    ( D = date(Value, _) ; D = date(Value) ), !,
    le_i18n:class_member(definite_article, W),
    le_i18n:le_active_language(Lang),
    catch(le_i18n:language_param(Lang, value_contractions, true), _, fail).
extract_value_from_parts(Parts, Value, VMIn, VMOut, Templates, NoTransform, AllowVars, Depth) :-
    (   Parts = [Part], extract_value(Part, Value, VMIn, VMOut, Templates, AllowVars) -> true
        % A list literal written in a rule body arrives as raw tokens ('[' ...
        % ',' ... ']'), not as the list part a template instance would give;
        % read it as the list it is, not as the atom '[a, b]'.
        ; raw_list_elements(Parts, Elements) ->
          raw_list_values(Elements, Value, VMIn, VMOut, Templates, AllowVars, Depth)
        ; (Parts = [number(N, _)] ; Parts = [number(N)]) -> Value = N, VMOut = VMIn
        ; (Parts = [string(S, _)] ; Parts = [string(S)]) -> Value = S, VMOut = VMIn
        ; (Parts = [date(D, _)] ; Parts = [date(D)]) -> Value = D, VMOut = VMIn
        ; maplist(extract_simple_word, Parts, Words),
          (   % A definite phrase whose variable the rule has already
              % introduced ("A rabbit is happy if the rabbit ...") is that
              % variable, even when a constant has the same name (`the rabbit
              % is jonas`): a constant is weaker than a variable of the rule.
              definite_phrase(Words),
              allow_var_name(AllowVars, Words, Name),
              definite_is_anaphoric(Words, Name, VMIn)
          ->  phrase_read_as_variable_warning(Parts, Words, Name, Templates, VMIn, AllowVars, Depth),
              unify_with_vmap(Name, Value, VMIn, VMOut, true)
          ;   check_global_abbreviation(Words, Templates, Value, VMIn, VMOut) -> true
              ; allow_var_name(AllowVars, Words, Name),
                definite_is_anaphoric(Words, Name, VMIn) ->
                phrase_read_as_variable_warning(Parts, Words, Name, Templates, VMIn, AllowVars, Depth),
                unify_with_vmap(Name, Value, VMIn, VMOut, true)
              % A declared function (`the functions are:`) written without its
              % last place: the value it gives, here. Before transform_instance,
              % which never fails (it falls back to reading the words as a
              % constant), and after the variable branch, so a name a variable
              % already has still wins.
              ; function_arithmetic(Parts, Templates, Value, VMIn, VMOut, AllowVars) -> true
              ; check_function_application(Parts, Templates, Value, VMIn, VMOut, AllowVars, Depth) -> true
              ; NoTransform \== true, transform_instance(Parts, Templates, VMIn, VMOut, Value, AllowVars, Depth) -> true
              ; is_proper_name(Words) -> tokens_to_string(Parts, Value), VMOut = VMIn
              ; \+ definite_hyphenated_name(Words, Parts),
                parse_expression(Parts, VMIn, VMOut, Templates, Value, AllowVars),
                \+ is_hyphenated_id(Value, VMIn) -> true
              ; (AllowVars == false ; AllowVars == indefinite) -> ( Words = [Value] -> true; tokens_to_string(Parts, Value)), VMOut = VMIn
              ; % Fallback: treat as constant if not a variable name
                tokens_to_string(Parts, Value), VMOut = VMIn
          )
    ).

%!  phrase_read_as_variable_warning(+Parts, +Words, +Name, +Templates, +VMIn,
%!                                   +AllowVars, +Depth) is det.
%
%   A phrase that ends in an id is that variable (§6.1): "the count of the
%   list L" is the variable L, described as "count of the list". When the
%   same words are a declared function applied to that id — the count of the
%   list *L* — the author most likely meant the function, and got a variable,
%   with no message: `the count of the list L > 0` compared the list itself,
%   and `X - the quotient of X by Y * 10` subtracted Y (MigrationsRenewalPlan
%   §4, defect 7). Warn, and say how to write either meaning.
phrase_read_as_variable_warning(Parts, Words, Name, Templates, VMIn, AllowVars, Depth) :-
    (   is_id(Name),
        append(TypeWords, [Last], Words), Last == Name,
        length(TypeWords, NT), NT >= 3,
        once(( member(D0, Templates), function_dict(D0) )),
        catch(check_function_application(Parts, Templates, _, VMIn, _, AllowVars, Depth), _, fail),
        le_kbs:current_compiling_module(M), M \== (-),
        parts_range(Parts, Start, End)
    ->  atomic_list_concat(Words, ' ', Phrase),
        le_i18n:le_msg(phrase_read_as_variable_desc, [phrase-Phrase, id-Name], Desc),
        le_i18n:le_msg(phrase_read_as_variable_fix, [id-Name], Fix),
        (   M:le_issue(warning, phrase_read_as_variable, Desc, _, Start, End) -> true
        ;   assertz(M:le_issue(warning, phrase_read_as_variable, Desc, Fix, Start, End))
        )
    ;   true
    ).

parts_range(Parts, Start, End) :-
    Parts = [First|_], last(Parts, Last),
    part_loc(First, loc(Start, _)), part_loc(Last, loc(_, End)),
    integer(Start), integer(End).

part_loc(P, Loc) :- compound(P), functor(P, _, N), N >= 2, arg(N, P, Loc), nonvar(Loc), Loc = loc(_, _).

% raw_list_elements(+Parts, -Elements): Parts are '[' e1 ',' e2 ... ']' as raw
% tokens; Elements the token lists of the elements (nested lists kept whole).
raw_list_elements(Parts, Elements) :-
    Parts = [Open|Rest], raw_punct(Open, '['),
    append(Inner, [Close], Rest), raw_punct(Close, ']'),
    raw_split_commas(Inner, 0, [], Elements0),
    ( Elements0 == [[]] -> Elements = [] ; Elements = Elements0 ),
    \+ memberchk([], Elements).

raw_punct(punctuation(P, _), P).
raw_punct(punct(P, _), P).
raw_punct(punct(P), P).

raw_split_commas([], _, Acc, [E]) :- reverse(Acc, E).
raw_split_commas([T|Ts], Depth, Acc, Es) :-
    (   raw_punct(T, ','), Depth =:= 0
    ->  reverse(Acc, E), Es = [E|Es1], raw_split_commas(Ts, Depth, [], Es1)
    ;   raw_punct(T, '[') -> D1 is Depth + 1, raw_split_commas(Ts, D1, [T|Acc], Es)
    ;   raw_punct(T, ']') -> D1 is Depth - 1, D1 >= 0, raw_split_commas(Ts, D1, [T|Acc], Es)
    ;   raw_split_commas(Ts, Depth, [T|Acc], Es)
    ).

raw_list_values([], [], VM, VM, _, _, _).
raw_list_values([E|Es], [V|Vs], VMIn, VMOut, Templates, AllowVars, Depth) :-
    exclude(is_indent_or_comment, E, E1),
    extract_value_from_parts(E1, V, VMIn, VM1, Templates, true, AllowVars, Depth),
    raw_list_values(Es, Vs, VM1, VMOut, Templates, AllowVars, Depth).

extract_simple_value(word(W, _), W).
extract_simple_value(number(N, _), N).
extract_simple_value(quoteString(S, _), S).
extract_simple_value(doubleQuoteString(S, _), S).
extract_simple_value(string(S, _), S).
extract_simple_value(punctuation(P, _), P).
extract_simple_value(punct(P, _), P).
extract_simple_value(date(D, _), D).
extract_simple_value(word(W), W).
extract_simple_value(number(N), N).
extract_simple_value(string(S), S).
extract_simple_value(punct(P), P).
extract_simple_value(date(D), D).
extract_simple_value(indent(_, _), '').
extract_simple_value(line_comment(_, _), '').
extract_simple_value(multi_comment(_, _), '').
extract_simple_value(list(_, _), '[]').
extract_simple_value(list(_), '[]').
extract_simple_value(expr(_), '()').
extract_simple_value(var(Words, _), Atom) :- !, atomic_list_concat(Words, ' ', Atom).
extract_simple_value(var(Words), Atom) :- atomic_list_concat(Words, ' ', Atom).

extract_simple_word(Part, Word) :-
    extract_simple_value(Part, Val),
    ( compound(Val), Val = date(Y, M, D) -> format(atom(Word), '~w-~w-~w', [Y, M, D]); Word = Val).

extract_name_type(Words, Name, Type) :-
    ( Words = [Art | Rest], Rest \== [], is_article(Art) -> extract_name_type_no_art(Rest, Name, Type); extract_name_type_no_art(Words, Name, Type)).

extract_name_type_no_art(Words, Name, Type) :-
    (   Words = [W] -> Name = W, Type = W
        ; last(Words, Last),
          (   is_id(Last) ->  
                  append(TypeWords, [Last], Words),
                  ( TypeWords = [] -> Type = Last; reconstruct_name_acc(TypeWords, Type)),
                  Name = Last
              ; reconstruct_name_acc(Words, Name),
                Type = Name
          )
    ).

%!  head_noun_type(+Phrase, -HeadType) is det.
%
%   Derives the *type* of a variable phrase by dropping (a) a leading determiner,
%   (b) a trailing all-caps identifier — the "a person X" naming convention — and
%   (c) any leading qualifier words (ordinals, "other", "another", ...). So both
%   "first person" and "person X" yield the type "person", while a genuine
%   multi-word type such as "bodily injury" is left intact. A variable's stored
%   descriptive phrase ("first person") is kept as its name elsewhere — this only
%   derives the type used for type checking and ontology registration.
head_noun_type(Phrase, HeadType) :-
    ( atom(Phrase) -> true ; string(Phrase) ),
    atomic_list_concat(Words0, ' ', Phrase),
    exclude(==(''), Words0, Words1),
    ( Words1 = [Art|AfterArt], is_article(Art) -> WordsA = AfterArt ; WordsA = Words1 ),
    ( append(WordsNoId, [Last], WordsA), WordsNoId \== [], is_id(Last) -> WordsB = WordsNoId ; WordsB = WordsA ),
    strip_leading_qualifiers(WordsB, WordsHead),
    atomic_list_concat(WordsHead, ' ', HeadType).

% Strip leading qualifier words, always leaving at least the final (head) word.
strip_leading_qualifiers([W|Rest], Head) :-
    Rest \== [], is_var_qualifier(W), !,
    strip_leading_qualifiers(Rest, Head).
strip_leading_qualifiers(Words, Words).

%!  is_var_qualifier(?Word) is semidet.
%
%   Words that may precede a noun to distinguish several variables of the same
%   type (e.g. "a first person" vs "a second person") without forming part of
%   the type itself.
is_var_qualifier(W) :- le_i18n:class_member(qualifier, W).

extract_value(var(Words, _), Val, VMIn, VMOut, Templates, AllowVars) :- !,
    extract_value(var(Words), Val, VMIn, VMOut, Templates, AllowVars).
extract_value(var(Words), Val, VMIn, VMOut, _Templates, AllowVars) :-
    !, extract_var_info_from_words(Words, Name, _Type),
    ( AllowVars == true -> unify_with_vmap(Name, Val, VMIn, VMOut, true); Val = Name, VMOut = VMIn).
extract_value(word(W, _), Val, VMIn, VMOut, _Templates, AllowVars) :-
    ( le_kbs:do_log -> print_message(informational,'Extract value word: ~w (AllowVars: ~w)~n' - [W, AllowVars]); true),
    ( (AllowVars == false ; AllowVars == indefinite) -> Val = W, VMOut = VMIn;
      (extract_var_name([W], Name) -> unify_with_vmap(Name, Val, VMIn, VMOut, true) ; unify_with_vmap(W, Val, VMIn, VMOut, false))
    ).
extract_value(number(N, _), N, VM, VM, _, _).
extract_value(date(D, _), D, VM, VM, _, _).
extract_value(quoteString(S, _), S, VM, VM, _, _).
extract_value(doubleQuoteString(S, _), S, VM, VM, _, _).
extract_value(punctuation(P, _), P, VM, VM, _, _).
extract_value(punct(P, _), P, VM, VM, _, _).
extract_value(word(W), Val, VMIn, VMOut, _Templates, AllowVars) :-
    ( (AllowVars == false ; AllowVars == indefinite) -> Val = W, VMOut = VMIn;
      (extract_var_name([W], Name) -> unify_with_vmap(Name, Val, VMIn, VMOut, true) ; unify_with_vmap(W, Val, VMIn, VMOut, false))
    ).
extract_value(number(N), N, VM, VM, _, _).
extract_value(date(D), D, VM, VM, _, _).
extract_value(string(S), S, VM, VM, _, _).
extract_value(punct(P), P, VM, VM, _, _).
extract_value(list(L, _), TransformedL, VMIn, VMOut, Templates, AllowVars) :- !,
    transform_list(L, Templates, VMIn, VMOut, TransformedL, AllowVars).
extract_value(list(L), TransformedL, VMIn, VMOut, Templates, AllowVars) :-
    transform_list(L, Templates, VMIn, VMOut, TransformedL, AllowVars).
extract_value(expr(E), TransformedE, VMIn, VMOut, Templates, AllowVars) :-
    transform_instance(E, Templates, VMIn, VMOut, TransformedE, AllowVars).

transform_list([], _, VM, VM, [], _).
transform_list([I|Is], Templates, VMIn, VMOut, [T|Ts], AllowVars) :-
    transform_instance(I, Templates, VMIn, VM1, T, AllowVars),
    transform_list(Is, Templates, VM1, VMOut, Ts, AllowVars).

transform_instance(Instance, Templates, VMIn, VMOut, Transformed) :-
    transform_instance(Instance, Templates, VMIn, VMOut, Transformed, true).

transform_instance(Instance, Templates, VMIn, VMOut, Transformed, AllowVars) :-
    transform_instance(Instance, Templates, VMIn, VMOut, Transformed, AllowVars, 0).

transform_instance(Instance, Templates, VMIn, VMOut, Transformed, AllowVars, Depth) :-
    ( Depth > 1 -> fail; true),
    ( le_kbs:do_log -> maplist(extract_simple_word, Instance, Words), print_message(informational,'Transform instance (depth ~w): ~w~n' - [Depth, Words]); true),
    D1 is Depth + 1,
    (   match_template(Instance, Templates, VMIn, VMOut, Transformed, AllowVars, D1) -> true
    ;   %  a sentence inside a sentence, with its verb at another place
        %  (German: "… erklärt, dass die Person der Vater von der anderen
        %  Person ist"): see verb_moved_tokens/3
        %  A declared template first; the generic "X ist Y" only when no
        %  place of the verb gives one, with the places tried from the back.
        verb_moved_tokens(front, Instance, Moved),
        match_template(Moved, Templates, VMIn, VMOut, Transformed, AllowVars, D1),
        Transformed \= le_is(_, _) -> true
    ;   verb_moved_tokens(back, Instance, Moved),
        match_template(Moved, Templates, VMIn, VMOut, Transformed, AllowVars, D1) -> true
    ;   extract_value_from_parts(Instance, Transformed, VMIn, VMOut, Templates, true, AllowVars, D1)
    ).

match_template(Instance, Templates, VMIn, VMOut, Literal, AllowVars, Depth) :-
    maplist(extract_simple_word, Instance, Words),
    candidate_template(Templates, Words, dict(FunctorArgs, _NTs, WordsAndVars, _Start, _End, NIW, _Globals, _Opposite, _Prep, _Unknown)),
    copy_term(dict(FunctorArgs, WordsAndVars, NIW), dict(FunctorArgsCopy, WordsAndVarsCopy, NIWCopy)),
    contains_subsequence(NIWCopy, Words),
    match_instance_to_template(Instance, WordsAndVarsCopy, VMIn, VMOut, Templates, AllowVars, Depth),
    Literal =.. FunctorArgsCopy.

%!  candidate_template(+Templates, +Words, -Dict) is nondet.
%
%   Enumerates the templates whose fixed words all occur (in order) in Words —
%   META templates first, then the rest, each group in the usual specificity
%   order. A meta template's 'that'/'says'-marked slot is, by the LE convention,
%   the LAST slot and swallows the remainder of the sentence, so when such a
%   template matches it must be tried as the OUTER literal. Trying a wordier
%   template first would let it absorb the meta phrase into an ordinary slot —
%   e.g. "a third person says that the person is the father of the other person"
%   used to parse as is_the_father_of(says_that(C, 'the person'), B) instead of
%   says_that(C, is_the_father_of(A, B)). Non-meta candidates still follow on
%   backtracking, so nothing that parsed before becomes unparseable.
candidate_template(Templates, Words, Dict) :-
    % Fetch the active language's meta-marker word list ONCE per call: this
    % predicate scans every template, and a per-word lexicon lookup here is a
    % measurable parse-time regression on large programs.
    le_i18n:class_word_list(meta_marker, Ms),
    template_partition(Templates, Ms, Metas, _Rest, Index),
    (   outer_first(Metas, Words, Ordered), member(Dict, Ordered)
    ;   indexed_candidates(Index, Words, Dicts),
        member(Dict, Dicts),
        Dict = dict(_FA, _NTs, _WV, _Start, _End, NIW, _Globals, _Opposite, _Prep, _Unknown),
        contains_subsequence(NIW, Words)
    ).

%   indexed_candidates(+Index, +Words, -Dicts): the templates (of Rest, in
%   their order) whose first non-ignorable word is one of Words, and those
%   without one: contains_subsequence/2 needs that word, so the others
%   cannot match. A program with a thousand templates (a translated
%   regulation) otherwise tries every one of them for every condition.
indexed_candidates(Index, Words, Dicts) :-
    \+ ( member(W, Words), \+ atomic(W) ), !,
    sort(Words, Ws),
    foldl(index_hits(Index), ['$any'|Ws], [], Hits0),
    keysort(Hits0, Hits),
    pairs_values(Hits, Dicts).

indexed_candidates(Index, _, Dicts) :-      % a word that is not a word: all of them
    assoc_to_values(Index, Ls), append(Ls, Hits0), keysort(Hits0, Hits), pairs_values(Hits, Dicts).

index_hits(Index, W, Acc, Out) :-
    (   atomic(W), get_assoc(W, Index, L) -> append(L, Acc, Out) ; Out = Acc ).

%   Each template is keyed by the rarest of its words among the templates
%   (any of them is a word contains_subsequence/2 needs): keyed by its first
%   word, 2,000 functions `the amount N of *a person* is ...` were all tried
%   for every operand that says `amount` (13 December 2026).
template_index(Rest, Index) :-
    findall(W, ( member(D, Rest), key_words(D, KWs), sort(KWs, Us), member(W, Us) ), AllWs),
    msort(AllWs, Sorted0), clumped_pairs(Sorted0, Counts),
    list_to_assoc(Counts, CountA),
    findall(K-(I-D),
            ( nth1(I, Rest, D), key_words(D, KWs),
              ( rarest_word(KWs, CountA, W) -> K = W ; K = '$any' ) ),
            Ps0),
    keysort(Ps0, Ps),
    group_pairs_by_key(Ps, Groups),
    list_to_assoc(Groups, Index).

clumped_pairs(Sorted, Pairs) :- clumped(Sorted, Pairs).

%   The words a sentence must have for the template to match it: its
%   non-ignorable words and the numbers its words hold (`the amount 17 of`).
key_words(dict(_, _, WV, _, _, NIW, _, _, _, _), KWs) :-
    is_list(NIW),
    findall(N, ( is_list(WV), member(N, WV), number(N) ), Ns),
    append(NIW, Ns, KWs).

rarest_word(NIW, CountA, W) :-
    findall(C-W0, ( member(W0, NIW), atomic(W0), get_assoc(W0, CountA, C) ), CWs),
    CWs \== [],
    keysort(CWs, [_-W|_]).

%!  outer_first(+Metas, +Words, -Ordered) is det.
%
%   The meta templates whose words occur in Words, the one whose first word
%   comes EARLIEST in the sentence first. When meta templates nest — "the
%   lender notifies the borrower on a date that the borrower fails to fulfil an
%   obligation that a requirement" — every word of the outer template comes
%   before the embedded sentence, since its marked slot is its last and takes
%   the rest; so the template that starts first is the outer one. Tried in the
%   templates' own order instead, `fails_to_fulfil_that` came before
%   `notifies_on_that` and its first, ordinary slot swallowed "the lender
%   notifies the borrower on a date that the borrower". Ties keep the
%   templates' order (keysort is stable).
outer_first(Metas, Words, Ordered) :-
    findall(Pos-Dict,
            ( member(Dict, Metas),
              Dict = dict(_FA, _NTs, _WV, _Start, _End, NIW, _Globals, _Opposite, _Prep, _Unknown),
              contains_subsequence(NIW, Words),
              ( NIW = [W1|_], nth0(Pos0, Words, W1) -> Pos = Pos0 ; Pos = 0 ) ),
            Pairs),
    keysort(Pairs, Sorted),
    pairs_values(Sorted, Ordered).

%!  template_partition(+Templates, +MetaMarkers, -Metas, -Rest) is det.
%
%   The meta templates and the others — computed ONCE per template list rather
%   than once per sentence parsed.
%
%   The split itself is cheap; doing it per sentence is not. The meta test walks
%   a template's whole word list, and the two branches this replaces ran it over
%   every template twice: on a 386-template program with no meta template at all
%   that was 3.5 million failing scans, a third of the parse time, for a
%   partition that never changes while a section is being parsed.
%
%   The cache is the identity of the list: `prepare_templates/2` builds it once
%   per section and the same term is then handed to every sentence, so `==`
%   settles it by pointer in the hit case and a miss merely recomputes. It lives
%   in a backtrackable global (per-thread, so the server's sessions cannot see
%   each other's, and a value restored by backtracking is still a correct
%   partition of whatever list it was computed from).
template_partition(Templates, Ms, Metas, Rest) :-
    template_partition(Templates, Ms, Metas, Rest, _).

template_partition(Templates, Ms, Metas, Rest, Index) :-
    (   catch(b_getval(le_template_partition, part(Cached, M0, R0, I0)), _, fail),
        %  (the very list most often: same_term/2 says so at once, where
        %  ==/2 compares the two lists, template by template, every time)
        ( same_term(Cached, Templates) -> true ; Cached == Templates )
    ->  Metas = M0, Rest = R0, Index = I0
    ;   partition(meta_candidate(Ms), Templates, Metas, Rest),
        template_index(Rest, Index),
        b_setval(le_template_partition, part(Templates, Metas, Rest, Index))
    ).

% A template that gets META parse priority: not a built-in, and its word list
% has a marked slot.
meta_candidate(Ms, dict(FA, _, WV, _, _, _, _, _, _, _)) :-
    \+ system_template_fa(FA),
    meta_template_wv(WV, Ms).

% A built-in (le_-prefixed) template. System templates never get META parse
% priority: in Romance languages the meta marker 'que' also occurs in ordinary
% comparison phrasings, and giving built-ins meta priority would reorder the
% whole template list (O-14 guard; a no-op for English, whose system templates
% contain no meta markers).
system_template_fa([F|_]) :-
    atom(F),
    sub_atom(F, 0, 3, _, le_).

%!  meta_template_wv(+WV) is semidet.
%
%   The template's word list has a META slot: a variable immediately preceded by
%   a meta marker word (a word of the meta_marker lexicon class, see
%   is_meta_prev/1).
meta_template_wv(WV) :-
    le_i18n:class_word_list(meta_marker, Ms),
    meta_template_wv(WV, Ms).

meta_template_wv([W, V|_], Ms) :-
    atom(W), memberchk(W, Ms), var(V), !.
meta_template_wv([_|T], Ms) :-
    meta_template_wv(T, Ms).

match_instance_to_template(Instance, WordsAndVars, VMIn, VMOut, Templates, AllowVars) :-
    match_instance_to_template(Instance, WordsAndVars, VMIn, VMOut, Templates, AllowVars, 0).

match_instance_to_template(Instance, WordsAndVars, VMIn, VMOut, Templates, AllowVars, Depth) :-
    match_instance_to_template_acc(Instance, WordsAndVars, VMIn, VMOut, Templates, AllowVars, Depth, none).

% The last argument (Prev) is the most recently consumed template *constant*. It
% lets us recognise a meta-variable: per the LE convention a meta-variable (an
% embedded eventuality, e.g. the "*an eventuality*" in "it is prohibited that
% *an eventuality*") is always the last template slot and is immediately preceded
% by the word "that" (or "says"). Such a slot must be parsed as an embedded
% literal rather than captured wholesale as a single variable name.
match_instance_to_template_acc([], [], VM, VM, _, _, _, _).
match_instance_to_template_acc(Instance, [T|Ts], VMIn, VMOut, Templates, AllowVars, Depth, _Prev) :-
    \+ var(T), is_ignorable(T), !,
    ( Instance = [I|Is], extract_simple_word(I, W), W == T ->
        match_instance_to_template_acc(Is, Ts, VMIn, VMOut, Templates, AllowVars, Depth, T)
        ; match_instance_to_template_acc(Instance, Ts, VMIn, VMOut, Templates, AllowVars, Depth, T)
        ).
match_instance_to_template_acc([I|Is], [T|Ts], VMIn, VMOut, Templates, AllowVars, Depth, Prev) :-
    \+ var(T), extract_simple_word(I, W), is_ignorable(W), W \== T, !,
    match_instance_to_template_acc(Is, [T|Ts], VMIn, VMOut, Templates, AllowVars, Depth, Prev).
match_instance_to_template_acc(Instance, [T|Ts], VMIn, VMOut, Templates, AllowVars, Depth, Prev) :-
    (   \+ var(T) ->
        Instance = [I|Is],
        match_part(I, T, VMIn, VM1, Templates, AllowVars),
        match_instance_to_template_acc(Is, Ts, VM1, VMOut, Templates, AllowVars, Depth, T)
        ;
        % T is a variable (from the template dict). A meta-variable (preceded by
        % "that"/"says") is parsed as an embedded literal; an ordinary variable
        % captures its token span as a value/name.
        ( is_meta_prev(Prev) -> Meta = true ; Meta = false ),
        % Lookahead to avoid over-consuming
        (   Ts = [NextT|RestTs], \+ var(NextT) ->
                % Optimization: find a split that matches the next constant part
                % and satisfies the variable extraction.
                (
                    append(VarTokens, [NextI|Rest], Instance),
                    VarTokens \== [],
                    match_part(NextI, NextT, VMIn, VM1, Templates, AllowVars),
                    extract_template_var(VarTokens, T, VM1, VM2, Templates, AllowVars, Depth, Meta),
                    match_instance_to_template_acc(Rest, RestTs, VM2, VMOut, Templates, AllowVars, Depth, NextT)
                )
            ; Ts = [] ->
                VarTokens = Instance,
                VarTokens \== [],
                extract_template_var(VarTokens, T, VMIn, VMOut, Templates, AllowVars, Depth, Meta)
            ; % Next part is also a variable, must try all splits
              (
                append(VarTokens, Rest, Instance),
                VarTokens \== [],
                extract_template_var(VarTokens, T, VMIn, VM1, Templates, AllowVars, Depth, Meta),
                match_instance_to_template_acc(Rest, Ts, VM1, VMOut, Templates, AllowVars, Depth, none)
              )
        )
    ).

%!  is_meta_prev(+Prev) is semidet.
%
%   True when the template constant just consumed marks the following variable as
%   a meta-variable (an embedded eventuality/clause).
is_meta_prev(W) :- le_i18n:class_member(meta_marker, W).

%!  extract_template_var(+Parts, -Value, +VMIn, -VMOut, +Templates, +AllowVars, +Depth, +Meta) is semidet.
%
%   Extract the value for a template variable slot. For a meta-variable
%   (Meta == true) the token span is parsed as an embedded literal first, so e.g.
%   "a creature attends a tea party" becomes attends(Creature, TeaParty) instead
%   of being captured as a single variable named "creature attends a tea party".
%   It falls back to ordinary value extraction when no embedded template matches.
extract_template_var(Parts, Value, VMIn, VMOut, Templates, AllowVars, Depth, true) :-
    transform_instance(Parts, Templates, VMIn, VMOut, Value, AllowVars, Depth), !.
extract_template_var(Parts, Value, VMIn, VMOut, Templates, AllowVars, Depth, _Meta) :-
    extract_value_from_parts(Parts, Value, VMIn, VMOut, Templates, false, AllowVars, Depth).

%!  prepare_templates(+DictsIn:list, -DictsOut:list) is det.
%
%   Prepares a list of template dictionaries for use in parsing.
%   Adds non-ignorable words and sorts them by specificity.
prepare_templates(DictsIn, DictsOut) :-
    sort(DictsIn, UniqueDicts),
    maplist(add_non_ignorable, UniqueDicts, AllDictsWithWords),
    sort_templates(AllDictsWithWords, DictsOut).

% Semantics: Second Pass
second_pass(Sections, NewSections, M) :-
    nb_setval(le_chains_written, false),       % chain_clauses/2: once a pass
    retractall(is_a_type(_)),
    retractall(is_a_taxonomy_edge(_, _, _)),
    ( le_kbs:do_log -> length(Sections, L), print_message(informational,'Second pass: ~w sections~n' - [L]); true),
    % Collect all templates from all sections first
    findall(Dict, (member(S, Sections), get_dicts(S, Dicts), member(Dict, Dicts)), UserDicts),
    findall(SystemDict, le_system_template(SystemDict), SystemDicts),
    append(UserDicts, SystemDicts, AllDicts),
    prepare_templates(AllDicts, SortedDicts),
    %  The extensions remember whether a list of templates has a
    %  prepositional one, a backtrackable note: asked here, outside the
    %  literals' alternatives, it stays for every condition the pass reads,
    %  instead of a pass over every template at each (40% of the parse of
    %  an 85,000-line program).
    (   current_predicate(le_extensions:prepositional_answer/2)
    ->  ignore(le_extensions:prepositional_answer(SortedDicts, _))
    ;   true
    ),
    %  Likewise the templates that define global names: a condition that
    %  names none failed, and undid the note with it (check_global_abbreviation/5).
    global_templates(SortedDicts, _),
    %  And the main template of each predicate (primary_template_wv/4).
    primary_template_index(SortedDicts),
    % Collect types from templates
    forall(member(dict(_, NTs, _, _, _, _, _, _, _, _), SortedDicts),
           forall(member(_-Type, NTs),
                  ( atom(Type) ->
                        assert_is_a_type(Type),
                        % Also register the head-noun type, so that a qualified
                        % variable like "a first person" contributes the type
                        % "person" to the ontology.
                        ( head_noun_type(Type, HeadType), HeadType \== Type -> assert_is_a_type(HeadType) ; true )
                  ; true ))),
    % Collect types from ontology
    forall(member(S, Sections), collect_types_in_section(S, SortedDicts)),
    record_lps_section_roles(Sections),
    maplist(second_pass_section(SortedDicts, M), Sections, NewSections).

%!  lps_section_role(?Functor/Arity, ?Role) is nondet.
%
%   The LPS role a template was declared with (fluent, event, action,
%   prolog_event), known from the declaration sections while the second pass
%   runs — before le_kbs asserts le_lps_role/2. A timed fact needs it: `bob
%   pays 5 at 3` is an observation when paying is an event, a timed fact when
%   it is a fluent (le_lps.pl).
:- thread_local lps_section_role/2.

record_lps_section_roles(Sections) :-
    retractall(lps_section_role(_, _)),
    forall(( member(S, Sections), S =.. [Kind, Ds],
             memberchk(Kind-Role, [fluents-fluent, events-event, actions-action,
                                   prolog_events-prolog_event]),
             member(D, Ds), D =.. [dict, [F|Args]|_], length(Args, N) ),
           assertz(lps_section_role(F/N, Role))).

collect_types_in_section(ontology(Content, _, _), Templates) :-
    forall(member(Item, Content), collect_types_in_item(Item, Templates)).
collect_types_in_section(_, _).

collect_types_in_item(fact(Head, _, _), Templates) :-
    (   parse_literal(Head, Templates, [], _, Literal, _, false), Literal = is_a(_, _) ->
        match_is_a(Head, _, _, TypeAtom, SuperTypeAtom, [], _, false),
        assert_is_a_type(TypeAtom), assert_is_a_type(SuperTypeAtom)
    ; true).
collect_types_in_item(rule(Head, BodyTokens, Indent, _, _), Templates) :-
    (   parse_literal(Head, Templates, [], VM1, Literal, _, true), Literal = is_a(_, _) ->
        match_is_a(Head, _, _, TypeAtom, SuperTypeAtom, [], _, true),
        assert_is_a_type(TypeAtom), assert_is_a_type(SuperTypeAtom)
    ; true),
    % Also collect from body
    ( parse_body(BodyTokens, Indent, Templates, VM1, _, Body) -> collect_types_from_body(Body); true).

collect_types_from_body(and(A, B)) :- !, collect_types_from_body(A), collect_types_from_body(B).
collect_types_from_body(or(A, B)) :- !, collect_types_from_body(A), collect_types_from_body(B).
collect_types_from_body(not(A)) :- !, collect_types_from_body(A).
collect_types_from_body(is_a(_, Type)) :- !, assert_is_a_type(Type).
collect_types_from_body(_).

assert_is_a_type(T) :-
    (   atom(T), \+ is_id(T), \+ is_article(T), \+ is_reserved(T) ->
        (is_a_type(T) -> true; assertz(is_a_type(T)))
    ;   true
    ).


add_non_ignorable(dict(FA, NT, WV, Start, End, Globals, Opposite, Prep, Unknown), dict(FA, NT, WV, Start, End, NIW, Globals, Opposite, Prep, Unknown)) :- !,
    findall(W, (member(W, WV), atom(W), \+ is_reserved(W), \+ is_ignorable(W)), NIW).
add_non_ignorable(dict(FA, NT, WV, Start, End, Globals, Opposite, Prep), dict(FA, NT, WV, Start, End, NIW, Globals, Opposite, Prep, _)) :- !,
    findall(W, (member(W, WV), atom(W), \+ is_reserved(W), \+ is_ignorable(W)), NIW).
% Stored le_dict templates (see assert_dict_with_source/2 in le_kbs) keep the
% layout dict(FA, NT, WV, Globals, Opposite, Prep, Unknown) — Start/End are
% dropped on assertion. Preserve Prep and Unknown here; mapping them as if they
% were (Start,End,Globals,Opposite) silently loses the prepositional marker and
% breaks prepositional chaining for post-load queries.
add_non_ignorable(dict(FA, NT, WV, Globals, Opposite, Prep, Unknown), dict(FA, NT, WV, 0, 0, NIW, Globals, Opposite, Prep, Unknown)) :- !,
    findall(W, (member(W, WV), atom(W), \+ is_reserved(W), \+ is_ignorable(W)), NIW).
add_non_ignorable(dict(FA, NT, WV, Start, End, Globals), dict(FA, NT, WV, Start, End, NIW, Globals, _, _, _)) :- !,
    findall(W, (member(W, WV), atom(W), \+ is_reserved(W), \+ is_ignorable(W)), NIW).
add_non_ignorable(dict(FA, NT, WV, Globals), dict(FA, NT, WV, 0, 0, NIW, Globals, _, _, _)) :- !,
    findall(W, (member(W, WV), atom(W), \+ is_reserved(W), \+ is_ignorable(W)), NIW).
add_non_ignorable(dict(FA, NT, WV, Start, End), dict(FA, NT, WV, Start, End, NIW, [], _, _, _)) :- !,
    findall(W, (member(W, WV), atom(W), \+ is_reserved(W), \+ is_ignorable(W)), NIW).
add_non_ignorable(dict(FA, NT, WV), dict(FA, NT, WV, 0, 0, NIW, [], _, _, _)) :-
    findall(W, (member(W, WV), atom(W), \+ is_reserved(W), \+ is_ignorable(W)), NIW).


sort_templates(Dicts, Sorted) :-
    partition(is_meta_template, Dicts, Meta, Regular),
    map_list_to_pairs(template_priority, Regular, Pairs),
    keysort(Pairs, SortedPairs),
    reverse(SortedPairs, RevSortedPairs),
    pairs_values(RevSortedPairs, SortedRegular),
    append(Meta, SortedRegular, Sorted).

template_priority(dict(FA, _, WordsAndVars, _, _, _, _, _, _, _), Priority-Score) :-
    findall(1, (member(W, WordsAndVars), atom(W)), Words),
    length(Words, Score),
    ( FA = [le_is|_] -> Priority = -2
    ; FA = [le_is_in|_] -> Priority = -1
    ; FA = [Functor|_], sub_atom(Functor, 0, 3, _, le_) -> Priority = -1
    ; Priority = 0
    ).


is_meta_template(dict(FA, _, WordsAndVars, _, _, _, _, _, _)) :-
    \+ system_template_fa(FA),
    member(W, WordsAndVars),
    atom(W),
    is_meta_prev(W).

get_dicts(predicates(Ds), Ds).
get_dicts(templates(Ds), Ds).
get_dicts(functions(Ds), Ds).
get_dicts(fluents(Ds), Ds).
get_dicts(events(Ds), Ds).
get_dicts(actions(Ds), Ds).
get_dicts(prolog_events(Ds), Ds).
get_dicts(constants(Ds, _, _, _), Ds).
get_dicts(meta(_), []).       % meta carries the target atom, not user dicts
get_dicts(_, []).

second_pass_section(Templates, M, kb(Name, Content, Start, End), kb(Name, NewContent, Start, End)) :-
    second_pass_content(Content, Templates, NewContent0, M),
    ( nonvar(M), M \== (-) -> chain_clauses(M, Chains) ; Chains = [] ),
    append(NewContent0, Chains, NewContent).
second_pass_section(Templates, M, constants(Dicts, Facts, Start, End), constants(Dicts, NewFacts, Start, End)) :-
    second_pass_content(Facts, Templates, NewFacts, M).
second_pass_section(_, _, unknown_section(Tokens, Start, End), unknown_section(Tokens, Start, End)).
% Section markers are only meaningful in knowledge base sections; strip any that
% appear in ontology/scenario/query content (they share kb_content with the KB).
second_pass_section(Templates, M, ontology(Content, Start, End), ontology(NewContent, Start, End)) :-
    exclude(is_section_marker, Content, Content1),
    maplist(second_pass_ontology_item_with_module(Templates, M), Content1, NewContent).
second_pass_section(Templates, M, scenario(Name, Content, Start, End), scenario(Name, NewContent, Start, End)) :-
    exclude(is_section_marker, Content, Content0),
    (   select(scenario_provenance(ProvTokens, PS, PE), Content0, Content1)
    ->  le_provenance:scenario_default_provenance(M, Name, ProvTokens, PS, PE, Default)
    ;   Content1 = Content0, Default = none
    ),
    with_scenario_scope(Name,
        le_provenance:with_default_provenance(Default,
            maplist(le_grammar:second_pass_scenario_item_with_module(Templates, M), Content1, NewContent))).
second_pass_section(Templates, M, query(Name, Content, Start, End), query(Name, NewContent, Start, End)) :-
    exclude(is_section_marker, Content, Content1),
    maplist(second_pass_query_item_with_module(Templates, M), Content1, NewContent).
% A decision table written as a section of its own: a GLOBAL table.
second_pass_section(Templates, M, Table, Done) :-
    is_table_item(Table), !,
    compile_table_item(Templates, M, global, Table, Done).
second_pass_section(_Templates, M, view(Name, Rows, Start, End), view_done(Name, Start, End)) :-
    !,
    le_views:record_view_source(M, Name, Rows, Start, End).
second_pass_section(_Templates, M, service_cells(Name, Rows, Start, End), service_cells_done(Name, Start, End)) :-
    !,
    le_sheet_cells:record_cells_source(M, Name, Rows, Start, End).
second_pass_section(_, _, S, S). % Keep other sections as is

%!  compile_table_item(+Templates, +M, +Scope, +Table, -Done) is det.
%
%   A decision table, wherever it is written: a section of its own, an item of
%   a knowledge base (Scope global) or an item of a scenario (Scope
%   scenario(Name) — a table that holds only while that scenario is the case,
%   docs/user/reference/language.md §17.3). It is interpreted by le_tables.pl
%   against the templates, which records le_table/6 and le_table_row/6 under
%   the table's KEY (le_tables:table_key/3); le_kbs then asserts the clause
%   that binds the table's template (process_section_acc(table_done(...))).
compile_table_item(Templates, M, Scope, table_prov(Table, ProvTokens), Done) :-
    !,
    compile_table_item(Templates, M, Scope, Table, Done),
    Table = table(Name, _, _, _, _, Start, End),
    le_tables:table_key(Scope, Name, Key),
    le_tables:table_clause_id(Key, ID),             % the id of the table's clause
    le_provenance:record_rule_provenance(M, ID, ProvTokens, Start, End),
    le_provenance:record_table_row_provenance(M, Key).
compile_table_item(Templates, M, Scope, table(Name, Policy, Source0, Header, Rows, Start, End),
                   table_done(Key, Start, End)) :-
    le_tables:table_key(Scope, Name, Key),
    (   Source0 = file(File0)
    ->  table_file(File0, M, Source, Start, End)
    ;   Source = inline
    ),
    (   Source == missing
    ->  true
    ;   le_tables:compile_table(M, Templates, Key, Policy, Source, Header, Rows, Start, End),
        le_provenance:record_table_row_provenance(M, Key)
    ).

is_table_item(table(_, _, _, _, _, _, _)).
is_table_item(table_prov(_, _)).

%!  with_scenario_scope(+Name, :Goal) is semidet.
%
%   Runs Goal with the scope a table written among the scenario's facts is
%   compiled under (current_table_scope/1).
:- meta_predicate with_scenario_scope(+, 0).

with_scenario_scope(Name, Goal) :-
    (   nb_current(le_table_scope, Old) -> true ; Old = global ),
    setup_call_cleanup(nb_setval(le_table_scope, scenario(Name)),
                       Goal,
                       nb_setval(le_table_scope, Old)).

current_table_scope(Scope) :-
    ( nb_current(le_table_scope, S) -> Scope = S ; Scope = global ).

% Resolve a loaded table's file against the including program's directory,
% under the same local-path restriction as included resources.
table_file(File0, M, Source, Start, End) :-
    le_kbs:current_include_base(Base),
    (   le_kbs:is_url(Base) -> working_directory(Dir, Dir) ; Dir = Base ),
    absolute_file_name(File0, Abs, [relative_to(Dir)]),
    (   le_kbs:local_resource_allowed(Abs, Base)
    ->  Source = file(Abs)
    ;   Source = missing,
        (   nonvar(M), M \== (-)
        ->  le_i18n:le_msg(table_csv_missing_desc, [name-File0, file-File0], Desc),
            le_i18n:le_msg(table_csv_missing_fix, [name-File0, file-File0], Fix),
            assertz(M:le_issue(error, table_csv_missing, Desc, Fix, Start, End))
        ;   true
        )
    ).

is_section_marker(section_marker(_, _, _)).

second_pass_ontology_item_with_module(Templates, M, Item, NewItem) :-
    is_table_item(Item), !,
    compile_table_item(Templates, M, global, Item, NewItem).
second_pass_ontology_item_with_module(Templates, M, Item, NewItem) :-
    second_pass_ontology_item(Templates, Item, NewItem, M),
    check_stray_asterisks(Item, NewItem, M).

% A decision table written among a scenario's facts holds only while that
% scenario is the case (docs/user/reference/language.md §17.3).
second_pass_scenario_item_with_module(Templates, M, Item, NewItem) :-
    is_table_item(Item), !,
    current_table_scope(Scope),
    compile_table_item(Templates, M, Scope, Item, NewItem).
second_pass_scenario_item_with_module(Templates, M, rule_prov(Rule, ProvTokens), NewItem) :- !,
    second_pass_scenario_item_with_module(Templates, M, Rule, NewItem),
    labelled_item_span(Rule, Start, End, ID),
    le_provenance:record_rule_provenance(M, ID, ProvTokens, Start, End).
second_pass_scenario_item_with_module(Templates, M, label_fact(Head, Start, End, ID), NewItem) :- !,
    second_pass_scenario_item_with_module(Templates, M, fact(Head, Start, End), Item0),
    named_clause(Item0, ID, NewItem).
second_pass_scenario_item_with_module(Templates, M, fact(Head, Start, End), NewItem) :-
    le_provenance:default_provenance(Default), !,
    % a fact with no trailers of its own takes the scenario's provenance
    second_pass_scenario_item(Templates, fact(Head, Start, End), NewItem, M),
    check_stray_asterisks(fact(Head, Start, End), NewItem, M),
    le_provenance:record_default_provenance(M, NewItem, Default, Start, End).
second_pass_scenario_item_with_module(Templates, M, Item, NewItem) :-
    %  The extension is tried here too, not only in a knowledge base: under the
    %  LPS target a scenario is a list of timed observations, and its facts
    %  carry the temporal suffix that plain LE has no use for.
    ( second_pass_item_extension(Templates, Item, NewItem, M) -> true
    ; second_pass_scenario_item(Templates, Item, NewItem, M)
    ),
    check_stray_asterisks(Item, NewItem, M).

second_pass_query_item_with_module(Templates, M, Item, NewItem) :-
    second_pass_query_item(Templates, Item, NewItem, M),
    check_stray_asterisks(Item, NewItem, M).

second_pass_content(Items0, Templates, NewItems, M) :-
    ( le_kbs:do_log -> length(Items0, L), print_message(informational,'Second pass content: ~w items~n' - [L]); true),
    section_conditions_items(Items0, none, Items),
    exceptions_of_items(Items, Exceptions),
    (   Exceptions == []
    ->  maplist(second_pass_item_with_module(Templates, M), Items, NewItems)
    ;   rule_labels_of_items(Items, Labels),
        exception_label_issues(Exceptions, Labels),
        setup_call_cleanup(
            b_setval(le_exceptions, Exceptions),
            once(maplist(second_pass_item_with_module(Templates, M), Items, NewItems)),
            b_setval(le_exceptions, []))
    ).

%!  section_conditions_items(+Items0, +Conds, -Items) is det.
%
%   A section with conditions (section_where/4, language.md §18.2) becomes
%   an ordinary section marker, and each rule or fact after it, until the next
%   marker, carries the conditions: section_rule(Item, Conds).
section_conditions_items([], _, []).
section_conditions_items([section_where(Name, Conds, Start, End)|Is], _, [section_marker(Name, Start, End)|Os]) :- !,
    section_conditions_items(Is, conds(Conds, Start, End), Os).
section_conditions_items([I|Is], _, [I|Os]) :-
    I = section_marker(_, _, _), !,
    section_conditions_items(Is, none, Os).
section_conditions_items([I|Is], Conds, [O|Os]) :-
    (   Conds \== none, section_rule_item(I)
    ->  O = section_rule(I, Conds)
    ;   O = I
    ),
    section_conditions_items(Is, Conds, Os).

section_rule_item(rule(_, B, _, _, _, _)) :- ( is_list(B) ; B = unless(_) ), !.
section_rule_item(fact(_, _, _)).
section_rule_item(label_fact(_, _, _, _)).
section_rule_item(rule_prov(I, _)) :- section_rule_item(I).
% LE for LPS: a law, a reactive rule, labelled or not (le_lps.pl reads the
% conditions after the rule's own).
section_rule_item(lps_rule(_, _, _, _, _, _)).
section_rule_item(lps_labelled(_, I)) :- section_rule_item(I).
section_rule_item(lps_labelled_prov(_, _, I)) :- section_rule_item(I).

% A decision table written among the rules of a knowledge base is a global
% table, exactly as one written as a section of its own.
second_pass_item_with_module(Templates, M, Item, NewItem) :-
    is_table_item(Item), !,
    compile_table_item(Templates, M, global, Item, NewItem).
second_pass_item_with_module(Templates, M, section_rule(Item, Conds), NewItem) :- !,
    %  The rule is compiled as any other, with the section's conditions read
    %  after its head (second_pass_item/4 reads them from the global).
    (   Item = rule_prov(Rule, ProvTokens)
    ->  second_pass_item_with_module(Templates, M, rule_prov(section_rule(Rule, Conds), ProvTokens), NewItem)
    ;   Item = label_fact(Head, Start, End, ID)
    ->  second_pass_item_with_module(Templates, M, section_rule(rule(Head, [], 0, Start, End, ID), Conds), NewItem)
    ;   Item = fact(Head, Start, End)
    ->  second_pass_item_with_module(Templates, M, section_rule(rule(Head, [], 0, Start, End, _), Conds), NewItem)
    ;   %  once/1: a choice point left by the item would put off the
        %  cleanup, and the conditions would reach the rules after the
        %  section
        setup_call_cleanup(
            b_setval(le_section_conditions, Conds),
            once(second_pass_item_with_module(Templates, M, Item, NewItem)),
            b_setval(le_section_conditions, none))
    ).
second_pass_item_with_module(Templates, M, rule_prov(Rule, ProvTokens), NewItem) :- !,
    % A rule whose label carries provenance: compile the rule as any other,
    % then record the provenance against its label.
    second_pass_item_with_module(Templates, M, Rule, NewItem),
    labelled_item_span(Rule, Start, End, ID),
    le_provenance:record_rule_provenance(M, ID, ProvTokens, Start, End).
second_pass_item_with_module(Templates, M, label_fact(Head, Start, End, ID), NewItem) :-
    %  a labelled fact that a write-back names is a rule with no conditions
    %  of its own (language.md §18.3)
    nb_current(le_exceptions, Excs), memberchk(exc(ID, _, _, _, _, _), Excs), !,
    second_pass_item_with_module(Templates, M, rule(Head, [], 0, Start, End, ID), NewItem).
second_pass_item_with_module(Templates, M, label_fact(Head, Start, End, ID), NewItem) :- !,
    second_pass_item_with_module(Templates, M, fact(Head, Start, End), Item0),
    named_clause(Item0, ID, NewItem).
second_pass_item_with_module(Templates, M, Item0, NewItem) :-
    amount_item(Item0, Templates, Item),
    ( second_pass_item_extension(Templates, Item, NewItem, M) -> true
    ; second_pass_item(Templates, Item, NewItem, M)
    ),
    check_stray_asterisks(Item, NewItem, M).

%   A rule or a fact whose head ends with an amount phrase (language.md
%   §18.4) is read as the rule amount_rule_rewrite/5 writes.
amount_item(rule(Head, Body, Indent, Start, End, ID), Templates, rule(Head1, Body1, Indent, Start, End, ID)) :-
    is_list(Body), has_amount_phrase(Head),
    \+ template_sentence(Head, Templates, []),
    amount_rule_rewrite(Head, Body, Indent, Templates, Head1, Body1), !.
amount_item(fact(Head, Start, End), Templates, rule(Head1, Body1, 0, Start, End, _)) :-
    has_amount_phrase(Head),
    \+ template_sentence(Head, Templates, []),
    amount_rule_rewrite(Head, [], 0, Templates, Head1, Body1), !.
amount_item(Item, _, Item).

%!  check_stray_asterisks(+Item, +NewItem, +M) is det.
%
%   Outside the templates sections, '*' is only valid as multiplication inside an
%   arithmetic expression. A '*' anywhere else (e.g. the typo "a claim*") is
%   silently swallowed into a variable name, detaching the variable from its
%   other occurrences ("the claim" no longer refers to it) and corrupting its
%   type — so flag it as a syntax error. Detection: count the '*' tokens in the
%   source Item and the '*'/2 (multiplication) subterms in the compiled NewItem;
%   any excess token is stray. Located at the first '*' token when none were
%   multiplications, otherwise at the last one (a stray '*' typically trails the
%   sentence, while multiplications sit mid-expression).
check_stray_asterisks(Item, NewItem, M) :-
    (   nonvar(M), M \== (-),
        asterisk_token_locs(Item, Locs),
        Locs \== [],
        mult_use_count(NewItem, NMult),
        length(Locs, NTok),
        NTok > NMult
    ->  ( NMult =:= 0 -> Locs = [loc(S, E)|_] ; last(Locs, loc(S, E)) ),
        le_i18n:le_msg(stray_asterisk_desc, [], Desc),
        le_i18n:le_msg(stray_asterisk_fix, [], Fix),
        assertz(M:le_issue(error, stray_asterisk, Desc, Fix, S, E))
    ;   true
    ).

% All source locations of '*' punctuation tokens anywhere in Term, in textual order.
asterisk_token_locs(Term, Locs) :-
    findall(loc(S, E), asterisk_token_loc(Term, S, E), Locs).

asterisk_token_loc(Term, S, E) :-
    compound(Term),
    (   (Term = punctuation('*', loc(S, E)) ; Term = punct('*', loc(S, E)))
    ->  true
    ;   arg(_, Term, Arg),
        asterisk_token_loc(Arg, S, E)
    ).

% Number of multiplication ('*'/2) subterms in the compiled item.
mult_use_count(Term, N) :-
    findall(x, mult_subterm(Term), Xs),
    length(Xs, N).

mult_subterm(Term) :-
    compound(Term),
    (   functor(Term, '*', 2)
    ;   arg(_, Term, Arg),
        mult_subterm(Arg)
    ).

% An image addition on a RULE ("… if <body>; image "URL"."): images can only
% annotate facts. The body-token scan strips the addition, warns, and the rule
% compiles normally without it. Placed before the rule clauses so it runs
% first; the memberchk guard keeps the common (no ';') case cheap.
second_pass_item(Templates, rule(Head, Body0, Indent, Start, End, ID), NewItem, M) :-
    rule_body_wrapper(Body0, Tokens, Wrapper),
    memberchk(punctuation(';', _), Tokens),
    strip_trailing_image_tokens(Tokens, CleanTokens, IStart, IEnd),
    !,
    (   ( var(M) ; M == (-) ) -> true
    ;   le_i18n:le_msg(image_on_rule_desc, [], Desc),
        le_i18n:le_msg(image_on_rule_fix, [], Fix),
        assertz(M:le_issue(warning, image_on_rule, Desc, Fix, IStart, IEnd))
    ),
    rule_body_wrapper(Body1, CleanTokens, Wrapper),
    second_pass_item(Templates, rule(Head, Body1, Indent, Start, End, ID), NewItem, M).

% A write-back compiles to no clause of its own: its conditions are in the
% rule it names (rule_exceptions_logic/4). It is recorded for explanations and
% the writer (le_kbs: le_exception/4).
second_pass_item(_Templates, exception(Target, _Body, _Indent, Start, End, ID0), exception_done(Target, ID, Start, End), _M) :- !,
    ( var(ID0) -> format(atom(ID), 'rule_~w', [Start]) ; ID = ID0 ).

% The source range and the name of a labelled rule or a labelled fact.
labelled_item_span(exception(_, _, _, Start, End, ID), Start, End, ID).
labelled_item_span(rule(_, _, _, Start, End, ID), Start, End, ID).
labelled_item_span(section_rule(Item, _), Start, End, ID) :- labelled_item_span(Item, Start, End, ID).
labelled_item_span(label_fact(_, Start, End, ID), Start, End, ID).

% A compiled fact under its label's name (le_source_element/3, the rule's
% provenance), in place of the rule_<Start> a fact is otherwise given.
named_clause(clause(H, B, S, E, _), ID, clause(H, B, S, E, ID)) :- !.
named_clause(Item, _, Item).

% rule_body_wrapper(?Body, ?Tokens, ?Wrapper): a rule body is its token list,
% possibly inside an only_if/unless/numbered wrapper. Bidirectional, so the
% image check can unwrap and rebuild.
rule_body_wrapper(only_if(T), T, only_if) :- !.
rule_body_wrapper(unless(T), T, unless) :- !.
rule_body_wrapper(numbered(T), T, numbered) :- !.
rule_body_wrapper(T, T, none) :- is_list(T).

% strip_trailing_image_tokens(+Tokens, -Clean, -IStart, -IEnd): Tokens end in
% "; image "URL"" (ignoring indentation/comments); Clean is Tokens without it,
% IStart-IEnd the addition's source range.
strip_trailing_image_tokens(Tokens, Clean, IStart, IEnd) :-
    append(Clean, [punctuation(';', loc(IStart, _)) | Rest0], Tokens),
    skip_noise(Rest0, [word(W, _) | Rest1]),
    le_i18n:kw_synonym_words(image, [W]),
    skip_noise(Rest1, [StrTok | Rest2]),
    ( StrTok = doubleQuoteString(_, loc(_, IEnd)) ; StrTok = quoteString(_, loc(_, IEnd)) ),
    skip_noise(Rest2, []),
    !.

skip_noise([indent(_, _)|Ts], Out) :- !, skip_noise(Ts, Out).
skip_noise([line_comment(_, _)|Ts], Out) :- !, skip_noise(Ts, Out).
skip_noise([multi_comment(_, _)|Ts], Out) :- !, skip_noise(Ts, Out).
skip_noise(Ts, Ts).

second_pass_item(Templates, rule(Head, only_if(BodyTokens), Indent, Start, End, ID), clause(NewHead, NewBody, Start, End, ActualID), _M) :-
    (var(ID) -> format(atom(ActualID), 'rule_~w', [Start]) ; ActualID = ID),
    (   parse_literal(Head, Templates, [], VM1, HeadLiteral, _, true) ->
        % Find the opposite of HeadLiteral
        functor(HeadLiteral, F, A),
        (   member(dict([F|Args], _NTs, _WV, _S, _E, _NIW, _Globals, Opposite, _Prep, _Unknown), Templates), length(Args, A), nonvar(Opposite) ->
            % Opposite is a term like I_will_not_marry(X)
            % We need to unify its variables with HeadLiteral's variables
            HeadLiteral =.. [F | HeadArgs],
            copy_term(dict(Args, Opposite), dict(HeadArgs, NewHead))
        ;   NewHead = not(HeadLiteral)
        ),
        (   parse_body(BodyTokens, Indent, Templates, VM1, VMOut, SubBody) ->
            collect_extra_goals(VMOut, ExtraGoals),
            ( ExtraGoals == [] -> NewBody = not(SubBody) ; append(ExtraGoals, [not(SubBody)], AllGoals), list_to_conj(AllGoals, NewBody) )
        ;   NewBody = true
        ),
        ( le_kbs:do_log -> format('only_if rule: ~w if ~w~n', [NewHead, NewBody]) ; true )
    ;   NewHead = unknown_template(Head), NewBody = true
    ).

second_pass_item(Templates, rule(Head, unless(BodyTokens), Indent, Start, End, ID), clause(NewHead, NewBody, Start, End, ActualID), _M) :-
    (var(ID) -> format(atom(ActualID), 'rule_~w', [Start]) ; ActualID = ID),
    (   parse_literal(Head, Templates, [], VM0, NewHead, _, true) ->
        section_conditions_logic(Templates, VM0, VM1, SectionLogic),
        (   parse_body(BodyTokens, Indent, Templates, VM1, VMOut, SubBody0) ->
            collect_extra_goals(VMOut, ExtraGoals0),
            rule_exceptions_logic(ActualID, Templates, VMOut, ExcLogic),
            (   SectionLogic == true
            ->  SubBody = SubBody0, ExtraGoals1 = ExtraGoals0
            ;   SubBody = SubBody0, append([SectionLogic], ExtraGoals0, ExtraGoals1)
            ),
            (   ExcLogic == true -> ExtraGoals = ExtraGoals1 ; append(ExtraGoals1, [ExcLogic], ExtraGoals) ),
            % Wrap the "unless" negation in an le_at spanning the whole rule, so the
            % negation node in a failure explanation carries a source range (and
            % navigates to the unless rule) — mirroring how an explicit "it is not
            % the case that ..." is compiled (parse_node/6). Without this the bare
            % not/1 has no range and the node points nowhere.
            NegGoal = le_at(not(SubBody), Start, End),
            ( ExtraGoals == [] -> NewBody = NegGoal ; append(ExtraGoals, [NegGoal], AllGoals), list_to_conj(AllGoals, NewBody) )
            ;
            NewBody = true % Fallback
        )
        ;
        NewHead = unknown_template(Head),
        ( parse_body(BodyTokens, Indent, Templates, [], _VMOut, SubBody) -> NewBody = le_at(not(SubBody), Start, End); NewBody = true)
    ).

%   Whether a numbered rule body can be read here: InsurLE's extensions are
%   installed, and this request may use them.
numbered_bodies_available :-
    current_predicate(le_extensions:parse_numbered_body/7),
    le_entitlements:entitled(le_extensions).

second_pass_item(Templates, rule(Head, numbered(_BodyTokens), _Indent, Start, End, ID), clause(NewHead, fail, Start, End, ActualID), _M) :-
    %  Numbered bodies are InsurLE's (le_extensions.pl): where that module is
    %  not installed, or this request's visitor does not hold its licence
    %  (le_entitlements.pl), say so — and read the rule as never holding,
    %  rather than as holding with no conditions at all.
    \+ numbered_bodies_available, !,
    (var(ID) -> format(atom(ActualID), 'rule_~w', [Start]) ; ActualID = ID),
    ( parse_literal(Head, Templates, [], _, NewHead, _, true) -> true ; NewHead = unknown_template(Head) ),
    (   le_kbs:current_compiling_module(CM), CM \== (-)
    ->  le_i18n:le_msg(numbered_body_unlicensed_desc, [], Desc),
        le_i18n:le_msg(numbered_body_unlicensed_fix, [], Fix),
        assertz(CM:le_issue(error, numbered_body_unlicensed, Desc, Fix, Start, End))
    ;   true
    ).
second_pass_item(Templates, rule(Head, numbered(BodyTokens), _Indent, Start, End, ID), clause(NewHead, NewBody, Start, End, ActualID), M) :-
    (var(ID) -> format(atom(ActualID), 'rule_~w', [Start]) ; ActualID = ID),
    (   parse_literal(Head, Templates, [], VM1, NewHead, _, true) ->  
        (   le_extensions:parse_numbered_body(BodyTokens, Templates, VM1, VMOut, Body0, ActualID, M) ->  
            collect_extra_goals(VMOut, ExtraGoals),
            ( ExtraGoals == [] -> NewBody = Body0 ; append(ExtraGoals, [Body0], AllGoals), list_to_conj(AllGoals, NewBody) )
            ;   
            NewBody = true % Fallback
        )
        ;   
        NewHead = unknown_template(Head),
        ( le_extensions:parse_numbered_body(BodyTokens, Templates, [], _VMOut, NewBody, ActualID, M) -> true; NewBody = true)
    ).

second_pass_item(Templates, rule(Head, BodyTokens, Indent, Start, End, ID), clause(NewHead, NewBody, Start, End, ActualID), _M) :-
    (var(ID) -> format(atom(ActualID), 'rule_~w', [Start]) ; ActualID = ID),
    ( le_kbs:do_log -> maplist(extract_simple_word, Head, Words), print_message(informational,'Processing rule: ~w~n' - [Words]); true),
    (   parse_literal(Head, Templates, [], VM0, NewHead, HeadInst, true) ->
        maybe_record_synonym_use(Templates, NewHead, HeadInst, Start, End),
        section_conditions_logic(Templates, VM0, VM1, SectionLogic),
        (   rule_body_with_section(BodyTokens, Indent, Templates, VM1, VMOut, SectionLogic, Body00),
            rule_exceptions_logic(ActualID, Templates, VMOut, ExcLogic),
            ( ExcLogic == true -> Body0 = Body00 ; Body0 = and(Body00, ExcLogic) ),
            Body0 \== true ->
            ( le_kbs:do_log -> print_message(informational,'  Rule succeeded~n'); true),
            collect_extra_goals(VMOut, ExtraGoals0),
            order_extra_goals_by_source(ExtraGoals0, ExtraGoals),
            % Constrain each head variable to the type named by that variable, so
            % rules sharing a functor but with differently-typed heads (e.g.
            % "a payment in respect of a claim if ..." vs "an amount in respect of
            % a claim if ...") only fire for arguments of the matching type.
            head_var_type_checks(NewHead, VM1, Templates, TypeChecks),
            append(TypeChecks, ExtraGoals, PreGoals),
            ( PreGoals == [] -> NewBody0 = Body0 ; append(PreGoals, [Body0], AllGoals), list_to_conj(AllGoals, NewBody0) ),
            dedupe_function_goals(VMOut, NewBody0, NewBody),
            store_rule_var_names(ActualID, NewHead, NewBody, VMOut)
            ;
            ( le_kbs:do_log -> print_message(informational,'  Rule body failed to parse~n'); true),
            NewBody = true % Fallback
        )
        ;
        ( le_kbs:do_log -> print_message(informational,'  Rule head failed to match template~n'); true),
        NewHead = unknown_template(Head),
        % The rule's own Indent must be passed here: an unbound indent ends up
        % in line/2 terms and crashes take_nested_hierarchy's M > N, aborting
        % the WHOLE parse ("Parsing failed") instead of leaving a tidy
        % missing_template report for this one rule.
        ( parse_body(BodyTokens, Indent, Templates, [], _VMOut, NewBody) -> true; NewBody = true)
    ).

		 /*******************************
		 *     WRITE-BACKS (§18.3)      *
		 *******************************/

%!  exceptions_of_items(+Items, -Exceptions) is det.
%
%   The write-backs of a knowledge base: exc(Target, ID, Body, Indent, Start,
%   End), ID the write-back's own label (or rule_<Start>).
exceptions_of_items(Items, Exceptions) :-
    findall(exc(T, ID, B, I, S, E),
            ( member(It, Items), item_exception(It, exception(T, B, I, S, E, ID0)),
              ( var(ID0) -> format(atom(ID), 'rule_~w', [S]) ; ID = ID0 ) ),
            Exceptions).

item_exception(X, X) :- X = exception(_, _, _, _, _, _), !.
item_exception(rule_prov(X, _), X) :- X = exception(_, _, _, _, _, _).

rule_labels_of_items(Items, Labels) :-
    findall(L, ( member(I, Items), item_rule_label(I, L) ), Labels0),
    sort(Labels0, Labels).

item_rule_label(rule(_, _, _, _, _, ID), ID) :- nonvar(ID).
item_rule_label(label_fact(_, _, _, ID), ID).
item_rule_label(rule_prov(I, _), ID) :- item_rule_label(I, ID).
item_rule_label(section_rule(I, _), ID) :- item_rule_label(I, ID).
item_rule_label(exception(_, _, _, _, _, ID), ID) :- nonvar(ID).
item_rule_label(rule_prov(exception(_, _, _, _, _, ID), _), ID) :- nonvar(ID).
item_rule_label(lps_labelled(ID, _), ID).
item_rule_label(lps_labelled_prov(ID, _, _), ID).

%   A write-back that names no rule of the program, and a cycle of
%   write-backs, are errors at the write-back.
exception_label_issues(Exceptions, Labels) :-
    forall(( member(exc(T, _, _, _, S, E), Exceptions), \+ memberchk(T, Labels) ),
           exception_issue(exception_unknown_rule, [label-T], S, E)),
    forall(( member(exc(T, ID, _, _, S, E), Exceptions), exception_reaches(Exceptions, T, ID, [ID]) ),
           exception_issue(exception_cycle, [label-T], S, E)).

%   Following the targets from a write-back's target T (T may itself be a
%   write-back, with its own target) leads back to the write-back ID.
exception_reaches(_, T, ID, _) :- T == ID, !.
exception_reaches(Exceptions, T, ID, Seen) :-
    member(exc(T2, T1, _, _, _, _), Exceptions), T1 == T,
    (   T2 == ID -> true
    ;   \+ memberchk(T2, Seen),
        exception_reaches(Exceptions, T2, ID, [T2|Seen])
    ), !.

exception_issue(Type, Pairs, S, E) :-
    (   le_kbs:current_compiling_module(M), M \== (-),
        \+ catch(M:le_issue(_, Type, _, _, S, E), _, fail)
    ->  atom_concat(Type, '_desc', DK), atom_concat(Type, '_fix', FK),
        le_i18n:le_msg(DK, Pairs, Desc),
        le_i18n:le_msg(FK, Pairs, Fix),
        assertz(M:le_issue(error, Type, Desc, Fix, S, E))
    ;   true
    ).

%!  rule_exceptions_logic(+ID, +Templates, +VM, -Logic, +Seen) is det.
%
%   The write-backs to the rule labelled ID, read in the rule's variable map
%   VM: `not(C)` for each (C true when the write-back has no conditions),
%   each C itself excepted by the write-backs to it (innermost first). Logic
%   is true when the rule has none.
rule_exceptions_logic(ID, Templates, VM, Logic) :-
    rule_exceptions_logic(ID, Templates, VM, Logic, [ID]).

rule_exceptions_logic(ID, Templates, VM, Logic, Seen) :-
    (   nb_current(le_exceptions, Excs), Excs \== [],
        findall(X, ( member(X, Excs), X = exc(T, _, _, _, _, _), T == ID ), Mine),
        Mine \== []
    ->  exception_negations(Mine, Templates, VM, Seen, Negs),
        list_to_conj(Negs, Logic)
    ;   Logic = true
    ).

exception_negations([], _, _, _, []).
exception_negations([exc(_, EID, Body, Indent, S, E)|Xs], Templates, VM, Seen, Negs) :-
    (   memberchk(EID, Seen)
    ->  Negs = Negs1
    ;   (   Body == none
        ->  C0 = true, VM1 = VM
        ;   catch(parse_body(Body, Indent, Templates, VM, VM1, C0), _, fail)
        ->  true
        ;   C0 = fail, VM1 = VM,
            exception_issue(exception_unread, [label-EID], S, E)
        ),
        rule_exceptions_logic(EID, Templates, VM1, Inner, [EID|Seen]),
        (   Inner == true -> C = C0 ; C = and(C0, Inner) ),
        Negs = [le_at(not(C), S, E)|Negs1]
    ),
    exception_negations(Xs, Templates, VM, Seen, Negs1).

%!  section_conditions_logic(+Templates, +VM0, -VM, -Logic) is det.
%
%   The conditions of the section the rule is in (language.md §18.2), read
%   after the rule's head: a phrase `a <type>` whose type names a variable of
%   the head is read as `the <type>`, so it is that variable. Logic is true
%   outside such a section. A condition that the section's conditions cannot
%   parse leaves them out, and the rule is read without them, with an error.
section_conditions_logic(Templates, VM0, VM, Logic) :-
    (   nb_current(le_section_conditions, conds(Tokens0, Start, End))
    ->  definite_head_phrases(Tokens0, VM0, Tokens),
        (   parse_body(Tokens, 0, Templates, VM0, VM, Logic0)
        ->  Logic = le_at(Logic0, Start, End)
        ;   VM = VM0, Logic = true,
            section_conditions_error(Start, End)
        )
    ;   VM = VM0, Logic = true
    ).

section_conditions_error(Start, End) :-
    (   le_kbs:current_compiling_module(M), M \== (-),
        \+ catch(M:le_issue(_, section_conditions_unread, _, _, Start, End), _, fail)
    ->  le_i18n:le_msg(section_conditions_unread_desc, [], Desc),
        le_i18n:le_msg(section_conditions_unread_fix, [], Fix),
        assertz(M:le_issue(error, section_conditions_unread, Desc, Fix, Start, End))
    ;   true
    ).

%   The body of a rule after its section's conditions; a rule with no body
%   of its own (a fact of the section) has the section's conditions alone.
rule_body_with_section([], _, _, VM, VM, SectionLogic, SectionLogic) :- !.
rule_body_with_section(BodyTokens, Indent, Templates, VM1, VMOut, SectionLogic, Body) :-
    parse_body(BodyTokens, Indent, Templates, VM1, VMOut, Body0),
    (   SectionLogic == true -> Body = Body0 ; Body = and(SectionLogic, Body0) ).

%   `a`/`an` (the active language's indefinite articles) before words that
%   name a variable already in the map become the language's first definite
%   article.
definite_head_phrases([], _, []).
definite_head_phrases([word(A, L)|Ts0], VM, [word(The, L)|Ts]) :-
    le_i18n:class_member(article_narrow, A),
    \+ le_i18n:class_member(definite_article, A),
    once(( between(1, 5, N), length(Ws, N), append(WTs, _, Ts0),
           length(WTs, N), maplist(word_token_word, WTs, Ws),
           atomic_list_concat(Ws, ' ', Name0),
           member_var_name(Name0, _, VM) )),
    !,
    le_i18n:class_words(definite_article, [The|_]),
    definite_head_phrases(Ts0, VM, Ts).
definite_head_phrases([T|Ts0], VM, [T|Ts]) :-
    definite_head_phrases(Ts0, VM, Ts).

word_token_word(word(W, _), W).

%!  head_var_type_checks(+HeadLiteral, +VM, +Templates, -Checks) is det.
%
%   le_type_check/2 goals constraining a head argument to the type named by its
%   variable in VM (its head-noun type) — but ONLY at *ambiguous* argument
%   positions: positions where the functor's templates disagree on the type
%   (e.g. argument 1 of in_respect_of/2 is 'payment' in one template and 'amount'
%   in another). At unambiguous positions the type is not a discriminator (e.g. a
%   single 'affiliate' template, where a company may legitimately be an
%   affiliate), so no check is imposed. A head variable with no name in VM, or
%   whose type is 'any', also imposes no check.
%
%   NB: do NOT use findall/3 to collect the checks — it would copy the
%   le_type_check terms and detach them from the head variables they constrain.
head_var_type_checks(HeadLiteral, VM, Templates, Checks) :-
    ( compound(HeadLiteral), HeadLiteral =.. [F | Args], atom(F)
    -> length(Args, A), head_arg_type_checks(Args, 1, F, A, Templates, VM, Checks)
    ;  Checks = [] ).

head_arg_type_checks([], _, _, _, _, _, []).
head_arg_type_checks([Arg|Args], I, F, A, Templates, VM, Checks) :-
    (   var(Arg),
        vm_var_name(VM, Arg, Name),
        % A variable named by an id ("a postcode P") is known in VM by the
        % id alone, which says nothing about its type: checking "is a P"
        % would reject every typed value.
        \+ is_id(Name),
        head_noun_type(Name, Type), Type \== any,
        ambiguous_position(F, A, I, Templates)
    ->  Checks = [le_type_check(Arg, Type) | Checks0]
    ;   Checks = Checks0
    ),
    I1 is I + 1,
    head_arg_type_checks(Args, I1, F, A, Templates, VM, Checks0).

% True when two templates for F/A declare different (non-any) types at position I.
ambiguous_position(F, A, I, Templates) :-
    findall(T,
        ( member(dict([F|FormalArgs], NTs, _, _, _, _, _, _, _, _), Templates),
          length(FormalArgs, A),
          nth1(I, FormalArgs, FormalArg),
          ( member(K-Ty, NTs), K == FormalArg -> T = Ty ; T = any )
        ),
        Types),
    exclude(==(any), Types, NonAny),
    sort(NonAny, Distinct),
    Distinct = [_, _ | _].

vm_var_name(VM, Var, Name) :-
    member(Name-V, VM), atom(Name), Name \== '$last_var', V == Var, !.

%!  store_rule_var_names(+ActualID, +Head, +Body, +VM) is det.
%
%   Records the source name of each variable in the rule clause Head:-Body, keyed
%   by ActualID and by each variable's position in term_variables/2 order. That
%   ordering matches the Proof Game's game_var_ids/2 numbering, so the game can
%   label a variable with the words the author actually used — a descriptive
%   phrase ("other creature") or an explicit id ("X") — rather than the template
%   slot's type. This keeps distinct same-typed variables distinct and a variable
%   consistent across the differently-typed slots it fills. The first-occurrence
%   name (from the variable map) is used as the variable's canonical name.
store_rule_var_names(ActualID, Head, Body, VM) :-
    (   le_kbs:current_compiling_module(M),
        term_variables((Head :- Body), Vars),
        findall(Idx-Name,
                ( nth0(Idx, Vars, V), vm_var_name(VM, V, Name) ),
                Pairs0),
        sort(Pairs0, Pairs),   % one entry per (index,name); drop vmap duplicates
        Pairs \== []
    ->  dynamic(M:le_var_names/2),
        assertz(M:le_var_names(ActualID, Pairs))
    ;   true
    ).

% An integrity constraint: le_constraint(ID) :- Conditions, where ID names the
% constraint by its source position (the reasoner cites it by its clause).
second_pass_item(Templates, denial(BodyTokens, Indent, Start, End), clause(le_constraint(ActualID), NewBody, Start, End, ActualID), _M) :-
    format(atom(ActualID), 'constraint_~w', [Start]),
    (   parse_body(BodyTokens, Indent, Templates, [], VMOut, Body0) ->
        collect_extra_goals(VMOut, ExtraGoals0),
        order_extra_goals_by_source(ExtraGoals0, ExtraGoals),
        ( ExtraGoals == [] -> NewBody = Body0 ; append(ExtraGoals, [Body0], AllGoals), list_to_conj(AllGoals, NewBody) ),
        store_rule_var_names(ActualID, le_constraint(ActualID), NewBody, VMOut)
    ;   NewBody = fail      % its conditions did not parse, which is reported
    ).

% Section markers carry no logic; keep them as-is so KB processing can pick up
% the current section for the rules that follow (see process_item/2).
second_pass_item(_Templates, section_marker(Name, Start, End), section_marker(Name, Start, End), _M).

% Outside a scenario an expectation ("q expects answers [...]") tests nothing:
% an error at its line that says where to write it. It used to fail the second
% pass of the whole knowledge base, which then failed to load as a section
% (Sentry: "failed without an exception, at process_section(kb)", 3 December
% 2026), every rule of it left out.
second_pass_item(_Templates, expected(_, _, _, Start, End), clause(le_expectation_outside_scenario, true, Start, End, ActualID), _M) :- !,
    expectation_outside_scenario(Start, End, ActualID).
second_pass_item(_Templates, expected_changes(_, _, Start, End), clause(le_expectation_outside_scenario, true, Start, End, ActualID), _M) :- !,
    expectation_outside_scenario(Start, End, ActualID).

expectation_outside_scenario(Start, End, ActualID) :-
    format(atom(ActualID), 'rule_~w', [Start]),
    le_kbs:current_compiling_module(M),
    le_i18n:le_msg(expectation_outside_scenario_desc, [], Desc),
    le_i18n:le_msg(expectation_outside_scenario_fix, [], Fix),
    ( nonvar(M) -> assertz(M:le_issue(error, expectation_outside_scenario, Desc, Fix, Start, End)) ; true ).

% `it is not the case that <conditions>.` in a knowledge base is an integrity
% constraint: the same sentence as `it must not be true that <conditions>.`, in
% both targets (language.md §3.3; le-for-lps.md §3.7). One fact with a citation
% after it (fact_prov) comes here as negated_fact.
second_pass_item(Templates, not_the_case(_, Body, Indent, Start, End), NewItem, M) :-
    constraint_item(Templates, Body, Indent, Start, End, NewItem, M).
second_pass_item(Templates, negated_fact(Body, Start, End), NewItem, M) :-
    constraint_item(Templates, Body, 0, Start, End, NewItem, M).

constraint_item(Templates, Body, Indent, Start, End, NewItem, M) :-
    (   lps_target
    ->  second_pass_item_extension(Templates, lps_denial(Body, Indent, Start, End), NewItem, M)
    ;   second_pass_item(Templates, denial(Body, Indent, Start, End), NewItem, M)
    ).

second_pass_item(Templates, unknown_fact(Head, Start, End), clause(NewHead, NewBody, Start, End, ActualID), _M) :-
    format(atom(ActualID), 'rule_~w', [Start]),
    (   parse_literal(Head, Templates, [], VMOut, Literal, _, true) ->  
        NewHead = le_unknown(Literal),
        collect_extra_goals(VMOut, ExtraGoals),
        ( ExtraGoals == [] -> NewBody = true ; list_to_conj(ExtraGoals, NewBody) )
        ;   
        NewHead = unknown_template(Head),
        NewBody = true
    ).

second_pass_item(Templates, fact(Head, Start, End), clause(NewHead, NewBody, Start, End, ActualID), _M) :-
    format(atom(ActualID), 'rule_~w', [Start]),
    (   parse_literal(Head, Templates, [], VMOut, NewHead, HeadInst, true) ->
        maybe_record_synonym_use(Templates, NewHead, HeadInst, Start, End),
        record_fact_written(NewHead, Start, End),
        collect_extra_goals(VMOut, ExtraGoals),
        ( ExtraGoals == [] -> NewBody = true ; list_to_conj(ExtraGoals, NewBody) )
        ;
        NewHead = unknown_template(Head),
        NewBody = true
    ).

%!  record_fact_written(+Head, +Start, +End) is det.
%
%   Keeps the words of a fact that has a variable, as its author wrote them:
%   le_fact_written(Start, End, Text) in the module being compiled. The
%   verifier's warning about such a fact (single_variable_fact) quotes it, and
%   the sentence rebuilt from the clause says `a person` where the author
%   wrote `some person`. A fact without a variable records nothing.
record_fact_written(Head, Start, End) :-
    (   \+ ground(Head),
        le_kbs:current_compiling_module(M), nonvar(M), M \== (-),
        source_substring(Start, End, Raw)
    ->  normalize_space(string(S0), Raw),
        (   sub_string(S0, Before, 1, 0, "."), Before > 0
        ->  sub_string(S0, 0, Before, _, S1), normalize_space(atom(Text), S1)
        ;   atom_string(Text, S0)
        ),
        dynamic(M:le_fact_written/3),
        assertz(M:le_fact_written(Start, End, Text))
    ;   true
    ).

% A fact with provenance trailers: compile the fact exactly as a plain fact —
% proof is unaffected — and record its provenance against the fact's source
% range (see record_fact_provenance/5).
second_pass_item(Templates, fact_prov(Head0, Trailers0, Full, Start, End), NewItem, M) :-
    ( provenance_split(Full, Templates, Head, Trailers) -> true ; Head = Head0, Trailers = Trailers0 ),
    (   naf_prefix_tokens(Head, Negated), Negated \== []
    ->  second_pass_item(Templates, negated_fact(Negated, Start, End), NewItem, M)
    ;   second_pass_item(Templates, fact(Head, Start, End), NewItem, M)
    ),
    (   Trailers == [] -> true
    ;   le_provenance:record_fact_provenance(M, NewItem, Trailers, Start, End)
    ).

% A fact with an image addition ("<fact>; image "URL"."): compile the fact
% exactly as a plain fact, then validate and record the image against the
% fact's source range (the same range its explanation nodes carry, which is
% how the Bento Box finds it).
second_pass_item(Templates, fact_image(Head, URL, UStart, UEnd, Start, End), NewItem, M) :-
    second_pass_item(Templates, fact(Head, Start, End), NewItem, M),
    record_fact_image(M, NewItem, URL, UStart, UEnd, Start, End).

%!  record_fact_image(+M, +CompiledFact, +URL, +UStart, +UEnd, +Start, +End) is det.
%
%   Stores le_fact_image(Start, End, URL) in M for a GROUND fact with a
%   well-formed absolute http(s) URL; otherwise asserts a warning and drops
%   the image. An unparsable fact (unknown_template) already got its own
%   error — the image is silently dropped then.
record_fact_image(M, Item, URL0, UStart, UEnd, Start, End) :-
    (   ( var(M) ; M == (-) ) -> true
    ;   Item = clause(NewHead, _, _, _, _),
        compound(NewHead), functor(NewHead, unknown_template, _) -> true
    ;   Item = clause(NewHead, _, _, _, _),
        \+ ground(NewHead)
    ->  le_i18n:le_msg(image_nonground_desc, [], Desc),
        le_i18n:le_msg(image_nonground_fix, [], Fix),
        assertz(M:le_issue(warning, image_nonground, Desc, Fix, UStart, UEnd))
    ;   \+ well_formed_image_url(URL0)
    ->  le_i18n:le_msg(image_bad_url_desc, [url-URL0], Desc),
        le_i18n:le_msg(image_bad_url_fix, [], Fix),
        assertz(M:le_issue(warning, image_bad_url, Desc, Fix, UStart, UEnd))
    ;   atom_string(URL, URL0),
        assertz(M:le_fact_image(Start, End, URL))
    ).

% An absolute http(s) URL with a host.
well_formed_image_url(URL0) :-
    atom_string(URL, URL0),
    catch(uri_components(URL, Components), _, fail),
    uri_data(scheme, Components, Scheme),
    memberchk(Scheme, [http, https]),
    uri_data(authority, Components, Authority),
    atom(Authority), Authority \== ''.

% is_global_extra_goal(+Templates, +Goal) is semidet.
%
%   True when Goal was introduced by a name standing for a value — a constant
%   (§2.3) or a function written without its last place (§2.4): its functor
%   is the head of a template that declares a (non-empty) global. Such goals bind
%   the global's value and so are placed before the literal that uses them, unlike
%   prepositional extra goals which constrain a variable the literal introduces.
%!  inputs_first(+Goals, -Ordered) is det.
%
%   Goals are the goals of named values (constants, and functions applied:
%   the value is the last place of each). Ordered has each goal after the
%   goals whose values it takes as inputs, and is otherwise in the order
%   given. A sentence's extra goals are collected newest first, so a value
%   read earlier in the sentence came AFTER a function that took it:
%   `the double of (the fee + 1)` asked the double of an unknown fee.
inputs_first(Goals, Ordered) :-
    (   Goals = [_, _|_]
    ->  inputs_first_(Goals, Ordered)
    ;   Ordered = Goals
    ).

inputs_first_([], []) :- !.
inputs_first_(Goals, [G|Ordered]) :-
    (   select_eq_first(G, Goals, Rest),
        \+ ( member(O, Rest), goal_value(O, V), goal_inputs(G, Ins), sub_var_strict(V, Ins) )
    ->  true
    ;   Goals = [G|Rest]                % a cycle: keep the order given
    ),
    inputs_first_(Rest, Ordered).

select_eq_first(G, [G|Gs], Gs).
select_eq_first(G, [X|Xs], [X|Ys]) :- select_eq_first(G, Xs, Ys).

goal_value(G, V) :- compound(G), functor(G, _, N), N >= 1, arg(N, G, V), var(V).
goal_inputs(G, Ins) :- compound(G), G =.. [_|Args], append(Ins, [_], Args), !.
goal_inputs(_, []).

sub_var_strict(V, T) :- \+ \+ ( sub_term(S, T), S == V ).

is_global_extra_goal(Templates, Goal) :-
    callable(Goal),
    functor(Goal, F, _),
    member(dict([F|_], _, _, _, _, _, Globals, _, _, _), Templates),
    is_list(Globals), Globals \== [], !.

collect_extra_goals(VM, Goals) :-
    collect_extra_goals_acc(VM, Goals).

collect_extra_goals_acc([], []).
collect_extra_goals_acc([extra_goal(G)|Rest], [G|Gs]) :- !, collect_extra_goals_acc(Rest, Gs).
collect_extra_goals_acc([_|Rest], Gs) :- collect_extra_goals_acc(Rest, Gs).

%!  order_extra_goals_by_source(+Goals, -Ordered) is det.
%
%   Prepositional chain goals are collected (via the var-map) in reverse of the
%   order the phrases were written. When every extra goal carries a le_at source
%   range (i.e. they are all prepositional-chain goals), reorder them by that range
%   so the compiled body reflects the textual order — e.g. for "we will make a
%   payment under this policy in respect of a claim", the `under` goal precedes the
%   `in respect of` goal. When any goal lacks a range (e.g. a named-value
%   binding), the collected order is kept unchanged.
order_extra_goals_by_source(Goals, Ordered) :-
    (   maplist(extra_goal_source_key, Goals, Keys)
    ->  pairs_keys_values(Pairs, Keys, Goals),
        keysort(Pairs, Sorted),
        pairs_values(Sorted, Ordered)
    ;   Ordered = Goals
    ).

extra_goal_source_key(le_at(_, Start, _), Start).

%!  collect_literal_extra_goals(+VM1, +VMIn, -LiteralExtraGoals) is det.
%
%   The extra goals (e.g. prepositional or global-abbreviation conditions)
%   introduced while parsing the current literal, i.e. those present in VM1
%   but not yet in VMIn. extra_goal/1 entries are only ever prepended during
%   parsing (never reordered or removed: post_parse_literal_hook only churns
%   the $last_var entry), so VMIn's extra goals remain as a suffix of VM1's
%   and the new ones are exactly the leading (Total - Kept) goals. We cannot
%   rely on a length-based VM prefix here because $last_var churn means VM1 is
%   not always VMIn with a clean prepended prefix, and structural equality
%   would wrongly treat a re-stated condition as an existing one.
collect_literal_extra_goals(VM1, VMIn, LiteralExtraGoals) :-
    collect_extra_goals(VMIn, ExistingGoals),
    length(ExistingGoals, Kept),
    collect_extra_goals(VM1, AllGoals),
    length(AllGoals, Total),
    NumNew is Total - Kept,
    ( NumNew > 0 -> length(LiteralExtraGoals, NumNew), append(LiteralExtraGoals, _, AllGoals)
    ; LiteralExtraGoals = []
    ).

%!  remove_leading_extra_goals(+VM, +N, -VMOut) is det.
%
%   Removes the first N extra_goal/1 entries from VM (the goals just
%   introduced by the current literal), leaving every other entry untouched:
%   variable bindings, $last_var, and VMIn's own extra goals (which remain as
%   a suffix). This keeps the literal's conditions from being re-collected at
%   the clause level while preserving all shared variable bindings.
remove_leading_extra_goals(VM, 0, VM) :- !.
remove_leading_extra_goals([extra_goal(_)|Rest], N, Out) :-
    N > 0, !,
    N1 is N - 1,
    remove_leading_extra_goals(Rest, N1, Out).
remove_leading_extra_goals([X|Rest], N, [X|Out]) :-
    remove_leading_extra_goals(Rest, N, Out).

%!  dedupe_function_goals(+VM, +Body0, -Body) is det.
%
%   A function's goal is asked again where its phrase is written in a later
%   condition (check_function_application/7): the earlier one may be in
%   another alternative, or inside a negation. Where the earlier goal is
%   certain to have run — it stands before, in the same conjunction, outside
%   any alternative, negation, universal or aggregate — the later one only
%   repeats it, and is dropped here. A plain conjunction that writes a phrase
%   twice keeps one goal.
dedupe_function_goals(VM, Body0, Body) :-
    function_goals(VM, Fs),
    (   Fs == []
    ->  Body = Body0
    ;   dedupe_walk(Body0, Fs, [], Body, _)
    ).

function_goals([], []).
function_goals([E|Es], Fs) :-
    (   nonvar(E), E = function_app(G)-_ -> Fs = [G|Fs1] ; Fs = Fs1 ),
    function_goals(Es, Fs1).

dedupe_walk(B, _, Seen, B, Seen) :- var(B), !.
dedupe_walk(and(A, C), Fs, Seen0, B, Seen) :- !,
    dedupe_walk(A, Fs, Seen0, A1, Seen1),
    dedupe_walk(C, Fs, Seen1, C1, Seen),
    (   A1 == true -> B = C1
    ;   C1 == true -> B = A1
    ;   B = and(A1, C1)
    ).
dedupe_walk(le_at(X, S, E), Fs, Seen0, B, Seen) :- !,
    dedupe_walk(X, Fs, Seen0, X1, Seen),
    (   X1 == true -> B = true ; B = le_at(X1, S, E) ).
dedupe_walk(G, Fs, Seen0, B, Seen) :-
    memberchk_eq(G, Fs), !,
    (   memberchk_eq(G, Seen0) -> B = true, Seen = Seen0 ; B = G, Seen = [G|Seen0] ).
dedupe_walk(G, _, Seen, G, Seen).

list_to_conj([G], G) :- !.
list_to_conj([G|Gs], and(G, Rest)) :- list_to_conj(Gs, Rest).
list_to_conj([], true).

% Set (per worker thread) only while parse_query_body/3 builds a QUERY goal, so
% parse_node/6 can order a prepositional chain's constraint goals BEFORE the main
% verb (constraints-first). Rule bodies parse with the flag absent and keep their
% constraints AFTER the literal (see parse_node/6). Thread-local: queries run on
% per-request worker threads.
:- thread_local in_query_body_parse/0.

%!  query_chain_goal(+ExtraGoals, +MainGoal, -Goal) is det.
%
%   Assemble a prepositional-chain query goal ("we will make X under this policy
%   in respect of this claim") with the prepositional constraint goals BEFORE the
%   main-verb goal, mirroring how a RULE head compiles its prepositional goals to
%   the front of the body (see second_pass_item/4). Solving the constraints first
%   binds the shared variables (e.g. the claim in "... in respect of this claim")
%   before the main predicate is proven, so its rule bodies run with those
%   bindings injected. Main-verb-first instead lets the main predicate pick an
%   unrelated witness for those variables (e.g. a different claim), which then
%   pollutes the failure explanation. ExtraGoals are already in textual (source)
%   order via order_extra_goals_by_source/2.
query_chain_goal([], MainGoal, MainGoal) :- !.
query_chain_goal(ExtraGoals, MainGoal, Goal) :-
    append(ExtraGoals, [MainGoal], AllGoals),
    list_to_conj(AllGoals, Goal).


second_pass_ontology_item(Templates, fact(Head, Start, End), clause(NewHead, NewBody, Start, End, _ID), _M) :-
    (   match_is_a(Head, _, _, TypeAtom, SuperTypeAtom, [], _VMOut1, false) ->
        NewHead = is_a(TypeAtom, SuperTypeAtom),
        NewBody = true,
        assertz(is_a_taxonomy_edge(TypeAtom, SuperTypeAtom, Start))
    ;   parse_literal(Head, Templates, [], VMOut2, NewHead0, _, false) -> 
        collect_extra_goals(VMOut2, ExtraGoals),
        ( ExtraGoals == [] -> NewBody = true ; list_to_conj(ExtraGoals, NewBody) ),
        ( NewHead0 = is_a(_, _) -> 
            match_is_a(Head, _, _, TypeAtom, SuperTypeAtom, [], _VMOut3, false),
            NewHead = is_a(TypeAtom, SuperTypeAtom),
            assertz(is_a_taxonomy_edge(TypeAtom, SuperTypeAtom, Start))
          ; NewHead = NewHead0
        )
    ;   NewHead = unknown_template(Head, Start, End), NewBody = true
    ).
second_pass_ontology_item(Templates, fact_prov(Head0, _, Full, Start, End), NewItem, M) :-
    ( provenance_split(Full, Templates, Head, _) -> true ; Head = Head0 ),
    second_pass_ontology_item(Templates, fact(Head, Start, End), NewItem, M).
second_pass_ontology_item(Templates, rule(Head, BodyTokens, Indent, Start, End, ID), clause(NewHead, NewBody, Start, End, ActualID), _M) :-
    (var(ID) -> format(atom(ActualID), 'rule_~w', [Start]) ; ActualID = ID),
    ( parse_literal(Head, Templates, [], VM1, NewHead, _, true) -> 
        parse_body(BodyTokens, Indent, Templates, VM1, VMOut4, Body0),
        collect_extra_goals(VMOut4, ExtraGoals),
        ( (NewHead = is_a(Var, SuperType), member(Name-Var, VM1), is_a_type(Name), Name \== SuperType, \+ memberchk(Name, [thing, asset, person, object, entity, element])) ->
            (Body0 == true -> Body1 = is_a(Var, Name) ; Body1 = and(is_a(Var, Name), Body0))
          ; Body1 = Body0
        ),
        ( ExtraGoals == [] -> NewBody = Body1 ; append(ExtraGoals, [Body1], AllGoals), list_to_conj(AllGoals, NewBody) )
        ; 
        NewHead = unknown_template(Head, Start, End), 
        parse_body(BodyTokens, Indent, Templates, [], _VMOut5, NewBody)
    ).

second_pass_scenario_item(Templates, rule(Head, BodyTokens, Indent, Start, End, ID), clause(NewHead, NewBody, Start, End, ActualID), M) :-
    (var(ID) -> format(atom(ActualID), 'rule_~w', [Start]) ; ActualID = ID),
    ( parse_literal(Head, Templates, [], VM1, NewHead, HeadInst, true) ->
        maybe_record_synonym_use(M, Templates, NewHead, HeadInst, Start, End),
        parse_body(BodyTokens, Indent, Templates, VM1, VMOut6, Body0),
        collect_extra_goals(VMOut6, ExtraGoals),
        ( ExtraGoals == [] -> NewBody = Body0 ; append(ExtraGoals, [Body0], AllGoals), list_to_conj(AllGoals, NewBody) )
        ; 
        NewHead = unknown_template(Head, Start, End), 
        parse_body(BodyTokens, Indent, Templates, [], _VMOut7, NewBody)
    ).
second_pass_scenario_item(Templates, fact(Head, Start, End), clause(NewHead, NewBody, Start, End, _ID), M) :-
    % Scenario facts parse with the 'indefinite' policy: an indefinite determiner
    % ("a damage", "a burst pipe") introduces a typed variable, while a definite
    % phrase ("the repair cost") stays a concrete individual. The resulting
    % variables are constrained by a TypesRestriction body so the fact only
    % applies to arguments of the proper type.
    ( parse_literal(Head, Templates, [], VMOut8, NewHead, HeadInst, indefinite) ->
        maybe_record_synonym_use(M, Templates, NewHead, HeadInst, Start, End),
        record_fact_written(NewHead, Start, End),
        collect_extra_goals(VMOut8, ExtraGoals),
        build_type_restriction(NewHead, Templates, TypeRestriction),
        ( TypeRestriction == true -> Goals = ExtraGoals ; append(ExtraGoals, [TypeRestriction], Goals) ),
        ( Goals == [] -> NewBody = true ; list_to_conj(Goals, NewBody) )
        ; NewHead = unknown_template(Head, Start, End), NewBody = true).

%!  build_type_restriction(+Literal, +Templates, -Restriction) is det.
%
%   Builds a TypesRestriction goal that constrains every variable argument of
%   Literal to its declared type (from the matching template). Constant
%   arguments and arguments typed 'any' impose no restriction. When no
%   restriction is needed the Restriction is 'true'. Variables are checked
%   with le_type_check/2, which the reasoner evaluates lazily (it only fires
%   once the argument is bound), mirroring check_args_compatibility/6.
build_type_restriction(Literal, Templates, Restriction) :-
    ( literal_arg_types(Literal, Templates, ArgTypes) ->
        % Do not use findall/3 here: it would copy the terms and detach the
        % type checks from the actual head variables they must constrain.
        type_checks(ArgTypes, Checks)
    ; Checks = [] ),
    list_to_conj(Checks, Restriction).

type_checks([], []).
type_checks([Arg-Type | Rest], Checks) :-
    ( var(Arg), Type \== any ->
        Checks = [le_type_check(Arg, Type) | Checks0]
    ; Checks = Checks0
    ),
    type_checks(Rest, Checks0).

%!  literal_arg_types(+Literal, +Templates, -ArgTypes) is semidet.
%
%   Pairs each argument of Literal with its declared type, by positionally
%   matching against the template whose functor/arity match Literal.
literal_arg_types(Literal, Templates, ArgTypes) :-
    compound(Literal),
    functor(Literal, F, A),
    Literal =.. [F | Args],
    member(dict([F | FormalArgs], NTs, _, _, _, _, _, _, _, _), Templates),
    length(FormalArgs, A),
    !,
    maplist(arg_type(NTs), Args, FormalArgs, ArgTypes).

arg_type(NTs, Arg, FormalArg, Arg-Type) :-
    ( member(K-T, NTs), K == FormalArg -> Type = T ; Type = any ).

% A scenario fact with provenance trailers: a plain scenario fact plus its
% provenance record.
% "it is not the case that <fact>, confer "...". " is a negated fact with its
% provenance: without this case it was read as a fact of no template and was lost.
second_pass_scenario_item(Templates, fact_prov(Head0, Trailers0, Full, Start, End), NewItem, M) :-
    ( provenance_split(Full, Templates, Head, Trailers) -> true ; Head = Head0, Trailers = Trailers0 ),
    (   naf_prefix_tokens(Head, Negated), Negated \== []
    ->  second_pass_scenario_item(Templates, negated_fact(Negated, Start, End), NewItem, M)
    ;   second_pass_scenario_item(Templates, fact(Head, Start, End), NewItem, M)
    ),
    (   Trailers == [] -> true
    ;   le_provenance:record_fact_provenance(M, NewItem, Trailers, Start, End)
    ).

% A scenario fact with an image addition: compile as a plain scenario fact,
% then validate and record the image (see record_fact_image/7).
second_pass_scenario_item(Templates, fact_image(Head, URL, UStart, UEnd, Start, End), NewItem, M) :-
    second_pass_scenario_item(Templates, fact(Head, Start, End), NewItem, M),
    record_fact_image(M, NewItem, URL, UStart, UEnd, Start, End).

% "it is not the case that <fact>." in a scenario: le_neg(Fact), which the
% reasoner reads as the fact being false — neither proved nor assumed.
second_pass_scenario_item(Templates, not_the_case(Head, Body, _, Start, End), NewItem, M) :-
    (   ( Head == none ; several_conditions(Body) )
    ->  NewItem = clause(le_negated_conditions_in_scenario, true, Start, End, _),
        le_i18n:le_msg(negated_conditions_in_scenario_desc, [], Desc),
        le_i18n:le_msg(negated_conditions_in_scenario_fix, [], Fix),
        ( nonvar(M) -> assertz(M:le_issue(error, negated_conditions_in_scenario, Desc, Fix, Start, End)) ; true )
    ;   second_pass_scenario_item(Templates, negated_fact(Head, Start, End), NewItem, M)
    ).
second_pass_scenario_item(Templates, negated_fact(Head, Start, End), clause(le_neg(Literal), true, Start, End, _ID), _M) :-
    (   parse_literal(Head, Templates, [], _, Literal, _, true) -> true
    ;   Literal = unknown_template(Head)
    ).

second_pass_scenario_item(Templates, unknown_fact(Head, Start, End), clause(NewHead, NewBody, Start, End, _ID), _M) :-
    (   parse_literal(Head, Templates, [], VMOut, Literal, _, true) ->  
        NewHead = le_unknown(Literal),
        collect_extra_goals(VMOut, ExtraGoals),
        ( ExtraGoals == [] -> NewBody = true ; list_to_conj(ExtraGoals, NewBody) )
        ;   
        NewHead = unknown_template(Head),
        NewBody = true
    ).

second_pass_scenario_item(_Templates, expected_changes(Q, Sets, Start, End), expected_changes(Q, Sets, Start, End), _M).
second_pass_scenario_item(_Templates, expected(QueryName, Answers, Unknowns, Start, End), expected(QueryName, AnswerStrings, UnknownStrings, Start, End), _M) :-
    (   Unknowns == any -> UnknownStrings = any
    ;   maplist(extract_answer_string, Unknowns, UnknownStrings)
    ),
    maplist(extract_answer_string, Answers, AnswerStrings).

% A case search (docs/user/reference/language.md §17.11, le_cases.pl): "which cases
% make it the case that <goal>" (every case in which the goal holds) and "is
% there a case in which <goal>" (one that breaks a property, or none). The goal
% is parsed as any query body.
second_pass_query_item(Templates, query_raw(BodyTokens, Start, End), Item, M) :-
    exclude(is_indent_or_comment, BodyTokens, Clean),
    member(Key-Mode, [cases_query-all, case_exists_query-any]),
    le_i18n:kw_synonym_words(Key, Words),
    match_word_prefix(Words, Clean, _),
    flip_goal_tokens(BodyTokens, Words, GoalTokens),
    GoalTokens \== [], !,
    ( body_first_start(GoalTokens, GStart) -> true ; GStart = Start ),
    second_pass_query_item(Templates, query_raw(GoalTokens, GStart, End), Inner, M),
    item_goal(Inner, Goal),
    Item = query_cases(le_cases(Goal, Mode, _Case), Inner, Start, End).
% A flip query (docs/user/reference/language.md §17.7): "which minimal change to the
% scenario makes it the case that <goal>". The goal is parsed as any query
% body; the query asks le_flip/2 for the minimal change sets that make it hold.
second_pass_query_item(Templates, query_raw(BodyTokens, Start, End), Item, M) :-
    exclude(is_indent_or_comment, BodyTokens, Clean),
    le_i18n:kw_synonym_words(flip_query, Words),
    match_word_prefix(Words, Clean, _),
    flip_goal_tokens(BodyTokens, Words, GoalTokens),
    GoalTokens \== [], !,
    ( body_first_start(GoalTokens, GStart) -> true ; GStart = Start ),
    second_pass_query_item(Templates, query_raw(GoalTokens, GStart, End), Inner, M),
    item_goal(Inner, Goal),
    Item = query_flip(le_flip(Goal, _Changes), Inner, Start, End).
second_pass_query_item(Templates, query_raw(BodyTokens, Start, End), Item, _M) :-
    !,
    (   parse_query_body(BodyTokens, Templates, BodyGoal)
    ->  % A multi-condition query (and / or / not / for all cases), parsed like a
        % rule body. Rendered from its goal (with bindings) when showing answers.
        Item = query_body(BodyGoal, BodyTokens, Start, End)
    ;   query_literal_tokens(BodyTokens, LiteralTokens),
        parse_literal(LiteralTokens, Templates, [], VMOut9, NewHead0, Instance, true)
    ->  collect_extra_goals(VMOut9, ExtraGoals0),
        order_extra_goals_by_source(ExtraGoals0, ExtraGoals),
        query_chain_goal(ExtraGoals, NewHead0, NewHead),
        Item = query_clause(NewHead, LiteralTokens, Instance, Start, End)
    ;   Item = query_clause(unknown_template(BodyTokens, Start, End), BodyTokens, BodyTokens, Start, End)
    ).

% The body tokens after the flip phrase (leading indents/comments skipped,
% the rest kept with its layout).
flip_goal_tokens([T|Ts], Words, Rest) :-
    is_indent_or_comment(T), !,
    flip_goal_tokens(Ts, Words, Rest).
flip_goal_tokens(Tokens, Words, Rest) :-
    match_word_prefix(Words, Tokens, Rest).

item_goal(query_body(G, _, _, _), G).
item_goal(query_clause(G, _, _, _, _), G).

% query_literal_tokens(+BodyTokens, -LiteralTokens): a single-literal query's body
% tokens reparsed as a template instance, so an explicit *variable* becomes a var
% token (as in rule heads and the previous query path) rather than the literal text
% "*the id*". Falls back to the raw (indent/comment-free) tokens if that fails.
query_literal_tokens(BodyTokens, LiteralTokens) :-
    exclude(is_indent_or_comment, BodyTokens, Flat),
    ( phrase(template_instance(LiteralTokens), Flat) -> true ; LiteralTokens = Flat ).
second_pass_query_item(Templates, fact(Head, Start, End), Item, _M) :-
    (   parse_query_body(Head, Templates, BodyGoal)
    ->  Item = query_body(BodyGoal, Head, Start, End)
    ;   parse_literal(Head, Templates, [], VMOut9, NewHead0, Instance, true)
    ->  collect_extra_goals(VMOut9, ExtraGoals0),
        order_extra_goals_by_source(ExtraGoals0, ExtraGoals),
        query_chain_goal(ExtraGoals, NewHead0, NewHead),
        Item = query_clause(NewHead, Head, Instance, Start, End)
    ;   Item = query_clause(unknown_template(Head, Start, End), Head, Head, Start, End)
    ).

% parse_query_body(+Tokens, +Templates, -Goal): succeeds only when the query is a
% multi-condition body — connected with and / or / not the case that / for all
% cases — parsing it exactly as a rule body would. A single template instance
% (the common case) does NOT match here and keeps its query_clause rendering,
% which preserves the exact instance tokens for the answer. parse_body handles the
% multi-line form; parse_inline_body the single-line "a and b" form.
parse_query_body(Tokens, Templates, Goal) :-
    % A single complete template instance takes priority over a connective-based
    % reading. Templates may legitimately contain words like "for", "or", "and"
    % and "under" (e.g. "*an amount* for all relevant claims or losses covered
    % under *a section* ..."); without this guard parse_body would mistake those
    % words for a for/or/under body structure and split the template apart.
    %  An aggregate line ("N is the sum of each I such that", its goal on the
    %  nested lines) is never one template instance, though a template may
    %  match the flattened text by swallowing the aggregate into a place.
    (   body_has_aggregate_line(Tokens) -> true
    ;   \+ single_template_query(Tokens, Templates)
    ),
    % Baseline indent = that of the body's continuation lines (the first indent
    % token), mirroring the N a rule passes to parse_body — needed so that, e.g.,
    % the goal under "it is not the case that" nests correctly.
    ( member(indent(BaseIndent, _), Tokens) -> true ; BaseIndent = 0 ),
    % Mark this as query parsing so a prepositional chain folds constraints-first
    % (parse_node/6), binding shared variables before the main verb is proven.
    setup_call_cleanup(
        assertz(in_query_body_parse),
        (   catch(parse_body(Tokens, BaseIndent, Templates, [], _, G), _, fail), has_query_connective(G)
        ->  Goal = G
        ;   catch(parse_inline_body(Tokens, Templates, [], _, G2), _, fail), has_query_connective(G2)
        ->  Goal = G2
        ),
        retractall(in_query_body_parse)).

% body_has_aggregate_line(+Tokens): some line of the body (the tokens between
% two indent tokens) is an aggregate header ending in "such that".
body_has_aggregate_line(Tokens) :-
    body_token_lines(Tokens, Lines),
    member(Line, Lines),
    is_aggregate(Line, _, _, _), !.

body_token_lines(Tokens, Lines) :-
    exclude([T]>>(T = line_comment(_, _) ; T = multi_comment(_, _)), Tokens, Tokens1),
    body_token_lines_(Tokens1, [], Lines).

body_token_lines_([], Acc, Lines) :- !, line_acc(Acc, [], Lines).
body_token_lines_([indent(_, _)|Ts], Acc, Lines) :- !,
    line_acc(Acc, Rest, Lines), body_token_lines_(Ts, [], Rest).
body_token_lines_([T|Ts], Acc, Lines) :- body_token_lines_(Ts, [T|Acc], Lines).

line_acc([], Rest, Rest) :- !.
line_acc(Acc, Rest, [Line|Rest]) :- reverse(Acc, Line).

% single_template_query(+Tokens, +Templates): the query body, taken whole, is a
% single instance of ONE defined template (matched directly, without prepositional
% chaining). Used to veto connective parsing so a template whose fixed words happen
% to include connective-like words ("for", "or", "under", ...) is not torn apart.
%
% Only a *direct* single-template match qualifies: a chained match (a main template
% plus one or more prepositional phrases, e.g. "we will make X under Y in respect of
% Z") must keep the connective/body path so its prepositional goals are captured and
% folded — it is not a single template.
single_template_query(Tokens, Templates) :-
    query_literal_tokens(Tokens, LiteralTokens),
    exclude(is_indent_or_comment, LiteralTokens, CleanTokens),
    % Reject a prepositional chain (a main template plus one or more prepositional
    % phrases): match_template_with_chaining only succeeds when such a chain exists,
    % and those chains must stay on the connective/body path so their prepositional
    % goals are folded into the rendered answer.
    \+ catch(match_template_with_chaining(CleanTokens, Templates, [], _, _, _, true, 0), _, fail),
    maplist(extract_simple_word, CleanTokens, Words),
    % Some ONE template matches the whole body directly, and the body contains no
    % genuine body-level connective (and / or / "it is not the case that" / "for all
    % cases ...") that the template does not itself carry as fixed words. A free
    % connective means the single-template match could only succeed by swallowing it
    % into a variable — the query is really a multi-condition body, so leave it alone.
    member(dict(FunctorArgs, _NTs, WordsAndVars, _S, _E, NIW, _G, _O, _P, _U), Templates),
    \+ (FunctorArgs = [le_is|_]),
    contains_subsequence(NIW, Words),
    % The template's fixed words are the non-variable atoms of its pattern (NIW drops
    % "ignorable" words like "and"/"or", so it can't tell a fixed "or" from a
    % connective one — WordsAndVars keeps them).
    include(atom, WordsAndVars, FixedWords),
    \+ body_has_free_connective(Words, FixedWords),
    \+ ( le_i18n:kw_synonym_words(according_to, AccWords),
         append(_, AccTail, Words), append(AccWords, [_|_], AccTail),
         \+ ( append(_, FT, FixedWords), append(AccWords, _, FT) ) ),
    copy_term(WordsAndVars, WordsAndVarsCopy),
    catch(match_instance_to_template(CleanTokens, WordsAndVarsCopy, [], _, Templates, true, 0), _, fail),
    !.

% body_has_free_connective(+Words, +FixedWords): the body word list contains a
% body-level connective keyword/phrase that is NOT among the matched template's fixed
% words. Such a connective would have to be captured inside a template variable for a
% single-template match to succeed, which means the query is a genuine multi-
% condition body (and / or / negation / for-all) rather than one template instance.
body_has_free_connective(Words, FixedWords) :-
    (   member(W, Words), le_i18n:class_member(and, W), \+ memberchk(W, FixedWords)
    ;   member(W, Words), le_i18n:class_member(or, W), \+ memberchk(W, FixedWords)
    ;   member(W, Words), le_i18n:class_member(unless, W), \+ memberchk(W, FixedWords)
    ;   naf_marker_subseq(Sub), contig_subseq(Sub, Words), \+ contig_subseq(Sub, FixedWords)
    ;   forall_marker_subseq(Sub), contig_subseq(Sub, Words), \+ contig_subseq(Sub, FixedWords)
    ), !.

% The distinctive inner words of a negation phrase (English: [not, the, case]
% from "it is not the case that") — each synonym minus a leading pronoun+copula
% and the trailing meta marker, falling back to the whole phrase when short.
naf_marker_subseq(Sub) :-
    le_i18n:kw_synonym_words(not_the_case, Words),
    marker_core(Words, Sub).

% The distinctive prefix of a for-all phrase (English: [for, all, cases]).
forall_marker_subseq(Sub) :-
    le_i18n:kw_synonym_words(forall, Words),
    ( length(Sub, 3), append(Sub, _, Words) -> true ; Sub = Words ).

marker_core(Words, Core) :-
    length(Words, L),
    (   L =< 3 -> Core = Words
    ;   append(Core0, [Last], Words),
        ( le_i18n:class_member(meta_marker, Last) -> ToTrim = Core0 ; ToTrim = Words ),
        length(ToTrim, TL),
        ( TL > 3 -> N is TL - 3, length(Drop, N), append(Drop, Core, ToTrim) ; Core = ToTrim )
    ).

% contig_subseq(+Sub, +List): Sub occurs as a contiguous block within List.
contig_subseq(Sub, List) :- append(_, Tail, List), append(Sub, _, Tail), !.

has_query_connective(le_at(G, _, _)) :- !, has_query_connective(G).
has_query_connective(and(_, _)).
has_query_connective((_ , _)).
has_query_connective(or(_, _)).
has_query_connective((_ ; _)).
has_query_connective(not(_)).
has_query_connective(forall(_, _)).
%   `<condition> according to <scope>` (§17.5) is a body structure: read as
%   one literal, the scope was dropped and the query answered unscoped.
has_query_connective(le_scoped(_, _)).
%   An aggregate (`N is the sum of each I such that` over its nested lines) is
%   a body structure too: read as one literal it falls to the generic `is`.
has_query_connective(G) :-
    compound(G), G =.. [Op, [each|_], _, _],
    memberchk(Op, [sum, count, average, min, max, list]).

second_pass_query_item(Templates, rule(Head, BodyTokens, Indent, Start, End, ID), query_clause(NewHead, Head, BodyTokens, Instance, Indent, Start, End, ActualID), _M) :-
    (var(ID) -> format(atom(ActualID), 'rule_~w', [Start]) ; ActualID = ID),
    ( parse_literal(Head, Templates, [], VM1, NewHead0, Instance, true) -> 
        parse_body(BodyTokens, Indent, Templates, VM1, VMOut10, Body0),
        collect_extra_goals(VMOut10, ExtraGoals),
        ( ExtraGoals == [] -> NewHead = and(NewHead0, Body0) ; append([NewHead0 | ExtraGoals], [Body0], AllGoals), list_to_conj(AllGoals, NewHead) )
        ; 
        NewHead = unknown_template(Head, Start, End), Instance = Head,
        parse_body(BodyTokens, Indent, Templates, [], _VMOut11, _Body)
    ).

extract_answer_string(Tokens, string(String, loc(Start, End))) :-
    Tokens = [First|_],
    get_token_start(First, Start),
    last(Tokens, Last),
    get_token_end(Last, End),
    le_kbs:canonical_string(Tokens, String).

match_is_a(Parts, Type, SuperType, VMIn, VMOut, AllowVars) :-
    exclude(is_indent_or_comment, Parts, CleanParts),
    match_is_a(CleanParts, Type, SuperType, _, _, VMIn, VMOut, AllowVars).

match_is_a(Parts, Type, SuperType, TypeAtom, SuperTypeAtom, VMIn, VMOut, AllowVars) :-
    maplist(extract_simple_word, Parts, Words),
    once((
        le_i18n:kw_synonym_words(is_a, IsAWords),
        append(TypeWords, Tail, Words),
        append(IsAWords, SuperTypeWords, Tail)
    )),
    TypeWords \== [], SuperTypeWords \== [],
    % Find the corresponding tokens for TypeWords and SuperTypeWords: the word
    % list is elementwise-derived from Parts, so the split positions coincide.
    length(TypeWords, TL), length(TypeTokens, TL),
    length(IsAWords, IL), length(MidTokens, IL),
    append(TypeTokens, MidPlus, Parts),
    append(MidTokens, SuperTypeTokens, MidPlus),
    !,
    extract_value_from_parts(TypeTokens, Type, VMIn, VM1, [], false, AllowVars, 0),
    extract_name_type(TypeWords, TypeAtom, _),
    extract_name_type(SuperTypeWords, SuperTypeAtom, _),
    % The supertype after "is a" is the named type itself (a constant), UNLESS it
    % is written as an explicit variable reference — "... is a the type", "... is
    % a which other thing", an all-caps id, etc. (anything extract_var_name/2
    % recognises). A bare type word must NOT co-refer with a same-named variable
    % already in scope: "the dragon is a dragon" is is_a(Dragon, dragon), not
    % is_a(Dragon, Dragon).
    ( extract_var_name(SuperTypeWords, _) ->
        extract_value_from_parts(SuperTypeTokens, SuperType, VM1, VMOut, [], false, AllowVars, 0)
    ;   SuperType = SuperTypeAtom, VMOut = VM1
    ).

extract_words_to_value(Words, Value, VMIn, VMOut, AllowVars) :-
    (   AllowVars == true, extract_var_name(Words, Name) ->  
            unify_with_vmap(Name, Value, VMIn, VMOut, true)
        ; Words = [Value], (number(Value) ; string(Value)) ->  
            VMOut = VMIn
        ; reconstruct_name_acc(Words, Value),
          VMOut = VMIn
    ).

parse_literal(Tokens, Templates, VMIn, VMOut, Literal, Instance) :-
    parse_literal(Tokens, Templates, VMIn, VMOut, Literal, Instance, true).

%!  maybe_record_synonym_use(+Templates, +Literal, +Instance, +Start, +End) is det.
%
%   If the goal Literal was written (at source range Start-End) with a SYNONYM
%   surface form rather than its main template, record it so explanations can later
%   render the goal with the form actually written. Instance is the matched
%   template's words with this goal's argument variables in place; comparing its
%   word skeleton (arg positions blanked to '$v') against the main template's tells
%   us whether a synonym was used. A no-op when the main form was used, when there
%   are no alternative forms, or when not compiling a KB module.
maybe_record_synonym_use(Templates, Literal, Instance, Start, End) :-
    ( le_kbs:current_compiling_module(M), M \== (-), nonvar(M) -> true ; M = (-) ),
    maybe_record_synonym_use(M, Templates, Literal, Instance, Start, End).

% Explicit-module variant, for the (later) scenario second pass where the current
% compiling module is no longer set but the target module is passed in.
maybe_record_synonym_use(M, Templates, Literal, Instance, Start, End) :-
    (   nonvar(M), M \== (-),
        nonvar(Literal), is_list(Instance),
        functor(Literal, F, A),
        primary_template_wv(Templates, F, A, PrimaryWV),
        wv_skeleton_with_args(Instance, Literal, InstanceSkel),
        wv_skeleton(PrimaryWV, PrimarySkel),
        InstanceSkel \== PrimarySkel
    ->  ( M:le_synonym_at(Start, End, InstanceSkel) -> true
        ; assertz(M:le_synonym_at(Start, End, InstanceSkel)) )
    ;   true
    ).

% The MAIN template's WordsAndVars for predicate F/A, from the in-memory template
% list. A synonym dict shares the main's FunctorArgs but keeps the synonym's own
% words, so the main is the dict whose OWN words derive the functor F (default
% rendering, item_to_instance, likewise uses this first/main dict).
primary_template_wv(Templates, F, A, WV) :-
    atom(F), integer(A),
    nb_current(le_primary_templates, primary(T0, Index)),
    same_term(T0, Templates), !,
    rb_lookup(F/A, WV0, Index),
    WV = WV0.
primary_template_wv(Templates, F, A, WV) :-
    once(( member(Dict, Templates),
           dict_fa_wv(Dict, [F|Args], WV0),
           length(Args, A),
           wv_functor(WV0, F) )),
    WV = WV0.

%   The main template of every F/A of Templates, found in one walk of the
%   list and kept (in a backtrackable global variable, noted by second_pass/3
%   outside the literals' alternatives) for that very list: the walk for
%   each literal was a fifth of the time of loading a workbook's twin (2,000
%   templates, 29,000 literals). Each entry is the first dict of F/A whose
%   words derive F, the one the walk above finds.
primary_template_index(Templates) :-
    (   is_list(Templates)
    ->  rb_new(I0),
        foldl(primary_template_entry, Templates, I0, Index),
        b_setval(le_primary_templates, primary(Templates, Index))
    ;   true
    ).

primary_template_entry(Dict, I0, I) :-
    (   dict_fa_wv(Dict, FA, WV0),
        nonvar(FA), FA = [F|Args], atom(F), is_list(Args),
        length(Args, A),
        \+ rb_lookup(F/A, _, I0),
        wv_functor(WV0, F)
    ->  rb_insert_new(I0, F/A, WV0, I)
    ;   I = I0
    ).

dict_fa_wv(dict(FA, _, WV, _, _, _, _, _, _, _), FA, WV) :- !.
dict_fa_wv(dict(FA, _, WV, _, _, _, _, _, _), FA, WV) :- !.
dict_fa_wv(dict(FA, _, WV, _, _, _, _), FA, WV) :- !.
dict_fa_wv(dict(FA, _, WV), FA, WV).

% wv_functor(+WordsAndVars, -Functor): the functor derived from the literal words
% (the atoms), joined with '_' — matching extract_functor/2 over the template.
wv_functor(WV, Functor) :-
    include(atom, WV, Words),
    Words \== [],
    template_functor(Words, Functor).

% wv_skeleton(+WordsAndVars, -Skeleton): each variable becomes '$v', each atom is
% kept, so two surface forms compare equal iff they share the same words in the
% same layout.
wv_skeleton([], []).
wv_skeleton([X|Xs], [S|Ss]) :- ( var(X) -> S = '$v' ; S = X ), wv_skeleton(Xs, Ss).

% Like wv_skeleton but for a matched Instance whose argument slots hold Literal's
% arguments (possibly bound to constants): those positions are blanked to '$v' too.
wv_skeleton_with_args(Instance, Literal, Skel) :-
    Literal =.. [_|Args],
    maplist(skeleton_elem(Args), Instance, Skel).

skeleton_elem(Args, X, '$v') :- ( var(X) ; member_eq(X, Args) ), !.
skeleton_elem(_, X, X).

member_eq(X, [Y|_]) :- X == Y, !.
member_eq(X, [_|Ys]) :- member_eq(X, Ys).

comparison_of_names(L) :-
    compound(L), L =.. [F, A, B], memberchk(F, [le_lt, le_le, le_gt, le_ge]),
    ( name_side(A) ; name_side(B) ), !.
name_side(X) :- atom(X), \+ atom_number(X, _).

parse_literal(Tokens, Templates, VMIn, VMOut, Literal, Instance, AllowVars) :-
    exclude(is_indent_or_comment, Tokens, CleanTokens),
    ( le_kbs:do_log -> maplist(extract_simple_word, CleanTokens, Words), print_message(informational,'Parsing literal: ~w~n' - [Words]); true),
    (   parse_literal_template(CleanTokens, Templates, VMIn, VM0, L0, I0, AllowVars)
    ->  (   %  a comparison of names ("die Antwort auf Unterschrift liegt"
            %  before "für den Fall ein Wahrheitswert ist", from the built-in
            %  "{1} liegt vor {2}") where a declared template reads the
            %  sentence with its verb moved back: the template (German, a
            %  label "Unterschrift liegt vor" in a verb-final condition)
            comparison_of_names(L0),
            verb_moved_tokens(front, CleanTokens, Moved0),
            parse_literal_template(Moved0, Templates, VMIn, VM1, L1, I1, AllowVars),
            \+ comparison_of_names(L1)
        ->  VMOut = VM1, Literal = L1, Instance = I1
        ;   VMOut = VM0, Literal = L0, Instance = I0
        )
    ;   %  the verb of the template at another place (German): a template
        %  first, with the places tried from the front
        verb_moved_tokens(front, CleanTokens, Moved),
        parse_literal_template(Moved, Templates, VMIn, VMOut, Literal, Instance, AllowVars)
    ->  true
    ;   parse_literal_generic(CleanTokens, Templates, VMIn, VMOut, Literal, Instance, AllowVars)
    ->  true
    ;   %  the generic forms ("X ist ein Y", "X ist Y") with the verb moved:
        %  the places tried from the back, since what follows the verb there
        %  is short ("wenn der Preis von dem Auto 5 ist")
        verb_moved_tokens(back, CleanTokens, Moved),
        parse_literal_generic(Moved, Templates, VMIn, VMOut, Literal, Instance, AllowVars)
    ->  true
    ),
    ( literal_parsed_hook(CleanTokens, Literal, Instance) -> true ; true ),
    ( le_kbs:do_log -> print_message(informational,'  Succeeded: ~w~n' - [Literal]); true).

%!  verb_moved_tokens(+From, +Tokens, -Moved) is nondet.
%
%   In a language whose verb changes its place (languages.csv, `word_order`
%   is `verb_moves`: German), a sentence that matches no template as it is
%   written is tried with one word moved. A template is written as a main
%   clause, with its verb in the second place: "*eine Person* wurde in
%   *einem Ort* geboren", "das Feuer wird bekämpft". Two other orders are
%   correct German and say the same:
%   - the verb last, in a subordinate clause: "wenn die Person in dem Ort
%     geboren wurde", "es ist nicht der Fall, dass die Person Brokkoli mag".
%     Moved is Tokens with the last word put back at an earlier place;
%   - the verb first, after a word that takes the first place: "dann wird das
%     Feuer bekämpft". Moved is Tokens with the first word put at a later
%     place.
%   From says where the places are tried first: `front` or `back`. A verb in
%   two parts that is written as one word at the end ("teilnimmt" for
%   "nimmt … teil") is not found.
verb_moved_tokens(From, Tokens, Moved) :-
    le_i18n:le_active_language(Lang),
    catch(le_i18n:language_param(Lang, word_order, verb_moves), _, fail),
    length(Tokens, N), N >= 3,
    (   append(Front, [Last], Tokens), is_word_token(Last),
        split_at(From, Front, Before, After), Before \== [], After \== [],
        verb_place(Before),
        append(Before, [Last|After], Moved)
    ;   %  a verb in two parts, one word at the end of the clause: "die
        %  Erklärung dem Empfänger zugeht" for "… geht dem Empfänger zu",
        %  "… die Erklärung zurückweist" for "… weist die Erklärung zurück"
        append(Front, [Last], Tokens),
        separable_verb(Lang, Last, Verb, Prefix),
        split_at(From, Front, Before, After), Before \== [],
        verb_place(Before),
        append(After, [Prefix], Tail),
        append(Before, [Verb|Tail], Moved)
    ;   Tokens = [First|Rest], is_word_token(First),
        split_at(From, Rest, Before, After), Before \== [],
        verb_place(Before),
        append(Before, [First|After], Moved),
        Moved \== Tokens
    ).

%   The verb never stands inside a noun phrase: not directly after an
%   article ("ein | Zahler") or after a word that tells two variables apart
%   ("ein zweiter | Zahler"). Without this, "ein Zahler einen Betrag an einen
%   Empfänger überweist" was first tried as "ein überweist Zahler …", and
%   the template took "ein" and "Zahler einen Betrag" for its two values.
%   Nor inside a list in square brackets: "die Wahl von dem Ding unter
%   [obst, fahrzeug] die Kategorie ist" had been tried as "… unter [ ist
%   obst, fahrzeug] …", and the template took "[" for the list.
verb_place(Before) :-
    last(Before, T),
    \+ noun_phrase_opener(T),
    \+ open_bracket(Before).

open_bracket(Tokens) :-
    foldl([T, D0, D]>>(   bracket_token(T, '[') -> D is D0 + 1
                      ;   bracket_token(T, ']') -> D is D0 - 1
                      ;   D = D0 ), Tokens, 0, Depth),
    Depth > 0.

bracket_token(punctuation(B, _), B).
bracket_token(punct(B, _), B).
bracket_token(punct(B), B).

noun_phrase_opener(T) :-
    ( T = word(W, _) ; T = word(W) ), atom(W),
    (   le_i18n:class_member(article, W)
    ;   le_i18n:class_member(qualifier, W)
    ;   le_i18n:class_member(determiner_definite, W)
    ;   le_i18n:class_member(each, W)
    ;   le_i18n:class_member(wh_var, W)
    ;   %  nor directly after a preposition ("der Kontostand von | Bob")
        le_i18n:class_member(connective_heuristic, W),
        \+ le_i18n:class_member(copula, W)
    ), !.

is_word_token(word(_, _)).
is_word_token(word(_)).

%   Token is a word that begins with the first part of a verb in two parts
%   (languages.csv, `separable_prefixes`): Verb and Prefix are the two parts.
separable_verb(Lang, word(W, Loc), word(V, Loc), word(P, Loc)) :-
    atom(W),
    catch(le_i18n:language_param(Lang, separable_prefixes, Prefixes), _, fail),
    member(P, Prefixes),
    atom_concat(P, V, W),
    atom_length(V, L), L >= 3.

%   Before and After make up List; the shortest Before first (front) or the
%   longest Before first (back).
split_at(front, List, Before, After) :- append(Before, After, List).
split_at(back, List, Before, After) :-
    findall(B-A, append(B, A, List), Splits),
    reverse(Splits, Rev),
    member(Before-After, Rev).

%   A sentence as an instance of a declared template (parse_literal_template/7),
%   or, when it is none, as one of the two generic forms: "X is a Y" and
%   "X is Y" (parse_literal_generic/7).
parse_literal_real(Tokens, Templates, VMIn, VMOut, Literal, Instance, AllowVars) :-
    (   parse_literal_template(Tokens, Templates, VMIn, VMOut, Literal, Instance, AllowVars)
    ->  true
    ;   parse_literal_generic(Tokens, Templates, VMIn, VMOut, Literal, Instance, AllowVars)
    ).

parse_literal_template(Tokens, Templates, VMIn, VMOut, Literal, Instance, AllowVars) :-
    maplist(extract_simple_word, Tokens, Words),
    (   % First try chained matching: a non-prepositional template consumes a prefix,
        % then one or more prepositional templates chain to the suffix, with their
        % leading argument bound to a type-compatible variable from the previous part.
        match_template_with_chaining(Tokens, Templates, VMIn, VMOut, Literal, Instance, AllowVars, 0) -> true
        ;
        % Meta templates first (see candidate_template/3): a 'that'-marked slot
        % must be the outer literal, not get absorbed into another template's slot.
        candidate_template(Templates, Words, dict(FunctorArgs, _NTs, WordsAndVars, _Start, _End, _NIW, _Globals, _Opposite, _Prep, _Unknown)),
        \+ (FunctorArgs = [le_is|_]),
        copy_term(dict(FunctorArgs, WordsAndVars), dict(FunctorArgsCopy, WordsAndVarsCopy)),
        match_instance_to_template(Tokens, WordsAndVarsCopy, VMIn, VMOut0, Templates, AllowVars, 0),
        Literal =.. FunctorArgsCopy,
        Instance = WordsAndVarsCopy,
        ( post_parse_literal_hook(WordsAndVarsCopy, Literal, VMOut0, VMOut) -> true ; VMOut = VMOut0 ) -> true
    ).

parse_literal_generic(Tokens, Templates, VMIn, VMOut, Literal, Instance, AllowVars) :-
    %  A sentence that ends with a comma is no "X ist Y": German "wenn das
    %  Ding verfügbar ist," (a list of conditions with commas) was read as
    %  "das Ding verfügbar" is ",". Left unread, it is reported
    %  (le_verifier, unread_condition).
    \+ ( last(Tokens, Last), tokenizer:comma_token(Last) ),
    (   match_is_a(Tokens, Type, SuperType, VMIn, VMOut, AllowVars) ->
        Literal = is_a(Type, SuperType),
        ( le_i18n:kw_main_words(is_a, IsAWords) -> true ; IsAWords = [is, a] ),
        append([Type|IsAWords], [SuperType], Instance)
        ;
        % Fallback to le_is
        member(dict([le_is, V1, V2], _NTs2, WordsAndVars, _Start2, _End2, _NIW2, _Globals2, _Opposite2, _Prep2, _Unknown2), Templates),
        copy_term(dict([le_is, V1, V2], WordsAndVars), dict([le_is, V1Copy, V2Copy], WordsAndVarsCopy)),
        match_instance_to_template(Tokens, WordsAndVarsCopy, VMIn, VMOut, Templates, AllowVars, 0),
        %  (nor with a comma at the edge of a value: with the verb moved,
        %  the same sentence was "Ding … verfügbar" is ", das")
        \+ ( member(V, [V1Copy, V2Copy]), atom(V),
              ( sub_atom(V, 0, 1, _, ',') ; sub_atom(V, _, 1, 0, ',') ) )
        -> Literal = le_is(V1Copy, V2Copy), Instance = WordsAndVarsCopy
    ).


contains_subsequence([], _).
contains_subsequence([W|Ws], Words) :-
    memberchk(W, Words),
    find_word_after(W, Words, Rest), !,
    contains_subsequence(Ws, Rest).

find_word_after(W, [W|Rest], Rest) :- !.
find_word_after(W, [_|Words], Rest) :- find_word_after(W, Words, Rest).

% Simple Expression Parser
parse_expression(Parts, VMIn, VMOut, Templates, Expr, AllowVars) :-
    % Optimization: only try parsing as expression if it looks like one — it
    % contains an arithmetic operator, or a known arithmetic function (so a bare
    % "ceiling(...)" without a surrounding operator is still recognised).
    (   (   member(Part, Parts), (Part = punct(Op, _) ; Part = punctuation(Op, _)), member(Op, ['+', '-', '*', '/', '(', ')', '=', '>', '<', '>=', '<=', '=<', '==', '!='])
        ;   member(FPart, Parts), (FPart = word(Fn, _) ; FPart = word(Fn)), ( is_arith_function(Fn) ; is_arith_function2(Fn) ; Fn == mod )
        ) ->
            exclude(is_indent_or_comment, Parts, CleanParts),
            maplist(part_to_token, CleanParts, Tokens),
            phrase(expr_logic(Expr, VMIn, VMOut, Templates, AllowVars), Tokens)
        ; fail
    ).

% Unary arithmetic functions that may appear in an expression, applied to a
% parenthesised argument, e.g. "ceiling(the amount / a multiple)". They are
% evaluated by Prolog's is/2 at solve time (see le_is in the reasoner).
is_arith_function(ceiling).
is_arith_function(floor).
is_arith_function(round).
is_arith_function(truncate).
is_arith_function(integer).
is_arith_function(abs).
is_arith_function(sign).
is_arith_function(sqrt).

% Binary arithmetic functions, applied to two bracketed arguments separated by
% a comma: `min(the cost of repair, the market value)`. They are what the
% amount phrases of an insurance wording compile to (`up to`, `less`,
% `whichever is the less`, `the least of the following`; language.md §7) and
% they are evaluated by is/2, in the reasoner and in LPS alike. A program that
% uses `min` or `max` as an ordinary word keeps it: only a word followed by a
% bracket is the function (operand_token//1).
is_arith_function2(min).
is_arith_function2(max).

is_indent_or_comment(indent(_, _)).
is_indent_or_comment(line_comment(_, _)).
is_indent_or_comment(multi_comment(_, _)).

is_operator(W) :- member(W, ['+', '-', '*', '/', '(', ')', '=', '>', '<', '>=', '<=', '=<', '==', '!=', mod]).

% multi_word_var(Words) parses a sequence of words that form a multi-word variable.
multi_word_var([W|Rest]) --> 
    [word(W, _)], { \+ is_reserved(W), \+ is_operator(W) },
    (multi_word_var(Rest) ; { Rest = [] }).

% part_to_token(Part, Token) converts various part terms into a uniform token structure.
part_to_token(word(W), word(W, loc(0,0))).
part_to_token(number(N), number(N, loc(0,0))).
part_to_token(punct(P), punctuation(P, loc(0,0))).
part_to_token(word(W, L), word(W, L)).
part_to_token(number(N, L), number(N, L)).
part_to_token(punct(P, L), punctuation(P, L)).
part_to_token(punctuation(P, L), punctuation(P, L)).
part_to_token(expr(E), expr(E)).

% expr_logic(Expr, ...) parses an arithmetic expression with addition and subtraction.
expr_logic(E, VMIn, VMOut, T, AllowVars) --> 
    term_logic(T1, VMIn, VM1, T, AllowVars), 
    expr_tail(T1, E, VM1, VMOut, T, AllowVars).

expr_tail(T1, E, VM1, VMOut, T, AllowVars) --> 
    [punctuation(Op, _)], { member(Op, ['+', '-']) }, 
    term_logic(T2, VM1, VM2, T, AllowVars), 
    { E1 =.. [Op, T1, T2] }, 
    expr_tail(E1, E, VM2, VMOut, T, AllowVars).
expr_tail(E, E, VM, VM, _, _) --> [].

% term_logic(Term, ...) parses an arithmetic term with multiplication and division.
term_logic(T, VMIn, VMOut, Ts, AllowVars) --> 
    factor_logic(F1, VMIn, VM1, Ts, AllowVars), 
    term_tail(F1, T, VM1, VMOut, Ts, AllowVars).
term_tail(F1, T, VMIn, VMOut, Ts, AllowVars) --> 
    mul_operator(Op),
    factor_logic(F2, VMIn, VM1, Ts, AllowVars), 
    { T1 =.. [Op, F1, F2] }, 
    term_tail(T1, T, VM1, VMOut, Ts, AllowVars).
term_tail(T, T, VM, VM, _, _) --> [].

% The multiplicative operators: `*`, `/`, integer division `//` (written as two
% slashes, which the tokenizer splits) and `mod`. Integer division and modulo
% are what EVM arithmetic is made of (fixed point in 1e18 units), and without
% them every such rule had to call Prolog (InsurLE2/docs/
% InsurLE2/docs/migration/roadmap.md, E4). All four are evaluated by is/2.
mul_operator('//') --> [punctuation('/', loc(_, E))], [punctuation('/', loc(E, _))], !.
mul_operator(Op) --> [punctuation(Op, _)], { member(Op, ['*', '/']) }.
mul_operator(mod) --> [word(mod, _)].

% factor_logic(Factor, ...) parses an arithmetic factor (parenthesized expression, variable, or number).
factor_logic(F, VMIn, VMOut, Ts, AllowVars) --> [punctuation('(', _)], expr_logic(F, VMIn, VMOut, Ts, AllowVars), [punctuation(')', _)].
% Unary function application: a function name followed by its parenthesised
% argument, which is either a pre-grouped expr(...) token or explicit "( ... )".
factor_logic(F, VMIn, VMOut, Ts, AllowVars) -->
    [word(Fn, _)], { is_arith_function(Fn) },
    function_arg(Arg, VMIn, VMOut, Ts, AllowVars),
    { F =.. [Fn, Arg] }.
factor_logic(F, VMIn, VMOut, Ts, AllowVars) -->
    [word(Fn, _)], { is_arith_function2(Fn) },
    function_args2(A, B, VMIn, VMOut, Ts, AllowVars), !,
    { F =.. [Fn, A, B] }.
factor_logic(F, VMIn, VMOut, Ts, AllowVars) --> [expr(E)], { parse_expression(E, VMIn, VMOut, Ts, F, AllowVars) }.
% A declared function written without its last place (§2.4), or a constant
% (§2.3), as an operand: `the price of a cup with capacity 200 ml + 5`. The
% operand is the whole run of words and numbers up to the next operator, so
% the function binds tighter than any operator, as a call does in most
% programming languages. Before the variable branch, which would otherwise
% read `the fee` as a fresh variable named fee; but a phrase that names a
% variable the rule already has stays that variable, as in
% extract_value_from_parts/8.
factor_logic(F, VMIn, VMOut, Ts, AllowVars) -->
    operand_run(Parts),
    {   maplist(extract_simple_word, Parts, Words),
        (   extract_var_name(Words, Name0), member_var_name(Name0, _, VMIn)
        ->  phrase_read_as_variable_warning(Parts, Words, Name0, Ts, VMIn, AllowVars, 0),
            fail
        ;   true
        ),
        (   check_global_abbreviation(Words, Ts, F, VMIn, VMOut) -> true
        ;   Parts = [_, _|_],
            check_function_application(Parts, Ts, F, VMIn, VMOut, AllowVars, 0)
        )
    }.
factor_logic(V, VMIn, VMOut, _, true) -->
    multi_word_var(Words),
    { Words \== [],
      (   extract_var_name(Words, Name) 
      ->  unify_with_vmap(Name, V, VMIn, VMOut, true)
      ;   reconstruct_name_acc(Words, Name),
          member_var_name(Name, V, VMIn),
          VMOut = VMIn
      )
    }.
factor_logic(W, VM, VM, _, false) --> [word(W, _)], { is_proper_name_atom(W) }.
factor_logic(N, VM, VM, _, _) --> [number(N, _)].
factor_logic(_, VM, VM, _, _) --> [_], { fail }.

% operand_run(-Parts): the longest run (one word only for a constant) of words,
% numbers and texts that holds no operator, beginning with a word. After that
% word the run takes a bracketed group whole, since it is a place of the
% function: `the double of (the fee + 1) - 1`. Deterministic: an operand is
% never a part of a run, so that `the price of a cup with capacity 200 ml` is
% not also tried as `the price of a cup`.
operand_run([P1|Ps]) -->
    [P1], { P1 = word(_, _), operand_token(P1, [P1], []) },
    operand_tokens(Ps).

operand_tokens(Ps) --> operand_run_token(P), !, { flatten_group(P, Ps, Ps1) }, operand_tokens(Ps1).
operand_tokens([]) --> [].

operand_run_token(P) --> operand_token(P), !.
operand_run_token(expr(E)) --> [expr(E)], !.
operand_run_token(group(G)) --> [punctuation('(', L)], bracket_group(1, Inner), { G = [punctuation('(', L)|Inner] }.

bracket_group(D, [T|Ts]) -->
    [T],
    {   T = punctuation('(', _) -> D1 is D + 1
    ;   T = punctuation(')', _) -> D1 is D - 1
    ;   D1 = D
    },
    ( { D1 =:= 0 } -> { Ts = [] } ; bracket_group(D1, Ts) ).

flatten_group(group(G), Ps, Tail) :- !, append(G, Tail, Ps).
flatten_group(P, [P|Tail], Tail).

operand_token(word(W, L)) -->
    [word(W, L)], { W \== mod, \+ is_arith_function(W) },
    (   { is_arith_function2(W) } -> \+ function_bracket_ahead ; [] ).
operand_token(number(N, L)) --> [number(N, L)].
operand_token(string(S, L)) --> [string(S, L)].

function_bracket_ahead --> [expr(_)].
function_bracket_ahead --> [punctuation('(', _)].

% function_arg(Arg, ...) parses the parenthesised argument of a unary function,
% accepting either a pre-grouped expr(...) token or explicit "( ... )".
function_arg(Arg, VMIn, VMOut, Ts, AllowVars) -->
    [expr(E)], !, { parse_expression(E, VMIn, VMOut, Ts, Arg, AllowVars) }.
function_arg(Arg, VMIn, VMOut, Ts, AllowVars) -->
    [punctuation('(', _)], expr_logic(Arg, VMIn, VMOut, Ts, AllowVars), [punctuation(')', _)].

% function_args2(A, B, ...) parses the two bracketed arguments of a binary
% function: a pre-grouped expr(...) token split at its comma, or explicit
% "( ... , ... )".
function_args2(A, B, VMIn, VMOut, Ts, AllowVars) -->
    [expr(E)], !,
    {   exclude(is_indent_or_comment, E, E1),
        maplist(part_to_token, E1, Tokens),
        append(TA, [punctuation(',', _)|TB], Tokens),
        TA \== [], TB \== [],
        balanced_tokens(TA), balanced_tokens(TB),
        phrase(expr_logic(A, VMIn, VM1, Ts, AllowVars), TA),
        phrase(expr_logic(B, VM1, VMOut, Ts, AllowVars), TB)
    }.
function_args2(A, B, VMIn, VMOut, Ts, AllowVars) -->
    [punctuation('(', _)],
    expr_logic(A, VMIn, VM1, Ts, AllowVars), [punctuation(',', _)],
    expr_logic(B, VM1, VMOut, Ts, AllowVars), [punctuation(')', _)].

balanced_tokens(Ts) :- balanced_tokens(Ts, 0).
balanced_tokens([], 0).
balanced_tokens([T|Ts], D) :-
    (   T = punctuation('(', _) -> D1 is D + 1
    ;   T = punctuation(')', _) -> D1 is D - 1, D1 >= 0
    ;   D1 = D
    ),
    balanced_tokens(Ts, D1).

member_var_name(Name, V, VM) :-
    normalize_var_name(Name, Norm),
    vm_member(Norm, V, VM).

is_hyphenated_id(-(V, N), VM) :-
    number(N),
    var(V),
    \+ (member(_-V1, VM), V1 == V).

%!  definite_hyphenated_name(+Words, +Parts) is semidet.
%
%   True for a definite description whose tokens contain a hyphen written with
%   no space on either side, as in "le Royaume-Uni": that is a compound name,
%   not a subtraction. Source positions are what tells the two apart, since
%   arithmetic between named ids is written with spaces or without an article
%   ("VR = (ET-P)/PAYG"), so such a phrase is kept out of the expression branch
%   of extract_value_from_parts/8 and named as a constant instead.
definite_hyphenated_name(Words, Parts) :-
    definite_phrase(Words),
    append(_, [Prev, Hyphen, Next | _], Parts),
    ( Hyphen = punctuation(-, _) ; Hyphen = punct(-, _) ),
    token_span(Hyphen, HStart, HEnd),
    token_span(Prev, _, HStart),
    token_span(Next, HEnd, _),
    !.

token_span(Token, Start, End) :- compound(Token), arg(2, Token, loc(Start, End)).


% Structured Body Parsing

parse_body(Tokens, Indent, Templates, VMIn, VMOut, StructuredBody) :-
    first_line_indent(Tokens, Indent, Indent1),
    once(tokens_to_lines(Tokens, Indent1, Lines)), % removing this once(..) causes nontermination in moreExamples/domains/tax/sbpp_0.le
    (   lines_to_tree(Tokens, Lines, Templates, VMIn, VMOut, StructuredBody) ->  
        ( le_kbs:do_log -> print_message(informational,'  Body succeeded~n'); true)
        ;   
        ( le_kbs:do_log -> print_message(informational,'  Body failed to parse~n'); true), fail
    ).

%!  first_line_indent(+Tokens, +Indent, -Indent1) is det.
%
%   The indentation the first line of a body counts as. A body that begins on
%   its header's line (`the total is N if N is the sum of each I such that`,
%   LE for LPS's `if … then`, `when … then`) has no indent token of its own
%   and takes the header's, which puts every following line, the `and`
%   conditions at the body's level included, among its children. For a line
%   whose children are a scope (an aggregate's `such that`, `it is not the
%   case that`, `for all cases in which`) that would swallow those conditions.
%   So such a first line counts as being at the indentation of the body's
%   connective lines (the least of the lines beginning with and/or), when its
%   own scope is indented deeper than that — as the plain layout, with the
%   header on a line of its own, reads it.
first_line_indent(Tokens, Indent, Indent1) :-
    Tokens \= [indent(_, _)|_],
    get_line_tokens(Tokens, First0, Rest),
    exclude(is_indent_or_comment, First0, First), First \== [],
    (   is_aggregate(First, _, _, _) -> true
    ;   is_not_the_case(First) -> true
    ;   is_forall(First)
    ),
    body_line_indents(Rest, LineIndents),
    LineIndents = [NextIndent-_|_],
    findall(K, ( member(K-[word(W, _)|_], LineIndents), K > Indent,
                 ( le_i18n:class_member(and, W) ; le_i18n:class_member(or, W) ) ), Ks),
    Ks \== [],
    min_list(Ks, Indent1),
    NextIndent > Indent1, !.
first_line_indent(_, Indent, Indent).

%   The lines after the first: Indent-Tokens, comments left out.
body_line_indents([], []).
body_line_indents([indent(N, _)|Ts], Lines) :- !,
    get_line_tokens(Ts, LTs0, Rest),
    exclude(is_indent_or_comment, LTs0, LTs),
    (   LTs == [] -> Lines = Lines1 ; Lines = [N-LTs|Lines1] ),
    body_line_indents(Rest, Lines1).
body_line_indents([_|Ts], Lines) :- body_line_indents(Ts, Lines).

%!  parse_inline_body(+Tokens, +Templates, +VMIn, -VMOut, -Logic) is semidet.
%
%   Parse a flat (single-line) token sequence that may contain top-level inline
%   'and'/'or' connectives, building the corresponding conjunction/disjunction.
%   With no top-level connective it is a single literal (unchanged behaviour).
%   Used e.g. for the part after 'unless' on one line, so
%   "... unless the policy is cancelled and it rains a lot" yields
%   not(and(is_cancelled, it_rains_a_lot)) rather than swallowing the conjunct.
parse_inline_body(Tokens, Templates, VMIn, VMOut, Logic) :-
    inline_segments(Tokens, Segments),
    (   Segments = [_]                                   % no top-level connective
    ->  parse_literal(Tokens, Templates, VMIn, VMOut, Logic, _)
    ;   all_segments_parse(Segments, Templates)          % each conjunct is a valid literal
    ->  maplist(inline_seg_to_line, Segments, Lines),
        lines_to_hierarchy(Lines, Hierarchy),
        hierarchy_to_logic(Hierarchy, Templates, VMIn, VMOut, Logic)
    ;   % An 'and'/'or' that is part of a template (e.g. "*a payment* and *a
        % claim* are admissible ...") — keep the whole thing as one literal.
        parse_literal(Tokens, Templates, VMIn, VMOut, Logic, _)
    ).

%!  parse_inline_connective(+Tokens, +Templates, +VMIn, -VMOut, -Logic) is semidet.
%
%   Parse a single line that contains at least one top-level inline 'and'/'or'
%   connective into the corresponding conjunction/disjunction. Each segment
%   (minus its connective) must parse as a literal on its own; otherwise this
%   fails so the caller can keep the whole line as a single literal (e.g. a
%   template that legitimately contains 'and'). Used by parse_node so that
%   "p if q and r." parses like the multi-line form.
parse_inline_connective(Tokens, Templates, VMIn, VMOut, Logic) :-
    inline_segments(Tokens, Segments),
    Segments = [_, _|_],                       % at least one top-level connective
    all_segments_parse(Segments, Templates),
    maplist(inline_seg_to_line, Segments, Lines),
    lines_to_hierarchy(Lines, Hierarchy),
    hierarchy_to_logic(Hierarchy, Templates, VMIn, VMOut, Logic).

inline_seg_to_line(Seg, line(0, Seg)).

% Every segment (minus its leading and/or) must parse as a literal on its own,
% otherwise the connective is not a top-level conjunction. Checked without
% keeping any bindings (\+ \+ ...).
all_segments_parse([], _).
all_segments_parse([Seg|Segs], Templates) :-
    strip_leading_op(Seg, _Op, Body),
    Body \== [],
    (   \+ \+ parse_literal(Body, Templates, [], _, _, _)
    ;   inline_naf_goal(Body, GoalTokens), \+ \+ parse_literal(GoalTokens, Templates, [], _, _, _)
    ),
    all_segments_parse(Segs, Templates).

% Split a token list into segments at every top-level 'and'/'or'; each segment
% after the first begins with its connective word (so strip_op/3 can read it).
inline_segments([], []).
inline_segments([T|Ts], [[T|Seg]|Segs]) :-
    take_until_connective(Ts, Seg, Rest),
    inline_segments(Rest, Segs).

take_until_connective([], [], []).
take_until_connective([word(W, L)|Ts], [], [word(W, L)|Ts]) :-
    ( le_i18n:class_member(and, W) ; le_i18n:class_member(or, W) ), !.
take_until_connective([T|Ts], [T|Seg], Rest) :- take_until_connective(Ts, Seg, Rest).

tokens_to_lines(Tokens, DefaultIndent, Lines) :-
    tokens_to_lines_acc(Tokens, DefaultIndent, [], Lines).

tokens_to_lines_acc([], _, Acc, Lines) :- reverse(Acc, Lines).
tokens_to_lines_acc([indent(N, _)|Ts], DefaultIndent, Acc, Lines) :- !,
    get_line_tokens(Ts, LineTokens, Rest),
    (   LineTokens == [] -> tokens_to_lines_acc(Rest, DefaultIndent, Acc, Lines)
        ;
        LineTokens = [word(That, _)|_], le_i18n:class_member(that, That),
        Acc = [line(PrevN, PrevTokens)|RestAcc] ->
        append(PrevTokens, LineTokens, NewPrevTokens),
        tokens_to_lines_acc(Rest, DefaultIndent, [line(PrevN, NewPrevTokens)|RestAcc], Lines)
        ;
        tokens_to_lines_acc(Rest, DefaultIndent, [line(N, LineTokens)|Acc], Lines)
    ).
tokens_to_lines_acc(Ts, DefaultIndent, Acc, Lines) :-
    get_line_tokens(Ts, LineTokens, Rest),
    (   LineTokens == [] -> tokens_to_lines_acc(Rest, DefaultIndent, Acc, Lines)
        ;
        LineTokens = [word(That, _)|_], le_i18n:class_member(that, That),
        Acc = [line(PrevN, PrevTokens)|RestAcc] ->
        append(PrevTokens, LineTokens, NewPrevTokens),
        tokens_to_lines_acc(Rest, DefaultIndent, [line(PrevN, NewPrevTokens)|RestAcc], Lines)
        ;
        tokens_to_lines_acc(Rest, DefaultIndent, [line(DefaultIndent, LineTokens)|Acc], Lines)
    ).

get_line_tokens([], [], []) :- !.
get_line_tokens([indent(N, Loc)|Ts], [], [indent(N, Loc)|Ts]) :- !.
get_line_tokens([T|Ts], [T|LTs], Rest) :-
    !,
    get_line_tokens(Ts, LTs, Rest).

lines_to_tree(_Tokens, Lines, Templates, VMIn, VMOut, Tree) :-
    lines_to_hierarchy(Lines, Hierarchy),
    hierarchy_to_logic(Hierarchy, Templates, VMIn, VMOut, Tree).

% The "chain anchor" is the indentation of the FIRST line at a given sibling
% level. A META CONNECTIVE (a line ending in "that", such as "it is not the case
% that") that is written at a SHALLOWER indent than the anchor — outdented to
% column 0 while the surrounding conjuncts sit at column 4, with its own argument
% nested deeper still — is misindented: its children must be captured relative to
% the chain level, not its own lower column, so a following conjunct that RETURNS
% to the chain level stays a sibling rather than being swallowed as the
% connective's second argument (hiscoxhappypath.le's "... fulfills all the
% general conditions"). The gate on ends_with_that/1 keeps ordinary and/or
% branches untouched: a shallower "or" alternative followed by its own deeper
% "and" conjunct (domains/tax/gst.le) must still nest that conjunct under itself.
lines_to_hierarchy(Lines, Nodes) :-
    ( Lines = [line(Anchor, _)|_] -> true ; Anchor = 0 ),
    lines_to_hierarchy_(Lines, Anchor, Nodes).

lines_to_hierarchy_([], _, []).
lines_to_hierarchy_([line(N, Tokens)|Lines], Anchor, [node(N, Tokens, Children)|RestNodes]) :-
    ( N < Anchor, ends_with_that(Tokens) -> Threshold = Anchor ; Threshold = N ),
    take_nested_hierarchy(Lines, Threshold, Nested0, Remaining00),
    % If the deepest trailing line of this node's subtree is itself a dangling
    % meta connective ("... that" with no argument nested under it) whose
    % argument was written at a SHALLOWER indentation as a following sibling
    % (inconsistent indentation we tolerate — e.g. the connective indented more
    % deeply than the conjunct before it while its argument sits at column 0),
    % pull that following block into the subtree so the connective can absorb it
    % as its child rather than being left with an empty (true) scope.
    absorb_trailing_dangling_that(Nested0, Remaining00, Nested, Remaining0),
    (   Nested == [],
        ends_with_that(Tokens),
        Remaining0 = [line(M, NextTokens)|AfterNext]
    ->  % A dangling meta connective ("... that" with nothing after it on the
        % line — e.g. "it is not the case that") whose scope was written at the
        % same indentation instead of nested underneath. Absorb the next sibling
        % line (together with its own deeper-nested subtree) as this node's
        % child, so the connective applies to it.
        take_nested_hierarchy(AfterNext, M, NextNested, Remaining),
        ChildLines = [line(M, NextTokens)|NextNested]
    ;   ChildLines = Nested, Remaining = Remaining0
    ),
    lines_to_hierarchy(ChildLines, Children),
    % format('Node ~w has ~w children~n', [Tokens, Children]),
    lines_to_hierarchy_(Remaining, Anchor, RestNodes).

%!  absorb_trailing_dangling_that(+Nested0, +Remaining0, -Nested, -Remaining) is det.
%
%   When the last line of a node's nested subtree is a dangling "... that"
%   connective with no argument of its own, move the first following sibling
%   block (the line plus its deeper-nested subtree) from Remaining0 into the
%   nested subtree. The subsequent recursion then attaches it as the
%   connective's child via the same-indentation absorption above.
absorb_trailing_dangling_that(Nested0, Remaining0, Nested, Remaining) :-
    Nested0 \== [],
    last(Nested0, line(_, LastTokens)),
    ends_with_that(LastTokens),
    Remaining0 = [line(M, MTokens)|AfterNext], !,
    take_nested_hierarchy(AfterNext, M, ArgNested, Remaining),
    append(Nested0, [line(M, MTokens)|ArgNested], Nested).
absorb_trailing_dangling_that(Nested, Remaining, Nested, Remaining).

%!  ends_with_that(+Tokens) is semidet.
%
%   True when the line's last meaningful token is the word "that" — i.e. a meta
%   connective (such as "it is not the case that") that expects a following
%   clause as its argument.
ends_with_that(Tokens) :-
    drop_trailing_comments(Tokens, Stripped),
    Stripped \== [],
    last(Stripped, word(That, _)),
    le_i18n:class_member(that, That).

take_nested_hierarchy([line(M, Tokens)|Lines], N, [line(M, Tokens)|Nested], Remaining) :-
    M > N, !,
    take_nested_hierarchy(Lines, N, Nested, Remaining).
take_nested_hierarchy(Lines, _, [], Lines).

hierarchy_to_logic([], _, VM, VM, true) :- !.
hierarchy_to_logic(Nodes0, Templates, VMIn, VMOut, Logic) :-
    adopt_orphan_forall_markers(Nodes0, [node(_, Tokens, Children)|RestNodes]),
    strip_op(Tokens, _Op, RestTokens),
    parse_node(RestTokens, Children, Templates, VMIn, VM1, FirstLogic),
    warn_or_then_and(RestNodes),
    fold_nodes(FirstLogic, RestNodes, Templates, VM1, VMOut, Logic).

% Sibling lines are folded from the top, each with its own connective (language.md
% §4), so "a / or b / and c" means (a or b) and c. A reader may take it for
% a or (b and c), and before 14 October 2026 nothing said which one was meant:
% warn when an "or" line is followed, at the same level and before any
% "otherwise", by an "and" line (or a line with no connective, which also means
% "and"). Indenting either line says which is meant, and
% silences the warning. (The warning is asserted once per position: a body may
% be parsed more than once.)
warn_or_then_and(Nodes) :-
    (   le_kbs:current_compiling_module(M), M \== (-),
        or_then_and(Nodes, Start, End),
        \+ catch(M:le_issue(warning, or_then_and, _, _, Start, End), _, fail)
    ->  le_i18n:le_msg(or_then_and_desc, [], Desc),
        le_i18n:le_msg(or_then_and_fix, [], Fix),
        assertz(M:le_issue(warning, or_then_and, Desc, Fix, Start, End))
    ;   true
    ).

% or_then_and(+Nodes, -Start, -End): an "or" line, then an "and" line, in one
% linear pass; an "otherwise" line starts the search again.
or_then_and([node(_, Tokens, _)|Rest], Start, End) :-
    (   strip_leading_op(Tokens, Op, _), Op == or
    ->  tokens_range(Tokens, Start, _),
        and_after_or(Rest, Start, End)
    ;   or_then_and(Rest, Start, End)
    ).

and_after_or([node(_, Tokens, _)|Rest], Start, End) :-
    (   strip_leading_op(Tokens, Op, _), Op == or
    ->  and_after_or(Rest, Start, End)
    ;   otherwise_line(Tokens, _)
    ->  or_then_and(Rest, Start, End)
    ;   tokens_range(Tokens, _, End)
    ).

%!  adopt_orphan_forall_markers(+Nodes:list, -Nodes1:list) is det.
%
%   Re-parents an "it is the case that" marker that indentation stranded as a
%   SIBLING of its forall instead of a child of it.
%
%   A forall written on the same line as `if` — "... if for all cases in which"
%   — takes the indentation of the `if`, so a marker written at that same
%   indentation becomes the forall's sibling. split_forall_children/3 then finds
%   no marker anywhere in the subtree, the forall silently gets `true` for its
%   consequent, and the marker line goes on to parse as a literal of its own
%   (the generic "*X* is *Y*" fallback: le_is(it, 'the case that')). The rule
%   compiles without complaint and means something quite different from what it
%   says.
%
%   Nothing but a preceding forall can own that marker, so adopt it. When the
%   marker carries its consequent as its own children, only the marker moves;
%   when it does not, the consequent is whatever follows, so the rest of the
%   siblings move with it — matching what split_forall_children_direct/3 already
%   does for a marker that IS a direct child.
adopt_orphan_forall_markers([], []).
adopt_orphan_forall_markers([node(Id, Tokens, Children), Marker | Rest], [node(Id, Tokens, Children1) | Rest1]) :-
    node_is_forall(Tokens),
    \+ subtree_has_marker(Children),
    Marker = node(_, MTokens, MChildren),
    node_is_marker(MTokens),
    !,
    (   MChildren == []
    ->  append(Children, [Marker | Rest], Children1), Rest1 = []
    ;   append(Children, [Marker], Children1),
        adopt_orphan_forall_markers(Rest, Rest1)
    ).
adopt_orphan_forall_markers([Node | Rest], [Node | Rest1]) :-
    adopt_orphan_forall_markers(Rest, Rest1).

% The node-level tests carry the leading connective ('if'/'and'/'or') that
% parse_node strips, so strip it here too before matching the keyword.
node_is_forall(Tokens) :- strip_op(Tokens, _, T), is_forall(T).
node_is_marker(Tokens) :- strip_op(Tokens, _, T), is_it_the_case(T).

subtree_has_marker(Nodes) :-
    member(node(_, Tokens, Children), Nodes),
    ( node_is_marker(Tokens) -> true ; subtree_has_marker(Children) ),
    !.

fold_nodes(Acc, [], _, VM, VM, Acc).
% "otherwise" (docs/user/reference/language.md §17.2): a line opening with it starts a new
% alternative, of lower precedence than and/or. Everything folded so far is the
% previous alternative; the rest of the sibling list, from this line on, is the
% next one (which may itself contain further "otherwise" lines). An
% alternative applies only when every earlier one fails:
%     A otherwise B   ==   A  or  (it is not the case that A, and B)
fold_nodes(Acc, [node(N, Tokens, Children)|Rest], Templates, VMIn, VMOut, Logic) :-
    otherwise_line(Tokens, AltTokens), !,
    hierarchy_to_logic([node(N, AltTokens, Children)|Rest], Templates, VMIn, VMOut, AltLogic),
    otherwise_guard(Acc, G),
    % The guard's explanation node points at the "otherwise" line.
    ( tokens_range(Tokens, S, E) -> NegGuard = le_at(not(G), S, E) ; NegGuard = not(G) ),
    Logic = or(Acc, and(NegGuard, AltLogic)).
% "according to <scope>" (docs/user/reference/language.md §17.5), on a line of its own
% under a condition or after it: the conditions folded so far are to be proved
% from the evidence of that source only.
fold_nodes(Acc, [node(_, Tokens, [])|Rest], Templates, VMIn, VMOut, Logic) :-
    scope_line(Tokens, ScopeTokens), !,
    scope_value(ScopeTokens, Templates, VMIn, VM1, Scope),
    tokens_range(Tokens, S, E),
    fold_nodes(le_at(le_scoped(Acc, Scope), S, E), Rest, Templates, VM1, VMOut, Logic).
fold_nodes(Acc, [node(_, Tokens, Children)|Rest], Templates, VMIn, VMOut, Logic) :-
    strip_op(Tokens, Op, RestTokens),
    parse_node(RestTokens, Children, Templates, VMIn, VM1, ChildLogic),
    NewAcc =.. [Op, Acc, ChildLogic],
    fold_nodes(NewAcc, Rest, Templates, VM1, VMOut, Logic).


% scope_line(+Tokens, -ScopeTokens): the line is "according to <scope>".
scope_line(Tokens, ScopeTokens) :-
    le_i18n:kw_synonym_words(according_to, Words),
    match_word_prefix(Words, Tokens, ScopeTokens0), !,
    drop_trailing_comments(ScopeTokens0, ScopeTokens),
    ScopeTokens \== [].

% The scope is an ordinary value: a constant ("the landlord", "Alitalia"), or a
% variable the rule has already introduced ("the carrier"), or a new one.
scope_value(Tokens, Templates, VMIn, VMOut, Scope) :-
    exclude(is_indent_or_comment, Tokens, Clean),
    extract_value_from_parts(Clean, Scope, VMIn, VMOut, Templates, true, true, 0).

%!  inline_scope(+Tokens, +Templates, -GoalTokens, -ScopeTokens) is semidet.
%
%   "the notice was delivered to the tenant according to the landlord" on one
%   line: split at the LAST "according to" when what precedes is a condition
%   of its own (not merely through the generic "is" fallback) and no template
%   of the program has "according to" among its own words — otherwise the
%   words belong to the sentence.
inline_scope(Tokens, Templates, GoalTokens, ScopeTokens) :-
    le_i18n:kw_synonym_words(according_to, Words),
    append(GoalTokens, Tail, Tokens),
    GoalTokens \== [],
    match_word_prefix(Words, Tail, ScopeTokens),
    ScopeTokens \== [],
    \+ ( append(_, Tail2, ScopeTokens), match_word_prefix(Words, Tail2, _) ),
    \+ template_with_words(Templates, Words),
    \+ \+ ( parse_literal(GoalTokens, Templates, [], _, Lit, _),
            \+ functor(Lit, le_is, 2) ), !.

template_with_words(Templates, Words) :-
    member(D, Templates),
    arg(3, D, WV),
    include(atom, WV, Ws),
    append(_, T, Ws), append(Words, _, T), !.

% otherwise_line(+Tokens, -Rest): the line opens with an "otherwise" keyword.
otherwise_line(Tokens, Rest) :-
    le_i18n:kw_synonym_words(otherwise, Words),
    match_word_prefix(Words, Tokens, Rest), !.

% The guard of "A otherwise B" is A negated as failure: bindings made inside
% a failed alternative are not seen by the next one. What is negated is the
% alternative's CONDITIONS: a conjunct that only sets an output ("and the rate
% is 20" — an assignment to a variable no other conjunct mentions) is always
% satisfiable, so leaving it out changes nothing when the output is unknown,
% and when it is known it keeps "is the discount for ann 10?" from passing the
% guard just because 10 is not 20.
otherwise_guard(A, Guard) :-
    conjuncts(A, Cs),
    exclude(output_assignment(Cs), Cs, Kept),
    (   Kept == Cs -> Guard = A
    ;   Kept == [] -> Guard = true
    ;   list_to_conj(Kept, Guard)
    ).

conjuncts(le_at(G, S, E), Cs) :- !,
    (   ( G = and(_, _) ; G = (_, _) ) -> conjuncts(G, Cs) ; Cs = [le_at(G, S, E)] ).
conjuncts(and(X, Y), Cs) :- !, conjuncts(X, CX), conjuncts(Y, CY), append(CX, CY, Cs).
conjuncts((X, Y), Cs) :- !, conjuncts(X, CX), conjuncts(Y, CY), append(CX, CY, Cs).
conjuncts(G, [G]).

output_assignment(All, C) :-
    strip_le_at_goal(C, G),
    ( G = le_is(V, _) ; G = le_assign(V, _) ; G = le_equal_to(V, _) ),
    var(V),
    \+ ( member(Other, All), Other \== C, term_variables(Other, Vs), member(V2, Vs), V2 == V ).

strip_le_at_goal(le_at(G0, _, _), G) :- !, strip_le_at_goal(G0, G).
strip_le_at_goal(G, G).

strip_op(Tokens, Op, RestTokens) :-
    strip_leading_op(Tokens, Op, Tokens1),
    strip_trailing_conjunction(Tokens1, RestTokens).

strip_leading_op([word(W, _)|Rest], Op, Rest) :-
    (   le_i18n:class_member(if, W) -> Op = and
    ;   le_i18n:class_member(and, W) -> Op = and
    ;   le_i18n:class_member(or, W) -> Op = or
    ), !.
strip_leading_op(Tokens, and, Tokens).

% Strip a trailing "and" or "or" used as a line continuation marker. Don't strip
% if the line is just the connective alone. Trailing comments are also dropped.
strip_trailing_conjunction(Tokens, Stripped) :-
    drop_trailing_comments(Tokens, Tokens1),
    Tokens1 \== [],
    last(Tokens1, word(W, _)),
    ( le_i18n:class_member(and, W) ; le_i18n:class_member(or, W) ),
    append(Stripped, [word(W, _)], Tokens1),
    Stripped \== [], !.
strip_trailing_conjunction(Tokens, Stripped) :-
    drop_trailing_comments(Tokens, Stripped).

drop_trailing_comments(Tokens, Stripped) :-
    append(Front, [Last], Tokens),
    is_indent_or_comment(Last), !,
    drop_trailing_comments(Front, Stripped).
drop_trailing_comments(Tokens, Tokens).

% ── Embedded Prolog goals (docs/user/reference/language.md §15.6) ────────────
%
%!  resolve_prolog_tokens(+Tokens, +Templates, +VMIn, -VMOut, -Goal) is semidet.
%
%   The tokens after the word `prolog` on a body line, read as a Prolog goal.
%   LE variables inside the text — `*a name*` markers, `the <name>` phrases
%   (an article followed by words) and ALL-CAPS ids — are replaced by generated
%   Prolog variable names (`VAR_<hash>`) and, once the text is read with
%   read_term_from_atom/3, bound to the rule's own variables through the
%   variable map; `(...)` groups (expr tokens) are written back in
%   parentheses. The body condition is then prolog_call(Goal), which the
%   reasoner runs under the sandbox (reasoner:call_reasoner_built_in/2).
%   Also used by the numbered bodies of le_extensions.pl for a `prolog` item.
resolve_prolog_tokens(Tokens, Templates, VMIn, VMOut, Goal) :-
    % 1. Identify LE variables in Tokens and replace them with unique Prolog variable names
    tokens_to_prolog_string(Tokens, Templates, VMIn, VMOut, String, VarNames),
    % 2. Parse the string as a Prolog term
    ( VarNames == [] -> 
        (catch(term_string(Goal, String), _, fail) -> true ; fail)
    ; 
        (catch(read_term_from_atom(String, Goal, [variable_names(PrologVarNames)]), _, fail) -> true ; fail),
        % 3. Unify the parsed variables with the LE variables
        unify_prolog_vars(PrologVarNames, VarNames)
    ).

tokens_to_prolog_string(Tokens, Templates, VMIn, VMOut, String, VarNames) :-
    tokens_to_prolog_parts(Tokens, Templates, VMIn, VMOut, Segs, VarNames),
    join_prolog_segments(Segs, none, Parts),
    atomic_list_concat(Parts, String).

% join_prolog_segments(+Segs, +PrevEnd, -Parts): the text of each segment,
% with one space before it where the source had white space between it and
% the segment before (so `X is Y - 5` is not read as `XisY-5`). Where a
% position is unknown the segments are joined as they are.
join_prolog_segments([], _, []).
join_prolog_segments([seg(Part, S, E)|Segs], PrevEnd, Parts) :-
    (   PrevEnd == none
    ->  Parts = [Part|Rest]
    ;   integer(PrevEnd), integer(S)
    ->  ( S > PrevEnd -> Parts = [' ', Part|Rest] ; Parts = [Part|Rest] )
    ;   Parts = [Part|Rest]
    ),
    join_prolog_segments(Segs, E, Rest).

% The source range of one token (an expr group spans its brackets).
prolog_token_start(T, S) :-
    (   T = expr([F|_]) -> prolog_token_start(F, S0), ( integer(S0) -> S is S0 - 1 ; S = none )
    ;   compound(T), arg(2, T, loc(S0, _)) -> S = S0
    ;   S = none
    ).
prolog_token_end(T, E) :-
    (   T = expr(I), I \== [] -> last(I, L), prolog_token_end(L, E0), ( integer(E0) -> E is E0 + 1 ; E = none )
    ;   compound(T), arg(2, T, loc(_, E0)) -> E = E0
    ;   E = none
    ).
prolog_tokens_range([], none, none).
prolog_tokens_range([F|R], S, E) :-
    prolog_token_start(F, S), last([F|R], L), prolog_token_end(L, E).

tokens_to_prolog_parts([], _, VM, VM, [], []).
tokens_to_prolog_parts([var(Words, Loc)|Ts], Templates, VMIn, VMOut, [seg(Part, S, E)|Parts], [PName-Var|VarNames]) :-
    !,
    prolog_tokens_range([var(Words, Loc)], S, E),
    extract_var_info_from_words(Words, Name, _Type),
    unify_with_vmap(Name, Var, VMIn, VM1, true),
    variant_sha1(Name, Hash),
    sub_atom(Hash, 0, 8, _, ShortHash),
    atomic_list_concat(['VAR_', ShortHash], PName),
    Part = PName,
    tokens_to_prolog_parts(Ts, Templates, VM1, VMOut, Parts, VarNames).
tokens_to_prolog_parts(Tokens, Templates, VMIn, VMOut, [seg(Part, S, E)|Parts], VarNames) :-
    % Try to match a variable (greedy: try longer sequences first)
    findall(L-VT-R, (append(VT, R, Tokens), VT \== [], length(VT, L)), Splits),
    sort(1, @>=, Splits, SortedSplits),
    member(_-VarTokens-Rest, SortedSplits),
    extract_var_name_from_tokens(VarTokens, Name),
    !,
    prolog_tokens_range(VarTokens, S, E),
    unify_with_vmap(Name, Var, VMIn, VM1, true),
    % Generate a unique name for this variable in the Prolog string
    variant_sha1(Name, Hash),
    sub_atom(Hash, 0, 8, _, ShortHash),
    atomic_list_concat(['VAR_', ShortHash], PName),
    Part = PName,
    VarNames = [PName-Var | RestVarNames],
    tokens_to_prolog_parts(Rest, Templates, VM1, VMOut, Parts, RestVarNames).
tokens_to_prolog_parts([expr(E)|Ts], Templates, VMIn, VMOut, [seg(Part, S, End)|Parts], VarNames) :-
    !,
    prolog_tokens_range([expr(E)], S, End),
    tokens_to_prolog_string(E, Templates, VMIn, VM1, InnerString, InnerVarNames),
    format(atom(Part), '(~w)', [InnerString]),
    append(InnerVarNames, RestVarNames, VarNames),
    tokens_to_prolog_parts(Ts, Templates, VM1, VMOut, Parts, RestVarNames).
tokens_to_prolog_parts([T|Ts], Templates, VMIn, VMOut, [seg(Part, S, E)|Parts], VarNames) :-
    prolog_tokens_range([T], S, E),
    extract_simple_word(T, Word),
    ( Word == '' -> Part = ' ' ; Part = Word ), % avoid empty parts
    tokens_to_prolog_parts(Ts, Templates, VMIn, VMOut, Parts, VarNames).

unify_prolog_vars([], _).
unify_prolog_vars([PName=Var|Rest], VarNames) :-
    ( member(PName-LEVar, VarNames) -> Var = LEVar ; true ),
    unify_prolog_vars(Rest, VarNames).

% Helper to extract variable name from tokens
extract_var_name_from_tokens(Tokens, Name) :-
    maplist(extract_simple_word, Tokens, Words),
    (   Words = ['*' | Rest], append(VarWords, ['*'], Rest), \+ member('*', VarWords) ->
        extract_var_info_from_words(VarWords, Name, _)
    ;   Words = [Art | Rest], Rest \== [], le_i18n:class_member(article_narrow, Art),
        forall(member(W, Rest), (atom(W), \+ is_punct(W))) ->
        extract_var_info_from_words(Words, Name, _)
    ;   Words = [ID], is_id(ID) -> Name = ID
    ).

parse_node([], Children, Templates, VMIn, VMOut, Logic) :- !,
    hierarchy_to_logic(Children, Templates, VMIn, VMOut, Logic).
parse_node(Tokens, Children, Templates, VMIn, VMOut, Logic) :-
    ( le_kbs:do_log -> maplist(extract_simple_word, Tokens, Words), print_message(informational,'Parsing node: ~w~n' - [Words]); true),
    (   Tokens = [word(prolog, _)|Rest], Children == [] ->
        resolve_prolog_tokens(Rest, Templates, VMIn, VMOut, Goal),
        Logic = prolog_call(Goal)
    ;   % A `prolog` line with lines nested under it carries them as any
        % condition does (the writer anchors an `otherwise` cascade under the
        % condition before it, which may be a goal of Prolog).
        Tokens = [word(prolog, _)|Rest],
        resolve_prolog_tokens(Rest, Templates, VMIn, VM1, Goal) ->
        fold_nodes(prolog_call(Goal), Children, Templates, VM1, VMOut, Logic)
    ;   %  "die Person nicht volljährig ist", "dann ist die Rechnung nicht
        %  mehr offen": the negation of the sentence without the word (a
        %  language with `negation_words` in languages.csv)
        word_negation_goal(Tokens, Templates, VMIn, GoalTokens), continuation_lines(Children) ->
        parse_node(GoalTokens, [], Templates, VMIn, VM1, GoalLogic),
        tokens_range(Tokens, NStart, NEnd),
        fold_nodes(le_at(not(GoalLogic), NStart, NEnd), Children, Templates, VM1, VMOut, Logic)
    ;   %  A list of values with a stem (language.md §18.1): "the loss is
        %  caused by any of the following:" with one value a line below.
        %  Before the extension hook, whose `any of:` block has no stem.
        value_list_line(Tokens, Children, Kind, Stem, Items) ->
        value_list_logic(Kind, Stem, Items, Tokens, Templates, VMIn, VMOut, Logic)
    ;   Children == [], value_list_constant_line(Tokens, Templates, VMIn, Kind, Stem, NameTokens) ->
        value_list_constant_logic(Kind, Stem, NameTokens, Tokens, Templates, VMIn, VMOut, Logic)
    ;   %  An amount phrase in the last place (language.md §18.4): "the
        %  payment is the repair cost, less the excess, up to the limit".
        has_amount_phrase(Tokens),
        \+ lps_update_sentence(Tokens),
        \+ template_sentence(Tokens, Templates, VMIn),
        amount_condition_logic(Tokens, Children, Templates, VMIn, VMOut, Logic) ->
        true
    ;   parse_node_extension(Tokens, Children, Templates, VMIn, VMOut, Logic) -> 
        ( le_kbs:do_log -> print_message(informational,'  Extension succeeded: ~w~n' - [Logic]); true),
        true
    ;   is_forall(Tokens) ->  
            split_forall_children(Children, CondNodes, ConsNodes),
            hierarchy_to_logic(CondNodes, Templates, VMIn, VM1, CondLogic),
            hierarchy_to_logic(ConsNodes, Templates, VM1, VMOut, ConsLogic),
            Logic0 = forall(CondLogic, ConsLogic),
            tokens_range(Tokens, Start, End),
            Logic = le_at(Logic0, Start, End)
        ; ( inline_naf_goal(Tokens, GoalTokens), continuation_lines(Children) ) ->
            % Inline negation: "it is not the case that <goal>" all on one line.
            % Unambiguous because the negation has a single condition (the rest of
            % the line), so the goal need not be on a nested line. Deeper lines
            % that open with "and"/"or" continue the conjunction after it, as
            % they do after any literal ("then it is not the case that A
            % \n    and B", a causal law's effects).
            parse_literal(GoalTokens, Templates, VMIn, VM10, GoalLit, NafInstance),
            tokens_range(GoalTokens, GStart, GEnd),
            maybe_record_synonym_use(Templates, GoalLit, NafInstance, GStart, GEnd),
            %  The goals the literal adds (a function's or a constant's, which
            %  bind the values it reads) belong INSIDE the negation: placed
            %  before the rule's body, they made the rule fail where a value
            %  is missing, which the negation must take as "not so"
            %  (MigrationsRenewalPlan §8, found on a DMN twin: `it is not the
            %  case that the plafond - the reeds > 0`).
            collect_literal_extra_goals(VM10, VMIn, NafExtra),
            length(NafExtra, NNaf),
            remove_leading_extra_goals(VM10, NNaf, VM1),
            partition(is_global_extra_goal(Templates), NafExtra, NafGlobals0, NafOthers),
            inputs_first(NafGlobals0, NafGlobals),
            append([NafGlobals, [le_at(GoalLit, GStart, GEnd)], NafOthers], NafGoals),
            list_to_conj(NafGoals, NafBody),
            Logic0 = not(NafBody),
            tokens_range(Tokens, Start, End),
            fold_nodes(le_at(Logic0, Start, End), Children, Templates, VM1, VMOut, Logic)
        ; is_not_the_case(Tokens) ->
            hierarchy_to_logic(Children, Templates, VMIn, VMOut, SubLogic),
            Logic0 = not(SubLogic),
            tokens_range(Tokens, Start, End),
            Logic = le_at(Logic0, Start, End)
        ; is_aggregate(Tokens, Op, ElementTokens, ResultTokens) ->  
            build_aggregate_list(ElementTokens, VMIn, VM1, ElementList),
            build_aggregate_list(ResultTokens, VM1, VM2, ResultList),
            hierarchy_to_logic(Children, Templates, VM2, VMOut, Goal),
            Logic0 =.. [Op, [each|ElementList], Goal, ResultList],
            tokens_range(Tokens, Start, End),
            Logic = le_at(Logic0, Start, End)
        ; Children == [], inline_scope(Tokens, Templates, GoalTokens, ScopeTokens) ->
            parse_node(GoalTokens, [], Templates, VMIn, VM1, GoalLogic),
            scope_value(ScopeTokens, Templates, VM1, VMOut, Scope),
            tokens_range(Tokens, Start, End),
            Logic = le_at(le_scoped(GoalLogic, Scope), Start, End)
        ; parse_literal(Tokens, Templates, VMIn, VM1, Literal, LitInstance),
          % "the customer is a member and the rate is 20": read whole, the line
          % may parse only through the generic is-a / is fallback, whose
          % constant swallows the connective ('member and the rate is 20').
          % When its conjuncts parse on their own, the connective is real: the
          % inline-connective branches below take the line.
          \+ swallowed_connective(Literal, Tokens, Templates, VMIn) ->
            collect_literal_extra_goals(VM1, VMIn, LiteralExtraGoals),
            % A named value (a constant, or a function applied) contributes a goal that
            % BINDS the global's variable, so it must run immediately BEFORE the
            % literal that uses it. Prepositional extra goals instead further
            % constrain a variable the literal itself introduces, so they stay
            % AFTER it (preserving the previous behaviour for them).
            partition(is_global_extra_goal(Templates), LiteralExtraGoals, GlobalGoals0, OtherGoals),
            inputs_first(GlobalGoals0, GlobalGoals),
            (   in_query_body_parse
            ->  % In a QUERY, the prepositional constraints run BEFORE the main
                % literal, so they bind the shared variables (e.g. the claim in
                % "we will make X in respect of THIS claim") before the main
                % predicate is proven — otherwise it picks an unrelated witness for
                % them, polluting the failure explanation.
                append(GlobalGoals, OtherGoals, PreGoals),
                append(PreGoals, [Literal], OrderedGoals)
            ;   append(GlobalGoals, [Literal | OtherGoals], OrderedGoals)
            ),
            (   OrderedGoals = [SingleGoal] -> Logic0 = SingleGoal
            ;   list_to_conj(OrderedGoals, Logic0)
            ),
            length(LiteralExtraGoals, NumNew),
            remove_leading_extra_goals(VM1, NumNew, VM2),
            fold_nodes(Logic0, Children, Templates, VM2, VMOut, Logic1),
            ( (Tokens \== [], tokens_range(Tokens, Start, End)) ->
                  maybe_record_synonym_use(Templates, Literal, LitInstance, Start, End),
                  Logic = le_at(Logic1, Start, End)
              ;   Logic = Logic1 )
        ; Children == [], parse_inline_connective(Tokens, Templates, VMIn, VMOut, Logic0) ->
            % A single-line body with top-level inline 'and'/'or' connectives,
            % e.g. "p if q and r." — split into conjuncts/disjuncts.
            tokens_range(Tokens, Start, End),
            Logic = le_at(Logic0, Start, End)
        ; Children \== [], parse_inline_connective(Tokens, Templates, VMIn, VM1, Logic0) ->
            % ... the same with lines nested under it (an otherwise cascade
            % whose first alternative is on the head's line, say).
            tokens_range(Tokens, Start, End),
            fold_nodes(le_at(Logic0, Start, End), Children, Templates, VM1, VMOut, Logic)
        ; match_is_a(Tokens, Type, SuperType, VMIn, VM1, true) ->  
            Literal = is_a(Type, SuperType),
            fold_nodes(Literal, Children, Templates, VM1, VMOut, Logic0),
            ( (Tokens \== [], tokens_range(Tokens, Start, End)) -> Logic = le_at(Logic0, Start, End) ; Logic = Logic0 )
        ; phrase(template_instance(Instance), Tokens) ->  
            Literal = unknown_template(Instance),
            fold_nodes(Literal, Children, Templates, VMIn, VMOut, Logic)
        ; Literal = unknown_tokens(Tokens),
            fold_nodes(Literal, Children, Templates, VMIn, VMOut, Logic)
    ),
    ( le_kbs:do_log -> print_message(informational,'  Node succeeded: ~w~n' - [Logic]); true).


		 /*******************************
		 *   LISTS OF VALUES (§18.1)    *
		 *******************************/

%!  value_list_line(+Tokens, +Children, -Kind, -Stem, -Items) is semidet.
%
%   Tokens is a condition that ends with `any of the following`, `none of
%   the following` or `all of the following` (and an optional colon), after
%   at least one word of a stem; Children are its item lines, one value
%   each, with no lines of their own. Kind is any, none or all; Items the
%   item token lists, each without its trailing `;`, `,`, `; or`, `; and`
%   and without a leading list marker (`(a)`, `(1)`, `a)`).
value_list_line(Tokens, Children, Kind, Stem, Items) :-
    Children = [_|_],
    forall(member(node(_, _, C), Children), C == []),
    value_list_kind(Key, Kind),
    le_i18n:kw_synonym_words(Key, KwWords),
    append(Stem, KwTail, Tokens),
    Stem = [_|_],
    \+ ( Stem = [word(W0, _)], ( le_i18n:class_member(and, W0) ; le_i18n:class_member(or, W0) ) ),
    length(KwWords, NK), length(KwToks, NK),
    append(KwToks, After, KwTail),
    tokens_match_words(KwToks, KwWords),
    ( After == [] -> true ; After = [punctuation(':', _)] ), !,
    maplist(value_list_item, Children, Items),
    Items \== [].

value_list_kind(any_of_the_following, any).
value_list_kind(none_of_the_following, none).
value_list_kind(all_of_the_following, all).

value_list_item(node(_, Tokens0, []), Tokens) :-
    exclude(is_indent_or_comment, Tokens0, Tokens1),
    strip_list_marker(Tokens1, Tokens2),
    strip_item_end(Tokens2, Tokens),
    Tokens \== [].

%   (A marker with a full stop, `a.` or `1.`, would end the rule: a full stop
%   ends a sentence of LE. `(a)`, `(1)`, `(iv)` and `a)` are read.)
strip_list_marker([punctuation('(', _), _, punctuation(')', _), T|Ts], [T|Ts]) :- !.
strip_list_marker([word(W, _), punctuation(')', _), T|Ts], [T|Ts]) :-
    atom_length(W, 1), !.
strip_list_marker([number(_, _), punctuation(')', _), T|Ts], [T|Ts]) :- !.
strip_list_marker(Ts, Ts).

strip_item_end(Ts0, Ts) :-
    (   append(Ts1, [Last], Ts0),
        (   Last = punctuation(P, _), memberchk(P, [';', ',', '.', ':'])
        ;   Last = word(W, _), ( le_i18n:class_member(and, W) ; le_i18n:class_member(or, W) )
        )
    ->  strip_item_end(Ts1, Ts)
    ;   Ts = Ts0
    ).

%!  value_list_logic(+Kind, +Stem, +Items, +Tokens, +Templates, +VMIn, -VMOut, -Logic) is semidet.
%
%   When the stem completed by each value is one sentence of one template
%   that differs only in one place, holding the value, the place gets a
%   variable and the values a list: `the loss is caused by X and X is in
%   [fire, ...]` (core list membership, le_is_in/2). `all` gives one
%   condition per value; `none` the negation of the membership. When the
%   values do not fill one place, the completed sentences are joined by core
%   `or` (`and` for all), and the verifier notes it (value_list_sentences).
value_list_logic(Kind, Stem, Items, Tokens, Templates, VMIn, VMOut, Logic) :-
    tokens_range(Tokens, Start, End),
    (   %  `the heading is any of the following: 3920; 3921`: a thing the
        %  rule names, and its values (the generic `is`, or `is equal to`)
        Kind \== all,
        value_list_is(Stem, Items, Templates, VMIn, X, Values)
    ->  (   Kind == any -> Logic0 = le_is_in(X, Values) ; Logic0 = not(le_is_in(X, Values)) ),
        VMOut = VMIn,
        record_wording(le_value_list_range(Start, End))
    ;   value_list_literals(Stem, Items, Templates, VMIn, VM1, Lits, Place),
        Place \== none
    ->  Lits = [L1|_],
        L1 =.. [F|Args1],
        nth1(Place, Args1, _, Others),
        nth1(Place, ArgsV, V, Others),
        LV =.. [F|ArgsV],
        findall(C, ( member(L, Lits), L =.. [_|As], nth1(Place, As, C) ), Values),
        (   Kind == any  -> Logic0 = and(LV, le_is_in(V, Values)), VMOut = VM1
        ;   Kind == none -> Logic0 = not(and(LV, le_is_in(V, Values))), VMOut = VMIn
        ;   list_to_conj(Lits, Logic0), VMOut = VM1
        ),
        record_wording(le_value_list_range(Start, End))
    ;   value_list_sentences(Kind, Stem, Items, Templates, VMIn, VMOut, Logic0),
        value_list_note(Start, End)
    ),
    Logic = le_at(Logic0, Start, End).

%   Each completed sentence parsed as a literal of a template, with no goals
%   of its own (a function or a constant would add some); all of one functor;
%   the stem's own new variables shared. Place is the one argument that holds
%   a different value in each (numbers, names, texts), or none.
value_list_literals(Stem, Items, Templates, VMIn, VM1, Lits, Place) :-
    Items = [I1|Is],
    append(Stem, I1, T1),
    value_list_literal(T1, Templates, VMIn, VM1, L1),
    functor(L1, F, N), N > 0,
    maplist(value_list_other(Stem, Templates, VMIn, F, N), Is, Ls),
    Lits = [L1|Ls],
    numlist(1, N, Ps),
    include(value_place(Lits), Ps, Vary),
    (   Vary = [Place]
    ->  exclude(==(Place), Ps, Same),
        forall(member(P, Same), same_place(Lits, P, VMIn))
    ;   Place = none
    ).

value_list_is(Stem, Items, Templates, VMIn, X, Values) :-
    maplist(value_list_is_item(Stem, Templates, VMIn), Items, Pairs),
    Pairs = [X-_|_],
    forall(member(Y-_, Pairs), Y == X),
    findall(V, member(_-V, Pairs), Values),
    sort(Values, Set), length(Set, NS), length(Values, NV), NS =:= NV.

value_list_is_item(Stem, Templates, VMIn, Item, X-V) :-
    append(Stem, Item, T),
    catch(parse_literal(T, Templates, VMIn, VM1, Lit, _), _, fail), !,
    VM1 == VMIn,
    (   Lit = le_is(X, V) -> true ; Lit = le_equal_to(X, V) ),
    var(X), ( member(_-Y, VMIn), Y == X -> true ),
    atomic(V), V \== [].

value_list_other(Stem, Templates, VMIn, F, N, Item, L) :-
    append(Stem, Item, T),
    value_list_literal(T, Templates, VMIn, _, L),
    functor(L, F, N).

value_list_literal(Tokens, Templates, VMIn, VMOut, Lit) :-
    catch(parse_literal(Tokens, Templates, VMIn, VMOut, Lit0, _), _, fail), !,
    collect_literal_extra_goals(VMOut, VMIn, Extra), Extra == [],
    Lit0 \= le_at(_, _, _),
    Lit = Lit0,
    \+ fallback_literal(Lit).

value_place(Lits, P) :-
    findall(A, ( member(L, Lits), arg(P, L, A) ), As),
    forall(member(A, As), ( atomic(A), A \== [] )),
    sort(As, Set), length(Set, NS), length(As, NA), NS =:= NA, NS > 1.

%   The other places: the same term in every literal, or each a variable the
%   stem introduced (not in the variable map before it), which become one.
same_place(Lits, P, VMIn) :-
    findall(A, ( member(L, Lits), arg(P, L, A) ), [A1|As]),
    (   forall(member(A, As), A == A1) -> true
    ;   var(A1), \+ ( member(_-X, VMIn), X == A1 ),
        forall(member(A, As), ( var(A), \+ ( member(_-Y, VMIn), Y == A ) )),
        maplist(=(A1), As)
    ).

value_list_sentences(Kind, Stem, Items, Templates, VMIn, VMOut, Logic) :-
    foldl(value_list_sentence(Stem, Templates), Items, Gs, VMIn, VMOut),
    (   Kind == all  -> list_to_conj(Gs, Logic)
    ;   list_to_disj(Gs, Disj),
        ( Kind == none -> Logic = not(Disj) ; Logic = Disj )
    ).

value_list_sentence(Stem, Templates, Item, G, VM0, VM) :-
    append(Stem, Item, Ts),
    parse_node(Ts, [], Templates, VM0, VM, G).

list_to_disj([G], G) :- !.
list_to_disj([G|Gs], or(G, D)) :- list_to_disj(Gs, D).

value_list_note(Start, End) :-
    (   le_kbs:current_compiling_module(M), M \== (-),
        \+ catch(M:le_issue(_, value_list_sentences, _, _, Start, End), _, fail)
    ->  le_i18n:le_msg(value_list_sentences_desc, [], Desc),
        le_i18n:le_msg(value_list_sentences_fix, [], Fix),
        assertz(M:le_issue(info, value_list_sentences, Desc, Fix, Start, End))
    ;   true
    ).

%!  value_list_constant_line(+Tokens, +Templates, +VMIn, -Kind, -Stem, -NameTokens) is semidet.
%
%   "the loss is caused by any of the named perils": a stem, `any of` (or
%   `none of`, Kind none), and the name of a constant (§2.3).
value_list_constant_line(Tokens, Templates, VMIn, Kind, Stem, NameTokens) :-
    member(Key-Kind, [any_of_list-any, none_of_list-none]),
    le_i18n:kw_synonym_words(Key, KwWords),
    append(Stem, KwTail, Tokens),
    Stem = [_|_],
    length(KwWords, NK), length(KwToks, NK),
    append(KwToks, NameTokens, KwTail),
    NameTokens = [_|_],
    tokens_match_words(KwToks, KwWords),
    maplist(extract_simple_word, NameTokens, NameWords),
    forall(member(W, NameWords), atom(W)),
    catch(check_global_abbreviation(NameWords, Templates, _, VMIn, _), _, fail), !.

%   The stem completed by a variable of its own (an id the rule does not
%   use), and the membership of that variable in the constant's list.
value_list_constant_logic(Kind, Stem, NameTokens, Tokens, Templates, VMIn, VMOut, Logic) :-
    tokens_range(Tokens, Start, End),
    fresh_value_list_id(VMIn, Id),
    Stem = [First|_], arg(2, First, Loc),
    append(Stem, [word(Id, Loc)], T1),
    parse_node(T1, [], Templates, VMIn, VM1, G1),
    member_var_name(Id, V, VM1),
    maplist(extract_simple_word, NameTokens, NameWords),
    check_global_abbreviation(NameWords, Templates, List, VM1, VM2),
    collect_literal_extra_goals(VM2, VM1, Extra),
    length(Extra, NE),
    remove_leading_extra_goals(VM2, NE, VM3),
    append(Extra, [le_is_in(V, List)], Gs),
    list_to_conj([G1|Gs], Logic1),
    (   Kind == none
    ->  Logic0 = not(Logic1), VMOut = VMIn
    ;   Logic0 = Logic1, VMOut = VM3
    ),
    Logic = le_at(Logic0, Start, End).

fresh_value_list_id(VM, Id) :-
    member(C, `ABCDEFGHIJKLMNOPQRSTUVWXYZ`), atom_codes(Id, [0'L, 0'V, C]),
    \+ ( member(Name-_, VM), Name == Id ), !.

		 /*******************************
		 *    AMOUNT PHRASES (§18.4)    *
		 *******************************/

%   The keys of the amount phrases: modifiers act on all that comes before
%   them, as a policy is read; the two `of the following` phrases start a
%   value with a list.
amount_modifier_key(amount_up_to).
amount_modifier_key(amount_less).
amount_modifier_key(amount_whichever_less).
amount_modifier_key(amount_whichever_greater).

amount_key(K) :- amount_modifier_key(K).
amount_key(amount_least_of).
amount_key(amount_greatest_of).

%!  amount_keyword_at(+Tokens, -Key, -Rest) is semidet.
%
%   Tokens start with a synonym of an amount key; `less than` is not one.
amount_keyword_at(Tokens, Key, Rest) :-
    amount_key(Key),
    le_i18n:kw_synonym_words(Key, Words),
    match_word_prefix(Words, Tokens, Rest),
    \+ ( Key == amount_less, Rest = [word(W, _)|_], memberchk(W, [than, que, de, als, di]) ), !.

%   An LPS update ("… becomes <expression>"): le_lps.pl reads its amount
%   phrase itself.
lps_update_sentence(Tokens) :-
    lps_target,
    le_i18n:kw_synonym_words(lps_becomes, Ws),
    append(_, T, Tokens), match_word_prefix(Ws, T, _), !.

%   The line is a sentence of one of the program's templates as it stands:
%   its words (`up to`, `less`) are the template's, not an amount phrase.
template_sentence(Tokens, Templates, VMIn) :-
    Tokens = [_|_],
    catch(parse_literal(Tokens, Templates, VMIn, _, Lit, _), _, fail), !,
    \+ fallback_literal(Lit),
    compound(Lit), functor(Lit, F, N),
    %  the template's own words hold the phrase
    member(dict([F|DArgs], _, WV, _, _, _, _, _, _, _), Templates), length(DArgs, N),
    findall(word(W, loc(0, 0)), ( member(W, WV), atom(W) ), Ts),
    has_amount_phrase(Ts), !.

%!  has_amount_phrase(+Tokens) is semidet.
has_amount_phrase(Tokens) :-
    append(_, T, Tokens), amount_keyword_at(T, _, _), !.

%!  amount_split(+Tokens, +Templates, +VMIn, -Pre, -Value, -Id, -VM, -Lit) is semidet.
%
%   Tokens is a sentence whose last place holds an amount phrase: Pre, the
%   words before that place, and Id (an id the rule does not use) parse as a
%   sentence of a template, with Id alone in a place whose type is an amount
%   (value_kind, money_type, amount_kind: amount, limit, excess, payment ...).
%   The shortest such Pre is taken.
amount_split(Tokens0, Templates, VMIn, Pre, Value, Id, VM, Lit) :-
    has_amount_phrase(Tokens0),
    exclude(is_indent_or_comment, Tokens0, Tokens1),
    maplist(part_to_token, Tokens1, Tokens),
    fresh_amount_id(VMIn, Id),
    append(Pre, Value, Tokens),
    Pre = [_|_], Value = [V1|_], V1 \= punctuation(_, _),
    has_amount_phrase(Value),
    last(Pre, LastPre), LastPre = word(_, Loc),
    append(Pre, [word(Id, Loc)], T),
    catch(parse_literal(T, Templates, VMIn, VM, Lit, _), _, fail),
    member_var_name(Id, X, VM),
    compound(Lit),
    (   Lit = le_is(L, R), R == X
    ->  %  `P is <amount phrase>`: P an id, or a thing whose type is an
        %  amount (`the amount is ...`); not `the learner is repeating up to
        %  one full final year` (a template's own words)
        var(L),
        member(LName-LV, VM), LV == L, !,
        ( is_id(LName) -> true ; amount_type(LName) )
    ;   \+ fallback_literal(Lit),
        Lit =.. [F|Args],
        nth1(I, Args, A), A == X,
        amount_place(F, Args, I, Templates)
    ), !.

amount_place(F, Args, I, Templates) :-
    length(Args, N),
    member(dict([F|DArgs], NTs, _, _, _, _, _, _, _, _), Templates),
    length(DArgs, N),
    nth1(I, DArgs, DV),
    member(DV0-Type, NTs), DV0 == DV, !,
    amount_type(Type).

amount_type(Type) :-
    atom(Type),
    atomic_list_concat(Ws, ' ', Type), last(Ws, W0),
    atomic_list_concat(Ws2, '_', W0), last(Ws2, W),
    (   le_i18n:class_member(value_kind, W) -> true
    ;   le_i18n:class_member(money_type, W) -> true
    ;   le_i18n:class_member(amount_kind, W)
    ), W \== date, W \== time, W \== year.

fresh_amount_id(VM, Id) :-
    member(C, `ABCDEFGHIJKLMNOPQRSTUVWXYZ`), atom_codes(Id, [0'A, 0'M, C]),
    \+ ( member(Name-_, VM), Name == Id ), !.

%!  amount_expr_tokens(+Value, -Expr) is semidet.
%
%   The tokens of an arithmetic expression with min and max (language.md §7)
%   for an amount phrase: `A or B, whichever is the less` is min(A, B);
%   `A less D` is max(A - D, 0); `A, up to L` is min(A, L); `the least of the
%   following: A; B; C` is min(A, min(B, C)). Each operand is put in brackets.
amount_expr_tokens(Value0, Expr) :-
    exclude(is_indent_or_comment, Value0, Value1),
    trim_commas(Value1, Value),
    Value \== [],
    amount_expr(Value, Expr).

%   Each phrase acts on all that comes before it, as a policy is read: the
%   last modifier at the top level (outside brackets) applies to the value
%   before it. `whichever` takes that value as two, at its last `or`:
%   `K less T or M, whichever is the lesser` is min(max(K - T, 0), M).
amount_expr(Tokens, Expr) :-
    (   last_amount_modifier(Tokens, Before0, K, Arg0)
    ->  trim_commas(Before0, Before), Before \== [],
        trim_commas(Arg0, Arg),
        (   memberchk(K, [amount_whichever_less, amount_whichever_greater])
        ->  Arg == [],
            ( K == amount_whichever_less -> Fn = min ; Fn = max ),
            last_top_or(Before, A, B),
            amount_expr(A, EA), amount_expr(B, EB),
            amount_call_e(Fn, EA, EB, Expr)
        ;   Arg \== [],
            amount_expr(Before, Acc),
            amount_modifier(K-Arg, Acc, Expr)
        )
    ;   amount_keyword_at(Tokens, K, Rest), memberchk(K, [amount_least_of, amount_greatest_of])
    ->  ( K == amount_least_of -> Fn = min ; Fn = max ),
        amount_list_items(Rest, Items), Items = [_, _|_],
        amount_fold(Fn, Items, Expr)
    ;   amount_operand(Tokens, Expr)
    ).

%   The last modifier at the top level, with the tokens before and after it
%   (the words of `the least of the following` are not a modifier, though
%   the French one holds `moins`).
last_amount_modifier(Tokens, Before, K, Arg) :-
    amount_positions(Tokens, 0, [], Ps),
    Ps = [_|_], last(Ps, p(Before, K, Arg)).

amount_positions([], _, _, []).
amount_positions([T|Ts], D, RevBefore, Ps) :-
    (   D =:= 0, amount_keyword_at([T|Ts], K, After), amount_modifier_key(K)
    ->  reverse(RevBefore, Before),
        Ps = [p(Before, K, After)|Ps1],
        append(KwToks, After, [T|Ts]), reverse(KwToks, RevKw), append(RevKw, RevBefore, RevBefore1),
        amount_positions(After, D, RevBefore1, Ps1)
    ;   D =:= 0, amount_keyword_at([T|Ts], _, After)
    ->  append(KwToks, After, [T|Ts]), reverse(KwToks, RevKw), append(RevKw, RevBefore, RevBefore1),
        amount_positions(After, D, RevBefore1, Ps)
    ;   bracket_depth(T, D, D1),
        amount_positions(Ts, D1, [T|RevBefore], Ps)
    ).

last_top_or(Tokens, A, B) :-
    findall(I, ( nth0(I, Tokens, word(W, _)), le_i18n:class_member(or, W),
                 length(Pre, I), append(Pre, _, Tokens), balanced_tokens(Pre) ), Is),
    last(Is, I), length(A0, I), append(A0, [_|B0], Tokens),
    trim_commas(A0, A), trim_commas(B0, B), A \== [], B \== [].

bracket_depth(punctuation('(', _), D, D1) :- !, D1 is D + 1.
bracket_depth(punctuation(')', _), D, D1) :- !, D1 is D - 1.
bracket_depth(_, D, D).

trim_commas(Ts0, Ts) :-
    exclude(is_indent_or_comment, Ts0, Ts1),
    strip_leading_punct(Ts1, Ts2),
    strip_item_end(Ts2, Ts).

strip_leading_punct([punctuation(P, _)|Ts0], Ts) :- memberchk(P, [',', ':', ';']), !, strip_leading_punct(Ts0, Ts).
strip_leading_punct(Ts, Ts).

amount_list_items(Tokens0, Items) :-
    strip_leading_punct(Tokens0, Tokens),
    amount_split_semicolons(Tokens, Raw0),
    maplist(strip_leading_connective, Raw0, Raw),
    maplist(trim_commas, Raw, Items0),
    exclude(==([]), Items0, Items1),
    maplist(strip_list_marker, Items1, Items2),
    maplist(amount_operand, Items2, Items).

strip_leading_connective([word(W, _)|Ts], Ts) :-
    ( le_i18n:class_member(or, W) ; le_i18n:class_member(and, W) ), !.
strip_leading_connective(Ts, Ts).

amount_split_semicolons(Tokens, [Item|Items]) :-
    (   append(Item, [punctuation(';', _)|Rest], Tokens), balanced_tokens(Item)
    ->  amount_split_semicolons(Rest, Items)
    ;   Item = Tokens, Items = []
    ).

amount_fold(_, [X], X) :- !.
amount_fold(Fn, [X|Xs], E) :- amount_fold(Fn, Xs, E1), amount_call_e(Fn, X, E1, E).

amount_modifier(amount_up_to-Arg, Acc, E) :- Arg \== [], amount_operand(Arg, L), amount_call_e(min, Acc, L, E).
amount_modifier(amount_less-Arg, Acc, E) :-
    Arg \== [], amount_operand(Arg, D),
    Loc = loc(0, 0),
    append([[punctuation('(', Loc)], Acc, [punctuation('-', Loc)], D, [punctuation(')', Loc)]], Diff),
    amount_call_e(max, Diff, [number(0, Loc)], E).

amount_call(Fn, A0, B0, E) :- amount_operand(A0, A), amount_operand(B0, B), amount_call_e(Fn, A, B, E).
amount_call_e(Fn, A, B, E) :-
    Loc = loc(0, 0),
    append([[word(Fn, Loc), punctuation('(', Loc)], A, [punctuation(',', Loc)], B, [punctuation(')', Loc)]], E).

amount_operand(Ts0, Ts) :-
    trim_commas(Ts0, Ts1), Ts1 \== [],
    Loc = loc(0, 0),
    append([[punctuation('(', Loc)], Ts1, [punctuation(')', Loc)]], Ts).

%!  amount_rule_rewrite(+Head, +Body, +Indent, +Templates, -Head1, -Body1) is semidet.
%
%   A rule (or a fact, Body []) whose head ends with an amount phrase: the
%   head with an id in its place, and the body with one more condition at
%   its end, `Id = <expression>`, so that the amount is calculated after the
%   rule's conditions have named what it uses.
amount_rule_rewrite(Head, Body, Indent, Templates, Head1, Body1) :-
    amount_split(Head, Templates, [], Pre, Value, Id, _, _),
    amount_expr_tokens(Value, Expr),
    last(Pre, word(_, Loc)),
    record_amount_phrase(Loc, Value),
    append(Pre, [word(Id, Loc)], Head1),
    Line = [word(Id, Loc), punctuation('=', Loc)|Expr],
    (   Body == []
    ->  Body1 = Line
    ;   findall(N, member(indent(N, _), Body), Ns),
        ( Ns = [_|_] -> min_list(Ns, MinN) ; MinN = Indent ),
        le_i18n:class_words(and, [And|_]),
        append(Body, [indent(MinN, Loc), word(And, Loc)|Line], Body1)
    ).

%   Where a construct of §18 came from, for the wording of explanations
%   (le_api:wording_json/3): facts of the compiling module.
record_wording(Fact) :-
    (   le_kbs:current_compiling_module(M), M \== (-)
    ->  ( catch(M:Fact, _, fail) -> true ; assertz(M:Fact) )
    ;   true
    ).

record_amount_phrase(loc(S, _), Value0) :-
    integer(S), !,
    exclude(is_indent_or_comment, Value0, Value1),
    maplist(extract_simple_word, Value1, Ws0),
    exclude(==('()'), Ws0, Ws),
    phrase_text(Ws, Text),
    record_wording(le_amount_phrase(S, Text)).
record_amount_phrase(_, _).

phrase_text(Ws, Text) :-
    foldl(phrase_word, Ws, "", Text0),
    normalize_space(string(Text), Text0).

phrase_word(W, Acc, Out) :-
    (   memberchk(W, [',', ';', ':', ')'])
    ->  format(string(Out), "~w~w", [Acc, W])
    ;   Acc == "" -> format(string(Out), "~w", [W])
    ;   sub_string(Acc, _, 1, 0, "(") -> format(string(Out), "~w~w", [Acc, W])
    ;   format(string(Out), "~w ~w", [Acc, W])
    ).

%!  amount_condition_logic(+Tokens, +Children, +Templates, +VMIn, -VMOut, -Logic) is semidet.
%
%   A condition whose last place holds an amount phrase: the calculation
%   first, then the sentence with the amount in its place. The values of a
%   `the least of the following:` at the end of the line are its lines below.
amount_condition_logic(Tokens0, Children, Templates, VMIn, VMOut, Logic) :-
    (   Children == []
    ->  Tokens = Tokens0
    ;   amount_children_tokens(Children, Extra),
        append(Tokens0, Extra, Tokens)
    ),
    exclude(is_indent_or_comment, Tokens, TokensC), TokensC \== [],
    amount_split(Tokens, Templates, VMIn, Pre, Value, Id, _, _),
    amount_expr_tokens(Value, Expr),
    last(Pre, word(_, Loc)),
    record_amount_phrase(Loc, Value),
    Line = [word(Id, Loc), punctuation('=', Loc)|Expr],
    parse_node(Line, [], Templates, VMIn, VM1, G1),
    append(Pre, [word(Id, Loc)], T2),
    parse_node(T2, [], Templates, VM1, VMOut, G2),
    tokens_range(Tokens0, Start, End),
    Logic = le_at(and(G1, G2), Start, End).

%   The lines below the condition (the values of a `the least of the
%   following:`, and the modifiers on lines of their own), in order, as one
%   run of tokens: each line keeps its own `;` and `,`.
amount_children_tokens(Children, Tokens) :-
    forall(member(node(_, _, C), Children), C == []),
    findall(Ts, ( member(node(_, Ts0, []), Children), exclude(is_indent_or_comment, Ts0, Ts) ), Lines),
    Lines \== [],
    append(Lines, Tokens).

%!  swallowed_connective(+Literal, +Tokens, +Templates, +VMIn) is semidet.
%
%   Literal came from a generic fallback — "X is a Y", "X is Y", or a
%   comparison "X = Y", "X > Y", ... — with a constant on EITHER side (or
%   inside a sentence taken as its value) containing an and/or word — the
%   tell-tale of a connective swallowed into a constant (the same sign
%   suspicious_is_a / suspicious_is warn about) — and the line's conjuncts
%   parse on their own. The left side swallows it when the line's LAST
%   condition is the fallback: "otherwise the guest has an unbirthday today
%   and the percentage is 10" read le_is('the guest has an unbirthday today
%   and the percentage', 10), and "... and N mod 3 = 2" a comparison of the
%   whole line before the `=`; that alternative then never applied.
swallowed_connective(Literal, Tokens, Templates, VMIn) :-
    fallback_literal(Literal),
    sub_term(T, Literal),
    ( atom(T) ; string(T) ),
    atomic_list_concat(Ws, ' ', T),
    member(W, Ws),
    ( le_i18n:class_member(and, W) ; le_i18n:class_member(or, W) ), !,
    \+ \+ parse_inline_connective(Tokens, Templates, VMIn, _, _).

fallback_literal(Literal) :-
    compound(Literal), functor(Literal, F, 2),
    memberchk(F, [is_a, le_is, le_assign, le_equal_to, le_not_equal_to, le_gt, le_ge, le_lt, le_le]), !.

% is_aggregate(+Tokens, -Op, -ElementTokens, -ResultTokens): matches
% "<result> is the <op> of each <element> such that" (with each phrase piece —
% "is the", the operator word, "of each", "such that" — coming from the
% aggregate lexicon keys). Op is the CANONICAL operator (sum/count/average/
% min/max/list — the reasoner's functor), whatever the surface language.
is_aggregate(Tokens, Op, ElementTokens, ResultTokens) :-
    Tokens = [_, _, _, _, _, _, _, _ | _],
    % Cheap guard (this runs on every body line): the line must END with the
    % last word of a "such that" phrase.
    last(Tokens, LastTok),
    extract_simple_word(LastTok, LastW),
    le_i18n:kw_synonym_words(such_that, SuchThat),
    last(SuchThat, LastW),
    length(SuchThat, SK), length(SuchTokens, SK),
    append(Rest, SuchTokens, Tokens),
    tokens_match_words(SuchTokens, SuchThat),
    member(Op, [sum, count, average, min, max, list]),
    le_i18n:kw_synonym_words(Op, OpWords),
    le_i18n:kw_synonym_words(is_the, IsThe),
    le_i18n:kw_synonym_words(of_each, OfEach),
    (   append([IsThe, OpWords, OfEach], MidWords),
        Rest1 = Rest
    ;   %  The verb last, in a language whose verb moves (languages.csv,
        %  `word_order`: German "und der Betrag die Summe von jedem
        %  Teilbetrag ist, so dass"): the copula of "is the" stands after the
        %  element, before "such that".
        verb_last_language,
        IsThe = [Verb|ArticleWords], ArticleWords \== [],
        append(Rest1, [VerbTok], Rest),
        extract_simple_word(VerbTok, Verb),
        append([ArticleWords, OpWords, OfEach], MidWords)
    ),
    length(MidWords, ML), length(MidTokens, ML),
    append(ResultTokens, MidPlus, Rest1),
    append(MidTokens, ElementTokens, MidPlus),
    tokens_match_words(MidTokens, MidWords),
    !.

verb_last_language :-
    le_i18n:le_active_language(Lang),
    catch(le_i18n:language_param(Lang, word_order, verb_moves), _, fail).

build_aggregate_list(Tokens, VMIn, VMOut, List) :-
    ( Tokens = [word(W, _)|Rest], le_i18n:class_member(and, W) -> TokensToUse = Rest; TokensToUse = Tokens),
    maplist(extract_simple_word, TokensToUse, Words),
    (   extract_var_name(Words, Name) -> true
    ;   extract_id(Words, Name) -> true
    ;   atomic_list_concat(Words, ' ', Name)
    ),
    unify_with_vmap(Name, Var, VMIn, VMOut, true),
    List = [var(Name, Var)].

is_forall(Tokens) :-
    maplist(extract_word_atom, Tokens, Atoms0),
    optional_leading_and(Atoms0, Atoms),
    kw_words_eq(forall, Atoms).

% optional_leading_and(+Atoms0, -Atoms): strips a leading 'and' connective
% (in the active language) when present; also yields the untouched list.
optional_leading_and(Atoms, Atoms).
optional_leading_and([W|Rest], Rest) :- le_i18n:class_member(and, W).

% Split the children of a "for all cases in which" node into the condition
% nodes and the consequence nodes, divided by the "it is the case that" marker.
split_forall_children(Children, CondNodes, ConsNodes) :-
    (   has_direct_marker(Children)
    ->  split_forall_children_direct(Children, CondNodes, ConsNodes)
    ;   % The "it is the case that" marker is not a direct child of the forall.
        % This happens with inconsistent indentation (e.g. tabs mixed with
        % spaces): when the marker line is indented more deeply than its
        % condition, the hierarchy builder nests the marker and the
        % consequences under the last condition instead of as siblings of it.
        % Recover by flattening the forall subtree into document order and
        % splitting at the marker.
        flatten_forall_nodes(Children, Flat),
        split_forall_children_direct(Flat, CondNodes, ConsNodes)
    ).

has_direct_marker(Children) :-
    member(node(_, Tokens, _), Children),
    is_it_the_case(Tokens), !.

split_forall_children_direct([], [], []).
split_forall_children_direct([node(_, Tokens, Children)|Rest], [], Consequences) :-
    is_it_the_case(Tokens), !,
    ( Children == [] -> Consequences = Rest; Consequences = Children).
split_forall_children_direct([Node|Rest], [Node|Conds], Cons) :-
    split_forall_children_direct(Rest, Conds, Cons).

% Flatten a node hierarchy into a flat sibling list in document order, dropping
% the nesting (each node keeps its tokens but no children). Used to recover the
% intended condition/consequence sequence of a forall when bad indentation has
% mis-nested it.
flatten_forall_nodes([], []).
flatten_forall_nodes([node(N, Tokens, Children)|Rest], Flat) :-
    flatten_forall_nodes(Children, FlatChildren),
    flatten_forall_nodes(Rest, FlatRest),
    append([node(N, Tokens, [])|FlatChildren], FlatRest, Flat).

is_it_the_case(Tokens) :-
    maplist(extract_word_atom, Tokens, Atoms0),
    optional_leading_and(Atoms0, Atoms),
    kw_words_eq(it_the_case, Atoms).

is_not_the_case(Tokens) :-
    maplist(extract_word_atom, Tokens, Atoms),
    (   kw_words_eq(not_the_case, Atoms)
    ;   kw_words_eq(unless, Atoms)
    ;   kw_words_eq(and_unless, Atoms)
    ), !.

%!  word_negation_goal(+Tokens, +Templates, +VMIn, -GoalTokens) is semidet.
%
%   In a language that negates a sentence with a word inside it
%   (languages.csv, `negation_words`: German `nicht`, `nicht mehr`), Tokens
%   are such a sentence and GoalTokens the sentence without the word: "die
%   Person nicht das siebente Lebensjahr vollendet hat" is the negation of
%   "die Person das siebente Lebensjahr vollendet hat". Two conditions keep a
%   sentence that only happens to hold the word as it is:
%   - the sentence as written is not a sentence of a template that has the
%     word among its own words ("*ein Datum* liegt nicht vor *einem Datum*");
%   - the sentence without the word is a sentence of the program.
%   Without this, the word was taken into the value beside it ("die Person
%   nicht" as the name of somebody), and the rule gave a wrong answer with no
%   message.
word_negation_goal(Tokens, Templates, VMIn, GoalTokens) :-
    le_i18n:le_active_language(Lang),
    catch(le_i18n:language_param(Lang, negation_words, Phrases), _, fail),
    Phrases \== [],
    exclude(is_indent_or_comment, Tokens, Clean),
    %  not a sentence that opens with the words of a negation ("es nicht
    %  zutrifft, dass …"), of "for all" or of an aggregate: those have their
    %  own reading
    \+ naf_prefix_tokens(Clean, _),
    \+ is_not_the_case(Clean),
    \+ is_forall(Clean),
    \+ ( member(Key, [unless, and_unless]),
         le_i18n:kw_synonym_words(Key, KWs),
         negation_words_at(KWs, Clean, _) ),
    member(Phrase, Phrases),
    atomic_list_concat(Words, ' ', Phrase),
    append(Before, Rest0, Clean),
    negation_words_at(Words, Rest0, After),
    After \== [],
    !,
    append(Before, After, GoalTokens),
    Words = [Word|_],
    \+ written_with_word(Clean, Templates, VMIn, Word),
    sentence_parses(GoalTokens, Templates, VMIn).

negation_words_at([], Rest, Rest).
negation_words_at([W|Ws], [word(W0, _)|Ts], Rest) :- W0 == W, negation_words_at(Ws, Ts, Rest).

%   The sentence is one of a template whose own words have Word.
written_with_word(Tokens, Templates, VMIn, Word) :-
    sentence_core(Tokens, VMIn, Core, VM0),
    (   parse_literal_template(Core, Templates, VM0, _, _, Instance, true)
    ;   verb_moved_tokens(front, Core, Moved),
        parse_literal_template(Moved, Templates, VM0, _, _, Instance, true)
    ),
    is_list(Instance),
    member(X, Instance), X == Word, !.

%   The sentence (without its time, in a program for LPS) is a sentence of a
%   template of the program, or of a built-in one, as it is written or with
%   its verb moved. The generic "X ist Y" does not count: almost any words
%   are a sentence of that.
sentence_parses(Tokens, Templates, VMIn) :-
    sentence_core(Tokens, VMIn, Core, VM0),
    Core \== [],
    \+ \+ (   parse_literal_template(Core, Templates, VM0, _, _, _, true)
           ;   verb_moved_tokens(front, Core, Moved),
               parse_literal_template(Moved, Templates, VM0, _, _, _, true)
           ).

sentence_core(Tokens, VMIn, Core, VM0) :-
    (   lps_target,
        catch(le_lps:lps_split_time(Tokens, Core0, _, VMIn, VM1), _, fail)
    ->  Core = Core0, VM0 = VM1
    ;   Core = Tokens, VM0 = VMIn
    ).

% inline_naf_goal(+Tokens, -GoalTokens): when Tokens are "it is not the case that
% <goal>" (or "not the case that <goal>") with the goal on the SAME line, GoalTokens
% is that goal. Fails for the keyword-only form (goal on a nested line).
inline_naf_goal(Tokens, GoalTokens) :-
    naf_prefix_tokens(Tokens, GoalTokens),
    GoalTokens \== [].

%   Every nested line opens with "and" or "or" (none: the negation's line
%   stands alone).
continuation_lines(Children) :-
    forall(member(node(_, [word(W, _)|_], _), Children),
           ( le_i18n:class_member(and, W) ; le_i18n:class_member(or, W) )),
    forall(member(node(_, Ts, _), Children), Ts = [word(_, _)|_]).

naf_prefix_tokens(Tokens, Rest) :-
    le_i18n:kw_synonym_words(not_the_case, Words),   % longest synonyms first
    match_word_prefix(Words, Tokens, Rest),
    !.

extract_word_atom(word(A, _), A) :- !.
extract_word_atom(punctuation(P, _), P) :- !.
extract_word_atom(number(N, _), N) :- !.
extract_word_atom(_, unknown).

tokens_range([First|Rest], Start, End) :-
    arg(2, First, loc(Start, _)),
    last([First|Rest], Last),
    arg(2, Last, loc(_, End)).

:- thread_local is_a_taxonomy_edge/3.
:- thread_local is_a_type/1.
