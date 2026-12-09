# Drools DRL → Logical English

*Copyright Miguel Calejo · Apache License 2.0 · published "as is": the tests pass on the versions named below, and there is no promise to follow later versions of the other system. The translators' overview is [`../README.md`](../README.md).*

The user guide is LPS2's [Drools and LPS](https://lps2.logicalcontracts.com/docs/user/integrations/drools)
(`docs/user/integrations/drools.md` in LPS2). This file is for developers.

## What it reads and writes

It reads a Drools rule base (`.drl`). It writes:

- `<name>.le`, the *stateful* twin: Logical English for LPS (`the target language
  is: lps.`), in which each rule is a reactive rule and each `insert`, `modify` and
  `delete` an event with its causal law;
- `<name>_decision.le`, the *stateless* twin, when the rule base only inserts facts
  (a decision service): timeless Logical English, one rule per DRL rule in salience
  order;
- a ledger for each (`.ledger.md`, `.ledger.json`), and `sources/` with the DRL.

For the published twins (`build.pl`) it also writes the initial working memory as
`initially`, the steps of the Java driver as a scenario, the final working memory of
a Drools run as a comment, and `sources/<name>.drools.json`, the record of that run.

The parse is not this translator's: it uses LPS2's DRL reader,
`src/syntax/lps_drools.pl` in the LPS2 repository, which is also LPS2's own
File ▸ Open of a `.drl` and `./lps drools`. Both translators therefore read DRL the
same way; this one writes the reading as Logical English, adds the ledger and the
decision service, and is checked against Drools.

## What it needs

- LPS2: `../le2_paths.pl` finds it as the LPS2 this process runs in, `$LPS2_DIR`, a
  checkout beside LE2 (`../lps2`), or `/lps2`. LE2's Docker image vendors LPS2's
  core and syntax for this (`ENV LPS2_DIR=/app/vendor/lps2`).
- For `build.pl` and the tests that need a run of Drools: Java 21 and Maven, to build
  the oracle (`oracle/`, Drools 10.2.0 of Apache KIE (incubating), which Maven
  downloads; no part of Drools is copied here), and the compiled fact model of the
  Drools examples (`compile_model.sh` → `model/`).
- File ▸ Open needs neither Java nor Drools.

## The files

| File | What it does |
|---|---|
| `drl_twin.pl` | The twins: the stateful reading of every rule base and the stateless reading of a rule base that only inserts; the oracle's cases; the final-state comparison; `build_case/3` |
| `drl_import.pl` | File ▸ Open of a `.drl` (registered in `../le_importers.pl` as `drools`, for LE2's `le_import.pl`) |
| `oracle/` | The Drools oracle: `DrlOracle.java`, a KieSession with an agenda listener, runs a rule base on a working memory and the steps a Java driver takes, and reports every rule that fired, with what it inserted, updated and deleted, and the final working memory; `describe` reads a fact model's fields. Build with `mvn -q package`; run with `drl-oracle.sh spec.json` |
| `corpus/` | The rule bases (`drl/`) and the Java fact model of the Drools examples (`java/`) |
| `corpus.pl` | The cases: DRL, fact model, initial working memory, driver steps |
| `build.pl` | Builds the twins into LPS2's `examples/migration/drools/` (`le2_paths:twins_dir/2`) |
| `test_drools.pl` | plunit: each stateful twin ends where Drools ended (the run recorded in the twin's `sources/<name>.drools.json`); each decision twin passes; File ▸ Open; the fixtures of LPS2's reader through this translator |
| LPS2's `src/syntax/lps_drools.pl` | The DRL reader: DRL to LPS internal syntax, in the *world reading* that everything here is written from |
| LPS2's `tools/drools_test.pl`, `tools/drools_fixtures/` | The reader's own gate: 18 runs of 13 rule bases against expected firing sequences, and 11 checks of single readings |

## How to run it

From the LE2 checkout:

```sh
(cd migration/drools/oracle && mvn -q package) && migration/drools/compile_model.sh
./myswipl.sh -q migration/drools/build.pl                 # every case
./myswipl.sh -q migration/drools/build.pl -- fire_alarm   # one case
./myswipl.sh -q -g run_tests -t halt migration/drools/test_drools.pl
```

`build.pl` runs Drools for each case through the oracle and rewrites the twins and
their `sources/` in LPS2.

The oracle on its own takes a JSON specification (the DRL files, the facts, the
driver's steps; the format is in the header of `DrlOracle.java`) and prints the
record of the session. The shipping twin carries one,
`sources/shipping.spec.json`, with a relative DRL path:

```sh
cd <LPS2 checkout>/examples/migration/drools/shipping/sources
<LE2 checkout>/migration/drools/oracle/drl-oracle.sh shipping.spec.json
```

Its output equals `shipping.drools.json`. The reader's own gate, from the LPS2 checkout:

```sh
./myswipl.sh -q -g "consult('tools/drools_test.pl')" -g "drools_test:main" -t halt
```

## The mapping

The construct-by-construct mapping, the rule attributes, the values computed in Java,
the wording table and the decision service are in the user guide, sections "How
Drools maps to Logical English for LPS" and "Differences in meaning". What a
developer needs in addition:

- **The world reading.** Each fact type is a fluent worded as a state of the world; a
  boolean field is a fluent of its own (`sprinkler_on`). A change is an event with its
  causal law: an insert is `<type>_starts`, a delete `<type>_ends`, a modify of a
  boolean `<type>_turns_on`/`_turns_off` (other booleans: `becomes honest` / `stops
  being honest`), a modify of another field `<type>_<field>_becomes`. The consequence's
  events start together, at the time of the conditions.
- **Dropped fields.** A field that every fact (the DRL's inserts, the initial working
  memory, the driver's steps) gives one value is left out, with a ledger entry. With no
  working memory (File ▸ Open), only for a type that the rules insert; a field that a
  condition compares with a constant is kept.
- **The fact model.** A rule base's `declare`s; or, for one written against Java
  classes, the classes' fields in declaration order and their types (`DrlOracle
  describe`), a field that holds another object being that object's name
  (`Sprinkler(room, on)` is `sprinkler(kitchen, false)`). The oracle's final working
  memory is read the same way before it is compared with the twin's final state.
- **The refraction guard.** A rule whose one change is an insert gets the condition
  that the inserted fact does not hold yet, unless the DRL already has such a `not`.
- **The decision service.** `drl_twin:stateless/1` holds when the reading has no
  update, termination or intensional fluent and every rule has a timeless reading.
  `cascade/3` orders the rules for each inserted type by salience and adds, to each
  rule not already excluded by a rule of higher salience (one condition the negation
  of the other's), `it is not the case that` the other rule's own conditions. The
  refraction guard is left out.
- **The ledger.** File ▸ Open's note counts the ledger's rule entries: encoded;
  approximated (salience, a rule attribute not translated, a value computed in Java);
  residue (a consequence that is only Java, a rule the reader does not translate, a
  `not` over a pattern with a comparison). Other approximations of the reading (a type
  with no `declare`, an `insertLogical` read as an insert) are counted apart.

## How it is checked

| Case | Source | Rules | Stateful twin vs Drools 10.2.0 (final working memory) | Decision twin |
|---|---|---|---|---|
| `fire_alarm` | Drools examples, `fire/simple/Fire.drl`, with FireExample's driver (four rooms, fires in two, then out) | 7 (4 encoded, 3 Java only) | the same | — |
| `honest_politician` | Drools examples, `HonestPolitician.drl` (`insertLogical`) | 4 (1 encoded, 1 approximated, 2 Java only) | the same (Hope gone once the last politician is corrupted) | — |
| `insurance` | LPS2's rule base, as valid DRL | 3 (encoded) | the same | — |
| `discount` | LPS2's rule base, as valid DRL (salience) | 2 (approximated) | the same | 2 of 2 expected answers (best for the gold customer, standard otherwise) |
| `shipping` | LPS2's rule base, as valid DRL (delete) | 2 (encoded) | the same | — |

The oracle's classpath (`oracle/target/lib/`, from `pom.xml`): `drools-*` 10.2.0
(engine, mvel, compiler, core, kiesession, tms, xml-support, wiring-dynamic and their
dependencies), `kie-api`, `kie-internal`, `kie-memory-compiler` and
`kie-util-*` 10.2.0, `mvel2` 2.5.2.Final, `ecj` 3.44.0, `jackson-databind` 2.17.2;
run on OpenJDK 21.0.13.1.

The twins were first built on 14-16 September 2026. On 8 December 2026 the oracle
(Drools 10.2.0, OpenJDK 21) was run again on every case: every file it wrote,
`.drools.json` records included, was identical to the published one except the date
in the ledgers, and `test_drools.pl` passed its 9 tests (SWI-Prolog 10.1.12). The
reader's gate passed 18 of 18 runs and 11 of 11 readings the same day.

What the comparison does not cover: the firing *sequence* (Drools fired 11
activations in `fire_alarm`, among them `println` rules the twin leaves as residue),
the Java of the consequences, salience as an order (the five rule bases do not depend
on it), and Drools' per-activation refraction, which the twins approximate by the
guard: the fire alarm goes on once, at cycle 12, and off once, at cycle 22.

The gate's expected firing sequences in LPS2's `tools/drools_test.pl` were written by
hand. Those of the fixtures for `or`, `accumulate`, `insertLogical`, a `not` with a
comparison, the rule attributes (`attributes.drl`) and values computed in Java
(`values.drl`) were checked once against Drools 10 with this oracle, in September
2026, using valid-DRL versions of the same rules. The header comment of
`drools_test.pl` still says that no JVM was available; that predates the oracle.

## What is not translated

Java in a consequence (a comment on the rule, or a residue block when the whole
consequence is Java; LPS2's reader performs `java_leaf(Rule)` in its place, which the
twin leaves out); a value the reader cannot compute (the change is left out, with a
warning); a setter followed by `update( $p )` (read as Java); `eval`, `forall`,
`collect`, `from` without `accumulate`, `average`, a custom `accumulate`, `not` over
more than one pattern, `(or …)`, an unreadable constraint (the rule is a residue
block with its DRL and the reason); a `not` over a pattern with a comparison (a
residue block here, although LPS2's reader runs it); the rule attributes other than
`no-loop` and `enabled false` (a warning each, and an approximated ledger entry).
`global`, `function` and `query` are ignored without a warning or a ledger entry.

Known problems, found on 8 December 2026 with a probe rule base and not fixed:

- A rule base whose only modification is a setter followed by `update( $p )` is
  classified as one that only inserts, so it also gets a decision service, although
  Drools changes the fact.
- In the decision service, a comparison on a bound field can come out as
  `there is a person called the name with age an age N and N >= 18`, which LE2 reads as
  an undefined template.
- `global`, `function` and `query` should at least get a ledger entry.
- LPS has no refraction and no property reactivity. A rule whose `modify` leaves its
  own LHS true (`Counter( name == "c" )` with `setN( $c.getN() + 1 )`) fires on every
  cycle in the twin; Drools 10.2.0 fires it once per activation (probe run on 8
  December 2026: `n` = 2 with two matching `Fire` facts, against 1 more per cycle in
  the twin). No guard is added; the user guide states it under "Differences in
  meaning".
- `||` inside one constraint is split, like the conditional element `or`, into one
  rule per side, and the reader's `drools_or` message says "as Drools makes one
  subrule for each", which is true only of `or`. The effect is the same as Drools'
  single activation, because two rule instances that make the same change in one
  cycle make it once (probe run on 8 December 2026).

## Licences

`corpus/drl/Fire.drl`, `corpus/drl/HonestPolitician.drl` and the Java classes in
`corpus/java/` are Apache KIE's, unchanged, under the Apache License 2.0;
`corpus/NOTICE.txt` gives their paths and repeats Apache KIE's attribution notices.
The `sources/NOTICE.txt` of the `fire_alarm` and `honest_politician` twins in LPS2 was
written by hand; `build.pl` does not write it, and leaves it in place. The other three rule
bases were written for LPS2 and this translator. The twins are under the Apache
License 2.0, as LPS2 is.

## History

**14 September 2026.** First version, from the design notes' plan for DRL. LPS2
already read DRL (its milestone M12d: a rule is a reactive rule, `insert` / `modify` /
`delete` are actions with causal laws). This translator wrote that reading as Logical
English, in the stateful and the stateless form, with the Drools oracle. Changes to
LPS2's reader for real DRL rather than the simplified examples: a rule name without
quotes and `when` on the rule's line; `not( … )` and `exists( … )` with parentheses;
`$` bindings; comparisons other than `==` as conditions; `s.room` (a field of another
pattern's fact); setters in `modify` blocks and blocks over several lines;
`drl_to_internal/4` with the field order of undeclared types. A `modify` now changes
the very fact the rule matched (it used to build a fresh copy of the pattern, so the
action carried an unbound key); the traffic-light and shipping expectations of
`tools/drools_test.pl` were corrected accordingly.

**15 September.** The world reading: `drl_reading/3` with the working memory's facts
and the wording table, `drl_world_facts/3`, `drl_driver_events/4`, `drl_event_laws/3`,
`drl_templates/2`; the consequence's events start at the conditions' time. LPS2's
`examples/migration/drools/drl/fire-alarm.drl` (then in `examples/drools/`) now reads
`if fire(A) at T1, not alarm at T1 then alarm_goes_on from T1 to T2`, with
`fire-alarm.wording`. The twins were rebuilt in this reading.

**16 September.** Bugs found by running both translators on real DRL files: a field a
condition compares with a constant is no longer left out when the working memory is
unknown (`not Customer( tier == "gold" )` had become "no customer"); `or` (and `||`),
`accumulate` (`sum`, `count`, `min`, `max`), a comparison under `not`, and
`insertLogical` are read; conditions that are not (`eval`, `forall`, `collect`, …)
leave their rule out with a warning; a type with no `declare` takes fields from
`s.room` and from getters in the Java, with a warning; Java beside a change performs
`java_leaf(Rule)`; a rule name containing "when" no longer loses its conditions; an
insert with arguments gets its refraction guard. `tools/drools_test.pl` reached 16 of
16 runs and 7 readings, with the fixtures in `tools/drools_fixtures/` checked against
Drools with this oracle. The ledgers no longer count each salience twice. Later that
day: rule attributes (`no-loop` and `enabled false` translated, the others a warning
each) and values computed in Java (accessors, `xValue()`, arithmetic; any other Java
leaves its change out, where it used to become a constant), checked against Drools 10
(`attributes.drl`, `values.drl`; 18 of 18 runs and 11 readings); an `accumulate` is
written as an aggregate sentence instead of a residue block. The five twins did not
change.

**24 November 2026.** Published as open source with the other translators; NOTICE
files added beside the Drools examples.

**8 December 2026.** Oracle re-run on every case with identical results; probes of
`||`, `exists` and property reactivity against Drools 10.2.0 (see Known problems);
`shipping.spec.json` added beside the shipping twin's DRL; the comment
of `corpus/drl/shipping.drl` (and of its copy in LPS2) points to the rule base's
present path in LPS2, `examples/migration/drools/drl/shipping.drl`.
- **9 December 2026** (MigrationsRenewalPlan, wave A). A `not` over a
  pattern with a comparison is translated (LE for LPS's negated
  conjunction), no longer a residue block. Each reactive rule has the DRL
  rule's name as its label (`rule RaiseAlarm:`), as the ledger names it.
  A `global`, a `function` and a `query` of the rule base, which the
  reader skips, are each a residue row of the ledger with its line
  (`skipped_declarations/2`). `test_drools.pl` 15 of 15.

