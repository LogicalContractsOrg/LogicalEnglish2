# Adapters: keep the callers of another system

*Kind: integration guide · Audience: developers who connect applications to the Logical English server · Status: current (checked 2026-12-08)*

An organisation that moves its rules from another system to Logical English
(LE) also has **callers**: applications that send cases to that system and
read the answers, such as a claims system or a benefits portal. An
**adapter** is a part of the LE server that answers those callers at the
addresses they already use, in the formats they already read. After the move,
a caller changes one setting, the address of the server, and keeps its code.

The rules that answer are the *twin*, the LE program that a translator wrote
from the rules of the other system (see [the ideas you will
meet](index.md#the-ideas-you-will-meet)). For each case, the adapter writes
each value as a sentence of the twin, asks the twin for each outcome that the
caller wants, and sends the answers back in the caller's format, with the
reasons for an answer when the caller asks for them.

## Contents

- [The adapters](#the-adapters)
- [One exchange, from request to reply](#one-exchange-from-request-to-reply)
- [The mapping file](#the-mapping-file)
- [How the adapter answers a case](#how-the-adapter-answers-a-case)
- [Ask a twin from your own program](#ask-a-twin-from-your-own-program)
- [Sign-in](#sign-in)
- [Limits](#limits)
- [How the adapters were checked](#how-the-adapters-were-checked)
- [See also](#see-also)

## The adapters

There are two adapters, which between them answer the callers of five
products:

| The callers of | Use | The adapter answers |
|---|---|---|
| Oracle Intelligent Advisor (OIA) | the twins of OIA projects | decision services, Batch Assess, SOAP Assess, and the Hub's sign-in ([OIA](oia.md#the-oia-adapter)) |
| Kogito and Apache KIE (DMN decision services) | the twins of DMN models | `POST /kogito/<model>` and `/dmnresult` ([DMN](dmn.md#the-dmn-adapter)) |
| KIE Server (Red Hat Decision Manager, IBM BAMOE) | the twins of DMN models | KIE Server's DMN evaluation, in JSON ([DMN](dmn.md#the-dmn-adapter)) |
| Camunda 7 | the twins of DMN models | `POST /engine-rest/decision-definition/key/<key>/evaluate` ([DMN](dmn.md#the-dmn-adapter)) |
| Camunda 8 | the twins of DMN models | `POST /v2/decision-definitions/evaluation`, which Camunda's own client libraries call ([DMN](dmn.md#the-dmn-adapter)) |

Both are open source, as the translators are: the OIA adapter is
`migration/oia/oia_adapter.pl` and the DMN adapter
`migration/dmn/dmn_adapter.pl`. What they have in common, the **adapter kit**
(`le_adapter.pl`), is part of the open engine: it reads the mapping files,
loads the twins and answers the cases, and each adapter adds the addresses
and formats of its system. The adapters contain no code or files of Oracle,
Red Hat, IBM or Camunda, and are not products of those companies.

## One exchange, from request to reply

Kogito's example `dmn-quarkus-example` serves the DMN model *Traffic
Violation*, and its README sends this request to the Kogito service:

```sh
curl -X POST -H 'Accept: application/json' -H 'Content-Type: application/json' \
     -d '{"Driver":{"Points":2},"Violation":{"Type":"speed","Actual Speed":120,"Speed Limit":100}}' \
     http://localhost:8080/Traffic%20Violation
```

The twin of that model is published in
`examples/migration/dmn/clients/traffic_violation/`. To send the same request
to the LE server, only the address changes: a Kogito application serves its
models at its root, and the LE server serves them under `/kogito`. Here the
server runs on your own computer, at port 3050, started from the root of LE2
with the sign-in switched off (see [Sign-in](#sign-in)):

```sh
ADAPTERS_OPEN=true swipl -g "use_module(classic_web_api), start_api_server(3050)" -g "thread_get_message(_)"
```

The request:

```sh
curl -X POST -H 'Accept: application/json' -H 'Content-Type: application/json' \
     -d '{"Driver":{"Points":2},"Violation":{"Type":"speed","Actual Speed":120,"Speed Limit":100}}' \
     http://localhost:3050/kogito/Traffic%20Violation
```

The adapter finds the deployment *Traffic Violation* and writes the case as
four sentences of the twin:

```le
the points of the driver is 2.
the actual speed of the violation is 120.
the speed limit of the violation is 100.
the type of the violation is "speed".
```

It then asks the twin for the model's two decisions, *Fine* and *Should the
driver be suspended?*, and replies as Kogito does, with the inputs and every
decision in one context:

```json
{"Driver": {"Points":2},"Fine": {"Amount":500,"Points":3},"Should the driver be suspended?":"No","Violation": {"Actual Speed":120,"Speed Limit":100,"Type":"speed"}}
```

Drools 10.2.0 gives the same two decisions for this case on the original
model. The rules of the twin that gave the fine and the answer are these:

<!-- from: examples/migration/dmn/clients/traffic_violation/traffic_violation.le lines 39-43 -->
```le
rule fine_2 with provenance the model at decision Fine rule 1:
the points of the fine is 3 if
    the type of the violation is "speed"
    and the actual speed of the violation - the speed limit of the violation >= 10
    and the actual speed of the violation - the speed limit of the violation < 30.
```

<!-- from: examples/migration/dmn/clients/traffic_violation/traffic_violation.le lines 71-83 -->
```le
rule should_the_driver_be_suspended_1 with provenance the model at decision Should the driver be suspended?:
the total points of the should the driver be suspended is a value V if
    V = the points of the driver + the points of the fine.

rule should_the_driver_be_suspended_2 with provenance the model at decision Should the driver be suspended?:
the should the driver be suspended is "Yes" if
    the total points of the should the driver be suspended >= 20.

rule should_the_driver_be_suspended_3 with provenance the model at decision Should the driver be suspended?:
the should the driver be suspended is "No" if
    it is not the case that
        the total points of the should the driver be suspended is a value V
        and V >= 20.
```

The same request sent to `/kogito/Traffic%20Violation/dmnresult?explain=true`
gets Kogito's `dmnresult` form, with `decisionResults` for each decision, and
one more field, `explanations`, that no Kogito client reads. It holds the
reasons for each decision whose value is a single value, as a tree of
sentences, each with the sentences it rests on and whether it was proved. The
tree for *Should the driver be suspended?*, written as an outline:

```
the should the driver be suspended is No
    it is not the case that the total points of the should the driver be suspended is a value and a number is greater than or equal to 20
        the total points of the should the driver be suspended is a value and a number is greater than or equal to 20   (not proved)
            the total points of the should the driver be suspended is 5
                the points of the fine is 3 and the points of the driver is 2 and 5 = 2+3
                    the points of the fine is 3
                        the speed limit of the violation is 100 and the actual speed of the violation is 120 and 120-100 is greater than or equal to 10
                            the speed limit of the violation is 100
                            the actual speed of the violation is 120
                        the speed limit of the violation is a number and the actual speed of the violation is a number and _ - _ is greater than or equal to 30   (not proved)
                            the speed limit of the violation is 100
                            the actual speed of the violation is 120
                            120-100 is greater than or equal to 30   (not proved)
                        the type of the violation is parking   (not proved)
                        the type of the violation is driving under the influence   (not proved)
                    the points of the driver is 2
                    5 = 2+3
            5 is greater than or equal to 20   (not proved)
```

The lines marked *not proved* are the alternatives that the twin tried and
that failed: the other rows of the *Fine* table, and the test for 20 points.

## The mapping file

A twin uses its own sentences: `the points of the driver is 2`. A caller uses
the names of the other system: `{"Driver": {"Points": 2}}`. The **mapping
file** connects the two. The translator writes it next to the twin as
`<twin>.adapter_map.json` (the OIA translator writes `<twin>.oia_map.json`,
in the same format).

The file holds the names of the **deployment** (the names that a caller may
use for the twin in an address) and one **attribute** for each name that a
caller uses. These are three entries of the mapping file of Traffic
Violation, shortened: the file has more keys at the top (among them `dmn`,
the model's own identifiers, which the DMN adapter's replies use), more keys
in each entry (`entity`, `text`, and for the decision `key`, `display` and
`opposite`), and four more components for *Driver*:

```json
{"title": "Traffic Violation", "project": "Traffic Violation",
 "deployments": ["Traffic Violation", "traffic_violation"],
 "attributes": [
   {"name": "Driver", "key": "Driver", "kind": "structure", "type": "structure",
    "role": "input", "derived": false, "goal": false, "output": false,
    "components": [
      {"name": "Points", "key": "Points", "kind": "value", "type": "number",
       "template": "the points of the driver is *a number*",
       "display": "the points of the driver is *a number*", "opposite": null}]},
   {"name": "Should the driver be suspended?", "kind": "value", "type": "string",
    "role": "decision", "derived": true, "goal": true, "output": "contract",
    "template": "the should the driver be suspended is *a text*", "aliases": []}]}
```

Each attribute has a **kind**, which says how a value becomes sentences:

| Kind | A value from the caller | The sentences of the twin |
|---|---|---|
| `value` | one value: `120` | the template, with the value in its place: `the actual speed of the violation is 120` |
| `boolean` | `true` or `false` | the sentence (`display`) when true; its negative form (`opposite`) when false, or nothing if it has none |
| `structure` | an object: `{"Points": 2}` | the sentences of its components |
| `list` | a list: `["Golf", "Hockey"]` | one sentence for each item, and one more sentence (`listed`) that says that the list was given, so that an empty list is not the same as no list: `the interests are listed` |
| `records` | a list of objects | one sentence for each object, with a place for each component |
| `evalue`, `ebool` | (OIA only) a value, or a condition, of one instance of an entity | the template, with the instance in its first place |

The other fields of an attribute are `type` (number, string, boolean, date,
any); `derived`, true for a value that the twin's rules conclude; `goal`, true
for a conclusion that no other rule reads; `output`, which says whether a
caller gets the value back: `"contract"` for a field of the output contract
of an OIA decision service made in the Hub, and for a DMN decision; `true`
for any other conclusion of an OIA twin, such as `annual_fee` in the OIA
guide's example; `false` for an input; `aliases`,
other names that callers use for the same value; and, for a structure,
`null_when_empty`. A structure that the twin answers with no component is
`null`, unless `null_when_empty` is false, in which case it is an object
whose components are all `null`, as a DMN context is.

## How the adapter answers a case

For each case, the adapter follows these steps:

1. It finds the deployment by the name in the address, for example
   `Traffic Violation`. Letter case does not matter, and a space, a `-` and a
   `_` are the same.
2. It loads the twin, once, and again when the twin's file changes.
3. It writes each value of the case as a sentence of the twin, and LE's own
   parser reads the sentences.
4. It asks the twin for each outcome that the caller wants. The outcomes of
   one case share the answers already worked out, so a long series, such as a
   schedule of payments, is worked out once and not once per outcome.
5. It writes the answers in the caller's format. An outcome without an answer
   is `null`.
6. When the caller asks for the reasons for an outcome, it adds the twin's
   explanation of that outcome.

An address that names no deployment gets status 404 and a short JSON message,
`{"error":"not_found","message":"No model named Traffic Violations"}` from the
DMN adapter. A name in the case that the mapping file does not have is
ignored.

## Ask a twin from your own program

The kit is also an operation of the LE web API (the HTTP interface that the
editor itself uses), `adapterDecide`, which the server and the version of LE
that runs in the browser both have. It takes the case in the caller's names,
without a source system's format around it. Send it to `/leapi`:

```sh
curl -X POST -H 'Content-Type: application/json' http://localhost:3050/leapi -d '
{"token": "myToken123", "operation": "adapterDecide",
 "file": "migration/dmn/clients/traffic_violation/traffic_violation",
 "case": {"Driver": {"Points": 2},
          "Violation": {"Type": "speed", "Actual Speed": 120, "Speed Limit": 100}},
 "outcomes": ["Fine", "Should the driver be suspended?"],
 "reports": ["Should the driver be suspended?"]}'
```

- `token` is the fixed value that every call of the web API carries (see
  [the token](../api/web-api.md#the-token)).
- `file` is the twin, named as the editor names an example: its path under
  `examples/`, without `.le`.
- `map` is the mapping. Without it, the operation uses the mapping file next
  to the twin.
- `outcomes` is a list of names, or `"all"` (the default: every value that
  the twin's rules conclude), `"goals"` (the conclusions that no other rule
  reads), or `"contract"` (the attributes whose `output` is `"contract"`, or
  the goals when there are none).
- `reports` is the list of the outcomes whose reasons you want.

The reply is `{"outputs": {...}, "reports": {...}}`. For this case `outputs`
is `{"Fine": {"Amount": 500, "Points": 3}, "Should the driver be suspended?":
"No"}`, and `reports` holds the tree of the previous section.

## Sign-in

On a server with no accounts (a developer's computer, a demonstration), the
adapters ask for no sign-in. On a server with accounts, such as the hosted
service, each call must carry one of these:

- `Authorization: Bearer <token>`, with a token from the adapter's sign-in
  address (`/opa-hub/api/12.2.23/auth` for OIA, `/dmn-adapter/oauth/token`
  for DMN), to which the caller sends the identifier and the secret of an API
  client, as it did to the other system;
- `Authorization: Basic`, with the identifier and the secret of an API
  client, which is how the clients of KIE Server and Camunda 7 send them.

An API client belongs to an account. Every account can have one, with no
licence, and the limits on use of the server count against that account. The
administrator of the server creates the API clients.

## Limits

A twin reads a case as a closed world. An input that the case does not send
is false if it is a boolean, and has no value otherwise, and the adapter
replies with a final answer computed on that basis. It never replies
*unknown*, and nothing in the reply says that an input the rules read was
missing. For Oracle Intelligent Advisor this differs from the source: where
OIA leaves an outcome unknown, so that an interview or a portal knows what to
ask next, the adapter gives a value (see [the OIA
guide](oia.md#the-oia-adapter) for an example). A caller that sends partial
cases must therefore send every input that the rules read: they are the
attributes whose `derived` is false in the mapping file. A decision that the
twin cannot conclude at all is `null`, as an uncertain OIA value or a null
DMN decision would be.

The adapters do not check a value against its type. A text where the mapping
says number is not refused, and the answer that the twin then gives cannot be
trusted.

A decision whose value is a structure, such as *Fine*, gets no explanation:
ask for the reasons of its components' decisions, or of a single-valued
decision.

The adapters answer one case at a time, and keep nothing between calls. They
answer the calls that compute a decision, not the calls that change stored
data (processes, policies, deployments).

The adapters run in the server of the editor. A separate, smaller server for
production use, which would keep several versions of each twin, does not
exist yet.

## How the adapters were checked

On 27 October 2026 every expected result of the four published collections of
DMN twins was sent through the DMN adapter as a client sends it, and the JSON
reply was compared with it: 526 of the 530 results were equal. The four
others are one decision of a RONL model for which Camunda answers a structure
of nulls and the adapter answers `null`. Kogito's README request, KIE
Server's Java client, Camunda 8's Node.js client and Camunda 7's REST calls
also ran unchanged but for the address, and their 26 results were those of
Drools and Camunda on the original models. [DMN: how the translation was
checked](dmn.md#how-the-translation-was-checked) gives the detail. The OIA
adapter is tested on the private OIA twins: a decision service with its
contract, Oracle's published Simple Benefits case with a decision report, and
Loan Advisor's schedule of 361 payments. The exchange in [One exchange, from
request to reply](#one-exchange-from-request-to-reply) was run again on 8
December 2026.

## See also

- [Oracle Intelligent Advisor and Logical English](oia.md#the-oia-adapter)
- [DMN and Logical English](dmn.md#the-dmn-adapter)
- [Other systems: importing and exporting](index.md)
- [The web API](../api/web-api.md)
- For developers: the adapter kit and the mapping file, in
  [`docs/dev/migration.md`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/docs/dev/migration.md)
