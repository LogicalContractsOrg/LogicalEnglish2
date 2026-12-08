# Logical English over MCP

*Kind: reference · Audience: developers · Status: current (2026-10-21: limits and keys)*

The LE (Logical English) server speaks MCP, the
[Model Context Protocol](https://modelcontextprotocol.io), through which a program
that drives a large language model (LLM), such as Claude Desktop, Claude Code or
opencode, asks another program for information. The server side is in `llm/mcp.pl`.
Through it, a client can, among other things:

- list the example programs,
- read the templates and queries of one program,
- run queries,
- check programs for mistakes.

The server also offers these four jobs without MCP, each at its own endpoint, for
clients that do not speak the protocol, such as a ChatGPT action. The deep mode of
the LE Assistant talks to this server itself. For everything else the server does,
see [web-api.md](web-api.md).

## Table of Contents
- [Transports](#transports)
- [Client setup](#client-setup)
  - [Claude Desktop](#claude-desktop)
  - [Claude Code](#claude-code)
  - [opencode (the LE Assistant)](#opencode-the-le-assistant)
  - [ChatGPT actions](#chatgpt-actions)
  - [Mike OSS: rule sets that decide legal questions](#mike-oss-rule-sets-that-decide-legal-questions)
  - [Harvey and Legora (untested)](#harvey-and-legora-untested)
- [Tools](#tools)
  - [The tools of the Contract Assistant](#the-tools-of-the-contract-assistant)
- [Resources](#resources)
- [Prompts](#prompts)
- [REST endpoints](#rest-endpoints)
- [Limits and keys](#limits-and-keys)
  - [The limits](#the-limits)
  - [When the server refuses a call](#when-the-server-refuses-a-call)
  - [Keys](#keys)
  - [The settings of a server](#the-settings-of-a-server)
- [Protocol details](#protocol-details)

## Transports

- **HTTP**: send each message to `POST /mcp` on the LE server (port 3050 unless it
  was started on another). One request holds one JSON-RPC 2.0 message, and the
  server answers it with one JSON reply. The server never opens its own channel to
  the client, so it refuses `GET /mcp` with status `405`. Start the server as
  [web-api.md](web-api.md#starting-the-server) describes.
- **STDIO**: run the server as a program that reads JSON-RPC messages from standard
  input, one per line, and writes each reply to standard output:

  ```bash
  swipl -g "use_module(llm/mcp), mcp:handle_mcp_stdio." -t halt llm/mcp.pl
  ```

  Start that program in the top folder of this repository: the server reads the
  examples and the documentation through paths relative to that folder, and cannot
  find them from anywhere else.

## Client setup

For most clients, one line is enough. The guide
[Logical English in your coding assistant](../guide/coding-assistants.md) gives that
line for Claude Code, Codex, Gemini CLI, Visual Studio Code, Cursor and Claude
Desktop, and with it installs the Logical English skill, the instructions that show
an assistant how to use these tools. The folder `llm/settings/` has an example
settings file for each client below.

### Claude Desktop

Add one of two entries to `claude_desktop_config.json`. The first starts your own
server on the same computer, talking over stdio. To use it:

1. Correct the path to `swipl` for your computer.
2. Make sure that the program starts in the top folder of the repository, for
   example through a shell that changes to that folder first (with `cd`).

```json
{
  "mcpServers": {
    "logical-english": {
      "command": "swipl",
      "args": ["-g", "use_module(llm/mcp), mcp:handle_mcp_stdio.", "-t", "halt", "llm/mcp.pl"]
    }
  }
}
```

The second entry talks to a server that is already running, through `mcp-remote`, a
small relay that forwards the messages over HTTP
(`llm/settings/claude_desktop_config.json`):

```json
{
  "mcpServers": {
    "logical-english": {
      "command": "npx",
      "args": ["mcp-remote", "http://localhost:3050/mcp"]
    }
  }
}
```

A third settings file, `llm/settings/claude_desktop_config_remote.json`, connects
the relay to the hosted server, `https://le2.logicalcontracts.com/mcp`.

### Claude Code

Run one of these two lines in the top folder of the repository. The first starts a
server over stdio; the second connects to a server that is already running:

```bash
claude mcp add logical-english -- swipl -g "use_module(llm/mcp), mcp:handle_mcp_stdio." -t halt llm/mcp.pl
claude mcp add --transport http logical-english http://localhost:3050/mcp
```

Claude Code speaks HTTP to a server itself, so it needs no relay. Add the hosted
server in the same way, at `https://le2.logicalcontracts.com/mcp`.

### opencode (the LE Assistant)

The deep mode of the LE Assistant runs `opencode` with settings that it writes from
`llm/settings/opencode_config.json.template`. These settings name one local server,
reached through `npx mcp-remote http://127.0.0.1:3050/mcp?job=<job id>`. The `job`
parameter (or an `X-LE-Job` header) says which job each checked program
belongs to, so that the assistant can return the last program that passed the check even
when the agent's edits to the files did not arrive
([docs/dev/assistant.md](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/docs/dev/assistant.md)).

### ChatGPT actions

To connect a Custom GPT:

1. Make a Custom GPT.
2. Under Configure, make a new action.
3. Paste `llm/settings/chatgpt_openapi.yaml` into the Schema field. That file
   describes [the four web addresses listed below](#rest-endpoints).
4. Set the server URL to an address of the LE server that the outside world can
   reach.

A server on your own computer has no such address until you open a tunnel to it,
with a tool such as `ngrok`.

### Mike OSS: rule sets that decide legal questions

[Mike OSS](https://mikeoss.com) is an open-source legal assistant that keeps the
documents of a matter in a project and has a language model write its answers. It
can use the tools of an MCP server; with a Logical English server, the work divides
in two:

- **The language model reads and writes.** It reads the documents of the matter
  and writes what they say as Logical English sentences, the *facts*.
- **The Logical English rule set decides and explains.** A rule set is a Logical
  English program that encodes a law or a contract rule by rule, each rule citing
  its article. The server applies the rules to the facts, and each answer comes with
  its explanation: the rules it uses, and the article of each.

Because the language model does not decide, the same facts always give the same
answer, and a reader can examine each fact and each step of each answer.

An example rule set is `regulatory/eu_ai_act_triage`. It encodes the parts of the
EU AI Act (Regulation (EU) 2024/1689) that classify an AI system: the
classification, the role of each operator, the obligations with their dates, and
whether a person must examine the matter. Open it in the editor at
<https://le2.logicalcontracts.com/editor/index.html?example=regulatory/eu_ai_act_triage>.

**Connect Mike to Logical English:**

1. In Mike, open **Settings ▸ Connectors ▸ Custom**.
2. Type a label, for example `Logical English`.
3. Type the address of the server: `https://le2.logicalcontracts.com/mcp`. Mike
   accepts only a public address that starts with `https://`, so a server on your
   own computer will not do unless you open a tunnel to it.
4. Click **Connect**. Mike shows the six tools of the server
   ([Tools](#tools)). Make sure that `get_example_details` and `query` are on.

A triage makes approximately twelve tool calls in two minutes, and each `query`
counts as three calls. That is more than the limit of a client without a key
([The limits](#the-limits)). Get a key from Logical Contracts
([Keys](#keys)). If you cannot give Mike a header for the key, put the key of an
event in the address: `https://le2.logicalcontracts.com/mcp?key=lc_...`.

**Use a rule set in a matter:**

1. Make a project in Mike, and add the documents of the matter.
2. In the chat of the project, select a model, and give the assistant
   instructions such as these:

   > Use the Logical English connector. First call `get_example_details` with
   > `example_name: "regulatory/eu_ai_act_triage"`, and read its templates and its
   > queries. Then read the documents of this project. Write each fact that they
   > state about the AI system as a sentence of one of the templates, word for
   > word, with a full stop, and add `, as stated in <the document>`. Write names
   > without *a*, *an* or *the*, and dates as year-month-day. Do not write a fact
   > that the documents do not state. Then call `query` once for each query of the
   > rule set, with `example_name` and all the facts in `facts`. Write a triage
   > card that copies the answers and the articles of the explanations word for
   > word. Add no article and no date of your own. List the facts first. If an
   > answer names a gap, ask me about it.

3. Read the card. The facts are at the top, each with its document. When a
   document changes, or when you answer a gap, run the instructions again: the
   rules stay the same, and only the facts change.

The server loads the rule set by its name, so Mike never sends the rules and cannot
change them. The rule set's program text is long, and `get_example_details` sends
only its templates and queries, which are enough for the model to write the facts.

To use another rule set, give its name instead of `regulatory/eu_ai_act_triage`;
`list_examples` with a `filter` finds the names ([Tools](#tools)). A rule set that
you wrote yourself works in the same way: the rules and the facts go together in one
`query` call, the rules in `program_text` and the facts in `facts`, within the
length limit for a call ([The limits](#the-limits)).

### Harvey and Legora (untested)

**Warning: nobody has tested the steps in this section.** They come from the public
documentation of Harvey and Legora (November 2026), and either product may have
changed since or may look different from this description.

[Harvey](https://www.harvey.ai) and [Legora](https://legora.com) are commercial
legal assistants, each able to use the tools of an MCP server that a customer adds,
so the division of work is the same as with Mike OSS: the language model writes the
facts, and the Logical English rule set decides and explains.

**Authentication.** Harvey uses OAuth when a server asks for authentication. The
Logical English server does not use OAuth, so add it with no authentication. To get more calls than a client without a key
([The limits](#the-limits)), put the key of an event in the address:
`https://le2.logicalcontracts.com/mcp?key=lc_...` ([Keys](#keys)). Make sure that
the form keeps the part of the address after `?`.

**Connect Harvey to Logical English:**

1. Ask an administrator of your Harvey workspace to let users add custom MCP
   servers. Harvey calls this feature "Bring Your Own MCP Server".
2. Add a custom connector. Type a name, for example `Logical English`, and the
   address of the server. Harvey accepts only an address that starts with
   `https://`.
3. Select no authentication. If the form does not let you do this, stop: this
   server cannot connect to Harvey yet.
4. In Harvey Assistant, turn on the connector under **Sources**. Make sure that
   Harvey shows the six tools of the server ([Tools](#tools)).

**Connect Legora to Logical English:**

1. Ask your Legora representative to connect a custom MCP server to your
   organisation. Give the address of the server, and say that the server needs no
   authentication.
2. In the Legora Assistant, make sure that Legora shows the six tools of the
   server ([Tools](#tools)).

Legora also has an MCP server of its own, at `https://mcp.legora.com/mcp`, through
which other clients can ask Legora a question; it is unrelated to these steps.

**Use a rule set in a matter.** Use the same instructions as for Mike OSS
([Mike OSS](#mike-oss-rule-sets-that-decide-legal-questions)), after a short test: ask the assistant to call `query` with
`example_name: "regulatory/eu261_integration"`, `scenario_name: "new_claim"` and
`query: "claim"`, and to show the explanation. If the answer and its explanation
are correct, give the instructions of the triage.

Check these unknowns in the first test:

- the maximum length of a tool result,
- whether the review tables and the saved workflows of the product can use the
  tools, or only the chat of the assistant,
- whether the product asks a person before each tool call.

All six tools only read; none of them changes data.

## Tools

`tools/list` gives six tools, and `tools/call` runs one of them. The server sends a
tool's result as one content item of type `text`, holding the tool's JSON reply as a
string. When that reply contains an `error` field, the server sends the error message
instead and marks the result `isError: true`.

| Tool | Arguments | Reply |
|---|---|---|
| `list_examples` | `filter` | `{examples: [{name, summary}]}` |
| `get_example_details` | `example_name` (required), `include_program_text` | the program's metadata, and its text when the text is short |
| `query` | `query` (required), `example_name`, `program_text` or `program_file`, `scenario_name`, `facts` | `{results: [{answer, explanation, case?}], notes?}` |
| `verify` | `program_text` or `program_file` | `{issues, test_results, summary}` |
| `search_documentation` | `query` (required): a few keywords | `{sections}`: the sections found, each with its link |
| `read_facts` | `program_text` or `program_file`, `facts` | `{noted_templates}`, and with `facts` also `{lines, derived, noted, unused, notes, questions, alternatives}` |

**`list_examples`** lists the programs of `examples/moreExamples/`, of the extra
folders (`regulatory/…`, `migration/…`, …) and of the folders of the other languages
(`pt/…`), each with a one-line summary. It leaves out the folders that only licence
holders can open, unless the client sends a licence holder's key ([Keys](#keys)). The
server loads each program once to write its summary, and keeps the summary for later
lists.

The full list is long (more than 150,000 characters), and an assistant can refuse a
reply of that size. Give `filter`, one or more words, to get only the examples whose
name or summary contains every word, for example `filter: "nationality"`.

The server spends at most 20 seconds on the full list; after that, the comment at
the top of each program without a summary stands in for it.

**`get_example_details`** loads the named example (names are written as
[web-api.md](web-api.md#example-names-and-access) explains) and replies with what the
server knows about that program: `kb`, `templates`,
`template_defs`, `queries` (`{name, template, le}`), `scenarios` and `examples`
(`{name}`), `included_resources`, `views`, and the lists of images.

These are the fields that
[the web API's `load` operation](web-api.md#load--load-a-program-into-a-new-session)
returns, without the session and with `program_text`, the program's own text. An
example in a folder for licence holders gives
`{error: "Example '…' requires login"}`, unless the client sends a licence holder's
key ([Keys](#keys)).

The reply contains `program_text` only when the text has 30,000 characters or fewer,
because many assistants refuse a longer reply and would then lose the templates too.
In its place the reply has `program_text_omitted` (the number of characters) and a
`note`; the templates and queries are enough to query the program. To get the text of
a long program, give `include_program_text: true`.

A name without its folder, such as `bna`, gives an error that names the full
name: *Example 'bna' not found; did you mean 'regulatory/bna'?*

**`query`** works in four steps:

1. It loads a program into a session that lasts for this one call: the example that
   `example_name` names, or the text in `program_text`.
2. It sets the scenario `scenario_name`, if the call gives one.
3. It adds the sentences of `facts`: LE sentences ending with a full stop, on one
   line or on separate lines, each read against the program's templates. A heading
   line, such as `the knowledge base includes:`, is ignored.
4. It runs `query`, which is the name of a query in the program or a question
   written in LE that matches the program's templates. A question can be two
   sentences joined by *and*, for example
   `the question is asked on 1990-01-01 and which person is a british citizen on 1990-01-01`.

An example for licence holders only gives `error`, as above. An unknown name gives
`{error: "Example '…' not found; …"}`; when the name is an example's folder, the
message gives the example's full name, which for an example in its own folder is the
folder and the program, for example `migration/blawx/rps/rps`.

Each answer comes back as `{answer, explanation}`, the explanation made of the nodes
that [web-api.md](web-api.md#explanation-tree-nodes) describes. When the query has no
answer, the reply is `{results: [], explanation}`, explaining the failure, or, if
there is no such explanation, `{results: [], error: "No answer and no explanation found"}`.
When the server cannot read the facts or the query against the templates, the tool
replies `error`.

A fact in `facts` that contains a variable (a phrase starting with *a* or *an*, as in
`claim 1 is for a quad cane`) adds a sentence to `notes`. Such a fact is about every
thing of its kind, which a caller seldom means, and the answer that follows would not
show why it is wrong.

A date written in words in `facts` or `query`, such as `3 March 1986` or
`the 1st of January 1990`, also adds a sentence to `notes`, because Logical English
reads a date only as year-month-day (`1986-03-03`): a date in words is a name, and no
rule can compare it with a date.

A case search is a query `which cases make it the case that …` or
`is there a case in which …` ([the language reference](../reference/language.md)
§17.11). **`query`** of a case search, by name or as text, gives one result for each
case, each with `case`: `{index, count, conditions, coveredBy, scenario, notes}`.
`coveredBy` lists the program's scenarios that meet the case; `scenario` is the text
of a scenario that meets it, ready to add to the program. An answer saying that no
case exists contains `case: {none: true, complete}`, where `complete` says whether the
search covered all the cases.

**`search_documentation`** looks for the keywords in this documentation and replies
with the sections that contain them, each with its link on the server.

**`verify`** loads `program_text` and replies with two lists and a summary:

- `issues` contains the problems and the possible problems that the verifier found
  in the program. Each issue is `{severity, type, message, fix, start, end}`.
  [The warnings guide](../guide/warnings.md) explains the issues.
- `test_results` contains the results of the tests written inside the program
  (`expects answers` and `expects changes`), each
  `{status: "pass"|"fail"|"error", query, scenario}`; a failing test adds `expected`,
  `actual` and the unknowns, and a test that stops with an error adds `message`.
- `summary` gives the numbers to look at first: `lines`, `scenarios`, `queries`,
  `tests`, `tests_passed`, `tests_failed`, and `note`, the same numbers in one
  sentence. `queries_without_answers` names each query that gives no answer in any
  scenario. Compare `lines` with your file: a model that retypes the program for
  `verify` may be checking a copy that differs from the file.

`verify` also runs each query in each scenario, for 10 seconds at most. When one
amount of money gets two different values for the same thing (for example, a
household with both 0 and 75 as its dependent care deduction), `issues` contains a
`several_amounts` warning. Usually two rules both apply, because a condition is
missing or a template word is mistyped. The check looks only at arguments whose type
is a word for money, such as `amount`, `price`, `fee`, `income` or `tax`. It ignores
a template that one of the program's aggregates reads (for example
`the max of each amount A such that ...`), where several amounts are expected, and a
query in a scenario where a test of that query passes, since the test states the
answers you expect.

**`read_facts`** is for a program that names a facts background (the language
reference, §14.5). Without `facts`, it gives the background's noted templates, in
which a model writes what a text says. With `facts` (the facts the model noted, one
per line, each with `confer "<passage>"`), it runs the background programs and gives
`lines`: the program's facts that follow, each with the background program, rule and
passage it comes from. Put these lines in a scenario. The model must not infer those
facts itself: the background's rules do that.

**A program in a file.** A server running locally over stdio can read the program
from a file: give `program_file`, the file's path, instead of `program_text`, and
`verify` and `query` use the file as it is on disk rather than a copy of its text.
The hosted server does not read files, and replies with an error.

A server started with the flag `mcp:mcp_only_query_verify` lists only three of the
six tools: `query`, `verify` and `search_documentation`.

### The tools of the Contract Assistant

A server with the Contract Assistant installed offers nine more tools, listed only
when the client's sign-in has the **LE Contract Assistant** licence (the capability
`contract_assistant`; [signing in](../guide/accounts.md)). Each tool is one stage of
the [Contract Assistant](../guide/assistants.md#the-contract-assistant): it takes
what it needs (the document, the vocabulary, the program) and returns its result,
which the client keeps and passes to the next tool. An assistant such as Claude Code
can so run the stages one at a time, read each result, and choose the next step.

| Tool | Arguments | Reply |
|---|---|---|
| `ca_ingest` | `document`, `profile`, `hops` | the kind of document, the profile, the questions, the clauses that the assistant found, the index of the limits, the referenced documents |
| `ca_vocabulary` | `document`, `k`, `jury_models` | the vocabulary: the templates of the program |
| `ca_architecture` | `document`, `vocabulary`, `sketch_number` | a plan of the program |
| `ca_draft` | `document`, `vocabulary`, `sketch`, `cases` | a program, verified |
| `ca_check` | `program` | the errors, the warnings, the tests, and the feedback that a repair receives (no model call) |
| `ca_repair` | `document`, `vocabulary`, `program`, `feedback` | the program after one repair, verified |
| `ca_probe_cases` | `document`, `count`, `jury_models` | test cases that two or three models wrote from the document and checked |
| `ca_ledger` | `document`, `program`, `profile` | the ledger of the program, clause by clause, and its coverage figure (no model call) |
| `ca_populate` | `document`, `schema`, `k` | the elements of the schema, with their values as facts that cite the document |

A tool that calls a model can run for some minutes, more than the 60-second limit for
a call ([The limits](#the-limits)), so use these tools on a local server or on a
server with a higher limit.

## Resources

| URI | Content |
|---|---|
| `le://docs/syntax` | `text/markdown`: the Logical English language reference, [docs/user/reference/language.md](../reference/language.md) |

## Prompts

| Prompt | Arguments | What it sets up |
|---|---|---|
| `use_logical_english` | `example_name` | work with one program: read its details, rewrite the user's facts and question to match its templates, call `query`, explain the result |
| `massage_query` | `user_question`, `templates` | rewrite a question as one LE query that matches the templates |
| `massage_facts` | `user_facts`, `templates` | rewrite facts as LE facts that match the templates, one per line |

## REST endpoints

Four of the tools are also available without JSON-RPC, each at its own endpoint.
Send the tool's arguments as a JSON object in the request body, and the server
answers with the tool's JSON reply. When the tool itself fails, that reply contains
an `error` field, and the status is still `200`.

| Endpoint | Tool |
|---|---|
| `GET /list_examples` | `list_examples` |
| `POST /example_details` | `get_example_details` |
| `POST /query` | `query` |
| `POST /verify` | `verify` |

```bash
curl -s -X POST http://localhost:3050/query -H 'Content-Type: application/json' \
  -d '{"example_name":"citizenship","scenario_name":"alice","query":"one"}'
```

These four endpoints need no token, and have the same limits as the MCP tools
([Limits and keys](#limits-and-keys)).

## Limits and keys

The public server, `le2.logicalcontracts.com`, answers every client. Because it is a
small server that the editor uses too, it limits each client's calls so that each
gets a fair share. A server that you start on your own computer does not limit calls
from that computer.

### The limits

| Client | Calls in a minute | Calls in a day | Longest text in a call |
|---|---|---|---|
| A client without a key | 10 | 200 | 20,000 characters |
| A client with the key of a person | 30 | 2,000 | 200,000 characters |
| A client with the key of an event (for example, a lecture) | 60, for each session | the total of the event | 200,000 characters |
| A client with the key of a licence holder | 300 | 50,000 | 1,000,000 characters |

- `query` and `verify` count as three calls. The other tools count as one call.
- A *session* starts when a client sends `initialize`; the reply gives the session
  identifier in the header `Mcp-Session-Id`, and the client sends it back with each
  call. Without a key, the limit applies to each session, and all the sessions from
  one IP address together get ten times that limit, because many students in a
  classroom share one address, each with a session.
- A text in a call is the value of `program_text`, `facts` or `query`.
- A tool call can run for a maximum of 60 seconds.
- At most four tool calls run at the same time, and a call waits at most five
  seconds for its turn.
- `query` gives a remote client at most 50 answers, with a note that says how many
  there are.
- The assistants of the editors use the same budget when they use a key of the
  server: a request to an assistant counts as 10 calls, a sentence in Write it in
  English as 3, a contract read by the Contract Assistant as 50. A request with the
  user's own key for the model does not count
  ([the assistants guide](../guide/assistants.md#the-limit-of-the-servers-keys)).

### When the server refuses a call

- **Over MCP**, the reply to the tool call is a normal result, marked
  `isError: true`. Its text says which limit the call reached, how many seconds
  to wait, and how to get a key, which an assistant can read and pass on to you.
- **At the four REST endpoints**, the status of the reply is `429` (too many calls)
  or `413` (a text that is too long). The header `Retry-After` gives the number of
  seconds to wait, when waiting helps. The status `503` means that the server is
  busy; `504` means that the call ran for too long.

### Keys

A key gives more calls; to get one, write to Logical Contracts. There are three
types of key:

- **The key of a person** is valid for one year. If the person has a licence, the
  key gives the licence holder's limits.
- **The key of an event** is for a lecture or a workshop. It is valid only on the
  days of the event, and gives all the participants together a total number of
  calls.
- **The key of a licence holder** also opens what the licence pays for, for
  example the private example programs. Without a key, an MCP client never has a
  licence.

To use a key, send it in the header `Authorization`:

```bash
claude mcp add --transport http logical-english https://le2.logicalcontracts.com/mcp \
    --header "Authorization: Bearer lc_..."
```

A client that cannot send a header can put the key in the address:
`https://le2.logicalcontracts.com/mcp?key=...`. Do this only with the key of an
event: an address stays in logs and in the history of a browser.

Keep your key secret. A key starts with `lc_`, so you can find one in a file. If a
key becomes public by mistake, tell us, and we withdraw it.

### The settings of a server

These environment variables change the limits of a server that you run yourself:

| Variable | What it changes | Default |
|---|---|---|
| `LE_MCP_THROTTLE` | `off` turns off all the limits | on |
| `LE_MCP_THROTTLE_LOCAL` | `true` also limits the calls from the same computer | false |
| `LE_MCP_RATE`, `LE_MCP_BURST`, `LE_MCP_DAILY` | the calls in a minute, the largest burst, and the calls in a day, for a client without a key | 10, 10, 200 |
| `LE_MCP_CONCURRENT` | the tool calls that can run at the same time | 4 |
| `LE_MCP_TIME_LIMIT` | the seconds that a tool call can run | 60 |
| `LE_MCP_EVENT_KEYS` | simple event keys, without the accounts of the hosted sites: `name:budget:from:until`, separated by commas; the client sends the name as its key | none |
| `LE_MCP_STATE_DIR` | a folder where the server keeps the totals of the event keys when it starts again | none |
| `LE_MCP_CONTACT` | an email address that a refused client can write to for a key | none |

The keys of the hosted sites come from Logical Contracts' accounts service. A server
without that service knows each client only by its address and by
`LE_MCP_EVENT_KEYS`.

## Protocol details

- The server answers `initialize` with the protocol version `2024-11-05`, its three
  capabilities (`tools`, `prompts` and `resources`), and its name,
  `Logical English MCP Server`.
- The server accepts notifications (messages without an `id`). Over HTTP, it still
  replies `{"result": "ok"}` to a notification.
- An unknown method gets the JSON-RPC error `-32601` (HTTP status `404`); a message
  with no `method` gets `-32600` (status `400`); a tool that stops with an error
  gets `-32603`.
- A large language model sometimes appends stray characters to a tool name, as in
  `query<|channel|>…`; the server cuts such a name at the first `<`.
