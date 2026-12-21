// src/key-event-guard.ts
function installKeyEventGuard() {
  const w = window;
  if (w.__leKeyEventGuard)
    return;
  w.__leKeyEventGuard = true;
  for (const type of ["keydown", "keyup", "keypress"]) {
    window.addEventListener(type, (e) => {
      if (!(e instanceof KeyboardEvent))
        e.stopImmediatePropagation();
    }, true);
  }
}

// src/context-menu-theme.ts
var installed = false;
function tag(el2) {
  if (el2.classList.contains("context-view") && !el2.closest(".monaco-editor, .monaco-diff-editor, .monaco-component")) {
    el2.classList.add("monaco-component");
  }
}
function installContextMenuTheme() {
  if (installed || typeof document === "undefined" || !document.body)
    return;
  installed = true;
  document.querySelectorAll(".context-view").forEach(tag);
  new MutationObserver((mutations) => {
    for (const m of mutations) {
      m.addedNodes.forEach((n) => {
        if (!(n instanceof Element))
          return;
        tag(n);
        n.querySelectorAll(".context-view").forEach(tag);
      });
    }
  }).observe(document.body, { childList: true, subtree: true });
}

// src/generated/i18nData.ts
var keywords = {
  "en": {
    "kb_open": [
      [
        "the",
        "knowledge",
        "base"
      ]
    ],
    "kb_include": [
      [
        "includes"
      ]
    ],
    "kb_extends": [
      [
        "extends"
      ]
    ],
    "contract_open": [
      [
        "the",
        "contract"
      ]
    ],
    "contract_states": [
      [
        "states",
        "that"
      ]
    ],
    "resources_include": [
      [
        "includes",
        "these",
        "resources"
      ]
    ],
    "facts_background_include": [
      [
        "the",
        "facts",
        "background",
        "includes",
        "these",
        "resources"
      ]
    ],
    "scenarios_include": [
      [
        "includes",
        "these",
        "scenarios"
      ]
    ],
    "scenario": [
      [
        "scenario"
      ]
    ],
    "query": [
      [
        "query"
      ]
    ],
    "ontology": [
      [
        "the",
        "ontology",
        "is"
      ]
    ],
    "predicates": [
      [
        "the",
        "predicates",
        "are"
      ]
    ],
    "templates": [
      [
        "the",
        "templates",
        "are"
      ]
    ],
    "fluents": [
      [
        "the",
        "fluents",
        "are"
      ]
    ],
    "events": [
      [
        "the",
        "events",
        "are"
      ]
    ],
    "actions": [
      [
        "the",
        "actions",
        "are"
      ]
    ],
    "prolog_events": [
      [
        "the",
        "prolog",
        "events",
        "are"
      ]
    ],
    "constants": [
      [
        "the",
        "constants",
        "are"
      ]
    ],
    "functions": [
      [
        "the",
        "functions",
        "are"
      ]
    ],
    "constant_value_of": [
      [
        "the",
        "value",
        "of"
      ]
    ],
    "meta_target": [
      [
        "the",
        "target",
        "language",
        "is"
      ]
    ],
    "marker": [
      [
        "section"
      ]
    ],
    "marker_is": [
      [
        "is"
      ]
    ],
    "marker_applies_where": [
      [
        "applies",
        "where"
      ]
    ],
    "annexes": [
      [
        "the",
        "annexes",
        "to",
        "the",
        "knowledge",
        "base",
        "are"
      ],
      [
        "the",
        "annexes",
        "to",
        "the",
        "contract",
        "are"
      ]
    ],
    "guard": [
      [
        "the",
        "facts",
        "background"
      ],
      [
        "the",
        "constants",
        "are"
      ],
      [
        "the",
        "predicates"
      ],
      [
        "the",
        "knowledge"
      ],
      [
        "the",
        "templates"
      ],
      [
        "the",
        "functions"
      ],
      [
        "the",
        "contract"
      ],
      [
        "the",
        "ontology"
      ],
      [
        "the",
        "fluents"
      ],
      [
        "the",
        "actions"
      ],
      [
        "the",
        "events"
      ],
      [
        "the",
        "prolog"
      ],
      [
        "the",
        "target"
      ],
      [
        "scenario"
      ],
      [
        "query"
      ]
    ],
    "reserved_word": [
      [
        "predicates"
      ],
      [
        "knowledge"
      ],
      [
        "templates"
      ],
      [
        "functions"
      ],
      [
        "contract"
      ],
      [
        "ontology"
      ],
      [
        "fluents"
      ],
      [
        "actions"
      ],
      [
        "events"
      ],
      [
        "prolog"
      ],
      [
        "target"
      ]
    ],
    "expects": [
      [
        "expects"
      ]
    ],
    "answers": [
      [
        "answers"
      ]
    ],
    "and_unknowns": [
      [
        "and",
        "unknowns"
      ]
    ],
    "and_any_unknowns": [
      [
        "and",
        "any",
        "unknowns"
      ]
    ],
    "rule": [
      [
        "rule"
      ]
    ],
    "does_not_apply": [
      [
        "does",
        "not",
        "apply"
      ]
    ],
    "if": [
      [
        "if"
      ]
    ],
    "only_if": [
      [
        "only",
        "if"
      ]
    ],
    "unless": [
      [
        "unless"
      ]
    ],
    "and_unless": [
      [
        "and",
        "unless"
      ]
    ],
    "and": [
      [
        "and"
      ]
    ],
    "or": [
      [
        "or"
      ]
    ],
    "either": [
      [
        "either"
      ]
    ],
    "any_of": [
      [
        "any",
        "of"
      ]
    ],
    "all_of": [
      [
        "all",
        "of"
      ]
    ],
    "any_of_the_following": [
      [
        "any",
        "of",
        "the",
        "following"
      ]
    ],
    "none_of_the_following": [
      [
        "none",
        "of",
        "the",
        "following"
      ]
    ],
    "all_of_the_following": [
      [
        "each",
        "of",
        "the",
        "following"
      ],
      [
        "all",
        "of",
        "the",
        "following"
      ]
    ],
    "any_of_list": [
      [
        "any",
        "of"
      ]
    ],
    "none_of_list": [
      [
        "none",
        "of"
      ]
    ],
    "amount_up_to": [
      [
        "subject",
        "to",
        "a",
        "maximum",
        "of"
      ],
      [
        "but",
        "not",
        "more",
        "than"
      ],
      [
        "up",
        "to"
      ]
    ],
    "amount_less": [
      [
        "less"
      ]
    ],
    "amount_whichever_less": [
      [
        "whichever",
        "is",
        "the",
        "smaller"
      ],
      [
        "whichever",
        "is",
        "the",
        "lesser"
      ],
      [
        "whichever",
        "is",
        "the",
        "lower"
      ],
      [
        "whichever",
        "is",
        "the",
        "less"
      ],
      [
        "whichever",
        "is",
        "smaller"
      ],
      [
        "whichever",
        "is",
        "lower"
      ],
      [
        "whichever",
        "is",
        "less"
      ]
    ],
    "amount_whichever_greater": [
      [
        "whichever",
        "is",
        "the",
        "greater"
      ],
      [
        "whichever",
        "is",
        "the",
        "higher"
      ],
      [
        "whichever",
        "is",
        "the",
        "larger"
      ],
      [
        "whichever",
        "is",
        "greater"
      ],
      [
        "whichever",
        "is",
        "higher"
      ],
      [
        "whichever",
        "is",
        "larger"
      ]
    ],
    "amount_least_of": [
      [
        "the",
        "smallest",
        "of",
        "the",
        "following"
      ],
      [
        "the",
        "lesser",
        "of",
        "the",
        "following"
      ],
      [
        "the",
        "lowest",
        "of",
        "the",
        "following"
      ],
      [
        "the",
        "least",
        "of",
        "the",
        "following"
      ]
    ],
    "amount_greatest_of": [
      [
        "the",
        "greatest",
        "of",
        "the",
        "following"
      ],
      [
        "the",
        "highest",
        "of",
        "the",
        "following"
      ],
      [
        "the",
        "largest",
        "of",
        "the",
        "following"
      ]
    ],
    "at_least_one_of": [
      [
        "at",
        "least",
        "one",
        "of"
      ]
    ],
    "one": [
      [
        "one"
      ]
    ],
    "of": [
      [
        "of"
      ]
    ],
    "all": [
      [
        "all"
      ]
    ],
    "not_the_case": [
      [
        "it",
        "is",
        "not",
        "the",
        "case",
        "that"
      ],
      [
        "not",
        "the",
        "case",
        "that"
      ]
    ],
    "forall": [
      [
        "for",
        "all",
        "cases",
        "in",
        "which"
      ]
    ],
    "it_the_case": [
      [
        "it",
        "is",
        "the",
        "case",
        "that"
      ]
    ],
    "for_case": [
      [
        "for",
        "case"
      ]
    ],
    "it_is_true_that": [
      [
        "it",
        "is",
        "true",
        "that"
      ]
    ],
    "it_is": [
      [
        "it",
        "is"
      ]
    ],
    "whether": [
      [
        "whether"
      ]
    ],
    "known_as": [
      [
        "known",
        "as"
      ]
    ],
    "by_default": [
      [
        "by",
        "default"
      ]
    ],
    "defines_global": [
      [
        "defines",
        "global"
      ]
    ],
    "opposite": [
      [
        "opposite"
      ]
    ],
    "synonym": [
      [
        "synonym"
      ]
    ],
    "prepositional": [
      [
        "prepositional"
      ],
      [
        "composite"
      ]
    ],
    "unknown": [
      [
        "assumable"
      ],
      [
        "unknown"
      ],
      [
        "assumed"
      ]
    ],
    "undefined": [
      [
        "scenario",
        "element"
      ],
      [
        "undefined"
      ]
    ],
    "article": [
      [
        "some"
      ],
      [
        "the"
      ],
      [
        "an"
      ],
      [
        "a"
      ]
    ],
    "ignorable": [
      [
        "were"
      ],
      [
        "have"
      ],
      [
        "does"
      ],
      [
        "been"
      ],
      [
        "the"
      ],
      [
        "are"
      ],
      [
        "was"
      ],
      [
        "has"
      ],
      [
        "had"
      ],
      [
        "did"
      ],
      [
        "an"
      ],
      [
        "do"
      ],
      [
        "a"
      ]
    ],
    "reserved": [
      [
        "unless"
      ],
      [
        "says"
      ],
      [
        "that"
      ],
      [
        "and"
      ],
      [
        "if"
      ],
      [
        "or"
      ]
    ],
    "qualifier": [
      [
        "previous"
      ],
      [
        "original"
      ],
      [
        "seventh"
      ],
      [
        "another"
      ],
      [
        "current"
      ],
      [
        "second"
      ],
      [
        "fourth"
      ],
      [
        "eighth"
      ],
      [
        "single"
      ],
      [
        "first"
      ],
      [
        "third"
      ],
      [
        "fifth"
      ],
      [
        "sixth"
      ],
      [
        "ninth"
      ],
      [
        "tenth"
      ],
      [
        "other"
      ],
      [
        "given"
      ],
      [
        "next"
      ],
      [
        "last"
      ],
      [
        "same"
      ],
      [
        "new"
      ]
    ],
    "copula": [
      [
        "were"
      ],
      [
        "are"
      ],
      [
        "was"
      ],
      [
        "is"
      ]
    ],
    "definite_article": [
      [
        "the"
      ]
    ],
    "determiner_definite": [
      [
        "this"
      ]
    ],
    "each": [
      [
        "each"
      ]
    ],
    "wh_var": [
      [
        "which"
      ],
      [
        "what"
      ]
    ],
    "who": [
      [
        "who"
      ]
    ],
    "what": [
      [
        "what"
      ]
    ],
    "when": [
      [
        "when"
      ]
    ],
    "where": [
      [
        "where"
      ]
    ],
    "which": [
      [
        "which"
      ]
    ],
    "meta_marker": [
      [
        "that"
      ],
      [
        "says"
      ]
    ],
    "that": [
      [
        "that"
      ]
    ],
    "is_a": [
      [
        "is",
        "an"
      ],
      [
        "is",
        "of"
      ],
      [
        "is",
        "a"
      ]
    ],
    "sum": [
      [
        "sum"
      ]
    ],
    "count": [
      [
        "count"
      ]
    ],
    "average": [
      [
        "average"
      ]
    ],
    "min": [
      [
        "minimum"
      ],
      [
        "min"
      ]
    ],
    "max": [
      [
        "maximum"
      ],
      [
        "max"
      ]
    ],
    "list": [
      [
        "list"
      ]
    ],
    "is_the": [
      [
        "is",
        "the"
      ]
    ],
    "of_each": [
      [
        "of",
        "each"
      ]
    ],
    "such_that": [
      [
        "such",
        "that"
      ]
    ],
    "assuming": [
      [
        "assuming"
      ]
    ],
    "assuming_and": [
      [
        "and"
      ]
    ],
    "article_narrow": [
      [
        "the"
      ],
      [
        "an"
      ],
      [
        "a"
      ]
    ],
    "connective_heuristic": [
      [
        "between"
      ],
      [
        "within"
      ],
      [
        "under"
      ],
      [
        "from"
      ],
      [
        "with"
      ],
      [
        "were"
      ],
      [
        "that"
      ],
      [
        "than"
      ],
      [
        "into"
      ],
      [
        "over"
      ],
      [
        "the"
      ],
      [
        "for"
      ],
      [
        "and"
      ],
      [
        "are"
      ],
      [
        "was"
      ],
      [
        "an"
      ],
      [
        "in"
      ],
      [
        "on"
      ],
      [
        "at"
      ],
      [
        "to"
      ],
      [
        "of"
      ],
      [
        "by"
      ],
      [
        "or"
      ],
      [
        "is"
      ],
      [
        "as"
      ],
      [
        "a"
      ]
    ],
    "value_kind": [
      [
        "percentage"
      ],
      [
        "amount"
      ],
      [
        "number"
      ],
      [
        "count"
      ],
      [
        "date"
      ],
      [
        "time"
      ],
      [
        "year"
      ],
      [
        "sum"
      ]
    ],
    "money_type": [
      [
        "deduction"
      ],
      [
        "allowance"
      ],
      [
        "payment"
      ],
      [
        "premium"
      ],
      [
        "dollars"
      ],
      [
        "amount"
      ],
      [
        "charge"
      ],
      [
        "income"
      ],
      [
        "salary"
      ],
      [
        "pounds"
      ],
      [
        "money"
      ],
      [
        "price"
      ],
      [
        "wages"
      ],
      [
        "euros"
      ],
      [
        "cost"
      ],
      [
        "wage"
      ],
      [
        "sum"
      ],
      [
        "fee"
      ],
      [
        "tax"
      ]
    ],
    "amount_kind": [
      [
        "compensation"
      ],
      [
        "deductible"
      ],
      [
        "settlement"
      ],
      [
        "indemnity"
      ],
      [
        "benefit"
      ],
      [
        "reserve"
      ],
      [
        "balance"
      ],
      [
        "excess"
      ],
      [
        "payout"
      ],
      [
        "limit"
      ],
      [
        "value"
      ],
      [
        "total"
      ],
      [
        "loss"
      ],
      [
        "rate"
      ]
    ],
    "image": [
      [
        "image"
      ]
    ],
    "lps_when": [
      [
        "when"
      ]
    ],
    "lps_then": [
      [
        "then"
      ]
    ],
    "lps_if": [
      [
        "if"
      ]
    ],
    "lps_initially": [
      [
        "initially"
      ]
    ],
    "lps_must_not": [
      [
        "it",
        "must",
        "not",
        "be",
        "true",
        "that"
      ]
    ],
    "lps_goal": [
      [
        "the",
        "goal",
        "is",
        "that"
      ]
    ],
    "lps_initiate": [
      [
        "initiate"
      ]
    ],
    "lps_terminate": [
      [
        "terminate"
      ]
    ],
    "lps_that_is": [
      [
        "that",
        "is"
      ]
    ],
    "lps_becomes": [
      [
        "becomes"
      ]
    ],
    "lps_at": [
      [
        "at"
      ]
    ],
    "lps_from": [
      [
        "from"
      ]
    ],
    "lps_to": [
      [
        "to"
      ]
    ],
    "lps_max_time": [
      [
        "the",
        "maximum",
        "time",
        "is"
      ]
    ],
    "lps_max_real_time": [
      [
        "the",
        "maximum",
        "real",
        "time",
        "is"
      ]
    ],
    "lps_min_cycle_time": [
      [
        "the",
        "minimum",
        "cycle",
        "time",
        "is"
      ]
    ],
    "lps_this_law_replaces": [
      [
        "this",
        "law",
        "replaces",
        "law"
      ]
    ],
    "lps_this_constraint_replaces": [
      [
        "this",
        "constraint",
        "replaces",
        "constraint"
      ]
    ],
    "lps_of": [
      [
        "of"
      ]
    ],
    "provenance_required": [
      [
        "scenario",
        "facts",
        "require",
        "provenance"
      ]
    ],
    "memorable": [
      [
        "memorable"
      ],
      [
        "memoised"
      ],
      [
        "memoized"
      ],
      [
        "cached"
      ]
    ],
    "chain_of": [
      [
        "chain",
        "of"
      ]
    ],
    "one_value": [
      [
        "single",
        "valued"
      ],
      [
        "one",
        "value"
      ]
    ],
    "judged": [
      [
        "open",
        "textured"
      ],
      [
        "evaluative"
      ],
      [
        "judged"
      ]
    ],
    "according_to": [
      [
        "according",
        "to"
      ]
    ],
    "as_stated_in": [
      [
        "as",
        "stated",
        "in"
      ]
    ],
    "at_locator": [
      [
        "at"
      ]
    ],
    "because": [
      [
        "because"
      ]
    ],
    "with_provenance": [
      [
        "with",
        "provenance"
      ]
    ],
    "confer": [
      [
        "confer"
      ]
    ],
    "otherwise": [
      [
        "otherwise"
      ]
    ],
    "table_open": [
      [
        "the",
        "table"
      ]
    ],
    "table_word": [
      [
        "table"
      ]
    ],
    "table_loaded_from": [
      [
        "loaded",
        "from"
      ]
    ],
    "table_with": [
      [
        "with"
      ]
    ],
    "first_match": [
      [
        "first",
        "match"
      ]
    ],
    "all_matches": [
      [
        "all",
        "matches"
      ]
    ],
    "unique_match": [
      [
        "unique",
        "match"
      ]
    ],
    "table_any": [
      [
        "any"
      ]
    ],
    "section_applicability": [
      [
        "applicability"
      ]
    ],
    "section_question": [
      [
        "question"
      ]
    ],
    "section_remedy": [
      [
        "remedy"
      ]
    ],
    "services_include": [
      [
        "includes",
        "these",
        "services"
      ]
    ],
    "service_at": [
      [
        "at"
      ]
    ],
    "service_as": [
      [
        "as",
        "an"
      ],
      [
        "as",
        "a"
      ],
      [
        "as"
      ]
    ],
    "via_service": [
      [
        "via",
        "service"
      ]
    ],
    "kind_semantic_matcher": [
      [
        "semantic",
        "matcher"
      ]
    ],
    "flip_query": [
      [
        "which",
        "minimal",
        "change",
        "to",
        "the",
        "scenario",
        "makes",
        "it",
        "the",
        "case",
        "that"
      ],
      [
        "which",
        "minimal",
        "changes",
        "to",
        "the",
        "scenario",
        "make",
        "it",
        "the",
        "case",
        "that"
      ]
    ],
    "cases_query": [
      [
        "which",
        "cases",
        "make",
        "it",
        "the",
        "case",
        "that"
      ],
      [
        "which",
        "case",
        "makes",
        "it",
        "the",
        "case",
        "that"
      ]
    ],
    "case_exists_query": [
      [
        "is",
        "there",
        "a",
        "case",
        "in",
        "which"
      ],
      [
        "can",
        "it",
        "be",
        "the",
        "case",
        "that"
      ]
    ],
    "changes": [
      [
        "changes"
      ]
    ],
    "view_open": [
      [
        "the",
        "view"
      ]
    ],
    "view_title": [
      [
        "the",
        "title",
        "is"
      ]
    ],
    "view_case_scenario": [
      [
        "the",
        "case",
        "is",
        "a",
        "scenario"
      ]
    ],
    "view_with_documents": [
      [
        "with",
        "the",
        "documents",
        "it",
        "is",
        "stated",
        "in"
      ],
      [
        "with",
        "the",
        "document",
        "it",
        "is",
        "stated",
        "in"
      ]
    ],
    "view_case_about": [
      [
        "the",
        "case",
        "is",
        "about"
      ]
    ],
    "view_facts_about": [
      [
        "the",
        "facts",
        "about"
      ]
    ],
    "view_are": [
      [
        "are"
      ]
    ],
    "view_judgments": [
      [
        "the",
        "judgments",
        "are"
      ]
    ],
    "view_other_facts": [
      [
        "the",
        "other",
        "facts",
        "can",
        "be",
        "added"
      ]
    ],
    "view_no_other_facts": [
      [
        "the",
        "other",
        "facts",
        "cannot",
        "be",
        "added"
      ]
    ],
    "view_sources": [
      [
        "every",
        "fact",
        "shows",
        "who",
        "states",
        "it"
      ]
    ],
    "view_one_at_a_time": [
      [
        "the",
        "facts",
        "are",
        "asked",
        "one",
        "at",
        "a",
        "time"
      ]
    ],
    "view_question_for": [
      [
        "the",
        "question",
        "for"
      ]
    ],
    "view_result_query": [
      [
        "the",
        "result",
        "is",
        "the",
        "answer",
        "to",
        "query"
      ]
    ],
    "view_headed_by": [
      [
        "headed",
        "by"
      ]
    ],
    "view_in": [
      [
        "in"
      ]
    ],
    "view_result_whether": [
      [
        "the",
        "result",
        "is",
        "whether"
      ]
    ],
    "view_result_reads": [
      [
        "the",
        "result",
        "reads"
      ]
    ],
    "view_when_holds": [
      [
        "when",
        "it",
        "holds"
      ]
    ],
    "view_when_not": [
      [
        "when",
        "it",
        "does",
        "not"
      ]
    ],
    "view_citations": [
      [
        "the",
        "result",
        "shows",
        "its",
        "citations"
      ]
    ],
    "view_reasons": [
      [
        "the",
        "result",
        "shows",
        "its",
        "reasons"
      ]
    ],
    "view_stage": [
      [
        "the",
        "result",
        "shows",
        "the",
        "stage",
        "it",
        "reaches"
      ]
    ],
    "view_missing": [
      [
        "the",
        "result",
        "asks",
        "what",
        "is",
        "missing"
      ]
    ],
    "view_flipped": [
      [
        "the",
        "result",
        "can",
        "be",
        "flipped"
      ]
    ],
    "view_as": [
      [
        "as"
      ]
    ],
    "view_compare": [
      [
        "the",
        "result",
        "is",
        "compared",
        "with",
        "scenario"
      ]
    ],
    "view_answers_to": [
      [
        "the",
        "answers",
        "to"
      ]
    ],
    "view_listed_as": [
      [
        "are",
        "listed",
        "as"
      ]
    ],
    "view_flagged": [
      [
        "the",
        "case",
        "is",
        "flagged",
        "as"
      ]
    ],
    "view_flag_when": [
      [
        "when"
      ]
    ],
    "view_flag_when_query": [
      [
        "when",
        "query"
      ]
    ],
    "view_has_answer": [
      [
        "has",
        "an",
        "answer"
      ]
    ],
    "view_numbers_shown": [
      [
        "the",
        "numbers",
        "are",
        "shown",
        "with"
      ]
    ],
    "view_decimals": [
      [
        "decimals"
      ]
    ],
    "view_documents": [
      [
        "the",
        "documents",
        "of",
        "the",
        "case",
        "are",
        "shown",
        "beside",
        "the",
        "facts"
      ],
      [
        "the",
        "document",
        "of",
        "the",
        "case",
        "is",
        "shown",
        "beside",
        "the",
        "facts"
      ]
    ],
    "view_cases": [
      [
        "the",
        "cases",
        "are",
        "listed",
        "with",
        "their",
        "results"
      ]
    ],
    "view_draft": [
      [
        "the",
        "draft",
        "reads"
      ]
    ],
    "view_flip_keeps": [
      [
        "the",
        "flip",
        "keeps"
      ]
    ],
    "view_section": [
      [
        "the",
        "section"
      ]
    ],
    "view_reads": [
      [
        "reads"
      ]
    ],
    "cells_open": [
      [
        "the",
        "cells",
        "of",
        "service"
      ]
    ],
    "cells_are": [
      [
        "are"
      ]
    ],
    "cells_sheet": [
      [
        "the",
        "sheet",
        "is"
      ]
    ],
    "cells_cell": [
      [
        "the",
        "cell"
      ]
    ],
    "notice_start": [
      [
        "spdx-license-identifier:"
      ],
      [
        "licensed",
        "under"
      ],
      [
        "legal",
        "notice"
      ],
      [
        "disclaimer"
      ],
      [
        "copyright"
      ],
      [
        "licence"
      ],
      [
        "license"
      ],
      [
        "(c)"
      ],
      [
        "\xA9"
      ]
    ],
    "lps_time_noun": [
      [
        "time"
      ]
    ]
  },
  "pt": {
    "kb_open": [
      [
        "a",
        "base",
        "de",
        "conhecimento"
      ]
    ],
    "kb_include": [
      [
        "inclui"
      ]
    ],
    "kb_extends": [
      [
        "estende"
      ]
    ],
    "contract_open": [
      [
        "o",
        "contrato"
      ]
    ],
    "contract_states": [
      [
        "estabelece",
        "que"
      ]
    ],
    "resources_include": [
      [
        "inclui",
        "estes",
        "recursos"
      ]
    ],
    "facts_background_include": [
      [
        "o",
        "contexto",
        "dos",
        "factos",
        "inclui",
        "estes",
        "recursos"
      ]
    ],
    "scenarios_include": [
      [
        "inclui",
        "estes",
        "cen\xE1rios"
      ]
    ],
    "scenario": [
      [
        "cen\xE1rio"
      ]
    ],
    "query": [
      [
        "consulta"
      ]
    ],
    "ontology": [
      [
        "a",
        "ontologia",
        "\xE9"
      ]
    ],
    "predicates": [
      [
        "os",
        "predicados",
        "s\xE3o"
      ]
    ],
    "templates": [
      [
        "os",
        "modelos",
        "s\xE3o"
      ]
    ],
    "fluents": [
      [
        "os",
        "fluentes",
        "s\xE3o"
      ]
    ],
    "events": [
      [
        "os",
        "eventos",
        "s\xE3o"
      ]
    ],
    "actions": [
      [
        "as",
        "a\xE7\xF5es",
        "s\xE3o"
      ]
    ],
    "prolog_events": [
      [
        "os",
        "eventos",
        "prolog",
        "s\xE3o"
      ]
    ],
    "constants": [
      [
        "as",
        "constantes",
        "s\xE3o"
      ]
    ],
    "functions": [
      [
        "as",
        "fun\xE7\xF5es",
        "s\xE3o"
      ]
    ],
    "constant_value_of": [
      [
        "o",
        "valor",
        "de"
      ]
    ],
    "meta_target": [
      [
        "a",
        "linguagem",
        "alvo",
        "\xE9"
      ]
    ],
    "marker": [
      [
        "sec\xE7\xE3o"
      ],
      [
        "se\xE7\xE3o"
      ]
    ],
    "marker_is": [
      [
        "\xE9"
      ]
    ],
    "marker_applies_where": [
      [
        "aplica-se",
        "quando"
      ],
      [
        "aplica-se",
        "onde"
      ]
    ],
    "annexes": [
      [
        "os",
        "anexos",
        "\xE0",
        "base",
        "de",
        "conhecimento",
        "s\xE3o"
      ],
      [
        "os",
        "anexos",
        "ao",
        "contrato",
        "s\xE3o"
      ]
    ],
    "guard": [
      [
        "a",
        "base",
        "de",
        "conhecimento"
      ],
      [
        "o",
        "contexto",
        "dos",
        "factos"
      ],
      [
        "os",
        "predicados",
        "s\xE3o"
      ],
      [
        "os",
        "eventos",
        "prolog"
      ],
      [
        "as",
        "constantes",
        "s\xE3o"
      ],
      [
        "a",
        "linguagem",
        "alvo"
      ],
      [
        "os",
        "fluentes",
        "s\xE3o"
      ],
      [
        "os",
        "modelos",
        "s\xE3o"
      ],
      [
        "as",
        "fun\xE7\xF5es",
        "s\xE3o"
      ],
      [
        "os",
        "eventos",
        "s\xE3o"
      ],
      [
        "a",
        "ontologia",
        "\xE9"
      ],
      [
        "as",
        "a\xE7\xF5es",
        "s\xE3o"
      ],
      [
        "o",
        "contrato"
      ],
      [
        "consulta"
      ],
      [
        "cen\xE1rio"
      ]
    ],
    "reserved_word": [
      [
        "predicados"
      ],
      [
        "ontologia"
      ],
      [
        "linguagem"
      ],
      [
        "contrato"
      ],
      [
        "fluentes"
      ],
      [
        "modelos"
      ],
      [
        "fun\xE7\xF5es"
      ],
      [
        "eventos"
      ],
      [
        "base"
      ]
    ],
    "expects": [
      [
        "espera"
      ]
    ],
    "answers": [
      [
        "respostas"
      ]
    ],
    "and_unknowns": [
      [
        "e",
        "desconhecidos"
      ]
    ],
    "and_any_unknowns": [
      [
        "e",
        "quaisquer",
        "desconhecidos"
      ]
    ],
    "rule": [
      [
        "regra"
      ]
    ],
    "does_not_apply": [
      [
        "n\xE3o",
        "se",
        "aplica"
      ]
    ],
    "if": [
      [
        "se"
      ]
    ],
    "only_if": [
      [
        "somente",
        "se"
      ],
      [
        "apenas",
        "se"
      ]
    ],
    "unless": [
      [
        "a",
        "menos",
        "que"
      ],
      [
        "salvo",
        "se"
      ]
    ],
    "and_unless": [
      [
        "e",
        "a",
        "menos",
        "que"
      ],
      [
        "e",
        "salvo",
        "se"
      ]
    ],
    "and": [
      [
        "e"
      ]
    ],
    "or": [
      [
        "ou"
      ]
    ],
    "either": [
      [
        "uma",
        "das",
        "seguintes"
      ],
      [
        "um",
        "dos",
        "seguintes"
      ]
    ],
    "any_of": [
      [
        "alguma",
        "das",
        "seguintes"
      ],
      [
        "algum",
        "dos",
        "seguintes"
      ]
    ],
    "all_of": [
      [
        "todas",
        "as",
        "seguintes"
      ],
      [
        "todos",
        "os",
        "seguintes"
      ]
    ],
    "any_of_the_following": [
      [
        "qualquer",
        "dos",
        "seguintes"
      ],
      [
        "qualquer",
        "das",
        "seguintes"
      ],
      [
        "uma",
        "das",
        "seguintes"
      ],
      [
        "um",
        "dos",
        "seguintes"
      ]
    ],
    "none_of_the_following": [
      [
        "nenhuma",
        "das",
        "seguintes"
      ],
      [
        "nenhum",
        "dos",
        "seguintes"
      ]
    ],
    "all_of_the_following": [
      [
        "cada",
        "um",
        "dos",
        "seguintes"
      ],
      [
        "todos",
        "os",
        "seguintes"
      ],
      [
        "todas",
        "as",
        "seguintes"
      ]
    ],
    "any_of_list": [
      [
        "qualquer",
        "de"
      ],
      [
        "alguma",
        "de"
      ],
      [
        "algum",
        "de"
      ]
    ],
    "none_of_list": [
      [
        "nenhuma",
        "de"
      ],
      [
        "nenhum",
        "de"
      ]
    ],
    "amount_up_to": [
      [
        "at\xE9",
        "ao",
        "m\xE1ximo",
        "de"
      ],
      [
        "no",
        "m\xE1ximo"
      ],
      [
        "at\xE9"
      ]
    ],
    "amount_less": [
      [
        "deduzido",
        "de"
      ],
      [
        "deduzida",
        "de"
      ],
      [
        "menos"
      ]
    ],
    "amount_whichever_less": [
      [
        "consoante",
        "o",
        "que",
        "for",
        "menor"
      ],
      [
        "o",
        "que",
        "for",
        "menor"
      ]
    ],
    "amount_whichever_greater": [
      [
        "consoante",
        "o",
        "que",
        "for",
        "maior"
      ],
      [
        "o",
        "que",
        "for",
        "maior"
      ]
    ],
    "amount_least_of": [
      [
        "o",
        "menor",
        "dos",
        "seguintes",
        "valores"
      ],
      [
        "o",
        "menor",
        "dos",
        "seguintes"
      ]
    ],
    "amount_greatest_of": [
      [
        "o",
        "maior",
        "dos",
        "seguintes",
        "valores"
      ],
      [
        "o",
        "maior",
        "dos",
        "seguintes"
      ]
    ],
    "at_least_one_of": [
      [
        "pelo",
        "menos",
        "uma",
        "das",
        "seguintes"
      ],
      [
        "pelo",
        "menos",
        "um",
        "dos",
        "seguintes"
      ]
    ],
    "one": [
      [
        "uma"
      ],
      [
        "um"
      ]
    ],
    "of": [
      [
        "de"
      ]
    ],
    "all": [
      [
        "todas"
      ],
      [
        "todos"
      ]
    ],
    "not_the_case": [
      [
        "n\xE3o",
        "se",
        "verifica",
        "que"
      ],
      [
        "n\xE3o",
        "\xE9",
        "o",
        "caso",
        "que"
      ]
    ],
    "forall": [
      [
        "para",
        "todos",
        "os",
        "casos",
        "em",
        "que"
      ]
    ],
    "it_the_case": [
      [
        "verifica-se",
        "que"
      ],
      [
        "\xE9",
        "o",
        "caso",
        "que"
      ]
    ],
    "for_case": [
      [
        "para",
        "o",
        "caso"
      ]
    ],
    "it_is_true_that": [
      [
        "\xE9",
        "verdade",
        "que"
      ]
    ],
    "it_is": [
      [
        "\xE9"
      ]
    ],
    "whether": [
      [
        "se"
      ]
    ],
    "known_as": [
      [
        "conhecido",
        "como"
      ]
    ],
    "by_default": [
      [
        "por",
        "omiss\xE3o"
      ],
      [
        "por",
        "defeito"
      ],
      [
        "por",
        "padr\xE3o"
      ]
    ],
    "defines_global": [
      [
        "define",
        "global"
      ]
    ],
    "opposite": [
      [
        "oposto"
      ]
    ],
    "synonym": [
      [
        "sin\xF3nimo"
      ],
      [
        "sin\xF4nimo"
      ]
    ],
    "prepositional": [
      [
        "preposicional"
      ],
      [
        "composto"
      ],
      [
        "composta"
      ]
    ],
    "unknown": [
      [
        "desconhecido"
      ],
      [
        "desconhecida"
      ],
      [
        "assum\xEDvel"
      ],
      [
        "assumido"
      ],
      [
        "assumida"
      ]
    ],
    "undefined": [
      [
        "elemento",
        "de",
        "cen\xE1rio"
      ],
      [
        "indefinido"
      ],
      [
        "indefinida"
      ]
    ],
    "article": [
      [
        "alguma"
      ],
      [
        "algum"
      ],
      [
        "umas"
      ],
      [
        "uma"
      ],
      [
        "uns"
      ],
      [
        "um"
      ],
      [
        "os"
      ],
      [
        "as"
      ],
      [
        "o"
      ],
      [
        "a"
      ]
    ],
    "ignorable": [
      [
        "tinham"
      ],
      [
        "foram"
      ],
      [
        "tinha"
      ],
      [
        "eram"
      ],
      [
        "sido"
      ],
      [
        "uma"
      ],
      [
        "s\xE3o"
      ],
      [
        "era"
      ],
      [
        "foi"
      ],
      [
        "tem"
      ],
      [
        "t\xEAm"
      ],
      [
        "um"
      ],
      [
        "os"
      ],
      [
        "as"
      ],
      [
        "o"
      ],
      [
        "a"
      ]
    ],
    "reserved": [
      [
        "diz"
      ],
      [
        "que"
      ],
      [
        "se"
      ],
      [
        "ou"
      ],
      [
        "e"
      ]
    ],
    "qualifier": [
      [
        "primeiro"
      ],
      [
        "primeira"
      ],
      [
        "terceiro"
      ],
      [
        "terceira"
      ],
      [
        "anterior"
      ],
      [
        "original"
      ],
      [
        "segundo"
      ],
      [
        "segunda"
      ],
      [
        "pr\xF3ximo"
      ],
      [
        "pr\xF3xima"
      ],
      [
        "quarto"
      ],
      [
        "quarta"
      ],
      [
        "quinto"
      ],
      [
        "quinta"
      ],
      [
        "s\xE9timo"
      ],
      [
        "s\xE9tima"
      ],
      [
        "oitavo"
      ],
      [
        "oitava"
      ],
      [
        "d\xE9cimo"
      ],
      [
        "d\xE9cima"
      ],
      [
        "\xFAltimo"
      ],
      [
        "\xFAltima"
      ],
      [
        "sexto"
      ],
      [
        "sexta"
      ],
      [
        "outro"
      ],
      [
        "outra"
      ],
      [
        "atual"
      ],
      [
        "mesmo"
      ],
      [
        "mesma"
      ],
      [
        "\xFAnico"
      ],
      [
        "\xFAnica"
      ],
      [
        "nono"
      ],
      [
        "nona"
      ],
      [
        "novo"
      ],
      [
        "nova"
      ],
      [
        "dado"
      ],
      [
        "dada"
      ]
    ],
    "copula": [
      [
        "estavam"
      ],
      [
        "estava"
      ],
      [
        "foram"
      ],
      [
        "est\xE3o"
      ],
      [
        "eram"
      ],
      [
        "est\xE1"
      ],
      [
        "s\xE3o"
      ],
      [
        "era"
      ],
      [
        "foi"
      ],
      [
        "\xE9"
      ]
    ],
    "definite_article": [
      [
        "os"
      ],
      [
        "as"
      ],
      [
        "o"
      ],
      [
        "a"
      ]
    ],
    "determiner_definite": [
      [
        "este"
      ],
      [
        "esta"
      ],
      [
        "esse"
      ],
      [
        "essa"
      ]
    ],
    "each": [
      [
        "cada"
      ]
    ],
    "wh_var": [
      [
        "quais"
      ],
      [
        "qual"
      ]
    ],
    "who": [
      [
        "quem"
      ]
    ],
    "what": [
      [
        "qu\xEA"
      ]
    ],
    "when": [
      [
        "quando"
      ]
    ],
    "where": [
      [
        "onde"
      ]
    ],
    "which": [
      [
        "quais"
      ],
      [
        "qual"
      ]
    ],
    "meta_marker": [
      [
        "que"
      ],
      [
        "diz"
      ]
    ],
    "that": [
      [
        "que"
      ]
    ],
    "is_a": [
      [
        "\xE9",
        "uma"
      ],
      [
        "\xE9",
        "um"
      ],
      [
        "\xE9",
        "de"
      ]
    ],
    "sum": [
      [
        "soma"
      ]
    ],
    "count": [
      [
        "contagem"
      ]
    ],
    "average": [
      [
        "m\xE9dia"
      ]
    ],
    "min": [
      [
        "m\xEDnimo"
      ],
      [
        "m\xEDn"
      ]
    ],
    "max": [
      [
        "m\xE1ximo"
      ],
      [
        "m\xE1x"
      ]
    ],
    "list": [
      [
        "lista"
      ]
    ],
    "is_the": [
      [
        "\xE9",
        "a"
      ],
      [
        "\xE9",
        "o"
      ]
    ],
    "of_each": [
      [
        "de",
        "cada"
      ]
    ],
    "such_that": [
      [
        "tais",
        "que"
      ],
      [
        "tal",
        "que"
      ]
    ],
    "assuming": [
      [
        "assumindo"
      ]
    ],
    "assuming_and": [
      [
        "e"
      ]
    ],
    "article_narrow": [
      [
        "uma"
      ],
      [
        "um"
      ],
      [
        "os"
      ],
      [
        "as"
      ],
      [
        "o"
      ],
      [
        "a"
      ]
    ],
    "connective_heuristic": [
      [
        "dentro"
      ],
      [
        "entre"
      ],
      [
        "sobre"
      ],
      [
        "para"
      ],
      [
        "eram"
      ],
      [
        "como"
      ],
      [
        "uma"
      ],
      [
        "nos"
      ],
      [
        "nas"
      ],
      [
        "dos"
      ],
      [
        "das"
      ],
      [
        "por"
      ],
      [
        "com"
      ],
      [
        "s\xE3o"
      ],
      [
        "era"
      ],
      [
        "que"
      ],
      [
        "sob"
      ],
      [
        "um"
      ],
      [
        "os"
      ],
      [
        "as"
      ],
      [
        "em"
      ],
      [
        "no"
      ],
      [
        "na"
      ],
      [
        "de"
      ],
      [
        "do"
      ],
      [
        "da"
      ],
      [
        "ou"
      ],
      [
        "o"
      ],
      [
        "a"
      ],
      [
        "e"
      ],
      [
        "\xE9"
      ]
    ],
    "value_kind": [
      [
        "percentagem"
      ],
      [
        "montante"
      ],
      [
        "quantia"
      ],
      [
        "n\xFAmero"
      ],
      [
        "data"
      ],
      [
        "soma"
      ],
      [
        "ano"
      ]
    ],
    "money_type": [
      [
        "rendimento"
      ],
      [
        "pagamento"
      ],
      [
        "montante"
      ],
      [
        "dinheiro"
      ],
      [
        "subs\xEDdio"
      ],
      [
        "quantia"
      ],
      [
        "dedu\xE7\xE3o"
      ],
      [
        "sal\xE1rio"
      ],
      [
        "imposto"
      ],
      [
        "d\xF3lares"
      ],
      [
        "pr\xE9mio"
      ],
      [
        "libras"
      ],
      [
        "pre\xE7o"
      ],
      [
        "custo"
      ],
      [
        "euros"
      ],
      [
        "soma"
      ],
      [
        "taxa"
      ]
    ],
    "amount_kind": [
      [
        "indemniza\xE7\xE3o"
      ],
      [
        "compensa\xE7\xE3o"
      ],
      [
        "benef\xEDcio"
      ],
      [
        "franquia"
      ],
      [
        "reserva"
      ],
      [
        "limite"
      ],
      [
        "valor"
      ],
      [
        "saldo"
      ],
      [
        "perda"
      ],
      [
        "total"
      ],
      [
        "taxa"
      ]
    ],
    "image": [
      [
        "imagem"
      ]
    ],
    "lps_when": [
      [
        "quando"
      ]
    ],
    "lps_then": [
      [
        "ent\xE3o"
      ]
    ],
    "lps_if": [
      [
        "se"
      ]
    ],
    "lps_initially": [
      [
        "inicialmente"
      ]
    ],
    "lps_must_not": [
      [
        "n\xE3o",
        "pode",
        "ser",
        "verdade",
        "que"
      ]
    ],
    "lps_goal": [
      [
        "o",
        "objetivo",
        "\xE9",
        "que"
      ]
    ],
    "lps_initiate": [
      [
        "iniciar"
      ]
    ],
    "lps_terminate": [
      [
        "terminar"
      ]
    ],
    "lps_that_is": [
      [
        "que",
        "\xE9"
      ]
    ],
    "lps_becomes": [
      [
        "torna-se"
      ]
    ],
    "lps_at": [
      [
        "em"
      ]
    ],
    "lps_from": [
      [
        "de"
      ]
    ],
    "lps_to": [
      [
        "at\xE9"
      ]
    ],
    "lps_max_time": [
      [
        "o",
        "tempo",
        "m\xE1ximo",
        "\xE9"
      ]
    ],
    "lps_max_real_time": [
      [
        "o",
        "tempo",
        "real",
        "m\xE1ximo",
        "\xE9"
      ]
    ],
    "lps_min_cycle_time": [
      [
        "o",
        "tempo",
        "m\xEDnimo",
        "de",
        "ciclo",
        "\xE9"
      ]
    ],
    "lps_this_law_replaces": [
      [
        "esta",
        "lei",
        "substitui",
        "a",
        "lei"
      ]
    ],
    "lps_this_constraint_replaces": [
      [
        "esta",
        "restri\xE7\xE3o",
        "substitui",
        "a",
        "restri\xE7\xE3o"
      ]
    ],
    "lps_of": [
      [
        "de"
      ]
    ],
    "provenance_required": [
      [
        "os",
        "factos",
        "do",
        "cen\xE1rio",
        "exigem",
        "proveni\xEAncia"
      ],
      [
        "os",
        "fatos",
        "do",
        "cen\xE1rio",
        "exigem",
        "proveni\xEAncia"
      ]
    ],
    "memorable": [
      [
        "memoriz\xE1vel"
      ],
      [
        "memorizado"
      ],
      [
        "memorizada"
      ],
      [
        "memor\xE1vel"
      ]
    ],
    "chain_of": [
      [
        "cadeia",
        "de"
      ]
    ],
    "one_value": [
      [
        "valor",
        "\xFAnico"
      ],
      [
        "um",
        "valor"
      ]
    ],
    "judged": [
      [
        "avaliativo"
      ],
      [
        "avaliativa"
      ],
      [
        "julgado"
      ],
      [
        "julgada"
      ]
    ],
    "according_to": [
      [
        "de",
        "acordo",
        "com"
      ],
      [
        "segundo"
      ]
    ],
    "as_stated_in": [
      [
        "conforme",
        "consta",
        "em"
      ],
      [
        "conforme",
        "consta",
        "no"
      ],
      [
        "conforme",
        "consta",
        "na"
      ]
    ],
    "at_locator": [
      [
        "em"
      ],
      [
        "na"
      ],
      [
        "no"
      ]
    ],
    "because": [
      [
        "porque"
      ]
    ],
    "with_provenance": [
      [
        "com",
        "proveni\xEAncia"
      ]
    ],
    "confer": [
      [
        "confira"
      ],
      [
        "confer"
      ]
    ],
    "otherwise": [
      [
        "caso",
        "contr\xE1rio"
      ],
      [
        "sen\xE3o"
      ]
    ],
    "table_open": [
      [
        "a",
        "tabela"
      ]
    ],
    "table_word": [
      [
        "tabela"
      ]
    ],
    "table_loaded_from": [
      [
        "carregada",
        "a",
        "partir",
        "de"
      ],
      [
        "carregada",
        "de"
      ]
    ],
    "table_with": [
      [
        "com"
      ]
    ],
    "first_match": [
      [
        "primeira",
        "correspond\xEAncia"
      ]
    ],
    "all_matches": [
      [
        "todas",
        "as",
        "correspond\xEAncias"
      ]
    ],
    "unique_match": [
      [
        "correspond\xEAncia",
        "\xFAnica"
      ]
    ],
    "table_any": [
      [
        "qualquer"
      ]
    ],
    "section_applicability": [
      [
        "aplicabilidade"
      ]
    ],
    "section_question": [
      [
        "quest\xE3o"
      ]
    ],
    "section_remedy": [
      [
        "repara\xE7\xE3o"
      ],
      [
        "rem\xE9dio"
      ]
    ],
    "services_include": [
      [
        "inclui",
        "estes",
        "servi\xE7os"
      ]
    ],
    "service_at": [
      [
        "em"
      ]
    ],
    "service_as": [
      [
        "como",
        "uma"
      ],
      [
        "como",
        "um"
      ],
      [
        "como"
      ]
    ],
    "via_service": [
      [
        "atrav\xE9s",
        "do",
        "servi\xE7o"
      ],
      [
        "via",
        "servi\xE7o"
      ]
    ],
    "kind_semantic_matcher": [
      [
        "comparador",
        "sem\xE2ntico"
      ]
    ],
    "flip_query": [
      [
        "que",
        "altera\xE7\xF5es",
        "m\xEDnimas",
        "ao",
        "cen\xE1rio",
        "fazem",
        "com",
        "que"
      ],
      [
        "que",
        "altera\xE7\xE3o",
        "m\xEDnima",
        "ao",
        "cen\xE1rio",
        "faz",
        "com",
        "que"
      ]
    ],
    "cases_query": [
      [
        "que",
        "casos",
        "fazem",
        "com",
        "que"
      ],
      [
        "que",
        "caso",
        "faz",
        "com",
        "que"
      ]
    ],
    "case_exists_query": [
      [
        "h\xE1",
        "algum",
        "caso",
        "em",
        "que"
      ],
      [
        "pode",
        "ser",
        "o",
        "caso",
        "que"
      ]
    ],
    "changes": [
      [
        "altera\xE7\xF5es"
      ]
    ],
    "view_open": [
      [
        "a",
        "vista"
      ]
    ],
    "view_title": [
      [
        "o",
        "t\xEDtulo",
        "\xE9"
      ]
    ],
    "view_case_scenario": [
      [
        "o",
        "caso",
        "\xE9",
        "um",
        "cen\xE1rio"
      ]
    ],
    "view_with_documents": [
      [
        "com",
        "os",
        "documentos",
        "em",
        "que",
        "consta"
      ],
      [
        "com",
        "o",
        "documento",
        "em",
        "que",
        "consta"
      ]
    ],
    "view_case_about": [
      [
        "o",
        "caso",
        "\xE9",
        "sobre"
      ]
    ],
    "view_facts_about": [
      [
        "os",
        "factos",
        "sobre"
      ],
      [
        "os",
        "fatos",
        "sobre"
      ]
    ],
    "view_are": [
      [
        "s\xE3o"
      ]
    ],
    "view_judgments": [
      [
        "os",
        "ju\xEDzos",
        "s\xE3o"
      ]
    ],
    "view_other_facts": [
      [
        "os",
        "outros",
        "factos",
        "podem",
        "ser",
        "acrescentados"
      ],
      [
        "os",
        "outros",
        "fatos",
        "podem",
        "ser",
        "acrescentados"
      ]
    ],
    "view_no_other_facts": [
      [
        "os",
        "outros",
        "factos",
        "n\xE3o",
        "podem",
        "ser",
        "acrescentados"
      ],
      [
        "os",
        "outros",
        "fatos",
        "n\xE3o",
        "podem",
        "ser",
        "acrescentados"
      ]
    ],
    "view_sources": [
      [
        "cada",
        "facto",
        "mostra",
        "quem",
        "o",
        "afirma"
      ],
      [
        "cada",
        "fato",
        "mostra",
        "quem",
        "o",
        "afirma"
      ]
    ],
    "view_one_at_a_time": [
      [
        "os",
        "factos",
        "s\xE3o",
        "perguntados",
        "um",
        "de",
        "cada",
        "vez"
      ],
      [
        "os",
        "fatos",
        "s\xE3o",
        "perguntados",
        "um",
        "de",
        "cada",
        "vez"
      ]
    ],
    "view_question_for": [
      [
        "a",
        "pergunta",
        "para"
      ]
    ],
    "view_result_query": [
      [
        "o",
        "resultado",
        "\xE9",
        "a",
        "resposta",
        "\xE0",
        "consulta"
      ]
    ],
    "view_headed_by": [
      [
        "encabe\xE7ado",
        "por"
      ]
    ],
    "view_in": [
      [
        "em"
      ]
    ],
    "view_result_whether": [
      [
        "o",
        "resultado",
        "\xE9",
        "se"
      ]
    ],
    "view_result_reads": [
      [
        "o",
        "resultado",
        "diz"
      ]
    ],
    "view_when_holds": [
      [
        "quando",
        "se",
        "verifica"
      ]
    ],
    "view_when_not": [
      [
        "quando",
        "n\xE3o",
        "se",
        "verifica"
      ]
    ],
    "view_citations": [
      [
        "o",
        "resultado",
        "mostra",
        "as",
        "suas",
        "cita\xE7\xF5es"
      ]
    ],
    "view_reasons": [
      [
        "o",
        "resultado",
        "mostra",
        "as",
        "suas",
        "raz\xF5es"
      ]
    ],
    "view_stage": [
      [
        "o",
        "resultado",
        "mostra",
        "a",
        "etapa",
        "que",
        "alcan\xE7a"
      ]
    ],
    "view_missing": [
      [
        "o",
        "resultado",
        "pergunta",
        "o",
        "que",
        "falta"
      ]
    ],
    "view_flipped": [
      [
        "o",
        "resultado",
        "pode",
        "ser",
        "invertido"
      ]
    ],
    "view_as": [
      [
        "como"
      ]
    ],
    "view_compare": [
      [
        "o",
        "resultado",
        "\xE9",
        "comparado",
        "com",
        "o",
        "cen\xE1rio"
      ]
    ],
    "view_answers_to": [
      [
        "as",
        "respostas",
        "a"
      ]
    ],
    "view_listed_as": [
      [
        "s\xE3o",
        "listadas",
        "como"
      ]
    ],
    "view_flagged": [
      [
        "o",
        "caso",
        "\xE9",
        "assinalado",
        "como"
      ]
    ],
    "view_flag_when": [
      [
        "quando"
      ]
    ],
    "view_flag_when_query": [
      [
        "quando",
        "a",
        "consulta"
      ]
    ],
    "view_has_answer": [
      [
        "tem",
        "uma",
        "resposta"
      ]
    ],
    "view_numbers_shown": [
      [
        "os",
        "n\xFAmeros",
        "s\xE3o",
        "mostrados",
        "com"
      ]
    ],
    "view_decimals": [
      [
        "casas",
        "decimais"
      ]
    ],
    "view_documents": [
      [
        "os",
        "documentos",
        "do",
        "caso",
        "s\xE3o",
        "mostrados",
        "ao",
        "lado",
        "dos",
        "factos"
      ],
      [
        "o",
        "documento",
        "do",
        "caso",
        "\xE9",
        "mostrado",
        "ao",
        "lado",
        "dos",
        "factos"
      ]
    ],
    "view_cases": [
      [
        "os",
        "casos",
        "s\xE3o",
        "listados",
        "com",
        "os",
        "seus",
        "resultados"
      ]
    ],
    "view_draft": [
      [
        "o",
        "rascunho",
        "diz"
      ]
    ],
    "view_flip_keeps": [
      [
        "a",
        "invers\xE3o",
        "mant\xE9m"
      ]
    ],
    "view_section": [
      [
        "a",
        "sec\xE7\xE3o"
      ],
      [
        "a",
        "se\xE7\xE3o"
      ]
    ],
    "view_reads": [
      [
        "diz"
      ]
    ],
    "cells_open": [
      [
        "as",
        "c\xE9lulas",
        "do",
        "servi\xE7o"
      ]
    ],
    "cells_are": [
      [
        "s\xE3o"
      ]
    ],
    "cells_sheet": [
      [
        "a",
        "folha",
        "\xE9"
      ]
    ],
    "cells_cell": [
      [
        "a",
        "c\xE9lula"
      ]
    ],
    "notice_start": [
      [
        "isen\xE7\xE3o",
        "de",
        "responsabilidade"
      ],
      [
        "direitos",
        "de",
        "autor"
      ],
      [
        "aviso",
        "legal"
      ],
      [
        "copyright"
      ],
      [
        "licen\xE7a"
      ],
      [
        "(c)"
      ],
      [
        "\xA9"
      ]
    ],
    "lps_time_noun": [
      [
        "instante"
      ],
      [
        "momento"
      ],
      [
        "tempo"
      ]
    ]
  },
  "es": {
    "kb_open": [
      [
        "la",
        "base",
        "de",
        "conocimiento"
      ]
    ],
    "kb_include": [
      [
        "incluye"
      ]
    ],
    "kb_extends": [
      [
        "extiende"
      ]
    ],
    "contract_open": [
      [
        "el",
        "contrato"
      ]
    ],
    "contract_states": [
      [
        "establece",
        "que"
      ]
    ],
    "resources_include": [
      [
        "incluye",
        "estos",
        "recursos"
      ]
    ],
    "facts_background_include": [
      [
        "el",
        "contexto",
        "de",
        "los",
        "hechos",
        "incluye",
        "estos",
        "recursos"
      ]
    ],
    "scenarios_include": [
      [
        "incluye",
        "estos",
        "escenarios"
      ]
    ],
    "scenario": [
      [
        "escenario"
      ]
    ],
    "query": [
      [
        "consulta"
      ]
    ],
    "ontology": [
      [
        "la",
        "ontolog\xEDa",
        "es"
      ]
    ],
    "predicates": [
      [
        "los",
        "predicados",
        "son"
      ]
    ],
    "templates": [
      [
        "las",
        "plantillas",
        "son"
      ]
    ],
    "fluents": [
      [
        "los",
        "fluentes",
        "son"
      ]
    ],
    "events": [
      [
        "los",
        "eventos",
        "son"
      ]
    ],
    "actions": [
      [
        "las",
        "acciones",
        "son"
      ]
    ],
    "prolog_events": [
      [
        "los",
        "eventos",
        "prolog",
        "son"
      ]
    ],
    "constants": [
      [
        "las",
        "constantes",
        "son"
      ]
    ],
    "functions": [
      [
        "las",
        "funciones",
        "son"
      ]
    ],
    "constant_value_of": [
      [
        "el",
        "valor",
        "de"
      ]
    ],
    "meta_target": [
      [
        "el",
        "lenguaje",
        "objetivo",
        "es"
      ]
    ],
    "marker": [
      [
        "secci\xF3n"
      ]
    ],
    "marker_is": [
      [
        "es"
      ]
    ],
    "marker_applies_where": [
      [
        "se",
        "aplica",
        "cuando"
      ],
      [
        "se",
        "aplica",
        "donde"
      ]
    ],
    "annexes": [
      [
        "los",
        "anexos",
        "a",
        "la",
        "base",
        "de",
        "conocimiento",
        "son"
      ],
      [
        "los",
        "anexos",
        "al",
        "contrato",
        "son"
      ]
    ],
    "guard": [
      [
        "el",
        "contexto",
        "de",
        "los",
        "hechos"
      ],
      [
        "la",
        "base",
        "de",
        "conocimiento"
      ],
      [
        "el",
        "lenguaje",
        "objetivo"
      ],
      [
        "los",
        "predicados",
        "son"
      ],
      [
        "las",
        "plantillas",
        "son"
      ],
      [
        "los",
        "eventos",
        "prolog"
      ],
      [
        "las",
        "constantes",
        "son"
      ],
      [
        "las",
        "funciones",
        "son"
      ],
      [
        "los",
        "fluentes",
        "son"
      ],
      [
        "las",
        "acciones",
        "son"
      ],
      [
        "la",
        "ontolog\xEDa",
        "es"
      ],
      [
        "los",
        "eventos",
        "son"
      ],
      [
        "el",
        "contrato"
      ],
      [
        "escenario"
      ],
      [
        "consulta"
      ]
    ],
    "reserved_word": [
      [
        "predicados"
      ],
      [
        "plantillas"
      ],
      [
        "ontolog\xEDa"
      ],
      [
        "funciones"
      ],
      [
        "contrato"
      ],
      [
        "fluentes"
      ],
      [
        "lenguaje"
      ],
      [
        "eventos"
      ],
      [
        "base"
      ]
    ],
    "expects": [
      [
        "espera"
      ]
    ],
    "answers": [
      [
        "respuestas"
      ]
    ],
    "and_unknowns": [
      [
        "y",
        "desconocidos"
      ]
    ],
    "and_any_unknowns": [
      [
        "y",
        "cualesquiera",
        "desconocidos"
      ]
    ],
    "rule": [
      [
        "regla"
      ]
    ],
    "does_not_apply": [
      [
        "no",
        "se",
        "aplica"
      ]
    ],
    "if": [
      [
        "si"
      ]
    ],
    "only_if": [
      [
        "solo",
        "si"
      ],
      [
        "s\xF3lo",
        "si"
      ]
    ],
    "unless": [
      [
        "a",
        "menos",
        "que"
      ],
      [
        "salvo",
        "que"
      ]
    ],
    "and_unless": [
      [
        "y",
        "a",
        "menos",
        "que"
      ],
      [
        "y",
        "salvo",
        "que"
      ]
    ],
    "and": [
      [
        "y"
      ]
    ],
    "or": [
      [
        "o"
      ]
    ],
    "either": [
      [
        "una",
        "de",
        "las",
        "siguientes"
      ],
      [
        "uno",
        "de",
        "los",
        "siguientes"
      ]
    ],
    "any_of": [
      [
        "alguna",
        "de",
        "las",
        "siguientes"
      ],
      [
        "alguno",
        "de",
        "los",
        "siguientes"
      ]
    ],
    "all_of": [
      [
        "todas",
        "las",
        "siguientes"
      ],
      [
        "todos",
        "los",
        "siguientes"
      ]
    ],
    "any_of_the_following": [
      [
        "cualquiera",
        "de",
        "los",
        "siguientes"
      ],
      [
        "cualquiera",
        "de",
        "las",
        "siguientes"
      ],
      [
        "uno",
        "de",
        "los",
        "siguientes"
      ],
      [
        "una",
        "de",
        "las",
        "siguientes"
      ]
    ],
    "none_of_the_following": [
      [
        "ninguno",
        "de",
        "los",
        "siguientes"
      ],
      [
        "ninguna",
        "de",
        "las",
        "siguientes"
      ]
    ],
    "all_of_the_following": [
      [
        "cada",
        "uno",
        "de",
        "los",
        "siguientes"
      ],
      [
        "todos",
        "los",
        "siguientes"
      ],
      [
        "todas",
        "las",
        "siguientes"
      ]
    ],
    "any_of_list": [
      [
        "cualquiera",
        "de"
      ],
      [
        "alguno",
        "de"
      ],
      [
        "alguna",
        "de"
      ]
    ],
    "none_of_list": [
      [
        "ninguno",
        "de"
      ],
      [
        "ninguna",
        "de"
      ]
    ],
    "amount_up_to": [
      [
        "con",
        "un",
        "m\xE1ximo",
        "de"
      ],
      [
        "hasta"
      ]
    ],
    "amount_less": [
      [
        "deducido"
      ],
      [
        "deducida"
      ],
      [
        "menos"
      ]
    ],
    "amount_whichever_less": [
      [
        "el",
        "que",
        "sea",
        "menor"
      ],
      [
        "lo",
        "que",
        "sea",
        "menor"
      ]
    ],
    "amount_whichever_greater": [
      [
        "el",
        "que",
        "sea",
        "mayor"
      ],
      [
        "lo",
        "que",
        "sea",
        "mayor"
      ]
    ],
    "amount_least_of": [
      [
        "el",
        "menor",
        "de",
        "los",
        "siguientes",
        "importes"
      ],
      [
        "el",
        "menor",
        "de",
        "los",
        "siguientes"
      ]
    ],
    "amount_greatest_of": [
      [
        "el",
        "mayor",
        "de",
        "los",
        "siguientes",
        "importes"
      ],
      [
        "el",
        "mayor",
        "de",
        "los",
        "siguientes"
      ]
    ],
    "at_least_one_of": [
      [
        "al",
        "menos",
        "una",
        "de",
        "las",
        "siguientes"
      ],
      [
        "al",
        "menos",
        "uno",
        "de",
        "los",
        "siguientes"
      ]
    ],
    "one": [
      [
        "una"
      ],
      [
        "uno"
      ]
    ],
    "of": [
      [
        "de"
      ]
    ],
    "all": [
      [
        "todas"
      ],
      [
        "todos"
      ]
    ],
    "not_the_case": [
      [
        "no",
        "es",
        "el",
        "caso",
        "que"
      ],
      [
        "no",
        "se",
        "cumple",
        "que"
      ]
    ],
    "forall": [
      [
        "para",
        "todos",
        "los",
        "casos",
        "en",
        "que"
      ]
    ],
    "it_the_case": [
      [
        "es",
        "el",
        "caso",
        "que"
      ],
      [
        "se",
        "cumple",
        "que"
      ]
    ],
    "for_case": [
      [
        "para",
        "el",
        "caso"
      ]
    ],
    "it_is_true_that": [
      [
        "es",
        "verdad",
        "que"
      ]
    ],
    "it_is": [
      [
        "es"
      ]
    ],
    "whether": [
      [
        "si"
      ]
    ],
    "known_as": [
      [
        "conocido",
        "como"
      ]
    ],
    "by_default": [
      [
        "por",
        "defecto"
      ]
    ],
    "defines_global": [
      [
        "define",
        "global"
      ]
    ],
    "opposite": [
      [
        "opuesto"
      ]
    ],
    "synonym": [
      [
        "sin\xF3nimo"
      ]
    ],
    "prepositional": [
      [
        "preposicional"
      ],
      [
        "compuesto"
      ],
      [
        "compuesta"
      ]
    ],
    "unknown": [
      [
        "desconocido"
      ],
      [
        "desconocida"
      ],
      [
        "asumible"
      ],
      [
        "asumido"
      ],
      [
        "asumida"
      ]
    ],
    "undefined": [
      [
        "elemento",
        "de",
        "escenario"
      ],
      [
        "indefinido"
      ],
      [
        "indefinida"
      ]
    ],
    "article": [
      [
        "alguna"
      ],
      [
        "alg\xFAn"
      ],
      [
        "unos"
      ],
      [
        "unas"
      ],
      [
        "una"
      ],
      [
        "los"
      ],
      [
        "las"
      ],
      [
        "un"
      ],
      [
        "el"
      ],
      [
        "la"
      ]
    ],
    "ignorable": [
      [
        "fueron"
      ],
      [
        "tienen"
      ],
      [
        "ten\xEDan"
      ],
      [
        "tiene"
      ],
      [
        "ten\xEDa"
      ],
      [
        "eran"
      ],
      [
        "sido"
      ],
      [
        "una"
      ],
      [
        "los"
      ],
      [
        "las"
      ],
      [
        "son"
      ],
      [
        "era"
      ],
      [
        "fue"
      ],
      [
        "un"
      ],
      [
        "el"
      ],
      [
        "la"
      ]
    ],
    "reserved": [
      [
        "dice"
      ],
      [
        "que"
      ],
      [
        "si"
      ],
      [
        "y"
      ],
      [
        "o"
      ]
    ],
    "qualifier": [
      [
        "siguiente"
      ],
      [
        "anterior"
      ],
      [
        "original"
      ],
      [
        "primero"
      ],
      [
        "primera"
      ],
      [
        "segundo"
      ],
      [
        "segunda"
      ],
      [
        "tercero"
      ],
      [
        "tercera"
      ],
      [
        "s\xE9ptimo"
      ],
      [
        "s\xE9ptima"
      ],
      [
        "pr\xF3ximo"
      ],
      [
        "pr\xF3xima"
      ],
      [
        "primer"
      ],
      [
        "tercer"
      ],
      [
        "cuarto"
      ],
      [
        "cuarta"
      ],
      [
        "quinto"
      ],
      [
        "quinta"
      ],
      [
        "octavo"
      ],
      [
        "octava"
      ],
      [
        "noveno"
      ],
      [
        "novena"
      ],
      [
        "d\xE9cimo"
      ],
      [
        "d\xE9cima"
      ],
      [
        "actual"
      ],
      [
        "\xFAltimo"
      ],
      [
        "\xFAltima"
      ],
      [
        "sexto"
      ],
      [
        "sexta"
      ],
      [
        "nuevo"
      ],
      [
        "nueva"
      ],
      [
        "mismo"
      ],
      [
        "misma"
      ],
      [
        "\xFAnico"
      ],
      [
        "\xFAnica"
      ],
      [
        "otro"
      ],
      [
        "otra"
      ],
      [
        "dado"
      ],
      [
        "dada"
      ]
    ],
    "copula": [
      [
        "estaban"
      ],
      [
        "fueron"
      ],
      [
        "estaba"
      ],
      [
        "est\xE1n"
      ],
      [
        "eran"
      ],
      [
        "est\xE1"
      ],
      [
        "son"
      ],
      [
        "era"
      ],
      [
        "fue"
      ],
      [
        "es"
      ]
    ],
    "definite_article": [
      [
        "los"
      ],
      [
        "las"
      ],
      [
        "el"
      ],
      [
        "la"
      ]
    ],
    "determiner_definite": [
      [
        "este"
      ],
      [
        "esta"
      ],
      [
        "ese"
      ],
      [
        "esa"
      ]
    ],
    "each": [
      [
        "cada"
      ]
    ],
    "wh_var": [
      [
        "cu\xE1les"
      ],
      [
        "cu\xE1l"
      ],
      [
        "qu\xE9"
      ]
    ],
    "who": [
      [
        "qui\xE9n"
      ]
    ],
    "what": [
      [
        "qu\xE9"
      ]
    ],
    "when": [
      [
        "cu\xE1ndo"
      ]
    ],
    "where": [
      [
        "d\xF3nde"
      ]
    ],
    "which": [
      [
        "cu\xE1les"
      ],
      [
        "cu\xE1l"
      ]
    ],
    "meta_marker": [
      [
        "dice"
      ],
      [
        "que"
      ]
    ],
    "that": [
      [
        "que"
      ]
    ],
    "is_a": [
      [
        "es",
        "una"
      ],
      [
        "es",
        "un"
      ],
      [
        "es",
        "de"
      ]
    ],
    "sum": [
      [
        "suma"
      ]
    ],
    "count": [
      [
        "recuento"
      ],
      [
        "cuenta"
      ]
    ],
    "average": [
      [
        "promedio"
      ],
      [
        "media"
      ]
    ],
    "min": [
      [
        "m\xEDnimo"
      ],
      [
        "m\xEDn"
      ]
    ],
    "max": [
      [
        "m\xE1ximo"
      ],
      [
        "m\xE1x"
      ]
    ],
    "list": [
      [
        "lista"
      ]
    ],
    "is_the": [
      [
        "es",
        "la"
      ],
      [
        "es",
        "el"
      ]
    ],
    "of_each": [
      [
        "de",
        "cada"
      ]
    ],
    "such_that": [
      [
        "tales",
        "que"
      ],
      [
        "tal",
        "que"
      ]
    ],
    "assuming": [
      [
        "suponiendo"
      ],
      [
        "asumiendo"
      ]
    ],
    "assuming_and": [
      [
        "y"
      ]
    ],
    "article_narrow": [
      [
        "una"
      ],
      [
        "los"
      ],
      [
        "las"
      ],
      [
        "un"
      ],
      [
        "el"
      ],
      [
        "la"
      ]
    ],
    "connective_heuristic": [
      [
        "dentro"
      ],
      [
        "entre"
      ],
      [
        "sobre"
      ],
      [
        "para"
      ],
      [
        "eran"
      ],
      [
        "como"
      ],
      [
        "bajo"
      ],
      [
        "una"
      ],
      [
        "los"
      ],
      [
        "las"
      ],
      [
        "del"
      ],
      [
        "por"
      ],
      [
        "con"
      ],
      [
        "son"
      ],
      [
        "era"
      ],
      [
        "que"
      ],
      [
        "un"
      ],
      [
        "el"
      ],
      [
        "la"
      ],
      [
        "en"
      ],
      [
        "al"
      ],
      [
        "de"
      ],
      [
        "es"
      ],
      [
        "y"
      ],
      [
        "o"
      ]
    ],
    "value_kind": [
      [
        "porcentaje"
      ],
      [
        "cantidad"
      ],
      [
        "importe"
      ],
      [
        "n\xFAmero"
      ],
      [
        "fecha"
      ],
      [
        "suma"
      ],
      [
        "a\xF1o"
      ]
    ],
    "money_type": [
      [
        "deducci\xF3n"
      ],
      [
        "cantidad"
      ],
      [
        "subsidio"
      ],
      [
        "impuesto"
      ],
      [
        "importe"
      ],
      [
        "ingreso"
      ],
      [
        "salario"
      ],
      [
        "d\xF3lares"
      ],
      [
        "dinero"
      ],
      [
        "precio"
      ],
      [
        "libras"
      ],
      [
        "coste"
      ],
      [
        "costo"
      ],
      [
        "prima"
      ],
      [
        "euros"
      ],
      [
        "suma"
      ],
      [
        "tasa"
      ],
      [
        "pago"
      ]
    ],
    "amount_kind": [
      [
        "indemnizaci\xF3n"
      ],
      [
        "compensaci\xF3n"
      ],
      [
        "franquicia"
      ],
      [
        "prestaci\xF3n"
      ],
      [
        "deducible"
      ],
      [
        "reserva"
      ],
      [
        "p\xE9rdida"
      ],
      [
        "l\xEDmite"
      ],
      [
        "valor"
      ],
      [
        "saldo"
      ],
      [
        "total"
      ],
      [
        "tasa"
      ]
    ],
    "image": [
      [
        "imagen"
      ]
    ],
    "lps_when": [
      [
        "cuando"
      ]
    ],
    "lps_then": [
      [
        "entonces"
      ]
    ],
    "lps_if": [
      [
        "si"
      ]
    ],
    "lps_initially": [
      [
        "inicialmente"
      ]
    ],
    "lps_must_not": [
      [
        "no",
        "puede",
        "ser",
        "cierto",
        "que"
      ]
    ],
    "lps_goal": [
      [
        "el",
        "objetivo",
        "es",
        "que"
      ]
    ],
    "lps_initiate": [
      [
        "iniciar"
      ]
    ],
    "lps_terminate": [
      [
        "terminar"
      ]
    ],
    "lps_that_is": [
      [
        "que",
        "es"
      ]
    ],
    "lps_becomes": [
      [
        "se",
        "convierte",
        "en"
      ]
    ],
    "lps_at": [
      [
        "en"
      ]
    ],
    "lps_from": [
      [
        "desde"
      ]
    ],
    "lps_to": [
      [
        "hasta"
      ]
    ],
    "lps_max_time": [
      [
        "el",
        "tiempo",
        "m\xE1ximo",
        "es"
      ]
    ],
    "lps_max_real_time": [
      [
        "el",
        "tiempo",
        "real",
        "m\xE1ximo",
        "es"
      ]
    ],
    "lps_min_cycle_time": [
      [
        "el",
        "tiempo",
        "m\xEDnimo",
        "de",
        "ciclo",
        "es"
      ]
    ],
    "lps_this_law_replaces": [
      [
        "esta",
        "ley",
        "sustituye",
        "la",
        "ley"
      ]
    ],
    "lps_this_constraint_replaces": [
      [
        "esta",
        "restricci\xF3n",
        "sustituye",
        "la",
        "restricci\xF3n"
      ]
    ],
    "lps_of": [
      [
        "de"
      ]
    ],
    "provenance_required": [
      [
        "los",
        "hechos",
        "del",
        "escenario",
        "requieren",
        "procedencia"
      ]
    ],
    "memorable": [
      [
        "memorizable"
      ],
      [
        "memorizado"
      ],
      [
        "memorizada"
      ],
      [
        "memorable"
      ]
    ],
    "chain_of": [
      [
        "cadena",
        "de"
      ]
    ],
    "one_value": [
      [
        "valor",
        "\xFAnico"
      ],
      [
        "un",
        "valor"
      ]
    ],
    "judged": [
      [
        "evaluativo"
      ],
      [
        "evaluativa"
      ],
      [
        "juzgado"
      ],
      [
        "juzgada"
      ]
    ],
    "according_to": [
      [
        "de",
        "acuerdo",
        "con"
      ],
      [
        "seg\xFAn"
      ]
    ],
    "as_stated_in": [
      [
        "seg\xFAn",
        "consta",
        "en"
      ],
      [
        "como",
        "consta",
        "en"
      ]
    ],
    "at_locator": [
      [
        "en"
      ]
    ],
    "because": [
      [
        "porque"
      ]
    ],
    "with_provenance": [
      [
        "con",
        "procedencia"
      ]
    ],
    "confer": [
      [
        "confer"
      ],
      [
        "v\xE9ase"
      ]
    ],
    "otherwise": [
      [
        "de",
        "lo",
        "contrario"
      ],
      [
        "si",
        "no"
      ]
    ],
    "table_open": [
      [
        "la",
        "tabla"
      ]
    ],
    "table_word": [
      [
        "tabla"
      ]
    ],
    "table_loaded_from": [
      [
        "cargada",
        "desde"
      ],
      [
        "cargada",
        "de"
      ]
    ],
    "table_with": [
      [
        "con"
      ]
    ],
    "first_match": [
      [
        "primera",
        "coincidencia"
      ]
    ],
    "all_matches": [
      [
        "todas",
        "las",
        "coincidencias"
      ]
    ],
    "unique_match": [
      [
        "coincidencia",
        "\xFAnica"
      ]
    ],
    "table_any": [
      [
        "cualquiera"
      ]
    ],
    "section_applicability": [
      [
        "aplicabilidad"
      ]
    ],
    "section_question": [
      [
        "cuesti\xF3n"
      ]
    ],
    "section_remedy": [
      [
        "reparaci\xF3n"
      ],
      [
        "remedio"
      ]
    ],
    "services_include": [
      [
        "incluye",
        "estos",
        "servicios"
      ]
    ],
    "service_at": [
      [
        "en"
      ]
    ],
    "service_as": [
      [
        "como",
        "una"
      ],
      [
        "como",
        "un"
      ],
      [
        "como"
      ]
    ],
    "via_service": [
      [
        "mediante",
        "el",
        "servicio"
      ],
      [
        "v\xEDa",
        "servicio"
      ]
    ],
    "kind_semantic_matcher": [
      [
        "comparador",
        "sem\xE1ntico"
      ]
    ],
    "flip_query": [
      [
        "qu\xE9",
        "cambios",
        "m\xEDnimos",
        "al",
        "escenario",
        "hacen",
        "que"
      ],
      [
        "qu\xE9",
        "cambio",
        "m\xEDnimo",
        "al",
        "escenario",
        "hace",
        "que"
      ]
    ],
    "cases_query": [
      [
        "qu\xE9",
        "casos",
        "hacen",
        "que"
      ],
      [
        "qu\xE9",
        "caso",
        "hace",
        "que"
      ]
    ],
    "case_exists_query": [
      [
        "hay",
        "alg\xFAn",
        "caso",
        "en",
        "que"
      ],
      [
        "puede",
        "ser",
        "el",
        "caso",
        "que"
      ]
    ],
    "changes": [
      [
        "cambios"
      ]
    ],
    "view_open": [
      [
        "la",
        "vista"
      ]
    ],
    "view_title": [
      [
        "el",
        "t\xEDtulo",
        "es"
      ]
    ],
    "view_case_scenario": [
      [
        "el",
        "caso",
        "es",
        "un",
        "escenario"
      ]
    ],
    "view_with_documents": [
      [
        "con",
        "los",
        "documentos",
        "en",
        "que",
        "consta"
      ],
      [
        "con",
        "el",
        "documento",
        "en",
        "que",
        "consta"
      ]
    ],
    "view_case_about": [
      [
        "el",
        "caso",
        "trata",
        "de"
      ]
    ],
    "view_facts_about": [
      [
        "los",
        "hechos",
        "sobre"
      ]
    ],
    "view_are": [
      [
        "son"
      ]
    ],
    "view_judgments": [
      [
        "los",
        "juicios",
        "son"
      ]
    ],
    "view_other_facts": [
      [
        "los",
        "dem\xE1s",
        "hechos",
        "pueden",
        "a\xF1adirse"
      ]
    ],
    "view_no_other_facts": [
      [
        "los",
        "dem\xE1s",
        "hechos",
        "no",
        "pueden",
        "a\xF1adirse"
      ]
    ],
    "view_sources": [
      [
        "cada",
        "hecho",
        "muestra",
        "qui\xE9n",
        "lo",
        "afirma"
      ]
    ],
    "view_one_at_a_time": [
      [
        "los",
        "hechos",
        "se",
        "preguntan",
        "uno",
        "a",
        "uno"
      ]
    ],
    "view_question_for": [
      [
        "la",
        "pregunta",
        "para"
      ]
    ],
    "view_result_query": [
      [
        "el",
        "resultado",
        "es",
        "la",
        "respuesta",
        "a",
        "la",
        "consulta"
      ]
    ],
    "view_headed_by": [
      [
        "encabezado",
        "por"
      ]
    ],
    "view_in": [
      [
        "en"
      ]
    ],
    "view_result_whether": [
      [
        "el",
        "resultado",
        "es",
        "si"
      ]
    ],
    "view_result_reads": [
      [
        "el",
        "resultado",
        "dice"
      ]
    ],
    "view_when_holds": [
      [
        "cuando",
        "se",
        "cumple"
      ]
    ],
    "view_when_not": [
      [
        "cuando",
        "no",
        "se",
        "cumple"
      ]
    ],
    "view_citations": [
      [
        "el",
        "resultado",
        "muestra",
        "sus",
        "citas"
      ]
    ],
    "view_reasons": [
      [
        "el",
        "resultado",
        "muestra",
        "sus",
        "razones"
      ]
    ],
    "view_stage": [
      [
        "el",
        "resultado",
        "muestra",
        "la",
        "etapa",
        "que",
        "alcanza"
      ]
    ],
    "view_missing": [
      [
        "el",
        "resultado",
        "pregunta",
        "lo",
        "que",
        "falta"
      ]
    ],
    "view_flipped": [
      [
        "el",
        "resultado",
        "puede",
        "invertirse"
      ]
    ],
    "view_as": [
      [
        "como"
      ]
    ],
    "view_compare": [
      [
        "el",
        "resultado",
        "se",
        "compara",
        "con",
        "el",
        "escenario"
      ]
    ],
    "view_answers_to": [
      [
        "las",
        "respuestas",
        "a"
      ]
    ],
    "view_listed_as": [
      [
        "se",
        "listan",
        "como"
      ]
    ],
    "view_flagged": [
      [
        "el",
        "caso",
        "se",
        "se\xF1ala",
        "como"
      ]
    ],
    "view_flag_when": [
      [
        "cuando"
      ]
    ],
    "view_flag_when_query": [
      [
        "cuando",
        "la",
        "consulta"
      ]
    ],
    "view_has_answer": [
      [
        "tiene",
        "una",
        "respuesta"
      ]
    ],
    "view_numbers_shown": [
      [
        "los",
        "n\xFAmeros",
        "se",
        "muestran",
        "con"
      ]
    ],
    "view_decimals": [
      [
        "decimales"
      ]
    ],
    "view_documents": [
      [
        "los",
        "documentos",
        "del",
        "caso",
        "se",
        "muestran",
        "junto",
        "a",
        "los",
        "hechos"
      ],
      [
        "el",
        "documento",
        "del",
        "caso",
        "se",
        "muestra",
        "junto",
        "a",
        "los",
        "hechos"
      ]
    ],
    "view_cases": [
      [
        "los",
        "casos",
        "se",
        "listan",
        "con",
        "sus",
        "resultados"
      ]
    ],
    "view_draft": [
      [
        "el",
        "borrador",
        "dice"
      ]
    ],
    "view_flip_keeps": [
      [
        "la",
        "inversi\xF3n",
        "mantiene"
      ]
    ],
    "view_section": [
      [
        "la",
        "secci\xF3n"
      ]
    ],
    "view_reads": [
      [
        "dice"
      ]
    ],
    "cells_open": [
      [
        "las",
        "celdas",
        "del",
        "servicio"
      ]
    ],
    "cells_are": [
      [
        "son"
      ]
    ],
    "cells_sheet": [
      [
        "la",
        "hoja",
        "es"
      ]
    ],
    "cells_cell": [
      [
        "la",
        "celda"
      ]
    ],
    "notice_start": [
      [
        "descargo",
        "de",
        "responsabilidad"
      ],
      [
        "derechos",
        "de",
        "autor"
      ],
      [
        "aviso",
        "legal"
      ],
      [
        "copyright"
      ],
      [
        "licencia"
      ],
      [
        "(c)"
      ],
      [
        "\xA9"
      ]
    ],
    "lps_time_noun": [
      [
        "instante"
      ],
      [
        "momento"
      ],
      [
        "tiempo"
      ]
    ]
  },
  "fr": {
    "kb_open": [
      [
        "la",
        "base",
        "de",
        "connaissances"
      ]
    ],
    "kb_include": [
      [
        "comprend"
      ],
      [
        "inclut"
      ]
    ],
    "kb_extends": [
      [
        "\xE9tend"
      ]
    ],
    "contract_open": [
      [
        "le",
        "contrat"
      ]
    ],
    "contract_states": [
      [
        "stipule",
        "que"
      ]
    ],
    "resources_include": [
      [
        "comprend",
        "ces",
        "ressources"
      ],
      [
        "inclut",
        "ces",
        "ressources"
      ]
    ],
    "facts_background_include": [
      [
        "le",
        "contexte",
        "des",
        "faits",
        "comprend",
        "ces",
        "ressources"
      ],
      [
        "le",
        "contexte",
        "des",
        "faits",
        "inclut",
        "ces",
        "ressources"
      ]
    ],
    "scenarios_include": [
      [
        "comprend",
        "ces",
        "sc\xE9narios"
      ],
      [
        "inclut",
        "ces",
        "sc\xE9narios"
      ]
    ],
    "scenario": [
      [
        "sc\xE9nario"
      ]
    ],
    "query": [
      [
        "requ\xEAte"
      ]
    ],
    "ontology": [
      [
        "la",
        "taxonomie",
        "est"
      ],
      [
        "l'ontologie",
        "est"
      ]
    ],
    "predicates": [
      [
        "les",
        "pr\xE9dicats",
        "sont"
      ]
    ],
    "templates": [
      [
        "les",
        "mod\xE8les",
        "sont"
      ]
    ],
    "fluents": [
      [
        "les",
        "fluents",
        "sont"
      ]
    ],
    "events": [
      [
        "les",
        "\xE9v\xE9nements",
        "sont"
      ]
    ],
    "actions": [
      [
        "les",
        "actions",
        "sont"
      ]
    ],
    "prolog_events": [
      [
        "les",
        "\xE9v\xE9nements",
        "prolog",
        "sont"
      ]
    ],
    "constants": [
      [
        "les",
        "constantes",
        "sont"
      ]
    ],
    "functions": [
      [
        "les",
        "fonctions",
        "sont"
      ]
    ],
    "constant_value_of": [
      [
        "la",
        "valeur",
        "de"
      ]
    ],
    "meta_target": [
      [
        "la",
        "langue",
        "cible",
        "est"
      ]
    ],
    "marker": [
      [
        "section"
      ]
    ],
    "marker_is": [
      [
        "est"
      ]
    ],
    "marker_applies_where": [
      [
        "s'applique",
        "lorsque"
      ],
      [
        "s'applique",
        "quand"
      ]
    ],
    "annexes": [
      [
        "les",
        "annexes",
        "\xE0",
        "la",
        "base",
        "de",
        "connaissances",
        "sont"
      ],
      [
        "les",
        "annexes",
        "au",
        "contrat",
        "sont"
      ],
      [
        "les",
        "annexes",
        "du",
        "contrat",
        "sont"
      ]
    ],
    "guard": [
      [
        "la",
        "base",
        "de",
        "connaissances"
      ],
      [
        "les",
        "\xE9v\xE9nements",
        "prolog"
      ],
      [
        "le",
        "contexte",
        "des",
        "faits"
      ],
      [
        "les",
        "\xE9v\xE9nements",
        "sont"
      ],
      [
        "les",
        "constantes",
        "sont"
      ],
      [
        "les",
        "pr\xE9dicats",
        "sont"
      ],
      [
        "les",
        "fonctions",
        "sont"
      ],
      [
        "la",
        "taxonomie",
        "est"
      ],
      [
        "les",
        "mod\xE8les",
        "sont"
      ],
      [
        "les",
        "fluents",
        "sont"
      ],
      [
        "les",
        "actions",
        "sont"
      ],
      [
        "l'ontologie",
        "est"
      ],
      [
        "la",
        "langue",
        "cible"
      ],
      [
        "le",
        "contrat"
      ],
      [
        "sc\xE9nario"
      ],
      [
        "requ\xEAte"
      ]
    ],
    "reserved_word": [
      [
        "\xE9v\xE9nements"
      ],
      [
        "taxonomie"
      ],
      [
        "pr\xE9dicats"
      ],
      [
        "fonctions"
      ],
      [
        "contrat"
      ],
      [
        "mod\xE8les"
      ],
      [
        "fluents"
      ],
      [
        "langue"
      ],
      [
        "base"
      ]
    ],
    "expects": [
      [
        "attend"
      ]
    ],
    "answers": [
      [
        "les",
        "r\xE9ponses"
      ],
      [
        "r\xE9ponses"
      ]
    ],
    "and_unknowns": [
      [
        "et",
        "les",
        "inconnues"
      ],
      [
        "et",
        "inconnues"
      ],
      [
        "et",
        "inconnus"
      ]
    ],
    "and_any_unknowns": [
      [
        "et",
        "quelles",
        "que",
        "soient",
        "les",
        "inconnues"
      ],
      [
        "et",
        "toutes",
        "inconnues"
      ],
      [
        "et",
        "tous",
        "inconnus"
      ]
    ],
    "rule": [
      [
        "r\xE8gle"
      ]
    ],
    "does_not_apply": [
      [
        "ne",
        "s'applique",
        "pas"
      ]
    ],
    "if": [
      [
        "si"
      ]
    ],
    "only_if": [
      [
        "uniquement",
        "si"
      ],
      [
        "seulement",
        "si"
      ]
    ],
    "unless": [
      [
        "sauf",
        "si"
      ]
    ],
    "and_unless": [
      [
        "et",
        "sauf",
        "si"
      ]
    ],
    "and": [
      [
        "et"
      ]
    ],
    "or": [
      [
        "ou"
      ]
    ],
    "either": [
      [
        "une",
        "des",
        "conditions",
        "suivantes"
      ],
      [
        "une",
        "des",
        "suivantes"
      ],
      [
        "un",
        "des",
        "suivants"
      ]
    ],
    "any_of": [
      [
        "l'une",
        "quelconque",
        "des",
        "conditions",
        "suivantes"
      ],
      [
        "une",
        "quelconque",
        "des",
        "suivantes"
      ],
      [
        "un",
        "quelconque",
        "des",
        "suivants"
      ]
    ],
    "all_of": [
      [
        "toutes",
        "les",
        "conditions",
        "suivantes"
      ],
      [
        "toutes",
        "les",
        "suivantes"
      ],
      [
        "tous",
        "les",
        "suivants"
      ]
    ],
    "any_of_the_following": [
      [
        "l'une",
        "des",
        "suivantes"
      ],
      [
        "une",
        "des",
        "suivantes"
      ],
      [
        "l'un",
        "des",
        "suivants"
      ],
      [
        "un",
        "des",
        "suivants"
      ]
    ],
    "none_of_the_following": [
      [
        "aucune",
        "des",
        "suivantes"
      ],
      [
        "aucun",
        "des",
        "suivants"
      ]
    ],
    "all_of_the_following": [
      [
        "toutes",
        "les",
        "suivantes"
      ],
      [
        "chacun",
        "des",
        "suivants"
      ],
      [
        "tous",
        "les",
        "suivants"
      ]
    ],
    "any_of_list": [
      [
        "une",
        "de"
      ],
      [
        "un",
        "de"
      ]
    ],
    "none_of_list": [
      [
        "aucune",
        "de"
      ],
      [
        "aucun",
        "de"
      ]
    ],
    "amount_up_to": [
      [
        "dans",
        "la",
        "limite",
        "de"
      ],
      [
        "\xE0",
        "concurrence",
        "de"
      ],
      [
        "jusqu'\xE0"
      ]
    ],
    "amount_less": [
      [
        "d\xE9duction",
        "faite",
        "de"
      ],
      [
        "moins"
      ]
    ],
    "amount_whichever_less": [
      [
        "le",
        "moins",
        "\xE9lev\xE9",
        "des",
        "deux"
      ],
      [
        "le",
        "plus",
        "petit",
        "des",
        "deux"
      ]
    ],
    "amount_whichever_greater": [
      [
        "le",
        "plus",
        "\xE9lev\xE9",
        "des",
        "deux"
      ],
      [
        "le",
        "plus",
        "grand",
        "des",
        "deux"
      ]
    ],
    "amount_least_of": [
      [
        "le",
        "moins",
        "\xE9lev\xE9",
        "des",
        "montants",
        "suivants"
      ],
      [
        "le",
        "plus",
        "petit",
        "des",
        "suivants"
      ]
    ],
    "amount_greatest_of": [
      [
        "le",
        "plus",
        "\xE9lev\xE9",
        "des",
        "montants",
        "suivants"
      ],
      [
        "le",
        "plus",
        "grand",
        "des",
        "suivants"
      ]
    ],
    "at_least_one_of": [
      [
        "au",
        "moins",
        "une",
        "des",
        "conditions",
        "suivantes"
      ],
      [
        "au",
        "moins",
        "une",
        "des",
        "suivantes"
      ],
      [
        "au",
        "moins",
        "un",
        "des",
        "suivants"
      ]
    ],
    "one": [
      [
        "une"
      ],
      [
        "un"
      ]
    ],
    "of": [
      [
        "de"
      ]
    ],
    "all": [
      [
        "toutes"
      ],
      [
        "tous"
      ]
    ],
    "not_the_case": [
      [
        "il",
        "n'est",
        "pas",
        "vrai",
        "que"
      ],
      [
        "il",
        "est",
        "exclu",
        "que"
      ],
      [
        "il",
        "est",
        "faux",
        "que"
      ]
    ],
    "forall": [
      [
        "pour",
        "tous",
        "les",
        "cas",
        "o\xF9"
      ],
      [
        "dans",
        "tous",
        "les",
        "cas",
        "o\xF9"
      ]
    ],
    "it_the_case": [
      [
        "il",
        "est",
        "av\xE9r\xE9",
        "que"
      ]
    ],
    "for_case": [
      [
        "pour",
        "le",
        "cas"
      ]
    ],
    "it_is_true_that": [
      [
        "il",
        "est",
        "vrai",
        "que"
      ]
    ],
    "it_is": [
      [
        "il",
        "est"
      ]
    ],
    "whether": [
      [
        "si"
      ]
    ],
    "known_as": [
      [
        "connu",
        "comme"
      ]
    ],
    "by_default": [
      [
        "par",
        "d\xE9faut"
      ]
    ],
    "defines_global": [
      [
        "d\xE9finit",
        "global"
      ]
    ],
    "opposite": [
      [
        "oppos\xE9"
      ]
    ],
    "synonym": [
      [
        "synonyme"
      ]
    ],
    "prepositional": [
      [
        "pr\xE9positionnelle"
      ],
      [
        "pr\xE9positionnel"
      ],
      [
        "compos\xE9e"
      ],
      [
        "compos\xE9"
      ]
    ],
    "unknown": [
      [
        "supposable"
      ],
      [
        "inconnue"
      ],
      [
        "suppos\xE9e"
      ],
      [
        "pr\xE9sum\xE9e"
      ],
      [
        "inconnu"
      ],
      [
        "suppos\xE9"
      ],
      [
        "pr\xE9sum\xE9"
      ]
    ],
    "undefined": [
      [
        "\xE9l\xE9ment",
        "de",
        "sc\xE9nario"
      ],
      [
        "ind\xE9finie"
      ],
      [
        "ind\xE9fini"
      ]
    ],
    "article": [
      [
        "quelque"
      ],
      [
        "une"
      ],
      [
        "les"
      ],
      [
        "un"
      ],
      [
        "le"
      ],
      [
        "la"
      ]
    ],
    "ignorable": [
      [
        "\xE9taient"
      ],
      [
        "avaient"
      ],
      [
        "furent"
      ],
      [
        "\xE9tait"
      ],
      [
        "avait"
      ],
      [
        "sont"
      ],
      [
        "une"
      ],
      [
        "les"
      ],
      [
        "fut"
      ],
      [
        "ont"
      ],
      [
        "\xE9t\xE9"
      ],
      [
        "un"
      ],
      [
        "le"
      ],
      [
        "la"
      ],
      [
        "a"
      ]
    ],
    "reserved": [
      [
        "dit"
      ],
      [
        "que"
      ],
      [
        "si"
      ],
      [
        "et"
      ],
      [
        "ou"
      ]
    ],
    "qualifier": [
      [
        "pr\xE9c\xE9dente"
      ],
      [
        "troisi\xE8me"
      ],
      [
        "quatri\xE8me"
      ],
      [
        "cinqui\xE8me"
      ],
      [
        "pr\xE9c\xE9dent"
      ],
      [
        "prochaine"
      ],
      [
        "originale"
      ],
      [
        "premi\xE8re"
      ],
      [
        "deuxi\xE8me"
      ],
      [
        "septi\xE8me"
      ],
      [
        "huiti\xE8me"
      ],
      [
        "neuvi\xE8me"
      ],
      [
        "nouvelle"
      ],
      [
        "prochain"
      ],
      [
        "suivante"
      ],
      [
        "actuelle"
      ],
      [
        "derni\xE8re"
      ],
      [
        "original"
      ],
      [
        "premier"
      ],
      [
        "seconde"
      ],
      [
        "sixi\xE8me"
      ],
      [
        "dixi\xE8me"
      ],
      [
        "nouveau"
      ],
      [
        "suivant"
      ],
      [
        "dernier"
      ],
      [
        "second"
      ],
      [
        "nouvel"
      ],
      [
        "actuel"
      ],
      [
        "unique"
      ],
      [
        "donn\xE9e"
      ],
      [
        "autre"
      ],
      [
        "donn\xE9"
      ],
      [
        "m\xEAme"
      ]
    ],
    "copula": [
      [
        "\xE9taient"
      ],
      [
        "furent"
      ],
      [
        "\xE9tait"
      ],
      [
        "sont"
      ],
      [
        "est"
      ],
      [
        "fut"
      ]
    ],
    "definite_article": [
      [
        "les"
      ],
      [
        "le"
      ],
      [
        "la"
      ]
    ],
    "determiner_definite": [
      [
        "cette"
      ],
      [
        "cet"
      ],
      [
        "ce"
      ]
    ],
    "each": [
      [
        "chaque"
      ]
    ],
    "wh_var": [
      [
        "quelles"
      ],
      [
        "quelle"
      ],
      [
        "quels"
      ],
      [
        "quel"
      ]
    ],
    "who": [
      [
        "qui"
      ]
    ],
    "what": [
      [
        "quoi"
      ]
    ],
    "when": [
      [
        "quand"
      ]
    ],
    "where": [
      [
        "o\xF9"
      ]
    ],
    "which": [
      [
        "quelles"
      ],
      [
        "quelle"
      ],
      [
        "quels"
      ],
      [
        "quel"
      ]
    ],
    "meta_marker": [
      [
        "que"
      ],
      [
        "dit"
      ]
    ],
    "that": [
      [
        "que"
      ]
    ],
    "is_a": [
      [
        "est",
        "une"
      ],
      [
        "est",
        "un"
      ],
      [
        "est",
        "de"
      ]
    ],
    "sum": [
      [
        "somme"
      ]
    ],
    "count": [
      [
        "nombre"
      ],
      [
        "compte"
      ]
    ],
    "average": [
      [
        "moyenne"
      ]
    ],
    "min": [
      [
        "minimum"
      ],
      [
        "min"
      ]
    ],
    "max": [
      [
        "maximum"
      ],
      [
        "max"
      ]
    ],
    "list": [
      [
        "liste"
      ]
    ],
    "is_the": [
      [
        "est",
        "la"
      ],
      [
        "est",
        "le"
      ]
    ],
    "of_each": [
      [
        "de",
        "chaque"
      ]
    ],
    "such_that": [
      [
        "telles",
        "que"
      ],
      [
        "telle",
        "que"
      ],
      [
        "tels",
        "que"
      ],
      [
        "tel",
        "que"
      ]
    ],
    "assuming": [
      [
        "en",
        "supposant",
        "que"
      ],
      [
        "en",
        "supposant"
      ],
      [
        "supposant"
      ]
    ],
    "assuming_and": [
      [
        "et"
      ]
    ],
    "article_narrow": [
      [
        "une"
      ],
      [
        "les"
      ],
      [
        "un"
      ],
      [
        "le"
      ],
      [
        "la"
      ]
    ],
    "connective_heuristic": [
      [
        "\xE9taient"
      ],
      [
        "depuis"
      ],
      [
        "envers"
      ],
      [
        "entre"
      ],
      [
        "\xE9tait"
      ],
      [
        "comme"
      ],
      [
        "apr\xE8s"
      ],
      [
        "avant"
      ],
      [
        "selon"
      ],
      [
        "dans"
      ],
      [
        "pour"
      ],
      [
        "avec"
      ],
      [
        "sont"
      ],
      [
        "sous"
      ],
      [
        "chez"
      ],
      [
        "sans"
      ],
      [
        "vers"
      ],
      [
        "une"
      ],
      [
        "les"
      ],
      [
        "aux"
      ],
      [
        "des"
      ],
      [
        "par"
      ],
      [
        "est"
      ],
      [
        "que"
      ],
      [
        "sur"
      ],
      [
        "un"
      ],
      [
        "le"
      ],
      [
        "la"
      ],
      [
        "en"
      ],
      [
        "au"
      ],
      [
        "du"
      ],
      [
        "de"
      ],
      [
        "et"
      ],
      [
        "ou"
      ],
      [
        "\xE0"
      ]
    ],
    "value_kind": [
      [
        "pourcentage"
      ],
      [
        "montant"
      ],
      [
        "nombre"
      ],
      [
        "somme"
      ],
      [
        "ann\xE9e"
      ],
      [
        "date"
      ]
    ],
    "money_type": [
      [
        "allocation"
      ],
      [
        "d\xE9duction"
      ],
      [
        "paiement"
      ],
      [
        "montant"
      ],
      [
        "salaire"
      ],
      [
        "dollars"
      ],
      [
        "argent"
      ],
      [
        "revenu"
      ],
      [
        "livres"
      ],
      [
        "somme"
      ],
      [
        "frais"
      ],
      [
        "imp\xF4t"
      ],
      [
        "prime"
      ],
      [
        "euros"
      ],
      [
        "prix"
      ],
      [
        "co\xFBt"
      ]
    ],
    "amount_kind": [
      [
        "indemnisation"
      ],
      [
        "compensation"
      ],
      [
        "prestation"
      ],
      [
        "franchise"
      ],
      [
        "indemnit\xE9"
      ],
      [
        "plafond"
      ],
      [
        "r\xE9serve"
      ],
      [
        "limite"
      ],
      [
        "valeur"
      ],
      [
        "solde"
      ],
      [
        "perte"
      ],
      [
        "total"
      ],
      [
        "taux"
      ]
    ],
    "image": [
      [
        "image"
      ]
    ],
    "lps_when": [
      [
        "quand"
      ]
    ],
    "lps_then": [
      [
        "alors"
      ]
    ],
    "lps_if": [
      [
        "si"
      ]
    ],
    "lps_initially": [
      [
        "initialement"
      ]
    ],
    "lps_must_not": [
      [
        "il",
        "ne",
        "doit",
        "pas",
        "\xEAtre",
        "vrai",
        "que"
      ]
    ],
    "lps_goal": [
      [
        "le",
        "but",
        "est",
        "que"
      ]
    ],
    "lps_initiate": [
      [
        "initier"
      ]
    ],
    "lps_terminate": [
      [
        "terminer"
      ]
    ],
    "lps_that_is": [
      [
        "qui",
        "est"
      ]
    ],
    "lps_becomes": [
      [
        "devient"
      ]
    ],
    "lps_at": [
      [
        "\xE0"
      ]
    ],
    "lps_from": [
      [
        "de"
      ]
    ],
    "lps_to": [
      [
        "jusqu'\xE0"
      ]
    ],
    "lps_max_time": [
      [
        "le",
        "temps",
        "maximum",
        "est"
      ]
    ],
    "lps_max_real_time": [
      [
        "le",
        "temps",
        "r\xE9el",
        "maximum",
        "est"
      ]
    ],
    "lps_min_cycle_time": [
      [
        "le",
        "temps",
        "de",
        "cycle",
        "minimum",
        "est"
      ]
    ],
    "lps_this_law_replaces": [
      [
        "cette",
        "loi",
        "remplace",
        "la",
        "loi"
      ]
    ],
    "lps_this_constraint_replaces": [
      [
        "cette",
        "contrainte",
        "remplace",
        "la",
        "contrainte"
      ]
    ],
    "lps_of": [
      [
        "de"
      ]
    ],
    "provenance_required": [
      [
        "les",
        "faits",
        "du",
        "sc\xE9nario",
        "exigent",
        "une",
        "provenance"
      ]
    ],
    "memorable": [
      [
        "m\xE9morisable"
      ],
      [
        "m\xE9moris\xE9e"
      ],
      [
        "m\xE9moris\xE9"
      ]
    ],
    "chain_of": [
      [
        "cha\xEEne",
        "de"
      ]
    ],
    "one_value": [
      [
        "valeur",
        "unique"
      ],
      [
        "une",
        "valeur"
      ]
    ],
    "judged": [
      [
        "\xE9valuative"
      ],
      [
        "\xE9valuatif"
      ],
      [
        "appr\xE9ci\xE9e"
      ],
      [
        "appr\xE9ci\xE9"
      ],
      [
        "jug\xE9e"
      ],
      [
        "jug\xE9"
      ]
    ],
    "according_to": [
      [
        "selon"
      ]
    ],
    "as_stated_in": [
      [
        "comme",
        "indiqu\xE9",
        "dans"
      ]
    ],
    "at_locator": [
      [
        "\xE0"
      ]
    ],
    "because": [
      [
        "au",
        "motif",
        "que"
      ],
      [
        "parce",
        "que"
      ],
      [
        "car"
      ]
    ],
    "with_provenance": [
      [
        "avec",
        "pour",
        "source"
      ],
      [
        "avec",
        "provenance"
      ]
    ],
    "confer": [
      [
        "confer"
      ],
      [
        "voir"
      ]
    ],
    "otherwise": [
      [
        "autrement"
      ],
      [
        "sinon"
      ]
    ],
    "table_open": [
      [
        "la",
        "table"
      ]
    ],
    "table_word": [
      [
        "table"
      ]
    ],
    "table_loaded_from": [
      [
        "charg\xE9e",
        "depuis"
      ],
      [
        "charg\xE9e",
        "de"
      ]
    ],
    "table_with": [
      [
        "avec"
      ]
    ],
    "first_match": [
      [
        "premi\xE8re",
        "correspondance"
      ]
    ],
    "all_matches": [
      [
        "toutes",
        "les",
        "correspondances"
      ]
    ],
    "unique_match": [
      [
        "correspondance",
        "unique"
      ]
    ],
    "table_any": [
      [
        "quelconque"
      ]
    ],
    "section_applicability": [
      [
        "applicabilit\xE9"
      ]
    ],
    "section_question": [
      [
        "question"
      ]
    ],
    "section_remedy": [
      [
        "cons\xE9quences"
      ],
      [
        "r\xE9paration"
      ],
      [
        "rem\xE8de"
      ]
    ],
    "services_include": [
      [
        "comprend",
        "ces",
        "services"
      ],
      [
        "inclut",
        "ces",
        "services"
      ]
    ],
    "service_at": [
      [
        "\xE0"
      ]
    ],
    "service_as": [
      [
        "comme",
        "une"
      ],
      [
        "comme",
        "un"
      ],
      [
        "comme"
      ]
    ],
    "via_service": [
      [
        "via",
        "le",
        "service"
      ],
      [
        "via",
        "service"
      ]
    ],
    "kind_semantic_matcher": [
      [
        "comparateur",
        "s\xE9mantique"
      ]
    ],
    "flip_query": [
      [
        "quels",
        "changements",
        "minimaux",
        "du",
        "sc\xE9nario",
        "font",
        "que"
      ],
      [
        "quel",
        "changement",
        "minimal",
        "du",
        "sc\xE9nario",
        "fait",
        "que"
      ]
    ],
    "cases_query": [
      [
        "quels",
        "cas",
        "font",
        "que"
      ],
      [
        "quel",
        "cas",
        "fait",
        "que"
      ]
    ],
    "case_exists_query": [
      [
        "peut-il",
        "\xEAtre",
        "vrai",
        "que"
      ],
      [
        "il",
        "y",
        "a",
        "un",
        "cas",
        "o\xF9"
      ]
    ],
    "changes": [
      [
        "les",
        "changements"
      ],
      [
        "changements"
      ]
    ],
    "view_open": [
      [
        "la",
        "vue"
      ]
    ],
    "view_title": [
      [
        "le",
        "titre",
        "est"
      ]
    ],
    "view_case_scenario": [
      [
        "le",
        "cas",
        "est",
        "un",
        "sc\xE9nario"
      ]
    ],
    "view_with_documents": [
      [
        "avec",
        "les",
        "documents",
        "o\xF9",
        "il",
        "est",
        "\xE9nonc\xE9"
      ],
      [
        "avec",
        "le",
        "document",
        "o\xF9",
        "il",
        "est",
        "\xE9nonc\xE9"
      ]
    ],
    "view_case_about": [
      [
        "le",
        "cas",
        "porte",
        "sur"
      ]
    ],
    "view_facts_about": [
      [
        "les",
        "faits",
        "concernant"
      ]
    ],
    "view_are": [
      [
        "sont"
      ]
    ],
    "view_judgments": [
      [
        "les",
        "jugements",
        "sont"
      ]
    ],
    "view_other_facts": [
      [
        "les",
        "autres",
        "faits",
        "peuvent",
        "\xEAtre",
        "ajout\xE9s"
      ]
    ],
    "view_no_other_facts": [
      [
        "les",
        "autres",
        "faits",
        "ne",
        "peuvent",
        "pas",
        "\xEAtre",
        "ajout\xE9s"
      ]
    ],
    "view_sources": [
      [
        "chaque",
        "fait",
        "montre",
        "qui",
        "le",
        "d\xE9clare"
      ]
    ],
    "view_one_at_a_time": [
      [
        "les",
        "faits",
        "sont",
        "demand\xE9s",
        "un",
        "par",
        "un"
      ]
    ],
    "view_question_for": [
      [
        "la",
        "question",
        "pour"
      ]
    ],
    "view_result_query": [
      [
        "le",
        "r\xE9sultat",
        "est",
        "la",
        "r\xE9ponse",
        "\xE0",
        "la",
        "requ\xEAte"
      ]
    ],
    "view_headed_by": [
      [
        "men\xE9",
        "par"
      ]
    ],
    "view_in": [
      [
        "en"
      ]
    ],
    "view_result_whether": [
      [
        "le",
        "r\xE9sultat",
        "indique",
        "si"
      ],
      [
        "le",
        "r\xE9sultat",
        "est",
        "si"
      ]
    ],
    "view_result_reads": [
      [
        "le",
        "r\xE9sultat",
        "dit"
      ]
    ],
    "view_when_holds": [
      [
        "quand",
        "il",
        "est",
        "vrai"
      ]
    ],
    "view_when_not": [
      [
        "quand",
        "il",
        "est",
        "faux"
      ]
    ],
    "view_citations": [
      [
        "le",
        "r\xE9sultat",
        "montre",
        "ses",
        "citations"
      ]
    ],
    "view_reasons": [
      [
        "le",
        "r\xE9sultat",
        "montre",
        "ses",
        "raisons"
      ]
    ],
    "view_stage": [
      [
        "le",
        "r\xE9sultat",
        "montre",
        "le",
        "stade",
        "atteint"
      ]
    ],
    "view_missing": [
      [
        "le",
        "r\xE9sultat",
        "demande",
        "ce",
        "qui",
        "manque"
      ]
    ],
    "view_flipped": [
      [
        "le",
        "r\xE9sultat",
        "peut",
        "\xEAtre",
        "invers\xE9"
      ]
    ],
    "view_as": [
      [
        "comme"
      ]
    ],
    "view_compare": [
      [
        "le",
        "r\xE9sultat",
        "est",
        "compar\xE9",
        "au",
        "sc\xE9nario"
      ]
    ],
    "view_answers_to": [
      [
        "les",
        "r\xE9ponses",
        "\xE0"
      ]
    ],
    "view_listed_as": [
      [
        "sont",
        "list\xE9es",
        "comme"
      ],
      [
        "sont",
        "list\xE9s",
        "comme"
      ]
    ],
    "view_flagged": [
      [
        "le",
        "cas",
        "est",
        "signal\xE9",
        "comme"
      ]
    ],
    "view_flag_when": [
      [
        "quand"
      ]
    ],
    "view_flag_when_query": [
      [
        "quand",
        "la",
        "requ\xEAte"
      ]
    ],
    "view_has_answer": [
      [
        "a",
        "une",
        "r\xE9ponse"
      ]
    ],
    "view_numbers_shown": [
      [
        "les",
        "nombres",
        "sont",
        "affich\xE9s",
        "avec"
      ]
    ],
    "view_decimals": [
      [
        "d\xE9cimales"
      ]
    ],
    "view_documents": [
      [
        "les",
        "documents",
        "du",
        "cas",
        "sont",
        "montr\xE9s",
        "\xE0",
        "c\xF4t\xE9",
        "des",
        "faits"
      ],
      [
        "le",
        "document",
        "du",
        "cas",
        "est",
        "montr\xE9",
        "\xE0",
        "c\xF4t\xE9",
        "des",
        "faits"
      ]
    ],
    "view_cases": [
      [
        "les",
        "cas",
        "sont",
        "list\xE9s",
        "avec",
        "leurs",
        "r\xE9sultats"
      ]
    ],
    "view_draft": [
      [
        "le",
        "brouillon",
        "dit"
      ],
      [
        "le",
        "projet",
        "dit"
      ]
    ],
    "view_flip_keeps": [
      [
        "l'inversion",
        "garde"
      ]
    ],
    "view_section": [
      [
        "la",
        "section"
      ]
    ],
    "view_reads": [
      [
        "dit"
      ]
    ],
    "cells_open": [
      [
        "les",
        "cellules",
        "du",
        "service"
      ]
    ],
    "cells_are": [
      [
        "sont"
      ]
    ],
    "cells_sheet": [
      [
        "la",
        "feuille",
        "est"
      ]
    ],
    "cells_cell": [
      [
        "la",
        "cellule"
      ]
    ],
    "notice_start": [
      [
        "mentions",
        "l\xE9gales"
      ],
      [
        "avis",
        "juridique"
      ],
      [
        "avertissement"
      ],
      [
        "copyright"
      ],
      [
        "licence"
      ],
      [
        "(c)"
      ],
      [
        "\xA9"
      ]
    ],
    "lps_time_noun": [
      [
        "instant"
      ],
      [
        "moment"
      ],
      [
        "temps"
      ]
    ]
  },
  "it": {
    "kb_open": [
      [
        "la",
        "base",
        "di",
        "conoscenza"
      ]
    ],
    "kb_include": [
      [
        "include"
      ]
    ],
    "kb_extends": [
      [
        "estende"
      ]
    ],
    "contract_open": [
      [
        "il",
        "contratto"
      ]
    ],
    "contract_states": [
      [
        "stabilisce",
        "che"
      ]
    ],
    "resources_include": [
      [
        "include",
        "queste",
        "risorse"
      ]
    ],
    "facts_background_include": [
      [
        "il",
        "contesto",
        "dei",
        "fatti",
        "include",
        "queste",
        "risorse"
      ]
    ],
    "scenarios_include": [
      [
        "include",
        "questi",
        "scenari"
      ]
    ],
    "scenario": [
      [
        "scenario"
      ]
    ],
    "query": [
      [
        "interrogazione"
      ]
    ],
    "ontology": [
      [
        "la",
        "tassonomia",
        "\xE8"
      ]
    ],
    "predicates": [
      [
        "i",
        "predicati",
        "sono"
      ]
    ],
    "templates": [
      [
        "i",
        "modelli",
        "sono"
      ]
    ],
    "fluents": [
      [
        "i",
        "fluenti",
        "sono"
      ]
    ],
    "events": [
      [
        "gli",
        "eventi",
        "sono"
      ]
    ],
    "actions": [
      [
        "le",
        "azioni",
        "sono"
      ]
    ],
    "prolog_events": [
      [
        "gli",
        "eventi",
        "prolog",
        "sono"
      ]
    ],
    "constants": [
      [
        "le",
        "costanti",
        "sono"
      ]
    ],
    "functions": [
      [
        "le",
        "funzioni",
        "sono"
      ]
    ],
    "constant_value_of": [
      [
        "il",
        "valore",
        "di"
      ]
    ],
    "meta_target": [
      [
        "il",
        "linguaggio",
        "obiettivo",
        "\xE8"
      ]
    ],
    "marker": [
      [
        "sezione"
      ]
    ],
    "marker_is": [
      [
        "\xE8"
      ]
    ],
    "marker_applies_where": [
      [
        "si",
        "applica",
        "quando"
      ],
      [
        "si",
        "applica",
        "dove"
      ]
    ],
    "annexes": [
      [
        "gli",
        "allegati",
        "alla",
        "base",
        "di",
        "conoscenza",
        "sono"
      ],
      [
        "gli",
        "allegati",
        "al",
        "contratto",
        "sono"
      ]
    ],
    "guard": [
      [
        "il",
        "linguaggio",
        "obiettivo"
      ],
      [
        "la",
        "base",
        "di",
        "conoscenza"
      ],
      [
        "il",
        "contesto",
        "dei",
        "fatti"
      ],
      [
        "gli",
        "eventi",
        "prolog"
      ],
      [
        "i",
        "predicati",
        "sono"
      ],
      [
        "le",
        "funzioni",
        "sono"
      ],
      [
        "le",
        "costanti",
        "sono"
      ],
      [
        "la",
        "tassonomia",
        "\xE8"
      ],
      [
        "gli",
        "eventi",
        "sono"
      ],
      [
        "interrogazione"
      ],
      [
        "i",
        "modelli",
        "sono"
      ],
      [
        "i",
        "fluenti",
        "sono"
      ],
      [
        "le",
        "azioni",
        "sono"
      ],
      [
        "il",
        "contratto"
      ],
      [
        "scenario"
      ]
    ],
    "reserved_word": [
      [
        "tassonomia"
      ],
      [
        "linguaggio"
      ],
      [
        "contratto"
      ],
      [
        "predicati"
      ],
      [
        "funzioni"
      ],
      [
        "modelli"
      ],
      [
        "fluenti"
      ],
      [
        "eventi"
      ],
      [
        "base"
      ]
    ],
    "expects": [
      [
        "attende"
      ]
    ],
    "answers": [
      [
        "risposte"
      ]
    ],
    "and_unknowns": [
      [
        "e",
        "sconosciuti"
      ],
      [
        "e",
        "sconosciute"
      ]
    ],
    "and_any_unknowns": [
      [
        "e",
        "qualsiasi",
        "sconosciuto"
      ],
      [
        "e",
        "qualunque",
        "sconosciuto"
      ]
    ],
    "rule": [
      [
        "regola"
      ]
    ],
    "does_not_apply": [
      [
        "non",
        "si",
        "applica"
      ]
    ],
    "if": [
      [
        "se"
      ]
    ],
    "only_if": [
      [
        "soltanto",
        "se"
      ],
      [
        "solo",
        "se"
      ]
    ],
    "unless": [
      [
        "a",
        "meno",
        "che"
      ],
      [
        "salvo",
        "che"
      ]
    ],
    "and_unless": [
      [
        "e",
        "a",
        "meno",
        "che"
      ],
      [
        "e",
        "salvo",
        "che"
      ]
    ],
    "and": [
      [
        "e"
      ]
    ],
    "or": [
      [
        "oppure"
      ],
      [
        "o"
      ]
    ],
    "either": [
      [
        "una",
        "delle",
        "seguenti"
      ],
      [
        "uno",
        "dei",
        "seguenti"
      ]
    ],
    "any_of": [
      [
        "qualcuna",
        "delle",
        "seguenti"
      ],
      [
        "qualcuno",
        "dei",
        "seguenti"
      ]
    ],
    "all_of": [
      [
        "tutte",
        "le",
        "seguenti"
      ],
      [
        "tutti",
        "i",
        "seguenti"
      ]
    ],
    "any_of_the_following": [
      [
        "uno",
        "qualsiasi",
        "dei",
        "seguenti"
      ],
      [
        "una",
        "delle",
        "seguenti"
      ],
      [
        "uno",
        "dei",
        "seguenti"
      ]
    ],
    "none_of_the_following": [
      [
        "nessuna",
        "delle",
        "seguenti"
      ],
      [
        "nessuno",
        "dei",
        "seguenti"
      ]
    ],
    "all_of_the_following": [
      [
        "ciascuno",
        "dei",
        "seguenti"
      ],
      [
        "tutte",
        "le",
        "seguenti"
      ],
      [
        "tutti",
        "i",
        "seguenti"
      ]
    ],
    "any_of_list": [
      [
        "qualsiasi",
        "di"
      ],
      [
        "uno",
        "di"
      ],
      [
        "una",
        "di"
      ]
    ],
    "none_of_list": [
      [
        "nessuno",
        "di"
      ],
      [
        "nessuna",
        "di"
      ]
    ],
    "amount_up_to": [
      [
        "fino",
        "a",
        "un",
        "massimo",
        "di"
      ],
      [
        "entro",
        "il",
        "limite",
        "di"
      ],
      [
        "fino",
        "a"
      ]
    ],
    "amount_less": [
      [
        "dedotto"
      ],
      [
        "dedotta"
      ],
      [
        "meno"
      ]
    ],
    "amount_whichever_less": [
      [
        "quale",
        "che",
        "sia",
        "il",
        "minore"
      ],
      [
        "il",
        "minore",
        "dei",
        "due"
      ]
    ],
    "amount_whichever_greater": [
      [
        "quale",
        "che",
        "sia",
        "il",
        "maggiore"
      ],
      [
        "il",
        "maggiore",
        "dei",
        "due"
      ]
    ],
    "amount_least_of": [
      [
        "il",
        "minore",
        "dei",
        "seguenti",
        "importi"
      ],
      [
        "il",
        "minore",
        "dei",
        "seguenti"
      ]
    ],
    "amount_greatest_of": [
      [
        "il",
        "maggiore",
        "dei",
        "seguenti",
        "importi"
      ],
      [
        "il",
        "maggiore",
        "dei",
        "seguenti"
      ]
    ],
    "at_least_one_of": [
      [
        "almeno",
        "una",
        "delle",
        "seguenti"
      ],
      [
        "almeno",
        "uno",
        "dei",
        "seguenti"
      ]
    ],
    "one": [
      [
        "una"
      ],
      [
        "uno"
      ]
    ],
    "of": [
      [
        "di"
      ]
    ],
    "all": [
      [
        "tutte"
      ],
      [
        "tutti"
      ]
    ],
    "not_the_case": [
      [
        "non",
        "\xE8",
        "il",
        "caso",
        "che"
      ],
      [
        "non",
        "risulta",
        "che"
      ]
    ],
    "forall": [
      [
        "per",
        "tutti",
        "i",
        "casi",
        "in",
        "cui"
      ]
    ],
    "it_the_case": [
      [
        "\xE8",
        "il",
        "caso",
        "che"
      ],
      [
        "risulta",
        "che"
      ]
    ],
    "for_case": [
      [
        "per",
        "il",
        "caso"
      ]
    ],
    "it_is_true_that": [
      [
        "\xE8",
        "vero",
        "che"
      ]
    ],
    "it_is": [
      [
        "\xE8"
      ]
    ],
    "whether": [
      [
        "se"
      ]
    ],
    "known_as": [
      [
        "noto",
        "come"
      ]
    ],
    "by_default": [
      [
        "per",
        "impostazione",
        "predefinita"
      ],
      [
        "di",
        "default"
      ]
    ],
    "defines_global": [
      [
        "definisce",
        "globale"
      ]
    ],
    "opposite": [
      [
        "opposto"
      ]
    ],
    "synonym": [
      [
        "sinonimo"
      ]
    ],
    "prepositional": [
      [
        "preposizionale"
      ],
      [
        "composto"
      ],
      [
        "composta"
      ]
    ],
    "unknown": [
      [
        "sconosciuto"
      ],
      [
        "sconosciuta"
      ],
      [
        "assumibile"
      ],
      [
        "assunto"
      ],
      [
        "assunta"
      ]
    ],
    "undefined": [
      [
        "elemento",
        "di",
        "scenario"
      ],
      [
        "indefinito"
      ],
      [
        "indefinita"
      ]
    ],
    "article": [
      [
        "qualche"
      ],
      [
        "una"
      ],
      [
        "uno"
      ],
      [
        "gli"
      ],
      [
        "un"
      ],
      [
        "il"
      ],
      [
        "lo"
      ],
      [
        "la"
      ],
      [
        "le"
      ],
      [
        "i"
      ]
    ],
    "ignorable": [
      [
        "avevano"
      ],
      [
        "furono"
      ],
      [
        "erano"
      ],
      [
        "hanno"
      ],
      [
        "aveva"
      ],
      [
        "stato"
      ],
      [
        "stata"
      ],
      [
        "sono"
      ],
      [
        "una"
      ],
      [
        "uno"
      ],
      [
        "gli"
      ],
      [
        "era"
      ],
      [
        "un"
      ],
      [
        "il"
      ],
      [
        "lo"
      ],
      [
        "la"
      ],
      [
        "le"
      ],
      [
        "fu"
      ],
      [
        "ha"
      ],
      [
        "i"
      ]
    ],
    "reserved": [
      [
        "dice"
      ],
      [
        "che"
      ],
      [
        "se"
      ],
      [
        "e"
      ],
      [
        "o"
      ]
    ],
    "qualifier": [
      [
        "precedente"
      ],
      [
        "successivo"
      ],
      [
        "successiva"
      ],
      [
        "originale"
      ],
      [
        "prossimo"
      ],
      [
        "prossima"
      ],
      [
        "secondo"
      ],
      [
        "seconda"
      ],
      [
        "settimo"
      ],
      [
        "settima"
      ],
      [
        "attuale"
      ],
      [
        "quarto"
      ],
      [
        "quarta"
      ],
      [
        "quinto"
      ],
      [
        "quinta"
      ],
      [
        "ottavo"
      ],
      [
        "ottava"
      ],
      [
        "decimo"
      ],
      [
        "decima"
      ],
      [
        "ultimo"
      ],
      [
        "ultima"
      ],
      [
        "stesso"
      ],
      [
        "stessa"
      ],
      [
        "primo"
      ],
      [
        "prima"
      ],
      [
        "terzo"
      ],
      [
        "terza"
      ],
      [
        "sesto"
      ],
      [
        "sesta"
      ],
      [
        "altro"
      ],
      [
        "altra"
      ],
      [
        "nuovo"
      ],
      [
        "nuova"
      ],
      [
        "unico"
      ],
      [
        "unica"
      ],
      [
        "nono"
      ],
      [
        "nona"
      ]
    ],
    "copula": [
      [
        "furono"
      ],
      [
        "stanno"
      ],
      [
        "erano"
      ],
      [
        "sono"
      ],
      [
        "era"
      ],
      [
        "sta"
      ],
      [
        "fu"
      ],
      [
        "\xE8"
      ]
    ],
    "definite_article": [
      [
        "gli"
      ],
      [
        "il"
      ],
      [
        "lo"
      ],
      [
        "la"
      ],
      [
        "le"
      ],
      [
        "i"
      ]
    ],
    "determiner_definite": [
      [
        "questo"
      ],
      [
        "questa"
      ],
      [
        "quella"
      ],
      [
        "quel"
      ]
    ],
    "each": [
      [
        "ciascuna"
      ],
      [
        "ciascun"
      ],
      [
        "ogni"
      ]
    ],
    "wh_var": [
      [
        "quale"
      ],
      [
        "quali"
      ]
    ],
    "who": [
      [
        "chi"
      ]
    ],
    "what": [
      [
        "cosa"
      ]
    ],
    "when": [
      [
        "quando"
      ]
    ],
    "where": [
      [
        "dove"
      ]
    ],
    "which": [
      [
        "quale"
      ],
      [
        "quali"
      ]
    ],
    "meta_marker": [
      [
        "dice"
      ],
      [
        "che"
      ]
    ],
    "that": [
      [
        "che"
      ]
    ],
    "is_a": [
      [
        "\xE8",
        "una"
      ],
      [
        "\xE8",
        "uno"
      ],
      [
        "\xE8",
        "un"
      ],
      [
        "\xE8",
        "di"
      ]
    ],
    "sum": [
      [
        "somma"
      ]
    ],
    "count": [
      [
        "conteggio"
      ],
      [
        "conto"
      ]
    ],
    "average": [
      [
        "media"
      ]
    ],
    "min": [
      [
        "minimo"
      ],
      [
        "min"
      ]
    ],
    "max": [
      [
        "massimo"
      ],
      [
        "max"
      ]
    ],
    "list": [
      [
        "lista"
      ]
    ],
    "is_the": [
      [
        "\xE8",
        "la"
      ],
      [
        "\xE8",
        "il"
      ]
    ],
    "of_each": [
      [
        "di",
        "ciascun"
      ],
      [
        "di",
        "ogni"
      ]
    ],
    "such_that": [
      [
        "tale",
        "che"
      ],
      [
        "tali",
        "che"
      ]
    ],
    "assuming": [
      [
        "supponendo"
      ],
      [
        "assumendo"
      ]
    ],
    "assuming_and": [
      [
        "e"
      ]
    ],
    "article_narrow": [
      [
        "una"
      ],
      [
        "uno"
      ],
      [
        "gli"
      ],
      [
        "un"
      ],
      [
        "il"
      ],
      [
        "lo"
      ],
      [
        "la"
      ],
      [
        "le"
      ],
      [
        "i"
      ]
    ],
    "connective_heuristic": [
      [
        "dentro"
      ],
      [
        "nella"
      ],
      [
        "della"
      ],
      [
        "erano"
      ],
      [
        "sotto"
      ],
      [
        "sopra"
      ],
      [
        "sono"
      ],
      [
        "come"
      ],
      [
        "una"
      ],
      [
        "uno"
      ],
      [
        "gli"
      ],
      [
        "nel"
      ],
      [
        "per"
      ],
      [
        "del"
      ],
      [
        "con"
      ],
      [
        "tra"
      ],
      [
        "fra"
      ],
      [
        "era"
      ],
      [
        "che"
      ],
      [
        "un"
      ],
      [
        "il"
      ],
      [
        "lo"
      ],
      [
        "la"
      ],
      [
        "le"
      ],
      [
        "in"
      ],
      [
        "di"
      ],
      [
        "da"
      ],
      [
        "i"
      ],
      [
        "e"
      ],
      [
        "o"
      ],
      [
        "\xE8"
      ]
    ],
    "value_kind": [
      [
        "percentuale"
      ],
      [
        "importo"
      ],
      [
        "numero"
      ],
      [
        "somma"
      ],
      [
        "data"
      ],
      [
        "anno"
      ]
    ],
    "money_type": [
      [
        "pagamento"
      ],
      [
        "deduzione"
      ],
      [
        "indennit\xE0"
      ],
      [
        "sterline"
      ],
      [
        "importo"
      ],
      [
        "reddito"
      ],
      [
        "salario"
      ],
      [
        "imposta"
      ],
      [
        "dollari"
      ],
      [
        "denaro"
      ],
      [
        "prezzo"
      ],
      [
        "premio"
      ],
      [
        "somma"
      ],
      [
        "tassa"
      ],
      [
        "costo"
      ],
      [
        "euro"
      ]
    ],
    "amount_kind": [
      [
        "prestazione"
      ],
      [
        "franchigia"
      ],
      [
        "indennizzo"
      ],
      [
        "scoperto"
      ],
      [
        "compenso"
      ],
      [
        "riserva"
      ],
      [
        "perdita"
      ],
      [
        "limite"
      ],
      [
        "valore"
      ],
      [
        "totale"
      ],
      [
        "saldo"
      ],
      [
        "tasso"
      ]
    ],
    "image": [
      [
        "immagine"
      ]
    ],
    "lps_when": [
      [
        "quando"
      ]
    ],
    "lps_then": [
      [
        "allora"
      ]
    ],
    "lps_if": [
      [
        "se"
      ]
    ],
    "lps_initially": [
      [
        "inizialmente"
      ]
    ],
    "lps_must_not": [
      [
        "non",
        "deve",
        "essere",
        "vero",
        "che"
      ]
    ],
    "lps_goal": [
      [
        "l'obiettivo",
        "\xE8",
        "che"
      ]
    ],
    "lps_initiate": [
      [
        "iniziare"
      ]
    ],
    "lps_terminate": [
      [
        "terminare"
      ]
    ],
    "lps_that_is": [
      [
        "che",
        "\xE8"
      ]
    ],
    "lps_becomes": [
      [
        "diventa"
      ]
    ],
    "lps_at": [
      [
        "a"
      ]
    ],
    "lps_from": [
      [
        "da"
      ]
    ],
    "lps_to": [
      [
        "fino",
        "a"
      ]
    ],
    "lps_max_time": [
      [
        "il",
        "tempo",
        "massimo",
        "\xE8"
      ]
    ],
    "lps_max_real_time": [
      [
        "il",
        "tempo",
        "reale",
        "massimo",
        "\xE8"
      ]
    ],
    "lps_min_cycle_time": [
      [
        "il",
        "tempo",
        "minimo",
        "di",
        "ciclo",
        "\xE8"
      ]
    ],
    "lps_this_law_replaces": [
      [
        "questa",
        "legge",
        "sostituisce",
        "la",
        "legge"
      ]
    ],
    "lps_this_constraint_replaces": [
      [
        "questo",
        "vincolo",
        "sostituisce",
        "il",
        "vincolo"
      ]
    ],
    "lps_of": [
      [
        "di"
      ]
    ],
    "provenance_required": [
      [
        "i",
        "fatti",
        "dello",
        "scenario",
        "richiedono",
        "una",
        "provenienza"
      ]
    ],
    "memorable": [
      [
        "memorizzabile"
      ],
      [
        "memorizzato"
      ],
      [
        "memorizzata"
      ],
      [
        "memorabile"
      ]
    ],
    "chain_of": [
      [
        "catena",
        "di"
      ]
    ],
    "one_value": [
      [
        "valore",
        "unico"
      ],
      [
        "un",
        "valore"
      ]
    ],
    "judged": [
      [
        "valutativo"
      ],
      [
        "valutativa"
      ],
      [
        "giudicato"
      ],
      [
        "giudicata"
      ]
    ],
    "according_to": [
      [
        "stando",
        "a"
      ],
      [
        "secondo"
      ]
    ],
    "as_stated_in": [
      [
        "come",
        "indicato",
        "in"
      ],
      [
        "come",
        "risulta",
        "da"
      ]
    ],
    "at_locator": [
      [
        "alla"
      ],
      [
        "al"
      ],
      [
        "a"
      ]
    ],
    "because": [
      [
        "perch\xE9"
      ],
      [
        "poich\xE9"
      ]
    ],
    "with_provenance": [
      [
        "con",
        "provenienza"
      ]
    ],
    "confer": [
      [
        "confronta"
      ],
      [
        "confer"
      ]
    ],
    "otherwise": [
      [
        "altrimenti"
      ]
    ],
    "table_open": [
      [
        "la",
        "tabella"
      ]
    ],
    "table_word": [
      [
        "tabella"
      ]
    ],
    "table_loaded_from": [
      [
        "caricata",
        "da"
      ]
    ],
    "table_with": [
      [
        "con"
      ]
    ],
    "first_match": [
      [
        "prima",
        "corrispondenza"
      ]
    ],
    "all_matches": [
      [
        "tutte",
        "le",
        "corrispondenze"
      ]
    ],
    "unique_match": [
      [
        "corrispondenza",
        "unica"
      ]
    ],
    "table_any": [
      [
        "qualsiasi"
      ]
    ],
    "section_applicability": [
      [
        "applicabilit\xE0"
      ]
    ],
    "section_question": [
      [
        "questione"
      ]
    ],
    "section_remedy": [
      [
        "rimedio"
      ]
    ],
    "services_include": [
      [
        "include",
        "questi",
        "servizi"
      ]
    ],
    "service_at": [
      [
        "a"
      ]
    ],
    "service_as": [
      [
        "come",
        "una"
      ],
      [
        "come",
        "un"
      ],
      [
        "come"
      ]
    ],
    "via_service": [
      [
        "tramite",
        "il",
        "servizio"
      ],
      [
        "via",
        "servizio"
      ]
    ],
    "kind_semantic_matcher": [
      [
        "comparatore",
        "semantico"
      ]
    ],
    "flip_query": [
      [
        "quali",
        "cambiamenti",
        "minimi",
        "dello",
        "scenario",
        "fanno",
        "s\xEC",
        "che"
      ],
      [
        "quale",
        "cambiamento",
        "minimo",
        "dello",
        "scenario",
        "fa",
        "s\xEC",
        "che"
      ]
    ],
    "cases_query": [
      [
        "quali",
        "casi",
        "fanno",
        "s\xEC",
        "che"
      ],
      [
        "quale",
        "caso",
        "fa",
        "s\xEC",
        "che"
      ]
    ],
    "case_exists_query": [
      [
        "pu\xF2",
        "essere",
        "il",
        "caso",
        "che"
      ],
      [
        "c'\xE8",
        "un",
        "caso",
        "in",
        "cui"
      ]
    ],
    "changes": [
      [
        "cambiamenti"
      ]
    ],
    "view_open": [
      [
        "la",
        "vista"
      ]
    ],
    "view_title": [
      [
        "il",
        "titolo",
        "\xE8"
      ]
    ],
    "view_case_scenario": [
      [
        "il",
        "caso",
        "\xE8",
        "uno",
        "scenario"
      ]
    ],
    "view_with_documents": [
      [
        "con",
        "il",
        "documento",
        "in",
        "cui",
        "\xE8",
        "indicato"
      ],
      [
        "con",
        "i",
        "documenti",
        "in",
        "cui",
        "\xE8",
        "indicato"
      ]
    ],
    "view_case_about": [
      [
        "il",
        "caso",
        "riguarda"
      ]
    ],
    "view_facts_about": [
      [
        "i",
        "fatti",
        "su"
      ]
    ],
    "view_are": [
      [
        "sono"
      ]
    ],
    "view_judgments": [
      [
        "i",
        "giudizi",
        "sono"
      ]
    ],
    "view_other_facts": [
      [
        "gli",
        "altri",
        "fatti",
        "possono",
        "essere",
        "aggiunti"
      ]
    ],
    "view_no_other_facts": [
      [
        "gli",
        "altri",
        "fatti",
        "non",
        "possono",
        "essere",
        "aggiunti"
      ]
    ],
    "view_sources": [
      [
        "ogni",
        "fatto",
        "mostra",
        "chi",
        "lo",
        "afferma"
      ]
    ],
    "view_one_at_a_time": [
      [
        "i",
        "fatti",
        "sono",
        "chiesti",
        "uno",
        "alla",
        "volta"
      ]
    ],
    "view_question_for": [
      [
        "la",
        "domanda",
        "per"
      ]
    ],
    "view_result_query": [
      [
        "il",
        "risultato",
        "\xE8",
        "la",
        "risposta",
        "alla",
        "interrogazione"
      ]
    ],
    "view_headed_by": [
      [
        "guidato",
        "da"
      ]
    ],
    "view_in": [
      [
        "in"
      ]
    ],
    "view_result_whether": [
      [
        "il",
        "risultato",
        "\xE8",
        "se"
      ]
    ],
    "view_result_reads": [
      [
        "il",
        "risultato",
        "dice"
      ]
    ],
    "view_when_holds": [
      [
        "quando",
        "vale"
      ]
    ],
    "view_when_not": [
      [
        "quando",
        "non",
        "vale"
      ]
    ],
    "view_citations": [
      [
        "il",
        "risultato",
        "mostra",
        "le",
        "sue",
        "citazioni"
      ]
    ],
    "view_reasons": [
      [
        "il",
        "risultato",
        "mostra",
        "le",
        "sue",
        "ragioni"
      ]
    ],
    "view_stage": [
      [
        "il",
        "risultato",
        "mostra",
        "la",
        "fase",
        "raggiunta"
      ]
    ],
    "view_missing": [
      [
        "il",
        "risultato",
        "chiede",
        "ci\xF2",
        "che",
        "manca"
      ]
    ],
    "view_flipped": [
      [
        "il",
        "risultato",
        "pu\xF2",
        "essere",
        "invertito"
      ]
    ],
    "view_as": [
      [
        "come"
      ]
    ],
    "view_compare": [
      [
        "il",
        "risultato",
        "\xE8",
        "confrontato",
        "con",
        "lo",
        "scenario"
      ]
    ],
    "view_answers_to": [
      [
        "le",
        "risposte",
        "a"
      ]
    ],
    "view_listed_as": [
      [
        "sono",
        "elencate",
        "come"
      ]
    ],
    "view_flagged": [
      [
        "il",
        "caso",
        "\xE8",
        "segnalato",
        "come"
      ]
    ],
    "view_flag_when": [
      [
        "quando"
      ]
    ],
    "view_flag_when_query": [
      [
        "quando",
        "la",
        "query"
      ]
    ],
    "view_has_answer": [
      [
        "ha",
        "una",
        "risposta"
      ]
    ],
    "view_numbers_shown": [
      [
        "i",
        "numeri",
        "sono",
        "mostrati",
        "con"
      ]
    ],
    "view_decimals": [
      [
        "decimali"
      ]
    ],
    "view_documents": [
      [
        "i",
        "documenti",
        "del",
        "caso",
        "sono",
        "mostrati",
        "accanto",
        "ai",
        "fatti"
      ],
      [
        "il",
        "documento",
        "del",
        "caso",
        "\xE8",
        "mostrato",
        "accanto",
        "ai",
        "fatti"
      ]
    ],
    "view_cases": [
      [
        "i",
        "casi",
        "sono",
        "elencati",
        "con",
        "i",
        "loro",
        "risultati"
      ]
    ],
    "view_draft": [
      [
        "la",
        "bozza",
        "dice"
      ]
    ],
    "view_flip_keeps": [
      [
        "l'inversione",
        "mantiene"
      ]
    ],
    "view_section": [
      [
        "la",
        "sezione"
      ]
    ],
    "view_reads": [
      [
        "dice"
      ]
    ],
    "cells_open": [
      [
        "le",
        "celle",
        "del",
        "servizio"
      ]
    ],
    "cells_are": [
      [
        "sono"
      ]
    ],
    "cells_sheet": [
      [
        "il",
        "foglio",
        "\xE8"
      ]
    ],
    "cells_cell": [
      [
        "la",
        "cella"
      ]
    ],
    "notice_start": [
      [
        "esclusione",
        "di",
        "responsabilit\xE0"
      ],
      [
        "avviso",
        "legale"
      ],
      [
        "avvertenza"
      ],
      [
        "copyright"
      ],
      [
        "licenza"
      ],
      [
        "(c)"
      ],
      [
        "\xA9"
      ]
    ],
    "lps_time_noun": [
      [
        "momento"
      ],
      [
        "istante"
      ],
      [
        "tempo"
      ]
    ]
  },
  "de": {
    "kb_open": [
      [
        "die",
        "Wissensbasis"
      ]
    ],
    "kb_include": [
      [
        "enth\xE4lt"
      ],
      [
        "umfasst"
      ]
    ],
    "kb_extends": [
      [
        "erweitert"
      ]
    ],
    "contract_open": [
      [
        "der",
        "Vertrag"
      ]
    ],
    "contract_states": [
      [
        "legt",
        "fest",
        "dass"
      ],
      [
        "bestimmt",
        "dass"
      ]
    ],
    "resources_include": [
      [
        "enth\xE4lt",
        "diese",
        "Ressourcen"
      ],
      [
        "umfasst",
        "diese",
        "Ressourcen"
      ]
    ],
    "facts_background_include": [
      [
        "der",
        "Faktenhintergrund",
        "enth\xE4lt",
        "diese",
        "Ressourcen"
      ],
      [
        "der",
        "Faktenhintergrund",
        "umfasst",
        "diese",
        "Ressourcen"
      ]
    ],
    "scenarios_include": [
      [
        "enth\xE4lt",
        "diese",
        "Szenarien"
      ],
      [
        "umfasst",
        "diese",
        "Szenarien"
      ]
    ],
    "scenario": [
      [
        "Sachverhalt"
      ],
      [
        "sachverhalt"
      ],
      [
        "Szenario"
      ],
      [
        "szenario"
      ]
    ],
    "query": [
      [
        "Fallfrage"
      ],
      [
        "fallfrage"
      ],
      [
        "Abfrage"
      ],
      [
        "abfrage"
      ]
    ],
    "ontology": [
      [
        "die",
        "Ontologie",
        "ist"
      ]
    ],
    "predicates": [
      [
        "die",
        "Pr\xE4dikate",
        "sind"
      ]
    ],
    "templates": [
      [
        "die",
        "Satzmuster",
        "sind"
      ],
      [
        "die",
        "Vorlagen",
        "sind"
      ]
    ],
    "fluents": [
      [
        "die",
        "Fluenten",
        "sind"
      ],
      [
        "die",
        "Zust\xE4nde",
        "sind"
      ]
    ],
    "events": [
      [
        "die",
        "Ereignisse",
        "sind"
      ]
    ],
    "actions": [
      [
        "die",
        "Handlungen",
        "sind"
      ],
      [
        "die",
        "Aktionen",
        "sind"
      ]
    ],
    "prolog_events": [
      [
        "die",
        "Prolog-Ereignisse",
        "sind"
      ],
      [
        "die",
        "prolog",
        "Ereignisse",
        "sind"
      ]
    ],
    "constants": [
      [
        "die",
        "Konstanten",
        "sind"
      ]
    ],
    "functions": [
      [
        "die",
        "Funktionen",
        "sind"
      ]
    ],
    "constant_value_of": [
      [
        "der",
        "Wert",
        "von"
      ]
    ],
    "meta_target": [
      [
        "die",
        "Zielsprache",
        "ist"
      ]
    ],
    "marker": [
      [
        "Abschnitt"
      ],
      [
        "abschnitt"
      ]
    ],
    "marker_is": [
      [
        "ist"
      ]
    ],
    "marker_applies_where": [
      [
        "gilt",
        "sofern"
      ],
      [
        "gilt",
        "wenn"
      ]
    ],
    "annexes": [
      [
        "die",
        "Anh\xE4nge",
        "zur",
        "Wissensbasis",
        "sind"
      ],
      [
        "die",
        "Anh\xE4nge",
        "zum",
        "Vertrag",
        "sind"
      ]
    ],
    "guard": [
      [
        "die",
        "Prolog-Ereignisse"
      ],
      [
        "der",
        "Faktenhintergrund"
      ],
      [
        "die",
        "Satzmuster",
        "sind"
      ],
      [
        "die",
        "Funktionen",
        "sind"
      ],
      [
        "die",
        "Ereignisse",
        "sind"
      ],
      [
        "die",
        "Handlungen",
        "sind"
      ],
      [
        "die",
        "Konstanten",
        "sind"
      ],
      [
        "die",
        "Pr\xE4dikate",
        "sind"
      ],
      [
        "die",
        "Ontologie",
        "ist"
      ],
      [
        "die",
        "Vorlagen",
        "sind"
      ],
      [
        "die",
        "Fluenten",
        "sind"
      ],
      [
        "die",
        "Zust\xE4nde",
        "sind"
      ],
      [
        "die",
        "Aktionen",
        "sind"
      ],
      [
        "die",
        "Wissensbasis"
      ],
      [
        "die",
        "Zielsprache"
      ],
      [
        "der",
        "Vertrag"
      ],
      [
        "Sachverhalt"
      ],
      [
        "sachverhalt"
      ],
      [
        "Fallfrage"
      ],
      [
        "fallfrage"
      ],
      [
        "Szenario"
      ],
      [
        "szenario"
      ],
      [
        "Abfrage"
      ],
      [
        "abfrage"
      ]
    ],
    "reserved_word": [
      [
        "Wissensbasis"
      ],
      [
        "Zielsprache"
      ],
      [
        "Satzmuster"
      ],
      [
        "Funktionen"
      ],
      [
        "Ereignisse"
      ],
      [
        "Handlungen"
      ],
      [
        "Ontologie"
      ],
      [
        "Pr\xE4dikate"
      ],
      [
        "Vorlagen"
      ],
      [
        "Fluenten"
      ],
      [
        "Zust\xE4nde"
      ],
      [
        "Aktionen"
      ],
      [
        "Vertrag"
      ]
    ],
    "expects": [
      [
        "erwartet"
      ]
    ],
    "answers": [
      [
        "die",
        "Antworten"
      ],
      [
        "Antworten"
      ]
    ],
    "and_unknowns": [
      [
        "und",
        "Unbekannte"
      ]
    ],
    "and_any_unknowns": [
      [
        "und",
        "beliebige",
        "Unbekannte"
      ]
    ],
    "rule": [
      [
        "Regel"
      ],
      [
        "regel"
      ]
    ],
    "does_not_apply": [
      [
        "findet",
        "keine",
        "Anwendung"
      ],
      [
        "gilt",
        "nicht"
      ]
    ],
    "if": [
      [
        "falls"
      ],
      [
        "Falls"
      ],
      [
        "wenn"
      ],
      [
        "Wenn"
      ]
    ],
    "only_if": [
      [
        "nur",
        "falls"
      ],
      [
        "nur",
        "wenn"
      ]
    ],
    "unless": [
      [
        "es",
        "sei",
        "denn",
        "dass"
      ],
      [
        "sofern",
        "nicht"
      ],
      [
        "soweit",
        "nicht"
      ],
      [
        "es",
        "sei",
        "denn"
      ],
      [
        "wenn",
        "nicht"
      ],
      [
        "au\xDFer",
        "wenn"
      ]
    ],
    "and_unless": [
      [
        "und",
        "es",
        "sei",
        "denn",
        "dass"
      ],
      [
        "und",
        "sofern",
        "nicht"
      ],
      [
        "und",
        "soweit",
        "nicht"
      ],
      [
        "und",
        "es",
        "sei",
        "denn"
      ],
      [
        "und",
        "wenn",
        "nicht"
      ],
      [
        "und",
        "au\xDFer",
        "wenn"
      ]
    ],
    "and": [
      [
        "und"
      ]
    ],
    "or": [
      [
        "oder"
      ]
    ],
    "either": [
      [
        "eine",
        "der",
        "folgenden",
        "Bedingungen"
      ],
      [
        "eines",
        "der",
        "folgenden"
      ],
      [
        "eine",
        "der",
        "folgenden"
      ]
    ],
    "any_of": [
      [
        "irgendeine",
        "der",
        "folgenden",
        "Bedingungen"
      ],
      [
        "irgendeines",
        "der",
        "folgenden"
      ],
      [
        "irgendeine",
        "der",
        "folgenden"
      ]
    ],
    "all_of": [
      [
        "alle",
        "folgenden",
        "Bedingungen"
      ],
      [
        "alle",
        "der",
        "folgenden"
      ],
      [
        "alle",
        "folgenden"
      ]
    ],
    "any_of_the_following": [
      [
        "einem",
        "der",
        "folgenden"
      ],
      [
        "einer",
        "der",
        "folgenden"
      ],
      [
        "eines",
        "der",
        "folgenden"
      ],
      [
        "eine",
        "der",
        "folgenden"
      ]
    ],
    "none_of_the_following": [
      [
        "keinem",
        "der",
        "folgenden"
      ],
      [
        "keiner",
        "der",
        "folgenden"
      ],
      [
        "keines",
        "der",
        "folgenden"
      ],
      [
        "keine",
        "der",
        "folgenden"
      ]
    ],
    "all_of_the_following": [
      [
        "jedem",
        "der",
        "folgenden"
      ],
      [
        "allen",
        "folgenden"
      ],
      [
        "alle",
        "folgenden"
      ]
    ],
    "any_of_list": [
      [
        "einem",
        "von"
      ],
      [
        "einer",
        "von"
      ],
      [
        "eines",
        "von"
      ]
    ],
    "none_of_list": [
      [
        "keinem",
        "von"
      ],
      [
        "keiner",
        "von"
      ],
      [
        "keines",
        "von"
      ]
    ],
    "amount_up_to": [
      [
        "h\xF6chstens"
      ],
      [
        "bis",
        "zu"
      ]
    ],
    "amount_less": [
      [
        "abz\xFCglich"
      ]
    ],
    "amount_whichever_less": [
      [
        "der",
        "niedrigere",
        "der",
        "beiden"
      ],
      [
        "der",
        "kleinere",
        "der",
        "beiden"
      ]
    ],
    "amount_whichever_greater": [
      [
        "der",
        "gr\xF6\xDFere",
        "der",
        "beiden"
      ],
      [
        "der",
        "h\xF6here",
        "der",
        "beiden"
      ]
    ],
    "amount_least_of": [
      [
        "der",
        "niedrigste",
        "der",
        "folgenden",
        "Betr\xE4ge"
      ],
      [
        "der",
        "niedrigste",
        "der",
        "folgenden"
      ]
    ],
    "amount_greatest_of": [
      [
        "der",
        "h\xF6chste",
        "der",
        "folgenden",
        "Betr\xE4ge"
      ],
      [
        "der",
        "h\xF6chste",
        "der",
        "folgenden"
      ]
    ],
    "at_least_one_of": [
      [
        "mindestens",
        "eine",
        "der",
        "folgenden",
        "Bedingungen"
      ],
      [
        "mindestens",
        "eines",
        "der",
        "folgenden"
      ],
      [
        "mindestens",
        "eine",
        "der",
        "folgenden"
      ]
    ],
    "one": [
      [
        "eines"
      ],
      [
        "einer"
      ],
      [
        "eine"
      ],
      [
        "ein"
      ]
    ],
    "of": [
      [
        "von"
      ]
    ],
    "all": [
      [
        "alle"
      ]
    ],
    "not_the_case": [
      [
        "es",
        "ist",
        "nicht",
        "der",
        "Fall",
        "dass"
      ],
      [
        "ist",
        "es",
        "nicht",
        "der",
        "Fall",
        "dass"
      ],
      [
        "es",
        "nicht",
        "der",
        "Fall",
        "ist",
        "dass"
      ],
      [
        "es",
        "trifft",
        "nicht",
        "zu",
        "dass"
      ],
      [
        "trifft",
        "es",
        "nicht",
        "zu",
        "dass"
      ],
      [
        "es",
        "gilt",
        "nicht",
        "mehr",
        "dass"
      ],
      [
        "es",
        "nicht",
        "zutrifft",
        "dass"
      ],
      [
        "gilt",
        "nicht",
        "mehr",
        "dass"
      ],
      [
        "nicht",
        "der",
        "Fall",
        "dass"
      ],
      [
        "es",
        "gilt",
        "nicht",
        "dass"
      ],
      [
        "gilt",
        "nicht",
        "dass"
      ],
      [
        "nicht",
        "gilt",
        "dass"
      ]
    ],
    "forall": [
      [
        "in",
        "allen",
        "F\xE4llen",
        "in",
        "denen"
      ],
      [
        "f\xFCr",
        "alle",
        "F\xE4lle",
        "in",
        "denen"
      ],
      [
        "immer",
        "wenn"
      ]
    ],
    "it_the_case": [
      [
        "ist",
        "es",
        "der",
        "Fall",
        "dass"
      ],
      [
        "es",
        "ist",
        "der",
        "Fall",
        "dass"
      ],
      [
        "es",
        "der",
        "Fall",
        "ist",
        "dass"
      ],
      [
        "gilt",
        "dass"
      ]
    ],
    "for_case": [
      [
        "f\xFCr",
        "den",
        "Fall"
      ]
    ],
    "it_is_true_that": [
      [
        "es",
        "trifft",
        "zu",
        "dass"
      ],
      [
        "es",
        "ist",
        "wahr",
        "dass"
      ]
    ],
    "it_is": [
      [
        "es",
        "ist"
      ]
    ],
    "whether": [
      [
        "ob"
      ]
    ],
    "known_as": [
      [
        "bekannt",
        "als"
      ]
    ],
    "by_default": [
      [
        "als",
        "Standardwert"
      ],
      [
        "standardm\xE4\xDFig"
      ]
    ],
    "defines_global": [
      [
        "definiert",
        "global"
      ]
    ],
    "opposite": [
      [
        "Gegenteil"
      ]
    ],
    "synonym": [
      [
        "Synonym"
      ]
    ],
    "prepositional": [
      [
        "zusammengesetzt"
      ],
      [
        "pr\xE4positional"
      ]
    ],
    "unknown": [
      [
        "angenommen"
      ],
      [
        "unbekannt"
      ],
      [
        "annehmbar"
      ]
    ],
    "undefined": [
      [
        "Szenarioelement"
      ],
      [
        "undefiniert"
      ]
    ],
    "article": [
      [
        "irgendeine"
      ],
      [
        "irgendein"
      ],
      [
        "dieser"
      ],
      [
        "dieses"
      ],
      [
        "diesem"
      ],
      [
        "diesen"
      ],
      [
        "einige"
      ],
      [
        "einen"
      ],
      [
        "einem"
      ],
      [
        "einer"
      ],
      [
        "eines"
      ],
      [
        "diese"
      ],
      [
        "eine"
      ],
      [
        "ein"
      ],
      [
        "der"
      ],
      [
        "die"
      ],
      [
        "das"
      ],
      [
        "den"
      ],
      [
        "dem"
      ],
      [
        "des"
      ]
    ],
    "ignorable": [
      [
        "gewesen"
      ],
      [
        "hatten"
      ],
      [
        "worden"
      ],
      [
        "einen"
      ],
      [
        "einem"
      ],
      [
        "einer"
      ],
      [
        "eines"
      ],
      [
        "waren"
      ],
      [
        "haben"
      ],
      [
        "hatte"
      ],
      [
        "eine"
      ],
      [
        "sind"
      ],
      [
        "ein"
      ],
      [
        "der"
      ],
      [
        "die"
      ],
      [
        "das"
      ],
      [
        "den"
      ],
      [
        "dem"
      ],
      [
        "des"
      ],
      [
        "war"
      ],
      [
        "hat"
      ]
    ],
    "reserved": [
      [
        "sofern"
      ],
      [
        "soweit"
      ],
      [
        "falls"
      ],
      [
        "sagt"
      ],
      [
        "dass"
      ],
      [
        "wenn"
      ],
      [
        "oder"
      ],
      [
        "und"
      ]
    ],
    "qualifier": [
      [
        "urspr\xFCnglicher"
      ],
      [
        "urspr\xFCngliches"
      ],
      [
        "urspr\xFCnglichen"
      ],
      [
        "urspr\xFCnglichem"
      ],
      [
        "urspr\xFCngliche"
      ],
      [
        "vorheriger"
      ],
      [
        "vorheriges"
      ],
      [
        "vorherigen"
      ],
      [
        "vorherigem"
      ],
      [
        "vorherige"
      ],
      [
        "aktueller"
      ],
      [
        "aktuelles"
      ],
      [
        "aktuellen"
      ],
      [
        "aktuellem"
      ],
      [
        "gegebener"
      ],
      [
        "gegebenes"
      ],
      [
        "gegebenen"
      ],
      [
        "gegebenem"
      ],
      [
        "sechster"
      ],
      [
        "sechstes"
      ],
      [
        "sechsten"
      ],
      [
        "sechstem"
      ],
      [
        "weiterer"
      ],
      [
        "weiteres"
      ],
      [
        "weiteren"
      ],
      [
        "weiterem"
      ],
      [
        "n\xE4chster"
      ],
      [
        "n\xE4chstes"
      ],
      [
        "n\xE4chsten"
      ],
      [
        "n\xE4chstem"
      ],
      [
        "aktuelle"
      ],
      [
        "gleicher"
      ],
      [
        "gleiches"
      ],
      [
        "gleichen"
      ],
      [
        "gleichem"
      ],
      [
        "einziger"
      ],
      [
        "einziges"
      ],
      [
        "einzigen"
      ],
      [
        "einzigem"
      ],
      [
        "gegebene"
      ],
      [
        "zweiter"
      ],
      [
        "zweites"
      ],
      [
        "zweiten"
      ],
      [
        "zweitem"
      ],
      [
        "dritter"
      ],
      [
        "drittes"
      ],
      [
        "dritten"
      ],
      [
        "drittem"
      ],
      [
        "vierter"
      ],
      [
        "viertes"
      ],
      [
        "vierten"
      ],
      [
        "viertem"
      ],
      [
        "f\xFCnfter"
      ],
      [
        "f\xFCnftes"
      ],
      [
        "f\xFCnften"
      ],
      [
        "f\xFCnftem"
      ],
      [
        "sechste"
      ],
      [
        "siebter"
      ],
      [
        "siebtes"
      ],
      [
        "siebten"
      ],
      [
        "siebtem"
      ],
      [
        "neunter"
      ],
      [
        "neuntes"
      ],
      [
        "neunten"
      ],
      [
        "neuntem"
      ],
      [
        "zehnter"
      ],
      [
        "zehntes"
      ],
      [
        "zehnten"
      ],
      [
        "zehntem"
      ],
      [
        "anderer"
      ],
      [
        "anderes"
      ],
      [
        "anderen"
      ],
      [
        "anderem"
      ],
      [
        "weitere"
      ],
      [
        "n\xE4chste"
      ],
      [
        "letzter"
      ],
      [
        "letztes"
      ],
      [
        "letzten"
      ],
      [
        "letztem"
      ],
      [
        "gleiche"
      ],
      [
        "einzige"
      ],
      [
        "erster"
      ],
      [
        "erstes"
      ],
      [
        "ersten"
      ],
      [
        "erstem"
      ],
      [
        "zweite"
      ],
      [
        "dritte"
      ],
      [
        "vierte"
      ],
      [
        "f\xFCnfte"
      ],
      [
        "siebte"
      ],
      [
        "achter"
      ],
      [
        "achtes"
      ],
      [
        "achten"
      ],
      [
        "achtem"
      ],
      [
        "neunte"
      ],
      [
        "zehnte"
      ],
      [
        "andere"
      ],
      [
        "letzte"
      ],
      [
        "selber"
      ],
      [
        "selbes"
      ],
      [
        "selben"
      ],
      [
        "selbem"
      ],
      [
        "erste"
      ],
      [
        "achte"
      ],
      [
        "neuer"
      ],
      [
        "neues"
      ],
      [
        "neuen"
      ],
      [
        "neuem"
      ],
      [
        "selbe"
      ],
      [
        "neue"
      ]
    ],
    "copula": [
      [
        "waren"
      ],
      [
        "sind"
      ],
      [
        "ist"
      ],
      [
        "war"
      ]
    ],
    "definite_article": [
      [
        "dieser"
      ],
      [
        "dieses"
      ],
      [
        "diesem"
      ],
      [
        "diesen"
      ],
      [
        "diese"
      ],
      [
        "der"
      ],
      [
        "die"
      ],
      [
        "das"
      ],
      [
        "den"
      ],
      [
        "dem"
      ],
      [
        "des"
      ]
    ],
    "determiner_definite": [
      [
        "dieser"
      ],
      [
        "dieses"
      ],
      [
        "diesen"
      ],
      [
        "diesem"
      ],
      [
        "diese"
      ]
    ],
    "each": [
      [
        "jeder"
      ],
      [
        "jedes"
      ],
      [
        "jeden"
      ],
      [
        "jedem"
      ],
      [
        "jede"
      ]
    ],
    "wh_var": [
      [
        "was",
        "f\xFCr",
        "eine"
      ],
      [
        "was",
        "f\xFCr",
        "ein"
      ],
      [
        "welcher"
      ],
      [
        "welches"
      ],
      [
        "welchen"
      ],
      [
        "welchem"
      ],
      [
        "welche"
      ]
    ],
    "who": [
      [
        "wer"
      ]
    ],
    "what": [
      [
        "was"
      ]
    ],
    "when": [
      [
        "wann"
      ]
    ],
    "where": [
      [
        "wo"
      ]
    ],
    "which": [
      [
        "welcher"
      ],
      [
        "welches"
      ],
      [
        "welchen"
      ],
      [
        "welchem"
      ],
      [
        "welche"
      ]
    ],
    "meta_marker": [
      [
        "dass"
      ],
      [
        "sagt"
      ]
    ],
    "that": [
      [
        "dass"
      ]
    ],
    "is_a": [
      [
        "ist",
        "eine"
      ],
      [
        "ist",
        "ein"
      ],
      [
        "ist",
        "von"
      ]
    ],
    "sum": [
      [
        "Summe"
      ]
    ],
    "count": [
      [
        "Anzahl"
      ]
    ],
    "average": [
      [
        "Durchschnitt"
      ],
      [
        "Mittelwert"
      ]
    ],
    "min": [
      [
        "Minimum"
      ],
      [
        "Min"
      ]
    ],
    "max": [
      [
        "Maximum"
      ],
      [
        "Max"
      ]
    ],
    "list": [
      [
        "Liste"
      ]
    ],
    "is_the": [
      [
        "ist",
        "die"
      ],
      [
        "ist",
        "der"
      ],
      [
        "ist",
        "das"
      ]
    ],
    "of_each": [
      [
        "von",
        "jedem"
      ],
      [
        "von",
        "jeder"
      ]
    ],
    "such_that": [
      [
        "f\xFCr",
        "die",
        "gilt",
        "dass"
      ],
      [
        "f\xFCr",
        "den",
        "gilt",
        "dass"
      ],
      [
        "f\xFCr",
        "das",
        "gilt",
        "dass"
      ],
      [
        "so",
        "dass"
      ],
      [
        "sodass"
      ]
    ],
    "assuming": [
      [
        "unter",
        "der",
        "Annahme",
        "dass"
      ],
      [
        "unter",
        "der",
        "Annahme"
      ],
      [
        "angenommen"
      ]
    ],
    "assuming_and": [
      [
        "und"
      ]
    ],
    "article_narrow": [
      [
        "einen"
      ],
      [
        "einem"
      ],
      [
        "einer"
      ],
      [
        "eines"
      ],
      [
        "eine"
      ],
      [
        "ein"
      ],
      [
        "der"
      ],
      [
        "die"
      ],
      [
        "das"
      ],
      [
        "den"
      ],
      [
        "dem"
      ],
      [
        "des"
      ]
    ],
    "connective_heuristic": [
      [
        "innerhalb"
      ],
      [
        "zwischen"
      ],
      [
        "einen"
      ],
      [
        "einem"
      ],
      [
        "einer"
      ],
      [
        "eines"
      ],
      [
        "waren"
      ],
      [
        "unter"
      ],
      [
        "durch"
      ],
      [
        "gegen"
      ],
      [
        "eine"
      ],
      [
        "oder"
      ],
      [
        "sind"
      ],
      [
        "dass"
      ],
      [
        "\xFCber"
      ],
      [
        "nach"
      ],
      [
        "seit"
      ],
      [
        "ohne"
      ],
      [
        "ein"
      ],
      [
        "der"
      ],
      [
        "die"
      ],
      [
        "das"
      ],
      [
        "den"
      ],
      [
        "dem"
      ],
      [
        "des"
      ],
      [
        "auf"
      ],
      [
        "von"
      ],
      [
        "aus"
      ],
      [
        "bei"
      ],
      [
        "f\xFCr"
      ],
      [
        "mit"
      ],
      [
        "und"
      ],
      [
        "ist"
      ],
      [
        "war"
      ],
      [
        "als"
      ],
      [
        "wie"
      ],
      [
        "vor"
      ],
      [
        "in"
      ],
      [
        "an"
      ],
      [
        "zu"
      ],
      [
        "um"
      ]
    ],
    "value_kind": [
      [
        "Prozentsatz"
      ],
      [
        "Zeitpunkt"
      ],
      [
        "Betrag"
      ],
      [
        "Anzahl"
      ],
      [
        "Datum"
      ],
      [
        "Summe"
      ],
      [
        "Zahl"
      ],
      [
        "Zeit"
      ],
      [
        "Jahr"
      ]
    ],
    "money_type": [
      [
        "Einkommen"
      ],
      [
        "Zahlung"
      ],
      [
        "Betrag"
      ],
      [
        "Geb\xFChr"
      ],
      [
        "Kosten"
      ],
      [
        "Zulage"
      ],
      [
        "Gehalt"
      ],
      [
        "Steuer"
      ],
      [
        "Pr\xE4mie"
      ],
      [
        "Dollar"
      ],
      [
        "Summe"
      ],
      [
        "Preis"
      ],
      [
        "Abzug"
      ],
      [
        "Pfund"
      ],
      [
        "Geld"
      ],
      [
        "Lohn"
      ],
      [
        "Euro"
      ]
    ],
    "amount_kind": [
      [
        "Entsch\xE4digung"
      ],
      [
        "H\xF6chstbetrag"
      ],
      [
        "Selbstbehalt"
      ],
      [
        "Leistung"
      ],
      [
        "Reserve"
      ],
      [
        "Verlust"
      ],
      [
        "Grenze"
      ],
      [
        "Saldo"
      ],
      [
        "Summe"
      ],
      [
        "Wert"
      ],
      [
        "Satz"
      ]
    ],
    "image": [
      [
        "Bild"
      ]
    ],
    "lps_when": [
      [
        "wann",
        "immer"
      ],
      [
        "sobald"
      ],
      [
        "Sobald"
      ]
    ],
    "lps_then": [
      [
        "dann"
      ],
      [
        "so"
      ]
    ],
    "lps_if": [
      [
        "falls"
      ],
      [
        "Falls"
      ],
      [
        "wenn"
      ],
      [
        "Wenn"
      ]
    ],
    "lps_initially": [
      [
        "zu",
        "Beginn"
      ],
      [
        "Zu",
        "Beginn"
      ],
      [
        "anfangs"
      ],
      [
        "Anfangs"
      ]
    ],
    "lps_must_not": [
      [
        "es",
        "darf",
        "nicht",
        "wahr",
        "sein",
        "dass"
      ],
      [
        "Es",
        "darf",
        "nicht",
        "wahr",
        "sein",
        "dass"
      ],
      [
        "es",
        "darf",
        "nicht",
        "sein",
        "dass"
      ],
      [
        "Es",
        "darf",
        "nicht",
        "sein",
        "dass"
      ],
      [
        "es",
        "ist",
        "unzul\xE4ssig",
        "dass"
      ],
      [
        "Es",
        "ist",
        "unzul\xE4ssig",
        "dass"
      ]
    ],
    "lps_goal": [
      [
        "das",
        "Ziel",
        "ist",
        "dass"
      ]
    ],
    "lps_initiate": [
      [
        "einleiten"
      ],
      [
        "beginnen"
      ]
    ],
    "lps_terminate": [
      [
        "beenden"
      ]
    ],
    "lps_that_is": [
      [
        "das",
        "ist"
      ]
    ],
    "lps_becomes": [
      [
        "wird",
        "zu"
      ]
    ],
    "lps_at": [
      [
        "zu"
      ]
    ],
    "lps_from": [
      [
        "von"
      ],
      [
        "ab"
      ]
    ],
    "lps_to": [
      [
        "bis",
        "zu"
      ],
      [
        "bis"
      ]
    ],
    "lps_max_time": [
      [
        "die",
        "maximale",
        "Zeit",
        "ist"
      ]
    ],
    "lps_max_real_time": [
      [
        "die",
        "maximale",
        "Echtzeit",
        "ist"
      ]
    ],
    "lps_min_cycle_time": [
      [
        "die",
        "minimale",
        "Zykluszeit",
        "ist"
      ]
    ],
    "lps_this_law_replaces": [
      [
        "diese",
        "Kausalregel",
        "ersetzt",
        "die",
        "Kausalregel"
      ],
      [
        "diese",
        "Kausalregel",
        "ersetzt",
        "Kausalregel"
      ],
      [
        "dieses",
        "Gesetz",
        "ersetzt",
        "das",
        "Gesetz"
      ],
      [
        "dieses",
        "Gesetz",
        "ersetzt",
        "Gesetz"
      ]
    ],
    "lps_this_constraint_replaces": [
      [
        "diese",
        "Integrit\xE4tsbedingung",
        "ersetzt",
        "die",
        "Integrit\xE4tsbedingung"
      ],
      [
        "diese",
        "Integrit\xE4tsbedingung",
        "ersetzt",
        "Integrit\xE4tsbedingung"
      ],
      [
        "diese",
        "Einschr\xE4nkung",
        "ersetzt",
        "die",
        "Einschr\xE4nkung"
      ],
      [
        "diese",
        "Einschr\xE4nkung",
        "ersetzt",
        "Einschr\xE4nkung"
      ]
    ],
    "lps_of": [
      [
        "von"
      ]
    ],
    "provenance_required": [
      [
        "die",
        "Tatsachen",
        "des",
        "Sachverhalts",
        "erfordern",
        "eine",
        "Quellenangabe"
      ],
      [
        "die",
        "Fakten",
        "des",
        "Szenarios",
        "erfordern",
        "eine",
        "Quellenangabe"
      ],
      [
        "die",
        "Fakten",
        "des",
        "Szenarios",
        "erfordern",
        "eine",
        "Herkunft"
      ],
      [
        "Szenariofakten",
        "erfordern",
        "eine",
        "Herkunft"
      ]
    ],
    "memorable": [
      [
        "zwischengespeichert"
      ],
      [
        "gemerkt"
      ]
    ],
    "chain_of": [
      [
        "Kette",
        "von"
      ]
    ],
    "one_value": [
      [
        "mit",
        "genau",
        "einem",
        "Wert"
      ],
      [
        "eindeutig"
      ],
      [
        "ein",
        "Wert"
      ]
    ],
    "judged": [
      [
        "unbestimmter",
        "Rechtsbegriff"
      ],
      [
        "wertungsbed\xFCrftig"
      ],
      [
        "beurteilt"
      ]
    ],
    "according_to": [
      [
        "gem\xE4\xDF"
      ],
      [
        "laut"
      ]
    ],
    "as_stated_in": [
      [
        "wie",
        "festgestellt",
        "in"
      ],
      [
        "wie",
        "angegeben",
        "in"
      ]
    ],
    "at_locator": [
      [
        "unter"
      ],
      [
        "bei"
      ]
    ],
    "because": [
      [
        "weil"
      ],
      [
        "denn"
      ],
      [
        "da"
      ]
    ],
    "with_provenance": [
      [
        "mit",
        "Quellenangabe"
      ],
      [
        "mit",
        "Herkunft"
      ]
    ],
    "confer": [
      [
        "vergleiche"
      ],
      [
        "siehe"
      ]
    ],
    "otherwise": [
      [
        "andernfalls"
      ],
      [
        "sonst"
      ]
    ],
    "table_open": [
      [
        "die",
        "Tabelle"
      ]
    ],
    "table_word": [
      [
        "Tabelle"
      ]
    ],
    "table_loaded_from": [
      [
        "geladen",
        "aus"
      ],
      [
        "geladen",
        "von"
      ]
    ],
    "table_with": [
      [
        "mit"
      ]
    ],
    "first_match": [
      [
        "erstem",
        "Treffer"
      ],
      [
        "erster",
        "Treffer"
      ]
    ],
    "all_matches": [
      [
        "allen",
        "Treffern"
      ],
      [
        "alle",
        "Treffer"
      ]
    ],
    "unique_match": [
      [
        "eindeutigem",
        "Treffer"
      ],
      [
        "eindeutiger",
        "Treffer"
      ]
    ],
    "table_any": [
      [
        "beliebiger"
      ],
      [
        "beliebiges"
      ],
      [
        "beliebige"
      ],
      [
        "beliebig"
      ]
    ],
    "section_applicability": [
      [
        "Anwendungsbereich"
      ],
      [
        "Anwendbarkeit"
      ]
    ],
    "section_question": [
      [
        "Frage"
      ]
    ],
    "section_remedy": [
      [
        "Rechtsbehelf"
      ],
      [
        "Rechtsfolge"
      ]
    ],
    "services_include": [
      [
        "enth\xE4lt",
        "diese",
        "Dienste"
      ],
      [
        "umfasst",
        "diese",
        "Dienste"
      ]
    ],
    "service_at": [
      [
        "unter"
      ],
      [
        "bei"
      ]
    ],
    "service_as": [
      [
        "als",
        "eine"
      ],
      [
        "als",
        "ein"
      ],
      [
        "als"
      ]
    ],
    "via_service": [
      [
        "\xFCber",
        "den",
        "Dienst"
      ],
      [
        "\xFCber",
        "Dienst"
      ]
    ],
    "kind_semantic_matcher": [
      [
        "semantischer",
        "Abgleich"
      ]
    ],
    "flip_query": [
      [
        "welche",
        "minimalen",
        "\xC4nderungen",
        "des",
        "Szenarios",
        "bewirken",
        "dass"
      ],
      [
        "welche",
        "minimale",
        "\xC4nderung",
        "des",
        "Szenarios",
        "bewirkt",
        "dass"
      ]
    ],
    "cases_query": [
      [
        "welche",
        "F\xE4lle",
        "bewirken",
        "dass"
      ],
      [
        "welcher",
        "Fall",
        "bewirkt",
        "dass"
      ]
    ],
    "case_exists_query": [
      [
        "kann",
        "es",
        "der",
        "Fall",
        "sein",
        "dass"
      ],
      [
        "gibt",
        "es",
        "einen",
        "Fall",
        "in",
        "dem"
      ]
    ],
    "changes": [
      [
        "die",
        "\xC4nderungen"
      ],
      [
        "\xC4nderungen"
      ]
    ],
    "view_open": [
      [
        "die",
        "Ansicht"
      ]
    ],
    "view_title": [
      [
        "der",
        "Titel",
        "ist"
      ]
    ],
    "view_case_scenario": [
      [
        "der",
        "Fall",
        "ist",
        "ein",
        "Szenario"
      ]
    ],
    "view_with_documents": [
      [
        "mit",
        "den",
        "Dokumenten",
        "in",
        "denen",
        "es",
        "angegeben",
        "ist"
      ],
      [
        "mit",
        "dem",
        "Dokument",
        "in",
        "dem",
        "es",
        "angegeben",
        "ist"
      ]
    ],
    "view_case_about": [
      [
        "der",
        "Fall",
        "betrifft"
      ]
    ],
    "view_facts_about": [
      [
        "die",
        "Tatsachen",
        "\xFCber"
      ],
      [
        "die",
        "Fakten",
        "\xFCber"
      ]
    ],
    "view_are": [
      [
        "sind"
      ]
    ],
    "view_judgments": [
      [
        "die",
        "Beurteilungen",
        "sind"
      ],
      [
        "die",
        "Wertungen",
        "sind"
      ]
    ],
    "view_other_facts": [
      [
        "die",
        "anderen",
        "Fakten",
        "k\xF6nnen",
        "hinzugef\xFCgt",
        "werden"
      ]
    ],
    "view_no_other_facts": [
      [
        "die",
        "anderen",
        "Fakten",
        "k\xF6nnen",
        "nicht",
        "hinzugef\xFCgt",
        "werden"
      ]
    ],
    "view_sources": [
      [
        "jeder",
        "Fakt",
        "zeigt",
        "wer",
        "ihn",
        "angibt"
      ]
    ],
    "view_one_at_a_time": [
      [
        "die",
        "Fakten",
        "werden",
        "einzeln",
        "abgefragt"
      ]
    ],
    "view_question_for": [
      [
        "die",
        "Frage",
        "f\xFCr"
      ]
    ],
    "view_result_query": [
      [
        "das",
        "Ergebnis",
        "ist",
        "die",
        "Antwort",
        "auf",
        "die",
        "Abfrage"
      ]
    ],
    "view_headed_by": [
      [
        "\xFCberschrieben",
        "mit"
      ]
    ],
    "view_in": [
      [
        "in"
      ]
    ],
    "view_result_whether": [
      [
        "das",
        "Ergebnis",
        "ist",
        "ob"
      ]
    ],
    "view_result_reads": [
      [
        "das",
        "Ergebnis",
        "lautet"
      ]
    ],
    "view_when_holds": [
      [
        "wenn",
        "es",
        "zutrifft"
      ]
    ],
    "view_when_not": [
      [
        "wenn",
        "es",
        "nicht",
        "zutrifft"
      ]
    ],
    "view_citations": [
      [
        "das",
        "Ergebnis",
        "zeigt",
        "seine",
        "Fundstellen"
      ],
      [
        "das",
        "Ergebnis",
        "zeigt",
        "seine",
        "Zitate"
      ]
    ],
    "view_reasons": [
      [
        "das",
        "Ergebnis",
        "zeigt",
        "seine",
        "Gr\xFCnde"
      ]
    ],
    "view_stage": [
      [
        "das",
        "Ergebnis",
        "zeigt",
        "die",
        "Stufe",
        "die",
        "es",
        "erreicht"
      ]
    ],
    "view_missing": [
      [
        "das",
        "Ergebnis",
        "fragt",
        "was",
        "fehlt"
      ]
    ],
    "view_flipped": [
      [
        "das",
        "Ergebnis",
        "kann",
        "umgekehrt",
        "werden"
      ]
    ],
    "view_as": [
      [
        "als"
      ]
    ],
    "view_compare": [
      [
        "das",
        "Ergebnis",
        "wird",
        "verglichen",
        "mit",
        "Szenario"
      ]
    ],
    "view_answers_to": [
      [
        "die",
        "Antworten",
        "auf"
      ]
    ],
    "view_listed_as": [
      [
        "werden",
        "aufgelistet",
        "als"
      ]
    ],
    "view_flagged": [
      [
        "der",
        "Fall",
        "wird",
        "markiert",
        "als"
      ]
    ],
    "view_flag_when": [
      [
        "wenn"
      ]
    ],
    "view_flag_when_query": [
      [
        "wenn",
        "die",
        "Abfrage"
      ]
    ],
    "view_has_answer": [
      [
        "eine",
        "Antwort",
        "hat"
      ]
    ],
    "view_numbers_shown": [
      [
        "die",
        "Zahlen",
        "werden",
        "angezeigt",
        "mit"
      ]
    ],
    "view_decimals": [
      [
        "Dezimalstellen"
      ]
    ],
    "view_documents": [
      [
        "die",
        "Dokumente",
        "des",
        "Falls",
        "werden",
        "neben",
        "den",
        "Fakten",
        "angezeigt"
      ],
      [
        "das",
        "Dokument",
        "des",
        "Falls",
        "wird",
        "neben",
        "den",
        "Fakten",
        "angezeigt"
      ]
    ],
    "view_cases": [
      [
        "die",
        "F\xE4lle",
        "werden",
        "mit",
        "ihren",
        "Ergebnissen",
        "aufgelistet"
      ]
    ],
    "view_draft": [
      [
        "der",
        "Entwurf",
        "lautet"
      ]
    ],
    "view_flip_keeps": [
      [
        "die",
        "Umkehrung",
        "beh\xE4lt"
      ]
    ],
    "view_section": [
      [
        "der",
        "Abschnitt"
      ]
    ],
    "view_reads": [
      [
        "lautet"
      ]
    ],
    "cells_open": [
      [
        "die",
        "Zellen",
        "des",
        "Dienstes"
      ]
    ],
    "cells_are": [
      [
        "sind"
      ]
    ],
    "cells_sheet": [
      [
        "das",
        "Blatt",
        "ist"
      ]
    ],
    "cells_cell": [
      [
        "die",
        "Zelle"
      ]
    ],
    "notice_start": [
      [
        "rechtlicher",
        "Hinweis"
      ],
      [
        "Haftungsausschluss"
      ],
      [
        "lizenziert",
        "unter"
      ],
      [
        "Urheberrecht"
      ],
      [
        "copyright"
      ],
      [
        "Lizenz"
      ],
      [
        "(c)"
      ],
      [
        "\xA9"
      ]
    ],
    "lps_time_noun": [
      [
        "Zeitpunkt"
      ],
      [
        "Moment"
      ],
      [
        "Zeit"
      ]
    ],
    "negation_word": [
      [
        "niemals"
      ],
      [
        "niemand"
      ],
      [
        "keinen"
      ],
      [
        "keinem"
      ],
      [
        "keiner"
      ],
      [
        "keines"
      ],
      [
        "nicht"
      ],
      [
        "keine"
      ],
      [
        "weder"
      ],
      [
        "kein"
      ],
      [
        "nie"
      ]
    ],
    "genitive_article": [
      [
        "eines"
      ],
      [
        "einer"
      ],
      [
        "des"
      ]
    ],
    "lps_if_as_when": [
      [
        "falls"
      ],
      [
        "wenn"
      ]
    ]
  }
};

// src/i18n.ts
function kwTable(lang) {
  return keywords[lang] ?? keywords["en"];
}
var AUTO_SELECTOR = [
  "button",
  "label",
  "option",
  "h1",
  "h2",
  "h3",
  "h4",
  "th",
  "summary",
  "legend",
  ".dropdown-item",
  ".menu-item",
  "[data-i18n]"
].join(",");

// src/le-language.ts
var leLanguageConfiguration = {
  comments: {
    lineComment: "%",
    blockComment: ["/*", "*/"]
  },
  brackets: [
    ["[", "]"],
    ["(", ")"],
    ["{", "}"]
  ],
  autoClosingPairs: [
    { open: "[", close: "]" },
    { open: "(", close: ")" },
    { open: "{", close: "}" },
    { open: '"', close: '"' },
    { open: "'", close: "'" },
    { open: "*", close: "*" }
  ],
  surroundingPairs: [
    { open: "[", close: "]" },
    { open: "(", close: ")" },
    { open: "{", close: "}" },
    { open: '"', close: '"' },
    { open: "'", close: "'" },
    { open: "*", close: "*" }
  ]
};
function esc(w) {
  return w.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}
function phraseRe(words2) {
  return words2.map(esc).join("[ \\t]+");
}
function alt(table, keys) {
  const phrases = [];
  for (const key of keys) {
    for (const syn of table[key] ?? [])
      phrases.push(syn);
  }
  phrases.sort((a, b) => b.join(" ").length - a.join(" ").length);
  return phrases.map(phraseRe).join("|");
}
function words(table, keys) {
  const ws = /* @__PURE__ */ new Set();
  for (const key of keys) {
    for (const syn of table[key] ?? []) {
      if (syn.length === 1)
        ws.add(syn[0]);
    }
  }
  return [...ws].sort((a, b) => b.length - a.length).map(esc).join("|");
}
function buildLeMonarchTokens(lang) {
  const T = kwTable(lang);
  const W = "[A-Za-z\xC0-\xD6\xD8-\xF6\xF8-\xFF0-9_]";
  const b = (re) => `(?<!${W})(?:${re})(?!${W})`;
  const headers = alt(T, ["kb_open", "scenario", "query", "ontology", "meta_target", "constants"]);
  const contractHeader = alt(T, ["contract_open"]) && `^[ \\t]*(?:${alt(T, ["contract_open"])})(?=[ \\t].*?(?:${alt(T, ["contract_states", "resources_include", "scenarios_include"])})[ \\t]*:)`;
  const aggregates = `(?:${alt(T, ["sum", "count", "average", "min", "max"])})(?=[ \\t]+(?:${alt(T, ["of_each"])})(?!${W}))`;
  const templateHeaders = alt(T, ["predicates", "templates", "functions", "fluents", "events", "actions", "prolog_events"]);
  const structural = alt(T, [
    "resources_include",
    "scenarios_include",
    "facts_background_include",
    "kb_include",
    "if",
    "only_if",
    "either",
    "any_of",
    "all_of",
    "at_least_one_of",
    "unless",
    "and_unless",
    "forall",
    "it_the_case",
    "not_the_case",
    "such_that",
    "marker",
    // LPS (lps2's docs/user/reference/le-for-lps.md §3): the sentence forms a document with
    // "the target language is: lps." adds. Highlighting them in a plain-LE
    // document is harmless -- they read as ordinary template instances --
    // which is the argument for one .le extension rather than two.
    "lps_when",
    "lps_then",
    "lps_if",
    "lps_initially",
    "lps_must_not",
    "lps_goal",
    "lps_initiate",
    "lps_terminate",
    "lps_becomes",
    "lps_max_time",
    "lps_max_real_time",
    "lps_min_cycle_time",
    // MiggratingFromOtherSystems Phase 1e: a knowledge base built on
    // others, and a law of the child that replaces one of a base's.
    "kb_extends",
    "lps_this_law_replaces",
    "lps_this_constraint_replaces",
    // Regulatory-decision constructs (docs/user/reference/language.md §17): provenance
    // trailers, otherwise cascades, decision tables, services, flip queries.
    "provenance_required",
    "according_to",
    "as_stated_in",
    "because",
    "otherwise",
    "table_open",
    "table_loaded_from",
    "first_match",
    "all_matches",
    "unique_match",
    "services_include",
    "flip_query",
    "cases_query",
    "case_exists_query"
  ]);
  const expects = alt(T, ["expects"]) && `(?:${alt(T, ["expects"])})[ \\t]+(?:${alt(T, ["answers", "changes"])})`;
  const andOr = words(T, ["and", "or"]);
  const articles = words(T, ["article", "each", "wh_var"]);
  const qualifiers = words(T, ["qualifier"]);
  const copulas = words(T, ["copula", "ignorable", "meta_marker", "that"]);
  const preps = words(T, ["connective_heuristic", "of"]);
  const additions = alt(T, ["opposite", "synonym", "prepositional", "unknown", "undefined", "known_as", "judged", "memorable", "via_service", "by_default"]);
  return {
    tokenizer: {
      root: [
        // Section headers
        [new RegExp(`(?:${templateHeaders}):`), { token: "keyword.header", next: "@templates" }],
        [new RegExp(b(headers)), "keyword.header"],
        ...contractHeader ? [[new RegExp(contractHeader), "keyword.header"]] : [],
        // Structural keywords
        [new RegExp(b(structural)), "keyword"],
        [new RegExp(b(aggregates)), "keyword"],
        [new RegExp(`^\\s*(?:${andOr})(?!${W})`), "keyword"],
        [new RegExp(b(expects)), "keyword.expects"],
        // Template words (copula followed by article/preposition) —
        // prevents "is a parent" matching the variable rule
        [new RegExp(`${b(copulas)}[ \\t]+${b(preps)}`), "templateWord"],
        // Variables (article/each/which + optional qualifier + word)
        [new RegExp(`${b(articles)}[ \\t]+(?:(?:${qualifiers})[ \\t]+)?(${W}+)(?!${W})`), "variable"],
        // Standalone template words
        [new RegExp(b(copulas)), "templateWord"],
        [new RegExp(b(preps)), "templateWord"],
        // Standalone IDs / Variables (Capitalized)
        [/\b[A-Z][A-Z0-9_]*\b/, "variable"],
        // Variables in *...*
        [/\*[^*]+\*/, "variable"],
        // Catch-all for words (may include a single apostrophe)
        [new RegExp(`${W}+(?:'${W}*)?`), "text"],
        // Strings
        [/"([^"\\]|\\.)*$/, "string.invalid"],
        [/'([^'\\]|\\.)*$/, "string.invalid"],
        [/"/, { token: "string.quote", bracket: "@open", next: "@string_double" }],
        [/'/, { token: "string.quote", bracket: "@open", next: "@string_single" }],
        // Dates before numbers
        [/\d{4}-\d{2}-\d{2}/, "number.date"],
        // Numbers (both . and , accepted as decimal separator visually)
        [/\d+([.,]\d+)?/, "number"],
        // Comments (a TODO comment — what a translator left to do — stands out)
        [/%\s*TODO\b.*$/, "comment.todo"],
        [/%.*$/, "comment"],
        [/\/\*/, "comment", "@comment"],
        // Punctuation
        [/[{}()\[\]]/, "@brackets"],
        [/[<>!=]=?/, "operator"],
        [/[.,:]/, "delimiter"]
      ],
      templates: [
        [new RegExp(b(additions)), "keyword.addition"],
        [new RegExp(b(headers)), { token: "keyword.header", next: "@pop" }],
        // The next list of templates ("the fluents are:" after "the
        // events are:") is a header too, and stays in this state.
        [new RegExp(`(?:${templateHeaders}):`), "keyword.header"],
        ...contractHeader ? [[new RegExp(contractHeader), { token: "keyword.header", next: "@pop" }]] : [],
        [/\*[^*]+\*/, "variable"],
        [/%.*$/, "comment"],
        [/\/\*/, "comment", "@comment"],
        [/[.,;]/, "delimiter"],
        [new RegExp(b(copulas)), "text"],
        [new RegExp(`${W}+(?:'${W}*)?`), "text"],
        [/./, "text"]
      ],
      comment: [
        [/[^\/*]+/, "comment"],
        [/\/\*/, "comment", "@push"],
        ["\\*/", "comment", "@pop"],
        [/[\/*]/, "comment"]
      ],
      string_double: [
        [/[^\\"]+/, "string"],
        [/\\./, "string.escape"],
        [/"/, { token: "string.quote", bracket: "@close", next: "@pop" }]
      ],
      string_single: [
        [/[^\\']+/, "string"],
        [/\\./, "string.escape"],
        [/'/, { token: "string.quote", bracket: "@close", next: "@pop" }]
      ]
    }
  };
}
var leMonarchTokens = buildLeMonarchTokens("en");

// src/lps-language.ts
var lpsLanguageConfiguration = {
  comments: {
    lineComment: "%",
    blockComment: ["/*", "*/"]
  },
  brackets: [
    ["[", "]"],
    ["(", ")"],
    ["{", "}"]
  ],
  autoClosingPairs: [
    { open: "[", close: "]" },
    { open: "(", close: ")" },
    { open: "{", close: "}" },
    { open: '"', close: '"' },
    { open: "'", close: "'" }
  ],
  surroundingPairs: [
    { open: "[", close: "]" },
    { open: "(", close: ")" },
    { open: "{", close: "}" },
    { open: '"', close: '"' },
    { open: "'", close: "'" }
  ]
};
var DECLARATIONS = [
  "maxTime",
  "maxRealTime",
  "minCycleTime",
  "simulatedRealTimePerCycle",
  "simulatedRealTimeBeginning",
  "fluents",
  "actions",
  "events",
  "prolog_events",
  "unserializable",
  "initially",
  "observe",
  "display"
];
var OPERATORS = [
  "if",
  "then",
  "else",
  "false",
  "from",
  "to",
  "at",
  "during",
  "initiates",
  "terminates",
  "updates",
  "in",
  "not",
  "achieve",
  "initiate",
  "terminate",
  "lps_terminate"
];
var INTERNAL = [
  "reactive_rule",
  "l_int",
  "l_events",
  "l_timeless",
  "initiated",
  "terminated",
  "updated",
  "d_pre",
  "initial_state",
  "holds",
  "happens",
  "lps_engine"
];
var lpsMonarchTokens = {
  defaultToken: "",
  declarations: DECLARATIONS,
  operators: OPERATORS,
  internal: INTERNAL,
  tokenizer: {
    root: [
      // A directive is structure, not a goal.
      [/:-/, "keyword.header"],
      // Quoted atoms before bare identifiers, so 'it''s' is one token.
      [/'([^'\\]|\\.|'')*'/, "string"],
      [/"([^"\\]|\\.)*"/, "string"],
      [/'([^'\\]|\\.)*$/, "string.invalid"],
      [/"([^"\\]|\\.)*$/, "string.invalid"],
      // Variables are Prolog's: an initial capital or underscore.
      [/[A-Z_][a-zA-Z0-9_]*/, "variable"],
      [/[a-z][a-zA-Z0-9_]*/, {
        cases: {
          "@declarations": "keyword.header",
          "@operators": "keyword",
          "@internal": "type",
          "@default": "identifier"
        }
      }],
      [/\d{4}-\d{2}-\d{2}/, "number.date"],
      [/\d+\.\d+/, "number.float"],
      [/\d+/, "number"],
      [/%.*$/, "comment"],
      [/\/\*/, "comment", "@comment"],
      [/[{}()\[\]]/, "@brackets"],
      [/(=<|>=|=:=|=\\=|\\==|==|\\=|@<|@>|@=<|@>=|<|>|=|is)/, "operator"],
      [/[,.;|]/, "delimiter"]
    ],
    comment: [
      [/[^\/*]+/, "comment"],
      [/\/\*/, "comment", "@push"],
      ["\\*/", "comment", "@pop"],
      [/[\/*]/, "comment"]
    ]
  }
};

// src/lps-view.ts
var $ = (id) => document.getElementById(id);
var params = new URLSearchParams(window.location.search);
var LE_BASE = params.get("leapi") ?? localStorage.getItem("lps-leapi") ?? "/leapi";
var LPS_BASE = params.get("lpsapi") ?? localStorage.getItem("lps-lpsapi") ?? "http://localhost:3060/lpsapi";
var LE_TOKEN = params.get("letoken") ?? "myToken123";
var LPS_TOKEN = params.get("token") ?? localStorage.getItem("lps-token") ?? "";
async function post(base, body) {
  const r = await fetch(base, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body)
  });
  if (!r.ok)
    throw new Error(`${base}: HTTP ${r.status}`);
  return await r.json();
}
var leApi = (body) => post(LE_BASE, { ...body, token: LE_TOKEN });
var lpsApi = (body) => post(LPS_BASE, LPS_TOKEN ? { ...body, token: LPS_TOKEN } : body);
var state = {
  editor: null,
  mode: "le",
  program: null,
  session: null,
  cycles: 0,
  provenance: [],
  source: "",
  base: ""
};
function setupEditor() {
  monaco.languages.register({ id: "le" });
  monaco.languages.setLanguageConfiguration("le", leLanguageConfiguration);
  monaco.languages.setMonarchTokensProvider("le", buildLeMonarchTokens("en"));
  monaco.languages.register({ id: "lps" });
  monaco.languages.setLanguageConfiguration("lps", lpsLanguageConfiguration);
  monaco.languages.setMonarchTokensProvider("lps", lpsMonarchTokens);
  installKeyEventGuard();
  installContextMenuTheme();
  state.editor = monaco.editor.create($("editor"), {
    value: SAMPLE_LE,
    language: "le",
    automaticLayout: true,
    minimap: { enabled: false },
    fontSize: 13,
    scrollBeyondLastLine: false
  });
  $("mode").addEventListener("change", (e) => {
    const mode = e.target.value;
    state.mode = mode;
    const model = state.editor.getModel();
    monaco.editor.setModelLanguage(model, mode);
    if (mode === "lps" && model.getValue().trim() === SAMPLE_LE.trim())
      model.setValue(SAMPLE_LPS);
  });
}
async function compileAndRun() {
  const source = state.editor.getValue();
  setStatus("compiling\u2026");
  clearMarkers();
  try {
    let reply;
    if (state.mode === "le") {
      const le = await leApi({
        operation: "getLps",
        le: source,
        source: state.source,
        base: state.base
      });
      if (le.error) {
        setStatus(le.error);
        return;
      }
      state.provenance = le.provenance ?? [];
      showIssues(le.issues ?? []);
      $("internal").textContent = le.lps ?? "";
      if ((le.issues ?? []).some((i) => i.severity === "error")) {
        setStatus("Logical English did not compile");
        return;
      }
      reply = await lpsApi({
        operation: "compile",
        syntax: "internal",
        source: le.lps,
        provenance: le.provenance ?? []
      });
    } else {
      state.provenance = [];
      reply = await lpsApi({ operation: "compile", syntax: "legacy", source });
    }
    showDiagnostics(reply.diagnostics ?? []);
    if (!reply.ok) {
      setStatus("did not compile");
      return;
    }
    state.program = reply.program;
    if (state.mode === "lps") {
      const d = await lpsApi({ operation: "dump", program: state.program });
      $("internal").textContent = d.dump ?? "";
    }
    const s = await lpsApi({ operation: "session_new", program: state.program });
    state.session = s.session;
    const r = await lpsApi({ operation: "run", session: state.session });
    state.cycles = r.cycle ?? 0;
    setStatus(`${r.status} after ${state.cycles} cycles`);
    $("cycle").max = String(state.cycles);
    await renderActivePane();
  } catch (e) {
    const msg = String(e.message ?? e);
    setStatus(/fetch|network/i.test(msg) ? `${msg} \u2014 is the LPS engine running at ${LPS_BASE}? (in the LPS2 checkout: LPS_LE2_LIB=<this LE checkout> ./lps ide)` : msg);
  }
}
var setStatus = (t) => {
  $("status").textContent = t;
};
function clearMarkers() {
  const model = state.editor?.getModel();
  if (model)
    monaco.editor.setModelMarkers(model, "lps", []);
  $("diags").replaceChildren();
}
function showIssues(issues) {
  addMarkers(issues.map((i) => ({
    severity: i.severity,
    message: i.message,
    line: i.line ?? 0,
    col: i.col ?? 0,
    origin: "LE"
  })));
}
function showDiagnostics(diags) {
  addMarkers(diags.map((d) => ({
    severity: d.severity,
    message: `${d.code}: ${d.message}`,
    line: d.source?.line ?? 0,
    col: d.source?.col ?? 0,
    origin: "LPS"
  })));
}
function addMarkers(items) {
  const model = state.editor.getModel();
  const existing = monaco.editor.getModelMarkers({ resource: model.uri }).filter((m) => m.owner === "lps");
  const markers = items.filter((i) => i.line > 0).map((i) => ({
    severity: i.severity === "error" ? monaco.MarkerSeverity.Error : i.severity === "warning" ? monaco.MarkerSeverity.Warning : monaco.MarkerSeverity.Info,
    message: `[${i.origin}] ${i.message}`,
    startLineNumber: i.line,
    startColumn: i.col + 1,
    endLineNumber: i.line,
    endColumn: i.col + 200
  }));
  monaco.editor.setModelMarkers(model, "lps", [...existing, ...markers]);
  for (const i of items) {
    const div = document.createElement("div");
    div.className = "diag " + i.severity;
    div.textContent = `${i.origin} ${i.severity}${i.line ? ` (line ${i.line})` : ""}: ${i.message}`;
    if (i.line > 0)
      div.addEventListener("click", () => {
        state.editor.revealLineInCenter(i.line);
        state.editor.setPosition({ lineNumber: i.line, column: i.col + 1 });
        state.editor.focus();
      });
    $("diags").appendChild(div);
  }
}
var el = (tag2, attrs = {}, kids = []) => {
  const e = document.createElement(tag2);
  for (const k in attrs) {
    if (k === "text")
      e.textContent = attrs[k];
    else if (k === "class")
      e.className = attrs[k];
    else
      e.setAttribute(k, attrs[k]);
  }
  for (const kid of kids)
    e.append(kid);
  return e;
};
var svgNs = "http://www.w3.org/2000/svg";
var ns = (tag2, attrs = {}, text) => {
  const e = document.createElementNS(svgNs, tag2);
  for (const k in attrs)
    e.setAttribute(k, String(attrs[k]));
  if (text !== void 0)
    e.textContent = text;
  return e;
};
async function renderTimeline() {
  const pane = $("pane-timeline");
  if (!state.session) {
    pane.replaceChildren(el("p", { class: "empty", text: "Run a program first." }));
    return;
  }
  const r = await lpsApi({ operation: "timeline", session: state.session });
  const max = Math.max(1, r.cycles);
  const rowH = 22, labelW = 220, cellW = 26;
  const svg = ns("svg", { width: "100%", viewBox: `0 0 ${labelW + (max + 1) * cellW + 20} ${(r.fluents.length + 3) * rowH + 20}` });
  r.fluents.forEach((lane, i) => {
    const y = 20 + i * rowH;
    svg.appendChild(ns("text", { x: 4, y: y + 14, "font-size": 11, fill: "currentColor" }, lane.fluent));
    for (const iv of lane.intervals) {
      const x = labelW + iv.from * cellW;
      const w = (iv.to - iv.from + 1) * cellW - 3;
      svg.appendChild(ns("rect", { x, y: y + 3, width: w, height: rowH - 8, rx: 4, fill: "#bfdbfe" }));
    }
  });
  const evY = 20 + r.fluents.length * rowH;
  svg.appendChild(ns("text", { x: 4, y: evY + 14, "font-size": 11, fill: "currentColor" }, "events"));
  for (const cell of r.events) {
    svg.appendChild(ns("rect", { x: labelW + cell.cycle * cellW, y: evY + 3, width: cellW - 3, height: rowH - 8, rx: 4, fill: "#fde68a" }));
    svg.appendChild(ns("title", {}, cell.items.join(", ")));
  }
  pane.replaceChildren(svg);
}
async function renderChanges() {
  const pane = $("pane-changes");
  if (!state.session) {
    pane.replaceChildren(el("p", { class: "empty", text: "Run a program first." }));
    return;
  }
  const cycle = Number($("cycle").value);
  const r = await lpsApi({ operation: "changes", session: state.session, cycle });
  const tbl = el("table");
  tbl.appendChild(el("tr", {}, [
    el("th", { text: "" }),
    el("th", { text: "fluent" }),
    el("th", { text: "by" }),
    el("th", { text: "causal law" })
  ]));
  const rows = (mark, list) => {
    for (const c of list)
      tbl.appendChild(el("tr", {}, [
        el("td", { text: mark }),
        el("td", { class: "mono", text: c.fluent }),
        el("td", { class: "mono", text: c.action }),
        el("td", { class: "mono", text: c.source })
      ]));
  };
  rows("+", r.initiated);
  rows("\u2212", r.terminated);
  rows("~", r.updated);
  pane.replaceChildren(tbl, el("p", { class: "empty", text: `persisted: ${r.persisted.join(", ") || "\u2014"}` }));
}
async function renderAutomaton() {
  const pane = $("dfa");
  if (!state.session) {
    pane.replaceChildren(el("p", { class: "empty", text: "Run a program first." }));
    return;
  }
  const r = await lpsApi({
    operation: "automaton",
    session: state.session,
    abstract_numbers: $("absnum").checked,
    non_reflexive: $("nonrefl").checked
  });
  if (!r.ok || !r.states.length) {
    pane.replaceChildren(el("p", { class: "empty", text: "A transitions diagram needs fluents and events." }));
    return;
  }
  const depth = new Map(r.states.map((s) => [s.id, 0]));
  for (let pass = 0; pass < r.states.length; pass++) {
    let moved = false;
    for (const e of r.transitions) {
      if (e.from === e.to)
        continue;
      const d = depth.get(e.from) + 1;
      if (d > depth.get(e.to)) {
        depth.set(e.to, d);
        moved = true;
      }
    }
    if (!moved)
      break;
  }
  const W = 240, pos = /* @__PURE__ */ new Map();
  let y = 20;
  const byDepth = [];
  for (const s of r.states)
    (byDepth[depth.get(s.id)] ||= []).push(s);
  let cols = 1;
  byDepth.forEach((row) => {
    if (!row)
      return;
    cols = Math.max(cols, row.length);
    let h = 0;
    row.forEach((s, i) => {
      const boxH = 26 + 18 * Math.max(1, s.fluents.length);
      pos.set(s.id, { x: 20 + i * (W + 60), y, w: W, h: boxH });
      h = Math.max(h, boxH);
    });
    y += h + 70;
  });
  const right = 20 + cols * (W + 60);
  const svg = ns("svg", { width: "100%", viewBox: `0 0 ${right + 320} ${y}` });
  const defs = ns("defs");
  for (const [id, colour] of [["ev", "#E19735"], ["ac", "forestgreen"]]) {
    const m = ns("marker", { id: "a-" + id, viewBox: "0 0 10 10", refX: 9, refY: 5, markerWidth: 6, markerHeight: 6, orient: "auto-start-reverse" });
    m.appendChild(ns("path", { d: "M 0 0 L 10 5 L 0 10 z", fill: colour }));
    defs.appendChild(m);
  }
  svg.appendChild(defs);
  let lane = 0;
  for (const e of r.transitions) {
    const a = pos.get(e.from), b = pos.get(e.to);
    if (!a || !b)
      continue;
    const colour = e.kind === "event" ? "#E19735" : "forestgreen";
    const mark = e.kind === "event" ? "a-ev" : "a-ac";
    let d, lx, ly;
    if (e.from === e.to) {
      const yy = a.y + a.h / 2;
      d = `M ${a.x + a.w} ${yy - 8} C ${a.x + a.w + 60} ${yy - 40}, ${a.x + a.w + 60} ${yy + 40}, ${a.x + a.w} ${yy + 8}`;
      lx = a.x + a.w + 66;
      ly = yy;
    } else if (b.y < a.y) {
      const x = right + 20 + lane * 26;
      lane++;
      d = `M ${a.x + a.w} ${a.y + a.h / 2} L ${x} ${a.y + a.h / 2} L ${x} ${b.y + b.h / 2} L ${b.x + b.w} ${b.y + b.h / 2}`;
      lx = x + 6;
      ly = (a.y + b.y) / 2 + 6;
    } else {
      const x1 = a.x + a.w / 2, x2 = b.x + b.w / 2, mid = (a.y + a.h + b.y) / 2;
      d = `M ${x1} ${a.y + a.h} C ${x1} ${mid}, ${x2} ${mid}, ${x2} ${b.y}`;
      lx = Math.max(x1, x2) + 8;
      ly = mid;
    }
    svg.appendChild(ns("path", { d, fill: "none", stroke: colour, "stroke-width": 1.5, "marker-end": `url(#${mark})` }));
    svg.appendChild(ns("text", { x: lx, y: ly, fill: colour, "font-size": 11, "font-family": "ui-monospace, monospace" }, e.label));
  }
  for (const s of r.states) {
    const p = pos.get(s.id);
    const g = ns("g");
    g.appendChild(ns("rect", { x: p.x, y: p.y, width: p.w, height: p.h, rx: 14, fill: "#D7DCF5", stroke: "#111", "stroke-width": s.initial ? 3 : 1 }));
    s.fluents.forEach((f, i) => {
      g.appendChild(ns("text", { x: p.x + p.w / 2, y: p.y + 20 + i * 18, "text-anchor": "middle", "font-size": 12, fill: "#111", "font-family": "ui-monospace, monospace" }, f));
    });
    g.appendChild(ns("title", {}, `cycles ${s.cycles.join(", ")}`));
    svg.appendChild(g);
  }
  pane.replaceChildren(svg);
}
async function renderInternal() {
}
var PANES = {
  timeline: renderTimeline,
  changes: renderChanges,
  automaton: renderAutomaton,
  internal: renderInternal
};
var activePane = () => document.querySelector(".tabs button.on").dataset.pane;
var renderActivePane = () => PANES[activePane()]();
var SAMPLE_LE = `the target language is: lps.

the maximum time is 10.

the actions are:
    *a payer* transfers *an amount* to *a payee*; known as transfer.

the fluents are:
    the balance of *a person* is *an amount*; known as balance.

the knowledge base bank transfer includes:

initially the balance of bob is 0
    and the balance of fariba is 100.

if fariba transfers an amount to bob from a first time to a second time
    and the balance of bob is a second amount at the second time
    and the second amount >= 10
then bob transfers 10 to fariba from the second time to a third time.

if bob transfers an amount to fariba from a first time to a second time
    and the balance of fariba is a second amount at the second time
    and the second amount >= 20
then fariba transfers 20 to bob from the second time to a third time.

when a payer transfers an amount to a payee
then the balance of the payee that is a number becomes number + amount
    and the balance of the payer that is a second number becomes second number - amount.

it must not be true that
    a payer transfers an amount to a payee from a first time to a second time
    and the balance of the payer is a second amount at the first time
    and the second amount < the amount.

scenario one is:
    fariba transfers 10 to bob from 1 to 2.
`;
var SAMPLE_LPS = `maxTime(10).
actions   transfer(From, To, Amount).
fluents   balance(Person, Amount).

initially balance(bob, 0), balance(fariba, 100).
observe   transfer(fariba, bob, 10) from 1 to 2.

if   transfer(fariba, bob, X) from T1 to T2, balance(bob, A) at T2, A >= 10
then transfer(bob, fariba, 10) from T2 to T3.

if   transfer(bob, fariba, X) from T1 to T2, balance(fariba, A) at T2, A >= 20
then transfer(fariba, bob, 20) from T2 to T3.

transfer(F,T,A) updates Old to New in balance(T, Old) if New is Old + A.
transfer(F,T,A) updates Old to New in balance(F, Old) if New is Old - A.

false transfer(From, To, Amount), balance(From, Old), Old < Amount.
`;
function boot() {
  setupEditor();
  $("run").addEventListener("click", compileAndRun);
  $("cycle").addEventListener("input", () => {
    $("cyclab").textContent = `cycle ${$("cycle").value}`;
    if (activePane() === "changes")
      renderChanges();
  });
  $("absnum").addEventListener("change", renderAutomaton);
  $("nonrefl").addEventListener("change", renderAutomaton);
  document.querySelectorAll(".tabs button").forEach((b) => b.addEventListener("click", () => {
    document.querySelectorAll(".tabs button").forEach((x) => x.classList.toggle("on", x === b));
    document.querySelectorAll(".pane").forEach((p) => p.classList.toggle("on", p.id === "pane-" + b.dataset.pane));
    renderActivePane();
  }));
  $("endpoints").textContent = `LE ${LE_BASE} \xB7 LPS ${LPS_BASE}`;
  const textId = params.get("text");
  if (textId) {
    try {
      const raw = localStorage.getItem("le-lps-text:" + textId);
      if (raw) {
        const h = JSON.parse(raw);
        state.editor.getModel().setValue(String(h.le ?? ""));
        state.source = String(h.source ?? "");
        state.base = String(h.base ?? "");
        if (h.name)
          document.title = `${h.name} \u2014 Logical English \u2192 LPS`;
        compileAndRun();
      }
    } catch {
    }
  }
}
window.startLpsView = boot;
export {
  boot
};
