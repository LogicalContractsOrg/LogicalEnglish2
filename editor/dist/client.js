// src/le-typeahead.ts
var ARTICLES = /* @__PURE__ */ new Set(["a", "an"]);
var CONNECTIVE = /* @__PURE__ */ new Set(["if", "and", "or", "unless", "then", "when"]);
var BOUNDARY = /(?:^|[\s,])(?:if|and|or|that|unless|then|when)\s+|,\s*/gi;
var DECLARATION_HEADING = /^(?:the\s+)?(?:templates|predicates|fluents|events|actions|prolog events|ontology)\b.*:\s*$|^(?:os|as|los|las|les|i|le)\s+\S+.*:\s*$/i;
function templateTokens(label) {
  const out = [];
  for (const part of label.split(/(\*[^*]+\*)/)) {
    if (!part)
      continue;
    if (part.startsWith("*") && part.endsWith("*") && part.length > 2) {
      out.push({ place: part.slice(1, -1).trim() });
    } else {
      for (const w of words(part))
        out.push({ word: w });
    }
  }
  return out;
}
function words(text) {
  return text.replace(/,/g, " , ").split(/\s+/).filter((w) => w.length > 0);
}
function same(typed, fixed) {
  const a = typed.toLowerCase(), b = fixed.toLowerCase();
  return a === b || ARTICLES.has(a) && ARTICLES.has(b);
}
function ends(T, W) {
  const out = [];
  const go = (ti, wi, fixed) => {
    if (wi === W.length) {
      out.push({ next: ti, fixed });
      return;
    }
    if (ti >= T.length)
      return;
    const t2 = T[ti];
    if ("word" in t2) {
      if (same(W[wi], t2.word))
        go(ti + 1, wi + 1, fixed + 1);
      return;
    }
    for (let k = 1; wi + k <= W.length && !CONNECTIVE.has(W[wi + k - 1].toLowerCase()); k++)
      go(ti + 1, wi + k, fixed);
  };
  go(0, 0, 0);
  return out;
}
function thePlace(place) {
  const w = place.trim().split(/\s+/);
  if (w.length > 1 && (ARTICLES.has(w[0].toLowerCase()) || w[0].toLowerCase() === "the"))
    w[0] = "the";
  return w.join(" ");
}
function sameNoun(W, place) {
  return W.length > 1 && W.slice(1).join(" ").toLowerCase() === thePlace(place).split(" ").slice(1).join(" ").toLowerCase();
}
function escapeSnippet(s) {
  return s.replace(/[\\$}]/g, (m) => "\\" + m);
}
function remainder(T, from) {
  let n = 1;
  const snip = [], plain = [];
  for (let i = from; i < T.length; i++) {
    const t2 = T[i];
    if ("word" in t2) {
      snip.push(escapeSnippet(t2.word));
      plain.push(t2.word);
    } else {
      snip.push("${" + n++ + ":" + escapeSnippet(t2.place) + "}");
      plain.push(t2.place);
    }
  }
  const join = (xs) => xs.join(" ").replace(/ ,/g, ",");
  return { snippet: join(snip), plain: join(plain) };
}
function zoneOf(linesAbove, line) {
  if (!/^\s/.test(line))
    return "top";
  for (let i = linesAbove.length - 1; i >= 0; i--) {
    const l = linesAbove[i];
    if (!l.trim() || /^\s/.test(l) || /^\s*%/.test(l))
      continue;
    return DECLARATION_HEADING.test(l.trim()) ? "templates" : "body";
  }
  return "body";
}
function smartCompletions(lineBefore, zone, templates, sections, explicit = false) {
  if (zone === "templates")
    return [];
  if (zone === "top") {
    const typed = lineBefore.trimStart();
    const start2 = lineBefore.length - typed.length;
    return sections.filter((s) => explicit || typed.length > 0 && s.toLowerCase().startsWith(typed.toLowerCase())).map((s, i) => ({
      label: s,
      snippet: escapeSnippet(s),
      filterText: s,
      replaceStart: start2,
      detail: "section",
      score: 100 - i,
      kind: "section"
    }));
  }
  const indent = lineBefore.length - lineBefore.trimStart().length;
  const starts = [indent];
  BOUNDARY.lastIndex = 0;
  for (let m; (m = BOUNDARY.exec(lineBefore)) !== null; ) {
    if (m.index + m[0].length > indent)
      starts.push(m.index + m[0].length);
    if (m[0].length === 0)
      BOUNDARY.lastIndex++;
  }
  const tried = starts.slice(-4).reverse();
  const best = /* @__PURE__ */ new Map();
  const placeOnly = [];
  let complete = false;
  for (const tpl of templates) {
    const T = templateTokens(tpl.label);
    for (const from of tried) {
      const fragment = lineBefore.slice(from);
      const endsInSpace = fragment.length === 0 || /[\s,]$/.test(fragment);
      const all = words(fragment);
      const partial = endsInSpace ? "" : all.pop() ?? "";
      const W = all;
      if (partial && "place" in T[0] && !tpl.system) {
        const first = thePlace(T[0].place);
        const typed = [...W, partial].join(" ").toLowerCase();
        if (first.toLowerCase().startsWith(typed)) {
          const r = remainder([{ place: first }, ...T.slice(1)], 0);
          const item = {
            label: tpl.label,
            snippet: r.snippet,
            filterText: r.plain,
            replaceStart: from,
            detail: "template",
            score: W.length > 0 ? 0.75 : 0.25,
            kind: "template"
          };
          const prev = best.get(tpl.label);
          if (!prev || item.score > prev.score)
            best.set(tpl.label, item);
        }
      }
      for (const e of ends(T, W)) {
        let item = null;
        if (partial) {
          const t2 = T[e.next];
          if (t2 && "word" in t2 && t2.word.toLowerCase().startsWith(partial.toLowerCase())) {
            const r = remainder(T, e.next);
            item = {
              label: tpl.label,
              snippet: r.snippet,
              filterText: r.plain,
              replaceStart: lineBefore.length - partial.length,
              detail: tpl.system ? "built-in template" : "template",
              score: e.fixed + 1,
              kind: "template"
            };
          }
        } else if (e.next < T.length && (e.fixed > 0 || explicit && W.length === 0)) {
          const r = remainder(T, e.next);
          const pad = /\S$/.test(lineBefore) ? " " : "";
          item = {
            label: tpl.label,
            snippet: pad + r.snippet,
            filterText: "",
            replaceStart: lineBefore.length,
            detail: tpl.system ? "built-in template" : "template",
            score: e.fixed,
            kind: "template"
          };
        } else if (e.next === T.length && e.fixed > 0 && W.length > 0) {
          complete = true;
        } else if (e.fixed === 0 && W.length > 0 && W.length <= 3 && e.next === 1 && T[1] && "word" in T[1]) {
          const r = remainder(T, 1);
          const p = T[0];
          placeOnly.push({
            label: tpl.label,
            snippet: r.snippet,
            filterText: "",
            replaceStart: lineBefore.length,
            detail: tpl.system ? "built-in template" : "template",
            score: sameNoun(W, p.place) ? 0.5 : 0,
            kind: "template"
          });
          continue;
        }
        if (!item)
          continue;
        if (tpl.system) {
          if (item.score < 2)
            continue;
          item.score -= 0.5;
        }
        const prev = best.get(tpl.label);
        if (!prev || item.score > prev.score)
          best.set(tpl.label, item);
      }
    }
  }
  if (!complete && ![...best.values()].some((i) => i.score >= 1)) {
    for (const item of placeOnly) {
      if (item.detail === "built-in template")
        continue;
      const prev = best.get(item.label);
      if (!prev || item.score > prev.score)
        best.set(item.label, item);
    }
  }
  const items = [...best.values()].sort((a, b) => b.score - a.score || a.label.length - b.label.length);
  if (complete && /\s$/.test(lineBefore)) {
    for (const c of ["and", "or"]) {
      items.push({
        label: c,
        snippet: c + " ",
        filterText: "",
        replaceStart: lineBefore.length,
        detail: "next condition",
        score: -1,
        kind: "connective"
      });
    }
  }
  return items;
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
var uiCatalog = {
  "en": {},
  "pt": {
    "+ Add": "+ Adicionar",
    "+ Add Query": "+ Adicionar consulta",
    "API Keys &amp; Assistant Settings": "Chaves de API e defini\xE7\xF5es do Assistente",
    "API Keys &amp; Assistant Settings...": "Chaves de API e defini\xE7\xF5es do Assistente...",
    "Add condition": "Adicionar condi\xE7\xE3o",
    "Add fact": "Adicionar facto",
    "Add query": "Adicionar consulta",
    "Anthropic API Key:": "Chave de API Anthropic:",
    "Ask the assistant (e.g., 'Fix indentation', 'Draft a program for...')": "Pe\xE7a ao assistente (p.ex., 'Corrige a indenta\xE7\xE3o', 'Esbo\xE7a um programa para...')",
    "Assistant Max Steps (1-50):": "Passos m\xE1ximos do Assistente (1-50):",
    "Assistant Model:": "Modelo do Assistente:",
    "Assume fact": "Assumir facto",
    "Auto Layout": "Arranjo autom\xE1tico",
    "Cancel": "Cancelar",
    "Center": "Centrar",
    "Choose a program": "Escolha um programa",
    "Choose a program to explore.": "Escolha um programa para explorar.",
    "Circle": "C\xEDrculo",
    "Clone Tool": "Ferramenta de clonagem",
    "Clone tool: click a node to duplicate it (needed when the proof uses the same rule more than once)": "Ferramenta de clonagem: clique num n\xF3 para o duplicar (necess\xE1rio quando a prova usa a mesma regra mais de uma vez)",
    "Close": "Fechar",
    "Close this panel": "Fechar este painel",
    "Collapse All": "Recolher tudo",
    "Failed to load examples.": "N\xE3o foi poss\xEDvel carregar os exemplos.",
    "filter \u2014 type any part of a name": "filtro \u2014 escreva qualquer parte de um nome",
    "Loading examples...": "A carregar exemplos...",
    "loading\u2026": "a carregar\u2026",
    "No example matches the filter.": "Nenhum exemplo corresponde ao filtro.",
    "The s(CASP) program could not be produced.": "N\xE3o foi poss\xEDvel produzir o programa s(CASP).",
    "condition": "condi\xE7\xE3o",
    "Continue": "Continuar",
    "Continue (F5) \u2014 resume running until a breakpoint (click the margin left of a line number to set one), the next answer, or the end of the query.": "Continuar (F5) \u2014 retoma a execu\xE7\xE3o at\xE9 um ponto de paragem (clique na margem \xE0 esquerda do n\xFAmero de uma linha para o p\xF4r), a pr\xF3xima resposta ou o fim da consulta.",
    "Copy": "Copiar",
    "Copy Answer": "Copiar resposta",
    "Copy Explanation": "Copiar explica\xE7\xE3o",
    "Copy Mermaid": "Copiar Mermaid",
    "Copy Node": "Copiar n\xF3",
    "Copy Scenario": "Copiar cen\xE1rio",
    "Copy URL": "Copiar URL",
    "Copy as Mermaid diagram": "Copiar como diagrama Mermaid",
    "Copy the visible graph as a Mermaid diagram (text), pasteable into GitHub, Obsidian, mermaid.live\u2026": "Copiar o grafo vis\xEDvel como diagrama Mermaid (texto), col\xE1vel no GitHub, Obsidian, mermaid.live\u2026",
    "Custom Query:": "Consulta personalizada:",
    "Custom Scenario Facts:": "Factos de cen\xE1rio personalizados:",
    "Cut": "Cortar",
    "Dagre (Hierarchical)": "Dagre (hier\xE1rquico)",
    "Dark": "Escuro",
    "Dark Theme": "Tema escuro",
    "declaration": "declara\xE7\xE3o",
    "Detailed failure explanations (per-rule nodes)": "Explica\xE7\xF5es de falha detalhadas (n\xF3s por regra)",
    "Direction": "Dire\xE7\xE3o",
    "ELK (Layered)": "ELK (em camadas)",
    "Edge Types": "Tipos de arestas",
    "Edit": "Editar",
    "Edit Queries\u2026": "Editar consultas\u2026",
    "Edit Scenarios\u2026": "Editar cen\xE1rios\u2026",
    "Enter facts here...": "Escreva factos aqui...",
    "Enter query here...": "Escreva a consulta aqui...",
    "Expand All": "Expandir tudo",
    "Explanation Drill": "Explora\xE7\xE3o da explica\xE7\xE3o",
    "Explanation Drill\u2026": "Explora\xE7\xE3o da explica\xE7\xE3o\u2026",
    "Explanations Preferences": "Prefer\xEAncias das explica\xE7\xF5es",
    "fact": "facto",
    "File": "Ficheiro",
    "Filter programs": "Filtrar programas",
    "Filter\u2026": "Filtrar\u2026",
    "Find": "Procurar",
    "Fit View": "Ajustar vista",
    "Fit to Screen": "Ajustar ao ecr\xE3",
    "Fold all rules for this predicate": "Colapsar todas as regras deste predicado",
    "Go back (to where you jumped from)": "Voltar (para onde saltou)",
    "Go to full sub-explanation": "Ir para a sub-explica\xE7\xE3o completa",
    "Google API Key:": "Chave de API Google:",
    "Grid": "Grelha",
    "Groq API Key:": "Chave de API Groq:",
    "Help": "Ajuda",
    "Hide repeated explanations": "Ocultar explica\xE7\xF5es repetidas",
    "High Contrast": "Alto contraste",
    "Home": "In\xEDcio",
    "Horizontal (L\u2192R)": "Horizontal (E\u2192D)",
    "Insert into Editor": "Inserir no editor",
    "Interrupt": "Interromper",
    "Introduction to Logical English (tutorial)": "Introdu\xE7\xE3o ao Logical English (tutorial)",
    "Keys and preferences are stored in your browser's local storage.": "As chaves e prefer\xEAncias ficam guardadas no armazenamento local do seu navegador.",
    "LE Debugger": "Depurador LE",
    "LE Proof Game": "Jogo da Prova LE",
    "Large": "Grande",
    "Layout": "Arranjo",
    "Light": "Claro",
    "Light Mode": "Modo leve",
    "Light Mode runs a fast, in-process Prolog loop. Uncheck for Deep Mode (full opencode agent with file/web/shell tools).": "O Modo leve corre um ciclo Prolog r\xE1pido em processo. Desmarque para o Modo profundo (agente opencode completo com ficheiros/web/terminal).",
    "Light Theme": "Tema claro",
    "Load": "Carregar",
    "Loading models...": "A carregar modelos...",
    "Logical English": "Logical English",
    "Logical English syntax (reference)": "Sintaxe do Logical English (refer\xEAncia)",
    "Medium": "M\xE9dio",
    "Misc": "Diversos",
    "Name": "Nome",
    "New": "Novo",
    "New from URL": "Novo a partir de URL",
    "New from URL...": "Novo a partir de URL...",
    "No definition found for": "Nenhuma defini\xE7\xE3o encontrada para",
    "No occurrences found for": "Nenhuma ocorr\xEAncia encontrada para",
    "No rules for": "Sem regras para",
    "Node Types": "Tipos de n\xF3s",
    "None": "Nenhum",
    "Occurrences": "Ocorr\xEAncias",
    "Open Scenario Variations: alter the selected scenario and run one or more queries against the variation, in a separate window": "Abrir Varia\xE7\xF5es de Cen\xE1rio: altere o cen\xE1rio selecionado e corra uma ou mais consultas sobre a varia\xE7\xE3o, numa janela separada",
    "Open example from server...": "Abrir exemplo do servidor...",
    "Open example from server": "Abrir exemplo do servidor",
    "Open the Proof Game: interactively build a proof of the selected query by connecting its facts and rules": "Abrir o Jogo da Prova: construa interativamente uma prova da consulta selecionada ligando os seus factos e regras",
    "Open...": "Abrir...",
    "OpenAI API Key:": "Chave de API OpenAI:",
    "PROLOG Equivalent": "Equivalente PROLOG",
    "s(CASP) Equivalent": "Equivalente s(CASP)",
    "Paste": "Colar",
    "Patch scenario": "Ajustar cen\xE1rio",
    "Predicates Legend": "Legenda de predicados",
    "Preferences...": "Prefer\xEAncias...",
    "Prefix for failed nodes:": "Prefixo para n\xF3s falhados:",
    "Proof Game": "Jogo da Prova",
    "Query": "Consulta",
    "query": "consulta",
    "Query Editor": "Editor de consultas",
    "Query:": "Consulta:",
    "Redraw from here": "Redesenhar a partir daqui",
    "Refresh": "Atualizar",
    "Replace": "Substituir",
    "rule head": "cabe\xE7a de regra",
    "Save": "Guardar",
    "Save As...": "Guardar como...",
    "Scenario": "Cen\xE1rio",
    "Scenario Editor": "Editor de cen\xE1rios",
    "scenario fact": "facto de cen\xE1rio",
    "Scenario Variations": "Varia\xE7\xF5es de cen\xE1rio",
    "Scenario:": "Cen\xE1rio:",
    "Search nodes...": "Procurar n\xF3s...",
    "Select a query...": "Selecione uma consulta...",
    "Select a scenario...": "Selecione um cen\xE1rio...",
    "Send": "Enviar",
    "Send command to the LE Assistant": "Enviar comando ao Assistente LE",
    "Show definition": "Mostrar defini\xE7\xE3o",
    "Show occurrences": "Mostrar ocorr\xEAncias",
    "Show Proof": "Mostrar prova",
    "Show important reason": "Mostrar raz\xE3o importante",
    "Small": "Pequeno",
    "Step": "Avan\xE7ar",
    "Step (F11) \u2014 advance one step to the next goal being proved. The call stack and the VARIABLES panel update to show the new position and any bindings made so far.": "Avan\xE7ar (F11) \u2014 avan\xE7a um passo at\xE9 ao pr\xF3ximo objetivo a provar. A pilha de chamadas e o painel VARI\xC1VEIS atualizam-se com a nova posi\xE7\xE3o e as liga\xE7\xF5es feitas at\xE9 a\xED.",
    "Stop": "Parar",
    "Stop \u2014 end the trace and the query.": "Parar \u2014 termina o rastreio e a consulta.",
    "The editor manual: files, queries, scenario/query editors, explanations.": "O manual do editor: ficheiros, consultas, editores de cen\xE1rios/consultas, explica\xE7\xF5es.",
    "The language reference: every LE construct.": "A refer\xEAncia da linguagem: todas as constru\xE7\xF5es LE.",
    "This prefix is prepended to failed nodes when copying explanations to plain text or HTML.": "Este prefixo \xE9 anteposto aos n\xF3s falhados ao copiar explica\xE7\xF5es para texto simples ou HTML.",
    "Together API Key:": "Chave de API Together:",
    "Trace": "Rastrear",
    "Type Hierarchy": "Hierarquia de tipos",
    "Unfold all rules for this predicate": "Expandir todas as regras deste predicado",
    "URL of a Logical English program:": "URL de um programa Logical English:",
    "Using this editor (manual)": "Usar este editor (manual)",
    "Vertical (T\u2192B)": "Vertical (C\u2192B)",
    "View Source Graph": "Ver grafo do programa",
    "Visualize the program's templates, rules, facts, scenarios and queries as a dependency graph, in a new browser tab": "Visualizar os modelos, regras, factos, cen\xE1rios e consultas do programa como um grafo de depend\xEAncias, num novo separador",
    "When on (the default), a sub-explanation that occurs several times in a success or failure explanation is shown once and tagged with its count. Turn off to see every occurrence in full (larger trees).": "Quando ativo (predefini\xE7\xE3o), uma sub-explica\xE7\xE3o que ocorre v\xE1rias vezes numa explica\xE7\xE3o \xE9 mostrada uma vez com a sua contagem. Desative para ver todas as ocorr\xEAncias por extenso (\xE1rvores maiores).",
    "When on, a failed predicate with several rules shows an intermediate node per rule (navigable to that rule), with each rule's failed sub-goals beneath it. Slower; off by default.": "Quando ativo, um predicado falhado com v\xE1rias regras mostra um n\xF3 interm\xE9dio por regra (naveg\xE1vel at\xE9 \xE0 regra), com os sub-objetivos falhados por baixo. Mais lento; desativado por predefini\xE7\xE3o.",
    "Zoom In": "Ampliar",
    "Zoom Out": "Reduzir",
    "and": "e",
    "fCoSE (Default)": "fCoSE (predefini\xE7\xE3o)",
    "not": "n\xE3o",
    "or": "ou",
    "query name": "nome da consulta",
    "scenario name": "nome do cen\xE1rio",
    "Are you sure you want to miss the excitement of finding the proof yourself?": "Tem a certeza de que quer perder a emo\xE7\xE3o de encontrar a prova por si mesmo?",
    "No proof found for this query.": "Nenhuma prova encontrada para esta consulta.",
    "No answer: build the proof that this query FAILS": "Sem resposta: construa a prova de que esta consulta FALHA",
    "(empty)": "(vazio)",
    "A query name must be a single word or number (no spaces).": "O nome de uma consulta tem de ser uma \xFAnica palavra ou n\xFAmero (sem espa\xE7os).",
    "A scenario name must be a single word (no spaces).": "O nome de um cen\xE1rio tem de ser uma \xFAnica palavra (sem espa\xE7os).",
    "Accept?": "Aceitar?",
    "Not yet": "Ainda n\xE3o",
    "Add a query first.": "Adicione primeiro uma consulta.",
    "Add at least one condition to the query.": "Adicione pelo menos uma condi\xE7\xE3o \xE0 consulta.",
    "Another...": "Outra...",
    "Answer the highlighted question, or revise an earlier one.": "Responda \xE0 pergunta destacada, ou reveja uma anterior.",
    "Click to show this in the editor": "Clique para mostrar no editor",
    "Configure an LLM model first: in the main editor, Misc \u2192 API Keys\u2026": "Configure primeiro um modelo LLM: no editor principal, Diversos \u2192 Chaves de API\u2026",
    "Connecting to debugger...": "A ligar ao depurador...",
    "Copied to clipboard": "Copiado para a \xE1rea de transfer\xEAncia",
    "Copied!": "Copiado!",
    "Copied": "Copiado",
    "Copy URL is only available for existing examples.": "Copiar URL s\xF3 est\xE1 dispon\xEDvel para exemplos existentes.",
    "Copy the query text:": "Copie o texto da consulta:",
    "Copy the scenario text:": "Copie o texto do cen\xE1rio:",
    "Could not load the program on the server.": "N\xE3o foi poss\xEDvel carregar o programa no servidor.",
    "Could not reach the server.": "N\xE3o foi poss\xEDvel contactar o servidor.",
    "Debugger connected. Initializing...": "Depurador ligado. A inicializar...",
    "Debugger disconnected.": "Depurador desligado.",
    "Delete condition": "Eliminar condi\xE7\xE3o",
    "Delete this question": "Eliminar esta pergunta",
    "Delete": "Eliminar",
    "Discard unsaved changes and load the selected query?": "Descartar altera\xE7\xF5es n\xE3o guardadas e carregar a consulta selecionada?",
    "Discard unsaved changes and load the selected scenario?": "Descartar altera\xE7\xF5es n\xE3o guardadas e carregar o cen\xE1rio selecionado?",
    "Done": "Conclu\xEDdo",
    "Download": "Transferir",
    "Error connecting to server for game data.": "Erro ao ligar ao servidor para obter os dados do jogo.",
    "Error executing query.": "Erro ao executar a consulta.",
    "Error loading module: ": "Erro ao carregar o m\xF3dulo: ",
    "Error: ": "Erro: ",
    "Explanation": "Explica\xE7\xE3o",
    "Failed to get game data from server.": "Falha ao obter os dados do jogo do servidor.",
    "Failed to load example from server.": "Falha ao carregar o exemplo do servidor.",
    "Generate": "Gerar",
    "Generating and verifying\u2026": "A gerar e verificar\u2026",
    "Indent (nest this condition to bind tighter)": "Indentar (aninhar esta condi\xE7\xE3o para ligar mais estreitamente)",
    "Insert anyway": "Inserir mesmo assim",
    "Inserted into editor": "Inserido no editor",
    "Interrupting\u2026": "A interromper\u2026",
    "Loading module on server...": "A carregar o m\xF3dulo no servidor...",
    "Loading\u2026": "A carregar\u2026",
    "Mermaid diagram copied to clipboard": "Diagrama Mermaid copiado para a \xE1rea de transfer\xEAncia",
    "New query": "Nova consulta",
    "New scenario": "Novo cen\xE1rio",
    "New\u2026": "Novo\u2026",
    "No answers (false)": "Sem respostas (falso)",
    "No conditions yet \u2014 pick a template below and click \u201CAdd\u201D.": "Ainda sem condi\xE7\xF5es \u2014 escolha um modelo abaixo e clique em \u201CAdicionar\u201D.",
    "No explanation to drill.": "Nenhuma explica\xE7\xE3o para explorar.",
    "No facts yet \u2014 pick a template below and click \u201CAdd\u201D.": "Ainda sem factos \u2014 escolha um modelo abaixo e clique em \u201CAdicionar\u201D.",
    "No model configured": "Nenhum modelo configurado",
    "No results returned.": "Nenhum resultado devolvido.",
    "No variables for this call.": "Sem vari\xE1veis nesta chamada.",
    "Node copied to clipboard": "N\xF3 copiado para a \xE1rea de transfer\xEAncia",
    "Nothing else to show. Feel free to alter your choices above.": "Nada mais a mostrar. Pode alterar as escolhas acima.",
    "Please enter a custom query.": "Introduza uma consulta personalizada.",
    "Please give the query a name.": "D\xEA um nome \xE0 consulta.",
    "Please give the scenario a name.": "D\xEA um nome ao cen\xE1rio.",
    "Please select a query for the Proof Game.": "Selecione uma consulta para o Jogo da Prova.",
    "Please select a query.": "Selecione uma consulta.",
    "Please wait for the module to load.": "Aguarde o carregamento do m\xF3dulo.",
    "Progress": "Progresso",
    "Query failed.": "A consulta falhou.",
    "Query finished.": "Consulta terminada.",
    "Query interrupted.": "Consulta interrompida.",
    "Ready": "Pronto",
    "Regenerate": "Regenerar",
    "Remove query": "Remover consulta",
    "Results": "Resultados",
    "Running queries\u2026": "A correr consultas\u2026",
    "Scenario copied to clipboard": "Cen\xE1rio copiado para a \xE1rea de transfer\xEAncia",
    "Write it in English": "Escreva em Portugu\xEAs",
    "Write it in English\u2026": "Escreva em Portugu\xEAs\u2026",
    "the LLM request failed.": "o pedido ao LLM falhou.",
    "Important reason: ": "Raz\xE3o importante: ",
    "repeated sub-explanations": "sub-explica\xE7\xF5es repetidas",
    "assumed": "assumido",
    "FAIL": "FALHA",
    "STOP": "PARAR",
    "Unindent": "Desindentar",
    "Language": "L\xEDngua",
    "Answers": "Respostas",
    "[Empty Scenario]": "[Cen\xE1rio vazio]",
    "Bento Box": "Caixa Bento",
    "Bento Box\u2026": "Caixa Bento\u2026",
    "Render this answer's explanation as nested bento compartments, in a separate window": "Apresenta a explica\xE7\xE3o desta resposta como compartimentos bento aninhados, numa janela separada",
    "Legend": "Legenda",
    "Click a box to highlight its source in the editor.": "Clique numa caixa para real\xE7ar a sua origem no editor.",
    "No explanation to display.": "Sem explica\xE7\xE3o para mostrar.",
    "QR code": "C\xF3digo QR",
    "QR code\u2026": "C\xF3digo QR\u2026",
    "Show a QR code that opens this document (with its selected scenario and query)": "Mostra um c\xF3digo QR que abre este documento (com o cen\xE1rio e a consulta selecionados)",
    "Scan to open this document.": "Digitalize para abrir este documento.",
    "The URL is too long for a QR code ({n} characters; the limit is {max}). Shorten the program, or save it as a server example and share its example URL instead.": "O URL \xE9 demasiado longo para um c\xF3digo QR ({n} caracteres; o limite \xE9 {max}). Encurte o programa, ou guarde-o como exemplo no servidor e partilhe o URL do exemplo.",
    "Unknowns": "Desconhecidos",
    "Scenarios": "Cen\xE1rios",
    "Queries": "Consultas",
    "Templates": "Modelos",
    "Run": "Correr",
    "Back": "Voltar",
    "Question": "Pergunta",
    "Logged in as: ": "Sess\xE3o iniciada como: ",
    "Login": "Iniciar sess\xE3o",
    "Logout": "Terminar sess\xE3o",
    "Login Failed": "Falha no in\xEDcio de sess\xE3o",
    "Invalid email or password.": "Email ou palavra-passe inv\xE1lidos.",
    "Try again": "Tentar novamente",
    "Edit and Query: ": "Editar e consultar: ",
    "[New Document]": "[Novo documento]",
    "expand all": "expandir tudo",
    "collapse all": "recolher tudo",
    "[show all]": "[mostrar tudo]",
    "Just run a program: ": "Apenas correr um programa: ",
    "[Executive view]": "[Vista executiva]",
    "A minimalist, mobile-friendly way to pick a program, choose a scenario and question, and see the answer \u2014 no editing.": "Uma forma minimalista e amiga do telem\xF3vel de escolher um programa, um cen\xE1rio e uma pergunta, e ver a resposta \u2014 sem edi\xE7\xE3o.",
    "GitHub Repository": "Reposit\xF3rio GitHub",
    "Documentation": "Documenta\xE7\xE3o",
    "A Gentle Introduction to Logical English 2": "Uma introdu\xE7\xE3o suave ao Logical English 2",
    "How to use the LE2 web application": "Como usar a aplica\xE7\xE3o web LE2",
    "Logical English syntax summary": "Resumo da sintaxe do Logical English",
    "Hello! I am your Logical English Assistant. How can I help you today?": "Ol\xE1! Sou o seu Assistente de Logical English. Como posso ajudar hoje?",
    "I have updated the editor content with the changes.": "Atualizei o conte\xFAdo do editor com as altera\xE7\xF5es.",
    "Request completed in {n} seconds.": "Pedido conclu\xEDdo em {n} segundos.",
    "Request interrupted by user after {n} seconds.": "Pedido interrompido pelo utilizador ap\xF3s {n} segundos.",
    "Other languages: ": "Outras l\xEDnguas: ",
    "Logical English (in English)": "Logical English (em ingl\xEAs)",
    "Choose a language: ": "Escolha uma l\xEDngua: ",
    "Test Suite": "Bateria de testes",
    "Run All Tests": "Correr todos os testes",
    "Email: ": "Email: ",
    "Password: ": "Palavra-passe: ",
    "The editor manual: opening and saving files, running queries, the scenario and query editors, scenario variations, and reading the explanation trees.": "O manual do editor: abrir e guardar ficheiros, correr consultas, os editores de cen\xE1rios e consultas, varia\xE7\xF5es de cen\xE1rio e a leitura das \xE1rvores de explica\xE7\xE3o.",
    "The language reference: every construct \u2014 templates, rules, operators, aggregates, variables and types, dates, ontology, extensions \u2014 for looking things up as you write.": "A refer\xEAncia da linguagem: todas as constru\xE7\xF5es \u2014 modelos, regras, operadores, agrega\xE7\xF5es, vari\xE1veis e tipos, datas, ontologia, extens\xF5es \u2014 para consultar enquanto escreve.",
    "Larger important reasons": "Raz\xF5es importantes mais amplas",
    'When on, the important reason for a failed query lists all of the deepest failed conditions ("it is not the case that X, nor that Y, nor that Z"), truncated after the third, instead of just the first.': 'Quando ativo, a raz\xE3o importante de uma consulta falhada enumera todas as condi\xE7\xF5es falhadas mais profundas ("n\xE3o \xE9 o caso que X, nem que Y, nem que Z"), truncada ap\xF3s a terceira, em vez de apenas a primeira.',
    "Always show engine choice": "Mostrar sempre a escolha do motor",
    "Show engine choice only for non-Prolog": "Mostrar a escolha do motor apenas para n\xE3o-Prolog",
    "{n} occurrence(s); click one to go to it": "{n} ocorr\xEAncia(s); clique numa para ir at\xE9 ela",
    "This is defined in the included resource": "Isto est\xE1 definido no recurso inclu\xEDdo",
    "In the included resource": "No recurso inclu\xEDdo",
    "line": "linha",
    "rule": "regra",
    "according to": "de acordo com",
    "because": "porque",
    "at": "em",
    "Source": "Fonte",
    "Published at": "Publicado em",
    "Open original": "Abrir original",
    "The program does not say where the text of this document is": "O programa n\xE3o diz onde est\xE1 o texto deste documento",
    "Loading the document\u2026": "A carregar o documento\u2026",
    "The quoted passage was not found in this text.": "A passagem citada n\xE3o foi encontrada neste texto.",
    "Show the source": "Mostrar a fonte",
    "Show original text": "Mostrar o texto original",
    "View Original Text": "Ver o texto original",
    "Show where what is under the cursor comes from: the passage of the document it cites, or of the files the program was converted from, highlighted in the source viewer": "Mostrar de onde vem o que est\xE1 sob o cursor: a passagem do documento que cita, ou dos ficheiros de onde o programa foi convertido, destacada no visualizador",
    "Place the cursor in a Logical English program first.": "Coloque primeiro o cursor num programa de Logical English.",
    "The program could not be loaded, so no passage was looked for; these are its originals.": "N\xE3o foi poss\xEDvel carregar o programa, por isso nenhuma passagem foi procurada; estes s\xE3o os seus originais.",
    "No passage of the original was located for what is under the cursor: here is the original instead.": "N\xE3o foi localizada nenhuma passagem do original para o que est\xE1 sob o cursor: eis o original.",
    "This program keeps no original text: it cites no document whose text or address it gives, and it was not converted from another system's files (there is no sources folder beside it).": "Este programa n\xE3o guarda texto original: n\xE3o cita nenhum documento cujo texto ou endere\xE7o indique, e n\xE3o foi convertido a partir de ficheiros de outro sistema (n\xE3o h\xE1 pasta sources ao lado dele).",
    "the passage that states it": "a passagem que o afirma",
    'Where the document states this fact: the passage, or "according to \u2026", "as stated in \u2026 at \u2026"': 'Onde o documento afirma este facto: a passagem, ou "de acordo com \u2026", "conforme consta em \u2026 em \u2026"',
    "Cite the passage that states this fact": "Citar a passagem que afirma este facto",
    "Citations": "Cita\xE7\xF5es",
    "Full explanation": "Explica\xE7\xE3o completa",
    "Flip\u2026": "Inverter\u2026",
    "Which minimal change to the scenario would flip the outcome? Asks a flip query about the selected answer (or the query), as a custom query you can edit": "Que altera\xE7\xE3o m\xEDnima ao cen\xE1rio inverteria o resultado? Faz uma consulta de invers\xE3o sobre a resposta selecionada (ou a consulta), como consulta personalizada que pode editar",
    "Flip the outcome": "Inverter o resultado",
    "Flip": "Inverter",
    "The answers are the smallest sets of scenario facts to add or remove that make it so, each with the proof it then has. The flip runs on the selected scenario, as a custom query you can edit and run again.": "As respostas s\xE3o os menores conjuntos de factos do cen\xE1rio a acrescentar ou retirar para que assim seja, cada um com a prova que ent\xE3o tem. A invers\xE3o corre sobre o cen\xE1rio selecionado, como consulta personalizada que pode editar e voltar a correr.",
    "From a document": "A partir de um documento",
    "Paste or fetch the document text below: each fact will cite the passage that states it.": "Cole ou obtenha abaixo o texto do documento: cada facto citar\xE1 a passagem que o afirma.",
    "Document name, e.g. ruling NY N362700": "Nome do documento, p. ex. ruling NY N362700",
    "Address of its text: a URL, or a file beside the program": "Endere\xE7o do texto: um URL, ou um ficheiro junto ao programa",
    "Fetch text": "Obter texto",
    "Provenance": "Proveni\xEAncia",
    "New tab": "Novo separador",
    "The queries and the assistant are about this program": "As consultas e o assistente s\xE3o sobre este programa",
    "You have unsaved changes. Close this tab anyway?": "Tem altera\xE7\xF5es por guardar. Fechar este separador mesmo assim?",
    "Could not open the included resource": "N\xE3o foi poss\xEDvel abrir o recurso inclu\xEDdo",
    "Views": "Vistas",
    "Without a view": "Sem vista",
    "New case": "Novo caso",
    "The case": "O caso",
    "Judgments": "Ju\xEDzos",
    "Other facts": "Outros factos",
    "Facts": "Factos",
    "not stated": "n\xE3o indicado",
    "not met": "n\xE3o cumprido",
    "Why not": "Porque n\xE3o",
    "one of": "um de",
    "The text the model wrote:": "O texto que o modelo escreveu:",
    "No \u2014 no answers for this query.": "N\xE3o \u2014 esta consulta n\xE3o tem respostas.",
    "given": "dado que",
    "State it": "Indic\xE1-lo",
    "No answer": "Sem resposta",
    "assuming": "supondo",
    "No sections to check.": "N\xE3o h\xE1 sec\xE7\xF5es a verificar.",
    "passed": "passou",
    "failed": "falhou",
    "not reached": "n\xE3o alcan\xE7ada",
    "No cited steps.": "Nenhum passo citado.",
    "yes": "sim",
    "no": "n\xE3o",
    "No reasons to show.": "N\xE3o h\xE1 raz\xF5es a mostrar.",
    "No documents cited.": "Nenhum documento citado.",
    "What would change this?": "O que mudaria isto?",
    "Searching\u2026": "A procurar\u2026",
    "No change of up to three facts would change it.": "Nenhuma altera\xE7\xE3o de at\xE9 tr\xEAs factos o mudaria.",
    "change sets": "conjuntos de altera\xE7\xF5es",
    "Answering": "Responder",
    "to": "a",
    "None.": "Nenhum.",
    "Answer": "Resposta",
    "fails at": "falha em",
    "Run all cases": "Correr todos os casos",
    "Stop running cases": "Parar de correr os casos",
    "Stopping\u2026": "A parar\u2026",
    "Running case {i} of {n}\u2026": "A correr o caso {i} de {n}\u2026",
    "Stopped after {i} of {n} cases.": "Parado depois de {i} de {n} casos.",
    "{n} cases run.": "{n} casos corridos.",
    "Opening the view\u2026": "A abrir a vista\u2026",
    "Case": "Caso",
    "Result": "Resultado",
    "Expected": "Esperado",
    "Nothing is missing.": "N\xE3o falta nada.",
    "No fact of the case would give a result on its own.": "Nenhum facto do caso daria um resultado por si s\xF3.",
    "Yes, state it": "Sim, indic\xE1-lo",
    "Running\u2026": "A correr\u2026",
    "of at most": "de no m\xE1ximo",
    "Yes": "Sim",
    "No": "N\xE3o",
    "Not sure": "N\xE3o sei",
    "Why": "Porqu\xEA",
    "not sure": "n\xE3o sei",
    "Change an answer": "Mudar uma resposta",
    "What is missing": "O que falta",
    "Stage": "Etapa",
    "Reasons": "Raz\xF5es",
    "Compare": "Comparar",
    "Documents": "Documentos",
    "Cases": "Casos",
    "Draft": "Rascunho",
    "Find the smallest changes": "Encontrar as menores altera\xE7\xF5es",
    "No text attached to these documents: the program says where each is cited, not where its text is.": "Nenhum texto associado a estes documentos: o programa diz onde cada um \xE9 citado, n\xE3o onde est\xE1 o seu texto.",
    "Show all": "Mostrar tudo",
    "passage": "passagem",
    "passages": "passagens",
    "Generate LE view": "Gerar vista LE",
    "Draft a view for this program (docs/user/reference/language.md \xA717.10): the section that says how a screen shows it \u2014 its case facts, its result, what is shown beside it": "Esbo\xE7ar uma vista para este programa (docs/user/reference/language.md \xA717.10): a sec\xE7\xE3o que diz como um ecr\xE3 o mostra \u2014 os factos do caso, o resultado, o que se mostra ao lado",
    "The program must load without errors before a view can be drafted.": "O programa tem de carregar sem erros antes de se poder esbo\xE7ar uma vista.",
    "I drafted a view at the end of the program:": "Esbocei uma vista no fim do programa:",
    "It lists every fact a case can state as one group, and shows the result of the first query. Edit it: group the facts under titles, head the result by the value that matters, word the questions for an interview. The verifier checks what it names.": "Lista todos os factos que um caso pode afirmar num grupo e mostra o resultado da primeira consulta. Edite-a: agrupe os factos sob t\xEDtulos, encabece o resultado pelo valor que importa, redija as perguntas de uma entrevista. O verificador confere o que ela nomeia.",
    "Open the view": "Abrir a vista",
    "Refine the view section at the end of the program: group its facts under short titles, head the result by the value that matters, and add questions or a draft where they help. Use only the view sentences of docs/user/reference/language.md \xA717.10.": "Aperfei\xE7oe a sec\xE7\xE3o de vista no fim do programa: agrupe os factos sob t\xEDtulos curtos, encabece o resultado pelo valor que importa e acrescente perguntas ou um rascunho onde ajudem. Use apenas as frases de vista de docs/user/reference/language.md \xA717.10.",
    "provided that": "desde que",
    "The result holds provided that it does.": "O resultado verifica-se desde que isto se verifique.",
    "Open Executive View": "Abrir a vista executiva",
    "Run the program as its users see it, without its text: the executive view, with the program's views, in a new window": "Executar o programa como os seus utilizadores o veem, sem o texto: a vista executiva, com as vistas do programa, numa nova janela",
    "The editor's copy of this program is not in this browser: this is the program as saved.": "A c\xF3pia do editor deste programa n\xE3o est\xE1 neste navegador: este \xE9 o programa tal como foi guardado.",
    "Automatic view": "Vista autom\xE1tica",
    "Drawing the view\u2026": "A desenhar a vista\u2026",
    "No view could be drawn from this program.": "N\xE3o foi poss\xEDvel desenhar uma vista a partir deste programa.",
    "Drawn from the program itself. To change it, the LE Assistant of the editor writes it out: Generate LE view.": "Desenhada a partir do pr\xF3prio programa. Para a alterar, o Assistente LE do editor escreve-a: Gerar vista LE.",
    "Could not open": "N\xE3o foi poss\xEDvel abrir",
    "no answer from the server": "sem resposta do servidor",
    "translated from": "traduzido de",
    "fragment(s) could not be translated: they are in the program as TODO comments.": "fragmento(s) n\xE3o puderam ser traduzidos: est\xE3o no programa como coment\xE1rios TODO.",
    "Everything was translated.": "Tudo foi traduzido.",
    "What the translator did. The program is open in a new tab; save it with File > Save As.": "O que o tradutor fez. O programa est\xE1 aberto num novo separador; guarde-o com Ficheiro > Guardar como.",
    "translated on opening": "traduzido ao abrir",
    "Open a Logical English file, or a file of another system that the server has a translator for (a Solidity contract, a Miniscript policy, an Oracle Intelligent Advisor project, a Socotra product as a .zip): it is translated on opening, and what could not be translated is kept as TODO comments": "Abrir um ficheiro Logical English, ou um ficheiro de outro sistema para o qual o servidor tem um tradutor (um contrato Solidity, uma pol\xEDtica Miniscript, um projeto Oracle Intelligent Advisor, um produto Socotra em .zip): \xE9 traduzido ao abrir, e o que n\xE3o p\xF4de ser traduzido fica como coment\xE1rios TODO",
    "One of the program's scenarios as the case, or a new case to fill in": "Um dos cen\xE1rios do programa como caso, ou um caso novo para preencher",
    "The kinds of fact this group can state": "Os tipos de facto que este grupo pode afirmar",
    "Add a fact of the kind chosen": "Acrescentar um facto do tipo escolhido",
    "A group of facts, as the view names it": "Um grupo de factos, como a vista o designa",
    "The case does not state this fact: click to state it": "O caso n\xE3o afirma este facto: clique para o afirmar",
    "The case meets this section": "O caso cumpre esta sec\xE7\xE3o",
    "The case stops here: this section is not met": "O caso p\xE1ra aqui: esta sec\xE7\xE3o n\xE3o \xE9 cumprida",
    "Not reached: an earlier section stopped the case": "N\xE3o alcan\xE7ada: uma sec\xE7\xE3o anterior parou o caso",
    "Copy to the clipboard": "Copiar para a \xE1rea de transfer\xEAncia",
    "The case says nothing about this": "O caso nada diz sobre isto",
    "The case states something else": "O caso afirma outra coisa",
    "Search for the fewest facts (up to three) to add or remove that would change the result": "Procurar os menos factos (at\xE9 tr\xEAs) a acrescentar ou retirar que mudariam o resultado",
    "Run every scenario of the program through the view's question and compare with what it expects": "Correr cada cen\xE1rio do programa pela pergunta da vista e comparar com o que ele espera",
    "State this fact in the case": "Afirmar este facto no caso",
    "State the fact with this value (one the rules read)": "Afirmar o facto com este valor (um que as regras leem)",
    "State the fact, then fill in its value": "Afirmar o facto e depois preencher o seu valor",
    "Re-evaluate": "Reavaliar",
    "Work out the result again from the facts of the case as they are now": "Calcular de novo o resultado a partir dos factos do caso como est\xE3o agora",
    "automatically": "automaticamente",
    "Re-evaluate on every change, without pressing the button": "Reavaliar a cada altera\xE7\xE3o, sem carregar no bot\xE3o",
    "The case has changed: the results below are those of the case before the change.": "O caso mudou: os resultados abaixo s\xE3o os do caso antes da altera\xE7\xE3o.",
    "Changed by the last evaluation": "Mudou com a \xFAltima avalia\xE7\xE3o",
    "before the change": "antes da altera\xE7\xE3o",
    "What the result said before the case was changed": "O que o resultado dizia antes de o caso mudar",
    "Evaluating\u2026": "A avaliar\u2026",
    "Evaluated at": "Avaliado \xE0s",
    "the case as edited": "o caso como editado",
    "The facts of the case. Change a value, add or remove a fact, or pick another case; then Re-evaluate": "Os factos do caso. Mude um valor, acrescente ou retire um facto, ou escolha outro caso; depois Reavaliar",
    "The facts the result still depends on: answer them to complete the case": "Os factos de que o resultado ainda depende: responda-lhes para completar o caso",
    "The answer to the view's question for this case, worked out from the rules and the facts on the left": "A resposta \xE0 pergunta da vista para este caso, calculada a partir das regras e dos factos \xE0 esquerda",
    "The sections of the rules in order: which the case passes, and where it stops": "As sec\xE7\xF5es das regras por ordem: as que o caso passa, e onde p\xE1ra",
    "Every step of the result that cites a source, in the order of the reasoning; \xA7 opens the passage": "Cada passo do resultado que cita uma fonte, pela ordem do racioc\xEDnio; \xA7 abre a passagem",
    "The facts the result rests on; when it fails, the conditions it did not meet and why": "Os factos em que o resultado assenta; quando falha, as condi\xE7\xF5es que n\xE3o cumpriu e porqu\xEA",
    "The smallest changes to the facts of the case that would change the result": "As menores altera\xE7\xF5es aos factos do caso que mudariam o resultado",
    "Further answers about this case, one row per answer": "Outras respostas sobre este caso, uma linha por resposta",
    "The same question asked of other scenarios of the program": "A mesma pergunta feita a outros cen\xE1rios do programa",
    "The documents the result cites, with the cited passages marked": "Os documentos que o resultado cita, com as passagens citadas marcadas",
    "Every scenario of the program run through the view's question, beside the answer the scenario expects": "Cada cen\xE1rio do programa passado pela pergunta da vista, ao lado da resposta que o cen\xE1rio espera",
    "A text filled in from the result, to copy into a letter or a note": "Um texto preenchido a partir do resultado, para copiar para uma carta ou nota",
    "Run in LPS": "Executar em LPS",
    "Legal View": "Vista jur\xEDdica",
    "Legal View of This LPS Program": "Vista jur\xEDdica deste programa LPS",
    "This is an LPS program: it runs in time, one event after another, instead of answering queries.": "Este \xE9 um programa LPS: corre no tempo, um evento ap\xF3s outro, em vez de responder a consultas.",
    "Run this LPS program (the target language is: lps) in time with the LPS engine, in a new window: its timeline, state changes and explanations": "Executar este programa LPS (a linguagem alvo \xE9: lps) no tempo com o motor LPS, numa nova janela: a sua linha do tempo, mudan\xE7as de estado e explica\xE7\xF5es",
    "The legal view of this LPS program: who may do what, when, and with which effect \u2014 each action's integrity constraints as one permission rule, each causal law as an effect \u2014 an ordinary Logical English program, opened in a new tab with the program's own calls as queries": "A vista jur\xEDdica deste programa LPS: quem pode fazer o qu\xEA, quando e com que efeito \u2014 as restri\xE7\xF5es de integridade de cada a\xE7\xE3o como uma regra de permiss\xE3o, cada lei causal como um efeito \u2014 um programa Logical English comum, aberto num novo separador com as chamadas do pr\xF3prio programa como consultas",
    "The legal view of this LPS program could not be drawn.": "N\xE3o foi poss\xEDvel tirar a vista jur\xEDdica deste programa LPS.",
    "What kind of thing each thing of the case is. They stay in the case as they are.": "O tipo de cada coisa do caso. Ficam no caso tal como est\xE3o.",
    "Also stated": "Tamb\xE9m afirmado",
    "Some facts of the case cannot be read by the rules as written: the result may be wrong.": "Alguns factos do caso n\xE3o podem ser lidos pelas regras tal como est\xE3o escritos: o resultado pode estar errado.",
    "A value is written in a form the rules never read at that place (a number in quotes, a near miss of a value they read). Correct it and Re-evaluate.": "Um valor est\xE1 escrito numa forma que as regras nunca leem nessa posi\xE7\xE3o (um n\xFAmero entre aspas, um valor quase igual a um que leem). Corrija-o e Reavalie.",
    "The view flags the case when": "A vista assinala o caso quando",
    "The result has more answers than are shown": "O resultado tem mais respostas do que as mostradas",
    "Thinking\u2026": "A pensar\u2026",
    "Only the questions the result can still depend on are asked": "S\xF3 se fazem as perguntas de que o resultado ainda pode depender",
    "The value, as the rules read it": "O valor, tal como as regras o leem",
    "Next": "Seguinte",
    "State this value in the case and go on": "Afirmar este valor no caso e continuar",
    "Not known": "Desconhecido",
    "Leave this fact unstated": "Deixar este facto por afirmar",
    "Take back the last answer": "Retirar a \xFAltima resposta",
    "Tests of": "Testes de",
    "Running the tests\u2026": "A executar os testes\u2026",
    "only those that did not pass": "s\xF3 os que n\xE3o passaram",
    "(no answers)": "(sem respostas)",
    "Hide the tests that passed": "Esconder os testes que passaram",
    "errors": "erros",
    "tests": "testes",
    'This program has no tests: a scenario states them with "<query> expects answers [...]".': 'Este programa n\xE3o tem testes: um cen\xE1rio declara-os com "<consulta> espera respostas [...]".',
    "Got": "Obtido",
    "Select this scenario and query in the query panel": "Selecionar este cen\xE1rio e esta consulta no painel de consultas",
    "unknowns": "desconhecidos",
    "Run the Program's Tests\u2026": "Executar os Testes do Programa\u2026",
    'Run every expectation of the program (the "expects answers" lines of its scenarios) and list each with its outcome: passed, or what was expected and what came instead. A click on a row selects its scenario and query.': 'Executar cada expectativa do programa (as linhas "espera respostas" dos seus cen\xE1rios) e listar cada uma com o seu resultado: passou, ou o que se esperava e o que veio em vez disso. Um clique numa linha seleciona o seu cen\xE1rio e consulta.',
    "A new tab with an empty Logical English program": "Um novo separador com um programa Logical English vazio",
    "Open a copy of a Logical English program published at a web address; its includes and cited documents resolve relative to that address": "Abrir uma c\xF3pia de um programa Logical English publicado num endere\xE7o web; as inclus\xF5es e os documentos citados resolvem-se relativamente a esse endere\xE7o",
    "Translate a file of another system into Logical English \u2014 deterministically, no LLM \u2014 and open the result in a new tab: what could not be translated is kept as TODO comments, and the file itself stays beside the program (File > Show the Original)": "Traduzir um ficheiro de outro sistema para Logical English \u2014 de forma determin\xEDstica, sem LLM \u2014 e abrir o resultado num novo separador: o que n\xE3o p\xF4de ser traduzido fica como coment\xE1rios TODO, e o pr\xF3prio ficheiro fica ao lado do programa (Ficheiro > Mostrar o original)",
    "Import from Another System\u2026": "Importar de outro sistema\u2026",
    "Open a copy of one of the example programs this server keeps: your changes do not touch the server's file": "Abrir uma c\xF3pia de um dos programas de exemplo deste servidor: as suas altera\xE7\xF5es n\xE3o tocam no ficheiro do servidor",
    "Save the active program to the file it was opened from": "Guardar o programa ativo no ficheiro de onde foi aberto",
    "Save the active program under a new name": "Guardar o programa ativo com um novo nome",
    "Show the files this program was converted from (another system's rules, contract or product), kept in the sources folder beside it, in the source viewer": "Mostrar no visualizador os ficheiros de onde este programa foi convertido (regras, contrato ou produto de outro sistema), guardados na pasta sources ao lado dele",
    "Show the Original\u2026": "Mostrar o original\u2026",
    "Cut the selection to the clipboard": "Cortar a sele\xE7\xE3o para a \xE1rea de transfer\xEAncia",
    "Copy the selection to the clipboard": "Copiar a sele\xE7\xE3o para a \xE1rea de transfer\xEAncia",
    "Paste the clipboard at the cursor": "Colar a \xE1rea de transfer\xEAncia no cursor",
    "Find text in the program (Ctrl/Cmd+F)": "Procurar texto no programa (Ctrl/Cmd+F)",
    "Find text and replace it": "Procurar texto e substitu\xED-lo",
    "Edit the program's scenarios in a form: each fact from one of the program's templates, one field per placeholder": "Editar os cen\xE1rios do programa num formul\xE1rio: cada facto a partir de um dos modelos do programa, um campo por lacuna",
    "Build or edit the program's queries in a form, from its templates, joined with and / or and negated with not": "Construir ou editar as consultas do programa num formul\xE1rio, a partir dos seus modelos, unidas com e / ou e negadas com n\xE3o",
    "Fold every rule and section to its first line, to see the outline": "Dobrar cada regra e sec\xE7\xE3o na sua primeira linha, para ver o esquema",
    "Unfold everything folded": "Desdobrar tudo o que est\xE1 dobrado",
    "Light text on a dark background": "Texto claro sobre fundo escuro",
    "Dark text on a light background": "Texto escuro sobre fundo claro",
    "Maximum contrast, for low vision or bright rooms": "Contraste m\xE1ximo, para baixa vis\xE3o ou salas claras",
    "Smaller editor text": "Texto do editor mais pequeno",
    "Medium editor text": "Texto do editor m\xE9dio",
    "Larger editor text": "Texto do editor maior",
    "Number the steps of an explanation hierarchically (1, 1.1, 1.2, \u2026)": "Numerar os passos de uma explica\xE7\xE3o hierarquicamente (1, 1.1, 1.2, \u2026)",
    "The API keys of the LLM providers, and the models the assistant uses (kept in this browser)": "As chaves de API dos fornecedores de LLM e os modelos que o assistente usa (guardados neste navegador)",
    "How explanations are shown: the prefix of failed steps, per-rule failure detail, repeated explanations, important reasons": "Como as explica\xE7\xF5es s\xE3o mostradas: o prefixo dos passos falhados, o detalhe das falhas por regra, as explica\xE7\xF5es repetidas, as raz\xF5es importantes",
    "Copy this answer's text to the clipboard": "Copiar o texto desta resposta para a \xE1rea de transfer\xEAncia",
    "This step is explained in full elsewhere in the explanation (repeats are hidden): go there": "Este passo \xE9 explicado por inteiro noutro ponto da explica\xE7\xE3o (as repeti\xE7\xF5es est\xE3o escondidas): ir para l\xE1",
    "Copy the explanation, as indented text, to the clipboard": "Copiar a explica\xE7\xE3o, como texto indentado, para a \xE1rea de transfer\xEAncia",
    "Copy the explanation as a Mermaid flowchart, to paste into Markdown or a Mermaid editor": "Copiar a explica\xE7\xE3o como fluxograma Mermaid, para colar em Markdown ou num editor Mermaid",
    "Open the explanation at the reason that weighs most for this answer": "Abrir a explica\xE7\xE3o na raz\xE3o que mais pesa nesta resposta",
    "Walk through the explanation one reason at a time, strongest first: answer Yes or Not yet, and it goes deeper only where needed (a separate window)": "Percorrer a explica\xE7\xE3o uma raz\xE3o de cada vez, a mais forte primeiro: responda Sim ou Ainda n\xE3o, e s\xF3 aprofunda onde \xE9 preciso (numa janela \xE0 parte)",
    "This server has no translator from another system.": "Este servidor n\xE3o tem tradutor de outro sistema.",
    "No original is kept for this program: it was not converted from another system's files (there is no sources folder beside it).": "N\xE3o h\xE1 original guardado para este programa: n\xE3o foi convertido a partir de ficheiros de outro sistema (n\xE3o h\xE1 pasta sources ao lado dele).",
    "The original files this program was converted from": "Os ficheiros originais de onde este programa foi convertido",
    "Open it in the source viewer": "Abri-lo no visualizador de fontes",
    "The legal view is drawn from an LPS program: this document does not declare the target language lps (or does not load).": "A vista jur\xEDdica \xE9 tirada de um programa LPS: este documento n\xE3o declara a linguagem alvo lps (ou n\xE3o carrega).",
    "Export to Another System\u2026": "Exportar para outro sistema\u2026",
    "Write this program in another system's format \u2014 deterministically, no LLM \u2014 with an exporter the server has for it (for instance a Bitcoin spending policy as a Miniscript policy): the result is shown to copy or save, with links to a public sandbox where there is one": "Escrever este programa no formato de outro sistema \u2014 de forma determin\xEDstica, sem LLM \u2014 com um exportador que o servidor tenha para ele (por exemplo uma pol\xEDtica de gasto Bitcoin como pol\xEDtica Miniscript): o resultado \xE9 mostrado para copiar ou guardar, com liga\xE7\xF5es para uma sandbox p\xFAblica quando existe",
    "Exported as": "Exportado como",
    "Copy the exported text to the clipboard": "Copiar o texto exportado para a \xE1rea de transfer\xEAncia",
    "Save\u2026": "Guardar\u2026",
    "Save the exported text as a file": "Guardar o texto exportado num ficheiro",
    "Open in a new tab": "Abrir num novo separador",
    "Could not export": "N\xE3o foi poss\xEDvel exportar",
    "No exporter on this server can write this program in another system's format.": "Nenhum exportador deste servidor consegue escrever este programa no formato de outro sistema.",
    "Export this program as": "Exportar este programa como",
    "Not translated to": "N\xE3o traduzido para",
    "Go to this line": "Ir para esta linha",
    "Feedback": "Coment\xE1rios",
    "Report a problem or send feedback": "Comunicar um problema ou enviar coment\xE1rios",
    "Description": "Descri\xE7\xE3o",
    "What happened? What did you expect?": "O que aconteceu? O que esperava?",
    "Email": "Email",
    "Thank you for your feedback!": "Obrigado pelos seus coment\xE1rios!",
    "(required)": "(obrigat\xF3rio)",
    "reference": "refer\xEAncia",
    "warnings guide": "guia dos avisos",
    "Help: running queries, scenarios and the engines": "Ajuda: executar consultas, cen\xE1rios e os motores",
    "Step over": "Saltar por cima",
    "Step over (F10) \u2014 advance to the next goal at this level or above, without stopping inside the goals the current one calls.": "Saltar por cima (F10) \u2014 avan\xE7a at\xE9 ao pr\xF3ximo objetivo a este n\xEDvel ou acima, sem parar dentro dos objetivos que o atual chama.",
    "Breakpoint": "Ponto de paragem",
    "The query did not finish within {n} seconds and was stopped: a rule may loop, or the search may be too large.": "A consulta n\xE3o terminou em {n} segundos e foi parada: uma regra pode estar em ciclo, ou a pesquisa ser grande demais.",
    "Search the documentation": "Pesquisar a documenta\xE7\xE3o",
    "Search": "Pesquisar",
    "Search the documentation\u2026": "Pesquisar a documenta\xE7\xE3o\u2026",
    "Search the text of every document of this documentation (words that must all occur, or a phrase in quotes); right-click in the program for the documentation about what is under the cursor": "Pesquisar o texto de todos os documentos desta documenta\xE7\xE3o (palavras que t\xEAm de ocorrer todas, ou uma frase entre aspas); clique com o bot\xE3o direito no programa para a documenta\xE7\xE3o sobre o que est\xE1 sob o cursor",
    "Documentation for this": "Documenta\xE7\xE3o sobre isto",
    "Documentation for \u201C{w}\u201D": "Documenta\xE7\xE3o sobre \u201C{w}\u201D",
    "Documentation for \u201C{w}\u201D, a keyword": "Documenta\xE7\xE3o sobre \u201C{w}\u201D, uma palavra-chave",
    "Documentation for \u201C{w}\u201D, {what}": "Documenta\xE7\xE3o sobre \u201C{w}\u201D, {what}",
    "a TODO comment": "um coment\xE1rio TODO",
    "a comment": "um coment\xE1rio",
    "a string": "uma cadeia de caracteres",
    "a date": "uma data",
    "a number": "um n\xFAmero",
    "a variable": "uma vari\xE1vel",
    "a word of a template": "uma palavra de um modelo",
    "an operator": "um operador",
    "Other systems: importing and exporting": "Outros sistemas: importar e exportar",
    "The map of every system Logical English translates from or to, how opening another system's file, Show the Original and exporting work, and the refusals.": "O mapa de todos os sistemas de e para os quais o Logical English traduz, como funcionam abrir o ficheiro de outro sistema, Mostrar o Original e exportar, e as recusas.",
    "Other systems: import and export": "Outros sistemas: importar e exportar",
    "The map of the integrations with other rule and contract systems, and a document for each.": "O mapa das integra\xE7\xF5es com outros sistemas de regras e de contratos, e um documento para cada um.",
    "Start here: a hands-on tutorial that builds small programs \u2014 a tea party, a flying dragon, a slice of British nationality law, a tea shop \u2014 teaching how to write, query, test and debug LE in the editor, then citations, views and a second engine.": "Comece aqui: um tutorial pr\xE1tico que constr\xF3i pequenos programas \u2014 um ch\xE1, um drag\xE3o que voa, um peda\xE7o da lei da nacionalidade brit\xE2nica, uma casa de ch\xE1 \u2014 e ensina a escrever, consultar, testar e depurar LE no editor, e depois cita\xE7\xF5es, vistas e um segundo motor.",
    "A hands-on tutorial: write, query, test and debug small LE programs.": "Um tutorial pr\xE1tico: escrever, consultar, testar e depurar pequenos programas LE.",
    "MENU LANGUAGE": "IDIOMA DOS MENUS",
    "The language of the menus, buttons and messages. The language of a program is set by the program's own first sentence, not here.": "O idioma dos menus, bot\xF5es e mensagens. O idioma de um programa \xE9 definido pela primeira frase do pr\xF3prio programa, n\xE3o aqui.",
    "Show the menus, buttons and messages in this language (the page reloads)": "Mostrar os menus, bot\xF5es e mensagens neste idioma (a p\xE1gina \xE9 recarregada)",
    "Copy the web address of this folder": "Copiar o endere\xE7o web desta pasta",
    "(guide)": "(guia)",
    "Logical English in other languages": "Logical English noutras l\xEDnguas",
    "Writing programs in Portuguese, Spanish, French, Italian or German, and choosing the language of the menus.": "Escrever programas em portugu\xEAs, espanhol, franc\xEAs, italiano ou alem\xE3o, e escolher o idioma dos menus.",
    "About this folder": "Sobre esta pasta",
    "Copy the web address of this README": "Copiar o endere\xE7o web deste README",
    "Sign in with Google": "Iniciar sess\xE3o com Google",
    "Sign in with GitHub": "Iniciar sess\xE3o com GitHub",
    "Or, with an account we created for you:": "Ou, com uma conta que cri\xE1mos para si:",
    "Anybody may sign in with Google or GitHub. A licence is attached to the email address of the account.": "Qualquer pessoa pode iniciar sess\xE3o com Google ou GitHub. Uma licen\xE7a fica associada ao endere\xE7o de email da conta.",
    "Signing in is not available on this server.": "Este servidor n\xE3o oferece in\xEDcio de sess\xE3o.",
    "Search the examples": "Pesquisar os exemplos",
    "search \u2014 a few words, or a phrase in quotes": "pesquisa \u2014 algumas palavras, ou uma frase entre aspas",
    "in names": "nos nomes",
    "in templates": "nos modelos",
    "in the text": "no texto",
    "everywhere": "em todo o lado",
    "No example matches the search.": "Nenhum exemplo corresponde \xE0 pesquisa.",
    "Where to search: the names of the programs, their templates (the declaration sections), the whole text, or all three": "Onde pesquisar: os nomes dos programas, os seus modelos (as sec\xE7\xF5es de declara\xE7\xF5es), o texto completo, ou os tr\xEAs",
    "Open": "Abrir",
    "Type a few words to search the examples.": "Escreva algumas palavras para pesquisar os exemplos.",
    "The search failed.": "A pesquisa falhou.",
    "Waiting for the editor...": "\xC0 espera do editor...",
    "No editor answered. Open the Source Graph from the editor: Misc > View Source Graph.": "Nenhum editor respondeu. Abra o grafo do programa a partir do editor: Diversos > Ver grafo do programa.",
    "Loading the program...": "A carregar o programa...",
    "The server no longer has the program loaded. Loading it again...": "O servidor j\xE1 n\xE3o tem o programa carregado. A carreg\xE1-lo de novo...",
    "The server could not build the graph: ": "O servidor n\xE3o conseguiu construir o grafo: ",
    "unexpected reply": "resposta inesperada",
    "The program has nothing to show: no templates, rules, facts, scenarios or queries.": "O programa n\xE3o tem nada para mostrar: nem modelos, nem regras, nem factos, nem cen\xE1rios, nem consultas.",
    "Could not reach the server to build the graph.": "N\xE3o foi poss\xEDvel contactar o servidor para construir o grafo.",
    "The program could not be loaded: ": "N\xE3o foi poss\xEDvel carregar o programa: ",
    "LE Contract Assistant": "LE Contract Assistant",
    "The LE Contract Assistant needs the LE Contract Assistant licence.": "O LE Contract Assistant requer a licen\xE7a LE Contract Assistant.",
    "It writes the first draft of a Logical English program from a contract, its schedules and its cases.": "Escreve o primeiro rascunho de um programa em Logical English a partir de um contrato, das suas condi\xE7\xF5es particulares e dos seus casos.",
    "Sign in with an account that holds the licence": "Inicie sess\xE3o com uma conta que tenha a licen\xE7a",
    "Write to support@logicalcontracts.com to ask for one.": "Escreva para support@logicalcontracts.com para pedir uma.",
    "The LE Contract Assistant is not installed on this server.": "O LE Contract Assistant n\xE3o est\xE1 instalado neste servidor.",
    "It is a licensed product of Logical Contracts (the LE Contract Assistant licence).": "\xC9 um produto licenciado da Logical Contracts (a licen\xE7a LE Contract Assistant).",
    "Smart editing": "Edi\xE7\xE3o inteligente",
    "While you type a rule, a scenario or a query, offer the rest of the sentence from the program's templates (Tab moves between its places), and the section headings at the margin. Off: the editor offers only the words already in the document.": "Enquanto escreve uma regra, um cen\xE1rio ou uma consulta, prop\xF5e o resto da frase a partir dos modelos do programa (Tab passa de um lugar ao seguinte) e, na margem, os t\xEDtulos das sec\xE7\xF5es. Desligada: o editor prop\xF5e apenas as palavras que j\xE1 est\xE3o no documento.",
    "The question this view answers: the program has several, and says nothing of which matters most": "A pergunta a que esta vista responde: o programa tem v\xE1rias e n\xE3o diz qual importa mais",
    "case {i} of {n}": "caso {i} de {n}",
    "covered by scenario {s}": "coberto pelo cen\xE1rio {s}",
    "no scenario covers this case": "nenhum cen\xE1rio cobre este caso",
    "Add as scenario": "Adicionar como cen\xE1rio",
    "Add to the program a scenario that meets this case": "Adicionar ao programa um cen\xE1rio que cumpre este caso",
    "These are the answers found before the query was interrupted. There may be more.": "Estas s\xE3o as respostas encontradas antes de a consulta ser interrompida. Pode haver mais.",
    "These are the answers found within {n} seconds, when the query was stopped. There may be more.": "Estas s\xE3o as respostas encontradas em {n} segundos, quando a consulta foi parada. Pode haver mais.",
    "Keep going": "Continuar",
    "Run the query again, with {n} seconds to find the answers.": "Correr a consulta de novo, com {n} segundos para encontrar as respostas.",
    'This program is large. To answer in time, the explanations leave out why each condition of the form "it is not the case that ..." holds.': 'Este programa \xE9 grande. Para responder a tempo, as explica\xE7\xF5es n\xE3o mostram porque \xE9 que cada condi\xE7\xE3o da forma "n\xE3o \xE9 o caso que ..." se verifica.',
    "Show the Ledger\u2026": "Mostrar o registo\u2026",
    "Show the ledger of a program translated from another system: for each element of the source, whether it was translated with its meaning unchanged, with a change of meaning (and why), or not at all": "Mostrar o registo de um programa traduzido de outro sistema: para cada elemento da origem, se foi traduzido sem mudan\xE7a de significado, com uma mudan\xE7a de significado (e porqu\xEA), ou n\xE3o foi traduzido",
    "Show the Ledger": "Mostrar o registo",
    "This program has no ledger: it was not translated from another system, or the translation was made more than a day ago and was not saved with its ledger.": "Este programa n\xE3o tem registo: n\xE3o foi traduzido de outro sistema, ou a tradu\xE7\xE3o foi feita h\xE1 mais de um dia e n\xE3o foi guardada com o seu registo.",
    "Save the Ledger": "Guardar o registo",
    "Save the ledger as a file on your computer, beside the program": "Guardar o registo como ficheiro no seu computador, ao lado do programa",
    "Open the ledger": "Abrir o registo",
    "The ledger says, for each element of the source, whether it was translated with its meaning unchanged, with a change of meaning (and why), or not at all. File > Show the Ledger opens it later.": "O registo diz, para cada elemento da origem, se foi traduzido sem mudan\xE7a de significado, com uma mudan\xE7a de significado (e porqu\xEA), ou n\xE3o foi traduzido. Ficheiro > Mostrar o registo abre-o mais tarde.",
    "The server has a key: enter yours to use it instead": "O servidor tem uma chave: introduza a sua para a usar em vez dela",
    "The server's key serves only these models:": "A chave do servidor serve apenas estes modelos:",
    "Without a key of your own, the server's key is used, within the server's limits. With your own key, there is no limit.": "Sem uma chave sua, \xE9 usada a chave do servidor, dentro dos limites do servidor. Com a sua pr\xF3pria chave, n\xE3o h\xE1 limite.",
    "This server has no language-model keys of its own.": "Este servidor n\xE3o tem chaves pr\xF3prias de modelos de linguagem.",
    "To use the assistants, enter a key of your own below.": "Para usar os assistentes, introduza abaixo uma chave sua.",
    "The server has used all the money it may spend on language models for now.": "O servidor j\xE1 gastou todo o dinheiro que pode gastar em modelos de linguagem por agora.",
    "Without a key of your own, the assistants can use the server's keys with these models:": "Sem uma chave sua, os assistentes podem usar as chaves do servidor com estes modelos:",
    "Without a key of your own, the assistants can use the server's keys with all the models of these providers:": "Sem uma chave sua, os assistentes podem usar as chaves do servidor com todos os modelos destes fornecedores:",
    "The server's keys have limits.": "As chaves do servidor t\xEAm limites.",
    "With a key of your own, you can use every model of its provider, without limits.": "Com uma chave sua, pode usar todos os modelos do seu fornecedor, sem limites.",
    "your key": "a sua chave",
    "the server's key": "a chave do servidor",
    "needs your key": "precisa da sua chave",
    "This model needs a key of your own for its provider.": "Este modelo precisa de uma chave sua do fornecedor dele.",
    "Enter your key to continue": "Introduza a sua chave para continuar",
    "The server's key cannot be used now: enter yours to continue.": "A chave do servidor n\xE3o pode ser usada agora: introduza a sua para continuar.",
    "Enter a key of your own in Misc \u25B8 API Keys & Assistant Settings.": "Introduza uma chave sua em Diversos \u25B8 Chaves de API e defini\xE7\xF5es do assistente.",
    "The assistant checked a changed version of the program, but did not save it.": "O assistente verificou uma vers\xE3o alterada do programa, mas n\xE3o a guardou.",
    "Put that version in the editor": "P\xF4r essa vers\xE3o no editor",
    "Find Cases": "Procurar casos",
    "Find cases": "Procurar casos",
    "Which cases make it the case that\u2026": "Que casos fazem com que\u2026",
    "Is there a case in which\u2026": "H\xE1 algum caso em que\u2026",
    "Search every case the program allows, not only its scenarios: the cases in which a sentence holds, or one case that breaks a property (language reference \xA717.11)": "Procura todos os casos que o programa permite, n\xE3o s\xF3 os seus cen\xE1rios: os casos em que uma frase \xE9 verdadeira, ou um caso que viola uma propriedade (refer\xEAncia da linguagem \xA717.11)",
    "List every case in which a sentence holds: what a scenario would have to say, and not say, for it to hold, with the scenarios of the program that meet each case": "Lista todos os casos em que uma frase \xE9 verdadeira: o que um cen\xE1rio teria de dizer, e n\xE3o dizer, para que seja verdadeira, com os cen\xE1rios do programa que satisfazem cada caso",
    "Look for one case in which a sentence holds, for example a case that breaks a property of the program. The answer is the case, or the statement that there is no such case": "Procura um caso em que uma frase \xE9 verdadeira, por exemplo um caso que viola uma propriedade do programa. A resposta \xE9 o caso, ou a declara\xE7\xE3o de que n\xE3o h\xE1 tal caso",
    'Write the sentence as a condition of a rule, for example "a person gets rent support". Each answer is one case in which the sentence holds: what a scenario must say, and must not say. The answer also names the scenarios of the program that meet the case.': 'Escreva a frase como uma condi\xE7\xE3o de uma regra, por exemplo "a person gets rent support". Cada resposta \xE9 um caso em que a frase \xE9 verdadeira: o que um cen\xE1rio tem de dizer, e n\xE3o pode dizer. A resposta tamb\xE9m indica os cen\xE1rios do programa que satisfazem o caso.',
    'Write the sentence as a condition of a rule, for example "a person is eligible and the person is excluded". To check a property, write what breaks the property. The answer is a case in which the sentence holds, or the statement that there is no such case.': 'Escreva a frase como uma condi\xE7\xE3o de uma regra, por exemplo "a person is eligible and the person is excluded". Para verificar uma propriedade, escreva o que a viola. A resposta \xE9 um caso em que a frase \xE9 verdadeira, ou a declara\xE7\xE3o de que n\xE3o h\xE1 tal caso.',
    "The search runs as a custom query that you can change and run again.": "A procura corre como uma consulta personalizada que pode alterar e voltar a correr.",
    "Save as a Readable Document\u2026": "Guardar como documento leg\xEDvel\u2026",
    "Save as a Readable Document": "Guardar como documento leg\xEDvel",
    "Make a document of this program for a person to read without the editor \u2014 every statement exactly as written, each sentence linked to where it is defined, with contents and an index of the templates \u2014 and open or save it as a web page, a PDF, a Word document or Markdown. The comments are left out unless you include them": "Fazer um documento deste programa para uma pessoa ler sem o editor \u2014 cada afirma\xE7\xE3o exatamente como est\xE1 escrita, cada frase ligada ao s\xEDtio onde \xE9 definida, com \xEDndice e um \xEDndice remissivo dos modelos \u2014 e abri-lo ou guard\xE1-lo como p\xE1gina web, PDF, documento Word ou Markdown. Os coment\xE1rios ficam de fora, a n\xE3o ser que os inclua",
    "A document of the program for a person to read without the editor: every statement exactly as written, with contents, links from each sentence to where it is defined, and an index of the templates.": "Um documento do programa para uma pessoa ler sem o editor: cada afirma\xE7\xE3o exatamente como est\xE1 escrita, com \xEDndice, liga\xE7\xF5es de cada frase ao s\xEDtio onde \xE9 definida e um \xEDndice remissivo dos modelos.",
    "Web page (HTML)": "P\xE1gina web (HTML)",
    "PDF (printed from the browser)": "PDF (impresso a partir do navegador)",
    "Word (.docx)": "Word (.docx)",
    "Markdown": "Markdown",
    "Format": "Formato",
    "Style": "Estilo",
    "Comments": "Coment\xE1rios",
    "Plain": "Simples",
    "Compact": "Compacto",
    "Legal": "Jur\xEDdico",
    "Colourful": "Colorido",
    "Editor colours": "Cores do editor",
    "How the web page looks when it opens. The page has a menu to change the style.": "O aspeto da p\xE1gina web quando abre. A p\xE1gina tem um menu para mudar o estilo.",
    "Include the comments of the program": "Incluir os coment\xE1rios do programa",
    "The comments are the author's notes and can be private, so they are left out unless you include them. A comment that starts with Copyright, Licence or Disclaimer is a notice: it is always kept, at the start of the document.": "Os coment\xE1rios s\xE3o notas do autor e podem ser privados, por isso ficam de fora, a n\xE3o ser que os inclua. Um coment\xE1rio que come\xE7a por Copyright, Licen\xE7a ou Aviso \xE9 um aviso: fica sempre, no in\xEDcio do documento.",
    "Open the document in a new tab of the browser": "Abrir o documento num novo separador do navegador",
    "Save the document as a file on your computer": "Guardar o documento como ficheiro no seu computador",
    "Making the document\u2026": "A fazer o documento\u2026",
    'The document opens in a new tab with the print dialog: choose "Save as PDF" there.': 'O documento abre num novo separador com o di\xE1logo de impress\xE3o: escolha a\xED "Guardar como PDF".',
    "Untitled program": "Programa sem t\xEDtulo",
    "Knowledge base": "Base de conhecimento",
    "Included resources": "Recursos inclu\xEDdos",
    "Services": "Servi\xE7os",
    "Kinds of things": "Tipos de coisas",
    "Fluents": "Fluentes",
    "Events": "Eventos",
    "Actions": "A\xE7\xF5es",
    "Constants": "Constantes",
    "Functions": "Fun\xE7\xF5es",
    "Decision table": "Tabela de decis\xE3o",
    "View": "Vista",
    "Cells of a service": "C\xE9lulas de um servi\xE7o",
    "Section": "Sec\xE7\xE3o",
    "A program in Logical English": "Um programa em Portugu\xEAs L\xF3gico",
    "A program in Logical English for LPS (Logic Production System)": "Um programa em Portugu\xEAs L\xF3gico para LPS (Logic Production System)",
    "Contents": "\xCDndice",
    "Notices": "Avisos",
    "Index of templates": "\xCDndice dos modelos",
    "Each template of the program, with the number of the statement that declares it, the statements that define it, and the statements that use it.": "Cada modelo do programa, com o n\xFAmero da afirma\xE7\xE3o que o declara, as afirma\xE7\xF5es que o definem e as afirma\xE7\xF5es que o usam.",
    "declared in": "declarado em",
    "defined in": "definido em",
    "also defined in": "tamb\xE9m definido em",
    "used in": "usado em",
    "not defined by a rule": "n\xE3o definido por uma regra",
    "The comments of the program are not shown.": "Os coment\xE1rios do programa n\xE3o s\xE3o mostrados.",
    "The comments of the program are shown in grey.": "Os coment\xE1rios do programa s\xE3o mostrados a cinzento.",
    "Print or save as PDF": "Imprimir ou guardar como PDF",
    "How to read this document": "Como ler este documento",
    "This document is the program, word for word. Each numbered statement is one statement of the program.": "Este documento \xE9 o programa, palavra por palavra. Cada afirma\xE7\xE3o numerada \xE9 uma afirma\xE7\xE3o do programa.",
    "Words of Logical English itself, such as if, and, or": "Palavras da pr\xF3pria linguagem, como se, e, ou",
    "The words of a template: select them to go to where the sentence is defined": "As palavras de um modelo: selecione-as para ir ao s\xEDtio onde a frase \xE9 definida",
    "The words of a template where a rule or a fact defines it": "As palavras de um modelo onde uma regra ou um facto o define",
    "A variable: it stands for any thing of its kind": "Uma vari\xE1vel: representa qualquer coisa do seu tipo",
    "A value: one fixed thing, number or text": "Um valor: uma coisa, n\xFAmero ou texto fixo",
    "A place of a template, which a sentence fills": "Um lugar de um modelo, que uma frase preenche",
    "Template": "Modelo",
    "Fluent": "Fluente",
    "Event": "Evento",
    "Action": "A\xE7\xE3o",
    "Constant": "Constante",
    "Function": "Fun\xE7\xE3o",
    "Rule": "Regra",
    "Fact": "Facto",
    "Causal law": "Lei causal",
    "Reactive rule": "Regra reativa",
    "Constraint": "Restri\xE7\xE3o",
    "Initial state": "Estado inicial",
    "Goal": "Objetivo",
    "Setting": "Defini\xE7\xE3o",
    "Expected answers": "Respostas esperadas",
    "Fact of the scenario": "Facto do cen\xE1rio",
    "Included resource": "Recurso inclu\xEDdo",
    "Service": "Servi\xE7o",
    "Sentence of a view": "Frase de uma vista",
    "Kind of thing": "Tipo de coisa",
    "Statement": "Afirma\xE7\xE3o",
    "Comment": "Coment\xE1rio",
    "Made from {name} on {date}.": "Feito a partir de {name} em {date}.",
    "The server did not answer, so the document was not made. Try again.": "O servidor n\xE3o respondeu, por isso o documento n\xE3o foi feito. Tente novamente.",
    "Copy link": "Copiar liga\xE7\xE3o",
    "The link opens the document only for people who are signed in to this server; anybody else is asked to sign in first.": "A liga\xE7\xE3o s\xF3 abre o documento para quem tem sess\xE3o iniciada neste servidor; os outros t\xEAm primeiro de iniciar sess\xE3o.",
    "It shows the program as the server keeps it, without your unsaved changes.": "Mostra o programa como o servidor o guarda, sem as suas altera\xE7\xF5es por guardar.",
    "Link copied.": "Liga\xE7\xE3o copiada.",
    "This version of the editor runs in the browser and has no server, so a document has no address to share.": "Esta vers\xE3o do editor funciona no navegador e n\xE3o tem servidor, por isso um documento n\xE3o tem endere\xE7o para partilhar.",
    "Only a program that the server keeps has a link: open the program from the server's examples.": "S\xF3 um programa que o servidor guarda tem liga\xE7\xE3o: abra o programa a partir dos exemplos do servidor.",
    "Copy the address of this document, to send to somebody. It opens only for people who are signed in to this server.": "Copiar o endere\xE7o deste documento, para o enviar a algu\xE9m. S\xF3 abre para quem tem sess\xE3o iniciada neste servidor.",
    "The server did not answer. Check the connection and try again.": "O servidor n\xE3o respondeu. Verifique a liga\xE7\xE3o e tente novamente.",
    "1 fact in the program": "1 facto no programa",
    "All the scenarios": "Todos os cen\xE1rios",
    "As a hierarchy: each box is below or after the boxes that use it": "Como hierarquia: cada caixa fica abaixo ou depois das caixas que a usam",
    "As a network: boxes that are connected come near each other": "Como rede: as caixas ligadas ficam perto umas das outras",
    'Below each condition, show in how many scenarios the condition is true (for example, "held in 2 of 5").': 'Por baixo de cada condi\xE7\xE3o, mostrar em quantos cen\xE1rios a condi\xE7\xE3o \xE9 verdadeira (por exemplo, "verdadeira em 2 de 5").',
    "Building the tree and running the scenarios...": "A construir a \xE1rvore e a correr os cen\xE1rios...",
    "CALCULATION OR COMPARISON": "C\xC1LCULO OU COMPARA\xC7\xC3O",
    "CONDITION": "CONDI\xC7\xC3O",
    "Click: show it in the editor. Double-click: fold or unfold.": "Clique: mostrar no editor. Duplo clique: dobrar ou desdobrar.",
    "Click: show which conditions are true in this scenario. Double-click: show the scenario in the editor.": "Clique: mostrar que condi\xE7\xF5es s\xE3o verdadeiras neste cen\xE1rio. Duplo clique: mostrar o cen\xE1rio no editor.",
    "Copy a link that opens the graph on this box": "Copiar uma liga\xE7\xE3o que abre o grafo nesta caixa",
    "Copy the text of this box to the clipboard": "Copiar o texto desta caixa para a \xE1rea de transfer\xEAncia",
    "Could not reach the server to build the tree.": "N\xE3o foi poss\xEDvel contactar o servidor para construir a \xE1rvore.",
    "Depends-on": "Depende de",
    "Depth": "Profundidade",
    "Double-click: fold or unfold.": "Duplo clique: dobrar ou desdobrar.",
    "Error": "Erro",
    "FACTS": "FACTOS",
    "Fail": "Falhou",
    "From left to right": "Da esquerda para a direita",
    "From top to bottom": "De cima para baixo",
    "GIVEN BY THE SCENARIOS": "DADO PELOS CEN\xC1RIOS",
    "GROUP OF CONDITIONS": "GRUPO DE CONDI\xC7\xD5ES",
    "Get the graph again from the program in the editor, after you change the program": "Obter de novo o grafo do programa no editor, depois de alterar o programa",
    "Get the tree again from the program in the editor, after you change the program": "Obter de novo a \xE1rvore do programa no editor, depois de alterar o programa",
    "Held counts": "Contagens",
    "How many levels of conditions to show around the query. More levels show more detail, but the tree gets larger.": "Quantos n\xEDveis de condi\xE7\xF5es mostrar \xE0 volta da consulta. Mais n\xEDveis mostram mais pormenor, mas a \xE1rvore fica maior.",
    "How the boxes are put on the page": "Como as caixas s\xE3o dispostas na p\xE1gina",
    "In layers: each box is after the boxes that it uses": "Em camadas: cada caixa fica depois das caixas que usa",
    "In rows and columns": "Em linhas e colunas",
    "Is-a": "\xC9 um",
    "Logical English Graph View": "Grafo do Logical English",
    "Logical English Knowledge Graph": "Grafo do conhecimento do Logical English",
    "Logical English Radial Tree": "\xC1rvore radial do Logical English",
    "Move the graph to the centre of the window, at the same zoom": "Mover o grafo para o centro da janela, com o mesmo zoom",
    "NO": "N\xC3O",
    "NOT": "N\xC3O",
    "AND": "E",
    "OR": "OU",
    "FOR ALL": "PARA TODOS",
    "Negates": "Nega",
    "No editor answered. Open the Radial Tree from the editor: select a query, then Misc > Radial Tree.": "Nenhum editor respondeu. Abra a \xE1rvore radial a partir do editor: selecione uma consulta e depois Diversos > \xC1rvore radial.",
    "No query. Open the Radial Tree from the editor: select a query, then Misc > Radial Tree.": "Nenhuma consulta. Abra a \xE1rvore radial a partir do editor: selecione uma consulta e depois Diversos > \xC1rvore radial.",
    "No scenario expects answers for this query.": "Nenhum cen\xE1rio espera respostas para esta consulta.",
    "On a circle": "Num c\xEDrculo",
    "Pass": "Passou",
    "Passed when the answers are the expected answers": "Passou quando as respostas s\xE3o as respostas esperadas",
    "Put the graph again as a tree that starts at this box": "Dispor de novo o grafo como uma \xE1rvore que come\xE7a nesta caixa",
    "QUERY": "CONSULTA",
    "RULE": "REGRA",
    "Radial Tree": "\xC1rvore radial",
    "Rules": "Regras",
    "Select a query in the Query panel first. The Radial Tree shows one query of the program.": "Selecione primeiro uma consulta no painel de consultas. A \xE1rvore radial mostra uma consulta do programa.",
    "Show the conditions that come from facts: the facts of the program and the facts that the scenarios give.": "Mostrar as condi\xE7\xF5es que v\xEAm de factos: os factos do programa e os factos que os cen\xE1rios d\xE3o.",
    "Show the facts of one scenario only, or of all the scenarios (None). The facts show when Facts and Scenarios are both selected below.": "Mostrar os factos de um s\xF3 cen\xE1rio, ou de todos os cen\xE1rios (Nenhum). Os factos aparecem quando Factos e Cen\xE1rios est\xE3o ambos selecionados abaixo.",
    "Show the facts: the sentences without conditions, in the knowledge base and (with Scenarios) in the scenarios": "Mostrar os factos: as frases sem condi\xE7\xF5es, na base de conhecimento e (com Cen\xE1rios) nos cen\xE1rios",
    'Show the lines from a rule to each template that it uses with "it is not the case that"': 'Mostrar as linhas de uma regra para cada modelo que usa com "n\xE3o \xE9 o caso que"',
    "Show the lines from a rule to the rules and facts that it depends on": "Mostrar as linhas de uma regra para as regras e factos de que depende",
    "Show the lines from a rule, a fact or a query to each template that it uses": "Mostrar as linhas de uma regra, um facto ou uma consulta para cada modelo que usa",
    "Show the lines from a type to the type that it is a kind of": "Mostrar as linhas de um tipo para o tipo de que \xE9 uma esp\xE9cie",
    "Show the panel with the scenarios and their test results for this query. Click a scenario in the panel to show which conditions are true in it.": "Mostrar o painel com os cen\xE1rios e os resultados dos seus testes para esta consulta. Clique num cen\xE1rio do painel para mostrar que condi\xE7\xF5es s\xE3o verdadeiras nele.",
    "Show the queries: the questions that the program declares": "Mostrar as consultas: as perguntas que o programa declara",
    'Show the rules: the sentences with "if" that conclude something from conditions': 'Mostrar as regras: as frases com "se" que concluem algo a partir de condi\xE7\xF5es',
    "Show the scenarios: the sets of facts that describe one case each": "Mostrar os cen\xE1rios: os conjuntos de factos que descrevem um caso cada um",
    'Show the templates: the sentence patterns that the program declares, for example "*a person* is happy"': 'Mostrar os modelos: os padr\xF5es de frase que o programa declara, por exemplo "*uma pessoa* \xE9 feliz"',
    "Show the types: the kinds of thing in the templates (for example, a person), and which type is a kind of which": "Mostrar os tipos: as esp\xE9cies de coisa nos modelos (por exemplo, uma pessoa), e que tipo \xE9 uma esp\xE9cie de qual",
    "Tests": "Testes",
    "The answers that the query gets in the scenario": "As respostas que a consulta obt\xE9m no cen\xE1rio",
    'The answers that the scenario expects (its "expects answers" line)': 'As respostas que o cen\xE1rio espera (a sua linha "expects answers")',
    "The direction of the layers, for the ELK and Dagre layouts": "A dire\xE7\xE3o das camadas, para os arranjos ELK e Dagre",
    "The kinds of box that show in the graph": "As esp\xE9cies de caixa que aparecem no grafo",
    "The kinds of line that show in the graph": "As esp\xE9cies de linha que aparecem no grafo",
    "The program has no query with this name: ": "O programa n\xE3o tem nenhuma consulta com este nome: ",
    "The program has no scenarios.": "O programa n\xE3o tem cen\xE1rios.",
    "The scenario: the facts of one case": "O cen\xE1rio: os factos de um caso",
    'The selection is not a query. Select a query of the program (a "query ... is:" statement), then try again.': 'A sele\xE7\xE3o n\xE3o \xE9 uma consulta. Selecione uma consulta do programa (uma declara\xE7\xE3o "a consulta ... \xE9:") e tente de novo.',
    "The server could not build the tree: ": "O servidor n\xE3o conseguiu construir a \xE1rvore: ",
    "The time limit stopped some checks: some counts are incomplete.": "O limite de tempo parou algumas verifica\xE7\xF5es: algumas contagens est\xE3o incompletas.",
    "The tree is too large: some conditions are not unfolded.": "A \xE1rvore \xE9 demasiado grande: algumas condi\xE7\xF5es n\xE3o est\xE3o desdobradas.",
    "Type words to find the boxes that contain them. The other boxes become pale.": "Escreva palavras para encontrar as caixas que as cont\xEAm. As outras caixas ficam p\xE1lidas.",
    "Types": "Tipos",
    "Unknown": "Desconhecido",
    "Uses": "Usa",
    "YES": "SIM",
    "Zoom and move the graph so that all of it shows in the window": "Ajustar o zoom e a posi\xE7\xE3o para que todo o grafo apare\xE7a na janela",
    "Zoom and move the tree so that all of it shows in the window": "Ajustar o zoom e a posi\xE7\xE3o para que toda a \xE1rvore apare\xE7a na janela",
    "Zoom in": "Aproximar",
    "Zoom out": "Afastar",
    "calculation or comparison": "c\xE1lculo ou compara\xE7\xE3o",
    "facts in the program": "factos no programa",
    "folded: double-click to unfold": "dobrado: duplo clique para desdobrar",
    "given by the scenarios": "dado pelos cen\xE1rios",
    "held in": "verdadeira em",
    "more conditions: double-click, or increase the depth": "mais condi\xE7\xF5es: duplo clique, ou aumente a profundidade",
    "no rule or fact gives it": "nenhuma regra ou facto a d\xE1",
    "none": "nenhuma",
    "not checked (time limit)": "n\xE3o verificado (limite de tempo)",
    "of": "de",
    "recursive: see above": "recursiva: ver acima",
    "scenarios. Click a scenario to show which conditions are true in it; click it again to show the counts.": "cen\xE1rios. Clique num cen\xE1rio para mostrar que condi\xE7\xF5es s\xE3o verdadeiras nele; clique de novo para mostrar as contagens.",
    "tests passed for this query.": "testes passaram para esta consulta.",
    "unknown": "desconhecido",
    "Show the query that is selected in the Query panel as a radial tree, in a new browser tab: the query at the centre, then the rules that can conclude it and their conditions, with the test results of the scenarios": "Mostrar a consulta selecionada no painel de consultas como \xE1rvore radial, num novo separador: a consulta ao centro, depois as regras que a podem concluir e as suas condi\xE7\xF5es, com os resultados dos testes dos cen\xE1rios",
    "decision table": "tabela de decis\xE3o",
    "DECISION TABLE": "TABELA DE DECIS\xC3O",
    "not run (time limit)": "n\xE3o executado (limite de tempo)",
    "Write anyway, with residues": "Escrever mesmo assim, com res\xEDduos",
    "Write anyway writes the parts that can be translated. Each part that cannot be translated, and each part that uses one, is added at the end as a comment, with its line and the reason.": "Escrever mesmo assim escreve as partes que podem ser traduzidas. Cada parte que n\xE3o pode ser traduzida, e cada parte que usa uma, \xE9 acrescentada no fim como coment\xE1rio, com a sua linha e a raz\xE3o.",
    "The facts to insert (untick a fact to leave it out):": "Os factos a inserir (desmarque um facto para o deixar de fora):",
    "From the text": "Do texto",
    "Questions for you (the background rules disagree):": "Perguntas para si (as regras do contexto discordam):",
    "Left out, because the text states otherwise:": "Deixados de fora, porque o texto diz outra coisa:",
    "Noted, and no background rule used it:": "Anotado, e nenhuma regra do contexto o usou:",
    "What the reader noted:": "O que o leitor anotou:",
    "Applying the facts background\u2026": "A aplicar o contexto dos factos\u2026",
    "Facts added by the facts background": "Factos acrescentados pelo contexto dos factos",
    "Apply the facts background": "Aplicar o contexto dos factos",
    "Run the rules of the facts background on these facts, and add the facts that follow": "Executar as regras do contexto dos factos sobre estes factos, e acrescentar os factos que da\xED resultam",
    "Insert": "Inserir",
    "Stopped: the goal is about to be proved.": "Parado: o objetivo vai ser provado.",
    "Stopped: the goal is proved.": "Parado: o objetivo est\xE1 provado.",
    "Stopped: the goal cannot be proved.": "Parado: o objetivo n\xE3o pode ser provado.",
    "Stopped: an error happened in the goal.": "Parado: ocorreu um erro no objetivo.",
    "Stopped at a breakpoint.": "Parado num ponto de paragem.",
    "Stopped.": "Parado.",
    "Translating {file}: this takes about {time}. You can cancel it.": "A traduzir {file}: demora cerca de {time}. Pode cancelar.",
    "Translating {file} takes longer than expected. You can cancel it.": "A tradu\xE7\xE3o de {file} demora mais do que o previsto. Pode cancelar.",
    "Time so far:": "Tempo decorrido:",
    "{n} seconds": "{n} segundos",
    "{n} minutes": "{n} minutos",
    "The translation was cancelled.": "A tradu\xE7\xE3o foi cancelada."
  },
  "es": {
    "+ Add": "+ A\xF1adir",
    "+ Add Query": "+ A\xF1adir consulta",
    "API Keys &amp; Assistant Settings": "Claves de API y configuraci\xF3n del Asistente",
    "API Keys &amp; Assistant Settings...": "Claves de API y configuraci\xF3n del Asistente...",
    "Add condition": "A\xF1adir condici\xF3n",
    "Add fact": "A\xF1adir hecho",
    "Add query": "A\xF1adir consulta",
    "Anthropic API Key:": "Clave de API Anthropic:",
    "Ask the assistant (e.g., 'Fix indentation', 'Draft a program for...')": "Pida al asistente (p. ej., 'Corrige la indentaci\xF3n', 'Esboza un programa para...')",
    "Assistant Max Steps (1-50):": "Pasos m\xE1ximos del Asistente (1-50):",
    "Assistant Model:": "Modelo del Asistente:",
    "Assume fact": "Asumir hecho",
    "Auto Layout": "Disposici\xF3n autom\xE1tica",
    "Cancel": "Cancelar",
    "Center": "Centrar",
    "Choose a program": "Elija un programa",
    "Choose a program to explore.": "Elija un programa para explorar.",
    "Circle": "C\xEDrculo",
    "Clone Tool": "Herramienta de clonaci\xF3n",
    "Clone tool: click a node to duplicate it (needed when the proof uses the same rule more than once)": "Herramienta de clonaci\xF3n: haga clic en un nodo para duplicarlo (necesario cuando la prueba usa la misma regla m\xE1s de una vez)",
    "Close": "Cerrar",
    "Close this panel": "Cerrar este panel",
    "Collapse All": "Contraer todo",
    "Failed to load examples.": "No se pudieron cargar los ejemplos.",
    "filter \u2014 type any part of a name": "filtro \u2014 escriba cualquier parte de un nombre",
    "Loading examples...": "Cargando ejemplos...",
    "loading\u2026": "cargando\u2026",
    "No example matches the filter.": "Ning\xFAn ejemplo coincide con el filtro.",
    "The s(CASP) program could not be produced.": "No se pudo producir el programa s(CASP).",
    "condition": "condici\xF3n",
    "Continue": "Continuar",
    "Continue (F5) \u2014 resume running until a breakpoint (click the margin left of a line number to set one), the next answer, or the end of the query.": "Continuar (F5) \u2014 reanuda la ejecuci\xF3n hasta un punto de interrupci\xF3n (haga clic en el margen a la izquierda del n\xFAmero de una l\xEDnea para ponerlo), la siguiente respuesta o el final de la consulta.",
    "Copy": "Copiar",
    "Copy Answer": "Copiar respuesta",
    "Copy Explanation": "Copiar explicaci\xF3n",
    "Copy Mermaid": "Copiar Mermaid",
    "Copy Node": "Copiar nodo",
    "Copy Scenario": "Copiar escenario",
    "Copy URL": "Copiar URL",
    "Copy as Mermaid diagram": "Copiar como diagrama Mermaid",
    "Copy the visible graph as a Mermaid diagram (text), pasteable into GitHub, Obsidian, mermaid.live\u2026": "Copiar el grafo visible como diagrama Mermaid (texto), pegable en GitHub, Obsidian, mermaid.live\u2026",
    "Custom Query:": "Consulta personalizada:",
    "Custom Scenario Facts:": "Hechos de escenario personalizados:",
    "Cut": "Cortar",
    "Dagre (Hierarchical)": "Dagre (jer\xE1rquico)",
    "Dark": "Oscuro",
    "Dark Theme": "Tema oscuro",
    "declaration": "declaraci\xF3n",
    "Detailed failure explanations (per-rule nodes)": "Explicaciones de fallo detalladas (nodos por regla)",
    "Direction": "Direcci\xF3n",
    "ELK (Layered)": "ELK (por capas)",
    "Edge Types": "Tipos de aristas",
    "Edit": "Editar",
    "Edit Queries\u2026": "Editar consultas\u2026",
    "Edit Scenarios\u2026": "Editar escenarios\u2026",
    "Enter facts here...": "Escriba los hechos aqu\xED...",
    "Enter query here...": "Escriba la consulta aqu\xED...",
    "Expand All": "Expandir todo",
    "Explanation Drill": "Exploraci\xF3n de la explicaci\xF3n",
    "Explanation Drill\u2026": "Exploraci\xF3n de la explicaci\xF3n\u2026",
    "Explanations Preferences": "Preferencias de las explicaciones",
    "fact": "hecho",
    "File": "Archivo",
    "Filter programs": "Filtrar programas",
    "Filter\u2026": "Filtrar\u2026",
    "Find": "Buscar",
    "Fit View": "Ajustar vista",
    "Fit to Screen": "Ajustar a la pantalla",
    "Fold all rules for this predicate": "Plegar todas las reglas de este predicado",
    "Go back (to where you jumped from)": "Volver (a donde salt\xF3)",
    "Go to full sub-explanation": "Ir a la subexplicaci\xF3n completa",
    "Google API Key:": "Clave de API Google:",
    "Grid": "Cuadr\xEDcula",
    "Groq API Key:": "Clave de API Groq:",
    "Help": "Ayuda",
    "Hide repeated explanations": "Ocultar explicaciones repetidas",
    "High Contrast": "Alto contraste",
    "Home": "Inicio",
    "Horizontal (L\u2192R)": "Horizontal (I\u2192D)",
    "Insert into Editor": "Insertar en el editor",
    "Interrupt": "Interrumpir",
    "Introduction to Logical English (tutorial)": "Introducci\xF3n a Logical English (tutorial)",
    "Keys and preferences are stored in your browser's local storage.": "Las claves y preferencias se guardan en el almacenamiento local de su navegador.",
    "LE Debugger": "Depurador LE",
    "LE Proof Game": "Juego de la Prueba LE",
    "Large": "Grande",
    "Layout": "Disposici\xF3n",
    "Light": "Claro",
    "Light Mode": "Modo ligero",
    "Light Mode runs a fast, in-process Prolog loop. Uncheck for Deep Mode (full opencode agent with file/web/shell tools).": "El Modo ligero ejecuta un bucle Prolog r\xE1pido en proceso. Desmarque para el Modo profundo (agente opencode completo con herramientas de archivos/web/terminal).",
    "Light Theme": "Tema claro",
    "Load": "Cargar",
    "Loading models...": "Cargando modelos...",
    "Logical English": "Logical English",
    "Logical English syntax (reference)": "Sintaxis de Logical English (referencia)",
    "Medium": "Mediano",
    "Misc": "Varios",
    "Name": "Nombre",
    "New": "Nuevo",
    "New from URL": "Nuevo desde URL",
    "New from URL...": "Nuevo desde URL...",
    "No definition found for": "No se encontr\xF3 definici\xF3n para",
    "No occurrences found for": "No se encontraron apariciones de",
    "No rules for": "Sin reglas para",
    "Node Types": "Tipos de nodos",
    "None": "Ninguno",
    "Occurrences": "Apariciones",
    "Open Scenario Variations: alter the selected scenario and run one or more queries against the variation, in a separate window": "Abrir Variaciones de escenario: modifique el escenario seleccionado y ejecute una o m\xE1s consultas sobre la variaci\xF3n, en una ventana separada",
    "Open example from server...": "Abrir ejemplo del servidor...",
    "Open example from server": "Abrir ejemplo del servidor",
    "Open the Proof Game: interactively build a proof of the selected query by connecting its facts and rules": "Abrir el Juego de la Prueba: construya interactivamente una prueba de la consulta seleccionada conectando sus hechos y reglas",
    "Open...": "Abrir...",
    "OpenAI API Key:": "Clave de API OpenAI:",
    "PROLOG Equivalent": "Equivalente PROLOG",
    "s(CASP) Equivalent": "Equivalente s(CASP)",
    "Paste": "Pegar",
    "Patch scenario": "Ajustar escenario",
    "Predicates Legend": "Leyenda de predicados",
    "Preferences...": "Preferencias...",
    "Prefix for failed nodes:": "Prefijo para nodos fallidos:",
    "Proof Game": "Juego de la Prueba",
    "Query": "Consulta",
    "query": "consulta",
    "Query Editor": "Editor de consultas",
    "Query:": "Consulta:",
    "Redraw from here": "Redibujar desde aqu\xED",
    "Refresh": "Actualizar",
    "Replace": "Reemplazar",
    "rule head": "cabeza de regla",
    "Save": "Guardar",
    "Save As...": "Guardar como...",
    "Scenario": "Escenario",
    "Scenario Editor": "Editor de escenarios",
    "scenario fact": "hecho de escenario",
    "Scenario Variations": "Variaciones de escenario",
    "Scenario:": "Escenario:",
    "Search nodes...": "Buscar nodos...",
    "Select a query...": "Seleccione una consulta...",
    "Select a scenario...": "Seleccione un escenario...",
    "Send": "Enviar",
    "Send command to the LE Assistant": "Enviar comando al Asistente LE",
    "Show definition": "Mostrar definici\xF3n",
    "Show occurrences": "Mostrar apariciones",
    "Show Proof": "Mostrar prueba",
    "Show important reason": "Mostrar raz\xF3n importante",
    "Small": "Peque\xF1o",
    "Step": "Avanzar",
    "Step (F11) \u2014 advance one step to the next goal being proved. The call stack and the VARIABLES panel update to show the new position and any bindings made so far.": "Avanzar (F11) \u2014 avanza un paso hasta el siguiente objetivo a probar. La pila de llamadas y el panel VARIABLES se actualizan para mostrar la nueva posici\xF3n y las ligaduras hechas hasta el momento.",
    "Stop": "Parar",
    "Stop \u2014 end the trace and the query.": "Parar \u2014 termina el rastreo y la consulta.",
    "The editor manual: files, queries, scenario/query editors, explanations.": "El manual del editor: archivos, consultas, editores de escenarios/consultas, explicaciones.",
    "The language reference: every LE construct.": "La referencia del lenguaje: todas las construcciones LE.",
    "This prefix is prepended to failed nodes when copying explanations to plain text or HTML.": "Este prefijo se antepone a los nodos fallidos al copiar explicaciones a texto plano o HTML.",
    "Together API Key:": "Clave de API Together:",
    "Trace": "Rastrear",
    "Type Hierarchy": "Jerarqu\xEDa de tipos",
    "Unfold all rules for this predicate": "Desplegar todas las reglas de este predicado",
    "URL of a Logical English program:": "URL de un programa Logical English:",
    "Using this editor (manual)": "Usar este editor (manual)",
    "Vertical (T\u2192B)": "Vertical (A\u2192B)",
    "View Source Graph": "Ver grafo del programa",
    "Visualize the program's templates, rules, facts, scenarios and queries as a dependency graph, in a new browser tab": "Visualizar las plantillas, reglas, hechos, escenarios y consultas del programa como un grafo de dependencias, en una nueva pesta\xF1a del navegador",
    "When on (the default), a sub-explanation that occurs several times in a success or failure explanation is shown once and tagged with its count. Turn off to see every occurrence in full (larger trees).": "Cuando est\xE1 activo (opci\xF3n predeterminada), una subexplicaci\xF3n que aparece varias veces en una explicaci\xF3n de \xE9xito o de fallo se muestra una vez y se etiqueta con su recuento. Desact\xEDvelo para ver todas las apariciones completas (\xE1rboles m\xE1s grandes).",
    "When on, a failed predicate with several rules shows an intermediate node per rule (navigable to that rule), with each rule's failed sub-goals beneath it. Slower; off by default.": "Cuando est\xE1 activo, un predicado fallido con varias reglas muestra un nodo intermedio por regla (navegable hasta esa regla), con los subobjetivos fallidos de cada regla debajo. M\xE1s lento; desactivado de forma predeterminada.",
    "Zoom In": "Acercar",
    "Zoom Out": "Alejar",
    "and": "y",
    "fCoSE (Default)": "fCoSE (predeterminado)",
    "not": "no",
    "or": "o",
    "query name": "nombre de la consulta",
    "scenario name": "nombre del escenario",
    "Are you sure you want to miss the excitement of finding the proof yourself?": "\xBFEst\xE1 seguro de que quiere perderse la emoci\xF3n de encontrar la prueba usted mismo?",
    "No proof found for this query.": "No se encontr\xF3 ninguna prueba para esta consulta.",
    "No answer: build the proof that this query FAILS": "Sin respuesta: construya la prueba de que esta consulta FALLA",
    "(empty)": "(vac\xEDo)",
    "A query name must be a single word or number (no spaces).": "El nombre de una consulta debe ser una sola palabra o n\xFAmero (sin espacios).",
    "A scenario name must be a single word (no spaces).": "El nombre de un escenario debe ser una sola palabra (sin espacios).",
    "Accept?": "\xBFAceptar?",
    "Not yet": "Todav\xEDa no",
    "Add a query first.": "A\xF1ada primero una consulta.",
    "Add at least one condition to the query.": "A\xF1ada al menos una condici\xF3n a la consulta.",
    "Another...": "Otra...",
    "Answer the highlighted question, or revise an earlier one.": "Responda a la pregunta destacada, o revise una anterior.",
    "Click to show this in the editor": "Haga clic para mostrarlo en el editor",
    "Configure an LLM model first: in the main editor, Misc \u2192 API Keys\u2026": "Configure primero un modelo LLM: en el editor principal, Varios \u2192 Claves de API\u2026",
    "Connecting to debugger...": "Conectando al depurador...",
    "Copied to clipboard": "Copiado al portapapeles",
    "Copied!": "\xA1Copiado!",
    "Copied": "Copiado",
    "Copy URL is only available for existing examples.": "Copiar URL solo est\xE1 disponible para ejemplos existentes.",
    "Copy the query text:": "Copie el texto de la consulta:",
    "Copy the scenario text:": "Copie el texto del escenario:",
    "Could not load the program on the server.": "No se pudo cargar el programa en el servidor.",
    "Could not reach the server.": "No se pudo contactar con el servidor.",
    "Debugger connected. Initializing...": "Depurador conectado. Inicializando...",
    "Debugger disconnected.": "Depurador desconectado.",
    "Delete condition": "Eliminar condici\xF3n",
    "Delete this question": "Eliminar esta pregunta",
    "Delete": "Eliminar",
    "Discard unsaved changes and load the selected query?": "\xBFDescartar los cambios no guardados y cargar la consulta seleccionada?",
    "Discard unsaved changes and load the selected scenario?": "\xBFDescartar los cambios no guardados y cargar el escenario seleccionado?",
    "Done": "Concluido",
    "Download": "Descargar",
    "Error connecting to server for game data.": "Error al conectar con el servidor para obtener los datos del juego.",
    "Error executing query.": "Error al ejecutar la consulta.",
    "Error loading module: ": "Error al cargar el m\xF3dulo: ",
    "Error: ": "Error: ",
    "Explanation": "Explicaci\xF3n",
    "Failed to get game data from server.": "No se pudieron obtener los datos del juego del servidor.",
    "Failed to load example from server.": "No se pudo cargar el ejemplo del servidor.",
    "Generate": "Generar",
    "Generating and verifying\u2026": "Generando y verificando\u2026",
    "Indent (nest this condition to bind tighter)": "Indentar (anidar esta condici\xF3n para que ligue m\xE1s estrechamente)",
    "Insert anyway": "Insertar de todos modos",
    "Inserted into editor": "Insertado en el editor",
    "Interrupting\u2026": "Interrumpiendo\u2026",
    "Loading module on server...": "Cargando el m\xF3dulo en el servidor...",
    "Loading\u2026": "Cargando\u2026",
    "Mermaid diagram copied to clipboard": "Diagrama Mermaid copiado al portapapeles",
    "New query": "Nueva consulta",
    "New scenario": "Nuevo escenario",
    "New\u2026": "Nuevo\u2026",
    "No answers (false)": "Sin respuestas (falso)",
    "No conditions yet \u2014 pick a template below and click \u201CAdd\u201D.": "A\xFAn sin condiciones \u2014 elija una plantilla abajo y haga clic en \u201CA\xF1adir\u201D.",
    "No explanation to drill.": "Ninguna explicaci\xF3n para explorar.",
    "No facts yet \u2014 pick a template below and click \u201CAdd\u201D.": "A\xFAn sin hechos \u2014 elija una plantilla abajo y haga clic en \u201CA\xF1adir\u201D.",
    "No model configured": "Ning\xFAn modelo configurado",
    "No results returned.": "No se devolvi\xF3 ning\xFAn resultado.",
    "No variables for this call.": "Sin variables en esta llamada.",
    "Node copied to clipboard": "Nodo copiado al portapapeles",
    "Nothing else to show. Feel free to alter your choices above.": "Nada m\xE1s que mostrar. Puede modificar sus elecciones de arriba.",
    "Please enter a custom query.": "Introduzca una consulta personalizada.",
    "Please give the query a name.": "D\xE9 un nombre a la consulta.",
    "Please give the scenario a name.": "D\xE9 un nombre al escenario.",
    "Please select a query for the Proof Game.": "Seleccione una consulta para el Juego de la Prueba.",
    "Please select a query.": "Seleccione una consulta.",
    "Please wait for the module to load.": "Espere a que se cargue el m\xF3dulo.",
    "Progress": "Progreso",
    "Query failed.": "La consulta fall\xF3.",
    "Query finished.": "Consulta terminada.",
    "Query interrupted.": "Consulta interrumpida.",
    "Ready": "Listo",
    "Regenerate": "Regenerar",
    "Remove query": "Quitar consulta",
    "Results": "Resultados",
    "Running queries\u2026": "Ejecutando consultas\u2026",
    "Scenario copied to clipboard": "Escenario copiado al portapapeles",
    "Write it in English": "Escr\xEDbalo en espa\xF1ol",
    "Write it in English\u2026": "Escr\xEDbalo en espa\xF1ol\u2026",
    "the LLM request failed.": "la solicitud al LLM fall\xF3.",
    "Important reason: ": "Raz\xF3n importante: ",
    "repeated sub-explanations": "subexplicaciones repetidas",
    "assumed": "asumido",
    "FAIL": "FALLO",
    "STOP": "PARAR",
    "Unindent": "Desindentar",
    "Language": "Idioma",
    "Answers": "Respuestas",
    "[Empty Scenario]": "[Escenario vac\xEDo]",
    "Bento Box": "Caja Bento",
    "Bento Box\u2026": "Caja Bento\u2026",
    "Render this answer's explanation as nested bento compartments, in a separate window": "Presenta la explicaci\xF3n de esta respuesta como compartimentos bento anidados, en una ventana separada",
    "Legend": "Leyenda",
    "Click a box to highlight its source in the editor.": "Haga clic en una caja para resaltar su origen en el editor.",
    "No explanation to display.": "No hay explicaci\xF3n que mostrar.",
    "QR code": "C\xF3digo QR",
    "QR code\u2026": "C\xF3digo QR\u2026",
    "Show a QR code that opens this document (with its selected scenario and query)": "Muestra un c\xF3digo QR que abre este documento (con el escenario y la consulta seleccionados)",
    "Scan to open this document.": "Escanee para abrir este documento.",
    "The URL is too long for a QR code ({n} characters; the limit is {max}). Shorten the program, or save it as a server example and share its example URL instead.": "La URL es demasiado larga para un c\xF3digo QR ({n} caracteres; el l\xEDmite es {max}). Acorte el programa, o gu\xE1rdelo como ejemplo en el servidor y comparta la URL del ejemplo.",
    "Unknowns": "Desconocidos",
    "Scenarios": "Escenarios",
    "Queries": "Consultas",
    "Templates": "Plantillas",
    "Run": "Ejecutar",
    "Back": "Volver",
    "Question": "Pregunta",
    "Logged in as: ": "Sesi\xF3n iniciada como: ",
    "Login": "Iniciar sesi\xF3n",
    "Logout": "Cerrar sesi\xF3n",
    "Login Failed": "Error al iniciar sesi\xF3n",
    "Invalid email or password.": "Correo electr\xF3nico o contrase\xF1a no v\xE1lidos.",
    "Try again": "Intentar de nuevo",
    "Edit and Query: ": "Editar y consultar: ",
    "[New Document]": "[Nuevo documento]",
    "expand all": "expandir todo",
    "collapse all": "contraer todo",
    "[show all]": "[mostrar todo]",
    "Just run a program: ": "Solo ejecutar un programa: ",
    "[Executive view]": "[Vista ejecutiva]",
    "A minimalist, mobile-friendly way to pick a program, choose a scenario and question, and see the answer \u2014 no editing.": "Una forma minimalista y apta para el m\xF3vil de elegir un programa, un escenario y una pregunta, y ver la respuesta \u2014 sin edici\xF3n.",
    "GitHub Repository": "Repositorio GitHub",
    "Documentation": "Documentaci\xF3n",
    "A Gentle Introduction to Logical English 2": "Una introducci\xF3n amable a Logical English 2",
    "How to use the LE2 web application": "C\xF3mo usar la aplicaci\xF3n web LE2",
    "Logical English syntax summary": "Resumen de la sintaxis de Logical English",
    "Hello! I am your Logical English Assistant. How can I help you today?": "\xA1Hola! Soy su Asistente de Logical English. \xBFC\xF3mo puedo ayudarle hoy?",
    "I have updated the editor content with the changes.": "He actualizado el contenido del editor con los cambios.",
    "Request completed in {n} seconds.": "Solicitud completada en {n} segundos.",
    "Request interrupted by user after {n} seconds.": "Solicitud interrumpida por el usuario despu\xE9s de {n} segundos.",
    "Other languages: ": "Otros idiomas: ",
    "Logical English (in English)": "Logical English (en ingl\xE9s)",
    "Choose a language: ": "Elija un idioma: ",
    "Test Suite": "Bater\xEDa de pruebas",
    "Run All Tests": "Ejecutar todas las pruebas",
    "Email: ": "Email: ",
    "Password: ": "Contrase\xF1a: ",
    "The editor manual: opening and saving files, running queries, the scenario and query editors, scenario variations, and reading the explanation trees.": "El manual del editor: abrir y guardar archivos, ejecutar consultas, los editores de escenarios y consultas, variaciones de escenario y la lectura de los \xE1rboles de explicaci\xF3n.",
    "The language reference: every construct \u2014 templates, rules, operators, aggregates, variables and types, dates, ontology, extensions \u2014 for looking things up as you write.": "La referencia del lenguaje: todas las construcciones \u2014 plantillas, reglas, operadores, agregaciones, variables y tipos, fechas, ontolog\xEDa, extensiones \u2014 para consultar mientras escribe.",
    "Larger important reasons": "Razones importantes m\xE1s amplias",
    'When on, the important reason for a failed query lists all of the deepest failed conditions ("it is not the case that X, nor that Y, nor that Z"), truncated after the third, instead of just the first.': 'Cuando est\xE1 activo, la raz\xF3n importante de una consulta fallida enumera todas las condiciones fallidas m\xE1s profundas ("no es el caso que X, ni que Y, ni que Z"), truncada tras la tercera, en lugar de solo la primera.',
    "Always show engine choice": "Mostrar siempre la elecci\xF3n del motor",
    "Show engine choice only for non-Prolog": "Mostrar la elecci\xF3n del motor solo para no-Prolog",
    "{n} occurrence(s); click one to go to it": "{n} aparici\xF3n(es); haga clic en una para ir a ella",
    "This is defined in the included resource": "Esto est\xE1 definido en el recurso incluido",
    "In the included resource": "En el recurso incluido",
    "line": "l\xEDnea",
    "rule": "regla",
    "according to": "de acuerdo con",
    "because": "porque",
    "at": "en",
    "Source": "Fuente",
    "Published at": "Publicado en",
    "Open original": "Abrir original",
    "The program does not say where the text of this document is": "El programa no dice d\xF3nde est\xE1 el texto de este documento",
    "Loading the document\u2026": "Cargando el documento\u2026",
    "The quoted passage was not found in this text.": "El pasaje citado no se encontr\xF3 en este texto.",
    "Show the source": "Mostrar la fuente",
    "Show original text": "Mostrar el texto original",
    "View Original Text": "Ver el texto original",
    "Show where what is under the cursor comes from: the passage of the document it cites, or of the files the program was converted from, highlighted in the source viewer": "Mostrar de d\xF3nde viene lo que est\xE1 bajo el cursor: el pasaje del documento que cita, o de los archivos de los que se convirti\xF3 el programa, resaltado en el visor",
    "Place the cursor in a Logical English program first.": "Coloque primero el cursor en un programa de Logical English.",
    "The program could not be loaded, so no passage was looked for; these are its originals.": "No se pudo cargar el programa, as\xED que no se busc\xF3 ning\xFAn pasaje; estos son sus originales.",
    "No passage of the original was located for what is under the cursor: here is the original instead.": "No se localiz\xF3 ning\xFAn pasaje del original para lo que est\xE1 bajo el cursor: aqu\xED est\xE1 el original.",
    "This program keeps no original text: it cites no document whose text or address it gives, and it was not converted from another system's files (there is no sources folder beside it).": "Este programa no guarda texto original: no cita ning\xFAn documento cuyo texto o direcci\xF3n indique, y no se convirti\xF3 a partir de archivos de otro sistema (no hay carpeta sources junto a \xE9l).",
    "the passage that states it": "el pasaje que lo afirma",
    'Where the document states this fact: the passage, or "according to \u2026", "as stated in \u2026 at \u2026"': 'D\xF3nde afirma el documento este hecho: el pasaje, o "de acuerdo con \u2026", "seg\xFAn consta en \u2026 en \u2026"',
    "Cite the passage that states this fact": "Citar el pasaje que afirma este hecho",
    "Citations": "Citas",
    "Full explanation": "Explicaci\xF3n completa",
    "Flip\u2026": "Invertir\u2026",
    "Which minimal change to the scenario would flip the outcome? Asks a flip query about the selected answer (or the query), as a custom query you can edit": "\xBFQu\xE9 cambio m\xEDnimo al escenario invertir\xEDa el resultado? Hace una consulta de inversi\xF3n sobre la respuesta seleccionada (o la consulta), como consulta personalizada que puede editar",
    "Flip the outcome": "Invertir el resultado",
    "Flip": "Invertir",
    "The answers are the smallest sets of scenario facts to add or remove that make it so, each with the proof it then has. The flip runs on the selected scenario, as a custom query you can edit and run again.": "Las respuestas son los conjuntos m\xE1s peque\xF1os de hechos del escenario que a\xF1adir o quitar para que as\xED sea, cada uno con la prueba que entonces tiene. La inversi\xF3n se ejecuta sobre el escenario seleccionado, como consulta personalizada que puede editar y volver a ejecutar.",
    "From a document": "A partir de un documento",
    "Paste or fetch the document text below: each fact will cite the passage that states it.": "Pegue u obtenga abajo el texto del documento: cada hecho citar\xE1 el pasaje que lo afirma.",
    "Document name, e.g. ruling NY N362700": "Nombre del documento, p. ej. ruling NY N362700",
    "Address of its text: a URL, or a file beside the program": "Direcci\xF3n del texto: una URL, o un archivo junto al programa",
    "Fetch text": "Obtener texto",
    "Provenance": "Procedencia",
    "New tab": "Nueva pesta\xF1a",
    "The queries and the assistant are about this program": "Las consultas y el asistente tratan de este programa",
    "You have unsaved changes. Close this tab anyway?": "Tiene cambios sin guardar. \xBFCerrar esta pesta\xF1a de todos modos?",
    "Could not open the included resource": "No se pudo abrir el recurso incluido",
    "Views": "Vistas",
    "Without a view": "Sin vista",
    "New case": "Nuevo caso",
    "The case": "El caso",
    "Judgments": "Juicios",
    "Other facts": "Otros hechos",
    "Facts": "Hechos",
    "not stated": "no indicado",
    "not met": "no cumplido",
    "Why not": "Por qu\xE9 no",
    "one of": "uno de",
    "The text the model wrote:": "El texto que escribi\xF3 el modelo:",
    "No \u2014 no answers for this query.": "No \u2014 esta consulta no tiene respuestas.",
    "given": "dado que",
    "State it": "Indicarlo",
    "No answer": "Sin respuesta",
    "assuming": "suponiendo",
    "No sections to check.": "No hay secciones que comprobar.",
    "passed": "superada",
    "failed": "fallida",
    "not reached": "no alcanzada",
    "No cited steps.": "Ning\xFAn paso citado.",
    "yes": "s\xED",
    "no": "no",
    "No reasons to show.": "No hay razones que mostrar.",
    "No documents cited.": "Ning\xFAn documento citado.",
    "What would change this?": "\xBFQu\xE9 cambiar\xEDa esto?",
    "Searching\u2026": "Buscando\u2026",
    "No change of up to three facts would change it.": "Ning\xFAn cambio de hasta tres hechos lo cambiar\xEDa.",
    "change sets": "conjuntos de cambios",
    "Answering": "Responder",
    "to": "a",
    "None.": "Ninguno.",
    "Answer": "Respuesta",
    "fails at": "falla en",
    "Run all cases": "Ejecutar todos los casos",
    "Stop running cases": "Detener la ejecuci\xF3n de los casos",
    "Stopping\u2026": "Deteniendo\u2026",
    "Running case {i} of {n}\u2026": "Ejecutando el caso {i} de {n}\u2026",
    "Stopped after {i} of {n} cases.": "Detenido tras {i} de {n} casos.",
    "{n} cases run.": "{n} casos ejecutados.",
    "Opening the view\u2026": "Abriendo la vista\u2026",
    "Case": "Caso",
    "Result": "Resultado",
    "Expected": "Esperado",
    "Nothing is missing.": "No falta nada.",
    "No fact of the case would give a result on its own.": "Ning\xFAn hecho del caso dar\xEDa un resultado por s\xED solo.",
    "Yes, state it": "S\xED, indicarlo",
    "Running\u2026": "Ejecutando\u2026",
    "of at most": "de como m\xE1ximo",
    "Yes": "S\xED",
    "No": "No",
    "Not sure": "No estoy seguro",
    "Why": "Por qu\xE9",
    "not sure": "no estoy seguro",
    "Change an answer": "Cambiar una respuesta",
    "What is missing": "Lo que falta",
    "Stage": "Etapa",
    "Reasons": "Razones",
    "Compare": "Comparar",
    "Documents": "Documentos",
    "Cases": "Casos",
    "Draft": "Borrador",
    "Find the smallest changes": "Encontrar los cambios m\xE1s peque\xF1os",
    "No text attached to these documents: the program says where each is cited, not where its text is.": "Ning\xFAn texto asociado a estos documentos: el programa dice d\xF3nde se cita cada uno, no d\xF3nde est\xE1 su texto.",
    "Show all": "Mostrar todo",
    "passage": "pasaje",
    "passages": "pasajes",
    "Generate LE view": "Generar vista LE",
    "Draft a view for this program (docs/user/reference/language.md \xA717.10): the section that says how a screen shows it \u2014 its case facts, its result, what is shown beside it": "Esbozar una vista para este programa (docs/user/reference/language.md \xA717.10): la secci\xF3n que dice c\xF3mo lo muestra una pantalla \u2014 los hechos del caso, el resultado, lo que se muestra al lado",
    "The program must load without errors before a view can be drafted.": "El programa debe cargarse sin errores antes de poder esbozar una vista.",
    "I drafted a view at the end of the program:": "Esboc\xE9 una vista al final del programa:",
    "It lists every fact a case can state as one group, and shows the result of the first query. Edit it: group the facts under titles, head the result by the value that matters, word the questions for an interview. The verifier checks what it names.": "Lista todos los hechos que un caso puede afirmar en un grupo y muestra el resultado de la primera consulta. Ed\xEDtela: agrupe los hechos bajo t\xEDtulos, encabece el resultado por el valor que importa, redacte las preguntas de una entrevista. El verificador comprueba lo que nombra.",
    "Open the view": "Abrir la vista",
    "Refine the view section at the end of the program: group its facts under short titles, head the result by the value that matters, and add questions or a draft where they help. Use only the view sentences of docs/user/reference/language.md \xA717.10.": "Refine la secci\xF3n de vista al final del programa: agrupe sus hechos bajo t\xEDtulos cortos, encabece el resultado por el valor que importa y a\xF1ada preguntas o un borrador donde ayuden. Use solo las frases de vista de docs/user/reference/language.md \xA717.10.",
    "provided that": "siempre que",
    "The result holds provided that it does.": "El resultado se cumple siempre que esto se cumpla.",
    "Open Executive View": "Abrir la vista ejecutiva",
    "Run the program as its users see it, without its text: the executive view, with the program's views, in a new window": "Ejecutar el programa como lo ven sus usuarios, sin su texto: la vista ejecutiva, con las vistas del programa, en una nueva ventana",
    "The editor's copy of this program is not in this browser: this is the program as saved.": "La copia del editor de este programa no est\xE1 en este navegador: este es el programa tal como se guard\xF3.",
    "Automatic view": "Vista autom\xE1tica",
    "Drawing the view\u2026": "Dibujando la vista\u2026",
    "No view could be drawn from this program.": "No se pudo dibujar una vista a partir de este programa.",
    "Drawn from the program itself. To change it, the LE Assistant of the editor writes it out: Generate LE view.": "Dibujada a partir del propio programa. Para cambiarla, el Asistente LE del editor la escribe: Generar vista LE.",
    "Could not open": "No se pudo abrir",
    "no answer from the server": "sin respuesta del servidor",
    "translated from": "traducido de",
    "fragment(s) could not be translated: they are in the program as TODO comments.": "fragmento(s) no pudieron traducirse: est\xE1n en el programa como comentarios TODO.",
    "Everything was translated.": "Todo se tradujo.",
    "What the translator did. The program is open in a new tab; save it with File > Save As.": "Lo que hizo el traductor. El programa est\xE1 abierto en una pesta\xF1a nueva; gu\xE1rdelo con Archivo > Guardar como.",
    "translated on opening": "traducido al abrir",
    "One of the program's scenarios as the case, or a new case to fill in": "Uno de los escenarios del programa como caso, o un caso nuevo por rellenar",
    "The kinds of fact this group can state": "Los tipos de hecho que este grupo puede afirmar",
    "Add a fact of the kind chosen": "A\xF1adir un hecho del tipo elegido",
    "A group of facts, as the view names it": "Un grupo de hechos, como lo nombra la vista",
    "The case does not state this fact: click to state it": "El caso no afirma este hecho: haga clic para afirmarlo",
    "The case meets this section": "El caso cumple esta secci\xF3n",
    "The case stops here: this section is not met": "El caso se detiene aqu\xED: esta secci\xF3n no se cumple",
    "Not reached: an earlier section stopped the case": "No alcanzada: una secci\xF3n anterior detuvo el caso",
    "Copy to the clipboard": "Copiar al portapapeles",
    "The case says nothing about this": "El caso no dice nada de esto",
    "The case states something else": "El caso afirma otra cosa",
    "Search for the fewest facts (up to three) to add or remove that would change the result": "Buscar los menos hechos (hasta tres) que a\xF1adir o quitar para cambiar el resultado",
    "Run every scenario of the program through the view's question and compare with what it expects": "Ejecutar cada escenario del programa con la pregunta de la vista y comparar con lo que espera",
    "State this fact in the case": "Afirmar este hecho en el caso",
    "State the fact with this value (one the rules read)": "Afirmar el hecho con este valor (uno que las reglas leen)",
    "State the fact, then fill in its value": "Afirmar el hecho y luego rellenar su valor",
    "Re-evaluate": "Reevaluar",
    "Work out the result again from the facts of the case as they are now": "Calcular de nuevo el resultado a partir de los hechos del caso tal como est\xE1n ahora",
    "automatically": "autom\xE1ticamente",
    "Re-evaluate on every change, without pressing the button": "Reevaluar con cada cambio, sin pulsar el bot\xF3n",
    "The case has changed: the results below are those of the case before the change.": "El caso ha cambiado: los resultados de abajo son los del caso antes del cambio.",
    "Changed by the last evaluation": "Cambi\xF3 con la \xFAltima evaluaci\xF3n",
    "before the change": "antes del cambio",
    "What the result said before the case was changed": "Lo que dec\xEDa el resultado antes de cambiar el caso",
    "Evaluating\u2026": "Evaluando\u2026",
    "Evaluated at": "Evaluado a las",
    "the case as edited": "el caso tal como se edit\xF3",
    "The facts of the case. Change a value, add or remove a fact, or pick another case; then Re-evaluate": "Los hechos del caso. Cambie un valor, a\xF1ada o quite un hecho, o elija otro caso; luego Reevaluar",
    "The facts the result still depends on: answer them to complete the case": "Los hechos de los que a\xFAn depende el resultado: resp\xF3ndalos para completar el caso",
    "The answer to the view's question for this case, worked out from the rules and the facts on the left": "La respuesta a la pregunta de la vista para este caso, calculada a partir de las reglas y los hechos de la izquierda",
    "The sections of the rules in order: which the case passes, and where it stops": "Las secciones de las reglas en orden: cu\xE1les pasa el caso y d\xF3nde se detiene",
    "Every step of the result that cites a source, in the order of the reasoning; \xA7 opens the passage": "Cada paso del resultado que cita una fuente, en el orden del razonamiento; \xA7 abre el pasaje",
    "The facts the result rests on; when it fails, the conditions it did not meet and why": "Los hechos en que se basa el resultado; cuando falla, las condiciones que no cumpli\xF3 y por qu\xE9",
    "The smallest changes to the facts of the case that would change the result": "Los cambios m\xE1s peque\xF1os en los hechos del caso que cambiar\xEDan el resultado",
    "Further answers about this case, one row per answer": "Otras respuestas sobre este caso, una fila por respuesta",
    "The same question asked of other scenarios of the program": "La misma pregunta hecha a otros escenarios del programa",
    "The documents the result cites, with the cited passages marked": "Los documentos que cita el resultado, con los pasajes citados marcados",
    "Every scenario of the program run through the view's question, beside the answer the scenario expects": "Cada escenario del programa con la pregunta de la vista, junto a la respuesta que el escenario espera",
    "A text filled in from the result, to copy into a letter or a note": "Un texto rellenado a partir del resultado, para copiar en una carta o una nota",
    "Run in LPS": "Ejecutar en LPS",
    "Legal View": "Vista jur\xEDdica",
    "Legal View of This LPS Program": "Vista jur\xEDdica de este programa LPS",
    "This is an LPS program: it runs in time, one event after another, instead of answering queries.": "Este es un programa LPS: se ejecuta en el tiempo, un evento tras otro, en lugar de responder consultas.",
    "Run this LPS program (the target language is: lps) in time with the LPS engine, in a new window: its timeline, state changes and explanations": "Ejecutar este programa LPS (el lenguaje objetivo es: lps) en el tiempo con el motor LPS, en una ventana nueva: su l\xEDnea de tiempo, cambios de estado y explicaciones",
    "The legal view of this LPS program: who may do what, when, and with which effect \u2014 each action's integrity constraints as one permission rule, each causal law as an effect \u2014 an ordinary Logical English program, opened in a new tab with the program's own calls as queries": "La vista jur\xEDdica de este programa LPS: qui\xE9n puede hacer qu\xE9, cu\xE1ndo y con qu\xE9 efecto \u2014 las restricciones de integridad de cada acci\xF3n como una regla de permiso, cada ley causal como un efecto \u2014 un programa Logical English corriente, abierto en una pesta\xF1a nueva con las llamadas del propio programa como consultas",
    "The legal view of this LPS program could not be drawn.": "No se pudo obtener la vista jur\xEDdica de este programa LPS.",
    "What kind of thing each thing of the case is. They stay in the case as they are.": "Qu\xE9 clase de cosa es cada cosa del caso. Se quedan en el caso tal como est\xE1n.",
    "Also stated": "Tambi\xE9n se afirma",
    "Some facts of the case cannot be read by the rules as written: the result may be wrong.": "Algunos hechos del caso no pueden ser le\xEDdos por las reglas tal como est\xE1n escritos: el resultado puede ser err\xF3neo.",
    "A value is written in a form the rules never read at that place (a number in quotes, a near miss of a value they read). Correct it and Re-evaluate.": "Un valor est\xE1 escrito de una forma que las reglas nunca leen en ese lugar (un n\xFAmero entre comillas, un valor casi igual a uno que leen). Corr\xEDjalo y Reeval\xFAe.",
    "The view flags the case when": "La vista se\xF1ala el caso cuando",
    "The result has more answers than are shown": "El resultado tiene m\xE1s respuestas de las que se muestran",
    "Thinking\u2026": "Pensando\u2026",
    "Only the questions the result can still depend on are asked": "Solo se hacen las preguntas de las que a\xFAn puede depender el resultado",
    "The value, as the rules read it": "El valor, tal como lo leen las reglas",
    "Next": "Siguiente",
    "State this value in the case and go on": "Afirmar este valor en el caso y seguir",
    "Not known": "Desconocido",
    "Leave this fact unstated": "Dejar este hecho sin afirmar",
    "Take back the last answer": "Retirar la \xFAltima respuesta",
    "Tests of": "Pruebas de",
    "Running the tests\u2026": "Ejecutando las pruebas\u2026",
    "only those that did not pass": "solo las que no pasaron",
    "(no answers)": "(sin respuestas)",
    "Hide the tests that passed": "Ocultar las pruebas que pasaron",
    "errors": "errores",
    "tests": "pruebas",
    'This program has no tests: a scenario states them with "<query> expects answers [...]".': 'Este programa no tiene pruebas: un escenario las declara con "<consulta> espera respuestas [...]".',
    "Got": "Obtenido",
    "Select this scenario and query in the query panel": "Seleccionar este escenario y esta consulta en el panel de consultas",
    "unknowns": "desconocidos",
    "Run the Program's Tests\u2026": "Ejecutar las Pruebas del Programa\u2026",
    "A new tab with an empty Logical English program": "Una pesta\xF1a nueva con un programa Logical English vac\xEDo",
    "Open a copy of a Logical English program published at a web address; its includes and cited documents resolve relative to that address": "Abrir una copia de un programa Logical English publicado en una direcci\xF3n web; sus inclusiones y documentos citados se resuelven respecto a esa direcci\xF3n",
    "Translate a file of another system into Logical English \u2014 deterministically, no LLM \u2014 and open the result in a new tab: what could not be translated is kept as TODO comments, and the file itself stays beside the program (File > Show the Original)": "Traducir un archivo de otro sistema a Logical English \u2014 de forma determinista, sin LLM \u2014 y abrir el resultado en una pesta\xF1a nueva: lo que no se pudo traducir queda como comentarios TODO, y el propio archivo queda junto al programa (Archivo > Mostrar el original)",
    "Import from Another System\u2026": "Importar de otro sistema\u2026",
    "Open a copy of one of the example programs this server keeps: your changes do not touch the server's file": "Abrir una copia de uno de los programas de ejemplo de este servidor: sus cambios no tocan el archivo del servidor",
    "Save the active program to the file it was opened from": "Guardar el programa activo en el archivo del que se abri\xF3",
    "Save the active program under a new name": "Guardar el programa activo con otro nombre",
    "Show the files this program was converted from (another system's rules, contract or product), kept in the sources folder beside it, in the source viewer": "Mostrar en el visor los archivos de los que se convirti\xF3 este programa (reglas, contrato o producto de otro sistema), guardados en la carpeta sources junto a \xE9l",
    "Show the Original\u2026": "Mostrar el original\u2026",
    "Cut the selection to the clipboard": "Cortar la selecci\xF3n al portapapeles",
    "Copy the selection to the clipboard": "Copiar la selecci\xF3n al portapapeles",
    "Paste the clipboard at the cursor": "Pegar el portapapeles en el cursor",
    "Find text in the program (Ctrl/Cmd+F)": "Buscar texto en el programa (Ctrl/Cmd+F)",
    "Find text and replace it": "Buscar texto y reemplazarlo",
    "Edit the program's scenarios in a form: each fact from one of the program's templates, one field per placeholder": "Editar los escenarios del programa en un formulario: cada hecho a partir de una de las plantillas del programa, un campo por hueco",
    "Build or edit the program's queries in a form, from its templates, joined with and / or and negated with not": "Construir o editar las consultas del programa en un formulario, a partir de sus plantillas, unidas con y / o y negadas con no",
    "Fold every rule and section to its first line, to see the outline": "Plegar cada regla y secci\xF3n en su primera l\xEDnea, para ver el esquema",
    "Unfold everything folded": "Desplegar todo lo plegado",
    "Light text on a dark background": "Texto claro sobre fondo oscuro",
    "Dark text on a light background": "Texto oscuro sobre fondo claro",
    "Maximum contrast, for low vision or bright rooms": "Contraste m\xE1ximo, para baja visi\xF3n o salas luminosas",
    "Smaller editor text": "Texto del editor m\xE1s peque\xF1o",
    "Medium editor text": "Texto del editor mediano",
    "Larger editor text": "Texto del editor m\xE1s grande",
    "Number the steps of an explanation hierarchically (1, 1.1, 1.2, \u2026)": "Numerar los pasos de una explicaci\xF3n jer\xE1rquicamente (1, 1.1, 1.2, \u2026)",
    "The API keys of the LLM providers, and the models the assistant uses (kept in this browser)": "Las claves de API de los proveedores de LLM y los modelos que usa el asistente (guardados en este navegador)",
    "How explanations are shown: the prefix of failed steps, per-rule failure detail, repeated explanations, important reasons": "C\xF3mo se muestran las explicaciones: el prefijo de los pasos fallidos, el detalle de fallos por regla, las explicaciones repetidas, las razones importantes",
    "Copy this answer's text to the clipboard": "Copiar el texto de esta respuesta al portapapeles",
    "This step is explained in full elsewhere in the explanation (repeats are hidden): go there": "Este paso se explica completo en otro punto de la explicaci\xF3n (las repeticiones est\xE1n ocultas): ir all\xED",
    "Copy the explanation, as indented text, to the clipboard": "Copiar la explicaci\xF3n, como texto sangrado, al portapapeles",
    "Copy the explanation as a Mermaid flowchart, to paste into Markdown or a Mermaid editor": "Copiar la explicaci\xF3n como diagrama de flujo Mermaid, para pegar en Markdown o en un editor Mermaid",
    "Open the explanation at the reason that weighs most for this answer": "Abrir la explicaci\xF3n en la raz\xF3n que m\xE1s pesa en esta respuesta",
    "Walk through the explanation one reason at a time, strongest first: answer Yes or Not yet, and it goes deeper only where needed (a separate window)": "Recorrer la explicaci\xF3n una raz\xF3n a la vez, la m\xE1s fuerte primero: responda S\xED o Todav\xEDa no, y solo profundiza donde hace falta (en una ventana aparte)",
    "This server has no translator from another system.": "Este servidor no tiene traductor de otro sistema.",
    "No original is kept for this program: it was not converted from another system's files (there is no sources folder beside it).": "No se guarda ning\xFAn original para este programa: no se convirti\xF3 a partir de archivos de otro sistema (no hay carpeta sources junto a \xE9l).",
    "The original files this program was converted from": "Los archivos originales de los que se convirti\xF3 este programa",
    "Open it in the source viewer": "Abrirlo en el visor de fuentes",
    "The legal view is drawn from an LPS program: this document does not declare the target language lps (or does not load).": "La vista jur\xEDdica se obtiene de un programa LPS: este documento no declara el lenguaje objetivo lps (o no se carga).",
    "Export to Another System\u2026": "Exportar a otro sistema\u2026",
    "Write this program in another system's format \u2014 deterministically, no LLM \u2014 with an exporter the server has for it (for instance a Bitcoin spending policy as a Miniscript policy): the result is shown to copy or save, with links to a public sandbox where there is one": "Escribir este programa en el formato de otro sistema \u2014 de forma determinista, sin LLM \u2014 con un exportador que el servidor tenga para \xE9l (por ejemplo una pol\xEDtica de gasto de Bitcoin como pol\xEDtica Miniscript): el resultado se muestra para copiar o guardar, con enlaces a un sandbox p\xFAblico cuando lo hay",
    "Exported as": "Exportado como",
    "Copy the exported text to the clipboard": "Copiar el texto exportado al portapapeles",
    "Save\u2026": "Guardar\u2026",
    "Save the exported text as a file": "Guardar el texto exportado como archivo",
    "Open in a new tab": "Abrir en una pesta\xF1a nueva",
    "Could not export": "No se pudo exportar",
    "No exporter on this server can write this program in another system's format.": "Ning\xFAn exportador de este servidor puede escribir este programa en el formato de otro sistema.",
    "Export this program as": "Exportar este programa como",
    "Not translated to": "No traducido a",
    "Go to this line": "Ir a esta l\xEDnea",
    "Feedback": "Comentarios",
    "Report a problem or send feedback": "Informar de un problema o enviar comentarios",
    "Description": "Descripci\xF3n",
    "What happened? What did you expect?": "\xBFQu\xE9 ocurri\xF3? \xBFQu\xE9 esperaba?",
    "Email": "Correo electr\xF3nico",
    "Thank you for your feedback!": "\xA1Gracias por sus comentarios!",
    "(required)": "(obligatorio)",
    "reference": "referencia",
    "warnings guide": "gu\xEDa de los avisos",
    "Help: running queries, scenarios and the engines": "Ayuda: ejecutar consultas, escenarios y los motores",
    "Step over": "Saltar por encima",
    "Step over (F10) \u2014 advance to the next goal at this level or above, without stopping inside the goals the current one calls.": "Saltar por encima (F10) \u2014 avanza hasta el siguiente objetivo en este nivel o superior, sin detenerse dentro de los objetivos que llama el actual.",
    "Breakpoint": "Punto de interrupci\xF3n",
    "The query did not finish within {n} seconds and was stopped: a rule may loop, or the search may be too large.": "La consulta no termin\xF3 en {n} segundos y se detuvo: una regla puede estar en bucle, o la b\xFAsqueda ser demasiado grande.",
    "Search the documentation": "Buscar en la documentaci\xF3n",
    "Search": "Buscar",
    "Search the documentation\u2026": "Buscar en la documentaci\xF3n\u2026",
    "Search the text of every document of this documentation (words that must all occur, or a phrase in quotes); right-click in the program for the documentation about what is under the cursor": "Buscar en el texto de todos los documentos de esta documentaci\xF3n (palabras que deben aparecer todas, o una frase entre comillas); clic derecho en el programa para la documentaci\xF3n sobre lo que est\xE1 bajo el cursor",
    "Documentation for this": "Documentaci\xF3n sobre esto",
    "Documentation for \u201C{w}\u201D": "Documentaci\xF3n sobre \u201C{w}\u201D",
    "Documentation for \u201C{w}\u201D, a keyword": "Documentaci\xF3n sobre \u201C{w}\u201D, una palabra clave",
    "Documentation for \u201C{w}\u201D, {what}": "Documentaci\xF3n sobre \u201C{w}\u201D, {what}",
    "a TODO comment": "un comentario TODO",
    "a comment": "un comentario",
    "a string": "una cadena de caracteres",
    "a date": "una fecha",
    "a number": "un n\xFAmero",
    "a variable": "una variable",
    "a word of a template": "una palabra de una plantilla",
    "an operator": "un operador",
    "Other systems: importing and exporting": "Otros sistemas: importar y exportar",
    "The map of every system Logical English translates from or to, how opening another system's file, Show the Original and exporting work, and the refusals.": "El mapa de todos los sistemas desde y hacia los que traduce Logical English, c\xF3mo funcionan abrir el archivo de otro sistema, Mostrar el original y exportar, y los rechazos.",
    "Other systems: import and export": "Otros sistemas: importar y exportar",
    "The map of the integrations with other rule and contract systems, and a document for each.": "El mapa de las integraciones con otros sistemas de reglas y de contratos, y un documento para cada uno.",
    "Start here: a hands-on tutorial that builds small programs \u2014 a tea party, a flying dragon, a slice of British nationality law, a tea shop \u2014 teaching how to write, query, test and debug LE in the editor, then citations, views and a second engine.": "Empiece aqu\xED: un tutorial pr\xE1ctico que construye peque\xF1os programas \u2014 una merienda, un drag\xF3n que vuela, un fragmento de la ley de nacionalidad brit\xE1nica, una teter\xEDa \u2014 y ense\xF1a a escribir, consultar, probar y depurar LE en el editor, y luego citas, vistas y un segundo motor.",
    "A hands-on tutorial: write, query, test and debug small LE programs.": "Un tutorial pr\xE1ctico: escribir, consultar, probar y depurar peque\xF1os programas LE.",
    "MENU LANGUAGE": "IDIOMA DE LOS MEN\xDAS",
    "The language of the menus, buttons and messages. The language of a program is set by the program's own first sentence, not here.": "El idioma de los men\xFAs, botones y mensajes. El idioma de un programa lo fija la primera oraci\xF3n del propio programa, no aqu\xED.",
    "Show the menus, buttons and messages in this language (the page reloads)": "Mostrar los men\xFAs, botones y mensajes en este idioma (la p\xE1gina se recarga)",
    "Copy the web address of this folder": "Copiar la direcci\xF3n web de esta carpeta",
    "(guide)": "(gu\xEDa)",
    "Logical English in other languages": "Logical English en otros idiomas",
    "Writing programs in Portuguese, Spanish, French, Italian or German, and choosing the language of the menus.": "Escribir programas en portugu\xE9s, espa\xF1ol, franc\xE9s, italiano o alem\xE1n, y elegir el idioma de los men\xFAs.",
    "About this folder": "Acerca de esta carpeta",
    "Copy the web address of this README": "Copiar la direcci\xF3n web de este README",
    "Sign in with Google": "Iniciar sesi\xF3n con Google",
    "Sign in with GitHub": "Iniciar sesi\xF3n con GitHub",
    "Or, with an account we created for you:": "O, con una cuenta que creamos para usted:",
    "Anybody may sign in with Google or GitHub. A licence is attached to the email address of the account.": "Cualquier persona puede iniciar sesi\xF3n con Google o GitHub. Una licencia queda asociada a la direcci\xF3n de correo de la cuenta.",
    "Signing in is not available on this server.": "Este servidor no ofrece inicio de sesi\xF3n.",
    "Search the examples": "Buscar en los ejemplos",
    "search \u2014 a few words, or a phrase in quotes": "b\xFAsqueda \u2014 unas palabras, o una frase entre comillas",
    "in names": "en los nombres",
    "in templates": "en las plantillas",
    "in the text": "en el texto",
    "everywhere": "en todas partes",
    "No example matches the search.": "Ning\xFAn ejemplo coincide con la b\xFAsqueda.",
    "Where to search: the names of the programs, their templates (the declaration sections), the whole text, or all three": "D\xF3nde buscar: los nombres de los programas, sus plantillas (las secciones de declaraciones), el texto completo, o los tres",
    "Open": "Abrir",
    "Type a few words to search the examples.": "Escriba unas palabras para buscar en los ejemplos.",
    "The search failed.": "La b\xFAsqueda fall\xF3.",
    "Waiting for the editor...": "Esperando al editor...",
    "No editor answered. Open the Source Graph from the editor: Misc > View Source Graph.": "Ning\xFAn editor respondi\xF3. Abra el grafo del programa desde el editor: Varios > Ver grafo del programa.",
    "Loading the program...": "Cargando el programa...",
    "The server no longer has the program loaded. Loading it again...": "El servidor ya no tiene el programa cargado. Carg\xE1ndolo de nuevo...",
    "The server could not build the graph: ": "El servidor no pudo construir el grafo: ",
    "unexpected reply": "respuesta inesperada",
    "The program has nothing to show: no templates, rules, facts, scenarios or queries.": "El programa no tiene nada que mostrar: ni plantillas, ni reglas, ni hechos, ni escenarios, ni consultas.",
    "Could not reach the server to build the graph.": "No se pudo contactar con el servidor para construir el grafo.",
    "The program could not be loaded: ": "No se pudo cargar el programa: ",
    "LE Contract Assistant": "LE Contract Assistant",
    "The LE Contract Assistant needs the LE Contract Assistant licence.": "El LE Contract Assistant requiere la licencia LE Contract Assistant.",
    "It writes the first draft of a Logical English program from a contract, its schedules and its cases.": "Escribe el primer borrador de un programa en Logical English a partir de un contrato, sus condiciones particulares y sus casos.",
    "Sign in with an account that holds the licence": "Inicie sesi\xF3n con una cuenta que tenga la licencia",
    "Write to support@logicalcontracts.com to ask for one.": "Escriba a support@logicalcontracts.com para pedir una.",
    "The LE Contract Assistant is not installed on this server.": "El LE Contract Assistant no est\xE1 instalado en este servidor.",
    "It is a licensed product of Logical Contracts (the LE Contract Assistant licence).": "Es un producto con licencia de Logical Contracts (la licencia LE Contract Assistant).",
    "Smart editing": "Edici\xF3n inteligente",
    "While you type a rule, a scenario or a query, offer the rest of the sentence from the program's templates (Tab moves between its places), and the section headings at the margin. Off: the editor offers only the words already in the document.": "Mientras escribe una regla, un escenario o una consulta, propone el resto de la frase a partir de las plantillas del programa (Tab pasa de un hueco al siguiente) y, en el margen, los t\xEDtulos de las secciones. Desactivada: el editor propone solo las palabras que ya est\xE1n en el documento.",
    "The question this view answers: the program has several, and says nothing of which matters most": "La pregunta que responde esta vista: el programa tiene varias y no dice cu\xE1l importa m\xE1s",
    "case {i} of {n}": "caso {i} de {n}",
    "covered by scenario {s}": "cubierto por el escenario {s}",
    "no scenario covers this case": "ning\xFAn escenario cubre este caso",
    "Add as scenario": "A\xF1adir como escenario",
    "Add to the program a scenario that meets this case": "A\xF1adir al programa un escenario que cumple este caso",
    "These are the answers found before the query was interrupted. There may be more.": "Estas son las respuestas encontradas antes de interrumpir la consulta. Puede haber m\xE1s.",
    "These are the answers found within {n} seconds, when the query was stopped. There may be more.": "Estas son las respuestas encontradas en {n} segundos, cuando se detuvo la consulta. Puede haber m\xE1s.",
    "Keep going": "Continuar",
    "Run the query again, with {n} seconds to find the answers.": "Ejecutar la consulta otra vez, con {n} segundos para encontrar las respuestas.",
    'This program is large. To answer in time, the explanations leave out why each condition of the form "it is not the case that ..." holds.': 'Este programa es grande. Para responder a tiempo, las explicaciones no muestran por qu\xE9 se cumple cada condici\xF3n de la forma "no es el caso que ...".',
    "Show the Ledger\u2026": "Mostrar el registro\u2026",
    "Show the ledger of a program translated from another system: for each element of the source, whether it was translated with its meaning unchanged, with a change of meaning (and why), or not at all": "Mostrar el registro de un programa traducido de otro sistema: para cada elemento del origen, si se tradujo sin cambio de significado, con un cambio de significado (y por qu\xE9), o no se tradujo",
    "Show the Ledger": "Mostrar el registro",
    "This program has no ledger: it was not translated from another system, or the translation was made more than a day ago and was not saved with its ledger.": "Este programa no tiene registro: no se tradujo de otro sistema, o la traducci\xF3n se hizo hace m\xE1s de un d\xEDa y no se guard\xF3 con su registro.",
    "Save the Ledger": "Guardar el registro",
    "Save the ledger as a file on your computer, beside the program": "Guardar el registro como archivo en su ordenador, junto al programa",
    "Open the ledger": "Abrir el registro",
    "The ledger says, for each element of the source, whether it was translated with its meaning unchanged, with a change of meaning (and why), or not at all. File > Show the Ledger opens it later.": "El registro dice, para cada elemento del origen, si se tradujo sin cambio de significado, con un cambio de significado (y por qu\xE9), o no se tradujo. Archivo > Mostrar el registro lo abre m\xE1s tarde.",
    "The server has a key: enter yours to use it instead": "El servidor tiene una clave: introduzca la suya para usarla en su lugar",
    "The server's key serves only these models:": "La clave del servidor solo sirve estos modelos:",
    "Without a key of your own, the server's key is used, within the server's limits. With your own key, there is no limit.": "Sin una clave propia, se usa la clave del servidor, dentro de los l\xEDmites del servidor. Con su propia clave, no hay l\xEDmite.",
    "This server has no language-model keys of its own.": "Este servidor no tiene claves propias de modelos de lenguaje.",
    "To use the assistants, enter a key of your own below.": "Para usar los asistentes, introduzca abajo una clave propia.",
    "The server has used all the money it may spend on language models for now.": "El servidor ya ha gastado todo el dinero que puede gastar en modelos de lenguaje por ahora.",
    "Without a key of your own, the assistants can use the server's keys with these models:": "Sin una clave propia, los asistentes pueden usar las claves del servidor con estos modelos:",
    "Without a key of your own, the assistants can use the server's keys with all the models of these providers:": "Sin una clave propia, los asistentes pueden usar las claves del servidor con todos los modelos de estos proveedores:",
    "The server's keys have limits.": "Las claves del servidor tienen l\xEDmites.",
    "With a key of your own, you can use every model of its provider, without limits.": "Con una clave propia, puede usar todos los modelos de su proveedor, sin l\xEDmites.",
    "your key": "su clave",
    "the server's key": "la clave del servidor",
    "needs your key": "necesita su clave",
    "This model needs a key of your own for its provider.": "Este modelo necesita una clave propia de su proveedor.",
    "Enter your key to continue": "Introduzca su clave para continuar",
    "The server's key cannot be used now: enter yours to continue.": "La clave del servidor no se puede usar ahora: introduzca la suya para continuar.",
    "Enter a key of your own in Misc \u25B8 API Keys & Assistant Settings.": "Introduzca una clave propia en Varios \u25B8 Claves de API y configuraci\xF3n del asistente.",
    "The assistant checked a changed version of the program, but did not save it.": "El asistente comprob\xF3 una versi\xF3n modificada del programa, pero no la guard\xF3.",
    "Put that version in the editor": "Poner esa versi\xF3n en el editor",
    "Find Cases": "Buscar casos",
    "Find cases": "Buscar casos",
    "Which cases make it the case that\u2026": "Qu\xE9 casos hacen que\u2026",
    "Is there a case in which\u2026": "Hay alg\xFAn caso en que\u2026",
    "Search every case the program allows, not only its scenarios: the cases in which a sentence holds, or one case that breaks a property (language reference \xA717.11)": "Busca todos los casos que el programa permite, no solo sus escenarios: los casos en que una frase es verdadera, o un caso que incumple una propiedad (referencia del lenguaje \xA717.11)",
    "List every case in which a sentence holds: what a scenario would have to say, and not say, for it to hold, with the scenarios of the program that meet each case": "Lista todos los casos en que una frase es verdadera: lo que un escenario tendr\xEDa que decir, y no decir, para que sea verdadera, con los escenarios del programa que cumplen cada caso",
    "Look for one case in which a sentence holds, for example a case that breaks a property of the program. The answer is the case, or the statement that there is no such case": "Busca un caso en que una frase es verdadera, por ejemplo un caso que incumple una propiedad del programa. La respuesta es el caso, o la declaraci\xF3n de que no hay tal caso",
    'Write the sentence as a condition of a rule, for example "a person gets rent support". Each answer is one case in which the sentence holds: what a scenario must say, and must not say. The answer also names the scenarios of the program that meet the case.': 'Escriba la frase como una condici\xF3n de una regla, por ejemplo "a person gets rent support". Cada respuesta es un caso en que la frase es verdadera: lo que un escenario debe decir, y no debe decir. La respuesta tambi\xE9n indica los escenarios del programa que cumplen el caso.',
    'Write the sentence as a condition of a rule, for example "a person is eligible and the person is excluded". To check a property, write what breaks the property. The answer is a case in which the sentence holds, or the statement that there is no such case.': 'Escriba la frase como una condici\xF3n de una regla, por ejemplo "a person is eligible and the person is excluded". Para comprobar una propiedad, escriba lo que la incumple. La respuesta es un caso en que la frase es verdadera, o la declaraci\xF3n de que no hay tal caso.',
    "The search runs as a custom query that you can change and run again.": "La b\xFAsqueda se ejecuta como una consulta personalizada que puede cambiar y volver a ejecutar.",
    "Save as a Readable Document\u2026": "Guardar como documento legible\u2026",
    "Save as a Readable Document": "Guardar como documento legible",
    "Make a document of this program for a person to read without the editor \u2014 every statement exactly as written, each sentence linked to where it is defined, with contents and an index of the templates \u2014 and open or save it as a web page, a PDF, a Word document or Markdown. The comments are left out unless you include them": "Hacer un documento de este programa para que una persona lo lea sin el editor \u2014 cada enunciado tal como est\xE1 escrito, cada frase enlazada con el lugar donde se define, con \xEDndice y un \xEDndice de las plantillas \u2014 y abrirlo o guardarlo como p\xE1gina web, PDF, documento Word o Markdown. Los comentarios quedan fuera, salvo que los incluya",
    "A document of the program for a person to read without the editor: every statement exactly as written, with contents, links from each sentence to where it is defined, and an index of the templates.": "Un documento del programa para que una persona lo lea sin el editor: cada enunciado tal como est\xE1 escrito, con \xEDndice, enlaces de cada frase al lugar donde se define y un \xEDndice de las plantillas.",
    "Web page (HTML)": "P\xE1gina web (HTML)",
    "PDF (printed from the browser)": "PDF (impreso desde el navegador)",
    "Word (.docx)": "Word (.docx)",
    "Markdown": "Markdown",
    "Format": "Formato",
    "Style": "Estilo",
    "Comments": "Comentarios",
    "Plain": "Sencillo",
    "Compact": "Compacto",
    "Legal": "Jur\xEDdico",
    "Colourful": "Colorido",
    "Editor colours": "Colores del editor",
    "How the web page looks when it opens. The page has a menu to change the style.": "El aspecto de la p\xE1gina web cuando se abre. La p\xE1gina tiene un men\xFA para cambiar el estilo.",
    "Include the comments of the program": "Incluir los comentarios del programa",
    "The comments are the author's notes and can be private, so they are left out unless you include them. A comment that starts with Copyright, Licence or Disclaimer is a notice: it is always kept, at the start of the document.": "Los comentarios son notas del autor y pueden ser privados, por eso quedan fuera, salvo que los incluya. Un comentario que empieza por Copyright, Licencia o Aviso es un aviso: se conserva siempre, al principio del documento.",
    "Open the document in a new tab of the browser": "Abrir el documento en una nueva pesta\xF1a del navegador",
    "Save the document as a file on your computer": "Guardar el documento como archivo en su ordenador",
    "Making the document\u2026": "Haciendo el documento\u2026",
    'The document opens in a new tab with the print dialog: choose "Save as PDF" there.': 'El documento se abre en una nueva pesta\xF1a con el di\xE1logo de impresi\xF3n: elija all\xED "Guardar como PDF".',
    "Untitled program": "Programa sin t\xEDtulo",
    "Knowledge base": "Base de conocimiento",
    "Included resources": "Recursos incluidos",
    "Services": "Servicios",
    "Kinds of things": "Tipos de cosas",
    "Fluents": "Fluentes",
    "Events": "Eventos",
    "Actions": "Acciones",
    "Constants": "Constantes",
    "Functions": "Funciones",
    "Decision table": "Tabla de decisi\xF3n",
    "View": "Vista",
    "Cells of a service": "Celdas de un servicio",
    "Section": "Secci\xF3n",
    "A program in Logical English": "Un programa en Espa\xF1ol L\xF3gico",
    "A program in Logical English for LPS (Logic Production System)": "Un programa en Espa\xF1ol L\xF3gico para LPS (Logic Production System)",
    "Contents": "\xCDndice",
    "Notices": "Avisos",
    "Index of templates": "\xCDndice de las plantillas",
    "Each template of the program, with the number of the statement that declares it, the statements that define it, and the statements that use it.": "Cada plantilla del programa, con el n\xFAmero del enunciado que la declara, los enunciados que la definen y los enunciados que la usan.",
    "declared in": "declarada en",
    "defined in": "definida en",
    "also defined in": "tambi\xE9n definida en",
    "used in": "usada en",
    "not defined by a rule": "no definida por una regla",
    "The comments of the program are not shown.": "Los comentarios del programa no se muestran.",
    "The comments of the program are shown in grey.": "Los comentarios del programa se muestran en gris.",
    "Print or save as PDF": "Imprimir o guardar como PDF",
    "How to read this document": "C\xF3mo leer este documento",
    "This document is the program, word for word. Each numbered statement is one statement of the program.": "Este documento es el programa, palabra por palabra. Cada enunciado numerado es un enunciado del programa.",
    "Words of Logical English itself, such as if, and, or": "Palabras del propio lenguaje, como si, y, o",
    "The words of a template: select them to go to where the sentence is defined": "Las palabras de una plantilla: selecci\xF3nelas para ir al lugar donde se define la frase",
    "The words of a template where a rule or a fact defines it": "Las palabras de una plantilla donde una regla o un hecho la define",
    "A variable: it stands for any thing of its kind": "Una variable: representa cualquier cosa de su tipo",
    "A value: one fixed thing, number or text": "Un valor: una cosa, n\xFAmero o texto fijo",
    "A place of a template, which a sentence fills": "Un lugar de una plantilla, que una frase rellena",
    "Template": "Plantilla",
    "Fluent": "Fluente",
    "Event": "Evento",
    "Action": "Acci\xF3n",
    "Constant": "Constante",
    "Function": "Funci\xF3n",
    "Rule": "Regla",
    "Fact": "Hecho",
    "Causal law": "Ley causal",
    "Reactive rule": "Regla reactiva",
    "Constraint": "Restricci\xF3n",
    "Initial state": "Estado inicial",
    "Goal": "Objetivo",
    "Setting": "Ajuste",
    "Expected answers": "Respuestas esperadas",
    "Fact of the scenario": "Hecho del escenario",
    "Included resource": "Recurso incluido",
    "Service": "Servicio",
    "Sentence of a view": "Frase de una vista",
    "Kind of thing": "Tipo de cosa",
    "Statement": "Enunciado",
    "Comment": "Comentario",
    "Made from {name} on {date}.": "Hecho a partir de {name} el {date}.",
    "The server did not answer, so the document was not made. Try again.": "El servidor no respondi\xF3, por eso el documento no se hizo. Int\xE9ntelo de nuevo.",
    "Copy link": "Copiar enlace",
    "The link opens the document only for people who are signed in to this server; anybody else is asked to sign in first.": "El enlace solo abre el documento para quien ha iniciado sesi\xF3n en este servidor; los dem\xE1s deben iniciar sesi\xF3n primero.",
    "It shows the program as the server keeps it, without your unsaved changes.": "Muestra el programa como lo guarda el servidor, sin sus cambios sin guardar.",
    "Link copied.": "Enlace copiado.",
    "This version of the editor runs in the browser and has no server, so a document has no address to share.": "Esta versi\xF3n del editor funciona en el navegador y no tiene servidor, por eso un documento no tiene direcci\xF3n para compartir.",
    "Only a program that the server keeps has a link: open the program from the server's examples.": "Solo un programa que el servidor guarda tiene enlace: abra el programa desde los ejemplos del servidor.",
    "Copy the address of this document, to send to somebody. It opens only for people who are signed in to this server.": "Copiar la direcci\xF3n de este documento, para enviarla a alguien. Solo se abre para quien ha iniciado sesi\xF3n en este servidor.",
    "The server did not answer. Check the connection and try again.": "El servidor no respondi\xF3. Compruebe la conexi\xF3n e int\xE9ntelo de nuevo.",
    "1 fact in the program": "1 hecho en el programa",
    "All the scenarios": "Todos los escenarios",
    "As a hierarchy: each box is below or after the boxes that use it": "Como jerarqu\xEDa: cada caja queda debajo o despu\xE9s de las cajas que la usan",
    "As a network: boxes that are connected come near each other": "Como red: las cajas conectadas quedan cerca unas de otras",
    'Below each condition, show in how many scenarios the condition is true (for example, "held in 2 of 5").': 'Debajo de cada condici\xF3n, mostrar en cu\xE1ntos escenarios la condici\xF3n es verdadera (por ejemplo, "verdadera en 2 de 5").',
    "Building the tree and running the scenarios...": "Construyendo el \xE1rbol y ejecutando los escenarios...",
    "CALCULATION OR COMPARISON": "C\xC1LCULO O COMPARACI\xD3N",
    "CONDITION": "CONDICI\xD3N",
    "Click: show it in the editor. Double-click: fold or unfold.": "Clic: mostrarlo en el editor. Doble clic: plegar o desplegar.",
    "Click: show which conditions are true in this scenario. Double-click: show the scenario in the editor.": "Clic: mostrar qu\xE9 condiciones son verdaderas en este escenario. Doble clic: mostrar el escenario en el editor.",
    "Copy a link that opens the graph on this box": "Copiar un enlace que abre el grafo en esta caja",
    "Copy the text of this box to the clipboard": "Copiar el texto de esta caja al portapapeles",
    "Could not reach the server to build the tree.": "No se pudo contactar con el servidor para construir el \xE1rbol.",
    "Depends-on": "Depende de",
    "Depth": "Profundidad",
    "Double-click: fold or unfold.": "Doble clic: plegar o desplegar.",
    "Error": "Error",
    "FACTS": "HECHOS",
    "Fail": "Falla",
    "From left to right": "De izquierda a derecha",
    "From top to bottom": "De arriba abajo",
    "GIVEN BY THE SCENARIOS": "DADO POR LOS ESCENARIOS",
    "GROUP OF CONDITIONS": "GRUPO DE CONDICIONES",
    "Get the graph again from the program in the editor, after you change the program": "Obtener de nuevo el grafo del programa en el editor, despu\xE9s de cambiar el programa",
    "Get the tree again from the program in the editor, after you change the program": "Obtener de nuevo el \xE1rbol del programa en el editor, despu\xE9s de cambiar el programa",
    "Held counts": "Recuentos",
    "How many levels of conditions to show around the query. More levels show more detail, but the tree gets larger.": "Cu\xE1ntos niveles de condiciones mostrar alrededor de la consulta. M\xE1s niveles muestran m\xE1s detalle, pero el \xE1rbol crece.",
    "How the boxes are put on the page": "C\xF3mo se colocan las cajas en la p\xE1gina",
    "In layers: each box is after the boxes that it uses": "En capas: cada caja queda despu\xE9s de las cajas que usa",
    "In rows and columns": "En filas y columnas",
    "Is-a": "Es un",
    "Logical English Graph View": "Grafo de Logical English",
    "Logical English Knowledge Graph": "Grafo de conocimiento de Logical English",
    "Logical English Radial Tree": "\xC1rbol radial de Logical English",
    "Move the graph to the centre of the window, at the same zoom": "Mover el grafo al centro de la ventana, con el mismo zoom",
    "NO": "NO",
    "NOT": "NO",
    "AND": "Y",
    "OR": "O",
    "FOR ALL": "PARA TODOS",
    "Negates": "Niega",
    "No editor answered. Open the Radial Tree from the editor: select a query, then Misc > Radial Tree.": "Ning\xFAn editor respondi\xF3. Abra el \xE1rbol radial desde el editor: seleccione una consulta y luego Varios > \xC1rbol radial.",
    "No query. Open the Radial Tree from the editor: select a query, then Misc > Radial Tree.": "Ninguna consulta. Abra el \xE1rbol radial desde el editor: seleccione una consulta y luego Varios > \xC1rbol radial.",
    "No scenario expects answers for this query.": "Ning\xFAn escenario espera respuestas para esta consulta.",
    "On a circle": "En un c\xEDrculo",
    "Pass": "Pasa",
    "Passed when the answers are the expected answers": "Pasa cuando las respuestas son las respuestas esperadas",
    "Put the graph again as a tree that starts at this box": "Colocar de nuevo el grafo como un \xE1rbol que empieza en esta caja",
    "QUERY": "CONSULTA",
    "RULE": "REGLA",
    "Radial Tree": "\xC1rbol radial",
    "Rules": "Reglas",
    "Select a query in the Query panel first. The Radial Tree shows one query of the program.": "Seleccione primero una consulta en el panel de consultas. El \xE1rbol radial muestra una consulta del programa.",
    "Show the conditions that come from facts: the facts of the program and the facts that the scenarios give.": "Mostrar las condiciones que vienen de hechos: los hechos del programa y los hechos que dan los escenarios.",
    "Show the facts of one scenario only, or of all the scenarios (None). The facts show when Facts and Scenarios are both selected below.": "Mostrar los hechos de un solo escenario, o de todos los escenarios (Ninguno). Los hechos aparecen cuando Hechos y Escenarios est\xE1n ambos seleccionados abajo.",
    "Show the facts: the sentences without conditions, in the knowledge base and (with Scenarios) in the scenarios": "Mostrar los hechos: las frases sin condiciones, en la base de conocimiento y (con Escenarios) en los escenarios",
    'Show the lines from a rule to each template that it uses with "it is not the case that"': 'Mostrar las l\xEDneas de una regla a cada plantilla que usa con "no es el caso que"',
    "Show the lines from a rule to the rules and facts that it depends on": "Mostrar las l\xEDneas de una regla a las reglas y hechos de los que depende",
    "Show the lines from a rule, a fact or a query to each template that it uses": "Mostrar las l\xEDneas de una regla, un hecho o una consulta a cada plantilla que usa",
    "Show the lines from a type to the type that it is a kind of": "Mostrar las l\xEDneas de un tipo al tipo del que es una clase",
    "Show the panel with the scenarios and their test results for this query. Click a scenario in the panel to show which conditions are true in it.": "Mostrar el panel con los escenarios y los resultados de sus pruebas para esta consulta. Haga clic en un escenario del panel para mostrar qu\xE9 condiciones son verdaderas en \xE9l.",
    "Show the queries: the questions that the program declares": "Mostrar las consultas: las preguntas que declara el programa",
    'Show the rules: the sentences with "if" that conclude something from conditions': 'Mostrar las reglas: las frases con "si" que concluyen algo a partir de condiciones',
    "Show the scenarios: the sets of facts that describe one case each": "Mostrar los escenarios: los conjuntos de hechos que describen un caso cada uno",
    'Show the templates: the sentence patterns that the program declares, for example "*a person* is happy"': 'Mostrar las plantillas: los patrones de frase que declara el programa, por ejemplo "*una persona* es feliz"',
    "Show the types: the kinds of thing in the templates (for example, a person), and which type is a kind of which": "Mostrar los tipos: las clases de cosa en las plantillas (por ejemplo, una persona), y qu\xE9 tipo es una clase de cu\xE1l",
    "Tests": "Pruebas",
    "The answers that the query gets in the scenario": "Las respuestas que la consulta obtiene en el escenario",
    'The answers that the scenario expects (its "expects answers" line)': 'Las respuestas que el escenario espera (su l\xEDnea "expects answers")',
    "The direction of the layers, for the ELK and Dagre layouts": "La direcci\xF3n de las capas, para las disposiciones ELK y Dagre",
    "The kinds of box that show in the graph": "Las clases de caja que aparecen en el grafo",
    "The kinds of line that show in the graph": "Las clases de l\xEDnea que aparecen en el grafo",
    "The program has no query with this name: ": "El programa no tiene ninguna consulta con este nombre: ",
    "The program has no scenarios.": "El programa no tiene escenarios.",
    "The scenario: the facts of one case": "El escenario: los hechos de un caso",
    'The selection is not a query. Select a query of the program (a "query ... is:" statement), then try again.': 'La selecci\xF3n no es una consulta. Seleccione una consulta del programa (una declaraci\xF3n "la consulta ... es:") e int\xE9ntelo de nuevo.',
    "The server could not build the tree: ": "El servidor no pudo construir el \xE1rbol: ",
    "The time limit stopped some checks: some counts are incomplete.": "El l\xEDmite de tiempo detuvo algunas comprobaciones: algunos recuentos est\xE1n incompletos.",
    "The tree is too large: some conditions are not unfolded.": "El \xE1rbol es demasiado grande: algunas condiciones no est\xE1n desplegadas.",
    "Type words to find the boxes that contain them. The other boxes become pale.": "Escriba palabras para encontrar las cajas que las contienen. Las otras cajas se vuelven p\xE1lidas.",
    "Types": "Tipos",
    "Unknown": "Desconocido",
    "Uses": "Usa",
    "YES": "S\xCD",
    "Zoom and move the graph so that all of it shows in the window": "Ajustar el zoom y la posici\xF3n para que todo el grafo aparezca en la ventana",
    "Zoom and move the tree so that all of it shows in the window": "Ajustar el zoom y la posici\xF3n para que todo el \xE1rbol aparezca en la ventana",
    "Zoom in": "Acercar",
    "Zoom out": "Alejar",
    "calculation or comparison": "c\xE1lculo o comparaci\xF3n",
    "facts in the program": "hechos en el programa",
    "folded: double-click to unfold": "plegado: doble clic para desplegar",
    "given by the scenarios": "dado por los escenarios",
    "held in": "verdadera en",
    "more conditions: double-click, or increase the depth": "m\xE1s condiciones: doble clic, o aumente la profundidad",
    "no rule or fact gives it": "ninguna regla o hecho la da",
    "none": "ninguna",
    "not checked (time limit)": "no comprobado (l\xEDmite de tiempo)",
    "of": "de",
    "recursive: see above": "recursiva: ver arriba",
    "scenarios. Click a scenario to show which conditions are true in it; click it again to show the counts.": "escenarios. Haga clic en un escenario para mostrar qu\xE9 condiciones son verdaderas en \xE9l; haga clic de nuevo para mostrar los recuentos.",
    "tests passed for this query.": "pruebas pasaron para esta consulta.",
    "unknown": "desconocido",
    "Show the query that is selected in the Query panel as a radial tree, in a new browser tab: the query at the centre, then the rules that can conclude it and their conditions, with the test results of the scenarios": "Mostrar la consulta seleccionada en el panel de consultas como \xE1rbol radial, en una nueva pesta\xF1a: la consulta en el centro, luego las reglas que pueden concluirla y sus condiciones, con los resultados de las pruebas de los escenarios",
    "decision table": "tabla de decisi\xF3n",
    "DECISION TABLE": "TABLA DE DECISI\xD3N",
    "not run (time limit)": "no ejecutado (l\xEDmite de tiempo)",
    "Write anyway, with residues": "Escribir de todos modos, con residuos",
    "Write anyway writes the parts that can be translated. Each part that cannot be translated, and each part that uses one, is added at the end as a comment, with its line and the reason.": "Escribir de todos modos escribe las partes que se pueden traducir. Cada parte que no se puede traducir, y cada parte que usa una, se a\xF1ade al final como comentario, con su l\xEDnea y el motivo.",
    "The facts to insert (untick a fact to leave it out):": "Los hechos que se insertar\xE1n (desmarque un hecho para dejarlo fuera):",
    "From the text": "Del texto",
    "Questions for you (the background rules disagree):": "Preguntas para usted (las reglas del contexto no coinciden):",
    "Left out, because the text states otherwise:": "Dejados fuera, porque el texto dice otra cosa:",
    "Noted, and no background rule used it:": "Anotado, y ninguna regla del contexto lo us\xF3:",
    "What the reader noted:": "Lo que anot\xF3 el lector:",
    "Applying the facts background\u2026": "Aplicando el contexto de los hechos\u2026",
    "Facts added by the facts background": "Hechos a\xF1adidos por el contexto de los hechos",
    "Apply the facts background": "Aplicar el contexto de los hechos",
    "Run the rules of the facts background on these facts, and add the facts that follow": "Ejecutar las reglas del contexto de los hechos sobre estos hechos, y a\xF1adir los hechos que resultan",
    "Insert": "Insertar",
    "Stopped: the goal is about to be proved.": "Detenido: el objetivo va a probarse.",
    "Stopped: the goal is proved.": "Detenido: el objetivo est\xE1 probado.",
    "Stopped: the goal cannot be proved.": "Detenido: el objetivo no se puede probar.",
    "Stopped: an error happened in the goal.": "Detenido: se produjo un error en el objetivo.",
    "Stopped at a breakpoint.": "Detenido en un punto de interrupci\xF3n.",
    "Stopped.": "Detenido.",
    "Translating {file}: this takes about {time}. You can cancel it.": "Traduciendo {file}: tarda unos {time}. Puede cancelarlo.",
    "Translating {file} takes longer than expected. You can cancel it.": "La traducci\xF3n de {file} tarda m\xE1s de lo previsto. Puede cancelarla.",
    "Time so far:": "Tiempo transcurrido:",
    "{n} seconds": "{n} segundos",
    "{n} minutes": "{n} minutos",
    "The translation was cancelled.": "La traducci\xF3n se cancel\xF3."
  },
  "fr": {
    "+ Add": "+ Ajouter",
    "+ Add Query": "+ Ajouter une requ\xEAte",
    "API Keys &amp; Assistant Settings": "Cl\xE9s d'API et param\xE8tres de l'Assistant",
    "API Keys &amp; Assistant Settings...": "Cl\xE9s d'API et param\xE8tres de l'Assistant...",
    "Add condition": "Ajouter une condition",
    "Add fact": "Ajouter un fait",
    "Add query": "Ajouter une requ\xEAte",
    "Anthropic API Key:": "Cl\xE9 d'API Anthropic :",
    "Ask the assistant (e.g., 'Fix indentation', 'Draft a program for...')": "Demandez \xE0 l'assistant (p. ex., \xAB Corrige l'indentation \xBB, \xAB R\xE9dige un programme pour... \xBB)",
    "Assistant Max Steps (1-50):": "\xC9tapes maximales de l'Assistant (1-50) :",
    "Assistant Model:": "Mod\xE8le de l'Assistant :",
    "Assume fact": "Supposer le fait",
    "Auto Layout": "Disposition automatique",
    "Cancel": "Annuler",
    "Center": "Centrer",
    "Choose a program": "Choisissez un programme",
    "Choose a program to explore.": "Choisissez un programme \xE0 explorer.",
    "Circle": "Cercle",
    "Clone Tool": "Outil de clonage",
    "Clone tool: click a node to duplicate it (needed when the proof uses the same rule more than once)": "Outil de clonage : cliquez sur un n\u0153ud pour le dupliquer (n\xE9cessaire quand la preuve utilise la m\xEAme r\xE8gle plus d'une fois)",
    "Close": "Fermer",
    "Close this panel": "Fermer ce panneau",
    "Collapse All": "Tout replier",
    "Failed to load examples.": "Impossible de charger les exemples.",
    "filter \u2014 type any part of a name": "filtre \u2014 tapez une partie d'un nom",
    "Loading examples...": "Chargement des exemples...",
    "loading\u2026": "chargement\u2026",
    "No example matches the filter.": "Aucun exemple ne correspond au filtre.",
    "The s(CASP) program could not be produced.": "Le programme s(CASP) n'a pas pu \xEAtre produit.",
    "condition": "condition",
    "Continue": "Continuer",
    "Continue (F5) \u2014 resume running until a breakpoint (click the margin left of a line number to set one), the next answer, or the end of the query.": "Continuer (F5) \u2014 reprend l'ex\xE9cution jusqu'\xE0 un point d'arr\xEAt (cliquez dans la marge \xE0 gauche du num\xE9ro d'une ligne pour en poser un), la r\xE9ponse suivante ou la fin de la requ\xEAte.",
    "Copy": "Copier",
    "Copy Answer": "Copier la r\xE9ponse",
    "Copy Explanation": "Copier l'explication",
    "Copy Mermaid": "Copier Mermaid",
    "Copy Node": "Copier le n\u0153ud",
    "Copy Scenario": "Copier le sc\xE9nario",
    "Copy URL": "Copier l'URL",
    "Copy as Mermaid diagram": "Copier comme diagramme Mermaid",
    "Copy the visible graph as a Mermaid diagram (text), pasteable into GitHub, Obsidian, mermaid.live\u2026": "Copier le graphe visible comme diagramme Mermaid (texte), collable dans GitHub, Obsidian, mermaid.live\u2026",
    "Custom Query:": "Requ\xEAte personnalis\xE9e :",
    "Custom Scenario Facts:": "Faits de sc\xE9nario personnalis\xE9s :",
    "Cut": "Couper",
    "Dagre (Hierarchical)": "Dagre (hi\xE9rarchique)",
    "Dark": "Sombre",
    "Dark Theme": "Th\xE8me sombre",
    "declaration": "d\xE9claration",
    "Detailed failure explanations (per-rule nodes)": "Explications d'\xE9chec d\xE9taill\xE9es (n\u0153uds par r\xE8gle)",
    "Direction": "Direction",
    "ELK (Layered)": "ELK (en couches)",
    "Edge Types": "Types d'ar\xEAtes",
    "Edit": "Modifier",
    "Edit Queries\u2026": "Modifier les requ\xEAtes\u2026",
    "Edit Scenarios\u2026": "Modifier les sc\xE9narios\u2026",
    "Enter facts here...": "Saisissez les faits ici...",
    "Enter query here...": "Saisissez la requ\xEAte ici...",
    "Expand All": "Tout d\xE9plier",
    "Explanation Drill": "Exploration de l'explication",
    "Explanation Drill\u2026": "Exploration de l'explication\u2026",
    "Explanations Preferences": "Pr\xE9f\xE9rences des explications",
    "fact": "fait",
    "File": "Fichier",
    "Filter programs": "Filtrer les programmes",
    "Filter\u2026": "Filtrer\u2026",
    "Find": "Rechercher",
    "Fit View": "Ajuster la vue",
    "Fit to Screen": "Ajuster \xE0 l'\xE9cran",
    "Fold all rules for this predicate": "Replier toutes les r\xE8gles de ce pr\xE9dicat",
    "Go back (to where you jumped from)": "Revenir (\xE0 l'endroit d'o\xF9 vous avez saut\xE9)",
    "Go to full sub-explanation": "Aller \xE0 la sous-explication compl\xE8te",
    "Google API Key:": "Cl\xE9 d'API Google :",
    "Grid": "Grille",
    "Groq API Key:": "Cl\xE9 d'API Groq :",
    "Help": "Aide",
    "Hide repeated explanations": "Masquer les explications r\xE9p\xE9t\xE9es",
    "High Contrast": "Contraste \xE9lev\xE9",
    "Home": "Accueil",
    "Horizontal (L\u2192R)": "Horizontal (G\u2192D)",
    "Insert into Editor": "Ins\xE9rer dans l'\xE9diteur",
    "Interrupt": "Interrompre",
    "Introduction to Logical English (tutorial)": "Introduction au Logical English (tutoriel)",
    "Keys and preferences are stored in your browser's local storage.": "Les cl\xE9s et les pr\xE9f\xE9rences sont conserv\xE9es dans le stockage local de votre navigateur.",
    "LE Debugger": "D\xE9bogueur LE",
    "LE Proof Game": "Jeu de la preuve LE",
    "Large": "Grand",
    "Layout": "Disposition",
    "Light": "Clair",
    "Light Mode": "Mode l\xE9ger",
    "Light Mode runs a fast, in-process Prolog loop. Uncheck for Deep Mode (full opencode agent with file/web/shell tools).": "Le Mode l\xE9ger ex\xE9cute une boucle Prolog rapide en interne. D\xE9cochez pour le Mode profond (agent opencode complet avec outils fichiers/web/terminal).",
    "Light Theme": "Th\xE8me clair",
    "Load": "Charger",
    "Loading models...": "Chargement des mod\xE8les...",
    "Logical English": "Logical English",
    "Logical English syntax (reference)": "Syntaxe du Logical English (r\xE9f\xE9rence)",
    "Medium": "Moyen",
    "Misc": "Divers",
    "Name": "Nom",
    "New": "Nouveau",
    "New from URL": "Nouveau \xE0 partir d'une URL",
    "New from URL...": "Nouveau \xE0 partir d'une URL...",
    "No definition found for": "Aucune d\xE9finition trouv\xE9e pour",
    "No occurrences found for": "Aucune occurrence trouv\xE9e pour",
    "No rules for": "Aucune r\xE8gle pour",
    "Node Types": "Types de n\u0153uds",
    "None": "Aucun",
    "Occurrences": "Occurrences",
    "Open Scenario Variations: alter the selected scenario and run one or more queries against the variation, in a separate window": "Ouvrir les Variations de sc\xE9nario : modifiez le sc\xE9nario s\xE9lectionn\xE9 et ex\xE9cutez une ou plusieurs requ\xEAtes sur la variation, dans une fen\xEAtre s\xE9par\xE9e",
    "Open example from server...": "Ouvrir un exemple du serveur...",
    "Open example from server": "Ouvrir un exemple du serveur",
    "Open the Proof Game: interactively build a proof of the selected query by connecting its facts and rules": "Ouvrir le Jeu de la preuve : construisez interactivement une preuve de la requ\xEAte s\xE9lectionn\xE9e en reliant ses faits et ses r\xE8gles",
    "Open...": "Ouvrir...",
    "OpenAI API Key:": "Cl\xE9 d'API OpenAI :",
    "PROLOG Equivalent": "\xC9quivalent PROLOG",
    "s(CASP) Equivalent": "\xC9quivalent s(CASP)",
    "Paste": "Coller",
    "Patch scenario": "Ajuster le sc\xE9nario",
    "Predicates Legend": "L\xE9gende des pr\xE9dicats",
    "Preferences...": "Pr\xE9f\xE9rences...",
    "Prefix for failed nodes:": "Pr\xE9fixe pour les n\u0153uds en \xE9chec :",
    "Proof Game": "Jeu de la preuve",
    "Query": "Requ\xEAte",
    "query": "requ\xEAte",
    "Query Editor": "\xC9diteur de requ\xEAtes",
    "Query:": "Requ\xEAte :",
    "Redraw from here": "Redessiner \xE0 partir d'ici",
    "Refresh": "Actualiser",
    "Replace": "Remplacer",
    "rule head": "t\xEAte de r\xE8gle",
    "Save": "Enregistrer",
    "Save As...": "Enregistrer sous...",
    "Scenario": "Sc\xE9nario",
    "Scenario Editor": "\xC9diteur de sc\xE9narios",
    "scenario fact": "fait de sc\xE9nario",
    "Scenario Variations": "Variations de sc\xE9nario",
    "Scenario:": "Sc\xE9nario :",
    "Search nodes...": "Rechercher des n\u0153uds...",
    "Select a query...": "S\xE9lectionnez une requ\xEAte...",
    "Select a scenario...": "S\xE9lectionnez un sc\xE9nario...",
    "Send": "Envoyer",
    "Send command to the LE Assistant": "Envoyer la commande \xE0 l'Assistant LE",
    "Show definition": "Afficher la d\xE9finition",
    "Show occurrences": "Afficher les occurrences",
    "Show Proof": "Montrer la preuve",
    "Show important reason": "Montrer la raison importante",
    "Small": "Petit",
    "Step": "Avancer",
    "Step (F11) \u2014 advance one step to the next goal being proved. The call stack and the VARIABLES panel update to show the new position and any bindings made so far.": "Avancer (F11) \u2014 avance d'un pas jusqu'au prochain objectif \xE0 prouver. La pile d'appels et le panneau VARIABLES se mettent \xE0 jour pour montrer la nouvelle position et les liaisons \xE9tablies jusque-l\xE0.",
    "Stop": "Arr\xEAter",
    "Stop \u2014 end the trace and the query.": "Arr\xEAter \u2014 termine le tra\xE7age et la requ\xEAte.",
    "The editor manual: files, queries, scenario/query editors, explanations.": "Le manuel de l'\xE9diteur : fichiers, requ\xEAtes, \xE9diteurs de sc\xE9narios/requ\xEAtes, explications.",
    "The language reference: every LE construct.": "La r\xE9f\xE9rence du langage : toutes les constructions LE.",
    "This prefix is prepended to failed nodes when copying explanations to plain text or HTML.": "Ce pr\xE9fixe est ajout\xE9 devant les n\u0153uds en \xE9chec lors de la copie des explications en texte brut ou en HTML.",
    "Together API Key:": "Cl\xE9 d'API Together :",
    "Trace": "Tracer",
    "Type Hierarchy": "Hi\xE9rarchie de types",
    "Unfold all rules for this predicate": "D\xE9plier toutes les r\xE8gles de ce pr\xE9dicat",
    "URL of a Logical English program:": "URL d'un programme Logical English :",
    "Using this editor (manual)": "Utiliser cet \xE9diteur (manuel)",
    "Vertical (T\u2192B)": "Vertical (H\u2192B)",
    "View Source Graph": "Voir le graphe du programme",
    "Visualize the program's templates, rules, facts, scenarios and queries as a dependency graph, in a new browser tab": "Visualiser les mod\xE8les, r\xE8gles, faits, sc\xE9narios et requ\xEAtes du programme sous forme de graphe de d\xE9pendances, dans un nouvel onglet du navigateur",
    "When on (the default), a sub-explanation that occurs several times in a success or failure explanation is shown once and tagged with its count. Turn off to see every occurrence in full (larger trees).": "Quand elle est activ\xE9e (par d\xE9faut), une sous-explication qui appara\xEEt plusieurs fois dans une explication de succ\xE8s ou d'\xE9chec est montr\xE9e une seule fois avec son nombre d'occurrences. D\xE9sactivez pour voir chaque occurrence en entier (arbres plus grands).",
    "When on, a failed predicate with several rules shows an intermediate node per rule (navigable to that rule), with each rule's failed sub-goals beneath it. Slower; off by default.": "Quand elle est activ\xE9e, un pr\xE9dicat en \xE9chec avec plusieurs r\xE8gles montre un n\u0153ud interm\xE9diaire par r\xE8gle (navigable vers cette r\xE8gle), avec les sous-objectifs en \xE9chec de chaque r\xE8gle en dessous. Plus lent ; d\xE9sactiv\xE9 par d\xE9faut.",
    "Zoom In": "Zoom avant",
    "Zoom Out": "Zoom arri\xE8re",
    "and": "et",
    "fCoSE (Default)": "fCoSE (par d\xE9faut)",
    "not": "non",
    "or": "ou",
    "query name": "nom de la requ\xEAte",
    "scenario name": "nom du sc\xE9nario",
    "Are you sure you want to miss the excitement of finding the proof yourself?": "\xCAtes-vous s\xFBr de vouloir manquer le plaisir de trouver la preuve vous-m\xEAme ?",
    "No proof found for this query.": "Aucune preuve trouv\xE9e pour cette requ\xEAte.",
    "No answer: build the proof that this query FAILS": "Aucune r\xE9ponse : construisez la preuve que cette requ\xEAte \xC9CHOUE",
    "(empty)": "(vide)",
    "A query name must be a single word or number (no spaces).": "Le nom d'une requ\xEAte doit \xEAtre un seul mot ou un nombre (sans espaces).",
    "A scenario name must be a single word (no spaces).": "Le nom d'un sc\xE9nario doit \xEAtre un seul mot (sans espaces).",
    "Accept?": "Accepter ?",
    "Not yet": "Pas encore",
    "Add a query first.": "Ajoutez d'abord une requ\xEAte.",
    "Add at least one condition to the query.": "Ajoutez au moins une condition \xE0 la requ\xEAte.",
    "Another...": "Une autre...",
    "Answer the highlighted question, or revise an earlier one.": "R\xE9pondez \xE0 la question mise en \xE9vidence, ou r\xE9visez une question ant\xE9rieure.",
    "Click to show this in the editor": "Cliquez pour l'afficher dans l'\xE9diteur",
    "Configure an LLM model first: in the main editor, Misc \u2192 API Keys\u2026": "Configurez d'abord un mod\xE8le LLM : dans l'\xE9diteur principal, Divers \u2192 Cl\xE9s d'API\u2026",
    "Connecting to debugger...": "Connexion au d\xE9bogueur...",
    "Copied to clipboard": "Copi\xE9 dans le presse-papiers",
    "Copied!": "Copi\xE9 !",
    "Copied": "Copi\xE9",
    "Copy URL is only available for existing examples.": "Copier l'URL n'est disponible que pour les exemples existants.",
    "Copy the query text:": "Copiez le texte de la requ\xEAte :",
    "Copy the scenario text:": "Copiez le texte du sc\xE9nario :",
    "Could not load the program on the server.": "Impossible de charger le programme sur le serveur.",
    "Could not reach the server.": "Impossible de joindre le serveur.",
    "Debugger connected. Initializing...": "D\xE9bogueur connect\xE9. Initialisation...",
    "Debugger disconnected.": "D\xE9bogueur d\xE9connect\xE9.",
    "Delete condition": "Supprimer la condition",
    "Delete this question": "Supprimer cette question",
    "Delete": "Supprimer",
    "Discard unsaved changes and load the selected query?": "Abandonner les modifications non enregistr\xE9es et charger la requ\xEAte s\xE9lectionn\xE9e ?",
    "Discard unsaved changes and load the selected scenario?": "Abandonner les modifications non enregistr\xE9es et charger le sc\xE9nario s\xE9lectionn\xE9 ?",
    "Done": "Termin\xE9",
    "Download": "T\xE9l\xE9charger",
    "Error connecting to server for game data.": "Erreur de connexion au serveur pour obtenir les donn\xE9es du jeu.",
    "Error executing query.": "Erreur lors de l'ex\xE9cution de la requ\xEAte.",
    "Error loading module: ": "Erreur lors du chargement du module : ",
    "Error: ": "Erreur : ",
    "Explanation": "Explication",
    "Failed to get game data from server.": "\xC9chec de l'obtention des donn\xE9es du jeu depuis le serveur.",
    "Failed to load example from server.": "\xC9chec du chargement de l'exemple depuis le serveur.",
    "Generate": "G\xE9n\xE9rer",
    "Generating and verifying\u2026": "G\xE9n\xE9ration et v\xE9rification\u2026",
    "Indent (nest this condition to bind tighter)": "Indenter (imbriquer cette condition pour une liaison plus \xE9troite)",
    "Insert anyway": "Ins\xE9rer quand m\xEAme",
    "Inserted into editor": "Ins\xE9r\xE9 dans l'\xE9diteur",
    "Interrupting\u2026": "Interruption\u2026",
    "Loading module on server...": "Chargement du module sur le serveur...",
    "Loading\u2026": "Chargement\u2026",
    "Mermaid diagram copied to clipboard": "Diagramme Mermaid copi\xE9 dans le presse-papiers",
    "New query": "Nouvelle requ\xEAte",
    "New scenario": "Nouveau sc\xE9nario",
    "New\u2026": "Nouveau\u2026",
    "No answers (false)": "Pas de r\xE9ponses (faux)",
    "No conditions yet \u2014 pick a template below and click \u201CAdd\u201D.": "Pas encore de conditions \u2014 choisissez un mod\xE8le ci-dessous et cliquez sur \xAB Ajouter \xBB.",
    "No explanation to drill.": "Aucune explication \xE0 explorer.",
    "No facts yet \u2014 pick a template below and click \u201CAdd\u201D.": "Pas encore de faits \u2014 choisissez un mod\xE8le ci-dessous et cliquez sur \xAB Ajouter \xBB.",
    "No model configured": "Aucun mod\xE8le configur\xE9",
    "No results returned.": "Aucun r\xE9sultat renvoy\xE9.",
    "No variables for this call.": "Pas de variables pour cet appel.",
    "Node copied to clipboard": "N\u0153ud copi\xE9 dans le presse-papiers",
    "Nothing else to show. Feel free to alter your choices above.": "Rien d'autre \xE0 montrer. Vous pouvez modifier vos choix ci-dessus.",
    "Please enter a custom query.": "Veuillez saisir une requ\xEAte personnalis\xE9e.",
    "Please give the query a name.": "Veuillez donner un nom \xE0 la requ\xEAte.",
    "Please give the scenario a name.": "Veuillez donner un nom au sc\xE9nario.",
    "Please select a query for the Proof Game.": "Veuillez s\xE9lectionner une requ\xEAte pour le Jeu de la preuve.",
    "Please select a query.": "Veuillez s\xE9lectionner une requ\xEAte.",
    "Please wait for the module to load.": "Veuillez attendre le chargement du module.",
    "Progress": "Progression",
    "Query failed.": "La requ\xEAte a \xE9chou\xE9.",
    "Query finished.": "Requ\xEAte termin\xE9e.",
    "Query interrupted.": "Requ\xEAte interrompue.",
    "Ready": "Pr\xEAt",
    "Regenerate": "R\xE9g\xE9n\xE9rer",
    "Remove query": "Retirer la requ\xEAte",
    "Results": "R\xE9sultats",
    "Running queries\u2026": "Ex\xE9cution des requ\xEAtes\u2026",
    "Scenario copied to clipboard": "Sc\xE9nario copi\xE9 dans le presse-papiers",
    "Write it in English": "\xC9crivez-le en fran\xE7ais",
    "Write it in English\u2026": "\xC9crivez-le en fran\xE7ais\u2026",
    "the LLM request failed.": "la demande au LLM a \xE9chou\xE9.",
    "Important reason: ": "Raison importante : ",
    "repeated sub-explanations": "sous-explications r\xE9p\xE9t\xE9es",
    "assumed": "suppos\xE9",
    "FAIL": "\xC9CHEC",
    "STOP": "ARR\xCAT",
    "Unindent": "D\xE9sindenter",
    "Language": "Langue",
    "Answers": "R\xE9ponses",
    "[Empty Scenario]": "[Sc\xE9nario vide]",
    "Bento Box": "Bo\xEEte Bento",
    "Bento Box\u2026": "Bo\xEEte Bento\u2026",
    "Render this answer's explanation as nested bento compartments, in a separate window": "Pr\xE9sente l'explication de cette r\xE9ponse sous forme de compartiments bento imbriqu\xE9s, dans une fen\xEAtre s\xE9par\xE9e",
    "Legend": "L\xE9gende",
    "Click a box to highlight its source in the editor.": "Cliquez sur une bo\xEEte pour mettre en \xE9vidence sa source dans l'\xE9diteur.",
    "No explanation to display.": "Aucune explication \xE0 afficher.",
    "QR code": "Code QR",
    "QR code\u2026": "Code QR\u2026",
    "Show a QR code that opens this document (with its selected scenario and query)": "Affiche un code QR qui ouvre ce document (avec le sc\xE9nario et la requ\xEAte s\xE9lectionn\xE9s)",
    "Scan to open this document.": "Scannez pour ouvrir ce document.",
    "The URL is too long for a QR code ({n} characters; the limit is {max}). Shorten the program, or save it as a server example and share its example URL instead.": "L'URL est trop longue pour un code QR ({n} caract\xE8res ; la limite est {max}). Raccourcissez le programme, ou enregistrez-le comme exemple sur le serveur et partagez l'URL de l'exemple.",
    "Unknowns": "Inconnus",
    "Scenarios": "Sc\xE9narios",
    "Queries": "Requ\xEAtes",
    "Templates": "Mod\xE8les",
    "Run": "Ex\xE9cuter",
    "Back": "Retour",
    "Question": "Question",
    "Logged in as: ": "Connect\xE9 en tant que : ",
    "Login": "Se connecter",
    "Logout": "Se d\xE9connecter",
    "Login Failed": "\xC9chec de la connexion",
    "Invalid email or password.": "Email ou mot de passe invalide.",
    "Try again": "R\xE9essayer",
    "Edit and Query: ": "Modifier et interroger : ",
    "[New Document]": "[Nouveau document]",
    "expand all": "tout d\xE9plier",
    "collapse all": "tout replier",
    "[show all]": "[tout montrer]",
    "Just run a program: ": "Ex\xE9cuter simplement un programme : ",
    "[Executive view]": "[Vue ex\xE9cutive]",
    "A minimalist, mobile-friendly way to pick a program, choose a scenario and question, and see the answer \u2014 no editing.": "Une fa\xE7on minimaliste et adapt\xE9e au mobile de choisir un programme, un sc\xE9nario et une question, et de voir la r\xE9ponse \u2014 sans \xE9dition.",
    "GitHub Repository": "D\xE9p\xF4t GitHub",
    "Documentation": "Documentation",
    "A Gentle Introduction to Logical English 2": "Une introduction en douceur au Logical English 2",
    "How to use the LE2 web application": "Comment utiliser l'application web LE2",
    "Logical English syntax summary": "R\xE9sum\xE9 de la syntaxe du Logical English",
    "Hello! I am your Logical English Assistant. How can I help you today?": "Bonjour ! Je suis votre Assistant Logical English. Comment puis-je vous aider aujourd'hui ?",
    "I have updated the editor content with the changes.": "J'ai mis \xE0 jour le contenu de l'\xE9diteur avec les modifications.",
    "Request completed in {n} seconds.": "Requ\xEAte termin\xE9e en {n} secondes.",
    "Request interrupted by user after {n} seconds.": "Requ\xEAte interrompue par l'utilisateur apr\xE8s {n} secondes.",
    "Other languages: ": "Autres langues : ",
    "Logical English (in English)": "Logical English (en anglais)",
    "Choose a language: ": "Choisissez une langue : ",
    "Test Suite": "Suite de tests",
    "Run All Tests": "Ex\xE9cuter tous les tests",
    "Email: ": "Email : ",
    "Password: ": "Mot de passe : ",
    "The editor manual: opening and saving files, running queries, the scenario and query editors, scenario variations, and reading the explanation trees.": "Le manuel de l'\xE9diteur : ouvrir et enregistrer des fichiers, ex\xE9cuter des requ\xEAtes, les \xE9diteurs de sc\xE9narios et de requ\xEAtes, les variations de sc\xE9nario et la lecture des arbres d'explication.",
    "The language reference: every construct \u2014 templates, rules, operators, aggregates, variables and types, dates, ontology, extensions \u2014 for looking things up as you write.": "La r\xE9f\xE9rence du langage : toutes les constructions \u2014 mod\xE8les, r\xE8gles, op\xE9rateurs, agr\xE9gats, variables et types, dates, ontologie, extensions \u2014 \xE0 consulter pendant que vous \xE9crivez.",
    "Larger important reasons": "Raisons importantes \xE9largies",
    'When on, the important reason for a failed query lists all of the deepest failed conditions ("it is not the case that X, nor that Y, nor that Z"), truncated after the third, instead of just the first.': "Quand elle est activ\xE9e, la raison importante d'une requ\xEAte en \xE9chec liste toutes les conditions en \xE9chec les plus profondes (\xAB il n'est pas le cas que X, ni que Y, ni que Z \xBB), tronqu\xE9e apr\xE8s la troisi\xE8me, au lieu de seulement la premi\xE8re.",
    "Always show engine choice": "Toujours afficher le choix du moteur",
    "Show engine choice only for non-Prolog": "Afficher le choix du moteur uniquement pour non-Prolog",
    "{n} occurrence(s); click one to go to it": "{n} occurrence(s) ; cliquez sur une pour y aller",
    "This is defined in the included resource": "Ceci est d\xE9fini dans la ressource incluse",
    "In the included resource": "Dans la ressource incluse",
    "line": "ligne",
    "rule": "r\xE8gle",
    "according to": "selon",
    "because": "parce que",
    "at": "\xE0",
    "Source": "Source",
    "Published at": "Publi\xE9 \xE0",
    "Open original": "Ouvrir l'original",
    "The program does not say where the text of this document is": "Le programme ne dit pas o\xF9 se trouve le texte de ce document",
    "Loading the document\u2026": "Chargement du document\u2026",
    "The quoted passage was not found in this text.": "Le passage cit\xE9 est introuvable dans ce texte.",
    "Show the source": "Afficher la source",
    "Show original text": "Afficher le texte original",
    "View Original Text": "Voir le texte original",
    "Show where what is under the cursor comes from: the passage of the document it cites, or of the files the program was converted from, highlighted in the source viewer": "Montrer d'o\xF9 vient ce qui est sous le curseur : le passage du document qu'il cite, ou des fichiers d'o\xF9 le programme a \xE9t\xE9 converti, surlign\xE9 dans la visionneuse",
    "Place the cursor in a Logical English program first.": "Placez d'abord le curseur dans un programme Logical English.",
    "The program could not be loaded, so no passage was looked for; these are its originals.": "Le programme n'a pas pu \xEAtre charg\xE9, aucun passage n'a donc \xE9t\xE9 cherch\xE9 ; voici ses originaux.",
    "No passage of the original was located for what is under the cursor: here is the original instead.": "Aucun passage de l'original n'a \xE9t\xE9 localis\xE9 pour ce qui est sous le curseur : voici l'original.",
    "This program keeps no original text: it cites no document whose text or address it gives, and it was not converted from another system's files (there is no sources folder beside it).": "Ce programme ne conserve aucun texte original : il ne cite aucun document dont il donne le texte ou l'adresse, et il n'a pas \xE9t\xE9 converti depuis les fichiers d'un autre syst\xE8me (il n'y a pas de dossier sources \xE0 c\xF4t\xE9).",
    "the passage that states it": "le passage qui l'\xE9nonce",
    'Where the document states this fact: the passage, or "according to \u2026", "as stated in \u2026 at \u2026"': "O\xF9 le document \xE9nonce ce fait : le passage, ou \xAB selon \u2026 \xBB, \xAB comme indiqu\xE9 dans \u2026 \xE0 \u2026 \xBB",
    "Cite the passage that states this fact": "Citer le passage qui \xE9nonce ce fait",
    "Citations": "Citations",
    "Full explanation": "Explication compl\xE8te",
    "Flip\u2026": "Inverser\u2026",
    "Which minimal change to the scenario would flip the outcome? Asks a flip query about the selected answer (or the query), as a custom query you can edit": "Quel changement minimal du sc\xE9nario inverserait le r\xE9sultat ? Pose une requ\xEAte d'inversion sur la r\xE9ponse s\xE9lectionn\xE9e (ou la requ\xEAte), comme requ\xEAte personnalis\xE9e modifiable",
    "Flip the outcome": "Inverser le r\xE9sultat",
    "Flip": "Inverser",
    "The answers are the smallest sets of scenario facts to add or remove that make it so, each with the proof it then has. The flip runs on the selected scenario, as a custom query you can edit and run again.": "Les r\xE9ponses sont les plus petits ensembles de faits du sc\xE9nario \xE0 ajouter ou retirer pour qu'il en soit ainsi, chacun avec la preuve qu'il donne alors. L'inversion porte sur le sc\xE9nario s\xE9lectionn\xE9, comme requ\xEAte personnalis\xE9e que vous pouvez modifier et relancer.",
    "From a document": "\xC0 partir d'un document",
    "Paste or fetch the document text below: each fact will cite the passage that states it.": "Collez ou r\xE9cup\xE9rez ci-dessous le texte du document : chaque fait citera le passage qui l'\xE9nonce.",
    "Document name, e.g. ruling NY N362700": "Nom du document, p. ex. ruling NY N362700",
    "Address of its text: a URL, or a file beside the program": "Adresse du texte : une URL, ou un fichier \xE0 c\xF4t\xE9 du programme",
    "Fetch text": "R\xE9cup\xE9rer le texte",
    "Provenance": "Provenance",
    "New tab": "Nouvel onglet",
    "The queries and the assistant are about this program": "Les requ\xEAtes et l'assistant portent sur ce programme",
    "You have unsaved changes. Close this tab anyway?": "Vous avez des modifications non enregistr\xE9es. Fermer cet onglet quand m\xEAme ?",
    "Could not open the included resource": "Impossible d'ouvrir la ressource incluse",
    "Views": "Vues",
    "Without a view": "Sans vue",
    "New case": "Nouveau cas",
    "The case": "Le cas",
    "Judgments": "Jugements",
    "Other facts": "Autres faits",
    "Facts": "Faits",
    "not stated": "non indiqu\xE9",
    "not met": "non rempli",
    "Why not": "Pourquoi pas",
    "one of": "l\u2019un de",
    "The text the model wrote:": "Le texte \xE9crit par le mod\xE8le :",
    "No \u2014 no answers for this query.": "Non \u2014 cette requ\xEAte n\u2019a pas de r\xE9ponse.",
    "given": "\xE9tant donn\xE9",
    "State it": "L'indiquer",
    "No answer": "Pas de r\xE9ponse",
    "assuming": "en supposant",
    "No sections to check.": "Aucune section \xE0 v\xE9rifier.",
    "passed": "pass\xE9e",
    "failed": "\xE9chou\xE9e",
    "not reached": "non atteinte",
    "No cited steps.": "Aucune \xE9tape cit\xE9e.",
    "yes": "oui",
    "no": "non",
    "No reasons to show.": "Aucune raison \xE0 montrer.",
    "No documents cited.": "Aucun document cit\xE9.",
    "What would change this?": "Qu'est-ce qui changerait cela ?",
    "Searching\u2026": "Recherche\u2026",
    "No change of up to three facts would change it.": "Aucun changement d'au plus trois faits ne le changerait.",
    "change sets": "ensembles de changements",
    "Answering": "R\xE9pondre",
    "to": "\xE0",
    "None.": "Aucun.",
    "Answer": "R\xE9ponse",
    "fails at": "\xE9choue \xE0",
    "Run all cases": "Ex\xE9cuter tous les cas",
    "Stop running cases": "Arr\xEAter l\u2019ex\xE9cution des cas",
    "Stopping\u2026": "Arr\xEAt\u2026",
    "Running case {i} of {n}\u2026": "Ex\xE9cution du cas {i} sur {n}\u2026",
    "Stopped after {i} of {n} cases.": "Arr\xEAt\xE9 apr\xE8s {i} cas sur {n}.",
    "{n} cases run.": "{n} cas ex\xE9cut\xE9s.",
    "Opening the view\u2026": "Ouverture de la vue\u2026",
    "Case": "Cas",
    "Result": "R\xE9sultat",
    "Expected": "Attendu",
    "Nothing is missing.": "Rien ne manque.",
    "No fact of the case would give a result on its own.": "Aucun fait du cas ne donnerait \xE0 lui seul un r\xE9sultat.",
    "Yes, state it": "Oui, l'indiquer",
    "Running\u2026": "Ex\xE9cution\u2026",
    "of at most": "sur au plus",
    "Yes": "Oui",
    "No": "Non",
    "Not sure": "Pas s\xFBr",
    "Why": "Pourquoi",
    "not sure": "pas s\xFBr",
    "Change an answer": "Changer une r\xE9ponse",
    "What is missing": "Ce qui manque",
    "Stage": "Stade",
    "Reasons": "Raisons",
    "Compare": "Comparer",
    "Documents": "Documents",
    "Cases": "Cas",
    "Draft": "Brouillon",
    "Find the smallest changes": "Trouver les plus petits changements",
    "No text attached to these documents: the program says where each is cited, not where its text is.": "Aucun texte associ\xE9 \xE0 ces documents : le programme dit o\xF9 chacun est cit\xE9, pas o\xF9 se trouve son texte.",
    "Show all": "Tout afficher",
    "passage": "passage",
    "passages": "passages",
    "Generate LE view": "G\xE9n\xE9rer une vue LE",
    "Draft a view for this program (docs/user/reference/language.md \xA717.10): the section that says how a screen shows it \u2014 its case facts, its result, what is shown beside it": "Esquisser une vue pour ce programme (docs/user/reference/language.md \xA717.10) : la section qui dit comment un \xE9cran le montre \u2014 les faits du cas, le r\xE9sultat, ce qui est montr\xE9 \xE0 c\xF4t\xE9",
    "The program must load without errors before a view can be drafted.": "Le programme doit se charger sans erreur avant qu'une vue puisse \xEAtre esquiss\xE9e.",
    "I drafted a view at the end of the program:": "J'ai esquiss\xE9 une vue \xE0 la fin du programme :",
    "It lists every fact a case can state as one group, and shows the result of the first query. Edit it: group the facts under titles, head the result by the value that matters, word the questions for an interview. The verifier checks what it names.": "Elle liste tous les faits qu'un cas peut \xE9noncer en un groupe et montre le r\xE9sultat de la premi\xE8re requ\xEAte. Modifiez-la : groupez les faits sous des titres, mettez en t\xEAte la valeur qui compte, r\xE9digez les questions d'un entretien. Le v\xE9rificateur contr\xF4le ce qu'elle nomme.",
    "Open the view": "Ouvrir la vue",
    "Refine the view section at the end of the program: group its facts under short titles, head the result by the value that matters, and add questions or a draft where they help. Use only the view sentences of docs/user/reference/language.md \xA717.10.": "Affinez la section de vue \xE0 la fin du programme : groupez ses faits sous des titres courts, mettez en t\xEAte la valeur qui compte et ajoutez des questions ou un brouillon l\xE0 o\xF9 ils aident. N'utilisez que les phrases de vue de docs/user/reference/language.md \xA717.10.",
    "provided that": "pourvu que",
    "The result holds provided that it does.": "Le r\xE9sultat vaut pourvu que cela vaille.",
    "Open Executive View": "Ouvrir la vue ex\xE9cutive",
    "Run the program as its users see it, without its text: the executive view, with the program's views, in a new window": "Ex\xE9cuter le programme tel que ses utilisateurs le voient, sans son texte : la vue ex\xE9cutive, avec les vues du programme, dans une nouvelle fen\xEAtre",
    "The editor's copy of this program is not in this browser: this is the program as saved.": "La copie de l'\xE9diteur de ce programme n'est pas dans ce navigateur : voici le programme tel qu'enregistr\xE9.",
    "Automatic view": "Vue automatique",
    "Drawing the view\u2026": "Construction de la vue\u2026",
    "No view could be drawn from this program.": "Aucune vue n'a pu \xEAtre tir\xE9e de ce programme.",
    "Drawn from the program itself. To change it, the LE Assistant of the editor writes it out: Generate LE view.": "Tir\xE9e du programme lui-m\xEAme. Pour la modifier, l'Assistant LE de l'\xE9diteur l'\xE9crit : G\xE9n\xE9rer une vue LE.",
    "Could not open": "Impossible d'ouvrir",
    "no answer from the server": "pas de r\xE9ponse du serveur",
    "translated from": "traduit de",
    "fragment(s) could not be translated: they are in the program as TODO comments.": "fragment(s) n'ont pas pu \xEAtre traduits : ils sont dans le programme sous forme de commentaires TODO.",
    "Everything was translated.": "Tout a \xE9t\xE9 traduit.",
    "What the translator did. The program is open in a new tab; save it with File > Save As.": "Ce qu'a fait le traducteur. Le programme est ouvert dans un nouvel onglet ; enregistrez-le avec Fichier > Enregistrer sous.",
    "translated on opening": "traduit \xE0 l'ouverture",
    "One of the program's scenarios as the case, or a new case to fill in": "Un des sc\xE9narios du programme comme cas, ou un nouveau cas \xE0 remplir",
    "The kinds of fact this group can state": "Les sortes de faits que ce groupe peut \xE9noncer",
    "Add a fact of the kind chosen": "Ajouter un fait de la sorte choisie",
    "A group of facts, as the view names it": "Un groupe de faits, tel que la vue le nomme",
    "The case does not state this fact: click to state it": "Le cas n'\xE9nonce pas ce fait : cliquez pour l'\xE9noncer",
    "The case meets this section": "Le cas satisfait cette section",
    "The case stops here: this section is not met": "Le cas s'arr\xEAte ici : cette section n'est pas satisfaite",
    "Not reached: an earlier section stopped the case": "Non atteinte : une section ant\xE9rieure a arr\xEAt\xE9 le cas",
    "Copy to the clipboard": "Copier dans le presse-papiers",
    "The case says nothing about this": "Le cas ne dit rien \xE0 ce sujet",
    "The case states something else": "Le cas \xE9nonce autre chose",
    "Search for the fewest facts (up to three) to add or remove that would change the result": "Chercher le moins de faits (jusqu'\xE0 trois) \xE0 ajouter ou retirer qui changeraient le r\xE9sultat",
    "Run every scenario of the program through the view's question and compare with what it expects": "Passer chaque sc\xE9nario du programme par la question de la vue et comparer \xE0 ce qu'il attend",
    "State this fact in the case": "\xC9noncer ce fait dans le cas",
    "State the fact with this value (one the rules read)": "\xC9noncer le fait avec cette valeur (une que les r\xE8gles lisent)",
    "State the fact, then fill in its value": "\xC9noncer le fait, puis remplir sa valeur",
    "Re-evaluate": "R\xE9\xE9valuer",
    "Work out the result again from the facts of the case as they are now": "Recalculer le r\xE9sultat \xE0 partir des faits du cas tels qu'ils sont maintenant",
    "automatically": "automatiquement",
    "Re-evaluate on every change, without pressing the button": "R\xE9\xE9valuer \xE0 chaque changement, sans appuyer sur le bouton",
    "The case has changed: the results below are those of the case before the change.": "Le cas a chang\xE9 : les r\xE9sultats ci-dessous sont ceux du cas avant le changement.",
    "Changed by the last evaluation": "Chang\xE9 par la derni\xE8re \xE9valuation",
    "before the change": "avant le changement",
    "What the result said before the case was changed": "Ce que disait le r\xE9sultat avant que le cas change",
    "Evaluating\u2026": "\xC9valuation\u2026",
    "Evaluated at": "\xC9valu\xE9 \xE0",
    "the case as edited": "le cas tel que modifi\xE9",
    "The facts of the case. Change a value, add or remove a fact, or pick another case; then Re-evaluate": "Les faits du cas. Changez une valeur, ajoutez ou retirez un fait, ou choisissez un autre cas ; puis R\xE9\xE9valuer",
    "The facts the result still depends on: answer them to complete the case": "Les faits dont le r\xE9sultat d\xE9pend encore : r\xE9pondez-y pour compl\xE9ter le cas",
    "The answer to the view's question for this case, worked out from the rules and the facts on the left": "La r\xE9ponse \xE0 la question de la vue pour ce cas, calcul\xE9e \xE0 partir des r\xE8gles et des faits \xE0 gauche",
    "The sections of the rules in order: which the case passes, and where it stops": "Les sections des r\xE8gles dans l'ordre : celles que le cas passe, et o\xF9 il s'arr\xEAte",
    "Every step of the result that cites a source, in the order of the reasoning; \xA7 opens the passage": "Chaque \xE9tape du r\xE9sultat qui cite une source, dans l'ordre du raisonnement ; \xA7 ouvre le passage",
    "The facts the result rests on; when it fails, the conditions it did not meet and why": "Les faits sur lesquels repose le r\xE9sultat ; en cas d'\xE9chec, les conditions non satisfaites et pourquoi",
    "The smallest changes to the facts of the case that would change the result": "Les plus petits changements aux faits du cas qui changeraient le r\xE9sultat",
    "Further answers about this case, one row per answer": "D'autres r\xE9ponses sur ce cas, une ligne par r\xE9ponse",
    "The same question asked of other scenarios of the program": "La m\xEAme question pos\xE9e \xE0 d'autres sc\xE9narios du programme",
    "The documents the result cites, with the cited passages marked": "Les documents que cite le r\xE9sultat, avec les passages cit\xE9s marqu\xE9s",
    "Every scenario of the program run through the view's question, beside the answer the scenario expects": "Chaque sc\xE9nario du programme pass\xE9 par la question de la vue, \xE0 c\xF4t\xE9 de la r\xE9ponse que le sc\xE9nario attend",
    "A text filled in from the result, to copy into a letter or a note": "Un texte rempli \xE0 partir du r\xE9sultat, \xE0 copier dans une lettre ou une note",
    "Run in LPS": "Ex\xE9cuter en LPS",
    "Legal View": "Vue juridique",
    "Legal View of This LPS Program": "Vue juridique de ce programme LPS",
    "This is an LPS program: it runs in time, one event after another, instead of answering queries.": "Ceci est un programme LPS : il s'ex\xE9cute dans le temps, un \xE9v\xE9nement apr\xE8s l'autre, au lieu de r\xE9pondre \xE0 des requ\xEAtes.",
    "Run this LPS program (the target language is: lps) in time with the LPS engine, in a new window: its timeline, state changes and explanations": "Ex\xE9cuter ce programme LPS (le langage cible est : lps) dans le temps avec le moteur LPS, dans une nouvelle fen\xEAtre : sa chronologie, ses changements d'\xE9tat et ses explications",
    "The legal view of this LPS program: who may do what, when, and with which effect \u2014 each action's integrity constraints as one permission rule, each causal law as an effect \u2014 an ordinary Logical English program, opened in a new tab with the program's own calls as queries": "La vue juridique de ce programme LPS : qui peut faire quoi, quand et avec quel effet \u2014 les contraintes d'int\xE9grit\xE9 de chaque action comme une r\xE8gle de permission, chaque loi causale comme un effet \u2014 un programme Logical English ordinaire, ouvert dans un nouvel onglet avec les appels du programme comme requ\xEAtes",
    "The legal view of this LPS program could not be drawn.": "La vue juridique de ce programme LPS n'a pas pu \xEAtre tir\xE9e.",
    "What kind of thing each thing of the case is. They stay in the case as they are.": "La sorte de chaque chose du cas. Elles restent dans le cas telles quelles.",
    "Also stated": "\xC9galement \xE9nonc\xE9",
    "Some facts of the case cannot be read by the rules as written: the result may be wrong.": "Certains faits du cas ne peuvent pas \xEAtre lus par les r\xE8gles tels qu'ils sont \xE9crits : le r\xE9sultat peut \xEAtre faux.",
    "A value is written in a form the rules never read at that place (a number in quotes, a near miss of a value they read). Correct it and Re-evaluate.": "Une valeur est \xE9crite sous une forme que les r\xE8gles ne lisent jamais \xE0 cet endroit (un nombre entre guillemets, une valeur proche d'une qu'elles lisent). Corrigez-la et R\xE9\xE9valuez.",
    "The view flags the case when": "La vue signale le cas quand",
    "The result has more answers than are shown": "Le r\xE9sultat a plus de r\xE9ponses que celles affich\xE9es",
    "Thinking\u2026": "R\xE9flexion\u2026",
    "Only the questions the result can still depend on are asked": "Seules les questions dont le r\xE9sultat peut encore d\xE9pendre sont pos\xE9es",
    "The value, as the rules read it": "La valeur, telle que les r\xE8gles la lisent",
    "Next": "Suivant",
    "State this value in the case and go on": "\xC9noncer cette valeur dans le cas et continuer",
    "Not known": "Inconnu",
    "Leave this fact unstated": "Laisser ce fait non \xE9nonc\xE9",
    "Take back the last answer": "Reprendre la derni\xE8re r\xE9ponse",
    "Tests of": "Tests de",
    "Running the tests\u2026": "Ex\xE9cution des tests\u2026",
    "only those that did not pass": "seulement ceux qui n'ont pas r\xE9ussi",
    "(no answers)": "(aucune r\xE9ponse)",
    "Hide the tests that passed": "Masquer les tests r\xE9ussis",
    "errors": "erreurs",
    "tests": "tests",
    'This program has no tests: a scenario states them with "<query> expects answers [...]".': `Ce programme n'a pas de tests : un sc\xE9nario les \xE9nonce avec "<requ\xEAte> attend r\xE9ponses [...]".`,
    "Got": "Obtenu",
    "Select this scenario and query in the query panel": "S\xE9lectionner ce sc\xE9nario et cette requ\xEAte dans le panneau des requ\xEAtes",
    "unknowns": "inconnues",
    "Run the Program's Tests\u2026": "Ex\xE9cuter les Tests du Programme\u2026",
    "A new tab with an empty Logical English program": "Un nouvel onglet avec un programme Logical English vide",
    "Open a copy of a Logical English program published at a web address; its includes and cited documents resolve relative to that address": "Ouvrir une copie d'un programme Logical English publi\xE9 \xE0 une adresse web ; ses inclusions et documents cit\xE9s se r\xE9solvent par rapport \xE0 cette adresse",
    "Translate a file of another system into Logical English \u2014 deterministically, no LLM \u2014 and open the result in a new tab: what could not be translated is kept as TODO comments, and the file itself stays beside the program (File > Show the Original)": "Traduire un fichier d'un autre syst\xE8me en Logical English \u2014 de fa\xE7on d\xE9terministe, sans LLM \u2014 et ouvrir le r\xE9sultat dans un nouvel onglet : ce qui n'a pas pu \xEAtre traduit reste en commentaires TODO, et le fichier lui-m\xEAme reste \xE0 c\xF4t\xE9 du programme (Fichier > Afficher l'original)",
    "Import from Another System\u2026": "Importer depuis un autre syst\xE8me\u2026",
    "Open a copy of one of the example programs this server keeps: your changes do not touch the server's file": "Ouvrir une copie d'un des programmes d'exemple de ce serveur : vos modifications ne touchent pas le fichier du serveur",
    "Save the active program to the file it was opened from": "Enregistrer le programme actif dans le fichier d'o\xF9 il a \xE9t\xE9 ouvert",
    "Save the active program under a new name": "Enregistrer le programme actif sous un nouveau nom",
    "Show the files this program was converted from (another system's rules, contract or product), kept in the sources folder beside it, in the source viewer": "Afficher dans la visionneuse les fichiers d'o\xF9 ce programme a \xE9t\xE9 converti (r\xE8gles, contrat ou produit d'un autre syst\xE8me), conserv\xE9s dans le dossier sources \xE0 c\xF4t\xE9 de lui",
    "Show the Original\u2026": "Afficher l'original\u2026",
    "Cut the selection to the clipboard": "Couper la s\xE9lection dans le presse-papiers",
    "Copy the selection to the clipboard": "Copier la s\xE9lection dans le presse-papiers",
    "Paste the clipboard at the cursor": "Coller le presse-papiers au curseur",
    "Find text in the program (Ctrl/Cmd+F)": "Chercher du texte dans le programme (Ctrl/Cmd+F)",
    "Find text and replace it": "Chercher du texte et le remplacer",
    "Edit the program's scenarios in a form: each fact from one of the program's templates, one field per placeholder": "Modifier les sc\xE9narios du programme dans un formulaire : chaque fait \xE0 partir d'un des mod\xE8les du programme, un champ par emplacement",
    "Build or edit the program's queries in a form, from its templates, joined with and / or and negated with not": "Construire ou modifier les requ\xEAtes du programme dans un formulaire, \xE0 partir de ses mod\xE8les, jointes par et / ou et ni\xE9es par non",
    "Fold every rule and section to its first line, to see the outline": "Replier chaque r\xE8gle et section sur sa premi\xE8re ligne, pour voir le plan",
    "Unfold everything folded": "D\xE9plier tout ce qui est repli\xE9",
    "Light text on a dark background": "Texte clair sur fond sombre",
    "Dark text on a light background": "Texte sombre sur fond clair",
    "Maximum contrast, for low vision or bright rooms": "Contraste maximal, pour basse vision ou pi\xE8ces lumineuses",
    "Smaller editor text": "Texte de l'\xE9diteur plus petit",
    "Medium editor text": "Texte de l'\xE9diteur moyen",
    "Larger editor text": "Texte de l'\xE9diteur plus grand",
    "Number the steps of an explanation hierarchically (1, 1.1, 1.2, \u2026)": "Num\xE9roter les \xE9tapes d'une explication de fa\xE7on hi\xE9rarchique (1, 1.1, 1.2, \u2026)",
    "The API keys of the LLM providers, and the models the assistant uses (kept in this browser)": "Les cl\xE9s d'API des fournisseurs de LLM et les mod\xE8les que l'assistant utilise (conserv\xE9s dans ce navigateur)",
    "How explanations are shown: the prefix of failed steps, per-rule failure detail, repeated explanations, important reasons": "Comment les explications sont affich\xE9es : le pr\xE9fixe des \xE9tapes en \xE9chec, le d\xE9tail des \xE9checs par r\xE8gle, les explications r\xE9p\xE9t\xE9es, les raisons importantes",
    "Copy this answer's text to the clipboard": "Copier le texte de cette r\xE9ponse dans le presse-papiers",
    "This step is explained in full elsewhere in the explanation (repeats are hidden): go there": "Cette \xE9tape est expliqu\xE9e en entier ailleurs dans l'explication (les r\xE9p\xE9titions sont masqu\xE9es) : y aller",
    "Copy the explanation, as indented text, to the clipboard": "Copier l'explication, en texte indent\xE9, dans le presse-papiers",
    "Copy the explanation as a Mermaid flowchart, to paste into Markdown or a Mermaid editor": "Copier l'explication comme organigramme Mermaid, \xE0 coller dans du Markdown ou un \xE9diteur Mermaid",
    "Open the explanation at the reason that weighs most for this answer": "Ouvrir l'explication \xE0 la raison qui p\xE8se le plus pour cette r\xE9ponse",
    "Walk through the explanation one reason at a time, strongest first: answer Yes or Not yet, and it goes deeper only where needed (a separate window)": "Parcourir l'explication une raison \xE0 la fois, la plus forte d'abord : r\xE9pondez Oui ou Pas encore, et elle ne va plus loin que l\xE0 o\xF9 il le faut (dans une fen\xEAtre \xE0 part)",
    "This server has no translator from another system.": "Ce serveur n'a pas de traducteur depuis un autre syst\xE8me.",
    "No original is kept for this program: it was not converted from another system's files (there is no sources folder beside it).": "Aucun original n'est conserv\xE9 pour ce programme : il n'a pas \xE9t\xE9 converti depuis les fichiers d'un autre syst\xE8me (il n'y a pas de dossier sources \xE0 c\xF4t\xE9).",
    "The original files this program was converted from": "Les fichiers originaux d'o\xF9 ce programme a \xE9t\xE9 converti",
    "Open it in the source viewer": "L'ouvrir dans la visionneuse de sources",
    "The legal view is drawn from an LPS program: this document does not declare the target language lps (or does not load).": "La vue juridique se tire d'un programme LPS : ce document ne d\xE9clare pas le langage cible lps (ou ne se charge pas).",
    "Export to Another System\u2026": "Exporter vers un autre syst\xE8me\u2026",
    "Write this program in another system's format \u2014 deterministically, no LLM \u2014 with an exporter the server has for it (for instance a Bitcoin spending policy as a Miniscript policy): the result is shown to copy or save, with links to a public sandbox where there is one": "\xC9crire ce programme dans le format d'un autre syst\xE8me \u2014 de fa\xE7on d\xE9terministe, sans LLM \u2014 avec un exportateur que le serveur poss\xE8de pour lui (par exemple une politique de d\xE9pense Bitcoin en politique Miniscript) : le r\xE9sultat s'affiche pour \xEAtre copi\xE9 ou enregistr\xE9, avec des liens vers un bac \xE0 sable public s'il en existe un",
    "Exported as": "Export\xE9 en",
    "Copy the exported text to the clipboard": "Copier le texte export\xE9 dans le presse-papiers",
    "Save\u2026": "Enregistrer\u2026",
    "Save the exported text as a file": "Enregistrer le texte export\xE9 dans un fichier",
    "Open in a new tab": "Ouvrir dans un nouvel onglet",
    "Could not export": "Impossible d'exporter",
    "No exporter on this server can write this program in another system's format.": "Aucun exportateur de ce serveur ne sait \xE9crire ce programme dans le format d'un autre syst\xE8me.",
    "Export this program as": "Exporter ce programme en",
    "Not translated to": "Non traduit en",
    "Go to this line": "Aller \xE0 cette ligne",
    "Feedback": "Commentaires",
    "Report a problem or send feedback": "Signaler un probl\xE8me ou envoyer un commentaire",
    "Description": "Description",
    "What happened? What did you expect?": "Que s'est-il pass\xE9 ? Qu'attendiez-vous ?",
    "Email": "E-mail",
    "Thank you for your feedback!": "Merci pour votre commentaire !",
    "(required)": "(obligatoire)",
    "reference": "r\xE9f\xE9rence",
    "warnings guide": "guide des avertissements",
    "Help: running queries, scenarios and the engines": "Aide : ex\xE9cuter des requ\xEAtes, sc\xE9narios et moteurs",
    "Step over": "Pas \xE0 pas principal",
    "Step over (F10) \u2014 advance to the next goal at this level or above, without stopping inside the goals the current one calls.": "Pas \xE0 pas principal (F10) \u2014 avance jusqu'au prochain objectif \xE0 ce niveau ou au-dessus, sans s'arr\xEAter dans les objectifs que l'actuel appelle.",
    "Breakpoint": "Point d'arr\xEAt",
    "The query did not finish within {n} seconds and was stopped: a rule may loop, or the search may be too large.": "La requ\xEAte ne s'est pas termin\xE9e en {n} secondes et a \xE9t\xE9 arr\xEAt\xE9e : une r\xE8gle boucle peut-\xEAtre, ou la recherche est trop vaste.",
    "Search the documentation": "Rechercher dans la documentation",
    "Search": "Rechercher",
    "Search the documentation\u2026": "Rechercher dans la documentation\u2026",
    "Search the text of every document of this documentation (words that must all occur, or a phrase in quotes); right-click in the program for the documentation about what is under the cursor": "Rechercher dans le texte de tous les documents de cette documentation (des mots qui doivent tous figurer, ou une phrase entre guillemets) ; clic droit dans le programme pour la documentation sur ce qui est sous le curseur",
    "Documentation for this": "Documentation sur ceci",
    "Documentation for \u201C{w}\u201D": "Documentation sur \xAB {w} \xBB",
    "Documentation for \u201C{w}\u201D, a keyword": "Documentation sur \xAB {w} \xBB, un mot-cl\xE9",
    "Documentation for \u201C{w}\u201D, {what}": "Documentation sur \xAB {w} \xBB, {what}",
    "a TODO comment": "un commentaire TODO",
    "a comment": "un commentaire",
    "a string": "une cha\xEEne de caract\xE8res",
    "a date": "une date",
    "a number": "un nombre",
    "a variable": "une variable",
    "a word of a template": "un mot d'un mod\xE8le",
    "an operator": "un op\xE9rateur",
    "Other systems: importing and exporting": "Autres syst\xE8mes : importer et exporter",
    "The map of every system Logical English translates from or to, how opening another system's file, Show the Original and exporting work, and the refusals.": "La carte de tous les syst\xE8mes depuis et vers lesquels Logical English traduit, le fonctionnement de l'ouverture du fichier d'un autre syst\xE8me, de Montrer l'original et de l'export, et les refus.",
    "Other systems: import and export": "Autres syst\xE8mes : import et export",
    "The map of the integrations with other rule and contract systems, and a document for each.": "La carte des int\xE9grations avec d'autres syst\xE8mes de r\xE8gles et de contrats, et un document pour chacun.",
    "Start here: a hands-on tutorial that builds small programs \u2014 a tea party, a flying dragon, a slice of British nationality law, a tea shop \u2014 teaching how to write, query, test and debug LE in the editor, then citations, views and a second engine.": "Commencez ici : un tutoriel pratique qui construit de petits programmes \u2014 un go\xFBter, un dragon qui vole, un morceau du droit britannique de la nationalit\xE9, un salon de th\xE9 \u2014 pour apprendre \xE0 \xE9crire, interroger, tester et d\xE9boguer LE dans l'\xE9diteur, puis les citations, les vues et un second moteur.",
    "A hands-on tutorial: write, query, test and debug small LE programs.": "Un tutoriel pratique : \xE9crire, interroger, tester et d\xE9boguer de petits programmes LE.",
    "MENU LANGUAGE": "LANGUE DES MENUS",
    "The language of the menus, buttons and messages. The language of a program is set by the program's own first sentence, not here.": "La langue des menus, des boutons et des messages. La langue d'un programme est fix\xE9e par la premi\xE8re phrase du programme lui-m\xEAme, pas ici.",
    "Show the menus, buttons and messages in this language (the page reloads)": "Afficher les menus, les boutons et les messages dans cette langue (la page se recharge)",
    "Copy the web address of this folder": "Copier l'adresse web de ce dossier",
    "(guide)": "(guide)",
    "Logical English in other languages": "Logical English dans d'autres langues",
    "Writing programs in Portuguese, Spanish, French, Italian or German, and choosing the language of the menus.": "\xC9crire des programmes en portugais, espagnol, fran\xE7ais, italien ou allemand, et choisir la langue des menus.",
    "About this folder": "\xC0 propos de ce dossier",
    "Copy the web address of this README": "Copier l'adresse web de ce README",
    "Sign in with Google": "Se connecter avec Google",
    "Sign in with GitHub": "Se connecter avec GitHub",
    "Or, with an account we created for you:": "Ou, avec un compte que nous avons cr\xE9\xE9 pour vous :",
    "Anybody may sign in with Google or GitHub. A licence is attached to the email address of the account.": "Tout le monde peut se connecter avec Google ou GitHub. Une licence est attach\xE9e \xE0 l'adresse e-mail du compte.",
    "Signing in is not available on this server.": "Ce serveur ne propose pas de connexion.",
    "Search the examples": "Chercher dans les exemples",
    "search \u2014 a few words, or a phrase in quotes": "recherche \u2014 quelques mots, ou une phrase entre guillemets",
    "in names": "dans les noms",
    "in templates": "dans les mod\xE8les",
    "in the text": "dans le texte",
    "everywhere": "partout",
    "No example matches the search.": "Aucun exemple ne correspond \xE0 la recherche.",
    "Where to search: the names of the programs, their templates (the declaration sections), the whole text, or all three": "O\xF9 chercher : les noms des programmes, leurs mod\xE8les (les sections de d\xE9clarations), le texte entier, ou les trois",
    "Open": "Ouvrir",
    "Type a few words to search the examples.": "Tapez quelques mots pour chercher dans les exemples.",
    "The search failed.": "La recherche a \xE9chou\xE9.",
    "Waiting for the editor...": "En attente de l'\xE9diteur...",
    "No editor answered. Open the Source Graph from the editor: Misc > View Source Graph.": "Aucun \xE9diteur n'a r\xE9pondu. Ouvrez le graphe du programme depuis l'\xE9diteur : Divers > Voir le graphe du programme.",
    "Loading the program...": "Chargement du programme...",
    "The server no longer has the program loaded. Loading it again...": "Le serveur n'a plus le programme charg\xE9. Nouveau chargement...",
    "The server could not build the graph: ": "Le serveur n'a pas pu construire le graphe : ",
    "unexpected reply": "r\xE9ponse inattendue",
    "The program has nothing to show: no templates, rules, facts, scenarios or queries.": "Le programme n'a rien \xE0 montrer : ni mod\xE8les, ni r\xE8gles, ni faits, ni sc\xE9narios, ni requ\xEAtes.",
    "Could not reach the server to build the graph.": "Impossible de joindre le serveur pour construire le graphe.",
    "The program could not be loaded: ": "Le programme n'a pas pu \xEAtre charg\xE9 : ",
    "LE Contract Assistant": "LE Contract Assistant",
    "The LE Contract Assistant needs the LE Contract Assistant licence.": "Le LE Contract Assistant n\xE9cessite la licence LE Contract Assistant.",
    "It writes the first draft of a Logical English program from a contract, its schedules and its cases.": "Il r\xE9dige la premi\xE8re version d'un programme en Logical English \xE0 partir d'un contrat, de ses conditions particuli\xE8res et de ses cas.",
    "Sign in with an account that holds the licence": "Connectez-vous avec un compte qui d\xE9tient la licence",
    "Write to support@logicalcontracts.com to ask for one.": "\xC9crivez \xE0 support@logicalcontracts.com pour en demander une.",
    "The LE Contract Assistant is not installed on this server.": "Le LE Contract Assistant n'est pas install\xE9 sur ce serveur.",
    "It is a licensed product of Logical Contracts (the LE Contract Assistant licence).": "C'est un produit sous licence de Logical Contracts (la licence LE Contract Assistant).",
    "Smart editing": "\xC9dition intelligente",
    "While you type a rule, a scenario or a query, offer the rest of the sentence from the program's templates (Tab moves between its places), and the section headings at the margin. Off: the editor offers only the words already in the document.": "Pendant que vous \xE9crivez une r\xE8gle, un sc\xE9nario ou une requ\xEAte, propose la suite de la phrase d'apr\xE8s les mod\xE8les du programme (Tab passe d'une place \xE0 la suivante) et, dans la marge, les titres des sections. D\xE9sactiv\xE9e : l'\xE9diteur ne propose que les mots d\xE9j\xE0 pr\xE9sents dans le document.",
    "The question this view answers: the program has several, and says nothing of which matters most": "La question \xE0 laquelle cette vue r\xE9pond : le programme en a plusieurs et ne dit pas laquelle compte le plus",
    "case {i} of {n}": "cas {i} sur {n}",
    "covered by scenario {s}": "couvert par le sc\xE9nario {s}",
    "no scenario covers this case": "aucun sc\xE9nario ne couvre ce cas",
    "Add as scenario": "Ajouter comme sc\xE9nario",
    "Add to the program a scenario that meets this case": "Ajouter au programme un sc\xE9nario qui r\xE9alise ce cas",
    "These are the answers found before the query was interrupted. There may be more.": "Voici les r\xE9ponses trouv\xE9es avant l'interruption de la requ\xEAte. Il peut y en avoir d'autres.",
    "These are the answers found within {n} seconds, when the query was stopped. There may be more.": "Voici les r\xE9ponses trouv\xE9es en {n} secondes, quand la requ\xEAte a \xE9t\xE9 arr\xEAt\xE9e. Il peut y en avoir d'autres.",
    "Keep going": "Continuer",
    "Run the query again, with {n} seconds to find the answers.": "Relancer la requ\xEAte, avec {n} secondes pour trouver les r\xE9ponses.",
    'This program is large. To answer in time, the explanations leave out why each condition of the form "it is not the case that ..." holds.': "Ce programme est grand. Pour r\xE9pondre \xE0 temps, les explications ne montrent pas pourquoi chaque condition de la forme \xAB il n'est pas vrai que ... \xBB est remplie.",
    "Show the Ledger\u2026": "Afficher le registre\u2026",
    "Show the ledger of a program translated from another system: for each element of the source, whether it was translated with its meaning unchanged, with a change of meaning (and why), or not at all": "Afficher le registre d'un programme traduit d'un autre syst\xE8me : pour chaque \xE9l\xE9ment de la source, s'il a \xE9t\xE9 traduit sans changement de sens, avec un changement de sens (et pourquoi), ou pas du tout",
    "Show the Ledger": "Afficher le registre",
    "This program has no ledger: it was not translated from another system, or the translation was made more than a day ago and was not saved with its ledger.": "Ce programme n'a pas de registre : il n'a pas \xE9t\xE9 traduit d'un autre syst\xE8me, ou la traduction a \xE9t\xE9 faite il y a plus d'un jour et n'a pas \xE9t\xE9 enregistr\xE9e avec son registre.",
    "Save the Ledger": "Enregistrer le registre",
    "Save the ledger as a file on your computer, beside the program": "Enregistrer le registre comme fichier sur votre ordinateur, \xE0 c\xF4t\xE9 du programme",
    "Open the ledger": "Ouvrir le registre",
    "The ledger says, for each element of the source, whether it was translated with its meaning unchanged, with a change of meaning (and why), or not at all. File > Show the Ledger opens it later.": "Le registre dit, pour chaque \xE9l\xE9ment de la source, s'il a \xE9t\xE9 traduit sans changement de sens, avec un changement de sens (et pourquoi), ou pas du tout. Fichier > Afficher le registre l'ouvre plus tard.",
    "The server has a key: enter yours to use it instead": "Le serveur a une cl\xE9 : saisissez la v\xF4tre pour l'utiliser \xE0 sa place",
    "The server's key serves only these models:": "La cl\xE9 du serveur ne sert que ces mod\xE8les :",
    "Without a key of your own, the server's key is used, within the server's limits. With your own key, there is no limit.": "Sans cl\xE9 \xE0 vous, la cl\xE9 du serveur est utilis\xE9e, dans les limites du serveur. Avec votre propre cl\xE9, il n'y a pas de limite.",
    "This server has no language-model keys of its own.": "Ce serveur n'a pas de cl\xE9s de mod\xE8les de langage \xE0 lui.",
    "To use the assistants, enter a key of your own below.": "Pour utiliser les assistants, saisissez ci-dessous votre propre cl\xE9.",
    "The server has used all the money it may spend on language models for now.": "Le serveur a d\xE9pens\xE9 tout l'argent qu'il peut consacrer aux mod\xE8les de langage pour le moment.",
    "Without a key of your own, the assistants can use the server's keys with these models:": "Sans cl\xE9 \xE0 vous, les assistants peuvent utiliser les cl\xE9s du serveur avec ces mod\xE8les :",
    "Without a key of your own, the assistants can use the server's keys with all the models of these providers:": "Sans cl\xE9 \xE0 vous, les assistants peuvent utiliser les cl\xE9s du serveur avec tous les mod\xE8les de ces fournisseurs :",
    "The server's keys have limits.": "Les cl\xE9s du serveur ont des limites.",
    "With a key of your own, you can use every model of its provider, without limits.": "Avec votre propre cl\xE9, vous pouvez utiliser tous les mod\xE8les de son fournisseur, sans limites.",
    "your key": "votre cl\xE9",
    "the server's key": "la cl\xE9 du serveur",
    "needs your key": "n\xE9cessite votre cl\xE9",
    "This model needs a key of your own for its provider.": "Ce mod\xE8le n\xE9cessite votre propre cl\xE9 de son fournisseur.",
    "Enter your key to continue": "Saisissez votre cl\xE9 pour continuer",
    "The server's key cannot be used now: enter yours to continue.": "La cl\xE9 du serveur ne peut pas \xEAtre utilis\xE9e maintenant : saisissez la v\xF4tre pour continuer.",
    "Enter a key of your own in Misc \u25B8 API Keys & Assistant Settings.": "Saisissez votre propre cl\xE9 dans Divers \u25B8 Cl\xE9s d'API et r\xE9glages de l'assistant.",
    "The assistant checked a changed version of the program, but did not save it.": "L'assistant a v\xE9rifi\xE9 une version modifi\xE9e du programme, mais ne l'a pas enregistr\xE9e.",
    "Put that version in the editor": "Mettre cette version dans l'\xE9diteur",
    "Find Cases": "Chercher des cas",
    "Find cases": "Chercher des cas",
    "Which cases make it the case that\u2026": "Quels cas font que\u2026",
    "Is there a case in which\u2026": "Il y a un cas o\xF9\u2026",
    "Search every case the program allows, not only its scenarios: the cases in which a sentence holds, or one case that breaks a property (language reference \xA717.11)": "Cherche tous les cas que le programme permet, pas seulement ses sc\xE9narios : les cas o\xF9 une phrase est vraie, ou un cas qui viole une propri\xE9t\xE9 (r\xE9f\xE9rence du langage \xA717.11)",
    "List every case in which a sentence holds: what a scenario would have to say, and not say, for it to hold, with the scenarios of the program that meet each case": "Liste tous les cas o\xF9 une phrase est vraie : ce qu'un sc\xE9nario devrait dire, et ne pas dire, pour qu'elle soit vraie, avec les sc\xE9narios du programme qui satisfont chaque cas",
    "Look for one case in which a sentence holds, for example a case that breaks a property of the program. The answer is the case, or the statement that there is no such case": "Cherche un cas o\xF9 une phrase est vraie, par exemple un cas qui viole une propri\xE9t\xE9 du programme. La r\xE9ponse est le cas, ou la d\xE9claration qu'il n'y a pas de tel cas",
    'Write the sentence as a condition of a rule, for example "a person gets rent support". Each answer is one case in which the sentence holds: what a scenario must say, and must not say. The answer also names the scenarios of the program that meet the case.': "\xC9crivez la phrase comme une condition d'une r\xE8gle, par exemple \xAB a person gets rent support \xBB. Chaque r\xE9ponse est un cas o\xF9 la phrase est vraie : ce qu'un sc\xE9nario doit dire, et ne doit pas dire. La r\xE9ponse indique aussi les sc\xE9narios du programme qui satisfont le cas.",
    'Write the sentence as a condition of a rule, for example "a person is eligible and the person is excluded". To check a property, write what breaks the property. The answer is a case in which the sentence holds, or the statement that there is no such case.': "\xC9crivez la phrase comme une condition d'une r\xE8gle, par exemple \xAB a person is eligible and the person is excluded \xBB. Pour v\xE9rifier une propri\xE9t\xE9, \xE9crivez ce qui la viole. La r\xE9ponse est un cas o\xF9 la phrase est vraie, ou la d\xE9claration qu'il n'y a pas de tel cas.",
    "The search runs as a custom query that you can change and run again.": "La recherche s'ex\xE9cute comme une requ\xEAte personnalis\xE9e que vous pouvez modifier et relancer.",
    "Save as a Readable Document\u2026": "Enregistrer comme document lisible\u2026",
    "Save as a Readable Document": "Enregistrer comme document lisible",
    "Make a document of this program for a person to read without the editor \u2014 every statement exactly as written, each sentence linked to where it is defined, with contents and an index of the templates \u2014 and open or save it as a web page, a PDF, a Word document or Markdown. The comments are left out unless you include them": "Faire un document de ce programme pour qu'une personne le lise sans l'\xE9diteur \u2014 chaque \xE9nonc\xE9 exactement tel qu'il est \xE9crit, chaque phrase li\xE9e \xE0 l'endroit o\xF9 elle est d\xE9finie, avec une table des mati\xE8res et un index des mod\xE8les \u2014 et l'ouvrir ou l'enregistrer comme page web, PDF, document Word ou Markdown. Les commentaires sont omis, sauf si vous les incluez",
    "A document of the program for a person to read without the editor: every statement exactly as written, with contents, links from each sentence to where it is defined, and an index of the templates.": "Un document du programme pour qu'une personne le lise sans l'\xE9diteur : chaque \xE9nonc\xE9 exactement tel qu'il est \xE9crit, avec une table des mati\xE8res, des liens de chaque phrase vers l'endroit o\xF9 elle est d\xE9finie et un index des mod\xE8les.",
    "Web page (HTML)": "Page web (HTML)",
    "PDF (printed from the browser)": "PDF (imprim\xE9 depuis le navigateur)",
    "Word (.docx)": "Word (.docx)",
    "Markdown": "Markdown",
    "Format": "Format",
    "Style": "Style",
    "Comments": "Commentaires",
    "Plain": "Simple",
    "Compact": "Compact",
    "Legal": "Juridique",
    "Colourful": "Color\xE9",
    "Editor colours": "Couleurs de l'\xE9diteur",
    "How the web page looks when it opens. The page has a menu to change the style.": "L'aspect de la page web \xE0 son ouverture. La page a un menu pour changer de style.",
    "Include the comments of the program": "Inclure les commentaires du programme",
    "The comments are the author's notes and can be private, so they are left out unless you include them. A comment that starts with Copyright, Licence or Disclaimer is a notice: it is always kept, at the start of the document.": "Les commentaires sont les notes de l'auteur et peuvent \xEAtre priv\xE9s : ils sont donc omis, sauf si vous les incluez. Un commentaire qui commence par Copyright, Licence ou Avertissement est un avis : il est toujours conserv\xE9, au d\xE9but du document.",
    "Open the document in a new tab of the browser": "Ouvrir le document dans un nouvel onglet du navigateur",
    "Save the document as a file on your computer": "Enregistrer le document comme fichier sur votre ordinateur",
    "Making the document\u2026": "Cr\xE9ation du document\u2026",
    'The document opens in a new tab with the print dialog: choose "Save as PDF" there.': "Le document s'ouvre dans un nouvel onglet avec la bo\xEEte d'impression : choisissez-y \xAB Enregistrer au format PDF \xBB.",
    "Untitled program": "Programme sans titre",
    "Knowledge base": "Base de connaissances",
    "Included resources": "Ressources incluses",
    "Services": "Services",
    "Kinds of things": "Sortes de choses",
    "Fluents": "Fluents",
    "Events": "\xC9v\xE9nements",
    "Actions": "Actions",
    "Constants": "Constantes",
    "Functions": "Fonctions",
    "Decision table": "Table de d\xE9cision",
    "View": "Vue",
    "Cells of a service": "Cellules d'un service",
    "Section": "Section",
    "A program in Logical English": "Un programme en Fran\xE7ais Logique",
    "A program in Logical English for LPS (Logic Production System)": "Un programme en Fran\xE7ais Logique pour LPS (Logic Production System)",
    "Contents": "Table des mati\xE8res",
    "Notices": "Avis",
    "Index of templates": "Index des mod\xE8les",
    "Each template of the program, with the number of the statement that declares it, the statements that define it, and the statements that use it.": "Chaque mod\xE8le du programme, avec le num\xE9ro de l'\xE9nonc\xE9 qui le d\xE9clare, les \xE9nonc\xE9s qui le d\xE9finissent et les \xE9nonc\xE9s qui l'utilisent.",
    "declared in": "d\xE9clar\xE9 en",
    "defined in": "d\xE9fini en",
    "also defined in": "aussi d\xE9fini en",
    "used in": "utilis\xE9 en",
    "not defined by a rule": "non d\xE9fini par une r\xE8gle",
    "The comments of the program are not shown.": "Les commentaires du programme ne sont pas montr\xE9s.",
    "The comments of the program are shown in grey.": "Les commentaires du programme sont montr\xE9s en gris.",
    "Print or save as PDF": "Imprimer ou enregistrer en PDF",
    "How to read this document": "Comment lire ce document",
    "This document is the program, word for word. Each numbered statement is one statement of the program.": "Ce document est le programme, mot pour mot. Chaque \xE9nonc\xE9 num\xE9rot\xE9 est un \xE9nonc\xE9 du programme.",
    "Words of Logical English itself, such as if, and, or": "Mots du langage lui-m\xEAme, comme si, et, ou",
    "The words of a template: select them to go to where the sentence is defined": "Les mots d'un mod\xE8le : s\xE9lectionnez-les pour aller \xE0 l'endroit o\xF9 la phrase est d\xE9finie",
    "The words of a template where a rule or a fact defines it": "Les mots d'un mod\xE8le l\xE0 o\xF9 une r\xE8gle ou un fait le d\xE9finit",
    "A variable: it stands for any thing of its kind": "Une variable : elle repr\xE9sente n'importe quelle chose de son type",
    "A value: one fixed thing, number or text": "Une valeur : une chose, un nombre ou un texte fixe",
    "A place of a template, which a sentence fills": "Une place d'un mod\xE8le, qu'une phrase remplit",
    "Template": "Mod\xE8le",
    "Fluent": "Fluent",
    "Event": "\xC9v\xE9nement",
    "Action": "Action",
    "Constant": "Constante",
    "Function": "Fonction",
    "Rule": "R\xE8gle",
    "Fact": "Fait",
    "Causal law": "Loi causale",
    "Reactive rule": "R\xE8gle r\xE9active",
    "Constraint": "Contrainte",
    "Initial state": "\xC9tat initial",
    "Goal": "But",
    "Setting": "R\xE9glage",
    "Expected answers": "R\xE9ponses attendues",
    "Fact of the scenario": "Fait du sc\xE9nario",
    "Included resource": "Ressource incluse",
    "Service": "Service",
    "Sentence of a view": "Phrase d'une vue",
    "Kind of thing": "Sorte de chose",
    "Statement": "\xC9nonc\xE9",
    "Comment": "Commentaire",
    "Made from {name} on {date}.": "Fait \xE0 partir de {name} le {date}.",
    "The server did not answer, so the document was not made. Try again.": "Le serveur n'a pas r\xE9pondu, donc le document n'a pas \xE9t\xE9 fait. R\xE9essayez.",
    "Copy link": "Copier le lien",
    "The link opens the document only for people who are signed in to this server; anybody else is asked to sign in first.": "Le lien n'ouvre le document que pour les personnes connect\xE9es \xE0 ce serveur ; les autres doivent d'abord se connecter.",
    "It shows the program as the server keeps it, without your unsaved changes.": "Il montre le programme tel que le serveur le garde, sans vos modifications non enregistr\xE9es.",
    "Link copied.": "Lien copi\xE9.",
    "This version of the editor runs in the browser and has no server, so a document has no address to share.": "Cette version de l'\xE9diteur fonctionne dans le navigateur et n'a pas de serveur : un document n'a donc pas d'adresse \xE0 partager.",
    "Only a program that the server keeps has a link: open the program from the server's examples.": "Seul un programme que le serveur garde a un lien : ouvrez le programme depuis les exemples du serveur.",
    "Copy the address of this document, to send to somebody. It opens only for people who are signed in to this server.": "Copier l'adresse de ce document, pour l'envoyer \xE0 quelqu'un. Il ne s'ouvre que pour les personnes connect\xE9es \xE0 ce serveur.",
    "The server did not answer. Check the connection and try again.": "Le serveur n'a pas r\xE9pondu. V\xE9rifiez la connexion et r\xE9essayez.",
    "1 fact in the program": "1 fait dans le programme",
    "All the scenarios": "Tous les sc\xE9narios",
    "As a hierarchy: each box is below or after the boxes that use it": "En hi\xE9rarchie : chaque bo\xEEte est sous les bo\xEEtes qui l'utilisent, ou apr\xE8s elles",
    "As a network: boxes that are connected come near each other": "En r\xE9seau : les bo\xEEtes reli\xE9es se rapprochent",
    'Below each condition, show in how many scenarios the condition is true (for example, "held in 2 of 5").': "Sous chaque condition, montrer dans combien de sc\xE9narios la condition est vraie (par exemple, \xAB vraie dans 2 sur 5 \xBB).",
    "Building the tree and running the scenarios...": "Construction de l'arbre et ex\xE9cution des sc\xE9narios...",
    "CALCULATION OR COMPARISON": "CALCUL OU COMPARAISON",
    "CONDITION": "CONDITION",
    "Click: show it in the editor. Double-click: fold or unfold.": "Clic : le montrer dans l'\xE9diteur. Double clic : replier ou d\xE9plier.",
    "Click: show which conditions are true in this scenario. Double-click: show the scenario in the editor.": "Clic : montrer quelles conditions sont vraies dans ce sc\xE9nario. Double clic : montrer le sc\xE9nario dans l'\xE9diteur.",
    "Copy a link that opens the graph on this box": "Copier un lien qui ouvre le graphe sur cette bo\xEEte",
    "Copy the text of this box to the clipboard": "Copier le texte de cette bo\xEEte dans le presse-papiers",
    "Could not reach the server to build the tree.": "Impossible de joindre le serveur pour construire l'arbre.",
    "Depends-on": "D\xE9pend de",
    "Depth": "Profondeur",
    "Double-click: fold or unfold.": "Double clic : replier ou d\xE9plier.",
    "Error": "Erreur",
    "FACTS": "FAITS",
    "Fail": "\xC9chec",
    "From left to right": "De gauche \xE0 droite",
    "From top to bottom": "De haut en bas",
    "GIVEN BY THE SCENARIOS": "DONN\xC9 PAR LES SC\xC9NARIOS",
    "GROUP OF CONDITIONS": "GROUPE DE CONDITIONS",
    "Get the graph again from the program in the editor, after you change the program": "Obtenir \xE0 nouveau le graphe du programme de l'\xE9diteur, apr\xE8s une modification du programme",
    "Get the tree again from the program in the editor, after you change the program": "Obtenir \xE0 nouveau l'arbre du programme de l'\xE9diteur, apr\xE8s une modification du programme",
    "Held counts": "D\xE9comptes",
    "How many levels of conditions to show around the query. More levels show more detail, but the tree gets larger.": "Combien de niveaux de conditions montrer autour de la requ\xEAte. Plus de niveaux montrent plus de d\xE9tails, mais l'arbre grandit.",
    "How the boxes are put on the page": "Comment les bo\xEEtes sont plac\xE9es sur la page",
    "In layers: each box is after the boxes that it uses": "En couches : chaque bo\xEEte est apr\xE8s les bo\xEEtes qu'elle utilise",
    "In rows and columns": "En lignes et colonnes",
    "Is-a": "Est un",
    "Logical English Graph View": "Graphe de Logical English",
    "Logical English Knowledge Graph": "Graphe de connaissances de Logical English",
    "Logical English Radial Tree": "Arbre radial de Logical English",
    "Move the graph to the centre of the window, at the same zoom": "Placer le graphe au centre de la fen\xEAtre, au m\xEAme zoom",
    "NO": "NON",
    "NOT": "NON",
    "AND": "ET",
    "OR": "OU",
    "FOR ALL": "POUR TOUS",
    "Negates": "Nie",
    "No editor answered. Open the Radial Tree from the editor: select a query, then Misc > Radial Tree.": "Aucun \xE9diteur n'a r\xE9pondu. Ouvrez l'arbre radial depuis l'\xE9diteur : s\xE9lectionnez une requ\xEAte, puis Divers > Arbre radial.",
    "No query. Open the Radial Tree from the editor: select a query, then Misc > Radial Tree.": "Aucune requ\xEAte. Ouvrez l'arbre radial depuis l'\xE9diteur : s\xE9lectionnez une requ\xEAte, puis Divers > Arbre radial.",
    "No scenario expects answers for this query.": "Aucun sc\xE9nario n'attend de r\xE9ponses pour cette requ\xEAte.",
    "On a circle": "Sur un cercle",
    "Pass": "R\xE9ussi",
    "Passed when the answers are the expected answers": "R\xE9ussi quand les r\xE9ponses sont les r\xE9ponses attendues",
    "Put the graph again as a tree that starts at this box": "Disposer \xE0 nouveau le graphe en arbre qui commence \xE0 cette bo\xEEte",
    "QUERY": "REQU\xCATE",
    "RULE": "R\xC8GLE",
    "Radial Tree": "Arbre radial",
    "Rules": "R\xE8gles",
    "Select a query in the Query panel first. The Radial Tree shows one query of the program.": "S\xE9lectionnez d'abord une requ\xEAte dans le panneau des requ\xEAtes. L'arbre radial montre une requ\xEAte du programme.",
    "Show the conditions that come from facts: the facts of the program and the facts that the scenarios give.": "Montrer les conditions qui viennent de faits : les faits du programme et les faits que donnent les sc\xE9narios.",
    "Show the facts of one scenario only, or of all the scenarios (None). The facts show when Facts and Scenarios are both selected below.": "Montrer les faits d'un seul sc\xE9nario, ou de tous les sc\xE9narios (Aucun). Les faits apparaissent quand Faits et Sc\xE9narios sont tous deux s\xE9lectionn\xE9s ci-dessous.",
    "Show the facts: the sentences without conditions, in the knowledge base and (with Scenarios) in the scenarios": "Montrer les faits : les phrases sans conditions, dans la base de connaissances et (avec Sc\xE9narios) dans les sc\xE9narios",
    'Show the lines from a rule to each template that it uses with "it is not the case that"': "Montrer les lignes d'une r\xE8gle vers chaque mod\xE8le qu'elle utilise avec \xAB il n'est pas vrai que \xBB",
    "Show the lines from a rule to the rules and facts that it depends on": "Montrer les lignes d'une r\xE8gle vers les r\xE8gles et les faits dont elle d\xE9pend",
    "Show the lines from a rule, a fact or a query to each template that it uses": "Montrer les lignes d'une r\xE8gle, d'un fait ou d'une requ\xEAte vers chaque mod\xE8le qu'il utilise",
    "Show the lines from a type to the type that it is a kind of": "Montrer les lignes d'un type vers le type dont il est une sorte",
    "Show the panel with the scenarios and their test results for this query. Click a scenario in the panel to show which conditions are true in it.": "Montrer le panneau des sc\xE9narios et des r\xE9sultats de leurs tests pour cette requ\xEAte. Cliquez sur un sc\xE9nario du panneau pour montrer quelles conditions y sont vraies.",
    "Show the queries: the questions that the program declares": "Montrer les requ\xEAtes : les questions que le programme d\xE9clare",
    'Show the rules: the sentences with "if" that conclude something from conditions': "Montrer les r\xE8gles : les phrases avec \xAB si \xBB qui concluent quelque chose \xE0 partir de conditions",
    "Show the scenarios: the sets of facts that describe one case each": "Montrer les sc\xE9narios : les ensembles de faits qui d\xE9crivent chacun un cas",
    'Show the templates: the sentence patterns that the program declares, for example "*a person* is happy"': "Montrer les mod\xE8les : les formes de phrase que le programme d\xE9clare, par exemple \xAB *une personne* est heureuse \xBB",
    "Show the types: the kinds of thing in the templates (for example, a person), and which type is a kind of which": "Montrer les types : les sortes de chose dans les mod\xE8les (par exemple, une personne), et quel type est une sorte de quel autre",
    "Tests": "Tests",
    "The answers that the query gets in the scenario": "Les r\xE9ponses que la requ\xEAte obtient dans le sc\xE9nario",
    'The answers that the scenario expects (its "expects answers" line)': "Les r\xE9ponses que le sc\xE9nario attend (sa ligne \xAB expects answers \xBB)",
    "The direction of the layers, for the ELK and Dagre layouts": "La direction des couches, pour les dispositions ELK et Dagre",
    "The kinds of box that show in the graph": "Les sortes de bo\xEEte qui apparaissent dans le graphe",
    "The kinds of line that show in the graph": "Les sortes de ligne qui apparaissent dans le graphe",
    "The program has no query with this name: ": "Le programme n'a aucune requ\xEAte de ce nom : ",
    "The program has no scenarios.": "Le programme n'a pas de sc\xE9narios.",
    "The scenario: the facts of one case": "Le sc\xE9nario : les faits d'un cas",
    'The selection is not a query. Select a query of the program (a "query ... is:" statement), then try again.': "La s\xE9lection n'est pas une requ\xEAte. S\xE9lectionnez une requ\xEAte du programme (une d\xE9claration \xAB la requ\xEAte ... est : \xBB), puis r\xE9essayez.",
    "The server could not build the tree: ": "Le serveur n'a pas pu construire l'arbre : ",
    "The time limit stopped some checks: some counts are incomplete.": "La limite de temps a arr\xEAt\xE9 certaines v\xE9rifications : certains d\xE9comptes sont incomplets.",
    "The tree is too large: some conditions are not unfolded.": "L'arbre est trop grand : certaines conditions ne sont pas d\xE9pli\xE9es.",
    "Type words to find the boxes that contain them. The other boxes become pale.": "Tapez des mots pour trouver les bo\xEEtes qui les contiennent. Les autres bo\xEEtes p\xE2lissent.",
    "Types": "Types",
    "Unknown": "Inconnu",
    "Uses": "Utilise",
    "YES": "OUI",
    "Zoom and move the graph so that all of it shows in the window": "Ajuster le zoom et la position pour que tout le graphe apparaisse dans la fen\xEAtre",
    "Zoom and move the tree so that all of it shows in the window": "Ajuster le zoom et la position pour que tout l'arbre apparaisse dans la fen\xEAtre",
    "Zoom in": "Zoom avant",
    "Zoom out": "Zoom arri\xE8re",
    "calculation or comparison": "calcul ou comparaison",
    "facts in the program": "faits dans le programme",
    "folded: double-click to unfold": "repli\xE9 : double clic pour d\xE9plier",
    "given by the scenarios": "donn\xE9 par les sc\xE9narios",
    "held in": "vraie dans",
    "more conditions: double-click, or increase the depth": "plus de conditions : double clic, ou augmentez la profondeur",
    "no rule or fact gives it": "aucune r\xE8gle ni aucun fait ne la donne",
    "none": "aucune",
    "not checked (time limit)": "non v\xE9rifi\xE9 (limite de temps)",
    "of": "sur",
    "recursive: see above": "r\xE9cursive : voir plus haut",
    "scenarios. Click a scenario to show which conditions are true in it; click it again to show the counts.": "sc\xE9narios. Cliquez sur un sc\xE9nario pour montrer quelles conditions y sont vraies ; cliquez \xE0 nouveau pour montrer les d\xE9comptes.",
    "tests passed for this query.": "tests r\xE9ussis pour cette requ\xEAte.",
    "unknown": "inconnu",
    "Show the query that is selected in the Query panel as a radial tree, in a new browser tab: the query at the centre, then the rules that can conclude it and their conditions, with the test results of the scenarios": "Montrer la requ\xEAte s\xE9lectionn\xE9e dans le panneau des requ\xEAtes en arbre radial, dans un nouvel onglet : la requ\xEAte au centre, puis les r\xE8gles qui peuvent la conclure et leurs conditions, avec les r\xE9sultats des tests des sc\xE9narios",
    "decision table": "table de d\xE9cision",
    "DECISION TABLE": "TABLE DE D\xC9CISION",
    "not run (time limit)": "non ex\xE9cut\xE9 (limite de temps)",
    "Write anyway, with residues": "\xC9crire quand m\xEAme, avec les r\xE9sidus",
    "Write anyway writes the parts that can be translated. Each part that cannot be translated, and each part that uses one, is added at the end as a comment, with its line and the reason.": "\xC9crire quand m\xEAme \xE9crit les parties qui peuvent \xEAtre traduites. Chaque partie qui ne peut pas l'\xEAtre, et chaque partie qui en utilise une, est ajout\xE9e \xE0 la fin en commentaire, avec sa ligne et la raison.",
    "The facts to insert (untick a fact to leave it out):": "Les faits \xE0 ins\xE9rer (d\xE9cochez un fait pour l'exclure) :",
    "From the text": "Du texte",
    "Questions for you (the background rules disagree):": "Questions pour vous (les r\xE8gles du contexte ne s'accordent pas) :",
    "Left out, because the text states otherwise:": "Exclus, parce que le texte dit autre chose :",
    "Noted, and no background rule used it:": "Not\xE9, et aucune r\xE8gle du contexte ne l'a utilis\xE9 :",
    "What the reader noted:": "Ce que le lecteur a not\xE9 :",
    "Applying the facts background\u2026": "Application du contexte des faits\u2026",
    "Facts added by the facts background": "Faits ajout\xE9s par le contexte des faits",
    "Apply the facts background": "Appliquer le contexte des faits",
    "Run the rules of the facts background on these facts, and add the facts that follow": "Ex\xE9cuter les r\xE8gles du contexte des faits sur ces faits, et ajouter les faits qui en d\xE9coulent",
    "Insert": "Ins\xE9rer",
    "Stopped: the goal is about to be proved.": "Arr\xEAt\xE9 : le but va \xEAtre prouv\xE9.",
    "Stopped: the goal is proved.": "Arr\xEAt\xE9 : le but est prouv\xE9.",
    "Stopped: the goal cannot be proved.": "Arr\xEAt\xE9 : le but ne peut pas \xEAtre prouv\xE9.",
    "Stopped: an error happened in the goal.": "Arr\xEAt\xE9 : une erreur s'est produite dans le but.",
    "Stopped at a breakpoint.": "Arr\xEAt\xE9 \xE0 un point d'arr\xEAt.",
    "Stopped.": "Arr\xEAt\xE9.",
    "Translating {file}: this takes about {time}. You can cancel it.": "Traduction de {file} : environ {time}. Vous pouvez l'annuler.",
    "Translating {file} takes longer than expected. You can cancel it.": "La traduction de {file} prend plus de temps que pr\xE9vu. Vous pouvez l'annuler.",
    "Time so far:": "Temps \xE9coul\xE9 :",
    "{n} seconds": "{n} secondes",
    "{n} minutes": "{n} minutes",
    "The translation was cancelled.": "La traduction a \xE9t\xE9 annul\xE9e."
  },
  "it": {
    "+ Add": "+ Aggiungi",
    "+ Add Query": "+ Aggiungi interrogazione",
    "API Keys &amp; Assistant Settings": "Chiavi API e impostazioni dell'Assistente",
    "API Keys &amp; Assistant Settings...": "Chiavi API e impostazioni dell'Assistente...",
    "Add condition": "Aggiungi condizione",
    "Add fact": "Aggiungi fatto",
    "Add query": "Aggiungi interrogazione",
    "Anthropic API Key:": "Chiave API Anthropic:",
    "Ask the assistant (e.g., 'Fix indentation', 'Draft a program for...')": "Chiedi all'assistente (es., 'Correggi l'indentazione', 'Abbozza un programma per...')",
    "Assistant Max Steps (1-50):": "Passi massimi dell'Assistente (1-50):",
    "Assistant Model:": "Modello dell'Assistente:",
    "Assume fact": "Assumi fatto",
    "Auto Layout": "Disposizione automatica",
    "Cancel": "Annulla",
    "Center": "Centra",
    "Choose a program": "Scegli un programma",
    "Choose a program to explore.": "Scegli un programma da esplorare.",
    "Circle": "Cerchio",
    "Clone Tool": "Strumento di clonazione",
    "Clone tool: click a node to duplicate it (needed when the proof uses the same rule more than once)": "Strumento di clonazione: fai clic su un nodo per duplicarlo (necessario quando la prova usa la stessa regola pi\xF9 di una volta)",
    "Close": "Chiudi",
    "Close this panel": "Chiudi questo pannello",
    "Collapse All": "Comprimi tutto",
    "Failed to load examples.": "Impossibile caricare gli esempi.",
    "filter \u2014 type any part of a name": "filtro \u2014 digita una parte qualsiasi di un nome",
    "Loading examples...": "Caricamento esempi...",
    "loading\u2026": "caricamento\u2026",
    "No example matches the filter.": "Nessun esempio corrisponde al filtro.",
    "The s(CASP) program could not be produced.": "Non \xE8 stato possibile produrre il programma s(CASP).",
    "condition": "condizione",
    "Continue": "Continua",
    "Continue (F5) \u2014 resume running until a breakpoint (click the margin left of a line number to set one), the next answer, or the end of the query.": "Continua (F5) \u2014 riprende l'esecuzione fino a un punto di interruzione (clic sul margine a sinistra del numero di una riga per impostarlo), alla risposta successiva o alla fine dell'interrogazione.",
    "Copy": "Copia",
    "Copy Answer": "Copia risposta",
    "Copy Explanation": "Copia spiegazione",
    "Copy Mermaid": "Copia Mermaid",
    "Copy Node": "Copia nodo",
    "Copy Scenario": "Copia scenario",
    "Copy URL": "Copia URL",
    "Copy as Mermaid diagram": "Copia come diagramma Mermaid",
    "Copy the visible graph as a Mermaid diagram (text), pasteable into GitHub, Obsidian, mermaid.live\u2026": "Copia il grafo visibile come diagramma Mermaid (testo), incollabile in GitHub, Obsidian, mermaid.live\u2026",
    "Custom Query:": "Interrogazione personalizzata:",
    "Custom Scenario Facts:": "Fatti di scenario personalizzati:",
    "Cut": "Taglia",
    "Dagre (Hierarchical)": "Dagre (gerarchico)",
    "Dark": "Scuro",
    "Dark Theme": "Tema scuro",
    "declaration": "dichiarazione",
    "Detailed failure explanations (per-rule nodes)": "Spiegazioni di fallimento dettagliate (nodi per regola)",
    "Direction": "Direzione",
    "ELK (Layered)": "ELK (a livelli)",
    "Edge Types": "Tipi di archi",
    "Edit": "Modifica",
    "Edit Queries\u2026": "Modifica interrogazioni\u2026",
    "Edit Scenarios\u2026": "Modifica scenari\u2026",
    "Enter facts here...": "Inserisci i fatti qui...",
    "Enter query here...": "Inserisci l'interrogazione qui...",
    "Expand All": "Espandi tutto",
    "Explanation Drill": "Esplorazione della spiegazione",
    "Explanation Drill\u2026": "Esplorazione della spiegazione\u2026",
    "Explanations Preferences": "Preferenze delle spiegazioni",
    "fact": "fatto",
    "File": "File",
    "Filter programs": "Filtra programmi",
    "Filter\u2026": "Filtra\u2026",
    "Find": "Trova",
    "Fit View": "Adatta vista",
    "Fit to Screen": "Adatta allo schermo",
    "Fold all rules for this predicate": "Comprimi tutte le regole di questo predicato",
    "Go back (to where you jumped from)": "Torna indietro (al punto da cui sei saltato)",
    "Go to full sub-explanation": "Vai alla sotto-spiegazione completa",
    "Google API Key:": "Chiave API Google:",
    "Grid": "Griglia",
    "Groq API Key:": "Chiave API Groq:",
    "Help": "Aiuto",
    "Hide repeated explanations": "Nascondi spiegazioni ripetute",
    "High Contrast": "Alto contrasto",
    "Home": "Home",
    "Horizontal (L\u2192R)": "Orizzontale (S\u2192D)",
    "Insert into Editor": "Inserisci nell'editor",
    "Interrupt": "Interrompi",
    "Introduction to Logical English (tutorial)": "Introduzione al Logical English (tutorial)",
    "Keys and preferences are stored in your browser's local storage.": "Le chiavi e le preferenze sono salvate nell'archiviazione locale del tuo browser.",
    "LE Debugger": "Debugger LE",
    "LE Proof Game": "Gioco della Prova LE",
    "Large": "Grande",
    "Layout": "Disposizione",
    "Light": "Chiaro",
    "Light Mode": "Modalit\xE0 leggera",
    "Light Mode runs a fast, in-process Prolog loop. Uncheck for Deep Mode (full opencode agent with file/web/shell tools).": "La Modalit\xE0 leggera esegue un ciclo Prolog rapido in-process. Deseleziona per la Modalit\xE0 profonda (agente opencode completo con strumenti file/web/shell).",
    "Light Theme": "Tema chiaro",
    "Load": "Carica",
    "Loading models...": "Caricamento dei modelli...",
    "Logical English": "Logical English",
    "Logical English syntax (reference)": "Sintassi del Logical English (riferimento)",
    "Medium": "Medio",
    "Misc": "Varie",
    "Name": "Nome",
    "New": "Nuovo",
    "New from URL": "Nuovo da URL",
    "New from URL...": "Nuovo da URL...",
    "No definition found for": "Nessuna definizione trovata per",
    "No occurrences found for": "Nessuna occorrenza trovata per",
    "No rules for": "Nessuna regola per",
    "Node Types": "Tipi di nodi",
    "None": "Nessuno",
    "Occurrences": "Occorrenze",
    "Open Scenario Variations: alter the selected scenario and run one or more queries against the variation, in a separate window": "Apri Variazioni di Scenario: modifica lo scenario selezionato ed esegui una o pi\xF9 interrogazioni sulla variazione, in una finestra separata",
    "Open example from server...": "Apri esempio dal server...",
    "Open example from server": "Apri esempio dal server",
    "Open the Proof Game: interactively build a proof of the selected query by connecting its facts and rules": "Apri il Gioco della Prova: costruisci interattivamente una prova dell'interrogazione selezionata collegando i suoi fatti e le sue regole",
    "Open...": "Apri...",
    "OpenAI API Key:": "Chiave API OpenAI:",
    "PROLOG Equivalent": "Equivalente PROLOG",
    "s(CASP) Equivalent": "Equivalente s(CASP)",
    "Paste": "Incolla",
    "Patch scenario": "Aggiusta scenario",
    "Predicates Legend": "Legenda dei predicati",
    "Preferences...": "Preferenze...",
    "Prefix for failed nodes:": "Prefisso per i nodi falliti:",
    "Proof Game": "Gioco della Prova",
    "Query": "Interrogazione",
    "query": "interrogazione",
    "Query Editor": "Editor delle interrogazioni",
    "Query:": "Interrogazione:",
    "Redraw from here": "Ridisegna da qui",
    "Refresh": "Aggiorna",
    "Replace": "Sostituisci",
    "rule head": "testa di regola",
    "Save": "Salva",
    "Save As...": "Salva come...",
    "Scenario": "Scenario",
    "Scenario Editor": "Editor degli scenari",
    "scenario fact": "fatto di scenario",
    "Scenario Variations": "Variazioni di scenario",
    "Scenario:": "Scenario:",
    "Search nodes...": "Cerca nodi...",
    "Select a query...": "Seleziona un'interrogazione...",
    "Select a scenario...": "Seleziona uno scenario...",
    "Send": "Invia",
    "Send command to the LE Assistant": "Invia comando all'Assistente LE",
    "Show definition": "Mostra definizione",
    "Show occurrences": "Mostra occorrenze",
    "Show Proof": "Mostra prova",
    "Show important reason": "Mostra ragione importante",
    "Small": "Piccolo",
    "Step": "Avanza",
    "Step (F11) \u2014 advance one step to the next goal being proved. The call stack and the VARIABLES panel update to show the new position and any bindings made so far.": "Avanza (F11) \u2014 avanza di un passo fino al prossimo obiettivo da provare. La pila delle chiamate e il pannello VARIABILI si aggiornano mostrando la nuova posizione e le associazioni fatte finora.",
    "Stop": "Ferma",
    "Stop \u2014 end the trace and the query.": "Ferma \u2014 termina il tracciamento e l'interrogazione.",
    "The editor manual: files, queries, scenario/query editors, explanations.": "Il manuale dell'editor: file, interrogazioni, editor di scenari/interrogazioni, spiegazioni.",
    "The language reference: every LE construct.": "Il riferimento del linguaggio: tutti i costrutti LE.",
    "This prefix is prepended to failed nodes when copying explanations to plain text or HTML.": "Questo prefisso viene anteposto ai nodi falliti quando si copiano le spiegazioni in testo semplice o HTML.",
    "Together API Key:": "Chiave API Together:",
    "Trace": "Traccia",
    "Type Hierarchy": "Gerarchia dei tipi",
    "Unfold all rules for this predicate": "Espandi tutte le regole di questo predicato",
    "URL of a Logical English program:": "URL di un programma Logical English:",
    "Using this editor (manual)": "Usare questo editor (manuale)",
    "Vertical (T\u2192B)": "Verticale (A\u2192B)",
    "View Source Graph": "Visualizza grafo del programma",
    "Visualize the program's templates, rules, facts, scenarios and queries as a dependency graph, in a new browser tab": "Visualizza i modelli, le regole, i fatti, gli scenari e le interrogazioni del programma come grafo delle dipendenze, in una nuova scheda del browser",
    "When on (the default), a sub-explanation that occurs several times in a success or failure explanation is shown once and tagged with its count. Turn off to see every occurrence in full (larger trees).": "Quando attivo (impostazione predefinita), una sotto-spiegazione che ricorre pi\xF9 volte in una spiegazione di successo o di fallimento viene mostrata una volta sola con il suo conteggio. Disattiva per vedere ogni occorrenza per esteso (alberi pi\xF9 grandi).",
    "When on, a failed predicate with several rules shows an intermediate node per rule (navigable to that rule), with each rule's failed sub-goals beneath it. Slower; off by default.": "Quando attivo, un predicato fallito con pi\xF9 regole mostra un nodo intermedio per regola (navigabile fino a quella regola), con i sotto-obiettivi falliti di ciascuna regola al di sotto. Pi\xF9 lento; disattivato per impostazione predefinita.",
    "Zoom In": "Ingrandisci",
    "Zoom Out": "Riduci",
    "and": "e",
    "fCoSE (Default)": "fCoSE (predefinito)",
    "not": "non",
    "or": "o",
    "query name": "nome dell'interrogazione",
    "scenario name": "nome dello scenario",
    "Are you sure you want to miss the excitement of finding the proof yourself?": "Sei sicuro di voler perdere l'emozione di trovare la prova da solo?",
    "No proof found for this query.": "Nessuna prova trovata per questa interrogazione.",
    "No answer: build the proof that this query FAILS": "Nessuna risposta: costruisci la prova che questa interrogazione FALLISCE",
    "(empty)": "(vuoto)",
    "A query name must be a single word or number (no spaces).": "Il nome di un'interrogazione deve essere una singola parola o un numero (senza spazi).",
    "A scenario name must be a single word (no spaces).": "Il nome di uno scenario deve essere una singola parola (senza spazi).",
    "Accept?": "Accettare?",
    "Not yet": "Non ancora",
    "Add a query first.": "Aggiungi prima un'interrogazione.",
    "Add at least one condition to the query.": "Aggiungi almeno una condizione all'interrogazione.",
    "Another...": "Un'altra...",
    "Answer the highlighted question, or revise an earlier one.": "Rispondi alla domanda evidenziata, o rivedi una precedente.",
    "Click to show this in the editor": "Fai clic per mostrarlo nell'editor",
    "Configure an LLM model first: in the main editor, Misc \u2192 API Keys\u2026": "Configura prima un modello LLM: nell'editor principale, Varie \u2192 Chiavi API\u2026",
    "Connecting to debugger...": "Connessione al debugger...",
    "Copied to clipboard": "Copiato negli appunti",
    "Copied!": "Copiato!",
    "Copied": "Copiato",
    "Copy URL is only available for existing examples.": "Copia URL \xE8 disponibile solo per gli esempi esistenti.",
    "Copy the query text:": "Copia il testo dell'interrogazione:",
    "Copy the scenario text:": "Copia il testo dello scenario:",
    "Could not load the program on the server.": "Impossibile caricare il programma sul server.",
    "Could not reach the server.": "Impossibile contattare il server.",
    "Debugger connected. Initializing...": "Debugger connesso. Inizializzazione...",
    "Debugger disconnected.": "Debugger disconnesso.",
    "Delete condition": "Elimina condizione",
    "Delete this question": "Elimina questa domanda",
    "Delete": "Elimina",
    "Discard unsaved changes and load the selected query?": "Scartare le modifiche non salvate e caricare l'interrogazione selezionata?",
    "Discard unsaved changes and load the selected scenario?": "Scartare le modifiche non salvate e caricare lo scenario selezionato?",
    "Done": "Fatto",
    "Download": "Scarica",
    "Error connecting to server for game data.": "Errore di connessione al server per i dati del gioco.",
    "Error executing query.": "Errore nell'esecuzione dell'interrogazione.",
    "Error loading module: ": "Errore nel caricamento del modulo: ",
    "Error: ": "Errore: ",
    "Explanation": "Spiegazione",
    "Failed to get game data from server.": "Impossibile ottenere i dati del gioco dal server.",
    "Failed to load example from server.": "Impossibile caricare l'esempio dal server.",
    "Generate": "Genera",
    "Generating and verifying\u2026": "Generazione e verifica in corso\u2026",
    "Indent (nest this condition to bind tighter)": "Indenta (annida questa condizione per legarla pi\xF9 strettamente)",
    "Insert anyway": "Inserisci comunque",
    "Inserted into editor": "Inserito nell'editor",
    "Interrupting\u2026": "Interruzione in corso\u2026",
    "Loading module on server...": "Caricamento del modulo sul server...",
    "Loading\u2026": "Caricamento\u2026",
    "Mermaid diagram copied to clipboard": "Diagramma Mermaid copiato negli appunti",
    "New query": "Nuova interrogazione",
    "New scenario": "Nuovo scenario",
    "New\u2026": "Nuovo\u2026",
    "No answers (false)": "Nessuna risposta (falso)",
    "No conditions yet \u2014 pick a template below and click \u201CAdd\u201D.": "Ancora nessuna condizione \u2014 scegli un modello qui sotto e fai clic su \u201CAggiungi\u201D.",
    "No explanation to drill.": "Nessuna spiegazione da esplorare.",
    "No facts yet \u2014 pick a template below and click \u201CAdd\u201D.": "Ancora nessun fatto \u2014 scegli un modello qui sotto e fai clic su \u201CAggiungi\u201D.",
    "No model configured": "Nessun modello configurato",
    "No results returned.": "Nessun risultato restituito.",
    "No variables for this call.": "Nessuna variabile per questa chiamata.",
    "Node copied to clipboard": "Nodo copiato negli appunti",
    "Nothing else to show. Feel free to alter your choices above.": "Nient'altro da mostrare. Puoi modificare le scelte qui sopra.",
    "Please enter a custom query.": "Inserisci un'interrogazione personalizzata.",
    "Please give the query a name.": "Dai un nome all'interrogazione.",
    "Please give the scenario a name.": "Dai un nome allo scenario.",
    "Please select a query for the Proof Game.": "Seleziona un'interrogazione per il Gioco della Prova.",
    "Please select a query.": "Seleziona un'interrogazione.",
    "Please wait for the module to load.": "Attendi il caricamento del modulo.",
    "Progress": "Avanzamento",
    "Query failed.": "L'interrogazione \xE8 fallita.",
    "Query finished.": "Interrogazione terminata.",
    "Query interrupted.": "Interrogazione interrotta.",
    "Ready": "Pronto",
    "Regenerate": "Rigenera",
    "Remove query": "Rimuovi interrogazione",
    "Results": "Risultati",
    "Running queries\u2026": "Esecuzione delle interrogazioni\u2026",
    "Scenario copied to clipboard": "Scenario copiato negli appunti",
    "Write it in English": "Scrivilo in italiano",
    "Write it in English\u2026": "Scrivilo in italiano\u2026",
    "the LLM request failed.": "la richiesta al LLM \xE8 fallita.",
    "Important reason: ": "Ragione importante: ",
    "repeated sub-explanations": "sotto-spiegazioni ripetute",
    "assumed": "assunto",
    "FAIL": "FALLITO",
    "STOP": "STOP",
    "Unindent": "Deindenta",
    "Language": "Lingua",
    "Answers": "Risposte",
    "[Empty Scenario]": "[Scenario vuoto]",
    "Bento Box": "Bento Box",
    "Bento Box\u2026": "Bento Box\u2026",
    "Render this answer's explanation as nested bento compartments, in a separate window": "Presenta la spiegazione di questa risposta come scomparti bento annidati, in una finestra separata",
    "Legend": "Legenda",
    "Click a box to highlight its source in the editor.": "Fai clic su una scatola per evidenziare la sua origine nell'editor.",
    "No explanation to display.": "Nessuna spiegazione da mostrare.",
    "QR code": "Codice QR",
    "QR code\u2026": "Codice QR\u2026",
    "Show a QR code that opens this document (with its selected scenario and query)": "Mostra un codice QR che apre questo documento (con lo scenario e l'interrogazione selezionati)",
    "Scan to open this document.": "Scansiona per aprire questo documento.",
    "The URL is too long for a QR code ({n} characters; the limit is {max}). Shorten the program, or save it as a server example and share its example URL instead.": "L'URL \xE8 troppo lungo per un codice QR ({n} caratteri; il limite \xE8 {max}). Accorci il programma, o lo salvi come esempio sul server e condivida l'URL dell'esempio.",
    "Unknowns": "Sconosciuti",
    "Scenarios": "Scenari",
    "Queries": "Interrogazioni",
    "Templates": "Modelli",
    "Run": "Esegui",
    "Back": "Indietro",
    "Question": "Domanda",
    "Logged in as: ": "Accesso effettuato come: ",
    "Login": "Accedi",
    "Logout": "Esci",
    "Login Failed": "Accesso non riuscito",
    "Invalid email or password.": "Email o password non validi.",
    "Try again": "Riprova",
    "Edit and Query: ": "Modifica e interroga: ",
    "[New Document]": "[Nuovo documento]",
    "expand all": "espandi tutto",
    "collapse all": "comprimi tutto",
    "[show all]": "[mostra tutto]",
    "Just run a program: ": "Esegui solo un programma: ",
    "[Executive view]": "[Vista esecutiva]",
    "A minimalist, mobile-friendly way to pick a program, choose a scenario and question, and see the answer \u2014 no editing.": "Un modo minimalista e adatto ai dispositivi mobili per scegliere un programma, uno scenario e una domanda, e vedere la risposta \u2014 senza modifiche.",
    "GitHub Repository": "Repository GitHub",
    "Documentation": "Documentazione",
    "A Gentle Introduction to Logical English 2": "Un'introduzione delicata al Logical English 2",
    "How to use the LE2 web application": "Come usare l'applicazione web LE2",
    "Logical English syntax summary": "Riepilogo della sintassi del Logical English",
    "Hello! I am your Logical English Assistant. How can I help you today?": "Ciao! Sono il tuo Assistente di Logical English. Come posso aiutarti oggi?",
    "I have updated the editor content with the changes.": "Ho aggiornato il contenuto dell'editor con le modifiche.",
    "Request completed in {n} seconds.": "Richiesta completata in {n} secondi.",
    "Request interrupted by user after {n} seconds.": "Richiesta interrotta dall'utente dopo {n} secondi.",
    "Other languages: ": "Altre lingue: ",
    "Logical English (in English)": "Logical English (in inglese)",
    "Choose a language: ": "Scegli una lingua: ",
    "Test Suite": "Suite di test",
    "Run All Tests": "Esegui tutti i test",
    "Email: ": "Email: ",
    "Password: ": "Password: ",
    "The editor manual: opening and saving files, running queries, the scenario and query editors, scenario variations, and reading the explanation trees.": "Il manuale dell'editor: aprire e salvare file, eseguire interrogazioni, gli editor di scenari e interrogazioni, le variazioni di scenario e la lettura degli alberi di spiegazione.",
    "The language reference: every construct \u2014 templates, rules, operators, aggregates, variables and types, dates, ontology, extensions \u2014 for looking things up as you write.": "Il riferimento del linguaggio: tutti i costrutti \u2014 modelli, regole, operatori, aggregati, variabili e tipi, date, ontologia, estensioni \u2014 da consultare mentre scrivi.",
    "Larger important reasons": "Motivi importanti pi\xF9 ampi",
    'When on, the important reason for a failed query lists all of the deepest failed conditions ("it is not the case that X, nor that Y, nor that Z"), truncated after the third, instead of just the first.': `Quando attivo, il motivo importante di un'interrogazione fallita elenca tutte le condizioni fallite pi\xF9 profonde ("non \xE8 il caso che X, n\xE9 che Y, n\xE9 che Z"), troncato dopo il terzo, invece del solo primo.`,
    "Always show engine choice": "Mostra sempre la scelta del motore",
    "Show engine choice only for non-Prolog": "Mostra la scelta del motore solo per non-Prolog",
    "{n} occurrence(s); click one to go to it": "{n} occorrenza/e; fai clic su una per andarci",
    "This is defined in the included resource": "Questo \xE8 definito nella risorsa inclusa",
    "In the included resource": "Nella risorsa inclusa",
    "line": "riga",
    "rule": "regola",
    "according to": "secondo",
    "because": "perch\xE9",
    "at": "a",
    "Source": "Fonte",
    "Published at": "Pubblicato a",
    "Open original": "Apri originale",
    "The program does not say where the text of this document is": "Il programma non dice dove si trova il testo di questo documento",
    "Loading the document\u2026": "Caricamento del documento\u2026",
    "The quoted passage was not found in this text.": "Il passaggio citato non \xE8 stato trovato in questo testo.",
    "Show the source": "Mostra la fonte",
    "Show original text": "Mostra il testo originale",
    "View Original Text": "Visualizza il testo originale",
    "Show where what is under the cursor comes from: the passage of the document it cites, or of the files the program was converted from, highlighted in the source viewer": "Mostrare da dove viene ci\xF2 che \xE8 sotto il cursore: il passaggio del documento che cita, o dei file da cui il programma \xE8 stato convertito, evidenziato nel visualizzatore",
    "Place the cursor in a Logical English program first.": "Posiziona prima il cursore in un programma Logical English.",
    "The program could not be loaded, so no passage was looked for; these are its originals.": "Non \xE8 stato possibile caricare il programma, quindi non \xE8 stato cercato alcun passaggio; questi sono i suoi originali.",
    "No passage of the original was located for what is under the cursor: here is the original instead.": "Non \xE8 stato individuato alcun passaggio dell'originale per ci\xF2 che \xE8 sotto il cursore: ecco l'originale.",
    "This program keeps no original text: it cites no document whose text or address it gives, and it was not converted from another system's files (there is no sources folder beside it).": "Questo programma non conserva alcun testo originale: non cita alcun documento di cui indichi il testo o l'indirizzo, e non \xE8 stato convertito dai file di un altro sistema (non c'\xE8 una cartella sources accanto).",
    "the passage that states it": "il passaggio che lo afferma",
    'Where the document states this fact: the passage, or "according to \u2026", "as stated in \u2026 at \u2026"': 'Dove il documento afferma questo fatto: il passaggio, o "secondo \u2026", "come indicato in \u2026 a \u2026"',
    "Cite the passage that states this fact": "Citare il passaggio che afferma questo fatto",
    "Citations": "Citazioni",
    "Full explanation": "Spiegazione completa",
    "Flip\u2026": "Invertire\u2026",
    "Which minimal change to the scenario would flip the outcome? Asks a flip query about the selected answer (or the query), as a custom query you can edit": "Quale cambiamento minimo dello scenario invertirebbe il risultato? Pone un'interrogazione di inversione sulla risposta selezionata (o sull'interrogazione), come interrogazione personalizzata modificabile",
    "Flip the outcome": "Invertire il risultato",
    "Flip": "Invertire",
    "The answers are the smallest sets of scenario facts to add or remove that make it so, each with the proof it then has. The flip runs on the selected scenario, as a custom query you can edit and run again.": "Le risposte sono gli insiemi pi\xF9 piccoli di fatti dello scenario da aggiungere o togliere perch\xE9 sia cos\xEC, ciascuno con la prova che allora ha. L'inversione si esegue sullo scenario selezionato, come interrogazione personalizzata che pu\xF2 modificare e rieseguire.",
    "From a document": "Da un documento",
    "Paste or fetch the document text below: each fact will cite the passage that states it.": "Incolli o recuperi qui sotto il testo del documento: ogni fatto citer\xE0 il passaggio che lo afferma.",
    "Document name, e.g. ruling NY N362700": "Nome del documento, ad es. ruling NY N362700",
    "Address of its text: a URL, or a file beside the program": "Indirizzo del testo: un URL, o un file accanto al programma",
    "Fetch text": "Recupera testo",
    "Provenance": "Provenienza",
    "New tab": "Nuova scheda",
    "The queries and the assistant are about this program": "Le interrogazioni e l'assistente riguardano questo programma",
    "You have unsaved changes. Close this tab anyway?": "Ci sono modifiche non salvate. Chiudere comunque questa scheda?",
    "Could not open the included resource": "Impossibile aprire la risorsa inclusa",
    "Views": "Viste",
    "Without a view": "Senza vista",
    "New case": "Nuovo caso",
    "The case": "Il caso",
    "Judgments": "Giudizi",
    "Other facts": "Altri fatti",
    "Facts": "Fatti",
    "not stated": "non indicato",
    "not met": "non soddisfatto",
    "Why not": "Perch\xE9 no",
    "one of": "uno tra",
    "The text the model wrote:": "Il testo scritto dal modello:",
    "No \u2014 no answers for this query.": "No \u2014 questa interrogazione non ha risposte.",
    "given": "dato che",
    "State it": "Indicarlo",
    "No answer": "Nessuna risposta",
    "assuming": "supponendo",
    "No sections to check.": "Nessuna sezione da verificare.",
    "passed": "superata",
    "failed": "fallita",
    "not reached": "non raggiunta",
    "No cited steps.": "Nessun passo citato.",
    "yes": "s\xEC",
    "no": "no",
    "No reasons to show.": "Nessuna ragione da mostrare.",
    "No documents cited.": "Nessun documento citato.",
    "What would change this?": "Cosa cambierebbe questo?",
    "Searching\u2026": "Ricerca\u2026",
    "No change of up to three facts would change it.": "Nessun cambiamento di al massimo tre fatti lo cambierebbe.",
    "change sets": "insiemi di cambiamenti",
    "Answering": "Rispondere",
    "to": "a",
    "None.": "Nessuno.",
    "Answer": "Risposta",
    "fails at": "fallisce in",
    "Run all cases": "Esegui tutti i casi",
    "Stop running cases": "Interrompi l\u2019esecuzione dei casi",
    "Stopping\u2026": "Interruzione\u2026",
    "Running case {i} of {n}\u2026": "Esecuzione del caso {i} di {n}\u2026",
    "Stopped after {i} of {n} cases.": "Interrotto dopo {i} casi su {n}.",
    "{n} cases run.": "{n} casi eseguiti.",
    "Opening the view\u2026": "Apertura della vista\u2026",
    "Case": "Caso",
    "Result": "Risultato",
    "Expected": "Atteso",
    "Nothing is missing.": "Non manca nulla.",
    "No fact of the case would give a result on its own.": "Nessun fatto del caso darebbe da solo un risultato.",
    "Yes, state it": "S\xEC, indicarlo",
    "Running\u2026": "In esecuzione\u2026",
    "of at most": "su al massimo",
    "Yes": "S\xEC",
    "No": "No",
    "Not sure": "Non sono sicuro",
    "Why": "Perch\xE9",
    "not sure": "non sono sicuro",
    "Change an answer": "Cambiare una risposta",
    "What is missing": "Cosa manca",
    "Stage": "Fase",
    "Reasons": "Ragioni",
    "Compare": "Confronta",
    "Documents": "Documenti",
    "Cases": "Casi",
    "Draft": "Bozza",
    "Find the smallest changes": "Trova i cambiamenti pi\xF9 piccoli",
    "No text attached to these documents: the program says where each is cited, not where its text is.": "Nessun testo associato a questi documenti: il programma dice dove ciascuno \xE8 citato, non dove si trova il suo testo.",
    "Show all": "Mostra tutto",
    "passage": "passaggio",
    "passages": "passaggi",
    "Generate LE view": "Genera vista LE",
    "Draft a view for this program (docs/user/reference/language.md \xA717.10): the section that says how a screen shows it \u2014 its case facts, its result, what is shown beside it": "Abbozzare una vista per questo programma (docs/user/reference/language.md \xA717.10): la sezione che dice come uno schermo lo mostra \u2014 i fatti del caso, il risultato, ci\xF2 che si mostra accanto",
    "The program must load without errors before a view can be drafted.": "Il programma deve caricarsi senza errori prima di poter abbozzare una vista.",
    "I drafted a view at the end of the program:": "Ho abbozzato una vista alla fine del programma:",
    "It lists every fact a case can state as one group, and shows the result of the first query. Edit it: group the facts under titles, head the result by the value that matters, word the questions for an interview. The verifier checks what it names.": "Elenca tutti i fatti che un caso pu\xF2 affermare in un gruppo e mostra il risultato della prima interrogazione. La modifichi: raggruppi i fatti sotto titoli, metta in testa il valore che conta, formuli le domande di un'intervista. Il verificatore controlla ci\xF2 che nomina.",
    "Open the view": "Apri la vista",
    "Refine the view section at the end of the program: group its facts under short titles, head the result by the value that matters, and add questions or a draft where they help. Use only the view sentences of docs/user/reference/language.md \xA717.10.": "Rifinisca la sezione di vista alla fine del programma: raggruppi i fatti sotto titoli brevi, metta in testa il valore che conta e aggiunga domande o una bozza dove aiutano. Usi solo le frasi di vista di docs/user/reference/language.md \xA717.10.",
    "provided that": "purch\xE9",
    "The result holds provided that it does.": "Il risultato vale purch\xE9 questo valga.",
    "Open Executive View": "Apri la vista esecutiva",
    "Run the program as its users see it, without its text: the executive view, with the program's views, in a new window": "Eseguire il programma come lo vedono i suoi utenti, senza il testo: la vista esecutiva, con le viste del programma, in una nuova finestra",
    "The editor's copy of this program is not in this browser: this is the program as saved.": "La copia dell'editor di questo programma non \xE8 in questo browser: questo \xE8 il programma come salvato.",
    "Automatic view": "Vista automatica",
    "Drawing the view\u2026": "Costruzione della vista\u2026",
    "No view could be drawn from this program.": "Non \xE8 stato possibile ricavare una vista da questo programma.",
    "Drawn from the program itself. To change it, the LE Assistant of the editor writes it out: Generate LE view.": "Ricavata dal programma stesso. Per modificarla, l'Assistente LE dell'editor la scrive: Genera vista LE.",
    "Could not open": "Impossibile aprire",
    "no answer from the server": "nessuna risposta dal server",
    "translated from": "tradotto da",
    "fragment(s) could not be translated: they are in the program as TODO comments.": "frammento/i non tradotti: sono nel programma come commenti TODO.",
    "Everything was translated.": "Tutto \xE8 stato tradotto.",
    "What the translator did. The program is open in a new tab; save it with File > Save As.": "Ci\xF2 che ha fatto il traduttore. Il programma \xE8 aperto in una nuova scheda; lo salvi con File > Salva con nome.",
    "translated on opening": "tradotto all'apertura",
    "One of the program's scenarios as the case, or a new case to fill in": "Uno degli scenari del programma come caso, o un nuovo caso da compilare",
    "The kinds of fact this group can state": "I tipi di fatto che questo gruppo pu\xF2 affermare",
    "Add a fact of the kind chosen": "Aggiungere un fatto del tipo scelto",
    "A group of facts, as the view names it": "Un gruppo di fatti, come lo chiama la vista",
    "The case does not state this fact: click to state it": "Il caso non afferma questo fatto: clicchi per affermarlo",
    "The case meets this section": "Il caso soddisfa questa sezione",
    "The case stops here: this section is not met": "Il caso si ferma qui: questa sezione non \xE8 soddisfatta",
    "Not reached: an earlier section stopped the case": "Non raggiunta: una sezione precedente ha fermato il caso",
    "Copy to the clipboard": "Copiare negli appunti",
    "The case says nothing about this": "Il caso non dice nulla su questo",
    "The case states something else": "Il caso afferma altro",
    "Search for the fewest facts (up to three) to add or remove that would change the result": "Cercare il minor numero di fatti (fino a tre) da aggiungere o togliere che cambierebbero il risultato",
    "Run every scenario of the program through the view's question and compare with what it expects": "Eseguire ogni scenario del programma con la domanda della vista e confrontare con ci\xF2 che si attende",
    "State this fact in the case": "Affermare questo fatto nel caso",
    "State the fact with this value (one the rules read)": "Affermare il fatto con questo valore (uno che le regole leggono)",
    "State the fact, then fill in its value": "Affermare il fatto, poi compilarne il valore",
    "Re-evaluate": "Rivalutare",
    "Work out the result again from the facts of the case as they are now": "Ricalcolare il risultato dai fatti del caso come sono ora",
    "automatically": "automaticamente",
    "Re-evaluate on every change, without pressing the button": "Rivalutare a ogni modifica, senza premere il pulsante",
    "The case has changed: the results below are those of the case before the change.": "Il caso \xE8 cambiato: i risultati qui sotto sono quelli del caso prima della modifica.",
    "Changed by the last evaluation": "Cambiato dall'ultima valutazione",
    "before the change": "prima della modifica",
    "What the result said before the case was changed": "Cosa diceva il risultato prima che il caso cambiasse",
    "Evaluating\u2026": "Valutazione\u2026",
    "Evaluated at": "Valutato alle",
    "the case as edited": "il caso come modificato",
    "The facts of the case. Change a value, add or remove a fact, or pick another case; then Re-evaluate": "I fatti del caso. Cambi un valore, aggiunga o tolga un fatto, o scelga un altro caso; poi Rivalutare",
    "The facts the result still depends on: answer them to complete the case": "I fatti da cui il risultato dipende ancora: risponda per completare il caso",
    "The answer to the view's question for this case, worked out from the rules and the facts on the left": "La risposta alla domanda della vista per questo caso, ricavata dalle regole e dai fatti a sinistra",
    "The sections of the rules in order: which the case passes, and where it stops": "Le sezioni delle regole in ordine: quali il caso supera, e dove si ferma",
    "Every step of the result that cites a source, in the order of the reasoning; \xA7 opens the passage": "Ogni passo del risultato che cita una fonte, nell'ordine del ragionamento; \xA7 apre il passo",
    "The facts the result rests on; when it fails, the conditions it did not meet and why": "I fatti su cui si basa il risultato; quando fallisce, le condizioni non soddisfatte e perch\xE9",
    "The smallest changes to the facts of the case that would change the result": "Le modifiche pi\xF9 piccole ai fatti del caso che cambierebbero il risultato",
    "Further answers about this case, one row per answer": "Altre risposte su questo caso, una riga per risposta",
    "The same question asked of other scenarios of the program": "La stessa domanda posta ad altri scenari del programma",
    "The documents the result cites, with the cited passages marked": "I documenti che il risultato cita, con i passi citati evidenziati",
    "Every scenario of the program run through the view's question, beside the answer the scenario expects": "Ogni scenario del programma con la domanda della vista, accanto alla risposta che lo scenario si attende",
    "A text filled in from the result, to copy into a letter or a note": "Un testo compilato dal risultato, da copiare in una lettera o in una nota",
    "Run in LPS": "Esegui in LPS",
    "Legal View": "Vista giuridica",
    "Legal View of This LPS Program": "Vista giuridica di questo programma LPS",
    "This is an LPS program: it runs in time, one event after another, instead of answering queries.": "Questo \xE8 un programma LPS: si esegue nel tempo, un evento dopo l'altro, invece di rispondere a interrogazioni.",
    "Run this LPS program (the target language is: lps) in time with the LPS engine, in a new window: its timeline, state changes and explanations": "Eseguire questo programma LPS (il linguaggio obiettivo \xE8: lps) nel tempo con il motore LPS, in una nuova finestra: la sua linea temporale, i cambiamenti di stato e le spiegazioni",
    "The legal view of this LPS program: who may do what, when, and with which effect \u2014 each action's integrity constraints as one permission rule, each causal law as an effect \u2014 an ordinary Logical English program, opened in a new tab with the program's own calls as queries": "La vista giuridica di questo programma LPS: chi pu\xF2 fare cosa, quando e con quale effetto \u2014 i vincoli di integrit\xE0 di ogni azione come una regola di permesso, ogni legge causale come un effetto \u2014 un normale programma Logical English, aperto in una nuova scheda con le chiamate del programma come interrogazioni",
    "The legal view of this LPS program could not be drawn.": "Non \xE8 stato possibile ricavare la vista giuridica di questo programma LPS.",
    "What kind of thing each thing of the case is. They stay in the case as they are.": "Che tipo di cosa \xE8 ogni cosa del caso. Restano nel caso cos\xEC come sono.",
    "Also stated": "Affermato anche",
    "Some facts of the case cannot be read by the rules as written: the result may be wrong.": "Alcuni fatti del caso non possono essere letti dalle regole cos\xEC come sono scritti: il risultato potrebbe essere sbagliato.",
    "A value is written in a form the rules never read at that place (a number in quotes, a near miss of a value they read). Correct it and Re-evaluate.": "Un valore \xE8 scritto in una forma che le regole non leggono mai in quel punto (un numero tra virgolette, un valore quasi uguale a uno che leggono). Lo corregga e Rivaluti.",
    "The view flags the case when": "La vista segnala il caso quando",
    "The result has more answers than are shown": "Il risultato ha pi\xF9 risposte di quelle mostrate",
    "Thinking\u2026": "Sto pensando\u2026",
    "Only the questions the result can still depend on are asked": "Si pongono solo le domande da cui il risultato pu\xF2 ancora dipendere",
    "The value, as the rules read it": "Il valore, come lo leggono le regole",
    "Next": "Avanti",
    "State this value in the case and go on": "Affermare questo valore nel caso e proseguire",
    "Not known": "Non noto",
    "Leave this fact unstated": "Lasciare questo fatto non affermato",
    "Take back the last answer": "Ritirare l'ultima risposta",
    "Tests of": "Test di",
    "Running the tests\u2026": "Esecuzione dei test\u2026",
    "only those that did not pass": "solo quelli non superati",
    "(no answers)": "(nessuna risposta)",
    "Hide the tests that passed": "Nascondere i test superati",
    "errors": "errori",
    "tests": "test",
    'This program has no tests: a scenario states them with "<query> expects answers [...]".': 'Questo programma non ha test: uno scenario li dichiara con "<query> attende risposte [...]".',
    "Got": "Ottenuto",
    "Select this scenario and query in the query panel": "Selezionare questo scenario e questa query nel pannello delle query",
    "unknowns": "incognite",
    "Run the Program's Tests\u2026": "Eseguire i Test del Programma\u2026",
    "A new tab with an empty Logical English program": "Una nuova scheda con un programma Logical English vuoto",
    "Open a copy of a Logical English program published at a web address; its includes and cited documents resolve relative to that address": "Aprire una copia di un programma Logical English pubblicato a un indirizzo web; le sue inclusioni e i documenti citati si risolvono rispetto a quell'indirizzo",
    "Translate a file of another system into Logical English \u2014 deterministically, no LLM \u2014 and open the result in a new tab: what could not be translated is kept as TODO comments, and the file itself stays beside the program (File > Show the Original)": "Tradurre un file di un altro sistema in Logical English \u2014 in modo deterministico, senza LLM \u2014 e aprire il risultato in una nuova scheda: ci\xF2 che non si \xE8 potuto tradurre resta come commenti TODO, e il file stesso resta accanto al programma (File > Mostra l'originale)",
    "Import from Another System\u2026": "Importa da un altro sistema\u2026",
    "Open a copy of one of the example programs this server keeps: your changes do not touch the server's file": "Aprire una copia di uno dei programmi di esempio di questo server: le modifiche non toccano il file del server",
    "Save the active program to the file it was opened from": "Salvare il programma attivo nel file da cui \xE8 stato aperto",
    "Save the active program under a new name": "Salvare il programma attivo con un nuovo nome",
    "Show the files this program was converted from (another system's rules, contract or product), kept in the sources folder beside it, in the source viewer": "Mostrare nel visualizzatore i file da cui questo programma \xE8 stato convertito (regole, contratto o prodotto di un altro sistema), conservati nella cartella sources accanto a esso",
    "Show the Original\u2026": "Mostra l'originale\u2026",
    "Cut the selection to the clipboard": "Tagliare la selezione negli appunti",
    "Copy the selection to the clipboard": "Copiare la selezione negli appunti",
    "Paste the clipboard at the cursor": "Incollare gli appunti al cursore",
    "Find text in the program (Ctrl/Cmd+F)": "Cercare testo nel programma (Ctrl/Cmd+F)",
    "Find text and replace it": "Cercare testo e sostituirlo",
    "Edit the program's scenarios in a form: each fact from one of the program's templates, one field per placeholder": "Modificare gli scenari del programma in un modulo: ogni fatto da uno dei modelli del programma, un campo per segnaposto",
    "Build or edit the program's queries in a form, from its templates, joined with and / or and negated with not": "Costruire o modificare le interrogazioni del programma in un modulo, dai suoi modelli, unite con e / o e negate con non",
    "Fold every rule and section to its first line, to see the outline": "Ripiegare ogni regola e sezione sulla prima riga, per vederne lo schema",
    "Unfold everything folded": "Dispiegare tutto ci\xF2 che \xE8 ripiegato",
    "Light text on a dark background": "Testo chiaro su sfondo scuro",
    "Dark text on a light background": "Testo scuro su sfondo chiaro",
    "Maximum contrast, for low vision or bright rooms": "Contrasto massimo, per ipovisione o stanze luminose",
    "Smaller editor text": "Testo dell'editor pi\xF9 piccolo",
    "Medium editor text": "Testo dell'editor medio",
    "Larger editor text": "Testo dell'editor pi\xF9 grande",
    "Number the steps of an explanation hierarchically (1, 1.1, 1.2, \u2026)": "Numerare i passi di una spiegazione in modo gerarchico (1, 1.1, 1.2, \u2026)",
    "The API keys of the LLM providers, and the models the assistant uses (kept in this browser)": "Le chiavi API dei fornitori di LLM e i modelli usati dall'assistente (conservati in questo browser)",
    "How explanations are shown: the prefix of failed steps, per-rule failure detail, repeated explanations, important reasons": "Come sono mostrate le spiegazioni: il prefisso dei passi falliti, il dettaglio dei fallimenti per regola, le spiegazioni ripetute, le ragioni importanti",
    "Copy this answer's text to the clipboard": "Copiare il testo di questa risposta negli appunti",
    "This step is explained in full elsewhere in the explanation (repeats are hidden): go there": "Questo passo \xE8 spiegato per intero altrove nella spiegazione (le ripetizioni sono nascoste): andarci",
    "Copy the explanation, as indented text, to the clipboard": "Copiare la spiegazione, come testo rientrato, negli appunti",
    "Copy the explanation as a Mermaid flowchart, to paste into Markdown or a Mermaid editor": "Copiare la spiegazione come diagramma di flusso Mermaid, da incollare in Markdown o in un editor Mermaid",
    "Open the explanation at the reason that weighs most for this answer": "Aprire la spiegazione alla ragione che pesa di pi\xF9 per questa risposta",
    "Walk through the explanation one reason at a time, strongest first: answer Yes or Not yet, and it goes deeper only where needed (a separate window)": "Percorrere la spiegazione una ragione alla volta, la pi\xF9 forte per prima: rispondete S\xEC o Non ancora, e scende pi\xF9 a fondo solo dove serve (in una finestra a parte)",
    "This server has no translator from another system.": "Questo server non ha traduttori da un altro sistema.",
    "No original is kept for this program: it was not converted from another system's files (there is no sources folder beside it).": "Nessun originale \xE8 conservato per questo programma: non \xE8 stato convertito dai file di un altro sistema (non c'\xE8 una cartella sources accanto).",
    "The original files this program was converted from": "I file originali da cui questo programma \xE8 stato convertito",
    "Open it in the source viewer": "Aprirlo nel visualizzatore delle fonti",
    "The legal view is drawn from an LPS program: this document does not declare the target language lps (or does not load).": "La vista giuridica si ricava da un programma LPS: questo documento non dichiara il linguaggio obiettivo lps (o non si carica).",
    "Export to Another System\u2026": "Esporta verso un altro sistema\u2026",
    "Write this program in another system's format \u2014 deterministically, no LLM \u2014 with an exporter the server has for it (for instance a Bitcoin spending policy as a Miniscript policy): the result is shown to copy or save, with links to a public sandbox where there is one": "Scrivere questo programma nel formato di un altro sistema \u2014 in modo deterministico, senza LLM \u2014 con un esportatore che il server ha per esso (per esempio una politica di spesa Bitcoin come politica Miniscript): il risultato \xE8 mostrato per essere copiato o salvato, con collegamenti a una sandbox pubblica quando esiste",
    "Exported as": "Esportato come",
    "Copy the exported text to the clipboard": "Copiare il testo esportato negli appunti",
    "Save\u2026": "Salva\u2026",
    "Save the exported text as a file": "Salvare il testo esportato in un file",
    "Open in a new tab": "Apri in una nuova scheda",
    "Could not export": "Impossibile esportare",
    "No exporter on this server can write this program in another system's format.": "Nessun esportatore di questo server sa scrivere questo programma nel formato di un altro sistema.",
    "Export this program as": "Esporta questo programma come",
    "Not translated to": "Non tradotto in",
    "Go to this line": "Vai a questa riga",
    "Feedback": "Feedback",
    "Report a problem or send feedback": "Segnala un problema o invia un commento",
    "Description": "Descrizione",
    "What happened? What did you expect?": "Che cosa \xE8 successo? Che cosa si aspettava?",
    "Email": "Email",
    "Thank you for your feedback!": "Grazie per il suo commento!",
    "(required)": "(obbligatorio)",
    "reference": "riferimento",
    "warnings guide": "guida agli avvisi",
    "Help: running queries, scenarios and the engines": "Aiuto: eseguire query, scenari e motori",
    "Step over": "Salta",
    "Step over (F10) \u2014 advance to the next goal at this level or above, without stopping inside the goals the current one calls.": "Salta (F10) \u2014 avanza fino al prossimo obiettivo a questo livello o superiore, senza fermarsi dentro gli obiettivi chiamati da quello attuale.",
    "Breakpoint": "Punto di interruzione",
    "The query did not finish within {n} seconds and was stopped: a rule may loop, or the search may be too large.": "L'interrogazione non \xE8 terminata entro {n} secondi ed \xE8 stata fermata: una regola potrebbe essere in ciclo, o la ricerca troppo ampia.",
    "Search the documentation": "Cerca nella documentazione",
    "Search": "Cerca",
    "Search the documentation\u2026": "Cerca nella documentazione\u2026",
    "Search the text of every document of this documentation (words that must all occur, or a phrase in quotes); right-click in the program for the documentation about what is under the cursor": "Cerca nel testo di tutti i documenti di questa documentazione (parole che devono comparire tutte, o una frase tra virgolette); clic destro nel programma per la documentazione su ci\xF2 che \xE8 sotto il cursore",
    "Documentation for this": "Documentazione su questo",
    "Documentation for \u201C{w}\u201D": "Documentazione su \u201C{w}\u201D",
    "Documentation for \u201C{w}\u201D, a keyword": "Documentazione su \u201C{w}\u201D, una parola chiave",
    "Documentation for \u201C{w}\u201D, {what}": "Documentazione su \u201C{w}\u201D, {what}",
    "a TODO comment": "un commento TODO",
    "a comment": "un commento",
    "a string": "una stringa",
    "a date": "una data",
    "a number": "un numero",
    "a variable": "una variabile",
    "a word of a template": "una parola di un modello",
    "an operator": "un operatore",
    "Other systems: importing and exporting": "Altri sistemi: importare ed esportare",
    "The map of every system Logical English translates from or to, how opening another system's file, Show the Original and exporting work, and the refusals.": "La mappa di tutti i sistemi da e verso cui Logical English traduce, come funzionano l'apertura del file di un altro sistema, Mostra l'originale e l'esportazione, e i rifiuti.",
    "Other systems: import and export": "Altri sistemi: importazione ed esportazione",
    "The map of the integrations with other rule and contract systems, and a document for each.": "La mappa delle integrazioni con altri sistemi di regole e di contratti, e un documento per ciascuno.",
    "Start here: a hands-on tutorial that builds small programs \u2014 a tea party, a flying dragon, a slice of British nationality law, a tea shop \u2014 teaching how to write, query, test and debug LE in the editor, then citations, views and a second engine.": "Inizia qui: un tutorial pratico che costruisce piccoli programmi \u2014 un t\xE8, un drago che vola, un pezzo della legge britannica sulla cittadinanza, una sala da t\xE8 \u2014 e insegna a scrivere, interrogare, testare ed eseguire il debug di LE nell'editor, poi citazioni, viste e un secondo motore.",
    "A hands-on tutorial: write, query, test and debug small LE programs.": "Un tutorial pratico: scrivere, interrogare, testare ed eseguire il debug di piccoli programmi LE.",
    "MENU LANGUAGE": "LINGUA DEI MENU",
    "The language of the menus, buttons and messages. The language of a program is set by the program's own first sentence, not here.": "La lingua dei menu, dei pulsanti e dei messaggi. La lingua di un programma \xE8 stabilita dalla prima frase del programma stesso, non qui.",
    "Show the menus, buttons and messages in this language (the page reloads)": "Mostra i menu, i pulsanti e i messaggi in questa lingua (la pagina si ricarica)",
    "Copy the web address of this folder": "Copia l'indirizzo web di questa cartella",
    "(guide)": "(guida)",
    "Logical English in other languages": "Logical English in altre lingue",
    "Writing programs in Portuguese, Spanish, French, Italian or German, and choosing the language of the menus.": "Scrivere programmi in portoghese, spagnolo, francese, italiano o tedesco, e scegliere la lingua dei menu.",
    "About this folder": "Informazioni su questa cartella",
    "Copy the web address of this README": "Copia l'indirizzo web di questo README",
    "Sign in with Google": "Accedi con Google",
    "Sign in with GitHub": "Accedi con GitHub",
    "Or, with an account we created for you:": "Oppure, con un account che abbiamo creato per lei:",
    "Anybody may sign in with Google or GitHub. A licence is attached to the email address of the account.": "Chiunque pu\xF2 accedere con Google o GitHub. Una licenza \xE8 associata all'indirizzo email dell'account.",
    "Signing in is not available on this server.": "Questo server non offre l'accesso.",
    "Search the examples": "Cerca negli esempi",
    "search \u2014 a few words, or a phrase in quotes": "ricerca \u2014 alcune parole, o una frase tra virgolette",
    "in names": "nei nomi",
    "in templates": "nei modelli",
    "in the text": "nel testo",
    "everywhere": "ovunque",
    "No example matches the search.": "Nessun esempio corrisponde alla ricerca.",
    "Where to search: the names of the programs, their templates (the declaration sections), the whole text, or all three": "Dove cercare: i nomi dei programmi, i loro modelli (le sezioni di dichiarazioni), il testo intero, o tutti e tre",
    "Open": "Apri",
    "Type a few words to search the examples.": "Digita alcune parole per cercare negli esempi.",
    "The search failed.": "La ricerca non \xE8 riuscita.",
    "Waiting for the editor...": "In attesa dell'editor...",
    "No editor answered. Open the Source Graph from the editor: Misc > View Source Graph.": "Nessun editor ha risposto. Apra il grafo del programma dall'editor: Varie > Visualizza grafo del programma.",
    "Loading the program...": "Caricamento del programma...",
    "The server no longer has the program loaded. Loading it again...": "Il server non ha pi\xF9 il programma caricato. Nuovo caricamento...",
    "The server could not build the graph: ": "Il server non \xE8 riuscito a costruire il grafo: ",
    "unexpected reply": "risposta inattesa",
    "The program has nothing to show: no templates, rules, facts, scenarios or queries.": "Il programma non ha nulla da mostrare: n\xE9 modelli, n\xE9 regole, n\xE9 fatti, n\xE9 scenari, n\xE9 interrogazioni.",
    "Could not reach the server to build the graph.": "Impossibile raggiungere il server per costruire il grafo.",
    "The program could not be loaded: ": "Non \xE8 stato possibile caricare il programma: ",
    "LE Contract Assistant": "LE Contract Assistant",
    "The LE Contract Assistant needs the LE Contract Assistant licence.": "Il LE Contract Assistant richiede la licenza LE Contract Assistant.",
    "It writes the first draft of a Logical English program from a contract, its schedules and its cases.": "Scrive la prima bozza di un programma in Logical English a partire da un contratto, dalle sue condizioni particolari e dai suoi casi.",
    "Sign in with an account that holds the licence": "Acceda con un account che detiene la licenza",
    "Write to support@logicalcontracts.com to ask for one.": "Scriva a support@logicalcontracts.com per richiederne una.",
    "The LE Contract Assistant is not installed on this server.": "Il LE Contract Assistant non \xE8 installato su questo server.",
    "It is a licensed product of Logical Contracts (the LE Contract Assistant licence).": "\xC8 un prodotto in licenza di Logical Contracts (la licenza LE Contract Assistant).",
    "Smart editing": "Modifica intelligente",
    "While you type a rule, a scenario or a query, offer the rest of the sentence from the program's templates (Tab moves between its places), and the section headings at the margin. Off: the editor offers only the words already in the document.": "Mentre scrive una regola, uno scenario o un'interrogazione, propone il resto della frase dai modelli del programma (Tab passa da un posto al successivo) e, al margine, i titoli delle sezioni. Disattivata: l'editor propone solo le parole gi\xE0 presenti nel documento.",
    "The question this view answers: the program has several, and says nothing of which matters most": "La domanda a cui risponde questa vista: il programma ne ha diverse e non dice quale conti di pi\xF9",
    "case {i} of {n}": "caso {i} di {n}",
    "covered by scenario {s}": "coperto dallo scenario {s}",
    "no scenario covers this case": "nessuno scenario copre questo caso",
    "Add as scenario": "Aggiungi come scenario",
    "Add to the program a scenario that meets this case": "Aggiungere al programma uno scenario che realizza questo caso",
    "These are the answers found before the query was interrupted. There may be more.": "Queste sono le risposte trovate prima che l'interrogazione fosse interrotta. Potrebbero essercene altre.",
    "These are the answers found within {n} seconds, when the query was stopped. There may be more.": "Queste sono le risposte trovate in {n} secondi, quando l'interrogazione \xE8 stata fermata. Potrebbero essercene altre.",
    "Keep going": "Continua",
    "Run the query again, with {n} seconds to find the answers.": "Eseguire di nuovo l'interrogazione, con {n} secondi per trovare le risposte.",
    'This program is large. To answer in time, the explanations leave out why each condition of the form "it is not the case that ..." holds.': 'Questo programma \xE8 grande. Per rispondere in tempo, le spiegazioni non mostrano perch\xE9 vale ogni condizione della forma "non \xE8 vero che ...".',
    "Show the Ledger\u2026": "Mostra il registro\u2026",
    "Show the ledger of a program translated from another system: for each element of the source, whether it was translated with its meaning unchanged, with a change of meaning (and why), or not at all": "Mostra il registro di un programma tradotto da un altro sistema: per ogni elemento della fonte, se \xE8 stato tradotto senza cambiamento di significato, con un cambiamento di significato (e perch\xE9), o per niente",
    "Show the Ledger": "Mostra il registro",
    "This program has no ledger: it was not translated from another system, or the translation was made more than a day ago and was not saved with its ledger.": "Questo programma non ha registro: non \xE8 stato tradotto da un altro sistema, oppure la traduzione \xE8 stata fatta pi\xF9 di un giorno fa e non \xE8 stata salvata con il suo registro.",
    "Save the Ledger": "Salva il registro",
    "Save the ledger as a file on your computer, beside the program": "Salva il registro come file sul tuo computer, accanto al programma",
    "Open the ledger": "Apri il registro",
    "The ledger says, for each element of the source, whether it was translated with its meaning unchanged, with a change of meaning (and why), or not at all. File > Show the Ledger opens it later.": "Il registro dice, per ogni elemento della fonte, se \xE8 stato tradotto senza cambiamento di significato, con un cambiamento di significato (e perch\xE9), o per niente. File > Mostra il registro lo apre pi\xF9 tardi.",
    "The server has a key: enter yours to use it instead": "Il server ha una chiave: inserisca la sua per usarla al suo posto",
    "The server's key serves only these models:": "La chiave del server serve solo questi modelli:",
    "Without a key of your own, the server's key is used, within the server's limits. With your own key, there is no limit.": "Senza una sua chiave, si usa la chiave del server, entro i limiti del server. Con una sua chiave, non c'\xE8 limite.",
    "This server has no language-model keys of its own.": "Questo server non ha chiavi proprie di modelli linguistici.",
    "To use the assistants, enter a key of your own below.": "Per usare gli assistenti, inserisca qui sotto una sua chiave.",
    "The server has used all the money it may spend on language models for now.": "Il server ha gi\xE0 speso tutto il denaro che pu\xF2 spendere in modelli linguistici per ora.",
    "Without a key of your own, the assistants can use the server's keys with these models:": "Senza una sua chiave, gli assistenti possono usare le chiavi del server con questi modelli:",
    "Without a key of your own, the assistants can use the server's keys with all the models of these providers:": "Senza una sua chiave, gli assistenti possono usare le chiavi del server con tutti i modelli di questi fornitori:",
    "The server's keys have limits.": "Le chiavi del server hanno dei limiti.",
    "With a key of your own, you can use every model of its provider, without limits.": "Con una sua chiave, pu\xF2 usare tutti i modelli del suo fornitore, senza limiti.",
    "your key": "la sua chiave",
    "the server's key": "la chiave del server",
    "needs your key": "richiede la sua chiave",
    "This model needs a key of your own for its provider.": "Questo modello richiede una sua chiave del suo fornitore.",
    "Enter your key to continue": "Inserisca la sua chiave per continuare",
    "The server's key cannot be used now: enter yours to continue.": "La chiave del server non si pu\xF2 usare ora: inserisca la sua per continuare.",
    "Enter a key of your own in Misc \u25B8 API Keys & Assistant Settings.": "Inserisca una sua chiave in Varie \u25B8 Chiavi API e impostazioni dell'assistente.",
    "The assistant checked a changed version of the program, but did not save it.": "L'assistente ha verificato una versione modificata del programma, ma non l'ha salvata.",
    "Put that version in the editor": "Metti quella versione nell'editor",
    "Find Cases": "Cerca casi",
    "Find cases": "Cerca casi",
    "Which cases make it the case that\u2026": "Quali casi fanno s\xEC che\u2026",
    "Is there a case in which\u2026": "C'\xE8 un caso in cui\u2026",
    "Search every case the program allows, not only its scenarios: the cases in which a sentence holds, or one case that breaks a property (language reference \xA717.11)": "Cerca tutti i casi che il programma consente, non solo i suoi scenari: i casi in cui una frase \xE8 vera, o un caso che viola una propriet\xE0 (riferimento del linguaggio \xA717.11)",
    "List every case in which a sentence holds: what a scenario would have to say, and not say, for it to hold, with the scenarios of the program that meet each case": "Elenca tutti i casi in cui una frase \xE8 vera: ci\xF2 che uno scenario dovrebbe dire, e non dire, perch\xE9 sia vera, con gli scenari del programma che soddisfano ciascun caso",
    "Look for one case in which a sentence holds, for example a case that breaks a property of the program. The answer is the case, or the statement that there is no such case": "Cerca un caso in cui una frase \xE8 vera, per esempio un caso che viola una propriet\xE0 del programma. La risposta \xE8 il caso, o la dichiarazione che non esiste un tale caso",
    'Write the sentence as a condition of a rule, for example "a person gets rent support". Each answer is one case in which the sentence holds: what a scenario must say, and must not say. The answer also names the scenarios of the program that meet the case.': 'Scriva la frase come una condizione di una regola, per esempio "a person gets rent support". Ogni risposta \xE8 un caso in cui la frase \xE8 vera: ci\xF2 che uno scenario deve dire, e non deve dire. La risposta indica anche gli scenari del programma che soddisfano il caso.',
    'Write the sentence as a condition of a rule, for example "a person is eligible and the person is excluded". To check a property, write what breaks the property. The answer is a case in which the sentence holds, or the statement that there is no such case.': 'Scriva la frase come una condizione di una regola, per esempio "a person is eligible and the person is excluded". Per verificare una propriet\xE0, scriva ci\xF2 che la viola. La risposta \xE8 un caso in cui la frase \xE8 vera, o la dichiarazione che non esiste un tale caso.',
    "The search runs as a custom query that you can change and run again.": "La ricerca si esegue come un'interrogazione personalizzata che pu\xF2 modificare e rieseguire.",
    "Save as a Readable Document\u2026": "Salva come documento leggibile\u2026",
    "Save as a Readable Document": "Salva come documento leggibile",
    "Make a document of this program for a person to read without the editor \u2014 every statement exactly as written, each sentence linked to where it is defined, with contents and an index of the templates \u2014 and open or save it as a web page, a PDF, a Word document or Markdown. The comments are left out unless you include them": "Fare un documento di questo programma perch\xE9 una persona lo legga senza l'editor \u2014 ogni enunciato esattamente come \xE8 scritto, ogni frase collegata al punto in cui \xE8 definita, con indice e un indice dei modelli \u2014 e aprirlo o salvarlo come pagina web, PDF, documento Word o Markdown. I commenti sono esclusi, a meno che non li includa",
    "A document of the program for a person to read without the editor: every statement exactly as written, with contents, links from each sentence to where it is defined, and an index of the templates.": "Un documento del programma perch\xE9 una persona lo legga senza l'editor: ogni enunciato esattamente come \xE8 scritto, con indice, collegamenti da ogni frase al punto in cui \xE8 definita e un indice dei modelli.",
    "Web page (HTML)": "Pagina web (HTML)",
    "PDF (printed from the browser)": "PDF (stampato dal browser)",
    "Word (.docx)": "Word (.docx)",
    "Markdown": "Markdown",
    "Format": "Formato",
    "Style": "Stile",
    "Comments": "Commenti",
    "Plain": "Semplice",
    "Compact": "Compatto",
    "Legal": "Giuridico",
    "Colourful": "Colorato",
    "Editor colours": "Colori dell'editor",
    "How the web page looks when it opens. The page has a menu to change the style.": "L'aspetto della pagina web quando si apre. La pagina ha un menu per cambiare lo stile.",
    "Include the comments of the program": "Includere i commenti del programma",
    "The comments are the author's notes and can be private, so they are left out unless you include them. A comment that starts with Copyright, Licence or Disclaimer is a notice: it is always kept, at the start of the document.": "I commenti sono note dell'autore e possono essere privati, quindi sono esclusi, a meno che non li includa. Un commento che inizia con Copyright, Licenza o Avvertenza \xE8 un avviso: \xE8 sempre conservato, all'inizio del documento.",
    "Open the document in a new tab of the browser": "Aprire il documento in una nuova scheda del browser",
    "Save the document as a file on your computer": "Salvare il documento come file sul computer",
    "Making the document\u2026": "Creazione del documento\u2026",
    'The document opens in a new tab with the print dialog: choose "Save as PDF" there.': 'Il documento si apre in una nuova scheda con la finestra di stampa: scegliere l\xEC "Salva come PDF".',
    "Untitled program": "Programma senza titolo",
    "Knowledge base": "Base di conoscenza",
    "Included resources": "Risorse incluse",
    "Services": "Servizi",
    "Kinds of things": "Tipi di cose",
    "Fluents": "Fluenti",
    "Events": "Eventi",
    "Actions": "Azioni",
    "Constants": "Costanti",
    "Functions": "Funzioni",
    "Decision table": "Tabella decisionale",
    "View": "Vista",
    "Cells of a service": "Celle di un servizio",
    "Section": "Sezione",
    "A program in Logical English": "Un programma in Italiano Logico",
    "A program in Logical English for LPS (Logic Production System)": "Un programma in Italiano Logico per LPS (Logic Production System)",
    "Contents": "Indice",
    "Notices": "Avvisi",
    "Index of templates": "Indice dei modelli",
    "Each template of the program, with the number of the statement that declares it, the statements that define it, and the statements that use it.": "Ogni modello del programma, con il numero dell'enunciato che lo dichiara, gli enunciati che lo definiscono e gli enunciati che lo usano.",
    "declared in": "dichiarato in",
    "defined in": "definito in",
    "also defined in": "definito anche in",
    "used in": "usato in",
    "not defined by a rule": "non definito da una regola",
    "The comments of the program are not shown.": "I commenti del programma non sono mostrati.",
    "The comments of the program are shown in grey.": "I commenti del programma sono mostrati in grigio.",
    "Print or save as PDF": "Stampa o salva come PDF",
    "How to read this document": "Come leggere questo documento",
    "This document is the program, word for word. Each numbered statement is one statement of the program.": "Questo documento \xE8 il programma, parola per parola. Ogni enunciato numerato \xE8 un enunciato del programma.",
    "Words of Logical English itself, such as if, and, or": "Parole del linguaggio stesso, come se, e, o",
    "The words of a template: select them to go to where the sentence is defined": "Le parole di un modello: selezionarle per andare al punto in cui la frase \xE8 definita",
    "The words of a template where a rule or a fact defines it": "Le parole di un modello dove una regola o un fatto lo definisce",
    "A variable: it stands for any thing of its kind": "Una variabile: rappresenta qualsiasi cosa del suo tipo",
    "A value: one fixed thing, number or text": "Un valore: una cosa, un numero o un testo fisso",
    "A place of a template, which a sentence fills": "Un posto di un modello, che una frase riempie",
    "Template": "Modello",
    "Fluent": "Fluente",
    "Event": "Evento",
    "Action": "Azione",
    "Constant": "Costante",
    "Function": "Funzione",
    "Rule": "Regola",
    "Fact": "Fatto",
    "Causal law": "Legge causale",
    "Reactive rule": "Regola reattiva",
    "Constraint": "Vincolo",
    "Initial state": "Stato iniziale",
    "Goal": "Obiettivo",
    "Setting": "Impostazione",
    "Expected answers": "Risposte attese",
    "Fact of the scenario": "Fatto dello scenario",
    "Included resource": "Risorsa inclusa",
    "Service": "Servizio",
    "Sentence of a view": "Frase di una vista",
    "Kind of thing": "Tipo di cosa",
    "Statement": "Enunciato",
    "Comment": "Commento",
    "Made from {name} on {date}.": "Fatto a partire da {name} il {date}.",
    "The server did not answer, so the document was not made. Try again.": "Il server non ha risposto, quindi il documento non \xE8 stato fatto. Riprovare.",
    "Copy link": "Copia link",
    "The link opens the document only for people who are signed in to this server; anybody else is asked to sign in first.": "Il link apre il documento solo per chi ha effettuato l'accesso a questo server; gli altri devono prima accedere.",
    "It shows the program as the server keeps it, without your unsaved changes.": "Mostra il programma come lo conserva il server, senza le modifiche non salvate.",
    "Link copied.": "Link copiato.",
    "This version of the editor runs in the browser and has no server, so a document has no address to share.": "Questa versione dell'editor funziona nel browser e non ha un server, quindi un documento non ha un indirizzo da condividere.",
    "Only a program that the server keeps has a link: open the program from the server's examples.": "Solo un programma conservato dal server ha un link: aprire il programma dagli esempi del server.",
    "Copy the address of this document, to send to somebody. It opens only for people who are signed in to this server.": "Copiare l'indirizzo di questo documento, per inviarlo a qualcuno. Si apre solo per chi ha effettuato l'accesso a questo server.",
    "The server did not answer. Check the connection and try again.": "Il server non ha risposto. Controllare la connessione e riprovare.",
    "1 fact in the program": "1 fatto nel programma",
    "All the scenarios": "Tutti gli scenari",
    "As a hierarchy: each box is below or after the boxes that use it": "Come gerarchia: ogni riquadro sta sotto o dopo i riquadri che lo usano",
    "As a network: boxes that are connected come near each other": "Come rete: i riquadri collegati si avvicinano",
    'Below each condition, show in how many scenarios the condition is true (for example, "held in 2 of 5").': 'Sotto ogni condizione, mostrare in quanti scenari la condizione \xE8 vera (per esempio, "vera in 2 su 5").',
    "Building the tree and running the scenarios...": "Costruzione dell'albero ed esecuzione degli scenari...",
    "CALCULATION OR COMPARISON": "CALCOLO O CONFRONTO",
    "CONDITION": "CONDIZIONE",
    "Click: show it in the editor. Double-click: fold or unfold.": "Clic: mostrarlo nell'editor. Doppio clic: piegare o aprire.",
    "Click: show which conditions are true in this scenario. Double-click: show the scenario in the editor.": "Clic: mostrare quali condizioni sono vere in questo scenario. Doppio clic: mostrare lo scenario nell'editor.",
    "Copy a link that opens the graph on this box": "Copiare un collegamento che apre il grafo su questo riquadro",
    "Copy the text of this box to the clipboard": "Copiare il testo di questo riquadro negli appunti",
    "Could not reach the server to build the tree.": "Impossibile raggiungere il server per costruire l'albero.",
    "Depends-on": "Dipende da",
    "Depth": "Profondit\xE0",
    "Double-click: fold or unfold.": "Doppio clic: piegare o aprire.",
    "Error": "Errore",
    "FACTS": "FATTI",
    "Fail": "Fallito",
    "From left to right": "Da sinistra a destra",
    "From top to bottom": "Dall'alto in basso",
    "GIVEN BY THE SCENARIOS": "DATO DAGLI SCENARI",
    "GROUP OF CONDITIONS": "GRUPPO DI CONDIZIONI",
    "Get the graph again from the program in the editor, after you change the program": "Ottenere di nuovo il grafo dal programma nell'editor, dopo aver modificato il programma",
    "Get the tree again from the program in the editor, after you change the program": "Ottenere di nuovo l'albero dal programma nell'editor, dopo aver modificato il programma",
    "Held counts": "Conteggi",
    "How many levels of conditions to show around the query. More levels show more detail, but the tree gets larger.": "Quanti livelli di condizioni mostrare attorno all'interrogazione. Pi\xF9 livelli mostrano pi\xF9 dettagli, ma l'albero diventa pi\xF9 grande.",
    "How the boxes are put on the page": "Come i riquadri sono disposti sulla pagina",
    "In layers: each box is after the boxes that it uses": "A strati: ogni riquadro sta dopo i riquadri che usa",
    "In rows and columns": "In righe e colonne",
    "Is-a": "\xC8 un",
    "Logical English Graph View": "Grafo di Logical English",
    "Logical English Knowledge Graph": "Grafo della conoscenza di Logical English",
    "Logical English Radial Tree": "Albero radiale di Logical English",
    "Move the graph to the centre of the window, at the same zoom": "Spostare il grafo al centro della finestra, con lo stesso zoom",
    "NO": "NO",
    "NOT": "NON",
    "AND": "E",
    "OR": "O",
    "FOR ALL": "PER OGNI",
    "Negates": "Nega",
    "No editor answered. Open the Radial Tree from the editor: select a query, then Misc > Radial Tree.": "Nessun editor ha risposto. Apra l'albero radiale dall'editor: selezioni un'interrogazione, poi Varie > Albero radiale.",
    "No query. Open the Radial Tree from the editor: select a query, then Misc > Radial Tree.": "Nessuna interrogazione. Apra l'albero radiale dall'editor: selezioni un'interrogazione, poi Varie > Albero radiale.",
    "No scenario expects answers for this query.": "Nessuno scenario si aspetta risposte per questa interrogazione.",
    "On a circle": "Su un cerchio",
    "Pass": "Superato",
    "Passed when the answers are the expected answers": "Superato quando le risposte sono quelle attese",
    "Put the graph again as a tree that starts at this box": "Disporre di nuovo il grafo come un albero che inizia da questo riquadro",
    "QUERY": "INTERROGAZIONE",
    "RULE": "REGOLA",
    "Radial Tree": "Albero radiale",
    "Rules": "Regole",
    "Select a query in the Query panel first. The Radial Tree shows one query of the program.": "Selezioni prima un'interrogazione nel pannello delle interrogazioni. L'albero radiale mostra un'interrogazione del programma.",
    "Show the conditions that come from facts: the facts of the program and the facts that the scenarios give.": "Mostrare le condizioni che vengono da fatti: i fatti del programma e i fatti che danno gli scenari.",
    "Show the facts of one scenario only, or of all the scenarios (None). The facts show when Facts and Scenarios are both selected below.": "Mostrare i fatti di un solo scenario, o di tutti gli scenari (Nessuno). I fatti appaiono quando Fatti e Scenari sono entrambi selezionati sotto.",
    "Show the facts: the sentences without conditions, in the knowledge base and (with Scenarios) in the scenarios": "Mostrare i fatti: le frasi senza condizioni, nella base di conoscenza e (con Scenari) negli scenari",
    'Show the lines from a rule to each template that it uses with "it is not the case that"': 'Mostrare le linee da una regola a ogni modello che usa con "non \xE8 il caso che"',
    "Show the lines from a rule to the rules and facts that it depends on": "Mostrare le linee da una regola alle regole e ai fatti da cui dipende",
    "Show the lines from a rule, a fact or a query to each template that it uses": "Mostrare le linee da una regola, un fatto o un'interrogazione a ogni modello che usa",
    "Show the lines from a type to the type that it is a kind of": "Mostrare le linee da un tipo al tipo di cui \xE8 una specie",
    "Show the panel with the scenarios and their test results for this query. Click a scenario in the panel to show which conditions are true in it.": "Mostrare il pannello con gli scenari e i risultati dei loro test per questa interrogazione. Clicchi su uno scenario del pannello per mostrare quali condizioni vi sono vere.",
    "Show the queries: the questions that the program declares": "Mostrare le interrogazioni: le domande che il programma dichiara",
    'Show the rules: the sentences with "if" that conclude something from conditions': 'Mostrare le regole: le frasi con "se" che concludono qualcosa da condizioni',
    "Show the scenarios: the sets of facts that describe one case each": "Mostrare gli scenari: gli insiemi di fatti che descrivono ciascuno un caso",
    'Show the templates: the sentence patterns that the program declares, for example "*a person* is happy"': 'Mostrare i modelli: gli schemi di frase che il programma dichiara, per esempio "*una persona* \xE8 felice"',
    "Show the types: the kinds of thing in the templates (for example, a person), and which type is a kind of which": "Mostrare i tipi: le specie di cosa nei modelli (per esempio, una persona), e quale tipo \xE8 una specie di quale",
    "Tests": "Test",
    "The answers that the query gets in the scenario": "Le risposte che l'interrogazione ottiene nello scenario",
    'The answers that the scenario expects (its "expects answers" line)': 'Le risposte che lo scenario si aspetta (la sua riga "expects answers")',
    "The direction of the layers, for the ELK and Dagre layouts": "La direzione degli strati, per le disposizioni ELK e Dagre",
    "The kinds of box that show in the graph": "Le specie di riquadro che appaiono nel grafo",
    "The kinds of line that show in the graph": "Le specie di linea che appaiono nel grafo",
    "The program has no query with this name: ": "Il programma non ha nessuna interrogazione con questo nome: ",
    "The program has no scenarios.": "Il programma non ha scenari.",
    "The scenario: the facts of one case": "Lo scenario: i fatti di un caso",
    'The selection is not a query. Select a query of the program (a "query ... is:" statement), then try again.': `La selezione non \xE8 un'interrogazione. Selezioni un'interrogazione del programma (una dichiarazione "l'interrogazione ... \xE8:"), poi riprovi.`,
    "The server could not build the tree: ": "Il server non \xE8 riuscito a costruire l'albero: ",
    "The time limit stopped some checks: some counts are incomplete.": "Il limite di tempo ha fermato alcuni controlli: alcuni conteggi sono incompleti.",
    "The tree is too large: some conditions are not unfolded.": "L'albero \xE8 troppo grande: alcune condizioni non sono aperte.",
    "Type words to find the boxes that contain them. The other boxes become pale.": "Scriva delle parole per trovare i riquadri che le contengono. Gli altri riquadri diventano pallidi.",
    "Types": "Tipi",
    "Unknown": "Sconosciuto",
    "Uses": "Usa",
    "YES": "S\xCC",
    "Zoom and move the graph so that all of it shows in the window": "Regolare zoom e posizione perch\xE9 tutto il grafo appaia nella finestra",
    "Zoom and move the tree so that all of it shows in the window": "Regolare zoom e posizione perch\xE9 tutto l'albero appaia nella finestra",
    "Zoom in": "Ingrandisci",
    "Zoom out": "Riduci",
    "calculation or comparison": "calcolo o confronto",
    "facts in the program": "fatti nel programma",
    "folded: double-click to unfold": "piegato: doppio clic per aprire",
    "given by the scenarios": "dato dagli scenari",
    "held in": "vera in",
    "more conditions: double-click, or increase the depth": "altre condizioni: doppio clic, o aumenti la profondit\xE0",
    "no rule or fact gives it": "nessuna regola o fatto la d\xE0",
    "none": "nessuna",
    "not checked (time limit)": "non controllato (limite di tempo)",
    "of": "su",
    "recursive: see above": "ricorsiva: vedere sopra",
    "scenarios. Click a scenario to show which conditions are true in it; click it again to show the counts.": "scenari. Clicchi su uno scenario per mostrare quali condizioni vi sono vere; clicchi di nuovo per mostrare i conteggi.",
    "tests passed for this query.": "test superati per questa interrogazione.",
    "unknown": "sconosciuto",
    "Show the query that is selected in the Query panel as a radial tree, in a new browser tab: the query at the centre, then the rules that can conclude it and their conditions, with the test results of the scenarios": "Mostrare l'interrogazione selezionata nel pannello delle interrogazioni come albero radiale, in una nuova scheda: l'interrogazione al centro, poi le regole che possono concluderla e le loro condizioni, con i risultati dei test degli scenari",
    "decision table": "tabella decisionale",
    "DECISION TABLE": "TABELLA DECISIONALE",
    "not run (time limit)": "non eseguito (limite di tempo)",
    "Write anyway, with residues": "Scrivi comunque, con i residui",
    "Write anyway writes the parts that can be translated. Each part that cannot be translated, and each part that uses one, is added at the end as a comment, with its line and the reason.": "Scrivi comunque scrive le parti che si possono tradurre. Ogni parte che non si pu\xF2 tradurre, e ogni parte che ne usa una, \xE8 aggiunta alla fine come commento, con la sua riga e il motivo.",
    "The facts to insert (untick a fact to leave it out):": "I fatti da inserire (togli la spunta per escludere un fatto):",
    "From the text": "Dal testo",
    "Questions for you (the background rules disagree):": "Domande per te (le regole del contesto non concordano):",
    "Left out, because the text states otherwise:": "Esclusi, perch\xE9 il testo dice altro:",
    "Noted, and no background rule used it:": "Annotato, e nessuna regola del contesto lo ha usato:",
    "What the reader noted:": "Ci\xF2 che il lettore ha annotato:",
    "Applying the facts background\u2026": "Applicazione del contesto dei fatti\u2026",
    "Facts added by the facts background": "Fatti aggiunti dal contesto dei fatti",
    "Apply the facts background": "Applica il contesto dei fatti",
    "Run the rules of the facts background on these facts, and add the facts that follow": "Esegui le regole del contesto dei fatti su questi fatti, e aggiungi i fatti che ne seguono",
    "Insert": "Inserisci",
    "Stopped: the goal is about to be proved.": "Fermo: l'obiettivo sta per essere dimostrato.",
    "Stopped: the goal is proved.": "Fermo: l'obiettivo \xE8 dimostrato.",
    "Stopped: the goal cannot be proved.": "Fermo: l'obiettivo non pu\xF2 essere dimostrato.",
    "Stopped: an error happened in the goal.": "Fermo: si \xE8 verificato un errore nell'obiettivo.",
    "Stopped at a breakpoint.": "Fermo a un punto di interruzione.",
    "Stopped.": "Fermo.",
    "Translating {file}: this takes about {time}. You can cancel it.": "Traduzione di {file}: richiede circa {time}. Pu\xF2 annullarla.",
    "Translating {file} takes longer than expected. You can cancel it.": "La traduzione di {file} richiede pi\xF9 del previsto. Pu\xF2 annullarla.",
    "Time so far:": "Tempo trascorso:",
    "{n} seconds": "{n} secondi",
    "{n} minutes": "{n} minuti",
    "The translation was cancelled.": "La traduzione \xE8 stata annullata."
  },
  "de": {
    "+ Add": "+ Hinzuf\xFCgen",
    "+ Add Query": "+ Abfrage hinzuf\xFCgen",
    "API Keys &amp; Assistant Settings": "API-Schl\xFCssel und Einstellungen des Assistenten",
    "API Keys &amp; Assistant Settings...": "API-Schl\xFCssel und Einstellungen des Assistenten...",
    "Add condition": "Bedingung hinzuf\xFCgen",
    "Add fact": "Fakt hinzuf\xFCgen",
    "Add query": "Abfrage hinzuf\xFCgen",
    "Anthropic API Key:": "Anthropic-API-Schl\xFCssel:",
    "Ask the assistant (e.g., 'Fix indentation', 'Draft a program for...')": "Fragen Sie den Assistenten (z. B. \u201EEinr\xFCckung korrigieren\u201C, \u201EEin Programm entwerfen f\xFCr...\u201C)",
    "Assistant Max Steps (1-50):": "Maximale Schritte des Assistenten (1-50):",
    "Assistant Model:": "Modell des Assistenten:",
    "Assume fact": "Fakt annehmen",
    "Auto Layout": "Automatisches Layout",
    "Cancel": "Abbrechen",
    "Center": "Zentrieren",
    "Choose a program": "Programm ausw\xE4hlen",
    "Choose a program to explore.": "W\xE4hlen Sie ein Programm zum Erkunden aus.",
    "Circle": "Kreis",
    "Clone Tool": "Klonwerkzeug",
    "Clone tool: click a node to duplicate it (needed when the proof uses the same rule more than once)": "Klonwerkzeug: Klicken Sie auf einen Knoten, um ihn zu duplizieren (n\xF6tig, wenn der Beweis dieselbe Regel mehr als einmal verwendet)",
    "Close": "Schlie\xDFen",
    "Close this panel": "Diesen Bereich schlie\xDFen",
    "Collapse All": "Alle einklappen",
    "Failed to load examples.": "Die Beispiele konnten nicht geladen werden.",
    "filter \u2014 type any part of a name": "Filter \u2014 geben Sie einen beliebigen Teil eines Namens ein",
    "Loading examples...": "Beispiele werden geladen...",
    "loading\u2026": "wird geladen\u2026",
    "No example matches the filter.": "Kein Beispiel entspricht dem Filter.",
    "The s(CASP) program could not be produced.": "Das s(CASP)-Programm konnte nicht erzeugt werden.",
    "condition": "Bedingung",
    "Continue": "Fortsetzen",
    "Continue (F5) \u2014 resume running until a breakpoint (click the margin left of a line number to set one), the next answer, or the end of the query.": "Fortsetzen (F5) \u2014 setzt die Ausf\xFChrung fort bis zu einem Haltepunkt (klicken Sie in den Rand links neben einer Zeilennummer, um einen zu setzen), bis zur n\xE4chsten Antwort oder bis zum Ende der Abfrage.",
    "Copy": "Kopieren",
    "Copy Answer": "Antwort kopieren",
    "Copy Explanation": "Erkl\xE4rung kopieren",
    "Copy Mermaid": "Mermaid kopieren",
    "Copy Node": "Knoten kopieren",
    "Copy Scenario": "Szenario kopieren",
    "Copy URL": "URL kopieren",
    "Copy as Mermaid diagram": "Als Mermaid-Diagramm kopieren",
    "Copy the visible graph as a Mermaid diagram (text), pasteable into GitHub, Obsidian, mermaid.live\u2026": "Den sichtbaren Graphen als Mermaid-Diagramm (Text) kopieren, zum Einf\xFCgen in GitHub, Obsidian, mermaid.live\u2026",
    "Custom Query:": "Eigene Abfrage:",
    "Custom Scenario Facts:": "Eigene Szenario-Fakten:",
    "Cut": "Ausschneiden",
    "Dagre (Hierarchical)": "Dagre (hierarchisch)",
    "Dark": "Dunkel",
    "Dark Theme": "Dunkles Design",
    "declaration": "Deklaration",
    "Detailed failure explanations (per-rule nodes)": "Detaillierte Erkl\xE4rungen von Fehlschl\xE4gen (Knoten pro Regel)",
    "Direction": "Richtung",
    "ELK (Layered)": "ELK (in Schichten)",
    "Edge Types": "Kantentypen",
    "Edit": "Bearbeiten",
    "Edit Queries\u2026": "Abfragen bearbeiten\u2026",
    "Edit Scenarios\u2026": "Szenarien bearbeiten\u2026",
    "Enter facts here...": "Fakten hier eingeben...",
    "Enter query here...": "Abfrage hier eingeben...",
    "Expand All": "Alle ausklappen",
    "Explanation Drill": "Erkl\xE4rung erkunden",
    "Explanation Drill\u2026": "Erkl\xE4rung erkunden\u2026",
    "Explanations Preferences": "Einstellungen f\xFCr Erkl\xE4rungen",
    "fact": "Fakt",
    "File": "Datei",
    "Filter programs": "Programme filtern",
    "Filter\u2026": "Filtern\u2026",
    "Find": "Suchen",
    "Fit View": "Ansicht einpassen",
    "Fit to Screen": "An Bildschirm anpassen",
    "Fold all rules for this predicate": "Alle Regeln dieses Pr\xE4dikats einklappen",
    "Go back (to where you jumped from)": "Zur\xFCck (zu der Stelle, von der Sie gesprungen sind)",
    "Go to full sub-explanation": "Zur vollst\xE4ndigen Teilerkl\xE4rung gehen",
    "Google API Key:": "Google-API-Schl\xFCssel:",
    "Grid": "Raster",
    "Groq API Key:": "Groq-API-Schl\xFCssel:",
    "Help": "Hilfe",
    "Hide repeated explanations": "Wiederholte Erkl\xE4rungen ausblenden",
    "High Contrast": "Hoher Kontrast",
    "Home": "Startseite",
    "Horizontal (L\u2192R)": "Horizontal (L\u2192R)",
    "Insert into Editor": "In den Editor einf\xFCgen",
    "Interrupt": "Unterbrechen",
    "Introduction to Logical English (tutorial)": "Einf\xFChrung in Logical English (Tutorial)",
    "Keys and preferences are stored in your browser's local storage.": "Schl\xFCssel und Einstellungen werden im lokalen Speicher Ihres Browsers gespeichert.",
    "LE Debugger": "LE-Debugger",
    "LE Proof Game": "LE-Beweisspiel",
    "Large": "Gro\xDF",
    "Layout": "Layout",
    "Light": "Hell",
    "Light Mode": "Leichter Modus",
    "Light Mode runs a fast, in-process Prolog loop. Uncheck for Deep Mode (full opencode agent with file/web/shell tools).": "Der leichte Modus f\xFChrt eine schnelle Prolog-Schleife im selben Prozess aus. Entfernen Sie das H\xE4kchen f\xFCr den tiefen Modus (vollst\xE4ndiger opencode-Agent mit Datei-, Web- und Shell-Werkzeugen).",
    "Light Theme": "Helles Design",
    "Load": "Laden",
    "Loading models...": "Modelle werden geladen...",
    "Logical English": "Logical English",
    "Logical English syntax (reference)": "Syntax von Logical English (Referenz)",
    "Medium": "Mittel",
    "Misc": "Sonstiges",
    "Name": "Name",
    "New": "Neu",
    "New from URL": "Neu aus URL",
    "New from URL...": "Neu aus URL...",
    "No definition found for": "Keine Definition gefunden f\xFCr",
    "No occurrences found for": "Keine Vorkommen gefunden f\xFCr",
    "No rules for": "Keine Regeln f\xFCr",
    "Node Types": "Knotentypen",
    "None": "Keines",
    "Occurrences": "Vorkommen",
    "Open Scenario Variations: alter the selected scenario and run one or more queries against the variation, in a separate window": "Szenariovarianten \xF6ffnen: \xC4ndern Sie das ausgew\xE4hlte Szenario und f\xFChren Sie eine oder mehrere Abfragen auf der Variante aus, in einem eigenen Fenster",
    "Open example from server...": "Beispiel vom Server \xF6ffnen...",
    "Open example from server": "Beispiel vom Server \xF6ffnen",
    "Open the Proof Game: interactively build a proof of the selected query by connecting its facts and rules": "Das Beweisspiel \xF6ffnen: Bauen Sie interaktiv einen Beweis der ausgew\xE4hlten Abfrage, indem Sie ihre Fakten und Regeln verbinden",
    "Open...": "\xD6ffnen...",
    "OpenAI API Key:": "OpenAI-API-Schl\xFCssel:",
    "PROLOG Equivalent": "PROLOG-Entsprechung",
    "s(CASP) Equivalent": "s(CASP)-Entsprechung",
    "Paste": "Einf\xFCgen",
    "Patch scenario": "Szenario anpassen",
    "Predicates Legend": "Legende der Pr\xE4dikate",
    "Preferences...": "Einstellungen...",
    "Prefix for failed nodes:": "Pr\xE4fix f\xFCr fehlgeschlagene Knoten:",
    "Proof Game": "Beweisspiel",
    "Query": "Abfrage",
    "query": "Abfrage",
    "Query Editor": "Abfrage-Editor",
    "Query:": "Abfrage:",
    "Redraw from here": "Von hier aus neu zeichnen",
    "Refresh": "Aktualisieren",
    "Replace": "Ersetzen",
    "rule head": "Schlussfolgerung einer Regel",
    "Save": "Speichern",
    "Save As...": "Speichern unter...",
    "Scenario": "Szenario",
    "Scenario Editor": "Szenario-Editor",
    "scenario fact": "Szenario-Fakt",
    "Scenario Variations": "Szenariovarianten",
    "Scenario:": "Szenario:",
    "Search nodes...": "Knoten suchen...",
    "Select a query...": "Abfrage ausw\xE4hlen...",
    "Select a scenario...": "Szenario ausw\xE4hlen...",
    "Send": "Senden",
    "Send command to the LE Assistant": "Befehl an den LE-Assistenten senden",
    "Show definition": "Definition anzeigen",
    "Show occurrences": "Vorkommen anzeigen",
    "Show Proof": "Beweis anzeigen",
    "Show important reason": "Wichtigen Grund anzeigen",
    "Small": "Klein",
    "Step": "Einzelschritt",
    "Step (F11) \u2014 advance one step to the next goal being proved. The call stack and the VARIABLES panel update to show the new position and any bindings made so far.": "Einzelschritt (F11) \u2014 geht einen Schritt weiter zum n\xE4chsten Ziel, das bewiesen wird. Die Aufrufliste und der Bereich VARIABLES zeigen danach die neue Position und die bisher hergestellten Bindungen.",
    "Stop": "Stoppen",
    "Stop \u2014 end the trace and the query.": "Stoppen \u2014 beendet die Ablaufverfolgung und die Abfrage.",
    "The editor manual: files, queries, scenario/query editors, explanations.": "Das Handbuch des Editors: Dateien, Abfragen, Szenario- und Abfrage-Editor, Erkl\xE4rungen.",
    "The language reference: every LE construct.": "Die Sprachreferenz: jedes Konstrukt von LE.",
    "This prefix is prepended to failed nodes when copying explanations to plain text or HTML.": "Dieses Pr\xE4fix wird fehlgeschlagenen Knoten vorangestellt, wenn Erkl\xE4rungen als reiner Text oder als HTML kopiert werden.",
    "Together API Key:": "Together-API-Schl\xFCssel:",
    "Trace": "Ablauf verfolgen",
    "Type Hierarchy": "Typhierarchie",
    "Unfold all rules for this predicate": "Alle Regeln dieses Pr\xE4dikats ausklappen",
    "URL of a Logical English program:": "URL eines Programms in Logical English:",
    "Using this editor (manual)": "Diesen Editor verwenden (Handbuch)",
    "Vertical (T\u2192B)": "Vertikal (O\u2192U)",
    "View Source Graph": "Quellgraph anzeigen",
    "Visualize the program's templates, rules, facts, scenarios and queries as a dependency graph, in a new browser tab": "Die Vorlagen, Regeln, Fakten, Szenarien und Abfragen des Programms als Abh\xE4ngigkeitsgraph darstellen, in einem neuen Browser-Tab",
    "When on (the default), a sub-explanation that occurs several times in a success or failure explanation is shown once and tagged with its count. Turn off to see every occurrence in full (larger trees).": "Wenn eingeschaltet (Standard), wird eine Teilerkl\xE4rung, die in einer Erkl\xE4rung eines Erfolgs oder eines Fehlschlags mehrmals vorkommt, einmal gezeigt und mit ihrer Anzahl markiert. Schalten Sie die Option aus, um jedes Vorkommen vollst\xE4ndig zu sehen (gr\xF6\xDFere B\xE4ume).",
    "When on, a failed predicate with several rules shows an intermediate node per rule (navigable to that rule), with each rule's failed sub-goals beneath it. Slower; off by default.": "Wenn eingeschaltet, zeigt ein fehlgeschlagenes Pr\xE4dikat mit mehreren Regeln einen Zwischenknoten pro Regel (von dort gelangen Sie zu dieser Regel), darunter die fehlgeschlagenen Teilziele jeder Regel. Langsamer; standardm\xE4\xDFig ausgeschaltet.",
    "Zoom In": "Vergr\xF6\xDFern",
    "Zoom Out": "Verkleinern",
    "and": "und",
    "fCoSE (Default)": "fCoSE (Standard)",
    "not": "nicht",
    "or": "oder",
    "query name": "Name der Abfrage",
    "scenario name": "Name des Szenarios",
    "Are you sure you want to miss the excitement of finding the proof yourself?": "Sind Sie sicher, dass Sie auf die Spannung verzichten wollen, den Beweis selbst zu finden?",
    "No proof found for this query.": "Kein Beweis f\xFCr diese Abfrage gefunden.",
    "No answer: build the proof that this query FAILS": "Keine Antwort: Bauen Sie den Beweis, dass diese Abfrage FEHLSCHL\xC4GT",
    "(empty)": "(leer)",
    "A query name must be a single word or number (no spaces).": "Der Name einer Abfrage muss ein einzelnes Wort oder eine Zahl sein (ohne Leerzeichen).",
    "A scenario name must be a single word (no spaces).": "Der Name eines Szenarios muss ein einzelnes Wort sein (ohne Leerzeichen).",
    "Accept?": "Akzeptieren?",
    "Not yet": "Noch nicht",
    "Add a query first.": "F\xFCgen Sie zuerst eine Abfrage hinzu.",
    "Add at least one condition to the query.": "F\xFCgen Sie der Abfrage mindestens eine Bedingung hinzu.",
    "Another...": "Andere...",
    "Answer the highlighted question, or revise an earlier one.": "Beantworten Sie die hervorgehobene Frage, oder \xFCberarbeiten Sie eine fr\xFChere.",
    "Click to show this in the editor": "Klicken Sie, um dies im Editor zu zeigen",
    "Configure an LLM model first: in the main editor, Misc \u2192 API Keys\u2026": "Richten Sie zuerst ein LLM-Modell ein: im Haupteditor, Sonstiges \u2192 API-Schl\xFCssel\u2026",
    "Connecting to debugger...": "Verbindung zum Debugger wird hergestellt...",
    "Copied to clipboard": "In die Zwischenablage kopiert",
    "Copied!": "Kopiert!",
    "Copied": "Kopiert",
    "Copy URL is only available for existing examples.": "\u201EURL kopieren\u201C ist nur f\xFCr vorhandene Beispiele verf\xFCgbar.",
    "Copy the query text:": "Kopieren Sie den Text der Abfrage:",
    "Copy the scenario text:": "Kopieren Sie den Text des Szenarios:",
    "Could not load the program on the server.": "Das Programm konnte auf dem Server nicht geladen werden.",
    "Could not reach the server.": "Der Server ist nicht erreichbar.",
    "Debugger connected. Initializing...": "Debugger verbunden. Initialisierung...",
    "Debugger disconnected.": "Debugger getrennt.",
    "Delete condition": "Bedingung l\xF6schen",
    "Delete this question": "Diese Frage l\xF6schen",
    "Delete": "L\xF6schen",
    "Discard unsaved changes and load the selected query?": "Nicht gespeicherte \xC4nderungen verwerfen und die ausgew\xE4hlte Abfrage laden?",
    "Discard unsaved changes and load the selected scenario?": "Nicht gespeicherte \xC4nderungen verwerfen und das ausgew\xE4hlte Szenario laden?",
    "Done": "Fertig",
    "Download": "Herunterladen",
    "Error connecting to server for game data.": "Fehler bei der Verbindung zum Server f\xFCr die Spieldaten.",
    "Error executing query.": "Fehler beim Ausf\xFChren der Abfrage.",
    "Error loading module: ": "Fehler beim Laden des Moduls: ",
    "Error: ": "Fehler: ",
    "Explanation": "Erkl\xE4rung",
    "Failed to get game data from server.": "Die Spieldaten konnten nicht vom Server abgerufen werden.",
    "Failed to load example from server.": "Das Beispiel konnte nicht vom Server geladen werden.",
    "Generate": "Erzeugen",
    "Generating and verifying\u2026": "Erzeugen und Pr\xFCfen\u2026",
    "Indent (nest this condition to bind tighter)": "Einr\xFCcken (diese Bedingung verschachteln, damit sie enger bindet)",
    "Insert anyway": "Trotzdem einf\xFCgen",
    "Inserted into editor": "In den Editor eingef\xFCgt",
    "Interrupting\u2026": "Wird unterbrochen\u2026",
    "Loading module on server...": "Modul wird auf dem Server geladen...",
    "Loading\u2026": "Wird geladen\u2026",
    "Mermaid diagram copied to clipboard": "Mermaid-Diagramm in die Zwischenablage kopiert",
    "New query": "Neue Abfrage",
    "New scenario": "Neues Szenario",
    "New\u2026": "Neu\u2026",
    "No answers (false)": "Keine Antworten (falsch)",
    "No conditions yet \u2014 pick a template below and click \u201CAdd\u201D.": "Noch keine Bedingungen \u2014 w\xE4hlen Sie unten eine Vorlage und klicken Sie auf \u201EHinzuf\xFCgen\u201C.",
    "No explanation to drill.": "Keine Erkl\xE4rung zum Erkunden.",
    "No facts yet \u2014 pick a template below and click \u201CAdd\u201D.": "Noch keine Fakten \u2014 w\xE4hlen Sie unten eine Vorlage und klicken Sie auf \u201EHinzuf\xFCgen\u201C.",
    "No model configured": "Kein Modell eingerichtet",
    "No results returned.": "Keine Ergebnisse zur\xFCckgegeben.",
    "No variables for this call.": "Keine Variablen f\xFCr diesen Aufruf.",
    "Node copied to clipboard": "Knoten in die Zwischenablage kopiert",
    "Nothing else to show. Feel free to alter your choices above.": "Nichts weiter zu zeigen. Sie k\xF6nnen Ihre Auswahl oben \xE4ndern.",
    "Please enter a custom query.": "Bitte geben Sie eine eigene Abfrage ein.",
    "Please give the query a name.": "Bitte geben Sie der Abfrage einen Namen.",
    "Please give the scenario a name.": "Bitte geben Sie dem Szenario einen Namen.",
    "Please select a query for the Proof Game.": "Bitte w\xE4hlen Sie eine Abfrage f\xFCr das Beweisspiel aus.",
    "Please select a query.": "Bitte w\xE4hlen Sie eine Abfrage aus.",
    "Please wait for the module to load.": "Bitte warten Sie, bis das Modul geladen ist.",
    "Progress": "Fortschritt",
    "Query failed.": "Die Abfrage ist fehlgeschlagen.",
    "Query finished.": "Abfrage beendet.",
    "Query interrupted.": "Abfrage unterbrochen.",
    "Ready": "Bereit",
    "Regenerate": "Neu erzeugen",
    "Remove query": "Abfrage entfernen",
    "Results": "Ergebnisse",
    "Running queries\u2026": "Abfragen werden ausgef\xFChrt\u2026",
    "Scenario copied to clipboard": "Szenario in die Zwischenablage kopiert",
    "Write it in English": "Auf Deutsch schreiben",
    "Write it in English\u2026": "Auf Deutsch schreiben\u2026",
    "the LLM request failed.": "die Anfrage an das LLM ist fehlgeschlagen.",
    "Important reason: ": "Wichtiger Grund: ",
    "repeated sub-explanations": "wiederholte Teilerkl\xE4rungen",
    "assumed": "angenommen",
    "FAIL": "FEHLSCHLAG",
    "STOP": "STOPP",
    "Unindent": "Einr\xFCckung aufheben",
    "Language": "Sprache",
    "Answers": "Antworten",
    "[Empty Scenario]": "[Leeres Szenario]",
    "Bento Box": "Bento-Box",
    "Bento Box\u2026": "Bento-Box\u2026",
    "Render this answer's explanation as nested bento compartments, in a separate window": "Die Erkl\xE4rung dieser Antwort als verschachtelte Bento-F\xE4cher darstellen, in einem eigenen Fenster",
    "Legend": "Legende",
    "Click a box to highlight its source in the editor.": "Klicken Sie auf ein Fach, um seine Quelle im Editor hervorzuheben.",
    "No explanation to display.": "Keine Erkl\xE4rung zum Anzeigen.",
    "QR code": "QR-Code",
    "QR code\u2026": "QR-Code\u2026",
    "Show a QR code that opens this document (with its selected scenario and query)": "Einen QR-Code anzeigen, der dieses Dokument \xF6ffnet (mit dem ausgew\xE4hlten Szenario und der ausgew\xE4hlten Abfrage)",
    "Scan to open this document.": "Scannen Sie den Code, um dieses Dokument zu \xF6ffnen.",
    "The URL is too long for a QR code ({n} characters; the limit is {max}). Shorten the program, or save it as a server example and share its example URL instead.": "Die URL ist zu lang f\xFCr einen QR-Code ({n} Zeichen; die Grenze ist {max}). K\xFCrzen Sie das Programm, oder speichern Sie es als Beispiel auf dem Server und teilen Sie stattdessen die URL des Beispiels.",
    "Unknowns": "Unbekannte",
    "Scenarios": "Szenarien",
    "Queries": "Abfragen",
    "Templates": "Vorlagen",
    "Run": "Ausf\xFChren",
    "Back": "Zur\xFCck",
    "Question": "Frage",
    "Logged in as: ": "Angemeldet als: ",
    "Login": "Anmelden",
    "Logout": "Abmelden",
    "Login Failed": "Anmeldung fehlgeschlagen",
    "Invalid email or password.": "E-Mail-Adresse oder Passwort ung\xFCltig.",
    "Try again": "Erneut versuchen",
    "Edit and Query: ": "Bearbeiten und abfragen: ",
    "[New Document]": "[Neues Dokument]",
    "expand all": "alle ausklappen",
    "collapse all": "alle einklappen",
    "[show all]": "[alle anzeigen]",
    "Just run a program: ": "Nur ein Programm ausf\xFChren: ",
    "[Executive view]": "[Kurzansicht]",
    "A minimalist, mobile-friendly way to pick a program, choose a scenario and question, and see the answer \u2014 no editing.": "Eine schlichte, f\xFCr Mobiltelefone geeignete Art, ein Programm, ein Szenario und eine Frage zu w\xE4hlen und die Antwort zu sehen \u2014 ohne Bearbeitung.",
    "GitHub Repository": "GitHub-Repository",
    "Documentation": "Dokumentation",
    "A Gentle Introduction to Logical English 2": "Eine sanfte Einf\xFChrung in Logical English 2",
    "How to use the LE2 web application": "So verwenden Sie die Webanwendung LE2",
    "Logical English syntax summary": "Zusammenfassung der Syntax von Logical English",
    "Hello! I am your Logical English Assistant. How can I help you today?": "Guten Tag! Ich bin Ihr Logical-English-Assistent. Wie kann ich Ihnen heute helfen?",
    "I have updated the editor content with the changes.": "Ich habe den Inhalt des Editors mit den \xC4nderungen aktualisiert.",
    "Request completed in {n} seconds.": "Anfrage in {n} Sekunden abgeschlossen.",
    "Request interrupted by user after {n} seconds.": "Anfrage nach {n} Sekunden vom Benutzer abgebrochen.",
    "Other languages: ": "Andere Sprachen: ",
    "Logical English (in English)": "Logical English (auf Englisch)",
    "Choose a language: ": "W\xE4hlen Sie eine Sprache: ",
    "Test Suite": "Testsuite",
    "Run All Tests": "Alle Tests ausf\xFChren",
    "Email: ": "E-Mail: ",
    "Password: ": "Passwort: ",
    "The editor manual: opening and saving files, running queries, the scenario and query editors, scenario variations, and reading the explanation trees.": "Das Handbuch des Editors: Dateien \xF6ffnen und speichern, Abfragen ausf\xFChren, der Szenario-Editor und der Abfrage-Editor, Szenariovarianten und das Lesen der Erkl\xE4rungsb\xE4ume.",
    "The language reference: every construct \u2014 templates, rules, operators, aggregates, variables and types, dates, ontology, extensions \u2014 for looking things up as you write.": "Die Sprachreferenz: jedes Konstrukt \u2014 Vorlagen, Regeln, Operatoren, Aggregate, Variablen und Typen, Datumsangaben, Ontologie, Erweiterungen \u2014 zum Nachschlagen beim Schreiben.",
    "Larger important reasons": "Ausf\xFChrlichere wichtige Gr\xFCnde",
    'When on, the important reason for a failed query lists all of the deepest failed conditions ("it is not the case that X, nor that Y, nor that Z"), truncated after the third, instead of just the first.': 'Wenn eingeschaltet, nennt der wichtige Grund einer fehlgeschlagenen Abfrage alle am tiefsten liegenden fehlgeschlagenen Bedingungen ("es ist nicht der Fall, dass X, noch dass Y, noch dass Z"), nach der dritten abgeschnitten, statt nur der ersten.',
    "Always show engine choice": "Auswahl der Engine immer anzeigen",
    "Show engine choice only for non-Prolog": "Auswahl der Engine nur bei Nicht-Prolog anzeigen",
    "{n} occurrence(s); click one to go to it": "{n} Vorkommen; klicken Sie auf eines, um dorthin zu gehen",
    "This is defined in the included resource": "Dies ist in der eingebundenen Ressource definiert",
    "In the included resource": "In der eingebundenen Ressource",
    "line": "Zeile",
    "rule": "Regel",
    "according to": "gem\xE4\xDF",
    "because": "weil",
    "at": "bei",
    "Source": "Quelle",
    "Published at": "Ver\xF6ffentlicht unter",
    "Open original": "Original \xF6ffnen",
    "The program does not say where the text of this document is": "Das Programm sagt nicht, wo der Text dieses Dokuments ist",
    "Loading the document\u2026": "Dokument wird geladen\u2026",
    "The quoted passage was not found in this text.": "Die zitierte Textstelle wurde in diesem Text nicht gefunden.",
    "Show the source": "Quelle anzeigen",
    "Show original text": "Originaltext anzeigen",
    "View Original Text": "Originaltext anzeigen",
    "Show where what is under the cursor comes from: the passage of the document it cites, or of the files the program was converted from, highlighted in the source viewer": "Zeigen, woher das stammt, was unter dem Cursor steht: die Textstelle des Dokuments, das es zitiert, oder der Dateien, aus denen das Programm umgewandelt wurde, hervorgehoben in der Quellenanzeige",
    "Place the cursor in a Logical English program first.": "Setzen Sie den Cursor zuerst in ein Programm in Logical English.",
    "The program could not be loaded, so no passage was looked for; these are its originals.": "Das Programm konnte nicht geladen werden, deshalb wurde keine Textstelle gesucht; dies sind seine Originale.",
    "No passage of the original was located for what is under the cursor: here is the original instead.": "F\xFCr das, was unter dem Cursor steht, wurde keine Textstelle des Originals gefunden: Hier ist stattdessen das Original.",
    "This program keeps no original text: it cites no document whose text or address it gives, and it was not converted from another system's files (there is no sources folder beside it).": "Dieses Programm bewahrt keinen Originaltext auf: Es zitiert kein Dokument, dessen Text oder Adresse es angibt, und es wurde nicht aus den Dateien eines anderen Systems umgewandelt (es gibt keinen Ordner sources daneben).",
    "the passage that states it": "die Textstelle, die ihn angibt",
    'Where the document states this fact: the passage, or "according to \u2026", "as stated in \u2026 at \u2026"': 'Wo das Dokument diesen Fakt angibt: die Textstelle, oder "gem\xE4\xDF \u2026", "wie angegeben in \u2026 bei \u2026"',
    "Cite the passage that states this fact": "Die Textstelle zitieren, die diesen Fakt angibt",
    "Citations": "Zitate",
    "Full explanation": "Vollst\xE4ndige Erkl\xE4rung",
    "Flip\u2026": "Umkehren\u2026",
    "Which minimal change to the scenario would flip the outcome? Asks a flip query about the selected answer (or the query), as a custom query you can edit": "Welche kleinste \xC4nderung am Szenario w\xFCrde das Ergebnis umkehren? Stellt eine Umkehrabfrage zur ausgew\xE4hlten Antwort (oder zur Abfrage), als benutzerdefinierte Abfrage, die Sie bearbeiten k\xF6nnen",
    "Flip the outcome": "Ergebnis umkehren",
    "Flip": "Umkehren",
    "The answers are the smallest sets of scenario facts to add or remove that make it so, each with the proof it then has. The flip runs on the selected scenario, as a custom query you can edit and run again.": "Die Antworten sind die kleinsten Mengen von Fakten des Szenarios, die hinzuzuf\xFCgen oder zu entfernen sind, damit es so ist, jede mit dem Beweis, den sie dann hat. Die Umkehrung l\xE4uft auf dem ausgew\xE4hlten Szenario, als benutzerdefinierte Abfrage, die Sie bearbeiten und erneut ausf\xFChren k\xF6nnen.",
    "From a document": "Aus einem Dokument",
    "Paste or fetch the document text below: each fact will cite the passage that states it.": "F\xFCgen Sie den Text des Dokuments unten ein oder rufen Sie ihn ab: Jeder Fakt zitiert die Textstelle, die ihn angibt.",
    "Document name, e.g. ruling NY N362700": "Name des Dokuments, z. B. ruling NY N362700",
    "Address of its text: a URL, or a file beside the program": "Adresse seines Textes: eine URL oder eine Datei neben dem Programm",
    "Fetch text": "Text abrufen",
    "Provenance": "Herkunft",
    "New tab": "Neuer Tab",
    "The queries and the assistant are about this program": "Die Abfragen und der Assistent beziehen sich auf dieses Programm",
    "You have unsaved changes. Close this tab anyway?": "Sie haben nicht gespeicherte \xC4nderungen. Diesen Tab trotzdem schlie\xDFen?",
    "Could not open the included resource": "Die eingebundene Ressource konnte nicht ge\xF6ffnet werden",
    "Views": "Ansichten",
    "Without a view": "Ohne Ansicht",
    "New case": "Neuer Fall",
    "The case": "Der Fall",
    "Judgments": "Beurteilungen",
    "Other facts": "Andere Fakten",
    "Facts": "Fakten",
    "not stated": "nicht angegeben",
    "not met": "nicht erf\xFCllt",
    "Why not": "Warum nicht",
    "one of": "eines von",
    "The text the model wrote:": "Der Text, den das Modell geschrieben hat:",
    "No \u2014 no answers for this query.": "Nein \u2014 keine Antworten auf diese Abfrage.",
    "given": "gegeben",
    "State it": "Angeben",
    "No answer": "Keine Antwort",
    "assuming": "unter der Annahme",
    "No sections to check.": "Keine Abschnitte zu pr\xFCfen.",
    "passed": "bestanden",
    "failed": "fehlgeschlagen",
    "not reached": "nicht erreicht",
    "No cited steps.": "Keine zitierten Schritte.",
    "yes": "ja",
    "no": "nein",
    "No reasons to show.": "Keine Gr\xFCnde anzuzeigen.",
    "No documents cited.": "Keine Dokumente zitiert.",
    "What would change this?": "Was w\xFCrde dies \xE4ndern?",
    "Searching\u2026": "Suche l\xE4uft\u2026",
    "No change of up to three facts would change it.": "Keine \xC4nderung von bis zu drei Fakten w\xFCrde es \xE4ndern.",
    "change sets": "\xC4nderungsmengen",
    "Answering": "Die Antwort",
    "to": "auf",
    "None.": "Keine.",
    "Answer": "Antwort",
    "fails at": "scheitert bei",
    "Run all cases": "Alle F\xE4lle ausf\xFChren",
    "Stop running cases": "Ausf\xFChrung der F\xE4lle anhalten",
    "Stopping\u2026": "Wird angehalten\u2026",
    "Running case {i} of {n}\u2026": "Fall {i} von {n} wird ausgef\xFChrt\u2026",
    "Stopped after {i} of {n} cases.": "Nach {i} von {n} F\xE4llen angehalten.",
    "{n} cases run.": "{n} F\xE4lle ausgef\xFChrt.",
    "Opening the view\u2026": "Ansicht wird ge\xF6ffnet\u2026",
    "Case": "Fall",
    "Result": "Ergebnis",
    "Expected": "Erwartet",
    "Nothing is missing.": "Es fehlt nichts.",
    "No fact of the case would give a result on its own.": "Kein Fakt des Falls w\xFCrde allein ein Ergebnis liefern.",
    "Yes, state it": "Ja, angeben",
    "Running\u2026": "Wird ausgef\xFChrt\u2026",
    "of at most": "von h\xF6chstens",
    "Yes": "Ja",
    "No": "Nein",
    "Not sure": "Nicht sicher",
    "Why": "Warum",
    "not sure": "nicht sicher",
    "Change an answer": "Eine Antwort \xE4ndern",
    "What is missing": "Was fehlt",
    "Stage": "Stufe",
    "Reasons": "Gr\xFCnde",
    "Compare": "Vergleichen",
    "Documents": "Dokumente",
    "Cases": "F\xE4lle",
    "Draft": "Entwurf",
    "Find the smallest changes": "Die kleinsten \xC4nderungen finden",
    "No text attached to these documents: the program says where each is cited, not where its text is.": "Diesen Dokumenten ist kein Text beigef\xFCgt: Das Programm sagt, wo jedes Dokument zitiert wird, nicht, wo sein Text ist.",
    "Show all": "Alle anzeigen",
    "passage": "Textstelle",
    "passages": "Textstellen",
    "Generate LE view": "LE-Ansicht erzeugen",
    "Draft a view for this program (docs/user/reference/language.md \xA717.10): the section that says how a screen shows it \u2014 its case facts, its result, what is shown beside it": "Eine Ansicht f\xFCr dieses Programm entwerfen (docs/user/reference/language.md \xA717.10): der Abschnitt, der sagt, wie ein Bildschirm das Programm zeigt \u2014 die Fakten des Falls, sein Ergebnis, was daneben gezeigt wird",
    "The program must load without errors before a view can be drafted.": "Das Programm muss ohne Fehler laden, bevor eine Ansicht entworfen werden kann.",
    "I drafted a view at the end of the program:": "Ich habe am Ende des Programms eine Ansicht entworfen:",
    "It lists every fact a case can state as one group, and shows the result of the first query. Edit it: group the facts under titles, head the result by the value that matters, word the questions for an interview. The verifier checks what it names.": "Die Ansicht f\xFChrt jeden Fakt, den ein Fall angeben kann, in einer Gruppe auf und zeigt das Ergebnis der ersten Abfrage. Bearbeiten Sie die Ansicht: Gruppieren Sie die Fakten unter Titeln, stellen Sie dem Ergebnis den Wert voran, auf den es ankommt, formulieren Sie die Fragen f\xFCr ein Interview. Die Programmpr\xFCfung kontrolliert, was die Ansicht nennt.",
    "Open the view": "Ansicht \xF6ffnen",
    "Refine the view section at the end of the program: group its facts under short titles, head the result by the value that matters, and add questions or a draft where they help. Use only the view sentences of docs/user/reference/language.md \xA717.10.": "Verfeinern Sie den Abschnitt der Ansicht am Ende des Programms: Gruppieren Sie seine Fakten unter kurzen Titeln, stellen Sie dem Ergebnis den Wert voran, auf den es ankommt, und f\xFCgen Sie Fragen oder einen Entwurf hinzu, wo sie helfen. Verwenden Sie nur die S\xE4tze f\xFCr Ansichten aus docs/user/reference/language.md \xA717.10.",
    "provided that": "sofern",
    "The result holds provided that it does.": "Das Ergebnis gilt, sofern dies gilt.",
    "Open Executive View": "Kurzansicht \xF6ffnen",
    "Run the program as its users see it, without its text: the executive view, with the program's views, in a new window": "Das Programm so ausf\xFChren, wie seine Benutzer es sehen, ohne seinen Text: die Kurzansicht, mit den Ansichten des Programms, in einem neuen Fenster",
    "The editor's copy of this program is not in this browser: this is the program as saved.": "Die Kopie dieses Programms im Editor ist nicht in diesem Browser: Dies ist das Programm, wie es gespeichert wurde.",
    "Automatic view": "Automatische Ansicht",
    "Drawing the view\u2026": "Ansicht wird erstellt\u2026",
    "No view could be drawn from this program.": "Aus diesem Programm konnte keine Ansicht erstellt werden.",
    "Drawn from the program itself. To change it, the LE Assistant of the editor writes it out: Generate LE view.": "Aus dem Programm selbst erstellt. Um die Ansicht zu \xE4ndern, schreibt der LE-Assistent des Editors sie aus: LE-Ansicht erzeugen.",
    "Could not open": "Fehler beim \xD6ffnen von",
    "no answer from the server": "keine Antwort vom Server",
    "translated from": "\xFCbersetzt aus",
    "fragment(s) could not be translated: they are in the program as TODO comments.": "Fragment(e) konnten nicht \xFCbersetzt werden: Sie stehen als TODO-Kommentare im Programm.",
    "Everything was translated.": "Alles wurde \xFCbersetzt.",
    "What the translator did. The program is open in a new tab; save it with File > Save As.": "Was der \xDCbersetzer getan hat. Das Programm ist in einem neuen Tab ge\xF6ffnet; speichern Sie es mit Datei > Speichern unter.",
    "translated on opening": "beim \xD6ffnen \xFCbersetzt",
    "Open a Logical English file, or a file of another system that the server has a translator for (a Solidity contract, a Miniscript policy, an Oracle Intelligent Advisor project, a Socotra product as a .zip): it is translated on opening, and what could not be translated is kept as TODO comments": "Eine Datei in Logical English \xF6ffnen, oder eine Datei eines anderen Systems, f\xFCr das der Server einen \xDCbersetzer hat (ein Solidity-Vertrag, eine Miniscript-Richtlinie, ein Projekt von Oracle Intelligent Advisor, ein Socotra-Produkt als .zip): Die Datei wird beim \xD6ffnen \xFCbersetzt, und was nicht \xFCbersetzt werden konnte, bleibt als TODO-Kommentare erhalten",
    "One of the program's scenarios as the case, or a new case to fill in": "Eines der Szenarien des Programms als Fall, oder ein neuer Fall zum Ausf\xFCllen",
    "The kinds of fact this group can state": "Die Arten von Fakten, die diese Gruppe angeben kann",
    "Add a fact of the kind chosen": "Einen Fakt der gew\xE4hlten Art hinzuf\xFCgen",
    "A group of facts, as the view names it": "Eine Gruppe von Fakten, wie die Ansicht sie nennt",
    "The case does not state this fact: click to state it": "Der Fall gibt diesen Fakt nicht an: Klicken Sie, um ihn anzugeben",
    "The case meets this section": "Der Fall erf\xFCllt diesen Abschnitt",
    "The case stops here: this section is not met": "Der Fall endet hier: Dieser Abschnitt ist nicht erf\xFCllt",
    "Not reached: an earlier section stopped the case": "Nicht erreicht: Ein fr\xFCherer Abschnitt hat den Fall beendet",
    "Copy to the clipboard": "In die Zwischenablage kopieren",
    "The case says nothing about this": "Der Fall sagt nichts dazu",
    "The case states something else": "Der Fall gibt etwas anderes an",
    "Search for the fewest facts (up to three) to add or remove that would change the result": "Die kleinste Zahl von Fakten (bis zu drei) suchen, deren Hinzuf\xFCgen oder Entfernen das Ergebnis \xE4ndern w\xFCrde",
    "Run every scenario of the program through the view's question and compare with what it expects": "Jedes Szenario des Programms durch die Frage der Ansicht laufen lassen und mit dem vergleichen, was das Szenario erwartet",
    "State this fact in the case": "Diesen Fakt im Fall angeben",
    "State the fact with this value (one the rules read)": "Den Fakt mit diesem Wert angeben (einem, den die Regeln lesen)",
    "State the fact, then fill in its value": "Den Fakt angeben, dann seinen Wert ausf\xFCllen",
    "Re-evaluate": "Neu auswerten",
    "Work out the result again from the facts of the case as they are now": "Das Ergebnis aus den Fakten des Falls, wie sie jetzt sind, erneut ermitteln",
    "automatically": "automatisch",
    "Re-evaluate on every change, without pressing the button": "Bei jeder \xC4nderung neu auswerten, ohne die Schaltfl\xE4che zu dr\xFCcken",
    "The case has changed: the results below are those of the case before the change.": "Der Fall hat sich ge\xE4ndert: Die Ergebnisse unten sind die des Falls vor der \xC4nderung.",
    "Changed by the last evaluation": "Durch die letzte Auswertung ge\xE4ndert",
    "before the change": "vor der \xC4nderung",
    "What the result said before the case was changed": "Was das Ergebnis sagte, bevor der Fall ge\xE4ndert wurde",
    "Evaluating\u2026": "Auswertung l\xE4uft\u2026",
    "Evaluated at": "Ausgewertet um",
    "the case as edited": "der bearbeitete Fall",
    "The facts of the case. Change a value, add or remove a fact, or pick another case; then Re-evaluate": "Die Fakten des Falls. \xC4ndern Sie einen Wert, f\xFCgen Sie einen Fakt hinzu oder entfernen Sie einen, oder w\xE4hlen Sie einen anderen Fall; dann Neu auswerten",
    "The facts the result still depends on: answer them to complete the case": "Die Fakten, von denen das Ergebnis noch abh\xE4ngt: Beantworten Sie sie, um den Fall zu vervollst\xE4ndigen",
    "The answer to the view's question for this case, worked out from the rules and the facts on the left": "Die Antwort auf die Frage der Ansicht f\xFCr diesen Fall, ermittelt aus den Regeln und den Fakten links",
    "The sections of the rules in order: which the case passes, and where it stops": "Die Abschnitte der Regeln der Reihe nach: welche der Fall besteht und wo er endet",
    "Every step of the result that cites a source, in the order of the reasoning; \xA7 opens the passage": "Jeder Schritt des Ergebnisses, der eine Quelle zitiert, in der Reihenfolge der Begr\xFCndung; \xA7 \xF6ffnet die Textstelle",
    "The facts the result rests on; when it fails, the conditions it did not meet and why": "Die Fakten, auf denen das Ergebnis beruht; wenn es fehlschl\xE4gt, die Bedingungen, die es nicht erf\xFCllt hat, und warum",
    "The smallest changes to the facts of the case that would change the result": "Die kleinsten \xC4nderungen an den Fakten des Falls, die das Ergebnis \xE4ndern w\xFCrden",
    "Further answers about this case, one row per answer": "Weitere Antworten zu diesem Fall, eine Zeile pro Antwort",
    "The same question asked of other scenarios of the program": "Dieselbe Frage, anderen Szenarien des Programms gestellt",
    "The documents the result cites, with the cited passages marked": "Die Dokumente, die das Ergebnis zitiert, mit markierten zitierten Textstellen",
    "Every scenario of the program run through the view's question, beside the answer the scenario expects": "Jedes Szenario des Programms, durch die Frage der Ansicht gelaufen, neben der Antwort, die das Szenario erwartet",
    "A text filled in from the result, to copy into a letter or a note": "Ein aus dem Ergebnis ausgef\xFCllter Text, zum Kopieren in einen Brief oder eine Notiz",
    "Run in LPS": "In LPS ausf\xFChren",
    "Legal View": "Rechtliche Ansicht",
    "Legal View of This LPS Program": "Rechtliche Ansicht dieses LPS-Programms",
    "This is an LPS program: it runs in time, one event after another, instead of answering queries.": "Dies ist ein LPS-Programm: Es l\xE4uft in der Zeit ab, ein Ereignis nach dem anderen, statt Abfragen zu beantworten.",
    "Run this LPS program (the target language is: lps) in time with the LPS engine, in a new window: its timeline, state changes and explanations": "Dieses LPS-Programm (die Zielsprache ist: lps) in der Zeit mit der LPS-Engine ausf\xFChren, in einem neuen Fenster: seine Zeitleiste, seine Zustands\xE4nderungen und seine Erkl\xE4rungen",
    "The legal view of this LPS program: who may do what, when, and with which effect \u2014 each action's integrity constraints as one permission rule, each causal law as an effect \u2014 an ordinary Logical English program, opened in a new tab with the program's own calls as queries": "Die rechtliche Ansicht dieses LPS-Programms: wer was tun darf, wann und mit welcher Wirkung \u2014 die Integrit\xE4tseinschr\xE4nkungen jeder Aktion als eine Erlaubnisregel, jedes Kausalgesetz als eine Wirkung \u2014 ein gew\xF6hnliches Programm in Logical English, ge\xF6ffnet in einem neuen Tab mit den eigenen Aufrufen des Programms als Abfragen",
    "The legal view of this LPS program could not be drawn.": "Die rechtliche Ansicht dieses LPS-Programms konnte nicht erstellt werden.",
    "What kind of thing each thing of the case is. They stay in the case as they are.": "Von welcher Art jedes Ding des Falls ist. Diese Angaben bleiben im Fall, wie sie sind.",
    "Also stated": "Ebenfalls angegeben",
    "Some facts of the case cannot be read by the rules as written: the result may be wrong.": "Einige Fakten des Falls k\xF6nnen von den Regeln so, wie sie geschrieben sind, nicht gelesen werden: Das Ergebnis kann falsch sein.",
    "A value is written in a form the rules never read at that place (a number in quotes, a near miss of a value they read). Correct it and Re-evaluate.": "Ein Wert ist in einer Form geschrieben, die die Regeln an dieser Stelle nie lesen (eine Zahl in Anf\xFChrungszeichen, ein Wert, der einem gelesenen Wert fast gleicht). Korrigieren Sie den Wert und w\xE4hlen Sie Neu auswerten.",
    "The view flags the case when": "Die Ansicht markiert den Fall, wenn",
    "The result has more answers than are shown": "Das Ergebnis hat mehr Antworten, als angezeigt werden",
    "Thinking\u2026": "Denkt nach\u2026",
    "Only the questions the result can still depend on are asked": "Es werden nur die Fragen gestellt, von denen das Ergebnis noch abh\xE4ngen kann",
    "The value, as the rules read it": "Der Wert, wie die Regeln ihn lesen",
    "Next": "Weiter",
    "State this value in the case and go on": "Diesen Wert im Fall angeben und fortfahren",
    "Not known": "Nicht bekannt",
    "Leave this fact unstated": "Diesen Fakt nicht angeben",
    "Take back the last answer": "Die letzte Antwort zur\xFCcknehmen",
    "Tests of": "Tests von",
    "Running the tests\u2026": "Tests werden ausgef\xFChrt\u2026",
    "only those that did not pass": "nur die, die nicht bestanden haben",
    "(no answers)": "(keine Antworten)",
    "Hide the tests that passed": "Bestandene Tests ausblenden",
    "errors": "Fehler",
    "tests": "Tests",
    'This program has no tests: a scenario states them with "<query> expects answers [...]".': 'Dieses Programm hat keine Tests: Ein Szenario gibt sie mit "<Abfrage> erwartet Antworten [...]" an.',
    "Got": "Erhalten",
    "Select this scenario and query in the query panel": "Dieses Szenario und diese Abfrage im Abfragebereich ausw\xE4hlen",
    "unknowns": "Unbekannte",
    "Run the Program's Tests\u2026": "Tests des Programms ausf\xFChren\u2026",
    'Run every expectation of the program (the "expects answers" lines of its scenarios) and list each with its outcome: passed, or what was expected and what came instead. A click on a row selects its scenario and query.': 'Jede Erwartung des Programms ausf\xFChren (die Zeilen "erwartet Antworten" seiner Szenarien) und jede mit ihrem Ergebnis auflisten: bestanden, oder was erwartet wurde und was stattdessen kam. Ein Klick auf eine Zeile w\xE4hlt ihr Szenario und ihre Abfrage aus.',
    "A new tab with an empty Logical English program": "Ein neuer Tab mit einem leeren Programm in Logical English",
    "Open a copy of a Logical English program published at a web address; its includes and cited documents resolve relative to that address": "Eine Kopie eines Programms in Logical English \xF6ffnen, das unter einer Webadresse ver\xF6ffentlicht ist; seine Einbindungen und zitierten Dokumente werden relativ zu dieser Adresse aufgel\xF6st",
    "Translate a file of another system into Logical English \u2014 deterministically, no LLM \u2014 and open the result in a new tab: what could not be translated is kept as TODO comments, and the file itself stays beside the program (File > Show the Original)": "Eine Datei eines anderen Systems in Logical English \xFCbersetzen \u2014 deterministisch, ohne LLM \u2014 und das Ergebnis in einem neuen Tab \xF6ffnen: Was nicht \xFCbersetzt werden konnte, bleibt als TODO-Kommentare erhalten, und die Datei selbst bleibt neben dem Programm (Datei > Original anzeigen)",
    "Import from Another System\u2026": "Aus einem anderen System importieren\u2026",
    "Open a copy of one of the example programs this server keeps: your changes do not touch the server's file": "Eine Kopie eines der Beispielprogramme \xF6ffnen, die dieser Server bereith\xE4lt: Ihre \xC4nderungen ber\xFChren die Datei des Servers nicht",
    "Save the active program to the file it was opened from": "Das aktive Programm in der Datei speichern, aus der es ge\xF6ffnet wurde",
    "Save the active program under a new name": "Das aktive Programm unter einem neuen Namen speichern",
    "Show the files this program was converted from (another system's rules, contract or product), kept in the sources folder beside it, in the source viewer": "Die Dateien, aus denen dieses Programm umgewandelt wurde (Regeln, Vertrag oder Produkt eines anderen Systems) und die im Ordner sources daneben liegen, in der Quellenanzeige anzeigen",
    "Show the Original\u2026": "Original anzeigen\u2026",
    "Cut the selection to the clipboard": "Die Auswahl in die Zwischenablage ausschneiden",
    "Copy the selection to the clipboard": "Die Auswahl in die Zwischenablage kopieren",
    "Paste the clipboard at the cursor": "Die Zwischenablage am Cursor einf\xFCgen",
    "Find text in the program (Ctrl/Cmd+F)": "Text im Programm suchen (Ctrl/Cmd+F)",
    "Find text and replace it": "Text suchen und ersetzen",
    "Edit the program's scenarios in a form: each fact from one of the program's templates, one field per placeholder": "Die Szenarien des Programms in einem Formular bearbeiten: jeder Fakt aus einer der Vorlagen des Programms, ein Feld pro Platzhalter",
    "Build or edit the program's queries in a form, from its templates, joined with and / or and negated with not": "Die Abfragen des Programms in einem Formular erstellen oder bearbeiten, aus seinen Vorlagen, verbunden mit und / oder und verneint mit nicht",
    "Fold every rule and section to its first line, to see the outline": "Jede Regel und jeden Abschnitt auf die erste Zeile einklappen, um die Gliederung zu sehen",
    "Unfold everything folded": "Alles Eingeklappte ausklappen",
    "Light text on a dark background": "Heller Text auf dunklem Hintergrund",
    "Dark text on a light background": "Dunkler Text auf hellem Hintergrund",
    "Maximum contrast, for low vision or bright rooms": "Maximaler Kontrast, f\xFCr Sehschw\xE4che oder helle R\xE4ume",
    "Smaller editor text": "Kleinerer Editortext",
    "Medium editor text": "Mittlerer Editortext",
    "Larger editor text": "Gr\xF6\xDFerer Editortext",
    "Number the steps of an explanation hierarchically (1, 1.1, 1.2, \u2026)": "Die Schritte einer Erkl\xE4rung hierarchisch nummerieren (1, 1.1, 1.2, \u2026)",
    "The API keys of the LLM providers, and the models the assistant uses (kept in this browser)": "Die API-Schl\xFCssel der LLM-Anbieter und die Modelle, die der Assistent verwendet (in diesem Browser gespeichert)",
    "How explanations are shown: the prefix of failed steps, per-rule failure detail, repeated explanations, important reasons": "Wie Erkl\xE4rungen angezeigt werden: das Pr\xE4fix fehlgeschlagener Schritte, die Fehlerdetails pro Regel, wiederholte Erkl\xE4rungen, wichtige Gr\xFCnde",
    "Copy this answer's text to the clipboard": "Den Text dieser Antwort in die Zwischenablage kopieren",
    "This step is explained in full elsewhere in the explanation (repeats are hidden): go there": "Dieser Schritt wird an anderer Stelle der Erkl\xE4rung vollst\xE4ndig erkl\xE4rt (Wiederholungen sind ausgeblendet): dorthin gehen",
    "Copy the explanation, as indented text, to the clipboard": "Die Erkl\xE4rung als einger\xFCckten Text in die Zwischenablage kopieren",
    "Copy the explanation as a Mermaid flowchart, to paste into Markdown or a Mermaid editor": "Die Erkl\xE4rung als Mermaid-Flussdiagramm kopieren, zum Einf\xFCgen in Markdown oder einen Mermaid-Editor",
    "Open the explanation at the reason that weighs most for this answer": "Die Erkl\xE4rung bei dem Grund \xF6ffnen, der f\xFCr diese Antwort am meisten wiegt",
    "Walk through the explanation one reason at a time, strongest first: answer Yes or Not yet, and it goes deeper only where needed (a separate window)": "Die Erkl\xE4rung Grund f\xFCr Grund durchgehen, den st\xE4rksten zuerst: Antworten Sie Ja oder Noch nicht, und die Erkl\xE4rung geht nur dort tiefer, wo es n\xF6tig ist (in einem eigenen Fenster)",
    "This server has no translator from another system.": "Dieser Server hat keinen \xDCbersetzer aus einem anderen System.",
    "No original is kept for this program: it was not converted from another system's files (there is no sources folder beside it).": "F\xFCr dieses Programm wird kein Original aufbewahrt: Es wurde nicht aus den Dateien eines anderen Systems umgewandelt (es gibt keinen Ordner sources daneben).",
    "The original files this program was converted from": "Die Originaldateien, aus denen dieses Programm umgewandelt wurde",
    "Open it in the source viewer": "In der Quellenanzeige \xF6ffnen",
    "The legal view is drawn from an LPS program: this document does not declare the target language lps (or does not load).": "Die rechtliche Ansicht wird aus einem LPS-Programm erstellt: Dieses Dokument gibt die Zielsprache lps nicht an (oder l\xE4dt nicht).",
    "Export to Another System\u2026": "In ein anderes System exportieren\u2026",
    "Write this program in another system's format \u2014 deterministically, no LLM \u2014 with an exporter the server has for it (for instance a Bitcoin spending policy as a Miniscript policy): the result is shown to copy or save, with links to a public sandbox where there is one": "Dieses Programm im Format eines anderen Systems schreiben \u2014 deterministisch, ohne LLM \u2014 mit einem Exportprogramm, das der Server daf\xFCr hat (zum Beispiel eine Bitcoin-Ausgaberichtlinie als Miniscript-Richtlinie): Das Ergebnis wird zum Kopieren oder Speichern angezeigt, mit Links zu einer \xF6ffentlichen Testumgebung, wo es eine gibt",
    "Exported as": "Exportiert als",
    "Copy the exported text to the clipboard": "Den exportierten Text in die Zwischenablage kopieren",
    "Save\u2026": "Speichern\u2026",
    "Save the exported text as a file": "Den exportierten Text als Datei speichern",
    "Open in a new tab": "In neuem Tab \xF6ffnen",
    "Could not export": "Export nicht m\xF6glich",
    "No exporter on this server can write this program in another system's format.": "Kein Exportprogramm auf diesem Server kann dieses Programm im Format eines anderen Systems schreiben.",
    "Export this program as": "Dieses Programm exportieren als",
    "Not translated to": "Nicht \xFCbersetzt nach",
    "Go to this line": "Zu dieser Zeile gehen",
    "Feedback": "Feedback",
    "Report a problem or send feedback": "Ein Problem melden oder Feedback senden",
    "Description": "Beschreibung",
    "What happened? What did you expect?": "Was ist passiert? Was haben Sie erwartet?",
    "Email": "E-Mail",
    "Thank you for your feedback!": "Vielen Dank f\xFCr Ihr Feedback!",
    "(required)": "(erforderlich)",
    "reference": "Referenz",
    "warnings guide": "Leitfaden zu den Warnungen",
    "Help: running queries, scenarios and the engines": "Hilfe: Abfragen ausf\xFChren, Szenarien und die Engines",
    "Step over": "Prozedurschritt",
    "Step over (F10) \u2014 advance to the next goal at this level or above, without stopping inside the goals the current one calls.": "Prozedurschritt (F10) \u2014 geht zum n\xE4chsten Ziel auf dieser Ebene oder dar\xFCber weiter, ohne innerhalb der Ziele anzuhalten, die das aktuelle Ziel aufruft.",
    "Breakpoint": "Haltepunkt",
    "The query did not finish within {n} seconds and was stopped: a rule may loop, or the search may be too large.": "Die Abfrage wurde nicht innerhalb von {n} Sekunden fertig und wurde angehalten: Eine Regel l\xE4uft vielleicht in einer Schleife, oder die Suche ist zu gro\xDF.",
    "Search the documentation": "Dokumentation durchsuchen",
    "Search": "Suchen",
    "Search the documentation\u2026": "Dokumentation durchsuchen\u2026",
    "Search the text of every document of this documentation (words that must all occur, or a phrase in quotes); right-click in the program for the documentation about what is under the cursor": "Den Text jedes Dokuments dieser Dokumentation durchsuchen (W\xF6rter, die alle vorkommen m\xFCssen, oder eine Wortfolge in Anf\xFChrungszeichen); klicken Sie im Programm mit der rechten Maustaste, um die Dokumentation zu dem zu sehen, was unter dem Cursor steht",
    "Documentation for this": "Dokumentation dazu",
    "Documentation for \u201C{w}\u201D": "Dokumentation zu \u201E{w}\u201C",
    "Documentation for \u201C{w}\u201D, a keyword": "Dokumentation zu \u201E{w}\u201C (ein Schl\xFCsselwort)",
    "Documentation for \u201C{w}\u201D, {what}": "Dokumentation zu \u201E{w}\u201C ({what})",
    "a TODO comment": "ein TODO-Kommentar",
    "a comment": "ein Kommentar",
    "a string": "eine Zeichenkette",
    "a date": "ein Datum",
    "a number": "eine Zahl",
    "a variable": "eine Variable",
    "a word of a template": "ein Wort einer Vorlage",
    "an operator": "ein Operator",
    "Other systems: importing and exporting": "Andere Systeme: importieren und exportieren",
    "The map of every system Logical English translates from or to, how opening another system's file, Show the Original and exporting work, and the refusals.": "Die \xDCbersicht aller Systeme, aus denen oder in die Logical English \xFCbersetzt, wie das \xD6ffnen der Datei eines anderen Systems, Original anzeigen und das Exportieren funktionieren, und die Ablehnungen.",
    "Other systems: import and export": "Andere Systeme: Import und Export",
    "The map of the integrations with other rule and contract systems, and a document for each.": "Die \xDCbersicht der Integrationen mit anderen Regel- und Vertragssystemen, und ein Dokument f\xFCr jede.",
    "Start here: a hands-on tutorial that builds small programs \u2014 a tea party, a flying dragon, a slice of British nationality law, a tea shop \u2014 teaching how to write, query, test and debug LE in the editor, then citations, views and a second engine.": "Beginnen Sie hier: eine praktische Einf\xFChrung, die kleine Programme aufbaut \u2014 eine Teegesellschaft, einen fliegenden Drachen, einen Ausschnitt des britischen Staatsangeh\xF6rigkeitsrechts, einen Teeladen \u2014 und zeigt, wie Sie LE im Editor schreiben, abfragen, testen und Fehler darin suchen, danach Zitate, Ansichten und eine zweite Engine.",
    "A hands-on tutorial: write, query, test and debug small LE programs.": "Eine praktische Einf\xFChrung: kleine LE-Programme schreiben, abfragen, testen und Fehler darin suchen.",
    "MENU LANGUAGE": "SPRACHE DER MEN\xDCS",
    "The language of the menus, buttons and messages. The language of a program is set by the program's own first sentence, not here.": "Die Sprache der Men\xFCs, Schaltfl\xE4chen und Meldungen. Die Sprache eines Programms legt der erste Satz des Programms selbst fest, nicht diese Einstellung.",
    "Show the menus, buttons and messages in this language (the page reloads)": "Men\xFCs, Schaltfl\xE4chen und Meldungen in dieser Sprache anzeigen (die Seite wird neu geladen)",
    "Copy the web address of this folder": "Webadresse dieses Ordners kopieren",
    "(guide)": "(Anleitung)",
    "Logical English in other languages": "Logical English in anderen Sprachen",
    "Writing programs in Portuguese, Spanish, French, Italian or German, and choosing the language of the menus.": "Programme auf Portugiesisch, Spanisch, Franz\xF6sisch, Italienisch oder Deutsch schreiben und die Sprache der Men\xFCs w\xE4hlen.",
    "About this folder": "\xDCber diesen Ordner",
    "Copy the web address of this README": "Webadresse dieser README kopieren",
    "Sign in with Google": "Mit Google anmelden",
    "Sign in with GitHub": "Mit GitHub anmelden",
    "Or, with an account we created for you:": "Oder mit einem Konto, das wir f\xFCr Sie angelegt haben:",
    "Anybody may sign in with Google or GitHub. A licence is attached to the email address of the account.": "Jede Person kann sich mit Google oder GitHub anmelden. Eine Lizenz ist an die E-Mail-Adresse des Kontos gebunden.",
    "Signing in is not available on this server.": "Auf diesem Server ist keine Anmeldung m\xF6glich.",
    "Search the examples": "Beispiele durchsuchen",
    "search \u2014 a few words, or a phrase in quotes": "Suche \u2014 einige W\xF6rter oder eine Wortfolge in Anf\xFChrungszeichen",
    "in names": "in den Namen",
    "in templates": "in den Vorlagen",
    "in the text": "im Text",
    "everywhere": "\xFCberall",
    "No example matches the search.": "Kein Beispiel passt zur Suche.",
    "Where to search: the names of the programs, their templates (the declaration sections), the whole text, or all three": "Wo gesucht wird: in den Namen der Programme, in ihren Vorlagen (den Abschnitten mit den Deklarationen), im ganzen Text oder in allen dreien",
    "Open": "\xD6ffnen",
    "Type a few words to search the examples.": "Geben Sie einige W\xF6rter ein, um die Beispiele zu durchsuchen.",
    "The search failed.": "Die Suche ist fehlgeschlagen.",
    "Waiting for the editor...": "Warten auf den Editor...",
    "No editor answered. Open the Source Graph from the editor: Misc > View Source Graph.": "Kein Editor hat geantwortet. \xD6ffnen Sie den Quellgraphen aus dem Editor: Sonstiges > Quellgraph anzeigen.",
    "Loading the program...": "Programm wird geladen...",
    "The server no longer has the program loaded. Loading it again...": "Der Server hat das Programm nicht mehr geladen. Das Programm wird erneut geladen...",
    "The server could not build the graph: ": "Der Server konnte den Graphen nicht aufbauen: ",
    "unexpected reply": "unerwartete Antwort",
    "The program has nothing to show: no templates, rules, facts, scenarios or queries.": "Das Programm hat nichts zu zeigen: keine Vorlagen, Regeln, Fakten, Szenarien oder Abfragen.",
    "Could not reach the server to build the graph.": "Der Server war nicht erreichbar, um den Graphen aufzubauen.",
    "The program could not be loaded: ": "Das Programm konnte nicht geladen werden: ",
    "LE Contract Assistant": "LE Contract Assistant",
    "The LE Contract Assistant needs the LE Contract Assistant licence.": "Der LE Contract Assistant ben\xF6tigt die Lizenz LE Contract Assistant.",
    "It writes the first draft of a Logical English program from a contract, its schedules and its cases.": "Er schreibt den ersten Entwurf eines Programms in Logical English aus einem Vertrag, seinen Anlagen und seinen F\xE4llen.",
    "Sign in with an account that holds the licence": "Melden Sie sich mit einem Konto an, das die Lizenz besitzt",
    "Write to support@logicalcontracts.com to ask for one.": "Schreiben Sie an support@logicalcontracts.com, um eine Lizenz anzufragen.",
    "The LE Contract Assistant is not installed on this server.": "Der LE Contract Assistant ist auf diesem Server nicht installiert.",
    "It is a licensed product of Logical Contracts (the LE Contract Assistant licence).": "Er ist ein lizenziertes Produkt von Logical Contracts (die Lizenz LE Contract Assistant).",
    "Smart editing": "Intelligente Bearbeitung",
    "While you type a rule, a scenario or a query, offer the rest of the sentence from the program's templates (Tab moves between its places), and the section headings at the margin. Off: the editor offers only the words already in the document.": "W\xE4hrend Sie eine Regel, ein Szenario oder eine Abfrage schreiben, schl\xE4gt der Editor den Rest des Satzes aus den Vorlagen des Programms vor (Tab springt von einer Stelle zur n\xE4chsten) und am Rand die \xDCberschriften der Abschnitte. Aus: Der Editor schl\xE4gt nur die W\xF6rter vor, die schon im Dokument stehen.",
    "The question this view answers: the program has several, and says nothing of which matters most": "Die Frage, die diese Ansicht beantwortet: Das Programm hat mehrere Fragen und sagt nicht, welche am wichtigsten ist",
    "case {i} of {n}": "Fall {i} von {n}",
    "covered by scenario {s}": "abgedeckt durch das Szenario {s}",
    "no scenario covers this case": "kein Szenario deckt diesen Fall ab",
    "Add as scenario": "Als Szenario hinzuf\xFCgen",
    "Add to the program a scenario that meets this case": "Dem Programm ein Szenario hinzuf\xFCgen, das diesen Fall erf\xFCllt",
    "These are the answers found before the query was interrupted. There may be more.": "Dies sind die Antworten, die gefunden wurden, bevor die Abfrage unterbrochen wurde. Es kann weitere geben.",
    "These are the answers found within {n} seconds, when the query was stopped. There may be more.": "Dies sind die Antworten, die innerhalb von {n} Sekunden gefunden wurden, als die Abfrage angehalten wurde. Es kann weitere geben.",
    "Keep going": "Weitermachen",
    "Run the query again, with {n} seconds to find the answers.": "Die Abfrage erneut ausf\xFChren, mit {n} Sekunden, um die Antworten zu finden.",
    'This program is large. To answer in time, the explanations leave out why each condition of the form "it is not the case that ..." holds.': "Dieses Programm ist gro\xDF. Um rechtzeitig zu antworten, lassen die Erkl\xE4rungen aus, warum jede Bedingung der Form \u201Ees ist nicht der Fall, dass ...\u201C gilt.",
    "Show the Ledger\u2026": "Migrationsprotokoll anzeigen\u2026",
    "Show the ledger of a program translated from another system: for each element of the source, whether it was translated with its meaning unchanged, with a change of meaning (and why), or not at all": "Das Migrationsprotokoll eines Programms anzeigen, das aus einem anderen System \xFCbersetzt wurde: f\xFCr jedes Element der Quelle, ob es mit unver\xE4nderter Bedeutung, mit ge\xE4nderter Bedeutung (und warum) oder gar nicht \xFCbersetzt wurde",
    "Show the Ledger": "Migrationsprotokoll anzeigen",
    "This program has no ledger: it was not translated from another system, or the translation was made more than a day ago and was not saved with its ledger.": "Dieses Programm hat kein Migrationsprotokoll: Es wurde nicht aus einem anderen System \xFCbersetzt, oder die \xDCbersetzung wurde vor mehr als einem Tag gemacht und nicht mit ihrem Migrationsprotokoll gespeichert.",
    "Save the Ledger": "Migrationsprotokoll speichern",
    "Save the ledger as a file on your computer, beside the program": "Das Migrationsprotokoll als Datei auf Ihrem Computer speichern, neben dem Programm",
    "Open the ledger": "Migrationsprotokoll \xF6ffnen",
    "The ledger says, for each element of the source, whether it was translated with its meaning unchanged, with a change of meaning (and why), or not at all. File > Show the Ledger opens it later.": "Das Migrationsprotokoll sagt f\xFCr jedes Element der Quelle, ob es mit unver\xE4nderter Bedeutung, mit ge\xE4nderter Bedeutung (und warum) oder gar nicht \xFCbersetzt wurde. Datei > Migrationsprotokoll anzeigen \xF6ffnet es sp\xE4ter.",
    "The server has a key: enter yours to use it instead": "Der Server hat einen Schl\xFCssel: Geben Sie Ihren eigenen ein, um ihn stattdessen zu verwenden",
    "The server's key serves only these models:": "Der Schl\xFCssel des Servers dient nur diesen Modellen:",
    "Without a key of your own, the server's key is used, within the server's limits. With your own key, there is no limit.": "Ohne eigenen Schl\xFCssel wird der Schl\xFCssel des Servers verwendet, innerhalb der Grenzen des Servers. Mit Ihrem eigenen Schl\xFCssel gibt es keine Grenze.",
    "This server has no language-model keys of its own.": "Dieser Server hat keine eigenen Schl\xFCssel f\xFCr Sprachmodelle.",
    "To use the assistants, enter a key of your own below.": "Um die Assistenten zu verwenden, geben Sie unten einen eigenen Schl\xFCssel ein.",
    "The server has used all the money it may spend on language models for now.": "Der Server hat das ganze Geld ausgegeben, das er vorerst f\xFCr Sprachmodelle ausgeben darf.",
    "Without a key of your own, the assistants can use the server's keys with these models:": "Ohne eigenen Schl\xFCssel k\xF6nnen die Assistenten die Schl\xFCssel des Servers mit diesen Modellen verwenden:",
    "Without a key of your own, the assistants can use the server's keys with all the models of these providers:": "Ohne eigenen Schl\xFCssel k\xF6nnen die Assistenten die Schl\xFCssel des Servers mit allen Modellen dieser Anbieter verwenden:",
    "The server's keys have limits.": "Die Schl\xFCssel des Servers haben Grenzen.",
    "With a key of your own, you can use every model of its provider, without limits.": "Mit einem eigenen Schl\xFCssel k\xF6nnen Sie jedes Modell seines Anbieters ohne Grenzen verwenden.",
    "your key": "Ihr Schl\xFCssel",
    "the server's key": "der Schl\xFCssel des Servers",
    "needs your key": "braucht Ihren Schl\xFCssel",
    "This model needs a key of your own for its provider.": "Dieses Modell braucht einen eigenen Schl\xFCssel f\xFCr seinen Anbieter.",
    "Enter your key to continue": "Geben Sie Ihren Schl\xFCssel ein, um fortzufahren",
    "The server's key cannot be used now: enter yours to continue.": "Der Schl\xFCssel des Servers kann jetzt nicht verwendet werden: Geben Sie Ihren ein, um fortzufahren.",
    "Enter a key of your own in Misc \u25B8 API Keys & Assistant Settings.": "Geben Sie einen eigenen Schl\xFCssel ein unter Sonstiges \u25B8 API-Schl\xFCssel und Einstellungen des Assistenten.",
    "The assistant checked a changed version of the program, but did not save it.": "Der Assistent hat eine ge\xE4nderte Fassung des Programms gepr\xFCft, sie aber nicht gespeichert.",
    "Put that version in the editor": "Diese Fassung in den Editor \xFCbernehmen",
    "Find Cases": "F\xE4lle suchen",
    "Find cases": "F\xE4lle suchen",
    "Which cases make it the case that\u2026": "Welche F\xE4lle bewirken, dass\u2026",
    "Is there a case in which\u2026": "Gibt es einen Fall, in dem\u2026",
    "Search every case the program allows, not only its scenarios: the cases in which a sentence holds, or one case that breaks a property (language reference \xA717.11)": "Alle F\xE4lle durchsuchen, die das Programm zul\xE4sst, nicht nur seine Szenarien: die F\xE4lle, in denen ein Satz gilt, oder einen Fall, der eine Eigenschaft verletzt (Sprachreferenz \xA717.11)",
    "List every case in which a sentence holds: what a scenario would have to say, and not say, for it to hold, with the scenarios of the program that meet each case": "Alle F\xE4lle auflisten, in denen ein Satz gilt: was ein Szenario sagen m\xFCsste und nicht sagen d\xFCrfte, damit der Satz gilt, mit den Szenarien des Programms, die jeden Fall erf\xFCllen",
    "Look for one case in which a sentence holds, for example a case that breaks a property of the program. The answer is the case, or the statement that there is no such case": "Einen Fall suchen, in dem ein Satz gilt, zum Beispiel einen Fall, der eine Eigenschaft des Programms verletzt. Die Antwort ist der Fall oder die Aussage, dass es keinen solchen Fall gibt",
    'Write the sentence as a condition of a rule, for example "a person gets rent support". Each answer is one case in which the sentence holds: what a scenario must say, and must not say. The answer also names the scenarios of the program that meet the case.': "Schreiben Sie den Satz als Bedingung einer Regel, zum Beispiel \u201Eeine Person erh\xE4lt einen Mietzuschuss\u201C. Jede Antwort ist ein Fall, in dem der Satz gilt: was ein Szenario sagen muss und nicht sagen darf. Die Antwort nennt auch die Szenarien des Programms, die den Fall erf\xFCllen.",
    'Write the sentence as a condition of a rule, for example "a person is eligible and the person is excluded". To check a property, write what breaks the property. The answer is a case in which the sentence holds, or the statement that there is no such case.': "Schreiben Sie den Satz als Bedingung einer Regel, zum Beispiel \u201Ea person is eligible and the person is excluded\u201C. Um eine Eigenschaft zu pr\xFCfen, schreiben Sie, was die Eigenschaft verletzt. Die Antwort ist ein Fall, in dem der Satz gilt, oder die Aussage, dass es keinen solchen Fall gibt.",
    "The search runs as a custom query that you can change and run again.": "Die Suche l\xE4uft als benutzerdefinierte Abfrage, die Sie \xE4ndern und erneut ausf\xFChren k\xF6nnen.",
    "Save as a Readable Document\u2026": "Als lesbares Dokument speichern\u2026",
    "Save as a Readable Document": "Als lesbares Dokument speichern",
    "Make a document of this program for a person to read without the editor \u2014 every statement exactly as written, each sentence linked to where it is defined, with contents and an index of the templates \u2014 and open or save it as a web page, a PDF, a Word document or Markdown. The comments are left out unless you include them": "Aus diesem Programm ein Dokument machen, das eine Person ohne den Editor lesen kann \u2014 jede Aussage genau wie geschrieben, jeder Satz verkn\xFCpft mit der Stelle, an der er definiert ist, mit Inhaltsverzeichnis und einem Verzeichnis der Vorlagen \u2014 und es als Webseite, PDF, Word-Dokument oder Markdown \xF6ffnen oder speichern. Die Kommentare werden weggelassen, wenn Sie sie nicht einschlie\xDFen",
    "A document of the program for a person to read without the editor: every statement exactly as written, with contents, links from each sentence to where it is defined, and an index of the templates.": "Ein Dokument des Programms, das eine Person ohne den Editor lesen kann: jede Aussage genau wie geschrieben, mit Inhaltsverzeichnis, Verkn\xFCpfungen von jedem Satz zu der Stelle, an der er definiert ist, und einem Verzeichnis der Vorlagen.",
    "Web page (HTML)": "Webseite (HTML)",
    "PDF (printed from the browser)": "PDF (aus dem Browser gedruckt)",
    "Word (.docx)": "Word (.docx)",
    "Markdown": "Markdown",
    "Format": "Format",
    "Style": "Stil",
    "Comments": "Kommentare",
    "Plain": "Schlicht",
    "Compact": "Kompakt",
    "Legal": "Juristisch",
    "Colourful": "Farbig",
    "Editor colours": "Farben des Editors",
    "How the web page looks when it opens. The page has a menu to change the style.": "Wie die Webseite aussieht, wenn sie sich \xF6ffnet. Die Seite hat ein Men\xFC, um den Stil zu \xE4ndern.",
    "Include the comments of the program": "Die Kommentare des Programms einschlie\xDFen",
    "The comments are the author's notes and can be private, so they are left out unless you include them. A comment that starts with Copyright, Licence or Disclaimer is a notice: it is always kept, at the start of the document.": "Die Kommentare sind die Notizen des Autors und k\xF6nnen privat sein. Deshalb werden sie weggelassen, wenn Sie sie nicht einschlie\xDFen. Ein Kommentar, der mit Copyright, Lizenz oder Haftungsausschluss beginnt, ist ein Hinweis: Er bleibt immer erhalten, am Anfang des Dokuments.",
    "Open the document in a new tab of the browser": "Das Dokument in einem neuen Tab des Browsers \xF6ffnen",
    "Save the document as a file on your computer": "Das Dokument als Datei auf Ihrem Computer speichern",
    "Making the document\u2026": "Dokument wird erstellt\u2026",
    'The document opens in a new tab with the print dialog: choose "Save as PDF" there.': "Das Dokument \xF6ffnet sich in einem neuen Tab mit dem Druckdialog: W\xE4hlen Sie dort \u201EAls PDF speichern\u201C.",
    "Untitled program": "Programm ohne Titel",
    "Knowledge base": "Wissensbasis",
    "Included resources": "Eingebundene Ressourcen",
    "Services": "Dienste",
    "Kinds of things": "Arten von Dingen",
    "Fluents": "Fluenten",
    "Events": "Ereignisse",
    "Actions": "Aktionen",
    "Constants": "Konstanten",
    "Functions": "Funktionen",
    "Decision table": "Entscheidungstabelle",
    "View": "Ansicht",
    "Cells of a service": "Zellen eines Dienstes",
    "Section": "Abschnitt",
    "A program in Logical English": "Ein Programm in Logischem Deutsch",
    "A program in Logical English for LPS (Logic Production System)": "Ein Programm in Logischem Deutsch f\xFCr LPS (Logic Production System)",
    "Contents": "Inhalt",
    "Notices": "Hinweise",
    "Index of templates": "Verzeichnis der Vorlagen",
    "Each template of the program, with the number of the statement that declares it, the statements that define it, and the statements that use it.": "Jede Vorlage des Programms, mit der Nummer der Aussage, die sie deklariert, den Aussagen, die sie definieren, und den Aussagen, die sie verwenden.",
    "declared in": "deklariert in",
    "defined in": "definiert in",
    "also defined in": "auch definiert in",
    "used in": "verwendet in",
    "not defined by a rule": "nicht durch eine Regel definiert",
    "The comments of the program are not shown.": "Die Kommentare des Programms werden nicht gezeigt.",
    "The comments of the program are shown in grey.": "Die Kommentare des Programms werden in Grau gezeigt.",
    "Print or save as PDF": "Drucken oder als PDF speichern",
    "How to read this document": "Wie dieses Dokument zu lesen ist",
    "This document is the program, word for word. Each numbered statement is one statement of the program.": "Dieses Dokument ist das Programm, Wort f\xFCr Wort. Jede nummerierte Aussage ist eine Aussage des Programms.",
    "Words of Logical English itself, such as if, and, or": "W\xF6rter der Sprache selbst, wie wenn, und, oder",
    "The words of a template: select them to go to where the sentence is defined": "Die W\xF6rter einer Vorlage: W\xE4hlen Sie sie aus, um zu der Stelle zu gehen, an der der Satz definiert ist",
    "The words of a template where a rule or a fact defines it": "Die W\xF6rter einer Vorlage an der Stelle, an der eine Regel oder ein Fakt sie definiert",
    "A variable: it stands for any thing of its kind": "Eine Variable: Sie steht f\xFCr ein beliebiges Ding ihrer Art",
    "A value: one fixed thing, number or text": "Ein Wert: ein festes Ding, eine feste Zahl oder ein fester Text",
    "A place of a template, which a sentence fills": "Eine Stelle einer Vorlage, die ein Satz f\xFCllt",
    "Template": "Vorlage",
    "Fluent": "Fluent",
    "Event": "Ereignis",
    "Action": "Aktion",
    "Constant": "Konstante",
    "Function": "Funktion",
    "Rule": "Regel",
    "Fact": "Fakt",
    "Causal law": "Kausalgesetz",
    "Reactive rule": "Reaktive Regel",
    "Constraint": "Integrit\xE4tsbedingung",
    "Initial state": "Anfangszustand",
    "Goal": "Ziel",
    "Setting": "Einstellung",
    "Expected answers": "Erwartete Antworten",
    "Fact of the scenario": "Fakt des Szenarios",
    "Included resource": "Eingebundene Ressource",
    "Service": "Dienst",
    "Sentence of a view": "Satz einer Ansicht",
    "Kind of thing": "Art von Ding",
    "Statement": "Aussage",
    "Comment": "Kommentar",
    "Made from {name} on {date}.": "Erstellt aus {name} am {date}.",
    "The server did not answer, so the document was not made. Try again.": "Der Server hat nicht geantwortet, deshalb wurde das Dokument nicht erstellt. Versuchen Sie es erneut.",
    "Copy link": "Link kopieren",
    "The link opens the document only for people who are signed in to this server; anybody else is asked to sign in first.": "Der Link \xF6ffnet das Dokument nur f\xFCr Personen, die an diesem Server angemeldet sind; alle anderen m\xFCssen sich zuerst anmelden.",
    "It shows the program as the server keeps it, without your unsaved changes.": "Er zeigt das Programm so, wie der Server es aufbewahrt, ohne Ihre nicht gespeicherten \xC4nderungen.",
    "Link copied.": "Link kopiert.",
    "This version of the editor runs in the browser and has no server, so a document has no address to share.": "Diese Version des Editors l\xE4uft im Browser und hat keinen Server, deshalb hat ein Dokument keine Adresse zum Teilen.",
    "Only a program that the server keeps has a link: open the program from the server's examples.": "Nur ein Programm, das der Server aufbewahrt, hat einen Link: \xD6ffnen Sie das Programm aus den Beispielen des Servers.",
    "Copy the address of this document, to send to somebody. It opens only for people who are signed in to this server.": "Die Adresse dieses Dokuments kopieren, um sie jemandem zu senden. Das Dokument \xF6ffnet sich nur f\xFCr Personen, die an diesem Server angemeldet sind.",
    "The server did not answer. Check the connection and try again.": "Der Server hat nicht geantwortet. Pr\xFCfen Sie die Verbindung und versuchen Sie es erneut.",
    "1 fact in the program": "1 Fakt im Programm",
    "All the scenarios": "Alle Szenarien",
    "As a hierarchy: each box is below or after the boxes that use it": "Als Hierarchie: Jedes K\xE4stchen steht unter oder nach den K\xE4stchen, die es verwenden",
    "As a network: boxes that are connected come near each other": "Als Netz: Verbundene K\xE4stchen r\xFCcken nahe zueinander",
    'Below each condition, show in how many scenarios the condition is true (for example, "held in 2 of 5").': "Unter jeder Bedingung zeigen, in wie vielen Szenarien die Bedingung wahr ist (zum Beispiel \u201Ewahr in 2 von 5\u201C).",
    "Building the tree and running the scenarios...": "Der Baum wird aufgebaut und die Szenarien werden ausgef\xFChrt...",
    "CALCULATION OR COMPARISON": "BERECHNUNG ODER VERGLEICH",
    "CONDITION": "BEDINGUNG",
    "Click: show it in the editor. Double-click: fold or unfold.": "Klick: im Editor zeigen. Doppelklick: einklappen oder ausklappen.",
    "Click: show which conditions are true in this scenario. Double-click: show the scenario in the editor.": "Klick: zeigen, welche Bedingungen in diesem Szenario wahr sind. Doppelklick: das Szenario im Editor zeigen.",
    "Copy a link that opens the graph on this box": "Einen Link kopieren, der den Graphen bei diesem K\xE4stchen \xF6ffnet",
    "Copy the text of this box to the clipboard": "Den Text dieses K\xE4stchens in die Zwischenablage kopieren",
    "Could not reach the server to build the tree.": "Der Server war nicht erreichbar, um den Baum aufzubauen.",
    "Depends-on": "H\xE4ngt ab von",
    "Depth": "Tiefe",
    "Double-click: fold or unfold.": "Doppelklick: einklappen oder ausklappen.",
    "Error": "Fehler",
    "FACTS": "FAKTEN",
    "Fail": "Nicht bestanden",
    "From left to right": "Von links nach rechts",
    "From top to bottom": "Von oben nach unten",
    "GIVEN BY THE SCENARIOS": "VON DEN SZENARIEN GEGEBEN",
    "GROUP OF CONDITIONS": "GRUPPE VON BEDINGUNGEN",
    "Get the graph again from the program in the editor, after you change the program": "Den Graphen erneut aus dem Programm im Editor holen, nachdem Sie das Programm ge\xE4ndert haben",
    "Get the tree again from the program in the editor, after you change the program": "Den Baum erneut aus dem Programm im Editor holen, nachdem Sie das Programm ge\xE4ndert haben",
    "Held counts": "Z\xE4hlungen",
    "How many levels of conditions to show around the query. More levels show more detail, but the tree gets larger.": "Wie viele Ebenen von Bedingungen um die Abfrage gezeigt werden. Mehr Ebenen zeigen mehr Einzelheiten, aber der Baum wird gr\xF6\xDFer.",
    "How the boxes are put on the page": "Wie die K\xE4stchen auf der Seite angeordnet werden",
    "In layers: each box is after the boxes that it uses": "In Schichten: Jedes K\xE4stchen steht nach den K\xE4stchen, die es verwendet",
    "In rows and columns": "In Zeilen und Spalten",
    "Is-a": "Ist-ein",
    "Logical English Graph View": "Graphansicht von Logical English",
    "Logical English Knowledge Graph": "Wissensgraph von Logical English",
    "Logical English Radial Tree": "Radialbaum von Logical English",
    "Move the graph to the centre of the window, at the same zoom": "Den Graphen in die Mitte des Fensters verschieben, mit demselben Zoom",
    "NO": "NEIN",
    "NOT": "NICHT",
    "AND": "UND",
    "OR": "ODER",
    "FOR ALL": "F\xDCR ALLE",
    "Negates": "Verneint",
    "No editor answered. Open the Radial Tree from the editor: select a query, then Misc > Radial Tree.": "Kein Editor hat geantwortet. \xD6ffnen Sie den Radialbaum aus dem Editor: W\xE4hlen Sie eine Abfrage aus, dann Sonstiges > Radialbaum.",
    "No query. Open the Radial Tree from the editor: select a query, then Misc > Radial Tree.": "Keine Abfrage. \xD6ffnen Sie den Radialbaum aus dem Editor: W\xE4hlen Sie eine Abfrage aus, dann Sonstiges > Radialbaum.",
    "No scenario expects answers for this query.": "Kein Szenario erwartet Antworten f\xFCr diese Abfrage.",
    "On a circle": "Auf einem Kreis",
    "Pass": "Bestanden",
    "Passed when the answers are the expected answers": "Bestanden, wenn die Antworten die erwarteten Antworten sind",
    "Put the graph again as a tree that starts at this box": "Den Graphen erneut als Baum anordnen, der bei diesem K\xE4stchen beginnt",
    "QUERY": "ABFRAGE",
    "RULE": "REGEL",
    "Radial Tree": "Radialbaum",
    "Rules": "Regeln",
    "Select a query in the Query panel first. The Radial Tree shows one query of the program.": "W\xE4hlen Sie zuerst eine Abfrage im Bereich Abfragen aus. Der Radialbaum zeigt eine Abfrage des Programms.",
    "Show the conditions that come from facts: the facts of the program and the facts that the scenarios give.": "Die Bedingungen zeigen, die aus Fakten kommen: die Fakten des Programms und die Fakten, die die Szenarien geben.",
    "Show the facts of one scenario only, or of all the scenarios (None). The facts show when Facts and Scenarios are both selected below.": "Die Fakten nur eines Szenarios oder aller Szenarien (Keine) zeigen. Die Fakten erscheinen, wenn unten Fakten und Szenarien beide ausgew\xE4hlt sind.",
    "Show the facts: the sentences without conditions, in the knowledge base and (with Scenarios) in the scenarios": "Die Fakten zeigen: die S\xE4tze ohne Bedingungen, in der Wissensbasis und (mit Szenarien) in den Szenarien",
    'Show the lines from a rule to each template that it uses with "it is not the case that"': "Die Linien von einer Regel zu jeder Vorlage zeigen, die die Regel mit \u201Ees ist nicht der Fall, dass\u201C verwendet",
    "Show the lines from a rule to the rules and facts that it depends on": "Die Linien von einer Regel zu den Regeln und Fakten zeigen, von denen die Regel abh\xE4ngt",
    "Show the lines from a rule, a fact or a query to each template that it uses": "Die Linien von einer Regel, einem Fakt oder einer Abfrage zu jeder Vorlage zeigen, die sie verwenden",
    "Show the lines from a type to the type that it is a kind of": "Die Linien von einem Typ zu dem Typ zeigen, von dem er eine Art ist",
    "Show the panel with the scenarios and their test results for this query. Click a scenario in the panel to show which conditions are true in it.": "Den Bereich mit den Szenarien und ihren Testergebnissen f\xFCr diese Abfrage zeigen. Klicken Sie im Bereich auf ein Szenario, um zu zeigen, welche Bedingungen darin wahr sind.",
    "Show the queries: the questions that the program declares": "Die Abfragen zeigen: die Fragen, die das Programm deklariert",
    'Show the rules: the sentences with "if" that conclude something from conditions': "Die Regeln zeigen: die S\xE4tze mit \u201Ewenn\u201C, die aus Bedingungen etwas schlie\xDFen",
    "Show the scenarios: the sets of facts that describe one case each": "Die Szenarien zeigen: die Mengen von Fakten, die je einen Fall beschreiben",
    'Show the templates: the sentence patterns that the program declares, for example "*a person* is happy"': "Die Vorlagen zeigen: die Satzmuster, die das Programm deklariert, zum Beispiel \u201E*eine Person* ist gl\xFCcklich\u201C",
    "Show the types: the kinds of thing in the templates (for example, a person), and which type is a kind of which": "Die Typen zeigen: die Arten von Dingen in den Vorlagen (zum Beispiel eine Person), und welcher Typ eine Art von welchem ist",
    "Tests": "Tests",
    "The answers that the query gets in the scenario": "Die Antworten, die die Abfrage im Szenario erh\xE4lt",
    'The answers that the scenario expects (its "expects answers" line)': "Die Antworten, die das Szenario erwartet (seine Zeile \u201Eerwartet die Antworten\u201C)",
    "The direction of the layers, for the ELK and Dagre layouts": "Die Richtung der Schichten, f\xFCr die Anordnungen ELK und Dagre",
    "The kinds of box that show in the graph": "Die Arten von K\xE4stchen, die im Graphen erscheinen",
    "The kinds of line that show in the graph": "Die Arten von Linien, die im Graphen erscheinen",
    "The program has no query with this name: ": "Das Programm hat keine Abfrage mit diesem Namen: ",
    "The program has no scenarios.": "Das Programm hat keine Szenarien.",
    "The scenario: the facts of one case": "Das Szenario: die Fakten eines Falls",
    'The selection is not a query. Select a query of the program (a "query ... is:" statement), then try again.': "Die Auswahl ist keine Abfrage. W\xE4hlen Sie eine Abfrage des Programms aus (eine Aussage \u201EAbfrage ... ist:\u201C) und versuchen Sie es dann erneut.",
    "The server could not build the tree: ": "Der Server konnte den Baum nicht aufbauen: ",
    "The time limit stopped some checks: some counts are incomplete.": "Die Zeitgrenze hat einige Pr\xFCfungen angehalten: Einige Z\xE4hlungen sind unvollst\xE4ndig.",
    "The tree is too large: some conditions are not unfolded.": "Der Baum ist zu gro\xDF: Einige Bedingungen sind nicht ausgeklappt.",
    "Type words to find the boxes that contain them. The other boxes become pale.": "Geben Sie W\xF6rter ein, um die K\xE4stchen zu finden, die sie enthalten. Die anderen K\xE4stchen werden blass.",
    "Types": "Typen",
    "Unknown": "Unbekannt",
    "Uses": "Verwendet",
    "YES": "JA",
    "Zoom and move the graph so that all of it shows in the window": "Den Graphen so vergr\xF6\xDFern oder verkleinern und verschieben, dass er ganz im Fenster erscheint",
    "Zoom and move the tree so that all of it shows in the window": "Den Baum so vergr\xF6\xDFern oder verkleinern und verschieben, dass er ganz im Fenster erscheint",
    "Zoom in": "Vergr\xF6\xDFern",
    "Zoom out": "Verkleinern",
    "calculation or comparison": "Berechnung oder Vergleich",
    "facts in the program": "Fakten im Programm",
    "folded: double-click to unfold": "eingeklappt: Doppelklick zum Ausklappen",
    "given by the scenarios": "von den Szenarien gegeben",
    "held in": "wahr in",
    "more conditions: double-click, or increase the depth": "weitere Bedingungen: Doppelklick, oder erh\xF6hen Sie die Tiefe",
    "no rule or fact gives it": "keine Regel und kein Fakt ergibt sie",
    "none": "keine",
    "not checked (time limit)": "nicht gepr\xFCft (Zeitgrenze)",
    "of": "von",
    "recursive: see above": "rekursiv: siehe oben",
    "scenarios. Click a scenario to show which conditions are true in it; click it again to show the counts.": "Szenarien. Klicken Sie auf ein Szenario, um zu zeigen, welche Bedingungen darin wahr sind; klicken Sie erneut darauf, um die Z\xE4hlungen zu zeigen.",
    "tests passed for this query.": "Tests f\xFCr diese Abfrage bestanden.",
    "unknown": "unbekannt",
    "Show the query that is selected in the Query panel as a radial tree, in a new browser tab: the query at the centre, then the rules that can conclude it and their conditions, with the test results of the scenarios": "Die Abfrage, die im Bereich Abfragen ausgew\xE4hlt ist, als Radialbaum in einem neuen Tab des Browsers zeigen: die Abfrage in der Mitte, dann die Regeln, die sie schlie\xDFen k\xF6nnen, und deren Bedingungen, mit den Testergebnissen der Szenarien",
    "decision table": "Entscheidungstabelle",
    "DECISION TABLE": "ENTSCHEIDUNGSTABELLE",
    "not run (time limit)": "nicht ausgef\xFChrt (Zeitgrenze)",
    "Write anyway, with residues": "Trotzdem schreiben, mit Resten",
    "Write anyway writes the parts that can be translated. Each part that cannot be translated, and each part that uses one, is added at the end as a comment, with its line and the reason.": "Trotzdem schreiben schreibt die Teile, die \xFCbersetzt werden k\xF6nnen. Jeder Teil, der nicht \xFCbersetzt werden kann, und jeder Teil, der einen solchen Teil verwendet, wird am Ende als Kommentar angef\xFCgt, mit seiner Zeile und dem Grund.",
    "The facts to insert (untick a fact to leave it out):": "Die einzuf\xFCgenden Fakten (entfernen Sie das H\xE4kchen bei einem Fakt, um ihn wegzulassen):",
    "From the text": "Aus dem Text",
    "Questions for you (the background rules disagree):": "Fragen an Sie (die Hintergrundregeln widersprechen sich):",
    "Left out, because the text states otherwise:": "Weggelassen, weil der Text etwas anderes sagt:",
    "Noted, and no background rule used it:": "Notiert, und keine Hintergrundregel hat es verwendet:",
    "What the reader noted:": "Was der Leser notiert hat:",
    "Applying the facts background\u2026": "Faktenhintergrund wird angewendet\u2026",
    "Facts added by the facts background": "Fakten, die der Faktenhintergrund hinzugef\xFCgt hat",
    "Apply the facts background": "Faktenhintergrund anwenden",
    "Run the rules of the facts background on these facts, and add the facts that follow": "Die Regeln des Faktenhintergrunds auf diese Fakten anwenden und die Fakten hinzuf\xFCgen, die daraus folgen",
    "Insert": "Einf\xFCgen",
    "Stopped: the goal is about to be proved.": "Angehalten: Das Ziel wird gleich bewiesen.",
    "Stopped: the goal is proved.": "Angehalten: Das Ziel ist bewiesen.",
    "Stopped: the goal cannot be proved.": "Angehalten: Das Ziel kann nicht bewiesen werden.",
    "Stopped: an error happened in the goal.": "Angehalten: Im Ziel ist ein Fehler aufgetreten.",
    "Stopped at a breakpoint.": "An einem Haltepunkt angehalten.",
    "Stopped.": "Angehalten.",
    "Translating {file}: this takes about {time}. You can cancel it.": "\xDCbersetzung von {file}: dauert etwa {time}. Sie k\xF6nnen sie abbrechen.",
    "Translating {file} takes longer than expected. You can cancel it.": "Die \xDCbersetzung von {file} dauert l\xE4nger als erwartet. Sie k\xF6nnen sie abbrechen.",
    "Time so far:": "Bisherige Zeit:",
    "{n} seconds": "{n} Sekunden",
    "{n} minutes": "{n} Minuten",
    "The translation was cancelled.": "Die \xDCbersetzung wurde abgebrochen."
  }
};
var languages = [
  {
    "code": "en",
    "autonym": "Logical English",
    "opener": "the target language is",
    "decimalSep": ".",
    "thousandsSep": ",",
    "listSep": ",",
    "status": "core"
  },
  {
    "code": "pt",
    "autonym": "Portugu\xEAs L\xF3gico",
    "opener": "a linguagem alvo \xE9",
    "decimalSep": ",",
    "thousandsSep": ".",
    "listSep": ",",
    "status": "pilot"
  },
  {
    "code": "es",
    "autonym": "Espa\xF1ol L\xF3gico",
    "opener": "el lenguaje objetivo es",
    "decimalSep": ",",
    "thousandsSep": ".",
    "listSep": ",",
    "status": "draft"
  },
  {
    "code": "fr",
    "autonym": "Fran\xE7ais Logique",
    "opener": "la langue cible est",
    "decimalSep": ",",
    "thousandsSep": ".",
    "listSep": ",",
    "status": "pilot"
  },
  {
    "code": "it",
    "autonym": "Italiano Logico",
    "opener": "il linguaggio obiettivo \xE8",
    "decimalSep": ",",
    "thousandsSep": ".",
    "listSep": ",",
    "status": "draft"
  },
  {
    "code": "de",
    "autonym": "Logisches Deutsch",
    "opener": "die Zielsprache ist",
    "decimalSep": ",",
    "thousandsSep": ".",
    "listSep": ",",
    "status": "draft"
  }
];
function keywordPhrases(lang, key) {
  const table = keywords[lang] ?? keywords["en"];
  const syns = table[key] ?? keywords["en"]?.[key] ?? [];
  return syns.map((words3) => words3.join(" "));
}

// src/i18n.ts
var STORAGE_KEY = "le-ui-lang";
var COOKIE = "le_ui_lang";
function isLanguage(code) {
  return !!code && languages.some((x) => x.code === code);
}
function browserUiLang() {
  let prefs = [];
  try {
    prefs = navigator.languages?.length ? navigator.languages : [navigator.language];
  } catch (e) {
  }
  for (const p of prefs) {
    const code = (p || "").toLowerCase().split("-")[0];
    if (isLanguage(code))
      return code;
  }
  return "en";
}
function setUiLang(code) {
  if (!isLanguage(code))
    return;
  try {
    localStorage.setItem(STORAGE_KEY, code);
  } catch (e) {
  }
  try {
    document.cookie = `${COOKIE}=${code};path=/;max-age=31536000;SameSite=Lax`;
  } catch (e) {
  }
}
var cachedLang = null;
function uiLang() {
  if (cachedLang)
    return cachedLang;
  let stored = null;
  try {
    stored = localStorage.getItem(STORAGE_KEY);
  } catch (e) {
  }
  if (isLanguage(stored)) {
    cachedLang = stored;
  } else {
    cachedLang = browserUiLang();
    setUiLang(cachedLang);
  }
  return cachedLang;
}
function uiLanguageName(code) {
  try {
    const n = new Intl.DisplayNames([code], { type: "language" }).of(code);
    if (n && n !== code)
      return n.charAt(0).toLocaleUpperCase(code) + n.slice(1);
  } catch (e) {
  }
  return code;
}
function languageList() {
  return languages;
}
function t(key) {
  const lang = uiLang();
  if (lang === "en")
    return key;
  const cat = uiCatalog[lang];
  return cat && cat[key] || key;
}
function detectProgramLanguage(text) {
  const lines = text.split("\n");
  let firstStatement = "";
  let inBlockComment = false;
  for (const line of lines) {
    let s = line.trim();
    if (inBlockComment) {
      const end = s.indexOf("*/");
      if (end === -1)
        continue;
      s = s.slice(end + 2).trim();
      inBlockComment = false;
    }
    if (s.startsWith("/*")) {
      const end = s.indexOf("*/");
      if (end === -1) {
        inBlockComment = true;
        continue;
      }
      s = s.slice(end + 2).trim();
    }
    if (!s || s.startsWith("%"))
      continue;
    firstStatement = s;
    break;
  }
  const norm = firstStatement.toLowerCase().replace(/\s+/g, " ");
  for (const info of languages) {
    if (info.opener && norm.startsWith(info.opener.toLowerCase()))
      return info.code;
  }
  return "en";
}
function detectTargetLanguage(text) {
  const lines = text.split("\n");
  let firstStatement = "";
  let inBlockComment = false;
  for (const line of lines) {
    let s = line.trim();
    if (inBlockComment) {
      const end = s.indexOf("*/");
      if (end === -1)
        continue;
      s = s.slice(end + 2).trim();
      inBlockComment = false;
    }
    if (s.startsWith("/*")) {
      const end = s.indexOf("*/");
      if (end === -1) {
        inBlockComment = true;
        continue;
      }
      s = s.slice(end + 2).trim();
    }
    if (!s || s.startsWith("%"))
      continue;
    firstStatement = s;
    break;
  }
  const norm = firstStatement.toLowerCase().replace(/\s+/g, " ");
  for (const info of languages) {
    if (info.opener && norm.startsWith(info.opener.toLowerCase())) {
      const m = firstStatement.match(/:\s*(\w+)/);
      return m ? m[1].toLowerCase() : "prolog";
    }
  }
  return "prolog";
}
function targetLanguageStatement(lang) {
  const code = lang ?? uiLang();
  const info = languages.find((x) => x.code === code) ?? languages.find((x) => x.code === "en");
  return `${info ? info.opener : "the target language is"}: prolog.`;
}
function kwPhrases(lang, key) {
  return keywordPhrases(lang, key);
}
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
function translateFirstTextNode(el) {
  for (const node of Array.from(el.childNodes)) {
    if (node.nodeType === Node.TEXT_NODE) {
      const raw = node.textContent ?? "";
      const trimmed = raw.trim();
      if (trimmed) {
        const tr = t(trimmed);
        if (tr !== trimmed)
          node.textContent = raw.replace(trimmed, tr);
        return;
      }
    }
  }
}
function applyI18nDom(root = document) {
  if (uiLang() === "en")
    return;
  root.querySelectorAll(AUTO_SELECTOR).forEach((el) => translateFirstTextNode(el));
  root.querySelectorAll("[title]").forEach((el) => {
    const v = el.getAttribute("title");
    if (v) {
      const tr = t(v.trim());
      if (tr !== v.trim())
        el.setAttribute("title", tr);
    }
  });
  root.querySelectorAll("[placeholder]").forEach((el) => {
    const v = el.getAttribute("placeholder");
    if (v) {
      const tr = t(v.trim());
      if (tr !== v.trim())
        el.setAttribute("placeholder", tr);
    }
  });
}
function installLeApiLang() {
  if (uiLang() === "en")
    return;
  const origFetch = window.fetch.bind(window);
  window.fetch = (input, init) => {
    try {
      const url = typeof input === "string" ? input : input.url ?? String(input);
      if (/^\/(leapi|query|verify|list_examples|example_details)\b/.test(url) && !/[?&]lang=/.test(url)) {
        const sep = url.includes("?") ? "&" : "?";
        const newUrl = `${url}${sep}lang=${encodeURIComponent(uiLang())}`;
        if (typeof input === "string")
          return origFetch(newUrl, init);
        return origFetch(new Request(newUrl, input), init);
      }
    } catch (e) {
    }
    return origFetch(input, init);
  };
}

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
function phraseRe(words3) {
  return words3.map(esc).join("[ \\t]+");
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
function words2(table, keys) {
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
  const andOr = words2(T, ["and", "or"]);
  const articles = words2(T, ["article", "each", "wh_var"]);
  const qualifiers = words2(T, ["qualifier"]);
  const copulas = words2(T, ["copula", "ignorable", "meta_marker", "that"]);
  const preps = words2(T, ["connective_heuristic", "of"]);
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

// src/share-url.ts
var PARAM = "lzp";
async function streamBytes(input, transform) {
  const stream = new Blob([input]).stream().pipeThrough(transform);
  return new Uint8Array(await new Response(stream).arrayBuffer());
}
function toBase64Url(bytes) {
  let bin = "";
  bytes.forEach((b) => {
    bin += String.fromCharCode(b);
  });
  return btoa(bin).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}
function fromBase64Url(b64url) {
  const b64 = b64url.replace(/-/g, "+").replace(/_/g, "/");
  const bin = atob(b64);
  return Uint8Array.from(bin, (c) => c.charCodeAt(0));
}
async function compressToParam(text) {
  const bytes = await streamBytes(
    new TextEncoder().encode(text),
    new CompressionStream("deflate-raw")
  );
  return toBase64Url(bytes);
}
async function decompressFromParam(value) {
  const bytes = await streamBytes(
    fromBase64Url(value),
    new DecompressionStream("deflate-raw")
  );
  return new TextDecoder().decode(bytes);
}
function fragmentParam() {
  const hash = window.location.hash;
  if (!hash)
    return null;
  return new URLSearchParams(hash.slice(1)).get(PARAM);
}
async function buildShareUrl(programText) {
  const url = new URL(window.location.href);
  url.searchParams.delete("line");
  if (url.searchParams.get("example")) {
    url.searchParams.delete("text");
    url.hash = "";
    return url.toString();
  }
  url.searchParams.delete("text");
  url.hash = `${PARAM}=${await compressToParam(programText)}`;
  return url.toString();
}

// node_modules/qrcode-generator/dist/qrcode.mjs
var qrcode = function(typeNumber, errorCorrectionLevel) {
  const PAD0 = 236;
  const PAD1 = 17;
  let _typeNumber = typeNumber;
  const _errorCorrectionLevel = QRErrorCorrectionLevel[errorCorrectionLevel];
  let _modules = null;
  let _moduleCount = 0;
  let _dataCache = null;
  const _dataList = [];
  const _this = {};
  const makeImpl = function(test, maskPattern) {
    _moduleCount = _typeNumber * 4 + 17;
    _modules = function(moduleCount) {
      const modules = new Array(moduleCount);
      for (let row = 0; row < moduleCount; row += 1) {
        modules[row] = new Array(moduleCount);
        for (let col = 0; col < moduleCount; col += 1) {
          modules[row][col] = null;
        }
      }
      return modules;
    }(_moduleCount);
    setupPositionProbePattern(0, 0);
    setupPositionProbePattern(_moduleCount - 7, 0);
    setupPositionProbePattern(0, _moduleCount - 7);
    setupPositionAdjustPattern();
    setupTimingPattern();
    setupTypeInfo(test, maskPattern);
    if (_typeNumber >= 7) {
      setupTypeNumber(test);
    }
    if (_dataCache == null) {
      _dataCache = createData(_typeNumber, _errorCorrectionLevel, _dataList);
    }
    mapData(_dataCache, maskPattern);
  };
  const setupPositionProbePattern = function(row, col) {
    for (let r = -1; r <= 7; r += 1) {
      if (row + r <= -1 || _moduleCount <= row + r)
        continue;
      for (let c = -1; c <= 7; c += 1) {
        if (col + c <= -1 || _moduleCount <= col + c)
          continue;
        if (0 <= r && r <= 6 && (c == 0 || c == 6) || 0 <= c && c <= 6 && (r == 0 || r == 6) || 2 <= r && r <= 4 && 2 <= c && c <= 4) {
          _modules[row + r][col + c] = true;
        } else {
          _modules[row + r][col + c] = false;
        }
      }
    }
  };
  const getBestMaskPattern = function() {
    let minLostPoint = 0;
    let pattern = 0;
    for (let i = 0; i < 8; i += 1) {
      makeImpl(true, i);
      const lostPoint = QRUtil.getLostPoint(_this);
      if (i == 0 || minLostPoint > lostPoint) {
        minLostPoint = lostPoint;
        pattern = i;
      }
    }
    return pattern;
  };
  const setupTimingPattern = function() {
    for (let r = 8; r < _moduleCount - 8; r += 1) {
      if (_modules[r][6] != null) {
        continue;
      }
      _modules[r][6] = r % 2 == 0;
    }
    for (let c = 8; c < _moduleCount - 8; c += 1) {
      if (_modules[6][c] != null) {
        continue;
      }
      _modules[6][c] = c % 2 == 0;
    }
  };
  const setupPositionAdjustPattern = function() {
    const pos = QRUtil.getPatternPosition(_typeNumber);
    for (let i = 0; i < pos.length; i += 1) {
      for (let j = 0; j < pos.length; j += 1) {
        const row = pos[i];
        const col = pos[j];
        if (_modules[row][col] != null) {
          continue;
        }
        for (let r = -2; r <= 2; r += 1) {
          for (let c = -2; c <= 2; c += 1) {
            if (r == -2 || r == 2 || c == -2 || c == 2 || r == 0 && c == 0) {
              _modules[row + r][col + c] = true;
            } else {
              _modules[row + r][col + c] = false;
            }
          }
        }
      }
    }
  };
  const setupTypeNumber = function(test) {
    const bits = QRUtil.getBCHTypeNumber(_typeNumber);
    for (let i = 0; i < 18; i += 1) {
      const mod = !test && (bits >> i & 1) == 1;
      _modules[Math.floor(i / 3)][i % 3 + _moduleCount - 8 - 3] = mod;
    }
    for (let i = 0; i < 18; i += 1) {
      const mod = !test && (bits >> i & 1) == 1;
      _modules[i % 3 + _moduleCount - 8 - 3][Math.floor(i / 3)] = mod;
    }
  };
  const setupTypeInfo = function(test, maskPattern) {
    const data = _errorCorrectionLevel << 3 | maskPattern;
    const bits = QRUtil.getBCHTypeInfo(data);
    for (let i = 0; i < 15; i += 1) {
      const mod = !test && (bits >> i & 1) == 1;
      if (i < 6) {
        _modules[i][8] = mod;
      } else if (i < 8) {
        _modules[i + 1][8] = mod;
      } else {
        _modules[_moduleCount - 15 + i][8] = mod;
      }
    }
    for (let i = 0; i < 15; i += 1) {
      const mod = !test && (bits >> i & 1) == 1;
      if (i < 8) {
        _modules[8][_moduleCount - i - 1] = mod;
      } else if (i < 9) {
        _modules[8][15 - i - 1 + 1] = mod;
      } else {
        _modules[8][15 - i - 1] = mod;
      }
    }
    _modules[_moduleCount - 8][8] = !test;
  };
  const mapData = function(data, maskPattern) {
    let inc = -1;
    let row = _moduleCount - 1;
    let bitIndex = 7;
    let byteIndex = 0;
    const maskFunc = QRUtil.getMaskFunction(maskPattern);
    for (let col = _moduleCount - 1; col > 0; col -= 2) {
      if (col == 6)
        col -= 1;
      while (true) {
        for (let c = 0; c < 2; c += 1) {
          if (_modules[row][col - c] == null) {
            let dark = false;
            if (byteIndex < data.length) {
              dark = (data[byteIndex] >>> bitIndex & 1) == 1;
            }
            const mask = maskFunc(row, col - c);
            if (mask) {
              dark = !dark;
            }
            _modules[row][col - c] = dark;
            bitIndex -= 1;
            if (bitIndex == -1) {
              byteIndex += 1;
              bitIndex = 7;
            }
          }
        }
        row += inc;
        if (row < 0 || _moduleCount <= row) {
          row -= inc;
          inc = -inc;
          break;
        }
      }
    }
  };
  const createBytes = function(buffer, rsBlocks) {
    let offset = 0;
    let maxDcCount = 0;
    let maxEcCount = 0;
    const dcdata = new Array(rsBlocks.length);
    const ecdata = new Array(rsBlocks.length);
    for (let r = 0; r < rsBlocks.length; r += 1) {
      const dcCount = rsBlocks[r].dataCount;
      const ecCount = rsBlocks[r].totalCount - dcCount;
      maxDcCount = Math.max(maxDcCount, dcCount);
      maxEcCount = Math.max(maxEcCount, ecCount);
      dcdata[r] = new Array(dcCount);
      for (let i = 0; i < dcdata[r].length; i += 1) {
        dcdata[r][i] = 255 & buffer.getBuffer()[i + offset];
      }
      offset += dcCount;
      const rsPoly = QRUtil.getErrorCorrectPolynomial(ecCount);
      const rawPoly = qrPolynomial(dcdata[r], rsPoly.getLength() - 1);
      const modPoly = rawPoly.mod(rsPoly);
      ecdata[r] = new Array(rsPoly.getLength() - 1);
      for (let i = 0; i < ecdata[r].length; i += 1) {
        const modIndex = i + modPoly.getLength() - ecdata[r].length;
        ecdata[r][i] = modIndex >= 0 ? modPoly.getAt(modIndex) : 0;
      }
    }
    let totalCodeCount = 0;
    for (let i = 0; i < rsBlocks.length; i += 1) {
      totalCodeCount += rsBlocks[i].totalCount;
    }
    const data = new Array(totalCodeCount);
    let index = 0;
    for (let i = 0; i < maxDcCount; i += 1) {
      for (let r = 0; r < rsBlocks.length; r += 1) {
        if (i < dcdata[r].length) {
          data[index] = dcdata[r][i];
          index += 1;
        }
      }
    }
    for (let i = 0; i < maxEcCount; i += 1) {
      for (let r = 0; r < rsBlocks.length; r += 1) {
        if (i < ecdata[r].length) {
          data[index] = ecdata[r][i];
          index += 1;
        }
      }
    }
    return data;
  };
  const createData = function(typeNumber2, errorCorrectionLevel2, dataList) {
    const rsBlocks = QRRSBlock.getRSBlocks(typeNumber2, errorCorrectionLevel2);
    const buffer = qrBitBuffer();
    for (let i = 0; i < dataList.length; i += 1) {
      const data = dataList[i];
      buffer.put(data.getMode(), 4);
      buffer.put(data.getLength(), QRUtil.getLengthInBits(data.getMode(), typeNumber2));
      data.write(buffer);
    }
    let totalDataCount = 0;
    for (let i = 0; i < rsBlocks.length; i += 1) {
      totalDataCount += rsBlocks[i].dataCount;
    }
    if (buffer.getLengthInBits() > totalDataCount * 8) {
      throw "code length overflow. (" + buffer.getLengthInBits() + ">" + totalDataCount * 8 + ")";
    }
    if (buffer.getLengthInBits() + 4 <= totalDataCount * 8) {
      buffer.put(0, 4);
    }
    while (buffer.getLengthInBits() % 8 != 0) {
      buffer.putBit(false);
    }
    while (true) {
      if (buffer.getLengthInBits() >= totalDataCount * 8) {
        break;
      }
      buffer.put(PAD0, 8);
      if (buffer.getLengthInBits() >= totalDataCount * 8) {
        break;
      }
      buffer.put(PAD1, 8);
    }
    return createBytes(buffer, rsBlocks);
  };
  _this.addData = function(data, mode) {
    mode = mode || "Byte";
    let newData = null;
    switch (mode) {
      case "Numeric":
        newData = qrNumber(data);
        break;
      case "Alphanumeric":
        newData = qrAlphaNum(data);
        break;
      case "Byte":
        newData = qr8BitByte(data);
        break;
      case "Kanji":
        newData = qrKanji(data);
        break;
      default:
        throw "mode:" + mode;
    }
    _dataList.push(newData);
    _dataCache = null;
  };
  _this.isDark = function(row, col) {
    if (row < 0 || _moduleCount <= row || col < 0 || _moduleCount <= col) {
      throw row + "," + col;
    }
    return _modules[row][col];
  };
  _this.getModuleCount = function() {
    return _moduleCount;
  };
  _this.make = function() {
    if (_typeNumber < 1) {
      let typeNumber2 = 1;
      for (; typeNumber2 < 40; typeNumber2++) {
        const rsBlocks = QRRSBlock.getRSBlocks(typeNumber2, _errorCorrectionLevel);
        const buffer = qrBitBuffer();
        for (let i = 0; i < _dataList.length; i++) {
          const data = _dataList[i];
          buffer.put(data.getMode(), 4);
          buffer.put(data.getLength(), QRUtil.getLengthInBits(data.getMode(), typeNumber2));
          data.write(buffer);
        }
        let totalDataCount = 0;
        for (let i = 0; i < rsBlocks.length; i++) {
          totalDataCount += rsBlocks[i].dataCount;
        }
        if (buffer.getLengthInBits() <= totalDataCount * 8) {
          break;
        }
      }
      _typeNumber = typeNumber2;
    }
    makeImpl(false, getBestMaskPattern());
  };
  _this.createTableTag = function(cellSize, margin) {
    cellSize = cellSize || 2;
    margin = typeof margin == "undefined" ? cellSize * 4 : margin;
    let qrHtml = "";
    qrHtml += '<table style="';
    qrHtml += " border-width: 0px; border-style: none;";
    qrHtml += " border-collapse: collapse;";
    qrHtml += " padding: 0px; margin: " + margin + "px;";
    qrHtml += '">';
    qrHtml += "<tbody>";
    for (let r = 0; r < _this.getModuleCount(); r += 1) {
      qrHtml += "<tr>";
      for (let c = 0; c < _this.getModuleCount(); c += 1) {
        qrHtml += '<td style="';
        qrHtml += " border-width: 0px; border-style: none;";
        qrHtml += " border-collapse: collapse;";
        qrHtml += " padding: 0px; margin: 0px;";
        qrHtml += " width: " + cellSize + "px;";
        qrHtml += " height: " + cellSize + "px;";
        qrHtml += " background-color: ";
        qrHtml += _this.isDark(r, c) ? "#000000" : "#ffffff";
        qrHtml += ";";
        qrHtml += '"/>';
      }
      qrHtml += "</tr>";
    }
    qrHtml += "</tbody>";
    qrHtml += "</table>";
    return qrHtml;
  };
  _this.createSvgTag = function(cellSize, margin, alt2, title) {
    let opts = {};
    if (typeof arguments[0] == "object") {
      opts = arguments[0];
      cellSize = opts.cellSize;
      margin = opts.margin;
      alt2 = opts.alt;
      title = opts.title;
    }
    cellSize = cellSize || 2;
    margin = typeof margin == "undefined" ? cellSize * 4 : margin;
    alt2 = typeof alt2 === "string" ? { text: alt2 } : alt2 || {};
    alt2.text = alt2.text || null;
    alt2.id = alt2.text ? alt2.id || "qrcode-description" : null;
    title = typeof title === "string" ? { text: title } : title || {};
    title.text = title.text || null;
    title.id = title.text ? title.id || "qrcode-title" : null;
    const size = _this.getModuleCount() * cellSize + margin * 2;
    let c, mc, r, mr, qrSvg = "", rect;
    rect = "l" + cellSize + ",0 0," + cellSize + " -" + cellSize + ",0 0,-" + cellSize + "z ";
    qrSvg += '<svg version="1.1" xmlns="http://www.w3.org/2000/svg"';
    qrSvg += !opts.scalable ? ' width="' + size + 'px" height="' + size + 'px"' : "";
    qrSvg += ' viewBox="0 0 ' + size + " " + size + '" ';
    qrSvg += ' preserveAspectRatio="xMinYMin meet"';
    qrSvg += title.text || alt2.text ? ' role="img" aria-labelledby="' + escapeXml([title.id, alt2.id].join(" ").trim()) + '"' : "";
    qrSvg += ">";
    qrSvg += title.text ? '<title id="' + escapeXml(title.id) + '">' + escapeXml(title.text) + "</title>" : "";
    qrSvg += alt2.text ? '<description id="' + escapeXml(alt2.id) + '">' + escapeXml(alt2.text) + "</description>" : "";
    qrSvg += '<rect width="100%" height="100%" fill="white" cx="0" cy="0"/>';
    qrSvg += '<path d="';
    for (r = 0; r < _this.getModuleCount(); r += 1) {
      mr = r * cellSize + margin;
      for (c = 0; c < _this.getModuleCount(); c += 1) {
        if (_this.isDark(r, c)) {
          mc = c * cellSize + margin;
          qrSvg += "M" + mc + "," + mr + rect;
        }
      }
    }
    qrSvg += '" stroke="transparent" fill="black"/>';
    qrSvg += "</svg>";
    return qrSvg;
  };
  _this.createDataURL = function(cellSize, margin) {
    cellSize = cellSize || 2;
    margin = typeof margin == "undefined" ? cellSize * 4 : margin;
    const size = _this.getModuleCount() * cellSize + margin * 2;
    const min = margin;
    const max = size - margin;
    return createDataURL(size, size, function(x, y) {
      if (min <= x && x < max && min <= y && y < max) {
        const c = Math.floor((x - min) / cellSize);
        const r = Math.floor((y - min) / cellSize);
        return _this.isDark(r, c) ? 0 : 1;
      } else {
        return 1;
      }
    });
  };
  _this.createImgTag = function(cellSize, margin, alt2) {
    cellSize = cellSize || 2;
    margin = typeof margin == "undefined" ? cellSize * 4 : margin;
    const size = _this.getModuleCount() * cellSize + margin * 2;
    let img = "";
    img += "<img";
    img += ' src="';
    img += _this.createDataURL(cellSize, margin);
    img += '"';
    img += ' width="';
    img += size;
    img += '"';
    img += ' height="';
    img += size;
    img += '"';
    if (alt2) {
      img += ' alt="';
      img += escapeXml(alt2);
      img += '"';
    }
    img += "/>";
    return img;
  };
  const escapeXml = function(s) {
    let escaped = "";
    for (let i = 0; i < s.length; i += 1) {
      const c = s.charAt(i);
      switch (c) {
        case "<":
          escaped += "&lt;";
          break;
        case ">":
          escaped += "&gt;";
          break;
        case "&":
          escaped += "&amp;";
          break;
        case '"':
          escaped += "&quot;";
          break;
        default:
          escaped += c;
          break;
      }
    }
    return escaped;
  };
  const _createHalfASCII = function(margin) {
    const cellSize = 1;
    margin = typeof margin == "undefined" ? cellSize * 2 : margin;
    const size = _this.getModuleCount() * cellSize + margin * 2;
    const min = margin;
    const max = size - margin;
    let y, x, r1, r2, p;
    const blocks = {
      "\u2588\u2588": "\u2588",
      "\u2588 ": "\u2580",
      " \u2588": "\u2584",
      "  ": " "
    };
    const blocksLastLineNoMargin = {
      "\u2588\u2588": "\u2580",
      "\u2588 ": "\u2580",
      " \u2588": " ",
      "  ": " "
    };
    let ascii = "";
    for (y = 0; y < size; y += 2) {
      r1 = Math.floor((y - min) / cellSize);
      r2 = Math.floor((y + 1 - min) / cellSize);
      for (x = 0; x < size; x += 1) {
        p = "\u2588";
        if (min <= x && x < max && min <= y && y < max && _this.isDark(r1, Math.floor((x - min) / cellSize))) {
          p = " ";
        }
        if (min <= x && x < max && min <= y + 1 && y + 1 < max && _this.isDark(r2, Math.floor((x - min) / cellSize))) {
          p += " ";
        } else {
          p += "\u2588";
        }
        ascii += margin < 1 && y + 1 >= max ? blocksLastLineNoMargin[p] : blocks[p];
      }
      ascii += "\n";
    }
    if (size % 2 && margin > 0) {
      return ascii.substring(0, ascii.length - size - 1) + Array(size + 1).join("\u2580");
    }
    return ascii.substring(0, ascii.length - 1);
  };
  _this.createASCII = function(cellSize, margin) {
    cellSize = cellSize || 1;
    if (cellSize < 2) {
      return _createHalfASCII(margin);
    }
    cellSize -= 1;
    margin = typeof margin == "undefined" ? cellSize * 2 : margin;
    const size = _this.getModuleCount() * cellSize + margin * 2;
    const min = margin;
    const max = size - margin;
    let y, x, r, p;
    const white = Array(cellSize + 1).join("\u2588\u2588");
    const black = Array(cellSize + 1).join("  ");
    let ascii = "";
    let line = "";
    for (y = 0; y < size; y += 1) {
      r = Math.floor((y - min) / cellSize);
      line = "";
      for (x = 0; x < size; x += 1) {
        p = 1;
        if (min <= x && x < max && min <= y && y < max && _this.isDark(r, Math.floor((x - min) / cellSize))) {
          p = 0;
        }
        line += p ? white : black;
      }
      for (r = 0; r < cellSize; r += 1) {
        ascii += line + "\n";
      }
    }
    return ascii.substring(0, ascii.length - 1);
  };
  _this.renderTo2dContext = function(context, cellSize) {
    cellSize = cellSize || 2;
    const length = _this.getModuleCount();
    for (let row = 0; row < length; row++) {
      for (let col = 0; col < length; col++) {
        context.fillStyle = _this.isDark(row, col) ? "black" : "white";
        context.fillRect(col * cellSize, row * cellSize, cellSize, cellSize);
      }
    }
  };
  return _this;
};
qrcode.stringToBytes = function(s) {
  const bytes = [];
  for (let i = 0; i < s.length; i += 1) {
    const c = s.charCodeAt(i);
    bytes.push(c & 255);
  }
  return bytes;
};
qrcode.createStringToBytes = function(unicodeData, numChars) {
  const unicodeMap = function() {
    const bin = base64DecodeInputStream(unicodeData);
    const read = function() {
      const b = bin.read();
      if (b == -1)
        throw "eof";
      return b;
    };
    let count = 0;
    const unicodeMap2 = {};
    while (true) {
      const b0 = bin.read();
      if (b0 == -1)
        break;
      const b1 = read();
      const b2 = read();
      const b3 = read();
      const k = String.fromCharCode(b0 << 8 | b1);
      const v = b2 << 8 | b3;
      unicodeMap2[k] = v;
      count += 1;
    }
    if (count != numChars) {
      throw count + " != " + numChars;
    }
    return unicodeMap2;
  }();
  const unknownChar = "?".charCodeAt(0);
  return function(s) {
    const bytes = [];
    for (let i = 0; i < s.length; i += 1) {
      const c = s.charCodeAt(i);
      if (c < 128) {
        bytes.push(c);
      } else {
        const b = unicodeMap[s.charAt(i)];
        if (typeof b == "number") {
          if ((b & 255) == b) {
            bytes.push(b);
          } else {
            bytes.push(b >>> 8);
            bytes.push(b & 255);
          }
        } else {
          bytes.push(unknownChar);
        }
      }
    }
    return bytes;
  };
};
var QRMode = {
  MODE_NUMBER: 1 << 0,
  MODE_ALPHA_NUM: 1 << 1,
  MODE_8BIT_BYTE: 1 << 2,
  MODE_KANJI: 1 << 3
};
var QRErrorCorrectionLevel = {
  L: 1,
  M: 0,
  Q: 3,
  H: 2
};
var QRMaskPattern = {
  PATTERN000: 0,
  PATTERN001: 1,
  PATTERN010: 2,
  PATTERN011: 3,
  PATTERN100: 4,
  PATTERN101: 5,
  PATTERN110: 6,
  PATTERN111: 7
};
var QRUtil = function() {
  const PATTERN_POSITION_TABLE = [
    [],
    [6, 18],
    [6, 22],
    [6, 26],
    [6, 30],
    [6, 34],
    [6, 22, 38],
    [6, 24, 42],
    [6, 26, 46],
    [6, 28, 50],
    [6, 30, 54],
    [6, 32, 58],
    [6, 34, 62],
    [6, 26, 46, 66],
    [6, 26, 48, 70],
    [6, 26, 50, 74],
    [6, 30, 54, 78],
    [6, 30, 56, 82],
    [6, 30, 58, 86],
    [6, 34, 62, 90],
    [6, 28, 50, 72, 94],
    [6, 26, 50, 74, 98],
    [6, 30, 54, 78, 102],
    [6, 28, 54, 80, 106],
    [6, 32, 58, 84, 110],
    [6, 30, 58, 86, 114],
    [6, 34, 62, 90, 118],
    [6, 26, 50, 74, 98, 122],
    [6, 30, 54, 78, 102, 126],
    [6, 26, 52, 78, 104, 130],
    [6, 30, 56, 82, 108, 134],
    [6, 34, 60, 86, 112, 138],
    [6, 30, 58, 86, 114, 142],
    [6, 34, 62, 90, 118, 146],
    [6, 30, 54, 78, 102, 126, 150],
    [6, 24, 50, 76, 102, 128, 154],
    [6, 28, 54, 80, 106, 132, 158],
    [6, 32, 58, 84, 110, 136, 162],
    [6, 26, 54, 82, 110, 138, 166],
    [6, 30, 58, 86, 114, 142, 170]
  ];
  const G15 = 1 << 10 | 1 << 8 | 1 << 5 | 1 << 4 | 1 << 2 | 1 << 1 | 1 << 0;
  const G18 = 1 << 12 | 1 << 11 | 1 << 10 | 1 << 9 | 1 << 8 | 1 << 5 | 1 << 2 | 1 << 0;
  const G15_MASK = 1 << 14 | 1 << 12 | 1 << 10 | 1 << 4 | 1 << 1;
  const _this = {};
  const getBCHDigit = function(data) {
    let digit = 0;
    while (data != 0) {
      digit += 1;
      data >>>= 1;
    }
    return digit;
  };
  _this.getBCHTypeInfo = function(data) {
    let d = data << 10;
    while (getBCHDigit(d) - getBCHDigit(G15) >= 0) {
      d ^= G15 << getBCHDigit(d) - getBCHDigit(G15);
    }
    return (data << 10 | d) ^ G15_MASK;
  };
  _this.getBCHTypeNumber = function(data) {
    let d = data << 12;
    while (getBCHDigit(d) - getBCHDigit(G18) >= 0) {
      d ^= G18 << getBCHDigit(d) - getBCHDigit(G18);
    }
    return data << 12 | d;
  };
  _this.getPatternPosition = function(typeNumber) {
    return PATTERN_POSITION_TABLE[typeNumber - 1];
  };
  _this.getMaskFunction = function(maskPattern) {
    switch (maskPattern) {
      case QRMaskPattern.PATTERN000:
        return function(i, j) {
          return (i + j) % 2 == 0;
        };
      case QRMaskPattern.PATTERN001:
        return function(i, j) {
          return i % 2 == 0;
        };
      case QRMaskPattern.PATTERN010:
        return function(i, j) {
          return j % 3 == 0;
        };
      case QRMaskPattern.PATTERN011:
        return function(i, j) {
          return (i + j) % 3 == 0;
        };
      case QRMaskPattern.PATTERN100:
        return function(i, j) {
          return (Math.floor(i / 2) + Math.floor(j / 3)) % 2 == 0;
        };
      case QRMaskPattern.PATTERN101:
        return function(i, j) {
          return i * j % 2 + i * j % 3 == 0;
        };
      case QRMaskPattern.PATTERN110:
        return function(i, j) {
          return (i * j % 2 + i * j % 3) % 2 == 0;
        };
      case QRMaskPattern.PATTERN111:
        return function(i, j) {
          return (i * j % 3 + (i + j) % 2) % 2 == 0;
        };
      default:
        throw "bad maskPattern:" + maskPattern;
    }
  };
  _this.getErrorCorrectPolynomial = function(errorCorrectLength) {
    let a = qrPolynomial([1], 0);
    for (let i = 0; i < errorCorrectLength; i += 1) {
      a = a.multiply(qrPolynomial([1, QRMath.gexp(i)], 0));
    }
    return a;
  };
  _this.getLengthInBits = function(mode, type) {
    if (1 <= type && type < 10) {
      switch (mode) {
        case QRMode.MODE_NUMBER:
          return 10;
        case QRMode.MODE_ALPHA_NUM:
          return 9;
        case QRMode.MODE_8BIT_BYTE:
          return 8;
        case QRMode.MODE_KANJI:
          return 8;
        default:
          throw "mode:" + mode;
      }
    } else if (type < 27) {
      switch (mode) {
        case QRMode.MODE_NUMBER:
          return 12;
        case QRMode.MODE_ALPHA_NUM:
          return 11;
        case QRMode.MODE_8BIT_BYTE:
          return 16;
        case QRMode.MODE_KANJI:
          return 10;
        default:
          throw "mode:" + mode;
      }
    } else if (type < 41) {
      switch (mode) {
        case QRMode.MODE_NUMBER:
          return 14;
        case QRMode.MODE_ALPHA_NUM:
          return 13;
        case QRMode.MODE_8BIT_BYTE:
          return 16;
        case QRMode.MODE_KANJI:
          return 12;
        default:
          throw "mode:" + mode;
      }
    } else {
      throw "type:" + type;
    }
  };
  _this.getLostPoint = function(qrcode2) {
    const moduleCount = qrcode2.getModuleCount();
    let lostPoint = 0;
    for (let row = 0; row < moduleCount; row += 1) {
      for (let col = 0; col < moduleCount; col += 1) {
        let sameCount = 0;
        const dark = qrcode2.isDark(row, col);
        for (let r = -1; r <= 1; r += 1) {
          if (row + r < 0 || moduleCount <= row + r) {
            continue;
          }
          for (let c = -1; c <= 1; c += 1) {
            if (col + c < 0 || moduleCount <= col + c) {
              continue;
            }
            if (r == 0 && c == 0) {
              continue;
            }
            if (dark == qrcode2.isDark(row + r, col + c)) {
              sameCount += 1;
            }
          }
        }
        if (sameCount > 5) {
          lostPoint += 3 + sameCount - 5;
        }
      }
    }
    ;
    for (let row = 0; row < moduleCount - 1; row += 1) {
      for (let col = 0; col < moduleCount - 1; col += 1) {
        let count = 0;
        if (qrcode2.isDark(row, col))
          count += 1;
        if (qrcode2.isDark(row + 1, col))
          count += 1;
        if (qrcode2.isDark(row, col + 1))
          count += 1;
        if (qrcode2.isDark(row + 1, col + 1))
          count += 1;
        if (count == 0 || count == 4) {
          lostPoint += 3;
        }
      }
    }
    for (let row = 0; row < moduleCount; row += 1) {
      for (let col = 0; col < moduleCount - 6; col += 1) {
        if (qrcode2.isDark(row, col) && !qrcode2.isDark(row, col + 1) && qrcode2.isDark(row, col + 2) && qrcode2.isDark(row, col + 3) && qrcode2.isDark(row, col + 4) && !qrcode2.isDark(row, col + 5) && qrcode2.isDark(row, col + 6)) {
          lostPoint += 40;
        }
      }
    }
    for (let col = 0; col < moduleCount; col += 1) {
      for (let row = 0; row < moduleCount - 6; row += 1) {
        if (qrcode2.isDark(row, col) && !qrcode2.isDark(row + 1, col) && qrcode2.isDark(row + 2, col) && qrcode2.isDark(row + 3, col) && qrcode2.isDark(row + 4, col) && !qrcode2.isDark(row + 5, col) && qrcode2.isDark(row + 6, col)) {
          lostPoint += 40;
        }
      }
    }
    let darkCount = 0;
    for (let col = 0; col < moduleCount; col += 1) {
      for (let row = 0; row < moduleCount; row += 1) {
        if (qrcode2.isDark(row, col)) {
          darkCount += 1;
        }
      }
    }
    const ratio = Math.abs(100 * darkCount / moduleCount / moduleCount - 50) / 5;
    lostPoint += ratio * 10;
    return lostPoint;
  };
  return _this;
}();
var QRMath = function() {
  const EXP_TABLE = new Array(256);
  const LOG_TABLE = new Array(256);
  for (let i = 0; i < 8; i += 1) {
    EXP_TABLE[i] = 1 << i;
  }
  for (let i = 8; i < 256; i += 1) {
    EXP_TABLE[i] = EXP_TABLE[i - 4] ^ EXP_TABLE[i - 5] ^ EXP_TABLE[i - 6] ^ EXP_TABLE[i - 8];
  }
  for (let i = 0; i < 255; i += 1) {
    LOG_TABLE[EXP_TABLE[i]] = i;
  }
  const _this = {};
  _this.glog = function(n) {
    if (n < 1) {
      throw "glog(" + n + ")";
    }
    return LOG_TABLE[n];
  };
  _this.gexp = function(n) {
    while (n < 0) {
      n += 255;
    }
    while (n >= 256) {
      n -= 255;
    }
    return EXP_TABLE[n];
  };
  return _this;
}();
var qrPolynomial = function(num, shift) {
  if (typeof num.length == "undefined") {
    throw num.length + "/" + shift;
  }
  const _num = function() {
    let offset = 0;
    while (offset < num.length && num[offset] == 0) {
      offset += 1;
    }
    const _num2 = new Array(num.length - offset + shift);
    for (let i = 0; i < num.length - offset; i += 1) {
      _num2[i] = num[i + offset];
    }
    return _num2;
  }();
  const _this = {};
  _this.getAt = function(index) {
    return _num[index];
  };
  _this.getLength = function() {
    return _num.length;
  };
  _this.multiply = function(e) {
    const num2 = new Array(_this.getLength() + e.getLength() - 1);
    for (let i = 0; i < _this.getLength(); i += 1) {
      for (let j = 0; j < e.getLength(); j += 1) {
        num2[i + j] ^= QRMath.gexp(QRMath.glog(_this.getAt(i)) + QRMath.glog(e.getAt(j)));
      }
    }
    return qrPolynomial(num2, 0);
  };
  _this.mod = function(e) {
    if (_this.getLength() - e.getLength() < 0) {
      return _this;
    }
    const ratio = QRMath.glog(_this.getAt(0)) - QRMath.glog(e.getAt(0));
    const num2 = new Array(_this.getLength());
    for (let i = 0; i < _this.getLength(); i += 1) {
      num2[i] = _this.getAt(i);
    }
    for (let i = 0; i < e.getLength(); i += 1) {
      num2[i] ^= QRMath.gexp(QRMath.glog(e.getAt(i)) + ratio);
    }
    return qrPolynomial(num2, 0).mod(e);
  };
  return _this;
};
var QRRSBlock = function() {
  const RS_BLOCK_TABLE = [
    // L
    // M
    // Q
    // H
    // 1
    [1, 26, 19],
    [1, 26, 16],
    [1, 26, 13],
    [1, 26, 9],
    // 2
    [1, 44, 34],
    [1, 44, 28],
    [1, 44, 22],
    [1, 44, 16],
    // 3
    [1, 70, 55],
    [1, 70, 44],
    [2, 35, 17],
    [2, 35, 13],
    // 4
    [1, 100, 80],
    [2, 50, 32],
    [2, 50, 24],
    [4, 25, 9],
    // 5
    [1, 134, 108],
    [2, 67, 43],
    [2, 33, 15, 2, 34, 16],
    [2, 33, 11, 2, 34, 12],
    // 6
    [2, 86, 68],
    [4, 43, 27],
    [4, 43, 19],
    [4, 43, 15],
    // 7
    [2, 98, 78],
    [4, 49, 31],
    [2, 32, 14, 4, 33, 15],
    [4, 39, 13, 1, 40, 14],
    // 8
    [2, 121, 97],
    [2, 60, 38, 2, 61, 39],
    [4, 40, 18, 2, 41, 19],
    [4, 40, 14, 2, 41, 15],
    // 9
    [2, 146, 116],
    [3, 58, 36, 2, 59, 37],
    [4, 36, 16, 4, 37, 17],
    [4, 36, 12, 4, 37, 13],
    // 10
    [2, 86, 68, 2, 87, 69],
    [4, 69, 43, 1, 70, 44],
    [6, 43, 19, 2, 44, 20],
    [6, 43, 15, 2, 44, 16],
    // 11
    [4, 101, 81],
    [1, 80, 50, 4, 81, 51],
    [4, 50, 22, 4, 51, 23],
    [3, 36, 12, 8, 37, 13],
    // 12
    [2, 116, 92, 2, 117, 93],
    [6, 58, 36, 2, 59, 37],
    [4, 46, 20, 6, 47, 21],
    [7, 42, 14, 4, 43, 15],
    // 13
    [4, 133, 107],
    [8, 59, 37, 1, 60, 38],
    [8, 44, 20, 4, 45, 21],
    [12, 33, 11, 4, 34, 12],
    // 14
    [3, 145, 115, 1, 146, 116],
    [4, 64, 40, 5, 65, 41],
    [11, 36, 16, 5, 37, 17],
    [11, 36, 12, 5, 37, 13],
    // 15
    [5, 109, 87, 1, 110, 88],
    [5, 65, 41, 5, 66, 42],
    [5, 54, 24, 7, 55, 25],
    [11, 36, 12, 7, 37, 13],
    // 16
    [5, 122, 98, 1, 123, 99],
    [7, 73, 45, 3, 74, 46],
    [15, 43, 19, 2, 44, 20],
    [3, 45, 15, 13, 46, 16],
    // 17
    [1, 135, 107, 5, 136, 108],
    [10, 74, 46, 1, 75, 47],
    [1, 50, 22, 15, 51, 23],
    [2, 42, 14, 17, 43, 15],
    // 18
    [5, 150, 120, 1, 151, 121],
    [9, 69, 43, 4, 70, 44],
    [17, 50, 22, 1, 51, 23],
    [2, 42, 14, 19, 43, 15],
    // 19
    [3, 141, 113, 4, 142, 114],
    [3, 70, 44, 11, 71, 45],
    [17, 47, 21, 4, 48, 22],
    [9, 39, 13, 16, 40, 14],
    // 20
    [3, 135, 107, 5, 136, 108],
    [3, 67, 41, 13, 68, 42],
    [15, 54, 24, 5, 55, 25],
    [15, 43, 15, 10, 44, 16],
    // 21
    [4, 144, 116, 4, 145, 117],
    [17, 68, 42],
    [17, 50, 22, 6, 51, 23],
    [19, 46, 16, 6, 47, 17],
    // 22
    [2, 139, 111, 7, 140, 112],
    [17, 74, 46],
    [7, 54, 24, 16, 55, 25],
    [34, 37, 13],
    // 23
    [4, 151, 121, 5, 152, 122],
    [4, 75, 47, 14, 76, 48],
    [11, 54, 24, 14, 55, 25],
    [16, 45, 15, 14, 46, 16],
    // 24
    [6, 147, 117, 4, 148, 118],
    [6, 73, 45, 14, 74, 46],
    [11, 54, 24, 16, 55, 25],
    [30, 46, 16, 2, 47, 17],
    // 25
    [8, 132, 106, 4, 133, 107],
    [8, 75, 47, 13, 76, 48],
    [7, 54, 24, 22, 55, 25],
    [22, 45, 15, 13, 46, 16],
    // 26
    [10, 142, 114, 2, 143, 115],
    [19, 74, 46, 4, 75, 47],
    [28, 50, 22, 6, 51, 23],
    [33, 46, 16, 4, 47, 17],
    // 27
    [8, 152, 122, 4, 153, 123],
    [22, 73, 45, 3, 74, 46],
    [8, 53, 23, 26, 54, 24],
    [12, 45, 15, 28, 46, 16],
    // 28
    [3, 147, 117, 10, 148, 118],
    [3, 73, 45, 23, 74, 46],
    [4, 54, 24, 31, 55, 25],
    [11, 45, 15, 31, 46, 16],
    // 29
    [7, 146, 116, 7, 147, 117],
    [21, 73, 45, 7, 74, 46],
    [1, 53, 23, 37, 54, 24],
    [19, 45, 15, 26, 46, 16],
    // 30
    [5, 145, 115, 10, 146, 116],
    [19, 75, 47, 10, 76, 48],
    [15, 54, 24, 25, 55, 25],
    [23, 45, 15, 25, 46, 16],
    // 31
    [13, 145, 115, 3, 146, 116],
    [2, 74, 46, 29, 75, 47],
    [42, 54, 24, 1, 55, 25],
    [23, 45, 15, 28, 46, 16],
    // 32
    [17, 145, 115],
    [10, 74, 46, 23, 75, 47],
    [10, 54, 24, 35, 55, 25],
    [19, 45, 15, 35, 46, 16],
    // 33
    [17, 145, 115, 1, 146, 116],
    [14, 74, 46, 21, 75, 47],
    [29, 54, 24, 19, 55, 25],
    [11, 45, 15, 46, 46, 16],
    // 34
    [13, 145, 115, 6, 146, 116],
    [14, 74, 46, 23, 75, 47],
    [44, 54, 24, 7, 55, 25],
    [59, 46, 16, 1, 47, 17],
    // 35
    [12, 151, 121, 7, 152, 122],
    [12, 75, 47, 26, 76, 48],
    [39, 54, 24, 14, 55, 25],
    [22, 45, 15, 41, 46, 16],
    // 36
    [6, 151, 121, 14, 152, 122],
    [6, 75, 47, 34, 76, 48],
    [46, 54, 24, 10, 55, 25],
    [2, 45, 15, 64, 46, 16],
    // 37
    [17, 152, 122, 4, 153, 123],
    [29, 74, 46, 14, 75, 47],
    [49, 54, 24, 10, 55, 25],
    [24, 45, 15, 46, 46, 16],
    // 38
    [4, 152, 122, 18, 153, 123],
    [13, 74, 46, 32, 75, 47],
    [48, 54, 24, 14, 55, 25],
    [42, 45, 15, 32, 46, 16],
    // 39
    [20, 147, 117, 4, 148, 118],
    [40, 75, 47, 7, 76, 48],
    [43, 54, 24, 22, 55, 25],
    [10, 45, 15, 67, 46, 16],
    // 40
    [19, 148, 118, 6, 149, 119],
    [18, 75, 47, 31, 76, 48],
    [34, 54, 24, 34, 55, 25],
    [20, 45, 15, 61, 46, 16]
  ];
  const qrRSBlock = function(totalCount, dataCount) {
    const _this2 = {};
    _this2.totalCount = totalCount;
    _this2.dataCount = dataCount;
    return _this2;
  };
  const _this = {};
  const getRsBlockTable = function(typeNumber, errorCorrectionLevel) {
    switch (errorCorrectionLevel) {
      case QRErrorCorrectionLevel.L:
        return RS_BLOCK_TABLE[(typeNumber - 1) * 4 + 0];
      case QRErrorCorrectionLevel.M:
        return RS_BLOCK_TABLE[(typeNumber - 1) * 4 + 1];
      case QRErrorCorrectionLevel.Q:
        return RS_BLOCK_TABLE[(typeNumber - 1) * 4 + 2];
      case QRErrorCorrectionLevel.H:
        return RS_BLOCK_TABLE[(typeNumber - 1) * 4 + 3];
      default:
        return void 0;
    }
  };
  _this.getRSBlocks = function(typeNumber, errorCorrectionLevel) {
    const rsBlock = getRsBlockTable(typeNumber, errorCorrectionLevel);
    if (typeof rsBlock == "undefined") {
      throw "bad rs block @ typeNumber:" + typeNumber + "/errorCorrectionLevel:" + errorCorrectionLevel;
    }
    const length = rsBlock.length / 3;
    const list = [];
    for (let i = 0; i < length; i += 1) {
      const count = rsBlock[i * 3 + 0];
      const totalCount = rsBlock[i * 3 + 1];
      const dataCount = rsBlock[i * 3 + 2];
      for (let j = 0; j < count; j += 1) {
        list.push(qrRSBlock(totalCount, dataCount));
      }
    }
    return list;
  };
  return _this;
}();
var qrBitBuffer = function() {
  const _buffer = [];
  let _length = 0;
  const _this = {};
  _this.getBuffer = function() {
    return _buffer;
  };
  _this.getAt = function(index) {
    const bufIndex = Math.floor(index / 8);
    return (_buffer[bufIndex] >>> 7 - index % 8 & 1) == 1;
  };
  _this.put = function(num, length) {
    for (let i = 0; i < length; i += 1) {
      _this.putBit((num >>> length - i - 1 & 1) == 1);
    }
  };
  _this.getLengthInBits = function() {
    return _length;
  };
  _this.putBit = function(bit) {
    const bufIndex = Math.floor(_length / 8);
    if (_buffer.length <= bufIndex) {
      _buffer.push(0);
    }
    if (bit) {
      _buffer[bufIndex] |= 128 >>> _length % 8;
    }
    _length += 1;
  };
  return _this;
};
var qrNumber = function(data) {
  const _mode = QRMode.MODE_NUMBER;
  const _data = data;
  const _this = {};
  _this.getMode = function() {
    return _mode;
  };
  _this.getLength = function(buffer) {
    return _data.length;
  };
  _this.write = function(buffer) {
    const data2 = _data;
    let i = 0;
    while (i + 2 < data2.length) {
      buffer.put(strToNum(data2.substring(i, i + 3)), 10);
      i += 3;
    }
    if (i < data2.length) {
      if (data2.length - i == 1) {
        buffer.put(strToNum(data2.substring(i, i + 1)), 4);
      } else if (data2.length - i == 2) {
        buffer.put(strToNum(data2.substring(i, i + 2)), 7);
      }
    }
  };
  const strToNum = function(s) {
    let num = 0;
    for (let i = 0; i < s.length; i += 1) {
      num = num * 10 + chatToNum(s.charAt(i));
    }
    return num;
  };
  const chatToNum = function(c) {
    if ("0" <= c && c <= "9") {
      return c.charCodeAt(0) - "0".charCodeAt(0);
    }
    throw "illegal char :" + c;
  };
  return _this;
};
var qrAlphaNum = function(data) {
  const _mode = QRMode.MODE_ALPHA_NUM;
  const _data = data;
  const _this = {};
  _this.getMode = function() {
    return _mode;
  };
  _this.getLength = function(buffer) {
    return _data.length;
  };
  _this.write = function(buffer) {
    const s = _data;
    let i = 0;
    while (i + 1 < s.length) {
      buffer.put(
        getCode(s.charAt(i)) * 45 + getCode(s.charAt(i + 1)),
        11
      );
      i += 2;
    }
    if (i < s.length) {
      buffer.put(getCode(s.charAt(i)), 6);
    }
  };
  const getCode = function(c) {
    if ("0" <= c && c <= "9") {
      return c.charCodeAt(0) - "0".charCodeAt(0);
    } else if ("A" <= c && c <= "Z") {
      return c.charCodeAt(0) - "A".charCodeAt(0) + 10;
    } else {
      switch (c) {
        case " ":
          return 36;
        case "$":
          return 37;
        case "%":
          return 38;
        case "*":
          return 39;
        case "+":
          return 40;
        case "-":
          return 41;
        case ".":
          return 42;
        case "/":
          return 43;
        case ":":
          return 44;
        default:
          throw "illegal char :" + c;
      }
    }
  };
  return _this;
};
var qr8BitByte = function(data) {
  const _mode = QRMode.MODE_8BIT_BYTE;
  const _data = data;
  const _bytes = qrcode.stringToBytes(data);
  const _this = {};
  _this.getMode = function() {
    return _mode;
  };
  _this.getLength = function(buffer) {
    return _bytes.length;
  };
  _this.write = function(buffer) {
    for (let i = 0; i < _bytes.length; i += 1) {
      buffer.put(_bytes[i], 8);
    }
  };
  return _this;
};
var qrKanji = function(data) {
  const _mode = QRMode.MODE_KANJI;
  const _data = data;
  const stringToBytes2 = qrcode.stringToBytes;
  !function(c, code) {
    const test = stringToBytes2(c);
    if (test.length != 2 || (test[0] << 8 | test[1]) != code) {
      throw "sjis not supported.";
    }
  }("\u53CB", 38726);
  const _bytes = stringToBytes2(data);
  const _this = {};
  _this.getMode = function() {
    return _mode;
  };
  _this.getLength = function(buffer) {
    return ~~(_bytes.length / 2);
  };
  _this.write = function(buffer) {
    const data2 = _bytes;
    let i = 0;
    while (i + 1 < data2.length) {
      let c = (255 & data2[i]) << 8 | 255 & data2[i + 1];
      if (33088 <= c && c <= 40956) {
        c -= 33088;
      } else if (57408 <= c && c <= 60351) {
        c -= 49472;
      } else {
        throw "illegal char at " + (i + 1) + "/" + c;
      }
      c = (c >>> 8 & 255) * 192 + (c & 255);
      buffer.put(c, 13);
      i += 2;
    }
    if (i < data2.length) {
      throw "illegal char at " + (i + 1);
    }
  };
  return _this;
};
var byteArrayOutputStream = function() {
  const _bytes = [];
  const _this = {};
  _this.writeByte = function(b) {
    _bytes.push(b & 255);
  };
  _this.writeShort = function(i) {
    _this.writeByte(i);
    _this.writeByte(i >>> 8);
  };
  _this.writeBytes = function(b, off, len) {
    off = off || 0;
    len = len || b.length;
    for (let i = 0; i < len; i += 1) {
      _this.writeByte(b[i + off]);
    }
  };
  _this.writeString = function(s) {
    for (let i = 0; i < s.length; i += 1) {
      _this.writeByte(s.charCodeAt(i));
    }
  };
  _this.toByteArray = function() {
    return _bytes;
  };
  _this.toString = function() {
    let s = "";
    s += "[";
    for (let i = 0; i < _bytes.length; i += 1) {
      if (i > 0) {
        s += ",";
      }
      s += _bytes[i];
    }
    s += "]";
    return s;
  };
  return _this;
};
var base64EncodeOutputStream = function() {
  let _buffer = 0;
  let _buflen = 0;
  let _length = 0;
  let _base64 = "";
  const _this = {};
  const writeEncoded = function(b) {
    _base64 += String.fromCharCode(encode(b & 63));
  };
  const encode = function(n) {
    if (n < 0) {
      throw "n:" + n;
    } else if (n < 26) {
      return 65 + n;
    } else if (n < 52) {
      return 97 + (n - 26);
    } else if (n < 62) {
      return 48 + (n - 52);
    } else if (n == 62) {
      return 43;
    } else if (n == 63) {
      return 47;
    } else {
      throw "n:" + n;
    }
  };
  _this.writeByte = function(n) {
    _buffer = _buffer << 8 | n & 255;
    _buflen += 8;
    _length += 1;
    while (_buflen >= 6) {
      writeEncoded(_buffer >>> _buflen - 6);
      _buflen -= 6;
    }
  };
  _this.flush = function() {
    if (_buflen > 0) {
      writeEncoded(_buffer << 6 - _buflen);
      _buffer = 0;
      _buflen = 0;
    }
    if (_length % 3 != 0) {
      const padlen = 3 - _length % 3;
      for (let i = 0; i < padlen; i += 1) {
        _base64 += "=";
      }
    }
  };
  _this.toString = function() {
    return _base64;
  };
  return _this;
};
var base64DecodeInputStream = function(str) {
  const _str = str;
  let _pos = 0;
  let _buffer = 0;
  let _buflen = 0;
  const _this = {};
  _this.read = function() {
    while (_buflen < 8) {
      if (_pos >= _str.length) {
        if (_buflen == 0) {
          return -1;
        }
        throw "unexpected end of file./" + _buflen;
      }
      const c = _str.charAt(_pos);
      _pos += 1;
      if (c == "=") {
        _buflen = 0;
        return -1;
      } else if (c.match(/^\s$/)) {
        continue;
      }
      _buffer = _buffer << 6 | decode(c.charCodeAt(0));
      _buflen += 6;
    }
    const n = _buffer >>> _buflen - 8 & 255;
    _buflen -= 8;
    return n;
  };
  const decode = function(c) {
    if (65 <= c && c <= 90) {
      return c - 65;
    } else if (97 <= c && c <= 122) {
      return c - 97 + 26;
    } else if (48 <= c && c <= 57) {
      return c - 48 + 52;
    } else if (c == 43) {
      return 62;
    } else if (c == 47) {
      return 63;
    } else {
      throw "c:" + c;
    }
  };
  return _this;
};
var gifImage = function(width, height) {
  const _width = width;
  const _height = height;
  const _data = new Array(width * height);
  const _this = {};
  _this.setPixel = function(x, y, pixel) {
    _data[y * _width + x] = pixel;
  };
  _this.write = function(out) {
    out.writeString("GIF87a");
    out.writeShort(_width);
    out.writeShort(_height);
    out.writeByte(128);
    out.writeByte(0);
    out.writeByte(0);
    out.writeByte(0);
    out.writeByte(0);
    out.writeByte(0);
    out.writeByte(255);
    out.writeByte(255);
    out.writeByte(255);
    out.writeString(",");
    out.writeShort(0);
    out.writeShort(0);
    out.writeShort(_width);
    out.writeShort(_height);
    out.writeByte(0);
    const lzwMinCodeSize = 2;
    const raster = getLZWRaster(lzwMinCodeSize);
    out.writeByte(lzwMinCodeSize);
    let offset = 0;
    while (raster.length - offset > 255) {
      out.writeByte(255);
      out.writeBytes(raster, offset, 255);
      offset += 255;
    }
    out.writeByte(raster.length - offset);
    out.writeBytes(raster, offset, raster.length - offset);
    out.writeByte(0);
    out.writeString(";");
  };
  const bitOutputStream = function(out) {
    const _out = out;
    let _bitLength = 0;
    let _bitBuffer = 0;
    const _this2 = {};
    _this2.write = function(data, length) {
      if (data >>> length != 0) {
        throw "length over";
      }
      while (_bitLength + length >= 8) {
        _out.writeByte(255 & (data << _bitLength | _bitBuffer));
        length -= 8 - _bitLength;
        data >>>= 8 - _bitLength;
        _bitBuffer = 0;
        _bitLength = 0;
      }
      _bitBuffer = data << _bitLength | _bitBuffer;
      _bitLength = _bitLength + length;
    };
    _this2.flush = function() {
      if (_bitLength > 0) {
        _out.writeByte(_bitBuffer);
      }
    };
    return _this2;
  };
  const getLZWRaster = function(lzwMinCodeSize) {
    const clearCode = 1 << lzwMinCodeSize;
    const endCode = (1 << lzwMinCodeSize) + 1;
    let bitLength = lzwMinCodeSize + 1;
    const table = lzwTable();
    for (let i = 0; i < clearCode; i += 1) {
      table.add(String.fromCharCode(i));
    }
    table.add(String.fromCharCode(clearCode));
    table.add(String.fromCharCode(endCode));
    const byteOut = byteArrayOutputStream();
    const bitOut = bitOutputStream(byteOut);
    bitOut.write(clearCode, bitLength);
    let dataIndex = 0;
    let s = String.fromCharCode(_data[dataIndex]);
    dataIndex += 1;
    while (dataIndex < _data.length) {
      const c = String.fromCharCode(_data[dataIndex]);
      dataIndex += 1;
      if (table.contains(s + c)) {
        s = s + c;
      } else {
        bitOut.write(table.indexOf(s), bitLength);
        if (table.size() < 4095) {
          if (table.size() == 1 << bitLength) {
            bitLength += 1;
          }
          table.add(s + c);
        }
        s = c;
      }
    }
    bitOut.write(table.indexOf(s), bitLength);
    bitOut.write(endCode, bitLength);
    bitOut.flush();
    return byteOut.toByteArray();
  };
  const lzwTable = function() {
    const _map = {};
    let _size = 0;
    const _this2 = {};
    _this2.add = function(key) {
      if (_this2.contains(key)) {
        throw "dup key:" + key;
      }
      _map[key] = _size;
      _size += 1;
    };
    _this2.size = function() {
      return _size;
    };
    _this2.indexOf = function(key) {
      return _map[key];
    };
    _this2.contains = function(key) {
      return typeof _map[key] != "undefined";
    };
    return _this2;
  };
  return _this;
};
var createDataURL = function(width, height, getPixel) {
  const gif = gifImage(width, height);
  for (let y = 0; y < height; y += 1) {
    for (let x = 0; x < width; x += 1) {
      gif.setPixel(x, y, getPixel(x, y));
    }
  }
  const b = byteArrayOutputStream();
  gif.write(b);
  const base64 = base64EncodeOutputStream();
  const bytes = b.toByteArray();
  for (let i = 0; i < bytes.length; i += 1) {
    base64.writeByte(bytes[i]);
  }
  base64.flush();
  return "data:image/gif;base64," + base64;
};
var qrcode_default = qrcode;
var stringToBytes = qrcode.stringToBytes;

// src/le-templates.ts
function kwAltFor(langs, key) {
  const phrases = /* @__PURE__ */ new Set();
  for (const l of langs)
    for (const p of kwPhrases(l, key))
      if (p)
        phrases.add(p);
  return [...phrases].sort((a, b) => b.length - a.length).map((p) => escapeRegex(p).replace(/\s+/g, "\\s+")).join("|");
}
function kwAlt(source, key) {
  return kwAltFor([detectProgramLanguage(source), "en"], key);
}
function blockHeaderRe(source, key) {
  return new RegExp(
    `^(?:${kwAlt(source, key)})\\s+(.+?)\\s+(?:${kwAlt(source, "marker_is")})\\s*(?::|,\\s*(.*):\\s*(?:%.*)?$)`,
    "i"
  );
}
function escapeRegex(s) {
  return s.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}
function scanBlocks(source, headerRe) {
  const blocks = [];
  const sectionHeader = new RegExp(`^(?:${kwAlt(source, "guard")})(?=[\\s:]|$)`, "i");
  const opensSection = (t2) => sectionHeader.test(t2) || /:\s*$/.test(stripInlineComment(t2));
  const lines = source.split("\n");
  const offsets = [];
  let off = 0;
  for (const ln of lines) {
    offsets.push(off);
    off += ln.length + 1;
  }
  for (let i = 0; i < lines.length; i++) {
    const m = lines[i].match(headerRe);
    if (!m)
      continue;
    const name = m[1].trim();
    const provenance = (m[2] || "").trim();
    const start2 = offsets[i];
    const bodyLines = [];
    let j = i + 1;
    let lastContent = i;
    while (j < lines.length) {
      const ln = lines[j];
      const t2 = ln.trim();
      if (t2 === "") {
        bodyLines.push(ln);
        j++;
        continue;
      }
      if (t2.startsWith("%")) {
        bodyLines.push(ln);
        lastContent = j;
        j++;
        continue;
      }
      if (/^\s/.test(ln) || !opensSection(t2)) {
        bodyLines.push(ln);
        lastContent = j;
        j++;
        continue;
      }
      break;
    }
    const end = offsets[lastContent] + lines[lastContent].length;
    blocks.push({ name, provenance, start: start2, end, bodyLines });
  }
  return blocks;
}
function parseScenarioBlocks(source) {
  return scanBlocks(source, blockHeaderRe(source, "scenario")).map((b) => ({ name: b.name, provenance: b.provenance, start: b.start, end: b.end, facts: splitFacts(b.bodyLines) }));
}
function parseQueryBlocks(source) {
  return scanBlocks(source, blockHeaderRe(source, "query")).map((b) => {
    const bodyLines = b.bodyLines.map((l) => stripInlineComment(l).replace(/\s+$/, "")).filter((l) => l.trim() !== "");
    const body = bodyLines.map((l) => l.trim()).join(" ").replace(/\.\s*$/, "").trim();
    return { name: b.name, start: b.start, end: b.end, body, bodyLines };
  });
}
function stripInlineComment(line) {
  let inStr = false;
  for (let i = 0; i < line.length; i++) {
    const c = line[i];
    if (c === '"')
      inStr = !inStr;
    else if (c === "%" && !inStr)
      return line.slice(0, i);
  }
  return line;
}
function splitFacts(bodyLines) {
  const facts = [];
  let cur = "";
  for (const raw of bodyLines) {
    const t2 = stripInlineComment(raw).trim();
    if (t2 === "")
      continue;
    cur = cur ? cur + " " + t2 : t2;
    if (t2.endsWith(".")) {
      facts.push(cur.replace(/\.\s*$/, "").trim());
      cur = "";
    }
  }
  if (cur.trim())
    facts.push(cur.replace(/\.\s*$/, "").trim());
  return facts;
}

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
function tag(el) {
  if (el.classList.contains("context-view") && !el.closest(".monaco-editor, .monaco-diff-editor, .monaco-component")) {
    el.classList.add("monaco-component");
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

// src/mermaid-export.ts
function esc2(label) {
  return String(label ?? "").replace(/"/g, "#quot;").replace(/\s+/g, " ").trim();
}
function explanationToMermaid(why) {
  const lines = ["flowchart TD"];
  let n = 0;
  const emit = (node, parentId) => {
    const id = `e${++n}`;
    let label = node && typeof node === "object" ? node.literal ?? "" : node;
    if (node?.repeated) {
      const c = node.repeatedCount;
      label += typeof c === "number" && c > 1 ? ` (${c} repeated sub-explanations)` : " (repeated)";
    }
    const cls = node?.type === "failure" ? "failure" : node?.type === "unknown" ? "unknown" : "success";
    lines.push(`    ${id}["${esc2(label)}"]:::${cls}`);
    if (parentId)
      lines.push(`    ${parentId} --> ${id}`);
    (node?.children ?? []).forEach((child) => emit(child, id));
  };
  (Array.isArray(why) ? why : [why]).forEach((w) => emit(w, null));
  lines.push("    classDef success fill:#e7f6e7,stroke:#2e7d32,color:#1b5e20");
  lines.push("    classDef failure fill:#fdecea,stroke:#c62828,color:#b71c1c");
  lines.push("    classDef unknown fill:#fff8e1,stroke:#e2a93d,color:#7a5d00");
  return lines.join("\n");
}

// src/resource-nav.ts
var RESOURCE_OFFSET_UNIT = 1e9;
function isForeignOffset(offset) {
  return typeof offset === "number" && offset >= RESOURCE_OFFSET_UNIT;
}
function describeResourceRange(info) {
  const name = info.resource || info.resourcePath || "";
  return info.resourceLine ? `${name}, ${t("line")} ${info.resourceLine}` : name;
}
function openIncludedResource(info) {
  if (!info.resourceExample) {
    alert(`${t("This is defined in the included resource")} ${describeResourceRange(info)}.`);
    return;
  }
  const inTab = window.leOpenResourceTab;
  if (typeof inTab === "function") {
    inTab(info);
    return;
  }
  const url = new URL(window.location.href);
  url.search = "";
  url.hash = "";
  url.searchParams.set("example", info.resourceExample);
  if (info.resourceLine)
    url.searchParams.set("line", String(info.resourceLine));
  const theme = new URLSearchParams(window.location.search).get("theme");
  if (theme)
    url.searchParams.set("theme", theme);
  window.open(url.toString(), "_blank");
}

// src/source-viewer.ts
var TOKEN = "myToken123";
function provenanceSummary(p, rule) {
  const parts = [];
  if (rule)
    parts.push(`${t("rule")} ${rule}`);
  if (p.document)
    parts.push(p.document + (p.locator ? ` \u2014 ${p.locator}` : ""));
  if (p.source)
    parts.push(`${t("according to")} ${p.source}`);
  if (p.rationale)
    parts.push(`${t("because")} ${p.rationale}`);
  return parts.join("\n");
}
function originalUrl(p) {
  if (!p.url)
    return null;
  const lines = p.locator ? locatorLines(p.locator) : null;
  if (lines && !p.url.includes("#") && /\/blob\//.test(p.url)) {
    return `${p.url}#L${lines[0]}${lines[1] !== lines[0] ? `-L${lines[1]}` : ""}`;
  }
  if (p.quote && !p.url.includes("#")) {
    return `${p.url}#:~:text=${encodeURIComponent(p.quote)}`;
  }
  return p.url;
}
function locatorLines(locator) {
  const m = /^\s*(?:lines?|linhas?|l[ií]neas?|lignes?|riga|righe)\s+(\d+)(?:\s*(?:to|a|à|al|-|–)\s*(\d+))?\s*$/i.exec(locator || "");
  if (!m)
    return null;
  const a = parseInt(m[1], 10), b = m[2] ? parseInt(m[2], 10) : a;
  return a > 0 && b >= a ? [a, b] : null;
}
function lineSpan(text, lines) {
  let start2 = 0, line = 1;
  while (line < lines[0]) {
    const nl = text.indexOf("\n", start2);
    if (nl < 0)
      return null;
    start2 = nl + 1;
    line++;
  }
  let end = start2;
  while (line <= lines[1]) {
    const nl = text.indexOf("\n", end);
    if (nl < 0) {
      end = text.length;
      break;
    }
    end = line === lines[1] ? nl : nl + 1;
    line++;
  }
  return end > start2 ? [start2, end] : null;
}
function findQuote(text, quote) {
  const norm = [];
  const map = [];
  let lastSpace = true;
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    if (/\s/.test(c)) {
      if (!lastSpace) {
        norm.push(" ");
        map.push(i);
        lastSpace = true;
      }
    } else {
      norm.push(c);
      map.push(i);
      lastSpace = false;
    }
  }
  const hay = norm.join("");
  const needle = quote.replace(/\s+/g, " ").trim();
  if (!needle)
    return null;
  let at = hay.indexOf(needle);
  if (at < 0)
    at = hay.toLowerCase().indexOf(needle.toLowerCase());
  if (at < 0)
    return null;
  const start2 = map[at];
  const end = map[at + needle.length - 1] + 1;
  return [start2, end];
}
function ensureStyles() {
  if (document.getElementById("source-viewer-styles"))
    return;
  const style = document.createElement("style");
  style.id = "source-viewer-styles";
  style.textContent = `
        .sv-overlay { position: fixed; inset: 0; background: rgba(0,0,0,0.5); display: flex;
            align-items: center; justify-content: center; z-index: 1000; }
        .sv-dialog { background: var(--panel-bg, #252526); color: var(--text-color, #d4d4d4);
            border: 1px solid var(--border-color, #444); border-radius: 8px; width: min(820px, 94vw);
            max-height: 90vh; display: flex; flex-direction: column; padding: 16px 18px;
            box-shadow: 0 8px 32px rgba(0,0,0,0.5); }
        .sv-dialog h2 { margin: 0 0 6px 0; font-size: 16px; }
        .sv-meta { font-size: 12px; line-height: 1.5; margin: 0 0 8px 0; }
        .sv-meta div { margin: 2px 0; }
        .sv-meta .sv-label { color: var(--muted, #888); margin-right: 6px; }
        .sv-text { flex: 1; overflow: auto; white-space: pre-wrap; font-family: inherit; font-size: 13px;
            background: var(--field-bg, #1e1e1e); border: 1px solid var(--input-border, #555);
            border-radius: 4px; padding: 10px; margin: 0; min-height: 120px; }
        .sv-text mark { background: #e2b93d; color: #000; }
        .sv-note { font-size: 12px; margin: 0 0 8px 0; font-style: italic; }
        .sv-status { font-size: 12px; color: var(--muted, #888); margin: 6px 0; }
        .sv-actions { display: flex; gap: 10px; justify-content: flex-end; margin-top: 12px; }
        .sv-dialog button { background: var(--input-bg, #3c3c3c); color: var(--input-text, #d4d4d4);
            border: 1px solid var(--input-border, #555); border-radius: 4px; padding: 6px 12px; font: inherit; cursor: pointer; }
        .sv-dialog button.primary { background: var(--accent, #0e639c); color: #fff; border-color: var(--accent, #0e639c); }
    `;
  document.head.appendChild(style);
}
async function fetchDocumentText(address, ctx = {}) {
  try {
    return await fetch("/leapi", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        token: TOKEN,
        operation: "documentText",
        address,
        source: ctx.source || "",
        base: ctx.base || ""
      })
    }).then((r) => r.json());
  } catch {
    return { error: t("Could not reach the server.") };
  }
}
function openSourceViewer(p, rule, ctx = {}) {
  ensureStyles();
  const overlay = document.createElement("div");
  overlay.className = "sv-overlay";
  const dialog = document.createElement("div");
  dialog.className = "sv-dialog";
  dialog.id = "source-viewer";
  overlay.appendChild(dialog);
  const h = document.createElement("h2");
  h.textContent = p.document || t("Source");
  dialog.appendChild(h);
  const meta = document.createElement("div");
  meta.className = "sv-meta";
  const addMeta = (label, value) => {
    if (!value)
      return;
    const row = document.createElement("div");
    const l = document.createElement("span");
    l.className = "sv-label";
    l.textContent = label;
    row.appendChild(l);
    row.appendChild(document.createTextNode(value));
    meta.appendChild(row);
  };
  addMeta(t("rule"), rule);
  addMeta(t("at"), p.locator);
  addMeta(t("according to"), p.source);
  addMeta(t("because"), p.rationale);
  addMeta(t("Published at"), p.url);
  dialog.appendChild(meta);
  if (p.note) {
    const note = document.createElement("div");
    note.className = "sv-note";
    note.textContent = p.note;
    dialog.appendChild(note);
  }
  const status = document.createElement("div");
  status.className = "sv-status";
  const pre = document.createElement("pre");
  pre.className = "sv-text";
  pre.style.display = "none";
  dialog.appendChild(status);
  dialog.appendChild(pre);
  const actions = document.createElement("div");
  actions.className = "sv-actions";
  const open = originalUrl(p);
  if (open) {
    const btnOpen = document.createElement("button");
    btnOpen.textContent = t("Open original");
    btnOpen.addEventListener("click", () => window.open(open, "_blank"));
    actions.appendChild(btnOpen);
  }
  const close = document.createElement("button");
  close.className = "primary";
  close.textContent = t("Close");
  actions.appendChild(close);
  dialog.appendChild(actions);
  document.body.appendChild(overlay);
  const done = () => {
    overlay.remove();
    document.removeEventListener("keydown", onKey);
  };
  const onKey = (e) => {
    if (e.key === "Escape")
      done();
  };
  document.addEventListener("keydown", onKey);
  close.addEventListener("click", done);
  overlay.addEventListener("click", (e) => {
    if (e.target === overlay)
      done();
  });
  if (!p.text && typeof p.content !== "string") {
    status.textContent = p.document ? `${t("The program does not say where the text of this document is")}: the text of ${p.document} is at "\u2026".` : "";
    return;
  }
  status.textContent = t("Loading the document\u2026");
  (typeof p.content === "string" ? Promise.resolve({ text: p.content }) : fetchDocumentText(p.text || "", ctx)).then((res) => {
    if (!res || res.error || typeof res.text !== "string") {
      status.textContent = `${t("Error: ")}${res && res.error || ""}`;
      return;
    }
    const text = res.text;
    const lines = p.locator ? locatorLines(p.locator) : null;
    const located = p.at && p.quote && text.slice(p.at[0], p.at[1]) === p.quote ? p.at : null;
    const span = located ? located : p.quote ? findQuote(text, p.quote) : lines ? lineSpan(text, lines) : null;
    pre.textContent = "";
    if (span) {
      pre.appendChild(document.createTextNode(text.slice(0, span[0])));
      const mark = document.createElement("mark");
      mark.textContent = text.slice(span[0], span[1]);
      pre.appendChild(mark);
      pre.appendChild(document.createTextNode(text.slice(span[1])));
      status.textContent = "";
      pre.style.display = "";
      mark.scrollIntoView({ block: "center" });
    } else {
      pre.textContent = text;
      pre.style.display = "";
      status.textContent = p.quote ? t("The quoted passage was not found in this text.") : "";
    }
  });
}

// src/explanation-view.ts
var activeView = null;
var menusWired = false;
function wireMenus(m) {
  if (menusWired)
    return;
  menusWired = true;
  document.addEventListener("click", () => {
    m.answerContextMenu.style.display = "none";
    m.explanationContextMenu.style.display = "none";
    m.titleMenu.style.display = "none";
  });
  m.menuShowStrongest.addEventListener("click", (e) => {
    e.stopPropagation();
    activeView?.showStrongestReason();
    m.titleMenu.style.display = "none";
  });
  m.menuExplanationDrill.addEventListener("click", (e) => {
    e.stopPropagation();
    activeView?.openDrill();
    m.titleMenu.style.display = "none";
  });
  m.menuCopyAnswer.addEventListener("click", (e) => {
    e.stopPropagation();
    if (activeView && activeView.currentAnswerToCopy)
      navigator.clipboard.writeText(activeView.currentAnswerToCopy);
    m.answerContextMenu.style.display = "none";
  });
  m.menuBentoBox?.addEventListener("click", (e) => {
    e.stopPropagation();
    activeView?.openBento();
    m.answerContextMenu.style.display = "none";
  });
  m.menuGotoOriginal.addEventListener("click", (e) => {
    e.stopPropagation();
    activeView?.gotoOriginal();
    m.explanationContextMenu.style.display = "none";
  });
  m.menuCopyExplanation.addEventListener("click", (e) => {
    e.stopPropagation();
    activeView?.copyExplanation();
    m.explanationContextMenu.style.display = "none";
  });
  m.menuCopyMermaid.addEventListener("click", (e) => {
    e.stopPropagation();
    activeView?.copyExplanationMermaid();
    m.explanationContextMenu.style.display = "none";
  });
  m.menuPatchScenario?.addEventListener("click", (e) => {
    e.stopPropagation();
    activeView?.patchCurrentNode();
    m.explanationContextMenu.style.display = "none";
  });
  m.menuAssumeFact?.addEventListener("click", (e) => {
    e.stopPropagation();
    activeView?.assumeCurrentNode();
    m.explanationContextMenu.style.display = "none";
  });
}
var ExplanationView = class {
  currentAnswerToCopy = "";
  // The selected answer as a sentence that reads back as the same goal (the
  // server's `goal`: a value like "3901.90" keeps its quotes, where the
  // answer shows it bare); null when none is selected, or it is "no answers".
  selectedAnswer = null;
  // The tree node last right-clicked, target of the Patch scenario / Assume fact items.
  currentMenuNode = null;
  // The `why` of the answer last right-clicked, target of the Bento Box item.
  currentMenuWhy = null;
  o;
  m;
  lastWhy = null;
  currentRepeatedOf = null;
  pathToContainer = /* @__PURE__ */ new Map();
  currentExpansion = null;
  fullByLiteral = /* @__PURE__ */ new Map();
  // Tree path ("1.2.3") of the selected answer's strongest-reason node, for the
  // "Show strongest reason" action.
  currentStrongestPath = null;
  currentStrongestReason = "";
  // Per-answer expansion state (keyed by the answer's `why` object), so toggles
  // persist when switching between answers.
  expansionStore = /* @__PURE__ */ new WeakMap();
  constructor(opts) {
    this.o = opts;
    this.m = opts.menus;
    wireMenus(opts.menus);
    opts.explanationTitle?.addEventListener("contextmenu", (e) => {
      if (!this.lastWhy || !this.o.explanationTree.isConnected)
        return;
      e.preventDefault();
      activeView = this;
      this.m.menuShowStrongest.style.display = this.currentStrongestPath ? "" : "none";
      this.m.titleMenu.style.display = "block";
      this.m.titleMenu.style.left = `${e.clientX}px`;
      this.m.titleMenu.style.top = `${e.clientY}px`;
    });
  }
  failedNodePrefix() {
    return this.o.failedNodePrefix?.() ?? "x ";
  }
  hierarchical() {
    return this.o.hierarchicalNumbering?.() ?? false;
  }
  clear() {
    this.o.answersList.innerHTML = "";
    this.o.explanationTree.innerHTML = "";
    this.lastWhy = null;
    this.setStrongestReason();
  }
  rerender() {
    if (this.lastWhy)
      this.renderExplanation(this.lastWhy);
  }
  // e.g. after a preference change
  showMessage(text) {
    this.o.answersList.textContent = text;
    this.o.explanationTree.innerHTML = "";
    this.setStrongestReason();
  }
  // Record the selected answer's "strongest reason" (a terse summary computed on the
  // Prolog side): shown as a tooltip on the EXPLANATION title and revealable via its
  // context menu. `path` is that node's tree path ("1.2.3"). Cleared when there is none.
  setStrongestReason(reason, path) {
    this.currentStrongestPath = reason && path ? path : null;
    this.currentStrongestReason = (reason || "").trim();
    this.refreshTitle();
  }
  // Puts this view's strongest reason on the (shared) EXPLANATION title,
  // e.g. when the view comes back on screen.
  refreshTitle() {
    const el = this.o.explanationTitle;
    if (!el)
      return;
    const r = this.currentStrongestReason;
    if (r) {
      el.title = `Important reason: ${r}`;
      el.classList.add("has-reason");
    } else {
      el.removeAttribute("title");
      el.classList.remove("has-reason");
    }
  }
  // Open the Explanation Drill for the current answer's explanation.
  openDrill() {
    if (this.lastWhy)
      this.o.onOpenDrill?.(this.lastWhy);
  }
  // Expand the tree to the strongest-reason node, open it one level, and flash it.
  showStrongestReason() {
    if (!this.currentStrongestPath)
      return;
    const container = this.pathToContainer.get(this.currentStrongestPath);
    if (!container)
      return;
    this.expandOneLevel(container);
    this.revealAndHighlight(container);
  }
  // Open a node's immediate children (one level), if it has any.
  expandOneLevel(container) {
    const children = container.querySelector(":scope > .tree-children");
    if (!children)
      return;
    children.style.display = "block";
    const toggle = container.querySelector(":scope > .tree-label > .tree-toggle");
    if (toggle)
      toggle.textContent = t("-");
    const path = container.dataset.path;
    if (path)
      this.currentExpansion?.set(path, true);
  }
  // Render the answer list of an `answeringQuery` response and auto-select one.
  // Handles the success (results), failure (why), interrupted and error cases.
  showResults(res, selectIndex = 0) {
    const answersList = this.o.answersList;
    answersList.innerHTML = "";
    this.selectedAnswer = null;
    this.o.explanationTree.innerHTML = "";
    this.m.answerTooltip.style.display = "none";
    if (res && res.results && res.results.length > 0) {
      this.renderAnswersNotice(res);
      const target = Math.min(Math.max(selectIndex, 0), res.results.length - 1);
      res.results.forEach((result, index) => {
        const item = document.createElement("div");
        item.className = "answer-item";
        if (result.modelCount && result.modelCount > 1 && result.modelIndex) {
          const badge = document.createElement("span");
          badge.className = "model-badge";
          badge.textContent = `world ${result.modelIndex} of ${result.modelCount}`;
          badge.style.cssText = "font-size:10px;text-transform:uppercase;opacity:0.65;margin-right:6px;";
          item.appendChild(badge);
          item.appendChild(document.createTextNode(result.answer));
          const assumed = Array.isArray(result.assumptions) ? result.assumptions : [];
          if (assumed.length > 0) {
            const a = document.createElement("div");
            a.className = "world-assumptions";
            a.textContent = `${t("assuming")} ${assumed.join("; ")}`;
            a.style.cssText = "font-size:11px;opacity:0.75;margin-top:2px;";
            item.appendChild(a);
          }
        } else if (result.case && !result.case.none) {
          this.renderCaseCard(item, result.case);
        } else {
          item.textContent = result.answer;
        }
        const unknowns = Array.isArray(result.unknowns) ? result.unknowns : [];
        if (unknowns.length > 0) {
          item.classList.add("has-unknowns");
          const marker = document.createElement("span");
          marker.className = "unknowns-marker";
          marker.textContent = t("?");
          item.appendChild(marker);
          this.attachAnswerTooltip(item, unknowns);
        }
        item.addEventListener("click", () => {
          answersList.querySelectorAll(".answer-item").forEach((el) => el.classList.remove("selected"));
          item.classList.add("selected");
          this.selectedAnswer = result.goal || result.answer;
          this.renderExplanation(result.why);
          this.setStrongestReason(result.strongestReason, result.strongestReasonPath);
          this.o.onSelectAnswer?.(index + 1);
        });
        item.addEventListener("contextmenu", (e) => this.answerMenu(e, result.answer, result.why));
        answersList.appendChild(item);
        if (index === target)
          item.click();
      });
    } else if (res && res.why) {
      const item = document.createElement("div");
      item.className = "answer-item failure selected";
      item.style.color = "#f48771";
      item.textContent = t("No answers (false)");
      this.selectedAnswer = null;
      item.addEventListener("click", () => {
        answersList.querySelectorAll(".answer-item").forEach((el) => el.classList.remove("selected"));
        item.classList.add("selected");
        this.selectedAnswer = null;
        this.renderExplanation(res.why);
        this.setStrongestReason(res.strongestReason, res.strongestReasonPath);
      });
      item.addEventListener("contextmenu", (e) => this.answerMenu(e, "No answers (false)", res.why));
      answersList.appendChild(item);
      this.renderExplanation(res.why);
      this.setStrongestReason(res.strongestReason, res.strongestReasonPath);
    } else if (res && res.interrupted) {
      answersList.textContent = t("Query interrupted.");
      this.setStrongestReason();
    } else if (res && res.timedOut) {
      answersList.textContent = t("The query did not finish within {n} seconds and was stopped: a rule may loop, or the search may be too large.").replace("{n}", String(res.timeLimit));
      this.setStrongestReason();
    } else if (res && res.error) {
      answersList.textContent = t("Error: ") + res.error;
      this.setStrongestReason();
    } else {
      answersList.textContent = t("No results returned.");
      this.setStrongestReason();
    }
  }
  // Above the answers, when the reply says they are not the whole story: the
  // query stopped before it found them all (its time ran out, or it was
  // interrupted) — with a button to ask again with more time — or, on a large
  // program, the explanations leave out why each negated condition holds
  // (le_api.pl, run_answering_query/5).
  renderAnswersNotice(res) {
    const notes = [];
    if (res.incomplete) {
      const box = document.createElement("div");
      box.className = "answers-incomplete";
      const text = document.createElement("span");
      text.textContent = res.interrupted ? t("These are the answers found before the query was interrupted. There may be more.") : t("These are the answers found within {n} seconds, when the query was stopped. There may be more.").replace("{n}", String(res.timeLimit));
      box.appendChild(text);
      if (this.o.onKeepGoing) {
        const limit = Math.min(1800, Math.max(240, Number(res.timeLimit) || 240) * 2);
        const btn = document.createElement("button");
        btn.className = "btn-keep-going";
        btn.textContent = t("Keep going");
        btn.title = t("Run the query again, with {n} seconds to find the answers.").replace("{n}", String(limit));
        btn.style.marginLeft = "8px";
        btn.addEventListener("click", (e) => {
          e.stopPropagation();
          this.o.onKeepGoing?.(limit);
        });
        box.appendChild(btn);
      }
      notes.push(box);
    }
    if (res.explanations === "short") {
      const box = document.createElement("div");
      box.className = "answers-short-explanations";
      box.textContent = t('This program is large. To answer in time, the explanations leave out why each condition of the form "it is not the case that ..." holds.');
      notes.push(box);
    }
    for (const n of notes) {
      n.style.cssText += "font-size:11px;color:#d7ba7d;margin:2px 0 6px 0;white-space:normal;";
      this.o.answersList.appendChild(n);
    }
  }
  // One case of a case search: "case 2 of 6", its conditions, which of the
  // program's scenarios meet it, and — for a case no scenario meets — the
  // button that adds a ready-made scenario for it.
  renderCaseCard(item, c) {
    item.classList.add("case-item");
    item.style.whiteSpace = "normal";
    item.style.overflow = "visible";
    item.style.textOverflow = "clip";
    const badge = document.createElement("span");
    badge.className = "case-badge";
    badge.textContent = t("case {i} of {n}").replace("{i}", String(c.index)).replace("{n}", String(c.count));
    badge.style.cssText = "font-size:10px;text-transform:uppercase;opacity:0.7;margin-right:6px;";
    item.appendChild(badge);
    item.appendChild(document.createTextNode(String(c.conditions || "")));
    const cov = document.createElement("div");
    cov.className = "case-coverage";
    const covered = Array.isArray(c.coveredBy) ? c.coveredBy : [];
    if (covered.length > 0) {
      cov.textContent = t("covered by scenario {s}").replace("{s}", covered.join(", "));
      cov.style.cssText = "font-size:11px;color:#4ec9b0;margin-top:2px;";
    } else {
      cov.textContent = t("no scenario covers this case");
      cov.classList.add("uncovered");
      cov.style.cssText = "font-size:11px;color:#d7ba7d;margin-top:2px;";
    }
    item.appendChild(cov);
    const notes = Array.isArray(c.notes) ? c.notes : [];
    if (notes.length > 0) {
      const n = document.createElement("div");
      n.className = "case-notes";
      n.textContent = notes.join("; ");
      n.style.cssText = "font-size:11px;opacity:0.75;margin-top:2px;";
      item.appendChild(n);
    }
    if (this.o.onAddScenario && c.scenario && covered.length === 0) {
      const btn = document.createElement("button");
      btn.className = "case-add-scenario";
      btn.textContent = t("Add as scenario");
      btn.title = t("Add to the program a scenario that meets this case");
      btn.style.cssText = "font-size:11px;margin-top:4px;";
      btn.addEventListener("click", (e) => {
        e.stopPropagation();
        this.o.onAddScenario?.(String(c.scenario));
      });
      item.appendChild(btn);
    }
  }
  answerMenu(e, answer, why) {
    e.preventDefault();
    activeView = this;
    this.currentAnswerToCopy = answer;
    this.currentMenuWhy = why ?? null;
    const bento = this.m.menuBentoBox;
    if (bento)
      bento.style.display = this.o.onOpenBento && why ? "block" : "none";
    this.m.answerContextMenu.style.display = "block";
    this.m.answerContextMenu.style.left = `${e.clientX}px`;
    this.m.answerContextMenu.style.top = `${e.clientY}px`;
  }
  // Open the Bento Box window for the right-clicked answer's explanation.
  openBento() {
    if (this.currentMenuWhy)
      this.o.onOpenBento?.(this.currentMenuWhy, this.currentAnswerToCopy);
  }
  // --- Unknown-goal tooltip --------------------------------------------------
  attachAnswerTooltip(item, unknowns) {
    const tip = this.m.answerTooltip;
    item.addEventListener("mouseenter", (e) => {
      const title = document.createElement("div");
      title.className = "tooltip-title";
      title.textContent = unknowns.length === 1 ? "Unknown goal:" : `${unknowns.length} unknown goals:`;
      tip.innerHTML = "";
      tip.appendChild(title);
      unknowns.forEach((u) => {
        const line = document.createElement("div");
        line.className = "tooltip-unknown";
        line.textContent = u;
        tip.appendChild(line);
      });
      tip.style.display = "block";
      this.positionTooltip(e);
    });
    item.addEventListener("mousemove", (e) => {
      if (tip.style.display === "block")
        this.positionTooltip(e);
    });
    item.addEventListener("mouseleave", () => {
      tip.style.display = "none";
    });
  }
  positionTooltip(e) {
    const tip = this.m.answerTooltip;
    const offset = 12;
    let x = e.clientX + offset, y = e.clientY + offset;
    const rect = tip.getBoundingClientRect();
    if (x + rect.width > window.innerWidth)
      x = e.clientX - rect.width - offset;
    if (y + rect.height > window.innerHeight)
      y = e.clientY - rect.height - offset;
    tip.style.left = `${Math.max(0, x)}px`;
    tip.style.top = `${Math.max(0, y)}px`;
  }
  // --- Patch-scenario context-menu actions (Scenario Variations only) --------
  patchCurrentNode() {
    if (this.currentMenuNode)
      this.o.onPatchScenario?.(this.currentMenuNode);
  }
  assumeCurrentNode() {
    if (this.currentMenuNode)
      this.o.onAssumeFact?.(this.currentMenuNode);
  }
  // Show/label the node-specific menu items for the right-clicked node (or hide
  // them when there is no node, e.g. a background right-click). "Patch scenario"
  // adds the fact for a failed node and deletes it for a succeeded one; "Assume
  // fact" is offered only for failed nodes.
  updateNodeMenuItems(node) {
    this.currentMenuNode = node;
    const isFailure = node?.type === "failure";
    let showPatch = false, patchLabel = "";
    if (node && this.o.onPatchScenario) {
      if (isFailure) {
        showPatch = this.o.canAddScenarioFact ? this.o.canAddScenarioFact(node) : true;
        patchLabel = "Patch scenario \u2014 add this fact";
      } else {
        showPatch = this.o.canDeleteScenarioFact ? this.o.canDeleteScenarioFact(node) : true;
        patchLabel = "Patch scenario \u2014 delete this fact";
      }
    }
    const patch = this.m.menuPatchScenario;
    if (patch) {
      patch.style.display = showPatch ? "block" : "none";
      if (showPatch)
        patch.textContent = patchLabel;
    }
    const showAssume = !!(node && isFailure && this.o.onAssumeFact && (this.o.canAddScenarioFact ? this.o.canAddScenarioFact(node) : true));
    const assume = this.m.menuAssumeFact;
    if (assume)
      assume.style.display = showAssume ? "block" : "none";
  }
  // --- Copy / navigate context-menu actions ----------------------------------
  gotoOriginal() {
    if (this.currentRepeatedOf) {
      const target = this.pathToContainer.get(this.currentRepeatedOf);
      if (target)
        this.revealAndHighlight(target);
    }
  }
  copyExplanation() {
    if (!this.lastWhy)
      return;
    const text = this.explanationToText(this.lastWhy, 0, "");
    const html = this.explanationToHtml(this.lastWhy, 0, "");
    try {
      navigator.clipboard.write([new ClipboardItem({
        "text/plain": new Blob([text], { type: "text/plain" }),
        "text/html": new Blob([html], { type: "text/html" })
      })]);
    } catch {
      navigator.clipboard.writeText(text);
    }
  }
  // Copy the current explanation as a Mermaid flowchart (text), pasteable
  // into GitHub, Obsidian, docs and chats that render Mermaid.
  copyExplanationMermaid() {
    if (!this.lastWhy)
      return;
    navigator.clipboard.writeText(explanationToMermaid(this.lastWhy));
  }
  explanationToText(node, depth = 0, prefix = "") {
    if (Array.isArray(node))
      return node.map((n, i) => this.explanationToText(n, depth, (i + 1).toString())).join("");
    const indent = "  ".repeat(depth);
    let text = node && typeof node === "object" ? node.literal ?? "" : node;
    if (node.type === "failure")
      text = `${this.failedNodePrefix()}${text}`;
    if (node.repeated) {
      const c = node.repeatedCount;
      text = typeof c === "number" && c > 1 ? `${text} [${c} repeated sub-explanations]` : `${text} [Repeated sub-explanation]`;
    }
    if (this.hierarchical() && prefix && depth > 0)
      text = `${prefix} ${text}`;
    let result = `${indent}${text}
`;
    if (node.children)
      node.children.forEach((child, i) => result += this.explanationToText(child, depth + 1, prefix ? `${prefix}.${i + 1}` : `${i + 1}`));
    return result;
  }
  explanationToHtml(node, depth = 0, prefix = "") {
    if (Array.isArray(node))
      return node.map((n, i) => this.explanationToHtml(n, depth, (i + 1).toString())).join("");
    const indent = "&nbsp;&nbsp;".repeat(depth);
    let text = node && typeof node === "object" ? node.literal ?? "" : node;
    if (node.type === "failure")
      text = `${this.failedNodePrefix()}${text}`;
    if (node.repeated) {
      const c = node.repeatedCount;
      text = typeof c === "number" && c > 1 ? `${text} [${c} repeated sub-explanations]` : `${text} [Repeated sub-explanation]`;
    }
    if (this.hierarchical() && prefix && depth > 0)
      text = `${prefix} ${text}`;
    const color = node.type === "failure" ? "#f48771" : node.type === "unknown" ? "#e2b93d" : "#89d185";
    let result = `<div style="color: ${color}; font-family: monospace; white-space: nowrap;">${indent}${text}</div>`;
    if (node.children)
      node.children.forEach((child, i) => result += this.explanationToHtml(child, depth + 1, prefix ? `${prefix}.${i + 1}` : `${i + 1}`));
    return result;
  }
  revealAndHighlight(container) {
    const tree = this.o.explanationTree;
    let el = container;
    while (el && el !== tree) {
      const parent = el.parentElement;
      if (parent && parent.classList.contains("tree-children")) {
        parent.style.display = "block";
        const ownerLabel = parent.previousElementSibling;
        const toggle = ownerLabel?.querySelector(".tree-toggle");
        if (toggle)
          toggle.textContent = t("-");
        const ownerPath = parent.parentElement?.dataset.path;
        if (ownerPath)
          this.currentExpansion?.set(ownerPath, true);
      }
      el = el.parentElement;
    }
    container.scrollIntoView({ block: "center", behavior: "smooth" });
    const label = container.querySelector(":scope > .tree-label");
    if (label) {
      label.classList.add("explanation-highlight");
      setTimeout(() => label.classList.remove("explanation-highlight"), 2200);
    }
  }
  // --- The explanation tree --------------------------------------------------
  renderExplanation(why) {
    activeView = this;
    const tree = this.o.explanationTree;
    this.lastWhy = why;
    tree.innerHTML = "";
    this.pathToContainer = /* @__PURE__ */ new Map();
    this.fullByLiteral = /* @__PURE__ */ new Map();
    if (!why)
      return;
    let expansion;
    if (why !== null && typeof why === "object") {
      expansion = this.expansionStore.get(why) || /* @__PURE__ */ new Map();
      this.expansionStore.set(why, expansion);
    } else {
      expansion = /* @__PURE__ */ new Map();
    }
    this.currentExpansion = expansion;
    tree.oncontextmenu = (e) => {
      if (e.target === tree) {
        e.preventDefault();
        activeView = this;
        this.currentRepeatedOf = null;
        this.m.menuGotoOriginal.style.display = "none";
        this.updateNodeMenuItems(null);
        this.m.explanationContextMenu.style.display = "block";
        this.m.explanationContextMenu.style.left = `${e.clientX}px`;
        this.m.explanationContextMenu.style.top = `${e.clientY}px`;
      }
    };
    const repeatedLabels = [];
    const navTargetFor = (node, prefix) => {
      if (!node || !node.repeated)
        return null;
      let target = null;
      if (typeof node.repeatedOf === "string")
        target = node.repeatedOf;
      else if ((!node.children || node.children.length === 0) && typeof node.literal === "string") {
        target = this.fullByLiteral.get(node.literal) ?? null;
      }
      return target && target !== prefix ? target : null;
    };
    const createNode = (node, depth, prefix = "") => {
      const container = document.createElement("div");
      container.className = "tree-node";
      container.dataset.path = prefix;
      this.pathToContainer.set(prefix, container);
      const label = document.createElement("div");
      label.className = `tree-label ${node.type || "success"}`;
      const hasChildren = node.children && node.children.length > 0;
      if (hasChildren && typeof node.literal === "string" && !this.fullByLiteral.has(node.literal)) {
        this.fullByLiteral.set(node.literal, prefix);
      }
      const titleParts = [];
      if (node.type === "failure")
        titleParts.push("Failed: this condition could not be proven");
      else if (node.type === "unknown")
        titleParts.push('Unknown: could not be proven true or false, but was assumed true because it matches an "unknown" template');
      else
        titleParts.push(node.naf === true ? "Succeeded: this negative condition holds (the inner statement could not be proven)" : "Succeeded: this condition was proven");
      if (node.repeated) {
        label.classList.add("repeated");
        repeatedLabels.push({ label, node, prefix });
        const c = node.repeatedCount;
        const noun = hasChildren ? "sub-explanation" : "occurrence";
        titleParts.push(typeof c === "number" && c > 1 ? `${c} repeated ${noun}s` : `Repeated ${noun}`);
      }
      label.title = titleParts.join(" \xB7 ");
      const isExpandedNow = expansion.has(prefix) ? expansion.get(prefix) : depth < 2;
      if (hasChildren) {
        const toggle = document.createElement("span");
        toggle.className = "tree-toggle";
        toggle.textContent = isExpandedNow ? "-" : "+";
        label.appendChild(toggle);
      }
      const textEl = document.createElement("span");
      textEl.className = "tree-text";
      let labelText = node && typeof node === "object" ? node.literal ?? "" : node;
      if (this.hierarchical() && prefix && depth > 0)
        labelText = `${prefix} ${labelText}`;
      textEl.textContent = labelText;
      label.appendChild(textEl);
      label.addEventListener("contextmenu", (e) => {
        e.preventDefault();
        e.stopPropagation();
        activeView = this;
        this.currentRepeatedOf = navTargetFor(node, prefix);
        this.m.menuGotoOriginal.style.display = this.currentRepeatedOf ? "block" : "none";
        this.updateNodeMenuItems(node);
        this.m.explanationContextMenu.style.display = "block";
        this.m.explanationContextMenu.style.left = `${e.clientX}px`;
        this.m.explanationContextMenu.style.top = `${e.clientY}px`;
      });
      if (node.start !== void 0 && node.end !== void 0) {
        const foreign = isForeignOffset(node.start);
        if (foreign && node.resource)
          textEl.title = describeResourceRange(node);
        textEl.addEventListener("click", (e) => {
          e.stopPropagation();
          if (foreign) {
            if (node.resource)
              openIncludedResource(node);
          } else {
            this.o.onNavigate?.(node.start, node.end);
          }
        });
      }
      if (node && typeof node === "object" && node.provenance) {
        const badge = document.createElement("span");
        badge.className = "tree-prov";
        badge.textContent = "\xA7";
        badge.title = `${t("Show the source")}
${provenanceSummary(node.provenance, node.rule)}`;
        badge.style.cssText = "margin-left:6px;cursor:pointer;opacity:0.75;font-weight:bold;";
        badge.addEventListener("click", (e) => {
          e.stopPropagation();
          openSourceViewer(node.provenance, node.rule, this.o.documentContext?.() || {});
        });
        label.appendChild(badge);
      }
      container.appendChild(label);
      if (hasChildren) {
        const childrenContainer = document.createElement("div");
        childrenContainer.className = "tree-children";
        childrenContainer.style.display = isExpandedNow ? "block" : "none";
        label.querySelector(".tree-toggle")?.addEventListener("click", (e) => {
          e.stopPropagation();
          const newExpanded = childrenContainer.style.display === "none";
          childrenContainer.style.display = newExpanded ? "block" : "none";
          e.target.textContent = newExpanded ? "-" : "+";
          expansion.set(prefix, newExpanded);
        });
        node.children.forEach((child, index) => childrenContainer.appendChild(createNode(child, depth + 1, prefix ? `${prefix}.${index + 1}` : `${index + 1}`)));
        container.appendChild(childrenContainer);
      }
      return container;
    };
    if (Array.isArray(why))
      why.forEach((w, index) => tree.appendChild(createNode(w, 0, (index + 1).toString())));
    else
      tree.appendChild(createNode(why, 0, "1"));
    for (const { label, node, prefix } of repeatedLabels) {
      if (navTargetFor(node, prefix)) {
        label.classList.add("navigable");
        label.title = `${label.title} \xB7 right-click \u2192 "Go to full sub-explanation"`;
      }
    }
  }
};

// src/editor-tabs.ts
function ensureStyles2() {
  if (document.getElementById("editor-tabs-styles"))
    return;
  const style = document.createElement("style");
  style.id = "editor-tabs-styles";
  style.textContent = `
        #editor-tabs { display: flex; align-items: stretch; height: 30px; box-sizing: border-box;
            overflow-x: auto; overflow-y: hidden; background: var(--header-bg);
            border-bottom: 1px solid var(--border-color); scrollbar-width: thin; }
        #editor-tabs .le-tab { display: flex; align-items: center; gap: 6px; min-width: 110px; max-width: 240px;
            flex: 0 1 200px; padding: 0 6px 0 10px; font-size: 12px; cursor: pointer; user-select: none;
            color: var(--label-color); border-right: 1px solid var(--border-color); position: relative; }
        #editor-tabs .le-tab:hover { background: var(--item-hover-bg); color: var(--text-color); }
        #editor-tabs .le-tab.active { background: var(--bg-color); color: var(--text-color);
            box-shadow: inset 0 2px 0 #0e639c; }
        #editor-tabs .le-tab.program::after { content: ''; position: absolute; left: 8px; right: 8px; bottom: 2px;
            border-bottom: 2px dotted #0e639c; }
        #editor-tabs .le-tab-icon { font-size: 9px; font-weight: bold; color: #4fc1ff; border: 1px solid #4fc1ff;
            border-radius: 3px; padding: 0 2px; line-height: 12px; flex: none; }
        .light-theme #editor-tabs .le-tab-icon { color: #0e639c; border-color: #0e639c; }
        #editor-tabs .le-tab-title { flex: 1; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
        #editor-tabs .le-tab-close { flex: none; width: 18px; height: 18px; line-height: 17px; text-align: center;
            border-radius: 3px; font-size: 14px; color: inherit; visibility: hidden; }
        #editor-tabs .le-tab:hover .le-tab-close, #editor-tabs .le-tab.active .le-tab-close,
        #editor-tabs .le-tab.dirty .le-tab-close { visibility: visible; }
        #editor-tabs .le-tab-close:hover { background: rgba(128,128,128,0.35); }
        #editor-tabs .le-tab.dirty .le-tab-close::before { content: '\u25CF'; font-size: 10px; }
        #editor-tabs .le-tab.dirty .le-tab-close span { display: none; }
        #editor-tabs .le-tab.dirty .le-tab-close:hover::before { content: ''; }
        #editor-tabs .le-tab.dirty .le-tab-close:hover span { display: inline; }
        #editor-tabs .le-tab-new { flex: none; width: 30px; display: flex; align-items: center; justify-content: center;
            cursor: pointer; font-size: 17px; color: var(--label-color); }
        #editor-tabs .le-tab-new:hover { background: var(--item-hover-bg); color: var(--text-color); }
    `;
  document.head.appendChild(style);
}
var TabBar = class {
  constructor(el, o) {
    this.el = el;
    this.o = o;
    ensureStyles2();
  }
  render(tabs, activeId) {
    this.el.innerHTML = "";
    for (const tab of tabs) {
      const tabEl = document.createElement("div");
      tabEl.className = "le-tab" + (tab.id === activeId ? " active" : "") + (tab.dirty ? " dirty" : "") + (tab.program ? " program" : "");
      tabEl.dataset.tabId = String(tab.id);
      tabEl.title = (tab.tooltip || tab.title) + (tab.program ? `
${this.o.programTitle}` : "");
      const icon = document.createElement("span");
      icon.className = "le-tab-icon";
      icon.textContent = "LE";
      const title = document.createElement("span");
      title.className = "le-tab-title";
      title.textContent = tab.title;
      const close = document.createElement("span");
      close.className = "le-tab-close";
      close.title = t("Close");
      const x = document.createElement("span");
      x.textContent = "\xD7";
      close.appendChild(x);
      close.addEventListener("click", (e) => {
        e.stopPropagation();
        this.o.onClose(tab.id);
      });
      tabEl.addEventListener("click", () => this.o.onSelect(tab.id));
      tabEl.addEventListener("auxclick", (e) => {
        if (e.button === 1) {
          e.preventDefault();
          this.o.onClose(tab.id);
        }
      });
      tabEl.append(icon, title, close);
      this.el.appendChild(tabEl);
      if (tab.id === activeId)
        setTimeout(() => this.reveal(tabEl), 0);
    }
    const plus = document.createElement("div");
    plus.className = "le-tab-new";
    plus.id = "editor-tab-new";
    plus.textContent = "+";
    plus.title = this.o.newTitle;
    plus.addEventListener("click", () => this.o.onNew());
    this.el.appendChild(plus);
  }
  // Scrolls the strip (only the strip) so that a tab is in view.
  reveal(tabEl) {
    const strip = this.el.getBoundingClientRect();
    const r = tabEl.getBoundingClientRect();
    if (r.left < strip.left)
      this.el.scrollLeft -= strip.left - r.left;
    else if (r.right > strip.right)
      this.el.scrollLeft += r.right - strip.right;
  }
};

// src/doc-for-this.ts
var CONCEPTS = [
  // [token type, search, what it is]
  [/^comment\.todo/, "TODO", "a TODO comment"],
  [/^comment/, "comments", "a comment"],
  [/^string/, "strings", "a string"],
  [/^number\.date/, "dates", "a date"],
  [/^number/, "numbers", "a number"],
  [/^variable/, "variables", "a variable"],
  [/^templateWord/, "templates", "a word of a template"],
  [/^text/, "templates", "a word of a template"],
  [/^operator/, "comparison", "an operator"]
];
function docQueryAt(model, position, selection, languageId) {
  const selected = selection && !selection.isEmpty() ? model.getValueInRange(selection).trim() : "";
  const lineNo = selection && !selection.isEmpty() ? selection.startLineNumber : position.lineNumber;
  const column = selection && !selection.isEmpty() ? selection.startColumn : position.column;
  const first = Math.max(1, lineNo - 400);
  const lines = [];
  for (let i = first; i <= lineNo; i++)
    lines.push(model.getLineContent(i));
  let tokens = [];
  try {
    tokens = monaco.editor.tokenize(lines.join("\n"), languageId)[lines.length - 1] ?? [];
  } catch {
  }
  const text = lines[lines.length - 1];
  let token = null;
  for (let i = 0; i < tokens.length; i++) {
    const start2 = tokens[i].offset;
    const end = i + 1 < tokens.length ? tokens[i + 1].offset : text.length;
    if (column - 1 >= start2 && column - 1 <= end) {
      const tokText = text.slice(start2, end);
      if (tokText.trim() === "")
        continue;
      token = { type: String(tokens[i].type).replace(/\.le$/, "").replace(new RegExp(`\\.${languageId}$`), ""), text: tokText.trim() };
      if (column - 1 < end)
        break;
    }
  }
  if (selected && (!token || selected.length > token.text.length || !token.text.includes(selected))) {
    return { q: `"${selected.replace(/"/g, "")}"`, about: t("Documentation for \u201C{w}\u201D").replace("{w}", selected), word: selected };
  }
  if (!token || !token.text) {
    const w = model.getWordAtPosition(position)?.word;
    return w ? { q: w, about: t("Documentation for \u201C{w}\u201D").replace("{w}", w), word: w } : null;
  }
  if (!/^(comment|string)/i.test(token.type)) {
    const at = (re) => {
      for (const m of text.matchAll(re)) {
        if (column - 1 >= m.index && column - 1 <= m.index + m[0].length)
          return m[0];
      }
      return null;
    };
    const date = at(/\d{4}-\d{2}-\d{2}(?:T[\d:]+)?/g);
    if (date)
      return { q: "dates", about: t("Documentation for \u201C{w}\u201D, {what}").replace("{w}", date).replace("{what}", t("a date")), word: date };
    const num = at(/(?<![\p{L}_])\d+(?:[.,]\d+)?(?![\p{L}_])/gu);
    if (num)
      return { q: "numbers", about: t("Documentation for \u201C{w}\u201D, {what}").replace("{w}", num).replace("{what}", t("a number")), word: num };
  }
  const word = selected || (/^comment/i.test(token.type) ? token.text.replace(/^%\s*/, "").slice(0, 40) : token.text.replace(/[:.]$/, "").replace(/^\*|\*$/g, ""));
  if (/^keyword/i.test(token.type)) {
    return { q: `"${word}"`, about: t("Documentation for \u201C{w}\u201D, a keyword").replace("{w}", word), word };
  }
  for (const [re, q, what] of CONCEPTS) {
    if (new RegExp(re.source, "i").test(token.type)) {
      return { q, about: t("Documentation for \u201C{w}\u201D, {what}").replace("{w}", word).replace("{what}", t(what)), word };
    }
  }
  return { q: word, about: t("Documentation for \u201C{w}\u201D").replace("{w}", word), word };
}
function openDocQuery(query) {
  const p = new URLSearchParams({ q: query.q, about: query.about, word: query.word });
  window.open(`/docs/search?${p.toString()}`, "_blank", "noopener");
}

// src/client.ts
var WARNING_ANCHORS = {
  missing_template: "missing-template-for-",
  undefined_predicate: "undefined-predicate-",
  untested_predicate: "this-predicate-is-not-tested-by-any-query-",
  unused_template: "this-template-is-never-used-",
  failed_test: "test-failed-for-query--in-scenario-",
  rule_without_variables: "rule-without-variables-",
  missing_rules: "missing-rules--too-many-facts",
  too_many_facts: "missing-rules--too-many-facts"
};
function issueDocLink(type, text) {
  const m = /docs\/user\/(reference\/[\w.-]+)\.md\s*§\s*([\d.]*\d)/.exec(text);
  if (m) {
    return { value: `${t("reference")} \xA7${m[2]}`, target: monaco.Uri.parse(`${location.origin}/docs/user/${m[1]}#sec-${m[2]}`) };
  }
  if (type && WARNING_ANCHORS[type]) {
    return { value: t("warnings guide"), target: monaco.Uri.parse(`${location.origin}/docs/user/guide/warnings#${WARNING_ANCHORS[type]}`) };
  }
  if (type && type.startsWith("view_")) {
    return { value: `${t("reference")} \xA717.10`, target: monaco.Uri.parse(`${location.origin}/docs/user/reference/language#sec-17.10`) };
  }
  return void 0;
}
function fillUiLanguageMenu() {
  const host = document.getElementById("menu-ui-languages");
  if (!host)
    return;
  const current = uiLang();
  host.innerHTML = "";
  for (const info of languageList()) {
    const item = document.createElement("div");
    item.className = "dropdown-item";
    item.id = `menu-ui-lang-${info.code}`;
    item.setAttribute("lang", info.code);
    item.title = t("Show the menus, buttons and messages in this language (the page reloads)");
    const check = document.createElement("span");
    check.textContent = "\u2713";
    check.style.marginRight = "5px";
    check.style.visibility = info.code === current ? "visible" : "hidden";
    item.append(check, uiLanguageName(info.code));
    item.addEventListener("click", () => {
      if (info.code === uiLang())
        return;
      setUiLang(info.code);
      window.location.reload();
    });
    host.appendChild(item);
  }
}
async function fillHelpMenu() {
  const box = document.getElementById("help-docs");
  if (!box)
    return;
  try {
    const resp = await fetch("/docs/user/nav.json");
    if (!resp.ok)
      return;
    const nav = await resp.json();
    for (const section of nav.sections) {
      for (const item of section.items) {
        if (!item.menu)
          continue;
        const path = item.translations?.[uiLang()] ?? item.path;
        const a = document.createElement("a");
        a.className = "dropdown-item";
        a.href = `/docs/user/${path}`;
        a.target = "_blank";
        a.rel = "noopener";
        a.title = t(item.menuTip ?? item.blurb ?? "");
        a.textContent = t(item.menu);
        box.appendChild(a);
      }
    }
  } catch {
  }
}
var graphChannel = new BroadcastChannel("le-graph-sync");
var scenarioChannel = new BroadcastChannel("le-scenario-editor");
var queryChannel = new BroadcastChannel("le-query-editor");
async function start() {
  installKeyEventGuard();
  installContextMenuTheme();
  if (typeof monaco === "undefined") {
    console.error("Monaco not loaded");
    return;
  }
  monaco.languages.register({ id: "le" });
  monaco.languages.setLanguageConfiguration("le", leLanguageConfiguration);
  let monarchLang = "en";
  monaco.languages.setMonarchTokensProvider("le", buildLeMonarchTokens(monarchLang));
  const syncEditorLanguage = (text) => {
    const lang = detectProgramLanguage(text);
    if (lang !== monarchLang) {
      monarchLang = lang;
      monaco.languages.setMonarchTokensProvider("le", buildLeMonarchTokens(lang));
    }
  };
  installLeApiLang();
  applyI18nDom();
  fillUiLanguageMenu();
  void fillHelpMenu();
  const issueFixes = /* @__PURE__ */ new Map();
  const getMarkerKey = (marker) => {
    return `${marker.startLineNumber}:${marker.startColumn}:${marker.message}`;
  };
  monaco.languages.registerCodeActionProvider("le", {
    provideCodeActions: (model, range, context, token) => {
      const actions = context.markers.filter((m) => m.source === "LE Verifier").map((m) => {
        const fix = issueFixes.get(getMarkerKey(m));
        if (!fix)
          return null;
        const text = model.getValue();
        const match = text.match(/the[ \t]+(predicates|templates|fluents|events)[ \t]+are:/i);
        let insertRange;
        if (match) {
          const offset = match.index + match[0].length;
          const pos = model.getPositionAt(offset);
          insertRange = new monaco.Range(pos.lineNumber + 1, 1, pos.lineNumber + 1, 1);
        } else {
          insertRange = new monaco.Range(1, 1, 1, 1);
        }
        return {
          title: `Add template: ${fix}`,
          diagnostics: [m],
          kind: "quickfix",
          edit: {
            edits: [
              {
                resource: model.uri,
                textEdit: {
                  range: insertRange,
                  text: `    ${fix}
`
                }
              }
            ]
          },
          isPreferred: true
        };
      }).filter((a) => a !== null);
      return {
        actions,
        dispose: () => {
        }
      };
    }
  });
  monaco.editor.defineTheme("le-theme", {
    base: "vs-dark",
    inherit: true,
    rules: [
      { token: "keyword", foreground: "c586c0" },
      { token: "keyword.header", foreground: "569cd6", fontStyle: "bold" },
      { token: "keyword.expects", foreground: "c586c0", fontStyle: "italic" },
      { token: "keyword.addition", foreground: "c586c0", fontStyle: "italic" },
      { token: "variable", foreground: "9cdcfe" },
      { token: "number.date", foreground: "b5cea8" },
      { token: "templateWord", foreground: "dcdcaa" },
      { token: "comment.todo", foreground: "e5c07b", fontStyle: "bold" }
    ],
    colors: {
      "editor.background": "#1e1e1e"
    }
  });
  monaco.editor.defineTheme("le-theme-light", {
    base: "vs",
    inherit: true,
    rules: [
      { token: "keyword", foreground: "af00db" },
      { token: "keyword.header", foreground: "0000ff", fontStyle: "bold" },
      { token: "keyword.expects", foreground: "af00db", fontStyle: "italic" },
      { token: "keyword.addition", foreground: "af00db", fontStyle: "italic" },
      { token: "variable", foreground: "001080" },
      { token: "number.date", foreground: "098658" },
      { token: "templateWord", foreground: "795e26" },
      { token: "comment.todo", foreground: "b35900", fontStyle: "bold" }
    ],
    colors: {}
  });
  const params = new URLSearchParams(window.location.search);
  let initialValue = "";
  let initialFilename = "document.le";
  const textParam = params.get("text");
  const exampleParam = params.get("example");
  const filenameParam = params.get("filename");
  const lineParam = params.get("line");
  function reportExampleLoadError(data) {
    alert(data?.error || data?.answer || "Failed to load example from server.");
    if (data?.loginRequired) {
      window.location.href = "/login?return=" + encodeURIComponent(window.location.pathname + window.location.search);
    }
  }
  const lzpParam = fragmentParam();
  if (lzpParam) {
    try {
      initialValue = await decompressFromParam(lzpParam);
    } catch (err) {
      console.error("Failed to decompress #lzp URL fragment", err);
    }
  }
  if (initialValue) {
  } else if (textParam) {
    initialValue = textParam;
  } else if (exampleParam) {
    try {
      const response = await fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          token: "myToken123",
          operation: "examples",
          file: exampleParam
        })
      });
      const data = await response.json();
      if (data.error || data.answer) {
        reportExampleLoadError(data);
      } else if (data.document) {
        initialValue = data.document;
        initialFilename = exampleParam + ".le";
      }
    } catch (err) {
      console.error("Failed to load example", err);
    }
  }
  if (filenameParam) {
    initialFilename = filenameParam;
  }
  const filenameDisplay = document.getElementById("filename-display");
  if (filenameDisplay) {
    filenameDisplay.textContent = initialFilename;
  }
  const savedTheme = localStorage.getItem("le-editor-theme") || "le-theme";
  const savedFontSize = parseInt(localStorage.getItem("le-editor-font-size") || "16");
  let showHierarchicalNumbering = localStorage.getItem("le-hierarchical-numbering") === "true";
  let failedNodePrefix = localStorage.getItem("le-failed-node-prefix") ?? "x ";
  let detailedFailures = localStorage.getItem("le-detailed-failures") === "true";
  let hideRepeatedExplanations = (localStorage.getItem("le-hide-repeated-explanations") ?? "true") === "true";
  let largerImportantReasons = (localStorage.getItem("le-larger-important-reasons") ?? "true") === "true";
  const numberingCheck = document.getElementById("hierarchical-numbering-check");
  if (numberingCheck) {
    numberingCheck.style.visibility = showHierarchicalNumbering ? "visible" : "hidden";
  }
  let isLoaded = false;
  let isLoading = false;
  let restoreSelection = null;
  let lastIssues = [];
  let lastLoadError = "";
  let pendingAnswerIndex = null;
  let sessionModule = null;
  let includedResources = [];
  let lastTemplateDefs = [];
  let lastKb = "";
  let lastFactImages = [];
  let lastTemplateImages = [];
  let lastQueries = [];
  let loadTimeout = null;
  let availableModels = [];
  let serverKeys = [];
  let serverModels = null;
  let serverBudget = "none";
  fetch("/build_info").then((res) => res.json()).then((data) => {
    if (data.build_info) {
      const titleEl = document.getElementById("editor-title");
      if (titleEl)
        titleEl.title = `Build: ${data.build_info}`;
    }
  }).catch((err) => console.error("Failed to fetch build info", err));
  const container = document.getElementById("container");
  let nextDocId = 1;
  const docs = [];
  function createDoc(text, fileName, props = {}) {
    const id = nextDocId++;
    const uri = monaco.Uri.parse(id === 1 ? "file:///main.le" : `file:///tab${id}.le`);
    const doc = {
      id,
      model: monaco.editor.createModel(text, "le", uri),
      viewState: null,
      fileName,
      fileHandle: null,
      baseUrl: null,
      example: null,
      dirty: false,
      textInUrl: false,
      hash: "",
      assistantSessionId: "ses_" + Math.random().toString(36).substring(7),
      panel: null,
      ...props
    };
    docs.push(doc);
    doc.model.onDidChangeContent(() => docChanged(doc));
    return doc;
  }
  const firstDoc = createDoc(initialValue, initialFilename, {
    example: exampleParam || null,
    textInUrl: !lzpParam && !!textParam,
    hash: lzpParam ? window.location.hash : ""
  });
  let activeDoc = firstDoc;
  let panelDoc = firstDoc;
  const homeLink = document.querySelector("a.home-link");
  const programLang = detectProgramLanguage(initialValue);
  if (homeLink && programLang !== "en") {
    homeLink.setAttribute("href", `/multilingual?lang=${encodeURIComponent(programLang)}`);
  }
  let lspOpen = (_doc) => {
  };
  let lspChange = (_doc) => {
  };
  let lspClose = (_doc) => {
  };
  const programModel = () => panelDoc.model;
  const programText = () => panelDoc.model.getValue();
  const editor = monaco.editor.create(container, {
    model: firstDoc.model,
    theme: savedTheme,
    automaticLayout: true,
    fontSize: savedFontSize,
    minimap: { enabled: false },
    // The margin where the debugger's breakpoints are set (a click).
    glyphMargin: true,
    folding: true,
    showFoldingControls: "always",
    // Drive coloring from the template-aware semantic tokenizer (server.ts),
    // not just the Monarch grammar. Monarch cannot see template definitions,
    // so it mis-colours multi-word argument values ("the tea party" -> only
    // "the tea") and dates ("2021-10-09" -> "2021" + fragments). The default
    // is 'configuredByTheme', and these custom themes don't opt in, so
    // without this the registered semantic provider would be ignored.
    "semanticHighlighting.enabled": true
  });
  window.selectRange = (start2, end, info) => {
    if (isForeignOffset(start2)) {
      if (info && info.resource)
        openIncludedResource(info);
      return;
    }
    showProgramInEditor();
    const model = editor.getModel();
    rememberJumpOrigin(editor);
    const startPos = model.getPositionAt(start2);
    const endPos = model.getPositionAt(end);
    editor.setSelection(new monaco.Range(
      startPos.lineNumber,
      startPos.column,
      endPos.lineNumber,
      endPos.column
    ));
    editor.revealRangeInCenter(new monaco.Range(
      startPos.lineNumber,
      startPos.column,
      endPos.lineNumber,
      endPos.column
    ));
    editor.focus();
    window.focus();
  };
  if (lineParam) {
    const lineNumber = parseInt(lineParam);
    if (!isNaN(lineNumber)) {
      setTimeout(() => {
        editor.revealLineInCenter(lineNumber);
        editor.setPosition({ lineNumber, column: 1 });
        editor.focus();
      }, 500);
    }
  }
  editor.addAction({
    id: "copy-url",
    label: "Copy URL",
    contextMenuGroupId: "navigation",
    contextMenuOrder: 1.6,
    precondition: "editorTextFocus",
    run: (ed) => {
      const example = activeDoc.example;
      if (!example) {
        alert(t("Copy URL is only available for existing examples."));
        return;
      }
      const position = ed.getPosition();
      const url = new URL(window.location.href);
      url.searchParams.set("example", example);
      url.searchParams.delete("text");
      url.searchParams.set("line", position.lineNumber.toString());
      navigator.clipboard.writeText(url.toString()).then(() => {
        console.log("URL copied to clipboard:", url.toString());
      }).catch((err) => {
        console.error("Failed to copy URL:", err);
      });
    }
  });
  editor.addAction({
    id: "see-prolog",
    label: "See PROLOG",
    contextMenuGroupId: "navigation",
    contextMenuOrder: 1.5,
    run: async (ed) => {
      const position = ed.getPosition();
      const model = ed.getModel();
      const offset = model.getOffsetAt(position);
      adoptActiveAsProgram();
      if (!isLoaded) {
        await loadModule();
      }
      if (!sessionModule) {
        alert(t("Please wait for the module to load."));
        return;
      }
      try {
        const response = await fetch("/leapi", {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            token: "myToken123",
            operation: "getProlog",
            sessionModule,
            position: offset
          })
        });
        const data = await response.json();
        if (data.prolog) {
          showPrologPanel(data.prolog);
        } else if (data.error) {
          console.log("Prolog conversion error:", data.error);
        }
      } catch (err) {
        console.error("Failed to get PROLOG:", err);
      }
    }
  });
  editor.addAction({
    id: "documentation-for-this",
    label: t("Documentation for this"),
    contextMenuGroupId: "navigation",
    contextMenuOrder: 0.5,
    run: (ed) => {
      const query = docQueryAt(ed.getModel(), ed.getPosition(), ed.getSelection(), "le");
      if (query)
        openDocQuery(query);
    }
  });
  editor.addAction({
    id: "see-scasp",
    label: "See s(CASP)",
    contextMenuGroupId: "navigation",
    contextMenuOrder: 1.6,
    run: async (ed) => {
      adoptActiveAsProgram();
      if (!isLoaded) {
        await loadModule();
      }
      if (!sessionModule) {
        showModal(t("Please wait for the module to load."), "See s(CASP)");
        return;
      }
      try {
        const response = await fetch("/leapi", {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            token: "myToken123",
            operation: "getScasp",
            sessionModule,
            le: editor.getValue()
          })
        });
        const data = await response.json().catch(() => ({}));
        if (Array.isArray(data.problems)) {
          showRefusal(data);
        } else if (data.scasp !== void 0) {
          let content = data.scasp;
          if (Array.isArray(data.issues) && data.issues.length > 0) {
            const lines = data.issues.map((i) => `% [${i.kind}] ${i.message}`);
            content += "\n\n% ---- s(CASP) compile-time issues ----\n" + lines.join("\n");
          }
          showPrologPanel(content, "s(CASP) Equivalent");
        } else {
          showModal(data.error || t("The s(CASP) program could not be produced."), "See s(CASP)");
        }
      } catch (err) {
        console.error("Failed to get s(CASP):", err);
        showModal(`${t("The s(CASP) program could not be produced.")}

${err}`, "See s(CASP)");
      }
    }
  });
  editor.addAction({
    id: "le-toggle-line-comment",
    label: "Toggle Line Comment",
    keybindings: [monaco.KeyMod.CtrlCmd | monaco.KeyCode.Slash],
    contextMenuGroupId: "9_cutcopypaste",
    contextMenuOrder: 1,
    run: (ed) => {
      ed.getAction("editor.action.commentLine")?.run();
    }
  });
  editor.addAction({
    id: "le-toggle-block-comment",
    label: "Toggle Block Comment",
    keybindings: [monaco.KeyMod.Shift | monaco.KeyMod.Alt | monaco.KeyCode.KeyA],
    contextMenuGroupId: "9_cutcopypaste",
    contextMenuOrder: 1.1,
    run: (ed) => {
      ed.getAction("editor.action.blockComment")?.run();
    }
  });
  editor.addAction({
    id: "see-hierarchy",
    label: "See Types Hierarchy",
    contextMenuGroupId: "navigation",
    contextMenuOrder: 1.7,
    run: async (ed) => {
      adoptActiveAsProgram();
      if (!isLoaded) {
        await loadModule();
      }
      if (!sessionModule) {
        alert(t("Please wait for the module to load."));
        return;
      }
      const url = `hierarchy.html?sessionModule=${sessionModule}`;
      window.open(url, "_blank", "width=800,height=600");
    }
  });
  async function predicateAtCursor(ed, operation = "predicateAt") {
    adoptActiveAsProgram();
    if (!isLoaded) {
      await loadModule();
    }
    if (!sessionModule) {
      alert(t("Please wait for the module to load."));
      return null;
    }
    const model = ed.getModel();
    const position = ed.getPosition();
    try {
      const ask = () => fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          token: "myToken123",
          operation,
          sessionModule,
          position: model.getOffsetAt(position),
          line: model.getLineContent(position.lineNumber),
          // Where that line starts: a rule whose source range
          // begins on this line is a rule the cursor is on the
          // HEAD of, whatever words the conditions below share
          // with it (see on_head_line/3 in classic_web_api.pl).
          lineStart: model.getOffsetAt({ lineNumber: position.lineNumber, column: 1 })
        })
      }).then((r) => r.json());
      let data = await ask();
      if (data && data.session_expired) {
        isLoaded = false;
        if (!await loadModule())
          return null;
        data = await ask();
      }
      if (data.error) {
        console.log(operation + ":", data.error);
        return null;
      }
      return data;
    } catch (err) {
      console.error(operation + " failed:", err);
      return null;
    }
  }
  function ruleHeadLines(ed, data) {
    const model = ed.getModel();
    const lines = (data.rules || []).filter((r) => !isForeignOffset(r.start)).map((r) => model.getPositionAt(r.start).lineNumber);
    return [...new Set(lines)].sort((a, b) => a - b);
  }
  async function foldPredicateRules(ed, fold) {
    const data = await predicateAtCursor(ed);
    if (!data)
      return;
    const lines = ruleHeadLines(ed, data);
    if (lines.length === 0) {
      alert(t("No rules for") + ` "${data.le}"`);
      return;
    }
    const contrib = ed.getContribution("editor.contrib.folding");
    const foldingModel = contrib && await contrib.getFoldingModel();
    if (!foldingModel) {
      ed.trigger("le", fold ? "editor.fold" : "editor.unfold", { selectionLines: lines });
      return;
    }
    const toToggle = [];
    for (const line of lines) {
      const region = foldingModel.getRegionAtLine(line);
      if (region && region.isCollapsed !== fold)
        toToggle.push(region);
    }
    if (toToggle.length > 0)
      foldingModel.toggleCollapseState(toToggle);
  }
  editor.addAction({
    id: "le-fold-predicate-rules",
    label: t("Fold all rules for this predicate"),
    contextMenuGroupId: "navigation",
    contextMenuOrder: 1.9,
    run: (ed) => {
      foldPredicateRules(ed, true);
    }
  });
  editor.addAction({
    id: "le-unfold-predicate-rules",
    label: t("Unfold all rules for this predicate"),
    contextMenuGroupId: "navigation",
    contextMenuOrder: 2,
    run: (ed) => {
      foldPredicateRules(ed, false);
    }
  });
  const jumpHistory = [];
  const JUMP_HISTORY_MAX = 50;
  function rememberJumpOrigin(ed) {
    const position = ed.getPosition();
    if (!position)
      return;
    const last = jumpHistory[jumpHistory.length - 1];
    if (last && last.doc === activeDoc && last.lineNumber === position.lineNumber && last.column === position.column)
      return;
    jumpHistory.push({ lineNumber: position.lineNumber, column: position.column, doc: activeDoc });
    if (jumpHistory.length > JUMP_HISTORY_MAX)
      jumpHistory.shift();
  }
  function jumpToLine(ed, lineNumber, column = 1) {
    rememberJumpOrigin(ed);
    ed.revealLineInCenter(lineNumber);
    ed.setPosition({ lineNumber, column });
    ed.focus();
    const decorations = ed.deltaDecorations([], [{
      range: new monaco.Range(lineNumber, 1, lineNumber, 1),
      options: { isWholeLine: true, className: "le-definition-flash" }
    }]);
    setTimeout(() => ed.deltaDecorations(decorations, []), 1200);
  }
  function resourceNameAt(model, position) {
    if (!model || !position)
      return null;
    const lang = detectProgramLanguage(model.getValue());
    const phrases = (key) => [...kwPhrases(lang, key), ...kwPhrases("en", key)].filter(Boolean).map((p) => p.replace(/[.*+?^${}()|[\]\\]/g, "\\$&").replace(/\s+/g, "\\s+"));
    const includes = new RegExp(`(?:${[...phrases("resources_include"), ...phrases("scenarios_include"), ...phrases("facts_background_include")].join("|")})\\s*:`, "i");
    const extendsKw = new RegExp(`(?:${phrases("kb_open").join("|")})\\b.*?\\b(?:${phrases("kb_extends").join("|")})\\b`, "i");
    const line = model.getLineContent(position.lineNumber);
    const col = position.column - 1;
    let from = -1;
    const own = includes.exec(line) || extendsKw.exec(line);
    if (own) {
      from = own.index + own[0].length;
      if (col < from)
        return null;
    } else {
      for (let n = position.lineNumber - 1; n >= 1 && n >= position.lineNumber - 200; n--) {
        const l = model.getLineContent(n);
        if (/\.\s*(%.*)?$/.test(l) || l.trim() === "")
          return null;
        if (includes.test(l)) {
          from = 0;
          break;
        }
        if (/:\s*$/.test(l))
          return null;
      }
      if (from < 0)
        return null;
    }
    const text = line.replace(/%.*$/, "");
    let start2 = from;
    for (const part of text.slice(from).split(",")) {
      const end = start2 + part.length;
      if (col >= start2 && col <= end) {
        const name = part.trim().replace(/[.:]\s*$/, "").trim();
        return name && !/\s/.test(name) ? name : null;
      }
      start2 = end + 1;
    }
    return null;
  }
  async function openResourceNamed(name) {
    const doc = activeDoc;
    let data;
    try {
      const r = await fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          token: "myToken123",
          operation: "resourceAt",
          resource: name,
          source: doc.example || "",
          base: doc.baseUrl || ""
        })
      });
      data = await r.json();
    } catch (err) {
      data = { error: String(err) };
    }
    const open = window.leOpenResourceTab;
    if (data.kind === "example" && typeof open === "function") {
      await open({ resource: data.resource, resourceExample: data.example, resourceLine: 1 });
    } else if (data.kind === "text" && data.language === "le" && typeof open === "function") {
      await open({ resource: data.resource, resourceText: data.text, resourceUrl: data.url || "", resourceLine: 1 });
    } else if (data.kind === "text") {
      openSourceViewer(
        { document: data.resource, content: data.text, url: data.url || null },
        void 0,
        { source: doc.example || "", base: doc.baseUrl || "" }
      );
    } else {
      alert(`${t("Could not open the included resource")} ${name}: ${data.error || ""}`);
    }
  }
  editor.addAction({
    id: "le-show-definition",
    label: t("Show definition"),
    keybindings: [monaco.KeyCode.F12],
    contextMenuGroupId: "navigation",
    contextMenuOrder: 2.1,
    run: async (ed) => {
      const resource = resourceNameAt(ed.getModel(), ed.getPosition());
      if (resource) {
        await openResourceNamed(resource);
        return;
      }
      adoptActiveAsProgram();
      if (!isLoaded)
        await loadModule();
      const here = ed.getPosition();
      if (here && ed.getModel().getDecorationsInRange(new monaco.Range(here.lineNumber, here.column, here.lineNumber, here.column)).some((d) => d.options.description === "le-citation")) {
        await ed.getAction("le-show-original-text")?.run();
        return;
      }
      const data = await predicateAtCursor(ed);
      if (!data)
        return;
      const model = ed.getModel();
      const local = (data.rules || []).filter((r) => !isForeignOffset(r.start));
      const first = local.length > 0 ? local[0] : data.template && !isForeignOffset(data.template.start) ? data.template : data.rules && data.rules.length > 0 ? data.rules[0] : data.template;
      if (first && isForeignOffset(first.start)) {
        openIncludedResource(first);
        return;
      }
      const target = first ? first.start : null;
      if (target === null) {
        alert(t("No definition found for") + ` "${data.le}"`);
        return;
      }
      const pos = model.getPositionAt(target);
      jumpToLine(ed, pos.lineNumber, pos.column);
    }
  });
  const occurrencesModal = document.getElementById("occurrences-modal");
  const occurrencesList = document.getElementById("occurrences-list");
  const occurrencesSubtitle = document.getElementById("occurrences-subtitle");
  const closeOccurrences = () => {
    if (occurrencesModal)
      occurrencesModal.style.display = "none";
  };
  document.getElementById("occurrences-close")?.addEventListener("click", closeOccurrences);
  document.getElementById("occurrences-cancel")?.addEventListener("click", closeOccurrences);
  occurrencesModal?.addEventListener("click", (e) => {
    if (e.target === occurrencesModal)
      closeOccurrences();
  });
  function leWords(text) {
    return text.toLowerCase().split(/[^0-9a-zà-öø-ÿA-ZÀ-ÖØ-Þ_]+/).filter((w) => w.length > 0);
  }
  function occurrenceLine(model, occ) {
    const first = model.getPositionAt(occ.start).lineNumber;
    const last = Math.min(model.getPositionAt(occ.end).lineNumber, model.getLineCount());
    const searches = occ.kind === "condition" || occ.kind === "query";
    if (!searches || last <= first)
      return first;
    const words3 = leWords(occ.text || "");
    if (words3.length === 0)
      return first;
    let best = first, bestScore = 0;
    for (let line = first + 1; line <= last; line++) {
      const lineWords = new Set(leWords(model.getLineContent(line)));
      const score = words3.filter((w) => lineWords.has(w)).length;
      if (score > bestScore) {
        bestScore = score;
        best = line;
      }
    }
    return best;
  }
  const OCCURRENCE_KIND_LABELS = {
    template: "declaration",
    fact: "fact",
    head: "rule head",
    condition: "condition",
    scenario: "scenario fact",
    query: "query"
  };
  function showOccurrences(ed, data) {
    if (!occurrencesModal || !occurrencesList)
      return;
    const model = ed.getModel();
    const rows = [];
    const seen = /* @__PURE__ */ new Set();
    for (const occ of data.occurrences || []) {
      if (isForeignOffset(occ.start))
        continue;
      const line = occurrenceLine(model, occ);
      const key = `${line}|${occ.kind}|${occ.text}`;
      if (seen.has(key))
        continue;
      seen.add(key);
      rows.push({ occ, line });
    }
    rows.sort((a, b) => a.line - b.line);
    if (occurrencesSubtitle) {
      occurrencesSubtitle.textContent = `${data.le} \u2014 ` + t("{n} occurrence(s); click one to go to it").replace("{n}", String(rows.length));
    }
    occurrencesList.innerHTML = "";
    rows.forEach((row, index) => {
      const item = document.createElement("div");
      item.className = "occurrence-row";
      const kind = document.createElement("span");
      kind.className = "occurrence-kind";
      kind.textContent = t(OCCURRENCE_KIND_LABELS[row.occ.kind] || row.occ.kind);
      item.appendChild(kind);
      const lineNo = document.createElement("span");
      lineNo.className = "occurrence-line";
      lineNo.textContent = String(row.line);
      item.appendChild(lineNo);
      const text = document.createElement("span");
      text.className = "occurrence-text";
      text.textContent = model.getLineContent(row.line).trim() || row.occ.text || "";
      item.appendChild(text);
      if (row.occ.context) {
        const context = document.createElement("span");
        context.className = "occurrence-context";
        context.textContent = row.occ.context;
        item.appendChild(context);
      }
      item.addEventListener("click", () => {
        closeOccurrences();
        jumpToLine(ed, row.line);
      });
      occurrencesList.appendChild(item);
    });
    occurrencesModal.style.display = "flex";
  }
  document.addEventListener("keydown", (e) => {
    if (!occurrencesModal || occurrencesModal.style.display !== "flex")
      return;
    if (e.key === "Escape") {
      closeOccurrences();
      return;
    }
    if (!occurrencesList)
      return;
    const items = Array.from(occurrencesList.querySelectorAll(".occurrence-row"));
    if (items.length === 0)
      return;
    const current = items.findIndex((i) => i.classList.contains("selected"));
    if (e.key === "ArrowDown" || e.key === "ArrowUp") {
      e.preventDefault();
      const next = e.key === "ArrowDown" ? Math.min(current + 1, items.length - 1) : Math.max(current - 1, 0);
      items.forEach((i) => i.classList.remove("selected"));
      items[next < 0 ? 0 : next].classList.add("selected");
      items[next < 0 ? 0 : next].scrollIntoView({ block: "nearest" });
    } else if (e.key === "Enter" && current >= 0) {
      e.preventDefault();
      items[current].click();
    }
  });
  editor.addAction({
    id: "le-go-back",
    label: t("Go back (to where you jumped from)"),
    keybindings: [
      monaco.KeyMod.CtrlCmd | monaco.KeyCode.Minus,
      monaco.KeyMod.CtrlCmd | monaco.KeyMod.Alt | monaco.KeyCode.Minus
    ],
    contextMenuGroupId: "navigation",
    contextMenuOrder: 2.3,
    run: (ed) => {
      let target = jumpHistory.pop();
      while (target && !docs.includes(target.doc))
        target = jumpHistory.pop();
      if (!target)
        return;
      if (target.doc !== activeDoc)
        activateDoc(target.doc, false);
      const model = ed.getModel();
      const lineNumber = Math.min(target.lineNumber, model.getLineCount());
      ed.revealLineInCenter(lineNumber);
      ed.setPosition({ lineNumber, column: target.column });
      ed.focus();
    }
  });
  editor.addAction({
    id: "le-show-occurrences",
    label: t("Show occurrences"),
    keybindings: [monaco.KeyMod.Shift | monaco.KeyCode.F12],
    contextMenuGroupId: "navigation",
    contextMenuOrder: 2.2,
    run: async (ed) => {
      const data = await predicateAtCursor(ed, "predicateOccurrences");
      if (!data)
        return;
      if (!data.occurrences || data.occurrences.length === 0) {
        alert(t("No occurrences found for") + ` "${data.le}"`);
        return;
      }
      showOccurrences(ed, data);
    }
  });
  const CITATION = "le-citation";
  const citationDecorations = /* @__PURE__ */ new WeakMap();
  editor.onContextMenu(() => {
    if (activeDoc === panelDoc && !isLoaded && !isLoading)
      loadModule();
  });
  const setCitations = (model, spans) => {
    const decorations = spans.map(([start2, end]) => {
      const a = model.getPositionAt(start2);
      const b = model.getPositionAt(end);
      return {
        range: new monaco.Range(a.lineNumber, a.column, b.lineNumber, b.column),
        options: {
          description: CITATION,
          stickiness: monaco.editor.TrackedRangeStickiness.NeverGrowsWhenTypingAtEdges
        }
      };
    });
    citationDecorations.set(model, model.deltaDecorations(citationDecorations.get(model) || [], decorations));
  };
  const noOriginalText = t("This program keeps no original text: it cites no document whose text or address it gives, and it was not converted from another system's files (there is no sources folder beside it).");
  async function viewOriginalText(ed) {
    const model = ed.getModel();
    const position = ed.getPosition();
    const ctx = { source: panelDoc.example || "", base: panelDoc.baseUrl || "" };
    if (!model || !position || model.getLanguageId() !== "le") {
      messageDialog(t("View Original Text"), t("Place the cursor in a Logical English program first."));
      return;
    }
    adoptActiveAsProgram();
    if (!isLoaded)
      await loadModule();
    let data = null;
    if (sessionModule) {
      try {
        const response = await fetch("/leapi", {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            token: "myToken123",
            operation: "originalTextAt",
            sessionModule,
            position: model.getOffsetAt(position),
            line: model.getLineContent(position.lineNumber),
            lineStart: model.getOffsetAt({ lineNumber: position.lineNumber, column: 1 }),
            source: ctx.source,
            base: ctx.base
          })
        });
        data = await response.json();
      } catch (err) {
        console.error("originalTextAt failed:", err);
        data = null;
      }
    }
    if (!data || data.error) {
      if (!await showOriginals(panelDoc, t("The program could not be loaded, so no passage was looked for; these are its originals."))) {
        messageDialog(t("View Original Text"), noOriginalText);
      }
      return;
    }
    if (data.kind === "citation" || data.kind === "passage") {
      const p = data.provenance;
      const published = originalUrl(p);
      if (!p.text && published) {
        window.open(published, "_blank");
        return;
      }
      openSourceViewer(p, data.rule || void 0, ctx);
      return;
    }
    if (data.kind === "originals") {
      const note = t("No passage of the original was located for what is under the cursor: here is the original instead.");
      const files = data.files || [];
      const hinted = data.hinted || [];
      const pick = hinted.length === 1 ? files.filter((f) => f.text === hinted[0]) : files;
      showOriginalsList(pick.length > 0 ? pick : files, ctx, note);
      return;
    }
    messageDialog(t("View Original Text"), noOriginalText);
  }
  editor.addAction({
    // The id is the one "Show original text" had: Show definition and
    // other callers run it by that name.
    id: "le-show-original-text",
    label: t("View Original Text"),
    contextMenuGroupId: "navigation",
    contextMenuOrder: 2.25,
    run: (ed) => viewOriginalText(ed)
  });
  const prologPanel = document.getElementById("prolog-panel");
  const prologContent = document.getElementById("prolog-content");
  const prologClose = document.getElementById("prolog-panel-close");
  const prologHeader = document.getElementById("prolog-panel-header");
  const prologCopy = document.getElementById("prolog-copy");
  const prologTitle = document.getElementById("prolog-panel-title");
  const showPrologPanel = (content, title = "PROLOG Equivalent") => {
    prologTitle.textContent = t(title);
    prologContent.textContent = content;
    prologPanel.style.display = "flex";
  };
  prologClose.onclick = () => {
    prologPanel.style.display = "none";
  };
  prologCopy.onclick = () => {
    navigator.clipboard.writeText(prologContent.textContent || "");
    const originalText = prologCopy.textContent;
    prologCopy.textContent = t("Copied!");
    setTimeout(() => {
      prologCopy.textContent = originalText;
    }, 2e3);
  };
  let isDraggingProlog = false;
  let prologStartX, prologStartY;
  let prologStartLeft, prologStartTop;
  prologHeader.onmousedown = (e) => {
    isDraggingProlog = true;
    prologStartX = e.clientX;
    prologStartY = e.clientY;
    prologStartLeft = prologPanel.offsetLeft;
    prologStartTop = prologPanel.offsetTop;
    document.body.style.userSelect = "none";
  };
  document.addEventListener("mousemove", (e) => {
    if (!isDraggingProlog)
      return;
    const dx = e.clientX - prologStartX;
    const dy = e.clientY - prologStartY;
    prologPanel.style.left = `${prologStartLeft + dx}px`;
    prologPanel.style.top = `${prologStartTop + dy}px`;
    prologPanel.style.right = "auto";
  });
  document.addEventListener("mouseup", () => {
    isDraggingProlog = false;
    document.body.style.userSelect = "auto";
  });
  const menuSave = document.getElementById("menu-save");
  const menuSaveAs = document.getElementById("menu-save-as");
  if (!("showSaveFilePicker" in window) && menuSaveAs) {
    menuSaveAs.textContent = t("Download");
  }
  const updateSaveMenu = () => {
    if (menuSave) {
      menuSave.style.display = activeDoc.fileHandle ? "block" : "none";
    }
  };
  const newDocumentText = () => uiLang() === "en" ? "" : targetLanguageStatement() + "\n\n";
  document.getElementById("menu-new")?.addEventListener("click", () => {
    newTab();
  });
  const urlModal = document.getElementById("new-from-url-modal");
  const urlInput = document.getElementById("new-from-url-input");
  const urlError = document.getElementById("new-from-url-error");
  const urlLoadBtn = document.getElementById("new-from-url-load");
  const closeUrlModal = () => {
    if (urlModal)
      urlModal.style.display = "none";
  };
  const showUrlError = (msg) => {
    if (urlError) {
      urlError.textContent = msg;
      urlError.style.display = "block";
    }
  };
  document.getElementById("menu-new-from-url")?.addEventListener("click", () => {
    if (urlError)
      urlError.style.display = "none";
    if (urlModal)
      urlModal.style.display = "flex";
    urlInput?.focus();
    urlInput?.select();
  });
  document.getElementById("new-from-url-close")?.addEventListener("click", closeUrlModal);
  document.getElementById("new-from-url-cancel")?.addEventListener("click", closeUrlModal);
  const QR_URL_MAX = 1500;
  const qrModal = document.getElementById("qr-modal");
  const closeQrModal = () => {
    if (qrModal)
      qrModal.style.display = "none";
  };
  document.getElementById("qr-modal-close")?.addEventListener("click", closeQrModal);
  qrModal?.addEventListener("click", (e) => {
    if (e.target === qrModal)
      closeQrModal();
  });
  document.getElementById("qr-copy-url")?.addEventListener("click", () => {
    const u = document.getElementById("qr-url")?.textContent || "";
    if (u)
      navigator.clipboard.writeText(u);
  });
  document.getElementById("menu-qr-code")?.addEventListener("click", async () => {
    const url = await buildShareUrl(programText());
    if (url.length > QR_URL_MAX) {
      showModal(
        t("The URL is too long for a QR code ({n} characters; the limit is {max}). Shorten the program, or save it as a server example and share its example URL instead.").replace("{n}", String(url.length)).replace("{max}", String(QR_URL_MAX)),
        t("QR code")
      );
      return;
    }
    const qr = qrcode_default(0, "M");
    qr.addData(url);
    qr.make();
    document.getElementById("qr-image").src = qr.createDataURL(4, 8);
    const urlEl = document.getElementById("qr-url");
    if (urlEl)
      urlEl.textContent = url;
    if (qrModal)
      qrModal.style.display = "flex";
  });
  const loadFromUrl = async () => {
    const raw = (urlInput?.value || "").trim();
    if (!raw) {
      showUrlError("Please enter a URL.");
      return;
    }
    let url;
    try {
      url = new URL(raw);
    } catch {
      showUrlError("That is not a valid URL.");
      return;
    }
    const prevLabel = urlLoadBtn.textContent;
    urlLoadBtn.disabled = true;
    urlLoadBtn.textContent = t("Loading\u2026");
    if (urlError)
      urlError.style.display = "none";
    try {
      const resp = await fetch(raw, { redirect: "follow" });
      if (!resp.ok)
        throw new Error(`server returned ${resp.status} ${resp.statusText}`);
      const content = await resp.text();
      const seg = url.pathname.split("/").filter(Boolean).pop() || "document.le";
      await openDocument(content, {
        fileName: /\.[A-Za-z0-9]+$/.test(seg) ? seg : seg + ".le",
        // remote: no local write-back handle. Base = the URL up to its
        // last '/', so relative includes resolve.
        baseUrl: raw.slice(0, raw.length - url.pathname.split("/").pop().length)
      });
      closeUrlModal();
    } catch (err) {
      showUrlError(
        `Could not fetch the URL: ${err.message}. If it is on another site, that site must allow cross-origin requests (CORS).`
      );
    } finally {
      urlLoadBtn.disabled = false;
      urlLoadBtn.textContent = prevLabel;
    }
  };
  urlLoadBtn?.addEventListener("click", loadFromUrl);
  urlInput?.addEventListener("keydown", (e) => {
    if (e.key === "Enter") {
      e.preventDefault();
      loadFromUrl();
    }
  });
  const fileInput = document.getElementById("file-input");
  let importFormats = null;
  const loadImportFormats = async () => {
    if (importFormats)
      return importFormats;
    try {
      const r = await fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ token: "myToken123", operation: "importFormats" })
      });
      importFormats = (await r.json()).formats || [];
    } catch {
      importFormats = [];
    }
    return importFormats;
  };
  const isLeFile = (name) => /\.le$/i.test(name);
  const isBinaryUpload = (name) => /\.(zip|xlsx|xlsm|xls|ods|docx)$/i.test(name);
  const toBase64 = (buf) => {
    const bytes = new Uint8Array(buf);
    let bin = "";
    for (let i = 0; i < bytes.length; i += 32768) {
      bin += String.fromCharCode.apply(null, Array.from(bytes.subarray(i, i + 32768)));
    }
    return btoa(bin);
  };
  const estimateImportSeconds = (file) => {
    const ext = (file.name.match(/\.([^.]+)$/) || [])[1]?.toLowerCase() || "";
    const kb = file.size / 1024;
    const secs = (importFormats || []).filter((f) => f.extensions.includes(ext) && typeof f.fixedSeconds === "number").map((f) => (f.fixedSeconds || 0) + (f.secondsPerKB || 0) * kb);
    return secs.length ? Math.max(...secs) : null;
  };
  const durationText = (secs) => secs < 90 ? t("{n} seconds").replace("{n}", String(Math.max(1, Math.round(secs)))) : t("{n} minutes").replace("{n}", String(Math.round(secs / 60)));
  const SLOW_IMPORT = 4;
  const showImportProgress = (file, estimate, onCancel) => {
    document.getElementById("import-progress")?.remove();
    const box = document.createElement("div");
    box.id = "import-progress";
    box.style.cssText = "position:fixed;top:70px;right:16px;max-width:460px;z-index:3001;background:var(--menu-bg,#eee);color:inherit;border:1px solid #888;border-radius:6px;padding:10px 12px;font-size:12px;box-shadow:0 2px 8px rgba(0,0,0,.3)";
    const text = document.createElement("div");
    const elapsed = document.createElement("div");
    elapsed.style.cssText = "margin-top:4px;opacity:.8";
    const slow = estimate !== null && estimate > SLOW_IMPORT;
    text.textContent = slow ? t("Translating {file}: this takes about {time}. You can cancel it.").replace("{file}", file.name).replace("{time}", durationText(estimate)) : t("Translating {file} takes longer than expected. You can cancel it.").replace("{file}", file.name);
    const cancel = document.createElement("button");
    cancel.id = "import-progress-cancel";
    cancel.textContent = t("Cancel");
    cancel.style.cssText = "margin-top:8px";
    cancel.onclick = () => {
      onCancel();
      box.remove();
    };
    box.append(text, elapsed, cancel);
    document.body.appendChild(box);
    const started = Date.now();
    const tick = () => {
      if (!box.isConnected)
        return;
      elapsed.textContent = `${t("Time so far:")} ${durationText((Date.now() - started) / 1e3 + (slow ? 0 : SLOW_IMPORT))}`;
      setTimeout(tick, 1e3);
    };
    tick();
    return box;
  };
  const importForeignFile = async (file) => {
    const importId = `imp${Date.now().toString(36)}${Math.random().toString(36).slice(2, 8)}`;
    const body = { token: "myToken123", operation: "importForeign", name: file.name, importId };
    if (isBinaryUpload(file.name))
      body.base64 = toBase64(await file.arrayBuffer());
    else
      body.text = await file.text();
    await loadImportFormats();
    const estimate = estimateImportSeconds(file);
    const controller = new AbortController();
    let cancelled = false;
    const cancelImport = () => {
      cancelled = true;
      controller.abort();
      fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ token: "myToken123", operation: "cancelImport", importId })
      }).catch(() => {
      });
      showImportReport([`${file.name}: ${t("The translation was cancelled.")}`]);
    };
    let progress = null;
    const slowTimer = estimate !== null && estimate > SLOW_IMPORT ? (progress = showImportProgress(file, estimate, cancelImport), null) : setTimeout(() => {
      progress = showImportProgress(file, null, cancelImport);
    }, SLOW_IMPORT * 1e3);
    document.body.style.cursor = "progress";
    try {
      const r = await fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(body),
        signal: controller.signal
      });
      const data = await r.json();
      if (cancelled)
        return;
      if (data.error || !data.document) {
        alert(`${t("Could not open")} ${file.name}: ${data.error || t("no answer from the server")}`);
        return;
      }
      const example = String(data.source);
      await openDocument(data.document, { fileName: String(data.fileName), example });
      const todos = (String(data.document).match(/^\s*%\s*TODO\b/gm) || []).length;
      const lines = [
        data.importer ? `${file.name} \u2014 ${t("translated from")} ${data.importer}.` : `${file.name}`,
        todos ? `${todos} ${t("fragment(s) could not be translated: they are in the program as TODO comments.")}` : t("Everything was translated."),
        ...(data.notes || []).slice(0, 12).map((n) => "\u2022 " + n)
      ];
      const links = data.links || [];
      showImportReport(lines, data.ledger ? () => showLedger({ example }) : void 0, links);
    } catch (err) {
      if (!cancelled)
        alert(`${t("Could not open")} ${file.name}: ${err.message}`);
    } finally {
      if (slowTimer)
        clearTimeout(slowTimer);
      progress?.remove();
      document.body.style.cursor = "";
    }
  };
  const showImportReport = (lines, openLedger, links = []) => {
    document.getElementById("import-report")?.remove();
    const box = document.createElement("div");
    box.id = "import-report";
    box.title = t("What the translator did. The program is open in a new tab; save it with File > Save As.");
    box.style.cssText = "position:fixed;top:70px;right:16px;max-width:520px;z-index:3000;background:var(--menu-bg,#eee);color:inherit;border:1px solid #888;border-radius:6px;padding:10px 30px 10px 12px;font-size:12px;box-shadow:0 2px 8px rgba(0,0,0,.3);white-space:pre-wrap";
    box.textContent = lines.join("\n");
    if (openLedger) {
      const link = document.createElement("a");
      link.id = "import-report-ledger";
      link.href = "#";
      link.textContent = t("Open the ledger");
      link.title = t("The ledger says, for each element of the source, whether it was translated with its meaning unchanged, with a change of meaning (and why), or not at all. File > Show the Ledger opens it later.");
      link.style.cssText = "display:block;margin-top:6px";
      link.onclick = (e) => {
        e.preventDefault();
        openLedger();
      };
      box.appendChild(link);
    }
    for (const l of links) {
      if (!l.url.startsWith("/"))
        continue;
      const a = document.createElement("a");
      a.className = "import-report-link";
      a.href = l.url;
      a.target = "_blank";
      a.textContent = l.title;
      a.style.cssText = "display:block;margin-top:6px";
      box.appendChild(a);
    }
    const close = document.createElement("span");
    close.textContent = "\xD7";
    close.title = t("Close");
    close.style.cssText = "position:absolute;top:4px;right:10px;cursor:pointer;font-size:16px";
    close.onclick = () => box.remove();
    box.appendChild(close);
    document.body.appendChild(box);
  };
  const openPickedFile = async (file, handle) => {
    if (isLeFile(file.name)) {
      await openDocument(await file.text(), handle ? { fileName: file.name, fileHandle: handle } : { fileName: file.name });
    } else {
      await importForeignFile(file);
    }
  };
  const pickAndOpen = async (onlyForeign) => {
    const formats = await loadImportFormats();
    const foreign = Array.from(new Set(formats.flatMap((f) => f.extensions.map((e) => "." + e))));
    if (onlyForeign && foreign.length === 0) {
      alert(t("This server has no translator from another system."));
      return;
    }
    if (fileInput)
      fileInput.accept = (onlyForeign ? foreign : [".le", ...foreign]).join(",");
    if ("showOpenFilePicker" in window) {
      try {
        const types = onlyForeign ? [] : [{
          description: "Logical English File",
          accept: { "text/plain": [".le"] }
        }];
        for (const f of formats) {
          types.push({
            description: `${f.title} \u2014 ${t("translated on opening")}`,
            accept: { "application/octet-stream": f.extensions.map((e) => "." + e) }
          });
        }
        const [handle] = await window.showOpenFilePicker({ types, multiple: false });
        const file = await handle.getFile();
        await openPickedFile(file, isLeFile(file.name) ? handle : void 0);
        return;
      } catch (err) {
        if (err.name === "AbortError")
          return;
        console.error("File System Access API failed, falling back to input", err);
      }
    }
    fileInput?.click();
  };
  document.getElementById("menu-open")?.addEventListener("click", () => pickAndOpen(false));
  document.getElementById("menu-import")?.addEventListener("click", () => pickAndOpen(true));
  loadImportFormats().then((formats) => {
    const item = document.getElementById("menu-import");
    if (!item)
      return;
    if (formats.length === 0) {
      item.style.display = "none";
      return;
    }
    item.title = `${item.title} (${formats.map((f) => f.title).join(", ")})`;
  });
  async function showOriginals(doc, note) {
    let files = [];
    try {
      const r = await fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          token: "myToken123",
          operation: "originals",
          source: doc.example || "",
          base: doc.baseUrl || ""
        })
      });
      files = (await r.json()).files || [];
    } catch {
      files = [];
    }
    const ctx = { source: doc.example || "", base: doc.baseUrl || "" };
    if (files.length === 0) {
      if (!note)
        alert(t("No original is kept for this program: it was not converted from another system's files (there is no sources folder beside it)."));
      return false;
    }
    showOriginalsList(files.map((f) => ({ document: f.replace(/^sources\//, ""), text: f })), ctx, note);
    return true;
  }
  function showOriginalsList(files, ctx, note) {
    const open = (f) => openSourceViewer({ document: f.document, text: f.text, note: note || null }, void 0, ctx);
    if (files.length === 1) {
      open(files[0]);
      return;
    }
    document.getElementById("originals-list")?.remove();
    const overlay = document.createElement("div");
    overlay.id = "originals-list";
    overlay.style.cssText = "position:fixed;inset:0;background:rgba(0,0,0,.5);z-index:3000;display:flex;align-items:center;justify-content:center";
    const box = document.createElement("div");
    box.style.cssText = "background:var(--menu-bg,#eee);color:inherit;border-radius:6px;padding:12px 16px;max-width:720px;max-height:80vh;overflow:auto;font-size:13px";
    const h = document.createElement("h3");
    h.textContent = t("The original files this program was converted from");
    h.style.marginTop = "0";
    box.appendChild(h);
    if (note) {
      const p = document.createElement("p");
      p.className = "originals-note";
      p.textContent = note;
      box.appendChild(p);
    }
    for (const f of files) {
      const row = document.createElement("div");
      row.textContent = f.document;
      row.title = t("Open it in the source viewer");
      row.style.cssText = "cursor:pointer;padding:3px 4px;font-family:monospace";
      row.onmouseenter = () => {
        row.style.background = "rgba(128,128,128,.25)";
      };
      row.onmouseleave = () => {
        row.style.background = "";
      };
      row.onclick = () => {
        overlay.remove();
        open(f);
      };
      box.appendChild(row);
    }
    overlay.appendChild(box);
    overlay.onclick = (e) => {
      if (e.target === overlay)
        overlay.remove();
    };
    document.body.appendChild(overlay);
  }
  function messageDialog(title, message) {
    document.getElementById("message-dialog")?.remove();
    const overlay = document.createElement("div");
    overlay.id = "message-dialog";
    overlay.style.cssText = "position:fixed;inset:0;background:rgba(0,0,0,.5);z-index:3000;display:flex;align-items:center;justify-content:center";
    const box = document.createElement("div");
    box.setAttribute("role", "dialog");
    box.style.cssText = "background:var(--menu-bg,#eee);color:inherit;border-radius:6px;padding:12px 16px;max-width:560px;font-size:13px";
    const h = document.createElement("h3");
    h.textContent = title;
    h.style.marginTop = "0";
    const p = document.createElement("p");
    p.className = "message-dialog-text";
    p.textContent = message;
    const actions = document.createElement("div");
    actions.style.cssText = "display:flex;justify-content:flex-end";
    const close = document.createElement("button");
    close.textContent = t("Close");
    const done = () => {
      overlay.remove();
      document.removeEventListener("keydown", onKey);
    };
    const onKey = (e) => {
      if (e.key === "Escape")
        done();
    };
    close.onclick = done;
    actions.appendChild(close);
    box.append(h, p, actions);
    overlay.appendChild(box);
    overlay.onclick = (e) => {
      if (e.target === overlay)
        done();
    };
    document.addEventListener("keydown", onKey);
    document.body.appendChild(overlay);
    close.focus();
  }
  async function showLedger(doc) {
    let md = null, fileName = "ledger.md";
    try {
      const r = await fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ token: "myToken123", operation: "ledger", source: doc?.example || "" })
      });
      const data = await r.json();
      if (typeof data.markdown === "string") {
        md = data.markdown;
        fileName = String(data.fileName || fileName);
      }
    } catch {
      md = null;
    }
    if (md === null) {
      messageDialog(t("Show the Ledger"), t("This program has no ledger: it was not translated from another system, or the translation was made more than a day ago and was not saved with its ledger."));
      return;
    }
    const text = md;
    document.getElementById("ledger-dialog")?.remove();
    const overlay = document.createElement("div");
    overlay.id = "ledger-dialog";
    overlay.style.cssText = "position:fixed;inset:0;background:rgba(0,0,0,.5);z-index:3000;display:flex;align-items:center;justify-content:center";
    const box = document.createElement("div");
    box.setAttribute("role", "dialog");
    box.style.cssText = "background:var(--menu-bg,#eee);color:inherit;border-radius:6px;padding:12px 16px;width:min(1000px,94vw);max-height:86vh;display:flex;flex-direction:column;font-size:13px";
    const body = document.createElement("div");
    body.className = "ledger-body";
    body.style.cssText = "overflow:auto;flex:1";
    const markedLib = window.marked;
    const parse = markedLib && (typeof markedLib.parse === "function" ? markedLib.parse.bind(markedLib) : typeof markedLib === "function" ? markedLib : null);
    if (parse) {
      body.innerHTML = parse(text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;"));
      body.querySelectorAll("a").forEach((a) => {
        if (!/^https?:/i.test(a.getAttribute("href") || ""))
          a.removeAttribute("href");
        else
          a.target = "_blank";
      });
      body.querySelectorAll("table").forEach((tb) => {
        tb.style.borderCollapse = "collapse";
        tb.querySelectorAll("td, th").forEach((c) => {
          c.style.cssText = "border:1px solid #999;padding:2px 6px;vertical-align:top";
        });
      });
    } else {
      body.style.whiteSpace = "pre-wrap";
      body.style.fontFamily = "monospace";
      body.textContent = text;
    }
    const actions = document.createElement("div");
    actions.style.cssText = "display:flex;justify-content:flex-end;gap:8px;margin-top:8px";
    const save = document.createElement("button");
    save.textContent = t("Save the Ledger");
    save.title = t("Save the ledger as a file on your computer, beside the program");
    save.onclick = () => {
      const a = document.createElement("a");
      a.href = URL.createObjectURL(new Blob([text], { type: "text/markdown" }));
      a.download = fileName;
      a.click();
      setTimeout(() => URL.revokeObjectURL(a.href), 1e3);
    };
    const close = document.createElement("button");
    close.textContent = t("Close");
    const done = () => {
      overlay.remove();
      document.removeEventListener("keydown", onKey);
    };
    const onKey = (e) => {
      if (e.key === "Escape")
        done();
    };
    close.onclick = done;
    actions.append(save, close);
    box.append(body, actions);
    overlay.appendChild(box);
    overlay.onclick = (e) => {
      if (e.target === overlay)
        done();
    };
    document.addEventListener("keydown", onKey);
    document.body.appendChild(overlay);
    close.focus();
  }
  async function readableDocumentDialog(doc) {
    if (!doc)
      return;
    const { overlay, box } = overlayBox("readable-dialog", t("Save as a Readable Document"));
    const intro = document.createElement("p");
    intro.textContent = t("A document of the program for a person to read without the editor: every statement exactly as written, with contents, links from each sentence to where it is defined, and an index of the templates.");
    intro.style.maxWidth = "60ch";
    box.appendChild(intro);
    const row = (label, control) => {
      const l = document.createElement("label");
      l.style.cssText = "display:flex;gap:8px;align-items:center;margin:6px 0";
      const span = document.createElement("span");
      span.textContent = label;
      span.style.minWidth = "7em";
      l.append(span, control);
      box.appendChild(l);
      return l;
    };
    const select = (options) => {
      const sel = document.createElement("select");
      for (const [v, txt] of options) {
        const o = document.createElement("option");
        o.value = v;
        o.textContent = txt;
        sel.appendChild(o);
      }
      return sel;
    };
    const format = select([
      ["html", t("Web page (HTML)")],
      ["pdf", t("PDF (printed from the browser)")],
      ["docx", t("Word (.docx)")],
      ["md", t("Markdown")]
    ]);
    row(t("Format"), format);
    const style = select([
      ["plain", t("Plain")],
      ["compact", t("Compact")],
      ["legal", t("Legal")],
      ["cute", t("Colourful")],
      ["editor", t("Editor colours")]
    ]);
    const styleRow = row(t("Style"), style);
    style.title = t("How the web page looks when it opens. The page has a menu to change the style.");
    const comments = document.createElement("input");
    comments.type = "checkbox";
    row(t("Comments"), comments).append(document.createTextNode(t("Include the comments of the program")));
    const note = document.createElement("p");
    note.textContent = t("The comments are the author's notes and can be private, so they are left out unless you include them. A comment that starts with Copyright, Licence or Disclaimer is a notice: it is always kept, at the start of the document.");
    note.style.cssText = "max-width:60ch;opacity:.8;font-size:12px";
    box.appendChild(note);
    const status = document.createElement("div");
    status.style.cssText = "min-height:1.4em;margin:4px 0";
    box.appendChild(status);
    const bar = document.createElement("div");
    bar.style.cssText = "display:flex;gap:8px;justify-content:flex-end;margin-top:8px";
    const openBtn = document.createElement("button");
    openBtn.textContent = t("Open");
    openBtn.title = t("Open the document in a new tab of the browser");
    const saveBtn = document.createElement("button");
    saveBtn.textContent = t("Save\u2026");
    saveBtn.title = t("Save the document as a file on your computer");
    const linkBtn = document.createElement("button");
    linkBtn.textContent = t("Copy link");
    const wasm = !!window.LE_WASM_CONFIG;
    const readableUrl = () => {
      const q = new URLSearchParams({ format: format.value });
      if (format.value === "html" || format.value === "pdf")
        q.set("style", style.value);
      if (comments.checked)
        q.set("comments", "true");
      return `${location.origin}/readable/${encodeURI(doc.example)}?${q.toString()}`;
    };
    linkBtn.onclick = async () => {
      const url = readableUrl();
      let copied = true;
      try {
        await navigator.clipboard.writeText(url);
      } catch {
        copied = false;
      }
      const who = t("The link opens the document only for people who are signed in to this server; anybody else is asked to sign in first.");
      const edited = doc.dirty ? " " + t("It shows the program as the server keeps it, without your unsaved changes.") : "";
      status.textContent = (copied ? t("Link copied.") + " " : url + " \u2014 ") + who + edited;
    };
    bar.append(linkBtn);
    const cancel = document.createElement("button");
    cancel.textContent = t("Cancel");
    cancel.onclick = () => overlay.remove();
    bar.append(openBtn, saveBtn, cancel);
    box.appendChild(bar);
    const sync = () => {
      const web = format.value === "html" || format.value === "pdf";
      styleRow.style.opacity = web ? "1" : ".5";
      style.disabled = !web;
      openBtn.disabled = !web;
      saveBtn.disabled = format.value === "pdf";
      linkBtn.disabled = wasm || !doc.example;
      linkBtn.title = wasm ? t("This version of the editor runs in the browser and has no server, so a document has no address to share.") : !doc.example ? t("Only a program that the server keeps has a link: open the program from the server's examples.") : t("Copy the address of this document, to send to somebody. It opens only for people who are signed in to this server.");
      status.textContent = format.value === "pdf" ? t('The document opens in a new tab with the print dialog: choose "Save as PDF" there.') : "";
    };
    format.onchange = sync;
    sync();
    const make = async () => {
      status.textContent = t("Making the document\u2026");
      const busy = (on) => {
        for (const el of [document.body, overlay, box])
          el.style.cursor = on ? "wait" : "";
        for (const b of [openBtn, saveBtn, cancel, linkBtn])
          b.disabled = on;
        if (!on)
          sync();
      };
      busy(true);
      let data;
      try {
        const linkBase = window.LE_WASM_CONFIG ? null : location.origin;
        data = await leRequest("readableDocument", doc, {
          text: doc.model.getValue(),
          fileName: doc.fileName || "",
          format: format.value,
          style: style.value,
          comments: comments.checked,
          linkBase
        });
      } catch {
        data = { error: t("The server did not answer, so the document was not made. Try again.") };
      } finally {
        busy(false);
      }
      if (!data || data.error) {
        status.textContent = String(data?.error ?? "");
        return null;
      }
      status.textContent = "";
      let blob;
      if (data.encoding === "base64") {
        const bin = atob(data.content);
        const bytes = new Uint8Array(bin.length);
        for (let i = 0; i < bin.length; i++)
          bytes[i] = bin.charCodeAt(i);
        blob = new Blob([bytes], { type: data.mime });
      } else {
        blob = new Blob([data.content], { type: data.mime });
      }
      return { blob, fileName: String(data.fileName || "program.html") };
    };
    openBtn.onclick = async () => {
      const w = window.open("", "_blank");
      const r = await make();
      if (!r) {
        w?.close();
        return;
      }
      const url = URL.createObjectURL(r.blob);
      if (w)
        w.location.href = url;
      else
        window.open(url, "_blank");
      setTimeout(() => URL.revokeObjectURL(url), 6e4);
      overlay.remove();
    };
    saveBtn.onclick = async () => {
      const r = await make();
      if (!r)
        return;
      const a = document.createElement("a");
      a.href = URL.createObjectURL(r.blob);
      a.download = r.fileName;
      a.click();
      setTimeout(() => URL.revokeObjectURL(a.href), 1e3);
      overlay.remove();
    };
    format.focus();
  }
  document.getElementById("menu-readable")?.addEventListener("click", () => {
    readableDocumentDialog(activeDoc);
  });
  document.getElementById("menu-show-ledger")?.addEventListener("click", () => {
    showLedger(activeDoc);
  });
  document.getElementById("menu-show-original")?.addEventListener("click", () => {
    showOriginals(activeDoc);
  });
  document.getElementById("menu-view-original-text")?.addEventListener("click", () => viewOriginalText(editor));
  const leRequest = async (operation, doc, extra = {}) => {
    const r = await fetch("/leapi", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        token: "myToken123",
        operation,
        le: doc.model.getValue(),
        source: doc.example || "",
        base: doc.baseUrl || "",
        ...extra
      })
    });
    return r.json();
  };
  const overlayBox = (id, title) => {
    document.getElementById(id)?.remove();
    const overlay = document.createElement("div");
    overlay.id = id;
    overlay.style.cssText = "position:fixed;inset:0;background:rgba(0,0,0,.5);z-index:3000;display:flex;align-items:center;justify-content:center";
    const box = document.createElement("div");
    box.style.cssText = "background:var(--menu-bg,#eee);color:inherit;border-radius:6px;padding:12px 16px;width:min(900px,92vw);max-height:86vh;overflow:auto;font-size:13px;position:relative";
    const h = document.createElement("h3");
    h.textContent = title;
    h.style.marginTop = "0";
    box.appendChild(h);
    const close = document.createElement("span");
    close.textContent = "\xD7";
    close.title = t("Close");
    close.style.cssText = "position:absolute;top:6px;right:12px;cursor:pointer;font-size:18px";
    close.onclick = () => overlay.remove();
    box.appendChild(close);
    overlay.appendChild(box);
    overlay.onclick = (e) => {
      if (e.target === overlay)
        overlay.remove();
    };
    document.body.appendChild(overlay);
    return { overlay, box };
  };
  const showExported = (data) => {
    const { box } = overlayBox("export-result", `${t("Exported as")} ${data.exporter}`);
    for (const n of data.notes || []) {
      const p = document.createElement("div");
      p.textContent = "\u2022 " + n;
      p.style.margin = "2px 0";
      box.appendChild(p);
    }
    const bar = document.createElement("div");
    bar.style.cssText = "display:flex;gap:8px;flex-wrap:wrap;margin:8px 0";
    const button = (label, tip, act) => {
      const b = document.createElement("button");
      b.textContent = label;
      b.title = tip;
      b.onclick = act;
      bar.appendChild(b);
      return b;
    };
    button(t("Copy"), t("Copy the exported text to the clipboard"), () => navigator.clipboard.writeText(data.document));
    button(t("Save\u2026"), t("Save the exported text as a file"), () => {
      const a = document.createElement("a");
      a.href = URL.createObjectURL(new Blob([data.document], { type: "text/plain" }));
      a.download = data.fileName || "exported.txt";
      a.click();
      setTimeout(() => URL.revokeObjectURL(a.href), 1e3);
    });
    for (const l of data.links || []) {
      const b = button(l.title, `${t("Open in a new tab")}: ${l.url.slice(0, 120)}`, () => window.open(l.url, "_blank", "noopener"));
      b.className = "export-link";
    }
    box.appendChild(bar);
    const pre = document.createElement("pre");
    pre.id = "export-text";
    pre.textContent = data.document;
    pre.style.cssText = "white-space:pre-wrap;word-break:break-all;font-size:12px;background:rgba(128,128,128,.12);padding:8px;border-radius:4px;max-height:60vh;overflow:auto";
    box.appendChild(pre);
  };
  const showRefusal = (data, retry) => {
    const { overlay, box } = overlayBox("export-refused", `${t("Not translated to")} ${data.exporter}`);
    const p = document.createElement("p");
    p.textContent = data.error;
    box.appendChild(p);
    const list = document.createElement("ul");
    list.id = "export-problems";
    for (const pr of data.problems || []) {
      const li = document.createElement("li");
      li.style.margin = "4px 0";
      if (pr.line) {
        const a = document.createElement("a");
        a.href = "#";
        a.className = "export-problem-line";
        a.textContent = `${t("line")} ${pr.line}`;
        a.title = t("Go to this line");
        a.onclick = (e) => {
          e.preventDefault();
          overlay.remove();
          editor.revealLineInCenter(pr.line);
          editor.setPosition({ lineNumber: pr.line, column: 1 });
          editor.focus();
        };
        li.appendChild(a);
        li.appendChild(document.createTextNode(" \u2014 "));
      }
      li.appendChild(document.createTextNode(pr.message));
      if (pr.text) {
        const q = document.createElement("pre");
        q.textContent = pr.text;
        q.style.cssText = "white-space:pre-wrap;font-size:12px;margin:2px 0 0;background:rgba(128,128,128,.12);padding:2px 6px;border-radius:3px";
        li.appendChild(q);
      }
      list.appendChild(li);
    }
    box.appendChild(list);
    const note = document.createElement("p");
    note.style.cssText = "opacity:.75;font-size:12px";
    note.textContent = data.partial_impossible || t("Write anyway writes the parts that can be translated. Each part that cannot be translated, and each part that uses one, is added at the end as a comment, with its line and the reason.");
    box.appendChild(note);
    if (retry && !data.partial_impossible) {
      const b = document.createElement("button");
      b.textContent = t("Write anyway, with residues");
      b.onclick = () => {
        overlay.remove();
        retry();
      };
      box.appendChild(b);
    }
  };
  const runExport = async (doc, id, partial = false) => {
    document.body.style.cursor = "progress";
    try {
      const data = await leRequest("exportForeign", doc, partial ? { exporter: id, partial: true } : { exporter: id });
      if (Array.isArray(data.problems)) {
        showRefusal(data, partial ? void 0 : () => runExport(doc, id, true));
        return;
      }
      if (data.error || typeof data.document !== "string") {
        alert(`${t("Could not export")}: ${data.error || t("no answer from the server")}`);
        return;
      }
      showExported(data);
    } catch (err) {
      alert(`${t("Could not export")}: ${err.message}`);
    } finally {
      document.body.style.cursor = "";
    }
  };
  async function exportToAnotherSystem(doc) {
    let formats = [];
    document.body.style.cursor = "progress";
    try {
      formats = (await leRequest("exportFormats", doc)).formats || [];
    } catch {
      formats = [];
    } finally {
      document.body.style.cursor = "";
    }
    if (formats.length === 0) {
      alert(t("No exporter on this server can write this program in another system's format."));
      return;
    }
    if (formats.length === 1) {
      await runExport(doc, formats[0].id);
      return;
    }
    const { overlay, box } = overlayBox("export-list", t("Export this program as"));
    for (const f of formats) {
      const row = document.createElement("div");
      row.textContent = `${f.title} (.${f.extension})`;
      row.style.cssText = "cursor:pointer;padding:4px;";
      row.onmouseenter = () => {
        row.style.background = "rgba(128,128,128,.25)";
      };
      row.onmouseleave = () => {
        row.style.background = "";
      };
      row.onclick = () => {
        overlay.remove();
        runExport(doc, f.id);
      };
      box.appendChild(row);
    }
  }
  document.getElementById("menu-export")?.addEventListener("click", () => exportToAnotherSystem(activeDoc));
  fileInput?.addEventListener("change", (e) => {
    const file = e.target.files?.[0];
    if (!file)
      return;
    openPickedFile(file);
    fileInput.value = "";
  });
  const saveToFile = async (handle, doc = activeDoc) => {
    const content = doc.model.getValue();
    const writable = await handle.createWritable();
    await writable.write(content);
    await writable.close();
    setDirty(doc, false);
  };
  const saveAction = async () => {
    if (activeDoc.fileHandle) {
      try {
        await saveToFile(activeDoc.fileHandle);
        return;
      } catch (err) {
        console.error("Direct save failed, falling back to Save As", err);
      }
    }
    await saveAsAction();
  };
  const saveAsAction = async () => {
    const doc = activeDoc;
    const content = doc.model.getValue();
    if ("showSaveFilePicker" in window) {
      try {
        const handle = await window.showSaveFilePicker({
          suggestedName: doc.fileName.split("/").pop(),
          types: [{
            description: "Logical English File",
            accept: { "text/plain": [".le"] }
          }]
        });
        await saveToFile(handle, doc);
        doc.fileHandle = handle;
        doc.fileName = handle.name;
        refreshTabs();
        return;
      } catch (err) {
        if (err.name === "AbortError")
          return;
        console.error("File System Access API failed, falling back to download", err);
      }
    }
    const blob = new Blob([content], { type: "text/plain" });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = doc.fileName.split("/").pop() || "document.le";
    a.click();
    URL.revokeObjectURL(url);
    setDirty(doc, false);
  };
  menuSave?.addEventListener("click", saveAction);
  menuSaveAs?.addEventListener("click", saveAsAction);
  const modalOverlay = document.getElementById("modal-overlay");
  const modalClose = document.getElementById("modal-close");
  const modalCancel = document.getElementById("modal-cancel");
  const closeModal = () => {
    if (modalOverlay)
      modalOverlay.style.display = "none";
  };
  modalClose?.addEventListener("click", closeModal);
  modalCancel?.addEventListener("click", closeModal);
  modalOverlay?.addEventListener("click", (e) => {
    if (e.target === modalOverlay)
      closeModal();
  });
  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape" && modalOverlay && modalOverlay.style.display !== "none")
      closeModal();
  });
  const examplePanelRoot = document.getElementById("example-search");
  let exampleTree = null;
  let examplePanel = null;
  const exampleFolderOpen = (path) => localStorage.getItem("le-examples-open." + path) === "true";
  const buildExampleTree = (names, folders) => {
    const blurbs = new Map(folders.map((f) => [f.path, f.blurb || ""]));
    const root = { path: "", label: "", blurb: "", folders: [], items: [] };
    const folderAt = (path) => {
      let node = root;
      let prefix = "";
      for (const part of path.split("/").filter((x) => x)) {
        prefix += part + "/";
        let next = node.folders.find((f) => f.path === prefix);
        if (!next) {
          next = { path: prefix, label: part, blurb: blurbs.get(prefix) || "", folders: [], items: [] };
          node.folders.push(next);
        }
        node = next;
      }
      return node;
    };
    for (const name of names) {
      const cut = name.lastIndexOf("/");
      const folder = folderAt(cut >= 0 ? name.substring(0, cut + 1) : "");
      folder.items.push({ name, label: name.substring(cut + 1) });
    }
    const collapse = (f) => {
      f.folders.forEach(collapse);
      f.folders = f.folders.filter((sub) => {
        if (sub.folders.length === 0 && sub.items.length === 1 && sub.items[0].label === sub.label) {
          f.items.push(sub.items[0]);
          return false;
        }
        return true;
      });
    };
    collapse(root);
    return root;
  };
  const exampleRows = (query) => {
    if (!exampleTree)
      return [];
    const f = query.toLowerCase();
    const matches = (name) => !f || name.toLowerCase().includes(f);
    const count = (folder) => folder.items.filter((x) => matches(x.name)).length + folder.folders.reduce((n, sub) => n + count(sub), 0);
    const out = [];
    const walk = (folder, depth) => {
      for (const x of folder.items) {
        if (matches(x.name))
          out.push({ kind: "item", name: x.name, label: x.label, depth });
      }
      for (const sub of folder.folders) {
        const n = count(sub);
        if (n === 0)
          continue;
        const open = f ? true : exampleFolderOpen(sub.path);
        out.push({
          kind: "folder",
          label: sub.label,
          count: n,
          blurb: sub.blurb,
          depth,
          open,
          toggle: () => localStorage.setItem("le-examples-open." + sub.path, String(!open))
        });
        if (open)
          walk(sub, depth + 1);
      }
    };
    walk(exampleTree, 0);
    return out;
  };
  const leapi = async (body) => {
    const r = await fetch("/leapi", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ token: "myToken123", ...body })
    });
    return r.json();
  };
  const mountExamplePanel = (query, scope) => {
    if (!examplePanelRoot || !window.ExamplesSearch)
      return;
    examplePanel = window.ExamplesSearch.mount({
      root: examplePanelRoot,
      t,
      query: query ?? (localStorage.getItem("le-examples-filter") || ""),
      scope: scope || localStorage.getItem("le-examples-scope") || "all",
      onQuery: (q) => localStorage.setItem("le-examples-filter", q),
      onScope: (s) => localStorage.setItem("le-examples-scope", s),
      idle: exampleRows,
      hint: t("Loading examples..."),
      search: async (q, s) => {
        const data = await leapi({ operation: "search_examples", query: q, scope: s });
        if (!Array.isArray(data.hits))
          throw new Error(data.error || t("The search failed."));
        return data.hits;
      },
      preview: async (name) => {
        const data = await leapi({ operation: "examples", file: name });
        return typeof data.document === "string" && data.document ? data.document : data.error || "";
      },
      open: (name) => {
        closeModal();
        loadExampleFromServer(name);
      }
    });
  };
  async function openExamplesPicker(query, scope) {
    if (modalOverlay)
      modalOverlay.style.display = "flex";
    exampleTree = null;
    mountExamplePanel(query, scope);
    examplePanel?.focus();
    try {
      const data = await leapi({ operation: "list_examples" });
      if (data.examples) {
        exampleTree = buildExampleTree([...data.examples].sort(), data.folders || []);
      } else {
        console.error("list_examples returned no examples", data);
      }
    } catch (err) {
      console.error("Failed to list examples", err);
    }
    if (!exampleTree && examplePanelRoot) {
      examplePanelRoot.innerHTML = `<div style="padding: 20px; text-align: center; color: #f44;">${t("Failed to load examples.")}</div>`;
      return;
    }
    examplePanel?.refresh();
  }
  document.getElementById("menu-open-server")?.addEventListener("click", () => openExamplesPicker());
  {
    const p = new URLSearchParams(window.location.search);
    const q = p.get("examples");
    if (q !== null)
      openExamplesPicker(q, p.get("scope") || void 0);
  }
  async function loadExampleFromServer(name) {
    try {
      const response = await fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          token: "myToken123",
          operation: "examples",
          file: name
        })
      });
      const data = await response.json();
      if (data.error || data.answer) {
        reportExampleLoadError(data);
        return;
      }
      if (data.document !== void 0) {
        openDocument(data.document, { fileName: name + ".le", example: name });
      }
    } catch (err) {
      alert(t("Failed to load example from server."));
      console.error("Failed to load example", err);
    }
  }
  document.getElementById("menu-cut")?.addEventListener("click", () => editor.focus() || editor.trigger("keyboard", "editor.action.clipboardCutAction", null));
  document.getElementById("menu-copy")?.addEventListener("click", () => editor.focus() || editor.trigger("keyboard", "editor.action.clipboardCopyAction", null));
  document.getElementById("menu-paste")?.addEventListener("click", () => editor.focus() || editor.trigger("keyboard", "editor.action.clipboardPasteAction", null));
  document.getElementById("menu-find")?.addEventListener("click", () => editor.trigger("keyboard", "actions.find", null));
  document.getElementById("menu-replace")?.addEventListener("click", () => editor.trigger("keyboard", "editor.action.startFindReplaceAction", null));
  const setTheme = (theme) => {
    monaco.editor.setTheme(theme);
    localStorage.setItem("le-editor-theme", theme);
    document.body.classList.remove("light-theme", "hc-theme");
    if (theme === "le-theme-light") {
      document.body.classList.add("light-theme");
    } else if (theme === "hc-black") {
      document.body.classList.add("hc-theme");
    }
    graphChannel.postMessage({
      type: "theme-change",
      data: { theme }
    });
  };
  setTheme(savedTheme);
  document.getElementById("theme-dark")?.addEventListener("click", () => setTheme("le-theme"));
  document.getElementById("theme-light")?.addEventListener("click", () => setTheme("le-theme-light"));
  document.getElementById("theme-hc")?.addEventListener("click", () => setTheme("hc-black"));
  document.getElementById("menu-hierarchical-numbering")?.addEventListener("click", () => {
    showHierarchicalNumbering = !showHierarchicalNumbering;
    localStorage.setItem("le-hierarchical-numbering", showHierarchicalNumbering.toString());
    if (numberingCheck) {
      numberingCheck.style.visibility = showHierarchicalNumbering ? "visible" : "hidden";
    }
    explView.rerender();
  });
  const setFontSize = (size) => {
    editor.updateOptions({ fontSize: size });
    localStorage.setItem("le-editor-font-size", size.toString());
  };
  document.getElementById("font-small")?.addEventListener("click", () => setFontSize(12));
  document.getElementById("font-medium")?.addEventListener("click", () => setFontSize(16));
  document.getElementById("font-large")?.addEventListener("click", () => setFontSize(20));
  const apiKeysModal = document.getElementById("api-keys-modal");
  const apiKeysClose = document.getElementById("api-keys-close");
  const apiKeysCancel = document.getElementById("api-keys-cancel");
  const apiKeysSave = document.getElementById("api-keys-save");
  const openaiKeyInput = document.getElementById("openai-key");
  const anthropicKeyInput = document.getElementById("anthropic-key");
  const googleKeyInput = document.getElementById("google-key");
  const groqKeyInput = document.getElementById("groq-key");
  const togetherKeyInput = document.getElementById("together-key");
  const modelSelect = document.getElementById("assistant-model-select");
  const assistantMaxStepsInput = document.getElementById("assistant-max-steps");
  const keyInputs = {
    openai: openaiKeyInput,
    anthropic: anthropicKeyInput,
    google: googleKeyInput,
    groq: groqKeyInput,
    together: togetherKeyInput
  };
  const localKeyOf = (provider) => {
    const localP = provider === "gemini" ? "google" : provider;
    const input = keyInputs[localP];
    const dialogOpen = !!apiKeysModal && apiKeysModal.style.display === "flex";
    return (dialogOpen && input ? input.value : localStorage.getItem(`le-${localP}-key`) || "").trim();
  };
  const serverServes = (short, provider) => {
    const serverP = provider === "google" ? "gemini" : provider;
    return serverKeys.includes(serverP) && (!serverModels || serverModels.includes(short)) && serverBudget !== "spent";
  };
  const modelPayer = (short, provider) => localKeyOf(provider) ? "user" : serverServes(short, provider) ? "server" : "none";
  const refreshKeyStates = () => {
    const modal = apiKeysModal?.querySelector(".modal-body");
    let status = document.getElementById("server-keys-status");
    if (!status && modal) {
      status = document.createElement("div");
      status.id = "server-keys-status";
      status.style.cssText = "font-size: 12px; line-height: 1.4; margin: 0 0 10px 0; padding: 8px 10px; border-radius: 4px; background: var(--item-hover-bg);";
      modal.insertBefore(status, modal.firstChild);
    }
    if (status) {
      const servedModels = serverKeys.length === 0 ? [] : availableModels.filter((m) => serverKeys.includes(m.provider === "google" ? "gemini" : m.provider) && (!serverModels || serverModels.includes(m.short))).map((m) => m.short);
      let text;
      if (serverKeys.length === 0 || servedModels.length === 0) {
        text = t("This server has no language-model keys of its own.") + " " + t("To use the assistants, enter a key of your own below.");
      } else if (serverBudget === "spent") {
        text = t("The server has used all the money it may spend on language models for now.") + " " + t("To use the assistants, enter a key of your own below.");
      } else {
        text = (serverModels ? t("Without a key of your own, the assistants can use the server's keys with these models:") + " " + servedModels.join(", ") + "." : t("Without a key of your own, the assistants can use the server's keys with all the models of these providers:") + " " + serverKeys.join(", ") + ".") + " " + t("The server's keys have limits.") + " " + t("With a key of your own, you can use every model of its provider, without limits.");
      }
      status.textContent = text;
      status.style.color = serverBudget === "spent" || servedModels.length === 0 ? "#e5a35c" : "#89d185";
    }
    Array.from(modelSelect.options).forEach((opt) => {
      const m = availableModels.find((x) => x.short === opt.value);
      if (!m)
        return;
      const payer = modelPayer(m.short, m.provider);
      const tag2 = payer === "user" ? t("your key") : payer === "server" ? t("the server's key") : t("needs your key");
      opt.textContent = `${m.short} (${m.provider}) \u2014 ${tag2}`;
    });
    let warn = document.getElementById("model-key-warning");
    if (!warn && modelSelect.parentElement) {
      warn = document.createElement("div");
      warn.id = "model-key-warning";
      warn.style.cssText = "font-size: 11px; color: #e5a35c; margin-top: 3px;";
      modelSelect.parentElement.appendChild(warn);
    }
    if (warn) {
      const m = availableModels.find((x) => x.short === modelSelect.value);
      warn.textContent = m && modelPayer(m.short, m.provider) === "none" ? t("This model needs a key of your own for its provider.") : "";
    }
    ["openai", "anthropic", "google", "groq", "together"].forEach((k) => {
      const input = keyInputs[k];
      if (!input)
        return;
      const p = k === "google" ? "gemini" : k;
      const served = availableModels.filter((m) => m.provider === p && (!serverModels || serverModels.includes(m.short))).map((m) => m.short);
      const serverKey = serverKeys.includes(p) && served.length > 0;
      let note = input.parentElement?.querySelector(".server-key-note");
      if (!serverKey) {
        input.placeholder = "";
        if (note)
          note.remove();
        return;
      }
      if (!note) {
        note = document.createElement("div");
        note.className = "server-key-note";
        note.style.fontSize = "10px";
        note.style.marginTop = "2px";
        input.parentElement?.appendChild(note);
      }
      if (serverBudget === "spent") {
        input.placeholder = t("Enter your key to continue");
        note.style.color = "#e5a35c";
        note.textContent = t("The server's key cannot be used now: enter yours to continue.");
      } else {
        input.placeholder = t("The server has a key: enter yours to use it instead");
        note.style.color = "#89d185";
        note.textContent = t("Without a key of your own, the server's key is used, within the server's limits. With your own key, there is no limit.") + (serverModels ? " " + t("The server's key serves only these models:") + " " + served.join(", ") + "." : "");
      }
    });
  };
  Object.values(keyInputs).forEach((i) => i?.addEventListener("input", refreshKeyStates));
  modelSelect.addEventListener("change", refreshKeyStates);
  const loadModels = async () => {
    try {
      const response = await fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          token: "myToken123",
          operation: "list_models"
        })
      });
      const data = await response.json();
      if (data.models) {
        availableModels = data.models;
        modelSelect.innerHTML = "";
        data.models.forEach((m) => {
          const opt = document.createElement("option");
          opt.value = m.short;
          opt.textContent = `${m.short} (${m.provider})`;
          modelSelect.appendChild(opt);
        });
        serverKeys = Array.isArray(data.server_keys) ? data.server_keys : [];
        serverModels = Array.isArray(data.server_models) ? data.server_models : null;
        serverBudget = typeof data.server_budget === "string" ? data.server_budget : "none";
        let savedModel = localStorage.getItem("le-assistant-model");
        if (savedModel && data.models.some((m) => m.short === savedModel)) {
          modelSelect.value = savedModel;
        } else {
          const bestModel = data.models.find((m) => modelPayer(m.short, m.provider) === "server") || data.models.find((m) => modelPayer(m.short, m.provider) === "user") || data.models[0];
          if (bestModel) {
            modelSelect.value = bestModel.short;
            localStorage.setItem("le-assistant-model", bestModel.short);
          }
        }
      }
      refreshKeyStates();
    } catch (err) {
      console.error("Failed to load models", err);
    }
  };
  loadModels();
  const openApiKeysModal = () => {
    if (apiKeysModal) {
      openaiKeyInput.value = localStorage.getItem("le-openai-key") || "";
      anthropicKeyInput.value = localStorage.getItem("le-anthropic-key") || "";
      googleKeyInput.value = localStorage.getItem("le-google-key") || "";
      groqKeyInput.value = localStorage.getItem("le-groq-key") || "";
      togetherKeyInput.value = localStorage.getItem("le-together-key") || "";
      if (assistantMaxStepsInput) {
        assistantMaxStepsInput.value = localStorage.getItem("le-assistant-max-steps") || "10";
      }
      apiKeysModal.style.display = "flex";
      refreshKeyStates();
      loadModels();
    }
  };
  const closeApiKeysModal = () => {
    if (apiKeysModal)
      apiKeysModal.style.display = "none";
  };
  document.getElementById("menu-api-keys")?.addEventListener("click", openApiKeysModal);
  apiKeysClose?.addEventListener("click", closeApiKeysModal);
  apiKeysCancel?.addEventListener("click", closeApiKeysModal);
  apiKeysSave?.addEventListener("click", () => {
    localStorage.setItem("le-openai-key", openaiKeyInput.value);
    localStorage.setItem("le-anthropic-key", anthropicKeyInput.value);
    localStorage.setItem("le-google-key", googleKeyInput.value);
    localStorage.setItem("le-groq-key", groqKeyInput.value);
    localStorage.setItem("le-together-key", togetherKeyInput.value);
    localStorage.setItem("le-assistant-model", modelSelect.value);
    if (assistantMaxStepsInput) {
      let val = parseInt(assistantMaxStepsInput.value, 10);
      if (isNaN(val) || val < 1)
        val = 1;
      if (val > 50)
        val = 50;
      localStorage.setItem("le-assistant-max-steps", val.toString());
    }
    closeApiKeysModal();
  });
  const explanationsModal = document.getElementById("explanations-modal");
  const explanationsClose = document.getElementById("explanations-close");
  const explanationsCancel = document.getElementById("explanations-cancel");
  const explanationsSave = document.getElementById("explanations-save");
  const failedPrefixInput = document.getElementById("failed-prefix-input");
  const detailedFailuresInput = document.getElementById("detailed-failures-input");
  const hideRepeatedInput = document.getElementById("hide-repeated-input");
  const largerReasonsInput = document.getElementById("larger-important-reasons-input");
  const openExplanationsModal = () => {
    if (explanationsModal && failedPrefixInput) {
      failedPrefixInput.value = failedNodePrefix;
      if (detailedFailuresInput)
        detailedFailuresInput.checked = detailedFailures;
      if (hideRepeatedInput)
        hideRepeatedInput.checked = hideRepeatedExplanations;
      if (largerReasonsInput)
        largerReasonsInput.checked = largerImportantReasons;
      explanationsModal.style.display = "flex";
    }
  };
  const closeExplanationsModal = () => {
    if (explanationsModal)
      explanationsModal.style.display = "none";
  };
  document.getElementById("menu-explanations")?.addEventListener("click", openExplanationsModal);
  explanationsClose?.addEventListener("click", closeExplanationsModal);
  explanationsCancel?.addEventListener("click", closeExplanationsModal);
  explanationsSave?.addEventListener("click", () => {
    if (failedPrefixInput) {
      failedNodePrefix = failedPrefixInput.value;
      localStorage.setItem("le-failed-node-prefix", failedNodePrefix);
    }
    if (detailedFailuresInput) {
      detailedFailures = detailedFailuresInput.checked;
      localStorage.setItem("le-detailed-failures", detailedFailures.toString());
    }
    if (hideRepeatedInput) {
      hideRepeatedExplanations = hideRepeatedInput.checked;
      localStorage.setItem("le-hide-repeated-explanations", hideRepeatedExplanations.toString());
    }
    if (largerReasonsInput) {
      largerImportantReasons = largerReasonsInput.checked;
      localStorage.setItem("le-larger-important-reasons", largerImportantReasons.toString());
    }
    closeExplanationsModal();
  });
  const tabs = document.querySelectorAll(".tab");
  const tabContents = document.querySelectorAll(".tab-content");
  tabs.forEach((tab) => {
    tab.addEventListener("click", () => {
      const target = tab.getAttribute("data-tab");
      tabs.forEach((t2) => t2.classList.remove("active"));
      tabContents.forEach((c) => c.classList.remove("active"));
      tab.classList.add("active");
      document.getElementById(target)?.classList.add("active");
    });
  });
  function sendStateToGraph() {
    graphChannel.postMessage({
      type: "init-state",
      data: {
        sessionModule,
        theme: localStorage.getItem("le-editor-theme") || "le-theme",
        isLoaded,
        filename: panelDoc.fileName
      }
    });
  }
  graphChannel.onmessage = (event) => {
    const { type, data } = event.data;
    if (type === "select-range") {
      window.selectRange(data.start, data.end, data);
    } else if (type === "request-state") {
      sendStateToGraph();
    } else if (type === "request-load") {
      if (data && data.expired)
        isLoaded = false;
      loadModule().then((ok) => {
        if (!ok)
          graphChannel.postMessage({ type: "load-failed", data: { error: lastLoadError } });
      });
    }
  };
  editor.onDidChangeCursorPosition((e) => {
    if (activeDoc !== panelDoc)
      return;
    const model = editor.getModel();
    const offset = model.getOffsetAt(e.position);
    graphChannel.postMessage({
      type: "focus-offset",
      data: { offset }
    });
  });
  async function openSourceGraph() {
    if (!isLoaded && !isLoading) {
      await loadModule();
    }
    window.open("graph.html", "_blank");
  }
  editor.addAction({
    id: "open-graph-window",
    label: "View Source Graph",
    contextMenuGroupId: "navigation",
    contextMenuOrder: 1.8,
    run: () => {
      openSourceGraph();
    }
  });
  document.getElementById("menu-view-source-graph")?.addEventListener("click", () => {
    openSourceGraph();
  });
  async function openRadialTree(query) {
    if (!isLoaded && !isLoading) {
      await loadModule();
    }
    window.open("radial-tree.html?query=" + encodeURIComponent(query), "_blank");
  }
  document.getElementById("menu-radial-tree")?.addEventListener("click", () => {
    const q = querySelect.value;
    if (!q || q === "___custom___") {
      alert(t("Select a query in the Query panel first. The Radial Tree shows one query of the program."));
      return;
    }
    openRadialTree(q);
  });
  editor.addAction({
    id: "open-radial-tree",
    label: t("Radial Tree"),
    contextMenuGroupId: "navigation",
    contextMenuOrder: 1.85,
    run: async (ed) => {
      const notAQuery = t('The selection is not a query. Select a query of the program (a "query ... is:" statement), then try again.');
      if (activeDoc !== panelDoc) {
        alert(notAQuery);
        return;
      }
      const model = ed.getModel();
      const selection = ed.getSelection();
      if (!model || !selection) {
        alert(notAQuery);
        return;
      }
      if (!await loadModule()) {
        alert(t("The program could not be loaded: ") + (lastLoadError || ""));
        return;
      }
      try {
        const response = await fetch("/leapi", {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            token: "myToken123",
            operation: "radialTree",
            sessionModule,
            check: true,
            offset: model.getOffsetAt(selection.getStartPosition())
          })
        });
        const data = await response.json();
        if (data.query)
          openRadialTree(data.query);
        else if (data.error_code === "not_a_query")
          alert(notAQuery);
        else
          alert(t("The server could not build the tree: ") + (data.error || ""));
      } catch (err) {
        alert(t("Could not reach the server to build the tree."));
      }
    }
  });
  function openExecutive(doc, view) {
    const p = new URLSearchParams();
    const name = doc.example || String(doc.fileName || "").replace(/\.le$/, "");
    if (name)
      p.set("program", name);
    try {
      const id = Date.now().toString(36) + Math.random().toString(36).slice(2, 6);
      const keys = Object.keys(localStorage).filter((k) => k.startsWith("le-exec-text:")).sort();
      for (const k of keys.slice(0, Math.max(0, keys.length - 4)))
        localStorage.removeItem(k);
      localStorage.setItem("le-exec-text:" + id, JSON.stringify({
        le: doc.model.getValue(),
        source: doc.example || "",
        base: doc.baseUrl || ""
      }));
      p.set("text", id);
    } catch {
    }
    if (view)
      p.set("view", view);
    else {
      const scenario = scenarioSelect.value, query = querySelect.value;
      if (scenario && scenario !== "___custom___")
        p.set("scenario", scenario);
      if (query && query !== "___custom___")
        p.set("query", query);
    }
    window.open("/executive?" + p.toString(), "_blank");
  }
  document.getElementById("menu-open-executive")?.addEventListener("click", () => {
    openExecutive(activeDoc);
  });
  function openLps(doc) {
    const p = new URLSearchParams();
    try {
      const id = Date.now().toString(36) + Math.random().toString(36).slice(2, 6);
      const keys = Object.keys(localStorage).filter((k) => k.startsWith("le-lps-text:")).sort();
      for (const k of keys.slice(0, Math.max(0, keys.length - 4)))
        localStorage.removeItem(k);
      localStorage.setItem("le-lps-text:" + id, JSON.stringify({
        le: doc.model.getValue(),
        source: doc.example || "",
        base: doc.baseUrl || "",
        name: String(doc.fileName || "")
      }));
      p.set("text", id);
    } catch {
    }
    window.open("lps.html?" + p.toString(), "_blank");
  }
  const LPS_API = new URLSearchParams(window.location.search).get("lpsapi") ?? localStorage.getItem("lps-lpsapi") ?? "http://localhost:3060/lpsapi";
  async function legalViewWithRun(doc) {
    const ctrl = new AbortController();
    const timer = setTimeout(() => ctrl.abort(), 3e4);
    try {
      const token = localStorage.getItem("lps-token") || "";
      const body = {
        operation: "le_legal_view",
        source: doc.model.getValue(),
        name: String(doc.fileName || "program.le").split("/").pop()
      };
      if (token)
        body.token = token;
      const r = await fetch(LPS_API, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(body),
        signal: ctrl.signal
      });
      if (!r.ok)
        return null;
      const d = await r.json();
      return d && d.ok && typeof d.source === "string" ? d.source : null;
    } catch {
      return null;
    } finally {
      clearTimeout(timer);
    }
  }
  async function openLegalView(doc) {
    const stem = String(doc.fileName || "program.le").split("/").pop().replace(/\.le$/, "");
    if (!/the target language is\s*:?\s*lps\b/i.test(doc.model.getValue())) {
      alert(t("The legal view is drawn from an LPS program: this document does not declare the target language lps (or does not load)."));
      return;
    }
    const withRun = await legalViewWithRun(doc);
    if (withRun) {
      await openDocument(withRun, { fileName: `${stem}_legal_view.le` });
      return;
    }
    try {
      const response = await fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          operation: "legalView",
          token: "myToken123",
          le: doc.model.getValue(),
          source: doc.example || "",
          base: doc.baseUrl || ""
        })
      });
      const data = await response.json();
      if (!data || data.error || typeof data.document !== "string") {
        alert(data?.error || t("The legal view of this LPS program could not be drawn."));
        return;
      }
      await openDocument(data.document, { fileName: `${stem}_legal_view.le` });
    } catch (err) {
      alert(t("The legal view of this LPS program could not be drawn.") + ` ${err?.message ?? ""}`);
    }
  }
  async function openTestReport(doc) {
    document.getElementById("test-report")?.remove();
    const overlay = document.createElement("div");
    overlay.id = "test-report";
    overlay.style.cssText = "position:fixed;inset:0;background:rgba(0,0,0,.5);z-index:3000;display:flex;align-items:center;justify-content:center";
    const box = document.createElement("div");
    box.style.cssText = "background:var(--panel-bg,#252526);color:var(--text-color,#d4d4d4);border:1px solid #555;border-radius:8px;width:min(1100px,95vw);max-height:88vh;display:flex;flex-direction:column;padding:14px 16px;font-size:13px";
    overlay.appendChild(box);
    const head = document.createElement("div");
    head.style.cssText = "display:flex;gap:12px;align-items:center;margin-bottom:8px";
    const title = document.createElement("b");
    title.textContent = `${t("Tests of")} ${doc.fileName}`;
    const summary = document.createElement("span");
    summary.textContent = t("Running the tests\u2026");
    const onlyFailures = document.createElement("label");
    const cb = document.createElement("input");
    cb.type = "checkbox";
    onlyFailures.appendChild(cb);
    onlyFailures.appendChild(document.createTextNode(" " + t("only those that did not pass")));
    onlyFailures.title = t("Hide the tests that passed");
    const close = document.createElement("button");
    close.textContent = t("Close");
    close.style.marginLeft = "auto";
    close.onclick = () => overlay.remove();
    head.append(title, summary, onlyFailures, close);
    box.appendChild(head);
    const scroller = document.createElement("div");
    scroller.style.cssText = "overflow:auto;flex:1";
    box.appendChild(scroller);
    overlay.addEventListener("click", (e) => {
      if (e.target === overlay)
        overlay.remove();
    });
    document.body.appendChild(overlay);
    document.body.style.cursor = "progress";
    let data;
    try {
      data = await fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          token: "myToken123",
          operation: "testReport",
          le: doc.model.getValue(),
          source: doc.example || "",
          base: doc.baseUrl || ""
        })
      }).then((r) => r.json());
    } catch (err) {
      data = { error: err.message };
    } finally {
      document.body.style.cursor = "";
    }
    if (!data || data.error) {
      summary.textContent = data?.error || t("no answer from the server");
      return;
    }
    const tests = data.tests || [];
    summary.textContent = tests.length ? `${data.passed} ${t("passed")}, ${data.failed} ${t("failed")}${data.errors ? `, ${data.errors} ${t("errors")}` : ""} \u2014 ${tests.length} ${t("tests")}` : t('This program has no tests: a scenario states them with "<query> expects answers [...]".');
    const render = () => {
      scroller.innerHTML = "";
      const table = document.createElement("table");
      table.style.cssText = "border-collapse:collapse;width:100%";
      const hr = document.createElement("tr");
      for (const h of ["", t("Scenario"), t("Query"), t("Expected"), t("Got")]) {
        const th = document.createElement("th");
        th.textContent = h;
        th.style.cssText = "text-align:left;border-bottom:1px solid #666;padding:4px 6px;position:sticky;top:0;background:var(--panel-bg,#252526)";
        hr.appendChild(th);
      }
      table.appendChild(hr);
      for (const r of tests) {
        if (cb.checked && r.status === "pass")
          continue;
        const tr = document.createElement("tr");
        tr.style.cursor = "pointer";
        tr.title = t("Select this scenario and query in the query panel");
        const mark = r.status === "pass" ? "\u2713" : r.status === "fail" ? "\u2717" : "!";
        const cells = [
          mark,
          r.scenario,
          r.query,
          ((r.expected || []).length || (r.expectedUnknowns || []).length ? (r.expected || []).join("; ") : t("(no answers)")) + ((r.expectedUnknowns || []).length ? ` (${t("unknowns")}: ${r.expectedUnknowns.join("; ")})` : ""),
          r.status === "error" ? r.message : ((r.actual || []).length || (r.unknowns || []).length ? (r.actual || []).join("; ") : t("(no answers)")) + ((r.unknowns || []).length ? ` (${t("unknowns")}: ${r.unknowns.join("; ")})` : "")
        ];
        cells.forEach((c, i) => {
          const td = document.createElement("td");
          td.textContent = String(c ?? "");
          td.style.cssText = "border-bottom:1px solid #444;padding:4px 6px;vertical-align:top" + (i === 0 ? `;color:${r.status === "pass" ? "#3fb950" : "#f85149"};font-weight:bold` : "");
          tr.appendChild(td);
        });
        tr.addEventListener("click", () => {
          if ([...scenarioSelect.options].some((o) => o.value === r.scenario))
            scenarioSelect.value = r.scenario;
          if ([...querySelect.options].some((o) => o.value === r.query))
            querySelect.value = r.query;
          scenarioSelect.dispatchEvent(new Event("change"));
          querySelect.dispatchEvent(new Event("change"));
          overlay.remove();
        });
        table.appendChild(tr);
      }
      scroller.appendChild(table);
    };
    cb.addEventListener("change", render);
    cb.checked = data.failed + data.errors > 0;
    render();
  }
  document.getElementById("menu-test-report")?.addEventListener("click", () => openTestReport(activeDoc));
  document.getElementById("menu-run-lps")?.addEventListener("click", () => openLps(activeDoc));
  document.getElementById("btn-run-lps")?.addEventListener("click", () => openLps(activeDoc));
  document.getElementById("menu-legal-view")?.addEventListener("click", () => openLegalView(activeDoc));
  document.getElementById("btn-legal-view")?.addEventListener("click", () => openLegalView(activeDoc));
  document.getElementById("menu-fold-all")?.addEventListener("click", () => {
    editor.focus();
    editor.trigger("keyboard", "editor.foldAll", null);
  });
  document.getElementById("menu-unfold-all")?.addEventListener("click", () => {
    editor.focus();
    editor.trigger("keyboard", "editor.unfoldAll", null);
  });
  const scenarioSelect = document.getElementById("scenario-select");
  const querySelect = document.getElementById("query-select");
  const engineSelect = document.getElementById("engine-select");
  let engineUserSet = false;
  const engineControl = document.getElementById("engine-control");
  let enginePickerMode = localStorage.getItem("le-engine-picker-mode") === "nonprolog" ? "nonprolog" : "always";
  let currentTargetLanguage = "prolog";
  function applyEnginePickerVisibility() {
    if (!engineControl)
      return;
    const active = engineSelect ? engineSelect.value : "prolog";
    const show = enginePickerMode === "always" || currentTargetLanguage !== "prolog" || active !== "prolog";
    engineControl.style.display = show ? "" : "none";
    const lpsStrip = document.getElementById("lps-strip");
    if (lpsStrip)
      lpsStrip.style.display = currentTargetLanguage === "lps" ? "flex" : "none";
  }
  function updateEnginePickerChecks() {
    const a = document.getElementById("engine-always-check");
    const n = document.getElementById("engine-nonprolog-check");
    if (a)
      a.style.visibility = enginePickerMode === "always" ? "visible" : "hidden";
    if (n)
      n.style.visibility = enginePickerMode === "nonprolog" ? "visible" : "hidden";
  }
  function setEnginePickerMode(mode) {
    enginePickerMode = mode;
    localStorage.setItem("le-engine-picker-mode", mode);
    updateEnginePickerChecks();
    applyEnginePickerVisibility();
  }
  document.getElementById("menu-engine-always")?.addEventListener("click", () => setEnginePickerMode("always"));
  document.getElementById("menu-engine-nonprolog")?.addEventListener("click", () => setEnginePickerMode("nonprolog"));
  function refreshEnginePickerTarget() {
    try {
      currentTargetLanguage = detectTargetLanguage(programText());
    } catch {
      currentTargetLanguage = "prolog";
    }
    applyEnginePickerVisibility();
  }
  updateEnginePickerChecks();
  refreshEnginePickerTarget();
  const btnQuery = document.getElementById("btn-query");
  let nextQueryTimeLimit = null;
  const btnTrace = document.getElementById("btn-trace");
  const resultsDisplay = document.getElementById("results-display");
  const customScenarioContainer = document.getElementById("custom-scenario-container");
  const customScenarioText = document.getElementById("custom-scenario-text");
  const customQueryContainer = document.getElementById("custom-query-container");
  const customQueryText = document.getElementById("custom-query-text");
  function updateUrlSelection() {
    const url = new URL(window.location.href);
    const sc = scenarioSelect.value;
    const q = querySelect.value;
    if (sc && sc !== "___custom___")
      url.searchParams.set("scenario", sc);
    else
      url.searchParams.delete("scenario");
    if (q && q !== "___custom___")
      url.searchParams.set("query", q);
    else
      url.searchParams.delete("query");
    const eng = engineSelect ? engineSelect.value : "prolog";
    if (eng && eng !== "prolog")
      url.searchParams.set("engine", eng);
    else
      url.searchParams.delete("engine");
    url.searchParams.delete("answer");
    window.history.replaceState({}, "", url.toString());
  }
  function setAnswerInUrl(order) {
    const url = new URL(window.location.href);
    url.searchParams.set("answer", String(order));
    window.history.replaceState({}, "", url.toString());
  }
  scenarioSelect.addEventListener("change", () => {
    customScenarioContainer.style.display = scenarioSelect.value === "___custom___" ? "flex" : "none";
    updateQueryButtonState();
    updateUrlSelection();
  });
  querySelect.addEventListener("change", () => {
    customQueryContainer.style.display = querySelect.value === "___custom___" ? "flex" : "none";
    updateQueryButtonState();
    updateUrlSelection();
  });
  if (engineSelect) {
    engineSelect.addEventListener("change", () => {
      engineUserSet = true;
      updateQueryButtonState();
      updateUrlSelection();
      applyEnginePickerVisibility();
    });
  }
  const kbModuleDisplay = document.getElementById("kb-module-display");
  const sessionModuleDisplay = document.getElementById("session-module-display");
  const updateQueryButtonState = () => {
    if (!btnQuery)
      return;
    const markers = monaco.editor.getModelMarkers({ owner: "le-verifier", resource: programModel().uri });
    const hasErrors = markers.some((m) => m.severity === monaco.MarkerSeverity.Error);
    const scenarioSelected = true;
    const querySelected = querySelect.value !== "";
    const disabled = hasErrors || !querySelected;
    btnQuery.disabled = disabled;
    const scaspEngine = !!engineSelect && engineSelect.value === "scasp";
    if (btnTrace) {
      btnTrace.disabled = disabled || scaspEngine;
      if (scaspEngine && !disabled) {
        btnTrace.title = "Trace is only available with the Prolog engine; use the s(CASP) explanation tree instead.";
      }
    }
    if (scaspEngine && !disabled)
      return;
    if (hasErrors) {
      const title = "Cannot query while there are errors in the document";
      btnQuery.title = title;
      if (btnTrace)
        btnTrace.title = title;
    } else if (!querySelected) {
      const title = "Please select a query";
      btnQuery.title = title;
      if (btnTrace)
        btnTrace.title = title;
    } else {
      const selectedOption = querySelect.options[querySelect.selectedIndex];
      if (selectedOption && selectedOption.dataset.template) {
        btnQuery.title = `Template: ${selectedOption.dataset.template}`;
      } else {
        btnQuery.title = "";
      }
      if (btnTrace)
        btnTrace.title = "";
    }
  };
  const updateMarkers = (issues, model = programModel()) => {
    if (!model)
      return;
    issueFixes.clear();
    const includeSection = (includedResources || []).find((r) => !isForeignOffset(r.start));
    const markers = issues.map((issue) => {
      const foreign = isForeignOffset(issue.start);
      const start2 = foreign ? includeSection ? includeSection.start : 0 : issue.start;
      const end = foreign ? includeSection ? includeSection.end : 0 : issue.end;
      const startPos = model.getPositionAt(start2);
      const endPos = model.getPositionAt(end);
      const message = foreign ? `${t("In the included resource")} ${describeResourceRange(issue)}: ${issue.message}` : issue.message;
      const marker = {
        severity: issue.severity === "error" ? monaco.MarkerSeverity.Error : issue.severity === "info" ? monaco.MarkerSeverity.Info : monaco.MarkerSeverity.Warning,
        startLineNumber: startPos.lineNumber,
        startColumn: startPos.column,
        endLineNumber: endPos.lineNumber,
        endColumn: endPos.column,
        message,
        source: "LE Verifier",
        code: issueDocLink(issue.type, `${issue.message} ${typeof issue.fix === "string" ? issue.fix : ""}`)
      };
      if (issue.fix) {
        issueFixes.set(getMarkerKey(marker), issue.fix);
      }
      return marker;
    });
    monaco.editor.setModelMarkers(model, "le-verifier", markers);
    updateQueryButtonState();
  };
  let loadPromise = null;
  let loadGen = 0;
  const queryTab = document.getElementById("query-tab");
  const loadModule = () => {
    if (isLoaded)
      return Promise.resolve(true);
    if (isLoading && loadPromise)
      return loadPromise;
    const gen = ++loadGen;
    isLoading = true;
    queryTab?.classList.add("le-loading");
    loadPromise = loadProgram(gen).finally(() => {
      if (gen === loadGen) {
        isLoading = false;
        loadPromise = null;
        queryTab?.classList.remove("le-loading");
      }
    });
    return loadPromise;
  };
  const loadProgram = async (gen) => {
    const doc = panelDoc;
    resultsDisplay.textContent = t("Loading module on server...");
    try {
      const response = await fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          token: "myToken123",
          operation: "load",
          le: doc.model.getValue(),
          // The example this text came from, so the server resolves
          // relative include resources against the example's folder.
          source: doc.example || "",
          // If the document was fetched from a URL, its base URL, so
          // relative includes resolve against the remote location.
          base: doc.baseUrl || ""
        })
      });
      const res = await response.json();
      if (gen !== loadGen)
        return false;
      if (res && res.sessionModule) {
        sessionModule = res.sessionModule;
        isLoaded = true;
        lastIssues = res.issues || [];
        lastLoadError = "";
        includedResources = res.included_resources || [];
        lastTemplateDefs = res.template_defs || [];
        setCitations(doc.model, res.citations || []);
        kbModuleDisplay.textContent = `KB: ${res.kb || "unknown"}`;
        sessionModuleDisplay.textContent = `Session: ${sessionModule}`;
        if (engineSelect && !engineUserSet) {
          const urlEngine = new URLSearchParams(window.location.search).get("engine");
          if (!urlEngine && (res.target === "prolog" || res.target === "scasp")) {
            engineSelect.value = res.target;
            updateQueryButtonState();
            updateUrlSelection();
          }
        }
        currentTargetLanguage = typeof res.target === "string" ? res.target : "prolog";
        applyEnginePickerVisibility();
        graphChannel.postMessage({
          type: "module-loaded",
          data: { sessionModule }
        });
        scenarioSelect.innerHTML = `<option value="">${t("[Empty Scenario]")}</option>`;
        if (res.examples) {
          res.examples.forEach((ex) => {
            if (ex.name) {
              const option = document.createElement("option");
              option.value = ex.name;
              option.textContent = ex.name;
              scenarioSelect.appendChild(option);
            }
          });
        }
        const anotherScenarioOption = document.createElement("option");
        anotherScenarioOption.value = "___custom___";
        anotherScenarioOption.textContent = t("Another...");
        scenarioSelect.appendChild(anotherScenarioOption);
        lastKb = res.kb || "";
        lastFactImages = Array.isArray(res.fact_images) ? res.fact_images : [];
        lastTemplateImages = Array.isArray(res.template_images) ? res.template_images : [];
        lastQueries = Array.isArray(res.queries) ? res.queries : [];
        querySelect.innerHTML = `<option value="">${t("Select a query...")}</option>`;
        if (res.queries) {
          res.queries.forEach((q) => {
            const option = document.createElement("option");
            option.value = q.name;
            const label = q.le || q.template;
            const full = q.name ? `${label} (${q.name})` : label;
            const MAX_QUERY_LABEL = 70;
            if (label.length > MAX_QUERY_LABEL) {
              const suffix = q.name ? `...(${q.name})` : "...";
              option.textContent = label.slice(0, MAX_QUERY_LABEL).trimEnd() + suffix;
            } else {
              option.textContent = full;
            }
            option.title = full;
            option.dataset.template = q.template;
            querySelect.appendChild(option);
          });
        }
        const anotherQueryOption = document.createElement("option");
        anotherQueryOption.value = "___custom___";
        anotherQueryOption.textContent = t("Another...");
        querySelect.appendChild(anotherQueryOption);
        if (restoreSelection) {
          const r = restoreSelection;
          restoreSelection = null;
          if (Array.from(querySelect.options).some((o) => o.value === r.query))
            querySelect.value = r.query;
          if (Array.from(scenarioSelect.options).some((o) => o.value === r.scenario))
            scenarioSelect.value = r.scenario;
          querySelect.dispatchEvent(new Event("change"));
        }
        if (res.issues) {
          updateMarkers(res.issues);
        } else {
          updateMarkers([]);
        }
        resultsDisplay.textContent = t("Results");
        return true;
      } else {
        lastLoadError = res?.error || "Unknown error";
        resultsDisplay.textContent = t("Error loading module: ") + lastLoadError;
        updateMarkers([]);
        return false;
      }
    } catch (err) {
      if (gen !== loadGen)
        return false;
      lastLoadError = "Error connecting to server.";
      resultsDisplay.textContent = lastLoadError;
      console.error(err);
      updateMarkers([]);
      return false;
    }
  };
  function showModal(message, title = "Notice") {
    const overlay = document.createElement("div");
    overlay.style.cssText = "position:fixed;inset:0;background:rgba(0,0,0,0.5);z-index:10000;display:flex;align-items:center;justify-content:center;";
    const box = document.createElement("div");
    box.style.cssText = "background:#252526;color:#ddd;border:1px solid #555;border-radius:8px;max-width:480px;padding:20px;box-shadow:0 8px 24px rgba(0,0,0,0.5);font-family:sans-serif;";
    const h = document.createElement("div");
    h.textContent = title;
    h.style.cssText = "font-weight:bold;font-size:15px;margin-bottom:10px;";
    const p = document.createElement("div");
    p.textContent = message;
    p.style.cssText = "font-size:13px;line-height:1.5;white-space:pre-wrap;margin-bottom:16px;";
    const btn = document.createElement("button");
    btn.textContent = t("OK");
    btn.style.cssText = "float:right;padding:6px 16px;background:#0e639c;color:#fff;border:none;border-radius:4px;cursor:pointer;";
    const close = () => overlay.remove();
    btn.addEventListener("click", close);
    overlay.addEventListener("click", (e) => {
      if (e.target === overlay)
        close();
    });
    box.appendChild(h);
    box.appendChild(p);
    box.appendChild(btn);
    overlay.appendChild(box);
    document.body.appendChild(overlay);
    btn.focus();
  }
  function selectIfPresent(select, value) {
    const opt = Array.from(select.options).find((o) => o.value === value);
    if (!opt)
      return false;
    select.value = value;
    select.dispatchEvent(new Event("change"));
    return true;
  }
  async function applyUrlSelection() {
    const p = new URLSearchParams(window.location.search);
    const scenarioParam = p.get("scenario");
    const queryParam = p.get("query");
    if (!scenarioParam && !queryParam || !(p.get("example") || p.get("text")))
      return;
    const ok = await loadModule();
    if (!ok) {
      showModal("Could not load the document." + (lastLoadError ? "\n\n" + lastLoadError : ""), "Cannot select scenario/query");
      return;
    }
    const errs = lastIssues.filter((i) => i.severity === "error");
    if (errs.length > 0) {
      const list = errs.slice(0, 5).map((e) => "\u2022 " + e.message).join("\n");
      showModal("The document has errors; fix them before selecting a scenario or query:\n\n" + list, "Document has errors");
      return;
    }
    if (scenarioParam && !selectIfPresent(scenarioSelect, scenarioParam)) {
      showModal(`Scenario "${scenarioParam}" does not exist in this document.`, "Unknown scenario");
      return;
    }
    if (queryParam && !selectIfPresent(querySelect, queryParam)) {
      showModal(`Query "${queryParam}" does not exist in this document.`, "Unknown query");
      return;
    }
    const engineParam = p.get("engine");
    if (engineParam && engineSelect) {
      selectIfPresent(engineSelect, engineParam);
      updateQueryButtonState();
      applyEnginePickerVisibility();
    }
    const answerParam = p.get("answer");
    if (answerParam) {
      if (!scenarioParam || !queryParam) {
        showModal('The "answer" parameter requires both a "scenario" and a "query".', "Cannot select answer");
        return;
      }
      const n = parseInt(answerParam, 10);
      if (!Number.isInteger(n) || n < 1) {
        showModal(`Invalid answer order "${answerParam}" \u2014 expected a positive whole number.`, "Cannot select answer");
        return;
      }
      if (btnQuery.disabled) {
        showModal("The query cannot be run (the document has errors or no query is selected).", "Cannot select answer");
        return;
      }
      pendingAnswerIndex = n - 1;
      btnQuery.click();
    }
  }
  scenarioSelect.addEventListener("mouseenter", () => {
    if (!isLoaded && !isLoading)
      loadModule();
  });
  querySelect.addEventListener("mouseenter", () => {
    if (!isLoaded && !isLoading)
      loadModule();
  });
  const openPickerAfterLoad = async (select, e) => {
    if (isLoaded)
      return;
    e.preventDefault();
    document.body.classList.add("le-busy");
    let ok = false;
    try {
      ok = await loadModule();
    } finally {
      document.body.classList.remove("le-busy");
    }
    if (!ok)
      return;
    select.focus();
    try {
      select.showPicker?.();
    } catch {
    }
  };
  scenarioSelect.addEventListener("mousedown", (e) => {
    openPickerAfterLoad(scenarioSelect, e);
  });
  querySelect.addEventListener("mousedown", (e) => {
    openPickerAfterLoad(querySelect, e);
  });
  applyUrlSelection();
  const bottomPanel = document.getElementById("bottom-panel");
  const resizer = document.getElementById("resizer");
  const dragSplitter = (handle, cursor, onMove) => {
    handle.addEventListener("pointerdown", (e) => {
      if (e.pointerType === "mouse" && e.button !== 0)
        return;
      e.preventDefault();
      handle.setPointerCapture(e.pointerId);
      document.body.style.cursor = cursor;
      const move = (ev) => onMove(ev);
      const end = () => {
        handle.removeEventListener("pointermove", move);
        handle.removeEventListener("pointerup", end);
        handle.removeEventListener("pointercancel", end);
        document.body.style.cursor = "default";
      };
      handle.addEventListener("pointermove", move);
      handle.addEventListener("pointerup", end);
      handle.addEventListener("pointercancel", end);
    });
  };
  dragSplitter(resizer, "ns-resize", (e) => {
    const offsetTop = e.clientY;
    const windowHeight = window.innerHeight;
    const headerHeight = container.getBoundingClientRect().top;
    const newContainerHeight = offsetTop - headerHeight;
    const newPanelHeight = windowHeight - offsetTop - resizer.offsetHeight;
    if (newContainerHeight > 100 && newPanelHeight > 100) {
      container.style.height = `${newContainerHeight}px`;
      bottomPanel.style.height = `${newPanelHeight}px`;
      editor.layout();
    }
  });
  const resultsResizer = document.getElementById("results-resizer");
  const answersPanel = document.getElementById("answers-panel");
  dragSplitter(resultsResizer, "ew-resize", (e) => {
    const resultsArea = document.getElementById("results-area");
    const rect = resultsArea.getBoundingClientRect();
    const offsetLeft = e.clientX - rect.left;
    const percentage = offsetLeft / rect.width * 100;
    if (percentage > 10 && percentage < 90) {
      answersPanel.style.width = `${percentage}%`;
    }
  });
  let answersList = document.getElementById("answers-list");
  let explanationTree = document.getElementById("explanation-tree");
  const makeExplanationView = (answersList2, explanationTree2) => new ExplanationView({
    answersList: answersList2,
    explanationTree: explanationTree2,
    explanationTitle: document.getElementById("explanation-title") || void 0,
    menus: {
      answerContextMenu: document.getElementById("answer-context-menu"),
      menuCopyAnswer: document.getElementById("menu-copy-answer"),
      explanationContextMenu: document.getElementById("explanation-context-menu"),
      menuCopyExplanation: document.getElementById("menu-copy-explanation"),
      menuCopyMermaid: document.getElementById("menu-copy-mermaid"),
      menuGotoOriginal: document.getElementById("menu-goto-original"),
      answerTooltip: document.getElementById("answer-tooltip"),
      titleMenu: document.getElementById("explanation-title-menu"),
      menuShowStrongest: document.getElementById("menu-show-strongest"),
      menuExplanationDrill: document.getElementById("menu-explanation-drill"),
      menuBentoBox: document.getElementById("menu-bento-box") || void 0
    },
    onAddScenario: (scenarioText) => {
      restoreSelection = { query: querySelect.value, scenario: scenarioSelect.value };
      applyScenarioBlock(scenarioText);
    },
    onOpenBento: (why, answer) => {
      localStorage.setItem("le_bento_box_data", JSON.stringify({ kbName: lastKb, answer, why, factImages: lastFactImages, templateImages: lastTemplateImages }));
      const currentTheme = document.body.className.includes("light-theme") ? "light-theme" : document.body.className.includes("hc-theme") ? "hc-theme" : "";
      window.open(`bento-box.html?theme=${currentTheme}&v=${Date.now()}`, "_blank");
    },
    onOpenDrill: (why) => {
      if (!sessionModule) {
        showModal("Load the module and run a query first.", "Explanation Drill");
        return;
      }
      localStorage.setItem("le_explanation_drill_data", JSON.stringify({
        source: programText(),
        sourceExample: panelDoc.example || "",
        sourceBase: panelDoc.baseUrl || "",
        sessionModule,
        kbName: lastKb,
        why
      }));
      const currentTheme = document.body.className.includes("light-theme") ? "light-theme" : document.body.className.includes("hc-theme") ? "hc-theme" : "";
      window.open(`explanation-drill.html?theme=${currentTheme}&v=${Date.now()}`, "_blank");
    },
    failedNodePrefix: () => failedNodePrefix,
    hierarchicalNumbering: () => showHierarchicalNumbering,
    // "Keep going" on answers a query found before its time ran out: the
    // same query again, with more time
    onKeepGoing: (timeLimit) => {
      nextQueryTimeLimit = timeLimit;
      document.getElementById("btn-query")?.click();
    },
    onNavigate: (start2, end) => {
      showProgramInEditor();
      const model = editor.getModel();
      const startPos = model.getPositionAt(start2);
      const endPos = model.getPositionAt(end);
      const range = new monaco.Range(startPos.lineNumber, startPos.column, endPos.lineNumber, endPos.column);
      editor.setSelection(range);
      editor.revealRangeInCenter(range);
      editor.focus();
    },
    onSelectAnswer: (index) => setAnswerInUrl(index),
    documentContext: () => ({
      source: panelDoc.example || "",
      base: panelDoc.baseUrl || ""
    })
  });
  let explView = makeExplanationView(answersList, explanationTree);
  const debugPanel = document.getElementById("debug-panel");
  const debugStack = document.getElementById("debug-stack");
  const debugVariables = document.getElementById("debug-variables");
  const debugStatus = document.getElementById("debug-status");
  const debugContinue = document.getElementById("debug-continue");
  const debugStep = document.getElementById("debug-step");
  const debugStop = document.getElementById("debug-stop");
  const debugNext = document.getElementById("debug-next");
  const setDebugButtons = (enabled) => {
    debugContinue.disabled = debugStep.disabled = debugNext.disabled = debugStop.disabled = !enabled;
  };
  const debugClose = document.getElementById("debug-panel-close");
  let debugFrames = [];
  let debugSelectedFrameId = 1;
  const debugHeader = document.getElementById("debug-panel-header");
  let dapSocket = null;
  let dapSeq = 1;
  let debugDecorations = [];
  const breakpointLines = /* @__PURE__ */ new Map();
  let breakpointDecorations = [];
  const modelBreakpoints = (model) => {
    const key = model.uri.toString();
    if (!breakpointLines.has(key))
      breakpointLines.set(key, /* @__PURE__ */ new Set());
    return breakpointLines.get(key);
  };
  const renderBreakpoints = () => {
    const model = editor.getModel();
    if (!model)
      return;
    breakpointDecorations = editor.deltaDecorations(
      breakpointDecorations,
      [...modelBreakpoints(model)].filter((l) => l <= model.getLineCount()).map((line) => ({
        range: new monaco.Range(line, 1, line, 1),
        options: { glyphMarginClassName: "debug-breakpoint-glyph", glyphMarginHoverMessage: { value: t("Breakpoint") } }
      }))
    );
  };
  const sendBreakpoints = () => {
    const model = programModel();
    if (!model)
      return;
    const lines = [...modelBreakpoints(model)].filter((l) => l <= model.getLineCount()).sort((a, b) => a - b);
    sendDapRequest("setBreakpoints", {
      source: { path: model.uri.toString() },
      breakpoints: lines.map((line) => ({
        line,
        startOffset: model.getOffsetAt({ lineNumber: line, column: 1 }),
        endOffset: model.getOffsetAt({ lineNumber: line, column: model.getLineMaxColumn(line) })
      }))
    });
  };
  editor.onMouseDown((e) => {
    if (e.target.type !== monaco.editor.MouseTargetType.GUTTER_GLYPH_MARGIN || !e.target.position)
      return;
    const bps = modelBreakpoints(editor.getModel());
    const line = e.target.position.lineNumber;
    if (bps.has(line))
      bps.delete(line);
    else
      bps.add(line);
    renderBreakpoints();
    sendBreakpoints();
  });
  editor.onDidChangeModel(() => renderBreakpoints());
  const sendDapRequest = (command, args = {}) => {
    if (!dapSocket || dapSocket.readyState !== WebSocket.OPEN)
      return;
    const request = {
      seq: dapSeq++,
      type: "request",
      command,
      arguments: args
    };
    console.log("Sending DAP Request:", request);
    dapSocket.send(JSON.stringify(request));
  };
  const startTrace = async () => {
    if (!isLoaded) {
      const success = await loadModule();
      if (!success)
        return;
    }
    const scenario = scenarioSelect.value;
    const query = querySelect.value;
    const customScenario = scenario === "___custom___" ? customScenarioText.value : null;
    const customQuery = query === "___custom___" ? customQueryText.value : null;
    debugPanel.style.display = "flex";
    debugStatus.textContent = t("Connecting to debugger...");
    debugStack.innerHTML = "";
    debugVariables.innerHTML = "";
    setDebugButtons(true);
    const protocol = window.location.protocol === "https:" ? "wss:" : "ws:";
    const wsUrl = `${protocol}//${window.location.host}/dap?sessionModule=${sessionModule}`;
    if (dapSocket)
      dapSocket.close();
    dapSocket = new WebSocket(wsUrl);
    dapSocket.onopen = () => {
      debugStatus.textContent = t("Debugger connected. Initializing...");
      sendDapRequest("initialize", { adapterID: "le-debug" });
      sendDapRequest("launch", {});
      sendBreakpoints();
      fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          token: "myToken123",
          operation: "answeringQuery",
          sessionModule,
          query,
          scenario,
          customScenario,
          customQuery,
          debug: true,
          detailedFailures,
          hideRepeated: hideRepeatedExplanations,
          largerImportantReasons
        })
      }).then((res) => res.json()).then((data) => {
        console.log("Debug query finished", data);
        debugStatus.textContent = data && data.interrupted ? t("Trace stopped.") : t("Query finished.");
        setDebugButtons(false);
        debugDecorations = editor.deltaDecorations(debugDecorations, []);
      }).catch((err) => {
        console.error("Debug query failed", err);
        debugStatus.textContent = t("Query failed.");
        setDebugButtons(false);
        debugDecorations = editor.deltaDecorations(debugDecorations, []);
      });
    };
    dapSocket.onmessage = (event) => {
      const msg = JSON.parse(event.data);
      console.log("DAP Message:", msg);
      if (msg.type === "event" && msg.event === "stopped") {
        const portText = {
          call: "Stopped: the goal is about to be proved.",
          exit: "Stopped: the goal is proved.",
          fail: "Stopped: the goal cannot be proved.",
          exception: "Stopped: an error happened in the goal."
        };
        const port = msg.body && msg.body.port;
        debugStatus.textContent = msg.body && msg.body.reason === "breakpoint" ? t("Stopped at a breakpoint.") : t(portText[port] || "Stopped.");
        sendDapRequest("stackTrace", { threadId: 1 });
      } else if (msg.type === "response" && msg.success) {
        if (msg.command === "stackTrace") {
          debugFrames = msg.body.stackFrames || [];
          renderStack(debugFrames);
          if (debugFrames.length > 0)
            selectFrame(debugFrames[0].id);
        } else if (msg.command === "scopes") {
          if (msg.body.scopes && msg.body.scopes.length > 0) {
            sendDapRequest("variables", { variablesReference: msg.body.scopes[0].variablesReference });
          }
        } else if (msg.command === "variables") {
          renderVariables(msg.body.variables);
        }
      } else if (msg.type === "response" && !msg.success) {
        console.error(`DAP Command failed: ${msg.command}`, msg.message);
      }
    };
    dapSocket.onclose = () => {
      debugStatus.textContent = t("Debugger disconnected.");
      setDebugButtons(false);
      debugDecorations = editor.deltaDecorations(debugDecorations, []);
    };
  };
  const renderStack = (frames) => {
    debugStack.innerHTML = "";
    const model = programModel();
    [...frames].reverse().forEach((f) => {
      const div = document.createElement("div");
      div.className = "stack-frame";
      div.dataset.frameId = String(f.id);
      if (f.id === 1)
        div.classList.add("executing");
      const pos = f.offset !== void 0 && !isForeignOffset(f.offset) ? model.getPositionAt(f.offset) : { lineNumber: 1, column: 1 };
      const nameSpan = document.createElement("span");
      nameSpan.className = "stack-frame-name";
      nameSpan.textContent = f.name;
      div.appendChild(nameSpan);
      const sourceSpan = document.createElement("span");
      sourceSpan.className = "stack-frame-source";
      sourceSpan.textContent = `${f.source.name}:${pos.lineNumber}`;
      div.appendChild(sourceSpan);
      div.onclick = () => selectFrame(f.id);
      debugStack.appendChild(div);
    });
  };
  const highlightFrameRange = (f) => {
    showProgramInEditor();
    const model = editor.getModel();
    if (!f || f.offset === void 0 || isForeignOffset(f.offset)) {
      debugDecorations = editor.deltaDecorations(debugDecorations, []);
      return;
    }
    const start2 = model.getPositionAt(f.offset);
    const hasSpan = f.endOffset !== void 0 && f.endOffset > f.offset;
    const end = hasSpan ? model.getPositionAt(f.endOffset) : start2;
    const range = new monaco.Range(start2.lineNumber, start2.column, end.lineNumber, end.column);
    editor.revealRangeInCenterIfOutsideViewport(range);
    debugDecorations = editor.deltaDecorations(debugDecorations, [
      {
        range: new monaco.Range(start2.lineNumber, 1, start2.lineNumber, 1),
        options: { isWholeLine: true, className: "debug-line-highlight", glyphMarginClassName: "debug-anchor-glyph" }
      },
      ...hasSpan ? [{
        range,
        options: { className: "debug-range-highlight", inlineClassName: "debug-range-highlight" }
      }] : []
    ]);
  };
  const selectFrame = (frameId) => {
    debugSelectedFrameId = frameId;
    const f = debugFrames.find((fr) => fr.id === frameId);
    document.querySelectorAll(".stack-frame").forEach((el) => {
      el.classList.toggle("selected", el.dataset.frameId === String(frameId));
    });
    if (f)
      highlightFrameRange(f);
    sendDapRequest("scopes", { frameId });
  };
  const renderVariables = (vars) => {
    debugVariables.innerHTML = "";
    if (!vars || vars.length === 0) {
      const empty = document.createElement("div");
      empty.style.padding = "4px 6px";
      empty.style.color = "#888";
      empty.textContent = t("No variables for this call.");
      debugVariables.appendChild(empty);
      return;
    }
    vars.forEach((v) => {
      const div = document.createElement("div");
      div.style.padding = "2px 5px";
      div.style.fontFamily = "monospace";
      const name = document.createElement("span");
      name.className = "debug-var-name";
      name.textContent = v.name;
      const val = document.createElement("span");
      const unbound = v.value === "(unbound)";
      val.className = unbound ? "debug-var-unbound" : "debug-var-value";
      val.textContent = unbound ? " = ?" : ` = ${v.value}`;
      div.appendChild(name);
      div.appendChild(val);
      debugVariables.appendChild(div);
    });
  };
  btnTrace.addEventListener("click", startTrace);
  debugContinue.onclick = () => sendDapRequest("continue", { threadId: 1 });
  debugStep.onclick = () => sendDapRequest("stepIn", { threadId: 1 });
  debugNext.onclick = () => sendDapRequest("next", { threadId: 1 });
  window.addEventListener("keydown", (e) => {
    if (debugPanel.style.display === "none" || debugStep.disabled)
      return;
    const button = e.key === "F5" ? debugContinue : e.key === "F10" ? debugNext : e.key === "F11" ? debugStep : null;
    if (!button)
      return;
    e.preventDefault();
    button.click();
  });
  debugStop.onclick = () => {
    sendDapRequest("disconnect", {});
    debugStatus.textContent = t("Trace stopped.");
    setDebugButtons(false);
    debugDecorations = editor.deltaDecorations(debugDecorations, []);
  };
  debugClose.onclick = () => {
    debugPanel.style.display = "none";
    debugDecorations = editor.deltaDecorations(debugDecorations, []);
    if (dapSocket) {
      sendDapRequest("disconnect");
      dapSocket.close();
    }
  };
  let isDraggingDebug = false;
  let debugStartX, debugStartY;
  let debugStartLeft, debugStartTop;
  debugHeader.onmousedown = (e) => {
    isDraggingDebug = true;
    debugStartX = e.clientX;
    debugStartY = e.clientY;
    debugStartLeft = debugPanel.offsetLeft;
    debugStartTop = debugPanel.offsetTop;
    document.body.style.userSelect = "none";
  };
  document.addEventListener("mousemove", (e) => {
    if (!isDraggingDebug)
      return;
    const dx = e.clientX - debugStartX;
    const dy = e.clientY - debugStartY;
    debugPanel.style.left = `${debugStartLeft + dx}px`;
    debugPanel.style.top = `${debugStartTop + dy}px`;
  });
  document.addEventListener("mouseup", () => {
    isDraggingDebug = false;
    document.body.style.userSelect = "auto";
  });
  const btnInterruptQuery = document.getElementById("btn-interrupt-query");
  let interruptTimer;
  const showInterruptSoon = () => {
    clearTimeout(interruptTimer);
    btnInterruptQuery.style.display = "none";
    btnInterruptQuery.disabled = false;
    interruptTimer = window.setTimeout(() => {
      btnInterruptQuery.style.display = "";
      document.body.style.cursor = "wait";
    }, 2e3);
  };
  const hideInterrupt = () => {
    clearTimeout(interruptTimer);
    interruptTimer = void 0;
    btnInterruptQuery.style.display = "none";
    document.body.style.cursor = "";
  };
  btnInterruptQuery.addEventListener("click", () => {
    btnInterruptQuery.disabled = true;
    btnInterruptQuery.textContent = t("Interrupting\u2026");
    fetch("/leapi", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ token: "myToken123", operation: "interruptQuery", sessionModule })
    }).catch(() => {
    }).finally(() => {
      btnInterruptQuery.textContent = t("Interrupt");
    });
  });
  btnQuery.addEventListener("click", async () => {
    if (!isLoaded) {
      const success = await loadModule();
      if (!success)
        return;
    }
    const scenario = scenarioSelect.value;
    const query = querySelect.value;
    const customScenario = scenario === "___custom___" ? customScenarioText.value : null;
    const customQuery = query === "___custom___" ? customQueryText.value : null;
    if (!query) {
      resultsDisplay.textContent = t("Please select a query.");
      return;
    }
    if (query === "___custom___" && !customQuery) {
      resultsDisplay.textContent = t("Please enter a custom query.");
      return;
    }
    const wantAnswer = pendingAnswerIndex;
    pendingAnswerIndex = null;
    const view = explView;
    const answersEl = answersList;
    answersList.innerHTML = '<div style="color: #888;">Executing query...</div>';
    explanationTree.innerHTML = "";
    showInterruptSoon();
    const engine = engineSelect ? engineSelect.value : "prolog";
    const timeLimit = nextQueryTimeLimit;
    nextQueryTimeLimit = null;
    try {
      const runAnsweringQuery = () => fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(
          engine === "scasp" ? {
            token: "myToken123",
            operation: "scaspQuery",
            sessionModule,
            le: editor.getValue(),
            query,
            scenario,
            customScenario,
            customQuery
          } : {
            token: "myToken123",
            operation: "answeringQuery",
            sessionModule,
            query,
            scenario,
            customScenario,
            customQuery,
            detailedFailures,
            hideRepeated: hideRepeatedExplanations,
            largerImportantReasons,
            ...timeLimit ? { timeLimit } : {}
          }
        )
      }).then((r) => r.json());
      let res = await runAnsweringQuery();
      if (res && res.session_expired) {
        isLoaded = false;
        if (await loadModule()) {
          scenarioSelect.value = scenario;
          querySelect.value = query;
          res = await runAnsweringQuery();
        }
      }
      if (engine === "scasp" && res && Array.isArray(res.problems)) {
        answersEl.innerHTML = "";
        const note = document.createElement("div");
        note.style.color = "#b00";
        note.textContent = res.error;
        answersEl.appendChild(note);
        showRefusal(res);
        return;
      }
      const nResults = res && res.results ? res.results.length : 0;
      let target = 0;
      if (wantAnswer !== null) {
        if (nResults > 0 && wantAnswer >= 0 && wantAnswer < nResults)
          target = wantAnswer;
        else if (nResults > 0)
          showModal(`Answer ${wantAnswer + 1} does not exist \u2014 the query has ${nResults} answer(s) in this scenario.`, "No such answer");
        else if (res && res.why)
          showModal("The query has no answers (it is false in this scenario), so there is no answer to select.", "No such answer");
      }
      view.showResults(res, target);
    } catch (err) {
      answersEl.textContent = t("Error executing query.");
      console.error(err);
    } finally {
      hideInterrupt();
    }
  });
  const flipModal = document.getElementById("flip-modal");
  const flipGoal = document.getElementById("flip-goal");
  const flipNot = document.getElementById("flip-not");
  const flipPhrase = (key) => {
    const lang = detectProgramLanguage(programText());
    return kwPhrases(lang, key)[0] || kwPhrases("en", key)[0] || "";
  };
  const closeFlip = () => {
    if (flipModal)
      flipModal.style.display = "none";
  };
  document.getElementById("flip-close")?.addEventListener("click", closeFlip);
  document.getElementById("flip-cancel")?.addEventListener("click", closeFlip);
  flipModal?.addEventListener("click", (e) => {
    if (e.target === flipModal)
      closeFlip();
  });
  document.getElementById("btn-flip")?.addEventListener("click", async () => {
    if (!flipModal || !flipGoal || !flipNot)
      return;
    if (!isLoaded) {
      const ok = await loadModule();
      if (!ok)
        return;
    }
    const opener = flipPhrase("flip_query");
    const notWords = flipPhrase("not_the_case");
    let goal = "";
    let negate = false;
    const named = lastQueries.find((x) => x.name === querySelect.value);
    const current = querySelect.value === "___custom___" ? customQueryText.value.trim() : named ? String(named.le || "") : "";
    if (current && opener && current.toLowerCase().startsWith(opener.toLowerCase())) {
      goal = current.slice(opener.length).trim().replace(/\.$/, "");
      if (notWords && goal.toLowerCase().startsWith(notWords.toLowerCase())) {
        negate = true;
        goal = goal.slice(notWords.length).trim();
      }
    } else if (explView.selectedAnswer) {
      goal = explView.selectedAnswer;
      negate = true;
    } else {
      goal = current;
    }
    document.getElementById("flip-opener").textContent = `${opener} \u2026`;
    document.getElementById("flip-not-words").textContent = notWords;
    flipNot.checked = negate;
    flipGoal.value = goal;
    flipModal.style.display = "flex";
    flipGoal.focus();
  });
  document.getElementById("flip-run")?.addEventListener("click", () => {
    if (!flipGoal || !flipNot)
      return;
    const goal = flipGoal.value.trim().replace(/\.$/, "");
    if (!goal)
      return;
    const text = `${flipPhrase("flip_query")} ${flipNot.checked ? flipPhrase("not_the_case") + " " : ""}${goal}`;
    querySelect.value = "___custom___";
    customQueryContainer.style.display = "flex";
    customQueryText.value = text;
    updateQueryButtonState();
    updateUrlSelection();
    closeFlip();
    btnQuery.click();
  });
  const casesModal = document.getElementById("cases-modal");
  const casesGoal = document.getElementById("cases-goal");
  let casesKey = "cases_query";
  const closeCases = () => {
    if (casesModal)
      casesModal.style.display = "none";
  };
  document.getElementById("cases-close")?.addEventListener("click", closeCases);
  document.getElementById("cases-cancel")?.addEventListener("click", closeCases);
  casesModal?.addEventListener("click", (e) => {
    if (e.target === casesModal)
      closeCases();
  });
  const openCases = async (key) => {
    if (!casesModal || !casesGoal)
      return;
    if (!isLoaded) {
      const ok = await loadModule();
      if (!ok)
        return;
    }
    casesKey = key;
    const lang = detectProgramLanguage(programText());
    const named = lastQueries.find((x) => x.name === querySelect.value);
    let goal = (querySelect.value === "___custom___" ? customQueryText.value : named ? String(named.le || "") : "").trim().replace(/\.$/, "");
    const openers = ["cases_query", "case_exists_query", "flip_query"].flatMap((k) => [...kwPhrases(lang, k), ...kwPhrases("en", k)]).sort((a, b) => b.length - a.length);
    const opener = openers.find((o) => goal.toLowerCase().startsWith(o.toLowerCase()));
    if (opener)
      goal = goal.slice(opener.length).trim();
    document.getElementById("cases-opener").textContent = `${flipPhrase(key)} \u2026`;
    document.getElementById("cases-help-all").style.display = key === "cases_query" ? "" : "none";
    document.getElementById("cases-help-one").style.display = key === "cases_query" ? "none" : "";
    casesGoal.value = goal;
    casesModal.style.display = "flex";
    casesGoal.focus();
  };
  document.getElementById("menu-find-cases-all")?.addEventListener("click", () => openCases("cases_query"));
  document.getElementById("menu-find-cases-one")?.addEventListener("click", () => openCases("case_exists_query"));
  document.getElementById("cases-run")?.addEventListener("click", () => {
    if (!casesGoal)
      return;
    const goal = casesGoal.value.trim().replace(/\.$/, "");
    if (!goal)
      return;
    querySelect.value = "___custom___";
    customQueryContainer.style.display = "flex";
    customQueryText.value = `${flipPhrase(casesKey)} ${goal}`;
    updateQueryButtonState();
    updateUrlSelection();
    closeCases();
    btnQuery.click();
  });
  const btnProofGame = document.getElementById("btn-proof-game");
  btnProofGame.addEventListener("click", async () => {
    if (!isLoaded) {
      const success = await loadModule();
      if (!success)
        return;
    }
    const scenario = scenarioSelect.value;
    const query = querySelect.value;
    const customScenario = scenario === "___custom___" ? customScenarioText.value : null;
    const customQuery = query === "___custom___" ? customQueryText.value : null;
    if (!query) {
      alert(t("Please select a query for the Proof Game."));
      return;
    }
    try {
      const runGetGameData = () => fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          token: "myToken123",
          operation: "getGameData",
          sessionModule,
          query,
          scenario,
          customScenario,
          customQuery,
          detailedFailures,
          hideRepeated: hideRepeatedExplanations,
          largerImportantReasons
        })
      }).then((r) => r.json());
      let res = await runGetGameData();
      if (res && res.session_expired) {
        isLoaded = false;
        if (await loadModule()) {
          scenarioSelect.value = scenario;
          querySelect.value = query;
          res = await runGetGameData();
        }
      }
      if (res && res.gameData) {
        const text = programText();
        res.gameData.rules = res.gameData.rules.map((rule) => {
          if (rule.start !== void 0 && rule.end !== void 0) {
            const ruleText = text.substring(rule.start, rule.end);
            const lines = ruleText.split("\n").map((l) => l.trim()).filter((l) => l.length > 0);
            let exactHead = null;
            let exactBody = null;
            if (lines.length > 1) {
              exactHead = lines[0].replace(/:$/, "").replace(/^(?:only\s+if|if)\b/i, "").trim();
              let bodyLines = lines.slice(1);
              if (bodyLines[0].toLowerCase() === "if" || bodyLines[0].toLowerCase() === "only if") {
                bodyLines = bodyLines.slice(1);
              }
              exactBody = bodyLines.map((l) => l.replace(/^(?:only\s+if|if|and|or)\b/i, "").replace(/\b(?:and|or)$/i, "").replace(/\.$/, "").trim());
            } else if (lines.length === 1) {
              const match = lines[0].match(/\b(?:only\s+if|if)\b/i);
              if (match) {
                exactHead = lines[0].substring(0, match.index).replace(/:$/, "").trim();
                const bodyStr = lines[0].substring(match.index + match[0].length).replace(/\.$/, "").trim();
                exactBody = bodyStr.split(/\band\b|\bor\b/i).map((s) => s.trim());
              }
            }
            if (exactHead && exactBody && exactBody.length === rule.body.length) {
              rule.head = exactHead;
              rule.body = exactBody;
            }
          }
          return rule;
        });
        res.gameData.facts = res.gameData.facts.map((fact) => {
          if (fact.start !== void 0 && fact.end !== void 0 && fact.start !== 0) {
            const factText = text.substring(fact.start, fact.end).replace(/\.$/, "").trim();
            if (factText) {
              fact.fact = factText;
            }
          }
          return fact;
        });
        res.gameData.request = {
          token: "myToken123",
          operation: "getGameData",
          sessionModule,
          query,
          scenario,
          customScenario,
          customQuery,
          detailedFailures,
          hideRepeated: hideRepeatedExplanations,
          largerImportantReasons
        };
        res.gameData.source = text;
        res.gameData.sourceExample = panelDoc.example || "";
        res.gameData.sourceBase = panelDoc.baseUrl || "";
        localStorage.setItem("le_proof_game_data", JSON.stringify(res.gameData));
        const currentTheme = document.body.className.includes("light-theme") ? "light-theme" : document.body.className.includes("hc-theme") ? "hc-theme" : "";
        window.open(`proof-game.html?theme=${currentTheme}&v=${Date.now()}`, "_blank");
      } else if (res && res.error) {
        alert(t("Could not open the Proof Game:\n\n") + res.error);
      } else {
        alert(t("Failed to get game data from server."));
      }
    } catch (err) {
      console.error(err);
      alert(t("Error connecting to server for game data."));
    }
  });
  window.addEventListener("message", (event) => {
    if (event.data && event.data.type === "le-highlight" && event.data.loc) {
      const loc = event.data.loc;
      if (loc.start !== void 0 && loc.end !== void 0 && !isForeignOffset(loc.start)) {
        showProgramInEditor();
        const model = editor.getModel();
        const startPos = model.getPositionAt(loc.start);
        const endPos = model.getPositionAt(loc.end);
        editor.setSelection(new monaco.Range(
          startPos.lineNumber,
          startPos.column,
          endPos.lineNumber,
          endPos.column
        ));
        editor.revealRangeInCenter(new monaco.Range(
          startPos.lineNumber,
          startPos.column,
          endPos.lineNumber,
          endPos.column
        ));
        if (!event.data.noFocus)
          editor.focus();
      }
    }
  });
  document.getElementById("menu-scenario-editor")?.addEventListener("click", async () => {
    adoptActiveAsProgram();
    if (!isLoaded)
      await loadModule();
    const data = {
      source: programText(),
      // the templates of included resources (from the last load), and
      // where the program came from — for "Write it in English" from a document
      templateDefs: lastTemplateDefs,
      example: panelDoc.example || "",
      base: panelDoc.baseUrl || ""
    };
    localStorage.setItem("le_scenario_editor_data", JSON.stringify(data));
    const currentTheme = document.body.className.includes("light-theme") ? "light-theme" : document.body.className.includes("hc-theme") ? "hc-theme" : "";
    window.open(`scenario-editor.html?theme=${currentTheme}&v=${Date.now()}`, "_blank");
  });
  document.getElementById("menu-query-editor")?.addEventListener("click", async () => {
    const data = { source: programText() };
    localStorage.setItem("le_query_editor_data", JSON.stringify(data));
    const currentTheme = document.body.className.includes("light-theme") ? "light-theme" : document.body.className.includes("hc-theme") ? "hc-theme" : "";
    window.open(`query-editor.html?theme=${currentTheme}&v=${Date.now()}`, "_blank");
  });
  document.getElementById("btn-variations")?.addEventListener("click", async () => {
    if (!isLoaded) {
      const ok = await loadModule();
      if (!ok)
        return;
    }
    const data = {
      source: programText(),
      kbName: lastKb,
      // the templates of included resources, and where the program came
      // from (its own load resolves its includes against it)
      templateDefs: lastTemplateDefs,
      example: panelDoc.example || "",
      base: panelDoc.baseUrl || "",
      queries: lastQueries.map((q) => ({ name: q.name, label: q.le || q.template })),
      selectedScenario: scenarioSelect.value === "___custom___" ? "" : scenarioSelect.value,
      selectedQuery: querySelect.value === "___custom___" ? "" : querySelect.value
    };
    localStorage.setItem("le_scenario_variations_data", JSON.stringify(data));
    const currentTheme = document.body.className.includes("light-theme") ? "light-theme" : document.body.className.includes("hc-theme") ? "hc-theme" : "";
    window.open(`scenario-variations.html?theme=${currentTheme}&v=${Date.now()}`, "_blank");
  });
  scenarioChannel.onmessage = (event) => {
    const msg = event.data;
    if (!msg || msg.type !== "insert-scenario" || typeof msg.blockText !== "string")
      return;
    applyScenarioBlock(msg.blockText, msg.replaceName);
  };
  const applyScenarioBlock = (blockText0, replaceName) => {
    showProgramInEditor();
    const model = editor.getModel();
    if (!model)
      return;
    const source = editor.getValue();
    const blocks = parseScenarioBlocks(source);
    const target = replaceName ? blocks.find((b) => b.name === replaceName) : null;
    let blockText = blockText0;
    if (!target) {
      const m = /^(\s*\S+\s+)(\S+)(\s)/.exec(blockText);
      if (m) {
        const used = new Set(blocks.map((b) => b.name));
        let name = m[2], k = 2;
        while (used.has(name))
          name = `${m[2]}_${k++}`;
        blockText = m[1] + name + blockText.slice(m[1].length + m[2].length);
      }
    }
    let startOff, endOff, text;
    if (target) {
      startOff = target.start;
      endOff = target.end;
      text = blockText;
    } else {
      const last = blocks.length ? blocks[blocks.length - 1] : null;
      const insertAt = last ? last.end : source.length;
      const before = source.slice(0, insertAt).replace(/\s*$/, "");
      startOff = insertAt;
      endOff = insertAt;
      text = (before.length ? "\n\n" : "") + blockText + "\n";
    }
    const startPos = model.getPositionAt(startOff);
    const endPos = model.getPositionAt(endOff);
    const range = new monaco.Range(startPos.lineNumber, startPos.column, endPos.lineNumber, endPos.column);
    editor.executeEdits("scenario-editor", [{ range, text, forceMoveMarkers: true }]);
    const newEndPos = model.getPositionAt(startOff + text.length);
    editor.setSelection(new monaco.Range(startPos.lineNumber, startPos.column, newEndPos.lineNumber, newEndPos.column));
    editor.revealRangeInCenter(range);
    editor.focus();
    isLoaded = false;
  };
  queryChannel.onmessage = (event) => {
    const msg = event.data;
    if (!msg || msg.type !== "insert-query" || typeof msg.blockText !== "string")
      return;
    showProgramInEditor();
    const model = editor.getModel();
    if (!model)
      return;
    const source = editor.getValue();
    const blocks = parseQueryBlocks(source);
    const target = msg.replaceName ? blocks.find((b) => b.name === msg.replaceName) : null;
    let startOff, endOff, text;
    if (target) {
      startOff = target.start;
      endOff = target.end;
      text = msg.blockText;
    } else {
      const last = blocks.length ? blocks[blocks.length - 1] : null;
      const insertAt = last ? last.end : source.length;
      const before = source.slice(0, insertAt).replace(/\s*$/, "");
      startOff = insertAt;
      endOff = insertAt;
      text = (before.length ? "\n\n" : "") + msg.blockText + "\n";
    }
    const startPos = model.getPositionAt(startOff);
    const endPos = model.getPositionAt(endOff);
    const range = new monaco.Range(startPos.lineNumber, startPos.column, endPos.lineNumber, endPos.column);
    editor.executeEdits("query-editor", [{ range, text, forceMoveMarkers: true }]);
    const newEndPos = model.getPositionAt(startOff + text.length);
    editor.setSelection(new monaco.Range(startPos.lineNumber, startPos.column, newEndPos.lineNumber, newEndPos.column));
    editor.revealRangeInCenter(range);
    editor.focus();
    isLoaded = false;
  };
  const assistantInput = document.getElementById("assistant-input");
  const btnAssistantSend = document.getElementById("btn-assistant-send");
  let assistantHistory = document.getElementById("assistant-history");
  const assistantGreeting = assistantHistory.firstElementChild?.cloneNode(true);
  const btnAssistantInterrupt = document.getElementById("btn-assistant-interrupt");
  const assistantProgress = document.getElementById("assistant-progress");
  const assistantProgressText = document.getElementById("assistant-progress-text");
  const assistantModeToggle = document.getElementById("assistant-mode-toggle");
  if (assistantModeToggle) {
    const savedMode = localStorage.getItem("le-assistant-mode") || "light";
    assistantModeToggle.checked = savedMode === "light";
    assistantModeToggle.addEventListener("change", () => {
      localStorage.setItem("le-assistant-mode", assistantModeToggle.checked ? "light" : "deep");
    });
  }
  let assistantStartTime = null;
  const addChatMessage = (role, text, details, history = assistantHistory) => {
    const msg = document.createElement("div");
    msg.className = `chat-message ${role}`;
    const content = document.createElement("div");
    content.className = "message-content";
    const markedLib = window.marked;
    console.log("LE Assistant: marked library found:", !!markedLib, typeof markedLib);
    if (role === "assistant" && markedLib) {
      try {
        let html = "";
        if (typeof markedLib.parse === "function") {
          html = markedLib.parse(text);
        } else if (typeof markedLib === "function") {
          html = markedLib(text);
        } else if (markedLib.marked && typeof markedLib.marked.parse === "function") {
          html = markedLib.marked.parse(text);
        }
        if (html) {
          console.log("LE Assistant: Markdown parsed successfully");
          content.innerHTML = html;
          content.querySelectorAll("a").forEach((a) => a.target = "_blank");
        } else {
          console.warn("LE Assistant: Markdown parsing returned empty string");
          content.textContent = text;
        }
      } catch (e) {
        console.error("LE Assistant: Markdown parsing failed:", e);
        content.textContent = text;
      }
    } else {
      if (role === "assistant")
        console.warn("LE Assistant: marked library not found on window");
      content.textContent = text;
    }
    msg.appendChild(content);
    if (details) {
      const detailsEl = document.createElement("details");
      detailsEl.style.marginTop = "8px";
      detailsEl.style.fontSize = "11px";
      detailsEl.style.borderTop = "1px solid rgba(255,255,255,0.1)";
      detailsEl.style.paddingTop = "5px";
      const summary = document.createElement("summary");
      summary.textContent = t("System Logs (stderr)");
      summary.style.cursor = "pointer";
      summary.style.opacity = "0.6";
      summary.style.outline = "none";
      detailsEl.appendChild(summary);
      const pre = document.createElement("pre");
      pre.textContent = details;
      pre.style.margin = "5px 0 0 0";
      pre.style.whiteSpace = "pre-wrap";
      pre.style.maxHeight = "150px";
      pre.style.overflowY = "auto";
      pre.style.background = "rgba(0,0,0,0.2)";
      pre.style.padding = "5px";
      pre.style.borderRadius = "3px";
      pre.style.fontFamily = "monospace";
      detailsEl.appendChild(pre);
      msg.appendChild(detailsEl);
    }
    history.appendChild(msg);
    history.scrollTop = history.scrollHeight;
    return msg;
  };
  let currentJobId = null;
  const handleAssistantSend = async () => {
    const command = assistantInput.value.trim();
    if (!command)
      return;
    const selectedModel = localStorage.getItem("le-assistant-model") || "";
    if (!selectedModel) {
      addChatMessage("assistant", "Warning: No assistant model selected. Please go to **Misc > API Keys...** to select one.");
      return;
    }
    const modelInfo = availableModels.find((m) => m.short === selectedModel);
    const provider = modelInfo ? modelInfo.provider : "";
    const serverP = provider === "google" ? "gemini" : provider;
    const localP = provider === "gemini" ? "google" : provider;
    const hasServerKey = serverKeys.includes(serverP) && (!serverModels || serverModels.includes(selectedModel)) && serverBudget !== "spent";
    const hasLocalKey = !!localStorage.getItem(`le-${localP}-key`);
    if (provider && !hasLocalKey && serverBudget === "spent" && serverKeys.includes(serverP)) {
      addChatMessage("assistant", t("The server has used all the money it may spend on language models for now.") + " " + t("Enter a key of your own in Misc \u25B8 API Keys & Assistant Settings."));
      return;
    }
    if (provider && !hasServerKey && !hasLocalKey && serverModels && serverKeys.includes(serverP)) {
      addChatMessage("assistant", `${t("The server's key serves only these models:")} **${serverModels.join(", ")}**.`);
      return;
    }
    if (provider && !hasServerKey && !hasLocalKey) {
      addChatMessage("assistant", `Warning: You have selected model **${selectedModel}** but no API key is configured for provider **${provider}**. Please go to **Misc > API Keys...** to set it up.`);
      return;
    }
    addChatMessage("user", command);
    assistantInput.value = "";
    btnAssistantSend.disabled = true;
    btnAssistantInterrupt.style.display = "inline-block";
    assistantProgress.style.display = "block";
    assistantProgressText.textContent = t("Starting...");
    assistantStartTime = Date.now();
    const apiKeys = {
      openai: localStorage.getItem("le-openai-key"),
      anthropic: localStorage.getItem("le-anthropic-key"),
      google: localStorage.getItem("le-google-key"),
      groq: localStorage.getItem("le-groq-key"),
      together: localStorage.getItem("le-together-key")
    };
    const jobDoc = panelDoc;
    const jobHistory = assistantHistory;
    console.log("Sending assistant command with session ID:", jobDoc.assistantSessionId);
    try {
      const response = await fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          token: "myToken123",
          operation: "assistant_command",
          command,
          content: jobDoc.model.getValue(),
          // Where the program is, so that the files it includes are found
          source: jobDoc.example || "",
          base: jobDoc.baseUrl || "",
          session_id: jobDoc.assistantSessionId,
          api_keys: apiKeys,
          model: localStorage.getItem("le-assistant-model"),
          mode: assistantModeToggle ? assistantModeToggle.checked ? "light" : "deep" : "light",
          max_steps: parseInt(localStorage.getItem("le-assistant-max-steps") || "10", 10)
        })
      });
      const data = await response.json();
      if (data.result === "ok") {
        currentJobId = data.job_id;
        pollAssistantStatus(data.job_id, jobDoc, jobHistory);
      } else {
        addChatMessage("assistant", "Error: " + (data.error || "Unknown error"), void 0, jobHistory);
        finishAssistantRequest();
      }
    } catch (err) {
      console.error("Assistant error:", err);
      addChatMessage("assistant", "Failed to connect to the assistant.", void 0, jobHistory);
      finishAssistantRequest();
    }
  };
  const pollAssistantStatus = async (jobId, jobDoc, jobHistory) => {
    try {
      const response = await fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          token: "myToken123",
          operation: "assistant_status",
          job_id: jobId
        })
      });
      const data = await response.json();
      if (data.result === "ok") {
        if (data.status === "running") {
          let progressText = "";
          if (data.stderr) {
            const lines = data.stderr.trim().split("\n");
            progressText = lines[lines.length - 1];
          } else if (data.stdout) {
            const lines = data.stdout.trim().split("\n");
            progressText = lines[lines.length - 1];
          }
          if (progressText) {
            assistantProgressText.textContent = progressText.substring(0, 60) + (progressText.length > 60 ? "..." : "");
          }
          setTimeout(() => pollAssistantStatus(jobId, jobDoc, jobHistory), 1e3);
        } else if (data.status === "finished") {
          const duration = assistantStartTime ? Math.round((Date.now() - assistantStartTime) / 1e3) : 0;
          if (data.session_id) {
            jobDoc.assistantSessionId = data.session_id;
            console.log("Updated assistant session ID:", data.session_id);
          }
          let stdout = data.stdout || "";
          let newContent = data.new_content || "";
          if (stdout) {
            addChatMessage("assistant", stdout, data.stderr, jobHistory);
          } else if (data.stderr) {
            addChatMessage("assistant", "The assistant finished with some logs but no direct output.", data.stderr, jobHistory);
          }
          const sameProgram = (a, b) => {
            const norm = (x) => x.replace(/\r\n/g, "\n").split("\n").map((l) => l.trimEnd()).join("\n").trimEnd();
            return norm(a) === norm(b);
          };
          const putInEditor = (text) => {
            jobDoc.model.pushEditOperations([], [{ range: jobDoc.model.getFullModelRange(), text }], () => null);
          };
          if (newContent && !sameProgram(newContent, jobDoc.model.getValue()) && docs.includes(jobDoc)) {
            if (data.recovered) {
              const msg = addChatMessage("assistant", t("The assistant checked a changed version of the program, but did not save it."), void 0, jobHistory);
              const btn = document.createElement("button");
              btn.textContent = t("Put that version in the editor");
              btn.style.cssText = "margin-top: 6px; cursor: pointer;";
              btn.addEventListener("click", () => {
                if (docs.includes(jobDoc))
                  putInEditor(newContent);
                btn.disabled = true;
                btn.textContent = t("I have updated the editor content with the changes.");
              });
              (msg?.querySelector(".message-content") || msg)?.appendChild(btn);
            } else {
              putInEditor(newContent);
              addChatMessage("assistant", t("I have updated the editor content with the changes."), void 0, jobHistory);
            }
          }
          addChatMessage("assistant", `_${t("Request completed in {n} seconds.").replace("{n}", String(duration))}_`, void 0, jobHistory);
          finishAssistantRequest();
        }
      } else {
        addChatMessage("assistant", "Error polling status: " + (data.error || "Unknown error"), void 0, jobHistory);
        finishAssistantRequest();
      }
    } catch (err) {
      console.error("Polling error:", err);
      addChatMessage("assistant", "Lost connection while waiting for assistant.", void 0, jobHistory);
      finishAssistantRequest();
    }
  };
  const handleAssistantInterrupt = async () => {
    if (!currentJobId)
      return;
    const duration = assistantStartTime ? Math.round((Date.now() - assistantStartTime) / 1e3) : 0;
    try {
      const response = await fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          token: "myToken123",
          operation: "assistant_interrupt",
          job_id: currentJobId
        })
      });
      const data = await response.json();
      if (data.result === "ok") {
        addChatMessage("assistant", `_${t("Request interrupted by user after {n} seconds.").replace("{n}", String(duration))}_`);
      }
    } catch (err) {
      console.error("Interrupt error:", err);
    }
    finishAssistantRequest();
  };
  const finishAssistantRequest = () => {
    btnAssistantSend.disabled = false;
    btnAssistantInterrupt.style.display = "none";
    assistantProgress.style.display = "none";
    currentJobId = null;
  };
  btnAssistantSend.addEventListener("click", handleAssistantSend);
  document.getElementById("btn-generate-view")?.addEventListener("click", async () => {
    adoptActiveAsProgram();
    if (!isLoaded) {
      const ok = await loadModule();
      if (!ok) {
        addChatMessage("assistant", t("The program must load without errors before a view can be drafted."));
        return;
      }
    }
    let data;
    try {
      data = await fetch("/leapi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        // the file's name names the view of a program whose knowledge base has none
        body: JSON.stringify({
          token: "myToken123",
          operation: "draftView",
          sessionModule,
          name: String(panelDoc.example || panelDoc.fileName || "").split("/").pop().replace(/\.le$/, "")
        })
      }).then((r) => r.json());
    } catch {
      data = { error: t("Could not reach the server.") };
    }
    if (!data || !data.view) {
      addChatMessage("assistant", `${t("Error: ")}${data && data.error || ""}`);
      return;
    }
    const doc = panelDoc;
    const model = doc.model;
    const text = data.view;
    const current = model.getValue();
    const insert = (current.endsWith("\n") ? "\n" : "\n\n") + text + "\n";
    const end = model.getPositionAt(current.length);
    model.pushEditOperations([], [{ range: new monaco.Range(end.lineNumber, end.column, end.lineNumber, end.column), text: insert }], () => null);
    if (doc === activeDoc) {
      const from = model.getPositionAt(current.length + insert.indexOf(text));
      editor.revealLineNearTop(from.lineNumber);
      editor.setPosition(from);
    }
    const name = (/\S+ \S+ (.+?) \S+:/.exec(text.split("\n")[0]) || [])[1] || "";
    addChatMessage("assistant", `${t("I drafted a view at the end of the program:")}

\`\`\`
${text}
\`\`\`

${t("It lists every fact a case can state as one group, and shows the result of the first query. Edit it: group the facts under titles, head the result by the value that matters, word the questions for an interview. The verifier checks what it names.")}

[${t("Open the view")}](#open-view)`);
    const link = assistantHistory.lastElementChild?.querySelector('a[href="#open-view"]');
    link?.addEventListener("click", (e) => {
      e.preventDefault();
      openExecutive(doc, name);
    });
    assistantInput.value = t("Refine the view section at the end of the program: group its facts under short titles, head the result by the value that matters, and add questions or a draft where they help. Use only the view sentences of docs/user/reference/language.md \xA717.10.");
  });
  btnAssistantInterrupt.addEventListener("click", handleAssistantInterrupt);
  assistantInput.addEventListener("keypress", (e) => {
    if (e.key === "Enter")
      handleAssistantSend();
  });
  const tabBar = new TabBar(document.getElementById("editor-tabs"), {
    onSelect: (id) => {
      const d = docs.find((x) => x.id === id);
      if (d)
        activateDoc(d, true);
    },
    onClose: (id) => {
      const d = docs.find((x) => x.id === id);
      if (d)
        closeDoc(d);
    },
    onNew: () => newTab(),
    newTitle: t("New tab"),
    programTitle: t("The queries and the assistant are about this program")
  });
  function refreshTabs() {
    tabBar.render(docs.map((d) => ({
      id: d.id,
      title: d.fileName.split("/").pop() || d.fileName,
      tooltip: d.baseUrl ? d.baseUrl + (d.fileName.split("/").pop() || "") : d.fileName,
      dirty: d.dirty,
      program: d === panelDoc && d !== activeDoc
    })), activeDoc.id);
    if (filenameDisplay)
      filenameDisplay.textContent = activeDoc.fileName;
    updateSaveMenu();
  }
  function setDirty(doc, dirty) {
    if (doc.dirty === dirty)
      return;
    doc.dirty = dirty;
    refreshTabs();
  }
  let textUrlTimeout = null;
  function scheduleTextInUrl() {
    if (textUrlTimeout)
      clearTimeout(textUrlTimeout);
    textUrlTimeout = setTimeout(flushTextInUrl, 400);
  }
  function cancelTextInUrl() {
    if (textUrlTimeout)
      clearTimeout(textUrlTimeout);
    textUrlTimeout = null;
  }
  function flushTextInUrl() {
    if (!textUrlTimeout)
      return;
    textUrlTimeout = null;
    if (!panelDoc.textInUrl)
      return;
    const url = new URL(window.location.href);
    url.searchParams.set("text", panelDoc.model.getValue());
    try {
      window.history.replaceState({}, "", url.toString());
    } catch (e) {
      console.warn("Could not put the program in the address bar:", e);
    }
  }
  window.addEventListener("pagehide", flushTextInUrl);
  function docChanged(doc) {
    setDirty(doc, true);
    lspChange(doc);
    if (doc === activeDoc)
      syncEditorLanguage(doc.model.getValue());
    if (doc === panelDoc) {
      if (isLoaded) {
        isLoaded = false;
        scenarioSelect.innerHTML = `<option value="">${t("[Empty Scenario]")}</option>`;
        querySelect.innerHTML = `<option value="">${t("Select a query...")}</option>`;
      }
      refreshEnginePickerTarget();
      if (loadTimeout)
        clearTimeout(loadTimeout);
      loadTimeout = setTimeout(() => {
        if (!isLoaded && !isLoading)
          loadModule();
      }, 1500);
      doc.textInUrl = true;
      scheduleTextInUrl();
    } else if (doc.panel) {
      doc.panel.isLoaded = false;
      doc.panel.scenarioOptions = `<option value="">${t("[Empty Scenario]")}</option>`;
      doc.panel.queryOptions = `<option value="">${t("Select a query...")}</option>`;
    }
  }
  function activateDoc(doc, takePanels, focus = takePanels) {
    if (doc !== activeDoc) {
      activeDoc.viewState = editor.saveViewState();
      activeDoc = doc;
      editor.setModel(doc.model);
      if (doc.viewState)
        editor.restoreViewState(doc.viewState);
      syncEditorLanguage(doc.model.getValue());
    }
    if (takePanels && doc !== panelDoc)
      switchPanel(doc);
    refreshTabs();
    if (focus)
      editor.focus();
  }
  function showProgramInEditor() {
    if (activeDoc !== panelDoc)
      activateDoc(panelDoc, false, false);
  }
  function adoptActiveAsProgram() {
    if (activeDoc !== panelDoc) {
      switchPanel(activeDoc);
      refreshTabs();
    }
  }
  function capturePanel() {
    return {
      sessionModule,
      isLoaded,
      lastIssues,
      lastLoadError,
      includedResources,
      lastTemplateDefs,
      lastKb,
      lastFactImages,
      lastTemplateImages,
      lastQueries,
      engineUserSet,
      scenarioOptions: scenarioSelect.innerHTML,
      scenario: scenarioSelect.value,
      queryOptions: querySelect.innerHTML,
      query: querySelect.value,
      engine: engineSelect ? engineSelect.value : "prolog",
      customScenario: customScenarioText.value,
      customQuery: customQueryText.value,
      kbText: kbModuleDisplay.textContent || "",
      sessionText: sessionModuleDisplay.textContent || "",
      resultsText: resultsDisplay.textContent || "",
      answersList,
      explanationTree,
      explView,
      assistantHistory,
      answersScroll: answersList.parentElement?.scrollTop || 0,
      explanationScroll: explanationTree.parentElement?.scrollTop || 0
    };
  }
  function swapElement(current, next) {
    if (current === next)
      return next;
    const id = current.id;
    current.replaceWith(next);
    current.removeAttribute("id");
    next.id = id;
    return next;
  }
  function switchPanel(doc) {
    panelDoc.panel = capturePanel();
    panelDoc = doc;
    const p = doc.panel;
    doc.panel = null;
    loadGen++;
    isLoading = false;
    loadPromise = null;
    queryTab?.classList.remove("le-loading");
    if (loadTimeout) {
      clearTimeout(loadTimeout);
      loadTimeout = null;
    }
    const emptyScenarios = `<option value="">${t("[Empty Scenario]")}</option>`;
    const emptyQueries = `<option value="">${t("Select a query...")}</option>`;
    sessionModule = p ? p.sessionModule : null;
    isLoaded = p ? p.isLoaded : false;
    lastIssues = p ? p.lastIssues : [];
    lastLoadError = p ? p.lastLoadError : "";
    includedResources = p ? p.includedResources : [];
    lastTemplateDefs = p ? p.lastTemplateDefs : [];
    lastKb = p ? p.lastKb : "";
    lastFactImages = p ? p.lastFactImages : [];
    lastTemplateImages = p ? p.lastTemplateImages : [];
    lastQueries = p ? p.lastQueries : [];
    engineUserSet = p ? p.engineUserSet : false;
    scenarioSelect.innerHTML = p ? p.scenarioOptions : emptyScenarios;
    scenarioSelect.value = p ? p.scenario : "";
    querySelect.innerHTML = p ? p.queryOptions : emptyQueries;
    querySelect.value = p ? p.query : "";
    if (engineSelect)
      engineSelect.value = p ? p.engine : "prolog";
    customScenarioText.value = p ? p.customScenario : "";
    customQueryText.value = p ? p.customQuery : "";
    customScenarioContainer.style.display = scenarioSelect.value === "___custom___" ? "flex" : "none";
    customQueryContainer.style.display = querySelect.value === "___custom___" ? "flex" : "none";
    kbModuleDisplay.textContent = p ? p.kbText : "";
    sessionModuleDisplay.textContent = p ? p.sessionText : "";
    resultsDisplay.textContent = p ? p.resultsText : t("Results");
    let nextAnswers, nextTree, nextHistory;
    if (p) {
      nextAnswers = p.answersList;
      nextTree = p.explanationTree;
      nextHistory = p.assistantHistory;
      explView = p.explView;
    } else {
      nextAnswers = document.createElement("div");
      nextTree = document.createElement("div");
      nextHistory = document.createElement("div");
      if (assistantGreeting)
        nextHistory.appendChild(assistantGreeting.cloneNode(true));
      explView = makeExplanationView(nextAnswers, nextTree);
    }
    answersList = swapElement(answersList, nextAnswers);
    explanationTree = swapElement(explanationTree, nextTree);
    assistantHistory = swapElement(assistantHistory, nextHistory);
    explView.refreshTitle();
    if (p) {
      if (answersList.parentElement)
        answersList.parentElement.scrollTop = p.answersScroll;
      if (explanationTree.parentElement)
        explanationTree.parentElement.scrollTop = p.explanationScroll;
    }
    syncUrlForPanel();
    refreshEnginePickerTarget();
    updateQueryButtonState();
    sendStateToGraph();
    if (!isLoaded)
      loadModule();
  }
  function syncUrlForPanel() {
    cancelTextInUrl();
    const url = new URL(window.location.href);
    for (const k of ["example", "text", "filename", "line", "scenario", "query", "engine", "answer"]) {
      url.searchParams.delete(k);
    }
    const doc = panelDoc;
    if (doc.example)
      url.searchParams.set("example", doc.example);
    if (doc.textInUrl)
      url.searchParams.set("text", doc.model.getValue());
    if (!doc.example && doc.fileName !== "document.le")
      url.searchParams.set("filename", doc.fileName);
    url.hash = doc.textInUrl ? "" : doc.hash;
    window.history.replaceState({}, "", url.toString());
    updateUrlSelection();
  }
  async function openDocument(text, props) {
    const open = await findOpenDocument(props);
    if (open) {
      activateDoc(open, true);
      return;
    }
    if (isUntouchedNewDocument(activeDoc)) {
      replaceActiveDocument(text, props);
      return;
    }
    const doc = createDoc(text, props.fileName, {
      fileHandle: props.fileHandle ?? null,
      baseUrl: props.baseUrl ?? null,
      example: props.example ?? null
    });
    lspOpen(doc);
    activateDoc(doc, true);
  }
  async function findOpenDocument(props) {
    for (const d of docs) {
      if (props.example && d.example === props.example && !d.baseUrl && d.fileName === props.fileName)
        return d;
      if (props.baseUrl && d.baseUrl === props.baseUrl && d.fileName === props.fileName)
        return d;
      if (props.fileHandle && d.fileHandle) {
        try {
          if (await d.fileHandle.isSameEntry(props.fileHandle))
            return d;
        } catch {
        }
      }
    }
    return void 0;
  }
  function isUntouchedNewDocument(doc) {
    return !doc.dirty && !doc.fileHandle && !doc.example && !doc.baseUrl && !doc.textInUrl && !doc.hash && doc.fileName === "document.le" && doc.model.getValue().trim() === newDocumentText().trim();
  }
  function replaceActiveDocument(text, props) {
    const doc = activeDoc;
    if (doc !== panelDoc)
      switchPanel(doc);
    doc.fileName = props.fileName;
    doc.fileHandle = props.fileHandle ?? null;
    doc.baseUrl = props.baseUrl ?? null;
    doc.example = props.example ?? null;
    doc.hash = "";
    doc.model.setValue(text);
    doc.textInUrl = false;
    doc.viewState = null;
    isLoaded = false;
    scenarioSelect.innerHTML = `<option value="">${t("[Empty Scenario]")}</option>`;
    querySelect.innerHTML = `<option value="">${t("Select a query...")}</option>`;
    kbModuleDisplay.textContent = "";
    sessionModuleDisplay.textContent = "";
    explView.clear();
    setDirty(doc, false);
    syncUrlForPanel();
    updateQueryButtonState();
    refreshTabs();
  }
  function newTab() {
    const doc = createDoc(newDocumentText(), "document.le");
    lspOpen(doc);
    activateDoc(doc, true);
    return doc;
  }
  function closeDoc(doc) {
    if (doc.dirty && !confirm(t("You have unsaved changes. Close this tab anyway?")))
      return;
    if (docs.length === 1)
      newTab();
    const i = docs.indexOf(doc);
    if (doc === activeDoc) {
      const next = docs[i + 1] || docs[i - 1];
      activateDoc(next, true);
    } else if (doc === panelDoc) {
      switchPanel(activeDoc);
    }
    docs.splice(docs.indexOf(doc), 1);
    lspClose(doc);
    doc.model.dispose();
    refreshTabs();
  }
  async function openResourceTab(info) {
    let doc = info.resourceExample ? docs.find((d) => d.example === info.resourceExample) : void 0;
    if (!doc && typeof info.resourceText === "string") {
      const url = info.resourceUrl || "";
      doc = createDoc(
        info.resourceText,
        info.resource || "resource.le",
        url ? { baseUrl: url.slice(0, url.lastIndexOf("/") + 1) } : {}
      );
      doc.dirty = false;
      lspOpen(doc);
    } else if (!doc) {
      try {
        const response = await fetch("/leapi", {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({ token: "myToken123", operation: "examples", file: info.resourceExample })
        });
        const data = await response.json();
        if (data.document === void 0) {
          alert(`${t("Could not open the included resource")} ${describeResourceRange(info)}.`);
          return;
        }
        doc = createDoc(data.document, info.resourceExample + ".le", { example: info.resourceExample });
        doc.dirty = false;
        lspOpen(doc);
      } catch (err) {
        console.error("Failed to open included resource", err);
        alert(`${t("Could not open the included resource")} ${describeResourceRange(info)}.`);
        return;
      }
    }
    rememberJumpOrigin(editor);
    activateDoc(doc, false, true);
    const model = doc.model;
    let range;
    if (typeof info.resourceStart === "number" && typeof info.resourceEnd === "number") {
      const a = model.getPositionAt(info.resourceStart), b = model.getPositionAt(info.resourceEnd);
      range = new monaco.Range(a.lineNumber, a.column, b.lineNumber, b.column);
    } else {
      const line = info.resourceLine || 1;
      range = new monaco.Range(line, 1, line, model.getLineMaxColumn(line));
    }
    editor.setSelection(range);
    editor.revealRangeInCenter(range);
  }
  window.leOpenResourceTab = openResourceTab;
  syncEditorLanguage(editor.getValue());
  refreshTabs();
  window.addEventListener("beforeunload", (e) => {
    if (docs.some((d) => d.dirty)) {
      e.preventDefault();
      e.returnValue = "";
    }
  });
  const worker = new Worker(new URL("../dist/server.js", import.meta.url), { type: "module" });
  let messageId = 0;
  const pendingRequests = /* @__PURE__ */ new Map();
  worker.onmessage = (event) => {
    const message = event.data;
    if (message.id !== void 0) {
      const resolve = pendingRequests.get(message.id);
      if (resolve) {
        resolve(message.result);
        pendingRequests.delete(message.id);
      }
    } else if (message.method === "textDocument/publishDiagnostics") {
      const diagnostics = message.params.diagnostics;
      const markers = diagnostics.map((d) => ({
        severity: d.severity === 1 ? monaco.MarkerSeverity.Error : monaco.MarkerSeverity.Warning,
        startLineNumber: d.range.start.line + 1,
        startColumn: d.range.start.character + 1,
        endLineNumber: d.range.end.line + 1,
        endColumn: d.range.end.character + 1,
        message: d.message
      }));
      const target = monaco.editor.getModel(monaco.Uri.parse(message.params.uri));
      if (target)
        monaco.editor.setModelMarkers(target, "le", markers);
    }
  };
  function sendRequest(method, params2) {
    const id = messageId++;
    return new Promise((resolve) => {
      pendingRequests.set(id, resolve);
      worker.postMessage({ jsonrpc: "2.0", id, method, params: params2 });
    });
  }
  function sendNotification(method, params2) {
    worker.postMessage({ jsonrpc: "2.0", method, params: params2 });
  }
  sendRequest("initialize", { capabilities: {} });
  sendNotification("initialized", {});
  lspOpen = (doc) => sendNotification("textDocument/didOpen", {
    textDocument: {
      uri: doc.model.uri.toString(),
      languageId: "le",
      version: doc.model.getVersionId(),
      text: doc.model.getValue()
    }
  });
  lspChange = (doc) => sendNotification("textDocument/didChange", {
    textDocument: { uri: doc.model.uri.toString(), version: doc.model.getVersionId() },
    contentChanges: [{ text: doc.model.getValue() }]
  });
  lspClose = (doc) => sendNotification("textDocument/didClose", {
    textDocument: { uri: doc.model.uri.toString() }
  });
  const semanticTokensChanged = new monaco.Emitter();
  const includedKey = /* @__PURE__ */ new Map();
  const includedTimers = /* @__PURE__ */ new Map();
  const resourceTextCache = /* @__PURE__ */ new Map();
  const includedResourceNames = (text) => {
    const lang = detectProgramLanguage(text);
    const phrases = ["resources_include", "scenarios_include"].flatMap((k) => [...kwPhrases(lang, k), ...kwPhrases("en", k)]).filter(Boolean).map((p) => p.replace(/[.*+?^${}()|[\]\\]/g, "\\$&").replace(/\s+/g, "\\s+"));
    if (phrases.length === 0)
      return [];
    const header = new RegExp(`(?:${phrases.join("|")})\\s*:`, "gi");
    const names = [];
    let m;
    while ((m = header.exec(text)) !== null) {
      let rest = text.slice(m.index + m[0].length);
      const lines = [];
      for (const raw of rest.split("\n")) {
        const l = raw.replace(/%.*$/, "");
        lines.push(l);
        if (/\.\s*$/.test(l))
          break;
      }
      for (const part of lines.join(" ").split(",")) {
        const name = part.trim().replace(/[.:]\s*$/, "").trim();
        if (name && !/\s/.test(name))
          names.push(name);
      }
    }
    return names;
  };
  const fetchResourceText = (name, source, base) => {
    const key = `${source}|${base}|${name}`;
    if (!resourceTextCache.has(key)) {
      resourceTextCache.set(key, (async () => {
        try {
          const post = async (body) => (await fetch("/leapi", {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ token: "myToken123", ...body })
          })).json();
          const r = await post({ operation: "resourceAt", resource: name, source, base });
          if (r.kind === "example") {
            const e = await post({ operation: "examples", file: r.example });
            return typeof e.document === "string" ? { text: e.document, source: r.example, base: "" } : null;
          }
          if (r.kind === "text" && r.language === "le") {
            const b = r.url ? r.url.replace(/[^/]*$/, "") : base;
            return { text: r.text, source: r.url ? "" : source, base: b };
          }
        } catch {
        }
        return null;
      })());
    }
    return resourceTextCache.get(key);
  };
  const syncIncludedTemplates = (doc) => {
    const uri = doc.model.uri.toString();
    clearTimeout(includedTimers.get(uri));
    includedTimers.set(uri, setTimeout(async () => {
      if (doc.model.isDisposed())
        return;
      const names = includedResourceNames(doc.model.getValue());
      const key = `${doc.example || ""}|${doc.baseUrl || ""}|${names.join(",")}`;
      if (includedKey.get(uri) === key)
        return;
      includedKey.set(uri, key);
      const texts = [];
      const visited = /* @__PURE__ */ new Set();
      const walk = async (ns, source, base, depth) => {
        for (const n of ns) {
          const r = await fetchResourceText(n, source, base);
          if (!r || visited.has(`${r.source}|${r.base}|${n}`))
            continue;
          visited.add(`${r.source}|${r.base}|${n}`);
          texts.push(r.text);
          if (depth < 3)
            await walk(includedResourceNames(r.text), r.source, r.base, depth + 1);
        }
      };
      await walk(names, doc.example || "", doc.baseUrl || "", 1);
      if (includedKey.get(uri) !== key)
        return;
      sendNotification("le/includedTexts", { uri, texts });
      semanticTokensChanged.fire(void 0);
    }, 400));
  };
  const lspOpenText = lspOpen, lspChangeText = lspChange;
  lspOpen = (doc) => {
    lspOpenText(doc);
    syncIncludedTemplates(doc);
  };
  lspChange = (doc) => {
    lspChangeText(doc);
    syncIncludedTemplates(doc);
  };
  docs.forEach((doc) => lspOpen(doc));
  monaco.languages.registerHoverProvider("le", {
    provideHover: async (model, position) => {
      const offset = model.getOffsetAt(position);
      if (model === programModel() && includedResources && includedResources.length > 0) {
        for (const res2 of includedResources) {
          if (offset >= res2.start && offset <= res2.end) {
            return {
              contents: [
                { value: res2.scenarios ? `**Included Scenarios:** ${res2.resource}` : `**Included Resource:** ${res2.resource}` },
                { value: `Rules: ${res2.rules} | Templates: ${res2.templates}` }
              ]
            };
          }
        }
      }
      const res = await sendRequest("textDocument/hover", {
        textDocument: { uri: model.uri.toString() },
        position: { line: position.lineNumber - 1, character: position.column - 1 }
      });
      if (res && res.contents) {
        return {
          contents: Array.isArray(res.contents) ? res.contents : [res.contents]
        };
      }
      return null;
    }
  });
  document.querySelectorAll(".menu-item").forEach((menu) => {
    menu.addEventListener("click", (e) => {
      const item = e.target.closest(".dropdown-item");
      if (item && !item.classList.contains("has-submenu"))
        menu.classList.add("menu-closed");
    });
    menu.addEventListener("mouseleave", () => menu.classList.remove("menu-closed"));
  });
  let smartEditing = localStorage.getItem("le-smart-editing") === "true";
  let smartProvider = null;
  const smartEditingCheck = document.getElementById("smart-editing-check");
  function applySmartEditing() {
    if (smartEditingCheck)
      smartEditingCheck.style.visibility = smartEditing ? "visible" : "hidden";
    if (smartEditing && !smartProvider) {
      smartProvider = monaco.languages.registerCompletionItemProvider("le", {
        triggerCharacters: [" "],
        provideCompletionItems: async (model, position, context) => {
          const line = model.getLineContent(position.lineNumber);
          const lineBefore = line.substring(0, position.column - 1);
          const above = [];
          for (let n = Math.max(1, position.lineNumber - 400); n < position.lineNumber; n++)
            above.push(model.getLineContent(n));
          const zone = zoneOf(above, line);
          if (zone === "templates")
            return { suggestions: [] };
          const res = await sendRequest("textDocument/completion", {
            textDocument: { uri: model.uri.toString() },
            position: { line: position.lineNumber - 1, character: position.column - 1 }
          });
          const all = res ? Array.isArray(res) ? res : res.items : [];
          const templates = all.filter((i) => i.detail === "User Template" || i.detail === "Included Template" || i.detail === "System Template").map((i) => ({ label: String(i.label), system: i.detail === "System Template" }));
          const sections = all.filter((i) => i.kind === 14 && /:$/.test(String(i.label))).map((i) => String(i.label));
          const explicit = context && context.triggerKind === monaco.languages.CompletionTriggerKind.Invoke;
          const items = smartCompletions(lineBefore, zone, templates, sections, explicit);
          const K = monaco.languages.CompletionItemKind;
          return {
            incomplete: true,
            // ask again at the next key: what fits depends on the whole line
            suggestions: items.map((it, i) => ({
              label: it.label,
              kind: it.kind === "section" ? K.Module : it.kind === "connective" ? K.Keyword : K.Snippet,
              insertText: it.snippet,
              insertTextRules: monaco.languages.CompletionItemInsertTextRule.InsertAsSnippet,
              filterText: it.filterText,
              sortText: String(i).padStart(4, "0"),
              detail: it.detail,
              range: {
                startLineNumber: position.lineNumber,
                startColumn: it.replaceStart + 1,
                endLineNumber: position.lineNumber,
                endColumn: position.column
              }
            }))
          };
        }
      });
    } else if (!smartEditing && smartProvider) {
      smartProvider.dispose();
      smartProvider = null;
    }
  }
  applySmartEditing();
  document.getElementById("menu-smart-editing")?.addEventListener("click", () => {
    smartEditing = !smartEditing;
    localStorage.setItem("le-smart-editing", smartEditing.toString());
    applySmartEditing();
  });
  monaco.languages.registerFoldingRangeProvider("le", {
    provideFoldingRanges: async (model, context, token) => {
      console.log("Providing folding ranges for", model.uri.toString());
      const res = await sendRequest("textDocument/foldingRange", {
        textDocument: { uri: model.uri.toString() }
      });
      console.log("Folding ranges from server:", res);
      if (res) {
        return res.map((range) => ({
          start: range.startLine + 1,
          end: range.endLine + 1,
          kind: monaco.languages.FoldingRangeKind.Region
        }));
      }
      return [];
    }
  });
  monaco.languages.registerDocumentSemanticTokensProvider("le", {
    onDidChange: semanticTokensChanged.event,
    getLegend: () => ({
      tokenTypes: ["keyword", "variable", "string", "number", "comment", "type", "templateWord"],
      tokenModifiers: []
    }),
    provideDocumentSemanticTokens: async (model, lastResultId, token) => {
      const res = await sendRequest("textDocument/semanticTokens/full", {
        textDocument: { uri: model.uri.toString() }
      });
      if (res && res.data) {
        return {
          data: new Uint32Array(res.data)
        };
      }
      return null;
    },
    releaseDocumentSemanticTokens: (resultId) => {
    }
  });
}
window.startEditor = start;
