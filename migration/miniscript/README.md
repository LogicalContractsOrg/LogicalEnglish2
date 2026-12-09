# Bitcoin Miniscript translator

*Copyright Miguel Calejo · Apache License 2.0 · published "as is": the tests pass on the versions named below, and there is no promise to follow later versions of the other system. The translators' overview is [`../README.md`](../README.md).*

The user guide is [`docs/user/integrations/miniscript.md`](../../docs/user/integrations/miniscript.md):
it has a complete example, the mapping and the results. This README is for
someone working on the translator.

## What it reads and writes

The importer reads a Bitcoin spending policy written in the Miniscript
policy language, in Miniscript itself, or as an output descriptor around
either (`wsh`, `sh`, `tr`, key origins, checksums), and writes a Logical
English program that says who can spend the coin, when, and why: one
labelled, cited rule per spending path, the policy's satisfaction analysis
as scenarios, key-loss flip queries, a `custody explainer` view and a
ledger. The exporter reads a Logical English program in the twins'
vocabulary and writes the policy, sipa's compilation to Miniscript, the
descriptor when the program states every key, and a Minsc link. Both use
LE2's shared migration machinery (`le_writer.pl`, `le_migration.pl`,
`lib/temporal`; see [`docs/dev/migration.md`](../../docs/dev/migration.md));
nothing specific to Miniscript lives in LE2's core.

## What it needs

- SWI-Prolog and an LE2 checkout (this repository), which provides
  `le_kbs`, `le_writer` and `le_migration`.
- For sipa's policy compiler (`@bitcoinerlab/miniscript-policies`, sipa's
  C++ policy compiler in WebAssembly; no compiler is normative), the Minsc links and the chain
  runs: Node.js and `npm install` in `chain/`. Without them the twins still
  build, with no Minsc link and no compiled Miniscript, and the export
  writes the policy alone.
- For the chain runs: the network (Tape), or Bitcoin Core for the private
  regtest backend (`fetch_bitcoind.sh`, into `.cache/`).
- For `chain/check_minsc.cjs`: Playwright's Chromium, from `editor/node_modules`.

## The files

| File | What it does |
|---|---|
| `miniscript.pl` | parser (policy language, Miniscript fragments and wrappers, `wsh`/`sh`/`tr` descriptors, key origins, checksums), lifting to the abstract policy by BIP 379's semantics column, the evaluator (`ms_eval/2`, the oracle) and the satisfaction analysis (`ms_satisfactions/2`); `ms_lock_warnings/2` |
| `ms_twin.pl` | policy → Migration IR, source tests, flip tests, view and ledger; `build_twin/3` writes a twin directory |
| `policies.pl`, `core_wallet_policies.pl` | the twelve published policies, their key legends, rule names and citations |
| `sources/` | the cited text excerpts (copied beside each twin, so quotations are checked) |
| `sources/originals/` | the files the cited excerpts come from, whole: Bitcoin Core's and Liana's files with their licences. The Miniscript page states no licence, so it is not copied (see [Licences](#licences)) |
| `build.pl` | builds the twins into `examples/migration/miniscript/<id>/` (`le2_paths:twins_dir/2`) |
| `ms_import.pl` | the **File ▸ Open** adapter (LE2's `le_import.pl` registry, via `migration/le_importers.pl`): a file of policies → twins |
| `ms_export.pl` | **File ▸ Export** (LE2's `exporter/6` registry): an LE program in the twins' vocabulary → the policy, sipa's Miniscript, the descriptor and a Minsc link |
| `ms_chain.pl`, `chain/ms_chain.cjs` | the twin on a real chain (RewindBitcoin's Tape, or a private regtest `bitcoind`) and in Minsc; sipa's compiler; test keys |
| `chain.pl` | runs every twin's spending attempts on a chain and records them (`chain/runs/<id>.tape.json`) |
| `chain/check_minsc.cjs` | opens every twin's Minsc link in a headless browser and reports what Minsc compiles |
| `fetch_bitcoind.sh` | Bitcoin Core for the private regtest backend, into `.cache/` |
| `test_miniscript.pl` | plunit (22 tests): parser, lifting, semantics, an end-to-end twin, LE–evaluator agreement on every attempt, the File ▸ Open adapter, the export round trip, the re-import of every twin's `.policy` original, the chain scenarios, the refusal of an unreadable condition |

Each twin directory holds `<id>.le` (the program, its scenarios, flips and
view), `<id>.ledger.md` and `.ledger.json`, `temporal.le` and `temporal.pl`
(the library, copied) and `sources/`: the cited excerpt, `<id>.policy` (the
policy as File ▸ Open takes it back: title, key legend, the source's text,
sipa's compilation, the Minsc link), `originals/` (the files the excerpt
comes from, whole, where the licence allows) and `<id>.chain.json` (the
recorded chain run).

## How to run it

From the LE2 checkout (`/work`):

```sh
./myswipl.sh -q migration/miniscript/build.pl              # all twins
./myswipl.sh -q migration/miniscript/build.pl liana_recovery
./myswipl.sh -q -g run_tests -t halt migration/miniscript/test_miniscript.pl
```

The chain tools:

```sh
(cd migration/miniscript/chain && npm install)
./myswipl.sh -q migration/miniscript/chain.pl                  # every twin, on Tape
NETWORK=regtest ./myswipl.sh -q migration/miniscript/chain.pl -- cosigning_service
(export LE2_DIR="$PWD"; cd migration/miniscript/chain && npm run check-minsc)   # every Minsc link
```

`check-minsc` looks for the twins under `$LE2_DIR`, which defaults to a
`LogicalEnglish2` folder beside the repository; set it to the checkout.
It uses the Playwright of `editor/node_modules`.

The twins also run in LE2's core example suite (`testing/run_tests.sh le`);
the twelve load and run in about five seconds.

### File ▸ Open

`ms_import.pl` is the adapter that `le_import.pl` calls for `.miniscript`,
`.ms`, `.policy`, `.desc` and `.txt` files: one policy, Miniscript
expression or descriptor per line; `#` lines are comments (the one just
above a policy is its title); `name = role` lines name keys and hashes for
the whole file. The first policy is the program opened, each further one a
program of its own beside it (`<stem>_2.le`, …), each the same translation
as the catalogue's, except that rules are named `path_1`, `path_2`, … and
cite their line of the uploaded file (copied under `sources/` as
`<file>.txt`). A line that is not a policy (a bare word is not one) is kept
in the first program as a residue block with the parser's complaint. A file
with no policy at all is not claimed (`detect_miniscript/1`). When the
file's stem is the id of a catalogue twin and its policy is the same, the
recorded chain run of that twin is attached (`twin_chain_record/2` checks
the policy).

```prolog
ms_import:import_miniscript(+File, +OutDir, -imported(LEFile, Notes)).
ms_import:detect_miniscript(+File).
```

### File ▸ Export

`ms_export.pl` reads the rules concluding `the coin can be spent` by their
templates (signatures, preimages, the coin's age, lock times, counts over
keys or named conditions, `or` of the rules) into the policy language,
compiles it with sipa's compiler, writes the descriptor when the program
states the keys (`the public key of K is "…"`; `the hash function of H is
hash160`, and `the hash value of H is "…"` for a real hash), and links the
result to Minsc. A condition in another vocabulary, or an integrity
constraint, refuses the export with its line; the check runs before
anything is written (`check_miniscript/3`, `le_import`'s `export_check`).
A partial export is refused too: a policy without one of its paths can lock
the coin for good, and one without a condition lets the wrong party spend
it. In the LPS2 IDE the exporter is under Misc ▸ Export to another system….

### The twin's header

Each twin's header shows the source four ways, so a reader need not decode
a descriptor: verbatim (a descriptor longer than 100 characters cut into
lines of 100), laid out in its own notation (`miniscript:ms_layout/3`: a
node that fits in 64 columns stays on one line, `thresh(k,` and `multi(k,`
open their block), the legend, and the lifted policy in words with the
delays in blocks and approximate time. The cited excerpts under `sources/`
are plain text, one paragraph per line, which the source viewer shows
wrapped.

### Minsc and the chain

Minsc (`min.sc`, rust-miniscript in WebAssembly) takes the code in its link
(`https://min.sc/#c=<the code, URI-encoded>`). Each twin cites `the policy
in Minsc` with such a link: one variable per key or hash, named after its
role, holding the source's key (a descriptor key's `/<0;1>/*` as its receive
branch `/0/*`) or, where the source only names it, the chain run's test key.

Test keys are derived from the role names: the private key is
`sha256("LE Miniscript test key: <role>")` (`chain/ms_chain.cjs`), and each
test hash is the hash of a test preimage. Anyone can compute them, which is
why the links and the guide say never to fund such an address.

Tape (<https://tape.rewindbitcoin.com>) is RewindBitcoin's test chain, run
on one node and open to the public: regtest addresses, a faucet, an Esplora
API and an explorer, with a block about every ten minutes during the run.
The public signet and testnet faucets tried in September 2026 wanted a
login or a captcha; Tape's did not. Tape's page does not name its node
software; the refusals in the record are Bitcoin Core's
(`sendrawtransaction RPC error -26: non-BIP68-final`).

`chain.pl` takes each twin's satisfaction analysis (for each spending path,
all it needs, then each signature or preimage left out, and nothing at all)
as the material a spender has, and `chain/ms_chain.cjs` does what a wallet
does: it asks the Miniscript satisfier for a witness made of that material
(lock-free first), sets `nSequence` and `nLockTime` for the locks, signs
with the test keys, broadcasts, and records what the node says. When the
material makes no witness, it offers the path's witness with the missing
part left out (an empty signature, a wrong preimage), so the chain still
judges a transaction. One faucet coin per twin; each accepted spend pays
back to the policy, and the next attempt spends that.

`build.pl` writes each run into its twin as chain scenarios (the code and
older notes call them *chain-confirmed*: the chain's verdict, accepted or
refused, confirms the twin's answer; it is not a transaction confirmed in a
block), named after the rule the path satisfies (`chain_revocation`,
`chain_family_2_without_1`, …). The run of 14 September 2026 numbered its
attempts `path_<i>` in the analysis's order; `ms_chain:attempt_name/4`
renames them, and the citation keeps the run's own id. The `_without_<j>`
of a chain attempt counts only signatures and preimages, and the
analysis's counts every requirement including timelocks, so the two
`…_without_1` scenarios of one set can leave out different things; and
because material already sent is not sent again, a twin has fewer chain
scenarios than analysis scenarios (4 against 7 in `cosigning_service`). Each scenario has
the witness's signatures and preimages, the block of the coin and of the
spending transaction (the chain's next block), the lock time, and the
chain's verdict as the expectation, cited as `as stated in the Tape run of
2026-09-14 at transaction <txid>` (or `at the refusal of attempt …`, with
the node's reason as a comment).

The private regtest (`NETWORK=regtest`) runs the same attempts with one coin
each, given enough confirmations for every relative lock (up to 20,000
blocks): there the `older` paths are accepted. It is slower (mining 12,960
blocks takes about five minutes) and private, so it is a check rather than
the published run.

## The mapping

The mapping table, with examples, is in the guide:
[How Miniscript maps to Logical English](../../docs/user/integrations/miniscript.md#how-miniscript-maps-to-logical-english).
Points for a developer:

- The tests are the policy's own analysis. Each minimal satisfying set is a
  scenario named after the rule (top-level `or` branch) it satisfies
  (`ms_twin:named_sets/3`), with its near misses (one requirement removed: a
  signature or preimage missing, a delay one block or one second short, a
  lock time one below) and an empty witness. Every expected answer is
  computed by `miniscript:ms_eval/2`, never by the LE program.
- The flips are the key-loss analysis: `flip_now` and `flip_after_delays`
  (nothing signed), and for each key, up to six keys (`max_keyloss_keys/1`),
  `lost_the_<role>` with `flip_block`. Every expected change set is computed
  from the policy; LE's flips look at most three changes deep, and the
  expected sets say `[]` beyond that.
- At most 12 paths are analysed (`max_paths/1`): every one when there are
  few, else the first, the last and evenly between (`sample_paths/2`).
- The coin's age is a rule of the twin (`N = M - H`, then `N >= n`), not
  `lib/temporal`'s `block … is at least … blocks after …`, which compared an
  arithmetic expression that the reasoner did not then evaluate (see
  [History](#history)). `lib/temporal` is used for the lock-time kinds.
- An `after()` path also states consensus finality (`N < M`, the lock time
  below the spending block), and the evaluator treats a lock time that is
  not past as none.

## How it is checked

`test_miniscript.pl` (22 tests, all passing on 8 December 2026) checks the
parser, the lifting and the semantics; that each LE program and the
evaluator agree on every combination of signatures and preimages, before
and after the delays; that exporting each twin gives back the source's
policy (the same spending paths, keys and hashes by role, locks and hash
functions); and that each `sources/<id>.policy`, opened again through File ▸
Open, gives a program with the same policy.

In LE2's example suite run of 7 December 2026, all 361 expectations of the
twelve twins passed: 271 from the analysis (computed by the evaluator) and
90 from the Tape run of 14 September 2026, in which the node accepted 16
spends and refused 74. Every program loads with no errors, and its
quotations are found in the cited texts. The only warnings are the
verifier's `rule_without_variables` on single-signature paths, which are
propositional by nature.

| Twin | Source | Keys | Satisfying sets | Scenarios | Flips | Analysis expectations | Chain verdicts | Ledger (enc/approx/residue) |
|---|---|---|---|---|---|---|---|---|
| `core_2of3_multisig` | Bitcoin Core `doc/descriptors.md` | 3 | 3 | 15 | 5 | 18 | 7 | 7/1/0 |
| `liana_recovery` | Liana `doc/RECOVER.md` (a real descriptor) | 2 | 2 | 10 | 4 | 12 | 3 | 10/1/0 |
| `liana_inheritance` | Liana README (prose → policy) | 5 | 5 | 25 | 7 | 30 | 9 | 9/5/0 |
| `cosigning_service` | sipa's Miniscript page (2FA service) | 2 | 2 | 11 | 3 | 12 | 4 | 5/1/0 |
| `decaying_multisig` | sipa: 3-of-3 → 2-of-3 after 90 days | 3 | 4 | 22 | 5 | 25 | 8 | 6/1/0 |
| `halving_decay` | Bitcoin Core: 4-of-4 decaying at each halving | 4 | 35 (13 sampled) | 72 | 6 | 76 | 16 | 13/1/0 |
| `bolt3_to_local` | sipa: BOLT #3 to_local | 2 | 2 | 10 | 4 | 12 | 3 | 5/1/0 |
| `bolt3_offered_htlc` | sipa: BOLT #3 offered HTLC | 3 | 3 | 14 | 5 | 17 | 7 | 6/1/0 |
| `bolt3_received_htlc` | sipa: BOLT #3 received HTLC | 3 | 3 | 15 | 5 | 18 | 7 | 7/1/0 |
| `hash_threshold` | Bitcoin Core Miniscript test vector (thresh + sha256 + hash160) | 1 | 3 | 13 | 3 | 14 | none | 9/1/0 |
| `liquid_federation` | Bitcoin Core wallet test (time-based `older`) | 8 | 4 | 21 | 2 | 21 | 13 | 20/1/0 |
| `revault_unvault` | Bitcoin Core wallet test (`andor`, `multi`, `after`) | 10 | 2 | 16 | 2 | 16 | 13 | 20/1/0 |

The Scenarios and Flips columns count the analysis's scenarios and flip
expectations as built on 13 September 2026, before the chain scenarios
were added.

On Tape every accepted spend is of a path without a lock (`nLockTime` 0, an
`nSequence` that sets no relative lock): *accepted* is the node taking the
transaction into its mempool, the run does not wait for a block, and every
coin was still unconfirmed when it was spent. Every path with `older` or
`after` is checked there by its refusal. The refusals are by script failure
(a missing signature: *Script failed an OP_CHECKSIGVERIFY operation*,
*Signature must be zero for failed CHECK*; a wrong preimage:
*OP_EQUALVERIFY*), by BIP 68 (*non-BIP68-final*: the coin too young for
`older`) or by BIP 65/113 (*non-final*: a lock time not yet past).
`hash_threshold` has no run: its Miniscript is not sane (a path without a
signature), and the wallet libraries refuse to build it. `check_minsc.cjs`
opens all twelve Minsc links: eleven compile to a descriptor and a testnet
address; for `hash_threshold` Minsc answers *"Top Level script is not safe
on some spendpath"*, a verdict on the policy (Bitcoin Core's test vector is
deliberately so), not on the link.

Key-loss findings the flips make explicit: in `cosigning_service` the user's
key is indispensable (no path without it); losing the service, the primary
key (Liana), the wallet manager, the revocation key, any key of the two
decaying multisigs, any functionary or any stakeholder leaves the coin
spendable only after the delays; in the 2-of-3 and the HTLCs losing one key
changes nothing.

## What is not translated

- Simplicity, and Script that is not Miniscript (a raw `OP_IF …
  OP_CHECKSIGADD` script must first be decompiled to Miniscript).
- The witness itself: sizes, fees, malleability, fragment choice. Out of
  the twin by design: one approximated ledger entry, *the Script encoding*.
- Transaction fields other than `nLockTime`: the twin has no `nSequence`,
  transaction version or disable flag, so `older()` is the coin's age only,
  and the `nSequence` < `0xffffffff` that `after()` needs is not checked.
- Miniscript's type system is not re-checked, except for the two consensus
  warnings of `ms_lock_warnings/2`: bits of `older(n)` that BIP 68 ignores,
  and a path that mixes lock kinds.
- The bounds above: 12 paths, six keys for key-loss scenarios, three changes
  per flip.

## Licences

- Pieter Wuille, Andrew Poelstra, Sanket Kanjalkar, *Miniscript*,
  <https://bitcoin.sipa.be/miniscript/>: the policy examples. The page and
  its repository (<https://github.com/sipa/miniscript>) state no licence for
  the page's text (checked 24 November 2026), so the page is not copied
  here. `sources/sipa_miniscript.txt` quotes, with attribution, only the
  page's example policies: the title of each example link, followed by the
  policy that the link loads. The authors of the page keep all rights.
  `sources/extract_sipa.py` writes that file from a copy of the page that
  you save yourself (into `.cache/`, which git ignores).
- BIP 379, *Miniscript*, <https://github.com/bitcoin/bips/blob/master/bip-0379.md>:
  the semantics the lifting follows.
- Bitcoin Core (MIT): `doc/descriptors.md`, `src/test/miniscript_tests.cpp`,
  `test/functional/wallet_miniscript.py` (the f-strings with their keys
  substituted, in `core_wallet_policies.pl`), with `COPYING`.
- Liana (BSD-3-Clause): `README.md` (About) and `doc/RECOVER.md`, with
  `LICENCE`.
- The twins and this translator: Apache License 2.0.

## History

*13 September 2026.* First version: the parser for the policy language,
Miniscript (all BIP 379 fragments and wrappers) and `wsh`/`sh`/`tr`
descriptors, the lifting, and twins written through the shared writer and
ledger: one labelled, cited rule per spending path, thresholds as count
aggregates, timelocks via the coin's age and `lib/temporal`'s lock-time
kinds. Twelve real policies: 271 of 271 expectations, 0 load errors.

Two problems in LE2's core were found and reported, and have since been
fixed there:

1. `le_writer`: scenario lines vanished with an `at` locator.
   `write_scenario/4` bound the locator to the variable later used for the
   lines, so the scenario was written empty. Until the fix, the twins put
   the path each satisfaction scenario comes from in a comment rather than
   in the header (`as stated in the satisfaction analysis of the policy`).
   Since 9 December 2026 the path is the header's locator (`… at spending
   path revocation:`), and the comment says only what the path needs.
2. Comparisons with an arithmetic operand were not evaluated:
   `reasoner:le_compare/3` compared anything but two numbers by the
   standard order of terms, so `H - F >= 1008` was always true, and with it
   `lib/temporal`'s `block *a height* is at least *a number* blocks after
   block *a first height*`. The reasoner now evaluates such an operand
   (`le_compare_operand/2`).

*14 September 2026.* The Tape run. The first run disagreed with the twins
on 15 attempts (14 in `halving_decay`, 1 in `revault_unvault`): spends whose
material meets an `after()` path, refused as *non-final*. BIP 379 reads
`after(t)` as "the lock time is at least t", and so did the twins and the
evaluator; consensus also wants the lock time past. The twins now state
that condition, and the evaluator treats a lock time that is not past as
none. The satisfaction analysis puts its spends after their lock times, so
its expectations did not change. The 90 chain verdicts were added to the
twins as scenarios.

*Liana inheritance.* The README gives the configuration in words ("any 2
keys from the owner's spouse and two kids (after 1 year)"); the policy, and
the conversion of 1 year and 15 months at 144 blocks a day, are ours, and
the four elements concerned are approximated in its ledger, each path citing
its own line of the README. The fifteen months were first written
`older(65664)`, which a role-play review caught (an AI agent reading as a
Miniscript expert; the review is not published, and no Miniscript
developer took part): BIP 68 reads only the low 16 bits of a relative lock,
so consensus reads 65664 as 128 blocks, and the longest relative lock is
65535 blocks (about 455 days, one day short of the README's 1 year and 3
months). The policy is now `older(65535)`, run again on Tape, and the
translator warns whenever a policy writes what consensus reads otherwise
(`ms_lock_warnings/2`), in the program's header, its ledger and File ▸
Open's notes.

*16 September 2026.* Scenarios named after the rules they satisfy, rather
than numbered in the analysis's order; the twins rebuilt.

*8 December 2026.* README reorganised; a twin rebuilt from the catalogue
was identical to the published `cosigning_service.le`. The copies of
`lib/temporal` in the twin folders are older than LE2's current library,
which only matters if a twin is edited to use the newer templates.
- **9 December 2026** (MigrationsRenewalPlan, wave A). The spending path a
  scenario comes from is the header's locator (`… at spending path
  revocation:`); the comment that opens the scenario says only what the path
  needs. The twins were rebuilt with LE2's current `lib/temporal`; every
  expectation passes, as before.

