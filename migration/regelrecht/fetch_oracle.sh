#!/bin/sh
# Builds RegelRecht's engine (`evaluate`, `validate`) from the pinned sources,
# without root: rustup into ~/.cargo, and zig (pip package `ziglang`) as the C
# compiler and linker when the machine has no `cc`. Takes 10-20 minutes on
# two cores the first time.
set -e
cd "$(dirname "$0")"
sh fetch_sources.sh
if ! command -v cargo >/dev/null 2>&1 && [ ! -x "$HOME/.cargo/bin/cargo" ]; then
    curl -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --no-modify-path
fi
PATH="$HOME/.cargo/bin:$PATH"
if ! command -v cc >/dev/null 2>&1; then
    python3 -m pip install -q ziglang
    mkdir -p .cache/zigbin
    for t in cc gcc; do printf '#!/bin/sh\nexec python3 -m ziglang cc "$@"\n' > .cache/zigbin/$t; done
    printf '#!/bin/sh\nexec python3 -m ziglang c++ "$@"\n' > .cache/zigbin/c++
    printf '#!/bin/sh\nexec python3 -m ziglang ar "$@"\n' > .cache/zigbin/ar
    chmod +x .cache/zigbin/*
    PATH="$PWD/.cache/zigbin:$PATH"
fi
cd .cache/regelrecht/packages
CARGO_BUILD_JOBS=2 cargo build --release -p regelrecht-engine --bin evaluate
echo "engine at .cache/regelrecht/packages/target/release/evaluate"
