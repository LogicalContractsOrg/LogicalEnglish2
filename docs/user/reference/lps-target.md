# Logical English for LPS: `the target language is: lps.`

*Kind: reference · Audience: users · Status: current (2026-09-20)*

A Logical English (LE) document that declares `the target language is: lps.` is a
program for **LPS** (Logic Production System). Besides the timeless rules that every
Logical English program has, an LPS program says what happens over time:

- **Events and actions** are the things that occur.
- **Fluents** are the facts that stay true from one event until a subsequent event
  changes them.
- **Reactive rules** (`if … then …`, `when … then …`) are the sentences that make the
  program act.

The editor checks such a document for mistakes as it checks any other. To run the
program, use **Run in LPS**, which needs an LPS2 server, or open the program in the
LPS2 IDE (Integrated Development Environment), the editor in which you write and run
LPS programs.

Four built-in templates are only for LPS programs that you will **deploy as a
contract**. Three of them set budgets:

- `the gas of *an action* is *a number*`
- `the code size of the contract is *a number*`
- `the call data of *an action* is *a number* bytes`

When you export the program, the system compares each budget with a measurement of
the contract. The fourth template, `the largest whole number is *a number*`, states
the largest number that the target language can count to. You write all four as
conditions of an ordinary `it must not be true that` sentence; see §3.10 of LPS2's
`docs/user/reference/le-for-lps.md`.

Five more built-in templates set the planning engine of a document that has a
goal (`the goal is that …`). You write each as a fact in the knowledge base:

- `the maximum number of planned actions in a cycle is *a number*`
- `the planning horizon is *a number*`
- `the planning search is *a search*` (`auto`, `bfs`, `greedy` or `astar`)
- `the maximum number of planning nodes is *a number*`
- `the policy after a failed plan is *a policy*` (`replan` or `reactive`)

See §3.8 of the same document.

LPS2's `docs/user/reference/le-for-lps.md`, which an LPS2 server shows at
`/docs/user/reference/le-for-lps`, describes the language one construct at a time.
The example programs are in LPS2's `examples/le/`, and LPS2's
`docs/dev/le-lps-interface.md` describes how LE2 and LPS2 pass a translated program
to each other.
