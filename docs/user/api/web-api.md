# Logical English Web API

*Kind: reference · Audience: developers · Status: current (2026-09-16)*

The LE (Logical English) server offers a JSON API at `POST /leapi`, on port 3050
unless the server was started on another. The operations themselves are in
`le_api.pl`, which has no transport in it; `classic_web_api.pl` is the HTTP half
(routes, pages, sign-in). The browser build in `wasm/` serves the same operations
without a server. This document describes all the operations of `/leapi`, grouped by
purpose, and ends with the server's other HTTP endpoints. The MCP (Model Context
Protocol) endpoint, and the REST endpoints that do the same work, are in
[mcp.md](mcp.md).

## Table of Contents
- [Conventions](#conventions)
  - [Request and reply](#request-and-reply)
  - [The token](#the-token)
  - [Errors](#errors)
  - [Sessions](#sessions)
  - [Programs sent as text: `le`, `source`, `base`](#programs-sent-as-text-le-source-base)
  - [Example names and access](#example-names-and-access)
- [Operations at a glance](#operations-at-a-glance)
- [Programs and examples](#programs-and-examples)
  - [`list_examples`](#list_examples--list-the-example-programs)
  - [`examples`](#examples--read-an-example-program)
  - [`load`](#load--load-a-program-into-a-new-session)
  - [`documentText`](#documenttext--the-text-of-a-cited-document)
  - [`originals`](#originals--the-original-files-a-program-was-converted-from)
- [Answering queries](#answering-queries)
  - [`answeringQuery`](#answeringquery--answer-a-query-in-a-session)
  - [`interruptQuery`](#interruptquery--interrupt-a-running-query)
  - [`openQuestions`](#openquestions--what-a-case-does-not-state)
  - [`answer`](#answer--load-a-document-and-explain-its-first-answer)
  - [`explain`](#explain--load-a-document-and-explain-every-answer)
  - [`query`](#query--run-a-prolog-goal)
  - [`loadFactsAndQuery`](#loadfactsandquery--add-prolog-facts-to-a-session-and-run-a-goal)
  - [`scaspQuery`](#scaspquery--answer-a-query-with-scasp)
- [Explanations and the Proof Game](#explanations-and-the-proof-game)
  - [`explanationDrill`](#explanationdrill--the-explanation-drill)
  - [`getGameData`](#getgamedata--cards-for-the-proof-game)
  - [`unifyGameNodes`](#unifygamenodes--check-a-proof-game-board)
- [Inspecting a loaded program](#inspecting-a-loaded-program)
  - [`getProlog`](#getprolog--the-prolog-clause-at-a-position)
  - [`predicateAt`](#predicateat--the-predicate-at-a-position)
  - [`predicateOccurrences`](#predicateoccurrences--every-mention-of-the-predicate-at-a-position)
  - [`provenanceAt`](#provenanceat--the-document-cited-at-a-position)
  - [`originalTextAt`](#originaltextat--where-the-original-of-a-position-is)
  - [`is_a_hierarchy`](#is_a_hierarchy--the-type-hierarchy)
  - [`graph`](#graph--the-program-as-a-graph)
  - [`testReport`](#testreport--run-the-programs-tests)
- [Views](#views)
  - [`automaticView`](#automaticview--the-automatic-view)
  - [`draftView`](#draftview--draft-a-view-section)
  - [`legalView`](#legalview--the-legal-view-of-an-lps-program)
  - [`readableDocument`](#readabledocument--the-program-as-a-readable-document)
- [Other targets, import and export](#other-targets-import-and-export)
  - [`getScasp`](#getscasp--the-program-as-scasp)
  - [`getLps`](#getlps--the-program-as-lps)
  - [`importFormats`](#importformats--the-importers)
  - [`importForeign`](#importforeign--translate-another-systems-file)
  - [`exportFormats`](#exportformats--the-exporters-that-apply)
  - [`exportForeign`](#exportforeign--write-the-program-for-another-system)
- [LLM features](#llm-features)
  - [`list_models`](#list_models--the-llm-models)
  - [`nl_to_le`](#nl_to_le--write-it-in-english)
  - [`applyFactsBackground`](#applyfactsbackground--apply-the-facts-background)
  - [`assistant_command`](#assistant_command--start-an-le-assistant-job)
  - [`assistant_status`](#assistant_status--poll-an-le-assistant-job)
  - [`assistant_interrupt`](#assistant_interrupt--interrupt-an-le-assistant-job)
  - [`contract_start`](#contract_start--start-a-contract-assistant-job)
  - [`contract_status`](#contract_status--poll-a-contract-assistant-job)
  - [`contract_result`](#contract_result--the-result-of-a-contract-assistant-job)
  - [`contract_interrupt`](#contract_interrupt--stop-a-contract-assistant-job)
  - [`contract_cost_estimate`](#contract_cost_estimate--price-a-contract-assistant-job)
- [Explanation tree nodes](#explanation-tree-nodes)
- [Other HTTP endpoints](#other-http-endpoints)
- [Starting the server](#starting-the-server)

---

## Conventions

### Request and reply

Send each request as an HTTP `POST /leapi` with the header
`Content-Type: application/json`. The body is one JSON object containing `token`,
`operation` and the fields that the operation needs, and the server always replies
with one JSON object.

```bash
curl -s -X POST http://localhost:3050/leapi \
  -H 'Content-Type: application/json' \
  -d '{"token":"myToken123","operation":"load","file":"citizenship"}'
```

You can add `?lang=<code>` to the address, as in `/leapi?lang=pt`, and the server
writes its messages in that language for that one request. The language must be one
that `i18n/` registers. It does not change how the server reads a program, which
declares its own language in its first statement.

### The token

The body must contain `"token": "myToken123"`, a value fixed in the code by
`validate_token/1`. The token only keeps out accidental requests: it gives no rights
and hides nothing, and all the clients in this repository send the same one. A
request without it gets status `403` and `{"error": "Invalid token"}`.

### Errors

- When an operation cannot do what the request asks, the reply usually has status
  `200` and an `error` field with a message; each operation's section gives its
  messages.
- If an operation fails unexpectedly, the reply has status `500` with
  `{"error": "Operation failed or internal error"}`. The server writes the cause in
  its log, and sends it to Sentry if error reporting is configured
  ([docs/dev/telemetry.md](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/docs/dev/telemetry.md)).
- If a request names an `operation` that the server does not know, the reply is
  `{"error": "Unknown operation"}`.

### Sessions

The `load` operation puts a program into a *session module*, a separate workspace
whose name the reply gives in `sessionModule`. Each operation that works on a loaded
program takes that name in a field of the same name. A session holds the program
(the knowledge base, KB) and the facts of the scenario it set last. The server
deletes a session after 30 minutes without use; after that, `answeringQuery`,
`getGameData` and `explanationDrill` reply
`{"error": "Session expired", "session_expired": true}`, and the editor loads the
program again and resends the request. The other session operations reply
`{"error": "No KB loaded"}` when the named session does not exist.

### Programs sent as text: `le`, `source`, `base`

Some operations take the program's text in a field called `le` (`document` for
`answer` and `explain`). These operations accept two more, optional fields that say
where the program is, so that the server can find a file that the program `include`s
with a relative path:

| Field | Description |
|-------|-------------|
| `source` | the example name with which you opened the text (for example `"regulatory/eu261_integration"`); the server looks for included files in the folder of that example |
| `base` | for a program from a URL: the address below which its included files are (`http://…` or `https://…`) |

If the request gives neither field, the server looks for included files in the
folder where the server started.

A reply often refers to a place in the program with a `start` offset, counted in
characters from the start of the text. When that place is in an included file, the
same object also contains `resource`, `resourcePath`, `resourceExample` (which can be
null), `resourceLine`, `resourceStart` and `resourceEnd`, so that a client can open
the included file there.

### Example names and access

An example name is the program's path below `examples/moreExamples/`, without the
final `.le`, for example `"citizenship"` or
`"collections/kowalski-book/above_transitivity"`. A name can also start with the code
of a language that has its own folder, `examples/<lang>/` (as in `"pt/cidadania"`),
or with the root name of one of the extra folders that `le_extra_examples_dir/2` in
`le_kbs.pl` gives (as in `"regulatory/…"`), and the server then looks in that folder.
A name that starts with `"imported/<id>/…"` is for a program that `importForeign`
wrote.

Some example folders are open only to callers with a particular licence;
`restricted_paths.pl` lists them ([Signing in, and what a licence
adds](../guide/accounts.md)). The server identifies the caller from the cookie that
the sign-in at `/login` sets, and finds the licences for that email address. A
request without that cookie has no licence.

The translators of other systems (`importFormats`, `importForeign`, `exportFormats`,
`exportForeign`) need no licence. On a server with a sign-in, such as the hosted
service, a caller must sign in to use them and gets none of them otherwise; on a
server with no sign-in, every caller gets them.

---

## Operations at a glance

| Operation | Takes | Purpose |
|---|---|---|
| `list_examples` | – | the example names |
| `examples` | `file` | the text of an example |
| `load` | `le` or `file` | load a program, make a session |
| `documentText` | `address` | the text of a cited document |
| `originals` | `source` | the files that a program was converted from |
| `answeringQuery` | `sessionModule` | answer a query, with explanations |
| `interruptQuery` | `sessionModule` | interrupt a running `answeringQuery` |
| `openQuestions` | `sessionModule` | the facts that a case lacks for a query |
| `answer` | `document` | the first answer of a named query in a named scenario |
| `explain` | `document` | all the answers of a named query in a named scenario |
| `query` | `module` | a Prolog goal against a module |
| `loadFactsAndQuery` | `sessionModule` | Prolog facts into a session, then a goal |
| `scaspQuery` | `sessionModule` | answer a query with s(CASP) |
| `explanationDrill` | `sessionModule` | the Explanation Drill |
| `getGameData` | `sessionModule` | the cards of the Proof Game |
| `unifyGameNodes` | `sessionModule` | check a Proof Game board |
| `getProlog` | `sessionModule` | the Prolog clause at an offset |
| `predicateAt` | `sessionModule` | the predicate at an offset, its template and its rules |
| `predicateOccurrences` | `sessionModule` | all the mentions of that predicate |
| `provenanceAt` | `sessionModule` | the document cited at an offset |
| `originalTextAt` | `sessionModule` | the original text behind an offset: a citation, a passage of a source file, or the source files |
| `is_a_hierarchy` | `sessionModule` | the `is a` type hierarchy |
| `graph` | `sessionModule` | templates, rules, facts, scenarios, queries as a graph |
| `testReport` | `le` | run the `expects answers` tests of the program |
| `automaticView` | `sessionModule` | the automatic LE view |
| `draftView` | `sessionModule` | a first view section, as LE text |
| `legalView` | `le` | the legal view of a program in LE for LPS (Logic Production Systems) |
| `readableDocument` | `text` or `source` | the program as a readable document (HTML, PDF, Word or Markdown) |
| `getScasp` | `sessionModule` | the program as s(CASP) |
| `getLps` | `le` or `sessionModule` | the program as LPS |
| `importFormats` | – | the importers |
| `importForeign` | `name`, `text`/`base64` | translate another system's file into LE |
| `exportFormats` | `le` | the exporters that can write the program |
| `exportForeign` | `le`, `exporter` | write the program for another system |
| `list_models` | – | the LLM (large language model) models, and the providers for which the server has a key |
| `nl_to_le` | `sentence` | English into LE facts or a query, with one call to an LLM |
| `applyFactsBackground` | `content`, `facts` | the facts that the program's facts background gives |
| `assistant_command` | `command`, `content` | start an LE Assistant job |
| `assistant_status` | `job_id` | ask for the status of the job |
| `assistant_interrupt` | `job_id` | interrupt the job |
| `contract_start` | materials | start a Contract Assistant job |
| `contract_status` | `job` | ask for the status of the job |
| `contract_result` | `job` | the result of the job |
| `contract_interrupt` | `job` | stop the job |
| `contract_cost_estimate` | configuration | the price of the job, before it runs |

---

## Programs and examples

### `list_examples` — List the example programs

**Request**: no fields.

**Reply**

```json
{ "examples": [ "alice", "citizenship", "collections/kowalski-book/above_transitivity", ... ] }
```

The reply gives the names of the `.le` programs that the caller can open. The server
searches `examples/moreExamples/` and the extra folders recursively, prefixing the
programs of each extra folder with its root name. With `?lang=` for a language that
has its own folder, that folder's programs come first, as `<lang>/<name>`. Copies of
the libraries in `lib/` and the files in `sources/` folders are left out.

### `examples` — Read an example program

**Request**

| Field | Type | Description |
|-------|------|-------------|
| `file` | string | an example name, for example `"citizenship"` |

**Reply**: `{ "document": "<LE source text>" }`.

- If the name matches no file, the reply is
  `{ "answer": "File not found", "details": "<path>", "document": "" }`.
- For a restricted example, the reply is
  `{ "error": "<message>", "loginRequired": true }` when the caller has not signed
  in, because signing in may give access. If the caller signed in but has no licence
  for that example, the reply is `{ "error": "<message>" }`.

### `load` — Load a program into a new session

**Request**: the text, or an example. For the text:

| Field | Type | Description |
|-------|------|-------------|
| `le` | string | the text of the program |
| `source`, `base` | string | optional, [see above](#programs-sent-as-text-le-source-base) |

For an example:

| Field | Type | Description |
|-------|------|-------------|
| `file` | string | an example name ([see above](#example-names-and-access)). The server adds `.le` when the name has no extension and a file `<name>.le` exists. It reads a file whose name ends in `.le` as Logical English, and any other file as plain Prolog |

**Reply**

```json
{
  "sessionModule": "s536aee7e-…",
  "kb": "citizenship",
  "language": "le",
  "target": "prolog",
  "templates": [ "a person acquires British citizenship on a date", ... ],
  "template_defs": [ { "label": "*a person* acquires British citizenship on *a date*",
                       "scenario_element": false, "judged": false, "values": [[], []] }, ... ],
  "queries": [ { "name": "one", "template": "acquires_British_citizenship_on(_A,_B)",
                 "le": "which person acquires British citizenship on which date" } ],
  "examples": [ { "name": "alice" }, { "name": "harry" } ],
  "included_resources": [ { "resource": "...", "start": 0, "end": 0, "rules": 3, "templates": 2 } ],
  "fact_images": [ { "start": 0, "end": 0, "url": "..." } ],
  "template_images": [ { "literal": "...", "url": "..." } ],
  "views": [ ... ],
  "citations": [ ... ],
  "issues": [ { "severity": "error|warning|…", "type": "...", "message": "...", "fix": "...", "start": 0, "end": 0 } ]
}
```

- `kb` is the name of the program, or null when the program has no name. `language`
  is `le` or `prolog`. `target` is the target language that the program declares,
  for example `prolog` or `lps`.
- `examples` are the scenarios of the program.
- `template_defs` gives the templates with their placeholders, and says whether each
  template is a scenario element and whether it is judged. Each placeholder holds the
  values that the rules read in that position, which the Scenario Editor offers as
  choices.
- `views` contains the program's LE views, already compiled
  ([language.md §17.10](../reference/language.md)). `citations` contains the places
  where the program cites a document that `provenanceAt` can show.
- `issues` contains the errors and warnings that the verifier found in the program
  ([warnings](../guide/warnings.md)).

If a program does not load, or is an example the caller cannot open, the reply is
the `500` reply described under "Errors".

### `documentText` — The text of a cited document

**Request**: `address`, a URL or a path relative to the program's folder, and
`source` or `base`, as for `load`.

**Reply**: `{ "text": "...", "address": "..." }`, or `{ "error": "<reason>" }`, where
the reason is `"no such document file"` when the file does not exist, or a message
about a document that the caller's licences do not include.

### `originals` — The original files a program was converted from

**Request**: `source`, the example name with which you opened the program, or
`base`.

**Reply**: `{ "files": [ "sources/…", ... ] }`, the text files (at most 500; other
files are left out) in the `sources/` folder next to the program. Read each with
`documentText`. A program with no such files gets `{ "files": [] }`.

---

## Answering queries

### `answeringQuery` — Answer a query in a session

The editor's query panel uses this operation. The request must contain a
`sessionModule` from `load`.

**Request**

| Field | Type | Description |
|-------|------|-------------|
| `sessionModule` | string | from `load` |
| `query` | string | the name of a query of the program (for example `"one"`) |
| `customQuery` | string or null | instead of `query`: a question in LE, the part after `query … is:`, read against the program's templates |
| `scenario` | string | a scenario name; `""` for no scenario. A string that contains `(` is read as a Prolog fact or a list of Prolog facts |
| `customScenario` | string or null | instead of `scenario`: facts in LE, read against the program's templates |
| `detailedFailures` | boolean | optional: when the query fails, the explanation contains one node for each rule that the server tried |
| `whyNot` | boolean | optional: for a query with no answer, the reply also contains `unmet` ([language.md §17.10](../reference/language.md), "Why not"); sets `detailedFailures` to true |
| `keep` | list of strings | optional: the template labels whose facts a flip query does not change ([language.md §17.7](../reference/language.md)) |
| `hideRepeated` | boolean | optional, true by default: hide a sub-explanation that the reply already showed (`false` shows each one in full) |
| `largerImportantReasons` | boolean | optional, true by default: when the query fails, the important reason names the three deepest failures, not one |
| `timeLimit` | number | optional: the seconds the query can use, instead of 240 (from 10 to 1800). The editor's **Keep going** button sends this field |
| `debug` | boolean | optional: run the query under the debugger that is connected to the session through `/dap` |

Each call replaces the facts in the session with the facts of the scenario, or with
the facts that the request gives.

**Reply — the query has answers**

```json
{
  "result": "ok",
  "results": [
    { "answer": "John acquires British citizenship on 2021-10-09",
      "goal": "John acquires British citizenship on 2021-10-09",
      "unknowns": [ "<LE sentence>", ... ],
      "why": [ <explanation node>, ... ],
      "strongestReason": "2021-10-09 is after commencement",
      "strongestReasonPath": "1.2" }
  ],
  "checklist": []
}
```

- The reply contains one result for each distinct answer: two answers with the same
  sentence and the same unknowns are given once.
- `goal` is the answer as a sentence that the server can read back as the same
  answer.
- `unknowns` gives, as LE sentences, the goals that the answer assumes (abduction);
  it is empty when the answer assumes nothing.
- `strongestReason` summarises the explanation in one line, and
  `strongestReasonPath` gives its node's place in `why`, counting from 1: `"1.2"` is
  the second child of the first root.
- `checklist` is `[{section, status}]`, in checklist order, for a program that uses
  the reserved sections applicability, question and remedy
  ([language.md §17](../reference/language.md)), and `[]` for any other program.

**Reply — no answer**

```json
{
  "result": "ok",
  "results": [],
  "why": [ <failure explanation node>, ... ],
  "strongestReason": "it is not the case that 2021-10-09 is after commencement",
  "strongestReasonPath": "1.1.2",
  "checklist": [],
  "unmet": [ ... ]
}
```

`unmet` is present only when the request asked for `whyNot`. It is a list of
`{literal, kind, facts, ruleStart, ruleEnd, rule?, provenance?, label?, goal?, values?}`.
`kind` is `not_met`, or `not_stated` for a fact that the case could state but does
not. `facts` contains the conditions of the asking rule that were true; `rule` is
that rule's name, present only when its author named it, and `provenance` its
provenance. A `not_stated` item also contains the template's `label`, the `goal`
that must be stated and, for each placeholder, the `values` that the rules read
there.

**Other replies**

- `{ "error": "<parse message>" }` — the server could not read the request's
  scenario or query.
- `{ "result": "interrupted", "interrupted": true }` — `interruptQuery` stopped the
  query before it found an answer. If it had found some, the reply is
  `{ "result": "ok", "interrupted": true, "incomplete": true, "results": [...] }`,
  with those answers, each as in a full reply.
- `{ "result": "timeout", "timedOut": true, "timeLimit": <seconds>, "error": "<message>" }` —
  the query used all its time before it found an answer, and the server stopped it.
  A query has 240 seconds, or the request's `timeLimit`; with `debug: true` it has
  3600 seconds, because that time includes the time the debugger is paused. If the
  query had found answers, the reply is
  `{ "result": "ok", "timedOut": true, "incomplete": true, "timeLimit": <seconds>, "results": [...] }`,
  with those answers; a new request with a larger `timeLimit` may find more.
- `"explanations": "short"` in a reply with answers means that the explanations do
  not show why each condition of the form "it is not the case that ..." is true. On a
  large program, explaining these conditions is most of the work, so the query first
  runs with full explanations for a quarter of its time (at most 20 seconds) and, if
  that is not enough, runs again without them. The answers from the first run keep
  their full explanations, and later runs of the same query on the same program
  start without these explanations at once.
- Every operation other than `answeringQuery` can run for 300 seconds; after that,
  the request fails with status 500.
- `{ "results": [], "error": "Explanation failed", "result": "ok" }` — the query has
  no answer, and the server could not explain why.
- A reply can also contain `valueWarnings`, the values in the supplied facts that no
  rule can read in their position, each `{fact, value, kind, message, fix}`.
- `{ "error": "Session expired", "session_expired": true }`.

### `interruptQuery` — Interrupt a running query

**Request**: `sessionModule`.

**Reply**: `{ "result": "ok", "interrupted": true }` when an `answeringQuery` was
running in that session; the stopped `answeringQuery` then replies `interrupted` to
its own caller. If no query was running, the reply is
`{ "result": "ok", "interrupted": false, "message": "No running query" }`.

### `openQuestions` — What a case does not state

This operation gives the facts that a case must have before the server can answer a
query, for a screen that asks the user for them. In the views, the sentence for this
operation is "the result asks what is missing".

**Request**: `sessionModule`, `query` or `customQuery`, and `scenario` or
`customScenario`, all as for `answeringQuery`.

**Reply**

```json
{ "holds": false,
  "missing": [ { "literal": "...", "label": "*a date* is after commencement",
                 "goal": "2021-10-09 is after commencement", "values": [[]] } ],
  "touched": [ ... ] }
```

`holds` says whether the query has an answer. `missing` gives the case facts whose
absence made the nearest attempts fail, so stating one of them may give a result.
`touched` gives all the case facts that the attempt looked for and did not find. A
case fact is a fact of a template marked "scenario element" or "judged" or, in a
program that marks no template in either way, of a template that no rule concludes.
The errors are `{ "error": "No KB loaded" }`, a message that says what the server
could not read, and `{ "error": "Could not set up the query" }`.

### `answer` — Load a document and explain its first answer

This operation keeps nothing between calls: the server loads the document into a
separate session, sets the named scenario, runs the query, and deletes the session.

**Request**

| Field | Type | Description |
|-------|------|-------------|
| `document` | string | the text of the program |
| `theQuery` | string | a query name, for example `"one"` |
| `scenario` | string | a scenario name, for example `"alice"` |
| `source`, `base` | string | optional, [see above](#programs-sent-as-text-le-source-base) |
| `hideRepeated` | boolean | optional, as for `answeringQuery` |

**Reply**: `{ "answer": [ <explanation node>, ... ] }`, or
`{ "answer": "No answer found" }`. If the program does not know the scenario name,
the reply is `{ "error": "Scenario not found" }`.

### `explain` — Load a document and explain every answer

This operation is the same as `answer`, but explains each distinct answer, not only
the first.

**Request**: the fields of `answer`.

**Reply**: `{ "results": [ [ <explanation node>, ... ], ... ] }`, with one
explanation for each distinct answer. If the program does not know the scenario
name, the reply is `{ "error": "Scenario not found" }`.

### `query` — Run a Prolog goal

This low-level operation runs a Prolog goal against one module.

**Request**

| Field | Type | Description |
|-------|------|-------------|
| `theQuery` | string | a Prolog goal, for example `"acquires_British_citizenship_on(P, D)"` |
| `module` | string | a session module, or the module of a loaded knowledge base, for which the server makes a separate session |
| `facts` | list of strings | optional: facts in Prolog, which the server adds before the goal runs |
| `hideRepeated` | boolean | optional |

**Reply**

```json
{ "results": [ { "result": "true",
                 "bindings": { "P": "John", "D": "2021-10-09" },
                 "unknowns": [ ... ],
                 "why": [ <explanation node>, ... ] } ] }
```

If a goal has no solution, the reply is `{ "results": [ { "result": "false" } ] }`.
Facts that you add to a session module stay in that session after the call.

### `loadFactsAndQuery` — Add Prolog facts to a session and run a goal

**Request**

| Field | Type | Description |
|-------|------|-------------|
| `sessionModule` | string | from `load` |
| `facts` | list of strings | Prolog facts to add to the session, for example `"is_born_in_on(bob, 'the UK', '2021-10-09')"` |
| `goal` | string | optional: a Prolog goal to run after the facts are added |
| `hideRepeated` | boolean | optional |

**Reply**

- A request without `goal` gets `{ "facts": [ ... ], "result": "ok" }`.
- A request with a `goal` that has solutions gets `{ "facts": [ ... ], "goal": "...", "answers": [ { "bindings": { "X": ... }, "explanation": ... } ], "result": "true" }`.
- A request with a `goal` that has no solution gets `{ "result": "false" }`.

### `scaspQuery` — Answer a query with s(CASP)

The server answers the query with the s(CASP) engine instead of its own reasoner
([s(CASP) reference](../reference/scasp.md)).

**Request**

| Field | Type | Description |
|-------|------|-------------|
| `sessionModule` | string | from `load` |
| `query` or `customQuery` | string | a query name, or a question in LE |
| `scenario` | string | optional: a scenario name |
| `timeLimit` | number | optional: the seconds the query can run, 10 by default |
| `le` | string | optional: the program's text, so that a refusal can name the lines that cause it |

**Reply**

```json
{ "result": "ok", "engine": "scasp", "modelCount": 2, "issues": [ ... ],
  "results": [ { "answer": "...", "why": <node>, "bindings": { "X": "..." },
                 "unknowns": [ ... ], "assumptions": [ ... ],
                 "symbolic": false, "constraints": [],
                 "modelIndex": 1, "modelCount": 2 } ] }
```

The reply contains one result for each distinct possible world (one answer with one
set of assumptions). An answer about anything that meets some conditions, rather
than about one particular thing, is marked `symbolic`, and its `constraints` state
those conditions in LE words. Each item of `issues` is `{kind, ruleId, message}`. A
program with a construct that s(CASP) cannot state correctly is refused, exactly as
`getScasp` refuses it. The other errors are
`{ "error": "No KB loaded" }`, a message that the engine is not installed, and
`{ "error": "Unknown query for the s(CASP) engine" }`.

---

## Explanations and the Proof Game

### `explanationDrill` — The Explanation Drill

This operation drives the "suspects tree" drill on an explanation: the drill selects
the node that best divides the part of the tree still in question, and asks the
reader whether they understand that node.

**Request**

| Field | Type | Description |
|-------|------|-------------|
| `sessionModule` | string | a session, in which the drill records its progress |
| `why` | explanation | the explanation tree, on the first call; later calls can omit it |
| `answers` | list | the reader's replies so far, in order: `"yes"` when the reader understands the node, `"not_yet"` to go down into it |

**Reply**

```json
{ "ok": true, "initialCount": 17, "progress": 5, "topPath": "1.2",
  "questions": [ { "path": "1.2", "text": "...", "start": 0, "end": 0, "answer": "not_yet" } ],
  "pending": { "path": "1.2.1", "text": "...", "start": 0, "end": 0 } }
```

`pending` is the next question, null when the drill is complete. `initialCount` is
the number of nodes in the full tree, and `progress` the number of nodes in the part
that the reader understands. The errors are
`{ "error": "No explanation to drill" }` and the reply for an expired session.

### `getGameData` — Cards for the Proof Game

**Request**: `sessionModule`, `query` or `customQuery`, and `scenario` or
`customScenario`, all as for `answeringQuery`, and optionally `hideRepeated` and
`answerIndex`, which selects the answer that the game proves (counting from 0).

**Reply**

```json
{ "result": "ok",
  "gameData": { "rules": [ ... ], "facts": [ ... ], "query": "<LE text>",
                "queryTokens": [ ... ], "sessionModule": "...",
                "queryConditions": [ ... ], "queryConditionTokens": [ ... ],
                "queryRanges": [ ... ], "queryNaf": [ ... ], "queryForall": [ ... ],
                "queryTypeCheck": [ ... ],
                "explanation": <explanation of the chosen answer, or of the failure>,
                "answers": [ "<answer label>", ... ], "answerIndex": 0,
                "failed": false } }
```

`le_proof_game.pl` makes the rule cards and fact cards, in the shape that the Proof
Game window needs ([the Proof Game](../guide/proof-game.md)). `answers` contains at
most 25 answers; an answer that is true only because of assumptions lists them in
its label. A query with no answer is played as a failure: `answers` is empty,
`failed` is `true`, and `explanation` holds the query's failure explanation, the
spine of the failure that the board builds. If the server cannot make the game, the
reply is `{ "error": "...", "gameDataError": true }`.

### `unifyGameNodes` — Check a Proof Game board

**Request**

| Field | Type | Description |
|-------|------|-------------|
| `sessionModule` | string | the session of the game, as `getGameData` left it |
| `nodes` | list | one `{instanceId, templateId}` for each card on the board; a FAIL card has the `templateId` `"fail"` |
| `edges` | list | `{child, parent, bodyIndex, subIndex?}`: the child card satisfies the parent's condition number `bodyIndex`, counting from 0. `subIndex` selects one part of a "for all cases" condition |

**Reply**: `{ "result": "ok", "status": "ok", "nodes": [ {instanceId, head, headTokens, body, bodyTokens, bodyForall, bodyNafInner, bodyHolds}, ... ] }`
— the cards, each with the values that the connections force. `status` is
`"clash"` when the connections cannot agree, and `"error"`, with a message in
`error`, when a card is unknown.

---

## Inspecting a loaded program

All the operations in this section work at one place in the program, given by
`position`, counted in characters from the start of the program text. Each also
takes two optional fields, `line` (the text of the cursor's line) and `lineStart`
(the position where that line starts), with which the server can tell a rule's head
(its conclusion) from its conditions.

### `getProlog` — The Prolog clause at a position

**Request**: `sessionModule`, `position`.

**Reply**: `{ "prolog": "<clause, as portray_clause/1 writes it>" }`. The errors are
`{ "error": "No term found at this position" }` and `{ "error": "No KB loaded" }`.

### `predicateAt` — The predicate at a position

The editor's "Show definition" and "Fold/Unfold all rules" functions use this
operation.

**Request**: `sessionModule`, `position`, `line`, `lineStart`.

**Reply**

```json
{ "le": "*person* acquires British citizenship on *date*",
  "functor": "acquires_British_citizenship_on", "arity": 2,
  "template": { "start": 180, "end": 231 },
  "rules": [ { "start": 611, "end": 954 } ] }
```

`template` is not in the reply when the program declares no template for the
predicate. The errors are `{ "error": "No predicate at this position" }` and
`{ "error": "No KB loaded" }`.

### `predicateOccurrences` — Every mention of the predicate at a position

The "Show occurrences" function uses this operation.

**Request**: the fields of `predicateAt`.

**Reply**: `{ le, functor, arity, occurrences: [ {start, end, kind, context, text}, ... ] }`,
in text order. `kind` is the type of mention: `template`, `fact`, `head`,
`condition`, `scenario` or `query`. `context` is the name of the scenario or query
that contains the mention, or `""`. `text` is the LE sentence at that place: because
a rule's `start` and `end` cover the whole rule, `text` shows the reader which line to
look at. The errors are the same as for `predicateAt`.

### `provenanceAt` — The document cited at a position

This operation gives the citation at one place in the program. The editor's View
Original Text function now uses `originalTextAt`, which does the same and more.

**Request**: `sessionModule`, `position`, `line`, `lineStart`.

**Reply**

```json
{ "provenance": { "source": "...", "document": "...", "locator": "...", "quote": "...",
                  "rationale": "...", "url": "...", "text": "..." },
  "rule": "<rule label>" }
```

`rule` is null unless the citation belongs to a rule that its author named. Each
field that the program does not give is null. The errors are
`{ "error": "No cited document at this position" }` and
`{ "error": "No KB loaded" }`.

### `originalTextAt` — Where the original of a position is

The "View Original Text" function uses this operation.

**Request**: `sessionModule`, `position`, `line`, `lineStart`, and `source` or
`base`, which say where the program's folder is when the session does not know.

**Reply**: the `kind` field gives the type of reply. The server tries these types in
this order:

- `"citation"`: `{ kind, provenance, rule }`, the same fields as `provenanceAt`,
  when it can show the citation at that place. When the citation refers to a text
  file and its locator names an identifier, as `at MathVariable PremiumTaxMV` does,
  the reply also contains the passage that defines that identifier, in `quote` and
  `at`.
- `"passage"`: `{ kind, construct: {kind, name}, rule, via, provenance }`, when the
  server found the construct at the cursor (a `rule`, `fact`, `table`, `template`,
  `scenario` or `query`) in the files the program was written from.
  `provenance.text` names the file (`"sources/…"`) and `document` gives its name;
  `locator` is the identifier found; `quote` is the passage itself, and `at` its
  `[start, end]` in the file's readable text, as `documentText` gives it. `quote` and
  `at` are null when the construct's original is the whole file, not one passage.
  `via` says which link found the passage: `label`, `ledger` or `citation`.
- `"originals"`: `{ kind, construct, files: [{document, text}], hinted }`, when the
  server found no passage; `hinted` gives the files that the ledger names for the
  construct.
- `"none"`: `{ kind, construct }`. The program keeps no original text.

The error is `{ "error": "No KB loaded" }`.

### `is_a_hierarchy` — The type hierarchy

**Request**: `sessionModule`.

**Reply**: `{ "hierarchy": [ { "type": "...", "range": { "start": 0, "end": 0 } | null, "children": [ ... ] }, ... ] }`
— the types that the program's `is a` facts and rules name, as one or more trees.
Each type contains the `start` and `end` of the statement that makes it a subtype of
another type. If a program states no such fact or rule, the reply is
`{ "hierarchy": [] }`. If the session does not exist, the reply is
`{ "error": "No KB loaded" }`.

### `graph` — The program as a graph

**Request**: `sessionModule`.

**Reply**: `{ "nodes": [ { "data": {...} } ], "edges": [ { "data": {...} } ] }` — the
nodes and edges, in Cytoscape's element format. A node's `data` contains `id`, `type`
(`template`, `rule`, `fact`, `scenario` or `query`), `label` and
`source: {start, end}`; a template also has `functor` and `arity`, and a fact in a
scenario `parent`. An edge's `data` contains `id`, `source`, `target` and `type`
(`uses`, `scopes`, …). See [docs/dev/graph.md](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/docs/dev/graph.md). If the session does not exist, the
reply is `{ "error": "No KB loaded" }`.

### `testReport` — Run the program's tests

The server runs all the `<query> expects answers [...]` tests in the program's
scenarios.

**Request**: `le`, with `source` or `base`.

**Reply**

```json
{ "passed": 4, "failed": 0, "errors": 0,
  "tests": [ { "scenario": "alice", "query": "one", "status": "pass|fail|error",
               "expected": [], "actual": [], "unknowns": [], "expectedUnknowns": [],
               "message": "" } ] }
```

A failing test fills in `expected`, `actual` and the unknowns; a test that cannot
complete fills in `message`. If a program does not load, the reply is
`{ "error": "The program could not be loaded" }`.

---

## Views

A view describes a screen for one kind of decision; see
[LE Views](../tutorials/views.md) and
[language.md §17.10](../reference/language.md).

### `automaticView` — The automatic view

This operation gives the view that the server draws from the program itself, for a
program that declares no view. The executive page uses it.

**Request**: `sessionModule`, and optionally `name`, the program's file name, which
names the view when the program itself has no name.

**Reply**: `{ "view": { ... } }` — the compiled view, in the same shape as the
`views` field of `load`'s reply. If the server cannot make a view from the
program, the reply is `{ "error": "No view could be drawn from this program" }`.

### `draftView` — Draft a view section

The LE Assistant's "Generate LE view" function uses this operation: the server writes
a first view section for the program, as LE text that the author can add at the end
of the program.

**Request**: `sessionModule`, and optionally `name`, the program's name.

**Reply**: `{ "view": "the view … is:\n    …" }`, or `{ "error": "No KB loaded" }`.

### `legalView` — The legal view of an LPS program

This operation gives a view of a program in LE for LPS that a lawyer can read: who
can do what, when, and with what effect. The server writes this view as an ordinary
LE program.

**Request**: `le`, with `source` or `base`.

**Reply**: `{ "document": "<LE text>", "name": "<program name>", "issues": [ {severity, code, message} ] }`.
The reply is `{ "error": "<message>" }` when the program does not declare
`the target language is: lps`, does not load, or yields no view.

### `readableDocument` — The program as a readable document

This operation gives the program as a document for someone who reads it without the
editor: the program's statements word for word, numbered, with links from each
sentence to where it is defined and an index of the templates. See
[Readable documents](../guide/readable-documents.md).

**Request**: `text`, the program, or no `text` and `source`, an example of the
server. Optionally: `source`, the example that the program was opened as (its
includes are found beside it, and the document has its name); `format`, one of
`html` (the default), `pdf`, `docx` or `md`; `style`, one of `plain` (the
default), `compact`, `legal`, `cute` or `editor`; `comments`, `true` to include
the comments; `linkBase`, the address of the server (for example
`https://example.org`), for links to the documents of included resources.

**Reply**: `{ "content": "…", "mime": "text/html; charset=utf-8", "fileName": "citizenship.html", "encoding": "utf8" }`.
For `docx`, `content` is the file in base64 and `encoding` is `"base64"`; for `pdf`,
`content` is an HTML page that opens the browser's print dialog. The reply is
`{ "error": "<message>" }` when the server does not have the example or you cannot
open it.

The address `/readable/<example>?format=…&style=…&comments=true` gives the same
document, for a visitor who is signed in.

---

## Other targets, import and export

### `getScasp` — The program as s(CASP)

**Request**: `sessionModule`, and optionally `le`, the program's text, so that a
refusal can name the lines that cause it.

**Reply**: `{ "scasp": "<s(CASP) program>", "issues": [ {kind, ruleId, message} ] }`.

A program that uses a construct s(CASP) cannot state correctly is refused with
`{ "error": "<one sentence>", "exporter": "s(CASP)", "problems": [ {line, message, text} ], "issues": [...] }`.
The other errors are `{ "error": "No KB loaded" }`, and a message saying that the
s(CASP) engine is not installed on the server.

### `getLps` — The program as LPS

This operation translates Logical English into LPS (in LPS2:
`docs/dev/le-lps-interface.md` §3.1).

**Request**: `le`, with `source` or `base`, or `sessionModule`. A request with `le`
gets provenance with line and column numbers; one with only `sessionModule` gets
empty provenance.

**Reply**: `{ "lps": "<LPS text>", "provenance": [ {index, line, col, kind} ], "issues": [ {severity, type, message, line, col} ] }`,
or `{ "error": "getLps needs either the document text (le) or a loaded sessionModule" }`.

### `importFormats` — The importers

**Request**: no fields.

**Reply**: `{ "formats": [ { "id": "miniscript", "title": "...", "extensions": [ "ms", ... ] }, ... ] }`
— the translators that File ▸ Open gives (`le_import.pl`).

### `importForeign` — Translate another system's file

**Request**

| Field | Type | Description |
|-------|------|-------------|
| `name` | string | the file name, whose extension selects the translator |
| `text` | string | the file's content, for a text file |
| `base64` | string | instead of `text`: the content in base64, for an archive or any other binary file |
| `importer` | string | optional: the `id` of a translator to use whatever the file name |

**Reply**: `{ "document": "<LE text>", "fileName": "<stem>.le", "source": "imported/<id>/<stem>", "importer": "<title>|null", "notes": [ ... ], "files": [ ... ] }`
— open the new program with the name in `source`, so that the server can find the
files it includes. The reply is `{ "error": "..." }` when the file is too large or
the server could read nothing from it.

### `exportFormats` — The exporters that apply

**Request**: `le`, with `source` or `base`.

**Reply**: `{ "formats": [ { "id": "legalruleml", "title": "...", "extension": "lrml" }, ... ] }`
— the exporters that can write this program; the list is empty when the program does
not load.

### `exportForeign` — Write the program for another system

**Request**: `le`, with `source` or `base`, and `exporter`, one of the `id` values
from `exportFormats`.

**Reply**: `{ "document": "...", "fileName": "...", "exporter": "<title>", "notes": [ ... ], "links": [ {title, url} ] }`.
The exporter refuses a program that it cannot translate correctly, with
`{ "error": "...", "exporter": "...", "problems": [ {line, message, text} ] }`,
where `line` is null when the exporter cannot say which line causes the problem. If
a program does not load, the reply is
`{ "error": "The program could not be loaded" }`.

---

## LLM features

The operations in this section use an LLM (large language model). Each takes the
model's short name, as `list_models` gives it, and optionally an `api_keys` object
that maps each provider to the key to use with it. The providers are `openai`,
`anthropic`, `groq`, `together`, and `google` for Gemini. For a provider with no key
in the request, the server uses its own start-up key, if it has one.

### `list_models` — The LLM models

**Request**: no fields.

**Reply**: `{ "models": [ { "short": "gpt-4o", "provider": "openai", "api_model": "gpt-4o" }, ... ], "server_keys": [ "openai", ... ] }`
— `server_keys` gives the providers for which the server itself has a key.

### `nl_to_le` — Write it in English

The server makes one synchronous call to the LLM, which changes English into LE facts,
or into the body of a query, using the program's templates. The server then checks
the result against the program (`nl_to_le.pl`).

**Request**

| Field | Type | Description |
|-------|------|-------------|
| `sentence` | string | the English text |
| `kind` | string | `"facts"` (default) or `"query"` |
| `templates` | list of strings | the template labels, with their `*…*` placeholders, that the new text can use |
| `content` | string | the program, against which the new text is checked |
| `model` | string | optional, `"openai/gpt-oss-120b"` by default |
| `api_keys` | object | optional |
| `document` | string | optional: the name of the document that the facts come from, which each new fact then cites |
| `address` | string | optional, together with `document`: where the document's text is |
| `source`, `base` | string | optional: where the program is, so that the server can find the templates it includes |

**Reply**: `{ "result": "ok", "le": "<LE text>", "warnings": [ "[warning] line 2: …", ... ], "document_facts": [ ... ] }`.
`warnings` gives the issues that the new text adds to the program, most important
first, at most six followed by "… and N more". `document_facts` contains the
statements that say where `document` is, and is empty when the request gives no
`address`. If the conversion fails, the reply is
`{ "result": "error", "error": "<message>" }`.

When the program names a facts background (language reference §14.5) and `kind` is
`"facts"`, the reply also has `background`, else `background` is `null`:
`{ "lines": [...], "derived": [{ "fact", "line", "program", "rule", "passage", "from" }],
"noted": [{ "fact", "produced" }], "unused": [...], "notes": [...], "questions": [...],
"alternatives": [[{ "line", "with" }]], "programs": [...] }`. `le` is then the facts of
`lines`: the facts of the program that the text states, and the facts that the
background programs gave, with their trailers. `alternatives` gives the values that
`lines` leaves out: for each thing with two values of a template with one value, one
entry for each value, with the derived facts that rest on that value (`with`). Run
the query once for each choice of values to get the answers of the case.

### `applyFactsBackground` — Apply the facts background

The server runs the program's facts background on facts that are already written
(`le_background.pl`). The Scenario Editor's **Apply the facts background** button
uses this operation.

| Field | Type | Description |
|-------|------|-------------|
| `content` | string | the program |
| `facts` | list of strings, or string | the facts, one on each line |
| `source`, `base` | string | optional: the location of the program, to find its background programs |

**Reply**: `{ "result": "ok", "background": { ... } }`, with the same `background` as
`nl_to_le`, or `{ "result": "error", "error": "<message>" }`.

### `assistant_command` — Start an LE Assistant job

The server starts the LE Assistant on the program
([docs/dev/assistant.md](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/docs/dev/assistant.md)) as a background job, whose progress
the client polls with `assistant_status`.

**Request**

| Field | Type | Description |
|-------|------|-------------|
| `command` | string | the user's request |
| `content` | string | the current text of the program |
| `mode` | string | `"light"` or `"deep"`. `"light"` is an agent that runs in the server itself (`le_assistant_light.pl`). `"deep"` (the default when the request gives no mode) is an `opencode` agent that works in a separate folder |
| `model` | string | the short name of a model |
| `api_keys` | object | optional |
| `max_steps` | number | light mode: the most steps the agent can take, 10 by default |
| `session_id` | string | deep mode: the conversation to continue, as a previous `assistant_status` gave it |

**Reply**: `{ "result": "ok", "job_id": "job_7" }`.

### `assistant_status` — Poll an LE Assistant job

**Request**: `job_id`.

**Reply while running**: `{ "result": "ok", "status": "running", "stdout": "...", "stderr": "..." }`
— the output so far, while the job continues.

**Reply when finished**

```json
{ "result": "ok", "status": "finished", "exit_status": "exit(0)",
  "stdout": "<the assistant's answer>", "stderr": "...",
  "new_content": "<the program after the job>", "session_id": "<conversation id>" }
```

If the server does not know the job, the reply is
`{ "result": "error", "error": "Job not found" }`.

### `assistant_interrupt` — Interrupt an LE Assistant job

**Request**: `job_id`.

**Reply**: `{ "result": "ok", "message": "Job interrupted" }`, or the same reply with
the message `"Job already finished"`. If the server does not know the job, the reply
is `{ "result": "error", "error": "Job not found" }`.

### `contract_start` — Start a Contract Assistant job

The Contract Assistant changes the materials it receives into a tested LE program,
in a background job. The work is done by `le_contract_assistant.pl`, the module of
the licensed LE Contract Assistant, whose pages are at
`/web_extras/contract_assistant/`. A server without this module replies to each
`contract_…` operation with
`{ "error": "<it is not installed here>", "not_installed": true }`. The server keeps
a job's files in `contract_jobs/<job>/`, or in the folder that
`$LE_CONTRACT_JOBS_DIR` names, on disk, so that after a restart it can still report
a job's state and give its result.

The five `contract_…` operations are part of the **LE Contract Assistant** licence
(the capability `contract_assistant`; [signing in](../guide/accounts.md)). If a
request's sign-in lacks this licence, the reply is
`{ "error": "<why, and how to obtain it>", "unlicensed": true }`. A server that
started with `NO_RESTRICTIONS=true` replies to all callers.

**Request**

| Field | Type | Description |
|-------|------|-------------|
| `mode` | string | `"contract"`, `"scenario"`, `"query"`, `"residue"`, `"population"` or `"collection"`. `"contract"` is the default when the request gives no mode: materials in, a full program out. `"scenario"` and `"query"` make one new block for a program that already exists. `"population"` fills a schema from the wording. `"collection"` converts each of `documents` and assembles the programs |
| `wording` | upload | the wording of the contract; a request in `contract` mode must contain it, or `wording_url` |
| `wording_url` | string | instead of `wording`: the URL of the wording (a PDF, a web page, a Word file or a text file), which the server fetches and converts, and which the program cites as where the wording is published |
| `schedule`, `cases` | upload or list of uploads | optional, in `contract` mode |
| `existing_code` | string | optional: LE that the program must include |
| `program` | string | in `scenario` and `query` modes: the program for the new block; `existing_code` if absent |
| `text` | string or upload | in `scenario` and `query` modes: the English to convert. In `residue` mode: optional background |
| `name` | string | optional: the name of the new block |
| `instructions` | string | optional: more instructions for the assistant, in free text |
| `model`, `judge_model` | string | `"claude-sonnet"` by default; the judge uses the working model unless the request names one for it |
| `branch_models` | list of strings | optional, in `contract` mode: the models that write and repair the competing drafts ("branches"), in turn. For example, with `["gpt-5.6-sol", "Qwen/Qwen3.8-2.4T-A95B"]`, the first model does branches 1 and 3, and the second branch 2. The tests rank all the branches together |
| `jury_models` | list of strings | optional: two or three models from different companies, which write and check the probes and, with the effort dial at 2 or 3, also make the vocabulary and the drafts |
| `profile` | string | optional: `"auto"` (the default), `"none"`, or the name of a profile: `"policy_schedule"`, `"coverage_policy"`, `"tariff"`, `"legal_opinion"`, `"csa"` |
| `questions` | list of strings | optional: the kinds of question that the program must answer, for example `["coverage", "amount"]`. By default, the questions of the profile |
| `target_language` | string | optional. In `contract` mode the assistant writes the rules in Prolog first, and then writes the Logical English from the Prolog (`"prolog_form"`, the default). `"le_direct"` writes the Logical English directly; a request with `existing_code` and the documents of a collection always do. `"lps"` writes Logical English for LPS: each case is then a timeline, with `% expect` lines that LPS checks |
| `schema` | string | in `population` mode: a Logical English program whose templates are the elements to fill |
| `document_name` | string | in `population` mode: the name of the document, for the citations |
| `documents` | list | in `collection` mode: one item for each document. An item has a `name` and the fields of a `contract` request for that document (`wording` or `wording_url`, and optionally `schedule`, `cases`, `target`). The models, the budget, the features and the profile of the request apply to each document |
| `library` | upload | in `collection` mode: an LE program that each document's program includes |
| `collection_name` | string | in `collection` mode: the name of the folder and of the entry program |
| `api_keys` | object | optional |
| `target` | string | optional |
| `budget` | object | `{preset, effort?, k?, w?, repairs?, minutes?}`, where `preset` is `"draft"`, `"standard"` or `"thorough"`; `draft` by default. `effort` (0 to 5) is the effort dial; it replaces the preset |
| `features` | object | optional: settings to change one at a time — `probes`, `interrogation_repair`, `holdout`, `paraphrase`, `clausewise`, `diff_repairs`, `max_rewrite_errors`, `polish`; and `hide_outcomes` (`false`, `"draft"`, `"full"`), `prompt_layout` (`"steered"`, `"classic"`), `probe_jury`, `faithfulness`, `adaptive_branches` with `parallel` and `stop_after`, `hops` (0 or 1), `ledger` (`"both"` or `"structured"`). For the Prolog form: `prolog_output` (`true` adds `prolog` and `prolog_filename` to the result), `prolog_flow` (`"full"`, the default, or `"simple"`), `generality_review` (on by default with `"full"`) |
| `max_tokens` | number | optional; the server calculates a value when the request gives none |
| `reasoning` | string | `"default"` or `"minimal"` |

An upload is `{ "name": "wording.md", "text": "..." }` for a text file, or
`{ "name": "wording.pdf", "data": "<base64>" }` for all other files.

**Reply**: `{ "job": "caj_<uuid>" }`, or `{ "error": "<message>" }`.

### `contract_status` — Poll a Contract Assistant job

**Request**: `job`, and optionally `since`, the number of the first log line that
you want (the previous reply's `next_seq`).

**Reply**

```json
{ "status": "running|interrupted|finished|error", "stage": 3, "stage_label": "...",
  "branches": [ { "branch": 1, "model": "<when branch_models is set>", ... } ], "log": [ "...", ... ], "next_seq": 42,
  "config": { "mode": "contract", "model": "...", ... }, "elapsed": 120.5,
  "error": "<when status is error>" }
```

If a job is neither running nor on disk, the reply is
`{ "error": "Unknown job" }`.

### `contract_result` — The result of a Contract Assistant job

**Request**: `job`.

**Reply**: `{ "le": "<program>", "filename": "contract.le", "mode": "...", "winner": 1, "scores": [ ... ], "final_score": ..., "ledger": "<markdown>", "interrogation": {...}, "paraphrase": {...}, "existing_code": {...}, "faithfulness": {...}, "costs": {...}, "coverage": {...} }`
`costs` gives the tokens and the cost of the calls, for each stage and each model,
as the providers reported them. `coverage` gives the ledger's figures: the clauses
that the program encodes, approximates, leaves out on purpose, and does not address.
The job's folder also contains `contract.ledger.json` and `contract.ledger.md`, the
ledger in the form used by the [migrations](../integrations/index.md). The reply
also contains `recovered: true` when the server read the result from disk after a
restart. The errors are `{ "error": "Job has no result (yet)" }` and
`{ "error": "Unknown job" }`.

### `contract_interrupt` — Stop a Contract Assistant job

**Request**: `job`.

**Reply**: `{ "ok": true }`; the job stops the next time it checks whether it must.
If the job is not running, the reply is
`{ "ok": false, "error": "Job is not running" }`.

### `contract_cost_estimate` — Price a Contract Assistant job

**Request**: the settings of `contract_start` (`mode`, `model`, `judge_model`,
`budget` and `features`), and `input_chars`, the size of the selected materials.

**Reply**

```json
{ "calls": 13, "input_tokens_per_call": 32117, "output_tokens_per_call": 5000,
  "priced": true, "cost_usd": 4.12, "currency": "USD", "note": "" }
```

`priced` is false and `cost_usd` is null when the model has no price in the table or
the price table did not load; `note` says which.

---

## Explanation tree nodes

The fields `why`, `answer` and `explanation` each contain a list of nodes. A node has
this shape:

```json
{
  "type": "success | failure | unknown",
  "literal": "<LE sentence>",
  "start": 611,
  "end": 954,
  "children": [ <node>, ... ]
}
```

`start` and `end` count characters in the program text, and are absent when the node
comes from no place in the program. A node can also contain these fields:

| Field | On | Meaning |
|---|---|---|
| `naf` | success | the literal is a negation (`it is not the case that …`) |
| `ruleAttempt`, `met`, `conditions` | failure | with `detailedFailures`: one rule that the server tried, of whose `conditions` the first `met` were true |
| `typeCheck` | failure | a check of the named thing's kind, not a condition that the program states |
| `repeated`, `repeatedCount` | any | this one node stands for `repeatedCount` identical, adjacent sub-explanations |
| `repeated`, `repeatedOf` | any | the node repeats the sub-explanation at the tree path `repeatedOf`, where it is given in full |
| `provenance`, `rule`, `plain` | any | the fact or rule that proved the node cites a document: its provenance (the fields that `provenanceAt` gives), the rule's name, and the sentence without the citation |
| `resource`, … | any | the node's place is in an included file ([see above](#programs-sent-as-text-le-source-base)) |

A tree path (`strongestReasonPath`, `repeatedOf`, and the drill's `path`) numbers
the nodes from 1, so `"2.1"` is the first child of the second root.

---

## Other HTTP endpoints

| Endpoint | Description |
|---|---|
| `GET /` | the landing page, with the examples, the links, and the test runner (`?run_tests=true`) |
| `GET /editor/` | the Logical English editor |
| `GET /executive` | the executive page: select a program, a scenario and a query, and run it |
| `GET /multilingual` | the language selector; with `?lang=<code>`, a landing page for the examples of that language |
| `GET /docs/user/…` | the user documentation: a path that ends in `.md` gives the file itself, and the same path without `.md` gives the viewer |
| `GET /source/<path>` | the `.le` text of an example, given only if the path is below one of the folders in `ALLOWED_LE_EXPORTS` (a comma-separated list read at start-up, for example `examples/moreExamples`) and the caller's roles permit access |
| `GET /build_info` | `{ "build_info": "<first line of build_info.txt>" }`, or `"unknown build"` |
| `GET,POST /login`, `GET /logout` | sign in and sign out. You can sign in with Google or GitHub (the buttons go to `/auth/google` and `/auth/github`), or with the form fields `email`, `password` and `return`. The cookie `lc_session` records who signed in. The LPS server of the same domain uses the same cookie |
| `GET /whoami` | `{ "loggedIn": true, "email": "…", "provider": "google", "licenses": [{ "id", "title", "expires" }], "capabilities": [ … ] }` or `{ "loggedIn": false, "email": null, "licenses": [], "capabilities": [] }` |
| `WS /dap` | the WebSocket on which the debugger speaks the Debug Adapter Protocol ([docs/dev/debugger.md](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/docs/dev/debugger.md)) |
| `POST /mcp` | the Model Context Protocol endpoint ([mcp.md](mcp.md)) |
| `GET /list_examples`, `POST /query`, `POST /verify`, `POST /example_details` | four of the MCP tools as REST endpoints ([mcp.md](mcp.md#rest-endpoints)) |
| `GET /telemetry.js`, `GET /telemetry_test` | the usage-reporting script, and a page that checks that it works ([docs/dev/telemetry.md](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/docs/dev/telemetry.md)) |
| `POST /test_services/<name>` | stand-ins for external services that always give the same answer, for tests (`le_services.pl`) |
| `/web_extras/…` | the other web applications: the Contract Assistant, the executive page and the documentation viewer |

---

## Starting the server

Run this command from the root of the repository:

```bash
swipl -g "use_module(classic_web_api), start_api_server(3050)" -t "repeat, sleep(1000), fail"
```

`start_api_server/0`, without a port, uses 3050. The server works in its own
threads, so the goal after `-t` only keeps the process alive, as the `Dockerfile`
does. In an interactive `swipl` session, `?- start_api_server(3050).` is enough. The
server does not start if another program already uses the port.
