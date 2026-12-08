# Ponens policies ↔ Logical English for LPS

*Copyright Miguel Calejo · Apache License 2.0 · published "as is": the tests pass on the versions named below, and there is no promise to follow later versions of the other system. The translators' overview is [`../README.md`](../README.md).*

*Kind: developer guide · Audience: developers · Status: current (checked 2026-12-08)*

The user guide is LPS2's
[Ponens policies and LPS](https://lps2.logicalcontracts.com/docs/user/integrations/ponens)
(`docs/user/integrations/ponens.md` in LPS2). It has the worked example, the
mapping of the policy language and the differences in meaning; this README
does not repeat them.

## What it reads and writes

Ponens (ponens.dev, MIT licence; its authors write the name `ponens`) records
an AI coding agent's session as a *trace* and checks the trace against
*policies*: LTLf formulas with scoped-past operators and structural
predicates. This translator reads only the policies, and the traces as
scenarios:

- **In:** a gallery policy (`gallery/policies/<id>.json`), a policy file (the
  JSON list that `ponens trace check --policy-file` reads), or a trace with a
  `policies` list. **Out:** one document in Logical English for LPS (LE for
  LPS), which LPS2 runs: each policy a causal law that records a breach
  (`the policy P is broken at step S`, or `the policy P is broken`), each
  trace a scenario, and a ledger with one row per policy.
- **Back:** a program in the same vocabulary as Ponens policies, one JSON list
  ready for `ponens trace check --policy-file`. Each policy carries
  `le_source`, the program lines it was read from.

Both directions are registered in `../le_importers.pl` (`importer(ponens, …)`
and `exporter(ponens, …)`), so LE2's **File ▸ Open** and LPS2's
**File ▸ Open…** and **Misc ▸ Export to another system…** reach them. LPS2 has
no Ponens code of its own.

## What it needs

- LE2 (this repository) for the reader, the writer and the tests.
- To read a trace as a scenario: Python 3 with the `ponens` package
  (`pip install ponens`, or the `cli/` folder of a Ponens checkout).
  `ponens_reading.py` imports it; `$PONENS_PYTHON` names the Python to use,
  else `python3`. Without it, a trace opens as laws with no scenario and a note
  says why. The server images do not install it.
- For the gate: LPS2 beside LE2 (or `$LPS2_DIR`), a checkout of Ponens, and its
  CLI on `PATH` (or `--ponens-cli`).

## The files

| File | What it does |
|---|---|
| `ponens_import.pl` | The adapter for File ▸ Open (`import_ponens/3,4`, `detect_ponens/1`) and for Export (`export_ponens/3`, `applies_ponens/1`) |
| `ponens_twin.pl` | A pack of policies as LE for LPS: each policy a law that records a breach, each trace a scenario; the ledger |
| `ponens_formula.pl` | The parser and printer of Ponens formulas (a port of `cli/ponens/policy_compiler.py`) |
| `ponens_reading.py` | Asks Ponens's code which atom holds at which action of a trace, and which actions are in each chain and on each target |
| `ponens_writer.pl` | The way back: each law that records a breach, written as a Ponens policy |
| `ponens_build.pl` | One twin of a gallery pack from the command line (`build_twin/5`), and a pack's policy file (`write_policy_file/3`) |
| `ponens_publish.py` | Copies the twins of the gallery, with `sources/`, into LPS2's `examples/migration/ponens/` |
| `ponens_run.pl`, `ponens_gate.py` | The gate: every twin run by LPS2 on every trace, compared with `ponens trace check` |
| `test_ponens.pl` | The tests of the reader and of the way back |
| `runs/gate/` | The last run of the gate: one folder per pack (twin, policy file, verdicts, `gate.txt`) and `summary.txt` |
| `PONENS_LICENSE` | Ponens's `LICENSE`, without changes |

## How to run it

```sh
# the tests (needs LE2 only)
swipl -q -g run_tests -t halt migration/ponens/test_ponens.pl

# the gate (needs LPS2, a Ponens checkout and its CLI)
python3 migration/ponens/ponens_gate.py --ponens <a checkout of Ponens>
#   --traces own|all (default all: every pack on every example trace)
#   --packs P ...    (only these packs)   --out DIR (default runs/gate)

# one twin of a gallery pack
swipl -g "use_module('migration/ponens/ponens_build'), \
          build_twin(Gallery, Pack, TracesJson, OutLe, OutLedger), halt."
```

`TracesJson` is a list of `{"name": …, "file": …, "verdicts": …}`: each trace,
its scenario name, and the file of Ponens's verdicts on it (or `null`).

The twins of the gallery are published with `ponens_publish.py`. The
miniature of the user guide (`examples/migration/ponens/miniature/` in LPS2:
one policy, two traces of three actions written for it) has no pack, so it is
built with `ponens_twin:twin_text/4` directly, from its own `sources/`, with
`PONENS_PYTHON` pointing at a Python that has the `ponens` package:

```prolog
?- use_module('migration/ponens/ponens_build'), use_module('migration/ponens/ponens_twin'),
   D = '<LPS2>/examples/migration/ponens/miniature',
   atom_concat(D, '/sources/policies/approval_before_deploy.json', PF),
   ponens_twin:read_json(PF, P), pack_atoms([P], Atoms),
   findall(trace(N, TF, R, V),
           ( member(N, [deploy_after_approval, deploy_without_approval]),
             format(atom(TF), '~w/sources/traces/~w.json', [D, N]),
             format(atom(VF), '~w/sources/traces/~w.verdicts.json', [D, N]),
             trace_reading(TF, Atoms, R), ponens_twin:read_json(VF, V) ),
           Traces),
   twin_text(miniature, [P], Traces, twin(Text, Ledger)),
   atom_concat(D, '/miniature.le', LE), atom_concat(D, '/miniature.ledger.json', LJ),
   ponens_build:write_text(LE, Text), ponens_build:ledger_files(Ledger, LJ).
```

## The mapping

In the user guide, "How a policy maps to LPS". In short: action `id` *n* at
position *k* of the trace is step *n*, its atoms events of cycle 2*k* and
`step n ends` in cycle 2*k*+1; `G(φ)` is a law on `step S ends` when φ looks
only backwards and on `the session ends` when it looks forward; every
sub-formula that is not an atom is a named condition
(`step S meets "…"`), an intensional fluent defined by rules; any other
policy is a law on `the session ends`. The eight policies that Ponens decides
by name (`STRUCTURAL_POLICIES`) have laws written by hand from
`evaluate_structural` (`structural_laws/3`).

## How it is checked

The gate (`ponens_gate.py`) writes each pack's policy file, asks Ponens's
evaluator for its verdicts on every example trace (`ponens trace check
--policy-file … --json`, the oracle), builds the twin with those traces as
scenarios, runs every scenario in one LPS2 process (`ponens_run.pl`), and
compares policy by policy: a policy Ponens fails must be broken in the twin,
one it passes must not be, and for `G(φ)` the steps of the breaches must be
Ponens's `violating_action_ids`. It then writes each twin back
(`ponens_writer:write_policies/2`) and runs Ponens again with the policies
written back. Verdicts that are neither `passed` nor `failed` are skipped.

Last run: 5 December 2026, Ponens at commit `2f91978` (13 October 2026),
every pack on all 53 example traces: 11,236 of 11,236 verdicts agree
(212 policies × 53 traces; 9,735 passed and 1,501 failed), and the policies
written back give the same 11,236. The 53 skipped verdicts are
`two_person_approval_for_infra`, which Ponens reports as `unknown`
(`runs/gate/summary.txt`).

The miniature was checked on 8 December 2026 with the CLI of the same commit
(version 1.22.0): Ponens fails the policy at action 3 of
`deploy_without_approval` and passes it on `deploy_after_approval`; LPS2
records the breach at step 3 of the first scenario and none in the second; the
policy written back gives Ponens the same two verdicts. On the same day, the
twin of `ponens-defaults` rebuilt from that commit was identical to the
published one.

## What is not translated

- `two_person_approval_for_infra`: Ponens's parser rejects its formula at the
  commit above; the twin keeps it as residue (a comment, no law).
- The trace format: the facts of each action are Ponens's own reading, asked
  of its code (`ponens_reading.py`), not a translation.
- Goal contracts, grades, signatures and review cases. The acceptance criteria
  enter only as the collection `criteria`.

Known defects (8 December 2026):

- With **Write anyway, with residues**, LE2's generic partial export leaves
  out every law that uses the same breach template as a refused law, so the
  file is usually empty; and it announces comments that a JSON file cannot
  hold.
- A document with no scenario gets an unused-template warning for
  `the session ends`, which it declares for a scenario written by hand.

Fixed on 8 December 2026 (tests `no_trace_twin_is_ready_for_a_scenario` and
`unreadable_law_is_not_dropped`):

- A document with no scenario (a policy opened without a trace, or a trace
  that could not be read) lacked the law `when step S1 ends then step S1 has
  ended.`, the event `the session ends` and a usable maximum time, because
  `used_laws/3` keeps a recording law only when a scenario uses its event; a
  scenario typed by hand then broke every `P(…)` policy. With no trace,
  `twin_text/4` now keeps the recording laws whose fluent the policies read
  (`fluent_laws/3`), declares `the session ends`, and sets the maximum time to
  100. Twins with traces are unchanged.
- The writer dropped, without a problem, a law with a condition it does not
  recognise (`policy/5` failed inside `terms_policies/3`'s `findall`). Such a
  law is now a policy with an empty formula, which the export refuses at the
  law's line.
- The export's note said "1 policies".

## Licences

The translator is under the Apache License 2.0, like the rest of LE2. Two
files follow code of Ponens, which is under the MIT licence:

- `ponens_formula.pl` is a port of the tokenizer and the parser of
  `cli/ponens/policy_compiler.py`, and holds that file's lists of action types,
  artifact types and predicates.
- The laws of the eight policies that Ponens decides by name, in
  `ponens_twin.pl` (`structural_laws/3`), follow `evaluate_structural` in
  `cli/ponens/trace.py`.

The MIT licence asks that its copyright notice and its text stay with a copy
of the code or of a large part of it. Both are in
[`PONENS_LICENSE`](PONENS_LICENSE). Nothing else of Ponens is in this folder:
`ponens_reading.py` and the gate call an installed Ponens. Each published twin
keeps the same `LICENSE` in its `sources/`.

## History

- 16 October 2026: the translator, both directions, the gate and the twins of
  the 213 gallery policies, written in the private lpsPlus repository (gate:
  11,236 of 11,236, Ponens at `2f91978`).
- 18 November 2026: more tolerant exports (partial exports, problems at their
  lines).
- 24 November 2026: moved to LE2's `migration/`, open source; notices and
  licences reviewed.
- 5 December 2026: the rules name their steps `S1`, `S2`, `S3` (and `K`, `F`,
  `X`…) rather than with phrases; twins republished and the gate run again,
  with the same result.
- 8 December 2026: the miniature of the user guide; this README reorganised;
  a document with no scenario made runnable, and the export's silent drop
  turned into a refusal (12 tests pass; `ponens_defaults` and the miniature
  rebuild byte-identical, and all 14 published twins write back the same
  formulas as the gate's last run).
