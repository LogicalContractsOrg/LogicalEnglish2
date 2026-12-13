# Solidity → Logical English for LPS

*Copyright Miguel Calejo · Apache License 2.0 · published "as is": the tests pass on the versions named below, and there is no promise to follow later versions of the other system. The translators' overview is [`../README.md`](../README.md).*

This folder translates a Solidity contract into an executable twin in Logical
English for LPS, derives a legal view from it (who may do what, when, with
which effect), and validates the FiatToken twin by replaying the chain's own
transactions. It is built on LE2's shared migration machinery (`le_writer.pl`,
`le_migration.pl`, `docs/dev/migration.md`). The user guide is LPS2's
[`docs/user/integrations/solidity.md`](https://github.com/LogicalContractsOrg/lps2/blob/main/docs/user/integrations/solidity.md).

## What it reads and writes

- **Reads** Solidity 0.8 source (`.sol`, or a `.zip` of a source tree),
  compiled with solc-js; OpenZeppelin 5.0.2 imports resolve through this
  folder's `node_modules`.
- **Writes** a `.le` document (target language `lps`) and its ledger
  (`<twin>.ledger.md` / `.json`). For the published twins it also copies the
  contract into `sources/` and runs the scenario under LPS2 to fill the
  ledger's *Source tests* and *What it costs to deploy* sections.
- **The way back is LPS2's**: `src/syntax/lps_solidity.pl` in the LPS2
  repository (*Misc ▸ Deploy as Solidity…*, `./lps solidity FILE`), with its gas
  measurement in `src/syntax/lps_solidity_cost.pl` and its gate in
  `tools/solidity_test.pl`. This folder is the way in.

```
contract.sol ──solcjs (solc_ast.js)──▶ typed AST ──sol_front.pl──▶ LPS terms + templates (Migration IR)
                                                                 ──le_writer──▶ twin.le  (LE for LPS)
twin's LPS terms ──LE2's le_lps_legal.pl──▶ legal view (timeless LE: may-rules, effects, flip queries)
chain logs + balances (replay_fetch.js) ──sol_replay.pl──▶ scenario ──LPS2──▶ state vs chain
```

## What it needs

Node (22 used), SWI-Prolog (10.1.12 used), LE2 and LPS2. `npm install` in this
folder brings solc 0.8.26 (solc-js) and `@openzeppelin/contracts` 5.0.2.
`../le2_paths.pl` finds LE2 and LPS2: the LE2 (and LPS2) the process already
runs in, then `$LE2_DIR` (or LPS2's `$LPS_LE2_LIB` / `$LPS_LE2_DIR`) and
`$LPS2_DIR`, then checkouts beside this repository (`../LogicalEnglish2`,
`../lps2`), then `/work` and `/lps2`.

The cost figures in the ledgers, and the gate of the way back, also need an
EVM for Node in the LPS2 checkout:
`npm i --prefix <lps2>/build/evm solc@0.8.26 @ethereumjs/vm@10 @ethereumjs/common@10 @ethereumjs/util@10`.
`LPS_SOLC_MODULES` and `LPS_EVM_MODULES` point elsewhere; without a solc
there, LPS2 uses the one in this folder's `node_modules`. What is missing is
skipped and said so, never counted as a pass.

## The files

| File | What it is |
|---|---|
| `solc_ast.js` | compiles with solcjs, prints the compact typed AST, storage layouts and source texts |
| `sol_front.pl` | the front end: symbolic execution of each public function into paths, paths into LPS laws and constraints |
| `sol_names.pl` | the wording: the reviewed templates of the reference models, and a fallback from identifiers |
| `sol_prune.pl` | whether a path can happen at all: its conditions as linear inequalities over `clpq`, so that a Panic path the function has already ruled out is not written. Rationals rather than finite domains on purpose: the reasoning is over `0 .. 2^256 - 1`, where `clpfd` would have to label |
| `sol_migrate.pl` | the catalogue of twins (source, constructor arguments, scenario, expected final state), the writer of `<twin>.le` and its ledger, the LPS2 runner |
| `sol_import.pl` | File ▸ Open of a `.sol` (or a `.zip` of sources) in the editors: the adapter LE2's `le_import.pl` calls (the most derived concrete contract, constructor parameters as named constants, residue as `% TODO` blocks, a source that does not compile as a `% TODO` comment, no scenario) |
| `replay_fetch.js`, `sol_replay.pl` | the replay validation |
| `contracts/` | the reference contracts (OpenZeppelin compositions, the FiatToken subset, the vault, the airdrop) |
| `e13/` | the atomicity experiments (see History) |
| `test_solidity.pl` | 49 plunit tests: front end, twins (final state and call by call), round trip, replay (with its negative control), atomicity experiments, legal views against their twins, the vault oracle, the importer (including `msg.value` and `block.timestamp` as residue) |
| LPS2's `src/syntax/lps_solidity.pl`, `lps_solidity_cost.pl`, `solidity_evm.cjs`, `tools/solidity_test.pl` | the way back, its cost measurement, its in-process EVM runner, and its gate |
| LPS2's `examples/migration/solidity/vault/evm/` | `vault_on_evm.cjs` and `FixedFeed.sol`: `Vault.sol` itself run on an in-process EVM with the calls of the two vault scenarios |

Twins, ledgers and replay data are in LPS2's `examples/migration/solidity/`.

## How to run it

```sh
cd migration/solidity
npm install                          # solc 0.8.26 (solcjs) and @openzeppelin/contracts 5.0.2
# the twins, their ledgers and their contracts (in sources/); legal views are computed by the editors:
/work/myswipl.sh -q -g "consult('sol_migrate.pl')" -g "sol_migrate:migrate_all" -t halt
# one twin:
/work/myswipl.sh -q -g "consult('sol_migrate.pl')" -g "sol_migrate:migrate(vault)" -t halt
# a twin, run:
LPS_LE2_LIB=/work /lps2/lps run /lps2/examples/migration/solidity/erc20/erc20.le
# a replay on a fresh window of USDC (public RPC, no key):
node replay_fetch.js --blocks 12 > /lps2/examples/migration/solidity/replay/usdc_window_12.json
/work/myswipl.sh -q -g "consult('sol_replay.pl')" -g "sol_replay:replay('/lps2/examples/migration/solidity/replay/usdc_window_12.json')" -t halt
# the tests (several minutes; LPS2 runs as a subprocess):
/work/myswipl.sh -q -g "consult('test_solidity.pl')" -g run_tests -t halt
```

The gate of the way back, from the LPS2 checkout (it needs LE2):

```sh
LPS_LE2_LIB=<this LE2> ./myswipl.sh -q -g "consult('tools/solidity_test.pl')" -g "solt:main" -t halt
```

## The mapping

The user guide has the mapping in the reader's terms. As implemented: one
**path** per branch decision through a public or external state-changing
function, with modifiers inlined around the body, internal calls inlined,
`super` and virtual overrides resolved on the C3 linearisation, and base
constructors run from a constructor's modifier list. Along a path the executor
keeps the conditions (over the parameters, the caller and the state before the
call) and the storage writes in order; infeasible paths (a condition and its
negation, `msg.sender == address(0)`) are pruned.

| Solidity | LE for LPS |
|---|---|
| `uint x` | fluent `the x of the token is *an amount*; 0 by default` (reviewed: `the total supply is *an amount*`) |
| `mapping(address k => uint)` | fluent `the balance of *an account* is *an amount*; 0 by default`, one argument per key, nested mappings included |
| `bool b`, `mapping(address => bool)` | a proposition: `the token is paused`, `*an account* is on the blacklist` (initiated / terminated) |
| `address a`, `string s`, a contract-typed variable | a fluent holding one value; a new value terminates the old; an address is `the zero address by default`, which is also what its absence reads as |
| public / external function `f(p…)` | action `*a caller* … *p* …`, the caller (`msg.sender`) first; reviewed wording for the ERC-20 / Ownable / Pausable / FiatToken functions, `*a caller* calls f with p *a …*` otherwise |
| a revert path (`revert E()`, `require(c, "msg")`, a modifier's check) | `it must not be true that <call> and <the path's own conditions>`, headed by `% reverts: E`; LPS refuses the whole call, which is the EVM's revert |
| the guards before it (`require`s that passed) | left out: each guard's failure is a constraint of its own, and the union of the constraints is the same |
| a success path's storage writes | one `when <call> [and <branch conditions>] then …` law per write; `x[k] += d`, `x[k] = x[k] - d` become `… that is N becomes N + d` (relative), anything else `… becomes <expression>` |
| Solidity's zero default of mappings | the fluent's `; 0 by default`: an absent entry reads as 0 and an update reads 0 as its old value; no law materialises it, no read has an absent variant (before the default existed: 86 of the ERC-20 twin's 181 law lines) |
| `if … else …` with both sides succeeding | the branch condition on the laws of each side |
| `x / y`, `x % y` | LE's `//` and `mod` |
| a checked `+ - *` that can overflow on its path | one more constraint, `reverts: Panic 0x11`, with the ceiling as LE for LPS's *the largest whole number* (until December 2026 a named constant, *the largest amount*, for which the way back wrote a check that could never fire); one the path already forbids is not written (`sol_prune.pl`) |
| a checked `/ %` whose divisor can be zero | one more constraint, `reverts: Panic 0x12` |
| `unchecked { … }` | no constraint: the plain arithmetic where the path or the block's own comment forbids the wrap, `mod 2^256` where neither does; one ledger row per block either way |
| `emit Event(…)` | the call itself records it (ledger: approximated; the logs are what the replay reads) |
| `view` / `pure` functions | the fluent answers them (ledger) |
| constructor | `initially …` from the instance's arguments (`constructor_args` in the catalogue; named constants in `sol_import.pl`), state variables' initialisers included |
| external calls, assembly, `delegatecall`, `msg.value`, `block.*`, `address(this).balance`, enum values, anything else not read | a **residue** block with the function's source; the function's other paths are still translated |
| `assert(c)` | a constraint headed `% reverts: revert` (not `Panic 0x01`) |
| `receive()`, `fallback()` | nothing, and no ledger row (a gap: see below) |
| `uintN` (N < 256), `intN` | read as `uint256` (`elementary_kind/2`): a gap, see below |
| `type(uint256).max`, a `constant` state variable | a named constant (`the constants are:` / `the unlimited allowance is 1157…`), read by its name (`sol_names:constant_name/3`) |
| `for (uint i = 0; i < xs.length; i++)` over an array parameter | summarised by pattern: a `+=`/`-=` keyed by the element → one law per key in the list, by the count of its occurrences; a sum into a local → `a total is the sum of each an element such that …`; a `require` in the loop → a constraint that some element fails it; `xs.length` → a count. An order-dependent loop (a branch or `break` in it), two arrays indexed by `i`, or a storage array: residue |
| a contract that inherits a reference model | written as what it adds: `the knowledge base my token extends erc20, pausable.`, the bases' twins copied beside it; if the contract takes away a base's law, written whole, and the ledger says why |

Every translated element is a row of the twin's ledger: state variables,
functions (paths → laws / constraints), events, views, the constructor, each
encoded, approximated (events) or residue, with wording generated from
identifiers flagged "to review".

**The written twin reads back to the same LPS terms.** For every twin the terms
the front end generated and those LE parses from the English it wrote are
variant-equal term by term (39 for the ERC-20, 99 for the FiatToken subset;
`test_solidity.pl`, `round_trip_*`).

### The reference models and their scenarios

An instance is bound to a reference model by `initially` facts: its
constructor's arguments, or the state read from the chain.

| Twin | Source | LPS laws + constraints | Scenario run by LPS2 (expected final state) |
|---|---|---|---|
| `erc20` | OpenZeppelin 5.0.2 `ERC20` + an initial mint (`contracts/RefERC20.sol`) | 18 | 6 calls: a transfer beyond the balance and a `transferFrom` beyond the allowance refused, a transfer to oneself unchanged; 5 expected values |
| `ownable` | OpenZeppelin `Ownable` | 6 | 4 calls: a stranger and the old owner refused, hand-over, renouncement; no owner at the end |
| `pausable` | OpenZeppelin `Pausable` + `Ownable`, extends `ownable` | 12 | 5 calls: a stranger refused, pausing twice refused (`EnforcedPause`); owner, paused |
| `mytoken` | a token after those of the OpenZeppelin Contracts Wizard: ERC20 + Ownable + Pausable, owner mints (`contracts/MyToken.sol`, written for this folder; the Wizard's own output inherits `ERC20Pausable`), extends `erc20` and `pausable` | 38 (flattened) | 8 calls: an overdraft, a mint by a non-owner and a transfer while paused refused, a transfer to oneself unchanged; 4 expected values |
| `fiat_token` | Circle's FiatTokenV1 logic (Ownable, Pausable, Blacklistable, minters with allowances), `contracts/FiatTokenSubset.sol` | 71 | 14 calls: a mint beyond the minter's allowance, transfers from and to a blacklisted account, a `transferFrom` beyond the allowance, a burn beyond the balance and a transfer while paused refused; 8 expected values |
| `airdrop` | batch calls, `contracts/Airdrop.sol`: an airdrop to a list, a burn of a list of amounts, and an order-dependent search (residue) | 7 | 4 calls: a recipient listed twice credited twice, a burn beyond the balance and an airdrop to the zero address refused; 4 expected values |
| `vault` | `contracts/Vault.sol`: deposits, and a borrow that reads a price feed (residue) | 2 | 2 deposits; 1 expected value |

## How it is checked

Results of 8 December 2026 (SWI-Prolog 10.1.12, solc 0.8.26, `@ethereumjs/vm`
10.1.3, Node 22):

- `test_solidity.pl`: 49 tests, all passed.
- LPS2's gate (`tools/solidity_test.pl`): 40 checks passed, 0 failed, 0
  skipped. It writes five twins back as contracts (`erc20`, `ownable`,
  `pausable`, `mytoken`, `fiat_token`; `airdrop` and `vault` are refused by the
  export), compiles each with no warning, and replays each scenario on an
  in-process EVM until its state is LPS2's: 170 values agree. It also checks
  the refusals, the cost report (since 8 December 2026 each call is priced as
  a transaction of its own: `solidity_evm.cjs` clears the journal and the
  original-storage cache before each call, warms what EIP-2929/3651 warm, and
  caps the refund as EIP-3529 does; the check `cost_cold_slots` guards it), the
  stated budgets and the overflow notes.
- `Vault.sol` itself, run on the same EVM with a settable price feed
  (`vault/evm/vault_on_evm.cjs` in LPS2):
  the twin's scenario, and the scenario of `vault_oracle.le`, end in the same
  state call by call as LPS2's runs (the user guide prints both).

**Where the expected values come from.** The expected final states of the
scenarios (25 values over the seven twins) and the calls marked as reverting
were worked out by hand from the Solidity sources and written into the
catalogue in `sol_migrate.pl`. The reference contracts themselves were not run
on an EVM to obtain them. Since 8 December 2026 the header that `sol_migrate.pl` writes says so ("what
Solidity's semantics give for the same calls (worked out by hand)"); twins
written before say "what the EVM gives". The checks made by a machine are the replay against
the chain, the gate of the way back, and the vault run above.

### Validation by replay

`replay_fetch.js` reads, from a public node (publicnode, no key), a window of
USDC's Transfer, Mint and Burn logs, the balance of every account they touch
and the total supply before and after the window, and the minters' allowances.
`sol_replay.pl` binds the FiatToken twin to the state before the window
(balances, total supply, minters), renders each log in chain order as one
observed call (a Transfer as `transfer`, a mint as `mint` by the minter its Mint
log names, a burn as `burn`), runs it with LPS2, and compares the total supply
and every touched account's balance with the chain's.

| Window (Ethereum mainnet, data of 13 Sept 2026) | Calls replayed | Values compared | Agree with the chain | LPS2 |
|---|---|---|---|---|
| blocks 25968821–25968823 (`replay/usdc_window.json`) | 201 (197 transfers, 3 mints, 1 burn) | 215 | **215** | 2.34 s |
| blocks 25968820–25968831 (`replay/usdc_window_12.json`) | 822 (810 transfers, 10 mints, 2 burns) | 849 (the total supply and 848 balances) | **849** | 9.71 s |

The figures are those of `replay/*.results.md`. Every one of the 822 calls was
accepted (none refused by a constraint). **Negative control:** the 201-call
window against a twin whose fluents declare no default
(`sol_mutation(no_default)`) agrees on only 165 of 215 values, so the replay
does discriminate.

Approximated, and said so in the results: a Transfer made by `transferFrom` is
replayed as a `transfer` by the owner of the funds (the same balances; the
allowance spent is not in the logs); Approval logs are not replayed. The minters'
allowances are read to bind the twin, not compared.

The replay's header cites the instance: the implementation behind the proxy at
the replayed block, `0x43506849…02dd`, which Sourcify lists as a verified match of
FiatTokenV2_2 (`match`, not `exact_match`, when read again on 24 November 2026;
the words "full match" in the comment are a fixed text of `sol_replay.pl`, not a
lookup). `initially` takes no provenance trailer, hence the comment.

## What is not translated

- Solidity subset: loops only over one array parameter and by the patterns
  above; no structs, storage arrays, `delegatecall`/proxies (the proxy is bound,
  not translated), assembly, try/catch, external calls (all residue). The gas
  bound of a loop is not modelled; the overflow of checked arithmetic is (the
  `Panic 0x11` constraints).
- Integer types: every `uintN` and `intN` is read as `uint256`, so the
  overflow bound of a narrower type is wrong (2^256 − 1), a signed
  subtraction with a negative result is refused as an underflow, `%` is
  written as `mod` (sign of the divisor, where Solidity's `%` takes the sign
  of the dividend; LE has no `rem`), and `type(int256).min / -1` is not
  modelled. Making these types residue needs more than `elementary_kind/2`:
  tried on 8 December 2026, it wrote `unsupported_value(...)` terms into laws.
- `receive()` and `fallback()` are skipped without a ledger row.
- `assert` is a constraint like `require`, headed `revert` rather than
  `Panic 0x01`.
- Solidity 0.4–0.7 sources (USDT, the real FiatTokenV2_2) are not compiled by
  solc 0.8; the FiatToken model is a transcription, bound to USDC by the
  Sourcify match of the logic it keeps.
- Events are not LPS events; `transferFrom` and approvals are not replayed.
- Wording beyond the reviewed table is mechanical (flagged in the ledger).
- The reference-model library is five models (ERC-20, Ownable, Pausable, the
  Wizard composition, FiatToken); Safe, Uniswap V2/V3, Aave, Compound, stETH and
  USDT are not curated. Vyper is not read.
- The legal view's `may` rules are faithful but literal (a double negation where
  the source reads "if the sender has no balance, the amount must be 0").

## Licences

- OpenZeppelin Contracts 5.0.2: MIT, copyright zOS Global Limited and
  contributors (installed by npm, not vendored). The twins `erc20`, `ownable`,
  `pausable` and `mytoken` are translations of its contracts: its licence text
  is beside them, `LICENSE-OpenZeppelin.txt` in LPS2's
  `examples/migration/solidity/`.
- Circle `stablecoin-evm`: since its release 2.2.0 `contracts/v1/FiatTokenV1.sol`
  and `Blacklistable.sol` are Apache-2.0, copyright Circle Internet Group, Inc.
  (releases 2.0.0 and 2.1.0 were MIT, copyright CENTRE SECZ);
  `contracts/v1/Ownable.sol` and `Pausable.sol` are still MIT: Circle's forks of
  OpenZeppelin's, copyright zOS Global Limited, Smart Contract Solutions, Inc.
  and CENTRE SECZ. `contracts/FiatTokenSubset.sol` is a changed copy of parts of
  those four files in Solidity 0.8; its header carries their notices and lists
  the changes.
- The other contracts in `contracts/` (`RefERC20.sol`, `RefOwnable.sol`,
  `RefPausable.sol`, `MyToken.sol`, `Airdrop.sol`, `Vault.sol`) were written for
  this folder. Their first line offers them under the MIT licence.
- The Solidity compiler: GPL-3.0. It comes inside the npm package `solc`
  (solc-js, whose own JavaScript is MIT), which `npm install` downloads: a tool
  that is run, never copied into this repository. No compiled bytecode is kept
  here either.
- Chain data: public (Ethereum mainnet, read through the public endpoint of
  publicnode.com, without a key); Sourcify match metadata: public.
- Solidity, OpenZeppelin, Circle and USDC are named to say what was read and
  replayed. Their makers took no part in this work and did not review it.

## History

**13 September 2026: first version.** A solcjs front end (typed AST) with a
symbolic executor (modifiers, internal calls, `super` and overrides inlined; one
LPS law per success path and one integrity constraint per revert path;
Solidity's zero default materialised by laws) writes LE-for-LPS twins through
`le_writer.pl`; the written English reads back to the same LPS terms. Reference
models: OpenZeppelin ERC-20, Ownable, Pausable, their Wizard composition, and
Circle's FiatToken logic, each with an LPS2 scenario. Replay of 822 consecutive
USDC calls from mainnet (12 blocks) against the FiatToken twin bound to the
chain's state. Not done then or since: USDT and the other DeFi reference models,
Vyper, proxies beyond binding, replay of allowances.

**14 September 2026: second round.** (a) The zero default became a declaration
(`; 0 by default`, LPS2's `defaults/1`) instead of materialisation laws.
(b) A contract that inherits a reference model is written as what it adds, with
`extends`. (d) Loops over one array parameter are summarised by pattern. The
checked-arithmetic constraints (`Panic 0x11`/`0x12`, pruned by `sol_prune.pl`)
and the cost section of the ledgers (20 September, with LPS2's
`lps_solidity_cost.pl`) came later in September.

### The atomicity experiments (`e13/`)

Each `e13/*.le` is run with LPS2 (`test_solidity.pl`, `solidity_e13`):

1. **A call refused by an integrity constraint has no effect at all**
   (`refused_call.le`): LPS2 checks the constraints against the whole event
   before any law fires. That is the EVM's revert, for free.
2. **Laws are independent** (`vanishing_tokens.le`): a law whose conditions fail
   does not fire while the others do. With an `updated` law alone, a transfer to
   an account holding no balance fluent debits the payer and credits no one: ten
   tokens vanish. This was the one real atomicity gap, and it is a translation
   gap: Solidity's mappings are total (zero by default), LPS fluents are not.
3. **One action's effects apply in serial micro-states** (LPS2's
   `apply_serial_action/2`): initiations first, then each update to the state
   produced so far. So an unguarded initiation of the default and an update of
   the same entry compound (`compounding_default.le`: 20 received for 10), and,
   the useful side, two updates of one entry in one call compose in order, as
   the EVM's successive storage writes do (`self_transfer.le`: a transfer to
   oneself leaves the balance unchanged).

No change to the engine was needed. The first version closed gap 2 by
materialising each written entry's default in an `initiated` law guarded by its
absence; since 14 September the fluent is declared `0 by default`, and the
materialisation laws are gone. The translator still relies on 3 for the
ordering, and gives every law of a path the path's conditions, so a successful
call fires all of them and a refused one none. The replay's negative control is
the empirical check. `e13/*.le` keep the undeclared form: they are the
experiments that motivated it.

Two LE-side fixes found on the way (in `le_lps.pl`): `… is equal to 5` was read
as the prospective form `… to 5` (an integer time), and an update
`… becomes amount` with a bare name dropped the whole law without a word.

### The legal view

The view is now LE2 core's (`le_lps_legal.pl`), because nothing in it is about
Solidity: it is a fixed transformation of any LE-for-LPS program, and both
editors offer it as a command (LE editor: **Misc ▸ Legal View of This LPS
Program**; LPS2 IDE: **View ▸ Legal view**). It is computed whenever it is asked
for, never stored: with the program's run (the LPS2 server's), it also has a
scenario with the state before each call of the twin's scenario and the
questions whether each call may be made and what it changes, as expectations.
`test_solidity.pl` draws each twin's view that way
(`sol_migrate:legal_view_text/2`) and checks that it agrees with the twin. For
example:

```le
% who may blacklist: none of the action's integrity constraints applies
a blacklister may blacklist an account if
    the blacklister of the token is the blacklister.

% who may transfer: none of the action's integrity constraints applies
a sender may transfer an amount N to a recipient if
    it is not the case that
        the balance of the sender is an amount M
        and N > M
    and it is not the case that
        it is not the case that the balance of the sender is a third amount
        and N > 0
    and it is not the case that the recipient is equal to the zero address
    and it is not the case that the recipient is on the blacklist
    and it is not the case that the sender is on the blacklist
    and it is not the case that the token is paused.

a blacklister blacklisting an account results in the account being on the blacklist.
```

One `may` rule per action (none of its constraints applies; a role check, "the
owner is someone and is the caller", is written as the positive condition it is,
so "which blacklister may blacklist carol" has an answer), one effect rule per
law (`… results in … being …`, `… no longer being …`; the zero-default
materialisations are left out). The wording is the program's own templates, by
English morphology (`transfers` → `may transfer`, `transferring`), with fixed
words for a template that does not start with its actor and a verb, or in
another language. A constraint on two actions at once and an action nothing
governs (a residue) are said in comments, not turned into permissions. The
state is the scenario; questions are queries; the counterfactual is a flip
query: with carol blacklisted, `which minimal change to the scenario makes it
the case that carol may transfer 10 to bob` answers
`remove: carol is on the blacklist`.

What `sol_migrate:legal_view/1` adds for a twin is its questions, checked
against the twin: for each call of the twin's scenario, the state just before it
as LPS2 computed it (`before_call_N`), `may_call_N` expected to hold exactly when
the twin accepted the call, and the effect queries of an accepted call expected
to name the entries it changed. Across the six token twins, 72 expectations, all
passing. The one kind of divergence, a transfer to oneself (two laws touching
one entry: the view states each law's effect, the twin composes them), is
written as a comment in its scenario, not as an expectation.

### External oracles, as a convention (the vault)

`contracts/Vault.sol` borrows against collateral valued by a price feed. The
front end translates `deposit` and leaves `borrow`, which calls the feed, as
residue (`vault/vault.le`). Filled by a convention, with no new syntax:

- **in the twin** (`vault/vault_oracle.le`), the feed's value is a fluent set by
  an event of the environment (`the price feed reports *an amount*`, its own
  update transaction or a reading at the call); the call's check is then an
  ordinary constraint over that fluent. Run by LPS2: at price 2, a borrow of 90
  against 100 is accepted and a further 150 refused; after the feed reports 1
  and 200 more collateral arrive, a borrow of 60 is accepted (debt 150).
- **in a legal view** (`vault/vault_view.le`), it is an `; assumable` template
  phrased as the question a borrower asks, `the price of the collateral is at
  least *a number*`, so without a stated price the answer is conditional
  (`alice may borrow 90`, unknown: `the price of the collateral is at least
  1.8`), and with one `according to the price feed` it is outright. A live feed
  is the same template with `; via service feed` and a declared service (LE2's
  language reference, `; via service`): attributed, cached, materialisable.

**8 December 2026.** `msg.value` and `block.timestamp`, until then written
into laws as `unsupported_value(msg_value)` / `unsupported_value(now)` and
counted as encoded, make their path residue. The comment at the top of
`contracts/Vault.sol` was corrected:
it cited a folder `…/solidity/oracle/` that never existed, and called `borrow` a
withdrawal. The published `vault.le` and its ledger were updated for the shifted
source offsets of `borrow`.
- **9 December 2026** (MigrationsRenewalPlan, wave A). A `Panic 0x11`
  constraint compares with LE for LPS's `the largest whole number`, not the
  constant `the largest amount`: Deploy as Solidity knows that bound is
  checked, so a round trip adds no dead check and no false
  `unbounded_arithmetic` note. The effects of one call are one sentence
  (`then A and B`, written by LE2's writer). The twins carry the disclaimer
  again (`twin_text/3` adds it; the earlier rebuild did not). Every twin
  reproduces its source test expectations; the two USDC replays agree with
  the chain (215 of 215, 849 of 849); `test_solidity.pl` 49 of 49.
- **10 December 2026** (MigrationsRenewalPlan, review 5 S3). Two revert
  paths with the same reason, one through a branch and one through its
  negation, are one constraint without the branch, when each check that
  only the longer path makes fails into a revert of its own
  (`merge_paths/2` in `sol_front.pl`). `transferFrom`'s constraints: erc20
  7 → 5; fiat_token's blacklist pairs were not merged (the second check is
  the revert itself, not a guard). Laws are left as they are (their writes
  differ by branch). Tests 49 of 49 (the law count of erc20 is 16, was 18);
  LPS2's gate 40 of 40.


## 13 December 2026: wording files

`sol_twin/4` takes `wording_file(File)` or `wording(Entries)` (LE2's
`le_wording.pl` format); `sol_import.pl` passes `<stem>.wording` when it is
beside the contract. A state variable's or function's line replaces the
invented words of its sentence when it has as many places. Test
`wording_gives_the_words`.
