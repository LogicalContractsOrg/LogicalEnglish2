# Bitcoin Miniscript and Logical English

*Kind: migration guide · Audience: Bitcoin developers and wallet engineers who write Miniscript · Status: current (checked 2026-12-08)*

This guide is for developers who write spending policies in the Miniscript
policy language, in Miniscript or as output descriptors, and who want to
state, test and explain those policies in Logical English (LE). It assumes
BIP 379, the policy compiler, Bitcoin Script and the timelock BIPs, and
explains only the Logical English side. The importer reads a file of
policies, Miniscript expressions or descriptors and writes, for each policy,
a *twin*: one cited rule per *spending path* (in this guide, a branch of
the policy's top-level `or`), one scenario per minimal satisfying set and
per near miss, a key-loss analysis and a ledger. The exporter does
the reverse for any program in the same vocabulary, and writes the policy,
the Miniscript that sipa's C++ policy compiler makes of it, the
descriptor when the program states the keys, and a link to the Minsc
playground. Script-level properties (witness size, fees, malleability, the
choice of fragments), Simplicity and Script that is not Miniscript are out
of scope; see [What is not translated](#what-is-not-translated). The words
*twin*, *ledger* and *residue block* are defined in
[the ideas you will meet](index.md#the-ideas-you-will-meet).

## Contents

- [At a glance](#at-a-glance)
- [A small example](#a-small-example)
- [Try it](#try-it)
- [How Miniscript maps to Logical English](#how-miniscript-maps-to-logical-english)
- [Differences in meaning](#differences-in-meaning)
- [What is not translated](#what-is-not-translated)
- [Back to Miniscript](#back-to-miniscript)
- [How the translation was checked](#how-the-translation-was-checked)
- [The published twins](#the-published-twins)
- [See also](#see-also)

## At a glance

| | |
|---|---|
| Reads | `.miniscript`, `.ms`, `.policy`, `.desc` and `.txt` files with one policy, Miniscript expression or descriptor per line: `wsh(…)`, `sh(…)`, `tr(K,{…})`, key origins, `/<0;1>/*` paths and checksums included |
| Writes | one LE program per policy, its ledger, and the uploaded file in `sources/` |
| Back to Miniscript | **File ▸ Export to Another System… ▸ Bitcoin Miniscript policy (with its Miniscript and a Minsc link)**: a `.policy` file with the policy, the P2WSH Miniscript, the descriptor when the program states every key, and a Minsc link |
| Needs | Nothing outside Logical English 2 to read a policy. The compilation to Miniscript and the Minsc link need Node.js and the packages of `migration/miniscript/chain/` (`@bitcoinerlab/miniscript-policies`, sipa's C++ policy compiler built to WebAssembly); without them the export writes the policy alone |
| Checked against | an evaluator of the policy written from BIP 379's semantics, plus transaction finality for `after()`; for eleven twins, a recorded run on the Tape test chain (14 September 2026), in which only lock-free paths could be accepted, so every timelocked path was checked on chain by its refusal alone |
| Result | 361 of 361 expectations in 12 twins: 271 against the evaluator, 90 against the chain, which accepted 16 transactions and refused 74. Details in [How the translation was checked](#how-the-translation-was-checked) |
| Twins | `examples/migration/miniscript/`: twelve policies from the Miniscript page, Bitcoin Core and Liana |
| Licence of the twins | Apache-2.0; the copied Bitcoin Core files are MIT, the Liana files BSD-3-Clause |

The LPS2 IDE offers the same importer under **File ▸ Open…** and the same
exporter under **Misc ▸ Export to another system…**.

## A small example

The Miniscript page's two-factor example is a user and a co-signing
service, with the user alone after about 90 days. This is the whole file
that the published twin was built from, in the form that **File ▸ Open…**
reads. Lines that start with `#` are comments, and the one immediately
above a policy is its title. A `name = role` line names a key or a hash for
every policy of the file. The comment block at the top is what the
exporter writes: sipa's compilation and a Minsc link.

<!-- from: examples/migration/miniscript/cosigning_service/sources/cosigning_service.policy -->
```
# The spending policy of the Logical English twin cosigning_service.
#
# source: the Miniscript page
#         https://bitcoin.sipa.be/miniscript/
#
# sipa's compiler (P2WSH) makes it the Miniscript:
#     and_v(v:pk(key_user),or_d(pk(key_service),older(12960)))
# try it in Minsc (policy -> Miniscript -> Script -> address, in the browser):
#     https://min.sc/#c=//%20A%20user%20and%20a%20co-signing%20service,%20the%20user%20alone%20after%2090%20days%0A//%20The%20Logical%20English%20twin's%20policy%20(the%20Miniscript%20translator%20of%20Logical%20English).%0A$user%20=%20034717e21c064758996df901f1d7a39c9e348a42972c9fc948fc84403d7710d1cb;%20%20%20//%20the%20user%20(a%20test%20key:%20the%20source%20names%20no%20key)%0A$cosigning_service%20=%20020191eb77be97634004cb0fa44285d455ae325456cbe3288406b2576c316e5f53;%20%20%20//%20the%20cosigning%20service%20(a%20test%20key:%20the%20source%20names%20no%20key)%0A%0Aand(pk($user),or(pk($cosigning_service),older(12960)))%0A
#
# File > Open in the Logical English editor translates this file into the twin.

key_user = the user
key_service = the cosigning service

# A user and a co-signing service, the user alone after 90 days
and(pk(key_user),or(99@pk(key_service),older(12960)))
```

The twin opens with a comment that shows the source four ways: as written,
laid out with each key and hash replaced by its role, the legend, and the
lifted policy in words, with each delay in blocks and in approximate time.

<!-- from: examples/migration/miniscript/cosigning_service/cosigning_service.le lines 10-30 -->
```le
% The source, as written:
%     and(pk(key_user),or(99@pk(key_service),older(12960)))
%
% The source, laid out (keys and hashes by their role, <like this>):
%     and(
%       pk(<the user>),
%       or(99@pk(<the cosigning service>),older(12960)))
%
% The legend (role <- key or hash as written in the source):
%     the user              <- key_user
%     the cosigning service <- key_service
%
% What it says (the spending policy, by BIP 379's semantics):
%     all of these:
%       a signature by the user
%       any one of these:
%         a signature by the cosigning service
%         the coin at least 12960 blocks old (about 90 days; older(12960))
%
% The weights (like 99@) guide sipa's compiler towards the likelier paths;
% they do not change who can spend, and the twin leaves them out.
```

The rest of the twin follows in five parts. Lines 1-9 (the title and the
source) and 31-41 (a pointer to the Minsc link, and the legal disclaimer)
are left out.
First, the templates, the documents the rules cite, and the rules.
A *template* is a sentence pattern with places for values (`*a key*`).
`; scenario element` marks a template whose sentences come only from a
*scenario*, the named set of facts that describes one spending attempt, so
the witness and the block heights are the inputs of the program.

<!-- from: examples/migration/miniscript/cosigning_service/cosigning_service.le lines 43-58 -->
```le
the target language is: prolog.

the knowledge base cosigning_service includes these resources:
    temporal.

the templates are:
    the coin can be spent.
    the coin was confirmed in block *a height*; scenario element.
    the spending transaction is in block *a height*; scenario element.
    the coin has been confirmed for *a number* blocks.
    the witness contains a signature by *a key*; scenario element.

the knowledge base cosigning_service includes:

the Miniscript page is published at "https://bitcoin.sipa.be/miniscript/".
the text of the Miniscript page is at "sources/sipa_miniscript.txt".
```

Line 60 states the Minsc link of the policy file above as `the policy in
Minsc`.

<!-- from: examples/migration/miniscript/cosigning_service/cosigning_service.le lines 62-79 -->
```le
the Tape run of 2026-09-14 is published at "https://tape.rewindbitcoin.com/explorer/address/bcrt1qxdrkevkr3cgmghvwqsmhyv90ftm7gnr28tc3qq4pj3zg7upmemrqlxts62".
the text of the Tape run of 2026-09-14 is at "sources/cosigning_service.chain.json".

% The spending paths of the policy.
rule user_and_service with provenance the Miniscript page,
        confer "A user and a 2FA service need to sign off, but after 90 days the user alone is enough":
the coin can be spent if
    the witness contains a signature by the user
    and the witness contains a signature by the cosigning service
        or the coin has been confirmed for a number N blocks
            and N >= 12960.

% The age of the coin, which the relative timelocks (older) measure.
rule coin_age_in_blocks:
the coin has been confirmed for a number N blocks if
    the coin was confirmed in block a height H
    and the spending transaction is in block a height M
    and N = M - H.
```

Logical English groups conditions by indentation. The `or` line is
indented below the line it is an alternative to, so the rule reads
*signature by the user* and (*signature by the cosigning service* or
*coin at least 12960 blocks old*), which is
`and(pk(key_user),or(pk(key_service),older(12960)))`; see
[the language reference, §4](../reference/language.md#4-logical-operators).

Second, the satisfaction analysis. Each minimal satisfying set of the policy
is a scenario that meets exactly its requirements, named after the rule it
satisfies (`user_and_service_1`, `user_and_service_2`, because the rule's
`or` can be met in two ways). Each set also gives its near misses, with one
requirement removed (`…_without_1`): a signature left out, or the spend one
block before the relative timelock expires. A last scenario has an empty
witness. Every expected answer comes from the evaluator, not from the
program. (The header of each scenario says *spending path* for the minimal
satisfying set, and the comment that opens it lists what the set needs;
this guide keeps the term *spending path* for the rule.)

<!-- from: examples/migration/miniscript/cosigning_service/cosigning_service.le lines 81-127 -->
```le
scenario user_and_service_1 is, as stated in the satisfaction analysis of the policy at spending path user_and_service_1:
    % the path needs: a coin 12960 blocks old, a signature by the user
    the witness contains a signature by the user.
    the coin was confirmed in block 850000.
    the spending transaction is in block 862960.
    spendable expects answers ["the coin can be spent"].

scenario user_and_service_1_without_1 is, as stated in the satisfaction analysis of the policy at spending path user_and_service_1 without requirement 1:
    % the path needs: a coin 12960 blocks old, a signature by the user
    the witness contains a signature by the user.
    the coin was confirmed in block 850000.
    the spending transaction is in block 862959.
    spendable expects answers [].

scenario user_and_service_1_without_2 is, as stated in the satisfaction analysis of the policy at spending path user_and_service_1 without requirement 2:
    % the path needs: a coin 12960 blocks old, a signature by the user
    the coin was confirmed in block 850000.
    the spending transaction is in block 862960.
    spendable expects answers [].

scenario user_and_service_2 is, as stated in the satisfaction analysis of the policy at spending path user_and_service_2:
    % the path needs: a signature by the cosigning service, a signature by the user
    the witness contains a signature by the cosigning service.
    the witness contains a signature by the user.
    the coin was confirmed in block 850000.
    the spending transaction is in block 850000.
    spendable expects answers ["the coin can be spent"].

scenario user_and_service_2_without_1 is, as stated in the satisfaction analysis of the policy at spending path user_and_service_2 without requirement 1:
    % the path needs: a signature by the cosigning service, a signature by the user
    the witness contains a signature by the user.
    the coin was confirmed in block 850000.
    the spending transaction is in block 850000.
    spendable expects answers [].

scenario user_and_service_2_without_2 is, as stated in the satisfaction analysis of the policy at spending path user_and_service_2 without requirement 2:
    % the path needs: a signature by the cosigning service, a signature by the user
    the witness contains a signature by the cosigning service.
    the coin was confirmed in block 850000.
    the spending transaction is in block 850000.
    spendable expects answers [].

scenario no_witness is, as stated in the satisfaction analysis of the policy:
    % an empty witness
    the coin was confirmed in block 850000.
    the spending transaction is in block 850000.
    spendable expects answers [].
```

Third, the key-loss analysis, written with *flip queries*: a flip query
asks for the smallest changes to a scenario that would change its answer
([language reference §17.7](../reference/language.md#177-flip-queries-which-minimal-change-flips-the-outcome)).
`flip_now` and `flip_after_delays` start with nothing signed and ask for the
minimal sets of signatures and preimages that spend the coin, before any
timelock expires and after every one has. `lost_the_<role>` gives
everything except that key's signature, after the delays. If the coin can
still be spent, `flip_block` lists the smallest removals that would then
stop the spend, which are the keys and timelock facts that become
indispensable once that key is lost.

<!-- from: examples/migration/miniscript/cosigning_service/cosigning_service.le lines 129-154 -->
```le
scenario flip_now is, as stated in the flip analysis of the policy:
    % nothing signed, no delay passed
    the coin was confirmed in block 850000.
    the spending transaction is in block 850000.
    flip_spend expects changes [["add: the witness contains a signature by the cosigning service", "add: the witness contains a signature by the user"]].

scenario flip_after_delays is, as stated in the flip analysis of the policy:
    % nothing signed, every delay passed
    the coin was confirmed in block 850000.
    the spending transaction is in block 862960.
    flip_spend expects changes [["add: the witness contains a signature by the user"]].

scenario lost_the_user is, as stated in the flip analysis of the policy:
    % the key of the user lost, everything else given
    the witness contains a signature by the cosigning service.
    the coin was confirmed in block 850000.
    the spending transaction is in block 862960.
    spendable expects answers [].

scenario lost_the_cosigning_service is, as stated in the flip analysis of the policy:
    % the key of the cosigning service lost, everything else given
    the witness contains a signature by the user.
    the coin was confirmed in block 850000.
    the spending transaction is in block 862960.
    spendable expects answers ["the coin can be spent"].
    flip_block expects changes [["remove: the coin was confirmed in block 850000"], ["remove: the spending transaction is in block 862960"], ["remove: the witness contains a signature by the user"]].
```

Fourth, the recorded run on the Tape test chain, with the node's verdict
as the expected answer. The run does not replay the scenarios above. For
each minimal satisfying set it broadcast the full set of signatures and
preimages, then the set with each signature or preimage left out in turn,
and finally an empty witness; the wallet code set `nSequence` and
`nLockTime` as the set requires, and a set of material already sent was not
sent again. The numbering therefore differs: `chain_user_and_service_1_without_1`
leaves out the user's signature, whereas the analysis's
`user_and_service_1_without_1` leaves out the timelock. Here 4 transactions
were sent: the user's signature with `nSequence` 12960 and no signature at
all (both `non-BIP68-final`, since the coin was unconfirmed), both
signatures (accepted), and the service's signature alone (refused by
`OP_CHECKSIGVERIFY`). An accepted spend cites its transaction; a refusal
cites the run's attempt id and gives the reject reason in a comment.

<!-- from: examples/migration/miniscript/cosigning_service/cosigning_service.le lines 156-182 -->
```le
scenario chain_user_and_service_1 is, as stated in the Tape run of 2026-09-14 at the refusal of attempt path_1:
    % the chain refused the spend: non-BIP68-final
    the witness contains a signature by the user.
    the coin was confirmed in block 122322.
    the spending transaction is in block 122322.
    spendable expects answers [].

scenario chain_user_and_service_1_without_1 is, as stated in the Tape run of 2026-09-14 at the refusal of attempt path_1_without_1:
    % the chain refused the spend: non-BIP68-final
    the coin was confirmed in block 122322.
    the spending transaction is in block 122322.
    spendable expects answers [].

scenario chain_user_and_service_2 is, as stated in the Tape run of 2026-09-14 at transaction 8e0328ac9360be92f3eee9f19c788fad8a1bad579949bf9d7bf037a2f72b66f5:
    % the chain accepted the spend: transaction 8e0328ac9360be92f3eee9f19c788fad8a1bad579949bf9d7bf037a2f72b66f5
    the witness contains a signature by the cosigning service.
    the witness contains a signature by the user.
    the coin was confirmed in block 122322.
    the spending transaction is in block 122322.
    spendable expects answers ["the coin can be spent"].

scenario chain_user_and_service_2_without_2 is, as stated in the Tape run of 2026-09-14 at the refusal of attempt path_2_without_2:
    % the chain refused the spend: mempool-script-verify-flag-failed (Script failed an OP_CHECKSIGVERIFY operation)
    the witness contains a signature by the cosigning service.
    the coin was confirmed in block 122322.
    the spending transaction is in block 122322.
    spendable expects answers [].
```

Fifth, the three queries and a *view*, a section that says how a screen
shows the program to the people who use it
([language reference §17.10](../reference/language.md#1710-views-how-a-screen-shows-a-program)).
The view `custody explainer` shows the witness and the timelock facts of a
case, whether the coin can be spent, with reasons and citations, and a flip
button that keeps the block heights, so that its answers are in keys and
preimages only.

<!-- from: examples/migration/miniscript/cosigning_service/cosigning_service.le lines 184-208 -->
```le
query spendable is:
    the coin can be spent.

query flip_spend is:
    which minimal change to the scenario makes it the case that
        the coin can be spent.

query flip_block is:
    which minimal change to the scenario makes it the case that
        it is not the case that the coin can be spent.

the view custody explainer is:
    the title is "Who can spend this coin: A user and a co-signing service, the user alone after 90 days".
    the case is a scenario, with the documents it is stated in.
    the facts about "the witness" are
        the witness contains a signature by a key.
    the facts about "the timelocks" are
        the coin was confirmed in block a height,
        the spending transaction is in block a height.
    the result is whether the coin can be spent.
    the result shows its reasons.
    the result shows its citations.
    the result can be flipped, as "What would let this coin be spent?".
    the flip keeps the coin was confirmed in block a height,
        the spending transaction is in block a height.
```

Run the query `spendable` on the scenario `user_and_service_1`, and the
answer is *the coin can be spent*, from the rule `user_and_service`. Its
explanation, here in outline (the editor shows the same steps as a tree),
reaches the relative timelock through the coin's age:

```
the coin can be spent
    the witness contains a signature by the user, as stated in the satisfaction analysis of the policy
    the coin has been confirmed for 12960 blocks
        the coin was confirmed in block 850000, as stated in the satisfaction analysis of the policy
        the spending transaction is in block 862960, as stated in the satisfaction analysis of the policy
        12960 = 862960-850000
    12960 is greater than or equal to 12960
```

On `lost_the_user` the query has no answer, and the explanation of why not
stops at the first condition of the rule, *the witness contains a signature
by the user*: no satisfying set avoids the user's key. On
`lost_the_cosigning_service` the coin can still be spent, and the three
one-fact removals of `flip_block` say that the user's signature and the
coin's age are then both indispensable.

What the translator made of each part:

- The keys became roles from the legend (`the user`); a key without a role
  would be `key A`, `key B`, … The policy's top-level `or` has one branch,
  the whole policy, so there is one spending path and one labelled rule,
  which cites the Miniscript page and quotes its description of the
  example. The rule has two minimal satisfying sets, hence two scenarios.
- `older(12960)` became a condition on the coin's age, which the rule
  `coin_age_in_blocks` computes from two block heights that a scenario states.
  The weight `99@` is gone from the rules; the header and the ledger say so.
- The ledger has six rows: five *encoded* (the two keys, the spending path,
  the timelock, the weight) and one *approximated*, *the Script encoding*,
  for everything below the policy level.

## Try it

On the hosted service the translators are available to every signed-in
visitor. To open a
file of your own:

1. Select **File ▸ Open…** (or **File ▸ Import from Another System…**).
2. Choose a file of policies, one per line, in the form shown above.
3. Read the note below the menu bar. For the file above it reads
   "cosigning_service: 5 ledger elements encoded, 1 approximated, 0 residue;
   0 writer errors; the policy's own analysis: 16 tests pass, 0 fail,
   0 errors." The note starts with a WARNING when consensus reads a lock
   differently from how it is written (see
   [Differences in meaning](#differences-in-meaning)).
4. Select **Misc ▸ Run the Program's Tests…** to run every scenario.
5. Select **Misc ▸ Open Executive View**, the page that runs a program for
   its users without showing its text, and choose `custody explainer` in
   the **Views:** strip.
6. Select **File ▸ Show the Original…** to see the uploaded file, or
   **File ▸ Show the Ledger…** to see the ledger.

The first policy of the file is the program that opens; each further policy
is a program of its own beside it (`<name>_2`, `<name>_3`, …), and the note
names them. A program opened this way names its rules `path_1`, `path_2`,
… and cites the line of the file; the published twins have rule names and
citations chosen when they were built. To try the example instead, open
[`cosigning_service`](https://le2.logicalcontracts.com/editor/index.html?example=migration/miniscript/cosigning_service/cosigning_service)
from the examples, choose the scenario `user_and_service_1` and the query
`spendable`, and click **Query** (the scenario and query lists are described
in [the editor guide](../guide/editor.md)). In a checkout of LE2, the same
tests run from the repository root with:

```sh
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/miniscript/cosigning_service/cosigning_service.le', R), print_test_result(R), halt."
```

## How Miniscript maps to Logical English

The mapping follows BIP 379's semantics column: two expressions with the
same policy give the same program. *Role* is the name the legend gives a
key or hash.

| Policy or Miniscript | Logical English | Note |
|---|---|---|
| `pk(K)`, `pkh(K)`, `pk_k`, `pk_h`, `c:` | `the witness contains a signature by <role>` | a scenario element |
| `sha256(H)`, `hash256`, `ripemd160`, `hash160` | `the witness reveals the preimage of <role>`, and a fact `the hash function of <role> is hash160` for any function but SHA-256 | a hash with a real value also gets `the hash value of <role> is "…"` |
| `older(n)`, blocks | `the coin has been confirmed for a number N blocks and N >= n`, the age from `the coin was confirmed in block H` and `the spending transaction is in block M` | the coin's age only: see [Differences in meaning](#differences-in-meaning) |
| `older(n)` with the BIP 68 type flag | `the coin has been confirmed for a number N seconds and N >= 512 × (n & 0xffff)`, the age from `the coin was confirmed at the time T` and `the spending transaction is at the time M` | |
| `after(t)`, `t` < 500,000,000 | `the spending transaction has the lock time a number N`, `the lock time N is a block height`, `N >= t`, and `the spending transaction is in block a height H and N < H` | see [Timelocks](#timelocks) |
| `after(t)`, `t` ≥ 500,000,000 | the same with `the lock time N is a time` and `the spending transaction is at the time a time M and N < M` | state the median time past as M |
| `and`, `and_v`, `and_b`, `and_n` | `and` | |
| `or`, `or_b`, `or_c`, `or_d`, `or_i` | `or`; at top level, one labelled rule per branch | |
| `andor(X,Y,Z)` | `(X and Y) or Z` | |
| `thresh(k, …)` over keys, `multi` (P2WSH), `multi_a` (tapscript), and the descriptor `sortedmulti` | a count over the keys, `and N >= k` | see [Thresholds](#thresholds) |
| `thresh(k, …)` over other conditions | the same count over named conditions, each with a rule of its own | |
| the descriptor `tr(K, {…})` | `K`'s signature, or any leaf | the export writes this as `or(pk(K), …)` compiled for P2WSH: the internal key becomes an ordinary branch |
| a real key (`[fingerprint/path]xpub…/<0;1>/*`, a hex key) | `the public key of <role> is "…"` | read back by the exporter for the descriptor |
| wrappers `a s c d v j n t l u`, `wsh`, `sh`, weights `9@` | nothing in the rules | each is a ledger row; none changes who can spend |
| witness size, fees, malleability, the choice of fragments | nothing | one *approximated* ledger row, *the Script encoding* |

### Timelocks

An `after()` path states the script condition of BIP 379, `nLockTime` ≥ `t`
of the same kind, and adds the transaction finality rule (`IsFinalTx`, older
than BIP 65; BIP 113 made the time reference the median time past): the
lock time is below the height, or the median time past, of the block that
includes the transaction. `the lock time N is a block height` is not a fact
that a scenario states: the included `temporal` library derives it from N
(below 500,000,000), so a lock time of the other kind never meets the
condition. This rule of the Revault unvault twin is `after(424242)` with six
signatures:

<!-- from: examples/migration/miniscript/revault_unvault/revault_unvault.le lines 114-127 -->
```le
rule managers with provenance the Bitcoin Core wallet Miniscript tests,
        confer "A Revault Unvault policy with the older() replaced by an after()":
the coin can be spent if
    the witness contains a signature by manager 1
    and the witness contains a signature by manager 2
    and the witness contains a signature by cosigning server 1
    and the witness contains a signature by cosigning server 2
    and the witness contains a signature by cosigning server 3
    and the witness contains a signature by cosigning server 4
    and the spending transaction has the lock time a number N
    and the lock time N is a block height
    and N >= 424242
    and the spending transaction is in block a height H
    and N < H.
```

The satisfaction analysis puts the coin at block
850000 and each spend just after its delays; the heights are examples, and
the chain scenarios use the heights of the Tape run.

### Thresholds

`multi(2,A,B,C)` in a descriptor of Bitcoin Core's documentation becomes a
count of the signatures from a list of keys. A threshold whose members are
not all keys counts *named conditions* (`the signature of key 1`, `the
delay of 12960 blocks`, …), each defined by a rule of its own.

<!-- from: examples/migration/miniscript/core_2of3_multisig/core_2of3_multisig.le lines 66-72 -->
```le
rule two_of_three with provenance the Bitcoin Core descriptor documentation,
        confer "describes a P2WSH *2-of-3* multisig output with keys in the specified order":
the coin can be spent if
    a number N is the count of each K such that
        a key K is in [cosigner A, cosigner B, cosigner C]
        and the witness contains a signature by K
    and N >= 2.
```

## Differences in meaning

- The twin is the policy, not the Script. Two Miniscripts with the same
  semantics give the same twin, and nothing in it depends on witness size,
  fees, malleability, resource limits or the preimage length that the hash
  fragments require.
- `after(t)` adds transaction finality to BIP 379's script condition, as
  described in [Timelocks](#timelocks).
- The two timelocks are modelled at different levels. `after()` reads the
  transaction's `nLockTime`. `older()` reads only the coin's age: the twin
  has no `nSequence`, no transaction version, and no disable flag, so it
  assumes a spender sets `nSequence` ≥ `n` in a version 2 transaction.
  Likewise it does not check that `nSequence` is below `0xffffffff`, which
  `after()` needs.
- The twin states the lock that consensus enforces: `older(65664)` is 128
  blocks on chain, and the twin says `N >= 128`. The importer reports such
  a lock in a WARNING (in the note, the program's header comment and the
  ledger); the exporter writes the policy back as written.
- Time locks compare the times that a scenario states; state the median
  time past.
- A path that mixes lock kinds is reported by the importer (BIP 379's
  timelock mixing); Miniscript's type system is not otherwise checked.

## What is not translated

The importer does not read Simplicity, or Script that is not Miniscript:
decompile such a script to Miniscript first. A line of the file that is not
a policy, a Miniscript expression or a descriptor (a bare word, for
example) becomes a residue block in the first program, with the parser's
error message, and the ledger counts it as residue. A file in which no line
is a policy is not read as Miniscript. Because other importers also read
`.txt`, give your file the extension `.policy` to be sure it is read as
Miniscript.

The analysis has bounds. A policy with more than 12 minimal satisfying sets
gets scenarios for 12 of them: the first, the last, and others evenly
between (`halving_decay` has 35 and gets 13). Key-loss scenarios are written
for policies of at most six keys. A flip query looks at most three changes
deep, and an expected change set that would need more is `[]`. A flip of
`flip_block` can propose to remove a block fact
(`remove: the coin was confirmed in block 850000`); this is true, but no key
holder can bring it about, which is why the view's flip keeps the heights.

## Back to Miniscript

The exporter reads the rules that conclude `the coin can be spent` by their
templates, so a program need not be a twin: you can write a spending
policy in Logical English, test and explain it there, and export it. This
program has two paths, Alice with the preimage of a secret, or Bob alone,
and two scenarios that test it:

<!-- from: examples/migration/miniscript/written_in_le/hash_or_key.le -->
```le
% A spending policy written in Logical English, to be exported as a Bitcoin
% Miniscript policy (File > Export to Another System...): Alice with the
% preimage of a secret, or Bob alone. See docs/user/integrations/miniscript.md.

the target language is: prolog.

the templates are:
    the coin can be spent.
    the witness contains a signature by *a key*; scenario element.
    the witness reveals the preimage of *a hash*; scenario element.

the knowledge base hash_or_key includes:

the coin can be spent if
    the witness contains a signature by alice
    and the witness reveals the preimage of the secret.

the coin can be spent if
    the witness contains a signature by bob.

scenario alice_with_the_secret is:
    the witness contains a signature by alice.
    the witness reveals the preimage of the secret.
    spendable expects answers ["the coin can be spent"].

scenario alice_alone is:
    the witness contains a signature by alice.
    spendable expects answers [].

query spendable is:
    the coin can be spent.
```

It exports as `or(and(pk(alice),sha256(secret)),pk(bob))`, which sipa's
compiler makes `andor(pk(alice),sha256(secret),pk(bob))`. A hash with no
`the hash function of … is …` fact is written `sha256`. To get a
descriptor, state every key, as the Liana twin does:
`the public key of the primary key is "[a5c6b76e/48'/1'/0'/2']tpub…/<0;1>/*".`

> **Warning.** Never send funds to an address made from test keys. When the
> program states no keys, the Minsc link uses *test keys*, marked *a test
> key: the source names no key*. Each private key is
> `sha256("LE Miniscript test key: <role>")`, so anyone can compute it, and
> the preimages of test hashes are as public. The exporter writes a
> descriptor only when the program states every key.

To export the program in the front tab:

1. Select **File ▸ Export to Another System…**.
2. Choose *Bitcoin Miniscript policy (with its Miniscript and a Minsc link)*.
3. Click **Copy** or **Save…** to keep the `.policy` text.
4. Click **Try it in Minsc** to compile the policy to Miniscript, Script and
   a testnet address in the browser.

The `.policy` text has sipa's P2WSH compilation, the
descriptor `wsh(…)` when every key is stated, the Minsc link, the legend
and the policy, with a comment that names the lines of the rules it was
read from. **File ▸ Open…** reads the file back into the same policy.

The export is refused, and nothing is written, when a rule that concludes
`the coin can be spent` has a condition outside the vocabulary of the
mapping table; each such condition is listed with its line (see
[When an export is refused](index.md#when-an-export-is-refused)). An
integrity constraint (`it must not be true that …`) is refused too, because
a policy cannot state one. Rules that the policy does not read, such as
`coin_age_in_blocks`, are no problem. The wording must match the templates
above: `the transaction is signed by alice` is not a signature to the
exporter. When sipa's compiler cannot produce sane Miniscript, the
export writes the policy alone, with the compiler's reason; `hash_threshold`
is such a policy, since two preimages spend it with no signature, and Minsc
answers *"Top Level script is not safe on some spendpath"*.

The same menu also offers LegalRuleML for these programs; its exporter
refuses the twins that count signatures, because LegalRuleML has no
aggregates (see [LegalRuleML](legalruleml.md)).

## How the translation was checked

Two oracles fix the expected answers. The first is an evaluator of the
lifted policy, written from BIP 379's semantics (with the finality
condition of [Timelocks](#timelocks)); it computes every expectation of the
satisfaction and key-loss analyses, so none comes from the LE program. The
translator's own tests also compare each twin with the evaluator on every
combination of signatures and preimages, before and after the delays.

The second is a chain. On 14 September 2026, for eleven twins, the
attempts described in [the example](#a-small-example) (each minimal
satisfying set, each with one signature or preimage left out, and the
empty witness, each distinct set of material once) were broadcast to Tape,
RewindBitcoin's public single-node test chain, which uses regtest addresses
and answers with Bitcoin Core's reject reasons. Transactions were signed
with the test keys of the warning above; the structure of each policy is
the source's. *Accepted* means that the node took the transaction into its
mempool. Each coin was still unconfirmed when spent, so the heights in a
`chain_…` scenario are both the chain's next block, and Tape accepted only
lock-free paths: no timelocked path was accepted on the recorded chain, and
the positive expectations of timelocked paths rest on the evaluator alone.
A private regtest run, in which each coin was first given enough
confirmations for every relative timelock (up to 20,000 blocks), accepted
the `older()` paths, but it is not recorded in the twins. The editor itself
never sends anything to a network.

An expectation is one `expects` line of a scenario: an expected answer of
`spendable`, or an expected set of changes of a flip query. In the run of
LE2's example suite of 7 December 2026, all 361 expectations of the twelve
twins passed:

| Twin | Minimal satisfying sets | Expectations from the evaluator | Chain attempts (accepted / refused) |
|---|---|---|---|
| `core_2of3_multisig` | 3 | 18 | 7 (3 / 4) |
| `liana_recovery` | 2 | 12 | 3 (1 / 2) |
| `liana_inheritance` | 5 | 30 | 9 (1 / 8) |
| `cosigning_service` | 2 | 12 | 4 (1 / 3) |
| `decaying_multisig` | 4 | 25 | 8 (1 / 7) |
| `halving_decay` | 35, 13 analysed | 76 | 16 (1 / 15) |
| `bolt3_to_local` | 2 | 12 | 3 (1 / 2) |
| `bolt3_offered_htlc` | 3 | 17 | 7 (3 / 4) |
| `bolt3_received_htlc` | 3 | 18 | 7 (2 / 5) |
| `hash_threshold` | 3 | 14 | none |
| `liquid_federation` | 4 | 21 | 13 (1 / 12) |
| `revault_unvault` | 2 | 16 | 13 (1 / 12) |
| **total** | | **271** | **90 (16 / 74)** |

The refusals were for a missing signature (`Script failed an
OP_CHECKSIGVERIFY operation`), a wrong preimage (`OP_EQUALVERIFY`), a coin
too young for `older()` (`non-BIP68-final`) or a lock time not yet past
(`non-final`). Every verdict of the node agrees with its twin.
`hash_threshold` has no run: its Miniscript is not sane, and the wallet
libraries refuse to build a transaction for it.

The way back was checked on all twelve twins: exporting each twin gives the
source's policy (the same paths, keys and hashes by role, locks and hash
functions), and each `sources/<id>.policy` opened again through
**File ▸ Open…** gives a program with the same policy. These checks and
the comparison with the evaluator are the translator's own tests, which run
in a checkout of LE2 with
`swipl -q -g run_tests -t halt migration/miniscript/test_miniscript.pl`.
The translator's README describes them, the chain tools and the history of
the runs: [`migration/miniscript/README.md`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/miniscript/README.md).

## The published twins

`examples/migration/miniscript/` holds twelve twins, each with its ledger
and a `sources/` folder: the cited excerpt, the files it comes from where
their licence allows a copy (`originals/`), `<id>.policy` (the policy as
**File ▸ Open…** reads it, with the compiled Miniscript and the Minsc link)
and `<id>.chain.json` (the recorded Tape run).

| Twin | Source |
|---|---|
| `core_2of3_multisig` | Bitcoin Core's descriptor documentation: a 2-of-3 multisig |
| `liana_recovery` | Liana's recovery guide: a real descriptor, primary key or recovery key after a delay |
| `liana_inheritance` | Liana's README, which describes an inheritance wallet in words; the policy and the conversion of one year and fifteen months to blocks (at 144 a day) are ours, and the ledger marks them approximated |
| `cosigning_service`, `decaying_multisig` | the Miniscript page: a two-factor service; a 3-of-3 that becomes a 2-of-3 after 90 days |
| `bolt3_to_local`, `bolt3_offered_htlc`, `bolt3_received_htlc` | the Miniscript page: the Lightning outputs of BOLT #3 |
| `halving_decay`, `hash_threshold`, `liquid_federation`, `revault_unvault` | Bitcoin Core's tests: a 4-of-4 that decays at each halving, a threshold of hashes, a federation with a time-based `older`, and Revault's unvault output with `after` in place of `older` |

The twins are under the Apache License 2.0. The copied Bitcoin Core files
keep their MIT licence and the Liana files their BSD-3-Clause licence. The
Miniscript page states no licence, so it is not copied: only its example
policies are quoted, with attribution. The program of
[Back to Miniscript](#back-to-miniscript) is
`examples/migration/miniscript/written_in_le/hash_or_key.le`.

## See also

- [Other systems: importing and exporting](index.md), and [the gallery](gallery.md)
- [Flip queries](../reference/language.md#177-flip-queries-which-minimal-change-flips-the-outcome), [views](../reference/language.md#1710-views-how-a-screen-shows-a-program), [aggregates](../reference/language.md#5-aggregates), [rule labels and provenance](../reference/language.md#155-rule-labels-and-provenance)
- [The executive view](../guide/executive-view.md#views), and [Querying a program](../tutorials/querying-a-program.md#5-flip-what-would-change-the-answer)
- Miniscript, by Pieter Wuille, Andrew Poelstra and Sanket Kanjalkar, with the policy compiler: https://bitcoin.sipa.be/miniscript/
- BIP 379, Miniscript: https://github.com/bitcoin/bips/blob/master/bip-0379.md
- Bitcoin Core's descriptors: https://github.com/bitcoin/bitcoin/blob/master/doc/descriptors.md
- Minsc: https://min.sc/
- The Tape network: https://tape.rewindbitcoin.com/
