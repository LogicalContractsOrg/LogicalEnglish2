# The assistants: language models in the editor

*Kind: guide · Audience: users · Status: current (2026-09-16)*

Three functions of Logical English 2 (LE2) use a large language model (LLM) to write
Logical English for you. An LLM is a program that learned from very large quantities
of text. Thus it can read and write usual language. These are the three functions:

- the **LE Assistant**: a chat panel in the editor. It reads, writes and examines the
  program that you have open.
- **Write it in English**: a function in the Scenario Editor and the Query Editor. It
  changes sentences into facts or a query that use the templates of your program. (A
  template is the pattern of a sentence, with slots for the values.)
- the **Contract Assistant**: a separate web page. It changes a contract (wording,
  schedule, cases) into a tested program. It can also write one scenario or one query
  for a program that you already have. It does this work as a background job.

In all three functions, the Logical English verifier examines the text of the model
before you receive the text. The verifier tells you about each problem that it
finds. The model never decides the answers. Your program decides them, when you run
it.

Two functions in the editor do not need a model:

- **Generate LE view** in the header of the LE Assistant. This function makes a draft
  of a view from the program itself (refer to
  [the editor guide](editor.md#generate-le-view-le-assistant)).
- The translators of the files of other systems
  ([importing and exporting](../integrations/index.md)).

## Contents

- [Setting up: models and API keys](#setting-up-models-and-api-keys)
  - [The limit of the server's keys](#the-limit-of-the-servers-keys)
- [The LE Assistant](#the-le-assistant)
  - [Light and Deep modes](#light-and-deep-modes)
- [Write it in English](#write-it-in-english)
- [The Contract Assistant](#the-contract-assistant)
  - [What to generate](#what-to-generate)
  - [Agreements under regulations](#agreements-under-regulations)
  - [A whole program](#a-whole-program)
  - [How the assistant writes the program](#how-the-assistant-writes-the-program)
  - [Other ways to use the Contract Assistant](#other-ways-to-use-the-contract-assistant)
  - [Running, leaving, coming back](#running-leaving-coming-back)
  - [Getting the results by email](#getting-the-results-by-email)
  - [The result](#the-result)

## Setting up: models and API keys

In the editor, select **Misc ▸ API Keys & Assistant Settings…**. The dialog has these
settings:

- **Assistant Model** gives the list of the models that this server knows. Each model
  has its provider (OpenAI, Anthropic, Google, Groq, Together).
- There is one **API key** field for each provider. (API means Application
  Programming Interface.) An API key is the pass phrase that lets the editor use the
  models of that provider. Sometimes the server already has a key for a provider.
  Then the field says so. You need your own key for a provider that has no key on
  the server. For a provider that has a key on the server, your own key is
  optional: if you enter it, the editor uses it instead of the key of the server,
  and the assistants have no limit ([The limit of the server's keys](#the-limit-of-the-servers-keys)).
- **Assistant Max Steps (1–50)**: the maximum number of turns that the Light mode of
  the LE Assistant can use for one request. If you do not change the number, the
  maximum is 10.

Your browser keeps the keys and the settings in its own store. The editor sends them
with each request that needs them. The LE Assistant and Write it in English use the
same model and the same keys. The Contract Assistant page reads the same stored keys.
Thus a key that you set in one place operates in the two places.

Sometimes you did not select a model, or the provider of the selected model has no
key. Then the LE Assistant answers with a warning that refers you to this dialog.
Write it in English then makes its **Generate** button unavailable.

### The limit of the server's keys

The server pays for the requests that use its own keys. Thus these requests have a
limit. The limit is the same as the limit of the tools for other assistants
([Logical English over MCP](../api/mcp.md#limits-and-keys)):

- Without a sign-in, each editor has 10 units in a minute and 200 units in a day. All
  the editors at one internet address have, together, ten times that limit. Many
  students in a classroom share one address.
- A request to the LE Assistant uses 10 units. A sentence in Write it in English
  uses 3 units. A contract that the Contract Assistant reads uses 50 units.
- If you sign in and hold a licence, the limit is larger: 300 units in a minute and
  50,000 units in a day.

When a request is over the limit, the assistant tells you how long to wait. **With
your own key for the provider of the model, there is no limit.** The editor sends
your key with your request, and the server does not count that request.

A server can also limit its keys to some models. For example, at a class, the
server can let all visitors use one OpenAI model with its key. Then the dialog
gives the models that the server's key serves, below the field of the provider.
When you select a different model without a key of your own, the assistant tells
you which models you can use. With your own key, you can use all the models of
that provider.

The administrator of a server sets this limit with the environment variable
`LE_SERVER_LLM_MODELS`. Its value is a list of models, separated by commas. An
item is a model (`gpt-6-luna` or `openai/gpt-6-luna`), or all the models of a
provider (`groq`). Without this variable, the keys of the server serve all the
models of their providers. On the hosted servers, the script `eventScale.sh` sets
the keys and this variable. It uses one set of keys during an event and a different
set on other days.

A server can also limit the money that it spends on its keys. When the server has
spent that money, the assistants stop using the server's keys. Then the assistant
tells you to enter your own key. **With your own key, you can continue.** The
administrator sets this limit, in US dollars, with the environment variable
`LE_SERVER_LLM_BUDGET_USD`. The server does not show the amount.

The dialog **Misc ▸ API Keys & Assistant Settings** shows the state of the server's
keys. A note at the top of the dialog tells you which models the server's keys
serve, or that you must enter your own key. In the list of models, each model shows
who pays for it: "the server's key", "your key", or "needs your key".

## The LE Assistant

The **LE Assistant** tab is in the bottom panel of the editor. It is a chat about the
program in the tab that you have open. Type a request and click **Send** (or push
Enter). Some examples of requests are:

- *Fix the errors in this program.*
- *Why does scenario alice give no answer to query one?*
- *Add a rule: a person is a citizen if a parent is a citizen.*
- *Draft a program for the following regulation: …*

While the assistant works, a line below the input box tells what it does at that
time. **Interrupt** stops the assistant. When the assistant is done, the panel shows
its explanation, with headings and lists. Sometimes the assistant changed the
program. Then the new version replaces the text in the editor, and the panel says
*I have updated the editor content with the changes.* The full replacement is one
edit. Thus **Undo** in the editor immediately gives back the previous text. A reply
can also have a folded *System Logs (stderr)* section. This section contains the
technical record of the run.

Each open tab has its own conversation. A reply comes back to the program that asked
for it. This is true also if you went to a different tab during the work.

You can also ask the assistant about Logical English or about the editor. Examples
are *How do I write a decision table?* and *What does "otherwise" do?* The assistant
searches this documentation for your question and gives a short answer. At the end,
it gives a maximum of three links to the sections that tell you more. A link opens in
a new browser tab. A request to change the program gets no links.

### Light and Deep modes

The **Light Mode** box in the header of the panel selects how the assistant works.
Your browser keeps your selection.

- **Light** is the default mode, and it runs on the server itself. The server gives
  the model the Logical English reference and a set of example programs. The model
  can do two things to the program that it edits:
  - **verify** the program: load the program and examine it.
  - **query** the program: run one query on one scenario.

  The model then does the work again. It repairs the problems that the verifier
  found, and examines the tests. It continues until it is done or until it has used
  all its permitted steps. Each request starts again from the program as it is in
  the editor. The editor does not send the earlier messages in the panel again.
- **Deep** runs a full coding assistant on the server, the program `opencode`. Deep
  mode works on a file, with the same two Logical English tools. It can also search
  through files, download web pages and run commands. Deep mode is slower to start.
  It is good for larger tasks, for example a draft of a program from a regulation
  that needs research first. Deep mode also keeps the full conversation of a tab from
  one request to the next. For Deep mode, the server must have `opencode` installed.

## Write it in English

In the **Scenario Editor** (Edit ▸ Edit Scenarios…), the last item of the **Add fact**
menu is **Write it in English**. In the **Query Editor** (Edit ▸ Edit Queries…), the
same item is the last item of **Add condition**. When you select the item, a dialog
opens. Do these steps:

1. Type one or more sentences. For facts, an example is *Alice is the mother of John,
   and John was born in the UK on 2021-10-09.* For a query, type a question.
2. Click **Generate** (or push Ctrl/Cmd+Enter). The dialog shows the model that it
   uses.

The model writes facts, or query conditions. It uses **only the templates that your
program already has**. The model selects the words and the tense. Sometimes your
sentence gives no value for a blank. Then the model keeps the words of the blank, for
example `a date`. The editor then compares the result with your program. The editor
counts only the problems that your program did not already have. If there are such
problems, the editor asks the model to correct them, for some rounds.

If there is no new problem, the editor immediately adds the result as usual rows. You
can edit these rows. If problems stay, the dialog shows the text and the list of
problems, with the errors first. Then you can click **Insert anyway**. Or you can
write your sentence in different words and click **Regenerate**. An *[error]* means
that the text does not do what it says. Thus it is usually better to write the
sentence in different words.

Sometimes your sentence needs a kind of statement that the program does not have.
Then add the template for that statement first, in the editor or with the LE
Assistant.

**From a document.** In the Scenario Editor, the dialog has a folded **From a
document** section. Give the name of the document there. You can also give the
address of its text: a web address, or a file next to the program. Then click
**Fetch text** to put the text into the box. Each fact that the model then writes
cites the passage that states it, as `confer "…"`. The scenario gives the name of the
document.

**With a facts background.** A program can name a facts background (the language
reference, §14.5). Then the model writes only what the text says, and the rules of the
background add the facts that follow. The dialog shows each added fact with the name of
the background program that gave it. Refer to
[the editor guide](editor.md#with-a-facts-background). The LE Assistant also knows the
facts background of the program: to add a scenario from a text, it notes the facts and
uses its action `read_facts`, which runs the same step.

## The Contract Assistant

The Contract Assistant is a separate web page, at
**`/web_extras/contract_assistant/index.html`** on the server. It is a part of the
**LE Contract Assistant** licence. You must sign in with an account that has
that licence ([signing in](accounts.md)). The Contract Assistant runs longer tasks on
the server. Each task stays within a budget that you set. One run can call the model
many times. A run can take some minutes or some hours. The cost depends on the models
and on the effort that you select.

The Contract Assistant needs a model and a key for the model (**3. Model**). A key
field appears for the provider of each model that you selected. When the server has
a key for that provider, the field is optional: with your own key, the job has no
limit ([The limit of the server's keys](#the-limit-of-the-servers-keys)). The **Judge model** does only two
things: it merges the vocabulary samples, and it writes the coverage ledger. Thus a
less expensive model is usually sufficient. **Branches also drafted by** gives the
name of a second model. Sometimes a run writes two or more competing drafts. Then the
main model and the second model write them in turn, and the same tests select the
best draft. For example, you can use a model from one company together with an
"open-weight" model. An open-weight model is a model with published weights. Then you
let the tests select. **Additional instructions** and the **Effort budget** (refer to
[A whole program](#a-whole-program)) apply in each mode.

### What to generate

- **A whole program**: a contract wording, with its schedule and its specific cases,
  becomes a full program (templates, rules, scenarios, queries). The program has a
  coverage ledger, clause by clause. Refer to [A whole program](#a-whole-program).
- **Agreements under regulations**: some agreements (contracts), the regulations
  that apply to all of them, and cases about the whole set. A case gives the facts,
  the questions and the expected answers. You receive a zip file with one program
  for each regulation, one program for each agreement, and one program for the
  cases. Refer to [Agreements under regulations](#agreements-under-regulations).
- **One scenario**: paste a Logical English program that you think is correct.
  Describe a situation in English. You receive one `scenario … is:` block for the
  situation. **Expected answers** selects if the scenario gets `expects answers`
  lines. There are three choices:
  - *auto*: only when your text states the result.
  - *always*: where a query is applicable.
  - *never*.
- **One query**: the same, for a question. You receive one `query … is:` block.
- **Migration residue**: paste a program that a translator wrote from a different
  system, when the program still has `RESIDUE` blocks
  ([importing and exporting](../integrations/index.md#what-could-not-be-translated)).
  The assistant translates only these blocks. Then it runs the tests of the program.
  Sometimes a test passed before, and gives different answers after the translation.
  That is damage, and the assistant must repair it. Sometimes the answers of a test
  stay correct, but now they depend on different unknowns. That is not damage. The
  reason is that the translation of a block changes what an answer depends on. You
  can add background text, for example the documentation of the other system. But
  this is not necessary.

  More about the migration residue mode:
  - In a program with many blocks, the assistant translates approximately twenty
    blocks at a time. Thus each request stays small.
  - Sometimes a block stays as it was. Sometimes the assistant translates a block
    into rules that only examine again what the rule that uses the block already
    examines. In these two conditions, the block counts as not done.
  - Sometimes a block gives its source (a `% provenance:` line). Then each rule that
    the assistant writes for the block cites that source. The other rules of the
    program cite their sources in the same way.
  - Sometimes the assistant translates a block into one rule. The assistant then
    moves the conditions of that rule into the rules that use the block, and removes
    the block. This is folding. The text of the block stays as a comment above each
    of these rules. The assistant also keeps the program from before the folding.
  - The assistant does not fold a block when a scenario gives the name of the block.

### Agreements under regulations

Use this mode when one set of regulations applies to two or more agreements. A
regulation and the agreements use one vocabulary. A *template* (the pattern of a
sentence, such as `*a provider* meets the licensing requirement for *a service*`)
can be a part of both. The assistant finds these shared templates only when it reads
the documents together. Thus it writes one program for the whole set, in stages, and
then divides that program into files.

To make a set of programs:

1. Select **Agreements under regulations** in **What to generate**.
2. In **Regulations**, select the files of the regulations. You can also type their
   web addresses, one on each line. The assistant gets each address one time. When
   it got the same address in the last day, it uses its copy. Give only the parts of
   a regulation that apply: an address that shows a full Act makes every call of the
   stage very long and expensive.
3. Put the regulations in the necessary sequence: start their file names with
   `1_`, `2_` and so on. The assistant uses the files in the sequence of their names,
   and then the addresses.
4. In **Agreements**, select the files of the agreements.
5. In **Cases**, select the files of the cases. In each case, start the expected
   answers on a line that starts with `Expected findings:` or `Expected answer:`.
   A case without such a line gives facts but no test. The log of the run warns
   you about each such case.
6. Optionally, type a **Name of the set**. This is the name of the zip file.
7. Select the model and the effort, and start the run.

What the assistant does:

1. Stage 1: it writes a program from the first regulation, all the agreements and
   the cases.
2. Each further stage adds one regulation. The program of the earlier stages is the
   *existing code* of the stage. The stage can change the earlier rules when the new
   regulation makes it necessary. For example, an earlier stage can leave a decision
   of a later regulation as a fact of the cases. The later stage then writes the
   rules for that decision.
3. The assistant gives the expected answers of the cases only to the last stage.
   Before the last stage, some regulations are not in the program yet. An expected
   answer that needs them could only be met by a wrong rule.
4. The assistant divides the last program into files. Each rule goes to the program
   of the document that its provenance cites. The files always have the same
   structure:
   - each agreement includes all the regulations, and nothing else;
   - the program of the cases includes all the agreements, and nothing else;
   - a regulation includes only the earlier regulations that it uses.

   A template that a regulation uses is in the first regulation that uses it. A
   template that only agreements use is in each agreement that uses it.
5. The program of the cases keeps only the queries that the expected answers of
   the cases use. To get the queries that you want, name the questions in
   **Additional instructions**, for example: "The program gives three findings
   for a proposal: the checks `uk exemption`, `agent licence` and `contractual
   authority`, each with the result `passes`, `fails` or `more information
   needed`." 
6. The assistant loads the program of the cases with the programs that it includes,
   and runs the tests. The results must be the same as the results of the whole
   program. If they are not the same, the ledger tells you.

In this mode, the assistant does not hold back a case to examine the program
without it, because a set has few cases and each case must guide the repairs. The
expected answers go to a separate step that writes the tests, and the step that
writes the program does not see them. You can change these two settings in
**Advanced**.

Each stage is one full run, with its own budget. Thus a set with three regulations
takes about three times as long as one program.

The names of the programs come from the names of the files. The number at the start
of a file name only gives the sequence: `2_exemption_order.md` gives the program
`exemption_order.le`. A document from a web address gets the name of its title, for
example `corporations_act_2001.le`. Its program also says where the document is
published (`... is published at "<address>".`).

Sometimes a stage stops before it delivers its program, for example because the
account of the model provider has no credit left. Then the program of that
regulation has no rules. It starts with a `% NOT ENCODED YET` line that gives the
reason, and the ledger also gives the reason. To continue:

1. Correct the cause, for example add credit to the account.
2. On the result screen, select **Resume the set**.
3. Make sure that the same documents are selected, in the same sequence.
4. Start the run. The assistant keeps the stages that it delivered, and does only
   the other stages.

The zip file holds:

- one `.le` file for each regulation and each agreement;
- `cases.le`, with the scenarios and the queries. It includes the other programs.
  Open this file to ask the questions of the cases;
- the text of each document, so that **Show original text** finds the quoted
  passages;
- `ledger.md`: the programs, the stages, the check of the division, and the ledger
  of each stage.

On the result screen, **Download .zip** saves the zip file. **Open in editor** opens
the program before the division (the *whole program*), because the editor does not
have the other files of the set. The whole program is not in the zip. It stays on the
server, in the folder of the run (`system/whole.le`).

In the scenario, query and residue modes, the assistant only reads the program that
you paste. It never changes that program. The assistant does not make new templates.
Sometimes your text needs words that the program does not declare. Then the assistant
writes what it can. In a `%` comment on the block, it tells what it could not
express. You can give the block a **Name**, but this is not necessary.

These three modes do the same work as *Write it in English*, but with a budget.
*Write it in English* is one call to the model, and you wait some seconds. Use the
Contract Assistant when the block is sufficiently important to pay for more checks.

### A whole program

Do these steps:

1. **Documents.** Give the documents:
   - The **contract wording** is necessary: a file, or the web address where it is
     published.
   - **Schedule** and **cases / claims** are optional. Each one can be more than one
     file.
   - **Held-out cases** are optional. Give cases from a different source here, for
     example cases from a different author or a published set of test cases. The
     model that writes the program never sees these cases. The assistant uses them
     only to give a score to the finished program. With held-out cases, the
     assistant uses all the cases of **cases / claims** to develop the program.
     Cases from a second author can find an error that the first author and the
     program both make. The assistant uses held-out cases only when it writes the
     Logical English directly. When it writes the rules in Prolog first, it uses
     all the cases as tests.

   Markdown or plain text is best. The server can also convert some other formats,
   if the necessary tools are installed. These formats are a Word file (`.docx`, with
   the pandoc tool), a web page, and a PDF. For a PDF, the server uses pdftotext or
   PyMuPDF4LLM. These tools read a page with two columns one column at a time.
   Schedules and cases can also be in JSON or CSV. JSON and CSV are two usual formats
   for structured data as text. A JSON list of claims gives one case, and thus one
   scenario, for each item in the list.
2. **Target section** (optional, but strongly recommended). Give a section title or a
   span:
   - A section title selects that section, with its subsections and the general
     terms.
   - A span is for example
     `from Employers' liability until Property definitions`. Add `(inclusive)` to
     keep the last section.

   For the full wording, keep the field empty.
3. **Kind of document**, **Referenced documents** and **Write the program in**
   (three settings below the target section):
   - **Kind of document** selects a *profile*. A profile is a file that tells the
     assistant about one kind of document: which parts are rules, which parts are
     the data of each case, and which parts are procedure; how the document
     numbers its clauses; and which other documents it names. There are six
     profiles: an insurance policy with a schedule, a coverage policy (for example
     a Medicare policy), a tariff, a legal opinion, an ISDA credit support annex,
     and a form. With **automatic**, the assistant reads the start of the document
     and selects a profile, or no profile when none is applicable.

     A *form* is a document with numbered lines and instructions for each line,
     for example a tax form. For a form, the assistant uses *form mode*. It makes
     one template and one query for each line of the form, from the form itself,
     with no request to a model. An example of a template is
     `the amount on line 16 of Form 1040 for *a return* is *an amount*.` These
     templates and queries stay fixed: a repair cannot remove them or change their
     words. The model writes only the rules that calculate the lines. Each value of
     a line that a case records is a test of its own.
   - **Referenced documents**: some documents depend on other documents that they
     name. For example, a Medicare coverage policy names its policy article. With
     **fetch, one step**, the assistant finds the documents that the wording names,
     gets them from the sources of the profile, and reads them together with the
     wording. It does not get the documents that those documents name.
   - **Write the program in**: **Logical English**, or **Logical English for LPS**.
     For **Logical English**, the assistant writes the rules first in Prolog.
     Prolog is the programming language that Logical English runs on. Refer to
     [How the assistant writes the program](#how-the-assistant-writes-the-program).
     LPS (Logic Production Systems) is the language of programs that act over
     time: events, actions, and states that start and stop. Select it for a
     contract that must act, for example a loan that charges a fee when a payment
     is late. Each case is then a timeline. The assistant runs each timeline in
     LPS and compares the run with the result that the case expects. For LPS,
     the assistant writes the Logical English directly.
   - **Prolog form**: select **also give it** to also get the Prolog program
     that the Logical English comes from. The result screen then shows
     **Download .pl**.
4. **Existing LE code** (optional). Give templates, scenarios with the answers that you
   expect, and rules that you already wrote. The program that the assistant writes
   must contain your code and must agree with it. The result tells how much of your
   code stayed word for word. With existing code, the assistant writes the Logical
   English directly, not from Prolog.

   **Programs to include** (optional, only for **A whole program**). Select one or more
   Logical English files (`.le`), for example the program of a regulation that you
   already have. The new program *includes* these programs: it names them in an
   `includes these resources:` statement, and it does not contain them. A template is
   the pattern of a sentence that a program can state, for example
   `*a person* is licensed.` The templates of the included programs control the new
   program:
   - The new program uses their templates word for word.
   - The new program does not declare their templates again.
   - The new program has no rule that concludes what their rules conclude.

   The assistant checks these three rules after each draft. The result does not contain
   the included programs. Keep the new program in the folder that holds them, so that
   it can find them.
5. **Additional instructions** (optional). Write any text that you want. The assistant
   adds it to each request for a draft and to each request for a repair. Sometimes
   your instructions are different from the usual conventions of the assistant. Then
   your instructions have priority. The assistant writes scenarios only for the cases
   that you give, unless your instructions ask for more.
6. **Effort budget**. **Draft** takes approximately 15 minutes, **Standard**
   approximately 45 minutes and **Thorough** approximately 2 hours. When the
   assistant writes the rules in Prolog first, the budget sets the number of
   competing drafts, the number of repairs and the time. **Draft** uses the short
   procedure: one draft, and only the checks in Prolog. When the assistant writes
   the Logical English directly, the three budgets are also different in the
   number of vocabulary samples and the number of difficult test cases for the
   best draft. The **Effort dial** and most settings of **Advanced** apply only
   when the assistant writes the Logical English directly.
   **Advanced** shows each of these numbers and settings, and you can select them
   yourself. After you select a wording file, the page shows an **estimate of the
   cost** before you start.

   The **Effort dial** is a different way to select the effort. It replaces the
   budget. Each notch adds one kind of effort, in the order in which the kinds
   usually give the most value for their cost:
   - **0**: the least expensive run.
   - **1**: checks. Two or three models write test cases from the document alone,
     and each model examines the answers of the others. These test cases are
     *probes*. A probe counts only when most of the models agree on its answer. A
     judge also compares each rule with the passage that the rule quotes.
   - **2**: the same models together select the vocabulary (the templates).
   - **3**: the vocabulary samples and the drafts come from different models.
   - **4**: more drafts. The assistant stops making new drafts when two drafts in
     sequence pass no check that an earlier draft did not pass.
   - **5**: more repairs.

   Give the models of notches 1 to 3 in **Jury models**. Use two or three models
   from different companies. Below the dial, the page shows what each notch adds to
   the cost.

   Two settings in **Advanced** change how the assistant writes:
   - **Expected answers**: the cases that you give contain their results. With
     **hidden from the drafter**, the model that writes the program sees the facts
     of each case, but not its result. A different request changes the results
     into tests, and no repair can change these tests. With **hidden from the
     drafter and the repairs**, a repair sees the answer of the program and why the
     program did not give the expected answer, but not the expected answer. The
     purpose is a program that follows the document, not a program that only fits
     its tests.
   - **Form mode**: **auto** (the default) uses form mode when the document is a
     form. **on** uses form mode when the assistant finds numbered lines in the
     document. **off** never uses form mode.
   - **Repair the first wrong value only**: some tests check intermediate values,
     for example each line of a form. A wrong value then has a first line where it
     starts: the tests of that line fail, and the tests of the lines that it reads
     pass. With **auto** (the default), the repair request then shows the model
     only the rules of that line, the values that these rules read, and the
     expected and actual values. The assistant accepts changes only to these
     rules.
   - **Keep proof anchors**: when the cases pass, the assistant keeps the
     intermediate results of their proofs. If a later repair makes a case fail,
     the repair request shows the results that changed. These results are hints
     for the repair. They are not tests.
   - **Prompt layout**: **steered** (the default) starts each request with the kind
     of document and the role of the model, then the document, and ends with the
     task. The repairs start with the same document. The provider keeps the start
     of the request in a cache, which makes the repeated part less expensive.
     **classic** is the layout before October 2026.

### How the assistant writes the program

Click **Generate Logical English**. For **Logical English** with no existing code,
the assistant does these steps:

1. The model writes the rules as a Prolog program. Each rule cites the clause of
   the document that it encodes, with a quotation. Each case that you gave becomes
   a test.
2. The assistant loads the Prolog program and runs the tests. It also examines
   the quotations, the missing cases, and the parts that Logical English cannot
   state. The model then repairs the program. The repairs continue until all the
   tests pass and no problem remains, or until the budget ends.
3. The model reads the program again with the document. A test case is only an
   example. Thus the model looks for rules that decide only the cases that it saw,
   for example a list of the causes of the cases where the document gives a
   condition. It writes these rules again from the condition of the document. The
   assistant keeps the new rules only if all the tests still pass. (This step is
   not in the **Draft** budget.)
4. With the **Standard** and **Thorough** budgets, the model writes more than one
   program. The assistant keeps the program with the fewest problems.
5. The model gives each predicate a *template*, the pattern of an English
   sentence. A predicate is one statement of the Prolog program, for example
   `household_size(Household, Number)`.
6. The assistant writes the Logical English from the Prolog program and the
   templates. A model does not do this step. Thus each rule of the Logical English
   is the same rule as in Prolog, and the tests have the same results.
7. The assistant checks the Logical English. The model can then change the
   templates, or repair a rule in Prolog. The assistant keeps a change only if
   the result is better.

The program contains these items in addition to its rules:

- **Citations.** The program gives the wording as a document: where it is published,
  and the file that contains its text. Each rule that encodes a clause cites the
  clause, with the number of the clause and a quotation of its words
  (`rule … with provenance the policy at article III.B.8, confer "…"`). An
  explanation then shows the clause next to each step. The editor opens the quoted
  passage in the wording
  ([provenance](../reference/language.md#171-provenance-trailers-and-judged-templates)).
  The assistant compares the quotations with the text. If the wording does not
  contain a quotation, the assistant sends the quotation back for repair, with the
  passage that is most similar to it.
- **Sections** (only when the assistant writes the Logical English directly). The
  rules are in groups, in sections. If the wording has that shape,
  there are three sections. The *applicability* section tells if the contract
  applies. The *question* section tells if the claim is covered. The *remedy* section
  tells what is paid. When a claim fails, the report gives the section where it
  stopped.
- **A view** (only when the assistant writes the Logical English directly). A view
  is a screen for the person who decides cases. The executive view
  shows it ([views](../reference/language.md#1710-views-how-a-screen-shows-a-program)).
  The assistant selects the shape of the view from the kind of contract:
  - a claims desk for an insurance policy,
  - a default desk for a loan or a derivative,
  - an interview for an eligibility rule,
  - an obligations desk for a service contract.

  A claims desk shows the facts of a claim in groups, the judgments of the adjuster,
  and the amount payable. It also shows the clauses that the amount depends on, the
  changes that can change the amount, and the other claims with their results.

When the assistant writes the Logical English directly (for existing code, and for
LPS), it does not use Prolog. It then writes more than one draft. It
examines each draft and repairs it with the cases. It keeps the best of all the
drafts. To compare the drafts, the assistant uses these preferences:

1. A program that has tests.
2. Of these programs, a program with fewer errors.
3. Of these programs, a program that passes more of its tests.

If you gave two or more cases, the assistant does not use some of them during the
drafts. It then gives a score to the result on these cases, which the drafts did not
see. If you gave **Held-out cases**, the assistant uses those cases for this score,
and it uses all your other cases during the drafts.

With the **Standard** and **Thorough** budgets, the assistant then writes some more
test cases, *probes*, from the document alone. Some probes go to the rules that no
test uses. The report gives the
*rule coverage*: the number of rules that the proof of a test uses, out of all the
rules of the program. A rule that no test uses can be wrong, and no test shows it.

### Other ways to use the Contract Assistant

Three more uses are available only through the web API of the server and through
MCP (the Model Context Protocol, a standard way for an assistant program to call
tools). They are not on the web page.

- **Fill a schema.** A *schema* is a list of the data elements of a kind of
  document, for example the 64 elements of a credit support annex: the base
  currency, the threshold of each party, and so on. Write the schema as a Logical
  English program: each template is one element. The assistant reads the document
  one or more times. It gives each element the value that the readings agree on,
  with a quotation of the words that state the value. The result is a set of facts
  that cite the document, and a ledger with one line for each element. An element
  that the document does not state stays empty
  ([`contract_start`](../api/web-api.md#contract_start--start-a-contract-assistant-job),
  `mode: "population"`).
- **A collection.** Some decisions need many documents, for example the coverage
  policies of a group of medical items. The assistant converts each document into
  its own program, with a library that you give. Then it makes one folder for all of
  them. The folder has an entry program that includes the others, an index (which
  document mentions which code, which document declares which template), and a
  report of the templates that two documents write in different words
  (`mode: "collection"`).
- **One stage at a time.** The stages of the assistant are also MCP tools: read the
  document, make the vocabulary, plan the program, write a draft, check, repair,
  write probes, make the ledger, fill a schema. An assistant such as Claude Code can
  call them one after the other, read each result, and decide the next step
  ([MCP](../api/mcp.md)).

### Running, leaving, coming back

The run screen shows these items:

- the stage of the work,
- one card for each draft, with its errors, warnings and tests,
- a record of the events, which continues during the run,
- the time since the start,
- a **Cancel** button.

The work continues inside the server, not inside the page. Thus you can close the tab.
The address of the page contains the identifying name of the run, after the `#`. You
can open that address again to join the run again. You can also give the address to a
different person. If you do not have such an address, the setup screen shows **Your
recent runs** from this browser. When the server starts again, it does not keep its
runs. But you can recover a finished result from the files that the run left on the
server.

### Getting the results by email

A run can take one hour or more. The server can send you an email when the run
ends. Do these steps before you start the run:

1. Find the field **Send the results by email**, above the **Generate Logical
   English** button.
2. Write your email address in the field.
3. Start the run.

When the run ends, the server sends one message to that address:

- If the run finishes, the message has a zip file. The zip file has two folders.
  The `results` folder has the Logical English and the ledger. The `inputs`
  folder has the documents that you gave, as text, and your additional
  instructions.
- If the run stops because of an error, the message gives the reason. The
  server also reports the error to the team that maintains the Contract
  Assistant.
- If you cancel the run, the server sends no message.

The message also has a link to the run. The server does not keep your address:
it forgets the address when the message has gone. Your browser keeps the address
in the field for your next run. If the server is not set up to send email, a
note under the field says so.

### The result

- the Logical English that the assistant wrote, with **Copy**, **Download .le** and
  **Open in editor**. For a scenario or a query, **Open in editor** opens the new
  block at the end of the program that it is for, exactly as the assistant examined
  it. Some programs are too large to go in a web address. You must download such a
  program, and open it from the file;
- when you selected **Prolog form: also give it**, the Prolog program, with
  **Download .pl**;
- the score of the delivered program, and of each draft;
- **Copy ledger** copies the ledger to the clipboard, as Markdown. The last section
  of the ledger, *Technicalities*, gives the names of the files that you gave, and
  the web addresses;
- for a full program, the **coverage ledger**: the parts that the assistant encoded,
  the parts that it did not encode intentionally, and the parts that are missing.
  The assistant makes the ledger from the program itself: it divides the document
  into its clauses, with the numbers that the document uses (for example
  `III.B.8`), and it examines which rules cite each clause. Each line of the ledger
  gives the words of the clause. Thus **View Original Text** in the editor shows the
  passage of a rule. The ledger also gives a figure: the percentage of the clauses
  with rules that the program encodes. After this ledger, the ledger of a model
  that compared the document with the program is given as *the critic's reading*;
- for a legal opinion, an **index of the limits**: each sentence of the opinion
  that limits its scope (an exclusion, an assumption, a qualification), with the
  rule that quotes it, if there is one;
- reports, where they are applicable:
  - the test cases that agree with the program, and the test cases that do not agree
    with it. A disagreement means that the program is wrong, or that the reading of
    the contract is wrong;
  - how much of your existing code the assistant kept;
  - what a new scenario or query answers when it runs against the program;
  - the score for how stable the program is when the same question has different
    words;
  - with the effort dial at notch 1 or more, how many rules a judge found faithful
    to the passage that they quote, and the probes on which the models agreed;
  - in the *Technicalities* part of the ledger, what the calls to the models cost,
    as the providers reported it, for each stage and each model.

Read the result as you read the draft of a colleague. The tests show that the program
decides the cases that you gave as you expected. The ledger shows what the program
does not cover.
