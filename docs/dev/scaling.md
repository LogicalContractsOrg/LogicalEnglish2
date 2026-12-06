# Serving more people: bigger machines, more machines, and the budget of the server's keys

This document is for the person who runs the two public servers on fly.io:
Logical English 2 (LE2, the fly.io application `logicalenglish2`) and Logic
Production Systems 2 (LPS2, the application `lps2`). It says how to give them
more capacity for a larger number of visitors, and what changes when they do.
LPS2 has the same instructions for its own server in its repository, in
`docs/dev/deploy.md`, section "More than one machine".

A *machine* is one fly.io virtual computer that runs one copy of the server.
A *session* is what the server keeps in its memory for one visitor's editor:
the program it loaded, the answers it computed, an assistant's work in
progress.

## 1. First, make the machine bigger

A bigger machine is the simplest way to serve more people. Nothing about the
server changes: every session stays on the one machine.

```sh
./eventScale.sh up event-keys.env      # bigger machines, no stop when idle
./eventScale.sh down normal-keys.env   # back to the sizes of fly.toml
./eventScale.sh status
```

`eventScale.sh` (at the root of LE2) changes both applications. Its first
lines say what it does in detail. Changing the size restarts the machine, and
a restart loses every session: run it well before an event, not during one.
A later `fly deploy` puts back the sizes of `fly.toml`.

To choose another size, change the `APPS` table at the top of the script.
fly.io sizes go from `shared-cpu-1x` up to `performance-16x`. A bigger size
helps in two ways: more processors answer more requests at the same time, and
more memory keeps more sessions. LE2 answers with 24 request workers (threads
that each answer one request), set in `classic_web_api.pl`. LPS2 answers with
16 (`LPS_HTTP_WORKERS`).

## 2. Then, add machines

When the biggest machine is not enough, or when the server should keep
answering while one machine restarts, run several machines.

### 2.1 How a request finds its session

fly.io's proxy (the program that receives every request and passes it to a
machine) does not send all the requests of one visitor to the same machine.
Both servers solve this in the same way:

- The identifier of each session, assistant job and LPS2 world ends with the
  identifier of the machine that made it, for example `s3__m148e21ea7d4e89`
  (LE2) or `s3-m148e21ea7d4e89` (LPS2).
- When a request names a session of another machine, the server answers with
  the header `fly-replay: prefer_instance=<machine>`. The proxy then sends the
  same request again, to that machine. The browser sees only the answer of
  the right machine.

The code: LE2 `le_machine.pl` (test: `testing/test_machine.pl`), LPS2
`src/edges/lps_ids.pl` (test: `tools/machine_test.pl`). Nothing needs to be
configured: fly.io gives each machine its identifier in the variable
`FLY_MACHINE_ID`. Off fly.io nothing changes.

### 2.2 Steps

1. Add machines in the region of the application (`lhr`):

   ```sh
   fly scale count 3 -a logicalenglish2
   fly scale count 2 -a lps2
   fly status -a logicalenglish2      # check the number of machines
   ```

2. Decide what happens when there are few visitors. With
   `auto_stop_machines = 'stop'` (in `fly.toml`), fly.io stops the machines
   that it does not need, and every session on a stopped machine is lost. To
   keep some machines running, set `min_machines_running` in the
   `[http_service]` section of `fly.toml`. `eventScale.sh up` turns off
   auto-stop on every machine of the application.

3. Deploy as before (`./buildPush.sh`). LPS2's `buildPush.sh` deploys with
   `--ha=false`: fly.io then keeps the number of machines that
   `fly scale count` set. LE2's deploys keep it too.

4. If the budget of the server's keys must outlive a restart, give each
   machine a volume ([section 3.3](#33-keeping-the-count-on-a-volume)).

### 2.3 What to know (caveats)

- **More machines do not make the servers more reliable for one visitor.** A
  machine that stops or crashes loses the sessions in its memory. Its
  visitors see "Session expired" (LE2) or "this run is gone" (LPS2), and the
  editor loads the program again. Several machines give more capacity, not
  continuity.
- **Each request that goes back costs a second trip through the proxy.** On
  average, with two machines, half the requests of a session arrive first at
  the wrong machine. An LPS2 animation asks for news several times each
  second, and each of those requests can go back. The visitor does not see
  the trip, but each one adds a few milliseconds.
- **A request with a body over 1 MB is not sent back.** fly.io does not
  replay it. The machine that receives it answers "Session expired", and the
  editor loads the program again. This happens only to very large programs.
- **The limits of each visitor are counted on each machine.** The request
  limits of the MCP tools and of the assistants (`le_throttle.pl`, used by
  both servers) are kept in the memory of each machine. With N machines, a
  visitor whose requests reach every machine can make up to N times the
  number of requests. The same is true of the totals of the event keys
  (`LE_MCP_EVENT_KEYS`).
- **The budget of the server's keys is counted on each machine.** With N
  machines, the two servers together can spend up to N times
  `LE_SERVER_LLM_BUDGET_USD` each ([section 3](#3-the-budget-of-the-servers-keys)).
  Divide the budget by the number of machines if the total must stay the
  same.
- **An LE Assistant conversation can lose its earlier turns.** The Deep LE
  Assistant keeps a conversation in a folder of the machine that started it
  (`/tmp/le_assistant/`). The identifier of a conversation does not name its
  machine. So a later question of the same conversation can arrive at
  another machine, which then starts a new conversation. Each answer itself
  is not affected.
- **Some things are downloaded again on each machine.** WordNet, the published
  ontology (`le_ontology.pl`), is downloaded the first time each machine
  needs it.
- **Sign-in works on every machine.** The accounts and licences are in the
  image, and the sign-in cookie is signed with `LC_AUTH_SECRET`, which is the
  same on every machine.

## 3. The budget of the server's keys

The server's keys are the language-model keys that the servers use when a
visitor has not entered a key of their own. A language model is the
artificial-intelligence service that the assistants call, such as Anthropic's
Claude. Each call with the server's keys costs money.

### 3.1 The two keys files

Two files at the root of LE2 hold the keys. Both are ignored by git, and
neither may be committed.

| File | When | Contents |
|---|---|---|
| `normal-keys.env` | every day outside events | the Anthropic key, only the model `claude-haiku-5-5`, a budget of 10 US dollars |
| `event-keys.env` | during an event | the Anthropic key, only the model `claude-haiku-5-5`, a budget of 50 US dollars |

Each line is `NAME=VALUE`:

```
ANTHROPIC_API_KEY=sk-ant-...
LE_SERVER_LLM_MODELS=claude-haiku-5-5
LE_SERVER_LLM_BUDGET_USD=50
```

- `LE_SERVER_LLM_MODELS` lists the models that the server's keys may serve,
  separated by commas. A visitor who chooses another model must enter a key
  of their own.
- `LE_SERVER_LLM_BUDGET_USD` is the most, in US dollars, that **each** server
  may spend with the server's keys. Without it there is no limit.

`./eventScale.sh up event-keys.env` and `./eventScale.sh down normal-keys.env`
make the fly.io secrets of both applications the same as the file. The
script removes the language-model keys that the file does not name. A third
argument replaces the budget of the file:

```sh
./eventScale.sh up event-keys.env 30   # 30 US dollars instead of 50
```

### 3.2 How the servers count

Each server adds up the approximate cost of every call made with the
server's keys: the tokens (pieces of words) that the provider reports,
multiplied by the price of the model. When the total reaches the budget, the
server refuses every further request that would use the server's keys. The
visitor reads that the server has used all its money for now, and that a key
of their own lets them continue. Visitors never see the amounts. The server's
log has them:

```sh
fly logs -a logicalenglish2 | grep "LLM budget"
fly logs -a lps2 | grep "LLM budget"
```

The count is approximate:

- Calls that are already running when the total reaches the budget still
  finish, so the total can go a little past the budget.
- The Deep LE Assistant runs in a separate program that does not report its
  tokens. Each of its requests is counted as an estimate: 300,000 input
  tokens and 15,000 output tokens at the price of the model
  (`LE_DEEP_ASSISTANT_TOKENS` changes the first figure).
- The count starts again from zero at each `eventScale.sh up` and `down`
  (the script sets `LE_SERVER_LLM_BUDGET_SINCE` to the present time).
- Without a volume, the count also starts again from zero when a machine
  restarts: a deploy, a crash, or auto-stop when the machine is idle. Outside
  events, auto-stop is on, so the budget of `normal-keys.env` then limits
  each period between two restarts, not a whole day or month. Section 3.3
  removes this limit.

The code: LE2 `llm/llm_budget.pl`, LPS2 `src/edges/lps_llm_budget.pl` (a copy
kept the same by hand). Tests: LE2 `testing/test_llm_budget.pl`, LPS2
`tools/llm_budget_test.pl`.

### 3.3 Keeping the count on a volume

A fly.io volume is a disk that keeps its contents when a machine restarts.
Each volume belongs to one machine. To keep the count:

1. Create one volume for each machine of the application (here, two
   machines):

   ```sh
   fly volumes create state --size 1 --region lhr --count 2 -a logicalenglish2
   ```

2. Mount it in `fly.toml`:

   ```toml
   [mounts]
     source = "state"
     destination = "/data"
   ```

3. Tell the server to keep its state there:

   ```sh
   fly secrets set LE_MCP_STATE_DIR=/data -a logicalenglish2
   ```

   The budget count is then kept in `/data/llm_budget.txt`. The totals of the
   event keys of `le_throttle.pl` are kept in the same folder.
   `LE_SERVER_LLM_BUDGET_FILE` names another file, if one is wanted.

4. Do the same for `lps2`.

Caveats: a machine with a volume always starts on the same fly.io host, so it
cannot start when that host is not available. A new machine
(`fly scale count`) needs a new volume.
