# Build the image:
#   docker build -t le2 .
#
# Run locally:
#   docker run -p 3050:3050 le2
#
# Push to Docker Hub:
#   docker tag le2 logicalcontracts/le2:latest
#   docker push logicalcontracts/le2:latest
#
# Pull and run as a server:
#   docker pull logicalcontracts/le2:latest
#   docker run -d -p 8084:3050 --name le2_server logicalcontracts/le2:latest
#

# Use the official SWI-Prolog image as the base
FROM swipl:latest

# Install Node.js, git, opencode, and make. `make` is needed by the s(CASP)
# pack's build step below (its Makefile drives SWI-Prolog itself — it compiles a
# scasp CLI/qlf, no C toolchain — but pack_install fails outright if make is
# absent). poppler-utils is pdftotext, with which the Contract Assistant reads a
# wording that comes as a PDF (lpsPlus contract_assistant/le_contract_assistant.pl,
# ensure_text_file/5, vendored by vendor_lpsplus.sh). python3 runs the Rune
# reader (migration/rune/parser/rosetta2json.py, standard library only)
# when a .rosetta file is opened. python3-yaml is PyYAML, which the OpenFisca
# reader (migration/openfisca/of_static.py) imports to read the parameters:
# without it a .py opened as a TODO comment ("No module named 'yaml'",
# found by the live smoke test, 3 December 2026). default-jre-headless is
# Java, which runs SPINdle, the LegalRuleML door's reasoner (below).
RUN apt-get update && apt-get install -y curl git gnupg make poppler-utils python3 python3-yaml default-jre-headless && \
    curl -fsSL https://deb.nodesource.com/setup_22.x | bash - && \
    apt-get install -y nodejs && \
    npm install -g opencode-ai mcp-remote && \
    rm -rf /var/lib/apt/lists/*

# Install the s(CASP) pack so the second execution engine (le_scasp.pl) is
# available on the server. Without this, "See s(CASP)" / the s(CASP) engine
# report "The s(CASP) engine is not installed on this server." Fail the build
# (rather than the running server) if the install or a smoke check does not work.
RUN swipl -q -g "pack_install(scasp, [interactive(false)])" -t halt && \
    swipl -q -g "( exists_source(library(scasp)) -> halt(0) ; halt(1) )"

# Set the working directory in the container
WORKDIR /app

# Copy the Prolog source files and examples into the container
COPY *.pl ./
# The libraries of Logical English that programs include and that the
# translators copy beside the twins they write (le_migration.pl,
# copy_library/2: temporal, lomo, feel, ...). Without them File ▸ Open of a
# LOMO description failed with "Unknown procedure le_temporal_iso/2" (live
# smoke test, 3 December 2026).
COPY lib/ ./lib/
#  classic_web_api.pl loads wasm/pack.pl (which example trees a static export
#  leaves out); the rest of wasm/ is the WebAssembly build, not for the image.
COPY wasm/pack.pl ./wasm/pack.pl
# The translators of other systems (File ▸ Open, File ▸ Export, the two
# adapters): migration/README.md. Their downloads and build outputs are kept
# out of the image (.dockerignore).
COPY migration/ ./migration/
# The parts of the private lpsPlus repository this server uses — signing in
# and the licences table (accounts/), the LE Contract Assistant — copied
# there by vendor_lpsplus.sh, which buildPush.sh runs; and vendor/caches, the
# downloads a translator reads at run time (vendor_caches.sh). Without
# vendor/lpsplus the image still works: every visitor is anonymous (le_plus.pl).
COPY vendor/ ./vendor/
ENV LPS_PLUS_DIR=/app/vendor/lpsplus
# LPS2's core and syntax, copied by vendor_lps2.sh: the Drools door
# (migration/drools/drl_twin.pl) reads a .drl with LPS2's front end, and
# without it answered "Unknown procedure drl_twin:drl_parse/3" (live smoke
# test, 3 December 2026). migration/le2_paths.pl finds it through LPS2_DIR.
ENV LPS2_DIR=/app/vendor/lps2
# Where LE2 is, for the translators that run in a child process.
ENV LE2_DIR=/app
# The Solidity door (File ▸ Open of a `.sol`) runs solcjs against
# OpenZeppelin's sources: npm packages, gitignored and so not copied,
# installed here for this image's platform. Without them a `.sol`
# opens as a TODO comment (9 October 2026), so the build checks they load.
RUN cd migration/solidity && \
      npm ci --omit=dev --no-audit --no-fund && \
      node -e "require('solc'); require.resolve('@openzeppelin/contracts/package.json')"
# The Rune door (File ▸ Open of a .rosetta, or a zip of them) translates over
# DRR 7.14.0, whose Rune files and test pack vendor_caches.sh copies from
# the gitignored download: without them a .rosetta opened as a TODO
# comment (18 October 2026), so the build checks they are here; and Export ▸
# Rune loads the model as JSON (.cache/json), without which the export was
# refused for a missing folder (19 October 2026). An image built without the
# download says so here and goes on: its Rune door does not work.
RUN if [ -d vendor/caches/rune ]; then \
      mkdir -p migration/rune/.cache && cp -R vendor/caches/rune/. migration/rune/.cache/ && rm -rf vendor/caches/rune && \
      ls migration/rune/.cache/drr/drr/rosetta/*.rosetta > /dev/null && \
      ls migration/rune/.cache/json/*.json > /dev/null && \
      python3 --version ; \
    else echo "no vendor/caches/rune: File > Open of .rosetta will not work in this image" ; fi
# The LegalRuleML door (File ▸ Open of a .lrml) writes its scenarios' expected
# answers from SPINdle (H.-P. Lam and G. Governatori, NICTA; LGPL-3, its LICENSE
# is downloaded with it), run by Java: without it they were left out, as
# comments, and the twin had no tests (JURIX 2026 tutorial, 7 December 2026).
# fetch_spindle.sh downloads it into migration/legalruleml/oracle/spindle
# (kept out of git and of the build context); the build fails unless SPINdle
# answers every scenario of the tutorial's document, section 29.
RUN sh migration/legalruleml/oracle/fetch_spindle.sh && \
    swipl -q -g "use_module('migration/legalruleml/lrml_twin'), use_module('migration/legalruleml/lrml_spindle'), use_module('migration/legalruleml/corpus'), lrml_example('ex5-section29new', F, O), memberchk(scenarios(S0), O), maplist(lrml_twin:scenario_term, S0, S), lrml_reader:read_lrml(F, M), spindle_conclusions_all(M, S, Cs), ( forall(member(C, Cs), is_list(C)) -> halt(0) ; print(Cs), nl, halt(1) )" -t halt
# The doors that need something beside this repository, checked at build time
# rather than by the first visitor: PyYAML (OpenFisca), the libraries (LOMO)
# and LPS2's DRL front end (Drools).
RUN python3 -c "import yaml" && \
    ls lib/temporal.pl lib/lomo.pl > /dev/null && \
    if [ -f vendor/lps2/lps ]; then \
      swipl -q -g "use_module('migration/drools/drl_twin'), ( current_predicate(lps_drools:drl_parse/3) -> halt(0) ; halt(1) )" ; \
    else echo "no vendor/lps2: File > Open of .drl will not work in this image" ; fi
# The sheet engine (services/sheet): Formualizer, an Excel formula engine
# compiled to WebAssembly, run by Node. It answers the sheet: services
# address (language.md §17.6) and evaluates workbooks for the spreadsheet
# importer; its npm packages are gitignored, so installed here, and the build
# checks they load. Formualizer imports its .wasm file as a module, which Node
# 20 refuses (ERR_UNKNOWN_FILE_EXTENSION) and Node 22 accepts: hence setup_22.x.
COPY services/ ./services/
RUN cd services/sheet && npm ci --omit=dev --no-audit --no-fund && \
    node --no-warnings -e "import('./sheet_engine.mjs').then(m => m.init())"
# i18n CSV dictionaries: read by le_i18n.pl at load time AND by the editor
# build below (scripts/gen-i18n.cjs generates the TS tables from them)
COPY i18n/ ./i18n/
COPY examples/ ./examples/
COPY llm/ ./llm/
COPY editor/ ./editor/
COPY web_extras/ ./web_extras/
COPY docs/ ./docs/
COPY AGENTS_LE_template.md AGENTS_LE_template.pt.md ./
COPY opencode.json ./

# Set environment variables for opencode
ENV OPENCODE_DANGEROUSLY_SKIP_PERMISSIONS=true

# Build the editor
RUN cd editor && npm install --legacy-peer-deps && npm run build

# The examples' search index (le_examples_search.pl), written now so that the
# first search on the server reads it in milliseconds instead of building it.
RUN swipl -q -g "use_module(le_api), le_examples_search:write_index" -t halt

ARG BUILD_INFO="unknown"
RUN echo "${BUILD_INFO}" > build_info.txt

# Expose the port the server runs on
EXPOSE 3050

# Command to run the plain web server
# We use -g to start the server and -t halt to ensure it stays in the foreground.
# The server runs in its own threads, so we just need to prevent the main thread from exiting.
CMD ["swipl", "-g", "use_module(classic_web_api), start_api_server(3050)", "-t", "repeat, sleep(1000), fail"]
