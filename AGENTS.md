# Logical English 2 Agent Guidelines

You are an expert in both Logical English (LE) and SWI-PROLOG. 
Refer to `docs/user/reference/language.md` for language syntax and `examples/moreExamples` for inspiring examples
(`examples/README.md` says what each example tree holds; `language/` has one program per feature).
Translators from other systems into LE (migrations) share `le_writer.pl` (Migration IR -> LE
text), `le_migration.pl` (ledger, source tests as scenarios), `le_argument_names.pl` (no word
twice in a sentence: once in its words and again as a place's name) and `lib/` (shared LE libraries);
see `docs/dev/migration.md`. To write the conditions of a LOMO description
(EU legislation) as a full LE program, follow `migration/lomo/CONDITIONS_GUIDE.md`.
The translators themselves are in `migration/`, one folder per
system, registered in `migration/le_importers.pl` (`migration/README.md`). They came from the
private lpsPlus repository in November 2026: their copyright holder is Miguel Calejo (`NOTICE`),
they are Apache-2.0 like the rest, and they are published "as is". A twin of a source whose
licence does not allow a changed copy to be published (the Oracle Intelligent Advisor projects
that state no licence, Socotra, ISDA's reporting rules), or allows it only under a licence that
this Apache-2.0 repository cannot carry (OpenFisca and PolicyEngine: AGPL-3.0), is never
written into this repository: `migration/le2_paths.pl` sends it to a private place.
Ignore docs/vibeCodingNotes.md, it contains the user's private notes.
Documentation lives in `docs/` by kind (`docs/README.md`): `docs/user/` is the
published user documentation (its table of contents, `docs/user/nav.json`,
builds the Help menu, the landing page and the viewer), `docs/dev/` is for
developers, `docs/project/` holds plans, papers and archived documents. A new
user document goes under `docs/user/` and into `nav.json`.

**How documentation is written.** Write for the person who will actually
read the page, which depends on its kind: a tutorial for a newcomer (who may
be a lawyer), a guide for a user at work, a reference for someone looking one
thing up, a migration guide for an expert in the other system (do not explain
their own system to them), text the software shows (menu tips, explanations,
the assistants' replies) for anyone. Plain, adult prose: keep *if*/*because*/
*so* in the sentence they belong to; do not cut a text into short sentences
whose connections the reader has to guess; start a sentence with what the
reader already has in mind, often the end of the sentence before, and end it
with what is new; keep to one small vocabulary, so that a thing (or an
operation that matters, such as *translate*) has one name throughout, with no
elegant rewording and no word that is rare in the field; do not overdo verbs
that bring things to life (a format that *refuses*, numbers that *tell a
story*); use a pronoun when its noun is clear;
a number says what it counts, out of what, against what and when; take
examples from files; say each thing once; numbered steps for procedures. The
names of Logical English's own ideas (a template, a scenario, a fluent) are
part of what is being taught: use them, and define each at first use or link
to the glossary. The rule in full is the "How documents are written" section
of LE2's `docs/README.md`, the one copy for LE2, LPS2, lpsPlus and InsurLE2;
the model tutorial is `docs/user/tutorials/intro-to-le/intro-to-le.md` and the
model migration guide is `docs/user/integrations/dmn.md`.
`python3 testing/check_docs.py` (LE2) warns about the old habits.

If /lps2 exists, it contains the Logic Production Systems repository, which depends on ours.

## Videos
A request to "build a standard video for X" (a feature or an example of this
system) follows `/lpsPlus/docs/sales/videos/STANDARD_VIDEO.md`: a Playwright
script that drives the editor, an opening slide and a concluding slide with
the Logical Contracts logo, calm narration without hype spoken by ElevenLabs
voice `0HN93OO0QQQR6Vh2gSAe` (key in `.credentials`), about four minutes,
built into an `.mp4` with `ffmpeg` by `vlib.cjs` in that folder.

## Build, Lint, and Test
In what follows, SWIPL refers to the `./myswipl.sh` wrapper at the repo root. It
selects the SWI-Prolog interpreter to use: the `$SWIPL` env var if set, otherwise
the macOS app bundle (`/Applications/SWI-Prolog10.0.0-1.app/Contents/MacOS/swipl`)
when present, otherwise `swipl` on PATH. You can also just call `swipl` directly if
it is on your PATH.

### Run everything: `testing/run_tests.sh`
The `testing/run_tests.sh` runner runs all suites and aggregates a single pass/fail
(non-zero exit if any suite that ran failed). It always runs from the repo root, so
you can call it from anywhere. Use it as the default check:
- `testing/run_tests.sh` — all suites (unit + LE examples + Playwright e2e).
- `testing/run_tests.sh --no-e2e` — fast path: Prolog unit + LE examples only.
- `testing/run_tests.sh unit | le | e2e` — run a single suite (space-separated subsets allowed).
- `testing/run_tests.sh --with-extensions` — LE examples INCLUDING the trees that
  need the proprietary `le_extensions.pl` (see below). Default is core only.
- `testing/run_tests.sh migration [<folder> ...]` — the translators' own tests
  (`migration/*/test_*.pl`), each file in its own process. Not part of the default
  run: several need a download, another system's engine or LPS2 beside this checkout,
  and skip what they cannot check. Run it after a change to a translator, or to
  `le_writer.pl`, `le_migration.pl` or `le_import.pl`.
- `testing/run_tests.sh docs` — the checks of the user documents (`testing/check_docs.py`:
  the writing rule, links, anchors, menu names, copied examples, header dates). Part of the
  default run; it prints a count of warnings and never fails the run (`--no-docs` leaves it out).
  For the details: `python3 testing/check_docs.py --quiet [files or folders]`.
- Set `SWIPL=...` to choose the interpreter; set `CI=1` to make a missing e2e setup
  a failure instead of a skip.

**Core vs core + extensions.** The LE example suite has two variants:
- **core** (the default) — the programs that run on this repository alone. This is
  the suite a clean checkout can make green, and the one CI should gate on.
- **all** (`--with-extensions`) — core plus the example trees that need
  `le_extensions.pl`, a symlink into a sibling repository. Those programs use
  constructs the core grammar does not implement, so without the extensions
  installed they do not merely fail, they cannot be parsed — and their failures say
  nothing about core LE.

The exclusion is a hardwired table, `extension_dependent_path_fragment/1` in
`le_kbs.pl` (currently the `insureLE2/`, `InsurLE2/` and `lpsPlus/` trees, and
`language/extensions/`). Add a row there when a new extension-dependent example
tree appears; nothing else needs to change. (Embedded `prolog` goals are core
LE, language.md §15.6: a program that only uses them belongs to the core suite.)

Each variant writes its own committed status snapshot and never touches the other's
(`suite_status_file/2`): core → `testSuiteCoreStatus.txt`, all → `testSuiteStatus.txt`.
Both are tracked; a repository without `le_extensions.pl` should ignore
`testSuiteStatus.txt`, which it cannot reproduce. **After a change, regenerate the
status file of whichever suite(s) you ran** — do not hand-edit either file, and do
not leave one stale while updating the other.

The three suites it wraps (also runnable directly):
- **Prolog unit tests (plunit):** `SWIPL -q -g run_tests -t halt testing/test_session_reaper.pl`
  — fast, no server. Lives in `testing/test_*.pl`; add new ones there with
  `:- begin_tests(Name). ... :- end_tests(Name).` and `testing/run_tests.sh unit` picks them up.
  Use `:- use_module('../le_kbs').` (the module is one level up from `testing/`).
- **Logical English example tests:** `SWIPL -g "use_module(le_kbs), runTests, halt."`
  runs the **core** suite; `runAllTests` (or `runTests(all)`) adds the
  extension-dependent trees. Each refreshes its own status file (see above), whose
  header records the suite, the command and the sibling file — a snapshot of one
  run, not a baseline.
  (single LE test: `SWIPL -g "use_module(le_kbs), runTestsFor('examples/moreExamples/citizenship.le', R), print_test_result(R), halt."`
  — tests are embedded in scenarios via `expects answers`; separate `.le.tests`
  files are no longer used. Non-English example trees live under
  `examples/<lang>/` (e.g. `examples/pt/`) and are run by the same suite, as are
  the extra trees of `le_extra_examples_dir/2` in `le_kbs.pl` — currently
  `examples/regulatory/`, the programs of the regulatory-decision constructs,
  docs/user/reference/language.md §17, `examples/migration/`, the twins that the
  translators of other systems wrote, docs/dev/migration.md, and
  `testing/fixtures/le/`, the programs the test suites load by name — put a new
  test fixture there, not among the examples.)
  **Moving or renaming an example:** add a row to `example_alias/2` (or
  `example_dir_alias/2` for a directory) in `le_kbs.pl`, so that links, QR
  codes and docs using the old name keep working
  (`testing/test_example_alias.pl` checks every alias).
- **Editor E2E (Playwright):** `cd editor && npm run test:e2e` (add `-- --headed` to run visibly).
  Browsers are pinned to this project: `test:e2e` runs with `PLAYWRIGHT_BROWSERS_PATH=0`
  (browsers live in `editor/node_modules`, not the shared `~/Library/Caches/ms-playwright`),
  and `pretest:e2e` reinstalls them if missing. This isolates us from other repos on the
  machine whose newer Playwright would otherwise garbage-collect our browser builds. Always
  invoke via `npm run test:e2e`; a bare `npx playwright test` would fall back to the shared
  cache and can fail with "Executable doesn't exist".

Other Prolog/editor commands:
- Verify LE file: `SWIPL -g "use_module(le_kbs), verify('examples/moreExamples/citizenship.le'), halt."`
- Editor build: `cd editor && npm run build`; start: `cd editor && npm start`.

**Two deployments, one set of operations.** Everything the editor asks for is
`handle_operation/2` in `le_api.pl`, which has no transport in it.
`classic_web_api.pl` is the HTTP half (the server on fly.io: routes, pages,
login, docs); `wasm/le_wasm.pl` is the other half (the browser: LE2 compiled to
WebAssembly, served as static files from Vercel — `docs/dev/deploy-vercel.md`,
`wasm/README.md`). **A new operation goes in `le_api.pl` and both get it; a new
route or page goes in `classic_web_api.pl` and only the server has it.** Build
and check the browser one with:
- `./wasm/build.sh --skip-editor` → `wasm/dist/`
- `node wasm/runtime/serve.mjs wasm/dist 8080` (the deployment's own routing)
- `cd editor && npx playwright test -c playwright.wasm.config.ts` — the editor's
  own e2e suite against it; `wasm/TESTING.md` says what passes and what
  cannot (the assistants, the debugger, the REST/MCP endpoints).

**IMPORTANT:** You MUST run `testing/run_tests.sh` (which covers the Prolog unit, LE
example, and Editor E2E Playwright suites) after completing every feature or making
any changes. Do NOT commit your changes to git.

## Code Style
- **Prolog:**
  - Indentation: 4 spaces.
  - If-Then-Else: `( Condition -> Then ; Else )` for small blocks; otherwise:
    ```prolog
    ( Condition1 ->
          Then1
        ; Condition2 ->
          Then2
        ;  
          Else
    )
    ```
  - Modules: Use `:- module(name, [exports]).` and `thread_local` for temp state.
  - Error Handling: Use `catch/3` for exceptions; return `Issues` list for parsing.
- **TypeScript:**
  - Indentation: 4 spaces. Use `vscode-languageserver/browser` for LSP.
  - Types: Use strict TypeScript types; avoid `any`.

## Naming Conventions
- Prolog: `snake_case` for predicates, `CamelCase` for variables.
- LE Functors: `snake_case` derived from template words (e.g., `is_born_in_on`).

## Multilingual LE
Every natural-language surface (grammar keywords, system templates,
diagnostics, UI strings) lives in the CSV dictionaries under `i18n/` — see
`i18n/README.md`. A program declares its language in its first statement
(`the target language is: prolog.` / `a linguagem alvo é: prolog.` / ...).
Never hardcode keyword or message strings in code: add rows/columns to the
CSVs and look them up through `le_i18n.pl` (backend) or `editor/src/i18n.ts`
(editor; tables generated at build time).
