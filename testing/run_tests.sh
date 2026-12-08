#!/usr/bin/env bash
#
# testing/run_tests.sh — run the LogicalEnglish2 test suites and aggregate the
# result. Lives in testing/ but always runs from the repo root.
#
# Suites:
#   unit  Prolog unit tests (plunit) in testing/test_*.pl  — fast, no server needed.
#   le    Logical English example tests (the examples/ trees).
#   e2e   Playwright browser tests in editor/tests  — needs Node deps + browsers,
#         and starts its own Prolog server (see editor/playwright.config.ts).
#   docs  The checks of the user documents (testing/check_docs.py): the
#         writing rule of docs/README.md, links, anchors, menu names, copied
#         examples, header dates. It only warns: it never fails the run.
#   migration  The tests of the translators of other rule systems
#         (migration/*/test_*.pl), each file in a process of its own. Run only
#         when asked for by name: several need a download, another system's
#         engine or LPS2 beside this checkout, and skip what they cannot check
#         (migration/README.md).
#
# LE example suite: CORE vs CORE + EXTENSIONS
#   By default the `le` suite runs the CORE example set — the programs that run
#   on this repository alone. Example trees that need the proprietary
#   `le_extensions.pl` (a symlink into a sibling repository) are excluded; the
#   exclusion table is `extension_dependent_path_fragment/1` in le_kbs.pl.
#   Core is what CI should gate on: it is the suite a clean checkout can make
#   green. Pass --with-extensions to run those trees as well; without the
#   extensions installed they do not merely fail, they cannot be parsed.
#
#   Each variant writes its OWN status snapshot, and neither touches the
#   other's: core -> testSuiteCoreStatus.txt, all -> testSuiteStatus.txt.
#   Both are tracked here; a repository without le_extensions.pl should ignore
#   testSuiteStatus.txt, which it cannot reproduce.
#
# Usage (from anywhere):
#   testing/run_tests.sh                    # all suites, LE core only (e2e best-effort)
#   testing/run_tests.sh unit               # run only the plunit suite
#   testing/run_tests.sh le                 # run only the LE example suite (core)
#   testing/run_tests.sh le --with-extensions   # LE examples incl. extension-dependent trees
#   testing/run_tests.sh le --core          # LE core only (the default, stated explicitly)
#   testing/run_tests.sh e2e                # run only the Playwright suite
#   testing/run_tests.sh docs               # only the documents' checks (warnings)
#   testing/run_tests.sh unit le            # run a subset (space-separated)
#   testing/run_tests.sh --no-e2e           # run everything except e2e
#   testing/run_tests.sh --no-docs          # run everything except the docs checks
#   testing/run_tests.sh migration          # the translators' tests (not part of "all")
#   testing/run_tests.sh migration dmn l4   # the tests of the named translators only
#
# Environment:
#   SWIPL   swipl binary to use (default: swipl on PATH).
#   CI      when set, a missing e2e setup is treated as a FAILURE rather than a
#           skip (locally it is skipped so a plain run stays green).
#
# Exit status is 0 only if every suite that ran passed.

set -u
# This script lives in testing/; run all suites from the repo root so the
# relative paths used by le_kbs.pl, the examples dir, and editor/ resolve.
TESTING_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$TESTING_DIR/.."

# Default to the ./myswipl.sh wrapper (we cd'd to the repo root above), which
# resolves $SWIPL / the macOS app bundle / `swipl` on PATH. An explicit SWIPL
# env var still wins.
SWIPL="${SWIPL:-./myswipl.sh}"

# --- argument parsing --------------------------------------------------------
run_unit=0 run_le=0 run_e2e=0 run_docs=0 run_migration=0
migration_only=()
no_e2e=0 no_docs=0
explicit=0
# LE example suite: core (this repo alone) or all (core + extension-dependent trees).
le_suite=core
for arg in "$@"; do
  case "$arg" in
    unit) run_unit=1; explicit=1 ;;
    le)   run_le=1;   explicit=1 ;;
    e2e)  run_e2e=1;  explicit=1 ;;
    docs) run_docs=1; explicit=1 ;;
    migration) run_migration=1; explicit=1 ;;
    --with-extensions) le_suite=all ;;
    --core) le_suite=core ;;
    --no-e2e) no_e2e=1 ;;
    --no-docs) no_docs=1 ;;
    -h|--help)
      awk 'NR==1{next} /^#/{sub(/^# ?/,""); print; next} {exit}' "$0"
      exit 0 ;;
    *) if [ "$run_migration" -eq 1 ] && [ -d "migration/$arg" ]; then migration_only+=("$arg")
       else echo "Unknown argument: $arg" >&2; exit 2; fi ;;
  esac
done
if [ "$explicit" -eq 0 ]; then
  run_unit=1; run_le=1; run_e2e=1; run_docs=1
fi
[ "$no_e2e" -eq 1 ] && run_e2e=0
[ "$no_docs" -eq 1 ] && run_docs=0

# --- helpers -----------------------------------------------------------------
declare -a RESULTS
overall=0

record() { # name status   (status: PASS/FAIL/SKIP)
  RESULTS+=("$2  $1")
  [ "$2" = "FAIL" ] && overall=1
  return 0
}

hr() { printf '%s\n' "------------------------------------------------------------"; }

# Only the Prolog suites need swipl (the docs checks are Python, e2e starts its own).
if [ $((run_unit + run_le + run_migration + run_e2e)) -gt 0 ] && ! command -v "$SWIPL" >/dev/null 2>&1; then
  echo "ERROR: swipl not found (set SWIPL=/path/to/swipl)." >&2
  exit 2
fi

# --- unit: plunit ------------------------------------------------------------
if [ "$run_unit" -eq 1 ]; then
  hr; echo "[unit] Prolog plunit tests (testing/test_*.pl)"; hr
  shopt -s nullglob
  unit_files=("$TESTING_DIR"/test_*.pl)
  shopt -u nullglob
  if [ ${#unit_files[@]} -eq 0 ]; then
    echo "No testing/test_*.pl files found."
    record "unit (plunit)" SKIP
  else
    load_args=()
    for f in "${unit_files[@]}"; do load_args+=(-l "$f"); done
    echo "Loading: ${unit_files[*]}"
    if "$SWIPL" -q "${load_args[@]}" -g "(run_tests -> halt(0) ; halt(1))"; then
      record "unit (plunit)" PASS
    else
      record "unit (plunit)" FAIL
    fi
  fi
  # The LE Contract Assistant lives in the private lpsPlus repository
  # (contract_assistant/). Where a checkout is found (the order of le_plus.pl),
  # its tests run too, in a process of their own; otherwise they are skipped.
  plus=""
  for d in "${LPS_PLUS_DIR:-}" "$PWD/../lpsPlus" "$PWD/../lpsplus" /lpsPlus "$PWD/vendor/lpsplus"; do
    if [ -n "$d" ] && [ "$d" != none ] && [ -f "$d/contract_assistant/le_contract_assistant.pl" ]; then plus="$d"; break; fi
  done
  if [ "${LPS_PLUS_DIR:-}" = none ] || [ -z "$plus" ]; then
    echo "No lpsPlus checkout with contract_assistant/: its tests are skipped."
    record "unit (lpsPlus contract assistant)" SKIP
  else
    shopt -s nullglob
    ca_files=("$plus"/contract_assistant/testing/test_*.pl)
    shopt -u nullglob
    ca_ok=1
    for f in "${ca_files[@]}"; do
      echo "Running: $f"
      "$SWIPL" -q -l "$f" -g "(run_tests -> halt(0) ; halt(1))" || ca_ok=0
    done
    if [ "$ca_ok" -eq 1 ]; then record "unit (lpsPlus contract assistant)" PASS
    else record "unit (lpsPlus contract assistant)" FAIL; fi
  fi
fi

# --- le: Logical English example tests --------------------------------------
if [ "$run_le" -eq 1 ]; then
  # The programs that ask a spreadsheet (the sheet: services address) need the
  # sheet engine's two npm packages: installed once, when Node is there.
  if [ ! -d services/sheet/node_modules ] && command -v npm >/dev/null 2>&1; then
    (cd services/sheet && npm ci --no-audit --no-fund >/dev/null 2>&1) || echo "services/sheet: npm ci failed; programs that ask a spreadsheet will answer with unknowns"
  fi
  if [ "$le_suite" = "core" ]; then
    hr; echo "[le] Logical English example tests — CORE (this repository alone)"; hr
  else
    hr; echo "[le] Logical English example tests — CORE + EXTENSIONS (needs le_extensions.pl)"; hr
  fi
  # Same walk runTests/1 does; also refreshes that suite's own status file
  # (testSuiteCoreStatus.txt / testSuiteStatus.txt — see suite_status_file/2)
  # and exits non-zero if any example test fails or errors.
  if "$SWIPL" -q -l le_kbs.pl -g "
      le_kbs:run_suite($le_suite, Results),
      le_kbs:print_test_summary(Results),
      le_kbs:write_suite_status_file($le_suite, Results),
      le_kbs:suite_failure_count(Results, NF, NE),
      ( NF =:= 0, NE =:= 0 -> halt(0) ; halt(1) )
  "; then
    record "le (examples, $le_suite)" PASS
  else
    record "le (examples, $le_suite)" FAIL
  fi
fi

# --- migration: the translators' own tests ----------------------------------
if [ "$run_migration" -eq 1 ]; then
  hr; echo "[migration] The translators' tests (migration/*/test_*.pl)"; hr
  shopt -s nullglob
  if [ ${#migration_only[@]} -gt 0 ]; then
    mig_files=()
    for d in "${migration_only[@]}"; do mig_files+=(migration/"$d"/test_*.pl); done
  else
    mig_files=(migration/*/test_*.pl)
  fi
  shopt -u nullglob
  if [ ${#mig_files[@]} -eq 0 ]; then
    echo "No migration/*/test_*.pl files found."
    record "migration" SKIP
  else
    for f in "${mig_files[@]}"; do
      door="$(basename "$(dirname "$f")")/$(basename "$f")"
      echo "Running: $f"
      if "$SWIPL" -q -l "$f" -g "(run_tests -> halt(0) ; halt(1))" < /dev/null; then
        record "migration ($door)" PASS
      else
        record "migration ($door)" FAIL
      fi
    done
  fi
fi

# --- docs: the user documents' checks (warnings only) ------------------------
if [ "$run_docs" -eq 1 ]; then
  hr; echo "[docs] User documents (testing/check_docs.py; warns, never fails)"; hr
  if command -v python3 >/dev/null 2>&1; then
    docs_out="$(python3 testing/check_docs.py --quiet 2>&1)"
    printf '%s\n' "$docs_out" | tail -n 1
    echo "(python3 testing/check_docs.py --quiet for the details)"
    docs_n="$(printf '%s\n' "$docs_out" | tail -n 1 | sed -n 's/.* \([0-9][0-9]*\) warnings.*/\1/p')"
    record "docs (${docs_n:-?} warnings)" PASS
  else
    echo "python3 not found."
    record "docs" SKIP
  fi
fi

# --- e2e: Playwright ---------------------------------------------------------
if [ "$run_e2e" -eq 1 ]; then
  hr; echo "[e2e] Playwright browser tests (editor/tests)"; hr
  e2e_ready=1
  reason=""
  if ! command -v npx >/dev/null 2>&1; then
    e2e_ready=0; reason="npx (Node.js) not found"
  elif [ ! -d editor/node_modules ]; then
    e2e_ready=0; reason="editor/node_modules missing — run 'npm ci' in editor/"
  elif ! (cd editor && npx playwright --version >/dev/null 2>&1); then
    e2e_ready=0; reason="Playwright not installed — run 'npx playwright install' in editor/"
  fi

  if [ "$e2e_ready" -eq 1 ]; then
    if (cd editor && npm run test:e2e); then
      record "e2e (playwright)" PASS
    else
      record "e2e (playwright)" FAIL
    fi
  else
    echo "e2e prerequisites unavailable: $reason"
    if [ -n "${CI:-}" ]; then
      echo "CI is set — treating missing e2e setup as a failure."
      record "e2e (playwright)" FAIL
    else
      echo "Skipping e2e (set up the prerequisites, or this is fine for a quick local run)."
      record "e2e (playwright)" SKIP
    fi
  fi
fi

# --- summary -----------------------------------------------------------------
hr; echo "Summary"; hr
for line in "${RESULTS[@]}"; do printf '  %s\n' "$line"; done
hr
if [ "$overall" -eq 0 ]; then
  echo "OK — all suites that ran passed."
else
  echo "FAILED — see above."
fi
exit "$overall"
